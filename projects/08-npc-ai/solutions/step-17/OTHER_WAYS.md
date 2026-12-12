# Step 17: Caught, a letter and the win: other ways

Other ways to build what step 17 of [08 NPC AI](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: `_on_caught()` awaits a paused-with-the-game timer, the HUD's fade, a move to the inn
and the fade back. The messenger emits `letter_delivered` on the bus, and the village records it and
wins.

Other ways:
- ★ **One tween for the whole catch, with `tween_await` (new in 4.7).** Wait for the jingle itself
  instead of a fixed second, then fade, move, fade back and let go, all in one sequence. Measured:
  `tween_await(...).set_timeout()` went on as soon as the signal came (sent at 0.100 s, on at
  0.108 s), and on its own when the timeout ran out. Trade-off: the village reaches into the HUD's Fade, unless the HUD offers
  a method to tween. (API checked, run)

```gdscript
func _play_catch() -> void:
	_messenger.hold(true)
	_caught_sound.play()
	var catch := create_tween()
	catch.tween_await(_caught_sound.finished).set_timeout(CATCH_WAIT * 2.0)
	catch.tween_property(_fade, "color:a", 1.0, FADE_TIME)
	catch.tween_callback(_move_to_inn)
	catch.tween_property(_fade, "color:a", 0.0, FADE_TIME)
	catch.tween_callback(_messenger.hold.bind(false))
```

- **An AnimationPlayer cutscene.** Tracks for the Fade's colour and Call Method tracks for `hold()` and
  the move. You can see and retime it on a timeline. Trade-off: more clicks, and the timings live in
  keyframes. (not run)
- **An Area3D per recipient.** `body_entered` and `body_exited` tell the messenger when a door comes in
  reach, instead of measuring every recipient every frame. Trade-off: a shape to size per recipient,
  and the prompt's order (deliver before hide) needs both lists. (API checked)

```gdscript
extends Area3D

signal in_reach_changed(recipient: Area3D, inside: bool)

func _ready() -> void:
	body_entered.connect(func(_body: Node3D) -> void: in_reach_changed.emit(self, true))
	body_exited.connect(func(_body: Node3D) -> void: in_reach_changed.emit(self, false))
```

- **`Game` owns the win.** `Game` connects to `Events.letter_delivered` and emits `run_won` itself, so
  any scene, or a test, gets the rule without the village. Trade-off: the rule moves away from the
  scene that plays it out. (API checked)

```gdscript
func _on_letter_delivered(person: String) -> void:
	if person not in _delivered:
		_delivered.append(person)
	if RECIPIENTS.all(func(r: String) -> bool: return r in _delivered):
		run_won.emit()
```

- **A list of things to interact with.** Recipients and hiding spots add themselves to one list with a
  priority, and interact picks the highest in reach, instead of `if` / `elif` in the messenger.
  Trade-off: more structure than two kinds of thing need. (not run)
