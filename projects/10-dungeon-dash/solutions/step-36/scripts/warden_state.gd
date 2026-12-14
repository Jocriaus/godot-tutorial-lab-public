# SPDX-License-Identifier: MIT
class_name WardenState
extends State
## A state of the Warden. It reaches the Warden, the root of its scene, as
## `warden`.

@onready var warden := owner as Warden
