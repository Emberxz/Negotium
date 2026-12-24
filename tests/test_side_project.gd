extends "res://tests/test_base.gd"
## The weekly side project.


func run_tests() -> void:
	var side: SideProject = game.side
	side.offering = true
	game.start_day(0)
	check(side.goal != "" and side.possible(side.goal, 1), "week 1 starts with a goal you can do")
	check(not side.possible("big32", 1) and not side.possible("chain6", 2) and side.possible("big32", 3), "harder ones come later")
	check(not side.possible("dots", 1), "no dot goal without a dot maker")
	game.desk_items.assign([item("Hole Punch")])
	check(side.possible("dots", 1), "offered once you own one")
	var first := side.goal
	game.start_day(2)
	check(side.goal == first, "the goal lasts the week")
	game.start_day(5)
	check(side.goal != first, "a new Monday brings a different one")

	side.goal = "big16"
	side.done = false
	side.progress = 0
	spawn_twins(8)
	await wait_for(func(): return side.done)
	check(side.done and game.clips == 4, "making a 16 pays 4 clips")
	spawn_twins(8)
	await wait_for(func(): return game.get_balls().size() == 2)
	check(game.clips == 4, "only once")

	side.goal = "chain4"
	side.done = false
	side.progress = 0
	var dot: Ball = game.spawn_dot(360)
	game.happened.emit("merge", {ball = dot, chain = 4, points = 1})
	check(side.done, "a chain of 4 counts when its last merge is two dots")

	game.start_day(6)
	side.goal = "nomiss"
	side.done = false
	side.progress = 1
	side.misses = 1
	game.output = 10000
	game.end_day()
	check(side.progress == 0 and not side.done, "a miss starts the streak over, with no penalty")
	check(not SideProject.NOTE.intersects(Rect2(game.mouth_right() + Game.BIGGER_BIN_WIDEN, Game.BIN_TOP, 0, 400))
			and SideProject.NOTE.end.y < Game.THROW_ZONE_TOP, "the note stays off the bin and the throwing area")
	game.start_run()
	check(side.completed == 0, "a new run starts over")
	check(SideProject.GOALS.keys().all(func(id): return SideProject.goal_lines(id).size() <= SideProject.MOST_LINES),
			"every goal fits on the note")
