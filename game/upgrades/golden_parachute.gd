extends Item
## Office upgrade: once a run, missing a quota doesn't end it. Never on a day with a boss. See Game.end_day.

var used := false


func _init() -> void:
	title = "Golden Parachute"
	kind = "Office upgrade"
	about = "Once a run, missing a quota doesn't end it. Not on boss days"
