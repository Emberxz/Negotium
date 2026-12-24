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
	check(game.synergy() == 2.0 and _blanks() == 2, "cake: +1 Synergy, 2 blanks")
	_event("printer", true)
	check(game.papers_left == Game.PAPERS_PER_DAY + 4 and game.get_balls().any(func(ball): return ball.junk), "printer: +4 papers, 1 scrap")
	game.start_day(3)
	check(game.papers_left == Game.PAPERS_PER_DAY and game.synergy() == 1.0, "only for that one day")

	_event("overtime", true)
	check(game.day_quota() == int(game.quota(2) * 1.3), "overtime: a bigger quota")
	game.output = game.day_quota()
	game.end_day()
	game.mail.drop(game.mail.mystery)  # The first quota met brings mail, which has to be opened before you can take anything.
	game.mail.open()
	game.mail.close()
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

	await _second_choices()

	game.desk_items.assign([item("Stapler")])
	game.start_day(1)
	office.show_event("swap")
	office.choose(true)
	check(game.desk_items.is_empty() and office.choices.size() == 3 and "Stapler" not in office.choices, "swap: lose one, 3 to pick")
	office.tap(office._pick_rect(2).get_center())
	check(game.desk_items.size() == 1 and game.day == 2, "and pick one")
	game.start_run()
	check(office.used.is_empty() and office.pending.is_empty(), "a new run forgets them")


## The second button of every event, with both ways each chance one can go.
func _second_choices() -> void:
	var office: OfficeEvent = game.office
	game.desk_items.clear()
	game.memos.clear()
	_event("shift", false)
	check(game.papers_left == Game.PAPERS_PER_DAY + 1, "a thing of your own: +1 paper")
	game.clips = 5
	_event("printer", false)
	check(game.clips == 7, "walking past the printer: +2 clips")
	_event("swap", false)
	check(game.synergy() == 1.5, "chained to the desk: +0.5 Synergy")
	_event("overtime", false)
	check(game.day_quota() == int(game.quota(2) * 0.9) and office.picks == 0, "lost form: a 10% smaller quota")
	game.clips = 0
	_event("intern", false)
	check(game.clips == 3 and _blanks() == 2, "intern practice: 3 clips, 2 blanks")

	var gary := _both_ways("lottery", func(): return game.clips - 10)
	check(gary.keys().all(func(change): return change in [2, -1]) and gary.size() == 2, "backing Gary: 1 to play, 3 back or nothing")
	var jar := _both_ways("coffee", func(): return [game.clips - 10, office.pending.get("synergy", 0.0), office.pending.get("blanks", 0)])
	check(jar.size() == 2 and jar.has([0, 1.0, 0]) and jar.has([0, 0.0, 2]), "jar coffee: +1 Synergy or 2 blanks")
	var duck := _both_ways("video", func(): return [game.clips - 10, office.pending.get("papers", 0)])
	check(duck.size() == 2 and duck.has([3, 0]) and duck.has([0, -1]), "ducking: 3 clips or 1 fewer paper")

	await _bet({}, false, 9, "a lost small bet costs 1")
	await _bet({}, true, 12, "a won small bet pays 2")
	await _bet({bet = 16, note = "Bet with Kim: make a 16"}, false, 7, "a bet saved by an older game still costs 3")
	await _bet({bet = 16, note = "Bet with Kim: make a 16"}, true, 16, "and still pays 6")

	for id in OfficeEvent.EVENTS:
		for a in [true, false]:
			game.desk_items.assign([item("Stapler")])
			game.memos.assign([item("Shred")])
			game.start_day(1)
			game.clips = 10
			office.pending = {}
			var before := _holdings()
			office.show_event(id)
			office.choose(a)
			check(office.step == "pick" or office.pending != {} or office.today != {} or _holdings() != before, "%s %s does something" % [id, "a" if a else "b"])
			office.pending = {}
	game.desk_items.clear()
	game.memos.clear()
	office.used.clear()


## Takes the second button over and over until luck has gone both ways, keeping each different outcome.
func _both_ways(id: String, outcome: Callable) -> Dictionary:
	var seen := {}
	for i in 40:
		game.start_day(1)
		game.clips = 10
		game.office.pending = {}
		game.office.show_event(id)
		seed(i)
		game.office.choose(false)
		check(game.office.step == "done" and game.office.result != "", "%s says how it went" % id)
		seen[outcome.call()] = true
		game.office.leave()
		if seen.size() == 2:
			break
	return seen


## Settles a bet on Wednesday, starting from 10 clips. An empty one means taking the small bet now.
func _bet(saved: Dictionary, win: bool, clips: int, what: String) -> void:
	game.start_day(1)
	game.clips = 10
	if saved.is_empty():
		game.office.show_event("bet")
		game.office.choose(false)
	else:
		game.office.pending = saved.duplicate()
		game.start_day(2)
	if win:
		spawn_twins(8 if saved.is_empty() else 16)
		await wait_for(func(): return game.office.today.has("won") and game.get_balls().size() == 1)
	game.clips = 10
	game.output = game.day_quota()
	game.end_day()
	check(game.clips - Closet.clips_for(game.final_score(), game.day_quota()) == clips, what)


func _holdings() -> Array:
	return [game.clips, game.memos.size(), game.special_papers.size(), game.courses.map(func(course): return course.level), game.courses.size()]


func _blanks() -> int:
	return game.stack.filter(func(paper): return paper.special == "Blank").size()


## Shows this event on a Tuesday, takes a side, and moves to Wednesday.
func _event(id: String, a: bool) -> void:
	game.start_day(1)
	game.office.show_event(id)
	game.office.choose(a)
