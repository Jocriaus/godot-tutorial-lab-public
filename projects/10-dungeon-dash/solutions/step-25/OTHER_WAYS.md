# Step 25: Keys, a locked door and treasure: other ways

Other ways to build what step 25 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a Reach is an Area3D that only sees heroes. When a hero inside it presses
interact, it emits `used`. The chest has a Reach of its own. Every door has a hidden Lock: a
StaticBody3D with a picture, a shape that is off, a Reach and two sounds. The floor plan picks
the door into the stairs room, and the dungeon locks that door when it builds the room beside
it. The key is a Pickup with `keys = 1`. Game keeps the rooms whose prize is taken ("looted")
and whether the lock is open, so a saved run comes back the same. A hidden Lock's Reach still
sees heroes: in a probe, a hidden Area3D still reported the body inside it, so the door checks
`locked` before it does anything. (run)

Other ways:

**Using things**
- ★ **The hero does the looking.** Give the hero one Area3D, or a ShapeCast3D a step in front
  of them. On interact, the hero calls `use(hero)` on the nearest node it touches that has that
  method. Trade-off: one place reads the button, and the hero picks the nearest thing when two
  are in reach, but every usable thing must have the same method. (API checked)

  ```gdscript
  if Input.is_action_just_pressed(&"interact"):
  	for area in $Reach.get_overlapping_areas():
  		if area.has_method(&"use"):
  			area.use(self)
  			break
  ```
- ★ **A prompt over the thing.** Show the interact glyph (the shell's PromptHint, or a Sprite3D
  with the glyph from Prompts) while a hero is inside the Reach: `body_entered` shows it,
  `body_exited` hides it. Trade-off: the learner sees what they can use, for one more node per
  thing. (not run)
- **Open by touch.** Open the chest on `body_entered`, with no button. Trade-off: nothing to
  learn, but a hero can't walk past a chest without opening it. (not run)

**The key**
- ★ **The last foe drops it.** Leave the key out of the room, and put it where the key room's
  last foe falls, from the dungeon's `foe_fell` handler. Trade-off: the fight then matters, but
  a foe that falls in the water needs the key moved back onto the floor. (not run)
- **Keys for doors by name.** Store which door a key opens (`opens := Vector2i(4, 1)`) and keep
  the keys in a list, for floors with more than one lock. Trade-off: room for side doors and a
  key for the stairs, at the cost of a list in the save instead of a count. (not run)

**The lock**
- ★ **Turn the hidden Lock off.** Set the Lock's `process_mode` to `PROCESS_MODE_DISABLED`
  while it's unlocked. In a probe a disabled Area3D stopped seeing the body inside it, and saw it
  again once set back to inherit. Its Reach also stops polling the button, four times a room.
  Trade-off: two lines in `_show_lock`, and nothing to check in `_on_lock_used`. (run)

  ```gdscript
  _lock.process_mode = Node.PROCESS_MODE_INHERIT if shown else Node.PROCESS_MODE_DISABLED
  ```
- **A lock scene placed only where needed.** Make lock.tscn and add it at the door's transform
  instead of hiding one in every door. Trade-off: rooms carry no unused nodes, but the dungeon
  has to place it, and the door no longer knows it is locked. (not run)
- **Animate the unlock.** Tween the Picture down into the floor, or fade its `modulate:a`, and
  turn the shape off when the tween ends. Trade-off: the player sees the door open, for half a
  second of tween. (API checked)

  ```gdscript
  var tween := create_tween()
  tween.tween_property(picture, "modulate:a", 0.0, 0.4)
  tween.tween_callback(_show_lock.bind(false))
  ```
- **Reuse the bars.** Raise the door's bars with a padlock picture on them instead of a new
  body. Trade-off: fewer nodes, but bars already mean "the fight isn't over", and a lock would
  lower them when the last foe falls unless the bars know about locks. (not run)

**The chest**
- **A loot table inside.** Roll the floor's LootTable from step 20 with `rng_for(floor,
  "chest")` and pop out real pickups. Trade-off: hearts and coins to chase, but pickups vanish
  when the hero leaves the room, so the prize can be lost. (not run)
- **An AnimatedSprite3D lid.** Draw closed, opening and open frames and play the animation
  instead of swapping `region_rect`. Trade-off: livelier, for one more animation to draw and
  export. (not run)
- **A shared base class.** Make Chest and the Lock extend one `Usable` class with `use(hero)`
  and a Reach built in. Trade-off: the next usable thing (a lever, the stairs) costs one
  method, but a class for two users is early. (not run)
