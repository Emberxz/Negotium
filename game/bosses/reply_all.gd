extends Item
## Friday boss: every throw also drops a 1 into the bin, as big as a 16, so it crowds the bin.
## It only merges with your own 1s, not with another big 1.

const SIZE := 16  # The dropped 1 takes up as much room as a 16.


func _init() -> void:
	title = "Reply All"
	kind = "Boss"
	about = "Every throw also drops a big 1 into the bin"


func on_throw(game: Game) -> void:
	var radius := Ball.radius_for(SIZE)
	var x := randf_range(game.mouth_left() + radius, game.mouth_right() - radius)
	game.spawn_ball(1, Vector2(x, Game.BIN_TOP + radius), SIZE)
