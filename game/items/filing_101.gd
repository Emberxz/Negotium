extends Item
## Training: merges into 2s and 4s score +2 Output, doubling every level.

const BONUS := 2


func _init() -> void:
	title = "Filing 101"
	tags = ["small"]
	kind = "Training"
	about = "+2 Output on merges into 2s and 4s. Doubles every level"


func on_merge(game: Game, ball: Ball, _parts: Array) -> void:
	if ball.number <= 4:
		game.score(int(at_level(BONUS)), ball.position + Vector2(0, 40))
