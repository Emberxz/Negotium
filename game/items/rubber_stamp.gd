extends Item
## Special paper: the first ball it bumps into is stamped "approved", and that ball's next merge scores x3. See Ball.approved.

const REACH := 4.0  # How close counts as landing on a ball. Further than a merge needs, so it stamps a twin before joining it.


func _init() -> void:
	title = "Rubber Stamp"
	kind = "Special paper"
	about = "One paper a day: the ball it lands on scores x3 on its next merge"


func on_physics(game: Game, _delta: float) -> void:
	for stamp in game.get_balls():
		if stamp.special != title:
			continue
		for ball in game.get_balls():
			if ball != stamp and not ball.junk and not ball.gear and not ball.merged and not ball.wild \
					and not ball.approved and game.touching(stamp, ball, REACH):
				ball.approved = true
				game._add_effect("approved!", ball.position - Vector2(0, ball.radius() + 24), Doodle.RED_PEN)  # Clear of its number.
				game.happened.emit("approved", {ball = ball})
				stamp.special = ""
				break
		# Came to rest without touching anything: the ink has dried.
		if stamp.position.y > Game.BIN_BOTTOM - stamp.radius() - 30 and stamp.linear_velocity.length() < 30.0:
			stamp.special = ""
