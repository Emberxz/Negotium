extends Item
## Friday boss: you can't see a paper's number until it lands in the bin.


func _init() -> void:
	title = "Paper Jam"
	kind = "Boss"
	about = "You can't see a paper's number until it lands"


func hides_numbers() -> bool:
	return true
