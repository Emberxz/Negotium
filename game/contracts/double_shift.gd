extends Item
## Twice the bosses for twice the upgrades. See Game.start_day and Game.boss_pays.

const QUOTA := 1.1


func _init() -> void:
	title = "Double Shift"
	kind = "Contract"
	about = "A boss every Wednesday too, and every boss gives an upgrade. Quotas +10%"
	goal = "first_month"
