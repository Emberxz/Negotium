extends Item
## Fewer papers, each worth more, so every throw counts.

const FEWER := 3
const TIMES := 1.75


func _init() -> void:
	title = "Part Time"
	kind = "Contract"
	about = "3 fewer papers a day, but x1.75 Synergy"
	goal = "first_week"


func on_day_start(game: Game) -> void:
	game.remove_papers(FEWER)


func synergy_times(_game: Game) -> float:
	return TIMES
