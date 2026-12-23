extends "res://tests/test_base.gd"
## Using Shred on an empty bin doesn't stop you throwing.


func run_tests() -> void:
	game.start_day(0)
	game.memos.assign([item("Shred")])
	game.use_memo(0)
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = Page.origin + game.THROW_SPOT + (Vector2.ZERO if pressed else Vector2(0, -200))
		game._unhandled_input(event)
	check(not game.flight.is_empty(), "you can still throw")
	check(game.shredding, "and Shred is still waiting for a ball")
