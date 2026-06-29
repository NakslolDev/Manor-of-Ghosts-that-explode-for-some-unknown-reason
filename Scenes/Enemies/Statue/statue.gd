extends CharacterBody2D

@export var speed := 5.0

@export var area: Area2D
var lights: Array[Area2D] = []
@export var sprite: AnimatedSprite2D
@export var walls: Area2D


var player: CharacterBody2D

func _physics_process(_delta: float) -> void:

	velocity = (player.position - position).normalized() * speed

	if walls.get_overlapping_bodies().size() > 0:
		velocity *= 3

	lights = area.get_overlapping_areas().filter(
		func(area_flash): return area_flash.is_in_group("PlayerLight")
	)

	if lights.size() == 0:
		move_and_slide()
