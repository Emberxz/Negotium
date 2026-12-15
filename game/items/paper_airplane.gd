extends Item
## Special paper: one paper each day is a paper airplane that flies straight and can't miss.
## The game handles how it flies (see Game.throw), since it changes the paper itself.


func _init() -> void:
	title = "Paper Airplane"
	kind = "Special paper"
	about = "One paper a day flies straight and can't miss"
