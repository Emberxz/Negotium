extends Item
## Every 4th paper that goes in drops in a copy of itself too.

const EVERY := 4


func _init() -> void:
	title = "Copy Machine"
	kind = "Desk item"
	about = "Every 4th paper that goes in drops in a copy too"


func on_land(game: Game, ball: Ball) -> void:
	if count_today("papers") % EVERY == 0:
		var copy := game.spawn_ball(ball.number, ball.position - Vector2(0, 2 * ball.radius()))
		copy.wild = ball.wild
		copy.linear_velocity = ball.linear_velocity
		game.score(ball.number, copy.position)
