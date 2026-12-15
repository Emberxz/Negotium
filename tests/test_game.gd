extends SceneTree
## Checks the core rules: matching balls merge and score like 2048, and the quota decides the day.
## Run: godot --headless --path . -s tests/test_game.gd

var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var game: Node2D = load("res://game/main.tscn").instantiate()
	root.add_child(game)
	await process_frame

	# Two 2s dropped side by side in the bin should become one 4 worth 4 points.
	game.spawn_ball(2, Vector2(942, 600))
	game.spawn_ball(2, Vector2(978, 600))
	for i in 60:
		await physics_frame
	var thrown: Array = game.get_balls().filter(func(ball): return not ball.freeze)
	_check(thrown.size() == 1 and thrown[0].number == 4, "two 2s merge into one 4")
	_check(game.output == 4, "a merge into 4 scores 4")

	# Meeting Monday's quota moves on to Tuesday; missing it ends the run.
	game.output = game.DAILY_QUOTAS[0]
	game.end_day()
	_check(not game.run_over and game.message.contains("Tuesday"), "meeting the quota moves to the next day")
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
