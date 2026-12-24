extends Item
## Special paper: once it's come to rest it hops at its twin, up to 3 times.

const HOPS := 3
const RESTING := 45.0
const HOP := 430.0  # How fast it jumps up.
const AIR_SECONDS := 0.85  # About how long a hop lasts, so it comes down on the twin.
const META := "hops"


func _init() -> void:
	title = "Origami Frog"
	kind = "Special paper"
	about = "One paper a day hops to its match, up to 3 times"
	goal = "projects"


func on_physics(game: Game, _delta: float) -> void:
	for frog in game.get_balls():
		if frog.special != title or frog.freeze or frog.linear_velocity.length() > RESTING or frog.position.y < Game.BIN_TOP + 60:
			continue
		var twins := game.get_balls().filter(func(ball): return ball != frog and game.can_merge(frog, ball))
		if twins.is_empty():
			continue
		twins.sort_custom(func(a, b): return a.position.distance_to(frog.position) < b.position.distance_to(frog.position))
		frog.sleeping = false
		frog.linear_velocity = Vector2((twins[0].position.x - frog.position.x) / AIR_SECONDS, -HOP)
		var hops: int = frog.get_meta(META, 0) + 1
		frog.set_meta(META, hops)
		if hops == HOPS:
			frog.special = ""
