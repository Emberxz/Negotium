extends Item
## The big ball build: Synergy grows with the biggest number in the bin.

const PER_STEP := 0.2  # For each doubling above 1.


func _init() -> void:
	title = "Paperweight"
	tags = ["big"]
	kind = "Desk item"
	about = "+%s Synergy for each doubling of your biggest ball" % PER_STEP


func synergy_add(game: Game) -> float:
	var biggest := 1
	for ball in game.get_balls():
		if not ball.junk:
			biggest = maxi(biggest, ball.number)
	return PER_STEP * roundi(log(biggest) / log(2))
