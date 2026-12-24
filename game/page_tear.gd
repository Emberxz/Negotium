class_name PageTear
extends Node2D
## The bottom right corner of the page. Pull it up and the page curls after your finger. Pull it far enough and the whole
## page tears off, with a new run on the clean sheet under it. Let go sooner and it falls back.
##
## The run is paused while you hold the corner, so letting go loses nothing. The page that flies off is one picture of the
## screen, taken as you grab it, so the new run can start under it right away.

enum {FLAT, HELD, FALLING, TORN}

const SIZE := 84.0  # How far the resting corner reaches along each edge. The hallway's is 110.
const GRAB := Vector2(108, 132)  # From the corner of the screen, how far in you can grab it.
const EDGE := 30.0  # The strip along the bottom belongs to the phone's own swipes.
const TEAR_AT := 520.0  # Pulling the corner this far from where it belongs tears the page.
const LEAST := 24.0  # The corner never gets closer than this to its own edges, so the fold always runs across it.
const FALL_SECONDS := 0.22
const TEAR_SECONDS := 0.85
const UNDERSIDE := Color("f1eee2")
const HATCH_GAP := 8.0

var game: Game
var state := FLAT
var age := 0.0  # Seconds in this state.
var grabbed := Vector2.ZERO  # Where the finger came down.
var tip := Vector2.ZERO  # Where the page's corner is now.
var tip_from := Vector2.ZERO  # And where it was when it was let go or torn.
var page: Texture2D  # The page as it looked when you grabbed it. Null without a screen, as in tests.


func _ready() -> void:
	game = get_parent()
	z_index = 5  # Over everything else on the page.
	process_mode = Node.PROCESS_MODE_ALWAYS


## The screen, in page coordinates.
static func screen() -> Rect2:
	return Rect2(-Page.origin, Page.SIZE + Page.origin * 2.0)


## Where the corner's tip lies when nobody is pulling it.
static func rest() -> Vector2:
	return screen().end - Vector2(SIZE, SIZE)


## Only while you could throw, with no note open.
func can_grab() -> bool:
	return state == FLAT and game.can_leave() and game.pinned == null and not get_tree().paused


func on_corner(spot: Vector2) -> bool:
	var from_corner := screen().end - spot
	return from_corner.x < GRAB.x and from_corner.y < GRAB.y and from_corner.y > EDGE


## Takes hold of the corner if this press is on it.
func grab(spot: Vector2) -> bool:
	if not can_grab() or not on_corner(spot):
		return false
	var picture := get_viewport().get_texture().get_image() if DisplayServer.get_name() != "headless" else null
	page = ImageTexture.create_from_image(picture) if picture else null
	grabbed = spot
	tip = rest()
	_enter(HELD)
	get_tree().paused = true
	if is_instance_valid(Sounds.instance):
		Sounds.instance.play("rustle")
	return true


## The corner follows the finger.
func pull(spot: Vector2) -> void:
	var corner := screen().end
	tip = (rest() + spot - grabbed).min(corner - Vector2(LEAST, LEAST))
	if tip.distance_to(corner) < rest().distance_to(corner):
		tip = rest()
	queue_redraw()
	if tip.distance_to(corner) >= TEAR_AT:
		_tear()


func let_go() -> void:
	if state == HELD:
		_enter(FALLING)


func _tear() -> void:
	_enter(TORN)
	get_tree().paused = false
	if is_instance_valid(Sounds.instance):
		Sounds.instance.play("rip")
		Sounds.instance.buzz(Sounds.STAMP_BUZZ)
	game.start_over()


func _enter(next: int) -> void:
	state = next
	age = 0.0
	tip_from = tip
	queue_redraw()


func _process(delta: float) -> void:
	if state == FLAT or state == HELD:
		return
	age += delta
	queue_redraw()
	if state == FALLING:
		tip = tip_from.lerp(rest(), ease(minf(age / FALL_SECONDS, 1.0), 2.0))
		if age >= FALL_SECONDS:
			_enter(FLAT)
			get_tree().paused = false
	elif age >= TEAR_SECONDS:
		_enter(FLAT)
	if state == FLAT:
		page = null


## While the page is up, nothing under it gets the finger.
func _unhandled_input(event: InputEvent) -> void:
	if state == FLAT or not event is InputEventMouse:
		return
	get_viewport().set_input_as_handled()
	if state != HELD:
		return
	if event is InputEventMouseMotion:
		pull(make_input_local(event).position)
	elif event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		let_go()


## Switching apps mid-pull drops the corner, since the finger's lift never arrives.
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		let_go()


func _draw() -> void:
	if state == FLAT:
		return
	var corner := screen().end
	var torn := age / TEAR_SECONDS if state == TORN else 0.0
	var at := tip
	if state == TORN:  # The fold runs on up the page as it comes away.
		at = corner + (tip_from - corner) * (1.0 + 1.1 * torn)
	# The page folds halfway between its corner and where that corner is now.
	var middle := (corner + at) / 2.0
	var way := (at - corner).normalized()
	var along := way.orthogonal()
	var under := PackedVector2Array([middle - along * 5000, middle + along * 5000, middle + along * 5000 - way * 5000, middle - along * 5000 - way * 5000])
	var sheet := _outline(torn > 0.0)
	var lifted := _first(Geometry2D.intersect_polygons(sheet, under))
	var flat := _first(Geometry2D.clip_polygons(sheet, under))
	if lifted.is_empty():
		return
	var folded := func(points: PackedVector2Array) -> PackedVector2Array:
		for i in points.size():
			points[i] -= way * 2.0 * (points[i] - middle).dot(way)
		return points
	var flap: PackedVector2Array = folded.call(lifted.duplicate())

	if state != TORN:
		_draw_clean_sheet(lifted, corner, at)
	else:  # Torn along the top, it swings off to the left and drops.
		draw_set_transform(Vector2(-420.0 * torn, -160.0 * torn + 2100.0 * torn * torn), -0.35 * torn)
		if page and flat.size() >= 3:
			var uvs := PackedVector2Array()
			for point in flat:
				uvs.append((point + Page.origin) / screen().size)
			draw_polygon(flat, PackedColorArray([Color.WHITE]), uvs, page)
			for i in flat.size():
				if flat[i].y < screen().position.y + 20 and flat[(i + 1) % flat.size()].y < screen().position.y + 20:
					Ink.line(self, flat[i], flat[(i + 1) % flat.size()], Ink.BLUE, 2.4, i)
	_draw_flap(flap, folded.call(_rules(lifted)), middle, way)
	draw_set_transform(Vector2.ZERO)


## The page's edges. Once torn, its top is ragged.
func _outline(ragged: bool) -> PackedVector2Array:
	var all := screen()
	var edge := PackedVector2Array([Vector2(all.end.x, all.position.y), all.end, Vector2(all.position.x, all.end.y), all.position])
	if ragged:
		var teeth := int(all.size.x / 24.0)
		for i in range(1, teeth):
			edge.append(Vector2(all.position.x + i * all.size.x / teeth, all.position.y + fmod(i * 7.3, 5.0) * 2.4 + (6.0 if i % 2 else 0.0)))
	return edge


## The first shape in a list of cut ones, or an empty one.
static func _first(shapes: Array) -> PackedVector2Array:
	return shapes[0] if not shapes.is_empty() else PackedVector2Array()


## The next page of the pad, ruled and empty, and what tearing down to it does.
func _draw_clean_sheet(shape: PackedVector2Array, corner: Vector2, at: Vector2) -> void:
	draw_colored_polygon(shape, Doodle.PAPER)
	var rules := _rules(shape)
	if not rules.is_empty():
		draw_multiline(rules, Doodle.RULED_LINE, 1.7)
	var pulled := at.distance_to(corner)
	var size := int(clampf(pulled * 0.13, 19, 54))
	var spot := corner + (at - corner) * 0.23
	spot.x = minf(spot.x, corner.x - Ink.width("new run", size) / 2.0 - 5)
	Ink.words(self, "new run", spot, size, Ink.DARK, size / 14)
	if pulled > TEAR_AT * 0.5:
		Ink.words(self, "keep pulling", spot + Vector2(0, size * 0.85), int(size * 0.62), Ink.RED, 1)


## The page's ruled lines inside this part of it, as pairs of ends.
static func _rules(shape: PackedVector2Array) -> PackedVector2Array:
	var rules := PackedVector2Array()
	for y in range(int(ceilf(screen().position.y / 40.0)) * 40, int(screen().end.y), 40):
		for piece in Geometry2D.intersect_polyline_with_polygon(PackedVector2Array([Vector2(-5000, y), Vector2(5000, y)]), shape):
			rules.append_array([piece[0], piece[-1]])
	return rules


## The underside of the page, with its rules showing through, hatched where it curls and along the shadow it throws.
func _draw_flap(flap: PackedVector2Array, rules: PackedVector2Array, fold: Vector2, way: Vector2) -> void:
	var shade := PackedVector2Array()
	var slant := (way + way.orthogonal() * 0.5).normalized()
	# Hatching: rows across the flap near its fold, and just past its free edges on the page under it.
	var reach := clampf(tip.distance_to(screen().end) * 0.12, 14.0, 60.0)
	var low := INF
	var high := -INF
	for point in flap:
		if absf((point - fold).dot(way)) < 1.0:
			low = minf(low, (point - fold).dot(way.orthogonal()))
			high = maxf(high, (point - fold).dot(way.orthogonal()))
	for i in int(maxf(0.0, high - low) / HATCH_GAP):
		var from := fold + way.orthogonal() * (low + (i + 0.5) * HATCH_GAP)
		var row := PackedVector2Array([from + way, from + slant * reach * (0.75 + 0.25 * sin(i * 2.7))])
		for piece in Geometry2D.intersect_polyline_with_polygon(row, flap):
			shade.append_array([piece[0], piece[-1]])
	var cast := PackedVector2Array()
	for i in flap.size():
		var from := flap[i]
		var to := flap[(i + 1) % flap.size()]
		if absf((from - fold).dot(way)) < 1.0 and absf((to - fold).dot(way)) < 1.0:
			continue
		for k in int(from.distance_to(to) / HATCH_GAP):
			var spot := from.lerp(to, k * HATCH_GAP / from.distance_to(to))
			cast.append_array([spot, spot + way * (9.0 + 4.0 * sin(k * 1.9))])
	if not cast.is_empty():
		draw_multiline(cast, Color(Ink.BLUE, 0.6), 1.7)
	draw_colored_polygon(flap, UNDERSIDE)
	if not rules.is_empty():
		draw_multiline(rules, Color(Doodle.RULED_LINE, 0.7), 1.7)
	if not shade.is_empty():
		draw_multiline(shade, Color(Ink.BLUE, 0.55), 1.7)
	for i in flap.size():
		if flap[i].distance_to(flap[(i + 1) % flap.size()]) > 3.0:
			Ink.line(self, flap[i], flap[(i + 1) % flap.size()], Ink.BLUE, 3.0, i)
