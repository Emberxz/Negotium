extends "res://tests/test_base.gd"
## Paper clips and the Thursday supply closet.


func run_tests() -> void:
	var closet: Closet = game.closet
	check(Closet.clips_for(99, 100) == 0 and Closet.clips_for(100, 100) == 3, "3 clips for a met quota, none for a miss")
	check(Closet.clips_for(350, 100) == 5 and Closet.clips_for(9000, 100) == 6, "+1 per full extra quota, at most +3")
	game.start_day(0)
	game.output = game.day_quota() * 2
	game.end_day()
	check(game.clips == 4 and closet.earned == 4, "ending a day pays clips")
	closet.next_day()
	check(not closet.visible and game.day == 1, "Monday goes straight to Tuesday")

	game.start_day(3)
	game.output = game.day_quota()
	game.end_day()
	closet.next_day()
	check(closet.visible and game.day == 3 and game.offers.is_empty(), "the closet opens after Thursday")
	var kinds: Array = closet.stock.map(func(ware): return ware.item.kind)
	check(kinds[0] == "Desk item" and kinds[1] == "Desk item" and kinds[3] == "Special paper"
			and kinds[4] == "Office upgrade", "5 things on the shelves")

	game.clips = 100
	game.desk_items.assign(["Stapler", "Coffee Mug", "Magnet", "Calculator", "Houseplant"].map(item))
	closet.fill_shelves()
	check(not closet.buy(0), "a full desk can't buy a desk item")
	closet.tap(closet._desk_spot(0))
	closet.tap(Closet.CARD_BUTTON.get_center())
	check(game.desk_items.size() == 4 and game.clips == 100 + Closet.SELL_PRICE, "selling from your desk makes room")
	var wanted: String = closet.stock[0].item.title
	closet.tap(Closet.SHELF_SPOTS[0])
	closet.tap(Closet.CARD_BUTTON.get_center())
	check(game.desk_items[-1].title == wanted and game.clips == 103 - 6, "tap it, then Buy")
	check(closet.buy(4), "one upgrade can be bought")
	closet.fill_shelves()
	check(not closet.buy(4), "but only one a visit")
	var before := game.clips
	check(closet.restock() and closet.restock() and game.clips == before - 2 - 3, "re-stocking costs more each time")
	game.clips = 0
	check(not closet.buy(3) and not closet.restock(), "no clips, no buying")
	game.upgrades.append(item("Bulk Discount"))
	check(closet.price_of(item("Stapler")) == 5, "Bulk Discount takes a quarter off")
	check(closet.price_of(item("Rush Order")) < Closet.PRICES["Memo"], "memos are cheaper too")
	closet.tap(Closet.BACK.get_center())
	check(not closet.visible and game.day == 4, "Back to work starts Friday")
	game.start_run()
	check(game.clips == 0, "a new run starts with no clips")
