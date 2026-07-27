extends Node

var cheats := {
	"no_time_preasure": false,
	"infinite_rerolls": false,
	"skipping_rounds": false,
	"upgrade_heal": false,
}

var default := {
	"optimice": 1,
	"max_health": 5,
	"health": 5,
	"blue_hearts": 0,
	"speed": 30.0,
	"light_arc": 20.0,
	"light_power": 0.5,
	"light_range": 2.0,
	"circle_rad": 0.05,
	"circle_power": 0.3,
	"max_power": 1.0,
	"compass": false,
	"kills_to_heals": 0,
	"neckless": 0,
	"suck": false,
	"spin": false,
	"chain_reaction": false,
	"time_attack": 0,
	"vengeance": false,
	"stack": 0,
	"radar_light": 0,
	"linger_light": 0,
	"level": 1,
	"kills": 0,
	"boss_killed": false,
	"points": 0,
	"NGP": 0,
	"total_points": 0,
	"level_points": 0,
	"point_reach": 10,
	"cursed": curses.NONE
}

var max_health: int
var health: int
var blue_hearts: int
var speed: float

var light_arc: float
var light_power: float
var light_range: float

var circle_rad: float
var circle_power: float

var max_power: float

var compass: bool
var kills_to_heals: int
var neckless: int
var suck: bool
var spin: bool
var chain_reaction: bool
var time_attack: int
var vengeance: bool
var stack: int

var radar_light: int
var linger_light: int

var level: int
var kills: int
var boss_killed: bool
var points: int
var NGP: int

var total_points: int
var level_points: int
var point_reach: int

var player: CharacterBody2D

signal upgraded
func upgrade():

	while level_points >= point_reach:
		level_points -= point_reach

		var random: int = randi_range(1,5)
		match random:
			1:
				player.base_arc += 5
				light_arc += 5
			2:
				player.real_base_power = min(2*max_power, player.real_base_power + 0.1)
				light_power = min(2*max_power, light_power + 0.1)
			3:
				player.base_range += 0.25
				light_range += 0.25
			4:
				player.base_circle_range += 0.1
				circle_rad += 0.1
			5:
				player.base_circle_power = min(2*max_power, player.base_circle_power + 0.05)
				circle_power = min(2*max_power, circle_power + 0.05)

		if point_reach < 20:
			point_reach += 5
		elif point_reach < 50:
			point_reach += 10
		else:
			point_reach += 15
	
	upgraded.emit()

func reset_all():
	for stat in default.keys():
		set(stat, default[stat])

func new_game_plus():
	NGP += 1
	
	var exceptions := ["max_power", "compass","kills","points","NGP","total_points","cursed"]
	for stat in default.keys():
		if not exceptions.has(stat):
			set(stat, default[stat])
	
	match cursed:
		curses.GLASS:
			blue_hearts = 0
			health = 1
			max_health = 1
			light_arc *= 0.5
			circle_rad *= 0.5
			light_power *= 2

		curses.GREED:
			health = 3
			max_health = 3

		curses.TANK:
			PlayerStats.max_health *= 2
			PlayerStats.health *= 2
			PlayerStats.speed *= 0.75

		curses.BLUE:
			PlayerStats.blue_hearts = 5
			PlayerStats.health = 0
			PlayerStats.max_health = 0
			PlayerStats.radar_light = 5

	max_power += round(float(points) / 10.0) / 100.0
	points = 0
	light_power = 0.5 + 0.2 * NGP
	circle_power = 0.3 + 0.1 * NGP

func _ready() -> void:
	reset_all()


enum curses {NONE, GLASS, GREED, TANK, BLUE}
var cursed: curses

var easier_game_anounced := false
