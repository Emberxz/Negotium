extends Item
## The dot build: dot merges are worth their full number and a bonus on top, not a tenth.

const BONUS := 10


func _init() -> void:
	title = "Magnifying Glass"
	tags = ["dots"]
	kind = "Desk item"
	about = "Dot merges score their full number +%d" % BONUS


func merge_points(_game: Game, ball: Ball, points: int) -> int:
	return ball.number + BONUS if ball.dot else points
