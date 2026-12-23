extends Item
## The chain build: each chain that gets going adds Synergy for the rest of the day.

const LINKS := 3
const BONUS := 0.3


func _init() -> void:
	title = "Stress Ball"
	tags = ["chains"]
	kind = "Desk item"
	about = "A chain of %d merges: +%s Synergy today" % [LINKS, BONUS]


func on_merge(game: Game, _ball: Ball, _parts: Array) -> void:
	if game.chain == LINKS:  # Once a chain, as it reaches this long.
		game.synergy_today += BONUS
		game._add_effect("+%s Synergy" % BONUS, Game.SYNERGY_NOTE_SPOT, Doodle.RED_PEN)
