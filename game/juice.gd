class_name Juice
extends Node2D
## The bounce in the game: merged balls squash and spring back, torn scraps fly, paper puffs where it
## lands, the score line bumps, big merges nudge the page, and meeting the quota gets a rubber stamp.
## It listens to Game.happened and draws everything here, so the page and the balls only redraw as before.

const RIM_SCRAPS := Color("ffd95c")
const MOST_SCRAPS := 40  # Never more than this many bits in the air, so a phone keeps up.
const SCRAPS_PER_MERGE := 14
const SCRAP_GRAVITY := 900.0
const POP_SECONDS := 0.45
const POP_SQUASH := 0.3  # How much wider and shorter a merged ball starts.
const NUDGE_NUMBER := 32  # A merge this big nudges the page.
const NUDGE_CHAIN := 4  # So does a chain this long.
const NUDGE_SECONDS := 0.18
const NUDGE_PIXELS := 4.0
const BUMP_SECONDS := 0.25
const BUMP_SCALE := 0.16
const SCORE_SPOT := Vector2(200, 104)  # The score line's baseline, right of the calendar.
const STAMP_SPOT := Vector2(505, 158)  # Under the score, clear of its words, the paper clips and the bin.
const STAMP_SECONDS := 1.3
const STAMP_DROP := 0.12  # How long the stamp takes to come down.
const BEST_FROM := 64  # A new biggest number is only news from here up.
const BEST_SPOT := Vector2(360, 486)  # High in the bin, where balls rarely sit.
const SHOUT_SECONDS := 1.6
const TOTAL_FROM := 5  # A chain this long says what it was worth when it ends.

var scraps := []  # Torn bits in the air, as {spot, speed, angle, spin, age, life, color, shape}.
var puffs := []  # Pencil bursts where paper came down, as {spot, age, size}.
var pops := []  # Balls still springing back, as {ball, age}.
var nudge_left := 0.0
var bump_left := 0.0
var stamp_age := -1.0  # Seconds since the stamp came down. Below 0 when there's none.
var shouts := []  # Short bits of good news, as {words, spot, age}.
var best := 1  # The biggest number made this run, not counting dots.
var last_output := 0  # Output as of the last frame, so a chain knows where it started.
var chain_start := 0  # Output when the current chain began.
var score_line := Node2D.new()  # Draws "Score 12 / 50", so a bump doesn't redraw the whole page.
var score_shown := 0
var score_words := ""
var game: Game


func _ready() -> void:
	game = get_parent()
	z_index = 1
	score_line.z_index = -1  # Under the drawer and notes, like the rest of the page.
	score_line.draw.connect(_draw_score_line)
	add_child(score_line)
	game.happened.connect(_on_happened)


func _exit_tree() -> void:
	get_viewport().canvas_transform = Transform2D(0.0, Page.origin)  # Never leave the page nudged.


func _on_happened(what: String, info: Dictionary) -> void:
	match what:
		"day_start":
			scraps.clear()
			puffs.clear()
			pops.clear()
			stamp_age = -1.0
			shouts.clear()
			if info.day == 0:
				best = 1
			queue_redraw()
		"chain_over":
			_total_up(info.length)
		"day_over":
			_total_up(game.chain)  # The day can end with a chain still running.
		"merge":
			if info.chain == 1:
				chain_start = last_output
			var ball: Ball = info.ball
			pops.append({ball = ball, age = 0.0})
			var step := int(round(log(ball.number) / log(2)))
			var color: Color = BigPaper.color(ball.number) if ball.number >= BigPaper.FROM else Doodle.HIGHLIGHTERS[step % Doodle.HIGHLIGHTERS.size()]
			_burst(ball.position, 2 + step + 2 * (info.chain - 1), color, ball.radius())
			if ball.number > best and not ball.dot:
				best = ball.number
				if best >= BEST_FROM:
					shout("New best: %d!" % best, BEST_SPOT)
					_burst(BEST_SPOT, SCRAPS_PER_MERGE, RIM_SCRAPS)
			if ball.number >= NUDGE_NUMBER or info.chain >= NUDGE_CHAIN:
				nudge_left = NUDGE_SECONDS
		"land":
			if game.chain > 0 and info.special != "Blank":
				chain_start += info.number  # A landing paper's points aren't the chain's.
			puffs.append({spot = info.spot, age = 0.0, size = 1.0 + info.power * 0.4})
			_burst(info.spot, 3, Color.WHITE)
		"miss":
			puffs.append({spot = info.spot, age = 0.0, size = 0.8})
		"quota_reached":
			stamp_age = 0.0


## Says what a long chain added up to, where its banner was.
func _total_up(length: int) -> void:
	if length >= TOTAL_FROM:
		shout("x%d chain, +%d" % [game.chain_times(), game.output - chain_start], ChainBanner.SPOT)


## Pops a few words up on a highlighter stripe for a moment.
func shout(words: String, spot: Vector2) -> void:
	shouts.append({words = words, spot = spot, age = 0.0})


## Throws this many torn bits of paper out from a spot. The oldest make room once there are too many.
func _burst(spot: Vector2, count: int, color: Color, reach := 14.0) -> void:
	for i in mini(count, SCRAPS_PER_MERGE):
		var shape := PackedVector2Array()
		var size := randf_range(6.0, 10.0)
		for corner in 4:  # A ragged little four-sided bit.
			shape.append(Vector2.from_angle(TAU * corner / 4.0 + randf_range(-0.5, 0.5)) * size * randf_range(0.5, 1.2))
		var way := Vector2.from_angle(randf() * TAU)
		scraps.append({spot = spot + way * reach, speed = way * randf_range(120.0, 300.0) + Vector2(0, -180),
				angle = randf() * TAU, spin = randf_range(-12.0, 12.0), age = 0.0, life = randf_range(0.45, 0.75),
				color = color, shape = shape})
	while scraps.size() > MOST_SCRAPS:
		scraps.pop_front()


func _process(delta: float) -> void:
	last_output = game.output
	_spring_balls(delta)
	_fly_scraps(delta)
	_nudge(delta)
	_bump_score(delta)


func _spring_balls(delta: float) -> void:
	for pop in pops.duplicate():
		pop.age += delta
		var done: bool = pop.age >= POP_SECONDS
		if not is_instance_valid(pop.ball) or done:
			pops.erase(pop)
		if is_instance_valid(pop.ball):
			pop.ball.squash = 0.0 if done else POP_SQUASH * exp(-pop.age * 8.0) * cos(pop.age * 26.0)


## Moves the bits, puffs and stamp, and redraws only while there are any.
func _fly_scraps(delta: float) -> void:
	if scraps.is_empty() and puffs.is_empty() and shouts.is_empty() and stamp_age < 0.0:
		return
	for news in shouts:
		news.age += delta
	shouts = shouts.filter(func(news): return news.age < SHOUT_SECONDS)
	for scrap in scraps:
		scrap.age += delta
		scrap.speed.y += SCRAP_GRAVITY * delta
		scrap.spot += scrap.speed * delta
		scrap.angle += scrap.spin * delta
	scraps = scraps.filter(func(scrap): return scrap.age < scrap.life)
	for puff in puffs:
		puff.age += delta
	puffs = puffs.filter(func(puff): return puff.age < 0.3)
	if stamp_age >= 0.0:
		stamp_age += delta
		if stamp_age > STAMP_SECONDS:
			stamp_age = -1.0
	queue_redraw()


## Shakes the view a few pixels. Only the view moves, so physics stays put and taps still land where you see them.
func _nudge(delta: float) -> void:
	if nudge_left <= 0.0:
		return
	nudge_left = maxf(0.0, nudge_left - delta)
	var strength := NUDGE_PIXELS * nudge_left / NUDGE_SECONDS
	get_viewport().canvas_transform = Transform2D(0.0, Page.origin + Vector2(sin(nudge_left * 90.0), cos(nudge_left * 70.0)) * strength)


func _bump_score(delta: float) -> void:
	var total := game.final_score()
	var words := "Score  %s / %s" % [RunReport.short(total), RunReport.short(game.day_quota())]
	if total > score_shown:
		bump_left = BUMP_SECONDS
	score_shown = total
	if words != score_words or bump_left > 0.0:
		score_words = words
		bump_left = maxf(0.0, bump_left - delta)
		score_line.queue_redraw()


func _draw_score_line() -> void:
	var grow := 1.0 + BUMP_SCALE * sin(PI * bump_left / BUMP_SECONDS)
	var pivot := Vector2(0, -10)  # The middle of the letters, so they swell in place.
	score_line.draw_set_transform(SCORE_SPOT + pivot, 0.0, Vector2.ONE * grow)
	score_line.draw_string(Doodle.font(), -pivot, score_words, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Doodle.INK)


func _draw() -> void:
	for puff in puffs:
		var t: float = puff.age / 0.3
		for i in 9:
			var way := Vector2.from_angle(TAU * i / 9.0 + 0.3)
			var reach: float = (16.0 + 26.0 * t) * puff.size
			draw_line(puff.spot + way * reach, puff.spot + way * (reach + 11.0 * (1.0 - t)), Color(Doodle.INK, 0.55 * (1.0 - t)), 2.0, true)
	for scrap in scraps:
		var fade := clampf((scrap.life - scrap.age) / 0.25, 0.0, 1.0)
		draw_set_transform(scrap.spot, scrap.angle)
		draw_colored_polygon(scrap.shape, Color(scrap.color, fade))
		var edge: PackedVector2Array = scrap.shape.duplicate()
		edge.append(edge[0])
		draw_polyline(edge, Color(Doodle.INK, 0.75 * fade), 1.5, true)
	draw_set_transform(Vector2.ZERO)
	for news in shouts:
		_draw_shout(news)
	if stamp_age >= 0.0:
		_draw_stamp()


## A shout springs up, drifts a little and fades.
func _draw_shout(news: Dictionary) -> void:
	var grow: float = 1.0 + 0.4 * maxf(0.0, 1.0 - news.age / 0.18)
	var alpha := clampf((SHOUT_SECONDS - news.age) / 0.4, 0.0, 1.0)
	var wide := Doodle.font().get_string_size(news.words, HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x
	draw_set_transform(news.spot - Vector2(0, 14.0 * news.age), -0.04, Vector2.ONE * grow)
	draw_line(Vector2(-wide / 2.0 - 12, 8), Vector2(wide / 2.0 + 12, 8), Color(Doodle.HIGHLIGHTERS[1], alpha), 30.0)
	Doodle.text(self, news.words, Vector2.ZERO, 34, Color(Doodle.RED_PEN, alpha))
	draw_set_transform(Vector2.ZERO)


## The red rubber stamp: it drops in big, thumps flat, and fades away.
func _draw_stamp() -> void:
	var drop := minf(stamp_age / STAMP_DROP, 1.0)
	var grow := lerpf(1.6, 1.0, drop * drop)
	var alpha := drop * clampf((STAMP_SECONDS - stamp_age) / 0.3, 0.0, 1.0)
	stamp(self, "QUOTA MET", STAMP_SPOT, -0.14, grow, alpha)


## Red stamp lettering in a double box, with flecks where the ink didn't take.
static func stamp(canvas: CanvasItem, words: String, spot: Vector2, angle: float, grow: float, alpha: float) -> void:
	var wide := Doodle.font().get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x + 30
	var box := Rect2(-wide / 2.0, -26, wide, 52)
	var red := Color(Doodle.RED_PEN, alpha)
	canvas.draw_set_transform(spot, angle, Vector2.ONE * grow)
	canvas.draw_rect(box, Color(Doodle.PAPER, 0.85 * alpha))
	canvas.draw_rect(box, red, false, 4.0)
	canvas.draw_rect(box.grow(-6), red, false, 1.5)
	Doodle.text(canvas, words, Vector2.ZERO, 30, red)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 40:
		var fleck := Vector2(rng.randf_range(box.position.x, box.end.x), rng.randf_range(box.position.y, box.end.y))
		canvas.draw_circle(fleck, rng.randf_range(0.8, 1.8), Color(Doodle.PAPER, alpha))
	canvas.draw_set_transform(Vector2.ZERO)


## How the paper in the air is posed: one lazy turn and a squash that settles. t goes 0 to 1 over the flight.
## A paper airplane only wobbles. The squash is applied after the turn, so it stays upright on the page.
static func flight_pose(spot: Vector2, t: float, special: String, aim_x: float) -> Transform2D:
	var way := -1.0 if aim_x < 360.0 else 1.0
	var turn := way * TAU * ease(clampf(t, 0.0, 1.0), -1.6)
	if special == "Paper Airplane":
		turn = sin(t * TAU * 2.0) * 0.08
	var squash := 0.22 * cos(t * PI * 4.0) * (1.0 - t)
	return Transform2D(0.0, Vector2(1.0 - squash, 1.0 + squash), 0.0, spot) * Transform2D(turn, Vector2.ZERO)
