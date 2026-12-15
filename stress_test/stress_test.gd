extends Node2D
## Physics stress test: drops 40 balls into a bin and measures whether the
## pile settles or keeps shaking.
##
## Tap or click to drop an extra ball. "Restart" reruns the test, and the
## physics button switches between 60 and 120 physics updates per second.
## Run with `-- --auto` to test 60 and 120 updates per second, with and
## without sleeping, print the results, and quit. Sleeping freezes balls that
## stop moving; turning it off shows how the pile behaves while throws keep
## waking it up, which is the harder and more realistic case.
## Add `--screenshots` (needs a window, not --headless) to save a picture of
## each trial while balls drop, once they settle, and with its result, into
## test_screenshots/ in the project folder.

const BIN_CENTER := Vector2(360, 640)
const BIN_INNER_WIDTH := 360.0
const BIN_HEIGHT := 400.0
const WALL := 20.0
const BALL_COUNT := 40
const SPAWN_INTERVAL := 0.12
const SETTLE_TIME := 4.0
const MEASURE_TIME := 3.0
# A settled pile should average under 2 px/s, with no ball above 20 px/s.
const PASS_AVG_SPEED := 2.0
const PASS_MAX_SPEED := 20.0

const INK := Color("23408e")
const RED_PEN := Color("d2352b")
const PAPER := Color("fbfaf4")

var balls: Array[RigidBody2D] = []
var spawned := 0
var spawn_timer := 0.0
var phase := "spawning"
var phase_time := 0.0
var speed_sum := 0.0
var speed_samples := 0
var max_speed := 0.0
var results: Array[String] = []
var auto_mode := false
var auto_trials := [[60, true], [60, false], [120, false]]
var allow_sleep := true
var auto_index := 0
var rng := RandomNumberGenerator.new()
var ticks_button: Button
var screenshot_dir := ""
var shot_index := 0
const RESULT_HOLD := 1.5  # Seconds to show each result in auto mode.


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	auto_mode = "--auto" in args
	if "--screenshots" in args:
		screenshot_dir = ProjectSettings.globalize_path("res://test_screenshots")
		DirAccess.make_dir_recursive_absolute(screenshot_dir)
	RenderingServer.set_default_clear_color(PAPER)
	_build_bin()
	_build_buttons()
	if auto_mode:
		_apply_trial(0)
	_reset()


func _apply_trial(index: int) -> void:
	Engine.physics_ticks_per_second = auto_trials[index][0]
	allow_sleep = auto_trials[index][1]
	if ticks_button:
		_update_ticks_label()


func _build_bin() -> void:
	var body := StaticBody2D.new()
	add_child(body)
	var half := BIN_INNER_WIDTH / 2.0 + WALL / 2.0
	_add_wall(body, Vector2(BIN_CENTER.x - half, BIN_CENTER.y), Vector2(WALL, BIN_HEIGHT))
	_add_wall(body, Vector2(BIN_CENTER.x + half, BIN_CENTER.y), Vector2(WALL, BIN_HEIGHT))
	_add_wall(body, Vector2(BIN_CENTER.x, BIN_CENTER.y + BIN_HEIGHT / 2.0 + WALL / 2.0),
			Vector2(BIN_INNER_WIDTH + WALL * 2.0, WALL))


func _add_wall(body: StaticBody2D, pos: Vector2, size: Vector2) -> void:
	var rect := RectangleShape2D.new()
	rect.size = size
	var shape := CollisionShape2D.new()
	shape.shape = rect
	shape.position = pos
	body.add_child(shape)


func _build_buttons() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var restart := _make_button("Restart", Vector2(20, 1180))
	restart.pressed.connect(_reset)
	layer.add_child(restart)
	ticks_button = _make_button("", Vector2(220, 1180))
	ticks_button.pressed.connect(_toggle_ticks)
	layer.add_child(ticks_button)
	_update_ticks_label()
	if auto_mode:
		restart.disabled = true
		ticks_button.disabled = true


func _make_button(label: String, pos: Vector2) -> Button:
	var button := Button.new()
	button.text = label
	button.position = pos
	button.custom_minimum_size = Vector2(180, 64)
	button.add_theme_font_size_override("font_size", 24)
	return button


func _toggle_ticks() -> void:
	Engine.physics_ticks_per_second = 120 if Engine.physics_ticks_per_second == 60 else 60
	_update_ticks_label()
	_reset()


func _update_ticks_label() -> void:
	ticks_button.text = "Physics: %d/s" % Engine.physics_ticks_per_second


func _reset() -> void:
	for ball in balls:
		ball.queue_free()
	balls.clear()
	spawned = 0
	spawn_timer = 0.0
	speed_sum = 0.0
	speed_samples = 0
	max_speed = 0.0
	rng.seed = 1234  # Same balls in the same order every trial.
	_set_phase("spawning")


func _set_phase(new_phase: String) -> void:
	phase = new_phase
	phase_time = 0.0


func _spawn_ball(pos: Vector2) -> void:
	var radius := rng.randf_range(14.0, 30.0)
	var circle := CircleShape2D.new()
	circle.radius = radius
	var shape := CollisionShape2D.new()
	shape.shape = circle
	var material := PhysicsMaterial.new()
	material.bounce = 0.1
	material.friction = 0.5
	var ball := RigidBody2D.new()
	ball.add_child(shape)
	ball.physics_material_override = material
	ball.can_sleep = allow_sleep
	ball.mass = radius * radius / 400.0
	ball.position = pos
	ball.set_meta("radius", radius)
	add_child(ball)
	balls.append(ball)


func _physics_process(delta: float) -> void:
	phase_time += delta
	match phase:
		"spawning":
			spawn_timer -= delta
			if spawn_timer <= 0.0 and spawned < BALL_COUNT:
				spawn_timer = SPAWN_INTERVAL
				var x := BIN_CENTER.x + rng.randf_range(-BIN_INNER_WIDTH / 2.0 + 30.0, BIN_INNER_WIDTH / 2.0 - 30.0)
				_spawn_ball(Vector2(x, BIN_CENTER.y - BIN_HEIGHT / 2.0 - 60.0))
				spawned += 1
				if spawned == BALL_COUNT / 2:
					_capture("dropping")
			if spawned >= BALL_COUNT:
				_set_phase("settling")
		"settling":
			if phase_time >= SETTLE_TIME:
				_set_phase("measuring")
				_capture("settled")
		"measuring":
			for ball in balls:
				var speed := ball.linear_velocity.length()
				speed_sum += speed
				speed_samples += 1
				max_speed = maxf(max_speed, speed)
			if phase_time >= MEASURE_TIME:
				_finish_trial()
		"done":
			if auto_mode and phase_time >= RESULT_HOLD:
				_next_auto_trial()
	queue_redraw()


func _finish_trial() -> void:
	var avg := speed_sum / maxf(speed_samples, 1)
	var asleep := 0
	var escaped := 0
	var bottom := BIN_CENTER.y + BIN_HEIGHT / 2.0
	for ball in balls:
		if ball.sleeping:
			asleep += 1
		if ball.position.y > bottom + 40.0 or absf(ball.position.x - BIN_CENTER.x) > BIN_INNER_WIDTH / 2.0 + WALL:
			escaped += 1
	var passed := avg < PASS_AVG_SPEED and max_speed < PASS_MAX_SPEED and escaped == 0
	var line := "%d/s physics, sleep %s: avg %.2f px/s, max %.1f px/s, %d/%d asleep, %d escaped -> %s" % [
		Engine.physics_ticks_per_second, "on" if allow_sleep else "off", avg, max_speed, asleep, balls.size(), escaped,
		"PASS" if passed else "SHAKY"]
	results.append(line)
	print(line)
	_set_phase("done")
	_capture("result")


func _next_auto_trial() -> void:
	auto_index += 1
	if auto_index < auto_trials.size():
		_apply_trial(auto_index)
		_reset()
	else:
		get_tree().quit()


func _capture(label: String) -> void:
	if screenshot_dir == "":
		return
	shot_index += 1
	var path := screenshot_dir.path_join("%02d_%dhz_sleep-%s_%s.png" % [
		shot_index, Engine.physics_ticks_per_second, "on" if allow_sleep else "off", label])
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path)


func _unhandled_input(event: InputEvent) -> void:
	if auto_mode:
		return  # Clicks would add balls and spoil the measurement.
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_spawn_ball(make_input_local(event).position)


func _draw() -> void:
	var left := BIN_CENTER.x - BIN_INNER_WIDTH / 2.0
	var right := BIN_CENTER.x + BIN_INNER_WIDTH / 2.0
	var top := BIN_CENTER.y - BIN_HEIGHT / 2.0
	var bottom := BIN_CENTER.y + BIN_HEIGHT / 2.0
	draw_polyline(PackedVector2Array([Vector2(left, top), Vector2(left, bottom),
			Vector2(right, bottom), Vector2(right, top)]), INK, 3.0, true)
	for ball in balls:
		if is_instance_valid(ball):
			draw_arc(ball.position, ball.get_meta("radius"), 0.0, TAU, 32, INK, 2.0, true)
	var font := ThemeDB.fallback_font
	var status := "%s | %d/s physics | sleep %s | %d balls | %d fps" % [phase,
			Engine.physics_ticks_per_second, "on" if allow_sleep else "off", balls.size(),
			Engine.get_frames_per_second()]
	draw_string(font, Vector2(20, 40), status, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, INK)
	for i in results.size():
		draw_string(font, Vector2(20, 72 + i * 28), results[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 20, RED_PEN)
