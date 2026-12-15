extends Item
## Every 3rd time you make the same number, it jumps a step further: the 3rd 4 becomes an 8.

const EVERY := 3
var made := {}  # How many times each number has been made by a merge.
var last_number := 0  # The number made most recently, to show its count on the sticky note.


func _init() -> void:
	title = "Org Chart"
	kind = "Desk item"
	about = "Every 3rd time you make the same number, it jumps a step further"


func merge_number(_game: Game, number: int) -> int:
	made[number] = made.get(number, 0) + 1
	last_number = number
	return number * 2 if made[number] % EVERY == 0 else number


func label() -> String:
	if last_number == 0:
		return title
	return "%s %ds %d/%d" % [title, last_number, made[last_number] % EVERY, EVERY]
