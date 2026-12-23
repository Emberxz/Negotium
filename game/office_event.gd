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

const CARD := Rect2(50, 140, 620, 940)
const FEET := Vector2(300, 540)
const BUTTON_A := Rect2(90, 760, 540, 130)
const BUTTON_B := Rect2(90, 915, 540, 110)
const PICK_TOP := 660.0
const SLIP_SPOT := Vector2(360, 916)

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
	return Rect2(360 - (SWAP_CHOICES * 196 - 8) / 2.0 + index * 196, PICK_TOP, 188, 300)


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
	draw_rect(Rect2(0, 0, 720, 1280), Doodle.PAPER)
	Doodle.notebook_page(self)
	draw_rect(Rect2(CARD.position + Vector2(6, 8), CARD.size), Doodle.SHADOW)
	draw_rect(CARD, Color.WHITE)
	draw_rect(CARD, Doodle.INK, false, 2.5)
	draw_line(CARD.position + Vector2(0, 90), CARD.position + Vector2(CARD.size.x, 90), Doodle.MARGIN_LINE, 2.0)
	Doodle.text(self, "A coworker drops by", CARD.position + Vector2(CARD.size.x / 2, 48), 38, Doodle.INK)
	Doodle.line(self, Vector2(150, FEET.y + 2), Vector2(570, FEET.y + 2), Doodle.PENCIL, 2.0, 5)
	_draw_prop(EVENTS[event].prop, Vector2(450, FEET.y - 62))

	var words: String = EVENTS[event].text if step == "choose" else result
	draw_multiline_string(Doodle.font(), Vector2(90, 600), words, HORIZONTAL_ALIGNMENT_CENTER, 540, 28, -1, Doodle.INK)
	if step == "pick":
		Doodle.text(self, "Pick one for your new desk", Vector2(360, PICK_TOP - 22), 22, Doodle.PENCIL)
		for i in choices.size():
			var item := _desk_item(choices[i])
			DrawerCards.draw(self, _pick_rect(i), item, item.kind, item.goes_with(game.owned_items()), Vector2.ZERO, i)
		return
	Closet.draw_clip(self, Vector2(268, 728), 0.9)
	Doodle.text(self, "you have %d" % game.clips, Vector2(360, 728), 22, Doodle.PENCIL)
	if step == "choose":
		_draw_button(BUTTON_A, EVENTS[event].a, Doodle.HIGHLIGHTERS[1])
		_draw_button(BUTTON_B, EVENTS[event].b, Color.WHITE)
	else:
		_draw_button(BUTTON_B, "Back to work", Doodle.HIGHLIGHTERS[1])


func _draw_button(box: Rect2, words: String, fill: Color) -> void:
	draw_rect(Rect2(box.position + Vector2(4, 5), box.size), Doodle.SHADOW)
	draw_rect(box, fill)
	draw_rect(box, Doodle.INK, false, 2.5)
	var font := Doodle.font()
	var tall := font.get_multiline_string_size(words, HORIZONTAL_ALIGNMENT_CENTER, box.size.x - 30, 26).y
	draw_multiline_string(font, box.position + Vector2(15, (box.size.y - tall) / 2.0 + font.get_ascent(26)), words,
			HORIZONTAL_ALIGNMENT_CENTER, box.size.x - 30, 26, -1, Doodle.INK)


## What the coworker is pointing at.
func _draw_prop(prop: String, spot: Vector2) -> void:
	match prop:
		"cake":
			var slice := PackedVector2Array([spot + Vector2(-55, 20), spot + Vector2(55, -5), spot + Vector2(55, 55), spot + Vector2(-55, 55)])
			draw_colored_polygon(slice, Color("fff3d1"))
			draw_line(spot + Vector2(-55, 20), spot + Vector2(55, -5), Doodle.HIGHLIGHTERS[2], 14.0)
			draw_line(spot + Vector2(-55, 40), spot + Vector2(55, 25), Doodle.HIGHLIGHTERS[2], 7.0)
			slice.append(slice[0])
			draw_polyline(slice, Doodle.INK, 3.0, true)
			draw_line(spot + Vector2(20, -5), spot + Vector2(20, -38), Doodle.INK, 5.0)  # One candle.
			draw_circle(spot + Vector2(20, -46), 7, Doodle.HIGHLIGHTERS[5])
		"ticket":
			var ticket := Rect2(spot + Vector2(-60, -5), Vector2(120, 62))
			draw_rect(ticket, Doodle.HIGHLIGHTERS[1])
			draw_rect(ticket, Doodle.INK, false, 2.5)
			draw_dashed_line(ticket.position + Vector2(30, 0), ticket.position + Vector2(30, 62), Doodle.INK, 2.0, 5.0)
			Doodle.text(self, "No. 7", ticket.get_center() + Vector2(14, 0), 26, Doodle.INK)
		"cabinet":
			for i in 3:
				var drawer := Rect2(spot + Vector2(-42, -58 + i * 40), Vector2(84, 40))
				draw_rect(drawer, Color("e4e8ef"))
				draw_rect(drawer, Doodle.INK, false, 2.5)
				draw_line(drawer.get_center() + Vector2(-12, 0), drawer.get_center() + Vector2(12, 0), Doodle.INK, 4.0)
		"rota":  # The shift list, with one name circled.
			_draw_sheet(Rect2(spot + Vector2(-56, -66), Vector2(112, 128)))
			Doodle.text(self, "SHIFTS", spot + Vector2(0, -48), 20, Doodle.INK)
			for i in 3:
				Doodle.text(self, ["Lee", "Dana", "Sam"][i], spot + Vector2(0, -20 + i * 34), 20, Doodle.INK)
			Doodle.circle(self, spot + Vector2(0, 14), 23, Doodle.RED_PEN, 2.5, 3)
		"printer":
			DeskDoodles.desk_item(self, "Copy Machine", spot, 124, 8)
			var screen := Rect2(spot + Vector2(-82, -112), Vector2(164, 36))
			_draw_sheet(screen)
			Doodle.text(self, "JAM: TRAY 3", screen.get_center(), 17, Doodle.RED_PEN)
		"desks":  # Two desks trading places.
			for x in [-62.0, 22.0]:
				var top := Rect2(spot + Vector2(x, 16), Vector2(62, 10))
				draw_rect(top, Color("e6d2ae"))
				draw_rect(top, Doodle.INK, false, 2.5)
				for leg in [6.0, 56.0]:
					draw_line(top.position + Vector2(leg, 10), top.position + Vector2(leg, 46), Doodle.INK, 3.0)
			for way in [1.0, -1.0]:
				var middle := spot + Vector2(10, -26)
				draw_arc(middle, 40, PI * (1.15 if way > 0 else 0.15), PI * (1.85 if way > 0 else 0.85), 16, Doodle.RED_PEN, 3.0, true)
				var tip := middle + Vector2.from_angle(PI * (1.85 if way > 0 else 0.85)) * 40
				draw_colored_polygon(PackedVector2Array([tip + Vector2(10, 8) * way, tip + Vector2(-9, 2) * way, tip + Vector2(3, -10) * way]),
						Doodle.RED_PEN)
		"spreadsheet":
			var sheet := Rect2(spot + Vector2(-64, -50), Vector2(128, 108))
			_draw_sheet(sheet)
			draw_rect(Rect2(sheet.position, Vector2(128, 24)), Doodle.HIGHLIGHTERS[3])
			for i in range(1, 4):
				draw_line(sheet.position + Vector2(0, i * 27), sheet.position + Vector2(128, i * 27), Doodle.PENCIL, 1.5)
				draw_line(sheet.position + Vector2(i * 32, 0), sheet.position + Vector2(i * 32, 108), Doodle.PENCIL, 1.5)
			draw_rect(sheet, Doodle.INK, false, 2.5)
			Doodle.text(self, "%d?" % BET_NUMBER, sheet.get_center() + Vector2(16, 14), 34, Doodle.RED_PEN)
		"form":  # Longer than it has any right to be, curling onto the floor.
			_draw_sheet(Rect2(spot + Vector2(-40, -92), Vector2(80, 154)))
			for i in 9:
				draw_line(spot + Vector2(-30, -74 + i * 12), spot + Vector2(30 - (i % 3) * 10, -74 + i * 12), Doodle.PENCIL, 2.0)
			draw_line(spot + Vector2(-24, 46), spot + Vector2(30, 46), Doodle.INK, 2.0)
			Doodle.text(self, "x", spot + Vector2(-28, 36), 20, Doodle.RED_PEN)
			draw_arc(spot + Vector2(52, 50), 12, -PI * 0.5, PI, 14, Doodle.INK, 2.5, true)
			draw_line(spot + Vector2(40, 62), spot + Vector2(52, 62), Doodle.INK, 2.5)
		"shredder":  # A memo already on its way in.
			_draw_sheet(Rect2(spot + Vector2(-28, -96), Vector2(56, 60)))
			Doodle.text(self, "MEMO", spot + Vector2(0, -74), 17, Doodle.RED_PEN)
			DeskDoodles.desk_item(self, "Paper Shredder", spot, 124, 8)
		"cups":  # The whole team's order in one tray.
			for i in 3:
				var at := spot + Vector2(-44 + i * 44, 0)
				var cup := PackedVector2Array([at + Vector2(-18, -30), at + Vector2(18, -30), at + Vector2(13, 34), at + Vector2(-13, 34)])
				draw_colored_polygon(cup, Color.WHITE)
				cup.append(cup[0])
				draw_polyline(cup, Doodle.INK, 2.5, true)
				draw_rect(Rect2(at + Vector2(-21, -40), Vector2(42, 10)), Doodle.INK)
				Doodle.text(self, ["KIM", "OAT", "?"][i], at + Vector2(0, -6), 15, Doodle.INK)
			var tray := Rect2(spot + Vector2(-70, 24), Vector2(140, 30))
			draw_rect(tray, Bins.CARD)
			draw_rect(tray, Doodle.INK, false, 2.5)
		"camera":  # On a tripod, recording.
			for x in [-30.0, 0.0, 30.0]:
				draw_line(spot + Vector2(0, -4), spot + Vector2(x, 62), Doodle.INK, 3.0, true)
			var body := Rect2(spot + Vector2(-42, -58), Vector2(84, 54))
			draw_rect(body, Color("d5dbe6"))
			draw_rect(body, Doodle.INK, false, 2.5)
			var lens := PackedVector2Array([body.position + Vector2(0, 14), body.position + Vector2(-28, 2),
					body.position + Vector2(-28, 52), body.position + Vector2(0, 40)])
			draw_colored_polygon(lens, Doodle.PENCIL)
			lens.append(lens[0])
			draw_polyline(lens, Doodle.INK, 2.5, true)
			draw_circle(body.position + Vector2(66, 14), 7, Doodle.RED_PEN)
			Doodle.text(self, "REC", body.position + Vector2(54, 38), 16, Doodle.RED_PEN)


func _draw_sheet(box: Rect2) -> void:
	draw_rect(box, Color.WHITE)
	draw_rect(box, Doodle.INK, false, 2.5)


## A pencil reminder under the bin while yesterday's choice is playing out.
func _draw_slip() -> void:
	if not today.has("note") or game.day_over:
		return
	var words: String = today.note
	Doodle.text(slip, words, SLIP_SPOT, Doodle.fitting_size(words, 19, 280), Color("6b6b6b"))
