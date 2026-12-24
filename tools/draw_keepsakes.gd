extends RefCounted
## Things that turn up in the hallway once you've earned them, drawn around 0, 0 at the size they have there.

const Brush := preload("res://tools/brush.gd")


static func keepsake(canvas: CanvasItem, title: String) -> void:
	match title:
		"Office Cat": _cat(canvas)
		"Paper Crane": _crane(canvas)
		"Paper Planet": _planet(canvas)
		"Mouse Hole": _mouse_hole(canvas)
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


## A ginger cat sitting with its tail round its feet, 140 tall.
static func _cat(canvas: CanvasItem) -> void:
	var fur := Ink.ORANGE.lerp(Color.WHITE, 0.25)
	Brush.hatch(canvas, Brush.oval(Vector2(12, 66), Vector2(66, 8)), 0.1, 5.0, Color(Ink.BLUE, 0.7), 1.6, 3)
	var tail := _round([Vector2(34, 50), Vector2(58, 40), Vector2(66, 20), Vector2(56, 14), Vector2(74, 10), Vector2(80, 30), Vector2(66, 56), Vector2(30, 66)])
	Brush.shape(canvas, tail, fur, 5, 3.0)
	var body := _round([Vector2(-20, -8), Vector2(18, -10), Vector2(38, 22), Vector2(42, 54), Vector2(24, 66), Vector2(-30, 66), Vector2(-36, 50), Vector2(-28, 18)])
	Brush.shape(canvas, body, fur, 6, 3.2)
	Brush.shade(canvas, body, 16, 7, 0.8)
	Brush.shape(canvas, _round([Vector2(-22, 2), Vector2(2, 2), Vector2(0, 26), Vector2(-12, 34), Vector2(-24, 24)]), Color.WHITE, 8, 1.6)
	for x in [-20.0, 2.0]:  # Paws.
		Brush.shape(canvas, Brush.oval(Vector2(x, 62), Vector2(12, 7)), Color.WHITE, 9 + int(x), 2.4)
	var head := PackedVector2Array([Vector2(-42, -34), Vector2(-45, -70), Vector2(-24, -57), Vector2(0, -58), Vector2(20, -72), Vector2(20, -36),
			Vector2(12, -14), Vector2(-10, -4), Vector2(-33, -13)])
	Brush.shape(canvas, head, fur, 10, 3.2)
	for ear in [[Vector2(-39, -60), Vector2(-39, -48), Vector2(-29, -54)], [Vector2(15, -62), Vector2(5, -55), Vector2(15, -49)]]:
		Brush.color_in(canvas, PackedVector2Array(ear), Ink.PINK, 11, 5.0)
	for x in [-17.0, -11.0, -5.0]:  # Stripes.
		Brush.line(canvas, Vector2(x, -55), Vector2(x + 0.5, -46), Ink.DARK, 2.4, int(x))
	for y in [22.0, 33.0, 44.0]:
		Brush.line(canvas, Vector2(38 - (44 - y) * 0.15, y), Vector2(22, y + 3), Ink.DARK, 2.4, int(y))
	for x in [-26.0, 3.0]:  # Half shut, unimpressed.
		Brush.disc(canvas, Vector2(x, -34), Vector2(6, 6), Ink.GREEN, 12, 2.0, Ink.DARK)
		Brush.line(canvas, Vector2(x - 8, -37), Vector2(x + 8, -37), Ink.DARK, 3.0, 13)
		Brush.line(canvas, Vector2(x, -36), Vector2(x, -29), Ink.DARK, 2.6, 14)
	Brush.color_in(canvas, PackedVector2Array([Vector2(-15, -25), Vector2(-7, -25), Vector2(-11, -20)]), Ink.RED, 15, 4.0)
	Brush.path(canvas, PackedVector2Array([Vector2(-19, -15), Vector2(-14, -14), Vector2(-11, -20), Vector2(-8, -14), Vector2(-3, -15)]), Ink.DARK, 2.0, 16)
	for y in [-24.0, -18.0]:  # Whiskers.
		Brush.line(canvas, Vector2(-31, y), Vector2(-56, y + (y + 21) * 1.5), Ink.BLUE, 1.6, int(y))
		Brush.line(canvas, Vector2(9, y), Vector2(35, y + (y + 21) * 1.5), Ink.BLUE, 1.6, int(y) + 40)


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


## An arched hole in the baseboard with someone in it, 56 tall.
static func _mouse_hole(canvas: CanvasItem) -> void:
	var arch := PackedVector2Array([Vector2(-30, 26)])
	for i in 13:
		arch.append(Vector2(0, -2) + Vector2.from_angle(PI + PI * i / 12.0) * Vector2(30, 27))
	arch.append(Vector2(30, 26))
	canvas.draw_colored_polygon(arch, Color.WHITE)
	for angle in [0.7, -0.7]:
		Brush.hatch(canvas, arch, angle, 3.4, Ink.DARK, 1.8, 3)
	Brush.outline(canvas, arch, 3.2, 4, Ink.DARK)
	var grey := Ink.GRAPHITE.lerp(Color.WHITE, 0.55)
	for x in [-10.0, 12.0]:
		Brush.disc(canvas, Vector2(x, -1), Vector2(8, 8), Ink.PINK, 5, 2.2, Ink.DARK)
	Brush.shape(canvas, _round([Vector2(-11, 6), Vector2(1, -1), Vector2(13, 6), Vector2(16, 26), Vector2(-14, 26)]), grey, 6, 2.4, Ink.DARK)
	for x in [-4.0, 6.0]:
		Brush.dot(canvas, Vector2(x, 9), 2.2, Ink.DARK)
	Brush.dot(canvas, Vector2(1, 15), 2.6, Ink.RED)
	for side in [-1.0, 1.0]:
		Brush.line(canvas, Vector2(1 + side * 4, 16), Vector2(1 + side * 19, 14), Ink.DARK, 1.3, 7)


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
