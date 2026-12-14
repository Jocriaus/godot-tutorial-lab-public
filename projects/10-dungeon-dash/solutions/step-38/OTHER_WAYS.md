# Step 38: Prompts for each player: other ways

Other ways to build what step 38 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the shell's PromptHint gets a **Device**. On Last Used (-1) it follows the device
used last, as before; on a device number it always shows that device's binding, in that
controller's own brand (`Prompts.brand_for()`, from `Input.get_joy_name()` and
`Input.get_joy_info()`; a brand picked in Options wins). Each Reach has a **Verb** (Open on
the chest, Unlock on a locked door, empty when there is nothing to do), and `Hero.offer()`
says what a hero can do where they stand: Help up beside a fallen partner, else the verb of a
Reach that `overlaps_body()` them. Every frame the dungeon puts each player's prompt over
their hero's head with `Camera3D.unproject_position()`, and `reset_size()` fits it to its
text at once. In the lesson's tests, Player 1's prompt kept the keycap and Player 2's the
glyph after Player 2 pressed last; without `_hud.set_devices()` in `_join()`, both stayed on
Last Used and both showed the glyph. In a probe, a container's size followed a label's new
text only a frame later without `reset_size()`, growing or shrinking.

Other ways:

**Where the prompt shows**
- ★ **Over the thing, not the hero.** The chest shows the prompt over its own lid, in the
  buttons of the nearest hero in reach. Trade-off: one prompt for one chest, so with both
  heroes by it, only the nearer player sees their button; the lesson's prompt over each
  hero shows both. (API checked)

  ```gdscript
  # SPDX-License-Identifier: MIT
  extends Node3D
  ## The prompt over the thing, not the hero: a chest shows what to press over
  ## its own lid, in the buttons of the nearest hero who can reach it. With
  ## two heroes in reach, one prompt shows, for whoever is nearer.

  ## How high over the chest's base the prompt sits, in metres.
  const PROMPT_HEIGHT := 1.2

  ## The PromptHint to place, in the HUD; the dungeon gives it the chest.
  var prompt: Control
  ## The camera that sees the chest.
  var camera: Camera3D

  @onready var _reach: Area3D = $Reach


  func _process(_delta: float) -> void:
  	if prompt == null or camera == null:
  		return
  	var nearest: Node3D = null
  	for body in _reach.get_overlapping_bodies():
  		if nearest == null or body.global_position.distance_to(global_position) \
  				< nearest.global_position.distance_to(global_position):
  			nearest = body
  	prompt.visible = nearest != null
  	if nearest == null:
  		return
  	# The nearer hero's own device: their PlayerInput says which.
  	prompt.set(&"device", nearest.get_node("PlayerInput").get(&"device"))
  	var at := camera.unproject_position(global_position + Vector3.UP * PROMPT_HEIGHT)
  	prompt.position = (at - Vector2(prompt.size.x / 2.0, prompt.size.y)).round()
  ```
- **In the world.** A Label3D, or a Sprite3D showing a SubViewport that holds the
  PromptHint (a ViewportTexture), floats over the head in 3D. Trade-off: the depth blur and
  the fog reach it, walls can cover it, and its pixels no longer match the HUD's; the HUD
  keeps it crisp and always on top. (not run)
- **A corner of the screen each.** Player 1's prompt bottom left, Player 2's bottom right.
  Trade-off: never covers a hero and needs no projection, but the eye leaves the fight to
  read it. (not run)
- **Only when the head is in view.** `Camera3D.is_position_in_frustum()` says whether the
  point over the head is on the screen; off it, the prompt hides instead of sticking to
  the edge. Trade-off: every room here fits the screen, so it never triggers in this game;
  it matters in a game whose world scrolls. (API checked)

  ```gdscript
  # SPDX-License-Identifier: MIT
  extends Node3D
  ## A prompt only for a hero the camera sees: off the screen, say behind a
  ## wall the camera looks past, a prompt at the edge of the view would point
  ## at nothing. Camera3D.is_position_in_frustum() tells.

  ## How high over a hero's feet their prompt sits, in metres.
  const PROMPT_HEIGHT := 2.4

  @onready var _camera: Camera3D = $Camera


  ## Where on the screen a hero's prompt goes, or null if their head is out of
  ## the camera's view.
  func prompt_spot(hero: Node3D) -> Variant:
  	var head := hero.global_position + Vector3.UP * PROMPT_HEIGHT
  	if not _camera.is_position_in_frustum(head):
  		return null
  	return _camera.unproject_position(head)
  ```

**Keeping two prompts tidy**
- ★ **Keep them apart.** Two heroes side by side have prompts side by side, and close enough
  they overlap. After placing both, lift Player 2's above Player 1's when their rectangles
  meet (`Rect2.intersects()`). Trade-off: the lifted prompt no longer sits right over its
  hero. (API checked)

  ```gdscript
  # SPDX-License-Identifier: MIT
  extends CanvasLayer
  ## Two prompts that never cover each other: after both are placed, if
  ## Player 2's overlaps Player 1's, it goes up above it. Call keep_apart()
  ## from the HUD after show_prompt() for both players.

  ## The gap left between two prompts, in pixels.
  const GAP := 1.0

  @onready var _prompts: Array[Control] = [$Prompt1, $Prompt2]


  func keep_apart() -> void:
  	var first := _prompts[0]
  	var second := _prompts[1]
  	if not first.visible or not second.visible:
  		return
  	if first.get_rect().intersects(second.get_rect()):
  		second.position.y = first.position.y - second.size.y - GAP
  ```
- **Fade in and out.** A short tween on `modulate:a` instead of showing and hiding at once.
  Trade-off: softer, but a prompt half faded can still be read when the hero has already
  stepped away. (API checked)

  ```gdscript
  # SPDX-License-Identifier: MIT
  extends Control
  ## A prompt that fades in when it appears and out when it goes, rather than
  ## blinking on and off as the hero steps in and out of reach.

  ## How long a fade takes, in seconds.
  const FADE := 0.12

  var _shown := false
  var _fade: Tween


  ## Fades the prompt in, or out, if it isn't already going that way.
  func set_shown(shown: bool) -> void:
  	if shown == _shown:
  		return
  	_shown = shown
  	if _fade:
  		_fade.kill()
  	if shown:
  		show()
  	_fade = create_tween()
  	_fade.tween_property(self, ^"modulate:a", 1.0 if shown else 0.0, FADE)
  	if not shown:
  		_fade.tween_callback(hide)
  ```
- **Without `reset_size()`.** The prompt's size follows its new text a frame later: the
  first frame of "Help up" is centred as if it still said "Open". Trade-off: one line less,
  and a one-frame jump. (run)

**Finding what a hero can do**
- ★ **The Reaches tell the hero.** Each Reach adds itself to the hero's list on
  `body_entered` and takes itself off on `body_exited`, so the hero reads a short list
  instead of every Reach on the floor. Trade-off: two signals and a list to keep right; the
  lesson's group scan is simpler and the floor has only a few Reaches. In a probe,
  `body_exited` was also sent when the Area3D was freed, queue-freed or taken out of the
  tree with a body inside, so a freed room leaves no stale entry. (API checked)

  ```gdscript
  # SPDX-License-Identifier: MIT
  extends Area3D
  ## A Reach that tells a hero when they come in and go out, so the hero keeps
  ## a list of the Reaches round them instead of asking every Reach on the
  ## floor each frame. The hero needs reaches_here, an Array of them, and its
  ## offer() then reads only those.

  ## What a hero does with it, for their prompt; "" for nothing.
  @export var verb := ""


  func _ready() -> void:
  	body_entered.connect(_on_body_entered)
  	body_exited.connect(_on_body_exited)


  func _on_body_entered(body: Node3D) -> void:
  	var here: Variant = body.get(&"reaches_here")
  	if here is Array and not (here as Array).has(self):
  		(here as Array).append(self)


  # Also sent when the Reach itself goes, its room freed with a hero inside,
  # so a hero's list never keeps a Reach that is gone.
  func _on_body_exited(body: Node3D) -> void:
  	var here: Variant = body.get(&"reaches_here")
  	if here is Array:
  		(here as Array).erase(self)


  ## The first verb on offer in a list of Reaches.
  static func first_verb(reaches: Array) -> String:
  	for reach: Node in reaches:
  		if str(reach.get(&"verb")) != "":
  			return str(reach.get(&"verb"))
  	return ""
  ```
- **A sensor in front.** A ShapeCast3D or a small Area3D on the hero, a step ahead of their
  feet, finds what they face rather than what they stand in. Trade-off: a hero must turn to
  the chest, which feels precise with a controller and fussy on a keyboard. (not run)
- **A query each frame.** `PhysicsDirectSpaceState3D.intersect_shape()` with a sphere round
  the hero, no extra node. Trade-off: one query per hero per frame, and the result lists
  colliders, not verbs. (not run)
- **Push, not pull.** A hero emits `offer_changed(text)` when what they can do changes, and
  the HUD listens. Trade-off: no work while nothing changes, but every place that changes
  an offer (a chest opening, a door unlocking, a partner falling) must remember to say so;
  asking every frame can't forget. (not run)

**Buttons and brands**
- **A prompt style per player.** Options keeps a style for each player, so one can pick
  PlayStation glyphs and the other Xbox. Trade-off: a second setting to show and save; on
  Auto each controller already shows its own brand. (not run)
- **Both bindings while alone.** "E / B Open", so a player alone sees both ways.
  Trade-off: wider prompts; following the device used last is what most games do. (not run)
- **Tell models apart.** `Input.get_joy_info()` may also give a product ID beside the
  maker's, to tell, say, one maker's controllers apart and draw their own glyphs.
  Trade-off: more art for each model, and some systems give no IDs at all. (not run)
