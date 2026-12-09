# SPDX-License-Identifier: MIT
class_name Torch
extends AnimatedSprite2D
## A torch on a wall. It burns once it is lit.


## Lights the torch.
func light() -> void:
	play(&"lit")
