extends "res://tests/test_base.gd"
## The cool S draws itself, then stops.


func run_tests() -> void:
	var cool_s: CoolS = game.get_children().filter(func(child): return child is CoolS)[0]
	game.start_day(0)
	check(cool_s.lines_done() == 0.0, "a new day starts with a clean bit of page")
	await wait_for(func(): return not cool_s.is_processing())
	check(cool_s.lines_done() == CoolS.LINES.size(), "every line gets drawn, and then it rests")
