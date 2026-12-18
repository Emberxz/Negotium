extends Item
## Every merge scores half again, after the chain: a merge worth 8 scores 12.

const EXTRA := 0.5


func _init() -> void:
	title = "Calculator"
	kind = "Desk item"
	about = "Merges score x1.5"


func on_merge(game: Game, ball: Ball, _parts: Array) -> void:
	var bonus := int(game.chain_points(ball) * EXTRA)
	if bonus > 0:
		game.score(bonus, ball.position + Vector2(0, 40))
