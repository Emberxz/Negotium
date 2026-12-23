class_name Game
extends Node2D
## One rough playable work week. Flick numbered paper up into the bin in front of you, merge
## matching numbers, and meet each day's quota before the papers run out or the bin overflows.
## After each day you take one thing from the desk drawer: a desk item, a memo, special paper, or Training.
## Every Friday a boss changes one rule, and beating it earns an office upgrade.

## Tells sound, effects, stats and achievements what just happened, so they can live in their own files.
## what: "day_start", "throw", "land", "miss", "merge", "chain_over", "quota_reached", "day_over", "run_over", "take",
## "memo", "shred" or "clock_out". info holds the details, listed where each one is sent.
signal happened(what: String, info: Dictionary)

# Tuning. These are starting guesses, meant to be changed after playing.
const DAYS := ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday"]
const WEEKS := 4  # A month. Each run picks this many bosses at random, one for each Friday.
# The quota jumps 5 times each new week, like Balatro's antes, and climbs a little each day within a week.
const WEEK_QUOTAS := [50, 190, 620, 1750]  # Monday's quota in each week.
const OVERTIME_GROWTH := 2.0  # The first Overtime Monday asks this many times week 4's.
const OVERTIME_STEEPENING := 1.2  # And every week's jump is this much bigger than the last, to outrun a snowballing desk.
const MOST_QUOTA := 1e15  # Nobody gets here. It keeps a very long Overtime from overflowing.
const DAY_QUOTA_STEPS := [1.0, 1.25, 1.5, 1.75, 2.0]  # Each day's quota as a multiple of that Monday's.
const PAPERS_PER_DAY := 12
const NEW_PAPER_NUMBERS := [1, 1, 1, 2, 2, 4]  # Picked at random, so 1s are most common.
const OFFER_WEIGHTS := {"Desk item": 3, "Training": 2, "Memo": 2, "Special paper": 1}  # How often each kind is offered.
const AIM_SCALE := 0.35  # A throw aims at the throw spot plus the swipe speed times this.
# Throws are forgiving: you can't throw too hard, and only a really bad throw misses.
const SHORT_LIMIT := 400.0  # Only a throw this weak (aimed this far below the rim) falls short.
const WIDE_LIMIT := 120.0  # A throw can be aimed this far past either side of the mouth and still go in.
const HARDEST_AIM := 250.0  # Aiming this far past the rim, or more, is the hardest possible throw.
const CURVE_SCALE := 3.0  # How far sideways a bent swipe moves the landing, per pixel of bend.
const FLIGHT_SECONDS := 0.55
const SOFTEST_DROP := 150.0  # How fast a paper falls off the back wall after the softest throw that goes in.
const HARDEST_DROP := 900.0  # A harder throw slams the pile, which can knock balls into each other.
const SECONDS_TO_SETTLE := 3.0  # Wait at least this long after the last throw before the day ends.
const MOST_SECONDS_TO_SETTLE := 15.0  # Stop waiting for a busy bin after this long, so a jiggling ball can't stall the day.
const SETTLED_SPEED := 20.0  # Balls slower than this count as still.
const QUIET_SECONDS := 1.0  # No merge for this long, and the chain reaction is over.
const SECONDS_OVER_RIM_TO_OVERFLOW := 1.5
const EFFECT_SECONDS := 0.9
# Points scored at the same moment count up one by one into spots stacked above the ball, then show their total.
const POP_STEP := 0.25  # Seconds between each part of a count-up.
const POP_SPOTS := 3  # A 4th part reuses the 1st spot.
const POP_RISE := 50.0  # How far above the ball the 1st spot is.
const POP_GAP := 36.0  # Space between spots.
const SAME_MOMENT_SPOT := 80.0  # Points scored this close together in the same frame join one count-up.
const DOT_SCORE := 0.1  # A tiny dot scores a tenth of its number, rounded up.
const GLITTER_BONUS := 0.5  # Synergy for the rest of the day when a Glitter Paper ball merges.
const SYNERGY_NOTE_SPOT := Vector2(520, 150)  # Right of the "Output x Synergy" line.
const BIGGER_BIN_WIDEN := 32.0  # Bigger Bin moves each side out this far: 15% wider.
const GEAR_TURN_SECONDS := 3.0  # AW's Gear makes one full turn in this long, then stops.
const GEAR_GRAB_MARGIN := 6.0  # Balls this close to the gear when it lands get grabbed.
const GEAR_FLING := 2.0  # Grabbed balls are let go this many times faster than they were spinning.
const SPREAD_PAPERS := {"Confetti": 4, "Envelope of 1s": 3}  # Special papers that land as this many balls.
const DULL_FIRST := ["Gear", "Wild Sticky Note", "Rubber Stamp", "Bubble Wrap"]  # Need balls in the bin to matter.
const TOUCH_MARGIN := 3.0  # Matching balls this close count as touching, so a graze still merges.
# Chains: a merge within this long of the last one carries the chain on. The 1st merge scores x1, the 2nd x2, and so on.
const CHAIN_SECONDS := 3.0  # Long enough to land a throw and keep it going. Newton's Cradle makes it 5.
# Clock Out: once the quota is met you can end the day early. Unthrown papers, up to this many, carry over to tomorrow.
const MOST_CARRIED := 6
const CLOCK_OUT := Rect2(512, 884, 188, 62)  # Below the bin's right side, above the throwing area.

# Layout on the 720 x 1280 screen, held upright in one hand.
const THROW_SPOT := Vector2(360, 1110)
const THROW_ZONE_TOP := 960.0  # A swipe can start anywhere below this line, so it's easy to grab.
const IN_HAND_SCALE := 1.3  # The paper in your hand is closer to you, so it's drawn bigger.
const BIN_TOP := 420.0  # The middle of the bin's oval mouth.
const MOUTH_DEPTH := 40.0  # Half the height of the oval mouth, since we look at the bin from slightly above.
const BIN_BOTTOM := 860.0
const BIN_TOP_LEFT := 150.0
const BIN_TOP_RIGHT := 570.0
const BIN_BOTTOM_LEFT := 200.0
const BIN_BOTTOM_RIGHT := 520.0
const FLOOR_DIP := 22.0  # The bin's floor curves down this much in the middle, so balls roll together.
# The bin is solid blocks, not thin lines: a ball squeezed past a thin line gets pushed out the far side.
const FLOOR_THICKNESS := 200.0
const SIDE_THICKNESS := 60.0  # At the bottom. The sides taper to a point at the rim, so spilled balls still fall off.
const MERGE_POP := 250.0  # A merged ball hops up this fast, jostling its neighbors.
const OFF_THE_PAGE := 1400.0
const DESK_SLOTS := 5  # Bigger Desk adds one more.
const MEMO_SLOTS := 2  # Second Inbox adds one more.
const SLOT_GAP := 12.0  # Space between sticky notes. The notes shrink to fit when an upgrade adds a slot.
const DESK_ROW := Rect2(76, 196, 440, 80)  # Where the desk items stand.
const MEMO_ROW := Rect2(542, 196, 168, 80)
const BOSS_PREVIEW := Rect2(420, 26, 280, 56)  # Top right corner, naming this week's boss.
const EXTRA_PAPERS := 2  # Paper Supply Contract.
const BOSS_REWARD_CHOICES := 2
const DRAWER_TOP := 880.0  # The drawer slides up to here, so the bin stays visible while you choose.
const DRAWER_SECONDS := 0.3
const USE_BUTTON := Vector2(140, 46)  # The Use button on an open memo's description.
const TEMP_QUOTA := 1.25  # Quota multiplier from Temp up, and from VP up.
const VP_QUOTA := 1.5
const NARROW_SQUEEZE := (BIN_TOP_RIGHT - BIN_TOP_LEFT) * 0.05  # Director's bin is 10% narrower: 5% off each side.
const WEDNESDAY := 2
const SCRAP_SIZE := 8  # A title's junk scrap is as big as an 8, like Paperwork Pileup's.
const BLANKS := 2  # Blank 1s a day from Senior Associate, doubled at CEO.
const TITLE_ROW := Vector2(460, 70)  # One title's row on the clipboard.
const CLIPBOARD := Rect2(110, 110, 500, 800)
const CLOCK_IN := Rect2(230, 1090, 260, 76)
const DAILY_BUTTON := Rect2(110, 1182, 500, 82)  # Under Clock in, on the job postings clipboard.
const NOTES_SIZE := 18
const NOTES_WIDTH := 625.0
const NOTES_LINE_Y := 354.0  # The pencil line under the desk listing Training and special paper.
const NOTES_LINE_STEP := 20.0
const ITEM_NAME_Y := 285.0  # Each desk item's name, on the shelf's front edge.
const SHELF := Rect2(66, 254, 460, 20)  # The shelf's top, from its back edge to its front edge.
const SHELF_EDGE := 22.0  # How thick the shelf's front edge is drawn.
const SHELF_INSET := 12.0  # The shelf's back corners sit in this far, for a little perspective.
const SHELF_BRACKETS := [112.0, 480.0]
const BRACKET_SIZE := 26.0
const CALENDAR := Rect2(70, 18, 108, 118)  # The desk calendar showing the day.
const SCORE_LINE_WIDTH := 436.0
const MESH_BAND := Color("dfe4ec")
const MESH_BAND_HEIGHT := 12.0  # The metal band around the top of the mesh bin.
const HALLWAY_LINK := Rect2(220, 1138, 280, 50)  # On the end-of-run report, under its New run button.
const HOME_SCENE := "res://game/home.tscn"

# The way back to the hallway mid-run: peel up the page's bottom-left corner.
const PEEL_SIZE := 100.0  # How far the peeled corner reaches along each edge.
const PEEL_REACH := 0.82  # How far the flap's tip folds back onto the page, as a share of PEEL_SIZE.
const PEEL_TAP_REACH := 1.3  # Taps this far past the fold still count, since the corner is small for a thumb.
const UNDER_PAGE := Color("e9e4d6")  # The desk showing under the peeled corner.
const LEAVE_GO := Rect2(190, 670, 160, 56)
const LEAVE_STAY := Rect2(370, 670, 160, 56)
const HALLWAY_LAYER := 10  # Above everything in the game.
const WOOD := Color("f4e8d2")
const WOOD_EDGE := Color("e6d2ae")
const WOOD_GRAIN := Color(0.55, 0.4, 0.2, 0.18)


var day := 0
var day_id := 0  # Changes every new day, so timers left over from an old day do nothing.
var output := 0
var synergy_today := 0.0  # Synergy earned during the day, like from Leadership Seminar. Resets each day.
var papers_left := 0  # Counting the one in your hand.
var paper_number := 0  # The paper in your hand. 0 while one is in the air.
var paper_special := ""  # "" for plain paper, or the special paper's title, like "Paper Airplane".
var stack := []  # Today's papers still to come, as {number, special}. The next one is at the back.
var flight := {}  # The paper in the air: its number, where it's aimed, its curved path, and seconds so far.
var effects := []  # Short-lived marks on the page, like "Short!" after a miss.
var tallies := []  # Count-ups of points scored together, as {spot, parts, frame, seconds}.
var squeeze := 0.0  # How far each side of the bin has been pushed in (The Merger). Negative is wider (Bigger Bin).
var quota_scale := 1.0  # Deadline Extension lowers today's quota.
var spinning := []  # AW's Gears that are turning, as {gear, grabbed: [{ball, angle, distance}], turned}.
var sides: Array[AnimatableBody2D] = []  # The bin's left and right walls, which can move in.
var floor_body: StaticBody2D  # The bin's curved floor, rebuilt when a day starts with the sides moved.
var floor_squeeze := 0.0  # The squeeze the floor was last built for.
var desk_items: Array[Item] = []
var memos: Array[Item] = []
var special_papers: Array[Item] = []  # Each one swaps a plain paper for a special one every day.
var courses: Array[Item] = []  # Training you've taken. Taking a course again raises its level.
var upgrades: Array[Item] = []  # Office upgrades. They last the whole run.
var week_bosses: Array[Item] = []  # One boss for each week's Friday.
var boss: Item = null  # Today's boss, only on a Friday.
var double_bosses := {}  # Overtime week -> its Friday's DoubleBoss.
var today_only: Array[Node] = []  # Things a boss put on the page, cleared away the next morning.
var boss_memo := false  # True while the boss's memo is up at the start of a Friday, before you tap it away.
var offers: Array[Item] = []  # What's in the drawer after a day, waiting for you to take one.
var drawer_seconds := 0.0  # How long the drawer has been sliding open.
var shredding := false  # Set by the Shred memo: the next ball you tap gets shredded.
var promoting := false  # Set by the Promotion Letter: the next tap (see shredding) doubles the ball instead.
var pointer := Vector2(-1, -1)  # Where the mouse or finger is, to show what the item under it does.
var pinned: Item = null  # The item whose description a tap opened. It stays open until tapped again.
var title := 0  # Your job title this run, from Career.TITLES. Higher titles add harder rules.
var picking_title := false  # The clipboard of job titles is open.
var picked_title := 0  # The title highlighted on the clipboard.
var highest_title := 0  # The highest title you've unlocked, read from the save when the clipboard opens.
var wednesday_bosses: Array[Item] = []  # Manager and up: one mini-boss for each week's Wednesday.
var swiping := false
var swipe_start := Vector2.ZERO
var swipe_now := Vector2.ZERO
var swipe_points := PackedVector2Array()  # Every spot the finger passed, to measure how much the swipe bent.
var swipe_start_time := 0.0
var day_over := false
var seconds_since_merge := 0.0
var chain := 0  # Merges in the current chain. 0 once it has run out.
var chain_left := 0.0  # Seconds until the chain runs out.
var pairs: Array[Item] = []  # Every perfect pair. Only complete ones do anything (see working_pairs).
var clips := 0  # Paper clips saved this run, to spend in the supply closet.
var closet: Closet
var office: OfficeEvent
var side: SideProject
var run_save := RunSave.new()  # Keeps each morning, to carry on after closing the app.
var carried := 0  # Papers saved by clocking out, waiting for tomorrow's stack.
var quota_reached := false  # Today's score has reached the quota at some point.
var clocked_out := 0  # How many papers today's Clock Out saved, for the drawer's heading.
var run_over := false
var message := ""  # The heading on the report shown when the run ends.
var message_lost := false  # The run ended in a loss, so the heading is in red.
var stats := RunStats.new()  # What you did this run.
var awards := Awards.new()  # Watches for awards you earn.
var report := RunReport.new()  # The sheet shown when the run ends.
var leaving := false  # The "Head to the hallway?" note is up and the run is paused.
var hallway: CanvasLayer  # The hallway, open over the paused run. Null when you're at work.
var leave_input := Node.new()  # Takes taps on the note while the rest of the game is paused.
var overlay := Node2D.new()  # Draws above the balls: the paper in flight, effects, the drawer, and notes.
var bin_look := "mesh"  # The bin you picked in the hallway (see Bins). Only the drawing changes.
var bin_front := Node2D.new()  # Draws the front of the rim, above the balls and under the overlay.
# What each layer looked like when it was last drawn. A layer is only drawn again once this changes, because
# every shape drawn costs a phone's browser new graphics buffers.
var page_look := 0
var bin_front_look := 0.0
var overlay_look := 0


func _ready() -> void:
	RenderingServer.set_default_clear_color(Doodle.PAPER)
	_build_bin()
	bin_front.z_index = 1
	bin_front.draw.connect(_draw_bin_front)
	add_child(bin_front)
	add_child(Juice.new())  # Squashes, scraps, the score bump and the quota stamp.
	add_child(Coworker.new())  # The stick figure in the margin.
	add_child(DayTurn.new())  # Tears off the calendar and sweeps the bin when a day starts.
	add_child(BossBeaten.new())  # The beaten boss's sulk after a Friday.
	Sounds.attach(self)
	overlay.z_index = 1
	overlay.draw.connect(_draw_overlay)
	add_child(overlay)
	add_child(stats)
	happened.connect(_record_daily)
	add_child(awards)
	add_child(Tips.new())  # Teaches the game as you play your first days.
	add_child(report)
	leave_input.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	leave_input.set_script(preload("res://game/leave_input.gd"))
	add_child(leave_input)
	closet = Closet.new(self)
	add_child(closet)
	office = OfficeEvent.new(self)
	add_child(office)
	side = SideProject.new(self)
	add_child(side)
	Daily.end()  # A daily left behind for the hallway is over.
	add_child(run_save)
	title = Career.highest()
	bin_look = Bins.chosen()
	start_run()
	if not (RunSave.wanted and run_save.resume()):
		open_title_picker()


## A finished daily run goes in the save. Connected after RunStats, so the last day is already logged.
func _record_daily(what: String, info: Dictionary) -> void:
	if what == "run_over" and Daily.on():
		var finished := stats.days if info.won else stats.days.slice(0, -1)  # The day you lost doesn't count, even if it overflowed late.
		var cleared := finished.filter(func(each): return each.score >= each.quota).size()
		Daily.record(cleared, stats.days.reduce(func(sum, each): return sum + each.score, 0))


## Shows the clipboard of job titles, with the one you last played picked.
func open_title_picker() -> void:
	picking_title = true
	highest_title = Career.highest()
	picked_title = Career.last_title() if Daily.on() else mini(title, highest_title)
	Daily.end()


## Starts a new run: empty desk, no Training, no upgrades, back to Monday.
func start_run() -> void:
	desk_items.clear()
	memos.clear()
	special_papers.clear()
	courses.clear()
	upgrades.clear()
	pairs = Catalog.new_items(Catalog.PAIRS)
	clips = 0
	carried = 0  # Papers saved on the last day of a won month don't follow you into the next run.
	office.reset()
	picking_title = false
	var bosses := Catalog.new_items(Catalog.BOSSES)
	Daily.seed_for("bosses", 0)
	bosses.shuffle()
	double_bosses.clear()
	week_bosses = bosses.slice(0, WEEKS)
	wednesday_bosses = bosses.slice(WEEKS, WEEKS * 2)  # Bosses that aren't on a Friday this month.
	start_day(0)


## Clears the bin and hands out a fresh stack of paper.
func start_day(index: int) -> void:
	day = index
	run_save.morning()
	day_id += 1
	output = 0
	synergy_today = 0.0
	flight = {}
	effects.clear()
	tallies.clear()
	offers.clear()
	spinning.clear()
	quota_scale = 1.0
	chain = 0
	chain_left = 0.0
	clocked_out = 0
	quota_reached = false
	squeeze = base_squeeze()
	if sides.size() == 2:
		sides[0].position.x = squeeze
		sides[1].position.x = -squeeze
	if floor_body and squeeze != floor_squeeze:
		_build_floor()
	shredding = false
	day_over = false
	run_over = false
	message = ""
	swiping = false  # The bin may have overflowed mid-swipe, which would leave the finger "down" for good.
	for ball in get_balls():
		ball.queue_free()
	for node in today_only:
		if is_instance_valid(node):
			node.queue_free()
	today_only.clear()

	pinned = null
	boss = friday_boss(index / DAYS.size()) if is_boss_day(index) else null
	if title >= Career.MANAGER and index % DAYS.size() == WEDNESDAY:
		boss = wednesday_bosses[index / DAYS.size() % wednesday_bosses.size()]
	boss_memo = boss != null
	drawer_seconds = 0.0  # Also times the boss memo sliding in.

	stack.clear()
	Daily.seed_for("stack", day)
	for i in PAPERS_PER_DAY + (EXTRA_PAPERS if owns("Paper Supply Contract") else 0):
		stack.append({number = NEW_PAPER_NUMBERS.pick_random(), special = ""})
	# Each special paper you own swaps one plain paper for itself.
	for i in mini(special_papers.size(), stack.size()):
		stack[i].special = special_papers[i].title
		if special_papers[i].title == "Wild Sticky Note" or special_papers[i].title in SPREAD_PAPERS:
			stack[i].number = 1
	# Senior Associate and up: some plain papers arrive as blank 1s, which merge like 1s but score nothing when they land.
	var blanks := 0 if title < Career.SENIOR_ASSOCIATE else (BLANKS * 2 if title >= Career.CEO else BLANKS)
	for i in range(stack.size() - 1, -1, -1):
		if blanks > 0 and stack[i].special == "":
			stack[i] = {number = 1, special = "Blank"}
			blanks -= 1
	# Papers saved by clocking out early yesterday.
	for i in carried:
		stack.append({number = NEW_PAPER_NUMBERS.pick_random(), special = ""})
	if carried > 0:
		_add_effect("+%d saved papers" % carried, Vector2(360, 1000), Doodle.INK)
	carried = 0
	stack.shuffle()
	_keep_dull_papers_off_top()
	papers_left = stack.size()
	_deal_paper()

	for item in desk_items + memos + special_papers + courses + upgrades + pairs + week_bosses + wednesday_bosses:
		item.today.clear()  # "Every Nth" counts start over each day.
	for item in _working_items():
		item.on_day_start(self)
	# Associate and up: junk scraps fall into the bin, like Paperwork Pileup's.
	for i in (2 if title >= Career.CEO else 1) if title >= Career.ASSOCIATE else 0:
		var x := randf_range(BIN_BOTTOM_LEFT + 60, BIN_BOTTOM_RIGHT - 60)
		spawn_ball(1, Vector2(x, BIN_TOP + 60), SCRAP_SIZE).junk = true
	if owns("Personal Assistant") and index % DAYS.size() == 0 and memos.size() < memo_slots():
		Daily.seed_for("assistant", day)
		take(Catalog.new_items().filter(func(item): return item.kind == "Memo").pick_random())
	happened.emit("day_start", {day = day, boss = boss})


func get_balls() -> Array:
	return get_children().filter(func(child): return child is Ball and not child.is_queued_for_deletion())


## Puts something of today's boss on the page until the day is over.
func add_for_today(node: Node) -> void:
	today_only.append(node)
	add_child(node)


## The desk items that work today. Hiring Freeze sends the newest ones home.
func working_desk() -> Array[Item]:
	return desk_items.slice(0, maxi(0, desk_items.size() - (boss.desk_items_off() if boss else 0)))


## The perfect pairs with both items on your desk and working today.
func working_pairs() -> Array[Item]:
	var desk := working_desk()
	return pairs.filter(func(pair): return pair.complete(desk))


## A tiny paper dot dropped in at the mouth (Hole Punch, Confetti).
func spawn_dot(x: float) -> Ball:
	return spawn_ball(1, Vector2(x, BIN_TOP + 10), 0, true)


## Settings that change a ball's size go in before add_child, which builds its collision circle.
func spawn_ball(number: int, spot: Vector2, size := 0, dot := false) -> Ball:
	var ball := Ball.new()
	ball.number = number
	ball.size = size
	ball.dot = dot
	ball.position = spot
	add_child(ball)
	return ball


## Sends the paper in your hand toward the bin. The swipe's speed and direction pick where it's aimed,
## and a bent swipe curves it sideways, the same way the swipe bent.
func throw(velocity: Vector2, bend := 0.0) -> void:
	if paper_number == 0 or day_over:
		return
	var airplane := paper_special == "Paper Airplane"
	if airplane:
		bend = 0.0  # A paper airplane flies straight.
	papers_left -= 1
	var straight := THROW_SPOT + velocity * AIM_SCALE
	var aim := straight + Vector2(bend * CURVE_SCALE + wind(), 0)
	if airplane:
		# It glides in from anywhere, so it can't fall short or go wide.
		aim = Vector2(clampf(aim.x, mouth_left() - WIDE_LIMIT, mouth_right() + WIDE_LIMIT), minf(aim.y, BIN_TOP + SHORT_LIMIT))
	var end := aim
	match landing_result(aim):
		"in": end = wall_hit(aim, paper_number)
		"Short!": end = Vector2(aim.x, BIN_BOTTOM + 110)  # Lands on the floor in front of the bin.
	# The path heads off where the swipe pointed, then bends toward where it really lands, like a curveball.
	flight = {number = paper_number, special = paper_special, aim = aim, bend_point = Vector2(straight.x, end.y),
			end = end, seconds = 0.0}
	happened.emit("throw", {number = paper_number, special = paper_special})
	paper_number = 0
	paper_special = ""
	for item in _working_items():
		item.on_throw(self)


## How far a swipe bowed out to one side of a straight line. Positive means it bowed to the right.
func bend_of(points: PackedVector2Array) -> float:
	if points.size() < 3:
		return 0.0
	var chord := (points[-1] - points[0]).normalized()
	var biggest := 0.0
	for point in points:
		var sideways := chord.cross(point - points[0])
		if absf(sideways) > absf(biggest):
			biggest = sideways
	return biggest


## How hard a throw that goes in hits the back wall: 0 is the softest, 1 the hardest.
func throw_power(aim: Vector2) -> float:
	return clampf(inverse_lerp(BIN_TOP + SHORT_LIMIT, BIN_TOP - HARDEST_AIM, aim.y), 0.0, 1.0)


## Where a throw that goes in smacks the inside of the back wall. Harder throws hit higher, and a throw
## aimed a little past the side of the mouth is pulled back inside it.
func wall_hit(aim: Vector2, number := 1) -> Vector2:
	var radius := Ball.radius_for(number)
	var x := clampf(aim.x, mouth_left() + radius, mouth_right() - radius)
	return Vector2(x, lerpf(BIN_TOP + MOUTH_DEPTH * 0.5, BIN_TOP - MOUTH_DEPTH * 0.8, throw_power(aim)))


## Says what happens to a throw aimed at this spot: "in", or the reason it missed.
func landing_result(aim: Vector2) -> String:
	if aim.y > BIN_TOP + SHORT_LIMIT:
		return "Short!"
	if aim.x < mouth_left() - WIDE_LIMIT or aim.x > mouth_right() + WIDE_LIMIT:
		return "Wide!"
	return "in"


## How far the sides start pushed in each day: Bigger Bin starts them further out.
func base_squeeze() -> float:
	return (-BIGGER_BIN_WIDEN if owns("Bigger Bin") else 0.0) + (NARROW_SQUEEZE if title >= Career.DIRECTOR else 0.0)


## Today's quota, after Deadline Extension.
func day_quota() -> int:
	return int(quota(day) * quota_scale * office.quota_scale())


## What a merge scores once the chain multiplies it. Calculator uses this too, so its bonus grows with the chain.
func chain_points(ball: Ball) -> int:
	return ceili(merge_points(ball) * chain_times() * (boss.merge_times() if boss else 1.0))


## The chain multiplier: x1, x2, x3... plus a Metronome's head start.
func chain_times() -> int:
	var times := maxi(chain, 1)
	for item in _working_items():
		times += item.chain_bonus()
	return times


## How long a chain waits for the next merge. Newton's Cradle makes it longer.
func chain_seconds() -> float:
	var seconds := CHAIN_SECONDS
	for item in _working_items():
		seconds = item.chain_seconds(self, seconds)
	return seconds


## What a ball's merge scores before the chain: its number, or a tenth of it for a tiny dot.
func merge_points(ball: Ball) -> int:
	var points := land_points(ball)
	for item in _working_items():
		points = item.merge_points(self, ball, points)
	return points


## What a paper scores as it goes in: its number, or a tenth for a tiny dot. Items that change what a merge is
## worth (Magnifying Glass) don't change this.
func land_points(ball: Ball) -> int:
	return ceili(ball.number * DOT_SCORE) if ball.dot else ball.number


## The left and right edges of the bin's mouth. The Merger pushes them in.
func mouth_left() -> float:
	return BIN_TOP_LEFT + squeeze


func mouth_right() -> float:
	return BIN_TOP_RIGHT - squeeze


## How far today's wind pushes each throw sideways (Desk Fan). Negative blows left.
func wind() -> float:
	return boss.wind() if boss else 0.0


## The quota for a day of the run: 0 is week 1 Monday, 19 is week 4 Friday.
func quota(index: int) -> int:
	var week := index / DAYS.size()
	var over := maxi(week - WEEKS + 1, 0)  # Which Overtime week, from 1.
	var monday: float = minf(WEEK_QUOTAS[mini(week, WEEKS - 1)] * pow(OVERTIME_GROWTH, over)
			* pow(OVERTIME_STEEPENING, over * (over - 1) / 2), MOST_QUOTA)
	return int(monday * DAY_QUOTA_STEPS[index % DAYS.size()] * _title_quota_scale())


## This week's Friday boss. The month has one a week, and Overtime has two at once.
func friday_boss(week: int) -> Item:
	if week < WEEKS:
		return week_bosses[week]
	if not double_bosses.has(week):
		double_bosses[week] = DoubleBoss.for_week(week_bosses + wednesday_bosses, week - WEEKS)
	return double_bosses[week]


## Whole Overtime weeks finished so far.
func overtime_weeks() -> int:
	return maxi(day / DAYS.size() - WEEKS, 0)


## Carries on after a won month: the last boss's upgrade, then week 5 and beyond until you lose.
func work_overtime() -> void:
	run_over = false
	message = ""
	run_save.keep_for_monday()
	offers = make_drawer_offers()
	drawer_seconds = 0.0


## Temp and up have bigger quotas, and VP and up bigger still.
func _title_quota_scale() -> float:
	if title >= Career.VP:
		return VP_QUOTA
	return TEMP_QUOTA if title >= Career.TEMP else 1.0


## "Week 2 Tuesday" for a day of the run.
func day_name(index: int) -> String:
	return "Week %d %s" % [index / DAYS.size() + 1, DAYS[index % DAYS.size()]]


## Every Friday is a boss day.
func is_boss_day(index: int) -> bool:
	return index % DAYS.size() == DAYS.size() - 1


## Today has a boss and it's Friday's, not a Wednesday mini-boss. Only these give office upgrades.
func is_friday_boss() -> bool:
	return boss != null and is_boss_day(day)


## Whether you have this office upgrade.
func owns(upgrade_title: String) -> bool:
	return _upgrade(upgrade_title) != null


## The office upgrade you own with this title, or null.
func _upgrade(upgrade_title: String) -> Item:
	for upgrade in upgrades:
		if upgrade.title == upgrade_title:
			return upgrade
	return null


## Paper Jam hides numbers until they land, unless a Window Office lets you see them.
func numbers_hidden() -> bool:
	return boss != null and boss.hides_numbers() and not owns("Window Office")


func desk_slots() -> int:
	return DESK_SLOTS + (1 if owns("Bigger Desk") else 0)


func memo_slots() -> int:
	return MEMO_SLOTS + (1 if owns("Second Inbox") else 0)


## Synergy multiplies Output. It starts at 1, Training and some desk items add to it, and others multiply it.
## Multipliers stack on each other, so a good build gets to big numbers fast, like Balatro's x Mult.
func synergy() -> float:
	var total := 1.0 + synergy_today
	for item in working_desk():
		total += item.synergy_add(self)  # Every add counts before any multiply, so the order on your desk doesn't matter.
	for item in working_desk() + working_pairs():
		total *= item.synergy_times(self)
	return total


## Output times Synergy. This is what has to reach the day's quota.
func final_score() -> int:
	return int(output * synergy())


## Adds points to Output and pops them up on the page.
func score(points: int, spot: Vector2) -> void:
	output += points
	var frame := Engine.get_process_frames()
	for tally in tallies:
		if tally.frame == frame and tally.spot.distance_to(spot) < SAME_MOMENT_SPOT:
			tally.parts.append(points)  # Like a merge's Stapler bonus: it joins the merge's count-up.
			return
	tallies.append({spot = spot, parts = [points], frame = frame, seconds = 0.0})


## The Clock Out button shows once today's quota is met and there's paper left to save.
func can_clock_out() -> bool:
	return not day_over and not boss_memo and not picking_title and flight.is_empty() and papers_left > 0 \
			and final_score() >= day_quota()


## Ends the day now. Unthrown papers, up to MOST_CARRIED, go into tomorrow's stack.
func clock_out() -> void:
	carried = mini(MOST_CARRIED, papers_left)
	clocked_out = carried
	for item in _working_items():
		item.on_clock_out(self)
	happened.emit("clock_out", {saved = carried})
	stack.clear()
	papers_left = 0
	paper_number = 0
	paper_special = ""
	end_day()


## Checks the quota. If you made it, the drawer opens with three things to choose from,
## or with office upgrades after beating a boss.
func end_day() -> void:
	day_over = true
	var missed := final_score() < day_quota()
	var parachute := _upgrade("Golden Parachute")
	if missed and boss == null and parachute and not parachute.used:
		parachute.used = true
		missed = false  # Saved, once a run. The drawer opens as usual, with its own heading.
	if not missed:
		happened.emit("day_over", {score = final_score(), quota = day_quota()})
	if missed:
		var who := "" if boss == null else ("The bosses" if boss is DoubleBoss else boss.title)
		_lose("Missed the quota" if boss == null else "%s beat you" % who)
	elif day == WEEKS * DAYS.size() - 1:
		run_over = true
		message = "You survived the month!"
		if Daily.on():
			message = "Daily assignment done!"
		elif Career.promote_from(title):
			message = "Promoted to %s!" % Career.TITLES[title + 1]
		message_lost = false
		happened.emit("run_over", {won = true, reason = message})
	else:
		offers = make_drawer_offers()
		drawer_seconds = 0.0


## What goes in the drawer after today: office upgrades after a Friday boss, or else the usual things.
func make_drawer_offers() -> Array[Item]:
	var picked := make_upgrade_offers() if is_friday_boss() else make_offers()
	return picked if not picked.is_empty() else make_offers()  # You already own every office upgrade.


## A few office upgrades you don't have yet, to choose from after beating a boss.
func make_upgrade_offers() -> Array[Item]:
	var pool := Catalog.new_items(Catalog.UPGRADES).filter(func(upgrade): return not owns(upgrade.title))
	Daily.seed_for("upgrades", day)
	pool.shuffle()
	var picked: Array[Item] = []
	picked.assign(pool.slice(0, BOSS_REWARD_CHOICES))
	return picked


func _lose(reason: String) -> void:
	flight = {}  # A paper still in the air doesn't land and score after the run is over.
	day_over = true
	run_over = true
	message = reason
	message_lost = true
	if day >= WEEKS * DAYS.size():
		Career.record_overtime(overtime_weeks())
	happened.emit("run_over", {won = false, reason = reason})


## Three different things for the drawer, mixed at random but never all the same kind.
## Desk items come up most often (see OFFER_WEIGHTS).
func make_offers() -> Array[Item]:
	Daily.seed_for("offers", day)
	var pool := _offer_pool()
	var picked: Array[Item] = []
	for attempt in 20:
		picked = []
		var left := pool.duplicate()
		while picked.size() < (4 if owns("Expense Account") else 3) and not left.is_empty():
			var item := _weighted_pick(left)
			left.erase(item)
			picked.append(item)
		var kinds := picked.map(func(item): return item.kind)
		if kinds.count(kinds[0]) < kinds.size():
			break
	return picked


## Everything that could go in the drawer right now.
func _offer_pool() -> Array[Item]:
	var pool: Array[Item] = []
	for item in Catalog.new_items():
		match item.kind:
			"Desk item":
				if desk_items.size() < desk_slots() and not desk_items.any(func(owned): return owned.title == item.title):
					pool.append(item)
			"Memo":
				if memos.size() < memo_slots():
					pool.append(item)
			"Training":
				# A course you've taken is offered again as itself, so taking it raises its level.
				var owned := courses.filter(func(course): return course.title == item.title)
				pool.append(owned[0] if owned else item)
			_:
				pool.append(item)
	return pool


func _weighted_pick(items: Array) -> Item:
	var total := 0
	for item in items:
		total += OFFER_WEIGHTS[item.kind]
	var roll := randi_range(1, total)
	for item in items:
		roll -= OFFER_WEIGHTS[item.kind]
		if roll <= 0:
			return item
	return items[-1]


## Everything you've picked up this run that an offer could go with.
func owned_items() -> Array[Item]:
	return desk_items + memos + special_papers + courses


## Puts an item where it belongs: on your desk, with your memos, into your paper, or into Training.
func take(item: Item) -> void:
	match item.kind:
		"Desk item":
			desk_items.append(item)
			for pair in pairs:
				if item.title in pair.needs and pair.complete(desk_items):
					Collection.unlock(Pair.PREFIX + pair.title)
					awards.show_slip("Perfect pair!", pair.title)
		"Memo": memos.append(item)
		"Special paper": special_papers.append(item)
		"Office upgrade": upgrades.append(item)
		"Training":
			if item in courses:
				item.level += 1
			else:
				courses.append(item)
	happened.emit("take", {item = item})


## Uses up a memo from your desk.
func use_memo(index: int) -> void:
	var memo: Item = memos[index]
	memos.remove_at(index)
	memo.use(self)
	happened.emit("memo", {item = memo})


## Adds plain papers to the bottom of today's stack (Rush Order).
func add_papers(count: int) -> void:
	Daily.seed_for("extra", day)
	for i in count:
		stack.push_front({number = NEW_PAPER_NUMBERS.pick_random(), special = ""})
	papers_left += count
	if paper_number == 0 and flight.is_empty():
		_deal_paper()


## Removes the ball under this spot (Shred). Says whether it hit one.
func shred_at(spot: Vector2) -> bool:
	for ball in get_balls():
		if ball.position.distance_to(spot) < ball.radius() + 8:
			if promoting:
				if ball.junk or ball.gear:
					continue
				promote(ball)
				promoting = false
				shredding = false
				return true
			_add_effect("shred!", ball.position, Doodle.PENCIL)
			happened.emit("shred", {ball = ball})
			ball.queue_free()
			shredding = false
			return true
	return false


## Swaps a ball for one a step higher, and scores it like a merge (Promotion Letter, Rubber Stamp).
func promote(ball: Ball) -> void:
	var bigger := spawn_ball(ball.number * 2, ball.position, 0, ball.dot)
	bigger.wild = ball.wild
	bigger.glitter = ball.glitter
	bigger.special = ball.special
	bigger.linear_velocity = ball.linear_velocity
	ball.merged = true  # So it can't merge in the moment before it's gone.
	ball.queue_free()
	score(merge_points(bigger), bigger.position)


func touching(a: Ball, b: Ball, margin := TOUCH_MARGIN) -> bool:
	var gap := a.position.distance_to(b.position) - a.radius() - b.radius()
	return gap < margin


## Replaces two balls with one ball of this number, scores it, and lets items react to the merge.
func combine(a: Ball, b: Ball, number: int) -> void:
	if a.merged or b.merged:
		return
	a.merged = true
	b.merged = true
	seconds_since_merge = 0.0
	var spot := (a.position + b.position) / 2.0
	for item in _working_items():
		number = item.merge_number(self, number)
	var ball := spawn_ball(number, spot, 0, a.dot)  # Dots only merge with dots, so both are or neither is.
	ball.linear_velocity = (a.linear_velocity + b.linear_velocity) / 2.0 + Vector2(0, -MERGE_POP)
	a.queue_free()
	b.queue_free()
	# Same rule as 2048 (a merge scores the new number), times the chain: x1, then x2, x3 for each quick merge after it.
	chain = chain + 1 if chain_left > 0.0 else 1
	chain_left = chain_seconds()
	score(chain_points(ball), spot)
	if a.glitter or b.glitter:
		synergy_today += GLITTER_BONUS
		_add_effect("+%s Synergy" % GLITTER_BONUS, SYNERGY_NOTE_SPOT, Doodle.RED_PEN)
	for item in _working_items() + _paper_of(a) + _paper_of(b):
		item.on_merge(self, ball, [a, b])
	happened.emit("merge", {ball = ball, chain = chain, points = chain_points(ball)})


## The special paper this ball came from, as a list of one, or an empty list for plain paper.
## That paper's on_land and on_merge are called for its own ball only.
func _paper_of(ball: Ball) -> Array[Item]:
	for paper in special_papers:
		if paper.title == ball.special:
			return [paper]
	return []


## Desk items, Training, and a Friday boss are always working. Memos wait to be tapped,
## special paper is in your stack, and office upgrades are checked by name.
func _working_items() -> Array[Item]:
	return working_desk() + working_pairs() + courses + ([boss] if boss else [])


## Papers in DULL_FIRST only do something next to other balls, so none is the first paper in hand.
## If one is next up, it trades places with the nearest plain paper further along. With no plain paper, it stays.
func _keep_dull_papers_off_top() -> void:
	if stack.is_empty() or not stack[-1].special in DULL_FIRST:
		return
	for i in range(stack.size() - 2, -1, -1):
		if stack[i].special == "":
			var first: Dictionary = stack[-1]
			stack[-1] = stack[i]
			stack[i] = first
			return


func _deal_paper() -> void:
	if stack.is_empty():
		paper_number = 0
		paper_special = ""
		return
	var paper: Dictionary = stack.pop_back()
	paper_number = paper.number
	paper_special = paper.special


func _land(landed: Dictionary) -> void:
	var number: int = landed.number
	var aim: Vector2 = landed.aim
	var result := landing_result(aim)
	if result == "in" and boss and boss.bin_closed():
		result = "In a meeting!"
	happened.emit("land" if result == "in" else "miss", {number = number, special = landed.special, spot = landed.end, power = throw_power(aim)})
	if result == "in" and landed.special in SPREAD_PAPERS:
		_spread(landed)
	elif result == "in":
		var ball := spawn_ball(number, Vector2(landed.end.x, BIN_TOP + Ball.radius_for(number)))
		ball.wild = landed.special == "Wild Sticky Note"
		ball.glitter = landed.special == "Glitter Paper"
		ball.gear = landed.special == "Gear"
		ball.blank = landed.special == "Blank"
		ball.special = landed.special
		ball.linear_velocity = Vector2(0, lerpf(SOFTEST_DROP, HARDEST_DROP, throw_power(aim)))
		if not ball.blank:
			score(number, landed.end)  # Every paper that goes in scores its number, so each good throw feels rewarding.
		for item in _working_items() + _paper_of(ball):
			item.on_land(self, ball)
	else:
		_add_effect(result, landed.end, Doodle.PENCIL)

	if papers_left > 0:
		_deal_paper()
		return
	var this_day := day_id
	await get_tree().create_timer(SECONDS_TO_SETTLE, false).timeout  # false: waits too while you're in the hallway.
	# Keep merging until the bin settles, so a chain still rolling at the end counts toward a high score.
	var waited := SECONDS_TO_SETTLE
	while get_tree().paused or (not bin_settled() and waited < MOST_SECONDS_TO_SETTLE):
		await get_tree().physics_frame
		if not get_tree().paused:
			waited += get_physics_process_delta_time()
	# A Rush Order may have added papers meanwhile, and the last of them may still be in the air.
	if day_id == this_day and not day_over and papers_left == 0 and flight.is_empty():
		end_day()


## Nothing is moving, no gear is spinning, and nothing has merged for a moment.
func bin_settled() -> bool:
	return spinning.is_empty() and seconds_since_merge >= QUIET_SECONDS \
			and get_balls().all(func(ball): return ball.linear_velocity.length() < SETTLED_SPEED)


## Confetti bursts into tiny dots and the Envelope of 1s spills 1s, spread evenly across the mouth.
func _spread(landed: Dictionary) -> void:
	var count: int = SPREAD_PAPERS[landed.special]
	for i in count:
		var x := lerpf(mouth_left() + 30, mouth_right() - 30, i / (count - 1.0))
		var ball := spawn_dot(x) if landed.special == "Confetti" else spawn_ball(1, Vector2(x, BIN_TOP + Ball.radius_for(1)))
		score(land_points(ball), ball.position)
		for item in _working_items():
			item.on_land(self, ball)


## Two touching balls merge into one: matching numbers double, and a wild one takes the other's number.
func _merge(a: Ball, b: Ball) -> void:
	var number := a.number * 2
	if a.wild and b.wild:
		number = 2
	elif a.wild:
		number = b.number * 2
	combine(a, b, number)


func _add_effect(words: String, spot: Vector2, color: Color) -> void:
	effects.append({words = words, spot = spot, color = color, seconds = 0.0})


func _process(delta: float) -> void:
	drawer_seconds += delta
	for effect in effects:
		effect.seconds += delta
	effects = effects.filter(func(effect): return effect.seconds < EFFECT_SECONDS)
	for tally in tallies:
		tally.seconds += delta
	tallies = tallies.filter(func(tally): return tally.seconds < POP_STEP * tally.parts.size() + EFFECT_SECONDS)

	if not flight.is_empty():
		flight.seconds += delta
		if flight.seconds >= FLIGHT_SECONDS:
			var landed := flight
			flight = {}
			_land(landed)

	_redraw_changed_layers()


## Draws the page, the rim and the overlay again only if something on them changed or is moving.
func _redraw_changed_layers() -> void:
	var look := _page_look()
	if look != page_look or _shows_wild_paper():
		page_look = look
		queue_redraw()
	if squeeze != bin_front_look:
		bin_front_look = squeeze
		bin_front.queue_redraw()
	look = _overlay_look()
	if look != overlay_look or _overlay_moving():
		overlay_look = look
		overlay.queue_redraw()


## Everything the page shows, squashed into one number. Anything new drawn in _draw has to be added here.
func _page_look() -> int:
	return hash([day, clips, promoting, chain >= 2, title, output, synergy(), day_quota(), squeeze, wind(), shredding, day_over, swiping, swipe_now,
			boss.title if boss else friday_boss(day / DAYS.size()).title, numbers_hidden(), can_clock_out(), can_leave(),
			desk_items.map(func(item): return item.label()), memos.map(func(item): return item.title),
			courses.map(func(item): return [item.title, item.level]), special_papers.map(func(item): return item.title),
			upgrades.map(func(item): return item.title), paper_number, paper_special, papers_left, stack.slice(-2)])


## A wild paper's stripes turn, so the page keeps drawing while one is in your hand or next up.
func _shows_wild_paper() -> bool:
	return paper_special == "Wild Sticky Note" or stack.slice(-2).any(func(paper): return paper.special == "Wild Sticky Note")


## Everything the overlay shows while nothing on it moves. Anything new drawn in _draw_overlay has to be added here.
func _overlay_look() -> int:
	var shown := pinned if pinned else item_at(pointer)
	return hash([shown.title if shown else "", shown.level if shown else 0, pinned != null, swiping, leaving, picking_title,
			picked_title, highest_title, boss_memo, message, day_id, day_over, clocked_out,
			offers.map(func(item): return item.title), flight.is_empty(), effects.size(), tallies.size(), chain])


## Something on the overlay is moving, so it has to be drawn every frame.
func _overlay_moving() -> bool:
	return not flight.is_empty() or not effects.is_empty() or not tallies.is_empty() or (chain >= 2 and not day_over) \
			or (not offers.is_empty() and drawer_seconds < DRAWER_SECONDS + 0.1) or (boss_memo and drawer_seconds < 0.8)


func _physics_process(delta: float) -> void:
	if day_over:
		return
	seconds_since_merge += delta
	chain_left = maxf(0.0, chain_left - delta)
	if chain_left == 0.0 and chain > 0:
		happened.emit("chain_over", {length = chain})
		chain = 0
	if not quota_reached and final_score() >= day_quota():
		quota_reached = true
		happened.emit("quota_reached", {})
	for item in _working_items() + special_papers:
		item.on_physics(self, delta)
	_spin_gears(delta)
	if sides.size() == 2:
		sides[0].position.x = squeeze
		sides[1].position.x = -squeeze
	_merge_touching_twins()
	for ball in get_balls():
		if ball.position.y > OFF_THE_PAGE:
			ball.queue_free()  # Spilled out of the bin and fell off the page.
			continue
		if _on_ledge(ball):
			ball.queue_free()  # Spilled, and caught on the floor that sticks out under the sides.
			continue
		if _under_floor(ball):
			# A big crush squeezed it through the floor. Spilled balls fall outside the corners, so this one belongs inside.
			ball.position = Vector2(clampf(ball.position.x, BIN_BOTTOM_LEFT + squeeze, BIN_BOTTOM_RIGHT - squeeze), BIN_BOTTOM - ball.radius())
			ball.linear_velocity = Vector2.ZERO
		ball.time_over_rim = ball.time_over_rim + delta if _resting_over_rim(ball) else 0.0
		if ball.time_over_rim > SECONDS_OVER_RIM_TO_OVERFLOW:
			_lose("The bin overflowed")
			return


## Merges every pair of touching balls that can merge. Checked every physics step instead of
## waiting for collision reports, because a quick bounce can come and go without one.
func _merge_touching_twins() -> void:
	var balls := get_balls()
	for i in balls.size():
		for j in range(i + 1, balls.size()):
			var a: Ball = balls[i]
			var b: Ball = balls[j]
			if can_merge(a, b) and touching(a, b):
				_merge(a, b)


## Whether these two would merge if they touched. Junk never merges, Reply All's big 1s only merge with your
## own 1s, and dots only with dots.
func can_merge(a: Ball, b: Ball) -> bool:
	if a.junk or b.junk or (a.size > 0 and b.size > 0) or a.dot != b.dot:
		return false
	return a.number == b.number or a.wild or b.wild


## Low down and outside the bin's bottom corners, where only a spilled ball can be.
func _on_ledge(ball: Ball) -> bool:
	var outside := ball.position.x < BIN_BOTTOM_LEFT + squeeze - ball.radius() or ball.position.x > BIN_BOTTOM_RIGHT - squeeze + ball.radius()
	return outside and not ball.freeze and ball.position.y > BIN_BOTTOM - ball.radius() - FLOOR_DIP


func _under_floor(ball: Ball) -> bool:
	var under_bin := ball.position.x > BIN_BOTTOM_LEFT - SIDE_THICKNESS and ball.position.x < BIN_BOTTOM_RIGHT + SIDE_THICKNESS
	return under_bin and ball.position.y > BIN_BOTTOM + FLOOR_DIP + ball.radius()


## AW's Gear. The moment it lands on something, it grabs the balls touching it and carries them around itself.
## A merge among them, or one full turn, stops it: it lets them go with a fling and becomes a plain ball.
func _spin_gears(delta: float) -> void:
	for gear in get_balls():
		if not gear.gear or gear.freeze or spinning.any(func(spin): return spin.gear == gear):
			continue
		var near := get_balls().filter(func(other): return other != gear and not other.freeze and touching(gear, other, GEAR_GRAB_MARGIN))
		if near.is_empty():
			if gear.position.y > BIN_TOP and gear.linear_velocity.length() < 30.0:
				gear.gear = false  # It landed on nothing, so it's just a plain ball.
			continue
		var grabbed := []
		for ball in near + [gear]:
			ball.freeze_mode = RigidBody2D.FREEZE_MODE_KINEMATIC  # Held balls push others aside as they swing.
			ball.freeze = true
			if ball != gear:
				grabbed.append({ball = ball, angle = (ball.position - gear.position).angle(), distance = gear.position.distance_to(ball.position)})
		spinning.append({gear = gear, grabbed = grabbed, turned = 0.0})

	for spin in spinning.duplicate():
		spin.turned += TAU / GEAR_TURN_SECONDS * delta
		var merged: bool = not _alive(spin.gear) or spin.grabbed.any(func(held): return not _alive(held.ball))
		if merged or spin.turned >= TAU:
			_stop_gear(spin)
			continue
		spin.gear.gear_spin = spin.turned
		for held in spin.grabbed:
			var around: Vector2 = spin.gear.position + Vector2.from_angle(held.angle + spin.turned) * held.distance
			held.ball.position = _inside_bin(around, held.ball.radius())


func _stop_gear(spin: Dictionary) -> void:
	var speed := TAU / GEAR_TURN_SECONDS
	for held in spin.grabbed:
		if _alive(held.ball):
			held.ball.freeze = false
			var along := Vector2.from_angle(held.angle + spin.turned + PI / 2.0)  # The way it was swinging.
			held.ball.linear_velocity = along * speed * held.distance * GEAR_FLING
	if _alive(spin.gear):
		spin.gear.freeze = false
		spin.gear.gear = false
	spinning.erase(spin)


## Untyped, since a merged ball may already be freed, and a freed object fails a type check.
func _alive(ball) -> bool:
	return is_instance_valid(ball) and not ball.is_queued_for_deletion()


## The nearest spot to this one where a ball of this size fits inside the bin's walls.
func _inside_bin(spot: Vector2, radius: float) -> Vector2:
	var y := minf(spot.y, BIN_BOTTOM - radius)
	var down := inverse_lerp(BIN_TOP, BIN_BOTTOM, y)
	var left := lerpf(mouth_left(), BIN_BOTTOM_LEFT + squeeze, down) + radius
	var right := lerpf(mouth_right(), BIN_BOTTOM_RIGHT - squeeze, down) - radius
	return Vector2(clampf(spot.x, left, right), y)


func _resting_over_rim(ball: Ball) -> bool:
	var inside_bin := ball.position.x > mouth_left() and ball.position.x < mouth_right()
	var above_rim := ball.position.y - ball.radius() < BIN_TOP
	var resting := not ball.freeze and ball.linear_velocity.length() < 30.0  # A gear swinging it around isn't resting.
	return inside_bin and above_rim and resting


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		pointer = make_input_local(event).position
		if swiping:
			swipe_now = pointer
			swipe_points.append(swipe_now)
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		return
	var spot: Vector2 = make_input_local(event).position
	var now := Time.get_ticks_msec() / 1000.0
	# A phone has no hover, so a finger shows the description only while it's down. A tap keeps it open (see pinned).
	pointer = spot if event.pressed else Vector2(-1, -1)

	if picking_title:
		if event.pressed:
			_tap_title_picker(spot)
	elif boss_memo:
		if event.pressed:
			boss_memo = false  # Tapping the memo away starts the boss day.
	elif day_over:
		if event.pressed:
			_tap_after_day(spot)
	elif not event.pressed and swiping:
		swiping = false
		swipe_points.append(spot)
		var seconds := maxf(now - swipe_start_time, 0.05)
		throw((spot - swipe_start) / seconds, bend_of(swipe_points))
	elif event.pressed and can_leave() and on_peeled_corner(spot):
		open_leave_note()
	elif event.pressed and can_clock_out() and CLOCK_OUT.has_point(spot):
		clock_out()
	elif event.pressed and shredding and shred_at(spot):
		pass  # Taps that miss every ball still throw, so an empty bin can't leave you stuck.
	elif event.pressed and pinned and pinned.kind == "Memo" and _use_rect(pinned).has_point(spot):
		var memo := pinned
		pinned = null
		use_memo(memos.find(memo))
	elif event.pressed and item_at(spot):
		pinned = null if item_at(spot) == pinned else item_at(spot)  # Tapping the same item again closes it.
	elif event.pressed and pinned and _description_rect(pinned).has_point(spot):
		pinned = null
	elif event.pressed and paper_number != 0 and spot.y > THROW_ZONE_TOP:
		swiping = true
		swipe_start = spot
		swipe_now = spot
		swipe_points = PackedVector2Array([spot])
		swipe_start_time = now


## Picks an unlocked title, or starts the run with the picked one.
func _tap_title_picker(spot: Vector2) -> void:
	for i in Career.TITLES.size():
		if _title_row(i).has_point(spot) and i <= highest_title:
			picked_title = i
	if CLOCK_IN.has_point(spot):
		title = picked_title
		Career.remember_title(title)
		start_run()
	elif DAILY_BUTTON.has_point(spot):
		Daily.begin()
		title = Daily.TITLE
		start_run()


## Where a title's row sits on the clipboard: CEO at the top, Intern at the bottom.
func _title_row(index: int) -> Rect2:
	var row := Career.TITLES.size() - 1 - index
	return Rect2(Vector2(CLIPBOARD.position.x + 20, CLIPBOARD.position.y + 110 + row * 82), TITLE_ROW)


func _tap_after_day(spot: Vector2) -> void:
	if run_over and HALLWAY_LINK.has_point(spot):
		get_tree().change_scene_to_file(HOME_SCENE)
	elif run_over:
		if report.ready_for_taps() and report.offers_overtime() and RunReport.OVERTIME.has_point(spot):
			work_overtime()
		elif report.ready_for_taps() and report.again_rect().has_point(spot):
			open_title_picker()
		return
	if drawer_seconds < DRAWER_SECONDS:
		return  # Ignore taps while the drawer is still sliding open.
	for i in offers.size():
		if _offer_rect(i).has_point(spot):
			DrawerCards.pop(self, offers[i], _offer_rect(i).get_center())
			take(offers[i])
			if not office.take_another(i):
				office.next_day()
			return
	if _skip_rect().has_point(spot):
		office.next_day()
	elif _can_reroll() and _reroll_rect().has_point(spot):
		_upgrade("Supply Closet").count_today("rerolled")
		offers = make_drawer_offers()


## The item under this spot: a desk item, a memo, or a name on the Training line. Null if none.
func item_at(spot: Vector2) -> Item:
	for i in desk_items.size():
		if _slot_rect(_desk_slot(i), _desk_note_size()).has_point(spot):
			return desk_items[i]
	if _memo_at(spot) >= 0:
		return memos[_memo_at(spot)]
	for note in _pencil_notes():
		if note.rect.has_point(spot):
			return note.item
	if BOSS_PREVIEW.has_point(spot):
		return boss if boss else friday_boss(day / DAYS.size())
	return null


## Training and special paper, written in pencil under the sticky notes: each name and where it sits.
func _pencil_notes() -> Array:
	var notes := []
	var listed := {}  # Title -> how many, so owning the same special paper twice is written once.
	for item in special_papers:
		listed[item.title] = listed.get(item.title, 0) + 1
	for item in working_pairs() + courses + special_papers:
		var words: String = "%s lv %d" % [item.title, item.level] if item.kind == "Training" else item.title
		if item.kind == "Special paper":
			if listed[item.title] == 0:
				continue
			if listed[item.title] > 1:
				words += " x%d" % listed[item.title]
			listed[item.title] = 0
		notes.append({item = item, words = words})
	# A long list wraps onto a second line, and only shrinks if two aren't enough, so it stays readable on a phone.
	var size := NOTES_SIZE
	while true:
		var x := 84.0
		var line := 0
		for note in notes:
			var width := Doodle.font().get_string_size(note.words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
			if x > 84.0 and x + width > 84.0 + NOTES_WIDTH:
				x = 84.0
				line += 1
			note.size = size
			note.rect = Rect2(x, NOTES_LINE_Y - 18 + line * NOTES_LINE_STEP, width, 24)
			x += width + 18
		if line < 2 or size <= 12:
			break
		size -= 1
	return notes


func _slot_rect(center: Vector2, size: float) -> Rect2:
	return Rect2(center - Vector2.ONE * size / 2.0, Vector2.ONE * size)


## The middle of a sticky note slot in a row. The notes get closer together when a row has more of them.
func _slot_in_row(row: Rect2, count: int, index: int) -> Vector2:
	var spacing := minf(84.0, row.size.x / count)
	return Vector2(row.position.x + spacing * (index + 0.5), row.get_center().y)


func _note_size(row: Rect2, count: int) -> float:
	return minf(84.0, row.size.x / count) - SLOT_GAP


func _desk_slot(index: int) -> Vector2:
	return _slot_in_row(DESK_ROW, desk_slots(), index)


func _desk_note_size() -> float:
	return _note_size(DESK_ROW, desk_slots())


func _memo_note_size() -> float:
	return _note_size(MEMO_ROW, memo_slots())


func _memo_at(spot: Vector2) -> int:
	for i in memos.size():
		if _slot_rect(_memo_slot(i), _memo_note_size()).has_point(spot):
			return i
	return -1


func _memo_slot(index: int) -> Vector2:
	return _slot_in_row(MEMO_ROW, memo_slots(), index)


## Where an offer sits in the drawer.
func _offer_rect(index: int) -> Rect2:
	return DrawerCards.rect(index, offers.size())


## The Supply Closet's re-roll button, left of skip. Only there once a day.
func _reroll_rect() -> Rect2:
	return Rect2(Vector2(110, DRAWER_TOP + 348), Vector2(140, 46))


func _can_reroll() -> bool:
	return owns("Supply Closet") and not _upgrade("Supply Closet").today.has("rerolled")


func _skip_rect() -> Rect2:
	return Rect2(Vector2(290, DRAWER_TOP + 348), Vector2(140, 46))


func _build_bin() -> void:
	for side in [[Vector2(BIN_TOP_LEFT, BIN_TOP), Vector2(BIN_BOTTOM_LEFT, BIN_BOTTOM), Vector2.LEFT],
			[Vector2(BIN_TOP_RIGHT, BIN_TOP), Vector2(BIN_BOTTOM_RIGHT, BIN_BOTTOM), Vector2.RIGHT]]:
		var top: Vector2 = side[0]
		var bottom: Vector2 = side[1]
		var outward: Vector2 = side[2] * SIDE_THICKNESS
		# Each side is its own body so The Merger can slide it in, pushing the balls along.
		var body := AnimatableBody2D.new()
		add_child(body)
		_add_blocks(body, [
			_block([top, bottom, bottom + outward]),
			# The corner under it, so the side and the floor leave no diagonal gap between them.
			_block([bottom, bottom + outward, bottom + outward + Vector2.DOWN * FLOOR_THICKNESS, bottom + Vector2.DOWN * FLOOR_THICKNESS]),
		])
		sides.append(body)
	_build_floor()


## The curved floor is a chain of short straight pieces following the drawn curve, which spans
## wall to wall, so a wider bin (Bigger Bin) still slopes every ball toward the middle.
func _build_floor() -> void:
	if floor_body:
		floor_body.queue_free()
	floor_body = StaticBody2D.new()
	add_child(floor_body)
	floor_squeeze = squeeze
	var curve := _floor_curve()
	var down := Vector2.DOWN * FLOOR_THICKNESS
	var pieces := []
	for i in curve.size() - 1:
		pieces.append(_block([curve[i], curve[i + 1], curve[i + 1] + down, curve[i] + down]))
	# Flat floor under each wall, so nothing slips between a wall and the end of the curve.
	var reach := Vector2(SIDE_THICKNESS, 0)
	for corner in [curve[0], curve[curve.size() - 1]]:
		var outward: Vector2 = reach * (-1.0 if corner.x < 360 else 1.0)
		pieces.append(_block([corner, corner + outward, corner + outward + down, corner + down]))
	_add_blocks(floor_body, pieces)


func _add_blocks(body: PhysicsBody2D, blocks: Array) -> void:
	for block in blocks:
		var shape := CollisionShape2D.new()
		shape.shape = block
		body.add_child(shape)


## A solid block with these corners.
func _block(corners: Array) -> ConvexPolygonShape2D:
	var block := ConvexPolygonShape2D.new()
	block.points = PackedVector2Array(corners)
	return block


## Points along the bin's curved floor, from the bottom left corner to the bottom right.
func _floor_curve() -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in 13:
		points.append(_floor_point(i / 12.0))
	return points


## A point on the curved floor: 0 is the bottom left corner, 1 the bottom right.
func _floor_point(t: float) -> Vector2:
	var angle := lerpf(PI, 0.0, t)
	var half_width := (BIN_BOTTOM_RIGHT - BIN_BOTTOM_LEFT) / 2.0 - squeeze
	return Vector2(360, BIN_BOTTOM) + Vector2(cos(angle) * half_width, sin(angle) * FLOOR_DIP)


# Everything below only draws. Order: the page, the score, the upgrades, the bin, your hand.

func _draw() -> void:
	_draw_page()
	_draw_score()
	_draw_upgrades()
	_draw_bin()
	_draw_hand()


func _draw_page() -> void:
	Doodle.notebook_page(self)
	_draw_shelf()


## The wooden shelf the desk items stand on, held up by two brackets on the wall.
func _draw_shelf() -> void:
	var face := Rect2(SHELF.position.x, SHELF.end.y, SHELF.size.x, SHELF_EDGE)
	# A soft shadow on the wall under the shelf, so it looks like it sticks out from the page.
	draw_rect(Rect2(face.position + Vector2(8, face.size.y), Vector2(face.size.x - 4, 12)), Color(Doodle.SHADOW, 0.08))
	draw_rect(Rect2(face.position + Vector2(5, face.size.y), Vector2(face.size.x - 2, 6)), Doodle.SHADOW)
	_draw_shelf_brackets(face)

	# The top: inset at the back, so it reads as a flat surface seen from a little above.
	var surface := PackedVector2Array([SHELF.position + Vector2(SHELF_INSET, 0), Vector2(SHELF.end.x - SHELF_INSET, SHELF.position.y),
			face.position + Vector2(face.size.x, 0), face.position])
	draw_colored_polygon(surface, WOOD)
	draw_rect(face, WOOD_EDGE)
	for i in 2:  # Grain along the front edge.
		var grain := PackedVector2Array()
		for x in range(int(face.position.x) + 8, int(face.end.x) - 6, 12):
			grain.append(Vector2(x, face.position.y + 7 + i * 8 + sin(x / 40.0 + i * 3.0) * 2.0))
		draw_polyline(grain, WOOD_GRAIN, 1.5, true)
	for i in 4:
		Doodle.line(self, surface[i], surface[(i + 1) % 4], Doodle.INK, 2.5, 100 + i)
	Doodle.line(self, Vector2(face.position.x, face.end.y), face.end, Doodle.INK, 2.5, 105)
	Doodle.line(self, face.position, Vector2(face.position.x, face.end.y), Doodle.INK, 2.5, 106)
	Doodle.line(self, Vector2(face.end.x, face.position.y), face.end, Doodle.INK, 2.5, 107)


## Two wooden brackets screwed to the wall under the shelf, each with a curved brace.
func _draw_shelf_brackets(face: Rect2) -> void:
	for x in SHELF_BRACKETS:
		var top := Vector2(x, face.end.y)
		var bracket := PackedVector2Array([top + Vector2(-BRACKET_SIZE / 2, 0), top + Vector2(BRACKET_SIZE / 2, 0)])
		for i in 9:  # The brace curves in from the outer corner down to the wall strip.
			var t := i / 8.0
			bracket.append(top + Vector2(BRACKET_SIZE / 2 * (1.0 - t), BRACKET_SIZE * (1.0 - cos(t * PI / 2)) * 1.2))
		bracket.append(top + Vector2(-BRACKET_SIZE / 2, BRACKET_SIZE * 1.2))
		draw_colored_polygon(bracket, WOOD_EDGE)
		for i in bracket.size():
			Doodle.line(self, bracket[i], bracket[(i + 1) % bracket.size()], Doodle.INK, 2.5, 90 + i + int(x))
		for y in [8.0, BRACKET_SIZE * 1.2 - 8]:  # Screws into the wall.
			draw_circle(top + Vector2(-BRACKET_SIZE / 2 + 6, y), 3.0, Color.WHITE)
			draw_arc(top + Vector2(-BRACKET_SIZE / 2 + 6, y), 3.0, 0, TAU, 10, Doodle.INK, 1.5, true)
			draw_line(top + Vector2(-BRACKET_SIZE / 2 + 4, y), top + Vector2(-BRACKET_SIZE / 2 + 8, y), Doodle.INK, 1.5)


func _draw_score() -> void:
	var font := Doodle.font()
	_draw_calendar()
	var left := CALENDAR.end.x + 22
	var baseline := 104.0
	var target := day_quota()
	var total := final_score()

	# A pencil underline shows progress. The highlighter only goes on once the quota is met,
	# so it never looks done before it is.
	if total >= target:
		draw_line(Vector2(left - 4, baseline - 10), Vector2(left + SCORE_LINE_WIDTH, baseline - 10), Color(Doodle.HIGHLIGHTERS[1], 0.85), 26.0)
	else:
		draw_line(Vector2(left, baseline + 8), Vector2(left + SCORE_LINE_WIDTH * total / target, baseline + 8), Doodle.PENCIL, 3.0)
	# The "Score 12 / 50" line itself is drawn by Juice, which bumps it when it grows.
	draw_string(font, Vector2(left, baseline + 30), "Output %s  x  Synergy %s" % [RunReport.short(output), String.num(synergy(), 2)],
			HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Doodle.PENCIL)
	Closet.draw_count(self, Vector2(640, 124), clips)

	# This week's boss, in red pen in the top right, so you can plan for Friday all week.
	var shown_boss: Item = boss if boss else friday_boss(day / DAYS.size())
	var heading := "Today's boss" if boss else "Friday's boss"
	if shown_boss is DoubleBoss:
		_draw_double_preview(heading + "es", shown_boss)
		return
	var boss_name: String = shown_boss.title
	draw_string(font, BOSS_PREVIEW.position + Vector2(0, 18), heading, HORIZONTAL_ALIGNMENT_RIGHT, BOSS_PREVIEW.size.x,
			16, Doodle.PENCIL)
	draw_string(font, BOSS_PREVIEW.position + Vector2(0, 46), boss_name, HORIZONTAL_ALIGNMENT_RIGHT, BOSS_PREVIEW.size.x,
			26, Doodle.RED_PEN)
	var name_width := font.get_string_size(boss_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x
	BossDoodles.face(self, boss_name, Vector2(BOSS_PREVIEW.end.x - name_width - 24, BOSS_PREVIEW.position.y + 34), 12)


## Two names on two lines, with both faces beside them.
func _draw_double_preview(heading: String, pair: DoubleBoss) -> void:
	var font := Doodle.font()
	draw_string(font, BOSS_PREVIEW.position + Vector2(0, 14), heading, HORIZONTAL_ALIGNMENT_RIGHT, BOSS_PREVIEW.size.x,
			16, Doodle.PENCIL)
	for i in 2:
		var words: String = pair.bosses[i].title
		var y := 38.0 + i * 22
		draw_string(font, BOSS_PREVIEW.position + Vector2(0, y), words, HORIZONTAL_ALIGNMENT_RIGHT, BOSS_PREVIEW.size.x,
				21, Doodle.RED_PEN)
		var wide := font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x
		BossDoodles.face(self, words, Vector2(BOSS_PREVIEW.end.x - wide - 16, BOSS_PREVIEW.position.y + y - 7), 8)


## A tear-off desk calendar: the week on a red band, and the day under it. Fridays are red.
func _draw_calendar() -> void:
	draw_rect(Rect2(CALENDAR.position + Vector2(4, 5), CALENDAR.size), Doodle.SHADOW)
	draw_rect(CALENDAR, Color.WHITE)
	var band := Rect2(CALENDAR.position, Vector2(CALENDAR.size.x, 30))
	draw_rect(band, Doodle.RED_PEN)
	Doodle.text(self, "Week %d" % (day / DAYS.size() + 1), band.get_center(), 18, Color.WHITE)
	var weekday: String = DAYS[day % DAYS.size()]
	Doodle.text(self, weekday.substr(0, 3), CALENDAR.get_center() + Vector2(0, 8), 44,
			Doodle.RED_PEN if is_boss_day(day) else Doodle.INK)
	Doodle.text(self, "day %d of 5" % (day % DAYS.size() + 1), CALENDAR.get_center() + Vector2(0, 44), 14, Doodle.PENCIL)
	draw_string(Doodle.font(), Vector2(CALENDAR.position.x, CALENDAR.end.y + 24), "daily run" if Daily.on() else "as " + Career.TITLES[title],
			HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Doodle.PENCIL)  # Your job title this run.
	var corners := [CALENDAR.position, Vector2(CALENDAR.end.x, CALENDAR.position.y), CALENDAR.end, Vector2(CALENDAR.position.x, CALENDAR.end.y)]
	for i in 4:
		Doodle.line(self, corners[i], corners[(i + 1) % 4], Doodle.INK, 2.5, 60 + i)
	for x in [CALENDAR.position.x + 26, CALENDAR.end.x - 26]:  # The binding rings.
		draw_arc(Vector2(x, CALENDAR.position.y), 7, PI * 0.9, TAU * 1.05, 10, Doodle.INK, 2.5, true)


func _draw_upgrades() -> void:
	var font := Doodle.font()
	draw_string(font, Vector2(540, 192), "Memos (tap)", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Doodle.PENCIL)
	for i in desk_slots():
		var center := _desk_slot(i)
		var size := _desk_note_size()
		if i >= desk_items.size():
			Doodle.sticky_note(self, center, size, "", i)  # An empty, dashed slot.
		else:
			DeskDoodles.desk_item(self, desk_items[i].title, center, size, i)
			if i >= working_desk().size():
				draw_rect(Rect2(center - Vector2.ONE * size / 2.0, Vector2.ONE * size), Color(Doodle.PAPER, 0.7))
				Doodle.text(self, "off", center, 24, Doodle.RED_PEN)
			_draw_item_name(desk_items[i].label(), center.x, size + SLOT_GAP)
	for i in memo_slots():
		var title := memos[i].title if i < memos.size() else ""
		DeskDoodles.memo(self, _memo_slot(i), _memo_note_size(), title, 10 + i)

	var notes := [] if shredding else _pencil_notes()  # The shred prompt takes their place.
	for note in notes:
		if chain >= 2 and note.rect.position.y > notes[0].rect.position.y:
			break  # The chain banner covers the second line.
		if note.item is Pair:
			var middle: float = note.rect.get_center().y + 1
			draw_line(Vector2(note.rect.position.x - 4, middle), Vector2(note.rect.end.x + 4, middle), Color(Doodle.HIGHLIGHTERS[1], 0.9), 20.0)
		draw_string(font, note.rect.position + Vector2(0, 18), note.words, HORIZONTAL_ALIGNMENT_LEFT, -1, note.size,
				Doodle.INK if note.item is Pair else Doodle.PENCIL.darkened(0.35))
	if shredding:
		Doodle.text(self, "Tap a ball to promote it" if promoting else "Tap a ball to shred it", Vector2(360, 358), 26, Doodle.RED_PEN)


## A desk item's name under it, on a little white label stuck to the shelf's edge.
func _draw_item_name(words: String, x: float, width: float) -> void:
	var size := Doodle.fitting_size(words, 15, width - 10)
	var wide := Doodle.font().get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + 8
	var tag := Rect2(x - wide / 2.0, ITEM_NAME_Y - 9, wide, 18)
	draw_rect(tag, Color.WHITE)
	draw_rect(tag, Color(Doodle.INK, 0.6), false, 1.0)
	Doodle.text(self, words, Vector2(x, ITEM_NAME_Y), size, Doodle.INK)


## The back of the bin, drawn under the balls. The front rim is drawn over them, in _draw_bin_front.
func _draw_bin() -> void:
	if bin_look != "mesh":
		Bins.back(self, bin_look)
		return
	var body := _bin_outline()
	for i in range(-4, 17):  # See-through wire diamonds.
		_bin_mesh_wire(i / 16.0, 0.25)
		_bin_mesh_wire(i / 16.0, -0.25)
	_bin_back_rim(6.0, MESH_BAND)
	Doodle.line(self, body[0], body[25], Doodle.INK, 3.0, 1)  # Left side, rim to floor.
	Doodle.line(self, body[12], body[13], Doodle.INK, 3.0, 2)
	var floor_width := (_floor_point(1.0).x - _floor_point(0.0).x) / 2.0
	Doodle.arc(self, Vector2(360, BIN_BOTTOM), Vector2(floor_width, FLOOR_DIP), 0, PI, Doodle.INK, 3.0, 3)
	_bin_ring(0.96, Doodle.INK, 2.0)  # A solid band around the bottom.


## The front half of the rim, over the balls, so the bin looks round.
func _draw_bin_front() -> void:
	if bin_look != "mesh":
		Bins.front(self, bin_front, bin_look)
		return
	var center := Vector2(360, BIN_TOP)
	var band := _rim_points(0.0)  # A solid band of metal around the top of the mesh.
	var lower := _rim_points(MESH_BAND_HEIGHT)
	lower.reverse()
	bin_front.draw_colored_polygon(band + lower, MESH_BAND)
	Doodle.arc(bin_front, center, _mouth_radii(), 0, PI, Doodle.INK, 4.0, 5)
	Doodle.arc(bin_front, center + Vector2(0, MESH_BAND_HEIGHT), _mouth_radii(), 0.04, PI - 0.04, Doodle.INK, 2.5, 6)


## The bin's outline: the back of the rim from left to right, then the floor from right to left.
func _bin_outline() -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in 13:
		points.append(Vector2(360, BIN_TOP) + Vector2.from_angle(PI + PI * i / 12.0) * _mouth_radii())
	for i in 13:
		points.append(_floor_point(1.0 - i / 12.0))
	return points


## A point on the front of the bin. Across goes 0 to 1 from the left side to the right; down goes 0 to 1 from rim to floor.
func _bin_front(across: float, down: float) -> Vector2:
	var rim := Vector2(360, BIN_TOP) + Vector2(-cos(PI * across), sin(PI * across)) * _mouth_radii()
	return rim.lerp(_floor_point(across), down)


## Points along the front of the rim, from right to left, moved down this far.
func _rim_points(drop: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in 25:
		points.append(Vector2(360, BIN_TOP + drop) + Vector2.from_angle(PI * i / 24.0) * _mouth_radii())
	return points


## The back of the rim as a band: an ink line with a lighter stripe inside it.
func _bin_back_rim(width: float, fill: Color) -> void:
	Doodle.arc(self, Vector2(360, BIN_TOP), _mouth_radii(), PI, TAU, Doodle.INK, width, 4)
	Doodle.arc(self, Vector2(360, BIN_TOP), _mouth_radii(), PI, TAU, fill, width - 4.0, 4)


## A line around the bin this far down, across its front.
func _bin_ring(down: float, color: Color, width: float) -> void:
	var points := PackedVector2Array()
	for i in 17:
		points.append(_bin_front(i / 16.0, down))
	draw_polyline(points, color, width, true)


## One diagonal wire of the mesh: starts this far across at the rim and slants by this much on the way down.
## Only the part on the bin's front is drawn.
func _bin_mesh_wire(start: float, slant: float) -> void:
	var points := PackedVector2Array()
	for i in 21:
		var down := i / 20.0
		var across := start + slant * down
		if across >= 0.0 and across <= 1.0:
			points.append(_bin_front(across, down))
	if points.size() > 1:
		draw_polyline(points, Color(Doodle.INK, 0.22), 1.5, true)


func _draw_hand() -> void:
	# A pencil circle marks where you throw from.
	Doodle.arc(self, THROW_SPOT + Vector2(0, 40), Vector2(70, 16), 0, TAU + 0.3, Color(Doodle.PENCIL, 0.6), 2.0, 70)
	if paper_number != 0 and not day_over:
		if swiping:
			# Gray pencil aim line pointing where your finger is pulling.
			var pull := swipe_now - swipe_start
			if pull.length() > 10 and not (boss and boss.hides_aim()):
				draw_dashed_line(THROW_SPOT, THROW_SPOT + pull.normalized() * 220, Doodle.PENCIL, 2.0, 10.0)
		_draw_paper(self, THROW_SPOT, paper_number, paper_special, IN_HAND_SCALE, 99)
	if wind() != 0.0:
		Doodle.text(self, "wind  >>>" if wind() > 0 else "<<<  wind", Vector2(360, 990), 28, Doodle.RED_PEN)

	if can_clock_out():
		_draw_clock_out()
	if can_leave():
		_draw_peeled_corner()

	_draw_inbox_tray()
	if not stack.is_empty():
		Doodle.text(self, "next", Vector2(590, 1060), 22, Doodle.PENCIL)
		_draw_paper(self, Vector2(590, 1115), stack[-1].number, stack[-1].special, 0.9, 98)
	if owns("Window Office") and stack.size() > 1:
		_draw_paper(self, Vector2(670, 1120), stack[-2].number, stack[-2].special, 0.6, 97)


## The bottom-left corner of the page, peeled up, with "hallway" written on the desk under it. Tap it to leave.
func _draw_peeled_corner() -> void:
	var corner := Vector2(0, 1280)
	var along := corner + Vector2(PEEL_SIZE, 0)
	var up := corner - Vector2(0, PEEL_SIZE)
	draw_colored_polygon(PackedVector2Array([corner, along, up]), UNDER_PAGE)
	Doodle.text(self, "hallway", corner + Vector2(32, -30), 18, Doodle.PENCIL)
	# The flap is the corner folded over the line from `along` to `up`, so its tip lands on the page.
	var flap := PackedVector2Array([along, up, corner + Vector2(PEEL_SIZE, -PEEL_SIZE) * PEEL_REACH])
	draw_colored_polygon(DeskDoodles._moved(flap, Vector2(3, -3)), Doodle.SHADOW)
	draw_colored_polygon(flap, Color.WHITE)
	for i in 3:
		Doodle.line(self, flap[i], flap[(i + 1) % 3], Doodle.INK, 2.0, 150 + i)


## Whether this spot is on the peeled corner. A little past the fold counts, so a thumb finds it.
func on_peeled_corner(spot: Vector2) -> bool:
	return spot.x + (1280.0 - spot.y) < PEEL_SIZE * PEEL_TAP_REACH


## Whether you can leave for the hallway now: only while you're throwing, not mid-swipe or on a note.
func can_leave() -> bool:
	return not day_over and not boss_memo and not picking_title and not swiping and not leaving


## Pauses the run and asks whether to head to the hallway.
func open_leave_note() -> void:
	leaving = true
	get_tree().paused = true
	overlay.queue_redraw()


## "go" opens the hallway over the paused run. Anywhere else goes back to work.
func tap_leave_note(spot: Vector2) -> void:
	leaving = false
	if LEAVE_GO.has_point(spot):
		hallway = CanvasLayer.new()
		hallway.layer = HALLWAY_LAYER
		hallway.process_mode = Node.PROCESS_MODE_ALWAYS  # The run stays paused under it.
		var home: Home = load(HOME_SCENE).instantiate()
		home.back_to_run = back_to_work
		hallway.add_child(home)
		add_child(hallway)
	else:
		get_tree().paused = false
	overlay.queue_redraw()


## Closes the hallway and carries on with the run exactly where it was.
func back_to_work() -> void:
	if hallway:
		hallway.queue_free()
		hallway = null
	get_tree().paused = false
	RenderingServer.set_default_clear_color(Doodle.PAPER)
	bin_look = Bins.chosen()  # You may have switched bins out there.
	queue_redraw()
	bin_front.queue_redraw()


## The note that asks before you leave. The run waits under it, paused, until you clock back in.
func _draw_leave_note() -> void:
	overlay.draw_rect(Rect2(0, 0, 720, 1280), Color(Doodle.PAPER, 0.6))
	Doodle.sticky_note(overlay, Vector2(360, 620), 400, " ", 6)
	Doodle.text(overlay, "Head to the hallway?", Vector2(360, 530), 34, Doodle.INK)
	Doodle.text(overlay, "Your run waits right here", Vector2(360, 585), 22, Doodle.PENCIL)
	Doodle.text(overlay, "until you clock back in.", Vector2(360, 615), 22, Doodle.PENCIL)
	overlay.draw_rect(LEAVE_GO, Color.WHITE)
	overlay.draw_rect(LEAVE_GO, Doodle.INK, false, 2.0)
	Doodle.text(overlay, "go", LEAVE_GO.get_center(), 28, Doodle.INK)
	overlay.draw_rect(LEAVE_STAY, Doodle.HIGHLIGHTERS[1])
	overlay.draw_rect(LEAVE_STAY, Doodle.INK, false, 2.0)
	Doodle.text(overlay, "keep working", LEAVE_STAY.get_center(), 22, Doodle.INK)


## A time card: tap it to end the day and save the papers you haven't thrown.
func _draw_clock_out() -> void:
	var card := CLOCK_OUT
	var saved := mini(MOST_CARRIED, papers_left)
	draw_rect(Rect2(card.position + Vector2(4, 5), card.size), Doodle.SHADOW)
	draw_rect(card, Color("fffdf5"))
	draw_rect(Rect2(card.position, Vector2(card.size.x, 8)), Color(Doodle.HIGHLIGHTERS[3], 0.9))
	draw_rect(card, Color(Doodle.INK, 0.8), false, 2.0)
	Doodle.text(self, "Clock out", card.get_center() + Vector2(0, -6), 26, Doodle.INK)
	Doodle.text(self, "save %d paper%s" % [saved, "" if saved == 1 else "s"], card.get_center() + Vector2(0, 19), 16, Doodle.PENCIL)


## A paper before it lands: a paper airplane, a wild sticky note, or a plain numbered ball.
## During Paper Jam it's a blank ball with a "?", the size of a 1, so its size can't give it away.
func _draw_paper(canvas: CanvasItem, spot: Vector2, number: int, special: String, size: float, seed: int) -> void:
	var radius := Ball.radius_for(number) * size
	if numbers_hidden():
		Doodle.mystery_ball(canvas, spot, Ball.radius_for(1) * size, seed)
	elif special == "Paper Airplane":
		Doodle.paper_airplane(canvas, spot, radius * 1.3, number)
	elif special == "Confetti":
		Doodle.confetti_ball(canvas, spot, Ball.radius_for(4) * size, seed)
	elif special == "Envelope of 1s":
		Doodle.envelope(canvas, spot, Ball.radius_for(4) * size * 2.2)
	else:
		Doodle.paper_ball(canvas, spot, radius, number, seed, 0.0, special == "Wild Sticky Note", special == "Glitter Paper")
		if special == "Blank":
			Doodle.fade(canvas, spot, radius)
		if special == "Gear":
			Doodle.gear_teeth(canvas, spot, radius, 0.0)
		Doodle.paper_mark(canvas, spot, radius, special)


## The wire in-tray on the left. It holds one sheet per paper left, so the stack shrinks as you throw.
func _draw_inbox_tray() -> void:
	var tray_bottom := 1150.0
	# The tray's back and sides, behind the sheets, so it reads as a box and not a flat frame.
	var back_left := Vector2(88, 1082)
	var back_right := Vector2(216, 1082)
	draw_colored_polygon(PackedVector2Array([Vector2(70, 1104), back_left, back_right, Vector2(234, 1104),
			Vector2(224, tray_bottom), Vector2(80, tray_bottom)]), Color(Doodle.INK, 0.06))
	Doodle.line(self, back_left, back_right, Color(Doodle.INK, 0.7), 2.0, 25)
	Doodle.line(self, Vector2(70, 1104), back_left, Color(Doodle.INK, 0.7), 2.0, 26)
	Doodle.line(self, Vector2(234, 1104), back_right, Color(Doodle.INK, 0.7), 2.0, 27)
	for i in mini(papers_left, 14):
		# Each sheet sits a little off from the one below, like a real messy stack.
		var sheet := Rect2(Vector2(84 + (i % 3) * 4, tray_bottom - 10 - i * 7), Vector2(128, 7))
		draw_rect(sheet, Color.WHITE)
		draw_rect(sheet, Color(Doodle.INK, 0.55), false, 1.5)

	# The tray's wire front, drawn over the sheets: a slanted frame with a few slats.
	var top_left := Vector2(70, 1104)
	var top_right := Vector2(234, 1104)
	var bottom_left := Vector2(80, tray_bottom)
	var bottom_right := Vector2(224, tray_bottom)
	for i in range(1, 6):
		var t := i / 6.0
		draw_line(top_left.lerp(top_right, t), bottom_left.lerp(bottom_right, t), Color(Doodle.INK, 0.2), 1.5)
	Doodle.line(self, top_left, bottom_left, Doodle.INK, 3.0, 21)
	Doodle.line(self, bottom_left, bottom_right, Doodle.INK, 3.0, 22)
	Doodle.line(self, bottom_right, top_right, Doodle.INK, 3.0, 23)
	Doodle.line(self, top_left, top_right, Doodle.INK, 2.0, 24)

	# A paper tag hanging off the front with the count.
	var tag := Rect2(Vector2(110, tray_bottom + 10), Vector2(84, 40))
	draw_rect(tag, Color.WHITE)
	draw_rect(tag, Doodle.INK, false, 2.0)
	Doodle.text(self, "IN %d" % papers_left, tag.get_center(), 26, Doodle.INK)


func _mouth_radii() -> Vector2:
	return Vector2((mouth_right() - mouth_left()) / 2.0, MOUTH_DEPTH)


## Pops each part of a count-up into the next of the spots above the ball, one after another,
## then shows their total once they're all in. A single part just floats up and fades.
func _draw_tally(tally: Dictionary) -> void:
	var parts: Array = tally.parts
	var all_in_at := POP_STEP * parts.size()
	if parts.size() == 1 or tally.seconds >= all_in_at:
		var t: float = maxf(0.0, tally.seconds - all_in_at) / EFFECT_SECONDS if parts.size() > 1 else tally.seconds / EFFECT_SECONDS
		var total: int = parts.reduce(func(sum, part): return sum + part, 0)
		Doodle.text(overlay, "+%d" % total, tally.spot - Vector2(0, POP_RISE + 50 * t), 34 if parts.size() == 1 else 46,
				Color(Doodle.RED_PEN, 1.0 - t))
		return
	var shown := mini(parts.size(), int(tally.seconds / POP_STEP) + 1)
	for i in range(maxi(0, shown - POP_SPOTS), shown):
		var spot: Vector2 = tally.spot - Vector2(0, POP_RISE + POP_GAP * (i % POP_SPOTS))
		Doodle.text(overlay, "+%d" % parts[i], spot, 34, Doodle.RED_PEN)


## A point along the paper's curved path: 0 is your hand, 1 is where it ends.
func _flight_point(t: float) -> Vector2:
	return THROW_SPOT.lerp(flight.bend_point, t).lerp(flight.bend_point.lerp(flight.end, t), t)


func _draw_overlay() -> void:
	if not flight.is_empty():
		var t: float = flight.seconds / FLIGHT_SECONDS
		for i in 12:
			overlay.draw_circle(_flight_point(t * i / 12.0), 2.0, Doodle.PENCIL)  # Pencil dots behind the paper.
		overlay.draw_set_transform_matrix(Juice.flight_pose(_flight_point(t), t, flight.special, flight.aim.x))
		_draw_paper(overlay, Vector2.ZERO, flight.number, flight.special, lerpf(IN_HAND_SCALE, 1.0, t), 99)
		overlay.draw_set_transform(Vector2.ZERO)

	for effect in effects:
		var t: float = effect.seconds / EFFECT_SECONDS
		Doodle.text(overlay, effect.words, effect.spot - Vector2(0, 50 * t), 34, Color(effect.color, 1.0 - t))
	for tally in tallies:
		_draw_tally(tally)
	if chain >= 2 and not day_over:
		_draw_chain()

	var shown := pinned if pinned else item_at(pointer)
	if shown and not swiping and offers.is_empty():
		_draw_description(shown)

	if leaving:
		_draw_leave_note()
	if picking_title:
		_draw_title_picker()
	elif boss_memo:
		_draw_boss_memo()
	elif not offers.is_empty():
		_draw_drawer()


## The CHAIN banner, which grows more excited as the chain climbs (see ChainBanner).
func _draw_chain() -> void:
	ChainBanner.draw(overlay, chain_times(), chain_left / chain_seconds())


## The index card saying what an item does. An open memo's card has room for its Use button.
func _description_rect(item: Item) -> Rect2:
	var about_height := Doodle.font().get_multiline_string_size(item.about, HORIZONTAL_ALIGNMENT_CENTER, 380, 20).y
	return Rect2(Vector2(150, 330), Vector2(420, 100 + about_height + (USE_BUTTON.y + 20 if item.kind == "Memo" else 0)))


func _use_rect(item: Item) -> Rect2:
	var card := _description_rect(item)
	return Rect2(Vector2(card.get_center().x - USE_BUTTON.x / 2, card.end.y - USE_BUTTON.y - 14), USE_BUTTON)


## A small index card under the sticky notes saying what an item does.
func _draw_description(item: Item) -> void:
	var font := Doodle.font()
	var kind := item.kind
	match item.kind:
		"Training": kind = "Training  lv %d" % item.level
		"Memo": kind = "Memo"
	var card := _description_rect(item)
	overlay.draw_rect(Rect2(card.position + Vector2(4, 5), card.size), Doodle.SHADOW)
	overlay.draw_rect(card, Color.WHITE)
	overlay.draw_rect(card, Doodle.INK, false, 2.0)
	overlay.draw_line(card.position + Vector2(0, 70), card.position + Vector2(card.size.x, 70), Doodle.MARGIN_LINE, 2.0)
	Doodle.text(overlay, item.title, card.position + Vector2(card.size.x / 2, 22),
			Doodle.fitting_size(item.title, 26, card.size.x - 20), Doodle.INK)
	Doodle.text(overlay, kind, card.position + Vector2(card.size.x / 2, 54), 16, Doodle.PENCIL)
	overlay.draw_multiline_string(font, card.position + Vector2(20, 98), item.about, HORIZONTAL_ALIGNMENT_CENTER,
			380, 20, -1, Doodle.INK)
	if item.kind == "Memo":
		if item == pinned:
			overlay.draw_rect(_use_rect(item), Doodle.HIGHLIGHTERS[1])
			overlay.draw_rect(_use_rect(item), Doodle.INK, false, 2.0)
			Doodle.text(overlay, "Use", _use_rect(item).get_center(), 26, Doodle.INK)
		else:
			Doodle.text(overlay, "tap to open", _use_rect(item).get_center(), 20, Doodle.PENCIL)


## The clipboard of job titles: CEO at the top, Intern at the bottom. Beaten titles are checked,
## locked ones have a padlock, and any unlocked one can be picked, so you can always play an easier one.
func _draw_title_picker() -> void:
	overlay.draw_rect(Rect2(0, 0, 720, 1280), Doodle.PAPER)
	for y in range(80, 1280, 40):
		overlay.draw_line(Vector2(0, y), Vector2(720, y), Doodle.RULED_LINE, 2.0)
	overlay.draw_line(Vector2(56, 0), Vector2(56, 1280), Doodle.MARGIN_LINE, 3.0)
	overlay.draw_rect(Rect2(CLIPBOARD.position + Vector2(6, 8), CLIPBOARD.size), Doodle.SHADOW)
	overlay.draw_rect(CLIPBOARD, Color("d9b98c"))
	overlay.draw_rect(CLIPBOARD.grow(-20), Color.WHITE)
	var clip := Rect2(CLIPBOARD.get_center().x - 80, CLIPBOARD.position.y - 18, 160, 50)
	overlay.draw_rect(clip, Color("9aa0a8"))
	overlay.draw_rect(clip, Doodle.INK, false, 2.5)
	Doodle.text(overlay, "Job postings", Vector2(CLIPBOARD.get_center().x, CLIPBOARD.position.y + 70), 34, Doodle.INK)
	for i in Career.TITLES.size():
		var row := _title_row(i)
		var locked := i > highest_title
		if i == picked_title:
			overlay.draw_rect(row.grow_individual(0, -6, 0, -6), Doodle.HIGHLIGHTERS[1])
		Doodle.line(overlay, Vector2(row.position.x, row.end.y), row.end, Doodle.RULED_LINE, 1.5, i)
		Doodle.text(overlay, Career.TITLES[i], row.get_center(), 28, Doodle.PENCIL if locked else Doodle.INK)
		var mark := Vector2(row.position.x + 36, row.get_center().y)
		if locked:
			Doodle.padlock(overlay, mark)
		elif i < highest_title:
			Doodle.check_mark(overlay, mark)
	var below := CLIPBOARD.end.y + 50
	Doodle.text(overlay, "%s adds:" % Career.TITLES[picked_title], Vector2(360, below), 26, Doodle.INK)
	Doodle.text(overlay, Career.RULES[picked_title], Vector2(360, below + 36), 24, Doodle.RED_PEN)
	if picked_title > 0:
		Doodle.text(overlay, "plus every rule below it", Vector2(360, below + 70), 19, Doodle.PENCIL)
	overlay.draw_rect(CLOCK_IN, Doodle.HIGHLIGHTERS[1])
	overlay.draw_rect(CLOCK_IN, Doodle.INK, false, 2.5)
	Doodle.text(overlay, "Clock in", CLOCK_IN.get_center(), 32, Doodle.INK)
	overlay.draw_rect(DAILY_BUTTON, Color.WHITE)
	overlay.draw_rect(DAILY_BUTTON, Doodle.INK, false, 2.0)
	Doodle.text(overlay, "Daily assignment", DAILY_BUTTON.get_center() - Vector2(0, 16), 28, Doodle.INK)
	var record := Daily.summary()
	Doodle.text(overlay, record, DAILY_BUTTON.get_center() + Vector2(0, 20), Doodle.fitting_size(record, 19, 480), Doodle.PENCIL.darkened(0.3))


## The red pen memo that opens a boss day: the manager's face, their name, and today's rule.
func _draw_boss_memo() -> void:
	overlay.draw_rect(Rect2(0, 0, 720, 1280), Color(Doodle.PAPER, 0.6))
	var slide := (1.0 - ease(minf(drawer_seconds / DRAWER_SECONDS, 1.0), 0.4)) * -900.0  # Drops in from the top.
	overlay.draw_set_transform(Vector2(360, 600 + slide), -0.04)
	var sheet := Rect2(-230, -260, 460, 520)
	overlay.draw_rect(Rect2(sheet.position + Vector2(6, 8), sheet.size), Doodle.SHADOW)
	overlay.draw_rect(sheet, Color.WHITE)
	overlay.draw_rect(sheet.grow(-12), Doodle.RED_PEN, false, 3.0)
	Doodle.text(overlay, "MEMO", Vector2(0, -210), 40, Doodle.RED_PEN)
	if boss is DoubleBoss:
		for i in 2:
			BossDoodles.face(overlay, boss.bosses[i].title, Vector2(-95 + 190 * i, -100), 52)
		Doodle.text(overlay, "From: " + boss.bosses[0].title, Vector2(0, 6), 30, Doodle.INK)
		Doodle.text(overlay, "and " + boss.bosses[1].title, Vector2(0, 42), 30, Doodle.INK)
	else:
		BossDoodles.face(overlay, boss.title, Vector2(0, -96), 62)
		Doodle.text(overlay, "From: " + boss.title, Vector2(0, 30), 36, Doodle.INK)
	var words_size := 20 if boss is DoubleBoss else 28
	overlay.draw_multiline_string(Doodle.font(), Vector2(-190, 90), boss.about, HORIZONTAL_ALIGNMENT_CENTER, 380, words_size,
			-1, Doodle.INK)
	Doodle.text(overlay, "Tap to start", Vector2(0, 215), 24, Doodle.PENCIL)
	overlay.draw_set_transform(Vector2.ZERO)
	var pressed := clampf((drawer_seconds - DRAWER_SECONDS - 0.1) / 0.12, 0.0, 1.0)  # Stamped once it's landed.
	if pressed > 0.0:
		Juice.stamp(overlay, "URGENT", Vector2(505, 380), 0.2, lerpf(1.7, 1.0, pressed), pressed)


## The desk drawer that slides up after a good day, holding three offers on sticky notes.
func _draw_drawer() -> void:
	var opened := ease(minf(drawer_seconds / DRAWER_SECONDS, 1.0), 0.4)  # Fast at first, then settles.
	var slide := Vector2(0, (1.0 - opened) * 420)
	overlay.draw_set_transform(slide)

	var box := Rect2(Vector2(14, DRAWER_TOP), Vector2(692, 420))
	overlay.draw_rect(box, Color("efe6d2"))
	overlay.draw_rect(Rect2(box.position + Vector2(14, 14), box.size - Vector2(28, 0)), Color("f8f2e4"))
	Doodle.line(overlay, box.position, box.position + Vector2(box.size.x, 0), Doodle.INK, 3.0, 31)
	Doodle.line(overlay, box.position, box.position + Vector2(0, box.size.y), Doodle.INK, 3.0, 32)
	Doodle.line(overlay, box.end - Vector2(0, box.size.y), box.end, Doodle.INK, 3.0, 33)
	var heading := "Quota met!  Take one for %s" % DAYS[(day + 1) % DAYS.size()]
	if final_score() < day_quota():
		heading = "Golden Parachute!  Take one for %s" % DAYS[(day + 1) % DAYS.size()]
	if is_friday_boss():
		heading = "%s beaten!  Take an office upgrade" % ("Both bosses" if boss is DoubleBoss else boss.title)
	elif boss:
		heading = "%s beaten!  Take one for %s" % [boss.title, DAYS[(day + 1) % DAYS.size()]]
	heading = office.drawer_heading(heading)
	Doodle.text(overlay, heading, Vector2(360, DRAWER_TOP + 30), Doodle.fitting_size(heading, 30, 660), Doodle.INK)
	if clocked_out > 0:
		Doodle.text(overlay, "Clocked out early: %d paper%s saved for tomorrow" % [clocked_out, "" if clocked_out == 1 else "s"],
				Vector2(360, DRAWER_TOP + 56), 17, Doodle.PENCIL)

	for i in offers.size():
		var item := offers[i]
		var kind := item.kind
		if item.kind == "Training":
			kind = "Training lv %d" % (item.level + 1 if item in courses else 1)
		DrawerCards.draw(overlay, _offer_rect(i), item, kind, item.goes_with(owned_items()), slide, 40 + i)

	Doodle.text(overlay, "skip", _skip_rect().get_center(), 26, Doodle.PENCIL)
	if _can_reroll():
		Doodle.text(overlay, "re-roll", _reroll_rect().get_center(), 26, Doodle.PENCIL)
	closet.draw_drawer_note(overlay, Vector2(462, _skip_rect().get_center().y))
	overlay.draw_set_transform(Vector2.ZERO)
