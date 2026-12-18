extends Item
## Rewards a tidy bin: double Synergy while 5 or fewer balls are in it, which is what counts at day's end.

const MOST_BALLS := 5


func _init() -> void:
	title = "Neat Freak"
	kind = "Desk item"
	about = "x2 Synergy while %d or fewer balls are in the bin" % MOST_BALLS


func synergy_times(game: Game) -> float:
	return 2.0 if game.get_balls().size() <= MOST_BALLS else 1.0
