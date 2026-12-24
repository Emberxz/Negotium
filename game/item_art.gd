class_name ItemArt
## The picture of an item, shared by the drawer, the supply closet and the Hall of fame: desk items and memos as
## they look on the desk, special paper as the ball, a certificate for Training, and each office
## upgrade's own picture (tools/draw_upgrades.gd).


## Draws an item's picture about this big. Kind is "Desk item", "Memo", "Special paper", "Training", "Contract" or "Office upgrade".
static func draw(canvas: CanvasItem, kind: String, title: String, spot: Vector2, size: float, seed: int) -> void:
	match kind:
		"Desk item": DeskDoodles.desk_item(canvas, title, spot, size, seed)
		"Memo": DeskDoodles.memo(canvas, spot, size * 0.9, title, seed)
		"Special paper": _paper(canvas, title, spot, size * 0.4)
		"Keepsake": Ink.picture(canvas, "keepsake " + title, spot, size / 160.0)
		"Contract": Ink.picture(canvas, "contract " + title, spot, size / 100.0)
		"Training": Ink.picture(canvas, "certificate", spot, size / 100.0)
		_: Ink.picture(canvas, "upgrade " + title if Ink.has("upgrade " + title) else "envelope", spot, size / 100.0)


static func _paper(canvas: CanvasItem, title: String, spot: Vector2, radius: float) -> void:
	match title:
		"Paper Airplane": Doodle.paper_airplane(canvas, spot, radius, 2)
		"Wild Sticky Note": Doodle.paper_ball(canvas, spot, radius, 1, 5, 0.0, true)
		"Glitter Paper": Doodle.paper_ball(canvas, spot, radius, 2, 5, 0.0, false, true)
		"Rubber Stamp": Doodle.paper_ball(canvas, spot, radius, 2, 5, 0.0, false, false, 1.0)
		"Gear":
			Doodle.gear_teeth(canvas, spot, radius * 0.85, 0.0)
			Doodle.paper_ball(canvas, spot, radius * 0.85, 8, 5)
		"Confetti": Doodle.confetti_ball(canvas, spot, radius, 5)
		"Envelope of 1s": Doodle.envelope(canvas, spot, radius * 2.3)
		_:
			Doodle.under_mark(canvas, spot, radius, title)
			Doodle.paper_ball(canvas, spot, radius, 2, 5)
			Doodle.paper_mark(canvas, spot, radius, title)
