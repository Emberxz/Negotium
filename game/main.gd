extends Node2D
## One rough playable work week. Flick numbered paper into the bin, merge matching
## numbers, and meet each day's quota before the papers run out or the bin overflows.

# Tuning. These are starting guesses, meant to be changed after playing.
const DAYS := ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday"]
const DAILY_QUOTAS := [20, 30, 40, 50, 60]
const PAPERS_PER_DAY := 12
const NEW_PAPER_NUMBERS := [1, 1, 1, 2, 2, 4]  # Picked at random, so 1s are most common.
const THROW_POWER := 0.5  # Throw speed is the swipe speed times this.
const MAX_THROW_SPEED := 1500.0
const SECONDS_BETWEEN_PAPERS := 0.4
const SECONDS_TO_SETTLE := 3.0  # Wait after the last throw before the day ends.
const SECONDS_OVER_RIM_TO_OVERFLOW := 1.5

# Layout on the 1280 x 720 screen.
const THROW_SPOT := Vector2(220, 560)
const GRAB_DISTANCE := 80.0  # How close to the paper a swipe has to start.
const BIN_LEFT := 820.0
const BIN_RIGHT := 1100.0
const BIN_TOP := 380.0
const BIN_BOTTOM := 640.0
const WALL := 16.0
const OFF_THE_PAGE := 800.0

# Ballpoint colors.
const INK := Color("23408e")
const RED_PEN := Color("d2352b")
const PAPER := Color("fbfaf4")
const RULED_LINE := Color("c9dbf0")
const MARGIN_LINE := Color("eba3a3")

var day := 0
var day_id := 0  # Changes every new day, so timers left over from an old day do nothing.
var output := 0
var papers_left := 0
var next_number := 1
var waiting_ball: Ball  # The paper at the throw spot, waiting to be flicked.
var swiping := false
var swipe_start := Vector2.ZERO
var swipe_start_time := 0.0
var day_over := false
var run_over := false
var message := ""  # Shown in the middle of the page when a day ends.


func _ready() -> void:
	RenderingServer.set_default_clear_color(PAPER)
	_build_bin()
	start_day(0)


## Clears the bin and hands out a fresh stack of paper.
func start_day(index: int) -> void:
	day = index
	day_id += 1
	output = 0
	papers_left = PAPERS_PER_DAY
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
	ball.touched_twin.connect(_on_touched_twin.bind(ball))
	add_child(ball)
	return ball


## Lets go of the waiting paper at this speed, then deals the next one.
func throw(velocity: Vector2) -> void:
	if waiting_ball == null or day_over:
		return
	var this_day := day_id
	papers_left -= 1
	waiting_ball.freeze = false
	waiting_ball.linear_velocity = velocity.limit_length(MAX_THROW_SPEED)
	waiting_ball = null

	if papers_left > 0:
		await get_tree().create_timer(SECONDS_BETWEEN_PAPERS).timeout
		if day_id == this_day and not day_over:
			_deal_paper()
	else:
		await get_tree().create_timer(SECONDS_TO_SETTLE).timeout
		if day_id == this_day and not day_over:
			end_day()


## Checks the quota and says what happens next.
func end_day() -> void:
	day_over = true
	if output < DAILY_QUOTAS[day]:
		_lose("Missed the quota.")
	elif day == DAYS.size() - 1:
		run_over = true
		message = "You survived the week!  Tap to play again."
	else:
		message = "Quota met!  Tap to start %s." % DAYS[day + 1]


func _lose(reason: String) -> void:
	day_over = true
	run_over = true
	message = "%s  Tap to try again." % reason


func _deal_paper() -> void:
	waiting_ball = spawn_ball(next_number, THROW_SPOT)
	waiting_ball.freeze = true  # Holds still until it's thrown.
	next_number = NEW_PAPER_NUMBERS.pick_random()


func _on_touched_twin(other: Ball, ball: Ball) -> void:
	# Physics doesn't allow adding bodies during a contact callback, so merge a moment later.
	_merge.call_deferred(ball, other)


func _merge(a: Ball, b: Ball) -> void:
	if a.merged or b.merged:
		return
	a.merged = true
	b.merged = true
	var number := a.number * 2
	var ball := spawn_ball(number, (a.position + b.position) / 2.0)
	ball.linear_velocity = (a.linear_velocity + b.linear_velocity) / 2.0
	a.queue_free()
	b.queue_free()
	output += number  # Same rule as 2048: a merge scores the new number.


func _physics_process(delta: float) -> void:
	queue_redraw()
	if day_over:
		return
	for ball in get_balls():
		if ball.position.y > OFF_THE_PAGE:
			ball.queue_free()  # Missed the bin and fell off the page.
			continue
		ball.time_over_rim = ball.time_over_rim + delta if _resting_over_rim(ball) else 0.0
		if ball.time_over_rim > SECONDS_OVER_RIM_TO_OVERFLOW:
			_lose("The bin overflowed.")
			return


func _resting_over_rim(ball: Ball) -> bool:
	var inside_bin := ball.position.x > BIN_LEFT and ball.position.x < BIN_RIGHT
	var above_rim := ball.position.y - Ball.radius_for(ball.number) < BIN_TOP
	var resting := ball.linear_velocity.length() < 30.0
	return not ball.freeze and inside_bin and above_rim and resting


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		return
	var spot: Vector2 = make_input_local(event).position

	if day_over:
		if event.pressed:
			start_day(0 if run_over else day + 1)
	elif event.pressed and waiting_ball and spot.distance_to(THROW_SPOT) < GRAB_DISTANCE:
		swiping = true
		swipe_start = spot
		swipe_start_time = Time.get_ticks_msec() / 1000.0
	elif not event.pressed and swiping:
		swiping = false
		var seconds := maxf(Time.get_ticks_msec() / 1000.0 - swipe_start_time, 0.05)
		throw((spot - swipe_start) / seconds * THROW_POWER)


func _build_bin() -> void:
	var walls := StaticBody2D.new()
	add_child(walls)
	var height := BIN_BOTTOM - BIN_TOP
	_add_wall(walls, Vector2(BIN_LEFT - WALL / 2.0, BIN_TOP + height / 2.0), Vector2(WALL, height))
	_add_wall(walls, Vector2(BIN_RIGHT + WALL / 2.0, BIN_TOP + height / 2.0), Vector2(WALL, height))
	_add_wall(walls, Vector2((BIN_LEFT + BIN_RIGHT) / 2.0, BIN_BOTTOM + WALL / 2.0),
			Vector2(BIN_RIGHT - BIN_LEFT + WALL * 2.0, WALL))


func _add_wall(walls: StaticBody2D, center: Vector2, size: Vector2) -> void:
	var rectangle := RectangleShape2D.new()
	rectangle.size = size
	var shape := CollisionShape2D.new()
	shape.shape = rectangle
	shape.position = center
	walls.add_child(shape)


func _draw() -> void:
	# Notebook paper.
	for y in range(48, 720, 32):
		draw_line(Vector2(0, y), Vector2(1280, y), RULED_LINE, 1.0)
	draw_line(Vector2(80, 0), Vector2(80, 720), MARGIN_LINE, 1.0)

	# The bin, with a dashed red line marking where it overflows.
	draw_polyline(PackedVector2Array([Vector2(BIN_LEFT, BIN_TOP), Vector2(BIN_LEFT, BIN_BOTTOM),
			Vector2(BIN_RIGHT, BIN_BOTTOM), Vector2(BIN_RIGHT, BIN_TOP)]), INK, 3.0, true)
	draw_dashed_line(Vector2(BIN_LEFT, BIN_TOP), Vector2(BIN_RIGHT, BIN_TOP), RED_PEN, 1.5, 8.0)

	var font := ThemeDB.fallback_font
	var status := "%s    Output %d    Papers %d    Next %d" % [DAYS[day], output, papers_left, next_number]
	draw_string(font, Vector2(100, 40), status, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, INK)
	draw_string(font, Vector2(1000, 40), "Quota %d" % DAILY_QUOTAS[day], HORIZONTAL_ALIGNMENT_LEFT, -1, 26, RED_PEN)
	if message != "":
		draw_string(font, Vector2(0, 250), message, HORIZONTAL_ALIGNMENT_CENTER, 1280, 34, RED_PEN)
