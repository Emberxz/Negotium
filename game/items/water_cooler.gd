extends Item
## Every 5th merge of the day earns another paper.

const EVERY := 5


func _init() -> void:
	title = "Water Cooler"
	kind = "Desk item"
	about = "Every %dth merge today: +1 paper" % EVERY


func on_merge(game: Game, _ball: Ball, _parts: Array) -> void:
	if count_today("merges") % EVERY == 0:
		game.add_papers(1)
