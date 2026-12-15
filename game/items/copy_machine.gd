extends Item
## Every 4th paper that goes in drops in a copy of itself too.

const EVERY := 4
var papers_in := 0


func _init() -> void:
	title = "Copy Machine"
	kind = "Desk item"
	about = "Every 4th paper that goes in drops in a copy too"


func on_land(game: Game, ball: Ball) -> void:
	papers_in += 1
	if papers_in % EVERY == 0:
		var copy := game.spawn_ball(ball.number, ball.position - Vector2(0, 2 * Ball.radius_for(ball.number)))
		copy.wild = ball.wild
		copy.linear_velocity = ball.linear_velocity
		game.score(ball.number, copy.position)
