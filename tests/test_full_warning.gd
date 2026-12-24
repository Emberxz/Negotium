extends "res://tests/test_base.gd"
## The red pen warning when the bin is nearly full.


func run_tests() -> void:
	var warning: FullWarning = game.get_children().filter(func(child): return child is FullWarning)[0]
	game.start_day(0)
	game.spawn_ball(8, Vector2(360, Game.BIN_BOTTOM - 40)).freeze = true
	check(not warning.nearly_full(), "a ball at the bottom is no worry")
	game.spawn_ball(4, Vector2(300, Game.BIN_TOP + 30)).freeze = true
	await wait_for(func(): return warning.visible)
	check(warning.visible, "a ball resting near the rim brings out the red pen")
	game.day_over = true
	check(not warning.nearly_full(), "but not once the day is over")
