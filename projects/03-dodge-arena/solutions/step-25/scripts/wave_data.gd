# SPDX-License-Identifier: MIT
class_name WaveData
extends Resource
## One wave: which kind of turret rises at which spawn marker. Each wave is
## a .tres file in data/, listed in order in the arena's Waves.

## The turrets' kinds.
@export var turrets: Array[TurretData] = []
## Where each one rises: the name of a Marker2D under the arena's Spawns.
## The first turret rises at the first marker, and so on.
@export var markers: Array[StringName] = []
