class_name DayTurn
extends Node2D
## The turn of a day: yesterday's sheet tears off the desk calendar, flips and falls away, and the
## old balls drop out of the bin. It only moves pictures of what's already gone, so nothing waits for it.

const SECONDS := 0.6
const SWEEP_SECONDS := 0.4

var game: Game
var day := -1  # The day on the calendar now. Below 0 before the first one.
var age := 0.0
var sheet: Node2D  # Yesterday's sheet, while it falls.
var front: Node2D
var back: Node2D
var balls: Node2D  # Pictures of yesterday's balls, while they drop.


func _ready() -> void:
	game = get_parent()
	z_index = 2  # Over the bin's rim, so the falling sheet and balls pass in front.
	game.happened.connect(_on_happened)


func _on_happened(what: String, info: Dictionary) -> void:
	if what != "day_start":
		return
	clear()
	age = 0.0
	if day >= 0:
		_tear_off(day)
		_sweep()
	day = info.day


## Drops whatever is still falling.
func clear() -> void:
	for node in [sheet, balls]:
		if is_instance_valid(node):
			node.queue_free()
	sheet = null
	balls = null


func _tear_off(old_day: int) -> void:
	sheet = Node2D.new()  # Turns around the middle of its top edge, where it tore.
	sheet.position = Vector2(Game.CALENDAR.get_center().x, Game.CALENDAR.position.y)
	add_child(sheet)
	front = Node2D.new()
	front.draw.connect(_draw_front.bind(front, old_day))
	sheet.add_child(front)
	back = Node2D.new()
	back.visible = false
	back.draw.connect(_draw_blank.bind(back))
	sheet.add_child(back)


## Yesterday's balls are still here for this one frame, on their way out. Keep a picture of them.
func _sweep() -> void:
	var gone := []
	for child in game.get_children():
		if child is Ball and child.is_queued_for_deletion():
			gone.append({spot = child.position, radius = child.radius(), number = child.number, junk = child.junk,
					wild = child.wild, glitter = child.glitter, approved = child.approved, seed = child.get_instance_id()})
	if gone.is_empty():
		return
	balls = Node2D.new()
	balls.draw.connect(_draw_balls.bind(balls, gone))
	add_child(balls)


func _process(delta: float) -> void:
	if not is_instance_valid(sheet) and not is_instance_valid(balls):
		return
	age += delta
	if is_instance_valid(sheet):
		var t := minf(age / SECONDS, 1.0)
		sheet.position = Vector2(Game.CALENDAR.get_center().x + 50.0 * t, Game.CALENDAR.position.y + 380.0 * t * t)
		sheet.rotation = 0.6 * t
		var turn := cos(PI * clampf((t - 0.1) * 1.3, 0.0, 1.0) * 0.8)  # Past edge-on, you see its blank back.
		sheet.scale = Vector2(1.0, turn)
		front.visible = turn >= 0.0
		back.visible = turn < 0.0
		sheet.modulate.a = clampf((1.0 - t) / 0.45, 0.0, 1.0)
	if is_instance_valid(balls):
		var t := minf(age / SWEEP_SECONDS, 1.0)
		balls.position.y = 260.0 * t * t
		balls.modulate.a = 1.0 - t
	if age >= SECONDS:
		clear()


func _draw_blank(canvas: Node2D) -> void:
	Ink.sheet(canvas, Rect2(Vector2(-Game.CALENDAR.size.x / 2.0, 0), Game.CALENDAR.size), Color("f1eee2"), 5, Ink.BLUE, 2.6, 0.0)


func _draw_front(canvas: Node2D, old_day: int) -> void:
	game.draw_calendar_sheet(canvas, Vector2(0, Game.CALENDAR.size.y / 2.0), old_day)


func _draw_balls(canvas: Node2D, gone: Array) -> void:
	for ball in gone:
		if ball.junk:
			Doodle.junk_ball(canvas, ball.spot, ball.radius, ball.seed)
		else:
			Doodle.paper_ball(canvas, ball.spot, ball.radius, ball.number, ball.seed, 0.0, ball.wild, ball.glitter,
					1.0 if ball.approved else 0.0)
