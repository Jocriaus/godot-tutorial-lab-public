# Step 14: Prompts for each seat: other ways

Other ways to build what step 14 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the shell's PromptHint gets a fixed **Device**, with Key Set B among the choices,
showing the key of the action's `b_` twin. A `SeatPrompts` CanvasLayer in the park holds one
PromptHint per seat and moves each beside its guest's head every frame, through
`get_global_transform_with_canvas()`, keeping overlapping prompts apart. A tween waits with
4.7's `tween_await()` for the guest's `waved` signal, then fades the prompt out.

Other ways:
- ★ **Fade after a while, pressed or not.** An AwaitTweener can stop waiting: with
  `set_timeout()`, the tween carries on after that many seconds even if the signal never
  comes. Trade-off: a player who looks away for ten seconds misses the prompt, but the screen
  clears itself. (run: with a 0.3 s timeout and no signal, the prompt had faded and hidden by
  0.7 s)

  ```gdscript
  	fade.tween_await(_guests[n].waved).set_timeout(10.0)
  ```
- ★ **Prompts in the world, as children of the guest.** A PromptHint can be a child of the guest
  itself, placed beside its head, with no layer and no per-frame code: it moves with the guest.
  Trade-off: the camera's zoom scales it with the park. At this step's 0.5, the 10 px font
  draws 5 px tall, too small to read from a couch. (not run)
- **Keep prompts on the screen.** A guest near an edge, or one the camera has left, can take its
  prompt off the screen. Clamp the position into the visible rectangle. Trade-off: the prompt
  then sits away from its guest, so it needs the guest's colour or number to show whose it is.
  (API checked)

  ```gdscript
  	var screen := get_viewport().get_visible_rect().size
  	prompt.position = prompt.position.clamp(Vector2.ZERO, screen - prompt.size)
  ```
- **Let the game name key set B's actions.** The lesson's PromptHint, in the shell, knows that
  key set B's actions start with `b_`. A static function on `PlayerInput` could own that rule,
  and the hint ask it. Trade-off: the shell stays free of one game's naming, but needs a way to
  ask, such as a Callable that the game hands to `Prompts`. (API checked)

  ```gdscript
  static func own_action(device: int, action: StringName) -> StringName:
  	return StringName("b_" + action) if device == PlayerInput.KEY_SET_B else action
  ```
- **The seat's colour on the prompt.** Tint the prompt's text in the lightest step of the seat's
  ramp, so it reads as that player's at a glance. Trade-off: some ramps are pale on the grass;
  a dark outline or the seat's number may read better. (API checked)

  ```gdscript
  	var ramp: Array = SeatColours.RAMPS[Party.colour(n)]
  	(_prompt(n).get_node("Text") as Label).add_theme_color_override(&"font_color", ramp[0])
  ```
- **Prompts on the join screen's cards.** Each card could show its own Leave and Start. Trade-off:
  a card is about 65 px wide inside, and set B's keycaps, "Right Ctrl" and "Backspace", are
  60 to 66 px before the text: they need a short key name or a line of their own. (not run)
- **Spread sideways instead of down.** Where two prompts would overlap, put the second on the
  guest's left. Trade-off: two prompts at most per spot, and left of the guest may be off the
  screen. (not run)
- **A prompt row in the HUD.** Each seat's corner of the HUD can show its device's glyph, as
  step 18 does, instead of a prompt beside the guest. Trade-off: always there and never in the
  way, but the eye has to go from the guest to the corner. (not run)
