# SPDX-License-Identifier: MIT
class_name Minigame
extends Node2D
## A minigame from start to end, the scene every minigame extends: a guest
## for each seat at its spot, the rules card until every person is ready,
## the countdown, the clock, then each seat's place, the coins it pays and
## the results, with any new record, and back to the scene it came from. While it plays, each
## seat's HUD corner shows its points. A minigame adds its own rule: it
## scores with add_score(), or ends early with end(). Opened with
## no party started, as when you run its scene on its own with F6, it
## starts one: key set A in seat 1, CPUs in the rest. Each seat has a brain
## from the minigame's _new_brain(), which plays it while a CPU holds it; the
## pause menu sets how well the CPUs play.

## Go!: the guests take their players' input and the clock runs.
signal started
## The minigame is over: every seat has its place and its coins.
signal ended

## The scene each seat's guest is made from.
const GUEST_SCENE := preload("res://scenes/guest.tscn")
## The coins each place pays: first, second, third and fourth. Seats that
## share a place each get its coins, unless they are on one side: see pay().
const PAY: Array[int] = [10, 5, 3, 0]
## How long each of 3, 2, 1 and Go! shows, in seconds.
const COUNT_TIME := 0.6

## The minigame this scene plays: its name, its rules and its time.
@export var data: MinigameData
## The scene to open after the results. Free Play sets its own.
@export_file("*.tscn") var return_scene := "res://scenes/park.tscn"
## The scene each seat's guest is made from: a scene inherited from the
## guest's, as Tower Hop's guest seen from the side. Empty makes the guest
## seen from above.
@export var guest_scene: PackedScene

## Each seat's guest, by seat.
var guests: Array[Guest] = []
## Each seat's score in this minigame, by seat: the most comes first.
var scores: Array[int] = [0, 0, 0, 0]
## Each seat's place from 1, by seat, once the minigame has ended.
var places: Array[int] = []
## The seat playing alone in a 1 vs 3: the leader, Party.leader(). -1 in
## the other kinds.
var solo := -1
## In a 2 vs 2, each seat's team, 0 or 1, by seat: the first and the fourth
## of Party.standings() are team 0, the second and the third team 1. Empty
## in the other kinds.
var teams: Array[int] = []
## True from Go! until the end.
var playing := false
## True for the minigame after a turn of the party board, which the park
## sets: its end moves the party on to the next turn. Free Play's, and one
## run on its own with F6, leave the party's turn as it is.
var after_turn := false

@onready var _spots: Node2D = $Spots
@onready var _guests: Node2D = $Guests
@onready var _hud: Hud = $Hud
@onready var _rules: RulesCard = $RulesCard
@onready var _countdown: CanvasLayer = $Countdown
@onready var _count: TextureRect = $Countdown/Center/Number
@onready var _tick_sound: AudioStreamPlayer = $Countdown/TickSound
@onready var _go_sound: AudioStreamPlayer = $Countdown/GoSound
@onready var _clock: Timer = $Clock
@onready var _time_left: Label = $Top/Screen/TimeLeft/Line/Seconds
@onready var _results: Results = $Results
@onready var _pause_menu: PauseMenu = $PauseMenu

# The pause menu's button for the CPUs' level.
var _cpu_button: Button


# Here, not in _ready(): a node enters the tree before its children, but is
# ready after them, and the HUD's corners read the seats in their _ready().
func _enter_tree() -> void:
	if Party.party_seed() == 0:
		Party.join(PlayerInput.KEYBOARD)
		Party.start()


func _ready() -> void:
	if data.kind == MinigameData.Kind.ONE_VS_THREE:
		solo = Party.leader()
	elif data.kind == MinigameData.Kind.TWO_VS_TWO:
		var order := Party.standings()
		teams = [0, 0, 0, 0]
		teams[order[1]] = 1
		teams[order[2]] = 1
	for n in Party.SEATS:
		var guest := (guest_scene if guest_scene != null else GUEST_SCENE).instantiate() as Guest
		guest.name = "Guest%d" % (n + 1)
		# Nobody moves a guest until Go!
		guest.device = PlayerInput.NOBODY
		guest.character = Cast.find(Party.character(n))
		guest.colour = Party.colour(n)
		guest.position = (_spots.get_child(n) as Node2D).position
		_guests.add_child(guest)
		guests.append(guest)
	for n in Party.SEATS:
		var brain := _new_brain()
		if brain != null:
			brain.name = "Brain%d" % (n + 1)
			brain.guest = guests[n]
			brain.minigame = self
			brain.seat = n
			brain.rng = Party.rng_for("%s:cpu%d" % [data.id, n])
			add_child(brain)
	_cpu_button = _pause_menu.add_button("")
	_cpu_button.name = "CpuLevel"
	_cpu_button.pressed.connect(_next_cpu_level)
	_show_cpu_level()
	Party.device_changed.connect(_on_device_changed)
	_clock.wait_time = data.time
	_clock.timeout.connect(end)
	_rules.all_ready.connect(_count_down)
	_results.done.connect(_leave)
	_time_left.text = str(ceili(data.time))
	_rules.open(data, solo, teams)


func _process(_delta: float) -> void:
	if playing:
		_time_left.text = str(ceili(_clock.time_left))


## Adds to seat n's score, while the minigame is playing.
func add_score(n: int, amount := 1) -> void:
	if playing:
		scores[n] += amount
		_hud.show_points(n, scores[n])


## Ends the minigame, when the time runs out or the rule says so: the guests
## stop, each seat gets its place and the coins it pays, a person's score
## above the minigame's best becomes its record, the achievements count it,
## and the results show.
func end() -> void:
	if not playing:
		return
	playing = false
	_time_left.text = str(ceili(_clock.time_left))
	_clock.stop()
	for guest in guests:
		guest.device = PlayerInput.NOBODY
	places = _places()
	var coins := pay(places, sides())
	for n in Party.SEATS:
		_hud.show_points(n, -1)
		Party.add_coins(n, coins[n])
	# The party moves on in the same moment as it is paid: a save made during
	# the minigame plays it again, and one made after goes on to the turn.
	if after_turn:
		Party.finish_minigame(data.id)
	var records := _records()
	_add_achievements()
	ended.emit()
	_results.open(places, coins, records)


## Each seat's place from 1, by seat, from scores: one more than the number
## of seats with a higher score, so seats with the same score share a
## place, and the next place is skipped: 1, 1, 3, 4.
static func places_from(seat_scores: Array[int]) -> Array[int]:
	var out: Array[int] = []
	for score in seat_scores:
		var place := 1
		for other in seat_scores:
			if other > score:
				place += 1
		out.append(place)
	return out


## Each seat's side, by seat. In a 1 vs 3 the seat alone is side 0 and
## the rest side 1; in a 2 vs 2 each team is a side; in a free-for-all
## each seat is a side of its own.
func sides() -> Array[int]:
	if not teams.is_empty():
		return teams.duplicate()
	var out: Array[int] = []
	for n in Party.SEATS:
		if solo == -1:
			out.append(n)
		else:
			out.append(0 if n == solo else 1)
	return out


## The seats of a team in a 2 vs 2, the first seat first.
func team_seats(team: int) -> Array[int]:
	var out: Array[int] = []
	for n in teams.size():
		if teams[n] == team:
			out.append(n)
	return out


## The places when one side wins: its seats share first place, and the
## rest share the place after them.
func side_places(winner: int) -> Array[int]:
	var seat_sides := sides()
	var out: Array[int] = []
	for n in Party.SEATS:
		out.append(1 if seat_sides[n] == winner else seat_sides.count(winner) + 1)
	return out


## The coins each seat gets, by seat, from its place. Seats of one side
## that share a place split the coins of the places they fill, rounded
## down: three in first fill first to third, 18 coins, 6 each. Seats of
## different sides that share a place each get its coins.
static func pay(seat_places: Array[int], seat_sides: Array[int]) -> Array[int]:
	var out: Array[int] = []
	for n in seat_places.size():
		var team := 0
		for m in seat_places.size():
			if seat_sides[m] == seat_sides[n] and seat_places[m] == seat_places[n]:
				team += 1
		var total := 0
		for place in range(seat_places[n] - 1, mini(seat_places[n] - 1 + team, PAY.size())):
			total += PAY[place]
		out.append(floori(float(total) / team))
	return out


# The places when the minigame ends. A minigame whose places don't come from
# a score, such as an order of falling out, gives its own.
func _places() -> Array[int]:
	return places_from(scores)


# The seats that set a new best score for this minigame: the person seats
# with the highest score a person got, if it beats the best kept in Records.
# A CPU's score never counts, and nor does a score of 0.
func _records() -> Array[int]:
	var top := 0
	for n in Party.SEATS:
		if not Party.is_cpu(n):
			top = maxi(top, scores[n])
	var out: Array[int] = []
	if top > 0 and Records.offer(data.id, top):
		for n in Party.SEATS:
			if not Party.is_cpu(n) and scores[n] == top:
				out.append(n)
	return out


# Counts the minigame for the achievements, if a person played it: one more
# played, for Ten Rounds, and if a person came first, a win in it, such as
# won_quick_draw for Quick Hands.
func _add_achievements() -> void:
	var person_first := false
	var person_played := false
	for n in Party.SEATS:
		if not Party.is_cpu(n):
			person_played = true
			person_first = person_first or places[n] == 1
	if person_played:
		Achievements.add(&"minigames_played")
	if person_first:
		Achievements.add(StringName("won_" + data.id))


# 3, 2 and 1 with a tick, then Go!: the guests move and the clock starts.
func _count_down() -> void:
	var count := create_tween()
	for frame in 4:
		count.tween_callback(_show_count.bind(frame))
		count.tween_interval(COUNT_TIME)
	count.tween_callback(_countdown.hide)


func _show_count(frame: int) -> void:
	(_count.texture as AtlasTexture).region = Rect2(frame * 64, 0, 64, 48)
	_countdown.show()
	if frame < 3:
		_tick_sound.play()
	else:
		_go_sound.play()
		_go()


func _go() -> void:
	playing = true
	for n in Party.SEATS:
		guests[n].device = Party.device(n)
		_hud.show_points(n, 0)
	_clock.start()
	started.emit()


# A seat that changes hands mid-minigame plays on with its new device: a
# CPU's brain takes over a seat with no device.
func _on_device_changed(n: int) -> void:
	if playing:
		guests[n].device = Party.device(n)
	_show_cpu_level()


## The brain a CPU plays this minigame with: each minigame gives its own.
## With none, its CPUs stand still.
func _new_brain() -> Brain:
	return null


func _next_cpu_level() -> void:
	var next := (Party.cpu_level() + 1) % Party.CPU_LEVEL_NAMES.size()
	Party.set_cpu_level(next as Party.CpuLevel)
	_show_cpu_level()


# The level on the pause menu's button, there while a CPU holds a seat.
func _show_cpu_level() -> void:
	_cpu_button.text = "CPUs: %s" % Party.CPU_LEVEL_NAMES[Party.cpu_level()]
	var cpus := false
	for n in Party.SEATS:
		cpus = cpus or Party.device(n) == PlayerInput.NOBODY
	_pause_menu.show_button(_cpu_button, cpus)


func _leave() -> void:
	get_tree().change_scene_to_file(return_scene)
