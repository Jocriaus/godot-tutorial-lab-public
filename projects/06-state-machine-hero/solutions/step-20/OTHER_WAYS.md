# Step 20: Guard: a new state by the checklist: other ways

Other ways to build what step 20 of [06 State Machine Hero](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: Guard under Grounded, raised while the button is held; `block(from)` on HeroState,
true when the hero faces the attacker, with a push back of 120.

Other ways:
- ★ **A parry window.** A block within the first 0.15 s of the guard is a parry: no push back.
  `time_in_state` already holds the time. Trade-off: one more rule to teach and to tune.
  (API checked)

  ```gdscript
  # guard.gd: a block in the first moments of the guard is a parry.
  const PARRY_TIME := 0.15

  func block(from: Vector2) -> bool:
  	if signf(from.x - hero.global_position.x) != hero.facing:
  		return false
  	if machine.time_in_state >= PARRY_TIME:
  		hero.velocity.x = -hero.facing * PUSH_BACK
  	hero.play_sound(GUARD_SOUND)
  	return true
  ```
- **Leave on "released" instead of "not held".** `is_action_just_released(&"guard")` is shorter but
  is missed when the button is let go during another state (Hurt, say), leaving the guard up; the
  lesson's check of the held button can't miss.
- **Guard as a second machine.** A walk with the shield up fits a parallel "stance" machine, as
  Invincibility runs beside movement. Trade-off: two machines whose rules must agree.
- **A signal instead of `block()`.** A signal can't return "blocked", so the hurtbox would need a
  result object or a callback; the method answers in one call, which is why the lesson uses it.
