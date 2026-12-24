extends Item
## For years of service: twice the Synergy whenever there's a boss.


func _init() -> void:
	title = "Gold Watch"
	kind = "Desk item"
	about = "x2 Synergy on days with a boss"
	goal = "five_times"


func synergy_times(game: Game) -> float:
	return 2.0 if game.boss else 1.0
