# 06 State Machine Hero

**Tested with:** Godot 4.7.2 stable, Compatibility renderer, Windows 10.

You build a side-scrolling sword hero who crosses a forest in three short
levels. The hero runs, jumps, swings a sword, dashes, gets hurt, gets
stunned by a charging thornback and raises a shield. Along the way, logs
shake and drop, thorn traps snap out in rhythm, a hermit wanders, talks and
runs from thornbacks, and each level's gate opens when the level is
cleared. Every one of those things is a *state machine*: something that is
in one state at a time, such as running, falling or stunned, with rules for
when it moves to another. Each is built in the form that suits it.

The hero first runs on true-or-false flags, and breaks. Then it runs on an
`enum` with `match`, which works until dash and stun are added. Then it
moves to one node per state, after which dash, stun and guard are easy to
add.

**You will learn:** `enum` and `match` state machines, and when they are
enough; one node per state, with enter and exit code; parent states; two
machines running at once; a state stack; states written as data; the
game's own flow as a machine; an AnimationTree that follows the code's
states; and rules that keep a new state from getting stuck. Part 4 tells
Xbox, PlayStation and Nintendo controllers apart, shows each one's button
glyphs, and makes remapped buttons survive a restart.

**Before you start:** the getting-started page and game 01. Game 03 taught
hitboxes, hurtboxes and named collision layers, and game 05 taught
AnimationPlayer, AnimationTree and `travel()`; this lesson uses them and
links back instead of teaching them again.

## How this lesson works

- **You build in your own new project,** not in this folder. Step 1 creates
  it.
- **The art, sounds and font are ready-made** in this lesson's `starter/`
  folder. You copy them in at step 2.
- **The menus come ready-made too.** `starter/shell/` holds game 01's title
  screen, pause menu, options, controls, button prompts and save slots, with
  01's game taken out. This course calls it the *shell*. Part 1 connects it
  to this game; you write every other scene and script yourself.
- **Every step ends with a checkpoint:** what to press, and what you should
  see. Don't move on until yours matches.
- **Stuck?** Each step links to a `solutions/step-XX/` folder. That is the
  project as it should look after the step. Open it in Godot (Project
  Manager > Import) and compare it with yours.
- **2D in Godot:** positions are in pixels. X points right and Y points
  *down*, so (0, −1) is up the screen. This game's screen is 320 pixels wide
  and 180 high.

## Part 1: a game that starts, pauses and saves

### Step 1: Create your project

**Goal:** make a new Godot project with this course's display settings for
pixel art, and a first scene that prints a message when the game starts.

**Nodes and settings:**

1. Open Godot 4.7.2. In the Project Manager, click **Create** and fill in:
   - **Project Name:** `State Machine Hero`. Godot names the project's
     folder after it: `state-machine-hero`.
   - **Project Path:** where that folder goes. Click **Browse**, pick a
     folder of your own, such as **Documents**, and leave **Create Folder**
     on.
   - **Renderer:** Compatibility

   Leave **Edit Now** ticked and click **Create**.

   ![The Create New Project dialog: Project Name reads State Machine Hero; Project Path ends in state-machine-hero, with Create Folder on and a green tick; Compatibility is chosen under Renderer. All three are boxed](../../docs/img/06/step-01-create.png)
2. Open **Project > Project Settings** and switch on **Advanced Settings**
   (top right). Set these values. You can type the name in brackets into
   the **Filter** box to find each one.

   | Setting | Value |
   | --- | --- |
   | Display > Window > Size > Viewport Width (`viewport_width`) | 320 |
   | Display > Window > Size > Viewport Height (`viewport_height`) | 180 |
   | Display > Window > Size > Window Width Override (`window_width_override`) | 1280 |
   | Display > Window > Size > Window Height Override (`window_height_override`) | 720 |
   | Display > Window > Stretch > Mode (`stretch/mode`) | canvas_items |
   | Display > Window > Stretch > Scale Mode (`scale_mode`) | integer |
   | Rendering > Textures > Canvas Textures > Default Texture Filter (`default_texture_filter`) | Nearest |
   | Rendering > 2D > Snap > Snap 2D Transforms to Pixel (`snap_2d_transforms_to_pixel`) | On |
   | Rendering > 2D > Snap > Snap 2D Vertices to Pixel (`snap_2d_vertices_to_pixel`) | On |

   These are game 05's display settings. Close Project Settings.
3. In the **FileSystem** dock, right-click `res://`, choose **Create New >
   Folder...** and make a folder named `scenes`. Make a second folder named
   `scripts`.
4. Choose **Scene > New Scene**. In the Scene dock, click **2D Scene**.
   Double-click the new `Node2D` and rename it `Level`.
5. Press **Ctrl+S** and save the scene as `res://scenes/forest_1.tscn`.
6. Right-click `Level` and choose **Attach Script**. Set **Template** to
   **Object: Empty** and **Path** to `res://scripts/level.gd`, then click
   **Create**.

**Code:** replace everything in `scripts/level.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## A level of the forest. For now it only says that the project runs.


func _ready() -> void:
	print("State Machine Hero ready")
```

**Why it works:** the game draws at 320×180 and is scaled up into the
1280×720 window in whole steps, so every game pixel becomes a sharp 4×4
square. A hero running at 90 pixels a second is often *between* two
pixels; the snap settings draw every sprite on a whole pixel while its real
position stays exact, so the edges of the sprites don't shimmer as they
move.

**Screenshot:** ![Project Settings on the General tab with Advanced Settings on, showing Rendering > 2D: under Snap, Snap 2D Transforms to Pixel and Snap 2D Vertices to Pixel are both On and boxed](../../docs/img/06/step-01.png)

A circular arrow next to a setting means it has been changed; click the
arrow to put the default back.

**Checkpoint:** press **F5**. The first time, Godot asks which scene to run:
click **Select Current**. A 1280×720 window opens, empty and grey, because
the scene has nothing to show yet. The **Output** panel at the bottom of the
editor shows `State Machine Hero ready`. Close the window.

**If it goes wrong:** *The two snap settings aren't in the list.* **Advanced
Settings** is off: switch it on at the top right of Project Settings.

**Solution:** [solutions/step-01/](solutions/step-01/)

### Step 2: Copy the starter files

**Goal:** bring in the lesson's art, animations, sounds and font, and the
course shell, then show the shell's title screen with this game's logo and
music.

**Nodes and settings:**

1. In Windows Explorer, open this lesson's `starter` folder. Copy its
   `assets` and `shell` folders into your project folder, next to
   `project.godot`. Don't copy `starter` itself: it holds a `.gdignore`
   file, which makes Godot skip the folder it is in.
2. Switch back to Godot. It imports the new files, which takes a few
   seconds. The FileSystem dock now shows `assets` and `shell`.
3. Click `assets/audio/music_forest_adventure.wav`. In the **Import** dock
   (the tab next to **Scene**), set **Loop Mode** to **Forward** and click
   **Reimport**.
4. Open **Project > Project Settings**. Set **Audio > Buses > Default Bus
   Layout** (`default_bus_layout`) to `res://shell/default_bus_layout.tres`:
   click the folder icon at the end of the field and pick the file. This
   gives the game the Music and SFX buses the shell's volume sliders use.
5. Click the **Globals** tab, then **Autoload**. Add the shell's four
   autoloads, in this order. For each, click **Select Script/Scene**, pick
   the file and click **Open**: it joins the bottom of the list, named
   after its file. Check that the names read as below:

   | Name | Path |
   | --- | --- |
   | `Settings` | `res://shell/settings.gd` |
   | `Prompts` | `res://shell/prompts.gd` |
   | `Toast` | `res://shell/toast.tscn` |
   | `Saves` | `res://shell/saves.gd` |

   Leave **Enable** ticked on all four. Close Project Settings.
6. Double-click `shell/title.tscn` to open it. Select the `Music` node.
   Drag `assets/audio/music_forest_adventure.wav` from the FileSystem dock
   onto **Stream** in the Inspector. Press **Ctrl+S**.

**Code:** none in this step. Read `shell/saves.gd` once: it is game 01's save
code with the game taken out, and step 7 builds on it.

**Why it works:** an autoload is a script or scene that Godot starts before
any other scene and keeps running between scenes, so every scene can reach
it by its name, such as `Settings` or `Saves`. The shell's menus use the
four of them, so they work as soon as the autoloads are registered. Two
kinds of ready-made `.tres` file are in `assets/art`. The SpriteFrames, the
animation sets an AnimatedSprite2D plays, are for the things that need
nothing more: the thornback, the training dummy, the falling log, the thorn
trap, the gate and the effects. The two `_animations.tres` files are
AnimationLibraries, sets of animations an AnimationPlayer plays: one for
each paper doll, the hero and the hermit, with one animation per row of
their sheets. Step 8 uses the hero's.

**Screenshot:** ![Project Settings on the Globals tab, Autoload section: Settings, Prompts, Toast and Saves are listed in that order with their paths under res://shell and Enable ticked; the list is boxed](../../docs/img/06/step-02.png)

**Checkpoint:**

1. Open `shell/title.tscn` and press **F6** (Run Current Scene). The title
   screen shows the State Machine Hero logo and the forest music plays.
   Press **Down** and **Up**: the focus moves between the buttons.
2. Choose **Options**, then **Controls**. The list is empty: you make this
   game's actions in the next step. Press **Escape** twice, then choose
   **Quit**.

![The title screen on a dark blue background: the State Machine Hero logo in blue and gold over New Game (in focus), Continue (greyed out), Options and Quit](../../docs/img/06/step-02-game.png)

**If it goes wrong:**

- *Running the title screen stops on an error such as `Identifier "Saves"
  not declared`.* An autoload is missing or misnamed. Check the four names
  in **Globals > Autoload** against the table: they must match exactly.
- *The music plays once and stops.* Loop Mode isn't set: do item 3 again and
  click **Reimport**.

**Solution:** [solutions/step-02/](solutions/step-02/)

### Step 3: Actions in the Input Map

**Goal:** make the nine actions this game uses, each with a keyboard and a
controller binding, and list them in the shell's Controls screen so the
player can bind them again.

**Nodes and settings:**

1. Open **Project > Project Settings** and click the **Input Map** tab. Add
   these actions, as in game 01: type the name in the **Add New Action** box
   and click **Add**. Then click the **+** at the end of each action's row to
   give it its inputs. For keys, choose **Physical Keycode** in the dialog;
   for controller inputs, leave **Device** on **All Devices**.

   | Action | Keyboard | Controller |
   | --- | --- | --- |
   | `move_left` | A, Left | Left stick left (Joypad Axis 0, −), D-pad Left |
   | `move_right` | D, Right | Left stick right (Joypad Axis 0, +), D-pad Right |
   | `down` | S, Down | Left stick down (Joypad Axis 1, +), D-pad Down |
   | `jump` | Space | the bottom face button (Joypad Button 0) |
   | `attack` | J | the left face button (Joypad Button 2) |
   | `dash` | L, Shift | the right shoulder button (Joypad Button 10) |
   | `guard` | K | the left shoulder button (Joypad Button 9) |
   | `talk` | E | the top face button (Joypad Button 3) |
   | `pause` | Escape | Start (Joypad Button 6) |

   Godot names controller buttons by where they are, not by the letter or
   shape printed on them: button 0 is the bottom face button on every
   controller, whether it reads A, a cross or B. Part 4 shows each brand's
   own glyphs.
2. Set **Deadzone** to `0.25` on the two move actions and to `0.5` on
   `down`, so that running with the stick a little low doesn't count as
   pressing down. Leave the other six at `0.2`. Close Project Settings.
3. Open `shell/settings.gd`. Near the top, `REMAPPABLE` is an empty list:
   `{}`. Replace that line with the nine actions below, each with the name
   the Controls screen shows for it. The rest of the file stays as it is.

**Code:** in `shell/settings.gd`, `REMAPPABLE` now reads as below. The whole
file is in the box after it, for comparing with yours.

```text
const REMAPPABLE: Dictionary[StringName, String] = {
	&"move_left": "Move left",
	&"move_right": "Move right",
	&"down": "Down",
	&"jump": "Jump",
	&"attack": "Attack",
	&"dash": "Dash",
	&"guard": "Guard",
	&"talk": "Talk",
	&"pause": "Pause",
}
```

<details>
<summary>The whole of shell/settings.gd after this step</summary>

`shell/settings.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## The player's options: volumes, fullscreen, text size, and the keys and
## controller buttons bound to each action. They are saved in
## user://settings.cfg and applied when the game starts. An autoload: every
## scene reaches it as Settings.

const BUSES: Array[StringName] = [&"Master", &"Music", &"SFX"]
const NORMAL_TEXT := 10
const LARGE_TEXT := 20
## The actions the player can bind again in Options > Controls, in the order
## the list shows them, each with the name the list gives it. Each game lists
## its own actions here once it has made them in the Input Map.
const REMAPPABLE: Dictionary[StringName, String] = {
	&"move_left": "Move left",
	&"move_right": "Move right",
	&"down": "Down",
	&"jump": "Jump",
	&"attack": "Attack",
	&"dash": "Dash",
	&"guard": "Guard",
	&"talk": "Talk",
	&"pause": "Pause",
}
## The device an Input Map event names to mean every keyboard and every
## controller, as the project's own bindings do.
const ALL_DEVICES := -1

## Where the options are saved. The tests point it at a file of their own.
var path := "user://settings.cfg"
## Each bus's volume, from 0.0 (silent) to 1.0 (full).
var volumes: Dictionary[StringName, float] = {&"Master": 1.0, &"Music": 0.8, &"SFX": 0.8}
var fullscreen := false
var large_text := false

# The menus' shared theme: large text doubles its font size. (A const can't
# be changed, so this is a var.)
var _theme: Theme = preload("res://assets/ui/ui_kit.tres")


func _ready() -> void:
	load_settings()
	apply()


## Reads the saved options. A missing file or value keeps the default, and an
## action with no saved keys or buttons keeps the project's own.
func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(path) != OK:
		return
	for bus in BUSES:
		volumes[bus] = clampf(config.get_value("audio", bus, volumes[bus]), 0.0, 1.0)
	fullscreen = config.get_value("display", "fullscreen", fullscreen)
	large_text = config.get_value("display", "large_text", large_text)
	for action in REMAPPABLE:
		if config.has_section_key("keys", action):
			var keys: Array[InputEvent] = []
			for code: int in config.get_value("keys", action):
				keys.append(make_key(code as Key))
			_replace(action, false, keys)
		if config.has_section_key("pad", action):
			var buttons: Array[InputEvent] = []
			for index: int in config.get_value("pad", action):
				buttons.append(make_button(index as JoyButton))
			_replace(action, true, buttons)


## Writes the options, keeping any other sections already in the file. Each
## action's keys are saved as physical key codes and its controller buttons
## as button numbers.
func save_settings() -> void:
	var config := ConfigFile.new()
	config.load(path)
	for bus in BUSES:
		config.set_value("audio", bus, volumes[bus])
	config.set_value("display", "fullscreen", fullscreen)
	config.set_value("display", "large_text", large_text)
	for action in REMAPPABLE:
		var keys: Array[int] = []
		for key in bindings(action, false):
			keys.append((key as InputEventKey).physical_keycode)
		config.set_value("keys", action, keys)
		var buttons: Array[int] = []
		for button in bindings(action, true):
			buttons.append((button as InputEventJoypadButton).button_index)
		config.set_value("pad", action, buttons)
	config.save(path)


## Applies the options to the audio buses, the window and the menu theme.
func apply() -> void:
	for bus in BUSES:
		var index := AudioServer.get_bus_index(bus)
		if index >= 0:
			AudioServer.set_bus_volume_linear(index, volumes[bus])
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != mode:
		DisplayServer.window_set_mode(mode)
	_theme.default_font_size = LARGE_TEXT if large_text else NORMAL_TEXT


## An action's keys (pad false) or its controller buttons (pad true). The
## stick isn't listed: the player can't bind it again.
func bindings(action: StringName, pad: bool) -> Array[InputEvent]:
	var found: Array[InputEvent] = []
	for event in InputMap.action_get_events(action):
		if (pad and event is InputEventJoypadButton) or (not pad and event is InputEventKey):
			found.append(event)
	return found


## Binds an action to one key or one controller button, in place of all its
## keys or all its buttons. A stick bound to the action still works.
func rebind(action: StringName, event: InputEvent) -> void:
	if event is InputEventKey:
		_replace(action, false, [make_key((event as InputEventKey).physical_keycode)])
	elif event is InputEventJoypadButton:
		_replace(action, true, [make_button((event as InputEventJoypadButton).button_index)])


## The other action, of those the player can bind, that already uses this
## key or controller button, or &"" if none does.
func action_using(event: InputEvent, except: StringName) -> StringName:
	for action in REMAPPABLE:
		if action == except:
			continue
		for bound in bindings(action, event is InputEventJoypadButton):
			if _same(bound, event):
				return action
	return &""


## Binds an action to this key or button, and gives the other action that
## used it the keys or buttons the first one had: the two swap.
func swap(action: StringName, other: StringName, event: InputEvent) -> void:
	var pad := event is InputEventJoypadButton
	var old := bindings(action, pad)
	rebind(action, event)
	_replace(other, pad, old)


## Puts every action back as the project's Input Map has it.
func reset_bindings() -> void:
	InputMap.load_from_project_settings()


## A binding for the key in this place on the keyboard, on every keyboard.
func make_key(code: Key) -> InputEventKey:
	var key := InputEventKey.new()
	key.device = ALL_DEVICES
	key.physical_keycode = code
	return key


## A binding for this button, on every controller.
func make_button(index: JoyButton) -> InputEventJoypadButton:
	var button := InputEventJoypadButton.new()
	button.device = ALL_DEVICES
	button.button_index = index
	return button


# True if two bindings are the same key, or the same controller button.
func _same(a: InputEvent, b: InputEvent) -> bool:
	if a is InputEventKey and b is InputEventKey:
		return (a as InputEventKey).physical_keycode == (b as InputEventKey).physical_keycode
	if a is InputEventJoypadButton and b is InputEventJoypadButton:
		return (a as InputEventJoypadButton).button_index == (b as InputEventJoypadButton).button_index
	return false


# Takes away an action's keys or buttons and binds it to these instead.
func _replace(action: StringName, pad: bool, events: Array[InputEvent]) -> void:
	for old in bindings(action, pad):
		InputMap.action_erase_event(action, old)
	for event in events:
		InputMap.action_add_event(action, event)
```

</details>

**Why it works:** the shell's Controls screen builds its list from
`Settings.REMAPPABLE`, one row per action, in the order you write them. A
dictionary keeps its keys in the order they were added, so the list shows
the move actions first and Pause last. Rebinding only touches keys and
controller buttons; the stick bindings stay, so the stick always works.

**Screenshot:** ![Project Settings on the Input Map tab: the nine actions move_left to pause, each with its keys and controller inputs listed under it; each action's row is boxed](../../docs/img/06/step-03.png)

**Checkpoint:** open `shell/title.tscn` and press **F6**. Choose **Options >
Controls**. The list shows Move left, Move right, Down, Jump, Attack, Dash,
Guard, Talk and Pause, each with its keys and controller button. Choose
Talk's key, press **F**: it now reads `F`. Choose **Reset to defaults**: it
reads `E` again. Close the window.

![The Controls screen: rows for Move left, Move right, Down, Jump, Attack, Dash, Guard and Talk, each with its keys in the Keyboard column and its button in the Controller column; Pause is below them, past the scroll bar](../../docs/img/06/step-03-game.png)

The list is taller than the screen: scroll down, or press **Down**, to
reach Pause and the buttons under it.

**If it goes wrong:** *a row in Controls shows `-` for both its key and its
button, and the Output panel says the InputMap action doesn't exist.* That
action is in `REMAPPABLE` but spelled differently in the Input Map. Compare
the two spellings letter by letter.

**Solution:** [solutions/step-03/](solutions/step-03/)

### Step 4: The first forest

**Goal:** paint the first forest on two tile layers, the ground and the
plants on it, and make the ground solid and the fallen logs one-way.

**Nodes and settings:**

1. **The TileSet.** Open `forest_1.tscn`. Add a **TileMapLayer** child of
   `Level` named `Ground`. In the Inspector, click **Tile Set** and choose
   **New TileSet**, then click the new TileSet: the **TileSet** panel opens
   at the bottom. Drag `assets/art/forest_ground.png` from the FileSystem
   dock into the panel's list of tile sources. Godot offers to create the
   tiles in the picture; click **Yes**. Then click the arrow next to **Tile
   Set** in the Inspector, choose **Save As...** and save it as
   `res://scenes/forest_tiles.tres`.
2. **The plants' layer.** Add a second **TileMapLayer** child of `Level`
   named `Deco`, below `Ground` in the Scene dock, and drag
   `scenes/forest_tiles.tres` onto its **Tile Set**. `Ground` is drawn
   first and `Deco` over it.
3. **Solid tiles.** Click the Tile Set in the Inspector to show the
   TileSet's own settings, open **Physics Layers** and click **Add
   Element**. In the TileSet panel, select `forest_ground`, click **Paint**,
   open **Select a property editor** and choose **Physics Layer 0**. The
   square under it is the shape each click paints: the whole tile. Click
   these twelve tiles in the sheet: all eight of the top row, the grass,
   earth and earth faces; and in the second row the first two, (0, 1) and
   (1, 1), and the stone and the roots, (5, 1) and (6, 1). Each one you
   click turns blue. Leave the logs for item 4, and leave the thorns (7, 1)
   and the whole third row alone: they are only pictures.
4. **One-way logs.** Still painting **Physics Layer 0**, change the shape
   before you click the logs. In the small square editor on the left, drag
   the square's two bottom corners straight up, until the shape covers only
   the top 6 of the tile's 16 pixels: the log itself. Under the editor,
   switch **One Way** on. Now click the three log tiles, (2, 1), (3, 1) and
   (4, 1).

   ![The TileSet panel's Paint tool on forest_ground with Physics Layer 0 chosen (boxed), the square shape in the editor on the left and its One Way switch below it (boxed); the solid tiles in the sheet are tinted](../../docs/img/06/step-04-physics.png)
5. **Paint the forest.** Select a layer: the **TileMap** panel opens at the
   bottom, with the tile sources on the left and the tools along its top
   (**Paint**, **Line**, **Rect** and **Bucket**, boxed below; hold the
   mouse over an icon to see its name). Click a tile in the atlas, then
   click or drag in the 2D view. Right-click erases.

   ![The TileMap panel with Ground selected (boxed in the Scene dock) and forest_ground shown in the atlas; the Paint, Line, Rect and Bucket tools are boxed](../../docs/img/06/step-04-paint.png)

   Paint this map. The numbers count cells; each cell is 16 pixels. The
   forest is twice as wide as the screen: step 6 adds a camera that follows
   the hero across it.

   ![The whole forest with a cell grid, every column numbered 0 to 39 and every row 0 to 10: a tall earth bank at each end, the floor of grass along row 8 with a three-cell pit at columns 14 to 16 and thorns at its bottom, a raised bank from column 23 to 29, two fallen logs in the air, and tufts of grass and flowers on the floor](../../docs/img/06/step-04-game-map.png)

   Each tile is named here by its place in its sheet, as (column, row),
   counting from 0 at the top left.

   | Layer | Tile in the sheet | Cells (column, row) |
   | --- | --- | --- |
   | Ground | deep earth (4, 0) | **Line** along row 10, columns 0 to 13, and columns 17 to 39 |
   | Ground | earth (3, 0) | **Line** along row 9, columns 0 to 12, and columns 18 to 39; **Line** down column 0, rows 4 to 8, and down column 39, rows 4 to 8; **Rect** from (24, 7) to (28, 8) |
   | Ground | earth, face on the right (6, 0) | **Line** down column 1, rows 4 to 8; (29, 7) and (29, 8); (13, 9) |
   | Ground | earth, face on the left (5, 0) | **Line** down column 38, rows 4 to 8; (23, 7) and (23, 8); (17, 9) |
   | Ground | grass (1, 0) | **Line** along row 8, columns 2 to 12, 18 to 22, and 30 to 37; **Line** along row 6, columns 24 to 28; (0, 3) and (39, 3) |
   | Ground | grass, left end (0, 0) | (17, 8), (23, 6), (38, 3) |
   | Ground | grass, right end (2, 0) | (13, 8), (29, 6), (1, 3) |
   | Ground | stone (5, 1) | (25, 8) |
   | Ground | roots (6, 1) | (28, 7) |
   | Ground | log, left end, middle and right end (2, 1), (3, 1), (4, 1) | (7, 5), (8, 5), (9, 5); and (31, 4), (32, 4), (33, 4) |
   | Deco | grass tuft (2, 2) | (4, 7), (11, 7), (20, 7), (25, 5) |
   | Deco | flowers (3, 2) | (35, 7) |
   | Deco | thorns (7, 1) | **Line** along row 10, columns 14 to 16 |

   Paint in the table's order: later rows go over earlier ones. Columns 14
   to 16 of rows 8 and 9 stay empty on Ground: that is the pit.
6. **See the shapes.** In the editor's menu, switch on **Debug > Visible
   Collision Shapes**. Switch it off again after this step.

**Code:** none in this step.

**Why it works:** in a side view the TileSet's physics layer is the ground
the hero stands on. Most tiles get the whole square, so the floor and the
banks are solid all over. A log gets only a thin slab along its top, marked
**One Way**: a one-way shape stops only what comes down onto it from above,
so the hero can jump up through a log from below and land on top of it. The
tufts, the flowers and the thorns are on a layer of their own and have no
physics at all, so they never get in the way. The thorns only look sharp
for now; from step 17 a fall into the pit costs a heart.

**Screenshot:** ![The TileSet panel at the bottom of the editor: the tile sources list (boxed) holds forest_ground, the sheet is shown with its tiles outlined, and the Inspector's Tile Set (boxed) is the forest TileSet](../../docs/img/06/step-04.png)

**Checkpoint:** press **F5**. The left half of the forest fills the window:
the screen is 320 pixels wide and the forest 640, so the rest is off to the
right until step 6. With **Visible Collision Shapes** on, the floor and the
banks are tinted blue all over, each log has a thin blue strip along its
top, and the tufts and the thorns have no tint.

![The forest running with collision shapes shown, zoomed out for this picture to show all of it: the floor and the banks tinted blue, a thin strip along the top of each log, and nothing on the tufts or the thorns](../../docs/img/06/step-04-game.png)

**If it goes wrong:**

- *A log shows a full blue square instead of a thin strip.* It was painted
  before you changed the shape. Change the shape as in item 4 and click
  that log tile again.
- *The pit isn't there.* Rows 8 and 9 were painted right across. Right-click
  the six cells at columns 14 to 16 to erase them.

**Solution:** [solutions/step-04/](solutions/step-04/)

### Step 5: The hero runs and jumps

**Goal:** build the hero from five picture layers, and make them run and
jump with gravity, holding jump longer for a higher jump.

**Nodes and settings:**

1. **The hero's scene.** Choose **Scene > New Scene**, click **Other
   Node**, pick **CharacterBody2D** and rename it `Hero`. In the **Node**
   dock, click **Groups**, then **+**, and add it to a new group named
   `hero`.
2. **The doll.** Add a **Node2D** child of `Hero` named `Doll`. The picture
   layers go inside it, so turning `Doll` round turns them all.
3. **The first layer.** Add a **Sprite2D** child of `Doll` named `Body`.
   Drag `assets/art/char_hero_p1_0bas_body_v01.png` onto **Texture**. Under
   **Animation**, set **Hframes** to 8 and **Vframes** to 8: the sheet is a
   grid of 8 by 8 cells of 64 pixels, and the sprite now shows one cell,
   **Frame** 0, the hero standing. Set **Offset** to (0, −12), which puts the
   hero's feet on the scene's origin.
4. **The other four layers.** Select `Body` and press **Ctrl+D** four
   times. Rename the copies and drag each one's sheet onto its **Texture**,
   keeping this order:

   | Node | Texture |
   | --- | --- |
   | `Body` | `char_hero_p1_0bas_body_v01.png` |
   | `Tunic` | `char_hero_p1_1out_tunc_v01.png` |
   | `Hair` | `char_hero_p1_4har_hair_v01.png` |
   | `Sword` | `char_hero_p1_6tla_swrd_v01.png` |
   | `Shield` | `char_hero_p1_7tlb_shld_v01.png` |

   The shield hangs on the hero's back, behind the body, yet it is the top
   layer: the art already leaves out the parts the body hides, so the order
   never has to change.

   ![The hero's scene with Body selected (boxed in the Scene dock): the 2D view shows the hero standing on the origin, and the Inspector's Texture, Hframes 8, Vframes 8 and Offset (0, -12) are boxed](../../docs/img/06/step-05-layer.png)
5. **The collision box.** Add a **CollisionShape2D** child of `Hero` named
   `Shape`: **Shape** a new **RectangleShape2D** with **Size** (10, 26), and
   **Position** (0, −13). Its bottom edge is on the scene's origin, at the
   hero's feet.
6. Save the scene as `res://scenes/hero.tscn`, then attach a script to
   `Hero` at `res://scripts/hero.gd`.
7. **Into the forest.** Open `forest_1.tscn`. Drag `scenes/hero.tscn` onto
   `Level` and set the new `Hero`'s **Position** to (48, 128): the top of
   the floor, near the left bank. Save.

**Code:** replace everything in `scripts/hero.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hero
extends CharacterBody2D
## The hero. For now one still picture that runs and jumps: holding jump
## longer jumps higher.

## The running speed, in pixels per second, and how fast the speed changes,
## in pixels per second each second.
const SPEED := 90.0
const ACCELERATION := 700.0
## The upward speed a jump starts with, and the pull of gravity, in pixels
## per second and per second each second. Together they give a jump 52
## pixels high: enough for a log three tiles up.
const JUMP_SPEED := 270.0
const GRAVITY := 700.0
## The fastest the hero falls.
const MAX_FALL := 360.0

## The way the hero faces: 1 for right, -1 for left.
var facing := 1

@onready var _doll: Node2D = $Doll


func _physics_process(delta: float) -> void:
	var direction := Input.get_axis(&"move_left", &"move_right")
	velocity.x = move_toward(velocity.x, direction * SPEED, ACCELERATION * delta)

	if is_on_floor() and Input.is_action_just_pressed(&"jump"):
		velocity.y = -JUMP_SPEED
	elif not is_on_floor():
		velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)
	# Letting go of jump early cuts the rise short.
	if velocity.y < 0.0 and not Input.is_action_pressed(&"jump"):
		velocity.y = move_toward(velocity.y, 0.0, GRAVITY * 2.0 * delta)

	move_and_slide()

	if direction != 0.0:
		facing = 1 if direction > 0.0 else -1
	# The doll is drawn facing right; a negative X scale turns it round.
	_doll.scale.x = facing
```

**Why it works:** a CharacterBody2D moves only by its `velocity`, and
`move_and_slide()` stops it against anything solid and keeps track of
whether it is on a floor. Across, the speed eases towards running speed
with `move_toward`, so the hero doesn't start or stop dead. Down, gravity
adds to the falling speed every frame up to a limit, and a jump sets an
upward speed that gravity then wears away; letting go of jump early wears
it away three times as fast, so a tap is a hop and a held press a full
jump. The hero is one still picture for now, and its whole behaviour is a
few `if`s in one function. Part 2 brings it to life, and shows why those
`if`s don't last.

**Screenshot:** ![The hero's scene with Hero selected: the Scene dock lists Doll with Body, Tunic, Hair, Sword and Shield, and Shape, each boxed; the 2D view shows the hero standing on the scene's origin](../../docs/img/06/step-05.png)

**Checkpoint:** press **F5**. The hero stands on the floor near the left
bank.

1. Hold **A** (or **Left**, or the left stick): they run left and turn
   round, and stop at the bank. Hold **D**: they run right again.
2. Press **Space** (or the bottom face button): they jump. Tap it for a
   small hop; hold it for a full jump.
3. Stand under the first log and jump: you pass up through it and land on
   it. Walk off its end: you drop back to the floor.
4. Walk into the pit: you fall past the thorns and out of the bottom of the
   forest. Nothing catches you yet; close the window and run the game
   again.

![The hero rising up through the first log: all of them but their feet is already above it](../../docs/img/06/step-05-game.png)

**If it goes wrong:**

- *The hero shows the whole sheet, a crowd of tiny heroes.* **Hframes** and
  **Vframes** are still 1 on that layer: set both to 8.
- *The hero falls through the floor at once.* The floor tiles have no
  collision. Do step 4's item 3 again: the grass and the earth must be blue.
- *Jumping under a log bumps the hero's head instead of passing through.*
  That log tile isn't **One Way**. Do step 4's item 4 again.

**Solution:** [solutions/step-05/](solutions/step-05/)

### Step 6: Title, pause, camera and parallax

**Goal:** start the game from the shell's title screen, play the forest's
music, follow the hero with a camera that looks ahead, put two layers of
trees behind the forest, and pause with the shell's pause menu.

**Nodes and settings:**

1. **From the title.** Open `shell/title.tscn`. Select `Title` and set
   **Game Scene** in the Inspector to `res://scenes/forest_1.tscn`. Save.
2. **The main scene.** Open **Project > Project Settings**. Set
   **Application > Run > Main Scene** (`main_scene`) to
   `res://shell/title.tscn`.
3. **A camera.** Open `forest_1.tscn`. Add a **Camera2D** child of `Hero`
   named `Camera`, with **Position** (0, −24). Under **Limit**, set **Left**
   to 0, **Top** to −4, **Right** to 640 and **Bottom** to 176. Attach a
   script to it at `res://scripts/hero_camera.gd`.
4. **The far trees.** Add a **Parallax2D** child of `Level` named
   `FarTrees`, and drag it to the top of `Level`'s children, above
   `Ground`, so it is drawn first. Set **Scroll Scale** to (0.25, 1) and,
   under **Repeat**, **Repeat Size** to (320, 0). Add a **Sprite2D** child of
   `FarTrees` named `Picture`: **Texture** `assets/art/forest_back_far.png`,
   **Centered** off, **Position** (0, −4).
5. **The near trees.** Do the same again for a **Parallax2D** named
   `NearTrees`, just below `FarTrees`: **Scroll Scale** (0.5, 1), **Repeat
   Size** (320, 0), and a `Picture` showing `forest_back_near.png`.

   ![forest_1.tscn with FarTrees selected: the Scene dock shows FarTrees and NearTrees above Ground (both boxed), and the Inspector's Scroll Scale (0.25, 1) and Repeat Size (320, 0) are boxed](../../docs/img/06/step-06.png)
6. **Music and pause.** Add an **AudioStreamPlayer** child of `Level` named
   `Music`: **Stream** `music_forest_adventure.wav`, **Autoplay** on, **Bus**
   `Music`. Drag `shell/pause_menu.tscn` onto `Level`; it is named
   `PauseMenu`. Click the eye next to `PauseMenu` to hide it: in the editor
   it covers the forest, and the game shows it when it's needed. Save.

**Code:** replace everything in `scripts/hero_camera.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Camera2D
## The camera that follows the hero. It looks a little ahead, the way the
## hero faces, and glides there when the hero turns round.

## How far ahead the camera looks, in pixels.
const LOOK_AHEAD := 24.0
## How quickly it glides to its new place: the larger, the quicker.
const GLIDE := 3.0

@onready var _hero := get_parent() as Hero


func _process(delta: float) -> void:
	var target := _hero.facing * LOOK_AHEAD
	# The same share of the way is covered each second, whatever the frame rate.
	offset.x = lerpf(offset.x, target, 1.0 - exp(-GLIDE * delta))
```

**Why it works:** a Camera2D shows the view around its parent, so as a
child of `Hero` it goes wherever they go, 24 pixels above their feet. Its
limits stop it at the forest's edges, so it never shows what lies outside.
Its `offset` moves the view without moving the camera, and the script
glides it 24 pixels to the side the hero faces, so more of what lies ahead
is on screen. A Parallax2D moves its children by a share of the camera's
movement: the far trees a quarter, the near trees half, the ground all of
it, and the difference looks like depth. **Repeat Size** draws the picture
again every 320 pixels, so the trees never run out. Pausing the tree stops
every node whose **Process Mode** is Inherit, the default, so the hero
stops; the pause menu's is Always, so it alone keeps working.

**Screenshot:** ![The game's title screen: the State Machine Hero logo over New Game (in focus), Continue (greyed out), Options and Quit](../../docs/img/06/step-06-game.png)

**Checkpoint:** press **F5**.

1. The title screen shows. Choose **New Game**, then **Slot 1**: the screen
   fades, the forest opens and its music plays.
2. Hold **D** and run right: the view scrolls with the hero, with more room
   ahead of them than behind, and stops at the end of the forest. The near
   trunks slide past slower than the ground, and the far hills slower
   still. Turn round: the view glides across to look the other way.
3. Press **Escape** (or **Start**): the pause menu opens and the hero stops
   where they are. Choose **Resume**: they run on. Pause again and choose
   **Return to Title**.

![The forest scrolled part way along: the hero runs right along the raised bank, left of the middle of the screen with more room ahead of them, and the near trunks and the far hills stand behind](../../docs/img/06/step-06-game-run.png)

![The pause menu over the dimmed forest: a panel headed Paused with Resume (in focus), Options, Save and Return to Title, and the prompts Enter Select and Escape Back](../../docs/img/06/step-06-game-pause.png)

**If it goes wrong:**

- *New Game shows "No game scene yet".* Title's **Game Scene** is empty: do
  item 1 again, and save `title.tscn`.
- *The trees cover the ground.* A Parallax2D is below `Ground` in the Scene
  dock: drag both above it.
- *Past the first screen the sky is grey.* **Repeat Size** is still (0, 0).

**Solution:** [solutions/step-06/](solutions/step-06/)

### Step 7: Save data for this game

**Goal:** decide what a save holds for this game, the hero's health, the
level reached and the checkpoint in it, and check that a save round-trips
through the shell's save slots.

**Nodes and settings:**

1. Make a script on its own: right-click `scripts`, **Create New >
   Script...**, **Inherits** `Node`, **Path** `res://scripts/game.gd`.
2. Open **Project > Project Settings > Globals > Autoload**, click
   **Select Script/Scene**, pick `scripts/game.gd` and click **Open**, as
   in step 2. It joins the bottom of the list as `Game`, below `Saves`.
   Close Project Settings.

**Code:** replace `scripts/game.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the hero's health, the
## level reached and the checkpoint reached in it. An autoload, reached as
## Game.

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The hero's hearts when full.
const MAX_HEALTH := 5
## How many levels the forest has.
const LEVELS := 3


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: full health, at the start of the first level.
	Saves.defaults = {"health": MAX_HEALTH, "level": 1, "checkpoint": 0}


## The hero's hearts, from 0 to MAX_HEALTH.
func health() -> int:
	# JSON has one kind of number, so a loaded save holds 5.0, not 5.
	return int(Saves.state.get("health", MAX_HEALTH))


## Sets the hero's hearts, kept between 0 and MAX_HEALTH.
func set_health(value: int) -> void:
	Saves.state["health"] = clampi(value, 0, MAX_HEALTH)


## The level reached: 1 to LEVELS.
func level() -> int:
	return int(Saves.state.get("level", 1))


## The checkpoint reached in that level: 0 is the level's start.
func checkpoint() -> int:
	return int(Saves.state.get("checkpoint", 0))


## Records a checkpoint. A later level always counts; in the same level, an
## earlier checkpoint never replaces a later one.
func reach(level_number: int, checkpoint_number: int) -> void:
	if level_number > level() or (level_number == level() and checkpoint_number > checkpoint()):
		Saves.state["level"] = level_number
		Saves.state["checkpoint"] = checkpoint_number
```

And replace `scripts/level.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## A level of the forest. For now it says which save slot it plays in and how
## far that save has got.


func _ready() -> void:
	print("State Machine Hero ready: slot %d, level %d, checkpoint %d, %d of %d hearts" % [
			Saves.slot, Game.level(), Game.checkpoint(), Game.health(), Game.MAX_HEALTH])
```

**Why it works:** the shell's `Saves` writes and reads the slots, keeps the
`.tmp` and `.bak` files, and checks each save's version, but it knows nothing
about this game. `Game` tells it what a new run holds (`defaults`) and which
version it writes, and keeps its values in `Saves.state`. Autoloads start in
the order listed, so `Game` starts after `Saves` and can set it up. JSON has
only one kind of number, so a loaded save holds `5.0` where `5` was saved;
each getter turns its value back into an `int`. Nothing hurts the hero yet
and there is only one level, so the checkpoint changes the save by hand.

**Screenshot:** ![The game paused over the forest: the pause menu's heading reads Saved above Resume, Options, Save and Return to Title](../../docs/img/06/step-07-game.png)

**Checkpoint:**

1. Press **F5**, choose **New Game > Slot 1**. The Output panel shows
   `State Machine Hero ready: slot 1, level 1, checkpoint 0, 5 of 5 hearts`.
2. Press **Escape** and choose **Save**: the heading says **Saved**. Choose
   **Return to Title**: **Continue** is enabled now.
3. Leave the game running. In the editor, choose **Project > Open User Data
   Folder**, open `saves`, and open `slot_1.json` in Notepad. Change
   `"health": 5` to `"health": 2` and save the file.
4. In the game, choose **Continue > Slot 1**. The Output panel shows
   `2 of 5 hearts`: the game loaded what you saved.

**If it goes wrong:** *Continue > Slot 1 still says 5 of 5 hearts after the
edit.* Notepad didn't save, or the file is broken (a missing comma, say),
so the game loaded the `.bak` copy instead. Fix the file and try again.

**Solution:** [solutions/step-07/](solutions/step-07/)

## Part 2: the hero's states

### Step 8: The hero's paper doll

**Goal:** bring the hero's five layers to life with the ready-made
animations: one AnimationPlayer moves all five at once, and the code picks
idle, run, jump or fall from what the body is doing.

**Nodes and settings:**

1. **The doll's script.** Open `hero.tscn`. Right-click `Doll`, choose
   **Attach Script** and set **Path** to `res://scripts/doll.gd`. Replace
   its text with the code below and save it.
2. **The player.** Add an **AnimationPlayer** child of `Hero` named
   `Animator`. The **Animation** panel opens at the bottom. Click its
   **Animation** button, choose **Manage Animations...**, click **Load
   Library** and pick `assets/art/char_hero_animations.tres`.
3. **Make it the main library.** The eleven animations appear under a row
   named `char_hero_animations`, which makes their full names
   `char_hero_animations/idle` and so on. The code calls them plain `idle`,
   so double-click `char_hero_animations`, delete the name and press
   **Enter**. The row now reads **[Global]**. Click **OK**.

   ![The Manage Animations dialog: the row at the top, boxed, reads [Global] with char_hero_animations.tres under Storage, and under it the eleven animations attack, dash, dead, fall, guard, hurt, idle, jump, land, run and stun](../../docs/img/06/step-08-library.png)
4. **Look at run.** Pick `run` in the Animation panel's list of
   animations. It has two tracks, `Doll:page` and `Doll:cell`, and six keys
   on `cell`, one for each frame of the run. Press the panel's play button:
   the hero runs on the spot in the 2D view. Press stop.
5. Replace `scripts/hero.gd` with the code below. Save the scene.

**Code:** `scripts/doll.gd`:

```gdscript
# SPDX-License-Identifier: MIT
@tool
class_name Doll
extends Node2D
## A paper doll: picture layers that move as one. Each layer is a Sprite2D
## showing one cell of its sheet. An animation only sets the page and the
## cell, and every layer follows.

## The page of the sheets the cell is on. Page 2 of a sheet is the file with
## "_p2_" in its name where page 1 has "_p1_".
@export_range(1, 2) var page := 1:
	set(value):
		page = value
		_show()
## The cell on that page, as (column, row).
@export var cell := Vector2i.ZERO:
	set(value):
		cell = value
		_show()


func _ready() -> void:
	_show()


func _show() -> void:
	# The setters also run while the scene loads, before the layers exist.
	if not is_node_ready():
		return
	var other_page := 2 if page == 1 else 1
	for child in get_children():
		# Only the picture layers: the doll can hold other things too.
		var layer := child as Sprite2D
		if layer == null:
			continue
		var path := layer.texture.resource_path
		var wanted := path.replace("_p%d_" % other_page, "_p%d_" % page)
		if wanted != path:
			layer.texture = load(wanted)
		layer.frame_coords = cell
```

`scripts/hero.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hero
extends CharacterBody2D
## The hero, a paper doll that runs and jumps: holding jump longer jumps
## higher. The animation follows what the body is doing.

## The running speed, in pixels per second, and how fast the speed changes,
## in pixels per second each second.
const SPEED := 90.0
const ACCELERATION := 700.0
## The upward speed a jump starts with, and the pull of gravity, in pixels
## per second and per second each second. Together they give a jump 52
## pixels high: enough for a log three tiles up.
const JUMP_SPEED := 270.0
const GRAVITY := 700.0
## The fastest the hero falls.
const MAX_FALL := 360.0

## The way the hero faces: 1 for right, -1 for left.
var facing := 1

@onready var _doll: Doll = $Doll
@onready var _animator: AnimationPlayer = $Animator


func _physics_process(delta: float) -> void:
	var direction := Input.get_axis(&"move_left", &"move_right")
	velocity.x = move_toward(velocity.x, direction * SPEED, ACCELERATION * delta)

	if is_on_floor() and Input.is_action_just_pressed(&"jump"):
		velocity.y = -JUMP_SPEED
	elif not is_on_floor():
		velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)
	# Letting go of jump early cuts the rise short.
	if velocity.y < 0.0 and not Input.is_action_pressed(&"jump"):
		velocity.y = move_toward(velocity.y, 0.0, GRAVITY * 2.0 * delta)

	move_and_slide()

	if direction != 0.0:
		facing = 1 if direction > 0.0 else -1
	# The doll is drawn facing right; a negative X scale turns it round.
	_doll.scale.x = facing
	# Playing the animation that is already playing carries on with it.
	_animator.play(_animation())


## The animation for what the hero is doing: rising or falling in the air,
## running or standing on the ground.
func _animation() -> StringName:
	if not is_on_floor():
		return &"jump" if velocity.y < 0.0 else &"fall"
	if velocity.x != 0.0:
		return &"run"
	return &"idle"
```

**Why it works:** the animations don't touch the five pictures. Each one
keys only two properties of `Doll`, its `page` and its `cell`, and the
setters in `doll.gd` hand both to every layer, so one pair of tracks moves
the whole hero. Page 2 of every sheet, with the attack, hurt and dash,
has the same file name as page 1 with `_p2_` in it, so the doll finds it
from the texture it already shows. `@tool` makes the script run in the
editor too, which is why the Animation panel can play the run in the 2D
view. The timings come from the art: each frame lasts as long as the
artist set it to in Aseprite. In the hero's script, `play()` with the
animation that is already playing carries on with it, so calling it every
physics frame is fine.

**Screenshot:** ![The hero's scene with Doll selected and Animator boxed in the Scene dock; the Inspector shows Doll's Page 1 and Cell (0, 1), both boxed, and the Animation panel at the bottom, boxed, shows run with its page track and its cell track of six keys](../../docs/img/06/step-08.png)

**Checkpoint:** press **F5** and choose **New Game > Slot 1**.

1. Stand still: the hero breathes, and the sword in their hand bobs a
   little.
2. Hold **D**: their legs run and the sword swings back and forth at their
   side. Let go: they stop and breathe again.
3. Press **Space**: they spring up in the jump pose, change to the falling
   pose on the way down, and stand again when they land.

![The hero running right along the floor, one foot forward and the sword held low behind them](../../docs/img/06/step-08-game.png)

**If it goes wrong:**

- *The hero stands frozen, and the Debugger shows "Animation not found:
  idle".* The library still has its file's name. Do item 3 again: the row
  must read **[Global]**.
- *The run doesn't play in the editor's 2D view.* The first line of
  `doll.gd` must be `@tool`. After adding it, choose **Scene > Reload Saved
  Scene**.

**Solution:** [solutions/step-08/](solutions/step-08/)

### Step 9: Attacking with flags (the wrong way, on purpose)

**Goal:** add a sword swing the way most first tries do, with two
true-or-false flags, then play it and find the three bugs that show why
flags don't last.

**Nodes and settings:** no new nodes. Open `hero.tscn`, select `Animator`
and pick `attack` in the Animation panel. Its `page` key is 2: the swing is
on page 2 of the sheets. Its four `cell` keys are the wind-up, the cut, the
follow-through and the recovery, 0.35 seconds in all. Then replace
`scripts/hero.gd` with the code below.

**Code:** `scripts/hero.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hero
extends CharacterBody2D
## The hero, now with a sword swing, kept track of with two true-or-false
## flags. This version is wrong on purpose: play it and find its three bugs.
## The next step replaces it.

## The running speed, in pixels per second, and how fast the speed changes,
## in pixels per second each second.
const SPEED := 90.0
const ACCELERATION := 700.0
## The upward speed a jump starts with, and the pull of gravity, in pixels
## per second and per second each second. Together they give a jump 52
## pixels high: enough for a log three tiles up.
const JUMP_SPEED := 270.0
const GRAVITY := 700.0
## The fastest the hero falls.
const MAX_FALL := 360.0

## The way the hero faces: 1 for right, -1 for left.
var facing := 1
## True from pressing attack until the swing's animation ends.
var is_attacking := false
## True from a jump until the hero lands again.
var is_jumping := false

@onready var _doll: Doll = $Doll
@onready var _animator: AnimationPlayer = $Animator


func _ready() -> void:
	_animator.animation_finished.connect(_on_animator_animation_finished)


func _physics_process(delta: float) -> void:
	var direction := Input.get_axis(&"move_left", &"move_right")

	if Input.is_action_just_pressed(&"attack") and not is_attacking:
		is_attacking = true
		_animator.play(&"attack")

	if is_attacking:
		# Stand still while the sword swings.
		velocity = Vector2.ZERO
	else:
		velocity.x = move_toward(velocity.x, direction * SPEED, ACCELERATION * delta)
		if not is_on_floor():
			velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)
		# Letting go of jump early cuts the rise short.
		if velocity.y < 0.0 and not Input.is_action_pressed(&"jump"):
			velocity.y = move_toward(velocity.y, 0.0, GRAVITY * 2.0 * delta)

	if is_on_floor() and Input.is_action_just_pressed(&"jump"):
		velocity.y = -JUMP_SPEED
		is_jumping = true
		_animator.play(&"jump")

	move_and_slide()
	if is_on_floor():
		is_jumping = false

	if direction != 0.0:
		facing = 1 if direction > 0.0 else -1
	# The doll is drawn facing right; a negative X scale turns it round.
	_doll.scale.x = facing
	# The swing plays to its end before anything else plays.
	if not is_attacking:
		_animator.play(_animation())


## The animation for what the hero is doing: rising or falling in the air,
## running or standing on the ground.
func _animation() -> StringName:
	if is_jumping:
		return &"jump" if velocity.y < 0.0 else &"fall"
	if not is_on_floor():
		return &"fall"
	if velocity.x != 0.0:
		return &"run"
	return &"idle"


func _on_animator_animation_finished(anim_name: StringName) -> void:
	if anim_name == &"attack":
		is_attacking = false
```

**Why it works (and doesn't):** each flag answers one question: "am I
swinging?", "am I jumping?". Every piece of code then has to check the
right flags in the right order, and two flags make four combinations. The
code was thought through for swinging on the ground and for jumping without
a swing; the bugs live in the combinations nobody planned. `is_attacking` is
only cleared when the attack animation finishes, so anything that stops
that animation early leaves the flag set for good.

**Screenshot:** ![The hero's scene with Animator boxed and Doll selected: the Animation panel shows attack (boxed), with one page key and four cell keys over 0.35 seconds, and the Inspector shows Doll's Page set to 2 (boxed)](../../docs/img/06/step-09.png)

**Checkpoint:** press **F5**, choose **New Game > Slot 1**, and make each
bug happen.

1. **Frozen in mid-air.** Jump, and press **J** (attack) near the top. The
   hero hangs in the air for the whole swing, then drops. The swing sets
   the velocity to zero, and that switches gravity off too.
2. **Stuck.** Stand still, press **J**, and press **Space** during the
   swing. The hero hops a few pixels and freezes there. Nothing works any
   more: not running, not jumping, not attacking. The jump played its own
   animation over the swing, so the attack animation never finished and
   `is_attacking` stays true. Close the game window.
3. **The sword turns round.** Run the game again. Stand facing right,
   press **J**, and hold **A** during the swing: the hero turns round in
   the middle of the cut, and the sword finishes it behind them.

![The forest: the hero hangs in mid-air above the floor with the sword swept down in front of them, frozen in the middle of a swing](../../docs/img/06/step-09-game.png)

**If it goes wrong:** *the Debugger says "Signal 'animation_finished' is
already connected".* You also connected the signal in the **Node** dock.
The code connects it in `_ready()`, so disconnect it in the Node dock:
right-click the connection and choose **Disconnect**.

**Solution:** [solutions/step-09/](solutions/step-09/)

### Step 10: An enum state machine

**Goal:** rewrite the hero as a state machine. An `enum` names its five
states, one variable holds the state it is in, and each state's own code
says when to change to another. Step 9's three bugs go away, and coyote
time and a jump buffer each find a natural home.

**Nodes and settings:**

1. **A key to show the state.** Open **Project > Project Settings > Input
   Map** and add an action named `show_states`, with the key **F3**
   (Physical Keycode) and **Joypad Button 4**, the Back or Select button.
   Don't add it to `REMAPPABLE`: it is a tool for you while you build the
   game, not one of the player's actions. The code reads it only when
   `OS.is_debug_build()` is true: in the editor and in a debug export, but
   not in the release export of step 31, so players never meet it.

   ![The Input Map filtered by "show": the action show_states (boxed), with F3 (Physical) and Joypad Button 4 (Back, Sony Select, Xbox Back, Nintendo -) under it](../../docs/img/06/step-10.png)
2. **The label.** Open `hero.tscn` and add a **Label** child of `Hero`
   named `StateLabel`:

   | Property | Value |
   | --- | --- |
   | Text | `IDLE` |
   | Horizontal Alignment | Center |
   | Layout > Transform > Position | (−30, −46) |
   | Layout > Transform > Size | (60, 10) |
   | Theme > Theme | `assets/ui/ui_kit.tres` |
   | Theme Overrides > Colors > Font Shadow Color | black, (0, 0, 0, 255) |

   The theme gives the label the course font; the shadow keeps it readable
   over the trees. Click the eye next to `StateLabel` to hide it: F3 shows
   it.

   ![The hero's scene with StateLabel selected (boxed): IDLE stands above the hero's head in the 2D view, and the Inspector's Text IDLE and Horizontal Alignment Center are boxed](../../docs/img/06/step-10-label.png)
3. Replace `scripts/hero.gd` with the code below.

**Code:** `scripts/hero.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hero
extends CharacterBody2D
## The hero as a state machine. It is in exactly one state at a time; each
## state's function says what the hero does in it and when it changes to
## another, and change_state() runs the code for leaving one state and
## entering the next.

enum State { IDLE, RUN, JUMP, FALL, ATTACK }

## The running speed, in pixels per second, and how fast the speed changes,
## in pixels per second each second.
const SPEED := 90.0
const ACCELERATION := 700.0
## The upward speed a jump starts with, and the pull of gravity, in pixels
## per second and per second each second. Together they give a jump 52
## pixels high: enough for a log three tiles up.
const JUMP_SPEED := 270.0
const GRAVITY := 700.0
## The fastest the hero falls.
const MAX_FALL := 360.0
## How long after running off a ledge a jump still works, in seconds.
const COYOTE_TIME := 0.1
## How long before landing a press of jump is kept, in seconds.
const JUMP_BUFFER := 0.1
## How long a swing lasts, in seconds: the attack animation's length.
const SWING_TIME := 0.35

## The way the hero faces: 1 for right, -1 for left.
var facing := 1
## The state the hero is in.
var state := State.IDLE

# FALL's: the time left to jump after running off a ledge, and the time left
# on a jump pressed just before landing.
var _coyote := 0.0
var _jump_buffer := 0.0
# ATTACK's: the time left in the swing.
var _swing := 0.0

@onready var _doll: Doll = $Doll
@onready var _animator: AnimationPlayer = $Animator
@onready var _label: Label = $StateLabel


func _ready() -> void:
	change_state(State.IDLE)


func _process(_delta: float) -> void:
	if OS.is_debug_build() and Input.is_action_just_pressed(&"show_states"):
		_label.visible = not _label.visible


func _physics_process(delta: float) -> void:
	match state:
		State.IDLE:
			_idle(delta)
		State.RUN:
			_run(delta)
		State.JUMP:
			_jump(delta)
		State.FALL:
			_fall(delta)
		State.ATTACK:
			_attack(delta)
	move_and_slide()
	# The doll is drawn facing right; a negative X scale turns it round.
	_doll.scale.x = facing


## Leaves the state the hero is in and enters another.
func change_state(new_state: State) -> void:
	var old_state := state
	# Leaving: FALL's timers end with it.
	if old_state == State.FALL:
		_coyote = 0.0
		_jump_buffer = 0.0
	state = new_state
	_label.text = State.keys()[state]
	# Entering: each state starts its animation and anything it needs.
	match state:
		State.IDLE:
			_animator.play(&"idle")
		State.RUN:
			_animator.play(&"run")
		State.JUMP:
			velocity.y = -JUMP_SPEED
			_animator.play(&"jump")
		State.FALL:
			# Running off a ledge leaves a moment to jump; jumping doesn't.
			if old_state == State.IDLE or old_state == State.RUN:
				_coyote = COYOTE_TIME
			_animator.play(&"fall")
		State.ATTACK:
			_swing = SWING_TIME
			_animator.play(&"attack")


func _idle(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, ACCELERATION * delta)
	if not is_on_floor():
		change_state(State.FALL)
	elif Input.is_action_just_pressed(&"jump"):
		change_state(State.JUMP)
	elif Input.is_action_just_pressed(&"attack"):
		change_state(State.ATTACK)
	elif _direction() != 0.0:
		change_state(State.RUN)


func _run(delta: float) -> void:
	_steer(delta)
	if not is_on_floor():
		change_state(State.FALL)
	elif Input.is_action_just_pressed(&"jump"):
		change_state(State.JUMP)
	elif Input.is_action_just_pressed(&"attack"):
		change_state(State.ATTACK)
	elif _direction() == 0.0:
		change_state(State.IDLE)


func _jump(delta: float) -> void:
	_steer(delta)
	velocity.y += GRAVITY * delta
	# Letting go of jump early cuts the rise short.
	if not Input.is_action_pressed(&"jump"):
		velocity.y = move_toward(velocity.y, 0.0, GRAVITY * 2.0 * delta)
	if Input.is_action_just_pressed(&"attack"):
		change_state(State.ATTACK)
	elif velocity.y >= 0.0:
		change_state(State.FALL)


func _fall(delta: float) -> void:
	_steer(delta)
	velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)
	_coyote -= delta
	_jump_buffer -= delta
	if Input.is_action_just_pressed(&"jump"):
		if _coyote > 0.0:
			change_state(State.JUMP)
			return
		_jump_buffer = JUMP_BUFFER
	if Input.is_action_just_pressed(&"attack"):
		change_state(State.ATTACK)
	elif is_on_floor():
		if _jump_buffer > 0.0:
			change_state(State.JUMP)
		elif _direction() != 0.0:
			change_state(State.RUN)
		else:
			change_state(State.IDLE)


func _attack(delta: float) -> void:
	# Feet planted on the ground; in the air, the hero keeps falling. The
	# swing never reads the stick, so the hero can't turn round in it.
	if is_on_floor():
		velocity.x = 0.0
	else:
		velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)
	_swing -= delta
	if _swing > 0.0:
		return
	if not is_on_floor():
		change_state(State.FALL)
	elif _direction() != 0.0:
		change_state(State.RUN)
	else:
		change_state(State.IDLE)


## The stick or the keys: -1 for left, 1 for right, 0 for neither.
func _direction() -> float:
	return Input.get_axis(&"move_left", &"move_right")


## Runs towards the way the stick points, and faces that way.
func _steer(delta: float) -> void:
	var direction := _direction()
	velocity.x = move_toward(velocity.x, direction * SPEED, ACCELERATION * delta)
	if direction != 0.0:
		facing = 1 if direction > 0.0 else -1
```

**Why it works:** `state` holds exactly one value, so the hero can no
longer be swinging and jumping at once. The combinations behind step 9's
bugs don't exist any more. `match` runs only the current state's function,
and each function lists the ways out of its state:

- ATTACK never reads jump or the stick, so a jump can't cut a swing short
  and the hero can't turn round in one.
- ATTACK ends by its own timer, not by an animation signal, so nothing can
  leave it stuck.
- In the air, ATTACK keeps applying gravity.

`change_state()` is the one door between states: what a state needs on the
way in (a jump's upward speed, the swing's timer, the animation) and on the
way out (clearing FALL's timers) lives there and nowhere else. Coyote time
belongs to FALL: it is set only when FALL is entered from the ground, so a
jump pressed just after running off a ledge still works. A press of jump
just before landing is kept for a tenth of a second and used as the hero
lands.

**Screenshot:** ![The forest with the state label shown: ATTACK stands above the hero, who swings in mid-air near the top of a jump](../../docs/img/06/step-10-game.png)

**Checkpoint:** press **F5** and choose **New Game > Slot 1**. Press **F3**
(or **Back**): the state shows above the hero.

1. Run, jump and land: the label reads RUN, JUMP, FALL, then IDLE or RUN.
2. Try step 9's bugs again. A swing near the top of a jump shows ATTACK
   while the hero keeps falling. **Space** during a swing on the ground
   does nothing. Holding **A** during a swing that faces right finishes the
   swing facing right, then turns round.
3. **Coyote time:** run off the right end of the raised bank and press
   **Space** just after leaving it: the hero still jumps.
4. **Jump buffer:** drop off a log and press **Space** just before you
   touch the floor: the hero jumps again as they land.

**If it goes wrong:**

- *The game stops at `_label.text = ...` with "Invalid assignment of
  property or key 'text' with value of type 'String' on a base object of
  type 'Nil'".* The label isn't named `StateLabel`, or it isn't a child of
  `Hero`.
- *F3 does nothing.* The action must be spelled `show_states` in the Input
  Map. In a release export it does nothing on purpose.

**Solution:** [solutions/step-10/](solutions/step-10/)

### Step 11: Getting hurt

**Goal:** give the hero and a training dummy hitboxes and hurtboxes on
named layers. The dummy swings a stick at the hero; a hit sends the hero
to a new HURT state, with a knock back and a short blinking time when no
other hit can hurt. A heart on the HUD empties with a shake, and with no
hearts left the hero goes to DEAD and the lose screen opens.

Hitboxes, hurtboxes and named layers work as in
[game 03, step 12](../03-dodge-arena/README.md#step-12-hurtbox-and-health):
a *hitbox* is an area that looks for things to hurt, and a *hurtbox* is an
area that can be hurt.

**Nodes and settings:**

1. **Name the layers.** Open **Project > Project Settings** with
   **Advanced Settings** on, and choose **Layer Names > 2D Physics**. Name
   the first five layers:

   | Layer | Name | What is on it |
   | --- | --- | --- |
   | 1 | `world` | the ground's tiles |
   | 2 | `hero` | the hero's body |
   | 3 | `enemies` | enemies' bodies, from step 23 |
   | 4 | `hero_hurt` | the hero's hurtbox |
   | 5 | `enemy_hurt` | the hurtboxes of the dummy and the enemies |

   ![Project Settings, Layer Names > 2D Physics: Layer 1 to Layer 5 read world, hero, enemies, hero_hurt and enemy_hurt, each boxed](../../docs/img/06/step-11.png)
2. **Two scripts.** Make two scripts on their own (right-click `scripts`,
   **Create New > Script...**), both inheriting `Area2D`:
   `res://scripts/hurtbox.gd` and `res://scripts/hitbox.gd`. Replace their
   text with the code below.
3. **The hero's boxes.** Open `hero.tscn`.
   - Select `Hero`. Under **Collision**, set **Layer** to 2 only and
     **Mask** to 1 only: the body stands on the world and nothing else.
   - Add an **Area2D** child of `Hero` named `Hurtbox`, and drag
     `scripts/hurtbox.gd` onto it. **Layer** 4 only, **Mask** none,
     **Monitoring** off: a hurtbox doesn't look for anything; hitboxes look
     for it. Give it a **CollisionShape2D** child named `Shape`: a
     **RectangleShape2D** of **Size** (8, 22), at **Position** (0, −12).
   - Add an **Area2D** child of `Doll` named `SwordHitbox`, with
     `scripts/hitbox.gd`. **Layer** none, **Mask** 5 only, **Monitoring**
     off, **Monitorable** off. Its `Shape`: a **RectangleShape2D** of
     **Size** (22, 18), at **Position** (14, −14), in front of the hero.
     Inside the doll, it turns round when the hero does.
   - Add an **AudioStreamPlayer** child of `Hero` named `Sound`, with
     **Bus** `SFX`.

   ![The hero's scene with SwordHitbox and Hurtbox boxed in the Scene dock: the sword's box stands in front of the hero, and the Inspector shows SwordHitbox's Monitoring off, Collision Layer with nothing ticked and Mask with only 5 ticked, all boxed](../../docs/img/06/step-11-sword.png)
4. **The dummy.** Make a new scene with a **Node2D** root named `Dummy`
   and save it as `res://scenes/dummy.tscn`. Give it:
   - an **AnimatedSprite2D** named `Sprite`: **Sprite Frames**
     `assets/art/forest_dummy.tres`, **Animation** `still`, **Autoplay**
     `still`, **Offset** (0, −24), which stands it on the origin;
   - an **Area2D** named `Hurtbox` with `hurtbox.gd`: **Layer** 5 only,
     **Mask** none, **Monitoring** off; `Shape` (12, 34) at (0, −19);
   - an **Area2D** named `StickHitbox` with `hitbox.gd`: **Layer** none,
     **Mask** 4 only, **Monitoring** off, **Monitorable** off; `Shape`
     (16, 10) at (12, −23), where the stick is when it swings.

   Attach `res://scripts/dummy.gd` to `Dummy`.

   ![The dummy's scene: Sprite, Hurtbox and StickHitbox are boxed in the Scene dock; the stick's box stands out to the right of the dummy at chest height, and the Inspector shows StickHitbox's Mask with only 4 ticked, boxed](../../docs/img/06/step-11-dummy.png)
5. **The hearts.** Make a new scene with a **CanvasLayer** root named
   `HUD`, and save it as `res://scenes/hud.tscn`. Add an **HBoxContainer**
   child named `Hearts`: **Layout > Transform > Position** (4, 4), and
   **Theme Overrides > Constants > Separation** 1. Attach
   `res://scripts/hud.gd` to `HUD`. The script makes the hearts.
6. **Into the forest.** Open `forest_1.tscn`.
   - Drag `scenes/dummy.tscn` onto `Level` and move it just above `Hero` in
     the Scene dock, so it is drawn behind the hero. **Position**
     (150, 128), **Scale** (−1, 1): the dummy is drawn facing right, and
     the negative scale turns it to face the hero.
   - Drag `scenes/hud.tscn` onto `Level`.
   - Drag `shell/end_screen.tscn` onto `Level`, and click the eye next to
     `EndScreen` to hide it.
7. Replace the scripts with the code below and save.

**Code:** `scripts/hurtbox.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hurtbox
extends Area2D
## The part of a body that can be hurt. It only reports the hit: what a hit
## does is up to its owner, which connects to the signal.

## Emitted when a hitbox hits this hurtbox: how much it hurts, and where the
## hit came from.
signal hit(damage: int, from: Vector2)


## Called by the hitbox that hits.
func take_hit(damage: int, from: Vector2) -> void:
	hit.emit(damage, from)
```

`scripts/hitbox.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hitbox
extends Area2D
## The part of a sword or a stick that hurts. While it is switched on
## (Monitoring), it hits each hurtbox that comes into it, once.

## The health a hit takes.
@export var damage := 1


func _ready() -> void:
	area_entered.connect(_on_area_entered)


func _on_area_entered(area: Area2D) -> void:
	if area is Hurtbox:
		(area as Hurtbox).take_hit(damage, global_position)
```

`scripts/dummy.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Dummy
extends Node2D
## A training dummy. Every so often it swings its stick, which hurts only on
## the frames where it is out. The sword makes it wobble.

## The frames of the swing on which the stick is out.
const STRIKE_FRAMES: Array[int] = [1, 2]

## Seconds between the end of one swing and the start of the next.
@export var swing_every := 1.5

var _wait := 0.0

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _stick: Hitbox = $StickHitbox
@onready var _hurtbox: Hurtbox = $Hurtbox


func _ready() -> void:
	_wait = swing_every
	_sprite.frame_changed.connect(_on_sprite_frame_changed)
	_sprite.animation_finished.connect(_on_sprite_animation_finished)
	_hurtbox.hit.connect(_on_hurtbox_hit)


func _physics_process(delta: float) -> void:
	if _sprite.animation != &"still":
		return
	_wait -= delta
	if _wait <= 0.0:
		_sprite.play(&"swing")


# The stick hurts only while it is out.
func _on_sprite_frame_changed() -> void:
	var out := _sprite.animation == &"swing" and _sprite.frame in STRIKE_FRAMES
	_stick.set_deferred(&"monitoring", out)


func _on_sprite_animation_finished() -> void:
	_sprite.play(&"still")
	_wait = swing_every


# The sword makes the dummy wobble, unless it is in the middle of a swing.
func _on_hurtbox_hit(_damage: int, _from: Vector2) -> void:
	if _sprite.animation != &"swing":
		_sprite.play(&"wobble")
```

`scripts/hud.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends CanvasLayer
## The hearts at the top left, one for each point of health, full or empty.
## A heart that empties gives a shake.

const ICONS := preload("res://assets/ui/hud_icons.png")
## Where the two hearts are in hud_icons.png (hud_icons.json lists them).
const FULL_REGION := Rect2(0, 0, 16, 16)
const EMPTY_REGION := Rect2(16, 0, 16, 16)

var _full := AtlasTexture.new()
var _empty := AtlasTexture.new()
# How many hearts were full the last time they were shown.
var _shown := 0

@onready var _hearts: HBoxContainer = $Hearts


func _ready() -> void:
	_full.atlas = ICONS
	_full.region = FULL_REGION
	_empty.atlas = ICONS
	_empty.region = EMPTY_REGION
	for i in Game.MAX_HEALTH:
		var heart := TextureRect.new()
		# The offset transform moves a control after its container has placed
		# it, so a shake never fights the row's layout.
		heart.offset_transform_enabled = true
		_hearts.add_child(heart)
	Game.health_changed.connect(_show)
	_show(Game.health())


func _show(health: int) -> void:
	for i in _hearts.get_child_count():
		var heart := _hearts.get_child(i) as TextureRect
		heart.texture = _full if i < health else _empty
		if i >= health and i < _shown:
			_shake(heart)
	_shown = health


func _shake(heart: Control) -> void:
	var tween := heart.create_tween()
	for x: float in [3.0, -3.0, 2.0, -2.0, 0.0]:
		tween.tween_property(heart, ^"offset_transform_position", Vector2(x, 0.0), 0.04)
```

`scripts/game.gd` gets a signal, which the HUD listens to:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the hero's health, the
## level reached and the checkpoint reached in it. An autoload, reached as
## Game.

## Emitted when the hero's health changes, with the new health.
signal health_changed(health: int)

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The hero's hearts when full.
const MAX_HEALTH := 5
## How many levels the forest has.
const LEVELS := 3


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: full health, at the start of the first level.
	Saves.defaults = {"health": MAX_HEALTH, "level": 1, "checkpoint": 0}


## The hero's hearts, from 0 to MAX_HEALTH.
func health() -> int:
	# JSON has one kind of number, so a loaded save holds 5.0, not 5.
	return int(Saves.state.get("health", MAX_HEALTH))


## Sets the hero's hearts, kept between 0 and MAX_HEALTH.
func set_health(value: int) -> void:
	Saves.state["health"] = clampi(value, 0, MAX_HEALTH)
	health_changed.emit(health())


## The level reached: 1 to LEVELS.
func level() -> int:
	return int(Saves.state.get("level", 1))


## The checkpoint reached in that level: 0 is the level's start.
func checkpoint() -> int:
	return int(Saves.state.get("checkpoint", 0))


## Records a checkpoint. A later level always counts; in the same level, an
## earlier checkpoint never replaces a later one.
func reach(level_number: int, checkpoint_number: int) -> void:
	if level_number > level() or (level_number == level() and checkpoint_number > checkpoint()):
		Saves.state["level"] = level_number
		Saves.state["checkpoint"] = checkpoint_number
```

`scripts/hero.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hero
extends CharacterBody2D
## The hero as a state machine. It is in exactly one state at a time; each
## state's function says what the hero does in it and when it changes to
## another, and change_state() runs the code for leaving one state and
## entering the next. A hit sends the hero to HURT, or to DEAD with no health
## left.

## Emitted once the hero has fallen and lain still: the game is lost.
signal died

enum State { IDLE, RUN, JUMP, FALL, ATTACK, HURT, DEAD }

## The running speed, in pixels per second, and how fast the speed changes,
## in pixels per second each second.
const SPEED := 90.0
const ACCELERATION := 700.0
## The upward speed a jump starts with, and the pull of gravity, in pixels
## per second and per second each second. Together they give a jump 52
## pixels high: enough for a log three tiles up.
const JUMP_SPEED := 270.0
const GRAVITY := 700.0
## The fastest the hero falls.
const MAX_FALL := 360.0
## How long after running off a ledge a jump still works, in seconds.
const COYOTE_TIME := 0.1
## How long before landing a press of jump is kept, in seconds.
const JUMP_BUFFER := 0.1
## How long a swing lasts, in seconds: the attack animation's length.
const SWING_TIME := 0.35
## How hard a hit knocks the hero back and up, in pixels per second.
const KNOCKBACK := Vector2(110.0, 150.0)
## How long a hit staggers the hero, and how long after a hit no other hit
## can hurt them, in seconds.
const HURT_TIME := 0.4
const INVINCIBLE_TIME := 0.8
## How long the hero lies still before the game is lost, in seconds.
const DEAD_TIME := 1.2
const HURT_SOUND := preload("res://assets/audio/sfx_hurt.wav")

## The way the hero faces: 1 for right, -1 for left.
var facing := 1
## The state the hero is in.
var state := State.IDLE

# FALL's: the time left to jump after running off a ledge, and the time left
# on a jump pressed just before landing.
var _coyote := 0.0
var _jump_buffer := 0.0
# ATTACK's: the time left in the swing.
var _swing := 0.0
# HURT's: the time left staggering, and which way the hit knocks the hero.
var _stagger := 0.0
var _knock_direction := 1.0
# DEAD's: the time left lying still.
var _lying := 0.0
# Not a state: the time left in which hits can't hurt.
var _invincible := 0.0

@onready var _doll: Doll = $Doll
@onready var _animator: AnimationPlayer = $Animator
@onready var _label: Label = $StateLabel
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _sword: Hitbox = $Doll/SwordHitbox
@onready var _sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	_hurtbox.hit.connect(_on_hurtbox_hit)
	change_state(State.IDLE)


func _process(_delta: float) -> void:
	if OS.is_debug_build() and Input.is_action_just_pressed(&"show_states"):
		_label.visible = not _label.visible
	# Blink while hits can't hurt.
	_doll.visible = _invincible <= 0.0 or int(_invincible * 20.0) % 2 == 0


func _physics_process(delta: float) -> void:
	_invincible = maxf(_invincible - delta, 0.0)
	match state:
		State.IDLE:
			_idle(delta)
		State.RUN:
			_run(delta)
		State.JUMP:
			_jump(delta)
		State.FALL:
			_fall(delta)
		State.ATTACK:
			_attack(delta)
		State.HURT:
			_hurt(delta)
		State.DEAD:
			_dead(delta)
	move_and_slide()
	# The doll is drawn facing right; a negative X scale turns it round.
	_doll.scale.x = facing


## Leaves the state the hero is in and enters another.
func change_state(new_state: State) -> void:
	var old_state := state
	# Leaving: FALL's timers end with it, and the sword stops hurting when
	# the swing ends.
	if old_state == State.FALL:
		_coyote = 0.0
		_jump_buffer = 0.0
	elif old_state == State.ATTACK:
		_sword.set_deferred(&"monitoring", false)
	state = new_state
	_label.text = State.keys()[state]
	# Entering: each state starts its animation and anything it needs.
	match state:
		State.IDLE:
			_animator.play(&"idle")
		State.RUN:
			_animator.play(&"run")
		State.JUMP:
			velocity.y = -JUMP_SPEED
			_animator.play(&"jump")
		State.FALL:
			# Running off a ledge leaves a moment to jump; jumping doesn't.
			if old_state == State.IDLE or old_state == State.RUN:
				_coyote = COYOTE_TIME
			_animator.play(&"fall")
		State.ATTACK:
			_swing = SWING_TIME
			# The sword hurts while the swing lasts.
			_sword.set_deferred(&"monitoring", true)
			_animator.play(&"attack")
		State.HURT:
			_stagger = HURT_TIME
			_invincible = INVINCIBLE_TIME
			velocity = Vector2(_knock_direction * KNOCKBACK.x, -KNOCKBACK.y)
			_animator.play(&"hurt")
			_play(HURT_SOUND)
		State.DEAD:
			_lying = DEAD_TIME
			velocity.x = 0.0
			_animator.play(&"dead")
			_play(HURT_SOUND)


func _idle(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, ACCELERATION * delta)
	if not is_on_floor():
		change_state(State.FALL)
	elif Input.is_action_just_pressed(&"jump"):
		change_state(State.JUMP)
	elif Input.is_action_just_pressed(&"attack"):
		change_state(State.ATTACK)
	elif _direction() != 0.0:
		change_state(State.RUN)


func _run(delta: float) -> void:
	_steer(delta)
	if not is_on_floor():
		change_state(State.FALL)
	elif Input.is_action_just_pressed(&"jump"):
		change_state(State.JUMP)
	elif Input.is_action_just_pressed(&"attack"):
		change_state(State.ATTACK)
	elif _direction() == 0.0:
		change_state(State.IDLE)


func _jump(delta: float) -> void:
	_steer(delta)
	velocity.y += GRAVITY * delta
	# Letting go of jump early cuts the rise short.
	if not Input.is_action_pressed(&"jump"):
		velocity.y = move_toward(velocity.y, 0.0, GRAVITY * 2.0 * delta)
	if Input.is_action_just_pressed(&"attack"):
		change_state(State.ATTACK)
	elif velocity.y >= 0.0:
		change_state(State.FALL)


func _fall(delta: float) -> void:
	_steer(delta)
	velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)
	_coyote -= delta
	_jump_buffer -= delta
	if Input.is_action_just_pressed(&"jump"):
		if _coyote > 0.0:
			change_state(State.JUMP)
			return
		_jump_buffer = JUMP_BUFFER
	if Input.is_action_just_pressed(&"attack"):
		change_state(State.ATTACK)
	elif is_on_floor():
		if _jump_buffer > 0.0:
			change_state(State.JUMP)
		elif _direction() != 0.0:
			change_state(State.RUN)
		else:
			change_state(State.IDLE)


func _attack(delta: float) -> void:
	# Feet planted on the ground; in the air, the hero keeps falling. The
	# swing never reads the stick, so the hero can't turn round in it.
	if is_on_floor():
		velocity.x = 0.0
	else:
		velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)
	_swing -= delta
	if _swing > 0.0:
		return
	if not is_on_floor():
		change_state(State.FALL)
	elif _direction() != 0.0:
		change_state(State.RUN)
	else:
		change_state(State.IDLE)


func _hurt(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, ACCELERATION * 0.5 * delta)
	velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)
	_stagger -= delta
	if _stagger > 0.0:
		return
	if not is_on_floor():
		change_state(State.FALL)
	elif _direction() != 0.0:
		change_state(State.RUN)
	else:
		change_state(State.IDLE)


func _dead(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, ACCELERATION * delta)
	velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)
	if _lying > 0.0:
		_lying -= delta
		if _lying <= 0.0:
			died.emit()


# Every hit comes through the hurtbox. The machine, not each state, decides
# what a hit does.
func _on_hurtbox_hit(damage: int, from: Vector2) -> void:
	if state == State.DEAD or _invincible > 0.0:
		return
	Game.set_health(Game.health() - damage)
	# Knocked away from where the hit came from.
	_knock_direction = 1.0 if global_position.x >= from.x else -1.0
	change_state(State.DEAD if Game.health() == 0 else State.HURT)


func _play(sound: AudioStream) -> void:
	_sound.stream = sound
	_sound.play()


## The stick or the keys: -1 for left, 1 for right, 0 for neither.
func _direction() -> float:
	return Input.get_axis(&"move_left", &"move_right")


## Runs towards the way the stick points, and faces that way.
func _steer(delta: float) -> void:
	var direction := _direction()
	velocity.x = move_toward(velocity.x, direction * SPEED, ACCELERATION * delta)
	if direction != 0.0:
		facing = 1 if direction > 0.0 else -1
```

`scripts/level.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## A level of the forest. It says which save slot it plays in and how far
## that save has got, and shows the lose screen when the hero is beaten.

@onready var _hero: Hero = $Hero
@onready var _end_screen: EndScreen = $EndScreen


func _ready() -> void:
	print("State Machine Hero ready: slot %d, level %d, checkpoint %d, %d of %d hearts" % [
			Saves.slot, Game.level(), Game.checkpoint(), Game.health(), Game.MAX_HEALTH])
	_hero.died.connect(_on_hero_died)
	_end_screen.next_pressed.connect(_on_end_screen_next_pressed)


func _on_hero_died() -> void:
	_end_screen.open("Beaten", "The forest wins this time.", "Retry")


# Retry: the level again, with full health.
func _on_end_screen_next_pressed() -> void:
	Game.set_health(Game.MAX_HEALTH)
	get_tree().reload_current_scene()
```

**Why it works:**

- **The layers keep each box to its job.** The stick's hitbox looks only
  at layer 4, where only the hero's hurtbox is; the sword looks only at
  layer 5. So the sword can't hurt the hero, and the stick can't hurt the
  dummy.
- **A hitbox hurts only while it is on.** The dummy turns its stick on for
  the two frames where it is out, and the hero turns the sword on when
  ATTACK starts and off when it ends. Both use `set_deferred()`, because
  Godot doesn't allow monitoring to change while it is reporting a hit.
- **The machine decides what a hit does, not each state.**
  `_on_hurtbox_hit()` sends the hero from any state to HURT, or to DEAD
  with no health left. DEAD ignores hits, and so does the blinking time
  after a hit. That time isn't a state: it carries on while the hero runs
  and jumps, so it is a timer kept beside the states. Step 17 turns it
  into a second machine.
- **The hearts shake with Godot 4.7's offset transform.** The HBoxContainer
  places the hearts, and anything the code sets on a heart's position is
  undone the next time the container sorts its row. The offset transform
  is applied after the container's layout, so it can move a heart for
  the shake without the container moving it back.

**Screenshot:** ![The forest: the dummy has just hit the hero with its stick; the hero is knocked back in the hurt pose, and the top left shows four full hearts and one empty](../../docs/img/06/step-11-game.png)

**Checkpoint:** press **F5** and choose **New Game > Slot 1**. Five hearts
show at the top left.

1. Walk up to the dummy and wait. It swings its stick; when the stick
   hits, the hero is knocked back, blinks, and a heart empties with a
   shake. A swing that lands while the hero still blinks doesn't hurt.
2. Stand next to the dummy and press **J**: it wobbles.
3. Press **F3**: a hit shows HURT. Let the dummy hit you until the last
   heart goes: the hero falls (DEAD), lies still, and the lose screen
   opens. Choose **Retry**: the forest starts again with five hearts.

![The lose screen over the dimmed forest: Beaten, "The forest wins this time.", with Retry (in focus) and Title; behind it the hero lies on the floor and all five hearts are empty](../../docs/img/06/step-11-game-lose.png)

**If it goes wrong:**

- *The stick never hurts.* Check the masks and layers: StickHitbox's
  **Mask** must have 4, and the hero's Hurtbox's **Layer** must be 4.
- *The Debugger says "Function blocked during in/out signal".* Monitoring
  was set directly in a hit. Use `set_deferred(&"monitoring", ...)` as the
  code does.

**Solution:** [solutions/step-11/](solutions/step-11/)

### Step 12: Dash and stun in the enum

**Goal:** add two more states to the enum machine: DASH, a short, fast,
level rush that hits can't hurt, and STUN, which the dummy's new heavy
swing causes. Both work, but count how many places in `hero.gd` each one
touches, and find the bug that one of those places hides.

**Nodes and settings:**

1. **Stars for the stun.** Open `hero.tscn` and add an **AnimatedSprite2D**
   child of `Hero` named `Stars`. Set **Sprite Frames** to
   `assets/art/forest_effects.tres`, **Animation** to `stars`, and
   **Position** to (0, −30), so the stars circle the hero's head. `Stars`
   is a child of `Hero`, not of `Doll`, so it doesn't turn round when the
   hero does. When it is in place, click the eye next to `Stars` to hide
   it: the code shows it.

   ![The hero's scene with Stars selected and boxed in the Scene dock: four yellow stars circle the hero's head in the viewport, the SpriteFrames panel shows the stars animation of forest_effects, and the Inspector has Sprite Frames, Animation (stars) and Position (0, −30) boxed](../../docs/img/06/step-12.png)
2. **A heavy hit.** A hitbox now says whether its hit is heavy, and the
   hurtbox passes that on. Replace `scripts/hitbox.gd` and
   `scripts/hurtbox.gd` with the code below. The `hit` signal gains a
   third value, so every function connected to it needs a third
   parameter: the dummy's and the hero's.
3. **The dummy's heavy swing.** Replace `scripts/dummy.gd`. Every third
   swing is now the slow `heavy` one, with a long wind-up you can see
   coming. Select the `Dummy` in `forest_1.tscn`: the Inspector shows
   **Heavy Every** 3 next to **Swing Every**.
4. Replace `scripts/hero.gd` and save. The `dash` action is already in the
   Input Map from step 3: **L** or **Shift**, or the right shoulder button.

**Code:** `scripts/hitbox.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hitbox
extends Area2D
## The part of a sword or a stick that hurts. While it is switched on
## (Monitoring), it hits each hurtbox that comes into it, once.

## The health a hit takes.
@export var damage := 1
## A heavy hit stuns instead of only hurting.
@export var heavy := false


func _ready() -> void:
	area_entered.connect(_on_area_entered)


func _on_area_entered(area: Area2D) -> void:
	if area is Hurtbox:
		(area as Hurtbox).take_hit(damage, global_position, heavy)
```

`scripts/hurtbox.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hurtbox
extends Area2D
## The part of a body that can be hurt. It only reports the hit: what a hit
## does is up to its owner, which connects to the signal.

## Emitted when a hitbox hits this hurtbox: how much it hurts, where the hit
## came from, and whether it is a heavy hit.
signal hit(damage: int, from: Vector2, heavy: bool)


## Called by the hitbox that hits.
func take_hit(damage: int, from: Vector2, heavy := false) -> void:
	hit.emit(damage, from, heavy)
```

`scripts/dummy.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Dummy
extends Node2D
## A training dummy. Every so often it swings its stick, which hurts only on
## the frames where it is out; every few swings is a heavy one, which stuns.
## The sword makes it wobble.

## The frames of each swing on which the stick is out.
const STRIKE_FRAMES: Array[int] = [1, 2]
const HEAVY_STRIKE_FRAMES: Array[int] = [2, 3]

## Seconds between the end of one swing and the start of the next.
@export var swing_every := 1.5
## Which swings are heavy: 3 makes every third one heavy, 0 makes none.
@export var heavy_every := 3

var _wait := 0.0
var _swings := 0

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _stick: Hitbox = $StickHitbox
@onready var _hurtbox: Hurtbox = $Hurtbox


func _ready() -> void:
	_wait = swing_every
	_sprite.frame_changed.connect(_on_sprite_frame_changed)
	_sprite.animation_finished.connect(_on_sprite_animation_finished)
	_hurtbox.hit.connect(_on_hurtbox_hit)


func _physics_process(delta: float) -> void:
	if _sprite.animation != &"still":
		return
	_wait -= delta
	if _wait > 0.0:
		return
	_swings += 1
	var heavy := heavy_every > 0 and _swings % heavy_every == 0
	_stick.heavy = heavy
	_sprite.play(&"heavy" if heavy else &"swing")


# The stick hurts only while it is out.
func _on_sprite_frame_changed() -> void:
	var out := false
	if _sprite.animation == &"swing":
		out = _sprite.frame in STRIKE_FRAMES
	elif _sprite.animation == &"heavy":
		out = _sprite.frame in HEAVY_STRIKE_FRAMES
	_stick.set_deferred(&"monitoring", out)


func _on_sprite_animation_finished() -> void:
	_sprite.play(&"still")
	_wait = swing_every


# The sword makes the dummy wobble, unless it is in the middle of a swing.
func _on_hurtbox_hit(_damage: int, _from: Vector2, _heavy: bool) -> void:
	if _sprite.animation == &"still" or _sprite.animation == &"wobble":
		_sprite.play(&"wobble")
```

`scripts/hero.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hero
extends CharacterBody2D
## The hero as a state machine. It is in exactly one state at a time; each
## state's function says what the hero does in it and when it changes to
## another, and change_state() runs the code for leaving one state and
## entering the next. A hit sends the hero to HURT, a heavy hit to STUN, and
## either to DEAD with no health left.

## Emitted once the hero has fallen and lain still: the game is lost.
signal died

enum State { IDLE, RUN, JUMP, FALL, ATTACK, HURT, DEAD, DASH, STUN }

## The running speed, in pixels per second, and how fast the speed changes,
## in pixels per second each second.
const SPEED := 90.0
const ACCELERATION := 700.0
## The upward speed a jump starts with, and the pull of gravity, in pixels
## per second and per second each second. Together they give a jump 52
## pixels high: enough for a log three tiles up.
const JUMP_SPEED := 270.0
const GRAVITY := 700.0
## The fastest the hero falls.
const MAX_FALL := 360.0
## How long after running off a ledge a jump still works, in seconds.
const COYOTE_TIME := 0.1
## How long before landing a press of jump is kept, in seconds.
const JUMP_BUFFER := 0.1
## How long a swing lasts, in seconds: the attack animation's length.
const SWING_TIME := 0.35
## How hard a hit knocks the hero back and up, in pixels per second.
const KNOCKBACK := Vector2(110.0, 150.0)
## How long a hit staggers the hero, and how long after a hit no other hit
## can hurt them, in seconds.
const HURT_TIME := 0.4
const INVINCIBLE_TIME := 0.8
## How long the hero lies still before the game is lost, in seconds.
const DEAD_TIME := 1.2
## How fast and how long a dash is, and the wait before the next one, in
## pixels per second and seconds.
const DASH_SPEED := 240.0
const DASH_TIME := 0.18
const DASH_COOLDOWN := 0.4
## How long a heavy hit stuns the hero, and how much of it each press of
## jump or attack shakes off, in seconds.
const STUN_TIME := 1.2
const STUN_SHAKE := 0.15
const HURT_SOUND := preload("res://assets/audio/sfx_hurt.wav")
const STUN_SOUND := preload("res://assets/audio/sfx_stun.wav")

## The way the hero faces: 1 for right, -1 for left.
var facing := 1
## The state the hero is in.
var state := State.IDLE

# FALL's: the time left to jump after running off a ledge, and the time left
# on a jump pressed just before landing.
var _coyote := 0.0
var _jump_buffer := 0.0
# ATTACK's: the time left in the swing.
var _swing := 0.0
# HURT's: the time left staggering, and which way the hit knocks the hero.
var _stagger := 0.0
var _knock_direction := 1.0
# DEAD's: the time left lying still.
var _lying := 0.0
# DASH's: the time left in the dash, and the wait before the next one.
var _dash_time := 0.0
var _dash_cooldown := 0.0
# STUN's: the time left seeing stars.
var _dazed := 0.0
# Not a state: the time left in which hits can't hurt.
var _invincible := 0.0

@onready var _doll: Doll = $Doll
@onready var _animator: AnimationPlayer = $Animator
@onready var _label: Label = $StateLabel
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _sword: Hitbox = $Doll/SwordHitbox
@onready var _sound: AudioStreamPlayer = $Sound
@onready var _stars: AnimatedSprite2D = $Stars


func _ready() -> void:
	_hurtbox.hit.connect(_on_hurtbox_hit)
	change_state(State.IDLE)


func _process(_delta: float) -> void:
	if OS.is_debug_build() and Input.is_action_just_pressed(&"show_states"):
		_label.visible = not _label.visible
	# Blink while hits can't hurt.
	_doll.visible = _invincible <= 0.0 or int(_invincible * 20.0) % 2 == 0


func _physics_process(delta: float) -> void:
	_invincible = maxf(_invincible - delta, 0.0)
	_dash_cooldown = maxf(_dash_cooldown - delta, 0.0)
	# A dash works from almost every state, so it is checked once, here,
	# instead of in each state's function.
	var can_dash := state != State.DASH and state != State.HURT and state != State.DEAD
	if can_dash and _dash_cooldown <= 0.0 and Input.is_action_just_pressed(&"dash"):
		change_state(State.DASH)
	match state:
		State.IDLE:
			_idle(delta)
		State.RUN:
			_run(delta)
		State.JUMP:
			_jump(delta)
		State.FALL:
			_fall(delta)
		State.ATTACK:
			_attack(delta)
		State.HURT:
			_hurt(delta)
		State.DEAD:
			_dead(delta)
		State.DASH:
			_dash(delta)
		State.STUN:
			_stun(delta)
	move_and_slide()
	# The doll is drawn facing right; a negative X scale turns it round.
	_doll.scale.x = facing


## Leaves the state the hero is in and enters another.
func change_state(new_state: State) -> void:
	var old_state := state
	# Leaving: FALL's timers end with it, and the sword stops hurting when
	# the swing ends.
	if old_state == State.FALL:
		_coyote = 0.0
		_jump_buffer = 0.0
	elif old_state == State.ATTACK:
		_sword.set_deferred(&"monitoring", false)
	elif old_state == State.DASH:
		# The wait for the next dash starts when this one ends, and the hero
		# comes out of it at running speed.
		_dash_cooldown = DASH_COOLDOWN
		velocity.x = clampf(velocity.x, -SPEED, SPEED)
	elif old_state == State.STUN:
		_stars.hide()
	state = new_state
	_label.text = State.keys()[state]
	# Entering: each state starts its animation and anything it needs.
	match state:
		State.IDLE:
			_animator.play(&"idle")
		State.RUN:
			_animator.play(&"run")
		State.JUMP:
			velocity.y = -JUMP_SPEED
			_animator.play(&"jump")
		State.FALL:
			# Running off a ledge leaves a moment to jump; jumping doesn't.
			if old_state == State.IDLE or old_state == State.RUN:
				_coyote = COYOTE_TIME
			_animator.play(&"fall")
		State.ATTACK:
			_swing = SWING_TIME
			# The sword hurts while the swing lasts.
			_sword.set_deferred(&"monitoring", true)
			_animator.play(&"attack")
		State.HURT:
			_stagger = HURT_TIME
			_invincible = INVINCIBLE_TIME
			velocity = Vector2(_knock_direction * KNOCKBACK.x, -KNOCKBACK.y)
			_animator.play(&"hurt")
			_play(HURT_SOUND)
		State.DEAD:
			_lying = DEAD_TIME
			velocity.x = 0.0
			_animator.play(&"dead")
			_play(HURT_SOUND)
		State.DASH:
			# The way the stick points, or else the way the hero faces.
			if _direction() != 0.0:
				facing = 1 if _direction() > 0.0 else -1
			_dash_time = DASH_TIME
			velocity = Vector2(facing * DASH_SPEED, 0.0)
			# Hits can't hurt during a dash.
			_invincible = maxf(_invincible, DASH_TIME)
			_animator.play(&"dash")
		State.STUN:
			_dazed = STUN_TIME
			velocity.x = 0.0
			_stars.show()
			_stars.play(&"stars")
			_animator.play(&"stun")
			_play(STUN_SOUND)


func _idle(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, ACCELERATION * delta)
	if not is_on_floor():
		change_state(State.FALL)
	elif Input.is_action_just_pressed(&"jump"):
		change_state(State.JUMP)
	elif Input.is_action_just_pressed(&"attack"):
		change_state(State.ATTACK)
	elif _direction() != 0.0:
		change_state(State.RUN)


func _run(delta: float) -> void:
	_steer(delta)
	if not is_on_floor():
		change_state(State.FALL)
	elif Input.is_action_just_pressed(&"jump"):
		change_state(State.JUMP)
	elif Input.is_action_just_pressed(&"attack"):
		change_state(State.ATTACK)
	elif _direction() == 0.0:
		change_state(State.IDLE)


func _jump(delta: float) -> void:
	_steer(delta)
	velocity.y += GRAVITY * delta
	# Letting go of jump early cuts the rise short.
	if not Input.is_action_pressed(&"jump"):
		velocity.y = move_toward(velocity.y, 0.0, GRAVITY * 2.0 * delta)
	if Input.is_action_just_pressed(&"attack"):
		change_state(State.ATTACK)
	elif velocity.y >= 0.0:
		change_state(State.FALL)


func _fall(delta: float) -> void:
	_steer(delta)
	velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)
	_coyote -= delta
	_jump_buffer -= delta
	if Input.is_action_just_pressed(&"jump"):
		if _coyote > 0.0:
			change_state(State.JUMP)
			return
		_jump_buffer = JUMP_BUFFER
	if Input.is_action_just_pressed(&"attack"):
		change_state(State.ATTACK)
	elif is_on_floor():
		if _jump_buffer > 0.0:
			change_state(State.JUMP)
		elif _direction() != 0.0:
			change_state(State.RUN)
		else:
			change_state(State.IDLE)


func _attack(delta: float) -> void:
	# Feet planted on the ground; in the air, the hero keeps falling. The
	# swing never reads the stick, so the hero can't turn round in it.
	if is_on_floor():
		velocity.x = 0.0
	else:
		velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)
	_swing -= delta
	if _swing > 0.0:
		return
	if not is_on_floor():
		change_state(State.FALL)
	elif _direction() != 0.0:
		change_state(State.RUN)
	else:
		change_state(State.IDLE)


func _hurt(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, ACCELERATION * 0.5 * delta)
	velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)
	_stagger -= delta
	if _stagger > 0.0:
		return
	if not is_on_floor():
		change_state(State.FALL)
	elif _direction() != 0.0:
		change_state(State.RUN)
	else:
		change_state(State.IDLE)


func _dead(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, ACCELERATION * delta)
	velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)
	if _lying > 0.0:
		_lying -= delta
		if _lying <= 0.0:
			died.emit()


func _dash(delta: float) -> void:
	# Straight and fast: no gravity and no steering.
	velocity.y = 0.0
	_dash_time -= delta
	if _dash_time > 0.0:
		return
	if not is_on_floor():
		change_state(State.FALL)
	elif _direction() != 0.0:
		change_state(State.RUN)
	else:
		change_state(State.IDLE)


func _stun(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, ACCELERATION * delta)
	velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)
	_dazed -= delta
	# Pressing buttons shakes the stars off sooner.
	if Input.is_action_just_pressed(&"jump") or Input.is_action_just_pressed(&"attack"):
		_dazed -= STUN_SHAKE
	if _dazed > 0.0:
		return
	if not is_on_floor():
		change_state(State.FALL)
	elif _direction() != 0.0:
		change_state(State.RUN)
	else:
		change_state(State.IDLE)


# Every hit comes through the hurtbox. The machine, not each state, decides
# what a hit does.
func _on_hurtbox_hit(damage: int, from: Vector2, heavy: bool) -> void:
	if state == State.DEAD or _invincible > 0.0:
		return
	Game.set_health(Game.health() - damage)
	# Knocked away from where the hit came from.
	_knock_direction = 1.0 if global_position.x >= from.x else -1.0
	if Game.health() == 0:
		change_state(State.DEAD)
	elif heavy:
		change_state(State.STUN)
	else:
		change_state(State.HURT)


func _play(sound: AudioStream) -> void:
	_sound.stream = sound
	_sound.play()


## The stick or the keys: -1 for left, 1 for right, 0 for neither.
func _direction() -> float:
	return Input.get_axis(&"move_left", &"move_right")


## Runs towards the way the stick points, and faces that way.
func _steer(delta: float) -> void:
	var direction := _direction()
	velocity.x = move_toward(velocity.x, direction * SPEED, ACCELERATION * delta)
	if direction != 0.0:
		facing = 1 if direction > 0.0 else -1
```

**Why it works (and where it starts to creak):** count the places each new
state needed in `hero.gd`.

| | DASH | STUN |
| --- | --- | --- |
| 1. Its name | `enum State` | `enum State` |
| 2. A line in the `match` | `_dash(delta)` | `_stun(delta)` |
| 3. Entering and leaving | `change_state()`: speed, time, no hits; the cooldown | `change_state()`: stars, sound; hiding the stars |
| 4. Its own function | `_dash()` | `_stun()` |
| 5. The way in | the check above the `match` | `_on_hurtbox_hit()` |

Five places in one long file, plus their constants and variables. And
there is a sixth that nothing points to. The dash check sits above the
`match` so that it works from every state, which is why it has to list the
states that *can't* dash. That list was written before STUN existed, and
nobody added STUN to it. A stunned hero can dash.

Nothing in the language warns you: the code is correct for every state it
was written for. The more states share code like this, the more such lists
there are, and every new state has to be added to all of them. Step 13
moves each state into its own node, and in step 14 dash and stun come back
in a form where this bug can't happen.

**Screenshot:** ![The forest with the state shown: the dummy's heavy swing has just hit the hero, who stands with the sword lowered and yellow stars circling their head, under the word STUN; the top left shows four full hearts and one empty](../../docs/img/06/step-12-game.png)

**Checkpoint:** press **F5**, choose **New Game > Slot 1**, and press
**F3** to show the state.

1. Press **L**: the hero dashes forward, blinking, and DASH shows. Press
   **L** again at once: nothing, until the short cooldown is over. Jump
   and dash: the hero flies level, without falling, until the dash ends.
2. Stand next to the dummy. After two quick swings it winds up slowly:
   when the heavy swing lands, the hero sees stars and STUN shows. The
   stars go after a little more than a second; pressing **J** or **Space**
   quickly shakes them off sooner.
3. **The bug.** Let the heavy swing land again, and press **L** while the
   stars are still showing: the hero dashes straight out of the stun.

![The forest with the state shown: the hero rushes right, low and leaning forward with the sword held back, under the word DASH](../../docs/img/06/step-12-game-dash.png)

**If it goes wrong:**

- *The Debugger says "Method expected 2 argument(s), but called with 3"
  when something is hit.* A function connected to `hit` still has two
  parameters. Give `_on_hurtbox_hit()` in `dummy.gd` and in `hero.gd` the
  third one, `heavy: bool` (`_heavy: bool` where it isn't used).
- *The stars always show, or never.* `Stars` must start hidden (its eye
  closed), and the code must call both `_stars.show()` when STUN starts
  and `_stars.hide()` when it ends.

**Solution:** [solutions/step-12/](solutions/step-12/)

### Step 13: Refactor: one node per state

**Goal:** turn the enum machine into nodes. A `StateMachine` node holds the
states as its children, each with a script of its own, and passes each
frame to the current state only. The hero's script shrinks to what the
states share. Idle, Run, Jump, Fall, Attack, Hurt and Dead move over in
this step; dash and stun stay out until step 14, which adds them back as
nodes.

**Nodes and settings:**

1. **Three base scripts.** Make these three scripts on their own (right-click
   `scripts`, **Create New > Script...**), and replace their text with the
   code below:
   - `res://scripts/state.gd`, inheriting **Node**: `class_name State`,
     one state of any machine;
   - `res://scripts/state_machine.gd`, inheriting **Node**:
     `class_name StateMachine`;
   - `res://scripts/hero_state.gd`, inheriting **State**: `class_name
     HeroState`, a state that can reach the hero. If **State** isn't in
     the list yet, save `state.gd` first.
2. **The machine.** Open `hero.tscn`. Add a **Node** child of `Hero` named
   `Machine` and attach `scripts/state_machine.gd` to it.
3. **The states.** Add seven **Node** children of `Machine`, named `Idle`,
   `Run`, `Jump`, `Fall`, `Attack`, `Hurt` and `Dead`. Make a folder
   `scripts/hero_states/`, and attach a new script to each state there
   (`idle.gd`, `run.gd` and so on), with **Inherits** set to `HeroState`.
4. Select `Machine` and set **Initial State** to `Idle`: click
   **Assign...** and pick it.

   ![The hero's scene with Doll and Hurtbox folded: Machine and its seven children, Idle, Run, Jump, Fall, Attack, Hurt and Dead, are boxed in the Scene dock, each with a script, and the Inspector shows Machine's Initial State set to Idle (boxed)](../../docs/img/06/step-13.png)
5. Select `Attack`. Once its script is in, the Inspector shows **Sword**:
   assign `Doll/SwordHitbox`.

   ![Attack selected in the hero's scene: Attack and SwordHitbox are boxed in the Scene dock, and the Inspector shows Attack's Sword set to SwordHitbox (boxed)](../../docs/img/06/step-13-attack.png)
6. Replace `scripts/hero.gd` with the code below, and fill in each state's
   script. `Stars` stays in the scene; the Stun state uses it in step 14.

**Code:** `scripts/state.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name State
extends Node
## One state of a StateMachine: a child node of the machine, with a script
## of its own. The machine calls these functions on the current state only;
## each state overrides the ones it needs.

## The machine this state belongs to. The machine sets it.
var machine: StateMachine


## Called when the machine enters this state. `previous` is the name of the
## state it left, or empty when the machine starts.
func enter(_previous: StringName) -> void:
	pass


## Called when the machine leaves this state.
func exit() -> void:
	pass


## Called once each physics frame, before physics_update(), to read the
## buttons. If it changes the state, physics_update() waits for the new
## state's turn next frame.
func handle_input() -> void:
	pass


## Called once each physics frame: moves, counts down, and changes state
## when the world says so, such as on landing.
func physics_update(_delta: float) -> void:
	pass
```

`scripts/state_machine.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name StateMachine
extends Node
## Holds a set of states, its children, and knows which one is current. Its
## owner calls physics_update() each physics frame, and the machine passes
## the call on to the current state, and to no other.

## Emitted after every change of state, with the new state's name.
signal state_changed(state_name: StringName)

## The state the machine starts in.
@export var initial_state: State

## The current state.
var state: State


func _ready() -> void:
	for child in get_children():
		(child as State).machine = self
	# The states use their owner's nodes, which are ready only once the
	# owner is: the owner's _ready() runs after its children's.
	await owner.ready
	state = initial_state
	state.enter(&"")
	state_changed.emit(state.name)


## Runs the current state for one physics frame.
func physics_update(delta: float) -> void:
	if state == null:
		return
	var current := state
	current.handle_input()
	if state == current:
		current.physics_update(delta)


## Leaves the current state and enters the one named `target`.
func transition_to(target: StringName) -> void:
	var next := get_node(NodePath(target)) as State
	var previous := state.name
	state.exit()
	state = next
	state.enter(previous)
	state_changed.emit(state.name)
```

`scripts/hero_state.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name HeroState
extends State
## A state of the hero. It reaches the hero, the root of its scene, as
## `hero`.

@onready var hero := owner as Hero


## Ends a state that ends by itself: falling in the air, and on the ground
## running or standing, as the stick says.
func finish() -> void:
	if not hero.is_on_floor():
		machine.transition_to(&"Fall")
	elif hero.direction() != 0.0:
		machine.transition_to(&"Run")
	else:
		machine.transition_to(&"Idle")
```

`scripts/hero_states/idle.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## Standing on the ground.


func enter(_previous: StringName) -> void:
	hero.animate(&"idle")


func handle_input() -> void:
	if Input.is_action_just_pressed(&"jump"):
		machine.transition_to(&"Jump")
	elif Input.is_action_just_pressed(&"attack"):
		machine.transition_to(&"Attack")


func physics_update(delta: float) -> void:
	hero.slow_down(delta)
	if not hero.is_on_floor():
		machine.transition_to(&"Fall")
	elif hero.direction() != 0.0:
		machine.transition_to(&"Run")
```

`scripts/hero_states/run.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## Running on the ground.


func enter(_previous: StringName) -> void:
	hero.animate(&"run")


func handle_input() -> void:
	if Input.is_action_just_pressed(&"jump"):
		machine.transition_to(&"Jump")
	elif Input.is_action_just_pressed(&"attack"):
		machine.transition_to(&"Attack")


func physics_update(delta: float) -> void:
	hero.steer(delta)
	if not hero.is_on_floor():
		machine.transition_to(&"Fall")
	elif hero.direction() == 0.0:
		machine.transition_to(&"Idle")
```

`scripts/hero_states/jump.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## Rising. Together with gravity, the jump's speed gives a jump 52 pixels
## high: enough for a log three tiles up.

## The upward speed a jump starts with, in pixels per second.
const JUMP_SPEED := 270.0


func enter(_previous: StringName) -> void:
	hero.velocity.y = -JUMP_SPEED
	hero.animate(&"jump")


func handle_input() -> void:
	if Input.is_action_just_pressed(&"attack"):
		machine.transition_to(&"Attack")


func physics_update(delta: float) -> void:
	hero.steer(delta)
	hero.fall(delta)
	# Letting go of jump early cuts the rise short.
	if not Input.is_action_pressed(&"jump"):
		hero.velocity.y = move_toward(hero.velocity.y, 0.0, Hero.GRAVITY * 2.0 * delta)
	if hero.velocity.y >= 0.0:
		machine.transition_to(&"Fall")
```

`scripts/hero_states/fall.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## Falling, after a jump or off a ledge, until the hero lands.

## How long after running off a ledge a jump still works, in seconds.
const COYOTE_TIME := 0.1
## How long before landing a press of jump is kept, in seconds.
const JUMP_BUFFER := 0.1

var _coyote := 0.0
var _jump_buffer := 0.0


func enter(previous: StringName) -> void:
	# Running off a ledge leaves a moment to jump; jumping doesn't.
	_coyote = COYOTE_TIME if previous == &"Idle" or previous == &"Run" else 0.0
	_jump_buffer = 0.0
	hero.animate(&"fall")


func handle_input() -> void:
	if Input.is_action_just_pressed(&"jump"):
		if _coyote > 0.0:
			machine.transition_to(&"Jump")
			return
		_jump_buffer = JUMP_BUFFER
	if Input.is_action_just_pressed(&"attack"):
		machine.transition_to(&"Attack")


func physics_update(delta: float) -> void:
	hero.steer(delta)
	hero.fall(delta)
	_coyote -= delta
	_jump_buffer -= delta
	if not hero.is_on_floor():
		return
	if _jump_buffer > 0.0:
		machine.transition_to(&"Jump")
	else:
		finish()
```

`scripts/hero_states/attack.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## A swing of the sword. Feet planted on the ground; in the air, the hero
## keeps falling. The swing never reads the stick, so the hero can't turn
## round in it.

## How long a swing lasts, in seconds: the attack animation's length.
const SWING_TIME := 0.35

## The sword's hitbox, which hurts only while the swing lasts.
@export var sword: Hitbox

var _swing := 0.0


func enter(_previous: StringName) -> void:
	_swing = SWING_TIME
	sword.set_deferred(&"monitoring", true)
	hero.animate(&"attack")


func exit() -> void:
	sword.set_deferred(&"monitoring", false)


func physics_update(delta: float) -> void:
	if hero.is_on_floor():
		hero.velocity.x = 0.0
	else:
		hero.fall(delta)
	_swing -= delta
	if _swing <= 0.0:
		finish()
```

`scripts/hero_states/hurt.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## Knocked back by a hit, away from where it came from.

## How hard a hit knocks the hero back and up, in pixels per second.
const KNOCKBACK := Vector2(110.0, 150.0)
## How long a hit staggers the hero, and how long after a hit no other hit
## can hurt them, in seconds.
const HURT_TIME := 0.4
const INVINCIBLE_TIME := 0.8

var _stagger := 0.0


func enter(_previous: StringName) -> void:
	_stagger = HURT_TIME
	hero.invincible = INVINCIBLE_TIME
	hero.velocity = Vector2(hero.knock_direction * KNOCKBACK.x, -KNOCKBACK.y)
	hero.animate(&"hurt")
	hero.play_sound(Hero.HURT_SOUND)


func physics_update(delta: float) -> void:
	hero.slow_down(delta, 0.5)
	hero.fall(delta)
	_stagger -= delta
	if _stagger <= 0.0:
		finish()
```

`scripts/hero_states/dead.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## Out of health: the hero falls, lies still, and the game is lost.

## How long the hero lies still before the game is lost, in seconds.
const DEAD_TIME := 1.2

var _lying := 0.0


func enter(_previous: StringName) -> void:
	_lying = DEAD_TIME
	hero.velocity.x = 0.0
	hero.animate(&"dead")
	hero.play_sound(Hero.HURT_SOUND)


func physics_update(delta: float) -> void:
	hero.slow_down(delta)
	hero.fall(delta)
	if _lying <= 0.0:
		return
	_lying -= delta
	if _lying <= 0.0:
		hero.died.emit()
```

`scripts/hero.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hero
extends CharacterBody2D
## The hero: a body that a state machine drives. Each state is a child of
## Machine, with a script of its own. This script keeps what the states
## share: running, falling, facing, the doll's animations, sounds, and hits.

## Emitted once the hero has fallen and lain still: the game is lost.
@warning_ignore("unused_signal")
signal died

## The running speed, in pixels per second, and how fast the speed changes,
## in pixels per second each second.
const SPEED := 90.0
const ACCELERATION := 700.0
## The pull of gravity, in pixels per second each second, and the fastest
## the hero falls.
const GRAVITY := 700.0
const MAX_FALL := 360.0
const HURT_SOUND := preload("res://assets/audio/sfx_hurt.wav")

## The way the hero faces: 1 for right, -1 for left.
var facing := 1
## Which way the last hit knocks the hero: 1 for right, -1 for left.
var knock_direction := 1.0
## The time left in which hits can't hurt, in seconds. It isn't a state: it
## goes on while the hero runs and jumps.
var invincible := 0.0

@onready var _doll: Doll = $Doll
@onready var _animator: AnimationPlayer = $Animator
@onready var _label: Label = $StateLabel
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _sound: AudioStreamPlayer = $Sound
@onready var _machine: StateMachine = $Machine


func _ready() -> void:
	_hurtbox.hit.connect(_on_hurtbox_hit)
	_machine.state_changed.connect(_on_machine_state_changed)


func _process(_delta: float) -> void:
	if OS.is_debug_build() and Input.is_action_just_pressed(&"show_states"):
		_label.visible = not _label.visible
	# Blink while hits can't hurt.
	_doll.visible = invincible <= 0.0 or int(invincible * 20.0) % 2 == 0


func _physics_process(delta: float) -> void:
	invincible = maxf(invincible - delta, 0.0)
	# The current state sets the velocity; then the hero moves.
	_machine.physics_update(delta)
	move_and_slide()
	# The doll is drawn facing right; a negative X scale turns it round.
	_doll.scale.x = facing


## Plays one of the doll's animations.
func animate(animation_name: StringName) -> void:
	_animator.play(animation_name)


func play_sound(sound: AudioStream) -> void:
	_sound.stream = sound
	_sound.play()


## The stick or the keys: -1 for left, 1 for right, 0 for neither.
func direction() -> float:
	return Input.get_axis(&"move_left", &"move_right")


## Runs towards the way the stick points, and faces that way.
func steer(delta: float) -> void:
	var stick := direction()
	velocity.x = move_toward(velocity.x, stick * SPEED, ACCELERATION * delta)
	if stick != 0.0:
		facing = 1 if stick > 0.0 else -1


## Slows down to a stop, `share` times as fast as running speeds up.
func slow_down(delta: float, share := 1.0) -> void:
	velocity.x = move_toward(velocity.x, 0.0, ACCELERATION * share * delta)


## Gravity, up to the fastest fall.
func fall(delta: float) -> void:
	velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)


# Every hit comes through the hurtbox. The hero, not each state, decides
# what a hit does.
func _on_hurtbox_hit(damage: int, from: Vector2, _heavy: bool) -> void:
	if _machine.state.name == &"Dead" or invincible > 0.0:
		return
	Game.set_health(Game.health() - damage)
	# Knocked away from where the hit came from.
	knock_direction = 1.0 if global_position.x >= from.x else -1.0
	_machine.transition_to(&"Dead" if Game.health() == 0 else &"Hurt")


func _on_machine_state_changed(state_name: StringName) -> void:
	_label.text = String(state_name).to_upper()
```

**Why it works:**

- **Each state's code and numbers live in one place.** Fall's coyote time
  and jump buffer are Fall's own variables, the swing's length is Attack's,
  and entering and leaving are each state's `enter()` and `exit()`. The
  long `match` and the two `if` chains in `change_state()` are gone: the
  machine calls the current state's functions, and Godot finds the right
  ones because each state has its own script.
- **Only the current state runs.** Every physics frame the hero calls
  `_machine.physics_update()`, and the machine calls `handle_input()` and
  `physics_update()` on the current state and no other. The states read
  the buttons with `Input`, as before, so the press of a jump is still
  seen in the physics frame, where coyote time and the jump buffer count.
- **`await owner.ready`.** Godot readies children before their parent, so
  when the machine is ready, the hero isn't yet and its `@onready`
  variables are still empty. The machine waits for its owner, the hero,
  before entering the first state, whose `enter()` plays an animation on
  the hero's `Animator`.
- **The machine reports, the hero shows.** `state_changed` carries the
  new state's name, and the hero puts it on the F3 label.
- **`@warning_ignore("unused_signal")`.** The Dead state emits `died` now,
  not `hero.gd`. Godot warns about a signal that its own script never
  emits ("The signal "died" is declared but never explicitly used in the
  class."), so the line above `signal died` tells it that this one is
  emitted elsewhere on purpose.

**Screenshot:** ![The forest with the state shown: the hero rises in a jump to the right, under the word JUMP](../../docs/img/06/step-13-game.png)

**Checkpoint:** press **F5**, choose **New Game > Slot 1**, and press
**F3**. The hero plays exactly as in step 11: run, jump (tap for a short
one), swing on the ground and in the air, run off the bank and jump just
after the edge, let the dummy hurt you. The label shows the node's name
in capitals: IDLE, RUN, JUMP, FALL, ATTACK, HURT, DEAD. **L** does
nothing, and the dummy's heavy swing only hurts, until step 14.

**If it goes wrong:**

- *The Debugger says "Invalid assignment of property or key 'machine' ...
  on a base object of type 'Nil'" in `state_machine.gd`.* A child of
  `Machine` has no script, or one that doesn't inherit `HeroState`. Every
  child of the machine must be a state.
- *"Node not found: "Jumps" (relative to ".../Machine")", then "Invalid
  call. Nonexistent function 'enter' in base 'Nil'".* A `transition_to()`
  names a state that isn't there: the names in the code must match the
  node names exactly, capitals included.
- *"Invalid call. Nonexistent function 'enter' in base 'Nil'" as the game
  starts, with no "Node not found" before it.* **Initial State** on
  `Machine` is empty: set it to `Idle`.
- *The hero doesn't move at all and the label stays at IDLE.* `hero.gd`
  doesn't call `_machine.physics_update(delta)`.

**Solution:** [solutions/step-13/](solutions/step-13/)

### Step 14: Dash and stun as nodes

**Goal:** bring dash and stun back, each as one node with one script. The
dash's cooldown moves onto the Dash node, and step 12's bug, the dash out
of a stun, can't happen any more.

**Nodes and settings:**

1. Open `hero.tscn`. Add two more **Node** children of `Machine`, named
   `Dash` and `Stun`, and attach a new script to each in
   `scripts/hero_states/` (`dash.gd`, `stun.gd`), inheriting `HeroState`.
2. **The cooldown.** Add a **Timer** child of `Dash` named `Cooldown`:
   **Process Callback** Physics, **Wait Time** 0.4, **One Shot** on. A
   physics timer counts game time in physics frames, the same time the
   states count in.

   ![The hero's scene with Doll and Hurtbox folded: Dash and its Cooldown child are boxed in the Scene dock under Machine, and the Inspector shows Cooldown's Process Callback (Physics), Wait Time (0.4 s) and One Shot (on), each boxed](../../docs/img/06/step-14.png)
3. **The stars.** Once `stun.gd` is in, select `Stun` and assign `Stars`
   to its **Stars** property.

   ![Stun selected and boxed in the Scene dock, below Dash and its Cooldown; the stars circle the hero's head in the viewport, and the Inspector shows Stun's Stars property set to the Stars node (boxed)](../../docs/img/06/step-14-stun.png)
4. Replace the scripts with the code below. `State` gains `can_enter()`,
   the machine asks it before every change, and Idle, Run, Jump and Fall
   each gain the one line that goes to Dash.

**Code:** `scripts/state.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name State
extends Node
## One state of a StateMachine: a child node of the machine, with a script
## of its own. The machine calls these functions on the current state only;
## each state overrides the ones it needs.

## The machine this state belongs to. The machine sets it.
var machine: StateMachine


## Asked before the machine enters this state. A state that isn't ready,
## such as a dash still cooling down, returns false, and the machine stays
## where it is.
func can_enter() -> bool:
	return true


## Called when the machine enters this state. `previous` is the name of the
## state it left, or empty when the machine starts.
func enter(_previous: StringName) -> void:
	pass


## Called when the machine leaves this state.
func exit() -> void:
	pass


## Called once each physics frame, before physics_update(), to read the
## buttons. If it changes the state, physics_update() waits for the new
## state's turn next frame.
func handle_input() -> void:
	pass


## Called once each physics frame: moves, counts down, and changes state
## when the world says so, such as on landing.
func physics_update(_delta: float) -> void:
	pass
```

`scripts/state_machine.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name StateMachine
extends Node
## Holds a set of states, its children, and knows which one is current. Its
## owner calls physics_update() each physics frame, and the machine passes
## the call on to the current state, and to no other.

## Emitted after every change of state, with the new state's name.
signal state_changed(state_name: StringName)

## The state the machine starts in.
@export var initial_state: State

## The current state.
var state: State


func _ready() -> void:
	for child in get_children():
		(child as State).machine = self
	# The states use their owner's nodes, which are ready only once the
	# owner is: the owner's _ready() runs after its children's.
	await owner.ready
	state = initial_state
	state.enter(&"")
	state_changed.emit(state.name)


## Runs the current state for one physics frame.
func physics_update(delta: float) -> void:
	if state == null:
		return
	var current := state
	current.handle_input()
	if state == current:
		current.physics_update(delta)


## Leaves the current state and enters the one named `target`, if that
## state is ready to be entered.
func transition_to(target: StringName) -> void:
	var next := get_node(NodePath(target)) as State
	if not next.can_enter():
		return
	var previous := state.name
	state.exit()
	state = next
	state.enter(previous)
	state_changed.emit(state.name)
```

`scripts/hero_states/dash.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## A short, fast, level rush. Hits can't hurt during it, and the next one
## waits for the Cooldown timer.

## How fast and how long a dash is, in pixels per second and seconds.
const DASH_SPEED := 240.0
const DASH_TIME := 0.18

var _time_left := 0.0

@onready var _cooldown: Timer = $Cooldown


# Not again until the cooldown is over.
func can_enter() -> bool:
	return _cooldown.is_stopped()


func enter(_previous: StringName) -> void:
	# The way the stick points, or else the way the hero faces.
	var stick := hero.direction()
	if stick != 0.0:
		hero.facing = 1 if stick > 0.0 else -1
	_time_left = DASH_TIME
	hero.velocity = Vector2(hero.facing * DASH_SPEED, 0.0)
	hero.invincible = maxf(hero.invincible, DASH_TIME)
	hero.animate(&"dash")


func exit() -> void:
	# The wait for the next dash starts when this one ends, and the hero
	# comes out of it at running speed.
	_cooldown.start()
	hero.velocity.x = clampf(hero.velocity.x, -Hero.SPEED, Hero.SPEED)


func physics_update(delta: float) -> void:
	# Straight and fast: no gravity and no steering.
	hero.velocity.y = 0.0
	_time_left -= delta
	if _time_left <= 0.0:
		finish()
```

`scripts/hero_states/stun.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## Seeing stars after a heavy hit. Pressing jump or attack shakes them off
## sooner, and nothing else works until they are gone: this state reads no
## other button.

## How long a stun lasts, and how much of it each press shakes off, in
## seconds.
const STUN_TIME := 1.2
const SHAKE := 0.15
const STUN_SOUND := preload("res://assets/audio/sfx_stun.wav")

## The stars that circle the hero's head.
@export var stars: AnimatedSprite2D

var _dazed := 0.0


func enter(_previous: StringName) -> void:
	_dazed = STUN_TIME
	hero.velocity.x = 0.0
	stars.show()
	stars.play(&"stars")
	hero.animate(&"stun")
	hero.play_sound(STUN_SOUND)


func exit() -> void:
	stars.hide()


func handle_input() -> void:
	if Input.is_action_just_pressed(&"jump") or Input.is_action_just_pressed(&"attack"):
		_dazed -= SHAKE


func physics_update(delta: float) -> void:
	hero.slow_down(delta)
	hero.fall(delta)
	_dazed -= delta
	if _dazed <= 0.0:
		finish()
```

`scripts/hero_states/idle.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## Standing on the ground.


func enter(_previous: StringName) -> void:
	hero.animate(&"idle")


func handle_input() -> void:
	if Input.is_action_just_pressed(&"jump"):
		machine.transition_to(&"Jump")
	elif Input.is_action_just_pressed(&"attack"):
		machine.transition_to(&"Attack")
	elif Input.is_action_just_pressed(&"dash"):
		machine.transition_to(&"Dash")


func physics_update(delta: float) -> void:
	hero.slow_down(delta)
	if not hero.is_on_floor():
		machine.transition_to(&"Fall")
	elif hero.direction() != 0.0:
		machine.transition_to(&"Run")
```

`scripts/hero_states/run.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## Running on the ground.


func enter(_previous: StringName) -> void:
	hero.animate(&"run")


func handle_input() -> void:
	if Input.is_action_just_pressed(&"jump"):
		machine.transition_to(&"Jump")
	elif Input.is_action_just_pressed(&"attack"):
		machine.transition_to(&"Attack")
	elif Input.is_action_just_pressed(&"dash"):
		machine.transition_to(&"Dash")


func physics_update(delta: float) -> void:
	hero.steer(delta)
	if not hero.is_on_floor():
		machine.transition_to(&"Fall")
	elif hero.direction() == 0.0:
		machine.transition_to(&"Idle")
```

`scripts/hero_states/jump.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## Rising. Together with gravity, the jump's speed gives a jump 52 pixels
## high: enough for a log three tiles up.

## The upward speed a jump starts with, in pixels per second.
const JUMP_SPEED := 270.0


func enter(_previous: StringName) -> void:
	hero.velocity.y = -JUMP_SPEED
	hero.animate(&"jump")


func handle_input() -> void:
	if Input.is_action_just_pressed(&"attack"):
		machine.transition_to(&"Attack")
	elif Input.is_action_just_pressed(&"dash"):
		machine.transition_to(&"Dash")


func physics_update(delta: float) -> void:
	hero.steer(delta)
	hero.fall(delta)
	# Letting go of jump early cuts the rise short.
	if not Input.is_action_pressed(&"jump"):
		hero.velocity.y = move_toward(hero.velocity.y, 0.0, Hero.GRAVITY * 2.0 * delta)
	if hero.velocity.y >= 0.0:
		machine.transition_to(&"Fall")
```

`scripts/hero_states/fall.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## Falling, after a jump or off a ledge, until the hero lands.

## How long after running off a ledge a jump still works, in seconds.
const COYOTE_TIME := 0.1
## How long before landing a press of jump is kept, in seconds.
const JUMP_BUFFER := 0.1

var _coyote := 0.0
var _jump_buffer := 0.0


func enter(previous: StringName) -> void:
	# Running off a ledge leaves a moment to jump; jumping doesn't.
	_coyote = COYOTE_TIME if previous == &"Idle" or previous == &"Run" else 0.0
	_jump_buffer = 0.0
	hero.animate(&"fall")


func handle_input() -> void:
	if Input.is_action_just_pressed(&"jump"):
		if _coyote > 0.0:
			machine.transition_to(&"Jump")
			return
		_jump_buffer = JUMP_BUFFER
	if Input.is_action_just_pressed(&"attack"):
		machine.transition_to(&"Attack")
	elif Input.is_action_just_pressed(&"dash"):
		machine.transition_to(&"Dash")


func physics_update(delta: float) -> void:
	hero.steer(delta)
	hero.fall(delta)
	_coyote -= delta
	_jump_buffer -= delta
	if not hero.is_on_floor():
		return
	if _jump_buffer > 0.0:
		machine.transition_to(&"Jump")
	else:
		finish()
```

`scripts/hero.gd`, where a heavy hit now goes to Stun:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hero
extends CharacterBody2D
## The hero: a body that a state machine drives. Each state is a child of
## Machine, with a script of its own. This script keeps what the states
## share: running, falling, facing, the doll's animations, sounds, and hits.

## Emitted once the hero has fallen and lain still: the game is lost.
@warning_ignore("unused_signal")
signal died

## The running speed, in pixels per second, and how fast the speed changes,
## in pixels per second each second.
const SPEED := 90.0
const ACCELERATION := 700.0
## The pull of gravity, in pixels per second each second, and the fastest
## the hero falls.
const GRAVITY := 700.0
const MAX_FALL := 360.0
const HURT_SOUND := preload("res://assets/audio/sfx_hurt.wav")

## The way the hero faces: 1 for right, -1 for left.
var facing := 1
## Which way the last hit knocks the hero: 1 for right, -1 for left.
var knock_direction := 1.0
## The time left in which hits can't hurt, in seconds. It isn't a state: it
## goes on while the hero runs and jumps.
var invincible := 0.0

@onready var _doll: Doll = $Doll
@onready var _animator: AnimationPlayer = $Animator
@onready var _label: Label = $StateLabel
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _sound: AudioStreamPlayer = $Sound
@onready var _machine: StateMachine = $Machine


func _ready() -> void:
	_hurtbox.hit.connect(_on_hurtbox_hit)
	_machine.state_changed.connect(_on_machine_state_changed)


func _process(_delta: float) -> void:
	if OS.is_debug_build() and Input.is_action_just_pressed(&"show_states"):
		_label.visible = not _label.visible
	# Blink while hits can't hurt.
	_doll.visible = invincible <= 0.0 or int(invincible * 20.0) % 2 == 0


func _physics_process(delta: float) -> void:
	invincible = maxf(invincible - delta, 0.0)
	# The current state sets the velocity; then the hero moves.
	_machine.physics_update(delta)
	move_and_slide()
	# The doll is drawn facing right; a negative X scale turns it round.
	_doll.scale.x = facing


## Plays one of the doll's animations.
func animate(animation_name: StringName) -> void:
	_animator.play(animation_name)


func play_sound(sound: AudioStream) -> void:
	_sound.stream = sound
	_sound.play()


## The stick or the keys: -1 for left, 1 for right, 0 for neither.
func direction() -> float:
	return Input.get_axis(&"move_left", &"move_right")


## Runs towards the way the stick points, and faces that way.
func steer(delta: float) -> void:
	var stick := direction()
	velocity.x = move_toward(velocity.x, stick * SPEED, ACCELERATION * delta)
	if stick != 0.0:
		facing = 1 if stick > 0.0 else -1


## Slows down to a stop, `share` times as fast as running speeds up.
func slow_down(delta: float, share := 1.0) -> void:
	velocity.x = move_toward(velocity.x, 0.0, ACCELERATION * share * delta)


## Gravity, up to the fastest fall.
func fall(delta: float) -> void:
	velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)


# Every hit comes through the hurtbox. The hero, not each state, decides
# what a hit does.
func _on_hurtbox_hit(damage: int, from: Vector2, heavy: bool) -> void:
	if _machine.state.name == &"Dead" or invincible > 0.0:
		return
	Game.set_health(Game.health() - damage)
	# Knocked away from where the hit came from.
	knock_direction = 1.0 if global_position.x >= from.x else -1.0
	if Game.health() == 0:
		_machine.transition_to(&"Dead")
	elif heavy:
		_machine.transition_to(&"Stun")
	else:
		_machine.transition_to(&"Hurt")


func _on_machine_state_changed(state_name: StringName) -> void:
	_label.text = String(state_name).to_upper()
```

**Why it works:**

- **The bug can't happen, because only the current state reads the
  buttons.** In step 12, the dash check sat above the `match` and ran in
  every state, so it had to list the states that can't dash, and STUN was
  missing from the list. Now each state reads its own buttons: Stun reads
  jump and attack, to shake the stars off, and nothing else. A state that
  doesn't ask for dash can't be left by a dash, with no list to keep up to
  date.
- **Compare the places each state touches.** Dash is one node, its timer
  and one file. Its way in is still a line in each state that may dash
  (Idle, Run, Jump, Fall), which is now a choice each state makes for
  itself; step 16 brings those four lines down to two. Stun is one node,
  one file, and its way in, the hero's hit function.
- **`can_enter()` keeps the cooldown on Dash.** The states that go to Dash
  don't need to know about the cooldown: they ask for Dash, and the
  machine asks Dash whether it is ready. While its timer runs, it says no,
  and the hero stays in the state it was in. The timer counts down in
  every state, because it is a node of its own, not code in Dash's
  `physics_update()`, which runs only while Dash is current.

**Screenshot:** ![The forest with the state shown: the hero rushes right through the air, level, leaning forward with the sword held back, under the word DASH](../../docs/img/06/step-14-game.png)

**Checkpoint:** press **F5**, choose **New Game > Slot 1**, and press
**F3**.

1. Press **L**: the hero dashes, blinking, and DASH shows. Press it again
   at once: nothing, until the cooldown ends. Jump, then dash: the hero
   flies level.
2. Stand next to the dummy until its heavy swing lands: STUN and the
   stars. Press **L** while the stars still show: nothing happens; the
   hero stays stunned. Press **J** or **Space** a few times and the stars
   go sooner.
3. Swing, and press **L** during the swing: nothing happens. Attack
   doesn't read dash either.

**If it goes wrong:**

- *Dash works once and never again.* The Cooldown timer isn't **One
  Shot**, so it starts again by itself each time it ends and never
  stops.
- *The Debugger says "Cannot call method 'show' on a null value." when the
  heavy swing lands.* Stun's **Stars** property is empty: assign the
  `Stars` node.

**Solution:** [solutions/step-14/](solutions/step-14/)

### Step 15: Rules for adding states safely

**Goal:** give the machine rules it checks for you. Each state lists the
states it may go to, and the machine refuses any other with a warning. A
state that ends by itself says how long it may last, and a watchdog
rescues it if it doesn't end. F3 shows the last eight states with their
times. Then keep a checklist for adding states.

**Nodes and settings:**

1. Replace `scripts/state.gd` and `scripts/state_machine.gd` with the code
   below. Every state now has three new properties in the Inspector:
   **Goes To**, **Time Limit** and **Fallback**.
2. **Each state's rules.** Open `hero.tscn` and fill them in for each state
   under `Machine`. For **Goes To**, click the array, set **Size**, and type
   each name exactly as the node is named:

   | State | Goes To | Time Limit | Fallback |
   | --- | --- | --- | --- |
   | Idle | Run, Jump, Fall, Attack, Dash | 0 | |
   | Run | Idle, Jump, Fall, Attack, Dash | 0 | |
   | Jump | Fall, Attack, Dash | 0.5 | Fall |
   | Fall | Jump, Idle, Run, Attack, Dash | 0 | |
   | Attack | Idle, Run, Fall | 0.5 | Idle |
   | Dash | Idle, Run, Fall | 0.3 | Idle |
   | Hurt | Idle, Run, Fall | 0.6 | Idle |
   | Stun | Idle, Run, Fall | 1.5 | Idle |
   | Dead | (none) | 0 | |

   A time limit is a little more than the time the state takes to end by
   itself: a rise lasts at most 0.39 seconds, a swing 0.35, a dash 0.18, a
   stagger 0.4, a stun 1.2. Idle, Run and Fall end when you press or land,
   and Dead never ends, so they have none.

   ![Attack selected in the hero's scene: the Inspector shows Goes To unfolded with Idle, Run and Fall, Time Limit 0.5 and Fallback Idle, each boxed](../../docs/img/06/step-15.png)
3. **States open to all.** Select `Machine` and set **From Anywhere** to
   Hurt, Stun and Dead: a hit can come in any state.

   ![Machine selected: the Inspector shows From Anywhere unfolded with Hurt, Stun and Dead, boxed](../../docs/img/06/step-15-machine.png)
4. **The overlay.** Make a new scene with a **CanvasLayer** root named
   `StateOverlay`: **Layer** 5, and untick **Visible**. Give it an
   **HBoxContainer** child named `Columns`, which will hold one column of
   text per machine:
   - set **Layout > Anchors Preset** to **Top Right**, then **Layout >
     Transform > Position** to (316, 4), 4 pixels in from the corner. The
     Top Right preset also makes it grow to the left, so each new column
     pushes the others left instead of running off the screen;
   - **Theme** `assets/ui/ui_kit.tres`, and **Theme Overrides >
     Constants > Separation** 10.

   Attach `res://scripts/state_overlay.gd` to the root and save the scene
   as `res://scenes/state_overlay.tscn`. The script makes the columns,
   and like the label it answers F3 only in a debug build.
5. Open `forest_1.tscn`, drag `scenes/state_overlay.tscn` onto `Level`,
   and move it above `PauseMenu`.

**Code:** `scripts/state.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name State
extends Node
## One state of a StateMachine: a child node of the machine, with a script
## of its own. The machine calls these functions on the current state only;
## each state overrides the ones it needs.

## The states this one may go to, by node name. The machine refuses a
## change to any other, with a warning.
@export var goes_to: Array[StringName] = []
## The longest this state may last, in seconds, or 0 for no limit. Set it a
## little above the time the state takes to end by itself, and the
## machine's watchdog catches a state that never ends.
@export var time_limit := 0.0
## Where the watchdog sends this state when it outstays its time limit.
@export var fallback: StringName

## The machine this state belongs to. The machine sets it.
var machine: StateMachine


## Asked before the machine enters this state. A state that isn't ready,
## such as a dash still cooling down, returns false, and the machine stays
## where it is.
func can_enter() -> bool:
	return true


## Called when the machine enters this state. `previous` is the name of the
## state it left, or empty when the machine starts.
func enter(_previous: StringName) -> void:
	pass


## Called when the machine leaves this state.
func exit() -> void:
	pass


## Called once each physics frame, before physics_update(), to read the
## buttons. If it changes the state, physics_update() waits for the new
## state's turn next frame.
func handle_input() -> void:
	pass


## Called once each physics frame: moves, counts down, and changes state
## when the world says so, such as on landing.
func physics_update(_delta: float) -> void:
	pass
```

`scripts/state_machine.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name StateMachine
extends Node
## Holds a set of states, its children, and knows which one is current. Its
## owner calls physics_update() each physics frame, and the machine passes
## the call on to the current state, and to no other.
##
## It also keeps the rules: a state may only go to the states on its list,
## a state that outstays its time limit is sent to its fallback, and the
## last few states are kept, with their times, for the F3 overlay.

## Emitted after every change of state, with the new state's name.
signal state_changed(state_name: StringName)

## How many states the history keeps, the current one included.
const HISTORY_SIZE := 8

## The state the machine starts in.
@export var initial_state: State
## States that any state may go to, on top of each state's own list: the
## hero can be hurt whatever it is doing.
@export var from_anywhere: Array[StringName] = []

## The current state.
var state: State
## How long the machine has been in the current state, in seconds.
var time_in_state := 0.0
## The last states, oldest first, each as {"name": ..., "time": seconds};
## the last one is the current state.
var history: Array[Dictionary] = []


func _ready() -> void:
	# The overlay finds every machine through this group, not a node path.
	add_to_group(&"state_machines")
	for child in get_children():
		(child as State).machine = self
	# The states use their owner's nodes, which are ready only once the
	# owner is: the owner's _ready() runs after its children's.
	await owner.ready
	_change(initial_state)


## A name for warnings and the overlay, such as "Hero Machine".
func title() -> String:
	return "%s %s" % [owner.name, name]


## Runs the current state for one physics frame.
func physics_update(delta: float) -> void:
	if state == null:
		return
	time_in_state += delta
	history[-1]["time"] = time_in_state
	# The watchdog. A state that outstays its limit is a bug: say so, and
	# send the state to its fallback, whatever its list says.
	if state.time_limit > 0.0 and time_in_state > state.time_limit:
		push_warning("%s: %s lasted over its limit of %.2f s; going to %s" % [
				title(), state.name, state.time_limit, state.fallback])
		_change(get_node(NodePath(state.fallback)) as State)
		return
	var current := state
	current.handle_input()
	if state == current:
		current.physics_update(delta)


## Leaves the current state and enters the one named `target`, if the
## current state may go there and `target` is ready to be entered.
func transition_to(target: StringName) -> void:
	if target not in state.goes_to and target not in from_anywhere:
		push_warning("%s: %s may not go to %s" % [title(), state.name, target])
		return
	var next := get_node(NodePath(target)) as State
	if next.can_enter():
		_change(next)


func _change(next: State) -> void:
	var previous := &""
	if state != null:
		previous = state.name
		state.exit()
	state = next
	time_in_state = 0.0
	history.append({"name": state.name, "time": 0.0})
	if history.size() > HISTORY_SIZE:
		history.pop_front()
	state.enter(previous)
	state_changed.emit(state.name)
```

`scripts/state_overlay.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends CanvasLayer
## A developer's view of the state machines in the level. F3 shows each
## machine's last eight states with how long each lasted, one column per
## machine; the last line, marked ">", is the state it is in now.

@onready var _columns: HBoxContainer = $Columns

# One label per machine, by the machine's instance ID, made the first time
# the machine is seen.
var _labels: Dictionary[int, Label] = {}


func _process(_delta: float) -> void:
	if OS.is_debug_build() and Input.is_action_just_pressed(&"show_states"):
		visible = not visible
	if not visible:
		return
	var seen: Array[int] = []
	for machine: StateMachine in get_tree().get_nodes_in_group(&"state_machines"):
		var id := machine.get_instance_id()
		seen.append(id)
		if not _labels.has(id):
			_labels[id] = _new_column()
		_labels[id].text = _describe(machine)
	# A machine that is gone, such as a beaten enemy's, loses its column.
	for id: int in _labels.keys():
		if id not in seen:
			_labels[id].queue_free()
			_labels.erase(id)


func _new_column() -> Label:
	var label := Label.new()
	label.add_theme_color_override(&"font_shadow_color", Color.BLACK)
	# Each column starts at the top, however short it is.
	label.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_columns.add_child(label)
	return label


func _describe(machine: StateMachine) -> String:
	var lines: PackedStringArray = [machine.title()]
	for i in machine.history.size():
		var entry := machine.history[i]
		var mark := ">" if i == machine.history.size() - 1 else " "
		lines.append("%s %s %.2f" % [mark, entry["name"], entry["time"]])
	return "\n".join(lines)
```

**Why it works:**

- **A refused change is loud, not silent.** `transition_to()` checks the
  current state's list, and the machine's From Anywhere list, before it
  does anything. A change nobody planned, such as Attack to Jump, doesn't
  happen: the hero stays in Attack, and the Debugger shows a warning that
  names both states, so the mistake is found the first time it happens.
  `push_warning()` writes to the Debugger's **Errors** tab without
  stopping the game.
- **The watchdog is a safety net.** A state that should end by itself and
  doesn't, because of a bug in its code, would leave the hero stuck for
  good. The machine counts how long each state lasts; past the limit, it
  warns and goes to the fallback, whatever the list says. The game goes
  on, and the warning tells you which state to fix.
- **The overlay finds machines through a group, not a path.** Every
  machine joins the group `state_machines` when it is ready, and the
  overlay asks the tree for that group and gives each machine a column of
  its own. It works in any level, and in step 17, when the hero gets a
  second machine, it shows both without a change.

**A checklist for adding a state** (you will use it in step 20):

1. Add a **Node** under `Machine`, named as you will call it in code, with
   a script that inherits `HeroState`.
2. Fill in its **Goes To**, and add its name to the **Goes To** of every
   state that may go to it. Hits are on **From Anywhere**.
3. If it ends by itself, set **Time Limit** a little above that time, and
   a **Fallback** from its own list.
4. Read the buttons it reacts to in `handle_input()`, and no others.
5. Undo in `exit()` whatever `enter()` changed outside the state: a
   hitbox switched on, a node shown, a speed raised.
6. Play it with **F3** on, and read the history: every change in and out
   should be one you expect, with no warnings in the Debugger.

**Screenshot:** ![The forest with F3 on: IDLE over the hero, and at the top right "Hero Machine" with the last eight states and their times in seconds: Idle, Run, Jump, Attack, Run, Idle, Dash, and the current state, "> Idle", last](../../docs/img/06/step-15-game.png)

**Checkpoint:** press **F5**, choose **New Game > Slot 1**, and press
**F3**. The history at the top right fills as you play: run, jump, swing
and dash, and each line shows how long the state lasted; the last one,
marked **>**, counts up. Nothing appears in the Debugger's **Errors** tab.

Now break a rule on purpose. Open `hero_states/attack.gd` and change the
last line of `physics_update()` from `finish()` to `pass`, so the swing
never ends. Run the game and swing: the hero freezes in the swing for half
a second, then goes back to Idle, and the **Errors** tab says "Hero
Machine: Attack lasted over its limit of 0.50 s; going to Idle". Put
`finish()` back.

**If it goes wrong:**

- *Every jump warns "Idle may not go to Jump".* A name is missing from a
  **Goes To** list, or is typed differently: the names must match the
  node names exactly, capitals included.
- *"Node not found: "Idel"" when a state runs over its limit.* That
  state's **Fallback** is misspelled.

**Solution:** [solutions/step-15/](solutions/step-15/)

### Step 16: Parent states: Grounded and Airborne

**Goal:** stop repeating code across states. Idle and Run move under a
`Grounded` parent state that handles what they share: jump, attack, dash,
and falling off a ledge. Jump and Fall move under `Airborne`: steering,
gravity, attack, dash and landing. Each child keeps only what is its own,
and uses its parent's rules as well as its own.

**Nodes and settings:**

1. Open `hero.tscn`. Add two **Node** children of `Machine` named
   `Grounded` and `Airborne`, each with a new script in
   `scripts/hero_states/` (`grounded.gd`, `airborne.gd`) inheriting
   `HeroState`.
2. Drag `Idle` and `Run` onto `Grounded`, and `Jump` and `Fall` onto
   `Airborne`, so they become their children.
3. Select `Machine`: **Initial State** still points at `Idle`, which now
   lives at `Grounded/Idle`. If it shows empty, assign `Idle` again.
4. **The rules move up.** Set each **Goes To** to what is the state's own:

   | State | Goes To |
   | --- | --- |
   | Grounded | Jump, Fall, Attack, Dash |
   | Idle | Run |
   | Run | Idle |
   | Airborne | Attack, Dash, Idle, Run |
   | Jump | Fall |
   | Fall | Jump |

   Jump keeps its **Time Limit** of 0.5 and **Fallback** Fall. The others
   are unchanged.

   ![The hero's scene: Grounded with Idle and Run under it, and Airborne with Jump and Fall, all boxed in the Scene dock under Machine; Grounded is selected and its Goes To shows Jump, Fall, Attack and Dash (boxed)](../../docs/img/06/step-16.png)

   ![Idle selected under Grounded: its Goes To holds only Run (boxed)](../../docs/img/06/step-16-idle.png)
5. Replace the scripts with the code below. Idle, Run, Jump and Fall get
   shorter: what moved into the parents is gone from them.

**Code:** `scripts/state.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name State
extends Node
## One state of a StateMachine: a child node of the machine, with a script
## of its own. The machine calls these functions on the current state only;
## each state overrides the ones it needs.
##
## A state can also be a parent state, with states as its children. Its
## handle_input() and physics_update() then run after the current child's,
## and its rules count for each child. The machine never enters a parent
## state itself, so a parent's enter() and exit() aren't called.

## The states this one may go to, by node name, on top of those its parent
## states may go to. The machine refuses a change to any other, with a
## warning.
@export var goes_to: Array[StringName] = []
## The longest this state may last, in seconds, or 0 for no limit of its
## own (its parent's then counts). Set it a little above the time the state
## takes to end by itself, and the machine's watchdog catches a state that
## never ends.
@export var time_limit := 0.0
## Where the watchdog sends this state when it outstays its time limit.
@export var fallback: StringName

## The machine this state belongs to. The machine sets it.
var machine: StateMachine


## Asked before the machine enters this state. A state that isn't ready,
## such as a dash still cooling down, returns false, and the machine stays
## where it is.
func can_enter() -> bool:
	return true


## Called when the machine enters this state. `previous` is the name of the
## state it left, or empty when the machine starts.
func enter(_previous: StringName) -> void:
	pass


## Called when the machine leaves this state.
func exit() -> void:
	pass


## Called once each physics frame, before physics_update(), to read the
## buttons. If it changes the state, physics_update() waits for the new
## state's turn next frame.
func handle_input() -> void:
	pass


## Called once each physics frame: moves, counts down, and changes state
## when the world says so, such as on landing.
func physics_update(_delta: float) -> void:
	pass
```

`scripts/state_machine.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name StateMachine
extends Node
## Holds a set of states, its children, and knows which one is current. Its
## owner calls physics_update() each physics frame, and the machine passes
## the call on to the current state, and to no other.
##
## A state can be the child of another, its parent state. The current state
## is always one without children of its own; its parents run after it,
## sharing what their children have in common, and lend it their rules.
##
## It also keeps the rules: a state may only go to the states on its list,
## a state that outstays its time limit is sent to its fallback, and the
## last few states are kept, with their times, for the F3 overlay.

## Emitted after every change of state, with the new state's name.
signal state_changed(state_name: StringName)

## How many states the history keeps, the current one included.
const HISTORY_SIZE := 8

## The state the machine starts in.
@export var initial_state: State
## States that any state may go to, on top of each state's own list: the
## hero can be hurt whatever it is doing.
@export var from_anywhere: Array[StringName] = []

## The current state.
var state: State
## How long the machine has been in the current state, in seconds.
var time_in_state := 0.0
## The last states, oldest first, each as {"name": ..., "time": seconds};
## the last one is the current state.
var history: Array[Dictionary] = []

# Every state below the machine, at any depth, by name.
var _states: Dictionary[StringName, State] = {}


func _ready() -> void:
	# The overlay finds every machine through this group, not a node path.
	add_to_group(&"state_machines")
	for child in get_children():
		_gather(child as State)
	# The states use their owner's nodes, which are ready only once the
	# owner is: the owner's _ready() runs after its children's.
	await owner.ready
	_change(initial_state)


## A name for warnings and the overlay, such as "Hero Machine".
func title() -> String:
	return "%s %s" % [owner.name, name]


## Runs the current state for one physics frame.
func physics_update(delta: float) -> void:
	if state == null:
		return
	time_in_state += delta
	history[-1]["time"] = time_in_state
	# The watchdog. A state that outstays its limit is a bug: say so, and
	# send the state to its fallback, whatever its list says. A state with
	# no limit of its own has its parent's.
	for layer in layers(state):
		if layer.time_limit > 0.0:
			if time_in_state > layer.time_limit:
				push_warning("%s: %s lasted over its limit of %.2f s; going to %s" % [
						title(), state.name, layer.time_limit, layer.fallback])
				_change(_states[layer.fallback])
				return
			break
	# The state has the first say, then its parents: once any of them
	# changes the state, the rest wait for next frame.
	var current := state
	for layer in layers(current):
		layer.handle_input()
		if state != current:
			return
	for layer in layers(current):
		layer.physics_update(delta)
		if state != current:
			return


## Leaves the current state and enters the one named `target`, if the
## current state or one of its parents may go there, and `target` is ready
## to be entered.
func transition_to(target: StringName) -> void:
	var allowed := target in from_anywhere
	for layer in layers(state):
		allowed = allowed or target in layer.goes_to
	if not allowed:
		push_warning("%s: %s may not go to %s" % [title(), state.name, target])
		return
	var next := _states[target]
	if next.can_enter():
		_change(next)


## A state and its parent states, the state first.
func layers(of: State) -> Array[State]:
	var chain: Array[State] = []
	var node: Node = of
	while node is State:
		chain.append(node as State)
		node = node.get_parent()
	return chain


func _gather(found: State) -> void:
	found.machine = self
	_states[found.name] = found
	# Its children, if it is a parent state. Other nodes below a state,
	# such as a timer, aren't states.
	for child in found.get_children():
		if child is State:
			_gather(child as State)


func _change(next: State) -> void:
	var previous := &""
	if state != null:
		previous = state.name
		state.exit()
	state = next
	time_in_state = 0.0
	history.append({"name": state.name, "time": 0.0})
	if history.size() > HISTORY_SIZE:
		history.pop_front()
	state.enter(previous)
	state_changed.emit(state.name)
```

`scripts/hero_states/grounded.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## A parent state: what Idle and Run share. On the ground, jump, attack and
## dash work, and running off a ledge falls.


func handle_input() -> void:
	if Input.is_action_just_pressed(&"jump"):
		machine.transition_to(&"Jump")
	elif Input.is_action_just_pressed(&"attack"):
		machine.transition_to(&"Attack")
	elif Input.is_action_just_pressed(&"dash"):
		machine.transition_to(&"Dash")


func physics_update(_delta: float) -> void:
	if not hero.is_on_floor():
		machine.transition_to(&"Fall")
```

`scripts/hero_states/idle.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## Standing on the ground. Its parent, Grounded, handles the buttons and
## falling off a ledge.


func enter(_previous: StringName) -> void:
	hero.animate(&"idle")


func physics_update(delta: float) -> void:
	hero.slow_down(delta)
	if hero.direction() != 0.0:
		machine.transition_to(&"Run")
```

`scripts/hero_states/run.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## Running on the ground. Its parent, Grounded, handles the buttons and
## falling off a ledge.


func enter(_previous: StringName) -> void:
	hero.animate(&"run")


func physics_update(delta: float) -> void:
	hero.steer(delta)
	if hero.direction() == 0.0:
		machine.transition_to(&"Idle")
```

`scripts/hero_states/airborne.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## A parent state: what Jump and Fall share. In the air, the hero steers and
## falls, attack and dash work, and touching the ground lands.


func handle_input() -> void:
	if Input.is_action_just_pressed(&"attack"):
		machine.transition_to(&"Attack")
	elif Input.is_action_just_pressed(&"dash"):
		machine.transition_to(&"Dash")


func physics_update(delta: float) -> void:
	hero.steer(delta)
	hero.fall(delta)
	if hero.is_on_floor():
		finish()
```

`scripts/hero_states/jump.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## Rising. Together with gravity, the jump's speed gives a jump 52 pixels
## high: enough for a log three tiles up. Its parent, Airborne, steers,
## pulls it down, and handles attack and dash.

## The upward speed a jump starts with, in pixels per second.
const JUMP_SPEED := 270.0


func enter(_previous: StringName) -> void:
	hero.velocity.y = -JUMP_SPEED
	hero.animate(&"jump")


func physics_update(delta: float) -> void:
	# Letting go of jump early cuts the rise short.
	if not Input.is_action_pressed(&"jump"):
		hero.velocity.y = move_toward(hero.velocity.y, 0.0, Hero.GRAVITY * 2.0 * delta)
	if hero.velocity.y >= 0.0:
		machine.transition_to(&"Fall")
```

`scripts/hero_states/fall.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## Falling, after a jump or off a ledge. It keeps what is its own, coyote
## time and the jump buffer; its parent, Airborne, steers, pulls it down,
## handles attack and dash, and lands.

## How long after running off a ledge a jump still works, in seconds.
const COYOTE_TIME := 0.1
## How long before landing a press of jump is kept, in seconds.
const JUMP_BUFFER := 0.1

var _coyote := 0.0
var _jump_buffer := 0.0


func enter(previous: StringName) -> void:
	# Running off a ledge leaves a moment to jump; jumping doesn't.
	_coyote = COYOTE_TIME if previous == &"Idle" or previous == &"Run" else 0.0
	_jump_buffer = 0.0
	hero.animate(&"fall")


func handle_input() -> void:
	if Input.is_action_just_pressed(&"jump"):
		if _coyote > 0.0:
			machine.transition_to(&"Jump")
		else:
			_jump_buffer = JUMP_BUFFER


func physics_update(delta: float) -> void:
	_coyote -= delta
	_jump_buffer -= delta
	# Landing with a jump pressed just before jumps again at once.
	if hero.is_on_floor() and _jump_buffer > 0.0:
		machine.transition_to(&"Jump")
```

**Why it works:**

- **The current state is always a child; its parents run after it.**
  `layers()` gives the state and the parent states above it. The machine
  calls `handle_input()` on each in turn, the child first, then
  `physics_update()` the same way, and stops as soon as one changes the
  state. The child has the first say, so Fall's jump buffer wins over
  Airborne's plain landing; whatever the child leaves alone, the parent
  handles once for all its children.
- **Rules are inherited the same way.** A change is allowed if the state
  or any parent lists it, so Idle needs only Run on its own list: it may
  dash because Grounded may. A child with no time limit of its own uses
  its parent's.
- **States are found by name at any depth.** `_gather()` walks down
  through the parents when the machine is ready, so
  `transition_to(&"Idle")` still works with Idle under Grounded, and no
  state's code changed for the move.
- **The dash's four lines are now two.** Grounded and Airborne each read
  dash once for their children. A new ground state, such as Guard in step
  20, gets jump, attack, dash and falling for free by being put under
  Grounded.

**Screenshot:** ![The forest with F3 on: the hero has just run off the edge of the bank and drops beside it, under the word FALL; the history at the top right ends with Run 0.58 and the current "> Fall"](../../docs/img/06/step-16-game.png)

**Checkpoint:** press **F5**, choose **New Game > Slot 1**, and press
**F3**. Everything plays as in step 15: run, jump, a short hop, a swing in
the air, a dash, coyote time off the bank's edge, the jump buffer. The
history shows only the states the hero is really in, Idle, Run, Jump and
Fall, never Grounded or Airborne, and the Debugger's **Errors** tab stays
empty.

**If it goes wrong:**

- *Jump does nothing, or the Debugger warns "Hero Machine: Idle may not go
  to Jump".* Idle or Run isn't under `Grounded`, so nothing reads jump for
  it; or Grounded's **Goes To** misses Jump. Check the Scene dock's
  indentation first.
- *The hero floats up, or hangs in the air, after a jump.* Jump or Fall
  isn't under `Airborne`, so nothing applies gravity to it: Airborne does
  that for both.

**Solution:** [solutions/step-16/](solutions/step-16/)

### Step 17: Two machines at once: invincibility

**Goal:** move "hits can't hurt" out of the hero's states into a second,
small machine with two states, Vulnerable and Invincible, that runs beside
the first. Hurt asks it for 0.8 seconds, Dash for 0.18, and a fall into the
pit, which now brings the hero back to the start a heart lighter, for 1.5.

**Nodes and settings:**

1. Open `hero.tscn`. Add a **Node** child of `Hero` named `Invincibility`
   and attach `scripts/state_machine.gd`: the same script as `Machine`.
2. Give it two **Node** children:
   - `Vulnerable`, with `scripts/state.gd` itself: hits hurt, and there is
     nothing to do, so the plain `State` script is all it needs. **Goes
     To**: Invincible.
   - `Invincible`, with a new script `scripts/hero_states/invincible.gd`
     inheriting `State`: it blinks the doll and counts down, and needs
     nothing else of the hero's. **Goes To**: Vulnerable; **Time Limit** 2;
     **Fallback** Vulnerable. Once its script is in, assign `Doll` to its
     **Doll** property.
3. Select `Invincibility` and set **Initial State** to `Vulnerable`.

   ![The hero's scene with Doll, Hurtbox and Machine folded: Invincibility, Vulnerable and Invincible are boxed in the Scene dock; Invincible is selected, and the Inspector shows Doll set to Doll, Goes To with Vulnerable, Time Limit 2.0 and Fallback Vulnerable, each boxed](../../docs/img/06/step-17.png)
4. Replace `scripts/hero.gd`, `scripts/hero_states/hurt.gd`,
   `scripts/hero_states/dash.gd` and `scripts/level.gd` with the code
   below.

**Code:** `scripts/hero_states/invincible.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name InvincibleState
extends State
## A state of the hero's second machine: hits can't hurt, and the doll
## blinks, for as long as was asked. A longer ask while invincible makes it
## last longer; a shorter one changes nothing. It needs nothing of the
## hero's but the doll, so it is a plain State.

## The doll that blinks.
@export var doll: CanvasItem

## The time left, in seconds.
var time_left := 0.0


## Asks for `seconds` in which hits can't hurt.
func ask(seconds: float) -> void:
	time_left = maxf(time_left, seconds)
	if machine.state != self:
		machine.transition_to(name)


func exit() -> void:
	time_left = 0.0
	doll.visible = true


func physics_update(delta: float) -> void:
	time_left -= delta
	# On and off, ten times a second.
	doll.visible = int(time_left * 20.0) % 2 == 0
	if time_left <= 0.0:
		machine.transition_to(&"Vulnerable")
```

`scripts/hero.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hero
extends CharacterBody2D
## The hero: a body that two state machines drive. Machine says what the
## hero is doing, one state at a time; Invincibility, beside it, says only
## whether hits can hurt. This script keeps what the states share: running,
## falling, facing, the doll's animations, sounds, and hits.

## Emitted once the hero has fallen and lain still: the game is lost.
@warning_ignore("unused_signal")
signal died

## The running speed, in pixels per second, and how fast the speed changes,
## in pixels per second each second.
const SPEED := 90.0
const ACCELERATION := 700.0
## The pull of gravity, in pixels per second each second, and the fastest
## the hero falls.
const GRAVITY := 700.0
const MAX_FALL := 360.0
## How long hits can't hurt after coming back from a fall, in seconds.
const RESPAWN_INVINCIBLE_TIME := 1.5
const HURT_SOUND := preload("res://assets/audio/sfx_hurt.wav")

## The way the hero faces: 1 for right, -1 for left.
var facing := 1
## Which way the last hit knocks the hero: 1 for right, -1 for left.
var knock_direction := 1.0

@onready var _doll: Doll = $Doll
@onready var _animator: AnimationPlayer = $Animator
@onready var _label: Label = $StateLabel
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _sound: AudioStreamPlayer = $Sound
@onready var _machine: StateMachine = $Machine
@onready var _invincibility: StateMachine = $Invincibility
@onready var _invincible: InvincibleState = $Invincibility/Invincible


func _ready() -> void:
	_hurtbox.hit.connect(_on_hurtbox_hit)
	_machine.state_changed.connect(_on_machine_state_changed)


func _process(_delta: float) -> void:
	if OS.is_debug_build() and Input.is_action_just_pressed(&"show_states"):
		_label.visible = not _label.visible


func _physics_process(delta: float) -> void:
	# Each machine runs its current state; then the hero moves.
	_machine.physics_update(delta)
	_invincibility.physics_update(delta)
	move_and_slide()
	# The doll is drawn facing right; a negative X scale turns it round.
	_doll.scale.x = facing


## Asks for `seconds` in which hits can't hurt; a longer time than what is
## left makes it last longer.
func make_invincible(seconds: float) -> void:
	_invincible.ask(seconds)


func is_invincible() -> bool:
	return _invincibility.state == _invincible


## Brings the hero back to `at` after a fall out of the forest: a heart
## lighter, with a moment in which hits can't hurt.
func respawn(at: Vector2) -> void:
	if _machine.state.name == &"Dead":
		return
	position = at
	velocity = Vector2.ZERO
	Game.set_health(Game.health() - 1)
	if Game.health() == 0:
		_machine.transition_to(&"Dead")
	else:
		make_invincible(RESPAWN_INVINCIBLE_TIME)


## Plays one of the doll's animations.
func animate(animation_name: StringName) -> void:
	_animator.play(animation_name)


func play_sound(sound: AudioStream) -> void:
	_sound.stream = sound
	_sound.play()


## The stick or the keys: -1 for left, 1 for right, 0 for neither.
func direction() -> float:
	return Input.get_axis(&"move_left", &"move_right")


## Runs towards the way the stick points, and faces that way.
func steer(delta: float) -> void:
	var stick := direction()
	velocity.x = move_toward(velocity.x, stick * SPEED, ACCELERATION * delta)
	if stick != 0.0:
		facing = 1 if stick > 0.0 else -1


## Slows down to a stop, `share` times as fast as running speeds up.
func slow_down(delta: float, share := 1.0) -> void:
	velocity.x = move_toward(velocity.x, 0.0, ACCELERATION * share * delta)


## Gravity, up to the fastest fall.
func fall(delta: float) -> void:
	velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)


# Every hit comes through the hurtbox. The hero, not each state, decides
# what a hit does.
func _on_hurtbox_hit(damage: int, from: Vector2, heavy: bool) -> void:
	if _machine.state.name == &"Dead" or is_invincible():
		return
	Game.set_health(Game.health() - damage)
	# Knocked away from where the hit came from.
	knock_direction = 1.0 if global_position.x >= from.x else -1.0
	if Game.health() == 0:
		_machine.transition_to(&"Dead")
	elif heavy:
		_machine.transition_to(&"Stun")
	else:
		_machine.transition_to(&"Hurt")


func _on_machine_state_changed(state_name: StringName) -> void:
	_label.text = String(state_name).to_upper()
```

`scripts/hero_states/hurt.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## Knocked back by a hit, away from where it came from.

## How hard a hit knocks the hero back and up, in pixels per second.
const KNOCKBACK := Vector2(110.0, 150.0)
## How long a hit staggers the hero, and how long after a hit no other hit
## can hurt them, in seconds.
const HURT_TIME := 0.4
const INVINCIBLE_TIME := 0.8

var _stagger := 0.0


func enter(_previous: StringName) -> void:
	_stagger = HURT_TIME
	hero.make_invincible(INVINCIBLE_TIME)
	hero.velocity = Vector2(hero.knock_direction * KNOCKBACK.x, -KNOCKBACK.y)
	hero.animate(&"hurt")
	hero.play_sound(Hero.HURT_SOUND)


func physics_update(delta: float) -> void:
	hero.slow_down(delta, 0.5)
	hero.fall(delta)
	_stagger -= delta
	if _stagger <= 0.0:
		finish()
```

`scripts/hero_states/dash.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## A short, fast, level rush. Hits can't hurt during it, and the next one
## waits for the Cooldown timer.

## How fast and how long a dash is, in pixels per second and seconds.
const DASH_SPEED := 240.0
const DASH_TIME := 0.18

var _time_left := 0.0

@onready var _cooldown: Timer = $Cooldown


# Not again until the cooldown is over.
func can_enter() -> bool:
	return _cooldown.is_stopped()


func enter(_previous: StringName) -> void:
	# The way the stick points, or else the way the hero faces.
	var stick := hero.direction()
	if stick != 0.0:
		hero.facing = 1 if stick > 0.0 else -1
	_time_left = DASH_TIME
	hero.velocity = Vector2(hero.facing * DASH_SPEED, 0.0)
	hero.make_invincible(DASH_TIME)
	hero.animate(&"dash")


func exit() -> void:
	# The wait for the next dash starts when this one ends, and the hero
	# comes out of it at running speed.
	_cooldown.start()
	hero.velocity.x = clampf(hero.velocity.x, -Hero.SPEED, Hero.SPEED)


func physics_update(delta: float) -> void:
	# Straight and fast: no gravity and no steering.
	hero.velocity.y = 0.0
	_time_left -= delta
	if _time_left <= 0.0:
		finish()
```

`scripts/level.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## A level of the forest. It says which save slot it plays in and how far
## that save has got, brings the hero back after a fall into a pit, and
## shows the lose screen when the hero is beaten.

## Below this, the hero has fallen out of the forest, in pixels.
const FALL_OUT_Y := 208.0

# Where the hero comes back after a fall: where they started.
var _start := Vector2.ZERO

@onready var _hero: Hero = $Hero
@onready var _end_screen: EndScreen = $EndScreen


func _ready() -> void:
	print("State Machine Hero ready: slot %d, level %d, checkpoint %d, %d of %d hearts" % [
			Saves.slot, Game.level(), Game.checkpoint(), Game.health(), Game.MAX_HEALTH])
	_start = _hero.position
	_hero.died.connect(_on_hero_died)
	_end_screen.next_pressed.connect(_on_end_screen_next_pressed)


func _physics_process(_delta: float) -> void:
	if _hero.position.y > FALL_OUT_Y:
		_hero.respawn(_start)


func _on_hero_died() -> void:
	_end_screen.open("Beaten", "The forest wins this time.", "Retry")


# Retry: the level again, with full health.
func _on_end_screen_next_pressed() -> void:
	Game.set_health(Game.MAX_HEALTH)
	get_tree().reload_current_scene()
```

**Why it works:**

- **Two questions, two machines.** "What is the hero doing?" has nine
  answers; "can hits hurt?" has two, and the answers mix freely: running
  and invincible, falling and invincible, and so on. In one machine, every
  state would need an invincible twin, Idle and InvincibleIdle, Run and
  InvincibleRun: eighteen states, and every new one adds two. Two machines
  side by side need nine plus two.
- **The machines talk through one call.** Hurt and Dash don't know how
  invincibility works; they ask for time with `hero.make_invincible()`,
  and the Invincible state keeps the longest time asked for. The hero's
  hit function asks the second machine only one thing, whether it is in
  Invincible.
- **The same `StateMachine` script runs both.** Nothing in it is about the
  hero's states, so `Invincibility` uses it as it is, with its own rules,
  time limit and history. Press **F3**: the overlay shows both machines,
  each in its own column.
- **The ask changes the state at once.** `ask()` moves the machine to
  Invincible immediately, not at its next physics frame, so a second hit
  in the same frame, from a second hitbox, already finds the hero
  invincible.

**Screenshot:** ![The forest with F3 on: the dummy has just hit the hero, who is knocked back in the hurt pose; the top right shows two columns, Hero Machine ending in "> Hurt 0.25" and Hero Invincibility with Vulnerable 1.65 and "> Invincible 0.25"](../../docs/img/06/step-17-game.png)

**Checkpoint:** press **F5**, choose **New Game > Slot 1**, and press
**F3**: two columns of history now, Hero Machine and Hero Invincibility.

1. Let the dummy hit you: Hurt in the first column and Invincible in the
   second; the hero blinks, and after 0.8 seconds the second column goes
   back to Vulnerable while the first carries on with Idle or Run.
2. Dash: Invincible for 0.18 seconds, and the hero blinks through the dash.
3. Walk into the pit: the hero drops out of sight, comes back at the start
   with one heart less, and blinks for a second and a half.

**If it goes wrong:**

- *The hero never blinks and hits always hurt.* `hero.gd` doesn't call
  `_invincibility.physics_update(delta)`, or Hurt still sets a variable
  instead of calling `hero.make_invincible()`.
- *The hero stays hidden after blinking.* `invincible.gd`'s `exit()` must
  set `doll.visible = true`: the blink can end on an "off".
- *"Hero Invincibility: Invincible may not go to Invincible".* `ask()`
  must check `machine.state != self` before it changes the state: a
  second ask while invincible only extends the time.

**Solution:** [solutions/step-17/](solutions/step-17/)

### Step 18: The AnimationTree follows the states

**Goal:** let an AnimationTree show the hero's animations: each state names
its animation, the hero sends the tree there, and the tree plays a landing
crouch on the way from falling to standing.

Game 05 built an AnimationTree state machine for its runner in its step 17;
look back there if the AnimationTree panel is new to you. The difference
here: the code's machine decides what the hero does, and the tree's
machine only decides how that looks.

**Nodes and settings:**

1. Open `hero.tscn`. Add an **AnimationTree** child of `Hero` named `Tree`,
   below `Animator`. Set **Tree Root** to a new
   **AnimationNodeStateMachine**, **Anim Player** to `Animator`, and
   **Callback Mode > Process** to **Physics**, so the tree runs in the same
   physics frames as the states. Leave **Active** on.
2. The **AnimationTree** panel opens at the bottom. Right-click the graph
   and choose **Add Animation** for each of `idle`, `run`, `jump`, `fall`,
   `land`, `attack`, `hurt`, `dash`, `stun` and `dead`, and lay them out in
   three rows as in the screenshot, with `land` under `idle` and `fall`
   beside it. With the **Connect** tool, draw three transitions:

   | From | To | Switch Mode | Advance Mode |
   | --- | --- | --- | --- |
   | Start | `idle` | Immediate | Auto |
   | `fall` | `land` | Immediate | Enabled |
   | `land` | `idle` | At End | Auto |

   Leave every **Xfade Time** at 0: pixel frames can't be blended. The
   other seven animations need no transitions at all.

   ![The hero's scene with Tree selected and boxed in the Scene dock; the Inspector boxes Tree Root, an AnimationNodeStateMachine, Anim Player set to Animator, and Callback Mode Process set to Physics. The AnimationTree panel shows Start leading to idle, fall leading to land and land leading up to idle, with run, jump, attack, hurt, stun, dash and dead standing on their own](../../docs/img/06/step-18.png)
3. Replace `scripts/hero_state.gd` and `scripts/hero.gd` with the code
   below. Every hero state now has two more properties, **Animation** and
   **Cuts In**.
4. Set them on the states under `Machine`. Grounded and Airborne are never
   current, so leave theirs empty.

   | State | Animation | Cuts In |
   | --- | --- | --- |
   | Idle | `idle` | off |
   | Run | `run` | off |
   | Jump | `jump` | off |
   | Fall | `fall` | off |
   | Attack | `attack` | off |
   | Hurt | `hurt` | on |
   | Dead | `dead` | on |
   | Dash | `dash` | off |
   | Stun | `stun` | on |

   ![The hero's scene with Doll and Hurtbox folded; Hurt is selected and boxed under Machine, and the Inspector's HeroState section boxes Animation set to hurt and Cuts In switched on](../../docs/img/06/step-18-hurt.png)
5. The states no longer play animations themselves. Replace
   `scripts/hero_states/idle.gd` and `scripts/hero_states/run.gd` with the
   code below: their `enter()` is gone. In each of these, delete the one
   line in `enter()` that plays an animation, and change nothing else:

   | Script | Delete |
   | --- | --- |
   | `jump.gd` | `hero.animate(&"jump")` |
   | `fall.gd` | `hero.animate(&"fall")` |
   | `attack.gd` | `hero.animate(&"attack")` |
   | `hurt.gd` | `hero.animate(&"hurt")` |
   | `dead.gd` | `hero.animate(&"dead")` |
   | `dash.gd` | `hero.animate(&"dash")` |
   | `stun.gd` | `hero.animate(&"stun")` |

   [solutions/step-18/](solutions/step-18/) has each of them in full.

**Code:** `scripts/hero_state.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name HeroState
extends State
## A state of the hero. It reaches the hero, the root of its scene, as
## `hero`, and names the animation the hero shows while it is current.

## The animation the hero's AnimationTree shows in this state: the name of
## a node in the tree. Parent states are never current, so they leave it
## empty.
@export var animation: StringName
## On: the animation starts at once, from its first frame, even when it is
## already playing. Off: the tree travels to it along its transitions, so a
## landing crouch plays before idle. Hurt, Stun and Dead cut in.
@export var cuts_in := false

@onready var hero := owner as Hero


## Ends a state that ends by itself: falling in the air, and on the ground
## running or standing, as the stick says.
func finish() -> void:
	if not hero.is_on_floor():
		machine.transition_to(&"Fall")
	elif hero.direction() != 0.0:
		machine.transition_to(&"Run")
	else:
		machine.transition_to(&"Idle")
```

`scripts/hero.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hero
extends CharacterBody2D
## The hero: a body that two state machines drive. Machine says what the
## hero is doing, one state at a time; Invincibility, beside it, says only
## whether hits can hurt. This script keeps what the states share: running,
## falling, facing, sounds and hits, and it shows each state's animation.

## Emitted once the hero has fallen and lain still: the game is lost.
@warning_ignore("unused_signal")
signal died

## The running speed, in pixels per second, and how fast the speed changes,
## in pixels per second each second.
const SPEED := 90.0
const ACCELERATION := 700.0
## The pull of gravity, in pixels per second each second, and the fastest
## the hero falls.
const GRAVITY := 700.0
const MAX_FALL := 360.0
## How long hits can't hurt after coming back from a fall, in seconds.
const RESPAWN_INVINCIBLE_TIME := 1.5
const HURT_SOUND := preload("res://assets/audio/sfx_hurt.wav")

## The way the hero faces: 1 for right, -1 for left.
var facing := 1
## Which way the last hit knocks the hero: 1 for right, -1 for left.
var knock_direction := 1.0

@onready var _doll: Doll = $Doll
# The AnimationTree's state machine: what it plays, and where it is going.
@onready var _playback := $Tree.get(&"parameters/playback") as AnimationNodeStateMachinePlayback
@onready var _label: Label = $StateLabel
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _sound: AudioStreamPlayer = $Sound
@onready var _machine: StateMachine = $Machine
@onready var _invincibility: StateMachine = $Invincibility
@onready var _invincible: InvincibleState = $Invincibility/Invincible


func _ready() -> void:
	_hurtbox.hit.connect(_on_hurtbox_hit)
	_machine.state_changed.connect(_on_machine_state_changed)


func _process(_delta: float) -> void:
	if OS.is_debug_build() and Input.is_action_just_pressed(&"show_states"):
		_label.visible = not _label.visible


func _physics_process(delta: float) -> void:
	# Each machine runs its current state; then the hero moves.
	_machine.physics_update(delta)
	_invincibility.physics_update(delta)
	move_and_slide()
	# The doll is drawn facing right; a negative X scale turns it round.
	_doll.scale.x = facing


## Asks for `seconds` in which hits can't hurt; a longer time than what is
## left makes it last longer.
func make_invincible(seconds: float) -> void:
	_invincible.ask(seconds)


func is_invincible() -> bool:
	return _invincibility.state == _invincible


## Brings the hero back to `at` after a fall out of the forest: a heart
## lighter, with a moment in which hits can't hurt.
func respawn(at: Vector2) -> void:
	if _machine.state.name == &"Dead":
		return
	position = at
	velocity = Vector2.ZERO
	Game.set_health(Game.health() - 1)
	if Game.health() == 0:
		_machine.transition_to(&"Dead")
	else:
		make_invincible(RESPAWN_INVINCIBLE_TIME)


func play_sound(sound: AudioStream) -> void:
	_sound.stream = sound
	_sound.play()


## The stick or the keys: -1 for left, 1 for right, 0 for neither.
func direction() -> float:
	return Input.get_axis(&"move_left", &"move_right")


## Runs towards the way the stick points, and faces that way.
func steer(delta: float) -> void:
	var stick := direction()
	velocity.x = move_toward(velocity.x, stick * SPEED, ACCELERATION * delta)
	if stick != 0.0:
		facing = 1 if stick > 0.0 else -1


## Slows down to a stop, `share` times as fast as running speeds up.
func slow_down(delta: float, share := 1.0) -> void:
	velocity.x = move_toward(velocity.x, 0.0, ACCELERATION * share * delta)


## Gravity, up to the fastest fall.
func fall(delta: float) -> void:
	velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)


# Every hit comes through the hurtbox. The hero, not each state, decides
# what a hit does.
func _on_hurtbox_hit(damage: int, from: Vector2, heavy: bool) -> void:
	if _machine.state.name == &"Dead" or is_invincible():
		return
	Game.set_health(Game.health() - damage)
	# Knocked away from where the hit came from.
	knock_direction = 1.0 if global_position.x >= from.x else -1.0
	if Game.health() == 0:
		_machine.transition_to(&"Dead")
	elif heavy:
		_machine.transition_to(&"Stun")
	else:
		_machine.transition_to(&"Hurt")


# The code decides and the tree only shows: each state names its animation,
# and the hero sends the tree there.
func _on_machine_state_changed(state_name: StringName) -> void:
	_label.text = String(state_name).to_upper()
	var state := _machine.state as HeroState
	if state.cuts_in:
		_playback.start(state.animation)
	else:
		_playback.travel(state.animation)
```

`scripts/hero_states/idle.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## Standing on the ground. Its parent, Grounded, handles the buttons and
## falling off a ledge.


func physics_update(delta: float) -> void:
	hero.slow_down(delta)
	if hero.direction() != 0.0:
		machine.transition_to(&"Run")
```

`scripts/hero_states/run.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## Running on the ground. Its parent, Grounded, handles the buttons and
## falling off a ledge.


func physics_update(delta: float) -> void:
	hero.steer(delta)
	if hero.direction() == 0.0:
		machine.transition_to(&"Idle")
```

**Why it works:**

- **The code decides; the tree only shows.** Every change of state goes
  through the machine, which emits `state_changed`, and the hero's one
  handler sends the tree to the new state's animation. No state plays an
  animation itself any more, so the picture can't disagree with the
  state, and a new state needs only its **Animation** set.
- **`travel()` walks the drawn transitions.** From `fall`, the only way to
  `idle` goes through `land`, so the tree plays the crouch first, and the
  **At End** transition waits for its last frame. A node with no way to
  it, such as `run` or `jump`, is jumped to at once, so landing on the run,
  or jumping out of the crouch, doesn't wait for it.
- **`start()` cuts in.** Hurt, Stun and Dead show at once and from their
  first frame, whatever is playing. That matters when their animation is
  already on: `travel()` to the node the tree is already in does nothing,
  so a second heavy blow while the hero sees stars would leave the stun
  loop where it was. `start()` plays it again from the top, in step with
  the stun that has just begun again.
- **The hero lands into each level.** Before its first `move_and_slide()`
  the body doesn't know it stands on the floor, so on its very first frame
  Grounded sends it to Fall, and the next frame it lands: the F3 history
  has shown that two-hundredths-of-a-second fall since step 15. Now the
  landing has a crouch, so you see it once at the start.

**Screenshot:** ![The forest: the hero has just dropped onto the log and crouches in the land pose, sword low, while the label above them already reads IDLE](../../docs/img/06/step-18-game.png)

**Checkpoint:** press **F5**, choose **New Game > Slot 1**, and press
**F3** for the state label. The hero crouches for a moment as the level
starts.

1. Jump and let go of everything: on landing the hero crouches, then
   stands. The label reads IDLE as soon as the feet touch the ground,
   during the crouch.
2. Jump again, holding **→** as you land: the hero runs straight on, with
   no crouch.
3. Let the dummy hit you, swing, and dash: each plays its animation as
   before.

**If it goes wrong:**

- *"Invalid call. Nonexistent function 'animate' in base 'CharacterBody2D
  (Hero)'."* One state still has its `hero.animate(...)` line; the line
  under the error names the script.
- *"No such node: 'runn'", then a stream of errors from `doll.gd` about a
  `char_hero_p0_` sheet.* A state's **Animation** names something the tree
  doesn't have. With no animation to play, the tree sets the doll's page
  to 0, which has no sheet. Check the spelling against the tree's nodes.
- *The hero lands without crouching.* The transition from `fall` to `land`
  is missing, or its **Advance Mode** is Disabled, which hides it from
  `travel()`.
- *The hero stays crouched after landing.* The transition from `land` to
  `idle` needs **At End** and **Auto**.

**Solution:** [solutions/step-18/](solutions/step-18/)

### Step 19: Hit frames, sounds and a dash trail

**Goal:** make the sword hurt only on the frames that show it sweeping,
give the hero's moves and the dummy their sounds, and let a dash leave a
trail of fading copies of the hero.

**Nodes and settings:**

1. Open `dummy.tscn`. Add an **AudioStreamPlayer** child of `Dummy` named
   `Sound`, with **Stream** `assets/audio/sfx_hit.wav` and **Bus** `SFX`.

   ![The dummy's scene with its new Sound node selected and boxed in the Scene dock; the Inspector boxes Stream, set to sfx_hit.wav, and Bus, set to SFX](../../docs/img/06/step-19.png)
2. Replace `scripts/hero.gd`, `scripts/dummy.gd`, and in
   `scripts/hero_states/` the scripts `attack.gd`, `dash.gd`, `jump.gd` and
   `fall.gd`, with the code below.

**Code:** `scripts/hero.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hero
extends CharacterBody2D
## The hero: a body that two state machines drive. Machine says what the
## hero is doing, one state at a time; Invincibility, beside it, says only
## whether hits can hurt. This script keeps what the states share: running,
## falling, facing, sounds and hits, and it shows each state's animation.

## Emitted once the hero has fallen and lain still: the game is lost.
@warning_ignore("unused_signal")
signal died

## The running speed, in pixels per second, and how fast the speed changes,
## in pixels per second each second.
const SPEED := 90.0
const ACCELERATION := 700.0
## The pull of gravity, in pixels per second each second, and the fastest
## the hero falls.
const GRAVITY := 700.0
const MAX_FALL := 360.0
## How long hits can't hurt after coming back from a fall, in seconds.
const RESPAWN_INVINCIBLE_TIME := 1.5
## An afterimage's colour, and how long it takes to fade away, in seconds.
const AFTERIMAGE_TINT := Color(0.55, 0.8, 1.0, 0.6)
const AFTERIMAGE_FADE := 0.25
const HURT_SOUND := preload("res://assets/audio/sfx_hurt.wav")

## The way the hero faces: 1 for right, -1 for left.
var facing := 1
## Which way the last hit knocks the hero: 1 for right, -1 for left.
var knock_direction := 1.0

@onready var _doll: Doll = $Doll
# The AnimationTree's state machine: what it plays, and where it is going.
@onready var _playback := $Tree.get(&"parameters/playback") as AnimationNodeStateMachinePlayback
@onready var _label: Label = $StateLabel
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _sound: AudioStreamPlayer = $Sound
@onready var _machine: StateMachine = $Machine
@onready var _invincibility: StateMachine = $Invincibility
@onready var _invincible: InvincibleState = $Invincibility/Invincible


func _ready() -> void:
	_hurtbox.hit.connect(_on_hurtbox_hit)
	_machine.state_changed.connect(_on_machine_state_changed)


func _process(_delta: float) -> void:
	if OS.is_debug_build() and Input.is_action_just_pressed(&"show_states"):
		_label.visible = not _label.visible


func _physics_process(delta: float) -> void:
	# Each machine runs its current state; then the hero moves.
	_machine.physics_update(delta)
	_invincibility.physics_update(delta)
	move_and_slide()
	# The doll is drawn facing right; a negative X scale turns it round.
	_doll.scale.x = facing


## Asks for `seconds` in which hits can't hurt; a longer time than what is
## left makes it last longer.
func make_invincible(seconds: float) -> void:
	_invincible.ask(seconds)


func is_invincible() -> bool:
	return _invincibility.state == _invincible


## Brings the hero back to `at` after a fall out of the forest: a heart
## lighter, with a moment in which hits can't hurt.
func respawn(at: Vector2) -> void:
	if _machine.state.name == &"Dead":
		return
	position = at
	velocity = Vector2.ZERO
	Game.set_health(Game.health() - 1)
	if Game.health() == 0:
		_machine.transition_to(&"Dead")
	else:
		make_invincible(RESPAWN_INVINCIBLE_TIME)


## The frame of `animation_name` on show, counting from 0: the column of
## the doll's sheet. -1 while the tree plays any other animation.
func frame_of(animation_name: StringName) -> int:
	if _playback.get_current_node() != animation_name:
		return -1
	return _doll.cell.x


## Leaves a tinted copy of the doll where it is now, behind the hero; the
## copy fades away and is freed.
func leave_afterimage() -> void:
	var copy := _doll.duplicate() as Doll
	# Only the pictures: not the sword's hitbox. The copy shows even if the
	# doll is blinking.
	copy.get_node("SwordHitbox").free()
	copy.visible = true
	copy.modulate = AFTERIMAGE_TINT
	get_parent().add_child(copy)
	get_parent().move_child(copy, get_index())
	copy.global_position = _doll.global_position
	var tween := copy.create_tween()
	tween.tween_property(copy, "modulate:a", 0.0, AFTERIMAGE_FADE)
	tween.tween_callback(copy.queue_free)


func play_sound(sound: AudioStream) -> void:
	_sound.stream = sound
	_sound.play()


## The stick or the keys: -1 for left, 1 for right, 0 for neither.
func direction() -> float:
	return Input.get_axis(&"move_left", &"move_right")


## Runs towards the way the stick points, and faces that way.
func steer(delta: float) -> void:
	var stick := direction()
	velocity.x = move_toward(velocity.x, stick * SPEED, ACCELERATION * delta)
	if stick != 0.0:
		facing = 1 if stick > 0.0 else -1


## Slows down to a stop, `share` times as fast as running speeds up.
func slow_down(delta: float, share := 1.0) -> void:
	velocity.x = move_toward(velocity.x, 0.0, ACCELERATION * share * delta)


## Gravity, up to the fastest fall.
func fall(delta: float) -> void:
	velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)


# Every hit comes through the hurtbox. The hero, not each state, decides
# what a hit does.
func _on_hurtbox_hit(damage: int, from: Vector2, heavy: bool) -> void:
	if _machine.state.name == &"Dead" or is_invincible():
		return
	Game.set_health(Game.health() - damage)
	# Knocked away from where the hit came from.
	knock_direction = 1.0 if global_position.x >= from.x else -1.0
	if Game.health() == 0:
		_machine.transition_to(&"Dead")
	elif heavy:
		_machine.transition_to(&"Stun")
	else:
		_machine.transition_to(&"Hurt")


# The code decides and the tree only shows: each state names its animation,
# and the hero sends the tree there.
func _on_machine_state_changed(state_name: StringName) -> void:
	_label.text = String(state_name).to_upper()
	var state := _machine.state as HeroState
	if state.cuts_in:
		_playback.start(state.animation)
	else:
		_playback.travel(state.animation)
```

`scripts/hero_states/attack.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## A swing of the sword. Feet planted on the ground; in the air, the hero
## keeps falling. The swing never reads the stick, so the hero can't turn
## round in it. The sword hurts only on the frames that show it sweeping.

## How long a swing lasts, in seconds: the attack animation's length.
const SWING_TIME := 0.35
## The attack animation's frames on which the sword sweeps, counting from 0:
## the only ones on which it hurts, as the dummy's stick hurts only while it
## is out.
const SWING_FRAMES: Array[int] = [1, 2]
const SWING_SOUND := preload("res://assets/audio/sfx_swing.wav")

## The sword's hitbox.
@export var sword: Hitbox

var _swing := 0.0


func enter(_previous: StringName) -> void:
	_swing = SWING_TIME
	hero.play_sound(SWING_SOUND)


func exit() -> void:
	sword.set_deferred(&"monitoring", false)


func physics_update(delta: float) -> void:
	if hero.is_on_floor():
		hero.velocity.x = 0.0
	else:
		hero.fall(delta)
	sword.set_deferred(&"monitoring", hero.frame_of(&"attack") in SWING_FRAMES)
	_swing -= delta
	if _swing <= 0.0:
		finish()
```

`scripts/hero_states/dash.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## A short, fast, level rush, leaving a trail of fading copies of the hero.
## Hits can't hurt during it, and the next one waits for the Cooldown timer.

## How fast and how long a dash is, in pixels per second and seconds.
const DASH_SPEED := 240.0
const DASH_TIME := 0.18
## How often the dash leaves an afterimage, in seconds.
const TRAIL_EVERY := 0.04
const DASH_SOUND := preload("res://assets/audio/sfx_dash.wav")

var _time_left := 0.0
var _trail := 0.0

@onready var _cooldown: Timer = $Cooldown


# Not again until the cooldown is over.
func can_enter() -> bool:
	return _cooldown.is_stopped()


func enter(_previous: StringName) -> void:
	# The way the stick points, or else the way the hero faces.
	var stick := hero.direction()
	if stick != 0.0:
		hero.facing = 1 if stick > 0.0 else -1
	_time_left = DASH_TIME
	# The first afterimage waits a moment, until the doll shows the dash.
	_trail = TRAIL_EVERY
	hero.velocity = Vector2(hero.facing * DASH_SPEED, 0.0)
	hero.make_invincible(DASH_TIME)
	hero.play_sound(DASH_SOUND)


func exit() -> void:
	# The wait for the next dash starts when this one ends, and the hero
	# comes out of it at running speed.
	_cooldown.start()
	hero.velocity.x = clampf(hero.velocity.x, -Hero.SPEED, Hero.SPEED)


func physics_update(delta: float) -> void:
	# Straight and fast: no gravity and no steering.
	hero.velocity.y = 0.0
	_trail -= delta
	if _trail <= 0.0:
		hero.leave_afterimage()
		_trail = TRAIL_EVERY
	_time_left -= delta
	if _time_left <= 0.0:
		finish()
```

`scripts/hero_states/jump.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## Rising. Together with gravity, the jump's speed gives a jump 52 pixels
## high: enough for a log three tiles up. Its parent, Airborne, steers,
## pulls it down, and handles attack and dash.

## The upward speed a jump starts with, in pixels per second.
const JUMP_SPEED := 270.0
const JUMP_SOUND := preload("res://assets/audio/sfx_jump.wav")


func enter(_previous: StringName) -> void:
	hero.velocity.y = -JUMP_SPEED
	hero.play_sound(JUMP_SOUND)


func physics_update(delta: float) -> void:
	# Letting go of jump early cuts the rise short.
	if not Input.is_action_pressed(&"jump"):
		hero.velocity.y = move_toward(hero.velocity.y, 0.0, Hero.GRAVITY * 2.0 * delta)
	if hero.velocity.y >= 0.0:
		machine.transition_to(&"Fall")
```

`scripts/hero_states/fall.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## Falling, after a jump or off a ledge. It keeps what is its own, coyote
## time and the jump buffer; its parent, Airborne, steers, pulls it down,
## handles attack and dash, and lands.

## How long after running off a ledge a jump still works, in seconds.
const COYOTE_TIME := 0.1
## How long before landing a press of jump is kept, in seconds.
const JUMP_BUFFER := 0.1
## How long a fall must last to land with a thud, in seconds: a step down,
## or the first frame of a level, lands quietly.
const THUD_AFTER := 0.1
const LAND_SOUND := preload("res://assets/audio/sfx_land.wav")

var _coyote := 0.0
var _jump_buffer := 0.0


func enter(previous: StringName) -> void:
	# Running off a ledge leaves a moment to jump; jumping doesn't.
	_coyote = COYOTE_TIME if previous == &"Idle" or previous == &"Run" else 0.0
	_jump_buffer = 0.0


func handle_input() -> void:
	if Input.is_action_just_pressed(&"jump"):
		if _coyote > 0.0:
			machine.transition_to(&"Jump")
		else:
			_jump_buffer = JUMP_BUFFER


func physics_update(delta: float) -> void:
	_coyote -= delta
	_jump_buffer -= delta
	if not hero.is_on_floor():
		return
	if machine.time_in_state > THUD_AFTER:
		hero.play_sound(LAND_SOUND)
	# Landing with a jump pressed just before jumps again at once.
	if _jump_buffer > 0.0:
		machine.transition_to(&"Jump")
```

`scripts/dummy.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Dummy
extends Node2D
## A training dummy. Every so often it swings its stick, which hurts only on
## the frames where it is out; every few swings is a heavy one, which stuns.
## The sword makes it knock and wobble.

## The frames of each swing on which the stick is out.
const STRIKE_FRAMES: Array[int] = [1, 2]
const HEAVY_STRIKE_FRAMES: Array[int] = [2, 3]

## Seconds between the end of one swing and the start of the next.
@export var swing_every := 1.5
## Which swings are heavy: 3 makes every third one heavy, 0 makes none.
@export var heavy_every := 3

var _wait := 0.0
var _swings := 0

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _stick: Hitbox = $StickHitbox
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	_wait = swing_every
	_sprite.frame_changed.connect(_on_sprite_frame_changed)
	_sprite.animation_finished.connect(_on_sprite_animation_finished)
	_hurtbox.hit.connect(_on_hurtbox_hit)


func _physics_process(delta: float) -> void:
	if _sprite.animation != &"still":
		return
	_wait -= delta
	if _wait > 0.0:
		return
	_swings += 1
	var heavy := heavy_every > 0 and _swings % heavy_every == 0
	_stick.heavy = heavy
	_sprite.play(&"heavy" if heavy else &"swing")


# The stick hurts only while it is out.
func _on_sprite_frame_changed() -> void:
	var out := false
	if _sprite.animation == &"swing":
		out = _sprite.frame in STRIKE_FRAMES
	elif _sprite.animation == &"heavy":
		out = _sprite.frame in HEAVY_STRIKE_FRAMES
	_stick.set_deferred(&"monitoring", out)


func _on_sprite_animation_finished() -> void:
	_sprite.play(&"still")
	_wait = swing_every


# The sword knocks on the dummy's wood, and makes it wobble unless it is in
# the middle of a swing.
func _on_hurtbox_hit(_damage: int, _from: Vector2, _heavy: bool) -> void:
	_sound.play()
	if _sprite.animation == &"still" or _sprite.animation == &"wobble":
		_sprite.play(&"wobble")
```

**Why it works:**

- **The sword follows the frames.** Until now the sword hurt for the whole
  swing, even during the wind-up, before the blade moves. Now Attack asks
  the hero which frame of `attack` is on show, and the sword hurts only on
  frames 1 and 2, the sweep and the follow-through: the rule the dummy's
  stick has kept since step 11. The frame comes from the doll, so if the
  art's timing changes, the hit window moves with it. `frame_of()` answers
  -1 while the tree still shows another animation, as it does for the one
  frame between a change of state and the tree's next turn.
- **Why not a Call Method track?** Game 05 keyed its footsteps into its
  walk animation, which it had made itself. The hero's animations are art
  from the starter, in `assets/art/char_hero_animations.tres`; reading the
  frame in code keeps the rule in your own script and leaves the art file
  as it came, so a newer starter can replace it without losing anything.
- **Each thing makes its own sound.** The hero's moves play through the
  hero's `Sound`. Fall plays the landing thud only after more than a tenth
  of a second in the air, so a step down, or the one-frame fall at the
  start of a level (step 18), lands quietly. The knock of wood comes from
  the dummy's own `Sound`, so it doesn't cut the swing's whoosh short.
- **An afterimage is a copy with a Tween.** `duplicate()` copies the doll
  with its page and cell, so the copy shows the frame of that moment. It
  goes into the level, not into the hero, so it stays where it was left,
  and `move_child()` puts it just before the hero, which draws it behind.
  Its Tween fades `modulate:a` to 0, then frees it. The Tween belongs to
  the copy (`copy.create_tween()`), so it stops if the level goes first.

**Screenshot:** ![The forest path: the hero dashes to the right with the label DASH above them, and behind them a trail of four pale blue copies of the doll, each fainter than the one in front](../../docs/img/06/step-19-game.png)

**Checkpoint:** press **F5** and choose **New Game > Slot 1**. The level
starts without a sound from the hero.

1. Jump: a hop as you leave the ground and a thud as you land.
2. Walk up to the dummy and swing: a whoosh, then a knock of wood as it
   wobbles.
3. Dash: a rush of air and a trail of pale blue copies of the hero, fading
   behind them.

**If it goes wrong:**

- *"Node not found: "Sound" (relative to "/root/Level/Dummy")", then
  "Cannot call method 'play' on a null value." when you hit the dummy.*
  The dummy's new node must be named `Sound`, a child of `Dummy`.
- *The afterimages never go away.* The Tween needs its last step,
  `tween_callback(copy.queue_free)`, after the fade.
- *The sword never hurts the dummy.* `frame_of(&"attack")` compares with
  the tree's node for the attack, which must be named `attack`, as in
  step 18.

**Solution:** [solutions/step-19/](solutions/step-19/)

### Step 20: Guard: a new state by the checklist

**Goal:** add the shield as a state of your own by following step 15's
checklist: while **K** is held, Guard blocks a hit from the front and
pushes the hero back, but a hit from behind still gets through.

Every state so far came with its settings spelled out. This one follows
the checklist instead, and each item below names the line it carries out.

**Nodes and settings:**

1. **Checklist 1: the node.** Open `hero.tscn`. Add a **Node** child of
   `Machine/Grounded` named `Guard`, below `Run`: the hero guards standing
   on the ground, so Grounded is its parent. Attach a new script,
   `res://scripts/hero_states/guard.gd`, with **Inherits** set to
   `HeroState`, and replace its text with the code below.
2. **Checklist 2: the lists.** Set Guard's **Goes To** to `Idle` and `Run`:
   letting go of **K** ends the guard. Then select `Grounded` and add
   `Guard` to its **Goes To**, which becomes Jump, Fall, Attack, Dash,
   Guard. Idle and Run inherit that list, and so does Guard itself, so the
   hero can still jump, swing, dash and fall off a ledge while guarding.
   Hits are already on the machine's **From Anywhere**.
3. **Checklist 3: no time limit.** Guard lasts as long as **K** is held,
   not a set time. Leave **Time Limit** at 0 and **Fallback** empty.
4. **The picture, as in step 18.** Set Guard's **Animation** to `guard`,
   and leave **Cuts In** off. Then select `Tree`, right-click the graph in
   the AnimationTree panel, choose **Add Animation > guard**, and put it at
   the right end of the middle row, beside `attack`. It needs no
   transition: `travel()` jumps straight to a node that has none.

   ![The hero's scene with Doll and Hurtbox folded; Guard is selected and boxed under Machine > Grounded, below Idle and Run, and the Inspector boxes Animation set to guard and Goes To unfolded with Idle and Run](../../docs/img/06/step-20.png)
5. **Checklist 4: the buttons.** Grounded reads the guard button, because
   it is the same in Idle and in Run; Guard reads only the release.
   Replace `scripts/hero_states/grounded.gd` with the code below.
6. **The block.** Until now, hits were the hero's business alone. Replace
   `scripts/hero_state.gd` and `scripts/hero.gd` with the code below: the
   hero now asks the current state about a hit before taking a heart.
7. **Checklist 5: `exit()`.** Guard changes nothing outside itself that
   would outlast it. The push back is only speed, which the next state
   takes over, so Guard needs no `exit()`. Checklist 6 is the checkpoint.

**Code:** `scripts/hero_states/guard.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## Behind the shield, standing still, for as long as guard is held. A hit
## from the front is blocked and pushes the hero back; from behind, the
## shield can't help. Its parent, Grounded, keeps jump, attack, dash and
## falling off a ledge.

## How hard a blocked hit pushes the hero back, in pixels per second.
const PUSH_BACK := 120.0
const GUARD_SOUND := preload("res://assets/audio/sfx_guard.wav")


func handle_input() -> void:
	if not Input.is_action_pressed(&"guard"):
		finish()


func physics_update(delta: float) -> void:
	hero.slow_down(delta)


func block(from: Vector2) -> bool:
	# The shield faces the way the hero does.
	if signf(from.x - hero.global_position.x) != hero.facing:
		return false
	hero.velocity.x = -hero.facing * PUSH_BACK
	hero.play_sound(GUARD_SOUND)
	return true
```

`scripts/hero_states/grounded.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## A parent state: what Idle, Run and Guard share. On the ground, jump,
## attack, dash and guard work, and running off a ledge falls.


func handle_input() -> void:
	if Input.is_action_just_pressed(&"jump"):
		machine.transition_to(&"Jump")
	elif Input.is_action_just_pressed(&"attack"):
		machine.transition_to(&"Attack")
	elif Input.is_action_just_pressed(&"dash"):
		machine.transition_to(&"Dash")
	# Held, not just pressed, so the shield goes up as soon as the hero is
	# free. Grounded runs under Guard too: no asking for it again there.
	elif Input.is_action_pressed(&"guard") and machine.state.name != &"Guard":
		machine.transition_to(&"Guard")


func physics_update(_delta: float) -> void:
	if not hero.is_on_floor():
		machine.transition_to(&"Fall")
```

`scripts/hero_state.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name HeroState
extends State
## A state of the hero. It reaches the hero, the root of its scene, as
## `hero`, and names the animation the hero shows while it is current.

## The animation the hero's AnimationTree shows in this state: the name of
## a node in the tree. Parent states are never current, so they leave it
## empty.
@export var animation: StringName
## On: the animation starts at once, from its first frame, even when it is
## already playing. Off: the tree travels to it along its transitions, so a
## landing crouch plays before idle. Hurt, Stun and Dead cut in.
@export var cuts_in := false

@onready var hero := owner as Hero


## Asked when a hit from `from` reaches the hero in this state. A state
## that stops the hit, as Guard does from the front, deals with it and
## returns true, and the hero takes no harm.
func block(_from: Vector2) -> bool:
	return false


## Ends a state that ends by itself: falling in the air, and on the ground
## running or standing, as the stick says.
func finish() -> void:
	if not hero.is_on_floor():
		machine.transition_to(&"Fall")
	elif hero.direction() != 0.0:
		machine.transition_to(&"Run")
	else:
		machine.transition_to(&"Idle")
```

`scripts/hero.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hero
extends CharacterBody2D
## The hero: a body that two state machines drive. Machine says what the
## hero is doing, one state at a time; Invincibility, beside it, says only
## whether hits can hurt. This script keeps what the states share: running,
## falling, facing, sounds and hits, and it shows each state's animation.

## Emitted once the hero has fallen and lain still: the game is lost.
@warning_ignore("unused_signal")
signal died

## The running speed, in pixels per second, and how fast the speed changes,
## in pixels per second each second.
const SPEED := 90.0
const ACCELERATION := 700.0
## The pull of gravity, in pixels per second each second, and the fastest
## the hero falls.
const GRAVITY := 700.0
const MAX_FALL := 360.0
## How long hits can't hurt after coming back from a fall, in seconds.
const RESPAWN_INVINCIBLE_TIME := 1.5
## An afterimage's colour, and how long it takes to fade away, in seconds.
const AFTERIMAGE_TINT := Color(0.55, 0.8, 1.0, 0.6)
const AFTERIMAGE_FADE := 0.25
const HURT_SOUND := preload("res://assets/audio/sfx_hurt.wav")

## The way the hero faces: 1 for right, -1 for left.
var facing := 1
## Which way the last hit knocks the hero: 1 for right, -1 for left.
var knock_direction := 1.0

@onready var _doll: Doll = $Doll
# The AnimationTree's state machine: what it plays, and where it is going.
@onready var _playback := $Tree.get(&"parameters/playback") as AnimationNodeStateMachinePlayback
@onready var _label: Label = $StateLabel
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _sound: AudioStreamPlayer = $Sound
@onready var _machine: StateMachine = $Machine
@onready var _invincibility: StateMachine = $Invincibility
@onready var _invincible: InvincibleState = $Invincibility/Invincible


func _ready() -> void:
	_hurtbox.hit.connect(_on_hurtbox_hit)
	_machine.state_changed.connect(_on_machine_state_changed)


func _process(_delta: float) -> void:
	if OS.is_debug_build() and Input.is_action_just_pressed(&"show_states"):
		_label.visible = not _label.visible


func _physics_process(delta: float) -> void:
	# Each machine runs its current state; then the hero moves.
	_machine.physics_update(delta)
	_invincibility.physics_update(delta)
	move_and_slide()
	# The doll is drawn facing right; a negative X scale turns it round.
	_doll.scale.x = facing


## Asks for `seconds` in which hits can't hurt; a longer time than what is
## left makes it last longer.
func make_invincible(seconds: float) -> void:
	_invincible.ask(seconds)


func is_invincible() -> bool:
	return _invincibility.state == _invincible


## Brings the hero back to `at` after a fall out of the forest: a heart
## lighter, with a moment in which hits can't hurt.
func respawn(at: Vector2) -> void:
	if _machine.state.name == &"Dead":
		return
	position = at
	velocity = Vector2.ZERO
	Game.set_health(Game.health() - 1)
	if Game.health() == 0:
		_machine.transition_to(&"Dead")
	else:
		make_invincible(RESPAWN_INVINCIBLE_TIME)


## The frame of `animation_name` on show, counting from 0: the column of
## the doll's sheet. -1 while the tree plays any other animation.
func frame_of(animation_name: StringName) -> int:
	if _playback.get_current_node() != animation_name:
		return -1
	return _doll.cell.x


## Leaves a tinted copy of the doll where it is now, behind the hero; the
## copy fades away and is freed.
func leave_afterimage() -> void:
	var copy := _doll.duplicate() as Doll
	# Only the pictures: not the sword's hitbox. The copy shows even if the
	# doll is blinking.
	copy.get_node("SwordHitbox").free()
	copy.visible = true
	copy.modulate = AFTERIMAGE_TINT
	get_parent().add_child(copy)
	get_parent().move_child(copy, get_index())
	copy.global_position = _doll.global_position
	var tween := copy.create_tween()
	tween.tween_property(copy, "modulate:a", 0.0, AFTERIMAGE_FADE)
	tween.tween_callback(copy.queue_free)


func play_sound(sound: AudioStream) -> void:
	_sound.stream = sound
	_sound.play()


## The stick or the keys: -1 for left, 1 for right, 0 for neither.
func direction() -> float:
	return Input.get_axis(&"move_left", &"move_right")


## Runs towards the way the stick points, and faces that way.
func steer(delta: float) -> void:
	var stick := direction()
	velocity.x = move_toward(velocity.x, stick * SPEED, ACCELERATION * delta)
	if stick != 0.0:
		facing = 1 if stick > 0.0 else -1


## Slows down to a stop, `share` times as fast as running speeds up.
func slow_down(delta: float, share := 1.0) -> void:
	velocity.x = move_toward(velocity.x, 0.0, ACCELERATION * share * delta)


## Gravity, up to the fastest fall.
func fall(delta: float) -> void:
	velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)


# Every hit comes through the hurtbox. The hero, not each state, decides
# what a hit does.
func _on_hurtbox_hit(damage: int, from: Vector2, heavy: bool) -> void:
	if _machine.state.name == &"Dead" or is_invincible():
		return
	# The state may stop the hit: Guard does, from the front.
	if (_machine.state as HeroState).block(from):
		return
	Game.set_health(Game.health() - damage)
	# Knocked away from where the hit came from.
	knock_direction = 1.0 if global_position.x >= from.x else -1.0
	if Game.health() == 0:
		_machine.transition_to(&"Dead")
	elif heavy:
		_machine.transition_to(&"Stun")
	else:
		_machine.transition_to(&"Hurt")


# The code decides and the tree only shows: each state names its animation,
# and the hero sends the tree there.
func _on_machine_state_changed(state_name: StringName) -> void:
	_label.text = String(state_name).to_upper()
	var state := _machine.state as HeroState
	if state.cuts_in:
		_playback.start(state.animation)
	else:
		_playback.travel(state.animation)
```

**Why it works:**

- **The parent does most of the work.** Guard's script holds only what
  makes it different: stand still, drop the shield on release, and block.
  Jumping, swinging, dashing and falling off a ledge come from Grounded,
  which runs after Guard every frame (step 16).
- **Held, not just pressed, and only when not guarding.** Grounded raises
  the shield whenever **K** is down, so a guard pressed during a stagger
  or a swing goes up the moment the hero is free. Because Grounded also
  runs under Guard, it must not ask for Guard there: without the check,
  the hero would enter Guard again every frame.
- **A hook for hits.** Every hero state has `block()`, which says no;
  only Guard overrides it. The hero asks the current state before taking
  a heart, so it never needs to know which states carry a shield, and a
  later state that parries or dodges overrides the same function. Dead
  and invincibility are still checked first, because they belong to the
  hero, not to any one state.
- **Front or back is one comparison.** A hit reports where it came from:
  the hitbox's position, for the dummy its own. `signf(from.x -
  hero.global_position.x)` is 1 when that is to the hero's right and −1
  when it is to the left, the same values `facing` takes. If they match,
  the shield is between them: Guard pushes the hero back, plays
  `sfx_guard` and answers true. If not, it answers false, and the hit
  lands as in any other state: Hurt, or Stun for a heavy one.

**Screenshot:** ![The forest: the hero stands left of the dummy behind the raised shield, with GUARD above them; the dummy's stick has just struck the shield, and all five hearts are still full](../../docs/img/06/step-20-game.png)

**Checkpoint:** press **F5**, choose **New Game > Slot 1**, and press
**F3** for the label and the history.

1. Hold **K**: GUARD, and the hero stands still behind the shield. Let go:
   IDLE. Run with **→**, press **K**: the hero stops behind the shield.
   Let go of **K** with **→** still held: RUN.
2. Walk up to the dummy from the left, so you face it, and hold **K**.
   Each swing, heavy ones too, hits the shield with a dull clang and
   pushes the hero back a little; no heart is lost.
3. Walk on through the dummy, then back left to where you stood, so the
   hero faces left with the dummy behind them, and hold **K**. The stick
   lands: HURT (STUN on a heavy swing), and a heart goes. Keep holding
   **K**: when the stagger ends, the shield goes up again.
4. Hold **K** and press **Space**, **J** or **L**: the hero jumps, swings
   or dashes straight out of the guard. The history shows each change, and
   the Debugger's **Errors** tab shows no warnings.

**If it goes wrong:**

- *"Hero Machine: Idle may not go to Guard" in the Errors tab every time
  you press K, and the shield stays down.* Grounded's **Goes To** is
  missing `Guard`, or spells it differently from the node's name.
- *"No such node: 'guard'", then a stream of errors from `doll.gd` about
  a `char_hero_p0_` sheet.* The AnimationTree has no `guard` node: add it
  as in item 4.
- *The F3 history fills with Guard while you hold K.* Grounded's guard
  line is missing `and machine.state.name != &"Guard"`, so Grounded,
  running under Guard, enters it again every frame.
- *Hits from the front get through the shield.* `block()` in `guard.gd`
  must be spelled as in `hero_state.gd` and take one `Vector2`; a
  function with another name is never called.

**Solution:** [solutions/step-20/](solutions/step-20/)

## Part 3: state machines everywhere

The hero is one machine; the forest is full of them. A log that gives way,
thorn traps that snap out in rhythm, an enemy, a hermit and the level itself
each move from state to state. Each is built in the form that fits it best,
from the plainest to the richest, and the last step proves that none of
them can get stuck.

### Step 21: A falling log: the smallest machine

**Goal:** make a log that shakes when the hero lands on it, drops into the
pit and grows back: five states in an `enum`, run by a `match` in one short
script.

**Nodes and settings:**

1. **The log.** Make a new scene with an **AnimatableBody2D** root named
   `FallingLog`. Leave its **Collision > Layer** at 1, `world`: the hero
   already collides with it. Give it these children:

   | Node | Type | Settings |
   | --- | --- | --- |
   | `Sprite` | AnimatedSprite2D | **Sprite Frames** `assets/art/forest_log.tres`, **Animation** `still`, **Autoplay** `still`, **Offset** (0, 8) |
   | `Shape` | CollisionShape2D | **Shape** a new RectangleShape2D, **Size** (46, 6); **Position** (0, 3); **One Way Collision** on |
   | `Top` | Area2D | **Monitorable** off; **Collision > Layer** none, **Mask** 2 (`hero`) only |
   | `Top/Shape` | CollisionShape2D | **Shape** a new RectangleShape2D, **Size** (44, 4); **Position** (0, −2) |
   | `Sound` | AudioStreamPlayer | **Bus** `SFX` |

   The offset puts the top of the log on the scene's origin. Only the top 6
   pixels are solid, as with the log tiles in step 4. `Top` is a thin
   strip just above the log, where the hero's feet are when they stand on
   it.

   ![The falling log's scene with Shape selected and boxed; the Inspector boxes its Shape, a RectangleShape2D, the One Way Collision group with its On tick, and Position (0, 3). The view shows the log with its slab on top](../../docs/img/06/step-21.png)

   ![The same scene with Top selected and boxed; the Inspector boxes Monitorable, switched off, and the Mask grid with only 2 lit](../../docs/img/06/step-21-top.png)
2. Attach a new script, `res://scripts/falling_log.gd`, to `FallingLog`
   and replace its text with the code below. Save the scene as
   `res://scenes/falling_log.tscn`.
3. **Across the pit.** Open `forest_1.tscn` and drag
   `scenes/falling_log.tscn` onto `Level`. Move it just above `Dummy`, so
   the dummy and the hero are drawn in front of it, and set its
   **Position** to (248, 128): across the pit, its top level with the
   ground.

**Code:** `scripts/falling_log.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name FallingLog
extends AnimatableBody2D
## A log that gives way. The hero lands on it, it shakes, it drops, and a
## while later it grows back where it was. Five states and no input: the
## whole machine is an enum and a match in this one script.

enum LogState { STILL, SHAKING, FALLING, GONE, BACK }

## How long the log shakes before it drops, in seconds.
const SHAKE_TIME := 0.5
## How far it falls before it is gone, in pixels.
const FALL_DEPTH := 200.0
const GRAVITY := 700.0
## How long it stays gone, and how long it takes to grow back.
const GONE_TIME := 2.0
const BACK_TIME := 0.3
const CREAK_SOUND := preload("res://assets/audio/sfx_log_creak.wav")
const FALL_SOUND := preload("res://assets/audio/sfx_log_fall.wav")

var state := LogState.STILL
var time_in_state := 0.0

# Where it grows back.
var _start := Vector2.ZERO
var _fall_speed := 0.0

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _shape: CollisionShape2D = $Shape
@onready var _top: Area2D = $Top
@onready var _sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	_start = position


func _physics_process(delta: float) -> void:
	time_in_state += delta
	match state:
		LogState.STILL:
			if _hero_on_top():
				_change(LogState.SHAKING)
		LogState.SHAKING:
			if time_in_state >= SHAKE_TIME:
				_change(LogState.FALLING)
		LogState.FALLING:
			_fall_speed += GRAVITY * delta
			position.y += _fall_speed * delta
			if position.y - _start.y >= FALL_DEPTH:
				_change(LogState.GONE)
		LogState.GONE:
			if time_in_state >= GONE_TIME:
				_change(LogState.BACK)
		LogState.BACK:
			if time_in_state >= BACK_TIME:
				_change(LogState.STILL)


# Leaves the state it is in and sets up the next one: everything that
# happens once, on the way in, is here.
func _change(next: LogState) -> void:
	state = next
	time_in_state = 0.0
	match next:
		LogState.STILL:
			_shape.set_deferred(&"disabled", false)
			_sprite.play(&"still")
		LogState.SHAKING:
			_sprite.play(&"shaking")
			_play(CREAK_SOUND)
		LogState.FALLING:
			# No longer solid: the hero drops on their own, not with it.
			_shape.set_deferred(&"disabled", true)
			_fall_speed = 0.0
			_sprite.play(&"falling")
			_play(FALL_SOUND)
		LogState.GONE:
			visible = false
			position = _start
		LogState.BACK:
			visible = true
			_sprite.play(&"regrow")


# Standing on it, not jumping up through it.
func _hero_on_top() -> bool:
	for body in _top.get_overlapping_bodies():
		if body is CharacterBody2D and (body as CharacterBody2D).is_on_floor():
			return true
	return false


func _play(sound: AudioStream) -> void:
	_sound.stream = sound
	_sound.play()
```

**Why it works:**

- **An enum is enough here.** The log has five states, one way out of
  each, and nothing the player presses reaches it. `state` holds the one
  it is in; every physics frame, the `match` runs that state's branch,
  which only asks whether it is time to leave. `_change()` does what
  happens once, on the way in: a picture, a sound, the shape on or off.
  The hero outgrew this form in step 12, when each new state touched
  every other one. The log never will, so it stays one short file, and
  you can read the whole machine on one screen.
- **Why `LogState` and not `State`.** Since step 13, `State` is the class
  every state node extends. In this script, a type written `State` would
  mean that class, not the enum, so the enum needs a name of its own.
- **An AnimatableBody2D is the body for code to move.** A StaticBody2D
  isn't meant to move, and a RigidBody2D would fall by itself. While
  Still and Shaking, the log holds the hero up. As it starts to fall, its
  `Shape` is switched off with `set_deferred()`, which changes it at the
  end of the frame, a safe moment to change what is solid. The hero is
  left standing on nothing, so Grounded sends them to Fall, on their own.
- **The strip feels for feet.** Still asks every frame whether a body in
  `Top` is on the floor. A signal such as `body_entered` would fire as the
  hero jumped up through the log, in the air, and not again when they
  landed on it.

**Screenshot:** ![The forest's pit: the hero has just walked across and stands on the far side, while behind them the log drops into the pit, crumbs falling around it](../../docs/img/06/step-21-game.png)

**Checkpoint:** press **F5** and choose **New Game > Slot 1**.

1. Walk right past the dummy: a log now lies across the pit.
2. Walk onto it and keep going. It creaks and shakes under you, and just
   as you reach the far side it drops into the pit behind you with a dull
   knock. Two seconds later it grows back from a green shoot.
3. Jump onto the middle of the log and stand still. It shakes, drops, and
   you fall with it: back at the start, a heart lighter, as in step 17.

**If it goes wrong:**

- *"Parse Error: Invalid argument for "_change()" function: argument 1
  should be "State" but is "FallingLog.State"."* The enum is named
  `State`, as in step 10. Name it `LogState`, everywhere in the script.
- *The log never shakes.* `Top`'s **Mask** must be 2 (`hero`), and its
  shape must sit above the log, at **Position** (0, −2).
- *The hero rides the log down into the pit, still reading IDLE.* The
  `FALLING` branch of `_change()` must switch the `Shape` off.

**Solution:** [solutions/step-21/](solutions/step-21/)

### Step 22: Thorn traps from a table

**Goal:** make thorn traps whose states are rows of data, not code: each
row names a state, says how long it lasts, whether the thorns hurt and
which animation it shows, and one short script plays the rows in a loop.

**Nodes and settings:**

1. **The row type.** In the FileSystem dock, right-click `scripts`, choose
   **Create New > Script**, set **Inherits** to `Resource`, and name it
   `trap_phase.gd`. Replace its text with the code below. It belongs to no
   node: it describes a kind of resource, `TrapPhase`.
2. **The rows.** Right-click `res://`, choose **Create New > Folder**, and
   name it `data`; inside it make a folder `traps`. Right-click `traps`,
   choose **Create New > Resource**, search for `TrapPhase`, and save it
   as `hidden.tres`. Make the other three the same way, and fill in each
   one in the Inspector:

   | File | Name | Time | Hurts | Animation | Sound |
   | --- | --- | --- | --- | --- | --- |
   | `hidden.tres` | `Hidden` | 1.2 | off | `hidden` | (empty) |
   | `warning.tres` | `Warning` | 0.4 | off | `warning` | `sfx_trap_warn.wav` |
   | `out.tres` | `Out` | 0.6 | on | `out` | `sfx_trap_out.wav` |
   | `retract.tres` | `Retract` | 0.2 | off | `retract` | (empty) |

   Each **Animation** is a name from the trap's picture sheet, and each
   **Sound** is in `assets/audio/`: drag it from the FileSystem dock.

   ![out.tres selected and boxed in the FileSystem dock, under data > traps beside hidden, retract and warning; the Inspector shows a TrapPhase with Name Out, Time 0.6 s, Hurts on, Animation out and Sound sfx_trap_out.wav, each boxed](../../docs/img/06/step-22-out.png)
3. **The trap.** Make a new scene with a **Node2D** root named
   `ThornTrap`, and give it these children:

   | Node | Type | Settings |
   | --- | --- | --- |
   | `Sprite` | AnimatedSprite2D | **Sprite Frames** `assets/art/forest_trap.tres`, **Animation** `hidden`, **Offset** (0, −4) |
   | `Hitbox` | Area2D, with `scripts/hitbox.gd` | **Monitoring** off, **Monitorable** off; **Collision > Layer** none, **Mask** 4 (`hero_hurt`) only |
   | `Hitbox/Shape` | CollisionShape2D | **Shape** a new RectangleShape2D, **Size** (12, 10); **Position** (0, −5) |
   | `Sound` | AudioStreamPlayer2D | **Max Distance** 200, **Bus** `SFX` |

   The offset puts the ground line of the picture on the origin, so the
   trap's slot sinks into the ground and the thorns rise above it. It
   needs no **Autoplay**: the script plays the first row. `Sound` is an
   AudioStreamPlayer**2D**: it is heard only within 200 pixels of the
   middle of the screen, so traps far off stay quiet.
4. Attach a new script, `res://scripts/thorn_trap.gd`, to `ThornTrap` and
   replace its text with the code below. In the Inspector, set **Phases >
   Size** to 4, and drag `hidden.tres`, `warning.tres`, `out.tres` and
   `retract.tres` from the FileSystem dock into elements 0 to 3, in that
   order. Save the scene as `res://scenes/thorn_trap.tscn`.

   ![The trap's scene with ThornTrap selected and boxed; the Inspector boxes Phases, unfolded with hidden, warning, out and retract in elements 0 to 3, and Start Offset 0](../../docs/img/06/step-22.png)
5. **A row of traps.** Open `forest_1.tscn` and drag
   `scenes/thorn_trap.tscn` onto `Level` three times, above `Dummy`. Godot
   names them `ThornTrap`, `ThornTrap2` and `ThornTrap3`. Put them on the
   low ground past the raised bank:

   | Node | Position | Start Offset |
   | --- | --- | --- |
   | `ThornTrap` | (504, 128) | 0 |
   | `ThornTrap2` | (520, 128) | 0.4 |
   | `ThornTrap3` | (536, 128) | 0.8 |
6. **A new kind of trap, with no code.** Drag in one more, rename it
   `DoubleTrap`, and set its **Position** to (424, 96), on top of the
   bank. Set its **Phases > Size** to 6, then drag `out.tres` into element
   4 and `retract.tres` into element 5: after its first snap, it snaps
   again.

   ![forest_1 with DoubleTrap selected and boxed below ThornTrap, ThornTrap2 and ThornTrap3; the Inspector boxes its Phases, unfolded with six elements: hidden, warning, out, retract, out, retract](../../docs/img/06/step-22-double.png)

**Code:** `scripts/trap_phase.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name TrapPhase
extends Resource
## One state of a thorn trap, written as a row of data: what it is called,
## how long it lasts, whether the thorns hurt, and the animation it shows.

@export var name: StringName
## Seconds. Never 0: a row that takes no time would let the trap go round
## and round in a single frame, for ever.
@export_range(0.05, 10.0, 0.05, "suffix:s") var time := 0.5
@export var hurts := false
@export var animation: StringName
## Played as the row begins; leave it empty for a quiet row.
@export var sound: AudioStream
```

`scripts/thorn_trap.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name ThornTrap
extends Node2D
## A thorn trap whose states are rows of data. It shows each row of
## `phases` for the row's time, with the thorns hurting only in a row that
## says so and the row's sound as it begins, then moves to the next row,
## and after the last back to the first. The code never names a state: a
## new kind of trap is a new list.

## The rows, in order. The same row files serve every trap.
@export var phases: Array[TrapPhase] = []
## How many seconds into its round the trap starts, so that traps side by
## side take turns.
@export var start_offset := 0.0

## The row the trap is in, and how long it has been there.
var phase_index := 0
var time_in_phase := 0.0

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _hitbox: Area2D = $Hitbox
@onready var _sound: AudioStreamPlayer2D = $Sound


func _ready() -> void:
	_enter(0)
	_run(start_offset)


func _physics_process(delta: float) -> void:
	_run(delta)


## The row the trap is in.
func phase() -> TrapPhase:
	return phases[phase_index]


# Moves the trap's clock on by `seconds`, through as many rows as that takes.
func _run(seconds: float) -> void:
	time_in_phase += seconds
	while time_in_phase >= phase().time:
		time_in_phase -= phase().time
		_enter((phase_index + 1) % phases.size())


func _enter(index: int) -> void:
	phase_index = index
	_sprite.play(phase().animation)
	_hitbox.set_deferred(&"monitoring", phase().hurts)
	if phase().sound != null:
		_sound.stream = phase().sound
		_sound.play()
```

**Why it works:**

- **The rows are the states; the script only plays them.**
  `thorn_trap.gd` never names a state. It knows which row it is in and
  for how long; the row says what to show, what to play and whether the
  thorns hurt.
  So a new state, or a new kind of trap, is new rows in the Inspector, not
  new code: `DoubleTrap` is the same script with six rows.
- **One file, every trap.** All the traps point at the same four row
  files, so a change to `out.tres` reaches every one of them. What each
  trap has of its own is which rows it uses, in what order, and its
  **Start Offset**.
- **The offset makes the rhythm.** `_ready()` runs the trap's clock on by
  its offset before the first frame, and the `while` in `_run()` steps
  through as many rows as that takes. The three traps run the same
  2.4-second round, started 0, 0.4 and 0.8 seconds in, so their thorns
  rise in turn, right to left, and when the left one sinks there is
  about a second to get through.
- **When a table fits.** Every trap state does the same thing: show a
  picture, wait, maybe hurt. A row of values says all there is to say
  about it. The log's states each do something different on the way in
  (a sound, the shape off, hiding), so the log stays an enum; the hero's
  states each read the buttons in their own way, so they are nodes.
- **Time can't be 0.** A row that took no time would let the `while` go
  round and round within one frame, for ever, and the game would freeze.
  `@export_range` makes the Inspector refuse anything under 0.05 s.

**Screenshot:** ![The low ground past the bank: the hero waits on the left; of the three traps beside them, the left one glints and the middle and right ones have their thorns out](../../docs/img/06/step-22-game.png)

**Checkpoint:** press **F5** and choose **New Game > Slot 1**.

1. Cross the pit and climb onto the bank: the trap there glints, then its
   thorns snap up twice before they rest.
2. Drop off the far side of the bank and stand left of the three traps.
   Each glints and ticks before its thorns whoosh up, right to left. As
   soon as the left one's thorns sink, walk right: you pass all three
   unhurt.
3. Walk in while the right one glints: its thorns catch you. HURT, and a
   heart goes.
4. Open `data/traps/out.tres`, set **Time** to 1.2, and play again: every
   trap's thorns, the double trap's too, stay out twice as long. Set it
   back to 0.6.

**If it goes wrong:**

- *"Invalid access to property or key 'animation' on a base object of
  type 'Nil'." in `thorn_trap.gd` as the level starts.* A trap's
  **Phases** is empty, or one of its elements is: give every element a
  row file.
- *"There is no animation with name 'otu'."* A row's **Animation** must be
  one of the trap's own: `hidden`, `warning`, `out` or `retract`.
- *The thorns come out but never hurt.* The `Hitbox` needs **Mask** 4
  (`hero_hurt`), and `out.tres` needs **Hurts** on.

**Solution:** [solutions/step-22/](solutions/step-22/)

### Step 23: The thornback: the hero's machine, a new body

**Goal:** build a forest beast from the hero's own `StateMachine` and
`State` classes: it patrols, notices the hero, charges, is dazed when it
runs into a wall, and falls to three sword hits, landed only while it is
dazed.

**Nodes and settings:**

1. **Its states' base.** In the FileSystem dock, right-click `scripts`,
   choose **Create New > Script**, set **Inherits** to `State`, and name it
   `thornback_state.gd`. Replace its text with the code below. It is to
   the thornback what `HeroState` is to the hero.
2. **The body.** Make a new scene with a **CharacterBody2D** root named
   `Thornback`. Set its **Collision > Layer** to 3 (`enemies`) only and
   **Mask** to 1 (`world`) only: it stands on the ground, and the hero
   walks through it. Give it these children:

   | Node | Type | Settings |
   | --- | --- | --- |
   | `Shape` | CollisionShape2D | **Shape** a new RectangleShape2D, **Size** (24, 16); **Position** (0, −8) |
   | `Flip` | Node2D | nothing: the script turns it round |
   | `Flip/Sprite` | AnimatedSprite2D | **Sprite Frames** `assets/art/forest_thornback.tres`, **Animation** `walk`, **Offset** (0, −14) |
   | `Flip/Sight` | RayCast2D | **Position** (8, −10), **Target Position** (96, 0), **Collision Mask** 1 and 2 (`world`, `hero`) |
   | `Flip/Ledge` | RayCast2D | **Position** (14, −2), **Target Position** (0, 12); **Collision Mask** 1, as it comes |
   | `Flip/Horns` | Area2D, with `scripts/hitbox.gd` | **Heavy** on; **Monitoring** off, **Monitorable** off; **Collision > Layer** none, **Mask** 4 (`hero_hurt`) only |
   | `Flip/Horns/Shape` | CollisionShape2D | **Shape** a new RectangleShape2D, **Size** (10, 10); **Position** (14, −8) |
   | `Effect` | AnimatedSprite2D | **Sprite Frames** `assets/art/forest_effects.tres`, **Animation** `stars`, **Position** (0, −24), **Visible** off |
   | `Hurtbox` | Area2D, with `scripts/hurtbox.gd` | **Monitoring** off; **Collision > Layer** 5 (`enemy_hurt`) only, **Mask** none |
   | `Hurtbox/Shape` | CollisionShape2D | **Shape** a new RectangleShape2D, **Size** (24, 18); **Position** (0, −9) |
   | `Sound` | AudioStreamPlayer | **Bus** `SFX` |

   The sheet is drawn facing right, with the feet on row 30 of each
   32-pixel frame: the offset puts them on the origin. Everything that
   must turn with the beast, its eyes, its feet and its horns, goes under
   `Flip`.

   ![The thornback's scene with Hurtbox folded and Machine boxed; the Scene dock lists Shape, Flip with Sprite, Sight, Ledge and Horns, Effect, Sound and Machine with Patrol, Notice and Charge (selected); the Inspector boxes Charge's Goes To, unfolded with Dazed and Patrol, Time Limit 1.6 and Fallback Patrol](../../docs/img/06/step-23.png)
3. **The machine.** Add a **Node** child of `Thornback` named `Machine`,
   below `Sound`, and attach `scripts/state_machine.gd` to it. Add six
   **Node** children of `Machine`: `Patrol`, `Notice`, `Charge`, `Dazed`,
   `Hurt` and `Dead`. Make a folder `scripts/thornback_states/` and attach
   a new script to each state there (`patrol.gd`, `notice.gd` and so on),
   with **Inherits** set to `ThornbackState`. Fill in each state's rules:

   | State | Goes To | Time Limit | Fallback |
   | --- | --- | --- | --- |
   | Patrol | Notice | 0 | |
   | Notice | Charge | 0.6 | Patrol |
   | Charge | Dazed, Patrol | 1.6 | Patrol |
   | Dazed | Patrol, Hurt, Dead | 1.6 | Patrol |
   | Hurt | Patrol | 0.4 | Patrol |
   | Dead | (none) | 0 | |

   Select `Machine` and set **Initial State** to `Patrol`. Leave **From
   Anywhere** empty: here, only Dazed may be hurt.
4. Attach a new script, `res://scripts/thornback.gd`, to `Thornback`, and
   replace its text and each state's with the code below. Save the scene
   as `res://scenes/thornback.tscn`.

   ![The thornback zoomed out, with Sight and Ledge boxed in the Scene dock: Sight's arrow runs 96 pixels ahead at the height of its eyes, Ledge's points down just ahead of its front feet; the Inspector boxes Sight's Target Position (96, 0) and Collision Mask 1 and 2](../../docs/img/06/step-23-rays.png)
5. **Into the forest.** Open `forest_1.tscn` and drag
   `scenes/thornback.tscn` onto `Level`, above `Dummy`. Set its
   **Position** to (320, 128): the floor between the pit and the raised
   bank, with the pit's edge on one side and the bank's face on the other.

**Code:** `scripts/thornback_state.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name ThornbackState
extends State
## A state of the thornback: a State that knows its body, as HeroState
## knows the hero.

@onready var thornback := owner as Thornback


## Asked when the sword reaches the thornback in this state. True means
## the thorns turn it aside, which they do unless the state says not.
func block(_from: Vector2) -> bool:
	return true
```

`scripts/thornback.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Thornback
extends CharacterBody2D
## A forest beast that patrols, notices the hero and charges. Its states are
## nodes under Machine, run by the same StateMachine and State classes as
## the hero's. This script holds what they share: moving, turning, what it
## sees and feels, and what a hit does.

## Emitted once, when the third hit beats it.
@warning_ignore("unused_signal")
signal beaten

const GRAVITY := 700.0
const MAX_HEALTH := 3
const CLANK_SOUND := preload("res://assets/audio/sfx_guard.wav")

## Which way it faces at the start: 1 right, -1 left.
@export_enum("Left:-1", "Right:1") var facing := -1

var health := MAX_HEALTH
## 1 when the last hit came from the left, -1 from the right.
var knock_direction := 1.0

@onready var _machine: StateMachine = $Machine
@onready var _flip: Node2D = $Flip
@onready var _sprite: AnimatedSprite2D = $Flip/Sprite
@onready var _sight: RayCast2D = $Flip/Sight
@onready var _ledge: RayCast2D = $Flip/Ledge
@onready var _horns: Area2D = $Flip/Horns
@onready var _effect: AnimatedSprite2D = $Effect
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	_flip.scale.x = facing
	_hurtbox.hit.connect(_on_hurtbox_hit)
	_effect.animation_finished.connect(_effect.hide)


func _physics_process(delta: float) -> void:
	# The machine runs the current state; then the body moves.
	_machine.physics_update(delta)
	velocity.y += GRAVITY * delta
	move_and_slide()


## Walks the way it faces at `speed` pixels per second; 0 stands still.
func walk(speed: float) -> void:
	velocity.x = facing * speed


## Turns round. Everything under Flip, the eyes and horns too, turns with it.
func turn() -> void:
	facing = -facing
	_flip.scale.x = facing


## The hero is in front, in sight, with no wall between.
func sees_hero() -> bool:
	return _sight.is_colliding() and _sight.get_collider() is Hero


## The ground ends just ahead.
func at_ledge() -> bool:
	return is_on_floor() and not _ledge.is_colliding()


## It has run into something solid ahead.
func at_wall() -> bool:
	return is_on_wall() and signf(get_wall_normal().x) == -facing


func play(animation: StringName) -> void:
	_sprite.play(animation)


func play_sound(sound: AudioStream) -> void:
	_sound.stream = sound
	_sound.play()


## Switches the horns' hitbox on for a charge, off after it.
func horns(on: bool) -> void:
	_horns.set_deferred(&"monitoring", on)


## Shows one of forest_effects' animations over its back: a looping one,
## such as stars, until hide_effect(); any other once.
func show_effect(animation: StringName) -> void:
	_effect.show()
	_effect.play(animation)


func hide_effect() -> void:
	_effect.hide()


func _on_hurtbox_hit(damage: int, from: Vector2, _heavy: bool) -> void:
	if _machine.state.name == &"Dead":
		return
	# The state decides, as the hero's Guard does: the thorns turn the sword
	# aside in every state but Dazed.
	if (_machine.state as ThornbackState).block(from):
		play_sound(CLANK_SOUND)
		show_effect(&"clank")
		return
	health -= damage
	knock_direction = 1.0 if global_position.x >= from.x else -1.0
	_machine.transition_to(&"Dead" if health <= 0 else &"Hurt")
```

`scripts/thornback_states/patrol.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends ThornbackState
## Walks to and fro, turning at walls and ledges, until it sees the hero.

const SPEED := 24.0


func enter(_previous: StringName) -> void:
	thornback.play(&"walk")


func physics_update(_delta: float) -> void:
	if thornback.sees_hero():
		machine.transition_to(&"Notice")
		return
	if thornback.at_wall() or thornback.at_ledge():
		thornback.turn()
	thornback.walk(SPEED)
```

`scripts/thornback_states/notice.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends ThornbackState
## Stops short at the sight of the hero: the moment's warning before a
## charge.

const NOTICE_TIME := 0.5


func enter(_previous: StringName) -> void:
	thornback.walk(0.0)
	thornback.play(&"notice")


func physics_update(_delta: float) -> void:
	if machine.time_in_state >= NOTICE_TIME:
		machine.transition_to(&"Charge")
```

`scripts/thornback_states/charge.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends ThornbackState
## Head down, as fast as it can, horns out, until it runs into a wall (and
## is dazed), comes to a ledge, or runs out of breath.

const SPEED := 150.0
const CHARGE_TIME := 1.5
const CHARGE_SOUND := preload("res://assets/audio/sfx_charge.wav")


func enter(_previous: StringName) -> void:
	thornback.play(&"charge")
	thornback.play_sound(CHARGE_SOUND)
	thornback.horns(true)


func exit() -> void:
	thornback.horns(false)
	thornback.walk(0.0)


func physics_update(_delta: float) -> void:
	if thornback.at_wall():
		machine.transition_to(&"Dazed")
	elif thornback.at_ledge() or machine.time_in_state >= CHARGE_TIME:
		machine.transition_to(&"Patrol")
	else:
		thornback.walk(SPEED)
```

`scripts/thornback_states/dazed.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends ThornbackState
## Seeing stars after running into a wall: the one state in which its
## thorns don't turn the sword aside.

const DAZED_TIME := 1.5
const DAZED_SOUND := preload("res://assets/audio/sfx_stun.wav")


func enter(_previous: StringName) -> void:
	thornback.play(&"dazed")
	thornback.show_effect(&"stars")
	thornback.play_sound(DAZED_SOUND)


func exit() -> void:
	thornback.hide_effect()


func block(_from: Vector2) -> bool:
	return false


func physics_update(_delta: float) -> void:
	if machine.time_in_state >= DAZED_TIME:
		# Away from the wall it ran into.
		thornback.turn()
		machine.transition_to(&"Patrol")
```

`scripts/thornback_states/hurt.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends ThornbackState
## Knocked back by the sword, then round to face whoever struck.

const HURT_TIME := 0.3
const KNOCKBACK := 80.0
const HURT_SOUND := preload("res://assets/audio/sfx_hurt.wav")


func enter(_previous: StringName) -> void:
	thornback.velocity.x = thornback.knock_direction * KNOCKBACK
	thornback.play(&"hurt")
	thornback.show_effect(&"hit")
	thornback.play_sound(HURT_SOUND)


func physics_update(delta: float) -> void:
	thornback.velocity.x = move_toward(thornback.velocity.x, 0.0, KNOCKBACK / HURT_TIME * delta)
	if machine.time_in_state >= HURT_TIME:
		# The hit came from the side it was knocked away from.
		if thornback.facing == thornback.knock_direction:
			thornback.turn()
		machine.transition_to(&"Patrol")
```

`scripts/thornback_states/dead.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends ThornbackState
## Beaten: knocked over, then it fades away. Whoever listens to `beaten`,
## such as the level, hears of it.

const BEATEN_SOUND := preload("res://assets/audio/sfx_beaten.wav")
const FADE_AFTER := 0.8
const FADE_TIME := 0.4


func enter(_previous: StringName) -> void:
	thornback.walk(0.0)
	thornback.play(&"die")
	thornback.play_sound(BEATEN_SOUND)
	thornback.beaten.emit()
	var tween := thornback.create_tween()
	tween.tween_interval(FADE_AFTER)
	tween.tween_property(thornback, "modulate:a", 0.0, FADE_TIME)
	tween.tween_callback(thornback.queue_free)
```

**Why it works:**

- **The same machine, a new body.** `StateMachine` and `State` never name
  the hero: they run whatever states hang under `Machine`, check each
  **Goes To**, watch each **Time Limit**, and keep the history F3 shows.
  `ThornbackState` hands each state its body, as `HeroState` does, and
  `thornback.gd` holds what the states share: walking, turning, seeing and
  feeling, and what a hit does.
- **Rays for eyes and feet.** `Sight` sees the first thing along its line
  among layers 1 and 2: if that is the hero, the hero is in sight; if it
  is a wall, the wall hides them. `Ledge` looks for ground just ahead of
  the front feet: when it finds none, the ground ends there. Both sit
  under `Flip`, so when `turn()` sets its scale to −1 they look the other
  way too.
- **The Goes To lists are the rules of the fight.** Only Dazed may go to
  Hurt or Dead, and every other state's `block()` says yes, so the thorns
  turn the sword aside unless it is dazed. It is the hook the hero's Guard
  uses, with the other default: a hero blocks only while guarding; a
  thornback blocks except while dazed.
- **Its horns are a hitbox, so the hero needs no new code.** Charge
  switches `Horns` on, and as it is **Heavy**, the hero's own hit code
  stuns them; from the front, Guard's `block()` stops it. The beast's body
  is on layer 3, which the hero's mask doesn't include, so it runs right
  through them and on into whatever is behind.
- **It reports, it doesn't reach.** When it is beaten it emits `beaten`
  and frees itself; it knows nothing of the level. In step 25 the level
  listens for that signal to open its gate. Its states emit it, not
  `thornback.gd`, so `signal beaten` has `@warning_ignore("unused_signal")`
  above it, as the hero's `died` has since step 13.

**Screenshot:** ![The floor between the pit and the raised bank: the thornback stands dazed against the bank's face with stars over its back, and the hero, safe on the bank above, faces down at it](../../docs/img/06/step-23-game.png)

**Checkpoint:** press **F5** and choose **New Game > Slot 1**.

1. Walk up to the pit. Across it, the thornback walks its floor. When it
   comes your way and sees you, it stops short and rears, then charges
   with its head down, and stops dead at the pit's edge. While you stay
   in sight it keeps at it.
2. Step back until it loses sight of you: it turns and walks off. Cross
   the log behind it and run past it (you walk through it) toward the
   bank: it sees you ahead, rears and charges. Jump up onto the bank: it
   runs into the bank's face and sees stars.
3. Stay at the bank's edge. From up there it can't see you: when the stars
   clear, it walks to and fro below, turning at the foot of the bank and
   at the pit's edge.
4. Drop down to the foot of the bank, and when it turns your way and
   rears, jump back up. As soon as it is dazed, drop down beside it and
   swing while the stars spin: a hurt cry and a spark, it is knocked back
   and turns to face you. Swing at it at any other time: a clank, and the
   thorns turn the sword.
5. Let a charge catch you from behind: STUN, and a heart goes. Face the
   next one and hold guard: the shield takes it, and the thornback runs on
   past you into the bank.
6. Press **F3**: Thornback Machine has a column of its own. Daze it and
   hit it three times: it rolls over and fades away, and its column goes
   with it.

**If it goes wrong:**

- *"Invalid call. Nonexistent function 'play' in base 'Nil'." in
  `patrol.gd` as the level starts.* `thornback.gd` isn't attached to the
  `Thornback` root. Each state finds its body as `owner as Thornback`,
  which is `null` when the root has no such script.
- *"Thornback Machine: Dazed may not go to Hurt" on every dazed hit, and no
  knock back.* Add `Hurt` to Dazed's **Goes To**.
- *It walks right past you and never charges.* `Sight` needs **Collision
  Mask** 2 (`hero`) as well as 1.
- *It walks off the pit's edge.* `Ledge` must be a child of `Flip`, so it
  turns round with the beast; otherwise, walking left, it feels the
  ground behind it.

**Solution:** [solutions/step-23/](solutions/step-23/)

### Step 24: The hermit: a state stack

**Goal:** add an old hermit who sits and wanders near his home, and give
the state machine a stack, so that noticing the hero, talking to them and
running from a thornback are pushed on top of what he was doing, and he
goes back to it when they end. He talks when the player presses Talk.

**Nodes and settings:**

1. **The machine's stack.** Replace `scripts/state_machine.gd` with the
   code below: it adds `push_state()`, `pop_state()` and the `stack` they
   share. Replace `scripts/state_overlay.gd` too, so F3 shows the stack,
   and `scripts/game.gd`, which remembers whether the hermit has healed the
   hero.
2. **The speech bubble.** Make a new scene with a **Node2D** root named
   `SpeechBubble` and give it these children:

   | Node | Type | Settings |
   | --- | --- | --- |
   | `Panel` | PanelContainer | **Theme** `assets/ui/ui_kit.tres`; **Layout > Anchors Preset** Custom, then **Anchor Offsets** Left −56, Top 0, Right 56, Bottom 0, and **Grow Direction > Vertical** Top |
   | `Panel/Text` | Label | **Text** `Thorns up, swords bounce.` (any line, to see the bubble while you build it); **Autowrap Mode** Word (Smart); **Visible Characters Behavior** Characters After Shaping; **Layout > Custom Minimum Size** (102, 0); **Theme Overrides > Colors > Font Color** `18181a`, **Font Shadow Color** with **A** 0 |
   | `Tail` | Sprite2D | **Texture** `assets/ui/hud_icons.png`; **Offset > Centered** off; **Region** on, **Rect** (40, 0, 8, 8); **Position** (−4, −2) |
   | `More` | Sprite2D | as `Tail`, but **Rect** (32, 0, 8, 8), **Position** (44, −10) and **Visible** off |
   | `Blip` | AudioStreamPlayer | **Stream** `assets/audio/sfx_talk.wav`, **Bus** `SFX` |

   The Panel sits on the bubble's origin and grows up from it as a line
   wraps; the tail hangs below the origin, pointing down at the speaker.
   The Text's minimum width is the Panel's 112 pixels less its margins: a
   Label that wraps inside a container needs one, and the editor warns
   until it has it.

   ![The speech bubble's scene with Panel selected and boxed in the Scene dock; the Inspector boxes Anchors Preset Custom, Anchor Offsets Left -56, Top 0, Right 56, Bottom 0, and Grow Direction Vertical Top](../../docs/img/06/step-24-layout.png)
3. **The bubble's frame.** Select `Panel` and open **Theme Overrides >
   Styles**. Next to **Panel**, choose **New StyleBoxTexture**, then click
   it to open it: **Texture** `assets/ui/hud_icons.png`, **Sub-Region >
   Rect** (0, 16, 24, 24), all four **Texture Margins** 5, and **Content
   Margins** Left 5, Top 4, Right 5, Bottom 5. Attach a new script,
   `res://scripts/speech_bubble.gd`, to `SpeechBubble`, replace its text
   with the code below, and save the scene as
   `res://scenes/speech_bubble.tscn`.

   ![The speech bubble's StyleBoxTexture open in the Inspector, with Panel boxed in the Scene dock: Texture hud_icons.png, Texture Margins all 5 and Sub-Region Rect (0, 16, 24, 24) are boxed, and the 2D view shows the white bubble with its dark border and the tail below](../../docs/img/06/step-24-bubble.png)
4. **His states' base.** Make `scripts/hermit_state.gd`, inheriting
   `State`, as you made `thornback_state.gd` in step 23, and replace its
   text with the code below.
5. **The hermit.** Make a new scene with a **CharacterBody2D** root named
   `Hermit`. Set its **Collision > Layer** to none and **Mask** to 1
   (`world`) only: he stands on the ground, and nothing bumps into him.
   Give it these children:

   | Node | Type | Settings |
   | --- | --- | --- |
   | `Shape` | CollisionShape2D | **Shape** a new RectangleShape2D, **Size** (10, 24); **Position** (0, −12) |
   | `Doll` | Node2D, with `scripts/doll.gd` | nothing: the animations set its page and cell |
   | `Doll/Body`, `Robe`, `Cloak`, `Beard`, `Hood`, `Staff` | Sprite2D, in that order | **Texture** `assets/art/char_hermit_p1_0bas_body_v01.png`, `_1out_robe_`, `_2clo_clok_`, `_4har_bard_`, `_5hat_hood_` and `_6tla_staf_` in turn; each **Hframes** 8, **Vframes** 8, **Offset** (0, −12), as the hero's layers |
   | `Doll/Ledge` | RayCast2D | **Position** (8, −2), **Target Position** (0, 12) |
   | `Animator` | AnimationPlayer | load the library `assets/art/char_hermit_animations.tres` and make it **[Global]**, as in step 8; select `sit` and click **Autoplay on Load** |
   | `Near` | Area2D | **Monitorable** off; **Collision > Layer** none, **Mask** 2 (`hero`) only |
   | `Near/Shape` | CollisionShape2D | **Shape** a new CircleShape2D, **Radius** 24; **Position** (0, −12) |
   | `Danger` | Area2D | **Monitorable** off; **Collision > Layer** none, **Mask** 3 (`enemies`) only |
   | `Danger/Shape` | CollisionShape2D | **Shape** a new CircleShape2D, **Radius** 88; **Position** (0, −12) |
   | `Bubble` | `scenes/speech_bubble.tscn`, instanced | **Position** (0, −38) |
   | `TalkPrompt` | `shell/prompt_hint.tscn`, instanced | **Action** `talk`, **Text** `Talk`; **Alignment** Center; **Theme** `assets/ui/ui_kit.tres`; **Layout > Anchors Preset** Custom, then **Anchor Offsets** Left −24, Top −50, Right 24, Bottom −36, and **Grow Direction** Horizontal Both, Vertical Top; **Visible** off |
   | `Effect` | AnimatedSprite2D | **Sprite Frames** `assets/art/forest_effects.tres`, **Animation** `heal`; **Visibility > Top Level** on, **Visible** off |
   | `Sound` | AudioStreamPlayer | **Bus** `SFX` |

   His sheets have the hero's layout: 64-pixel frames, the feet 12 pixels
   below each frame's middle. `Near` is how close the hero comes before
   he notices them; `Danger`, how close a thornback comes before he runs.
   `TalkPrompt` is the shell's button prompt, the one the pause menu uses:
   it shows **E**, or the controller's top button, whichever the player
   used last, and follows a new binding from **Options > Controls**.
6. **His machine.** Add a **Node** child of `Hermit` named `Machine`, below
   `Sound`, with `scripts/state_machine.gd`, and five **Node** children:
   `Sit`, `Wander`, `Notice`, `Talk` and `Flee`. Attach a new script to
   each, in a new folder `scripts/hermit_states/`, with **Inherits** set to
   `HermitState`. Fill in their rules:

   | State | Goes To | Time Limit | Fallback |
   | --- | --- | --- | --- |
   | Sit | Wander, Notice, Flee | 6.5 | Wander |
   | Wander | Sit, Notice, Flee | 4.5 | Sit |
   | Notice | Talk, Flee | 0 (none) | |
   | Talk | Flee | 20 | |
   | Flee | (none) | 15 | |

   Set `Machine`'s **Initial State** to `Sit`. Notice, Talk and Flee are
   pushed, so their **Fallback** stays empty. Notice waits for the player,
   who may take as long as they like, so it has no **Time Limit**.

   ![The hermit's scene zoomed out with Doll folded and Machine boxed: the 2D view shows the hermit inside his small Near circle and his large Danger circle, his bubble above him, and the Inspector boxes Talk's Goes To (Flee), Time Limit 20 and its empty Fallback](../../docs/img/06/step-24.png)
7. Attach a new script, `res://scripts/hermit.gd`, to `Hermit`, replace
   its text and each state's with the code below, and save the scene as
   `res://scenes/hermit.tscn`.
8. **Into the forest.** Open `forest_1.tscn` and drag `scenes/hermit.tscn`
   onto `Level`, above `Dummy`. Set its **Position** to (204, 128): the
   floor between the dummy and the pit, where a thornback at the pit's far
   edge is just inside his `Danger` circle.

**Code:** `scripts/state_machine.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name StateMachine
extends Node
## Holds a set of states, its children, and knows which one is current. Its
## owner calls physics_update() each physics frame, and the machine passes
## the call on to the current state, and to no other.
##
## A state can be the child of another, its parent state. The current state
## is always one without children of its own; its parents run after it,
## sharing what their children have in common, and lend it their rules.
##
## It also keeps the rules: a state may only go to the states on its list,
## a state that outstays its time limit is sent to its fallback, and the
## last few states are kept, with their times, for the F3 overlay.
##
## And it can remember: push_state() goes to a state but keeps the one it
## left on a stack, and pop_state() goes back to it.

## Emitted after every change of state, with the new state's name.
signal state_changed(state_name: StringName)

## How many states the history keeps, the current one included.
const HISTORY_SIZE := 8
## The deepest the stack may go, the current state included. A stack that
## keeps growing is a bug, as a state that never ends is.
const MAX_DEPTH := 3

## The state the machine starts in.
@export var initial_state: State
## States that any state may go to, on top of each state's own list: the
## hero can be hurt whatever it is doing.
@export var from_anywhere: Array[StringName] = []

## The current state.
var state: State
## How long the machine has been in the current state, in seconds.
var time_in_state := 0.0
## The last states, oldest first, each as {"name": ..., "time": seconds};
## the last one is the current state.
var history: Array[Dictionary] = []
## The states push_state() left, waiting to be gone back to, oldest first.
var stack: Array[State] = []

# Every state below the machine, at any depth, by name.
var _states: Dictionary[StringName, State] = {}


func _ready() -> void:
	# The overlay finds every machine through this group, not a node path.
	add_to_group(&"state_machines")
	for child in get_children():
		_gather(child as State)
	# The states use their owner's nodes, which are ready only once the
	# owner is: the owner's _ready() runs after its children's.
	await owner.ready
	_change(initial_state)


## A name for warnings and the overlay, such as "Hero Machine".
func title() -> String:
	return "%s %s" % [owner.name, name]


## Runs the current state for one physics frame.
func physics_update(delta: float) -> void:
	if state == null:
		return
	time_in_state += delta
	history[-1]["time"] = time_in_state
	# The watchdog. A state that outstays its limit is a bug: say so, and
	# send the state to its fallback, whatever its list says. A state with
	# no limit of its own has its parent's. A pushed state with no fallback
	# goes back to the state below it.
	for layer in layers(state):
		if layer.time_limit > 0.0:
			if time_in_state > layer.time_limit:
				var back := layer.fallback == &"" and not stack.is_empty()
				push_warning("%s: %s lasted over its limit of %.2f s; going to %s" % [
						title(), state.name, layer.time_limit,
						stack.back().name if back else layer.fallback])
				if back:
					pop_state()
				else:
					_change(_states[layer.fallback])
				return
			break
	# The state has the first say, then its parents: once any of them
	# changes the state, the rest wait for next frame.
	var current := state
	for layer in layers(current):
		layer.handle_input()
		if state != current:
			return
	for layer in layers(current):
		layer.physics_update(delta)
		if state != current:
			return


## Leaves the current state and enters the one named `target`, if the
## current state or one of its parents may go there, and `target` is ready
## to be entered.
func transition_to(target: StringName) -> void:
	if not _may_go(target):
		return
	var next := _states[target]
	if next.can_enter():
		_change(next)


## Goes to the state named `target`, as transition_to() does, but puts the
## state it leaves on the stack, so pop_state() can go back to it.
func push_state(target: StringName) -> void:
	if not _may_go(target):
		return
	if stack.size() + 1 >= MAX_DEPTH:
		push_warning("%s: the stack is full; %s isn't pushed on %s" % [title(), target, state.name])
		return
	var next := _states[target]
	if next.can_enter():
		stack.append(state)
		_change(next)


## Leaves the current state and goes back to the last one push_state() left.
## That state is entered again, with the state it comes back from as
## `previous`.
func pop_state() -> void:
	if stack.is_empty():
		push_warning("%s: %s has nothing below it to go back to" % [title(), state.name])
		return
	_change(stack.pop_back())


# Whether the current state, or one of its parents, may go to `target`. If
# not, it says so.
func _may_go(target: StringName) -> bool:
	var allowed := target in from_anywhere
	for layer in layers(state):
		allowed = allowed or target in layer.goes_to
	if not allowed:
		push_warning("%s: %s may not go to %s" % [title(), state.name, target])
	return allowed


## A state and its parent states, the state first.
func layers(of: State) -> Array[State]:
	var chain: Array[State] = []
	var node: Node = of
	while node is State:
		chain.append(node as State)
		node = node.get_parent()
	return chain


func _gather(found: State) -> void:
	found.machine = self
	_states[found.name] = found
	# Its children, if it is a parent state. Other nodes below a state,
	# such as a timer, aren't states.
	for child in found.get_children():
		if child is State:
			_gather(child as State)


func _change(next: State) -> void:
	var previous := &""
	if state != null:
		previous = state.name
		state.exit()
	state = next
	time_in_state = 0.0
	history.append({"name": state.name, "time": 0.0})
	if history.size() > HISTORY_SIZE:
		history.pop_front()
	state.enter(previous)
	state_changed.emit(state.name)
```

`scripts/state_overlay.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends CanvasLayer
## A developer's view of the state machines in the level. F3 shows each
## machine's last eight states with how long each lasted, one column per
## machine; the line marked ">" is the state it is in now, and any lines
## after it, "under:", are states pushed down its stack.

@onready var _columns: HBoxContainer = $Columns

# One label per machine, by the machine's instance ID, made the first time
# the machine is seen.
var _labels: Dictionary[int, Label] = {}


func _process(_delta: float) -> void:
	if OS.is_debug_build() and Input.is_action_just_pressed(&"show_states"):
		visible = not visible
	if not visible:
		return
	var seen: Array[int] = []
	for machine: StateMachine in get_tree().get_nodes_in_group(&"state_machines"):
		var id := machine.get_instance_id()
		seen.append(id)
		if not _labels.has(id):
			_labels[id] = _new_column()
		_labels[id].text = _describe(machine)
	# A machine that is gone, such as a beaten enemy's, loses its column.
	for id: int in _labels.keys():
		if id not in seen:
			_labels[id].queue_free()
			_labels.erase(id)


func _new_column() -> Label:
	var label := Label.new()
	label.add_theme_color_override(&"font_shadow_color", Color.BLACK)
	# Each column starts at the top, however short it is.
	label.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_columns.add_child(label)
	return label


func _describe(machine: StateMachine) -> String:
	var lines: PackedStringArray = [machine.title()]
	for i in machine.history.size():
		var entry := machine.history[i]
		var mark := ">" if i == machine.history.size() - 1 else " "
		lines.append("%s %s %.2f" % [mark, entry["name"], entry["time"]])
	# The states a stack machine will go back to, the next one first.
	for i in range(machine.stack.size() - 1, -1, -1):
		lines.append("  under: %s" % machine.stack[i].name)
	return "\n".join(lines)
```

`scripts/game.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the hero's health, the
## level reached and the checkpoint reached in it, and whether the hermit
## has healed the hero. An autoload, reached as Game.

## Emitted when the hero's health changes, with the new health.
signal health_changed(health: int)

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The hero's hearts when full.
const MAX_HEALTH := 5
## How many levels the forest has.
const LEVELS := 3


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: full health, at the start of the first level.
	Saves.defaults = {"health": MAX_HEALTH, "level": 1, "checkpoint": 0, "healed": false}


## The hero's hearts, from 0 to MAX_HEALTH.
func health() -> int:
	# JSON has one kind of number, so a loaded save holds 5.0, not 5.
	return int(Saves.state.get("health", MAX_HEALTH))


## Sets the hero's hearts, kept between 0 and MAX_HEALTH.
func set_health(value: int) -> void:
	Saves.state["health"] = clampi(value, 0, MAX_HEALTH)
	health_changed.emit(health())


## The level reached: 1 to LEVELS.
func level() -> int:
	return int(Saves.state.get("level", 1))


## The checkpoint reached in that level: 0 is the level's start.
func checkpoint() -> int:
	return int(Saves.state.get("checkpoint", 0))


## Records a checkpoint. A later level always counts; in the same level, an
## earlier checkpoint never replaces a later one.
func reach(level_number: int, checkpoint_number: int) -> void:
	if level_number > level() or (level_number == level() and checkpoint_number > checkpoint()):
		Saves.state["level"] = level_number
		Saves.state["checkpoint"] = checkpoint_number


## Whether the hermit has healed the hero yet: he does it once a run. A save
## from before the hermit has no "healed", and reads as false, so the
## save's version can stay 1.
func healed() -> bool:
	return bool(Saves.state.get("healed", false))


## Records that the hermit's heal is used.
func use_heal() -> void:
	Saves.state["healed"] = true
```

`scripts/speech_bubble.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name SpeechBubble
extends Node2D
## A speech bubble over someone's head. say() types a line out a letter at
## a time, with a blip every other letter; done() tells when all of it
## shows, and the arrow in the corner says another line follows.

## How fast the letters appear.
const LETTERS_PER_SECOND := 30.0

# Letters shown so far, with the part of the next one.
var _typed := 0.0
var _more := false

@onready var _text: Label = $Panel/Text
@onready var _arrow: Sprite2D = $More
@onready var _blip: AudioStreamPlayer = $Blip


func _ready() -> void:
	hide()


## Shows `line`, typed out from its first letter. `more` shows the arrow
## once the line is all there.
func say(line: String, more := false) -> void:
	_text.text = line
	_text.visible_characters = 0
	_typed = 0.0
	_more = more
	_arrow.hide()
	show()


## True once the whole line shows.
func done() -> bool:
	return _text.visible_characters >= _text.get_total_character_count()


func close() -> void:
	hide()


func _process(delta: float) -> void:
	if not visible or done():
		return
	_typed += LETTERS_PER_SECOND * delta
	var letters := mini(int(_typed), _text.get_total_character_count())
	if letters > _text.visible_characters:
		# A voice: a blip every other letter, never twice at the same pitch.
		if letters % 2 == 0:
			_blip.pitch_scale = randf_range(0.9, 1.3)
			_blip.play()
		_text.visible_characters = letters
	if done():
		_arrow.visible = _more
```

`scripts/hermit_state.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name HermitState
extends State
## A state of the hermit: a State that knows his body, as HeroState knows
## the hero's.

@onready var hermit := owner as Hermit
```

`scripts/hermit.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hermit
extends CharacterBody2D
## An old hermit of the forest. He sits and wanders near his home. Noticing
## the hero, talking to them and fleeing from thornbacks are pushed on top
## of that, on his machine's stack, so when they end he goes back to what
## he was doing. This script holds what his states share.

const GRAVITY := 700.0
const HEAL_SOUND := preload("res://assets/audio/sfx_heal.wav")
## His last line, when the hero is hurt and he hasn't healed them yet.
const HEAL_LINE := "You're hurt. Hold still... There, good as new."

## What he tells the hero, a bubble each.
@export var hints: PackedStringArray = [
	"Thorns up, swords bounce. Let it charge a wall, then strike!",
	"Don't stand about on the log over the pit.",
]
## How far from home he wanders, either way, in pixels.
@export var wander_range := 16.0

## Where he lives: where the level put him.
var home := Vector2.ZERO
## 1 when he faces right, -1 left.
var facing := 1
## Whom he talks to: the hero, once they have come near.
var hero: Node2D

# The hero has come near and he hasn't greeted them yet. He does as soon as
# nothing is on his stack: at once if he is sitting or wandering, after the
# flight if a thornback had him running.
var _to_greet := false

@onready var bubble: SpeechBubble = $Bubble
## What to press to talk to him, shown over his head while he waits for it.
@onready var talk_prompt: PromptHint = $TalkPrompt
@onready var _machine: StateMachine = $Machine
@onready var _doll: Node2D = $Doll
@onready var _ledge: RayCast2D = $Doll/Ledge
@onready var _animator: AnimationPlayer = $Animator
@onready var _near: Area2D = $Near
@onready var _danger: Area2D = $Danger
@onready var _effect: AnimatedSprite2D = $Effect
@onready var _sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	home = global_position
	_near.body_entered.connect(_on_near_body_entered)
	_near.body_exited.connect(_on_near_body_exited)
	_danger.body_entered.connect(_on_danger_body_entered)
	_effect.animation_finished.connect(_effect.hide)


func _physics_process(delta: float) -> void:
	if _to_greet and _machine.stack.is_empty():
		_to_greet = false
		_machine.push_state(&"Notice")
	_machine.physics_update(delta)
	velocity.y += GRAVITY * delta
	move_and_slide()


## Walks the way he faces at `speed` pixels per second; 0 stands still.
func walk(speed: float) -> void:
	velocity.x = facing * speed


## Turns to face the point `x` along the ground.
func face(x: float) -> void:
	if x != global_position.x:
		facing = 1 if x > global_position.x else -1
	_doll.scale.x = facing


## A wall ahead, or the ground ending.
func blocked() -> bool:
	return is_on_wall() or (is_on_floor() and not _ledge.is_colliding())


func away_from_home() -> bool:
	return absf(global_position.x - home.x) > wander_range


## The nearest thornback inside his Danger circle, or null.
func nearest_thornback() -> Node2D:
	var nearest: Node2D = null
	for body in _danger.get_overlapping_bodies():
		if body is Thornback and (nearest == null
				or global_position.distance_to(body.global_position)
				< global_position.distance_to(nearest.global_position)):
			nearest = body
	return nearest


func hero_distance() -> float:
	return INF if hero == null else global_position.distance_to(hero.global_position)


## The lines of one talk: his hints, and the heal if the hero is hurt and
## he still has it to give.
func talk_lines() -> PackedStringArray:
	var lines := hints.duplicate()
	if Game.health() < Game.MAX_HEALTH and not Game.healed():
		lines.append(HEAL_LINE)
	return lines


## Heals the hero to full, once a run; after that it does nothing.
func heal() -> void:
	if Game.healed():
		return
	Game.set_health(Game.MAX_HEALTH)
	Game.use_heal()
	_sound.stream = HEAL_SOUND
	_sound.play()
	_effect.global_position = hero.global_position + Vector2(0, -14)
	_effect.show()
	_effect.play(&"heal")


func play(animation_name: StringName) -> void:
	_animator.clear_queue()
	_animator.play(animation_name)


## Plays `first` once, then `then`.
func play_then(first: StringName, then: StringName) -> void:
	play(first)
	_animator.queue(then)


## The animation playing now.
func animation() -> StringName:
	return _animator.current_animation


func _on_near_body_entered(body: Node2D) -> void:
	if body is Hero:
		hero = body
		_to_greet = true


# Gone before he could greet them: no greeting. Back again: a new one.
func _on_near_body_exited(body: Node2D) -> void:
	if body is Hero:
		_to_greet = false


func _on_danger_body_entered(body: Node2D) -> void:
	if body is Thornback and _machine.state.name != &"Flee":
		_machine.push_state(&"Flee")
```

`scripts/hermit_states/sit.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HermitState
## Sitting, for three to six seconds, then off for a wander. Back from
## fleeing and far from home, he gets straight up to walk home.

const SHORTEST := 3.0
const LONGEST := 6.0

var _length := 0.0


func enter(_previous: StringName) -> void:
	hermit.walk(0.0)
	hermit.play(&"sit")
	_length = randf_range(SHORTEST, LONGEST)


func physics_update(_delta: float) -> void:
	if hermit.away_from_home() or machine.time_in_state >= _length:
		machine.transition_to(&"Wander")
```

`scripts/hermit_states/wander.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HermitState
## A slow walk to a spot near home, or to home itself when he is far from
## it, for at most four seconds; then he sits again.

const SPEED := 20.0
const LONGEST := 4.0

# Where he is walking to, along x.
var _to := 0.0


func enter(previous: StringName) -> void:
	if hermit.away_from_home():
		_to = hermit.home.x
	else:
		_to = hermit.home.x + randf_range(-hermit.wander_range, hermit.wander_range)
	hermit.face(_to)
	if previous == &"Sit":
		hermit.play_then(&"stand_up", &"walk")
	else:
		hermit.play(&"walk")


func exit() -> void:
	hermit.walk(0.0)


func physics_update(_delta: float) -> void:
	if absf(_to - hermit.global_position.x) < 1.0 or hermit.blocked() \
			or machine.time_in_state >= LONGEST:
		machine.transition_to(&"Sit")
	elif hermit.animation() == &"walk":
		hermit.walk(SPEED)
	else:
		# Still getting up.
		hermit.walk(0.0)
```

`scripts/hermit_states/notice.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HermitState
## Pushed when the hero comes near: a start at the sight of them, then he
## waits, with the talk prompt over his head, until the player presses talk.
## The hero walking off ends it, and he goes back to what he was doing.

const NOTICE_TIME := 0.4
## Further than this from him, and the hero has walked off, as in Talk.
const WALK_AWAY := 48.0


func enter(_previous: StringName) -> void:
	hermit.walk(0.0)
	hermit.face(hermit.hero.global_position.x)
	hermit.play_then(&"notice", &"idle")


func exit() -> void:
	hermit.talk_prompt.hide()


func physics_update(_delta: float) -> void:
	if hermit.hero_distance() > WALK_AWAY:
		machine.pop_state()
		return
	if machine.time_in_state < NOTICE_TIME:
		return
	# The player decides when to talk, so Notice has no Time Limit.
	hermit.talk_prompt.show()
	if Input.is_action_just_pressed(&"talk"):
		# Talk takes Notice's place on top of the stack.
		machine.transition_to(&"Talk")
```

`scripts/hermit_states/talk.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HermitState
## Talking to the hero, a bubble at a time, until the lines run out or the
## hero walks off. Then he goes back to whatever he was doing: the state
## below on the stack.

## How long a line stays once it is all there.
const READ_TIME := 2.0
## Further than this from him, and the hero has walked off.
const WALK_AWAY := 48.0

var _lines: PackedStringArray = []
var _line := 0
var _read_for := 0.0


func enter(previous: StringName) -> void:
	hermit.walk(0.0)
	hermit.play(&"talk")
	# Back from fleeing, he picks up where he was; otherwise from the top.
	if previous != &"Flee":
		_lines = hermit.talk_lines()
		_line = 0
	_say()


func exit() -> void:
	hermit.bubble.close()


func physics_update(delta: float) -> void:
	if hermit.hero_distance() > WALK_AWAY:
		machine.pop_state()
		return
	if not hermit.bubble.done():
		return
	if _lines[_line] == Hermit.HEAL_LINE:
		hermit.heal()
	_read_for += delta
	if _read_for < READ_TIME:
		return
	_line += 1
	if _line < _lines.size():
		_say()
	else:
		machine.pop_state()


func _say() -> void:
	_read_for = 0.0
	hermit.face(hermit.hero.global_position.x)
	hermit.bubble.say(_lines[_line], _line < _lines.size() - 1)
```

`scripts/hermit_states/flee.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HermitState
## Pushed when a thornback comes near: away from it as fast as his legs go,
## until none has been near for two seconds. Then he goes back to whatever
## he was doing.

const SPEED := 60.0
const SAFE_TIME := 2.0

var _safe_for := 0.0


func enter(_previous: StringName) -> void:
	_safe_for = 0.0
	hermit.play(&"flee")


func exit() -> void:
	hermit.walk(0.0)


func physics_update(delta: float) -> void:
	var thornback := hermit.nearest_thornback()
	if thornback == null:
		# Catching his breath.
		hermit.walk(0.0)
		hermit.play(&"idle")
		_safe_for += delta
		if _safe_for >= SAFE_TIME:
			machine.pop_state()
		return
	_safe_for = 0.0
	# Away from it; with a wall or a drop that way, he cowers.
	hermit.face(2.0 * hermit.global_position.x - thornback.global_position.x)
	hermit.play(&"flee")
	hermit.walk(0.0 if hermit.blocked() else SPEED)
```

**Why it works:**

- **A push remembers where it came from.** `push_state()` changes state as
  `transition_to()` does, with the same Goes To check, but first puts the
  state it leaves on `stack`. `pop_state()` takes the top one off and goes
  back to it. Sit and Wander never need to know about talking or fleeing:
  whatever he was doing waits underneath, and whatever pushed on top ends
  with one `pop_state()`.
- **Going back is entering again.** A popped-to state's `enter()` runs as
  usual, with the state it comes back from as `previous`. Wander sees
  `Sit` and stands up first; Talk sees `Flee` and keeps its place in the
  lines instead of starting over. Notice hands over to Talk with
  `transition_to()`, so Talk takes Notice's place on top of the same
  stack, and Talk's last `pop_state()` goes back below both.
- **Empty Fallback means "go back".** The watchdog still guards every
  state: a pushed state that outstays its limit, with no Fallback, is
  popped instead of sent somewhere fixed. `MAX_DEPTH` is the other guard:
  a stack that keeps growing is a bug, as a state that never ends is, so a
  third push is refused with a warning: three states deep is the most.
- **He greets a hero once a visit.** `Near` tells him a hero has come, and
  he greets them as soon as nothing is on his stack: at once if he is
  sitting or wandering, after the flight if he was running. Notice turns
  to them and shows the prompt; only a press of `talk` moves him on, and
  walking off pops Notice as it pops Talk. Leaving `Near` cancels a
  greeting not yet made, so after a talk he waits until the hero goes and
  comes back.
- **The heal is saved.** `Game.healed()` reads `"healed"` from the save,
  and a save made before the hermit existed has no such key, so it reads
  false: the save's version can stay 1.

**Screenshot:** ![The floor between the dummy and the pit: the hero has stopped beside the hermit, who has turned to them; over his head a keycap reading E and the word Talk](../../docs/img/06/step-24-game-prompt.png)

![The same spot after a press of E: the hermit, turned to the hero, has his speech bubble open above, reading "Thorns up, swords bounce. Let it charge a wall, then strike!" with a small arrow in its corner; across the pit the thornback walks](../../docs/img/06/step-24-game.png)

![The same spot with F3 on: the Hermit Machine column reads Sit, Notice, Talk, then > Flee 0.05, under: Talk, under: Sit, and the hermit has turned to run left past the hero as the thornback comes to the pit's far edge](../../docs/img/06/step-24-game-flee.png)

**Checkpoint:** press **F5** and choose **New Game > Slot 1**.

1. Walk right past the dummy. Between the dummy and the pit, the hermit
   sits; every few seconds he gets up, potters a few steps and sits again.
   When the thornback walks up to the pit's far edge he gets up and runs
   a few steps left, catches his breath, and after two seconds goes back to
   what he was doing, walking home first if he ran far.
2. Stop beside him. He starts and turns to you, and **E Talk** shows over
   his head (with a controller, its top button). He waits. Press **E**: he
   talks. A line types out with a blip every other letter, and an arrow in
   the corner says there is more. After his second hint the bubble closes
   and he goes back to what he was doing. Stay where you are: he doesn't
   start again. If he was running when you came, he greets you once he has
   calmed down.
3. Press **F3** and walk off, then come back. While he waits, the Hermit
   Machine column's `>` line is Notice, with `under: Sit` (or `under:
   Wander`) below it. Press **E**: Talk takes Notice's place, above the
   same `under:` line. If the thornback comes to the pit mid-talk, he
   runs: the bubble closes, the column shows `> Flee` with `under: Talk`
   and `under: Sit` below it. When he is back he picks up the line he was
   on.
4. Walk off in the middle of a line: the bubble closes and he goes back to
   what he was doing.
5. Stand just left of the dummy until its stick hits you, then go back to
   him and press **E**. After his hints comes a third line, and as it finishes your hearts
   fill up, with a sparkle and a chime. Walk away and back: only the
   hints, and no heal.

**If it goes wrong:**

- *"Hermit Machine: Talk has nothing below it to go back to", then "Out
  of bounds get index '2' (on base: 'PackedStringArray')" in `talk.gd`.*
  The greeting in `hermit.gd` uses `transition_to(&"Notice")`. It must be
  `push_state(&"Notice")`, so that Sit or Wander waits below for Talk to
  go back to.
- *He never notices you.* `Near`'s **Mask** must be 2 (`hero`); with the
  default 1 it feels only the ground.
- *"Node not found: "TalkPrompt"", then "Cannot call method 'show' on a
  null value." in `notice.gd`.* The prompt must be a child of `Hermit`
  named `TalkPrompt`.
- *The prompt shows, but **E** does nothing.* `notice.gd` must read
  `talk`, spelled as in the Input Map.
- *After running from the thornback he starts his hints from the first
  again.* Talk's `enter()` must keep its lines when `previous` is `Flee`.
- *The bubble hangs down over his head.* `Panel`'s **Grow Direction >
  Vertical** must be Top, so it grows up from the bubble's origin.

**Solution:** [solutions/step-24/](solutions/step-24/)

### Step 25: The gate and the level's flow

**Goal:** make the level itself a state machine, Intro, Play, Cleared and
Exit, with a title card while the hero walks in, and give it an exit gate
with a machine of its own that opens when the level's enemies are beaten.

**Nodes and settings:**

1. **Open both ends.** Open `forest_1.tscn` and select `Ground`. The hero
   will walk in at the left end and out at the right, so the tall banks
   there go. With the TileMap panel's **Eraser** and its **Rect** tool,
   erase from (0, 3) to (1, 7) and from (38, 3) to (39, 7), cells named
   (column, row) as in step 4. Then with **Paint** and the grass tile
   (1, 0), paint (0, 8), (1, 8), (38, 8) and (39, 8): the floor now runs
   out to both edges.
2. **The edges.** Add a **StaticBody2D** child of `Level` named `Edges`,
   below `Deco`, and set its **Collision > Mask** to none: it stops
   things and looks for nothing. Give it two **CollisionShape2D**
   children:

   | Node | Settings |
   | --- | --- |
   | `Left` | **Shape** a new WorldBoundaryShape2D, **Normal** (1, 0) |
   | `Right` | **Shape** a new WorldBoundaryShape2D, **Normal** (−1, 0); **Position** (640, 0) |

   A WorldBoundaryShape2D is an endless line: everything behind its
   **Normal** is solid. Now nothing walks off either end.

   ![The right end of the forest with Edges and Gate boxed in the Scene dock and Edges/Right selected: its Shape, a WorldBoundaryShape2D, and its Position (640, 0) are boxed in the Inspector, and the 2D view shows the floor running to the edge, the gate's stakes just inside it and the boundary's arrow pointing back into the level](../../docs/img/06/step-25-ends.png)
3. **Holding the hero.** Replace `scripts/hero.gd` with the code below. It
   adds `hold()`, which takes the hero out of the player's hands while the
   level walks them in or out, and `release()`, which gives them back.
4. **The gate.** Make a new scene with a **StaticBody2D** root named
   `Gate`. Leave its **Collision > Layer** at 1 (`world`): it is part of
   the ground, as solid as a bank. Set its **Mask** to none. Give it these
   children:

   | Node | Type | Settings |
   | --- | --- | --- |
   | `Shape` | CollisionShape2D | **Shape** a new RectangleShape2D, **Size** (24, 48); **Position** (0, −24) |
   | `Sprite` | AnimatedSprite2D | **Sprite Frames** `assets/art/forest_gate.tres`, **Animation** `closed`; **Offset** (0, −24) |
   | `Way` | Area2D | **Monitoring** off, **Monitorable** off; **Collision > Layer** none, **Mask** 2 (`hero`) only |
   | `Way/Shape` | CollisionShape2D | **Shape** a new RectangleShape2D, **Size** (16, 40); **Position** (0, −20) |
   | `Sound` | AudioStreamPlayer2D | **Stream** `assets/audio/sfx_gate.wav`, **Max Distance** 400, **Bus** `SFX` |

   Make `scripts/gate_state.gd`, inheriting `State`, as you made
   `thornback_state.gd` in step 23, and replace its text with the code
   below. Add a **Node** child of `Gate` named `Machine`, below `Sound`,
   with `scripts/state_machine.gd`, and three **Node** children, `Closed`,
   `Opening` and `Open`, each with a new script in a new folder
   `scripts/gate_states/`, **Inherits** `GateState`:

   | State | Goes To | Time Limit | Fallback |
   | --- | --- | --- | --- |
   | Closed | Opening | 0 | |
   | Opening | Open | 1 | Open |
   | Open | (none) | 0 | |

   Set `Machine`'s **Initial State** to `Closed`. Attach a new script,
   `res://scripts/gate.gd`, to `Gate`, replace its text and each state's
   with the code below, and save the scene as `res://scenes/gate.tscn`.

   ![The gate's scene, a fence of stakes bound with green ties, with Machine boxed in the Scene dock and Opening selected: the Inspector boxes its Goes To (Open), Time Limit 1.0 and Fallback Open](../../docs/img/06/step-25-gate.png)
5. **The title card.** Make a new scene with a **CanvasLayer** root named
   `LevelCard`, **Layer** 4: above the HUD and below the overlay. Give it
   these children:

   | Node | Type | Settings |
   | --- | --- | --- |
   | `Panel` | PanelContainer | **Theme** `assets/ui/ui_kit.tres`; **Layout > Anchors Preset** Center Top, then **Transform > Position** y 28 |
   | `Panel/Lines` | VBoxContainer | **Theme Overrides > Constants > Separation** 2 |
   | `Panel/Lines/Number` | Label | **Text** `Forest 1`; **Horizontal Alignment** Center |
   | `Panel/Lines/Title` | Label | **Text** `The Clearing`; **Horizontal Alignment** Center; **Theme Overrides > Font Sizes > Font Size** 20 |
   | `Sting` | AudioStreamPlayer | **Stream** `assets/audio/sfx_level_card.wav`, **Bus** `SFX` |

   Select `Panel`, and next to **Theme Overrides > Styles > Panel** choose
   **New StyleBoxTexture**, then click it to open it: **Texture**
   `assets/ui/hud_icons.png`, **Sub-Region > Rect** (32, 16, 32, 32), all
   four **Texture Margins** 8, and **Content Margins** Left 12, Top 7,
   Right 12, Bottom 8. Center Top keeps the card in the middle however
   long a level's title is: the Panel grows both ways from the top centre.
   Attach a new script, `res://scripts/level_card.gd`, to `LevelCard`,
   replace its text with the code below, and save the scene as
   `res://scenes/level_card.tscn`.

   ![The title card's scene with Panel selected and boxed: the 2D view shows a dark blue card in a wooden frame reading Forest 1 above The Clearing in large letters, and the Inspector boxes Anchors Preset Center Top and Position (95, 28)](../../docs/img/06/step-25-card.png)
6. **The thornback is an enemy.** Open `thornback.tscn` and select its
   root. In the **Node** dock's **Groups** tab, type `enemies` and press
   **Enter** (or click **+**): the group is ticked under **Scene Groups**.
   Every thornback in every level is in it now. Save.

   ![The thornback's scene with its root selected: the Node dock's Groups tab is open, and the group enemies is boxed, ticked under Scene Groups](../../docs/img/06/step-25-group.png)
7. **Room for more columns.** Open `state_overlay.tscn`. Right-click
   `Columns`, choose **Change Type** and pick **HFlowContainer**: a row
   that runs out of room wraps onto the next. Set **Layout > Anchors
   Preset** to Top Wide, then **Transform > Position** (92, 4) and
   **Size** x 224, so the columns start right of the hearts. Under
   **Theme Overrides > Constants** set **H Separation** 6 and **V
   Separation** 4, and set **Alignment** to End. In
   `scripts/state_overlay.gd`, change the type of `_columns` to
   `HFlowContainer`, as in the code below.
8. **The level's states.** Make `scripts/level_state.gd`, inheriting
   `State`, and replace its text with the code below. Back in
   `forest_1.tscn`, add a **Node** child of `Level` named `Flow`, at the
   bottom, with `scripts/state_machine.gd`, and four **Node** children,
   `Intro`, `Play`, `Cleared` and `Exit`, each with a new script in a new
   folder `scripts/level_states/`, **Inherits** `LevelState`:

   | State | Goes To | Time Limit | Fallback |
   | --- | --- | --- | --- |
   | Intro | Play | 4 | Play |
   | Play | Cleared | 0 | |
   | Cleared | Exit | 0 | |
   | Exit | (none) | 0 | |

   Set `Flow`'s **Initial State** to `Intro`. Replace `scripts/level.gd`
   and each state's text with the code below.

   ![forest_1 with Flow boxed in the Scene dock and Intro selected: the Inspector boxes its Goes To (Play), Time Limit 4.0 and Fallback Play, and the 2D view shows the left end of the forest, the left edge's arrow at x 0, the hero at the start, and the title card drawn over the trees](../../docs/img/06/step-25.png)
9. **The gate and the card in the level.** Drag `scenes/gate.tscn` onto
   `Level`, above `Thornback`, and set its **Position** to (624, 128): in
   the opening at the right end. Drag `scenes/level_card.tscn` onto
   `Level`, above `StateOverlay`. Select `Level`: its **Number** reads 1
   and its **Title** `The Clearing`.
10. **Wire them up.** Select `Level`, open the **Node** dock's **Signals**
    tab and double-click `cleared()`. In the window that opens, pick
    `Gate`, type `open` as the **Receiver Method** and click **Connect**.
    Then select `Gate`, double-click `entered()`, pick `Level`, type
    `leave` and click **Connect**. Save.

    ![forest_1 with Level selected and the Node dock's Signals tab open: under Level, cleared() has one connection, Gate :: open(), boxed](../../docs/img/06/step-25-signals.png)

**Code:** `scripts/hero.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hero
extends CharacterBody2D
## The hero: a body that two state machines drive. Machine says what the
## hero is doing, one state at a time; Invincibility, beside it, says only
## whether hits can hurt. This script keeps what the states share: running,
## falling, facing, sounds and hits, and it shows each state's animation.

## Emitted once the hero has fallen and lain still: the game is lost.
@warning_ignore("unused_signal")
signal died

## The running speed, in pixels per second, and how fast the speed changes,
## in pixels per second each second.
const SPEED := 90.0
const ACCELERATION := 700.0
## The pull of gravity, in pixels per second each second, and the fastest
## the hero falls.
const GRAVITY := 700.0
const MAX_FALL := 360.0
## How long hits can't hurt after coming back from a fall, in seconds.
const RESPAWN_INVINCIBLE_TIME := 1.5
## An afterimage's colour, and how long it takes to fade away, in seconds.
const AFTERIMAGE_TINT := Color(0.55, 0.8, 1.0, 0.6)
const AFTERIMAGE_FADE := 0.25
const HURT_SOUND := preload("res://assets/audio/sfx_hurt.wav")

## The way the hero faces: 1 for right, -1 for left.
var facing := 1
## Which way the last hit knocks the hero: 1 for right, -1 for left.
var knock_direction := 1.0

@onready var _doll: Doll = $Doll
# The AnimationTree's state machine: what it plays, and where it is going.
@onready var _playback := $Tree.get(&"parameters/playback") as AnimationNodeStateMachinePlayback
@onready var _label: Label = $StateLabel
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _sound: AudioStreamPlayer = $Sound
@onready var _machine: StateMachine = $Machine
@onready var _invincibility: StateMachine = $Invincibility
@onready var _invincible: InvincibleState = $Invincibility/Invincible


func _ready() -> void:
	_hurtbox.hit.connect(_on_hurtbox_hit)
	_machine.state_changed.connect(_on_machine_state_changed)


func _process(_delta: float) -> void:
	if OS.is_debug_build() and Input.is_action_just_pressed(&"show_states"):
		_label.visible = not _label.visible


func _physics_process(delta: float) -> void:
	# Each machine runs its current state; then the hero moves.
	_machine.physics_update(delta)
	_invincibility.physics_update(delta)
	move_and_slide()
	# The doll is drawn facing right; a negative X scale turns it round.
	_doll.scale.x = facing


## Asks for `seconds` in which hits can't hurt; a longer time than what is
## left makes it last longer.
func make_invincible(seconds: float) -> void:
	_invincible.ask(seconds)


func is_invincible() -> bool:
	return _invincibility.state == _invincible


## Takes the hero out of the player's hands while a level walks them in or
## out: the machines stop, and the doll faces right, the way the forest
## runs, playing `animation_name` wherever the level moves it. release()
## gives the hero back.
func hold(animation_name: StringName) -> void:
	set_physics_process(false)
	velocity = Vector2.ZERO
	facing = 1
	_doll.scale.x = facing
	_playback.start(animation_name)


## Gives the hero back to the player after hold(), showing their state's
## animation again.
func release() -> void:
	set_physics_process(true)
	_playback.start((_machine.state as HeroState).animation)


## Brings the hero back to `at` after a fall out of the forest: a heart
## lighter, with a moment in which hits can't hurt.
func respawn(at: Vector2) -> void:
	if _machine.state.name == &"Dead":
		return
	position = at
	velocity = Vector2.ZERO
	Game.set_health(Game.health() - 1)
	if Game.health() == 0:
		_machine.transition_to(&"Dead")
	else:
		make_invincible(RESPAWN_INVINCIBLE_TIME)


## The frame of `animation_name` on show, counting from 0: the column of
## the doll's sheet. -1 while the tree plays any other animation.
func frame_of(animation_name: StringName) -> int:
	if _playback.get_current_node() != animation_name:
		return -1
	return _doll.cell.x


## Leaves a tinted copy of the doll where it is now, behind the hero; the
## copy fades away and is freed.
func leave_afterimage() -> void:
	var copy := _doll.duplicate() as Doll
	# Only the pictures: not the sword's hitbox. The copy shows even if the
	# doll is blinking.
	copy.get_node("SwordHitbox").free()
	copy.visible = true
	copy.modulate = AFTERIMAGE_TINT
	get_parent().add_child(copy)
	get_parent().move_child(copy, get_index())
	copy.global_position = _doll.global_position
	var tween := copy.create_tween()
	tween.tween_property(copy, "modulate:a", 0.0, AFTERIMAGE_FADE)
	tween.tween_callback(copy.queue_free)


func play_sound(sound: AudioStream) -> void:
	_sound.stream = sound
	_sound.play()


## The stick or the keys: -1 for left, 1 for right, 0 for neither.
func direction() -> float:
	return Input.get_axis(&"move_left", &"move_right")


## Runs towards the way the stick points, and faces that way.
func steer(delta: float) -> void:
	var stick := direction()
	velocity.x = move_toward(velocity.x, stick * SPEED, ACCELERATION * delta)
	if stick != 0.0:
		facing = 1 if stick > 0.0 else -1


## Slows down to a stop, `share` times as fast as running speeds up.
func slow_down(delta: float, share := 1.0) -> void:
	velocity.x = move_toward(velocity.x, 0.0, ACCELERATION * share * delta)


## Gravity, up to the fastest fall.
func fall(delta: float) -> void:
	velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)


# Every hit comes through the hurtbox. The hero, not each state, decides
# what a hit does.
func _on_hurtbox_hit(damage: int, from: Vector2, heavy: bool) -> void:
	if _machine.state.name == &"Dead" or is_invincible():
		return
	# The state may stop the hit: Guard does, from the front.
	if (_machine.state as HeroState).block(from):
		return
	Game.set_health(Game.health() - damage)
	# Knocked away from where the hit came from.
	knock_direction = 1.0 if global_position.x >= from.x else -1.0
	if Game.health() == 0:
		_machine.transition_to(&"Dead")
	elif heavy:
		_machine.transition_to(&"Stun")
	else:
		_machine.transition_to(&"Hurt")


# The code decides and the tree only shows: each state names its animation,
# and the hero sends the tree there.
func _on_machine_state_changed(state_name: StringName) -> void:
	_label.text = String(state_name).to_upper()
	var state := _machine.state as HeroState
	if state.cuts_in:
		_playback.start(state.animation)
	else:
		_playback.travel(state.animation)
```

`scripts/gate_state.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name GateState
extends State
## A state of a gate: a State that knows its gate.

@onready var gate := owner as Gate
```

`scripts/gate.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Gate
extends StaticBody2D
## The way out of a level: a fence of stakes, shut until open() is called,
## when it sinks into the ground. Then its Way area tells, with the entered
## signal, when the hero walks through. It knows nothing of levels: a
## level connects its cleared signal to open(), and entered to its leave().

## Emitted when the hero walks into the open gate.
signal entered

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var _shape: CollisionShape2D = $Shape
@onready var _way: Area2D = $Way
@onready var _sound: AudioStreamPlayer2D = $Sound
@onready var _machine: StateMachine = $Machine


func _ready() -> void:
	_way.body_entered.connect(_on_way_body_entered)


func _physics_process(delta: float) -> void:
	_machine.physics_update(delta)


## Opens the gate, if it is shut.
func open() -> void:
	_machine.transition_to(&"Opening")


## Open: no body in the way, and the Way watching for the hero. Shut: solid.
func set_open(on: bool) -> void:
	_shape.set_deferred(&"disabled", on)
	_way.set_deferred(&"monitoring", on)


func play_sound() -> void:
	_sound.play()


func _on_way_body_entered(body: Node2D) -> void:
	if body is Hero:
		entered.emit()
```

`scripts/gate_states/closed.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends GateState
## Shut: solid, and nothing gets through.


func enter(_previous: StringName) -> void:
	gate.sprite.play(&"closed")
	gate.set_open(false)
```

`scripts/gate_states/opening.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends GateState
## The stakes sink into the ground. Until they are down, the gate is solid.


func enter(_previous: StringName) -> void:
	gate.sprite.play(&"opening")
	gate.play_sound()


func physics_update(_delta: float) -> void:
	if not gate.sprite.is_playing():
		machine.transition_to(&"Open")
```

`scripts/gate_states/open.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends GateState
## Down: the way is clear, and walking into it leaves the level.


func enter(_previous: StringName) -> void:
	gate.sprite.play(&"open")
	gate.set_open(true)
```

`scripts/level_card.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name LevelCard
extends CanvasLayer
## A level's title card: its number and name in a frame at the top of the
## screen, faded in with a sting, and out again.

## How long a fade takes, in seconds.
const FADE_TIME := 0.3

var _tween: Tween

@onready var _panel: Control = $Panel
@onready var _number: Label = $Panel/Lines/Number
@onready var _title: Label = $Panel/Lines/Title
@onready var _sting: AudioStreamPlayer = $Sting


func _ready() -> void:
	hide()


## Shows level `number`, called `title`.
func open(number: int, title: String) -> void:
	_number.text = "Forest %d" % number
	_title.text = title
	_panel.modulate.a = 0.0
	show()
	_fade_to(1.0)
	_sting.play()


func close() -> void:
	_fade_to(0.0)
	_tween.tween_callback(hide)


func _fade_to(alpha: float) -> void:
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_panel, ^"modulate:a", alpha, FADE_TIME)
```

`scripts/state_overlay.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends CanvasLayer
## A developer's view of the state machines in the level. F3 shows each
## machine's last eight states with how long each lasted, one column per
## machine, from the right; columns that don't fit wrap onto another row.
## The line marked ">" is the state it is in now, and any lines after it,
## "under:", are states pushed down its stack.

@onready var _columns: HFlowContainer = $Columns

# One label per machine, by the machine's instance ID, made the first time
# the machine is seen.
var _labels: Dictionary[int, Label] = {}


func _process(_delta: float) -> void:
	if OS.is_debug_build() and Input.is_action_just_pressed(&"show_states"):
		visible = not visible
	if not visible:
		return
	var seen: Array[int] = []
	for machine: StateMachine in get_tree().get_nodes_in_group(&"state_machines"):
		var id := machine.get_instance_id()
		seen.append(id)
		if not _labels.has(id):
			_labels[id] = _new_column()
		_labels[id].text = _describe(machine)
	# A machine that is gone, such as a beaten enemy's, loses its column.
	for id: int in _labels.keys():
		if id not in seen:
			_labels[id].queue_free()
			_labels.erase(id)


func _new_column() -> Label:
	var label := Label.new()
	label.add_theme_color_override(&"font_shadow_color", Color.BLACK)
	# Each column starts at the top, however short it is.
	label.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_columns.add_child(label)
	return label


func _describe(machine: StateMachine) -> String:
	var lines: PackedStringArray = [machine.title()]
	for i in machine.history.size():
		var entry := machine.history[i]
		var mark := ">" if i == machine.history.size() - 1 else " "
		lines.append("%s %s %.2f" % [mark, entry["name"], entry["time"]])
	# The states a stack machine will go back to, the next one first.
	for i in range(machine.stack.size() - 1, -1, -1):
		lines.append("  under: %s" % machine.stack[i].name)
	return "\n".join(lines)
```

`scripts/level_state.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name LevelState
extends State
## A state of a level's flow: a State that knows its level, as HeroState
## knows the hero.

@onready var level := owner as Level
```

`scripts/level.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Level
extends Node2D
## A level of the forest, run by its Flow machine: Intro, Play, Cleared and
## Exit. Its enemies report to it with their beaten signal, and when the
## last is beaten it says so with its own cleared signal, which the gate
## hears. It also brings the hero back after a fall into a pit, and shows
## the lose screen when the hero is beaten.

## Emitted once every enemy in the level is beaten.
@warning_ignore("unused_signal")
signal cleared

## Below this, the hero has fallen out of the forest, in pixels.
const FALL_OUT_Y := 208.0

## The level's number and name, for its title card.
@export var number := 1
@export var title := "The Clearing"

## How many of the level's enemies are not yet beaten: its nodes in the
## group "enemies".
var enemies_left := 0
## Where the hero starts, and comes back after a fall.
var start := Vector2.ZERO

@onready var hero: Hero = $Hero
@onready var card: LevelCard = $Card
@onready var _flow: StateMachine = $Flow
@onready var _end_screen: EndScreen = $EndScreen


func _ready() -> void:
	print("State Machine Hero ready: slot %d, level %d, checkpoint %d, %d of %d hearts" % [
			Saves.slot, Game.level(), Game.checkpoint(), Game.health(), Game.MAX_HEALTH])
	start = hero.position
	hero.died.connect(_on_hero_died)
	_end_screen.next_pressed.connect(_on_end_screen_next_pressed)
	# The enemies report to the level: it never looks for them by path.
	for enemy in get_tree().get_nodes_in_group(&"enemies"):
		if is_ancestor_of(enemy):
			enemies_left += 1
			enemy.connect(&"beaten", _on_enemy_beaten)


func _physics_process(delta: float) -> void:
	_flow.physics_update(delta)
	if hero.position.y > FALL_OUT_Y:
		hero.respawn(start)


## The hero has walked through the open gate. Connected, in the editor, to
## the gate's entered signal.
func leave() -> void:
	_flow.transition_to(&"Exit")


## The hero is out of the level: the end screen, with the way on open.
func finish() -> void:
	_end_screen.open("Cleared", "The way out of the clearing is open.", "Again")


func _on_enemy_beaten() -> void:
	enemies_left -= 1


func _on_hero_died() -> void:
	_end_screen.open("Beaten", "The forest wins this time.", "Retry")


# Retry, or again: the level from the start, with full health.
func _on_end_screen_next_pressed() -> void:
	Game.set_health(Game.MAX_HEALTH)
	get_tree().reload_current_scene()
```

`scripts/level_states/intro.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends LevelState
## The level's title card, while the hero walks in from beyond the left
## edge. The card stays until jump or attack is pressed, or two seconds
## pass; then the hero is the player's.

## Emitted when jump or attack is pressed during the intro.
signal skipped

## How far left of the start the hero walks in from (off the screen), in
## pixels, and how long the walk takes, in seconds.
const WALK_IN := 64.0
const WALK_IN_TIME := 0.7
## The longest the card stays once the hero is in, in seconds.
const HOLD_TIME := 2.0

var _tween: Tween


func enter(_previous: StringName) -> void:
	level.hero.hold(&"run")
	level.hero.position = level.start - Vector2(WALK_IN, 0.0)
	level.card.open(level.number, level.title)
	_tween = level.create_tween()
	_tween.tween_property(level.hero, ^"position", level.start, WALK_IN_TIME)
	_tween.tween_callback(level.hero.hold.bind(&"idle"))
	# tween_await (new in 4.7) holds the tween until the signal comes, or
	# until the timeout runs out.
	_tween.tween_await(skipped).set_timeout(HOLD_TIME)
	_tween.tween_callback(machine.transition_to.bind(&"Play"))


func exit() -> void:
	# However the intro ends, the hero is at the start and the player's.
	_tween.kill()
	level.card.close()
	level.hero.position = level.start
	level.hero.release()


func handle_input() -> void:
	if Input.is_action_just_pressed(&"jump") or Input.is_action_just_pressed(&"attack"):
		skipped.emit()
```

`scripts/level_states/play.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends LevelState
## The player's turn, until every enemy in the level is beaten.


func physics_update(_delta: float) -> void:
	if level.enemies_left == 0:
		machine.transition_to(&"Cleared")
```

`scripts/level_states/cleared.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends LevelState
## Every enemy is beaten. The level says so, and the gate, listening,
## opens; the player plays on until they walk through it.


func enter(_previous: StringName) -> void:
	level.cleared.emit()
	Toast.show_message("The way out is open")
```

`scripts/level_states/exit.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends LevelState
## Through the gate and away: out of the player's hands, the hero walks off
## the right edge, and the level is finished.

## How far the hero walks on, in pixels, and how long it takes, in seconds.
const WALK_OUT := 64.0
const WALK_OUT_TIME := 0.7


func enter(_previous: StringName) -> void:
	level.hero.hold(&"run")
	var tween := level.create_tween()
	tween.tween_property(level.hero, ^"position:x", level.hero.position.x + WALK_OUT, WALK_OUT_TIME)
	tween.tween_callback(level.finish)
```

**Why it works:**

- **A level has states too.** What the level does changes over its life:
  first it shows its name, then the player plays, then the way out opens,
  then the hero leaves. Each is a state of the same `StateMachine` the
  hero uses, with the same rules table, the same watchdog (a card that
  never closed would be a bug, so Intro goes to Play after 4 seconds
  whatever happens) and its own column under **F3**.
- **One tween is the whole intro.** It walks the hero in, turns them to
  idle, then waits with `tween_await(skipped)`, new in Godot 4.7: the
  tween holds until the signal comes, and `set_timeout(2.0)` lets it go on
  anyway after two seconds. Then it moves the machine to Play. However the
  intro ends, by the tween, a press or the watchdog, Intro's `exit()` puts
  the hero at the start and gives them back, so there is only one way out
  to get right.
- **Nobody holds a path to anybody.** The thornback doesn't know the
  level: it emits `beaten`. The level finds its enemies by their group and
  counts them down. The gate doesn't know the level either: it has
  `open()` and emits `entered`, and the level's scene wires the two
  together in the editor. Another level can use the same gate and any
  number of thornbacks with no new code.
- **`hold()` stops the hero's own clock.** With `_physics_process` off,
  neither of the hero's machines runs and `move_and_slide()` isn't
  called, so the stick does nothing and the level's tweens move the hero
  where it likes. A tween sets `position` straight, through walls: that
  is how Exit walks the hero past the right edge.
- **The press that skips is only the level's.** Intro hears the press in
  the physics step; the tween reaches Play in the idle step after it, and
  by the next physics step the press is no longer "just pressed", so the
  hero doesn't jump as they are released.
- **`cleared` comes from a state too.** The Cleared state emits the
  level's `cleared`, so, like `died` and `beaten`, the signal has
  `@warning_ignore("unused_signal")` above it.

**Screenshot:** ![The intro, half a second in: the title card, Forest 1 and The Clearing in a wooden frame, hangs at the top of the screen while the hero runs in from beyond the left edge; the dummy, the hermit and, past the pit, the thornback wait in their places](../../docs/img/06/step-25-game.png)

![The thornback beaten, with F3 on: the toast at the bottom reads The way out is open, the gate's stakes at the right are sinking into the ground, and the overlay's six columns wrap onto two rows right of the hearts, Level Flow showing > Cleared and Gate Machine > Opening](../../docs/img/06/step-25-game-open.png)

**Checkpoint:** press **F5** and choose **New Game > Slot 1**.

1. With a sting, the card fades in at the top, reading `Forest 1` and
   `The Clearing`, while the hero runs in from beyond the left edge. Hold
   **D** or the stick: nothing happens until the card fades two seconds
   later, and then the hero is yours.
2. Press **Esc**, choose **Save**, then **Return to Title**, then
   **Continue > Slot 1**. The card comes back; this time press **Space**
   as soon as the hero stops. The card fades at once, and the hero
   doesn't jump.
3. Walk left: the hero stops at the screen's edge. Walk right to the far
   end: a fence of stakes stops them. Press **F3**: the overlay's columns
   wrap onto two rows, right of the hearts, with `> Play` under Level Flow
   and `> Closed` under Gate Machine.
4. Beat the thornback as in step 23: let it charge into the bank and
   strike it while it is dazed, three times. A toast says `The way out is
   open`, Level Flow shows `> Cleared`, and with a rumble the stakes sink
   into the ground while Gate Machine goes through `Opening` to `Open`.
5. Walk into the gate. The hero runs on by themselves, off the right
   edge, and the end screen says `Cleared`. Choose **Again**: the level
   starts over with full hearts, card and all.

**If it goes wrong:**

- *The gate opens as soon as the card has gone.* The thornback isn't in
  the `enemies` group, so the level counts no enemies and is cleared the
  moment Play begins. Add the group in `thornback.tscn` (step 6).
- *After the card, the hero won't move.* Intro's `exit()` must call
  `level.hero.release()`; without it, the hero stays held.
- *The press that closes the card makes the hero jump, or the hero drifts
  during the walk-in when you hold a direction.* `hold()` must call
  `set_physics_process(false)`, so the hero's machines stop while the
  level moves them.
- *Walking into the open gate does nothing.* Connect the gate's `entered`
  signal to the level's `leave()` (step 10), and check that `Way`'s
  **Mask** is 2 (`hero`).
- *The hero walks off the left end, falls, and comes back a heart
  lighter.* `Edges` is missing, or `Left`'s **Normal** isn't (1, 0).

**Solution:** [solutions/step-25/](solutions/step-25/)

### Step 26: The forest

**Goal:** turn the one clearing into three levels joined by their gates,
with logs to drop through, a bramble the hero can pass only going east,
berries that heal, and shrines that save the run.

**Nodes and settings:**

1. **A layer for platforms.** Open **Project > Project Settings >
   General**, go to **Layer Names > 2D Physics** and name **Layer 6**
   `platforms`.

   ![Project Settings at Layer Names, 2D Physics: layers 1 to 5 read world, hero, enemies, hero_hurt and enemy_hurt, and Layer 6, boxed, reads platforms](../../docs/img/06/step-26.png)
2. **The logs on their own layer.** Open `forest_1.tscn`, select `Ground`
   and click its **Tile Set** in the Inspector. Open **Physics Layers**
   and click **Add Element**: a second layer, Physics Layer 1, appears
   under the first. Set its **Collision Layer** to 6 (`platforms`) only,
   and its **Collision Mask** to none. Now take the logs' slab off the
   first layer: in the TileSet panel, select `forest_ground`, click
   **Select**, click the log (2, 1) in the sheet and Shift-click (3, 1) and
   (4, 1). On the left, under **Physics > Physics Layer 0**, set
   **Polygons Count** to 0. Then put the slab on the second layer: click
   **Paint**, choose **Physics Layer 1** in **Select a property editor**,
   shape the square into the top 6 pixels as in step 4, switch **One Way**
   on, and click the three logs. Save.

   ![forest_1 with Ground selected: the Inspector shows the TileSet's Physics Layers unfolded, the second layer's Collision Layer (6 lit) and its empty Collision Mask boxed; below, the TileSet panel paints Physics Layer 1 (boxed), and in the sheet only the three logs are tinted, along their tops](../../docs/img/06/step-26-tileset.png)
3. **The hero stands on platforms.** Open `hero.tscn`, select `Hero`, and
   under **Collision > Mask** tick 6 as well: the mask is 1 and 6. Replace
   `scripts/hero.gd` and `scripts/hero_states/grounded.gd` with the code
   below.

   ![The hero's scene with its root selected: the Inspector boxes Collision Mask, with 1 and 6 lit](../../docs/img/06/step-26-hero.png)
4. **The bramble.** Make a new scene with a **StaticBody2D** root named
   `Bramble`. Leave its **Collision > Layer** at 1 (`world`) and set its
   **Mask** to none. Give it these children:

   | Node | Type | Settings |
   | --- | --- | --- |
   | `Shape` | CollisionShape2D | **Shape** a new RectangleShape2D, **Size** (8, 32); **Position** (0, −16); **One Way Collision** on, **Direction** (−1, 0) |
   | `Top` | Sprite2D | **Texture** `assets/art/forest_ground.png`; **Region > Enabled** on, **Rect** (0, 32, 16, 16); **Position** (0, −24) |
   | `Bottom` | Sprite2D | **Texture** `assets/art/forest_ground.png`; **Region > Enabled** on, **Rect** (16, 32, 16, 16); **Position** (0, −8) |

   **Direction** is new in Godot 4.7: a one-way shape used to stop only
   what came down onto it. The arrow the editor draws shows the way it
   blocks; here it points west. Save the scene as
   `res://scenes/bramble.tscn`.

   ![The bramble's scene at a close zoom, a column of thorny vine, with Shape selected and boxed: a big arrow points left out of it, and the Inspector boxes the One Way Collision group, switched on, with Direction (−1, 0)](../../docs/img/06/step-26-bramble.png)
5. **The shrine.** Make a new scene with an **Area2D** root named
   `Shrine`. Set its **Collision > Layer** to none and its **Mask** to 2
   (`hero`) only, and switch **Monitorable** off. In the **Node** dock's
   **Groups** tab, add it to a group `shrines`. Give it these children:

   | Node | Type | Settings |
   | --- | --- | --- |
   | `Shape` | CollisionShape2D | **Shape** a new RectangleShape2D, **Size** (16, 28); **Position** (0, −14) |
   | `Sprite` | Sprite2D | **Texture** `assets/art/forest_props.png`; **Animation > Hframes** 6; **Offset** (0, −14) |
   | `Sound` | AudioStreamPlayer | **Stream** `assets/audio/sfx_shrine.wav`, **Bus** `SFX` |

   Attach a new script, `res://scripts/shrine.gd`, to `Shrine`, replace its
   text with the code below, and save the scene as
   `res://scenes/shrine.tscn`. Its **Number** is 1: the first shrine of a
   level. The level's start counts as 0.

   ![The shrine's scene, a grey standing stone with a leaf carved in it, with its root selected: the Inspector boxes Number 1 and Collision Mask with only 2 lit](../../docs/img/06/step-26-shrine.png)
6. **The berry bush.** Make a new scene with an **Area2D** root named
   `BerryBush`: **Collision > Layer** none, **Mask** 2 (`hero`) only,
   **Monitorable** off. Give it these children:

   | Node | Type | Settings |
   | --- | --- | --- |
   | `Shape` | CollisionShape2D | **Shape** a new RectangleShape2D, **Size** (20, 16); **Position** (0, −8) |
   | `Sprite` | Sprite2D | **Texture** `assets/art/forest_props.png`; **Animation > Hframes** 6, **Frame** 2; **Offset** (0, −14) |
   | `Sound` | AudioStreamPlayer | **Stream** `assets/audio/sfx_berry.wav`, **Bus** `SFX` |

   Attach a new script, `res://scripts/berry_bush.gd`, replace its text
   with the code below, and save the scene as
   `res://scenes/berry_bush.tscn`.

   ![The berry bush's scene, a round green bush dotted with red berries, with Sprite selected: the Inspector boxes Offset (0, −14) and Frame 2](../../docs/img/06/step-26-berries.png)
7. **The level goes on.** Replace `scripts/level.gd` and
   `scripts/level_states/intro.gd` with the code below.
8. **The Clearing's shrine and berries.** Back in `forest_1.tscn`, drag
   `scenes/shrine.tscn` onto `Level`, above `Gate`, and set its
   **Position** to (200, 128): just before the pit. Drag
   `scenes/berry_bush.tscn` onto `Level` below it, rename it `Berries`, and
   set its **Position** to (576, 128): past the thorn traps. Save.
9. **The Hollow.** Still in `forest_1.tscn`, choose **Scene > Save Scene
   As...** and save it as `res://scenes/forest_2.tscn`. The editor now
   has the copy open, with everything in it wired up as before. Select
   `Level` and set its **Number** to 2 and its **Title** to `The Hollow`.
   Delete `FallingLog`, `ThornTrap`, `ThornTrap2`, `ThornTrap3`,
   `DoubleTrap` and `Dummy`. Select `Ground`, and with the TileMap panel's
   **Eraser** and **Rect** tools erase from (0, 0) to (39, 10); do the same
   on `Deco`. Then paint this map, in the table's order:

   ![The Hollow with a cell grid, columns 0 to 39 and rows 0 to 10: the hermit by a three-cell pit with thorns at columns 8 to 10, a short log at row 6, a bank at columns 14 to 17, a long log bridge along row 5 from column 18 to 23, below it the berry bush and the shrine, then a high bank from column 24 to 29 standing on two trunks with the bramble under it, the thornback, and the gate at the right end](../../docs/img/06/step-26-game-map-2.png)

   | Layer | Tile in the sheet | Cells (column, row) |
   | --- | --- | --- |
   | Ground | deep earth (4, 0) | **Line** along row 10, columns 0 to 7, and columns 11 to 39 |
   | Ground | earth (3, 0) | **Line** along row 9, columns 0 to 6, and columns 12 to 39; **Rect** from (15, 6) to (16, 8); **Rect** from (25, 2) to (28, 4) |
   | Ground | earth, face on the right (6, 0) | (7, 9); **Line** down column 17, rows 6 to 8; **Line** down column 29, rows 2 to 4 |
   | Ground | earth, face on the left (5, 0) | (11, 9); **Line** down column 14, rows 6 to 8; **Line** down column 24, rows 2 to 4 |
   | Ground | grass (1, 0) | **Line** along row 8, columns 0 to 6, 12 to 13, and 18 to 39; (15, 5) and (16, 5); **Line** along row 1, columns 25 to 28 |
   | Ground | grass, left end (0, 0) | (11, 8), (14, 5), (24, 1) |
   | Ground | grass, right end (2, 0) | (7, 8), (17, 5), (29, 1) |
   | Ground | earth, underside (7, 0) | **Line** along row 5, columns 24 to 29 |
   | Ground | log, left end, middle and right end (2, 1), (3, 1), (4, 1) | (11, 6), (12, 6), (13, 6); and (18, 5), **Line** along row 5 from (19, 5) to (22, 5), (23, 5) |
   | Deco | grass tuft (2, 2) | (26, 0), (15, 4), (3, 7), (20, 7), (31, 7) |
   | Deco | flowers (3, 2) | (35, 7) |
   | Deco | thorns (7, 1) | **Line** along row 10, columns 8 to 10 |

   Now place the actors. Drag `scenes/bramble.tscn` onto `Level`, above
   `Berries`, and move the rest:

   | Node | Position | Also |
   | --- | --- | --- |
   | `Bramble` | (440, 128) | in the tunnel under the high bank |
   | `Berries` | (312, 128) | |
   | `Shrine` | (352, 128) | |
   | `Gate` | (624, 128) | as before |
   | `Thornback` | (560, 128) | |
   | `Hermit` | (104, 128) | **Hints**: set the array's **Size** to 2, then `A log you can't get off? Hold down and jump.` and `Brambles let you by going east. Never back.` |

   Save.

   ![forest_2 with Level selected: the Inspector boxes Number 2 and Title The Hollow, the Scene dock boxes Bramble, Berries and Shrine, and the 2D view shows the whole Hollow with the hermit's circle at its left end](../../docs/img/06/step-26-hollow.png)
10. **The Old Stones.** Open `forest_1.tscn` again and delete `Hermit`: he
    lives in the Hollow now. Save. Then **Scene > Save Scene As...**
    `res://scenes/forest_3.tscn`, and in the copy set `Level`'s **Number**
    to 3 and its **Title** to `The Old Stones`. Delete `Dummy`. Select
    `Thornback` and press **Ctrl+D**: the copy is `Thornback2`. Erase
    `Ground` and `Deco` as in item 9, and paint this map:

    ![The Old Stones with a cell grid: three thorn traps near the start, a falling log over a pit at columns 10 to 12, the shrine, a thornback, a raised bank from column 22 to 27 with a two-step trap on it and a log above it at row 3 carrying the berry bush, a second thornback, and the gate at the right end](../../docs/img/06/step-26-game-map-3.png)

    | Layer | Tile in the sheet | Cells (column, row) |
    | --- | --- | --- |
    | Ground | deep earth (4, 0) | **Line** along row 10, columns 0 to 9, and columns 13 to 39 |
    | Ground | earth (3, 0) | **Line** along row 9, columns 0 to 8, and columns 14 to 39; **Rect** from (23, 7) to (26, 8) |
    | Ground | earth, face on the right (6, 0) | (9, 9), (27, 7), (27, 8) |
    | Ground | earth, face on the left (5, 0) | (13, 9), (22, 7), (22, 8) |
    | Ground | grass (1, 0) | **Line** along row 8, columns 0 to 8, 14 to 21, and 28 to 39; **Line** along row 6, columns 23 to 26 |
    | Ground | grass, left end (0, 0) | (13, 8), (22, 6) |
    | Ground | grass, right end (2, 0) | (9, 8), (27, 6) |
    | Ground | stone (5, 1) | (4, 9), (18, 9), (24, 8), (33, 9) |
    | Ground | log, left end, middle and right end (2, 1), (3, 1), (4, 1) | (23, 3), (24, 3), (25, 3) |
    | Deco | grass tuft (2, 2) | (24, 5), (2, 7), (16, 7), (28, 7) |
    | Deco | flowers (3, 2) | (34, 7) |
    | Deco | thorns (7, 1) | **Line** along row 10, columns 10 to 12 |

    Then move the actors:

    | Node | Position |
    | --- | --- |
    | `FallingLog` | (184, 128) |
    | `ThornTrap`, `ThornTrap2`, `ThornTrap3` | (88, 128), (104, 128), (120, 128) |
    | `DoubleTrap` | (424, 96) |
    | `Shrine` | (232, 128) |
    | `Berries` | (392, 48) |
    | `Thornback` | (320, 128) |
    | `Thornback2` | (512, 128) |
    | `Gate` | (624, 128) |

    Save.

**Code:** `scripts/hero.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hero
extends CharacterBody2D
## The hero: a body that two state machines drive. Machine says what the
## hero is doing, one state at a time; Invincibility, beside it, says only
## whether hits can hurt. This script keeps what the states share: running,
## falling, facing, sounds and hits, and it shows each state's animation.

## Emitted once the hero has fallen and lain still: the game is lost.
@warning_ignore("unused_signal")
signal died

## The running speed, in pixels per second, and how fast the speed changes,
## in pixels per second each second.
const SPEED := 90.0
const ACCELERATION := 700.0
## The pull of gravity, in pixels per second each second, and the fastest
## the hero falls.
const GRAVITY := 700.0
const MAX_FALL := 360.0
## How long hits can't hurt after coming back from a fall, in seconds.
const RESPAWN_INVINCIBLE_TIME := 1.5
## An afterimage's colour, and how long it takes to fade away, in seconds.
const AFTERIMAGE_TINT := Color(0.55, 0.8, 1.0, 0.6)
const AFTERIMAGE_FADE := 0.25
## The physics layer of the logs the hero can drop through, and how long
## they are ignored after a drop, in seconds: long enough to fall clear.
const PLATFORM_LAYER := 6
const DROP_TIME := 0.25
const HURT_SOUND := preload("res://assets/audio/sfx_hurt.wav")

## The way the hero faces: 1 for right, -1 for left.
var facing := 1
## Which way the last hit knocks the hero: 1 for right, -1 for left.
var knock_direction := 1.0

@onready var _doll: Doll = $Doll
# The AnimationTree's state machine: what it plays, and where it is going.
@onready var _playback := $Tree.get(&"parameters/playback") as AnimationNodeStateMachinePlayback
@onready var _label: Label = $StateLabel
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _sound: AudioStreamPlayer = $Sound
@onready var _machine: StateMachine = $Machine
@onready var _invincibility: StateMachine = $Invincibility
@onready var _invincible: InvincibleState = $Invincibility/Invincible


func _ready() -> void:
	_hurtbox.hit.connect(_on_hurtbox_hit)
	_machine.state_changed.connect(_on_machine_state_changed)


func _process(_delta: float) -> void:
	if OS.is_debug_build() and Input.is_action_just_pressed(&"show_states"):
		_label.visible = not _label.visible


func _physics_process(delta: float) -> void:
	# Each machine runs its current state; then the hero moves.
	_machine.physics_update(delta)
	_invincibility.physics_update(delta)
	move_and_slide()
	# The doll is drawn facing right; a negative X scale turns it round.
	_doll.scale.x = facing


## Asks for `seconds` in which hits can't hurt; a longer time than what is
## left makes it last longer.
func make_invincible(seconds: float) -> void:
	_invincible.ask(seconds)


func is_invincible() -> bool:
	return _invincibility.state == _invincible


## Takes the hero out of the player's hands while a level walks them in or
## out: the machines stop, and the doll faces right, the way the forest
## runs, playing `animation_name` wherever the level moves it. release()
## gives the hero back.
func hold(animation_name: StringName) -> void:
	set_physics_process(false)
	velocity = Vector2.ZERO
	facing = 1
	_doll.scale.x = facing
	_playback.start(animation_name)


## Gives the hero back to the player after hold(), showing their state's
## animation again.
func release() -> void:
	set_physics_process(true)
	_playback.start((_machine.state as HeroState).animation)


## Whether the hero stands on a log they can drop through: without the
## platforms layer, would they fall?
func on_platform() -> bool:
	if not is_on_floor():
		return false
	set_collision_mask_value(PLATFORM_LAYER, false)
	var held := test_move(global_transform, Vector2(0.0, 1.0))
	set_collision_mask_value(PLATFORM_LAYER, true)
	return not held


## Drops through the log underfoot: the hero stops seeing the platforms
## layer, falls, and sees it again a moment later.
func drop_through() -> void:
	set_collision_mask_value(PLATFORM_LAYER, false)
	# A timer that runs in physics frames and stops while the game is paused.
	var timer := get_tree().create_timer(DROP_TIME, false, true)
	timer.timeout.connect(set_collision_mask_value.bind(PLATFORM_LAYER, true))


## Brings the hero back to `at` after a fall out of the forest: a heart
## lighter, with a moment in which hits can't hurt.
func respawn(at: Vector2) -> void:
	if _machine.state.name == &"Dead":
		return
	position = at
	velocity = Vector2.ZERO
	Game.set_health(Game.health() - 1)
	if Game.health() == 0:
		_machine.transition_to(&"Dead")
	else:
		make_invincible(RESPAWN_INVINCIBLE_TIME)


## The frame of `animation_name` on show, counting from 0: the column of
## the doll's sheet. -1 while the tree plays any other animation.
func frame_of(animation_name: StringName) -> int:
	if _playback.get_current_node() != animation_name:
		return -1
	return _doll.cell.x


## Leaves a tinted copy of the doll where it is now, behind the hero; the
## copy fades away and is freed.
func leave_afterimage() -> void:
	var copy := _doll.duplicate() as Doll
	# Only the pictures: not the sword's hitbox. The copy shows even if the
	# doll is blinking.
	copy.get_node("SwordHitbox").free()
	copy.visible = true
	copy.modulate = AFTERIMAGE_TINT
	get_parent().add_child(copy)
	get_parent().move_child(copy, get_index())
	copy.global_position = _doll.global_position
	var tween := copy.create_tween()
	tween.tween_property(copy, "modulate:a", 0.0, AFTERIMAGE_FADE)
	tween.tween_callback(copy.queue_free)


func play_sound(sound: AudioStream) -> void:
	_sound.stream = sound
	_sound.play()


## The stick or the keys: -1 for left, 1 for right, 0 for neither.
func direction() -> float:
	return Input.get_axis(&"move_left", &"move_right")


## Runs towards the way the stick points, and faces that way.
func steer(delta: float) -> void:
	var stick := direction()
	velocity.x = move_toward(velocity.x, stick * SPEED, ACCELERATION * delta)
	if stick != 0.0:
		facing = 1 if stick > 0.0 else -1


## Slows down to a stop, `share` times as fast as running speeds up.
func slow_down(delta: float, share := 1.0) -> void:
	velocity.x = move_toward(velocity.x, 0.0, ACCELERATION * share * delta)


## Gravity, up to the fastest fall.
func fall(delta: float) -> void:
	velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)


# Every hit comes through the hurtbox. The hero, not each state, decides
# what a hit does.
func _on_hurtbox_hit(damage: int, from: Vector2, heavy: bool) -> void:
	if _machine.state.name == &"Dead" or is_invincible():
		return
	# The state may stop the hit: Guard does, from the front.
	if (_machine.state as HeroState).block(from):
		return
	Game.set_health(Game.health() - damage)
	# Knocked away from where the hit came from.
	knock_direction = 1.0 if global_position.x >= from.x else -1.0
	if Game.health() == 0:
		_machine.transition_to(&"Dead")
	elif heavy:
		_machine.transition_to(&"Stun")
	else:
		_machine.transition_to(&"Hurt")


# The code decides and the tree only shows: each state names its animation,
# and the hero sends the tree there.
func _on_machine_state_changed(state_name: StringName) -> void:
	_label.text = String(state_name).to_upper()
	var state := _machine.state as HeroState
	if state.cuts_in:
		_playback.start(state.animation)
	else:
		_playback.travel(state.animation)
```

`scripts/hero_states/grounded.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## A parent state: what Idle, Run and Guard share. On the ground, jump,
## attack, dash and guard work, and running off a ledge falls. Down and
## jump on a log drops through it.


func handle_input() -> void:
	if Input.is_action_just_pressed(&"jump"):
		# The hero simply stops standing on the log: the next frame finds
		# no floor, and Fall takes over.
		if Input.is_action_pressed(&"down") and hero.on_platform():
			hero.drop_through()
		else:
			machine.transition_to(&"Jump")
	elif Input.is_action_just_pressed(&"attack"):
		machine.transition_to(&"Attack")
	elif Input.is_action_just_pressed(&"dash"):
		machine.transition_to(&"Dash")
	# Held, not just pressed, so the shield goes up as soon as the hero is
	# free. Grounded runs under Guard too: no asking for it again there.
	elif Input.is_action_pressed(&"guard") and machine.state.name != &"Guard":
		machine.transition_to(&"Guard")


func physics_update(_delta: float) -> void:
	if not hero.is_on_floor():
		machine.transition_to(&"Fall")
```

`scripts/shrine.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Shrine
extends Area2D
## A standing stone with a leaf carved in it. The first time the hero
## touches it, the leaf lights up and it reports to its level, which saves
## the run there: Continue starts at the last lit shrine.

## Emitted the first time the hero touches it.
signal reached(shrine: Shrine)

## The sheet's frames: the stone dark, and lit.
const DARK_FRAME := 0
const LIT_FRAME := 1

## The shrine's checkpoint in its level, from 1. The level's start is 0.
@export var number := 1

## Whether it is lit.
var lit := false

@onready var _sprite: Sprite2D = $Sprite
@onready var _sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	body_entered.connect(_on_body_entered)


## Lights the shrine: with its chime when the hero has just touched it,
## quietly for one the save already has.
func light(quietly := false) -> void:
	lit = true
	_sprite.frame = LIT_FRAME
	if not quietly:
		_sound.play()


func _on_body_entered(body: Node2D) -> void:
	if body is Hero and not lit:
		light()
		reached.emit(self)
```

`scripts/berry_bush.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name BerryBush
extends Area2D
## A bush of red berries. A hurt hero who walks into it eats them and gets
## hearts back, once; a hero with every heart leaves them for later. They
## grow again when the level starts over.

## How many hearts the berries give back.
const HEAL := 2
## The sheet's frames: the bush full of berries, and picked.
const FULL_FRAME := 2
const PICKED_FRAME := 3

## Whether the berries are eaten.
var picked := false

@onready var _sprite: Sprite2D = $Sprite
@onready var _sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is Hero and not picked and Game.health() < Game.MAX_HEALTH:
		picked = true
		_sprite.frame = PICKED_FRAME
		_sound.play()
		Game.set_health(Game.health() + HEAL)
```

`scripts/level.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Level
extends Node2D
## A level of the forest, run by its Flow machine: Intro, Play, Cleared and
## Exit. Its enemies report to it with their beaten signal, and when the
## last is beaten it says so with its own cleared signal, which the gate
## hears. Its shrines report too, and a shrine touched saves the run. It
## brings the hero back after a fall into a pit, sends them on to the next
## level, and ends the run: won out of the last level's gate, lost when the
## hero is beaten.

## Emitted once every enemy in the level is beaten.
@warning_ignore("unused_signal")
signal cleared

## The forest's levels, in order.
const LEVELS: Array[String] = [
	"res://scenes/forest_1.tscn", "res://scenes/forest_2.tscn", "res://scenes/forest_3.tscn",
]
## Below this, the hero has fallen out of the forest, in pixels.
const FALL_OUT_Y := 208.0

## The level's number, its place in LEVELS from 1, and its name, for its
## title card.
@export var number := 1
@export var title := "The Clearing"

## How many of the level's enemies are not yet beaten: its nodes in the
## group "enemies".
var enemies_left := 0
## Where the hero starts, and comes back after a fall: the level's start,
## or the shrine the run was saved at.
var start := Vector2.ZERO
## Whether the intro walks the hero in: not when they start at a shrine.
var walks_in := true

@onready var hero: Hero = $Hero
@onready var card: LevelCard = $Card
@onready var _flow: StateMachine = $Flow
@onready var _end_screen: EndScreen = $EndScreen


## The scene of level `level_number`.
static func scene_for(level_number: int) -> String:
	return LEVELS[clampi(level_number, 1, LEVELS.size()) - 1]


func _ready() -> void:
	# New Game and Continue both open the first level. A run that has
	# reached a later one goes straight on to it. On the way, the Flow
	# starts in Play, which does nothing while this level stands still, so
	# no card shows and no sting sounds.
	if number != Game.level():
		_flow.initial_state = $Flow/Play
		set_physics_process(false)
		get_tree().change_scene_to_file.call_deferred(scene_for(Game.level()))
		return
	print("State Machine Hero ready: slot %d, level %d, checkpoint %d, %d of %d hearts" % [
			Saves.slot, Game.level(), Game.checkpoint(), Game.health(), Game.MAX_HEALTH])
	start = hero.position
	hero.died.connect(_on_hero_died)
	_end_screen.next_pressed.connect(_on_end_screen_next_pressed)
	# The enemies and the shrines report to the level: it never looks for
	# them by path.
	for enemy in get_tree().get_nodes_in_group(&"enemies"):
		if is_ancestor_of(enemy):
			enemies_left += 1
			enemy.connect(&"beaten", _on_enemy_beaten)
	for node in get_tree().get_nodes_in_group(&"shrines"):
		var shrine := node as Shrine
		if shrine == null or not is_ancestor_of(shrine):
			continue
		shrine.reached.connect(_on_shrine_reached)
		# A shrine the run has reached stays lit, and the run goes on from
		# the last one.
		if Game.checkpoint() >= shrine.number:
			shrine.light(true)
		if Game.checkpoint() == shrine.number:
			start = shrine.position
			hero.position = start
			walks_in = false


func _physics_process(delta: float) -> void:
	_flow.physics_update(delta)
	if hero.position.y > FALL_OUT_Y:
		hero.respawn(start)


## The hero has walked through the open gate. Connected, in the editor, to
## the gate's entered signal.
func leave() -> void:
	_flow.transition_to(&"Exit")


## The hero is out of the level: on to the next one, or, out of the last,
## the run is won.
func finish() -> void:
	if number < LEVELS.size():
		Game.reach(number + 1, 0)
		get_tree().change_scene_to_file(scene_for(number + 1))
	else:
		_end_screen.open("Out of the Forest", "The hero made it through all three levels.")


func _on_enemy_beaten() -> void:
	enemies_left -= 1


# A shrine saves the run: this level, this shrine, and the hearts the hero
# has now.
func _on_shrine_reached(shrine: Shrine) -> void:
	Game.reach(number, shrine.number)
	if Saves.save_run() == OK:
		Toast.show_message("Saved at the shrine")


func _on_hero_died() -> void:
	_end_screen.open("Beaten", "The forest wins this time.", "Retry")


# Retry: back to the last shrine the run was saved at, or to the very start
# if it never reached one, with every heart.
func _on_end_screen_next_pressed() -> void:
	if not Saves.load_run(Saves.slot):
		Saves.new_run(Saves.slot)
	Game.set_health(Game.MAX_HEALTH)
	get_tree().change_scene_to_file(scene_for(Game.level()))
```

`scripts/level_states/intro.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends LevelState
## The level's title card, while the hero walks in from beyond the left
## edge, or stands at the shrine the run goes on from. The card stays until
## jump or attack is pressed, or two seconds pass; then the hero is the
## player's.

## Emitted when jump or attack is pressed during the intro.
signal skipped

## How far left of the start the hero walks in from (off the screen), in
## pixels, and how long the walk takes, in seconds.
const WALK_IN := 64.0
const WALK_IN_TIME := 0.7
## The longest the card stays once the hero is in, in seconds.
const HOLD_TIME := 2.0

var _tween: Tween


func enter(_previous: StringName) -> void:
	level.hero.hold(&"idle")
	level.card.open(level.number, level.title)
	_tween = level.create_tween()
	if level.walks_in:
		level.hero.hold(&"run")
		level.hero.position = level.start - Vector2(WALK_IN, 0.0)
		_tween.tween_property(level.hero, ^"position", level.start, WALK_IN_TIME)
		_tween.tween_callback(level.hero.hold.bind(&"idle"))
	# tween_await (new in 4.7) holds the tween until the signal comes, or
	# until the timeout runs out.
	_tween.tween_await(skipped).set_timeout(HOLD_TIME)
	_tween.tween_callback(machine.transition_to.bind(&"Play"))


func exit() -> void:
	# However the intro ends, the hero is at the start and the player's.
	_tween.kill()
	level.card.close()
	level.hero.position = level.start
	level.hero.release()


func handle_input() -> void:
	if Input.is_action_just_pressed(&"jump") or Input.is_action_just_pressed(&"attack"):
		skipped.emit()
```

**Why it works:**

- **A platform is a layer the hero can stop looking at.** The logs' slabs
  are on layer 6, and the hero's mask has 6. To drop, `drop_through()`
  takes 6 out of the mask for a quarter of a second: the log isn't there
  for the hero any more, they fall past it, and then it is back for the
  next landing. `on_platform()` asks first whether anything but a
  platform holds the hero up; on solid ground, Down and Jump is a jump.
- **One-way, any way.** Godot 4.7's **Direction** turns a one-way shape
  sideways. The bramble stops what moves the way its arrow points, west,
  and lets through what moves against it, so the tunnel is a door that
  shuts behind the hero.
- **The shrine reports, the level saves.** A shrine knows nothing of save
  files: it lights and emits `reached`. The level, which found it in the
  `shrines` group, records the level and the shrine with `Game.reach()`
  and writes the slot with `Saves.save_run()`. The hearts go in the same
  save, so Continue brings back the run as it was at the shrine.
- **Every run opens the first level.** New Game and Continue both open
  `forest_1.tscn`. A level whose **Number** isn't the run's level hands
  over at once to the one that is, before it shows anything; the right
  level puts the hero at the shrine the run was saved at, where the intro
  holds them while the card shows, instead of walking them in.
- **Out of the gate is on.** `finish()` records the next level, at its
  start, and opens it; out of the last level, the run is won. Beaten,
  Retry loads the last save again with every heart, which is the last
  shrine, or the level's start if the run never reached one.

**Screenshot:** ![Down and Jump on the log bridge in the Hollow: the hero is falling below the long log, past the bank's edge, towards the berry bush and the shrine on the floor of the hollow; the high bank and its trunks stand on the right](../../docs/img/06/step-26-game.png)

![The first shrine just touched: its leaf glows green, the hero stands beside it, and the toast at the bottom reads Saved at the shrine](../../docs/img/06/step-26-game-shrine.png)

![In the tunnel under the high bank, the hero walking left is stopped against the bramble's vine, with the shrine and the berry bush beyond it and the thornback behind](../../docs/img/06/step-26-game-bramble.png)

![The end screen over the dimmed Old Stones: Out of the Forest, The hero made it through all three levels, and one button, Title](../../docs/img/06/step-26-game-won.png)

**Checkpoint:** press **F5** and choose **New Game > Slot 1**.

1. Walk right to the grey stone before the pit. As the hero touches it,
   its leaf lights green with a chime, and a toast says `Saved at the
   shrine`.
2. Let the dummy or a thorn trap hit the hero, then walk into the berry
   bush past the traps: two hearts come back and the bush is bare. Walk
   through it again: nothing.
3. Beat the thornback and walk out through the gate. The next level opens
   with the card `Forest 2`, `The Hollow`, and the hermit by the pit
   greets the hero with two new hints.
4. Climb onto the long log. Hold **S** (or down) and press **Space**: the
   hero drops through into the hollow. Jump from below: up through the log
   and onto it.
5. Touch the shrine in the hollow, then walk right into the tunnel under
   the high bank, past the bramble. Turn back: the bramble stops the hero.
6. Press **Esc**, choose **Return to Title**, then **Continue > Slot 1**.
   The card says `The Hollow`, and the hero stands at its shrine, not
   walking in.
7. Beat the thornback and go through the gate: `Forest 3`, `The Old
   Stones`. Touch its shrine, then jump into the pit until the hearts run
   out. The end screen says `Beaten`; choose **Retry**: the hero is back at
   the Old Stones' shrine with every heart.
8. Beat both thornbacks and go out through the gate: the end screen says
   `Out of the Forest`. **Title** goes back to the title.

**If it goes wrong:**

- *The hero falls through every log.* The hero's **Mask** lacks 6, or the
  TileSet's Physics Layer 1 isn't on layer 6 (items 2 and 3).
- *Down and Jump on a log is only a jump.* The logs still have their old
  shape on Physics Layer 0, so `on_platform()` finds solid ground under
  the hero. Set their **Polygons Count** there to 0 (item 2).
- *After the first gate, the screen goes black and stays black.*
  `forest_2.tscn`'s **Number** is still 1: each time it opens, it sees the
  run is in level 2 and opens `forest_2.tscn` again. Set it to 2, and
  `forest_3.tscn`'s to 3.
- *The bramble stops the hero going east and lets them by going west.*
  Its **Direction** is (1, 0); it should be (−1, 0).
- *Continue starts the level at its left end, walking in.* The shrine
  isn't in the `shrines` group (item 5), so the level never finds it.

**Solution:** [solutions/step-26/](solutions/step-26/)

### Step 27: No state can get stuck

**Goal:** let a bot play the level for a minute with random presses while
every machine in it, the hero's, the enemies', the hermit's, the gate's,
the level's, the falling log's and the traps', keeps a record of each
state's longest stay, so a state that gets stuck shows up.

**Nodes and settings:**

1. **The bot's key.** In **Project > Project Settings > Input Map** add
   an action `run_bot`, with the key **F4** and **Joypad Button 8** (the
   right stick pressed in). Like `show_states`, it is a tool for you, so it
   stays out of **Options > Controls**, and the bot reads it only in a
   debug build.

   ![The Input Map filtered by run_bot: the action (boxed) with F4 (Physical) and Joypad Button 8 (Right Stick, Sony R3, Xbox R/RS) under it](../../docs/img/06/step-27.png)
2. **A record.** Make a new script, `res://scripts/state_record.gd`,
   inheriting **RefCounted**, and replace its text with the code below.
   A record is not a node: each machine keeps one in a variable.
3. **Every machine keeps one.** Replace `scripts/state_machine.gd`,
   `scripts/falling_log.gd` and `scripts/thorn_trap.gd` with the code
   below. Each puts itself in the group `recorded` and notes its state
   every physics frame.
4. **The bot.** Make a new script, `res://scripts/state_bot.gd`, and
   replace its text with the code below. Open `state_overlay.tscn` and give
   `StateOverlay` two more children, below `Columns`:

   | Node | Type | Settings |
   | --- | --- | --- |
   | `Report` | Label | **Visible** off; **Theme** `assets/ui/ui_kit.tres`; **Transform > Position** (92, 4), **Size** (224, 172); **Theme Overrides > Colors > Font Shadow Color** black; **Theme Overrides > Constants > Line Spacing** −1 |
   | `Bot` | Node | **Script** `scripts/state_bot.gd` |

   The report sits right of the hearts, where the columns start. Replace
   `scripts/state_overlay.gd` with the code below.

   ![The overlay's scene with Report and Bot boxed in the Scene dock and Report selected: the 2D view shows its box right of the origin with two lines of sample text, and the Inspector boxes Size (224, 172) and Position (92, 4)](../../docs/img/06/step-27-overlay.png)
5. **What the bot found.** Replace `scripts/hero_states/invincible.gd` with
   the code below. The first runs of this bot on the forest caught Hero
   Invincibility outstaying its 2 s limit; **Why it works** says how.

**Code:** `scripts/state_record.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name StateRecord
extends RefCounted
## What one machine's states have done: each state's longest stay and its
## time limit, and how many times its watchdog has fired. Every machine in
## a level keeps one, the StateMachine nodes and the falling log and the
## thorn traps alike, so the bot can check them all the same way.

## A stay this much over its limit is late: a frame or two over is only the
## clock, ticking in sixtieths of a second.
const SLACK := 0.05

## The machine's name, as the overlay shows it.
var title := ""
## Each state's longest stay, in seconds, by name.
var longest: Dictionary[StringName, float] = {}
## Each state's time limit, in seconds, by name; 0 is no limit.
var limits: Dictionary[StringName, float] = {}
## How many times the watchdog has sent a state to its fallback.
var overruns := 0
## The states it caught, with how many times each.
var caught: Dictionary[StringName, int] = {}


func _init(machine_title: String) -> void:
	title = machine_title


## Notes that the machine has been in `state_name` for `seconds` so far.
func note(state_name: StringName, seconds: float, limit: float) -> void:
	longest[state_name] = maxf(longest.get(state_name, 0.0), seconds)
	limits[state_name] = limit


## Notes that the watchdog caught `state_name` outstaying its limit.
func catch(state_name: StringName) -> void:
	overruns += 1
	caught[state_name] = caught.get(state_name, 0) + 1


## Forgets everything so far, for a new run of the bot.
func clear() -> void:
	longest.clear()
	limits.clear()
	overruns = 0
	caught.clear()


## What the watchdog caught, as "Dash 3 times".
func caught_text() -> String:
	var parts: PackedStringArray = []
	for state_name: StringName in caught:
		parts.append("%s %d %s" % [state_name, caught[state_name], "time" if caught[state_name] == 1 else "times"])
	return ", ".join(parts)


## The states that stayed past their limit.
func late_states() -> Array[StringName]:
	var late: Array[StringName] = []
	for state_name: StringName in longest:
		if limits[state_name] > 0.0 and longest[state_name] > limits[state_name] + SLACK:
			late.append(state_name)
	return late


## Whether no state got stuck: none was late and the watchdog never fired.
func is_clean() -> bool:
	return overruns == 0 and late_states().is_empty()


## The state that came closest to its limit, or else the longest stay: the
## one worth a look.
func closest() -> StringName:
	var best := &""
	var best_share := -1.0
	for state_name: StringName in longest:
		var limit := limits[state_name]
		var share := longest[state_name] / limit if limit > 0.0 else 0.0
		if share > best_share or (share == best_share and longest[state_name] > longest[best]):
			best = state_name
			best_share = share
	return best


## One state as "Dash 0.18/0.30", or "Idle 3.20" when it has no limit.
func describe(state_name: StringName) -> String:
	var limit: float = limits.get(state_name, 0.0)
	var text := "%s %.2f" % [state_name, longest.get(state_name, 0.0)]
	return text + ("/%.2f" % limit if limit > 0.0 else "")
```

`scripts/state_machine.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name StateMachine
extends Node
## Holds a set of states, its children, and knows which one is current. Its
## owner calls physics_update() each physics frame, and the machine passes
## the call on to the current state, and to no other.
##
## A state can be the child of another, its parent state. The current state
## is always one without children of its own; its parents run after it,
## sharing what their children have in common, and lend it their rules.
##
## It also keeps the rules: a state may only go to the states on its list,
## a state that outstays its time limit is sent to its fallback, and the
## last few states are kept, with their times, for the F3 overlay.
##
## And it can remember: push_state() goes to a state but keeps the one it
## left on a stack, and pop_state() goes back to it.
##
## Its record keeps each state's longest stay and counts the watchdog's
## catches, for the bot that checks no state can get stuck.

## Emitted after every change of state, with the new state's name.
signal state_changed(state_name: StringName)

## How many states the history keeps, the current one included.
const HISTORY_SIZE := 8
## The deepest the stack may go, the current state included. A stack that
## keeps growing is a bug, as a state that never ends is.
const MAX_DEPTH := 3

## The state the machine starts in.
@export var initial_state: State
## States that any state may go to, on top of each state's own list: the
## hero can be hurt whatever it is doing.
@export var from_anywhere: Array[StringName] = []

## The current state.
var state: State
## How long the machine has been in the current state, in seconds.
var time_in_state := 0.0
## The last states, oldest first, each as {"name": ..., "time": seconds};
## the last one is the current state.
var history: Array[Dictionary] = []
## The states push_state() left, waiting to be gone back to, oldest first.
var stack: Array[State] = []
## Each state's longest stay and limit, and the watchdog's catches.
var record := StateRecord.new("")

# Every state below the machine, at any depth, by name.
var _states: Dictionary[StringName, State] = {}


func _ready() -> void:
	# The overlay finds every machine through this group, not a node path.
	add_to_group(&"state_machines")
	# The bot finds every record, whatever kind of machine keeps it,
	# through this one.
	add_to_group(&"recorded")
	record.title = title()
	for child in get_children():
		_gather(child as State)
	# The states use their owner's nodes, which are ready only once the
	# owner is: the owner's _ready() runs after its children's.
	await owner.ready
	_change(initial_state)


## A name for warnings and the overlay, such as "Hero Machine".
func title() -> String:
	return "%s %s" % [owner.name, name]


## Runs the current state for one physics frame.
func physics_update(delta: float) -> void:
	if state == null:
		return
	time_in_state += delta
	history[-1]["time"] = time_in_state
	record.note(state.name, time_in_state, limit_of(state))
	# The watchdog. A state that outstays its limit is a bug: say so, and
	# send the state to its fallback, whatever its list says. A state with
	# no limit of its own has its parent's. A pushed state with no fallback
	# goes back to the state below it.
	for layer in layers(state):
		if layer.time_limit > 0.0:
			if time_in_state > layer.time_limit:
				var back := layer.fallback == &"" and not stack.is_empty()
				push_warning("%s: %s lasted over its limit of %.2f s; going to %s" % [
						title(), state.name, layer.time_limit,
						stack.back().name if back else layer.fallback])
				record.catch(state.name)
				if back:
					pop_state()
				else:
					_change(_states[layer.fallback])
				return
			break
	# The state has the first say, then its parents: once any of them
	# changes the state, the rest wait for next frame.
	var current := state
	for layer in layers(current):
		layer.handle_input()
		if state != current:
			return
	for layer in layers(current):
		layer.physics_update(delta)
		if state != current:
			return


## Leaves the current state and enters the one named `target`, if the
## current state or one of its parents may go there, and `target` is ready
## to be entered.
func transition_to(target: StringName) -> void:
	if not _may_go(target):
		return
	var next := _states[target]
	if next.can_enter():
		_change(next)


## Leaves the current state and enters it again: a new stay, which the
## watchdog counts from the start.
func restart() -> void:
	_change(state)


## Goes to the state named `target`, as transition_to() does, but puts the
## state it leaves on the stack, so pop_state() can go back to it.
func push_state(target: StringName) -> void:
	if not _may_go(target):
		return
	if stack.size() + 1 >= MAX_DEPTH:
		push_warning("%s: the stack is full; %s isn't pushed on %s" % [title(), target, state.name])
		return
	var next := _states[target]
	if next.can_enter():
		stack.append(state)
		_change(next)


## Leaves the current state and goes back to the last one push_state() left.
## That state is entered again, with the state it comes back from as
## `previous`.
func pop_state() -> void:
	if stack.is_empty():
		push_warning("%s: %s has nothing below it to go back to" % [title(), state.name])
		return
	_change(stack.pop_back())


# Whether the current state, or one of its parents, may go to `target`. If
# not, it says so.
func _may_go(target: StringName) -> bool:
	var allowed := target in from_anywhere
	for layer in layers(state):
		allowed = allowed or target in layer.goes_to
	if not allowed:
		push_warning("%s: %s may not go to %s" % [title(), state.name, target])
	return allowed


## How long `of` may last, in seconds: its own limit, or else its nearest
## parent's; 0 if none of them has one.
func limit_of(of: State) -> float:
	for layer in layers(of):
		if layer.time_limit > 0.0:
			return layer.time_limit
	return 0.0


## A state and its parent states, the state first.
func layers(of: State) -> Array[State]:
	var chain: Array[State] = []
	var node: Node = of
	while node is State:
		chain.append(node as State)
		node = node.get_parent()
	return chain


func _gather(found: State) -> void:
	found.machine = self
	_states[found.name] = found
	# Its children, if it is a parent state. Other nodes below a state,
	# such as a timer, aren't states.
	for child in found.get_children():
		if child is State:
			_gather(child as State)


func _change(next: State) -> void:
	var previous := &""
	if state != null:
		previous = state.name
		state.exit()
	state = next
	time_in_state = 0.0
	history.append({"name": state.name, "time": 0.0})
	if history.size() > HISTORY_SIZE:
		history.pop_front()
	state.enter(previous)
	state_changed.emit(state.name)
```

`scripts/falling_log.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name FallingLog
extends AnimatableBody2D
## A log that gives way. The hero lands on it, it shakes, it drops, and a
## while later it grows back where it was. Five states and no input: the
## whole machine is an enum and a match in this one script.

enum LogState { STILL, SHAKING, FALLING, GONE, BACK }

## How long the log shakes before it drops, in seconds.
const SHAKE_TIME := 0.5
## How far it falls before it is gone, in pixels.
const FALL_DEPTH := 200.0
const GRAVITY := 700.0
## How long it stays gone, and how long it takes to grow back.
const GONE_TIME := 2.0
const BACK_TIME := 0.3
const CREAK_SOUND := preload("res://assets/audio/sfx_log_creak.wav")
const FALL_SOUND := preload("res://assets/audio/sfx_log_fall.wav")
## How long each state may last, in seconds, for the record: Still may last
## for ever, and a fall of FALL_DEPTH takes about 0.75 s.
const LIMITS := {
	LogState.SHAKING: SHAKE_TIME,
	LogState.FALLING: 1.0,
	LogState.GONE: GONE_TIME,
	LogState.BACK: BACK_TIME,
}

var state := LogState.STILL
var time_in_state := 0.0
## Each state's longest stay, for the bot.
var record := StateRecord.new("")

# Where it grows back.
var _start := Vector2.ZERO
var _fall_speed := 0.0

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _shape: CollisionShape2D = $Shape
@onready var _top: Area2D = $Top
@onready var _sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	_start = position
	add_to_group(&"recorded")
	record.title = name


## The state's name, as "Shaking".
func state_name() -> StringName:
	return StringName(String(LogState.keys()[state]).capitalize())


func _physics_process(delta: float) -> void:
	time_in_state += delta
	record.note(state_name(), time_in_state, LIMITS.get(state, 0.0))
	match state:
		LogState.STILL:
			if _hero_on_top():
				_change(LogState.SHAKING)
		LogState.SHAKING:
			if time_in_state >= SHAKE_TIME:
				_change(LogState.FALLING)
		LogState.FALLING:
			_fall_speed += GRAVITY * delta
			position.y += _fall_speed * delta
			if position.y - _start.y >= FALL_DEPTH:
				_change(LogState.GONE)
		LogState.GONE:
			if time_in_state >= GONE_TIME:
				_change(LogState.BACK)
		LogState.BACK:
			if time_in_state >= BACK_TIME:
				_change(LogState.STILL)


# Leaves the state it is in and sets up the next one: everything that
# happens once, on the way in, is here.
func _change(next: LogState) -> void:
	state = next
	time_in_state = 0.0
	match next:
		LogState.STILL:
			_shape.set_deferred(&"disabled", false)
			_sprite.play(&"still")
		LogState.SHAKING:
			_sprite.play(&"shaking")
			_play(CREAK_SOUND)
		LogState.FALLING:
			# No longer solid: the hero drops on their own, not with it.
			_shape.set_deferred(&"disabled", true)
			_fall_speed = 0.0
			_sprite.play(&"falling")
			_play(FALL_SOUND)
		LogState.GONE:
			visible = false
			position = _start
		LogState.BACK:
			visible = true
			_sprite.play(&"regrow")


# Standing on it, not jumping up through it.
func _hero_on_top() -> bool:
	for body in _top.get_overlapping_bodies():
		if body is CharacterBody2D and (body as CharacterBody2D).is_on_floor():
			return true
	return false


func _play(sound: AudioStream) -> void:
	_sound.stream = sound
	_sound.play()
```

`scripts/thorn_trap.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name ThornTrap
extends Node2D
## A thorn trap whose states are rows of data. It shows each row of
## `phases` for the row's time, with the thorns hurting only in a row that
## says so and the row's sound as it begins, then moves to the next row,
## and after the last back to the first. The code never names a state: a
## new kind of trap is a new list.

## The rows, in order. The same row files serve every trap.
@export var phases: Array[TrapPhase] = []
## How many seconds into its round the trap starts, so that traps side by
## side take turns.
@export var start_offset := 0.0

## The row the trap is in, and how long it has been there.
var phase_index := 0
var time_in_phase := 0.0
## Each row's longest stay, for the bot: a row's limit is its own time.
var record := StateRecord.new("")

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _hitbox: Area2D = $Hitbox
@onready var _sound: AudioStreamPlayer2D = $Sound


func _ready() -> void:
	add_to_group(&"recorded")
	record.title = name
	_enter(0)
	_run(start_offset)


func _physics_process(delta: float) -> void:
	_run(delta)
	record.note(phase().name, time_in_phase, phase().time)


## The row the trap is in.
func phase() -> TrapPhase:
	return phases[phase_index]


# Moves the trap's clock on by `seconds`, through as many rows as that takes.
func _run(seconds: float) -> void:
	time_in_phase += seconds
	while time_in_phase >= phase().time:
		time_in_phase -= phase().time
		_enter((phase_index + 1) % phases.size())


func _enter(index: int) -> void:
	phase_index = index
	_sprite.play(phase().animation)
	_hitbox.set_deferred(&"monitoring", phase().hurts)
	if phase().sound != null:
		_sound.stream = phase().sound
		_sound.play()
```

`scripts/state_bot.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name StateBot
extends Node
## F4: a bot plays the level for a minute, pressing actions at random, while
## every machine's record notes how long each of its states lasted. Then it
## lets go of everything, prints every record to the Output panel and says
## whether any state got stuck. It tops the hero's hearts up as it goes, so
## the minute runs out before the hero does.

## Emitted when a run ends, with how many machines had a state stuck.
signal finished(stuck: int)

## How long a run lasts, in game seconds.
const RUN_TIME := 60.0
## The actions the bot presses: all a player does in a level.
const ACTIONS: Array[StringName] = [
	&"move_left", &"move_right", &"down", &"jump", &"attack", &"dash", &"guard", &"talk",
]
## The chance, each physics frame, that an action not held is pressed.
const PRESS_CHANCE := 0.04
## How long a press is held, in seconds, at the least and at the most.
const HOLD_MIN := 0.05
const HOLD_MAX := 0.8
## The bot tops the hearts up to full when they fall below this.
const LOW_HEALTH := 3

## Whether a run is going on.
var running := false
## How long the run has still to go, in seconds.
var time_left := 0.0
## How many machines had a state stuck in the last run; -1 before any.
var stuck := -1
## The dice. A run with the same seed presses the same actions.
var rng := RandomNumberGenerator.new()

# The actions held now, with how long each is still to be held.
var _held: Dictionary[StringName, float] = {}


func _ready() -> void:
	# The bot presses before anything else reads the actions this frame.
	process_physics_priority = -100


func _physics_process(delta: float) -> void:
	if OS.is_debug_build() and Input.is_action_just_pressed(&"run_bot"):
		if running:
			stop()
		else:
			start()
		return
	if not running:
		return
	time_left -= delta
	if time_left <= 0.0:
		stop()
		return
	if Game.health() < LOW_HEALTH:
		Game.set_health(Game.MAX_HEALTH)
	for action in ACTIONS:
		if _held.has(action):
			_held[action] -= delta
			if _held[action] <= 0.0:
				_held.erase(action)
				Input.action_release(action)
		elif rng.randf() < PRESS_CHANCE:
			_held[action] = rng.randf_range(HOLD_MIN, HOLD_MAX)
			Input.action_press(action)


## Starts a run with every record cleared. A seed of 0 picks a new one.
func start(seed_value := 0) -> void:
	rng.seed = seed_value if seed_value != 0 else randi_range(1, 99999)
	for record in records():
		record.clear()
	time_left = RUN_TIME
	stuck = -1
	running = true


## Ends the run: lets go of every action, and reports.
func stop() -> void:
	running = false
	for action: StringName in _held:
		Input.action_release(action)
	_held.clear()
	stuck = 0
	print("The bot's run, seed %d:" % rng.seed)
	for record in records():
		var states: PackedStringArray = []
		for state_name: StringName in record.longest:
			states.append(record.describe(state_name))
		var verdict := "ok"
		if not record.is_clean():
			stuck += 1
			verdict = "STUCK"
			if record.overruns > 0:
				verdict += ": the watchdog caught " + record.caught_text()
			if not record.late_states().is_empty():
				verdict += "; late: %s" % ", ".join(record.late_states())
		print("  %s (%s): %s" % [record.title, verdict, ", ".join(states)])
	Toast.show_message("No state got stuck" if stuck == 0 else "A state got stuck: see Output")
	finished.emit(stuck)


## Every machine's record in the level.
func records() -> Array[StateRecord]:
	var list: Array[StateRecord] = []
	for node in get_tree().get_nodes_in_group(&"recorded"):
		list.append(node.get(&"record") as StateRecord)
	return list


## The overlay's view of a run: a line on the run, then one line per
## machine with the state that came closest to its limit, and "!" if the
## machine had a state stuck.
func summary() -> String:
	var lines: PackedStringArray = []
	if running:
		lines.append("Bot: %d s to go, seed %d" % [ceili(time_left), rng.seed])
	elif stuck == 0:
		lines.append("Bot done, seed %d: no state got stuck" % rng.seed)
	else:
		lines.append("Bot done, seed %d: %d stuck!" % [rng.seed, stuck])
	for record in records():
		if record.longest.is_empty():
			continue
		var line := "%s: %s" % [record.title, record.describe(record.closest())]
		if not record.is_clean():
			line += " !"
		lines.append(line)
	return "\n".join(lines)
```

`scripts/state_overlay.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends CanvasLayer
## A developer's view of the state machines in the level. F3 shows each
## machine's last eight states with how long each lasted, one column per
## machine, from the right; columns that don't fit wrap onto another row.
## The line marked ">" is the state it is in now, and any lines after it,
## "under:", are states pushed down its stack.
##
## While the bot plays (F4), and after, until F3, it shows the bot's report
## instead: one line per machine, with the state that came closest to its
## limit.

@onready var _columns: HFlowContainer = $Columns
@onready var _report: Label = $Report
@onready var _bot: StateBot = $Bot

# One label per machine, by the machine's instance ID, made the first time
# the machine is seen.
var _labels: Dictionary[int, Label] = {}


func _process(_delta: float) -> void:
	if OS.is_debug_build() and Input.is_action_just_pressed(&"show_states"):
		# F3 over the bot's report goes back to the columns.
		visible = not visible or _report.visible
		_report.visible = false
	if _bot.running:
		visible = true
		_report.visible = true
	_columns.visible = not _report.visible
	if not visible:
		return
	if _report.visible:
		_report.text = _bot.summary()
		return
	var seen: Array[int] = []
	for machine: StateMachine in get_tree().get_nodes_in_group(&"state_machines"):
		var id := machine.get_instance_id()
		seen.append(id)
		if not _labels.has(id):
			_labels[id] = _new_column()
		_labels[id].text = _describe(machine)
	# A machine that is gone, such as a beaten enemy's, loses its column.
	for id: int in _labels.keys():
		if id not in seen:
			_labels[id].queue_free()
			_labels.erase(id)


func _new_column() -> Label:
	var label := Label.new()
	label.add_theme_color_override(&"font_shadow_color", Color.BLACK)
	# Each column starts at the top, however short it is.
	label.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_columns.add_child(label)
	return label


func _describe(machine: StateMachine) -> String:
	var lines: PackedStringArray = [machine.title()]
	for i in machine.history.size():
		var entry := machine.history[i]
		var mark := ">" if i == machine.history.size() - 1 else " "
		lines.append("%s %s %.2f" % [mark, entry["name"], entry["time"]])
	# The states a stack machine will go back to, the next one first.
	for i in range(machine.stack.size() - 1, -1, -1):
		lines.append("  under: %s" % machine.stack[i].name)
	return "\n".join(lines)
```

`scripts/hero_states/invincible.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name InvincibleState
extends State
## A state of the hero's second machine: hits can't hurt, and the doll
## blinks, for as long as was asked. A longer ask while invincible starts
## the stay over; a shorter one changes nothing. It needs nothing of the
## hero's but the doll, so it is a plain State.

## The doll that blinks.
@export var doll: CanvasItem

## The time left, in seconds.
var time_left := 0.0


## Asks for `seconds` in which hits can't hurt. Each ask is a stay of its
## own: the time limit is for one ask, so a longer ask than the time left
## starts the stay over, and the watchdog counts from there. Without that,
## a respawn soon after another would make one stay of nearly 3 s.
func ask(seconds: float) -> void:
	if machine.state == self:
		if seconds <= time_left:
			return
		machine.restart()
	else:
		machine.transition_to(name)
	time_left = seconds


func exit() -> void:
	time_left = 0.0
	doll.visible = true


func physics_update(delta: float) -> void:
	time_left -= delta
	# On and off, ten times a second.
	doll.visible = int(time_left * 20.0) % 2 == 0
	if time_left <= 0.0:
		machine.transition_to(&"Vulnerable")
```

**Why it works:**

- **One record for every kind of machine.** The hero's states are nodes,
  the log's are an `enum`, the trap's are rows of data, but each of them
  can say, every frame, "I am in this state, this long, and its limit is
  this". A `StateRecord` keeps the longest stay of each state, so the bot
  checks all of them the same way. It finds them through the `recorded`
  group, with no node paths.
- **The watchdog catches; the record remembers.** A StateMachine's
  watchdog still sends a state that outstays its limit to its fallback,
  and now also notes the catch in its record. The log and the traps have
  no watchdog, so for them the record itself marks a state that stayed
  more than `SLACK` (0.05 s) past its limit. Either way, the machine is
  not clean.
- **A player with no plan.** Each physics frame, each action the bot
  isn't holding has a 4% chance of being pressed, and is then held for
  0.05 to 0.8 s. `process_physics_priority` −100 makes the bot press
  before the hero reads the actions in the same frame. A seed makes the
  presses repeatable: the report shows it, and `start(seed)` replays it.
  The bot tops the hearts up below 3, so the minute runs out before the
  hero does.
- **What it found.** A respawn asks for 1.5 s of invincibility. The old
  `ask()` only made the time left longer, so a hero who respawned at a
  shrine and fell into the pit beside it within 1.5 s stayed in one
  Invincible stay for about 2.4 s, and the watchdog caught it. A limit is
  for one stay, so now a longer ask starts the stay over with
  `restart()`, and the watchdog counts from there.

**Screenshot:** ![The Clearing with the bot running: right of the hearts, the report reads Bot: 52 s to go, seed 7, then one line per machine, from FallingLog: Shaking 0.52/0.50 and the four traps to Hero Machine: Attack 0.37/0.50, Hero Invincibility: Invincible 1.35/2.00 and Level Flow: Play 8.02; a toast at the bottom says Saved at the shrine](../../docs/img/06/step-27-game.png)

![The end of a short run: the report's top line reads Bot done, seed 7: no state got stuck, and the toast at the bottom says No state got stuck](../../docs/img/06/step-27-game-done.png)

![The same with the dash broken on purpose: the top line reads Bot done, seed 7: 1 stuck!, the Hero Machine line reads Dash 0.32/0.30 followed by an exclamation mark, and the toast says A state got stuck: see Output](../../docs/img/06/step-27-game-stuck.png)

**Checkpoint:** press **F5** and choose **New Game > Slot 1**.

1. Press **F4**. The report appears right of the hearts: `Bot: 60 s to
   go` with the seed, then a line for each machine in the Clearing. The
   hero runs, jumps, dashes, guards and swings by themselves, and the
   numbers grow.
2. Let the minute run out. The top line turns to `Bot done, seed ...: no
   state got stuck`, a toast says the same, and the **Output** panel lists
   every machine with every state's longest stay and limit, each `(ok)`.
3. Press **F3**: the report gives way to the columns of step 25.
4. Now break a state on purpose. In `scripts/hero_states/dash.gd`, put a
   `#` before `finish()` at the end of `physics_update()`, so a dash never
   ends. Press **F5**, **New Game**, then **F4**, and wait a few seconds:
   each dash ends 0.3 s in anyway, and the **Output** panel says `Hero
   Machine: Dash lasted over its limit of 0.30 s; going to Idle`. Press
   **F4** to stop: `1 stuck!` at the top, the Hero Machine line reads
   `Dash 0.32/0.30 !`, and the Output says `Hero Machine (STUCK: the
   watchdog caught Dash ... times)`.
5. Take the `#` out again, and run the bot once more: no state stuck.

**If it goes wrong:**

- *F4 does nothing.* Check the action is spelled `run_bot`, and that `Bot`
  in `state_overlay.tscn` has `scripts/state_bot.gd`.
- *The report has no lines for the log and the traps.* They put
  themselves in the `recorded` group in their own `_ready()`; check those
  lines in `falling_log.gd` and `thorn_trap.gd`.
- *After F4 stops the bot, the hero keeps running one way.* `stop()` must
  release every action in `_held`.
- *The bot reports Hero Invincibility stuck, caught at Invincible.* That
  is the old `invincible.gd`: replace it with this step's (item 5).
- *The report's last lines run under the toast.* Check `Report`'s
  **Position** (92, 4) and **Line Spacing** −1.

**Solution:** [solutions/step-27/](solutions/step-27/)

**Which form fits.** Part 3 built a machine in each form. When you make your
own, pick by what the states differ in:

| Thing | Form | Why |
| --- | --- | --- |
| Falling log | `enum` + `match` in one script | five states and no input: one short file is clearest |
| Thorn trap | a table of phases (data) | the states differ only in times and flags, so they are rows to edit in the Inspector |
| Hero | one node per state, with parent states | many states with input; what they share lives in the parent once |
| Invincibility | a second machine beside the first | otherwise every state needs an invincible twin |
| Thornback | the hero's `StateMachine` classes again | the pattern is reused, not rewritten |
| Hermit | node states with a stack | Talk and Flee must go back to whatever he was doing |
| Gate and level | the same `StateMachine`, a few states each | the watchdog, F3 and the bot come with it; others reach them only by signals |
| Animations | AnimationTree | it only shows; the code decides |

## Part 4: controller layouts

Godot reads a controller's buttons by where they are: the bottom face
button is `JOY_BUTTON_A` on every pad, whatever is printed on it. Part 4
finds out which controller the player has, shows its own buttons in the
prompts, and keeps remaps safe across a restart.

### Step 28: Which controller is this?

**Goal:** tell an Xbox, a PlayStation, a Nintendo and an unknown
controller apart from the name and maker the system gives, show it in
Options > Controls, and on a controller with a light bar, show the hero's
hearts in its colour.

**Nodes and settings:**

1. **Prompts learns the brand.** Replace `shell/prompts.gd` with the code
   below. It keeps the device number of the controller used last, which
   every input event carries (Godot 4.7), and asks `Input.get_joy_name()`
   and `Input.get_joy_info()` about it once, when the player picks it up.
2. **Controls names it.** Open `shell/controls.tscn` and add a **Label**
   child of `Panel/Scroll/Menu` named `Pad`, and drag it above `Grid`:
   **Text** `Controller used last: none yet`, **Horizontal Alignment**
   Center, **Autowrap Mode** Word (Smart), **Custom Minimum Size** x 200.
   Replace `shell/controls.gd` with the code below.

   ![The Controls scene with Pad selected and boxed, at the top of the panel above the Controls, Keyboard and Controller headings: the Inspector boxes its Text, Controller used last: none yet, and Autowrap Mode Word (Smart)](../../docs/img/06/step-28.png)
3. **The light bar.** Replace `scripts/hud.gd` with the code below.

**Code:** `shell/prompts.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## Which kind of device the player used last, the keyboard and mouse or a
## controller, and the key or button each action is bound to, so prompts can
## show what to press. It also says when a controller is plugged in or pulled
## out. An autoload, reached as Prompts.
##
## Every input event says which device sent it in its device property. In
## Godot 4.7 the keyboard is InputEvent.DEVICE_ID_KEYBOARD (16) and the mouse
## InputEvent.DEVICE_ID_MOUSE (32); controllers are numbered from 0, one
## number each. That number also tells which controller the player used
## last, and from its name and maker, which brand it is.

## Emitted when the prompts must show their bindings again: the player
## switched between the keyboard and a controller, or a binding changed.
signal changed
## Emitted when the player picks up another controller.
signal pad_changed

## The brands of controller the prompts tell apart.
enum Brand { UNKNOWN, XBOX, PLAYSTATION, NINTENDO }
## What the player reads for each brand.
const BRAND_NAMES: Dictionary[Brand, String] = {
	Brand.UNKNOWN: "Controller",
	Brand.XBOX: "Xbox",
	Brand.PLAYSTATION: "PlayStation",
	Brand.NINTENDO: "Nintendo",
}
## The makers' USB vendor IDs: Microsoft, Sony and Nintendo.
const VENDORS: Dictionary[int, Brand] = {
	0x045E: Brand.XBOX,
	0x054C: Brand.PLAYSTATION,
	0x057E: Brand.NINTENDO,
}
## Words in a controller's name that give its layout away, for pads made by
## others in a brand's layout, or when the system gives no vendor ID.
const NAME_WORDS: Dictionary[String, Brand] = {
	"xbox": Brand.XBOX,
	"xinput": Brand.XBOX,
	"playstation": Brand.PLAYSTATION,
	"dualshock": Brand.PLAYSTATION,
	"dualsense": Brand.PLAYSTATION,
	"ps3": Brand.PLAYSTATION,
	"ps4": Brand.PLAYSTATION,
	"ps5": Brand.PLAYSTATION,
	"nintendo": Brand.NINTENDO,
	"switch": Brand.NINTENDO,
	"joy-con": Brand.NINTENDO,
}

## Stick moves smaller than this don't count, so a resting stick that drifts
## a little doesn't switch the prompts.
const STICK_DEADZONE := 0.5

## The course's prompt glyphs, one row of 12 x 12 cells: a blank keycap to
## write a key's name on, then a glyph for each controller button.
const ICONS: Texture2D = preload("res://assets/ui/prompt_glyphs.png")
const KEYCAP := Rect2(0, 0, 12, 12)
const PAD_GLYPHS: Dictionary[int, Rect2] = {
	JOY_BUTTON_A: Rect2(12, 0, 12, 12),
	JOY_BUTTON_B: Rect2(24, 0, 12, 12),
	JOY_BUTTON_X: Rect2(36, 0, 12, 12),
	JOY_BUTTON_Y: Rect2(48, 0, 12, 12),
	JOY_BUTTON_DPAD_UP: Rect2(60, 0, 12, 12),
	JOY_BUTTON_DPAD_DOWN: Rect2(60, 0, 12, 12),
	JOY_BUTTON_DPAD_LEFT: Rect2(60, 0, 12, 12),
	JOY_BUTTON_DPAD_RIGHT: Rect2(60, 0, 12, 12),
	JOY_BUTTON_LEFT_STICK: Rect2(72, 0, 12, 12),
	JOY_BUTTON_START: Rect2(84, 0, 12, 12),
	JOY_BUTTON_BACK: Rect2(96, 0, 12, 12),
}
## A name for each controller button, for the Controls list and for buttons
## the atlas has no glyph for.
const PAD_NAMES: Dictionary[int, String] = {
	JOY_BUTTON_A: "A",
	JOY_BUTTON_B: "B",
	JOY_BUTTON_X: "X",
	JOY_BUTTON_Y: "Y",
	JOY_BUTTON_BACK: "Back",
	JOY_BUTTON_GUIDE: "Home",
	JOY_BUTTON_START: "Start",
	JOY_BUTTON_LEFT_STICK: "L3",
	JOY_BUTTON_RIGHT_STICK: "R3",
	JOY_BUTTON_LEFT_SHOULDER: "LB",
	JOY_BUTTON_RIGHT_SHOULDER: "RB",
	JOY_BUTTON_DPAD_UP: "D-pad up",
	JOY_BUTTON_DPAD_DOWN: "D-pad down",
	JOY_BUTTON_DPAD_LEFT: "D-pad left",
	JOY_BUTTON_DPAD_RIGHT: "D-pad right",
}

## True after the player last used a controller; false after the keyboard
## or the mouse.
var using_controller := false
## The controller used last, by its device number: -1 before any.
var pad := -1
## Its brand, and its name as the system gives it.
var brand := Brand.UNKNOWN
var controller_name := ""


func _ready() -> void:
	# Keep listening while the game is paused, so the pause menu's prompts
	# switch too.
	process_mode = Node.PROCESS_MODE_ALWAYS
	Input.joy_connection_changed.connect(_on_joy_connection_changed)


func _input(event: InputEvent) -> void:
	var controller := using_controller
	# A controller counts as used for a button, or for a stick pushed past the
	# dead zone: a second controller lying on the table, its stick drifting a
	# little, doesn't take over the prompts.
	var from_pad := false
	if event.device == InputEvent.DEVICE_ID_KEYBOARD or event.device == InputEvent.DEVICE_ID_MOUSE:
		controller = false
	elif event is InputEventJoypadButton:
		controller = true
		from_pad = true
	elif event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) > STICK_DEADZONE:
		controller = true
		from_pad = true
	if from_pad and event.device != pad:
		note_pad(event.device, Input.get_joy_name(event.device), Input.get_joy_info(event.device))
	if controller != using_controller:
		using_controller = controller
		changed.emit()


# Godot starts reading a controller the moment it is plugged in, and every
# action is bound to all devices, so a new controller works at once; this only
# tells the player. If the controller pulled out is the one the player last
# used, the prompts go back to the keyboard; pulling out another one, such as
# a second controller lying on the table, changes nothing.
func _on_joy_connection_changed(device: int, connected: bool) -> void:
	if connected:
		var joy_name := Input.get_joy_name(device)
		Toast.show_message("Controller connected: %s" % joy_name if joy_name != "" else "Controller connected")
	else:
		Toast.show_message("Controller disconnected")
		if device == pad:
			note_pad(-1, "", {})
			if using_controller:
				using_controller = false
				changed.emit()


## The brand of a controller, from the maker's vendor ID in `info` (as
## Input.get_joy_info() gives it) or else from words in its name.
static func brand_of(joy_name: String, info: Dictionary) -> Brand:
	# Some systems give the ID as a number, some as text.
	var vendor := str(info.get("vendor_id", "")).to_int()
	if VENDORS.has(vendor):
		return VENDORS[vendor]
	var lower := joy_name.to_lower()
	for word: String in NAME_WORDS:
		if word in lower:
			return NAME_WORDS[word]
	return Brand.UNKNOWN


## Notes the controller the player used last: `device` -1 for none.
func note_pad(device: int, joy_name: String, info: Dictionary) -> void:
	if device == pad and joy_name == controller_name:
		return
	pad = device
	controller_name = joy_name
	brand = brand_of(joy_name, info) if device >= 0 else Brand.UNKNOWN
	pad_changed.emit()


## "PlayStation (DualSense Wireless Controller)", or "none yet".
func pad_text() -> String:
	if pad < 0:
		return "none yet"
	if controller_name == "":
		return BRAND_NAMES[brand]
	return "%s (%s)" % [BRAND_NAMES[brand], controller_name]


## Tells every prompt to show its binding again, after one changed.
func bindings_changed() -> void:
	changed.emit()


## The name on a key, such as "E". The bindings are physical keys, the key in
## that place on any keyboard, so the name comes from the player's own
## keyboard layout.
func key_label(key: InputEventKey) -> String:
	if key.keycode != KEY_NONE:
		return OS.get_keycode_string(key.keycode)
	return OS.get_keycode_string(DisplayServer.keyboard_get_label_from_physical(key.physical_keycode))


## A controller button's name, such as "A" or "RB".
func button_name(button: JoyButton) -> String:
	if PAD_NAMES.has(button):
		return PAD_NAMES[button]
	return "Button %d" % button


## A controller button's glyph from the glyph atlas, or null if it has none.
func button_glyph(button: JoyButton) -> Texture2D:
	if not PAD_GLYPHS.has(button):
		return null
	var glyph := AtlasTexture.new()
	glyph.atlas = ICONS
	glyph.region = PAD_GLYPHS[button]
	return glyph


## The name on the key bound to an action, such as "E", or "" if it has no
## key.
func key_name(action: StringName) -> String:
	var keys := Settings.bindings(action, false)
	if keys.is_empty():
		return ""
	return key_label(keys[0] as InputEventKey)


## The name of the controller button bound to an action, such as "A", or ""
## if it has no button.
func pad_name(action: StringName) -> String:
	var buttons := Settings.bindings(action, true)
	if buttons.is_empty():
		return ""
	return button_name((buttons[0] as InputEventJoypadButton).button_index)


## The glyph of the controller button bound to an action, or null if it has
## no button or the button has no glyph.
func pad_glyph(action: StringName) -> Texture2D:
	var buttons := Settings.bindings(action, true)
	if buttons.is_empty():
		return null
	return button_glyph((buttons[0] as InputEventJoypadButton).button_index)
```

`shell/controls.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name ControlsScreen
extends Control
## Options > Controls: every action the player can bind again, with its keys
## and its controller button. Choose one, then press the new key or button.
## Any key or button can be bound, even Escape, so the way to cancel is to
## wait: after five seconds nothing changes. A key or button another action
## already uses asks first whether to swap the two. Reset to defaults puts
## back the project's bindings. Every change is saved at once.
##
## The question is a panel on this screen rather than a separate window, so
## the keyboard, the controller and the mouse all answer it the same way.

signal closed

## How long the screen waits for a key or button, in seconds.
const WAIT_TIME := 5.0

# Each action's two buttons in the list: its keys, then its controller button.
var _cells: Dictionary[StringName, Array] = {}
# The button whose binding is being changed, or null; its action; whether it
# waits for a controller button (true) or a key (false); and the time left.
var _waiting: Button = null
var _waiting_action: StringName = &""
var _waiting_pad := false
var _time_left := 0.0
# The binding the swap question is about: the action, the key or button, and
# the other action that uses it now.
var _swap_action: StringName = &""
var _swap_event: InputEvent = null
var _swap_other: StringName = &""

@onready var _pad: Label = $Panel/Scroll/Menu/Pad
@onready var _grid: GridContainer = $Panel/Scroll/Menu/Grid
@onready var _status: Label = $Panel/Scroll/Menu/Status
@onready var _reset: Button = $Panel/Scroll/Menu/Buttons/Reset
@onready var _back: Button = $Panel/Scroll/Menu/Buttons/Back
@onready var _clash: Control = $Clash
@onready var _question: Label = $Clash/Box/Ask/Question
@onready var _swap: Button = $Clash/Box/Ask/Answers/Swap
@onready var _cancel: Button = $Clash/Box/Ask/Answers/Cancel


func _ready() -> void:
	hide()
	set_process(false)
	# One row per action: its name, its keys, its controller button.
	for action in Settings.REMAPPABLE:
		var label := Label.new()
		label.text = Settings.REMAPPABLE[action]
		_grid.add_child(label)
		_cells[action] = [_add_cell(action, false), _add_cell(action, true)]
	_reset.pressed.connect(_on_reset_pressed)
	# Which controller the player has: it may change while the screen shows.
	Prompts.pad_changed.connect(_show_pad)
	_back.pressed.connect(close)
	_swap.pressed.connect(_on_swap_confirmed)
	_cancel.pressed.connect(_on_swap_canceled)
	# While the question shows, the focus stays on its two buttons: up and
	# down go nowhere; left, right, Tab and Shift+Tab go between them.
	for answer: Button in [_swap, _cancel]:
		var other := _cancel if answer == _swap else _swap
		answer.focus_neighbor_top = ^"."
		answer.focus_neighbor_bottom = ^"."
		answer.focus_neighbor_left = answer.get_path_to(other)
		answer.focus_neighbor_right = answer.get_path_to(other)
		answer.focus_next = answer.get_path_to(other)
		answer.focus_previous = answer.get_path_to(other)


# While the screen waits, every input comes here first and goes no further,
# so no menu reacts to the key or button being bound.
func _input(event: InputEvent) -> void:
	if _waiting == null:
		return
	get_viewport().set_input_as_handled()
	if not event.is_pressed() or event.is_echo():
		return
	if (_waiting_pad and event is InputEventJoypadButton) or (not _waiting_pad and event is InputEventKey):
		_bind(event)


# Back closes the screen, or answers Cancel while the question shows.
func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause"):
		if _clash.visible:
			_on_swap_canceled()
		else:
			close()
		get_viewport().set_input_as_handled()


# Counts down while the screen waits for a key or button.
func _process(delta: float) -> void:
	_time_left -= delta
	if _time_left <= 0.0:
		_stop_waiting("Nothing changed.")
	else:
		_status.text = "Press a %s for %s. Cancels in %d." % [
				"button" if _waiting_pad else "key", Settings.REMAPPABLE[_waiting_action], ceili(_time_left)]


## Shows the screen with the current bindings and focuses the first one.
func open() -> void:
	_show_bindings()
	_show_pad()
	_status.text = "Choose a key or button to change it."
	_clash.hide()
	show()
	# The first action's keys, or Reset to defaults while the game has no
	# actions listed yet.
	if Settings.REMAPPABLE.is_empty():
		_reset.grab_focus()
	else:
		(_cells[Settings.REMAPPABLE.keys()[0]][0] as Button).grab_focus()


func _show_pad() -> void:
	_pad.text = "Controller used last: %s" % Prompts.pad_text()


## Hides the screen.
func close() -> void:
	_stop_waiting("")
	hide()
	closed.emit()


func _add_cell(action: StringName, pad: bool) -> Button:
	var cell := Button.new()
	# The keys column takes the room the other two leave. A long key name is
	# cut short there rather than pushing the list off the screen.
	if not pad:
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.clip_text = true
		cell.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	cell.pressed.connect(_start_waiting.bind(cell, action, pad))
	_grid.add_child(cell)
	return cell


func _start_waiting(cell: Button, action: StringName, pad: bool) -> void:
	_waiting = cell
	_waiting_action = action
	_waiting_pad = pad
	_time_left = WAIT_TIME
	cell.text = "..."
	set_process(true)
	_process(0.0)


func _bind(event: InputEvent) -> void:
	var action := _waiting_action
	var pad := _waiting_pad
	var other := Settings.action_using(event, action)
	if other != &"":
		# Ask first. The focus goes to Swap, so a controller can answer too.
		_stop_waiting("%s is already bound to %s." % [_event_text(event), Settings.REMAPPABLE[other]])
		_swap_action = action
		_swap_event = event
		_swap_other = other
		_question.text = "%s is already bound to %s. Swap the two?" % [_event_text(event), Settings.REMAPPABLE[other]]
		_clash.show()
		_swap.grab_focus()
		return
	Settings.rebind(action, event)
	_save()
	_stop_waiting("%s is now %s." % [Settings.REMAPPABLE[action], _binding_text(action, pad)])


func _on_swap_confirmed() -> void:
	_clash.hide()
	var pad := _swap_event is InputEventJoypadButton
	Settings.swap(_swap_action, _swap_other, _swap_event)
	_save()
	_show_bindings()
	_status.text = "%s is now %s, and %s is %s." % [Settings.REMAPPABLE[_swap_action], _binding_text(_swap_action, pad),
			Settings.REMAPPABLE[_swap_other], _binding_text(_swap_other, pad)]
	_refocus()


func _on_swap_canceled() -> void:
	_clash.hide()
	_status.text = "Nothing changed."
	_refocus()


func _on_reset_pressed() -> void:
	Settings.reset_bindings()
	_save()
	_show_bindings()
	_status.text = "Every binding is back to its default."


# Saves the bindings and tells the prompts.
func _save() -> void:
	Settings.save_settings()
	Prompts.bindings_changed()


# After the swap question, the focus goes back to the binding it was about.
func _refocus() -> void:
	(_cells[_swap_action][1 if _swap_event is InputEventJoypadButton else 0] as Button).grab_focus()


func _stop_waiting(message: String) -> void:
	_waiting = null
	set_process(false)
	_show_bindings()
	if message != "":
		_status.text = message


func _show_bindings() -> void:
	for action in Settings.REMAPPABLE:
		(_cells[action][0] as Button).text = _binding_text(action, false)
		(_cells[action][1] as Button).text = _binding_text(action, true)


# A key's or a controller button's name.
func _event_text(event: InputEvent) -> String:
	if event is InputEventJoypadButton:
		return Prompts.button_name((event as InputEventJoypadButton).button_index)
	return Prompts.key_label(event as InputEventKey)


# An action's keys, such as "Up, W", or its buttons, such as "D-pad up".
func _binding_text(action: StringName, pad: bool) -> String:
	var names := PackedStringArray()
	for event in Settings.bindings(action, pad):
		names.append(_event_text(event))
	return ", ".join(names) if not names.is_empty() else "-"
```

`scripts/hud.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends CanvasLayer
## The hearts at the top left, one for each point of health, full or empty.
## A heart that empties gives a shake. On a controller with a light bar,
## the light shows the hearts too: green when full, through yellow, to red
## with one left.

const ICONS := preload("res://assets/ui/hud_icons.png")
## Where the two hearts are in hud_icons.png (hud_icons.json lists them).
const FULL_REGION := Rect2(0, 0, 16, 16)
const EMPTY_REGION := Rect2(16, 0, 16, 16)

var _full := AtlasTexture.new()
var _empty := AtlasTexture.new()
# How many hearts were full the last time they were shown.
var _shown := 0

@onready var _hearts: HBoxContainer = $Hearts


func _ready() -> void:
	_full.atlas = ICONS
	_full.region = FULL_REGION
	_empty.atlas = ICONS
	_empty.region = EMPTY_REGION
	for i in Game.MAX_HEALTH:
		var heart := TextureRect.new()
		# The offset transform moves a control after its container has placed
		# it, so a shake never fights the row's layout.
		heart.offset_transform_enabled = true
		_hearts.add_child(heart)
	Game.health_changed.connect(_show)
	_show(Game.health())
	# Another controller picked up shows the hearts on its own light.
	Prompts.pad_changed.connect(func() -> void: _light(Game.health()))


## The light bar's colour for `health` hearts: from red at one heart round
## the colour wheel to green when full; dark at none.
static func light_for(health: int) -> Color:
	if health <= 0:
		return Color.BLACK
	return Color.from_hsv(0.33 * float(health - 1) / float(Game.MAX_HEALTH - 1), 1.0, 1.0)


func _show(health: int) -> void:
	for i in _hearts.get_child_count():
		var heart := _hearts.get_child(i) as TextureRect
		heart.texture = _full if i < health else _empty
		if i >= health and i < _shown:
			_shake(heart)
	_shown = health
	_light(health)


# Only some controllers have a light, such as PlayStation pads.
func _light(health: int) -> void:
	if Prompts.pad >= 0 and Input.has_joy_light(Prompts.pad):
		Input.set_joy_light(Prompts.pad, light_for(health))


func _shake(heart: Control) -> void:
	var tween := heart.create_tween()
	for x: float in [3.0, -3.0, 2.0, -2.0, 0.0]:
		tween.tween_property(heart, ^"offset_transform_position", Vector2(x, 0.0), 0.04)
```

**Why it works:**

- **The maker first, then the name.** A controller reports the USB vendor
  ID of its maker: Microsoft is `0x045E`, Sony `0x054C`, Nintendo `0x057E`.
  That settles most pads. A pad from another maker in a brand's layout,
  such as a wired Switch pad, gives itself away in its name instead.
  Anything else is a plain "Controller", and the prompts keep the
  shell's names (A, B, X, Y).
- **The last device, not the first.** Two controllers can be plugged in at
  once. Each event's `device` says which one was pressed, so the brand
  follows the hands of the player, as the shell's switch between the
  keyboard and a controller does. `note_pad()` asks the system only when the device
  changes, and emits `pad_changed`, so the Controls screen and the HUD
  update by signal. Only a button, or a stick pushed past the dead zone,
  makes a controller `pad`: a second one on the table whose stick drifts a
  little doesn't take over. For the same reason, pulling out a controller
  sends the prompts back to the keyboard only when it is `pad`.
- **A light where there is one.** `Input.has_joy_light()` says whether the
  controller has a light; PlayStation pads do. `set_joy_light()` colours
  it: `light_for()` turns the hue from red at one heart to green when full,
  so three hearts are yellow.

**Screenshot:** ![Options, Controls in the game after a PlayStation pad was picked up: the line at the top reads Controller used last: PlayStation (DualSense Wireless Controller), above the list of actions with their keys and buttons](../../docs/img/06/step-28-game.png)

![The same screen before any controller was used: Controller used last: none yet](../../docs/img/06/step-28-game-none.png)

**Checkpoint:** press **F5**.

1. Choose **Options > Controls** with the keyboard. The top line reads
   `Controller used last: none yet`.
2. With a controller plugged in, press any of its buttons, then open
   **Options > Controls** again: the line names its brand and the name the
   system gives it, such as `Xbox (Xbox Series Controller)`. A pad that
   isn't Xbox, PlayStation or Nintendo reads `Controller (...)`.
3. On a PlayStation pad, start a **New Game**: the light bar turns green.
   Let the dummy hit the hero: each heart lost moves it towards red,
   through yellow at three hearts.

**If it goes wrong:**

- *The line always says `none yet`.* `_input()` in `prompts.gd` must call
  `note_pad()` for a controller event from a device other than `pad`.
- *The brand is right, but the line doesn't change while the screen is
  open.* `controls.gd` must connect `Prompts.pad_changed` to `_show_pad`.
- *A PlayStation pad shows `Xbox`.* Check the vendor IDs: Sony is
  `0x054C`, and `brand_of()` reads the ID with `str(...).to_int()`, since
  some systems give it as text.
- *The light bar stays blue.* `hud.gd` must call `_light()` in `_show()`;
  and only pads with a light have one to set.

**Solution:** [solutions/step-28/](solutions/step-28/)

### Step 29: Glyphs for each brand

**Goal:** show each brand's own buttons in the prompts and the Controls
list, let the player pick the glyphs in Options, and let Nintendo players
confirm in menus with the right button.

**Nodes and settings:**

1. **The brand glyphs.** `assets/ui/prompt_glyphs_brands.png` came in with
   the starter: 12 × 12 glyphs in three rows (Xbox, PlayStation,
   Nintendo), and in each row the bottom, right, left and top buttons, the
   two shoulders, the two triggers, then Start and Select. Replace
   `shell/prompts.gd` with the code below.
2. **Two new options.** Replace `shell/settings.gd` with the code below: it
   keeps `prompt_style` and `menu_confirm`, and saves them in
   `settings.cfg` under `[prompts]`.
3. **Their buttons.** Open `shell/options.tscn`. Add two **Button**
   children of `Panel/Scroll/Menu` and drag them above `Controls`:
   `PromptStyle`, **Text** `Button prompts: Auto`, and `MenuConfirm`,
   **Text** `Menu confirm: Auto`. Replace `shell/options.gd` with the code
   below.

   ![The Options scene with PromptStyle selected and boxed under LargeText in the Scene dock, MenuConfirm below it; the Inspector boxes its Text, Button prompts: Auto, and the button shows under Large text in the panel](../../docs/img/06/step-29.png)

**Code:** `shell/prompts.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## Which kind of device the player used last, the keyboard and mouse or a
## controller, and the key or button each action is bound to, so prompts can
## show what to press. It also says when a controller is plugged in or pulled
## out. An autoload, reached as Prompts.
##
## Every input event says which device sent it in its device property. In
## Godot 4.7 the keyboard is InputEvent.DEVICE_ID_KEYBOARD (16) and the mouse
## InputEvent.DEVICE_ID_MOUSE (32); controllers are numbered from 0, one
## number each. That number also tells which controller the player used
## last, and from its name and maker, which brand it is.

## Emitted when the prompts must show their bindings again: the player
## switched between the keyboard and a controller, or a binding changed.
signal changed
## Emitted when the player picks up another controller.
signal pad_changed

## The brands of controller the prompts tell apart.
enum Brand { UNKNOWN, XBOX, PLAYSTATION, NINTENDO }
## What the player reads for each brand.
const BRAND_NAMES: Dictionary[Brand, String] = {
	Brand.UNKNOWN: "Controller",
	Brand.XBOX: "Xbox",
	Brand.PLAYSTATION: "PlayStation",
	Brand.NINTENDO: "Nintendo",
}
## The makers' USB vendor IDs: Microsoft, Sony and Nintendo.
const VENDORS: Dictionary[int, Brand] = {
	0x045E: Brand.XBOX,
	0x054C: Brand.PLAYSTATION,
	0x057E: Brand.NINTENDO,
}
## Words in a controller's name that give its layout away, for pads made by
## others in a brand's layout, or when the system gives no vendor ID.
const NAME_WORDS: Dictionary[String, Brand] = {
	"xbox": Brand.XBOX,
	"xinput": Brand.XBOX,
	"playstation": Brand.PLAYSTATION,
	"dualshock": Brand.PLAYSTATION,
	"dualsense": Brand.PLAYSTATION,
	"ps3": Brand.PLAYSTATION,
	"ps4": Brand.PLAYSTATION,
	"ps5": Brand.PLAYSTATION,
	"nintendo": Brand.NINTENDO,
	"switch": Brand.NINTENDO,
	"joy-con": Brand.NINTENDO,
}

## Stick moves smaller than this don't count, so a resting stick that drifts
## a little doesn't switch the prompts.
const STICK_DEADZONE := 0.5

## The course's prompt glyphs, one row of 12 x 12 cells: a blank keycap to
## write a key's name on, then a glyph for each controller button.
const ICONS: Texture2D = preload("res://assets/ui/prompt_glyphs.png")
const KEYCAP := Rect2(0, 0, 12, 12)
const PAD_GLYPHS: Dictionary[int, Rect2] = {
	JOY_BUTTON_A: Rect2(12, 0, 12, 12),
	JOY_BUTTON_B: Rect2(24, 0, 12, 12),
	JOY_BUTTON_X: Rect2(36, 0, 12, 12),
	JOY_BUTTON_Y: Rect2(48, 0, 12, 12),
	JOY_BUTTON_DPAD_UP: Rect2(60, 0, 12, 12),
	JOY_BUTTON_DPAD_DOWN: Rect2(60, 0, 12, 12),
	JOY_BUTTON_DPAD_LEFT: Rect2(60, 0, 12, 12),
	JOY_BUTTON_DPAD_RIGHT: Rect2(60, 0, 12, 12),
	JOY_BUTTON_LEFT_STICK: Rect2(72, 0, 12, 12),
	JOY_BUTTON_START: Rect2(84, 0, 12, 12),
	JOY_BUTTON_BACK: Rect2(96, 0, 12, 12),
}
## A name for each controller button, for the Controls list and for buttons
## the atlas has no glyph for.
const PAD_NAMES: Dictionary[int, String] = {
	JOY_BUTTON_A: "A",
	JOY_BUTTON_B: "B",
	JOY_BUTTON_X: "X",
	JOY_BUTTON_Y: "Y",
	JOY_BUTTON_BACK: "Back",
	JOY_BUTTON_GUIDE: "Home",
	JOY_BUTTON_START: "Start",
	JOY_BUTTON_LEFT_STICK: "L3",
	JOY_BUTTON_RIGHT_STICK: "R3",
	JOY_BUTTON_LEFT_SHOULDER: "LB",
	JOY_BUTTON_RIGHT_SHOULDER: "RB",
	JOY_BUTTON_DPAD_UP: "D-pad up",
	JOY_BUTTON_DPAD_DOWN: "D-pad down",
	JOY_BUTTON_DPAD_LEFT: "D-pad left",
	JOY_BUTTON_DPAD_RIGHT: "D-pad right",
}

## The size of a glyph, in pixels.
const GLYPH_SIZE := 12
## Each brand's own glyphs: a row each for Xbox, PlayStation and Nintendo, in
## the order of Brand, and in each row the bottom, right, left and top
## buttons, the shoulders, the triggers, then Start and Select.
const BRAND_ICONS: Texture2D = preload("res://assets/ui/prompt_glyphs_brands.png")
## Each button's column in BRAND_ICONS. Godot names the face buttons by their
## place, not their letter: JOY_BUTTON_A is the bottom button on every pad,
## whatever is printed on it.
const BRAND_COLUMNS: Dictionary[int, int] = {
	JOY_BUTTON_A: 0,
	JOY_BUTTON_B: 1,
	JOY_BUTTON_X: 2,
	JOY_BUTTON_Y: 3,
	JOY_BUTTON_LEFT_SHOULDER: 4,
	JOY_BUTTON_RIGHT_SHOULDER: 5,
	JOY_BUTTON_START: 8,
	JOY_BUTTON_BACK: 9,
}
## What each brand prints on those buttons. A Nintendo pad has B at the
## bottom and A on the right, Y on the left and X on top.
const BRAND_BUTTONS: Dictionary[Brand, Dictionary] = {
	Brand.XBOX: {
		JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y",
		JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB",
		JOY_BUTTON_START: "Menu", JOY_BUTTON_BACK: "View",
	},
	Brand.PLAYSTATION: {
		JOY_BUTTON_A: "Cross", JOY_BUTTON_B: "Circle", JOY_BUTTON_X: "Square", JOY_BUTTON_Y: "Triangle",
		JOY_BUTTON_LEFT_SHOULDER: "L1", JOY_BUTTON_RIGHT_SHOULDER: "R1",
		JOY_BUTTON_START: "Options", JOY_BUTTON_BACK: "Create",
	},
	Brand.NINTENDO: {
		JOY_BUTTON_A: "B", JOY_BUTTON_B: "A", JOY_BUTTON_X: "Y", JOY_BUTTON_Y: "X",
		JOY_BUTTON_LEFT_SHOULDER: "L", JOY_BUTTON_RIGHT_SHOULDER: "R",
		JOY_BUTTON_START: "+", JOY_BUTTON_BACK: "-",
	},
}

## True after the player last used a controller; false after the keyboard
## or the mouse.
var using_controller := false
## The controller used last, by its device number: -1 before any.
var pad := -1
## Its brand, and its name as the system gives it.
var brand := Brand.UNKNOWN
var controller_name := ""


func _ready() -> void:
	# Keep listening while the game is paused, so the pause menu's prompts
	# switch too.
	process_mode = Node.PROCESS_MODE_ALWAYS
	Input.joy_connection_changed.connect(_on_joy_connection_changed)
	apply_menu_confirm()


func _input(event: InputEvent) -> void:
	var controller := using_controller
	# A controller counts as used for a button, or for a stick pushed past the
	# dead zone: a second controller lying on the table, its stick drifting a
	# little, doesn't take over the prompts.
	var from_pad := false
	if event.device == InputEvent.DEVICE_ID_KEYBOARD or event.device == InputEvent.DEVICE_ID_MOUSE:
		controller = false
	elif event is InputEventJoypadButton:
		controller = true
		from_pad = true
	elif event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) > STICK_DEADZONE:
		controller = true
		from_pad = true
	if from_pad and event.device != pad:
		note_pad(event.device, Input.get_joy_name(event.device), Input.get_joy_info(event.device))
	if controller != using_controller:
		using_controller = controller
		changed.emit()


# Godot starts reading a controller the moment it is plugged in, and every
# action is bound to all devices, so a new controller works at once; this only
# tells the player. If the controller pulled out is the one the player last
# used, the prompts go back to the keyboard; pulling out another one, such as
# a second controller lying on the table, changes nothing.
func _on_joy_connection_changed(device: int, connected: bool) -> void:
	if connected:
		var joy_name := Input.get_joy_name(device)
		Toast.show_message("Controller connected: %s" % joy_name if joy_name != "" else "Controller connected")
	else:
		Toast.show_message("Controller disconnected")
		if device == pad:
			note_pad(-1, "", {})
			if using_controller:
				using_controller = false
				changed.emit()


## The brand of a controller, from the maker's vendor ID in `info` (as
## Input.get_joy_info() gives it) or else from words in its name.
static func brand_of(joy_name: String, info: Dictionary) -> Brand:
	# Some systems give the ID as a number, some as text.
	var vendor := str(info.get("vendor_id", "")).to_int()
	if VENDORS.has(vendor):
		return VENDORS[vendor]
	var lower := joy_name.to_lower()
	for word: String in NAME_WORDS:
		if word in lower:
			return NAME_WORDS[word]
	return Brand.UNKNOWN


## Notes the controller the player used last: `device` -1 for none.
func note_pad(device: int, joy_name: String, info: Dictionary) -> void:
	if device == pad and joy_name == controller_name:
		return
	pad = device
	controller_name = joy_name
	brand = brand_of(joy_name, info) if device >= 0 else Brand.UNKNOWN
	pad_changed.emit()
	# Another brand shows other glyphs, and may confirm with another button.
	bindings_changed()


## "PlayStation (DualSense Wireless Controller)", or "none yet".
func pad_text() -> String:
	if pad < 0:
		return "none yet"
	if controller_name == "":
		return BRAND_NAMES[brand]
	return "%s (%s)" % [BRAND_NAMES[brand], controller_name]


## Tells every prompt to show its binding again, after one changed or the
## glyphs did. Resetting the bindings reloads the menus' too, so the menu
## confirm button is set again.
func bindings_changed() -> void:
	apply_menu_confirm()
	changed.emit()


## The brand whose glyphs the prompts show: the one picked in Options, or
## on Auto the brand of the controller used last.
func shown_brand() -> Brand:
	if Settings.prompt_style != Brand.UNKNOWN:
		return Settings.prompt_style as Brand
	return brand


## The button that confirms in menus: the bottom one, or the right one, as
## Nintendo players expect. On Auto, the right one when Nintendo glyphs show.
func confirm_button() -> JoyButton:
	var right := Settings.menu_confirm == Settings.Confirm.RIGHT
	if Settings.menu_confirm == Settings.Confirm.AUTO:
		right = shown_brand() == Brand.NINTENDO
	return JOY_BUTTON_B if right else JOY_BUTTON_A


## Binds the menus' ui_accept to the confirm button and ui_cancel to the
## other one. Only the menus read these two actions, so the game's own
## actions and their remaps stay as they are.
func apply_menu_confirm() -> void:
	var accept := confirm_button()
	_bind_button(&"ui_accept", accept)
	_bind_button(&"ui_cancel", JOY_BUTTON_A if accept == JOY_BUTTON_B else JOY_BUTTON_B)


# Puts `button` in place of every controller button bound to `action`.
func _bind_button(action: StringName, button: JoyButton) -> void:
	for event in InputMap.action_get_events(action):
		if event is InputEventJoypadButton:
			InputMap.action_erase_event(action, event)
	InputMap.action_add_event(action, Settings.make_button(button))


## The name on a key, such as "E". The bindings are physical keys, the key in
## that place on any keyboard, so the name comes from the player's own
## keyboard layout.
func key_label(key: InputEventKey) -> String:
	if key.keycode != KEY_NONE:
		return OS.get_keycode_string(key.keycode)
	return OS.get_keycode_string(DisplayServer.keyboard_get_label_from_physical(key.physical_keycode))


## A controller button's name as the shown brand prints it, such as "A",
## "Cross" or "RB".
func button_name(button: JoyButton) -> String:
	var names: Dictionary = BRAND_BUTTONS.get(shown_brand(), {})
	if names.has(button):
		return names[button]
	if PAD_NAMES.has(button):
		return PAD_NAMES[button]
	return "Button %d" % button


## A controller button's glyph, or null if it has none: from the shown
## brand's row of BRAND_ICONS, or from the course's glyphs for a controller
## of no known brand.
func button_glyph(button: JoyButton) -> Texture2D:
	var shown := shown_brand()
	var glyph := AtlasTexture.new()
	if shown != Brand.UNKNOWN and BRAND_COLUMNS.has(button):
		glyph.atlas = BRAND_ICONS
		glyph.region = Rect2(BRAND_COLUMNS[button] * GLYPH_SIZE, (shown - 1) * GLYPH_SIZE, GLYPH_SIZE, GLYPH_SIZE)
		return glyph
	if not PAD_GLYPHS.has(button):
		return null
	glyph.atlas = ICONS
	glyph.region = PAD_GLYPHS[button]
	return glyph


## The name on the key bound to an action, such as "E", or "" if it has no
## key.
func key_name(action: StringName) -> String:
	var keys := Settings.bindings(action, false)
	if keys.is_empty():
		return ""
	return key_label(keys[0] as InputEventKey)


## The name of the controller button bound to an action, such as "A", or ""
## if it has no button.
func pad_name(action: StringName) -> String:
	var buttons := Settings.bindings(action, true)
	if buttons.is_empty():
		return ""
	return button_name((buttons[0] as InputEventJoypadButton).button_index)


## The glyph of the controller button bound to an action, or null if it has
## no button or the button has no glyph.
func pad_glyph(action: StringName) -> Texture2D:
	var buttons := Settings.bindings(action, true)
	if buttons.is_empty():
		return null
	return button_glyph((buttons[0] as InputEventJoypadButton).button_index)
```

`shell/settings.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## The player's options: volumes, fullscreen, text size, and the keys and
## controller buttons bound to each action. They are saved in
## user://settings.cfg and applied when the game starts. An autoload: every
## scene reaches it as Settings.

const BUSES: Array[StringName] = [&"Master", &"Music", &"SFX"]
const NORMAL_TEXT := 10
const LARGE_TEXT := 20
## The actions the player can bind again in Options > Controls, in the order
## the list shows them, each with the name the list gives it. Each game lists
## its own actions here once it has made them in the Input Map.
const REMAPPABLE: Dictionary[StringName, String] = {
	&"move_left": "Move left",
	&"move_right": "Move right",
	&"down": "Down",
	&"jump": "Jump",
	&"attack": "Attack",
	&"dash": "Dash",
	&"guard": "Guard",
	&"talk": "Talk",
	&"pause": "Pause",
}
## The device an Input Map event names to mean every keyboard and every
## controller, as the project's own bindings do.
const ALL_DEVICES := -1

## Where the options are saved. The tests point it at a file of their own.
var path := "user://settings.cfg"
## Each bus's volume, from 0.0 (silent) to 1.0 (full).
var volumes: Dictionary[StringName, float] = {&"Master": 1.0, &"Music": 0.8, &"SFX": 0.8}
var fullscreen := false
var large_text := false
## Which buttons the prompts show: 0 the controller's own (Auto), or a
## brand's, numbered as Prompts.Brand numbers them (1 Xbox, 2 PlayStation,
## 3 Nintendo).
var prompt_style := 0
## Which button confirms in menus: on Auto the right one when Nintendo
## glyphs show, else the bottom one.
enum Confirm { AUTO, BOTTOM, RIGHT }
var menu_confirm := Confirm.AUTO

# The menus' shared theme: large text doubles its font size. (A const can't
# be changed, so this is a var.)
var _theme: Theme = preload("res://assets/ui/ui_kit.tres")


func _ready() -> void:
	load_settings()
	apply()


## Reads the saved options. A missing file or value keeps the default, and an
## action with no saved keys or buttons keeps the project's own.
func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(path) != OK:
		return
	for bus in BUSES:
		volumes[bus] = clampf(config.get_value("audio", bus, volumes[bus]), 0.0, 1.0)
	fullscreen = config.get_value("display", "fullscreen", fullscreen)
	large_text = config.get_value("display", "large_text", large_text)
	prompt_style = clampi(config.get_value("prompts", "style", prompt_style), 0, 3)
	menu_confirm = clampi(config.get_value("prompts", "confirm", menu_confirm), 0, 2) as Confirm
	for action in REMAPPABLE:
		if config.has_section_key("keys", action):
			var keys: Array[InputEvent] = []
			for code: int in config.get_value("keys", action):
				keys.append(make_key(code as Key))
			_replace(action, false, keys)
		if config.has_section_key("pad", action):
			var buttons: Array[InputEvent] = []
			for index: int in config.get_value("pad", action):
				buttons.append(make_button(index as JoyButton))
			_replace(action, true, buttons)


## Writes the options, keeping any other sections already in the file. Each
## action's keys are saved as physical key codes and its controller buttons
## as button numbers.
func save_settings() -> void:
	var config := ConfigFile.new()
	config.load(path)
	for bus in BUSES:
		config.set_value("audio", bus, volumes[bus])
	config.set_value("display", "fullscreen", fullscreen)
	config.set_value("display", "large_text", large_text)
	config.set_value("prompts", "style", prompt_style)
	config.set_value("prompts", "confirm", menu_confirm)
	for action in REMAPPABLE:
		var keys: Array[int] = []
		for key in bindings(action, false):
			keys.append((key as InputEventKey).physical_keycode)
		config.set_value("keys", action, keys)
		var buttons: Array[int] = []
		for button in bindings(action, true):
			buttons.append((button as InputEventJoypadButton).button_index)
		config.set_value("pad", action, buttons)
	config.save(path)


## Applies the options to the audio buses, the window and the menu theme.
func apply() -> void:
	for bus in BUSES:
		var index := AudioServer.get_bus_index(bus)
		if index >= 0:
			AudioServer.set_bus_volume_linear(index, volumes[bus])
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != mode:
		DisplayServer.window_set_mode(mode)
	_theme.default_font_size = LARGE_TEXT if large_text else NORMAL_TEXT


## An action's keys (pad false) or its controller buttons (pad true). The
## stick isn't listed: the player can't bind it again.
func bindings(action: StringName, pad: bool) -> Array[InputEvent]:
	var found: Array[InputEvent] = []
	for event in InputMap.action_get_events(action):
		if (pad and event is InputEventJoypadButton) or (not pad and event is InputEventKey):
			found.append(event)
	return found


## Binds an action to one key or one controller button, in place of all its
## keys or all its buttons. A stick bound to the action still works.
func rebind(action: StringName, event: InputEvent) -> void:
	if event is InputEventKey:
		_replace(action, false, [make_key((event as InputEventKey).physical_keycode)])
	elif event is InputEventJoypadButton:
		_replace(action, true, [make_button((event as InputEventJoypadButton).button_index)])


## The other action, of those the player can bind, that already uses this
## key or controller button, or &"" if none does.
func action_using(event: InputEvent, except: StringName) -> StringName:
	for action in REMAPPABLE:
		if action == except:
			continue
		for bound in bindings(action, event is InputEventJoypadButton):
			if _same(bound, event):
				return action
	return &""


## Binds an action to this key or button, and gives the other action that
## used it the keys or buttons the first one had: the two swap.
func swap(action: StringName, other: StringName, event: InputEvent) -> void:
	var pad := event is InputEventJoypadButton
	var old := bindings(action, pad)
	rebind(action, event)
	_replace(other, pad, old)


## Puts every action back as the project's Input Map has it.
func reset_bindings() -> void:
	InputMap.load_from_project_settings()


## A binding for the key in this place on the keyboard, on every keyboard.
func make_key(code: Key) -> InputEventKey:
	var key := InputEventKey.new()
	key.device = ALL_DEVICES
	key.physical_keycode = code
	return key


## A binding for this button, on every controller.
func make_button(index: JoyButton) -> InputEventJoypadButton:
	var button := InputEventJoypadButton.new()
	button.device = ALL_DEVICES
	button.button_index = index
	return button


# True if two bindings are the same key, or the same controller button.
func _same(a: InputEvent, b: InputEvent) -> bool:
	if a is InputEventKey and b is InputEventKey:
		return (a as InputEventKey).physical_keycode == (b as InputEventKey).physical_keycode
	if a is InputEventJoypadButton and b is InputEventJoypadButton:
		return (a as InputEventJoypadButton).button_index == (b as InputEventJoypadButton).button_index
	return false


# Takes away an action's keys or buttons and binds it to these instead.
func _replace(action: StringName, pad: bool, events: Array[InputEvent]) -> void:
	for old in bindings(action, pad):
		InputMap.action_erase_event(action, old)
	for event in events:
		InputMap.action_add_event(action, event)
```

`shell/options.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name OptionsScreen
extends Control
## The options screen, opened over the title or the pause menu. Each change
## applies at once, and closing the screen saves them all. Controls opens the
## list of bindings. Button prompts and Menu confirm each step through their
## choices when pressed.

signal closed

## The Button prompts choices, in the order of Prompts.Brand.
const PROMPT_STYLES: Array[String] = ["Auto", "Xbox", "PlayStation", "Nintendo"]
## The Menu confirm choices, in the order of Settings.Confirm.
const CONFIRMS: Array[String] = ["Auto", "Bottom", "Right"]

@onready var _menu: MenuButtons = $Panel/Scroll/Menu
@onready var _master: HSlider = $Panel/Scroll/Menu/Master
@onready var _music: HSlider = $Panel/Scroll/Menu/Music
@onready var _sfx: HSlider = $Panel/Scroll/Menu/Effects
@onready var _fullscreen: CheckButton = $Panel/Scroll/Menu/Fullscreen
@onready var _large_text: CheckButton = $Panel/Scroll/Menu/LargeText
@onready var _prompt_style: Button = $Panel/Scroll/Menu/PromptStyle
@onready var _menu_confirm: Button = $Panel/Scroll/Menu/MenuConfirm
@onready var _controls_button: Button = $Panel/Scroll/Menu/Controls
@onready var _back: Button = $Panel/Scroll/Menu/Back
@onready var _controls: ControlsScreen = $Controls


func _ready() -> void:
	hide()
	_master.value_changed.connect(_on_volume_changed.bind(&"Master"))
	_music.value_changed.connect(_on_volume_changed.bind(&"Music"))
	_sfx.value_changed.connect(_on_volume_changed.bind(&"SFX"))
	_fullscreen.toggled.connect(_on_fullscreen_toggled)
	_large_text.toggled.connect(_on_large_text_toggled)
	_prompt_style.pressed.connect(_on_prompt_style_pressed)
	_menu_confirm.pressed.connect(_on_menu_confirm_pressed)
	_controls_button.pressed.connect(_controls.open)
	_controls.closed.connect(_controls_button.grab_focus)
	_back.pressed.connect(close)


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and (event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause")):
		close()
		get_viewport().set_input_as_handled()


## Shows the screen with the current options and focuses its first item.
func open() -> void:
	_master.set_value_no_signal(Settings.volumes[&"Master"])
	_music.set_value_no_signal(Settings.volumes[&"Music"])
	_sfx.set_value_no_signal(Settings.volumes[&"SFX"])
	_fullscreen.set_pressed_no_signal(Settings.fullscreen)
	_large_text.set_pressed_no_signal(Settings.large_text)
	_show_choices()
	show()
	_menu.focus_first()


## Saves the options and hides the screen. A new menu confirm button takes
## over only now: swapping it under the player's thumb, while they press it,
## would lose them in the menu.
func close() -> void:
	Settings.save_settings()
	Prompts.bindings_changed()
	hide()
	closed.emit()


func _on_volume_changed(value: float, bus: StringName) -> void:
	Settings.volumes[bus] = value
	Settings.apply()


func _on_fullscreen_toggled(on: bool) -> void:
	Settings.fullscreen = on
	Settings.apply()


func _on_large_text_toggled(on: bool) -> void:
	Settings.large_text = on
	Settings.apply()


func _on_prompt_style_pressed() -> void:
	Settings.prompt_style = (Settings.prompt_style + 1) % PROMPT_STYLES.size()
	# The prompts change at once; the menus' buttons when the screen closes.
	Prompts.changed.emit()
	_show_choices()


func _on_menu_confirm_pressed() -> void:
	Settings.menu_confirm = ((Settings.menu_confirm + 1) % CONFIRMS.size()) as Settings.Confirm
	_show_choices()


# Shows each choice on its button. Auto says which button it comes to.
func _show_choices() -> void:
	_prompt_style.text = "Button prompts: %s" % PROMPT_STYLES[Settings.prompt_style]
	var confirm := "Menu confirm: %s" % CONFIRMS[Settings.menu_confirm]
	if Settings.menu_confirm == Settings.Confirm.AUTO:
		confirm += " (right)" if Prompts.confirm_button() == JOY_BUTTON_B else " (bottom)"
	_menu_confirm.text = confirm
```

**Why it works:**

- **Places, not letters.** Godot's `JOY_BUTTON_A` is the bottom button on
  every pad, so the bindings never change with the brand; only what the
  prompts print does. `BRAND_COLUMNS` turns a button into its column on
  the sheet, the brand picks the row, and an `AtlasTexture` cuts out the
  cell. On a Nintendo pad the bottom button is printed B, so its column
  holds a B, and `BRAND_BUTTONS` names it "B" too.
- **Auto, or the player's choice.** `shown_brand()` is the one place that
  decides: the brand picked in Options, or on Auto the brand of the
  controller used last. A controller of no known brand keeps the shell's
  own glyphs. Every prompt asks `button_name()` and `button_glyph()`, so
  they all follow at once when `changed` is emitted.
- **Confirm in menus only.** The menus read only `ui_accept` and
  `ui_cancel`, so `apply_menu_confirm()` swaps the buttons of those two
  and the game's actions keep their remaps. It runs when Options closes,
  not while the player's thumb is on the button that confirms.

**Screenshot:** ![Options in the game with Button prompts: Nintendo picked and focused, and below it Menu confirm: Auto (right)](../../docs/img/06/step-29-game.png)

![Options, Controls with PlayStation prompts: the Controller column reads Cross for Jump, Square for Attack, R1 for Dash and L1 for Guard](../../docs/img/06/step-29-game-controls.png)

![The pause menu with Nintendo prompts: the hints at the bottom read A Select and B Back, with A the right button and B the bottom one](../../docs/img/06/step-29-game-pause.png)

**Checkpoint:** press **F5**.

1. Choose **Options**. Press **Button prompts** three times: it reads
   Auto, Xbox, PlayStation, then Nintendo. **Menu confirm** reads
   `Auto (right)` while Nintendo is picked, and `Auto (bottom)` for the
   others.
2. With Button prompts on PlayStation, open **Controls**: the Controller
   column reads Cross, Square, R1, L1, Triangle and Options.
3. Pick Nintendo, close Options, start a **New Game** and press **Start**
   on a controller (with the keyboard the hints show keys). The hints read
   **A** Select and **B** Back: the right button selects and the bottom
   one goes back.
4. Set Button prompts back to **Auto**. With a controller of a known brand
   plugged in, press one of its buttons: the prompts show its own glyphs.

**If it goes wrong:**

- *Every brand shows the same glyphs.* `button_glyph()` must take the row
  from `shown_brand()`, `(brand - 1) * GLYPH_SIZE`: row 0 is Xbox, as
  `Brand.UNKNOWN` is 0 and has no row.
- *On Nintendo the bottom button reads A.* The bottom button is
  `JOY_BUTTON_A` in Godot; in `BRAND_BUTTONS` it is printed "B".
- *After choosing Menu confirm: Right, the bottom button still confirms.*
  `close()` in `options.gd` must call `Prompts.bindings_changed()`, which
  runs `apply_menu_confirm()`.
- *Jump moved to the right button too.* `apply_menu_confirm()` must change
  only `ui_accept` and `ui_cancel`.

**Solution:** [solutions/step-29/](solutions/step-29/)

### Step 30: Remaps that survive a restart

**Goal:** write `settings.cfg` as safely as the save slots: with a version
key, to a `.tmp` file renamed over the old one, keeping the last good file
as `.bak`, and read it so that a broken file or one bad value never costs
the player the rest of their options.

**Nodes and settings:**

1. No new nodes. Replace `shell/settings.gd` with the code below.
2. `options.gd` and `controls.gd` call `save_settings()` as before; it now
   returns an `Error`, which they may ignore.

   ![The script editor on settings.gd, at the end of save_settings(): the file is saved to path + ".tmp", the good one renamed to ".bak", then the .tmp renamed over settings.cfg](../../docs/img/06/step-30.png)

**Code:** `shell/settings.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## The player's options: volumes, fullscreen, text size, the prompts, and the
## keys and controller buttons bound to each action. They are saved in
## user://settings.cfg and applied when the game starts. An autoload: every
## scene reaches it as Settings.
##
## The file is written safely: to settings.cfg.tmp first, then renamed over
## settings.cfg, with the good file it replaces kept as settings.cfg.bak. A
## missing or broken file loads the .bak, and a value that is missing or of
## the wrong kind keeps its default without losing the others.

## The file's format. Files from before step 30 have no version and read the
## same way.
const VERSION := 1

const BUSES: Array[StringName] = [&"Master", &"Music", &"SFX"]
const NORMAL_TEXT := 10
const LARGE_TEXT := 20
## The actions the player can bind again in Options > Controls, in the order
## the list shows them, each with the name the list gives it. Each game lists
## its own actions here once it has made them in the Input Map.
const REMAPPABLE: Dictionary[StringName, String] = {
	&"move_left": "Move left",
	&"move_right": "Move right",
	&"down": "Down",
	&"jump": "Jump",
	&"attack": "Attack",
	&"dash": "Dash",
	&"guard": "Guard",
	&"talk": "Talk",
	&"pause": "Pause",
}
## The device an Input Map event names to mean every keyboard and every
## controller, as the project's own bindings do.
const ALL_DEVICES := -1

## Where the options are saved. The tests point it at a file of their own.
var path := "user://settings.cfg"
## Each bus's volume, from 0.0 (silent) to 1.0 (full).
var volumes: Dictionary[StringName, float] = {&"Master": 1.0, &"Music": 0.8, &"SFX": 0.8}
var fullscreen := false
var large_text := false
## Which buttons the prompts show: 0 the controller's own (Auto), or a
## brand's, numbered as Prompts.Brand numbers them (1 Xbox, 2 PlayStation,
## 3 Nintendo).
var prompt_style := 0
## Which button confirms in menus: on Auto the right one when Nintendo
## glyphs show, else the bottom one.
enum Confirm { AUTO, BOTTOM, RIGHT }
var menu_confirm := Confirm.AUTO

# The menus' shared theme: large text doubles its font size. (A const can't
# be changed, so this is a var.)
var _theme: Theme = preload("res://assets/ui/ui_kit.tres")


func _ready() -> void:
	load_settings()
	apply()


## Reads the saved options, from the .bak if settings.cfg is missing or
## broken. A missing value, or one of the wrong kind, keeps the default, and
## an action with no good saved keys or buttons keeps the project's own.
func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(path) != OK and config.load(path + ".bak") != OK:
		return
	for bus in BUSES:
		volumes[bus] = clampf(_read(config, "audio", bus, volumes[bus]), 0.0, 1.0)
	fullscreen = _read(config, "display", "fullscreen", fullscreen)
	large_text = _read(config, "display", "large_text", large_text)
	prompt_style = clampi(_read(config, "prompts", "style", prompt_style), 0, 3)
	menu_confirm = clampi(_read(config, "prompts", "confirm", menu_confirm), 0, 2) as Confirm
	for action in REMAPPABLE:
		var keys := _read_codes(config, "keys", action)
		if not keys.is_empty():
			var events: Array[InputEvent] = []
			for code in keys:
				events.append(make_key(code as Key))
			_replace(action, false, events)
		# Buttons are saved by their place on the pad (JOY_BUTTON_A is the
		# bottom one), so a remap made on one brand of pad works on any.
		var buttons := _read_codes(config, "pad", action)
		if not buttons.is_empty():
			var events: Array[InputEvent] = []
			for index in buttons:
				events.append(make_button(index as JoyButton))
			_replace(action, true, events)


## Writes the options, keeping any other sections already in the file. Each
## action's keys are saved as physical key codes and its controller buttons
## as button numbers. The file is written to .tmp first and then renamed, so
## a crash mid-write can't leave a half-written settings.cfg.
func save_settings() -> Error:
	var config := ConfigFile.new()
	var good := config.load(path) == OK
	config.set_value("meta", "version", VERSION)
	for bus in BUSES:
		config.set_value("audio", bus, volumes[bus])
	config.set_value("display", "fullscreen", fullscreen)
	config.set_value("display", "large_text", large_text)
	config.set_value("prompts", "style", prompt_style)
	config.set_value("prompts", "confirm", menu_confirm)
	for action in REMAPPABLE:
		var keys: Array[int] = []
		for key in bindings(action, false):
			keys.append((key as InputEventKey).physical_keycode)
		config.set_value("keys", action, keys)
		var buttons: Array[int] = []
		for button in bindings(action, true):
			buttons.append((button as InputEventJoypadButton).button_index)
		config.set_value("pad", action, buttons)
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var error := config.save(path + ".tmp")
	if error != OK:
		return error
	# Only a good file becomes the backup; a broken one is just replaced.
	if good:
		DirAccess.rename_absolute(path, path + ".bak")
	return DirAccess.rename_absolute(path + ".tmp", path)


## Applies the options to the audio buses, the window and the menu theme.
func apply() -> void:
	for bus in BUSES:
		var index := AudioServer.get_bus_index(bus)
		if index >= 0:
			AudioServer.set_bus_volume_linear(index, volumes[bus])
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != mode:
		DisplayServer.window_set_mode(mode)
	_theme.default_font_size = LARGE_TEXT if large_text else NORMAL_TEXT


## An action's keys (pad false) or its controller buttons (pad true). The
## stick isn't listed: the player can't bind it again.
func bindings(action: StringName, pad: bool) -> Array[InputEvent]:
	var found: Array[InputEvent] = []
	for event in InputMap.action_get_events(action):
		if (pad and event is InputEventJoypadButton) or (not pad and event is InputEventKey):
			found.append(event)
	return found


## Binds an action to one key or one controller button, in place of all its
## keys or all its buttons. A stick bound to the action still works.
func rebind(action: StringName, event: InputEvent) -> void:
	if event is InputEventKey:
		_replace(action, false, [make_key((event as InputEventKey).physical_keycode)])
	elif event is InputEventJoypadButton:
		_replace(action, true, [make_button((event as InputEventJoypadButton).button_index)])


## The other action, of those the player can bind, that already uses this
## key or controller button, or &"" if none does.
func action_using(event: InputEvent, except: StringName) -> StringName:
	for action in REMAPPABLE:
		if action == except:
			continue
		for bound in bindings(action, event is InputEventJoypadButton):
			if _same(bound, event):
				return action
	return &""


## Binds an action to this key or button, and gives the other action that
## used it the keys or buttons the first one had: the two swap.
func swap(action: StringName, other: StringName, event: InputEvent) -> void:
	var pad := event is InputEventJoypadButton
	var old := bindings(action, pad)
	rebind(action, event)
	_replace(other, pad, old)


## Puts every action back as the project's Input Map has it.
func reset_bindings() -> void:
	InputMap.load_from_project_settings()


## A binding for the key in this place on the keyboard, on every keyboard.
func make_key(code: Key) -> InputEventKey:
	var key := InputEventKey.new()
	key.device = ALL_DEVICES
	key.physical_keycode = code
	return key


## A binding for this button, on every controller.
func make_button(index: JoyButton) -> InputEventJoypadButton:
	var button := InputEventJoypadButton.new()
	button.device = ALL_DEVICES
	button.button_index = index
	return button


# True if two bindings are the same key, or the same controller button.
func _same(a: InputEvent, b: InputEvent) -> bool:
	if a is InputEventKey and b is InputEventKey:
		return (a as InputEventKey).physical_keycode == (b as InputEventKey).physical_keycode
	if a is InputEventJoypadButton and b is InputEventJoypadButton:
		return (a as InputEventJoypadButton).button_index == (b as InputEventJoypadButton).button_index
	return false


# Takes away an action's keys or buttons and binds it to these instead.
func _replace(action: StringName, pad: bool, events: Array[InputEvent]) -> void:
	for old in bindings(action, pad):
		InputMap.action_erase_event(action, old)
	for event in events:
		InputMap.action_add_event(action, event)


# A saved value, or `default` if it is missing or of another kind: a volume
# saved as text doesn't stop the rest of the file loading.
func _read(config: ConfigFile, section: String, key: String, default: Variant) -> Variant:
	var value: Variant = config.get_value(section, key, default)
	if typeof(value) == typeof(default):
		return value
	if typeof(default) == TYPE_FLOAT and typeof(value) == TYPE_INT:
		return float(value)
	return default


# A saved list of key codes or button numbers, or [] if it is missing or
# isn't a list of whole numbers.
func _read_codes(config: ConfigFile, section: String, action: StringName) -> Array[int]:
	var codes: Array[int] = []
	var value: Variant = config.get_value(section, action, [])
	if not value is Array:
		return codes
	for code: Variant in value:
		if not code is int:
			return []
		codes.append(code)
	return codes
```

**Why it works:**

- **Never half a file.** `ConfigFile.save()` writes `settings.cfg.tmp`;
  only when that has worked is the old file renamed to `.bak` and the new
  one renamed into its place with `DirAccess.rename_absolute()`. A crash
  in the middle leaves the old file, the new one, or the old one as
  `.bak`, which `load_settings()` reads: never a mixture. The saves in
  `shell/saves.gd` work the same way.
- **One bad value, not a bad file.** `_read()` gives the saved value only
  when it is the kind the default is, so a volume saved as text keeps its
  default and the next line still loads. `_read_codes()` does the same for
  each action's list of keys or buttons. If the whole file can't be read,
  `load_settings()` reads the `.bak`.
- **Buttons by place.** A button is saved as its number, `JOY_BUTTON_Y` for
  the top one, not as what is printed on it. Jump moved to Triangle on a
  PlayStation pad is on Y on an Xbox pad and X on a Nintendo pad: the same
  top button, named by step 29's prompts.
- **A version for later.** `[meta] version = 1` says which format the file
  is in. Files from before this step have none and read the same way; a
  later game that changes the format can tell old files apart.

**Screenshot:** ![Options, Controls after the game was started again: Jump reads U for the keyboard and Triangle for the controller, with PlayStation prompts](../../docs/img/06/step-30-game.png)

**Checkpoint:** press **F5**.

1. Choose **Options > Controls**, and bind **Jump** to **U** and to the top
   button of a controller. Close Controls and Options, choose **Quit**, and
   press **F5** again. Options > Controls still shows Jump on U and on the
   top button.
2. Choose **Project > Open User Data Folder** in the editor. Next to
   `settings.cfg` are `settings.cfg.bak` and no `.tmp`. Open
   `settings.cfg` in a text editor: its first section is `[meta]` with
   `version=1`.
3. With the game closed, delete the `)` at the very end of the last line
   of `settings.cfg`, as if the game had stopped while writing it, and
   save it. Press **F5**: the Output shows `ConfigFile parse error ...
   Expected ')'`, and the options load from `settings.cfg.bak`, one change
   older. Change any option and close Options: `settings.cfg` is whole
   again, and the `.bak` is still the last good file.

**If it goes wrong:**

- *Each restart forgets the remap.* `controls.gd` must call
  `Settings.save_settings()` after a change, and `settings.gd` must load in
  `_ready()` before `apply()`.
- *A `settings.cfg.tmp` stays in the folder.* The last line of
  `save_settings()` must rename `path + ".tmp"` to `path`.
- *The game stops with 'Invalid type in utility function "clampf()".
  Cannot convert argument 1 from String to float.'* A value of the wrong
  kind reached `clampf()`: read every value through `_read()`.
- *A broken file resets everything.* `load_settings()` must try
  `path + ".bak"` when `config.load(path)` fails.
- *Nonsense typed into the file loads anyway.* `ConfigFile` reads what it
  can: a stray line, or a `[` with no `]`, may still parse, and the values
  it can't find keep their defaults. Only a file it can't read at all,
  such as one cut short, falls back to the `.bak`.

**Solution:** [solutions/step-30/](solutions/step-30/)

## Wrap-up

### Step 31: How the art and sounds were made, and export

**Goal:** see how the lesson's art and sounds are rebuilt from their
sources, then build the game as a Windows program, `State Machine
Hero.exe`.

**Nodes and settings:** the first half is optional and changes nothing in
your project. It runs in the course folder, the one that holds the course's
`tools/` folder and this lesson's `source/` folder. The public copy of the
course has neither, because the art and sounds aren't released for reuse.
If your copy has no `source/` folder, read the table and go on to item 1.

The sources, in `source/` beside this README:

| File | What it is | What it makes |
| --- | --- | --- |
| `art/hero.lua` | A Lua script that Aseprite runs | The hero's paper doll on two pages, one sheet per layer: body, tunic, hair, and the two tool layers, the sword (6tla) and the shield (7tlb), every row tagged with its frames' milliseconds |
| `art/hermit.lua` | The same | The hermit's doll, using the layers the hero lacks: a robe, a cloak (2clo), a beard, a hood and a staff |
| `art/creatures.lua`, `art/objects.lua` | The same | The thornback and the dummy; the falling log, the thorn trap and the exit gate, one row per state |
| `art/forest_tiles.lua`, `art/props.lua`, `art/effects.lua` | The same | The ground tiles and the two layers of forest behind; the shrines and other props with their shadows; the hit, dust, stars, clank and heal effects |
| `art/hud.lua`, `art/title_logo.lua` | The same | The hearts, the speech bubble and the level card, and the title |
| `art/course_ui.lua` | The same | Copies the course's font, menu kit, button prompts and, new in this game, the brand glyphs into `assets/ui/` |
| `audio/*.bfxr` | Bfxr sound settings, as bfxr.net saves them | The twenty-five sound effects |
| `audio/music_forest_adventure.ceol` | A Boscaceoil Blue song | The forest music |

The dolls' timings, such as 80, 55 and 125 ms for the run, are written in
`hero.lua` as tags on the frames. `tools/make_resources.gd` turns each
doll's tags into an AnimationLibrary, `char_hero_animations.tres` and
`char_hermit_animations.tres`, with two tracks per animation, page and
cell, which the doll script hands to every layer, so every layer changes
frame at the same moment: drawn once, used everywhere.

To run the builds you need Git Bash, Aseprite (1.2.15 or later), the Godot
4.7.2 console build (`Godot_v4.7.2-stable_win64_console.exe`), Node.js with
the Bfxr2 library, and Boscaceoil Blue 3.1.2. Copy
`tools/local.env.example` to `tools/local.env` and put the path to each one
in it; the course's own `README.md` lists them. Then, in Git Bash in the
course folder:

- `bash tools/build_art.sh projects/06-state-machine-hero` prints one line
  per script, then `art ok (32 sheets)`, `make_resources: wrote 9
  resource(s)` and `starter built (98 files)`, and ends with
  `manifest updated (102 files)`.
- `bash tools/build_audio.sh projects/06-state-machine-hero` prints a
  `rendered` line for each of the twenty-five sounds, then `exported` for
  `music_forest_adventure.wav` with `16 bars, 1209600 frames, 0 clipped`.
- `git status projects/06-state-machine-hero` then lists no file in
  `assets/`: both builds wrote them all again, and nothing changed.

Now the export, in your own project:

1. **Export templates.** If you installed them for an earlier game, Godot
   still has them. If not, choose **Editor > Manage Export Templates**,
   click **Go Online** if it says it's offline, tick **Windows x86_64**
   under **Available Templates > Desktop > Windows** and click **Install
   Selected Templates**.

   ![The Export Template Manager: version 4.7.2.stable on the left; under Installed Templates, Windows x86_64 is boxed](../../docs/img/06/step-31-templates.png)
2. **A folder for the build.** In the FileSystem dock, make a folder named
   `build`.
3. **The Windows preset.** Choose **Project > Export**, click **Add...**
   and pick **Windows Desktop**. Then set:

   | Where | Setting | Value |
   | --- | --- | --- |
   | Above the tabs | **Export Path** | `build/State Machine Hero.exe` |
   | **Options** tab | **Binary Format > Embed PCK** | On |
   | **Resources** tab | **Filters to exclude files/folders from project** | `tests/*` |

   ![The Export dialog's Resources tab for the Windows Desktop preset: the box under "Filters to exclude files/folders from project", boxed, reads tests/*](../../docs/img/06/step-31-resources.png)
4. **Export.** Click **Export Project...**, untick **Export With Debug** and
   click **Save**.

**Code:** none.

**Why it works:** an export template is Godot's engine built without the
editor; exporting packs the game's resources beside it, and **Embed PCK**
puts them inside the `.exe`. The state machines are nodes and scripts, and
the animation libraries, the AnimationTree and the TileSets are resources
like any other, so they all travel with the game. Options and saves live
in `%APPDATA%\Godot\app_userdata\State Machine Hero`, where step 30's
`settings.cfg` and its `.bak` sit beside the `saves` folder. Without
**Export With Debug** the build is a release one: `OS.is_debug_build()` is
false, so F3 and F4, your tools from steps 10 and 27, do nothing there.

**Screenshot:** ![The Export dialog with the Windows Desktop preset: Export Path, boxed, reads build/State Machine Hero.exe; on the Options tab, Binary Format > Embed PCK, boxed, is On](../../docs/img/06/step-31.png)

**Checkpoint:** in Windows Explorer, open your project's `build` folder.
`State Machine Hero.exe` is there, a little over 100 MB. Double-click it: the title
opens with its music. Put the keyboard aside and play the Clearing with a
controller: the stick or D-pad to run, the bottom button to jump, the left
button to attack, the right shoulder to dash and the left shoulder to
guard.

**If it goes wrong:** *the Export dialog says the export templates for this
platform are missing.* Do item 1 again.

**Solution:** [solutions/step-31/](solutions/step-31/)

### Step 32: Run the tests

**Goal:** copy the lesson's tests into your project and run them all on one
screen: every test should read PASS.

**Nodes and settings:**

1. In Windows Explorer, open this lesson's `starter` folder and copy its
   `tests` folder into your project folder, next to `project.godot`.
2. Switch back to Godot. The FileSystem dock now shows `tests` with eight
   files: `run_tests.gd`, `run_tests.tscn`, `run_tests_screen.gd`, and the
   tests themselves, `test_part1.gd` to `test_part4.gd` and
   `test_wrapup.gd`.
3. Double-click `tests/run_tests.tscn` to open it.

**Code:** nothing to type. This is the screen's script,
`tests/run_tests_screen.gd`, which you copied in:

```gdscript
# SPDX-License-Identifier: MIT
extends Control
## Runs every test in tests/ and lists the results: open tests/run_tests.tscn
## and press F6. The tests change scenes and pause the game, so they can't run
## inside this screen. It starts a second Godot instead, without a window,
## running tests/run_tests.gd as tools/check_projects.sh does, and shows each
## line that one writes to its report file.

## Where the second Godot writes its results, one line per test.
const REPORT := "user://test_report.txt"
## How fast Up and Down scroll the list, in pixels per second.
const SCROLL_SPEED := 120.0
const COLORS: Dictionary[String, Color] = {
	"PASS": Color("9dd97f"),
	"FAIL": Color("f27e73"),
	"PENDING": Color("fcf178"),
}

## The second Godot's process ID, or -1 once it has finished.
var _pid := -1
## How many of the report's lines the list shows already.
var _shown := 0
var _seconds := 0.0
## True once the report's last line, the count of passes and failures, is in.
var _done := false
var _counts := RegEx.create_from_string("^(\\d+) passed, (\\d+) failed, (\\d+) pending$")

@onready var _summary: Label = $Column/Summary
@onready var _results: RichTextLabel = $Column/Results


func _ready() -> void:
	var report := ProjectSettings.globalize_path(REPORT)
	if FileAccess.file_exists(REPORT):
		DirAccess.remove_absolute(report)
	# --fixed-fps 60 runs the game's clock at 60 frames a second however fast
	# the frames really come, so the bot's minutes of play take seconds.
	var arguments := PackedStringArray([
		"--headless",
		"--fixed-fps", "60",
		"--path", ProjectSettings.globalize_path("res://"),
		"--script", "res://tests/run_tests.gd",
		"--", "--report=" + report,
	])
	_pid = OS.create_process(OS.get_executable_path(), arguments)
	if _pid < 0:
		_summary.text = "Godot couldn't start the tests."


func _process(delta: float) -> void:
	var scroll := Input.get_axis(&"ui_up", &"ui_down")
	if scroll != 0.0:
		_results.get_v_scroll_bar().value += scroll * SCROLL_SPEED * delta
	if _pid < 0:
		return
	_seconds += delta
	var finished := not OS.is_process_running(_pid)
	_show_new_lines()
	if finished:
		_pid = -1
		if not _done:
			_summary.text = "The tests stopped before the end. Run them from the command line to see why."
	elif not _done:
		_summary.text = "Running the tests... %d s" % _seconds


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		get_tree().quit()


# Closing the window early stops the second Godot too.
func _exit_tree() -> void:
	if _pid >= 0 and OS.is_process_running(_pid):
		OS.kill(_pid)


# Adds the report's new lines to the list. A line counts once it ends with a
# line break, so a line still being written waits for the next frame.
func _show_new_lines() -> void:
	if not FileAccess.file_exists(REPORT):
		return
	var text := FileAccess.get_file_as_string(REPORT)
	var lines := text.split("\n")
	lines.remove_at(lines.size() - 1)  # after the last break: unfinished or ""
	for i in range(_shown, lines.size()):
		var line := lines[i].strip_edges()
		var found := _counts.search(line)
		if found:
			_done = true
			_summary.text = "%s passed, %s failed, %s pending" % [
				found.get_string(1), found.get_string(2), found.get_string(3)]
			continue
		var kind := line.get_slice(" ", 0)
		if COLORS.has(kind):
			_results.push_color(COLORS[kind])
			_results.add_text(kind)
			_results.pop()
			_results.add_text(line.trim_prefix(kind) + "\n")
		else:
			_results.add_text(line + "\n")
	_shown = lines.size()
```

**Why it works:** each test is a function named `test_sNN_...`, after the
step that makes it pass. A test that ends at a step, such as
`test_s01_s05_main_scene_is_the_forest`, checks something a later step
replaces: from step 6 the game opens on the title. The screen runs the
tests in a second Godot with `--fixed-fps 60`: the game's clock then
moves a sixtieth of a second each frame however fast the frames come, so step 27's
bot plays its nine minutes of the forest in well under a minute, and the
tests give the same result on a fast machine and a slow one. Every test
saves into `user://test_saves`, never over your own saves or options.

**Screenshot:** ![The test screen open in the editor: run_tests.tscn is boxed in the FileSystem dock, in the tests folder](../../docs/img/06/step-32.png)

**Checkpoint:** with `run_tests.tscn` open, press **F6** (Run Current
Scene).

- PASS lines appear one after another for about a minute.
- At the end the top line reads **171 passed, 0 failed, 0 pending**, and
  every line is a green PASS.
- Press **Up** and **Down**, or the D-pad or the stick, to scroll. Press
  **Escape**, or **B**, to close the window.

![The test screen after the run: "171 passed, 0 failed, 0 pending" at the top, then green PASS lines down to test_s31_windows_export_preset, a scroll bar on the right, and the keys along the bottom](../../docs/img/06/step-32-game.png)

**If it goes wrong:** *a red line reads `FAIL test_s23_...` or another
step's number.* The number after `test_s` is the step to look at again, and
the message says what the test expected.

**Solution:** [solutions/step-32/](solutions/step-32/)

## What you built

- **Part 1:** a game that starts, pauses and saves: a forest on tile
  layers with parallax behind, a camera that follows, and a hero who runs
  and jumps.
- **Part 2:** the hero's state machine, the long way round: flags that go
  wrong, then an `enum`, then one node per state with parent states, a
  second machine for invincibility, an AnimationTree that only shows what
  the states decide, hit frames and sounds, and a guard added by the rules.
- **Part 3:** state machines everywhere, each in the form that fits: a
  falling log in one script, thorn traps from a table, a thornback built
  from the hero's classes, a hermit with a stack, the gate and the level's
  flow, three levels, and a bot that checks no state can get stuck.
- **Part 4:** controllers: which brand is in the player's hands, its own
  glyphs and names, a menu confirm button for Nintendo pads, and options
  that survive a restart, a crash or a broken file.
- **Wrap-up:** how the art and sounds are made, a Windows `.exe`, and tests
  that check every step.

| Thing | Form | Why |
| --- | --- | --- |
| Falling log | `enum` + `match` in one script | five states and no input: one short file is clearest |
| Thorn trap | a table of phases (data) | the states differ only in times and flags |
| Hero | one node per state, with parent states | many states with input; what they share lives in the parent once |
| Invincibility | a second machine beside the first | otherwise every state needs an invincible twin |
| Thornback | the hero's `StateMachine` classes again | the pattern is reused, not rewritten |
| Hermit | node states with a stack | Talk and Flee must go back to whatever he was doing |
| Gate and level | the same `StateMachine`, a few states each | the watchdog, F3 and the bot come with it |
| Animations | AnimationTree | it only shows; the code decides |

## Exercises

1. **A double jump.** Add a `DoubleJump` state under Airborne that Jump
   may go to once before the hero lands. Which state's `enter()` gives the
   jump back?
2. **A wall slide.** Add a `WallSlide` state under Airborne for when the
   hero falls against a wall while pressing towards it: fall slowly, and
   jump away from the wall.
3. **A moving platform from the trap table.** Give a platform a table of
   phases like the thorn trap's: wait, move right, wait, move left, each a
   row with its time.
4. **A second NPC.** Make a woodcutter with his own stack: he chops, is
   interrupted by talk, and goes back to chopping where he left off.
5. **A second enemy.** Build a fast, weak enemy from the thornback's
   states: change its numbers (speed, health, how long it charges) and add
   one new state of its own.
6. **The swing as a method track.** Step 19 reads the swing frames in
   code. Try game 05's way instead: a Call Method track on `attack` that
   calls `sword_on()` at 0.08 s, when frame 1 begins, and `sword_off()` at
   0.22 s, when frame 3 begins. Give the hero those two functions and
   delete Attack's `SWING_FRAMES` check. Keep the starter's
   `char_hero_animations.tres` as it came: in the Animator's
   **Animation > Manage Animations...**, add a **New Library** named
   `hero_moves`, save it as `scenes/hero_moves.tres`, copy `attack` and
   paste it into the new library. Key the track on that copy, point the
   AnimationTree's `attack` node at `hero_moves/attack`, and check that
   the starter's file still has no method track. Then let the thornback
   hit the hero mid-swing. Which of Attack's functions must still turn the
   sword off, and why?
