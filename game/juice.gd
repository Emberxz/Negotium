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
const SCORE_SPOT := Vector2(210, 62)  # The left end of the big score, right of the calendar.
const SCORE_WIDTH := 316.0  # It stops short of the boss.
const STAMP_SPOT := Vector2(330, 212)  # Over the shelf, clear of the score.
const STAMP_SECONDS := 1.3
const STAMP_FROM := 1.6  # How big the stamp starts.
const STAMP_DROP := 0.12  # How long the stamp takes to come down.
const BEST_FROM := 64  # A new biggest number is only news from here up.
const BEST_SPOT := Vector2(360, 486)  # High in the bin, where balls rarely sit.
const SHOUT_SECONDS := 1.6
const TOTAL_SECONDS := 2.0
const TOTAL_FROM := 5  # A chain this long says what it was worth when it ends.

var scraps := []  # Torn bits in the air, as {spot, speed, angle, spin, age, life, color, shape, size}.
var puffs := []  # Pencil bursts where paper came down, as {spot, age, size}.
var pops := []  # Balls still springing back, as {ball, age}.
var nudge_left := 0.0
var bump_left := 0.0
var stamp_age := -1.0  # Seconds since the stamp came down. Below 0 when there's none.
var shouts := []  # Short bits of good news, as {words, spot, age}.
var total := {}  # What the last long chain added up to, as {times, points, age}. Empty when there's none.
var best := 1  # The biggest number made this run, not counting dots.
var last_output := 0  # Output as of the last frame, so a chain knows where it started.
var chain_start := 0  # Output when the current chain began.
var score_line := Node2D.new()  # Draws the big "12 / 50", so a bump doesn't redraw the whole page.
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
			total = {}
			if info.day == 0:
				best = 1
			queue_redraw()
		"approved":  # The stamp comes down first, then the ball gives under it.
			info.ball.stamp_size = STAMP_FROM
			pops.append({ball = info.ball, age = -STAMP_DROP})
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


## Says what a long chain added up to, where its counter was.
func _total_up(length: int) -> void:
	if length >= TOTAL_FROM:
		total = {times = game.chain_times(), points = game.output - chain_start, age = 0.0}


## Pops a few words up on a highlighter stripe for a moment.
func shout(words: String, spot: Vector2) -> void:
	shouts.append({words = words, spot = spot, age = 0.0})


## Throws this many torn bits of paper out from a spot. The oldest make room once there are too many.
func _burst(spot: Vector2, count: int, color: Color, reach := 14.0) -> void:
	for i in mini(count, SCRAPS_PER_MERGE):
		var way := Vector2.from_angle(randf() * TAU)
		scraps.append({spot = spot + way * reach, speed = way * randf_range(120.0, 300.0) + Vector2(0, -180),
				angle = randf() * TAU, spin = randf_range(-12.0, 12.0), age = 0.0, life = randf_range(0.45, 0.75),
				color = color, shape = "scrap_%d" % randi_range(0, 2), size = randf_range(0.7, 1.1)})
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
			if pop.age < 0.0:
				pop.ball.stamp_size = lerpf(1.0, STAMP_FROM, -pop.age / STAMP_DROP)
				continue
			pop.ball.stamp_size = 1.0
			pop.ball.squash = 0.0 if done else POP_SQUASH * exp(-pop.age * 8.0) * cos(pop.age * 26.0)


## Moves the bits, puffs and stamp, and redraws only while there are any.
func _fly_scraps(delta: float) -> void:
	if scraps.is_empty() and puffs.is_empty() and shouts.is_empty() and total.is_empty() and stamp_age < 0.0:
		return
	if not total.is_empty():
		total.age += delta
		if total.age > TOTAL_SECONDS or (game.chain >= 2 and not game.day_over):  # A new chain needs the spot.
			total = {}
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
	var words := "%s / %s" % [RunReport.short(total), RunReport.short(game.day_quota())]
	if total > score_shown:
		bump_left = BUMP_SECONDS
	score_shown = total
	if words != score_words or bump_left > 0.0:
		score_words = words
		bump_left = maxf(0.0, bump_left - delta)
		score_line.queue_redraw()


func _draw_score_line() -> void:
	var grow := 1.0 + BUMP_SCALE * sin(PI * bump_left / BUMP_SECONDS)
	var parts := score_words.split(" / ")
	if parts.size() < 2:
		return  # Nothing to show before the first frame.
	var size := 62
	while size > 34 and Ink.width(parts[0], size) + Ink.width("/ " + parts[1], size * 0.6) + 14 > SCORE_WIDTH:
		size -= 2
	score_line.draw_set_transform(SCORE_SPOT, 0.0, Vector2.ONE * grow)  # Swells from its left end, in the middle of the letters.
	var baseline := Vector2(0, size * 0.36)
	var wide := Ink.write(score_line, parts[0], baseline, size, Ink.DARK, 6)
	Ink.write(score_line, "/ " + parts[1], baseline + Vector2(wide + 14, 0), int(size * 0.6), Ink.BLUE, 2)


func _draw() -> void:
	for puff in puffs:  # Quick pen marks where paper came down.
		var t: float = puff.age / 0.3
		for i in 9:
			var way := Vector2.from_angle(TAU * i / 9.0 + 0.3)
			var reach: float = (16.0 + 26.0 * t) * puff.size
			Ink.stroke(self, PackedVector2Array([puff.spot + way * reach, puff.spot + way * (reach + 13.0 * (1.0 - t) + 1.0)]),
					Color(Ink.BLUE, 0.8 * (1.0 - t)), 2.8, i)
	for scrap in scraps:
		var fade := clampf((scrap.life - scrap.age) / 0.25, 0.0, 1.0)
		Ink.picture(self, scrap.shape, scrap.spot, scrap.size, scrap.angle, Color(scrap.color, fade))
	for news in shouts:
		_draw_shout(news)
	if not total.is_empty():
		ChainBanner.draw_total(self, total.times, total.points, clampf((TOTAL_SECONDS - total.age) / 0.4, 0.0, 1.0))
	if stamp_age >= 0.0:
		_draw_stamp()


## A shout springs up on a stroke of highlighter, drifts a little and fades.
func _draw_shout(news: Dictionary) -> void:
	var grow: float = 1.0 + 0.4 * maxf(0.0, 1.0 - news.age / 0.18)
	var alpha := clampf((SHOUT_SECONDS - news.age) / 0.4, 0.0, 1.0)
	var wide := Ink.width(news.words, 40)
	draw_set_transform(news.spot - Vector2(0, 14.0 * news.age), -0.04, Vector2.ONE * grow)
	Ink.words(self, news.words, Vector2.ZERO, 40, Color(Ink.PAPER, alpha), 16)
	Ink.swipe(self, Vector2(-wide / 2.0 - 16, 6), Vector2(wide / 2.0 + 16, 4), Color(Ink.YELLOW, alpha), 34.0, 2)
	Ink.words(self, news.words, Vector2.ZERO, 40, Color(Ink.RED, alpha), 4)
	draw_set_transform(Vector2.ZERO)


## The red rubber stamp: it drops in big, thumps flat, and fades away.
func _draw_stamp() -> void:
	var drop := minf(stamp_age / STAMP_DROP, 1.0)
	var grow := lerpf(STAMP_FROM, 1.0, drop * drop)
	var alpha := drop * clampf((STAMP_SECONDS - stamp_age) / 0.3, 0.0, 1.0)
	stamp(self, "QUOTA MET", STAMP_SPOT, -0.14, grow, alpha)


## Red stamp lettering in a double box, with flecks where the ink didn't take.
static func stamp(canvas: CanvasItem, words: String, spot: Vector2, angle: float, grow: float, alpha: float) -> void:
	var wide := Ink.width(words, 38) + 40
	var box := Rect2(-wide / 2.0, -31, wide, 62)
	var red := Color(Ink.RED, alpha)
	canvas.draw_set_transform(spot, angle, Vector2.ONE * grow)
	canvas.draw_rect(box, Color(Ink.PAPER, 0.88 * alpha))
	Ink.box(canvas, box, red, 5.5, 3)
	Ink.box(canvas, box.grow(-7), red, 2.2, 8)
	Ink.words(canvas, words, Vector2.ZERO, 38, red, 5)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 40:
		var fleck := Vector2(rng.randf_range(box.position.x, box.end.x), rng.randf_range(box.position.y, box.end.y))
		Ink.dot(canvas, fleck, rng.randf_range(0.8, 2.0), Color(Ink.PAPER, alpha))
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
