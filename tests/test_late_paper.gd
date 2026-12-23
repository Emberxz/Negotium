extends "res://tests/test_base.gd"
## A paper still in the air counts: the day waits for it, and nothing lands after the run is lost.


func run_tests() -> void:
	game.start_day(0)
	game.stack.clear()
	game.papers_left = 1
	game.throw(Vector2(0, -3000))
	await wait_for(func(): return game.flight.is_empty())
	await create_timer(game.SECONDS_TO_SETTLE - 0.2).timeout
	game.add_papers(1)  # A Rush Order just before the day ends, thrown right away.
	game.throw(Vector2(0, -3000))
	await create_timer(0.35).timeout
	check(not game.day_over, "the day waits for the paper in the air")
	for i in 4:  # The bin may take a while to settle.
		await wait_for(func(): return game.day_over)
	check(game.flight.is_empty() and game.day_over, "then ends")

	game.start_day(0)
	game.throw(Vector2(0, -3000))
	game._lose("The bin overflowed")
	var before := game.output
	await create_timer(1.0).timeout
	check(game.output == before and game.flight.is_empty(), "nothing lands after the run is over")
