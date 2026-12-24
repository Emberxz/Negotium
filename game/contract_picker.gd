class_name ContractPicker
extends Node2D
## The contracts you can start a run on, one card each, opened from the note on the job postings. Locked ones say how
## to earn them, open ones which award they came from and how far you've
## climbed on them, since each has its own ladder of titles. One you've survived a month on gets a red check.

const WON := "won:"  # Before a contract's title in the save's list of finds, once you've won on it.
const NOTE := Rect2(514, 1062, 178, 110)  # On the job postings, beside Clock in.
const BACK := Rect2(66, 30, 300, 64)
const TOP := 206.0
const CARD := Vector2(596, 184)
const STEP := 204.0

var game: Game


func _init(owner_game: Game) -> void:
	game = owner_game
	z_index = 2
	visible = false


## A fresh copy of the contract with this title, or Full Time if it isn't one you have.
static func named(title: String) -> Item:
	for contract in Catalog.available(Catalog.CONTRACTS):
		if contract.title == title:
			return contract
	return Catalog.CONTRACTS[0].new()


func open() -> void:
	visible = true
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	get_viewport().set_input_as_handled()  # Nothing under it gets taps.
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		tap(make_input_local(event).position)


func tap(spot: Vector2) -> void:
	Sounds.tap()
	if BACK.has_point(spot):
		visible = false
	var all := Catalog.new_items(Catalog.CONTRACTS)
	for i in all.size():
		if _card(i).has_point(spot) and Collection.found(Collection.ITEM + all[i].title):
			if all[i].title != game.picked_contract:
				game.pick_contract(all[i].title)
			visible = false


func _card(index: int) -> Rect2:
	return Rect2(Vector2(74, TOP + index * STEP), CARD)


# Everything below only draws.

## The sticky note on the job postings.
static func draw_note(canvas: CanvasItem, title: String) -> void:
	Doodle.sticky(canvas, NOTE)
	var middle := NOTE.get_center()
	Ink.words(canvas, "contract", middle + Vector2(0, -34), 23, Ink.BLUE, 1)
	Ink.words(canvas, title, middle + Vector2(0, 0), Doodle.fitting_size(title, 34, NOTE.size.x - 16), Ink.DARK, 3)
	Ink.words(canvas, "tap to change", middle + Vector2(0, 34), 21, Ink.RED)


func _draw() -> void:
	draw_rect(Page.BEYOND, Doodle.PAPER)
	Doodle.notebook_page(self)
	Doodle.back_link(self, BACK, "job postings")
	Ink.words(self, "Contracts", Vector2(360, 128), 60, Ink.DARK, 7)
	var have := Collection.unlocked()
	var all := Catalog.new_items(Catalog.CONTRACTS)
	for i in all.size():
		var contract := all[i]
		var card := _card(i)
		var open := Collection.found(Collection.ITEM + contract.title, have)
		var picked: bool = contract.title == game.picked_contract
		Ink.sheet(self, card, Color.WHITE, 60 + i, Ink.DARK if open else Ink.GRAPHITE, 3.4 if open else 2.2, 10.0 if open else 5.0)
		var left := card.position + Vector2(170, 0)
		var room := card.size.x - 192
		var name := contract.title if open else "???"
		if picked:
			Ink.swipe(self, left + Vector2(-8, 36), left + Vector2(Ink.width(name, 42) + 12, 34), Ink.YELLOW, 48, i)
		Ink.write(self, name, left + Vector2(0, 50), 42, Ink.DARK if open else Ink.GRAPHITE, 4 if open else 0)
		var award := Awards.named(contract.goal)  # Empty for Full Time, which everyone has.
		var words := contract.about
		if open:
			ItemArt.draw(self, contract.kind, contract.title, card.position + Vector2(86, 76), 116, i)
			var climbed: String = Career.TITLES[Career.highest(contract.title)]
			Ink.words(self, climbed, card.position + Vector2(86, 156), Doodle.fitting_size(climbed, 28, 138), Ink.BLUE, 2)
			if WON + contract.title in have:
				Doodle.check_mark(self, Vector2(card.end.x - 38, card.position.y + 38), 0.8)
			if not award.is_empty():
				Ink.write(self, "earned with: %s" % award.name, left + Vector2(0, 78), 23, Ink.RED, 1)
		else:
			Doodle.padlock(self, card.position + Vector2(86, 92), 1.2)
			words = "It's in the mail. Finish a day at work." if Awards.PREFIX + award.id in have else "To unlock: " + award.about
		var lines := Ink.wrapped(words, room, 27)
		for line in lines.size():
			Ink.write(self, lines[line], left + Vector2(0, 111 + line * 29), 27, Ink.DARK if open else Ink.GRAPHITE, 1 if open else 0)
