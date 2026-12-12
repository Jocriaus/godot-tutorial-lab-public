# SPDX-License-Identifier: MIT
extends Map
## The outside: the farm, the wood and the village. The week's seed deals the
## places into the lots, the same way every time for one seed, and a dirt
## path is painted from each door down to the lane or the street. The seed
## grows the wood too, from noise, picks the season, whose sheets the tiles
## wear, and each morning the day's own stream puts forage in its
## clearings. Only the seed is saved, with what was picked up today:
## Continue builds the same farm, wood and forage again.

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
## The wood: every cell east of the stream. The lane comes in at the gate.
const WOOD := Rect2i(42, 0, 22, 48)
const WOOD_GATE := Vector2i(42, 16)
## The noise's frequency: lower makes bigger clumps and clearings. Cells
## where the noise is above TREE_LEVEL get a tree; it runs from -1 to 1.
const WOOD_FREQUENCY := 0.12
const TREE_LEVEL := 0.0
## The trees sheet's source in the TileSet, and its three trees: oak, pine
## and birch (the bush, stump, rock and log after them stay for decoration).
const TREE_SOURCE := 2
const TREE_KINDS := 3

## The TileSet's sheets that change with the season, by source ID: each is
## assets/art/tiles_<kind>_<season>.png, every season with the same layout.
const SEASON_SHEETS := {0: "ground", 1: "walls", 2: "trees"}
## The forage scene, one per item lying in the wood.
const FORAGE_SCENE := preload("res://scenes/forage.tscn")
## The chest scene, and how many spots in the wood chests can stand on.
const CHEST_SCENE := preload("res://scenes/chest.tscn")
const CHEST_SPOTS := 8

## The wood's cells the farmer can walk to, once the wood has grown: where
## the forage and the chests go. Empty in a week without a seed.
var clearings: Array[Vector2i] = []
## The week's chest spots: cells of the clearings, kept free of forage.
var chest_spots: Array[Vector2i] = []

@onready var _ground: TileMapLayer = $Ground
@onready var _decor: TileMapLayer = $Decor
@onready var _places: Node2D = $Places
@onready var _farm_lots: Node2D = $FarmLots
@onready var _village_lots: Node2D = $VillageLots
@onready var _forage: Node2D = $Forage
@onready var _chests: Node2D = $Chests


func _ready() -> void:
	_wear_season()
	# A week without a seed (this scene run on its own with F6, or a test)
	# keeps the places where you put them by hand.
	if Game.seed_text() != "":
		var rng := Game.rng_for(0, "layout")
		_deal(FARM_PLACES, _farm_lots, LANE_LOTS, rng)
		_deal(VILLAGE_PLACES, _village_lots, 0, rng)
		_plant_wood()
		_pick_chest_spots()
		_spread_forage()
		_place_chests()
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


## Grows a wood from a seed, in an area: a tree wherever the noise is high,
## except on the cells in keep_open (the lane). A flood fill from the gate
## finds every open cell the farmer can walk to; from any it can't reach,
## a way is cut through the trees towards the gate. Returns the trees and
## the reachable cells, as {"trees": [...], "clearings": [...]}.
static func grow_wood(seed_number: int, area: Rect2i, gate: Vector2i, keep_open: Dictionary) -> Dictionary:
	# Noise changes smoothly from cell to cell, so neighbours get much the
	# same value: trees grow in clumps, with clearings between them. A roll
	# per cell would scatter them like salt.
	var noise := FastNoiseLite.new()
	noise.seed = seed_number
	noise.frequency = WOOD_FREQUENCY
	var trees := {}
	for x in range(area.position.x, area.end.x):
		for y in range(area.position.y, area.end.y):
			var cell := Vector2i(x, y)
			if not keep_open.has(cell) and noise.get_noise_2d(x, y) > TREE_LEVEL:
				trees[cell] = true
	var reached := {}
	_flood(reached, gate, area, trees)
	for x in range(area.position.x, area.end.x):
		for y in range(area.position.y, area.end.y):
			var cell := Vector2i(x, y)
			if trees.has(cell) or reached.has(cell):
				continue
			# A clearing the farmer can't reach: cut a way from it, across
			# towards the gate and then up or down, until it meets ground
			# already reached. Then the clearing and the way join the rest.
			var step := cell
			while not reached.has(step):
				trees.erase(step)
				if step.x != gate.x:
					step.x += signi(gate.x - step.x)
				else:
					step.y += signi(gate.y - step.y)
			_flood(reached, cell, area, trees)
	return {"trees": trees.keys(), "clearings": reached.keys()}


# A flood fill: from start, adds every open cell in the area that can be
# walked to, a step up, down, left or right at a time, to reached.
static func _flood(reached: Dictionary, start: Vector2i, area: Rect2i, trees: Dictionary) -> void:
	reached[start] = true
	var waiting: Array[Vector2i] = [start]
	while not waiting.is_empty():
		var cell: Vector2i = waiting.pop_back()
		for side: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var next := cell + side
			if area.has_point(next) and not trees.has(next) and not reached.has(next):
				reached[next] = true
				waiting.append(next)


# Dresses the farm for the week's season: each seasonal source in the
# TileSet gets that season's sheet. Every tile keeps its place, collision
# and terrain; only the picture changes. The TileSet is one resource, so
# the field's soil, on the same TileSet, changes with it.
func _wear_season() -> void:
	for source_id: int in SEASON_SHEETS:
		var source := _ground.tile_set.get_source(source_id) as TileSetAtlasSource
		source.texture = load("res://assets/art/tiles_%s_%s.png" % [SEASON_SHEETS[source_id], Game.season()])


# Clears the wood painted by hand and grows the seed's instead, each tree an
# oak, a pine or a birch from a stream of its own.
func _plant_wood() -> void:
	var lane := {}
	for x in range(WOOD.position.x, WOOD.end.x):
		for y in range(WOOD.position.y, WOOD.end.y):
			var cell := Vector2i(x, y)
			_decor.erase_cell(cell)
			if _is_path(cell):
				lane[cell] = true
	var wood := grow_wood(Game.run_seed(), WOOD, WOOD_GATE, lane)
	var rng := Game.rng_for(0, "wood")
	for cell: Vector2i in wood["trees"]:
		_decor.set_cell(cell, TREE_SOURCE, Vector2i(rng.randi_range(0, TREE_KINDS - 1), 0))
	clearings.assign(wood["clearings"])


# The week's eight chest spots, from the week's "chest_spots" stream: the
# clearing cells in sight, shuffled, and the first eight taken.
func _pick_chest_spots() -> void:
	var cells := clearings.filter(_in_sight)
	Game.shuffle(cells, Game.rng_for(0, "chest_spots"))
	chest_spots.assign(cells.slice(0, CHEST_SPOTS))


# This morning's chests, from the day's "chests" stream: one to three of
# the week's spots, never one twice (the spots' numbers shuffled and the
# first ones taken), each iron about one time in four. A chest opened today
# stands open.
func _place_chests() -> void:
	var rng := Game.rng_for(Game.day(), "chests")
	var order: Array = range(chest_spots.size())
	Game.shuffle(order, rng)
	for number: int in order.slice(0, rng.randi_range(Game.CHESTS_LEAST, Game.CHESTS_MOST)):
		var chest := CHEST_SCENE.instantiate()
		chest.set(&"spot", number)
		chest.set(&"iron", rng.randf() < Game.IRON_CHANCE)
		chest.position = _ground.map_to_local(chest_spots[number])
		_chests.add_child(chest)


# This morning's forage, Game.forage_on(today): each item on a clearing
# cell of its own, none twice. The cells are shuffled by the day's own
# "forage_cells" stream and the first ones taken. An item picked up today
# keeps its number, so the ones after it keep their places, but isn't put
# out again.
func _spread_forage() -> void:
	var cells := clearings.filter(_in_sight)
	# The chest spots stay free, so a chest never stands on forage.
	cells = cells.filter(func(cell: Vector2i) -> bool: return cell not in chest_spots)
	Game.shuffle(cells, Game.rng_for(Game.day(), "forage_cells"))
	var taken := Game.forage_taken()
	var found := Game.forage_on(Game.day())
	for index in found.size():
		if index in taken:
			continue
		var forage := FORAGE_SCENE.instantiate()
		forage.set(&"item", found[index]["item"])
		forage.set(&"count", found[index]["count"])
		forage.set(&"index", index)
		forage.position = _ground.map_to_local(cells[index])
		_forage.add_child(forage)


# True for a clearing cell where forage can be seen: off the lane, and with
# no tree in the two rows below it, whose leaves would hide it.
func _in_sight(cell: Vector2i) -> bool:
	if _is_path(cell):
		return false
	for x in range(cell.x - 1, cell.x + 2):
		for y in range(cell.y + 1, cell.y + 3):
			if _decor.get_cell_source_id(Vector2i(x, y)) != -1:
				return false
	return true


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
