extends Node2D

@export var animated_sprite_2d: AnimatedSprite2D
@export var audio_stream_player_2d: AudioStreamPlayer2D

@export var static_body_2d: StaticBody2D
@export var flashligt_hitbox: Area2D

func _ready() -> void:
	animated_sprite_2d.play()
	audio_stream_player_2d.pitch_scale = randf_range(0.8,1.2)
	audio_stream_player_2d.play()
	
	if PlayerStats.chain_reaction:
		_real_explosion()
	else:
		flashligt_hitbox.strg = 0
		flashligt_hitbox.rad = 0
		flashligt_hitbox.arc = 0

@export var big := false
func _real_explosion():
	static_body_2d.set_collision_layer_value(6, true)
	
	await get_tree().create_timer(0.1).timeout
	
	flashligt_hitbox.add_to_group("PlayerLight")
	if big:
		flashligt_hitbox.strg = 50.0
		flashligt_hitbox.rad = 1.4
	else:
		flashligt_hitbox.strg = 25.0
		flashligt_hitbox.rad = 0.8
	flashligt_hitbox.arc = 360
	flashligt_hitbox.cpu_particles_2d.visible = false
	flashligt_hitbox.cpu_particles_2d_rainbow.visible = false
	flashligt_hitbox.set_colition_shape()
	
	var time: float = 5.0/13.0 if big else 0.2
	await get_tree().create_timer(time).timeout
	
	flashligt_hitbox.queue_free()
	static_body_2d.queue_free()

func _on_animated_sprite_2d_animation_looped() -> void:
	visible = false

func _on_audio_stream_player_2d_finished() -> void:
	queue_free()
