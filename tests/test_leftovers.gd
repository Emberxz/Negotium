extends "res://tests/test_base.gd"
## A swipe or a chain cut off by the day ending doesn't carry on afterwards.


func run_tests() -> void:
	game.start_day(0)
	game.swiping = true
	game.start_day(0)
	check(not game.swiping, "a new day forgets a half-done swipe")
	game.chain = 3
	game.tallies.clear()
	game.effects.clear()
	game.day_over = true
	check(not game._overlay_moving(), "a chain left when the day ends stops redrawing the screen")
