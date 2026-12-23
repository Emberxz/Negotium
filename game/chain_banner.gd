class_name ChainBanner
## The CHAIN banner over the bin's mouth, which gets more excited as the chain climbs: bigger at every
## step, underlined from 3, scribbled rays and a second line from 5, a tilt and a shake from 8, and a
## pink stripe with more rays from 10. It stays in the strip above the mouth.

const UNDERLINE_FROM := 3
const RAYS_FROM := 5
const SHAKE_FROM := 8
const WILD_FROM := 10
const SPOT := Vector2(360, 374)
const STRIPE := 220.0  # How wide the timer stripe is when the chain has just grown.


## times is the chain multiplier; left is how much of the chain's time remains, from 0 to 1.
static func draw(canvas: CanvasItem, times: int, left: float) -> void:
	var size := 34 + mini(times, WILD_FROM) * 2
	var words := "CHAIN x%d%s" % [times, "!" if times >= WILD_FROM else ""]
	var half := Doodle.font().get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x / 2.0
	var spot := SPOT
	var tilt := 0.0
	var ticks := Time.get_ticks_msec() / 1000.0
	if times >= SHAKE_FROM:
		tilt = sin(ticks * 14.0) * 0.035 - 0.02
		spot += Vector2(sin(ticks * 47.0), cos(ticks * 53.0)) * (3.0 if times >= WILD_FROM else 1.8)
	canvas.draw_set_transform(spot, tilt)
	var stripe := STRIPE * left
	var color: Color = Doodle.HIGHLIGHTERS[2] if times >= WILD_FROM else Doodle.HIGHLIGHTERS[1]
	canvas.draw_line(Vector2(-stripe / 2.0, 14), Vector2(stripe / 2.0, 14), Color(color, 0.9), 14.0)
	Doodle.text(canvas, words, Vector2.ZERO, size, Doodle.RED_PEN)
	if times >= UNDERLINE_FROM:
		Doodle.line(canvas, Vector2(-half, 24), Vector2(half + 6, 21), Doodle.RED_PEN, 3.0, 3)
	if times >= RAYS_FROM:
		Doodle.line(canvas, Vector2(-half * 0.7, 29), Vector2(half * 0.85, 26), Doodle.RED_PEN, 2.0, 4)
		var rays := 5 if times >= WILD_FROM else 3
		var flicker := int(ticks * 8.0) % 2  # The scribbles jitter, like a flip book.
		for side in [-1.0, 1.0]:
			for i in rays:
				var angle := (i - (rays - 1) / 2.0) * (0.3 if rays > 3 else 0.42)
				var way := Vector2(side * cos(angle), sin(angle))
				var from := Vector2(side * (half + 12), 0) + way * (2.0 + flicker * 3.0)
				var long := 16.0 + (i % 2) * 8.0 + mini(times, WILD_FROM)
				Doodle.line(canvas, from + Vector2(0, sin(angle) * 14.0), from + way * long + Vector2(0, sin(angle) * 14.0),
						Doodle.RED_PEN if (i + flicker) % 2 == 0 else Doodle.INK, 3.0, 10 + i)
	canvas.draw_set_transform(Vector2.ZERO)
