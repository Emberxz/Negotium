class_name Ball
extends RigidBody2D
## A crumpled paper ball in the bin. Two balls with the same number merge.

var number := 1
var merged := false  # Set once this ball is used in a merge, so it can't merge twice.
var time_over_rim := 0.0  # How long the ball has been resting above the bin's rim.


static func radius_for(ball_number: int) -> float:
	# Each doubling makes the ball a little bigger: 1 is 22 px, 2 is 27 px, 4 is 32 px.
	return 22.0 + 5.0 * log(ball_number) / log(2)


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


func _draw() -> void:
	Doodle.paper_ball(self, Vector2.ZERO, radius_for(number), number, get_instance_id())
