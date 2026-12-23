extends "res://tests/test_base.gd"
## Balls from 128 up have looks of their own, and a run's new biggest number gets a shout.


func run_tests() -> void:
	var looks := {}
	for number in [128, 256, 512, 1024, 2048]:
		looks[BigPaper.color(number)] = true
	check(looks.size() == 5 and BigPaper.color(8192) == BigPaper.color(2048), "each big size has its own color")
	var board := Node2D.new()
	var drawn := [0]
	board.draw.connect(func():
		for number in [128, 256, 512, 1024, 2048, 16384]:
			Doodle.paper_ball(board, Vector2(360, 600), Ball.radius_for(number), number, 1)
			drawn[0] += 1)
	root.add_child(board)
	await process_frame
	await process_frame
	check(drawn[0] == 6, "they all draw")
	var juice: Juice = game.get_children().filter(func(child): return child is Juice)[0]
	game.start_day(0)
	spawn_twins(64)
	await wait_for(func(): return juice.best == 128)
	check(juice.shouts.any(func(news): return news.words == "New best: 128!"), "a new biggest number is shouted")
