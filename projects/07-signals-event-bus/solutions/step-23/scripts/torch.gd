# SPDX-License-Identifier: MIT
class_name Torch
extends AnimatedSprite2D
## A torch on a wall. It burns once it is lit. Every torch is in the group
## torches, so a room lights all of its torches with one group call.


## Lights the torch.
func light() -> void:
	play(&"lit")
