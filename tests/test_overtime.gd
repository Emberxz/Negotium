extends "res://tests/test_base.gd"
## Overtime: a won month carries on with rising quotas and two bosses each Friday, until you lose.


func run_tests() -> void:
	game.start_day(19)
	game.boss_memo = false
	game.output = 10000000
	game.end_day()
	await process_frame
	check(game.report.offers_overtime(), "a won month offers Overtime")
	game.report.seconds = 1.0
	game._tap_after_day(RunReport.OVERTIME.get_center())
	check(not game.run_over and not game.offers.is_empty(), "taking it opens the drawer")
	for week in range(4, 16):
		check(game.quota(week * 5) > game.quota(week * 5 - 5), "week %d's quota is higher" % (week + 1))
		var pair: DoubleBoss = game.friday_boss(week)
		check(pair.bosses[0].title != pair.bosses[1].title, "%s are two different bosses" % pair.title)
	check(game.quota(499) > 0 and game.quota(499) <= game.MOST_QUOTA * 4, "a very long Overtime doesn't overflow")
	for index in [20, 24, 29, 44, 99]:
		game.start_day(index)
		await physics_frame
		await physics_frame
	check(game.boss is DoubleBoss and game.friday_boss(19) == game.boss, "an Overtime Friday has both")
	game.start_day(32)
	await process_frame
	check(RunSave.saved().day == 32, "an Overtime morning is saved")
	game.end_day()
	check(game.run_over and Career.best_overtime() == 2, "losing records 2 whole weeks")
	check(not game.report.offers_overtime(), "with nothing more to offer")
	check(RunReport.short(999999) == "999999" and RunReport.short(1250000) == "1.25M" and RunReport.short(3100000000) == "3.1B",
			"big scores are shortened")

	var bosses := Catalog.new_items(Catalog.BOSSES)
	for first in bosses:  # Every pair of rules works together.
		for second in bosses:
			if first != second:
				game.start_day(21)
				game.boss = DoubleBoss.new(first, second)
				game.boss.on_day_start(game)
				game.boss.on_throw(game)
				spawn_twins(2)
				await physics_frame
				await physics_frame
	check(true, "every pair of bosses runs")
