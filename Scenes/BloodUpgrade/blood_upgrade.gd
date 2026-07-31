extends Node

var scene_manager: Node

@export var hearts: Node2D
@export var timer: Timer
@export var cursed_1: Label
@export var cursed_2: Label
@export var cursed_2_scale: Node2D
@export var song: AudioStreamPlayer


func _ready() -> void:
	scene_manager = get_parent()
	
	hearts.modulate.a = 0.0
	cursed_1.modulate.a = 0.0
	cursed_2.visible = 0.0
	
	timer.start(1.0)
	await timer.timeout
	
	song.play()
	
	PlayerStats.cursed = [PlayerStats.curses.GLASS, PlayerStats.curses.GREED, PlayerStats.curses.TANK, PlayerStats.curses.BLUE].pick_random()
	
	timer.start(1.0)
	await timer.timeout
	
	var tween: Tween = create_tween()
	tween.tween_property(
		hearts, "modulate:a", 1.0, 2.0
	)
	await tween.finished
	
	timer.start(1.0)
	await timer.timeout
	
	tween = create_tween()
	tween.tween_property(
		cursed_1, "modulate:a", 1.0, 2.0
	)
	await tween.finished
	
	timer.start(1.0)
	await timer.timeout
	
	hearts.visible = false
	cursed_1.visible = false
	
	match PlayerStats.cursed:
		PlayerStats.curses.GLASS:
			PlayerStats.blue_hearts = 0
			PlayerStats.health = 1
			PlayerStats.max_health = 1
			PlayerStats.light_arc *= 0.3
			PlayerStats.circle_rad *= 0.5
			PlayerStats.max_power *= 2
			PlayerStats.light_power = PlayerStats.max_power * 2
			
			cursed_2.text = "Wrath"

		PlayerStats.curses.GREED:
			@warning_ignore("narrowing_conversion")
			PlayerStats.blue_hearts *= 0.5
			if PlayerStats.max_health > 1:
				PlayerStats.health = min(PlayerStats.health, PlayerStats.max_health)
				@warning_ignore("narrowing_conversion")
				PlayerStats.max_health *= 0.5
			else:
				PlayerStats.health = 0
				PlayerStats.max_health *= 0
				PlayerStats.blue_hearts += 1
			cursed_2.text = "Greed"

		PlayerStats.curses.TANK:
			PlayerStats.max_health *= 2
			PlayerStats.health *= 2
			PlayerStats.speed *= 0.75
			PlayerStats.light_power *= 0.75
			cursed_2.text = "Lust"

		PlayerStats.curses.BLUE:
			PlayerStats.blue_hearts += PlayerStats.max_health
			PlayerStats.health = 0
			PlayerStats.max_health = 0
			if PlayerStats.radar_light + PlayerStats.linger_light > 7:
				PlayerStats.radar_light += 15 - (PlayerStats.radar_light + PlayerStats.linger_light)
			else:
				PlayerStats.radar_light += 8 
			cursed_2.text = "Sloth"


	hearts.act_hearts()
	
	timer.start(2.0)
	await timer.timeout
	
	hearts.visible = true
	cursed_2_scale.scale.x = 0.75
	cursed_2.visible = true
	
	var tween2: Tween = create_tween()
	tween2.set_trans(Tween.TRANS_QUAD)
	tween2.tween_property(
		cursed_2_scale, "scale:x", 1.75, 6.0
	)
	tween = create_tween()
	tween.tween_property(
		cursed_2, "modulate:b", 0.0, 4.0
	)
	tween.parallel()
	tween.tween_property(
		cursed_2, "modulate:g", 0.0, 4.0
	)
	await tween.finished
	
	tween = create_tween()
	tween.tween_property(
		cursed_2, "modulate:a", 0.0, 3.0
	)
	tween.parallel()
	tween.tween_property(
		hearts, "modulate:a", 0.0, 3.0
	)
	await  tween.finished
	song.stop()
	
	timer.start(1.0)
	await timer.timeout
	scene_manager.next_level()
