# SPDX-License-Identifier: MIT
class_name CannonCove
extends Minigame
## Cannon Cove, one against three. The seat alone stands by the cannon on
## the cliff: its stick moves the sight over the beach, and Action fires
## where the sight is. The shot flies for under half a second, a white ring
## and its shadow growing on the sand where it will land, and the cannon
## loads again. Every guest
## on the beach whose feet are inside the blast is knocked back, and the
## cannon scores a hit. The other three walk and shove on the beach, as in
## every minigame, and dodge. Four hits and the cannon wins; if the beach
## lasts until the clock runs out, the beach wins.

## A shot is on its way, landing at `target`: CPUs on the beach run.
signal fired(target: Vector2)

## The hits the cannon needs to win.
const HITS := 4
## How long a shot flies and how long the cannon takes to load again, in
## seconds. A shot lands before the next can be fired, so one ball does.
const FLIGHT := 0.45
const RELOAD := 0.7
## How high a shot flies over its path, in pixels.
const ARC := 40.0
## How near where a shot lands a guest's feet must be to be hit, in pixels:
## the sight's radius.
const BLAST := 14.0
## How fast the sight moves with the stick pushed all the way, in pixels a
## second.
const SIGHT_SPEED := 120.0
## Where the sight may go: the sand, below the cliff and above the sea.
const BEACH := Rect2(16, 72, 288, 78)

## Where the shot in the air will land; it means nothing while none is.
var target := Vector2.ZERO
## True while a shot is in the air.
var in_flight := false

## The sight: where the next shot will land.
@onready var sight: Sight = $Sight
@onready var _gunner: Marker2D = $Gunner
@onready var _muzzle: Marker2D = $Muzzle
@onready var _landing: Sight = $Landing
@onready var _ball: Sprite2D = $Ball
@onready var _mark: Sprite2D = $Mark
@onready var _impact: AnimatedSprite2D = $Impact
@onready var _reload: Timer = $ReloadTimer
@onready var _cannon_sound: AudioStreamPlayer = $CannonSound
@onready var _bang_sound: AudioStreamPlayer = $BangSound

# Where the ball is drawn above its own position, on the ground.
var _ball_offset := 0.0


func _ready() -> void:
	super()
	var gunner := guests[solo]
	# The seat alone works the cannon: its guest stands still by it, and
	# its stick and Action are the sight's.
	gunner.position = _gunner.position
	gunner.set_physics_process(false)
	gunner.collision_layer = 0
	gunner.pose(&"idle_left")
	sight.colour = SeatColours.RAMPS[Party.colour(solo)][1]
	sight.radius = BLAST
	_landing.radius = BLAST
	_ball_offset = _ball.offset.y
	_impact.animation_finished.connect(_impact.hide)
	started.connect(_on_started)


func _physics_process(delta: float) -> void:
	if not playing:
		return
	var input := guests[solo].input
	var way := input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	sight.position = (sight.position + way * SIGHT_SPEED * delta).clamp(BEACH.position, BEACH.end)
	if input.is_action_just_pressed(&"action") and _reload.is_stopped():
		fire()


## Fires a shot at the sight, if the cannon is loaded: its shadow shows
## where it will land, and the ball flies there in an arc.
func fire() -> void:
	if not playing or not _reload.is_stopped():
		return
	_reload.start(RELOAD)
	_cannon_sound.play()
	guests[solo].pose(&"shove_left")
	target = sight.position
	in_flight = true
	_landing.position = target
	_landing.show()
	_mark.position = target
	_mark.show()
	_ball.show()
	var flight := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	flight.tween_method(_fly, 0.0, 1.0, FLIGHT)
	flight.tween_callback(_land)
	fired.emit(target)


# The ball part of the way along its flight, t from 0 to 1: along the ground
# from the muzzle to the target, and up by a parabola, highest halfway.
func _fly(t: float) -> void:
	_ball.position = _muzzle.position.lerp(target, t)
	_ball.offset.y = _ball_offset - ARC * 4.0 * t * (1.0 - t)
	_mark.scale = Vector2.ONE * lerpf(1.0, 2.0, t)


# The shot lands with a bang, drawn over the guests: every beach guest in
# the blast is knocked away from it, and the cannon scores a hit for each.
func _land() -> void:
	in_flight = false
	_ball.hide()
	_landing.hide()
	_mark.hide()
	_impact.position = target
	_impact.show()
	_impact.play(&"bang")
	_bang_sound.play()
	guests[solo].pose(&"idle_left")
	if not playing:
		return
	for n in Party.SEATS:
		var away := guests[n].position - target
		if n != solo and away.length() <= BLAST:
			guests[n].knock(away.normalized() if away != Vector2.ZERO else Vector2.DOWN)
			add_score(solo)
	if scores[solo] >= HITS:
		end()


# The beach's corners show their coins: only the cannon scores.
func _on_started() -> void:
	sight.position = BEACH.get_center()
	sight.show()
	for n in Party.SEATS:
		if n != solo:
			_hud.show_points(n, -1)


# The cannon wins with its hits, and the beach when the clock runs out.
func _places() -> Array[int]:
	return side_places(0 if scores[solo] >= HITS else 1)


func _new_brain() -> Brain:
	return CoveBrain.new()
