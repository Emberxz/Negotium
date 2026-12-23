extends Pair
## Perfect pair: Trophy and Org Chart. The one with their own parking spot.

const NUMBER := 32


func _init() -> void:
	super()
	title = "Employee of the Month"
	needs = ["Trophy", "Org Chart"]
	about = "Making a 32 or more: +1 paper"


func on_merge(game: Game, ball: Ball, _parts: Array) -> void:
	if ball.number >= NUMBER and not ball.dot:
		game.add_papers(1)
