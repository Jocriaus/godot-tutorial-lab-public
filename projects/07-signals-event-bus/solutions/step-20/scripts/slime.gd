# SPDX-License-Identifier: MIT
class_name Slime
extends CharacterBody2D
## A slime. It hops about on its own timer, bites the adventurer when it
## touches them, flinches when hit, and pops when it has taken enough hits.

## Emitted once, as the slime pops.
signal died

## How fast a hop moves, in pixels a second, and for how long.
const HOP_SPEED := 45.0
const HOP_TIME := 0.3
## Seconds from popping to being freed: the splat lasts a moment longer than
## the picture.
const POP_TIME := 0.45
## What a bite takes, in half hearts.
const BITE_DAMAGE := 1

## Hits it takes to pop.
@export var health := 2

# Seconds of the current hop left.
var _hop_left := 0.0

@onready var _shadow: Sprite2D = $Shadow
@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _shape: CollisionShape2D = $Shape
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _bite: Area2D = $Bite
@onready var _hop_timer: Timer = $HopTimer
@onready var _hop_sound: AudioStreamPlayer2D = $HopSound
@onready var _hit_sound: AudioStreamPlayer2D = $HitSound
@onready var _pop_sound: AudioStreamPlayer2D = $PopSound


func _physics_process(delta: float) -> void:
	if _hop_left > 0.0:
		_hop_left -= delta
		move_and_slide()


# Connected in the Signals dock: HopTimer's timeout. Each hop goes a new way,
# and each slime waits a little more or less before the next one, so they
# don't all hop together.
func _on_hop_timer_timeout() -> void:
	velocity = Vector2.from_angle(randf() * TAU) * HOP_SPEED
	_hop_left = HOP_TIME
	_sprite.play(&"hop")
	_hop_sound.play()
	_hop_timer.start(randf_range(0.8, 1.6))


# Connected in the Signals dock: Hurtbox's hit.
func _on_hurtbox_hit(damage: int) -> void:
	_hop_left = 0.0
	health -= damage
	if health > 0:
		_sprite.play(&"hurt")
		_hit_sound.play()
	else:
		_pop()


# Connected in the Signals dock: Bite's area_entered. Bite masks only the
# adventurer's hurtbox, so it never bites another slime.
func _on_bite_area_entered(area: Area2D) -> void:
	if area is Hurtbox:
		(area as Hurtbox).take_hit(BITE_DAMAGE)


# Connected in the Signals dock: the Sprite's animation_finished. A hop or a
# flinch ends back at idle; the pop stays on its last drops.
func _on_sprite_animation_finished() -> void:
	if _sprite.animation != &"pop":
		_sprite.play(&"idle")


func _pop() -> void:
	_hop_timer.stop()
	# The hit arrives while physics reports the sword's touch, so the shape,
	# the hurtbox and the bite are switched off just after.
	_shape.set_deferred(&"disabled", true)
	_hurtbox.set_deferred(&"monitorable", false)
	_bite.set_deferred(&"monitoring", false)
	_shadow.hide()
	_sprite.play(&"pop")
	_pop_sound.play()
	died.emit()
	await get_tree().create_timer(POP_TIME, false).timeout
	queue_free()
