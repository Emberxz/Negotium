class_name Ink
## Ballpoint pen on a notepad. Every mark here is one an office worker could make at their desk: pen, pencil,
## highlighter, correction fluid. Dense hatching is baked into pictures by tools/bake_ink.gd. Single strokes are
## drawn live as textured quads, which a phone draws in one go, because they all share the same sheet.

const BLUE := Color("23408e")
const DARK := Color("162c6b")  # Where the pen went over a line again and again: the bin, the balls and big words.
const RED := Color("d2352b")
const GRAPHITE := Color("4a4b52")
const PAPER := Color("fbfaf4")
const YELLOW := Color("ffe94a")
const GREEN := Color("8fe57c")
const PINK := Color("ff9cc4")
const ORANGE := Color("ffb866")
const SKY := Color("8fd0ff")

const SHEET := preload("res://game/art/ink.png")
const STROKE_LENGTH := 240.0  # How much pen line one picture of a stroke holds, in page pixels.
const STEP := 26.0  # A wobbly line bends about this often.


## Draws a baked picture with its middle here. Turn is in radians. Unlike a canvas transform, this leaves the
## caller's own transform alone.
static func picture(canvas: CanvasItem, label: String, center: Vector2, size := 1.0, turn := 0.0, tint := Color.WHITE,
		stretch := Vector2.ONE) -> void:
	var entry: Array = InkMap.SPOTS[label]
	var region: Rect2 = entry[0]
	var scale: float = size / entry[2]
	var points := PackedVector2Array()
	for corner in [Vector2.ZERO, Vector2(region.size.x, 0), region.size, Vector2(0, region.size.y)]:
		points.append(center + ((corner - entry[1]) * scale * stretch).rotated(turn))
	_quad(canvas, points, region, tint)


static func has(label: String) -> bool:
	return InkMap.SPOTS.has(label)


static func _quad(canvas: CanvasItem, points: PackedVector2Array, region: Rect2, tint: Color) -> void:
	var whole := SHEET.get_size()
	var from := region.position / whole
	var to := region.end / whole
	canvas.draw_primitive(points, PackedColorArray([tint, tint, tint, tint]),
			PackedVector2Array([from, Vector2(to.x, from.y), to, Vector2(from.x, to.y)]), SHEET)


## One pen stroke along these points: thin where the pen lands and lifts, and never quite the same width.
static func stroke(canvas: CanvasItem, points: PackedVector2Array, color: Color, width: float, seed := 1, taper := 0.45) -> void:
	if points.size() < 2:
		return
	var entry: Array = InkMap.SPOTS["stroke_%d" % (absi(seed) % 4)]
	var region: Rect2 = entry[0]
	var whole := SHEET.get_size()
	var length := 0.0
	for i in range(1, points.size()):
		length += points[i - 1].distance_to(points[i])
	var colors := PackedColorArray([color, color, color, color])
	var along := 0.0
	var before := PackedVector2Array()
	var u_before := 0.0
	for i in points.size():
		if i > 0:
			along += points[i - 1].distance_to(points[i])
		var way := (points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]).normalized()
		var press := lerpf(taper, 1.0, clampf(minf(along, length - along) / maxf(width * 3.0, 6.0), 0.0, 1.0))
		press *= 1.0 + 0.14 * sin(along * 0.05 + seed)
		var side := way.orthogonal() * (width * press / 2.0 + 0.55)
		var u := (region.position.x + pingpong(along, STROKE_LENGTH) / STROKE_LENGTH * region.size.x) / whole.x
		if i > 0:
			canvas.draw_primitive(PackedVector2Array([before[0], points[i] + side, points[i] - side, before[1]]), colors,
					PackedVector2Array([Vector2(u_before, region.position.y / whole.y), Vector2(u, region.position.y / whole.y),
					Vector2(u, region.end.y / whole.y), Vector2(u_before, region.end.y / whole.y)]), SHEET)
		before = PackedVector2Array([points[i] + side, points[i] - side])
		u_before = u


## Points from here to there with a slight bow and shake, always the same for the same seed.
static func hand_line(from: Vector2, to: Vector2, seed: int) -> PackedVector2Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var length := from.distance_to(to)
	var side := (to - from).orthogonal().normalized()
	var steps := clampi(int(length / STEP), 1, 40)
	var bow := rng.randf_range(-0.008, 0.008) * minf(length, 260.0)
	var points := PackedVector2Array([from])
	for i in range(1, steps):
		var t := float(i) / steps
		points.append(from.lerp(to, t) + side * (bow * sin(PI * t) + rng.randf_range(-0.8, 0.8)))
	points.append(to)
	return points


static func line(canvas: CanvasItem, from: Vector2, to: Vector2, color := BLUE, width := 2.5, seed := 1) -> void:
	stroke(canvas, hand_line(from, to, seed), color, width, seed)


## A box drawn in four strokes whose ends cross a little at the corners.
static func box(canvas: CanvasItem, rect: Rect2, color := BLUE, width := 2.5, seed := 1) -> void:
	var corners := [rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]
	for i in 4:
		var over: Vector2 = (corners[(i + 1) % 4] - corners[i]).normalized() * 1.6
		line(canvas, corners[i] - over, corners[(i + 1) % 4] + over, color, width, seed + i)


## A highlighter stroke, flat at both ends and streaky. The height is how wide the tip is.
static func swipe(canvas: CanvasItem, from: Vector2, to: Vector2, color := YELLOW, height := 24.0, seed := 1) -> void:
	var entry: Array = InkMap.SPOTS["swipe_%d" % (absi(seed) % 3)]
	var region: Rect2 = entry[0]
	var way := (to - from).normalized()
	var side := way.orthogonal() * height / 2.0
	var length := from.distance_to(to)
	var end := minf(length / 2.0, 20.0)
	var end_px: float = end * entry[2]
	var pieces := [[0.0, end, region.position.x, region.position.x + end_px],
			[end, length - end, region.position.x + end_px, minf(region.end.x - end_px, region.position.x + (length - end) * entry[2])],
			[length - end, length, region.end.x - end_px, region.end.x]]
	for piece in pieces:
		if piece[1] - piece[0] > 0.1:
			_quad(canvas, PackedVector2Array([from + way * piece[0] + side, from + way * piece[1] + side,
					from + way * piece[1] - side, from + way * piece[0] - side]),
					Rect2(piece[2], region.position.y, piece[3] - piece[2], region.size.y), color)


## Fills a box with rows of highlighter that miss the edges here and there.
static func color_in(canvas: CanvasItem, rect: Rect2, color := YELLOW, seed := 1) -> void:
	var rows := maxi(1, int(round(rect.size.y / 30.0)))
	var tall := rect.size.y / rows
	for i in rows:
		var y := rect.position.y + tall * (i + 0.5)
		var slip := float((seed * 7 + i * 5) % 5)
		swipe(canvas, Vector2(rect.position.x + 1 + slip, y), Vector2(rect.end.x - 5 + slip, y), color, tall * 1.1, seed + i)


## Hatching across a box, as a tile that lines up with itself. Kind is "hatch" or "cross".
static func hatch(canvas: CanvasItem, rect: Rect2, color := BLUE, kind := "hatch") -> void:
	var entry: Array = InkMap.SPOTS[kind]
	var region: Rect2 = entry[0]
	var tile: Vector2 = region.size / entry[2]
	var y := 0.0
	while y < rect.size.y:
		var x := 0.0
		while x < rect.size.x:
			var part := Vector2(minf(tile.x, rect.size.x - x), minf(tile.y, rect.size.y - y))
			var at := rect.position + Vector2(x, y)
			_quad(canvas, PackedVector2Array([at, at + Vector2(part.x, 0), at + part, at + Vector2(0, part.y)]),
					Rect2(region.position, part * entry[2]), color)
			x += tile.x
		y += tile.y


## The hatched shadow a sheet of paper throws on the page, along its bottom and right.
static func shadow(canvas: CanvasItem, rect: Rect2, deep := 9.0, color := Color(BLUE, 0.8)) -> void:
	var down: Array = InkMap.SPOTS["shadow_down"]
	var tile: float = down[0].size.x / down[2]
	var x := rect.position.x + deep * 0.8
	while x < rect.end.x + deep * 0.7:
		var part := minf(tile, rect.end.x + deep * 0.7 - x)
		var y := rect.end.y - 1.0
		_quad(canvas, PackedVector2Array([Vector2(x, y), Vector2(x + part, y), Vector2(x + part, y + deep), Vector2(x, y + deep)]),
				Rect2(down[0].position, Vector2(part * down[2], down[0].size.y)), color)
		x += tile
	var right: Array = InkMap.SPOTS["shadow_right"]
	var y := rect.position.y + deep * 0.8
	while y < rect.end.y:
		var part := minf(tile, rect.end.y - y)
		x = rect.end.x - 1.0
		_quad(canvas, PackedVector2Array([Vector2(x, y), Vector2(x + deep, y), Vector2(x + deep, y + part), Vector2(x, y + part)]),
				Rect2(right[0].position, Vector2(right[0].size.x, part * right[2])), color)
		y += tile


## A sheet of paper lying on the page: hatched shadow, its color, and a pen outline.
static func sheet(canvas: CanvasItem, rect: Rect2, color := Color.WHITE, seed := 1, pen := BLUE, width := 2.6, deep := 9.0) -> void:
	if deep > 0.0:
		shadow(canvas, rect, deep, Color(pen, 0.75))
	canvas.draw_rect(rect, color)
	box(canvas, rect, pen, width, seed)


## A drawn button: a box colored in with highlighter, or left white for the quiet choice.
static func button(canvas: CanvasItem, rect: Rect2, label: String, size: int, color := YELLOW, seed := 3) -> void:
	shadow(canvas, rect, 8.0)
	canvas.draw_rect(rect, Color.WHITE)
	if color.s > 0.03:
		color_in(canvas, rect.grow(-1), color, seed)
	box(canvas, rect, DARK, 3.4, seed)
	words(canvas, label, rect.get_center(), Doodle.fitting_size(label, size, rect.size.x - 20), DARK, 3)


## Handwriting with its middle here. Weight is how many times the pen went over it.
static func words(canvas: CanvasItem, text: String, center: Vector2, size: int, color := BLUE, weight := 0) -> void:
	var face := Doodle.font()
	write(canvas, text, center + Vector2(-width(text, size) / 2.0, (face.get_ascent(size) - face.get_descent(size)) / 2.0), size, color, weight)


## Words shouted over the game: pressed hard, with bare paper left round them so nothing behind gets in the way.
static func shout(canvas: CanvasItem, text: String, center: Vector2, size: int, color := RED, weight := 3) -> void:
	words(canvas, text, center, size, Color(PAPER, color.a), maxi(10, size / 3))
	words(canvas, text, center, size, color, weight)


## Notebook lettering: fat letters outlined in pen, leaning on a blue pen shadow and colored in.
static func fat(canvas: CanvasItem, text: String, center: Vector2, size: int, color := YELLOW, alpha := 1.0) -> void:
	var gap := size * 0.13
	var left := center.x - (width(text, size) + gap * (text.length() - 1)) / 2.0
	var spots := []
	for i in text.length():
		var wide := width(text[i], size)
		spots.append(Vector2(left + wide / 2.0, center.y + size * (0.065 if i % 2 else -0.065)))  # They bob, like nobody ruled a line.
		left += wide + gap
	for coat in [[Vector2.ONE * size * 0.1, BLUE.lightened(0.35), 0.32], [Vector2.ZERO, DARK, 0.32], [Vector2.ZERO, color, 0.08]]:
		for i in text.length():
			words(canvas, text[i], spots[i] + coat[0], size, Color(coat[1], alpha), int(size * coat[2]))


static func dot(canvas: CanvasItem, center: Vector2, radius: float, color := BLUE) -> void:
	picture(canvas, "dot", center, radius / 10.0, 0.0, color)


## Handwriting starting here, on this baseline. Returns how wide it came out.
static func write(canvas: CanvasItem, text: String, at: Vector2, size: int, color := BLUE, weight := 0) -> float:
	var face := Doodle.font()
	if weight > 0:
		canvas.draw_string_outline(face, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, weight, color)
	canvas.draw_string(face, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
	return width(text, size)


static func width(text: String, size: int) -> float:
	return Doodle.font().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x


## These words split into lines no wider than this. A single long word is left whole.
static func wrapped(text: String, room: float, size: int) -> PackedStringArray:
	var lines := PackedStringArray([""])
	for word in text.replace("\n", " ").split(" "):
		var longer := (lines[-1] + " " + word).strip_edges()
		if lines[-1] == "" or width(longer, size) <= room:
			lines[-1] = longer
		else:
			lines.append(word)
	return lines


## Writes these words wrapped and centered in a box, as big as fits, from biggest down to smallest. Returns the size.
static func fit_words(canvas: CanvasItem, text: String, rect: Rect2, biggest: int, smallest: int, color := BLUE, weight := 0) -> int:
	var size := fit_size(text, rect.size, biggest, smallest)
	var lines := wrapped(text, rect.size.x, size)
	var room := rect.size.x * 0.94
	while lines.size() > 1 and wrapped(text, room, size).size() == lines.size() and fits(text, Vector2(room, rect.size.y), size):
		lines = wrapped(text, room, size)  # Evens the lines out, so no word is left alone on the last one.
		room *= 0.94
	for i in lines.size():
		words(canvas, lines[i], rect.get_center() + Vector2(0, (i - (lines.size() - 1) / 2.0) * size * LINE_GAP), size, color, weight)
	return size


## A name on one line, or two if it's long, under this spot and never wider than this. Long words get written narrower,
## so they stay readable.
static func label(canvas: CanvasItem, text: String, top: Vector2, room: float, biggest: int, smallest: int, color := DARK, weight := 1) -> void:
	var size := fit_size(text, Vector2(room / TIGHTEST, biggest * 2.4), biggest, smallest)
	var lines := wrapped(text, room / TIGHTEST, size)
	for i in lines.size():
		var wide := width(lines[i], size)
		canvas.draw_set_transform(top + Vector2(0, size / 2.0 + 1 + i * (size - 1)), 0.0, Vector2(minf(1.0, room / wide), 1.0))
		words(canvas, lines[i], Vector2.ZERO, size, color, weight)
	canvas.draw_set_transform(Vector2.ZERO)


const TIGHTEST := 0.76  # How narrow a label's words may be written.
const LINE_GAP := 1.12  # From one line of writing to the next, as a share of its size.


static func fit_size(text: String, room: Vector2, biggest: int, smallest: int) -> int:
	var size := biggest
	while size > smallest and not fits(text, room, size):
		size -= 1
	return size


static func fits(text: String, room: Vector2, size: int) -> bool:
	var lines := wrapped(text, room.x, size)
	for line in lines:
		if width(line, size) > room.x:
			return false
	return lines.size() * size * LINE_GAP <= room.y
