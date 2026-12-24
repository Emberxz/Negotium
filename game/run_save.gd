class_name RunSave
extends Node
## Saves the run every morning in its own section of the save file, so closing the app doesn't lose it.
##
## The state is taken before the day is set up, and resuming sets the day up again from it, so nothing that
## happens in the morning (a Houseplant growing, an office event's effect) is applied twice or lost. The
## papers dealt are saved too, so reloading can't re-shuffle them. To save something new, add it in morning()
## and read it in resume() with a default, so older saves still load.

const SECTION := "run"
const VERSION := 1
const SIDE := ["goal", "progress", "done", "completed"]
const MOST_DAYS := 500  # Far past anyone's Overtime. A bigger day means a broken save.
const STATS := ["papers", "merges", "misses", "biggest", "longest_chain", "clock_outs", "bought", "best_day", "best_score", "days"]

static var wanted := false  # Set by the hallway's door: carry on with the saved run.

var game: Game
var state := {}  # This morning, waiting to be written.


func _ready() -> void:
	game = get_parent()
	game.happened.connect(_on_happened)


## The saved run's state, or an empty dictionary if there's none worth loading.
static func saved() -> Dictionary:
	var file := ConfigFile.new()
	if file.load(Career.save_path) != OK or str(file.get_value(SECTION, "version", 0)) != str(VERSION):
		return {}
	var found = file.get_value(SECTION, "state", null)
	if not found is Dictionary or not found.get("day") is int or found.day < 0 \
			or found.day >= MOST_DAYS:
		return {}
	return found


static func clear() -> void:
	var file := ConfigFile.new()
	if file.load(Career.save_path) == OK and file.has_section(SECTION):
		file.erase_section(SECTION)
		file.save(Career.save_path)


## Call as a day starts, before anything changes.
func morning() -> void:
	var stats := {}
	for name in STATS:
		stats[name] = game.stats.get(name)
	state = {day = game.day, title = game.title, clips = game.clips, carried = game.carried,
			desk = _pack(game.desk_items), memos = _pack(game.memos), special = _pack(game.special_papers),
			courses = _pack(game.courses), upgrades = _pack(game.upgrades), fridays = _pack(game.week_bosses),
			wednesdays = _pack(game.wednesday_bosses), used = game.office.used, pending = game.office.pending,
			contract = _pack([game.contract]), stats = stats, awards = game.awards.earned_this_run, daily = Daily.date, counts = Daily.counts}.duplicate(true)


## Winning the month clears the save, so taking Overtime keeps it again: closing the app at the drawer comes back
## on week 5's Monday. No papers or side project, since that morning deals its own.
func keep_for_monday() -> void:
	morning()
	state.day = game.day + 1
	_save()


func _on_happened(what: String, _info: Dictionary) -> void:
	match what:
		"day_start":
			_write.call_deferred()  # Once everyone has had their say about the morning.
		"run_over":
			state = {}
			clear()


func _write() -> void:
	# The game deals a run behind the title clipboard. That one mustn't replace a saved run.
	if state.is_empty() or game.picking_title or game.run_over:
		return
	state.stack = game.stack.duplicate(true)
	state.hand = {number = game.paper_number, special = game.paper_special}
	state.side = {}  # Taken now, because Monday morning picks the goal.
	for name in SIDE:
		state.side[name] = game.side.get(name)
	_save()


func _save() -> void:
	var file := ConfigFile.new()
	file.load(Career.save_path)  # Keeps everything else in the save.
	file.set_value(SECTION, "version", VERSION)
	file.set_value(SECTION, "state", state)
	file.save(Career.save_path)


## Puts the saved morning back. False if there's none.
func resume() -> bool:
	var found := saved()
	if found.is_empty():
		return false
	game.title = clampi(_read(found, "title", 0), 0, Career.TITLES.size() - 1)
	game.picking_title = false
	game.clips = _read(found, "clips", 0)
	game.carried = _read(found, "carried", 0)
	game.desk_items.assign(_unpack(found.get("desk"), Catalog.ITEMS))
	game.memos.assign(_unpack(found.get("memos"), Catalog.ITEMS))
	game.special_papers.assign(_unpack(found.get("special"), Catalog.ITEMS))
	game.courses.assign(_unpack(found.get("courses"), Catalog.ITEMS))
	game.upgrades.assign(_unpack(found.get("upgrades"), Catalog.UPGRADES))
	var contract := _unpack(found.get("contract"), Catalog.CONTRACTS)
	game.contract = contract[0] if not contract.is_empty() else Catalog.CONTRACTS[0].new()
	_restore_bosses(game.week_bosses, found.get("fridays"))
	_restore_bosses(game.wednesday_bosses, found.get("wednesdays"))
	game.double_bosses.clear()
	game.office.reset()
	game.office.used = _read(found, "used", []).duplicate()
	game.office.pending = _read(found, "pending", {}).duplicate(true)
	var stats: Dictionary = _read(found, "stats", {})
	for name in STATS:
		if typeof(stats.get(name)) == typeof(game.stats.get(name)):
			game.stats.set(name, stats[name])
	game.awards.earned_this_run.assign(_read(found, "awards", []).filter(func(each): return each is String))
	Daily.date = _read(found, "daily", "")
	Daily.counts = _read(found, "counts", {}).duplicate()
	game.start_day(found.day)
	var side: Dictionary = _read(found, "side", {})
	for name in SIDE if side.get("goal") in SideProject.GOALS else []:
		if typeof(side.get(name)) == typeof(game.side.get(name)):
			game.side.set(name, side[name])
	_restore_papers(found.get("stack"), found.get("hand"))
	return true


## Deals the same papers as before, so closing the app isn't a way to re-shuffle.
func _restore_papers(stack: Variant, hand: Variant) -> void:
	if not stack is Array or not hand is Dictionary:
		return
	if not (stack + [hand]).all(func(paper): return paper is Dictionary and paper.get("number") is int and paper.get("special") is String):
		return
	game.stack = stack.duplicate(true)
	game.paper_number = hand.number
	game.paper_special = hand.special
	game.papers_left = game.stack.size() + (1 if hand.number != 0 else 0)


## Items as {title, state}, where state is every plain value the item's own script keeps (days, level, used...).
func _pack(items: Array) -> Array:
	return items.map(func(item):
		var values := {}
		for property in item.get_property_list():
			if property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and property.name not in ["title", "kind", "about", "goal"] \
					and property.type in [TYPE_BOOL, TYPE_INT, TYPE_FLOAT, TYPE_STRING]:
				values[property.name] = item.get(property.name)
		return {title = item.title, state = values})


## Fresh items with their saved values. Titles that no longer exist are skipped.
func _unpack(packed: Variant, scripts: Array) -> Array:
	var items := []
	for entry in packed if packed is Array else []:
		if not entry is Dictionary:
			continue
		for item in Catalog.new_items(scripts):
			if str(entry.get("title")) != item.title:
				continue
			var values: Dictionary = _read(entry, "state", {})
			for key in values:
				if typeof(values[key]) == typeof(item.get(key)):
					item.set(key, values[key])
			items.append(item)
	return items


## A boss that no longer exists leaves this run's freshly drawn one in its place.
func _restore_bosses(bosses: Array[Item], packed: Variant) -> void:
	for i in mini(bosses.size(), packed.size() if packed is Array else 0):
		var boss := _unpack([packed[i]], Catalog.BOSSES)
		if not boss.is_empty():
			bosses[i] = boss[0]


## The value under this key, or the default if it's missing or the wrong kind.
func _read(from: Dictionary, key: String, default: Variant) -> Variant:
	var value = from.get(key)
	return value if typeof(value) == typeof(default) else default
