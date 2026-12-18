extends SceneTree
## A bot that plays whole runs by itself, as fast as the computer can, for balancing. It prints every day's score
## against its quota, then how far each run got and a summary by week.
##
## Run: godot --headless --fixed-fps 60 --path . -s tests/sim.gd -- [runs] [skill] [title] [clock out at] [chains]
##   runs:         how many runs to play (default 10)
##   skill:        0 to 1, how often it aims for a twin instead of a random spot (default 0.7)
##   title:        job title to play at, 0 is Intern (default 0)
##   clock out at: clock out once the score is this many times the quota, 0 never (default 1.5)
##   chains:       1 plays normally, 0 breaks every chain after each frame, to compare scores without them (default 1)
## --fixed-fps 60 makes every frame count as 1/60 of a second however fast it really runs, so physics and timers
## behave as in real play.

var game: Game
var runs := 10
var skill := 0.7
var title := 0
var clock_out_at := 1.5
var chains := true
var run := 0
var frames := 0  # Frames since the bot last acted, so it throws at a human pace.
var results := []  # {won, day} for each run.
var ratios := {}  # Week number -> every day's score / quota that week.
var clock_outs := 0
var reported_day := -1
const SIM_SAVE := "user://sim_career.cfg"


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
	Career.save_path = SIM_SAVE  # A winning run promotes you. Never touch the player's real progress.
	game = load("res://game/main.tscn").instantiate()
	root.add_child(game)
	_new_run.call_deferred()


func _new_run() -> void:
	game.title = title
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
	frames = 0
	if clock_out_at > 0.0 and game.can_clock_out() and game.final_score() >= game.day_quota() * clock_out_at:
		clock_outs += 1
		game.clock_out()
		return
	game.throw(_velocity_for(_target_x()))


## Where to throw: onto the highest twin of the paper in hand, or else the lowest spot in the bin.
func _target_x() -> float:
	var left := game.mouth_left() + 40
	var right := game.mouth_right() - 40
	if randf() < skill:
		var best: Ball = null
		for ball in game.get_balls():
			if ball.number == game.paper_number and not ball.junk and (best == null or ball.position.y < best.position.y):
				best = ball
		if best:
			return clampf(best.position.x + randf_range(-15, 15), left, right)
	return randf_range(left, right)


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
	if game.run_over:
		var won := game.message.begins_with("You survived") or game.message.begins_with("Promoted")
		results.append({won = won, day = game.day})
		print("RUN %d: %s on %s" % [run + 1, "WON" if won else game.message, game.day_name(game.day)])
		run += 1
		if run >= runs:
			_summary()
		else:
			_new_run()
		return
	if not game.offers.is_empty():
		game.take(game.offers.pick_random())
	game.start_day(game.day + 1)


func _summary() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SIM_SAVE))
	print("\nWON %d of %d runs  (skill %.1f, title %d, chains %s, clocked out %d times)" % [
			results.filter(func(r): return r.won).size(), runs, skill, title, "on" if chains else "off", clock_outs])
	for week in ratios.keys():
		var list: Array = ratios[week]
		list.sort()
		var missed := list.filter(func(r): return r < 1.0).size()
		print("  Week %d: median score x%.2f of quota, missed %d of %d days" % [week, list[list.size() / 2], missed, list.size()])
