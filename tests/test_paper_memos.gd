extends "res://tests/test_base.gd"
## Rubber Stamp, Bubble Wrap, Reorg and Promotion Letter.


func run_tests() -> void:
	game.start_day(0)
	var ball: Ball = game.spawn_ball(4, Vector2(360, 800))
	game.memos.assign([item("Promotion Letter")])
	game.use_memo(0)
	check(game.shredding and game.promoting, "Promotion Letter waits for a tap")
	game.shred_at(ball.position)
	check(game.get_balls().map(func(b): return b.number) == [8] and game.output == 8, "the tapped ball doubles and scores")
	check(not game.shredding, "once")

	game.start_day(0)
	await physics_frame
	game.special_papers.assign([item("Rubber Stamp")])
	var under: Ball = game.spawn_ball(4, Vector2(360, 820))
	var stamp: Ball = game.spawn_ball(1, Vector2(360, 700))
	stamp.special = "Rubber Stamp"
	await wait_for(func(): return stamp.special == "")
	check(game.get_balls().any(func(b): return b.number == 8), "Rubber Stamp raises the ball it lands on")

	game.start_day(0)
	await physics_frame
	game.special_papers.assign([item("Bubble Wrap")])
	under = game.spawn_ball(4, Vector2(330, 820))
	var wrap: Ball = game.spawn_ball(1, Vector2(360, 700))
	wrap.special = "Bubble Wrap"
	await wait_for(func(): return wrap.special == "")
	await physics_frame
	check(under.linear_velocity.length() > 100, "Bubble Wrap pushes its neighbors once")

	game.start_day(0)
	await physics_frame
	ball = game.spawn_ball(4, Vector2(360, 820))
	game.memos.assign([item("Reorg")])
	game.use_memo(0)
	await physics_frame
	check(ball.linear_velocity.y < -200, "Reorg shakes the bin")
