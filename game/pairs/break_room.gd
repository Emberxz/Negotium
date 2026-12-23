extends Pair
## Perfect pair: Coffee Mug and Water Cooler. Coffee and gossip: more gets thrown away.

const PAPERS := 2


func _init() -> void:
	super()
	title = "Break Room"
	needs = ["Coffee Mug", "Water Cooler"]
	about = "+2 papers every day"


func on_day_start(game: Game) -> void:
	game.add_papers(PAPERS)
