# SPDX-License-Identifier: MIT
class_name PaintThePlaza
extends Minigame
## Paint the Plaza, a 2 vs 2: each guest paints the plaza tile under its
## feet in its team's colour, the colour of the team's seat placed higher.
## A tile the other team painted turns too. A shove that knocks a rival
## splashes paint round where it stood. Each seat's score is its team's
## tiles, and when the clock runs out the team with more wins.

## The plaza's atlas in the park TileSet.
const PLAZA_SOURCE := 5
## The atlas column of the first paint, red; the colours follow it in
## SeatColours' order, one column each.
const FIRST_PAINT := 2
## How far a splash reaches round the rival's tile, in tiles: 1 paints a
## square of 3 by 3.
const SPLASH := 1

## The plaza's tiles, every cell the scene painted with the plaza: the
## tiles a team can paint.
var cells: Array[Vector2i] = []
## Each team's colour, by team, as a number in SeatColours.
var paints: Array[int] = []

# The team whose paint is on each painted tile.
var _owners: Dictionary[Vector2i, int] = {}

@onready var _ground: TileMapLayer = $Ground
@onready var _splash: AnimatedSprite2D = $Splash
@onready var _paint_sound: AudioStreamPlayer = $PaintSound


func _ready() -> void:
	super()
	cells = _ground.get_used_cells_by_id(PLAZA_SOURCE)
	for team in 2:
		paints.append(Party.colour(_first_of(team)))
	for n in Party.SEATS:
		guests[n].knocked_back.connect(_on_knocked_back.bind(n))
	_splash.animation_finished.connect(_splash.hide)


func _physics_process(_delta: float) -> void:
	if not playing:
		return
	# A guest paints on its feet, not while it shoves or staggers, so a
	# rival knocked back across a splash leaves it the shover's colour.
	for n in Party.SEATS:
		if not guests[n].is_busy():
			paint(_ground.local_to_map(guests[n].position), teams[n])


## The team whose paint is on a cell: -1 if none is.
func owner_of(cell: Vector2i) -> int:
	if _owners.has(cell):
		return _owners[cell]
	return -1


## The middle of a cell, where a guest stands on it.
func centre_of(cell: Vector2i) -> Vector2:
	return _ground.map_to_local(cell)


## Paints a cell in a team's colour, if it is plaza and not that team's
## already: the team gains a tile, and the other team loses it if it was
## theirs.
func paint(cell: Vector2i, team: int) -> void:
	if not playing or _ground.get_cell_source_id(cell) != PLAZA_SOURCE:
		return
	var was := owner_of(cell)
	if was == team:
		return
	_ground.set_cell(cell, PLAZA_SOURCE, Vector2i(FIRST_PAINT + paints[team], 0))
	_owners[cell] = team
	_add_tiles(team, 1)
	if was != -1:
		_add_tiles(was, -1)


# Each seat's score is its team's tiles.
func _add_tiles(team: int, amount: int) -> void:
	for n in team_seats(team):
		add_score(n, amount)


# The team's seat placed higher, whose colour it paints in.
func _first_of(team: int) -> int:
	for n in Party.standings():
		if teams[n] == team:
			return n
	return 0


# Seat n's shove knocked another guest: a rival's tile and the tiles round
# it take seat n's team's paint, with a splash.
func _on_knocked_back(other: Guest, n: int) -> void:
	var team := teams[n]
	if not playing or teams[guests.find(other)] == team:
		return
	var middle := _ground.local_to_map(other.position)
	for y in range(-SPLASH, SPLASH + 1):
		for x in range(-SPLASH, SPLASH + 1):
			paint(middle + Vector2i(x, y), team)
	_splash.position = other.position
	_splash.material = SeatColours.material(paints[team])
	_splash.show()
	_splash.play(&"paint")
	_paint_sound.play()


func _new_brain() -> Brain:
	return PaintBrain.new()
