extends Item
## Office upgrade: the drawer offers 4 things instead of 3. The game checks for it by name (see Game.make_offers).


func _init() -> void:
	title = "Expense Account"
	kind = "Office upgrade"
	about = "The drawer offers 4 things, not 3"
