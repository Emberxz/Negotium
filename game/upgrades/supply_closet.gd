extends Item
## Office upgrade: once a day you can re-roll what's in the drawer. See Game._tap_after_day.


func _init() -> void:
	title = "Supply Closet"
	kind = "Office upgrade"
	about = "Re-roll the drawer once a day"
