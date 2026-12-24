class_name ChainBanner
## The chain counter: an old, worn sticker in the left margin, clear of the bin, the balls and the throw. It jumps and gets
## bigger, hotter and shakier as the chain climbs. The bar at the bottom of it is the time left to merge again. When a long
## chain ends, the sticker says what it was worth.

const SPOT := Vector2(83, 512)
const SMALLEST := 68.0  # From the middle of the burst to its points at x2.
const GROWTH := 1.5  # And how much each step adds.
const BIGGEST := 80.0  # The size the sticker is drawn at in tools/draw_sticker.gd, and everything here is measured at.
const HOT_FROM := 5
const WILD_FROM := 10
const BAR := Rect2(-66, 85, 132, 28)
const HURRY := 0.35  # The bar turns red with this much of the time left.


## times is the chain multiplier, left is how much of the chain's time remains, from 0 to 1, and since is how many seconds
## ago it last grew.
static func draw(canvas: CanvasItem, times: int, left: float, since: float) -> void:
	var clock := Time.get_ticks_msec() / 1000.0
	var shake := clampf((times - 2) / float(WILD_FROM), 0.0, 1.0)
	var color := Ink.PINK if times >= WILD_FROM else (Ink.ORANGE if times >= HOT_FROM else Ink.YELLOW)
	var jump := 1.0 + 0.35 * maxf(0.0, 1.0 - since / 0.2)
	_place(canvas, burst_size(times) * jump, -0.06 + sin(clock * 16.0) * 0.05 * shake)
	_front(canvas, color)
	Ink.fat(canvas, "x%d" % times, Vector2(0, 2), 64 + mini(times, WILD_FROM) if times < 10 else 58, Color.WHITE)
	canvas.draw_rect(Rect2(BAR.position, Vector2(BAR.size.x * left, BAR.size.y)), Ink.RED if left < HURRY else Ink.GREEN)
	Ink.picture(canvas, "sticker_wear", Vector2.ZERO)
	canvas.draw_set_transform(Vector2.ZERO)


## What a long chain added up to, for a moment after it ends.
static func draw_total(canvas: CanvasItem, times: int, points: int, alpha: float) -> void:
	_place(canvas, BIGGEST, -0.06)
	_front(canvas, Ink.GREEN, alpha)
	Ink.fat(canvas, "x%d" % times, Vector2(0, -26), 32, Color.WHITE, alpha)
	var words := "+" + RunReport.short(points)
	Ink.fat(canvas, words, Vector2(0, 16), Doodle.fitting_size(words, 44, 92), Color.WHITE, alpha)
	Ink.picture(canvas, "sticker_wear", Vector2.ZERO, 1.0, 0.0, Color(1, 1, 1, alpha))
	canvas.draw_set_transform(Vector2.ZERO)


static func burst_size(times: int) -> float:
	return minf(BIGGEST, SMALLEST + GROWTH * (times - 2))


static func _place(canvas: CanvasItem, size: float, tilt: float) -> void:
	canvas.draw_set_transform(SPOT, tilt, Vector2.ONE * size / BIGGEST)


## The sticker's paper with its print in this color, and CHAIN across the top.
static func _front(canvas: CanvasItem, color: Color, alpha := 1.0) -> void:
	Ink.picture(canvas, "sticker_back", Vector2.ZERO, 1.0, 0.0, Color(1, 1, 1, alpha))
	Ink.picture(canvas, "sticker_print", Vector2.ZERO, 1.0, 0.0, Color(color, alpha))
	Ink.words(canvas, "CHAIN", Vector2(-13, -99), 35, Color(Ink.DARK, alpha), 6)
