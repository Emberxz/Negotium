extends "res://tests/test_base.gd"
## Copy Machine copies the paper as it is: blank, glitter, gear or a tiny dot.


func run_tests() -> void:
	for trait_name in ["blank", "glitter", "gear", "dot"]:
		game.start_day(0)
		await physics_frame
		var machine := item("Copy Machine")
		for i in 3:
			machine.count_today("papers")
		var ball := game.spawn_ball(1, Vector2(250, 700), 0, trait_name == "dot")
		if trait_name != "dot":
			ball.set(trait_name, true)
		var before := game.output
		machine.on_land(game, ball)
		var copy: Ball = game.get_balls()[-1]
		check(copy != ball and copy.get(trait_name), "a %s paper's copy is %s too" % [trait_name, trait_name])
		check(game.output - before == (0 if trait_name == "blank" else 1), "and scores like it")
