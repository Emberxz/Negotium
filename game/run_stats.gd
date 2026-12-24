class_name RunStats
extends Node
## Counts what happens during a run, for the report at the end and for awards. Listens to Game.happened.

var papers := 0
var merges := 0
var misses := 0
var biggest := 1  # The biggest number made, not counting dots.
var longest_chain := 0
var clock_outs := 0
var bought := 0  # Things bought from the supply closet.
var best_day := ""  # The day with the highest score, like "Week 2 Friday".
var best_score := 0
var days := []  # Every day's {score, quota} so far, for the report's graph.
var game: Game


func _ready() -> void:
	game = get_parent()
	game.happened.connect(_on_happened)


## Back to zero for a new run.
func clear() -> void:
	papers = 0
	merges = 0
	misses = 0
	biggest = 1
	longest_chain = 0
	clock_outs = 0
	bought = 0
	best_day = ""
	best_score = 0
	days.clear()


func _on_happened(what: String, info: Dictionary) -> void:
	match what:
		"day_start":
			if info.day == 0:
				clear()
		"throw": papers += 1
		"miss": misses += 1
		"clock_out": clock_outs += 1
		"buy": bought += 1
		"merge":
			merges += 1
			longest_chain = maxi(longest_chain, info.chain)
			if not info.ball.dot:
				biggest = maxi(biggest, info.ball.number)
		"day_over":
			_log_day()
		"run_over":
			if not info.won:
				_log_day()  # A won run's last day was already logged by day_over.


func _log_day() -> void:
	var score := game.final_score()
	days.append({score = score, quota = game.day_quota()})
	if score > best_score:
		best_score = score
		best_day = game.day_name(game.day)
