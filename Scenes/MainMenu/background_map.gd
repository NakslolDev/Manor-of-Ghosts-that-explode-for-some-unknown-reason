extends Node2D

@export var maps_arr: Array[PackedScene]
var map
@export var clouds: Node2D
@export var floor_node: TileMapLayer


const MIDDLE := Vector2(960, 540)
const RADX := 500
const RADY := 600

func _ready():
	map = maps_arr.pick_random().instantiate()
	map.scale *= 7
	floor_node.add_sibling(map)

var time_elapsed: float = randf_range(0,360)
var offset: float = randf_range(0,360)
func _process(delta: float) -> void:
	time_elapsed += delta * 15
	if time_elapsed > 360:
		time_elapsed -= 360
	
	map.position = MIDDLE + Vector2(RADX * sin(deg_to_rad(time_elapsed)), RADY * cos(deg_to_rad(time_elapsed)))
	clouds.position = MIDDLE + Vector2(RADX * sin(deg_to_rad(time_elapsed)), RADY * cos(deg_to_rad(time_elapsed)))
	floor_node.position = MIDDLE + Vector2(RADX * sin(deg_to_rad(time_elapsed)), RADY * cos(deg_to_rad(time_elapsed)))
