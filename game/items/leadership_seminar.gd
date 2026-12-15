extends Item
## Training: merges into 32 or more score +10 Output and +0.5 Synergy for the day, per level.

const OUTPUT_PER_LEVEL := 10
const SYNERGY_PER_LEVEL := 0.5


func _init() -> void:
	title = "Leadership Seminar"
	kind = "Training"
	about = "+10 Output and +0.5 Synergy per level on merges into 32 or more"


func on_merge(game: Game, ball: Ball) -> void:
	if ball.number >= 32:
		game.score(OUTPUT_PER_LEVEL * level, ball.position + Vector2(0, 40))
		game.synergy_today += SYNERGY_PER_LEVEL * level
