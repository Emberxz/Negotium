class_name Item
extends RefCounted
## One thing you can take from the drawer, or a Friday boss. Each lives in its own small file
## and only fills in the game moments it cares about. Every moment here does nothing by default.

var title := ""
var kind := ""  # "Desk item", "Memo", "Special paper", "Training", "Office upgrade", or "Boss".
var about := ""  # One short line saying what it does, shown in the drawer.
## Which builds this is part of: "dots", "chains", "clips", "big" or "small". Items that share one get a
## "goes with" hint in the drawer and the supply closet, so a new item joins in just by naming a tag.
var tags: Array[String] = []
var level := 1  # Only Training uses this. Taking a course again raises its level.
var today := {}  # Counts for "every Nth" effects. The game clears them every morning, so they never carry over.


## "perfect pair: Stapler" if you own this item's other half, "goes with Hole Punch" if something you own is
## part of the same build, or "".
func goes_with(owned: Array) -> String:
	for pair in Catalog.new_items(Catalog.PAIRS):
		for other in owned:
			if other.title != title and other.title == pair.partner(title):
				return "perfect pair: " + other.title
	for other in owned:
		if other.title != title and tags.any(func(tag): return tag in other.tags):
			return "goes with " + other.title
	return ""


## Adds one to today's count for this key and returns the new count. Starts over every day.
func count_today(key: Variant) -> int:
	today[key] = today.get(key, 0) + 1
	return today[key]


## A new day starts.
func on_day_start(_game: Game) -> void:
	pass


## You clocked out early.
func on_clock_out(_game: Game) -> void:
	pass


## A paper was just thrown.
func on_throw(_game: Game) -> void:
	pass


## A thrown paper went into the bin and became this ball.
func on_land(_game: Game, _ball: Ball) -> void:
	pass


## Two balls are merging into a ball of this number. Return the number it should really be.
func merge_number(_game: Game, number: int) -> int:
	return number


## Two balls (parts) just merged into this one. The parts are already on their way out of the bin.
func on_merge(_game: Game, _ball: Ball, _parts: Array) -> void:
	pass


## What a ball's merge scores before the chain, given what it would score without this item.
func merge_points(_game: Game, _ball: Ball, points: int) -> int:
	return points


## Extra added to the chain multiplier.
func chain_bonus() -> int:
	return 0


## Every physics step while a day is going.
func on_physics(_game: Game, _delta: float) -> void:
	pass


## How long a chain waits for the next merge, given how long it would wait without this item.
func chain_seconds(_game: Game, seconds: float) -> float:
	return seconds


## What this desk item adds to Synergy, before anything multiplies it.
func synergy_add(_game: Game) -> float:
	return 0.0


## What this desk item multiplies Synergy by.
func synergy_times(_game: Game) -> float:
	return 1.0


## Training only: a bonus at this course's level. It doubles every level: x1, x2, x4, x8.
func at_level(bonus: float) -> float:
	return bonus * pow(2, level - 1)


## The words on this item's sticky note.
func label() -> String:
	return title


## Bosses only: whether papers hide their numbers until they land.
func hides_numbers() -> bool:
	return false


## Bosses only: how far the wind pushes each throw sideways, in pixels. Negative blows left.
func wind() -> float:
	return 0.0


## Bosses only: whether the aiming line is hidden while you swipe.
func hides_aim() -> bool:
	return false


## Bosses only: what each merge's own points are multiplied by.
func merge_times() -> float:
	return 1.0


## Bosses only: how many of your newest desk items do nothing today.
func desk_items_off() -> int:
	return 0


## Bosses only: whether something covers the bin right now, so paper bounces off.
func bin_closed() -> bool:
	return false


## Memos only: what happens when you tap it. A memo is used up after this.
func use(_game: Game) -> void:
	pass
