extends Item
## Three matching balls touching merge two steps up: three 2s become an 8.

var _merging := false  # True while this item does its own merge, so that merge doesn't set it off again.


func _init() -> void:
	title = "Org Chart"
	kind = "Desk item"
	about = "Three matching balls touching jump two steps up"


func on_merge(game: Game, ball: Ball) -> void:
	if _merging:
		return
	# The two balls that just merged were each half this number. The new ball sits between where they were,
	# so a third one that was touching them is now up to one ball's width away.
	var half := ball.number / 2
	for other in game.get_balls():
		if other != ball and other.number == half and game.touching(ball, other, Ball.radius_for(half)):
			_merging = true
			game.combine(ball, other, ball.number * 2)
			_merging = false
			return
