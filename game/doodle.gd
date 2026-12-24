class_name Doodle
## Drawing helpers that make everything look hand-drawn in ballpoint pen on notebook paper.
## Lines wobble a little, but the wobble is seeded, so a drawing looks the same every frame.

const INK := Color("23408e")
const RED_PEN := Color("d2352b")
const NUMBER_WIDTH := 1.45  # A ball's number fits in this many radii across, so 3 digits stay inside.
const STAMP_INK := Color("b00f1b")  # Deep enough to show on the orange, pink and red balls.
const STAMPED_NUMBER := 0.8  # A stamped ball's number is this much smaller,
const STAMPED_LIFT := Vector2(0, -0.3)  # and this many radii higher, to leave room for the stamp.
const GOLD := Color("f7c93c")  # Glitter Paper's foil. No number ball is gold, so it always reads as special.
const GOLD_SHINE := Color("f7d86f")
const GOLD_EDGE := Color("9a6b00")
const PENCIL := Color("8c8c8c")
const PAPER := Color("fbfaf4")
const RULED_LINE := Color("c9dbf0")
const MARGIN_LINE := Color("eba3a3")
const STICKY_NOTE := Color("ffe873")
# One highlighter color per number: 1 is plain paper, 2 is yellow, 4 is pink, and so on.
const HIGHLIGHTERS := [Color("ffffff"), Color("ffee58"), Color("ffa3ca"), Color("a2ee8e"),
		Color("97d5ff"), Color("ffbc6e"), Color("cfaaff")]

const BALL_SIZES := {s = 24.0, m = 37.0, l = 60.0}  # The radius each set of pieces is drawn for, as in tools/draw_balls.gd.
const BALL_SHAPES := 3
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


## Handwriting with its middle here.
static func text(canvas: CanvasItem, words: String, center: Vector2, size: int, color: Color, face := font()) -> void:
	var width := face.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var baseline := (face.get_ascent(size) - face.get_descent(size)) / 2.0
	canvas.draw_string(face, center + Vector2(-width / 2.0, baseline), words,
			HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


static func line(canvas: CanvasItem, from: Vector2, to: Vector2, color: Color, width: float, seed: int) -> void:
	Ink.line(canvas, from, to, color, width, seed)


static func circle(canvas: CanvasItem, center: Vector2, radius: float, color: Color, width: float, seed: int) -> void:
	var start := float(seed % 628) / 100.0  # Each circle starts at its own angle, like a hand-drawn one.
	# Goes a little past a full turn, the way a pen overlaps where it started.
	arc(canvas, center, Vector2(radius, radius), start, start + TAU + 0.35, color, width, seed)


## Part of an oval from one angle to another. Angles start at the right and go clockwise.
static func arc(canvas: CanvasItem, center: Vector2, radii: Vector2, from: float, to: float,
		color: Color, width: float, seed: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var steps := clampi(int(maxf(radii.x, radii.y) * absf(to - from) / 9.0), 6, 40)
	var points := PackedVector2Array()
	for i in steps + 1:
		var wobble := 1.0 + rng.randf_range(-0.5, 0.5) / maxf(radii.x, 12.0)
		points.append(center + Vector2.from_angle(lerpf(from, to, float(i) / steps)) * radii * wobble)
	Ink.stroke(canvas, points, color, width, seed)


## A crumpled paper ball, put together from the pieces in tools/draw_balls.gd. The color and creases roll with the ball.
## Stamped prints the Rubber Stamp's x3 on it, for a ball it approved and for the paper that carries it: 1 is
## flat on the paper, more is still coming down, and 0 is no stamp.
## The shadow and the number stay upright.
static func paper_ball(canvas: CanvasItem, center: Vector2, radius: float, number: int, seed: int,
		spin := 0.0, wild := false, gold := false, stamped := 0.0) -> void:
	var step := int(round(log(number) / log(2)))
	var big := number >= BigPaper.FROM and not wild and not gold  # Past the highlighter colors.
	var color: Color = GOLD if gold else HIGHLIGHTERS[step % HIGHLIGHTERS.size()]
	if wild:
		color = PAPER
	elif big:
		color = BigPaper.middle(number)
	_crumple(canvas, center, radius, seed, spin, color, BigPaper.color(number) if big else Color.TRANSPARENT, wild, stamped)
	var label := "any" if wild else str(number)
	var room := STAMPED_NUMBER if stamped > 0.0 else 1.0
	var size := fitting_size(label, int(radius * 1.16 * room), radius * NUMBER_WIDTH * room)
	Ink.words(canvas, label, center + (STAMPED_LIFT * radius if stamped > 0.0 else Vector2.ZERO), size, Ink.DARK, int(size * 0.16))
	if gold:
		for spot in [Vector2(-0.66, -0.6), Vector2(0.72, -0.5), Vector2(0.3, 0.8)]:
			Ink.picture(canvas, "sparkle", center + spot * radius, radius / 150.0)
	if big:
		BigPaper.trim(canvas, center, radius, number)


## The ball without its number. Scribble is the pen it's filled in with, if it isn't highlighter.
static func _crumple(canvas: CanvasItem, center: Vector2, radius: float, seed: int, spin: float, color: Color,
		scribble := Color.TRANSPARENT, wild := false, stamped := 0.0) -> void:
	var size := "s" if radius < 31.0 else ("m" if radius < 46.0 else "l")
	var scale: float = radius / BALL_SIZES[size]
	var piece := size + str(absi(seed) % BALL_SHAPES)
	var turn := spin + absi(seed) % 63 * 0.1
	# Bare paper just outside the outline, so the bin's mesh stops short of the ball.
	Ink.picture(canvas, "ball_fill_" + piece, center, scale * (1.0 + 3.0 / radius), turn, PAPER)
	if wild:
		rainbow(canvas, center, radius * 0.97, spin)
	else:
		Ink.picture(canvas, "ball_fill_" + piece, center, scale, turn, color)
	if scribble.a > 0.0:
		Ink.picture(canvas, "ball_scribble_" + size, center, scale, turn, scribble)
	elif color.s > 0.05:
		var deep := color
		deep.s = minf(1.0, deep.s * 1.5)
		Ink.picture(canvas, "ball_streaks_" + piece, center, scale, turn, Color(deep, 0.75))
	Ink.picture(canvas, "ball_shade_" + size, center, scale)
	if stamped > 0.0:  # Under the creases, so it bends with the paper.
		Ink.picture(canvas, "stamp_print", center, radius / 50.0 * stamped, 0.0, STAMP_INK)
	Ink.picture(canvas, "ball_creases_" + piece, center, scale, turn)


## A circle striped in every highlighter color, slowly turning, so a wild ball reads as "any number".
static func rainbow(canvas: CanvasItem, center: Vector2, radius: float, spin: float) -> void:
	var colors := HIGHLIGHTERS.slice(1)  # Every color but white.
	var turn := spin + Time.get_ticks_msec() / 1000.0 * RAINBOW_TURN_SPEED
	for i in colors.size():
		Ink.picture(canvas, "wedge", center, radius / 60.0, turn + TAU * i / colors.size(), colors[i])


## Washes a ball out with correction fluid, so a blank 1 looks faded.
static func fade(canvas: CanvasItem, center: Vector2, radius: float) -> void:
	Ink.picture(canvas, "ball_fill_m0", center, radius / BALL_SIZES.m, 0.0, Color(PAPER, 0.5))


## A small padlock, for a job title you haven't unlocked.
static func padlock(canvas: CanvasItem, center: Vector2, size := 0.5) -> void:
	Ink.picture(canvas, "padlock", center, size)


## A red pen check mark, for a job title you've beaten.
static func check_mark(canvas: CanvasItem, center: Vector2, size := 0.55) -> void:
	Ink.picture(canvas, "check", center, size)


## A small mark on a ball that tells a special paper apart from plain paper.
static func under_mark(canvas: CanvasItem, center: Vector2, radius: float, special: String) -> void:
	if special == "Carbon Paper":
		Ink.picture(canvas, "mark_carbon", center, radius / 50.0)


static func paper_mark(canvas: CanvasItem, center: Vector2, radius: float, special: String) -> void:
	match special:
		"Origami Frog": Ink.picture(canvas, "mark_frog", center, radius / 50.0)
		"Receipt": Ink.picture(canvas, "mark_receipt", center + Vector2(radius, -radius) * 0.66)  # A torn till slip.
		"Bubble Wrap":
			for i in 10:  # Bubbles all the way round.
				Ink.picture(canvas, "mark_bubble", center + Vector2.from_angle(TAU * i / 10.0) * (radius + 2), 0.85)


## Square teeth around a ball's rim, for the Gear. They turn with the gear. Drawn before the ball.
static func gear_teeth(canvas: CanvasItem, center: Vector2, radius: float, spin: float) -> void:
	Ink.picture(canvas, "gear", center, radius / 60.0, spin)


## A paper ball sprinkled with colored dots, for Confetti in your hand.
static func confetti_ball(canvas: CanvasItem, center: Vector2, radius: float, seed: int) -> void:
	junk_ball(canvas, center, radius, seed)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	for i in 14:
		var spot := center + Vector2.from_angle(rng.randf() * TAU) * radius * rng.randf_range(0.2, 0.78)
		var color: Color = HIGHLIGHTERS[1 + i % (HIGHLIGHTERS.size() - 1)]
		color.s = minf(1.0, color.s * 1.7)
		Ink.picture(canvas, "ball_fill_s0", spot, radius * 0.005, i, color)


## A sealed envelope with "1 1 1" on it, for Envelope of 1s in your hand.
static func envelope(canvas: CanvasItem, center: Vector2, width: float) -> void:
	Ink.picture(canvas, "envelope", center, width / 100.0)
	Ink.words(canvas, "1 1 1", center + Vector2(0, width * 0.17), int(width * 0.25), Ink.RED, 2)


## A crumpled paper ball with nothing written on it, for Paperwork Pileup.
static func junk_ball(canvas: CanvasItem, center: Vector2, radius: float, seed: int, spin := 0.0) -> void:
	_crumple(canvas, center, radius, seed, spin, Color("f1f0ea"))
	Ink.picture(canvas, "ball_creases_s1", center, radius * 0.66 / BALL_SIZES.s, spin + 1.0, Color(1, 1, 1, 0.55))


## A blank paper ball with a "?" on it, for Paper Jam.
static func mystery_ball(canvas: CanvasItem, center: Vector2, radius: float, seed: int) -> void:
	_crumple(canvas, center, radius, seed, 0.0, Color.WHITE)
	Ink.words(canvas, "?", center, int(radius * 1.2), RED_PEN, 3)


## A folded paper airplane pointing up, with its number on the wing.
static func paper_airplane(canvas: CanvasItem, center: Vector2, size: float, number: int) -> void:
	Ink.picture(canvas, "airplane", center, size / 56.0)
	Ink.words(canvas, str(number), center + Vector2(0, size * 0.25), int(size * 0.7), RED_PEN, 4)


## A sticky note, slightly tilted, with this written on it as big as fits. With no label it's an empty slot.
static func sticky_note(canvas: CanvasItem, center: Vector2, size: float, label: String, seed: int) -> void:
	if label == "":
		DeskDoodles.slot(canvas, center, size)
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	canvas.draw_set_transform(center, rng.randf_range(-0.05, 0.05))
	var sheet := Rect2(Vector2(-size, -size) / 2.0, Vector2(size, size))
	sticky(canvas, sheet)
	if label != " ":
		Ink.fit_words(canvas, label, sheet.grow(-6), 24, 12, INK, 1)
	canvas.draw_set_transform(Vector2.ZERO)


## A blank sticky note: a hatched shadow under it and a darker strip where the glue is.
static func sticky(canvas: CanvasItem, sheet: Rect2, color := STICKY_NOTE) -> void:
	Ink.shadow(canvas, sheet, clampf(sheet.size.y * 0.06, 7.0, 13.0))
	canvas.draw_rect(sheet, color)
	canvas.draw_rect(Rect2(sheet.position, Vector2(sheet.size.x, minf(24.0, sheet.size.y * 0.16))), Color(0.4, 0.3, 0, 0.07))


## The notebook page everything is drawn on: blue ruled lines, a red margin, and three punched holes.
static func notebook_page(canvas: CanvasItem) -> void:
	var all := Page.BEYOND
	for y in range(-480, int(all.end.y), 40):
		canvas.draw_line(Vector2(all.position.x, y), Vector2(all.end.x, y), RULED_LINE, 1.7)
	canvas.draw_line(Vector2(56, all.position.y), Vector2(56, all.end.y), MARGIN_LINE, 2.4)
	for y in range(-320, int(all.end.y), 480):
		Ink.picture(canvas, "hole", Vector2(26, y))


## A pen arrow pointing left with words after it, like "hallway", filling this box.
static func back_link(canvas: CanvasItem, box: Rect2, words: String) -> void:
	var middle := Vector2(box.position.x + 14, box.get_center().y)
	Ink.picture(canvas, "arrow_left", middle + Vector2(18, 0), 0.75)
	Ink.write(canvas, words, middle + Vector2(48, 10), 30, Ink.DARK, 2)


## A clipboard with a sheet of paper on it and a heading at the top.
static func clipboard(canvas: CanvasItem, board: Rect2, heading: String) -> void:
	Ink.sheet(canvas, board, Color("f1e3cb"), 3, Ink.DARK, 4.0, 14.0)
	for x in [board.position.x + 3, board.end.x - 21]:
		Ink.hatch(canvas, Rect2(x, board.position.y + 3, 18, board.size.y - 6), Color(Ink.BLUE, 0.45))
	Ink.sheet(canvas, board.grow(-22), Color.WHITE, 9, Ink.BLUE, 2.4, 0.0)
	Ink.picture(canvas, "board_clip", Vector2(board.get_center().x, board.position.y + 8))
	Ink.words(canvas, heading, Vector2(board.get_center().x, board.position.y + 72), Doodle.fitting_size(heading, 46, board.size.x - 70), Ink.DARK, 5)
