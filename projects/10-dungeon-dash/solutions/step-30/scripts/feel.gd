# SPDX-License-Identifier: MIT
extends Node
## Game feel, for any scene to use: a hit-stop, which holds the whole game
## still for a moment so a blow lands hard, and a shake, which the camera
## listens for. An autoload, reached as Feel.

## Something asked for a shake of about this many texels, dying away.
signal shaken(texels: float)

# Hit-stops running now. Two can overlap; the game runs again once the last
# of them ends.
var _stops := 0


## Holds the game still for `seconds` of real time: the time scale goes to
## 0, so nothing moves, counts down or animates.
func hit_stop(seconds: float) -> void:
	_stops += 1
	Engine.time_scale = 0.0
	# A timer that ignores the time scale, or it would stand still too.
	await get_tree().create_timer(seconds, true, false, true).timeout
	_stops -= 1
	if _stops == 0:
		Engine.time_scale = 1.0


## Asks the camera for a shake of about `texels` pixels each way.
func shake(texels: float) -> void:
	shaken.emit(texels)
