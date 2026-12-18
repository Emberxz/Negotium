extends Item
## Friday boss: the day starts with blank scrap paper on the bin floor. It has no number, so it never merges.

const JUNK := 3
const SIZE := 8  # Each scrap takes up as much room as an 8.


func _init() -> void:
	title = "Paperwork Pileup"
	kind = "Boss"
	about = "The bin starts with %d scraps that never merge" % JUNK


func on_day_start(game: Game) -> void:
	var radius := Ball.radius_for(SIZE)
	for i in JUNK:
		var x := lerpf(Game.BIN_BOTTOM_LEFT + radius, Game.BIN_BOTTOM_RIGHT - radius, i / (JUNK - 1.0))
		game.spawn_ball(1, Vector2(x, Game.BIN_BOTTOM - radius), SIZE).junk = true
