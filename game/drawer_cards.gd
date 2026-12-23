class_name DrawerCards
## The drawer's offers: sticky notes that show what each thing is. Two or three stand side by side with the
## picture on top. Four go in two rows of two, picture on the left, so the writing stays readable.

const TOP := 952.0
const BOTTOM := 1222.0
const GAP := 14.0
const TALL_WIDTH := 212.0
const WIDE := Vector2(330, 132)
const SMALLEST := 15  # No writing on a note gets smaller than this.
const BIGGEST := 17
const HINT_COLOR := Color("6b6b6b")


## Where offer number index sits, out of this many.
static func rect(index: int, count: int) -> Rect2:
	if count > 3:
		var row := index / 2
		var at := Vector2(360 - WIDE.x - GAP / 2.0 + (index % 2) * (WIDE.x + GAP), TOP + row * (WIDE.y + 6))
		return Rect2(at, WIDE)
	var left := 360.0 - (count * (TALL_WIDTH + GAP) - GAP) / 2.0
	return Rect2(left + index * (TALL_WIDTH + GAP), TOP, TALL_WIDTH, BOTTOM - TOP)


## The box the description has to fit in, and the biggest font size, no smaller than SMALLEST, that fits it.
static func about_box(note: Rect2, hint: bool) -> Rect2:
	if note.size.x > TALL_WIDTH:
		return Rect2(note.position + Vector2(86, 32), Vector2(note.size.x - 92, note.size.y - (54 if hint else 36)))
	return Rect2(note.position + Vector2(8, 132), Vector2(note.size.x - 16, note.size.y - (174 if hint else 136)))


static func about_size(about: String, box: Rect2) -> int:
	var size := BIGGEST
	while size > SMALLEST and Doodle.font().get_multiline_string_size(about, HORIZONTAL_ALIGNMENT_CENTER, box.size.x, size).y > box.size.y:
		size -= 1
	return size


## Draws one offer. The canvas is drawn with its origin moved by slide, as the drawer slides up.
static func draw(canvas: CanvasItem, note: Rect2, item: Item, kind: String, hint: String, slide: Vector2, seed: int) -> void:
	canvas.draw_rect(Rect2(note.position + Vector2(3, 4), note.size), Doodle.SHADOW)
	canvas.draw_rect(note, Doodle.STICKY_NOTE)
	canvas.draw_rect(Rect2(note.position, Vector2(note.size.x, 9)), Color(0, 0, 0, 0.05))  # The sticky strip.
	var wide := note.size.x > TALL_WIDTH
	var picture := note.position + (Vector2(44, 58) if wide else Vector2(note.size.x / 2, 50))
	ItemArt.draw(canvas, item.kind, item.title, picture + slide, 68.0 if wide else 76.0, seed)
	canvas.draw_set_transform(slide)  # The picture may have reset it.

	var middle := about_box(note, hint != "").get_center().x
	var text_width := note.size.x - (92 if wide else 10)
	if wide:
		Doodle.text(canvas, kind, note.position + Vector2(44, 110), SMALLEST, Doodle.PENCIL.darkened(0.3))
		Doodle.text(canvas, item.title, Vector2(middle, note.position.y + 20), Doodle.fitting_size(item.title, 21, text_width), Doodle.INK)
	else:
		Doodle.text(canvas, kind, note.position + Vector2(note.size.x / 2, 98), SMALLEST, Doodle.PENCIL.darkened(0.3))
		Doodle.text(canvas, item.title, note.position + Vector2(note.size.x / 2, 119), Doodle.fitting_size(item.title, 22, text_width), Doodle.INK)
	var box := about_box(note, hint != "")
	var size := about_size(item.about, box)
	canvas.draw_multiline_string(Doodle.font(), box.position + Vector2(0, Doodle.font().get_ascent(size)), item.about,
			HORIZONTAL_ALIGNMENT_CENTER, box.size.x, size, -1, Color(Doodle.INK, 0.9))
	if hint == "":
		return
	# The hint along the bottom of the note, on two lines if a tall note is too narrow for it. A perfect pair is in red.
	var start := Pair.HINT if hint.begins_with(Pair.HINT) else "goes with "
	var lines := [hint]
	if not wide and Doodle.font().get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, SMALLEST).x > note.size.x - 8:
		lines = [start.strip_edges(), hint.trim_prefix(start)]
	for i in lines.size():
		var spot := Vector2(middle, note.end.y - 12 - 18 * (lines.size() - 1 - i))
		Doodle.text(canvas, lines[i], spot, Doodle.fitting_size(lines[i], SMALLEST, text_width), hint_color(hint))


static func hint_color(hint: String) -> Color:
	return Doodle.RED_PEN if hint.begins_with(Pair.HINT) else HINT_COLOR


## The little pop when you take something: its picture swells and fades over the next screen.
static func pop(game: Game, item: Item, spot: Vector2) -> void:
	var picture := Node2D.new()
	picture.z_index = 3
	picture.position = spot
	picture.draw.connect(func(): ItemArt.draw(picture, item.kind, item.title, Vector2.ZERO, 90.0, 3))
	game.add_child(picture)
	var tween := picture.create_tween().set_parallel()
	tween.tween_property(picture, "scale", Vector2.ONE * 1.8, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(picture, "modulate:a", 0.0, 0.35).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(picture.queue_free)
