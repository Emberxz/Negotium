extends Item
## The many-small build: variety pays. Synergy for every different number in the bin.

const PER_NUMBER := 0.15


func _init() -> void:
	title = "Rolodex"
	tags = ["small"]
	kind = "Desk item"
	about = "+%s Synergy for each different number in the bin" % PER_NUMBER


func synergy_add(game: Game) -> float:
	var numbers := {}
	for ball in game.get_balls():
		if not ball.junk:
			numbers[ball.number] = true
	return PER_NUMBER * numbers.size()
