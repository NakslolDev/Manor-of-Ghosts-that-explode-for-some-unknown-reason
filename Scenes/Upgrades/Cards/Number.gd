extends Label

@export var variable: String
var og_text: String

func _ready() -> void:
	og_text = text

func _process(_delta: float) -> void:
	var amount: int = PlayerStats.get(variable) + 1
	if amount > 1:
		text = og_text + " (" + str(amount) + ")"
	else:
		text = og_text
