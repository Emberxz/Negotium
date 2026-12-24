class_name ReportParty
extends Node2D
## What the end-of-run report gets on top. A won month is a certificate: a gold border, rosettes, your new
## nameplate, falling confetti and two coworkers dancing. A lost run is one coworker slumping beside the
## box you'll be packing. The sheet itself stays still; only the confetti and dancers move.

const LEFT_FEET := Vector2(138, 1184)  # Either side of the New run button.
const RIGHT_FEET := Vector2(582, 1184)
const FIGURE_SCALE := 0.72
const STEP := 0.28  # Seconds between dance moves.
const CONFETTI := 60
const CONFETTI_EDGE := 88.0  # It falls down the two sides, clear of the writing.
const PARTY_SECONDS := 6.0  # Then the dancers hold a pose and nothing redraws.
const PLATE := Rect2(215, 183, 290, 38)

var report: RunReport
var won := false
var age := 0.0
var beat := -1
var dancers: Array = []
var confetti := Node2D.new()


func _ready() -> void:
	report = get_parent()
	confetti.draw.connect(_draw_confetti)
	for feet in [LEFT_FEET, RIGHT_FEET]:
		var figure := OfficeEvent.Figure.new()
		figure.position = feet
		figure.scale = Vector2.ONE * FIGURE_SCALE
		figure.pose("party", "")  # A figure needs a pose before it first draws.
		add_child(figure)
		dancers.append(figure)
	add_child(confetti)


func start(is_win: bool) -> void:
	won = is_win
	age = 0.0
	beat = -1
	set_process(true)
	dancers[0].visible = won
	dancers[1].scale.x = FIGURE_SCALE
	dancers[1].pose("party" if won else "slump", "" if won else "aw...")
	confetti.visible = won
	confetti.position = Vector2.ZERO
	queue_redraw()
	confetti.queue_redraw()


func _process(delta: float) -> void:
	if not won or not is_visible_in_tree():
		return
	age += delta
	if confetti.visible:
		confetti.position.y = age / PARTY_SECONDS * 2500.0  # Drawn once above the page, then slid down it.
		confetti.visible = age < PARTY_SECONDS
	if age >= PARTY_SECONDS:
		set_process(false)
		for dancer in dancers:
			dancer.clock = 0.0
			dancer.pose("party", "")
		return
	if int(age / STEP) != beat:
		beat = int(age / STEP)
		for i in 2:
			var up := (beat + i) % 2 == 0
			dancers[i].clock = 0.17 if up else 0.0  # Up in the air, or landed.
			dancers[i].scale.x = FIGURE_SCALE * (-1.0 if (beat / 2 + i) % 2 else 1.0)
			dancers[i].pose("party" if up else "cheer", "")


func _draw() -> void:
	if not won:
		_draw_box(Vector2(140, 1150))
		return
	for inset in [12.0, 22.0]:  # The certificate's gold border.
		draw_rect(RunReport.SHEET.grow(-inset), Doodle.GOLD if inset < 20 else Doodle.GOLD_EDGE, false, 7.0 if inset < 20 else 2.0)
	for x in [170.0, 550.0]:  # Beside the nameplate, clear of the heading.
		Awards.ribbon(self, Vector2(x, 193), 18)
	var game := report.game
	var promoted := game.message.begins_with("Promoted")
	var title: String = Career.TITLES[mini(game.title + (1 if promoted else 0), Career.TITLES.size() - 1)]
	draw_rect(Rect2(PLATE.position + Vector2(3, 4), PLATE.size), Doodle.SHADOW)
	draw_rect(PLATE, Doodle.GOLD)
	draw_rect(PLATE, Doodle.GOLD_EDGE, false, 2.5)
	for x in [PLATE.position.x + 12, PLATE.end.x - 12]:
		draw_circle(Vector2(x, PLATE.get_center().y), 3.0, Doodle.GOLD_EDGE)
	var words := "You  ·  " + title
	Doodle.text(self, words, PLATE.get_center(), Doodle.fitting_size(words, 25, PLATE.size.x - 44), Doodle.INK)


## A cardboard box with your plant and mug in it.
func _draw_box(spot: Vector2) -> void:
	DeskDoodles.desk_item(self, "Houseplant", spot + Vector2(-16, -30), 58, 3)
	DeskDoodles.desk_item(self, "Coffee Mug", spot + Vector2(22, -20), 40, 1)
	var box := PackedVector2Array([spot + Vector2(-46, -10), spot + Vector2(46, -10), spot + Vector2(40, 36), spot + Vector2(-40, 36)])
	draw_colored_polygon(box, Ink.ORANGE.lightened(0.5))
	for i in 4:
		Doodle.line(self, box[i], box[(i + 1) % 4], Doodle.INK, 2.5, 40 + i)
	Doodle.line(self, box[0], box[0] + Vector2(-16, -12), Doodle.INK, 2.5, 45)
	Doodle.line(self, box[1], box[1] + Vector2(16, -12), Doodle.INK, 2.5, 46)


func _draw_confetti() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for i in CONFETTI:
		var x := rng.randf_range(14, CONFETTI_EDGE)
		var spot := Vector2(x if i % 2 else 720 - x, rng.randf_range(-1200, 0))
		confetti.draw_set_transform(spot, rng.randf() * TAU)
		var color: Color = Doodle.RED_PEN if i % 6 == 0 else Doodle.HIGHLIGHTERS[1 + i % 6].darkened(0.1)
		confetti.draw_rect(Rect2(-5, -9, 10, 18), color)
