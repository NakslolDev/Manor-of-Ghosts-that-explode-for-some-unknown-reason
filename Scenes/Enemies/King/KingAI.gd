extends CharacterBody2D

@export var hp := 60.0
@export var speed := 15.0
@export var circular_speed := 0.0
@export var points := 100

@export var area: Area2D
var lights: Array[Area2D] = []
@export var sprite: AnimatedSprite2D

var player: CharacterBody2D
@export var explotion: PackedScene
@export var red_heart: PackedScene
@export var blue_heart: PackedScene
@export var bullet_scene: PackedScene
@export var cibers: PackedScene

@export var attack: Timer
@export var animated_sprite_2d: AnimatedSprite2D

var laughing := 0

func _ready() -> void:
	position = Vector2.ZERO
	
	hp += (PlayerStats.level - 10) * 5
	speed += (PlayerStats.level - 10)
	
	hp += hp * PlayerStats.NGP
	speed += speed * PlayerStats.NGP * 0.5
	
	attack.start(randi_range(5,15))

func _physics_process(delta: float) -> void:

	if laughing:
		velocity = Vector2.ZERO
	else:
		velocity = (player.position - position).normalized() * speed
		sprite.flip_h = velocity.x > 0

	lights = area.get_overlapping_areas().filter(
		func(area_flash): return area_flash.is_in_group("PlayerLight")
	)
	
	for x in PlayerStats.stack + 1:
		if lights.size() > 0:
			
			var max_light: Area2D = lights[0]
			for l in lights:
				if l.strg > max_light.strg:
					max_light = l
			
			hp -= delta * max_light.strg
		
			if x == 0: velocity -= (player.position - position).normalized() * 25
			if hp <= 0:
				die()
				return
			
			lights.erase(max_light)
	

	if not laughing:
		move_and_slide()

	if player.dead:
		if randi_range(1,50) == 1:
			die()

signal king_has_fallen

func die():
	king_has_fallen.emit()
	PlayerStats.boss_killed = true
	
	PlayerStats.kills += 1
	PlayerStats.points += points
	PlayerStats.level_points += points
	PlayerStats.total_points += points
	PlayerStats.upgrade()
	
	var explode = explotion.instantiate()
	explode.position = position
	add_sibling(explode)

	for i in PlayerStats.kills_to_heals:
		if randi_range(0,250) == 0 and not (PlayerStats.cursed == PlayerStats.curses.GLASS and PlayerStats.blue_hearts > 0):
			var heart = blue_heart.instantiate()
			heart.position = position
			heart.player = player
			add_sibling(heart)
			queue_free()
			return
		elif randi_range(0,50) == 0:
			var heart = red_heart.instantiate()
			heart.position = position
			heart.player = player
			add_sibling(heart)
			queue_free()
			return

	queue_free()

@export var spikes: Timer

func _on_attack_timeout() -> void:
	if not laughing:
		laughing = randi_range(1,5)
		spikes.start(0.5)
		attack.start(randi_range(3,5))
		animated_sprite_2d.play("laugh")
		laugh.stream = streams.pick_random()
		laugh.pitch_scale = randf_range(0.9, 1.2)
		laugh.play()
	else:
		laughing = 0
		attack.start(randi_range(5,10))
		animated_sprite_2d.play("default")

@export var streams: Array[AudioStream]
@export var laugh: AudioStreamPlayer2D
@export var bullets: AudioStreamPlayer2D

var rotation_offset: float = 0
signal attack_5

func _on_spikes_timeout() -> void:

	match laughing:
		1:
			for i in 10:
				var bullet = bullet_scene.instantiate()
				bullet.rotation = deg_to_rad(rotation_offset + 36 * i)
				bullet.position = position + 10 * Vector2.UP.rotated(bullet.rotation)
				add_sibling(bullet)
			rotation_offset += 13
			spikes.start(0.5)
			bullets.pitch_scale = randf_range(1.0, 1.2)
			bullets.play()

		2:
			for i in 10:
				var bullet = bullet_scene.instantiate()
				bullet.rotation = deg_to_rad(rotation_offset + 36 * i)
				bullet.position = position + 10 * Vector2.UP.rotated(bullet.rotation)
				add_sibling(bullet)
			rotation_offset -= 13
			spikes.start(0.5)
			bullets.pitch_scale = randf_range(1.0, 1.2)
			bullets.play()

		3:
			for i in 20:
				var bullet = bullet_scene.instantiate()
				bullet.rotation = deg_to_rad(rotation_offset + 18 * i)
				bullet.position = position + 10 * Vector2.UP.rotated(bullet.rotation)
				add_sibling(bullet)
			rotation_offset += 9
			spikes.start(1.0)
			bullets.pitch_scale = randf_range(1.0, 1.2)
			bullets.play()

		4:
			for i in 4:
				var minion = cibers.instantiate()
				minion.position = position + 20 * Vector2.UP.rotated(PI * i / 2)
				minion.player = player
				add_sibling(minion)
		
		5: 
			attack_5.emit()
			spikes.start(1.0/PlayerStats.level)
