extends Pair
## Perfect pair: Newton's Cradle and Metronome. They tick together.

const LONGER := 2.0


func _init() -> void:
	super()
	title = "Perfect Rhythm"
	needs = ["Newton's Cradle", "Metronome"]
	about = "Chains last 2 seconds longer"


func chain_seconds(_game: Game, seconds: float) -> float:
	return seconds + LONGER
