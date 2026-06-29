extends Node2D

@export var compass: Sprite2D
@export var extra_lifes: AnimatedSprite2D
@export var time: Sprite2D
@export var reroll: Sprite2D
@export var skip: Sprite2D
@export var heal: Sprite2D

func _ready() -> void:
	if PlayerStats.default["compass"]:
		compass.visible = true
	else:
		compass.visible = false
	
	if PlayerStats.default["blue_hearts"]:
		extra_lifes.visible = true
		extra_lifes.play(str(PlayerStats.default["blue_hearts"]))
	else:
		extra_lifes.visible = false
	
	if PlayerStats.cheats["no_time_preasure"]:
		time.visible = true
	else:
		time.visible = false
	
	if PlayerStats.cheats["infinite_rerolls"]:
		reroll.visible = true
	else:
		reroll.visible = false
	
	if PlayerStats.cheats["skipping_rounds"]:
		skip.visible = true
	else:
		skip.visible = false
	
	if PlayerStats.cheats["upgrade_heal"]:
		heal.visible = true
	else:
		heal.visible = false
