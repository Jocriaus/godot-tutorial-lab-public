# SPDX-License-Identifier: MIT
class_name ThornbackState
extends State
## A state of the thornback: a State that knows its body, as HeroState
## knows the hero.

@onready var thornback := owner as Thornback


## Asked when the sword reaches the thornback in this state. True means
## the thorns turn it aside, which they do unless the state says not.
func block(_from: Vector2) -> bool:
	return true
