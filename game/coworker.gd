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
	Ink.stroke(self, PackedVector2Array([from, from.lerp(middle, 0.5), middle.lerp(from, 0.08), middle.lerp(to, 0.08), middle.lerp(to, 0.5), to]),
			Ink.DARK, 4.2, seed, 0.75)


func _draw() -> void:
	var tick := int(clock * 12.0)
	var breath := sin(clock * 1.8) * 1.6
	var shift := Vector2.ZERO
	match mood:
		"panic": shift.x = 2.0 if tick % 2 == 0 else -2.0
		"nervous": shift.x = 0.8 if int(clock * 8.0) % 2 == 0 else -0.8
		"party": shift.y = -absf(sin(clock * 9.0)) * 12.0
		"cheer": shift.y = -absf(sin(clock * 10.0)) * 6.0
	Ink.picture(self, "foot_shadow", Vector2.ZERO, 1.0 + shift.y / 60.0)  # Their shadow shrinks as they hop.
	draw_set_transform(shift)

	var head: Vector2 = joints.head + Vector2(0, breath)
	var neck: Vector2 = joints.neck + Vector2(0, breath * 0.7)
	var hip: Vector2 = joints.hip
	var holding := mood in HOLDING_MUG
	for side in 2:
		var way := -1.0 if side == 0 else 1.0
		var knee := Vector2(way * 13, -32) + (Vector2(way * 9, 4) if mood == "slump" else Vector2.ZERO)
		_limb(hip, knee, Vector2(way * 17, 0), 200 + side * 2)
		Doodle.line(self, Vector2(way * 17, 0), Vector2(way * 28, 1), Ink.DARK, 5.0, 206 + side)  # Shoes.
	Doodle.line(self, neck, hip, Ink.DARK, 4.2, 210)

	# A red tie, hanging from the collar.
	var down := (hip - neck).normalized()
	var across := down.orthogonal()
	for lean in [-1.6, 1.6]:
		Ink.stroke(self, PackedVector2Array([neck + down * 3, neck + down * 14 + across * lean * 2.0, neck + down * 28 + across * lean, neck + down * 40]),
				Ink.RED, 6.0, 4, 0.2)
	Ink.stroke(self, PackedVector2Array([neck + down * 3 - across * 9, neck + down * 3 + across * 9]), Ink.DARK, 2.6, 3)  # Collar.

	_draw_head(head)
	var shoulder := neck + down * 10
	for side in 2:
		_limb(shoulder, joints.elbows[side] + Vector2(0, breath * 0.5), joints.hands[side] + Vector2(0, breath * 0.5), 220 + side * 2)
		Ink.dot(self, joints.hands[side] + Vector2(0, breath * 0.5), 4.0, Ink.DARK)
	_draw_mug(joints.hands[1] + Vector2(4, -4 + breath * 0.5) if holding else Vector2(38, -9), mood == "idle")

	if mood == "panic" or mood == "nervous":  # Sweat drops.
		Ink.picture(self, "sweat", head + Vector2(31, -6 + (tick % 6) * 2.0))
	if mood == "party":
		for i in 8:  # Confetti around their head.
			var spot := Vector2(-42 + (i * 37) % 85, -205 + fmod(i * 23.0 + clock * 60.0, 90.0))
			Ink.picture(self, "scrap_%d" % (i % 3), spot, 0.5, i + clock * 4.0, Doodle.HIGHLIGHTERS[1 + i % 6])
	draw_set_transform(Vector2.ZERO)
	if words_left > 0.0:
		_draw_bubble()


func _draw_head(head: Vector2) -> void:
	Ink.picture(self, "head", head)
	# A few stubborn tufts of hair, which stand on end in a panic.
	var lift := 8.0 if mood == "panic" else 0.0
	for i in 4:
		var root := head + Vector2.from_angle(-PI * 0.68 + i * 0.22) * HEAD_RADIUS
		var tip := root + Vector2(4 + i * 2.0, -10 - (i % 2) * 4.0 - lift)
		Ink.stroke(self, PackedVector2Array([root, root.lerp(tip, 0.6) + Vector2(-4, -1), tip]), Ink.DARK, 2.8, 5, 0.7)

	var mouth := head + Vector2(0, 9)
	for side in [-1.0, 1.0]:
		var eye := head + Vector2(side * 8.0, -4)
		match mood:
			"cheer", "party":  # Happy closed eyes.
				Ink.stroke(self, PackedVector2Array([eye + Vector2(-4, 2), eye + Vector2(0, -3), eye + Vector2(4, 2)]), Ink.DARK, 3.3, 5, 0.7)
			"wince":  # Squeezed shut: > <
				Ink.stroke(self, PackedVector2Array([eye + Vector2(4 * side, -4), eye + Vector2(-3 * side, 0), eye + Vector2(4 * side, 4)]),
						Doodle.INK, 2.5, true)
			"panic":
				Ink.dot(self, eye, 7.0, Ink.DARK)
				Ink.dot(self, eye, 5.0, Color.WHITE)
				Ink.dot(self, eye, 1.8, Ink.DARK)
			"slump", "sip":
				Ink.stroke(self, PackedVector2Array([eye + Vector2(-4, 1), eye + Vector2(4, 1)]), Ink.DARK, 3.4, 5, 0.8)
			_:
				Ink.dot(self, eye, 2.6, Ink.DARK)
	match mood:
		"cheer", "party":
			Ink.stroke(self, PackedVector2Array([mouth + Vector2(-9, -3), mouth + Vector2(-5, 2), mouth + Vector2(0, 3), mouth + Vector2(5, 2),
					mouth + Vector2(9, -3)]), Ink.DARK, 6.0, 5, 0.5)
		"panic":
			Ink.dot(self, mouth + Vector2(0, 2), 6.0, Ink.DARK)
		"wince", "nervous":
			Ink.stroke(self, PackedVector2Array([mouth + Vector2(-9, 1), mouth + Vector2(-4, -2), mouth + Vector2(1, 2),
					mouth + Vector2(5, -1), mouth + Vector2(9, 1)]), Ink.DARK, 2.8, 5, 0.7)
		"slump":
			Doodle.arc(self, mouth + Vector2(0, 6), Vector2(8, 6), PI * 1.15, PI * 1.85, Doodle.INK, 2.5, 13)
		"sip":
			Ink.dot(self, mouth, 2.5, Ink.DARK)
		_:
			Doodle.arc(self, mouth + Vector2(0, -4), Vector2(8, 5), PI * 0.2, PI * 0.8, Doodle.INK, 2.5, 14)


func _draw_mug(spot: Vector2, steaming: bool) -> void:
	Ink.picture(self, "cup", spot)
	if steaming:
		var sway := sin(clock * 3.0) * 2.0
		for x in [-3.0, 4.0]:
			draw_polyline(PackedVector2Array([spot + Vector2(x, -13), spot + Vector2(x + 3 + sway, -19),
					spot + Vector2(x - 1, -26)]), Color(Ink.GRAPHITE, 0.8), 2.2, 5)


## A small speech bubble over their head, narrow enough to stay off the bin.
func _draw_bubble() -> void:
	var size := Doodle.fitting_size(words, 25, 84)
	Ink.picture(self, "bubble", BUBBLE_SPOT, 1.0, 0.0, Color.WHITE, Vector2((Ink.width(words, size) + 24) / 100.0, 1.0))
	Ink.words(self, words, BUBBLE_SPOT, size, Ink.DARK, 1)
