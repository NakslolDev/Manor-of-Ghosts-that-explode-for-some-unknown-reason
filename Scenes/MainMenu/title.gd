extends Node2D

@export var king: AnimatedSprite2D
@export var audio_stream_player_2d: AudioStreamPlayer

func _ready():
	king.play("default")
	king.position.x = 358.0


func explode():
	king.position.x = 318.0
	king.play("explode")
	audio_stream_player_2d.play()
	await king.animation_looped
	king.visible = false

func hide_king():
	if can_explode:
		king.visible = false
		can_explode = false

var can_explode := true
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("click") and hover and can_explode:
		explode()
		can_explode = false

var hover := false
func _on_area_2d_mouse_entered() -> void:
	hover = true
	explode()
	can_explode = false
func _on_area_2d_mouse_exited() -> void:
	hover = false
