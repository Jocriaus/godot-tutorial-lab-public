# SPDX-License-Identifier: MIT
extends Node2D
## The park: the party board. A guest stands for each seat on that seat's
## space, as the seat's character in its colour. Turn by turn, each seat in
## order rolls the die, a person with their Action and a CPU after a moment,
## and its guest walks that many spaces round the board, the camera
## following it. When all four have gone, the next turn begins. When a seat
## changes hands, its guest takes the new device.

## The seat whose go it is rolled the die.
signal rolled

## The scene each seat's guest is made from.
const GUEST_SCENE := preload("res://scenes/guest.tscn")
## Where each seat's guest stands, from the middle of its space: the first
## two seats in front, the other two behind, so four on one space stand
## apart.
const STANDING: Array[Vector2] = [Vector2(-6, 4), Vector2(6, 4), Vector2(-6, -4), Vector2(6, -4)]
## Where the die shows, from the feet of the guest whose go it is: over its
## hat.
const DIE_ABOVE := Vector2(0, -44)
## The die's face 1 among the frames of props_small.png: the first of its
## second row. Faces 2 to 6 follow it.
const FACE_ONE := 8
## How long the die shows each face as it spins, in seconds.
const SPIN_TIME := 0.08
## How long a CPU watches the die spin before it rolls, in seconds.
const CPU_WAIT := 0.8
## How long the number rolled shows before the guest walks, and how long the
## guest stands on its new space before the next go, in seconds.
const PAUSE_TIME := 0.6
## How long a guest takes from one space to the next, in seconds: the 48 px
## at its walking speed.
const STEP_TIME := Board.SPACING / Guest.SPEED

@onready var _board: Board = $Board
@onready var _guests: Node2D = $Guests
@onready var _camera: GroupCamera = $Camera
@onready var _prompts: SeatPrompts = $SeatPrompts
@onready var _die: Sprite2D = $Die
@onready var _die_sound: AudioStreamPlayer = $Die/Sound
@onready var _step_sound: AudioStreamPlayer = $StepSound
@onready var _turn_number: Label = $Top/Screen/Turn/Lines/Number
@onready var _turn_who: Label = $Top/Screen/Turn/Lines/Who

# The guest whose go it is, or null between goes.
var _mover: Guest
# The seat waiting to roll, or -1. The die spins until it rolls.
var _waiting := -1
# How long a CPU waiting to roll has left to wait, in seconds.
var _cpu_wait := 0.0
# The face the spinning die shows, and how long it has shown it.
var _face := 1
var _spin := 0.0


func _ready() -> void:
	for n in Party.SEATS:
		var guest := GUEST_SCENE.instantiate() as Guest
		guest.name = "Guest%d" % (n + 1)
		guest.device = Party.device(n)
		guest.character = Cast.find(Party.character(n))
		guest.colour = Party.colour(n)
		guest.position = _board.position_of(Party.space(n)) + STANDING[n]
		_guests.add_child(guest)
		# The board moves the guests, so their own physics step, which would
		# walk them by their stick, is off.
		guest.set_physics_process(false)
		guest.pose(&"idle_down")
		_prompts.follow(n, guest)
	Party.device_changed.connect(_on_device_changed)
	var coins := 0
	for n in Party.SEATS:
		coins += Party.coins(n)
	print("Couch Party ready: slot %d, turn %d, %d seats, %d coins in all, parties won: %d" % [
			Saves.slot, Party.turn(), Party.SEATS, coins, Records.parties_won()])
	_play_turns()


# The die stays over the guest whose go it is, and spins while its seat
# waits to roll.
func _process(delta: float) -> void:
	if _mover == null:
		return
	_die.global_position = _mover.global_position + DIE_ABOVE
	if _waiting != -1:
		_spin += delta
		if _spin >= SPIN_TIME:
			_spin = 0.0
			_face = _face % 6 + 1
			_show_face(_face)


# The seat waiting to roll rolls: a person when they press Action, a CPU
# when its wait is over. Here in the physics step, where the guest's input
# counts presses, and so a pause holds it.
func _physics_process(delta: float) -> void:
	if _waiting == -1:
		return
	if Party.is_cpu(_waiting):
		_cpu_wait -= delta
		if _cpu_wait > 0.0:
			return
	elif not _mover.input.is_action_just_pressed(&"action"):
		return
	_waiting = -1
	rolled.emit()


# Plays the party's turns: each seat's go in seat order, then the next
# turn. The saved party says whose go it is, so a party carried on goes on
# from there.
func _play_turns() -> void:
	while true:
		if Party.mover() == Party.SEATS:
			Party.next_turn()
		await _go(Party.mover())


# Seat n's go: it rolls, and its guest walks that many spaces round the
# board, one at a time, with the camera following it. The waits are the
# park's tweens, so a pause holds them, and they go if the park does.
func _go(n: int) -> void:
	_mover = _guests.get_child(n) as Guest
	_camera.focus = _mover
	_turn_number.text = "Turn %d" % Party.turn()
	_turn_who.text = "P%d to roll" % (n + 1)
	_die.show()
	_waiting = n
	_cpu_wait = CPU_WAIT
	_prompts.ask(n)
	await rolled
	_prompts.done(n)
	var roll := Party.roll(n)
	_show_face(roll)
	_die_sound.play()
	_turn_who.text = "P%d rolled %d" % [n + 1, roll]
	await create_tween().tween_interval(PAUSE_TIME).finished
	var from := Party.space(n)
	# No way faces "", so the first step starts the walk.
	_mover.facing = ""
	var walk := create_tween()
	for i in roll:
		walk.tween_method(_walk.bind(n), _board.offset_of(from + i), _board.offset_of(from + i + 1), STEP_TIME)
		walk.tween_callback(_stepped.bind(roll - i - 1))
	await walk.finished
	# The seat's new space and the next seat's go reach the party together:
	# a save made before this plays the go again, the same roll from the
	# same space, and one made after it goes on with the next go.
	Party.move_to(n, _board.next(from, roll))
	Party.next_mover()
	_mover.facing = "down"
	_mover.pose(&"idle_down")
	await create_tween().tween_interval(PAUSE_TIME).finished
	_mover = null
	_camera.focus = null


# Puts seat n's guest a distance along the board, walking the way the path
# goes there: a new way, a new walk.
func _walk(offset: float, n: int) -> void:
	var at := _board.point_at(offset)
	_mover.position = at + STANDING[n]
	var facing := _facing_for(_board.point_at(offset + 1.0) - at)
	if facing != _mover.facing:
		_mover.facing = facing
		_mover.pose(StringName("walk_" + facing))


# The guest reached a space, with a number of spaces left to walk: the die
# counts them down, and goes at the last.
func _stepped(left: int) -> void:
	_step_sound.play()
	if left > 0:
		_show_face(left)
	else:
		_die.hide()


func _show_face(face: int) -> void:
	_die.frame = FACE_ONE + face - 1


func _on_device_changed(n: int) -> void:
	(_guests.get_child(n) as Guest).device = Party.device(n)
	_prompts.show_prompt(n)


# The facing nearest a direction, as a guest's walk is named.
static func _facing_for(direction: Vector2) -> String:
	if absf(direction.x) >= absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"
