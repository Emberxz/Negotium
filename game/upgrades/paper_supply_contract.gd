extends Item
## Office upgrade: two more papers every day. The game checks for it by name (see Game.owns).


func _init() -> void:
	title = "Paper Supply Contract"
	kind = "Office upgrade"
	about = "Two more papers every day"
