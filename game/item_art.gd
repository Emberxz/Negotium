class_name ItemArt
## The picture of an item, shared by the drawer, the supply closet and the Hall of fame: desk items and memos as
## they look on the desk, special paper as the ball, a certificate for Training, and a rolled-out plan for an
## office upgrade. Memos and desk items set the canvas transform and then reset it, so a caller that was
## drawing with its own transform has to set it again afterwards.


## Draws an item's picture about this big. Kind is "Desk item", "Memo", "Special paper", "Training" or "Office upgrade".
static func draw(canvas: CanvasItem, kind: String, title: String, spot: Vector2, size: float, seed: int) -> void:
	match kind:
		"Desk item": DeskDoodles.desk_item(canvas, title, spot, size, seed)
		"Memo": DeskDoodles.memo(canvas, spot, size * 0.9, title, seed)
		"Special paper": _paper(canvas, title, spot, size * 0.4)
		"Training": _certificate(canvas, spot, size, seed)
		_: _plan(canvas, spot, size, seed)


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


## A rolled-out plan with a star on it.
static func _plan(canvas: CanvasItem, spot: Vector2, size: float, seed: int) -> void:
	var plan := Rect2(spot - Vector2(0.55, 0.4) * size, Vector2(1.1, 0.8) * size)
	canvas.draw_rect(plan, Doodle.HIGHLIGHTERS[4])
	_box(canvas, plan, seed)
	var star := PackedVector2Array()
	for i in 11:
		star.append(spot + Vector2.from_angle(-PI / 2 + TAU * i / 10.0) * size * (0.28 if i % 2 == 0 else 0.12))
	canvas.draw_colored_polygon(star.slice(0, 10), Doodle.GOLD)
	canvas.draw_polyline(star, Doodle.INK, 2.0, true)


static func _box(canvas: CanvasItem, box: Rect2, seed: int) -> void:
	var corners := [box.position, Vector2(box.end.x, box.position.y), box.end, Vector2(box.position.x, box.end.y)]
	for i in 4:
		Doodle.line(canvas, corners[i], corners[(i + 1) % 4], Doodle.INK, 2.5, seed + i)
