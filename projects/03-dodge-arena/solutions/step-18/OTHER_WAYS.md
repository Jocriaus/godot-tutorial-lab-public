# Step 18: Bug hunt: other ways

Other ways to build what step 18 of [03 Dodge Arena](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: an F3 CanvasLayer report listing every CollisionObject2D's layers and mask by name, in a
Practice Room with five planted bugs.

Other ways:
- ★ **Remote tree plus Inspector:** while the room runs, select `Turret/Hurtbox` in Scene > Remote and
  read its named Layer grid; no code. Trade-off: one node at a time, and spawned shots show as
  `@Area2D@N`. (not run)
- ★ **Assert the layers each scene expects:** a wrong layer becomes a loud stop at start-up in debug
  builds (asserts are stripped from release builds). Trade-off: step 8's table is repeated in code; the
  course's tests do the same check from outside. (API checked)

  ```gdscript
  # turret.gd, called from _ready: stop at once in a debug run if a layer is wrong.
  func _check_layers() -> void:
  	assert(_hurtbox.get_collision_layer_value(6), "Turret/Hurtbox must be on layer 6, enemy_hurt")
  ```
- **An EditorScript** (Script editor > File > Run, Ctrl+Shift+X) prints the report for the open scene
  without running the game. Trade-off: layer changes made at run time (`knock_back`) don't show.
  (API checked)

  ```gdscript
  @tool
  extends EditorScript
  # Run with File > Run in the Script editor: every body and area of the open
  # scene, with its layer and mask values.

  func _run() -> void:
  	var root := EditorInterface.get_edited_scene_root()
  	for node in root.find_children("*", "CollisionObject2D", true, false):
  		var object := node as CollisionObject2D
  		print("%s: %d > %d" % [root.get_path_to(object), object.collision_layer, object.collision_mask])
  ```
- **Colour the shapes:** each CollisionShape2D has a `debug_color`, so Visible Collision Shapes can show
  shots red and hurtboxes green. Trade-off: set by hand on every shape. (API checked)
- **An action instead of a raw F3:** a `debug_report` action bound to F3 and the Back button keeps the
  course's "a controller alone works" rule, even for a debug tool. Trade-off: one more action, left out
  of `REMAPPABLE`. (API checked)

  ```gdscript
  # layer_report.gd: toggled by an action (F3 and Back) instead of a raw key.
  func _unhandled_input(event: InputEvent) -> void:
  	if event.is_action_pressed(&"debug_report"):
  		visible = not visible
  ```
