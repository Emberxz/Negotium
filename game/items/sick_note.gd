extends Item
## Memo: go home. The day counts as met, but the drawer stays shut. No boss accepts one.


func _init() -> void:
	title = "Sick Note"
	kind = "Memo"
	about = "Tap it to go home. Today counts, but nothing from the drawer. Not on boss days"
	goal = "bad_friday"


func refused(game: Game) -> String:
	return "Not today!" if game.boss else ""


func use(game: Game) -> void:
	game.call_in_sick()
