# Step 25: See what the AI thinks: other ways

Other ways to build what step 25 of [08 NPC AI](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a `show_ai` action toggles a CanvasLayer of Labels placed with `unproject_position()`, the
navigation server's debug drawing, and each agent's `debug_enabled` path.

Other ways:
- ★ **Draw the paths yourself with ImmediateMesh.** Draw `get_current_navigation_path()` as a line
  strip on a MeshInstance3D with **Top Level** on and a material with Unshaded and Vertex Color as Albedo.
  It works in a release export, where the step says F3 shows only the labels, and can colour each path
  by state (red chase, yellow suspicious). Trade-off: code to keep, and one mesh rebuilt each frame per
  person. (API checked)

```gdscript
var _line := ImmediateMesh.new()

func _draw_path(agent: NavigationAgent3D, color: Color) -> void:
	_line.clear_surfaces()
	var path := agent.get_current_navigation_path()
	if path.size() < 2:
		return
	_line.surface_begin(Mesh.PRIMITIVE_LINE_STRIP)
	_line.surface_set_color(color)
	for point in path:
		_line.surface_add_vertex(point + Vector3.UP * 0.1)
	_line.surface_end()
```

- ★ **A short history in each label.** A label shows what someone thinks now; a bug is usually in what
  came just before. Keep the last few decisions, each with the time, and show them under the current one.
  Trade-off: taller labels, which crowd sooner. (API checked)

```gdscript
var _last_thought := ""
var _history := PackedStringArray()

func _remember(thought: String) -> void:
	if thought == _last_thought:
		return
	_last_thought = thought
	_history.insert(0, "%s %s" % [Game.clock_text(Game.hour()), thought])
	if _history.size() > 4:
		_history.resize(4)
```

- **Label3D with a plain font for debug text.** The step avoids Label3D because the course font loses
  its one-pixel letters there. A debug label doesn't have to use the course font. A Label3D follows its
  person by itself, `no_depth_test` draws it over roofs, and `fixed_size` keeps it readable at any
  distance. Trade-off: it doesn't match the game's look. Whether it renders sharply in Compatibility
  isn't checked here. (API checked)
- **A top-down debug camera.** A Camera3D high over the village, made `current` while the AI view is on,
  shows everyone at once. The labels follow, since `_place()` asks for the current camera. Trade-off:
  playing from there is awkward, so it's for looking, not for play. (API checked)
- **The Remote tree, with no code.** See the patterns: select a guard in **Remote** while it runs.
  Trade-off: one person at a time.
