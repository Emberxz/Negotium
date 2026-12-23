extends "res://tests/test_base.gd"
## Closing the app on the drawer after "Work overtime" keeps the run.


func run_tests() -> void:
	game.start_day(19)
	game.desk_items.assign([item("Stapler")])
	game.output = 10000000
	game.end_day()
	game.work_overtime()
	check(RunSave.saved().get("day") == 20, "week 5's Monday is saved")
	game.start_run()
	check(game.run_save.resume() and game.day == 20 and game.desk_items[0].title == "Stapler", "and resumes there with your desk")
	await process_frame
	check(game.papers_left == game.stack.size() + 1 and game.papers_left >= game.PAPERS_PER_DAY, "with a fresh day of paper")
