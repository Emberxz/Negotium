extends Item
## Every 4th paper that goes in drops in a copy of itself too, over on the other half of the mouth.

const EVERY := 4
const ACROSS := 210.0  # Half the mouth, so the copy doesn't land on the paper and merge with it right away.


func _init() -> void:
	title = "Copy Machine"
	kind = "Desk item"
	about = "Every 4th paper that goes in drops in a copy too"


func on_land(game: Game, ball: Ball) -> void:
	if count_today("papers") % EVERY == 0:
		var x := ball.position.x + (ACROSS if ball.position.x < 360 else -ACROSS)
		x = clampf(x, game.mouth_left() + ball.radius(), game.mouth_right() - ball.radius())
		var copy := game.spawn_ball(ball.number, Vector2(x, ball.position.y), ball.size, ball.dot)
		for trait_name in ["wild", "glitter", "gear", "blank"]:
			copy.set(trait_name, ball.get(trait_name))
		copy.linear_velocity = ball.linear_velocity
		if not copy.blank:
			game.score(game.merge_points(copy), copy.position)
