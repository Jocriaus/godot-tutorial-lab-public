# SPDX-License-Identifier: MIT
class_name BatState
extends State
## A state of the cave bat. It reaches the bat, the root of its scene, as
## `bat`.

@onready var bat := owner as Bat
