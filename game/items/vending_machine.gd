extends Item
## The paper clip build: Synergy for everything you've bought from the supply closet this run.

const PER_THING := 0.25


func _init() -> void:
	title = "Vending Machine"
	kind = "Desk item"
	about = "+0.25 Synergy for each thing you've bought from the closet this run"
	goal = "purchases"


func synergy_add(game: Game) -> float:
	return game.stats.bought * PER_THING
