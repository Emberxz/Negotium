class_name FullWarning
extends Node2D
## Red pen all round the bin's rim, and "almost full!" beside it, while a ball rests near the top.

const HIGH := 90.0  # A ball resting with its top this close under the rim, or above it, is a worry.
const RESTING := 40.0  # Slower than this counts as resting.
const CHECK_SECONDS := 0.25
const JITTERS := 5.0  # Times a second the pen marks are redrawn, a little differently.
const WORDS := Vector2(646, 386)

var game: Game
var clock := 0.0
var next_check := 0.0
var look := 0


func _ready() -> void:
	game = get_parent()
	visible = false


func nearly_full() -> bool:
	return not game.day_over and game.get_balls().any(func(ball):
		return ball.linear_velocity.length() < RESTING and ball.position.y - ball.radius() < Game.BIN_TOP + HIGH)


func _process(delta: float) -> void:
	clock += delta
	if clock >= next_check:
		next_check = clock + CHECK_SECONDS
		visible = nearly_full()
	if visible and int(clock * JITTERS) != look:
		look = int(clock * JITTERS)
		queue_redraw()


func _draw() -> void:
	var middle := Vector2(360, Game.BIN_TOP)
	var size := Vector2((Game.BIN_TOP_RIGHT - Game.BIN_TOP_LEFT) / 2.0 + -game.squeeze + 6, 45)
	for i in 2:
		Doodle.arc(self, middle, size + Vector2.ONE * (i * 7.0), i, i + TAU + 0.3, Ink.RED, 4.5 - i * 1.5, 20 + (look + i) % 3)
	for side in [-1.0, 1.0]:
		for i in 3:
			var way := Vector2.from_angle(-PI / 2 + side * (0.95 + i * 0.22))
			var from := middle + Vector2(way.x * (size.x + 14), way.y * (size.y + 20))
			Ink.line(self, from, from + way * (20.0 + 5.0 * ((look + i) % 2)), Ink.RED, 4.0, i)
	Ink.shout(self, "almost", WORDS, 38, Ink.RED, 5)
	Ink.shout(self, "full!", WORDS + Vector2(0, 38), 44, Ink.RED, 6)
