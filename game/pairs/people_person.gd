extends Pair
## Perfect pair: Rolodex and Stress Ball. Knows everyone, stays calm.

const LINKS := 3
const PAPERS := 2


func _init() -> void:
	super()
	title = "People Person"
	needs = ["Rolodex", "Stress Ball"]
	about = "The first chain of 3 each day: +2 papers"


func on_merge(game: Game, _ball: Ball, _parts: Array) -> void:
	if game.chain == LINKS and count_today("chains") == 1:
		game.add_papers(PAPERS)
