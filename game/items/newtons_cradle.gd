extends Item
## Chains last longer. Every merge in a chain multiplies its points (x1, x2, x3...), and a chain carries on
## while each merge comes within 3 seconds of the last. With Newton's Cradle on the desk, that's 5 seconds.

const SECONDS := 5.0


func _init() -> void:
	title = "Newton's Cradle"
	tags = ["chains"]
	kind = "Desk item"
	about = "Chains last %d seconds instead of %d" % [int(SECONDS), int(Game.CHAIN_SECONDS)]


func chain_seconds(_game: Game, seconds: float) -> float:
	return maxf(seconds, SECONDS)
