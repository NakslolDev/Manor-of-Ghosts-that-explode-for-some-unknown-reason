extends Sprite2D

@export var player: CharacterBody2D

func _ready() -> void:
	visible = true

var mat := self.material as ShaderMaterial

var dir: Array[float] = [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
var rad: Array[float] = [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
var ang: Array[float] = [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
var strg: Array[float] = [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]

func _process(delta: float) -> void:

	position = player.position

	dir[0] = 180 + player.direction

	rad[0] = PlayerStats.light_range
	ang[0] = PlayerStats.light_arc
	strg[0] = clamp(PlayerStats.light_power / PlayerStats.max_power, 0.1, 1.0)

	for i in PlayerStats.radar_light:
		rad[i+1] = PlayerStats.light_range * 1.5
		ang[i+1] = PlayerStats.light_arc * 0.2
		strg[i+1] = min(1.0, PlayerStats.light_power * 0.5 / PlayerStats.max_power)

		dir[i+1] = FlashlightManager.angle + i * 360.0 / float(PlayerStats.radar_light)


	for i in range(PlayerStats.radar_light, PlayerStats.radar_light + PlayerStats.linger_light):
		rad[i+1] = PlayerStats.light_range
		ang[i+1] = PlayerStats.light_arc
		strg[i+1] = min(1.0, PlayerStats.light_power * 0.5 / PlayerStats.max_power)

		var diff: float = wrapf(dir[0] - dir[i + 1], -180.0, 180.0)
		dir[i+1] += 3 * diff * delta / (i - PlayerStats.radar_light + 1)


	if player.dead:
		dir = [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
		rad = [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
		ang = [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
		strg = [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
		PlayerStats.circle_rad += delta * 2
		PlayerStats.circle_power += min(1.0, delta * 0.1)


	var directions := PackedFloat32Array(dir)
	var radii := PackedFloat32Array(rad)
	var angles := PackedFloat32Array(ang)
	var strengths := PackedFloat32Array(strg)
	
	mat.set_shader_parameter("arc_direction", directions)
	mat.set_shader_parameter("arc_radius", radii)
	mat.set_shader_parameter("arc_angle", angles)
	mat.set_shader_parameter("arc_strength", strengths)
	
	mat.set_shader_parameter("circle_radius", PlayerStats.circle_rad)
	mat.set_shader_parameter("circle_strength", clamp(PlayerStats.circle_power / PlayerStats.max_power, 0.1, 1.0))
