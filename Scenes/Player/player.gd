extends CharacterBody2D

@export var movile := true

var direction: float
var last_direction: float
@export var hurt: Timer
@export var invincible: Timer
@export var invi_animation: Timer
@export var hurt_sound: AudioStreamPlayer2D

@export var animated_sprite_2d: AnimatedSprite2D

@export var explotion: PackedScene
var dead := false
var stop := false

var spin_pow: float = 0

var base_speed: float
var base_power: float
var real_base_power: float
var base_range: float
var base_arc: float
var base_circle_power: float
var base_circle_range: float
func _ready() -> void:
	if click != action.NOTHING:
		push_warning("Player hacks active")
	
	hurtbox.add_to_group("PlayerHurtbox")
	
	base_speed = PlayerStats.speed
	base_power = PlayerStats.light_power
	real_base_power = PlayerStats.light_power
	base_range = PlayerStats.light_range
	base_arc = PlayerStats.light_arc
	base_circle_power = PlayerStats.circle_power
	base_circle_range = PlayerStats.circle_rad
	
	PlayerStats.player = self

var time_passed: float
func _physics_process(delta: float) -> void:
	
	if dead or stop:
		return
	
	time_passed += delta
	
	if PlayerStats.health + PlayerStats.blue_hearts <= 0:
		if randi_range(0, 500) == 0:
			die()
	
	if hurt.is_stopped():
		velocity = Input.get_vector("a","d","w","s") * PlayerStats.speed
	move_and_slide()
	
	last_direction = direction
	if movile:
		var direction_vector := Input.get_vector("LookLeft","LookRight","LookUp","LookDown")
		if direction_vector != Vector2.ZERO:
			direction = calcular_grados(direction_vector, Vector2.ZERO)
	else:
		var mouse_pos := get_global_mouse_position()
		if mouse_pos != position:
			direction = calcular_grados(mouse_pos, position)
	
	if PlayerStats.spin:
		
		var diff: float = 1.5 * angle_difference(deg_to_rad(direction), deg_to_rad(last_direction))
		if abs(diff) < 0.1: diff = 0
		if diff != 0 and (abs(diff) > abs(spin_pow) or sign(diff) != sign(spin_pow)):
			spin_pow += (diff - spin_pow) * delta
		else:
			spin_pow -= spin_pow * delta * 0.1
		
		PlayerStats.light_power = base_power + abs(spin_pow) * 0.25
		PlayerStats.light_range = base_range + abs(spin_pow) * 0.7
		PlayerStats.light_arc = base_arc + abs(spin_pow) * 30
		PlayerStats.circle_power = base_circle_power + abs(spin_pow) * 0.4
		PlayerStats.circle_rad = base_circle_range + abs(spin_pow) * 0.7

func calcular_grados(pos, center) -> float:
	var grad
	var rel_pos = pos - center
	if rel_pos.y <= 0:
		grad = rad_to_deg(asin(rel_pos.x/sqrt(rel_pos.x * rel_pos.x + rel_pos.y * rel_pos.y)))
	else: # como el y está cuadrado, no diferencia entre y positivo e y negativo, por lo que hay que hacer este apaño
		grad = 180 - rad_to_deg(asin(rel_pos.x/sqrt(rel_pos.x * rel_pos.x + rel_pos.y * rel_pos.y)))
	return grad + 90 #para evitar los angulos negativos del 2do cuadrante


signal hurted

func _on_hurtbox_area_entered(area: Area2D) -> void:
	return
	@warning_ignore("unreachable_code")
	do_hurt(area.position)

func _on_hurtbox_body_entered(body: Node2D) -> void:
	do_hurt(body.position)
	if PlayerStats.vengeance and body.has_method("vengeance"): body.vengeance()

func do_hurt(pos: Vector2) -> void:
	if not invincible.is_stopped() or stop:
		return
	
	if PlayerStats.blue_hearts > 0:
		PlayerStats.blue_hearts -= 1
	else:
		PlayerStats.health -= 1
	
	hurted.emit()
	
	if PlayerStats.health + PlayerStats.blue_hearts <= 0:
		die()
		return
	
	velocity = (position - pos).normalized() * 50
	hurt.start()
	invincible.start()
	invi_animation.start()
	hurt_sound.play()
	
	if PlayerStats.neckless > 0:
		neckless_buff()

func _on_invi_animation_timeout() -> void:
	animated_sprite_2d.visible = !animated_sprite_2d.visible

@export var hurtbox: Area2D
func _on_invincible_timeout() -> void:
	invi_animation.stop()
	animated_sprite_2d.visible = true
	var enemies: Array = hurtbox.get_overlapping_bodies()
	if enemies.size() > 0:
		_on_hurtbox_body_entered(enemies[0])

@export var camera: Camera2D
func die():
	if dead: return
	visible = false
	dead = true
	PlayerStats.chain_reaction = false
	var explode = explotion.instantiate()
	explode.position = position
	call_deferred("add_sibling", explode)
	main_game.scene_manager.player_death(camera)

@export var neckless_timer: Timer

func neckless_buff():
	if not neckless_timer.is_stopped():
		neckless_timer.start(5.0)
		return

	for i in PlayerStats.neckless:
		PlayerStats.speed += base_speed * 0.5
		base_power += real_base_power * 0.5
	neckless_timer.start(5.0)

func _on_neckless_timer_timeout() -> void:
	PlayerStats.speed = base_speed
	base_power = real_base_power


var main_game: Node2D

@export var steps: AudioStreamPlayer
func _on_trapdoor_area_entered(_area: Area2D) -> void:
	stop = true
	PlayerStats.speed = base_speed
	PlayerStats.light_power = real_base_power
	PlayerStats.light_range = base_range
	PlayerStats.light_arc = base_arc
	PlayerStats.circle_power = base_circle_power
	PlayerStats.circle_rad = base_circle_range
	
	if PlayerStats.time_attack and (60 - time_passed) > 0:
		@warning_ignore("narrowing_conversion")
		PlayerStats.points += 200.0/60.0 * (60 - time_passed) * PlayerStats.time_attack
		print(time_passed)
		print(200.0/60.0 * (60 - time_passed) * PlayerStats.time_attack)
	
	steps.play()
	main_game.scene_manager.trapdoor_found()

func _on_ngp_trapdoor_area_entered(_area: Area2D) -> void:
	stop = true
	steps.play()
	main_game.scene_manager.ngp_trapdoor_found()

func _on_blood_trapdoor_area_entered(_area: Area2D) -> void:
	
	stop = true
	PlayerStats.speed = base_speed
	PlayerStats.light_power = real_base_power
	PlayerStats.light_range = base_range
	PlayerStats.light_arc = base_arc
	PlayerStats.circle_power = base_circle_power
	PlayerStats.circle_rad = base_circle_range
	
	if PlayerStats.time_attack and (60 - time_passed) > 0:
		@warning_ignore("narrowing_conversion")
		PlayerStats.points += 200.0/60.0 * (60 - time_passed) * PlayerStats.time_attack
		print(time_passed)
		print(200.0/60.0 * (60 - time_passed) * PlayerStats.time_attack)
	
	steps.play()
	
	main_game.scene_manager.blood_trapdoor_found()


enum action {NOTHING, DIE, TRAPDOOR, NGP}
@export var click: action = action.NOTHING
func _input(event: InputEvent) -> void:
	if click == action.NOTHING or dead: return
	if event.is_action_pressed("click"):
		if click == action.DIE:
			die()
		elif click == action.TRAPDOOR:
			_on_trapdoor_area_entered(null)
		elif click == action.NGP:
			_on_ngp_trapdoor_area_entered(null)
