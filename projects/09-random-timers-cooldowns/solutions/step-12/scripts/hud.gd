# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The farm's heads-up display, drawn over the map: the clock, and the week
## as seven boxes, the fair on the last.

const ICONS := preload("res://assets/ui/hud_icons.png")
## Where each kind of day box is on the icon sheet.
const DAY_BOX := Rect2(32, 16, 16, 16)
const DAY_PAST := Rect2(48, 16, 16, 16)
const DAY_TODAY := Rect2(64, 16, 16, 16)
const DAY_FAIR := Rect2(80, 16, 16, 16)
## The clock's sun and moon.
const CLOCK_DAY := Rect2(0, 16, 16, 16)
const CLOCK_NIGHT := Rect2(16, 16, 16, 16)

@onready var _time: Label = $Clock/Row/Time
@onready var _clock_icon: AtlasTexture = ($Clock/Row/Icon as TextureRect).texture
@onready var _day: Label = $Week/Row/Day
@onready var _days: HBoxContainer = $Week/Row/Days


func _ready() -> void:
	# One box a day, made here rather than drawn seven times in the scene.
	for i in Game.WEEK_DAYS:
		var box := TextureRect.new()
		var icon := AtlasTexture.new()
		icon.atlas = ICONS
		box.texture = icon
		_days.add_child(box)
	Game.day_started.connect(show_day)
	show_day(Game.day())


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
