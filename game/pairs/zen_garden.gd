extends Pair
## Perfect pair: Houseplant and Paperweight. A plant and a smooth stone.

const TIMES := 1.25


func _init() -> void:
	super()
	title = "Zen Garden"
	needs = ["Houseplant", "Paperweight"]
	about = "x1.25 Synergy"


func synergy_times(_game: Game) -> float:
	return TIMES
