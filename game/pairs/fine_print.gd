extends Pair
## Perfect pair: Magnifying Glass and Hole Punch. Someone finally reads the dots.

const BONUS := 0.2


func _init() -> void:
	super()
	title = "Fine Print"
	needs = ["Magnifying Glass", "Hole Punch"]
	about = "Every dot merge: +0.2 Synergy today"


func on_merge(game: Game, ball: Ball, _parts: Array) -> void:
	if ball.dot:
		game.synergy_today += BONUS
