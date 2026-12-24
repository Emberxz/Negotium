extends SceneTree
## What every test file shares: a save of its own, a game to test on, checks, and the exit code.
## A new test file extends this and fills in run_tests(). tests/run_all.sh runs them all at once.

var failures := 0
var game: Game


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	Career.save_path = "user://test_%s_%d.cfg" % [get_script().resource_path.get_file().get_basename(), OS.get_process_id()]  # Never the player's save, nor another test run's.
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Career.save_path))
	game = load("res://game/main.tscn").instantiate()
	root.size = Vector2i(Page.SIZE)  # A headless window is a tiny square, which would move the page sideways.
	root.add_child(game)
	await process_frame
	game.side.offering = false
	game.start_run()
	await run_tests()
	game.free()  # It saves the run as it goes, which would leave a file behind.
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Career.save_path))
	print("ALL PASSED" if failures == 0 else "%d FAILED" % failures)
	quit(1 if failures else 0)


## The checks themselves.
func run_tests() -> void:
	pass


func check(passed: bool, what: String) -> void:
	print(("PASS  " if passed else "FAIL  ") + what)
	if not passed:
		failures += 1


## A fresh item, boss or office upgrade with this title.
func item(title: String) -> Item:
	for each in Catalog.new_items() + Catalog.new_items(Catalog.UPGRADES) + Catalog.new_items(Catalog.BOSSES):
		if each.title == title:
			return each
	return null


## Waits until this is true, for up to 5 seconds of game time.
func wait_for(ready: Callable) -> void:
	for i in 300:
		if ready.call():
			return
		await physics_frame


## Two balls of this number side by side on the bin's floor, which merge in a moment.
func spawn_twins(number: int) -> void:
	game.spawn_ball(number, Vector2(360 - Ball.radius_for(number), Game.BIN_BOTTOM - 40))
	game.spawn_ball(number, Vector2(360 + Ball.radius_for(number), Game.BIN_BOTTOM - 40))
