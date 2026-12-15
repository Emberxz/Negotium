extends SceneTree
## Plays Monday by itself and saves screenshots to test_screenshots/. Throw 3 is a deliberate miss,
## and throw 5 is thrown far too hard to show it still goes in.
## It also puts sample names on the sticky notes after the first screenshot, to show the upgrade area filled in.
## Run (needs a window, not --headless): godot --path . -s tests/demo_day.gd

const MISSED_THROW := 3
const OVERTHROWN := 5
const SCREENSHOT_AFTER_THROWS := [6, 12]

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
	game.desk_items.assign(["Coffee Mug", "Stapler"])
	game.memos.assign(["Shred"])

	for throw_number in range(1, game.PAPERS_PER_DAY + 1):
		var aim := Vector2(360 + randf_range(-130, 130), game.BIN_TOP + randf_range(-60, 60))
		if throw_number == 1:
			aim = Vector2(400, game.BIN_TOP)  # A fixed first throw, so its curve is easy to see.
		if throw_number == OVERTHROWN:
			aim.y -= 1500  # Far too hard, but it still goes in.
		if throw_number == MISSED_THROW:
			aim.y += 550  # Really weak, so it falls short.
		# Every throw bends a little, and the first bends a lot so its curve shows up in the screenshot.
		var bend := 45.0 if throw_number == 1 else randf_range(-25, 25)
		aim.x -= bend * game.CURVE_SCALE  # Aim off to the other side so the curve brings it back into the bin.
		game.throw((aim - game.THROW_SPOT) / game.AIM_SCALE, bend)

		if throw_number == 1:
			await create_timer(game.FLIGHT_SECONDS * 0.75).timeout
			await _screenshot("paper_in_the_air")
		if throw_number == MISSED_THROW:
			await create_timer(game.FLIGHT_SECONDS + 0.15).timeout
			await _screenshot("missed_short")
		if throw_number == OVERTHROWN:
			await create_timer(game.FLIGHT_SECONDS + 0.05).timeout
			await _screenshot("thrown_too_hard_still_in")
		await create_timer(1.2).timeout
		if throw_number in SCREENSHOT_AFTER_THROWS:
			await _screenshot("after_throw_%d" % throw_number)

	await create_timer(game.SECONDS_TO_SETTLE).timeout
	await _screenshot("end_of_day")
	print("Monday: output %d, quota %d -> %s" % [game.output, game.DAILY_QUOTAS[0], game.message])
	quit()


func _screenshot(label: String) -> void:
	await RenderingServer.frame_post_draw
	shots += 1
	root.get_texture().get_image().save_png(folder.path_join("%02d_%s.png" % [shots, label]))
