extends Item
## Friday boss: red tape across the middle of the bin holds everything up in the top half until you've made
## enough merges. Then it snaps and the pile drops.

const MERGES := 5
const DOWN := 0.52  # How far down the bin the tape is.
const THICK := 40.0  # The solid block is thicker than it looks, so a hard throw can't push a ball through.
const LOOKS := 34.0

var merges_left := 0
var tape: StaticBody2D


func _init() -> void:
	title = "Red Tape"
	kind = "Boss"
	about = "Tape blocks half the bin until you make %d merges" % MERGES


func on_day_start(game: Game) -> void:
	merges_left = MERGES
	var ends := _ends(game)
	tape = StaticBody2D.new()
	var block := CollisionShape2D.new()
	block.shape = ConvexPolygonShape2D.new()
	block.shape.points = PackedVector2Array([ends[0], ends[1], ends[1] + Vector2(0, THICK), ends[0] + Vector2(0, THICK)])
	tape.add_child(block)
	tape.draw.connect(_draw_tape.bind(ends))
	game.add_for_today(tape)


func on_merge(game: Game, ball: Ball, _parts: Array) -> void:
	if merges_left == 0:
		return
	merges_left -= 1
	tape.queue_redraw()
	if merges_left == 0:
		game._add_effect("snap!", Vector2(360, ball.position.y), Doodle.RED_PEN)
		tape.queue_free()
		for other in game.get_balls():
			other.sleeping = false  # A resting ball would hang in the air.


## Where the tape meets the bin's two sides.
func _ends(game: Game) -> Array:
	var y := lerpf(Game.BIN_TOP, Game.BIN_BOTTOM, DOWN)
	return [Vector2(lerpf(game.mouth_left(), Game.BIN_BOTTOM_LEFT + game.squeeze, DOWN), y),
			Vector2(lerpf(game.mouth_right(), Game.BIN_BOTTOM_RIGHT - game.squeeze, DOWN), y)]


func _draw_tape(ends: Array) -> void:
	var middle: Vector2 = (ends[0] + ends[1]) / 2.0 + Vector2(0, LOOKS / 2.0)
	var strip := Rect2(ends[0] - Vector2(6, 0), Vector2(ends[1].x - ends[0].x + 12, LOOKS))
	tape.draw_rect(strip, Color("ffb3aa"))
	Ink.hatch(tape, strip, Color(Ink.RED, 0.55))
	for y in [0.0, LOOKS]:
		Ink.line(tape, strip.position + Vector2(0, y), Vector2(strip.end.x, strip.position.y + y), Ink.RED, 3.6, 5 + int(y))
	Ink.words(tape, "RED TAPE   %d merge%s to go" % [merges_left, "" if merges_left == 1 else "s"], middle, 25, Color("ffe2de"), 10)
	Ink.words(tape, "RED TAPE   %d merge%s to go" % [merges_left, "" if merges_left == 1 else "s"], middle, 25, Ink.DARK, 2)
