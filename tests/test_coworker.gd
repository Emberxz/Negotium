extends "res://tests/test_base.gd"
## The margin coworker's moods.


func run_tests() -> void:
	var coworker: Coworker = game.get_children().filter(func(child): return child is Coworker)[0]
	game.start_day(0)
	check(coworker.current_mood() in ["idle", "sip"], "idle on a quiet morning")
	coworker.clock = coworker.next_surprise
	coworker._process(0.0)
	check(coworker.mood == "stretch", "now and then they stretch when nothing is going on")
	coworker.reaction_left = 0.0
	game.happened.emit("miss", {number = 1, special = "", spot = Vector2.ZERO, power = 0.0})
	check(coworker.current_mood() == "wince", "winces at a miss")
	game.happened.emit("quota_reached", {})
	game.happened.emit("miss", {number = 1, special = "", spot = Vector2.ZERO, power = 0.0})
	check(coworker.current_mood() == "party", "a party isn't spoiled by a miss")
	game.happened.emit("run_over", {won = false, reason = ""})
	check(coworker.current_mood() == "slump", "slumps when the run is lost")
	game.start_day(4)
	check(coworker.current_mood() == "nervous", "nervous on a boss day")
	game.start_day(0)
	game.spawn_ball(8, Vector2(360, Game.BIN_TOP + 30)).freeze = true
	await wait_for(func(): return coworker.scared)
	check(coworker.current_mood() == "panic", "panics when a ball rests near the rim")
