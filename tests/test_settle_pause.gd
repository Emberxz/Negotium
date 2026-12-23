extends "res://tests/test_base.gd"
## Stepping out to the hallway after the last throw doesn't end the day behind your back.


func run_tests() -> void:
	game.start_day(0)
	game.stack.clear()
	game.papers_left = 1
	game.throw(Vector2(0, -3000))
	await wait_for(func(): return game.flight.is_empty())
	game.open_leave_note()
	await create_timer(game.SECONDS_TO_SETTLE + 1.0).timeout
	check(not game.day_over, "the day waits while the run is paused")
	game.tap_leave_note(game.LEAVE_STAY.get_center())
	await create_timer(game.SECONDS_TO_SETTLE + 2.0).timeout
	check(game.day_over, "and ends once you're back")
