## Each office upgrade's picture, and the Training certificate, drawn in pen for tools/bake_ink.gd.
extends RefCounted


## Each office upgrade's picture, drawn in shares of its size around the middle.
static func upgrade(canvas: CanvasItem, title: String, size: float) -> void:
	var spot := Vector2.ZERO
	var at := func(x: float, y: float) -> Vector2: return spot + Vector2(x, y) * size
	var pen := maxf(2.0, size * 0.035)
	var line := func(x: float, y: float, x2: float, y2: float, color := Ink.BLUE, thick := 1.0) -> void:
		Brush.line(canvas, at.call(x, y), at.call(x2, y2), color, pen * thick, int(absf(x * 31 + y * 17 + x2) * 10))
	var shape := func(corners: Array, fill: Color, edge := Ink.BLUE) -> void:
		var points := PackedVector2Array()
		for corner in corners:
			points.append(spot + corner * size)
		Brush.shape(canvas, points, fill, corners.size() + int(absf(points[0].x)), pen, edge)
	var block := func(x: float, y: float, w: float, h: float, fill: Color) -> void:
		shape.call([Vector2(x, y), Vector2(x + w, y), Vector2(x + w, y + h), Vector2(x, y + h)], fill)
	var arrow := func(tip_x: float, y: float, way: float) -> void:  # A red arrow pointing left (-1) or right (1).
		line.call(tip_x - way * 0.22, y, tip_x, y, Ink.RED, 1.6)
		line.call(tip_x, y, tip_x - way * 0.1, y - 0.09, Ink.RED, 1.6)
		line.call(tip_x, y, tip_x - way * 0.1, y + 0.09, Ink.RED, 1.6)
	match title:
		"Bigger Desk":  # A wide desk, stretching.
			block.call(-0.52, -0.02, 1.04, 0.14, Color.WHITE)
			block.call(-0.44, 0.12, 0.28, 0.34, Color.WHITE)
			line.call(-0.34, 0.24, -0.26, 0.24)
			line.call(0.42, 0.12, 0.42, 0.46, Ink.BLUE, 1.4)
			arrow.call(-0.52, -0.26, -1.0)
			arrow.call(0.52, -0.26, 1.0)
			line.call(-0.34, -0.26, 0.34, -0.26, Ink.RED, 1.6)
		"Second Inbox":  # Two letter trays, one over the other.
			for y in [-0.14, 0.24]:
				block.call(-0.36, y - 0.14, 0.62, 0.16, Color.WHITE)
				line.call(-0.28, y - 0.07, 0.12, y - 0.07, Color(Ink.BLUE, 0.5), 0.7)
				shape.call([Vector2(-0.46, y - 0.02), Vector2(0.4, y - 0.02), Vector2(0.34, y + 0.18), Vector2(-0.4, y + 0.18)], Color.WHITE)
			Ink.words(canvas, "2", at.call(0.44, -0.3), int(size * 0.34), Ink.RED, 3)
		"Paper Supply Contract":  # A tall ream of paper with a red band.
			for i in 7:
				block.call(-0.38 + (i % 3) * 0.03, 0.36 - i * 0.11, 0.66, 0.11, Color.WHITE)
			block.call(-0.14, -0.3, 0.2, 0.77, Doodle.HIGHLIGHTERS[2])
			Ink.words(canvas, "+2", at.call(0.42, -0.28), int(size * 0.3), Ink.RED)
		"Bulk Discount":  # A price tag on a string.
			shape.call([Vector2(-0.46, 0.04), Vector2(-0.18, -0.3), Vector2(0.46, -0.3), Vector2(0.46, 0.38), Vector2(-0.18, 0.38)],
					Doodle.HIGHLIGHTERS[1])
			Brush.dot(canvas, at.call(-0.24, 0.04), size * 0.06, Color.WHITE)
			Brush.arc(canvas, at.call(-0.24, 0.04), Vector2.ONE * size * 0.06, 0, TAU, Ink.BLUE, pen * 0.7, 3)
			line.call(-0.24, 0.04, -0.5, -0.4)
			Ink.words(canvas, "%", at.call(0.14, 0.04), int(size * 0.46), Ink.RED)
		"Window Office":  # A window with a view.
			block.call(-0.44, -0.44, 0.88, 0.8, Ink.SKY)
			Brush.dot(canvas, at.call(0.2, -0.22), size * 0.11, Ink.YELLOW)
			shape.call([Vector2(-0.44, 0.36), Vector2(-0.44, 0.14), Vector2(-0.18, -0.04), Vector2(0.08, 0.2), Vector2(0.24, 0.1),
					Vector2(0.44, 0.24), Vector2(0.44, 0.36)], Doodle.HIGHLIGHTERS[3])
			line.call(0.0, -0.44, 0.0, 0.36)
			line.call(-0.44, -0.04, 0.44, -0.04)
			block.call(-0.52, 0.36, 1.04, 0.1, Color.WHITE)
		"Expense Account":  # The company card.
			shape.call([Vector2(-0.5, -0.2), Vector2(0.44, -0.34), Vector2(0.52, 0.22), Vector2(-0.42, 0.36)], Ink.SKY)
			shape.call([Vector2(-0.36, -0.08), Vector2(-0.18, -0.11), Vector2(-0.16, 0.03), Vector2(-0.34, 0.06)], Doodle.GOLD)
			line.call(-0.36, 0.18, 0.3, 0.08, Color.WHITE, 1.6)
			Ink.words(canvas, "$", at.call(0.24, -0.09), int(size * 0.34), Ink.BLUE)
		"Golden Parachute":
			var canopy := [Vector2(-0.5, -0.04)]
			for i in 9:
				canopy.append(Vector2(-0.5 * cos(PI * i / 8.0), -0.04 - 0.44 * sin(PI * i / 8.0)))
			for x in [0.34, 0.17, 0.0, -0.17, -0.34]:  # The scalloped hem.
				canopy.append(Vector2(x, -0.1 if int(absf(x) * 100) % 34 == 17 else -0.02))
			shape.call(canopy.slice(1), Doodle.GOLD, Doodle.GOLD_EDGE)
			for x in [-0.48, -0.17, 0.17, 0.48]:
				line.call(x, -0.04, x * 0.2, 0.3, Ink.BLUE, 0.6)
			block.call(-0.16, 0.28, 0.32, 0.2, Ink.ORANGE)  # A briefcase riding it down.
			line.call(-0.06, 0.28, 0.06, 0.28, Ink.BLUE, 2.0)
		"Personal Assistant":  # Someone with a headset, ready.
			Brush.dot(canvas, at.call(0.0, -0.08), size * 0.24, Color.WHITE)
			Brush.arc(canvas, at.call(0.0, -0.08), Vector2.ONE * size * 0.24, 0.2, TAU + 0.6, Ink.BLUE, pen, 4)
			Brush.arc(canvas, at.call(0.0, -0.1), Vector2.ONE * size * 0.31, PI, TAU, Ink.BLUE, pen * 1.4, 3)
			for x in [-0.34, 0.26]:
				block.call(x, -0.16, 0.09, 0.18, Ink.RED)
			Brush.path(canvas, PackedVector2Array([at.call(-0.3, 0.02), at.call(-0.22, 0.12), at.call(-0.08, 0.09)]), Ink.BLUE, pen)
			for x in [-0.08, 0.08]:
				Brush.dot(canvas, at.call(x, -0.12), size * 0.03, Ink.BLUE)
			Brush.arc(canvas, at.call(0.02, -0.02), Vector2.ONE * size * 0.09, PI * 0.2, PI * 0.8, Ink.BLUE, pen, 3)
			shape.call([Vector2(-0.34, 0.48), Vector2(-0.22, 0.22), Vector2(0.22, 0.22), Vector2(0.34, 0.48)], Doodle.HIGHLIGHTERS[4])
		"Bigger Bin":  # The mesh bin, growing.
			preload("res://tools/draw_bins.gd").icon(canvas, "mesh", at.call(0.0, 0.04), size * 0.56)
			arrow.call(-0.56, 0.04, -1.0)
			arrow.call(0.56, 0.04, 1.0)
		"Supply Closet":  # A cupboard with one door open on its shelves.
			block.call(-0.32, -0.46, 0.64, 0.92, Color.WHITE)
			block.call(-0.26, -0.4, 0.52, 0.8, Color.WHITE)
			for y in [-0.14, 0.14]:
				line.call(-0.26, y, 0.26, y, Color.WHITE, 1.4)
			block.call(-0.2, -0.3, 0.16, 0.16, Color.WHITE)
			block.call(0.02, -0.02, 0.14, 0.16, Doodle.HIGHLIGHTERS[1])
			block.call(-0.18, 0.2, 0.2, 0.18, Doodle.HIGHLIGHTERS[2])
			shape.call([Vector2(0.26, -0.4), Vector2(0.52, -0.5), Vector2(0.52, 0.5), Vector2(0.26, 0.4)], Color.WHITE)
			Brush.dot(canvas, at.call(0.32, 0.0), size * 0.035, Ink.BLUE)
		"Long Lunch":  # A sandwich, with one bite gone.
			shape.call([Vector2(-0.46, 0.22), Vector2(0.44, 0.22), Vector2(0.4, 0.38), Vector2(-0.42, 0.38)], Doodle.HIGHLIGHTERS[5])
			line.call(-0.46, 0.17, 0.46, 0.15, Ink.RED, 2.2)
			shape.call([Vector2(-0.5, 0.12), Vector2(-0.3, 0.02), Vector2(-0.1, 0.12), Vector2(0.1, 0.02), Vector2(0.3, 0.12), Vector2(0.48, 0.03),
					Vector2(0.44, 0.13), Vector2(-0.44, 0.16)], Doodle.HIGHLIGHTERS[3])
			shape.call([Vector2(-0.46, 0.02), Vector2(-0.44, -0.18), Vector2(-0.28, -0.32), Vector2(0.08, -0.34), Vector2(0.12, -0.22), Vector2(0.22, -0.2),
					Vector2(0.25, -0.1), Vector2(0.37, -0.08), Vector2(0.44, 0.02)], Doodle.HIGHLIGHTERS[5])
			for seed_spot in [Vector2(-0.3, -0.16), Vector2(-0.16, -0.24), Vector2(-0.06, -0.14), Vector2(-0.2, -0.08), Vector2(0.08, -0.06)]:
				line.call(seed_spot.x, seed_spot.y, seed_spot.x + 0.04, seed_spot.y - 0.02)
			Ink.words(canvas, "9", at.call(0.36, -0.32), int(size * 0.34), Ink.RED, 3)
		_:  # An upgrade without a picture yet: a plain sealed folder.
			block.call(-0.45, -0.32, 0.9, 0.64, Ink.SKY)


## A contract, 100 tall: a signed sheet with a drawing of what the job is like.
static func contract(canvas: CanvasItem, title: String) -> void:
	var sheet := PackedVector2Array([Vector2(-38, -49), Vector2(27, -49), Vector2(39, -37), Vector2(39, 49), Vector2(-38, 49)])
	Brush.shade(canvas, Brush.moved(sheet, Vector2(6, 6)), 34, 9)
	canvas.draw_colored_polygon(sheet, Color.WHITE)
	Brush.outline(canvas, sheet, 3.2, 4, Ink.DARK)
	Brush.path(canvas, PackedVector2Array([Vector2(27, -49), Vector2(27, -37), Vector2(39, -37)]), Ink.BLUE, 2.2, 5)
	for y in [21, 28]:
		Brush.line(canvas, Vector2(-29, y), Vector2(29 - y / 2.0, y), Color(Ink.BLUE, 0.6), 1.7, y)
	Brush.line(canvas, Vector2(-6, 42), Vector2(31, 42), Ink.BLUE, 1.6, 6)
	var scrawl := PackedVector2Array()  # The signature.
	for i in 22:
		scrawl.append(Vector2(-3 + i * 1.45, 38 + sin(i * 1.5) * (5.5 - i * 0.2)))
	Brush.stroke(canvas, scrawl, Ink.RED, 2.0, 7)
	match title:
		"Full Time":  # Nine to five, and a tie to do it in.
			Brush.shape(canvas, PackedVector2Array([Vector2(-8, -38), Vector2(8, -38), Vector2(5, -26), Vector2(-5, -26)]), Ink.RED.lerp(Color.WHITE, 0.3), 3, 2.4)
			Brush.shape(canvas, PackedVector2Array([Vector2(-5, -26), Vector2(5, -26), Vector2(11, 3), Vector2(0, 14), Vector2(-11, 3)]), Ink.RED.lerp(Color.WHITE, 0.3), 4, 2.4)
		"Part Time":  # Half the clock is yours.
			Brush.disc(canvas, Vector2(0, -13), Vector2(24, 24), Color.WHITE, 3, 2.8)
			var half := PackedVector2Array([Vector2(0, -13)])
			for i in 13:
				half.append(Vector2(0, -13) + Vector2.from_angle(-PI / 2 + PI * i / 12.0) * 21)
			Brush.color_in(canvas, half, Ink.GREEN, 4, 8.0)
			Brush.line(canvas, Vector2(0, -13), Vector2(0, -31), Ink.DARK, 3.0, 5)
			Brush.line(canvas, Vector2(0, -13), Vector2(0, 0), Ink.DARK, 3.0, 6)
		"Double Shift":  # Sun and moon.
			var moon := PackedVector2Array()
			for i in 17:
				moon.append(Vector2(-2, -13) + Vector2.from_angle(PI * 0.32 + PI * 1.36 * i / 16.0) * 24)
			for i in range(13, -1, -1):
				moon.append(Vector2(10, -14) + Vector2.from_angle(PI * 0.44 + PI * 1.12 * i / 13.0) * 19)
			Brush.shape(canvas, moon, Ink.YELLOW, 3, 2.8)
			Brush.disc(canvas, Vector2(21, -2), Vector2(7, 7), Ink.ORANGE, 4, 2.2)
			for i in 8:
				var ray := Vector2.from_angle(TAU * i / 8.0)
				Brush.line(canvas, Vector2(21, -2) + ray * 10, Vector2(21, -2) + ray * 14, Ink.RED, 2.0, i)
			Brush.star(canvas, Vector2(17, -33), 6)
		"Freelance":  # A laptop anywhere, and a drink with it.
			Brush.shape(canvas, PackedVector2Array([Vector2(-23, -30), Vector2(13, -30), Vector2(13, -4), Vector2(-23, -4)]), Ink.SKY, 3, 2.8)
			Brush.shape(canvas, PackedVector2Array([Vector2(-23, -3), Vector2(13, -3), Vector2(19, 9), Vector2(-29, 9)]), Color.WHITE, 4, 2.6)
			Brush.shape(canvas, PackedVector2Array([Vector2(19, -12), Vector2(33, -12), Vector2(30, 10), Vector2(22, 10)]), Ink.ORANGE, 5, 2.2)
			Brush.line(canvas, Vector2(26, -12), Vector2(31, -27), Ink.RED, 2.4, 6)
		"Hot Desk":  # On fire, more or less.
			var fire := PackedVector2Array([Vector2(-15, -3), Vector2(-19, -18), Vector2(-9, -13), Vector2(-7, -36), Vector2(3, -23), Vector2(9, -31), Vector2(16, -14), Vector2(13, -3)])
			Brush.shape(canvas, fire, Ink.ORANGE, 3, 2.6, Ink.RED)
			Brush.shape(canvas, PackedVector2Array([Vector2(-7, -3), Vector2(-7, -13), Vector2(1, -21), Vector2(7, -10), Vector2(6, -3)]), Ink.YELLOW, 4, 1.8, Ink.RED)
			Brush.shape(canvas, Brush.box(Rect2(-28, -3, 56, 7)), Color.WHITE, 5, 2.6)
			for x in [-22.0, 22.0]:
				Brush.line(canvas, Vector2(x, 4), Vector2(x, 15), Ink.BLUE, 3.0, int(x))
