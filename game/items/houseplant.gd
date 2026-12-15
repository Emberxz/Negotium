extends Item
## Grows a little every day it sits on your desk: x1.1 Synergy more each day.

const PER_DAY := 0.1
var days := 0


func _init() -> void:
	title = "Houseplant"
	kind = "Desk item"
	about = "x1.1 Synergy, growing by 0.1 every day it's on your desk"


func on_day_start(_game: Game) -> void:
	days += 1


func synergy_times(_game: Game) -> float:
	return 1.0 + PER_DAY * days
