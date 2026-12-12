# SPDX-License-Identifier: MIT
extends Node2D
## A lamp post: its flame burns while its light is on.


# Connected in the Node dock: the Light's switched. The Light first says
# whether it is on in its own _ready, which runs before the lamp's, so this
# finds the Sprite by its path rather than an @onready variable that isn't
# set yet.
func _on_light_switched(on: bool) -> void:
	($Sprite as AnimatedSprite2D).play(&"lit" if on else &"unlit")
