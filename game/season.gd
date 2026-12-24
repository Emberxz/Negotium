class_name Season
## Christmas doodles on the hallway and the notepad, from December 1 to 25 by the player's own calendar. They're only a
## look: nothing here changes the game or the save, and nothing moves or takes taps.
##
## Whether they're up is settled when a screen opens and each morning of a run, when everything is drawn again anyway, so
## an app left open past midnight never has half of them. To take Christmas out of the game for good, revert its commit.

const LAST_DAY := 25
const ART := "res://game/art/christmas.png"  # Baked by tools/bake_ink.gd -- christmas. Only loaded while it's up.
const SCALE := 1.6  # Its pixels per page pixel.
const SHEET := Rect2(0, 0, 480, 340)
# Each doodle's cell on the sheet, and where its middle is in there.
const CELLS := {
	lights = [Rect2(0, 0, 240, 46), Vector2(0, 2)],
	shelf_lights = [Rect2(0, 50, 480, 28), Vector2(10, 4)],
	wreath = [Rect2(0, 82, 150, 156), Vector2(75, 72)],
	plant = [Rect2(154, 82, 136, 120), Vector2(68, 28)],
	present = [Rect2(294, 82, 122, 118), Vector2(56, 104)],
	cane = [Rect2(424, 82, 52, 84), Vector2(28, 42)],
	flake = [Rect2(420, 170, 60, 60), Vector2(30, 30)],
	hat = [Rect2(154, 206, 124, 92), Vector2(56, 74)],
	tree = [Rect2(294, 206, 70, 90), Vector2(35, 42)],
}
const DOODLES := {doodle_noughts = "cane", doodle_box = "tree", doodle_star = "flake"}  # What each margin doodle turns into.
const CONFETTI := [Color("e8695f"), Color("5fc46a")]
const SNOW_STEPS := 48

static var on := false
static var pretend := {}  # A date for tests, as {month, day}. Empty means today.


## Whether Christmas is up on this date.
static func christmas(date: Dictionary) -> bool:
	return date.month == 12 and date.day <= LAST_DAY


## Puts the decorations up or takes them down. Call as a screen opens, before it draws. The screen holds the picture, so
## it goes when the screen does.
static func open(screen: Node) -> void:
	on = christmas(pretend if not pretend.is_empty() else Time.get_date_dict_from_system())
	screen.set_meta("christmas", load(ART) if on else null)


static func _put(canvas: CanvasItem, label: String, at: Vector2, size := 1.0) -> void:
	var cell: Rect2 = CELLS[label][0]
	canvas.draw_texture_rect_region(load(ART), Rect2(at - CELLS[label][1] * size, cell.size * size), Rect2(cell.position * SCALE, cell.size * SCALE))


## A string of lights from one side of the screen to the other, pinned up at this height.
static func lights(canvas: CanvasItem, y: float) -> void:
	if not on:
		return
	var wide: float = CELLS.lights[0].size.x
	var left := Page.bottom_left().x
	for i in range(floori(left / wide), ceili((Page.SIZE.x - left) / wide)):
		_put(canvas, "lights", Vector2(i * wide, y))


## Hung on the door, so it squashes with it.
static func door(canvas: CanvasItem) -> void:
	if on:
		_put(canvas, "wreath", Vector2(360, 878))


static func hallway(canvas: CanvasItem) -> void:
	if not on:
		return
	lights(canvas, Home.CEILING_Y + 2)
	_put(canvas, "hat", Vector2(626, 190), 0.95)  # On the clock.
	_put(canvas, "plant", Vector2(620, 836))
	_put(canvas, "present", Vector2(618, 1226))  # In front of where the mouse runs.


## A margin doodle's Christmas version. False if it stays as it is.
static func doodle(canvas: CanvasItem, label: String, at: Vector2) -> bool:
	if not on or not DOODLES.has(label):
		return false
	_put(canvas, DOODLES[label], at)
	return true


static func shelf(canvas: CanvasItem) -> void:
	if on:
		_put(canvas, "shelf_lights", Game.SHELF.position + Vector2(0, 22))


static func calendar(canvas: CanvasItem) -> void:
	if on:
		_put(canvas, "hat", Game.CALENDAR.position + Vector2(20, 5), 0.5)


## Snow along the front of the rim. It's correction fluid with a pen line round it, and it follows a bin whose sides move.
static func snow(canvas: CanvasItem, look: String, squeeze: float) -> void:
	if not on:
		return
	var half := 360.0 - Game.BIN_TOP_LEFT - squeeze
	var top := PackedVector2Array()
	var bottom := PackedVector2Array()
	for i in SNOW_STEPS + 1:
		var t := float(i) / SNOW_STEPS
		var spot := Vector2(360.0 - cos(PI * t) * half, Game.BIN_TOP + sin(PI * t) * Game.MOUTH_DEPTH)
		if look == "box":
			spot = Vector2(360.0 + (t * 2.0 - 1.0) * (half - 3.0), Game.BIN_TOP + 15.0)
		var ends := minf(1.0, sin(PI * t) * 5.0)
		top.append(spot - Vector2(0, 2.0 * ends))
		bottom.append(spot + Vector2(0, (8.0 + 3.5 * sin(t * 47.0) + 2.5 * sin(t * 29.0 + 1.0)) * ends))
	var under := bottom.slice(1, SNOW_STEPS)  # The two ends are the same points as the top's.
	under.reverse()
	canvas.draw_colored_polygon(top + under, Color.WHITE)
	Ink.stroke(canvas, bottom, Ink.BLUE, 2.4, 2)
	Ink.stroke(canvas, top, Ink.BLUE, 1.8, 3)
