extends Control

var scene_manager: Node

func _ready() -> void:
	scene_manager = get_parent()

func _on_back_button_pressed() -> void:
	scene_manager.sudden_main_menu()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("esc"):
		scene_manager.sudden_main_menu()
