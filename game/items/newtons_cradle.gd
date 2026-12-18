extends Item
## Chains last longer. Every merge in a chain multiplies its points (x1, x2, x3...), and a chain carries on
## while each merge comes within a second of the last. With Newton's Cradle on the desk, that's 2 seconds.

const SECONDS := 2.0


func _init() -> void:
	title = "Newton's Cradle"
	kind = "Desk item"
	about = "Chains last %d seconds instead of 1" % int(SECONDS)


func chain_seconds(_game: Game, seconds: float) -> float:
	return maxf(seconds, SECONDS)
