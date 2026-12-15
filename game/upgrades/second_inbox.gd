extends Item
## Office upgrade: one more memo slot. The game checks for it by name (see Game.owns).


func _init() -> void:
	title = "Second Inbox"
	kind = "Office upgrade"
	about = "One more memo slot"
