extends Node
## Passes taps to the "Head to the hallway?" note. The game under it is paused, so it can't take them itself.


func _unhandled_input(event: InputEvent) -> void:
	var game: Game = get_parent()
	if game.leaving and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		game.tap_leave_note(game.make_input_local(event).position)
