class_name Closet
extends Node2D
## Paper clips and the supply closet. You earn clips for every met quota, and after Thursday's drawer the
## closet opens: a cupboard where you spend them, sell desk items back, and re-stock the shelves.
## The clips themselves are Game.clips. This node only draws when something on it changes.

const EARNED := 3  # Clips for meeting a quota.
const MOST_EXTRA := 3  # Plus 1 for every full extra quota scored, up to this many.
const PRICES := {"Desk item": 6, "Memo": 3, "Training": 5, "Special paper": 4, "Office upgrade": 12}
const SELL_PRICE := 3
const RESTOCK_PRICE := 2  # Goes up by 1 each time in the same visit.
const DISCOUNT := 0.75  # Bulk Discount.
const DESK_STOCK := 2  # Desk items on the top shelf.

const CUPBOARD := Rect2(40, 230, 640, 626)
const SHELF_SPOTS := [Vector2(200, 310), Vector2(520, 310), Vector2(200, 510), Vector2(520, 510), Vector2(360, 705)]
const OBJECT_SIZE := 92.0
const PLANK_BELOW := 84.0  # From an object's middle to the top of the shelf under it.
const DESK_Y := 965.0
const DESK_SIZE := 84.0
const RESTOCK := Rect2(70, 1140, 270, 78)
const BACK := Rect2(380, 1140, 270, 78)
const CARD := Rect2(110, 330, 500, 500)
const CARD_BUTTON := Rect2(240, 710, 240, 68)

var game: Game
var earned := 0  # Clips from the day just ended, for the drawer.
var stock: Array = []  # What's on the shelves, one per SHELF_SPOTS, as {item, sold}. Item is null for a bare spot.
var restocks := 0
var bought_upgrade := false
var picked := -1  # The shelf spot whose card is open, or -1.
var selling := -1  # The desk item whose card is open, or -1.


func _init(owner_game: Game) -> void:
	game = owner_game
	z_index = 2
	visible = false
	game.happened.connect(_on_happened)


func _on_happened(what: String, info: Dictionary) -> void:
	if what == "day_start":
		visible = false
		earned = 0
	elif what == "day_over":
		earned = clips_for(info.score, info.quota)
		if earned > 0 and game.on_contract("Freelance"):
			earned += game.contract.PAY
		game.clips += earned


## Clips for a day's score. Nothing for a missed quota (a Golden Parachute day).
static func clips_for(score: int, quota: int) -> int:
	if score < quota:
		return 0
	return EARNED + clampi(score / maxi(quota, 1) - 1, 0, MOST_EXTRA)


## Moves on after the drawer: Thursday night goes by way of the closet, and so does every night if you're Freelance.
func next_day() -> void:
	if game.on_contract("Freelance") or game.day % Game.DAYS.size() == Game.DAYS.size() - 2:
		open()
	else:
		game.start_day(game.day + 1)


func open() -> void:
	game.offers.clear()
	restocks = 0
	bought_upgrade = false
	picked = -1
	selling = -1
	fill_shelves()
	visible = true
	queue_redraw()


func leave() -> void:
	visible = false
	game.start_day(game.day + 1)


## Two desk items you don't have, a memo or Training, a special paper, and an office upgrade.
func fill_shelves() -> void:
	Daily.seed_for("closet", game.day)
	var all := Catalog.available()
	all.shuffle()
	var desk := all.filter(func(item): return item.kind == "Desk item" \
			and not game.desk_items.any(func(owned): return owned.title == item.title))
	var course_or_memo := all.filter(func(item): return item.kind == ("Memo" if randf() < 0.5 else "Training"))
	if course_or_memo.is_empty():
		course_or_memo = all.filter(func(item): return item.kind in ["Memo", "Training"])
	var papers := all.filter(func(item): return item.kind == "Special paper")
	var upgrades := Catalog.available(Catalog.UPGRADES).filter(func(item): return not game.owns(item.title) \
			and item.title != "Supply Closet")  # Buying a "Supply Closet" inside the supply closet only confuses.
	upgrades.shuffle()

	var picks := []
	for i in DESK_STOCK:
		picks.append(desk[i] if i < desk.size() else null)
	for pool in [course_or_memo, papers, upgrades]:
		picks.append(pool[0] if not pool.is_empty() else null)
	stock = picks.map(func(item):
		# A course you've taken is sold as itself, so buying it raises its level.
		var owned: Array = game.courses.filter(func(course): return item != null and course.title == item.title)
		return {item = owned[0] if not owned.is_empty() else item, sold = false})


func price_of(item: Item) -> int:
	var price: int = PRICES[item.kind]
	return roundi(price * DISCOUNT) if game.owns("Bulk Discount") else price


## Why this shelf spot can't be bought right now, or "" if it can.
func why_not(index: int) -> String:
	var item: Item = stock[index].item
	if item.kind == "Office upgrade" and bought_upgrade:
		return "One upgrade per visit"
	if item.kind == "Desk item" and game.desk_items.size() >= game.desk_slots():
		return "Your desk is full. Sell something first."
	if item.kind == "Memo" and game.memos.size() >= game.memo_slots():
		return "Your memo slots are full"
	if game.clips < price_of(item):
		return "Not enough paper clips"
	return ""


func buy(index: int) -> bool:
	if stock[index].item == null or stock[index].sold or why_not(index) != "":
		return false
	var item: Item = stock[index].item
	game.clips -= price_of(item)
	bought_upgrade = bought_upgrade or item.kind == "Office upgrade"
	stock[index].sold = true
	game.take(item)
	game.happened.emit("buy", {item = item})
	queue_redraw()
	return true


func sell(index: int) -> void:
	game.desk_items.remove_at(index)
	game.clips += SELL_PRICE
	queue_redraw()


func restock_price() -> int:
	return RESTOCK_PRICE + restocks


func restock() -> bool:
	if game.clips < restock_price():
		return false
	game.clips -= restock_price()
	restocks += 1
	fill_shelves()
	queue_redraw()
	return true


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	get_viewport().set_input_as_handled()  # Nothing under the closet gets taps.
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		tap(make_input_local(event).position)


func tap(spot: Vector2) -> void:
	queue_redraw()
	if picked >= 0 or selling >= 0:
		if CARD_BUTTON.has_point(spot):
			if picked >= 0 and not buy(picked):
				return  # The card stays up, saying why not.
			if selling >= 0:
				sell(selling)
		picked = -1
		selling = -1
		return
	for i in stock.size():
		if stock[i].item and not stock[i].sold and _shelf_rect(i).has_point(spot):
			picked = i
			return
	for i in game.desk_items.size():
		if _desk_rect(i).has_point(spot):
			selling = i
			return
	if RESTOCK.has_point(spot):
		restock()
	elif BACK.has_point(spot):
		leave()


func _shelf_rect(index: int) -> Rect2:
	return Rect2(SHELF_SPOTS[index] - Vector2(100, 70), Vector2(200, 190))


func _desk_spot(index: int) -> Vector2:
	var spacing := minf(110.0, 640.0 / game.desk_slots())
	return Vector2(360 + spacing * (index - (game.desk_slots() - 1) / 2.0), DESK_Y)


func _desk_rect(index: int) -> Rect2:
	return Rect2(_desk_spot(index) - Vector2(52, 50), Vector2(104, 115))


# Everything below only draws.

## A paper clip, about 24 by 34 at size 1.
static func draw_clip(canvas: CanvasItem, center: Vector2, size := 1.0, color := Color.WHITE) -> void:
	Ink.picture(canvas, "clip", center, size / 2.0, 0.0, color)


## Your clips, under the memos.
static func draw_count(canvas: CanvasItem, spot: Vector2, count: int) -> void:
	draw_clip(canvas, spot, 1.1)
	Ink.write(canvas, str(count), spot + Vector2(22, 11), 32, Ink.DARK, 2)


## "+4 clips (9 saved)", at the bottom of the drawer.
func draw_drawer_note(canvas: CanvasItem, spot: Vector2) -> void:
	if earned == 0:
		return
	draw_clip(canvas, spot - Vector2(66, 0), 0.9)
	Ink.write(canvas, "+%d" % earned, spot + Vector2(-46, 10), 30, Ink.RED, 3)
	Ink.write(canvas, "you have %d" % game.clips, spot + Vector2(8, 9), 25, Ink.DARK, 1)


func _draw() -> void:
	draw_rect(Page.BEYOND, Doodle.PAPER)  # Solid, so the work page doesn't show through.
	Doodle.notebook_page(self)
	Ink.words(self, "Supply closet", Vector2(330, 54), 58, Ink.DARK, 6)
	draw_count(self, Vector2(576, 54), game.clips)
	var friday: Item = game.friday_boss(game.day / Game.DAYS.size())
	var both: bool = friday is DoubleBoss
	BossDoodles.face(self, friday.bosses[0].title if both else friday.title, Vector2(116, 150), 32)
	var name := "Friday: " + friday.title
	var size := Doodle.fitting_size(name, 30, 500)
	Ink.write(self, name, Vector2(170, 128), size, Ink.RED, 2)
	var about := friday.about.replace("today", "on Friday")
	var about_size := Ink.fit_size(about, Vector2(510, 62), 25, 18)
	var lines := Ink.wrapped(about, 510, about_size)
	for i in lines.size():
		Ink.write(self, lines[i], Vector2(170, 160 + i * about_size * Ink.LINE_GAP), about_size, Ink.BLUE)

	_draw_cupboard()
	for i in stock.size():
		_draw_ware(i)

	Ink.words(self, "Your desk (tap something to sell it)", Vector2(360, 892), 26, Ink.BLUE, 1)
	Ink.picture(self, "shelf", Vector2(60, DESK_Y + DESK_SIZE / 2.0 - 12), 1.0, 0.0, Color.WHITE, Vector2(600.0 / 460.0, 1.0))
	var spacing := _desk_spot(1).x - _desk_spot(0).x
	for i in game.desk_slots():
		if i < game.desk_items.size():
			var title: String = game.desk_items[i].title
			DeskDoodles.desk_item(self, title, _desk_spot(i), DESK_SIZE, i)
			Ink.label(self, title, _desk_spot(i) + Vector2(0, 82), spacing - 8, 22, 17)
		else:
			DeskDoodles.slot(self, _desk_spot(i), DESK_SIZE - 12)

	var can_restock := game.clips >= restock_price()
	Ink.button(self, RESTOCK, "", 30, Color.WHITE, 5)
	Ink.words(self, "Re-stock  %d" % restock_price(), RESTOCK.get_center() - Vector2(18, 0), 34, Ink.DARK if can_restock else Ink.GRAPHITE, 2 if can_restock else 0)
	draw_clip(self, Vector2(RESTOCK.end.x - 34, RESTOCK.get_center().y), 0.9)
	Ink.button(self, BACK, "Back to work", 34, Ink.GREEN, 6)

	if picked >= 0:
		var why := why_not(picked)
		var item: Item = stock[picked].item
		_draw_card(item, why, "Buy for %d" % price_of(item), why == "")
	elif selling >= 0 and selling < game.desk_items.size():
		_draw_card(game.desk_items[selling], "", "Sell for %d" % SELL_PRICE, true)


## A cupboard seen from the front, with three shelves. Its corners and the undersides of the shelves are hatched dark.
func _draw_cupboard() -> void:
	var inside := CUPBOARD.grow(-16)
	Ink.sheet(self, CUPBOARD, Color.WHITE, 201, Ink.DARK, 4.6, 14.0)
	Ink.hatch(self, Rect2(inside.position, Vector2(16, inside.size.y)), Color(Ink.BLUE, 0.7))
	Ink.box(self, inside, Ink.BLUE, 2.8, 205)
	for y in [SHELF_SPOTS[0].y, SHELF_SPOTS[2].y, SHELF_SPOTS[4].y]:
		var plank := Rect2(inside.position.x, y + PLANK_BELOW, inside.size.x, 32)
		if plank.end.y < inside.end.y - 20:
			Ink.hatch(self, Rect2(plank.position + Vector2(0, plank.size.y), Vector2(plank.size.x, 13)), Color(Ink.BLUE, 0.8), "cross")
		draw_rect(plank, Ink.PAPER)
		Ink.hatch(self, plank, Color(Ink.BLUE, 0.3))
		Ink.box(self, plank, Ink.DARK, 3.2, int(y))


## One thing on a shelf, with its name and price tag.
func _draw_ware(index: int) -> void:
	var item: Item = stock[index].item
	if item == null:
		return
	var spot: Vector2 = SHELF_SPOTS[index]
	if stock[index].sold:
		Juice.stamp(self, "SOLD", spot + Vector2(0, 16), -0.12, 0.8, 0.85)
		return
	ItemArt.draw(self, item.kind, item.title, spot + Vector2(0, 1), OBJECT_SIZE, index)
	var name := item.title if item.kind != "Training" else "%s lv %d" % [item.title, item.level + (1 if item in game.courses else 0)]
	Ink.words(self, name, spot + Vector2(0, 64), Doodle.fitting_size(name, 26, 284), Ink.DARK, 2)
	var tag := Rect2(spot + Vector2(-42, PLANK_BELOW - 2), Vector2(84, 36))
	Ink.sheet(self, tag, Color.WHITE, index, Ink.DARK, 2.6, 5.0)
	draw_clip(self, tag.position + Vector2(22, 18), 0.75)
	var price := price_of(item)
	Ink.words(self, str(price), tag.position + Vector2(56, 18), 28, Ink.DARK if game.clips >= price else Ink.RED, 2)


## The index card for a tapped item: what it does, then the button to buy or sell it.
func _draw_card(item: Item, why: String, action: String, ready: bool) -> void:
	draw_rect(Page.BEYOND, Color(Doodle.PAPER, 0.7))
	var middle := CARD.get_center().x
	var top := CARD.position.y
	Ink.sheet(self, CARD, Color.WHITE, 22, Ink.DARK, 3.4, 14.0)
	Ink.line(self, Vector2(CARD.position.x + 4, top + 94), Vector2(CARD.end.x - 4, top + 94), Color(Ink.RED, 0.7), 2.4, 5)
	Ink.words(self, item.title, Vector2(middle, top + 36), Doodle.fitting_size(item.title, 42, CARD.size.x - 40), Ink.DARK, 4)
	Ink.words(self, item.kind, Vector2(middle, top + 74), 24, Ink.BLUE)
	ItemArt.draw(self, item.kind, item.title, Vector2(middle, top + 164), 120, 3)
	Ink.fit_words(self, item.about, Rect2(CARD.position + Vector2(24, 232), Vector2(CARD.size.x - 48, 112)), 30, 20, Ink.DARK, 1)
	if why != "":
		Ink.words(self, why, Vector2(middle, CARD_BUTTON.position.y - 20), Doodle.fitting_size(why, 25, CARD.size.x - 30), Ink.RED, 1)
	if ready:
		Ink.button(self, CARD_BUTTON, action, 34, Ink.GREEN, 7)
	else:
		Ink.sheet(self, CARD_BUTTON, Color.WHITE, 7, Ink.GRAPHITE, 2.4, 0.0)
		Ink.words(self, action, CARD_BUTTON.get_center(), 34, Ink.GRAPHITE)
	Ink.words(self, "tap anywhere else to close", Vector2(middle, CARD.end.y - 22), 22, Ink.BLUE)
