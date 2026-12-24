class_name BigPaper
## What makes a 128 and up look special, since the highlighters run out: they're scribbled in with pencil, then green,
## blue, red and black pen round the edge, over a pale highlighter that leaves the number easy to read. Each size also gets a prize of its own.

const FROM := 128
const SCRIBBLES := {128: Color("5a5b62"), 256: Color("1f8a4c"), 512: Color("2347b0"), 1024: Color("d2352b"), 2048: Color("23232b")}
const MIDDLES := {128: Color("c2c5d3"), 256: Color("9fdcae"), 512: Color("a9bdf7"), 1024: Color("ffa79c"), 2048: Color("f2d9a0")}
const CROWN_FROM := 2048


static func color(number: int) -> Color:
	return SCRIBBLES[_step(number)]


## The highlighter under the scribble, light enough to write on.
static func middle(number: int) -> Color:
	return MIDDLES[_step(number)]


static func _step(number: int) -> int:
	return clampi(number, FROM, CROWN_FROM)


## What goes round the outside, after the number: each size's own prize.
static func trim(canvas: CanvasItem, center: Vector2, radius: float, number: int) -> void:
	if number >= CROWN_FROM:
		for spot in [Vector2(-0.93, -0.5), Vector2(0.95, -0.42), Vector2(-0.95, 0.5), Vector2(0.9, 0.6)]:
			Ink.picture(canvas, "star", center + spot * radius, radius / 200.0)
		Ink.picture(canvas, "crown", center + Vector2(0, -radius * 0.86), radius / 92.0, -0.05)
	elif number >= 1024:
		for i in 5:
			var out := Vector2.from_angle(PI * (1.5 + (i - 2) * 0.27))
			Ink.picture(canvas, "star", center + out * radius, radius / (120.0 if i == 2 else 155.0), (i - 2) * 0.3)
	elif number >= 512:
		for spot in [Vector2(-0.78, -0.62), Vector2(0.86, -0.5), Vector2(0.6, 0.8)]:
			Ink.picture(canvas, "sparkle", center + spot * radius, radius / 130.0)
	elif number >= 256:
		Ink.picture(canvas, "bow", center + Vector2(0, -radius * 0.92), radius / 105.0)
	else:
		Ink.picture(canvas, "sparkle", center + Vector2(-0.78, -0.72) * radius, radius / 120.0)
		Ink.picture(canvas, "sparkle", center + Vector2(0.9, 0.6) * radius, radius / 180.0)
