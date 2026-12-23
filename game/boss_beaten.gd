class_name BossBeaten
extends Node2D
## The moment after beating a Friday boss: their memo drops back in, the portrait slumps with a white flag
## and a tear, and it gets stamped. It only draws, so taps go straight through to the drawer behind it.

const SPOT := Vector2(360, 560)  # Over the bin, above the drawer.
const SHEET := Rect2(-175, -200, 350, 400)
const SECONDS := 2.4
const DROP_SECONDS := 0.25
const STAMP_AT := 0.55
const FADE_SECONDS := 0.4
const SULKS := ["this isn't over.", "fine.", "hmph.", "noted.", "see you Monday."]
const TEAR := Color("8fc8f5")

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
	canvas.draw_rect(Rect2(SHEET.position + Vector2(6, 8), SHEET.size), Doodle.SHADOW)
	canvas.draw_rect(SHEET, Color.WHITE)
	canvas.draw_rect(SHEET.grow(-10), Doodle.RED_PEN, false, 3.0)
	Doodle.text(canvas, boss, Vector2(0, -160), Doodle.fitting_size(boss, 34, 310), Doodle.RED_PEN)

	# The portrait, sagging to one side.
	var head := Vector2(-14, -20)
	canvas.draw_set_transform(head, 0.3)
	BossDoodles.face(canvas, boss, Vector2.ZERO, 58)
	canvas.draw_set_transform(Vector2.ZERO)
	for i in 5:  # A cloud of gloom over them.
		var x := head.x - 44 + i * 16.0
		canvas.draw_line(Vector2(x, -124), Vector2(x, -96 - (i % 2) * 10.0), Color(Doodle.INK, 0.6), 2.5, true)
	var tear := head + Vector2(-40, 8)
	var drop := PackedVector2Array([tear + Vector2(0, -14)])
	for i in 9:
		drop.append(tear + Vector2.from_angle(PI * i / 8.0) * 8.0)
	canvas.draw_colored_polygon(drop, TEAR)
	drop.append(drop[0])
	canvas.draw_polyline(drop, Doodle.INK, 1.5, true)
	# A white flag.
	Doodle.line(canvas, Vector2(-138, 80), Vector2(-112, -74), Doodle.INK, 3.5, 4)
	var flag := PackedVector2Array([Vector2(-112, -74), Vector2(-84, -84), Vector2(-68, -68), Vector2(-92, -52), Vector2(-117, -42)])
	canvas.draw_colored_polygon(flag, Color.WHITE)
	flag.append(flag[0])
	canvas.draw_polyline(flag, Doodle.INK, 2.5, true)

	Doodle.text(canvas, sulk, Vector2(0, 150), 30, Doodle.INK)
