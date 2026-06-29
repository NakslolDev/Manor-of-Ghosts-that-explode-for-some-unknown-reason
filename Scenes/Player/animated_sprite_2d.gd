extends AnimatedSprite2D

@export var player: CharacterBody2D

func _process(_delta: float) -> void:
	
	var current_play: String
	
	if player.velocity == Vector2.ZERO:
		current_play = "idle_"
	else:
		current_play = "walk_"
	
	if player.direction > 45.0 and player.direction <= 135.0:
		current_play += "up"
	elif player.direction > 135.0 and player.direction <= 225.0:
		current_play += "right"
	elif player.direction > 225.0 and player.direction <= 315.0:
		current_play += "down"
	else:
		current_play += "left"
	
	play(current_play)
