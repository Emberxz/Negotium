extends "res://tests/test_base.gd"
## The "goes with" hints in the drawer and the closet.


func run_tests() -> void:
	game.desk_items.assign([item("Hole Punch")])
	check(item("Magnifying Glass").goes_with(game.owned_items()) == "goes with Hole Punch", "items of one build go together")
	check(item("Coffee Mug").goes_with(game.owned_items()) == "", "others say nothing")
	check(item("Hole Punch").goes_with(game.owned_items()) == "", "an item doesn't go with itself")
	game.desk_items.clear()
	game.special_papers.assign([item("Receipt")])
	check(item("Penny Jar").goes_with(game.owned_items()) == "goes with Receipt", "special paper counts too")
