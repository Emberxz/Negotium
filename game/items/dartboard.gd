extends Item
## Synergy for papers in a row that go in, carried from day to day. A miss starts it over.

const PER_PAPER := 0.05
const MOST := 1.0
var streak := 0


func _init() -> void:
	title = "Dartboard"
	kind = "Desk item"
	about = "+0.05 Synergy for each paper in a row that goes in, up to +1"
	goal = "no_miss"


func on_land(_game: Game, _ball: Ball) -> void:
	streak += 1


func on_miss(_game: Game, _paper: Dictionary) -> void:
	streak = 0


func synergy_add(_game: Game) -> float:
	return minf(streak * PER_PAPER, MOST)
