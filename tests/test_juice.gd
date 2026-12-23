extends "res://tests/test_base.gd"
## The juice: scraps are capped and clear themselves away, merged balls spring back to round,
## and the page nudge only moves the view and always comes back.


func run_tests() -> void:
	var juice: Juice = game.get_children().filter(func(child): return child is Juice)[0]
	game.start_day(0)
	for i in 10:
		juice._burst(Vector2(360, 600), 30, Color.WHITE)
	check(juice.scraps.size() == Juice.MOST_SCRAPS, "scraps are capped")
	spawn_twins(32)
	await wait_for(func(): return not juice.pops.is_empty())
	var ball: Ball = juice.pops[0].ball
	await process_frame
	await process_frame
	check(ball.squash != 0.0, "a merged ball squashes")
	check(ball.get_child(0).scale == Vector2.ONE, "its collision shape doesn't")
	check(juice.nudge_left > 0.0, "a big merge nudges the page")
	await wait_for(func(): return juice.scraps.is_empty() and juice.pops.is_empty() and juice.stamp_age < 0.0)
	check(juice.scraps.is_empty() and ball.squash == 0.0, "scraps fall away and the ball is round again")
	check(root.canvas_transform == Transform2D(0.0, Page.origin), "the page comes back to where it was")
