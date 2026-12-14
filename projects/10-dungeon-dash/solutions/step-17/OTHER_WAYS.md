# Step 17: The first enemy: other ways

Other ways to build what step 17 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a NavigationRegion3D baked in the editor from **Static Colliders** of the nodes in
the group `navigation` (the room, the braziers, the crystal, the pots), with the default 0.5 m
agent radius. The blob's NavigationAgent3D asks for a path each frame and walks to the next
point; its **Path Height Offset** 0.5 brings the points down from the mesh, which lies half a
metre over the floor, to its feet. A machine of the step 14 kind runs Wander, Chase, Lunge and
Hurt, and the blob finds the nearest hero through the group `heroes`.

Other ways:
- ★ **Walk straight at the hero.** No navigation: point at the hero and go. Trade-off: the blob
  pushes into the first pillar between them and stays there; with the chase swapped for that,
  the test with the hero behind a pillar failed (the blob never came within lunging distance in
  4 s). (run)
- ★ **Bake when the room loads.** Call `bake_navigation_mesh(false)` on the region in code, as
  Part 4's generated rooms may want. Trade-off: a GridMap makes its collision a physics frame
  after it enters the tree, so a bake in its first frame found nothing (0 polygons); one frame
  later it baked the room's 26 polygons in about 2 ms. (run)

  ```gdscript
  await get_tree().physics_frame
  $Navigation.bake_navigation_mesh(false)
  ```
- **Bake from Mesh Instances**, the default. Trade-off: the braziers, crystal and pots are
  sprites, not meshes, so they would leave no holes (not run), and a bake in a running game warns
  "Source geometry parsing for navigation mesh baking had to parse RenderingServer meshes at
  runtime." (run)
- **The region as the parent.** Put the room and props under the NavigationRegion3D and keep the
  default **Root Node Children**. Trade-off: every path to them changes (the room's is in step 5's
  tests), and a prop added elsewhere is left out. (run)
- **A smaller agent radius.** 0.25 m lets the blob through the 1 m gaps behind the pillars.
  Trade-off: the 1 m thick walls no longer erode away, so islands of mesh appear on their tops
  (the bake reached y 3.5), and a target snapped to the closest point can land up there. (run)
- **Navigation in the MeshLibrary.** Give each floor block a navigation mesh of its own and turn
  on the GridMap's **Bake Navigation**: every floor cell is a region. Trade-off: nothing keeps
  the blob a radius away from walls and pillars, and the props make no holes. (not run)
- **A grid of your own.** `AStarGrid2D` over the room's 13 x 9 cells, marking the walls, pillars
  and props solid. Trade-off: you keep the solid cells up to date yourself, and paths step from
  cell to cell unless you smooth them. (not run)
- ★ **Avoidance.** Turn on the agent's **Avoidance**, hand it the wanted velocity with
  `velocity = ...` and move in its `velocity_computed` signal, so blobs part round each other.
  Trade-off: one more step between deciding and moving, for a room with one blob; worth it when
  step 20 brings several. (not run)
- **A target set by the dungeon.** `@export var target: Node3D` filled by the dungeon, in place of
  the group. Trade-off: with Player 2 (step 35) the blob should chase the nearer hero, which the
  group gives for free. (not run)
- **Lose by watching the hearts.** The dungeon could end the run when `Game.changed` brings the
  hearts to 0. Trade-off: the end screen would cover the hero's fall; waiting for `fell` lets
  the down animation play first. (not run)
