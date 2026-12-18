extends Item
## Memo: today's quota drops by a quarter.

const CUT := 0.25


func _init() -> void:
	title = "Deadline Extension"
	kind = "Memo"
	about = "Tap it to cut today's quota by 25%"


func use(game: Game) -> void:
	game.quota_scale = 1.0 - CUT
