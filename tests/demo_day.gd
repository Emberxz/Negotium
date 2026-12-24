extends SceneTree
## Plays Monday by itself, opens the desk drawer, then sets up a desk full of items for Tuesday and
## throws the special papers. Saves screenshots to test_screenshots/.
## Run (needs a window, not --headless): godot --path . -s tests/demo_day.gd

var game: Game
var shots := 0
var folder := ProjectSettings.globalize_path("res://test_screenshots")


func _initialize() -> void:
	OS.low_processor_usage_mode = false  # The game draws only when something moves, and the pictures here wait for the next drawing.
	_run.call_deferred()


func _run() -> void:
	Career.save_path = "user://demo_career.cfg"  # Never touch the player's real progress.
	DirAccess.make_dir_recursive_absolute(folder)
	game = load("res://game/main.tscn").instantiate()
	root.add_child(game)
	game.picking_title = false  # Clock in as Intern, skipping the title clipboard.
	_set_bosses(["Budget Cuts", "Reply All", "Paper Jam", "The Merger"])
	await create_timer(0.5).timeout

	# Monday: plain throws at the bin until the papers run out.
	for throw_number in game.PAPERS_PER_DAY:
		await _throw_at(Vector2(360 + randf_range(-130, 130), game.BIN_TOP + randf_range(-60, 60)))
	await create_timer(game.SECONDS_TO_SETTLE + game.DRAWER_SECONDS).timeout
	print("Monday: score %d, quota %d" % [game.final_score(), game.quota(0)])
	if game.offers.is_empty():
		game.output = game.quota(0)  # A rare unlucky Monday. Meet the quota so the drawer still shows.
		game.end_day()
		await create_timer(game.DRAWER_SECONDS).timeout
	await _screenshot("drawer_after_monday")

	# Tuesday with a full desk, Training, both special papers, and two memos.
	game.take(game.offers[0])
	for title in ["Coffee Mug", "Org Chart", "Houseplant", "Stapler", "Shred", "Rush Order", "Filing 101",
			"Paper Airplane", "Wild Sticky Note"]:
		var owned := (game.desk_items + game.courses).any(func(item): return item.title == title)
		if not owned and (game.desk_items.size() < game.DESK_SLOTS or _item(title).kind != "Desk item"):
			game.take(_item(title))
	game.start_day(1)
	game.paper_number = 2
	game.paper_special = "Paper Airplane"  # Put the airplane in your hand so it shows up.
	await create_timer(0.3).timeout
	await _screenshot("full_desk_and_paper_airplane")
	game.pointer = game._desk_slot(1)  # Hover over the second desk item.
	await _screenshot("description_on_hover")
	game.pointer = Vector2(-1, -1)

	await _throw_at(Vector2(330, game.BIN_TOP + 700))  # Far too weak, but an airplane can't fall short.
	for i in 3:
		await _throw_at(Vector2(300 + i * 60, game.BIN_TOP))
	game.paper_number = 1
	game.paper_special = "Wild Sticky Note"
	await create_timer(0.3).timeout
	await _screenshot("wild_sticky_note_in_hand")
	await _throw_at(Vector2(360, game.BIN_TOP))
	await create_timer(1.0).timeout
	await _screenshot("after_the_wild_one_merged")

	game.use_memo(0)  # Shred.
	await create_timer(0.2).timeout
	await _screenshot("shred_waiting_for_a_tap")

	# Friday: the boss memo, then beating the boss.
	game.start_day(4)
	await create_timer(0.3).timeout
	await _screenshot("budget_cuts_memo")
	game.boss_memo = false
	game.output = game.quota(4)
	game.end_day()
	await create_timer(game.DRAWER_SECONDS + 0.2).timeout
	await _screenshot("boss_beaten_upgrade_drawer")

	# Every office upgrade at once, then Paper Jam.
	for title in ["Bigger Desk", "Second Inbox", "Window Office"]:
		for upgrade in Catalog.new_items(Catalog.UPGRADES):
			if upgrade.title == title and not game.owns(title):
				game.take(upgrade)
	game.start_day(13)
	await create_timer(0.3).timeout
	await _screenshot("extra_slots_and_window_office")
	game.upgrades.clear()
	game.start_day(14)
	game.boss_memo = false
	for i in 3:
		await _throw_at(Vector2(300 + i * 60, game.BIN_TOP))
	await _screenshot("paper_jam_hides_numbers")

	# Reply All drops a 1 as big as a 16 with every throw.
	game.start_day(9)
	game.boss_memo = false
	for i in 3:
		await _throw_at(Vector2(300 + i * 60, game.BIN_TOP))
	await _screenshot("reply_all_big_ones")

	# The Merger: halfway through the day the bin narrows.
	game.start_day(19)
	game.boss_memo = false
	for i in 3:
		await _throw_at(Vector2(280 + i * 80, game.BIN_TOP))
	game.papers_left = 1
	await create_timer(1.5).timeout
	await _screenshot("the_merger_narrows_the_bin")

	# The other new bosses, and a merge's bonuses counting up.
	_set_bosses(["Desk Fan", "IT Outage", "Coffee Spill", "Paperwork Pileup"])
	game.start_day(4)
	await create_timer(0.3).timeout
	await _screenshot("desk_fan_memo")
	game.boss_memo = false
	await create_timer(0.2).timeout
	await _screenshot("desk_fan_wind")
	game.start_day(19)
	game.boss_memo = false
	await create_timer(1.0).timeout
	await _screenshot("paperwork_pileup_scraps")
	game.take(_item("Stapler"))
	game.take(_item("Filing 101"))
	game.start_day(1)
	game.spawn_ball(4, Vector2(330, game.BIN_BOTTOM - 40))
	game.spawn_ball(4, Vector2(390, game.BIN_BOTTOM - 40))
	await create_timer(0.6).timeout
	await _screenshot("count_up_bonuses")
	await create_timer(0.3).timeout
	await _screenshot("count_up_total")
	quit()


func _set_bosses(titles: Array) -> void:
	game.week_bosses.clear()
	for title in titles:
		for boss in Catalog.new_items(Catalog.BOSSES):
			if boss.title == title:
				game.week_bosses.append(boss)


## Throws the paper in hand at this spot and waits for it to land.
func _throw_at(aim: Vector2) -> void:
	game.throw((aim - game.THROW_SPOT) / game.AIM_SCALE)
	await create_timer(game.FLIGHT_SECONDS + 0.9).timeout


func _item(title: String) -> Item:
	for item in Catalog.new_items():
		if item.title == title:
			return item
	return null


func _screenshot(label: String) -> void:
	await RenderingServer.frame_post_draw
	shots += 1
	root.get_texture().get_image().save_png(folder.path_join("%02d_%s.png" % [shots, label]))
