extends "res://tests/test_base.gd"
## The paper clip build: Piggy Bank, Penny Jar and Receipt.


func run_tests() -> void:
	game.desk_items.assign([item("Piggy Bank")])
	game.start_day(0)
	check(game.clips == 2, "Piggy Bank gives 2 clips a day")
	game.desk_items.assign([item("Penny Jar")])
	game.clips = 10
	check(is_equal_approx(game.synergy(), 1.5), "Penny Jar: +0.05 Synergy per clip")

	game.desk_items.clear()
	game.special_papers.assign([item("Receipt")])
	game.start_day(0)
	spawn_twins(2)
	var balls: Array = game.get_balls()
	balls[0].special = "Receipt"
	await wait_for(func(): return game.output > 0)
	check(game.clips == 12, "a Receipt gives 2 clips when it merges")
	spawn_twins(8)
	await wait_for(func(): return game.output > 4)
	check(game.clips == 12, "other merges don't")
