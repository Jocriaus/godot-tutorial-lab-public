# 10 Dungeon Dash: other ways

Each step's folder has an `OTHER_WAYS.md`: other ways to build what the step builds, in code or with Godot's own features, beside the way the lesson does it. This page holds the ideas that apply to many steps, and points to the step pages that try them.

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch. A pattern below that sums up other pages carries the marks those pages give.

## Patterns across the lesson

### Part 1: a game that starts, pauses and saves (steps 1 to 8)

- **P1 ★ The editor, text or code.** Most of what the editor sets up can also be written: the
  `[display]` and `[rendering]` lines of `project.godot` (step 1), the `[autoload]` list (step 2),
  the actions (`InputMap.add_action()`, step 3) and the MeshLibrary (`create_item()` and
  `ResourceSaver.save()`, step 4). Text suits a second project set up the same way, and code suits
  things made from data. Trade-off: a mistyped key in `project.godot` is ignored without a warning,
  an open editor writes over the file, and a library built in code has no previews in the GridMap
  palette. (steps 1 to 4: run and not run)
- **P2 ★ How the picture gets to 320 × 180.** The menus stretch as `canvas_items` in whole
  multiples, and the 3D is drawn small by Project Settings' **Scaling 3D** at Nearest, kept at the
  menus' pixel size by `_fit_pixels()` (step 5). Stretch mode `viewport` draws everything at 320 ×
  180 and matched it in 97% of the pixels (step 5, run); a SubViewport one pixel larger than the
  view lets the picture slide in quarter pixels (step 13). An orthographic camera snaps exactly
  everywhere but loses the room's depth (steps 5 and 13). On a 16:10 screen, the stretch aspect
  Expand shows 320 × 200 instead of bands (step 41, run).
- **P3 Sprites in a 3D world.** The hero is five AnimatedSprite3D layers, Y-billboard, Alpha Cut
  Opaque Pre-Pass, ordered by Sorting Offset. Discard loses that order and Disabled keeps the hero
  out of the depth that step 11's blur reads (step 6, run). The flash is a shader of the game's own
  on every sprite layer, which a script hands each frame's sheet (step 15; from step 29 the
  FlashSprite script). One material per sheet, with an `instance uniform` for each sprite's flash,
  needs no code each frame while all of a sprite's frames are on one sheet (step 29, run).
- **P4 What a save is.** The lesson's save is a Dictionary written as JSON, with `"version"`, a
  `.tmp` file and backups. Other ways: a Resource class saved as `.tres` (typed, but it can carry a
  script, so never load one a stranger sends), `var_to_str()` for vectors (step 8, run), the floor
  plan itself instead of the seed (step 33). Each page says what the save gains and what it costs.

### Part 2: the HD-2D look (steps 9 to 13)

- **P1 ★ Measure the look.** Every step in this part changes how the room looks, so each page
  measures the change in pixels from a screenshot rather than by eye: exponential fog dimmed the
  front wall nearly as much as the back (step 10), a doorway light spread thin moved the floor's
  blue by about 15 of 255 (step 12), the camera's snap changed at most about 5% of the pixels a
  frame (step 13). Do the same before you keep a change: take a screenshot before and after, and
  compare.
- **P2 What Compatibility draws.** The lesson keeps the GL Compatibility renderer for the Web
  export. It doesn't draw volumetric fog (step 10) or the camera's own depth of field (step 11:
  Godot warns it needs Forward+ or Mobile), it adds a shadowed light in a pass of its own, so it
  brightens more than the same light without a shadow (step 10), and it keeps colours brighter than
  white for the glow (step 11, run). So the lesson builds the blur itself, in a shader on a quad
  under the camera.
- **P3 Light by node, script or animation.** Each fire's light drifts along `FastNoiseLite` noise
  from a short script; an AnimationPlayer draws the rhythm on a timeline instead (step 9). Spot
  lights give pools and leave ceilings dark (steps 9 and 12). Compatibility draws at most 8 lights
  on one object, so fewer, larger lights leave headroom (step 9).
- **P4 Pixels that hold still.** The lesson's camera moves in whole texels. Other ways: smooth
  motion with the leftover in a SubViewport, an orthographic camera, a fixed camera per room, or
  snapping the sprites too (step 13). Step 36's camera for two keeps the same rule.

### Part 3: the hero, enemies and fights (steps 14 to 21)

- **P1 ★ State machines.** The lesson's machine is flat: six state nodes, each with its own script
  and list of next states, and the combo is one Attack state restarted. Game 06's machine adds
  parent states and a stack; an AnimationTree state machine plays animations but still needs code
  for the rules (step 14). Foes share a Foe base class; small parts (Health, Knockback, Seeker) are
  the other way (step 19).
- **P2 ★ Areas or queries.** The sword's reach is an Area3D that `strike()` asks, once per swing,
  for every Hurtbox inside it. `area_entered` misses a foe already in reach on a combo's next swing
  (step 15). `intersect_shape()` and `intersect_ray()` need no node and answer at once (steps 15 and
  19, run), and a ShapeCast3D is a thick ray with a node you can see (steps 19 and 27).
- **P3 Who tells whom.** Game emits one `changed` for the HUD (step 16); one signal per number, a
  HUD that reads every frame, an Events bus (from step 21) and a Room that counts its own foes (step
  21) are the other ways. A signal goes up to the node that owns both sides; the bus carries news
  many scenes send. The rule from step 29: no script reaches into another scene by path.
- **P4 Navigation.** A blob that walks straight at the hero stops at the first pillar (step 17,
  run). The lesson bakes each room's navigation mesh when the room loads, a physics frame after the
  GridMap makes its colliders (steps 17 and 22, run); baking each template in the editor costs
  nothing at load time but must be redone after every change (step 22). Avoidance keeps several foes
  apart (steps 17 and 20).
- **P5 Data as Resources.** Loot and foe tables are `.tres` files with weights, so they can be tuned
  in the Inspector. A Dictionary and `rand_weighted()` in code is the short way (step 20, run).
- **P6 Feel.** Hit stop by `Engine.time_scale` 0, a shake in texels, knockback spent by the Hurt
  state (step 18). Slow motion, stopping only the two fighters, a shake that moves the camera and
  one shared Knockback node are on step 18's page.

### Part 4: a run of seeded rooms (steps 22 to 28)

- **P1 ★ A generator for each use.** `Game.rng_for(floor, "layout")` makes a fresh generator from
  the seed, the floor and the use, so drawing from one use never moves another: a drop rolled in one
  room can't change the next floor's layout. One generator kept going, with its `state` saved,
  replays exactly but ties every draw to every draw before it (step 23, run). The same rule keeps
  one player's rooms as they were when a second player joins: the extra foes are a second roll after
  the first (step 37).
- **P2 Rooms as scenes.** Three room templates inherit one room scene, and doors are scenes of their
  own. Rooms drawn as text, painted into a GridMap by a script, are quick to write and to generate
  but can't be seen in the editor (step 22, run). The lesson builds one room at a time; with the
  whole floor built at once a door needs no build, but eight rooms of lights, foes and physics run
  together unless the far ones are turned off (step 24).
- **P3 Save the dice or what they gave.** The save keeps the seed and what the player did, and
  builds everything else again. The plan's fingerprint notices when an update makes a different
  floor from the same seed (step 33). Writing the plan itself into the save survives any change;
  floor 2 of MOSS took 333 characters of JSON (step 33, run).
- **P4 ★ Check a generator over many seeds.** Step 23's page grew 300 floors in a probe to count
  corridors and branches; step 43's page checks a thousand floors for what every floor must have, in
  44 ms (run). One seed played through finds the bugs of play; many seeds find the rare bad floor.

### Part 5: architecture, Themes, audio and saves (steps 29 to 33)

- **P1 ★ Finding nodes.** Inside a scene: `$Path`, `%UniqueName` (stays inside its scene; step 29,
  run) or an exported node. Across scenes: signals, the Events bus, groups, or the parent handing a
  node over (step 29). A grep for paths that leave their scene runs without Godot, on a build server
  (step 29, run).
- **P2 Themes.** The UI kit is the project theme; the HUD's own theme holds type variations with no
  font, so the project's large-text setting still reaches it. A theme on an outer Control, a theme
  built in code, or overrides on each node are on step 30's page (run).
- **P3 Sound.** Buses route the dungeon's sounds through a Reverb and duck the music under the roar
  with a sidechain Compressor. A tween on the bus's volume does the duck in code (step 31, run);
  buses can be made in code too.
- **P4 When and how to save.** The lesson autosaves at safe moments (a cleared room, the foot of the
  stairs) and keeps three backups. A save on a timer loses less in a crash but can land mid fight;
  backups by date are easier to read (step 32).

### Part 6: two players (steps 34 to 38)

- **P1 ★ Whose press is it?** Every input event names its device; the hero's PlayerInput takes
  presses only from its own device and asks `Input` what that device holds. Copied actions per
  player (`p1_attack`, `p2_attack`) let `Input` do all the work but must be copied again after every
  rebind; events alone, with no polling, need one entry per binding (step 34).
- **P2 One picture for two.** The camera follows the middle of the pair and a leash holds each hero
  within 8 m of their partner, so both stay in the picture. The middle of a group works for three or
  four; a Camera2D zooms out instead (a 2D game only, as pixels shrink); split screen gives each
  player half the picture (step 36).
- **P3 Rules for two.** A fallen hero waits for a partner's help; a cleared room revives them; the
  run ends only when both are down. Hold to help, a time to bleed out, shared hearts and tougher
  foes instead of more are on step 37's page.
- **P4 Prompts per player.** Each hero's prompt shows their own device's key or button. A prompt
  over the thing instead of the hero, prompts kept apart when they meet, and Reaches that tell the
  hero are on step 38's page.

### Wrap-up: a release build (steps 39 to 43)

- **P1 ★ One number for the version.** Project Settings holds 1.0.0: the export writes it into the
  `.exe` and the title shows it (step 39); the installer script types it again. A git tag can write
  it before each export (step 39), and Inno Setup can read it from the `.exe` instead of typing it
  (step 40, run).
- **P2 Where the files go.** An exported game saves in the player's user folder, or beside the
  `.exe` when it is portable (step 40). A Linux build needs its executable bit kept: a `tar.gz`
  keeps it, a zip made on Windows doesn't (step 41, run).
- **P3 Errors in a release.** A Logger added with `OS.add_logger()` hears every error and warning in
  a release too, so the game can ask for the log (step 39, run).
- **P4 ★ Tests at every size.** One rule in one function (most of the lesson's tests), a thousand
  generated floors (step 43, run), a bot that plays a seeded run from the first room to the Warden
  (`test_s28_a_bot_plays_a_seeded_run`), and a recorded run played back (step 43). The bot found a
  real bug in step 24's doors while it was being written.

### Running and checking, every step

- `godot --path <project> --quit-after 30` starts the game without the editor and stops it
  (step 1, run); `--fixed-fps 60` gives every frame the same time, so a run repeats exactly.
- **Project Settings > Editor > Run > Main Run Args** with `-- --seed=MOSS` starts a chosen floor
  from F5 (step 23).
- While the game runs, the Scene dock's **Remote** tab shows the autoloads (`Game`, `Saves`) and
  each node's properties live; **Project > Open User Data Folder** shows the saves, their backups,
  the settings and the achievements.
- `godot --headless --fixed-fps 60 --path <project> --script res://tests/run_tests.gd` runs every
  test and ends with exit code 0 for a pass (step 43, run).

## Each step

- [Step 1: Create your project](step-01/OTHER_WAYS.md)
- [Step 2: Copy the starter files](step-02/OTHER_WAYS.md)
- [Step 3: Actions in the Input Map](step-03/OTHER_WAYS.md)
- [Step 4: Blocks and a MeshLibrary](step-04/OTHER_WAYS.md)
- [Step 5: A room and the HD-2D camera](step-05/OTHER_WAYS.md)
- [Step 6: The hero as billboards](step-06/OTHER_WAYS.md)
- [Step 7: Title, pause and the dungeon](step-07/OTHER_WAYS.md)
- [Step 8: Save data for this game](step-08/OTHER_WAYS.md)
- [Step 9: Torches that light sprites](step-09/OTHER_WAYS.md)
- [Step 10: Shadows and depth](step-10/OTHER_WAYS.md)
- [Step 11: Glow and depth of field](step-11/OTHER_WAYS.md)
- [Step 12: Light through a doorway](step-12/OTHER_WAYS.md)
- [Step 13: Pixels that hold still](step-13/OTHER_WAYS.md)
- [Step 14: The hero's state machine](step-14/OTHER_WAYS.md)
- [Step 15: Hits in 3D](step-15/OTHER_WAYS.md)
- [Step 16: Hearts, coins and keys on the HUD](step-16/OTHER_WAYS.md)
- [Step 17: The first enemy](step-17/OTHER_WAYS.md)
- [Step 18: Hits that feel hard](step-18/OTHER_WAYS.md)
- [Step 19: An archer](step-19/OTHER_WAYS.md)
- [Step 20: Bats and drops](step-20/OTHER_WAYS.md)
- [Step 21: Rooms that lock until cleared](step-21/OTHER_WAYS.md)
- [Step 22: Rooms as scenes](step-22/OTHER_WAYS.md)
- [Step 23: A floor from the seed](step-23/OTHER_WAYS.md)
- [Step 24: Moving between rooms](step-24/OTHER_WAYS.md)
- [Step 25: Keys, a locked door and treasure](step-25/OTHER_WAYS.md)
- [Step 26: Three floors](step-26/OTHER_WAYS.md)
- [Step 27: The Warden](step-27/OTHER_WAYS.md)
- [Step 28: Win and lose](step-28/OTHER_WAYS.md)
- [Step 29: How the project fits together](step-29/OTHER_WAYS.md)
- [Step 30: A Theme of your own](step-30/OTHER_WAYS.md)
- [Step 31: Audio buses](step-31/OTHER_WAYS.md)
- [Step 32: Autosave and rolling backups](step-32/OTHER_WAYS.md)
- [Step 33: What a run's save holds](step-33/OTHER_WAYS.md)
- [Step 34: Which device pressed it](step-34/OTHER_WAYS.md)
- [Step 35: Player 2 joins](step-35/OTHER_WAYS.md)
- [Step 36: One camera for two](step-36/OTHER_WAYS.md)
- [Step 37: Playing together](step-37/OTHER_WAYS.md)
- [Step 38: Prompts for each player](step-38/OTHER_WAYS.md)
- [Step 39: A release checklist](step-39/OTHER_WAYS.md)
- [Step 40: A portable build and an installer](step-40/OTHER_WAYS.md)
- [Step 41: Linux and the Steam Deck](step-41/OTHER_WAYS.md)
- [Step 42: How the art and sounds were made](step-42/OTHER_WAYS.md)
- [Step 43: Run the tests](step-43/OTHER_WAYS.md)
