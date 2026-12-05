# SPDX-License-Identifier: MIT
class_name Turret
extends StaticBody2D
## A turret. Its Data says which kind it is. It rises through its hatch, then
## its head follows the fighter, and each time its timer runs out it fires
## at them, if a shot would get there: one shot, a spread of shots, or a
## sweeping laser beam.
## Knocked-back shots that reach its hurtbox damage it, and after enough of
## them it blows up and leaves a wreck.

## Emitted once, when the turret is destroyed.
signal destroyed

const SHOT := preload("res://scenes/shot.tscn")
const EFFECT := preload("res://scenes/effect.tscn")
## How far from the turret's middle a shot starts, in pixels.
const MUZZLE_DISTANCE := 8.0
## The base's frames in its "base" animation.
const BASE_INTACT := 0
const BASE_CRACKED := 1
const BASE_WRECK := 2
## The laser: seconds of thin warning line, seconds of beam, the angle the
## beam sweeps through in degrees, and how far it reaches in pixels.
const LASER_WARN_TIME := 0.8
const LASER_BEAM_TIME := 1.0
const LASER_SWEEP := 60.0
const LASER_REACH := 400.0
## How high above the ground the barrel is, in pixels: beams are drawn there.
const BARREL_HEIGHT := 11.0

## The kind of turret this is.
@export var data: TurretData

# The way the head points.
var _aim := Vector2.DOWN
# Hits left before the turret is destroyed.
var _hits_left := 0
# The laser: seconds of warning and of beam left, the angle the sweep starts
# from, and whether this beam has already hurt someone.
var _warn_left := 0.0
var _beam_left := 0.0
var _sweep_from := 0.0
var _beam_has_hit := false
# True while the turret is still coming up through its hatch.
var _rising := true

@onready var _base: AnimatedSprite2D = $Base
@onready var _head: AnimatedSprite2D = $Head
@onready var _flash: AnimatedSprite2D = $Flash
@onready var _muzzle: Marker2D = $Muzzle
@onready var _shape: CollisionShape2D = $Shape
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _sight: RayCast2D = $Sight
@onready var _fit: ShapeCast2D = $Fit
@onready var _laser: RayCast2D = $Laser
@onready var _warning: Line2D = $Warning
@onready var _beam: Line2D = $Beam
@onready var _fire_timer: Timer = $FireTimer
@onready var _shoot_sound: AudioStreamPlayer = $ShootSound
@onready var _hit_sound: AudioStreamPlayer = $HitSound
@onready var _down_sound: AudioStreamPlayer = $DownSound
@onready var _warn_sound: AudioStreamPlayer = $WarnSound
@onready var _laser_sound: AudioStreamPlayer = $LaserSound


func _ready() -> void:
	# Everything that differs between kinds comes from the data.
	for sprite: AnimatedSprite2D in [_base, _head, _flash]:
		sprite.sprite_frames = data.frames
	_hits_left = data.hits
	_fire_timer.wait_time = data.fire_every
	_fire_timer.timeout.connect(_on_fire_timer_timeout)
	_flash.animation_finished.connect(_flash.hide)
	_hurtbox.hit.connect(_on_hurtbox_hit)
	_rise()


func _physics_process(delta: float) -> void:
	if is_destroyed() or _rising:
		return
	if is_firing_laser():
		_run_laser(delta)
		return
	# The fighter is found by their group, not by a path into the arena.
	var fighter := get_tree().get_first_node_in_group(&"fighter") as Node2D
	if fighter != null:
		aim_at(fighter.global_position)


# Comes up through the hatch: the base plays "rise" with the head hidden,
# then the turret starts aiming and its timer starts counting.
func _rise() -> void:
	_head.hide()
	_base.play(&"rise")
	await _base.animation_finished
	_base.animation = &"base"
	_base.frame = BASE_INTACT
	_head.show()
	_rising = false
	_fire_timer.start()


## True once the turret has blown up.
func is_destroyed() -> bool:
	return _hits_left <= 0


## True from the laser's warning line until its beam ends.
func is_firing_laser() -> bool:
	return _warn_left > 0.0 or _beam_left > 0.0


## Turns the head towards a point.
func aim_at(point: Vector2) -> void:
	_point(global_position.direction_to(point))
	# Both casts reach from the turret to the point.
	_sight.target_position = to_local(point)
	_fit.target_position = to_local(point)


## True if no wall is on the straight line to the point the turret aims at.
## A line has no width, so this alone would let a shot clip a corner.
func can_see() -> bool:
	_sight.force_raycast_update()
	return not _sight.is_colliding()


## True if a shot, a circle 6 pixels across, would reach the point the
## turret aims at without touching a wall.
func shot_fits() -> bool:
	_fit.force_shapecast_update()
	return not _fit.is_colliding()


## Fires the way the head points: a volley of shots, or the laser.
func fire() -> void:
	if is_destroyed() or _rising:
		return
	if data.laser:
		_start_laser()
		return
	var shots := get_tree().get_first_node_in_group(&"shots")
	if shots == null:
		return
	for i in data.volley:
		# The volley fans out evenly either side of the aim.
		var angle := deg_to_rad(data.spread) * (i - (data.volley - 1) / 2.0)
		var shot := SHOT.instantiate() as Shot
		shot.speed = data.shot_speed
		shots.add_child(shot)
		shot.global_position = _muzzle.global_position
		shot.launch(_aim.rotated(angle))
	# The flash is drawn at the barrel's tip.
	_flash.position = Vector2(_aim.x * 11.0, _aim.y * 9.0 - BARREL_HEIGHT)
	_flash.show()
	_flash.play(&"flash")
	_shoot_sound.play()


# Points the head, and the muzzle with it, along a direction.
func _point(direction: Vector2) -> void:
	_aim = direction
	# Eight head frames, east first and then clockwise: one every 45 degrees.
	_head.frame = posmod(roundi(_aim.angle() / (TAU / 8.0)), 8)
	_muzzle.position = _aim * MUZZLE_DISTANCE


func _on_fire_timer_timeout() -> void:
	# A beam needs only a line of sight; a shot has to fit.
	var clear := can_see() if data.laser else shot_fits()
	if clear:
		fire()


# The laser sweeps across where the fighter is now, starting to one side.
func _start_laser() -> void:
	_sweep_from = _aim.angle() - deg_to_rad(LASER_SWEEP) / 2.0
	_warn_left = LASER_WARN_TIME
	_beam_has_hit = false
	_point(Vector2.from_angle(_sweep_from))
	_warn_sound.play()


# One physics frame of the laser: the thin warning line, then the beam.
func _run_laser(delta: float) -> void:
	if _warn_left > 0.0:
		_warn_left = maxf(_warn_left - delta, 0.0)
		_warning.show()
		_draw_line(_warning, _cast_laser())
		if _warn_left == 0.0:
			_warning.hide()
			_beam_left = LASER_BEAM_TIME
			_laser_sound.play()
		return
	_beam_left = maxf(_beam_left - delta, 0.0)
	var swept := 1.0 - _beam_left / LASER_BEAM_TIME
	_point(Vector2.from_angle(_sweep_from + deg_to_rad(LASER_SWEEP) * swept))
	_beam.show()
	_draw_line(_beam, _cast_laser())
	# The ray masks walls and player_hurt, so an area it finds is the
	# fighter's hurtbox. A ray finds an area even when its Monitorable is
	# off, so ask: a dodging fighter's hurtbox is off, and the beam passes.
	var hurtbox := _laser.get_collider() as Hurtbox
	if hurtbox != null and hurtbox.monitorable and not _beam_has_hit:
		hurtbox.take_hit(1)
		_beam_has_hit = true
	if _beam_left == 0.0:
		_beam.hide()


# Casts the laser's ray from the muzzle along the aim, and returns where it
# ends, in the turret's own coordinates: the first thing hit, or its reach.
func _cast_laser() -> Vector2:
	_laser.position = _muzzle.position
	_laser.target_position = _aim * LASER_REACH
	_laser.force_raycast_update()
	if _laser.is_colliding():
		return to_local(_laser.get_collision_point())
	return _laser.position + _laser.target_position


# Draws a line from the barrel's tip to a point on the ground, lifted to
# the barrel's height.
func _draw_line(line: Line2D, to: Vector2) -> void:
	var lift := Vector2(0, -BARREL_HEIGHT)
	line.points = PackedVector2Array([_muzzle.position + lift, to + lift])


func _on_hurtbox_hit(damage: int) -> void:
	if is_destroyed():
		return
	_hits_left -= damage
	if _hits_left > 0:
		_base.frame = BASE_CRACKED
		_hit_sound.play()
	else:
		_blow_up()


# Leaves a wreck that nothing collides with.
func _blow_up() -> void:
	_fire_timer.stop()
	_warn_left = 0.0
	_beam_left = 0.0
	_base.frame = BASE_WRECK
	for part: CanvasItem in [_head, _flash, _warning, _beam]:
		part.hide()
	# Shapes can't be switched off in the middle of a physics step.
	_shape.set_deferred(&"disabled", true)
	_hurtbox.set_deferred(&"monitorable", false)
	var blast := EFFECT.instantiate() as Effect
	blast.position = position
	get_parent().add_child(blast)
	blast.start(&"explosion")
	_down_sound.play()
	destroyed.emit()
