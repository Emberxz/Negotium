class_name BossDoodles
## A red pen caricature for each boss, showing what they do to you. It reads big on their memo and
## tiny beside their name, where the fine detail is left out. Unknown bosses get the plain manager's face.
## Everything is measured in head radii from the middle of the head, and fits about 1.4 radii each way.

const RED := Doodle.RED_PEN
const COFFEE := Color("9a6436")
const ICE := Color("bfe0fb")
const TAPE := Color("f28b82")
const DETAIL_SIZE := 18.0  # Faces at least this big get the fine detail.


static func face(canvas: CanvasItem, title: String, center: Vector2, size: float) -> void:
	var pen := Pen.new(canvas, center, size)
	match title:
		"Budget Cuts": _budget_cuts(pen)
		"Desk Fan": _desk_fan(pen)
		"Coffee Spill": _coffee_spill(pen)
		"Paper Jam": _paper_jam(pen)
		"IT Outage": _it_outage(pen)
		"Reply All": _reply_all(pen)
		"The Merger": _the_merger(pen)
		"Paperwork Pileup": _paperwork_pileup(pen)
		"The Audit": _the_audit(pen)
		"Hiring Freeze": _hiring_freeze(pen)
		"Mandatory Meeting": _mandatory_meeting(pen)
		"Red Tape": _red_tape(pen)
		_: Doodle.manager_face(canvas, center, size)


## Draws in head radii, so one drawing works at any size.
class Pen:
	var canvas: CanvasItem
	var center: Vector2
	var r: float
	var width: float
	var fine: bool

	func _init(on: CanvasItem, middle: Vector2, size: float) -> void:
		canvas = on
		center = middle
		r = size
		width = maxf(1.5, size * 0.057)
		fine = size >= DETAIL_SIZE

	func at(x: float, y: float) -> Vector2:
		return center + Vector2(x, y) * r

	func line(x: float, y: float, x2: float, y2: float, color := RED, thick := 1.0) -> void:
		Doodle.line(canvas, at(x, y), at(x2, y2), color, width * thick, int(absf(x * 31 + y * 17 + x2 * 7 + y2) * 10))

	func oval(x: float, y: float, w: float, h: float, color := RED, thick := 1.0, from := 0.3, to := 0.3 + TAU + 0.3) -> void:
		Doodle.arc(canvas, at(x, y), Vector2(w, h) * r, from, to, color, width * thick, int(absf(x * 13 + y * 29 + w * 5) * 10) + 3)

	func disc(x: float, y: float, w: float, h: float, color: Color) -> void:
		var points := PackedVector2Array()
		for i in 24:
			points.append(at(x, y) + Vector2.from_angle(TAU * i / 24.0) * Vector2(w, h) * r)
		canvas.draw_colored_polygon(points, color)

	func dot(x: float, y: float, radius: float, color := RED) -> void:
		canvas.draw_circle(at(x, y), radius * r, color)

	## A filled shape, with a pen outline unless outline is fully clear.
	func shape(corners: Array, fill: Color, outline := RED, thick := 1.0) -> void:
		var points := PackedVector2Array()
		for corner in corners:
			points.append(at(corner.x, corner.y))
		canvas.draw_colored_polygon(points, fill)
		if outline.a > 0.0:
			points.append(points[0])
			canvas.draw_polyline(points, outline, width * thick, true)

	## Two cross eyebrows, slanting down toward the nose.
	func brows(y: float, spread := 0.38) -> void:
		for side in [-1.0, 1.0]:
			line(side * (spread + 0.22), y - 0.13, side * (spread - 0.2), y + 0.02)

	func eyes(y := -0.1, spread := 0.35, radius := 0.08) -> void:
		for side in [-1.0, 1.0]:
			dot(side * spread, y, radius)

	func tie(y := 1.0, lean := 0.0, x := 0.0) -> void:
		shape([Vector2(x, y), Vector2(x - 0.15 + lean * 0.6, y + 0.4), Vector2(x + lean, y + 0.56),
				Vector2(x + 0.15 + lean * 0.6, y + 0.4)], RED, RED, 0.5)


## Pinched, mean, and snipping their own tie with big scissors.
static func _budget_cuts(pen: Pen) -> void:
	pen.oval(0, -0.05, 0.82, 1.0)
	pen.brows(-0.42, 0.3)
	pen.eyes(-0.18, 0.28)
	pen.line(-0.2, 0.42, 0.2, 0.38)  # A thin, tight mouth.
	pen.tie(0.95)
	# Scissors: two finger loops and two crossed blades.
	pen.shape([Vector2(0.62, 0.62), Vector2(-0.18, 0.08), Vector2(0.45, 0.78)], Color.WHITE)
	pen.shape([Vector2(0.62, 0.62), Vector2(-0.12, 1.1), Vector2(0.74, 0.8)], Color.WHITE)
	pen.oval(0.98, 0.52, 0.27, 0.22, RED, 1.6)
	pen.oval(0.92, 1.08, 0.22, 0.27, RED, 1.6)
	pen.line(0.62, 0.66, 0.78, 0.6, RED, 1.6)
	pen.line(0.66, 0.74, 0.82, 0.9, RED, 1.6)
	pen.dot(0.55, 0.67, 0.07)
	if pen.fine:
		pen.line(-0.5, 0.9, -0.3, 1.05)  # Snipped bits.
		pen.line(-0.55, 1.2, -0.38, 1.18)


## Squinting into a gale: hair and tie streaming sideways.
static func _desk_fan(pen: Pen) -> void:
	pen.oval(-0.05, 0, 0.92, 0.95)
	for i in 5 if pen.fine else 3:  # Hair blown flat to the right.
		var y := -0.93 + i * (0.09 if pen.fine else 0.15)
		var x := 0.0 + i * 0.13
		pen.line(x, y, x + 0.55, y - 0.2)
		pen.line(x + 0.55, y - 0.2, 1.35, y + 0.02)
	for side in [-1.0, 1.0]:  # Screwed up eyes.
		pen.line(side * 0.55, -0.22, side * 0.2, -0.1)
		pen.line(side * 0.55, 0.02, side * 0.2, -0.1)
	pen.oval(0.05, 0.45, 0.32, 0.13)
	pen.tie(0.95, 0.75)
	for y in [-0.35, 0.15, 0.62]:
		pen.line(-1.42, y, -1.08, y)


## Coffee poured over their head, running down their face.
static func _coffee_spill(pen: Pen) -> void:
	pen.oval(0, 0.05, 0.95, 0.95)
	pen.shape([Vector2(-0.93, -0.18), Vector2(-0.78, -0.62), Vector2(-0.35, -0.9), Vector2(0.25, -0.93), Vector2(0.75, -0.65),
			Vector2(0.93, -0.2), Vector2(0.72, -0.3), Vector2(0.64, 0.3), Vector2(0.5, -0.38), Vector2(0.2, -0.42), Vector2(0.08, -0.14),
			Vector2(-0.06, -0.45), Vector2(-0.48, -0.36), Vector2(-0.6, 0.12), Vector2(-0.72, -0.28)], COFFEE, COFFEE.darkened(0.3))
	for drop in [Vector2(0.64, 0.6), Vector2(-0.6, 0.4), Vector2(1.12, 0.1)]:
		pen.disc(drop.x, drop.y, 0.09, 0.13, COFFEE)
	for side in [-1.0, 1.0]:  # Heavy lids.
		pen.line(side * 0.52, -0.04, side * 0.16, -0.04)
		pen.dot(side * 0.34, 0.07, 0.07)
	pen.oval(0, 0.55, 0.33, 0.2, RED, 1.0, PI * 1.1, PI * 1.9)
	# The tipped mug that did it.
	pen.shape([Vector2(0.28, -1.34), Vector2(0.8, -1.12), Vector2(0.6, -0.72), Vector2(0.08, -0.94)], Color.WHITE)
	pen.oval(0.8, -0.9, 0.17, 0.17, RED, 1.0, -PI * 0.45, PI * 0.7)
	pen.tie(1.0)


## A whole sheet jammed in their mouth.
static func _paper_jam(pen: Pen) -> void:
	pen.oval(0, -0.05, 0.98, 0.93)
	pen.brows(-0.52)
	for side in [-1.0, 1.0]:  # Popping eyes.
		pen.oval(side * 0.36, -0.22, 0.18, 0.18)
		pen.dot(side * 0.36, -0.22, 0.06)
	pen.disc(0, 0.38, 0.6, 0.22, RED)
	pen.shape([Vector2(-0.46, 0.34), Vector2(0.46, 0.3), Vector2(0.66, 1.3), Vector2(0.4, 1.18), Vector2(0.22, 1.42),
			Vector2(-0.05, 1.2), Vector2(-0.32, 1.38), Vector2(-0.58, 1.2)], Color.WHITE)
	if pen.fine:
		for y in [0.58, 0.8, 1.02]:
			pen.line(-0.34, y, 0.34, y - 0.05, Doodle.INK, 0.6)
		for side in [-1.0, 1.0]:  # Bulging cheeks.
			pen.oval(side * 0.7, 0.25, 0.18, 0.18, RED, 0.8, PI * (0.5 - side * 0.8), PI * (0.5 - side * 0.2))


## Crossed out eyes and their own plug pulled out.
static func _it_outage(pen: Pen) -> void:
	pen.oval(-0.08, 0, 0.93, 0.95)
	for x in [-0.45, 0.25]:
		pen.line(x - 0.18, -0.36, x + 0.18, 0.0, RED, 1.3)
		pen.line(x + 0.18, -0.36, x - 0.18, 0.0, RED, 1.3)
	pen.line(-0.45, 0.45, 0.25, 0.45)
	if pen.fine:
		pen.oval(0.05, 0.47, 0.12, 0.17, RED, 1.0, 0.0, PI)  # Tongue out.
	# The cable from the top of their head, down to a plug hanging free.
	var cable := PackedVector2Array()
	for spot in [Vector2(-0.1, -0.95), Vector2(0.2, -1.32), Vector2(0.75, -1.3), Vector2(1.15, -0.85), Vector2(0.98, -0.3),
			Vector2(1.18, 0.2), Vector2(1.14, 0.55)]:
		cable.append(pen.at(spot.x, spot.y))
	pen.canvas.draw_polyline(cable, RED, pen.width, true)
	pen.shape([Vector2(0.92, 0.55), Vector2(1.36, 0.55), Vector2(1.3, 0.95), Vector2(0.98, 0.95)], RED)
	for x in [1.04, 1.24]:
		pen.line(x, 0.95, x, 1.22, RED, 1.4)
	pen.tie(0.95)


## Everyone talking at once: a face full of mouths, and envelopes flying off.
static func _reply_all(pen: Pen) -> void:
	pen.oval(0, 0, 0.98, 0.98)
	pen.eyes(-0.45, 0.32, 0.09)
	for mouth in [[-0.4, -0.05, 0.3, 0.18], [0.42, 0.08, 0.27, 0.22], [-0.05, 0.52, 0.44, 0.24]]:
		pen.disc(mouth[0], mouth[1], mouth[2], mouth[3], RED)
		if pen.fine:
			pen.disc(mouth[0], mouth[1] - mouth[3] * 0.55, mouth[2] * 0.6, mouth[3] * 0.2, Color.WHITE)
	for mail in [Vector2(-1.15, -0.8), Vector2(1.12, -0.65), Vector2(1.1, 0.82)]:
		var w := 0.3
		var h := 0.2
		pen.shape([mail + Vector2(-w, -h), mail + Vector2(w, -h), mail + Vector2(w, h), mail + Vector2(-w, h)], Color.WHITE, RED, 0.7)
		if pen.fine:
			pen.line(mail.x - w, mail.y - h, mail.x, mail.y + 0.02, RED, 0.6)
			pen.line(mail.x, mail.y + 0.02, mail.x + w, mail.y - h, RED, 0.6)


## Two managers squeezed into one, pressed from both sides.
static func _the_merger(pen: Pen) -> void:
	for side in [-1.0, 1.0]:
		pen.disc(side * 0.42, 0, 0.6, 0.96, Color.WHITE)
		pen.oval(side * 0.42, 0, 0.6, 0.96)
	# One frowns, one grins too hard.
	pen.line(-0.82, -0.45, -0.4, -0.28)
	pen.line(0.3, -0.42, 0.75, -0.5)
	for x in [-0.66, -0.26, 0.26, 0.66]:
		pen.dot(x, -0.15, 0.08)
	pen.oval(-0.46, 0.52, 0.28, 0.17, RED, 1.0, PI * 1.1, PI * 1.9)
	pen.oval(0.46, 0.3, 0.28, 0.24, RED, 1.0, PI * 0.1, PI * 0.9)
	for side in [-1.0, 1.0]:  # Arrows pushing in.
		pen.line(side * 1.5, 0, side * 1.12, 0, RED, 1.3)
		pen.line(side * 1.12, 0, side * 1.3, -0.17, RED, 1.3)
		pen.line(side * 1.12, 0, side * 1.3, 0.17, RED, 1.3)
	pen.tie(0.9, -0.2)
	pen.tie(0.9, 0.2)


## Peeking over a stack of paper they'll never finish.
static func _paperwork_pileup(pen: Pen) -> void:
	pen.oval(0, -0.25, 0.85, 0.85)
	pen.brows(-0.68, 0.32)
	for side in [-1.0, 1.0]:
		pen.oval(side * 0.32, -0.36, 0.19, 0.19)
		pen.dot(side * 0.32, -0.3, 0.08)
	var sheets := 5 if pen.fine else 3
	var tall := 1.3 / sheets
	for i in sheets:
		var y := 1.3 - (i + 1) * tall
		var x := [0.0, 0.12, -0.1, 0.07, -0.04][i] as float
		pen.shape([Vector2(x - 1.15, y), Vector2(x + 1.15, y), Vector2(x + 1.15, y + tall), Vector2(x - 1.15, y + tall)],
				Color.WHITE, RED, 0.7)
	for side in [-1.0, 1.0]:  # Fingers over the top.
		for i in 3:
			pen.disc(side * (0.62 + i * 0.14), 0.02, 0.07, 0.13, Color.WHITE)
			pen.oval(side * (0.62 + i * 0.14), 0.02, 0.07, 0.13, RED, 0.7)


## A magnifying glass at one eye and a long calculator tape.
static func _the_audit(pen: Pen) -> void:
	pen.oval(0, -0.05, 0.93, 0.98)
	pen.line(-0.6, -0.5, -0.2, -0.42)
	pen.dot(-0.36, -0.2, 0.08)
	pen.line(-0.28, 0.45, 0.22, 0.45)
	# The lens, with one huge eye behind it, and its handle.
	pen.disc(0.38, -0.2, 0.46, 0.46, Color("e4f1fb"))
	pen.oval(0.38, -0.2, 0.46, 0.46, RED, 1.5)
	pen.dot(0.38, -0.2, 0.2)
	pen.dot(0.31, -0.27, 0.06, Color.WHITE)
	pen.line(0.72, 0.13, 1.25, 0.66, RED, 2.6)
	# The tape curling out below.
	pen.shape([Vector2(-1.3, 0.2), Vector2(-0.72, 0.28), Vector2(-0.86, 1.34), Vector2(-1.06, 1.2), Vector2(-1.24, 1.38),
			Vector2(-1.42, 1.26)], Color.WHITE, RED, 0.7)
	for i in 4 if pen.fine else 2:
		var y := 0.46 + i * (0.19 if pen.fine else 0.36)
		pen.line(-1.22 - i * 0.02, y, -0.9 - i * 0.02, y + 0.04, Doodle.INK, 0.6)
	pen.tie(0.95)


## Frozen stiff: blue with cold, icicles hanging off, lips gone blue.
static func _hiring_freeze(pen: Pen) -> void:
	pen.disc(0, -0.05, 0.94, 0.94, ICE)
	pen.oval(0, -0.05, 0.95, 0.95)
	pen.eyes(-0.2)
	pen.brows(-0.45)
	var lips := PackedVector2Array()
	for spot in [Vector2(-0.34, 0.38), Vector2(-0.17, 0.3), Vector2(0, 0.4), Vector2(0.17, 0.3), Vector2(0.34, 0.38)]:
		lips.append(pen.at(spot.x, spot.y))
	pen.canvas.draw_polyline(lips, Doodle.INK, pen.width * 2.0, true)
	for icicle in [[-0.62, 0.62, 0.5], [-0.3, 0.83, 0.62], [0.04, 0.89, 0.4], [0.38, 0.8, 0.68], [0.68, 0.57, 0.42]]:
		var x: float = icicle[0]
		var y: float = icicle[1]
		pen.shape([Vector2(x - 0.13, y), Vector2(x + 0.13, y), Vector2(x, y + icicle[2])], ICE, Doodle.INK, 0.6)
	# A cap of snow with its own drips.
	pen.shape([Vector2(-0.82, -0.55), Vector2(-0.6, -0.95), Vector2(0, -1.15), Vector2(0.6, -0.95), Vector2(0.82, -0.55),
			Vector2(0.55, -0.66), Vector2(0.4, -0.45), Vector2(0.22, -0.7), Vector2(-0.2, -0.68), Vector2(-0.36, -0.5),
			Vector2(-0.52, -0.68)], Color.WHITE, Doodle.INK, 0.7)


## Droning on and on, with the clock behind them.
static func _mandatory_meeting(pen: Pen) -> void:
	pen.oval(-0.22, 0.12, 0.88, 0.92)
	for side in [-1.0, 1.0]:  # Eyes shut, enjoying the sound of their voice.
		pen.oval(-0.22 + side * 0.33, -0.12, 0.17, 0.12, RED, 1.0, PI * 1.05, PI * 1.95)
	pen.disc(-0.2, 0.52, 0.4, 0.29, RED)
	if pen.fine:
		pen.disc(-0.2, 0.68, 0.22, 0.09, TAPE)
	# The bubble that never ends.
	pen.disc(0.72, -0.85, 0.72, 0.45, Color.WHITE)
	pen.oval(0.72, -0.85, 0.72, 0.45)
	pen.shape([Vector2(0.28, -0.53), Vector2(0.02, -0.12), Vector2(0.62, -0.44)], Color.WHITE, Color.TRANSPARENT)
	pen.line(0.28, -0.52, 0.02, -0.12)
	pen.line(0.02, -0.12, 0.62, -0.43)
	if pen.fine:
		Doodle.text(pen.canvas, "blah", pen.at(0.72, -1.02), int(pen.r * 0.34), RED)
		Doodle.text(pen.canvas, "blah...", pen.at(0.76, -0.7), int(pen.r * 0.34), RED)
	else:
		for x in [0.4, 0.72, 1.04]:
			pen.dot(x, -0.85, 0.09)
	pen.tie(1.05, 0.0, -0.22)


## Wound up in red tape until only one eye shows.
static func _red_tape(pen: Pen) -> void:
	pen.oval(0, 0, 0.95, 0.98)
	pen.brows(-0.5, 0.36)
	pen.oval(0.36, -0.22, 0.2, 0.2)
	pen.dot(0.36, -0.22, 0.09)
	for band in [[Vector2(-1.02, -0.66), Vector2(0.55, -0.98), 0.2], [Vector2(-1.04, -0.3), Vector2(0.04, -0.04), 0.27],
			[Vector2(-1.0, 0.54), Vector2(1.04, 0.08), 0.28], [Vector2(-0.84, 0.56), Vector2(0.92, 0.66), 0.22]]:
		var from: Vector2 = band[0]
		var to: Vector2 = band[1]
		var down := Vector2(0, band[2])
		pen.shape([from, to, to + down, from + down], TAPE, RED, 0.8)
	# A loose end flapping off.
	pen.shape([Vector2(1.0, 0.1), Vector2(1.38, 0.42), Vector2(1.2, 0.46), Vector2(1.3, 0.68), Vector2(0.96, 0.4)], TAPE, RED, 0.8)
	pen.tie(1.0)
