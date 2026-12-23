class_name DoubleBoss
extends Item
## An Overtime Friday: two bosses' rules at once, as one boss that passes every moment on to both.

var bosses: Array[Item] = []


func _init(first: Item, second: Item) -> void:
	bosses.assign([first, second])
	title = "%s + %s" % [first.title, second.title]
	kind = "Boss"
	about = "%s.\n%s." % [first.about, second.about]


## The pair for this Overtime week, counting from 0. It only depends on the pool, so a saved run gets the same one.
static func for_week(pool: Array[Item], week: int) -> DoubleBoss:
	var size := pool.size()  # Even, so the first is always an even spot and the second an odd one.
	return DoubleBoss.new(pool[week * 2 % size], pool[(week * 2 + 1 + week / (size / 2) * 2) % size])


func on_day_start(game: Game) -> void:
	for boss in bosses:
		boss.on_day_start(game)


func on_clock_out(game: Game) -> void:
	for boss in bosses:
		boss.on_clock_out(game)


func on_throw(game: Game) -> void:
	for boss in bosses:
		boss.on_throw(game)


func on_land(game: Game, ball: Ball) -> void:
	for boss in bosses:
		boss.on_land(game, ball)


func merge_number(game: Game, number: int) -> int:
	for boss in bosses:
		number = boss.merge_number(game, number)
	return number


func on_merge(game: Game, ball: Ball, parts: Array) -> void:
	for boss in bosses:
		boss.on_merge(game, ball, parts)


func merge_points(game: Game, ball: Ball, points: int) -> int:
	for boss in bosses:
		points = boss.merge_points(game, ball, points)
	return points


func chain_bonus() -> int:
	return bosses[0].chain_bonus() + bosses[1].chain_bonus()


func on_physics(game: Game, delta: float) -> void:
	for boss in bosses:
		boss.on_physics(game, delta)


func chain_seconds(game: Game, seconds: float) -> float:
	for boss in bosses:
		seconds = boss.chain_seconds(game, seconds)
	return seconds


func synergy_add(game: Game) -> float:
	return bosses[0].synergy_add(game) + bosses[1].synergy_add(game)


func synergy_times(game: Game) -> float:
	return bosses[0].synergy_times(game) * bosses[1].synergy_times(game)


func hides_numbers() -> bool:
	return bosses[0].hides_numbers() or bosses[1].hides_numbers()


func wind() -> float:
	return bosses[0].wind() + bosses[1].wind()


func hides_aim() -> bool:
	return bosses[0].hides_aim() or bosses[1].hides_aim()


func merge_times() -> float:
	return bosses[0].merge_times() * bosses[1].merge_times()


func desk_items_off() -> int:
	return maxi(bosses[0].desk_items_off(), bosses[1].desk_items_off())


func bin_closed() -> bool:
	return bosses[0].bin_closed() or bosses[1].bin_closed()
