class_name SideProject
extends Node2D
## Side projects: every Monday the week gets one optional goal, on a small note beside the bin. Finishing it
## pays paper clips and shows a slip, and the note comes off the next morning. Failing costs nothing. It only listens to
## Game.happened.
##
## A saved run needs: goal, progress, done, misses, completed.

# Each goal: what the note says, how many times it takes, the clips it pays, and the first week (from 1) it can turn up.
const GOALS := {
	"big16": {words = "Make a 16", need = 1, clips = 4, week = 1, last_week = 2},
	"big32": {words = "Make a 32", need = 1, clips = 8, week = 3},
	"chain4": {words = "Reach a chain of 4", need = 1, clips = 4, week = 1, last_week = 2},
	"chain6": {words = "Reach a chain of 6", need = 1, clips = 8, week = 3},
	"clock": {words = "Clock out early twice", need = 2, clips = 4, week = 1},
	"nomiss": {words = "2 days in a row without a miss", need = 2, clips = 5, week = 1},
	"dots": {words = "Merge dots 5 times", need = 5, clips = 6, week = 1},
	"merges": {words = "Make 35 merges", need = 35, clips = 5, week = 2},
	"memos": {words = "Use 2 memos", need = 2, clips = 4, week = 1},
	"double": {words = "Double the quota on 3 days", need = 3, clips = 6, week = 2},
	"tidy": {words = "End a day with 4 balls or fewer", need = 1, clips = 6, week = 2},
}
const DOT_MAKERS := ["Hole Punch", "Paper Shredder", "Confetti"]
const TIDY_BALLS := 4
const NOTE := Rect2(605, 574, 110, 200)  # Low enough that the narrowing bin leaves a gap, even a Bigger Bin.
const TILT := 0.03
const WORDS_SIZE := 22
const MOST_LINES := 4
const PEEL_SECONDS := 0.6  # How long a finished note takes to come off the page.
const LIFT := 0.45  # The part of that spent lifting its foot, before it flies off.

var game: Game
var offering := true  # Tests turn this off, so a goal never pays clips in the middle of another check.
var goal := ""  # This week's goal, a key of GOALS.
var progress := 0
var done := false
var done_today := false  # A finished note stays up for the rest of its day. A saved one was finished before that morning.
var peeling := PEEL_SECONDS  # Seconds since a finished note started to come off.
var misses := 0  # Today's misses.
var completed := 0  # Side projects finished this run.


func _init(owner_game: Game) -> void:
	game = owner_game
	game.happened.connect(_on_happened)
	set_process(false)


func _process(delta: float) -> void:
	peeling += delta
	set_process(peeling < PEEL_SECONDS)
	queue_redraw()


## Whether the note is up. A finished one's spot is empty from the next day until Monday.
func on_page() -> bool:
	return goal != "" and (not done or done_today)


func _on_happened(what: String, info: Dictionary) -> void:
	match what:
		"day_start":
			misses = 0
			peeling = 0.0 if done_today else PEEL_SECONDS
			done_today = false
			if info.day == 0:
				completed = 0
				goal = ""
			if info.day % Game.DAYS.size() == 0:
				new_week(info.day / Game.DAYS.size() + 1)
				peeling = PEEL_SECONDS  # The new note goes over the old one.
			set_process(peeling < PEEL_SECONDS)
			queue_redraw()
		"miss":
			misses += 1
		"merge":
			_merged(info.ball, info.chain)
		"clock_out":
			_count("clock")
		"memo":
			_count("memos")
		"day_over":
			if info.sick:
				return  # A day at home is no day without a miss.
			if goal == "nomiss":
				if misses > 0 and not done:
					progress = 0
					queue_redraw()
				else:
					_count("nomiss")
			if info.score >= info.quota * 2:
				_count("double")
			if game.get_balls().size() <= TIDY_BALLS:
				_count("tidy")


func _merged(ball: Ball, chain: int) -> void:
	_count("merges")
	if chain >= 4:
		_count("chain4")
	if chain >= 6:
		_count("chain6")
	if ball.dot:
		_count("dots")
		return
	if ball.number >= 16:
		_count("big16")
	if ball.number >= 32:
		_count("big32")


## Picks this week's goal from the ones you can do, never the same as last week's.
func new_week(week: int) -> void:
	var open: Array = GOALS.keys().filter(func(id): return id != goal and possible(id, week))
	Daily.seed_for("project", week)
	goal = open.pick_random() if offering else ""
	progress = 0
	done = false


func possible(id: String, week: int) -> bool:
	if week < GOALS[id].week or week > GOALS[id].get("last_week", week):  # No last week means Overtime too.
		return false
	match id:
		"dots": return (game.desk_items + game.special_papers).any(func(item): return item.title in DOT_MAKERS)
		"memos": return game.memos.size() >= 2
	return true


## One step toward the goal with this id, if it's this week's.
func _count(id: String) -> void:
	if goal != id or done:
		return
	progress += 1
	if progress >= GOALS[id].need:
		done = true
		done_today = true
		completed += 1
		game.clips += GOALS[id].clips
		game.happened.emit("project", {goal = goal})
		game.awards.show_slip("Side project done!", "+%d paper clips" % GOALS[id].clips)
	queue_redraw()


## The goal's words on lines that fit across the note.
static func goal_lines(id: String) -> PackedStringArray:
	return Ink.wrapped(GOALS[id].words, NOTE.size.x - 10, WORDS_SIZE)


## Where the note is. Coming off, its foot lifts first, then it flies off the right side of the page, away from the bin and
## the throw.
func _pose() -> Transform2D:
	var t := peeling / PEEL_SECONDS if not on_page() else 0.0
	var lift := smoothstep(0.0, LIFT, t)
	var fly := pow(clampf((t - LIFT) / (1.0 - LIFT), 0.0, 1.0), 2.0)
	var top := Vector2(0, -NOTE.size.y / 2.0)  # The glue is along the top, so that edge stays put while the foot lifts.
	var away := Vector2(NOTE.size.x * 1.8 + Page.origin.x, -90) * fly
	return Transform2D(TILT + 0.5 * fly, NOTE.get_center() + top.rotated(TILT) + away) \
			* Transform2D(-0.2 * lift, Vector2(1.0 + 0.08 * lift, 1.0 - 0.4 * lift), -0.25 * lift, Vector2.ZERO) \
			* Transform2D(0.0, -top)


## A sticky note: the goal, how far along you are, and what it pays.
func _draw() -> void:
	if not on_page() and peeling >= PEEL_SECONDS:
		return
	var about: Dictionary = GOALS[goal]
	draw_set_transform_matrix(_pose())
	var top := -NOTE.size.y / 2.0
	Doodle.sticky(self, Rect2(-NOTE.size / 2.0, NOTE.size))
	Ink.words(self, "Side project", Vector2(0, top + 18), Doodle.fitting_size("Side project", 24, NOTE.size.x - 10), Ink.RED, 2)
	var lines := goal_lines(goal)
	for i in lines.size():
		Ink.words(self, lines[i], Vector2(0, top + 48 + i * 23), WORDS_SIZE, Ink.DARK, 1)
	if done:
		Ink.swipe(self, Vector2(-46, 74), Vector2(46, 72), Ink.GREEN, 34, 2)
		Ink.words(self, "done!", Vector2(0, 72), 30, Ink.DARK, 3)
	else:
		if about.need > 1:
			Ink.words(self, "%d / %d" % [progress, about.need], Vector2(0, top + 145), 25, Ink.DARK, 2)
		Closet.draw_clip(self, Vector2(-20, top + 176), 0.75)
		Ink.words(self, "+%d" % about.clips, Vector2(14, top + 176), 26, Ink.DARK, 2)
	draw_set_transform(Vector2.ZERO)
