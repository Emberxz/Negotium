extends Item
## The big ball build: once you've made a big one, Synergy doubles for the rest of the day.

const AT_LEAST := 16
const TIMES := 2.0


func _init() -> void:
	title = "Trophy"
	tags = ["big"]
	kind = "Desk item"
	about = "Make a %d or more: x%d Synergy for the rest of the day" % [AT_LEAST, TIMES]


func on_merge(game: Game, ball: Ball, _parts: Array) -> void:
	if ball.number >= AT_LEAST and not today.has("won"):
		today.won = true
		game._add_effect("x%d Synergy" % TIMES, Game.SYNERGY_NOTE_SPOT, Doodle.RED_PEN)


func synergy_times(_game: Game) -> float:
	return TIMES if today.has("won") else 1.0
