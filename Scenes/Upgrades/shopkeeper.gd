extends Sprite2D

func _ready() -> void:
	if randi_range(0,100) == 0:
		flip_h = true

var lapse := 0.0
func _process(delta: float) -> void:
	lapse += delta
	if lapse > 360:
		lapse -= 360
	position.y = 5 * cos(lapse)
