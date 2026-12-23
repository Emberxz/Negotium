extends "res://tests/test_base.gd"
## Every boss's caricature draws, and so does the fallback for a boss without one.


func run_tests() -> void:
	var board := Node2D.new()
	var drawn := [0]
	var titles := Catalog.new_items(Catalog.BOSSES).map(func(boss): return boss.title) + ["Somebody New"]
	board.draw.connect(func():
		for title in titles:
			for size in [12.0, 62.0]:
				BossDoodles.face(board, title, Vector2(360, 600), size)
				drawn[0] += 1)
	root.add_child(board)
	await process_frame
	await process_frame
	check(drawn[0] == titles.size() * 2, "every boss face draws, big and small")
