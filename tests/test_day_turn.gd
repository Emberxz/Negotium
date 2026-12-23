extends "res://tests/test_base.gd"
## The new-day turn: the old sheet and balls fall away without holding the day up.


func run_tests() -> void:
	var turn: DayTurn = game.get_children().filter(func(child): return child is DayTurn)[0]
	game.start_day(0)
	game.spawn_ball(8, Vector2(360, Game.BIN_BOTTOM - 40))
	game.start_day(1)
	check(game.get_balls().is_empty() and game.paper_number != 0, "the new day is ready to play at once")
	check(is_instance_valid(turn.sheet) and is_instance_valid(turn.balls), "the sheet tears off and the old ball drops")
	game.throw(Vector2(0, -3000))
	check(not game.flight.is_empty(), "you can throw while it falls")
	await wait_for(func(): return not is_instance_valid(turn.sheet))
	check(not is_instance_valid(turn.sheet) and not is_instance_valid(turn.balls), "and it cleans up after itself")
