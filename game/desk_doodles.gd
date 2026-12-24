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


# TEMP
const METAL := Color("e4e8ef")
const STEEL := Color("c9d3e3")
const MANILA := Color("fff3d1")
const CLAY := Color("f3bd96")
const LEAF := Color("9fdc8a")
const SOFT_RED := Color("f4a69d")
const WATER := Color("cfe9ff")
const COFFEE := Color("8a5a3a")
static func _shape(canvas: CanvasItem, points: PackedVector2Array, fill: Color, seed: int, width := 3.0) -> void:
	canvas.draw_colored_polygon(points, fill)
	for i in points.size():
		Doodle.line(canvas, points[i], points[(i + 1) % points.size()], Doodle.INK, width, seed * 7 + i)
static func _oval(canvas: CanvasItem, center: Vector2, radii: Vector2, fill: Color, seed: int, width := 3.0) -> void:
	var points := PackedVector2Array()
	for i in 24:
		points.append(center + Vector2.from_angle(TAU * i / 24.0) * radii)
	canvas.draw_colored_polygon(points, fill)
	Doodle.arc(canvas, center, radii, 0.0, TAU + 0.3, Doodle.INK, width, seed)
static func _rect(left: float, top: float, right: float, bottom: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(left, top), Vector2(right, top), Vector2(right, bottom), Vector2(left, bottom)])
static func _moved(points: PackedVector2Array, by: Vector2) -> PackedVector2Array:
	return Transform2D(0.0, by) * points
