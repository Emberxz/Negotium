extends Item
## The paper clip build: clips you hold back from the supply closet count toward your score.

const PER_CLIP := 0.05


func _init() -> void:
	title = "Penny Jar"
	kind = "Desk item"
	about = "+%s Synergy for each paper clip you've saved" % PER_CLIP


func synergy_add(game: Game) -> float:
	return PER_CLIP * game.clips
