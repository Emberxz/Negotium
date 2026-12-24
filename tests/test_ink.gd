extends "res://tests/test_base.gd"
## The baked drawings: everything the game can show has one, and count-ups don't print over each other.


func run_tests() -> void:
	var missing := []
	for each in Catalog.new_items() + Catalog.new_items(Catalog.UPGRADES) + Catalog.new_items(Catalog.BOSSES):
		var kind: String = {"Desk item": "item", "Office upgrade": "upgrade", "Boss": "boss"}.get(each.kind, "")
		if kind != "" and not Ink.has(kind + " " + each.title):
			missing.append(each.title)
	check(missing.is_empty(), "every desk item, upgrade and boss is drawn %s" % [missing])
	for bin in Bins.LIST:
		var pictures := ["back", "front"].map(func(part): return "res://game/art/bin_%s_%s.png" % [bin.id, part])
		check(Ink.has("bin " + bin.id) and pictures.all(ResourceLoader.exists), "so is the %s" % bin.name)

	for spot in [Vector2(300, 700), Vector2(320, 708), Vector2(305, 695)]:
		game.tallies.append({spot = spot, parts = [40, 16], note = "", frame = 0, seconds = 0.0, lift = 0.0})
	game._space_out_tallies()
	var boxes := game.tallies.map(game._tally_box)
	check(not boxes[1].intersects(boxes[0]) and not boxes[2].intersects(boxes[0]) and not boxes[2].intersects(boxes[1]),
			"merges that land together keep their points apart")

	for i in 12:
		game.tallies.append({spot = Vector2(300, 700), parts = [40, 16], note = "", frame = 0, seconds = 0.0, lift = 0.0})
	game._space_out_tallies()
	check(game.tallies.all(func(tally): return game._tally_box(tally).position.y >= Game.POP_CEILING), "and a long chain's points stop short of its banner")
