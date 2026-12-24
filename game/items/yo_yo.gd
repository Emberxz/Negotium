extends Item
## The day's first miss comes straight back to your hand.


func _init() -> void:
	title = "Yo-yo"
	kind = "Desk item"
	about = "Your first miss each day comes back to your hand"
	goal = "first_day"


func on_miss(game: Game, paper: Dictionary) -> void:
	if count_today("misses") == 1:
		game.stack.append({number = paper.number, special = paper.special})  # On top, so it's the next one dealt.
		game.papers_left += 1
		game._add_effect("boing!", Vector2(360, 1010), Doodle.INK)
