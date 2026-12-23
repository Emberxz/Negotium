class_name SideProject
extends Node2D
## Side projects: every Monday the week gets one optional goal, on a small note beside the bin. Finishing it
## pays paper clips and shows a slip. Failing costs nothing. It only listens to Game.happened.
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
const NOTE := Rect2(606, 600, 106, 176)  # Low enough that the narrowing bin leaves a gap, even a Bigger Bin.

var game: Game
var offering := true  # Tests turn this off, so a goal never pays clips in the middle of another check.
var goal := ""  # This week's goal, a key of GOALS.
var progress := 0
var done := false
var misses := 0  # Today's misses.
var completed := 0  # Side projects finished this run.


func _init(owner_game: Game) -> void:
	game = owner_game
	game.happened.connect(_on_happened)


func _on_happened(what: String, info: Dictionary) -> void:
	match what:
		"day_start":
			misses = 0
			if info.day == 0:
				completed = 0
				goal = ""
			if info.day % Game.DAYS.size() == 0:
				new_week(info.day / Game.DAYS.size() + 1)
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
		completed += 1
		game.clips += GOALS[id].clips
		game.awards.show_slip("Side project done!", "+%d paper clips" % GOALS[id].clips)
	queue_redraw()


## A small index card: the goal, how far along you are, and what it pays.
func _draw() -> void:
	if goal == "":
		return
	var font := Doodle.font()
	var about: Dictionary = GOALS[goal]
	draw_rect(Rect2(NOTE.position + Vector2(3, 4), NOTE.size), Doodle.SHADOW)
	draw_rect(NOTE, Color("fffdf5"))
	draw_rect(NOTE, Color(Doodle.INK, 0.7), false, 1.5)
	var middle := NOTE.get_center().x
	Doodle.text(self, "Side project", Vector2(middle, NOTE.position.y + 17), 16, Doodle.PENCIL.darkened(0.3))
	draw_line(NOTE.position + Vector2(0, 30), Vector2(NOTE.end.x, NOTE.position.y + 30), Doodle.MARGIN_LINE, 1.5)
	draw_multiline_string(font, NOTE.position + Vector2(5, 50), about.words, HORIZONTAL_ALIGNMENT_CENTER, NOTE.size.x - 10,
			17, 4, Doodle.INK)
	var bottom := Vector2(middle, NOTE.end.y - 20)
	if done:
		draw_line(bottom + Vector2(-34, 0), bottom + Vector2(34, 0), Color(Doodle.HIGHLIGHTERS[1], 0.9), 22.0)
		Doodle.text(self, "done!", bottom, 20, Doodle.INK)
		return
	if about.need > 1:
		Doodle.text(self, "%d of %d" % [progress, about.need], bottom + Vector2(0, -26), 17, Doodle.INK)
	Closet.draw_clip(self, bottom + Vector2(-16, 0), 0.65)
	Doodle.text(self, "+%d" % about.clips, bottom + Vector2(8, 0), 18, Doodle.INK)
