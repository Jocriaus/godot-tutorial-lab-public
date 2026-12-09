# SPDX-License-Identifier: MIT
extends Node3D
## A test of the AI under load, run on its own with F6: the village map at
## noon and a crowd of villagers strolling round the market, with no
## messenger and no guards. Watch the debugger's Profiler and Monitors tabs
## while it runs.

const VILLAGER := preload("res://scenes/villager.tscn")
## The crowd's clothes, handed out in turn. The lists are of different
## lengths, so the mix comes out different for each villager.
const BODIES: Array[SpriteFrames] = [
	preload("res://assets/art/char_folk_0bas_body_v01.tres"),
	preload("res://assets/art/char_folk_0bas_body_v02.tres"),
	preload("res://assets/art/char_folk_0bas_body_v03.tres"),
]
const OUTFITS: Array[SpriteFrames] = [
	preload("res://assets/art/char_folk_1out_apro_v01.tres"),
	preload("res://assets/art/char_folk_1out_drss_v01.tres"),
	preload("res://assets/art/char_folk_1out_smck_v01.tres"),
	preload("res://assets/art/char_folk_1out_apro_v02.tres"),
	preload("res://assets/art/char_folk_1out_drss_v02.tres"),
	preload("res://assets/art/char_folk_1out_smck_v02.tres"),
	preload("res://assets/art/char_folk_1out_drss_v03.tres"),
]
const HAIRS: Array[SpriteFrames] = [
	preload("res://assets/art/char_folk_4har_crop_v01.tres"),
	preload("res://assets/art/char_folk_4har_bunn_v01.tres"),
	preload("res://assets/art/char_folk_4har_tail_v01.tres"),
	preload("res://assets/art/char_folk_4har_long_v01.tres"),
	preload("res://assets/art/char_folk_4har_crop_v02.tres"),
	preload("res://assets/art/char_folk_4har_long_v02.tres"),
]
## Every other villager goes bareheaded.
const HATS: Array[SpriteFrames] = [
	preload("res://assets/art/char_folk_5hat_strw_v01.tres"),
	null,
	preload("res://assets/art/char_folk_5hat_kerc_v01.tres"),
	null,
	preload("res://assets/art/char_folk_5hat_kerc_v02.tres"),
	null,
]

## How many villagers.
@export var count := 40
## The places they stroll near, handed out in turn.
@export var places: Array[StringName] = [&"Well", &"BakerFront", &"FruitFront", &"ClothStall",
		&"BakerHome"]

@onready var _map: Map = $Map


func _ready() -> void:
	_map.show_hour(12.0)
	for i in count:
		var entry := ScheduleEntry.new()
		entry.hour = 0.0
		entry.place = places[i % places.size()]
		entry.activity = "wander"
		var villager := VILLAGER.instantiate() as Villager
		# Each needs a name of their own: it seeds where they stroll.
		villager.name = "Crowd%d" % (i + 1)
		villager.schedule = Schedule.new()
		villager.schedule.entries = [entry]
		villager.body = BODIES[i % BODIES.size()]
		villager.outfit = OUTFITS[i % OUTFITS.size()]
		villager.hair = HAIRS[i % HAIRS.size()]
		villager.hat = HATS[i % HATS.size()]
		add_child(villager)
