class_name Career
## Job titles from Intern to CEO, the rule each one adds, and the save file that remembers how far you've climbed on each contract.

const TITLES := ["Intern", "Temp", "Associate", "Senior Associate", "Manager", "Director", "VP", "CEO"]
const RULES := ["The normal game", "Quotas +25%", "A junk scrap in the bin every day", "2 blank 1s every day",
		"A mini-boss every Wednesday", "The bin is 10% narrower", "Quotas +50%", "2 scraps and 4 blanks every day"]
# Where each rule turns on. A title has every rule at or below it.
const INTERN := 0
const TEMP := 1
const ASSOCIATE := 2
const SENIOR_ASSOCIATE := 3
const MANAGER := 4
const DIRECTOR := 5
const VP := 6
const CEO := 7

const FULL_TIME := "Full Time"  # The contract everyone starts on.

const SAVE_VERSION := 1  # Raise this when the save changes, and fill in what older saves are missing in highest().
static var save_path := "user://career.cfg"  # Tests point this somewhere else so they never touch a real save.


## The highest title you've unlocked on this contract. A missing or broken save means only Intern.
static func highest(contract := FULL_TIME) -> int:
	var save := ConfigFile.new()
	if save.load(save_path) != OK:
		return 0
	return clampi(int(save.get_value("career", _ladder(contract), 0)), 0, TITLES.size() - 1)


## The highest title you've unlocked on any contract, for the sign over the door.
static func best() -> int:
	var save := ConfigFile.new()
	if save.load(save_path) != OK:
		return 0
	var ladders := Catalog.new_items(Catalog.CONTRACTS).map(func(contract): return int(save.get_value("career", _ladder(contract.title), 0)))
	return clampi(ladders.max(), 0, TITLES.size() - 1)


## Where a contract's ladder is in the save. Full Time keeps the key from before there were contracts, so nobody lost their title.
static func _ladder(contract: String) -> String:
	return "highest" if contract == FULL_TIME else "highest_" + contract.to_snake_case()


## Unlocks the title above this one on this contract, if it isn't already. Says whether that was a new promotion.
static func promote_from(title: int, contract := FULL_TIME) -> bool:
	if title >= TITLES.size() - 1 or highest(contract) > title:
		return false
	var save := ConfigFile.new()
	save.load(save_path)  # Keeps anything else a later version saved.
	save.set_value("career", "version", SAVE_VERSION)
	save.set_value("career", _ladder(contract), title + 1)
	save.save(save_path)
	return true


## The title you picked last time, for the nameplate on the office door. Your highest one if you haven't picked yet.
static func last_title() -> int:
	var save := ConfigFile.new()
	if save.load(save_path) != OK:
		return 0
	var most := highest(ContractPicker.named(last_contract()).title)
	return clampi(int(save.get_value("career", "last_title", most)), 0, most)


## The most Overtime weeks finished in one run.
static func best_overtime() -> int:
	var save := ConfigFile.new()
	save.load(save_path)
	return int(save.get_value("career", "best_overtime", 0))


static func record_overtime(weeks: int) -> void:
	var save := ConfigFile.new()
	save.load(save_path)
	save.set_value("career", "best_overtime", maxi(weeks, best_overtime()))
	save.save(save_path)


## The contract you last started a run on.
static func last_contract() -> String:
	var save := ConfigFile.new()
	save.load(save_path)
	return str(save.get_value("career", "last_contract", ""))


static func remember_title(title: int, contract := "") -> void:
	var save := ConfigFile.new()
	save.load(save_path)
	save.set_value("career", "last_title", title)
	save.set_value("career", "last_contract", contract)
	save.save(save_path)
