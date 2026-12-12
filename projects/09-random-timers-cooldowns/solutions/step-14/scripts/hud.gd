# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The farm's heads-up display, drawn over the map: the clock, the week as
## seven boxes with the fair on the last, and the tool bar.

const ICONS := preload("res://assets/ui/hud_icons.png")
## Where each kind of day box is on the icon sheet.
const DAY_BOX := Rect2(32, 16, 16, 16)
const DAY_PAST := Rect2(48, 16, 16, 16)
const DAY_TODAY := Rect2(64, 16, 16, 16)
const DAY_FAIR := Rect2(80, 16, 16, 16)
const RINGS := preload("res://assets/ui/hud_rings.png")
const SLOT := Rect2(0, 0, 24, 24)
const SLOT_SELECTED := Rect2(24, 0, 24, 24)
const ITEMS := preload("res://assets/art/items.png")
## Each tool's icon on items.png.
const TOOL_ICONS := {"hoe": Rect2(96, 32, 16, 16), "can": Rect2(112, 32, 16, 16),
		"seeds_turnip": Rect2(64, 0, 16, 16), "seeds_bean": Rect2(80, 0, 16, 16),
		"seeds_pumpkin": Rect2(96, 0, 16, 16)}
## The clock's sun and moon.
const CLOCK_DAY := Rect2(0, 16, 16, 16)
const CLOCK_NIGHT := Rect2(16, 16, 16, 16)

@onready var _time: Label = $Clock/Row/Time
@onready var _clock_icon: AtlasTexture = ($Clock/Row/Icon as TextureRect).texture
@onready var _day: Label = $Week/Row/Day
@onready var _days: HBoxContainer = $Week/Row/Days
@onready var _tools: HBoxContainer = $Tools


func _ready() -> void:
	# One box a day, made here rather than drawn seven times in the scene.
	for i in Game.WEEK_DAYS:
		var box := TextureRect.new()
		box.texture = _icon(ICONS, DAY_BOX)
		_days.add_child(box)
	Game.day_started.connect(show_day)
	show_day(Game.day())
	for tool in Farmer.TOOLS:
		_tools.add_child(_make_slot(tool))
	Game.items_changed.connect(_show_counts)
	show_tool(Farmer.TOOLS[0])
	_show_counts()


# Every frame, the clock shows the time Game keeps, with a moon at night.
# The HUD pauses with the game, and so does the clock.
func _process(_delta: float) -> void:
	_time.text = Game.clock_text(Game.minute())
	_clock_icon.region = CLOCK_NIGHT if NightLight.is_night(Game.minute()) else CLOCK_DAY


## Shows the week with this day as today: the days gone crossed off, and the
## fair's rosette on the last until it comes.
func show_day(day: int) -> void:
	_day.text = "Day %d" % day
	for i in _days.get_child_count():
		var box_day := i + 1
		var region := DAY_BOX
		if box_day < day:
			region = DAY_PAST
		elif box_day == day:
			region = DAY_TODAY
		elif box_day == Game.WEEK_DAYS:
			region = DAY_FAIR
		((_days.get_child(i) as TextureRect).texture as AtlasTexture).region = region


## Rings the tool in hand on the tool bar.
func show_tool(tool: String) -> void:
	for slot: TextureRect in _tools.get_children():
		(slot.texture as AtlasTexture).region = SLOT_SELECTED if slot.name == tool else SLOT


# One slot of the tool bar: a ring, the tool's icon in it and, for seeds,
# how many are left. The slot is named after its tool.
func _make_slot(tool: String) -> TextureRect:
	var slot := TextureRect.new()
	slot.name = tool
	slot.texture = _icon(RINGS, SLOT)
	var icon := TextureRect.new()
	icon.texture = _icon(ITEMS, TOOL_ICONS[tool])
	icon.position = Vector2(4, 4)
	slot.add_child(icon)
	if tool.begins_with("seeds_"):
		var count := Label.new()
		count.name = "Count"
		count.position = Vector2(8, 10)
		count.size = Vector2(13, 14)
		count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		slot.add_child(count)
	return slot


func _show_counts() -> void:
	for slot in _tools.get_children():
		var count := slot.get_node_or_null("Count") as Label
		if count != null:
			count.text = str(Game.count(slot.name))


# A picture cut from a sheet: an AtlasTexture of its region.
func _icon(sheet: Texture2D, region: Rect2) -> AtlasTexture:
	var icon := AtlasTexture.new()
	icon.atlas = sheet
	icon.region = region
	return icon
