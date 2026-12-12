# SPDX-License-Identifier: MIT
class_name Farmer
extends CharacterBody2D
## The farmer, seen from above. They walk in any direction and face the way
## they last walked, in one of four facings, and use a tool on the tile in
## front of them.

## Emitted when a tool's animation has played, with the tool and the point
## on the map it was used on: the middle of the tile in front.
signal tool_used(tool: String, at: Vector2)
## Emitted when the farmer takes another tool in hand.
signal tool_changed(tool: String)
## Emitted when interact is pressed, with the point in front of the farmer.
## It isn't marked handled: a Reach the farmer stands in gets it too.
signal interacted(at: Vector2)
## Emitted when an ability starts, and when it wears off.
signal ability_started(ability: String)
signal ability_ended(ability: String)

## Walking speed, in pixels a second.
const SPEED := 64.0
## The tools, in the order next_tool steps through them. Seeds are tools too.
const TOOLS: Array[String] = ["hoe", "can", "seeds_turnip", "seeds_bean", "seeds_pumpkin"]
## The animation row each kind of tool plays.
const ACTIONS := {"hoe": "tilling", "can": "watering", "seeds": "seeding"}
## The Tool layer's pictures for each kind of tool: one sheet per tool, on
## the same grid as the body.
const TOOL_FRAMES := {
	"hoe": preload("res://assets/art/char_farm_6tla_till_v01.tres"),
	"can": preload("res://assets/art/char_farm_6tla_wcan_v01.tres"),
	"seeds": preload("res://assets/art/char_farm_6tla_seed_v01.tres"),
}
## How long each tool and ability must rest after it is used, in seconds,
## counted from the moment it is used. Seeds have no cooldown.
const COOLDOWNS := {"hoe": 0.8, "can": 1.2, "sprint": 6.0, "keen_eye": 40.0}
## The abilities, each with how long it lasts once used, in seconds.
const ABILITIES := {"sprint": 1.5, "keen_eye": 8.0}
## How many times faster a sprint is than a walk.
const SPRINT_FACTOR := 2.0
## Where a tool works, from the farmer's feet, for each facing: the middle of
## the tile in front of them.
const FRONT := {"down": Vector2(0, 8), "up": Vector2(0, -14), "right": Vector2(12, -3), "left": Vector2(-12, -3)}

## Which way they face: "down", "up", "right" or "left", as the animations
## are named.
var facing := "down"
## The tool in hand.
var tool := "hoe"
## True while a tool's animation plays: the farmer stands still.
var busy := false
## Each tool's Cooldown, by tool: made from COOLDOWNS when the farmer is
## ready, and counted down in _physics_process().
var cooldowns: Dictionary[String, Cooldown] = {}
## Each ability's time left to last, by ability: a Cooldown too, counted
## down the same way, and over when it is ready.
var lasting: Dictionary[String, Cooldown] = {}

@onready var _layers: Array[AnimatedSprite2D] = [$Doll/Body, $Doll/Smock, $Doll/Hair, $Doll/Hat, $Doll/Tool]
@onready var _camera: Camera2D = $Camera
@onready var _tool_layer: AnimatedSprite2D = $Doll/Tool
@onready var _sounds := {"sprint": $SprintSound, "keen_eye": $KeenSound}
@onready var _denied_sound: AudioStreamPlayer = $DeniedSound


func _ready() -> void:
	for each_tool: String in COOLDOWNS:
		cooldowns[each_tool] = Cooldown.new(COOLDOWNS[each_tool])
	for ability: String in ABILITIES:
		lasting[ability] = Cooldown.new(ABILITIES[ability])
		# A lasting time that runs out is the ability wearing off.
		lasting[ability].ready.connect(ability_ended.emit.bind(ability))


func _physics_process(delta: float) -> void:
	# The cooldowns run while the farmer does: before the busy return, so
	# they count down during a swing too, and not at all while paused.
	for cooldown: Cooldown in cooldowns.values():
		cooldown.tick(delta)
	for time: Cooldown in lasting.values():
		time.tick(delta)
	if busy:
		return
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = direction * SPEED * (SPRINT_FACTOR if is_active("sprint") else 1.0)
	move_and_slide()
	if direction != Vector2.ZERO:
		facing = _facing_for(direction)
		_play("walk_" + facing)
	else:
		_play("idle_" + facing)


func _unhandled_input(event: InputEvent) -> void:
	# Not while a tool is in use, nor while the farm holds them still.
	if busy or not is_physics_processing():
		return
	if event.is_action_pressed(&"use_tool"):
		get_viewport().set_input_as_handled()
		use_tool()
	elif event.is_action_pressed(&"interact"):
		interacted.emit(front())
	elif event.is_action_pressed(&"sprint"):
		get_viewport().set_input_as_handled()
		use_ability("sprint")
	elif event.is_action_pressed(&"keen_eye"):
		get_viewport().set_input_as_handled()
		use_ability("keen_eye")
	elif event.is_action_pressed(&"next_tool"):
		get_viewport().set_input_as_handled()
		set_tool(TOOLS[(TOOLS.find(tool) + 1) % TOOLS.size()])
	elif event.is_action_pressed(&"previous_tool"):
		get_viewport().set_input_as_handled()
		# posmod keeps -1 at the end of the list, where % would give -1.
		set_tool(TOOLS[posmod(TOOLS.find(tool) - 1, TOOLS.size())])


## Takes a tool in hand: the Tool layer shows it, and the tool bar is told.
func set_tool(new_tool: String) -> void:
	tool = new_tool
	var animation := _tool_layer.animation
	_tool_layer.sprite_frames = TOOL_FRAMES[kind_of(tool)]
	# A new SpriteFrames starts again from its default animation: play the
	# one the other layers are on.
	_tool_layer.play(animation)
	tool_changed.emit(tool)


## The kind of a tool: "hoe", "can" or, for any seeds, "seeds".
static func kind_of(a_tool: String) -> String:
	return "seeds" if a_tool.begins_with("seeds_") else a_tool


## Plays the tool's animation on the spot, then says the tool was used. A
## tool still cooling down does nothing; one that is ready starts its
## cooldown now, with the swing.
func use_tool() -> void:
	var cooldown: Cooldown = cooldowns.get(tool)
	if cooldown != null:
		if not cooldown.is_ready():
			_denied_sound.play()
			return
		cooldown.start()
	busy = true
	_play(ACTIONS[kind_of(tool)] + "_" + facing)
	# await stops this function here and lets the game run on; it carries
	# on when the body layer has played the row to its end: 480 ms for the
	# hoe, 1120 for the can, 600 for seeds. The rows don't loop, so they end.
	await _layers[0].animation_finished
	busy = false
	tool_used.emit(tool, front())
	_play("idle_" + facing)


## Starts an ability, and its cooldown with it: Sprint doubles the walking
## speed for 1.5 s, and Keen Eye shows what is near for 8 s. One still
## cooling down only buzzes.
func use_ability(ability: String) -> void:
	if not cooldowns[ability].is_ready():
		_denied_sound.play()
		return
	cooldowns[ability].start()
	lasting[ability].start()
	(_sounds[ability] as AudioStreamPlayer).play()
	ability_started.emit(ability)


## True while an ability lasts.
func is_active(ability: String) -> bool:
	return not lasting[ability].is_ready()


## Bends to pick something up, standing still until the row has played.
func pick_up() -> void:
	busy = true
	_play("pickup_" + facing)
	await _layers[0].animation_finished
	busy = false
	_play("idle_" + facing)


## The middle of the tile in front of the farmer, on the map.
func front() -> Vector2:
	return position + (FRONT[facing] as Vector2)


## Puts the farmer somewhere at once, facing a way. The camera jumps there
## too, instead of gliding across the map from where they were.
func place(at: Vector2, face: String) -> void:
	position = at
	facing = face
	# A row still playing, such as watering when the night comes, plays out:
	# idle in its place would cut it short, and a row cut short never sends
	# animation_finished, so the farmer would stay busy for good.
	if not busy:
		_play("idle_" + facing)
	_camera.reset_smoothing()


## Keeps the camera inside a map of this size, in pixels.
func set_limits(map_size: Vector2i) -> void:
	_camera.limit_right = map_size.x
	_camera.limit_bottom = map_size.y


# The facing nearest a direction. Across wins a tie, so a diagonal faces the
# side.
func _facing_for(direction: Vector2) -> String:
	if absf(direction.x) >= absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"


# Plays one animation on every layer. Each starts it on the same frame, so the
# five pictures stay together.
func _play(animation: String) -> void:
	for layer in _layers:
		layer.play(animation)
