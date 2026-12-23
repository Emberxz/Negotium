extends Pair
## Perfect pair: Copy Machine and Overtime Slip. The copier hums all night.

const LAST := 3
const TIMES := 4


func _init() -> void:
	super()
	title = "Night Shift"
	needs = ["Copy Machine", "Overtime Slip"]
	about = "Your last 3 papers of the day score x4 when they land"


func on_land(game: Game, ball: Ball) -> void:
	if game.papers_left < LAST and not ball.blank:
		game.score(game.merge_points(ball) * (TIMES - 1), ball.position + Vector2(0, 40))  # The landing already scored x1.
