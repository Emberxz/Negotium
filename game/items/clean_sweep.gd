extends Item
## Memo: every 1 in the bin is swept away, big or tiny.


func _init() -> void:
	title = "Clean Sweep"
	kind = "Memo"
	about = "Tap it to remove every 1 in the bin"


func use(game: Game) -> void:
	for ball in game.get_balls():
		if ball.number == 1 and not ball.junk and not ball.gear:
			ball.queue_free()
