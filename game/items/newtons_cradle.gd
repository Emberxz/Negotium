extends Item
## A merge that comes right after another one, like a chain reaction, scores a bonus.

const BONUS := 10
const WINDOW := 1.0  # Seconds after the last merge that still count as a chain.


func _init() -> void:
	title = "Newton's Cradle"
	kind = "Desk item"
	about = "A merge within 1 second of another: +%d Output" % BONUS


func on_merge(game: Game, ball: Ball, _parts: Array) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if now - today.get("last merge", -WINDOW - 1.0) <= WINDOW:
		game.score(BONUS, ball.position + Vector2(0, 40))
	today["last merge"] = now
