extends Item
## Special paper: the first ball it bumps into goes up a step. See Game.promote.

const REACH := 4.0  # How close counts as landing on a ball.


func _init() -> void:
	title = "Rubber Stamp"
	tags = ["big"]
	kind = "Special paper"
	about = "One paper a day: the ball it lands on goes up a step"


func on_physics(game: Game, _delta: float) -> void:
	for stamp in game.get_balls():
		if stamp.special != title:
			continue
		for ball in game.get_balls():
			# A matching number is left alone, since those two are about to merge anyway.
			if ball != stamp and not ball.junk and not ball.gear and not ball.merged and not ball.wild \
					and ball.number != stamp.number and game.touching(stamp, ball, REACH):
				game._add_effect("stamped!", ball.position, Doodle.RED_PEN)
				game.promote(ball)
				stamp.special = ""
				break
		# Came to rest without touching anything: the ink has dried.
		if stamp.position.y > Game.BIN_BOTTOM - stamp.radius() - 30 and stamp.linear_velocity.length() < 30.0:
			stamp.special = ""
