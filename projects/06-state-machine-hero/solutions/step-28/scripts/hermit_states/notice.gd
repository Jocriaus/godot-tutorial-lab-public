# SPDX-License-Identifier: MIT
extends HermitState
## Pushed when the hero comes near: a start at the sight of them, then he
## waits, with the talk prompt over his head, until the player presses talk.
## The hero walking off ends it, and he goes back to what he was doing.

const NOTICE_TIME := 0.4
## Further than this from him, and the hero has walked off, as in Talk.
const WALK_AWAY := 48.0


func enter(_previous: StringName) -> void:
	hermit.walk(0.0)
	hermit.face(hermit.hero.global_position.x)
	hermit.play_then(&"notice", &"idle")


func exit() -> void:
	hermit.talk_prompt.hide()


func physics_update(_delta: float) -> void:
	if hermit.hero_distance() > WALK_AWAY:
		machine.pop_state()
		return
	if machine.time_in_state < NOTICE_TIME:
		return
	# The player decides when to talk, so Notice has no Time Limit.
	hermit.talk_prompt.show()
	if Input.is_action_just_pressed(&"talk"):
		# Talk takes Notice's place on top of the stack.
		machine.transition_to(&"Talk")
