extends Control

var scene_manager: Node

func _ready() -> void:
	scene_manager = get_parent()
	
	master_h_slider.value = db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Master")))
	music_h_slider.value = db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Song")))
	sfx_h_slider.value = db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("SFX")))
	
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_WINDOWED:
		window.text = "Windwed"
	else:
		window.text = "Fullscreen"
	
	if PlayerStats.default["compass"]:
		compass.modulate.a = 1.0
	else:
		compass.modulate.a = 0.5
	
	if PlayerStats.default["blue_hearts"]:
		extra_lives.modulate.a = 1.0
	else:
		extra_lives.modulate.a = 0.5
	extra_lives.text = "Extra
	Hearts: " + str(PlayerStats.default["blue_hearts"])
	
	if PlayerStats.cheats["no_time_preasure"]:
		no_time.modulate.a = 1.0
	else:
		no_time.modulate.a = 0.5
	
	if PlayerStats.cheats["infinite_rerolls"]:
		reroll.modulate.a = 1.0
	else:
		reroll.modulate.a = 0.5
	
	if PlayerStats.cheats["skipping_rounds"]:
		skip.modulate.a = 1.0
	else:
		skip.modulate.a = 0.5
	
	if PlayerStats.cheats["upgrade_heal"]:
		heal.modulate.a = 1.0
	else:
		heal.modulate.a = 0.5

func _on_back_button_pressed() -> void:
	scene_manager.sudden_main_menu()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("esc"):
		scene_manager.sudden_main_menu()

@export var master_h_slider: HSlider
@export var music_h_slider: HSlider
@export var sfx_h_slider: HSlider

func _on_master_h_slider_drag_ended(_value_changed: bool) -> void:
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), linear_to_db(master_h_slider.value))

func _on_music_h_slider_drag_ended(_value_changed: bool) -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Song"), linear_to_db(music_h_slider.value))

func _on_sfx_h_slider_drag_ended(_value_changed: bool) -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), linear_to_db(sfx_h_slider.value))

@export var compass: Label
func _on_compass_button_pressed() -> void:
	PlayerStats.default["compass"] = !PlayerStats.default["compass"]
	if PlayerStats.default["compass"]:
		compass.modulate.a = 1.0
	else:
		compass.modulate.a = 0.5

@export var window: Label
func _on_window_button_pressed() -> void:
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		window.text = "Windwed"
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		window.text = "Fullscreen"

@export var extra_lives: Label
func _on_extra_lives_button_button_down() -> void:
	PlayerStats.default["blue_hearts"] += 1
	if PlayerStats.default["blue_hearts"] == 6:
		PlayerStats.default["blue_hearts"] = 0
	if PlayerStats.default["blue_hearts"]:
		extra_lives.modulate.a = 1.0
	else:
		extra_lives.modulate.a = 0.5
	extra_lives.text = "Extra
	Hearts: " + str(PlayerStats.default["blue_hearts"])

@export var no_time: Label
func _on_no_time_button_button_down() -> void:
	PlayerStats.cheats["no_time_preasure"] = !PlayerStats.cheats["no_time_preasure"]
	if PlayerStats.cheats["no_time_preasure"]:
		no_time.modulate.a = 1.0
	else:
		no_time.modulate.a = 0.5

@export var reroll: Label
func _on_reroll_button_button_down() -> void:
	PlayerStats.cheats["infinite_rerolls"] = !PlayerStats.cheats["infinite_rerolls"]
	if PlayerStats.cheats["infinite_rerolls"]:
		reroll.modulate.a = 1.0
	else:
		reroll.modulate.a = 0.5

@export var skip: Label
func _on_skip_button_button_down() -> void:
	PlayerStats.cheats["skipping_rounds"] = !PlayerStats.cheats["skipping_rounds"]
	if PlayerStats.cheats["skipping_rounds"]:
		skip.modulate.a = 1.0
	else:
		skip.modulate.a = 0.5

@export var heal: Label
func _on_heal_button_button_down() -> void:
	PlayerStats.cheats["upgrade_heal"] = !PlayerStats.cheats["upgrade_heal"]
	if PlayerStats.cheats["upgrade_heal"]:
		heal.modulate.a = 1.0
	else:
		heal.modulate.a = 0.5
