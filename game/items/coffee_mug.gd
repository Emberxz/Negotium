extends Item
## +0.5 Synergy.

const BONUS := 0.5


func _init() -> void:
	title = "Coffee Mug"
	kind = "Desk item"
	about = "+0.5 Synergy"


func synergy(_game: Game) -> float:
	return BONUS
