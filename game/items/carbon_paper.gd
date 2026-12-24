extends Item
## Special paper: the ball its merge makes comes with a copy, dropped in on the other side of the bin.


func _init() -> void:
	title = "Carbon Paper"
	kind = "Special paper"
	about = "One paper a day: the ball it merges into gets a copy"
	goal = "ball_64"


func on_merge(game: Game, ball: Ball, _parts: Array) -> void:
	var x := clampf(720.0 - ball.position.x, game.mouth_left() + ball.radius(), game.mouth_right() - ball.radius())
	game.spawn_ball(ball.number, Vector2(x, Game.BIN_TOP + ball.radius()))
	game._add_effect("copy!", Vector2(x, Game.BIN_TOP - 20), Doodle.INK)
