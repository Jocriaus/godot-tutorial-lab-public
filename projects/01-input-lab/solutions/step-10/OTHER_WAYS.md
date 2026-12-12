# Step 10: Parcels and mailboxes: other ways

Other ways to build what step 10 of [01 Input Lab](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: Area2D `body_entered` turned into the parcel's own signal; `@tool` with `@export_enum` strings; groups scanned by the world; each mailbox listens for interact while the courier is in its Reach.

Other ways:
- ★ **One interaction area on the courier.** The courier's own `Reach` handles interact for any number
  of mailboxes, benches or doors, so there is one input handler instead of one per mailbox.
  Trade-off: the call is duck-typed (group plus `has_method`).
  ```gdscript
  @onready var _reach: Area2D = $Reach

  func _unhandled_input(event: InputEvent) -> void:
  	if not event.is_action_pressed(&"interact"):
  		return
  	for body in _reach.get_overlapping_bodies():
  		if body.is_in_group(&"interactable") and body.has_method(&"interact"):
  			body.call(&"interact")
  			get_viewport().set_input_as_handled()
  			return
  ```
  (API checked)
- ★ **A GDScript enum instead of `@export_enum` strings.** The Inspector still shows a dropdown, a
  typo becomes a parse error, and the region is `colour * 48` with no `find`. Trade-off: saves hold
  numbers (`Colour.find_key(c)` gives "GOLD"), and reordering the enum breaks old saves.
  ```gdscript
  enum Colour { RED, BLUE, GREEN, GOLD }

  @export var colour: Colour = Colour.RED:
  	set(value):
  		colour = value
  		if is_node_ready():
  			_sprite.region_rect.position = Vector2(colour * 48, 0)
  ```
  (API checked)
- **A guard in the `@tool` scripts.** Keep game logic out of the editor:
  ```gdscript
  func _ready() -> void:
  	_show_colour()
  	if Engine.is_editor_hint():
  		return
  	add_to_group(&"parcels")
  	body_entered.connect(_on_body_entered)
  ```
  (API checked)
- **Groups set in the editor.** **Node dock > Groups** on the parcel scene's root, instead of
  `add_to_group` in code. The group is saved in the scene file. Trade-off: it is easy to forget on a
  new scene.
- **An event bus** (see Patterns): parcels emit `Events.parcel_picked_up`, and the world connects
  once, with no group loop.
- **HUD pictures drawn in `_draw()`.** One Control draws the carried parcels, with no TextureRects or
  AtlasTextures. Trade-off: you set `custom_minimum_size` and call `queue_redraw()` yourself.
  ```gdscript
  func _draw() -> void:
  	for i in carried.size():
  		var source := PARCEL_IN_CELL
  		source.position.x += Parcel.COLOURS.find(carried[i]) * 48
  		draw_texture_rect_region(PROPS, Rect2(i * 15, 0, 14, 14), source)
  ```
  (API checked)
