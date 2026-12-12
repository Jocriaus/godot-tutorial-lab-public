# Step 12: Three levers, one gate: other ways

Other ways to build what step 12 of [07 Signals and Event Bus](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: each lever's Reach emits `used`; the lever emits `toggled`; the gate exports
`levers: Array[Lever]`, connects with `bind(i)` and keeps an `_on` array.

Other ways:
- ★ **Ask all the levers.** No index, no `_on` array to keep in step: on any change, the gate reads
  every lever. Trade-off: the gate needs the lever's `is_on`. (API checked)

  ```gdscript
  # gate.gd: any lever moved, so the gate looks at all of them.
  func _ready() -> void:
  	for lever in levers:
  		lever.toggled.connect(_on_lever_toggled)

  func _on_lever_toggled(_on: bool) -> void:
  	_set_open(levers.all(func(lever: Lever) -> bool: return lever.is_on))
  ```
- **The emitter, not an index** ([P1](../OTHER_WAYS.md)): `_on_lever_toggled(on: bool, lever: Lever)` and
  `levers.find(lever)`.
- **Extra Call Arguments in the Connect dialog** ([P2](../OTHER_WAYS.md)): the index bound per connection in the editor,
  for levers wired by hand. (not run)
- **One interactor on the adventurer** instead of a Reach handling the key itself: where two reaches
  overlap, only the nearest is used. Trade-off: the Reach areas need a layer of their own.
  (API checked)

  ```gdscript
  # interactor.gd, on an Area2D child of the adventurer whose Mask finds the Reach areas.
  class_name Interactor
  extends Area2D

  func _unhandled_input(event: InputEvent) -> void:
  	if not event.is_action_pressed(&"interact"):
  		return
  	var reaches := get_overlapping_areas().filter(func(area: Area2D) -> bool: return area is Reach)
  	if reaches.is_empty():
  		return
  	reaches.sort_custom(func(a: Area2D, b: Area2D) -> bool: return _gap(a) < _gap(b))
  	get_viewport().set_input_as_handled()
  	(reaches[0] as Reach).use()

  func _gap(area: Area2D) -> float:
  	return area.global_position.distance_squared_to(global_position)
  ```
