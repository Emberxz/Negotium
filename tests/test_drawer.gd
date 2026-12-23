extends "res://tests/test_base.gd"
## The drawer's offer notes: everything fits and is readable with 2, 3 or 4 offers.


func run_tests() -> void:
	var bottom: float = game._skip_rect().position.y
	for count in [2, 3, 4]:
		var fits := true
		var notes := range(count).map(func(i): return DrawerCards.rect(i, count))
		for i in count:
			fits = fits and notes[i].position.x >= 14 and notes[i].end.x <= 706 and notes[i].end.y <= bottom
			for j in range(i + 1, count):
				fits = fits and not notes[i].intersects(notes[j])
		check(fits, "%d notes sit side by side inside the drawer" % count)
		var cramped := []
		for each in Catalog.new_items() + Catalog.new_items(Catalog.UPGRADES):
			var box := DrawerCards.about_box(notes[0], not each.tags.is_empty())
			var size := DrawerCards.about_size(each.about, box)
			if Doodle.font().get_multiline_string_size(each.about, HORIZONTAL_ALIGNMENT_CENTER, box.size.x, size).y > box.size.y:
				cramped.append(each.title)
		check(cramped.is_empty(), "every description fits one of %d notes at %d px or more %s" % [count, DrawerCards.SMALLEST, cramped])
	game.start_day(0)
	game.output = game.day_quota()
	game.end_day()
	game.drawer_seconds = 1.0
	var wanted: Item = game.offers[1]
	game._tap_after_day(DrawerCards.rect(1, game.offers.size()).get_center())
	check(game.day == 1 and wanted in game.desk_items + game.memos + game.courses + game.special_papers, "tapping a note takes it")
