# Step 30: A Theme of your own: other ways

Other ways to build what step 30 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the UI kit becomes the project's theme (Project Settings > GUI > Theme >
Custom). The HUD gets a theme of its own, `scenes/hud_theme.tres`, with five type
variations: HeartRow (an HBoxContainer), Count and BossName (Labels), FloorBanner (a
PanelContainer) and BossMeter (a ProgressBar). Each HUD node names its variation in
**Theme Type Variation**. The HUD theme has no font and no font size, so Godot looks for
those further on and finds them in the project theme. Large text changes the kit's size,
and the HUD follows it. The banner becomes a PanelContainer so it grows with its text, and
it moves low in the view, above the boss bar, where a grown corner can't reach it.

Other ways:

**Where the rest of the look comes from**
- ★ **Themes inside themes, no project setting.** Give an outer Control the UI kit and the
  HUD's nodes the HUD theme inside it. Godot looks up an item in the node's own theme, then
  in the themes of the Controls above it, and only then in the project theme. In a probe, a
  Label of the variation Count inside an outer Control took its colour from the inner theme
  and its shadow and size from the outer one. Trade-off: no project setting to remember, but
  the HUD needs a full-screen Control around everything, with Mouse > Filter set to Ignore.
  (run)
- **Not the root window's theme.** `get_tree().root.theme = kit` looks as if it reaches
  everything, but the lookup stops at a CanvasLayer: in a probe, a Label under a CanvasLayer
  took the project theme's shadow, and only a Label directly under the root took the
  window's. The HUD, the pause menu and the end screen are all CanvasLayers. (run)
- **A copy of the kit.** `hud_theme.merge_with(kit)` copies the kit's items into the HUD
  theme, so it stands alone. Trade-off: a copy doesn't follow. In a probe, the merged theme
  kept its own default size of 10 after the kit changed to 20, so large text no longer
  reached the HUD. (run)

**The look itself**
- **Overrides on each node.** The Inspector's **Theme Overrides** (or code like this) set one
  node's colour. It's quick for one label, but Coins and Keys each get their own copy, and
  changing the gold means finding them both. A variation changes every node that uses it.
  (API checked)

  ```gdscript
  func _style(coins: Label, keys: Label) -> void:
  	for label: Label in [coins, keys]:
  		label.add_theme_color_override(&"font_color", Color(0.988235, 0.945098, 0.470588))
  ```
- **Keep the TextureProgressBar.** It draws its own textures, which are properties, and has
  no theme items at all: in a probe, Godot's own theme listed `background` and `fill` styles
  for ProgressBar and nothing for TextureProgressBar. A variation of it would have nothing to
  set. That's why the Meter becomes a ProgressBar with StyleBoxTextures. (run)
- **Keep the NinePatchRect banner.** It can stay, sized by code from its label's
  `get_combined_minimum_size()` when the text or the text size changes. Trade-off: the same
  picture, but code does what a PanelContainer does by itself. (not run)
- **A theme built in code.** An EditorScript can make the theme and save it, every item on
  one line, which reads well in a diff and can't be clicked wrong. In a probe, a theme made
  this way, saved and loaded again kept its variation's base type and colour. Trade-off: the
  Theme editor's live preview is gone. (run)

  ```gdscript
  @tool
  extends EditorScript
  ## Builds the HUD's theme in code: run it from the script editor (File > Run).
  ## Every item is on one line, easy to read in a diff.
  func _run() -> void:
  	var theme := Theme.new()
  	theme.set_type_variation(&"HeartRow", &"HBoxContainer")
  	theme.set_constant(&"separation", &"HeartRow", 1)
  	theme.set_type_variation(&"Count", &"Label")
  	theme.set_color(&"font_color", &"Count", Color(0.988235, 0.945098, 0.470588))
  	theme.set_type_variation(&"BossName", &"Label")
  	theme.set_color(&"font_color", &"BossName", Color(0.94902, 0.494118, 0.45098))
  	ResourceSaver.save(theme, "res://scenes/hud_theme.tres")
  ```
- **Borrow from the kit in the editor.** The Theme editor's **Manage Items...** imports
  items from another theme, the kit's Label items for example, into the HUD theme. They
  become a copy, as with `merge_with()`. (not run)

**Large text**
- **The HUD sizes its own text.** Give Settings an `applied` signal and let the HUD set
  font sizes in its own theme, for a boss name half as big again as the rest. Trade-off: a
  size that isn't the kit's, but Settings must send the signal, and the HUD has to know the
  two sizes. (API checked)

  ```gdscript
  var _theme: Theme = preload("res://scenes/hud_theme.tres")
  # hud.gd, another way: the HUD sizes its own text when the options change.
  # Settings would need a signal, `signal applied`, sent at the end of apply().
  func _on_settings_applied() -> void:
  	var size := Settings.LARGE_TEXT if Settings.large_text else Settings.NORMAL_TEXT
  	_theme.set_font_size(&"font_size", &"BossName", roundi(size * 1.5))
  ```
- **A theme for each size.** Draw `ui_kit_large.tres` and swap the project theme's items when
  the option changes. Trade-off: large text can change more than the size (wider margins,
  a heavier font), but there are two themes to keep alike. (not run)
- **Scale the whole window.** `get_window().content_scale_factor` makes everything bigger,
  hearts and bars too, not just the text. Trade-off: one line, but the 3D view's pixel size
  is tied to the window, and a 320x180 HUD has little room to grow. (not run)
