extends Item
## Every 3rd time you make the same number, it jumps a step further: the 3rd 4 becomes an 8.

const EVERY := 3
var last_number := 0  # The number made most recently, to show its count on the sticky note.


func _init() -> void:
	title = "Org Chart"
	tags = ["big"]
	kind = "Desk item"
	about = "Every 3rd time you make the same number, it jumps a step further"


func merge_number(_game: Game, number: int) -> int:
	last_number = number
	return number * 2 if count_today(number) % EVERY == 0 else number


func label() -> String:
	if not today.has(last_number):
		return title  # Nothing made yet today.
	return "%s %ds %d/%d" % [title, last_number, today[last_number] % EVERY, EVERY]
