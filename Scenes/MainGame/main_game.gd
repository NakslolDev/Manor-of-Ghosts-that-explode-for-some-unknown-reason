extends Node2D

@export var player: CharacterBody2D
@export var ysort: Node2D
@export var spawn_timer: Timer
@export var maze_manager: Node2D
@export var camera: Camera2D
@export var esc_timer: Timer

var scene_manager: Node

func _ready() -> void:
	
	scene_manager = get_parent()
	player.main_game = self
	
	maze_manager.create_maze()
	player.position = maze_manager.get_random_position()
	camera.locate()
	
	spawn_timer.start(1.0)
	@warning_ignore("integer_division")
	for i in min(int(PlayerStats.level/5), 10):
		ysort.spawn_enemie(8)
	if PlayerStats.level % 5 == 0 and PlayerStats.level > 8:
		ysort.spawn_enemie(10)
	
	if PlayerStats.cheats["skipping_rounds"]:
		skip_round()


func _on_spawn_timer_timeout() -> void:
	var enemie_arr: Array[int]
	
	match PlayerStats.level:
		1:
			enemie_arr = [0]
		2:
			enemie_arr = [0,0,1,2]
		3:
			enemie_arr = [0,1,2,3]
		4:
			enemie_arr = [0]
		5:
			enemie_arr = [0,1,1,2,2,3,3,4]
		6:
			enemie_arr = [0,1,2,2,3,3,4,5]
		7:
			enemie_arr = [1,2,3,4,5,6]
		8:
			enemie_arr = [1,2,3,4,5,5,6,6,7,7]
		_:
			enemie_arr = [4,5,5,6,6,7,7]
			@warning_ignore("integer_division")
			for i in int((PlayerStats.level-8)/2 + 1):
				enemie_arr.append(9)
			if PlayerStats.level > 10:
				@warning_ignore("integer_division")
				for i in int((PlayerStats.level-10)/3 + 1):
					enemie_arr.append(11)
			if PlayerStats.level > 15:
				@warning_ignore("integer_division")
				for i in int((PlayerStats.level-15)/4 + 1):
					enemie_arr.append(12)
	
	ysort.spawn_enemie(enemie_arr.pick_random())
	
	if PlayerStats.level == 4:
		spawn_timer.start(0.2)
	else:
		spawn_timer.start(randf_range(
			3.0/PlayerStats.level,
			7.0/PlayerStats.level
		))

func pause():
	player.stop = true
	spawn_timer.paused = true

func unpause():
	player.stop = false
	spawn_timer.paused = false

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("esc"):
		if player.dead:
			return
		esc_timer.start(2.0)
	if event.is_action_released("esc"):
		esc_timer.stop()
func _on_esc_timer_timeout() -> void:
	if not player.dead:
		scene_manager.sudden_main_menu()

@export var other_text: Node2D
func skip_round():
	var rounds_to_skip := [3,5,7,9]
	if rounds_to_skip.has(PlayerStats.level):
		await get_tree().create_timer(1.0).timeout
		other_text.show_up(
			"Skipping this round"
		)
		await get_tree().create_timer(2.0).timeout
		scene_manager.trapdoor_found()


func _on_button_pressed() -> void:
	if not player.dead:
		scene_manager.sudden_main_menu()
