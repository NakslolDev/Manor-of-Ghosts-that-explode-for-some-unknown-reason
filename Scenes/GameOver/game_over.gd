extends Node2D

var camera: Camera2D

func _process(_delta: float) -> void:
	if !is_instance_valid(camera):
		return
	position = camera.position

@export var left: Node2D
@export var right: Node2D

var scene_manager: Node

func _ready() -> void:
	scene_manager = get_parent()

	stats()

	left.position.x = -200.0
	right.position.x = 200.0

	await get_tree().create_timer(5.0).timeout
	if not closed: close()

func _input(event: InputEvent) -> void:
	if returning: return
	if not closed and event.is_action_pressed("click"):
		close()
	if trans_ended and event.is_action_pressed("click"):
		scene_manager.go_to_main_menu()
		returning = true


var trans_ended := false
var closed := false
var returning := false
func close():
	closed = true
	var tween: Tween = create_tween()

	tween.set_trans(Tween.TRANS_BOUNCE)

	tween.tween_property(
		left, "position:x", 0.0, 3.0
	)
	tween.parallel()
	tween.tween_property(
		right, "position:x", 0.0, 3.0
	)
	tween.custom_step(1.0)

	await tween.finished
	scene_manager.game_over_trans_end()
	trans_ended = true

@export var points: Label
@export var kills: Label
@export var level: Label
@export var game_plus: Label
@export var flashlight_power: Label
@export var crown: Sprite2D

func stats():
	
	if not scene_manager.current == scene_manager.scenes.GAME:
		points.text = "Bruh"
		kills.visible = false
		level.visible = false
		game_plus.visible = false
		flashlight_power.visible = false
		crown.visible = false
		return
	
	points.text = "Total points: " + str(PlayerStats.total_points)
	kills.text = "Total kills: " + str(PlayerStats.kills)
	level.text = "Floor reached: " + str(PlayerStats.level)
	if PlayerStats.NGP:
		game_plus.text = "New Game "
		for i in PlayerStats.NGP:
			game_plus.text += "+"
		flashlight_power.text = "Flashlight power
capacity: " + str(int(PlayerStats.max_power * 100)) + " %"
	else:
		game_plus.text = "Normal game"
		flashlight_power.visible = false
	crown.visible = PlayerStats.boss_killed
