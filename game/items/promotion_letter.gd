extends Item
## Memo: tap it, then tap a small ball in the bin to take it up a step. Uses the same tap as Shred.

const BIGGEST := 16  # A bigger ball would be worth far more than the memo's price.


func _init() -> void:
	title = "Promotion Letter"
	kind = "Memo"
	about = "Tap it, then tap a 16 or lower to double it, for no points"


func use(game: Game) -> void:
	game.shredding = true
	game.promotion = self
