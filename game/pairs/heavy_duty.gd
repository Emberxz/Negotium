extends Pair
## Perfect pair: Magnet and Stapler. The Magnet brings the staples.

const BONUS := 10


func _init() -> void:
	super()
	title = "Heavy Duty"
	needs = ["Magnet", "Stapler"]
	about = "Every merge: +10 Output"


func on_merge(game: Game, ball: Ball, _parts: Array) -> void:
	game.score(BONUS, ball.position + Vector2(0, 40))
