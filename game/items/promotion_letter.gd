extends Item
## Memo: tap it, then tap a ball in the bin to take it up a step. Uses the same tap as Shred.


func _init() -> void:
	title = "Promotion Letter"
	tags = ["big"]
	kind = "Memo"
	about = "Tap it, then tap a ball to double it"


func use(game: Game) -> void:
	game.shredding = true
	game.promoting = true
