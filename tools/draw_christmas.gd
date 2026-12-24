extends RefCounted
## The Christmas doodles, for tools/bake_ink.gd. Each fills its own cell of one small picture, as laid out in Season.CELLS.

const Brush := preload("res://tools/brush.gd")
const PEN := Color("1c7a45")  # The green pen from the back of the drawer.
const LEAF := Color("74cf77")
const BULBS := [Color("ff8a7c"), Ink.YELLOW, LEAF, Ink.SKY]
const FAINT := Color(Ink.GRAPHITE, 0.36)  # As faint as the other doodles in the margin.


static func sheet(canvas: CanvasItem) -> void:
	var draws := {lights = _lights, shelf_lights = _shelf_lights, wreath = _wreath, plant = _plant, present = _present, hat = _hat,
		cane = _cane, tree = _tree, flake = _flake}
	for label in draws:
		var cell: Array = Season.CELLS[label]
		canvas.draw_set_transform(cell[0].position + cell[1])
		draws[label].call(canvas)
	canvas.draw_set_transform(Vector2.ZERO)


static func _bulb(canvas: CanvasItem, top: Vector2, size: float, lean: float, which: int) -> void:
	var down := Vector2.DOWN.rotated(lean)
	var side := down.orthogonal()
	var glass := PackedVector2Array()
	for i in 12:
		var turn := TAU * i / 12.0
		glass.append(top + down * size * (0.95 - cos(turn) * 0.75) + side * sin(turn) * size * (0.5 - 0.12 * -cos(turn)))
	Brush.color_in(canvas, glass, BULBS[which % BULBS.size()], which, size * 0.6)
	Brush.outline(canvas, glass, size * 0.17, which, Ink.DARK)
	Brush.line(canvas, top - down * size * 0.1, top + down * size * 0.3, Ink.DARK, size * 0.55, which)


## A length of lights 240 wide that joins up with itself.
static func _lights(canvas: CanvasItem) -> void:
	for swag in 2:
		var wire := PackedVector2Array()
		for i in 17:
			var t := i / 16.0
			wire.append(Vector2((swag + t) * 120.0, 2.0 + 15.0 * 4.0 * t * (1.0 - t)))
		Brush.stroke(canvas, wire, PEN, 2.6, swag + 1, "pen", 1.0)
		for i in 4:
			var t := (i + 0.5) / 4.0
			_bulb(canvas, Vector2((swag + t) * 120.0, 3.0 + 15.0 * 4.0 * t * (1.0 - t)), 12.0, (0.5 - t) * 0.5, swag * 4 + i)


## Small ones for the front of the shelf, 460 wide.
static func _shelf_lights(canvas: CanvasItem) -> void:
	var wire := PackedVector2Array()
	for i in 93:
		wire.append(Vector2(i * 5.0, 1.0 + 6.0 * absf(sin(i * 5.0 / 460.0 * PI * 8.0))))
	Brush.stroke(canvas, wire, PEN, 2.0, 3, "pen", 1.0)
	for i in 16:
		var x := 460.0 * (i + 0.5) / 16.0
		_bulb(canvas, Vector2(x, 5.0), 8.0, 0.16 if i % 2 else -0.16, i)


## 136 across, with a bow at the bottom.
static func _wreath(canvas: CanvasItem) -> void:
	var ring := PackedVector2Array()
	for i in 41:
		ring.append(Vector2.from_angle(TAU * i / 40.0) * 48.0)
	Brush.stroke(canvas, ring, Color(LEAF, 0.85), 26.0, 3, "highlighter")
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 150:  # Needles, all leaning the same way round.
		var angle := TAU * i / 150.0
		var from := Vector2.from_angle(angle) * rng.randf_range(37, 59)
		var way := Vector2.from_angle(angle + PI / 2 + (0.65 if i % 2 else -0.65))
		Brush.line(canvas, from, from + way * rng.randf_range(9, 14), PEN if i % 3 else Ink.DARK, 1.7, i)
	for i in 7:
		Brush.disc(canvas, Vector2.from_angle(-PI * 1.27 + i * TAU / 8.3) * 48.0, Vector2(5.5, 5.5), Color("ff6b5e"), i, 1.8, Ink.RED)
	_bow(canvas, Vector2(0, 46), 1.0)


static func _bow(canvas: CanvasItem, at: Vector2, size: float) -> void:
	for side in [-1.0, 1.0]:
		var tail := PackedVector2Array([at, at + Vector2(side * 20, 24) * size, at + Vector2(side * 10, 25) * size, at + Vector2(side * 1, 8) * size])
		Brush.shape(canvas, tail, Color("ff6b5e"), 3, 2.0 * size, Ink.RED)
		var loop := PackedVector2Array([at, at + Vector2(side * 15, -14) * size, at + Vector2(side * 28, -10) * size, at + Vector2(side * 27, 9) * size, at + Vector2(side * 14, 9) * size])
		Brush.shape(canvas, loop, Color("ff6b5e"), 4, 2.4 * size, Ink.RED)
	Brush.disc(canvas, at, Vector2(6, 6) * size, Color("ff6b5e"), 6, 2.4 * size, Ink.RED)


## What goes on the houseplant: a star on top, and paper clips and baubles on its leaves. 0, 0 is the tip of its top leaf.
static func _plant(canvas: CanvasItem) -> void:
	Brush.star(canvas, Vector2(0, -3), 20.0, Ink.YELLOW, Ink.DARK)
	for spot in [Vector2(-27, 58), Vector2(30, 60)]:
		Brush.clip(canvas, spot, 0.95, Ink.RED if spot.x < 0 else Ink.BLUE)
	for spot in [Vector2(-50, 52), Vector2(1, 46), Vector2(52, 50)]:
		Brush.line(canvas, spot - Vector2(0, 13), spot, Ink.DARK, 1.6, 2)
		Brush.disc(canvas, spot, Vector2(8, 8), Color("ff6b5e") if spot.x < 9 else Ink.YELLOW, 7 + int(spot.x), 2.2, Ink.DARK)


## Wrapped in lined paper and tied with ribbon, 96 wide. 0, 0 is the middle of its bottom edge.
static func _present(canvas: CanvasItem) -> void:
	Brush.hatch(canvas, PackedVector2Array([Vector2(-34, -1), Vector2(44, -1), Vector2(58, -14), Vector2(60, 4), Vector2(-30, 6)]), 0.1, 3.6, Color(Ink.BLUE, 0.7), 1.3, 3)
	var front := PackedVector2Array([Vector2(-46, -58), Vector2(26, -58), Vector2(26, 0), Vector2(-46, 0)])
	var side := PackedVector2Array([Vector2(26, -58), Vector2(46, -72), Vector2(46, -14), Vector2(26, 0)])
	var top := PackedVector2Array([Vector2(-46, -58), Vector2(-26, -72), Vector2(46, -72), Vector2(26, -58)])
	for part in [front, side, top]:
		Brush.color_in(canvas, part, LEAF, 4, 9.0)
	Brush.hatch(canvas, side, -0.9, 3.6, Color(PEN, 0.8), 1.3, 5)
	for i in 5:  # Little trees on the paper would be too much. Stars from the red pen will do.
		var spot: Vector2 = [Vector2(-34, -45), Vector2(-31, -12), Vector2(10, -46), Vector2(14, -14), Vector2(-28, -29)][i]
		for turn in 3:
			var out := Vector2.from_angle(PI * turn / 3.0) * 4.0
			Brush.line(canvas, spot - out, spot + out, Ink.DARK, 1.4, i)
	for part in [front, side, top]:
		Brush.outline(canvas, part, 2.8, 8, Ink.DARK)
	for ribbon in [[Vector2(-15, -58), Vector2(-3, -58), Vector2(-3, 0), Vector2(-15, 0)], [Vector2(-15, -58), Vector2(5, -72), Vector2(17, -72), Vector2(-3, -58)]]:
		Brush.shape(canvas, PackedVector2Array(ribbon), Color("ff6b5e"), 9, 2.0, Ink.RED)
	_bow(canvas, Vector2(0, -68), 0.8)


## A Santa hat 90 wide, tipping to the right. 0, 0 is the middle of its brim.
static func _hat(canvas: CanvasItem) -> void:
	var cone := PackedVector2Array([Vector2(-34, -4), Vector2(-28, -28), Vector2(-10, -50), Vector2(14, -58), Vector2(36, -50), Vector2(50, -34),
			Vector2(42, -30), Vector2(30, -36), Vector2(28, -20), Vector2(34, -4)])
	Brush.shape(canvas, cone, Color("ff6b5e"), 3, 2.8, Ink.DARK)
	Brush.shade(canvas, cone, 40, 5, 0.9, Ink.RED)
	Brush.arc(canvas, Vector2(4, -26), Vector2(28, 20), -1.9, -0.5, Ink.DARK, 1.8, 6)
	var brim := PackedVector2Array()
	for i in 28:
		var turn := TAU * i / 28.0
		brim.append(Vector2(cos(turn) * 42.0, sin(turn) * 10.0) * (1.0 + 0.07 * (i % 2)))
	Brush.shape(canvas, brim, Color.WHITE, 7, 2.4, Ink.DARK)
	var ball := PackedVector2Array()
	for i in 16:
		ball.append(Vector2(49, -29) + Vector2.from_angle(TAU * i / 16.0) * (9.0 + 1.6 * (i % 2)))
	Brush.shape(canvas, ball, Color.WHITE, 8, 2.2, Ink.DARK)


# The margin doodles, in pencil.

static func _cane(canvas: CanvasItem) -> void:
	for wide in [7.0, -7.0]:
		var side := PackedVector2Array([Vector2(12 + wide * 0.5, 34), Vector2(12 + wide * 0.5, -14)])
		for i in 9:
			side.append(Vector2(-1, -14) + Vector2.from_angle(-PI * i / 8.0) * (13.0 + wide * 0.5))
		Brush.stroke(canvas, side, FAINT, 2.0, 3, "pencil")
	for y in range(-12, 30, 9):
		Brush.line(canvas, Vector2(9, y + 5), Vector2(15, y - 1), FAINT, 3.6, y + 20, "pencil")
	for turn in [-0.6, -1.4, -2.2]:
		var out := Vector2.from_angle(turn)
		Brush.line(canvas, Vector2(-1, -14) + out * 10, Vector2(-1, -14) + out.rotated(-0.2) * 16, FAINT, 3.4, 4, "pencil")


static func _tree(canvas: CanvasItem) -> void:
	for tier in 3:
		var y := -26.0 + tier * 17.0
		var half := 13.0 + tier * 7.0
		Brush.path(canvas, PackedVector2Array([Vector2(-half * 0.35, y), Vector2(-half, y + 19), Vector2(half, y + 18), Vector2(half * 0.35, y)]), FAINT, 2.0, tier)
	Brush.path(canvas, PackedVector2Array([Vector2(-5, -26), Vector2(0, -34), Vector2(5, -26)]), FAINT, 2.0, 8)
	Brush.path(canvas, PackedVector2Array([Vector2(-5, 28), Vector2(-5, 37), Vector2(5, 37), Vector2(5, 28)]), FAINT, 2.0, 9)


static func _flake(canvas: CanvasItem) -> void:
	for i in 6:
		var out := Vector2.from_angle(TAU * i / 6.0 + 0.2)
		Brush.line(canvas, Vector2.ZERO, out * 23.0, FAINT, 2.0, i, "pencil")
		for side in [-0.8, 0.8]:
			Brush.line(canvas, out * 13.0, out * 13.0 + out.rotated(side) * 8.0, FAINT, 1.8, i + 9, "pencil")
