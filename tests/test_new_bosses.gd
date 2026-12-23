extends "res://tests/test_base.gd"
## The Audit, Hiring Freeze, Mandatory Meeting and Red Tape.


func run_tests() -> void:
	_face("The Audit")
	spawn_twins(8)
	await wait_for(func(): return game.output > 0)
	check(game.output == 8, "The Audit: a merge into 16 scores 8")

	for title in ["Coffee Mug", "Stapler", "Houseplant"]:
		game.take(item(title))
	_face("Hiring Freeze")
	check(game.working_desk().map(func(each): return each.title) == ["Coffee Mug"], "Hiring Freeze sends the 2 newest desk items home")
	check(is_equal_approx(game.synergy(), 1.5), "so only the Coffee Mug multiplies")
	game.start_day(5)
	check(game.working_desk().size() == 3, "and they're back on Monday")

	game.desk_items.clear()
	_face("Mandatory Meeting")
	game.boss.clock = game.boss.OPEN_SECONDS - 0.2
	game.throw(Vector2(0, -3000))
	await wait_for(func(): return game.flight.is_empty())
	check(game.get_balls().is_empty(), "paper thrown into a meeting bounces off")
	game.boss.clock = 0.0
	await wait_for(func(): return game.paper_number != 0)
	game.throw(Vector2(0, -3000))
	await wait_for(func(): return game.flight.is_empty())
	check(game.get_balls().size() == 1, "and goes in once it's over")

	_face("Red Tape")
	var held := game.spawn_ball(64, Vector2(360, Game.BIN_TOP + 60))
	held.linear_velocity = Vector2(0, Game.HARDEST_DROP)
	await _seconds(1.5)
	var tape_y: float = game.boss._ends(game)[0].y
	check(held.position.y < tape_y, "Red Tape holds a hard-thrown ball in the top half")
	for i in game.boss.MERGES:
		game.boss.on_merge(game, held, [])
	await _seconds(1.5)
	check(held.position.y > tape_y + 100, "and drops it once you've merged enough")
	game.start_day(5)
	await _seconds(0.1)
	check(game.today_only.is_empty(), "nothing of a boss stays on the page the next day")


func _face(title: String) -> void:
	game.week_bosses[0] = item(title)
	game.start_day(4)
	game.boss_memo = false


func _seconds(count: float) -> void:
	for i in int(count * 60):
		await physics_frame
