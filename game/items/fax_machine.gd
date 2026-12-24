extends Item
## A chain that reaches 4 gets a fax: a 4 drops in, which may keep it going. Once a chain, so it can't feed itself.

const LENGTH := 4
const NUMBER := 4


func _init() -> void:
	title = "Fax Machine"
	kind = "Desk item"
	about = "When a chain reaches 4, a 4 drops into the bin"
	goal = "chain_5"


func on_merge(game: Game, ball: Ball, _parts: Array) -> void:
	if game.chain == LENGTH:
		var x := clampf(720.0 - ball.position.x, game.mouth_left() + 40, game.mouth_right() - 40)  # Across from the merge.
		game.spawn_ball(NUMBER, Vector2(x, Game.BIN_TOP + 20))
		game._add_effect("beeeep", Vector2(x, Game.BIN_TOP - 20), Doodle.INK)
