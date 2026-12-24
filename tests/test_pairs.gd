extends "res://tests/test_base.gd"
## Perfect pairs: two desk items that do something extra together.


func run_tests() -> void:
	var desk_titles := Catalog.new_items().filter(func(each): return each.kind == "Desk item").map(func(each): return each.title)
	for pair in Catalog.new_items(Catalog.PAIRS):
		check(pair.needs.size() == 2 and pair.needs.all(func(title): return title in desk_titles), "%s needs two real desk items" % pair.title)

	_desk(["Coffee Mug"])
	check(game.working_pairs().is_empty() and game.papers_left == Game.PAPERS_PER_DAY, "half a pair does nothing")
	_desk(["Coffee Mug", "Water Cooler"])
	check(game.papers_left == Game.PAPERS_PER_DAY + 2, "Break Room gives 2 more papers")
	check(Pair.PREFIX + "Break Room" in Collection.unlocked(), "a pair you've had is in the Hall of fame")
	check(game.awards.waiting.any(func(slip): return slip.name == "Break Room"), "and it's announced the first time")
	game.awards.waiting.clear()
	_desk(["Coffee Mug", "Water Cooler"])
	check(game.awards.waiting.is_empty() and game._pencil_notes().is_empty(), "but not again, and nothing on the page says so")

	_desk(["Magnet", "Stapler"])
	spawn_twins(1)
	await wait_for(func(): return game.stats.merges == 1)
	check(game.output == 2 + 5 + 10, "Heavy Duty adds 10 to every merge")
	_desk(["Houseplant", "Paperweight"])
	var plain: float = (1.0 + game.desk_items[1].synergy_add(game)) * game.desk_items[0].synergy_times(game)
	check(is_equal_approx(game.synergy(), plain * 1.25), "Zen Garden multiplies Synergy by 1.25")
	_desk(["Newton's Cradle", "Metronome"])
	check(is_equal_approx(game.chain_seconds(), 7.0), "Perfect Rhythm makes chains last 7 seconds")
	_desk(["Neat Freak", "Closing Time"])
	game.clips = 0
	game.output = 0
	game.clock_out()
	check(game.clips == 2, "Clean Exit pays 2 clips for clocking out")

	_desk(["Coffee Mug", "Houseplant", "Paperweight"])
	game.week_bosses[0] = item("Hiring Freeze")
	game.start_day(4)
	check(game.working_pairs().is_empty(), "a pair with a half that's off today doesn't work")
	for title in ["Gear", "Gear", "Gear", "Confetti", "Paper Airplane", "Wild Sticky Note", "Envelope of 1s", "Glitter Paper", "Receipt",
			"Rubber Stamp", "Filing 101", "Spreadsheet Training", "Leadership Seminar"]:
		game.take(item(title))
	var notes := game._pencil_notes()
	check(notes[-1].rect.end.x < 720, "a long list of papers and Training still fits on the page")
	check(notes.any(func(note): return note.words == "Gear x3"), "and the same paper three times is written once")


## A new run's Tuesday with just these on the desk.
func _desk(titles: Array) -> void:
	game.start_run()
	for title in titles:
		game.take(item(title))
	game.start_day(1)
