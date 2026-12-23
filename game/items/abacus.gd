extends Item
## The many-small build: every little paper left in the bin counts, tiny dots too.

const PER_BALL := 0.1
const BIGGEST := 2


func _init() -> void:
	title = "Abacus"
	tags = ["small"]
	kind = "Desk item"
	about = "+%s Synergy for each 1 and 2 in the bin" % PER_BALL


func synergy_add(game: Game) -> float:
	return PER_BALL * game.get_balls().filter(func(ball): return ball.number <= BIGGEST and not ball.junk).size()
