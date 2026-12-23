extends Pair
## Perfect pair: Calculator and Abacus. Old school checks new school.

const EXTRA := 0.5


func _init() -> void:
	super()
	title = "Number Crunchers"
	needs = ["Calculator", "Abacus"]
	about = "Every merge scores half again, on top of the Calculator"


func on_merge(game: Game, ball: Ball, _parts: Array) -> void:
	var bonus := int(game.chain_points(ball) * EXTRA)
	if bonus > 0:
		game.score(bonus, ball.position + Vector2(0, 40))
