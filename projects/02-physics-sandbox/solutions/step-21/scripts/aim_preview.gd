# SPDX-License-Identifier: MIT
class_name AimPreview
extends Node3D
## A row of dots along the path a thrown ball will take, from the cup to the
## first thing in its way, and a ring where it hits. Its Top Level is on, so
## the dots stay put in the world while the cart moves.

## How many dots to draw. The last one, the ring, is where the ball hits.
const DOTS := 20
## The height of a ball's centre when it rests on the ground: its radius.
const LAND_HEIGHT := 0.25
## How many straight pieces the path is checked in, one ray each.
const RAY_STEPS := 40
## The collision layers the path stops at: 1, scenery, and 2, blocks. Balls
## lying in the yard (3) and the cart (4) don't block it.
const STOP_MASK := 0b0011

## The mesh each dot shows.
@export var dot_mesh: Mesh
## The mesh the last dot shows, a ring the ball drops into.
@export var ring_mesh: Mesh

var _dots: Array[MeshInstance3D] = []


func _ready() -> void:
	for i in DOTS:
		var dot := MeshInstance3D.new()
		dot.mesh = ring_mesh if i == DOTS - 1 else dot_mesh
		dot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(dot)
		_dots.append(dot)


## Places the dots along p(t) = p0 + v0 t + ½ g t², the path of a ball that
## leaves p0 at velocity v0 and falls with the project's gravity times its
## gravity scale, up to the ground or the first wall or block in the way.
func show_path(p0: Vector3, v0: Vector3, gravity_scale: float) -> void:
	var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
	var down: Vector3 = ProjectSettings.get_setting("physics/3d/default_gravity_vector")
	var g := down * gravity * gravity_scale
	var end := _time_to_land(p0.y, v0.y, -g.y)
	var normal := Vector3.UP
	# Check the path in short straight pieces, and end it at the first hit.
	var space := get_world_3d().direct_space_state
	var from := p0
	for i in range(1, RAY_STEPS + 1):
		var t := end * i / RAY_STEPS
		var to := p0 + v0 * t + 0.5 * g * t * t
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, STOP_MASK))
		if not hit.is_empty():
			# The time at the hit: this piece's start, plus how far along it.
			var along := from.distance_to(hit.position) / from.distance_to(to)
			end = end * (i - 1 + along) / RAY_STEPS
			normal = hit.normal
			break
		from = to
	for i in DOTS:
		var t := end * (i + 1) / DOTS
		_dots[i].position = p0 + v0 * t + 0.5 * g * t * t
	# The ring lies flat on what the ball hits: on the grass, or against a wall.
	_dots[-1].basis = Basis(Quaternion(Vector3.UP, normal))


# When the ball comes back down to LAND_HEIGHT: the later t that solves
# y0 + vy t - ½ g t² = LAND_HEIGHT.
func _time_to_land(y0: float, vy: float, g: float) -> float:
	return (vy + sqrt(vy * vy + 2.0 * g * (y0 - LAND_HEIGHT))) / g
