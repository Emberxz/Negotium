class_name Page
## Fits the 720 x 1280 page to any screen. The page sits in the middle and the notepad paper is drawn past its
## edges, so a tall phone or a wide window shows more paper instead of black bars.

const SIZE := Vector2(720, 1280)
const BEYOND := Rect2(-1400, -500, 3520, 2280)  # Covers any screen, for dimming what's behind a note.

static var origin := Vector2.ZERO  # Where the page's top left corner is on the screen.


## Call once when a screen opens. It keeps fitting when the window changes.
static func fit(view: Viewport) -> void:
	_place(view)
	var place := _place.bind(view)
	if not view.size_changed.is_connected(place):
		view.size_changed.connect(place)


## The bottom left corner of the screen, in page coordinates.
static func bottom_left() -> Vector2:
	return Vector2(-origin.x, SIZE.y + origin.y)


static func _place(view: Viewport) -> void:
	origin = ((view.get_visible_rect().size - SIZE) / 2.0).round()
	view.canvas_transform = Transform2D(0.0, origin)
