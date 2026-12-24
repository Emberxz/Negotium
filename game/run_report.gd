class_name RunReport
extends Node2D
## The sheet at the end of a run: how it ended, a graph of every day against its quota, the run's best
## moments, and the desk you built. Draws over everything while Game.message is up.

const SHEET := Rect2(46, 60, 628, 1160)
const AGAIN := Rect2(220, 1050, 280, 76)
const OVERTIME := Rect2(178, 1050, 214, 76)  # Beside a narrower "New run" after a won month, clear of the dancers.
const AGAIN_BESIDE := Rect2(406, 1050, 136, 76)
const GRAPH := Rect2(110, 262, 508, 182)
const GRAPH_TOP := 3.0  # A day that scored this many times its quota fills the graph.
const GROW_SECONDS := 0.9  # The bars take this long to be drawn in.
const FACTS_TOP := 510.0
const FACT_STEP := 64.0
const FACT_WIDTH := 280.0
const DESK_TOP := 722.0
const AWARDS_TOP := 886.0
const IGNORE_TAPS := 0.6  # So a throw's last tap doesn't close the report before you've seen it.

var game: Game
var seconds := 0.0  # Since the report opened.
var party := ReportParty.new()  # Certificate, confetti and dancers for a win, a packed box for a loss.


func _ready() -> void:
	game = get_parent()
	add_child(party)
	z_index = 1
	visible = false
	game.happened.connect(func(what, _info): if what == "run_over": _open())


func _open() -> void:
	seconds = 0.0
	visible = true
	party.start(not game.message_lost)
	queue_redraw()


func _process(delta: float) -> void:
	if not visible:
		return
	if game.message == "" or game.picking_title:
		visible = false
		return
	seconds += delta
	if seconds < GROW_SECONDS + 0.2:
		queue_redraw()  # Only while the bars grow. After that nothing on the sheet moves.


## A won month can carry on. A daily assignment is one month only.
func offers_overtime() -> bool:
	return game.run_over and not game.message_lost and game.day == Game.WEEKS * Game.DAYS.size() - 1 and not Daily.on()


func again_rect() -> Rect2:
	return AGAIN_BESIDE if offers_overtime() else AGAIN


## Whether the report has been up long enough to take taps.
func ready_for_taps() -> bool:
	return seconds >= IGNORE_TAPS


func _draw() -> void:
	var stats := game.stats
	var won: bool = not game.message_lost
	draw_rect(Page.BEYOND, Color(Doodle.PAPER, 0.75))
	Ink.sheet(self, SHEET, Color.WHITE, 14, Ink.DARK, 4.0, 14.0)

	var size := Doodle.fitting_size(game.message, 50, SHEET.size.x - 80)
	if won:
		var half := Ink.width(game.message, size) / 2.0 + 14
		Ink.swipe(self, Vector2(360 - half, 126), Vector2(360 + half, 124), Ink.YELLOW, 46.0, 1)
	Ink.words(self, game.message, Vector2(360, 124), size, Ink.DARK if won else Ink.RED, 6)
	if not won:  # A win has your nameplate there instead.
		Ink.words(self, "%s%s, %s" % ["" if game.on_contract("Full Time") else game.contract.title + " ", Career.TITLES[game.title], game.day_name(game.day)], Vector2(360, 186), 32, Ink.DARK, 1)

	var heading := "Score against quota, day by day"
	if game.day >= Game.WEEKS * Game.DAYS.size():
		var lasted := game.overtime_weeks()
		heading = "You lasted %d week%s of Overtime (best %d)" % [lasted, "" if lasted == 1 else "s", Career.best_overtime()]
	Ink.words(self, heading, Vector2(360, 238), 26, Ink.RED if game.day >= Game.WEEKS * Game.DAYS.size() else Ink.BLUE, 1)
	_draw_graph(stats.days)
	_draw_facts(stats)
	_draw_desk()
	_draw_awards()
	if offers_overtime():
		Ink.button(self, OVERTIME, "Work overtime", 34, Ink.YELLOW, 4)
		Ink.button(self, again_rect(), "New run", 34, Color.WHITE, 9)
	else:
		Ink.button(self, again_rect(), "New run", 42, Ink.GREEN, 4)
	Doodle.back_link(self, Game.HALLWAY_LINK, "or go to the hallway")


## One bar for each day, as tall as its score against that day's quota. The red line is the quota.
func _draw_graph(days: Array) -> void:
	var slots := maxi(days.size(), Game.WEEKS * Game.DAYS.size())
	var step := GRAPH.size.x / slots
	var floor_y := GRAPH.end.y
	for i in days.size():
		var ratio: float = minf(float(days[i].score) / maxi(days[i].quota, 1), GRAPH_TOP)
		var grown := clampf(seconds / GROW_SECONDS * (days.size() + 4.0) - i, 0.0, 4.0) / 4.0  # Left to right.
		var tall := maxf(GRAPH.size.y * ratio / GRAPH_TOP * ease(grown, 0.4), 2.0)
		var bar := Rect2(GRAPH.position.x + i * step + 2, floor_y - tall, step - 4, tall)
		var missed := ratio < 1.0
		var color: Color = Ink.RED if missed else Doodle.HIGHLIGHTERS[1 + (i / Game.DAYS.size()) % 5]
		draw_rect(bar, Color(color.lightened(0.35), 0.8))
		Ink.hatch(self, bar, Color(Ink.RED if missed else Ink.BLUE, 0.6), "cross" if missed else "hatch")
		if step > 9.0:  # A long Overtime's bars are too thin for an outline.
			Ink.box(self, bar, Ink.RED if missed else Ink.DARK, 2.4, i)
	Ink.line(self, GRAPH.position - Vector2(8, 0), Vector2(GRAPH.position.x - 8, floor_y), Ink.DARK, 4.0, 1)
	Ink.line(self, Vector2(GRAPH.position.x - 10, floor_y), GRAPH.end + Vector2(8, 0), Ink.DARK, 4.0, 2)
	var quota_y := floor_y - GRAPH.size.y / GRAPH_TOP
	for x in range(int(GRAPH.position.x) - 6, int(GRAPH.end.x), 20):
		Ink.line(self, Vector2(x, quota_y), Vector2(x + 13, quota_y), Ink.RED, 3.4, x)
	var every := ceili(slots / 30.0)  # A long Overtime only labels some weeks.
	for week in range(0, ceili(slots / 5.0), every):
		Ink.words(self, "week %d" % (week + 1) if slots <= 25 else str(week + 1), Vector2(GRAPH.position.x + step * 5 * (week + 0.5), floor_y + 20),
				24, Ink.BLUE)


## The run's best moments, two to a row: the biggest ball drawn as itself, the rest as words.
func _draw_facts(stats: RunStats) -> void:
	var ball := Vector2(130, FACTS_TOP + 16)
	Doodle.paper_ball(self, ball, 33, stats.biggest, 11)
	Ink.write(self, "biggest ball", ball + Vector2(46, 9), 28, Ink.DARK, 1)
	_draw_fact(1, "x%d" % stats.longest_chain, "longest chain")
	var best := stats.best_day.split(" ")  # "Week 4 Friday" is too long to read here, so it's "best, wk 4 Fri".
	_draw_fact(2, commas(stats.best_score) if stats.best_score < 1000000 else short(stats.best_score),
			"best, wk %s %s" % [best[1], best[2].left(3)] if best.size() == 3 else "best day")
	_draw_fact(3, commas(stats.merges), "merges")
	_draw_fact(4, commas(stats.papers), "papers thrown")
	_draw_fact(5, commas(stats.misses), "missed the bin")


func _draw_fact(index: int, number: String, words: String) -> void:
	var spot := Vector2(94 + (index % 2) * (FACT_WIDTH + 12), FACTS_TOP + 30 + index / 2 * FACT_STEP)
	var wide := Ink.write(self, number, spot, 38, Ink.RED, 4) + 10
	Ink.write(self, words, spot + Vector2(wide, 0), Doodle.fitting_size(words, 27, FACT_WIDTH - 4 - wide), Ink.DARK, 1)


## The desk items you ended the run with, standing on their shelf.
func _draw_desk() -> void:
	Ink.words(self, "Your desk" if game.desk_items else "Your desk was empty", Vector2(360, DESK_TOP), 28, Ink.BLUE, 1)
	var count := game.desk_items.size()
	var step := minf(100.0, 500.0 / maxi(count, 1))
	Ink.picture(self, "shelf", Vector2(100, DESK_TOP + 94), 1.0, 0.0, Color.WHITE, Vector2(520.0 / 460.0, 0.8))
	for i in count:
		var center := Vector2(360 + (i - (count - 1) / 2.0) * step, DESK_TOP + 62)
		DeskDoodles.desk_item(self, game.desk_items[i].title, center, minf(84.0, step - 8), i)


## Awards earned this run, up to 3 by name.
func _draw_awards() -> void:
	var names := game.awards.earned_this_run
	if names.is_empty():
		_draw_next_goal()
		return
	var shown := names.slice(-3)  # The latest ones, which are usually the hardest.
	var more := names.size() - shown.size()
	Ink.words(self, "New awards" + (", and %d more" % more if more > 0 else ""), Vector2(360, AWARDS_TOP), 28, Ink.BLUE, 1)
	for i in shown.size():
		var center := Vector2(360 + (i - (shown.size() - 1) / 2.0) * 190, AWARDS_TOP + 58)
		Awards.ribbon(self, center, 31)
		Ink.words(self, shown[i], center + Vector2(0, 62), Doodle.fitting_size(shown[i], 26, 182), Ink.DARK, 2)


## Something to aim for next time: the first award still to earn that has an item behind it.
func _draw_next_goal() -> void:
	var goal := next_goal()
	if goal.is_empty():
		return
	Ink.words(self, "Next up", Vector2(360, AWARDS_TOP), 28, Ink.BLUE, 1)
	var half := minf(Ink.width(goal.about, 32), 520.0) / 2.0 + 12
	Ink.swipe(self, Vector2(360 - half, AWARDS_TOP + 44), Vector2(360 + half, AWARDS_TOP + 42), Ink.YELLOW, 40.0, 2)
	Ink.words(self, goal.about, Vector2(360, AWARDS_TOP + 42), Doodle.fitting_size(goal.about, 32, 520), Ink.DARK, 2)
	var so_far := Awards.progress(goal.id)
	if so_far.y > 0:
		Home.draw_progress(self, Rect2(230, AWARDS_TOP + 74, 260, 30), so_far)
	else:
		Ink.words(self, "to unlock something new", Vector2(360, AWARDS_TOP + 86), 26, Ink.BLUE)


static func next_goal() -> Dictionary:
	var have := Collection.unlocked()
	for award in Awards.LIST:
		if not award.secret and Awards.PREFIX + award.id not in have and Collection.prize_of(award.id) != "":
			return award
	return {}


## 999999 stays as it is, and 1250000 is "1.25M", so a long Overtime's scores still fit.
static func short(number: int) -> String:
	if number < 1000000:
		return str(number)
	var units := ["M", "B", "T", "Q"]
	var value := number / 1000000.0
	var unit := 0
	while value >= 1000.0 and unit < units.size() - 1:
		value /= 1000.0
		unit += 1
	return String.num(value, 2) + units[unit]


## 12345 as "12,345".
static func commas(number: int) -> String:
	var digits := str(number)
	for at in range(digits.length() - 3, 0, -3):
		digits = digits.insert(at, ",")
	return digits
