class_name Home
extends Node2D
## The first screen: a hallway with your office door. Tap the door to clock in, the Hall of fame
## plaques on the left to see what you've found, or the box with the gear on the right for settings.

const GAME_SCENE := "res://game/main.tscn"
const FLOOR_Y := 990.0
const DOOR := Rect2(220, 250, 280, 740)
const DOOR_PICTURE := "res://game/art/door.png"
const DOOR_BOX := Rect2(180, 220, 370, 790)  # The part of the page that picture covers, as in tools/draw_hall.gd.
const CEILING_Y := 62.0
const CASING := 18.0
const GLASS := Rect2(250, 290, 220, 250)
const GLASS_PADDING := 18.0  # The lettering stays this far inside the window on each side.
const NAMEPLATE := Rect2(270, 562, 180, 52)
const CARD_HOOK := Vector2(408, 706)  # Where the time card hangs from the door handle.
const FLOOR_SIGN := Vector2(360, 178)
const FAT_SIZE := 37
const FAT_GAP := 5.0
const HALL_OF_FAME := Rect2(62, 290, 136, 500)  # The frames, and where a tap opens the collection.
const FUSE_BOX := Vector2(622, 520)
const FUSE_BOX_TAP := Rect2(540, 420, 170, 210)
const FLOOR_BIN := Vector2(128, 1096)  # The little bin on the floor, which opens the bin picker.
const FLOOR_BIN_TAP := Rect2(56, 1015, 160, 180)
const BIN_CARD := Vector2(280, 300)
const SQUASH_SECONDS := 0.18
const SQUASH := Vector2(0.06, -0.08)  # How much wider and shorter the door gets at the middle of its squash.
const SWIPE_DOWN := 60.0  # A swipe down the door this long also clocks in.
const TAP_SLOP := 20.0  # A press and release this close together is a tap.

const BACK_LINK := Rect2(66, 30, 240, 64)
const CLIPBOARD := Rect2(80, 120, 560, 1090)
const SWITCH_TOP := 262.0
const SWITCH_STEP := 140.0
const NEW_RUN := Rect2(226, 1156, 290, 66)  # Under "Week 2 Tue is waiting".
const FIRE_ALARM := Rect2(136, 790, 165, 198)
const CREDITS := Rect2(346, 790, 240, 270)
const CONFIRM := Rect2(130, 440, 460, 380)
const CONFIRM_YES := Rect2(160, 716, 180, 72)
const CONFIRM_NO := Rect2(370, 716, 180, 72)

const TAB_TOP := 206.0
const TAB_SIZE := Vector2(120, 56)
const GRID_TOP := 288.0
const GRID_LEFT := 62.0
const GRID_TALL := 980.0
const COLUMNS := 6  # How many cells of this size fit side by side.
const FEWEST_COLUMNS := 3
const CELL := Vector2(104, 108)  # Short enough for 9 rows of items.
const FRAME := 70.0  # Leaves room under it for a long name on two lines.
const ENTRY_CARD := 500.0  # How wide the card about something you've found is.

var door: Texture2D = load(DOOR_PICTURE)
var screen := "hallway"  # "hallway", "settings", "collection" or "bins".
var tab := "Items"  # The open tab in the collection.
var shown_entry := {}  # The collection entry whose description is open.
var confirming_reset := false
var clocking := -1.0  # Seconds since you tapped the door. Below 0 until then.
var press_spot := Vector2.ZERO
var back_to_run := Callable()  # Set when you stepped out of a run: clocking in goes back to it, not to a new one.


func _ready() -> void:
	RenderingServer.set_default_clear_color(Doodle.PAPER)
	Page.fit(get_viewport())
	Sounds.ensure(get_tree())


func _process(delta: float) -> void:
	if clocking >= 0.0:
		clocking += delta
		if clocking >= SQUASH_SECONDS:
			set_process(false)
			if back_to_run.is_valid():
				back_to_run.call()
			else:
				get_tree().change_scene_to_file(GAME_SCENE)
	if clocking >= 0.0 or (screen == "collection" and tab == "Items"):  # The rainbow on the wild ball turns.
		queue_redraw()  # Otherwise tap() draws again when something changes.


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
			if not _waiting_run().is_empty() and NEW_RUN.has_point(spot):
				clock_in()
				RunSave.wanted = false  # On to the job postings. The save stays until you clock in there.
			elif _door_area().has_point(spot):
				clock_in()
			elif HALL_OF_FAME.has_point(spot):
				screen = "collection"
			elif FUSE_BOX_TAP.has_point(spot):
				screen = "settings"
			elif FLOOR_BIN_TAP.has_point(spot):
				screen = "bins"
		"settings":
			_tap_settings(spot)
		"collection":
			_tap_collection(spot)
		"bins":
			_tap_bins(spot)
	Sounds.tap()  # After the tap, so switching Sound off is silent.
	queue_redraw()


## Squashes the door, then opens the game on the job title clipboard, or goes back to the run you stepped out of.
func clock_in() -> void:
	if clocking < 0.0:
		clocking = 0.0
		RunSave.wanted = true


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
		# An award you haven't earned still opens, to say how to earn it.
		if _cell_rect(i).has_point(spot) and (Collection.found(entries[i].id) or entries[i].kind == "Award"):
			shown_entry = entries[i]


func _tap_bins(spot: Vector2) -> void:
	if BACK_LINK.has_point(spot):
		screen = "hallway"
	for i in Bins.LIST.size():
		if _bin_card(i).has_point(spot) and Bins.earned() >= Bins.LIST[i].awards:
			Bins.choose(Bins.LIST[i].id)


func _bin_card(index: int) -> Rect2:
	return Rect2(Vector2(76 + (index % 2) * (BIN_CARD.x + 28), 230 + (index / 2) * (BIN_CARD.y + 32)), BIN_CARD)


## Every bin, with the one in use marked and locked ones saying how many awards they need.
func _draw_bins() -> void:
	Doodle.back_link(self, BACK_LINK, "hallway")
	var earned := Bins.earned()
	Ink.words(self, "Bins", Vector2(360, 128), 62, Ink.DARK, 7)
	Ink.words(self, "%d award%s earned" % [earned, "" if earned == 1 else "s"], Vector2(360, 186), 28, Ink.BLUE)
	var chosen := Bins.chosen()
	for i in Bins.LIST.size():
		var bin: Dictionary = Bins.LIST[i]
		var card := _bin_card(i)
		var open: bool = earned >= bin.awards
		var middle := card.get_center().x
		Ink.sheet(self, card, Color.WHITE, 90 + i, Ink.DARK if open else Ink.GRAPHITE, 3.4 if open else 2.4, 10.0 if open else 6.0)
		Bins.icon(self, bin.id, Vector2(middle, card.position.y + 112), 150)
		if not open:
			draw_rect(Rect2(card.position + Vector2(4, 4), Vector2(card.size.x - 8, 206)), Color(1, 1, 1, 0.7))
			Doodle.padlock(self, Vector2(middle, card.position.y + 116), 1.3)
		Ink.words(self, bin.name, Vector2(middle, card.position.y + 228), 34, Ink.DARK if open else Ink.GRAPHITE, 3 if open else 0)
		var note_at := Vector2(middle, card.position.y + 269)
		if bin.id == chosen:
			Ink.swipe(self, note_at - Vector2(58, 0), note_at + Vector2(58, -1), Ink.YELLOW, 34, i)
			Ink.words(self, "in use", note_at, 28, Ink.DARK, 2)
		else:
			Ink.words(self, "tap to use" if open else "at %d awards" % bin.awards, note_at, 26, Ink.BLUE if open else Ink.GRAPHITE)


## The door and its frame: a tap anywhere on it clocks in, not just on the small handle.
func _door_area() -> Rect2:
	return DOOR.grow_individual(CASING, CASING, CASING, 0)


func _switch_row(index: int) -> Rect2:
	return Rect2(120, SWITCH_TOP + index * SWITCH_STEP, 480, 104)


func _tab_rect(index: int) -> Rect2:
	return Rect2(Vector2(66 + index * (TAB_SIZE.x + 6), TAB_TOP), TAB_SIZE)


func _cell_rect(index: int) -> Rect2:
	var columns := _columns()
	var cell := CELL * COLUMNS / columns
	return Rect2(Vector2(GRID_LEFT, GRID_TOP) + Vector2(index % columns, index / columns) * cell, cell)


## As few frames in a row as still fit on the page, so a tab with only a few things shows them big.
func _columns() -> int:
	var columns := FEWEST_COLUMNS
	while ceilf(float(Collection.entries(tab).size()) / columns) * CELL.y * COLUMNS / columns > GRID_TALL:
		columns += 1
	return columns


func _draw() -> void:
	draw_rect(Page.BEYOND, Doodle.PAPER)  # Solid, so a paused run under the hallway doesn't show through.
	Doodle.notebook_page(self)
	match screen:
		"settings": _draw_settings()
		"collection": _draw_collection()
		"bins": _draw_bins()
		_: _draw_hallway()


# The hallway.

func _draw_hallway() -> void:
	_draw_walls()
	Ink.picture(self, "floor_sign", FLOOR_SIGN)
	var best: String = "best: " + Career.TITLES[Career.highest()]
	Ink.words(self, best, FLOOR_SIGN, Doodle.fitting_size(best, 32, 206), Ink.RED, 2)

	var k := sin(PI * clamp(clocking / SQUASH_SECONDS, 0.0, 1.0)) if clocking >= 0.0 else 0.0
	var squash := Vector2.ONE + SQUASH * k
	var pivot := Vector2(DOOR.get_center().x, FLOOR_Y)  # The door squashes down onto the floor.
	draw_set_transform(pivot - pivot * squash, 0.0, squash)
	_draw_door()
	draw_set_transform(Vector2.ZERO)
	Ink.picture(self, "doormat", Vector2(360, FLOOR_Y + 52))
	_draw_hall_of_fame()
	Ink.picture(self, "ceiling_lamp", Vector2(128, CEILING_Y + 110))
	Ink.picture(self, "fuse_box", FUSE_BOX)
	Ink.picture(self, "wall_clock", Vector2(622, 236))
	DeskDoodles.desk_item(self, "Houseplant", Vector2(620, 910), 190, 3)
	Bins.icon(self, Bins.chosen(), FLOOR_BIN, 104)
	Doodle.junk_ball(self, Vector2(206, 1144), 19, 9)
	Ink.words(self, "bins", FLOOR_BIN + Vector2(0, 80), 28, Ink.DARK, 1)
	var waiting := _waiting_run()
	if not waiting.is_empty():
		var day: int = waiting.day
		var words := "Week %d %s is waiting" % [day / Game.DAYS.size() + 1, Game.DAYS[day % Game.DAYS.size()].left(3)]
		Ink.shout(self, words, Vector2(NEW_RUN.get_center().x, NEW_RUN.position.y - 36), 32, Ink.RED, 3)
		Ink.button(self, NEW_RUN, "or start a new run", 29, Color.WHITE, 6)


## The saved run the door will carry on with, if any. Not while you're only stepping out of one.
func _waiting_run() -> Dictionary:
	return {} if back_to_run.is_valid() else RunSave.saved()


## The lines of the hallway: the ceiling, a baseboard, and floorboards running toward the door.
func _draw_walls() -> void:
	var left := Page.BEYOND.position.x
	var right := Page.BEYOND.end.x
	draw_rect(Rect2(left, FLOOR_Y, right - left, Page.BEYOND.end.y - FLOOR_Y), Doodle.PAPER)  # No ruled lines under the boards.
	var vanish := Vector2(360, 560)
	var bottom := Page.bottom_left().y + 4.0
	for i in range(-9, 10):
		var x := 360.0 + (i + 0.5) * 118.0
		var from := vanish.lerp(Vector2(x, 1280), (FLOOR_Y - vanish.y) / (1280 - vanish.y))
		var to := vanish.lerp(Vector2(x, 1280), (bottom - vanish.y) / (1280 - vanish.y))
		Ink.line(self, from, to, Color(Ink.BLUE, 0.6), 2.2, i + 20)
		if i % 2 == 0:  # The end of a board here and there.
			var at := from.lerp(to, 0.3 + 0.08 * absi(i % 5))
			var next := vanish.lerp(Vector2(x + 118.0, 1280), (at.y - vanish.y) / (1280 - vanish.y))
			Ink.line(self, at, next, Color(Ink.BLUE, 0.6), 2.0, i + 50)
	Ink.hatch(self, Rect2(left, FLOOR_Y - 20, right - left, 20), Color(Ink.BLUE, 0.35))
	Ink.line(self, Vector2(left, FLOOR_Y - 20), Vector2(right, FLOOR_Y - 20), Ink.BLUE, 2.6, 1)
	Ink.line(self, Vector2(left, FLOOR_Y), Vector2(right, FLOOR_Y), Ink.DARK, 4.0, 2)
	Ink.hatch(self, Rect2(left, CEILING_Y - 12, right - left, 12), Color(Ink.BLUE, 0.5))
	Ink.line(self, Vector2(left, CEILING_Y), Vector2(right, CEILING_Y), Ink.DARK, 3.4, 3)


func _draw_door() -> void:
	draw_texture_rect(door, DOOR_BOX, false)
	_gold_text("NEGOTIUM", GLASS.get_center() - Vector2(0, 20), Doodle.fitting_size("NEGOTIUM", 44, GLASS.size.x - GLASS_PADDING * 2,
			Doodle.title_font()))
	# The nameplate says who is going to work today, and the card on the handle is already punched for them.
	var plate_name: String = "You, " + Career.TITLES[Career.last_title()]
	Ink.fit_words(self, plate_name, NAMEPLATE.grow_individual(-18, -1, -18, -1), 32, 20, Ink.DARK, 2)
	Ink.picture(self, "time_card", CARD_HOOK, 1.0, 0.05)


## Notebook lettering: fat letters outlined in pen, leaning on a blue pen shadow and colored in with highlighter.
func _draw_fat_word(word: String, middle: Vector2) -> void:
	var left := middle.x - (Ink.width(word, FAT_SIZE) + FAT_GAP * (word.length() - 1)) / 2.0
	var spots := []
	for i in word.length():
		var wide := Ink.width(word[i], FAT_SIZE)
		spots.append(Vector2(left + wide / 2.0, middle.y + (2.5 if i % 2 else -2.5)))  # Letters bob, like nobody ruled a line.
		left += wide + FAT_GAP
	for i in word.length():
		Ink.words(self, word[i], spots[i] + Vector2(4, 4), FAT_SIZE, Ink.BLUE.lightened(0.35), 12)
	for i in word.length():
		Ink.words(self, word[i], spots[i], FAT_SIZE, Ink.DARK, 12)
	for i in word.length():
		Ink.words(self, word[i], spots[i], FAT_SIZE, Ink.YELLOW, 3)


## A few frames on the left wall. The last is still covered.
func _draw_hall_of_fame() -> void:
	var middle := HALL_OF_FAME.get_center().x
	_draw_fat_word("HALL", Vector2(middle, HALL_OF_FAME.position.y - 23))
	_draw_fat_word("FAME", Vector2(middle, HALL_OF_FAME.position.y + 40))
	Ink.words(self, "of", Vector2(middle, HALL_OF_FAME.position.y + 7), 23, Ink.RED, 2)
	for side in [-1.0, 1.0]:
		Ink.line(self, Vector2(middle + side * 20, HALL_OF_FAME.position.y + 11), Vector2(middle + side * 48, HALL_OF_FAME.position.y + 9), Ink.RED, 2.4, 3)
	for i in 4:
		var spot := Vector2(middle, HALL_OF_FAME.position.y + 112 + i * 112)
		Ink.picture(self, "wall_frame", spot)
		match i:
			0: DeskDoodles.desk_item(self, "Coffee Mug", spot, 66, 1)
			1: BossDoodles.face(self, "IT Outage", spot - Vector2(2, 3), 23)
			2: Doodle.paper_ball(self, spot, 28, 64, 4)
			3: Ink.words(self, "?", spot, 58, Ink.GRAPHITE, 2)


# Settings.

func _draw_settings() -> void:
	Doodle.clipboard(self, CLIPBOARD, "Building maintenance")
	for i in Settings.SWITCHES.size():
		var key: String = Settings.SWITCHES[i]
		var row := _switch_row(i)
		var middle := row.get_center().y
		var on := Settings.is_on(key)
		Ink.picture(self, "switch_on" if on else "switch_off", Vector2(row.position.x + 56, middle))
		Ink.write(self, Settings.LABELS[key], Vector2(row.position.x + 122, middle + 14), Doodle.fitting_size(Settings.LABELS[key], 40, 250), Ink.DARK, 2)
		var said := Vector2(row.end.x - 46, middle)
		if on:
			Ink.swipe(self, said - Vector2(38, 0), said + Vector2(38, -1), Ink.GREEN, 38, i)
		Ink.words(self, "on" if on else "off", said, 34, Ink.DARK if on else Ink.GRAPHITE, 2 if on else 0)

	# The fire alarm resets your save.
	Ink.picture(self, "fire_alarm", FIRE_ALARM.get_center(), 1.1)
	Ink.words(self, "erases your save", Vector2(FIRE_ALARM.get_center().x, FIRE_ALARM.end.y + 36), 25, Ink.RED, 1)
	Doodle.sticky(self, CREDITS)
	Ink.words(self, "Credits", Vector2(CREDITS.get_center().x, CREDITS.position.y + 34), 36, Ink.DARK, 3)
	Ink.fit_words(self, "Negotium, drawn in ballpoint. Made with Godot. Gear idea -AW", CREDITS.grow_individual(-12, -62, -12, -10), 29, 18, Ink.DARK)
	Doodle.back_link(self, BACK_LINK, "hallway")
	if confirming_reset:
		_draw_reset_confirm()


func _draw_reset_confirm() -> void:
	draw_rect(Page.BEYOND, Color(Doodle.PAPER, 0.75))
	Doodle.sticky(self, CONFIRM)
	var middle := CONFIRM.get_center().x
	Ink.words(self, "Are you sure?", Vector2(middle, CONFIRM.position.y + 80), 54, Ink.DARK, 5)
	Ink.fit_words(self, "This forgets your titles and finds.", Rect2(CONFIRM.position + Vector2(30, 130), Vector2(CONFIRM.size.x - 60, 100)), 34, 24, Ink.DARK, 1)
	Ink.sheet(self, CONFIRM_YES, Color.WHITE, 5, Ink.RED, 3.6, 8.0)
	Ink.words(self, "yes, reset", CONFIRM_YES.get_center(), 34, Ink.RED, 2)
	Ink.button(self, CONFIRM_NO, "cancel", 34, Color.WHITE, 8)


# The collection.

func _draw_collection() -> void:
	Doodle.back_link(self, BACK_LINK, "hallway")
	Ink.words(self, "Hall of fame", Vector2(360, 122), 58, Ink.DARK, 7)
	Ink.words(self, "%d of %d found" % [Collection.found_count(), Collection.total()], Vector2(360, 176), 27, Ink.BLUE)
	for i in Collection.TABS.size():
		var box := _tab_rect(i)
		var open: bool = Collection.TABS[i] == tab
		Ink.sheet(self, box, Color.WHITE, 80 + i, Ink.DARK if open else Ink.GRAPHITE, 3.4 if open else 2.0, 6.0 if open else 0.0)
		if open:
			Ink.color_in(self, box.grow(-3), Ink.YELLOW, 4)
		Ink.words(self, Collection.TABS[i], box.get_center(), 32, Ink.DARK if open else Ink.GRAPHITE, 3 if open else 0)

	var entries := Collection.entries(tab)
	for i in entries.size():
		_draw_frame(entries[i], _cell_rect(i), i)
	if not shown_entry.is_empty():
		_draw_entry_card(shown_entry)


## One picture frame: the thing's drawing if found, a padlock if locked, or a covered "?" for a secret award.
func _draw_frame(entry: Dictionary, cell: Rect2, seed: int) -> void:
	var k := cell.size.x / CELL.x
	var center := Vector2(cell.get_center().x, cell.position.y + FRAME * k / 2.0)
	var found := Collection.found(entry.id)
	Ink.picture(self, "found_frame" if found else "missing_frame", center, FRAME * k / 74.0)
	if found:
		_draw_entry_picture(entry, center, k, seed)
	elif entry.kind == "Perfect pair":  # One half drawn, to give you an idea.
		Ink.picture(self, "item " + entry.item.needs[0], center - Vector2(15, 0) * k, 0.4 * k, 0.0, Color(1, 1, 1, 0.55))
		Ink.words(self, "?", center + Vector2(21, 0) * k, int(40 * k), Ink.GRAPHITE, 2)
	elif entry.kind == "Award":
		Awards.ribbon(self, center, 21 * k, Color(1, 1, 1, 0.35))  # Faded until you earn it.
	elif entry.kind == "Secret award":
		Ink.words(self, "?", center, int(48 * k), Ink.GRAPHITE, 2)
	else:
		Doodle.padlock(self, center, 0.65 * k)
	var label: String = entry.name if found or entry.kind in ["Title", "Award"] else "???"
	Ink.label(self, label, Vector2(center.x, center.y + FRAME * k / 2.0 + 2), cell.size.x - 6, mini(28, int(18 * k)), 15, Ink.DARK if found else Ink.GRAPHITE, 1 if found else 0)


## What's drawn inside a found frame: the item's own doodle where it has one.
func _draw_entry_picture(entry: Dictionary, center: Vector2, k: float, seed: int) -> void:
	match entry.kind:
		"Desk item", "Memo", "Special paper", "Training", "Office upgrade": ItemArt.draw(self, entry.kind, entry.name, center, 62 * k, seed)
		"Boss": BossDoodles.face(self, entry.name, center - Vector2(0, 2) * k, 22 * k)
		"Perfect pair":
			for i in 2:
				DeskDoodles.desk_item(self, entry.item.needs[i], center + Vector2(-16 + 32 * i, 0) * k, 37 * k, seed + i)
		"Award", "Secret award": Awards.ribbon(self, center, 22 * k)
		"Title":
			var plate := Rect2(center - Vector2(28, 15) * k, Vector2(56, 30) * k)
			Ink.color_in(self, plate, Ink.YELLOW, 3)
			Ink.box(self, plate, Ink.DARK, 2.6, seed)
			Ink.words(self, entry.name.substr(0, 1), center, int(28 * k), Ink.DARK, 3)
		_: Doodle.sticky_note(self, center, 60, entry.name, seed)


## The index card for a found entry: its name, kind, and what it does.
func _draw_entry_card(entry: Dictionary) -> void:
	var size := 32
	var lines := Ink.wrapped(entry.about, ENTRY_CARD - 48, size)
	var card := Rect2(Vector2(360 - ENTRY_CARD / 2, 470), Vector2(ENTRY_CARD, 176 + lines.size() * size * Ink.LINE_GAP))
	var middle := card.get_center().x
	draw_rect(Page.BEYOND, Color(Doodle.PAPER, 0.6))
	Ink.sheet(self, card, Color.WHITE, 22, Ink.DARK, 3.4, 14.0)
	Ink.line(self, card.position + Vector2(4, 94), card.position + Vector2(card.size.x - 4, 94), Color(Ink.RED, 0.7), 2.4, 5)
	Ink.words(self, entry.name, Vector2(middle, card.position.y + 36), Doodle.fitting_size(entry.name, 42, card.size.x - 40), Ink.DARK, 4)
	Ink.words(self, entry.kind, Vector2(middle, card.position.y + 73), 24, Ink.BLUE)
	for i in lines.size():
		Ink.words(self, lines[i], Vector2(middle, card.position.y + 126 + i * size * Ink.LINE_GAP), size, Ink.DARK, 1)
	Ink.words(self, "tap to close", Vector2(middle, card.end.y - 26), 24, Ink.BLUE)


## Gold lettering with a darker edge, like paint on a glass door.
func _gold_text(words: String, center: Vector2, size: int) -> void:
	Doodle.text(self, words, center + Vector2(1.5, 2), size, Doodle.GOLD_EDGE, Doodle.title_font())
	Doodle.text(self, words, center, size, Doodle.GOLD, Doodle.title_font())
