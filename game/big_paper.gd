class_name BigPaper
## What makes a 128 and up look special, since the highlighter colors run out: silver foil, teal foil
## with a tied ribbon, blue with sparkles, red with stars, and from 2048 a crown. Drawn once per roll,
## like any ball, so only a few extra shapes.

const FROM := 128
const FILLS := {128: Color("c6d0de"), 256: Color("7ddccb"), 512: Color("2f55b8"), 1024: Color("c62f36"), 2048: Color("3a2470")}
const WHITE_NUMBER_FROM := 512  # These are dark, so their number is written in white.
const CROWN_FROM := 2048
const RIM := Color("ffd95c")  # The bright ring on the dark ones. Only a ring: a plain gold ball is Glitter Paper.


static func color(number: int) -> Color:
	var step := FROM
	for key in FILLS:
		if number >= key:
			step = key
	return FILLS[step]


## The color of the number and creases.
static func ink(number: int) -> Color:
	return Color.WHITE if number >= WHITE_NUMBER_FROM else Doodle.INK


## The ball's middle: its color, folded like foil.
static func fill(canvas: CanvasItem, center: Vector2, radius: float, number: int) -> void:
	var base := color(number)
	canvas.draw_circle(center, radius, base)
	for facet in [[3.5, 4.5, 0.32], [5.4, 6.1, 0.18], [1.0, 2.0, -0.16]]:  # From angle, to angle, lighter or darker.
		var shade: Color = base.lightened(facet[2]) if facet[2] > 0 else base.darkened(-facet[2])
		canvas.draw_colored_polygon(PackedVector2Array([center + Vector2(radius * 0.08, radius * 0.05),
				center + Vector2.from_angle(facet[0]) * radius * 0.96, center + Vector2.from_angle(facet[1]) * radius * 0.96]), shade)


## What goes round the outside, after the number: a second ring, then each size's own prize.
static func trim(canvas: CanvasItem, center: Vector2, radius: float, number: int) -> void:
	var dark := number >= WHITE_NUMBER_FROM
	if dark:
		canvas.draw_arc(center, radius - 5.0, 0, TAU, 40, RIM, 2.5, true)
	else:
		Doodle.circle(canvas, center, radius + 4.5, Doodle.INK, 2.0, number)
	var size := radius / 60.0  # So a tiny dot's decorations stay tiny.
	if number >= CROWN_FROM:
		for side in [-1.0, 1.0]:
			_star(canvas, center + Vector2(side * 0.93, -0.62) * radius, 10.0 * size)
			_star(canvas, center + Vector2(side * 0.95, 0.55) * radius, 7.0 * size)
		_crown(canvas, center + Vector2(0, -radius * 0.9), radius * 0.55)
	elif number >= 1024:
		for i in 7:
			_star(canvas, center + Vector2.from_angle(PI * (1.5 + (i - 3) * 0.26)) * (radius + 1), (10.0 if i == 3 else 8.0) * size)
	elif number >= 512:
		for spot in [Vector2(-0.58, -0.42), Vector2(0.62, -0.3), Vector2(0.4, 0.6)]:
			_sparkle(canvas, center + spot * radius, 9.0 * size)
		_sparkle(canvas, center + Vector2(0.8, -0.85) * radius, 13.0 * size, RIM)
	elif number >= 256:
		_bow(canvas, center + Vector2(0, -radius), radius * 0.45)
	else:
		_sparkle(canvas, center + Vector2(-0.68, -0.74) * radius, 14.0 * size)
		_sparkle(canvas, center + Vector2(0.85, 0.55) * radius, 9.0 * size)


static func _outlined(canvas: CanvasItem, points: PackedVector2Array, inside: Color, edge: Color, width: float) -> void:
	canvas.draw_colored_polygon(points, inside)
	points.append(points[0])
	canvas.draw_polyline(points, edge, width, true)


## A four pointed glint.
static func _sparkle(canvas: CanvasItem, center: Vector2, size: float, inside := Color.WHITE) -> void:
	var points := PackedVector2Array()
	for i in 8:
		points.append(center + Vector2.from_angle(TAU * i / 8.0) * size * (1.0 if i % 2 == 0 else 0.28))
	_outlined(canvas, points, inside, Color(Doodle.INK, 0.7), 1.0)


static func _star(canvas: CanvasItem, center: Vector2, size: float) -> void:
	var points := PackedVector2Array()
	for i in 10:
		points.append(center + Vector2.from_angle(-PI / 2 + TAU * i / 10.0) * size * (1.0 if i % 2 == 0 else 0.48))
	_outlined(canvas, points, RIM, Doodle.INK, 1.5)


## A red ribbon tied on top.
static func _bow(canvas: CanvasItem, knot: Vector2, size: float) -> void:
	for side in [-1.0, 1.0]:
		var tail := PackedVector2Array([knot, knot + Vector2(side * 0.75, 0.62) * size, knot + Vector2(side * 0.42, 0.55) * size,
				knot + Vector2(side * 0.3, 0.9) * size])
		_outlined(canvas, tail, Doodle.RED_PEN, Doodle.INK, 1.5)
		var loop := PackedVector2Array([knot, knot + Vector2(side * 0.55, -0.62) * size, knot + Vector2(side * 1.15, -0.45) * size,
				knot + Vector2(side * 1.1, 0.12) * size, knot + Vector2(side * 0.55, 0.22) * size])
		_outlined(canvas, loop, Doodle.RED_PEN, Doodle.INK, 1.5)
	canvas.draw_circle(knot, size * 0.24, Doodle.RED_PEN)
	canvas.draw_arc(knot, size * 0.24, 0, TAU, 12, Doodle.INK, 1.5, true)


static func _crown(canvas: CanvasItem, base: Vector2, size: float) -> void:
	var points := PackedVector2Array()
	for corner in [Vector2(-1, 0), Vector2(-1.1, -0.95), Vector2(-0.5, -0.45), Vector2(0, -1.2), Vector2(0.5, -0.45),
			Vector2(1.1, -0.95), Vector2(1, 0)]:
		points.append(base + corner * size)
	_outlined(canvas, points, RIM, Doodle.INK, 2.5)
	for jewel in [Vector2(-0.55, -0.2), Vector2(0, -0.22), Vector2(0.55, -0.2)]:
		canvas.draw_circle(base + jewel * size, size * 0.13, Doodle.RED_PEN)
