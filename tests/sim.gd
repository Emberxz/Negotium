extends SceneTree
## A bot that plays whole runs by itself, as fast as the computer can, for balancing. It prints every day's score
## against its quota, then how far each run got and a summary by week.
##
## Run: godot --headless --fixed-fps 60 --path . -s tests/sim.gd -- [runs] [skill] [title] [clock out at] [chains] [picks] [keep going] [daily] [overtime] [seed]
## tests/sim_all.sh runs many at once, across skills, and adds up the results.
##   runs:         how many runs to play (default 10)
##   skill:        0 to 1, how often it aims for a twin instead of a random spot (default 0.7)
##   title:        job title to play at, 0 is Intern (default 0)
##   clock out at: clock out once the score is this many times the quota, 0 never (default 1.5)
##   chains:       1 plays normally, 0 breaks every chain after each frame, to compare scores without them (default 1)
##   picks:        1 takes the drawer offer it rates best (PICKS) and uses its memos, 0 picks at random (default 1)
##   keep going:   1 plays on through a missed quota to the end of the month, to see how scores grow (default 0)
##   daily:        a date to play that day's daily assignment, or - for none (default)
##   overtime:     1 keeps working after a won month until the bot loses (default 0)
##   seed:         every run starts from this seed plus its number, to compare two versions of the game. 0 is random (default)
## --fixed-fps 60 makes every frame count as 1/60 of a second however fast it really runs, so physics and timers
## behave as in real play.

var game: Game
var runs := 10
var skill := 0.7
var title := 0
var clock_out_at := 1.5
var chains := true
var smart := true
var keep_going := false
var daily := ""  # A date like 2026-12-23 plays that day's daily assignment.
var fails := {}  # Week number -> runs that ended that week.
var run := 0
var frames := 0  # Frames since the bot last acted, so it throws at a human pace.
var results := []  # {won, day} for each run.
var ratios := {}  # Week number -> every day's score / quota that week.
var clock_outs := 0
var reported_day := -1
var overtime := false
var first_seed := 0
var took_early := {}  # Titles taken in the first two weeks of this run.
var took := {}  # Titles taken at any time.
var month_won := false
var sim_save := "user://sim_%d.cfg" % OS.get_process_id()  # Its own, so several bots can run at once.
const EARLY_DAYS := 10
## How much a steady player wants each offer, 0 to 10. Score builders and extra papers first, tricks last.
const PICKS := {
	"Coffee Mug": 10, "Calculator": 10, "Bigger Desk": 10, "Houseplant": 9, "Paper Supply Contract": 9,
	"Golden Parachute": 9, "Stapler": 8, "Spreadsheet Training": 8, "Overtime Slip": 7, "Magnet": 7,
	"Leadership Seminar": 7, "Deadline Extension": 7, "Bigger Bin": 7, "Filing 101": 6, "Copy Machine": 6,
	"Newton's Cradle": 6, "Budget Approval": 6, "Rush Order": 6, "Expense Account": 6, "Personal Assistant": 6,
	"Water Cooler": 5, "Glitter Paper": 5, "Happy Hour": 5, "Org Chart": 5, "Wild Sticky Note": 5,
	"Closing Time": 4, "Paper Airplane": 4, "Second Inbox": 4, "Neat Freak": 3, "Envelope of 1s": 3,
	"Clean Sweep": 3, "Supply Closet": 3, "Window Office": 2, "Confetti": 2, "Gear": 2, "Hole Punch": 2,
	"Shred": 0, "Bulk Discount": 4,
	"Rubber Stamp": 6, "Promotion Letter": 6, "Reorg": 3, "Bubble Wrap": 3,
	"Penny Jar": 7, "Piggy Bank": 5, "Receipt": 3,
	"Paperweight": 8, "Trophy": 7, "Rolodex": 8, "Abacus": 7,
	"Yo-yo": 3, "Fax Machine": 6, "Carbon Paper": 5, "Dartboard": 8, "Gold Watch": 6, "Rubber Band Ball": 7,
	"Filing Cabinet": 7, "Sick Note": 6, "Origami Frog": 5, "Vending Machine": 6, "Desk Lamp": 7, "Goldfish": 9,
	"Lucky Dice": 8, "Long Lunch": 3,
	"Metronome": 9, "Stress Ball": 6, "Magnifying Glass": 4, "Paper Shredder": 3,
}


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		runs = int(args[0])
	if args.size() > 1:
		skill = float(args[1])
	if args.size() > 2:
		title = int(args[2])
	if args.size() > 3:
		clock_out_at = float(args[3])
	if args.size() > 4:
		chains = args[4] != "0"
	if args.size() > 5:
		smart = args[5] != "0"
	if args.size() > 6:
		keep_going = args[6] != "0"
	if args.size() > 7:
		daily = "" if args[7] == "-" else args[7]
	if args.size() > 8:
		overtime = args[8] != "0"
	if args.size() > 9:
		first_seed = int(args[9])
	Career.save_path = sim_save  # A winning run promotes you. Never touch the player's real progress.
	if OS.get_environment("UNLOCKED") != "":  # A veteran with every item, not a new player.
		for item in Catalog.prizes():
			Collection.unlock(Collection.ITEM + item.title)
	game = load("res://game/main.tscn").instantiate()
	root.add_child(game)
	game.happened.connect(func(what, info):
		if what == "take":
			took[info.item.title] = true
			if game.day < EARLY_DAYS:
				took_early[info.item.title] = true)
	_new_run.call_deferred()


func _new_run() -> void:
	if daily != "":
		Daily.begin(daily)  # Every run gets the same deal, to see how much the play alone changes the result.
	if first_seed != 0:
		seed(first_seed + run)
	took.clear()
	took_early.clear()
	month_won = false
	game.title = title
	game.picked_contract = OS.get_environment("CONTRACT") if OS.get_environment("CONTRACT") != "" else "Full Time"  # Needs UNLOCKED too.
	game.start_run()
	reported_day = -1


func _process(_delta: float) -> bool:
	frames += 1
	if not chains:
		game.chain_left = 0.0
	if game.picking_title:
		return false
	if game.boss_memo:
		game.boss_memo = false
	elif game.day_over:
		_after_day()
	else:
		_play()
	return run >= runs


func _play() -> void:
	if frames < 40 or game.paper_number == 0 or not game.flight.is_empty():
		return
	var rules: Array = [] if not game.boss else (game.boss.bosses if game.boss is DoubleBoss else [game.boss])
	if rules.any(func(rule): return rule.title == "Mandatory Meeting" and rule.clock > rule.OPEN_SECONDS - game.FLIGHT_SECONDS - 0.1):
		return  # Wait for the meeting to end, like anyone would.
	frames = 0
	if smart:
		_use_memos()
	if clock_out_at > 0.0 and game.can_clock_out() and game.final_score() >= game.day_quota() * clock_out_at:
		clock_outs += 1
		game.clock_out()
		return
	game.throw(_velocity_for(_target_x()))


## Uses every memo but Shred as soon as it can, since none of them is worth saving for the bot.
func _use_memos() -> void:
	for i in range(game.memos.size() - 1, -1, -1):
		match game.memos[i].title:
			"Shred": pass
			"Reorg":  # Only worth it with a pile to shake.
				if game.get_balls().size() >= 8:
					game.use_memo(i)
			"Sick Note":  # Kept for a day that's going badly.
				if game.papers_left <= 1 and not game.boss and game.final_score() < game.day_quota() * 0.8:
					game.use_memo(i)
					return
			"Promotion Letter":  # Kept for a 16.
				var balls := game.get_balls().filter(func(ball): return not ball.junk and not ball.gear and ball.number == 16)
				if not balls.is_empty():
					game.use_memo(i)
					game.shred_at(balls[0].position)
			_:
				game.use_memo(i)


## Where to throw: onto the lowest twin of the paper in hand, or else the lowest spot in the bin.
## Aiming low keeps the pile flat, so a skilled bot doesn't stack balls up to the rim.
func _target_x() -> float:
	var left := game.mouth_left() + 40
	var right := game.mouth_right() - 40
	if randf() >= skill:
		return randf_range(left, right)
	if game.paper_special == "Rubber Stamp":
		var target := _best_to_stamp()
		if target:
			return clampf(target.position.x, left, right)
	var best: Ball = null
	for ball in game.get_balls():
		if ball.number == game.paper_number and not ball.junk and (best == null or ball.position.y > best.position.y):
			best = ball
	if best:
		return clampf(best.position.x + randf_range(-15, 15), left, right)
	var lowest_x := randf_range(left, right)
	var lowest_top := -INF
	for x in range(int(left), int(right) + 1, 20):
		var top := game.BIN_BOTTOM
		for ball in game.get_balls():
			if absf(ball.position.x - x) < ball.radius():
				top = minf(top, ball.position.y - ball.radius())
		if top > lowest_top:
			lowest_top = top
			lowest_x = x
	return lowest_x


## The biggest ball that's likely to merge soon: its twin or half its number is in the bin too.
func _best_to_stamp() -> Ball:
	var best: Ball = null
	var balls := game.get_balls().filter(func(ball): return not ball.junk and not ball.gear and not ball.wild and not ball.approved)
	for ball in balls:
		var soon := balls.any(func(other): return other != ball and other.number in [ball.number, ball.number / 2])
		if soon and (best == null or ball.number > best.number):
			best = ball
	return best


## The swipe speed that aims a throw at this x. A throw aims at the throw spot plus the swipe speed times AIM_SCALE.
func _velocity_for(x: float) -> Vector2:
	var aim := Vector2(x - game.wind(), game.BIN_TOP + randf_range(-120, 200))  # Lean into Desk Fan's wind.
	return (aim - game.THROW_SPOT) / game.AIM_SCALE


func _after_day() -> void:
	if reported_day != game.day_id:
		reported_day = game.day_id
		var week: int = game.day / game.DAYS.size() + 1
		var ratio := float(game.final_score()) / game.day_quota()
		if not ratios.has(week):
			ratios[week] = []
		ratios[week].append(ratio)
		print("  %-20s %7d / %-7d x%.2f%s" % [game.day_name(game.day), game.final_score(), game.day_quota(), ratio,
				"  (clocked out)" if game.clocked_out > 0 else ""])
	if game.run_over and keep_going and game.day < game.WEEKS * game.DAYS.size() - 1:
		game.run_over = false  # Play on as if the quota was met, so later weeks get measured too.
		game.message = ""
		game.offers = game.make_offers()
	if game.run_over and overtime and game.report.offers_overtime():
		month_won = true
		game.work_overtime()
		return
	if game.run_over:
		var won: bool = month_won or not game.message_lost
		results.append({won = won, day = game.day})
		if not won:
			var week: int = game.day / game.DAYS.size() + 1
			fails[week] = fails.get(week, 0) + 1
		print("RESULT|%.1f|%d|%d|%d|%s|%s" % [skill, int(won), game.day, game.overtime_weeks(), ",".join(took_early.keys()),
				",".join(took.keys())])
		print("RUN %d: %s on %s, %d side projects" % [run + 1, "WON" if won else game.message, game.day_name(game.day), game.side.completed])
		run += 1
		if run >= runs:
			_summary()
		else:
			_new_run()
		return
	var picking := true
	while picking and not game.offers.is_empty():
		var offers: Array = game.offers.duplicate()
		offers.erase(game.mail.mystery)  # The sim doesn't open mail.
		offers.shuffle()  # Breaks ties at random.
		if smart:
			offers.sort_custom(func(a, b): return _worth(a) > _worth(b))
		game.take(offers[0])
		picking = game.office.take_another(game.offers.find(offers[0]))
	game.office.next_day()
	if game.office.visible:
		_answer_event()
	if game.closet.visible:
		if smart:
			_shop()
		game.closet.leave()


## Takes a sensible side of an office event: easy gains always, risks only when the day just won was comfortable.
func _answer_event() -> void:
	var comfortable := float(game.final_score()) / game.day_quota() > 1.6
	var weakest := 10
	for item in game.desk_items:
		weakest = mini(weakest, _wanted(item))
	var yes: bool = {"shift": comfortable, "cake": true, "printer": true, "lottery": false, "swap": smart and weakest <= 4,
			"bet": game.day >= 10, "overtime": comfortable, "cabinet": true, "intern": true, "coffee": game.clips >= 8,
			"video": comfortable}[game.office.event]
	game.office.choose(yes if smart else randf() < 0.5)
	if game.office.step == "pick":
		var best := 0
		for i in game.office.choices.size():
			if PICKS.get(game.office.choices[i], 5) > PICKS.get(game.office.choices[best], 5):
				best = i
		game.office.pick(best)
	elif game.office.step == "done":
		game.office.leave()


## Spends clips the way a sensible player would: the best things first, swapping out a weak desk item for a
## clearly better one, and one re-stock if there's plenty left.
func _shop() -> void:
	for visit in 2:
		var order := range(game.closet.stock.size()).filter(func(i): return game.closet.stock[i].item != null)
		order.sort_custom(func(a, b): return _wanted(game.closet.stock[a].item) > _wanted(game.closet.stock[b].item))
		for i in order:
			var item: Item = game.closet.stock[i].item
			if _wanted(item) < 5:
				continue
			if item.kind == "Desk item" and game.desk_items.size() >= game.desk_slots():
				var weakest := 0
				for j in game.desk_items.size():
					if _wanted(game.desk_items[j]) < _wanted(game.desk_items[weakest]):
						weakest = j
				if _wanted(item) < _wanted(game.desk_items[weakest]) + 3 \
						or game.clips + Closet.SELL_PRICE < game.closet.price_of(item):
					continue
				game.closet.sell(weakest)
			game.closet.buy(i)
		if game.clips < 14 or not game.closet.restock():
			return


func _wanted(item: Item) -> int:
	return _worth(item)


func _summary() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(sim_save))
	print("\nWON %d of %d runs  (skill %.1f, title %d, chains %s, %s picks, clocked out %d times)" % [
			results.filter(func(r): return r.won).size(), runs, skill, title, "on" if chains else "off", "best" if smart else "random", clock_outs])
	for week in ratios.keys():
		var list: Array = ratios[week]
		list.sort()
		var missed := list.filter(func(r): return r < 1.0).size()
		print("  Week %d: median score x%.2f of quota, missed %d of %d days" % [week, list[list.size() / 2], missed, list.size()])
	if not keep_going:
		print("  Runs ended in week: %s" % ", ".join(fails.keys().map(func(w): return "%d (%d)" % [w, fails[w]])))


## How much the bot wants this item. The other half of a perfect pair is worth more.
func _worth(item: Item) -> int:
	return PICKS.get(item.title, 5) + (3 if _completes_pair(item) else 0)


## Whether taking this gives the bot both halves of a pair.
func _completes_pair(item: Item) -> bool:
	return game.pairs.any(func(pair): return item.title in pair.needs and pair.complete(game.desk_items + ([item] as Array[Item])))
