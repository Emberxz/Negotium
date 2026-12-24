class_name Collection
## The Hall of fame: every item, boss, title and award, and which ones you've found.
## Real unlocks are one list of ids in the save ("award:clean", "item:Yo-yo"), so new unlocks only need new
## entries. Bosses and items without a goal always count as found, items with one once their award's mail has been opened
## (see InterOfficeMail), titles once you've reached them, and awards once earned (see Awards).

const SECTION := "collection"
const ITEM := "item:"  # Before an item's title.
const TABS := ["Desk", "Paper", "Perks", "Bosses", "Titles", "Pairs", "Awards"]

const TAB_OF := {"Desk item": "Desk", "Special paper": "Paper", "Memo": "Paper", "Training": "Perks", "Office upgrade": "Perks"}

static var _listed := {}  # Each tab's entries once they've been asked for. They never change.
static var _goals := {}  # Each item's goal by title, for the same reason.


## Every entry on a tab, in order, as {id, name, kind, about, item}. Item is null for titles and awards.
static func entries(tab: String) -> Array:
	if not _listed.has(tab):
		_listed[tab] = _list(tab)
	return _listed[tab]


static func _list(tab: String) -> Array:
	var list := []
	match tab:
		"Desk", "Paper", "Perks":
			for item in Catalog.new_items() + Catalog.new_items(Catalog.UPGRADES):
				if TAB_OF[item.kind] != tab:
					continue
				list.append({id = ITEM + item.title, name = item.title, kind = item.kind, about = item.about, item = item})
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
	if id.begins_with(ITEM):
		return goal_of(id.trim_prefix(ITEM)) == ""
	if id.begins_with("boss:"):
		return true
	if id.begins_with("title:"):
		return Career.TITLES.find(id.trim_prefix("title:")) <= Career.highest()
	return false


## The award that unlocks this item, or "" if everyone has it.
static func goal_of(title: String) -> String:
	if _goals.is_empty():
		for item in Catalog.new_items() + Catalog.new_items(Catalog.UPGRADES):
			_goals[item.title] = item.goal
	return _goals.get(title, "")


## The title of the item this award unlocks, or "".
static func prize_of(award: String) -> String:
	goal_of("")
	var title = _goals.find_key(award)
	return title if title else ""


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
