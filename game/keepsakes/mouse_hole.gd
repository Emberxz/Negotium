extends Item
## Something for the hallway. Home draws it there, and it says something when you tap it.


func _init() -> void:
	title = "Mouse Hole"
	kind = "Keepsake"
	about = "Somebody small moved into the hallway"
	goal = "big_dot"
