extends Item
## Memo: tap it, then tap a ball in the bin to remove it.


func _init() -> void:
	title = "Shred"
	kind = "Memo"
	about = "Tap it, then tap a ball to remove it"


func use(game: Game) -> void:
	game.shredding = true
	game.promoting = false
