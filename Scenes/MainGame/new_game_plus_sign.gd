extends Node2D

@export var plus: Array[Sprite2D]

func _ready() -> void:
	if not (PlayerStats.level == 1 and PlayerStats.NGP > 0):
		queue_free()
		return

	modulate.a = 0.0
	for i in plus.size():
		if i < PlayerStats.NGP: plus[i].visible = true
		else: plus[i].visible = false

	await get_tree().create_timer(1.0).timeout

	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 1.0, 2.0)

	await tween.finished

	await get_tree().create_timer(3.0).timeout

	tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 2.0)

	await tween.finished

	queue_free()
