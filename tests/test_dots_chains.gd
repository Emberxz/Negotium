extends "res://tests/test_base.gd"
## The dot build (Magnifying Glass, Paper Shredder) and the chain build (Metronome, Stress Ball).


func run_tests() -> void:
	game.start_day(0)
	var dot: Ball = game.spawn_dot(360)
	dot.number = 2
	check(game.merge_points(dot) == 1, "a dot merge scores a tenth")
	game.desk_items.assign([item("Magnifying Glass")])
	check(game.merge_points(dot) == 12, "Magnifying Glass: full number +10")

	var before := game.output
	game._spread({number = 1, special = "Confetti"})
	check(game.output - before == Game.SPREAD_PAPERS["Confetti"], "the Glass pays for dot merges, not dots landing")

	game.start_day(0)
	game.desk_items.assign([item("Paper Shredder")])
	spawn_twins(4)
	await wait_for(func(): return game.get_balls().size() == 3)
	check(game.get_balls().filter(func(ball): return ball.dot).size() == 2, "Paper Shredder drops 2 dots on an 8")

	game.desk_items.assign([item("Metronome")])
	game.start_day(0)
	spawn_twins(2)
	await wait_for(func(): return game.output > 0)
	check(game.output == 8 and game.chain_times() == 2, "Metronome: a lone merge scores x2")

	game.desk_items.assign([item("Stress Ball")])
	game.start_day(0)
	game.chain = 2
	game.chain_left = 1.0
	spawn_twins(2)
	await wait_for(func(): return game.chain == 3)
	check(is_equal_approx(game.synergy(), 1.3), "Stress Ball: a chain of 3 adds 0.3 Synergy")
