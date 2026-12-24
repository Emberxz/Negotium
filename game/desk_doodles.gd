class_name DeskDoodles
## The desk items as objects on the shelf, and memos as real memos. They're drawn in tools/draw_desk.gd and
## tools/draw_props.gd, and baked by tools/bake_ink.gd.

const BOX := 100.0  # How big an item is drawn.


## Draws this desk item in a square this big. One without a picture yet is a sticky note with its name.
static func desk_item(canvas: CanvasItem, title: String, center: Vector2, size: float, seed: int, tilt := 0.0, tint := Color.WHITE) -> void:
	if Ink.has("item " + title):
		Ink.picture(canvas, "item " + title, center, size / BOX, tilt, tint)
	else:
		Doodle.sticky_note(canvas, center, size, title, seed)


## A paper memo with a red "MEMO" heading and a folded corner. No title draws an empty slot.
static func memo(canvas: CanvasItem, center: Vector2, size: float, title: String, _seed: int) -> void:
	if title == "":
		slot(canvas, center, size)
	else:
		Ink.picture(canvas, "memo", center, size / BOX, -0.04)


## A dashed pencil square where something could go.
static func slot(canvas: CanvasItem, center: Vector2, size: float) -> void:
	Ink.picture(canvas, "slot", center, size * 0.8 / 80.0)
