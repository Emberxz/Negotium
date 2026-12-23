class_name Bins
## Bin looks you earn with employee awards. They only change the drawing: the walls, floor and mouth are
## the same for every bin. Each is a cutaway, its body behind the balls and only its front lip over them.
## The wire mesh bin is drawn by Game itself. To add a bin, list it here and give it a back, a front and an icon.

const LIST := [
	{id = "mesh", name = "Wire mesh", awards = 0},
	{id = "wicker", name = "Wicker basket", awards = 4},
	{id = "metal", name = "Ribbed can", awards = 8},
	{id = "box", name = "Archive box", awards = 12},
	{id = "gold", name = "Golden mesh", awards = 16},
]
const SECTION := "bins"  # In the same save file as Career.
const WICKER := Color("f6e7c8")
const WICKER_RIM := Color("e9cf9c")
const TIN := Color("e8ecf2")
const CARD := Color("ecd7ab")
const CARD_INSIDE := Color("d6b886")
const CARD_EDGE := Color("8a6a37")
const GILT := Color("fff6d8")
const BOX_BACK := 34.0  # How far the box's back wall stands above the mouth.
const BOX_LIP := 14.0  # The box's front edge, this far under the mouth.
const BOX_LIP_WIDE := 16.0


## How many awards you've earned.
static func earned() -> int:
	var unlocked := Collection.unlocked()
	return Awards.LIST.filter(func(award): return Awards.PREFIX + award.id in unlocked).size()


## The name of the bin that this many awards unlocks, or "" if it isn't a new one.
static func unlocked_at(count: int) -> String:
	for bin in LIST:
		if bin.awards == count and count > 0:
			return bin.name
	return ""


## The bin you picked. One that's unknown or not earned falls back to the wire mesh.
static func chosen() -> String:
	var save := ConfigFile.new()
	save.load(Career.save_path)
	var id := str(save.get_value(SECTION, "choice", "mesh"))
	for bin in LIST:
		if bin.id == id and earned() >= bin.awards:
			return id
	return "mesh"


static func choose(id: String) -> void:
	var save := ConfigFile.new()
	save.load(Career.save_path)
	save.set_value(SECTION, "choice", id)
	save.save(Career.save_path)


## The body of the bin, drawn on the page under the balls.
static func back(game: Game, look: String) -> void:
	if look == "box":
		_box_back(game)
		return
	var body := game._bin_outline()
	var center := Vector2(360, Game.BIN_TOP)
	var pen := Doodle.INK
	match look:
		"wicker":
			game.draw_colored_polygon(body, WICKER)
			for i in range(1, 16):  # Upright stakes.
				_seam(game, i / 16.0, Color(Doodle.INK, 0.2), 1.5)
			for row in range(1, 12):  # Woven strands, going over and under the stakes.
				for i in 16:
					if (i + row) % 2 == 0:
						var down := row / 12.0
						game.draw_line(game._bin_front(i / 16.0, down), game._bin_front((i + 1) / 16.0, down), Color(CARD_EDGE, 0.55), 4.0)
			game._bin_back_rim(9.0, WICKER_RIM)
		"metal":
			game.draw_colored_polygon(body, TIN)
			for i in range(1, 18):  # Corrugated ribs, each a dark groove with a shine next to it.
				_seam(game, i / 18.0, Color(Doodle.INK, 0.25), 1.5)
				_seam(game, i / 18.0 + 0.012, Color(1, 1, 1, 0.9), 2.0)
			for i in 16:  # Pencil shading down the right side.
				var down := 0.04 + i * 0.058
				game.draw_line(game._bin_front(0.86, down), game._bin_front(0.97, down + 0.05), Color(Doodle.INK, 0.3), 1.5)
			for down in [0.28, 0.74]:  # Two pressed rings around the can.
				game._bin_ring(down, Doodle.INK, 2.5)
				game._bin_ring(down + 0.025, Color(1, 1, 1, 0.9), 3.0)
			game._bin_back_rim(8.0, DeskDoodles.METAL)
		"gold":
			pen = Doodle.GOLD_EDGE
			game.draw_colored_polygon(body, GILT)
			for i in range(-4, 17):  # The mesh again, in gilt wire.
				for slant in [0.25, -0.25]:
					var wire := PackedVector2Array()
					for step in 21:
						var across: float = i / 16.0 + slant * step / 20.0
						if across >= 0.0 and across <= 1.0:
							wire.append(game._bin_front(across, step / 20.0))
					if wire.size() > 1:
						game.draw_polyline(wire, Color(Doodle.GOLD_EDGE, 0.38), 2.0, true)
			Doodle.arc(game, center, game._mouth_radii(), PI, TAU, pen, 9.0, 4)
			Doodle.arc(game, center, game._mouth_radii(), PI, TAU, Doodle.GOLD, 5.0, 4)
	Doodle.line(game, body[0], body[25], pen, 3.5, 1)  # Left side, rim to floor.
	Doodle.line(game, body[12], body[13], pen, 3.5, 2)
	var floor_width := (game._floor_point(1.0).x - game._floor_point(0.0).x) / 2.0
	Doodle.arc(game, Vector2(360, Game.BIN_BOTTOM), Vector2(floor_width, Game.FLOOR_DIP), 0, PI, pen, 3.5, 3)
	if look == "gold":
		game._bin_ring(0.95, Doodle.GOLD, 9.0)
		game._bin_ring(0.935, pen, 2.0)
		for across in [0.14, 0.86]:  # Two little ball feet.
			var foot := game._floor_point(across) + Vector2(0, 9)
			game.draw_circle(foot, 9.0, Doodle.GOLD)
			game.draw_arc(foot, 9.0, 0, TAU, 16, pen, 2.0, true)
	elif look == "metal":
		Doodle.arc(game, Vector2(360, Game.BIN_BOTTOM + 7), Vector2(floor_width - 4, Game.FLOOR_DIP), 0.15, PI - 0.15, pen, 2.0, 6)


## A line down the front of the bin, rim to floor.
static func _seam(game: Game, across: float, color: Color, width: float) -> void:
	var points := PackedVector2Array()
	for i in 9:
		points.append(game._bin_front(across, i / 8.0))
	game.draw_polyline(points, color, width, true)


## The box's corners: the back wall's top, then where the front lip meets each side.
static func _box_corners(game: Game) -> Dictionary:
	var left := game.mouth_left()
	var right := game.mouth_right()
	var down := BOX_LIP / (Game.BIN_BOTTOM - Game.BIN_TOP)
	return {back_left = Vector2(left + 8, Game.BIN_TOP - BOX_BACK), back_right = Vector2(right - 8, Game.BIN_TOP - BOX_BACK),
			left = Vector2(left, Game.BIN_TOP).lerp(game._floor_point(0.0), down),
			right = Vector2(right, Game.BIN_TOP).lerp(game._floor_point(1.0), down)}


## A cardboard archive box: its inside back wall, the front face, open flaps and a label.
static func _box_back(game: Game) -> void:
	var c := _box_corners(game)
	var face := PackedVector2Array([c.left, c.right])
	for i in 13:
		face.append(game._floor_point(1.0 - i / 12.0))
	game.draw_colored_polygon(face, CARD)
	game.draw_colored_polygon(PackedVector2Array([c.back_left, c.back_right, c.right, c.left]), CARD_INSIDE)
	for side in [[c.back_left, c.left, -1.0], [c.back_right, c.right, 1.0]]:  # The side flaps, folded out.
		var out := Vector2(side[2] * 38.0, 0)
		var flap := PackedVector2Array([side[0], side[0] + out + Vector2(0, 14), side[1] + out + Vector2(0, 18), side[1]])
		game.draw_colored_polygon(flap, CARD)
		for i in 3:
			Doodle.line(game, flap[i], flap[i + 1], Doodle.INK, 2.5, 30 + i + int(side[2]))
	Doodle.line(game, c.back_left, c.back_right, Doodle.INK, 3.0, 1)
	Doodle.line(game, c.back_left, c.left, Doodle.INK, 3.0, 2)
	Doodle.line(game, c.back_right, c.right, Doodle.INK, 3.0, 3)
	Doodle.line(game, c.left, game._floor_point(0.0), Doodle.INK, 3.5, 4)
	Doodle.line(game, c.right, game._floor_point(1.0), Doodle.INK, 3.5, 5)
	var floor_width := (game._floor_point(1.0).x - game._floor_point(0.0).x) / 2.0
	Doodle.arc(game, Vector2(360, Game.BIN_BOTTOM), Vector2(floor_width, Game.FLOOR_DIP), 0, PI, Doodle.INK, 3.5, 6)
	for x in [-1.0, 1.0]:  # Hand holes.
		var hole := Vector2(360 + x * floor_width * 0.62, Game.BIN_TOP + 92)
		game.draw_line(hole + Vector2(-24, 0), hole + Vector2(24, 0), CARD_EDGE, 16.0)
		game.draw_line(hole + Vector2(-22, -9), hole + Vector2(22, -9), Color(Doodle.INK, 0.7), 2.0, true)
	var label := Rect2(270, Game.BIN_TOP + 170, 180, 70)
	game.draw_rect(label, Color("fffdf5"))
	game.draw_rect(label, Doodle.INK, false, 2.0)
	Doodle.text(game, "ARCHIVE", label.get_center() + Vector2(0, -10), 28, Color(Doodle.INK, 0.8))
	game.draw_line(label.position + Vector2(22, 52), label.end - Vector2(22, 18), Color(Doodle.INK, 0.35), 1.5)


## The front lip, over the balls.
static func front(game: Game, canvas: CanvasItem, look: String) -> void:
	var center := Vector2(360, Game.BIN_TOP)
	match look:
		"wicker":  # A thick braided rim.
			var rim := game._rim_points(2.0)
			Doodle.arc(canvas, center + Vector2(0, 2), game._mouth_radii(), 0, PI, Doodle.INK, 15.0, 5)
			canvas.draw_polyline(rim, WICKER_RIM, 10.0, true)
			for i in range(1, 24):
				canvas.draw_line(rim[i] + Vector2(-4, -5), rim[i] + Vector2(4, 5), CARD_EDGE, 2.0, true)
		"metal":  # A rolled rim, like a tube.
			Doodle.arc(canvas, center, game._mouth_radii(), 0, PI, Doodle.INK, 13.0, 5)
			canvas.draw_polyline(game._rim_points(0.0), DeskDoodles.METAL, 8.0, true)
			canvas.draw_polyline(game._rim_points(-2.0).slice(2, 23), Color(1, 1, 1, 0.9), 2.0, true)
		"box":  # A straight cardboard edge with its wavy middle showing.
			var c := _box_corners(game)
			var drop := Vector2(0, BOX_LIP_WIDE)
			canvas.draw_colored_polygon(PackedVector2Array([c.left, c.right, c.right + drop, c.left + drop]), CARD)
			var wave := PackedVector2Array()
			for i in 61:
				wave.append(c.left.lerp(c.right, i / 60.0) + Vector2(0, 8 + (4.0 if i % 2 else -4.0)))
			canvas.draw_polyline(wave, CARD_EDGE, 1.5, true)
			Doodle.line(canvas, c.left, c.right, Doodle.INK, 3.0, 7)
			Doodle.line(canvas, c.left + drop, c.right + drop, Doodle.INK, 2.5, 8)
		"gold":
			var band := game._rim_points(-2.0)
			var lower := game._rim_points(Game.MESH_BAND_HEIGHT + 2)
			lower.reverse()
			canvas.draw_colored_polygon(band + lower, Doodle.GOLD)
			canvas.draw_polyline(game._rim_points(3.0).slice(2, 23), Doodle.GOLD_SHINE, 4.0, true)
			Doodle.arc(canvas, center + Vector2(0, -2), game._mouth_radii(), 0, PI, Doodle.GOLD_EDGE, 3.5, 5)
			Doodle.arc(canvas, center + Vector2(0, Game.MESH_BAND_HEIGHT + 2), game._mouth_radii(), 0.03, PI - 0.03, Doodle.GOLD_EDGE, 3.0, 6)
			var points := game._rim_points(6.0)
			for i in [4, 9, 19]:
				BigPaper._sparkle(canvas, points[i], 11.0)


## A small drawing of a bin for the hallway, this wide.
static func icon(canvas: CanvasItem, look: String, center: Vector2, width: float) -> void:
	var half := width / 2.0
	var tall := width * 1.05
	var top := center.y - tall / 2.0
	var oval := Vector2(half, width * 0.13)
	var body := PackedVector2Array([Vector2(center.x - half, top), Vector2(center.x + half, top),
			Vector2(center.x + half * 0.74, top + tall), Vector2(center.x - half * 0.74, top + tall)])
	var pen := Doodle.GOLD_EDGE if look == "gold" else Doodle.INK
	var fill: Color = {"mesh": Color.WHITE, "wicker": WICKER, "metal": TIN, "box": CARD, "gold": GILT}.get(look, Color.WHITE)
	canvas.draw_colored_polygon(body, fill)
	var across := func(t: float, down: float) -> Vector2: return body[0].lerp(body[1], t).lerp(body[3].lerp(body[2], t), down)
	match look:
		"mesh", "gold":
			for i in range(-2, 8):
				for slant in [0.3, -0.3]:
					var from := clampf(i / 6.0, 0.0, 1.0)
					var to: float = clampf(i / 6.0 + slant, 0.0, 1.0)
					if from != to:
						canvas.draw_line(across.call(from, (from - i / 6.0) / slant), across.call(to, (to - i / 6.0) / slant),
								Color(pen, 0.45), 1.5, true)
		"wicker":
			for row in range(1, 7):
				for i in 8:
					if (i + row) % 2 == 0:
						canvas.draw_line(across.call(i / 8.0, row / 7.0), across.call((i + 1) / 8.0, row / 7.0), CARD_EDGE, 3.0)
		"metal":
			for i in range(1, 8):
				canvas.draw_line(across.call(i / 8.0, 0.05), across.call(i / 8.0, 0.95), Color(Doodle.INK, 0.35), 1.5, true)
			for down in [0.3, 0.72]:
				canvas.draw_line(across.call(0.0, down), across.call(1.0, down), Doodle.INK, 2.0, true)
		"box":
			canvas.draw_rect(Rect2(center + Vector2(-width * 0.24, -width * 0.02), Vector2(width * 0.48, width * 0.26)), Color.WHITE)
			canvas.draw_rect(Rect2(center + Vector2(-width * 0.24, -width * 0.02), Vector2(width * 0.48, width * 0.26)), pen, false, 1.5)
			canvas.draw_line(center + Vector2(-width * 0.15, -width * 0.2), center + Vector2(width * 0.15, -width * 0.2), CARD_EDGE, width * 0.08)
	for i in 4:
		if look == "box" or i != 0:
			Doodle.line(canvas, body[i], body[(i + 1) % 4], pen, 2.5, 20 + i)
	if look == "box":  # Flaps.
		for side in [-1.0, 1.0]:
			var corner := Vector2(center.x + side * half, top)
			canvas.draw_polyline(PackedVector2Array([corner, corner + Vector2(side * width * 0.2, -width * 0.14),
					corner + Vector2(-side * width * 0.22, -width * 0.14), corner + Vector2(-side * width * 0.06, 0)]), pen, 2.0, true)
		return
	var band: Color = {"mesh": Game.MESH_BAND, "wicker": WICKER_RIM, "metal": DeskDoodles.METAL, "gold": Doodle.GOLD}.get(look, Game.MESH_BAND)
	var at := Vector2(center.x, top)
	Doodle.arc(canvas, at, oval, 0, TAU, pen, maxf(5.0, width * 0.08), 9)
	Doodle.arc(canvas, at, oval, 0, TAU, band, maxf(2.0, width * 0.045), 9)
	if look == "gold":
		BigPaper._sparkle(canvas, at + Vector2(half * 0.75, oval.y * 0.7), width * 0.12)
