extends "res://tests/test_base.gd"
## The Mandatory Meeting lid covers the rim but not the notes and cards.


func run_tests() -> void:
	game.start_day(0)
	var meeting := item("Mandatory Meeting")
	meeting.on_day_start(game)
	check(meeting.lid.get_index() > game.bin_front.get_index() and meeting.lid.get_index() < game.overlay.get_index(),
			"the lid is between the rim and the overlay")
