extends Item
## +5 Output on every merge.

const BONUS := 5


func _init() -> void:
	title = "Stapler"
	kind = "Desk item"
	about = "+5 Output on every merge"


func on_merge(game: Game, ball: Ball, _parts: Array) -> void:
	game.score(BONUS, ball.position + Vector2(0, 40))
