extends RefCounted
## Things that turn up in the hallway once you've earned them, drawn around 0, 0 at the size they have there.

const Brush := preload("res://tools/brush.gd")


static func keepsake(canvas: CanvasItem, title: String) -> void:
	match title:
		"Paper Crane": _crane(canvas)
		"Paper Planet": _planet(canvas)
		"Computer Mouse": _wired_mouse(canvas)
		"Team Photo": _team(canvas)
		"Chandelier": _chandelier(canvas)


## A closed curve through these points, for things without corners.
static func _round(points: Array) -> PackedVector2Array:
	var curve := PackedVector2Array()
	var count := points.size()
	for i in count:
		for step in 6:
			curve.append(points[i].cubic_interpolate(points[(i + 1) % count], points[i - 1], points[(i + 2) % count], step / 6.0))
	return curve


## A folded paper crane, 64 tall.
static func _crane(canvas: CanvasItem) -> void:
	var fold := [
		[[Vector2(6, 14), Vector2(34, -22), Vector2(20, 20)], Ink.SKY],
		[[Vector2(-10, 12), Vector2(-40, -14), Vector2(-46, -8), Vector2(-20, 22)], Color.WHITE],
		[[Vector2(-8, 10), Vector2(-4, -36), Vector2(16, 12)], Ink.SKY.lerp(Color.WHITE, 0.4)],
		[[Vector2(-20, 22), Vector2(-8, 8), Vector2(16, 10), Vector2(20, 20), Vector2(0, 32)], Color.WHITE],
	]
	for i in fold.size():
		var piece := PackedVector2Array(fold[i][0])
		Brush.shape(canvas, piece, fold[i][1], 20 + i, 2.6)
	Brush.shape(canvas, PackedVector2Array([Vector2(-40, -14), Vector2(-54, -4), Vector2(-45, -6)]), Ink.RED.lerp(Color.WHITE, 0.3), 25, 2.2)
	Brush.line(canvas, Vector2(-8, 8), Vector2(0, 32), Ink.BLUE, 1.6, 26)
	Brush.line(canvas, Vector2(16, 10), Vector2(0, 32), Ink.BLUE, 1.6, 27)


## A crumpled ball with a ring, on a thread from the ceiling, 118 tall with the thread.
static func _planet(canvas: CanvasItem) -> void:
	Brush.line(canvas, Vector2(0, -78), Vector2(0, -24), Ink.BLUE, 1.8, 3)
	var tilt := -0.32
	var ring := PackedVector2Array()
	for i in 33:
		ring.append((Vector2.from_angle(PI + PI * i / 32.0) * Vector2(48, 13)).rotated(tilt))
	Brush.path(canvas, ring, Ink.RED, 3.0, 4)
	var ball := PackedVector2Array()
	for i in 14:
		ball.append(Vector2.from_angle(TAU * i / 14.0) * (28.0 + (2.5 if i % 2 else -1.5)))
	Brush.shape(canvas, ball, Ink.YELLOW, 5, 3.0)
	Brush.shade(canvas, ball, 11, 6)
	Brush.line(canvas, Vector2(-14, -14), Vector2(-3, -6), Ink.BLUE, 1.6, 7)
	Brush.line(canvas, Vector2(-3, -6), Vector2(8, -16), Ink.BLUE, 1.6, 8)
	for i in ring.size():
		ring[i] = (Vector2.from_angle(PI * i / 32.0) * Vector2(48, 13)).rotated(tilt)
	Brush.path(canvas, ring, Ink.RED, 3.0, 9)
	for i in ring.size():
		ring[i] = (Vector2.from_angle(PI * i / 32.0) * Vector2(41, 8)).rotated(tilt)
	Brush.path(canvas, ring, Ink.RED, 1.8, 10)


## The computer mouse going right, 62 long and 32 tall, its buttons and wheel at the back where the cord comes out.
static func mouse(canvas: CanvasItem) -> void:
	Brush.hatch(canvas, Brush.oval(Vector2(0, 15), Vector2(33, 4)), 0.1, 3.4, Color(Ink.BLUE, 0.8), 1.4, 3)
	var body := _round([Vector2(-30, 12), Vector2(-28, 2), Vector2(-12, -9), Vector2(8, -16), Vector2(24, -10), Vector2(31, 4), Vector2(29, 13), Vector2(0, 15)])
	Brush.shape(canvas, body, Color("e4e8ef"), 4, 3.0, Ink.DARK)
	Brush.shade(canvas, body, 9, 5, 0.8)
	Brush.path(canvas, PackedVector2Array([Vector2(-1, -14), Vector2(-5, -4), Vector2(-4, 4)]), Ink.DARK, 2.0, 6)  # Where the buttons end.
	Brush.path(canvas, PackedVector2Array([Vector2(-29, 5), Vector2(-14, 3), Vector2(-4, 4), Vector2(14, 6), Vector2(30, 7)]), Ink.BLUE, 1.6, 7)
	Brush.disc(canvas, Vector2(-14, -10), Vector2(5, 4), Ink.RED, 8, 2.0, Ink.DARK)


## The same mouse with its cord curled up, for the envelope and the Hall of fame, about 110 tall.
static func _wired_mouse(canvas: CanvasItem) -> void:
	var cord := PackedVector2Array()
	var bends := [Vector2(-34, 34), Vector2(-58, 26), Vector2(-52, -2), Vector2(-16, -12), Vector2(26, -6), Vector2(46, -26), Vector2(24, -46), Vector2(-4, -40)]
	for i in bends.size() - 1:
		for step in 6:
			cord.append(bends[i].cubic_interpolate(bends[i + 1], bends[maxi(i - 1, 0)], bends[mini(i + 2, bends.size() - 1)], step / 6.0))
	Brush.path(canvas, cord, Ink.DARK, 3.6, 9)
	Brush.shape(canvas, PackedVector2Array([Vector2(-2, -46), Vector2(-3, -34), Vector2(-20, -32), Vector2(-19, -45)]), Color.WHITE, 10, 2.6, Ink.DARK)
	canvas.draw_set_transform(Vector2(6, 30), 0.0, Vector2.ONE * 1.4)
	mouse(canvas)
	canvas.draw_set_transform(Vector2.ZERO)


## The bosses, all smiling for once, 60 tall. It goes in the last frame on the wall.
static func _team(canvas: CanvasItem) -> void:
	var skies := [Ink.PINK, Ink.YELLOW, Ink.GREEN, Ink.SKY, Ink.ORANGE]
	var spots := [Vector2(-24, -12), Vector2(0, -15), Vector2(24, -12), Vector2(-13, 9), Vector2(13, 9)]
	for i in spots.size():
		var at: Vector2 = spots[i]
		Brush.shape(canvas, _round([at + Vector2(-11, 22), at + Vector2(-8, 10), at + Vector2(8, 10), at + Vector2(11, 22)]), skies[i], 30 + i, 1.8, Ink.DARK)
		Brush.disc(canvas, at, Vector2(10, 10), Color.WHITE, 40 + i, 2.2, Ink.RED)
		Brush.dot(canvas, at + Vector2(-3.5, -2), 1.3, Ink.RED)
		Brush.dot(canvas, at + Vector2(3.5, -2), 1.3, Ink.RED)
		Brush.arc(canvas, at + Vector2(0, 1), Vector2(5, 4), 0.2, PI - 0.2, Ink.RED, 1.6, 50 + i)


## A chain of paper clips, two gold arms and five lit pencils. It hangs where the ceiling lamp does, from 0, -110.
static func _chandelier(canvas: CanvasItem) -> void:
	Brush.line(canvas, Vector2(0, -110), Vector2(0, -96), Ink.BLUE, 2.4, 2)
	for i in 3:
		Brush.clip(canvas, Vector2(0, -84 + i * 22), 0.85, Ink.BLUE)
	var gold := Ink.YELLOW.darkened(0.12)
	for wide in [54.0, 28.0]:
		var arm := PackedVector2Array()
		for i in 17:
			arm.append(Vector2(0, -8) + Vector2.from_angle(PI * i / 16.0) * Vector2(wide, 34))
		Brush.stroke(canvas, arm, gold, 7.0, int(wide), "pen", 1.0)
		Brush.stroke(canvas, arm, Ink.DARK, 2.0, int(wide) + 1, "pen", 1.0)
	Brush.line(canvas, Vector2(0, -20), Vector2(0, 32), Ink.DARK, 3.0, 5)
	Brush.disc(canvas, Vector2(0, 34), Vector2(7, 7), Ink.RED.lerp(Color.WHITE, 0.3), 6, 2.4, Ink.DARK)
	for x in [-54.0, -28.0, 0.0, 28.0, 54.0]:
		var foot := Vector2(x, -10)
		Brush.shape(canvas, PackedVector2Array([foot + Vector2(-4, 4), foot + Vector2(-4, -16), foot + Vector2(0, -23), foot + Vector2(4, -16), foot + Vector2(4, 4)]), Ink.ORANGE, 10 + int(x), 1.8, Ink.DARK)
		Brush.shape(canvas, _round([foot + Vector2(0, -37), foot + Vector2(4, -29), foot + Vector2(0, -24), foot + Vector2(-4, -29)]), Ink.YELLOW, 20 + int(x), 1.6, Ink.RED)
