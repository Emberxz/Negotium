extends "res://tests/test_base.gd"
## The contracts a run can be on: how you get one, what each changes, and that it's kept with the run.


func run_tests() -> void:
	await _picking()
	_part_time()
	_double_shift()
	await _freelance()
	_hot_desk()
	_saved()
	_daily()


func _on(contract: String, day := 0) -> void:
	game.picked_contract = contract
	game.start_run()
	game.start_day(day)
	game.boss_memo = false


func _picking() -> void:
	check(game.on_contract("Full Time") and not ContractPicker.offered(), "a new player just has the usual job")
	check(ContractPicker.named("Double Shift").title == "Full Time", "you can't start on a contract you haven't unlocked")
	var picker := game.contract_picker
	picker.open()
	picker.tap(picker._card(1).get_center())
	check(picker.visible and game.picked_contract == "Full Time", "a locked card does nothing")
	for each in Catalog.prizes():
		Collection.unlock(Collection.ITEM + each.title)
	check(ContractPicker.offered(), "the note shows up once there's a choice")
	picker.tap(picker._card(1).get_center())
	check(not picker.visible and game.picked_contract == "Part Time", "an unlocked one is picked")
	check(game.on_contract("Full Time"), "and only the next run is on it")
	game.picking_title = true
	game._start_picked("title")
	check(game.on_contract("Part Time") and Career.last_contract() == "Part Time", "clocking in starts it and remembers it")
	check(game._pencil_notes()[0].item == game.contract, "it's noted on the page, so you can look it up")


func _part_time() -> void:
	_on("Full Time")
	var papers := game.papers_left
	_on("Part Time")
	check(game.papers_left == papers - 3 and game.papers_left == game.stack.size() + 1, "Part Time deals 3 fewer papers")
	check(is_equal_approx(game.synergy(), 1.75), "and multiplies Synergy by 1.75")


func _double_shift() -> void:
	_on("Full Time", 2)
	check(game.boss == null, "an Intern has no Wednesday boss")
	var usual := game.quota(2)
	_on("Double Shift", 2)
	check(game.boss != null and absf(game.quota(2) - usual * 1.1) <= 1.0, "a Double Shift has one, and quotas 10% up")
	game.output = 100000
	game.end_day()
	check(game.offers.all(func(offer): return offer.kind == "Office upgrade"), "and beating it gives an office upgrade")


func _freelance() -> void:
	_on("Freelance")
	game.output = game.day_quota()
	game.end_day()
	check(game.offers.is_empty() and game.clips == Closet.EARNED + 2, "Freelance has no drawer, and pays 2 more clips")
	check(not game.office.possible("overtime"), "nobody offers extra drawer picks either")
	await wait_for(func(): return game.closet.visible)
	check(game.closet.visible, "the supply closet opens instead")
	game.closet.leave()
	check(game.day == 1, "and leads to the next day")
	game.output = game.day_quota()
	game.end_day()
	game.start_run()
	await create_timer(Game.CLOSET_WAIT + 0.3).timeout
	check(not game.closet.visible, "a new run right after a day doesn't open the last one's closet")
	game.start_day(4)
	game.output = 100000
	game.end_day()
	check(game.offers.size() > 0 and game.offers[0].kind == "Office upgrade", "a Friday boss still gives an upgrade")


func _hot_desk() -> void:
	_on("Hot Desk")
	check(game.desk_items.size() == 3, "a Hot Desk starts with 3 items")
	var had := game.desk_items.map(func(each): return each.title)
	game.start_day(1)
	check(game.desk_items.map(func(each): return each.title) == had, "they stay all week")
	game.start_day(5)
	check(game.desk_items.size() == 4 and not game.desk_items.any(func(each): return each.title in had), "and all change on Monday, with one more")
	check(is_equal_approx(game.contract.synergy_add(game), 0.4), "and Synergy for the trouble")
	had = game.desk_items.map(func(each): return each.title)
	game.start_day(5)
	check(game.desk_items.map(func(each): return each.title) == had, "but not twice on the same one")


func _saved() -> void:
	_on("Hot Desk", 5)
	var had := game.desk_items.map(func(each): return each.title)
	game.run_save.morning()
	game.run_save._save()
	game.contract = Catalog.CONTRACTS[0].new()
	check(game.run_save.resume() and game.on_contract("Hot Desk"), "a resumed run is still on its contract")
	check(game.desk_items.map(func(each): return each.title) == had, "at the same desk")
	_on("Part Time", Game.WEEKS * Game.DAYS.size() - 1)
	game.output = 10000000
	game.end_day()
	check(ContractPicker.WON + "Part Time" in Collection.unlocked(), "surviving the month checks its contract off")


func _daily() -> void:
	game.picked_contract = "Freelance"
	Daily.begin("2026-12-24")
	game.start_run()
	check(game.on_contract("Full Time"), "a daily is always the usual job")
	Daily.end()
