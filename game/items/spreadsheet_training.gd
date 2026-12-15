extends Item
## Training: merges into 8s and 16s score +5 Output, doubling every level.

const BONUS := 5


func _init() -> void:
	title = "Spreadsheet Training"
	kind = "Training"
	about = "+5 Output on merges into 8s and 16s. Doubles every level"


func on_merge(game: Game, ball: Ball, _parts: Array) -> void:
	if ball.number == 8 or ball.number == 16:
		game.score(int(at_level(BONUS)), ball.position + Vector2(0, 40))
