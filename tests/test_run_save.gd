extends "res://tests/test_base.gd"
## A run saved in the morning comes back the same, and a bad save is ignored.


func run_tests() -> void:
	game.title = Career.TEMP
	game.start_run()
	game.desk_items.assign([item("Houseplant"), item("Stapler")])
	game.desk_items[0].days = 4
	game.memos.assign([item("Shred")])
	game.special_papers.assign([item("Gear")])
	var course := item("Filing 101")
	course.level = 3
	game.courses.assign([course])
	var parachute := item("Golden Parachute")
	parachute.used = true
	game.upgrades.assign([parachute])
	game.clips = 17
	game.carried = 2
	game.office.used = ["cake"]
	game.office.pending = {synergy = 1.0, papers = -2, note = "Cake"}
	game.stats.merges = 40
	game.awards.earned_this_run.assign(["First day"])
	game.start_day(6)
	await process_frame
	var before := _snapshot()

	game.start_run()  # Something else entirely, behind the clipboard.
	game.open_title_picker()
	await process_frame
	check(RunSave.saved().day == 6, "the run behind the clipboard doesn't replace the save")
	game.title = 0
	check(game.run_save.resume(), "the run resumes")
	await process_frame
	var after := _snapshot()
	for key in before:
		check(before[key] == after[key], "%s comes back: %s" % [key, after[key]])

	game._lose("The bin overflowed")
	check(RunSave.saved().is_empty(), "a lost run is forgotten")
	for bad in ["not a dictionary", {day = 9999}, {day = "Monday"}]:
		var file := ConfigFile.new()
		file.set_value("run", "version", 1)
		file.set_value("run", "state", bad)
		file.save(Career.save_path)
		check(not game.run_save.resume(), "a broken save is ignored: %s" % bad)
	var odd := ConfigFile.new()
	odd.set_value("run", "version", 1)
	odd.set_value("run", "state", {day = 2, desk = [{title = "Fax Machine"}, 7, {title = "Stapler", state = {level = "x"}}], stack = [3]})
	odd.save(Career.save_path)
	check(game.run_save.resume() and game.day == 2 and game.desk_items.size() == 1 and game.desk_items[0].level == 1,
			"unknown items and wrong values are skipped, and missing keys get defaults")

	Daily.begin("2026-12-23")
	game.side.offering = true
	game.start_run()
	game.start_day(5)
	await process_frame
	game.side.progress = 1  # Made after the morning, so it isn't saved.
	var goal := game.side.goal
	var dealt := game.stack.duplicate(true)
	var counts := Daily.counts.duplicate()
	Daily.end()
	game.start_run()
	check(game.run_save.resume() and Daily.date == "2026-12-23" and Daily.counts == counts and game.stack == dealt,
			"a daily run comes back as the same daily, with the same papers")
	check(goal != "" and game.side.goal == goal and game.side.progress == 0, "the week's side project comes back as it was that morning")
	Daily.end()


func _snapshot() -> Dictionary:
	var seen := {day = game.day, title = game.title, clips = game.clips, plant = game.desk_items[0].days,
			desk = game.desk_items.map(func(each): return each.title), memos = game.memos.size(),
			special = game.special_papers.size(), level = game.courses[0].level, used = game.upgrades[0].used,
			fridays = game.week_bosses.map(func(each): return each.title),
			wednesdays = game.wednesday_bosses.map(func(each): return each.title),
			synergy = game.synergy_today, events = game.office.used, today = game.office.today,
			merges = game.stats.merges, awards = game.awards.earned_this_run, stack = game.stack,
			hand = game.paper_number, papers = game.papers_left, pairs = game.working_pairs().size()}
	return seen.duplicate(true)
