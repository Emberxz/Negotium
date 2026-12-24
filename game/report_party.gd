class_name ReportParty
extends Node2D
## What the end-of-run report gets on top. A won month is a certificate: a border of yellow highlighter, rosettes, your new
## nameplate, falling confetti and two coworkers dancing. A lost run is one coworker slumping beside the
## box you'll be packing. The sheet itself stays still; only the confetti and dancers move.

const LEFT_FEET := Vector2(116, 1184)  # Either side of the New run button.
const RIGHT_FEET := Vector2(604, 1184)
const FIGURE_SCALE := 0.8
const STEP := 0.28  # Seconds between dance moves.
const CONFETTI := 60
const CONFETTI_EDGE := 88.0  # It falls down the two sides, clear of the writing.
const PARTY_SECONDS := 6.0  # Then the dancers hold a pose and nothing redraws.
const PLATE := Rect2(210, 168, 300, 46)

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
	dancers[1].pose("party" if won else "slump", "" if won or report.game.awards.earned_this_run.size() > 2 else "aw...")  # A third award's name needs the room.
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
		_draw_clip()
		_draw_box(Vector2(132, 1140))
		return
	var edge := RunReport.SHEET.grow(-17)  # The certificate's border: highlighter with a pen line on either side.
	var corners := [edge.position, Vector2(edge.end.x, edge.position.y), edge.end, Vector2(edge.position.x, edge.end.y)]
	for i in 4:
		Ink.swipe(self, corners[i], corners[(i + 1) % 4], Ink.YELLOW.darkened(0.04), 15.0, i)
	Ink.box(self, edge.grow(-10), Ink.BLUE, 2.2, 9)
	_draw_clip()
	for x in [156.0, 564.0]:  # Beside the nameplate, clear of the heading.
		Awards.ribbon(self, Vector2(x, 196), 25)
	var game := report.game
	var promoted := game.message.begins_with("Promoted")
	var title: String = Career.TITLES[mini(game.title + (1 if promoted else 0), Career.TITLES.size() - 1)]
	Ink.sheet(self, PLATE, Ink.YELLOW, 7, Ink.DARK, 3.2, 7.0)
	for x in [PLATE.position.x + 14, PLATE.end.x - 14]:
		Ink.dot(self, Vector2(x, PLATE.get_center().y), 3.4, Ink.DARK)
	var words := "You, " + title
	Ink.words(self, words, PLATE.get_center(), Doodle.fitting_size(words, 34, PLATE.size.x - 52), Ink.DARK, 3)


## The clipboard's clip, over the certificate's border.
func _draw_clip() -> void:
	Ink.picture(self, "board_clip", Vector2(360, RunReport.SHEET.position.y + 2))


## A cardboard box with your plant and mug in it.
func _draw_box(spot: Vector2) -> void:
	DeskDoodles.desk_item(self, "Houseplant", spot + Vector2(-18, -36), 76, 3)
	DeskDoodles.desk_item(self, "Coffee Mug", spot + Vector2(28, -24), 52, 1)
	Ink.picture(self, "packing_box", spot)


func _draw_confetti() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for i in CONFETTI:
		var x := rng.randf_range(14, CONFETTI_EDGE)
		var spot := Vector2(x if i % 2 else 720 - x, rng.randf_range(-1200, 0))
		var color: Color = Ink.RED.lightened(0.25) if i % 6 == 0 else Doodle.HIGHLIGHTERS[1 + i % 6]
		Ink.picture(confetti, "scrap_%d" % (i % 3), spot, 1.0, rng.randf() * TAU, color)
