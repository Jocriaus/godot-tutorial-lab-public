# SPDX-License-Identifier: MIT
class_name TugBrain
extends Brain
## A CPU in Tug of War: it pulls on each beat of the song, as it hears it,
## but not quite on time: each press is early or late by up to a time drawn
## from its own generator, 0.1 s at Normal, so most count double, and
## 0.2 s at Easy, which also lets one beat in four go by.

## How early or late a CPU presses, at most, by level: Easy, Normal.
const SLOP: Array[float] = [0.2, 0.1]
## How likely a CPU is to let a beat go by, by level.
const MISS: Array[float] = [0.25, 0.0]

# The song time, as heard, of the CPU's next press.
var _press_at := INF
# The beat the next press is for.
var _beat := 0


func _physics_process(delta: float) -> void:
	var tug := minigame as TugOfWar
	if guest.input.device != PlayerInput.NOBODY or not tug.playing or tug.won:
		return
	# The song's time as the minigame will judge a press made now: a brain
	# thinks before the minigame's physics step, which adds the step to the
	# song's time before it reads the presses.
	var heard := tug.heard_time() + delta
	if _press_at == INF:
		_plan(maxi(ceili(heard / TugOfWar.BEAT), 0))
	if heard >= _press_at:
		guest.input.press(&"action")
		_plan(_beat + 1)


# Picks the beat to press for, from the one given, and when to press for it.
func _plan(beat: int) -> void:
	var level := Party.cpu_level()
	_beat = beat
	while rng.randf() < MISS[level]:
		_beat += 1
	_press_at = _beat * TugOfWar.BEAT + rng.randf_range(-SLOP[level], SLOP[level])
