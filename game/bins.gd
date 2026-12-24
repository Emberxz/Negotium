class_name Bins
## Bin looks you earn with employee awards. They only change the drawing: the walls, floor and mouth are
## the same for every bin. Each is a cutaway, its body behind the balls and only its front lip over them.
## To add a bin, list it here, draw it in tools/draw_bins.gd and run tools/bake_ink.gd.

const LIST := [
	{id = "mesh", name = "Wire mesh", awards = 0},
	{id = "wicker", name = "Wicker basket", awards = 4},
	{id = "metal", name = "Ribbed can", awards = 8},
	{id = "box", name = "Archive box", awards = 12},
	{id = "gold", name = "Golden mesh", awards = 16},
]
const SECTION := "bins"  # In the same save file as Career.
const BACK_BOX := Rect2(100, 340, 560, 570)  # The part of the page each picture covers, as in tools/draw_bins.gd.
const FRONT_BOX := Rect2(130, 376, 460, 124)
const SLICES := 12  # A bin whose sides have moved is drawn in this many strips, each stretched to fit.
const META := "bin_"
const CARD := Color("ecd7ab")  # TEMP


## How many awards you've earned.
static func earned() -> int:
	var unlocked := Collection.unlocked()
	return Awards.LIST.filter(func(award): return Awards.PREFIX + award.id in unlocked).size()


## The name of the bin that this many awards unlocks, or "" if it isn't a new one.
static func unlocked_at(count: int) -> String:
	for bin in LIST:
		if bin.awards == count and count > 0:
			return bin.name
	return ""


## The bin you picked. One that's unknown or not earned falls back to the wire mesh.
static func chosen() -> String:
	var save := ConfigFile.new()
	save.load(Career.save_path)
	var id := str(save.get_value(SECTION, "choice", "mesh"))
	for bin in LIST:
		if bin.id == id and earned() >= bin.awards:
			return id
	return "mesh"


static func choose(id: String) -> void:
	var save := ConfigFile.new()
	save.load(Career.save_path)
	save.set_value(SECTION, "choice", id)
	save.save(Career.save_path)


## The body of the bin, drawn on the page under the balls.
static func back(game: Game, look: String) -> void:
	_piece(game, _picture(game, look, "back"), BACK_BOX, game.squeeze)


## The front lip, over the balls.
static func front(game: Game, canvas: CanvasItem, look: String) -> void:
	_piece(canvas, _picture(game, look, "front"), FRONT_BOX, game.squeeze)


## Only the bin in use is loaded, since each is a big picture. The game holds it, so it goes when the game does.
static func _picture(game: Game, look: String, part: String) -> Texture2D:
	var path := "res://game/art/bin_%s_%s.png" % [look, part]
	var held: Texture2D = game.get_meta(META + part) if game.has_meta(META + part) else null
	if held == null or held.resource_path != path:
		held = load(path)
		game.set_meta(META + part, held)
	return held


## A bin's picture with both walls moved in this far (or out, below 0), top and bottom alike.
static func _piece(canvas: CanvasItem, art: Texture2D, box: Rect2, squeeze: float) -> void:
	if squeeze == 0.0:
		canvas.draw_texture_rect(art, box, false)
		return
	var white := PackedColorArray([Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE])
	for i in SLICES:
		var points := PackedVector2Array()
		var uvs := PackedVector2Array()
		for corner in [Vector2(0, i), Vector2(1, i), Vector2(1, i + 1), Vector2(0, i + 1)]:
			var uv: Vector2 = corner / Vector2(1, SLICES)
			var spot := box.position + uv * box.size
			var down := clampf((spot.y - Game.BIN_TOP) / (Game.BIN_BOTTOM - Game.BIN_TOP), 0.0, 1.0)
			var wall := lerpf(360.0 - Game.BIN_TOP_LEFT, 360.0 - Game.BIN_BOTTOM_LEFT, down)
			points.append(Vector2(360.0 + (spot.x - 360.0) * (wall - squeeze) / wall, spot.y))
			uvs.append(uv)
		canvas.draw_primitive(points, white, uvs, art)


## A small drawing of a bin for the hallway, this wide.
static func icon(canvas: CanvasItem, look: String, center: Vector2, width: float) -> void:
	Ink.picture(canvas, "bin " + look, center, width / 100.0)
