# SPDX-License-Identifier: MIT
class_name ScheduleEntry
extends Resource
## One line of a villager's day: from `hour` on they are at `place`, doing
## `activity`, until the next entry's hour.

## When the entry starts, in hours from midnight: 7.5 is half past seven.
@export_range(0.0, 24.0, 0.25) var hour := 8.0
## The name of a Marker3D in the group places.
@export var place: StringName
## What the villager does there: work, chat, go home, in and out of sight,
## or wander, strolling round the place.
@export_enum("work", "chat", "home", "wander") var activity := "work"
