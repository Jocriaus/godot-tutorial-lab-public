# Step 18: A HUD for four: other ways

Other ways to build what step 18 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a `SeatCorner` scene, a PanelContainer with the `hud_corner` plate as a
StyleBoxTexture, holds the seat's number, its person's Action button (a PromptHint on their
device) or the robot for a CPU, and its coins and trophies. Its material is the seat's colour,
which recolours the plate's stripe. The `Hud` CanvasLayer holds a MarginContainer the size of
the screen with 4 px margins, and four corners whose Container Sizing puts each at its own
corner. A corner shows its seat again when Party emits `score_changed` or `device_changed`.

Other ways:
- ★ **Anchors instead of a container.** Each corner straight under the CanvasLayer, anchored
  to its own corner of the screen and growing away from it. Trade-off: one node fewer, but the
  4 px margin is typed into each corner's offsets, and a corner saved in the editor wider than
  its least content stays that wide. In the Inspector, **Anchors Preset** sets the grow
  direction for you; in code, `set_anchors_and_offsets_preset()` does not, so set it too.
  (run: setting the `anchors_preset` property to Top Right, as the Inspector does, gave Grow
  Horizontal Begin, while the code call left it at End; a
  corner placed as below kept its bottom right at (316, 176) and grew left as its text grew)

  ```gdscript
  func place(corner: Control, right: bool, bottom: bool) -> void:
  	var preset := Control.PRESET_TOP_LEFT
  	if right and bottom:
  		preset = Control.PRESET_BOTTOM_RIGHT
  	elif right:
  		preset = Control.PRESET_TOP_RIGHT
  	elif bottom:
  		preset = Control.PRESET_BOTTOM_LEFT
  	corner.set_anchors_and_offsets_preset(preset, Control.PRESET_MODE_MINSIZE, 4)
  	corner.grow_horizontal = Control.GROW_DIRECTION_BEGIN if right else Control.GROW_DIRECTION_END
  	corner.grow_vertical = Control.GROW_DIRECTION_BEGIN if bottom else Control.GROW_DIRECTION_END
  ```
- ★ **Corners made in code.** A `hud.gd` on `Hud` makes the four corners from the scene in its
  `_ready()`, so there are no four instances to set by hand, and a minigame for two could make
  two. Trade-off: the editor no longer shows the corners. Set `seat` before `add_child()`: the
  corner reads it in its own `_ready()`. (API checked)

  ```gdscript
  const CORNER_SCENE := preload("res://scenes/seat_corner.tscn")

  func _ready() -> void:
  	for n in Party.SEATS:
  		var corner := CORNER_SCENE.instantiate() as SeatCorner
  		corner.seat = n
  		corner.size_flags_horizontal = Control.SIZE_SHRINK_END if n % 2 == 1 else Control.SIZE_SHRINK_BEGIN
  		corner.size_flags_vertical = Control.SIZE_SHRINK_END if n >= 2 else Control.SIZE_SHRINK_BEGIN
  		$Screen.add_child(corner)
  ```
- ★ **Coins that count up.** When the score changes, tween the shown number from the old to
  the new one, so a player sees coins arrive rather than a number jump. Trade-off: a little more
  code, and a quick second change must start from the number shown. (run: a tween from 3 to 13
  over 0.4 s called the method 61 times with whole numbers, 3 up to 13)

  ```gdscript
  var _shown_coins := 0

  func count_coins_to(coins: int) -> void:
  	create_tween().tween_method(_show_coins, _shown_coins, coins, 0.4)

  func _show_coins(value: int) -> void:
  	_shown_coins = value
  	_coins.text = str(value)
  ```
- **Read the score every frame.** `_process()` sets both labels from Party, with no signal.
  Trade-off: nothing to connect and nothing to forget, but work in every frame for numbers that
  change a few times a minute, and no moment to play a sound or a count-up. (API checked)

  ```gdscript
  func _process(_delta: float) -> void:
  	_coins.text = str(Party.coins(seat))
  	_trophies.text = str(Party.trophies(seat))
  ```
- **One `changed` signal for a seat.** Party emits `seat_changed(n)` for the device, the
  colour, the character and the score alike. Trade-off: one connection everywhere, but every
  listener redraws for changes it doesn't show. (not run)
- **A HUD theme of its own.** As in game 10, a `hud_theme.tres` with ui_kit as its base and a
  `SeatCorner` type variation holding the plate, instead of an override in the scene. Trade-off:
  the look lives in one file for every HUD part; one more file to find. (not run)
- **Room for the HUD in the camera.** Grow the group camera's box by the corners' height at
  the top and bottom, so no guest ever stands under a corner. Trade-off: the camera zooms out
  sooner, and the park looks smaller. (not run)
- **The device's name, or the character's face.** "Pad 1" from `PlayerInput.name_of()` says
  which controller, where the button says which button; a small doll head says who at a
  glance. Trade-off: the name is longer than a glyph, and the face needs art or a doll in the
  corner. (not run)
