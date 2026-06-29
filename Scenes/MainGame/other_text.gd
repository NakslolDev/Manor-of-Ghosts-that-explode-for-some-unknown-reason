extends Node2D

@export var label: Label
@export var sprite_2d: Sprite2D
var playing := false

func _ready() -> void:
	visible = false

func show_up(txt: String):
	if playing:
		return
	playing = true
	
	label.text = txt
	
	label.modulate.a = 0.0
	sprite_2d.modulate.a = 0.0
	sprite_2d.modulate.r = 0.0
	visible = true
	
	var tween: Tween = create_tween()
	tween.tween_property(
		sprite_2d, "modulate:a", 1.0, 0.5
	)
	tween.parallel()
	tween.tween_property(
		label, "modulate:a", 0.5, 1.0
	)
	await tween.finished
	
	await get_tree().create_timer(1.5).timeout
	
	var red_tween: Tween = create_tween()
	red_tween.tween_property(
		sprite_2d, "modulate:r", 0.4, 3.0
	)
	
	await get_tree().create_timer(1.5).timeout
	
	tween = create_tween()
	tween.tween_property(
		label, "modulate:a", 0.0, 1.0
	)
	await get_tree().create_timer(0.5).timeout
	var another_new_tween: Tween = create_tween()
	another_new_tween.tween_property(
		sprite_2d, "modulate:a", 0.0, 1.0
	)
	await another_new_tween.finished
	red_tween.stop()
	visible = false
	label.modulate.a = 1.0
	sprite_2d.modulate.a = 0.0
	sprite_2d.modulate.r = 0.0
	playing = false
