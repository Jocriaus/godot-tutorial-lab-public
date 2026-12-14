# SPDX-License-Identifier: MIT
class_name MiniMap
extends Control
## The floor's map, in the HUD's top right corner: one 8 px cell a room on
## the floor's 5 x 5 grid. The rooms the hero has been in show grey, with the
## key, the chest or the stairs drawn on them; the room they are in is lit
## gold; and a room beyond an open door of one of those shows dim, not yet
## entered. The rest of the floor stays hidden. A run without a seed has no
## floor plan, so no map.

## The map's sheet, and the size of one cell on it and on screen.
const SHEET := preload("res://assets/ui/hud_map.png")
const CELL := 8
## Where each picture is on hud_map.png, in cells (hud_map.json lists them).
const REGIONS := {
	"unseen": Vector2i(0, 0), "seen": Vector2i(1, 0), "current": Vector2i(2, 0),
	"key": Vector2i(3, 0), "chest": Vector2i(4, 0), "stairs": Vector2i(0, 1),
	"boss": Vector2i(1, 1), "door_e": Vector2i(2, 1), "door_s": Vector2i(3, 1),
}

# The plan drawn, and the run and floor it belongs to.
var _plan: FloorPlan
var _plan_for := ""


func _ready() -> void:
	custom_minimum_size = Vector2(FloorPlan.SIZE * CELL, FloorPlan.SIZE * CELL)
	Game.room_changed.connect(queue_redraw)
	Game.room_changed.connect(_show_if_seeded)
	_show_if_seeded()


## The picture the room at `at` shows: "current", "seen", "key", "chest",
## "stairs", "boss" or "unseen"; "" for a cell with no room, or one the hero
## knows nothing of yet.
func cell(at: Vector2i) -> String:
	var plan := _floor_plan()
	if plan == null or not plan.kinds.has(at):
		return ""
	if at == Game.room():
		return "current"
	if not Game.is_seen(at):
		return "unseen" if _beside_seen(plan, at) else ""
	match plan.kinds[at]:
		FloorPlan.Kind.KEY:
			return "seen" if Game.is_looted(at) else "key"
		FloorPlan.Kind.CHEST:
			return "seen" if Game.is_looted(at) else "chest"
		FloorPlan.Kind.STAIRS:
			return "boss" if Game.floor_number() == Game.LAST_FLOOR else "stairs"
	return "seen"


func _draw() -> void:
	var plan := _floor_plan()
	if plan == null:
		return
	for at: Vector2i in plan.kinds:
		var picture := cell(at)
		if picture == "":
			continue
		_put(at, picture)
		# A doorway in the gap east or south of the room, when the room
		# beyond shows too.
		for side: Door.Side in [Door.Side.EAST, Door.Side.SOUTH]:
			if plan.doors[at] & (1 << side) != 0 and cell(at + FloorPlan.STEPS[side]) != "":
				_put(at, "door_e" if side == Door.Side.EAST else "door_s")


# The floor's plan, made again only when the run or the floor changes; null
# in a run without a seed.
func _floor_plan() -> FloorPlan:
	if Game.seed_text() == "":
		return null
	var key := "%d:%d" % [Game.run_seed(), Game.floor_number()]
	if key != _plan_for:
		_plan = Game.floor_plan(Game.floor_number())
		_plan_for = key
	return _plan


# True if an open door leads from `at` into a room the hero has been in.
func _beside_seen(plan: FloorPlan, at: Vector2i) -> bool:
	for side in 4:
		if plan.doors[at] & (1 << side) != 0 and Game.is_seen(at + FloorPlan.STEPS[side]):
			return true
	return false


func _put(at: Vector2i, picture: String) -> void:
	var from: Vector2i = REGIONS[picture] * CELL
	draw_texture_rect_region(SHEET, Rect2(at * CELL, Vector2(CELL, CELL)),
			Rect2(from, Vector2(CELL, CELL)))


func _show_if_seeded() -> void:
	visible = Game.seed_text() != ""
