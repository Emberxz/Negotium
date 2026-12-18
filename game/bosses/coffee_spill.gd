extends Item
## Friday boss: coffee in the bin makes everything sticky, so balls stay where they land instead of rolling together.

const STICKY := 30.0  # Spin damping: high enough that a ball barely rolls.


func _init() -> void:
	title = "Coffee Spill"
	kind = "Boss"
	about = "The bin is sticky, so balls don't roll"


func on_physics(game: Game, _delta: float) -> void:
	for ball in game.get_balls():
		ball.physics_material_override.friction = 1.0
		ball.physics_material_override.bounce = 0.0
		ball.angular_damp = STICKY
