extends Item
## Special paper, from AW: a gear that grabs the balls it lands on and spins them around itself, once.
## When one of them merges, or after one full turn, it stops and becomes a plain ball. See Game._spin_gears.


func _init() -> void:
	title = "Gear"
	kind = "Special paper"
	about = "Grabs the balls it lands on and spins them around itself -AW"
