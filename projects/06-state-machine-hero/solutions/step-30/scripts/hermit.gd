# SPDX-License-Identifier: MIT
class_name Hermit
extends CharacterBody2D
## An old hermit of the forest. He sits and wanders near his home. Noticing
## the hero, talking to them and fleeing from thornbacks are pushed on top
## of that, on his machine's stack, so when they end he goes back to what
## he was doing. This script holds what his states share.

const GRAVITY := 700.0
const HEAL_SOUND := preload("res://assets/audio/sfx_heal.wav")
## His last line, when the hero is hurt and he hasn't healed them yet.
const HEAL_LINE := "You're hurt. Hold still... There, good as new."

## What he tells the hero, a bubble each.
@export var hints: PackedStringArray = [
	"Thorns up, swords bounce. Let it charge a wall, then strike!",
	"Don't stand about on the log over the pit.",
]
## How far from home he wanders, either way, in pixels.
@export var wander_range := 16.0

## Where he lives: where the level put him.
var home := Vector2.ZERO
## 1 when he faces right, -1 left.
var facing := 1
## Whom he talks to: the hero, once they have come near.
var hero: Node2D

# The hero has come near and he hasn't greeted them yet. He does as soon as
# nothing is on his stack: at once if he is sitting or wandering, after the
# flight if a thornback had him running.
var _to_greet := false

@onready var bubble: SpeechBubble = $Bubble
## What to press to talk to him, shown over his head while he waits for it.
@onready var talk_prompt: PromptHint = $TalkPrompt
@onready var _machine: StateMachine = $Machine
@onready var _doll: Node2D = $Doll
@onready var _ledge: RayCast2D = $Doll/Ledge
@onready var _animator: AnimationPlayer = $Animator
@onready var _near: Area2D = $Near
@onready var _danger: Area2D = $Danger
@onready var _effect: AnimatedSprite2D = $Effect
@onready var _sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	home = global_position
	_near.body_entered.connect(_on_near_body_entered)
	_near.body_exited.connect(_on_near_body_exited)
	_danger.body_entered.connect(_on_danger_body_entered)
	_effect.animation_finished.connect(_effect.hide)


func _physics_process(delta: float) -> void:
	if _to_greet and _machine.stack.is_empty():
		_to_greet = false
		_machine.push_state(&"Notice")
	_machine.physics_update(delta)
	velocity.y += GRAVITY * delta
	move_and_slide()


## Walks the way he faces at `speed` pixels per second; 0 stands still.
func walk(speed: float) -> void:
	velocity.x = facing * speed


## Turns to face the point `x` along the ground.
func face(x: float) -> void:
	if x != global_position.x:
		facing = 1 if x > global_position.x else -1
	_doll.scale.x = facing


## A wall ahead, or the ground ending.
func blocked() -> bool:
	return is_on_wall() or (is_on_floor() and not _ledge.is_colliding())


func away_from_home() -> bool:
	return absf(global_position.x - home.x) > wander_range


## The nearest thornback inside his Danger circle, or null.
func nearest_thornback() -> Node2D:
	var nearest: Node2D = null
	for body in _danger.get_overlapping_bodies():
		if body is Thornback and (nearest == null
				or global_position.distance_to(body.global_position)
				< global_position.distance_to(nearest.global_position)):
			nearest = body
	return nearest


func hero_distance() -> float:
	return INF if hero == null else global_position.distance_to(hero.global_position)


## The lines of one talk: his hints, and the heal if the hero is hurt and
## he still has it to give.
func talk_lines() -> PackedStringArray:
	var lines := hints.duplicate()
	if Game.health() < Game.MAX_HEALTH and not Game.healed():
		lines.append(HEAL_LINE)
	return lines


## Heals the hero to full, once a run; after that it does nothing.
func heal() -> void:
	if Game.healed():
		return
	Game.set_health(Game.MAX_HEALTH)
	Game.use_heal()
	_sound.stream = HEAL_SOUND
	_sound.play()
	_effect.global_position = hero.global_position + Vector2(0, -14)
	_effect.show()
	_effect.play(&"heal")


func play(animation_name: StringName) -> void:
	_animator.clear_queue()
	_animator.play(animation_name)


## Plays `first` once, then `then`.
func play_then(first: StringName, then: StringName) -> void:
	play(first)
	_animator.queue(then)


## The animation playing now.
func animation() -> StringName:
	return _animator.current_animation


func _on_near_body_entered(body: Node2D) -> void:
	if body is Hero:
		hero = body
		_to_greet = true


# Gone before he could greet them: no greeting. Back again: a new one.
func _on_near_body_exited(body: Node2D) -> void:
	if body is Hero:
		_to_greet = false


func _on_danger_body_entered(body: Node2D) -> void:
	if body is Thornback and _machine.state.name != &"Flee":
		_machine.push_state(&"Flee")
