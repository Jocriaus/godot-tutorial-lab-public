# Step 20: A lever that opens a door three rooms away: other ways

Other ways to build what step 20 of [07 Signals and Event Bus](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: `Events.channel_changed(channel, on)`; Game keeps "channels" in the save; a door on a
channel connects the bus and asks `Game.is_channel_on()` in `_ready()`.

Other ways:
- ★ **A Channel resource**: vault.tres, picked in the Inspector of the lever and the door; no name to
  misspell, typed, and the door reads `channel.on` when it loads. Trade-offs: the .tres keeps its
  value for the whole run, so New Game must reset it, and saving needs a map from file to value.
  (API checked; run)

  ```gdscript
  # channel.gd: a named switch shared by every node that exports the same .tres.
  class_name Channel
  extends Resource

  signal switched(on: bool)

  @export var on := false:
  	set(value):
  		if value == on:
  			return
  		on = value
  		switched.emit(on)
  ```
- ★ **Pick the channel from a list**: `@export_enum("none", "vault") var channel := "none"` on the lever
  and the door. Keeps the lesson's design, removes the typo. Trade-off: String, not StringName, and
  the list is written twice. (API checked)
- **A group per channel**: doors join `"channel_" + channel`; the lever calls
  `call_group(..., &"set_open", is_on)`. Trade-off: only loaded doors hear it, so Game's saved state
  is still needed. (API checked)
