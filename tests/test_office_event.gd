extends "res://tests/test_base.gd"
## The Tuesday office events.


func run_tests() -> void:
	var office: OfficeEvent = game.office
	game.start_day(0)
	game.output = game.day_quota()
	game.end_day()
	office.next_day()
	check(not office.visible and game.day == 1, "no event after Monday")
	game.output = game.day_quota()
	game.end_day()
	office.next_day()
	check(office.visible and game.day == 1 and game.offers.is_empty() and office.used == [office.event], "one after Tuesday's drawer")
	office.tap(OfficeEvent.BUTTON_B.get_center())
	if office.step == "done":
		office.tap(OfficeEvent.BUTTON_B.get_center())
	check(not office.visible and game.day == 2, "choosing moves on to Wednesday")

	game.clips = 0
	check(not office.possible("lottery") and not office.possible("bet") and not office.possible("swap")
			and not office.possible("intern"), "only offered when both choices are possible")
	office.used = OfficeEvent.EVENTS.keys().filter(func(id): return id != "cake")
	game.start_day(1)
	office.next_day()
	check(office.event == "cake", "never the same one twice")

	_event("shift", true)
	check(game.clips == 6 and game.papers_left == Game.PAPERS_PER_DAY - 3, "covering: 6 clips, 3 fewer papers")
	_event("cake", true)
	var blanks: int = game.stack.filter(func(paper): return paper.special == "Blank").size()
	check(game.synergy() == 2.0 and blanks == 2, "cake: +1 Synergy, 2 blanks")
	_event("printer", true)
	check(game.papers_left == Game.PAPERS_PER_DAY + 4 and game.get_balls().any(func(ball): return ball.junk), "printer: +4 papers, 1 scrap")
	game.start_day(3)
	check(game.papers_left == Game.PAPERS_PER_DAY and game.synergy() == 1.0, "only for that one day")

	_event("overtime", true)
	check(game.day_quota() == int(game.quota(2) * 1.3), "overtime: a bigger quota")
	game.output = game.day_quota()
	game.end_day()
	var count := game.desk_items.size() + game.memos.size() + game.courses.size() + game.special_papers.size()
	game.drawer_seconds = 1.0
	game._tap_after_day(game._offer_rect(0).get_center())
	check(game.day == 2 and game.day_over and not game.offers.is_empty(), "the drawer stays open")
	game._tap_after_day(game._offer_rect(0).get_center())
	check(game.day == 3 and game.desk_items.size() + game.memos.size() + game.courses.size() + game.special_papers.size() >= count + 1,
			"for a second pick")

	game.desk_items.clear()  # The overtime picks could be a Piggy Bank, which pays clips.
	game.clips = 5
	_event("bet", true)
	game.output = game.day_quota()
	game.end_day()
	check(game.clips == 2 + Closet.clips_for(game.final_score(), game.day_quota()), "a lost bet costs 3")
	_event("bet", true)
	var before := game.clips
	spawn_twins(8)
	await wait_for(func(): return office.today.has("won"))
	game.output = game.day_quota()
	game.end_day()
	check(game.clips == before + 6 + Closet.clips_for(game.final_score(), game.day_quota()), "a won bet pays 6")

	game.desk_items.assign([item("Stapler")])
	game.start_day(1)
	office.show_event("swap")
	office.choose(true)
	check(game.desk_items.is_empty() and office.choices.size() == 3 and "Stapler" not in office.choices, "swap: lose one, 3 to pick")
	office.tap(office._pick_rect(2).get_center())
	check(game.desk_items.size() == 1 and game.day == 2, "and pick one")
	game.start_run()
	check(office.used.is_empty() and office.pending.is_empty(), "a new run forgets them")


## Shows this event on a Tuesday, takes a side, and moves to Wednesday.
func _event(id: String, a: bool) -> void:
	game.start_day(1)
	game.office.show_event(id)
	game.office.choose(a)
