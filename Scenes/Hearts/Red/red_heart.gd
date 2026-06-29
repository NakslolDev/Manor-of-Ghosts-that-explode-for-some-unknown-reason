extends CharacterBody2D

var player: CharacterBody2D

func _physics_process(delta: float) -> void:
	if flashed:
		velocity += ((player.position - position).normalized() * 10 - velocity) * delta
	else:
		velocity -= velocity * delta / 2
	move_and_slide()
	
	if (player.position - position).length_squared() <= 15:
		if PlayerStats.health == PlayerStats.max_health:
			return
		PlayerStats.health += 1
		player.hurted.emit()
		queue_free()


var flashed := 0
func _on_flashlight_area_entered(area: Area2D) -> void:
	if area.is_in_group("PlayerLight"):
		flashed += 1

func _on_flashlight_area_exited(area: Area2D) -> void:
	if area.is_in_group("PlayerLight"):
		flashed -= 1
