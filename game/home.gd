class_name Home
extends Node2D
## The first screen: a hallway with your office door. Tap the door to clock in, the Hall of fame
## plaques on the left to see what you've found, or the thermostat on the right for settings.

const GAME_SCENE := "res://game/main.tscn"
const FLOOR_Y := 990.0
const DOOR := Rect2(220, 250, 280, 740)
const CASING := 18.0
const GLASS := Rect2(250, 290, 220, 250)
const GLASS_PADDING := 18.0  # The lettering stays this far inside the window on each side.
const NAMEPLATE := Rect2(285, 570, 150, 40)
const HANDLE := Vector2(462, 700)
const CLOCK_IN_SPOT := Vector2(392, 742)  # "clock in" in red pen, left of the handle so the handle stays clear.
const LOWER_PANEL := Rect2(250, 805, 220, 160)
const FLOOR_SIGN := Rect2(270, 160, 180, 52)
const HALL_OF_FAME := Rect2(66, 300, 150, 470)  # The plaques, and where a tap opens the collection.
const THERMOSTAT := Vector2(610, 520)
const THERMOSTAT_TAP := Rect2(540, 440, 150, 190)
const SQUASH_SECONDS := 0.18
const SQUASH := Vector2(0.06, -0.08)  # How much wider and shorter the door gets at the middle of its squash.
const SWIPE_DOWN := 60.0  # A swipe down the door this long also clocks in.
const TAP_SLOP := 20.0  # A press and release this close together is a tap.

const BACK_LINK := Rect2(70, 36, 220, 56)
const CLIPBOARD := Rect2(80, 120, 560, 1090)
const SWITCH_TOP := 300.0
const SWITCH_STEP := 105.0
const FIRE_ALARM := Rect2(160, 720, 140, 170)
const CREDITS := Vector2(480, 805)
const CONFIRM_YES := Rect2(180, 690, 170, 56)
const CONFIRM_NO := Rect2(370, 690, 170, 56)

const TAB_TOP := 225.0
const TAB_SIZE := Vector2(140, 48)
const GRID_TOP := 300.0
const GRID_LEFT := 64.0
const COLUMNS := 6
const CELL := Vector2(100, 124)
const FRAME := 88.0

const WOOD := Color("f4e8d2")
const WOOD_EDGE := Color("e6d2ae")
const WOOD_GRAIN := Color(0.55, 0.4, 0.2, 0.18)
const GLASS_TINT := Color("dfeaf0")
const MAT := Color("c9a77a")
const LOCKED_GRAY := Color("dcdad3")

var screen := "hallway"  # "hallway", "settings" or "collection".
var tab := "Items"  # The open tab in the collection.
var shown_entry := {}  # The collection entry whose description is open.
var confirming_reset := false
var clocking := -1.0  # Seconds since you tapped the door. Below 0 until then.
var press_spot := Vector2.ZERO

# Prototype: which look to draw for each part the user is picking. Once picked, the others get deleted.
var handle_look := "lever"  # "lever", "knob" or "pull".
var thermostat_look := "dial"  # "dial", "digital" or "gear".


func _ready() -> void:
	RenderingServer.set_default_clear_color(Doodle.PAPER)


func _process(delta: float) -> void:
	if clocking >= 0.0:
		clocking += delta
		if clocking >= SQUASH_SECONDS:
			set_process(false)
			get_tree().change_scene_to_file(GAME_SCENE)
	queue_redraw()  # The rainbow on the wild ball turns.


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		return
	var spot: Vector2 = make_input_local(event).position
	if event.pressed:
		press_spot = spot
	elif spot.distance_to(press_spot) < TAP_SLOP:
		tap(spot)
	elif screen == "hallway" and _door_area().has_point(press_spot) and spot.y - press_spot.y > SWIPE_DOWN:
		clock_in()  # Pulling the handle down.


## Does whatever is under this spot on the current screen.
func tap(spot: Vector2) -> void:
	match screen:
		"hallway":
			if _door_area().has_point(spot):
				clock_in()
			elif HALL_OF_FAME.has_point(spot):
				screen = "collection"
			elif THERMOSTAT_TAP.has_point(spot):
				screen = "settings"
		"settings":
			_tap_settings(spot)
		"collection":
			_tap_collection(spot)
	queue_redraw()


## Squashes the door, then opens the game on the job title clipboard.
func clock_in() -> void:
	if clocking < 0.0:
		clocking = 0.0


func _tap_settings(spot: Vector2) -> void:
	if confirming_reset:
		if CONFIRM_YES.has_point(spot):
			Settings.reset_save()
		confirming_reset = false  # Any other tap cancels.
		return
	if BACK_LINK.has_point(spot):
		screen = "hallway"
	elif FIRE_ALARM.has_point(spot):
		confirming_reset = true
	for i in Settings.SWITCHES.size():
		if _switch_row(i).has_point(spot):
			Settings.flip(Settings.SWITCHES[i])


func _tap_collection(spot: Vector2) -> void:
	if not shown_entry.is_empty():
		shown_entry = {}  # Any tap closes the description.
		return
	if BACK_LINK.has_point(spot):
		screen = "hallway"
	for i in Collection.TABS.size():
		if _tab_rect(i).has_point(spot):
			tab = Collection.TABS[i]
	var entries := Collection.entries(tab)
	for i in entries.size():
		if _cell_rect(i).has_point(spot) and Collection.found(entries[i].id):
			shown_entry = entries[i]


## The door and its frame: a tap anywhere on it clocks in, not just on the small handle.
func _door_area() -> Rect2:
	return DOOR.grow_individual(CASING, CASING, CASING, 0)


func _switch_row(index: int) -> Rect2:
	return Rect2(130, SWITCH_TOP + index * SWITCH_STEP, 460, 84)


func _tab_rect(index: int) -> Rect2:
	return Rect2(Vector2(70 + index * (TAB_SIZE.x + 10), TAB_TOP), TAB_SIZE)


func _cell_rect(index: int) -> Rect2:
	return Rect2(Vector2(GRID_LEFT + (index % COLUMNS) * (CELL.x + 4), GRID_TOP + (index / COLUMNS) * CELL.y), CELL)


func _draw() -> void:
	Doodle.notebook_page(self)
	match screen:
		"settings": _draw_settings()
		"collection": _draw_collection()
		_: _draw_hallway()


# The hallway.

func _draw_hallway() -> void:
	_draw_floor()
	_draw_floor_sign()
	var k := sin(PI * clamp(clocking / SQUASH_SECONDS, 0.0, 1.0)) if clocking >= 0.0 else 0.0
	var squash := Vector2.ONE + SQUASH * k
	var pivot := Vector2(DOOR.get_center().x, FLOOR_Y)  # The door squashes down onto the floor.
	draw_set_transform(pivot - pivot * squash, 0.0, squash)
	_draw_door()
	draw_set_transform(Vector2.ZERO)
	_draw_doormat()
	_draw_hall_of_fame()
	_draw_thermostat()
	DeskDoodles.desk_item(self, "Houseplant", Vector2(615, 925), 160, 3)
	Doodle.junk_ball(self, Vector2(140, 1090), 22, 9)


## Floorboards running toward the door, and a baseboard along the wall.
func _draw_floor() -> void:
	draw_rect(Rect2(0, FLOOR_Y, 720, 1280 - FLOOR_Y), WOOD)
	var vanish := Vector2(360, 600)
	for x in range(-300, 1100, 140):
		var bottom := Vector2(x, 1280)
		var top := bottom.lerp(vanish, (1280 - FLOOR_Y) / (1280 - vanish.y))
		draw_line(top, bottom, WOOD_GRAIN, 2.0, true)
	draw_rect(Rect2(0, FLOOR_Y - 16, 720, 16), Color.WHITE)
	Doodle.line(self, Vector2(0, FLOOR_Y - 16), Vector2(720, FLOOR_Y - 16), Doodle.INK, 2.0, 1)
	Doodle.line(self, Vector2(0, FLOOR_Y), Vector2(720, FLOOR_Y), Doodle.INK, 2.5, 2)


## The lit sign above the door showing your highest title, like an elevator's floor number.
func _draw_floor_sign() -> void:
	draw_rect(FLOOR_SIGN, Color(Doodle.INK, 0.9))
	_outline(FLOOR_SIGN, 3)
	var arrow := FLOOR_SIGN.position + Vector2(24, FLOOR_SIGN.size.y / 2)
	draw_colored_polygon(PackedVector2Array([arrow + Vector2(0, -10), arrow + Vector2(10, 8), arrow + Vector2(-10, 8)]), Doodle.GOLD)
	var words: String = "best: " + Career.TITLES[Career.highest()]
	var size := Doodle.fitting_size(words, 24, FLOOR_SIGN.size.x - 50)
	draw_string(Doodle.font(), arrow + Vector2(18, 9), words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Doodle.GOLD)


func _draw_door() -> void:
	var frame := _door_area()
	draw_rect(Rect2(frame.position + Vector2(5, 0), frame.size), Doodle.SHADOW)
	draw_rect(frame, WOOD_EDGE)
	_outline(frame, 4)
	draw_rect(DOOR, WOOD)
	for i in 5:  # Grain running down the door.
		var grain := PackedVector2Array()
		var x := DOOR.position.x + 20 + i * 60
		for y in range(int(DOOR.position.y) + 10, int(DOOR.end.y), 30):
			grain.append(Vector2(x + sin(y / 70.0 + i) * 5.0, y))
		draw_polyline(grain, WOOD_GRAIN, 2.0, true)
	_outline(DOOR, 8)

	# Frosted glass with the company lettered in gold.
	draw_rect(GLASS, GLASS_TINT)
	for i in 4:
		var start := GLASS.position + Vector2(20 + i * 55, GLASS.size.y - 10)
		draw_line(start, start + Vector2(60, -90), Color(1, 1, 1, 0.7), 4.0, true)
	_outline(GLASS, 12)
	_gold_text("NEGOTIUM", GLASS.get_center() - Vector2(0, 20), Doodle.fitting_size("NEGOTIUM", 44, GLASS.size.x - GLASS_PADDING * 2))

	# The brass nameplate with whoever is going to work today.
	draw_rect(NAMEPLATE, Doodle.GOLD)
	draw_rect(NAMEPLATE, Doodle.GOLD_EDGE, false, 2.0)
	for x in [NAMEPLATE.position.x + 8, NAMEPLATE.end.x - 8]:
		draw_circle(Vector2(x, NAMEPLATE.get_center().y), 2.5, Doodle.GOLD_EDGE)
	var plate_name: String = "You · " + Career.TITLES[Career.last_title()]
	Doodle.text(self, plate_name, NAMEPLATE.get_center(), Doodle.fitting_size(plate_name, 20, NAMEPLATE.size.x - 26), Doodle.INK)

	draw_rect(LOWER_PANEL, Color(WOOD_EDGE, 0.6))
	_outline(LOWER_PANEL, 16)
	_outline(LOWER_PANEL.grow(-10), 20)

	# The brass handle, and "clock in" in red pen beside it.
	_draw_handle()
	Doodle.text(self, "clock in", CLOCK_IN_SPOT, 28, Doodle.RED_PEN)
	draw_line(CLOCK_IN_SPOT + Vector2(-44, 18), CLOCK_IN_SPOT + Vector2(44, 18), Doodle.RED_PEN, 2.0, true)


## The brass handle and its keyhole, in the look being tried.
func _draw_handle() -> void:
	match handle_look:
		"knob":  # A round knob on a rose, with a small round keyhole plate under it.
			_brass_circle(HANDLE, 19, false)
			_brass_circle(HANDLE, 14, true)
			_brass_circle(HANDLE + Vector2(0, 42), 10, false)
			_keyhole(HANDLE + Vector2(0, 40), 0.8)
		"pull":  # A tall pull bar on two posts, with a keyhole plate below.
			var top := HANDLE + Vector2(0, -60)
			var bottom := HANDLE + Vector2(0, 40)
			for end in [top, bottom]:
				draw_rect(Rect2(end - Vector2(9, 5), Vector2(18, 10)), Doodle.GOLD_EDGE)
			draw_line(top, bottom, Doodle.GOLD_EDGE, 14.0, true)
			draw_line(top, bottom, Doodle.GOLD, 9.0, true)
			draw_line(top + Vector2(-2, 4), bottom + Vector2(-2, -4), Doodle.GOLD_SHINE, 2.5, true)
			_brass_plate(Rect2(HANDLE + Vector2(-9, 56), Vector2(18, 30)))
			_keyhole(HANDLE + Vector2(0, 66), 0.75)
		_:  # A lever on a tall back plate, with the keyhole in the plate under it.
			_brass_plate(Rect2(HANDLE + Vector2(-12, -30), Vector2(24, 96)))
			var pivot := HANDLE + Vector2(0, -8)
			var tip := pivot + Vector2(-54, 4)
			draw_line(pivot, tip, Doodle.GOLD_EDGE, 14.0, true)
			draw_line(pivot, tip, Doodle.GOLD, 9.0, true)
			draw_circle(tip, 7.0, Doodle.GOLD_EDGE)
			draw_circle(tip, 5.0, Doodle.GOLD)
			draw_line(pivot + Vector2(-4, -2), tip + Vector2(6, -2), Doodle.GOLD_SHINE, 2.0, true)
			_brass_circle(pivot, 10, true)
			_keyhole(HANDLE + Vector2(0, 40), 1.0)


## A brass circle with a darker rim. Domed ones get a shine, like a knob.
func _brass_circle(center: Vector2, radius: float, domed: bool) -> void:
	draw_circle(center + Vector2(1.5, 2.5), radius, Doodle.SHADOW)
	draw_circle(center, radius, Doodle.GOLD)
	if domed:
		draw_circle(center + Vector2(radius, radius) * 0.15, radius * 0.8, Color(Doodle.GOLD_EDGE, 0.35))
		draw_circle(center - Vector2(radius, radius) * 0.1, radius * 0.75, Doodle.GOLD)
		draw_circle(center - Vector2(radius, radius) * 0.35, radius * 0.22, Color(1, 1, 1, 0.8))
	draw_arc(center, radius, 0, TAU, 24, Doodle.GOLD_EDGE, 2.5, true)


## A flat brass plate with rounded corners and two screws.
func _brass_plate(box: Rect2) -> void:
	draw_rect(Rect2(box.position + Vector2(2, 3), box.size), Doodle.SHADOW)
	var corner := minf(8.0, box.size.x / 2.0)
	var points := PackedVector2Array()
	for i in 4:
		var middle: Vector2 = [box.position + Vector2(corner, corner), Vector2(box.end.x - corner, box.position.y + corner),
				box.end - Vector2(corner, corner), Vector2(box.position.x + corner, box.end.y - corner)][i]
		for step in 5:
			points.append(middle + Vector2.from_angle(PI + PI / 2 * (i + step / 4.0)) * corner)
	draw_colored_polygon(points, Doodle.GOLD)
	draw_line(box.position + Vector2(4, corner), Vector2(box.position.x + 4, box.end.y - corner), Doodle.GOLD_SHINE, 2.0)
	points.append(points[0])
	draw_polyline(points, Doodle.GOLD_EDGE, 2.0, true)
	if box.size.y > 60:
		for y in [box.position.y + 7, box.end.y - 7]:
			draw_circle(Vector2(box.get_center().x, y), 2.0, Doodle.GOLD_EDGE)


## A keyhole: a round top over a narrow tapered slot, cut dark into the brass.
func _keyhole(top: Vector2, size: float) -> void:
	draw_circle(top, 4.5 * size, Doodle.INK)
	draw_colored_polygon(PackedVector2Array([top + Vector2(-2, 2) * size, top + Vector2(2, 2) * size,
			top + Vector2(3.5, 13) * size, top + Vector2(-3.5, 13) * size]), Doodle.INK)


func _draw_doormat() -> void:
	var mat := PackedVector2Array([Vector2(250, FLOOR_Y + 12), Vector2(470, FLOOR_Y + 12), Vector2(505, FLOOR_Y + 72),
			Vector2(215, FLOOR_Y + 72)])
	DeskDoodles._shape(self, mat, MAT, 30)
	Doodle.text(self, "WELCOME BACK", Vector2(360, FLOOR_Y + 43), 22, Doodle.INK)


## A few plaques on the left wall. The last is still covered.
func _draw_hall_of_fame() -> void:
	Doodle.text(self, "Hall of fame", Vector2(HALL_OF_FAME.get_center().x, HALL_OF_FAME.position.y + 20), 24, Doodle.INK)
	for i in 4:
		var plaque := Rect2(HALL_OF_FAME.position.x + 22, HALL_OF_FAME.position.y + 55 + i * 100, 106, 80)
		draw_rect(Rect2(plaque.position + Vector2(3, 4), plaque.size), Doodle.SHADOW)
		if i == 3:
			draw_rect(plaque, LOCKED_GRAY)
			_outline(plaque, 40 + i)
			Doodle.text(self, "?", plaque.get_center(), 44, Doodle.PENCIL)
			continue
		draw_rect(plaque, WOOD_EDGE)
		_outline(plaque, 40 + i)
		var plate := Rect2(plaque.position + Vector2(16, 56), Vector2(74, 14))
		draw_rect(plate, Doodle.GOLD)
		draw_rect(plate, Doodle.GOLD_EDGE, false, 1.5)
		var picture := plaque.position + Vector2(plaque.size.x / 2, 28)
		match i:
			0: DeskDoodles.desk_item(self, "Coffee Mug", picture, 44, 1)
			1: Doodle.manager_face(self, picture - Vector2(0, 4), 13)
			2: Doodle.paper_ball(self, picture, 20, 64, 4)
	Doodle.text(self, "tap to look", Vector2(HALL_OF_FAME.get_center().x, HALL_OF_FAME.end.y - 10), 18, Doodle.PENCIL)


## The thermostat on the right wall, in the look being tried. It opens the settings.
func _draw_thermostat() -> void:
	match thermostat_look:
		"digital":  # A wall box with a green screen and two buttons.
			var box := Rect2(THERMOSTAT - Vector2(58, 46), Vector2(116, 92))
			_rounded_box(box, 14, Color("f3f1ea"))
			var screen := Rect2(box.position + Vector2(14, 12), Vector2(88, 42))
			_rounded_box(screen, 6, Color("d9edcb"))
			Doodle.text(self, "72°", screen.get_center() + Vector2(0, 2), 30, Doodle.INK)
			for i in 2:  # Up and down buttons.
				var button := box.position + Vector2(40 + i * 36, 72)
				draw_circle(button, 9, Color.WHITE)
				draw_arc(button, 9, 0, TAU, 16, Doodle.INK, 2.0, true)
				var flip := -1.0 if i == 0 else 1.0
				draw_colored_polygon(PackedVector2Array([button + Vector2(0, -4 * flip), button + Vector2(4, 3 * flip),
						button + Vector2(-4, 3 * flip)]), Doodle.INK)
		"gear":  # A round dial with a gear in the middle, so it plainly means settings.
			_thermostat_dial()
			Doodle.gear_teeth(self, THERMOSTAT, 17, 0.2)
			draw_circle(THERMOSTAT, 17, Color(Doodle.INK, 0.8))
			draw_circle(THERMOSTAT, 7, Color.WHITE)
		_:  # A round dial with the temperature big in the middle.
			_thermostat_dial()
			Doodle.text(self, "72°", THERMOSTAT + Vector2(2, 2), 30, Doodle.INK)
			Doodle.text(self, "heat", THERMOSTAT + Vector2(0, 26), 14, Doodle.PENCIL)
	Doodle.text(self, "settings", THERMOSTAT + Vector2(0, 80), 24, Doodle.PENCIL)


## A round metal dial: a gray ring, a white face, a scale of ticks, and a red marker on the ring.
func _thermostat_dial() -> void:
	draw_circle(THERMOSTAT + Vector2(3, 5), 54, Doodle.SHADOW)
	DeskDoodles._oval(self, THERMOSTAT, Vector2(54, 54), DeskDoodles.METAL, 50)
	DeskDoodles._oval(self, THERMOSTAT, Vector2(42, 42), Color.WHITE, 51, 2.0)
	draw_arc(THERMOSTAT + Vector2(-2, -2), 50, PI * 1.05, PI * 1.45, 10, Color(1, 1, 1, 0.9), 3.0, true)  # Shine on the ring.
	for i in 13:
		var out := Vector2.from_angle(PI * 0.75 + i * PI * 1.5 / 12)
		draw_line(THERMOSTAT + out * (34 if i % 3 else 30), THERMOSTAT + out * 39, Doodle.INK, 1.5 if i % 3 else 2.5)
	var marker := THERMOSTAT + Vector2.from_angle(-PI * 0.3) * 48
	draw_circle(marker, 5, Doodle.RED_PEN)


## A box with rounded corners, filled and outlined in pen.
func _rounded_box(box: Rect2, corner: float, fill: Color) -> void:
	draw_rect(Rect2(box.position + Vector2(3, 4), box.size), Doodle.SHADOW)
	var points := PackedVector2Array()
	var middles := [box.position + Vector2(corner, corner), Vector2(box.end.x - corner, box.position.y + corner),
			box.end - Vector2(corner, corner), Vector2(box.position.x + corner, box.end.y - corner)]
	for i in 4:
		for step in 5:
			points.append(middles[i] + Vector2.from_angle(PI + PI / 2 * (i + step / 4.0)) * corner)
	draw_colored_polygon(points, fill)
	points.append(points[0])
	draw_polyline(points, Doodle.INK, 2.5, true)


# Settings.

func _draw_settings() -> void:
	_draw_clipboard("Building maintenance")
	Doodle.text(self, "tap a switch to flip it", Vector2(360, 248), 20, Doodle.PENCIL)
	for i in Settings.SWITCHES.size():
		var key: String = Settings.SWITCHES[i]
		var row := _switch_row(i)
		var on := Settings.is_on(key)
		var plate := Rect2(row.position + Vector2(20, 0), Vector2(56, 84))
		draw_rect(plate, Color.WHITE)
		_outline(plate, 60 + i)
		for y in [8.0, 76.0]:
			draw_circle(plate.position + Vector2(28, y), 2.5, Doodle.INK)
		var toggle := Rect2(plate.position + Vector2(16, 16 if on else 42), Vector2(24, 26))
		draw_rect(Rect2(toggle.position + Vector2(2, 3), toggle.size), Doodle.SHADOW)
		draw_rect(toggle, Doodle.HIGHLIGHTERS[1] if on else LOCKED_GRAY)
		draw_rect(toggle, Doodle.INK, false, 2.0)
		draw_string(Doodle.font(), row.position + Vector2(110, 52), Settings.LABELS[key], HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Doodle.INK)
		Doodle.text(self, "on" if on else "off", row.position + Vector2(410, 42), 28, Doodle.INK if on else Doodle.PENCIL)
	var note_y := SWITCH_TOP + Settings.SWITCHES.size() * SWITCH_STEP + 30
	draw_multiline_string(Doodle.font(), Vector2(130, note_y), "Saved for later: the game has no sound or vibration yet.",
			HORIZONTAL_ALIGNMENT_CENTER, 460, 18, -1, Doodle.PENCIL)

	# The red fire alarm pull station that resets your save.
	draw_rect(Rect2(FIRE_ALARM.position + Vector2(4, 5), FIRE_ALARM.size), Doodle.SHADOW)
	draw_rect(FIRE_ALARM, Doodle.RED_PEN)
	_outline(FIRE_ALARM, 70)
	Doodle.text(self, "RESET", FIRE_ALARM.position + Vector2(FIRE_ALARM.size.x / 2, 30), 26, Color.WHITE)
	var handle := Rect2(FIRE_ALARM.position + Vector2(25, 62), Vector2(FIRE_ALARM.size.x - 50, 44))
	draw_rect(handle, Color.WHITE)
	_outline(handle, 71)
	Doodle.text(self, "PULL", handle.get_center(), 24, Doodle.RED_PEN)
	Doodle.text(self, "reset save", FIRE_ALARM.position + Vector2(FIRE_ALARM.size.x / 2, FIRE_ALARM.size.y + 24), 22, Doodle.PENCIL)

	Doodle.sticky_note(self, CREDITS, 210, "Credits Negotium, drawn in ballpoint. Made with Godot. Gear idea -AW", 5)
	Doodle.back_link(self, BACK_LINK, "hallway")
	if confirming_reset:
		_draw_reset_confirm()


func _draw_reset_confirm() -> void:
	draw_rect(Rect2(0, 0, 720, 1280), Color(Doodle.PAPER, 0.7))
	Doodle.sticky_note(self, Vector2(360, 640), 420, " ", 8)
	Doodle.text(self, "Are you sure?", Vector2(360, 560), 40, Doodle.INK)
	Doodle.text(self, "This forgets your titles and finds.", Vector2(360, 615), 22, Doodle.PENCIL)
	draw_rect(CONFIRM_YES, Color.WHITE)
	draw_rect(CONFIRM_YES, Doodle.RED_PEN, false, 3.0)
	Doodle.text(self, "yes, reset", CONFIRM_YES.get_center(), 26, Doodle.RED_PEN)
	draw_rect(CONFIRM_NO, Color.WHITE)
	draw_rect(CONFIRM_NO, Doodle.INK, false, 2.0)
	Doodle.text(self, "cancel", CONFIRM_NO.get_center(), 26, Doodle.INK)


# The collection.

func _draw_collection() -> void:
	Doodle.back_link(self, BACK_LINK, "hallway")
	Doodle.text(self, "Hall of fame", Vector2(360, 140), 44, Doodle.INK)
	Doodle.text(self, "%d of %d found" % [Collection.found_count(), Collection.total()], Vector2(360, 190), 22, Doodle.PENCIL)
	for i in Collection.TABS.size():
		var box := _tab_rect(i)
		var open: bool = Collection.TABS[i] == tab
		draw_rect(box, Color.WHITE if open else LOCKED_GRAY)
		_outline(box, 80 + i)
		Doodle.text(self, Collection.TABS[i], box.get_center(), 24, Doodle.INK if open else Doodle.PENCIL)
		if open:
			draw_line(box.position + Vector2(16, box.size.y - 8), box.end - Vector2(16, 8), Doodle.RED_PEN, 3.0)

	var entries := Collection.entries(tab)
	for i in entries.size():
		_draw_frame(entries[i], _cell_rect(i), i)
	if not shown_entry.is_empty():
		_draw_entry_card(shown_entry)


## One picture frame: the thing's drawing if found, a padlock if locked, or a covered "?" for a secret.
func _draw_frame(entry: Dictionary, cell: Rect2, seed: int) -> void:
	var frame := Rect2(cell.position + Vector2((cell.size.x - FRAME) / 2, 0), Vector2(FRAME, FRAME))
	var found := Collection.found(entry.id)
	draw_rect(Rect2(frame.position + Vector2(3, 4), frame.size), Doodle.SHADOW)
	draw_rect(frame, WOOD_EDGE)
	var inside := frame.grow(-8)
	draw_rect(inside, Color.WHITE if found else LOCKED_GRAY)
	_outline(frame, seed)
	_outline(inside, seed + 100)
	var center := inside.get_center()
	if found:
		_draw_entry_picture(entry, center, seed)
	elif entry.kind == "Secret":
		Doodle.text(self, "?", center, 44, Doodle.PENCIL)
	else:  # A padlock.
		draw_arc(center + Vector2(0, -6), 10, PI, TAU, 10, Doodle.PENCIL, 3.0, true)
		draw_rect(Rect2(center + Vector2(-14, -6), Vector2(28, 22)), Doodle.PENCIL)
	var label: String = entry.name if found or entry.kind == "Title" else "???"
	Doodle.text(self, label, Vector2(cell.get_center().x, frame.end.y + 16), Doodle.fitting_size(label, 15, cell.size.x - 6),
			Doodle.INK if found else Doodle.PENCIL)


## What's drawn inside a found frame: the item's own doodle where it has one.
func _draw_entry_picture(entry: Dictionary, center: Vector2, seed: int) -> void:
	match entry.kind:
		"Desk item": DeskDoodles.desk_item(self, entry.name, center, 64, seed)
		"Memo": DeskDoodles.memo(self, center, 58, entry.name, seed)
		"Boss": Doodle.manager_face(self, center - Vector2(0, 8), 20)
		"Special paper": _draw_special_paper(entry.name, center)
		"Training":  # A certificate with a red seal.
			draw_rect(Rect2(center - Vector2(28, 20), Vector2(56, 40)), Color.WHITE)
			_outline(Rect2(center - Vector2(28, 20), Vector2(56, 40)), seed)
			for y in [-10.0, -2.0, 6.0]:
				draw_line(center + Vector2(-18, y), center + Vector2(10, y), Color(Doodle.INK, 0.5), 1.5)
			draw_circle(center + Vector2(18, 12), 7, Doodle.RED_PEN)
		"Title":
			var plate := Rect2(center - Vector2(32, 12), Vector2(64, 24))
			draw_rect(plate, Doodle.GOLD)
			draw_rect(plate, Doodle.GOLD_EDGE, false, 1.5)
			Doodle.text(self, entry.name.substr(0, 1), center, 20, Doodle.INK)
		_: Doodle.sticky_note(self, center, 60, entry.name, seed)


func _draw_special_paper(title: String, center: Vector2) -> void:
	match title:
		"Paper Airplane": Doodle.paper_airplane(self, center, 26, 2)
		"Wild Sticky Note": Doodle.paper_ball(self, center, 26, 1, 5, 0.0, true)
		"Glitter Paper": Doodle.paper_ball(self, center, 26, 2, 5, 0.0, false, true)
		"Gear":
			Doodle.paper_ball(self, center, 22, 8, 5)
			Doodle.gear_teeth(self, center, 22, 0.0)
		"Confetti": Doodle.confetti_ball(self, center, 26, 5)
		"Envelope of 1s": Doodle.envelope(self, center, 60)
		_: Doodle.paper_ball(self, center, 26, 2, 5)


## The index card for a found entry: its name, kind, and what it does.
func _draw_entry_card(entry: Dictionary) -> void:
	var font := Doodle.font()
	var about_height := font.get_multiline_string_size(entry.about, HORIZONTAL_ALIGNMENT_CENTER, 400, 22).y
	var card := Rect2(Vector2(140, 500), Vector2(440, 140 + about_height))
	draw_rect(Rect2(card.position + Vector2(4, 5), card.size), Doodle.SHADOW)
	draw_rect(card, Color.WHITE)
	draw_rect(card, Doodle.INK, false, 2.0)
	draw_line(card.position + Vector2(0, 74), card.position + Vector2(card.size.x, 74), Doodle.MARGIN_LINE, 2.0)
	Doodle.text(self, entry.name, card.position + Vector2(card.size.x / 2, 26), 30, Doodle.INK)
	Doodle.text(self, entry.kind, card.position + Vector2(card.size.x / 2, 58), 18, Doodle.PENCIL)
	draw_multiline_string(font, card.position + Vector2(20, 104), entry.about, HORIZONTAL_ALIGNMENT_CENTER, 400, 22, -1, Doodle.INK)
	Doodle.text(self, "tap to close", card.position + Vector2(card.size.x / 2, card.size.y - 18), 18, Doodle.PENCIL)


# Shared bits.

## A clipboard filling most of the screen, with a heading at the top.
func _draw_clipboard(heading: String) -> void:
	draw_rect(Rect2(CLIPBOARD.position + Vector2(6, 8), CLIPBOARD.size), Doodle.SHADOW)
	draw_rect(CLIPBOARD, Color("d9b98c"))
	draw_rect(CLIPBOARD.grow(-20), Color.WHITE)
	var clip := Rect2(CLIPBOARD.get_center().x - 80, CLIPBOARD.position.y - 18, 160, 50)
	draw_rect(clip, Color("9aa3b5"))
	draw_rect(clip, Doodle.INK, false, 2.0)
	Doodle.text(self, heading, Vector2(360, 200), 36, Doodle.INK)


## Gold lettering with a darker edge, like paint on a glass door.
func _gold_text(words: String, center: Vector2, size: int) -> void:
	Doodle.text(self, words, center + Vector2(1.5, 2), size, Doodle.GOLD_EDGE)
	Doodle.text(self, words, center, size, Doodle.GOLD)


## A wobbly pen outline around a box.
func _outline(box: Rect2, seed: int) -> void:
	var corners := [box.position, Vector2(box.end.x, box.position.y), box.end, Vector2(box.position.x, box.end.y)]
	for i in 4:
		Doodle.line(self, corners[i], corners[(i + 1) % 4], Doodle.INK, 2.5, seed * 4 + i)
