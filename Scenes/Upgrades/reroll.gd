extends Node2D

var selection_number = 0

@export var upgrades: Node
@export var sprite_2d: Sprite2D
@export var title: Label
@export var description: Label

@export var audio_stream_player_2d: AudioStreamPlayer
@export var streams: Array[AudioStream]

var selected := false
var unable := false
var used := 0
var cost: int

signal selected_text(title: String, description: String)
signal unselected

func _ready():
	
	if PlayerStats.cheats["infinite_rerolls"]:
		cost = 0
		description.text = "Spend 0 points to reroll the... Hey, that is not fair!"
	else:
		cost = 10 + 15 * (PlayerStats.level - 2)
		description.text = "Spend " + str(cost) + " points to reroll the cards"
	
	title.visible = false
	description.visible = false
	if PlayerStats.points < cost:
		unable = true
		act_skin()

func act_skin():
	modulate.a = 0.5


func _on_area_2d_mouse_entered() -> void:
	if stop: return
	return
	@warning_ignore("unreachable_code")
	if unable:
		selected_text.emit("Reroll", "You gotta pay for that... with points")
		return

	if selected and upgrades.selection == selection_number:

		audio_stream_player_2d.stream = streams.pick_random()
		audio_stream_player_2d.pitch_scale = randf_range(0.7, 1.5)
		audio_stream_player_2d.play()
		upgrades.choose_cards()
		PlayerStats.points -= cost
		cost *= 2
		if PlayerStats.cheats["infinite_rerolls"]:
			if randi_range(0,50) == 35:
				description.text = "You know, that is not cool. By abusing your position of power, you are perpetruating the abuse ghosts recive on a daily basis by you humans"
				other_description_idk.scale = Vector2.ONE * 0.5
				other_description_idk.custom_minimum_size = Vector2(155.84, 26.0) * 2
			else: 
				description.text = ["Stop", "That is enough", "Hey!", "Please, stop", "You gotta pay for that", "...", "Not fair", "Oh no", "Why?", "Please...", "It hurts. It hurts so much", "I was fine until you came in", "Go away", "#!*&%", "Leave me alone", "I dont deserve this"].pick_random()
				other_description_idk.scale = Vector2.ONE
				other_description_idk.custom_minimum_size = Vector2(155.84, 26.0)
		else:
			description.text = "Spend " + str(cost) + " points to reroll the cards"
		selected_text.emit(title.text, description.text)
		if PlayerStats.points < cost:
			unable = true
			act_skin()
			tweem_down()
		return

	selected = true
	upgrades.selection = selection_number
	tweem_up()
	selected_text.emit(title.text, description.text)

func _on_area_2d_mouse_exited() -> void:
	if stop: return
	return
	@warning_ignore("unreachable_code")
	if unable:
		unselected.emit()
		return
	selected = false
	tweem_down()
	unselected.emit()

func _on_upgrades_tween_down_a_bit() -> void:
	if stop: return
	if not upgrades.selection == selection_number:
		selected = false
		tweem_down()


var stop := false
func stop_everything():
	stop = true
	selected = false
	if not unable:
		tweem_down()

var tween: Tween

func tweem_up():
	tween = create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.tween_property(
		sprite_2d,
		"position:y",
		-1.0,
		0.2
	)

func tweem_down():
	tween = create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.tween_property(
		sprite_2d,
		"position:y",
		0.0,
		0.2
	)

@export var other_description_idk: Label
func _input(event: InputEvent) -> void:
	return
	@warning_ignore("unreachable_code")
	if event.is_action_pressed("click") and selected and not unable:
		audio_stream_player_2d.stream = streams.pick_random()
		audio_stream_player_2d.pitch_scale = randf_range(0.7, 1.5)
		audio_stream_player_2d.play()
		upgrades.choose_cards()
		PlayerStats.points -= cost
		cost *= 2
		if PlayerStats.cheats["infinite_rerolls"]:
			if randi_range(0,50) == 35:
				description.text = "You know, that is not cool. By abusing your position of power, you are perpetruating the abuse ghosts recive on a daily basis by you humans"
				other_description_idk.scale = Vector2.ONE * 0.5
				other_description_idk.custom_minimum_size = Vector2(155.84, 26.0) * 2
			else: 
				description.text = ["Stop", "That is enough", "Hey!", "Please, stop", "You gotta pay for that", "...", "Not fair", "Oh no", "Why?", "Please...", "It hurts. It hurts so much", "I was fine until you came in", "Go away", "#!*&%", "Leave me alone", "I dont deserve this"].pick_random()
				other_description_idk.scale = Vector2.ONE
				other_description_idk.custom_minimum_size = Vector2(155.84, 26.0)
		else:
			description.text = "Spend " + str(cost) + " points to reroll the cards"
		selected_text.emit(title.text, description.text)
		if PlayerStats.points < cost:
			unable = true
			act_skin()
			tweem_down()


func _on_upgrades_stop_card() -> void:
	stop_everything()


func _on_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if stop: return
	if not (event is InputEventScreenTouch and event.is_pressed()): return
	if unable:
		selected_text.emit("Reroll", "You gotta pay for that... with points")
		return

	if selected and upgrades.selection == selection_number:

		audio_stream_player_2d.stream = streams.pick_random()
		audio_stream_player_2d.pitch_scale = randf_range(0.7, 1.5)
		audio_stream_player_2d.play()
		upgrades.choose_cards()
		PlayerStats.points -= cost
		cost *= 2
		if PlayerStats.cheats["infinite_rerolls"]:
			if randi_range(0,50) == 35:
				description.text = "You know, that is not cool. By abusing your position of power, you are perpetruating the abuse ghosts recive on a daily basis by you humans"
				other_description_idk.scale = Vector2.ONE * 0.5
				other_description_idk.custom_minimum_size = Vector2(155.84, 26.0) * 2
			else: 
				description.text = ["Stop", "That is enough", "Hey!", "Please, stop", "You gotta pay for that", "...", "Not fair", "Oh no", "Why?", "Please...", "It hurts. It hurts so much", "I was fine until you came in", "Go away", "#!*&%", "Leave me alone", "I dont deserve this"].pick_random()
				other_description_idk.scale = Vector2.ONE
				other_description_idk.custom_minimum_size = Vector2(155.84, 26.0)
		else:
			description.text = "Spend " + str(cost) + " points to reroll the cards"
		selected_text.emit(title.text, description.text)
		if PlayerStats.points < cost:
			unable = true
			act_skin()
			tweem_down()
		return

	selected = true
	upgrades.selection = selection_number
	tweem_up()
	selected_text.emit(title.text, description.text)
