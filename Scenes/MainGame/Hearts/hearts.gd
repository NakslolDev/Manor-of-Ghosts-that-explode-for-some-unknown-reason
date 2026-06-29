extends Node2D

@export var heart: PackedScene
@export var centered := false

var hearts_arr: Array[AnimatedSprite2D] = []

func _ready() -> void:
	act_hearts()

func act_hearts():
	
	if hearts_arr.size() > PlayerStats.max_health + PlayerStats.blue_hearts:
		for i in range(hearts_arr.size()-1, PlayerStats.max_health + PlayerStats.blue_hearts -1, -1):
			hearts_arr[i].queue_free()
			hearts_arr.remove_at(i)
	
	if hearts_arr.size() < PlayerStats.max_health + PlayerStats.blue_hearts:
		for i in range(hearts_arr.size(), PlayerStats.max_health + PlayerStats.blue_hearts):
			var new_heart: AnimatedSprite2D = heart.instantiate()
			add_child(new_heart)
			hearts_arr.append(new_heart)
	
	for i in hearts_arr.size():

		if centered:
			hearts_arr[i].position = Vector2((hearts_arr.size() - 1) * 4.5 - i*9, 0.0)
		else:
			hearts_arr[i].position = Vector2(89.0 - i*9, -47.0)
		if i+1 > PlayerStats.max_health:
			hearts_arr[i].play("blue")
		elif i+1 <= PlayerStats.health:
			hearts_arr[i].play("red")
		else:
			hearts_arr[i].play("black")


func _on_player_hurted() -> void:
	act_hearts()
