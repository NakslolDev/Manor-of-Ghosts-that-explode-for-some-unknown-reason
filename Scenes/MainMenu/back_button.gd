extends Node2D
@export var textures: Sprite2D

signal pressed

var selected := false

func _input(event: InputEvent) -> void:
	return
	@warning_ignore("unreachable_code")
	if event.is_action_pressed("click") and selected:
		pressed.emit()

func _on_area_2d_mouse_entered() -> void:
	pressed.emit()
	return
	@warning_ignore("unreachable_code")
	selected = true
	tweem_up()

func _on_area_2d_mouse_exited() -> void:
	return
	@warning_ignore("unreachable_code")
	selected = false
	tweem_down()

var tween: Tween

func tweem_up():
	tween = create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.tween_property(
		textures,
		"scale",
		Vector2.ONE * 15 * 1.2,
		0.1
	)

func tweem_down():
	tween = create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.tween_property(
		textures,
		"scale",
		Vector2.ONE * 15,
		0.1
	)
