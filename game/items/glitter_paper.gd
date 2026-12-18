extends Item
## Special paper: when its ball merges, Synergy goes up for the rest of the day.
## The game handles the merge (see Game.combine).

const BONUS := 0.5


func _init() -> void:
	title = "Glitter Paper"
	kind = "Special paper"
	about = "When it merges: +%s Synergy today" % BONUS
