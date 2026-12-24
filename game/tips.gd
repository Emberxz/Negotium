class_name Tips
extends Node2D
## Short pencil tips under your hand that teach the game while you play. Each one shows once, at the moment it
## matters, and the save remembers which ones you've seen. Players who were already promoted never see them.

const SECTION := "tips"
const TIPS := {
	"throw": "Flick the paper up into the bin",
	"merge": "Equal numbers merge. Aim for a match",
	"chain": "Merge again quickly to build a chain",
	"quota": "Reach the score at the top before you run out",
	"clock_out": "Clock out to save papers, or keep scoring",
	"desk": "Tap anything on your desk to see what it does",
	"memo": "Tap a memo, then Use, to play it",
}
const SPOT := Vector2(370, 1236)  # Between the two peeled corners and their labels.
const WIDTH := 490.0
const SECONDS := 7.0  # How long a tip stays once you've had the chance to read it.
const FADE := 0.4

var game: Game
var seen: Array = []
var showing := ""
var waiting: Array[String] = []
var seconds := 0.0
var landed := 0


func _ready() -> void:
	game = get_parent()
	draw.connect(_draw_tip)
	var save := ConfigFile.new()
	save.load(Career.save_path)
	seen = save.get_value(SECTION, "seen", [])
	if Career.highest() > 0:
		seen = TIPS.keys()
	game.happened.connect(_on_happened)


func _on_happened(what: String, _info: Dictionary) -> void:
	match what:
		"day_start":
			show_tip("throw")
			if game.desk_items:
				show_tip("desk")
			if game.memos:
				show_tip("memo")
		"throw":
			if showing == "throw":
				seconds = maxf(seconds, SECONDS - FADE)  # You've got it.
		"land":
			landed += 1
			if landed == 2:
				show_tip("merge")
			elif landed == 6:
				show_tip("quota")
		"merge": show_tip("chain")


## Shows this tip after any that are already up, unless you've seen it.
func show_tip(id: String) -> void:
	if id in seen:
		return
	seen.append(id)
	waiting.append(id)


func _process(delta: float) -> void:
	if game.can_clock_out():
		show_tip("clock_out")
	if showing == "":
		if waiting.is_empty() or game.picking_title or game.day_over or game.boss_memo:
			return
		showing = waiting.pop_front()
		seconds = 0.0
		var save := ConfigFile.new()
		save.load(Career.save_path)
		save.set_value(SECTION, "seen", seen.filter(func(id): return id not in waiting))
		save.save(Career.save_path)
	# The first tip waits for your first throw.
	if showing != "throw" or seconds < FADE or seconds >= SECONDS - FADE:
		seconds += delta
		queue_redraw()
	if seconds >= SECONDS or game.day_over:
		showing = ""
		queue_redraw()


func _draw_tip() -> void:
	if showing == "":
		return
	var alpha := clampf(minf(seconds, SECONDS - seconds) / FADE, 0.0, 1.0)
	var words: String = TIPS[showing]
	var size := Doodle.fitting_size(words, 28, WIDTH)
	var half := Ink.width(words, size) / 2.0 + 16
	Ink.words(self, words, SPOT, size, Color(Ink.PAPER, alpha), 14)
	Ink.swipe(self, SPOT - Vector2(half, 0), SPOT + Vector2(half, -1), Color(Ink.YELLOW, 0.9 * alpha), 38.0, 3)
	Ink.words(self, words, SPOT, size, Color(Ink.DARK, alpha), 1)
