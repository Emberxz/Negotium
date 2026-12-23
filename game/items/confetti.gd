extends Item
## Special paper: bursts into tiny dots across the bin when it lands. Dots only merge with dots (see Hole Punch).
## The game handles the landing (see Game._spread).


func _init() -> void:
	title = "Confetti"
	tags = ["dots", "small"]
	kind = "Special paper"
	about = "One paper a day bursts into 4 tiny dots"
