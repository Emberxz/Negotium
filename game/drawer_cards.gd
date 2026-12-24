class_name DrawerCards
## The drawer's offers: sticky notes that show what each thing is. Two or three stand side by side with the
## picture on top. Four go in two rows of two, picture on the left, so the writing stays readable.

const TOP := 944.0
const BOTTOM := 1220.0
const GAP := 10.0
const TALL_WIDTH := 222.0
const WIDE := Vector2(334, 135)
const SMALLEST := 18  # No writing on a note gets smaller than this.
const BIGGEST := 26


## Where offer number index sits, out of this many.
static func rect(index: int, count: int) -> Rect2:
	if count > 3:
		var row := index / 2
		var at := Vector2(360 - WIDE.x - GAP / 2.0 + (index % 2) * (WIDE.x + GAP), TOP + row * (WIDE.y + 6))
		return Rect2(at, WIDE)
	var left := 360.0 - (count * (TALL_WIDTH + GAP) - GAP) / 2.0
	return Rect2(left + index * (TALL_WIDTH + GAP), TOP, TALL_WIDTH, BOTTOM - TOP)


## The box the description has to fit in.
static func about_box(note: Rect2) -> Rect2:
	if note.size.x > TALL_WIDTH:
		return Rect2(note.position + Vector2(98, 42), Vector2(note.size.x - 106, note.size.y - 46))
	return Rect2(note.position + Vector2(8, 141), Vector2(note.size.x - 16, note.size.y - 149))


## The biggest writing, no smaller than SMALLEST, that fits the description in this box.
static func about_size(about: String, box: Rect2) -> int:
	return Ink.fit_size(about, box.size, BIGGEST, SMALLEST)


## Draws one offer: its picture, its name pressed hardest, then what it does in lighter writing.
static func draw(canvas: CanvasItem, note: Rect2, item: Item, kind: String, seed: int) -> void:
	Doodle.sticky(canvas, note)
	var wide := note.size.x > TALL_WIDTH
	var middle := about_box(note).get_center().x
	var text_width := about_box(note).size.x
	if wide:
		var side := note.position.x + 49
		ItemArt.draw(canvas, item.kind, item.title, Vector2(side, note.position.y + 46), 78.0, seed)
		var lines := Ink.wrapped(kind, 90, 18)
		for i in lines.size():
			Ink.words(canvas, lines[i], Vector2(side, note.end.y - 32 + (i - (lines.size() - 1) / 2.0) * 18), 18, Ink.BLUE)
		Ink.words(canvas, item.title, Vector2(middle, note.position.y + 23), Doodle.fitting_size(item.title, 28, text_width), Ink.DARK, 3)
	else:
		ItemArt.draw(canvas, item.kind, item.title, Vector2(middle, note.position.y + 45), 80.0, seed)
		Ink.words(canvas, item.title, Vector2(middle, note.position.y + 101), Doodle.fitting_size(item.title, 29, text_width), Ink.DARK, 3)
		Ink.words(canvas, kind, Vector2(middle, note.position.y + 129), 18, Ink.BLUE)
	Ink.fit_words(canvas, item.about, about_box(note), BIGGEST, SMALLEST, Ink.DARK)


## An offer that's still in the mail.
static func draw_hidden(canvas: CanvasItem, note: Rect2) -> void:
	Doodle.sticky(canvas, note)
	var middle := note.get_center()
	Ink.words(canvas, "???", middle - Vector2(0, 14), 72, Ink.DARK, 6)
	Ink.words(canvas, "it's in the mail", middle + Vector2(0, 40), BIGGEST, Ink.BLUE)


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
