## What the coworker points at in each office event. Each one draws around 0, 0, about 130 wide.
extends RefCounted

const DESK := preload("res://tools/draw_desk.gd")


static func prop(canvas: CanvasItem, which: String) -> void:
	match which:
		"cake":
			Brush.hatch(canvas, Brush.oval(Vector2(8, 60), Vector2(74, 10)), -0.2, 4, Color(Ink.BLUE, 0.7), 1.3, 2)
			Brush.shape(canvas, PackedVector2Array([Vector2(-58, 14), Vector2(40, -22), Vector2(58, -4), Vector2(58, 0)]), Color.WHITE, 1)
			Brush.shape(canvas, PackedVector2Array([Vector2(-58, 14), Vector2(58, -4), Vector2(58, 56), Vector2(-58, 56)]), Ink.ORANGE.lightened(0.5), 2)
			Brush.line(canvas, Vector2(-56, 20), Vector2(56, 3), Ink.PINK, 13, 3, "highlighter")
			Brush.line(canvas, Vector2(-56, 40), Vector2(56, 30), Ink.PINK, 8, 4, "highlighter")
			for i in 2:
				Brush.line(canvas, Vector2(-57, 34 + i * 12), Vector2(57, 24 + i * 11), Ink.BLUE, 1.6, 5 + i)
			Brush.shape(canvas, Brush.box(Rect2(4, -50, 9, 40)), Ink.SKY, 7, 2.4)
			Brush.shape(canvas, PackedVector2Array([Vector2(8, -76), Vector2(16, -60), Vector2(8, -52), Vector2(1, -60)]), Ink.ORANGE, 8, 2.2, Ink.RED)
		"ticket":
			var ticket := Rect2(-70, -28, 140, 76)
			Brush.shade(canvas, Brush.moved(Brush.box(ticket), Vector2(9, 9)), 60, 3)
			Brush.shape(canvas, Brush.box(ticket), Ink.YELLOW, 2)
			for y in range(-24, 46, 9):
				Brush.line(canvas, Vector2(-38, y), Vector2(-38, y + 5), Ink.BLUE, 2, y)
			Ink.words(canvas, "LOTTERY", Vector2(16, -10), 20, Ink.RED, 1)
			Ink.words(canvas, "No. 7", Vector2(16, 20), 34, Ink.DARK, 3)
		"cabinet":
			Brush.shade(canvas, Brush.moved(Brush.box(Rect2(-48, -70, 96, 130)), Vector2(11, 6)), 70, 4)
			for i in 3:
				var drawer := Rect2(-48, -70 + i * 43, 96, 43)
				Brush.shape(canvas, Brush.box(drawer), Color("e4e8ef"), 5 + i)
				Brush.shape(canvas, Brush.box(Rect2(-18, drawer.position.y + 9, 36, 11)), Color.WHITE, 9 + i, 1.8)
				Brush.line(canvas, Vector2(-12, drawer.position.y + 30), Vector2(12, drawer.position.y + 30), Ink.DARK, 5, i)
		"rota":  # The shift list, with one name circled.
			_paper(canvas, Rect2(-60, -72, 120, 136), 3)
			Ink.words(canvas, "SHIFTS", Vector2(0, -52), 24, Ink.DARK, 2)
			for i in 3:
				Ink.words(canvas, ["Lee", "Dana", "Sam"][i], Vector2(0, -20 + i * 34), 26, Ink.BLUE, 1)
			Brush.arc(canvas, Vector2(0, 14), Vector2(46, 19), 0.2, TAU + 0.7, Ink.RED, 3.4, 3)
		"printer":
			DESK.item(canvas, "Copy Machine", 3)
			_paper(canvas, Rect2(-84, -106, 168, 44), 5)
			Ink.words(canvas, "JAM: TRAY 3", Vector2(0, -84), 24, Ink.RED, 2)
		"desks":  # Two desks trading places.
			for x in [-76.0, 14.0]:
				for leg in [7.0, 57.0]:
					Brush.line(canvas, Vector2(x + leg, 26), Vector2(x + leg, 62), Ink.DARK, 4, int(x + leg))
				Brush.shape(canvas, Brush.box(Rect2(x, 14, 64, 13)), Ink.ORANGE.lightened(0.3), int(x) + 90)
			for way in [1.0, -1.0]:
				var middle := Vector2(0, -22)
				Brush.arc(canvas, middle, Vector2(48, 32), PI * (1.12 if way > 0 else 0.12), PI * (1.85 if way > 0 else 0.85), Ink.RED, 4, 4)
				var tip := middle + Vector2.from_angle(PI * (1.85 if way > 0 else 0.85)) * Vector2(48, 32)
				for barb in [Vector2(-16, -4), Vector2(3, -17)]:
					Brush.line(canvas, tip, tip + barb * way, Ink.RED, 4, 6)
		"spreadsheet":
			_paper(canvas, Rect2(-70, -58, 140, 116), 6)
			Brush.color_in(canvas, Brush.box(Rect2(-69, -57, 138, 27)), Ink.GREEN, 4)
			for i in range(1, 4):
				Brush.line(canvas, Vector2(-70, -58 + i * 29), Vector2(70, -58 + i * 29), Ink.BLUE, 1.6, i)
				Brush.line(canvas, Vector2(-70 + i * 35, -58), Vector2(-70 + i * 35, 58), Ink.BLUE, 1.6, 10 + i)
			Ink.shout(canvas, "16?", Vector2(12, 14), 46, Ink.RED, 4)
		"form":  # Longer than it has any right to be, curling onto the floor.
			_paper(canvas, Rect2(-44, -96, 88, 158), 7)
			for i in 9:
				Brush.line(canvas, Vector2(-33, -78 + i * 12), Vector2(33 - (i % 3) * 11, -78 + i * 12), Ink.BLUE, 2, i)
			Brush.line(canvas, Vector2(-20, 44), Vector2(34, 44), Ink.DARK, 2.4, 12)
			Ink.words(canvas, "x", Vector2(-30, 34), 28, Ink.RED, 2)
			Brush.arc(canvas, Vector2(56, 48), Vector2(13, 13), -PI * 0.5, PI, Ink.BLUE, 3, 5)
			Brush.line(canvas, Vector2(44, 62), Vector2(58, 62), Ink.BLUE, 3, 6)
		"shredder":  # A memo already on its way in.
			_paper(canvas, Rect2(-32, -104, 64, 74), 8)
			Ink.words(canvas, "MEMO", Vector2(0, -82), 22, Ink.RED, 2)
			for i in 2:
				Brush.line(canvas, Vector2(-22, -60 + i * 11), Vector2(22, -60 + i * 11), Ink.BLUE, 1.8, i)
			DESK.item(canvas, "Paper Shredder", 3)
		"cups":  # The whole team's order in one tray.
			for i in 3:
				var at := Vector2(-48 + i * 48, 0)
				var cup := PackedVector2Array([at + Vector2(-20, -36), at + Vector2(20, -36), at + Vector2(14, 38), at + Vector2(-14, 38)])
				Brush.shape(canvas, cup, Color.WHITE, 3 + i)
				Brush.shape(canvas, Brush.box(Rect2(at + Vector2(-23, -47), Vector2(46, 11))), Ink.BLUE, 7 + i)
				Ink.words(canvas, ["KIM", "OAT", "?"][i], at + Vector2(0, -8), 17, Ink.DARK, 1)
			Brush.shape(canvas, Brush.box(Rect2(-80, 24, 160, 34)), Ink.ORANGE.lightened(0.35), 12)
		"camera":  # On a tripod, recording.
			for x in [-34.0, 0.0, 34.0]:
				Brush.line(canvas, Vector2(0, -8), Vector2(x, 62), Ink.DARK, 4.2, int(x) + 40)
			Brush.shape(canvas, PackedVector2Array([Vector2(-44, -48), Vector2(-74, -62), Vector2(-74, -8), Vector2(-44, -20)]), Color("b9c2d2"), 4)
			Brush.shape(canvas, Brush.box(Rect2(-44, -66, 92, 60)), Color("dde2ec"), 5)
			Brush.disc(canvas, Vector2(-18, -48), Vector2(8, 8), Ink.RED, 6, 2.4, Ink.RED)
			Ink.words(canvas, "REC", Vector2(18, -48), 22, Ink.RED, 2)


static func _paper(canvas: CanvasItem, rect: Rect2, seed: int) -> void:
	Brush.shade(canvas, Brush.moved(Brush.box(rect), Vector2(8, 8)), 60, seed)
	Brush.shape(canvas, Brush.box(rect), Color.WHITE, seed)
