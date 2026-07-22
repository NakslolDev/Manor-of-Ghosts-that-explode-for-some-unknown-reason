extends VBoxContainer

@export var label_2: Label

func _ready():
	skin()

func _on_label_button_button_down() -> void:
	PlayerStats.default["optimice"] += 1
	if PlayerStats.default["optimice"] > 3:
		PlayerStats.default["optimice"] = 0
	skin()

func skin():
	match PlayerStats.default["optimice"]:
		0:
			label_2.text = "Smooth"
		1:
			label_2.text = "Normal"
		2:
			label_2.text = "Fast"
		3:
			label_2.text = "Fastest"
