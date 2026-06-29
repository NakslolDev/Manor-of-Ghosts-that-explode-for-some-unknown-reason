extends Node

var angle: float = 0.0
var frequency: float = 0.1
func _process(delta: float) -> void:
	angle -= 360 * delta * frequency
