extends Item
## Training: merges into 2s and 4s score +2 Output per level.

const PER_LEVEL := 2


func _init() -> void:
	title = "Filing 101"
	kind = "Training"
	about = "+2 Output per level on merges into 2s and 4s"


func on_merge(game: Game, ball: Ball) -> void:
	if ball.number <= 4:
		game.score(PER_LEVEL * level, ball.position + Vector2(0, 40))
