class_name CoolS
extends Node2D
## The pointed S everyone drew at school. It draws itself one line at a time: six short uprights first, then the
## lines that join them up.

const HALF := Vector2(23, 20)  # Half as wide as the S, and a sixth as tall.
const WAIT := 0.8  # Seconds before the pen starts.
const SECONDS := 0.24  # For each line.
# Each line as [from, to], in halves of the S's width and sixths of its height.
const LINES := [
	[Vector2(-1, -2), Vector2(-1, -0.8)], [Vector2(0, -2), Vector2(0, -0.8)], [Vector2(1, -2), Vector2(1, -0.8)],
	[Vector2(-1, 0.8), Vector2(-1, 2)], [Vector2(0, 0.8), Vector2(0, 2)], [Vector2(1, 0.8), Vector2(1, 2)],
	[Vector2(-1, -2), Vector2(0, -3)], [Vector2(0, -3), Vector2(1, -2)],
	[Vector2(-1, -0.8), Vector2(0, 0.8)], [Vector2(0, -0.8), Vector2(1, 0.8)],
	[Vector2(1, -0.8), Vector2(0.5, 0)], [Vector2(-1, 0.8), Vector2(-0.5, 0)],
	[Vector2(-1, 2), Vector2(0, 3)], [Vector2(0, 3), Vector2(1, 2)],
]

var age := 0.0


## Starts over with a clean bit of page.
func restart() -> void:
	age = 0.0
	set_process(true)
	queue_redraw()


## How many lines are down, counting part of one.
func lines_done() -> float:
	return clampf((age - WAIT) / SECONDS, 0.0, LINES.size())


func _process(delta: float) -> void:
	age += delta
	queue_redraw()
	if lines_done() >= LINES.size():
		set_process(false)


func _draw() -> void:
	for i in ceili(lines_done()):
		var from: Vector2 = LINES[i][0] * HALF
		var to: Vector2 = from.lerp(LINES[i][1] * HALF, minf(1.0, lines_done() - i))
		Ink.line(self, from, to, Ink.DARK, 5.0, i)
