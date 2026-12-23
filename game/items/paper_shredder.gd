extends Item
## The dot build: every good-sized merge shreds off a couple of tiny dots, which merge with each other.

const AT_LEAST := 8
const DOTS := 2


func _init() -> void:
	title = "Paper Shredder"
	tags = ["dots"]
	kind = "Desk item"
	about = "Making %d or more drops %d tiny dots" % [AT_LEAST, DOTS]


func on_merge(game: Game, ball: Ball, _parts: Array) -> void:
	if ball.number >= AT_LEAST and not ball.dot:
		for i in DOTS:
			# One in each half of the mouth.
			var half := (game.mouth_right() - game.mouth_left()) / DOTS
			game.spawn_dot(game.mouth_left() + half * i + randf_range(30, half - 30))
