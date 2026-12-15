extends Item
## x1.5 Synergy.

const TIMES := 1.5


func _init() -> void:
	title = "Coffee Mug"
	kind = "Desk item"
	about = "x1.5 Synergy"


func synergy_times(_game: Game) -> float:
	return TIMES
