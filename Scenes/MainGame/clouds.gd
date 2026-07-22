extends Node2D

@export var color_rect: ColorRect
@export var cloud_7: CPUParticles2D


func _ready() -> void:
	
	var fog: float = randf()
	if PlayerStats.level == 1: fog = 0
	
	color_rect.visible = false
	var mat := color_rect.material as ShaderMaterial
	mat.set_shader_parameter("desaturation", fog)
	
	for particle in get_children():
		particle.amount = 60 * fog + 20
		if fog < 0.1: particle.emitting = false
		particle.modulate.a = 0.25 + 0.75 * fog
	cloud_7.amount = 1
