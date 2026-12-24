## Every bin look in pen, for tools/bake_ink.gd. The back is drawn under the balls: its middle stays pale, so the
## numbers in front of it read at once, and only the mouth, the sides and the outline are dark.
extends RefCounted

const BOX := Rect2(100, 340, 560, 570)  # The part of the page the back's picture covers.
const FRONT_BOX := Rect2(130, 376, 460, 124)
const MIDDLE := Vector2(360, Game.BIN_TOP)
const MOUTH := Vector2(210, Game.MOUTH_DEPTH)
const HEAVY := 5.4
const BAND := 20.0  # How tall the rim's front is.
const BOX_BACK := 34.0  # How far the archive box's back wall stands above the mouth.
const BOX_LIP := 14.0


## A point on the bin's floor: 0 is the bottom left corner, 1 the bottom right.
static func floor_point(t: float) -> Vector2:
	var angle := lerpf(PI, 0.0, t)
	return Vector2(360, Game.BIN_BOTTOM) + Vector2(cos(angle) * 160.0, sin(angle) * Game.FLOOR_DIP)


## A point on the front: across from the left side to the right, down from the rim to the floor, both 0 to 1.
static func at(across: float, down: float) -> Vector2:
	return (MIDDLE + Vector2(-cos(PI * across), sin(PI * across)) * MOUTH).lerp(floor_point(across), down)


static func outline() -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in 25:
		points.append(MIDDLE + Vector2.from_angle(PI + PI * i / 24.0) * MOUTH)
	for i in 25:
		points.append(floor_point(1.0 - i / 24.0))
	return points


static func ring(canvas: CanvasItem, down: float, color: Color, width: float, seed := 3) -> void:
	var points := PackedVector2Array()
	for i in 41:
		points.append(at(i / 40.0, down))
	Brush.stroke(canvas, points, color, width, seed)


static func strip(from: float, to: float, top := 0.0, bottom := 1.0) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in 9:
		points.append(at(lerpf(from, to, i / 8.0), top))
	for i in 9:
		points.append(at(lerpf(to, from, i / 8.0), bottom))
	return points


static func back(canvas: CanvasItem, look: String) -> void:
	for shadow in [[Vector2(424, 874), Vector2(186, 25), -0.25, 6.0], [Vector2(400, 872), Vector2(150, 18), 0.6, 3.0]]:
		Brush.hatch(canvas, Brush.oval(shadow[0], shadow[1]), shadow[2], 4.4, Color(Ink.BLUE, 0.8), 1.4, 11, "pen", shadow[3])
	if look == "box":
		_box(canvas)
		return
	var body := outline()
	canvas.draw_colored_polygon(body, Ink.PAPER)
	match look:
		"mesh": _mesh(canvas, Ink.BLUE)
		"gold":
			Brush.hatch(canvas, body, 1.5, 15.0, Color(Ink.YELLOW, 0.5), 15.0, 3, "highlighter", 0.0)
			_mesh(canvas, Ink.BLUE)
		"wicker":
			Brush.hatch(canvas, body, 0.02, 16.0, Color(Ink.ORANGE, 0.3), 15.0, 3, "highlighter", 0.0)
			for i in range(1, 16):
				_seam(canvas, i / 16.0, Color(Ink.BLUE, 0.3), 1.5)
			for row in range(1, 14):  # Strands going over and under the stakes.
				for i in 16:
					if (i + row) % 2 == 0:
						for edge in [-0.018, 0.018]:
							var points := PackedVector2Array()
							for step in 6:
								points.append(at((i + step / 5.0) / 16.0, row / 14.0 + edge * sin(PI * (0.15 + step / 7.0))))
							Brush.stroke(canvas, points, Color(Ink.BLUE, 0.42), 1.6, row * 16 + i)
		"metal":
			for i in range(1, 19):  # Ribs, each with its own shadow.
				_seam(canvas, i / 19.0, Color(Ink.BLUE, 0.4), 1.7)
				if i % 2:
					Brush.hatch(canvas, strip(i / 19.0, (i + 0.34) / 19.0), 0.6, 6.0, Color(Ink.BLUE, 0.3), 1.2, i, "pen", 0.0)
			for down in [0.27, 0.3, 0.72, 0.75]:
				ring(canvas, down, Color(Ink.BLUE, 0.7), 2.0, int(down * 100))
	for side in [0.0, 1.0]:  # The sides turn away from the light.
		for deep in [0.15, 0.07]:
			Brush.hatch(canvas, strip(side, absf(side - deep)), 0.75 if deep > 0.1 else 0.05, 5.0, Color(Ink.BLUE, 0.55), 1.25, 6 + int(side), "pen", 0.5)
	var mouth := Brush.oval(MIDDLE, MOUTH, 60)
	canvas.draw_colored_polygon(mouth, Ink.PAPER)
	Brush.hatch(canvas, mouth, -0.5, 4.2, Color(Ink.BLUE, 0.85), 1.4, 8)
	Brush.hatch(canvas, mouth, 0.55, 4.6, Color(Ink.BLUE, 0.75), 1.3, 9)
	if look == "gold":
		Brush.arc(canvas, MIDDLE, MOUTH, PI, TAU, Color(Ink.YELLOW, 0.9), 13.0, 4)
	for pass_number in 3:  # The outline is reworked until it's the darkest thing on the page.
		var wide: float = [HEAVY, 3.2, 1.8][pass_number]
		var off := Vector2([0.0, 2.2, -2.6][pass_number], 0)
		Brush.arc(canvas, MIDDLE + Vector2(0, off.x * 0.6), MOUTH, PI * 0.99, PI * 2.01, Ink.DARK, wide, 4 + pass_number)
		Brush.line(canvas, body[0] + off, body[49] + off, Ink.DARK, wide, 1 + pass_number * 9)
		Brush.line(canvas, body[24] - off, body[25] - off, Ink.DARK, wide, 2 + pass_number * 9)
		Brush.arc(canvas, Vector2(360, Game.BIN_BOTTOM + off.x), Vector2(160, Game.FLOOR_DIP), -0.02, PI + 0.02, Ink.DARK, wide, 3 + pass_number)
	ring(canvas, 0.95, Ink.BLUE, 2.4)


## See-through wire diamonds, drawn lightly.
static func _mesh(canvas: CanvasItem, color: Color) -> void:
	Brush.hatch(canvas, outline(), -0.9, 9.0, Color(color, 0.17), 1.1, 5)
	for i in range(-4, 17):
		for slant in [0.25, -0.25]:
			var wire := PackedVector2Array()
			for step in 41:
				var across: float = i / 16.0 + slant * step / 40.0
				if across >= 0.0 and across <= 1.0:
					wire.append(at(across, step / 40.0))
			if wire.size() > 2:
				Brush.stroke(canvas, wire, Color(color, 0.36), 1.7, i * 2 + int(slant * 4) + 20)


static func _seam(canvas: CanvasItem, across: float, color: Color, width: float) -> void:
	Brush.line(canvas, at(across, 0.0), at(across, 1.0), color, width, int(across * 100))


## The archive box's corners: the back wall's top, then where the front lip meets each side.
static func _corners() -> Dictionary:
	var down := BOX_LIP / (Game.BIN_BOTTOM - Game.BIN_TOP)
	return {back_left = Vector2(158, Game.BIN_TOP - BOX_BACK), back_right = Vector2(562, Game.BIN_TOP - BOX_BACK),
			left = Vector2(150, Game.BIN_TOP).lerp(floor_point(0.0), down), right = Vector2(570, Game.BIN_TOP).lerp(floor_point(1.0), down)}


static func _box(canvas: CanvasItem) -> void:
	var c := _corners()
	var face := PackedVector2Array([c.left, c.right])
	for i in 25:
		face.append(floor_point(1.0 - i / 24.0))
	canvas.draw_colored_polygon(face, Ink.PAPER)
	Brush.hatch(canvas, face, 0.02, 16.0, Color(Ink.ORANGE, 0.3), 15.0, 3, "highlighter", 0.0)
	Brush.hatch(canvas, face, -0.9, 9.0, Color(Ink.BLUE, 0.17), 1.1, 5)
	for side in [0.0, 1.0]:
		Brush.hatch(canvas, strip(side, absf(side - 0.13), 0.08), 0.75, 5.0, Color(Ink.BLUE, 0.5), 1.25, 6 + int(side), "pen", 0.5)
	var inside := PackedVector2Array([c.back_left, c.back_right, c.right, c.left])
	canvas.draw_colored_polygon(inside, Ink.PAPER)
	Brush.hatch(canvas, inside, -0.5, 4.6, Color(Ink.BLUE, 0.8), 1.4, 8)
	Brush.hatch(canvas, inside, 0.55, 5.4, Color(Ink.BLUE, 0.6), 1.3, 9)
	for side in [[c.back_left, c.left, -1.0], [c.back_right, c.right, 1.0]]:  # The side flaps, folded out.
		var out := Vector2(side[2] * 38.0, 0)
		var flap := PackedVector2Array([side[0], side[0] + out + Vector2(0, 14), side[1] + out + Vector2(0, 18), side[1]])
		Brush.shape(canvas, flap, Ink.ORANGE.lerp(Color.WHITE, 0.35), 30 + int(side[2]), 3.0, Ink.DARK)
	for pass_number in 2:
		var wide: float = [HEAVY, 2.6][pass_number]
		var off := pass_number * 2.2
		Brush.line(canvas, c.back_left, c.back_right, Ink.DARK, wide * 0.8, 1 + pass_number)
		Brush.line(canvas, c.left + Vector2(off, 0), floor_point(0.0) + Vector2(off, 0), Ink.DARK, wide, 4 + pass_number)
		Brush.line(canvas, c.right - Vector2(off, 0), floor_point(1.0) - Vector2(off, 0), Ink.DARK, wide, 6 + pass_number)
		Brush.arc(canvas, Vector2(360, Game.BIN_BOTTOM + off), Vector2(160, Game.FLOOR_DIP), 0, PI, Ink.DARK, wide, 8 + pass_number)
	for x in [-1.0, 1.0]:  # Hand holes.
		var hole := Brush.oval(Vector2(360 + x * 105, Game.BIN_TOP + 88), Vector2(27, 10))
		canvas.draw_colored_polygon(hole, Ink.PAPER)
		Brush.hatch(canvas, hole, -0.6, 3.4, Ink.BLUE, 1.5, 4)
		Brush.outline(canvas, hole, 2.4, 6)
	var label := Rect2(268, Game.BIN_TOP + 62, 184, 60)
	canvas.draw_rect(label, Color.WHITE)
	Brush.shade(canvas, Brush.moved(Brush.box(label), Vector2(5, 5)), 26, 4)
	canvas.draw_rect(label, Color.WHITE)
	Brush.outline(canvas, Brush.box(label), 2.6, 5)
	Ink.words(canvas, "ARCHIVE", label.get_center(), 36, Ink.RED, 4)


## The front lip, over the balls.
static func front(canvas: CanvasItem, look: String) -> void:
	if look == "box":
		var c := _corners()
		var drop := Vector2(0, 17)
		canvas.draw_colored_polygon(PackedVector2Array([c.left, c.right, c.right + drop, c.left + drop]), Ink.PAPER)
		var wave := PackedVector2Array()
		for i in 81:  # The wavy middle of the cardboard.
			wave.append(c.left.lerp(c.right, i / 80.0) + Vector2(0, 8.5 + (4.5 if i % 2 else -4.5)))
		Brush.stroke(canvas, wave, Color(Ink.BLUE, 0.75), 1.5, 3)
		for off in [0.0, 1.8]:
			Brush.line(canvas, c.left + Vector2(0, off), c.right + Vector2(0, off), Ink.DARK, 4.6 - off, 7 + int(off))
			Brush.line(canvas, c.left + drop + Vector2(0, off), c.right + drop + Vector2(0, off), Ink.DARK, 3.4 - off, 9 + int(off))
		return
	var band := PackedVector2Array()
	for i in 49:
		band.append(MIDDLE + Vector2.from_angle(PI * i / 48.0) * MOUTH)
	var lower := Brush.moved(band, Vector2(0, BAND))
	lower.reverse()
	canvas.draw_colored_polygon(band + lower, Ink.PAPER)
	match look:
		"gold":
			Brush.arc(canvas, MIDDLE + Vector2(0, BAND / 2), MOUTH, 0.02, PI - 0.02, Ink.PAPER, BAND, 3)
			Brush.stroke(canvas, Brush.moved(band, Vector2(0, BAND / 2)), Color(Ink.YELLOW, 0.95), BAND, 3, "highlighter")
		"wicker":
			Brush.stroke(canvas, Brush.moved(band, Vector2(0, BAND / 2)), Color(Ink.ORANGE, 0.45), BAND, 3, "highlighter")
	for i in 60:  # Round metal: tone at both ends, bare paper where the light hits. The basket's rim is a braid all along.
		var t := i / 59.0
		if look != "wicker" and t > 0.2 and t < 0.66:
			continue
		var top := MIDDLE + Vector2(-cos(PI * t), sin(PI * t)) * MOUTH
		if look == "wicker":
			if i % 2 == 0:
				Brush.line(canvas, top + Vector2(-6, 2), top + Vector2(6, BAND - 1), Ink.BLUE, 2.0, i)
		else:
			Brush.line(canvas, top + Vector2(2, 2), top + Vector2(-2, BAND - 1), Color(Ink.BLUE, 0.8), 1.4, i)
	for pass_number in 2:
		var off := pass_number * 1.8
		Brush.arc(canvas, MIDDLE + Vector2(0, off), MOUTH, -0.02, PI + 0.02, Ink.DARK, [HEAVY, 2.4][pass_number], 5 + pass_number)
		Brush.arc(canvas, MIDDLE + Vector2(0, BAND + off), MOUTH * Vector2(0.995, 1.0), 0.03, PI - 0.03, Ink.DARK, [3.8, 1.8][pass_number], 7 + pass_number)
	if look == "metal":
		Brush.arc(canvas, MIDDLE + Vector2(0, BAND * 0.55), MOUTH, 0.1, PI - 0.1, Color(Ink.BLUE, 0.8), 1.8, 9)
	if look == "gold":
		for t in [0.22, 0.45, 0.8]:
			Brush.sparkle(canvas, MIDDLE + Vector2(-cos(PI * t), sin(PI * t)) * MOUTH + Vector2(0, BAND / 2), 12.0)


## A small drawing of a bin, its mouth this wide.
static func icon(canvas: CanvasItem, look: String, center: Vector2, width: float) -> void:
	var half := width / 2.0
	var tall := width * 1.05
	var top := center.y - tall / 2.0
	var pen := maxf(2.0, width * 0.034)
	var oval := Vector2(half, width * 0.12)
	var corners := PackedVector2Array([Vector2(center.x - half, top), Vector2(center.x + half, top),
			Vector2(center.x + half * 0.76, top + tall), Vector2(center.x - half * 0.76, top + tall)])
	var fill: Color = {"wicker": Ink.ORANGE.lerp(Color.WHITE, 0.4), "box": Ink.ORANGE.lerp(Color.WHITE, 0.4), "gold": Ink.YELLOW}.get(look, Color.WHITE)
	var body := corners.duplicate()
	if look != "box":  # A round bin's bottom curves.
		for i in range(1, 12):
			body.insert(2 + i, corners[2].lerp(corners[3], i / 12.0) + Vector2(0, sin(PI * i / 12.0) * oval.y))
	Brush.tint(canvas, body, fill, 4)
	var spot := func(t: float, down: float) -> Vector2:
		return corners[0].lerp(corners[1], t).lerp(corners[3].lerp(corners[2], t), down) + Vector2(0, sin(PI * t) * oval.y)
	match look:
		"mesh", "gold":
			for i in range(-2, 8):
				for slant in [0.3, -0.3]:
					var from := clampf(i / 6.0, 0.0, 1.0)
					var to: float = clampf(i / 6.0 + slant, 0.0, 1.0)
					if absf(from - to) > 0.02:
						Brush.line(canvas, spot.call(from, (from - i / 6.0) / slant), spot.call(to, (to - i / 6.0) / slant), Color(Ink.BLUE, 0.6), pen * 0.5, i + 9)
		"wicker":
			for row in range(1, 7):
				for i in 8:
					if (i + row) % 2 == 0:
						Brush.line(canvas, spot.call(i / 8.0, row / 7.0), spot.call((i + 1) / 8.0, row / 7.0), Ink.BLUE, pen * 0.8, row * 8 + i)
		"metal":
			for i in range(1, 8):
				Brush.line(canvas, spot.call(i / 8.0, 0.02), spot.call(i / 8.0, 0.98), Color(Ink.BLUE, 0.6), pen * 0.55, i)
			for down in [0.3, 0.72]:
				Brush.arc(canvas, Vector2(center.x, top + tall * down), oval * Vector2(1.0 - down * 0.24, 1.0), 0.05, PI - 0.05, Ink.BLUE, pen * 0.7, 3)
		"box":
			var label := Rect2(center + Vector2(-width * 0.26, -width * 0.02), Vector2(width * 0.52, width * 0.26))
			canvas.draw_rect(label, Color.WHITE)
			Brush.outline(canvas, Brush.box(label), pen * 0.6, 3)
			Brush.line(canvas, label.position + label.size * Vector2(0.2, 0.5), label.position + label.size * Vector2(0.8, 0.5), Ink.RED, pen, 3)
	Brush.line(canvas, corners[0], corners[3], Ink.DARK, pen * 1.4, 20)
	Brush.line(canvas, corners[1], corners[2], Ink.DARK, pen * 1.4, 21)
	if look == "box":
		Brush.line(canvas, corners[3], corners[2], Ink.DARK, pen * 1.4, 22)
		Brush.line(canvas, corners[0], corners[1], Ink.DARK, pen * 1.4, 23)
		for side in [-1.0, 1.0]:  # Flaps.
			var corner := Vector2(center.x + side * half, top)
			Brush.path(canvas, PackedVector2Array([corner, corner + Vector2(side * width * 0.2, -width * 0.14),
					corner + Vector2(-side * width * 0.22, -width * 0.14), corner + Vector2(-side * width * 0.06, 0)]), Ink.DARK, pen)
		return
	Brush.arc(canvas, Vector2(center.x, top + tall), oval * Vector2(0.76, 1.0), 0, PI, Ink.DARK, pen * 1.4, 24)
	var mouth := Brush.oval(Vector2(center.x, top), oval)
	canvas.draw_colored_polygon(mouth, Ink.PAPER)
	Brush.hatch(canvas, mouth, -0.5, 3.4, Ink.BLUE, 1.3, 8)
	Brush.arc(canvas, Vector2(center.x, top), oval, 0, TAU + 0.3, Ink.DARK, pen * 1.4, 9)
	if look == "gold":
		Brush.sparkle(canvas, Vector2(center.x + half * 0.9, top - oval.y * 0.4), width * 0.13)
