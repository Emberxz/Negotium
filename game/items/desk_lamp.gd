extends Item
## Working late: once your third paper from last is thrown, merges score double until the day ends.

const LAST := 3


func _init() -> void:
	title = "Desk Lamp"
	kind = "Desk item"
	about = "Merges score x2 during your last 3 papers of the day"
	goal = "last_paper"


func merge_points(game: Game, _ball: Ball, points: int) -> int:
	return points * 2 if game.papers_left < LAST else points
