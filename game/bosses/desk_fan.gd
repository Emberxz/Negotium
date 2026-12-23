extends Item
## Friday boss: a fan blows every throw sideways, the same way all day. Aim into the wind.

const STRENGTH := 90.0  # How far each throw is pushed, in pixels.
var blowing := 0.0


func _init() -> void:
	title = "Desk Fan"
	kind = "Boss"
	about = "Wind blows every throw to one side"


func on_day_start(game: Game) -> void:
	Daily.seed_for("fan", game.day)
	blowing = STRENGTH * [-1, 1].pick_random()


func wind() -> float:
	return blowing
