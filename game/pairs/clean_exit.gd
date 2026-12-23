extends Pair
## Perfect pair: Neat Freak and Closing Time. Desk clear, coat on.

const CLIPS := 2


func _init() -> void:
	super()
	title = "Clean Exit"
	needs = ["Neat Freak", "Closing Time"]
	about = "Clocking out early: +2 clips"


func on_clock_out(game: Game) -> void:
	game.clips += CLIPS
