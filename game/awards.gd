class_name Awards
extends Node
## Employee awards: small goals you can earn once, kept in the Hall of fame. Listens to Game.happened, saves
## each award through Collection, and slides a slip in from the left when you earn one.
## To add one, list it in LIST and call _earn with its id where it happens.

# Secret ones stay covered in the Hall of fame until you earn them.
const LIST := [
	{id = "first_day", name = "First day", about = "Meet a quota", secret = false},
	{id = "first_week", name = "Made it to Monday", about = "Beat a Friday boss", secret = false},
	{id = "first_month", name = "Still employed", about = "Survive the whole month", secret = false},
	{id = "ball_64", name = "Big paper", about = "Make a 64", secret = false},
	{id = "ball_256", name = "Bigger paper", about = "Make a 256", secret = false},
	{id = "ball_1024", name = "Paper planet", about = "Make a 1024", secret = false},
	{id = "chain_5", name = "On a roll", about = "Reach a chain of 5", secret = false},
	{id = "chain_10", name = "Unstoppable", about = "Reach a chain of 10", secret = false},
	{id = "five_times", name = "Overachiever", about = "Score 5 times a day's quota", secret = false},
	{id = "early", name = "Out by lunch", about = "Clock out with 6 or more papers left", secret = false},
	{id = "clean", name = "Spotless", about = "Finish a day with 1 ball in the bin", secret = false},
	{id = "full_desk", name = "No room for lunch", about = "Fill every slot on your desk", secret = false},
	{id = "no_miss", name = "Sharp shooter", about = "Go a whole week without missing the bin", secret = false},
	{id = "bare_desk", name = "Bare minimum", about = "Beat a boss with nothing on your desk", secret = false},
	{id = "all_bosses", name = "Met the managers", about = "Beat every boss at least once", secret = false},
	{id = "papers_1000", name = "Career in paper", about = "Throw 1,000 papers in all", secret = false},
	{id = "big_dot", name = "Connect the dots", about = "Grow a tiny dot into an 8", secret = true},
	{id = "last_paper", name = "Cutting it close", about = "Meet the quota with your last paper", secret = true},
	{id = "exact", name = "To the letter", about = "Finish a day exactly on its quota", secret = true},
	{id = "butterfingers", name = "Butterfingers", about = "Miss the bin 3 times in a day", secret = true},
]
const PREFIX := "award:"  # Before an award's id in the save's list of finds.
const BEATEN := "beaten:"  # Before a boss's title, once you've beaten it. Not shown, only counted.
const OVERACHIEVER := 5.0
const SECTION := "lifetime"  # Counts kept across runs, in the same save file.
const PAPERS_GOAL := 1000

# The slip that slides in, in the empty strip between the bin and your hand.
const SLIP := Rect2(0, 952, 372, 66)
const ABOVE_DRAWER := -160.0  # The slip moves up this far while the drawer is open, so it doesn't cover the offers.
const SLIP_SECONDS := 2.8
const SLIDE_SECONDS := 0.25

var game: Game
var earned_this_run: Array[String] = []  # Award names, for the report.
var waiting: Array[Dictionary] = []  # Earned awards whose slip hasn't been shown yet. The first one is showing.
var slip_seconds := 0.0
var slip := Node2D.new()
var misses_today := 0
var misses_this_week := 0
var lifetime_papers := 0


func _ready() -> void:
	game = get_parent()
	slip.z_index = 1
	slip.draw.connect(_draw_slip)
	add_child(slip)
	var save := ConfigFile.new()
	save.load(Career.save_path)
	lifetime_papers = int(save.get_value(SECTION, "papers", 0))
	game.happened.connect(_on_happened)


func _on_happened(what: String, info: Dictionary) -> void:
	match what:
		"day_start":
			misses_today = 0
			if info.day == 0:
				earned_this_run.clear()
			if info.day % Game.DAYS.size() == 0:
				misses_this_week = 0
		"throw":
			lifetime_papers += 1
			if lifetime_papers == PAPERS_GOAL:
				_earn("papers_1000")
		"miss":
			misses_today += 1
			misses_this_week += 1
			if misses_today == 3:
				_earn("butterfingers")
		"merge":
			_check_merge(info.ball, info.chain)
		"clock_out":
			if info.saved >= Game.MOST_CARRIED:
				_earn("early")
		"take":
			if game.desk_items.size() >= game.desk_slots():
				_earn("full_desk")
		"quota_reached":
			if game.papers_left == 0:
				_earn("last_paper")
		"day_over":
			_check_day(info.score, info.quota)
			_save_papers()
		"run_over":
			_save_papers()
			if info.won:
				_earn("first_month")


func _check_merge(ball: Ball, chain: int) -> void:
	if ball.dot:
		if ball.number >= 8:
			_earn("big_dot")
	else:
		for number in [64, 256, 1024]:
			if ball.number >= number:
				_earn("ball_%d" % number)
	for length in [5, 10]:
		if chain >= length:
			_earn("chain_%d" % length)


func _check_day(score: int, quota: int) -> void:
	if score < quota:
		return  # A Golden Parachute saved the day, but the quota wasn't met.
	_earn("first_day")
	if score >= quota * OVERACHIEVER:
		_earn("five_times")
	if score == quota:
		_earn("exact")
	if game.get_balls().size() == 1:
		_earn("clean")
	if game.boss:
		for each in (game.boss.bosses if game.boss is DoubleBoss else [game.boss]):
			Collection.unlock(BEATEN + each.title)
		if game.desk_items.is_empty():
			_earn("bare_desk")
		var beaten := Collection.unlocked()
		if Catalog.new_items(Catalog.BOSSES).all(func(boss): return BEATEN + boss.title in beaten):
			_earn("all_bosses")
	if game.is_friday_boss():
		_earn("first_week")
		if misses_this_week == 0:
			_earn("no_miss")


## Saves this award and shows its slip, unless you already have it.
func _earn(id: String) -> void:
	if PREFIX + id in Collection.unlocked():
		return
	Collection.unlock(PREFIX + id)
	var bin := Bins.unlocked_at(Bins.earned())
	for award in LIST:
		if award.id == id:
			earned_this_run.append(award.name)
			show_slip("New bin in the hallway!" if bin != "" else "Award earned", award.name)


## Slides in a slip with these words, after any that are already waiting.
func show_slip(heading: String, name: String) -> void:
	waiting.append({heading = heading, name = name})


func _save_papers() -> void:
	var save := ConfigFile.new()
	save.load(Career.save_path)
	save.set_value(SECTION, "papers", lifetime_papers)
	save.save(Career.save_path)


func _process(delta: float) -> void:
	if waiting.is_empty():
		return
	if game.report.visible:
		waiting.clear()  # The report lists them, so the slips would only cover it.
	slip_seconds += delta
	if slip_seconds > SLIP_SECONDS:
		slip_seconds = 0.0
		waiting.pop_front()
	slip.queue_redraw()


## A gold-edged slip with a ribbon: "Award!" and the award's name.
func _draw_slip() -> void:
	if waiting.is_empty():
		return
	var shown := minf(slip_seconds, SLIP_SECONDS - slip_seconds) / SLIDE_SECONDS  # In at the start, out at the end.
	var out := ease(clampf(shown, 0.0, 1.0), 0.4)
	slip.draw_set_transform(Vector2((out - 1.0) * (SLIP.size.x + 10), ABOVE_DRAWER if game.day_over else 0.0))
	slip.draw_rect(Rect2(SLIP.position + Vector2(3, 5), SLIP.size), Doodle.SHADOW)
	slip.draw_rect(SLIP, Color("fffdf5"))
	slip.draw_rect(SLIP, Doodle.GOLD_EDGE, false, 2.5)
	ribbon(slip, SLIP.position + Vector2(38, 28), 17)
	var heading: String = waiting[0].heading
	slip.draw_string(Doodle.font(), SLIP.position + Vector2(72, 25), heading, HORIZONTAL_ALIGNMENT_LEFT, -1, 17,
			Doodle.PENCIL if heading == "Award earned" else Doodle.RED_PEN)
	var name: String = waiting[0].name
	slip.draw_string(Doodle.font(), SLIP.position + Vector2(72, 53), name, HORIZONTAL_ALIGNMENT_LEFT, -1,
			Doodle.fitting_size(name, 27, SLIP.size.x - 84), Doodle.INK)
	slip.draw_set_transform(Vector2.ZERO)


## A gold rosette with two red tails, for an award.
static func ribbon(canvas: CanvasItem, center: Vector2, size: float) -> void:
	for side in [-1.0, 1.0]:
		var tail := PackedVector2Array([Vector2(side * 0.1, 0.6), Vector2(side * 0.8, 0.5), Vector2(side * 0.95, 1.7),
				Vector2(side * 0.55, 1.4), Vector2(side * 0.2, 1.75)])
		for i in tail.size():
			tail[i] = center + tail[i] * size
		canvas.draw_colored_polygon(tail, Doodle.RED_PEN)
	var edge := PackedVector2Array()
	for i in 24:  # A frilly edge.
		edge.append(center + Vector2.from_angle(TAU * i / 24.0) * size * (1.0 if i % 2 else 0.86))
	canvas.draw_colored_polygon(edge, Doodle.GOLD)
	edge.append(edge[0])
	canvas.draw_polyline(edge, Doodle.GOLD_EDGE, 2.0, true)
	canvas.draw_circle(center, size * 0.58, Doodle.GOLD_SHINE)
	canvas.draw_arc(center, size * 0.58, 0, TAU, 20, Doodle.GOLD_EDGE, 1.5, true)
