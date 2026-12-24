extends Item
## Every chain that reaches 5 wraps on another band, for the rest of the run.

const LENGTH := 5
const PER_BAND := 0.2
const MOST_BANDS := 10  # +2 at most. Without it long runs had 40 bands, for +8.
var bands := 0


func _init() -> void:
	title = "Rubber Band Ball"
	kind = "Desk item"
	about = "Every chain of 5 adds +0.2 Synergy for the rest of the run, up to +2"
	goal = "chain_10"


func on_merge(game: Game, _ball: Ball, _parts: Array) -> void:
	if game.chain == LENGTH and bands < MOST_BANDS:
		bands += 1
		game._add_effect("+%s Synergy" % PER_BAND, Game.SYNERGY_NOTE_SPOT, Doodle.RED_PEN)


func synergy_add(_game: Game) -> float:
	return bands * PER_BAND
