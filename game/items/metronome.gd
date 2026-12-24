extends Item
## The chain build: chain multipliers start a step higher, so even a lone merge scores x2.


func _init() -> void:
	title = "Metronome"
	kind = "Desk item"
	about = "Every merge's chain multiplier is 1 higher"


func chain_bonus() -> int:
	return 1
