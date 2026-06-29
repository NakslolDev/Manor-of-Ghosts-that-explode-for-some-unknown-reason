extends Area2D

@export var circle := false

@export var collision_shape_2d: CollisionPolygon2D
@export var cpu_particles_2d: CPUParticles2D
@export var cpu_particles_2d_rainbow: CPUParticles2D

var rad: float
var arc: float
var og_rad: float

var strg: float

const SCALE_CORRECTION = 20.0 #El scale mult de darkness


func set_colition_shape(set_particle := false):
	var new_points: PackedVector2Array
	
	new_points.append(Vector2.ZERO)
	
	var iter: int = max( int(arc/10) , 2 )
	for i in range(0,iter+1):
		
		var hitbox_rad: float = rad if circle else rad + 0.25
		new_points.append(Vector2(
			SCALE_CORRECTION * (hitbox_rad) * cos(deg_to_rad(arc/2 - i * arc / iter)),
			SCALE_CORRECTION * (hitbox_rad) * sin(deg_to_rad(arc/2 - i * arc / iter))
		))
	
	collision_shape_2d.polygon = new_points
	
	if set_particle:
		set_particle_shape(new_points)
		og_rad = rad
	else:
		if og_rad < 0.01: og_rad = 0.01
		cpu_particles_2d.scale = Vector2.ONE * rad/og_rad
		cpu_particles_2d_rainbow.scale = Vector2.ONE * rad/og_rad
		cpu_particles_2d.initial_velocity_max = 3.0 * og_rad/rad
		cpu_particles_2d_rainbow.initial_velocity_max = 3.0 * og_rad/rad
		cpu_particles_2d.linear_accel_min = -1.0 * og_rad/rad
		cpu_particles_2d_rainbow.linear_accel_min = -1.0 * og_rad/rad


func set_particle_shape(new_points: Array[Vector2]):
	for i in range(1,new_points.size()-1):
		for j in 15:
			new_points.append(random_point_in_triangle(new_points[0],new_points[i],new_points[i+1]))
	cpu_particles_2d.emission_points = new_points
	cpu_particles_2d_rainbow.emission_points = new_points
	@warning_ignore("narrowing_conversion")
	cpu_particles_2d.amount = 4 * rad * deg_to_rad(arc) + 5
	@warning_ignore("narrowing_conversion")
	cpu_particles_2d_rainbow.amount = 4 * rad * deg_to_rad(arc) + 5

func _process(_delta: float) -> void:
	
	if rad < 0.1:
		cpu_particles_2d.emitting = false
		cpu_particles_2d_rainbow.emitting = false
		return
	elif strg < 16.0:
		cpu_particles_2d.emitting = true
		cpu_particles_2d_rainbow.emitting = false
	else:
		cpu_particles_2d.emitting = false
		cpu_particles_2d_rainbow.emitting = true
	
	cpu_particles_2d.modulate.a = min(0.5,(strg / 4))
	cpu_particles_2d_rainbow.modulate.a = min(0.5,(strg / 4))
	
	cpu_particles_2d.scale_amount_max = (log(strg * 2 + 1) + 0.1) / 2
	cpu_particles_2d.scale_amount_min = (log(strg + 1) + 0.1) / 2
	cpu_particles_2d_rainbow.scale_amount_max = (log(strg * 2 + 1) + 0.1) / 2
	cpu_particles_2d_rainbow.scale_amount_min = (log(strg + 1) + 0.1) / 2
	
	if strg < 1.0:
		cpu_particles_2d.color = Color.WHITE_SMOKE
	elif strg < 2.0:
		@warning_ignore("narrowing_conversion")
		cpu_particles_2d.color = Color8(
			255,
			255-(255 * (strg-1)),
			255-(255 * (strg-1))
		)
	elif strg < 4.0:
		@warning_ignore("narrowing_conversion")
		cpu_particles_2d.color = Color8(
			255-(255 * (strg-2)/2),
			0,
			255*(strg-2)/2
		)
	elif strg < 8.0:
		@warning_ignore("narrowing_conversion")
		cpu_particles_2d.color = Color8(
			0,
			255*(strg-4)/4,
			255-(255 * (strg-4)/4)
		)
	elif strg < 16.0:
		@warning_ignore("narrowing_conversion")
		cpu_particles_2d.color = Color8(
			255*(strg-8)/8,
			255,
			0
		)
	else:
		cpu_particles_2d_rainbow.color = Color.WHITE
		cpu_particles_2d_rainbow.speed_scale = min(64, 1.0 + log(strg - 16 + 1) / 2)

func random_point_in_triangle(a, b, c) -> Vector2:
	var r1 = sqrt(randf())
	var r2 = randf()

	return (1.0 - r1) * a + r1 * (1.0 - r2) * b + r1 * r2 * c
