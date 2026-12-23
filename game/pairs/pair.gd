class_name Pair
extends Item
## Two particular desk items that do something extra while they're both on your desk. It works like any other
## item, so it fills in the same moments, but it takes no slot. To add one, make its file and list it in Catalog.PAIRS.

const PREFIX := "pair:"  # Before a pair's title in the save's list of finds.
const HINT := "perfect pair: "  # Starts the drawer's hint for something that completes a pair.

var needs: Array[String] = []  # The titles of the two desk items.


func _init() -> void:
	kind = "Perfect pair"


## Whether both of its items are on this desk.
func complete(desk: Array[Item]) -> bool:
	return needs.all(func(title): return desk.any(func(item): return item.title == title))


## The other half, if this item is one of the two. "" if it isn't.
func partner(title: String) -> String:
	return needs[1 - needs.find(title)] if title in needs else ""
