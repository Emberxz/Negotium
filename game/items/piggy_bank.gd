extends Item
## The paper clip build: a steady drip of clips.

const CLIPS := 2


func _init() -> void:
	title = "Piggy Bank"
	tags = ["clips"]
	kind = "Desk item"
	about = "+%d paper clips every day" % CLIPS


func on_day_start(game: Game) -> void:
	game.clips += CLIPS
