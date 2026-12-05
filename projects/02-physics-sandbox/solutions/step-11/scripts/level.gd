# SPDX-License-Identifier: MIT
class_name Level
extends Node3D
## A level: its towers and targets are its children. It also says which
## balls the cart may throw in it.

## The balls the cart throws in this level, in the order next_ammo picks them.
@export var ammo: Array[PackedScene] = []
