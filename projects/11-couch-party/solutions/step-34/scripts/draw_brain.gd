# SPDX-License-Identifier: MIT
class_name DrawBrain
extends Brain
## Quick Draw's CPU: never presses before the bell. When it rings, the CPU
## draws a reaction time for the round and presses once it has passed:
## quicker at Normal than at Easy, and sometimes quicker than a person.

## A reaction time's least and most, in seconds, at each level, Easy and
## Normal. A person's is about 0.25 s.
const REACTION_MIN: Array[float] = [0.45, 0.25]
const REACTION_MAX: Array[float] = [0.8, 0.45]

var _game: QuickDraw
# Seconds until it presses, or less than 0 while it waits for the bell.
var _press_in := -1.0


func _init(game: QuickDraw) -> void:
	_game = game


func _ready() -> void:
	super()
	_game.rang.connect(_on_rang)


# In place of Brain's: a CPU here never walks, it only presses.
func _physics_process(delta: float) -> void:
	if guest.input.device != PlayerInput.NOBODY or _press_in < 0.0:
		return
	_press_in -= delta
	if _press_in <= 0.0:
		_press_in = -1.0
		guest.input.press(&"action")


func _on_rang() -> void:
	var level := Party.cpu_level()
	_press_in = rng.randf_range(REACTION_MIN[level], REACTION_MAX[level])
