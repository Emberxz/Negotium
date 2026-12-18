class_name Catalog
## Every item, office upgrade, and boss in the game. To add one, make its file and list it here.

const ITEMS := [
	# Items that change how you play.
	preload("res://game/items/magnet.gd"),
	preload("res://game/items/copy_machine.gd"),
	preload("res://game/items/org_chart.gd"),
	preload("res://game/items/wild_sticky_note.gd"),
	preload("res://game/items/paper_airplane.gd"),
	# Items that build your score.
	preload("res://game/items/coffee_mug.gd"),
	preload("res://game/items/stapler.gd"),
	preload("res://game/items/houseplant.gd"),
	preload("res://game/items/shred.gd"),
	preload("res://game/items/rush_order.gd"),
	# Training.
	preload("res://game/items/filing_101.gd"),
	preload("res://game/items/spreadsheet_training.gd"),
	preload("res://game/items/leadership_seminar.gd"),
]

# Office upgrades last the whole run. Bulk Discount waits for the supply closet.
const UPGRADES := [
	preload("res://game/upgrades/bigger_desk.gd"),
	preload("res://game/upgrades/second_inbox.gd"),
	preload("res://game/upgrades/paper_supply_contract.gd"),
	preload("res://game/upgrades/window_office.gd"),
]

# Each run picks one of these at random for each Friday, never the same one twice.
const BOSSES := [
	preload("res://game/bosses/budget_cuts.gd"),
	preload("res://game/bosses/reply_all.gd"),
	preload("res://game/bosses/paper_jam.gd"),
	preload("res://game/bosses/the_merger.gd"),
	preload("res://game/bosses/desk_fan.gd"),
	preload("res://game/bosses/it_outage.gd"),
	preload("res://game/bosses/coffee_spill.gd"),
	preload("res://game/bosses/paperwork_pileup.gd"),
]


## A fresh copy of every item, so each run starts with no levels or counters carried over.
static func new_items(scripts := ITEMS) -> Array[Item]:
	var items: Array[Item] = []
	for script in scripts:
		items.append(script.new())
	return items
