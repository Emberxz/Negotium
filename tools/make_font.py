#!/usr/bin/env python3
"""Makes game/negotium_hand.ttf, our own handwriting font, from the pen strokes below. Run: python3 tools/make_font.py

Browsers can't use the handwriting fonts that come with a Mac or iPhone, so the web game needs one of its own.
Each letter is a list of strokes, the way a pen would write it: points "x,y" joined by a smooth curve, "!" for a
sharp corner, and "|" to lift the pen. Capitals are 70 tall, small letters 48, and tails go down to -20.
Needs nothing but Python: it writes the TrueType file by hand.
"""
import math
import random
import struct

GLYPHS = {
	" ": (24, ""),
	"!": (24, "12,70 11.5,22! | 12,3 12,2"),
	'"': (32, "10,71 9,53! | 22,71 21,53"),
	"#": (60, "22,64 15,6! | 43,64 36,6! | 7,45 53,46! | 5,24 51,25"),
	"$": (54, "45,57 36,63 22,62 12,54 14,42 28,35 41,28 44,17 36,8 22,6 9,13! | 28,73 27,-4"),
	"%": (72, "57,70 14,0! | 18,68 9,61 9,49 18,43 27,50 27,61 18,68! | 53,28 44,21 44,9 53,2 62,9 62,21 53,28"),
	"&": (68, "61,4 46,18 26,41 19,55 25,68 36,67 39,56 30,43 14,30 8,16 15,3 31,1 47,13 56,32"),
	"'": (18, "9,71 8,53"),
	"(": (31, "24,76 13,58 9,34 13,10 24,-9"),
	")": (31, "7,76 18,58 22,34 18,10 7,-9"),
	"*": (42, "21,68 21,38! | 8,60 34,45! | 34,61 8,45"),
	"+": (52, "26,52 26,14! | 7,33 45,33"),
	",": (22, "12,5 12,-2 6,-13"),
	"-": (40, "7,29 33,30"),
	".": (22, "11,3 11,2"),
	"/": (46, "39,75 7,-6"),
	"0": (57, "30,69 14,60 8,36 13,11 27,1 42,9 49,33 44,59 30,69"),
	"1": (38, "9,55 23,69! 23,1"),
	"2": (54, "10,55 17,66 31,69 42,61 41,46 27,25 9,3! 28,3 47,2"),
	"3": (54, "10,62 22,69 37,67 43,56 37,44 22,38! 38,36 47,24 42,8 27,1 9,7"),
	"4": (57, "33,69 21,47 7,23! 28,23 51,24! | 40,45 39,0"),
	"5": (54, "43,68 15,67! 12,41! 27,45 42,39 47,24 41,8 26,1 9,6"),
	"6": (55, "40,69 25,58 13,39 9,20 16,5 30,1 43,9 45,24 36,36 22,35 11,24"),
	"7": (51, "7,67 45,68! 32,41 20,1"),
	"8": (55, "40,60 29,69 15,64 13,51 26,40 41,28 45,14 35,3 20,1 10,12 14,27 29,39 40,49 40,60"),
	"9": (54, "43,55 32,68 17,67 9,54 12,40 25,33 39,41 44,56! 42,28 34,1"),
	":": (22, "11,39 11,38! | 11,5 11,4"),
	";": (22, "12,39 12,38! | 12,6 12,-1 6,-12"),
	"<": (48, "40,53 9,33! 41,12"),
	"=": (52, "8,42 44,43! | 8,23 44,24"),
	">": (48, "8,53 39,33! 8,12"),
	"?": (48, "8,57 15,68 29,69 39,60 36,47 25,37 22,22! | 22,3 22,2"),
	"@": (82, "54,42 43,48 31,40 29,26 38,18 50,25 55,43! 54,25 62,18 71,27 72,46 60,63 40,68 20,60 9,40 11,18 26,3 48,1 63,6"),
	"A": (62, "6,0 19,38 31,70! 42,38 56,0! | 14,25 48,26"),
	"B": (57, "12,69 11,1! | 11,68 30,69 42,60 38,45 13,38! 36,37 49,24 43,7 27,0 10,1"),
	"C": (58, "50,58 40,68 26,67 13,54 8,34 13,12 27,1 42,4 52,14"),
	"D": (61, "12,69 11,1! | 10,68 31,67 48,54 53,34 46,13 29,1 10,1"),
	"E": (52, "44,68 13,68! 11,1! 46,2! | 12,36 39,37"),
	"F": (50, "45,68 13,68! 11,0! | 12,36 38,37"),
	"G": (62, "51,58 40,68 25,66 12,52 8,31 14,10 29,1 45,6 53,20 53,32! 34,31"),
	"H": (63, "11,69 10,0! | 52,70 51,0! | 11,36 51,37"),
	"I": (24, "12,69 11.5,0"),
	"J": (50, "40,69 39,20 32,4 19,1 8,12"),
	"K": (58, "12,69 11,0! | 49,69 12,31! | 24,41 52,0"),
	"L": (49, "12,69 11,2! 45,3"),
	"M": (76, "9,0 14,69! 37,22! 61,70! 67,0"),
	"N": (64, "11,0 12,69! 51,2! 53,70"),
	"O": (66, "34,69 17,62 8,40 12,14 29,1 47,7 58,29 53,56 34,69"),
	"P": (54, "12,69 11,0! | 11,67 32,69 46,59 44,43 30,34 12,32"),
	"Q": (68, "34,69 17,62 8,40 12,14 29,1 47,7 58,29 53,56 34,69! | 39,20 60,-4"),
	"R": (58, "12,69 11,0! | 11,67 32,69 45,59 42,44 28,36 12,35! | 27,36 51,0"),
	"S": (54, "45,59 36,68 21,67 11,56 15,43 29,36 43,27 45,13 34,2 19,1 8,10"),
	"T": (55, "5,67 51,68! | 28,67 27,0"),
	"U": (61, "11,69 11,27 17,7 31,1 45,8 51,27 51,69"),
	"V": (59, "6,69 30,1! 54,69"),
	"W": (80, "6,69 21,1! 40,52! 58,1! 75,69"),
	"X": (57, "8,69 50,0! | 49,70 7,0"),
	"Y": (56, "6,69 28,36! 50,70! | 28,36 27,0"),
	"Z": (56, "8,67 48,68! 7,2! 50,3"),
	"[": (31, "25,75 11,75! 10,-8! 25,-8"),
	"\\": (46, "7,75 39,-6"),
	"]": (31, "6,75 20,75! 21,-8! 6,-8"),
	"^": (44, "8,48 22,68! 36,48"),
	"_": (52, "4,-7 48,-7"),
	"`": (24, "7,72 16,59"),
	"a": (51, "40,38 30,48 17,45 8,30 10,10 21,1 33,8 41,28! 41,47! 40,14 45,2"),
	"b": (51, "11,71 11,2! | 11,29 21,44 34,46 43,33 41,13 29,1 17,3 11,13"),
	"c": (45, "39,38 30,47 18,45 9,31 10,12 22,1 34,4 40,11"),
	"d": (52, "40,34 31,46 18,45 8,30 10,10 22,1 34,8 41,24! | 42,71 41,13 45,1"),
	"e": (48, "10,26 40,28! 37,42 25,48 13,41 8,24 14,7 27,1 41,8"),
	"f": (36, "35,64 27,71 18,66 16,50 15,0! | 5,43 31,44"),
	"g": (51, "40,36 30,47 17,45 8,30 10,12 21,4 33,11 41,29! 42,46! 41,2 34,-15 21,-20 9,-14"),
	"h": (51, "11,71 11,0! | 11,26 21,43 33,46 40,35 40,0"),
	"i": (22, "11,46 11,1! | 11,64 11,63"),
	"j": (27, "17,46 17,-6 11,-18 2,-16! | 17,64 17,63"),
	"k": (47, "11,71 11,0! | 39,46 12,20! | 21,27 41,0"),
	"l": (23, "11,71 11,11 16,1"),
	"m": (74, "11,46 11,0! | 11,27 20,43 30,45 36,34 36,0! | 36,27 45,43 55,45 62,34 62,0"),
	"n": (51, "11,46 11,0! | 11,26 21,43 33,46 40,34 40,0"),
	"o": (50, "26,47 13,42 8,25 13,7 25,1 38,8 42,25 37,41 26,47"),
	"p": (51, "11,46 10,-20! | 11,29 21,44 34,46 43,32 40,12 28,1 17,4 11,14"),
	"q": (51, "40,36 30,47 17,45 8,30 10,11 21,2 33,9 41,28! | 41,46 41,-20"),
	"r": (39, "11,46 11,0! | 11,25 19,40 29,46 36,43"),
	"s": (44, "37,39 28,47 16,45 11,36 18,28 30,23 36,13 28,2 16,1 7,7"),
	"t": (36, "17,64 16,14 22,2 32,4! | 5,45 31,46"),
	"u": (51, "10,46 10,16 17,2 29,4 40,20! | 41,46 40,13 45,1"),
	"v": (46, "6,46 23,1! 41,46"),
	"w": (66, "6,46 18,1! 33,36! 47,1! 61,46"),
	"x": (47, "7,46 40,0! | 40,47 7,0"),
	"y": (48, "7,46 23,10! | 42,47 28,10 17,-12 6,-19"),
	"z": (46, "7,45 39,46! 7,2! 41,3"),
	"{": (34, "27,75 17,70 17,47 8,34! 17,21 17,-2 27,-8"),
	"|": (22, "11,76 11,-10"),
	"}": (34, "7,75 17,70 17,47 26,34! 17,21 17,-2 7,-8"),
	"~": (52, "7,29 17,37 33,29 44,37"),
	"\u00b7": (22, "11,31 11,30"),
}

OUT = "game/negotium_hand.ttf"
EM = 1000
SCALE_X = 9.9
SCALE_Y = 10.8  # Capitals end up 760 tall.
ASCENT = 1180  # Ascent minus descent is a capital's height, so Doodle.text centers words on their capitals.
DESCENT = 420
PEN = 47  # Half the pen's width.
BOUNCE = 0.7  # How far each point strays, so no two letters are drafted perfectly.
CAP_STEPS = 6  # Points around each round pen end.
CURVE_STEPS = 6  # Straight pieces between two points of a curve.


def curve(points):
	"""A smooth line through the points (Catmull-Rom)."""
	if len(points) < 3:
		return points
	padded = [points[0]] + points + [points[-1]]
	out = [points[0]]
	for i in range(1, len(padded) - 2):
		a, b, c, d = padded[i - 1:i + 3]
		for step in range(1, CURVE_STEPS + 1):
			t = step / CURVE_STEPS
			out.append(tuple(0.5 * (2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * t * t
					+ (3 * b[k] - a[k] - 3 * c[k] + d[k]) * t ** 3) for k in (0, 1)))
	return out


def strokes(text, rng):
	"""The pen's path for each stroke, in font units."""
	for stroke in text.split("|"):
		path, run = [], []
		for word in stroke.split():
			x, y = word.rstrip("!").split(",")
			run.append(((float(x) + rng.uniform(-BOUNCE, BOUNCE)) * SCALE_X, (float(y) + rng.uniform(-BOUNCE, BOUNCE)) * SCALE_Y))
			if word.endswith("!"):
				path += curve(run)
				run = [run[-1]]
		if len(run) > 1:
			path += curve(run)
		if path:
			yield path


def capsule(a, b):
	"""The mark a round pen leaves going from a to b, clockwise as TrueType wants it. Overlaps simply join up."""
	angle = math.atan2(b[1] - a[1], b[0] - a[0])
	points = []
	for center, start in ((b, angle + math.pi / 2), (a, angle - math.pi / 2)):
		for i in range(CAP_STEPS + 1):
			turn = start - math.pi * i / CAP_STEPS
			points.append((round(center[0] + math.cos(turn) * PEN), round(center[1] + math.sin(turn) * PEN)))
	return points


def glyph(text, rng):
	"""One letter's outlines as a TrueType glyf entry."""
	contours = [capsule(a, b) for path in strokes(text, rng) for a, b in zip(path, path[1:])]
	if not contours:
		return b"", (0, 0, 0, 0), 0, 0
	flat = [point for contour in contours for point in contour]
	xs, ys = [p[0] for p in flat], [p[1] for p in flat]
	box = (min(xs), min(ys), max(xs), max(ys))
	data = struct.pack(">hhhhh", len(contours), *box)
	end = -1
	for contour in contours:
		end += len(contour)
		data += struct.pack(">H", end)
	data += struct.pack(">H", 0)  # No hinting instructions.
	flags, x_data, y_data = bytearray(), b"", b""
	last = (0, 0)
	for point in flat:
		flag = 0x01 | (0x40 if not flags else 0)  # On the curve. The first flag says the outlines overlap.
		for axis, (short, same) in enumerate(((0x02, 0x10), (0x04, 0x20))):
			move = point[axis] - last[axis]
			if move == 0:
				flag |= same
				packed = b""
			elif abs(move) < 256:
				flag |= short | (same if move > 0 else 0)
				packed = struct.pack(">B", abs(move))
			else:
				packed = struct.pack(">h", move)
			if axis == 0:
				x_data += packed
			else:
				y_data += packed
		flags.append(flag)
		last = point
	data += bytes(flags) + x_data + y_data
	return data + b"\0" * (-len(data) % 4), box, len(flat), len(contours)


def table_checksum(data):
	data += b"\0" * (-len(data) % 4)
	return sum(struct.unpack(">%dI" % (len(data) // 4), data)) & 0xFFFFFFFF


def build():
	rng = random.Random(2048)  # The same letters every time it runs.
	letters = sorted(GLYPHS)
	made = [glyph("6,0 6,70! 40,70! 40,0! 6,0", rng)] + [glyph(GLYPHS[c][1], rng) for c in letters]  # The first is the "missing letter" box.
	advances = [500] + [round(GLYPHS[c][0] * SCALE_X) for c in letters]
	glyf, loca = b"", [0]
	for data, *_ in made:
		glyf += data
		loca.append(len(glyf))
	boxes = [box for data, box, *_ in made if data]
	box = (min(b[0] for b in boxes), min(b[1] for b in boxes), max(b[2] for b in boxes), max(b[3] for b in boxes))
	count = len(made)

	# cmap format 4: one segment per letter keeps it simple.
	codes = [ord(c) for c in letters] + [0xFFFF]
	deltas = [(i + 1 - code) & 0xFFFF for i, code in enumerate(codes[:-1])] + [1]
	segments = len(codes)
	power = 2 ** int(math.log2(segments))
	sub = struct.pack(">HHHH", segments * 2, power * 2, int(math.log2(power)), segments * 2 - power * 2)
	sub += struct.pack(">%dH" % segments, *codes) + b"\0\0" + struct.pack(">%dH" % segments, *codes)
	sub += struct.pack(">%dH" % segments, *deltas) + b"\0\0" * segments
	cmap = struct.pack(">HHHHI", 0, 1, 3, 1, 12) + struct.pack(">HHH", 4, len(sub) + 6, 0) + sub

	names = [(1, "Negotium Hand"), (2, "Regular"), (3, "Negotium Hand 1"), (4, "Negotium Hand"), (5, "Version 1.0"), (6, "NegotiumHand")]
	records, words = b"", b""
	for name_id, value in names:
		encoded = value.encode("utf-16-be")
		records += struct.pack(">HHHHHH", 3, 1, 0x409, name_id, len(encoded), len(words))
		words += encoded

	tables = {
		b"OS/2": struct.pack(">HhHHHhhhhhhhhhhh10sIIII4sHHHhhhHHII", 3, sum(advances) // count, 700, 5, 0, 600, 600, 0, 75, 600,
				600, 0, 350, 50, 260, 0, b"\0" * 10, 1, 0, 0, 0, b"NEGO", 0x40, 32, 0xB7, ASCENT, -DESCENT, 0, ASCENT, DESCENT, 1, 0)
				+ struct.pack(">hhHHH", 520, 756, 0, 32, 1),
		b"cmap": cmap,
		b"glyf": glyf,
		b"head": struct.pack(">IIIIHHQQhhhhHHhhh", 0x10000, 0x10000, 0, 0x5F0F3CF5, 0x3, EM, 0, 0, *box, 0, 8, 2, 1, 0),
		b"hhea": struct.pack(">IhhhHhhhhhhhhhhhH", 0x10000, ASCENT, -DESCENT, 0, max(advances), 0, 0, box[2], 1, 0, 0, 0, 0, 0, 0, 0, count),
		b"hmtx": b"".join(struct.pack(">Hh", width, glyph_box[0]) for width, (_, glyph_box, *_) in zip(advances, made)),
		b"loca": struct.pack(">%dI" % len(loca), *loca),
		b"maxp": struct.pack(">IHHHHHHHHHHHHHH", 0x10000, count, max(m[2] for m in made), max(m[3] for m in made), 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0),
		b"name": struct.pack(">HHH", 0, len(names), 6 + len(records)) + records + words,
		b"post": struct.pack(">IIhhIIIII", 0x30000, 0, -100, 50, 0, 0, 0, 0, 0),
	}
	power = 2 ** int(math.log2(len(tables)))
	header = struct.pack(">IHHHH", 0x10000, len(tables), power * 16, int(math.log2(power)), len(tables) * 16 - power * 16)
	offset = len(header) + 16 * len(tables)
	directory, body = b"", b""
	for tag in sorted(tables):
		data = tables[tag]
		directory += struct.pack(">4sIII", tag, table_checksum(data), offset + len(body), len(data))
		if tag == b"head":
			head_at = offset + len(body)
		body += data + b"\0" * (-len(data) % 4)
	font = bytearray(header + directory + body)
	struct.pack_into(">I", font, head_at + 8, (0xB1B0AFBA - table_checksum(bytes(font))) & 0xFFFFFFFF)
	with open(OUT, "wb") as file:
		file.write(font)
	print("%s: %d letters, %d KB" % (OUT, count - 1, len(font) // 1024))


build()
