extends Item
## Memo: the paper in your hand and the next plain papers become 4s.

const COUNT := 3


func _init() -> void:
	title = "Happy Hour"
	tags = ["big"]
	kind = "Memo"
	about = "Tap it to make your next %d papers 4s" % COUNT


func use(game: Game) -> void:
	var left := COUNT
	if game.paper_number != 0 and game.paper_special == "":
		game.paper_number = 4
		left -= 1
	# The next paper is at the back of the stack. Special papers keep what they are.
	for i in range(game.stack.size() - 1, -1, -1):
		if left > 0 and game.stack[i].special == "":
			game.stack[i].number = 4
			left -= 1
