class_name Ball
extends RigidBody2D
## A crumpled paper ball in the bin. Two balls with the same number merge.

var number := 1
var size := 0  # Drawn and pushed around as big as this number's ball. 0 means its own size.
var wild := false
var junk := false  # Paperwork Pileup's blank paper: no number, never merges.
var dot := false  # A tiny paper dot (Hole Punch, Confetti): merges only with dots and scores a tenth.
var glitter := false  # Glitter Paper: its merge adds Synergy for the day.
var blank := false  # A blank 1 (Senior Associate and up): merges like a 1 but scored nothing when it landed.
var gear := false  # AW's Gear: spins the balls it lands on around itself, then turns into a plain ball.
var gear_spin := 0.0  # How far the gear has turned, so its teeth turn too.  # A Wild Sticky Note: merges with any number.
var special := ""  # The special paper it came from, if that paper does something later, like "Receipt".
var approved := false  # Rubber Stamp: its next merge scores Game.APPROVED_TIMES as much.
var stamp_size := 1.0  # Bigger while the stamp is still coming down. Only the drawing.
var times := 1  # What the merge that made this ball was multiplied by, on top of the chain.
var merged := false  # Set once this ball is used in a merge, so it can't merge twice.
var look := 0  # What the ball looked like when it was last drawn.
var squash := 0.0  # Drawn this much wider and shorter while it springs back from a merge. Only the drawing.
var time_over_rim := 0.0  # How long the ball has been resting above the bin's rim.


const ROLL_STEP := 0.02  # A ball is drawn again once it has rolled this far, in radians.
const DOT_SCALE := 0.4  # A dot is this much the size of a normal ball with its number.


static func radius_for(ball_number: int) -> float:
	# Each doubling makes the ball a little bigger: 1 is 22 px, 2 is 27 px, 4 is 32 px.
	return 22.0 + 5.0 * log(ball_number) / log(2)


## How big this ball is.
func radius() -> float:
	return radius_for(size if size > 0 else number) * (DOT_SCALE if dot else 1.0)


func _ready() -> void:
	var circle := CircleShape2D.new()
	circle.radius = radius()
	var shape := CollisionShape2D.new()
	shape.shape = circle
	add_child(shape)

	var material := PhysicsMaterial.new()
	material.bounce = 0.3
	material.friction = 0.2  # Low enough that balls roll and slide into each other instead of sticking.
	physics_material_override = material
	mass = circle.radius * circle.radius / 400.0
	# Godot slows spinning balls a lot by default, which stops them on gentle slopes. Slow them less.
	angular_damp_mode = DAMP_MODE_REPLACE
	angular_damp = 0.2
	continuous_cd = CCD_MODE_CAST_SHAPE  # A fast ball checks its whole path, so it can't skip through a wall.


func _process(_delta: float) -> void:
	# Drawn again only when it rolled or changed, since every shape drawn costs a phone's browser new graphics buffers.
	var now := hash([snappedf(rotation, ROLL_STEP), wild, glitter, blank, gear, gear_spin, squash, special, approved, stamp_size])
	if now != look or wild:  # A wild ball's stripes keep turning.
		look = now
		queue_redraw()


func _draw() -> void:
	# Undo the ball's spin for the drawing, so the number stays upright, then spin only the creases.
	draw_set_transform(Vector2.ZERO, -rotation, Vector2(1.0 + squash, 1.0 - squash))
	if junk:
		Doodle.junk_ball(self, Vector2.ZERO, radius(), get_instance_id(), rotation)
		return
	if gear:
		Doodle.gear_teeth(self, Vector2.ZERO, radius(), gear_spin)
	Doodle.under_mark(self, Vector2.ZERO, radius(), special)
	Doodle.paper_ball(self, Vector2.ZERO, radius(), number, get_instance_id(), rotation, wild, glitter, stamp_size if approved or special == "Rubber Stamp" else 0.0)
	if blank:
		Doodle.fade(self, Vector2.ZERO, radius())
	Doodle.paper_mark(self, Vector2.ZERO, radius(), special)

