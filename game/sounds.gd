class_name Sounds
extends Node
## Plays the sounds, the music and the phone's buzz. One node under the root, so the music carries on
## between the hallway and the office. It listens to Game.happened and follows the settings switches.
## The sounds are made by tools/make_sounds.gd.

const FOLDER := "res://game/sounds/"
const NAMES := ["whoosh", "crumple", "miss", "pop", "thump", "stamp", "drawer", "tick", "tap", "rustle", "sting", "win",
		"lose", "clunk", "rip"]
const VOICES := 8  # How many sounds can ring at once.
const CHAIN_NOTES := [0, 2, 4, 7, 9, 12, 14, 16, 19, 21, 24]  # Semitones up a five-note scale, one per chain step.
const THUMP_NUMBER := 32  # Merges this big also thud.
const BUZZ_NUMBER := 16  # Merges this big buzz the phone.
const MERGE_BUZZ := 18  # Milliseconds.
const CHAIN_BUZZ := 4  # A smaller merge buzzes this much for every step of its chain, from the 2nd on, up to MERGE_BUZZ.
const STAMP_BUZZ := 35

static var instance: Sounds

var streams := {}
var voices: Array[AudioStreamPlayer] = []
var next_voice := 0
var music := AudioStreamPlayer.new()
var awake := false  # Browsers stay silent until the first tap, so the music waits for it.
var music_on := false  # Whether the music should be playing right now.
var last := ""  # The last sound asked for while Sound was on, for the tests.
# Headless tests and bots have no speakers, and a sound left playing makes Godot complain as it quits.
var silent := DisplayServer.get_name() == "headless"


## The one Sounds node, made the first time anything asks.
static func ensure(tree: SceneTree) -> Sounds:
	if not is_instance_valid(instance):
		instance = Sounds.new()
		tree.root.add_child.call_deferred(instance)
	return instance


## Lets a new game be heard.
static func attach(game: Game) -> void:
	var sounds := ensure(game.get_tree())
	game.happened.connect(sounds._on_happened.bind(game))


## The soft click for a tap in the hallway.
static func tap() -> void:
	if is_instance_valid(instance):
		instance.play("tap")


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # Still heard in the hallway while a run is paused.
	for label in NAMES:
		streams[label] = load(FOLDER + label + ".wav")
	for i in VOICES:
		voices.append(AudioStreamPlayer.new())
		add_child(voices[i])
	var tune: AudioStreamWAV = load(FOLDER + "music.wav")
	tune.loop_mode = AudioStreamWAV.LOOP_FORWARD
	tune.loop_end = int(round(tune.get_length() * tune.mix_rate))
	music.stream = tune
	add_child(music)


## Stops everything on the way out, so quitting doesn't complain about sounds still playing.
func _exit_tree() -> void:
	music.stop()
	for voice in voices:
		voice.stop()


func play(label: String, pitch := 1.0) -> void:
	if not Settings.is_on("sound"):
		return
	last = label
	if silent or not is_inside_tree():
		return
	var voice := voices[next_voice]
	next_voice = (next_voice + 1) % VOICES
	voice.stream = streams[label]
	voice.pitch_scale = pitch
	voice.play()


## Starts or stops the music to match its switch.
func sync_music() -> void:
	if not is_inside_tree():
		return
	music_on = awake and Settings.is_on("music")
	if not music_on:
		music.stop()
	elif not music.playing and not silent:
		music.play()


func buzz(milliseconds: int) -> void:
	if Settings.is_on("vibration"):
		Input.vibrate_handheld(milliseconds)


## The first tap wakes the music. After any tap the switch is checked again, since it may have been flipped.
func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		awake = true
		sync_music.call_deferred()  # After the tap has done its work.


## The pop's pitch for this step of a chain.
static func chain_pitch(chain: int) -> float:
	return pow(2.0, CHAIN_NOTES[clampi(chain - 1, 0, CHAIN_NOTES.size() - 1)] / 12.0)


## How long a merge buzzes, in milliseconds. A lone small one doesn't.
static func merge_buzz(number: int, chain: int) -> int:
	if number >= BUZZ_NUMBER:
		return MERGE_BUZZ
	return mini(chain * CHAIN_BUZZ, MERGE_BUZZ) if chain >= 2 else 0


func _on_happened(what: String, info: Dictionary, game: Game) -> void:
	match what:
		"throw": play("whoosh")
		"land": play("crumple", randf_range(0.9, 1.1))
		"miss": play("miss")
		"merge":
			play("pop", chain_pitch(info.chain))
			if info.ball.number >= THUMP_NUMBER:
				play("thump")
			if merge_buzz(info.ball.number, info.chain) > 0:
				buzz(merge_buzz(info.ball.number, info.chain))
		"quota_reached":
			play("stamp")
			buzz(STAMP_BUZZ)
		"day_start":
			play("rustle")  # The calendar sheet tearing off.
			if info.boss:
				play("sting")
		"day_over":
			if game.day != Game.WEEKS * Game.DAYS.size() - 1:  # The month's last day ends in the jingle instead.
				play("drawer")
		"run_over": play("win" if info.won else "lose")
		"take": play("tick")
		"approved":
			play("stamp")
			buzz(MERGE_BUZZ)
		"memo", "shred": play("rustle")
		"clock_out": play("clunk")
