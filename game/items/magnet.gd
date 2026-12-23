extends Item
## Balls with the same number pull toward each other.

const RANGE := 220.0  # How close two matching balls have to be to feel the pull.
const PULL := 900.0  # How hard they pull, scaled by each ball's weight.


func _init() -> void:
	title = "Magnet"
	tags = ["chains"]
	kind = "Desk item"
	about = "Matching numbers pull toward each other"


func on_physics(game: Game, _delta: float) -> void:
	var balls := game.get_balls()
	for i in balls.size():
		for j in range(i + 1, balls.size()):
			var a: Ball = balls[i]
			var b: Ball = balls[j]
			var between := b.position - a.position
			# Only pairs that can merge, or the others would push at each other all day.
			if a.number == b.number and game.can_merge(a, b) and between.length() < RANGE:
				a.sleeping = false
				b.sleeping = false
				a.apply_central_force(between.normalized() * PULL * a.mass)
				b.apply_central_force(-between.normalized() * PULL * b.mass)
