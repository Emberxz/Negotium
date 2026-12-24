extends SceneTree
## Makes every sound and the music from code and saves them as small mono WAV files in game/sounds/.
## Run: godot --headless --path . -s tools/make_sounds.gd, then godot --headless --path . --import
## The noise is seeded, so a rerun makes the same files.

const RATE := 22050
const FOLDER := "res://game/sounds/"
const BEAT := 21336  # Samples in one beat of the music: about 62 a minute.
const BARS := 8

var rng := RandomNumberGenerator.new()


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(FOLDER)
	var sounds := {
		# Name: [samples, loudest point]. The loudest points set how loud they are next to each other.
		"whoosh": [_whoosh(), 0.28], "crumple": [_crumple(0.26, 46), 0.4], "miss": [_miss(), 0.45],
		"pop": [_pop(), 0.5], "thump": [_thump(), 0.7], "stamp": [_stamp(), 0.8], "drawer": [_drawer(), 0.4],
		"tick": [_click(1500.0, 0.06), 0.3], "tap": [_click(820.0, 0.07), 0.3], "rustle": [_crumple(0.42, 18), 0.25],
		"sting": [_sting(), 0.6], "win": [_win(), 0.5], "lose": [_lose(), 0.45], "clunk": [_clunk(), 0.6],
		"rip": [_rip(), 0.55],
	}
	for label in sounds:
		rng.seed = label.hash()
		_save(label, _finish(sounds[label][0], sounds[label][1]))
	rng.seed = 7
	var tune := _music()
	_scale(tune, 0.3)
	_save("music", tune)  # No fades: its end runs straight into its start.
	quit()


func _silence(seconds: float) -> PackedFloat32Array:
	var samples := PackedFloat32Array()
	samples.resize(int(seconds * RATE))
	return samples


## Scales so the loudest point is this.
func _scale(samples: PackedFloat32Array, peak: float) -> void:
	var most := 0.0
	for value in samples:
		most = maxf(most, absf(value))
	for i in samples.size():
		samples[i] *= peak / most


## Fades the very start and end to nothing, so nothing clicks, and sets the loudness.
func _finish(samples: PackedFloat32Array, peak: float) -> PackedFloat32Array:
	var start := int(0.002 * RATE)
	var end := mini(int(0.015 * RATE), samples.size())
	for i in start:
		samples[i] *= float(i) / start
	for i in end:
		samples[samples.size() - 1 - i] *= float(i) / end
	_scale(samples, peak)
	return samples


func _save(label: String, samples: PackedFloat32Array) -> void:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		bytes.encode_s16(i * 2, int(round(clampf(samples[i], -1.0, 1.0) * 32767.0)))
	var file := FileAccess.open(FOLDER + label + ".wav", FileAccess.WRITE)
	file.store_buffer("RIFF".to_ascii_buffer())
	file.store_32(36 + bytes.size())
	file.store_buffer("WAVEfmt ".to_ascii_buffer())
	file.store_32(16)
	file.store_16(1)  # Plain PCM.
	file.store_16(1)  # Mono.
	file.store_32(RATE)
	file.store_32(RATE * 2)
	file.store_16(2)
	file.store_16(16)
	file.store_buffer("data".to_ascii_buffer())
	file.store_32(bytes.size())
	file.store_buffer(bytes)


## Air rushing past: noise through a filter that opens and closes.
func _whoosh() -> PackedFloat32Array:
	var out := _silence(0.24)
	var low := 0.0
	var lower := 0.0
	for i in out.size():
		var t := float(i) / out.size()
		var open := 0.08 + 0.4 * sin(PI * t)
		low += open * (rng.randf_range(-1, 1) - low)
		lower += 0.06 * (low - lower)
		out[i] = (low - lower) * pow(sin(PI * t), 1.5)
	return out


## Paper being crushed or shuffled: lots of tiny sharp crackles.
func _crumple(seconds: float, grains: int) -> PackedFloat32Array:
	var out := _silence(seconds)
	for grain in grains:
		var start := int(pow(rng.randf(), 1.4) * (out.size() - 600))
		var length := rng.randi_range(60, 500)
		var loud := rng.randf_range(0.2, 1.0) * (1.0 - 0.7 * start / out.size())
		var last := 0.0
		for i in length:
			var noise := rng.randf_range(-1, 1)
			out[start + i] += (noise - last * 0.7) * loud * exp(-5.0 * i / length)
			last = noise
	return out


## A tone that slides from one pitch to another and dies away, added into the samples.
func _tone(out: PackedFloat32Array, start: float, from: float, to: float, seconds: float, loud: float, decay: float,
		second := 0.0) -> void:
	var phase := 0.0
	var first := int(start * RATE)
	var length := mini(int(seconds * RATE), out.size() - first)
	for i in length:
		var t := float(i) / RATE
		phase += TAU * lerpf(to, from, exp(-t * 90.0)) / RATE  # The slide is over almost at once.
		var attack := minf(1.0, t / 0.003)
		var release := minf(1.0, (length - i) / (0.01 * RATE))
		out[first + i] += (sin(phase) + second * sin(phase * 2.0)) * loud * attack * release * exp(-t * decay)


## A burst of muffled noise, for slaps and knocks.
func _slap(out: PackedFloat32Array, start: float, seconds: float, loud: float, open: float) -> void:
	var low := 0.0
	var first := int(start * RATE)
	for i in mini(int(seconds * RATE), out.size() - first):
		low += open * (rng.randf_range(-1, 1) - low)
		out[first + i] += low * loud * exp(-6.0 * i / (seconds * RATE))


## A paper tapping the floor.
func _miss() -> PackedFloat32Array:
	var out := _silence(0.2)
	_tone(out, 0.0, 260, 150, 0.18, 0.8, 28)
	_slap(out, 0.0, 0.05, 0.9, 0.3)
	return out


## The merge pop, on A at 440. The game pitches it up as a chain grows.
func _pop() -> PackedFloat32Array:
	var out := _silence(0.18)
	_tone(out, 0.0, 300, 440, 0.18, 1.0, 22, 0.25)
	return out


## A deep thud under a big merge. The overtone keeps it audible on a phone's little speaker.
func _thump() -> PackedFloat32Array:
	var out := _silence(0.34)
	_tone(out, 0.0, 180, 70, 0.34, 1.0, 11, 0.55)
	return out


## The rubber stamp: a smack of the pad and the desk's knock.
func _stamp() -> PackedFloat32Array:
	var out := _silence(0.3)
	_slap(out, 0.0, 0.07, 1.6, 0.45)
	_tone(out, 0.004, 220, 90, 0.28, 0.9, 16, 0.5)
	return out


## The drawer sliding out and bumping to a stop.
func _drawer() -> PackedFloat32Array:
	var out := _silence(0.42)
	var low := 0.0
	var lower := 0.0
	for i in int(0.3 * RATE):
		var t := i / (0.3 * RATE)
		low += 0.14 * (rng.randf_range(-1, 1) - low)
		lower += 0.03 * (low - lower)
		out[i] += (low - lower) * sin(PI * t) * (1.0 + 0.5 * sin(TAU * 38.0 * i / RATE))
	_tone(out, 0.3, 320, 180, 0.11, 0.5, 40, 0.3)
	_slap(out, 0.3, 0.04, 0.6, 0.25)
	return out


func _click(pitch: float, seconds: float) -> PackedFloat32Array:
	var out := _silence(seconds)
	_tone(out, 0.0, pitch * 1.4, pitch, seconds, 1.0, 90)
	return out


## Two low, ominous notes: G then the C sharp below it.
func _sting() -> PackedFloat32Array:
	var out := _silence(1.1)
	for note in [[0.0, 196.0, 0.36], [0.34, 138.59, 0.76]]:
		var first := int(note[0] * RATE)
		for i in int(note[2] * RATE):
			var t := float(i) / RATE
			var value := 0.0
			for harmonic in range(1, 7):  # A buzzy, brassy stack.
				value += sin(TAU * note[1] * harmonic * t) / harmonic
			out[first + i] += value * minf(1.0, t / 0.02) * exp(-t * 3.0) * minf(1.0, (note[2] - t) / 0.05)
	return out


## One electric piano note. Wraps round to the start if it runs past the end, so the music loops cleanly.
func _key(out: PackedFloat32Array, first: int, pitch: float, seconds: float, loud: float) -> void:
	var length := int(seconds * RATE)
	for i in length:
		var t := float(i) / RATE
		var bell := sin(TAU * pitch * t + 0.9 * exp(-t * 4.0) * sin(TAU * pitch * t))
		var value := bell + 0.12 * sin(TAU * pitch * 2.0 * t) * exp(-t * 3.0)
		var attack := minf(1.0, t / 0.012)
		var release := minf(1.0, (length - i) / (0.08 * RATE))
		out[(first + i) % out.size()] += value * loud * attack * release * exp(-t * 1.6)


## A happy little climb: C E G C.
func _win() -> PackedFloat32Array:
	var out := _silence(1.5)
	var notes := [523.25, 659.25, 783.99, 1046.5]
	for i in notes.size():
		_key(out, int(i * 0.13 * RATE), notes[i], 1.5 - i * 0.13, 0.5)
	return out


## A tired sigh: two falling notes.
func _lose() -> PackedFloat32Array:
	var out := _silence(1.1)
	_key(out, 0, 329.63, 0.5, 0.7)
	_key(out, int(0.36 * RATE), 261.63, 0.74, 0.7)
	_key(out, int(0.36 * RATE), 207.65, 0.74, 0.4)
	return out


## A page torn off a pad: fibers snapping faster and faster along the top, then the last bit gives.
func _rip() -> PackedFloat32Array:
	var out := _silence(0.5)
	var low := 0.0
	var snap := 0.0
	for i in out.size():
		var t := float(i) / out.size()
		if rng.randf() < lerpf(0.006, 0.03, t):
			snap = rng.randf_range(0.5, 1.0)
		snap *= 0.985
		var noise := rng.randf_range(-1, 1)
		low += 0.35 * (noise - low)
		out[i] = (noise - low) * (0.25 + snap) * minf(1.0, t / 0.08) * (1.0 if t < 0.86 else pow((1.0 - t) / 0.14, 2.0))
	return out


## The punch clock: the lever, then the stamp inside.
func _clunk() -> PackedFloat32Array:
	var out := _silence(0.3)
	_tone(out, 0.0, 900, 620, 0.05, 0.5, 60, 0.4)
	_slap(out, 0.0, 0.025, 1.0, 0.6)
	_tone(out, 0.09, 260, 130, 0.2, 1.0, 20, 0.6)
	_slap(out, 0.09, 0.05, 1.2, 0.35)
	return out


## Eight slow bars of soft keys, a sparse bass and brushes, made to loop.
func _music() -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(BEAT * 4 * BARS)
	# Each bar's bass note, then its chord, as MIDI note numbers (69 is A at 440).
	var bars := [
		[41, [57, 60, 64, 67]], [40, [55, 59, 62, 64]], [38, [53, 57, 60, 64]], [36, [52, 55, 59, 62]],
		[41, [57, 60, 64, 67]], [40, [55, 59, 62, 67]], [45, [55, 60, 64, 67]], [43, [53, 57, 59, 64]],
	]
	var swing := int(BEAT * 0.62)
	for bar in bars.size():
		var start: int = bar * BEAT * 4
		var chord: Array = bars[bar][1]
		for i in chord.size():  # Rolled gently on beat 1, then answered softly after beat 3.
			_key(out, start + i * 500, _pitch(chord[i]), 3.6, 0.17)
			if i > 0:
				_key(out, start + BEAT * 2 + swing + i * 300, _pitch(chord[i]), 1.4, 0.08)
		_key(out, start, _pitch(bars[bar][0]), 1.8, 0.34)
		_key(out, start + BEAT * 2 + swing, _pitch(bars[bar][0] + 7), 0.9, 0.2)
		if bar % 4 == 3:  # A little phrase to finish each half.
			_key(out, start + BEAT * 3, _pitch(chord[3] + 12), 1.0, 0.07)
			_key(out, start + BEAT * 3 + swing, _pitch(chord[2] + 12), 1.2, 0.07)
		for beat in 4:
			var spot := start + beat * BEAT
			if beat % 2 == 0:
				_kick(out, spot)
			else:
				_brush(out, spot, 0.22, 0.09)
			_brush(out, spot + swing, 0.06, 0.035)
	return out


func _pitch(note: int) -> float:
	return 440.0 * pow(2.0, (note - 69) / 12.0)


## A soft, round kick drum.
func _kick(out: PackedFloat32Array, first: int) -> void:
	var phase := 0.0
	for i in int(0.22 * RATE):
		var t := float(i) / RATE
		phase += TAU * lerpf(55.0, 120.0, exp(-t * 30.0)) / RATE
		out[(first + i) % out.size()] += sin(phase) * 0.24 * minf(1.0, t / 0.004) * exp(-t * 18.0) * minf(1.0, (0.22 - t) / 0.02)


## A brush on a drum: a soft swish of noise.
func _brush(out: PackedFloat32Array, first: int, seconds: float, loud: float) -> void:
	var low := 0.0
	var lower := 0.0
	var length := int(seconds * RATE)
	for i in length:
		var t := float(i) / length
		low += 0.6 * (rng.randf_range(-1, 1) - low)
		lower += 0.2 * (low - lower)
		out[(first + i) % out.size()] += (low - lower) * loud * minf(1.0, t / 0.15) * pow(1.0 - t, 2.0)
