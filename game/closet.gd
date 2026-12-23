class_name Closet
extends Node2D
## Paper clips and the supply closet. You earn clips for every met quota, and after Thursday's drawer the
## closet opens: a wooden cupboard where you spend them, sell desk items back, and re-stock the shelves.
## The clips themselves are Game.clips. This node only draws when something on it changes.

const EARNED := 3  # Clips for meeting a quota.
const MOST_EXTRA := 3  # Plus 1 for every full extra quota scored, up to this many.
const PRICES := {"Desk item": 6, "Memo": 3, "Training": 5, "Special paper": 4, "Office upgrade": 12}
const SELL_PRICE := 3
const RESTOCK_PRICE := 2  # Goes up by 1 each time in the same visit.
const DISCOUNT := 0.75  # Bulk Discount.
const DESK_STOCK := 2  # Desk items on the top shelf.

const WOOD := Color("e6c999")
const WOOD_DARK := Color("c9a46c")
const INSIDE := Color("f3e6cd")
const TAG := Color("fff3d1")
const CUPBOARD := Rect2(40, 230, 640, 626)
const SHELF_SPOTS := [Vector2(200, 310), Vector2(520, 310), Vector2(200, 510), Vector2(520, 510), Vector2(360, 705)]
const OBJECT_SIZE := 110.0
const PLANK_BELOW := 84.0  # From an object's middle to the top of the shelf under it.
const DESK_Y := 965.0
const DESK_SIZE := 84.0
const RESTOCK := Rect2(60, 1130, 250, 72)
const BACK := Rect2(410, 1130, 250, 72)
const CARD := Rect2(130, 360, 460, 440)
const CARD_BUTTON := Rect2(250, 696, 220, 66)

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
		game.clips += earned


## Clips for a day's score. Nothing for a missed quota (a Golden Parachute day).
static func clips_for(score: int, quota: int) -> int:
	if score < quota:
		return 0
	return EARNED + clampi(score / maxi(quota, 1) - 1, 0, MOST_EXTRA)


## Moves on after the drawer: Thursday night goes by way of the closet.
func next_day() -> void:
	if game.day % Game.DAYS.size() == Game.DAYS.size() - 2:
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
	var all := Catalog.new_items()
	all.shuffle()
	var desk := all.filter(func(item): return item.kind == "Desk item" \
			and not game.desk_items.any(func(owned): return owned.title == item.title))
	var course_or_memo := all.filter(func(item): return item.kind == ("Memo" if randf() < 0.5 else "Training"))
	if course_or_memo.is_empty():
		course_or_memo = all.filter(func(item): return item.kind in ["Memo", "Training"])
	var papers := all.filter(func(item): return item.kind == "Special paper")
	var upgrades := Catalog.new_items(Catalog.UPGRADES).filter(func(item): return not game.owns(item.title) \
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
	return ceili(price * DISCOUNT) if game.owns("Bulk Discount") else price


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

## A little bent-wire paper clip, about 14 by 34 at size 1.
static func draw_clip(canvas: CanvasItem, center: Vector2, size := 1.0, color := Doodle.INK) -> void:
	var path := PackedVector2Array()
	# Down the outer wire, round the bottom, up, round the top, and back down into the middle.
	path.append(center + Vector2(7, -8) * size)
	for i in 7:
		path.append(center + (Vector2(0, 10) + Vector2.from_angle(PI * i / 6.0) * 7) * size)
	for i in 7:
		path.append(center + (Vector2(-2, -12) + Vector2.from_angle(PI + PI * i / 6.0) * 5) * size)
	for i in 7:
		path.append(center + (Vector2(0, 7) + Vector2.from_angle(PI * i / 6.0) * 3) * size)
	path.append(center + Vector2(3, -8) * size)
	canvas.draw_polyline(path, color, maxf(1.5, 2.0 * size), true)


## Your clips, beside the score.
static func draw_count(canvas: CanvasItem, spot: Vector2, count: int) -> void:
	draw_clip(canvas, spot, 0.8)
	Doodle.text(canvas, str(count), spot + Vector2(28, 0), 22, Doodle.INK)


## "+4 clips, 9 saved", at the bottom of the drawer.
func draw_drawer_note(canvas: CanvasItem, spot: Vector2) -> void:
	if earned == 0:
		return
	draw_clip(canvas, spot, 0.9)
	Doodle.text(canvas, "+%d clips  (%d saved)" % [earned, game.clips], spot + Vector2(110, 0), 20, Doodle.INK)


func _draw() -> void:
	draw_rect(Rect2(0, 0, 720, 1280), Doodle.PAPER)  # Solid, so the work page doesn't show through.
	Doodle.notebook_page(self)
	Doodle.text(self, "The supply closet", Vector2(360, 62), 46, Doodle.INK)
	var friday: Item = game.week_bosses[game.day / Game.DAYS.size()]
	Doodle.text(self, "Friday's boss: " + friday.title, Vector2(360, 114), 24, Doodle.RED_PEN)
	draw_multiline_string(Doodle.font(), Vector2(80, 148), friday.about, HORIZONTAL_ALIGNMENT_CENTER, 560, 18, 2, Doodle.PENCIL)
	draw_clip(self, Vector2(262, 200), 1.1)
	Doodle.text(self, "%d paper clip%s" % [game.clips, "" if game.clips == 1 else "s"], Vector2(378, 200), 28, Doodle.INK)

	_draw_cupboard()
	for i in stock.size():
		_draw_ware(i)

	Doodle.text(self, "Your desk  (tap to sell)", Vector2(360, 892), 22, Doodle.PENCIL)
	for i in game.desk_slots():
		if i < game.desk_items.size():
			var title: String = game.desk_items[i].title
			DeskDoodles.desk_item(self, title, _desk_spot(i), DESK_SIZE, i)
			Doodle.text(self, title, _desk_spot(i) + Vector2(0, 58 + (i % 2) * 20), Doodle.fitting_size(title, 16, 150), Doodle.INK)
		else:
			Doodle.sticky_note(self, _desk_spot(i), DESK_SIZE - 12, "", i)

	_draw_button(RESTOCK, "Re-stock  %d" % restock_price(), Color.WHITE, game.clips >= restock_price())
	draw_clip(self, RESTOCK.position + Vector2(RESTOCK.size.x - 30, 36), 0.8)
	_draw_button(BACK, "Back to work", Doodle.HIGHLIGHTERS[1], true)

	if picked >= 0:
		var why := why_not(picked)
		var item: Item = stock[picked].item
		_draw_card(item, why, "Buy for %d" % price_of(item), why == "")
	elif selling >= 0 and selling < game.desk_items.size():
		_draw_card(game.desk_items[selling], "", "Sell for %d" % SELL_PRICE, true)


## A wooden cupboard with its two doors swung open and three shelves.
func _draw_cupboard() -> void:
	draw_rect(Rect2(CUPBOARD.position + Vector2(8, 10), CUPBOARD.size), Doodle.SHADOW)
	draw_rect(CUPBOARD, WOOD)
	draw_rect(CUPBOARD.grow(-18), INSIDE)
	_box(CUPBOARD, 201)
	_box(CUPBOARD.grow(-18), 205)
	for y in [SHELF_SPOTS[0].y, SHELF_SPOTS[2].y, SHELF_SPOTS[4].y]:
		var plank := Rect2(CUPBOARD.position.x + 18, y + PLANK_BELOW, CUPBOARD.size.x - 36, 30)
		draw_rect(Rect2(plank.position + Vector2(0, plank.size.y), Vector2(plank.size.x, 10)), Doodle.SHADOW)
		draw_rect(plank, WOOD_DARK)
		_box(plank, int(y))
	for x in [CUPBOARD.position.x + 4, CUPBOARD.end.x - 18]:  # Door hinges.
		for y in [CUPBOARD.position.y + 70, CUPBOARD.end.y - 110]:
			draw_rect(Rect2(x, y, 14, 40), Color("9aa0a8"))
			_box(Rect2(x, y, 14, 40), int(x + y))


func _box(box: Rect2, seed: int) -> void:
	var corners := [box.position, Vector2(box.end.x, box.position.y), box.end, Vector2(box.position.x, box.end.y)]
	for i in 4:
		Doodle.line(self, corners[i], corners[(i + 1) % 4], Doodle.INK, 2.5, seed + i)


## One thing on a shelf, with its name and price tag.
func _draw_ware(index: int) -> void:
	var item: Item = stock[index].item
	if item == null:
		return
	var spot: Vector2 = SHELF_SPOTS[index]
	if stock[index].sold:
		Doodle.text(self, "sold", spot + Vector2(0, 30), 26, Doodle.PENCIL)
		return
	draw_item(item, spot, OBJECT_SIZE, index)
	var name := item.title if item.kind != "Training" else "%s lv %d" % [item.title, item.level + (1 if item in game.courses else 0)]
	var size := Doodle.fitting_size(name, 19, 250)
	var wide := Doodle.font().get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x + 14
	draw_rect(Rect2(spot + Vector2(-wide / 2.0, 58), Vector2(wide, 24)), Color.WHITE)
	Doodle.text(self, name, spot + Vector2(0, 70), size, Doodle.INK)
	var tag := Rect2(spot + Vector2(-34, PLANK_BELOW + 1), Vector2(68, 30))
	draw_rect(tag, TAG)
	draw_rect(tag, Doodle.INK, false, 1.5)
	draw_clip(self, tag.position + Vector2(18, 15), 0.65)
	var price := price_of(item)
	Doodle.text(self, str(price), tag.position + Vector2(46, 15), 21, Doodle.INK if game.clips >= price else Doodle.RED_PEN)
	var hint := item.goes_with(game.owned_items())
	Doodle.text(self, hint, spot + Vector2(0, PLANK_BELOW + 42), Doodle.fitting_size(hint, 16, 280), Color("6b6b6b"))


## The thing itself: desk items and memos as drawn on the desk, paper as paper.
func draw_item(item: Item, spot: Vector2, size: float, seed: int) -> void:
	match item.kind:
		"Desk item": DeskDoodles.desk_item(self, item.title, spot, size, seed)
		"Memo": DeskDoodles.memo(self, spot, size * 0.9, item.title, seed)
		"Special paper": game._draw_paper(self, spot, 2, item.title, size / 75.0, seed)
		"Training":  # A certificate with a red seal.
			var sheet := Rect2(spot - Vector2(0.5, 0.36) * size, Vector2(1.0, 0.72) * size)
			draw_rect(sheet, Color.WHITE)
			_box(sheet, seed)
			for y in [-0.18, -0.04, 0.1]:
				draw_line(spot + Vector2(-0.36, y) * size, spot + Vector2(0.2, y) * size, Color(Doodle.INK, 0.5), 2.0)
			draw_circle(spot + Vector2(0.3, 0.2) * size, size * 0.12, Doodle.RED_PEN)
		_:  # An office upgrade: a rolled-out plan with a star on it.
			var plan := Rect2(spot - Vector2(0.55, 0.4) * size, Vector2(1.1, 0.8) * size)
			draw_rect(plan, Doodle.HIGHLIGHTERS[4])
			_box(plan, seed)
			var star := PackedVector2Array()
			for i in 11:
				star.append(spot + Vector2.from_angle(-PI / 2 + TAU * i / 10.0) * size * (0.28 if i % 2 == 0 else 0.12))
			draw_colored_polygon(star.slice(0, 10), Doodle.GOLD)
			draw_polyline(star, Doodle.INK, 2.0, true)


func _draw_button(box: Rect2, words: String, fill: Color, ready: bool) -> void:
	draw_rect(Rect2(box.position + Vector2(4, 5), box.size), Doodle.SHADOW)
	draw_rect(box, fill)
	draw_rect(box, Doodle.INK, false, 2.5)
	Doodle.text(self, words, box.get_center(), 28, Doodle.INK if ready else Doodle.PENCIL)


## The index card for a tapped item: what it does, then the button to buy or sell it.
func _draw_card(item: Item, why: String, action: String, ready: bool) -> void:
	draw_rect(Rect2(0, 0, 720, 1280), Color(Doodle.PAPER, 0.65))
	draw_rect(Rect2(CARD.position + Vector2(5, 6), CARD.size), Doodle.SHADOW)
	draw_rect(CARD, Color.WHITE)
	draw_rect(CARD, Doodle.INK, false, 2.0)
	draw_line(CARD.position + Vector2(0, 84), CARD.position + Vector2(CARD.size.x, 84), Doodle.MARGIN_LINE, 2.0)
	Doodle.text(self, item.title, CARD.position + Vector2(230, 32), 32, Doodle.INK)
	Doodle.text(self, item.kind, CARD.position + Vector2(230, 66), 18, Doodle.PENCIL)
	draw_item(item, CARD.position + Vector2(230, 150), 100, 3)
	draw_multiline_string(Doodle.font(), CARD.position + Vector2(24, 236), item.about, HORIZONTAL_ALIGNMENT_CENTER,
			CARD.size.x - 48, 22, -1, Doodle.INK)
	if why != "":
		Doodle.text(self, why, Vector2(360, CARD_BUTTON.position.y - 20), Doodle.fitting_size(why, 19, 420), Doodle.RED_PEN)
	_draw_button(CARD_BUTTON, action, Doodle.HIGHLIGHTERS[1] if ready else Color.WHITE, ready)
	Doodle.text(self, "tap anywhere else to close", Vector2(360, CARD.end.y - 18), 17, Doodle.PENCIL)
