extends Item
## Friday boss: no aiming line while you swipe. You throw by feel.


func _init() -> void:
	title = "IT Outage"
	kind = "Boss"
	about = "No aiming line today"


func hides_aim() -> bool:
	return true
