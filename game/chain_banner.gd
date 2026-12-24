class_name ChainBanner
## The CHAIN banner on a strip of paper laid over the bin's mouth, so it covers no writing and no resting balls. It gets
## more excited as the chain climbs: bigger at every step, underlined from 3, scribbled rays from 5, a tilt and a shake
## from 8, and pink highlighter with more rays from 10. The highlighter runs out with the chain's time.

const UNDERLINE_FROM := 3
const RAYS_FROM := 5
const SHAKE_FROM := 8
const WILD_FROM := 10
const SPOT := Vector2(360, 419)
const STRIP := Vector2(260, 62)


## times is the chain multiplier; left is how much of the chain's time remains, from 0 to 1.
static func draw(canvas: CanvasItem, times: int, left: float) -> void:
	var size := 36 + mini(times, WILD_FROM)
	var words := "CHAIN x%d%s" % [times, "!" if times >= WILD_FROM else ""]
	var half := Ink.width(words, size) / 2.0
	var spot := SPOT
	var tilt := -0.015
	var ticks := Time.get_ticks_msec() / 1000.0
	if times >= SHAKE_FROM:
		tilt = sin(ticks * 14.0) * 0.03 - 0.02
		spot += Vector2(sin(ticks * 47.0), cos(ticks * 53.0)) * (3.0 if times >= WILD_FROM else 1.8)
	canvas.draw_set_transform(spot, tilt)
	var strip := Rect2(-STRIP / 2.0, STRIP)
	Ink.sheet(canvas, strip, Color.WHITE, 7, Ink.DARK, 3.0, 8.0)
	var stripe := (STRIP.x - 14) * left
	if stripe > 4.0:
		Ink.swipe(canvas, Vector2(-stripe / 2.0, 3), Vector2(stripe / 2.0, 3), Ink.PINK if times >= WILD_FROM else Ink.YELLOW, 42.0, 1)
	Ink.words(canvas, words, Vector2(0, -2), size, Ink.RED, 4)
	if times >= UNDERLINE_FROM:
		Ink.line(canvas, Vector2(-half, 22), Vector2(half + 6, 19), Ink.RED, 3.4, 3)
	if times >= RAYS_FROM:
		var rays := 5 if times >= WILD_FROM else 3
		var flicker := int(ticks * 8.0) % 2  # The scribbles jitter, like a flip book.
		for side in [-1.0, 1.0]:
			for i in rays:
				var angle := (i - (rays - 1) / 2.0) * (0.3 if rays > 3 else 0.42)
				var way := Vector2(side * cos(angle), sin(angle))
				var from := Vector2(side * (STRIP.x / 2.0 + 12), sin(angle) * 14.0) + way * (2.0 + flicker * 3.0)
				Ink.line(canvas, from, from + way * (18.0 + (i % 2) * 8.0 + mini(times, WILD_FROM)), Ink.RED, 4.0, 10 + i)
	canvas.draw_set_transform(Vector2.ZERO)
