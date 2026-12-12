# Step 18: A seed for the week: other ways

Other ways to build what step 18 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a NewWeek scene with the shell's on-screen keyboard and a digit row; digits are the
seed, other text is FNV-1a of its capitals; the eggs draw from a week generator whose `state` is
saved as text; the seed shows in the pause menu's footer.

Other ways:
- ★ **Offer a random seed instead of an empty field.** Open the keyboard with one already typed:
  the player sees the week's seed before it starts and can keep it, delete it or type another, and
  the "Empty: a random one" rule goes. Trade-off: typing your own seed starts with a few Deletes.
  (not run; `open()` as the step defines it)

  ```gdscript
  # new_week.gd: a random seed already in the field.
  _keyboard.open("Type a seed", str(randi() % 1000000), true, Game.SEED_LENGTH)
  ```
- **A standard hash in one line.** `sha256_buffer().decode_u32(0)` is a published standard, so the
  number can't change between versions, with no loop to explain; `hash()` is one line too but its
  value isn't promised across versions. Trade-off: FNV-1a written out shows what a hash does. (run:
  "Meadow" and "MEADOW" both 874536728; `"MEADOW".hash()` 3229722722 in 4.7.2)

  ```gdscript
  # game.gd: a seed from text through SHA-256, a standard hash, so the number never changes.
  func seed_from_text(text: String) -> int:
  	if text.is_valid_int():
  		return text.to_int()
  	return text.to_upper().sha256_buffer().decode_u32(0)
  ```
- **The beginner's version: `seed()` and plain `randf()`.** `seed(Game.run_seed())` at New Game and
  `randf()` for the eggs (P1 a). Worth showing first, because it fails in the way the table
  describes: how long the player watched the hens wander changes the eggs, and Continue can't pick
  up where the week was. (API checked)
- **Skip the saved state: a generator per day from the start.** `rng_for(day(), "eggs")`, as step
  21 does, needs no `rng_state` and no 2^53 detour. Trade-off: the learner never meets `state`, which
  is the right tool when a sequence must carry on (a card deck dealt across days, a replay).
- **Copy the seed for sharing.** A pause-menu button calling `DisplayServer.clipboard_set("Seed: "
  + Game.seed_text())` lets a player paste it into a chat. Trade-off: desktop only; consoles have no
  clipboard, so the footer stays. (API checked)
- **Check** in the Remote tree (P4 for the terminal): while F5 runs, select the `Saves` autoload; its
  `state` shows `seed`, `seed_text` and `rng_state`. Sleep once: `rng_state` changes, `seed` doesn't.
  (not run)
