extends "res://tests/test_base.gd"
## Christmas goes up on December 1 and comes down on the 26th, all at once, without touching the save or moving anything.

const TREE := {month = 12, day = 24}
const GONE := {month = 12, day = 26}


func run_tests() -> void:
	for date in [[11, 30, false], [12, 1, true], [12, 24, true], [12, 25, true], [12, 26, false], [1, 1, false], [11, 5, false]]:
		check(Season.christmas({month = date[0], day = date[1]}) == date[2], "Month %d day %d is %s" % [date[0], date[1], "Christmas" if date[2] else "a normal day"])

	Season.pretend = TREE
	game.start_day(0)
	check(Season.on, "A new day puts the decorations up")
	var draws := [0, 0]
	game.draw.connect(func(): draws[0] += 1)
	game.bin_front.draw.connect(func(): draws[1] += 1)
	Season.pretend = GONE
	await process_frame
	check(Season.on, "Midnight in the middle of a day leaves them all up")
	await _wait(240)
	draws.fill(0)
	await _wait(60)
	check(draws == [0, 0], "A still page with decorations draws nothing (%s)" % [draws])
	game.start_day(1)
	await process_frame
	check(not Season.on and not game.has_meta("christmas"), "The next morning they're gone, and so is their picture")
	check(draws[0] > 0 and draws[1] > 0, "The page and the bin's rim are both drawn again without them")

	var saves := []
	for date in [GONE, TREE]:
		Season.pretend = date
		var home: Home = load("res://game/home.tscn").instantiate()
		root.add_child(home)
		var count := [0]
		home.draw.connect(func(): count[0] += 1)
		await _wait(60)
		count[0] = 0
		await _wait(60)
		check(count[0] == 0, "A still hallway draws nothing on December %d" % date.day)
		home.free()
		seed(5)
		game.start_run()
		game.run_save._write()
		saves.append(FileAccess.get_file_as_string(Career.save_path))
	check(saves[0] != "" and saves[0] == saves[1], "The save is the same with the decorations up")
	Season.pretend = {}


func _wait(frames: int) -> void:
	for i in frames:
		await process_frame
