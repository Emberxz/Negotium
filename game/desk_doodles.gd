class_name DeskDoodles
## Ballpoint drawings of the desk items as real objects on a desk, and memos as real memos.
## Each object is drawn in a 100 x 100 box around its center, standing on the box's bottom edge,
## then scaled to the slot it sits in.

const BOX := 100.0
const METAL := Color("e4e8ef")
const STEEL := Color("c9d3e3")
const SOFT_RED := Color("f4a69d")  # A stapler or magnet: red enough to tell apart, soft enough not to read as red pen.
const CLAY := Color("f3bd96")
const COFFEE := Color("8a5a3a")
const WATER := Color("cfe9ff")
const MANILA := Color("fff3d1")
const LEAF := Color("9fdc8a")
const SMALLEST_WOBBLY := 10.0  # Pen wobble is the same size on any circle, so smaller ones are drawn smooth.


## Draws this desk item as an object in a square this big. Unknown titles fall back to a sticky note.
static func desk_item(canvas: CanvasItem, title: String, center: Vector2, size: float, seed: int, tilt := 0.0) -> void:
	canvas.draw_set_transform(center, tilt, Vector2.ONE * size / BOX)
	canvas.draw_colored_polygon(_oval_points(Vector2(0, 44), Vector2(40, 5)), Doodle.SHADOW)  # Sitting on the desk.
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
		_:
			canvas.draw_set_transform(Vector2.ZERO)
			Doodle.sticky_note(canvas, center, size, title, seed)
	canvas.draw_set_transform(Vector2.ZERO)


## A paper memo with a red "MEMO" heading, a paper clip, and a folded corner. No title draws an empty slot.
static func memo(canvas: CanvasItem, center: Vector2, size: float, title: String, seed: int) -> void:
	if title == "":
		Doodle.sticky_note(canvas, center, size, "", seed)  # The dashed empty slot.
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	canvas.draw_set_transform(center, rng.randf_range(-0.06, 0.06))
	var half := Vector2(size * 0.42, size * 0.5)
	var fold := size * 0.16
	var sheet := PackedVector2Array([-half, Vector2(half.x, -half.y), Vector2(half.x, half.y - fold),
			Vector2(half.x - fold, half.y), Vector2(-half.x, half.y)])
	canvas.draw_colored_polygon(_moved(sheet, Vector2(3, 4)), Doodle.SHADOW)
	_shape(canvas, sheet, Color.WHITE, seed, 2.0)
	var corner := PackedVector2Array([Vector2(half.x, half.y - fold), Vector2(half.x - fold, half.y - fold),
			Vector2(half.x - fold, half.y)])
	_shape(canvas, corner, Color("ece8dc"), seed + 5, 1.5)
	var heading_y := -half.y + size * 0.14
	Doodle.text(canvas, "MEMO", Vector2(0, heading_y), int(size * 0.15), Doodle.RED_PEN)
	canvas.draw_line(Vector2(-half.x + 5, heading_y + size * 0.1), Vector2(half.x - 5, heading_y + size * 0.1), Doodle.RED_PEN, 1.5)
	var width := half.x * 2 - 8
	var font_size := int(size * 0.2)
	for word in title.split(" "):
		font_size = mini(font_size, Doodle.fitting_size(word, font_size, width))
	canvas.draw_multiline_string(Doodle.font(), Vector2(-half.x + 4, heading_y + size * 0.3), title,
			HORIZONTAL_ALIGNMENT_CENTER, width, maxi(font_size, 9), 2, Doodle.INK)
	# A paper clip over the top edge.
	var clip := Vector2(half.x - size * 0.12, -half.y)  # Right of the heading, so it doesn't cover it.
	canvas.draw_arc(clip + Vector2(0, -2) * size / 72.0, 4 * size / 72.0, PI, TAU, 8, Doodle.PENCIL, 2.0, true)
	canvas.draw_line(clip + Vector2(-4, -2) * size / 72.0, clip + Vector2(-4, 12) * size / 72.0, Doodle.PENCIL, 2.0)
	canvas.draw_line(clip + Vector2(4, -2) * size / 72.0, clip + Vector2(4, 9) * size / 72.0, Doodle.PENCIL, 2.0)
	canvas.draw_set_transform(Vector2.ZERO)


# Each object below draws in the 100 x 100 box, so 0, 0 is the middle and the desk is at y = 44.

static func _mug(canvas: CanvasItem, seed: int) -> void:
	Doodle.arc(canvas, Vector2(18, 10), Vector2(15, 16), -PI / 2, PI / 2, Doodle.INK, 3.0, seed)
	Doodle.arc(canvas, Vector2(18, 10), Vector2(8, 9), -PI / 2, PI / 2, Doodle.INK, 2.0, seed + 1)
	_shape(canvas, PackedVector2Array([Vector2(-30, -16), Vector2(20, -16), Vector2(18, 42), Vector2(-28, 42)]), Color.WHITE, seed)
	canvas.draw_rect(Rect2(-29, 6, 47, 10), Doodle.HIGHLIGHTERS[4])  # A stripe so the mug isn't plain.
	_oval(canvas, Vector2(-5, -16), Vector2(25, 6), COFFEE, seed + 2)
	for x in [-16.0, -2.0]:  # Steam.
		var steam := PackedVector2Array()
		for i in 7:
			steam.append(Vector2(x + sin(i * 1.3) * 4, -26 - i * 4))
		canvas.draw_polyline(steam, Doodle.PENCIL, 2.0, true)


static func _stapler(canvas: CanvasItem, seed: int) -> void:
	_shape(canvas, _rect(-44, 30, 44, 42), STEEL, seed)
	_shape(canvas, PackedVector2Array([Vector2(-42, 28), Vector2(-40, 6), Vector2(28, 2), Vector2(44, 14), Vector2(44, 28)]), SOFT_RED, seed + 1)
	Doodle.line(canvas, Vector2(-36, 18), Vector2(34, 14), Color(Doodle.INK, 0.4), 1.5, seed + 2)  # The arm's edge.
	_oval(canvas, Vector2(-34, 24), Vector2(5, 5), METAL, seed + 3)


static func _houseplant(canvas: CanvasItem, seed: int) -> void:
	for angle in [-2.5, -2.0, -1.57, -1.15, -0.65]:
		var out := Vector2.from_angle(angle)
		var base := Vector2(0, 4)
		var tip := base + out * (46.0 if absf(angle + 1.57) < 0.1 else 38.0)
		var side := out.orthogonal() * 9.0
		var middle := base.lerp(tip, 0.5)
		_shape(canvas, PackedVector2Array([base, middle + side, tip, middle - side]), LEAF, seed + int(angle * 10))
		canvas.draw_line(base, tip.lerp(base, 0.2), Color(Doodle.INK, 0.5), 1.5)
	_shape(canvas, PackedVector2Array([Vector2(-21, 10), Vector2(21, 10), Vector2(15, 43), Vector2(-15, 43)]), CLAY, seed)
	_shape(canvas, _rect(-25, 2, 25, 12), CLAY, seed + 1)


static func _calculator(canvas: CanvasItem, seed: int) -> void:
	_shape(canvas, _rect(-28, -40, 28, 42), METAL, seed)
	_shape(canvas, _rect(-21, -33, 21, -15), Color("d9edcb"), seed + 1, 2.0)
	Doodle.text(canvas, "8008", Vector2(2, -24), 14, Doodle.INK)
	for row in 4:
		for column in 4:
			var key := Rect2(-21 + column * 11.0, -9 + row * 12.0, 9, 8)
			var orange := row == 3 and column == 3
			canvas.draw_rect(key, Doodle.HIGHLIGHTERS[5] if orange else Color.WHITE)
			canvas.draw_rect(key, Color(Doodle.INK, 0.8), false, 1.5)


static func _alarm_clock(canvas: CanvasItem, seed: int) -> void:
	Doodle.line(canvas, Vector2(-18, 28), Vector2(-26, 43), Doodle.INK, 3.0, seed)
	Doodle.line(canvas, Vector2(18, 28), Vector2(26, 43), Doodle.INK, 3.0, seed + 1)
	for side in [-1, 1]:
		_oval(canvas, Vector2(side * 22, -30), Vector2(12, 10), SOFT_RED, seed + 2 + side)
	canvas.draw_line(Vector2(0, -34), Vector2(0, -42), Doodle.INK, 3.0)
	_oval(canvas, Vector2(0, 2), Vector2(32, 32), Color.WHITE, seed + 4)
	for hour in 12:
		var out := Vector2.from_angle(TAU * hour / 12.0)
		canvas.draw_line(Vector2(0, 2) + out * 25, Vector2(0, 2) + out * (28 if hour % 3 else 22), Doodle.INK, 2.0)
	# Five o'clock: hour hand on the 5, minute hand on the 12.
	canvas.draw_line(Vector2(0, 2), Vector2(0, 2) + Vector2.from_angle(-PI / 2 + TAU * 5 / 12.0) * 15, Doodle.INK, 3.5)
	canvas.draw_line(Vector2(0, 2), Vector2(0, -20), Doodle.INK, 2.5)
	canvas.draw_circle(Vector2(0, 2), 3, Doodle.INK)


static func _copier(canvas: CanvasItem, seed: int) -> void:
	_shape(canvas, PackedVector2Array([Vector2(-40, 8), Vector2(-50, 12), Vector2(-48, 18), Vector2(-40, 16)]), Color.WHITE, seed + 4, 1.5)
	_shape(canvas, _rect(-40, -6, 40, 43), METAL, seed)
	_shape(canvas, _rect(-43, -16, 43, -6), Color.WHITE, seed + 1)
	_shape(canvas, _rect(12, -1, 34, 9), Color.WHITE, seed + 2, 1.5)
	canvas.draw_circle(Vector2(18, 4), 2, Doodle.HIGHLIGHTERS[3].darkened(0.3))
	canvas.draw_circle(Vector2(26, 4), 2, Doodle.INK)
	for y in [18.0, 30.0]:  # Paper drawers.
		Doodle.line(canvas, Vector2(-36, y), Vector2(36, y), Color(Doodle.INK, 0.6), 1.5, seed + int(y))
		canvas.draw_line(Vector2(-6, y + 5), Vector2(6, y + 5), Doodle.INK, 2.0)


static func _hole_punch(canvas: CanvasItem, seed: int) -> void:
	_shape(canvas, _rect(-42, 30, 42, 41), STEEL, seed)
	_shape(canvas, PackedVector2Array([Vector2(-34, 30), Vector2(-30, 8), Vector2(30, 8), Vector2(34, 30)]), METAL, seed + 1)
	_shape(canvas, PackedVector2Array([Vector2(-40, 8), Vector2(-38, -4), Vector2(40, -12), Vector2(43, -2), Vector2(36, 8)]),
			Color.WHITE, seed + 2)
	for spot in [Vector2(-22, 47), Vector2(-10, 46), Vector2(30, 47)]:  # Punched-out dots on the desk.
		_oval(canvas, spot, Vector2(2.5, 2.5), Color.WHITE, seed, 1.0)


static func _magnet(canvas: CanvasItem, seed: int) -> void:
	var points := PackedVector2Array([Vector2(-32, -26)])
	for i in 13:
		points.append(Vector2.from_angle(PI - PI * i / 12.0) * 32 + Vector2(0, 8))
	points.append_array([Vector2(32, -26), Vector2(16, -26)])
	for i in 13:
		points.append(Vector2.from_angle(PI * i / 12.0) * 16 + Vector2(0, 8))
	points.append(Vector2(-16, -26))
	_shape(canvas, points, SOFT_RED, seed)
	for x in [-24.0, 24.0]:
		_shape(canvas, _rect(x - 8, -26, x + 8, -14), Color.WHITE, seed + int(x))
		for i in 3:  # The pull, as short pencil marks above each end.
			var out := Vector2.from_angle(-PI / 2 + (i - 1) * 0.5)
			canvas.draw_line(Vector2(x, -30) + out * 6, Vector2(x, -30) + out * 13, Doodle.PENCIL, 2.0)


static func _organizer(canvas: CanvasItem, seed: int) -> void:
	canvas.draw_line(Vector2(14, 4), Vector2(30, -40), Doodle.INK, 9.0)  # A ruler behind the pencils.
	canvas.draw_line(Vector2(14, 4), Vector2(30, -40), Color.WHITE, 5.5)
	for tilt in [-0.35, 0.0, 0.25]:
		var tip := Vector2(-4, 4) + Vector2.from_angle(-PI / 2 + tilt) * 44
		canvas.draw_line(Vector2(-4, 4), tip, Doodle.INK, 9.0)
		canvas.draw_line(Vector2(-4, 4), tip, Doodle.HIGHLIGHTERS[1], 5.5)
		canvas.draw_circle(tip, 3.5, Doodle.INK)
	_shape(canvas, PackedVector2Array([Vector2(-22, 2), Vector2(22, 2), Vector2(19, 43), Vector2(-19, 43)]), METAL, seed)
	for spot in [Vector2(-36, -18), Vector2(38, 6)]:  # Sparkles: it's spotless.
		canvas.draw_line(spot - Vector2(6, 0), spot + Vector2(6, 0), Doodle.PENCIL, 2.0)
		canvas.draw_line(spot - Vector2(0, 6), spot + Vector2(0, 6), Doodle.PENCIL, 2.0)


static func _newtons_cradle(canvas: CanvasItem, seed: int) -> void:
	_shape(canvas, _rect(-44, 32, 44, 42), STEEL, seed)
	Doodle.line(canvas, Vector2(-38, 32), Vector2(-38, -36), Doodle.INK, 3.0, seed + 1)
	Doodle.line(canvas, Vector2(38, 32), Vector2(38, -36), Doodle.INK, 3.0, seed + 2)
	Doodle.line(canvas, Vector2(-40, -36), Vector2(40, -36), Doodle.INK, 3.0, seed + 3)
	for i in 5:
		var hook := Vector2(-20 + i * 10, -36)
		var ball := hook + Vector2(0, 50) if i > 0 else hook + Vector2.from_angle(PI / 2 + 0.3) * 50
		canvas.draw_line(hook, ball, Color(Doodle.INK, 0.6), 1.5)
		_oval(canvas, ball, Vector2(5, 5), METAL, seed + 4 + i, 2.0)
		canvas.draw_circle(ball + Vector2(-2, -2), 1.5, Color.WHITE)
	for i in 2:  # Swing marks behind the lifted ball.
		canvas.draw_arc(Vector2(-20, -36), 57 + i * 5, PI / 2 + 0.15, PI / 2 + 0.32, 6, Doodle.PENCIL, 1.5, true)


static func _org_chart(canvas: CanvasItem, seed: int) -> void:
	for leg in [[Vector2(-22, 20), Vector2(-30, 43)], [Vector2(22, 20), Vector2(30, 43)], [Vector2(0, 20), Vector2(0, 40)]]:
		Doodle.line(canvas, leg[0], leg[1], Doodle.INK, 3.0, seed)
	_shape(canvas, _rect(-38, -42, 38, 22), Color.WHITE, seed + 1)
	canvas.draw_line(Vector2(0, -24), Vector2(0, -14), Doodle.INK, 1.5)
	canvas.draw_line(Vector2(-24, -14), Vector2(24, -14), Doodle.INK, 1.5)
	_shape(canvas, _rect(-10, -36, 10, -24), Doodle.HIGHLIGHTERS[1], seed + 2, 1.5)
	for i in 3:
		var x := -24.0 + i * 24
		canvas.draw_line(Vector2(x, -14), Vector2(x, -6), Doodle.INK, 1.5)
		_shape(canvas, _rect(x - 9, -6, x + 9, 6), Doodle.HIGHLIGHTERS[2 + i], seed + 3 + i, 1.5)


static func _time_card(canvas: CanvasItem, seed: int) -> void:
	_shape(canvas, _rect(-26, -42, 26, 43), MANILA, seed)
	Doodle.text(canvas, "TIME", Vector2(0, -32), 13, Doodle.INK)
	canvas.draw_line(Vector2(-22, -24), Vector2(22, -24), Doodle.INK, 1.5)
	for row in 5:
		var y := -14.0 + row * 11
		canvas.draw_line(Vector2(-22, y), Vector2(22, y), Color(Doodle.INK, 0.35), 1.0)
		canvas.draw_line(Vector2(-18, y - 4), Vector2(-4, y - 4), Color(Doodle.INK, 0.6), 1.5)  # Punched-in times.
	Doodle.circle(canvas, Vector2(10, 22), 11, Doodle.RED_PEN, 2.0, seed)  # The overtime stamp.
	Doodle.text(canvas, "OT", Vector2(10, 22), 13, Doodle.RED_PEN)


static func _water_cooler(canvas: CanvasItem, seed: int) -> void:
	_shape(canvas, PackedVector2Array([Vector2(-14, -48), Vector2(14, -48), Vector2(19, -42), Vector2(19, -18),
			Vector2(12, -12), Vector2(-12, -12), Vector2(-19, -18), Vector2(-19, -42)]), WATER, seed)
	Doodle.line(canvas, Vector2(-17, -38), Vector2(17, -38), Color(Doodle.INK, 0.4), 1.5, seed + 1)  # Water line.
	canvas.draw_circle(Vector2(-6, -24), 2.5, Color.WHITE)
	canvas.draw_circle(Vector2(5, -30), 1.8, Color.WHITE)
	_shape(canvas, _rect(-6, -12, 6, -5), WATER, seed + 2, 2.0)
	_shape(canvas, _rect(-24, -5, 24, 43), Color.WHITE, seed + 3)
	_shape(canvas, _rect(-5, 6, 5, 14), Doodle.HIGHLIGHTERS[4], seed + 4, 2.0)
	Doodle.line(canvas, Vector2(-14, 24), Vector2(14, 24), Doodle.INK, 2.0, seed + 5)  # Drip tray.
	# A paper cone cup on the side.
	_shape(canvas, PackedVector2Array([Vector2(28, 26), Vector2(44, 26), Vector2(36, 42)]), Color.WHITE, seed + 6, 2.0)


static func _magnifying_glass(canvas: CanvasItem, seed: int) -> void:
	_shape(canvas, PackedVector2Array([Vector2(8, 10), Vector2(18, 2), Vector2(44, 34), Vector2(34, 43)]), CLAY, seed)
	_oval(canvas, Vector2(-10, -14), Vector2(32, 32), METAL, seed + 1, 4.0)
	_oval(canvas, Vector2(-10, -14), Vector2(24, 24), WATER, seed + 2, 2.0)
	for spot in [Vector2(-18, -10), Vector2(-4, -4)]:  # Two dots, looking big under the glass.
		_oval(canvas, spot, Vector2(6, 6), Color.WHITE, seed + 3, 2.0)
	canvas.draw_arc(Vector2(-10, -14), 17, PI * 1.1, PI * 1.45, 8, Color.WHITE, 4.0, true)


static func _shredder(canvas: CanvasItem, seed: int) -> void:
	_shape(canvas, _rect(-18, -46, 18, -20), Color.WHITE, seed + 1, 2.0)  # A sheet going in.
	for y in [-39.0, -32.0]:
		canvas.draw_line(Vector2(-11, y), Vector2(11, y), Color(Doodle.INK, 0.5), 1.5)
	_shape(canvas, _rect(-40, -22, 40, -2), STEEL, seed)
	canvas.draw_line(Vector2(-24, -17), Vector2(24, -17), Doodle.INK, 3.0)
	for i in 8:  # Strips coming out into the basket.
		var x := -28.0 + i * 8
		canvas.draw_line(Vector2(x, -2), Vector2(x + (3 if i % 2 else -3), 22), Doodle.INK, 2.0)
	_shape(canvas, PackedVector2Array([Vector2(-36, 14), Vector2(36, 14), Vector2(30, 43), Vector2(-30, 43)]), METAL, seed + 2)
	canvas.draw_circle(Vector2(31, -12), 3.5, Doodle.RED_PEN)


static func _metronome(canvas: CanvasItem, seed: int) -> void:
	_shape(canvas, PackedVector2Array([Vector2(-12, -44), Vector2(12, -44), Vector2(32, 42), Vector2(-32, 42)]), CLAY, seed)
	_shape(canvas, PackedVector2Array([Vector2(-7, -34), Vector2(7, -34), Vector2(17, 16), Vector2(-17, 16)]), MANILA, seed + 1, 2.0)
	for i in 5:
		canvas.draw_line(Vector2(-4, -26 + i * 9), Vector2(4, -26 + i * 9), Color(Doodle.INK, 0.6), 1.5)
	canvas.draw_line(Vector2(0, 22), Vector2(28, -38), Doodle.INK, 3.5)  # The ticking arm.
	_shape(canvas, PackedVector2Array([Vector2(16, -24), Vector2(28, -18), Vector2(24, -10), Vector2(12, -16)]), METAL, seed + 2, 2.0)
	canvas.draw_circle(Vector2(0, 26), 4, Doodle.INK)


static func _stress_ball(canvas: CanvasItem, seed: int) -> void:
	_oval(canvas, Vector2(0, 10), Vector2(37, 32), Doodle.HIGHLIGHTERS[3], seed)
	for side in [-1.0, 1.0]:  # Squeezed: a tired face.
		canvas.draw_polyline(PackedVector2Array([Vector2(side * 19, -3), Vector2(side * 9, 2), Vector2(side * 19, 7)]),
				Doodle.INK, 3.0)
	Doodle.arc(canvas, Vector2(0, 24), Vector2(10, 6), PI * 1.1, PI * 1.9, Doodle.INK, 3.0, seed + 1)
	for side in [-1.0, 1.0]:
		for i in 3:
			var out := Vector2(side, (i - 1) * 0.5).normalized()
			canvas.draw_line(Vector2(0, 10) + out * 42, Vector2(0, 10) + out * 49, Doodle.PENCIL, 2.0)


static func _paperweight(canvas: CanvasItem, seed: int) -> void:
	for i in 3:  # A few loose sheets it's holding down.
		_shape(canvas, _rect(-44 + i * 3, 38 - i * 5, 40 + i * 2, 43 - i * 5), Color.WHITE, seed + 5 + i, 1.5)
	var dome := PackedVector2Array()
	for i in 17:
		dome.append(Vector2(0, 28) + Vector2.from_angle(PI + PI * i / 16.0) * Vector2(34, 46))
	_shape(canvas, dome, WATER, seed)
	for i in 5:  # A flower sealed in the glass.
		_oval(canvas, Vector2(0, 8) + Vector2.from_angle(TAU * i / 5.0) * 9, Vector2(6, 6), Doodle.HIGHLIGHTERS[2], seed + i, 1.5)
	_oval(canvas, Vector2(0, 8), Vector2(5, 5), Doodle.HIGHLIGHTERS[1], seed, 1.5)
	canvas.draw_arc(Vector2(0, 20), 27, PI * 1.12, PI * 1.38, 8, Color.WHITE, 4.0, true)


static func _trophy(canvas: CanvasItem, seed: int) -> void:
	for side in [-1.0, 1.0]:
		Doodle.arc(canvas, Vector2(side * 24, -24), Vector2(14, 13), -PI / 2, PI * 1.5, Doodle.INK, 3.0, seed)
	_shape(canvas, PackedVector2Array([Vector2(-26, -42), Vector2(26, -42), Vector2(20, -10), Vector2(8, 4),
			Vector2(-8, 4), Vector2(-20, -10)]), Doodle.GOLD, seed)
	_shape(canvas, _rect(-5, 4, 5, 22), Doodle.GOLD, seed + 1, 2.0)
	_shape(canvas, _rect(-24, 22, 24, 43), CLAY, seed + 2)
	_shape(canvas, _rect(-13, 28, 13, 37), Doodle.GOLD_SHINE, seed + 3, 1.5)
	canvas.draw_line(Vector2(-16, -34), Vector2(-11, -12), Color.WHITE, 4.0)


static func _rolodex(canvas: CanvasItem, seed: int) -> void:
	_shape(canvas, _rect(-36, 30, 36, 43), STEEL, seed)
	for i in 5:  # Cards fanned round the spindle, each with a colored tab.
		var out := Vector2.from_angle(-PI / 2 + (i - 2) * 0.42)
		var side := out.orthogonal() * 22
		var foot := Vector2(0, 22)
		_shape(canvas, PackedVector2Array([foot + side * 0.7, foot + out * 56 + side, foot + out * 56 - side,
				foot - side * 0.7]), Color.WHITE, seed + 1 + i, 2.0)
		canvas.draw_line(foot + out * 50 - side * 0.5, foot + out * 50 + side * 0.3, Doodle.HIGHLIGHTERS[1 + i].darkened(0.15), 6.0)
	for x in [-30.0, 30.0]:
		_oval(canvas, Vector2(x, 20), Vector2(10, 10), METAL, seed + 9)


static func _abacus(canvas: CanvasItem, seed: int) -> void:
	_shape(canvas, _rect(-44, -36, 44, 42), CLAY, seed)
	_shape(canvas, _rect(-36, -28, 36, 34), Color.WHITE, seed + 1, 2.0)
	for row in 4:
		var y := -18.0 + row * 14
		canvas.draw_line(Vector2(-36, y), Vector2(36, y), Doodle.INK, 1.5)
		var left: int = [2, 4, 1, 3][row]  # Beads pushed to each end.
		for i in 5:
			var x := -29.0 + i * 10 if i < left else -11.0 + i * 10
			_oval(canvas, Vector2(x, y), Vector2(4.5, 6), Doodle.HIGHLIGHTERS[1 + row], seed + 2 + i, 2.0)


static func _piggy_bank(canvas: CanvasItem, seed: int) -> void:
	for x in [-24.0, 12.0]:  # Legs.
		_shape(canvas, _rect(x, 26, x + 13, 43), Doodle.HIGHLIGHTERS[2], seed + int(x), 2.5)
	_shape(canvas, PackedVector2Array([Vector2(-14, -20), Vector2(-4, -40), Vector2(8, -20)]), Doodle.HIGHLIGHTERS[2], seed + 1, 2.5)
	_oval(canvas, Vector2(-4, 8), Vector2(38, 30), Doodle.HIGHLIGHTERS[2], seed)
	_oval(canvas, Vector2(36, 10), Vector2(10, 12), Doodle.HIGHLIGHTERS[2], seed + 2)
	for y in [6.0, 14.0]:
		canvas.draw_circle(Vector2(36, y), 2, Doodle.INK)
	canvas.draw_circle(Vector2(18, -1), 3, Doodle.INK)
	canvas.draw_line(Vector2(-18, -16), Vector2(-2, -17), Doodle.INK, 4.0)  # The slot.
	Closet.draw_clip(canvas, Vector2(-12, -34), 0.9)
	Doodle.arc(canvas, Vector2(-45, 2), Vector2(6, 6), 0, PI * 1.7, Doodle.INK, 2.5, seed + 3)


static func _penny_jar(canvas: CanvasItem, seed: int) -> void:
	_shape(canvas, PackedVector2Array([Vector2(-20, -30), Vector2(20, -30), Vector2(31, -18), Vector2(29, 43),
			Vector2(-29, 43), Vector2(-31, -18)]), Color("e8f4ff"), seed)
	for spot in [Vector2(-16, 30), Vector2(2, 34), Vector2(17, 27), Vector2(-9, 14), Vector2(11, 8), Vector2(-17, -2)]:
		Closet.draw_clip(canvas, spot, 0.75)
	_shape(canvas, _rect(-24, -44, 24, -30), CLAY, seed + 1)
	canvas.draw_line(Vector2(-22, -10), Vector2(-20, 30), Color.WHITE, 4.0)


## Fills these points and outlines them in wobbly pen.
static func _shape(canvas: CanvasItem, points: PackedVector2Array, fill: Color, seed: int, width := 3.0) -> void:
	canvas.draw_colored_polygon(points, fill)
	for i in points.size():
		Doodle.line(canvas, points[i], points[(i + 1) % points.size()], Doodle.INK, width, seed * 7 + i)


static func _oval(canvas: CanvasItem, center: Vector2, radii: Vector2, fill: Color, seed: int, width := 3.0) -> void:
	canvas.draw_colored_polygon(_oval_points(center, radii), fill)
	if radii.x < SMALLEST_WOBBLY:
		canvas.draw_polyline(_oval_points(center, radii) + PackedVector2Array([center + Vector2(radii.x, 0)]), Doodle.INK, width, true)
	else:
		Doodle.arc(canvas, center, radii, 0.0, TAU + 0.3, Doodle.INK, width, seed)


static func _oval_points(center: Vector2, radii: Vector2) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in 24:
		points.append(center + Vector2.from_angle(TAU * i / 24.0) * radii)
	return points


static func _rect(left: float, top: float, right: float, bottom: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(left, top), Vector2(right, top), Vector2(right, bottom), Vector2(left, bottom)])


static func _moved(points: PackedVector2Array, by: Vector2) -> PackedVector2Array:
	var moved := PackedVector2Array()
	for point in points:
		moved.append(point + by)
	return moved
