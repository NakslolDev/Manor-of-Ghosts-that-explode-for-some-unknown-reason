extends StaticBody2D

const SPEED := 30.0
const LIFESPAN := 5.0
@export var animated_sprite_2d: AnimatedSprite2D
@export var lifespam: Timer


func _ready() -> void:
	animated_sprite_2d.play("default")
	lifespam.start(LIFESPAN)

func _physics_process(delta: float) -> void:
	position += Vector2.UP.rotated(rotation) * delta * SPEED

func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.is_in_group("PlayerHurtbox"):
		queue_free()


func _on_lifespam_timeout() -> void:
	queue_free()
