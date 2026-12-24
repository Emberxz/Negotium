class_name BossDoodles
## A red pen caricature for each boss, showing what they do to you. They're drawn in tools/draw_bosses.gd and baked by
## tools/bake_ink.gd. A boss without a picture yet shows a memo.

const HEAD := 62.0  # The radius of the head in the baked picture. A face reaches about 1.4 times that each way.


## Size is the radius of the head.
static func face(canvas: CanvasItem, title: String, center: Vector2, size: float, turn := 0.0) -> void:
	Ink.picture(canvas, "boss " + title if Ink.has("boss " + title) else "memo", center, size / HEAD, turn)
