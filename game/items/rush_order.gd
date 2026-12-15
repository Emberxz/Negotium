extends Item
## Memo: 3 more papers today.

const EXTRA := 3


func _init() -> void:
	title = "Rush Order"
	kind = "Memo"
	about = "Tap it for 3 more papers today"


func use(game: Game) -> void:
	game.add_papers(EXTRA)
