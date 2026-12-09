# SPDX-License-Identifier: MIT
extends LevelState
## The level's title card, while the hero walks in from beyond the left
## edge, or stands at the shrine the run goes on from. The card stays until
## jump or attack is pressed, or two seconds pass; then the hero is the
## player's.

## Emitted when jump or attack is pressed during the intro.
signal skipped

## How far left of the start the hero walks in from (off the screen), in
## pixels, and how long the walk takes, in seconds.
const WALK_IN := 64.0
const WALK_IN_TIME := 0.7
## The longest the card stays once the hero is in, in seconds.
const HOLD_TIME := 2.0

var _tween: Tween


func enter(_previous: StringName) -> void:
	level.hero.hold(&"idle")
	level.card.open(level.number, level.title)
	_tween = level.create_tween()
	if level.walks_in:
		level.hero.hold(&"run")
		level.hero.position = level.start - Vector2(WALK_IN, 0.0)
		_tween.tween_property(level.hero, ^"position", level.start, WALK_IN_TIME)
		_tween.tween_callback(level.hero.hold.bind(&"idle"))
	# tween_await (new in 4.7) holds the tween until the signal comes, or
	# until the timeout runs out.
	_tween.tween_await(skipped).set_timeout(HOLD_TIME)
	_tween.tween_callback(machine.transition_to.bind(&"Play"))


func exit() -> void:
	# However the intro ends, the hero is at the start and the player's.
	_tween.kill()
	level.card.close()
	level.hero.position = level.start
	level.hero.release()


func handle_input() -> void:
	if Input.is_action_just_pressed(&"jump") or Input.is_action_just_pressed(&"attack"):
		skipped.emit()
