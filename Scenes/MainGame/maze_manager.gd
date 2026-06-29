extends Node2D

@export var mazes_scenes: Array[PackedScene]
@export var special_mazes_scenes: Array[PackedScene]
@export var ngp_trapdoor: PackedScene
@export var compass: Node2D
@export var gloden_compass: Node2D

@export var floors: Array[TileMapLayer]
@export var blood_trapdoor: PackedScene

var maze: Node2D

func create_maze():
	if not PlayerStats.NGP or randi_range(0,15) > 0:
		maze = mazes_scenes.pick_random().instantiate()
	else:
		maze = special_mazes_scenes.pick_random().instantiate()
	maze.position = Vector2.ZERO
	add_child(maze)
	
	if (
			PlayerStats.level > 1 and not (PlayerStats.level % 5 == 0 and PlayerStats.level > 8)
			and PlayerStats.cursed == PlayerStats.curses.NONE and randi_range(0, 10) == 10
		):
		maze.blood_trapdoor(blood_trapdoor)
		warn()
	
	for f in floors:
		f.visible = false
	if PlayerStats.level == 1:
		floors[0].visible = true
	else:
		floors.pick_random().visible = true
	
	compass.trapdoor_pos = maze.trapdoor.position
	compass.visible = PlayerStats.compass
	gloden_compass.visible = false

func spawn_ngp():
	if PlayerStats.level < PlayerStats.NGP * 5 + 10 and false:
		return

	var ngp: Node2D = ngp_trapdoor.instantiate()
	ngp.position = Vector2.ZERO
	add_child(ngp)
	
	gloden_compass.visible = PlayerStats.compass
	gloden_compass.trapdoor_pos = ngp.position

func get_random_position() -> Vector2:
	return maze.spawnpoints.pick_random().position

@export var other_text: Node2D
func warn():
	await get_tree().create_timer(4.0).timeout
	other_text.show_up(
		"Screams echoes from
		far below"
	)
