# Step 24: Moving between rooms: other ways

Other ways to build what step 24 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: each Door has an Exit, an Area3D in the niche beyond the bars that only heroes set
off. Its room passes `left(side)` on to the dungeon. The dungeon defers the change to the end of
the physics step. It then frees the room, builds the plan's next room in its place, and puts the
hero at the Entry of the door they came in by. The camera cuts to them. A fight room the hero
hasn't cleared gets foes from the floor's FoeTable, drawn with a generator of the room's own, at
the template's spawn points. The room counts as cleared when its last foe falls, and Game keeps
the cleared rooms in the save. In a headless probe a change took 6 to 13 ms into an empty room
and 37 to 51 ms into a fight room. (run)

Other ways:

**Going from room to room**
- ★ **A fade.** Fade a full-screen ColorRect to black, change rooms, and fade back. 4.7's
  `Tween.tween_await()` can hold the fade until a signal arrives, for example a room's "ready"
  signal (it exists in 4.7.2: API checked). Trade-off: it hides the hitch of building a room,
  but every door then costs half a second. (API checked)

  ```gdscript
  var tween := create_tween()
  tween.tween_property(fade, "modulate:a", 1.0, 0.15)
  tween.tween_callback(_change_room.bind(side))
  tween.tween_property(fade, "modulate:a", 0.0, 0.15)
  ```
- **A camera that slides.** Keep both rooms for a moment, side by side 13 or 9 m apart, and tween
  the camera across before freeing the old one, as many top-down adventures scroll. Trade-off: it
  shows the dungeon is one place, but the rooms need positions of their own, and so does the
  navigation map. (not run)
- **The whole floor loaded.** Build every room of the floor at once, each at its grid cell times
  the room's size, and only move the camera. Trade-off: no build when you walk through a door,
  but eight rooms of lights, foes and physics all run at once unless you turn the far ones off
  with `process_mode` and `visible`. (not run)
- **One scene per room.** Make each room a full scene with its own hero and camera, and call
  `change_scene_to_packed()`. Everything that lasts (hearts, keys, the cleared rooms) is in Game
  already. Trade-off: each room is simple, but the HUD, music and pause menu restart at every
  door. (not run)

**Noticing the hero has left**
- **Check the position.** Each physics frame, test whether the hero is past a wall line, for
  example `hero.position.x < -0.3` for west. Trade-off: no areas, but the numbers have to match
  the walls, and a template with a different size breaks them. (not run)
- **The bus.** Emit `Events.room_left` from the Door instead of passing a signal up through the
  Room. Trade-off: the dungeon need not connect each new room, but anything can then send a hero
  through a door. (not run)

**Filling rooms**
- **Reuse step 20's LootTable.** Its lines already hold a scene, a weight, and least and most.
  Trade-off: no new class, but the field is called `pickup` and the count is per line rather
  than per room. (not run)
- **Shuffle the spawn points.** Draw which spawn each foe takes from the room's generator, with
  a shuffle of your own. `Array.shuffle()` uses the global generator: after `seed(5)` it gave
  the same order twice in a probe, so it follows `seed()`, not your RandomNumberGenerator.
  (run)

  ```gdscript
  for i in range(spots.size() - 1, 0, -1):
  	var j := rng.randi_range(0, i)
  	var swap := spots[i]
  	spots[i] = spots[j]
  	spots[j] = swap
  ```
- **Spread the cost.** Add one foe per frame, or instantiate the floor's foe scenes once and keep
  them in a pool, if the 37 to 51 ms build of a fight room shows. (not run)

**Keeping what's cleared**
- **A Dictionary keyed by Vector2i.** `{Vector2i(3, 2): true}` reads more clearly than text,
  but JSON turns its keys into text anyway. Turn them back with `str_to_var()` or keep text, as
  the lesson does. (not run)
- **Remember the foes left.** Save which foes still stand when the hero leaves a room
  unfinished, so they don't come back at full health. Trade-off: fairer, but more to save. (not
  run)
