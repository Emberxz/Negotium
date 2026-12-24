extends SceneTree
## Draws every dense pen drawing once and packs them into game/art/ink.png, with game/ink_map.gd saying where each one is.
## The bins and other big scenes get files of their own. Run it after changing any tools/draw_*.gd, or when the game gets a
## new item, boss or upgrade:  godot --path . -s tools/bake_ink.gd   then   godot --headless --path . --import

const OUT := "res://game/art/"
const WIDE := 2048
const GAP := 8  # Clear pixels between pictures, so shrinking one never picks up its neighbor.
const BLOCK := 4  # Compressed pictures are made of blocks this wide. Godot stretches one whose sides don't divide by it.
const SMOOTH := 2  # Drawn this many times bigger and shrunk, so slanted lines come out smooth.
const DESK := preload("res://tools/draw_desk.gd")
const UPGRADES := preload("res://tools/draw_upgrades.gd")
const BOSSES := preload("res://tools/draw_bosses.gd")
const BINS := preload("res://tools/draw_bins.gd")
const BALLS := preload("res://tools/draw_balls.gd")
const EVENTS := preload("res://tools/draw_events.gd")
const HALL := preload("res://tools/draw_hall.gd")
const KEEPSAKES := preload("res://tools/draw_keepsakes.gd")
const HALL_NAMES := {wall_clock = 1.6, wall_frame = 1.6, fuse_box = 1.6, doormat = 1.5, floor_sign = 1.5,
	ceiling_lamp = 1.6, switch_on = 1.6, switch_off = 1.6, fire_alarm = 1.5, found_frame = 1.6, missing_frame = 1.6, cool_s = 1.6, hall_of_fame = 2.0, bins = 2.0}
const CHRISTMAS := preload("res://tools/draw_christmas.gd")
const STICKER := preload("res://tools/draw_sticker.gd")
const PROPS := preload("res://tools/draw_props.gd")
const PROP_NAMES := {shelf = 1.6, tray_back = 1.6, tray_front = 1.6, throw_spot = 1.4, doodle_plane = 1.3, doodle_box = 1.3,
	doodle_noughts = 1.3, doodle_star = 1.3, coffee_ring = 1.0, hole = 1.6, peel = 1.6, peel_new = 1.6,
	memo = 1.6, slot = 1.4, clip = 2.0, calendar = 1.6, ribbon = 1.6, padlock = 1.2, check = 1.2, arrow_left = 1.4, certificate = 1.8,
	airplane = 1.6, envelope = 1.6, mark_receipt = 2.0, stamp_print = 2.4, mark_bubble = 2.0, sparkle = 1.6, star = 1.6, crown = 1.2,
	bow = 1.2, dot = 2.0, scrap_0 = 2.0, scrap_1 = 2.0, scrap_2 = 2.0, sweat = 2.0,
	bubble = 2.2, lid = 1.5, lid_box = 1.4, board_clip = 1.6, packing_box = 1.6,
	mark_frog = 1.8, mark_carbon = 1.8, mail = 1.4}

var pictures := []  # Everything going on the sheet, as [name, image, where its middle is, pixels per page pixel].


func _initialize() -> void:
	OS.low_processor_usage_mode = false  # The game draws only when something moves, and the pictures here wait for the next drawing.
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	var only := OS.get_cmdline_user_args()
	if only.is_empty() or "sheet" in only:
		await _sheet()
	if only.is_empty() or "door" in only:
		await _scene("door", HALL.DOOR_BOX, 1.5, HALL.door)
	if only.is_empty() or "bins" in only:
		for bin in Bins.LIST:
			await _scene("bin_%s_back" % bin.id, BINS.BOX, 1.4, BINS.back.bind(bin.id))
			await _scene("bin_%s_front" % bin.id, BINS.FRONT_BOX, 1.4, BINS.front.bind(bin.id))
	if only.is_empty() or "christmas" in only:
		await _scene("christmas", Season.SHEET, Season.SCALE, CHRISTMAS.sheet)
	quit()


func _sheet() -> void:
	_strokes()
	for size in BALLS.SIZES:
		var radius: float = BALLS.SIZES[size]
		var scale: float = {s = 2.4, m = 2.2, l = 1.9}[size]
		for seed in BALLS.SHAPES:
			await _add("ball_fill_%s%d" % [size, seed], scale, BALLS.fill.bind(radius, seed))
			await _add("ball_streaks_%s%d" % [size, seed], scale, BALLS.streaks.bind(radius, seed))
			await _add("ball_creases_%s%d" % [size, seed], scale, BALLS.creases.bind(radius, seed))
		await _add("ball_scribble_%s" % size, scale, BALLS.scribble.bind(radius, 1))
		await _add("ball_shade_%s" % size, scale, BALLS.shade.bind(radius))
	await _add("wedge", 1.4, BALLS.wedge)
	await _add("gear", 1.4, BALLS.gear)
	for label in PROP_NAMES:
		await _add(label, PROP_NAMES[label], Callable(PROPS, label))
	for label in HALL_NAMES:
		await _add(label, HALL_NAMES[label], Callable(HALL, label))
	for label in ["sticker_back", "sticker_print", "sticker_wear"]:
		await _add(label, 1.8, Callable(STICKER, label))
	for item in Catalog.new_items():
		if item.kind == "Desk item":
			await _add("item " + item.title, 1.8, DESK.item.bind(item.title, 3))
	for item in Catalog.new_items(Catalog.UPGRADES):
		await _add("upgrade " + item.title, 1.6, UPGRADES.upgrade.bind(item.title, 100.0))
	for item in Catalog.new_items(Catalog.BOSSES):
		await _add("boss " + item.title, 1.4, BOSSES.face.bind(item.title, 62.0))
	for item in Catalog.new_items(Catalog.CONTRACTS):
		await _add("contract " + item.title, 1.8, UPGRADES.contract.bind(item.title))
	for item in Catalog.new_items(Catalog.KEEPSAKES):
		await _add("keepsake " + item.title, 1.6, KEEPSAKES.keepsake.bind(item.title))
	await _add("hall_mouse", 1.8, KEEPSAKES.mouse)
	for id in OfficeEvent.EVENTS:
		var prop: String = OfficeEvent.EVENTS[id].prop
		await _add("prop " + prop, 2.0, EVENTS.prop.bind(prop))
	for bin in Bins.LIST:
		await _add("bin " + bin.id, 1.6, BINS.icon.bind(bin.id, Vector2.ZERO, 100.0))
	_pack()


## Draws a picture around 0, 0 and keeps the part with ink on it.
func _add(label: String, scale: float, paint: Callable) -> void:
	var half := 330.0  # Page pixels from the middle to the edge. The shelf is the widest thing.
	var origin := Vector2(half, half)
	if label == "shelf":
		origin = Vector2(40, half)
	var image := await _render(Vector2i(Vector2.ONE * half * 2.0 * scale), origin, scale, paint)
	var used := image.get_used_rect()
	if used.size == Vector2i.ZERO:
		push_error("Nothing drawn for " + label)
		return
	if label == "stamp_print":
		_wear(image, used, scale)
	pictures.append([label, image.get_region(used), origin * scale - Vector2(used.position), scale])


## Keeps the white of a stamp's print and thins it the way a rubber stamp prints on crumpled paper: blotchy, with small gaps where it didn't touch.
func _wear(image: Image, used: Rect2i, scale: float) -> void:
	var noise := FastNoiseLite.new()
	noise.seed = 7
	noise.frequency = 0.16
	for y in range(used.position.y, used.end.y):
		for x in range(used.position.x, used.end.x):
			var ink := image.get_pixel(x, y)
			var spot := Vector2(x, y) / scale
			var blotch := noise.get_noise_2d(spot.x * 0.35, spot.y * 0.35)
			var gap := noise.get_noise_2d(spot.x * 1.5 + 300, spot.y * 1.5)
			var strength := ink.r * ink.a * clampf(0.97 + blotch * 0.3, 0.7, 1.0) * smoothstep(-0.46, -0.3, gap)
			image.set_pixel(x, y, Color(1, 1, 1, strength))


## Draws one part of the page into a file of its own.
func _scene(label: String, box: Rect2, scale: float, paint: Callable) -> void:
	var image := await _render(Vector2i(box.size * scale), -box.position, scale, paint)
	if image.get_width() % BLOCK or image.get_height() % BLOCK:
		push_error("%s has to be a multiple of %d pixels each way" % [label, BLOCK])
	image.save_png(OUT + label + ".png")
	print(label, " ", image.get_size())


func _render(size: Vector2i, origin: Vector2, scale: float, paint: Callable) -> Image:
	var view := SubViewport.new()
	view.size = size * SMOOTH
	view.transparent_bg = true
	view.canvas_item_default_texture_repeat = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_REPEAT_ENABLED  # For the pen's grain.
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	var node := Node2D.new()
	node.scale = Vector2.ONE * scale * SMOOTH
	node.position = origin * scale * SMOOTH
	node.draw.connect(func(): paint.call(node))
	view.add_child(node)
	root.add_child(view)
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var image := view.get_texture().get_image()
	image.convert(Image.FORMAT_RGBA8)
	view.queue_free()
	return _shrunk(image, size)


## Halves the picture while its colors are still multiplied by their alpha, so clear pixels don't darken the edges, then
## divides the alpha back out.
func _shrunk(image: Image, size: Vector2i) -> Image:
	image.resize(size.x, size.y, Image.INTERPOLATE_BILINEAR)
	var data := image.get_data()
	for i in range(0, data.size(), 4):
		var a := data[i + 3]
		if a > 0 and a < 255:
			for k in 3:
				data[i + k] = mini(255, data[i + k] * 255 / a)
	return Image.create_from_data(size.x, size.y, false, Image.FORMAT_RGBA8, data)


## The strips a live pen stroke is cut from, the highlighter's, and the hatching that repeats.
func _strokes() -> void:
	var noise := FastNoiseLite.new()
	for i in 4:
		noise.seed = i
		noise.frequency = 0.03
		var image := Image.create(int(Ink.STROKE_LENGTH) * 2, 8, false, Image.FORMAT_RGBA8)
		for x in image.get_width():
			var weight := clampf(0.94 + noise.get_noise_2d(x, 0) * 0.4, 0.6, 1.0)  # The ink skips a little.
			for y in 8:
				var from_edge := minf(y + 0.5, 7.5 - y)
				image.set_pixel(x, y, Color(1, 1, 1, weight * clampf(from_edge / 1.6, 0.0, 1.0)))
		pictures.append(["stroke_%d" % i, image, Vector2.ZERO, 2.0])
	for i in 3:
		noise.seed = 20 + i
		noise.frequency = 0.012
		var size := Vector2i(720, 40)
		var image := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
		for y in size.y:
			var ragged := 5.0 + noise.get_noise_2d(900, y * 14) * 16.0
			var ragged_end := 5.0 + noise.get_noise_2d(1900, y * 14) * 16.0
			var edge := clampf(minf(y + 0.5, size.y - 0.5 - y + noise.get_noise_2d(300, i) * 2.0) / 2.5, 0.0, 1.0)
			for x in size.x:
				var ends := clampf(minf(x - ragged, size.x - ragged_end - x) / 3.0, 0.0, 1.0)
				var pooled := 0.14 * clampf(1.0 - minf(x - ragged, size.x - ragged_end - x) / 14.0, 0.0, 1.0)  # Ink pools where the tip rests.
				var streak := noise.get_noise_2d(x * 0.35, y * 26) * 0.3
				image.set_pixel(x, y, Color(1, 1, 1, clampf(0.82 + streak + pooled, 0.3, 1.0) * ends * edge))
		pictures.append(["swipe_%d" % i, image, Vector2.ZERO, 1.6])
	pictures.append(["hatch", _hatch_tile([[1, -1, 14]]), Vector2.ZERO, 1.6])
	pictures.append(["cross", _hatch_tile([[1, -1, 17], [1, 1, 14]]), Vector2.ZERO, 1.6])
	pictures.append(["shadow_down", _fringe(Vector2i(384, 20), false), Vector2.ZERO, 1.6])
	pictures.append(["shadow_right", _fringe(Vector2i(20, 384), true), Vector2.ZERO, 1.6])


## Slanted pen lines that run off one side and come back in at the other. Each set is [across, down, how many].
func _hatch_tile(sets: Array) -> Image:
	var size := 200
	var alpha := PackedFloat32Array()
	alpha.resize(size * size)
	var rng := RandomNumberGenerator.new()
	rng.seed = 8
	for lines in sets:
		for i in lines[2]:
			var shift: float = (i + rng.randf_range(-0.2, 0.2)) * size / lines[2]
			var strong := rng.randf_range(0.6, 0.95)
			var phase := rng.randf() * TAU
			for step in size * 2:
				var t := step / 2.0
				var bow := sin(TAU * t / size + phase) * 1.4
				_ink(alpha, Vector2i(size, size), Vector2(t * lines[0] + shift + bow, t * lines[1]), 1.25, strong)
	return _from_alpha(alpha, Vector2i(size, size))


## A strip of short slanted strokes with uneven ends, crossed near the paper that throws the shadow.
func _fringe(size: Vector2i, upright: bool) -> Image:
	var alpha := PackedFloat32Array()
	alpha.resize(size.x * size.y)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	var length := size.y if upright else size.x
	var deep := size.x if upright else size.y
	for crossed in 2:
		var count := length / (7 if crossed == 0 else 9)
		for i in count:
			var start := (i + rng.randf_range(-0.25, 0.25)) * length / float(count)
			var reach := deep * (rng.randf_range(0.7, 0.96) if crossed == 0 else rng.randf_range(0.35, 0.6))
			var strong := rng.randf_range(0.65, 1.0)
			for step in int(reach * 2):
				var t := step / 2.0
				var along := start + (-t * 0.9 if crossed == 0 else t * 1.1)
				_ink(alpha, size, Vector2(t, along) if upright else Vector2(along, t), 1.15, strong)
	return _from_alpha(alpha, size)


## A round nib pressed at a spot, wrapping at the edges.
func _ink(alpha: PackedFloat32Array, size: Vector2i, spot: Vector2, radius: float, strong: float) -> void:
	for y in range(int(spot.y - radius) - 1, int(spot.y + radius) + 3):
		for x in range(int(spot.x - radius) - 1, int(spot.x + radius) + 3):
			var cover := clampf(radius + 0.5 - Vector2(x, y).distance_to(spot), 0.0, 1.0) * strong
			var at := posmod(y, size.y) * size.x + posmod(x, size.x)
			alpha[at] = maxf(alpha[at], cover)


func _from_alpha(alpha: PackedFloat32Array, size: Vector2i) -> Image:
	var image := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	for i in alpha.size():
		image.set_pixel(i % size.x, i / size.x, Color(1, 1, 1, alpha[i]))
	return image


## Packs the pictures into rows, tallest first, and writes the sheet and its map.
func _pack() -> void:
	pictures.sort_custom(func(a, b): return a[1].get_height() > b[1].get_height())
	var spots := {}
	var at := Vector2i(GAP, GAP)
	var row := 0
	for picture in pictures:
		var size: Vector2i = picture[1].get_size()
		if at.x + size.x + GAP > WIDE:
			at = Vector2i(GAP, at.y + row + GAP)
			row = 0
		spots[picture[0]] = at
		at.x += size.x + GAP
		row = maxi(row, size.y)
	var sheet := Image.create(WIDE, snappedi(at.y + row + GAP + BLOCK / 2, BLOCK), false, Image.FORMAT_RGBA8)
	var lines := PackedStringArray()
	for picture in pictures:
		var image: Image = picture[1]
		sheet.blit_rect(image, Rect2i(Vector2i.ZERO, image.get_size()), spots[picture[0]])
		var place := Rect2(spots[picture[0]], image.get_size())
		lines.append('\t"%s": [Rect2(%d, %d, %d, %d), Vector2(%.1f, %.1f), %.2f],' % [picture[0], place.position.x, place.position.y,
				place.size.x, place.size.y, picture[2].x, picture[2].y, picture[3]])
	lines.sort()
	sheet.fix_alpha_edges()
	sheet.save_png(OUT + "ink.png")
	var file := FileAccess.open("res://game/ink_map.gd", FileAccess.WRITE)
	file.store_string("class_name InkMap\n## Where each drawing is on game/art/ink.png. Written by tools/bake_ink.gd, so don't edit it by hand.\n\n"
			+ "# [its place on the sheet, where its middle is inside that, sheet pixels per page pixel]\nconst SPOTS := {\n" + "\n".join(lines) + "\n}\n")
	print("sheet ", sheet.get_size(), " with ", pictures.size(), " pictures")
