extends "res://tests/test_base.gd"
## Items unlocked by awards: the mail that brings them, saves from before there were any, and what each one does.

const BandBall := preload("res://game/items/rubber_band_ball.gd")
const FROM_THE_START := 53  # Items and upgrades in the game before any were unlocked. Nobody may ever lose one.


func run_tests() -> void:
	var everyone := (Catalog.new_items() + Catalog.new_items(Catalog.UPGRADES)).filter(func(each): return each.goal == "")
	check(everyone.size() == FROM_THE_START, "everything that used to be free still is")
	var goals := []
	for each in Catalog.prizes():
		if each.goal != "":
			check(not Awards.named(each.goal).is_empty() and each.goal not in goals, "%s has an award of its own" % each.title)
			goals.append(each.goal)
	for award in Awards.LIST:
		check(not award.secret or award.hint != "", "%s has a hint if it's secret" % award.name)
	_old_saves()
	await _mail()
	_daily()
	await _drawer()
	await _keepsakes()
	await _items()


## What live players have on their phones today.
func _old_saves() -> void:
	var all := FROM_THE_START
	for old in [
		{},  # Never saved anything.
		{"settings": {"sound": false}},
		{"career": {"last_title": 0}},
		{"career": {"version": 1, "highest": 3, "last_title": 2, "best_overtime": 2}, "lifetime": {"papers": 812}, "bins": {"choice": "wicker"},
			"collection": {"unlocked": ["award:first_day", "award:chain_5", "award:ball_64", "award:last_paper", "pair:Break room"]}, "tips": {"seen": ["throw"]}},
	]:
		var file := ConfigFile.new()
		for section in old:
			for key in old[section]:
				file.set_value(section, key, old[section][key])
		file.save(Career.save_path)
		var pool := Catalog.available().size() + Catalog.available(Catalog.UPGRADES).size()
		check(pool == all, "a save with %s has every old item" % [old.keys()])
	check(Career.highest() == 3 and Bins.chosen() == "wicker", "titles and the picked bin stay")
	check(InterOfficeMail.waiting().map(func(each): return each.title) == ["Yo-yo", "Carbon Paper", "Fax Machine", "Desk Lamp"],
			"awards earned before the items existed still bring them")
	var fresh := Awards.new()
	game.add_child(fresh)
	check(fresh.lifetime.papers == 812 and fresh.lifetime.projects == 0, "the count of papers thrown carries on")
	fresh.free()


func _mail() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Career.save_path))
	var mail: InterOfficeMail = game.mail
	game.start_run()
	game.output = game.day_quota()
	game.end_day()
	check(mail.due < 0.0 and not InterOfficeMail.waiting().is_empty(), "the first night is left alone, but its mail is kept")
	game.start_day(1)
	game.output = game.day_quota()
	game.end_day()
	check(not mail.visible, "the drawer opens before the mail comes")
	await wait_for(func(): return mail.visible)
	check(mail.visible and mail.item.title == "Yo-yo", "the first day's award brings the Yo-yo")
	game.awards.show_slip("Award earned", "Waiting")
	var slips := game.awards.waiting.size()
	for i in 200:
		await process_frame
	check(game.awards.waiting.size() == slips, "slips wait until the envelope is gone")
	check(not Collection.found("item:Yo-yo"), "it isn't yours until you open it")
	mail.tap(Vector2(360, 600))
	check(Collection.found("item:Yo-yo") and game.offers[-1].title == "Yo-yo" and mail.where.contains("today"), "opening it puts it in today's drawer")
	mail.tap(Vector2(100, 100))
	check(mail.visible, "a stray tap doesn't close it")
	mail.tap(InterOfficeMail.NICE.get_center())
	check(not mail.visible, "the button does")
	check(Catalog.available().any(func(each): return each.title == "Yo-yo"), "and it can turn up from now on")

	Collection.unlock("award:chain_5")
	Collection.unlock("award:ball_64")
	game.start_day(2)
	game.output = game.day_quota() * 2
	game.end_day()
	check(mail.due < 0.0, "there's a night off after each envelope")
	game.start_day(3)
	game.output = game.day_quota() * 2
	game.end_day()
	await wait_for(func(): return mail.visible)
	var first := mail.item.title
	game.start_day(4)
	game.boss_memo = false
	check(not mail.visible and first in InterOfficeMail.waiting().map(func(each): return each.title), "mail you never opened comes again")
	while game.desk_items.size() < game.desk_slots():
		game.desk_items.append(item("Stapler"))
	mail.drop(item("Fax Machine"))
	mail.open()
	check(mail.where.contains("from now on"), "one that can't go in the drawer says where to look instead")
	mail.close()
	game.desk_items.clear()

	game.start_day(4)
	game.boss_memo = false
	game._lose("Coffee Spill beat you")
	check(Awards.PREFIX + "bad_friday" in Collection.unlocked(), "losing to a boss earns something too")

	var locked := Home.entry_words(Collection.entries("Desk").filter(func(each): return each.name == "Vending Machine")[0])
	check(locked.name == "???" and locked.goal.contains("10 things") and locked.progress == Vector2i(0, 10), "a locked item shows its goal and progress, not its name")
	var secret := Home.entry_words(Collection.entries("Desk").filter(func(each): return each.name == "Goldfish")[0])
	check(secret.goal.contains("hint") and not secret.goal.contains("Miss the bin"), "a secret goal only gives a hint")
	check(not RunReport.next_goal().is_empty(), "the report has something to aim for")
	game.awards.lifetime.projects = 4
	game.happened.emit("project", {goal = "big16"})
	check(Awards.PREFIX + "projects" in Collection.unlocked(), "the 5th side project earns Side hustle")


## Ends this day on a new run whose only mail is what this award brings.
func _night(award: String, day := 1) -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Career.save_path))
	for each in Awards.LIST:  # Everything else has been found, so nothing the day earns adds mail of its own.
		if each.id != award:
			Collection.unlock(Collection.ITEM + Collection.prize_of(each.id))
	Collection.unlock(Awards.PREFIX + award)
	game.start_run()
	game.start_day(day)
	game.boss_memo = false
	game.output = game.day_quota()


func _offered(title: String) -> int:
	return game.offers.filter(func(each): return each.title == title).size()


func _tap(spot: Vector2) -> void:
	game._tap_after_day(spot)


## The drawer's ???, from the moment it opens to the moment the envelope fills it in.
func _drawer() -> void:
	var mail: InterOfficeMail = game.mail
	_night("ball_64")
	game.end_day()
	var offers := game.offers.duplicate()
	check(mail.mystery and mail.mystery.title == "Carbon Paper" and offers.size() == 3 and offers[-1] == mail.mystery, "the ??? is there as the drawer opens, over the item that's coming")
	await wait_for(func(): return game.drawer_seconds >= Game.DRAWER_SECONDS)
	game.upgrades.append(item("Supply Closet"))
	for spot in [game._offer_rect(2).get_center(), game._offer_rect(0).get_center(), game._skip_rect().get_center(), game._reroll_rect().get_center()]:
		_tap(spot)
	check(not mail.visible and game.offers == offers and game.day == 1 and game.day_over and game.special_papers.is_empty(), "before the envelope lands you can't take, skip or re-roll")
	await wait_for(func(): return mail.visible)
	check(mail.item == mail.mystery, "the envelope that lands is the one the ??? is waiting for")
	game.run_save.resume()
	check(mail.mystery == null and not mail.visible and not game.day_over and mail.due < 0.0, "closing the app with the envelope on screen goes back to the morning, with no ???")
	game.output = game.day_quota()
	game.end_day()
	check(mail.mystery and mail.mystery.title == "Carbon Paper", "and tonight brings the same thing again")
	game.run_save.resume()
	check(mail.mystery == null and mail.due < 0.0, "so does closing it before the envelope")
	game.output = game.day_quota()
	game.end_day()
	await wait_for(func(): return mail.visible)
	mail.tap(Vector2(360, 600))
	check(mail.mystery == null and _offered("Carbon Paper") == 1 and mail.where.contains("today"), "opening it fills the ??? in")
	mail.tap(InterOfficeMail.NICE.get_center())
	_tap(game._offer_rect(2).get_center())
	check(game.special_papers.size() == 1 and game.special_papers[0].title == "Carbon Paper", "and then it can be taken")

	_night("ball_64")
	game.end_day()
	mail.drop(mail.mystery)
	mail.open()
	game.run_save.resume()
	check(mail.mystery == null and Collection.found("item:Carbon Paper"), "closing the app after opening it keeps the item")
	game.output = game.day_quota()
	game.end_day()
	check(mail.mystery == null and InterOfficeMail.waiting().is_empty(), "and leaves no ??? behind")

	_night("ball_64")
	game.offers = [item("Stapler"), item("Carbon Paper"), item("Coffee Mug")] as Array[Item]
	mail.due = 1.0
	mail.hide_in_drawer()
	check(game.offers[1] == mail.mystery and _offered("Carbon Paper") == 1 and game.offers[2].title == "Coffee Mug", "one that's in the drawer already is hidden where it is")

	for night in [["first_week", "a contract"], ["papers_1000", "a keepsake"]]:
		_night(night[0])
		game.end_day()
		check(mail.due >= 0.0 and mail.mystery == null, "there's no ??? on a night that brings %s" % night[1])
	_night("first_day")
	while game.desk_items.size() < game.desk_slots():
		game.desk_items.append(item("Stapler"))
	game.end_day()
	check(mail.due >= 0.0 and mail.mystery == null, "nor when there's no room on the desk")
	_night("first_day")
	Daily.date = "2026-01-01"
	game.end_day()
	check(mail.mystery == null, "nor on the daily")
	Daily.date = ""
	_night("first_day", 0)
	mail.last_night = 0
	game.end_day()
	check(mail.due < 0.0 and mail.mystery == null, "nor on a night without mail")

	var upgrade: Item = Catalog.new_items(Catalog.UPGRADES).filter(func(each): return each.goal != "")[0]
	_night(upgrade.goal)
	game.end_day()
	check(mail.due >= 0.0 and mail.mystery == null, "an office upgrade isn't hidden on a usual night")
	_night(upgrade.goal, 4)
	game.output = 100000
	game.end_day()
	check(mail.mystery and mail.mystery.title == upgrade.title and game.offers.all(func(each): return each.kind == "Office upgrade"), "but it is after a Friday boss")
	await wait_for(func(): return mail.visible)
	mail.tap(Vector2(360, 600))
	mail.tap(InterOfficeMail.NICE.get_center())
	_tap(game._offer_rect(game.offers.size() - 1).get_center())
	check(game.owns(upgrade.title), "and can be taken once it's open")
	_night("first_day", 4)
	game.output = 100000
	game.end_day()
	check(mail.due >= 0.0 and mail.mystery == null, "a usual item isn't hidden among the upgrades")

	_night(upgrade.goal, Game.WEEKS * Game.DAYS.size() - 1)
	game.output = 10000000
	game.end_day()
	check(game.run_over and mail.mystery == null and mail.due > 1.0, "a won month has no drawer, so no ???")
	game.work_overtime()
	check(mail.mystery and mail.due <= InterOfficeMail.WAIT, "Overtime's drawer has one, and its envelope comes at once")
	mail.drop(mail.mystery)
	mail.open()
	mail.close()
	game.start_run()


func _keepsakes() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Career.save_path))
	var home: Home = load("res://game/home.tscn").instantiate()
	root.add_child(home)
	var mouse := home.mouse
	Collection.unlock("item:Mouse Hole")  # What this award brought before the Computer Mouse.
	Collection.unlock("award:big_dot")
	check(InterOfficeMail.waiting().map(func(each): return each.title) == [HallMouse.TITLE], "someone with its award still gets the Computer Mouse")
	await create_timer(HallMouse.FIRST_WAIT + 0.3).timeout
	check(not mouse.visible and mouse.age < 0.0, "there's no mouse until you've earned it")
	Collection.unlock("item:" + HallMouse.TITLE)
	home.queue_redraw()
	await create_timer(HallMouse.FIRST_WAIT + 0.6).timeout
	check(mouse.visible and mouse.age > 0.0, "it crosses soon after the hallway opens")
	home.tap(Home.FLOOR_BIN)
	await process_frame
	await process_frame
	check(home.screen == "bins" and not mouse.visible and mouse.age < 0.0, "the bins open while it runs, and it stops for the page")
	home.screen = "hallway"
	await process_frame
	await process_frame
	home.tap(Vector2(300, 1100))
	check(mouse.age < 0.0, "a tap on the bare floor does nothing")
	for side in 2:
		var end := mouse._at(mouse._head() - HallMouse.CORD)
		check(end.x > 0.0 and end.x < 720.0 and not Home.FLOOR_BIN_TAP.has_point(end) and not Home.NEW_RUN.has_point(end), "the end of its cord is in view, clear of the buttons")
		home.tap(end)
		check(mouse.age >= 0.0 and home.screen == "hallway", "a tap there sends it across")
		var highest := 9999.0
		var lowest_by_words := 0.0
		while mouse.age >= 0.0:
			await process_frame
			var nose := mouse._at(mouse._head())
			highest = minf(highest, nose.y)
			if nose.x > 60.0 and nose.x < 516.0:
				lowest_by_words = maxf(lowest_by_words, nose.y)
		check(highest > Home.FLOOR_Y and lowest_by_words < Home.FLOOR_Y + 30.0, "it stays on the floor, above the doormat's words and the bin")
		check(mouse._at(mouse._head() - HallMouse.CORD).distance_to(end) > 600.0, "and ends up on the other side")
	await process_frame
	await process_frame
	var drawn := [0]
	for part in [home, mouse]:
		part.draw.connect(func(): drawn[0] += 1)
	for i in 120:
		await process_frame
	check(drawn[0] == 0, "then nothing is drawn while it waits")
	mouse.run()
	await create_timer(0.8).timeout
	home.set_process(false)  # So the door doesn't really change the scene.
	home.tap(Home.DOOR.get_center())
	check(home.clocking >= 0.0, "the door works while it runs")
	RunSave.wanted = false
	var before := Collection.found_count()
	Collection.unlock("item:Gone Keepsake")  # Saves can hold prizes that have since left the game.
	Collection.unlock("award:clean")
	check(Collection.found_count() == before + 1, "a prize that's gone from the game isn't counted, only the award")
	check(not InterOfficeMail.waiting().any(func(each): return each.goal == "clean"), "an award without a prize sends no mail")
	var award := Home.entry_words(Collection.entries("Awards").filter(func(each): return each.name == "Spotless")[0])
	check(award.prize == "" and award.goal == "", "and its card doesn't promise one")
	home.screen = "collection"
	home.tab = "Perks"
	home.queue_redraw()
	await process_frame
	home.free()


func _daily() -> void:
	var before := Catalog.available().size()
	Daily.begin("2026-12-24")
	check(before < Catalog.ITEMS.size() and Catalog.available().size() == Catalog.ITEMS.size(), "a daily uses every item, whatever you've unlocked")
	Daily.end()


func _day(titles: Array, day := 0) -> void:
	game.start_run()
	game.desk_items.assign(titles.map(item))
	game.start_day(day)
	game.boss_memo = false


func _items() -> void:
	_day(["Yo-yo", "Dartboard"])
	var left := game.papers_left
	game.desk_items[1].streak = 7
	check(is_equal_approx(game.synergy(), 1.35), "7 in a row on the Dartboard is +0.35 Synergy")
	for miss in 2:
		game.paper_number = 4
		game.paper_special = "Glitter Paper"
		game.throw(Vector2.ZERO)
		game._land(game.flight)
		game.flight = {}
		if miss == 0:
			check(game.papers_left == left and game.paper_number == 4 and game.paper_special == "Glitter Paper", "the Yo-yo brings the first miss back")
	check(game.papers_left == left - 1, "but only the first")
	check(game.synergy() == 1.0, "a miss clears the Dartboard")

	_day(["Fax Machine", "Rubber Band Ball"])
	for merge in 5:
		var a := game.spawn_ball(2, Vector2(300, 700))
		game.combine(a, game.spawn_ball(2, Vector2(340, 700)), 4)
		check(game.get_balls().size() == merge + 1 + int(merge >= 3), "merge %d %s" % [merge + 1, "has had its fax" if merge >= 3 else "gets no fax"])
	check(is_equal_approx(game.synergy(), 1.2), "a chain of 5 adds a rubber band")
	game.desk_items[1].bands = BandBall.MOST_BANDS
	game.chain = BandBall.LENGTH
	game.desk_items[1].on_merge(game, null, [])
	check(is_equal_approx(game.synergy(), 3.0), "and the bands stop at +2")

	_day(["Filing Cabinet"])
	game.spawn_ball(256, Vector2(360, 700))
	game.spawn_ball(1, Vector2(360, 500), 8).junk = true
	game.output = game.day_quota()
	game.end_day()
	game.start_day(1)
	check(game.get_balls().map(func(ball): return ball.number) == [64], "the Filing Cabinet brings the biggest ball back at half, 64 at most")
	check(game.desk_items[0].filed == 0, "once")

	_day(["Desk Lamp"])
	var ball := game.spawn_ball(8, Vector2(360, 700))
	check(game.merge_points(ball) == 8, "the Desk Lamp is off in the morning")
	game.papers_left = 2
	check(game.merge_points(ball) == 16, "and doubles merges once the third-last paper is thrown")

	_day(["Gold Watch"], 4)
	game.boss = item("IT Outage")  # Hiring Freeze would switch the watch off.
	check(game.synergy() == 2.0, "the Gold Watch doubles Synergy on a boss day")
	_day(["Gold Watch"])
	check(game.synergy() == 1.0, "and does nothing on others")

	_day(["Goldfish"])
	var next: float = game.desk_items[0].next
	game.run_save.morning()
	game.start_day(1)
	check(game.desk_items[0].mood == next and next in game.desk_items[0].MOODS, "the Goldfish's mood is picked a day ahead, so reloading can't change it")

	_day(["Vending Machine"])
	game.clips = 50
	game.closet.open()
	game.closet.buy(4)  # An office upgrade, which adds no Synergy of its own.
	check(game.stats.bought == 1 and is_equal_approx(game.synergy(), 1.25), "the Vending Machine counts what you buy")
	game.closet.visible = false

	_day(["Lucky Dice"])
	var paid := 0
	ball = game.spawn_ball(8, Vector2(360, 700))
	for roll in 600:
		game.output = 0
		game.desk_items[0].on_merge(game, ball, [])
		paid += int(game.output == 16)
	check(paid > 60 and paid < 150, "Lucky Dice pay out about 1 time in 6: %d of 600" % paid)

	game.start_run()
	game.upgrades.append(item("Long Lunch"))
	game.start_day(0)
	game.output = game.day_quota()
	game.clock_out()
	check(game.carried == 9, "a Long Lunch saves 9 papers")

	game.start_run()
	game.memos.assign([item("Sick Note"), item("Sick Note")])
	game.start_day(4)
	game.boss_memo = false
	game.use_memo(0)
	check(game.memos.size() == 2 and not game.day_over, "no boss accepts a Sick Note")
	game.start_day(0)
	var clips := game.clips
	var awards := Collection.unlocked().filter(func(id): return id.begins_with(Awards.PREFIX)).size()
	game.side.goal = "nomiss"
	game.side.progress = 0
	game.side.done = false
	game.use_memo(0)
	check(game.clips == clips and game.side.progress == 0
			and Collection.unlocked().filter(func(id): return id.begins_with(Awards.PREFIX)).size() == awards, "a sick day pays no clips, awards or side project")
	check(game.day == 1 and game.memos.size() == 1 and not game.run_over and game.stats.days.size() == 1, "otherwise it's straight on to tomorrow")

	game.start_run()
	game.special_papers.append(item("Carbon Paper"))
	var carbon := game.spawn_ball(4, Vector2(300, 700))
	carbon.special = "Carbon Paper"
	game.combine(carbon, game.spawn_ball(4, Vector2(340, 700)), 8)
	check(game.get_balls().filter(func(each): return each.number == 8).size() == 2, "Carbon Paper copies the ball it makes")

	game.start_run()
	game.special_papers.append(item("Origami Frog"))
	var frog := game.spawn_ball(4, Vector2(260, 820))
	frog.special = "Origami Frog"
	await wait_for(func(): return frog.linear_velocity.length() < 5.0)
	check(frog.get_meta("hops", 0) == 0, "the Origami Frog waits while there's no match")
	game.spawn_ball(4, Vector2(460, 820))
	await wait_for(func(): return game.get_balls().any(func(each): return each.number == 8))
	check(game.get_balls().size() == 1 and game.get_balls()[0].number == 8, "then hops to it")
	var alone := game.spawn_ball(2, Vector2(260, 600))
	alone.special = "Origami Frog"
	var pinned := game.spawn_ball(2, Vector2(460, 480))
	pinned.freeze = true  # Out of reach.
	for i in 900:
		await physics_frame
	check(not is_instance_valid(alone) or alone.special == "", "and gives up after 3 hops")
