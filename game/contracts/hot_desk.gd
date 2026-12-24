extends Item
## You never sit at the same desk for long: every Monday whatever was on yours has turned into something else,
## and there's one thing more.

const AT_FIRST := 3
const SYNERGY := 0.4  # For every move so far, since anything that was growing on the old desk is gone.

var moved_in := -1  # The Monday of this desk, saved with the run, so reopening the app doesn't move you again.


func _init() -> void:
	title = "Hot Desk"
	kind = "Contract"
	about = "Start with 3 random desk items. Every Monday they turn into others, with 1 more and +0.4 Synergy"
	goal = "bare_desk"


func synergy_add(_game: Game) -> float:
	return SYNERGY * maxi(moved_in, 0) / Game.DAYS.size()


## Game.start_day calls this before the desk items get their morning.
func move_desks(game: Game) -> void:
	if game.day % Game.DAYS.size() != 0 or moved_in == game.day:
		return
	moved_in = game.day
	var had := game.desk_items.map(func(item): return item.title)
	var others := Catalog.available().filter(func(item): return item.kind == "Desk item" and item.title not in had)
	others.shuffle()
	var count := mini(had.size() + 1, game.desk_slots()) if game.day > 0 else AT_FIRST
	game.desk_items.clear()
	for item in others.slice(0, count):
		game.take(item)
	if game.day > 0:
		game._add_effect("New desk!", Vector2(360, 330), Doodle.RED_PEN)
