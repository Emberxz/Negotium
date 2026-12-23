extends "res://tests/test_base.gd"
## Magnet only pulls pairs that can merge.


func run_tests() -> void:
	for kind in ["junk", "dot", "big"]:
		game.start_day(0)
		await physics_frame
		game.desk_items.assign([item("Magnet")])
		var a := game.spawn_ball(1, Vector2(300, 700), 16 if kind == "big" else 0)
		var b := game.spawn_ball(1, Vector2(420, 700), 16 if kind == "big" else 0, kind == "dot")
		b.junk = kind == "junk"
		a.gravity_scale = 0.0  # So only the magnet could bring them together.
		b.gravity_scale = 0.0
		await create_timer(2.0).timeout
		check(a.position.distance_to(b.position) > 100.0, "no pull on a %s pair" % kind)
