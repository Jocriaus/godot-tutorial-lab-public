# Step 23: A floor from the seed: other ways

Other ways to build what step 23 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: FloorPlan is a class of plain data. It walks from the middle of a 5 × 5 grid, one
random side at a time, until it has made 7 to 9 rooms. It opens a door only when it steps into a
new cell, so the rooms form a tree: every room can be reached, and there are no loops. The
farthest room from the start holds the stairs; on a tree that room has one door. The key and the
chest take the farthest rooms left that have one door. A second generator picks each room's
template, so adding a template never moves a room. Game makes the plan from `rng_for(floor,
"layout")` and `rng_for(floor, "templates")`, and the dungeon builds the room the hero is in
from it. A run without a seed keeps the scene's own room.

Other ways:

**Laying out the rooms**
- ★ **Grow from any room.** Each step picks one of the rooms made so far, not the one the walk
  stands in, and adds a room beside it. Trade-off: the floor branches more and runs in long
  corridors less. In a probe over 300 seeds, 13 floors grown this way were a single corridor and
  471 rooms had three or more doors. The lesson's walk gave 84 and 284. (run)

  ```gdscript
  while made.size() < count:
  	var from: Vector2i = made[layout.randi_range(0, made.size() - 1)]
  	var side := layout.randi_range(0, 3)
  	var next := from + STEPS[side]
  	if Rect2i(0, 0, SIZE, SIZE).has_point(next) and not doors.has(next):
  		doors[from] |= 1 << side
  		doors[next] = 1 << ((side + 2) % 4)
  		made.append(next)
  ```
- **A few loops.** Sometimes open a door into a room the walk has already made, so there are two
  ways round. Trade-off: the floor is less of a dead-end crawl, but the farthest room may then
  have two doors. Pick the stairs from the rooms with one door instead, and check there is one. In
  a probe with a one-in-five chance, 300 floors gained 62 extra doors, and every floor still had a
  one-door room besides the start. (run)

  ```gdscript
  elif doors[at] & (1 << side) == 0 and layout.randf() < 0.2:
  	doors[at] |= 1 << side
  	doors[next] |= 1 << ((side + 2) % 4)
  ```
- **A maze over the grid.** Shuffle the 25 cells' walls and join cells with randomized Kruskal or
  Prim, then keep a part of the tree near the start. Trade-off: it is a well-known algorithm with
  even, maze-like floors, but there is more code and a less obvious size. (not run)
- **Hand-made floors.** Draw a few floor layouts, as Resources or as lines of text, and let the
  seed pick one and mirror or turn it. Trade-off: every floor is one you have tried, but players
  learn them quickly. (not run)

**Distances and room kinds**
- **AStar2D over the rooms.** Add a point per room and connect the rooms that share a door;
  `get_id_path()` gives the path, and its length less one is the steps from the start. In a probe
  over 300 floors it gave the same numbers as the lesson's breadth-first search. Trade-off: it is
  more code for a grid this small, but the same graph can later find the path a mini-map draws.
  (run)

  ```gdscript
  var astar := AStar2D.new()
  for at: Vector2i in plan.kinds:
  	astar.add_point(ids[at], Vector2(at))
  # one connect_points(ids[a], ids[b], false) per door, then:
  var path := astar.get_id_path(ids[plan.start], ids[room])
  ```
- **The key far from the stairs.** Put the key in the one-door room farthest from the stairs
  room, rather than from the start, so the player crosses the floor twice. (not run)
- **Templates by kind.** Keep a list of templates for each Kind, or weights as step 20's loot
  tables do, so a key room can have a pedestal and a fight room more cover. (API checked)

  ```gdscript
  const BY_KIND := {FloorPlan.Kind.START: ["res://scenes/rooms/hall.tscn"]}
  ```

**Keeping the plan**
- **Store the plan in the save.** Write the kinds, doors and templates into the save instead of
  making them again from the seed. Trade-off: the save is bigger, but a template added after the
  save can't change a floor someone is halfway through. Game 09 kept the seed and refused saves
  made with an older layout instead; step 33 returns to this. (not run)
- **An array of 25 cells.** A `PackedInt32Array` with index `y * 5 + x` holds the same as the
  Dictionaries, with no Vector2i keys. Trade-off: it is compact and quick to compare, but
  harder to read. (run)

  ```gdscript
  var cells := PackedInt32Array()
  cells.resize(SIZE * SIZE)
  cells[at.y * SIZE + at.x] = FloorPlan.Kind.FIGHT + 1  # 0 means no room
  ```
- **One generator kept going.** Keep a single RandomNumberGenerator and save its `state` instead
  of making one per use. Setting `state` back replays the same numbers (run), but then every draw
  moves the next, so a drop rolled earlier would change the floor. The lesson's streams avoid
  that. (run)

**The seed**
- **A LineEdit or a SpinBox.** Type the seed into a LineEdit, or pick a number in a SpinBox,
  instead of using the course's on-screen keyboard. Trade-off: this is less code, but it is no
  good with a controller alone, which the course's console-style rule asks for. (not run)
- **No seed screen at all.** Always pick the seed at random and show it in the pause menu.
  Godot 4 gives the global generator a random seed at start-up: two probe runs printed different
  first numbers without `randomize()`. (run)

**Trying a seed from the editor**
- **Main Run Args** with `-- --seed=MOSS`, as the lesson does; `++ --seed=MOSS` works too (run).
  **Debug > Customize Run Instances...** can give each running instance its own arguments.
  (not run)
- **An exported property.** Give the dungeon `@export var try_seed := ""` and use it when a run
  has no seed. Trade-off: it is easy to find in the Inspector, but it is saved in the scene and
  easy to leave set. (API checked)

**Printing the map**
- **`print_rich()`** colours the letters in the Output panel, for example
  `print_rich("[color=yellow]D[/color]")`; a terminal shows the colours too (run). Step 26 draws
  the map on screen instead.
