extends Item
## Friday boss: fewer papers today.

const CUT := 4


func _init() -> void:
	title = "Budget Cuts"
	kind = "Boss"
	about = "You get %d fewer papers today" % CUT


func on_day_start(game: Game) -> void:
	var cut := mini(CUT, game.stack.size())
	for i in cut:
		game.stack.pop_front()
	game.papers_left -= cut
