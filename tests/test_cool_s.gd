extends "res://tests/test_base.gd"
## The cool S on the hallway wall draws itself, then stops.


func run_tests() -> void:
	var home: Home = load("res://game/home.tscn").instantiate()
	root.add_child(home)
	check(home.cool_s.lines_done() == 0.0, "the wall starts out clean")
	await wait_for(func(): return not home.cool_s.is_processing())
	check(home.cool_s.lines_done() == CoolS.LINES.size(), "every line gets drawn, and then it rests")
	home.queue_free()
