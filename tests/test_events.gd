extends "res://tests/test_base.gd"
## The game's `happened` signal, which sound, effects and stats listen to.


func run_tests() -> void:
	var heard := []
	game.happened.connect(func(what, _info): heard.append(what))
	game.start_day(0)
	spawn_twins(32)
	await wait_for(func(): return "chain_over" in heard)
	for what in ["day_start", "merge", "chain_over", "quota_reached"]:
		check(heard.count(what) == 1, "%s is sent once" % what)
	game.throw(Vector2(0, -3000))
	await wait_for(func(): return "land" in heard)
	check("throw" in heard and "land" in heard, "a throw and its landing are sent")
	game.clock_out()
	check("clock_out" in heard and "day_over" in heard, "clocking out ends the day")
	game.output = 0
	game.start_day(1)
	game.end_day()
	check("run_over" in heard, "missing a quota is sent as the run's end")
