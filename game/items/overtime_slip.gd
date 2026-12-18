extends Item
## One more paper every day.


func _init() -> void:
	title = "Overtime Slip"
	kind = "Desk item"
	about = "+1 paper every day"


func on_day_start(game: Game) -> void:
	game.add_papers(1)
