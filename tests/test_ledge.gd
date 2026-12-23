extends "res://tests/test_base.gd"
## A ball that spills over the rim doesn't sit beside the bin for the rest of the day.


func run_tests() -> void:
	game.start_day(0)
	await physics_frame
	var spilled := game.spawn_ball(2, Vector2(160, Game.BIN_BOTTOM - 40))
	var kept := game.spawn_ball(4, Vector2(Game.BIN_BOTTOM_LEFT + 35, Game.BIN_BOTTOM - 40))
	for i in 90:
		await physics_frame
	check(not is_instance_valid(spilled), "the spilled ball is gone")
	check(is_instance_valid(kept), "one in the corner of the bin stays")
