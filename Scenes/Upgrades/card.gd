extends Node2D

enum type {
	WIDEN, BRIGHTER, LONGER, HEAL, RED_HEART, BLUE_HEART, PERSONAL_BRIGHT, PERSONAL_BRIGHTER, FASTER, COMPASS,
	RADAR, LINGER, BLOOD, KILL_HEAL, NECKLESS, CONCENTRATE, SHORT,
	SUCK, SPIN, CHAIN,
	FUSE, TIME, VENGEANCE,
	STACK,
}

@export var card: type = type.WIDEN

@export var title: Label
@export var description: Label
@export var sprite_2d: Sprite2D

var used_up := false
signal used

func _ready() -> void:
	title.visible = false
	description.visible = false


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("click") and selected and not used_up and not stop:
		aply_effect()
		byebye()
		used_up = true
		selected = false
		used.emit()


func aply_effect():
	match(card):
		type.WIDEN:
			PlayerStats.light_arc += 15
		type.BRIGHTER:
			PlayerStats.light_power = min(2*PlayerStats.max_power, PlayerStats.light_power + 0.2)
		type.LONGER:
			PlayerStats.light_range += 0.6
		type.HEAL:
			PlayerStats.health += 3
			if PlayerStats.health > PlayerStats.max_health:
				PlayerStats.health = PlayerStats.max_health
		type.RED_HEART:
			PlayerStats.max_health += 1
			PlayerStats.health += 1
		type.BLUE_HEART:
			PlayerStats.blue_hearts += 2
		type.PERSONAL_BRIGHT:
			PlayerStats.circle_rad += 0.2
		type.PERSONAL_BRIGHTER:
			PlayerStats.circle_power = min(2*PlayerStats.max_power, PlayerStats.circle_power + 0.15)
		type.FASTER:
			PlayerStats.speed += 5

		type.COMPASS:
			PlayerStats.compass = true
		type.RADAR:
			PlayerStats.radar_light += 1
		type.LINGER:
			PlayerStats.linger_light += 1
		type.BLOOD:
			PlayerStats.max_health -= 2
			if PlayerStats.health >= 2:
				PlayerStats.health -= 1
			if PlayerStats.max_health < 0:
				PlayerStats.max_health = 0
			if PlayerStats.health > PlayerStats.max_health:
				PlayerStats.health = PlayerStats.max_health
			PlayerStats.light_arc += 10
			PlayerStats.light_power = min(2*PlayerStats.max_power, PlayerStats.light_power + 0.1)
			PlayerStats.light_range += 0.4
			PlayerStats.circle_rad += 0.1
			PlayerStats.circle_power = min(2*PlayerStats.max_power, PlayerStats.circle_power + 0.1)
			PlayerStats.speed += 3
		type.KILL_HEAL:
			PlayerStats.kills_to_heals += 1
		type.NECKLESS:
			PlayerStats.neckless += 1
		type.CONCENTRATE:
			PlayerStats.light_arc *= 0.6
			PlayerStats.light_power = min(2*PlayerStats.max_power, PlayerStats.light_power * 1.3)
		type.SHORT:
			PlayerStats.light_arc += 40
			PlayerStats.light_range *= 0.5

		type.SUCK:
			PlayerStats.suck = true
		type.SPIN:
			PlayerStats.spin = true
		type.CHAIN:
			PlayerStats.chain_reaction = true

		type.FUSE:
			PlayerStats.light_power = min(2*PlayerStats.max_power, PlayerStats.light_power * (1 + 0.25 * (PlayerStats.radar_light + PlayerStats.linger_light)))
			PlayerStats.linger_light = 0
			PlayerStats.radar_light = 0
		type.TIME:
			PlayerStats.time_attack += 1
		type.VENGEANCE:
			PlayerStats.vengeance = true
		
		type.STACK:
			PlayerStats.stack += 1


var selected := false

signal selected_text(title: String, description: String)
signal unselected

func _on_area_2d_mouse_entered() -> void:
	if used_up or stop: return
	selected = true
	tweem_up()
	selected_text.emit(title.text, description.text)

func _on_area_2d_mouse_exited() -> void:
	if used_up or stop: return
	selected = false
	tweem_down()
	unselected.emit()

var stop := false
func stop_everything():
	stop = true
	selected = false
	if not used_up:
		tweem_down()

func delete():
	queue_free()

var tween: Tween

func tweem_up():
	tween = create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.tween_property(
		sprite_2d,
		"position:y",
		-3.0,
		0.2
	)


func tweem_down():
	tween = create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.tween_property(
		sprite_2d,
		"position:y",
		0.0,
		0.2
	)

func byebye():
	tween = create_tween()
	tween.set_trans(Tween.TRANS_BACK)
	tween.tween_property(
		sprite_2d,
		"position:y",
		-150.0,
		2.0
	)
