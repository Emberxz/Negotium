class_name Pair
extends Item
## Two particular desk items that do something extra while they're both on your desk. It works like any other
## item, so it fills in the same moments, but it takes no slot. Nothing in the game
## says which items pair up until you've had both. To add one, make its file and list it in Catalog.PAIRS.

const PREFIX := "pair:"  # Before a pair's title in the save's list of finds.

var needs: Array[String] = []  # The titles of the two desk items.


func _init() -> void:
	kind = "Perfect pair"


## Whether both of its items are on this desk.
func complete(desk: Array[Item]) -> bool:
	return needs.all(func(title): return desk.any(func(item): return item.title == title))
