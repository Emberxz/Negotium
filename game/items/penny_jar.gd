extends Item
## The paper clip build: clips you hold back from the supply closet count toward your score.

const PER_CLIP := 0.05
const MOST_CLIPS := 30  # +1.5 at most. Without it a hoarder had +3.7 by week 3, far more than any other item.


func _init() -> void:
	title = "Penny Jar"
	tags = ["clips"]
	kind = "Desk item"
	about = "+%s Synergy per saved paper clip, up to %d clips" % [PER_CLIP, MOST_CLIPS]


func synergy_add(game: Game) -> float:
	return PER_CLIP * mini(game.clips, MOST_CLIPS)
