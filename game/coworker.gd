class_name Coworker
extends Node2D
## The stick figure coworker in the margin left of the bin. They sip coffee, cheer your combos, wince at
## misses, panic when the bin fills up, party when the quota is met and slump when the run is lost.
## Drawn from its own node, a few times a second while still, so the page doesn't redraw for them.

const FEET := Vector2(108, 936)  # Where they stand, clear of the bin's foot and above the in-tray.
const HEAD_RADIUS := 23.0
const WIDER_BIN_STEP := 0.25  # They step back this much of how far Bigger Bin pushes the wall out.
const TWEEN_SPEED := 16.0  # How quickly one pose flows into the next.
const HIGH_IN_BIN := 90.0  # A ball resting with its top this close under the rim, or above it, is scary.
const CHEER_CHAIN := 3
const CHEER_NUMBER := 32
const BUBBLE_SECONDS := 1.4
const SURPRISE_GAP := Vector2(35, 70)  # Seconds, least and most, between idle surprises.
const BUBBLE_GAP := 5.0  # At least this long between chatter. Big news skips the wait.
const BUBBLE_SPOT := Vector2(0, -212)  # From the feet: above the head and raised hands.
# Every pose is the same set of joints, measured from the feet, so any pose can tween into any other.
# Elbows and hands are [left, right].
const POSES := {
	"idle": {head = Vector2(0, -148), neck = Vector2(0, -124), hip = Vector2(0, -64),
			elbows = [Vector2(-22, -92), Vector2(27, -90)], hands = [Vector2(-25, -62), Vector2(20, -102)]},
	"sip": {head = Vector2(-2, -149), neck = Vector2(0, -124), hip = Vector2(0, -64),
			elbows = [Vector2(-22, -92), Vector2(31, -108)], hands = [Vector2(-25, -62), Vector2(14, -134)]},
	"cheer": {head = Vector2(0, -150), neck = Vector2(0, -126), hip = Vector2(0, -66),
			elbows = [Vector2(-30, -130), Vector2(30, -130)], hands = [Vector2(-40, -170), Vector2(40, -170)]},
	"wince": {head = Vector2(-7, -143), neck = Vector2(-2, -122), hip = Vector2(2, -64),
			elbows = [Vector2(-30, -100), Vector2(26, -90)], hands = [Vector2(-17, -138), Vector2(21, -96)]},
	"panic": {head = Vector2(0, -146), neck = Vector2(0, -122), hip = Vector2(0, -62),
			elbows = [Vector2(-40, -130), Vector2(40, -130)], hands = [Vector2(-21, -160), Vector2(21, -160)]},
	"party": {head = Vector2(3, -150), neck = Vector2(0, -126), hip = Vector2(-3, -66),
			elbows = [Vector2(-32, -138), Vector2(30, -100)], hands = [Vector2(-38, -178), Vector2(42, -122)]},
	"slump": {head = Vector2(9, -120), neck = Vector2(2, -107), hip = Vector2(-4, -58),
			elbows = [Vector2(-10, -76), Vector2(19, -76)], hands = [Vector2(-9, -44), Vector2(22, -44)]},
	"stretch": {head = Vector2(-4, -150), neck = Vector2(0, -126), hip = Vector2(3, -66),
			elbows = [Vector2(-26, -146), Vector2(26, -146)], hands = [Vector2(-8, -184), Vector2(12, -186)]},
	"nervous": {head = Vector2(0, -146), neck = Vector2(0, -123), hip = Vector2(0, -64),
			elbows = [Vector2(-28, -92), Vector2(28, -92)], hands = [Vector2(-5, -104), Vector2(9, -103)]},
}
const HOLDING_MUG := ["idle", "sip", "wince"]  # In the other poses the mug waits on the floor.

var game: Game
var mood := "idle"
var joints := {}  # Where each joint is right now, on its way to the mood's pose.
var clock := 0.0
var reaction := ""  # A short mood, like "cheer", that wears off.
var reaction_left := 0.0
var lost := false
var won := false
var scared := false  # The bin is nearly full.
var next_check := 0.0
var words := ""  # What's in the speech bubble.
var words_left := 0.0
var quiet_until := 0.0
var next_surprise := SURPRISE_GAP.x
var look := 0


func _ready() -> void:
	game = get_parent()
	joints = POSES.idle.duplicate(true)
	game.happened.connect(_on_happened)


func _on_happened(what: String, info: Dictionary) -> void:
	match what:
		"day_start":
			lost = false
			won = false
			scared = false
			reaction_left = 0.0
			words_left = 0.0
			if info.boss:
				say("gulp.", true)
		"merge":
			if info.chain >= CHEER_CHAIN or info.ball.number >= CHEER_NUMBER:
				react("cheer", 1.3)
				say(["nice!", "whoa!", "again!"].pick_random())
		"miss":
			react("wince", 1.1)
			say(["oof.", "so close", "eh..."].pick_random())
		"quota_reached":
			react("party", 2.8)
			say("yes!!", true)
		"run_over":
			won = info.won
			lost = not info.won
			reaction_left = 0.0
			say("we did it!" if won else "oh no.", true)


## Holds a mood for a moment. A party isn't interrupted by a cheer or a wince.
func react(kind: String, seconds: float) -> void:
	if reaction == "party" and reaction_left > 0.0 and kind != "party":
		return
	reaction = kind
	reaction_left = seconds


func say(line: String, big_news := false) -> void:
	if not big_news and clock < quiet_until:
		return
	words = line
	words_left = BUBBLE_SECONDS
	quiet_until = clock + BUBBLE_GAP


func current_mood() -> String:
	if lost:
		return "slump"
	if reaction_left > 0.0:
		return reaction
	if won:
		return "party"
	if scared:
		return "panic"
	if game.boss and not game.day_over:
		return "nervous"
	return "sip" if fmod(clock, 7.0) > 5.6 else "idle"


## Whether a ball is sitting up near the rim.
func _bin_nearly_full() -> bool:
	if game.day_over:
		return false
	for ball in game.get_balls():
		if ball.linear_velocity.length() < 40.0 and ball.position.y - ball.radius() < Game.BIN_TOP + HIGH_IN_BIN:
			return true
	return false


func _process(delta: float) -> void:
	clock += delta
	reaction_left -= delta
	words_left -= delta
	if clock >= next_check:
		next_check = clock + 0.25
		var was := scared
		scared = _bin_nearly_full()
		if scared and not was:
			say("uh oh", true)
	if clock >= next_surprise:
		next_surprise = clock + randf_range(SURPRISE_GAP.x, SURPRISE_GAP.y)
		if current_mood() in ["idle", "sip"] and not game.day_over:  # Only when nothing else is going on.
			react("stretch", 2.0)
			say(["*yawn*", "is it 5 yet?", "lunch?"].pick_random())
	mood = current_mood()
	position = FEET + Vector2(minf(0.0, game.squeeze) * WIDER_BIN_STEP, 0)

	var goal: Dictionary = POSES[mood]
	var step := 1.0 - exp(-delta * TWEEN_SPEED)
	var moving := 0.0
	for key in goal:
		if key in ["elbows", "hands"]:
			for side in 2:
				moving = maxf(moving, joints[key][side].distance_to(goal[key][side]))
				joints[key][side] = joints[key][side].lerp(goal[key][side], step)
		else:
			moving = maxf(moving, joints[key].distance_to(goal[key]))
			joints[key] = joints[key].lerp(goal[key], step)
	# Still poses only breathe, at 4 frames a second. Lively ones tick faster.
	var rate: float = {"panic": 12.0, "party": 12.0, "cheer": 10.0, "nervous": 8.0}.get(mood, 4.0)
	var now := hash([mood, int(clock * rate), words if words_left > 0.0 else ""])
	if moving > 0.6 or now != look:
		look = now
		queue_redraw()


## A pen limb: shoulder or hip, through the middle joint, to the end.
func _limb(from: Vector2, middle: Vector2, to: Vector2, seed: int) -> void:
	Doodle.line(self, from, middle, Doodle.INK, 3.5, seed)
	Doodle.line(self, middle, to, Doodle.INK, 3.5, seed + 1)
	draw_circle(middle, 1.7, Doodle.INK)  # Fills the elbow's notch.


func _draw() -> void:
	var tick := int(clock * 12.0)
	var breath := sin(clock * 1.8) * 1.6
	var shift := Vector2.ZERO
	match mood:
		"panic": shift.x = 2.0 if tick % 2 == 0 else -2.0
		"nervous": shift.x = 0.8 if int(clock * 8.0) % 2 == 0 else -0.8
		"party": shift.y = -absf(sin(clock * 9.0)) * 12.0
		"cheer": shift.y = -absf(sin(clock * 10.0)) * 6.0
	draw_set_transform(Vector2(0, 2), 0.0, Vector2(1.0, 0.22))
	draw_circle(Vector2.ZERO, 36.0 + shift.y, Doodle.SHADOW)  # Their shadow shrinks as they hop.
	draw_set_transform(shift)

	var head: Vector2 = joints.head + Vector2(0, breath)
	var neck: Vector2 = joints.neck + Vector2(0, breath * 0.7)
	var hip: Vector2 = joints.hip
	var holding := mood in HOLDING_MUG
	for side in 2:
		var way := -1.0 if side == 0 else 1.0
		var knee := Vector2(way * 13, -32) + (Vector2(way * 9, 4) if mood == "slump" else Vector2.ZERO)
		_limb(hip, knee, Vector2(way * 17, 0), 200 + side * 2)
		Doodle.line(self, Vector2(way * 17, 0), Vector2(way * 28, 1), Doodle.INK, 4.0, 206 + side)  # Shoes.
	Doodle.line(self, neck, hip, Doodle.INK, 3.5, 210)

	# A red tie, hanging from the collar.
	var down := (hip - neck).normalized()
	var across := down.orthogonal()
	var tie := PackedVector2Array([neck + down * 3, neck + down * 14 - across * 6.5, neck + down * 40,
			neck + down * 14 + across * 6.5])
	draw_colored_polygon(tie, Doodle.RED_PEN)
	draw_line(neck + down * 3 - across * 9, neck + down * 3 + across * 9, Doodle.INK, 2.0, true)  # Collar.

	_draw_head(head)
	var shoulder := neck + down * 10
	for side in 2:
		_limb(shoulder, joints.elbows[side] + Vector2(0, breath * 0.5), joints.hands[side] + Vector2(0, breath * 0.5), 220 + side * 2)
		draw_circle(joints.hands[side] + Vector2(0, breath * 0.5), 3.5, Doodle.INK)
	_draw_mug(joints.hands[1] + Vector2(4, -4 + breath * 0.5) if holding else Vector2(38, -9), mood == "idle")

	if mood == "panic" or mood == "nervous":  # Sweat drops.
		var drop := head + Vector2(31, -6 + (tick % 6) * 2.0)
		draw_colored_polygon(PackedVector2Array([drop + Vector2(0, -8), drop + Vector2(4, 0), drop + Vector2(0, 4), drop + Vector2(-4, 0)]),
				Doodle.HIGHLIGHTERS[4])
		draw_polyline(PackedVector2Array([drop + Vector2(0, -8), drop + Vector2(4, 0), drop + Vector2(0, 4), drop + Vector2(-4, 0),
				drop + Vector2(0, -8)]), Doodle.INK, 1.5, true)
	if mood == "party":
		for i in 8:  # Confetti around their head.
			var spot := Vector2(-42 + (i * 37) % 85, -205 + fmod(i * 23.0 + clock * 60.0, 90.0))
			draw_rect(Rect2(spot, Vector2(5, 7)), Doodle.HIGHLIGHTERS[1 + i % 6].darkened(0.15))
	draw_set_transform(Vector2.ZERO)
	if words_left > 0.0:
		_draw_bubble()


func _draw_head(head: Vector2) -> void:
	draw_circle(head, HEAD_RADIUS, Doodle.PAPER)  # So the ruled lines don't cross their face.
	Doodle.circle(self, head, HEAD_RADIUS, Doodle.INK, 3.0, 12)
	# A few stubborn tufts of hair, which stand on end in a panic.
	var lift := 8.0 if mood == "panic" else 0.0
	for i in 4:
		var root := head + Vector2.from_angle(-PI * 0.68 + i * 0.22) * HEAD_RADIUS
		var tip := root + Vector2(4 + i * 2.0, -10 - (i % 2) * 4.0 - lift)
		draw_polyline(PackedVector2Array([root, root.lerp(tip, 0.6) + Vector2(-4, -1), tip]), Doodle.INK, 2.0, true)

	var mouth := head + Vector2(0, 9)
	for side in [-1.0, 1.0]:
		var eye := head + Vector2(side * 8.0, -4)
		match mood:
			"cheer", "party":  # Happy closed eyes.
				draw_polyline(PackedVector2Array([eye + Vector2(-4, 2), eye + Vector2(0, -3), eye + Vector2(4, 2)]), Doodle.INK, 2.5, true)
			"wince":  # Squeezed shut: > <
				draw_polyline(PackedVector2Array([eye + Vector2(4 * side, -4), eye + Vector2(-3 * side, 0), eye + Vector2(4 * side, 4)]),
						Doodle.INK, 2.5, true)
			"panic":
				draw_circle(eye, 5.5, Color.WHITE)
				draw_arc(eye, 5.5, 0, TAU, 12, Doodle.INK, 2.0, true)
				draw_circle(eye, 1.8, Doodle.INK)
			"slump", "sip":
				draw_line(eye + Vector2(-4, 1), eye + Vector2(4, 1), Doodle.INK, 2.5, true)
			_:
				draw_circle(eye, 2.6, Doodle.INK)
	match mood:
		"cheer", "party":
			var grin := PackedVector2Array()
			for i in 9:
				grin.append(mouth + Vector2.from_angle(PI * i / 8.0) * Vector2(10, 9) + Vector2(0, -3))
			draw_colored_polygon(grin, Doodle.INK)
		"panic":
			draw_circle(mouth + Vector2(0, 2), 6.0, Doodle.INK)
		"wince", "nervous":
			draw_polyline(PackedVector2Array([mouth + Vector2(-9, 1), mouth + Vector2(-4, -2), mouth + Vector2(1, 2),
					mouth + Vector2(5, -1), mouth + Vector2(9, 1)]), Doodle.INK, 2.0, true)
		"slump":
			Doodle.arc(self, mouth + Vector2(0, 6), Vector2(8, 6), PI * 1.15, PI * 1.85, Doodle.INK, 2.5, 13)
		"sip":
			draw_circle(mouth, 2.5, Doodle.INK)
		_:
			Doodle.arc(self, mouth + Vector2(0, -4), Vector2(8, 5), PI * 0.2, PI * 0.8, Doodle.INK, 2.5, 14)


func _draw_mug(spot: Vector2, steaming: bool) -> void:
	var cup := Rect2(spot - Vector2(8, 9), Vector2(16, 18))
	draw_arc(Vector2(cup.end.x, spot.y), 5.5, -PI / 2, PI / 2, 10, Doodle.INK, 2.5, true)
	draw_rect(cup, Color.WHITE)
	draw_rect(Rect2(cup.position + Vector2(0, 6), Vector2(16, 5)), Doodle.HIGHLIGHTERS[2])
	draw_rect(cup, Doodle.INK, false, 2.5)
	if steaming:
		var sway := sin(clock * 3.0) * 2.0
		for x in [-3.0, 4.0]:
			draw_polyline(PackedVector2Array([spot + Vector2(x, -13), spot + Vector2(x + 3 + sway, -19),
					spot + Vector2(x - 1, -26)]), Color(Doodle.PENCIL, 0.8), 1.5, true)


## A small speech bubble over their head, narrow enough to stay off the bin.
func _draw_bubble() -> void:
	var size := Doodle.fitting_size(words, 21, 78)
	var wide := Doodle.font().get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + 18
	var box := Vector2(wide / 2.0, 18)
	var center := BUBBLE_SPOT
	var points := PackedVector2Array()
	for i in 29:
		points.append(center + Vector2.from_angle(TAU * i / 28.0) * box * 1.05)
	draw_colored_polygon(points.slice(0, 28), Color.WHITE)
	draw_polyline(points, Doodle.INK, 2.0, true)
	var tail := PackedVector2Array([center + Vector2(-6, box.y - 1), center + Vector2(-1, box.y + 10), center + Vector2(7, box.y - 1)])
	draw_colored_polygon(tail, Color.WHITE)
	draw_polyline(tail, Doodle.INK, 2.0, true)
	Doodle.text(self, words, center, size, Doodle.INK)
