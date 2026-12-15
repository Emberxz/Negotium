extends SceneTree
## Checks the core rules: aiming, merging and scoring like 2048, the quota deciding the day,
## the drawer's offers, and what every item does.
## Run: godot --headless --path . -s tests/test_game.gd

var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var game: Node2D = load("res://game/main.tscn").instantiate()
	root.add_child(game)
	await process_frame

	# Where a throw is aimed decides whether it goes in.
	var rim_middle := Vector2(360, game.BIN_TOP)
	_check(game.landing_result(rim_middle) == "in", "a throw aimed at the rim goes in")
	_check(game.landing_result(rim_middle + Vector2(0, 300)) == "in", "a fairly weak throw still goes in")
	_check(game.landing_result(rim_middle + Vector2(0, 500)) == "Short!", "a really weak throw falls short")
	_check(game.landing_result(rim_middle - Vector2(0, 2000)) == "in", "you can't throw too hard")
	_check(game.landing_result(Vector2(650, game.BIN_TOP)) == "in", "a throw a little past the side still goes in")
	_check(game.wall_hit(Vector2(650, game.BIN_TOP)).x < game.BIN_TOP_RIGHT, "and it's pulled back inside the mouth")
	_check(game.landing_result(Vector2(700, game.BIN_TOP)) == "Wide!", "a throw off to the side is wide")
	var harder := rim_middle - Vector2(0, 50)
	_check(game.throw_power(harder) > game.throw_power(rim_middle), "a harder throw hits the back wall harder")
	_check(game.wall_hit(harder).y < game.wall_hit(rim_middle).y, "a harder throw hits higher on the back wall")

	# A swipe that bows right curves the paper right.
	var straight_swipe := PackedVector2Array([Vector2(360, 1100), Vector2(360, 1000), Vector2(360, 900)])
	var bowed_swipe := PackedVector2Array([Vector2(360, 1100), Vector2(400, 1000), Vector2(360, 900)])
	_check(game.bend_of(straight_swipe) == 0.0, "a straight swipe has no bend")
	_check(game.bend_of(bowed_swipe) > 0.0, "a swipe bowed to the right bends right")
	game.throw((rim_middle - game.THROW_SPOT) / game.AIM_SCALE, 30.0)
	_check(game.flight.aim.x > rim_middle.x, "a bent throw lands to the side it bent")
	await create_timer(game.FLIGHT_SECONDS + 0.2).timeout
	game.start_day(0)
	await process_frame

	# A real throw at the rim lands in the bin as a ball and scores the paper's number.
	var thrown_number: int = game.paper_number
	game.throw((rim_middle - game.THROW_SPOT) / game.AIM_SCALE)
	await create_timer(game.FLIGHT_SECONDS + 0.2).timeout
	_check(game.get_balls().size() == 1, "a good throw puts a ball in the bin")
	_check(game.output == thrown_number, "a paper that goes in scores its number")

	# Two 2s side by side on the bin floor should become one 4 worth 4 points.
	game.start_day(0)
	await process_frame
	var floor_y: float = game.BIN_BOTTOM - 40
	game.spawn_ball(2, Vector2(336, floor_y))
	game.spawn_ball(2, Vector2(384, floor_y))
	for i in 60:
		await physics_frame
	var balls: Array = game.get_balls()
	_check(balls.size() == 1 and balls[0].number == 4, "two 2s merge into one 4")
	_check(game.output == 4, "a merge into 4 scores 4")

	# A 1 dropped hard onto a 1 that has settled (and fallen asleep) must merge, not bounce off.
	game.start_day(0)
	await process_frame
	game.spawn_ball(1, Vector2(360, floor_y))
	await create_timer(2.5).timeout
	var dropped: Ball = game.spawn_ball(1, Vector2(360, game.BIN_TOP + 30))
	dropped.linear_velocity = Vector2(0, game.HARDEST_DROP)
	await create_timer(1.0).timeout
	balls = game.get_balls()
	_check(balls.size() == 1 and balls[0].number == 2, "a paper dropped hard onto a matching one merges")

	# A 1 that only grazes the edge of another 1 on the way down must merge too.
	game.start_day(0)
	await process_frame
	game.spawn_ball(1, Vector2(360, floor_y))
	await create_timer(0.5).timeout
	var grazing: Ball = game.spawn_ball(1, Vector2(360 + 2 * Ball.radius_for(1), game.BIN_TOP + 30))
	grazing.linear_velocity = Vector2(0, 500)
	for i in 300:  # Up to 5 seconds, since a graze can bounce it away before it rolls back in.
		await physics_frame
		if game.get_balls().size() == 1:
			break
	balls = game.get_balls()
	_check(balls.size() == 1 and balls[0].number == 2, "a paper that grazes a matching one merges")

	# Meeting Monday's quota opens the drawer; missing it ends the run.
	game.start_day(0)
	game.output = game.DAILY_QUOTAS[0]
	game.end_day()
	_check(not game.run_over and game.offers.size() == 3, "meeting the quota opens the drawer with 3 offers")
	game.start_day(0)
	game.output = game.DAILY_QUOTAS[0] - 1
	game.end_day()
	_check(game.run_over, "missing the quota ends the run")

	# The drawer mixes kinds, and never offers a desk item you own or one you have no room for.
	game.start_run()
	game.take(_item("Coffee Mug"))
	var mixed := true
	var repeats := false
	for i in 200:
		var kinds: Array = game.make_offers().map(func(item): return item.kind)
		mixed = mixed and kinds.count(kinds[0]) < 3
		repeats = repeats or game.make_offers().any(func(item): return item.title == "Coffee Mug")
	_check(mixed, "the drawer never offers 3 of the same kind")
	_check(not repeats, "the drawer never offers a desk item you already have")
	for title in ["Stapler", "Houseplant", "Magnet", "Org Chart"]:
		game.take(_item(title))
	var any_desk_item := false
	for i in 100:
		any_desk_item = any_desk_item or game.make_offers().any(func(item): return item.kind == "Desk item")
	_check(not any_desk_item, "a full desk gets no desk item offers")

	# Taking a course you already have raises its level.
	game.start_run()
	var course := _item("Filing 101")
	game.take(course)
	var offered_again := false
	for i in 100:
		offered_again = offered_again or course in game.make_offers()
	game.take(course)
	_check(offered_again and course.level == 2, "taking a course again raises its level")

	# Synergy multiplies Output, and the quota checks the result.
	game.start_run()
	game.take(_item("Coffee Mug"))
	game.output = 20
	_check(game.final_score() == 30, "Coffee Mug: 20 Output x 1.5 Synergy scores 30")
	game.end_day()
	_check(not game.run_over, "the quota checks Output x Synergy")

	var plant := _item("Houseplant")
	game.start_run()
	game.take(plant)
	game.start_day(1)
	game.start_day(2)
	_check(is_equal_approx(game.synergy(), 1.5), "Houseplant grows +0.25 Synergy a day")

	# Stapler and Filing 101 both add to a merge into 2.
	game.start_run()
	game.take(_item("Stapler"))
	game.take(_item("Filing 101"))
	game.spawn_ball(1, Vector2(336, floor_y))
	game.spawn_ball(1, Vector2(384, floor_y))
	await _wait_for(func(): return game.get_balls().size() == 1)
	_check(game.output == 2 + 5 + 2, "Stapler and Filing 101 add to a merge")

	# A wild sticky note merges with any number.
	game.start_run()
	game.spawn_ball(4, Vector2(330, floor_y))
	var wild_ball: Ball = game.spawn_ball(1, Vector2(390, floor_y))
	wild_ball.wild = true
	await _wait_for(func(): return game.get_balls().size() == 1)
	balls = game.get_balls()
	_check(balls.size() == 1 and balls[0].number == 8, "a wild sticky note turns a 4 into an 8")

	# Org Chart: three 2s touching become an 8.
	game.start_run()
	game.take(_item("Org Chart"))
	for i in 3:
		game.spawn_ball(2, Vector2(306 + i * 2 * Ball.radius_for(2), floor_y - 20))  # In a touching row.
	await _wait_for(func(): return game.get_balls().size() == 1)
	balls = game.get_balls()
	_check(balls.size() == 1 and balls[0].number == 8, "Org Chart turns three 2s into an 8")

	# Magnet pulls two floating 1s together. Without it they stay apart.
	for with_magnet in [false, true]:
		game.start_run()
		if with_magnet:
			game.take(_item("Magnet"))
		for x in [260, 460]:
			game.spawn_ball(1, Vector2(x, 600)).gravity_scale = 0.0
		for i in 120:
			await physics_frame
		var pulled: bool = game.get_balls().size() == 1
		_check(pulled == with_magnet, "Magnet pulls matching balls together" if with_magnet else "without Magnet they stay apart")

	# Copy Machine drops in a copy with every 4th paper.
	game.start_run()
	var copier := _item("Copy Machine")
	game.take(copier)
	var landed: Ball = game.spawn_ball(1, Vector2(360, floor_y))
	for i in 4:
		copier.on_land(game, landed)
	_check(game.get_balls().size() == 2, "Copy Machine copies the 4th paper")

	# A paper airplane can't fall short.
	game.start_run()
	game.paper_special = "Paper Airplane"
	game.throw((rim_middle + Vector2(0, 600) - game.THROW_SPOT) / game.AIM_SCALE)
	_check(game.landing_result(game.flight.aim) == "in", "a paper airplane can't fall short")

	# Each special paper you own swaps one plain paper in the day's stack.
	game.take(_item("Paper Airplane"))
	game.take(_item("Wild Sticky Note"))
	game.start_day(1)
	var specials: Array = game.stack.filter(func(paper): return paper.special != "")
	if game.paper_special != "":
		specials.append(game.paper_special)
	_check(specials.size() == 2, "each special paper shows up once a day")

	# Memos: Rush Order adds 3 papers, Shred removes a ball. Both are used up.
	game.start_run()
	game.take(_item("Rush Order"))
	game.take(_item("Shred"))
	game.use_memo(0)
	_check(game.papers_left == game.PAPERS_PER_DAY + 3 and game.memos.size() == 1, "Rush Order adds 3 papers and is used up")
	var doomed: Ball = game.spawn_ball(8, Vector2(360, floor_y))
	game.use_memo(0)
	_check(game.shredding and game.shred_at(doomed.position) and doomed.is_queued_for_deletion(), "Shred removes the tapped ball")

	print("ALL PASSED" if failures == 0 else "%d FAILED" % failures)
	quit(failures)


## A fresh item from the catalog, by its title.
func _item(title: String) -> Item:
	for item in Catalog.new_items():
		if item.title == title:
			return item
	return null


## Waits up to 5 seconds of physics for something to become true.
func _wait_for(done: Callable) -> void:
	for i in 300:
		await physics_frame
		if done.call():
			return


func _check(passed: bool, rule: String) -> void:
	print("%s  %s" % ["PASS" if passed else "FAIL", rule])
	if not passed:
		failures += 1
