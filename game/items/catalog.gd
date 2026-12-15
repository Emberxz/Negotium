class_name Catalog
## Every item in the game. To add one, make its file in this folder and list it here.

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


## A fresh copy of every item, so each run starts with no levels or counters carried over.
static func new_items() -> Array[Item]:
	var items: Array[Item] = []
	for script in ITEMS:
		items.append(script.new())
	return items
