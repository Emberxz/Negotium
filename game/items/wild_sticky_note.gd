extends Item
## Special paper: one paper each day is a sticky note that merges with any number.
## The game handles how it merges (see Game._merge), since it changes the paper itself.


func _init() -> void:
	title = "Wild Sticky Note"
	kind = "Special paper"
	about = "One paper a day merges with any number"
