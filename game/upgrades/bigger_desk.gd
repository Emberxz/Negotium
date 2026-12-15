extends Item
## Office upgrade: one more desk item slot. The game checks for it by name (see Game.owns).


func _init() -> void:
	title = "Bigger Desk"
	kind = "Office upgrade"
	about = "One more desk item slot"
