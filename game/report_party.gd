class_name ReportParty
extends Node2D
## What the end-of-run report gets on top. A won month is a certificate: a border of yellow highlighter, rosettes, your new
## nameplate and falling confetti, with a trophy and a potted plant either side of the button. A lost run is the box you'll be
## packing and the papers you leave behind. Only the confetti moves.

const CONFETTI := 60
const CONFETTI_EDGE := 88.0  # It falls down the two sides, clear of the writing.
const PARTY_SECONDS := 6.0  # Then the confetti has landed and nothing moves.
const PLATE := Rect2(210, 168, 300, 46)

var report: RunReport
var won := false
var age := 0.0
var confetti := Node2D.new()


func _ready() -> void:
	report = get_parent()
	confetti.draw.connect(_draw_confetti)
	add_child(confetti)


func start(is_win: bool) -> void:
	won = is_win
	age = 0.0
	set_process(true)
	confetti.visible = won
	confetti.position = Vector2.ZERO
	queue_redraw()
	confetti.queue_redraw()


func _process(delta: float) -> void:
	if not won or not is_visible_in_tree():
		return
	age += delta
	confetti.position.y = age / PARTY_SECONDS * 2500.0  # Drawn once above the page, then slid down it.
	if age >= PARTY_SECONDS:
		confetti.visible = false
		set_process(false)


func _draw() -> void:
	if not won:
		_draw_clip()
		_draw_box(Vector2(132, 1140))
		for i in 3:  # Crumpled drafts on the floor.
			Doodle.junk_ball(self, [Vector2(572, 1160), Vector2(620, 1156), Vector2(597, 1122)][i], [21.0, 26.0, 20.0][i], 3 + i)
		return
	var edge := RunReport.SHEET.grow(-17)  # The certificate's border: highlighter with a pen line on either side.
	var corners := [edge.position, Vector2(edge.end.x, edge.position.y), edge.end, Vector2(edge.position.x, edge.end.y)]
	for i in 4:
		Ink.swipe(self, corners[i], corners[(i + 1) % 4], Ink.YELLOW.darkened(0.04), 15.0, i)
	Ink.box(self, edge.grow(-10), Ink.BLUE, 2.2, 9)
	_draw_clip()
	for x in [156.0, 564.0]:  # Beside the nameplate, clear of the heading.
		Awards.ribbon(self, Vector2(x, 196), 25)
	DeskDoodles.desk_item(self, "Trophy", Vector2(120, 1124), 100, 2)
	DeskDoodles.desk_item(self, "Houseplant", Vector2(600, 1124), 100, 3)
	var game := report.game
	var promoted := game.message.begins_with("Promoted")
	var title: String = Career.TITLES[mini(game.title + (1 if promoted else 0), Career.TITLES.size() - 1)]
	Ink.sheet(self, PLATE, Ink.YELLOW, 7, Ink.DARK, 3.2, 7.0)
	for x in [PLATE.position.x + 14, PLATE.end.x - 14]:
		Ink.dot(self, Vector2(x, PLATE.get_center().y), 3.4, Ink.DARK)
	var words := "You, the owner" if game.message == "The company is yours!" else "You, " + title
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
		color = Season.CONFETTI[i / 2 % 2] if Season.on else color
		Ink.picture(confetti, "scrap_%d" % (i % 3), spot, 1.0, rng.randf() * TAU, color)
