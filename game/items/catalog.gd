class_name Catalog
## Every item, office upgrade, and boss in the game. To add one, make its file and list it here.

const ITEMS := [
	# Items that change how you play.
	preload("res://game/items/magnet.gd"),
	preload("res://game/items/copy_machine.gd"),
	preload("res://game/items/org_chart.gd"),
	preload("res://game/items/wild_sticky_note.gd"),
	preload("res://game/items/paper_airplane.gd"),
	preload("res://game/items/hole_punch.gd"),
	preload("res://game/items/newtons_cradle.gd"),
	preload("res://game/items/confetti.gd"),
	preload("res://game/items/envelope_of_ones.gd"),
	preload("res://game/items/gear.gd"),
	# Items that build your score.
	preload("res://game/items/coffee_mug.gd"),
	preload("res://game/items/stapler.gd"),
	preload("res://game/items/houseplant.gd"),
	preload("res://game/items/shred.gd"),
	preload("res://game/items/rush_order.gd"),
	preload("res://game/items/calculator.gd"),
	preload("res://game/items/neat_freak.gd"),
	preload("res://game/items/closing_time.gd"),
	preload("res://game/items/overtime_slip.gd"),
	preload("res://game/items/water_cooler.gd"),
	preload("res://game/items/glitter_paper.gd"),
	preload("res://game/items/deadline_extension.gd"),
	preload("res://game/items/budget_approval.gd"),
	preload("res://game/items/happy_hour.gd"),
	preload("res://game/items/clean_sweep.gd"),
	# The dot build and the chain build.
	preload("res://game/items/magnifying_glass.gd"),
	preload("res://game/items/paper_shredder.gd"),
	preload("res://game/items/metronome.gd"),
	preload("res://game/items/stress_ball.gd"),
	# The big ball build and the many-small build.
	preload("res://game/items/paperweight.gd"),
	preload("res://game/items/trophy.gd"),
	preload("res://game/items/rolodex.gd"),
	preload("res://game/items/abacus.gd"),
	# The paper clip build.
	preload("res://game/items/piggy_bank.gd"),
	preload("res://game/items/penny_jar.gd"),
	preload("res://game/items/receipt.gd"),
	# More special papers and memos.
	preload("res://game/items/rubber_stamp.gd"),
	preload("res://game/items/bubble_wrap.gd"),
	preload("res://game/items/reorg.gd"),
	preload("res://game/items/promotion_letter.gd"),
	# Training.
	preload("res://game/items/filing_101.gd"),
	preload("res://game/items/spreadsheet_training.gd"),
	preload("res://game/items/leadership_seminar.gd"),
	# Unlocked by awards (see Item.goal).
	preload("res://game/items/yo_yo.gd"),
	preload("res://game/items/fax_machine.gd"),
	preload("res://game/items/carbon_paper.gd"),
	preload("res://game/items/dartboard.gd"),
	preload("res://game/items/gold_watch.gd"),
	preload("res://game/items/rubber_band_ball.gd"),
	preload("res://game/items/filing_cabinet.gd"),
	preload("res://game/items/sick_note.gd"),
	preload("res://game/items/origami_frog.gd"),
	preload("res://game/items/vending_machine.gd"),
	preload("res://game/items/desk_lamp.gd"),
	preload("res://game/items/goldfish.gd"),
	preload("res://game/items/lucky_dice.gd"),
]

# Office upgrades last the whole run.
const UPGRADES := [
	preload("res://game/upgrades/bigger_desk.gd"),
	preload("res://game/upgrades/second_inbox.gd"),
	preload("res://game/upgrades/paper_supply_contract.gd"),
	preload("res://game/upgrades/window_office.gd"),
	preload("res://game/upgrades/expense_account.gd"),
	preload("res://game/upgrades/golden_parachute.gd"),
	preload("res://game/upgrades/personal_assistant.gd"),
	preload("res://game/upgrades/bigger_bin.gd"),
	preload("res://game/upgrades/supply_closet.gd"),
	preload("res://game/upgrades/bulk_discount.gd"),
	preload("res://game/upgrades/long_lunch.gd"),
]

# Each run picks one of these at random for each Friday, never the same one twice.
const BOSSES := [
	preload("res://game/bosses/budget_cuts.gd"),
	preload("res://game/bosses/reply_all.gd"),
	preload("res://game/bosses/paper_jam.gd"),
	preload("res://game/bosses/the_merger.gd"),
	preload("res://game/bosses/desk_fan.gd"),
	preload("res://game/bosses/it_outage.gd"),
	preload("res://game/bosses/coffee_spill.gd"),
	preload("res://game/bosses/paperwork_pileup.gd"),
	preload("res://game/bosses/the_audit.gd"),
	preload("res://game/bosses/hiring_freeze.gd"),
	preload("res://game/bosses/mandatory_meeting.gd"),
	preload("res://game/bosses/red_tape.gd"),
]


# Perfect pairs: two desk items that do something extra together.
const PAIRS := [
	preload("res://game/pairs/break_room.gd"),
	preload("res://game/pairs/heavy_duty.gd"),
	preload("res://game/pairs/number_crunchers.gd"),
	preload("res://game/pairs/perfect_rhythm.gd"),
	preload("res://game/pairs/fine_print.gd"),
	preload("res://game/pairs/savings_plan.gd"),
	preload("res://game/pairs/zen_garden.gd"),
	preload("res://game/pairs/employee_of_the_month.gd"),
	preload("res://game/pairs/night_shift.gd"),
	preload("res://game/pairs/people_person.gd"),
	preload("res://game/pairs/clean_exit.gd"),
]


# How a whole run works. The first is what everyone starts on.
const CONTRACTS := [
	preload("res://game/contracts/full_time.gd"),
	preload("res://game/contracts/part_time.gd"),
	preload("res://game/contracts/double_shift.gd"),
	preload("res://game/contracts/freelance.gd"),
	preload("res://game/contracts/hot_desk.gd"),
]

# Only to look at, in the hallway.
const KEEPSAKES := [
	preload("res://game/keepsakes/office_cat.gd"),
	preload("res://game/keepsakes/paper_crane.gd"),
	preload("res://game/keepsakes/paper_planet.gd"),
	preload("res://game/keepsakes/mouse_hole.gd"),
	preload("res://game/keepsakes/team_photo.gd"),
	preload("res://game/keepsakes/chandelier.gd"),
]


## Fresh copies of everything an award can unlock: items, office upgrades, contracts and keepsakes.
static func prizes() -> Array[Item]:
	return new_items(ITEMS + UPGRADES + CONTRACTS + KEEPSAKES)


## A fresh copy of every item, so each run starts with no levels or counters carried over.
static func new_items(scripts := ITEMS) -> Array[Item]:
	var items: Array[Item] = []
	for script in scripts:
		items.append(script.new())
	return items


## Fresh copies of the ones that can turn up in a run: everything you've unlocked. A daily assignment uses every item,
## locked or not, so it's the same for everyone.
static func available(scripts := ITEMS) -> Array[Item]:
	var have := Collection.unlocked()
	return new_items(scripts).filter(func(item): return Daily.on() or Collection.found(Collection.ITEM + item.title, have))
