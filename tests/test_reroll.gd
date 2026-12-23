extends "res://tests/test_base.gd"
## Re-rolling a boss Friday's drawer when you own every upgrade still fills it.


func run_tests() -> void:
	game.start_day(4)
	game.upgrades.assign(Catalog.new_items(Catalog.UPGRADES))
	game.output = 100000
	game.end_day()
	await create_timer(1.0).timeout
	game._tap_after_day(game._reroll_rect().get_center())
	check(not game.offers.is_empty(), "the drawer isn't left empty, which stopped the run")
