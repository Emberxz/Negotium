## Everything else on the page that's worth baking: the shelf, the in-tray, doodles in the margins, papers and marks.
## Each one draws around its own middle, at 0, 0.
extends RefCounted

const LEAD := Color(Ink.GRAPHITE, 0.5)


static func _lead(canvas: CanvasItem, points: Array, seed: int, width := 2.2) -> void:
	var path := PackedVector2Array()
	for i in points.size() - 1:
		path.append_array(Brush.hand_line(points[i], points[i + 1], seed + i, 0.4))
	Brush.stroke(canvas, path, LEAD, width, seed, "pencil")


## The shelf the desk items stand on. 0, 0 is the back left corner of its top.
static func shelf(canvas: CanvasItem) -> void:
	var top := PackedVector2Array([Vector2(12, 0), Vector2(448, 0), Vector2(460, 20), Vector2(0, 20)])
	var face := Rect2(0, 20, 460, 24)
	var under := PackedVector2Array([Vector2(8, 44), Vector2(466, 44), Vector2(466, 53), Vector2(18, 53)])
	Brush.hatch(canvas, under, -0.85, 4.5, Color(Ink.BLUE, 0.7), 1.3, 3)
	Brush.hatch(canvas, under, 0.6, 5.5, Color(Ink.BLUE, 0.5), 1.2, 4)
	canvas.draw_colored_polygon(top, Ink.PAPER)
	canvas.draw_rect(face, Ink.PAPER)
	Brush.hatch(canvas, PackedVector2Array([Vector2(380, 21), Vector2(459, 21), Vector2(459, 43), Vector2(366, 43)]), -0.85, 4.6, Color(Ink.BLUE, 0.6), 1.2, 6)
	for i in 3:  # Grain along the front edge.
		var grain := PackedVector2Array()
		for x in range(6 + i * 20, 454 - i * 34, 8):
			grain.append(Vector2(x, 25 + i * 6 + sin(x / 33.0 + i * 3.0) * 1.8))
		Brush.stroke(canvas, grain, Color(Ink.BLUE, 0.45), 1.3, i)
	for i in 4:
		Brush.line(canvas, top[i], top[(i + 1) % 4], Ink.BLUE, 2.8, 100 + i)
	Brush.line(canvas, Vector2(0, 44), Vector2(460, 44), Ink.DARK, 3.4, 105)
	Brush.line(canvas, Vector2(0, 20), Vector2(0, 44), Ink.BLUE, 2.8, 106)
	Brush.line(canvas, Vector2(460, 20), Vector2(460, 44), Ink.BLUE, 2.8, 107)


## The wire in-tray behind its sheets. 0, 0 is the middle of its bottom edge.
static func tray_back(canvas: CanvasItem) -> void:
	var front := PackedVector2Array([Vector2(-82, -46), Vector2(82, -46), Vector2(72, 0), Vector2(-72, 0)])
	Brush.shade(canvas, Brush.moved(front, Vector2(9, 9)), 40, 7)
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(-82, -46), Vector2(-64, -70), Vector2(64, -70), Vector2(82, -46), Vector2(72, 0), Vector2(-72, 0)]), Ink.PAPER)
	Brush.line(canvas, Vector2(-64, -70), Vector2(64, -70), Ink.BLUE, 2.2, 25)
	Brush.line(canvas, Vector2(-82, -46), Vector2(-64, -70), Ink.BLUE, 2.2, 26)
	Brush.line(canvas, Vector2(82, -46), Vector2(64, -70), Ink.BLUE, 2.2, 27)


static func tray_front(canvas: CanvasItem) -> void:
	var front := PackedVector2Array([Vector2(-82, -46), Vector2(82, -46), Vector2(72, 0), Vector2(-72, 0)])
	for i in range(1, 9):
		var t := i / 9.0
		Brush.line(canvas, front[0].lerp(front[1], t), front[3].lerp(front[2], t), Ink.BLUE, 1.8, i)
	Brush.line(canvas, front[0].lerp(front[3], 0.5), front[1].lerp(front[2], 0.5), Ink.BLUE, 1.8, 19)
	for i in 4:
		Brush.line(canvas, front[i], front[(i + 1) % 4], Ink.DARK, 3.8, 21 + i)


## The pencil ring you throw from, with the paper's shadow in it.
static func throw_spot(canvas: CanvasItem) -> void:
	Brush.hatch(canvas, Brush.oval(Vector2(8, 0), Vector2(60, 13)), -0.2, 4.0, Color(Ink.BLUE, 0.7), 1.4, 71, "pen", 4.0)
	Brush.stroke(canvas, Brush.oval(Vector2.ZERO, Vector2(84, 20), 48).slice(3, 47), Color(Ink.GRAPHITE, 0.6), 2.4, 70, "pencil")


# Doodles in the margins, in light pencil so they stay behind the game.

static func doodle_plane(canvas: CanvasItem) -> void:
	var loop := PackedVector2Array()
	for i in 60:
		var t := i / 59.0
		loop.append(Vector2(-124 + t * 214, 6 - 12 * sin(t * PI)) + Vector2(sin(t * TAU) * -62, (1.0 - cos(t * TAU)) * -19))
	for i in range(0, 58, 4):
		Brush.stroke(canvas, loop.slice(i, i + 3), LEAD, 1.8, i, "pencil", 1.0)
	_lead(canvas, [Vector2(140, -16), Vector2(98, -10), Vector2(110, -2), Vector2(140, -16), Vector2(114, 12), Vector2(110, -2)], 5)


static func doodle_box(canvas: CanvasItem) -> void:
	var box := Vector2(-25, -11)
	_lead(canvas, [box, box + Vector2(36, 0), box + Vector2(36, 36), box + Vector2(0, 36), box], 11)
	_lead(canvas, [box, box + Vector2(14, -14), box + Vector2(50, -14), box + Vector2(36, 0)], 12)
	_lead(canvas, [box + Vector2(50, -14), box + Vector2(50, 22), box + Vector2(36, 36)], 13)
	Brush.hatch(canvas, PackedVector2Array([box + Vector2(36, 0), box + Vector2(50, -14), box + Vector2(50, 22), box + Vector2(36, 36)]), 0.9, 4, LEAD, 1.6, 14, "pencil")


## Noughts and crosses, against nobody.
static func doodle_noughts(canvas: CanvasItem) -> void:
	var grid := Vector2(-27, -27)
	for i in [1, 2]:
		_lead(canvas, [grid + Vector2(i * 18, 0), grid + Vector2(i * 18, 54)], 20 + i)
		_lead(canvas, [grid + Vector2(0, i * 18), grid + Vector2(54, i * 18)], 23 + i)
	for spot in [Vector2(9, 9), Vector2(27, 27), Vector2(45, 9)]:
		_lead(canvas, [grid + spot + Vector2(-5, -5), grid + spot + Vector2(5, 5)], 30)
		_lead(canvas, [grid + spot + Vector2(5, -5), grid + spot + Vector2(-5, 5)], 31)
	for spot in [Vector2(27, 9), Vector2(9, 45)]:
		Brush.stroke(canvas, Brush.oval(grid + spot, Vector2(6, 6), 14) + PackedVector2Array([grid + spot + Vector2(6, 0)]), LEAD, 2.0, 32, "pencil")


static func doodle_star(canvas: CanvasItem) -> void:
	var star := []
	for i in 6:
		star.append(Vector2.from_angle(-PI / 2 + TAU * i * 2 / 5.0) * 17)
	_lead(canvas, star, 51)


## Where the mug stood.
static func coffee_ring(canvas: CanvasItem) -> void:
	var brown := Color("a9713f")
	for i in 3:
		var ring := PackedVector2Array()
		for k in 50:
			ring.append(Vector2.from_angle(0.5 + i * 1.7 + k * 0.12 * (1.0 - i * 0.2)) * (74 + sin(k * 0.7 + i) * 0.9 - i * 2.2))
		Brush.stroke(canvas, ring, Color(brown, 0.2 - i * 0.03), 6.0 - i * 1.6, i, "highlighter")
	for spot in [Vector2(-90, -20), Vector2(-83, 6)]:
		canvas.draw_colored_polygon(Brush.oval(spot, Vector2(3.4, 3), 16), Color(brown, 0.22))


static func hole(canvas: CanvasItem) -> void:
	Brush.dot(canvas, Vector2.ZERO, 11, Color("ded9cb"))
	Brush.arc(canvas, Vector2.ZERO, Vector2(10.5, 10.5), PI * 0.95, PI * 1.75, Color(0.3, 0.27, 0.2, 0.35), 2.4, 3)


## The page's bottom-left corner folded over, showing the desk. 0, 0 is the corner of the page.
## The smaller corner on the right, with a clean sheet under it.
static func peel_new(canvas: CanvasItem) -> void:
	var reach := PageTear.SIZE
	var along := Vector2(-reach, 0)
	var up := Vector2(0, -reach)
	var flap := PackedVector2Array([along, up, Vector2(-reach, -reach) * 0.82])
	canvas.draw_colored_polygon(PackedVector2Array([Vector2.ZERO, along, up]), Ink.PAPER)
	canvas.draw_colored_polygon(flap, PageTear.UNDERSIDE)
	Brush.shade(canvas, flap, 26, 6)
	for i in 3:
		Brush.line(canvas, flap[i], flap[(i + 1) % 3], Ink.BLUE, 2.8, 160 + i)


static func peel(canvas: CanvasItem) -> void:
	var reach := 114.0
	var along := Vector2(reach, 0)
	var up := Vector2(0, -reach)
	var flap := PackedVector2Array([along, up, Vector2(reach, -reach) * 0.82])
	canvas.draw_colored_polygon(PackedVector2Array([Vector2.ZERO, along, up]), Color("e9e4d6"))
	Brush.shade(canvas, Brush.moved(flap, Vector2(6, 2)), 30, 3)
	canvas.draw_colored_polygon(flap, Color.WHITE)
	Brush.shade(canvas, flap, 34, 4)
	for i in 3:
		Brush.line(canvas, flap[i], flap[(i + 1) % 3], Ink.BLUE, 2.8, 150 + i)


## A paper memo with a folded corner, 100 tall.
static func memo(canvas: CanvasItem) -> void:
	var sheet := PackedVector2Array([Vector2(-42, -50), Vector2(42, -50), Vector2(42, 30), Vector2(22, 50), Vector2(-42, 50)])
	Brush.shade(canvas, Brush.moved(sheet, Vector2(7, 8)), 52, 3, 0.9)
	canvas.draw_colored_polygon(sheet, Color.WHITE)
	for i in 5:
		Brush.line(canvas, sheet[i], sheet[(i + 1) % 5], Ink.BLUE, 3.4, 10 + i)
	Brush.line(canvas, Vector2(42, 30), Vector2(22, 30), Ink.BLUE, 2.6, 17)
	Brush.line(canvas, Vector2(22, 50), Vector2(22, 30), Ink.BLUE, 2.6, 18)
	Ink.words(canvas, "MEMO", Vector2(0, -32), 25, Ink.RED, 3)
	for i in 3:  # Writing too small to read.
		var row := PackedVector2Array()
		for x in range(0, 23 - (9 if i == 2 else 0)):
			row.append(Vector2(-31 + x * 2.8, -6 + i * 16 + sin(x * 1.9 + i) * 3.4))
		Brush.stroke(canvas, row, Ink.BLUE, 2.1, i)


## An empty place on the shelf or for a memo: dashed pencil.
static func slot(canvas: CanvasItem) -> void:
	var corners := Brush.box(Rect2(-40, -40, 80, 80))
	for side in 4:
		for i in 6:
			var from: Vector2 = corners[side].lerp(corners[(side + 1) % 4], (i + 0.12) / 6.0)
			Brush.line(canvas, from, corners[side].lerp(corners[(side + 1) % 4], (i + 0.72) / 6.0), Color(Ink.GRAPHITE, 0.6), 2.4, side * 6 + i, "pencil")
	Brush.line(canvas, Vector2(-10, 0), Vector2(10, 1), Color(Ink.GRAPHITE, 0.6), 3.0, 3, "pencil")
	Brush.line(canvas, Vector2(0, -10), Vector2(1, 10), Color(Ink.GRAPHITE, 0.6), 3.0, 4, "pencil")


static func clip(canvas: CanvasItem) -> void:
	Brush.clip(canvas, Vector2.ZERO, 2.0)


## The desk calendar with nothing written on it, 116 by 124.
static func calendar(canvas: CanvasItem) -> void:
	var sheet := Rect2(-58, -62, 116, 124)
	Brush.shade(canvas, Brush.moved(Brush.box(sheet), Vector2(7, 8)), 40, 9)
	canvas.draw_rect(sheet, Color.WHITE)
	Brush.hatch(canvas, Brush.box(Rect2(-56, -60, 112, 32)), -0.85, 5.0, Color(Ink.RED, 0.34), 1.3, 4)
	Brush.line(canvas, Vector2(-58, -27), Vector2(58, -27), Ink.RED, 2.8, 3)
	Brush.outline(canvas, Brush.box(sheet), 3.0, 60)
	for x in [-32, 32]:
		Brush.arc(canvas, Vector2(x, -62), Vector2(6, 9), PI * 0.6, TAU * 1.1, Ink.BLUE, 3.0, x)


static func ribbon(canvas: CanvasItem) -> void:
	for side in [-1.0, 1.0]:
		var tail := PackedVector2Array([Vector2(side * 4, 24), Vector2(side * 30, 18), Vector2(side * 38, 66), Vector2(side * 22, 55), Vector2(side * 8, 70)])
		Brush.color_in(canvas, tail, Color("ff8f80"), 3, 9.0)
		Brush.hatch(canvas, tail, -0.8, 4.0, Ink.RED, 1.8, 4)
		Brush.outline(canvas, tail, 3.0, 5, Ink.RED)
	var edge := PackedVector2Array()
	for i in 28:
		edge.append(Vector2.from_angle(TAU * i / 28.0) * (40.0 if i % 2 else 34.0))
	Brush.color_in(canvas, edge, Ink.YELLOW, 3, 14.0)
	Brush.shade(canvas, edge, 46, 6)
	Brush.outline(canvas, edge, 3.2, 5)
	Brush.arc(canvas, Vector2.ZERO, Vector2(24, 24), 0, TAU + 0.4, Ink.BLUE, 2.4, 6)
	Brush.star(canvas, Vector2.ZERO, 15, Color.WHITE)


static func padlock(canvas: CanvasItem) -> void:
	Brush.arc(canvas, Vector2(0, -10), Vector2(15, 20), PI, TAU, Color(Ink.GRAPHITE, 0.9), 5.0, 3)
	var body := Brush.box(Rect2(-24, -10, 48, 38))
	canvas.draw_colored_polygon(body, Ink.PAPER)
	Brush.hatch(canvas, body, -0.7, 3.4, Color(Ink.GRAPHITE, 0.6), 3.4, 3, "pencil")
	Brush.outline(canvas, body, 3.6, 5, Color(Ink.GRAPHITE, 0.95))
	Brush.dot(canvas, Vector2(0, 7), 5, Ink.GRAPHITE)
	Brush.line(canvas, Vector2(0, 7), Vector2(0, 18), Ink.GRAPHITE, 4.0)


static func check(canvas: CanvasItem) -> void:
	for i in 2:
		Brush.path(canvas, PackedVector2Array([Vector2(-22, 1 + i), Vector2(-5, 19), Vector2(26, -23 + i * 2)]), Ink.RED, 6.0 - i * 2.4, 3 + i)


static func arrow_left(canvas: CanvasItem) -> void:
	for i in 2:
		Brush.line(canvas, Vector2(-26, i), Vector2(28, 2 - i), Ink.DARK, 4.6 - i * 2, 3 + i)
	Brush.path(canvas, PackedVector2Array([Vector2(-8, -17), Vector2(-27, 0), Vector2(-7, 17)]), Ink.DARK, 4.6, 4)


static func certificate(canvas: CanvasItem) -> void:
	var sheet := Brush.box(Rect2(-50, -36, 100, 72))
	Brush.shade(canvas, Brush.moved(sheet, Vector2(6, 7)), 34, 9)
	canvas.draw_colored_polygon(sheet, Color.WHITE)
	Brush.outline(canvas, sheet, 3.0, 4)
	Brush.path(canvas, Brush.box(Rect2(-43, -29, 86, 58)) + PackedVector2Array([Vector2(-43, -29)]), Color(Ink.BLUE, 0.6), 1.5, 5)
	Brush.line(canvas, Vector2(-26, -17), Vector2(26, -17), Ink.BLUE, 4.0, 3)
	for y in [-4, 7]:
		Brush.line(canvas, Vector2(-34, y), Vector2(16, y), Color(Ink.BLUE, 0.7), 1.8, 4 + y)
	for side in [-1.0, 1.0]:
		Brush.path(canvas, PackedVector2Array([Vector2(28 + side * 3, 18), Vector2(28 + side * 9, 42), Vector2(28 + side * 2, 36)]), Ink.RED, 2.4, 6)
	Brush.disc(canvas, Vector2(28, 13), Vector2(12, 12), Color("ff8f80"), 6, 2.8, Ink.RED)


## A folded paper airplane pointing up, 100 tall, with room for its number.
static func airplane(canvas: CanvasItem) -> void:
	var nose := Vector2(0, -56)
	var left := Vector2(-42, 45)
	var right := Vector2(42, 45)
	var tail := Vector2(0, 25)
	var all := PackedVector2Array([nose, right, tail, left])
	canvas.draw_colored_polygon(all, Color.WHITE)
	Brush.hatch(canvas, PackedVector2Array([nose, right, tail]), -0.85, 4.6, Color(Ink.BLUE, 0.6), 1.3, 4)
	Brush.outline(canvas, all, 4.0, 5, Ink.DARK)
	Brush.line(canvas, nose, tail, Color(Ink.BLUE, 0.8), 2.2, 4)


## A sealed envelope, 100 wide.
static func envelope(canvas: CanvasItem) -> void:
	var sheet := Brush.box(Rect2(-50, -33, 100, 66))
	canvas.draw_colored_polygon(sheet, Color.WHITE)
	Brush.shade(canvas, sheet, 40, 4, 0.8)
	Brush.path(canvas, PackedVector2Array([Vector2(-50, -33), Vector2(0, 5), Vector2(50, -33)]), Ink.BLUE, 2.8, 5)
	Brush.outline(canvas, sheet, 3.8, 6, Ink.DARK)


# Little marks that tell special papers apart, about 30 across.

static func mark_receipt(canvas: CanvasItem) -> void:
	var slip := PackedVector2Array([Vector2(-10, -14), Vector2(10, -14), Vector2(10, 13), Vector2(5, 9), Vector2(0, 14), Vector2(-5, 9), Vector2(-10, 13)])
	canvas.draw_colored_polygon(slip, Color.WHITE)
	Brush.outline(canvas, slip, 2.0, 3)
	for y in [-8.0, -2.0, 4.0]:
		Brush.line(canvas, Vector2(-6, y), Vector2(6, y), Ink.BLUE, 1.8, 3)


## The Rubber Stamp's print, for a ball reaching 50 from its middle: a ring over the number and a solid box under it, with
## the x3 left out of the ink so the ball's own color shows through. White is ink, for the game to color, and black is bare
## paper. tools/bake_ink.gd wears it.
static func stamp_print(canvas: CanvasItem) -> void:
	canvas.draw_arc(Vector2.ZERO, 42, PI * 0.93, PI * 2.03, 60, Color.WHITE, 3.8)
	canvas.draw_set_transform(Vector2(0, 22), -0.11)
	var box := Rect2(-31, -14.5, 62, 29)
	canvas.draw_rect(box, Color.WHITE)
	for x in [box.position.x, box.end.x]:  # Rubber wears round at the corners.
		for y in [box.position.y, box.end.y]:
			var inward := Vector2(-signf(x), -signf(y)) * 3.5
			canvas.draw_colored_polygon(PackedVector2Array([Vector2(x, y), Vector2(x + inward.x, y), Vector2(x, y + inward.y)]), Color.BLACK)
	Ink.words(canvas, "x3", Vector2(0, 0), 32, Color.BLACK, 3)
	canvas.draw_set_transform(Vector2.ZERO)


## Folded legs and two eyes on top, for the Origami Frog's ball reaching 50 from its middle.
static func mark_frog(canvas: CanvasItem) -> void:
	for side in [-1.0, 1.0]:
		var leg := PackedVector2Array([Vector2(side * 38, 14), Vector2(side * 66, 26), Vector2(side * 50, 38), Vector2(side * 70, 52), Vector2(side * 30, 42)])
		canvas.draw_colored_polygon(leg, Ink.GREEN.lerp(Color.WHITE, 0.25))
		Brush.outline(canvas, leg, 3.4, 5, Ink.DARK)
		Brush.disc(canvas, Vector2(side * 25, -45), Vector2(13, 13), Ink.GREEN, 4, 3.4, Ink.DARK)
		Brush.dot(canvas, Vector2(side * 25, -46), 5.0, Ink.DARK)


## A second sheet sticking out behind, purple with carbon, for the Carbon Paper's ball reaching 50 from its middle.
static func mark_carbon(canvas: CanvasItem) -> void:
	var sheet := PackedVector2Array([Vector2(8, -58), Vector2(60, -46), Vector2(58, 8), Vector2(40, 34), Vector2(0, -30)])
	canvas.draw_colored_polygon(sheet, Color("8d7bd8"))
	Brush.hatch(canvas, sheet, -0.8, 4.2, Color(Ink.DARK, 0.75), 1.9, 6)
	Brush.outline(canvas, sheet, 3.2, 5, Ink.DARK)


## The old envelope things arrive in: tied with string, its list of names crossed off. 0, 0 is its middle, 440 across.
static func mail(canvas: CanvasItem) -> void:
	var sheet := Brush.box(Rect2(-220, -150, 440, 300))
	Brush.shade(canvas, Brush.moved(sheet, Vector2(10, 11)), 44, 9)
	Brush.color_in(canvas, sheet, Color("ffc26b"), 5, 20.0, 0.06)
	Brush.shade(canvas, sheet, 60, 7, 0.7)
	Brush.line(canvas, Vector2(-218, -86), Vector2(218, -88), Ink.BLUE, 3.4, 8)  # The flap.
	Brush.outline(canvas, sheet, 5.0, 6, Ink.DARK)
	Ink.words(canvas, "INTER-OFFICE MAIL", Vector2(-46, -118), 31, Ink.DARK, 4)
	for y in [-112.0, -58.0]:  # The string and its two paper buttons.
		Brush.disc(canvas, Vector2(172, y), Vector2(14, 14), Color("ff8f80"), int(y), 3.0, Ink.RED)
	var string := PackedVector2Array()
	for i in 34:
		var t := TAU * i / 17.0
		string.append(Vector2(172, -85) + Vector2(sin(t * 2.0) * 13.0, cos(t) * 41.0))
	string.append_array([Vector2(150, -24), Vector2(158, -4)])
	Brush.stroke(canvas, string, Ink.RED, 2.4, 4)
	for hole in [Vector2(-196, 122), Vector2(196, 122), Vector2(0, 134)]:
		Brush.dot(canvas, hole, 8, Color("ded9cb"))
		Brush.arc(canvas, hole, Vector2(8, 8), 0, TAU, Ink.BLUE, 2.0, 3)
	for row in 5:
		Brush.line(canvas, Vector2(-196, -62 + row * 33), Vector2(130, -62 + row * 33), Color(Ink.BLUE, 0.7), 1.8, row)
	Brush.line(canvas, Vector2(-34, -64), Vector2(-34, 71), Color(Ink.BLUE, 0.7), 1.8, 9)
	var names := ["Dana", "Gary", "Kim", "Facilities", "HR", "the intern", "Gary again", "You"]
	for i in names.size():
		var spot := Vector2(-116 if i % 2 == 0 else 48, -46 + i / 2 * 33)
		var yours := i == names.size() - 1
		Ink.words(canvas, names[i], spot, 25, Ink.DARK if yours else Ink.BLUE, 4 if yours else 1)
		if yours:
			Brush.arc(canvas, spot, Vector2(40, 17), 0.4, TAU + 0.9, Ink.RED, 3.2, 5)
		else:
			Brush.line(canvas, spot + Vector2(-52, 3), spot + Vector2(54, -3), Ink.DARK, 2.6, i + 3)


static func mark_bubble(canvas: CanvasItem) -> void:
	Brush.dot(canvas, Vector2.ZERO, 8, Color("d8ecff"))
	Brush.arc(canvas, Vector2.ZERO, Vector2(8, 8), 0, TAU + 0.4, Ink.BLUE, 1.9, 4)
	Brush.arc(canvas, Vector2.ZERO, Vector2(4.6, 4.6), PI * 1.05, PI * 1.5, Ink.BLUE, 1.5, 5)


static func sparkle(canvas: CanvasItem) -> void:
	Brush.sparkle(canvas, Vector2.ZERO, 24)


static func star(canvas: CanvasItem) -> void:
	Brush.star(canvas, Vector2.ZERO, 24)


## A paper crown, 100 wide, standing on 0, 0.
static func crown(canvas: CanvasItem) -> void:
	var points := PackedVector2Array([Vector2(-46, 0), Vector2(-52, -44), Vector2(-24, -22), Vector2(0, -56), Vector2(24, -22), Vector2(52, -44), Vector2(46, 0)])
	Brush.color_in(canvas, points, Ink.YELLOW, 3, 13.0)
	Brush.shade(canvas, points, 50, 5)
	Brush.outline(canvas, points, 4.6, 6, Ink.DARK)
	for jewel in [Vector2(-25, -9), Vector2(0, -10), Vector2(25, -9)]:
		Brush.dot(canvas, jewel, 5, Ink.RED)


## A red ribbon tied in a bow, 100 wide.
static func bow(canvas: CanvasItem) -> void:
	for side in [-1.0, 1.0]:
		for part in [[Vector2.ZERO, Vector2(side * 30, 27), Vector2(side * 17, 25), Vector2(side * 12, 40)],
				[Vector2.ZERO, Vector2(side * 24, -27), Vector2(side * 50, -20), Vector2(side * 48, 6), Vector2(side * 24, 10)]]:
			var points := PackedVector2Array(part)
			Brush.color_in(canvas, points, Color("ff8f80"), 4, 10.0)
			Brush.hatch(canvas, points, -0.8, 4.4, Ink.RED, 1.6, 5)
			Brush.outline(canvas, points, 3.4, 6, Ink.RED)
	Brush.disc(canvas, Vector2.ZERO, Vector2(10, 10), Color("ff8f80"), 6, 3.2, Ink.RED)



## A round dot, white so it can be any color.
static func dot(canvas: CanvasItem) -> void:
	Brush.dot(canvas, Vector2.ZERO, 10, Color.WHITE)


# Torn bits of paper that fly off a merge.

static func scrap_0(canvas: CanvasItem) -> void:
	_scrap(canvas, [Vector2(-9, -6), Vector2(3, -10), Vector2(10, 2), Vector2(-2, 8)])


static func scrap_1(canvas: CanvasItem) -> void:
	_scrap(canvas, [Vector2(-10, 1), Vector2(-1, -8), Vector2(9, -3), Vector2(5, 9), Vector2(-5, 6)])


static func scrap_2(canvas: CanvasItem) -> void:
	_scrap(canvas, [Vector2(-7, -9), Vector2(8, -5), Vector2(3, 10)])


static func _scrap(canvas: CanvasItem, corners: Array) -> void:
	canvas.draw_colored_polygon(PackedVector2Array(corners), Color.WHITE)
	Brush.path(canvas, PackedVector2Array(corners + [corners[0]]), Ink.BLUE, 1.7, corners.size())


static func sweat(canvas: CanvasItem) -> void:
	var drop := PackedVector2Array([Vector2(0, -10), Vector2(5, 0), Vector2(3, 5), Vector2(-3, 5), Vector2(-5, 0)])
	canvas.draw_colored_polygon(drop, Ink.SKY)
	Brush.outline(canvas, drop, 1.8, 3)


## A speech bubble 100 by 44 with its tail pointing down.
static func bubble(canvas: CanvasItem) -> void:
	var round_part := Brush.oval(Vector2.ZERO, Vector2(50, 22), 40)
	canvas.draw_colored_polygon(round_part, Color.WHITE)
	Brush.outline(canvas, round_part, 2.6, 5)
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(-8, 18), Vector2(-1, 34), Vector2(8, 18)]), Color.WHITE)
	Brush.path(canvas, PackedVector2Array([Vector2(-8, 21), Vector2(-1, 34), Vector2(8, 21)]), Ink.BLUE, 2.6, 6)


## The board that covers the bin's mouth during a meeting, 436 wide.
## The archive box's own lid, drawn around the same spot as lid.
static func lid_box(canvas: CanvasItem) -> void:
	var card := Ink.ORANGE.lerp(Color.WHITE, 0.45)
	var side := PackedVector2Array([Vector2(214, 6), Vector2(268, -62), Vector2(268, -30), Vector2(214, 42)])
	var front := PackedVector2Array([Vector2(-216, 6), Vector2(214, 6), Vector2(214, 42), Vector2(-216, 42)])
	var top := PackedVector2Array([Vector2(-186, -62), Vector2(268, -62), Vector2(214, 6), Vector2(-216, 6)])
	for i in 3:
		Brush.shape(canvas, [side, front, top][i], card, 50 + i, 4.0, Ink.DARK)
	Brush.shade(canvas, side, 40, 54)
	Brush.shade(canvas, front, 10, 55)


static func lid(canvas: CanvasItem) -> void:
	var size := Vector2(218, 41)
	var under := Brush.oval(Vector2(0, 12), size, 60)
	canvas.draw_colored_polygon(under, Ink.PAPER)
	Brush.hatch(canvas, under, 1.5, 4.0, Color(Ink.BLUE, 0.8), 1.4, 3)
	Brush.outline(canvas, under, 4.0, 4, Ink.DARK)
	var top := Brush.oval(Vector2.ZERO, size, 60)
	canvas.draw_colored_polygon(top, Color.WHITE)
	Brush.shade(canvas, top, 60, 6, 0.8)
	Brush.outline(canvas, top, 4.6, 7, Ink.DARK)


## The spring clip at the top of a clipboard, 170 wide.
static func board_clip(canvas: CanvasItem) -> void:
	var plate := PackedVector2Array([Vector2(-85, 8), Vector2(-60, -14), Vector2(60, -14), Vector2(85, 8), Vector2(85, 28), Vector2(-85, 28)])
	Brush.shade(canvas, Brush.moved(plate, Vector2(5, 7)), 60, 4)
	Brush.shape(canvas, plate, Color("e4e8ef"), 5, 3.6, Ink.DARK)
	Brush.disc(canvas, Vector2(0, -18), Vector2(24, 20), Color("e4e8ef"), 6, 3.4, Ink.DARK)
	Brush.disc(canvas, Vector2(0, -20), Vector2(8, 8), Ink.PAPER, 7, 2.6)


## The box you pack your desk into, 100 wide. Things in it are drawn first.
static func packing_box(canvas: CanvasItem) -> void:
	var front := PackedVector2Array([Vector2(-52, -12), Vector2(52, -12), Vector2(46, 40), Vector2(-46, 40)])
	Brush.shade(canvas, Brush.moved(front, Vector2(7, 7)), 50, 3)
	for side in [-1.0, 1.0]:
		Brush.shape(canvas, PackedVector2Array([Vector2(52 * side, -12), Vector2(74 * side, -28), Vector2(70 * side, -16), Vector2(52 * side, -2)]),
				Ink.ORANGE.lightened(0.35), 5 + int(side), 2.6)
	Brush.shape(canvas, front, Ink.ORANGE.lightened(0.35), 6, 3.6, Ink.DARK)
	Brush.line(canvas, Vector2(-12, 12), Vector2(12, 12), Ink.DARK, 6, 7)
