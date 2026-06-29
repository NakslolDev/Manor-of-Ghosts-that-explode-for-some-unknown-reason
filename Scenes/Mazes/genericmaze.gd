extends Node2D

@export var spawns: Node
var spawnpoints: Array[Node2D]

@export var trapdoor: Node2D

func _ready() -> void:
	for child in spawns.get_children():
		spawnpoints.append(child)
	
	var trapdoor_spawn: Node2D = spawnpoints.pick_random()
	spawnpoints.erase(trapdoor_spawn)
	trapdoor.position = trapdoor_spawn.position

func blood_trapdoor(bloody: PackedScene):
	
	var blood_trapdoor_spawn: Node2D = spawnpoints.pick_random()
	var blood_trapdoo_noder: Node2D = bloody.instantiate()
	blood_trapdoo_noder.position = blood_trapdoor_spawn.position
	spawnpoints.erase(blood_trapdoor_spawn)
	add_child(blood_trapdoo_noder)
