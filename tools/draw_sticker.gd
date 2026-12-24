## The chain counter's sticker, which has been in this notebook a while: faded print, scuffs, creases and a peeling corner.
## Its burst is 80 across from the middle, with a strip for CHAIN above and the time bar below, all cut out as one piece.
## The game draws the back, the print in the chain's color, the words and the bar, and then the wear over everything.
extends RefCounted

const RADIUS := 80.0
const POINTS := 14
const STRIP := Rect2(-71, -122, 142, 44)
const BAR := Rect2(-66, 85, 132, 28)  # As in ChainBanner.
const BORDER := 6.0
const BACK := Color("f6f3e8")  # Sticker paper that has yellowed.
const FOLD := [Vector2(52, -130), Vector2(82, -101)]  # The top right corner has come unstuck along this line.


static func _burst() -> PackedVector2Array:
	var edge := PackedVector2Array()
	for i in POINTS * 2:
		edge.append(Vector2.from_angle(TAU * i / (POINTS * 2)) * (RADIUS - BORDER) * (1.0 if i % 2 == 0 else 0.82))
	return edge


## The whole sticker's outline, with nicks out of its edge and the peeled corner gone.
static func _cut_out() -> PackedVector2Array:
	var whole: PackedVector2Array = Geometry2D.offset_polygon(_burst(), BORDER, Geometry2D.JOIN_MITER)[0]
	for part in [STRIP, BAR.grow(1), Rect2(-44, -90, 88, 180)]:  # The last one joins the burst to the strips.
		whole = Geometry2D.merge_polygons(whole, Brush.box(part.grow(BORDER - 1)))[0]
	var corner := PackedVector2Array([FOLD[0], FOLD[0] + Vector2(60, -30), FOLD[1] + Vector2(30, -10), FOLD[1]])
	whole = Geometry2D.clip_polygons(whole, corner)[0]
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	var worn := PackedVector2Array()
	for i in whole.size():
		var from := whole[i]
		var to := whole[(i + 1) % whole.size()]
		worn.append(from + Vector2(rng.randf_range(-1.2, 1.2), rng.randf_range(-1.2, 1.2)))
		var steps := int(from.distance_to(to) / 12.0)
		for k in range(1, steps):
			var bite := rng.randf_range(1.5, 4.0) if rng.randf() < 0.22 else rng.randf_range(0.0, 0.8)
			worn.append(from.lerp(to, float(k) / steps) + (to - from).normalized().orthogonal() * -bite * signf((to - from).cross(-from)) * -1.0)
	return worn


static func sticker_back(canvas: CanvasItem) -> void:
	var shape := _cut_out()
	Brush.shade(canvas, Brush.moved(shape, Vector2(5, 6)), 40, 3)
	canvas.draw_colored_polygon(shape, BACK)
	Brush.outline(canvas, shape, 2.8, 5, Ink.DARK)


## What gets the chain's color, in white.
static func sticker_print(canvas: CanvasItem) -> void:
	var strip: PackedVector2Array = Geometry2D.clip_polygons(Brush.box(STRIP),
			PackedVector2Array([FOLD[0] - Vector2(8, 0), Vector2(120, -170), FOLD[1] + Vector2(0, 8)]))[0]
	for part in [strip, _burst()]:
		canvas.draw_colored_polygon(part, Color.WHITE)


static func sticker_wear(canvas: CanvasItem) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	Brush.outline(canvas, _burst(), 3.4, 6, Ink.DARK)
	Brush.outline(canvas, Brush.box(BAR), 3.6, 7, Ink.DARK)
	# Print rubbed off, mostly where thumbs catch the edges.
	for i in 46:
		var way := Vector2.from_angle(rng.randf() * TAU)
		var at := way * RADIUS * rng.randf_range(0.66, 0.95)
		if i % 4 == 0:
			at = Vector2(rng.randf_range(-70, 50), [-120, -80][i / 4 % 2])  # Along its edges, clear of CHAIN.
		var speck := PackedVector2Array()
		var size := rng.randf_range(1.2, 4.6)
		for k in 7:
			speck.append(at + Vector2.from_angle(TAU * k / 7.0) * Vector2(size * 1.5, size) * rng.randf_range(0.5, 1.1))
		canvas.draw_colored_polygon(speck, BACK)
	for i in 9:  # Scratches.
		var at := Vector2(rng.randf_range(-62, 40), rng.randf_range(-58, 58))
		Brush.line(canvas, at, at + Vector2(rng.randf_range(14, 34), rng.randf_range(-12, 6)), Color(BACK, 0.8), rng.randf_range(1.0, 1.9), 30 + i)
	# Creases: the print cracks white along them, with a pen line in the dip.
	for crease in [[Vector2(-78, 14), Vector2(-44, 32), Vector2(-20, 66)], [Vector2(30, -74), Vector2(50, -44), Vector2(76, -26)]]:
		for k in 2:
			Brush.line(canvas, crease[k], crease[k + 1], BACK, 3.6, 50 + k)
			Brush.line(canvas, crease[k] + Vector2(1.5, 1.5), crease[k + 1] + Vector2(1.5, 1.5), Color(Ink.BLUE, 0.7), 1.4, 60 + k)
	# The corner curls back over the front and shows its underside.
	var tip := Vector2(46, -98)
	var flap := PackedVector2Array([FOLD[0], FOLD[1], tip])
	Brush.shade(canvas, Brush.moved(flap, Vector2(-3, 5)), 20, 8)
	canvas.draw_colored_polygon(flap, Color("e6e2d3"))
	Brush.hatch(canvas, flap, -0.8, 4.2, Color(Ink.BLUE, 0.6), 1.2, 9, "pen", 1.0)
	Brush.outline(canvas, flap, 2.6, 10, Ink.DARK)
	# The bottom left corner is lifting too.
	Brush.line(canvas, Vector2(-71, 100), Vector2(-55, 118), Color(Ink.BLUE, 0.8), 1.8, 70)
	Brush.hatch(canvas, PackedVector2Array([Vector2(-71, 100), Vector2(-55, 118), Vector2(-71, 118)]), -0.8, 3.4, Color(Ink.BLUE, 0.6), 1.2, 71, "pen", 1.0)
