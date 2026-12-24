class_name ChainBanner
## The chain counter: a big hand-drawn burst in the left margin, clear of the bin, the balls and the throw. It jumps and
## gets bigger, hotter and shakier as the chain climbs. The bar under it is the time left to merge again. When a long chain
## ends, the burst says what it was worth.

const SPOT := Vector2(83, 512)
const SMALLEST := 60.0  # The burst's size at x2.
const GROWTH := 2.4  # And how much each step adds.
const BIGGEST := 80.0
const HOT_FROM := 5
const WILD_FROM := 10
const POINTS := 14
const BAR := Vector2(140, 28)
const HURRY := 0.35  # The bar turns red with this much of the time left.


## times is the chain multiplier, left is how much of the chain's time remains, from 0 to 1, and since is how many seconds
## ago it last grew.
static func draw(canvas: CanvasItem, times: int, left: float, since: float) -> void:
	var size := burst_size(times)
	var clock := Time.get_ticks_msec() / 1000.0
	var shake := clampf((times - 2) / float(WILD_FROM), 0.0, 1.0)
	var tilt := -0.06 + sin(clock * 16.0) * 0.07 * shake
	var color := Ink.PINK if times >= WILD_FROM else (Ink.ORANGE if times >= HOT_FROM else Ink.YELLOW)
	_burst(canvas, size, color, tilt, 1.0 + 0.35 * maxf(0.0, 1.0 - since / 0.2))
	Ink.fat(canvas, "x%d" % times, Vector2(0, 2), 64 + mini(times, WILD_FROM) if times < 10 else 58, Color.WHITE)
	canvas.draw_set_transform(Vector2.ZERO)
	Ink.fat(canvas, "CHAIN", SPOT - Vector2(0, size + 16), 35, color)

	var bar := Rect2(SPOT + Vector2(-BAR.x / 2.0, size + 12), BAR)
	canvas.draw_rect(bar, Color.WHITE)
	var fill := Rect2(bar.position, Vector2(bar.size.x * left, bar.size.y))
	canvas.draw_rect(fill, Ink.RED if left < HURRY else Ink.GREEN)
	Ink.box(canvas, bar, Ink.DARK, 4.2, 7)


## What a long chain added up to, for a moment after it ends.
static func draw_total(canvas: CanvasItem, times: int, points: int, alpha: float) -> void:
	canvas.draw_set_transform(Vector2.ZERO)
	_burst(canvas, BIGGEST, Ink.GREEN, -0.06, 1.0, alpha)
	Ink.fat(canvas, "x%d" % times, Vector2(0, -26), 32, Color.WHITE, alpha)
	var words := "+" + RunReport.short(points)
	Ink.fat(canvas, words, Vector2(0, 16), Doodle.fitting_size(words, 44, 120), Color.WHITE, alpha)
	canvas.draw_set_transform(Vector2.ZERO)


static func burst_size(times: int) -> float:
	return minf(BIGGEST, SMALLEST + GROWTH * (times - 2))


## A spiky burst, filled with highlighter. Leaves the canvas turned and centered on it.
static func _burst(canvas: CanvasItem, size: float, color: Color, tilt: float, grow: float, alpha := 1.0) -> void:
	var edge := PackedVector2Array()
	for i in POINTS * 2:
		var reach := size * (1.0 if i % 2 == 0 else 0.8) * (0.97 if i % 4 == 0 else 1.0)
		edge.append(Vector2.from_angle(TAU * i / (POINTS * 2)) * reach)
	canvas.draw_set_transform(SPOT + Vector2(6, 8), tilt, Vector2.ONE * grow)
	canvas.draw_colored_polygon(edge, Color(Ink.BLUE, 0.45 * alpha))
	canvas.draw_set_transform(SPOT, tilt, Vector2.ONE * grow)
	canvas.draw_colored_polygon(edge, Color(color, alpha))
	for i in edge.size():
		Ink.line(canvas, edge[i], edge[(i + 1) % edge.size()], Color(Ink.DARK, alpha), 4.4, i)
