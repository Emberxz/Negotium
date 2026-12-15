extends Item
## Training: merges into 8s and 16s score +5 Output per level.

const PER_LEVEL := 5


func _init() -> void:
	title = "Spreadsheet Training"
	kind = "Training"
	about = "+5 Output per level on merges into 8s and 16s"


func on_merge(game: Game, ball: Ball) -> void:
	if ball.number == 8 or ball.number == 16:
		game.score(PER_LEVEL * level, ball.position + Vector2(0, 40))
