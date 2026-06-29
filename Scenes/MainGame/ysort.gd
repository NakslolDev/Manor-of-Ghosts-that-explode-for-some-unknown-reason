extends Node2D

@export var enemies_scene: Array[PackedScene]

@export var player: CharacterBody2D
@export var main_game: Node2D

const MAX_ENTITIES := 100

func _ready() -> void:
	if not PlayerStats.level == 1:
		if PlayerStats.level == 4:
			you_are_taking_too_long.start(45.0)
		else:
			you_are_taking_too_long.start(60.0)

func spawn_enemie(type: int):
	
	if get_child_count() >= MAX_ENTITIES or player.dead:
		return
	
	var enemie = enemies_scene[type].instantiate()
	enemie.player = player
	enemie.position = position_random()
	add_child(enemie)
	
	enemie.speed *= 1 + you_are_taking * 0.1
	
	if type == 10:
		enemie.position = Vector2.ZERO
		enemie.attack_5.connect(attack_5)
		enemie.king_has_fallen.connect(main_game.maze_manager.spawn_ngp)

func attack_5():
	spawn_enemie(11)

const SPAWNDISTMIN := 120.0
const SPAWNDISTMAX := 150.0
func position_random() -> Vector2:
	var angle = randf() * TAU
	var distance = randf_range(SPAWNDISTMIN, SPAWNDISTMAX)
	return player.position + Vector2(cos(angle), sin(angle)) * distance

@export var you_are_taking_too_long: Timer
var you_are_taking: int = 0

@export var other_text: Node2D
func _on_you_are_taking_too_long_timeout() -> void:
	if PlayerStats.cheats["no_time_preasure"]: return
	if you_are_taking == 0:
		other_text.show_up(
			"You feel the urge
			to hurry up"
		)
	you_are_taking += 1
	you_are_taking_too_long.start(5.0)
