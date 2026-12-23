extends Item
## Friday boss: every merge scores half. Landing papers still scores in full.


func _init() -> void:
	title = "The Audit"
	kind = "Boss"
	about = "Merges score half today"


func merge_times() -> float:
	return 0.5
