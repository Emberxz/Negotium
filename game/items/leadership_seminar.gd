extends Item
## Training: merges into 32 or more score +10 Output and +0.5 Synergy for the day, doubling every level.

const OUTPUT_BONUS := 10
const SYNERGY_BONUS := 0.5


func _init() -> void:
	title = "Leadership Seminar"
	tags = ["big"]
	kind = "Training"
	about = "+10 Output and +0.5 Synergy on merges into 32 or more. Doubles every level"


func on_merge(game: Game, ball: Ball, _parts: Array) -> void:
	if ball.number >= 32:
		game.score(int(at_level(OUTPUT_BONUS)), ball.position + Vector2(0, 40))
		game.synergy_today += at_level(SYNERGY_BONUS)
