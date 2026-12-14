# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The heads-up display, drawn over the 3D view: the hero's hearts at the top
## left, in halves, and under them the coins and keys they carry; the map in
## the top right; a banner with the floor's name as a floor starts; and a
## boss's bar along the bottom while it is awake. A heart that loses a half
## gives a shake. Its look is in its own theme, scenes/hud_theme.tres: a type
## variation for each part. What that theme leaves out, the font and its
## size, comes from the UI kit, the project's theme, so large text reaches
## the HUD too.

const ICONS := preload("res://assets/ui/hud_icons.png")
## Where the three hearts are on hud_icons.png (hud_icons.json lists them).
const FULL_REGION := Rect2(0, 0, 16, 16)
const HALF_REGION := Rect2(16, 0, 16, 16)
const EMPTY_REGION := Rect2(32, 0, 16, 16)
## How far a shaken heart goes each way, in pixels, and how long each move
## takes.
const SHAKE: Array[float] = [3.0, -3.0, 2.0, -2.0, 0.0]
const SHAKE_STEP := 0.04
## How long the floor's banner stays up, then how long it takes to fade.
const BANNER_TIME := 2.5
const BANNER_FADE := 0.5

# One picture of each heart, shared by all three, by how many halves it
# holds: none, one or two.
var _pictures: Array[AtlasTexture] = [_icon(EMPTY_REGION), _icon(HALF_REGION), _icon(FULL_REGION)]
# How many halves the hearts showed last time, to find the one that lost one.
var _shown := 0
# The banner's fade, stopped if the next floor comes first.
var _banner_tween: Tween

@onready var _hearts: HBoxContainer = $Corner/Hearts
@onready var _coins: Label = $Corner/Pockets/Coins
@onready var _keys: Label = $Corner/Pockets/Keys
@onready var _banner: PanelContainer = $Banner
@onready var _banner_text: Label = $Banner/Text
@onready var _boss_bar: Control = $BossBar
@onready var _boss_name: Label = $BossBar/Name
@onready var _boss_meter: Range = $BossBar/Meter


func _ready() -> void:
	# A heart for every two halves, made here rather than drawn in the scene.
	for halves in range(0, Game.MAX_HEARTS, 2):
		var heart := TextureRect.new()
		heart.mouse_filter = Control.MOUSE_FILTER_IGNORE
		# The offset transform moves a control after its container has placed
		# it, so a shake never fights the row's layout.
		heart.offset_transform_enabled = true
		_hearts.add_child(heart)
	_shown = Game.hearts()
	Game.changed.connect(_show)
	_show()
	# A run with a seed is on a floor of the dungeon: name it. The banner shows
	# in the editor, to lay it out; a run without a seed hides it.
	Game.floor_changed.connect(_show_floor)
	if Game.seed_text() != "":
		_show_floor()
	else:
		_banner.hide()
	# A boss's bar, from the bus: no node path to the boss.
	Events.boss_woke.connect(_on_boss_woke)
	Events.boss_hurt.connect(_on_boss_hurt)


# Called whenever the hearts, coins or keys change.
func _show() -> void:
	var halves := Game.hearts()
	for i in _hearts.get_child_count():
		var heart := _hearts.get_child(i) as TextureRect
		# Heart i holds halves 2i + 1 and 2i + 2: it is full, half or empty.
		var now := _fill(i, halves)
		heart.texture = _pictures[now]
		if now < _fill(i, _shown):
			_shake(heart)
	_shown = halves
	_coins.text = str(Game.coins())
	_keys.text = str(Game.keys())


# Shows the floor's number and name on the banner for a moment, then fades
# it away.
func _show_floor() -> void:
	_banner_text.text = "Floor %d: %s" % [Game.floor_number(), Game.floor_name(Game.floor_number())]
	_banner.modulate.a = 1.0
	_banner.show()
	if _banner_tween:
		_banner_tween.kill()
	_banner_tween = create_tween()
	_banner_tween.tween_interval(BANNER_TIME)
	_banner_tween.tween_property(_banner, ^"modulate:a", 0.0, BANNER_FADE)
	_banner_tween.tween_callback(_banner.hide)


# A boss woke: its bar shows its name and health.
func _on_boss_woke(boss_name: String, health: int, most: int) -> void:
	_boss_name.text = boss_name
	_on_boss_hurt(health, most)
	_boss_bar.show()


# The bar follows the boss's health, and goes when it is gone.
func _on_boss_hurt(health: int, most: int) -> void:
	_boss_meter.max_value = most
	_boss_meter.value = health
	if health == 0:
		_boss_bar.hide()


# How many of its two halves heart i holds with this many halves in all.
static func _fill(i: int, halves: int) -> int:
	return clampi(halves - 2 * i, 0, 2)


func _shake(heart: Control) -> void:
	var tween := heart.create_tween()
	for x in SHAKE:
		tween.tween_property(heart, ^"offset_transform_position", Vector2(x, 0.0), SHAKE_STEP)


# A picture cut from the icon sheet: an AtlasTexture of its region.
static func _icon(region: Rect2) -> AtlasTexture:
	var icon := AtlasTexture.new()
	icon.atlas = ICONS
	icon.region = region
	return icon
