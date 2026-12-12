# SPDX-License-Identifier: MIT
extends Node2D
## The game scene: the arena, the fighter, the HUD, and the waves of turrets
## that rise in it. Clearing a wave saves the run; clearing the last wins.
## If the controller in use is unplugged, the game pauses.

const TURRET := preload("res://scenes/turret.tscn")
const EFFECT := preload("res://scenes/effect.tscn")

## The waves, in the order they are played.
@export var waves: Array[WaveData] = []

# The turrets of the wave being played, wrecks included, and how many of
# them still stand.
var _turrets: Array[Turret] = []
var _standing := 0
# The warning rings on the hatches where turrets are about to rise.
var _rings: Array[Effect] = []

@onready var _actors: Node2D = $Field/Actors
@onready var _spawns: Node2D = $Field/Spawns
@onready var _fighter: Fighter = $Field/Actors/Fighter
@onready var _hud: Hud = $Hud
@onready var _end_screen: EndScreen = $EndScreen
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _spawn_timer: Timer = $SpawnTimer
@onready var _next_wave_timer: Timer = $NextWaveTimer
@onready var _spawn_sound: AudioStreamPlayer = $SpawnSound
@onready var _wave_clear_sound: AudioStreamPlayer = $WaveClearSound
@onready var _arena_clear_sound: AudioStreamPlayer = $ArenaClearSound


func _ready() -> void:
	# A run saved at the moment of a knock-out starts again at full health.
	if Game.health() <= 0:
		Game.set_health(Game.MAX_HEALTH)
	_fighter.health_changed.connect(_hud.set_health)
	_fighter.dodge_ready_changed.connect(_hud.set_dodge_ready)
	_fighter.knocked_out.connect(_on_fighter_knocked_out)
	_fighter.hurt.connect(_on_fighter_hurt)
	_fighter.deflected.connect(Rumble.deflect)
	Rumble.controller_lost.connect(_on_controller_lost)
	_end_screen.next_pressed.connect(_on_retry_pressed)
	_spawn_timer.timeout.connect(_raise_turrets)
	_next_wave_timer.timeout.connect(_start_wave)
	_start_wave()


# The wave being played. A save edited by hand, or made while the arena had
# more waves, may hold a number past the last one: then the last one plays.
func _current_wave() -> WaveData:
	return waves[clampi(Game.wave(), 1, waves.size()) - 1]


# Starts the run's wave: a ring blinks on each hatch a turret will rise
# from, and they rise when SpawnTimer runs out.
func _start_wave() -> void:
	for turret in _turrets:
		turret.queue_free()
	_turrets.clear()
	var wave := _current_wave()
	_hud.set_wave(Game.wave(), waves.size(), Game.best_wave())
	_hud.set_turrets(wave.turrets.size())
	for marker in wave.markers:
		var ring := EFFECT.instantiate() as Effect
		ring.position = _marker(marker).position
		ring.offset = Vector2(0, -3)
		_actors.add_child(ring)
		ring.start(&"spawn_ring")
		_rings.append(ring)
	_spawn_sound.play()
	_spawn_timer.start()


func _raise_turrets() -> void:
	for ring in _rings:
		ring.queue_free()
	_rings.clear()
	var wave := _current_wave()
	for i in wave.turrets.size():
		var turret := TURRET.instantiate() as Turret
		turret.data = wave.turrets[i]
		turret.position = _marker(wave.markers[i]).position
		turret.destroyed.connect(_on_turret_destroyed)
		_actors.add_child(turret)
		_turrets.append(turret)
	_standing = _turrets.size()


# The spawn marker with this name, a child of Spawns.
func _marker(marker: StringName) -> Marker2D:
	return _spawns.get_node(NodePath(marker)) as Marker2D


func _on_turret_destroyed() -> void:
	Rumble.turret_down()
	_standing -= 1
	_hud.set_turrets(_standing)
	if _standing == 0:
		_clear_wave()


# Records the wave, saves the run at once, and goes on: to the next wave,
# or after the last one to the win.
func _clear_wave() -> void:
	var cleared := Game.wave()
	Game.record_wave(cleared)
	_hud.set_health(Game.health())
	if cleared == waves.size():
		Game.record_win()
		Saves.save_run()
		_arena_clear_sound.play()
		_end_screen.open("Arena cleared", "You cleared all %d waves." % waves.size())
	else:
		Saves.save_run()
		_wave_clear_sound.play()
		_hud.show_banner("Wave %d clear" % cleared)
		_next_wave_timer.start()


# A hit that leaves health is a thump; the last one is longer and harder.
func _on_fighter_hurt() -> void:
	if Game.health() > 0:
		Rumble.hurt()
	else:
		Rumble.knocked_out()


# The player can't play on without noticing, so the game waits for them. If
# an end screen has already paused it, there is nothing to add.
func _on_controller_lost() -> void:
	if not get_tree().paused:
		_pause_menu.open("Controller disconnected")


func _on_fighter_knocked_out() -> void:
	_end_screen.open("Knocked out", "Wave %d" % Game.wave(), "Retry")


# The same wave again, at full health.
func _on_retry_pressed() -> void:
	Game.set_health(Game.MAX_HEALTH)
	get_tree().reload_current_scene()
