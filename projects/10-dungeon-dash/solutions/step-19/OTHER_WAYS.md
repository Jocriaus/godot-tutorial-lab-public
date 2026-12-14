# Step 19: An archer: other ways

Other ways to build what step 19 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: what the blob and the archer share (health, the hurtbox, knockback, the voice,
finding heroes and walking the navigation mesh) moves into a `Foe` class that both extend. The
arrow is an Area3D moved by hand each physics frame, gone when it meets a Hurtbox, which it
hurts, or a wall; it shows one of eight drawn frames, picked from the angle the screen shows.
The archer's `Sight` is a RayCast3D on the world layer only, pointed at the hero and asked at
once with `force_raycast_update()`. The aim follows the hero, then is set for its last fifth of
a second while the bow glints, the warning, and the shot goes along it.

Other ways:

**Line of sight**
- ★ **Ask the physics space, no node.** `intersect_ray()` answers with a Dictionary, empty when
  nothing is in the way. Trade-off: no node to see or tweak in the editor, and no debug line; but
  any number of rays a frame, from anywhere. A probe's ray behind the west pillar stopped on the
  room's GridMap at (3.5, 0.95, 3.0); stepped out, it came back empty. (run)

  ```gdscript
  var query := PhysicsRayQueryParameters3D.create(eye, chest, 1)
  var clear := get_world_3d().direct_space_state.intersect_ray(query).is_empty()
  ```
- **A thick ray: ShapeCast3D.** Sweeps a small sphere instead of a line, so a hero half behind a
  pillar's edge counts as hidden, as an arrow of that width would be stopped. Trade-off: dearer
  than a ray, and the archer gets shyer near corners. Call `force_shapecast_update()` as the
  lesson calls `force_raycast_update()`. (run)
- **A ray left on, read next frame.** Set `target_position` each frame and read `is_colliding()`
  without forcing. Trade-off: the answer is a frame late and the target must be set first; the
  forced update answers now, which suits a question asked once a frame anyway. (not run)
- **A cone of sight.** Also ask that the hero be in front: `archer.aim_way.dot(way) > 0.5`.
  Trade-off: a hero who sneaks up behind is not seen, a stealth game's rule; this archer turns
  to watch all round. (not run)

**The arrow**
- ★ **Frames from the camera.** Measure the screen angle with the camera itself:
  `unproject_position()` of the arrow's start and of a point a metre along its way. Trade-off: the
  camera must exist, so not in `launch()` before the arrow joins the tree; it stays right for any
  camera, where `SQUASH` is right only for this one's 30°. A probe agreed with `frame_for()` at
  10°, 30°, 45°, 60°, 70° and 80°; a world angle with no squash picks the wrong frame at 30° and
  70°. (run)

  ```gdscript
  var a := camera.unproject_position(global_position)
  var b := camera.unproject_position(global_position + _way)
  frame = posmod(roundi((b - a).angle() / (PI / 4.0)), 8)
  ```
- **A flat arrow, turned.** A Sprite3D lying on the floor's plane, no billboard, turned about Y to
  any angle. Trade-off: no eight-way rounding, but seen from 30° up it shows at half its length,
  and turned pixels crawl, which step 13 worked to stop. (not run)
- **A body, not an area.** A CharacterBody3D arrow with `move_and_collide()` gets the collision
  back with its point and normal, to stick in walls. Trade-off: bodies don't collide with areas,
  so it would meet the hero's body, not the hurtbox step 15 made; a dodge's invulnerability
  would then need its own check. (not run)
- **No arrow at all: a hitscan.** When the aim ends, a ray along it hurts the first hero it meets,
  at once. Trade-off: no dodging after the release, so the glint must carry all the warning; a
  flying arrow gives a second chance. (not run)
- **Lead the hero.** Aim where they will be: their velocity times the arrow's flight time.
  Trade-off: a hero running straight is always hit, which makes a dodge-roll game feel unfair;
  the straight aim plus a warning is readable. (API checked)

  ```gdscript
  var flight := archer.distance_to(hero) / Arrow.SPEED
  var ahead := hero.global_position + (hero as CharacterBody3D).velocity * flight
  ```
- **A pool of arrows.** Keep a few arrows and reuse them, hidden, instead of freeing. Trade-off:
  making a tiny scene is cheap in Godot; a pool pays off with hundreds of shots at once. (not run)
- **Swords that send arrows back.** Give the arrow a mask bit for the hero's sword and turn it
  round, now on the foes' layers, when a swing meets it. Trade-off: a fun skill to add, and the
  arrow then needs to know whose it is. (not run)

**The warning**
- ★ **A line on the floor.** During the warning, a thin quad from the bow along the aim shows the
  arrow's path. Trade-off: clearer than a glint, much less in the pixel-art spirit. (not run)
- **A tint, not a sprite.** Turn the archer red for the warning, through a uniform like the flash
  shader's. Trade-off: the flash shader already uses white for hits; red wants a colour uniform
  and a second tween. (not run)
- **The glint all through the aim.** Show it from the start. Trade-off: simpler, but the moment
  the aim is set is the moment to roll, and a glint at that moment says so. (not run)

**Moving**
- **The best spot to back off to.** Try eight spots round the archer and take the reachable one
  furthest from the hero, each pulled onto the mesh with `map_get_closest_point()`. Trade-off:
  better in corners, eight queries a retreat. The map answers only once it has taken in the
  region: a probe got (0, 0, 0) on its first update and (1.75, 0.5, 4.0) on its second, 0.5 m up
  as the whole mesh is. (run)

  ```gdscript
  var map := get_world_3d().navigation_map
  var spot := NavigationServer3D.map_get_closest_point(map, wished)
  ```
- **Look for a clear shot.** In Watch, an archer that can't see the hero walks sideways until it
  can. Trade-off: a harder foe; hiding behind a pillar, the counter this room teaches, stops
  working. (not run)

**Sharing code between foes**
- ★ **Parts, not a parent.** Instead of `Foe`, small nodes each foe adds as children: Health,
  Knockback, Seeker. Trade-off: more nodes and wiring per foe; the parent class is shorter while
  every foe is a CharacterBody3D with the same needs. Step 20's bat tests this: it flies and
  ignores the mesh. (not run)
- **One Hurt state for all.** A `foe_states/hurt.gd` with exports for the last action ("burst",
  "fall") and the state to go back to, used by both machines. Trade-off: two exports to set per
  foe against one fewer script each; the two Hurts differ only in those names. (not run)
- **Duplicate the blob's code.** Copy what the archer needs from `blob.gd`. Trade-off: no new
  class to learn now, but a fix to knockback must then be made twice, and three times with the
  bat. (not run)
