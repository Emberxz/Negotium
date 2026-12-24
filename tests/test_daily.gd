extends "res://tests/test_base.gd"
## The daily assignment.


func run_tests() -> void:
	var first := _deal("2026-12-23")
	for i in 50:
		randf()  # Whatever drawing or physics use in between.
	check(_deal("2026-12-23") == first, "the same date deals the same bosses, paper, drawer, closet and goal")
	check(_deal("2026-12-24") != first, "another date deals differently")
	Daily.end()

	check(not Daily.used("2026-12-26"), "a new date has a try")
	Daily.begin("2026-12-26")
	check(Daily.used("2026-12-26"), "starting uses it up")
	Daily.record(3, 500)
	check(Daily.result() == "Today: 3 days, 500 points", "the result shows")
	check(not Daily.used("2026-12-27") and Daily.summary("2026-12-27").ends_with("Streak: 1"), "the next date opens it again")
	Daily.begin("2026-12-27")
	Daily.record(1, 80)
	check(Daily.summary("2026-12-27").ends_with("Streak: 2"), "playing the next day grows the streak")
	Daily.begin("2026-12-30")
	check(Daily.summary("2026-12-30").ends_with("Streak: 1"), "a missed day starts it over")
	Daily.end()

	Daily.begin("2027-01-05")
	game.start_run()
	game.output = 100000
	game._lose("The bin overflowed")
	check(Daily.result().begins_with("Today: 0 days"), "the day the bin overflowed isn't cleared")
	Daily.end()

	var highest := Career.highest()
	game.open_title_picker()
	game._tap_title_picker(Game.DAILY_BUTTON.get_center())
	check(Daily.on() and game.title == Career.INTERN and not game.picking_title, "the clipboard starts it, as Intern")
	game.start_day(Game.WEEKS * Game.DAYS.size() - 1)
	game.boss_memo = false
	game.output = 1000000
	game.end_day()
	check(Career.highest() == highest and game.message == "Daily assignment done!", "winning it promotes nobody")
	check(Daily.used() and Daily.result().begins_with("Today: 1 day,"), "and is recorded")
	game.open_title_picker()
	check(not Daily.on(), "back on the clipboard it's a normal game again")
	_tap_daily()
	check(not Daily.on() and game.picking_title, "a second try is refused")
	await _check_waiting()


## A daily left unfinished, then found again on the clipboard after a restart.
func _check_waiting() -> void:
	var today := Time.get_date_string_from_system()
	await _leave_daily(today)
	check(Daily.waiting() == today and Daily.used(), "an unfinished daily waits in the save")
	_tap_daily()
	check(Daily.on() and game.day == 2 and not game.picking_title, "and the button carries on with it")

	await _leave_daily(today)
	game._tap_title_picker(Game.CLOCK_IN.get_center())
	check(game.giving_up != "" and game.picking_title, "starting a normal run over it asks first")
	game._tap_title_picker(Game.LEAVE_STAY.get_center())
	check(game.picking_title and Daily.waiting() == today, "Keep it keeps it")
	game._tap_title_picker(Game.CLOCK_IN.get_center())
	game._tap_title_picker(Game.LEAVE_GO.get_center())
	await process_frame
	check(not Daily.on() and not game.picking_title and Daily.waiting() == "", "Give it up starts the normal run")
	check(Daily.used() and Daily.result() == "Today: 1 day, 90 points", "and the daily counts with its finished days")

	# Past midnight: yesterday's is still waiting, and today's is there to play.
	var yesterday := Time.get_date_string_from_unix_time(int(Time.get_unix_time_from_system()) - 2 * 86400)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Career.save_path))
	await _leave_daily(yesterday)
	check(not Daily.used(), "an older daily leaves today's try alone")
	check(game.run_save.resume() and Daily.date == yesterday, "and can still be finished for its own date")
	await _leave_daily(yesterday)
	_tap_daily()
	check(game.giving_up == "daily", "starting today's over it asks first too")
	game._tap_title_picker(Game.LEAVE_GO.get_center())
	check(Daily.date == today and game.day == 0, "then starts today's")
	Daily.end()

	# A save from before the one try: the date was only written once a run ended.
	await _leave_daily(today)
	var old := ConfigFile.new()
	old.load(Career.save_path)
	old.erase_section(Daily.SECTION)
	old.save(Career.save_path)
	check(Daily.used() and game.run_save.resume() and game.day == 2, "an older save's unfinished daily still loads, and is today's try")
	game._lose("The bin overflowed")
	check(Daily.waiting() == "" and Daily.used(), "and is used up once it ends")
	Daily.end()


## Plays this date's daily to its third morning, then leaves for the clipboard.
func _leave_daily(date: String) -> void:
	Daily.begin(date)
	game.start_run()
	game.stats.days.assign([{score = 90, quota = 50}])
	game.start_day(2)
	await process_frame
	game.open_title_picker()


func _tap_daily() -> void:
	game._tap_title_picker(Game.DAILY_BUTTON.get_center())


## A fingerprint of what a date deals.
func _deal(date: String) -> String:
	Daily.begin(date)
	game.side.offering = true
	game.start_run()
	var seen := [game.week_bosses.map(func(boss): return boss.title), game.side.goal, game.stack.map(func(paper): return paper.number)]
	seen.append(game.make_offers().map(func(item): return item.title))
	game.closet.fill_shelves()
	seen.append(game.closet.stock.map(func(ware): return ware.item.title))
	game.side.offering = false
	return str(seen)
