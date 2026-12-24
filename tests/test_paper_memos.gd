extends "res://tests/test_base.gd"
## Rubber Stamp, Bubble Wrap, Reorg and Promotion Letter.


func run_tests() -> void:
	game.start_day(0)
	var ball: Ball = game.spawn_ball(4, Vector2(360, 800))
	game.memos.assign([item("Promotion Letter")])
	game.use_memo(0)
	check(game.shredding and game.promotion != null, "Promotion Letter waits for a tap")
	game.shred_at(ball.position)
	check(game.get_balls().map(func(b): return b.number) == [8] and game.output == 0, "the tapped ball doubles and scores nothing")
	check(not game.shredding and game.memos.is_empty(), "once")

	var used := []
	game.happened.connect(func(what, _info): if what == "memo": used.append(what))
	for number in [16, 32]:
		used.clear()
		game.start_day(0)
		await physics_frame
		ball = game.spawn_ball(number, Vector2(360, 800))
		ball.approved = true
		game.memos.assign([item("Promotion Letter")])
		game.use_memo(0)
		check(game.shred_at(ball.position) and not game.shredding, "a tap on a %d is answered" % number)
		await physics_frame
		check(_last().number == 32 and _last().approved, "a 16 becomes a 32 and keeps its stamp" if number == 16 else "a 32 is refused")
		check(game.memos.size() == (0 if number == 16 else 1) and game.output == 0, "and the memo is %s" % ("used up" if number == 16 else "kept"))
		check(used.size() == (1 if number == 16 else 0), "a memo counts as used only if it was")
		if number == 32:
			check(game.effects.any(func(effect): return effect.words == "16 or lower!"), "with a hint why")
			game.use_memo(0)
			check(game.shredding and game.promotion != null, "and it can be used again")
	game.memos.clear()

	game.start_day(0)
	await physics_frame
	game.special_papers.assign([item("Rubber Stamp")])
	var under: Ball = game.spawn_ball(4, Vector2(360, 820))
	var stamp: Ball = _stamp(1)
	await wait_for(func(): return stamp.special == "")
	check(under.approved and under.number == 4 and game.output == 0, "Rubber Stamp approves the ball it lands on, and scores nothing yet")

	check(under.stamp_size > 1.0, "and the stamp comes down on it")
	await wait_for(func(): return under.stamp_size == 1.0 and under.squash == 0.0)
	check(under.stamp_size == 1.0 and under.squash == 0.0, "then the ball settles")

	_merge_pair(4, true, false)
	check(game.output == 24, "an approved ball's merge scores x3")
	var paid := game._tally_lines(game.tallies[-1])
	check(paid[-1].words == "x3!" and paid[-1].spot.y + 20 < paid[0].spot.y - 15, "and says so above its points")
	check(not _last().approved, "the new ball isn't approved")
	game.chain_left = 0.0
	game.combine(_last(), game.spawn_ball(8, Vector2(400, 800)), 16)
	check(game.output == 24 + 16, "so the x3 pays once")
	_merge_pair(4, true, true)
	check(game.output == 24, "two approved balls are still x3 once")
	_merge_pair(4, true, false, 3)
	check(game.output == 8 * 4 * 3, "x3 goes on top of the chain")
	game.desk_items.assign([item("Calculator")])
	_merge_pair(4, true, false)
	check(game.output == 36, "and the Calculator adds half of all of it")
	game.desk_items.clear()

	game.start_day(0)
	await physics_frame
	game.spawn_ball(1, Vector2(360, 820))
	_stamp(1)
	await wait_for(func(): return game.output > 0)
	check(game.output == 6, "a stamp that lands on its own number approves it, then merges with it for x3")

	game.start_day(0)
	await physics_frame
	var wild: Ball = game.spawn_ball(4, Vector2(360, 820))
	wild.wild = true
	var junk: Ball = game.spawn_ball(1, Vector2(300, 820), Game.SCRAP_SIZE)
	junk.junk = true
	junk.freeze = true
	stamp = _stamp(1)
	stamp.position = Vector2(300, 760)
	stamp.freeze = true
	await physics_frame
	await physics_frame
	check(not junk.approved and not wild.approved, "it skips junk and wild balls")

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


func _stamp(number: int) -> Ball:
	var ball: Ball = game.spawn_ball(number, Vector2(360, 700))
	ball.special = "Rubber Stamp"
	return ball


## Merges two balls on an empty day, after this many quick merges.
func _merge_pair(number: int, first: bool, second: bool, chain := 0) -> void:
	game.start_day(0)
	game.chain = chain
	game.chain_left = 2.0 if chain else 0.0
	var a: Ball = game.spawn_ball(number, Vector2(300, 800))
	var b: Ball = game.spawn_ball(number, Vector2(340, 800))
	a.approved = first
	b.approved = second
	game.combine(a, b, number * 2)


## The ball made last.
func _last() -> Ball:
	return game.get_balls()[-1]
