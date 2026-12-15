extends SceneTree
## Checks the core rules: aiming, merging and scoring like 2048, and the quota deciding the day.
## Run: godot --headless --path . -s tests/test_game.gd

var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var game: Node2D = load("res://game/main.tscn").instantiate()
	root.add_child(game)
	await process_frame

	# Where a throw is aimed decides whether it goes in.
	var rim_middle := Vector2(360, game.BIN_TOP)
	_check(game.landing_result(rim_middle) == "in", "a throw aimed at the rim goes in")
	_check(game.landing_result(rim_middle + Vector2(0, 300)) == "in", "a fairly weak throw still goes in")
	_check(game.landing_result(rim_middle + Vector2(0, 500)) == "Short!", "a really weak throw falls short")
	_check(game.landing_result(rim_middle - Vector2(0, 2000)) == "in", "you can't throw too hard")
	_check(game.landing_result(Vector2(650, game.BIN_TOP)) == "in", "a throw a little past the side still goes in")
	_check(game.wall_hit(Vector2(650, game.BIN_TOP)).x < game.BIN_TOP_RIGHT, "and it's pulled back inside the mouth")
	_check(game.landing_result(Vector2(700, game.BIN_TOP)) == "Wide!", "a throw off to the side is wide")
	var harder := rim_middle - Vector2(0, 50)
	_check(game.throw_power(harder) > game.throw_power(rim_middle), "a harder throw hits the back wall harder")
	_check(game.wall_hit(harder).y < game.wall_hit(rim_middle).y, "a harder throw hits higher on the back wall")

	# A swipe that bows right curves the paper right.
	var straight_swipe := PackedVector2Array([Vector2(360, 1100), Vector2(360, 1000), Vector2(360, 900)])
	var bowed_swipe := PackedVector2Array([Vector2(360, 1100), Vector2(400, 1000), Vector2(360, 900)])
	_check(game.bend_of(straight_swipe) == 0.0, "a straight swipe has no bend")
	_check(game.bend_of(bowed_swipe) > 0.0, "a swipe bowed to the right bends right")
	game.throw((rim_middle - game.THROW_SPOT) / game.AIM_SCALE, 30.0)
	_check(game.flight.aim.x > rim_middle.x, "a bent throw lands to the side it bent")
	await create_timer(game.FLIGHT_SECONDS + 0.2).timeout
	game.start_day(0)
	await process_frame

	# A real throw at the rim lands in the bin as a ball and scores the paper's number.
	var thrown_number: int = game.paper_number
	game.throw((rim_middle - game.THROW_SPOT) / game.AIM_SCALE)
	await create_timer(game.FLIGHT_SECONDS + 0.2).timeout
	_check(game.get_balls().size() == 1, "a good throw puts a ball in the bin")
	_check(game.output == thrown_number, "a paper that goes in scores its number")

	# Two 2s side by side on the bin floor should become one 4 worth 4 points.
	game.start_day(0)
	await process_frame
	var floor_y: float = game.BIN_BOTTOM - 40
	game.spawn_ball(2, Vector2(336, floor_y))
	game.spawn_ball(2, Vector2(384, floor_y))
	for i in 60:
		await physics_frame
	var balls: Array = game.get_balls()
	_check(balls.size() == 1 and balls[0].number == 4, "two 2s merge into one 4")
	_check(game.output == 4, "a merge into 4 scores 4")

	# A 1 dropped hard onto a 1 that has settled (and fallen asleep) must merge, not bounce off.
	game.start_day(0)
	await process_frame
	game.spawn_ball(1, Vector2(360, floor_y))
	await create_timer(2.5).timeout
	var dropped: Ball = game.spawn_ball(1, Vector2(360, game.BIN_TOP + 30))
	dropped.linear_velocity = Vector2(0, game.HARDEST_DROP)
	await create_timer(1.0).timeout
	balls = game.get_balls()
	_check(balls.size() == 1 and balls[0].number == 2, "a paper dropped hard onto a matching one merges")

	# A 1 that only grazes the edge of another 1 on the way down must merge too.
	game.start_day(0)
	await process_frame
	game.spawn_ball(1, Vector2(360, floor_y))
	await create_timer(0.5).timeout
	var grazing: Ball = game.spawn_ball(1, Vector2(360 + 2 * Ball.radius_for(1), game.BIN_TOP + 30))
	grazing.linear_velocity = Vector2(0, 500)
	for i in 300:  # Up to 5 seconds, since a graze can bounce it away before it rolls back in.
		await physics_frame
		if game.get_balls().size() == 1:
			break
	balls = game.get_balls()
	_check(balls.size() == 1 and balls[0].number == 2, "a paper that grazes a matching one merges")

	# Meeting Monday's quota moves on to Tuesday; missing it ends the run.
	game.output = game.DAILY_QUOTAS[0]
	game.end_day()
	_check(not game.run_over and game.message_hint.contains("Tuesday"), "meeting the quota moves to the next day")
	game.start_day(0)
	game.output = game.DAILY_QUOTAS[0] - 1
	game.end_day()
	_check(game.run_over, "missing the quota ends the run")

	print("ALL PASSED" if failures == 0 else "%d FAILED" % failures)
	quit(failures)


func _check(passed: bool, rule: String) -> void:
	print("%s  %s" % ["PASS" if passed else "FAIL", rule])
	if not passed:
		failures += 1
