## Every bin look in pen, for tools/bake_ink.gd. The back is drawn under the balls: its middle stays pale, so the
## numbers in front of it read at once, and only the mouth, the sides and the outline are dark.
extends RefCounted

const BOX := Rect2(100, 340, 560, 580)  # The part of the page the back's picture covers.
const FRONT_BOX := Rect2(130, 376, 460, 140)
const MIDDLE := Vector2(360, Game.BIN_TOP)
const MOUTH := Vector2(210, Game.MOUTH_DEPTH)
const HEAVY := 5.4
const BAND := 20.0  # How tall the rim's front is.
const BOX_STYLE := "banker"  # The archive box: "banker", "flaps", "sketch" or "reused". Bake the bins and the sheet after.
const RIM := Game.BIN_TOP + 14.0  # The box's front top edge.


## A point on the bin's floor: 0 is the bottom left corner, 1 the bottom right.
static func floor_point(t: float) -> Vector2:
	var angle := lerpf(PI, 0.0, t)
	return Vector2(360, Game.BIN_BOTTOM) + Vector2(cos(angle) * 160.0, sin(angle) * Game.FLOOR_DIP)


## A point on the front: across from the left side to the right, down from the rim to the floor, both 0 to 1.
static func at(across: float, down: float) -> Vector2:
	return (MIDDLE + Vector2(-cos(PI * across), sin(PI * across)) * MOUTH).lerp(floor_point(across), down)


static func outline() -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in 25:
		points.append(MIDDLE + Vector2.from_angle(PI + PI * i / 24.0) * MOUTH)
	for i in 25:
		points.append(floor_point(1.0 - i / 24.0))
	return points


static func ring(canvas: CanvasItem, down: float, color: Color, width: float, seed := 3) -> void:
	var points := PackedVector2Array()
	for i in 41:
		points.append(at(i / 40.0, down))
	Brush.stroke(canvas, points, color, width, seed)


static func strip(from: float, to: float, top := 0.0, bottom := 1.0) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in 9:
		points.append(at(lerpf(from, to, i / 8.0), top))
	for i in 9:
		points.append(at(lerpf(to, from, i / 8.0), bottom))
	return points


static func back(canvas: CanvasItem, look: String) -> void:
	for shadow in [[Vector2(424, 874), Vector2(186, 25), -0.25, 6.0], [Vector2(400, 872), Vector2(150, 18), 0.6, 3.0]]:
		Brush.hatch(canvas, Brush.oval(shadow[0], shadow[1]), shadow[2], 4.4, Color(Ink.BLUE, 0.8), 1.4, 11, "pen", shadow[3])
	if look == "box":
		match BOX_STYLE:
			"banker": _banker_back(canvas)
			"flaps": _flaps_back(canvas)
			"sketch": _sketch_back(canvas)
			"reused": _reused_back(canvas)
		return
	var body := outline()
	canvas.draw_colored_polygon(body, Ink.PAPER)
	match look:
		"mesh": _mesh(canvas, Ink.BLUE)
		"gold":
			Brush.hatch(canvas, body, 1.5, 15.0, Color(Ink.YELLOW, 0.5), 15.0, 3, "highlighter", 0.0)
			_mesh(canvas, Ink.BLUE)
		"wicker":
			Brush.hatch(canvas, body, 0.02, 16.0, Color(Ink.ORANGE, 0.3), 15.0, 3, "highlighter", 0.0)
			for i in range(1, 16):
				_seam(canvas, i / 16.0, Color(Ink.BLUE, 0.3), 1.5)
			for row in range(1, 14):  # Strands going over and under the stakes.
				for i in 16:
					if (i + row) % 2 == 0:
						for edge in [-0.018, 0.018]:
							var points := PackedVector2Array()
							for step in 6:
								points.append(at((i + step / 5.0) / 16.0, row / 14.0 + edge * sin(PI * (0.15 + step / 7.0))))
							Brush.stroke(canvas, points, Color(Ink.BLUE, 0.42), 1.6, row * 16 + i)
		"metal":
			for i in range(1, 19):  # Ribs, each with its own shadow.
				_seam(canvas, i / 19.0, Color(Ink.BLUE, 0.4), 1.7)
				if i % 2:
					Brush.hatch(canvas, strip(i / 19.0, (i + 0.34) / 19.0), 0.6, 6.0, Color(Ink.BLUE, 0.3), 1.2, i, "pen", 0.0)
			for down in [0.27, 0.3, 0.72, 0.75]:
				ring(canvas, down, Color(Ink.BLUE, 0.7), 2.0, int(down * 100))
	for side in [0.0, 1.0]:  # The sides turn away from the light.
		for deep in [0.15, 0.07]:
			Brush.hatch(canvas, strip(side, absf(side - deep)), 0.75 if deep > 0.1 else 0.05, 5.0, Color(Ink.BLUE, 0.55), 1.25, 6 + int(side), "pen", 0.5)
	var mouth := Brush.oval(MIDDLE, MOUTH, 60)
	canvas.draw_colored_polygon(mouth, Ink.PAPER)
	Brush.hatch(canvas, mouth, -0.5, 4.2, Color(Ink.BLUE, 0.85), 1.4, 8)
	Brush.hatch(canvas, mouth, 0.55, 4.6, Color(Ink.BLUE, 0.75), 1.3, 9)
	if look == "gold":
		Brush.arc(canvas, MIDDLE, MOUTH, PI, TAU, Color(Ink.YELLOW, 0.9), 13.0, 4)
	for pass_number in 3:  # The outline is reworked until it's the darkest thing on the page.
		var wide: float = [HEAVY, 3.2, 1.8][pass_number]
		var off := Vector2([0.0, 2.2, -2.6][pass_number], 0)
		Brush.arc(canvas, MIDDLE + Vector2(0, off.x * 0.6), MOUTH, PI * 0.99, PI * 2.01, Ink.DARK, wide, 4 + pass_number)
		Brush.line(canvas, body[0] + off, body[49] + off, Ink.DARK, wide, 1 + pass_number * 9)
		Brush.line(canvas, body[24] - off, body[25] - off, Ink.DARK, wide, 2 + pass_number * 9)
		Brush.arc(canvas, Vector2(360, Game.BIN_BOTTOM + off.x), Vector2(160, Game.FLOOR_DIP), -0.02, PI + 0.02, Ink.DARK, wide, 3 + pass_number)
	ring(canvas, 0.95, Ink.BLUE, 2.4)


## See-through wire diamonds, drawn lightly.
static func _mesh(canvas: CanvasItem, color: Color) -> void:
	Brush.hatch(canvas, outline(), -0.9, 9.0, Color(color, 0.17), 1.1, 5)
	for i in range(-4, 17):
		for slant in [0.25, -0.25]:
			var wire := PackedVector2Array()
			for step in 41:
				var across: float = i / 16.0 + slant * step / 40.0
				if across >= 0.0 and across <= 1.0:
					wire.append(at(across, step / 40.0))
			if wire.size() > 2:
				Brush.stroke(canvas, wire, Color(color, 0.36), 1.7, i * 2 + int(slant * 4) + 20)


static func _seam(canvas: CanvasItem, across: float, color: Color, width: float) -> void:
	Brush.line(canvas, at(across, 0.0), at(across, 1.0), color, width, int(across * 100))


## What every cardboard box is made of.

## The box wall's x at this height: -1 is the left one, 1 the right one. These are the walls the balls hit.
static func wall(side: float, y: float) -> float:
	return 360.0 + side * lerpf(210.0, 160.0, (y - Game.BIN_TOP) / (Game.BIN_BOTTOM - Game.BIN_TOP))


static func _pts(list: Array) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in range(0, list.size(), 2):
		points.append(Vector2(list[i], list[i + 1]))
	return points


## The front of the box, from its top edge down to the floor.
static func _face() -> PackedVector2Array:
	var points := _pts([wall(-1, RIM), RIM, wall(1, RIM), RIM])
	for i in 25:
		points.append(floor_point(1.0 - i / 24.0))
	return points


## Highlighter run back and forth over a shape: every stroke starts and stops a little differently.
static func _marker(canvas: CanvasItem, shape: PackedVector2Array, angle: float, tip: float, color: Color, seed: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var way := Vector2.from_angle(angle)
	var side := way.orthogonal()
	var low := INF
	var high := -INF
	var near := INF
	var far := -INF
	for point in shape:
		low = minf(low, point.dot(side))
		high = maxf(high, point.dot(side))
		near = minf(near, point.dot(way))
		far = maxf(far, point.dot(way))
	var at := low + tip * 0.5
	while at < high - tip * 0.25:
		var row := PackedVector2Array([side * at + way * (near - 5), side * at + way * (far + 5)])
		for piece in Geometry2D.intersect_polyline_with_polygon(row, shape):
			var from: Vector2 = piece[0] + way * rng.randf_range(0.04, 0.55) * tip
			var to: Vector2 = piece[-1] - way * rng.randf_range(-0.07, 0.6) * tip
			if (to - from).dot(way) > tip:
				Brush.stroke(canvas, Brush.hand_line(from, to + side * rng.randf_range(-0.1, 0.1) * tip, seed, 0.3, 0.008), color, tip, seed, "highlighter", 1.0)
		at += tip * rng.randf_range(0.86, 1.02)
		seed += 1


## A line drawn along a ruler.
static func _rule(canvas: CanvasItem, from: Vector2, to: Vector2, color: Color, width: float, seed := 1, tool := "pen") -> void:
	var points := PackedVector2Array()
	for i in 25:
		points.append(from.lerp(to, i / 24.0))
	Brush.stroke(canvas, points, color, width, seed, tool, 0.75)


## An edge of the box, ruled twice.
static func _edge(canvas: CanvasItem, from: Vector2, to: Vector2, seed: int, width := HEAVY, color := Ink.DARK) -> void:
	_rule(canvas, from, to, color, width, seed)
	var off := (to - from).orthogonal().normalized() * 1.8
	_rule(canvas, from + off, to - off * 0.4, Color(color, 0.7), width * 0.4, seed + 50)


static func _edges(canvas: CanvasItem, points: PackedVector2Array, seed: int, width := HEAVY) -> void:
	for i in points.size():
		_edge(canvas, points[i], points[(i + 1) % points.size()], seed + i, width)


static func _paper(canvas: CanvasItem, shape: PackedVector2Array, tone: float, seed: int, tip := 27.0) -> void:
	canvas.draw_colored_polygon(shape, Ink.PAPER)
	if tone > 0.0:  # Brown card is orange highlighter with the pencil rubbed over it.
		_marker(canvas, shape, 0.03, tip, Color(Ink.ORANGE, 0.55 * tone), seed)
		Brush.hatch(canvas, shape, -0.95, 6.0, Color(Ink.GRAPHITE, 0.2 * tone), 1.2, seed + 1, "pencil")


## A hand hole: the dark inside, and the lit edge of the card at the bottom.
static func _hole(canvas: CanvasItem, center: Vector2, radii: Vector2, seed: int) -> void:
	var points := PackedVector2Array()
	for i in 32:  # A slot with round ends.
		var turn := Vector2.from_angle(TAU * i / 32.0)
		points.append(center + Vector2(signf(turn.x) * pow(absf(turn.x), 0.6) * radii.x, signf(turn.y) * pow(absf(turn.y), 0.8) * radii.y))
	canvas.draw_colored_polygon(points, Ink.PAPER)
	Brush.hatch(canvas, points, -0.7, 2.8, Ink.DARK, 1.6, seed)
	Brush.hatch(canvas, points, 0.6, 4.0, Color(Ink.DARK, 0.7), 1.4, seed + 1)
	Brush.outline(canvas, points, 3.0, seed, Ink.DARK)
	Brush.arc(canvas, center + Vector2(0, 2), radii + Vector2(1, 2), 0.35, PI - 0.35, Color(Ink.DARK, 0.8), 1.6, seed + 3)


## A strip of clear tape: a faint yellow, torn ends and a gleam along it.
static func _tape(canvas: CanvasItem, from: Vector2, to: Vector2, tall: float, seed: int) -> void:
	var way := (to - from).normalized()
	var side := way.orthogonal() * tall / 2.0
	var shape := PackedVector2Array([from + side, to + side])
	for i in range(1, 6):
		shape.append(to + side.lerp(-side, i / 6.0) + way * (4.0 if i % 2 else -2.0))
	shape.append_array([to - side, from - side])
	for i in range(1, 6):
		shape.append(from - side.lerp(-side, i / 6.0) - way * (4.0 if i % 2 else -2.0))
	canvas.draw_colored_polygon(shape, Color(Ink.PAPER, 0.45))
	_rule(canvas, from, to, Color(Ink.YELLOW, 0.42), tall - 3.0, seed, "highlighter")
	for i in shape.size():
		Brush.line(canvas, shape[i], shape[(i + 1) % shape.size()], Color(Ink.GRAPHITE, 0.85), 1.4, seed + i)
	Brush.line(canvas, from.lerp(to, 0.08) + side * 0.45, from.lerp(to, 0.6) + side * 0.45, Color.WHITE, 2.6, seed)


## Handwriting with its middle here, turned a little.
static func _tilted(canvas: CanvasItem, text: String, center: Vector2, size: int, turn: float, color: Color, weight := 1) -> void:
	canvas.draw_set_transform(center, turn)
	Ink.words(canvas, text, Vector2.ZERO, size, color, weight)
	canvas.draw_set_transform(Vector2.ZERO)


## "banker": an office records box, seen a little from the right so one corner and a side show.

static func _banker_back(canvas: CanvasItem) -> void:
	var left := Vector2(wall(-1, RIM), RIM)
	var right := Vector2(wall(1, RIM), RIM)
	var far_left := Vector2(182, 370)
	var far_right := Vector2(618, 370)
	var far_foot := Vector2(560, 832)
	var foot := floor_point(1.0)

	var inside := PackedVector2Array([far_left, far_right, right, left])
	_paper(canvas, inside, 0.7, 11)
	Brush.hatch(canvas, _pts([far_left.x, far_left.y, far_right.x, far_right.y, 596, 400, far_left.x, 400]), -0.75, 4.6, Color(Ink.BLUE, 0.75), 1.4, 12)
	var end := _pts([left.x, left.y, far_left.x, far_left.y, far_left.x, RIM])  # The inside of the left end.
	Brush.hatch(canvas, end, 0.9, 3.8, Color(Ink.BLUE, 0.8), 1.4, 13)
	Brush.line(canvas, far_left, Vector2(far_left.x, RIM), Ink.DARK, 2.6, 14)

	var face := _face()
	_paper(canvas, face, 0.9, 15)
	Brush.hatch(canvas, strip(0.0, 0.1, 0.05), 0.75, 5.0, Color(Ink.BLUE, 0.45), 1.25, 16, "pen", 0.5)

	var end_side := PackedVector2Array([right, far_right, far_foot, foot])
	_paper(canvas, end_side, 1.0, 17)
	Brush.hatch(canvas, end_side, -1.0, 4.4, Color(Ink.BLUE, 0.75), 1.35, 18)
	Brush.hatch(canvas, end_side, 0.45, 8.0, Color(Ink.BLUE, 0.45), 1.2, 19)
	_rule(canvas, right + Vector2(0, 19), far_right + Vector2(-2, 19), Color(Ink.DARK, 0.85), 2.6, 20)  # The rim goes round.
	_hole(canvas, Vector2(583, 478), Vector2(10, 17), 20)
	_tilted(canvas, "BOX 3 of 96", Vector2(566, 650), 25, -1.45, Ink.DARK, 2)

	_hole(canvas, Vector2(360, 486), Vector2(44, 15), 22)  # The other one is round the side.

	var label := Rect2(236, 532, 248, 118)
	canvas.draw_rect(label, Ink.PAPER)
	Brush.shade(canvas, Brush.box(label), 28, 24)
	for line in [["CONTENTS", "old memos", 564.0], ["DATE", "last Friday?", 610.0]]:
		var wide := Ink.write(canvas, line[0], Vector2(248, line[2] + 6), 21, Ink.DARK, 2)
		Brush.line(canvas, Vector2(254 + wide, line[2] + 9), Vector2(472, line[2] + 8), Ink.BLUE, 1.6, int(line[2]))
		_tilted(canvas, line[1], Vector2(258 + wide + (214 - wide) / 2.0, line[2] - 2), 23, -0.03, Ink.BLUE, 0)
	Brush.line(canvas, Vector2(248, 636), Vector2(472, 635), Color(Ink.BLUE, 0.7), 1.4, 25)
	Brush.outline(canvas, Brush.box(label), 3.0, 26, Ink.DARK)
	_tape(canvas, Vector2(212, 554), Vector2(266, 520), 25, 27)
	_tape(canvas, Vector2(456, 520), Vector2(508, 552), 25, 29)

	_edge(canvas, far_left, far_right, 31, 5.0)
	_edge(canvas, left, far_left, 32, 4.2)
	_edge(canvas, right, far_right, 33, 4.6)
	_edge(canvas, far_right, far_foot, 34)
	_edge(canvas, foot, far_foot, 35, 4.6)
	_edge(canvas, left, floor_point(0.0), 36)
	_edge(canvas, right, foot, 37)
	Brush.arc(canvas, Vector2(360, Game.BIN_BOTTOM), Vector2(160, Game.FLOOR_DIP), 0, PI, Ink.DARK, HEAVY, 38)
	Brush.arc(canvas, Vector2(360, Game.BIN_BOTTOM - 8), Vector2(158, Game.FLOOR_DIP), 0.08, PI - 0.08, Color(Ink.BLUE, 0.7), 1.8, 39)


static func _banker_front(canvas: CanvasItem) -> void:
	var left := Vector2(wall(-1, RIM), RIM)
	var right := Vector2(wall(1, RIM), RIM)
	var drop := Vector2(1, 19)
	var band := PackedVector2Array([left, right, right + Vector2(-drop.x, drop.y), left + drop])
	_paper(canvas, band, 1.0, 41)
	_rule(canvas, left + Vector2(5, 7), right + Vector2(-5, 7), Color(Ink.BLUE, 0.75), 1.6, 42)  # Where the card is folded over.
	Brush.hatch(canvas, PackedVector2Array([left + Vector2(2, 9), right + Vector2(-2, 9), right + Vector2(-2, 18), left + Vector2(2, 18)]),
			-0.9, 7.0, Color(Ink.BLUE, 0.4), 1.2, 45)
	_edges(canvas, band, 43, 4.2)


static func _banker_icon(canvas: CanvasItem, center: Vector2, width: float) -> void:
	var at := func(x: float, y: float) -> Vector2: return center + Vector2(x, y) * width
	var face := PackedVector2Array([at.call(-0.54, -0.3), at.call(0.38, -0.3), at.call(0.33, 0.5), at.call(-0.49, 0.5)])
	var side := PackedVector2Array([face[1], at.call(0.58, -0.48), at.call(0.52, 0.34), face[2]])
	var inside := PackedVector2Array([face[0], at.call(-0.34, -0.48), side[1], face[1]])
	_paper(canvas, inside, 0.9, 3, width * 0.1)
	Brush.hatch(canvas, inside, -0.6, 3.6, Ink.BLUE, 1.3, 4)
	_paper(canvas, face, 0.9, 5, width * 0.1)
	_paper(canvas, side, 1.0, 6, width * 0.1)
	Brush.hatch(canvas, side, -1.0, 3.8, Color(Ink.BLUE, 0.85), 1.3, 7)
	_hole(canvas, at.call(-0.08, -0.14), Vector2(0.14, 0.045) * width, 8)
	_hole(canvas, at.call(0.475, -0.19), Vector2(0.035, 0.07) * width, 9)
	var label := Rect2(at.call(-0.37, 0.0), Vector2(0.58, 0.32) * width)
	canvas.draw_rect(label, Ink.PAPER)
	Brush.outline(canvas, Brush.box(label), width * 0.016, 9, Ink.DARK)
	for down in [0.34, 0.68]:
		var from := label.position + label.size * Vector2(0.1, down)
		Brush.line(canvas, from, from + Vector2(label.size.x * 0.24, 0), Ink.DARK, width * 0.028, 10)
		Brush.line(canvas, from + Vector2(label.size.x * 0.34, 0), from + Vector2(label.size.x * 0.8, 0), Ink.BLUE, width * 0.012, 11)
	_edges(canvas, face, 12, width * 0.04)
	_edge(canvas, side[0], side[1], 16, width * 0.032)
	_edge(canvas, side[1], side[2], 17, width * 0.04)
	_edge(canvas, side[2], side[3], 18, width * 0.032)
	_edge(canvas, inside[0], inside[1], 19, width * 0.032)
	_edge(canvas, inside[1], inside[2], 20, width * 0.032)
	Brush.line(canvas, inside[1], at.call(-0.34, -0.3), Ink.DARK, width * 0.02, 21)


## "flaps": a moving box with all four flaps open.

static func _flap(canvas: CanvasItem, shape: PackedVector2Array, shade: float, seed: int) -> void:
	_paper(canvas, shape, 0.85, seed)
	if shade > 0.0:
		Brush.hatch(canvas, shape, -0.9, 5.0, Color(Ink.BLUE, shade), 1.3, seed + 3)
	_edges(canvas, shape, seed + 5, 4.4)


static func _flaps_back(canvas: CanvasItem) -> void:
	var left := Vector2(wall(-1, RIM), RIM)
	var right := Vector2(wall(1, RIM), RIM)
	var far_left := Vector2(176, 402)
	var far_right := Vector2(544, 402)
	var inside := PackedVector2Array([far_left, far_right, right, left])
	_paper(canvas, inside, 1.0, 51)
	Brush.hatch(canvas, inside, -0.5, 4.4, Color(Ink.BLUE, 0.8), 1.4, 52)
	Brush.hatch(canvas, inside, 0.55, 5.6, Color(Ink.BLUE, 0.6), 1.3, 53)

	var face := _face()
	_paper(canvas, face, 0.75, 54)
	for side in [0.0, 1.0]:
		Brush.hatch(canvas, strip(side, absf(side - 0.1), 0.05), 0.75, 5.0, Color(Ink.BLUE, 0.45), 1.25, 55 + int(side), "pen", 0.5)

	_tilted(canvas, "THIS WAY UP", Vector2(265, 594), 25, -0.02, Ink.DARK, 2)
	for x in [239.0, 291.0]:
		var arrow := _pts([x - 8, 569, x - 8, 530, x - 21, 530, x, 500, x + 21, 530, x + 8, 530, x + 8, 569])
		Brush.hatch(canvas, arrow, -0.8, 3.2, Ink.DARK, 1.5, int(x))
		_edges(canvas, arrow, int(x) + 1, 3.0)
	_rule(canvas, Vector2(213, 576), Vector2(318, 576), Ink.DARK, 4.0, 57)

	canvas.draw_set_transform(Vector2(452, 552), -0.14)  # The rubber stamp, pressed a bit crooked.
	var stamp := Rect2(-78, -29, 156, 58)
	for grow in [0.0, -7.0]:
		var frame := Brush.box(stamp.grow(grow))
		for i in 4:
			_rule(canvas, frame[i], frame[(i + 1) % 4], Color(Ink.RED, 0.92), 4.6 if grow == 0.0 else 1.8, 58 + i)
	Ink.words(canvas, "FRAGILE", Vector2.ZERO, 36, Ink.RED, 3)
	var rng := RandomNumberGenerator.new()
	rng.seed = 6
	for i in 240:  # Where the rubber didn't touch.
		canvas.draw_circle(Vector2(rng.randf_range(-78, 78), rng.randf_range(-29, 29)), rng.randf_range(0.4, 1.3), Color(Ink.PAPER, 0.9))
	canvas.draw_set_transform(Vector2.ZERO)

	_edge(canvas, left, floor_point(0.0), 61)
	_edge(canvas, right, floor_point(1.0), 62)
	Brush.arc(canvas, Vector2(360, Game.BIN_BOTTOM), Vector2(160, Game.FLOOR_DIP), 0, PI, Ink.DARK, HEAVY, 63)

	var back_flap := _pts([far_left.x, far_left.y, 190, 344, 530, 344, far_right.x, far_right.y])
	_flap(canvas, back_flap, 0.0, 65)
	Brush.hatch(canvas, _pts([177, 396, 543, 396, far_right.x, far_right.y, far_left.x, far_left.y]), 1.2, 3.6, Color(Ink.BLUE, 0.7), 1.3, 66)
	_tape(canvas, Vector2(362, 338 + 6), Vector2(358, 392), 44, 67)
	_flap(canvas, _pts([left.x, left.y, 103, 524, 106, 438, far_left.x, far_left.y]), 0.35, 70)
	_flap(canvas, _pts([right.x, right.y, 617, 524, 614, 438, far_right.x, far_right.y]), 0.65, 80)


## The near flap hangs down over the front, kept short so it hides little of the balls.
static func _flaps_front(canvas: CanvasItem) -> void:
	var left := wall(-1, RIM)
	var right := wall(1, RIM)
	var flap := _pts([left, RIM, right, RIM, right - 26, RIM + 29, left + 26, RIM + 29])
	_paper(canvas, flap, 1.0, 91)
	Brush.hatch(canvas, _pts([left + 18, RIM + 20, right - 18, RIM + 20, right - 26, RIM + 29, left + 26, RIM + 29]), -0.9, 4.0, Color(Ink.BLUE, 0.65), 1.3, 92)
	_tape(canvas, Vector2(360, RIM - 2), Vector2(361, RIM + 28), 44, 93)
	_rule(canvas, Vector2(left + 8, RIM + 6), Vector2(right - 8, RIM + 6), Color(Ink.BLUE, 0.6), 1.5, 94)
	_edges(canvas, flap, 95, 4.4)


static func _flaps_icon(canvas: CanvasItem, center: Vector2, width: float) -> void:
	var at := func(x: float, y: float) -> Vector2: return center + Vector2(x, y) * width
	var pen := width * 0.034
	var face := PackedVector2Array([at.call(-0.44, -0.18), at.call(0.44, -0.18), at.call(0.36, 0.52), at.call(-0.36, 0.52)])
	var inside := PackedVector2Array([at.call(-0.36, -0.3), at.call(0.36, -0.3), face[1], face[0]])
	_paper(canvas, inside, 1.0, 3, width * 0.1)
	Brush.hatch(canvas, inside, -0.6, 3.4, Ink.BLUE, 1.4, 4)
	var flaps := [PackedVector2Array([inside[0], at.call(-0.33, -0.55), at.call(0.33, -0.55), inside[1]]),
			PackedVector2Array([face[0], at.call(-0.66, 0.08), at.call(-0.64, -0.22), inside[0]]),
			PackedVector2Array([face[1], at.call(0.66, 0.08), at.call(0.64, -0.22), inside[1]])]
	for i in 3:
		_paper(canvas, flaps[i], 1.0, 5 + i, width * 0.1)
		if i:
			Brush.hatch(canvas, flaps[i], -0.9, 4.0, Color(Ink.BLUE, 0.6), 1.3, 8 + i)
		_edges(canvas, flaps[i], 11 + i * 4, pen)
	_paper(canvas, face, 0.9, 23, width * 0.1)
	for x in [-0.22, -0.02]:
		var arrow := PackedVector2Array([at.call(x - 0.03, 0.3), at.call(x - 0.03, 0.13), at.call(x - 0.08, 0.13), at.call(x, 0.02),
				at.call(x + 0.08, 0.13), at.call(x + 0.03, 0.13), at.call(x + 0.03, 0.3)])
		canvas.draw_colored_polygon(arrow, Ink.DARK)
		_edges(canvas, arrow, 24, pen * 0.6)
	_rule(canvas, at.call(-0.31, 0.36), at.call(0.07, 0.36), Ink.DARK, pen, 25)
	var stamp := PackedVector2Array([at.call(0.08, 0.27), at.call(0.33, 0.22), at.call(0.35, 0.35), at.call(0.1, 0.4)])
	_edges(canvas, stamp, 26, pen * 0.55)
	for i in 4:
		_rule(canvas, stamp[0].lerp(stamp[1], 0.15 + i * 0.23), stamp[3].lerp(stamp[2], 0.15 + i * 0.23), Ink.RED, pen, 30 + i)
	for i in 4:
		Brush.line(canvas, stamp[i], stamp[(i + 1) % 4], Ink.RED, pen * 0.6, 34 + i)
	_edges(canvas, face, 38, pen * 1.2)
	var flap := PackedVector2Array([face[0], face[1], at.call(0.37, -0.07), at.call(-0.37, -0.07)])
	_paper(canvas, flap, 1.0, 42, width * 0.1)
	_edges(canvas, flap, 43, pen)


## "sketch": a box doodled see-through, with the edges you can't see dashed.

const DEEP := Vector2(44, -56)  # From a front corner to the one behind it.
const BASE := 884.0  # The front bottom edge, low enough that the balls stand on the box's floor.


static func _sketch_corners() -> PackedVector2Array:
	var front := _pts([wall(-1, RIM), RIM, wall(1, RIM), RIM, wall(1, BASE), BASE, wall(-1, BASE), BASE])
	return front + Brush.moved(front, DEEP)


static func _dashes(canvas: CanvasItem, from: Vector2, to: Vector2, seed: int, width := 2.2) -> void:
	var count := maxi(2, int(from.distance_to(to) / 26.0))
	for i in count:
		_rule(canvas, from.lerp(to, float(i) / count), from.lerp(to, (i + 0.58) / count), Color(Ink.BLUE, 0.6), width, seed + i)


## A measurement: a thin line between two ticks, with its number beside the middle.
static func _measure(canvas: CanvasItem, from: Vector2, to: Vector2, text: String, at: Vector2, seed: int) -> void:
	var way := (to - from).normalized()
	var side := way.orthogonal() * 9.0
	_rule(canvas, from, to, Ink.GRAPHITE, 1.8, seed)
	for end in [[from, 1.0], [to, -1.0]]:
		_rule(canvas, end[0] - side, end[0] + side, Ink.GRAPHITE, 1.8, seed + 1)
		for barb in [-1.0, 1.0]:
			_rule(canvas, end[0], end[0] + (way * end[1] * 13.0 + side * barb * 0.5), Ink.GRAPHITE, 1.6, seed + 2)
	Ink.words(canvas, text, at, 24, Ink.GRAPHITE, 1)


static func _open_flap(canvas: CanvasItem, shape: PackedVector2Array, width: float, seed: int) -> void:
	_marker(canvas, shape, -0.45, width * 5.0, Color(Ink.ORANGE, 0.5), seed + 5)
	Brush.hatch(canvas, shape, -0.8, width * 2.6, Color(Ink.GRAPHITE, 0.6), 1.2, seed, "pencil")
	for i in 3:
		_edge(canvas, shape[i], shape[i + 1], seed + i, width)


static func _sketch_back(canvas: CanvasItem) -> void:
	var c := _sketch_corners()
	var side := PackedVector2Array([c[1], c[5], c[6], c[2]])
	canvas.draw_colored_polygon(PackedVector2Array([c[0], c[4], c[5], c[6], c[2], c[3]]), Ink.PAPER)
	_marker(canvas, side, -1.25, 22.0, Color(Ink.ORANGE, 0.62), 101)
	Brush.hatch(canvas, side, -0.8, 7.0, Color(Ink.GRAPHITE, 0.7), 1.3, 102, "pencil")
	Brush.hatch(canvas, PackedVector2Array([c[4], c[5], c[1], c[0]]), -0.8, 9.0, Color(Ink.GRAPHITE, 0.55), 1.3, 103, "pencil")  # The inside of the far wall.

	# The pencil lines it was built with, run on past the corners.
	for pair in [[0, 1], [4, 5], [3, 2], [0, 3], [1, 2], [5, 6], [0, 4], [1, 5], [2, 6]]:
		var from: Vector2 = c[pair[0]]
		var to: Vector2 = c[pair[1]]
		var over := (to - from).normalized() * (14.0 if pair[0] + 4 == pair[1] else 24.0)
		_rule(canvas, from - over, to + over, Color(Ink.GRAPHITE, 0.6), 1.4, pair[0] * 8 + pair[1], "pencil")
	_dashes(canvas, c[4], c[7], 110)
	_dashes(canvas, c[7], c[6], 130)
	_dashes(canvas, c[3], c[7], 150)
	_dashes(canvas, c[0], c[2], 160, 1.4)  # The cross that finds the middle of the front.
	_dashes(canvas, c[1], c[3], 180, 1.4)
	for pair in [[4, 5], [0, 4], [1, 5], [5, 6], [2, 6], [1, 2], [0, 3], [3, 2]]:
		_edge(canvas, c[pair[0]], c[pair[1]], 200 + pair[0] * 8 + pair[1], 4.4)
	for corner in c:
		Brush.dot(canvas, corner, 3.6, Ink.DARK)
	_open_flap(canvas, _pts([c[0].x, c[0].y, 106, 462, 134, 408, c[4].x, c[4].y]), 3.0, 210)
	_open_flap(canvas, _pts([c[1].x, c[1].y, 624, 428, 654, 370, c[5].x, c[5].y]), 3.0, 214)

	_measure(canvas, Vector2(c[3].x, 908), Vector2(c[2].x, 908), "", Vector2.ZERO, 220)
	canvas.draw_rect(Rect2(326, 896, 68, 23), Ink.PAPER)
	Ink.words(canvas, "32 cm", Vector2(360, 906), 23, Ink.GRAPHITE, 1)
	_measure(canvas, Vector2(122, 476), Vector2(166, BASE), "", Vector2.ZERO, 230)
	canvas.draw_rect(Rect2(114, 556, 40, 28), Ink.PAPER)
	Ink.words(canvas, "44", Vector2(134, 570), 25, Ink.GRAPHITE, 1)
	_tilted(canvas, "box (empty?)", Vector2(360, 357), 25, -0.02, Ink.GRAPHITE, 0)
	_tilted(canvas, "brown", Vector2(486, 505), 28, -0.06, Ink.BLUE, 0)  # A note to color it in one day.
	_rule(canvas, Vector2(524, 505), Vector2(570, 516), Ink.BLUE, 1.8, 240)
	for barb in [Vector2(-13, -10), Vector2(-15, 3)]:
		_rule(canvas, Vector2(570, 516), Vector2(570, 516) + barb, Ink.BLUE, 1.8, 241)


static func _sketch_front(canvas: CanvasItem) -> void:
	var c := _sketch_corners()
	_rule(canvas, c[0] - Vector2(16, 0), c[1] + Vector2(16, 0), Color(Ink.GRAPHITE, 0.6), 1.4, 1, "pencil")
	_edge(canvas, c[0], c[1], 240, 5.0)
	for corner in [c[0], c[1]]:
		Brush.dot(canvas, corner, 3.8, Ink.DARK)


static func _sketch_icon(canvas: CanvasItem, center: Vector2, width: float) -> void:
	var pen := width * 0.03
	var front := PackedVector2Array()
	for corner in [Vector2(-0.54, -0.3), Vector2(0.34, -0.3), Vector2(0.27, 0.52), Vector2(-0.47, 0.52)]:
		front.append(center + corner * width)
	var c := front + Brush.moved(front, Vector2(0.24, -0.24) * width)
	var side := PackedVector2Array([c[1], c[5], c[6], c[2]])
	_marker(canvas, side, -1.25, width * 0.1, Color(Ink.ORANGE, 0.75), 3)
	Brush.hatch(canvas, side, -0.8, 5.0, Color(Ink.GRAPHITE, 0.8), 1.2, 4, "pencil")
	for pair in [[0, 1], [3, 2], [0, 3], [1, 2], [0, 4], [2, 6]]:
		var over: Vector2 = (c[pair[1]] - c[pair[0]]).normalized() * width * 0.07
		_rule(canvas, c[pair[0]] - over, c[pair[1]] + over, Color(Ink.GRAPHITE, 0.7), pen * 0.4, pair[1], "pencil")
	for pair in [[4, 7], [7, 6], [3, 7]]:
		for i in 5:
			_rule(canvas, c[pair[0]].lerp(c[pair[1]], i / 5.0), c[pair[0]].lerp(c[pair[1]], (i + 0.6) / 5.0), Ink.BLUE, pen * 0.6, i)
	for pair in [[4, 5], [0, 4], [1, 5], [5, 6], [2, 6], [1, 2], [0, 3], [3, 2], [0, 1]]:
		_edge(canvas, c[pair[0]], c[pair[1]], pair[0] * 8 + pair[1], pen * 1.1)
	for corner in c:
		Brush.dot(canvas, corner, pen * 0.8, Ink.DARK)
	var out := Vector2(0.14, 0.04) * width
	for flap in [[c[0], c[0] + out * Vector2(-1, 1), c[4] + out * Vector2(-1, 1), c[4]],
			[c[1], c[1] + out * Vector2(1, -1), c[5] + out * Vector2(1, -1), c[5]]]:
		_open_flap(canvas, PackedVector2Array(flap), pen * 0.8, 40)


## "reused": a shipping box on its third job: thick corrugated walls, stubby flaps and old names crossed out.

## The cut edge of corrugated card: two skins with the wavy paper between them.
static func _flute(canvas: CanvasItem, from: Vector2, to: Vector2, thick: float, seed: int) -> void:
	var way := (to - from).normalized()
	var side := way.orthogonal() * thick / 2.0
	var length := from.distance_to(to)
	canvas.draw_colored_polygon(PackedVector2Array([from + side, to + side, to - side, from - side]), Ink.PAPER)
	_rule(canvas, from, to, Color(Ink.ORANGE, 0.6), thick - 2.0, seed, "highlighter")
	var wave := PackedVector2Array()
	for i in int(length / 2.0) + 1:
		wave.append(from + way * i * 2.0 + side * 0.72 * sin(i * 2.0 * TAU / 15.0))
	Brush.stroke(canvas, wave, Ink.BLUE, 1.9, seed + 1)
	_edge(canvas, from + side, to + side, seed + 2, 3.6)
	_edge(canvas, from - side, to - side, seed + 3, 3.6)
	_rule(canvas, from + side, from - side, Ink.DARK, 3.4, seed + 4)
	_rule(canvas, to + side, to - side, Ink.DARK, 3.4, seed + 5)


static func _crossed_out(canvas: CanvasItem, text: String, center: Vector2, size: int, turn: float, seed: int) -> void:
	_tilted(canvas, text, center, size, turn, Ink.BLUE, 1)
	var half := Vector2.from_angle(turn) * (Ink.width(text, size) / 2.0 + 8.0)
	for off in [-3.0, 4.0]:
		Brush.line(canvas, center - half + Vector2(0, off), center + half + Vector2(0, -off * 0.6), Ink.DARK, 2.8, seed + int(off))


static func _reused_back(canvas: CanvasItem) -> void:
	var left := Vector2(wall(-1, RIM), RIM)
	var right := Vector2(wall(1, RIM), RIM)
	var far_left := Vector2(172, 380)
	var far_right := Vector2(548, 380)
	var inside := PackedVector2Array([far_left, far_right, right, left])
	_paper(canvas, inside, 1.0, 121)
	Brush.hatch(canvas, inside, -0.5, 4.4, Color(Ink.BLUE, 0.8), 1.4, 122)
	Brush.hatch(canvas, inside, 0.55, 6.0, Color(Ink.BLUE, 0.55), 1.3, 123)

	var face := _face()
	_paper(canvas, face, 1.0, 124)
	for side in [0.0, 1.0]:
		Brush.hatch(canvas, strip(side, absf(side - 0.13), 0.03), 0.75, 4.4, Color(Ink.BLUE, 0.6), 1.3, 125 + int(side), "pen", 0.5)

	_crossed_out(canvas, "Q3 FILES", Vector2(268, 486), 32, -0.08, 130)
	_crossed_out(canvas, "PARTY HATS", Vector2(428, 529), 30, 0.05, 140)
	_tilted(canvas, "MISC.", Vector2(352, 598), 74, -0.04, Ink.DARK, 6)
	for i in 2:
		Brush.line(canvas, Vector2(280 + i * 14, 640 + i * 9), Vector2(432 - i * 8, 632 + i * 9), Ink.DARK, 4.4 - i, 150 + i)
	_tilted(canvas, "do not ship!", Vector2(460, 482), 24, 0.09, Ink.RED, 1)
	_tape(canvas, Vector2(176, 672), Vector2(250, 700), 36, 153)
	_tape(canvas, Vector2(540, 650), Vector2(478, 672), 32, 155)

	var floor_line := Vector2(360, Game.BIN_BOTTOM)
	Brush.arc(canvas, floor_line, Vector2(160, Game.FLOOR_DIP), 0, PI, Ink.DARK, HEAVY, 157)
	Brush.arc(canvas, floor_line + Vector2(0, -12), Vector2(152, Game.FLOOR_DIP), 0.05, PI - 0.05, Ink.DARK, 3.0, 158)
	_flute(canvas, left + Vector2(2, 6), floor_point(0.0) + Vector2(3, -4), 17.0, 160)
	_flute(canvas, right + Vector2(-2, 6), floor_point(1.0) + Vector2(-3, -4), 17.0, 170)

	# Flaps that have been bent once too often.
	var back_flap := _pts([far_left.x, far_left.y, 178, 346, 300, 350, 318, 362, 336, 347, 540, 342, far_right.x, far_right.y])
	_flap(canvas, back_flap, 0.0, 180)
	_tape(canvas, Vector2(428, 334 + 8), Vector2(440, 392), 40, 183)
	_flap(canvas, _pts([left.x, left.y, 108, 462, 126, 408, far_left.x, far_left.y]), 0.45, 190)
	_flap(canvas, _pts([right.x, right.y, 620, 418, 590, 374, far_right.x, far_right.y]), 0.6, 200)


static func _reused_front(canvas: CanvasItem) -> void:
	var left := wall(-1, RIM)
	var right := wall(1, RIM)
	_flute(canvas, Vector2(left - 2, RIM + 6), Vector2(right + 2, RIM + 6), 19.0, 210)
	_tape(canvas, Vector2(219, RIM - 6), Vector2(223, RIM + 22), 38, 220)


static func _reused_icon(canvas: CanvasItem, center: Vector2, width: float) -> void:
	var at := func(x: float, y: float) -> Vector2: return center + Vector2(x, y) * width
	var pen := width * 0.034
	var face := PackedVector2Array([at.call(-0.47, -0.24), at.call(0.47, -0.24), at.call(0.38, 0.52), at.call(-0.38, 0.52)])
	var inside := PackedVector2Array([at.call(-0.38, -0.38), at.call(0.38, -0.38), face[1], face[0]])
	_paper(canvas, inside, 1.0, 3, width * 0.1)
	Brush.hatch(canvas, inside, -0.6, 3.4, Ink.BLUE, 1.4, 4)
	var flaps := [PackedVector2Array([face[0], at.call(-0.68, -0.04), at.call(-0.62, -0.34), inside[0]]),
			PackedVector2Array([face[1], at.call(0.68, -0.38), at.call(0.5, -0.56), inside[1]])]
	for i in 2:
		_paper(canvas, flaps[i], 1.0, 5 + i, width * 0.1)
		Brush.hatch(canvas, flaps[i], -0.9, 4.0, Color(Ink.BLUE, 0.6), 1.3, 8 + i)
		_edges(canvas, flaps[i], 11 + i * 4, pen)
	_paper(canvas, face, 1.0, 23, width * 0.1)
	for row in [[-0.06, 0.3], [0.04, 0.24]]:
		var y: float = row[0]
		Brush.line(canvas, at.call(-row[1], y), at.call(row[1], y - 0.02), Color(Ink.BLUE, 0.8), pen * 0.6, 24)
		Brush.line(canvas, at.call(-row[1], y + 0.025), at.call(row[1], y - 0.035), Ink.DARK, pen * 0.6, 25)
	_tilted(canvas, "MISC", at.call(0.0, 0.25), int(width * 0.25), -0.04, Ink.DARK, int(width * 0.02))
	for i in [1, 2]:
		Brush.line(canvas, face[i], face[(i + 1) % 4], Ink.DARK, pen * 1.4, 26 + i)
	Brush.line(canvas, face[3], face[0], Ink.DARK, pen * 1.4, 29)
	var lip := Vector2(0, width * 0.09)  # The same cut edge as the big drawing's, along the top.
	var from := face[0] + lip * 0.5
	var to := face[1] + lip * 0.5
	canvas.draw_colored_polygon(PackedVector2Array([face[0], face[1], face[1] + lip, face[0] + lip]), Ink.ORANGE.lerp(Ink.PAPER, 0.4))
	var wave := PackedVector2Array()
	for i in 61:
		wave.append(from.lerp(to, i / 60.0) + Vector2(0, sin(i * TAU / 6.0) * width * 0.025))
	Brush.stroke(canvas, wave, Ink.BLUE, pen * 0.5, 30)
	_edge(canvas, face[0], face[1], 31, pen)
	_edge(canvas, face[0] + lip, face[1] + lip, 32, pen)


## The front lip, over the balls.
static func front(canvas: CanvasItem, look: String) -> void:
	if look == "box":
		match BOX_STYLE:
			"banker": _banker_front(canvas)
			"flaps": _flaps_front(canvas)
			"sketch": _sketch_front(canvas)
			"reused": _reused_front(canvas)
		return
	var band := PackedVector2Array()
	for i in 49:
		band.append(MIDDLE + Vector2.from_angle(PI * i / 48.0) * MOUTH)
	var lower := Brush.moved(band, Vector2(0, BAND))
	lower.reverse()
	canvas.draw_colored_polygon(band + lower, Ink.PAPER)
	match look:
		"gold":
			Brush.arc(canvas, MIDDLE + Vector2(0, BAND / 2), MOUTH, 0.02, PI - 0.02, Ink.PAPER, BAND, 3)
			Brush.stroke(canvas, Brush.moved(band, Vector2(0, BAND / 2)), Color(Ink.YELLOW, 0.95), BAND, 3, "highlighter")
		"wicker":
			Brush.stroke(canvas, Brush.moved(band, Vector2(0, BAND / 2)), Color(Ink.ORANGE, 0.45), BAND, 3, "highlighter")
	for i in 60:  # Round metal: tone at both ends, bare paper where the light hits. The basket's rim is a braid all along.
		var t := i / 59.0
		if look != "wicker" and t > 0.2 and t < 0.66:
			continue
		var top := MIDDLE + Vector2(-cos(PI * t), sin(PI * t)) * MOUTH
		if look == "wicker":
			if i % 2 == 0:
				Brush.line(canvas, top + Vector2(-6, 2), top + Vector2(6, BAND - 1), Ink.BLUE, 2.0, i)
		else:
			Brush.line(canvas, top + Vector2(2, 2), top + Vector2(-2, BAND - 1), Color(Ink.BLUE, 0.8), 1.4, i)
	for pass_number in 2:
		var off := pass_number * 1.8
		Brush.arc(canvas, MIDDLE + Vector2(0, off), MOUTH, -0.02, PI + 0.02, Ink.DARK, [HEAVY, 2.4][pass_number], 5 + pass_number)
		Brush.arc(canvas, MIDDLE + Vector2(0, BAND + off), MOUTH * Vector2(0.995, 1.0), 0.03, PI - 0.03, Ink.DARK, [3.8, 1.8][pass_number], 7 + pass_number)
	if look == "metal":
		Brush.arc(canvas, MIDDLE + Vector2(0, BAND * 0.55), MOUTH, 0.1, PI - 0.1, Color(Ink.BLUE, 0.8), 1.8, 9)
	if look == "gold":
		for t in [0.22, 0.45, 0.8]:
			Brush.sparkle(canvas, MIDDLE + Vector2(-cos(PI * t), sin(PI * t)) * MOUTH + Vector2(0, BAND / 2), 12.0)


## A small drawing of a bin, its mouth this wide.
static func icon(canvas: CanvasItem, look: String, center: Vector2, width: float) -> void:
	if look == "box":
		match BOX_STYLE:
			"banker": _banker_icon(canvas, center, width)
			"flaps": _flaps_icon(canvas, center, width)
			"sketch": _sketch_icon(canvas, center, width)
			"reused": _reused_icon(canvas, center, width)
		return
	var half := width / 2.0
	var tall := width * 1.05
	var top := center.y - tall / 2.0
	var pen := maxf(2.0, width * 0.034)
	var oval := Vector2(half, width * 0.12)
	var corners := PackedVector2Array([Vector2(center.x - half, top), Vector2(center.x + half, top),
			Vector2(center.x + half * 0.76, top + tall), Vector2(center.x - half * 0.76, top + tall)])
	var fill: Color = {"wicker": Ink.ORANGE.lerp(Color.WHITE, 0.4), "gold": Ink.YELLOW}.get(look, Color.WHITE)
	var body := corners.duplicate()
	for i in range(1, 12):  # The bottom curves.
		body.insert(2 + i, corners[2].lerp(corners[3], i / 12.0) + Vector2(0, sin(PI * i / 12.0) * oval.y))
	Brush.tint(canvas, body, fill, 4)
	var spot := func(t: float, down: float) -> Vector2:
		return corners[0].lerp(corners[1], t).lerp(corners[3].lerp(corners[2], t), down) + Vector2(0, sin(PI * t) * oval.y)
	match look:
		"mesh", "gold":
			for i in range(-2, 8):
				for slant in [0.3, -0.3]:
					var from := clampf(i / 6.0, 0.0, 1.0)
					var to: float = clampf(i / 6.0 + slant, 0.0, 1.0)
					if absf(from - to) > 0.02:
						Brush.line(canvas, spot.call(from, (from - i / 6.0) / slant), spot.call(to, (to - i / 6.0) / slant), Color(Ink.BLUE, 0.6), pen * 0.5, i + 9)
		"wicker":
			for row in range(1, 7):
				for i in 8:
					if (i + row) % 2 == 0:
						Brush.line(canvas, spot.call(i / 8.0, row / 7.0), spot.call((i + 1) / 8.0, row / 7.0), Ink.BLUE, pen * 0.8, row * 8 + i)
		"metal":
			for i in range(1, 8):
				Brush.line(canvas, spot.call(i / 8.0, 0.02), spot.call(i / 8.0, 0.98), Color(Ink.BLUE, 0.6), pen * 0.55, i)
			for down in [0.3, 0.72]:
				Brush.arc(canvas, Vector2(center.x, top + tall * down), oval * Vector2(1.0 - down * 0.24, 1.0), 0.05, PI - 0.05, Ink.BLUE, pen * 0.7, 3)
	Brush.line(canvas, corners[0], corners[3], Ink.DARK, pen * 1.4, 20)
	Brush.line(canvas, corners[1], corners[2], Ink.DARK, pen * 1.4, 21)
	Brush.arc(canvas, Vector2(center.x, top + tall), oval * Vector2(0.76, 1.0), 0, PI, Ink.DARK, pen * 1.4, 24)
	var mouth := Brush.oval(Vector2(center.x, top), oval)
	canvas.draw_colored_polygon(mouth, Ink.PAPER)
	Brush.hatch(canvas, mouth, -0.5, 3.4, Ink.BLUE, 1.3, 8)
	Brush.arc(canvas, Vector2(center.x, top), oval, 0, TAU + 0.3, Ink.DARK, pen * 1.4, 9)
	if look == "gold":
		Brush.sparkle(canvas, Vector2(center.x + half * 0.9, top - oval.y * 0.4), width * 0.13)
