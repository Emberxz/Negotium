class_name Brush
## Slow, careful strokes that behave like the pens, pencil and highlighter on a desk. Only the tools that bake
## pictures use this. The game itself draws with Ink.

static var _textures := {}


## Streaks and grain, made once: alpha noise the strokes are drawn through.
static func texture(tool: String) -> Texture2D:
	if _textures.has(tool):
		return _textures[tool]
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var size := 256
	var image := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var noise := FastNoiseLite.new()
	noise.seed = 4
	var streaks := []
	for y in size:
		streaks.append(rng.randf())
	for y in size:
		for x in size:
			var a := 1.0
			match tool:
				"pencil":  # Graphite only catches the high spots of the paper.
					noise.frequency = 0.35
					a = clampf(0.55 + noise.get_noise_2d(x, y) * 1.5 + rng.randf_range(-0.3, 0.3), 0.0, 1.0)
				"pen":  # Ink skips a little.
					noise.frequency = 0.09
					a = clampf(0.93 + noise.get_noise_2d(x, y) * 0.35, 0.55, 1.0)
				"highlighter":  # Streaks run along the stroke, drier at the edges.
					noise.frequency = 0.02
					var dry: float = 0.25 if streaks[y / 14 * 14] > 0.72 else 0.0
					a = clampf(0.85 - dry + noise.get_noise_2d(x, y * 9) * 0.4, 0.2, 1.0)
			image.set_pixel(x, y, Color(1, 1, 1, a))
	_textures[tool] = ImageTexture.create_from_image(image)
	return _textures[tool]


## One stroke along these points. The ends thin out and the width breathes, like a hand pressing.
static func stroke(canvas: CanvasItem, points: PackedVector2Array, color: Color, width: float, seed: int, tool := "pen", taper := 0.4) -> void:
	if points.size() < 2:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var verts := PackedVector2Array()
	var colors := PackedColorArray()
	var uvs := PackedVector2Array()
	var index := PackedInt32Array()
	var length := 0.0
	for i in range(1, points.size()):
		length += points[i - 1].distance_to(points[i])
	var phase := rng.randf() * TAU
	var along := 0.0
	var feather := 0.9
	var clear := Color(color, 0.0)
	for i in points.size():
		if i > 0:
			along += points[i - 1].distance_to(points[i])
		var way := (points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]).normalized()
		var side := way.orthogonal()
		var from_end := minf(along, length - along)
		var press := lerpf(taper, 1.0, clampf(from_end / maxf(width * 4.0, 7.0), 0.0, 1.0))
		press *= 1.0 + 0.16 * sin(along * 0.045 + phase) + rng.randf_range(-0.05, 0.05)
		if tool == "highlighter":
			press = 1.0
		var half := maxf(width * press / 2.0 - feather / 2.0, 0.12)
		var at := points[i]
		verts.append_array([at + side * (half + feather), at + side * half, at - side * half, at - side * (half + feather)])
		colors.append_array([clear, color, color, clear])
		for across in [half + feather, half, -half, -half - feather]:
			if tool == "highlighter":
				uvs.append(Vector2(along / 256.0 + phase, 0.5 + across / width * 0.45 + phase))
			else:
				uvs.append((at + side * across) / (150.0 if tool == "pencil" else 256.0))
		if i > 0:
			var b := i * 4
			for k in 3:
				index.append_array([b - 4 + k, b - 3 + k, b + k, b - 3 + k, b + 1 + k, b + k])
	RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(), index, verts, colors, uvs,
			PackedInt32Array(), PackedFloat32Array(), texture(tool).get_rid())


## Points from here to there with a slight bow and shake.
static func hand_line(from: Vector2, to: Vector2, seed: int, shake := 0.5, bow := 0.012) -> PackedVector2Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var length := from.distance_to(to)
	var side := (to - from).orthogonal().normalized()
	var steps := maxi(3, int(length / 9.0))
	var bend := rng.randf_range(-bow, bow) * length
	var points := PackedVector2Array()
	var drift := 0.0
	for i in steps + 1:
		var t := float(i) / steps
		drift = drift * 0.7 + rng.randf_range(-shake, shake)
		points.append(from.lerp(to, t) + side * (bend * sin(PI * t) + drift * (1.0 if i > 0 and i < steps else 0.3)))
	return points


static func line(canvas: CanvasItem, from: Vector2, to: Vector2, color: Color, width: float, seed := 1, tool := "pen") -> void:
	stroke(canvas, hand_line(from, to, seed), color, width, seed, tool)


## Rows of strokes across a shape, stopping near its edges.
static func hatch(canvas: CanvasItem, shape: PackedVector2Array, angle: float, gap: float, color: Color, width: float,
		seed: int, tool := "pen", loose := 1.5) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var way := Vector2.from_angle(angle)
	var side := way.orthogonal()
	var low := INF
	var high := -INF
	var near := INF
	var far := -INF
	for point in shape:
		low = minf(low, point.dot(side))
		high = maxf(high, point.dot(side))
		near = minf(near, point.dot(way))
		far = maxf(far, point.dot(way))
	var at := low + gap * rng.randf_range(0.2, 0.7)
	var count := 0
	while at < high:
		var tilt := rng.randf_range(-0.25, 0.25) * gap
		var row := PackedVector2Array([side * (at - tilt) + way * (near - 5), side * (at + tilt) + way * (far + 5)])
		for piece in Geometry2D.intersect_polyline_with_polygon(row, shape):
			var from: Vector2 = piece[0] + way * rng.randf_range(-loose, loose * 1.4)
			var to: Vector2 = piece[-1] + way * rng.randf_range(-loose * 1.4, loose)
			if from.distance_to(to) > 2.0:
				stroke(canvas, hand_line(from, to, seed + count * 7, 0.25, 0.02), Color(color, color.a * rng.randf_range(0.75, 1.0)), width, seed + count, tool,
						1.0 if tool == "highlighter" else 0.3)
			count += 1
		at += gap * rng.randf_range(0.8, 1.2)


static func oval(center: Vector2, radii: Vector2, count := 32) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in count:
		points.append(center + Vector2.from_angle(TAU * i / count) * radii)
	return points


## The part of a shape its own shifted copy doesn't cover: where the shadow falls.
static func shade_side(shape: PackedVector2Array, shift: Vector2) -> Array:
	var moved := PackedVector2Array()
	for point in shape:
		moved.append(point + shift)
	return Geometry2D.clip_polygons(shape, moved).filter(func(piece): return not Geometry2D.is_polygon_clockwise(piece) and piece.size() > 2)


## Colors a shape in: highlighter that streaks and misses the edges a little.
static func color_in(canvas: CanvasItem, shape: PackedVector2Array, color: Color, seed: int, wide := 11.0, angle := -0.5) -> void:
	canvas.draw_colored_polygon(shape, Ink.PAPER)
	if color.s < 0.03:
		return
	var inner := PackedVector2Array()
	var middle := Vector2.ZERO
	for point in shape:
		middle += point / shape.size()
	for point in shape:
		inner.append(point.move_toward(middle, 1.6) + Vector2(1.2, -0.8))
	canvas.draw_colored_polygon(inner, Color(color, 0.62))
	var deep := color
	deep.s = minf(1.0, deep.s * 1.45)
	hatch(canvas, inner, angle, wide * 0.86, Color(deep, 0.62), wide, seed, "highlighter", 2.0)


## Shadow hatching on the side away from the light, crossed where it's deepest.
static func shade(canvas: CanvasItem, shape: PackedVector2Array, size: float, seed: int, strength := 1.0, color := Ink.BLUE) -> void:
	for piece in shade_side(shape, Vector2(-0.3, -0.26) * size):
		hatch(canvas, piece, -0.85, 4.0, Color(color, 0.75 * strength), 1.25, seed)
	for piece in shade_side(shape, Vector2(-0.14, -0.12) * size):
		hatch(canvas, piece, 0.5, 4.0, Color(color, 0.7 * strength), 1.2, seed + 1)


## The outline goes round twice, never quite on the same path.
static func outline(canvas: CanvasItem, shape: PackedVector2Array, width: float, seed: int, color := Ink.BLUE) -> void:
	for pass_number in 2:
		var rng := RandomNumberGenerator.new()
		rng.seed = seed + pass_number * 31
		var start := rng.randi() % shape.size()
		var points := PackedVector2Array()
		for i in shape.size() + 2:
			points.append(shape[(start + i) % shape.size()] + Vector2(rng.randf_range(-1, 1), rng.randf_range(-1, 1)) * (0.35 + pass_number * 0.8))
		stroke(canvas, points, Color(color, 0.95 if pass_number == 0 else 0.6), width * (1.0 if pass_number == 0 else 0.55), seed + pass_number)


## Part of an oval, from one angle to another.
static func arc(canvas: CanvasItem, center: Vector2, radii: Vector2, from: float, to: float, color: Color, width: float, seed: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var points := PackedVector2Array()
	var steps := maxi(int(absf(to - from) * 5.0) + 3, int(maxf(radii.x, radii.y) * absf(to - from) / 7.0))
	for i in steps + 1:
		points.append(center + Vector2.from_angle(lerpf(from, to, float(i) / steps)) * radii * (1.0 + rng.randf_range(-0.5, 0.5) / maxf(radii.x, 8.0)))
	stroke(canvas, points, color, width, seed)


## A line through these points.
static func path(canvas: CanvasItem, points: PackedVector2Array, color: Color, width: float, seed := 1) -> void:
	var bent := PackedVector2Array()
	for i in points.size() - 1:
		var piece := hand_line(points[i], points[i + 1], seed + i, 0.25, 0.008)
		bent.append_array(piece if i == 0 else piece.slice(1))
	stroke(canvas, bent, color, width, seed)


static func box(rect: Rect2) -> PackedVector2Array:
	return PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)])


static func moved(points: PackedVector2Array, by: Vector2) -> PackedVector2Array:
	return Transform2D(0.0, by) * points


## Fills a shape with color and shadow, then draws round it. Bright colors are highlighter; pale ones stay paper.
static func shape(canvas: CanvasItem, points: PackedVector2Array, fill: Color, seed: int, width := 3.0, edge := Ink.BLUE) -> void:
	tint(canvas, points, fill, seed, edge)
	for i in points.size():
		line(canvas, points[i], points[(i + 1) % points.size()], edge, width, seed * 7 + i)


static func disc(canvas: CanvasItem, center: Vector2, radii: Vector2, fill: Color, seed: int, width := 3.0, edge := Ink.BLUE) -> void:
	tint(canvas, oval(center, radii, 24), fill, seed, edge)
	arc(canvas, center, radii, 0.0, TAU + 0.3, edge, width, seed)


static func tint(canvas: CanvasItem, points: PackedVector2Array, fill: Color, seed: int, edge := Ink.BLUE) -> void:
	var bounds := Rect2(points[0], Vector2.ZERO)
	for point in points:
		bounds = bounds.expand(point)
	var size := maxf(bounds.size.x, bounds.size.y)
	color_in(canvas, points, fill if fill.s > 0.2 else Color.WHITE, seed, 12.0)
	if size > 16.0:
		shade(canvas, points, clampf(size, 24.0, 58.0), seed, 0.85, edge)


## A dot pressed in with the pen, or scratched out of the ink in white.
static func dot(canvas: CanvasItem, center: Vector2, radius: float, color := Ink.BLUE) -> void:
	canvas.draw_circle(center, radius, color, true, -1.0, true)


static func clip(canvas: CanvasItem, center: Vector2, size := 1.0, color := Ink.BLUE) -> void:
	var points := PackedVector2Array([center + Vector2(7, -8) * size])  # Down the outer wire, round, and back into the middle.
	for bend in [[Vector2(0, 10), 7.0, 0.0], [Vector2(-2, -12), 5.0, PI], [Vector2(0, 7), 3.0, 0.0]]:
		for i in 9:
			points.append(center + (bend[0] + Vector2.from_angle(bend[2] + PI * i / 8.0) * bend[1]) * size)
	points.append(center + Vector2(3, -8) * size)
	stroke(canvas, points, color, maxf(1.6, 2.4 * size), 3, "pen", 0.8)


## A four pointed glint: a star of short strokes round a bit of bare paper.
static func sparkle(canvas: CanvasItem, center: Vector2, size: float, color := Ink.BLUE) -> void:
	var points := PackedVector2Array()
	for i in 8:
		points.append(center + Vector2.from_angle(TAU * i / 8.0) * size * (1.0 if i % 2 == 0 else 0.3))
	canvas.draw_colored_polygon(points, Color.WHITE)
	points.append(points[0])
	path(canvas, points, color, maxf(1.4, size * 0.13), 3)


static func star(canvas: CanvasItem, center: Vector2, size: float, fill := Ink.YELLOW, color := Ink.BLUE) -> void:
	var points := PackedVector2Array()
	for i in 10:
		points.append(center + Vector2.from_angle(-PI / 2 + TAU * i / 10.0) * size * (1.0 if i % 2 == 0 else 0.46))
	color_in(canvas, points, fill, 3, maxf(4.0, size * 0.5))
	points.append(points[0])
	path(canvas, points, color, maxf(1.5, size * 0.12), 4)
