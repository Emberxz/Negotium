extends "res://tests/test_base.gd"
## The fire alarm: a reset forgets everything you earned or started, and nothing else.


func run_tests() -> void:
	var today := Time.get_date_string_from_system()
	Settings.set_on("music", false)
	Career.promote_from(5)
	Career.promote_from(2, "Freelance")
	Career.remember_title(6)
	Career.record_overtime(3)
	for award in Awards.LIST:
		Collection.unlock(Awards.PREFIX + award.id)
	Bins.choose("gold")
	var seen := ConfigFile.new()
	seen.load(Career.save_path)
	seen.set_value(Tips.SECTION, "seen", ["throw"])
	seen.save(Career.save_path)
	Daily.begin(today)
	game.start_run()
	game.stats.days.assign([{score = 90, quota = 50}])
	game.start_day(2)
	await process_frame
	check(Daily.waiting() == today and Bins.chosen() == "gold" and Career.last_title() == 6, "there's plenty to forget")

	game.boss_memo = false
	game.open_leave_note()
	game.tap_leave_note(game.LEAVE_GO.get_center())
	var home: Home = game.hallway.get_child(0)
	home.screen = "settings"
	home.tap(home.FIRE_ALARM.get_center())
	home.tap(home.CONFIRM_YES.get_center())
	check(RunSave.saved().is_empty() and home._waiting_run().is_empty(), "no run is waiting")
	check(not home.back_to_run.is_valid(), "and the door doesn't lead back to the one you stepped out of")
	check(Career.best() == 0 and Career.last_title() == 0 and Career.best_overtime() == 0, "you're an Intern with no Overtime")
	check(Collection.unlocked().is_empty() and Bins.chosen() == "mesh", "finds, awards and the bin are gone")
	var save := ConfigFile.new()
	save.load(Career.save_path)
	check(Array(save.get_sections()).all(func(section): return section in [Settings.SECTION, Daily.SECTION]), "only the switches and the daily are left")
	check(not Settings.is_on("music") and Settings.is_on("sound"), "the switches stay as they were")
	check(Daily.used() and Daily.waiting() == "" and Daily.result() == "Today: 1 day, 90 points", "today's daily counts as played, with its finished day")
	game.back_to_work()

	Daily.end()
	Settings.reset_save()
	check(Daily.used(), "resetting again doesn't open it")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Career.save_path))
	Settings.reset_save()
	check(not Daily.used(), "a save with no daily keeps today's try")
