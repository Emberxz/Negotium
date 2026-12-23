extends Item
## Special paper: an envelope that spills three 1s across the bin. The game handles the landing (see Game._spread).


func _init() -> void:
	title = "Envelope of 1s"
	tags = ["small"]
	kind = "Special paper"
	about = "One paper a day spills three 1s across the bin"
