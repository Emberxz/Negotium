extends "res://tests/test_base.gd"
## Bins unlock with awards, are picked in the hallway, and an unknown or locked choice stays mesh.


func run_tests() -> void:
	check(Bins.chosen() == "mesh", "mesh to start with")
	Bins.choose("gold")
	check(Bins.chosen() == "mesh", "a locked bin falls back to mesh")
	for i in 4:
		Collection.unlock(Awards.PREFIX + Awards.LIST[i].id)
	Bins.choose("wicker")
	check(Bins.earned() == 4 and Bins.chosen() == "wicker", "4 awards open the wicker basket")
	Bins.choose("teapot")
	check(Bins.chosen() == "mesh", "an unknown bin falls back to mesh")
	for i in range(4, 7):
		Collection.unlock(Awards.PREFIX + Awards.LIST[i].id)
	game.awards.waiting.clear()
	game.awards._earn(Awards.LIST[7].id)
	check(game.awards.waiting[0].get("heading", "") != "", "the 8th award's slip says there's a new bin")
	var home: Home = load("res://game/home.tscn").instantiate()
	root.add_child(home)
	home.tap(Home.FLOOR_BIN)
	check(home.screen == "bins", "the floor bin opens the picker")
	home.tap(home._bin_card(2).get_center())
	check(Bins.chosen() == "metal", "tapping an unlocked bin picks it")
	home.tap(home._bin_card(4).get_center())
	check(Bins.chosen() == "metal", "tapping a locked one does nothing")
	home.queue_free()
	game.back_to_work()
	check(game.bin_look == "metal", "the run you stepped out of picks up the new bin")
