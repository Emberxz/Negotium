extends "res://tests/test_base.gd"
## Beating a Friday boss brings their memo back, without holding anything up.


func run_tests() -> void:
	var moment: BossBeaten = game.get_children().filter(func(child): return child is BossBeaten)[0]
	game.start_day(4)
	game.boss_memo = false
	game.output = game.quota(4)
	game.end_day()
	check(is_instance_valid(moment.card), "the beaten boss comes back")
	check(not game.offers.is_empty(), "the drawer opens at the same time")
	game.start_day(5)
	check(not is_instance_valid(moment.card), "and it's gone as soon as the next day starts")
	game.output = game.quota(5)
	game.end_day()
	check(not is_instance_valid(moment.card), "an ordinary day has no such moment")
