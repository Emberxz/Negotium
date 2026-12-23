extends "res://tests/test_base.gd"
## The big ball build (Paperweight, Trophy) and the many-small build (Rolodex, Abacus).


func run_tests() -> void:
	game.start_day(0)
	for number in [1, 1, 2, 32]:
		game.spawn_ball(number, Vector2(360, 700))
	game.desk_items.assign([item("Paperweight")])
	check(is_equal_approx(game.synergy(), 2.0), "Paperweight: +0.2 per doubling of the biggest ball")
	game.desk_items.assign([item("Rolodex")])
	check(is_equal_approx(game.synergy(), 1.45), "Rolodex: +0.15 per different number")
	game.desk_items.assign([item("Abacus")])
	check(is_equal_approx(game.synergy(), 1.3), "Abacus: +0.1 per 1 and 2")
	game.desk_items.assign([item("Coffee Mug"), item("Abacus")])
	check(is_equal_approx(game.synergy(), 1.95), "adds count before multiplies, whatever the order")

	game.start_day(0)
	game.desk_items.assign([item("Trophy")])
	check(game.synergy() == 1.0, "Trophy does nothing yet")
	spawn_twins(8)
	await wait_for(func(): return game.output > 0)
	check(game.synergy() == 1.75, "making a 16 gives x1.75 Synergy")
	game.start_day(1)
	check(game.synergy() == 1.0, "for that day only")
