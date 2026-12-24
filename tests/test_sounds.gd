extends "res://tests/test_base.gd"
## Sounds follow the game and the settings switches, and the music waits for the first tap.


func run_tests() -> void:
	await process_frame
	var sounds: Sounds = Sounds.instance
	check(sounds.is_inside_tree(), "one Sounds node sits under the root")
	game.start_day(0)
	check(not sounds.music_on, "no music before the first tap")
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	sounds._input(press)
	await process_frame
	check(sounds.music_on, "the first tap starts the music")
	Settings.flip("music")
	sounds._input(press)
	await process_frame
	check(not sounds.music_on, "the Music switch stops it mid-run")
	game.happened.emit("quota_reached", {})
	check(sounds.last == "stamp", "the quota stamp is heard")
	Settings.flip("sound")
	game.happened.emit("clock_out", {saved = 1})
	check(sounds.last == "stamp", "the Sound switch silences the game")
	check(Sounds.chain_pitch(2) > 1.0 and Sounds.chain_pitch(6) == 2.0, "the pop climbs with the chain")
	var tune: AudioStreamWAV = sounds.music.stream
	check(tune.loop_mode == AudioStreamWAV.LOOP_FORWARD and tune.loop_end == 682752, "the music loops on its last sample")
	check(Sounds.merge_buzz(2, 1) == 0 and Sounds.merge_buzz(16, 1) == Sounds.MERGE_BUZZ, "a lone merge only buzzes from 16 up")
	check(Sounds.merge_buzz(2, 3) > Sounds.merge_buzz(2, 2) and Sounds.merge_buzz(2, 50) == Sounds.MERGE_BUZZ, "a chain's buzz grows with it, up to the same strength")
