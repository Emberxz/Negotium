extends Item
## Special paper for the paper clip build: it pays out clips when it merges.

const CLIPS := 2


func _init() -> void:
	title = "Receipt"
	tags = ["clips"]
	kind = "Special paper"
	about = "One paper a day gives %d paper clips when it merges" % CLIPS


## Called only for a merge with a Receipt in it (see Game._paper_of).
func on_merge(game: Game, ball: Ball, _parts: Array) -> void:
	game.clips += CLIPS
	game._add_effect("+%d clips" % CLIPS, ball.position, Doodle.INK)
