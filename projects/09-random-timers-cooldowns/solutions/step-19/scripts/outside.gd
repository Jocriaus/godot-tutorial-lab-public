# SPDX-License-Identifier: MIT
extends Map
## The outside: the farm, the wood and the village. The week's seed deals the
## places into the lots, the same way every time for one seed, and a dirt
## path is painted from each door down to the lane or the street. Only the
## seed is saved: Continue deals the same layout again.

## How many of the farm's lots, the first ones, lie beside the lane. The
## farmhouse always gets one of them.
const LANE_LOTS := 4
## The places dealt into the farm's lots, the farmhouse first, and into the
## village's, by their names in Places.
const FARM_PLACES: Array[StringName] = [&"Farmhouse", &"Field", &"HenHouse", &"Well", &"Pond", &"ForecastBoard"]
const VILLAGE_PLACES: Array[StringName] = [&"Church", &"NeighbourHouse", &"Stall"]
## The TileSet's path terrain: terrain set 0, terrain 0.
const PATH_SET := 0
const PATH := 0
## The longest path from a door to the lane, in cells.
const LONGEST_PATH := 8

@onready var _ground: TileMapLayer = $Ground
@onready var _places: Node2D = $Places
@onready var _farm_lots: Node2D = $FarmLots
@onready var _village_lots: Node2D = $VillageLots


func _ready() -> void:
	# A week without a seed (this scene run on its own with F6, or a test)
	# keeps the places where you put them by hand.
	if Game.seed_text() != "":
		var rng := Game.rng_for(0, "layout")
		_deal(FARM_PLACES, _farm_lots, LANE_LOTS, rng)
		_deal(VILLAGE_PLACES, _village_lots, 0, rng)
	for found: Door in find_children("*", "Door", true, false):
		_paint_path(found)
	# Map's _ready finds the doors and reaches, wherever they now stand.
	super()


## Which lot each place gets, by number: one lot each out of lot_count,
## never two the same. With first_lots above 0, the first place gets one
## of the first first_lots lots, and the others share what is left.
static func deal(place_count: int, lot_count: int, first_lots: int, rng: RandomNumberGenerator) -> Array[int]:
	var left: Array[int] = []
	left.assign(range(lot_count))
	var picked: Array[int] = []
	if first_lots > 0:
		var first := rng.randi_range(0, first_lots - 1)
		picked.append(first)
		left.erase(first)
	Game.shuffle(left, rng)
	for lot in left:
		if picked.size() == place_count:
			break
		picked.append(lot)
	return picked


# Moves each place onto the lot dealt to it: the lot's marker stands where
# the place's top-left corner goes.
func _deal(places: Array[StringName], lots: Node2D, first_lots: int, rng: RandomNumberGenerator) -> void:
	var dealt := deal(places.size(), lots.get_child_count(), first_lots, rng)
	for i in places.size():
		var place := _places.get_node(NodePath(places[i])) as Node2D
		place.position = (lots.get_child(dealt[i]) as Node2D).position


# A path from the door's cell straight down until it meets a path, the lane
# or the street. set_cells_terrain_path chooses each cell's tile as the
# Line tool does, the cell it meets included, so the two join.
func _paint_path(start: Door) -> void:
	var cell := _ground.local_to_map(_ground.to_local(start.global_position))
	var cells: Array[Vector2i] = []
	while not _is_path(cell) and cells.size() < LONGEST_PATH:
		cells.append(cell)
		cell.y += 1
	cells.append(cell)
	_ground.set_cells_terrain_path(cells, PATH_SET, PATH)


func _is_path(cell: Vector2i) -> bool:
	var data := _ground.get_cell_tile_data(cell)
	return data != null and data.terrain_set == PATH_SET and data.terrain == PATH
