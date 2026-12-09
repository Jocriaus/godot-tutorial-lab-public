# SPDX-License-Identifier: MIT
class_name HeroState
extends State
## A state of the hero. It reaches the hero, the root of its scene, as
## `hero`, and names the animation the hero shows while it is current.

## The animation the hero's AnimationTree shows in this state: the name of
## a node in the tree. Parent states are never current, so they leave it
## empty.
@export var animation: StringName
## On: the animation starts at once, from its first frame, even when it is
## already playing. Off: the tree travels to it along its transitions, so a
## landing crouch plays before idle. Hurt, Stun and Dead cut in.
@export var cuts_in := false

@onready var hero := owner as Hero


## Asked when a hit from `from` reaches the hero in this state. A state
## that stops the hit, as Guard does from the front, deals with it and
## returns true, and the hero takes no harm.
func block(_from: Vector2) -> bool:
	return false


## Ends a state that ends by itself: falling in the air, and on the ground
## running or standing, as the stick says.
func finish() -> void:
	if not hero.is_on_floor():
		machine.transition_to(&"Fall")
	elif hero.direction() != 0.0:
		machine.transition_to(&"Run")
	else:
		machine.transition_to(&"Idle")
