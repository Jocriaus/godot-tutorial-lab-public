# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The farm's heads-up display, drawn over the map: the clock, the season,
## the day's weather and the week as seven boxes with the fair on the last, the
## fair's basket, the tool bar with a ring on each tool that is cooling down
## and the buttons that step through it, the abilities with their buttons and
## rings, and the bag with what the farmer has gathered.

const ICONS := preload("res://assets/ui/hud_icons.png")
## Where each kind of day box is on the icon sheet.
const DAY_BOX := Rect2(32, 16, 16, 16)
const DAY_PAST := Rect2(48, 16, 16, 16)
const DAY_TODAY := Rect2(64, 16, 16, 16)
const DAY_FAIR := Rect2(80, 16, 16, 16)
const RINGS := preload("res://assets/ui/hud_rings.png")
const SLOT := Rect2(0, 0, 24, 24)
const SLOT_SELECTED := Rect2(24, 0, 24, 24)
## A cooldown's ring: the dark track, the part that fills, and the flash
## when it is full.
const RING_UNDER := Rect2(48, 0, 24, 24)
const RING_PROGRESS := Rect2(72, 0, 24, 24)
const RING_FLASH := Rect2(96, 0, 24, 24)
## How long the flash takes to fade.
const FLASH_TIME := 0.4
const ITEMS := preload("res://assets/art/items.png")
## Each tool's icon on items.png.
const TOOL_ICONS := {"hoe": Rect2(96, 32, 16, 16), "can": Rect2(112, 32, 16, 16),
		"seeds_turnip": Rect2(64, 0, 16, 16), "seeds_bean": Rect2(80, 0, 16, 16),
		"seeds_pumpkin": Rect2(96, 0, 16, 16)}
## The basket and the tick on hud_icons.png.
const BASKET := Rect2(96, 16, 16, 16)
const TICK := Rect2(112, 16, 16, 16)
## Each season's icon on hud_icons.png, after the weather's.
const SEASON_ICONS := {"spring": Rect2(64, 0, 16, 16), "summer": Rect2(80, 0, 16, 16),
		"autumn": Rect2(96, 0, 16, 16), "winter": Rect2(112, 0, 16, 16)}
## Each ability's icon on hud_icons.png.
const ABILITY_ICONS := {"sprint": Rect2(0, 32, 16, 16), "keen_eye": Rect2(16, 32, 16, 16)}
## A button prompt, put above each ability.
const HINT := preload("res://shell/prompt_hint.tscn")
## The clock's sun and moon.
const CLOCK_DAY := Rect2(0, 16, 16, 16)
const CLOCK_NIGHT := Rect2(16, 16, 16, 16)

@onready var _time: Label = $Clock/Row/Time
@onready var _clock_icon: AtlasTexture = ($Clock/Row/Icon as TextureRect).texture
@onready var _season: TextureRect = $Week/Row/Season
@onready var _day: Label = $Week/Row/Day
@onready var _weather: TextureRect = $Week/Row/Weather
@onready var _days: HBoxContainer = $Week/Row/Days
@onready var _tools: HBoxContainer = $Tools
@onready var _abilities: HBoxContainer = $Abilities
@onready var _bag: PanelContainer = $Bag
@onready var _bag_row: HBoxContainer = $Bag/Row
@onready var _basket_row: HBoxContainer = $Basket/Row
@onready var _ready_sound: AudioStreamPlayer = $ReadySound

## The cooldowns the rings show, by the name of their slot.
var _cooldowns: Dictionary[String, Cooldown] = {}
## Every slot, the tools' and the abilities', by name.
var _slots: Dictionary[String, TextureRect] = {}


func _ready() -> void:
	# One box a day, made here rather than drawn seven times in the scene.
	for i in Game.WEEK_DAYS:
		var box := TextureRect.new()
		box.texture = _icon(ICONS, DAY_BOX)
		_days.add_child(box)
	Game.day_started.connect(show_day)
	show_day(Game.day())
	for tool in Farmer.TOOLS:
		_tools.add_child(_make_slot(tool, _icon(ITEMS, TOOL_ICONS[tool])))
	for ability: String in Farmer.ABILITIES:
		_abilities.add_child(_make_ability(ability))
	Game.items_changed.connect(_show_counts)
	show_tool(Farmer.TOOLS[0])
	_show_counts()


# Every frame, the clock shows the time Game keeps, with a moon at night.
# The HUD pauses with the game, and so does the clock.
func _process(_delta: float) -> void:
	_time.text = Game.clock_text(Game.minute())
	_clock_icon.region = CLOCK_NIGHT if NightLight.is_night(Game.minute()) else CLOCK_DAY
	# Each ring fills as its wait passes, and shows only while it runs.
	for slot_name in _cooldowns:
		var ring := _slots[slot_name].get_node("Ring") as TextureProgressBar
		var cooldown := _cooldowns[slot_name]
		ring.visible = not cooldown.is_ready()
		ring.value = cooldown.progress()


## Shows the week with this day as today: the season, the day's weather,
## the days gone crossed off, and the fair's rosette on the last until it
## comes.
func show_day(day: int) -> void:
	_season.texture = _icon(ICONS, SEASON_ICONS[Game.season()])
	_day.text = "Day %d" % day
	_weather.texture = Game.weather_kind(day).icon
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


## Lights an ability's slot while it lasts.
func show_ability(ability: String, on: bool) -> void:
	(_slots[ability].texture as AtlasTexture).region = SLOT_SELECTED if on else SLOT


## Shows these cooldowns on the slots' rings, by tool or ability, and
## flashes a ring when its wait ends. The farm calls this with the farmer's.
func show_cooldowns(cooldowns: Dictionary[String, Cooldown]) -> void:
	_cooldowns = cooldowns
	for slot_name in cooldowns:
		cooldowns[slot_name].ready.connect(_flash.bind(slot_name))


# A ring that has just filled lights up and fades, with a blip.
func _flash(slot_name: String) -> void:
	var flash := _slots[slot_name].get_node("Flash") as TextureRect
	flash.show()
	flash.modulate.a = 1.0
	var fade := flash.create_tween()
	fade.tween_property(flash, "modulate:a", 0.0, FLASH_TIME)
	fade.tween_callback(flash.hide)
	_ready_sound.play()


# One slot: a frame with an icon in it and, for seeds, how many are left; a
# tool or an ability with a cooldown gets a ring that fills as it runs, and
# a flash for when it is full. The slot is named after what it holds.
func _make_slot(tool: String, picture: Texture2D) -> TextureRect:
	var slot := TextureRect.new()
	slot.name = tool
	slot.texture = _icon(RINGS, SLOT)
	var icon := TextureRect.new()
	icon.texture = picture
	icon.position = Vector2(4, 4)
	slot.add_child(icon)
	_slots[tool] = slot
	if tool.begins_with("seeds_"):
		var count := Label.new()
		count.name = "Count"
		count.position = Vector2(8, 10)
		count.size = Vector2(13, 14)
		count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		slot.add_child(count)
	if Farmer.COOLDOWNS.has(tool):
		var ring := TextureProgressBar.new()
		ring.name = "Ring"
		ring.texture_under = _icon(RINGS, RING_UNDER)
		ring.texture_progress = _icon(RINGS, RING_PROGRESS)
		ring.fill_mode = TextureProgressBar.FILL_CLOCKWISE
		ring.max_value = 1.0
		ring.step = 0.0
		ring.hide()
		slot.add_child(ring)
		var flash := TextureRect.new()
		flash.name = "Flash"
		flash.texture = _icon(RINGS, RING_FLASH)
		flash.hide()
		slot.add_child(flash)
	return slot


# An ability's column: the button that uses it over its slot.
func _make_ability(ability: String) -> VBoxContainer:
	var column := VBoxContainer.new()
	column.name = ability
	column.add_theme_constant_override(&"separation", 1)
	var hint := HINT.instantiate() as PromptHint
	hint.action = StringName(ability)
	hint.text = ""
	hint.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(hint)
	var slot := _make_slot(ability, _icon(ICONS, ABILITY_ICONS[ability]))
	slot.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(slot)
	return column


# Called whenever what the farmer carries changes: the seed counts on the
# tool bar, and the bag, which lists each gathered item the farmer has.
func _show_counts() -> void:
	for slot in _tools.get_children():
		var count := slot.get_node_or_null("Count") as Label
		if count != null:
			count.text = str(Game.count(slot.name))
	for old in _bag_row.get_children():
		old.free()
	# Every item with an ItemData, in the order the farmer first got them,
	# but for the seeds: the tool bar counts those.
	for item in Game.carried():
		var data := ItemData.find(item)
		if data == null or TOOL_ICONS.has(item):
			continue
		var icon := TextureRect.new()
		icon.name = item
		icon.texture = data.icon
		_bag_row.add_child(icon)
		var count := Label.new()
		count.name = item + "_count"
		count.text = str(Game.count(item))
		_bag_row.add_child(count)
	# An empty bag isn't shown.
	_bag.visible = _bag_row.get_child_count() > 0
	_show_basket()


# The fair's list: each item with how many the farmer has of how many the
# judge wants, or a tick once there are enough.
func _show_basket() -> void:
	for old in _basket_row.get_children():
		old.free()
	var basket := TextureRect.new()
	basket.texture = _icon(ICONS, BASKET)
	_basket_row.add_child(basket)
	var wanted := Game.fair_list()
	for item: String in wanted:
		var icon := TextureRect.new()
		icon.texture = ItemData.find(item).icon
		_basket_row.add_child(icon)
		var need := int(wanted[item])
		if Game.count(item) >= need:
			var tick := TextureRect.new()
			tick.name = item + "_tick"
			tick.texture = _icon(ICONS, TICK)
			_basket_row.add_child(tick)
		else:
			var count := Label.new()
			count.name = item + "_count"
			count.text = "%d/%d" % [Game.count(item), need]
			_basket_row.add_child(count)


# A picture cut from a sheet: an AtlasTexture of its region.
func _icon(sheet: Texture2D, region: Rect2) -> AtlasTexture:
	var icon := AtlasTexture.new()
	icon.atlas = sheet
	icon.region = region
	return icon
