extends "res://tests/test_base.gd"
## The report's party: confetti for a win, none for a loss.


func run_tests() -> void:
	game.start_day(Game.WEEKS * Game.DAYS.size() - 1)
	game.boss_memo = false
	game.output = game.quota(game.day)
	game.end_day()
	var party: ReportParty = game.report.party
	check(party.won and party.confetti.visible, "a won month gets a party")
	party._process(ReportParty.PARTY_SECONDS)
	check(not party.is_processing() and not party.confetti.visible, "the party stops moving after a few seconds")
	game.start_run()
	await process_frame
	game.start_day(0)
	game.end_day()
	check(not party.won and not party.confetti.visible, "a loss is quiet")
