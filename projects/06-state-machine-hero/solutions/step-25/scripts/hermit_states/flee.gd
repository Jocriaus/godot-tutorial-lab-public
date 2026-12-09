# SPDX-License-Identifier: MIT
extends HermitState
## Pushed when a thornback comes near: away from it as fast as his legs go,
## until none has been near for two seconds. Then he goes back to whatever
## he was doing.

const SPEED := 60.0
const SAFE_TIME := 2.0

var _safe_for := 0.0


func enter(_previous: StringName) -> void:
	_safe_for = 0.0
	hermit.play(&"flee")


func exit() -> void:
	hermit.walk(0.0)


func physics_update(delta: float) -> void:
	var thornback := hermit.nearest_thornback()
	if thornback == null:
		# Catching his breath.
		hermit.walk(0.0)
		hermit.play(&"idle")
		_safe_for += delta
		if _safe_for >= SAFE_TIME:
			machine.pop_state()
		return
	_safe_for = 0.0
	# Away from it; with a wall or a drop that way, he cowers.
	hermit.face(2.0 * hermit.global_position.x - thornback.global_position.x)
	hermit.play(&"flee")
	hermit.walk(0.0 if hermit.blocked() else SPEED)
