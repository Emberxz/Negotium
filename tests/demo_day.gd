extends SceneTree
## Plays Monday by itself with slightly random throws and saves screenshots to test_screenshots/.
## Run (needs a window, not --headless): godot --path . -s tests/demo_day.gd

const SCREENSHOT_AFTER_THROWS := [1, 6, 12]
const GRAVITY := 980.0
const FLIGHT_SECONDS := 1.2

var game: Node2D
var shots := 0
var folder := ProjectSettings.globalize_path("res://test_screenshots")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	game = load("res://game/main.tscn").instantiate()
	root.add_child(game)
	await create_timer(0.5).timeout
	await _screenshot("start")

	for throw_number in range(1, game.PAPERS_PER_DAY + 1):
		game.throw(_aim_at_bin())
		await create_timer(1.6).timeout
		if throw_number in SCREENSHOT_AFTER_THROWS:
			await _screenshot("after_throw_%d" % throw_number)

	await create_timer(game.SECONDS_TO_SETTLE).timeout
	await _screenshot("end_of_day")
	print("Monday: output %d, quota %d -> %s" % [game.output, game.DAILY_QUOTAS[0], game.message])
	quit()


## The speed that lands a paper near the middle of the bin, plus a little randomness like a real swipe.
func _aim_at_bin() -> Vector2:
	var target := Vector2((game.BIN_LEFT + game.BIN_RIGHT) / 2.0 + randf_range(-90, 90), game.BIN_TOP)
	var distance: Vector2 = target - game.THROW_SPOT
	return Vector2(distance.x / FLIGHT_SECONDS,
			(distance.y - 0.5 * GRAVITY * FLIGHT_SECONDS * FLIGHT_SECONDS) / FLIGHT_SECONDS)


func _screenshot(label: String) -> void:
	await RenderingServer.frame_post_draw
	shots += 1
	root.get_texture().get_image().save_png(folder.path_join("%02d_%s.png" % [shots, label]))
