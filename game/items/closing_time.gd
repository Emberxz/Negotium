extends Item
## The last paper of the day scores 5 times its number when it goes in.

const TIMES := 5


func _init() -> void:
	title = "Closing Time"
	kind = "Desk item"
	about = "Your last paper of the day scores x%d" % TIMES


func on_land(game: Game, ball: Ball) -> void:
	if game.papers_left == 0 and not ball.blank:
		game.score(ball.number * (TIMES - 1), ball.position + Vector2(0, 40))  # The landing already scored x1.
