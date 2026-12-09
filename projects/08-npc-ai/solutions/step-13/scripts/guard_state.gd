# SPDX-License-Identifier: MIT
class_name GuardState
extends State
## A state of a guard: a State that knows the guard's body, its owner.

@onready var guard := owner as Guard
