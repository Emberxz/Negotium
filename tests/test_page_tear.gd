extends "res://tests/test_base.gd"
## Pulling up the bottom right corner tears the page off for a new run, and nothing else does.

const CORNER := Vector2(670, 1225)
const FAR := Vector2(250, 750)


func run_tests() -> void:
	game.title = Career.highest()
	_play_a_while()
	await process_frame
	await process_frame
	var before := _snapshot()

	_press(CORNER)
	check(game.page_tear.state == PageTear.HELD and paused, "holding the corner pauses the run")
	_drag(CORNER, Vector2(500, 1060))
	_release(Vector2(500, 1060))
	await _settle()
	check(not paused and _snapshot() == before, "a short pull falls back and changes nothing")

	game.chain = 3
	game.chain_left = 2.0
	_press(CORNER)
	_drag(CORNER, Vector2(500, 1060))
	for i in 30:
		await physics_frame
	check(game.chain_left > 1.9, "a chain waits while the corner is held")
	game.page_tear._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	await _settle()
	check(not paused, "switching apps mid-pull drops the corner")
	game.chain = 0

	# A throw that crosses the corner, and one that starts beside it.
	for from in [Vector2(360, 1110), Vector2(560, 1200)]:
		var papers := game.papers_left
		_press(from)
		_drag(from, CORNER)
		_drag(CORNER, FAR)
		_release(FAR)
		check(game.page_tear.state == PageTear.FLAT and game.day == 7 and game.papers_left == papers - 1, "a throw from %s only throws" % from)
		await wait_for(func(): return game.paper_number != 0 and game.flight.is_empty())
	check(not game.page_tear.on_corner(Game.NEXT_SPOT + Vector2(0, 27)) and not game.page_tear.on_corner(Vector2(700, 1270)),
			"the corner is clear of the next paper and the phone's bottom edge")

	game.boss_memo = true
	check(not game.page_tear.grab(CORNER), "not under a boss's memo")
	game.boss_memo = false
	game.pinned = game.desk_items[0]
	check(not game.page_tear.grab(CORNER), "not with an item's card open")
	game.pinned = null
	game.day_over = true
	check(not game.page_tear.grab(CORNER), "not with the drawer open")
	game.day_over = false
	game.open_leave_note()
	check(not game.page_tear.grab(CORNER), "not under the hallway note")
	game.tap_leave_note(Game.LEAVE_STAY.get_center())

	_tear()
	check(game.page_tear.state == PageTear.TORN and not paused, "a full pull tears the page off")
	await _settle()
	await process_frame
	check(game.day == 0 and game.output == 0 and game.clips == 0 and game.carried == 0 and game.get_balls().is_empty(),
			"the new run has no score, balls, clips or saved papers")
	check((game.desk_items + game.memos + game.special_papers + game.courses + game.upgrades).is_empty() and game.stats.merges == 0,
			"and no items or stats")
	check(game.title == Career.highest() and not game.picking_title, "with the same job title, straight to work")
	check(RunSave.saved().day == 0 and RunSave.saved().desk.is_empty(), "and it replaces the saved run")

	Career.remember_title(0)
	Daily.begin()
	game.start_run()
	game.start_day(2)
	game.stats.days.assign([{score = 60, quota = 50}, {score = 70, quota = 62}])
	_tear()
	await _settle()
	check(not Daily.on() and game.day == 0, "tearing off a daily assignment starts a normal run")
	check(Daily.summary().begins_with("today's best: 2 days, 130 points"), "and the daily counts as played: " + Daily.summary())


func _play_a_while() -> void:
	game.desk_items.assign([item("Stapler")])
	game.memos.assign([item("Shred")])
	game.clips = 9
	game.start_day(7)
	game.boss_memo = false
	game.output = 30
	game.stats.merges = 12
	game.spawn_ball(64, Vector2(360, 780)).freeze = true


func _snapshot() -> Array:
	return [game.day, game.output, game.clips, game.papers_left, game.paper_number, game.stack.duplicate(true), game.title,
			game.desk_items.duplicate(), game.memos.duplicate(), game.get_balls(), game.stats.merges, RunSave.saved()]


func _tear() -> void:
	_press(CORNER)
	_drag(CORNER, FAR)
	_release(FAR)


## Until the page is flat again.
func _settle() -> void:
	for i in 600:
		if game.page_tear.state == PageTear.FLAT:
			return
		await process_frame


func _press(spot: Vector2, pressed := true) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = pressed
	event.position = spot + Page.origin
	root.push_input(event)


func _release(spot: Vector2) -> void:
	_press(spot, false)


func _drag(from: Vector2, to: Vector2) -> void:
	for i in range(1, 11):
		var event := InputEventMouseMotion.new()
		event.position = from.lerp(to, i / 10.0) + Page.origin
		root.push_input(event)
