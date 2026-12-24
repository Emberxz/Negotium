## The hallway, your office door, and what hangs on the walls. The door is drawn where it stands on the page and gets a
## file of its own. The rest draws around 0, 0 and goes on the sheet.
extends RefCounted

const DOOR_BOX := Rect2(180, 220, 370, 790)  # The part of the page the door's picture covers, as in Home.
const OAK := Color("f6e7cc")
# The doormat's letters as pen strokes in a box from 0, 0 to 1, 1, so they can lie flat. A font can only stand up.
const MAT_LETTERS := {
	"W": [[Vector2(0, 0), Vector2(0.25, 1), Vector2(0.5, 0.25), Vector2(0.75, 1), Vector2(1, 0)]],
	"E": [[Vector2(0.95, 0), Vector2(0.05, 0), Vector2(0.05, 1), Vector2(0.95, 1)], [Vector2(0.05, 0.5), Vector2(0.8, 0.5)]],
	"L": [[Vector2(0.08, 0), Vector2(0.08, 1), Vector2(0.95, 1)]],
	"C": [[Vector2(0.95, 0.2), Vector2(0.7, 0), Vector2(0.3, 0), Vector2(0.03, 0.28), Vector2(0.03, 0.72), Vector2(0.3, 1), Vector2(0.7, 1), Vector2(0.95, 0.8)]],
	"O": [[Vector2(0.5, 0), Vector2(0.2, 0.07), Vector2(0, 0.35), Vector2(0, 0.65), Vector2(0.2, 0.93), Vector2(0.5, 1), Vector2(0.8, 0.93),
			Vector2(1, 0.65), Vector2(1, 0.35), Vector2(0.8, 0.07), Vector2(0.5, 0)]],
	"M": [[Vector2(0, 1), Vector2(0.08, 0), Vector2(0.5, 0.7), Vector2(0.92, 0), Vector2(1, 1)]],
	"B": [[Vector2(0.05, 0), Vector2(0.7, 0), Vector2(0.88, 0.14), Vector2(0.88, 0.34), Vector2(0.7, 0.48), Vector2(0.05, 0.48)],
			[Vector2(0.7, 0.48), Vector2(0.97, 0.63), Vector2(0.97, 0.86), Vector2(0.75, 1), Vector2(0.05, 1), Vector2(0.05, 0)]],
	"A": [[Vector2(0, 1), Vector2(0.5, 0), Vector2(1, 1)], [Vector2(0.2, 0.64), Vector2(0.8, 0.64)]],
	"K": [[Vector2(0.05, 0), Vector2(0.05, 1)], [Vector2(0.92, 0), Vector2(0.05, 0.58)], [Vector2(0.38, 0.38), Vector2(1, 1)]],
}


static func door(canvas: CanvasItem) -> void:
	var frame := Rect2(202, 232, 316, 758)
	var leaf := Rect2(220, 250, 280, 740)
	Brush.hatch(canvas, Brush.box(Rect2(518, 250, 18, 740)), -0.85, 4.6, Color(Ink.BLUE, 0.7), 1.4, 4, "pen", 2.0)
	canvas.draw_rect(frame, Color.WHITE)
	for side in [Rect2(202, 232, 18, 758), Rect2(500, 232, 18, 758), Rect2(202, 232, 316, 18)]:
		Brush.hatch(canvas, Brush.box(side), -0.85, 7.0, Color(Ink.BLUE, 0.55), 1.3, 7)
	canvas.draw_rect(leaf, OAK)
	for i in 9:  # Grain running down the door, thicker where the pen pressed.
		var grain := PackedVector2Array()
		var x := 234.0 + i * 31.5
		for y in range(262 + (i * 37) % 60, 982 - (i * 53) % 70, 14):
			grain.append(Vector2(x + sin(y / 60.0 + i * 1.7) * 5.0, y))
		Brush.stroke(canvas, grain, Color(Ink.BLUE, 0.3), 1.6, i)
	Brush.hatch(canvas, Brush.box(Rect2(222, 252, 276, 16)), 0.8, 4.2, Color(Ink.BLUE, 0.7), 1.3, 9, "pen", 1.0)  # Under the frame.
	Brush.hatch(canvas, Brush.box(Rect2(222, 262, 14, 726)), -0.85, 4.4, Color(Ink.BLUE, 0.6), 1.3, 10, "pen", 1.0)

	# Frosted glass: pale highlighter, with bare streaks where the light hits it.
	var glass := Rect2(250, 290, 220, 250)
	canvas.draw_rect(glass, Color("e9f3fb"))
	Brush.color_in(canvas, Brush.box(glass.grow(-3)), Ink.SKY.lightened(0.55), 3, 18.0, -0.9)
	for i in 3:
		var from := glass.position + Vector2(24 + i * 26, 236)
		Brush.line(canvas, from, from + Vector2(96 - i * 20, -150 + i * 34), Color(1, 1, 1, 0.95), 7 - i, 20 + i)
	Brush.hatch(canvas, Brush.box(Rect2(252, 292, 216, 14)), 0.8, 4.0, Color(Ink.BLUE, 0.6), 1.3, 11, "pen", 1.0)
	Brush.outline(canvas, Brush.box(glass), 4.0, 12, Ink.DARK)
	Brush.outline(canvas, Brush.box(glass.grow(7)), 2.2, 13)

	# The nameplate, on two screws.
	var plate := Rect2(250, 560, 220, 80)
	Brush.shade(canvas, Brush.moved(Brush.box(plate), Vector2(5, 6)), 40, 14)
	Brush.shape(canvas, Brush.box(plate), Ink.YELLOW, 15, 3.2)
	for x in [264.0, 456.0]:
		Brush.dot(canvas, Vector2(x, 575), 3, Ink.DARK)

	# The sunk panel at the bottom.
	var panel := Rect2(250, 806, 220, 156)
	canvas.draw_rect(panel.grow(-12), Color(1, 1, 1, 0.45))
	Brush.hatch(canvas, Brush.box(Rect2(250, 806, 220, 12)), 0.8, 4.0, Color(Ink.BLUE, 0.75), 1.4, 16, "pen", 1.0)
	Brush.hatch(canvas, Brush.box(Rect2(250, 806, 12, 156)), -0.85, 4.0, Color(Ink.BLUE, 0.75), 1.4, 17, "pen", 1.0)
	Brush.outline(canvas, Brush.box(panel), 3.0, 18)
	Brush.outline(canvas, Brush.box(panel.grow(-12)), 2.4, 19)

	# The handle: a lever on a tall plate, with the keyhole under it.
	var back := Rect2(450, 656, 30, 118)
	Brush.shade(canvas, Brush.moved(Brush.box(back), Vector2(5, 5)), 30, 21)
	Brush.shape(canvas, Brush.box(back), Ink.YELLOW, 22, 3.0)
	Brush.dot(canvas, Vector2(465, 736), 5, Ink.DARK)
	Brush.line(canvas, Vector2(465, 736), Vector2(465, 752), Ink.DARK, 6, 23)
	Brush.line(canvas, Vector2(465, 690), Vector2(398, 694), Ink.DARK, 20, 24)
	Brush.line(canvas, Vector2(463, 689), Vector2(402, 693), Ink.YELLOW, 13, 25)
	Brush.disc(canvas, Vector2(465, 690), Vector2(13, 13), Ink.YELLOW, 26, 3.0, Ink.DARK)

	Brush.outline(canvas, Brush.box(leaf), 4.4, 27, Ink.DARK)
	Brush.outline(canvas, Brush.box(frame), 4.4, 28, Ink.DARK)
	for y in [330.0, 880.0]:  # Hinges.
		Brush.shape(canvas, Brush.box(Rect2(214, y, 12, 44)), Color("e4e8ef"), int(y), 2.4)


## The office clock. It's a minute to nine.
static func wall_clock(canvas: CanvasItem) -> void:
	Brush.shade(canvas, Brush.moved(Brush.oval(Vector2.ZERO, Vector2(52, 52)), Vector2(7, 8)), 60, 2)
	Brush.disc(canvas, Vector2.ZERO, Vector2(52, 52), Color.WHITE, 3, 4.6, Ink.DARK)
	for i in 12:
		var way := Vector2.from_angle(TAU * i / 12.0)
		Brush.line(canvas, way * (34 if i % 3 == 0 else 38), way * 44, Ink.BLUE, 3.6 if i % 3 == 0 else 2.0, i)
	Brush.line(canvas, Vector2(1, 1), Vector2.from_angle(PI) * 26 + Vector2(0, 2), Ink.DARK, 5.0, 14)
	Brush.line(canvas, Vector2(1, 1), Vector2.from_angle(-PI / 2 - 0.1) * 37, Ink.DARK, 4.0, 15)
	Brush.dot(canvas, Vector2.ZERO, 4.5, Ink.RED)


## The pointed S everyone drew at school, gone over twice.
static func cool_s(canvas: CanvasItem) -> void:
	var half := Vector2(24, 21)  # Half as wide as the S, and a sixth as tall.
	var lines := [
		[Vector2(-1, -2), Vector2(-1, -0.8)], [Vector2(0, -2), Vector2(0, -0.8)], [Vector2(1, -2), Vector2(1, -0.8)],
		[Vector2(-1, 0.8), Vector2(-1, 2)], [Vector2(0, 0.8), Vector2(0, 2)], [Vector2(1, 0.8), Vector2(1, 2)],
		[Vector2(-1, -2), Vector2(0, -3)], [Vector2(0, -3), Vector2(1, -2)],
		[Vector2(-1, -0.8), Vector2(0, 0.8)], [Vector2(0, -0.8), Vector2(1, 0.8)],
		[Vector2(1, -0.8), Vector2(0.5, 0)], [Vector2(-1, 0.8), Vector2(-0.5, 0)],
		[Vector2(-1, 2), Vector2(0, 3)], [Vector2(0, 3), Vector2(1, 2)],
	]
	for i in lines.size():
		for again in 2:
			Brush.line(canvas, lines[i][0] * half, lines[i][1] * half, Ink.DARK, 6.0 - again * 2.0, i + again * 20)


## A picture frame on the wall, 116 by 92, with a label under the picture.
static func wall_frame(canvas: CanvasItem) -> void:
	var rect := Rect2(-58, -46, 116, 92)
	Brush.shade(canvas, Brush.moved(Brush.box(rect), Vector2(7, 8)), 60, 2)
	Brush.shape(canvas, Brush.box(rect), Ink.ORANGE.lightened(0.55), 3, 3.6, Ink.DARK)
	var inside := Rect2(-49, -37, 98, 74)
	canvas.draw_rect(inside, Color.WHITE)
	Brush.outline(canvas, Brush.box(inside), 2.2, 4)
	for corner in [[Vector2(-58, -46), Vector2(-49, -37)], [Vector2(58, -46), Vector2(49, -37)], [Vector2(58, 46), Vector2(49, 37)], [Vector2(-58, 46), Vector2(-49, 37)]]:
		Brush.line(canvas, corner[0], corner[1], Ink.BLUE, 2, 5)


## The box on the wall behind the settings: a panel of switches with a gear on its door.
static func fuse_box(canvas: CanvasItem) -> void:
	var rect := Rect2(-62, -80, 124, 160)
	Brush.line(canvas, Vector2(-20, -250), Vector2(-20, -82), Ink.BLUE, 2.6, 12)  # The pipe up to the ceiling.
	Brush.line(canvas, Vector2(-6, -250), Vector2(-6, -82), Ink.BLUE, 2.6, 13)
	Brush.hatch(canvas, Brush.box(Rect2(-13, -248, 7, 164)), -0.85, 5, Color(Ink.BLUE, 0.6), 1.2, 14, "pen", 1.0)
	Brush.shade(canvas, Brush.moved(Brush.box(rect), Vector2(9, 10)), 80, 2)
	Brush.shape(canvas, Brush.box(rect), Color("eef1f6"), 3, 4.4, Ink.DARK)
	Brush.outline(canvas, Brush.box(rect.grow(-9)), 2.2, 4)
	var teeth := PackedVector2Array()
	for i in 9:
		for step in [[0.0, 31], [0.16, 42], [0.42, 42], [0.58, 31]]:
			teeth.append(Vector2.from_angle(TAU * (i + step[0]) / 9.0) * step[1])
	Brush.shade(canvas, Brush.moved(teeth, Vector2(5, 6)), 40, 5)
	Brush.shape(canvas, teeth, Ink.YELLOW, 6, 3.6, Ink.DARK)
	Brush.disc(canvas, Vector2.ZERO, Vector2(13, 13), Color.WHITE, 7, 3.4, Ink.DARK)
	for y in [-58.0, 58.0]:
		Brush.dot(canvas, Vector2(-44, y), 3, Ink.DARK)
	Brush.line(canvas, Vector2(48, -12), Vector2(48, 14), Ink.DARK, 6, 8)  # The door's latch.


static func doormat(canvas: CanvasItem) -> void:
	var mat := PackedVector2Array([Vector2(-104, -32), Vector2(104, -32), Vector2(156, 32), Vector2(-156, 32)])
	Brush.shade(canvas, Brush.moved(mat, Vector2(6, 9)), 60, 2)
	Brush.shape(canvas, mat, Ink.ORANGE.lightened(0.45), 3, 3.6, Ink.DARK)
	for side in [-1.0, 1.0]:
		for i in 8:  # The fringe.
			var at := Vector2(side * lerpf(106, 154, i / 7.0), lerpf(-29, 30, i / 7.0))
			Brush.line(canvas, at, at + Vector2(side * 12, 2), Ink.BLUE, 2, i)
	var words := "WELCOME BACK"
	for i in words.length():
		for stroke in MAT_LETTERS.get(words[i], []):
			var line := PackedVector2Array()
			for k in stroke.size() - 1:
				for t in 4:
					line.append(_on_mat(stroke[k].lerp(stroke[k + 1], t / 4.0), i, words.length()))
			line.append(_on_mat(stroke[-1], i, words.length()))
			for again in 2:
				Brush.stroke(canvas, line, Ink.DARK, 5.0 - again, i * 7 + again, "pen", 0.8)


## A spot in one of the mat's letters, laid flat on the mat: everything narrows toward the door.
static func _on_mat(spot: Vector2, index: int, count: int) -> Vector2:
	var y := lerpf(-13.0, 14.0, spot.y)
	var across := ((index + 0.1 + spot.x * 0.8) / count - 0.5) * 1.86
	return Vector2(across * remap(y, -32, 32, 104, 156), y)


## The sign above the door, like an elevator's floor number.
static func floor_sign(canvas: CanvasItem) -> void:
	var rect := Rect2(-118, -31, 236, 62)
	for x in [-80.0, 80.0]:
		Brush.line(canvas, Vector2(x, -115), Vector2(x, -31), Ink.BLUE, 2.4, int(x) + 90)
	Brush.shade(canvas, Brush.moved(Brush.box(rect), Vector2(7, 8)), 60, 2)
	Brush.shape(canvas, Brush.box(rect), Color.WHITE, 3, 4.0, Ink.DARK)
	Brush.outline(canvas, Brush.box(rect.grow(-7)), 1.8, 4)


static func ceiling_lamp(canvas: CanvasItem) -> void:
	Brush.line(canvas, Vector2(0, -110), Vector2(0, -22), Ink.BLUE, 2.8, 2)
	var shade := PackedVector2Array([Vector2(-14, -22), Vector2(14, -22), Vector2(52, 14), Vector2(-52, 14)])
	Brush.shape(canvas, shade, Ink.GREEN, 3, 3.6, Ink.DARK)
	Brush.arc(canvas, Vector2(0, 14), Vector2(15, 13), 0.1, PI - 0.1, Ink.BLUE, 2.8, 4)
	for i in 5:
		var way := Vector2.from_angle(PI * (0.2 + i * 0.15))
		Brush.line(canvas, Vector2(0, 16) + way * 30, Vector2(0, 16) + way * (52 if i % 2 else 62), Ink.YELLOW.darkened(0.12), 4, i)


## A light switch, 76 by 104, up or down.
static func switch_on(canvas: CanvasItem) -> void:
	_switch(canvas, true)


static func switch_off(canvas: CanvasItem) -> void:
	_switch(canvas, false)


static func _switch(canvas: CanvasItem, on: bool) -> void:
	var plate := Rect2(-36, -46, 72, 92)
	Brush.shade(canvas, Brush.moved(Brush.box(plate), Vector2(6, 7)), 50, 2)
	Brush.shape(canvas, Brush.box(plate), Color.WHITE, 3, 3.4, Ink.DARK)
	for y in [-37.0, 37.0]:
		Brush.dot(canvas, Vector2(0, y), 2.6)
	Brush.outline(canvas, Brush.box(Rect2(-15, -26, 30, 52)), 2.2, 4)
	var knob := Rect2(-12, -23 if on else 0, 24, 23)
	Brush.hatch(canvas, Brush.box(Rect2(-13, 0 if on else -24, 26, 24)), -0.85, 4.0, Color(Ink.BLUE, 0.8), 1.4, 5)
	Brush.shape(canvas, Brush.box(knob), Ink.GREEN if on else Color("e4e8ef"), 6, 3.0, Ink.DARK)


## The fire alarm that resets your save, 150 by 180.
static func fire_alarm(canvas: CanvasItem) -> void:
	var rect := Rect2(-75, -90, 150, 180)
	Brush.shade(canvas, Brush.moved(Brush.box(rect), Vector2(9, 10)), 80, 2, 1.0, Ink.RED)
	Brush.shape(canvas, Brush.box(rect), Color("ff8a80"), 3, 4.6, Ink.RED)
	Brush.hatch(canvas, Brush.box(rect), -0.85, 5.0, Color(Ink.RED, 0.75), 2.0, 4)
	canvas.draw_rect(Rect2(-60, -78, 120, 46), Color.WHITE)
	Brush.outline(canvas, Brush.box(Rect2(-60, -78, 120, 46)), 2.4, 5, Ink.RED)
	Ink.words(canvas, "RESET", Vector2(0, -55), 36, Ink.RED, 4)
	canvas.draw_rect(Rect2(-54, -8, 108, 62), Color.WHITE)
	Brush.outline(canvas, Brush.box(Rect2(-54, -8, 108, 62)), 3.6, 6, Ink.DARK)
	Ink.words(canvas, "PULL", Vector2(0, 16), 34, Ink.DARK, 3)
	Brush.line(canvas, Vector2(-14, 38), Vector2(0, 47), Ink.DARK, 3.4, 7)
	Brush.line(canvas, Vector2(14, 38), Vector2(0, 47), Ink.DARK, 3.4, 8)


## A square frame for one thing in the Hall of fame, 74 wide. White inside if found, hatched over if not.
static func found_frame(canvas: CanvasItem) -> void:
	var rect := Rect2(-37, -37, 74, 74)
	Brush.shade(canvas, Brush.moved(Brush.box(rect), Vector2(5, 6)), 50, 2)
	Brush.shape(canvas, Brush.box(rect), Color.WHITE, 3, 3.2, Ink.DARK)


static func missing_frame(canvas: CanvasItem) -> void:
	var rect := Rect2(-37, -37, 74, 74)
	canvas.draw_rect(rect, Color("f3f1ea"))
	Brush.hatch(canvas, Brush.box(rect.grow(-3)), -0.85, 6.0, Color(Ink.GRAPHITE, 0.35), 1.5, 5, "pencil")
	for i in 4:
		Brush.line(canvas, Brush.box(rect)[i], Brush.box(rect)[(i + 1) % 4], Color(Ink.GRAPHITE, 0.7), 2.2, i, "pencil")
