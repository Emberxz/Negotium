extends "res://tests/test_base.gd"
## Penny Jar stops counting clips at its limit.


func run_tests() -> void:
	var jar := item("Penny Jar")
	game.clips = 74
	check(jar.synergy_add(game) == jar.PER_CLIP * jar.MOST_CLIPS, "74 clips count as %d" % jar.MOST_CLIPS)
	game.clips = 10
	check(jar.synergy_add(game) == jar.PER_CLIP * 10, "fewer count in full")
