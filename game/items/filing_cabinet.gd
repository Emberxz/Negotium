extends Item
## Files your biggest ball overnight. It's back in tomorrow's bin at half its number.

const BIGGEST := 64  # A bigger one doesn't fit in the drawer.
var filed := 0  # What's waiting for tomorrow. 0 for nothing.


func _init() -> void:
	title = "Filing Cabinet"
	kind = "Desk item"
	about = "Tomorrow starts with your biggest ball in the bin, at half its number (64 at most)"
	goal = "ball_256"


func on_day_end(game: Game) -> void:
	filed = 0
	for ball in game.get_balls():
		if not ball.junk and not ball.dot:
			filed = maxi(filed, mini(ball.number / 2, BIGGEST))


func on_day_start(game: Game) -> void:
	if filed > 0:
		game.spawn_ball(filed, Vector2(360, Game.BIN_BOTTOM - Ball.radius_for(filed) - 10))
	filed = 0
