## The pieces a crumpled ball is put together from, in white or in ink, for tools/bake_ink.gd. The fill and the creases
## roll with the ball. The shadow hatching is a piece of its own, because the light doesn't roll.
extends RefCounted

const SHAPES := 3
const SIZES := {"s": 24.0, "m": 37.0, "l": 60.0}  # The radius each set of pieces is drawn for.


## The crumpled edge: straight, uneven sides with a few sharp notches.
static func crumple(radius: float, seed: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed * 77 + int(radius)
	var rim := PackedVector2Array()
	var corners := PackedVector2Array()
	var notched := PackedVector2Array()
	var count := 10 + int(radius / 14.0)
	var shares := []
	var total := 0.0
	for i in count:
		shares.append(rng.randf_range(0.5, 1.5))
		total += shares[-1]
	var turn := 0.0
	for i in count:
		var wide: float = shares[i] / total * TAU
		var corner := Vector2.from_angle(turn) * radius * rng.randf_range(0.96, 1.04)
		corners.append(corner)
		rim.append(corner)
		if wide > TAU / count * 1.12:  # A long edge buckles.
			var dent := Vector2.from_angle(turn + wide * rng.randf_range(0.4, 0.6)) * radius * rng.randf_range(0.85, 0.9)
			rim.append(Vector2.from_angle(turn + wide * 0.3) * radius * 0.99)
			rim.append(dent)
			notched.append(dent)
		turn += wide
	return {rim = rim, corners = corners, notched = notched}


## The part that takes the ball's color.
static func fill(canvas: CanvasItem, radius: float, seed: int) -> void:
	canvas.draw_colored_polygon(crumple(radius, seed).rim, Color.WHITE)


## Highlighter streaks over the fill, a little darker.
static func streaks(canvas: CanvasItem, radius: float, seed: int) -> void:
	Brush.hatch(canvas, crumple(radius * 0.84, seed).rim, -0.5, radius * 0.31, Color.WHITE, radius * 0.36, seed, "highlighter", 0.0)


## Dense scribble round the edge, for the big numbers that ran out of highlighters. It stops raggedly short of the middle,
## which stays plain highlighter for the number.
static func scribble(canvas: CanvasItem, radius: float, seed: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed * 13
	var parts := 18
	for coat in [[0.68, -0.6, 2.7, 2.3, 1.0], [0.8, 0.5, 4.0, 1.8, 0.85]]:  # How far in it goes, angle, gap, width, strength.
		for i in parts:
			var piece := PackedVector2Array()
			for turn in [i, i + 0.5, i + 1.05]:
				piece.append(Vector2.from_angle(TAU * turn / parts) * radius * 0.96)
			var inner: float = coat[0] + rng.randf_range(-0.03, 0.09)
			piece.append(Vector2.from_angle(TAU * (i + 1.05) / parts) * radius * inner)
			piece.append(Vector2.from_angle(TAU * i / parts) * radius * inner)
			Brush.hatch(canvas, piece, coat[1], coat[2], Color(1, 1, 1, coat[4]), coat[3], seed + i, "pen", 1.0)


## The outline, reworked until it's heavier than anything behind it, and the creases.
static func creases(canvas: CanvasItem, radius: float, seed: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed * 31 + 5
	var sheet := crumple(radius, seed)
	var corners: PackedVector2Array = sheet.corners
	var pen := 0.8 + radius * 0.014
	for i in range(0, corners.size(), 2):
		var from := corners[i]
		var to := corners[(i + 2 + rng.randi() % 2) % corners.size()]
		var middle := from.lerp(to, rng.randf_range(0.35, 0.65))
		var knee := middle.normalized() * maxf(middle.length() * 0.9, radius * 0.7)
		Brush.line(canvas, from, knee, Color(Ink.BLUE, 0.85), pen, seed + i)
		if rng.randf() < 0.7:
			Brush.line(canvas, knee, to, Color(Ink.BLUE, 0.6), pen * 0.85, seed + 10 + i)
		if rng.randf() < 0.5:  # One side of the crease is in shadow.
			Brush.hatch(canvas, PackedVector2Array([from, knee, to]), (to - from).angle() + 1.0, 3.2, Color(Ink.BLUE, 0.5), pen * 0.8, seed + 20 + i, "pen", 0.3)
	for i in sheet.notched.size():
		var dent: Vector2 = sheet.notched[i]
		Brush.line(canvas, dent, dent - dent.normalized().rotated(rng.randf_range(-0.7, 0.7)) * radius * 0.2, Color(Ink.BLUE, 0.85), pen * 1.15, seed + 50 + i)
	Brush.outline(canvas, sheet.rim, 2.1 + radius * 0.032, seed, Ink.DARK)
	Brush.outline(canvas, sheet.rim, 1.3 + radius * 0.012, seed + 7, Ink.DARK)


## Shadow down the right side, which stays put while the ball rolls.
static func shade(canvas: CanvasItem, radius: float) -> void:
	var round_part := Brush.oval(Vector2.ZERO, Vector2.ONE * radius * 0.93)
	for piece in Brush.shade_side(round_part, Vector2(-0.24, -0.21) * radius):
		Brush.hatch(canvas, piece, -0.85, 3.8, Color(Ink.BLUE, 0.8), 1.3, 3, "pen", 1.0)
	for piece in Brush.shade_side(round_part, Vector2(-0.12, -0.1) * radius):
		Brush.hatch(canvas, piece, 0.5, 3.8, Color(Ink.BLUE, 0.75), 1.2, 4, "pen", 1.0)


## One sixth of a wild ball.
static func wedge(canvas: CanvasItem) -> void:
	var points := PackedVector2Array([Vector2.ZERO])
	for i in 13:
		points.append(Vector2.from_angle(TAU / 6.0 * i / 12.0) * 60.0)
	canvas.draw_colored_polygon(points, Color.WHITE)


## Square teeth round a gear.
static func gear(canvas: CanvasItem) -> void:
	for i in 10:
		var out := Vector2.from_angle(TAU * i / 10.0)
		var side := out.orthogonal() * 8.0
		var tooth := PackedVector2Array([out * 58 - side, out * 76 - side * 0.8, out * 76 + side * 0.8, out * 58 + side])
		canvas.draw_colored_polygon(tooth, Ink.PAPER)
		Brush.hatch(canvas, tooth, 0.7, 3.4, Ink.BLUE, 1.6, i)
		Brush.path(canvas, tooth, Ink.DARK, 3.2, i)
