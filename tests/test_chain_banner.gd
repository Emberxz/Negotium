extends "res://tests/test_base.gd"
## A long chain says what it added up to when it ends.


func run_tests() -> void:
	var juice: Juice = game.get_children().filter(func(child): return child is Juice)[0]
	game.start_day(0)
	await process_frame
	await process_frame
	var before := game.output
	for i in 5:  # Five quick merges, one after another.
		var merges := game.stats.merges
		spawn_twins(2)
		await wait_for(func(): return game.stats.merges > merges)
		for ball in game.get_balls():
			ball.queue_free()
		await process_frame
	var added := game.output - before
	await wait_for(func(): return not juice.total.is_empty())
	check(juice.total.times == 5 and juice.total.points == added, "a chain of 5 says its total: %s, expected +%d" % [juice.total, added])
	check(ChainBanner.SPOT.x + ChainBanner.burst_size(99) <= Game.BIN_TOP_LEFT + 15, "the biggest burst stays off the bin")
