extends "res://tests/test_base.gd"
## A new run starts without the last run's saved papers.


func run_tests() -> void:
	game.carried = 6
	game.start_run()
	check(game.papers_left == game.PAPERS_PER_DAY, "the first Monday has the usual papers")
