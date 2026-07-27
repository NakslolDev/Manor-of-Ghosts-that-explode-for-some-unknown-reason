extends CharacterBody2D

@export var hp := 1.0
@export var speed := 0.0
@export var circular_speed := 0.0
@export var points := 15

@export var area: Area2D
var lights: Array[Area2D] = []
@export var sprite: AnimatedSprite2D

var player: CharacterBody2D
@export var explotion: PackedScene
@export var red_heart: PackedScene
@export var blue_heart: PackedScene

func _ready() -> void:
	sprite.play("default")
	
	hp += PlayerStats.level / 3.0
	speed += PlayerStats.level * 2
	circular_speed += PlayerStats.level / 4.0 * [-1,1].pick_random()
	
	
	hp += hp * PlayerStats.NGP
	speed += speed * PlayerStats.NGP * 0.25

func _physics_process(delta: float) -> void:
	
	velocity = (player.position - position).normalized() * speed
	var angle = deg_to_rad(player.calcular_grados(player.position, position))
	
	if (position - player.position).length_squared() > 300:
		velocity += circular_speed * 10 * Vector2(sin(angle),-cos(angle))
	else:
		velocity += circular_speed * 10 * Vector2(sin(angle),-cos(angle)) * (position - player.position).length_squared() / 300
	
	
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
			
			if x == 0: velocity = velocity/2
			if hp <= 0:
				die()
				return
			
			if PlayerStats.suck and x == 0 and max_light.arc < 360:
				var distance_to_middle: float = -7 * angle_difference(deg_to_rad(player.calcular_grados(player.position, position)), deg_to_rad(player.calcular_grados(player.position, player.position + Vector2(cos(max_light.rotation),sin(max_light.rotation)))))
				velocity += 10 * Vector2(sin(angle+0.01),-cos(angle+0.01)) * distance_to_middle * max_light.strg
			
			lights.erase(max_light)
	
	sprite.flip_h = velocity.x > 0
	move_and_slide()
	
	if player.dead:
		if randi_range(1,50) == 1:
			die()
			return


func die(drop_hearts := false):
	
	if not player.dead:
		PlayerStats.kills += 1
		var chance_points: float = 1.1 #para evitar cosas raras con floats
		if PlayerStats.points > 1000:
			chance_points = 0.5
		if PlayerStats.points > 2000:
			chance_points = 0.25
		if randf_range(0, 1) <= chance_points:
			PlayerStats.points += points
			PlayerStats.level_points += points
			PlayerStats.total_points += points
			PlayerStats.upgrade()
	
	var explode = explotion.instantiate()
	explode.position = position
	add_sibling(explode)

	if drop_hearts:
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


func vengeance():
	call_deferred("die", false)
