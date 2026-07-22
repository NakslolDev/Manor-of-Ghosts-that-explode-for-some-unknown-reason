extends Node

@export var transition: ColorRect

@export var main_menu: PackedScene
@export var main_game: PackedScene
@export var upgrades: PackedScene
@export var blood_upgrades: PackedScene
@export var game_over: PackedScene
@export var options: PackedScene
@export var how2play: PackedScene
@export var credits: PackedScene
@export var readme: PackedScene

@export var song: AudioStreamPlayer
@export var main_menu_song: AudioStreamPlayer

var current_scene: Node

enum scenes {MENU, GAME, UPGRADE, BLOOD_UPGRADE}
var current: scenes

func _ready() -> void:
	Engine.max_fps = 60
	
	current_scene = main_menu.instantiate()
	add_child(current_scene)
	current = scenes.MENU
	
	main_menu_song.play()

signal unloading_done
func load_scene(new_scene: scenes):
	
	_transition_up()
	await trans_finished
	
	current_scene.queue_free()
	unloading_done.emit()
	
	match (new_scene):
		scenes.MENU:
			current_scene = main_menu.instantiate()
		scenes.GAME:
			current_scene = main_game.instantiate()
		scenes.UPGRADE:
			current_scene = upgrades.instantiate()
		scenes.BLOOD_UPGRADE:
			current_scene = blood_upgrades.instantiate()
	
	if new_scene == scenes.GAME: 
		current_scene.pause()
	add_child(current_scene)
	
	current = new_scene
	
	_transition_down()
	await trans_finished
	
	if new_scene == scenes.GAME:
		current_scene.unpause()

signal trans_finished
func _transition_up():
	var tween := create_tween()
	tween.tween_method(
	  func(value): transition.material.set_shader_parameter("progress_trans", value),  
	  0.0,  # Start value
	  1.0,  # End value
	  1     # Duration
	);
	await tween.finished
	trans_finished.emit()

func _transition_down():
	var tween := create_tween()
	tween.tween_method(
	  func(value): transition.material.set_shader_parameter("progress_trans", value),  
	  1.0,  # Start value
	  0.0,  # End value
	  2     # Duration
	);
	await tween.finished
	trans_finished.emit()


func start_game():
	PlayerStats.reset_all()
	load_scene(scenes.GAME)
	await unloading_done
	main_menu_song.stop()
	await get_tree().create_timer(0.75).timeout
	play_song(songs.LEVEL)

func trapdoor_found():
	load_scene(scenes.UPGRADE)
	stop_song()
	await unloading_done
	PlayerStats.level += 1
	await get_tree().create_timer(0.75).timeout
	play_song(songs.SHOP)

func ngp_trapdoor_found():
	load_scene(scenes.GAME)
	stop_song()
	await unloading_done
	PlayerStats.new_game_plus()
	await get_tree().create_timer(0.75).timeout
	play_song(songs.LEVEL)

func blood_trapdoor_found():
	load_scene(scenes.BLOOD_UPGRADE)
	stop_song()
	await unloading_done
	PlayerStats.level += 1

func next_level():
	load_scene(scenes.GAME)
	stop_song()
	await unloading_done
	await get_tree().create_timer(0.75).timeout
	if PlayerStats.level > 7 and PlayerStats.level % 5 == 0:
		play_song(songs.BOSS)
	else:
		play_song(songs.LEVEL)

var new_game_over: Node2D
func player_death(camera: Camera2D):
	song.stop()
	
	new_game_over = game_over.instantiate()
	new_game_over.camera = camera
	add_child(new_game_over)

func game_over_trans_end():
	pass

func go_to_main_menu():
	load_scene(scenes.MENU)
	await trans_finished
	new_game_over.queue_free()
	PlayerStats.reset_all()
	main_menu_song.play()

func sudden_main_menu():
	if song.playing:
		song.stop()
	PlayerStats.reset_all()
	current_scene.queue_free()
	current_scene = main_menu.instantiate()
	current = scenes.MENU
	add_child(current_scene)
	if not main_menu_song.playing:
		main_menu_song.play()

func to_credits():
	current_scene.queue_free()
	current_scene = credits.instantiate()
	add_child(current_scene)

func to_options():
	current_scene.queue_free()
	current_scene = options.instantiate()
	add_child(current_scene)

func to_readme():
	current_scene.queue_free()
	current_scene = readme.instantiate()
	add_child(current_scene)

func to_how2play():
	if main_menu_song.playing:
		main_menu_song.stop()
	current_scene.queue_free()
	PlayerStats.reset_all()
	current_scene = how2play.instantiate()
	add_child(current_scene)

func acelerate_main_menu_song_for_no_reason():
	var tween: Tween = create_tween()
	tween.tween_property(
		main_menu_song, "pitch_scale", 2.5, 2.5
	)
	await tween.finished
	main_menu_song.pitch_scale = 1.0

@export var canciones: Array[AudioStream]
enum songs {LEVEL, SHOP, BOSS, BLOOD, NON}
func play_song(musica: songs = songs.NON):
	if musica != songs.NON: song.stream = canciones[musica]
	song.play()

func stop_song():
	var tween: Tween = create_tween()
	tween.tween_property(
		song, "volume_linear", 0.0, 1.0
	)
	await tween.finished
	song.stop()
	song.volume_db = -15.0
