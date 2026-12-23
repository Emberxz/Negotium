extends Item
## The big ball build: once you've made a big one, Synergy is multiplied for the rest of the day.

const AT_LEAST := 16
const TIMES := 1.75  # About x1.4 on average, since a 16 comes on roughly half the days from week 2.


func _init() -> void:
	title = "Trophy"
	tags = ["big"]
	kind = "Desk item"
	about = "Make a %d or more: x%s Synergy for the rest of the day" % [AT_LEAST, TIMES]


func on_merge(game: Game, ball: Ball, _parts: Array) -> void:
	if ball.number >= AT_LEAST and not today.has("won"):
		today.won = true
		game._add_effect("x%s Synergy" % TIMES, Game.SYNERGY_NOTE_SPOT, Doodle.RED_PEN)


func synergy_times(_game: Game) -> float:
	return TIMES if today.has("won") else 1.0
