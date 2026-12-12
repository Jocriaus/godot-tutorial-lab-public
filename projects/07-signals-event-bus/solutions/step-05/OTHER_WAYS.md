# Step 5: The adventurer: other ways

Other ways to build what step 5 of [07 Signals and Event Bus](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: CharacterBody2D (Floating) with four AnimatedSprite2D layers in a Doll, each told
`play()` the same name every physics frame, the facing from `_facing_for()`.

Other ways:
- ★ **One layer leads, the others follow.** Only Body plays; Tunic, Hair and Sword copy its animation
  and frame, so they can't drift apart, and a fifth layer needs no new `play()` line. Trade-off: the
  followers must never play themselves. (API checked)

  ```gdscript
  # adventurer.gd: Body plays; Tunic, Hair and Sword copy its animation and frame.
  func _ready() -> void:
  	_layers[0].animation_changed.connect(_follow_body)
  	_layers[0].frame_changed.connect(_follow_body)

  func _follow_body() -> void:
  	for layer: AnimatedSprite2D in _layers.slice(1):
  		layer.animation = _layers[0].animation
  		layer.frame = _layers[0].frame
  ```
- **A Doll component**: a script on the Doll node with one `play()`, so the adventurer never touches
  layers and a slime or NPC doll can reuse it. Trade-off: one more script and class. (API checked)

  ```gdscript
  # doll.gd, on the Doll node: the four layers play as one picture.
  class_name Doll
  extends Node2D

  @onready var _layers: Array[AnimatedSprite2D] = [$Body, $Tunic, $Hair, $Sword]

  func play(animation: StringName) -> void:
  	for layer in _layers:
  		layer.play(animation)
  ```
- **An AnimationPlayer** with a track per layer (animation and frame keys) plus method keys, such as
  the sword's hit frame. Scales to timed effects. Trade-off: every animation authored by hand, as
  game 06's libraries were; this lesson's starter has none. (not run)
