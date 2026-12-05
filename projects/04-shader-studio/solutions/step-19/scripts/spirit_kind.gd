# SPDX-License-Identifier: MIT
class_name SpiritKind
extends Resource
## What one kind of spirit is like. Each kind is a .tres file in data/, made
## and edited in the Inspector.

## How a spirit behaves: it drifts round its home, circles the
## lantern-bearer and darts in, or hides until the lantern-bearer is near
## and then gives chase.
enum Behaviour { DRIFT, CIRCLE, HIDE }

## The spirit's animations.
@export var frames: SpriteFrames
## How many zaps it takes.
@export var zaps := 1
## How fast it moves, in pixels per second.
@export var speed := 10.0
@export var behaviour := Behaviour.DRIFT
