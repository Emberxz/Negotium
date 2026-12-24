extends Item
## It forgets everything overnight, so its Synergy is different every day.

const MOODS := [1.0, 1.25, 1.5, 1.75, 2.0, 2.5]
var mood := 1.5
var next := 0.0  # Tomorrow's, picked a day ahead, so closing and reopening the app can't ask for another.


func _init() -> void:
	title = "Goldfish"
	kind = "Desk item"
	about = "x1 to x2.5 Synergy. It forgets, so it's different every day"
	goal = "butterfingers"


func on_day_start(game: Game) -> void:
	Daily.seed_for("goldfish", game.day)
	mood = next if next > 0.0 else MOODS.pick_random()
	next = MOODS.pick_random()


func synergy_times(_game: Game) -> float:
	return mood
