extends Item
## Friday boss: your newest desk items take the day off, so a good build needs more than its latest finds.

const RESTING := 2


func _init() -> void:
	title = "Hiring Freeze"
	kind = "Boss"
	about = "Your %d newest desk items don't work today" % RESTING


func desk_items_off() -> int:
	return RESTING
