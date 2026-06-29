extends Node2D
@export var green: Sprite2D
const GREEN_STRECH := 6.0
@export var label: Label
@export var label_2: Label

func _process(_delta: float) -> void:
	green.scale.x = GREEN_STRECH * float(PlayerStats.level_points) / float(PlayerStats.point_reach)
	label.text = "Floor: " + str(PlayerStats.level)
	label_2.text = "Pts: " + str(PlayerStats.points)
	if PlayerStats.NGP:
		label.modulate.b = 0.5 - PlayerStats.NGP
	else:
		label.modulate.b = 1
	if PlayerStats.points >= 1000:
		label_2.modulate.b = 1.5 - (PlayerStats.points / 1000.0)
	else:
		label_2.modulate.b = 1
