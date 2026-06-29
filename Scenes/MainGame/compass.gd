extends Node2D

@export var player: CharacterBody2D
@export var sprite_2d: Sprite2D

var trapdoor_pos: Vector2


func _process(_delta: float) -> void:
	if not PlayerStats.compass or player.stop:
		return
	rotation = deg_to_rad(player.calcular_grados(player.position, trapdoor_pos) + 90)
