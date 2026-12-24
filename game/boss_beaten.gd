class_name BossBeaten
extends Node2D
## The moment after beating a Friday boss: their memo drops back in, the portrait slumps with a white flag
## and a tear, and it gets stamped. It only draws, so taps go straight through to the drawer behind it.

const SPOT := Vector2(360, 560)  # Over the bin, above the drawer.
const SHEET := Rect2(-190, -215, 380, 430)
const SECONDS := 2.4
const DROP_SECONDS := 0.25
const STAMP_AT := 0.55
const FADE_SECONDS := 0.4
const SULKS := ["this isn't over.", "fine.", "hmph.", "noted.", "see you Monday."]

var game: Game
var age := 0.0
var card: Node2D  # The memo, drawn once and moved.
var stamp: Node2D


func _ready() -> void:
	game = get_parent()
	z_index = 2
	game.happened.connect(_on_happened)
	set_process(false)


func _on_happened(what: String, _info: Dictionary) -> void:
	if what == "day_start":
		clear()
	# The month's last boss has the end-of-run report to celebrate with instead.
	elif what == "day_over" and game.is_friday_boss() and game.day != Game.WEEKS * Game.DAYS.size() - 1:
		show_beaten(game.boss.bosses[0].title if game.boss is DoubleBoss else game.boss.title)


func show_beaten(boss: String) -> void:
	clear()
	age = 0.0
	card = Node2D.new()
	card.draw.connect(_draw_card.bind(card, boss, SULKS[game.day / Game.DAYS.size() % SULKS.size()]))
	add_child(card)
	stamp = Node2D.new()
	stamp.visible = false
	stamp.draw.connect(func(): Juice.stamp(stamp, "BEATEN", Vector2.ZERO, -0.22, 1.0, 1.0))
	card.add_child(stamp)
	stamp.position = Vector2(45, 92)  # Under the face, so their misery stays in view.
	_move()
	set_process(true)


func clear() -> void:
	if is_instance_valid(card):
		card.queue_free()
	card = null
	set_process(false)


func _process(delta: float) -> void:
	age += delta
	if age >= SECONDS:
		clear()
		return
	if age >= STAMP_AT and not stamp.visible:
		stamp.visible = true
		if is_instance_valid(Sounds.instance):
			Sounds.instance.play("stamp")
	_move()


## Drops the card in, squashes the stamp down and fades the lot away. Nothing is redrawn.
func _move() -> void:
	var drop := ease(minf(age / DROP_SECONDS, 1.0), 0.4)
	card.position = SPOT + Vector2(0, (1.0 - drop) * -500.0)
	card.rotation = 0.05
	card.modulate.a = clampf((SECONDS - age) / FADE_SECONDS, 0.0, 1.0)
	stamp.scale = Vector2.ONE * lerpf(1.8, 1.0, clampf((age - STAMP_AT) / 0.12, 0.0, 1.0))


func _draw_card(canvas: Node2D, boss: String, sulk: String) -> void:
	Ink.sheet(canvas, SHEET, Color.WHITE, 4, Ink.DARK, 3.0, 13.0)
	Ink.box(canvas, SHEET.grow(-11), Ink.RED, 3.6, 9)
	Ink.words(canvas, boss, Vector2(0, -170), Doodle.fitting_size(boss, 42, 320), Ink.RED, 4)

	# The portrait, sagging to one side.
	var head := Vector2(-6, -20)
	BossDoodles.face(canvas, boss, head, 62, 0.3)
	for i in 5:  # A cloud of gloom over them.
		var x := head.x - 44 + i * 18.0
		Ink.line(canvas, Vector2(x, -138), Vector2(x, -106 - (i % 2) * 10.0), Ink.BLUE, 3.0, i)
	Ink.picture(canvas, "sweat", head + Vector2(-44, 12), 1.5)  # A tear.
	# A white flag.
	Ink.line(canvas, Vector2(-150, 84), Vector2(-122, -78), Ink.DARK, 4.6, 4)
	var flag := PackedVector2Array([Vector2(-122, -78), Vector2(-92, -90), Vector2(-74, -72), Vector2(-100, -54), Vector2(-127, -42), Vector2(-122, -78)])
	canvas.draw_colored_polygon(flag.slice(0, 5), Color.WHITE)
	Ink.stroke(canvas, flag, Ink.BLUE, 3.0, 5)

	Ink.words(canvas, sulk, Vector2(0, 164), 38, Ink.DARK, 2)
