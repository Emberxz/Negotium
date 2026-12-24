extends "res://tests/test_base.gd"
## Awards: earned once, saved, shown on a slip and on the report.


func run_tests() -> void:
	spawn_twins(32)
	await wait_for(func(): return _has("ball_64"))
	check(_has("ball_64") and not _has("ball_256"), "making a 64 earns Big paper and nothing bigger")
	check(game.awards.waiting[0].name == "Big paper", "its slip shows")
	game.clock_out()
	check(_has("first_day") and _has("early") and _has("clean"), "a met quota, 6 saved papers and 1 ball left each earn theirs")
	var count: int = game.awards.earned_this_run.size()
	game.start_day(1)
	game.output = game.day_quota()
	game.end_day()
	check(_has("exact"), "finishing exactly on the quota earns To the letter")
	check(game.awards.earned_this_run.size() == count + 1, "an award you have isn't earned again")

	for boss in Catalog.new_items(Catalog.BOSSES):
		game.week_bosses[0] = boss
		game.start_day(4)
		game.output = game.day_quota() * 2
		game.end_day()
	check(_has("all_bosses") and _has("first_week") and _has("bare_desk"), "beating every boss is remembered across runs")
	check(Collection.entries("Awards").size() == Awards.LIST.size(), "the Hall of fame lists every award")
	var code := FileAccess.get_file_as_string("res://game/awards.gd")
	for award in Awards.LIST:
		if not (award.id.begins_with("ball_") or award.id.begins_with("chain_")):
			check(code.contains('_earn("%s")' % award.id) or code.contains(', "%s")' % award.id), "%s can be earned somewhere" % award.name)

	game.start_run()
	check(game.awards.earned_this_run.is_empty(), "a new run's report starts with no new awards")
	game.awards.lifetime.papers = 999
	game.throw(Vector2(0, -3000))
	check(_has("papers_1000"), "the 1,000th paper earns Career in paper")
	Settings.reset_save()
	check(Collection.unlocked().is_empty(), "resetting the save forgets awards")


func _has(id: String) -> bool:
	return Awards.PREFIX + id in Collection.unlocked()
