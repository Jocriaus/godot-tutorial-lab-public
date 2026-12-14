# Step 20: Bats and drops: other ways

Other ways to build what step 20 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the bat extends `Foe` but has no Agent, and replaces Foe's `_physics_process()`
with one that has no gravity. Its states set its whole velocity: `fly_to()` steers along the
ground and climbs to its height on its own, a swoop dives straight at the hero's chest and on
past. Each foe has a `LootTable` resource, lines of a pickup scene (or none), a weight and a
count, as game 09's tables; Foe listens to its own `fell` and lays what the table rolls on the
floor. The generator for each drop comes from the run's seed, the floor and how many drops came
before, a count kept in the save.

Other ways:

**Flying**
- ★ **A height child instead of a flying root.** Keep the bat's root on the floor, with the
  shadow fixed under it, and move a child holding the picture, body and boxes up and down.
  Trade-off: no shadow to pin each frame, and the root's position is always where the bat is
  over the floor; but a CharacterBody3D's shape then moves inside it, which `move_and_slide()`
  doesn't expect. (not run)
- **Gravity left on.** Keep Foe's `_physics_process()`: the states set the velocity every frame,
  so gravity would only take one frame's pull off it, and the bat would hover a little lower.
  Trade-off: it works by accident; the override says what a flyer is. (not run)
- **A path to fly.** A `Path3D` round the room with a `PathFollow3D` the bat rides between
  swoops. Trade-off: a designed, readable loop, set per room; the lesson's circle follows the
  hero wherever they are. (not run)
- **A tween for the swoop.** Tween the position along a curve down to the hero and back up.
  Trade-off: a smooth arc, but a tween goes through walls, and a hit midway must kill it. (not run)
- **A navigation map for flyers.** A second NavigationRegion3D on a map of its own, baked
  without the water and low props, for an agent that still goes round pillars. Trade-off: a
  second bake to keep up to date; a bat that ignores the mesh is the point of the lesson.
  (not run)
- **Bats that keep apart.** Steer each bat away from bats within a metre. Trade-off: several bats
  look like a flock, not a stack; one more loop over a group each frame. (not run)

**Loot tables**
- ★ **A table in code.** A Dictionary of what to how often, and `rand_weighted()` over its
  values. Trade-off: no resource or Inspector, one line per table; the resource lets a designer
  tune drops without touching code. A probe drew from one. (run)

  ```gdscript
  const DROPS := {"": 5.0, "coin": 4.0, "heart": 1.0}
  var what: String = DROPS.keys()[rng.rand_weighted(PackedFloat32Array(DROPS.values()))]
  ```
- **The weighted pick by hand.** A random number up to the weights' total, then subtract each
  weight until it goes below 0: what `rand_weighted()` does for you. Trade-off: worth writing
  once to see it, no reason to keep. (run)
- ★ **The chances in the Inspector.** Game 09's table is `@tool` and lists each line's chance
  as a percentage under its lines. Trade-off: forty more lines of editor code, handy once tables
  grow. (not run)
- **Bad-luck protection.** Count drops that gave nothing and force a coin after, say, four.
  Trade-off: kinder streaks, at the cost of the weights no longer being the whole truth. (not run)
- **The floor's tables, not the foe's.** The room's table rolls for every foe, so lower floors
  can be richer. Trade-off: the outline gives each floor its foes' weights (step 26); a table
  per foe kind per floor is the general case, a Dictionary of them. (not run)

**Drops and the seed**
- **Keep the generator, not a count.** One generator for the floor's drops, its `state` saved.
  Trade-off: no new generator a drop, but the state is a 64-bit number and JSON keeps only 53
  bits: a probe resumed exactly from the state kept as text and not from it kept as a number.
  (run)

  ```gdscript
  Saves.state["drops_state"] = str(rng.state)
  rng.state = String(Saves.state["drops_state"]).to_int()
  ```
- **Unseeded drops.** `randi()` and friends from the global generator. Trade-off: simplest, but a
  seed shared between players gives different drops, and the outline promises the same run.
  (not run)

**Pickups**
- ★ **Pulled in.** Within two metres of a hero, a pickup moves towards them with
  `move_toward()`. Trade-off: no fiddly last step to collect a coin; it changes how a room plays.
  (run)

  ```gdscript
  global_position = global_position.move_toward(hero.global_position, 4.0 * delta)
  ```
- **A pop on landing.** Tween the picture up and down once as the pickup appears, a little arc.
  Trade-off: reads as "something fell out"; one more tween. (not run)
- **Gone in time.** A Timer that blinks the pickup and frees it after ten seconds. Trade-off:
  rooms don't fill with coins, but the player feels rushed. (not run)
- **One pickup scene, a resource for what it gives.** Pickup reads coins, hearts, sound and
  picture from a small resource, so a new pickup is a new `.tres`, not a new scene. Trade-off:
  one more resource type; two pickups don't need it yet. (not run)
- **Sounds from the hero.** The hero plays the pickup's sound, so it isn't left behind. Trade-off:
  the hero needs to know about pickups; the lesson's left-behind player frees itself and needs
  no one. (not run)
