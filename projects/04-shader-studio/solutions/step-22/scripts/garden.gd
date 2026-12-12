# SPDX-License-Identifier: MIT
extends Node2D
## The game scene: the hunt. It puts the spirits in the garden, counts the
## wisps collected and saves on each one, takes light away when a spirit
## touches the lantern-bearer, and ends the hunt as won or lost. It also
## drives the effects that belong to the whole garden: the wind in the reeds,
## the darkness, the ripple and the opening wipe.

const SPIRIT_SCENE: PackedScene = preload("res://scenes/spirit.tscn")
const WISP_KIND: SpiritKind = preload("res://data/wisp.tres")
const MASK_KIND: SpiritKind = preload("res://data/mask.tres")
const GHOST_KIND: SpiritKind = preload("res://data/ghost.tres")
## The hunt: each spirit's kind and where it starts, in the field. A spirit's
## place in this list is its number in the save.
const HUNT: Array[Array] = [
	[WISP_KIND, Vector2(220, 104)], [WISP_KIND, Vector2(250, 56)],
	[WISP_KIND, Vector2(30, 40)], [WISP_KIND, Vector2(104, 40)],
	[WISP_KIND, Vector2(30, 132)], [MASK_KIND, Vector2(272, 124)],
	[MASK_KIND, Vector2(292, 76)], [MASK_KIND, Vector2(24, 88)],
	[MASK_KIND, Vector2(64, 44)], [GHOST_KIND, Vector2(296, 40)],
	[GHOST_KIND, Vector2(88, 92)], [GHOST_KIND, Vector2(228, 138)],
]

## How far the reeds lean between gusts and in one, in pixels.
const CALM := 1.0
const GUST := 3.0
## The time from one gust to the next, in seconds.
const GUST_EVERY := 4.0
## How far the lantern lights the garden, in pixels: with no light left, and
## what each point of light adds.
const DARK_RADIUS := 36.0
const RADIUS_PER_LIGHT := 14.0
## Where the lantern's light is centred, from the lantern-bearer's feet.
const LIGHT_AT := Vector2(0, -10)
## How long a zap's ripple takes to spread, in seconds.
const RIPPLE_TIME := 0.4
## How long the lantern-bearer is safe after a spirit's touch, in seconds.
const SAFE_TIME := 1.0
## How long the opening wipe takes, and the pause before an end screen.
const WIPE_TIME := 0.7
const END_WAIT := 1.2
## The field's tint when the darkness is switched off: night, but the same
## everywhere.
const FLAT_NIGHT := Color(0.5, 0.56, 0.8)

## The reeds' material. Every clump of reeds shares it, so changing its
## amount here changes them all.
@export var sway: ShaderMaterial

var _safe_for := 0.0
var _over := false

# The ripple's tween while its ring spreads, so the next zap can stop it.
var _ripple_tween: Tween

@onready var _hud: Hud = $Hud
@onready var _field: Node2D = $Field
@onready var _actors: Node2D = $Field/Actors
@onready var _bearer: Bearer = $Field/Actors/Bearer
@onready var _darkness: ColorRect = $Darkness
@onready var _ripple: ColorRect = $Ripple
@onready var _screen_copy: BackBufferCopy = $ScreenCopy
@onready var _cover: ColorRect = $Wipe/Cover
@onready var _end_screen: EndScreen = $EndScreen
@onready var _dim_sound: AudioStreamPlayer = $DimSound
@onready var _lantern_out_sound: AudioStreamPlayer = $LanternOutSound
@onready var _hunt_done_sound: AudioStreamPlayer = $HuntDoneSound


func _ready() -> void:
	print("Shader Studio ready: slot %d, %d of %d spirits, light %d" % [
			Saves.slot, Game.collected().size(), Game.SPIRITS, Game.light()])
	_hud.show_light(Game.light(), Game.MAX_LIGHT)
	_hud.show_count(Game.collected().size(), Game.SPIRITS)
	# A defeated spirit adds its wisp to Actors: listen to each one that comes.
	_actors.child_entered_tree.connect(_on_actor_added)
	_add_spirits()
	# The darkness is hidden in the editor, where it would cover the garden.
	# Options can switch it off, and can do so while the game is paused.
	_use_effects()
	Settings.applied.connect(_use_effects)
	_set_darkness(&"radius", light_radius(Game.light()))
	_bearer.zapped.connect(_on_bearer_zapped)
	_end_screen.next_pressed.connect(_on_retry_pressed)
	_blow()
	_open_wipe()


func _process(delta: float) -> void:
	# The rect starts at the screen's top left corner and nothing scrolls, so
	# a position in the garden is also a position in the rect.
	_set_darkness(&"light_at", _bearer.global_position + LIGHT_AT)
	if not _over:
		Game.add_time(delta)
		_safe_for = maxf(_safe_for - delta, 0.0)


## How far the lantern lights the garden with this much light left.
func light_radius(light: int) -> float:
	return DARK_RADIUS + RADIUS_PER_LIGHT * light


# Every spirit of the hunt that the save doesn't have as collected.
func _add_spirits() -> void:
	for number in HUNT.size():
		if Game.is_collected(number):
			continue
		var spirit := SPIRIT_SCENE.instantiate() as Spirit
		spirit.kind = HUNT[number][0]
		spirit.number = number
		spirit.position = HUNT[number][1]
		spirit.touched.connect(_on_spirit_touched)
		_actors.add_child(spirit)


func _on_actor_added(actor: Node) -> void:
	if actor is Wisp:
		(actor as Wisp).collected.connect(_on_wisp_collected)


# A wisp collected is a spirit caught: the save records it at once.
func _on_wisp_collected(wisp: Wisp) -> void:
	if wisp.number < 0 or _over:
		return
	Game.collect(wisp.number)
	_hud.show_count(Game.collected().size(), Game.SPIRITS)
	if Game.collected().size() == Game.SPIRITS:
		_win()
	else:
		Saves.save_run()


# A touch costs one point of light, but not while the last touch is fresh.
func _on_spirit_touched(_spirit: Spirit) -> void:
	if _safe_for > 0.0 or _over:
		return
	_safe_for = SAFE_TIME
	Game.set_light(Game.light() - 1)
	_hud.show_light(Game.light(), Game.MAX_LIGHT)
	_bearer.show_light(Game.light(), Game.MAX_LIGHT)
	var shrink := create_tween()
	shrink.tween_property(_darkness.material, "shader_parameter/radius",
			light_radius(Game.light()), 0.3)
	if Game.light() == 0:
		_lose()
	else:
		_dim_sound.play()


func _win() -> void:
	_over = true
	var time := Game.time()
	Game.record_win()
	Saves.save_run()
	_bearer.cheer()
	_hunt_done_sound.play()
	await get_tree().create_timer(END_WAIT).timeout
	_end_screen.open("The garden is quiet", "All %d spirits in %s. Best: %s." % [
			Game.SPIRITS, clock(time), clock(Game.best_time())])


func _lose() -> void:
	_over = true
	_bearer.lantern_out()
	_lantern_out_sound.play()
	await get_tree().create_timer(END_WAIT).timeout
	_end_screen.open("The lantern went out", "%d of %d spirits collected." % [
			Game.collected().size(), Game.SPIRITS], "Retry")


# The hunt goes on from the spirits already collected, with a full lantern.
func _on_retry_pressed() -> void:
	Game.set_light(Game.MAX_LIGHT)
	get_tree().reload_current_scene()


## A time in seconds as minutes and seconds, such as 1:07.
func clock(seconds: float) -> String:
	var whole := int(seconds)
	@warning_ignore("integer_division")
	return "%d:%02d" % [whole / 60, whole % 60]


# Shows the darkness and the screen copy it needs, or neither. A node that
# isn't drawn costs nothing; without the darkness a flat tint keeps it night.
func _use_effects() -> void:
	var dark := Settings.effects[&"darkness"]
	_darkness.visible = dark
	_screen_copy.visible = dark
	_field.modulate = Color.WHITE if dark else FLAT_NIGHT


func _set_darkness(uniform: StringName, value: Variant) -> void:
	(_darkness.material as ShaderMaterial).set_shader_parameter(uniform, value)


# Runs the wind for as long as the garden is open: a wait, a gust that
# rises quickly, and a slow fall back to calm.
func _blow() -> void:
	sway.set_shader_parameter(&"amount", CALM)
	var wind := create_tween().set_loops()
	wind.tween_interval(GUST_EVERY - 2.0)
	wind.tween_property(sway, "shader_parameter/amount", GUST, 0.4)
	wind.tween_property(sway, "shader_parameter/amount", CALM, 1.6)


# The garden appears through a circle that opens from the lantern.
func _open_wipe() -> void:
	var cover_material := _cover.material as ShaderMaterial
	cover_material.set_shader_parameter(&"center", _bearer.global_position + LIGHT_AT)
	cover_material.set_shader_parameter(&"progress", 1.0)
	_cover.show()
	var tween := create_tween()
	tween.tween_property(cover_material, "shader_parameter/progress", 0.0, WIPE_TIME)
	tween.tween_callback(_cover.hide)


# A ring spreads from where the zap hit. The ripple's rect only shows while
# its ring is moving: a shader that reads the screen costs time even when it
# changes nothing.
func _on_bearer_zapped(at: Vector2) -> void:
	if not Settings.effects[&"ripple"]:
		return
	var ripple_material := _ripple.material as ShaderMaterial
	ripple_material.set_shader_parameter(&"center", at)
	ripple_material.set_shader_parameter(&"progress", 0.0)
	_ripple.show()
	# A zap while a ring still spreads starts a new ring: stop the last tween,
	# or it would hide the new ring when it ends.
	if _ripple_tween != null:
		_ripple_tween.kill()
	_ripple_tween = create_tween()
	_ripple_tween.tween_property(ripple_material, "shader_parameter/progress", 1.0, RIPPLE_TIME)
	_ripple_tween.tween_callback(_ripple.hide)
