extends Node2D

@export var flashlight_hitbox: PackedScene

@export var player: CharacterBody2D
@export var oscuridad: Sprite2D

@export var circle: Area2D
@export var main_flashlight: Area2D
var radar_flashlights: Array[Area2D]

var override_changing := false

func _ready() -> void:
	
	PlayerStats.upgraded.connect(_act_colitions)
	
	circle.arc = 360.0
	circle.rad = PlayerStats.circle_rad
	circle.strg = PlayerStats.circle_power
	circle.set_colition_shape(true)
	
	main_flashlight.arc = PlayerStats.light_arc
	main_flashlight.rad = PlayerStats.light_range
	main_flashlight.strg = PlayerStats.light_power
	main_flashlight.set_colition_shape(true)
	
	for i in PlayerStats.radar_light:
		var new_flashlight: Area2D = flashlight_hitbox.instantiate()
		new_flashlight.rad = PlayerStats.light_range * 1.5
		new_flashlight.arc = PlayerStats.light_arc * 0.2
		new_flashlight.strg = PlayerStats.light_power * 0.5
		new_flashlight.set_colition_shape(true)
		add_child(new_flashlight)
		radar_flashlights.append(new_flashlight)
	
	for i in PlayerStats.linger_light:
		var new_flashlight: Area2D = flashlight_hitbox.instantiate()
		new_flashlight.rad = PlayerStats.light_range
		new_flashlight.arc = PlayerStats.light_arc
		new_flashlight.strg = PlayerStats.light_power * 0.5
		new_flashlight.set_colition_shape(true)
		add_child(new_flashlight)
		radar_flashlights.append(new_flashlight)

	for child in get_children():
		child.add_to_group("PlayerLight")

func _physics_process(_delta: float) -> void:

	if PlayerStats.spin or override_changing:
		circle.rad = PlayerStats.circle_rad
		circle.set_colition_shape()
	circle.strg = PlayerStats.circle_power

	if PlayerStats.spin or override_changing:
		main_flashlight.arc = PlayerStats.light_arc
		main_flashlight.rad = PlayerStats.light_range
		main_flashlight.set_colition_shape()
	main_flashlight.strg = PlayerStats.light_power
	main_flashlight.rotation = deg_to_rad(180 + player.direction)


	for i in PlayerStats.radar_light:
		if PlayerStats.spin:
			radar_flashlights[i].rad = PlayerStats.light_range * 1.5
			radar_flashlights[i].arc = PlayerStats.light_arc * 0.2
			radar_flashlights[i].set_colition_shape()
		radar_flashlights[i].strg = PlayerStats.light_power * 0.5
		radar_flashlights[i].rotation = deg_to_rad(FlashlightManager.angle + i * 360.0 / float(PlayerStats.radar_light))


	for i in range(PlayerStats.radar_light, PlayerStats.radar_light + PlayerStats.linger_light):
		if PlayerStats.spin:
			radar_flashlights[i].rad = PlayerStats.light_range
			radar_flashlights[i].arc = PlayerStats.light_arc
			radar_flashlights[i].set_colition_shape()

		radar_flashlights[i].strg = PlayerStats.light_power * 0.5
		radar_flashlights[i].rotation = deg_to_rad(oscuridad.dir[i+1])


func _act_colitions():
	circle.rad = PlayerStats.circle_rad
	circle.set_colition_shape()

	main_flashlight.arc = PlayerStats.light_arc
	main_flashlight.rad = PlayerStats.light_range
	main_flashlight.set_colition_shape()

	for i in PlayerStats.radar_light:
		radar_flashlights[i].rad = PlayerStats.light_range * 1.5
		radar_flashlights[i].arc = PlayerStats.light_arc * 0.2
		radar_flashlights[i].set_colition_shape()

	for i in range(PlayerStats.radar_light, PlayerStats.radar_light + PlayerStats.linger_light):
		radar_flashlights[i].rad = PlayerStats.light_range
		radar_flashlights[i].arc = PlayerStats.light_arc
		radar_flashlights[i].set_colition_shape()
