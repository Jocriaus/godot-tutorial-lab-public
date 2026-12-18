# SPDX-License-Identifier: MIT
class_name PumpBrain
extends Brain
## Balloon Pump's CPU: presses Action again and again, each press a gap
## after the last that it draws from its own generator: about 6.7 pumps a
## second at Normal and 4 at Easy. A person who presses faster wins.

## A gap between presses, least and most, in seconds, at each level, Easy
## and Normal.
const GAP_MIN: Array[float] = [0.2, 0.12]
const GAP_MAX: Array[float] = [0.3, 0.18]

var _press_in := 0.0


func _ready() -> void:
	super()
	_press_in = _gap()


# In place of Brain's: a CPU here never walks, it only presses.
func _physics_process(delta: float) -> void:
	if guest.input.device != PlayerInput.NOBODY or not minigame.playing:
		return
	_press_in -= delta
	if _press_in <= 0.0:
		# Added on, as Brain's thinking time is, so the gaps keep their
		# length on average.
		_press_in += _gap()
		guest.input.press(&"action")


func _gap() -> float:
	var level := Party.cpu_level()
	return rng.randf_range(GAP_MIN[level], GAP_MAX[level])
