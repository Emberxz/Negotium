extends "res://tests/test_base.gd"
## First-run tips: each shows once, at the right moment, and is remembered.


func run_tests() -> void:
	var tips: Tips = game.get_children().filter(func(child): return child is Tips)[0]
	await wait_for(func(): return tips.showing == "throw")
	check(tips.showing == "throw", "the first tip says to flick")
	for i in 600:
		await physics_frame
	check(tips.showing == "throw", "and waits for your first throw")
	game.throw(Vector2(0, -3000))
	await wait_for(func(): return tips.showing != "throw")
	check(tips.showing != "throw", "then goes away")
	await wait_for(func(): return game.paper_number != 0)  # The first paper is still in the air.
	game.throw(Vector2(0, -3000))
	await wait_for(func(): return tips.showing in ["merge", "chain"])
	check(tips.showing in ["merge", "chain"], "merging is explained once papers land")

	var again := Tips.new()
	game.add_child(again)
	check("throw" in again.seen, "a tip you've seen is remembered")
	Career.promote_from(0)
	var veteran := Tips.new()
	game.add_child(veteran)
	check(Tips.TIPS.keys().all(func(id): return id in veteran.seen), "a promoted player gets no tips")
