extends Item
## No drawer. You buy everything yourself, every night. See Closet.next_day.

const PAY := 2  # More clips for every met quota.


func _init() -> void:
	title = "Freelance"
	kind = "Contract"
	about = "No drawer. The supply closet opens every night, and quotas pay 2 more clips"
	goal = "full_desk"
