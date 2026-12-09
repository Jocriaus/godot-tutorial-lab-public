# SPDX-License-Identifier: MIT
class_name RoutePoint
extends Marker3D
## A point on a guard's patrol route: a child of the route's Node3D, in the
## order the guard walks them. Arriving here, the guard waits `wait` seconds
## facing the way the marker points (its −Z axis, forward), and looks round
## while it waits if `look_round` is on.

## How long the guard waits here, in seconds. 0 walks straight on.
@export_range(0.0, 30.0, 0.5, "suffix:s") var wait := 0.0
## Whether the guard looks left and right while it waits.
@export var look_round := false
