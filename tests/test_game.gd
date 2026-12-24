extends SceneTree
## Checks the core rules: aiming, merging and scoring like 2048, the quota deciding the day,
## the drawer's offers, and what every item does.
## Run: godot --headless --fixed-fps 60 --path . -s tests/test_game.gd  (without --fixed-fps 60 it waits in real time)

var failures := 0


const TEST_SAVE := "user://test_career.cfg"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	Career.save_path = TEST_SAVE  # Never touch the player's real progress.
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))
	var game: Node2D = load("res://game/main.tscn").instantiate()
	root.size = Vector2i(Page.SIZE)  # A headless window is a tiny square, which would move the page sideways.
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
	game.output = game.quota(0)
	game.end_day()
	_check(not game.run_over and game.offers.size() == 3, "meeting the quota opens the drawer with 3 offers")
	game.start_day(0)
	game.output = game.quota(0) - 1
	game.end_day()
	_check(game.run_over, "missing the quota ends the run")

	# The quota starts small and steps up each week. Meeting the last one wins the run.
	_check(game.quota(0) == 50 and game.quota(4) == 100, "week 1 quotas go from 50 to 100")
	_check(game.quota(5) == 190 and game.quota(10) == 620 and game.quota(19) == 3500,
			"each Monday steps up to 190, then 620, up to 3,500 on week 4 Friday")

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
	game.take(course)
	_check(course.at_level(2) == 8, "Training doubles every level: +2 at level 1 is +8 at level 3")

	# Synergy multiplies Output, and the quota checks the result.
	game.start_run()
	game.take(_item("Coffee Mug"))
	game.output = 34
	_check(game.final_score() == 51, "Coffee Mug: 34 Output x 1.5 Synergy scores 51")
	game.end_day()
	_check(not game.run_over, "the quota checks Output x Synergy, so 51 meets a quota of 50")

	var plant := _item("Houseplant")
	game.start_run()
	game.take(plant)
	game.start_day(1)
	game.start_day(2)
	_check(is_equal_approx(game.synergy(), 1.2), "Houseplant grows to x1.2 after 2 days")
	game.take(_item("Coffee Mug"))
	_check(is_equal_approx(game.synergy(), 1.8), "multipliers stack: x1.2 and x1.5 make x1.8")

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

	# Org Chart: the 3rd time you make a 2 in a day, you get a 4 instead.
	game.start_run()
	var org_chart := _item("Org Chart")
	game.take(org_chart)
	game.spawn_ball(1, Vector2(336, floor_y))
	game.spawn_ball(1, Vector2(384, floor_y))
	await _wait_for(func(): return game.get_balls().size() == 1)
	_check(game.get_balls()[0].number == 2, "Org Chart leaves the 1st 2 you make alone")
	_check(org_chart.merge_number(game, 2) == 2 and org_chart.merge_number(game, 2) == 4, "Org Chart turns the 3rd 2 you make into a 4")
	org_chart.merge_number(game, 2)
	org_chart.merge_number(game, 2)
	game.start_day(1)
	_check(org_chart.merge_number(game, 2) == 2 and org_chart.merge_number(game, 2) == 2, "Org Chart's count starts over every day")

	# A ball crushed through the bin's floor gets put back inside.
	game.start_day(0)
	var crushed: Ball = game.spawn_ball(1, Vector2(360, game.BIN_BOTTOM + 60))
	await physics_frame
	await physics_frame
	_check(crushed.position.y < game.BIN_BOTTOM, "a ball crushed through the floor is put back in the bin")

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
	var copy: Ball = game.get_balls().filter(func(ball): return ball != landed)[0]
	_check(absf(copy.position.x - landed.position.x) > 4 * Ball.radius_for(1), "and the copy lands across the bin, not on the paper")
	for i in 3:
		copier.on_land(game, landed)
	game.start_day(1)
	landed = game.spawn_ball(1, Vector2(360, floor_y))
	copier.on_land(game, landed)
	_check(game.get_balls().size() == 1, "Copy Machine's count starts over every day")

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

	# Gear and Wild Sticky Note are never the first paper, but they stay in the stack.
	for dull in ["Gear", "Wild Sticky Note"]:
		game.stack = [{number = 3, special = ""}, {number = 2, special = "Blank"}, {number = 1, special = dull}]
		game._keep_dull_papers_off_top()
		_check(game.stack[-1].special == "Blank" or game.stack[-1].special == "", "%s is moved off the first spot" % dull)
		_check(game.stack.any(func(paper): return paper.special == dull), "%s is still in the stack" % dull)
		game.stack = [{number = 3, special = ""}, {number = 1, special = dull}]
		game._keep_dull_papers_off_top()
		_check(game.stack[-1].special == "" and game.stack[0].special == dull, "%s swaps with the nearest plain paper" % dull)
		game.stack = [{number = 1, special = dull}]
		game._keep_dull_papers_off_top()
		_check(game.stack[-1].special == dull, "%s stays if there is no plain paper" % dull)

	# Memos: Rush Order adds 3 papers, Shred removes a ball. Both are used up.
	game.start_run()
	game.take(_item("Rush Order"))
	game.take(_item("Shred"))
	game.use_memo(0)
	_check(game.papers_left == game.PAPERS_PER_DAY + 3 and game.memos.size() == 1, "Rush Order adds 3 papers and is used up")
	var doomed: Ball = game.spawn_ball(8, Vector2(360, floor_y))
	game.use_memo(0)
	_check(game.shredding and game.shred_at(doomed.position) and doomed.is_queued_for_deletion(), "Shred removes the tapped ball")

	# Pointing at an item finds it, so its description can show. A tap keeps it open; a memo needs its Use button.
	game.start_run()
	var mug := _item("Coffee Mug")
	var filing := _item("Filing 101")
	game.take(mug)
	game.take(filing)
	game.take(_item("Rush Order"))
	_check(game.item_at(game._desk_slot(0)) == mug, "pointing at a desk item finds it")
	_check(game.item_at(game._pencil_notes()[0].rect.get_center()) == filing, "pointing at a Training name finds it")
	_check(game.item_at(Vector2(360, 700)) == null, "pointing at the bin finds no item")
	_click(game, game._desk_slot(0), true)
	_click(game, game._desk_slot(0), false)
	_check(game.pinned == mug, "tapping an item keeps its description open after you let go")
	_click(game, game._desk_slot(0), true)
	_check(game.pinned == null, "tapping it again closes it")
	_click(game, game._memo_slot(0), true)
	_click(game, game._memo_slot(0), false)
	_check(game.memos.size() == 1 and game.pinned == game.memos[0], "tapping a memo opens it without using it")
	_click(game, game._use_rect(game.pinned).get_center(), true)
	_check(game.memos.is_empty() and game.papers_left == game.PAPERS_PER_DAY + 3, "its Use button uses it")

	# A run is a month, with 4 different bosses picked at random from all of them.
	game.start_run()
	var picked: Array = game.week_bosses.map(func(item): return item.title)
	var unique := {}
	for title in picked:
		unique[title] = true
	_check(game.WEEKS == 4 and picked.size() == 4 and unique.size() == 4, "a run picks 4 different bosses")
	_check(Catalog.BOSSES.size() == 12, "there are 12 bosses to pick from")
	game.start_day(19)
	game.output = game.quota(19)
	game.end_day()
	_check(game.run_over and game.message == "Promoted to Temp!", "beating week 4 Friday wins the run")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))

	# Bosses: one every Friday, introduced by a memo you tap away.
	_set_bosses(game, ["Budget Cuts", "Reply All", "Paper Jam", "The Merger"])
	_check(game.boss == null and not game.is_boss_day(3), "Thursday has no boss")
	game.start_day(4)
	_check(game.boss.title == "Budget Cuts" and game.boss_memo, "week 1 Friday opens with Budget Cuts' memo")
	_click(game, Vector2(360, 1150), true)
	_check(not game.boss_memo and not game.swiping, "tapping the memo away doesn't start a throw")
	_check(game.papers_left == game.PAPERS_PER_DAY - 4, "Budget Cuts takes 4 papers away")

	game.start_day(9)
	game.throw((rim_middle - game.THROW_SPOT) / game.AIM_SCALE)
	balls = game.get_balls()
	_check(balls.size() == 1 and balls[0].number == 1, "Reply All drops an extra 1 with every throw")
	_check(balls[0].radius() == Ball.radius_for(16), "and it's as big as a 16, so it crowds the bin")
	await create_timer(game.FLIGHT_SECONDS + 0.2).timeout
	game.start_day(9)
	game.boss_memo = false
	game.spawn_ball(1, Vector2(330, floor_y - 20), 16)
	game.spawn_ball(1, Vector2(400, floor_y - 20), 16)
	for i in 60:
		await physics_frame
	_check(game.get_balls().size() == 2, "two big 1s don't merge with each other")
	game.spawn_ball(1, Vector2(365, game.BIN_TOP + 30))
	await _wait_for(func(): return game.get_balls().size() == 2 and game.get_balls().any(func(ball): return ball.number == 2))
	_check(game.get_balls().any(func(ball): return ball.number == 2), "but a big 1 merges with your own 1")

	game.start_day(14)
	_check(game.boss.title == "Paper Jam" and game.numbers_hidden(), "Paper Jam hides numbers")
	game.take(_item_from(Catalog.UPGRADES, "Window Office"))
	_check(not game.numbers_hidden(), "a Window Office sees through Paper Jam")

	game.start_day(19)
	game.boss_memo = false
	var full_width: float = game.mouth_right() - game.mouth_left()
	game.papers_left = 1
	for i in 120:
		await physics_frame
	_check(game.mouth_right() - game.mouth_left() < full_width - 60, "The Merger narrows the bin halfway through the day")
	_check(_left_wall(game) > 30, "and the left wall really moves in")
	game.start_day(18)
	await physics_frame  # The walls move on the next physics step.
	await physics_frame
	_check(game.squeeze == 0.0 and _left_wall(game) == 0.0, "the bin is back to full width the next day")

	_set_bosses(game, ["Desk Fan", "IT Outage", "Coffee Spill", "Paperwork Pileup"])
	game.start_day(4)
	game.boss_memo = false
	var blown: float = game.wind()
	game.throw((rim_middle - game.THROW_SPOT) / game.AIM_SCALE)
	_check(absf(blown) > 0 and is_equal_approx(game.flight.aim.x, rim_middle.x + blown), "Desk Fan blows every throw sideways")
	await create_timer(game.FLIGHT_SECONDS + 0.2).timeout
	game.start_day(9)
	_check(game.boss.hides_aim() and game.wind() == 0.0, "IT Outage hides the aiming line")
	game.start_day(14)
	game.boss_memo = false
	var spilled: Ball = game.spawn_ball(4, Vector2(360, floor_y))
	await physics_frame
	await physics_frame
	_check(spilled.physics_material_override.friction == 1.0 and spilled.angular_damp >= 30.0, "Coffee Spill makes balls sticky")
	game.start_day(19)
	game.boss_memo = false
	for i in 90:
		await physics_frame
	var scraps: Array = game.get_balls().filter(func(ball): return ball.junk)
	_check(scraps.size() == 3, "Paperwork Pileup starts the day with 3 scraps that never merge")

	# Beating a boss offers 2 office upgrades you don't own. Losing to one ends the run.
	_set_bosses(game, ["Budget Cuts", "Reply All", "Paper Jam", "The Merger"])
	game.take(_item_from(Catalog.UPGRADES, "Bigger Desk"))
	game.start_day(4)
	game.output = game.quota(4)
	game.end_day()
	var all_upgrades: bool = game.offers.all(func(item): return item.kind == "Office upgrade")
	var no_owned: bool = not game.offers.any(func(item): return item.title == "Bigger Desk")
	_check(game.offers.size() == 2 and all_upgrades and no_owned, "beating a boss offers 2 new office upgrades")
	game.start_day(9)
	game.output = 0
	game.end_day()
	_check(game.run_over and game.message == "Reply All beat you", "losing to a boss ends the run")

	# Points scored at the same moment count up together; the total shows once they're all in.
	game.start_day(0)
	game.score(8, Vector2(360, 700))
	game.score(5, Vector2(360, 740))
	game.score(2, Vector2(360, 740))
	_check(game.tallies.size() == 1 and game.tallies[0].parts == [8, 5, 2], "a merge's bonuses join one count-up")
	await create_timer(0.05).timeout
	game.score(4, Vector2(360, 700))
	_check(game.tallies.size() == 2, "points a moment later start their own count-up")

	# Office upgrades.
	game.start_run()
	for title in ["Bigger Desk", "Second Inbox", "Paper Supply Contract"]:
		game.take(_item_from(Catalog.UPGRADES, title))
	_check(game.desk_slots() == 6 and game.memo_slots() == 3, "Bigger Desk and Second Inbox add a slot each")
	game.start_day(0)
	_check(game.papers_left == game.PAPERS_PER_DAY + 2, "Paper Supply Contract adds 2 papers a day")
	var last_desk: Rect2 = game._slot_rect(game._desk_slot(5), game._desk_note_size())
	var first_memo: Rect2 = game._slot_rect(game._memo_slot(0), game._memo_note_size())
	_check(last_desk.end.x < first_memo.position.x, "the extra slots still fit without overlapping")

	# New office upgrades.
	game.start_run()
	game.take(_item_from(Catalog.UPGRADES, "Expense Account"))
	_check(game.make_offers().size() == 4, "Expense Account fills the drawer with 4 offers")
	game.offers = game.make_offers()
	_check(game._offer_rect(3).end.x < 700 and game._offer_rect(0).position.x > 20, "and all 4 fit in the drawer")
	game.take(_item_from(Catalog.UPGRADES, "Supply Closet"))
	var first_offers: Array = game.offers.duplicate()
	game.drawer_seconds = 99.0
	game._tap_after_day(game._reroll_rect().get_center())
	_check(game.offers != first_offers and not game._can_reroll(), "Supply Closet re-rolls the drawer once a day")
	game.take(_item_from(Catalog.UPGRADES, "Personal Assistant"))
	game.memos.clear()
	game.start_day(5)
	_check(game.memos.size() == 1, "Personal Assistant leaves a memo on Monday")
	game.start_day(6)
	_check(game.memos.size() == 1, "but not on other days")
	var normal_mouth: float = game.mouth_right() - game.mouth_left()
	game.take(_item_from(Catalog.UPGRADES, "Bigger Bin"))
	game.start_day(6)
	await physics_frame
	await physics_frame
	_check(game.mouth_right() - game.mouth_left() > normal_mouth * 1.1, "Bigger Bin makes the bin wider")
	_check(_left_wall(game) < 0, "and its walls really move out")
	for ball in game.get_balls():
		ball.free()
	var edge_one: Ball = game.spawn_ball(1, Vector2(game.BIN_BOTTOM_LEFT - 10, game.BIN_BOTTOM - 60))
	await create_timer(3.0).timeout
	_check(edge_one.position.x > game.BIN_BOTTOM_LEFT + 40, "a 1 at the edge of a Bigger Bin rolls toward the middle")

	game.take(_item_from(Catalog.UPGRADES, "Golden Parachute"))
	game.start_day(6)
	game.end_day()
	_check(not game.run_over and not game.offers.is_empty(), "Golden Parachute saves a missed day")
	game.start_day(7)
	game.end_day()
	_check(game.run_over, "but only once a run")
	_set_bosses(game, ["Budget Cuts", "Reply All", "Paper Jam", "The Merger"])
	game.take(_item_from(Catalog.UPGRADES, "Golden Parachute"))
	game.start_day(4)
	game.end_day()
	_check(game.run_over, "and never on a boss Friday")

	# Tiny dots (Hole Punch, Confetti) merge only with dots and score a tenth, rounded up.
	game.start_run()
	game.start_day(0)
	game.desk_items.append(_item("Hole Punch"))
	var eight_a: Ball = game.spawn_ball(8, Vector2(300, 900))
	var eight_b: Ball = game.spawn_ball(8, Vector2(340, 900))
	game.combine(eight_a, eight_b, 16)
	var dots: Array = game.get_balls().filter(func(ball): return ball.dot)
	_check(dots.size() == 1 and dots[0].radius() < Ball.radius_for(1), "Hole Punch drops a tiny dot when you make a 16")
	var dot_two: Ball = game.spawn_dot(400)
	var one: Ball = game.spawn_ball(1, Vector2(450, 900))
	_check(game.merge_points(dot_two) == 1, "a dot scores at least 1")
	dot_two.number = 32
	_check(game.merge_points(dot_two) == 4, "a 32 dot scores 4")
	dot_two.number = 1
	dot_two.position = one.position + Vector2(10, 0)
	await physics_frame
	game._merge_touching_twins()
	_check(not dot_two.merged and not one.merged, "a dot won't merge with a normal 1")
	game.combine(dot_two, game.spawn_dot(300), 2)
	var merged_dot: Ball = game.get_balls().back()
	var circle: CircleShape2D = merged_dot.get_child(0).shape
	_check(merged_dot.dot and is_equal_approx(circle.radius, merged_dot.radius()), "a merged dot bumps at the size it's drawn")

	# Desk items.
	game.start_day(0)
	game.desk_items.assign([_item("Calculator")])
	var before: int = game.output
	game.combine(game.spawn_ball(4, Vector2(300, 900)), game.spawn_ball(4, Vector2(340, 900)), 8)
	_check(game.output - before == 12, "Calculator makes an 8 merge score 12")
	before = game.output
	game.combine(game.spawn_ball(4, Vector2(300, 800)), game.spawn_ball(4, Vector2(340, 800)), 8)
	_check(game.output - before == 24, "in a chain, Calculator's half again comes after the chain: an 8 at x2 scores 16 + 8")

	# Chains: each quick merge after the first multiplies its points by its place in the chain.
	game.start_day(0)
	game.desk_items.clear()
	before = game.output
	game.combine(game.spawn_ball(1, Vector2(300, 900)), game.spawn_ball(1, Vector2(340, 900)), 2)
	_check(game.output - before == 2 and game.chain == 1, "a first merge scores x1 and starts a chain")
	game.combine(game.spawn_ball(1, Vector2(300, 800)), game.spawn_ball(1, Vector2(340, 800)), 2)
	_check(game.output - before == 2 + 4 and game.chain == 2, "a quick second merge scores x2")
	game.combine(game.spawn_ball(2, Vector2(300, 700)), game.spawn_ball(2, Vector2(340, 700)), 4)
	_check(game.output - before == 2 + 4 + 12, "a third scores x3")
	await _wait_for(func(): return game.chain == 0)
	_check(game.chain == 0, "the chain runs out after 3 seconds with no merge")
	before = game.output
	game.combine(game.spawn_ball(1, Vector2(300, 600)), game.spawn_ball(1, Vector2(340, 600)), 2)
	_check(game.output - before == 2, "and the next merge starts over at x1")
	game.start_day(0)
	_check(game.chain == 0, "a new day starts with no chain")
	game.desk_items.assign([_item("Newton's Cradle")])
	_check(game.chain_seconds() == 5.0, "Newton's Cradle makes chains last 5 seconds")
	game.combine(game.spawn_ball(1, Vector2(300, 900)), game.spawn_ball(1, Vector2(340, 900)), 2)
	for i in 240:  # 4 seconds: longer than a normal chain, shorter than Newton's Cradle's.
		await physics_frame
	before = game.output
	game.combine(game.spawn_ball(1, Vector2(300, 800)), game.spawn_ball(1, Vector2(340, 800)), 2)
	_check(game.output - before == 4, "so a merge 4 seconds later still counts as x2")

	# Clock Out: once the quota is met, end the day early and save unthrown papers for tomorrow.
	game.desk_items.clear()
	game.start_day(0)
	_check(not game.can_clock_out(), "you can't clock out before the quota is met")
	game.output = game.day_quota()
	_check(game.can_clock_out(), "you can once it's met")
	var left: int = game.papers_left
	_click(game, game.CLOCK_OUT.get_center(), true)
	_click(game, game.CLOCK_OUT.get_center(), false)
	_check(game.day_over and not game.offers.is_empty(), "tapping Clock Out ends the day and opens the drawer")
	_check(game.carried == mini(game.MOST_CARRIED, left), "it saves up to %d unthrown papers" % game.MOST_CARRIED)
	game.start_day(1)
	_check(game.papers_left == game.PAPERS_PER_DAY + mini(game.MOST_CARRIED, left), "and they're added to tomorrow's stack")
	game.start_day(2)
	_check(game.papers_left == game.PAPERS_PER_DAY, "only for one day")
	game.desk_items.assign([_item("Water Cooler")])
	var papers: int = game.papers_left
	for i in 5:
		game.combine(game.spawn_ball(1, Vector2(300, 900)), game.spawn_ball(1, Vector2(340, 900)), 2)
	_check(game.papers_left == papers + 1, "Water Cooler gives a paper on the 5th merge")
	game.desk_items.assign([_item("Overtime Slip")])
	game.start_day(1)
	_check(game.papers_left == game.PAPERS_PER_DAY + 1, "Overtime Slip adds a paper each day")
	game.desk_items.assign([_item("Neat Freak")])
	await process_frame
	_check(game.synergy() == 2.0, "Neat Freak doubles Synergy in a tidy bin")
	for i in 6:
		game.spawn_ball(1, Vector2(250 + i * 40, 900))
	_check(game.synergy() == 1.0, "but not with more than 5 balls")
	game.desk_items.assign([_item("Closing Time")])
	game.start_day(1)
	game.papers_left = 0
	before = game.output
	game._land({number = 4, aim = Vector2(360, game.BIN_TOP), end = Vector2(360, game.BIN_TOP), special = ""})
	_check(game.output - before == 20, "Closing Time makes the last paper score x5")

	# Memos.
	game.start_run()
	game.start_day(0)
	for title in ["Deadline Extension", "Budget Approval", "Happy Hour", "Clean Sweep"]:
		game.memos.append(_item(title))
	game.use_memo(0)
	_check(game.day_quota() == int(game.quota(0) * 0.75), "Deadline Extension cuts today's quota by a quarter")
	game.use_memo(0)
	_check(game.synergy() == 2.0, "Budget Approval adds 1 Synergy")
	game.use_memo(0)
	var fours: Array = [game.paper_number] + game.stack.slice(-2).map(func(paper): return paper.number)
	_check(fours == [4, 4, 4], "Happy Hour makes the next 3 papers 4s")
	game.spawn_ball(1, Vector2(300, 900))
	game.spawn_ball(2, Vector2(360, 900))
	game.use_memo(0)
	await process_frame
	_check(game.get_balls().size() == 1, "Clean Sweep removes the 1s")
	game.start_day(1)
	_check(game.day_quota() == game.quota(1) and game.synergy() == 1.0, "and memos only last the day")

	# Special papers.
	var in_the_bin := {number = 1, aim = Vector2(360, game.BIN_TOP), end = Vector2(360, game.BIN_TOP)}
	game._land(in_the_bin.merged({special = "Confetti"}))
	_check(game.get_balls().filter(func(ball): return ball.dot).size() == 4, "Confetti bursts into 4 dots")
	game.start_day(1)
	game._land(in_the_bin.merged({special = "Envelope of 1s"}))
	var envelope_ones: Array = game.get_balls().map(func(ball): return ball.number)
	_check(envelope_ones == [1, 1, 1] and game.get_balls()[0].position.distance_to(game.get_balls()[2].position) > 200,
			"Envelope of 1s spills three 1s across the bin")
	game.start_day(1)
	game._land(in_the_bin.merged({special = "Glitter Paper"}))
	var glitter: Ball = game.get_balls()[0]
	game.combine(glitter, game.spawn_ball(1, Vector2(300, 900)), 2)
	_check(game.synergy() == 1.5, "a Glitter Paper merge adds 0.5 Synergy today")

	# AW's Gear grabs what it lands on and carries it around, for one turn at most.
	game.start_day(1)
	var held: Ball = game.spawn_ball(2, Vector2(360, game.BIN_BOTTOM - 20))
	var gear: Ball = game.spawn_ball(4, held.position + Vector2(0, -held.radius() - Ball.radius_for(4)))
	gear.gear = true
	await physics_frame
	await physics_frame
	var start: Vector2 = held.position
	_check(game.spinning.size() == 1 and held.freeze, "the Gear grabs a ball it touches")
	for i in 30:
		await physics_frame
	_check(held.position.distance_to(start) > 20, "and carries it around itself")
	await _wait_for(func(): return game.spinning.is_empty())
	_check(not gear.gear and not held.freeze, "after one full turn it lets go and is a plain ball")
	game.start_day(1)
	var twin_a: Ball = game.spawn_ball(2, Vector2(330, game.BIN_BOTTOM - 20))
	gear = game.spawn_ball(8, twin_a.position + Vector2(30, -twin_a.radius() - Ball.radius_for(8)))
	gear.gear = true
	await physics_frame
	await physics_frame
	game.combine(twin_a, game.spawn_ball(2, Vector2(200, 800)), 4)
	await physics_frame
	_check(game.spinning.is_empty() and not gear.gear, "a merge among the balls it holds stops it early")

	# A day doesn't end while a chain is still merging, so late merges still count.
	game.start_run()
	game.start_day(0)
	game.papers_left = 0
	game.seconds_since_merge = 0.0
	_check(not game.bin_settled(), "the bin isn't settled right after a merge")
	game.seconds_since_merge = game.QUIET_SECONDS
	_check(game.bin_settled(), "it's settled once nothing moves or merges for a moment")
	var mover: Ball = game.spawn_ball(2, Vector2(360, 900))
	mover.linear_velocity = Vector2(300, 0)
	_check(not game.bin_settled(), "a rolling ball keeps the day going")
	mover.queue_free()

	# Numbers fit inside their balls, even with 3 digits.
	var radius := Ball.radius_for(256)
	var size := Doodle.fitting_size("256", int(radius * 0.95), radius * Doodle.NUMBER_WIDTH)
	_check(Doodle.font().get_string_size("256", HORIZONTAL_ALIGNMENT_LEFT, -1, size).x <= radius * Doodle.NUMBER_WIDTH,
			"a 256's number fits inside the ball")

	# Job titles: each adds a rule and keeps the ones below it. Beating the month unlocks the next title.
	game.title = 0
	game.start_run()
	var intern_quota: int = game.quota(0)
	game.title = Career.TEMP
	_check(game.quota(0) == int(intern_quota * 1.25), "Temp raises quotas by 25%")
	game.title = Career.VP
	_check(game.quota(0) == int(intern_quota * 1.5), "VP raises them by 50%")
	game.title = Career.ASSOCIATE
	game.start_run()
	_check(game.get_balls().filter(func(ball): return ball.junk).size() == 1, "Associate starts each day with a junk scrap")
	game.title = Career.SENIOR_ASSOCIATE
	game.start_run()
	var blank_count: int = (game.stack.filter(func(paper): return paper.special == "Blank").size()
			+ (1 if game.paper_special == "Blank" else 0))
	_check(blank_count == 2, "Senior Associate adds 2 blank 1s a day")
	game.papers_left = 3
	game.start_day(0)
	var before_blank: int = game.output
	game._land({number = 1, aim = Vector2(360, game.BIN_TOP), end = Vector2(360, game.BIN_TOP), special = "Blank"})
	var blank_ball: Ball = game.get_balls().filter(func(ball): return ball.blank)[0]
	_check(game.output == before_blank, "a blank 1 scores nothing when it lands")
	game.combine(blank_ball, game.spawn_ball(1, Vector2(300, 900)), 2)
	_check(game.output == before_blank + 2, "but it merges with a 1, and that merge scores")
	game.title = Career.MANAGER
	game.start_run()
	game.start_day(2)
	_check(game.boss != null and not game.boss in game.week_bosses, "Manager adds a Wednesday mini-boss that isn't a Friday one")
	game.output = 9999
	game.end_day()
	_check(game.offers.all(func(offer): return offer.kind != "Office upgrade"), "a mini-boss gives the normal drawer, not an upgrade")
	game.title = Career.INTERN
	game.start_run()
	game.start_day(2)
	_check(game.boss == null, "an Intern's Wednesday has no boss")
	var intern_mouth: float = game.mouth_right() - game.mouth_left()
	game.title = Career.DIRECTOR
	game.start_day(0)
	_check(is_equal_approx(game.mouth_right() - game.mouth_left(), intern_mouth * 0.9), "Director's bin is 10% narrower")
	game.title = Career.CEO
	game.start_run()
	_check(game.get_balls().filter(func(ball): return ball.junk).size() == 2 and game.quota(0) == int(intern_quota * 1.5),
			"CEO has every rule, with 2 scraps")

	# Promotions and the save file.
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))
	game.open_title_picker()
	_check(game.highest_title == 0, "a new player only has Intern")
	game._tap_title_picker(game._title_row(3).get_center())
	_check(game.picked_title == 0, "a locked title can't be picked")
	game.title = 0
	game.start_run()
	game.start_day(19)
	game.output = 99999
	game.end_day()
	_check(game.message == "Promoted to Temp!" and Career.highest() == 1, "surviving the month promotes you and saves it")
	game.title = 0
	game.start_run()
	game.start_day(19)
	game.output = 99999
	game.end_day()
	_check(game.message == "You survived the month!" and Career.highest() == 1, "replaying an easier title doesn't promote again")
	game.title = Career.CEO
	game.start_run()
	game.start_day(19)
	game.output = 99999999
	game.end_day()
	_check(game.message == "The company is yours!" and Collection.found("award:own_boss"), "a month as CEO is the end of the ladder")
	game.title = 0
	game.open_title_picker()
	game._tap_title_picker(game._title_row(0).get_center())
	game._tap_title_picker(game.CLOCK_IN.get_center())
	_check(not game.picking_title and game.title == 0, "you can still pick and play a lower title")
	var old_save := ConfigFile.new()
	old_save.set_value("career", "highest", 4)  # A save from before it had a version, plus something a later version added.
	old_save.set_value("career", "best_day", 12)
	old_save.save(TEST_SAVE)
	_check(Career.highest() == 4, "an older save still loads after an update")
	Career.promote_from(4)
	old_save.load(TEST_SAVE)
	_check(Career.highest() == 5 and old_save.get_value("career", "best_day") == 12, "and promoting keeps what else was saved")

	# Settings live in their own section of the same save, next to the career.
	_check(Settings.is_on("sound") and Settings.is_on("vibration"), "settings start at their defaults")
	Settings.set_on("sound", false)
	Settings.flip("vibration")
	var saved := ConfigFile.new()
	saved.load(TEST_SAVE)
	_check(not Settings.is_on("sound") and not Settings.is_on("vibration") and saved.get_value("settings", "sound") == false,
			"switching a setting saves it and it loads back")
	saved.set_value("settings", "left_handed", true)  # A save from when there was a Left-handed switch.
	saved.save(TEST_SAVE)
	_check("left_handed" not in Settings.SWITCHES and Settings.is_on("music") and not Settings.is_on("vibration"),
			"an old save with the removed Left-handed switch still loads")
	_check(Career.highest() == 5, "and saving settings keeps the career")
	Career.remember_title(2)
	_check(Career.last_title() == 2, "the title you picked last is remembered for the door")

	# The Hall of fame: everything in the game today counts as found, titles up to your best, awards once earned.
	var items := Catalog.prizes().size()
	var open := Catalog.prizes().filter(func(each): return each.goal == "").size()
	var everything := items + Catalog.BOSSES.size() + Career.TITLES.size() + Catalog.PAIRS.size() + Awards.LIST.size()
	_check(Collection.total() == everything, "the collection lists every item, boss, title and award")
	_check(Collection.found_count() == open + Catalog.BOSSES.size() + 6, "found counts items without a goal, bosses, and titles up to Director")
	Collection.unlock("award:clean")
	Collection.unlock("award:clean")
	_check(Collection.found_count() == open + Catalog.BOSSES.size() + 7 and Collection.unlocked().size() == 1,
			"unlocking an award counts once")

	# The hallway: tap the thermostat for settings, pull the fire alarm, and confirm before the save is wiped.
	var home: Home = load("res://game/home.tscn").instantiate()
	root.add_child(home)
	home.tap(home.FUSE_BOX)
	_check(home.screen == "settings", "the thermostat opens settings")
	home.tap(home.FIRE_ALARM.get_center())
	_check(home.confirming_reset and Career.highest() == 5, "pulling the fire alarm asks first and keeps the save")
	home.tap(home.CONFIRM_NO.get_center())
	_check(not home.confirming_reset and Career.highest() == 5, "cancel keeps the save")
	home.tap(home.FIRE_ALARM.get_center())
	home.tap(home.CONFIRM_YES.get_center())
	_check(Career.highest() == 0 and Collection.unlocked().is_empty() and not Settings.is_on("sound"),
			"yes wipes the career and finds but keeps the settings")
	home.tap(home.BACK_LINK.get_center())
	home.tap(home.HALL_OF_FAME.get_center())
	_check(home.screen == "collection", "the plaques open the Hall of fame")
	home.tap(home._tab_rect(Collection.TABS.find("Titles")).get_center())
	home.tap(home._cell_rect(7).get_center())  # CEO, still locked.
	_check(home.tab == "Titles" and home.shown_entry.is_empty(), "a locked title doesn't open")
	home.tap(home._cell_rect(0).get_center())
	_check(home.shown_entry.get("name") == "Intern", "a found title opens its description")
	home.tap(home.BACK_LINK.get_center())  # Closes the description first.
	home.tap(home.BACK_LINK.get_center())
	home.set_process(false)  # So clocking in below doesn't really leave for the game.
	home.tap(Vector2(home.DOOR.get_center().x, home.DOOR.get_center().y))
	_check(home.screen == "hallway" and home.clocking >= 0.0, "tapping the door clocks in")
	home.queue_free()

	# Peeling up the page's corner mid-run asks first, then opens the hallway over the paused run.
	game.start_run()
	game.boss_memo = false
	var papers_before: int = game.papers_left
	_check(game.can_leave() and game.on_peeled_corner(Vector2(20, 1260)) and not game.on_peeled_corner(Vector2(360, 1135)),
			"the peeled corner is at the bottom left, away from the throw")
	game.open_leave_note()
	_check(game.leaving and paused, "peeling the corner asks first and pauses the run")
	game.tap_leave_note(game.LEAVE_STAY.get_center())
	_check(not game.leaving and not paused and game.hallway == null, "keep working goes back to the run")
	game.open_leave_note()
	game.tap_leave_note(game.LEAVE_GO.get_center())
	await process_frame
	var hall: Home = game.hallway.get_child(0)
	_check(paused and hall.screen == "hallway", "go opens the hallway with the run paused under it")
	hall.clock_in()
	hall._process(hall.SQUASH_SECONDS)
	_check(not paused and game.hallway == null and game.papers_left == papers_before and game.day == 0,
			"clocking back in carries on with the same run")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))

	print("ALL PASSED" if failures == 0 else "%d FAILED" % failures)
	quit(failures)


## Starts a new run with these bosses on the 4 Fridays, in order.
func _set_bosses(game: Game, titles: Array) -> void:
	game.start_run()
	game.week_bosses.clear()
	for title in titles:
		game.week_bosses.append(_item_from(Catalog.BOSSES, title))


## A fresh item from the catalog, by its title.
func _item(title: String) -> Item:
	return _item_from(Catalog.ITEMS, title)


func _item_from(scripts: Array, title: String) -> Item:
	for item in Catalog.new_items(scripts):
		if item.title == title:
			return item
	return null


## Presses or lets go of the mouse at this spot.
func _click(game: Game, spot: Vector2, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = pressed
	event.position = spot + Page.origin  # Where the page is on this window.
	game._unhandled_input(event)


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


## How far the bin's left wall has moved, from the physics server, which is where it really is.
func _left_wall(game: Node2D) -> float:
	return PhysicsServer2D.body_get_state(game.sides[0].get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM).origin.x
