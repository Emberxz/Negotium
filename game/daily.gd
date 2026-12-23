class_name Daily
## The daily assignment: one run a day, dealt from the date, so everyone gets the same bosses, paper, drawer,
## closet, events and side projects for the same choices. Nothing goes over the network.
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


static func begin(today := Time.get_date_string_from_system()) -> void:
	date = today
	counts = {}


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


## Records a finished daily run: the best one of the day and the streak of days in a row.
## A run that clears more days beats one with a higher score.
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
	elif [cleared, score] > [save.get_value(SECTION, "cleared", 0), save.get_value(SECTION, "score", 0)]:
		save.set_value(SECTION, "cleared", cleared)
		save.set_value(SECTION, "score", score)
	save.save(Career.save_path)


## The line under the daily button: today's best if you've played, and the streak still running.
static func summary(today := Time.get_date_string_from_system()) -> String:
	var save := ConfigFile.new()
	save.load(Career.save_path)
	var last: String = save.get_value(SECTION, "date", "")
	var streak: int = save.get_value(SECTION, "streak", 0)
	if last == today:
		return "today's best: %d days, %d points  |  streak %d" % [save.get_value(SECTION, "cleared", 0),
				save.get_value(SECTION, "score", 0), streak]
	var yesterday := Time.get_date_string_from_unix_time(int(Time.get_unix_time_from_datetime_string(today)) - 86400)
	if last == yesterday:
		return "not played today  |  streak %d" % streak
	return "everyone gets the same run today"
