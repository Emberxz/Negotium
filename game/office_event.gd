class_name OfficeEvent
extends Node2D
## Office events. After Tuesday's drawer a coworker drops by with a small situation and two choices, each with
## its numbers on the button. An event happens at most once a run, and only if both choices are possible.
## Anything a choice does to "tomorrow" shows as a pencil note on that day.
##
## A saved run needs: used, pending, today, picks, and, if it's saved with the note up, step, event, choices and
## result. They hold only numbers, strings, and lists and dictionaries of those.

const DAY := 1  # Tuesday.
const LOTTERY_PRICE := 3
const LOTTERY_PRIZE := 9
const GARY_PRICE := 1
const GARY_PRIZE := 3
const COFFEE_PRICE := 4
const BET_NUMBER := 16
const BET_WIN := 6
const BET_LOSS := 3
const SMALL_BET_NUMBER := 8
const SMALL_BET_WIN := 2
const SMALL_BET_LOSS := 1
const OVERTIME_QUOTA := 1.3
const LOST_FORM_QUOTA := 0.9
const SWAP_CHOICES := 3
# Every event: what's said, the two buttons, and what someone calls out about it.
const EVENTS := {
	"shift": {text = "Dana needs someone to cover a shift. Dana has \"a thing\".", says = "pleeease?",
			prop = "rota", a = "Cover it: 3 fewer papers tomorrow, +6 paper clips", b = "Also have a thing: +1 paper tomorrow"},
	"cake": {text = "There's cake in the break room. Nobody knows whose birthday it is.", says = "cake!",
			prop = "cake", a = "Eat it here: +1 Synergy tomorrow, but 2 papers are blank", b = "Take a slice home: +2 paper clips"},
	"printer": {text = "The printer says it's jammed in tray 3. There is no tray 3.", says = "help",
			prop = "printer", a = "Fix it: +4 papers tomorrow, and a junk scrap in the bin", b = "Look busy and walk on: +2 paper clips"},
	"lottery": {text = "Office lottery. Gary swears it isn't rigged. Gary won last week.", says = "you in?",
			prop = "ticket", a = "Pay 3 paper clips: half the time you win 9", b = "Back Gary instead: pay 1 paper clip, half the time you get 3"},
	"swap": {text = "Facilities wants you to swap desks. Something always goes missing.", says = "sorry",
			prop = "desks", a = "Swap: lose a random desk item, pick 1 of 3 new ones", b = "Chain yourself to your desk: +0.5 Synergy tomorrow"},
	"bet": {text = "Kim bets you can't make a 16 tomorrow. Kim has a spreadsheet about it.", says = "bet?",
			prop = "spreadsheet", a = "Take the bet: make a 16 and win 6 paper clips, or lose 3", b = "Haggle it down: make an 8 and win 2 paper clips, or lose 1"},
	"overtime": {text = "An overtime form lands on your desk. The fine print is longer than the form.",
			says = "sign here", prop = "form", a = "Sign: tomorrow's quota +30%, then take 2 from the drawer",
			b = "Lose the form: tomorrow's quota is 10% lower"},
	"cabinet": {text = "You pry open an old filing cabinet. It smells like 1994.", says = "ew",
			prop = "cabinet", a = "Dig in the back: a random special paper", b = "Empty the tray: +3 paper clips"},
	"intern": {text = "The intern wants to practice shredding. On something real.", says = "can I?",
			prop = "shredder", a = "Hand over your oldest memo: +5 paper clips", b = "Practice on your stack: 2 blank papers tomorrow, +3 paper clips"},
	"coffee": {text = "It's your turn for the coffee run. They remember.", says = "oat milk",
			prop = "cups", a = "Pay 4 paper clips: +1 Synergy tomorrow", b = "Make it from the jar: half the time +1 Synergy tomorrow, or 2 blank papers"},
	"video": {text = "HR needs a face for a safety video. Yours is nearby.", says = "action!",
			prop = "camera", a = "Star in it: 2 fewer papers tomorrow, +1 level of a random Training", b = "Duck: half the time +3 paper clips, or you're in it anyway for 1 fewer paper"},
}

const CARD := Rect2(50, 100, 620, 1070)
const PROP := Vector2(360, 432)  # What the event is about, drawn big.
const PROP_SIZE := 1.65
const FLOOR := 555.0
const VOICE := Vector2(172, 246)
const BUTTON_A := Rect2(86, 830, 548, 140)
const BUTTON_B := Rect2(86, 1000, 548, 124)
const PICK_TOP := 770.0
const SLIP_SPOT := Vector2(322, 916)

var game: Game
var used: Array = []  # Ids of events already seen this run.
var pending := {}  # What the last choice does tomorrow: papers, blanks, scraps, synergy, quota, picks, bet, win, loss, note.
var today := {}  # The same, once tomorrow has come. "won" is set when the bet's number is made.
var picks := 0  # Extra things still to take from this drawer.
var step := ""  # "choose", "pick" (swapping desks), or "done" (showing what happened).
var event := ""  # The id of the event on screen.
var choices: Array = []  # Desk item titles to pick from after swapping desks.
var result := ""  # What happened, for chance and random outcomes.
var slip := Node2D.new()  # The pencil note on the day a choice plays out.


func _init(owner_game: Game) -> void:
	game = owner_game
	z_index = 2
	visible = false
	slip.draw.connect(_draw_slip)
	game.add_child(slip)
	game.happened.connect(_on_happened)


## A new run: nothing seen, nothing owed.
func reset() -> void:
	used.clear()
	pending = {}
	today = {}
	picks = 0
	visible = false
	step = ""


func _on_happened(what: String, info: Dictionary) -> void:
	match what:
		"day_start":
			visible = false
			picks = 0
			today = pending
			pending = {}
			_apply_today()
			slip.queue_redraw()
		"merge":
			if today.has("bet") and info.ball.number >= today.bet:
				today.won = true
		"day_over":
			_settle_day()


## Changes today's papers, bin and Synergy the way yesterday's choice said.
func _apply_today() -> void:
	var papers: int = today.get("papers", 0)
	if papers > 0:
		game.add_papers(papers)
	for i in -papers:  # Plain papers go first, so your special paper still turns up.
		var at := game.stack.size() - 1
		while at > 0 and game.stack[at].special != "":
			at -= 1
		if at >= 0:
			game.stack.remove_at(at)
			game.papers_left -= 1
	var blanks: int = today.get("blanks", 0)
	for paper in game.stack:
		if blanks > 0 and paper.special == "":
			paper.number = 1
			paper.special = "Blank"
			blanks -= 1
	for i in today.get("scraps", 0):
		var x := randf_range(Game.BIN_BOTTOM_LEFT + 60, Game.BIN_BOTTOM_RIGHT - 60)
		game.spawn_ball(1, Vector2(x, Game.BIN_TOP + 60), Game.SCRAP_SIZE).junk = true
	game.synergy_today += today.get("synergy", 0.0)


## The day is met: pay out the bet and remember extra drawer picks.
func _settle_day() -> void:
	picks = today.get("picks", 0)
	if not today.has("bet"):
		return
	# A number made some other way (a Promotion Letter) counts too, if it's still in the bin.
	var won: bool = today.has("won") or game.get_balls().any(func(ball): return ball.number >= today.bet and not ball.junk)
	# A save from before the small bet has no win or loss in it.
	var clips: int = today.get("win", BET_WIN) if won else -mini(today.get("loss", BET_LOSS), game.clips)
	game.clips += clips
	game._add_effect("Bet %s %+d clips" % ["won!" if won else "lost.", clips], Vector2(360, 300), Doodle.RED_PEN)
	today.erase("bet")


## Today's quota multiplier.
func quota_scale() -> float:
	return today.get("quota", 1.0)


func drawer_heading(heading: String) -> String:
	return "Overtime paid!  Take %d" % (picks + 1) if picks > 0 else heading


## After taking offer number index: true if you get to take another, leaving the drawer open.
func take_another(index: int) -> bool:
	if picks <= 0:
		return false
	picks -= 1
	game.offers.remove_at(index)
	# Drop anything you no longer have room for.
	game.offers.assign(game.offers.filter(_has_room))
	return not game.offers.is_empty()


func _has_room(item: Item) -> bool:
	if item.kind == "Desk item":
		return game.desk_items.size() < game.desk_slots()
	return item.kind != "Memo" or game.memos.size() < game.memo_slots()


## Moves on after the drawer: Tuesday goes by way of an event.
func next_day() -> void:
	if game.day % Game.DAYS.size() == DAY:
		var open: Array = EVENTS.keys().filter(func(id): return id not in used and possible(id))
		if not open.is_empty():
			Daily.seed_for("event", game.day)
			show_event(open.pick_random())
			return
	game.closet.next_day()


## Whether both of this event's choices can be taken right now.
func possible(id: String) -> bool:
	match id:
		"lottery": return game.clips >= LOTTERY_PRICE
		"coffee": return game.clips >= COFFEE_PRICE
		"bet": return game.clips >= BET_LOSS
		"swap": return not game.desk_items.is_empty()
		"intern": return not game.memos.is_empty()
	return true


func show_event(id: String) -> void:
	game.offers.clear()
	used.append(id)
	event = id
	step = "choose"
	result = ""
	visible = true
	queue_redraw()


## Takes the first button (a) or the second.
func choose(a: bool) -> void:
	var note := ""
	Daily.seed_for("outcome", game.day)  # The lottery, the cabinet and the rest come out the same for everyone.
	match [event, a]:
		["shift", true]:
			pending = {papers = -3, note = "Covering for Dana: 3 fewer papers"}
			game.clips += 6
		["shift", false]:
			pending = {papers = 1, note = "Your thing: +1 paper"}
		["cake", true]:
			pending = {synergy = 1.0, blanks = 2, note = "Cake: +1 Synergy, 2 blank papers"}
		["cake", false]:
			game.clips += 2
		["printer", true]:
			pending = {papers = 4, scraps = 1, note = "Fixed the printer: +4 papers, 1 scrap"}
		["printer", false]:
			game.clips += 2
		["lottery", true]:
			var won := randf() < 0.5
			game.clips += (LOTTERY_PRIZE if won else 0) - LOTTERY_PRICE
			note = "You won %d paper clips. Gary is furious." % LOTTERY_PRIZE if won else "Nothing. Gary won again."
		["lottery", false]:
			var won := randf() < 0.5
			game.clips += (GARY_PRIZE if won else 0) - GARY_PRICE
			note = "Gary won again. So did you: %d paper clips." % GARY_PRIZE if won else "Gary lost. Of all the days."
		["swap", true]:
			_swap_desks()
			return
		["swap", false]:
			pending = {synergy = 0.5, note = "Chained to desk: +0.5 Synergy"}
		["bet", true]:
			pending = {bet = BET_NUMBER, win = BET_WIN, loss = BET_LOSS, note = "Bet with Kim: make a %d" % BET_NUMBER}
		["bet", false]:
			pending = {bet = SMALL_BET_NUMBER, win = SMALL_BET_WIN, loss = SMALL_BET_LOSS,
					note = "Haggled with Kim: make an %d" % SMALL_BET_NUMBER}
		["overtime", true]:
			pending = {quota = OVERTIME_QUOTA, picks = 1, note = "Overtime: quota +30%, take 2 after"}
		["overtime", false]:
			pending = {quota = LOST_FORM_QUOTA, note = "Lost the form: quota -10%"}
		["cabinet", true]:
			var paper: Item = Catalog.available().filter(func(item): return item.kind == "Special paper").pick_random()
			game.take(paper)
			note = "You found: %s." % paper.title
		["cabinet", false]:
			game.clips += 3
		["intern", true]:
			game.memos.remove_at(0)
			game.clips += 5
		["intern", false]:
			pending = {blanks = 2, note = "Intern practiced: 2 blank papers"}
			game.clips += 3
		["coffee", true]:
			game.clips -= COFFEE_PRICE
			pending = {synergy = 1.0, note = "Good coffee: +1 Synergy"}
		["coffee", false]:
			if randf() < 0.5:
				pending = {synergy = 1.0, note = "Jar coffee worked: +1 Synergy"}
				note = "Nobody can tell. Don't tell them."
			else:
				pending = {blanks = 2, note = "Jar coffee: 2 blank papers"}
				note = "That was not coffee. They know."
		["video", true]:
			var course: Item = Catalog.available().filter(func(item): return item.kind == "Training").pick_random()
			var owned := game.courses.filter(func(each): return each.title == course.title)
			course = owned[0] if not owned.is_empty() else course
			game.take(course)
			pending = {papers = -2, note = "Filming: 2 fewer papers"}
			note = "You picked up %s, level %d." % [course.title, course.level]
		["video", false]:
			if randf() < 0.5:
				game.clips += 3
				note = "Clean getaway. 3 paper clips under the desk."
			else:
				pending = {papers = -1, note = "In the video anyway: 1 fewer paper"}
				note = "You ducked into frame. Great take."
	if note == "":
		leave()
		return
	result = note
	step = "done"
	queue_redraw()


## Loses a random desk item and lays out others to pick from.
func _swap_desks() -> void:
	var lost: Item = game.desk_items.pick_random()
	game.desk_items.erase(lost)
	var others := Catalog.available().filter(func(item): return item.kind == "Desk item" and item.title != lost.title \
			and not game.desk_items.any(func(owned): return owned.title == item.title))
	others.shuffle()
	choices = others.slice(0, SWAP_CHOICES).map(func(item): return item.title)
	result = "Your %s didn't make the move." % lost.title
	step = "pick"
	queue_redraw()


## Takes one of the desk items on offer after swapping desks.
func pick(index: int) -> void:
	game.take(_desk_item(choices[index]))
	choices.clear()
	leave()


func leave() -> void:
	visible = false
	step = ""
	game.closet.next_day()


func _desk_item(title: String) -> Item:
	return Catalog.new_items().filter(func(item): return item.title == title)[0]


func _pick_rect(index: int) -> Rect2:
	return Rect2(360 - (SWAP_CHOICES * 202 - 8) / 2.0 + index * 202, PICK_TOP, 194, 320)


func _unhandled_input(input: InputEvent) -> void:
	if not visible:
		return
	get_viewport().set_input_as_handled()  # Nothing under the note gets taps.
	if input is InputEventMouseButton and input.button_index == MOUSE_BUTTON_LEFT and input.pressed:
		tap(make_input_local(input).position)


func tap(spot: Vector2) -> void:
	match step:
		"choose":
			if BUTTON_A.has_point(spot):
				choose(true)
			elif BUTTON_B.has_point(spot):
				choose(false)
		"pick":
			for i in choices.size():
				if _pick_rect(i).has_point(spot):
					pick(i)
					return
		"done":
			if BUTTON_B.has_point(spot):
				leave()


# Everything below only draws.

func _draw() -> void:
	draw_rect(Page.BEYOND, Doodle.PAPER)
	Doodle.notebook_page(self)
	Ink.sheet(self, CARD, Color.WHITE, 11, Ink.DARK, 4.0, 16.0)
	Ink.line(self, CARD.position + Vector2(4, 96), CARD.position + Vector2(CARD.size.x - 4, 96), Color(Ink.RED, 0.7), 2.6, 5)
	Ink.words(self, "A coworker drops by", CARD.position + Vector2(CARD.size.x / 2, 50), 48, Ink.DARK, 5)
	Ink.line(self, Vector2(130, FLOOR), Vector2(590, FLOOR), Ink.GRAPHITE, 2.6, 5)
	Ink.picture(self, "prop " + EVENTS[event].prop, PROP, PROP_SIZE)
	if step == "choose":
		_draw_voice(EVENTS[event].says)

	var words: String = EVENTS[event].text if step == "choose" else result
	Ink.fit_words(self, words, Rect2(80, 584, 560, 160 if step == "choose" else 110), 36, 26, Ink.DARK, 1)
	if step == "pick":
		Ink.words(self, "Pick one for your new desk", Vector2(360, PICK_TOP - 26), 28, Ink.BLUE, 1)
		for i in choices.size():
			var item := _desk_item(choices[i])
			DrawerCards.draw(self, _pick_rect(i), item, item.kind, i)
		return
	Closet.draw_clip(self, Vector2(272, 782), 1.0)
	Ink.write(self, "you have %d" % game.clips, Vector2(296, 792), 28, Ink.BLUE, 1)
	if step == "choose":
		_draw_button(BUTTON_A, EVENTS[event].a, Ink.YELLOW, 3)
		_draw_button(BUTTON_B, EVENTS[event].b, Color.WHITE, 8)
	else:
		_draw_button(BUTTON_B, "Back to work", Ink.GREEN, 3)


## Someone out of sight calls this out.
func _draw_voice(words: String) -> void:
	var stretch := (Ink.width(words, 34) + 50) / 100.0
	Ink.picture(self, "bubble", VOICE, 1.0, 0.0, Color.WHITE, Vector2(stretch, 1.6))
	Ink.words(self, words, VOICE - Vector2(0, 8), 34, Ink.DARK, 2)


func _draw_button(box: Rect2, words: String, color: Color, seed: int) -> void:
	Ink.button(self, box, "", 30, color, seed)
	Ink.fit_words(self, words, box.grow_individual(-16, -8, -16, -8), 38, 24, Ink.DARK, 2)


## A pencil reminder under the bin while yesterday's choice is playing out.
func _draw_slip() -> void:
	if not today.has("note") or game.day_over:
		return
	var words: String = today.note
	Ink.shout(slip, words, SLIP_SPOT, Doodle.fitting_size(words, 25, 370), Ink.GRAPHITE, 1)
