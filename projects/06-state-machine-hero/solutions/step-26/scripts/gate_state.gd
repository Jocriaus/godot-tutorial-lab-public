# SPDX-License-Identifier: MIT
class_name GateState
extends State
## A state of a gate: a State that knows its gate.

@onready var gate := owner as Gate
