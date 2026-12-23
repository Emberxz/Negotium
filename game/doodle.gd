class_name Doodle
## Drawing helpers that make everything look hand-drawn in ballpoint pen on notebook paper.
## Lines wobble a little, but the wobble is seeded, so a drawing looks the same every frame.

const INK := Color("23408e")
const RED_PEN := Color("d2352b")
const NUMBER_WIDTH := 1.5  # A ball's number fits in this many radii across, so 3 digits stay inside.
const GOLD := Color("f2c64b")  # Glitter Paper's foil. No number ball is gold, so it always reads as special.
const GOLD_SHINE := Color("f7d86f")
const GOLD_EDGE := Color("9a6b00")
const PENCIL := Color("8c8c8c")
const PAPER := Color("fbfaf4")
const RULED_LINE := Color("c9dbf0")
const MARGIN_LINE := Color("eba3a3")
const STICKY_NOTE := Color("ffe873")
const SHADOW := Color(0, 0, 0, 0.12)
# One highlighter color per number: 1 is plain paper, 2 is yellow, 4 is pink, and so on.
const HIGHLIGHTERS := [Color("ffffff"), Color("fff27a"), Color("ffb3d1"), Color("b6f2a5"),
		Color("a9dcff"), Color("ffc98a"), Color("d6b8ff")]

const RAINBOW_TURN_SPEED := 1.5  # How fast a wild ball's stripes turn, in radians a second.

const OWN_FONT := preload("res://game/negotium_hand.ttf")  # Made by tools/make_font.py.

static var use_own_font := OS.get_system_font_path("Noteworthy") == ""  # Browsers can't see a phone's fonts.
static var _hand_font: SystemFont


## The handwriting everything is written in: the one that ships with macOS and iOS, or our own where there isn't one.
static func font() -> Font:
	return OWN_FONT if use_own_font else title_font()


## The system's handwriting font. Only the gold title on the door asks for it by name, so that never changes.
static func title_font() -> Font:
	if _hand_font == null:
		_hand_font = SystemFont.new()
		_hand_font.font_names = PackedStringArray(["Noteworthy", "Marker Felt", "Bradley Hand"])
		_hand_font.font_weight = 700
	return _hand_font


## This font size, or smaller if needed so the words fit this wide.
static func fitting_size(words: String, size: int, width: float, face := font()) -> int:
	var wide := face.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	return size if wide <= width else int(size * width / wide)


static func text(canvas: CanvasItem, words: String, center: Vector2, size: int, color: Color, face := font()) -> void:
	var width := face.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var baseline := (face.get_ascent(size) - face.get_descent(size)) / 2.0
	canvas.draw_string(face, center + Vector2(-width / 2.0, baseline), words,
			HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


static func line(canvas: CanvasItem, from: Vector2, to: Vector2, color: Color, width: float, seed: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var sideways := (to - from).orthogonal().normalized()
	var steps := maxi(2, int(from.distance_to(to) / 24.0))
	var points := PackedVector2Array()
	for i in steps + 1:
		var wobble := 0.0 if i == 0 or i == steps else rng.randf_range(-1.3, 1.3)
		points.append(from.lerp(to, float(i) / steps) + sideways * wobble)
	canvas.draw_polyline(points, color, width, true)


static func circle(canvas: CanvasItem, center: Vector2, radius: float, color: Color, width: float, seed: int) -> void:
	var start := float(seed % 628) / 100.0  # Each circle starts at its own angle, like a hand-drawn one.
	# Goes a little past a full turn, the way a pen overlaps where it started.
	arc(canvas, center, Vector2(radius, radius), start, start + TAU + 0.35, color, width, seed)


## Part of an oval from one angle to another. Angles start at the right and go clockwise.
static func arc(canvas: CanvasItem, center: Vector2, radii: Vector2, from: float, to: float,
		color: Color, width: float, seed: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var points := PackedVector2Array()
	for i in 29:
		var wobble := 1.0 + rng.randf_range(-1.2, 1.2) / radii.x
		points.append(center + Vector2.from_angle(lerpf(from, to, i / 28.0)) * radii * wobble)
	canvas.draw_polyline(points, color, width, true)


## A crumpled paper ball: highlighter fill for its number, a double pen outline, and a few crease marks.
static func paper_ball(canvas: CanvasItem, center: Vector2, radius: float, number: int, seed: int,
		spin := 0.0, wild := false, gold := false) -> void:
	var step := int(round(log(number) / log(2)))
	var big := number >= BigPaper.FROM and not wild and not gold  # Past the highlighter colors.
	var writing := BigPaper.ink(number) if big else INK
	canvas.draw_circle(center + Vector2(2, 3), radius, SHADOW)
	if wild:
		rainbow(canvas, center, radius, spin)
	elif gold:
		canvas.draw_circle(center, radius, GOLD)
		canvas.draw_circle(center - Vector2(radius, radius) * 0.15, radius * 0.75, GOLD_SHINE)
		# The shine streak stays top-left while the ball rolls, like light from one window.
		canvas.draw_line(center + Vector2(-0.55, -0.1) * radius, center + Vector2(-0.1, -0.55) * radius, Color(1, 1, 1, 0.8), 4.0)
	elif big:
		BigPaper.fill(canvas, center, radius, number)
	else:
		canvas.draw_circle(center, radius, HIGHLIGHTERS[step % HIGHLIGHTERS.size()])

	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	for i in 3:
		var angle := rng.randf() * TAU + spin
		var from := center + Vector2.from_angle(angle) * radius * 0.85
		var to := center + Vector2.from_angle(angle + rng.randf_range(0.3, 0.6)) * radius * 0.55
		canvas.draw_line(from, to, Color(writing, 0.35), 1.5, true)

	circle(canvas, center, radius, GOLD_EDGE if gold else INK, 2.5, seed)
	circle(canvas, center, radius - 1.5, Color(GOLD_EDGE if gold else INK, 0.5), 1.0, seed + 1)
	var label := "any" if wild else str(number)
	text(canvas, label, center, fitting_size(label, int(radius * (0.7 if wild else 0.95)), radius * NUMBER_WIDTH), writing)
	if big:
		BigPaper.trim(canvas, center, radius, number)


## A circle striped in every highlighter color, slowly turning, so a wild ball reads as "any number".
static func rainbow(canvas: CanvasItem, center: Vector2, radius: float, spin: float) -> void:
	var colors := HIGHLIGHTERS.slice(1)  # Every color but white.
	var turn := spin + Time.get_ticks_msec() / 1000.0 * RAINBOW_TURN_SPEED
	for i in colors.size():
		var from := turn + TAU * i / colors.size()
		var wedge := PackedVector2Array([center])
		for step in 9:
			wedge.append(center + Vector2.from_angle(from + TAU / colors.size() * step / 8.0) * radius)
		canvas.draw_colored_polygon(wedge, colors[i])


## Washes a ball out with paper color, so a blank 1 looks faded.
static func fade(canvas: CanvasItem, center: Vector2, radius: float) -> void:
	canvas.draw_circle(center, radius, Color(PAPER, 0.6))


## A small padlock, for a job title you haven't unlocked.
static func padlock(canvas: CanvasItem, center: Vector2) -> void:
	arc(canvas, center + Vector2(0, -6), Vector2(8, 10), PI, TAU, PENCIL, 2.5, 3)
	canvas.draw_rect(Rect2(center + Vector2(-11, -6), Vector2(22, 17)), PENCIL)


## A red pen check mark, for a job title you've beaten.
static func check_mark(canvas: CanvasItem, center: Vector2) -> void:
	canvas.draw_polyline(PackedVector2Array([center + Vector2(-10, 0), center + Vector2(-2, 9), center + Vector2(12, -11)]),
			RED_PEN, 3.5)


## A small mark on a ball that tells a special paper apart from plain paper.
static func paper_mark(canvas: CanvasItem, center: Vector2, radius: float, special: String) -> void:
	match special:
		"Receipt":  # A torn till slip stuck to it.
			var at := center + Vector2(radius, -radius) * 0.62
			var slip := PackedVector2Array([at + Vector2(-8, -11), at + Vector2(8, -11), at + Vector2(8, 10), at + Vector2(4, 7),
					at + Vector2(0, 11), at + Vector2(-4, 7), at + Vector2(-8, 10)])
			canvas.draw_colored_polygon(slip, Color.WHITE)
			slip.append(slip[0])
			canvas.draw_polyline(slip, INK, 1.5, true)
			for y in [-6.0, -1.0, 4.0]:
				canvas.draw_line(at + Vector2(-5, y), at + Vector2(5, y), Color(INK, 0.7), 1.5)


	match special:
		"Rubber Stamp":  # A round red stamp with an up arrow.
			var at := center + Vector2(radius, -radius) * 0.62
			canvas.draw_circle(at, 11, Color.WHITE)
			canvas.draw_arc(at, 11, 0, TAU, 20, RED_PEN, 2.5, true)
			canvas.draw_polyline(PackedVector2Array([at + Vector2(-5, 0), at + Vector2(0, -6), at + Vector2(5, 0)]), RED_PEN, 2.5)
			canvas.draw_line(at + Vector2(0, -5), at + Vector2(0, 6), RED_PEN, 2.5)
		"Bubble Wrap":  # Bubbles all the way round.
			for i in 10:
				var at := center + Vector2.from_angle(TAU * i / 10.0) * (radius + 2)
				canvas.draw_circle(at, 6, Color("e8f4ff"))
				canvas.draw_arc(at, 6, 0, TAU, 12, Color(INK, 0.8), 1.5, true)
				canvas.draw_circle(at + Vector2(-2, -2), 1.5, Color.WHITE)


## Square teeth around a ball's rim, for the Gear. They turn with the gear.
static func gear_teeth(canvas: CanvasItem, center: Vector2, radius: float, spin: float) -> void:
	for i in 10:
		var out := Vector2.from_angle(spin + TAU * i / 10.0)
		var side := out.orthogonal() * 4.0
		var base := center + out * radius
		var tip := center + out * (radius + 7)
		canvas.draw_colored_polygon(PackedVector2Array([base - side, base + side, tip + side, tip - side]), Color(INK, 0.8))


## A paper ball sprinkled with colored dots, for Confetti in your hand.
static func confetti_ball(canvas: CanvasItem, center: Vector2, radius: float, seed: int) -> void:
	junk_ball(canvas, center, radius, seed)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	for i in 14:
		var spot := center + Vector2.from_angle(rng.randf() * TAU) * radius * rng.randf_range(0.3, 0.85)
		canvas.draw_circle(spot, 4.0, HIGHLIGHTERS[1 + i % (HIGHLIGHTERS.size() - 1)].darkened(0.25))


## A sealed envelope with "1 1 1" on it, for Envelope of 1s in your hand.
static func envelope(canvas: CanvasItem, center: Vector2, width: float) -> void:
	var box := Rect2(center - Vector2(width, width * 0.65) / 2.0, Vector2(width, width * 0.65))
	canvas.draw_rect(box, Color.WHITE)
	canvas.draw_rect(box, INK, false, 2.0)
	canvas.draw_polyline(PackedVector2Array([box.position, box.get_center(), Vector2(box.end.x, box.position.y)]), INK, 2.0)
	text(canvas, "1 1 1", center + Vector2(0, width * 0.15), int(width * 0.22), INK)


## A crumpled paper ball with nothing written on it, for Paperwork Pileup.
static func junk_ball(canvas: CanvasItem, center: Vector2, radius: float, seed: int, spin := 0.0) -> void:
	canvas.draw_circle(center + Vector2(2, 3), radius, SHADOW)
	canvas.draw_circle(center, radius, Color.WHITE)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	for i in 6:  # More creases than a numbered ball, so it reads as scrap.
		var angle := rng.randf() * TAU + spin
		var from := center + Vector2.from_angle(angle) * radius * 0.9
		var to := center + Vector2.from_angle(angle + rng.randf_range(0.5, 1.2)) * radius * 0.3
		canvas.draw_line(from, to, Color(INK, 0.45), 1.5, true)
	circle(canvas, center, radius, INK, 2.5, seed)


## A blank paper ball with a "?" on it, for Paper Jam.
static func mystery_ball(canvas: CanvasItem, center: Vector2, radius: float, seed: int) -> void:
	canvas.draw_circle(center + Vector2(2, 3), radius, SHADOW)
	canvas.draw_circle(center, radius, Color.WHITE)
	circle(canvas, center, radius, INK, 2.5, seed)
	text(canvas, "?", center, int(radius * 1.1), RED_PEN)


## A cross manager's face in red pen, for a boss's memo: frowning, with angry eyebrows and a tie.
static func manager_face(canvas: CanvasItem, center: Vector2, size: float) -> void:
	var pen := maxf(1.5, size * 0.057)  # 4 px on the boss memo, thinner on the small face by the boss's name.
	circle(canvas, center, size, RED_PEN, pen, 7)
	var eye := size * 0.35
	for side in [-1, 1]:
		canvas.draw_circle(center + Vector2(side * eye, -size * 0.1), size * 0.07, RED_PEN)
		line(canvas, center + Vector2(side * eye * 1.6, -size * 0.38), center + Vector2(side * eye * 0.4, -size * 0.25),
				RED_PEN, pen, 8 + side)
	arc(canvas, center + Vector2(0, size * 0.55), Vector2(size * 0.35, size * 0.2), PI * 1.15, PI * 1.85, RED_PEN, pen, 9)
	var tie_top := center + Vector2(0, size)
	canvas.draw_colored_polygon(PackedVector2Array([tie_top, tie_top + Vector2(-size * 0.15, size * 0.5),
			tie_top + Vector2(0, size * 0.65), tie_top + Vector2(size * 0.15, size * 0.5)]), RED_PEN)


## A folded paper airplane pointing up, with its number on the wing.
static func paper_airplane(canvas: CanvasItem, center: Vector2, size: float, number: int) -> void:
	var nose := center + Vector2(0, -size)
	var left := center + Vector2(-size * 0.75, size * 0.8)
	var right := center + Vector2(size * 0.75, size * 0.8)
	var tail := center + Vector2(0, size * 0.45)
	canvas.draw_colored_polygon(PackedVector2Array([nose, right, tail, left]), Color.WHITE)
	canvas.draw_polyline(PackedVector2Array([nose, right, tail, left, nose]), INK, 2.5, true)
	canvas.draw_line(nose, tail, Color(INK, 0.6), 1.5, true)  # The center fold.
	text(canvas, str(number), center + Vector2(0, size * 0.25), int(size * 0.6), RED_PEN)


## A sticky note, slightly tilted. With no label it's an empty dashed slot waiting for an upgrade.
static func sticky_note(canvas: CanvasItem, center: Vector2, size: float, label: String, seed: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var corner := Vector2(-size, -size) / 2.0
	canvas.draw_set_transform(center, rng.randf_range(-0.07, 0.07))
	if label == "":
		var square := PackedVector2Array([corner, corner + Vector2(size, 0), -corner, corner + Vector2(0, size), corner])
		for i in 4:
			canvas.draw_dashed_line(square[i], square[i + 1], PENCIL, 1.5, 6.0)
		text(canvas, "+", Vector2.ZERO, 28, Color(PENCIL, 0.6))
	else:
		canvas.draw_rect(Rect2(corner + Vector2(3, 4), Vector2(size, size)), SHADOW)
		canvas.draw_rect(Rect2(corner, Vector2(size, size)), STICKY_NOTE)
		canvas.draw_rect(Rect2(corner, Vector2(size, size * 0.18)), Color(0, 0, 0, 0.04))  # The sticky strip.
		# Shrink the writing until the longest word fits on one line, so "Houseplant" isn't cut off,
		# and until all the lines fit, so a long note like "Org Chart 16s 1/3" stays on the paper.
		var font_size := 15
		for word in label.split(" "):
			while font_size > 9 and font().get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > size - 10:
				font_size -= 1
		var height := font().get_multiline_string_size(label, HORIZONTAL_ALIGNMENT_CENTER, size - 10, font_size, 4).y
		while font_size > 9 and height > size - 6:
			font_size -= 1
			height = font().get_multiline_string_size(label, HORIZONTAL_ALIGNMENT_CENTER, size - 10, font_size, 4).y
		var first_line := (size - height) / 2.0 + font().get_ascent(font_size)
		canvas.draw_multiline_string(font(), corner + Vector2(5, first_line), label,
				HORIZONTAL_ALIGNMENT_CENTER, size - 10, font_size, 4, INK)
	canvas.draw_set_transform(Vector2.ZERO)


## The notebook page everything is drawn on: blue ruled lines, a red margin, and three punched holes.
static func notebook_page(canvas: CanvasItem) -> void:
	var all := Page.BEYOND
	for y in range(-480, int(all.end.y), 40):
		canvas.draw_line(Vector2(all.position.x, y), Vector2(all.end.x, y), RULED_LINE, 2.0)
	canvas.draw_line(Vector2(56, all.position.y), Vector2(56, all.end.y), MARGIN_LINE, 3.0)
	for y in range(-320, int(all.end.y), 480):
		canvas.draw_circle(Vector2(26, y), 11, Color("e6e2d6"))


## A pencil arrow pointing left with words after it, like "hallway", filling this box.
static func back_link(canvas: CanvasItem, box: Rect2, words: String) -> void:
	var middle := Vector2(box.position.x + 14, box.get_center().y)
	canvas.draw_line(middle, middle + Vector2(28, 0), INK, 2.5, true)
	canvas.draw_line(middle, middle + Vector2(10, -9), INK, 2.5, true)
	canvas.draw_line(middle, middle + Vector2(10, 9), INK, 2.5, true)
	canvas.draw_string(font(), middle + Vector2(38, 9), words, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, INK)
