extends SceneTree
## Plays with random taps and swipes to find bugs: throws, memos, clock outs, drawer picks, trips to the hallway,
## mail, closing and reopening the app, every item, upgrade, boss and title, piled up in odd ways. Stops with a message
## on a script error, a ball in an impossible place, a day that never ends, or numbers that don't add up.
##
## Run: godot --headless --fixed-fps 60 --path . -s tests/fuzz.gd -- [seed] [days]
## Without a seed it picks one and prints it. tests/fuzz_all.sh runs many seeds at once.

## Collects script errors, which a script can't otherwise see.
class Catcher extends Logger:
	var errors: Array[String] = []

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _notify: bool,
			type: int, _backtraces: Array[ScriptBacktrace]) -> void:
		if type != ERROR_TYPE_WARNING:
			errors.append("%s (%s:%d)" % [rationale if rationale != "" else code, file, line])


const STUCK_SECONDS := 25.0  # A day with no papers left has to end well within this.
const RESTING_OUTSIDE_SECONDS := 5.0

var game: Game
var catcher := Catcher.new()
var chosen_seed := 0
var days_to_play := 60
var days_played := 0
var last_day_id := -1
var frames := 0
var frames_today := 0
var watched_day_id := -1
var wait := 0
var empty_seconds := 0.0  # Time with no paper left and nothing in the air, without the day ending.
var no_paper_seconds := 0.0
var closed_seconds := 0.0  # Time after a won day with nothing open.
var outside := {}  # Ball -> seconds it has rested somewhere no ball should be.
var log_of_actions: Array[String] = []


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	chosen_seed = int(args[0]) if args.size() > 0 else randi() % 1000000
	if args.size() > 1:
		days_to_play = int(args[1])
	seed(chosen_seed)
	print("seed %d" % chosen_seed)
	OS.add_logger(catcher)
	Career.save_path = "user://fuzz_%d.cfg" % chosen_seed  # Never the player's save.
	_forget_save()
	for item in Catalog.prizes():  # Everything there is to unlock, or on odd seeds only the awards, so the mail brings it all.
		Collection.unlock((Collection.ITEM + item.title) if chosen_seed % 2 == 0 else (Awards.PREFIX + item.goal))
	game = load("res://game/main.tscn").instantiate()
	root.add_child(game)


func _forget_save() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Career.save_path))


func _process(delta: float) -> bool:
	frames += 1
	if not game.is_node_ready():
		return false
	var problem := _problem(delta)
	if problem == "" and not catcher.errors.is_empty():
		problem = "script error: " + catcher.errors[0]
	if problem != "":
		print("FAILED seed %d, frame %d, %s, day %d, boss %s: %s" % [chosen_seed, frames,
				Career.TITLES[game.title] + ", " + game.contract.title, game.day, game.boss.title if game.boss else "none", problem])
		print("  desk %s memos %s paper %s upgrades %s" % [_titles(game.desk_items), _titles(game.memos),
				_titles(game.special_papers), _titles(game.upgrades)])
		print("  last actions: " + ", ".join(log_of_actions.slice(-12)))
		_forget_save()
		quit(1)
		return true
	if game.day_id != last_day_id:
		last_day_id = game.day_id
		days_played += 1
		if days_played > days_to_play:
			print("OK seed %d: %d days" % [chosen_seed, days_to_play])
			_forget_save()
			quit(0)
			return true
	frames_today = 0 if game.day_id != watched_day_id else frames_today + 1
	watched_day_id = game.day_id
	wait -= 1
	if wait <= 0:
		wait = randi_range(1, 40)
		_act()
	return false


func _titles(items: Array) -> Array:
	return items.map(func(item): return item.title)


## The first thing that's wrong right now, or "".
func _problem(delta: float) -> String:
	if paused:
		return ""
	for ball in game.get_balls():
		if not ball.position.is_finite() or not ball.linear_velocity.is_finite():
			return "a ball at %s moving %s" % [ball.position, ball.linear_velocity]
		var lost: bool = ball.position.y < Game.OFF_THE_PAGE and not ball.freeze and ball.linear_velocity.length() < 5.0 \
				and (ball.position.x < game.mouth_left() - ball.radius() or ball.position.x > game.mouth_right() + ball.radius() \
				or ball.position.y > Game.BIN_BOTTOM + Game.FLOOR_DIP + ball.radius())
		outside[ball] = outside.get(ball, 0.0) + delta if lost and not game.day_over else 0.0
		if outside[ball] > RESTING_OUTSIDE_SECONDS:
			return "a ball stuck outside the bin at %s" % ball.position
	if game.desk_items.size() > game.desk_slots() or game.memos.size() > game.memo_slots():
		return "more items than slots"
	var mail: InterOfficeMail = game.mail
	if mail.mystery:
		if game.offers.count(mail.mystery) != 1 or _titles(game.offers).count(mail.mystery.title) != 1:
			return "the ??? isn't in the drawer once: %s" % [_titles(game.offers)]
		if mail.due < 0.0 and (not mail.visible or mail.opened):
			return "a ??? with no envelope coming"
		if Collection.found(Collection.ITEM + mail.mystery.title):
			return "a ??? over something already found"
	if game.output < 0 or game.final_score() < 0 or game.day_quota() < 0 or game.synergy() <= 0.0:
		return "score %d, output %d, quota %d" % [game.final_score(), game.output, game.day_quota()]
	if frames_today > 60 * 600:
		return "ten minutes without a new day"
	var closed: bool = game.day_over and not game.run_over and game.offers.is_empty() and not game.office.visible and not game.closet.visible
	closed_seconds = closed_seconds + delta if closed else 0.0
	if closed_seconds > (Game.CLOSET_WAIT * 2 if game.on_contract("Freelance") else 0.0):
		return "the drawer is empty, so the run can't go on"
	if game.day_over:
		empty_seconds = 0.0
		no_paper_seconds = 0.0
		return ""
	var in_hand := 1 if game.paper_number != 0 else 0
	if game.papers_left != game.stack.size() + in_hand:
		return "%d papers left, but %d in the stack and %d in hand" % [game.papers_left, game.stack.size(), in_hand]
	var idle: bool = game.flight.is_empty() and not game.picking_title
	empty_seconds = empty_seconds + delta if idle and game.papers_left == 0 else 0.0
	no_paper_seconds = no_paper_seconds + delta if idle and game.papers_left > 0 and in_hand == 0 else 0.0
	if empty_seconds > STUCK_SECONDS:
		return "the day never ended"
	if no_paper_seconds > 1.0:
		return "papers left but none in hand"
	return ""


## One random thing a player might do.
func _act() -> void:
	if game.hallway:
		var home: Home = game.hallway.get_child(0)
		if randf() < 0.5:
			_note("hallway tap")
			home.tap(Vector2(randf_range(0, 720), randf_range(0, 1280)))
		else:
			_note("back to work")
			home.screen = "hallway"
			home.clock_in()
	elif game.leaving:
		var event := _button(game.LEAVE_GO.get_center() if randf() < 0.6 else game.LEAVE_STAY.get_center(), true)
		game.leave_input._unhandled_input(event)
	elif game.mail.visible:
		if randf() < 0.1:
			_reopen("with the envelope %s" % ("open" if game.mail.opened else "shut"))
		else:
			_note("mail " + game.mail.item.title)
			game.mail.tap(InterOfficeMail.NICE.get_center())
	elif game.contract_picker.visible:
		game.contract_picker.tap(game.contract_picker._card(randi() % Catalog.CONTRACTS.size()).get_center())
		_note("contract " + game.picked_contract)
	elif game.picking_title:
		if randf() < 0.5:
			_tap(ContractPicker.NOTE.get_center())
			return
		game.highest_title = Career.TITLES.size() - 1  # Every title is open to the fuzzer.
		_tap(game._title_row(randi() % Career.TITLES.size()).get_center())
		_tap(game.CLOCK_IN.get_center())
		_note("title " + Career.TITLES[game.title])
	elif game.boss_memo:
		_tap(Vector2(360, 600))
	elif game.office.visible:
		_note("event " + game.office.event)
		var spots := [game.office.BUTTON_A, game.office.BUTTON_B, game.office._pick_rect(randi() % 3)]
		game.office.tap(spots.pick_random().get_center())
	elif game.closet.visible:
		var closet := game.closet
		var spots := [closet.CARD_BUTTON, closet.RESTOCK, closet._shelf_rect(randi() % closet.SHELF_SPOTS.size()),
				closet._desk_rect(randi() % game.desk_slots())]
		if randf() < 0.1:
			spots = [closet.BACK]
			game.clips += randi() % 20
		closet.tap(spots.pick_random().get_center())
	elif game.day_over:
		_act_after_day()
	else:
		_act_at_work()


func _act_after_day() -> void:
	if game.run_over:
		_note("run over: " + game.message)
		game.report.seconds = 1.0
		if game.report.offers_overtime() and randf() < 0.8:
			_note("overtime")
			_tap(RunReport.OVERTIME.get_center())
			return
		_tap(RunReport.AGAIN.get_center())  # Never the hallway link, which changes the scene.
		return
	if randf() < 0.05:
		_reopen("in the evening")
		return
	if not game.offers.is_empty():
		var before := game.offers.duplicate()
		var held := game.mail.mystery != null
		var day_id := game.day_id
		var roll := randf()
		if roll < 0.75:
			_tap(game._offer_rect(randi() % game.offers.size()).get_center())
		elif roll < 0.85:
			_tap(game._reroll_rect().get_center())
		elif roll < 0.95:
			_tap(game._skip_rect().get_center())
		else:
			_tap(Vector2(randf_range(0, 720), randf_range(0, 1280)))
		if held and not game.hallway and (game.offers != before or game.day_id != day_id or game.office.visible or game.closet.visible):
			catcher.errors.append("the drawer changed under a ???")


## Closes the app and opens it again, which goes back to this morning.
func _reopen(when: String) -> void:
	_note("close and reopen " + when)
	var day := game.day
	if not game.run_save.resume():
		return  # The run was over, so there's nothing to go back to.
	if game.day != day and RunSave.saved().get("day", day) != game.day:
		catcher.errors.append("resumed on the wrong day")
	if game.mail.mystery or game.mail.visible or game.mail.due >= 0.0:
		catcher.errors.append("mail left over after reopening")


func _act_at_work() -> void:
	var roll := randf()
	if roll < 0.55:
		_swipe()
	elif roll < 0.62 and not game.memos.is_empty():
		var i := randi() % game.memos.size()
		_note("memo " + game.memos[i].title)
		_tap(game._memo_slot(i))
		if game.pinned:
			_tap(game._use_rect(game.pinned).get_center())
	elif roll < 0.66 and game.can_clock_out():
		_note("clock out")
		_tap(game.CLOCK_OUT.get_center())
	elif roll < 0.70:
		_note("tap")
		_tap(Vector2(randf_range(0, 720), randf_range(0, 900)))
	elif roll < 0.72:
		_note("peel")
		_tap(Vector2(20, 1260))
	elif roll < 0.725:
		_note("tear the page off")
		if game.page_tear.grab(Vector2(670, 1225)):
			game.page_tear.pull(Vector2(200, 700) if randf() < 0.5 else Vector2(600, 1100))
			game.page_tear.let_go()
	elif roll < 0.82:
		_grant()
	elif roll < 0.84:
		_note("easy day")
		game.quota_scale = 0.0  # So the fuzzer reaches later weeks.
	elif roll < 0.85:
		var day: int = randi() % (Game.WEEKS * Game.DAYS.size() * 3)  # Overtime weeks too.
		_note("jump to day %d" % day)
		game.start_day(day)
	elif roll < 0.855:
		_reopen("at work")
	elif roll < 0.86:
		var bosses := Catalog.new_items(Catalog.BOSSES)
		var boss: Item = bosses.pick_random()
		var week := mini(game.day / Game.DAYS.size(), Game.WEEKS - 1)
		_note("boss " + boss.title)
		game.week_bosses[week] = boss
		game.start_day(week * Game.DAYS.size() + Game.DAYS.size() - 1)


## Hands the player a random item or office upgrade, if there's room for it.
func _grant() -> void:
	var item: Item = Catalog.new_items(Catalog.ITEMS if randf() < 0.85 else Catalog.UPGRADES).pick_random()
	match item.kind:
		"Desk item":
			if game.desk_items.size() >= game.desk_slots():
				game.desk_items.remove_at(randi() % game.desk_items.size())
			if game.desk_items.any(func(owned): return owned.title == item.title):
				return
		"Memo":
			if game.memos.size() >= game.memo_slots():
				return
		"Office upgrade":
			if game.owns(item.title):
				return
		"Training":
			for course in game.courses:
				if course.title == item.title:
					item = course
	_note("got " + item.title)
	game.take(item)


## A swipe from the throwing area. Mostly aimed into the bin, sometimes anywhere at all, with a random bend.
func _swipe() -> void:
	var start := Vector2(randf_range(60, 660), randf_range(Game.THROW_ZONE_TOP + 5, 1200))
	var aim := Vector2(randf_range(150, 570), randf_range(150, 650))
	if randf() < 0.15:
		aim = Vector2(randf_range(-600, 1300), randf_range(-1500, 1600))
	var end := start + (aim - Game.THROW_SPOT) / Game.AIM_SCALE * 0.05  # A swipe this quick counts as 0.05 s.
	game._unhandled_input(_button(start, true))
	var motion := InputEventMouseMotion.new()
	motion.position = start.lerp(end, 0.5) + Page.origin + Vector2(randf_range(-60, 60), 0)
	game._unhandled_input(motion)
	if randf() < 0.97:  # Sometimes the finger stays down.
		game._unhandled_input(_button(end, false))


func _tap(spot: Vector2) -> void:
	game._unhandled_input(_button(spot, true))
	game._unhandled_input(_button(spot, false))


func _button(spot: Vector2, pressed: bool) -> InputEventMouseButton:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = pressed
	event.position = spot + Page.origin
	return event


func _note(what: String) -> void:
	log_of_actions.append("%s@%d" % [what, frames])
