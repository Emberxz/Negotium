class_name HallMouse
extends Node2D
## The computer mouse that gets dragged across the hallway floor like a small mouse, its cord behind it for a tail.
##
## It dashes from one side to the other with two short stops: once soon after the hallway opens, then now and then, or when
## you tap the end of its cord, which stays in view at the edge. Next time it runs back the other way. It's only drawn while
## it runs. It keeps to the back of the floor, above the doormat's writing and the bin.

const TITLE := "Computer Mouse"
const FIRST_WAIT := 1.4
const WAIT := 40.0
const CORD := 205.0
const PEEK := 38.0  # How much cord stays in view while it's away.
const BEYOND := 270.0  # How far the path goes on past each edge. Longer than the cord and the mouse.
const PULL_SECONDS := 0.25  # The cord slips out of view first, as the mouse turns round.
# When it is how far along: a dash, a stop, a dash, a stop and a last dash.
const MOVES := [[0.0, 0.0], [0.45, 0.3], [0.8, 0.3], [1.25, 0.62], [1.7, 0.62], [2.4, 1.0]]
const TAP := 56.0  # How close to the end of its cord a tap has to be.

var path := Curve2D.new()  # From past the left edge to past the right one.
var going := -1.0  # The way it last ran, 1 for right. It waits on that side.
var age := -1.0  # Seconds into this run. Below 0 while it's away.
var wait := FIRST_WAIT


func _ready() -> void:
	visible = false


## Call every frame. Out is whether you own it and the hallway is showing.
func update(delta: float, out: bool) -> void:
	if visible != out:
		visible = out
		_rest()  # A page opened over the hallway ends the run.
		wait = FIRST_WAIT
	if not out:
		return
	if age < 0.0:
		wait -= delta
		if wait < 0.0:
			run()
		return
	var pulling := age < PULL_SECONDS
	age += delta
	if pulling and age >= PULL_SECONDS:
		going = -going
	if age >= PULL_SECONDS + MOVES[-1][0]:
		_rest()
	queue_redraw()


func run() -> void:
	if age < 0.0:
		_lay_path()
		age = 0.0


func _rest() -> void:
	age = -1.0
	wait = WAIT
	_lay_path()
	queue_redraw()


## Runs it if this spot is the end of its cord.
func tap(spot: Vector2) -> void:
	if visible and spot.distance_to(_at(_head() - CORD)) < TAP:
		run()


## In from the right edge to the back of the floor, along the doorstep, and out on the left above the bin.
func _lay_path() -> void:
	var left := Page.bottom_left().x
	var right := 720.0 - left
	path.clear_points()
	path.add_point(Vector2(left - BEYOND, 1014))
	path.add_point(Vector2(left, 1012), Vector2(-60, 0), Vector2(60, 0))
	path.add_point(Vector2(230, 1003), Vector2(-60, 0), Vector2(60, 0))
	path.add_point(Vector2(480, 1004), Vector2(-70, 0), Vector2(70, 0))
	path.add_point(Vector2(right, 1096), Vector2(-90, -14), Vector2(60, 9))
	path.add_point(Vector2(right + BEYOND, 1130))


## The point this far along the way it's going.
func _at(along: float) -> Vector2:
	return path.sample_baked(along if going > 0.0 else path.get_baked_length() - along)


## How far along its nose is.
func _head() -> float:
	var away := path.get_baked_length() - BEYOND - PEEK + CORD  # The cord's end is still in view.
	if age < 0.0:
		return away
	if age < PULL_SECONDS:
		return away + (PEEK + 20.0) * age / PULL_SECONDS
	var now := age - PULL_SECONDS
	for i in range(1, MOVES.size()):
		if now <= MOVES[i][0]:
			var t := smoothstep(MOVES[i - 1][0], MOVES[i][0], now)
			return lerpf(BEYOND - 56.0, away, lerpf(MOVES[i - 1][1], MOVES[i][1], t))
	return away


func _draw() -> void:
	var head := _head()
	var cord := PackedVector2Array()
	for i in 33:
		var back := CORD * i / 32.0
		var spot := _at(head - back)
		var size := _size(spot)
		# It swings more toward its end, and lies where it was dragged.
		cord.append(spot + Vector2(0, (sin((head - back) * 0.055) * minf(back * 0.09, 8.0) - 3.0) * size))
	Ink.stroke(self, cord, Ink.DARK, 3.2 * _size(cord[-1]), 2)
	var end := cord[-1]
	var way := (end - cord[-3]).normalized()
	Ink.line(self, end - way * 2.0, end + way * 9.0, Ink.DARK, 8.0 * _size(end), 3)  # The plug.
	var nose := _at(head)
	var size := _size(nose)
	var slope := (_at(head + 8.0) - _at(head - 8.0)).angle_to(Vector2(going, 0))
	Ink.picture(self, "hall_mouse", nose - Vector2(0, 14.0 * size), size, -slope * 0.6, Color.WHITE, Vector2(going, 1.0))


## Smaller at the back of the hallway.
func _size(spot: Vector2) -> float:
	return remap(spot.y, 1000.0, 1100.0, 1.1, 1.6)
