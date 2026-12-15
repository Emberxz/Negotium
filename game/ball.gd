class_name Ball
extends RigidBody2D
## A crumpled paper ball with a number on it. Two balls with the same number merge.

signal touched_twin(other: Ball)

const INK := Color("23408e")
const FONT_SIZE := 20

var number := 1
var merged := false  # Set once this ball is used in a merge, so it can't merge twice.
var time_over_rim := 0.0  # How long the ball has been resting above the bin's rim.


static func radius_for(ball_number: int) -> float:
	# Each doubling makes the ball a little bigger: 1 is 16 px, 2 is 20 px, 4 is 24 px.
	return 16.0 + 4.0 * log(ball_number) / log(2)


func _ready() -> void:
	var circle := CircleShape2D.new()
	circle.radius = radius_for(number)
	var shape := CollisionShape2D.new()
	shape.shape = circle
	add_child(shape)

	var material := PhysicsMaterial.new()
	material.bounce = 0.1
	material.friction = 0.5
	physics_material_override = material
	mass = circle.radius * circle.radius / 400.0
	lock_rotation = true  # Keeps the number upright so it stays readable.

	contact_monitor = true
	max_contacts_reported = 4
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	# Both balls see the same touch, so only the one with the lower id reports it.
	if body is Ball and body.number == number and get_instance_id() < body.get_instance_id():
		touched_twin.emit(body)


func _draw() -> void:
	draw_arc(Vector2.ZERO, radius_for(number), 0.0, TAU, 32, INK, 2.0, true)
	var font := ThemeDB.fallback_font
	var text := str(number)
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x
	var baseline := (font.get_ascent(FONT_SIZE) - font.get_descent(FONT_SIZE)) / 2.0
	draw_string(font, Vector2(-width / 2.0, baseline), text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, INK)
