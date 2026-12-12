# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The strip along the top of the screen: the fighter's health, whether the
## dodge is ready, the wave, the turrets left and the best wave; and a
## banner under it for a moment when a wave is cleared.

## The dodge pip's two pictures.
@export var dodge_ready: Texture2D
@export var dodge_cooling: Texture2D

@onready var _health: TextureProgressBar = $Strip/Health
@onready var _dodge_pip: TextureRect = $Strip/DodgePip
@onready var _wave: Label = $Strip/Wave
@onready var _turrets: Label = $Strip/Turrets
@onready var _best: Label = $Strip/Best
@onready var _banner: ColorRect = $Banner
@onready var _banner_text: Label = $Banner/Text
@onready var _banner_timer: Timer = $BannerTimer


func _ready() -> void:
	_health.max_value = Game.MAX_HEALTH
	_health.value = Game.health()
	# New in 4.7: a Control can be drawn away from where its layout puts it.
	_health.offset_transform_enabled = true
	_banner.hide()
	_banner_timer.timeout.connect(_banner.hide)


## Shows the fighter's health. If it went down, the bar shakes.
func set_health(health: int) -> void:
	var lost := health < _health.value
	_health.value = health
	if lost:
		_shake()


# Four quick steps left and right, then back to rest.
func _shake() -> void:
	var tween := create_tween()
	for shift: Vector2 in [Vector2(3, 0), Vector2(-3, 0), Vector2(2, 0), Vector2(-2, 0), Vector2.ZERO]:
		tween.tween_property(_health, "offset_transform_position", shift, 0.04)


## Shows the dodge pip lit (ready) or grey (cooling down).
func set_dodge_ready(is_ready: bool) -> void:
	_dodge_pip.texture = dodge_ready if is_ready else dodge_cooling


## Shows the wave being played, out of how many, and the best wave cleared.
func set_wave(wave: int, of: int, best: int) -> void:
	_wave.text = "%d/%d" % [wave, of]
	_best.text = "Best %d" % best


## Shows how many of the wave's turrets still stand.
func set_turrets(left: int) -> void:
	_turrets.text = str(left)


## Shows a line under the strip for two seconds.
func show_banner(text: String) -> void:
	_banner_text.text = text
	_banner.show()
	_banner_timer.start()
