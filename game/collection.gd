class_name Collection
## The Hall of fame: every item, boss, title and award, and which ones you've found.
## Real unlocks are one list of ids in the save ("award:clean"), so new unlocks only need new
## entries. Items and bosses all count as found, titles count once you've reached them, and awards once earned (see Awards).

const SECTION := "collection"
const TABS := ["Items", "Bosses", "Titles", "Pairs", "Awards"]

static var _listed := {}  # Each tab's entries once they've been asked for. They never change.


## Every entry on a tab, in order, as {id, name, kind, about, item}. Item is null for titles and awards.
static func entries(tab: String) -> Array:
	if not _listed.has(tab):
		_listed[tab] = _list(tab)
	return _listed[tab]


static func _list(tab: String) -> Array:
	var list := []
	match tab:
		"Items":
			for item in Catalog.new_items() + Catalog.new_items(Catalog.UPGRADES):
				list.append({id = "item:" + item.title, name = item.title, kind = item.kind, about = item.about, item = item})
		"Bosses":
			for boss in Catalog.new_items(Catalog.BOSSES):
				list.append({id = "boss:" + boss.title, name = boss.title, kind = "Boss", about = boss.about, item = boss})
		"Titles":
			for i in Career.TITLES.size():
				list.append({id = "title:" + Career.TITLES[i], name = Career.TITLES[i], kind = "Title", about = Career.RULES[i], item = null})
		"Pairs":
			for pair in Catalog.new_items(Catalog.PAIRS):
				list.append({id = Pair.PREFIX + pair.title, name = pair.title, kind = pair.kind,
						about = "%s + %s: %s" % [pair.needs[0], pair.needs[1], pair.about], item = pair})
		"Awards":
			for award in Awards.LIST:
				list.append({id = Awards.PREFIX + award.id, name = award.name, kind = "Secret award" if award.secret else "Award",
						about = award.about, item = null})
	return list


## Whether you've found this entry. Asking about many, read unlocked() once and pass it in, since it opens the save.
static func found(id: String, have := unlocked()) -> bool:
	if id in have:
		return true
	if id.begins_with("item:") or id.begins_with("boss:"):
		return true  # Everything in the game today counts as found.
	if id.begins_with("title:"):
		return Career.TITLES.find(id.trim_prefix("title:")) <= Career.highest()
	return false


static func found_count() -> int:
	var count := 0
	var have := unlocked()
	for tab in TABS:
		for entry in entries(tab):
			if found(entry.id, have):
				count += 1
	return count


static func total() -> int:
	var count := 0
	for tab in TABS:
		count += entries(tab).size()
	return count


## The ids unlocked so far.
static func unlocked() -> Array:
	var save := ConfigFile.new()
	save.load(Career.save_path)
	return save.get_value(SECTION, "unlocked", [])


static func unlock(id: String) -> void:
	var save := ConfigFile.new()
	save.load(Career.save_path)
	var list: Array = save.get_value(SECTION, "unlocked", [])
	if id not in list:
		list.append(id)
		save.set_value(SECTION, "unlocked", list)
		save.save(Career.save_path)
