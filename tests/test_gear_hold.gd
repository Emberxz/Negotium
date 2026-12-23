extends "res://tests/test_base.gd"
## Balls a Gear is swinging don't count as overflowing, and a held gear waits its turn.


func run_tests() -> void:
	game.start_day(0)
	await physics_frame
	var ball := game.spawn_ball(2, Vector2(360, game.BIN_TOP - 40))
	ball.freeze = true
	for i in 120:
		await physics_frame
	check(not game.run_over, "a held ball above the rim doesn't overflow the bin")
	ball.gear = true
	game.spawn_ball(4, ball.position + Vector2(50, 0)).freeze = true
	await physics_frame
	await physics_frame
	check(game.spinning.is_empty(), "a held gear doesn't start spinning")
