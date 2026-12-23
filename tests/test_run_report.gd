extends "res://tests/test_base.gd"
## The run's counts and the report at the end.


func run_tests() -> void:
	spawn_twins(32)
	await wait_for(func(): return game.stats.merges == 1)
	check(game.stats.biggest == 64 and game.stats.longest_chain == 1, "a merge into 64 counts as the biggest ball")
	game.throw(Vector2(0, -3000))
	check(game.stats.papers == 1, "a thrown paper is counted")
	game.clock_out()
	check(game.stats.days.size() == 1 and game.stats.best_day == "Week 1 Monday", "a finished day is on the graph")
	game.start_day(1)
	game.end_day()
	check(game.stats.days.size() == 2 and game.stats.days[1].score == 0, "so is the day you lost")
	check(game.report.visible and game.message_lost, "losing opens the report")
	game._tap_after_day(RunReport.AGAIN.get_center())
	check(not game.picking_title, "a tap right as the run ends doesn't close it")
	game.report.seconds = 2.0
	game._tap_after_day(Vector2(360, 600))
	check(not game.picking_title, "a tap on the sheet itself does nothing")
	game._tap_after_day(RunReport.AGAIN.get_center())
	check(game.picking_title, "New run opens the job titles")
	game.start_run()
	check(game.stats.papers == 0 and game.stats.days.is_empty(), "a new run counts from zero")
	check(RunReport.commas(1234567) == "1,234,567" and RunReport.commas(999) == "999", "big numbers get commas")
