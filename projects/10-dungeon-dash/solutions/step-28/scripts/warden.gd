# SPDX-License-Identifier: MIT
class_name Warden
extends Foe
## The Warden, the stone guardian of the Ember Vault's arena, and the run's
## last foe. Its Machine walks it at the nearest hero and picks an attack by
## its phase: the slam alone at first, then the sweep too, and the summon
## as well in its last third. After each slam it staggers, and hits then do
## double. It tells the bus when it wakes and each time it is hurt, for the
## boss bar and the music. What every foe does is in Foe.

const FLASH_SHADER := preload("res://shaders/sprite_flash.gdshader")
const SHOCKWAVE := preload("res://scenes/shockwave.tscn")
const BLOB := preload("res://scenes/blob.tscn")
## Its name on the boss bar.
const NAME := "The Warden"
## Full health: the hits it takes to fall.
const MOST_HEALTH := 24
## Phase 2 starts at this much health left, and phase 3 at this.
const PHASE_2 := 16
const PHASE_3 := 8
## The attacks each phase takes turns with, by the names of their states,
## phase 1 first.
const ATTACKS: Array[Array] = [[&"Slam"], [&"Slam", &"Sweep"], [&"Slam", &"Sweep", &"Summon"]]
## The shockwaves' ways, in degrees either side of the way to the hero.
const WAVE_ANGLES: Array[float] = [-30.0, 0.0, 30.0]

## How fast it walks, in metres a second.
@export var walk_speed := 1.2
## How near a hero must come to wake it, and how near it walks before it
## attacks, in metres.
@export var sight := 5.0
@export var reach := 3.0

## True while it staggers: hits then do double.
var staggered := false

# How many attacks it has made, to take turns.
var _turn := 0
# The way it faces: "down" towards the camera, "up" away.
var _facing := "down"

@onready var _picture: AnimatedSprite3D = $Picture
@onready var _material := ShaderMaterial.new()
@onready var _sweep: Hitbox = $Sweep


func _ready() -> void:
	super()
	# The flash shader, as on the blob: a material of its own, which
	# _process() hands the frame's sheet.
	_material.shader = FLASH_SHADER
	_picture.material_override = _material


func _process(_delta: float) -> void:
	_material.set_shader_parameter(&"sprite_texture",
			_picture.sprite_frames.get_frame_texture(_picture.animation, _picture.frame))


## Its phase, 1 to 3, by how much health it has left.
func phase() -> int:
	if health > PHASE_2:
		return 1
	if health > PHASE_3:
		return 2
	return 3


## The next attack, by the name of its state: the phase's attacks in turn.
func next_attack() -> StringName:
	var attacks: Array = ATTACKS[phase() - 1]
	var attack: StringName = attacks[_turn % attacks.size()]
	_turn += 1
	return attack


## Turns towards the camera or away, as the sheet has it; the Sweep turns
## to the way itself.
func face(way: Vector3) -> void:
	if absf(way.z) > 0.01:
		_facing = "up" if way.z < 0.0 else "down"
	_sweep.rotation.y = atan2(way.x, way.z)


func flash(amount: float) -> void:
	_material.set_shader_parameter(&"flash", amount)


## Shows an action the way it faces, from its first frame, and returns how
## long it takes, in seconds.
func show_action(action: String) -> float:
	var animation := StringName("%s_%s" % [action, _facing])
	_picture.play(animation)
	_picture.set_frame_and_progress(0, 0.0)
	var frames := _picture.sprite_frames
	var total := 0.0
	for i in frames.get_frame_count(animation):
		total += frames.get_frame_duration(animation, i)
	return total / frames.get_animation_speed(animation)


## Keeps an action going the way it faces now; a turn changes the picture
## without starting the action again.
func keep_action(action: String) -> void:
	_picture.play(StringName("%s_%s" % [action, _facing]))


## Sends shockwaves along the floor from where its fists land, towards
## `way` and either side of it.
func slam(way: Vector3) -> void:
	for angle in WAVE_ANGLES:
		var wave := SHOCKWAVE.instantiate() as Shockwave
		wave.direction = way.rotated(Vector3.UP, deg_to_rad(angle))
		wave.position = position + way
		add_sibling(wave)


## Strikes every hero in the Sweep's arc now, and says how many it hit.
func sweep() -> int:
	return _sweep.strike()


## Calls two blobs to its aid, one on each side.
func summon() -> void:
	for side: float in [-1.0, 1.0]:
		var blob := BLOB.instantiate() as Node3D
		blob.position = position + Vector3(side * 2.0, 0.0, 1.0)
		add_sibling(blob)


# A hit takes 1 health, 2 while it staggers. No hit throws it back or stops
# what it is doing: it has no Hurt state. Its last hit sends it to Fall.
func _on_hit(damage: int, _from: Vector3) -> void:
	if health <= 0:
		return
	health = maxi(health - damage * (2 if staggered else 1), 0)
	create_tween().tween_method(flash, 1.0, 0.0, FLASH_TIME)
	Events.boss_hurt.emit(health, MOST_HEALTH)
	if health == 0:
		_machine.transition_to(&"Fall")
