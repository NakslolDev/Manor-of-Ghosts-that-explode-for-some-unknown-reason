extends Node

var scene_manager: Node

var selection: int = -1

@export var common_cards: Array[PackedScene]
@export var rare_cards: Array[PackedScene]
@export var epic_cards: Array[PackedScene] 
@export var extra_rare_cards: Array[PackedScene]
@export var extra_epic_cards: Array[PackedScene]

@export var spawns: Node

@export var card_sfx: AudioStreamPlayer
@export var hearts: Node2D

func _ready() -> void:
	scene_manager = get_parent()
	
	if PlayerStats.boss_killed or PlayerStats.NGP:
		rare_cards.append_array(extra_rare_cards)
		epic_cards.append_array(extra_epic_cards)
	
	choose_cards()
	_on_reroll_unselected()
	
	if PlayerStats.cheats["upgrade_heal"]:
		if PlayerStats.health < PlayerStats.max_health:
			PlayerStats.health += 1
			hearts.act_hearts()

signal delete_cards
func choose_cards():

	delete_cards.emit()

	var count := 0
	var flashlight_count := 0
	var compass_count := 0
	var suck_count := 0
	var spin_count := 0
	var blood_count := 0
	var chain_reaction_count := 0
	var vengeance_count := 0
	while count < 4 - cards_used:
		var new_card: Node2D
		var rarety: int = randi_range(0,30)

		if rarety < 20:
			new_card = common_cards.pick_random().instantiate()
		elif rarety < 30:
			new_card = rare_cards.pick_random().instantiate()
		else:
			new_card = epic_cards.pick_random().instantiate()


		if new_card.card == new_card.type.COMPASS and (PlayerStats.compass or compass_count >= 1):
			new_card.queue_free()
			continue

		if (
		(new_card.card == new_card.type.RADAR or new_card.card == new_card.type.LINGER)
		and PlayerStats.radar_light + PlayerStats.linger_light + flashlight_count >= 15
		):
			new_card.queue_free()
			continue
		
		if (
		(new_card.card == new_card.type.SUCK)
		and (PlayerStats.suck or suck_count >= 1)
		):
			new_card.queue_free()
			continue
		
		if (
		(new_card.card == new_card.type.SPIN)
		and (PlayerStats.spin or spin_count >= 1)
		):
			new_card.queue_free()
			continue
		
		if (
		(new_card.card == new_card.type.BLOOD)
		and (PlayerStats.health - blood_count <= 0)
		):
			new_card.queue_free()
			continue
		
		if (
		(new_card.card == new_card.type.BRIGHTER)
		and (PlayerStats.light_power >= PlayerStats.max_power * 2)
		):
			new_card.queue_free()
			continue
		if (
		(new_card.card == new_card.type.PERSONAL_BRIGHT)
		and (PlayerStats.light_power >= PlayerStats.max_power * 2)
		):
			new_card.queue_free()
			continue
		
		if (
		(new_card.card == new_card.type.CHAIN)
		and (PlayerStats.chain_reaction or chain_reaction_count >= 1)
		):
			new_card.queue_free()
			continue
		
		if (
		(new_card.card == new_card.type.RED_HEART or new_card.card == new_card.type.BLUE_HEART)
		and (PlayerStats.cursed == PlayerStats.curses.GLASS)
		):
			new_card.queue_free()
			continue
		
		if (
		(new_card.card == new_card.type.RED_HEART)
		and (PlayerStats.cursed == PlayerStats.curses.BLUE)
		):
			new_card.queue_free()
			continue
		
		if (
		(new_card.card == new_card.type.VENGEANCE)
		and (PlayerStats.vengeance or vengeance_count > 0)
		):
			new_card.queue_free()
			continue


		add_child(new_card)
		new_card.position = spawns.get_child(count).position
		new_card.used.connect(card_used)
		new_card.selected_text.connect(_on_reroll_selected_text)
		new_card.unselected.connect(_on_reroll_unselected)
		new_card.upgrade_scene = self
		new_card.selection_number = count + 1
		tween_down_a_bit.connect(new_card.tween_down_a_bit)
		stop_card.connect(new_card.stop_everything)
		delete_cards.connect(new_card.delete)
		
		count += 1
		if new_card.card == new_card.type.COMPASS:
			compass_count += 1
		if (new_card.card == new_card.type.RADAR or new_card.card == new_card.type.LINGER):
			flashlight_count += 1
		if new_card.card == new_card.type.SUCK:
			suck_count += 1
		if new_card.card == new_card.type.SPIN:
			spin_count += 1
		if (new_card.card == new_card.type.BLOOD):
			blood_count += 1
		if (new_card.card == new_card.type.CHAIN):
			chain_reaction_count += 1
		if (new_card.card == new_card.type.VENGEANCE):
			vengeance_count += 1


var cards_used := 0
func card_used():
	cards_used += 1
	card_sfx.pitch_scale = randf_range(0.7, 1.1)
	card_sfx.play()
	hearts.act_hearts()
	if cards_used == 2:
		finish_upgrading()


signal stop_card
func finish_upgrading() -> void:
	stop_card.emit()
	await get_tree().create_timer(1.0).timeout
	scene_manager.next_level()


@export var title: Label
@export var description: Label


signal tween_down_a_bit
func _on_reroll_selected_text(titletxt: String, descriptiontxt: String) -> void:
	title.visible = true
	description.visible = true
	title.text = titletxt
	description.text = descriptiontxt
	tween_down_a_bit.emit()

func _on_reroll_unselected() -> void:
	title.visible = false
	description.visible = false
	
@export var esc_timer: Timer
func _input(event: InputEvent) -> void:
	return
	@warning_ignore("unreachable_code")
	if cards_used == 2:
		return
	if event.is_action_pressed("esc"):
		esc_timer.start(2.0)
	if event.is_action_released("esc"):
		esc_timer.stop()

func _on_esc_timer_timeout() -> void:
	if not cards_used == 2:
		scene_manager.sudden_main_menu()
