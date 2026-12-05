# SPDX-License-Identifier: MIT
class_name TurretData
extends Resource
## What makes one kind of turret different from another. Each kind is a
## .tres file in data/ that a turret's Data points at.

## The kind's name: "red", "blue" or "green".
@export var kind := "red"
## Its animations: one of the arena_turret_<colour>.tres files.
@export var frames: SpriteFrames
## The knocked-back shots it takes to destroy it.
@export var hits := 3
## Seconds from one volley, or one beam, to the next.
@export var fire_every := 1.4
## A shot's speed, in pixels per second.
@export var shot_speed := 90.0
## The shots in a volley, and the angle between two neighbours, in degrees.
@export var volley := 1
@export var spread := 0.0
## True for a turret that fires a laser beam, not shots.
@export var laser := false
