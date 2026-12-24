extends Item
## One merge in 6 pays three times over.

const SIDES := 6
const TIMES := 3


func _init() -> void:
	title = "Lucky Dice"
	kind = "Desk item"
	about = "Each merge has 1 chance in 6 to score x3"
	goal = "exact"


func on_merge(game: Game, ball: Ball, _parts: Array) -> void:
	if randi() % SIDES == 0:
		game.score(game.chain_points(ball) * (TIMES - 1), ball.position, "lucky!")
