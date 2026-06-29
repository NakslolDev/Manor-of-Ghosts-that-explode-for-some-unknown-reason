extends Node2D

var scene_manager: Node

func _ready() -> void:
	scene_manager = get_parent()

	sequence()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("esc"):
		scene_manager.sudden_main_menu()

func _on_back_button_pressed() -> void:
	if player.dead: return
	scene_manager.sudden_main_menu()

@export var timer: Timer

@export var player: CharacterBody2D
@export var flashlights: Node2D
@export var ui: Node2D
@export var spawns: Array[Node2D]
@export var ghosts: Array[PackedScene]

@export var texts: Array[Label]
func sequence():
	for txt in texts:
		txt.visible = false
	ui.visible = false
	player.position = Vector2.ZERO
	player.main_game = self
	
	timer.start(1.0)
	await timer.timeout
	
	fade_in(texts[0])
	
	timer.start(2.0)
	await timer.timeout
	
	fade_in(texts[1])
	
	timer.start(3.0)
	await timer.timeout
	
	fade_out(texts[0])
	fade_out(texts[1])
	
	timer.start(2.0)
	await timer.timeout
	
	fade_in(texts[2])
	
	var enemie1 = spawn(0, true, [1,2].pick_random())
	
	if enemie1 != null: await enemie1.death
	timer.start(0.5)
	await timer.timeout
	
	fade_out(texts[2])
	timer.start(0.5)
	await timer.timeout
	fade_in(texts[3])
	
	if player.dead: return
	
	enemie1 = spawn(0, true, [2,4,5,6,7].pick_random())
	if enemie1 != null: enemie1.points = 1
	enemie1 = spawn(0, true, [1,3,8,9,10].pick_random())
	if enemie1 != null: enemie1.points = 1
	
	timer.start(1.0)
	await timer.timeout
	
	PlayerStats.point_reach = 4
	PlayerStats.level_points = 1
	PlayerStats.points = 1
	node_fade_in(ui)
	
	while PlayerStats.points < 3 and not (player.dead):
		await get_tree().physics_frame
	
	fade_out(texts[3])
	timer.start(0.5)
	await timer.timeout
	fade_in(texts[4])
	
	if player.dead: return
	
	enemie1 = spawn(0, true)
	if enemie1 != null: await enemie1.death
	
	PlayerStats.level_points = 0
	PlayerStats.points = 3
	PlayerStats.light_arc = 35
	
	if player.dead:
		fade_out(texts[4])
		fade_in(texts[0])
		return
	
	timer.start(1.0)
	await timer.timeout
	
	node_fade_out(ui)
	fade_out(texts[4])
	
	timer.start(2.0)
	await timer.timeout
	
	var tween: Tween = create_tween()
	tween.tween_property(
		PlayerStats,"light_power", 1.0, 1.0
	)
	await tween.finished
	
	timer.start(0.5)
	await timer.timeout
	
	fade_in(texts[5])
	enemie1 = spawn(0, true)
	
	timer.start(1.5)
	await timer.timeout
	
	fade_in(texts[6])
	
	if enemie1 != null: await enemie1.death
	fade_out(texts[5])
	fade_out(texts[6])
	
	timer.start(1.0)
	await timer.timeout
	
	fade_in(texts[7])
	
	if player.dead: return
	
	tween = create_tween()
	tween.tween_property(
		PlayerStats,"light_power", 2.0, 1.0
	)
	await tween.finished
	
	enemie1 = spawn(0, true)
	if enemie1 != null: await enemie1.death
	
	if player.dead:
		fade_out(texts[7])
		fade_in(texts[0])
		return
	
	fade_out(texts[7])
	timer.start(1.0)
	await timer.timeout
	tween = create_tween()
	tween.tween_property(
		PlayerStats,"light_power", 0.5, 1.0
	)
	await tween.finished
	
	timer.start(0.5)
	await timer.timeout
	fade_in(texts[8])
	
	timer.start(4.0)
	await timer.timeout
	
	fade_out(texts[8])
	timer.start(1.5)
	await timer.timeout
	fade_in(texts[9])
	
	timer.start(2.5)
	await timer.timeout
	
	fade_in(texts[10])
	
	timer.start(2.5)
	await timer.timeout
	
	fade_out(texts[9])
	fade_out(texts[10])
	timer.start(1.5)
	await timer.timeout
	fade_in(texts[11])
	
	timer.start(3.5)
	await timer.timeout
	
	fade_out(texts[11])
	
	timer.start(1.0)
	await timer.timeout
	
	fade_in(texts[12])
	
	timer.start(2.0)
	await timer.timeout
	
	fade_in(texts[18])
	fade_in(texts[19])
	
	timer.start(1.0)
	await timer.timeout
	
	tween = create_tween()
	tween.tween_property(
		PlayerStats,"max_power", 8.0, 1.5
	)
	await tween.finished
	
	timer.start(1.5)
	await timer.timeout
	
	flashlights.override_changing = true
	
	tween = create_tween()
	tween.tween_property(
		PlayerStats,"light_power", 16.0, 3.0
	)
	tween.parallel()
	tween.tween_property(
		PlayerStats,"circle_power", 4.0, 3.0
	)
	tween.parallel()
	tween.tween_property(
		PlayerStats,"circle_rad", 1.0, 3.0
	)
	
	timer.start(1.0)
	await timer.timeout
	
	fade_out(texts[12])
	
	timer.start(1.0)
	await timer.timeout
	
	fade_in(texts[13])
	
	timer.start(2.0)
	await timer.timeout
	
	fade_out(texts[13])
	fade_out(texts[18])
	fade_out(texts[19])
	timer.start(1.5)
	await timer.timeout
	fade_in(texts[14])
	
	timer.start(1.0)
	await timer.timeout
	
	fade_in(texts[15])
	
	timer.start(2.5)
	await timer.timeout
	
	fade_out(texts[14])
	fade_out(texts[15])
	timer.start(1.5)
	await timer.timeout
	fade_in(texts[16])
	fade_in(texts[17])
	
	timer.start(7.5)
	await timer.timeout
	
	while true:
		enemie1 = spawn(1)
		if enemie1 != null: enemie1.hp = 2.5
		timer.start(0.1)
		await timer.timeout



func fade_in(label: Label, time := 1.0):
	if player.dead: label.text = ["are you f****** kidding me?", "well done!", "really?", "You have cheats in the options tab...", "Your father must be proud", "Congratulations!"].pick_random()
	var tween: Tween = create_tween()
	label.modulate.a = 0.0
	label.visible = true
	tween.tween_property(
		label, "modulate:a", 1.0, time
	)

func fade_out(label: Label, time := 0.5):
	var tween: Tween = create_tween()
	tween.tween_property(
		label, "modulate:a", 0.0, time
	)
	await tween.finished
	label.visible = false
	label.modulate.a = 1.0

func node_fade_in(node: Node2D, time := 1.0):
	if player.dead: return
	var tween: Tween = create_tween()
	node.modulate.a = 0.0
	node.visible = true
	tween.tween_property(
		node, "modulate:a", 1.0, time
	)

func node_fade_out(node: Node2D, time := 0.5):
	var tween: Tween = create_tween()
	tween.tween_property(
		node, "modulate:a", 0.0, time
	)
	await tween.finished
	node.visible = false
	node.modulate.a = 1.0

@export var signal_icon: PackedScene
@export var ysort: Node2D
func spawn(type: int, signaled := false, pos: int = -1) -> CharacterBody2D:
	if player.dead: return null
	
	var enemie = ghosts[type].instantiate()
	enemie.player = player
	enemie.points = 0
	if pos == -1:
		enemie.position = spawns.pick_random().position
	else:
		enemie.position = spawns[pos].position
	ysort.add_child(enemie)
	
	if not signaled:
		return enemie
	var watch_out: Node2D = signal_icon.instantiate()
	enemie.add_child(watch_out)
	watch_out.position = Vector2(0, -10)
	
	return enemie


@export var points: Label
@export var green: Sprite2D
func _process(_delta: float) -> void:
	if abs(player.position.x) > 50 or abs(player.position.y) > 25:
		player.position = Vector2.ZERO
	points.text = "Pts: " + str(PlayerStats.points)
	green.scale.x = 6 * float(PlayerStats.level_points) / float(PlayerStats.point_reach)

	texts[18].text = "Power: " + str(int(PlayerStats.light_power * 100)) + "%"
	texts[19].text = "Max Power: " + str(int(PlayerStats.max_power * 100)) + "%"

@export var audio_stream_player: AudioStreamPlayer
func _on_player_hurted() -> void:
	await get_tree().physics_frame
	if player.dead:
		audio_stream_player.stop()
