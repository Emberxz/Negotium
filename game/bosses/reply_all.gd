extends Item
## Week 2 boss: every throw also drops a plain 1 into the bin, somewhere along the mouth.


func _init() -> void:
	title = "Reply All"
	kind = "Boss"
	about = "Every throw also drops an extra 1 into the bin"


func on_throw(game: Game) -> void:
	var radius := Ball.radius_for(1)
	var x := randf_range(Game.BIN_TOP_LEFT + radius, Game.BIN_TOP_RIGHT - radius)
	game.spawn_ball(1, Vector2(x, Game.BIN_TOP + radius))
