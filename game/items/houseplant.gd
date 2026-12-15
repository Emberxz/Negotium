extends Item
## Grows a little every day it sits on your desk: +0.25 Synergy per day.

const PER_DAY := 0.25
var days := 0


func _init() -> void:
	title = "Houseplant"
	kind = "Desk item"
	about = "+0.25 Synergy for every day it's on your desk"


func on_day_start(_game: Game) -> void:
	days += 1


func synergy(_game: Game) -> float:
	return PER_DAY * days
