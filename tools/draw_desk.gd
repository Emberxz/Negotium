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
		"Yo-yo": _yo_yo(canvas, seed)
		"Fax Machine": _fax_machine(canvas, seed)
		"Dartboard": _dartboard(canvas, seed)
		"Gold Watch": _gold_watch(canvas, seed)
		"Rubber Band Ball": _rubber_band_ball(canvas, seed)
		"Filing Cabinet": _filing_cabinet(canvas, seed)
		"Desk Lamp": _desk_lamp(canvas, seed)
		"Goldfish": _goldfish(canvas, seed)
		"Lucky Dice": _lucky_dice(canvas, seed)
		"Vending Machine": _vending_machine(canvas, seed)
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


static func _yo_yo(canvas: CanvasItem, seed: int) -> void:
	var string := PackedVector2Array()
	for i in 22:  # A loop for the finger, then down to the yo-yo.
		string.append(Vector2(-22, -38) + Vector2.from_angle(PI * 0.3 + TAU * i / 21.0) * Vector2(7, 8))
	for i in 9:
		string.append(Vector2(-18, -31).lerp(Vector2(4, -14), i / 8.0) + Vector2(0, sin(PI * i / 8.0) * 9))
	Brush.stroke(canvas, string, Ink.BLUE, 2.0, seed)
	Brush.disc(canvas, Vector2(12, 13), Vector2(29, 29), Doodle.HIGHLIGHTERS[4], seed + 2)  # The far half, just showing.
	Brush.disc(canvas, Vector2(5, 14), Vector2(29, 29), SOFT_RED, seed)
	Brush.arc(canvas, Vector2(5, 14), Vector2(20, 20), 0, TAU + 0.3, Color(Ink.BLUE, 0.6), 1.8, seed + 3)
	Brush.star(canvas, Vector2(5, 14), 13)
	for i in 3:  # Coming back up.
		Brush.line(canvas, Vector2(-34 - i * 2, 4 + i * 11), Vector2(-42 - i * 2, 8 + i * 11), Ink.GRAPHITE, 2.0, i)


static func _fax_machine(canvas: CanvasItem, seed: int) -> void:
	Brush.shape(canvas, PackedVector2Array([Vector2(-14, -44), Vector2(28, -46), Vector2(30, -8), Vector2(-12, -8)]), Color.WHITE, seed, 2.4)
	Ink.words(canvas, "4", Vector2(8, -28), 25, Ink.RED, 3)
	Brush.shape(canvas, PackedVector2Array([Vector2(-42, 12), Vector2(-34, -10), Vector2(38, -10), Vector2(45, 12), Vector2(45, 42), Vector2(-42, 42)]), METAL, seed + 1)
	Brush.line(canvas, Vector2(-16, -7), Vector2(34, -7), Ink.DARK, 4.0, seed + 2)
	Brush.shape(canvas, _rect(-41, -2, -22, 36), STEEL, seed + 3, 2.6)  # The handset, in its cradle.
	for y in [2.0, 30.0]:
		Brush.disc(canvas, Vector2(-31.5, y), Vector2(9, 6), Color.WHITE, seed + 4, 2.0)
	for row in 3:
		for column in 3:
			Brush.shape(canvas, _rect(-10 + column * 11, 8 + row * 10, -2 + column * 11, 15 + row * 10), Color.WHITE, row * 3 + column, 1.5)
	Brush.shape(canvas, _rect(26, 8, 40, 17), Color("d9edcb"), seed + 5, 1.6)
	Brush.dot(canvas, Vector2(33, 28), 3.4, Ink.RED)


static func _dartboard(canvas: CanvasItem, seed: int) -> void:
	Brush.disc(canvas, Vector2(-2, 1), Vector2(42, 42), Color.WHITE, seed, 3.4)
	for i in 10:  # Every other slice colored in.
		if i % 2 == 0:
			var slice := PackedVector2Array([Vector2(-2, 1)])
			for step in 5:
				slice.append(Vector2(-2, 1) + Vector2.from_angle(TAU * (i + step / 4.0) / 10.0) * 34)
			Brush.hatch(canvas, slice, 0.9 + i, 4.0, Color(Ink.BLUE, 0.85), 1.6, i)
	for ring in [[34.0, Ink.BLUE], [22.0, Ink.RED], [9.0, Ink.BLUE]]:
		Brush.arc(canvas, Vector2(-2, 1), Vector2.ONE * ring[0], 0, TAU + 0.3, ring[1], 2.4, int(ring[0]))
	Brush.disc(canvas, Vector2(-2, 1), Vector2(7, 7), SOFT_RED, seed + 1, 2.0, Ink.RED)
	Brush.line(canvas, Vector2(-1, 0), Vector2(22, -20), Ink.DARK, 3.4, seed + 2)  # Bullseye.
	Brush.shape(canvas, PackedVector2Array([Vector2(20, -19), Vector2(26, -36), Vector2(44, -42), Vector2(38, -24)]), Ink.YELLOW, seed + 3, 2.4)
	Brush.line(canvas, Vector2(20, -19), Vector2(41, -39), Ink.BLUE, 1.8, seed + 4)


static func _gold_watch(canvas: CanvasItem, seed: int) -> void:
	for link in 5:  # The chain, curling away.
		var at := Vector2(13 + link * 7, -34 - sin(link * 0.8) * 9)
		Brush.arc(canvas, at, Vector2(5.5, 4), 0, TAU + 0.4, Doodle.GOLD_EDGE, 2.4, link)
	Brush.shape(canvas, _rect(-9, -38, 5, -26), Doodle.GOLD, seed + 1, 2.4)
	Brush.disc(canvas, Vector2(-2, 9), Vector2(35, 35), Doodle.GOLD, seed)
	Brush.disc(canvas, Vector2(-2, 9), Vector2(26, 26), Color.WHITE, seed + 2, 2.2)
	for hour in 12:
		var out := Vector2.from_angle(TAU * hour / 12.0)
		Brush.line(canvas, Vector2(-2, 9) + out * (18 if hour % 3 == 0 else 21), Vector2(-2, 9) + out * 24, Ink.BLUE, 2.0, hour)
	Brush.line(canvas, Vector2(-2, 9), Vector2(-2, -8), Ink.DARK, 2.8, seed + 3)
	Brush.line(canvas, Vector2(-2, 9), Vector2(10, 14), Ink.DARK, 3.4, seed + 4)
	Brush.sparkle(canvas, Vector2(-31, -20), 11)


static func _rubber_band_ball(canvas: CanvasItem, seed: int) -> void:
	Brush.disc(canvas, Vector2(0, 7), Vector2(36, 36), CLAY, seed, 3.2)
	for i in 11:  # Bands stretched round it every which way.
		var turn := i * 2.4
		var side := Vector2.from_angle(turn)
		var bulge := 6.0 + 26.0 * absf(sin(i * 1.7))
		var band := PackedVector2Array()
		for step in 15:
			var t := PI * step / 14.0
			band.append(Vector2(0, 7) + side * cos(t) * 34.0 + side.orthogonal() * sin(t) * bulge * (1 if i % 2 else -1))
		var color: Color = [Ink.RED, Doodle.HIGHLIGHTERS[3].darkened(0.1), Doodle.HIGHLIGHTERS[4].darkened(0.1), Ink.YELLOW][i % 4]
		Brush.stroke(canvas, band, Ink.BLUE, 7.0, i, "pen", 0.8)
		Brush.stroke(canvas, band, color, 4.2, i, "pen", 0.8)
	Brush.arc(canvas, Vector2(0, 7), Vector2(36, 36), 0, TAU + 0.3, Ink.BLUE, 2.8, seed + 2)
	Brush.arc(canvas, Vector2(36, 35), Vector2(9, 6), 0.3, TAU + 0.2, Ink.RED, 2.6, seed + 3)  # One that got away.


static func _filing_cabinet(canvas: CanvasItem, seed: int) -> void:
	Brush.shape(canvas, PackedVector2Array([Vector2(22, -44), Vector2(36, -36), Vector2(36, 38), Vector2(22, 43)]), STEEL, seed)  # Its side.
	Brush.shape(canvas, _rect(-30, -44, 22, 43), METAL, seed + 1)
	for i in 3:
		var y := -39.0 + i * 27
		if i == 1:
			continue
		Brush.shape(canvas, _rect(-25, y, 17, y + 23), Color.WHITE, seed + 2 + i, 2.0)
		Brush.shape(canvas, _rect(-12, y + 4, 4, y + 10), Ink.YELLOW, seed + 5 + i, 1.5)
		Brush.line(canvas, Vector2(-11, y + 16), Vector2(3, y + 16), Ink.DARK, 3.4, i)
	for i in 3:  # The middle drawer is open, with folders in it.
		Brush.shape(canvas, PackedVector2Array([Vector2(-31 + i * 3, -17 + i * 3), Vector2(-20 + i * 12, -21 + i * 3), Vector2(14 - i * 2, -17 + i * 3),
				Vector2(14, 2), Vector2(-31, 2)]), [MANILA, Doodle.HIGHLIGHTERS[2], WATER][i], seed + 8 + i, 1.8)
	Brush.shape(canvas, _rect(-37, -6, 17, 19), Color.WHITE, seed + 12, 3.0)
	Brush.shape(canvas, _rect(-20, -2, 0, 5), Ink.YELLOW, seed + 13, 1.5)
	Brush.line(canvas, Vector2(-18, 12), Vector2(-2, 12), Ink.DARK, 3.6, 4)


static func _desk_lamp(canvas: CanvasItem, seed: int) -> void:
	Brush.hatch(canvas, PackedVector2Array([Vector2(-30, -10), Vector2(6, -22), Vector2(28, 40), Vector2(-46, 40)]), 1.35, 9.0, Color(Ink.YELLOW, 0.75), 8.0, seed, "highlighter", 0.0)
	Brush.shape(canvas, PackedVector2Array([Vector2(6, 42), Vector2(10, 34), Vector2(38, 34), Vector2(43, 42)]), Doodle.HIGHLIGHTERS[3], seed)
	for arm in [[Vector2(26, 34), Vector2(35, -2)], [Vector2(35, -2), Vector2(6, -36)]]:
		Brush.line(canvas, arm[0], arm[1], Ink.BLUE, 7.0, seed)
		Brush.line(canvas, arm[0], arm[1], Color.WHITE, 3.2, seed)
	Brush.disc(canvas, Vector2(35, -2), Vector2(5, 5), METAL, seed + 1, 2.4)
	Brush.disc(canvas, Vector2(-13, -13), Vector2(8, 8), Ink.YELLOW, seed + 2, 2.2)
	Brush.shape(canvas, PackedVector2Array([Vector2(-34, -10), Vector2(-20, -36), Vector2(-4, -44), Vector2(10, -36), Vector2(9, -24)]), Doodle.HIGHLIGHTERS[3], seed + 3)


static func _goldfish(canvas: CanvasItem, seed: int) -> void:
	var bowl := PackedVector2Array()
	for i in 25:
		bowl.append(Vector2(0, 8) + Vector2.from_angle(-PI * 0.31 + PI * 1.62 * i / 24.0) * Vector2(40, 36))
	Brush.tint(canvas, bowl, Color.WHITE, seed)
	Brush.hatch(canvas, Geometry2D.intersect_polygons(bowl, _rect(-50, -8, 50, 50))[0], 0.05, 9.0, Color(WATER, 0.9), 9.5, seed, "highlighter", 0.0)
	for i in 9:  # Gravel.
		Brush.arc(canvas, Vector2(-20 + i * 5, 38 + sin(i * 2.0) * 2), Vector2(3, 2.4), 0, TAU, Ink.BLUE, 1.4, i)
	Brush.shape(canvas, PackedVector2Array([Vector2(12, 12), Vector2(28, 1), Vector2(25, 13), Vector2(29, 24)]), Ink.ORANGE, seed + 1, 2.2)
	Brush.disc(canvas, Vector2(-3, 12), Vector2(18, 11), Ink.ORANGE, seed + 2, 2.6)
	Brush.dot(canvas, Vector2(-12, 9), 3.6, Color.WHITE)
	Brush.dot(canvas, Vector2(-12.6, 9), 2.0, Ink.DARK)
	Brush.arc(canvas, Vector2(-3, 11), Vector2(6, 7), -0.9, 0.9, Ink.BLUE, 1.7, seed + 3)
	for bubble in [Vector2(-26, 2), Vector2(-24, -9)]:
		Brush.arc(canvas, bubble, Vector2(3, 3), 0, TAU, Ink.BLUE, 1.6, seed)
	Brush.stroke(canvas, bowl, Ink.BLUE, 3.2, seed + 4)
	Brush.arc(canvas, Vector2(0, -22), Vector2(23, 5), 0, TAU + 0.3, Ink.BLUE, 3.0, seed + 5)
	Ink.words(canvas, "?", Vector2(16, -38), 24, Ink.GRAPHITE, 2)


static func _lucky_dice(canvas: CanvasItem, seed: int) -> void:
	for die in [[Vector2(17, -9), 0.3, Color.WHITE, [Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2.ZERO]],
			[Vector2(-15, 17), -0.16, SOFT_RED, [Vector2(-1, -1), Vector2(0, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(0, 1), Vector2(1, 1)]]]:
		var pose := Transform2D(die[1], die[0])
		var face: PackedVector2Array = pose * _rect(-23, -23, 23, 23)
		Brush.shape(canvas, PackedVector2Array([face[1], face[1] + Vector2(8, 6), face[2] + Vector2(8, 3), face[2]]), STEEL, seed + 5, 2.4)  # Its side.
		Brush.shape(canvas, face, die[2], seed)
		for spot in die[3]:
			Brush.dot(canvas, pose * (spot * 12.5), 4.2, Ink.DARK)
	for i in 3:
		Brush.arc(canvas, Vector2(17, -9), Vector2.ONE * (36 + i * 3), -1.9 + i * 0.06, -1.3 - i * 0.1, Ink.GRAPHITE, 1.8, i)


static func _vending_machine(canvas: CanvasItem, seed: int) -> void:
	Brush.shape(canvas, _rect(-31, -46, 31, 43), SOFT_RED, seed)
	Brush.shape(canvas, _rect(-25, -39, 11, 20), Color.WHITE, seed + 1, 2.4)
	for row in 4:  # Snacks on coils.
		var y := -27.0 + row * 14
		for i in 3:
			var color: Color = Doodle.HIGHLIGHTERS[1 + (row + i * 2) % 5]
			Brush.shape(canvas, _rect(-22 + i * 11, y - 8, -14 + i * 11, y), color, row * 3 + i, 1.5)
		Brush.line(canvas, Vector2(-25, y + 1.5), Vector2(11, y + 1.5), Ink.BLUE, 1.8, row)
	Brush.shape(canvas, _rect(16, -32, 26, -22), Color("d9edcb"), seed + 2, 1.6)
	for y in [-14.0, -6.0, 2.0]:
		Brush.dot(canvas, Vector2(18.5, y), 2.0, Ink.DARK)
		Brush.dot(canvas, Vector2(24, y), 2.0, Ink.DARK)
	Brush.shape(canvas, _rect(-22, 26, 9, 37), Ink.BLUE.lerp(Color.WHITE, 0.3), seed + 3, 2.2)  # Where it drops out.
	Brush.clip(canvas, Vector2(21, 14), 0.6, Ink.DARK)


static func _rect(left: float, top: float, right: float, bottom: float) -> PackedVector2Array:
	return Brush.box(Rect2(left, top, right - left, bottom - top))
