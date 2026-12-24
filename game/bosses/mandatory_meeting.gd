extends Item
## Friday boss: every few seconds a meeting closes the bin for a moment, and paper thrown at it bounces off.

const SIGN := Rect2(182, 478, 356, 48)
const OPEN_SECONDS := 5.0
const CLOSED_SECONDS := 2.0
const WARNING_SECONDS := 1.5  # The sign counts down this long before the lid closes. A throw takes about half a second.
const SLIDE_SECONDS := 0.25

var clock := 0.0  # Seconds since the last meeting ended.
var lid: Node2D
var last_look := 0


func _init() -> void:
	title = "Mandatory Meeting"
	kind = "Boss"
	about = "Meetings keep closing the bin. Paper thrown at a closed bin is lost"


func on_day_start(game: Game) -> void:
	clock = 0.0
	lid = Node2D.new()
	lid.z_index = 1
	lid.draw.connect(_draw_lid.bind(game))
	game.add_for_today(lid)
	game.move_child(lid, game.overlay.get_index())  # Over the rim, but under the notes and cards.


func on_physics(_game: Game, delta: float) -> void:
	clock = fmod(clock + delta, OPEN_SECONDS + CLOSED_SECONDS)
	var look := hash([snappedf(_covered(), 0.05), ceili((OPEN_SECONDS - clock) * 2.0) if clock > OPEN_SECONDS - WARNING_SECONDS else 0])
	if look != last_look:  # Only drawn again when the lid moves or the countdown ticks.
		last_look = look
		lid.queue_redraw()


func bin_closed() -> bool:
	return clock >= OPEN_SECONDS


## How much of the mouth the lid covers, from 0 to 1, as it slides in and out.
func _covered() -> float:
	var closing := clampf((clock - OPEN_SECONDS + SLIDE_SECONDS) / SLIDE_SECONDS, 0.0, 1.0)
	var opening := clampf((clock - OPEN_SECONDS - CLOSED_SECONDS + SLIDE_SECONDS) / SLIDE_SECONDS, 0.0, 1.0)
	return closing - opening


func _draw_lid(game: Game) -> void:
	var half := (game.mouth_right() - game.mouth_left()) / 2.0 + 8
	var covered := _covered()
	if covered > 0.0:
		var center := Vector2(360 + (1.0 - covered) * 520, Game.BIN_TOP)
		Ink.picture(lid, "lid_box" if game.bin_look == "box" else "lid", center, 1.0, 0.0, Color.WHITE, Vector2(half / 218.0, 1.0))
		Ink.sheet(lid, SIGN, Color.WHITE, 31, Ink.DARK, 3.0, 7.0)  # Hung under the rim, clear of the CHAIN strip.
		Ink.words(lid, "MEETING IN PROGRESS", SIGN.get_center(), 29, Ink.RED, 4)
	elif clock > OPEN_SECONDS - WARNING_SECONDS:
		Ink.shout(lid, "meeting in %.1f" % (ceilf((OPEN_SECONDS - clock) * 2.0) / 2.0), Vector2(360, Game.BIN_TOP), 34)
