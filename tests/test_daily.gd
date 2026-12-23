extends "res://tests/test_base.gd"
## The daily assignment.


func run_tests() -> void:
	var first := _deal("2026-12-23")
	for i in 50:
		randf()  # Whatever drawing or physics use in between.
	check(_deal("2026-12-23") == first, "the same date deals the same bosses, paper, drawer, closet and goal")
	check(_deal("2026-12-24") != first, "another date deals differently")
	Daily.end()

	Daily.begin("2026-12-23")
	Daily.record(3, 500)
	Daily.record(2, 900)
	check(Daily.summary("2026-12-23") == "today's best: 3 days, 500 points. Streak: 1", "more days beats more points")
	Daily.begin("2026-12-24")
	Daily.record(1, 80)
	check(Daily.summary("2026-12-24").ends_with("Streak: 2"), "playing the next day grows the streak")
	check(Daily.summary("2026-12-25") == "not played today. Streak: 2", "it waits for you today")
	Daily.begin("2026-12-27")
	Daily.record(1, 80)
	check(Daily.summary("2026-12-27").ends_with("Streak: 1"), "a missed day starts it over")
	Daily.end()

	Daily.begin("2027-01-05")
	game.start_run()
	game.output = 100000
	game._lose("The bin overflowed")
	check(Daily.summary("2027-01-05").begins_with("today's best: 0 days"), "the day the bin overflowed isn't cleared")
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
	check(Daily.summary().begins_with("today's best"), "and is recorded")
	game.open_title_picker()
	check(not Daily.on(), "back on the clipboard it's a normal game again")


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
