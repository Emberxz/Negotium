class_name RunReport
extends Node2D
## The sheet at the end of a run: how it ended, a graph of every day against its quota, the run's best
## moments, and the desk you built. Draws over everything while Game.message is up.

const SHEET := Rect2(70, 70, 580, 1140)
const AGAIN := Rect2(210, 1058, 300, 66)
const GRAPH := Rect2(120, 270, 480, 170)
const GRAPH_TOP := 3.0  # A day that scored this many times its quota fills the graph.
const GROW_SECONDS := 0.9  # The bars take this long to be drawn in.
const FACTS_TOP := 510.0
const FACT_STEP := 62.0
const DESK_TOP := 790.0
const AWARDS_TOP := 895.0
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


## Whether the report has been up long enough to take taps.
func ready_for_taps() -> bool:
	return seconds >= IGNORE_TAPS


func _draw() -> void:
	var stats := game.stats
	var won: bool = not game.message_lost
	draw_rect(Rect2(0, 0, 720, 1280), Color(Doodle.PAPER, 0.75))
	draw_rect(Rect2(SHEET.position + Vector2(7, 9), SHEET.size), Doodle.SHADOW)
	draw_rect(SHEET, Color.WHITE)
	draw_rect(SHEET, Doodle.INK, false, 2.5)
	draw_line(SHEET.position + Vector2(0, 160), Vector2(SHEET.end.x, SHEET.position.y + 160), Doodle.MARGIN_LINE, 2.0)
	var clip := Rect2(360 - 70, SHEET.position.y - 20, 140, 44)
	draw_rect(clip, Color("9aa0a8"))
	draw_rect(clip, Doodle.INK, false, 2.5)

	var size := Doodle.fitting_size(game.message, 46, SHEET.size.x - 60)
	if won:
		var width := Doodle.font().get_string_size(game.message, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		draw_line(Vector2(350 - width / 2, 150), Vector2(370 + width / 2, 150), Color(Doodle.HIGHLIGHTERS[1], 0.9), 34.0)
	Doodle.text(self, game.message, Vector2(360, 145), size, Doodle.INK if won else Doodle.RED_PEN)
	if not won:  # A win has your nameplate there instead.
		Doodle.text(self, "%s, %s" % [Career.TITLES[game.title], game.day_name(game.day)], Vector2(360, 195), 24, Doodle.PENCIL)

	_draw_graph(stats.days)
	_draw_facts(stats)
	_draw_desk()
	_draw_awards()
	draw_rect(Rect2(AGAIN.position + Vector2(3, 5), AGAIN.size), Doodle.SHADOW)
	draw_rect(AGAIN, Doodle.HIGHLIGHTERS[1])
	draw_rect(AGAIN, Doodle.INK, false, 2.5)
	Doodle.text(self, "New run", AGAIN.get_center(), 32, Doodle.INK)
	Doodle.back_link(self, Game.HALLWAY_LINK, "or go to the hallway")


## One bar for each day, as tall as its score against that day's quota. The red line is the quota.
func _draw_graph(days: Array) -> void:
	Doodle.text(self, "Score against quota, day by day", Vector2(360, 252), 18, Doodle.PENCIL)
	var slots := maxi(days.size(), Game.WEEKS * Game.DAYS.size())
	var step := GRAPH.size.x / slots
	var floor_y := GRAPH.end.y
	for i in days.size():
		var ratio: float = minf(float(days[i].score) / maxi(days[i].quota, 1), GRAPH_TOP)
		var grown := clampf(seconds / GROW_SECONDS * (days.size() + 4.0) - i, 0.0, 4.0) / 4.0  # Left to right.
		var tall := maxf(GRAPH.size.y * ratio / GRAPH_TOP * ease(grown, 0.4), 2.0)
		var bar := Rect2(GRAPH.position.x + i * step + 2, floor_y - tall, step - 4, tall)
		var missed := ratio < 1.0
		draw_rect(bar, Color(Doodle.RED_PEN, 0.5) if missed else Doodle.HIGHLIGHTERS[1 + (i / Game.DAYS.size()) % 5])
		draw_rect(bar, Doodle.RED_PEN if missed else Doodle.INK, false, 1.5)
	Doodle.line(self, GRAPH.position + Vector2(-8, -4), Vector2(GRAPH.position.x - 8, floor_y), Doodle.INK, 2.5, 1)
	Doodle.line(self, Vector2(GRAPH.position.x - 8, floor_y), GRAPH.end + Vector2(8, 0), Doodle.INK, 2.5, 2)
	var quota_y := floor_y - GRAPH.size.y / GRAPH_TOP
	draw_dashed_line(Vector2(GRAPH.position.x - 8, quota_y), Vector2(GRAPH.end.x + 8, quota_y), Doodle.RED_PEN, 2.0, 8.0)
	for week in ceili(slots / 5.0):
		Doodle.text(self, "wk %d" % (week + 1), Vector2(GRAPH.position.x + step * 5 * (week + 0.5), floor_y + 18), 16, Doodle.PENCIL)


## The run's best moments, two to a row: the biggest ball drawn as itself, the rest as words.
func _draw_facts(stats: RunStats) -> void:
	var ball := Vector2(150, FACTS_TOP + 22)
	Doodle.paper_ball(self, ball, 29, stats.biggest, 11)
	draw_string(Doodle.font(), ball + Vector2(48, 9), "biggest ball", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Doodle.INK)
	_draw_fact(1, "x%d" % stats.longest_chain, "longest chain")
	var best := stats.best_day.split(" ")  # "Week 4 Friday" is too long to read here, so it's "best, wk 4 Fri".
	_draw_fact(2, commas(stats.best_score), "best, wk %s %s" % [best[1], best[2].left(3)] if best.size() == 3 else "best day")
	_draw_fact(3, commas(stats.merges), "merges")
	_draw_fact(4, commas(stats.papers), "papers thrown")
	_draw_fact(5, commas(stats.misses), "missed the bin")


func _draw_fact(index: int, number: String, words: String) -> void:
	var spot := Vector2(120 + (index % 2) * 260, FACTS_TOP + 30 + index / 2 * FACT_STEP)
	var size := 34
	draw_string(Doodle.font(), spot, number, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Doodle.RED_PEN)
	var wide := Doodle.font().get_string_size(number, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + 10
	draw_string(Doodle.font(), spot + Vector2(wide, 0), words, HORIZONTAL_ALIGNMENT_LEFT, -1,
			Doodle.fitting_size(words, 20, 245 - wide), Doodle.INK)


## The desk items you ended the run with, standing in a row.
func _draw_desk() -> void:
	Doodle.text(self, "Your desk" if game.desk_items else "Your desk was empty", Vector2(360, DESK_TOP - 45), 20, Doodle.PENCIL)
	var count := game.desk_items.size()
	var step := minf(100.0, 500.0 / maxi(count, 1))
	for i in count:
		var center := Vector2(360 + (i - (count - 1) / 2.0) * step, DESK_TOP + 15)
		DeskDoodles.desk_item(self, game.desk_items[i].title, center, minf(76.0, step - 8), i)
	if count:
		Doodle.line(self, Vector2(110, DESK_TOP + 52), Vector2(610, DESK_TOP + 52), Doodle.INK, 2.5, 3)


## Awards earned this run, up to 3 by name.
func _draw_awards() -> void:
	var names := game.awards.earned_this_run
	if names.is_empty():
		return
	Doodle.text(self, "New awards", Vector2(360, AWARDS_TOP), 20, Doodle.PENCIL)
	var shown := names.slice(-3)  # The latest ones, which are usually the hardest.
	for i in shown.size():
		var center := Vector2(360 + (i - (shown.size() - 1) / 2.0) * 185, AWARDS_TOP + 48)
		Awards.ribbon(self, center, 22)
		Doodle.text(self, shown[i], center + Vector2(0, 56), Doodle.fitting_size(shown[i], 20, 175), Doodle.INK)
	if names.size() > shown.size():
		Doodle.text(self, "and %d more" % (names.size() - shown.size()), Vector2(360, AWARDS_TOP + 132), 17, Doodle.PENCIL)


## 12345 as "12,345".
static func commas(number: int) -> String:
	var digits := str(number)
	for at in range(digits.length() - 3, 0, -3):
		digits = digits.insert(at, ",")
	return digits
