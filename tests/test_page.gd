extends "res://tests/test_base.gd"
## The page stays in the middle of any screen, and a tap lands on what's drawn there.


func run_tests() -> void:
	for size in [Vector2i(720, 1280), Vector2i(590, 1278), Vector2i(1100, 900)]:
		root.size = size
		await process_frame
		var seen := root.get_visible_rect().size
		check(Page.origin.is_equal_approx(((seen - Page.SIZE) / 2.0).round()) and Page.origin.x >= 0.0 and Page.origin.y >= 0.0,
				"the whole page fits in the middle at %s" % size)
		var tap := InputEventMouseButton.new()
		tap.position = Page.origin + Vector2(100, 200)
		check(game.make_input_local(tap).position.is_equal_approx(Vector2(100, 200)), "a tap lands where it's drawn at %s" % size)
