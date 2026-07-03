extends Node

var scene_manager: Node

var ignore_everything := false

func _ready() -> void:
	scene_manager = get_parent()
	
	ghost_ready()

func _input(event: InputEvent) -> void:
	return
	@warning_ignore("unreachable_code")
	if event.is_action_pressed("click"):
		match (selection):
			sct.PLAY:
				play()
			sct.OPTIONS:
				scene_manager.to_options()
			sct.HOW:
				scene_manager.to_how2play()
			sct.CREDITS:
				scene_manager.to_credits()
			sct.EXIT:
				get_tree().quit()
			sct.READ:
				scene_manager.to_readme()
	
	elif event.is_action_pressed("esc"):
		get_tree().quit()


func play() -> void:
	if ignore_everything: return
	ignore_everything = true
	if ghost_type == "king" and not one_selection:
		ghost_sprite.play("king_laugh")
		laugh.pitch_scale = randf_range(0.9, 1.2)
		laugh.play()
		scene_manager.acelerate_main_menu_song_for_no_reason()
		await get_tree().create_timer(0.5).timeout
	scene_manager.start_game()

@export var play_sprites: Node2D
@export var options_sprites: Node2D
@export var how_sprites: Node2D
@export var credits_sprites: Node2D
@export var exit_sprites: Node2D
@export var readme_sprites: Node2D

@export var play_ghost_pos: Node2D
@export var opt_ghost_pos: Node2D
@export var how_ghost_pos: Node2D
@export var cred_ghost_pos: Node2D
@export var exit_ghost_pos: Node2D
@export var read_ghost_pos: Node2D


enum sct {NULL, PLAY, OPTIONS, HOW, CREDITS, EXIT, READ}
var selection: sct = sct.NULL

@export var one_selection := true
func _on_play_area_2d_mouse_entered() -> void:
	return
	@warning_ignore("unreachable_code")
	if ignore_everything: return
	if selection == sct.PLAY or one_selection:
		play()
		return
	selection = sct.PLAY
	ghost_go_to(play_ghost_pos)
	tween_selec(play_sprites)

func _on_play_area_2d_mouse_exited() -> void:
	if ignore_everything: return
	ghost_go_away()
	tween_unselec(play_sprites)


func _on_opt_area_2d_mouse_entered() -> void:
	return
	@warning_ignore("unreachable_code")
	if ignore_everything: return
	if selection == sct.OPTIONS or one_selection:
		scene_manager.to_options()
		return
	selection = sct.OPTIONS
	ghost_go_to(opt_ghost_pos)
	tween_selec(options_sprites)

func _on_opt_area_2d_mouse_exited() -> void:
	if ignore_everything: return
	ghost_go_away()
	tween_unselec(options_sprites)


func _on_how_area_2d_mouse_entered() -> void:
	return
	@warning_ignore("unreachable_code")
	if ignore_everything: return
	if selection == sct.HOW or one_selection:
		scene_manager.to_how2play()
		return
	selection = sct.HOW
	ghost_go_to(how_ghost_pos)
	tween_selec(how_sprites)

func _on_how_area_2d_mouse_exited() -> void:
	if ignore_everything: return
	ghost_go_away()
	tween_unselec(how_sprites)


func _on_cred_area_2d_mouse_entered() -> void:
	return
	@warning_ignore("unreachable_code")
	if ignore_everything: return
	if selection == sct.CREDITS or one_selection:
		scene_manager.to_credits()
		return
	selection = sct.CREDITS
	ghost_go_to(cred_ghost_pos)
	tween_selec(credits_sprites)

func _on_cred_area_2d_mouse_exited() -> void:
	if ignore_everything: return
	ghost_go_away()
	tween_unselec(credits_sprites)


func _on_exit_area_2d_mouse_entered() -> void:
	return
	@warning_ignore("unreachable_code")
	if ignore_everything: return
	if selection == sct.EXIT or one_selection:
		get_tree().quit()
		return
	selection = sct.EXIT
	ghost_go_to(exit_ghost_pos)
	tween_selec(exit_sprites)

func _on_exit_area_2d_mouse_exited() -> void:
	if ignore_everything: return
	ghost_go_away()
	tween_unselec(exit_sprites)


func _on_read_area_2d_mouse_entered() -> void:
	return
	@warning_ignore("unreachable_code")
	if ignore_everything: return
	if selection == sct.READ or one_selection:
		scene_manager.to_readme()
		return
	selection = sct.READ
	ghost_go_to(read_ghost_pos, true)
	tween_selec(readme_sprites, true)

func _on_read_area_2d_mouse_exited() -> void:
	if ignore_everything: return
	ghost_go_away()
	tween_unselec(readme_sprites)


func tween_selec(node: Node2D, flip := false):
	var tween: Tween = create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	var pos: int = -50 if not flip else 50
	tween.tween_property(
		node, "position:x", pos, 0.2
	)
func tween_unselec(node: Node2D):
	var tween: Tween = create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.tween_property(
		node, "position:x", 0, 0.2
	)

@export var ghost: Node2D
@export var ghost_sprite: AnimatedSprite2D
@export var laugh: AudioStreamPlayer
@export var title: Node2D
var ghost_type: String

func ghost_go_to(node: Node2D, flip := false):
	ghost.position = node.global_position
	ghost_sprite.flip_h = !flip
	if ghost_type == "king":
		if flip:
			ghost.position.x += 100
		else:
			ghost.position.x -= 100
		if selection == sct.EXIT:
			ghost_sprite.play("king_laugh")
		else:
			ghost_sprite.play(ghost_type)
		title.hide_king()
	ghost.visible = true
func ghost_go_away():
	return

func ghost_ready():
	ghost.visible = false
	if randi_range(0,11) < 3:
		ghost_type = "king"
	else:
		ghost_type = str(randi_range(0,9))
	ghost_sprite.play(ghost_type)


func _on_button_button_down() -> void:
	PlayerStats.default["compass"] = true
	PlayerStats.cheats["skipping_rounds"] = true
	scene_manager.to_options()


func _on_play_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if ignore_everything: return
	if not (event is InputEventScreenTouch and event.is_pressed()): return
	if selection == sct.PLAY or one_selection:
		play()
		return
	selection = sct.PLAY
	ghost_go_to(play_ghost_pos)
	tween_selec(play_sprites)

func _on_opt_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if ignore_everything: return
	if not (event is InputEventScreenTouch and event.is_pressed()): return
	if selection == sct.OPTIONS or one_selection:
		scene_manager.to_options()
		return
	selection = sct.OPTIONS
	ghost_go_to(opt_ghost_pos)
	tween_selec(options_sprites)

func _on_how_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if ignore_everything: return
	if not (event is InputEventScreenTouch and event.is_pressed()): return
	if selection == sct.HOW or one_selection:
		scene_manager.to_how2play()
		return
	selection = sct.HOW
	ghost_go_to(how_ghost_pos)
	tween_selec(how_sprites)

func _on_cred_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if ignore_everything: return
	if not (event is InputEventScreenTouch and event.is_pressed()): return
	if selection == sct.CREDITS or one_selection:
		scene_manager.to_credits()
		return
	selection = sct.CREDITS
	ghost_go_to(cred_ghost_pos)
	tween_selec(credits_sprites)

func _on_exit_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if ignore_everything: return
	if not (event is InputEventScreenTouch and event.is_pressed()): return
	if selection == sct.EXIT or one_selection:
		get_tree().quit()
		return
	selection = sct.EXIT
	ghost_go_to(exit_ghost_pos)
	tween_selec(exit_sprites)

func _on_read_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if ignore_everything: return
	if not (event is InputEventScreenTouch and event.is_pressed()): return
	if selection == sct.READ or one_selection:
		scene_manager.to_readme()
		return
	selection = sct.READ
	ghost_go_to(read_ghost_pos, true)
	tween_selec(readme_sprites, true)
