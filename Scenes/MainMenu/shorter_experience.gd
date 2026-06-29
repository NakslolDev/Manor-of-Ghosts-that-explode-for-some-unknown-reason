extends Node2D

@export var timer: Timer
@export var text: Node2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if PlayerStats.easier_game_anounced:
		queue_free()
		return
	PlayerStats.easier_game_anounced = true
	bounce()
	timer.start(4.0)


func _on_timer_timeout() -> void:
	var tween: Tween = create_tween()
	tween.tween_property(
		text, "modulate:a", 0.0, 1.0
	)
	await tween.finished
	queue_free()

func bounce():
	var tween: Tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.tween_property(
		text, "scale", Vector2.ONE * 1.2, 0.5
	)
	tween.tween_property(
		text, "scale", Vector2.ONE, 0.5
	)
	await tween.finished
	bounce()
