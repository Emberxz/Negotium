extends Item
## Office upgrade: the supply closet is cheaper. See Closet.price_of.


func _init() -> void:
	title = "Bulk Discount"
	kind = "Office upgrade"
	about = "Supply closet items cost 25% less"
