# SPDX-License-Identifier: MIT
class_name TrapPhase
extends Resource
## One state of a thorn trap, written as a row of data: what it is called,
## how long it lasts, whether the thorns hurt, and the animation it shows.

@export var name: StringName
## Seconds. Never 0: a row that takes no time would let the trap go round
## and round in a single frame, for ever.
@export_range(0.05, 10.0, 0.05, "suffix:s") var time := 0.5
@export var hurts := false
@export var animation: StringName
## Played as the row begins; leave it empty for a quiet row.
@export var sound: AudioStream
