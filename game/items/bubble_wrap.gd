extends Item
## Special paper: pops once when it lands on something, giving the balls around it a single push outward.

const REACH := 170.0
const PUSH := 420.0  # Speed added to each ball, once.


func _init() -> void:
	title = "Bubble Wrap"
	kind = "Special paper"
	about = "One paper a day pops when it lands, pushing balls away"


func on_physics(game: Game, _delta: float) -> void:
	for wrap in game.get_balls():
		if wrap.special != title:
			continue
		var balls := game.get_balls().filter(func(ball): return ball != wrap and not ball.freeze)
		var landed: bool = wrap.position.y > Game.BIN_BOTTOM - wrap.radius() - 6 \
				or balls.any(func(ball): return game.touching(wrap, ball, 4.0))
		if not landed:
			continue
		for ball in balls:
			var away: Vector2 = ball.position - wrap.position
			if away.length() < REACH:
				ball.sleeping = false
				ball.linear_velocity += away.normalized() * PUSH
		game._add_effect("pop!", wrap.position, Doodle.INK)
		wrap.special = ""
