class_name Item
extends RefCounted
## One thing you can take from the drawer. Each item lives in its own small file in this folder
## and only fills in the game moments it cares about. Every moment here does nothing by default.

var title := ""
var kind := ""  # "Desk item", "Memo", "Special paper", or "Training".
var about := ""  # One short line saying what it does, shown in the drawer.
var level := 1  # Only Training uses this. Taking a course again raises its level.


## A new day starts.
func on_day_start(_game: Game) -> void:
	pass


## A thrown paper went into the bin and became this ball.
func on_land(_game: Game, _ball: Ball) -> void:
	pass


## Two balls just merged into this one.
func on_merge(_game: Game, _ball: Ball) -> void:
	pass


## Every physics step while a day is going.
func on_physics(_game: Game, _delta: float) -> void:
	pass


## How much this desk item adds to Synergy.
func synergy(_game: Game) -> float:
	return 0.0


## Memos only: what happens when you tap it. A memo is used up after this.
func use(_game: Game) -> void:
	pass
