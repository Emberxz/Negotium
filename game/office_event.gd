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
const COFFEE_PRICE := 4
const BET_NUMBER := 16
const BET_WIN := 6
const BET_LOSS := 3
const OVERTIME_QUOTA := 1.3
const SWAP_CHOICES := 3
# Every event: what's said, the two buttons, and how the coworker looks while asking.
const EVENTS := {
	"shift": {text = "Dana needs someone to cover a shift. Dana has \"a thing\".", mood = "nervous", says = "pleeease?",
			prop = "rota", a = "Cover it: 3 fewer papers tomorrow, +6 paper clips", b = "Also have a thing"},
	"cake": {text = "There's cake in the break room. Nobody knows whose birthday it is.", mood = "party", says = "cake!",
			prop = "cake", a = "Eat it here: +1 Synergy tomorrow, but 2 papers are blank", b = "Take a slice home: +2 paper clips"},
	"printer": {text = "The printer says it's jammed in tray 3. There is no tray 3.", mood = "panic", says = "help",
			prop = "printer", a = "Fix it: +4 papers tomorrow, and a junk scrap in the bin", b = "Look busy and walk on"},
	"lottery": {text = "Office lottery. Gary swears it isn't rigged. Gary won last week.", mood = "cheer", says = "you in?",
			prop = "ticket", a = "Pay 3 paper clips: half the time you win 9", b = "Keep your clips"},
	"swap": {text = "Facilities wants you to swap desks. Something always goes missing.", mood = "wince", says = "sorry",
			prop = "desks", a = "Swap: lose a random desk item, pick 1 of 3 new ones", b = "Chain yourself to your desk"},
	"bet": {text = "Kim bets you can't make a 16 tomorrow. Kim has a spreadsheet about it.", mood = "idle", says = "bet?",
			prop = "spreadsheet", a = "Take the bet: make a 16 and win 6 paper clips, or lose 3", b = "Decline, with dignity"},
	"overtime": {text = "An overtime form lands on your desk. The fine print is longer than the form.", mood = "sip",
			says = "sign here", prop = "form", a = "Sign: tomorrow's quota +30%, then take 2 from the drawer",
			b = "Lose the form"},
	"cabinet": {text = "You pry open an old filing cabinet. It smells like 1994.", mood = "wince", says = "ew",
			prop = "cabinet", a = "Dig in the back: a random special paper", b = "Empty the tray: +3 paper clips"},
	"intern": {text = "The intern wants to practice shredding. On something real.", mood = "idle", says = "can I?",
			prop = "shredder", a = "Hand over your oldest memo: +5 paper clips", b = "Absolutely not"},
	"coffee": {text = "It's your turn for the coffee run. They remember.", mood = "sip", says = "oat milk",
			prop = "cups", a = "Pay 4 paper clips: +1 Synergy tomorrow", b = "Hide in the stairwell"},
	"video": {text = "HR needs a face for a safety video. Yours is nearby.", mood = "cheer", says = "action!",
			prop = "camera", a = "Star in it: 2 fewer papers tomorrow, +1 level of a random Training", b = "Duck"},
}

const CARD := Rect2(50, 100, 620, 1070)
const FEET := Vector2(262, 552)
const FIGURE_SIZE := 1.4
const BUTTON_A := Rect2(86, 830, 548, 140)
const BUTTON_B := Rect2(86, 1000, 548, 124)
const PICK_TOP := 770.0
const SLIP_SPOT := Vector2(322, 916)

var game: Game
var used: Array = []  # Ids of events already seen this run.
var pending := {}  # What the last choice does tomorrow: papers, blanks, scraps, synergy, quota, picks, bet, note.
var today := {}  # The same, once tomorrow has come. "won" is set when the bet's number is made.
var picks := 0  # Extra things still to take from this drawer.
var step := ""  # "choose", "pick" (swapping desks), or "done" (showing what happened).
var event := ""  # The id of the event on screen.
var choices: Array = []  # Desk item titles to pick from after swapping desks.
var result := ""  # What happened, for chance and random outcomes.
var figure := Figure.new()
var slip := Node2D.new()  # The pencil note on the day a choice plays out.


## The coworker from the margin, posed and still.
class Figure extends Coworker:
	func _ready() -> void:
		pass

	func _process(_delta: float) -> void:
		pass

	func pose(new_mood: String, line: String) -> void:
		mood = new_mood
		joints = POSES[new_mood].duplicate(true)
		words = line
		words_left = 1.0 if line != "" else 0.0
		queue_redraw()


func _init(owner_game: Game) -> void:
	game = owner_game
	z_index = 2
	visible = false
	figure.position = FEET
	figure.scale = Vector2.ONE * FIGURE_SIZE
	add_child(figure)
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
	var clips := BET_WIN if won else -mini(BET_LOSS, game.clips)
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
	figure.pose(EVENTS[id].mood, EVENTS[id].says)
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
		["cake", true]:
			pending = {synergy = 1.0, blanks = 2, note = "Cake: +1 Synergy, 2 blank papers"}
		["cake", false]:
			game.clips += 2
		["printer", true]:
			pending = {papers = 4, scraps = 1, note = "Fixed the printer: +4 papers, 1 scrap"}
		["lottery", true]:
			var won := randf() < 0.5
			game.clips += (LOTTERY_PRIZE if won else 0) - LOTTERY_PRICE
			note = "You won %d paper clips. Gary is furious." % LOTTERY_PRIZE if won else "Nothing. Gary won again."
		["swap", true]:
			_swap_desks()
			return
		["bet", true]:
			pending = {bet = BET_NUMBER, note = "Bet with Kim: make a %d" % BET_NUMBER}
		["overtime", true]:
			pending = {quota = OVERTIME_QUOTA, picks = 1, note = "Overtime: quota +30%, take 2 after"}
		["cabinet", true]:
			var paper: Item = Catalog.new_items().filter(func(item): return item.kind == "Special paper").pick_random()
			game.take(paper)
			note = "You found: %s." % paper.title
		["cabinet", false]:
			game.clips += 3
		["intern", true]:
			game.memos.remove_at(0)
			game.clips += 5
		["coffee", true]:
			game.clips -= COFFEE_PRICE
			pending = {synergy = 1.0, note = "Good coffee: +1 Synergy"}
		["video", true]:
			var course: Item = Catalog.new_items().filter(func(item): return item.kind == "Training").pick_random()
			var owned := game.courses.filter(func(each): return each.title == course.title)
			course = owned[0] if not owned.is_empty() else course
			game.take(course)
			pending = {papers = -2, note = "Filming: 2 fewer papers"}
			note = "You picked up %s, level %d." % [course.title, course.level]
	if note == "":
		leave()
		return
	result = note
	step = "done"
	figure.pose("party" if "won" in note or "found" in note else "idle", "")
	queue_redraw()


## Loses a random desk item and lays out others to pick from.
func _swap_desks() -> void:
	var lost: Item = game.desk_items.pick_random()
	game.desk_items.erase(lost)
	var others := Catalog.new_items().filter(func(item): return item.kind == "Desk item" and item.title != lost.title \
			and not game.desk_items.any(func(owned): return owned.title == item.title))
	others.shuffle()
	choices = others.slice(0, SWAP_CHOICES).map(func(item): return item.title)
	result = "Your %s didn't make the move." % lost.title
	step = "pick"
	figure.pose("wince", "oops")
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
	Ink.line(self, Vector2(130, FEET.y + 3), Vector2(590, FEET.y + 3), Ink.GRAPHITE, 2.6, 5)
	Ink.picture(self, "prop " + EVENTS[event].prop, Vector2(480, FEET.y - 90), 1.4)

	var words: String = EVENTS[event].text if step == "choose" else result
	Ink.fit_words(self, words, Rect2(80, 584, 560, 160 if step == "choose" else 110), 36, 26, Ink.DARK, 1)
	if step == "pick":
		Ink.words(self, "Pick one for your new desk", Vector2(360, PICK_TOP - 26), 28, Ink.BLUE, 1)
		for i in choices.size():
			var item := _desk_item(choices[i])
			DrawerCards.draw(self, _pick_rect(i), item, item.kind, item.goes_with(game.owned_items()), i)
		return
	Closet.draw_clip(self, Vector2(272, 782), 1.0)
	Ink.write(self, "you have %d" % game.clips, Vector2(296, 792), 28, Ink.BLUE, 1)
	if step == "choose":
		_draw_button(BUTTON_A, EVENTS[event].a, Ink.YELLOW, 3)
		_draw_button(BUTTON_B, EVENTS[event].b, Color.WHITE, 8)
	else:
		_draw_button(BUTTON_B, "Back to work", Ink.GREEN, 3)


func _draw_button(box: Rect2, words: String, color: Color, seed: int) -> void:
	Ink.button(self, box, "", 30, color, seed)
	Ink.fit_words(self, words, box.grow_individual(-16, -8, -16, -8), 38, 24, Ink.DARK, 2)


## A pencil reminder under the bin while yesterday's choice is playing out.
func _draw_slip() -> void:
	if not today.has("note") or game.day_over:
		return
	var words: String = today.note
	Ink.shout(slip, words, SLIP_SPOT, Doodle.fitting_size(words, 25, 370), Ink.GRAPHITE, 1)
