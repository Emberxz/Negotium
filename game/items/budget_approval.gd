extends Item
## Memo: +1 Synergy for the rest of today.

const BONUS := 1.0


func _init() -> void:
	title = "Budget Approval"
	kind = "Memo"
	about = "Tap it for +1 Synergy today"


func use(game: Game) -> void:
	game.synergy_today += BONUS
