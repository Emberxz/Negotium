## The desk items, drawn in pen for tools/bake_ink.gd.
extends RefCounted

const METAL := Color("e4e8ef")
const STEEL := Color("c9d3e3")
const SOFT_RED := Color("ff8f80")
const CLAY := Color("ffb866")
const COFFEE := Color("8a5a3a")
const WATER := Color("a9dcff")
const MANILA := Color("fff27a")
const LEAF := Color("8fe57c")


static func item(canvas: CanvasItem, title: String, seed: int) -> bool:
	Brush.hatch(canvas, Brush.oval(Vector2(8, 45), Vector2(44, 5), 24), 0.0, 2.6, Color(Ink.BLUE, 0.7), 1.8, seed)
	match title:
		"Coffee Mug": _mug(canvas, seed)
		"Stapler": _stapler(canvas, seed)
		"Houseplant": _houseplant(canvas, seed)
		"Calculator": _calculator(canvas, seed)
		"Closing Time": _alarm_clock(canvas, seed)
		"Copy Machine": _copier(canvas, seed)
		"Hole Punch": _hole_punch(canvas, seed)
		"Magnet": _magnet(canvas, seed)
		"Neat Freak": _organizer(canvas, seed)
		"Newton's Cradle": _newtons_cradle(canvas, seed)
		"Org Chart": _org_chart(canvas, seed)
		"Overtime Slip": _time_card(canvas, seed)
		"Water Cooler": _water_cooler(canvas, seed)
		"Piggy Bank": _piggy_bank(canvas, seed)
		"Penny Jar": _penny_jar(canvas, seed)
		"Paperweight": _paperweight(canvas, seed)
		"Trophy": _trophy(canvas, seed)
		"Rolodex": _rolodex(canvas, seed)
		"Abacus": _abacus(canvas, seed)
		"Magnifying Glass": _magnifying_glass(canvas, seed)
		"Paper Shredder": _shredder(canvas, seed)
		"Metronome": _metronome(canvas, seed)
		"Stress Ball": _stress_ball(canvas, seed)
		_: return false
	return true


# Each object below draws in the 100 x 100 box, so 0, 0 is the middle and the desk is at y = 44.

static func _mug(canvas: CanvasItem, seed: int) -> void:
	Brush.arc(canvas, Vector2(18, 10), Vector2(15, 16), -PI / 2, PI / 2, Ink.BLUE, 3.0, seed)
	Brush.arc(canvas, Vector2(18, 10), Vector2(8, 9), -PI / 2, PI / 2, Ink.BLUE, 2.0, seed + 1)
	Brush.shape(canvas, PackedVector2Array([Vector2(-30, -16), Vector2(20, -16), Vector2(18, 42), Vector2(-28, 42)]), Color.WHITE, seed)
	Brush.line(canvas, Vector2(-28, 11), Vector2(17, 11), Color("6cc3ff", 0.75), 11, 3, "highlighter")  # A stripe so the mug isn't plain.
	Brush.disc(canvas, Vector2(-5, -16), Vector2(25, 6), COFFEE, seed + 2)
	for x in [-16.0, -2.0]:  # Steam.
		var steam := PackedVector2Array()
		for i in 7:
			steam.append(Vector2(x + sin(i * 1.3) * 4, -26 - i * 4))
		Brush.path(canvas, steam, Ink.GRAPHITE, 2.0)


static func _stapler(canvas: CanvasItem, seed: int) -> void:
	Brush.shape(canvas, _rect(-44, 30, 44, 42), STEEL, seed)
	Brush.shape(canvas, PackedVector2Array([Vector2(-42, 28), Vector2(-40, 6), Vector2(28, 2), Vector2(44, 14), Vector2(44, 28)]), SOFT_RED, seed + 1)
	Brush.line(canvas, Vector2(-36, 18), Vector2(34, 14), Color(Ink.BLUE, 0.4), 1.5, seed + 2)  # The arm's edge.
	Brush.disc(canvas, Vector2(-34, 24), Vector2(5, 5), METAL, seed + 3)


static func _houseplant(canvas: CanvasItem, seed: int) -> void:
	for angle in [-2.5, -2.0, -1.57, -1.15, -0.65]:
		var out := Vector2.from_angle(angle)
		var base := Vector2(0, 4)
		var tip := base + out * (46.0 if absf(angle + 1.57) < 0.1 else 38.0)
		var side := out.orthogonal() * 9.0
		var middle := base.lerp(tip, 0.5)
		Brush.shape(canvas, PackedVector2Array([base, middle + side, tip, middle - side]), LEAF, seed + int(angle * 10))
		Brush.line(canvas, base, tip.lerp(base, 0.2), Color(Ink.BLUE, 0.5), 1.5)
	Brush.shape(canvas, PackedVector2Array([Vector2(-21, 10), Vector2(21, 10), Vector2(15, 43), Vector2(-15, 43)]), CLAY, seed)
	Brush.shape(canvas, _rect(-25, 2, 25, 12), CLAY, seed + 1)


static func _calculator(canvas: CanvasItem, seed: int) -> void:
	Brush.shape(canvas, _rect(-28, -40, 28, 42), METAL, seed)
	Brush.shape(canvas, _rect(-21, -33, 21, -15), Color("d9edcb"), seed + 1, 2.0)
	Ink.words(canvas, "8008", Vector2(2, -24), 14, Ink.BLUE)
	for row in 4:
		for column in 4:
			var key := Rect2(-21 + column * 11.0, -9 + row * 12.0, 9, 8)
			var orange := row == 3 and column == 3
			Brush.shape(canvas, Brush.box(key), Ink.ORANGE if orange else Color.WHITE, row * 4 + column, 1.6)


static func _alarm_clock(canvas: CanvasItem, seed: int) -> void:
	Brush.line(canvas, Vector2(-18, 28), Vector2(-26, 43), Ink.BLUE, 3.0, seed)
	Brush.line(canvas, Vector2(18, 28), Vector2(26, 43), Ink.BLUE, 3.0, seed + 1)
	for side in [-1, 1]:
		Brush.disc(canvas, Vector2(side * 22, -30), Vector2(12, 10), SOFT_RED, seed + 2 + side)
	Brush.line(canvas, Vector2(0, -34), Vector2(0, -42), Ink.BLUE, 3.0)
	Brush.disc(canvas, Vector2(0, 2), Vector2(32, 32), Color.WHITE, seed + 4)
	for hour in 12:
		var out := Vector2.from_angle(TAU * hour / 12.0)
		Brush.line(canvas, Vector2(0, 2) + out * 25, Vector2(0, 2) + out * (28 if hour % 3 else 22), Ink.BLUE, 2.0)
	# Five o'clock: hour hand on the 5, minute hand on the 12.
	Brush.line(canvas, Vector2(0, 2), Vector2(0, 2) + Vector2.from_angle(-PI / 2 + TAU * 5 / 12.0) * 15, Ink.BLUE, 3.5)
	Brush.line(canvas, Vector2(0, 2), Vector2(0, -20), Ink.BLUE, 2.5)
	Brush.dot(canvas, Vector2(0, 2), 3, Ink.BLUE)


static func _copier(canvas: CanvasItem, seed: int) -> void:
	Brush.shape(canvas, PackedVector2Array([Vector2(-40, 8), Vector2(-50, 12), Vector2(-48, 18), Vector2(-40, 16)]), Color.WHITE, seed + 4, 1.5)
	Brush.shape(canvas, _rect(-40, -6, 40, 43), METAL, seed)
	Brush.shape(canvas, _rect(-43, -16, 43, -6), Color.WHITE, seed + 1)
	Brush.shape(canvas, _rect(12, -1, 34, 9), Color.WHITE, seed + 2, 1.5)
	Brush.dot(canvas, Vector2(18, 4), 2, Doodle.HIGHLIGHTERS[3].darkened(0.3))
	Brush.dot(canvas, Vector2(26, 4), 2, Ink.BLUE)
	for y in [18.0, 30.0]:  # Paper drawers.
		Brush.line(canvas, Vector2(-36, y), Vector2(36, y), Color(Ink.BLUE, 0.6), 1.5, seed + int(y))
		Brush.line(canvas, Vector2(-6, y + 5), Vector2(6, y + 5), Ink.BLUE, 2.0)


static func _hole_punch(canvas: CanvasItem, seed: int) -> void:
	Brush.shape(canvas, _rect(-42, 30, 42, 41), STEEL, seed)
	Brush.shape(canvas, PackedVector2Array([Vector2(-34, 30), Vector2(-30, 8), Vector2(30, 8), Vector2(34, 30)]), METAL, seed + 1)
	Brush.shape(canvas, PackedVector2Array([Vector2(-40, 8), Vector2(-38, -4), Vector2(40, -12), Vector2(43, -2), Vector2(36, 8)]),
			Color.WHITE, seed + 2)
	for spot in [Vector2(-22, 47), Vector2(-10, 46), Vector2(30, 47)]:  # Punched-out dots on the desk.
		Brush.disc(canvas, spot, Vector2(2.5, 2.5), Color.WHITE, seed, 1.0)


static func _magnet(canvas: CanvasItem, seed: int) -> void:
	var points := PackedVector2Array([Vector2(-32, -26)])
	for i in 13:
		points.append(Vector2.from_angle(PI - PI * i / 12.0) * 32 + Vector2(0, 8))
	points.append_array([Vector2(32, -26), Vector2(16, -26)])
	for i in 13:
		points.append(Vector2.from_angle(PI * i / 12.0) * 16 + Vector2(0, 8))
	points.append(Vector2(-16, -26))
	Brush.shape(canvas, points, SOFT_RED, seed)
	for x in [-24.0, 24.0]:
		Brush.shape(canvas, _rect(x - 8, -26, x + 8, -14), Color.WHITE, seed + int(x))
		for i in 3:  # The pull, as short pencil marks above each end.
			var out := Vector2.from_angle(-PI / 2 + (i - 1) * 0.5)
			Brush.line(canvas, Vector2(x, -30) + out * 6, Vector2(x, -30) + out * 13, Ink.GRAPHITE, 2.0)


static func _organizer(canvas: CanvasItem, seed: int) -> void:
	Brush.line(canvas, Vector2(14, 4), Vector2(30, -40), Ink.BLUE, 9.0)  # A ruler behind the pencils.
	Brush.line(canvas, Vector2(14, 4), Vector2(30, -40), Color.WHITE, 5.5)
	for tilt in [-0.35, 0.0, 0.25]:
		var tip := Vector2(-4, 4) + Vector2.from_angle(-PI / 2 + tilt) * 44
		Brush.line(canvas, Vector2(-4, 4), tip, Ink.BLUE, 9.0)
		Brush.line(canvas, Vector2(-4, 4), tip, Doodle.HIGHLIGHTERS[1], 5.5)
		Brush.dot(canvas, tip, 3.5, Ink.BLUE)
	Brush.shape(canvas, PackedVector2Array([Vector2(-22, 2), Vector2(22, 2), Vector2(19, 43), Vector2(-19, 43)]), METAL, seed)
	for spot in [Vector2(-36, -18), Vector2(38, 6)]:  # Sparkles: it's spotless.
		Brush.line(canvas, spot - Vector2(6, 0), spot + Vector2(6, 0), Ink.GRAPHITE, 2.0)
		Brush.line(canvas, spot - Vector2(0, 6), spot + Vector2(0, 6), Ink.GRAPHITE, 2.0)


static func _newtons_cradle(canvas: CanvasItem, seed: int) -> void:
	Brush.shape(canvas, _rect(-44, 32, 44, 42), STEEL, seed)
	Brush.line(canvas, Vector2(-38, 32), Vector2(-38, -36), Ink.BLUE, 3.0, seed + 1)
	Brush.line(canvas, Vector2(38, 32), Vector2(38, -36), Ink.BLUE, 3.0, seed + 2)
	Brush.line(canvas, Vector2(-40, -36), Vector2(40, -36), Ink.BLUE, 3.0, seed + 3)
	for i in 5:
		var hook := Vector2(-20 + i * 10, -36)
		var ball := hook + Vector2(0, 50) if i > 0 else hook + Vector2.from_angle(PI / 2 + 0.3) * 50
		Brush.line(canvas, hook, ball, Color(Ink.BLUE, 0.6), 1.5)
		Brush.disc(canvas, ball, Vector2(5, 5), METAL, seed + 4 + i, 2.0)
		Brush.dot(canvas, ball + Vector2(-2, -2), 1.5, Color.WHITE)
	for i in 2:  # Swing marks behind the lifted ball.
		Brush.arc(canvas, Vector2(-20, -36), Vector2.ONE * (57 + i * 5), PI / 2 + 0.15, PI / 2 + 0.32, Ink.GRAPHITE, 1.5, 3)


static func _org_chart(canvas: CanvasItem, seed: int) -> void:
	for leg in [[Vector2(-22, 20), Vector2(-30, 43)], [Vector2(22, 20), Vector2(30, 43)], [Vector2(0, 20), Vector2(0, 40)]]:
		Brush.line(canvas, leg[0], leg[1], Ink.BLUE, 3.0, seed)
	Brush.shape(canvas, _rect(-38, -42, 38, 22), Color.WHITE, seed + 1)
	Brush.line(canvas, Vector2(0, -24), Vector2(0, -14), Ink.BLUE, 1.5)
	Brush.line(canvas, Vector2(-24, -14), Vector2(24, -14), Ink.BLUE, 1.5)
	Brush.shape(canvas, _rect(-10, -36, 10, -24), Doodle.HIGHLIGHTERS[1], seed + 2, 1.5)
	for i in 3:
		var x := -24.0 + i * 24
		Brush.line(canvas, Vector2(x, -14), Vector2(x, -6), Ink.BLUE, 1.5)
		Brush.shape(canvas, _rect(x - 9, -6, x + 9, 6), Doodle.HIGHLIGHTERS[2 + i], seed + 3 + i, 1.5)


static func _time_card(canvas: CanvasItem, seed: int) -> void:
	Brush.shape(canvas, _rect(-26, -42, 26, 43), MANILA, seed)
	Ink.words(canvas, "TIME", Vector2(0, -32), 13, Ink.BLUE)
	Brush.line(canvas, Vector2(-22, -24), Vector2(22, -24), Ink.BLUE, 1.5)
	for row in 5:
		var y := -14.0 + row * 11
		Brush.line(canvas, Vector2(-22, y), Vector2(22, y), Color(Ink.BLUE, 0.35), 1.0)
		Brush.line(canvas, Vector2(-18, y - 4), Vector2(-4, y - 4), Color(Ink.BLUE, 0.6), 1.5)  # Punched-in times.
	Brush.arc(canvas, Vector2(10, 22), Vector2(11, 11), 0.2, TAU + 0.6, Ink.RED, 2.0, seed)  # The overtime stamp.
	Ink.words(canvas, "OT", Vector2(10, 22), 13, Ink.RED)


static func _water_cooler(canvas: CanvasItem, seed: int) -> void:
	Brush.shape(canvas, PackedVector2Array([Vector2(-14, -48), Vector2(14, -48), Vector2(19, -42), Vector2(19, -18),
			Vector2(12, -12), Vector2(-12, -12), Vector2(-19, -18), Vector2(-19, -42)]), WATER, seed)
	Brush.line(canvas, Vector2(-17, -38), Vector2(17, -38), Color(Ink.BLUE, 0.4), 1.5, seed + 1)  # Water line.
	Brush.dot(canvas, Vector2(-6, -24), 2.5, Color.WHITE)
	Brush.dot(canvas, Vector2(5, -30), 1.8, Color.WHITE)
	Brush.shape(canvas, _rect(-6, -12, 6, -5), WATER, seed + 2, 2.0)
	Brush.shape(canvas, _rect(-24, -5, 24, 43), Color.WHITE, seed + 3)
	Brush.shape(canvas, _rect(-5, 6, 5, 14), Doodle.HIGHLIGHTERS[4], seed + 4, 2.0)
	Brush.line(canvas, Vector2(-14, 24), Vector2(14, 24), Ink.BLUE, 2.0, seed + 5)  # Drip tray.
	# A paper cone cup on the side.
	Brush.shape(canvas, PackedVector2Array([Vector2(28, 26), Vector2(44, 26), Vector2(36, 42)]), Color.WHITE, seed + 6, 2.0)


static func _magnifying_glass(canvas: CanvasItem, seed: int) -> void:
	Brush.shape(canvas, PackedVector2Array([Vector2(8, 10), Vector2(18, 2), Vector2(44, 34), Vector2(34, 43)]), CLAY, seed)
	Brush.disc(canvas, Vector2(-10, -14), Vector2(32, 32), METAL, seed + 1, 4.0)
	Brush.disc(canvas, Vector2(-10, -14), Vector2(24, 24), WATER, seed + 2, 2.0)
	for spot in [Vector2(-18, -10), Vector2(-4, -4)]:  # Two dots, looking big under the glass.
		Brush.disc(canvas, spot, Vector2(6, 6), Color.WHITE, seed + 3, 2.0)
	Brush.arc(canvas, Vector2(-10, -14), Vector2.ONE * (17), PI * 1.1, PI * 1.45, Color.WHITE, 4.0, 3)


static func _shredder(canvas: CanvasItem, seed: int) -> void:
	Brush.shape(canvas, _rect(-18, -46, 18, -20), Color.WHITE, seed + 1, 2.0)  # A sheet going in.
	for y in [-39.0, -32.0]:
		Brush.line(canvas, Vector2(-11, y), Vector2(11, y), Color(Ink.BLUE, 0.5), 1.5)
	Brush.shape(canvas, _rect(-40, -22, 40, -2), STEEL, seed)
	Brush.line(canvas, Vector2(-24, -17), Vector2(24, -17), Ink.BLUE, 3.0)
	for i in 8:  # Strips coming out into the basket.
		var x := -28.0 + i * 8
		Brush.line(canvas, Vector2(x, -2), Vector2(x + (3 if i % 2 else -3), 22), Ink.BLUE, 2.0)
	Brush.shape(canvas, PackedVector2Array([Vector2(-36, 14), Vector2(36, 14), Vector2(30, 43), Vector2(-30, 43)]), METAL, seed + 2)
	Brush.dot(canvas, Vector2(31, -12), 3.5, Ink.RED)


static func _metronome(canvas: CanvasItem, seed: int) -> void:
	Brush.shape(canvas, PackedVector2Array([Vector2(-12, -44), Vector2(12, -44), Vector2(32, 42), Vector2(-32, 42)]), CLAY, seed)
	Brush.shape(canvas, PackedVector2Array([Vector2(-7, -34), Vector2(7, -34), Vector2(17, 16), Vector2(-17, 16)]), MANILA, seed + 1, 2.0)
	for i in 5:
		Brush.line(canvas, Vector2(-4, -26 + i * 9), Vector2(4, -26 + i * 9), Color(Ink.BLUE, 0.6), 1.5)
	Brush.line(canvas, Vector2(0, 22), Vector2(28, -38), Ink.BLUE, 3.5)  # The ticking arm.
	Brush.shape(canvas, PackedVector2Array([Vector2(16, -24), Vector2(28, -18), Vector2(24, -10), Vector2(12, -16)]), METAL, seed + 2, 2.0)
	Brush.dot(canvas, Vector2(0, 26), 4, Ink.BLUE)


static func _stress_ball(canvas: CanvasItem, seed: int) -> void:
	Brush.disc(canvas, Vector2(0, 10), Vector2(37, 32), Doodle.HIGHLIGHTERS[3], seed)
	for side in [-1.0, 1.0]:  # Squeezed: a tired face.
		Brush.path(canvas, PackedVector2Array([Vector2(side * 19, -3), Vector2(side * 9, 2), Vector2(side * 19, 7)]),
				Ink.BLUE, 3.0)
	Brush.arc(canvas, Vector2(0, 24), Vector2(10, 6), PI * 1.1, PI * 1.9, Ink.BLUE, 3.0, seed + 1)
	for side in [-1.0, 1.0]:
		for i in 3:
			var out := Vector2(side, (i - 1) * 0.5).normalized()
			Brush.line(canvas, Vector2(0, 10) + out * 42, Vector2(0, 10) + out * 49, Ink.GRAPHITE, 2.0)


static func _paperweight(canvas: CanvasItem, seed: int) -> void:
	for i in 3:  # A few loose sheets it's holding down.
		Brush.shape(canvas, _rect(-44 + i * 3, 38 - i * 5, 40 + i * 2, 43 - i * 5), Color.WHITE, seed + 5 + i, 1.5)
	var dome := PackedVector2Array()
	for i in 17:
		dome.append(Vector2(0, 28) + Vector2.from_angle(PI + PI * i / 16.0) * Vector2(34, 46))
	Brush.shape(canvas, dome, WATER, seed)
	for i in 5:  # A flower sealed in the glass.
		Brush.disc(canvas, Vector2(0, 8) + Vector2.from_angle(TAU * i / 5.0) * 9, Vector2(6, 6), Doodle.HIGHLIGHTERS[2], seed + i, 1.5)
	Brush.disc(canvas, Vector2(0, 8), Vector2(5, 5), Doodle.HIGHLIGHTERS[1], seed, 1.5)
	Brush.arc(canvas, Vector2(0, 20), Vector2.ONE * (27), PI * 1.12, PI * 1.38, Color.WHITE, 4.0, 3)


static func _trophy(canvas: CanvasItem, seed: int) -> void:
	for side in [-1.0, 1.0]:
		Brush.arc(canvas, Vector2(side * 24, -24), Vector2(14, 13), -PI / 2, PI * 1.5, Ink.BLUE, 3.0, seed)
	Brush.shape(canvas, PackedVector2Array([Vector2(-26, -42), Vector2(26, -42), Vector2(20, -10), Vector2(8, 4),
			Vector2(-8, 4), Vector2(-20, -10)]), Doodle.GOLD, seed)
	Brush.shape(canvas, _rect(-5, 4, 5, 22), Doodle.GOLD, seed + 1, 2.0)
	Brush.shape(canvas, _rect(-24, 22, 24, 43), CLAY, seed + 2)
	Brush.shape(canvas, _rect(-13, 28, 13, 37), Doodle.GOLD_SHINE, seed + 3, 1.5)
	Brush.line(canvas, Vector2(-16, -34), Vector2(-11, -12), Color.WHITE, 4.0)


static func _rolodex(canvas: CanvasItem, seed: int) -> void:
	Brush.shape(canvas, _rect(-36, 30, 36, 43), STEEL, seed)
	for i in 5:  # Cards fanned round the spindle, each with a colored tab.
		var out := Vector2.from_angle(-PI / 2 + (i - 2) * 0.42)
		var side := out.orthogonal() * 22
		var foot := Vector2(0, 22)
		Brush.shape(canvas, PackedVector2Array([foot + side * 0.7, foot + out * 56 + side, foot + out * 56 - side,
				foot - side * 0.7]), Color.WHITE, seed + 1 + i, 2.0)
		Brush.line(canvas, foot + out * 50 - side * 0.5, foot + out * 50 + side * 0.3, Doodle.HIGHLIGHTERS[1 + i].darkened(0.15), 6.0)
	for x in [-30.0, 30.0]:
		Brush.disc(canvas, Vector2(x, 20), Vector2(10, 10), METAL, seed + 9)


static func _abacus(canvas: CanvasItem, seed: int) -> void:
	Brush.shape(canvas, _rect(-44, -36, 44, 42), CLAY, seed)
	Brush.shape(canvas, _rect(-36, -28, 36, 34), Color.WHITE, seed + 1, 2.0)
	for row in 4:
		var y := -18.0 + row * 14
		Brush.line(canvas, Vector2(-36, y), Vector2(36, y), Ink.BLUE, 1.5)
		var left: int = [2, 4, 1, 3][row]  # Beads pushed to each end.
		for i in 5:
			var x := -29.0 + i * 10 if i < left else -11.0 + i * 10
			Brush.disc(canvas, Vector2(x, y), Vector2(4.5, 6), Doodle.HIGHLIGHTERS[1 + row], seed + 2 + i, 2.0)


static func _piggy_bank(canvas: CanvasItem, seed: int) -> void:
	for x in [-24.0, 12.0]:  # Legs.
		Brush.shape(canvas, _rect(x, 26, x + 13, 43), Doodle.HIGHLIGHTERS[2], seed + int(x), 2.5)
	Brush.shape(canvas, PackedVector2Array([Vector2(-14, -20), Vector2(-4, -40), Vector2(8, -20)]), Doodle.HIGHLIGHTERS[2], seed + 1, 2.5)
	Brush.disc(canvas, Vector2(-4, 8), Vector2(38, 30), Doodle.HIGHLIGHTERS[2], seed)
	Brush.disc(canvas, Vector2(36, 10), Vector2(10, 12), Doodle.HIGHLIGHTERS[2], seed + 2)
	for y in [6.0, 14.0]:
		Brush.dot(canvas, Vector2(36, y), 2, Ink.BLUE)
	Brush.dot(canvas, Vector2(18, -1), 3, Ink.BLUE)
	Brush.line(canvas, Vector2(-18, -16), Vector2(-2, -17), Ink.BLUE, 4.0)  # The slot.
	Brush.clip(canvas, Vector2(-12, -34), 0.9)
	Brush.arc(canvas, Vector2(-45, 2), Vector2(6, 6), 0, PI * 1.7, Ink.BLUE, 2.5, seed + 3)


static func _penny_jar(canvas: CanvasItem, seed: int) -> void:
	Brush.shape(canvas, PackedVector2Array([Vector2(-20, -30), Vector2(20, -30), Vector2(31, -18), Vector2(29, 43),
			Vector2(-29, 43), Vector2(-31, -18)]), Color("e8f4ff"), seed)
	for spot in [Vector2(-16, 30), Vector2(2, 34), Vector2(17, 27), Vector2(-9, 14), Vector2(11, 8), Vector2(-17, -2)]:
		Brush.clip(canvas, spot, 0.75)
	Brush.shape(canvas, _rect(-24, -44, 24, -30), CLAY, seed + 1)
	Brush.line(canvas, Vector2(-22, -10), Vector2(-20, 30), Color.WHITE, 4.0)


static func _rect(left: float, top: float, right: float, bottom: float) -> PackedVector2Array:
	return Brush.box(Rect2(left, top, right - left, bottom - top))
