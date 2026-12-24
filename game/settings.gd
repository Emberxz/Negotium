class_name Settings
## The player's switches (sound, music, vibration) and the reset button. They live in the
## "settings" section of the same save file as Career, so one file holds everything.

const SECTION := "settings"
const SWITCHES := ["sound", "music", "vibration"]  # An old save may also have "left_handed". It is ignored.
const LABELS := {"sound": "Sound", "music": "Music", "vibration": "Vibration"}
const DEFAULTS := {"sound": true, "music": true, "vibration": true}


## Whether this switch is on. A missing save means its default.
static func is_on(key: String) -> bool:
	return bool(_load().get_value(SECTION, key, DEFAULTS[key]))


static func set_on(key: String, on: bool) -> void:
	var save := _load()
	save.set_value(SECTION, key, on)
	save.save(Career.save_path)


static func flip(key: String) -> void:
	set_on(key, not is_on(key))


## Forgets everything you've earned or started. Your switches stay, and so does the day of your last daily, so a reset
## doesn't buy a second try.
static func reset_save() -> void:
	if Daily.waiting() != "":
		Daily.give_up()
	var save := _load()
	for section in ["career", Collection.SECTION, Awards.SECTION, RunSave.SECTION, Bins.SECTION, Tips.SECTION]:
		if save.has_section(section):
			save.erase_section(section)
	if save.has_section(Daily.SECTION):
		save.set_value(Daily.SECTION, "streak", 1)
	save.save(Career.save_path)


## The save file, or an empty one if there's none yet. Loading keeps every section, so saving never drops one.
static func _load() -> ConfigFile:
	var save := ConfigFile.new()
	save.load(Career.save_path)
	return save
