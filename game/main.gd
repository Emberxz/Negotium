extends Node2D
## One rough playable work week. Flick numbered paper up into the bin in front of you, merge
## matching numbers, and meet each day's quota before the papers run out or the bin overflows.

# Tuning. These are starting guesses, meant to be changed after playing.
const DAYS := ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday"]
const DAILY_QUOTAS := [30, 45, 60, 75, 90]  # Higher than the old 20, 30, 40, 50, 60, since landing a paper now scores too.
const PAPERS_PER_DAY := 12
const NEW_PAPER_NUMBERS := [1, 1, 1, 2, 2, 4]  # Picked at random, so 1s are most common.
const AIM_SCALE := 0.35  # A throw aims at the throw spot plus the swipe speed times this.
# Throws are forgiving: you can't throw too hard, and only a really bad throw misses.
const SHORT_LIMIT := 400.0  # Only a throw this weak (aimed this far below the rim) falls short.
const WIDE_LIMIT := 120.0  # A throw can be aimed this far past either side of the mouth and still go in.
const HARDEST_AIM := 250.0  # Aiming this far past the rim, or more, is the hardest possible throw.
const CURVE_SCALE := 3.0  # How far sideways a bent swipe moves the landing, per pixel of bend.
const FLIGHT_SECONDS := 0.55
const SOFTEST_DROP := 150.0  # How fast a paper falls off the back wall after the softest throw that goes in.
const HARDEST_DROP := 900.0  # A harder throw slams the pile, which can knock balls into each other.
const SECONDS_TO_SETTLE := 3.0  # Wait after the last throw before the day ends.
const SECONDS_OVER_RIM_TO_OVERFLOW := 1.5
const EFFECT_SECONDS := 0.9
const TOUCH_MARGIN := 3.0  # Matching balls this close count as touching, so a graze still merges.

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
const MERGE_POP := 250.0  # A merged ball hops up this fast, jostling its neighbors.
const OFF_THE_PAGE := 1400.0
const DESK_SLOTS := 5
const MEMO_SLOTS := 2

var day := 0
var day_id := 0  # Changes every new day, so timers left over from an old day do nothing.
var output := 0
var papers_left := 0
var paper_number := 0  # The paper in your hand. 0 while one is in the air.
var next_number := 1
var flight := {}  # The paper in the air: its number, where it's aimed, its curved path, and seconds so far.
var effects := []  # Short-lived marks on the page, like "+8" after a merge or "Short!" after a miss.
var desk_items: Array[String] = []  # Names shown on the desk sticky notes. Items have no effects yet.
var memos: Array[String] = []
var swiping := false
var swipe_start := Vector2.ZERO
var swipe_now := Vector2.ZERO
var swipe_points := PackedVector2Array()  # Every spot the finger passed, to measure how much the swipe bent.
var swipe_start_time := 0.0
var day_over := false
var run_over := false
var message := ""  # The big note shown when a day ends.
var message_hint := ""
var overlay := Node2D.new()  # Draws above the balls: the paper in flight, effects, and the day-end note.


func _ready() -> void:
	RenderingServer.set_default_clear_color(Doodle.PAPER)
	_build_bin()
	overlay.z_index = 1
	overlay.draw.connect(_draw_overlay)
	add_child(overlay)
	start_day(0)


## Clears the bin and hands out a fresh stack of paper.
func start_day(index: int) -> void:
	day = index
	day_id += 1
	output = 0
	papers_left = PAPERS_PER_DAY
	flight = {}
	effects.clear()
	day_over = false
	run_over = false
	message = ""
	for ball in get_balls():
		ball.queue_free()
	next_number = NEW_PAPER_NUMBERS.pick_random()
	_deal_paper()


func get_balls() -> Array:
	return get_children().filter(func(child): return child is Ball and not child.is_queued_for_deletion())


func spawn_ball(number: int, spot: Vector2) -> Ball:
	var ball := Ball.new()
	ball.number = number
	ball.position = spot
	add_child(ball)
	return ball


## Sends the paper in your hand toward the bin. The swipe's speed and direction pick where it's aimed,
## and a bent swipe curves it sideways, the same way the swipe bent.
func throw(velocity: Vector2, bend := 0.0) -> void:
	if paper_number == 0 or day_over:
		return
	papers_left -= 1
	var straight := THROW_SPOT + velocity * AIM_SCALE
	var aim := straight + Vector2(bend * CURVE_SCALE, 0)
	var end := aim
	match landing_result(aim):
		"in": end = wall_hit(aim, paper_number)
		"Short!": end = Vector2(aim.x, BIN_BOTTOM + 110)  # Lands on the floor in front of the bin.
	# The path heads off where the swipe pointed, then bends toward where it really lands, like a curveball.
	flight = {number = paper_number, aim = aim, bend_point = Vector2(straight.x, end.y), end = end, seconds = 0.0}
	paper_number = 0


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
	var x := clampf(aim.x, BIN_TOP_LEFT + radius, BIN_TOP_RIGHT - radius)
	return Vector2(x, lerpf(BIN_TOP + MOUTH_DEPTH * 0.5, BIN_TOP - MOUTH_DEPTH * 0.8, throw_power(aim)))


## Says what happens to a throw aimed at this spot: "in", or the reason it missed.
func landing_result(aim: Vector2) -> String:
	if aim.y > BIN_TOP + SHORT_LIMIT:
		return "Short!"
	if aim.x < BIN_TOP_LEFT - WIDE_LIMIT or aim.x > BIN_TOP_RIGHT + WIDE_LIMIT:
		return "Wide!"
	return "in"


## Checks the quota and says what happens next.
func end_day() -> void:
	day_over = true
	if output < DAILY_QUOTAS[day]:
		_lose("Missed the quota")
	elif day == DAYS.size() - 1:
		run_over = true
		message = "You survived the week!"
		message_hint = "Tap to play again"
	else:
		message = "Quota met!"
		message_hint = "Tap to start %s" % DAYS[day + 1]


func _lose(reason: String) -> void:
	day_over = true
	run_over = true
	message = reason
	message_hint = "Tap to try again"


func _deal_paper() -> void:
	paper_number = next_number
	next_number = NEW_PAPER_NUMBERS.pick_random()


func _land(landed: Dictionary) -> void:
	var number: int = landed.number
	var aim: Vector2 = landed.aim
	var result := landing_result(aim)
	if result == "in":
		output += number  # Every paper that goes in scores its number, so each good throw feels rewarding.
		_add_effect("+%d" % number, landed.end, Doodle.RED_PEN)
		var ball := spawn_ball(number, Vector2(landed.end.x, BIN_TOP + Ball.radius_for(number)))
		ball.linear_velocity = Vector2(0, lerpf(SOFTEST_DROP, HARDEST_DROP, throw_power(aim)))
	else:
		_add_effect(result, landed.end, Doodle.PENCIL)

	if papers_left > 0:
		_deal_paper()
		return
	var this_day := day_id
	await get_tree().create_timer(SECONDS_TO_SETTLE).timeout
	if day_id == this_day and not day_over:
		end_day()


func _merge(a: Ball, b: Ball) -> void:
	if a.merged or b.merged:
		return
	a.merged = true
	b.merged = true
	var number := a.number * 2
	var spot := (a.position + b.position) / 2.0
	var ball := spawn_ball(number, spot)
	ball.linear_velocity = (a.linear_velocity + b.linear_velocity) / 2.0 + Vector2(0, -MERGE_POP)
	a.queue_free()
	b.queue_free()
	output += number  # Same rule as 2048: a merge scores the new number.
	_add_effect("+%d" % number, spot, Doodle.RED_PEN)


func _add_effect(words: String, spot: Vector2, color: Color) -> void:
	effects.append({words = words, spot = spot, color = color, seconds = 0.0})


func _process(delta: float) -> void:
	for effect in effects:
		effect.seconds += delta
	effects = effects.filter(func(effect): return effect.seconds < EFFECT_SECONDS)

	if not flight.is_empty():
		flight.seconds += delta
		if flight.seconds >= FLIGHT_SECONDS:
			var landed := flight
			flight = {}
			_land(landed)

	queue_redraw()
	overlay.queue_redraw()


func _physics_process(delta: float) -> void:
	if day_over:
		return
	_merge_touching_twins()
	for ball in get_balls():
		if ball.position.y > OFF_THE_PAGE:
			ball.queue_free()  # Spilled out of the bin and fell off the page.
			continue
		ball.time_over_rim = ball.time_over_rim + delta if _resting_over_rim(ball) else 0.0
		if ball.time_over_rim > SECONDS_OVER_RIM_TO_OVERFLOW:
			_lose("The bin overflowed")
			return


## Merges every pair of matching balls that are touching. Checked every physics step instead of
## waiting for collision reports, because a quick bounce can come and go without one.
func _merge_touching_twins() -> void:
	var balls := get_balls()
	for i in balls.size():
		for j in range(i + 1, balls.size()):
			var a: Ball = balls[i]
			var b: Ball = balls[j]
			var gap := a.position.distance_to(b.position) - Ball.radius_for(a.number) - Ball.radius_for(b.number)
			if a.number == b.number and gap < TOUCH_MARGIN:
				_merge(a, b)


func _resting_over_rim(ball: Ball) -> bool:
	var inside_bin := ball.position.x > BIN_TOP_LEFT and ball.position.x < BIN_TOP_RIGHT
	var above_rim := ball.position.y - Ball.radius_for(ball.number) < BIN_TOP
	var resting := ball.linear_velocity.length() < 30.0
	return inside_bin and above_rim and resting


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and swiping:
		swipe_now = make_input_local(event).position
		swipe_points.append(swipe_now)
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		return
	var spot: Vector2 = make_input_local(event).position

	if day_over:
		if event.pressed:
			start_day(0 if run_over else day + 1)
	elif event.pressed and paper_number != 0 and spot.y > THROW_ZONE_TOP:
		swiping = true
		swipe_start = spot
		swipe_now = spot
		swipe_points = PackedVector2Array([spot])
		swipe_start_time = Time.get_ticks_msec() / 1000.0
	elif not event.pressed and swiping:
		swiping = false
		swipe_points.append(spot)
		var seconds := maxf(Time.get_ticks_msec() / 1000.0 - swipe_start_time, 0.05)
		throw((spot - swipe_start) / seconds, bend_of(swipe_points))


func _build_bin() -> void:
	var walls := StaticBody2D.new()
	add_child(walls)
	var left_wall := SegmentShape2D.new()
	left_wall.a = Vector2(BIN_TOP_LEFT, BIN_TOP)
	left_wall.b = Vector2(BIN_BOTTOM_LEFT, BIN_BOTTOM)
	var right_wall := SegmentShape2D.new()
	right_wall.a = Vector2(BIN_TOP_RIGHT, BIN_TOP)
	right_wall.b = Vector2(BIN_BOTTOM_RIGHT, BIN_BOTTOM)
	var segments := [left_wall, right_wall]
	# The curved floor is a chain of short straight pieces following the drawn curve.
	var curve := _floor_curve()
	for i in curve.size() - 1:
		var piece := SegmentShape2D.new()
		piece.a = curve[i]
		piece.b = curve[i + 1]
		segments.append(piece)
	for segment in segments:
		var shape := CollisionShape2D.new()
		shape.shape = segment
		walls.add_child(shape)


## Points along the bin's curved floor, from the bottom left corner to the bottom right.
func _floor_curve() -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in 13:
		points.append(_floor_point(i / 12.0))
	return points


## A point on the curved floor: 0 is the bottom left corner, 1 the bottom right.
func _floor_point(t: float) -> Vector2:
	var angle := lerpf(PI, 0.0, t)
	var half_width := (BIN_BOTTOM_RIGHT - BIN_BOTTOM_LEFT) / 2.0
	return Vector2(360, BIN_BOTTOM) + Vector2(cos(angle) * half_width, sin(angle) * FLOOR_DIP)


# Everything below only draws. Order: the page, the score, the upgrades, the bin, your hand.

func _draw() -> void:
	_draw_page()
	_draw_score()
	_draw_upgrades()
	_draw_bin()
	_draw_hand()


func _draw_page() -> void:
	for y in range(80, 1280, 40):
		draw_line(Vector2(0, y), Vector2(720, y), Doodle.RULED_LINE, 2.0)
	draw_line(Vector2(56, 0), Vector2(56, 1280), Doodle.MARGIN_LINE, 3.0)
	for y in [160, 640, 1120]:
		draw_circle(Vector2(26, y), 11, Color("e6e2d6"))  # Hole punches.


func _draw_score() -> void:
	var font := Doodle.font()
	draw_string(font, Vector2(76, 70), DAYS[day], HORIZONTAL_ALIGNMENT_LEFT, -1, 40, Doodle.INK)
	var quota: int = DAILY_QUOTAS[day]

	# A highlighter stroke shows how close Output is to the quota.
	var filled := 440.0 * minf(float(output) / quota, 1.0)
	if filled > 0:
		draw_line(Vector2(80, 120), Vector2(80 + filled, 120), Color(Doodle.HIGHLIGHTERS[1], 0.85), 26.0)
	draw_string(font, Vector2(84, 130), "Output  %d / %d" % [output, quota], HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Doodle.INK)


func _draw_upgrades() -> void:
	var font := Doodle.font()
	draw_string(font, Vector2(84, 186), "Desk", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Doodle.PENCIL)
	draw_string(font, Vector2(540, 186), "Memos", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Doodle.PENCIL)
	for i in DESK_SLOTS:
		var label := desk_items[i] if i < desk_items.size() else ""
		Doodle.sticky_note(self, Vector2(122 + i * 84, 246), 72, label, i)
	for i in MEMO_SLOTS:
		var label := memos[i] if i < memos.size() else ""
		Doodle.sticky_note(self, Vector2(578 + i * 84, 246), 72, label, 10 + i)


func _draw_bin() -> void:
	var top_left := Vector2(BIN_TOP_LEFT, BIN_TOP)
	var top_right := Vector2(BIN_TOP_RIGHT, BIN_TOP)
	var bottom_left := Vector2(BIN_BOTTOM_LEFT, BIN_BOTTOM)
	var bottom_right := Vector2(BIN_BOTTOM_RIGHT, BIN_BOTTOM)

	# Faint wire mesh, the sides, the round bottom, and the far half of the oval mouth.
	# The near half of the mouth is drawn over the balls, in _draw_overlay, so the bin looks round.
	for i in range(1, 10):
		var t := i / 10.0
		draw_line(top_left.lerp(top_right, t), _floor_point(t), Color(Doodle.INK, 0.12), 1.5)
	Doodle.line(self, top_left, bottom_left, Doodle.INK, 3.0, 1)
	Doodle.line(self, top_right, bottom_right, Doodle.INK, 3.0, 2)
	Doodle.arc(self, Vector2(360, BIN_BOTTOM), Vector2((BIN_BOTTOM_RIGHT - BIN_BOTTOM_LEFT) / 2.0, FLOOR_DIP), 0, PI,
			Doodle.INK, 3.0, 3)
	Doodle.arc(self, Vector2(360, BIN_TOP), _mouth_radii(), PI, TAU, Doodle.INK, 3.0, 4)
	Doodle.text(self, "FILE 13", Vector2(360, BIN_BOTTOM + FLOOR_DIP + 30), 26, Color(Doodle.INK, 0.7))


func _draw_hand() -> void:
	if paper_number != 0 and not day_over:
		if swiping:
			# Gray pencil aim line pointing where your finger is pulling.
			var pull := swipe_now - swipe_start
			if pull.length() > 10:
				draw_dashed_line(THROW_SPOT, THROW_SPOT + pull.normalized() * 220, Doodle.PENCIL, 2.0, 10.0)
		Doodle.paper_ball(self, THROW_SPOT, Ball.radius_for(paper_number) * IN_HAND_SCALE, paper_number, 99)
		if papers_left == PAPERS_PER_DAY and day == 0:
			Doodle.text(self, "flick up!", THROW_SPOT + Vector2(0, 80), 26, Doodle.PENCIL)

	_draw_inbox_tray()
	Doodle.text(self, "next", Vector2(590, 1060), 22, Doodle.PENCIL)
	Doodle.paper_ball(self, Vector2(590, 1115), Ball.radius_for(next_number) * 0.9, next_number, 98)


## The wire in-tray on the left. It holds one sheet per paper left, so the stack shrinks as you throw.
func _draw_inbox_tray() -> void:
	var tray_bottom := 1150.0
	for i in papers_left:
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
	return Vector2((BIN_TOP_RIGHT - BIN_TOP_LEFT) / 2.0, MOUTH_DEPTH)


## A point along the paper's curved path: 0 is your hand, 1 is where it ends.
func _flight_point(t: float) -> Vector2:
	return THROW_SPOT.lerp(flight.bend_point, t).lerp(flight.bend_point.lerp(flight.end, t), t)


func _draw_overlay() -> void:
	Doodle.arc(overlay, Vector2(360, BIN_TOP), _mouth_radii(), 0, PI, Doodle.INK, 5.0, 5)

	if not flight.is_empty():
		var t: float = flight.seconds / FLIGHT_SECONDS
		for i in 12:
			overlay.draw_circle(_flight_point(t * i / 12.0), 2.0, Doodle.PENCIL)  # Pencil dots behind the paper.
		var radius := Ball.radius_for(flight.number) * lerpf(IN_HAND_SCALE, 1.0, t)
		Doodle.paper_ball(overlay, _flight_point(t), radius, flight.number, 99)

	for effect in effects:
		var t: float = effect.seconds / EFFECT_SECONDS
		Doodle.text(overlay, effect.words, effect.spot - Vector2(0, 50 * t), 34, Color(effect.color, 1.0 - t))

	if message != "":
		Doodle.sticky_note(overlay, Vector2(360, 600), 380, " ", 3)
		Doodle.text(overlay, message, Vector2(360, 570), 40, Doodle.INK)
		Doodle.text(overlay, message_hint, Vector2(360, 640), 26, Doodle.PENCIL)
