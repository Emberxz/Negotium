class_name InterOfficeMail
extends Node2D
## The moment you unlock something. An award with an item behind it (see Item.goal) puts that item in the mail: once the
## day is over an old envelope drops onto the page, addressed to you. Tap it, and the item slides out. From then on it can
## turn up in every run. If it can go in tonight's drawer it's there from the start, under a ??? until you open the envelope.
##
## An envelope every other night at most, and none on a run's first, so a new player's awards don't all interrupt them in
## week 1. The rest wait their turn, and a finished run always brings one. An item only counts as found once its envelope
## has been opened, so closing the app never loses one, and awards earned before an item existed still bring it.

const WAIT := 0.55  # The drawer slides open first, so you see the day was a success.
const REPORT_WAIT := 1.7  # The report fills in first.
const WIN_WAIT := 4.0  # And a won month gets its party.
const DROP_SECONDS := 0.35
const OPEN_SECONDS := 0.45
const ENVELOPE := Vector2(360, 610)
const OPENED := Vector2(360, 1300)  # Where the envelope slides to as it fades out.
const PICTURE := Vector2(360, 440)
const PICTURE_SIZE := 190.0
const NICE := Rect2(240, 836, 240, 76)

var game: Game
var item: Item = null  # What's in the envelope on screen, or null.
var due := -1.0  # Seconds until today's envelope drops. Below 0 when there's none.
var age := 0.0  # Seconds since it dropped, or since it was opened.
var opened := false
var last_night := -1  # The last day of this run that brought an envelope.
var where := ""  # Where the opened item went.
var mystery: Item = null  # The offer in the drawer that shows as ???, until its envelope is opened.
var envelope := Node2D.new()  # Drawn once and moved.
var prize := Node2D.new()


func _ready() -> void:
	game = get_parent()
	z_index = 2
	visible = false
	prize.draw.connect(_draw_prize)
	envelope.draw.connect(_draw_envelope)
	add_child(prize)
	add_child(envelope)  # Over the prize, which slides out from behind it.
	game.happened.connect(_on_happened)


func _on_happened(what: String, info: Dictionary) -> void:
	match what:
		"day_start":
			due = -1.0
			visible = false
			item = null
			mystery = null
			if info.day <= last_night:
				last_night = -1  # A new run.
		"day_over":
			if game.day > last_night + 1:
				due = WAIT
		"run_over": due = WIN_WAIT if info.won else REPORT_WAIT


## Call when the drawer is filled. If tonight's envelope brings something that could be in it, that takes the place of the
## last offer and stays hidden until the envelope is opened. Nothing else in the drawer can be taken before that.
func hide_in_drawer() -> void:
	var mail := waiting()
	if due < 0.0 or mail.is_empty() or not _fits_drawer(mail[0]):
		return
	mystery = mail[0]
	due = minf(due, WAIT)  # Overtime opens a drawer while a won month's longer wait is still running.
	game.offers[game.offers.find_custom(func(offer): return offer.title == mystery.title)] = mystery  # -1, the last one, if it isn't there.


## Whether this could be one of tonight's offers. The daily assignment deals everyone the same, so nothing changes there.
func _fits_drawer(what: Item) -> bool:
	return what.kind not in ["Contract", "Keepsake"] and not game.offers.is_empty() and not Daily.on() and game.has_room_for(what) \
			and (what.kind == "Office upgrade") == (game.offers[0].kind == "Office upgrade")


## Everything your awards have earned you whose envelope is still to come, in the order of Awards.LIST.
static func waiting() -> Array[Item]:
	var have := Collection.unlocked()
	var found: Array[Item] = []
	for award in Awards.LIST:
		if Awards.PREFIX + award.id not in have:
			continue
		for each in Catalog.prizes():
			if each.goal == award.id and Collection.ITEM + each.title not in have:
				found.append(each)
	return found


func _process(delta: float) -> void:
	if due >= 0.0:
		due -= delta
		if due < 0.0:
			var mail := waiting()
			if not mail.is_empty():
				drop(mystery if mystery else mail[0])
	if visible and age < 1.0:
		age += delta
		_move()


func drop(what: Item) -> void:
	item = what
	last_night = game.day
	opened = false
	age = 0.0
	envelope.modulate.a = 1.0
	visible = true
	prize.visible = false
	queue_redraw()
	envelope.queue_redraw()
	_move()
	if is_instance_valid(Sounds.instance):
		Sounds.instance.play("drawer")


## Opens the envelope: the item is yours from here on.
func open() -> void:
	opened = true
	age = 0.0
	Collection.unlock(Collection.ITEM + item.title)
	where = _where()
	mystery = null
	prize.visible = true
	prize.queue_redraw()
	queue_redraw()
	_move()
	if is_instance_valid(Sounds.instance):
		Sounds.instance.play("rip")
		Sounds.instance.play("win")
		Sounds.instance.buzz(Sounds.STAMP_BUZZ)


## Where to find what was in the envelope.
func _where() -> String:
	if mystery:
		return "It's in today's drawer"
	if item.kind == "Contract":
		return "Pick it before your next run"
	if item.kind == "Keepsake":
		return "It's in the hallway now"
	return "Look for it after a Friday boss" if item.kind == "Office upgrade" else "Look for it from now on"


func close() -> void:
	visible = false
	item = null


## Drops the envelope in, or slides it down while the item grows out of it.
func _move() -> void:
	if not opened:
		var t := ease(minf(age / DROP_SECONDS, 1.0), 0.35)
		envelope.position = ENVELOPE - Vector2(0, (1.0 - t) * 1100.0)
		envelope.rotation = -0.05 + (1.0 - t) * 0.4
		return
	var t := minf(age / OPEN_SECONDS, 1.0)
	envelope.position = ENVELOPE.lerp(OPENED, ease(t, 0.5))
	envelope.modulate.a = 1.0 - t
	var grow := 1.0 + 0.18 * sin(PI * clampf((t - 0.6) / 0.4, 0.0, 1.0))  # A little overshoot as it settles.
	prize.position = ENVELOPE.lerp(PICTURE, ease(t, 0.3))
	prize.scale = Vector2.ONE * lerpf(0.3, 1.0, ease(t, 0.4)) * grow


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	get_viewport().set_input_as_handled()  # Nothing under it gets taps.
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed and age > DROP_SECONDS:
		tap(make_input_local(event).position)


## Anywhere opens the envelope. Closing takes the button, so a second tap can't skip what you got.
func tap(spot: Vector2) -> void:
	if not opened:
		open()
	elif NICE.has_point(spot):
		close()


# Everything below only draws.

func _draw() -> void:
	if item == null:
		return
	draw_rect(Page.BEYOND, Color(Doodle.PAPER, 0.88))
	if not opened:
		Ink.shout(self, "You've got something in the mail", Vector2(360, 330), 40, Ink.DARK, 3)
		Ink.shout(self, "tap to open", Vector2(360, 880), 34, Ink.RED, 2)
		return
	var card := Rect2(90, 250, 540, 690)
	Ink.sheet(self, card, Color.WHITE, 14, Ink.DARK, 4.0, 14.0)
	Ink.words(self, "Unlocked!", Vector2(360, 286), 44, Ink.RED, 5)
	for i in 14:  # Highlighter rays behind the picture.
		var out := Vector2.from_angle(TAU * (i + 0.5) / 14.0)
		Ink.line(self, PICTURE + Vector2(0, 8) + out * 106.0, PICTURE + Vector2(0, 8) + out * (126.0 + 12.0 * (i % 2)), Ink.YELLOW, 9.0, i)
	var size := Doodle.fitting_size(item.title, 58, 460)
	Ink.words(self, item.title, Vector2(360, 604), size, Ink.DARK, 5)
	Ink.words(self, item.kind, Vector2(360, 656), 26, Ink.BLUE, 1)
	Ink.fit_words(self, item.about, Rect2(126, 674, 468, 100), 34, 24, Ink.DARK, 1)
	Ink.words(self, where, Vector2(360, 798), Doodle.fitting_size(where, 28, 470), Ink.RED, 1)
	Ink.button(self, NICE, "Nice!", 40, Ink.GREEN, 4)


func _draw_prize() -> void:
	if item:
		ItemArt.draw(prize, item.kind, item.title, Vector2.ZERO, PICTURE_SIZE, 3)


## The reused envelope every office has: a string to tie it, and a list of names, all crossed off but yours.
func _draw_envelope() -> void:
	if item == null:
		return
	Ink.picture(envelope, "mail", Vector2.ZERO)
	var words := "for: %s" % Awards.named(item.goal).name
	Ink.words(envelope, words, Vector2(0, 104), Doodle.fitting_size(words, 30, 330), Ink.RED, 2)
