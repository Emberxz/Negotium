extends Item
## Memo: one good shake of the bin, to jostle twins together.

const SIDEWAYS := 350.0
const LEAST_UP := 300.0
const MOST_UP := 600.0


func _init() -> void:
	title = "Reorg"
	kind = "Memo"
	about = "Tap it to shake up the bin once"


func use(game: Game) -> void:
	for ball in game.get_balls():
		ball.sleeping = false
		ball.linear_velocity += Vector2(randf_range(-SIDEWAYS, SIDEWAYS), -randf_range(LEAST_UP, MOST_UP))
