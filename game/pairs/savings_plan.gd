extends Pair
## Perfect pair: Piggy Bank and Penny Jar. Money makes money.

const NUMBER := 16
const CLIPS := 2


func _init() -> void:
	super()
	title = "Savings Plan"
	needs = ["Piggy Bank", "Penny Jar"]
	about = "The first 16 you make each day: +2 clips"


func on_merge(game: Game, ball: Ball, _parts: Array) -> void:
	if ball.number >= NUMBER and not ball.dot and count_today("made") == 1:
		game.clips += CLIPS
		game._add_effect("+%d clips" % CLIPS, ball.position, Doodle.INK)
