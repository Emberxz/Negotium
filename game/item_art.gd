class_name ItemArt
## The picture of an item, shared by the drawer, the supply closet and the Hall of fame: desk items and memos as
## they look on the desk, special paper as the ball, a certificate for Training, and each office
## upgrade's own picture. Memos and desk items set the canvas transform and then reset it, so a caller that was
## drawing with its own transform has to set it again afterwards.


## Draws an item's picture about this big. Kind is "Desk item", "Memo", "Special paper", "Training" or "Office upgrade".
static func draw(canvas: CanvasItem, kind: String, title: String, spot: Vector2, size: float, seed: int) -> void:
	match kind:
		"Desk item": DeskDoodles.desk_item(canvas, title, spot, size, seed)
		"Memo": DeskDoodles.memo(canvas, spot, size * 0.9, title, seed)
		"Special paper": _paper(canvas, title, spot, size * 0.4)
		"Training": _certificate(canvas, spot, size, seed)
		_: _upgrade(canvas, title, spot, size, seed)


static func _paper(canvas: CanvasItem, title: String, spot: Vector2, radius: float) -> void:
	match title:
		"Paper Airplane": Doodle.paper_airplane(canvas, spot, radius, 2)
		"Wild Sticky Note": Doodle.paper_ball(canvas, spot, radius, 1, 5, 0.0, true)
		"Glitter Paper": Doodle.paper_ball(canvas, spot, radius, 2, 5, 0.0, false, true)
		"Gear":
			Doodle.paper_ball(canvas, spot, radius * 0.85, 8, 5)
			Doodle.gear_teeth(canvas, spot, radius * 0.85, 0.0)
		"Confetti": Doodle.confetti_ball(canvas, spot, radius, 5)
		"Envelope of 1s": Doodle.envelope(canvas, spot, radius * 2.3)
		_:
			Doodle.paper_ball(canvas, spot, radius, 2, 5)
			Doodle.paper_mark(canvas, spot, radius, title)


## A certificate with a red seal.
static func _certificate(canvas: CanvasItem, spot: Vector2, size: float, seed: int) -> void:
	var sheet := Rect2(spot - Vector2(0.5, 0.36) * size, Vector2(1.0, 0.72) * size)
	canvas.draw_rect(sheet, Color.WHITE)
	_box(canvas, sheet, seed)
	for y in [-0.18, -0.04, 0.1]:
		canvas.draw_line(spot + Vector2(-0.36, y) * size, spot + Vector2(0.2, y) * size, Color(Doodle.INK, 0.5), 2.0)
	canvas.draw_circle(spot + Vector2(0.3, 0.2) * size, size * 0.12, Doodle.RED_PEN)


## Each office upgrade's picture, drawn in shares of the size around the spot.
static func _upgrade(canvas: CanvasItem, title: String, spot: Vector2, size: float, seed: int) -> void:
	var at := func(x: float, y: float) -> Vector2: return spot + Vector2(x, y) * size
	var rect := func(x: float, y: float, w: float, h: float) -> Rect2: return Rect2(spot + Vector2(x, y) * size, Vector2(w, h) * size)
	var pen := maxf(2.0, size * 0.035)
	var line := func(x: float, y: float, x2: float, y2: float, color := Doodle.INK, thick := 1.0) -> void:
		canvas.draw_line(at.call(x, y), at.call(x2, y2), color, pen * thick, true)
	var shape := func(corners: Array, fill: Color, edge := Doodle.INK) -> void:
		var points := PackedVector2Array()
		for corner in corners:
			points.append(spot + corner * size)
		canvas.draw_colored_polygon(points, fill)
		points.append(points[0])
		canvas.draw_polyline(points, edge, pen, true)
	var block := func(x: float, y: float, w: float, h: float, fill: Color) -> void:
		shape.call([Vector2(x, y), Vector2(x + w, y), Vector2(x + w, y + h), Vector2(x, y + h)], fill)
	var arrow := func(tip_x: float, y: float, way: float) -> void:  # A red arrow pointing left (-1) or right (1).
		line.call(tip_x - way * 0.22, y, tip_x, y, Doodle.RED_PEN, 1.6)
		line.call(tip_x, y, tip_x - way * 0.1, y - 0.09, Doodle.RED_PEN, 1.6)
		line.call(tip_x, y, tip_x - way * 0.1, y + 0.09, Doodle.RED_PEN, 1.6)
	match title:
		"Bigger Desk":  # A wide desk, stretching.
			block.call(-0.52, -0.02, 1.04, 0.14, Color("f4e8d2"))
			block.call(-0.44, 0.12, 0.28, 0.34, Color("e6d2ae"))
			line.call(-0.34, 0.24, -0.26, 0.24)
			line.call(0.42, 0.12, 0.42, 0.46, Doodle.INK, 1.4)
			arrow.call(-0.52, -0.26, -1.0)
			arrow.call(0.52, -0.26, 1.0)
			line.call(-0.34, -0.26, 0.34, -0.26, Doodle.RED_PEN, 1.6)
		"Second Inbox":  # Two letter trays, one over the other.
			for y in [-0.14, 0.24]:
				block.call(-0.36, y - 0.14, 0.62, 0.16, Color.WHITE)
				line.call(-0.28, y - 0.07, 0.12, y - 0.07, Color(Doodle.INK, 0.5), 0.7)
				shape.call([Vector2(-0.46, y - 0.02), Vector2(0.4, y - 0.02), Vector2(0.34, y + 0.18), Vector2(-0.4, y + 0.18)], Color("d5dbe6"))
			Doodle.text(canvas, "2", at.call(0.44, -0.3), int(size * 0.34), Doodle.RED_PEN)
		"Paper Supply Contract":  # A tall ream of paper with a red band.
			for i in 7:
				block.call(-0.38 + (i % 3) * 0.03, 0.36 - i * 0.11, 0.66, 0.11, Color.WHITE)
			block.call(-0.14, -0.3, 0.2, 0.77, Doodle.HIGHLIGHTERS[2])
			Doodle.text(canvas, "+2", at.call(0.42, -0.28), int(size * 0.3), Doodle.RED_PEN)
		"Bulk Discount":  # A price tag on a string.
			shape.call([Vector2(-0.46, 0.04), Vector2(-0.18, -0.3), Vector2(0.46, -0.3), Vector2(0.46, 0.38), Vector2(-0.18, 0.38)],
					Doodle.HIGHLIGHTERS[1])
			canvas.draw_circle(at.call(-0.24, 0.04), size * 0.06, Color.WHITE)
			canvas.draw_arc(at.call(-0.24, 0.04), size * 0.06, 0, TAU, 12, Doodle.INK, pen * 0.7, true)
			line.call(-0.24, 0.04, -0.5, -0.4)
			Doodle.text(canvas, "%", at.call(0.14, 0.04), int(size * 0.46), Doodle.RED_PEN)
		"Window Office":  # A window with a view.
			block.call(-0.44, -0.44, 0.88, 0.8, Color("cfe8fb"))
			canvas.draw_circle(at.call(0.2, -0.22), size * 0.11, Color("ffd23f"))
			shape.call([Vector2(-0.44, 0.36), Vector2(-0.44, 0.14), Vector2(-0.18, -0.04), Vector2(0.08, 0.2), Vector2(0.24, 0.1),
					Vector2(0.44, 0.24), Vector2(0.44, 0.36)], Doodle.HIGHLIGHTERS[3])
			line.call(0.0, -0.44, 0.0, 0.36)
			line.call(-0.44, -0.04, 0.44, -0.04)
			block.call(-0.52, 0.36, 1.04, 0.1, Color("e6d2ae"))
		"Expense Account":  # The company card.
			shape.call([Vector2(-0.5, -0.2), Vector2(0.44, -0.34), Vector2(0.52, 0.22), Vector2(-0.42, 0.36)], Color("8fb4ef"))
			shape.call([Vector2(-0.36, -0.08), Vector2(-0.18, -0.11), Vector2(-0.16, 0.03), Vector2(-0.34, 0.06)], Doodle.GOLD)
			line.call(-0.36, 0.18, 0.3, 0.08, Color.WHITE, 1.6)
			Doodle.text(canvas, "$", at.call(0.24, -0.09), int(size * 0.34), Doodle.INK)
		"Golden Parachute":
			var canopy := [Vector2(-0.5, -0.04)]
			for i in 9:
				canopy.append(Vector2(-0.5 * cos(PI * i / 8.0), -0.04 - 0.44 * sin(PI * i / 8.0)))
			for x in [0.34, 0.17, 0.0, -0.17, -0.34]:  # The scalloped hem.
				canopy.append(Vector2(x, -0.1 if int(absf(x) * 100) % 34 == 17 else -0.02))
			shape.call(canopy.slice(1), Doodle.GOLD, Doodle.GOLD_EDGE)
			for x in [-0.48, -0.17, 0.17, 0.48]:
				line.call(x, -0.04, x * 0.2, 0.3, Doodle.INK, 0.6)
			block.call(-0.16, 0.28, 0.32, 0.2, Color("b98a55"))  # A briefcase riding it down.
			line.call(-0.06, 0.28, 0.06, 0.28, Doodle.INK, 2.0)
		"Personal Assistant":  # Someone with a headset, ready.
			canvas.draw_circle(at.call(0.0, -0.08), size * 0.24, Color.WHITE)
			Doodle.circle(canvas, at.call(0.0, -0.08), size * 0.24, Doodle.INK, pen, seed)
			canvas.draw_arc(at.call(0.0, -0.1), size * 0.31, PI, TAU, 20, Doodle.INK, pen * 1.4, true)
			for x in [-0.34, 0.26]:
				block.call(x, -0.16, 0.09, 0.18, Doodle.RED_PEN)
			canvas.draw_polyline(PackedVector2Array([at.call(-0.3, 0.02), at.call(-0.22, 0.12), at.call(-0.08, 0.09)]), Doodle.INK, pen, true)
			for x in [-0.08, 0.08]:
				canvas.draw_circle(at.call(x, -0.12), size * 0.03, Doodle.INK)
			canvas.draw_arc(at.call(0.02, -0.02), size * 0.09, PI * 0.2, PI * 0.8, 8, Doodle.INK, pen, true)
			shape.call([Vector2(-0.34, 0.48), Vector2(-0.22, 0.22), Vector2(0.22, 0.22), Vector2(0.34, 0.48)], Doodle.HIGHLIGHTERS[4])
		"Bigger Bin":  # The mesh bin, growing.
			Bins.icon(canvas, "mesh", at.call(0.0, 0.04), size * 0.56)
			arrow.call(-0.56, 0.04, -1.0)
			arrow.call(0.56, 0.04, 1.0)
		"Supply Closet":  # A cupboard with one door open on its shelves.
			block.call(-0.32, -0.46, 0.64, 0.92, Color("e6d2ae"))
			block.call(-0.26, -0.4, 0.52, 0.8, Color("8a6a4a"))
			for y in [-0.14, 0.14]:
				line.call(-0.26, y, 0.26, y, Color("f4e8d2"), 1.4)
			block.call(-0.2, -0.3, 0.16, 0.16, Color.WHITE)
			block.call(0.02, -0.02, 0.14, 0.16, Doodle.HIGHLIGHTERS[1])
			block.call(-0.18, 0.2, 0.2, 0.18, Doodle.HIGHLIGHTERS[2])
			shape.call([Vector2(0.26, -0.4), Vector2(0.52, -0.5), Vector2(0.52, 0.5), Vector2(0.26, 0.4)], Color("f4e8d2"))
			canvas.draw_circle(at.call(0.32, 0.0), size * 0.035, Doodle.INK)
		_:  # An upgrade without a picture yet: a plain sealed folder.
			var folder: Rect2 = rect.call(-0.45, -0.32, 0.9, 0.64)
			canvas.draw_rect(folder, Doodle.HIGHLIGHTERS[4])
			_box(canvas, folder, seed)


static func _box(canvas: CanvasItem, box: Rect2, seed: int) -> void:
	var corners := [box.position, Vector2(box.end.x, box.position.y), box.end, Vector2(box.position.x, box.end.y)]
	for i in 4:
		Doodle.line(canvas, corners[i], corners[(i + 1) % 4], Doodle.INK, 2.5, seed + i)
