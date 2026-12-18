extends Item
## Friday boss: halfway through the day, both sides of the bin slowly push in, squeezing the pile.

const SQUEEZE := 40.0  # How far each side moves in.
const SPEED := 40.0  # Pixels a second, so you can watch it close in.
var halfway := 0  # Papers left when the squeeze starts.


func _init() -> void:
	title = "The Merger"
	kind = "Boss"
	about = "Halfway through the day, the bin gets narrower"


func on_day_start(game: Game) -> void:
	halfway = game.papers_left / 2


func on_physics(game: Game, delta: float) -> void:
	if game.papers_left <= halfway:
		game.squeeze = move_toward(game.squeeze, game.base_squeeze() + SQUEEZE, SPEED * delta)
