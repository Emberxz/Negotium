extends Item
## Making a 16 punches out a tiny paper dot. Dots only merge with other dots and score a tenth as much,
## so they're clutter unless you build around them (Confetti makes more).


func _init() -> void:
	title = "Hole Punch"
	tags = ["dots"]
	kind = "Desk item"
	about = "Making a 16 drops a tiny dot. Dots merge only with dots"


func on_merge(game: Game, ball: Ball, _parts: Array) -> void:
	if ball.number == 16 and not ball.dot:
		game.spawn_dot(randf_range(game.mouth_left() + 20, game.mouth_right() - 20))
