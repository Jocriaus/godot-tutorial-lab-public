# Step 5: The lantern-bearer: other ways

Other ways to build what step 5 of [04 Shader Studio](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: five AnimatedSprite2D layers, each told to `play()` the same animation every frame.

Other ways:
- ★ **CanvasGroup round the five layers.** The doll is drawn as one picture, so one shader can flash or outline the whole lantern-bearer later. One material on five layers would outline each layer separately. The trade-off is one extra offscreen pass. A CanvasGroup outline was rendered in Compatibility (snippet in step 11). (API checked, rendered)
- **One AnimationPlayer driving all layers' `frame`**, as the course does from game 06 with an AnimationLibrary per doll. The layers can't drift and the timing is editable in one place. The trade-off: the SpriteFrames' own durations are no longer used. (API checked)
- **Sync on `frame_changed`.** Keep `play()`, and copy Body's frame to the others whenever it changes, so nothing drifts after a pause or a speed change. (API checked: `frame_changed`, `set_frame_and_progress`)
  ```gdscript
  func _ready() -> void:
  	_layers[0].frame_changed.connect(_sync_layers)

  func _sync_layers() -> void:
  	for layer in _layers.slice(1):
  		layer.set_frame_and_progress(_layers[0].frame, _layers[0].frame_progress)
  ```
