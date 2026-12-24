class_name Daily
## The daily assignment: one run a day, dealt from the date, so everyone gets the same bosses, paper, drawer,
## closet, events and side projects for the same choices. Nothing goes over the network. You get one try a day.
##
## Every random choice that shapes a run calls seed_for() right before it draws. That reseeds from the date, the
## kind of choice, the day and how many times that kind has been drawn that day, so whatever drawing, sound or
## physics used in between makes no difference. In a normal run seed_for() does nothing.
##
## A saved run needs: date and counts.

const SECTION := "daily"
const TITLE := Career.INTERN  # Everyone plays the same rules.

static var date := ""  # "2026-12-23" while a daily assignment is on, or "" in a normal run.
static var counts := {}  # How many times each kind of choice has been drawn, per day of the run.


static func on() -> bool:
	return date != ""


## Starting uses up the day's try, so quitting halfway doesn't buy another one.
static func begin(today := Time.get_date_string_from_system()) -> void:
	date = today
	counts = {}
	record(0, 0)


## Whether today's try has been used, by a run that's over or one still waiting in the save.
static func used(today := Time.get_date_string_from_system()) -> bool:
	return _saved("date", "") == today or waiting() == today


## The date of the daily waiting to be carried on, or "".
static func waiting() -> String:
	var found = RunSave.saved().get("daily", "")
	return found if found is String else ""


static func _saved(key: String, default: Variant) -> Variant:
	var save := ConfigFile.new()
	save.load(Career.save_path)
	return save.get_value(SECTION, key, default)


## Back to normal runs, and properly random again.
static func end() -> void:
	if on():
		date = ""
		counts = {}
		randomize()


static func seed_for(kind: String, day: int) -> void:
	if not on():
		return
	var key := "%s %d" % [kind, day]
	counts[key] = counts.get(key, 0) + 1
	seed(hash("%s %s %d" % [date, key, counts[key]]))


## Records how this date's try stands, and the streak of days in a row. A daily played past midnight still counts for
## the date it was dealt from.
static func record(cleared: int, score: int) -> void:
	var save := ConfigFile.new()
	save.load(Career.save_path)  # Keeps everything else in the save.
	if save.get_value(SECTION, "date", "") != date:
		var yesterday := Time.get_date_string_from_unix_time(int(Time.get_unix_time_from_datetime_string(date)) - 86400)
		var streak: int = save.get_value(SECTION, "streak", 0) if save.get_value(SECTION, "date", "") == yesterday else 0
		save.set_value(SECTION, "date", date)
		save.set_value(SECTION, "streak", streak + 1)
	save.set_value(SECTION, "cleared", cleared)
	save.set_value(SECTION, "score", score)
	save.save(Career.save_path)


## Records a finished or abandoned daily: every day's score, and how many days met their quota.
static func finish(days: Array, finished := days) -> void:
	var cleared := finished.filter(func(each): return each.score >= each.quota).size()
	record(cleared, days.reduce(func(sum, each): return sum + each.score, 0))


## The waiting daily counts with the days it finished.
static func give_up() -> void:
	date = waiting()
	finish(RunSave.saved().get("stats", {}).get("days", []))
	end()


## Today's result once its try is used.
static func result() -> String:
	var cleared: int = _saved("cleared", 0)
	return "Today: %d day%s, %d points" % [cleared, "" if cleared == 1 else "s", _saved("score", 0)]


## The line under the daily button: whether there's one to play, and the streak still running.
static func summary(today := Time.get_date_string_from_system()) -> String:
	var last: String = _saved("date", "")
	var streak: int = _saved("streak", 0)
	if last == today:
		return "a new one comes tomorrow. Streak: %d" % streak
	var yesterday := Time.get_date_string_from_unix_time(int(Time.get_unix_time_from_datetime_string(today)) - 86400)
	if last == yesterday:
		return "one try, not played yet. Streak: %d" % streak
	return "one try a day, the same for everyone"
