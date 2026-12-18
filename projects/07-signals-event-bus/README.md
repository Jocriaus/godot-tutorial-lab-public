# 07 Signals and Event Bus

**Tested with:** Godot 4.7.2 stable, Compatibility renderer, Windows 10.

You build a small top-down dungeon of six rooms. An adventurer picks up
coins, steps on floor switches, pulls levers, opens chests, breaks pots,
swings a short sword at slimes and dodges spikes, then opens the vault at
the end. Floor switches open doors, coins count up on the screen, damage
empties hearts, and a lever in one room opens a door three rooms away.

None of those things finds another by its path through the scene tree.
They talk through *signals*: a node announces that something happened,
such as "I was collected" or "I was pulled", and whoever cares has
connected to it beforehand. The lesson builds every kind of connection
Godot offers and shows which one fits where.

**You will learn:** built-in signals, connected in the editor and from
code; signals of your own with typed values; "call down, signal up", the
rule that keeps scenes apart; connections between siblings saved in a
scene; `Callable`, `bind()` and lambdas; one-shot and deferred
connections; `await` on signals, timers and tweens, and its traps; an
*event bus*, an autoload that carries news between scenes, and when not to
use one; group calls; and how to see every signal as it fires. Part 4
makes the menus work from the couch: a focus cursor, no dead ends without
a mouse, and an on-screen keyboard for naming save slots.

**Before you start:** the getting-started page and game 01. Game 02 made
the first signals of your own, and game 03 taught hitboxes, hurtboxes and
named collision layers; this lesson uses them and links back instead of
teaching them again.

## How this lesson works

- **You build in your own new project,** not in this folder. Step 1 creates
  it.
- **The art, sounds and font are ready-made** in this lesson's `starter/`
  folder. You copy them in at step 2.
- **The menus come ready-made too.** `starter/shell/` holds the course's
  title screen, pause menu, options, controls, button prompts and save
  slots, with the earlier games taken out. This course calls it the
  *shell*. Part 1 connects it to this game; you write every other scene
  and script yourself.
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
   - **Project Name:** `Signals and Event Bus`. Godot names the project's
     folder after it: `signals-and-event-bus`.
   - **Project Path:** where that folder goes. Click **Browse**, pick a
     folder of your own, such as **Documents**, and leave **Create Folder**
     on.
   - **Renderer:** Compatibility

   Leave **Edit Now** ticked and click **Create**.

   ![The Create New Project dialog: Project Name reads Signals and Event Bus; Project Path ends in signals-and-event-bus, with Create Folder on and a green tick; Compatibility is chosen under Renderer. All three are boxed](../../docs/img/07/step-01-create.png)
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

   These are game 06's display settings. Close Project Settings.
3. In the **FileSystem** dock, right-click `res://`, choose **Create New >
   Folder...** and make a folder named `scenes`. Make a second folder named
   `scripts`.
4. Choose **Scene > New Scene**. In the Scene dock, click **2D Scene**.
   Double-click the new `Node2D` and rename it `Dungeon`.
5. Press **Ctrl+S** and save the scene as `res://scenes/dungeon.tscn`.
6. Right-click `Dungeon` and choose **Attach Script**. Set **Template** to
   **Object: Empty** and **Path** to `res://scripts/dungeon.gd`, then click
   **Create**.

**Code:** replace everything in `scripts/dungeon.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The dungeon: the scene the game plays in. For now it only says that the
## project runs.


func _ready() -> void:
	print("Signals and Event Bus ready")
```

**Why it works:** the game draws at 320×180 and is scaled up into the
1280×720 window in whole steps, so every game pixel becomes a sharp 4×4
square. An adventurer walking at 70 pixels a second is often *between* two
pixels; the snap settings draw every sprite on a whole pixel while its real
position stays exact, so the edges of the sprites don't shimmer as they
move.

**Screenshot:** ![Project Settings on the General tab with Advanced Settings on, showing Rendering > 2D: under Snap, Snap 2D Transforms to Pixel and Snap 2D Vertices to Pixel are both On and boxed](../../docs/img/07/step-01.png)

A circular arrow next to a setting means it has been changed; click the
arrow to put the default back.

**Checkpoint:** press **F5**. The first time, Godot asks which scene to run:
click **Select Current**. A 1280×720 window opens, empty and grey, because
the scene has nothing to show yet. The **Output** panel at the bottom of the
editor shows `Signals and Event Bus ready`. Close the window.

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
3. Click `assets/audio/music_dungeon.wav`. In the **Import** dock (the tab
   next to **Scene**), set **Loop Mode** to **Forward** and click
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
   Drag `assets/audio/music_dungeon.wav` from the FileSystem dock onto
   **Stream** in the Inspector. Press **Ctrl+S**.

**Code:** none in this step. Read `shell/saves.gd` once: it is game 01's save
code with the game taken out, and step 7 builds on it.

**Why it works:** an autoload is a script or scene that Godot starts before
any other scene and keeps running between scenes, so every scene can reach
it by its name, such as `Settings` or `Saves`. The shell's menus use the
four of them, so they work as soon as the autoloads are registered. The
`.tres` files in `assets/art` are ready-made SpriteFrames, the animation
sets an AnimatedSprite2D plays: four for the adventurer, one per picture
layer, each holding every animation of both of its sheets; one for the
slime, the coin and the effects; and one for each object that changes, such
as a door, a lever or a chest, with one animation per state.

**Screenshot:** ![Project Settings on the Globals tab, Autoload section: Settings, Prompts, Toast and Saves are listed in that order with their paths under res://shell and Enable ticked; the list is boxed](../../docs/img/07/step-02.png)

**Checkpoint:**

1. Open `shell/title.tscn` and press **F6** (Run Current Scene). The title
   screen shows the Signals and Event Bus logo and the dungeon music plays.
   Press **Down** and **Up**: the focus moves between the buttons.
2. Choose **Options**, then **Controls**. The list is empty: you make this
   game's actions in the next step. Press **Escape** twice, then choose
   **Quit**.

![The title screen on a dark blue background: the Signals and Event Bus logo in gold and teal over New Game (in focus), Continue (greyed out), Options and Quit](../../docs/img/07/step-02-game.png)

**If it goes wrong:**

- *Running the title screen stops on an error such as `Identifier "Saves"
  not declared`.* An autoload is missing or misnamed. Check the four names
  in **Globals > Autoload** against the table: they must match exactly.
- *The music plays once and stops.* Loop Mode isn't set: do item 3 again and
  click **Reimport**.

**Solution:** [solutions/step-02/](solutions/step-02/)

### Step 3: Actions in the Input Map

**Goal:** make the seven actions this game uses, each with a keyboard and a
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
   | `move_up` | W, Up | Left stick up (Joypad Axis 1, −), D-pad Up |
   | `move_down` | S, Down | Left stick down (Joypad Axis 1, +), D-pad Down |
   | `attack` | J, Space | the left face button (Joypad Button 2) |
   | `interact` | E | the bottom face button (Joypad Button 0) |
   | `pause` | Escape | Start (Joypad Button 6) |

   Godot names controller buttons by where they are, not by the letter or
   shape printed on them: button 0 is the bottom face button on every
   controller, whether it reads A, a cross or B.
2. Set **Deadzone** to `0.25` on the four move actions, so that a stick
   resting a little off centre doesn't walk the adventurer. Leave the other
   three at `0.2`. Close Project Settings.
3. Open `shell/settings.gd`. Near the top, `REMAPPABLE` is an empty list:
   `{}`. Replace that line with the seven actions below, each with the name
   the Controls screen shows for it. The rest of the file stays as it is.

**Code:** in `shell/settings.gd`, `REMAPPABLE` now reads as below. The whole
file is in the box after it, for comparing with yours.

```text
const REMAPPABLE: Dictionary[StringName, String] = {
	&"move_left": "Move left",
	&"move_right": "Move right",
	&"move_up": "Move up",
	&"move_down": "Move down",
	&"attack": "Attack",
	&"interact": "Interact",
	&"pause": "Pause",
}
```

<details>
<summary>The whole of shell/settings.gd after this step</summary>

`shell/settings.gd`:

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

## The file's format. Files from before the version was added have none and
## read the same way.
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
	&"move_up": "Move up",
	&"move_down": "Move down",
	&"attack": "Attack",
	&"interact": "Interact",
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

</details>

**Why it works:** the shell's Controls screen builds its list from
`Settings.REMAPPABLE`, one row per action, in the order you write them. A
dictionary keeps its keys in the order they were added, so the list shows
the move actions first and Pause last. Rebinding only touches keys and
controller buttons; the stick bindings stay, so the stick always works.

**Screenshot:** ![Project Settings on the Input Map tab: the seven actions move_left to pause, each with its keys and controller inputs listed under it; each action's row is boxed](../../docs/img/07/step-03.png)

**Checkpoint:** open `shell/title.tscn` and press **F6**. Choose **Options >
Controls**. The list shows Move left, Move right, Move up, Move down,
Attack, Interact and Pause, each with its keys and controller button.
Choose Interact's key, press **F**: it now reads `F`. Choose **Reset to
defaults**: it reads `E` again. Close the window.

![The Controls screen: rows for Move left, Move right, Move up, Move down, Attack, Interact and Pause, each with its keys in the Keyboard column and its button in the Controller column](../../docs/img/07/step-03-game.png)

The Reset to defaults and Back buttons are below the list: scroll down, or
press **Down**, to reach them.

**If it goes wrong:** *a row in Controls shows `-` for both its key and its
button, and the Output panel says the InputMap action doesn't exist.* That
action is in `REMAPPABLE` but spelled differently in the Input Map. Compare
the two spellings letter by letter.

**Solution:** [solutions/step-03/](solutions/step-03/)

### Step 4: The entrance hall

**Goal:** build the first room as a scene of its own: a stone floor and
walls two tiles high, painted on two tile layers from a table, with solid
walls and an open archway in the north wall.

**Nodes and settings:**

1. **The room's scene.** In the FileSystem dock, make a folder `rooms`
   inside `scenes`. Choose **Scene > New Scene**, click **2D Scene** and
   rename the `Node2D` to `Hall`. In the Inspector, open **CanvasItem >
   Ordering** and switch **Y Sort Enabled** on. Save the scene as
   `res://scenes/rooms/hall.tscn`.
2. **The TileSet.** Add a **TileMapLayer** child of `Hall` named `Floor`.
   In the Inspector, click **Tile Set** and choose **New TileSet**, then
   click the new TileSet: the **TileSet** panel opens at the bottom. Drag
   `assets/art/tiles_ground_dungeon.png` from the FileSystem dock into the
   panel's list of tile sources; Godot offers to create the tiles in the
   picture, click **Yes**. Then drag in `tiles_walls_dungeon.png` the same
   way, so the ground sheet is the first source and the walls the second.
   Click the arrow next to **Tile Set** in the Inspector, choose **Save
   As...** and save it as `res://scenes/dungeon_tiles.tres`.

   ![The TileSet panel at the bottom of the editor with Floor selected: the tile sources list (boxed) holds tiles_ground_dungeon and tiles_walls_dungeon, the ground sheet is shown with its tiles outlined, and the Inspector's Tile Set (boxed) is the dungeon TileSet](../../docs/img/07/step-04.png)
3. **The walls' layer.** Add a second **TileMapLayer** child of `Hall`
   named `Walls`, below `Floor` in the Scene dock, and drag
   `scenes/dungeon_tiles.tres` onto its **Tile Set**. `Floor` is drawn
   first and `Walls` over it.
4. **Solid walls.** Click the Tile Set in the Inspector to show the
   TileSet's own settings, open **Physics Layers** and click **Add
   Element**. In the TileSet panel, select `tiles_walls_dungeon`, click
   **Paint**, open **Select a property editor** and choose **Physics Layer
   0**. The square under it is the shape each click paints: the whole tile.
   Click every tile of the walls sheet *except* the four arch tiles, (3, 3),
   (4, 3), (3, 4) and (4, 4): each one you click turns blue. Leave the
   ground sheet alone: the floor is never solid.

   ![The TileSet panel's Paint tool on tiles_walls_dungeon with Physics Layer 0 chosen (boxed): every wall tile is tinted blue except the arch in the bottom row](../../docs/img/07/step-04-physics.png)
5. **Paint the hall.** Select a layer: the **TileMap** panel opens at the
   bottom, with the tile sources on the left and the tools along its top
   (**Paint**, **Line**, **Rect** and **Bucket**, boxed below; hold the
   mouse over an icon to see its name). Click a tile in the atlas, then
   click or drag in the 2D view. Right-click erases.

   ![The TileMap panel with Walls selected (boxed in the Scene dock) and tiles_walls_dungeon shown in the atlas; the Paint, Line, Rect and Bucket tools are boxed](../../docs/img/07/step-04-paint.png)

   Paint this room. The numbers count cells; each cell is 16 pixels. The
   room is 20 cells wide, one screen, and 14 high, a little taller than
   the screen: step 6 adds a camera that follows the adventurer up and
   down.

   ![The whole hall with a cell grid, every column numbered 0 to 19 and every row 0 to 13: a wall all round, two tiles high along the top with an archway at columns 9 and 10 and a red banner at columns 4 and 15, and a stone floor in rows 3 to 12 with a few lighter, darker, mossy, cracked and broken stones](../../docs/img/07/step-04-game-map.png)

   Each tile is named here by its place in its sheet, as (column, row),
   counting from 0 at the top left. The 3 × 3 block of wall tops at the top
   left of the walls sheet is a block of wall seen from above: the room's
   top wall is that block's bottom edge, the left wall its right edge, and
   so on.

   | Layer | Tile in the sheet | Cells (column, row) |
   | --- | --- | --- |
   | Floor | floor (1, 0) | **Rect** from (1, 3) to (18, 12) |
   | Floor | floor in the wall's shade, top (5, 0) | **Line** along row 3, columns 2 to 18 |
   | Floor | floor in the wall's shade, left (6, 0) | **Line** down column 1, rows 4 to 12 |
   | Floor | floor in the shade of both (7, 0) | (1, 3) |
   | Floor | darker floor (0, 0) | (13, 5), (8, 11) |
   | Floor | lighter floor (2, 0) | (5, 6), (16, 7) |
   | Floor | mossy (0, 1), cracked (3, 0), broken (4, 0) | (12, 9); (15, 10); (3, 11) |
   | Walls | wall top, bottom edge (1, 2) | **Line** along row 0, columns 1 to 18 |
   | Walls | wall top, top edge (1, 0) | **Line** along row 13, columns 1 to 18 |
   | Walls | wall top, right edge (2, 1) | **Line** down column 0, rows 1 to 12 |
   | Walls | wall top, left edge (0, 1) | **Line** down column 19, rows 1 to 12 |
   | Walls | inside corners (3, 0), (4, 0), (3, 1), (4, 1) | (0, 0), (19, 0), (0, 13), (19, 13) |
   | Walls | wall face, top and bottom (1, 3), (1, 4) | **Line** along row 1, columns 2 to 17; **Line** along row 2, columns 2 to 17 |
   | Walls | wall face's left end (0, 3), (0, 4) | (1, 1), (1, 2) |
   | Walls | wall face's right end (2, 3), (2, 4) | (18, 1), (18, 2) |
   | Walls | arch, four tiles (3, 3), (4, 3), (3, 4), (4, 4) | (9, 1), (10, 1), (9, 2), (10, 2) |
   | Walls | banner, top and bottom (5, 0), (5, 1) | (4, 1) and (4, 2); (15, 1) and (15, 2) |

   Paint in the table's order: later rows go over earlier ones.
6. **See the shapes.** In the editor's menu, switch on **Debug > Visible
   Collision Shapes**. Switch it off again after this step.

**Code:** none in this step.

**Why it works:** in a top-down view the TileSet's physics layer is the
walls the adventurer can't walk through. Every wall tile gets the whole
square, but the arch has none, so the archway stays open for a door to fill
at step 10. The floor sheet has no physics at all. The walls are two tiles
high and drawn on their own layer over the floor, so the wall's face hides
the floor behind it. **Y Sort Enabled** on the room draws its children by
their height on the screen, lowest last: from step 5 a pot or a chest near
the bottom of the room is drawn in front of the adventurer, and one higher
up behind them.

**Screenshot:** ![The hall running with collision shapes shown, zoomed out for this picture to show all of it: every wall tinted blue except the archway, and the floor untinted](../../docs/img/07/step-04-game.png)

**Checkpoint:** with `hall.tscn` open, press **F6** (Run Current Scene). The
top of the hall fills the window: the screen is 180 pixels high and the
room 224, so the bottom row is off the screen until step 6. With **Visible
Collision Shapes** on, every wall is tinted blue except the archway, and
the floor has no tint.

**If it goes wrong:**

- *The banners or the archway show as plain wall.* They were painted
  before the wall faces. Paint them again: the table's order matters.
- *A wall has no tint.* That tile has no collision: do item 4 again and
  click the tile in the sheet.
- *The walls are drawn under the floor.* `Walls` is above `Floor` in the
  Scene dock: drag it below.

**Solution:** [solutions/step-04/](solutions/step-04/)

### Step 5: The adventurer

**Goal:** build the adventurer from a shadow and four picture layers, and
make them walk round the hall in every direction, facing the way they go.

**Nodes and settings:**

1. **Name the collision layers.** Open **Project > Project Settings >
   General**, find **Layer Names > 2D Physics** and name **Layer 1**
   `walls` and **Layer 2** `adventurer`. Game 03 explains layers and masks:
   a body is *on* its layers and *collides with* the layers in its mask.
2. **The adventurer's scene.** Choose **Scene > New Scene**, click **Other
   Node**, pick **CharacterBody2D** and rename it `Adventurer`. In the
   Inspector, set **Motion Mode** to **Floating**: seen from above there is
   no floor and no gravity. Under **Collision**, set **Layer** to 2 only
   (`adventurer`) and **Mask** to 1 only (`walls`).
3. **The shadow.** Add a **Sprite2D** child named `Shadow`: **Texture**
   `assets/art/dungeon_shadows.png`, **Animation > Hframes** 4 and **Frame**
   1, the shadow sized for a person, and **Position** (0, −1).
4. **The doll.** Add a **Node2D** child of `Adventurer` named `Doll`. Add an
   **AnimatedSprite2D** child of `Doll` named `Body`: drag
   `assets/art/char_adventurer_0bas_body_v01.tres` onto **Sprite Frames**,
   set **Animation** to `idle_down` and **Offset** to (0, −11), which puts
   the feet on the scene's origin.
5. **The other three layers.** Select `Body` and press **Ctrl+D** three
   times. Rename the copies and drag each one's SpriteFrames onto **Sprite
   Frames**, keeping this order:

   | Node | Sprite Frames |
   | --- | --- |
   | `Body` | `char_adventurer_0bas_body_v01.tres` |
   | `Tunic` | `char_adventurer_1out_tunc_v01.tres` |
   | `Hair` | `char_adventurer_4har_hair_v01.tres` |
   | `Sword` | `char_adventurer_6tla_swrd_v01.tres` |

   ![The adventurer's scene with Body selected (boxed in the Scene dock): the 2D view shows the adventurer standing on the origin, and the Inspector's Sprite Frames, Animation idle_down and Offset (0, -11) are boxed](../../docs/img/07/step-05-layer.png)
6. **The collision box.** Add a **CollisionShape2D** child of `Adventurer`
   named `Shape`: **Shape** a new **RectangleShape2D** with **Size** (10, 6),
   and **Position** (0, −3). It covers only the feet: seen from above, a
   wall stops your feet, while your head may pass in front of it.
7. Save the scene as `res://scenes/adventurer.tscn`, then attach a script to
   `Adventurer` at `res://scripts/adventurer.gd`.
8. **Into the dungeon.** Open `dungeon.tscn`. Select `Dungeon` and switch on
   **Ordering > Y Sort Enabled**. Drag `scenes/rooms/hall.tscn` onto
   `Dungeon`, then drag `scenes/adventurer.tscn` onto `Dungeon` and set the
   new `Adventurer`'s **Position** to (160, 144). Save. Step 6 replaces the
   hall you placed here with code that loads any room.

**Code:** replace everything in `scripts/adventurer.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Adventurer
extends CharacterBody2D
## The player's adventurer, seen from above. They walk in any direction and
## face the way they last walked, in one of four facings.

## Walking speed, in pixels a second.
const SPEED := 70.0

## Which way they face: "down", "up", "right" or "left", as the animations
## are named.
var facing := "down"

@onready var _layers: Array[AnimatedSprite2D] = [$Doll/Body, $Doll/Tunic, $Doll/Hair, $Doll/Sword]


func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = direction * SPEED
	move_and_slide()
	if direction != Vector2.ZERO:
		facing = _facing_for(direction)
		_play("walk_" + facing)
	else:
		_play("idle_" + facing)


# The facing nearest a direction. Across wins a tie, so a diagonal faces the
# side.
func _facing_for(direction: Vector2) -> String:
	if absf(direction.x) >= absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"


# Plays one animation on every layer. Each starts it on the same frame, so the
# four pictures stay together.
func _play(animation: String) -> void:
	for layer in _layers:
		layer.play(animation)
```

**Why it works:** `Input.get_vector()` reads the four move actions as one
direction, with the stick's tilt or the keys, and keeps its length at most
1, so walking on a diagonal is no faster than walking straight.
`move_and_slide()` moves the body by its `velocity` and slides it along any
wall it meets. Each layer's SpriteFrames holds the same animations with the
same frames, so playing the same name on all four, at the same moment,
keeps the tunic, the hair and the sword on the body. The Dungeon and the
hall both sort their children by height, and a Y-sorted child of a
Y-sorted node is sorted together with its parent's children, so the
adventurer is drawn among the hall's things in the right order.

**Screenshot:** ![The adventurer's scene with Adventurer selected: the Scene dock lists Shadow, Doll with Body, Tunic, Hair and Sword, and Shape, each boxed, and the Inspector's Motion Mode Floating is boxed; the 2D view shows the adventurer with a sword at their side and the collision box at their feet](../../docs/img/07/step-05.png)

**Checkpoint:** press **F5**. The adventurer stands in the hall, facing you.

1. Hold **D** (or **Right**, or the left stick): they walk right, facing
   right. Let go: they stand, still facing right. Try the other three
   directions, and a diagonal: on a diagonal they face the side.
2. Walk into the west wall and then the north wall: they stop at both, and
   their head passes in front of the north wall's face.
3. Walk down: they leave the screen at the bottom. The camera comes at step
   6; close the window.

![The adventurer walking right across the hall, their sword at their side, below the north wall with its archway and banners](../../docs/img/07/step-05-game.png)

**If it goes wrong:**

- *The tunic or the hair lags a frame behind the body.* One layer's
  Animation was changed in the Inspector; the script plays the same
  animation on all four, but check that each layer's **Speed Scale** is 1.
- *The adventurer walks through the walls.* Their **Mask** doesn't include
  layer 1, or the walls have no collision: see step 4, item 4.
- *The adventurer is hidden under the floor.* The Dungeon's **Y Sort
  Enabled** is off and the adventurer is above the hall in the Scene dock,
  so the floor is drawn over them. Switch **Y Sort Enabled** on.

**Solution:** [solutions/step-05/](solutions/step-05/)


### Step 6: Title, pause and the dungeon

**Goal:** start the game from the shell's title screen, load the hall into
the dungeon from code, follow the adventurer with a camera, show the hearts
and the coins over the game, and pause with the shell's pause menu.

**Nodes and settings:**

1. **The room script.** In the FileSystem dock, right-click `scripts`,
   choose **Create New > Script**, and make `res://scripts/room.gd`
   inheriting **Node2D**. Open `hall.tscn`, select `Hall` and drag
   `room.gd` onto its **Script** in the Inspector.
2. **Where the adventurer comes in.** Still in the hall, add a **Node2D**
   child of `Hall` named `Entries`, and a **Marker2D** child of `Entries`
   named `Start` with **Position** (160, 184): in the middle of the room,
   near the south wall. Each room gets one marker for every way in. Save.
3. **The camera.** Open `adventurer.tscn`. Add a **Camera2D** child of
   `Adventurer` named `Camera`. Under **Limit**, set **Left** 0, **Top** 0,
   **Right** 320 and **Bottom** 224: the room's size, 20 × 14 tiles. Save.

   ![The adventurer's scene with Camera selected (boxed in the Scene dock): the 2D view shows the camera's limits as a yellow rectangle, and the Inspector's Limit Left 0, Top 0, Right 320 and Bottom 224 are boxed](../../docs/img/07/step-06-camera.png)
4. **The HUD.** Choose **Scene > New Scene**, click **Other Node**, pick
   **CanvasLayer**, rename it `HUD` and save it as `res://scenes/hud.tscn`.
   - Add a **Control** child named `Bar`. In the 2D view's toolbar, open the
     **Layout** menu (the anchor icon) and pick **Full Rect**. Set **Mouse >
     Filter** to **Ignore**, so it never takes a click meant for a menu, and
     drag `assets/ui/ui_kit.tres` onto **Theme**.
   - Add an **HBoxContainer** child of `Bar` named `Hearts`: **Layout >
     Transform > Position** (4, 2) and **Size** (50, 16), and **Theme
     Overrides > Constants > Separation** 1.
   - Add a **TextureRect** child of `Hearts` named `Heart1`. Click
     **Texture**, choose **New AtlasTexture**, and click the new
     AtlasTexture to open it: drag `assets/ui/hud_icons.png` onto **Atlas**
     and set **Region** to x 0, y 0, w 16, h 16, the full heart. Select
     `Heart1` and press **Ctrl+D** twice: `Heart2` and `Heart3` share its
     texture.
   - Add another **HBoxContainer** child of `Bar` named `Coins`. In the
     **Layout** menu pick **Top Right**, then set **Position** (256, 2),
     **Size** (60, 16), **Alignment** End and **Separation** 2.
   - Give `Coins` a **TextureRect** child named `Icon`, with a new
     AtlasTexture of `hud_icons.png` at **Region** (48, 0, 16, 16), the
     coin; and a **Label** child named `Count`, with **Text** `0` and
     **Vertical Alignment** Center. Save.

   ![The HUD scene with Heart1 selected: the Scene dock shows Bar with Hearts (three hearts) and Coins (Icon and Count), with Hearts, Coins and Count boxed; the 2D view shows three red hearts at the top left and a coin with 0 at the top right; the Inspector shows Heart1's AtlasTexture with its Region (0, 0, 16, 16) boxed](../../docs/img/07/step-06-hud.png)
5. **The dungeon.** Open `dungeon.tscn`. Select `Hall` and press
   **Delete**: from now on the script puts the room in. Drag
   `scenes/hud.tscn` onto `Dungeon`. Drag `shell/pause_menu.tscn` and then
   `shell/end_screen.tscn` onto `Dungeon`, and click the eye next to
   `PauseMenu` and next to `EndScreen` to hide them: the game shows them
   when they are needed. Add an **AudioStreamPlayer** child of `Dungeon`
   named `Music`: **Stream** `assets/audio/music_dungeon.wav`, **Autoplay**
   on, **Bus** `Music`. Save.
6. **From the title.** Open `shell/title.tscn`, select `Title` and set
   **Game Scene** in the Inspector to `res://scenes/dungeon.tscn`. Save.
7. **The main scene.** Open **Project > Project Settings** and set
   **Application > Run > Main Scene** to `res://shell/title.tscn`.

**Code:** replace everything in `scripts/room.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Room
extends Node2D
## A room of the dungeon: its tiles, the things in it, and the places where
## the adventurer comes in, the Marker2D nodes in Entries.


## Where the adventurer stands on coming in by `entry`, the name of one of
## the markers in Entries.
func entry_position(entry: StringName) -> Vector2:
	var marker := get_node_or_null(NodePath("Entries/" + entry)) as Marker2D
	if marker == null:
		push_warning("%s has no entry named %s" % [name, entry])
		return Vector2(160, 112)
	return marker.position
```

and everything in `scripts/dungeon.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The dungeon: the scene the game plays in. It holds the adventurer, the HUD
## and the menus, and shows one room at a time.

## Where the rooms' scenes are: each is named after its room.
const ROOM_PATH := "res://scenes/rooms/%s.tscn"

## The room on show.
var room: Room

@onready var _adventurer: Adventurer = $Adventurer


func _ready() -> void:
	_show_room("hall", &"Start")


# Puts a room in the dungeon, in place of the one before, with the
# adventurer at one of its entries.
func _show_room(room_name: String, entry: StringName) -> void:
	if room != null:
		room.queue_free()
	room = (load(ROOM_PATH % room_name) as PackedScene).instantiate() as Room
	add_child(room)
	# First in the Scene dock, so the room's floor is drawn under everything.
	move_child(room, 0)
	_adventurer.position = room.entry_position(entry)
	print("Signals and Event Bus ready: the %s" % room_name)
```

**Why it works:** each room is a scene of its own, and the Dungeon puts one
in by name: `load()` reads the scene file, `instantiate()` builds its nodes,
and `add_child()` puts them in the tree, which runs their `_ready()`. The
Dungeon doesn't look inside the room for the marker; it calls the room's
own function, `entry_position()`, and the room answers, so a room can keep
its markers wherever it likes. This is a *call down*: a parent may call its
child's functions, because the parent made the child and knows it is
there. The camera is a child of the adventurer, so it follows them, and its
limits keep it inside the room: the room is 224 pixels tall and the screen
180, so the view slides up and down with the adventurer and stops at the
walls. The HUD is a CanvasLayer, drawn on a layer of its own that the
camera doesn't move. Pausing the tree stops the adventurer; the pause menu's
**Process Mode** is Always, so it alone keeps working.

**Screenshot:** ![dungeon.tscn with Dungeon selected: the Scene dock lists Adventurer, HUD, PauseMenu, EndScreen and Music, each boxed, with the eyes of PauseMenu and EndScreen closed; the 2D view shows the hearts and the coin count along the top of the screen and the adventurer below them](../../docs/img/07/step-06.png)

**Checkpoint:** press **F5**.

1. The title screen shows this game's logo. Choose **New Game**, then
   **Slot 1**: the screen fades and the hall opens, with the adventurer near
   the bottom, the dungeon's music playing, and three hearts and a coin
   count of 0 along the top. The Output panel shows `Signals and Event Bus
   ready: the hall`.
2. Hold **W** (or **Up**, or the left stick up): the view follows the
   adventurer up until the north wall and its archway are on screen, and
   stops there. The hearts and the coins stay where they are.
3. Press **Escape** (or **Start**): the pause menu opens and the adventurer
   stops. Choose **Resume**: they walk on. Pause again and choose **Return
   to Title**.

![The game's title screen: the Signals and Event Bus logo over New Game (in focus), Continue (greyed out), Options and Quit](../../docs/img/07/step-06-game.png)

![The hall at the start: the bottom of the room, with the south wall along the bottom of the screen and the adventurer just above it, facing you; three hearts at the top left and a coin with 0 at the top right](../../docs/img/07/step-06-game-dungeon.png)

![The view after walking north: the north wall with its archway and two red banners across the top, the adventurer below the archway with their back to you, the hearts and the coin count in the same places](../../docs/img/07/step-06-game-up.png)

![The pause menu over the dimmed hall: a panel headed Paused with Resume (in focus), Options, Save and Return to Title, and the prompts Enter Select and Escape Back](../../docs/img/07/step-06-game-pause.png)

**If it goes wrong:**

- *The game stops on `_adventurer.position = room.entry_position(entry)`
  with "Invalid call. Nonexistent function 'entry_position' in base
  'Nil'".* The hall's root has no script, so `as Room` gave `null`: do
  item 1 again and save the hall.
- *The adventurer starts in the middle of the room, and the Output shows
  "Hall has no entry named Start".* The marker has another name, or isn't
  inside `Entries`: check item 2.
- *New Game shows "No game scene yet".* Title's **Game Scene** is empty: do
  item 6 again and save `title.tscn`.
- *The hearts slide away as you walk up.* `HUD`'s root is a Control, not a
  CanvasLayer: make the scene again from item 4.

**Solution:** [solutions/step-06/](solutions/step-06/)

### Step 7: Save data for this game

**Goal:** decide what a save holds for this game, the adventurer's health,
their coins, the room they are in and the way they came in, and check that
Continue puts them back there.

**Nodes and settings:**

1. Make a script on its own: right-click `scripts`, **Create New >
   Script...**, **Inherits** `Node`, **Path** `res://scripts/game.gd`.
2. Open **Project > Project Settings > Globals > Autoload**, click
   **Select Script/Scene**, pick `scripts/game.gd` and click **Open**, as
   in step 2. It joins the bottom of the list as `Game`, below `Saves`.
   Close Project Settings.

   ![Project Settings' Globals > Autoload list: Settings, Prompts, Toast, Saves and Game, all enabled, with Saves and Game boxed](../../docs/img/07/step-07.png)
3. **A second way in.** Open `hall.tscn`. Select `Start` under `Entries`,
   press **Ctrl+D**, rename the copy `North` and set its **Position** to
   (160, 64), just inside the archway. Step 11 brings the adventurer back
   through it from the next room; for now it lets you test Continue. Save.

   ![The hall with North selected: the Scene dock shows Entries with Start and North, both boxed; the 2D view shows the hall with a marker under the archway; the Inspector's Position (160, 64) is boxed](../../docs/img/07/step-07-hall.png)

**Code:** replace everything in `scripts/game.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the adventurer's health,
## the coins they carry, and the room they are in with the way they came in.
## An autoload, reached as Game.

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The adventurer's health when full, in half hearts: three whole hearts.
const MOST_HEALTH := 6


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: full health, no coins, in the hall by the south wall.
	Saves.defaults = {"health": MOST_HEALTH, "coins": 0, "room": "hall", "entry": "Start"}


## The adventurer's health in half hearts, from 0 to MOST_HEALTH.
func health() -> int:
	# JSON has one kind of number, so a loaded save holds 6.0, not 6.
	return int(Saves.state.get("health", MOST_HEALTH))


## Sets the adventurer's health, kept between 0 and MOST_HEALTH.
func set_health(value: int) -> void:
	Saves.state["health"] = clampi(value, 0, MOST_HEALTH)


## The coins the adventurer carries.
func coins() -> int:
	return int(Saves.state.get("coins", 0))


## Adds coins to the ones the adventurer carries.
func add_coins(value: int) -> void:
	Saves.state["coins"] = coins() + value


## The room the adventurer is in, by its scene's name: "hall".
func room() -> String:
	return str(Saves.state.get("room", "hall"))


## The marker in that room where they came in: Start, North and the like.
func entry() -> StringName:
	return StringName(str(Saves.state.get("entry", "Start")))


## Records the room the adventurer has come into and the way they came in,
## so a save puts them back there.
func enter(room_name: String, entry_name: StringName) -> void:
	Saves.state["room"] = room_name
	Saves.state["entry"] = String(entry_name)
```

and everything in `scripts/dungeon.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The dungeon: the scene the game plays in. It holds the adventurer, the HUD
## and the menus, and shows one room at a time.

## Where the rooms' scenes are: each is named after its room.
const ROOM_PATH := "res://scenes/rooms/%s.tscn"

## The room on show.
var room: Room

@onready var _adventurer: Adventurer = $Adventurer


func _ready() -> void:
	# The room and the way in that the run has reached: the hall's Start in a
	# new run, wherever the save says on Continue.
	_show_room(Game.room(), Game.entry())
	print("Signals and Event Bus ready: slot %d, the %s, %d of %d half hearts, %d coins" % [
			Saves.slot, Game.room(), Game.health(), Game.MOST_HEALTH, Game.coins()])


# Puts a room in the dungeon, in place of the one before, with the
# adventurer at one of its entries.
func _show_room(room_name: String, entry: StringName) -> void:
	if room != null:
		room.queue_free()
	room = (load(ROOM_PATH % room_name) as PackedScene).instantiate() as Room
	add_child(room)
	# First in the Scene dock, so the room's floor is drawn under everything.
	move_child(room, 0)
	_adventurer.position = room.entry_position(entry)
	Game.enter(room_name, entry)
```

**Why it works:** the shell's `Saves` writes and reads the slots, keeps the
`.tmp` and `.bak` files, and checks each save's version, but it knows
nothing about this game. `Game` tells it what a new run holds (`defaults`)
and which version it writes, and keeps its values in `Saves.state`.
Autoloads start in the order listed, so `Game` starts after `Saves` and can
set it up. The Dungeon asks `Game` which room to show and where, and tells
it each room it shows, so a save made anywhere knows where to come back
to. JSON has one kind of number and no StringName, so a loaded save holds
`6.0` and `"North"`; the getters turn them back into an `int` and a
StringName. Health counts half hearts, so three hearts are 6 and a
slime's bite can take half of one.

**Screenshot:** ![The game paused over the hall: the pause menu's heading reads Saved above Resume, Options, Save (in focus) and Return to Title](../../docs/img/07/step-07-game.png)

**Checkpoint:**

1. Press **F5** and choose **New Game > Slot 1**. The Output panel shows
   `Signals and Event Bus ready: slot 1, the hall, 6 of 6 half hearts, 0
   coins`.
2. Press **Escape** and choose **Save**: the heading says **Saved**. Choose
   **Return to Title**: **Continue** is enabled now.
3. Leave the game running. In the editor, choose **Project > Open User Data
   Folder**, open `saves`, and open `slot_1.json` in Notepad. Change
   `"entry": "Start"` to `"entry": "North"` and `"health": 6` to
   `"health": 3`, and save the file.
4. In the game, choose **Continue > Slot 1**. The adventurer stands under
   the archway, and the Output panel shows `3 of 6 half hearts`: the game
   loaded what you saved. The hearts on the HUD stay full; step 16 connects
   them to the health.

![The hall after Continue: the adventurer stands just below the archway in the north wall, between the two banners, with the hearts and the coin count along the top](../../docs/img/07/step-07-game-continue.png)

**If it goes wrong:**

- *Continue > Slot 1 still starts by the south wall after the edit.*
  Notepad didn't save, or the file is broken (a missing comma or quote,
  say), so the game loaded the `.bak` copy instead. Fix the file and try
  again.
- *"Identifier "Game" not declared in the current scope".* The autoload is
  missing or has another name: do item 2 again, and check the **Name** is
  `Game`.

**Solution:** [solutions/step-07/](solutions/step-07/)

## Part 2: signals inside one room

A *signal* is a message a node sends when something happens to it: a body
came into an area, an animation finished, a button was pressed. The node
doesn't know who is listening, or whether anyone is. Any node can
*connect* a function to the signal beforehand, and from then on the
function runs each time the signal is *emitted*. Part 2 builds every kind
of connection inside one room at a time: in the editor, in code, between
siblings, with extra values, once only, deferred, and awaited.

### Step 8: A coin and its first signal

**Goal:** make a coin that the adventurer picks up by walking into it: the
coin hears its own `body_entered` signal, connected in the Signals dock,
sparkles, rings and frees itself.

**Nodes and settings:**

1. **The coin's scene.** Choose **Scene > New Scene**, click **Other
   Node**, pick **Area2D** and rename it `Coin`. Under **Collision**, untick
   every **Layer** box, since nothing needs to find a coin, and set
   **Mask** to 2 only (`adventurer`): the coin notices only bodies on the
   adventurer's layer. Save it as `res://scenes/coin.tscn`.
2. **The shadow.** Add a **Sprite2D** child named `Shadow`: **Texture**
   `assets/art/dungeon_shadows.png`, **Animation > Hframes** 4, **Frame** 0
   (the small shadow), and **Position** (0, −1).
3. **The coin.** Add an **AnimatedSprite2D** child named `Sprite`: drag
   `assets/art/dungeon_coin.tres` onto **Sprite Frames**, set **Animation**
   to `spin` and **Offset** to (0, −9), so the coin floats above its
   shadow. In the **SpriteFrames** panel at the bottom, click **Autoplay on
   Load** (the button left of the loop arrows above the list): `spin` gets
   a mark, and the coin spins as soon as it is in the game.

   ![The coin's Sprite selected: the Inspector's Sprite Frames, Animation spin and Offset (0, -9) are boxed, and in the SpriteFrames panel at the bottom the Autoplay on Load button is boxed above the spin animation and its six frames](../../docs/img/07/step-08-sprite.png)
4. **The sparkle.** Add another **AnimatedSprite2D** child named
   `Sparkle`: **Sprite Frames** `assets/art/dungeon_effects.tres`,
   **Animation** `sparkle`, **Position** (0, −9), and **Ordering > Z
   Index** 1, so it is drawn over the adventurer. Click the eye next to
   `Sparkle` to hide it.
5. **The shape.** Add a **CollisionShape2D** child named `Shape`: **Shape**
   a new **CircleShape2D** with **Radius** 5, and **Position** (0, −3), at
   the coin's foot, where the adventurer's feet will touch it.
6. **The sound.** Add an **AudioStreamPlayer2D** child named `Sound`:
   **Stream** `assets/audio/sfx_coin.wav`, **Bus** `SFX`. A 2D player is
   quieter the farther it is from the middle of the screen.
7. Attach a script to `Coin` at `res://scripts/coin.gd`, and save.

   ![The coin's scene with Coin selected: the Scene dock lists Shadow, Sprite, Sparkle (hidden), Shape and Sound, each boxed; the 2D view shows the gold coin above its shadow with the round collision shape at its foot; the Inspector's Collision Layer (none) and Mask (2) are boxed](../../docs/img/07/step-08.png)
8. **Connect `body_entered`.** Select `Coin` and click the **Signals** tab
   beside **Inspector**. It lists every signal a Coin can emit, grouped by
   the class that declares it. Under **Area2D**, double-click
   `body_entered(body: Node2D)`. The **Connect a Signal** dialog opens with
   `Coin` picked under **Connect to Script** and **Receiver Method**
   `_on_body_entered`. Click **Connect**.

   ![The Connect a Signal dialog: From Signal body_entered(body: Node2D); under Connect to Script the scene's nodes, with Coin picked and the others greyed out; the Receiver Method box, boxed, reads _on_body_entered](../../docs/img/07/step-08-connect.png)

   The script opens with a new function, `_on_body_entered`, and a green
   arrow in the margin beside it: the mark of a connected function. In the
   Signals dock the connection now hangs under the signal.

   ![The Signals dock for Coin: under Area2D, body_entered(body: Node2D) is unfolded, and the row under it reads ". :: _on_body_entered()", both boxed](../../docs/img/07/step-08-signals.png)
9. **Connect `animation_finished`.** Select `Sparkle`. In the Signals
   dock, under **AnimatedSprite2D**, double-click `animation_finished()`.
   `Sparkle` has no script, so make sure **Coin** is picked under **Connect
   to Script**; the **Receiver Method** reads
   `_on_sparkle_animation_finished`. Click **Connect**.

   ![The Signals dock for Sparkle: under AnimatedSprite2D, animation_finished() is unfolded, with the connection to _on_sparkle_animation_finished under it, both boxed; the SpriteFrames panel shows the sparkle animation's four frames](../../docs/img/07/step-08-sparkle.png)
10. **Coins in the hall.** Open `hall.tscn`. Add a **Node2D** child of
    `Hall` named `Coins` and switch on its **Ordering > Y Sort Enabled**, so
    the coins are sorted with the adventurer. Drag `scenes/coin.tscn` onto
    `Coins` four times, and name and place the coins:

    | Coin | Position |
    | --- | --- |
    | `Coin1` | (72, 104) |
    | `Coin2` | (248, 104) |
    | `Coin3` | (72, 168) |
    | `Coin4` | (248, 168) |

    ![The hall with Coins selected: the Scene dock shows Coins with Coin1 to Coin4, all boxed, below Entries; the 2D view shows four coins in a rectangle on the hall's floor](../../docs/img/07/step-08-hall.png)

**Code:** replace everything in `scripts/coin.gd` with this, keeping the
two function names exactly as the connections say:

```gdscript
# SPDX-License-Identifier: MIT
class_name Coin
extends Area2D
## A coin. It spins until the adventurer touches it, then sparkles, rings and
## is gone. Both of its signals are connected in the Signals dock.

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _shadow: Sprite2D = $Shadow
@onready var _sparkle: AnimatedSprite2D = $Sparkle
@onready var _sound: AudioStreamPlayer2D = $Sound


# Connected in the Signals dock: the Coin's own body_entered.
func _on_body_entered(body: Node2D) -> void:
	if body is not Adventurer:
		return
	# Taken once only: the coin stops noticing bodies. Physics is busy
	# reporting this very touch, so the change waits until it has finished.
	set_deferred(&"monitoring", false)
	_sprite.hide()
	_shadow.hide()
	_sparkle.show()
	_sparkle.play(&"sparkle")
	_sound.play()


# Connected in the Signals dock: the Sparkle's animation_finished. The
# sparkle outlasts the sound, so by now both are over.
func _on_sparkle_animation_finished() -> void:
	queue_free()
```

**Why it works:** an Area2D watches its shape for bodies on the layers in
its **Mask**, and emits `body_entered`, with the body, each time one comes
in. A connection made in the Signals dock is saved in the scene: open
`coin.tscn` in a text editor and you will find two `[connection]` lines at
the end. So every coin you place comes already connected, with nothing in
`_ready()`. The function stops the coin noticing bodies, hides it and
starts the sparkle; when the sparkle's animation ends, `Sparkle` emits
`animation_finished` and the coin frees itself. Physics is in the middle of
reporting the touch when `body_entered` arrives, and it can't switch an
area off then, so `set_deferred()` sets `monitoring` once it has finished.
Nothing outside the coin knows it was taken yet; step 9 has it tell the
room.

**Screenshot:** ![The hall in the game: the adventurer near the bottom of the room, and two coins spinning over their shadows on either side](../../docs/img/07/step-08-game.png)

**Checkpoint:** press **F5** and choose **New Game > Slot 1**.

1. Four coins spin above their shadows in the hall; walk up to see the top
   two.
2. Walk into a coin: it rings, a gold star flashes over it, and it is gone.
   The other coins keep spinning.
3. Walk back over the place where it was: nothing happens.

![The adventurer walking left into the top left coin, which has turned into a gold sparkle drawn over their sword](../../docs/img/07/step-08-game-take.png)

**If it goes wrong:**

- *Walking into a coin does nothing, and no error shows.* The function's
  name doesn't match the connection. Godot reports nothing when a signal
  is emitted to a missing function, but the Script editor shows no green
  arrow beside it, and the Signals dock still lists the old name under
  `body_entered`. Name the function exactly as the connection says; or
  right-click the connection in the Signals dock, choose **Disconnect**,
  and connect again.
- *The coin is taken, but a small star stays where it was.* `Sparkle`'s
  `animation_finished` isn't connected: do item 9 again.
- *The sparkle is hidden behind the adventurer.* `Sparkle`'s **Z Index**
  is still 0.

**Solution:** [solutions/step-08/](solutions/step-08/)

### Step 9: A signal of your own

**Goal:** give the coin a signal of its own, `collected`, that carries the
coin's value; the room connects every coin to one function in code, counts
them down, and shows a hidden chest when the last one is taken.

**Nodes and settings:**

1. **The chest's scene.** Choose **Scene > New Scene**, click **Other
   Node**, pick **StaticBody2D** and rename it `Chest`. Under
   **Collision**, leave **Layer** on 1 (`walls`), so the adventurer bumps
   into it, and untick **Mask** 1: a chest doesn't need to notice anything.
   Save it as `res://scenes/chest.tscn`.
2. **Its parts.** Add these children of `Chest`:

   | Node | Type | Settings |
   | --- | --- | --- |
   | `Shadow` | Sprite2D | **Texture** `dungeon_shadows.png`, **Hframes** 4, **Frame** 1, **Position** (0, −1) |
   | `Sprite` | AnimatedSprite2D | **Sprite Frames** `chest.tres`, **Animation** `closed`, **Offset** (0, −8) |
   | `Shape` | CollisionShape2D | a new **RectangleShape2D** with **Size** (14, 8), **Position** (0, −4) |
   | `Poof` | AnimatedSprite2D | **Sprite Frames** `dungeon_effects.tres`, **Animation** `poof`, **Position** (0, −8), **Z Index** 1, hidden |
   | `Sound` | AudioStreamPlayer2D | **Stream** `sfx_clear.wav`, **Bus** `SFX` |

   Attach a script to `Chest` at `res://scripts/chest.gd`, and save.

   ![The chest's scene with Chest selected: the Scene dock lists Shadow, Sprite, Shape, Poof (hidden) and Sound, each boxed; the 2D view shows the closed wooden chest with its collision box over its lower half; the Inspector's Collision Layer 1 and an empty Mask are boxed](../../docs/img/07/step-09-chest.png)
3. **The code.** Replace `scripts/coin.gd`, `scripts/chest.gd` and
   `scripts/room.gd` with the code below, and save all three: the next two
   items set properties that the code adds.
4. **A chest in the hall.** Open `hall.tscn` and drag `scenes/chest.tscn`
   onto `Hall`. Set its **Position** to (160, 112), the middle of the
   room, and tick **Hidden at Start**.

   ![The hall with Chest selected: the Scene dock shows Chest below Coins, boxed; the 2D view shows the chest in the middle of the hall; the Inspector's Hidden at Start (on) and Position (160, 112) are boxed](../../docs/img/07/step-09-hidden.png)
5. **The room's reward.** Select `Hall`. The Inspector now shows **Coin
   Reward** under **Room**. Click **Assign...** and pick `Chest` (or drag
   `Chest` from the Scene dock onto it). Save.

**Code:** `scripts/coin.gd`, which now declares and emits a signal:

```gdscript
# SPDX-License-Identifier: MIT
class_name Coin
extends Area2D
## A coin. It spins until the adventurer touches it, then sparkles, rings and
## is gone, and tells whoever is listening that it was collected.

## Emitted when the adventurer takes the coin, with what it is worth.
signal collected(value: int)

## What the coin is worth.
@export var value := 1

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _shadow: Sprite2D = $Shadow
@onready var _sparkle: AnimatedSprite2D = $Sparkle
@onready var _sound: AudioStreamPlayer2D = $Sound


# Connected in the Signals dock: the Coin's own body_entered.
func _on_body_entered(body: Node2D) -> void:
	if body is not Adventurer:
		return
	# Taken once only: the coin stops noticing bodies. Physics is busy
	# reporting this very touch, so the change waits until it has finished.
	set_deferred(&"monitoring", false)
	_sprite.hide()
	_shadow.hide()
	_sparkle.show()
	_sparkle.play(&"sparkle")
	_sound.play()
	collected.emit(value)


# Connected in the Signals dock: the Sparkle's animation_finished. The
# sparkle outlasts the sound, so by now both are over.
func _on_sparkle_animation_finished() -> void:
	queue_free()
```

`scripts/chest.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Chest
extends StaticBody2D
## A chest. It can wait hidden until its room shows it.

## Hidden, and not in the way, until appear() is called.
@export var hidden_at_start := false

@onready var _shape: CollisionShape2D = $Shape
@onready var _poof: AnimatedSprite2D = $Poof
@onready var _sound: AudioStreamPlayer2D = $Sound


func _ready() -> void:
	# A signal can be connected to any method of any object, a built-in one
	# included: when the puff of dust has played, it hides itself.
	_poof.animation_finished.connect(_poof.hide)
	if hidden_at_start:
		hide()
		_shape.disabled = true


## Shows the chest in a puff of dust, with a jingle.
func appear() -> void:
	show()
	# This may run while physics is reporting a touch (the last coin's), when
	# a shape can't be switched on, so it is switched on just after.
	_shape.set_deferred(&"disabled", false)
	_poof.show()
	_poof.play(&"poof")
	_sound.play()
```

`scripts/room.gd`, which now connects the coins:

```gdscript
# SPDX-License-Identifier: MIT
class_name Room
extends Node2D
## A room of the dungeon: its tiles, the things in it, and the places where
## the adventurer comes in, the Marker2D nodes in Entries.

## Shown when the last coin in the room is taken: one of the room's own
## chests, picked in the Inspector, or nothing.
@export var coin_reward: Chest

## How many of the room's coins are still there.
var _coins_left := 0


func _ready() -> void:
	# The room connects every coin it holds to one function of its own: the
	# parent listens to its children.
	for coin: Coin in find_children("*", "Coin"):
		coin.collected.connect(_on_coin_collected)
		_coins_left += 1


## Where the adventurer stands on coming in by `entry`, the name of one of
## the markers in Entries.
func entry_position(entry: StringName) -> Vector2:
	var marker := get_node_or_null(NodePath("Entries/" + entry)) as Marker2D
	if marker == null:
		push_warning("%s has no entry named %s" % [name, entry])
		return Vector2(160, 112)
	return marker.position


func _on_coin_collected(_value: int) -> void:
	_coins_left -= 1
	if _coins_left == 0 and coin_reward != null:
		# Calling down: the room knows its own chest and tells it what to do.
		coin_reward.appear()
```

**Why it works:** `signal collected(value: int)` declares a signal, typed
like a function's parameters, and `collected.emit(value)` sends it: every
function connected to it runs, and gets the value. The room connects its
coins in `_ready()`. Godot readies children before their parent, so by
then every coin exists. `find_children("*", "Coin")` finds them, by their
`class_name`, however deep they are. `coin.collected.connect(...)` takes
the function itself, `_on_coin_collected` with no brackets: a function
used as a value is a *Callable*. The chest's script connects a signal
straight to a built-in method, `_poof.hide`. The coin knows nothing about
rooms or chests; it announces, and its parent listens. That is *signal
up*. The room does know its own chest and simply calls `appear()` on it:
*call down*. The exported `coin_reward` lets you pick that chest in the
Inspector, so the script needs no path to it.

**Screenshot:** ![The hall with Hall selected: the Scene dock's Chest row is boxed, and in the Inspector, under Room, Coin Reward reads Chest, boxed](../../docs/img/07/step-09.png)

**Checkpoint:** press **F5** and choose **New Game > Slot 1**.

1. The middle of the hall is empty: walk across it.
2. Take three coins. Nothing else happens.
3. Take the fourth: with a jingle and a puff of dust, a chest stands in
   the middle of the hall. Walk into it: it stops you. You can't open it
   yet; step 13 does that.

![The hall in the game as the last coin is taken: the adventurer stands on the bottom right coin's spot inside a sparkle, the other three coins' sparkles fade in the corners, and in the middle of the room a puff of dust surrounds the chest that has just appeared](../../docs/img/07/step-09-game.png)

**If it goes wrong:**

- *The chest never appears.* `Hall`'s **Coin Reward** is empty (item 5), or
  `coin.gd` doesn't call `collected.emit(value)`.
- *The chest appears but you walk through it, and the Debugger lists "Can't
  change this state while flushing queries".* The shape was switched on
  with `_shape.disabled = false`. The last coin's `collected` arrives while
  physics is still reporting that coin's touch, and a shape can't be
  switched on then. Use `_shape.set_deferred(&"disabled", false)`, as in the
  code: it waits until physics has finished.

**Solution:** [solutions/step-09/](solutions/step-09/)

### Step 10: A floor switch opens a door

**Goal:** put a door in the hall's north archway and a floor switch beside
it, and connect the switch's `toggled` signal to the door in the hall's
scene: a connection between two siblings.

**Nodes and settings:**

1. **The switch's scene.** Choose **Scene > New Scene**, click **Other
   Node**, pick **Area2D** and rename it `Switch`. Under **Collision**,
   untick every **Layer** box and set **Mask** to 2 only (`adventurer`),
   as for the coin. Save it as `res://scenes/switch.tscn`.
2. **Its parts.** Add these children of `Switch`:

   | Node | Type | Settings |
   | --- | --- | --- |
   | `Sprite` | AnimatedSprite2D | **Sprite Frames** `switch.tres`, **Animation** `up`, **Offset** (0, 8) |
   | `Shape` | CollisionShape2D | a new **RectangleShape2D** with **Size** (12, 10), **Position** (0, 8) |
   | `Sound` | AudioStreamPlayer2D | **Stream** `sfx_switch.wav`, **Bus** `SFX` |

   The offsets put the switch's origin at the plate's top edge. The hall
   sorts its children by their origin's y, so anyone whose feet are on the
   plate is drawn over it.
3. **Its connections.** Attach a script to `Switch` at
   `res://scripts/switch.gd`. In the **Signals** dock, under **Area2D**,
   double-click `body_entered(body: Node2D)` and click **Connect**; then
   double-click `body_exited(body: Node2D)` and click **Connect**. Save.

   ![The switch's scene with Switch selected: the Scene dock lists Sprite, Shape and Sound, each boxed; the 2D view shows the round stone plate with its collision box; in the Signals dock, body_entered and body_exited are unfolded with ". :: _on_body_entered()" and ". :: _on_body_exited()" under them, all boxed](../../docs/img/07/step-10-switch.png)
4. **The door's scene.** Choose **Scene > New Scene**, click **Other
   Node**, pick **StaticBody2D** and rename it `Door`. Under **Collision**,
   leave **Layer** on 1 (`walls`) and untick **Mask** 1. Save it as
   `res://scenes/door.tscn`.
5. **Its parts.** Add these children of `Door`:

   | Node | Type | Settings |
   | --- | --- | --- |
   | `Sprite` | AnimatedSprite2D | **Sprite Frames** `door_n.tres`, **Animation** `closed`, **Offset** (0, −16) |
   | `Shape` | CollisionShape2D | a new **RectangleShape2D** with **Size** (32, 32), **Position** (0, −16) |
   | `CloseTimer` | Timer | **Wait Time** 1.5, **One Shot** on |
   | `Sound` | AudioStreamPlayer2D | **Stream** `sfx_door.wav`, **Bus** `SFX` |

   The door's origin is at the bottom of the arch, and its shape fills the
   whole arch, two tiles wide and two high.

   ![The door's scene with CloseTimer selected: the Scene dock lists Sprite, Shape, CloseTimer and Sound, each boxed; the 2D view shows the closed wooden door inside its square collision shape; the Inspector's Wait Time 1.5 s and One Shot (on) are boxed](../../docs/img/07/step-10-door.png)
6. **Its connections.** Attach a script to `Door` at
   `res://scripts/door.gd`. Select `Sprite`; in the Signals dock, under
   **AnimatedSprite2D**, double-click `animation_finished()`, check that
   **Door** is picked, and click **Connect**. Select `CloseTimer`; under
   **Timer**, double-click `timeout()` and click **Connect**. Save.
7. **The code.** Replace `scripts/switch.gd` and `scripts/door.gd` with the
   code below, and save both: the next item connects to a function that
   the door's code adds.
8. **A door and a switch in the hall.** Open `hall.tscn`. Drag
   `scenes/door.tscn` onto `Hall` and set its **Position** to (160, 48),
   the foot of the north archway. Drag `scenes/switch.tscn` onto `Hall` and
   set its **Position** to (208, 52), on the floor three tiles to the
   door's right.
9. **Connect the switch to the door.** Select `Switch` in the hall. The
   Signals dock lists the script's own signal first, under **Switch**:
   double-click `toggled(on: bool)`. Under **Connect to Script**, click
   **Door**. In **Receiver Method**, replace the suggested name with
   `set_open`, and click **Connect**. Save.

   ![The Connect a Signal dialog: From Signal toggled(on: bool); under Connect to Script the hall's nodes, with Door picked, boxed; the Receiver Method box, boxed, reads set_open](../../docs/img/07/step-10-connect.png)

**Code:** `scripts/switch.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Switch
extends Area2D
## A floor switch. It is down while anything stands on it, and says so when
## that changes.

## Emitted when the first body steps on (on is true) and when the last one
## steps off (on is false).
signal toggled(on: bool)

## How many bodies stand on the switch.
var _bodies := 0

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _sound: AudioStreamPlayer2D = $Sound


# Connected in the Signals dock: the Switch's own body_entered.
func _on_body_entered(_body: Node2D) -> void:
	_bodies += 1
	# Only the first body presses the switch; a second one changes nothing.
	if _bodies == 1:
		_press(true)


# Connected in the Signals dock: the Switch's own body_exited.
func _on_body_exited(_body: Node2D) -> void:
	_bodies -= 1
	# Only the last body to step off lets it up.
	if _bodies == 0:
		_press(false)


func _press(down: bool) -> void:
	_sprite.play(&"down" if down else &"up")
	_sound.play()
	toggled.emit(down)
```

`scripts/door.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Door
extends StaticBody2D
## A door in the archway of a north wall. Closed, it fills the arch; open,
## the way through is free. It shuts a moment after it is told to close, so
## there is time to get through.

## Whether the door is open, or opening.
var is_open := false

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _shape: CollisionShape2D = $Shape
@onready var _close_timer: Timer = $CloseTimer
@onready var _sound: AudioStreamPlayer2D = $Sound


## Opens the door, or keeps it open if it was about to shut.
func open() -> void:
	_close_timer.stop()
	if is_open:
		return
	is_open = true
	# A switch's signal arrives while physics reports the step onto it, when a
	# shape can't be switched off, so it is switched off just after.
	_shape.set_deferred(&"disabled", true)
	_sprite.play(&"opening")
	_sound.play()


## Shuts the door when CloseTimer runs out, unless open() comes first.
func close() -> void:
	if is_open:
		_close_timer.start()


## Opens the door when on is true and closes it when on is false. It takes
## what a switch's toggled signal sends, so the two can be connected.
func set_open(on: bool) -> void:
	if on:
		open()
	else:
		close()


# Connected in the Signals dock: CloseTimer's timeout.
func _on_close_timer_timeout() -> void:
	is_open = false
	_shape.set_deferred(&"disabled", false)
	_sprite.play_backwards(&"opening")
	_sound.play()


# Connected in the Signals dock: the Sprite's animation_finished. Opening
# ends with the leaves folded back, and open shows the empty arch; closing
# (opening played backwards) ends on closed.
func _on_sprite_animation_finished() -> void:
	_sprite.play(&"open" if is_open else &"closed")
```

**Why it works:** the switch and the door are siblings in the hall, so the
connection between them belongs to the hall's scene, not to either of
theirs: open `hall.tscn` in a text editor and the last line is
`[connection signal="toggled" from="Switch" to="Door" method="set_open"]`.
A switch knows nothing about doors and a door nothing about switches; the
room that holds both decides what one does to the other. The connection
hands the signal's value to the method, so `set_open(on: bool)` takes the
same `bool` that `toggled(on: bool)` sends. The switch counts bodies,
because each one that steps on or off emits its own `body_entered` or
`body_exited`, and only the first on and the last off change anything.
The door's `close()` doesn't shut it but starts `CloseTimer`, and `open()`
stops the timer: a one-shot Timer emits `timeout` once, 1.5 seconds later,
and that is when the door really shuts.

**Screenshot:** ![The hall with Switch selected: the Scene dock's Door and Switch rows are boxed; in the Signals dock, under Switch, toggled(on: bool) is unfolded with "../Door :: set_open()" under it, both boxed](../../docs/img/07/step-10.png)

**Checkpoint:** press **F5** and choose **New Game > Slot 1**.

1. A wooden door shuts the archway at the top of the hall. Walk into it:
   it stops you.
2. Step on the round plate to the door's right: it clicks down, and the
   door swings open with a heavy rumble.

   ![The adventurer standing on the switch to the right of the archway, and the archway open](../../docs/img/07/step-10-game.png)
3. Step off and walk straight into the archway: the door is still open.

   ![The adventurer walking up into the open archway, with the switch behind them back up](../../docs/img/07/step-10-game-through.png)
4. Stand in the archway: 1.5 seconds after you stepped off the plate, the
   door swings shut and pushes you back into the hall. Step 11 makes the
   archway lead somewhere.

**If it goes wrong:**

- *The door never opens, and no error shows.* The receiver method isn't
  `set_open`. If you kept the suggested `_on_switch_toggled`, Godot added an
  empty function by that name to `door.gd`, and the switch calls that.
  Right-click the connection under `toggled` in the Signals dock, choose
  **Disconnect**, connect again with `set_open`, and delete the empty
  function.
- *The door shuts again and again, even when it is already shut.*
  `CloseTimer`'s **One Shot** is off, so it times out every 1.5 seconds.
- *The plate is drawn over the adventurer's feet.* The switch's `Sprite`
  **Offset** or `Shape` **Position** isn't (0, 8).

**Solution:** [solutions/step-10/](solutions/step-10/)

### Step 11: Doorways and the room loader

**Goal:** walk through the hall's door into a second room: a Doorway says
where it leads, its room passes that up, and the Dungeon fades to black,
swaps the rooms and fades back.

**Nodes and settings:**

1. **The doorway's scene.** Choose **Scene > New Scene**, click **Other
   Node**, pick **Area2D** and rename it `Doorway`. Under **Collision**,
   untick every **Layer** box and set **Mask** to 2 only (`adventurer`).
   Add a **CollisionShape2D** child named `Shape` with a new
   **RectangleShape2D** of **Size** (32, 12), two tiles wide. Attach a
   script to `Doorway` at `res://scripts/doorway.gd`, and in the **Signals**
   dock, under **Area2D**, double-click `body_entered(body: Node2D)` and
   click **Connect**. Save it as `res://scenes/doorway.tscn`.

   ![The doorway's scene with Doorway selected: the Scene dock's Shape row is boxed, the 2D view shows the flat collision rectangle, and in the Signals dock body_entered is unfolded with ". :: _on_body_entered()" under it, both boxed](../../docs/img/07/step-11-doorway.png)
2. **The code.** Replace `scripts/doorway.gd`, `scripts/room.gd` and
   `scripts/dungeon.gd` with the code below, and save all three: the next
   items set properties that the doorway's code adds.
3. **A doorway in the hall.** Open `hall.tscn`. Add a **Node2D** child of
   `Hall` named `Doorways`. Drag `scenes/doorway.tscn` onto `Doorways` and
   rename it `North`. Set its **Position** to (160, 24), inside the
   archway, behind the door; its **To Room** to `levers`; and its **To
   Entry** to `South`. Save.
4. **The levers room, from a copy of the hall.** In the FileSystem dock,
   right-click `scenes/rooms/hall.tscn`, choose **Duplicate...**, name the
   copy `levers.tscn`, and open it. Then:
   - Rename the root `Levers`.
   - Delete `Coins`, `Chest`, `Door` and `Switch`: select each and press
     **Delete**. Select `Levers`: if **Coin Reward** still names the chest,
     click the reset arrow beside it.
   - In `Entries`, delete `North`, rename `Start` to `South`, and set its
     **Position** to (160, 196), just above the stairs.
   - In `Doorways`, rename `North` to `South`, set its **Position** to
     (160, 218), on the stairs, its **To Room** to `hall` and its **To
     Entry** to `North`.
5. **Repaint the copy.** The levers room has two archways in its north
   wall instead of one, a crack instead of the banners, four runes in the
   middle of the floor, and stairs down through a gap in the south wall.
   Paint these cells over the hall's; they are boxed in yellow below.
   Tiles are named by their place in their sheet, as at step 4.

   ![The levers room with a cell grid, columns 0 to 19 and rows 0 to 13: archways at columns 4 and 5 and at 14 and 15 of rows 1 and 2, a crack at column 8, plain wall at 9 and 10, four gold runes at columns 9 and 10 of rows 7 and 8, and stairs at columns 9 and 10 of row 13 between two wall corners; every cell to change is boxed in yellow](../../docs/img/07/step-11-game-map.png)

   | Layer | Tile in the sheet | Cells (column, row) |
   | --- | --- | --- |
   | Walls | wall face, top and bottom (1, 3), (1, 4) | (9, 1), (10, 1); (9, 2), (10, 2) |
   | Walls | arch, four tiles (3, 3), (4, 3), (3, 4), (4, 4) | (4, 1), (5, 1), (4, 2), (5, 2); and (14, 1), (15, 1), (14, 2), (15, 2) |
   | Walls | cracked face, top and bottom (5, 3), (5, 4) | (8, 1); (8, 2) |
   | Walls | none: right-click to erase | (9, 13), (10, 13) |
   | Walls | wall top, top right corner (2, 0) | (8, 13) |
   | Walls | wall top, top left corner (0, 0) | (11, 13) |
   | Floor | rune (2, 1) | (9, 7), (10, 7), (9, 8), (10, 8) |
   | Floor | stairs (3, 1) | (9, 13), (10, 13) |

   Save. The arches have no collision, so the two north archways are open
   alcoves for now: steps 12 and 13 put a gate and a way through in them.

   ![The levers room with Doorways > South selected: the Scene dock's Entries > South and Doorways > South rows are boxed, the FileSystem dock shows levers.tscn beside hall.tscn in rooms, boxed, the 2D view shows the whole room with its two archways, runes and stairs, and the Inspector's To Room (hall) and To Entry (North) are boxed](../../docs/img/07/step-11-levers.png)
6. **The fade.** Open `dungeon.tscn`. Add a **CanvasLayer** child of
   `Dungeon` named `Fade` and set its **Layer** to 5: over the HUD, which
   is on layer 1, and under the menus on layer 10. Add a **ColorRect**
   child of `Fade` named `Black`. Set its **Anchors Preset** to **Full
   Rect**; click its **Color** and set it to black with **A** 0, fully
   see-through (the hex box reads `00000000`); and under **Mouse**, set
   **Filter** to **Ignore**, so it never takes a click meant for a menu.
   Then add an **AudioStreamPlayer** child of `Fade` named `Swish`:
   **Stream** `assets/audio/sfx_stairs.wav`, **Bus** `SFX`. It is not a 2D
   player, so it sounds the same wherever the adventurer is. Save.

   ![The dungeon's scene with Black selected: the Scene dock's Fade and Black rows are boxed, with Swish below Black, the 2D view shows Black's outline round the screen, and the Inspector's Color, a see-through swatch, is boxed above Anchors Preset Full Rect](../../docs/img/07/step-11-fade.png)

**Code:** `scripts/doorway.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Doorway
extends Area2D
## A way out of a room. It knows where it leads, and says so when the
## adventurer steps in; it doesn't know how rooms are changed.

## Emitted when the adventurer steps in, with the room it leads to and the
## entry to come in by there.
signal entered(room_name: String, entry: StringName)

## The room this doorway leads to: its scene's name in scenes/rooms/.
@export var to_room := ""
## Where to come in, in that room: the name of one of its Entries markers.
@export var to_entry: StringName


# Connected in the Signals dock: the Doorway's own body_entered.
func _on_body_entered(_body: Node2D) -> void:
	entered.emit(to_room, to_entry)
```

`scripts/room.gd`, which now passes its doorways' signal up:

```gdscript
# SPDX-License-Identifier: MIT
class_name Room
extends Node2D
## A room of the dungeon: its tiles, the things in it, and the places where
## the adventurer comes in, the Marker2D nodes in Entries.

## Emitted when the adventurer steps into one of the room's doorways, with the
## room it leads to and the entry to come in by there.
signal exit_requested(room_name: String, entry: StringName)

## Shown when the last coin in the room is taken: one of the room's own
## chests, picked in the Inspector, or nothing.
@export var coin_reward: Chest

## How many of the room's coins are still there.
var _coins_left := 0


func _ready() -> void:
	# The room connects every coin it holds to one function of its own: the
	# parent listens to its children.
	for coin: Coin in find_children("*", "Coin"):
		coin.collected.connect(_on_coin_collected)
		_coins_left += 1
	# Passing a signal up: each doorway's entered is connected straight to
	# the room's own exit_requested, which sends it on with the same values.
	for doorway: Doorway in find_children("*", "Doorway"):
		doorway.entered.connect(exit_requested.emit)


## Where the adventurer stands on coming in by `entry`, the name of one of
## the markers in Entries.
func entry_position(entry: StringName) -> Vector2:
	var marker := get_node_or_null(NodePath("Entries/" + entry)) as Marker2D
	if marker == null:
		push_warning("%s has no entry named %s" % [name, entry])
		return Vector2(160, 112)
	return marker.position


func _on_coin_collected(_value: int) -> void:
	_coins_left -= 1
	if _coins_left == 0 and coin_reward != null:
		# Calling down: the room knows its own chest and tells it what to do.
		coin_reward.appear()
```

`scripts/dungeon.gd`, which now changes rooms:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The dungeon: the scene the game plays in. It holds the adventurer, the HUD
## and the menus, and shows one room at a time.

## Where the rooms' scenes are: each is named after its room.
const ROOM_PATH := "res://scenes/rooms/%s.tscn"
## How long the screen takes to go black between rooms, and to come back.
const FADE_TIME := 0.25

## The room on show.
var room: Room

## The fade between two rooms, while it runs.
var _fade: Tween

@onready var _adventurer: Adventurer = $Adventurer
@onready var _black: ColorRect = $Fade/Black
@onready var _swish: AudioStreamPlayer = $Fade/Swish


func _ready() -> void:
	# The room and the way in that the run has reached: the hall's Start in a
	# new run, wherever the save says on Continue.
	_show_room(Game.room(), Game.entry())
	print("Signals and Event Bus ready: slot %d, the %s, %d of %d half hearts, %d coins" % [
			Saves.slot, Game.room(), Game.health(), Game.MOST_HEALTH, Game.coins()])


# Puts a room in the dungeon, with the adventurer at one of its entries.
func _show_room(room_name: String, entry: StringName) -> void:
	room = (load(ROOM_PATH % room_name) as PackedScene).instantiate() as Room
	add_child(room)
	# First in the Scene dock, so the room's floor is drawn under everything.
	move_child(room, 0)
	# Connected at run time: the room didn't exist until now, so nothing in
	# the editor could connect it.
	room.exit_requested.connect(_on_room_exit_requested)
	_adventurer.position = room.entry_position(entry)
	_adventurer.set_physics_process(true)
	Game.enter(room_name, entry)


func _on_room_exit_requested(room_name: String, entry: StringName) -> void:
	# The adventurer stands still until the next room is in.
	_adventurer.set_physics_process(false)
	_swish.play()
	# One change at a time: if one is still running, stop it and start again
	# from here, or both would make a room.
	if _fade != null:
		_fade.kill()
	var old_room := room
	_fade = create_tween()
	_fade.tween_property(_black, ^"color:a", 1.0, FADE_TIME)
	_fade.tween_callback(old_room.queue_free)
	# tween_await (new in 4.7) holds the tween until a signal comes:
	# queue_free() frees the room only at the end of the frame, and it emits
	# tree_exited as it goes. Until then both rooms would be in the dungeon.
	_fade.tween_await(old_room.tree_exited).set_timeout(1.0)
	_fade.tween_callback(_show_room.bind(room_name, entry))
	_fade.tween_property(_black, ^"color:a", 0.0, FADE_TIME)
```

**Why it works:** the doorway knows where it leads and nothing else; the
room doesn't change rooms either; only the Dungeon, which owns the rooms,
can swap one for another. So the news travels up two levels. The room
connects each doorway's `entered` straight to `exit_requested.emit`: a
signal's `emit` is a function like any other, so the room re-sends the
signal with the same values and needs no function of its own. The Dungeon
can't connect a room in the editor, because the room only exists once
`_show_room()` has made it, so it connects each room in code as it adds
it. A Tween does the rest, one step after another: it darkens `Black`,
frees the old room, waits, makes the new room, and lightens `Black` again.
`queue_free()` frees a node only at the end of the frame, and the node
emits `tree_exited` as it goes; `tween_await()`, new in Godot 4.7, holds
the tween until that signal comes, so the two rooms are never in the
dungeon together. Its `set_timeout(1.0)` lets the tween go on anyway after
a second, should the signal never come. `bind()` fixes the values that
`_show_room` will be called with when its turn comes; step 12 says more
about it.

**Screenshot:** ![The hall with Doorways > North selected: the Scene dock's Doorways and North rows are boxed, the 2D view shows the whole hall with the door in the archway, and the Inspector's To Room (levers) and To Entry (South) are boxed](../../docs/img/07/step-11.png)

**Checkpoint:** press **F5** and choose **New Game > Slot 1**.

1. Step on the switch, then walk up through the open door. As you reach
   the top of the archway the adventurer stops, a swish plays, and the
   screen fades to black.

   ![The adventurer standing in the hall's archway, with the whole screen half dark](../../docs/img/07/step-11-game.png)
2. The screen comes back on the levers room: you stand at the bottom, by
   the stairs, with four runes in the middle and two dark archways at the
   top.

   ![The levers room: the adventurer near the bottom, just above the stairs, the four gold runes in the middle of the floor](../../docs/img/07/step-11-game-levers.png)
3. Walk down the stairs: the screen fades again, and you are in the hall,
   below its door, shut again. The coins are back too: each room is made
   new each time you come in, until step 21 makes the dungeon remember.
4. Go back up to the levers room, choose **Pause > Save**, then **Return
   to Title** and **Continue**: you are in the levers room, at the stairs.

**If it goes wrong:**

- *The screen goes black, and the Debugger lists "Cannot open file
  'res://scenes/rooms/lever.tscn'" and "Cannot call method 'instantiate'
  on a null value".* The doorway's **To Room** isn't the name of a scene in
  `scenes/rooms/`: it must be `levers`, as the file is named.
- *Walking into the archway does nothing.* The doorway's `body_entered`
  isn't connected (item 1), its **Mask** isn't 2, or the hall's
  `Doorways` node is missing its `North`.
- *You arrive in the levers room in the middle of the floor, and the
  Output says "Levers has no entry named South".* The marker in `Entries`
  is still named `Start`.

**Solution:** [solutions/step-11/](solutions/step-11/)

### Step 12: Three levers, one gate

**Goal:** put three levers and a gate in the levers room; the gate
connects every lever's `toggled` signal to one function with `bind()`, so
it knows which lever moved, and rises only while all three are on.

**Nodes and settings:**

1. **The reach's scene.** The adventurer uses a lever by standing next to
   it and pressing `interact`. A small scene of its own does that part, so
   that step 13's chests can use it too. Choose **Scene > New Scene**,
   click **Other Node**, pick **Area2D** and rename it `Reach`. Under
   **Collision**, untick every **Layer** box and set **Mask** to 2 only
   (`adventurer`). Add a **CollisionShape2D** child named `Shape` with a
   new **CircleShape2D** of **Radius** 14. Attach a script to `Reach` at
   `res://scripts/reach.gd`, replace what it holds with `scripts/reach.gd`
   from **Code** below, and save the script and the scene, as
   `res://scenes/reach.tscn`: the lever connects to the signal it declares.

   ![The reach's scene with Shape selected: the Scene dock's Shape row is boxed, the 2D view shows a round shape, and in the Inspector, under the CircleShape2D, Radius 14 px is boxed](../../docs/img/07/step-12-reach.png)
2. **The lever's scene.** Choose **Scene > New Scene**, click **Other
   Node**, pick **StaticBody2D** and rename it `Lever`. Under
   **Collision**, leave **Layer** on 1 (`walls`), so the adventurer bumps
   into its base, and untick **Mask** 1. Save it as
   `res://scenes/lever.tscn`, and add these children of `Lever`:

   | Node | Type | Settings |
   | --- | --- | --- |
   | `Sprite` | AnimatedSprite2D | **Sprite Frames** `lever.tres`, **Animation** `off`, **Offset** (0, −16) |
   | `Shape` | CollisionShape2D | a new **RectangleShape2D** with **Size** (12, 6), **Position** (0, −3): the base |
   | `Reach` | drag `scenes/reach.tscn` onto `Lever` | **Position** (0, −3) |
   | `Sound` | AudioStreamPlayer2D | **Stream** `sfx_lever.wav`, **Bus** `SFX` |

3. **Its connection.** Attach a script to `Lever` at
   `res://scripts/lever.gd`. Select `Reach`: the Signals dock lists its own
   signal first, under **Reach**. Double-click `used()`, check that
   **Lever** is picked under **Connect to Script**, and click **Connect**.
   Save.

   ![The lever's scene with Reach selected: the Scene dock lists Sprite, Shape, Reach and Sound, each boxed; the 2D view shows the lever with its round reach over its base; in the Signals dock, under Reach, used() is unfolded with ".. :: _on_reach_used()" under it, both boxed](../../docs/img/07/step-12-lever.png)
4. **The gate's scene.** Choose **Scene > New Scene**, click **Other
   Node**, pick **StaticBody2D** and rename it `Gate`. Leave **Layer** on 1
   and untick **Mask** 1. Save it as `res://scenes/gate.tscn` and add these
   children:

   | Node | Type | Settings |
   | --- | --- | --- |
   | `Sprite` | AnimatedSprite2D | **Sprite Frames** `gate_n.tres`, **Animation** `closed`, **Offset** (0, −16) |
   | `Shape` | CollisionShape2D | a new **RectangleShape2D** with **Size** (32, 32), **Position** (0, −16) |
   | `Sound` | AudioStreamPlayer2D | **Stream** `sfx_gate.wav`, **Bus** `SFX` |

   Attach a script to `Gate` at `res://scripts/gate.gd`. Select `Sprite`;
   in the Signals dock, under **AnimatedSprite2D**, double-click
   `animation_finished()`, check that **Gate** is picked, and click
   **Connect**. Save.

   ![The gate's scene with Sprite selected: the Scene dock lists Sprite, Shape and Sound, each boxed; the 2D view shows the portcullis inside its square shape; in the Signals dock animation_finished() is unfolded with its connection to _on_sprite_animation_finished, both boxed](../../docs/img/07/step-12-gate.png)
5. **The code.** Replace `scripts/lever.gd` and `scripts/gate.gd` with
   the code below, and save both: the next item sets the gate's
   **Levers**, which its code adds.
6. **Levers and a gate in the levers room.** Open `levers.tscn`. Drag
   `scenes/lever.tscn` onto `Levers` three times, and name and place the
   levers:

   | Lever | Position |
   | --- | --- |
   | `Lever1` | (48, 104) |
   | `Lever2` | (272, 104) |
   | `Lever3` | (104, 176) |

   Drag `scenes/gate.tscn` onto `Levers`, name it `Gate`, and set its
   **Position** to (80, 48), the foot of the left archway. In the
   Inspector, under **Gate**, click **Levers** (it reads `Array[Lever]
   (size 0)`), click **Add Element** three times, and set the three
   elements, in order, to `Lever1`, `Lever2` and `Lever3`: click
   **Assign...** and pick each in the list. Save.

**Code:** `scripts/reach.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Reach
extends Area2D
## The space round something the adventurer can use. While they stand in
## it, the interact action uses it: the Reach says so, and its owner decides
## what using it means.

## Emitted when the adventurer, standing in the Reach, presses interact.
signal used


func _unhandled_input(event: InputEvent) -> void:
	# The Mask finds only the adventurer, so any body inside is them.
	if event.is_action_pressed(&"interact") and has_overlapping_bodies():
		# One press uses one thing, even where two Reaches overlap.
		get_viewport().set_input_as_handled()
		used.emit()
```

`scripts/lever.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Lever
extends StaticBody2D
## A lever on the floor. Using it pulls it over, one way or the other.

## Emitted each time the lever is pulled: on is true when it is now on.
signal toggled(on: bool)

## Whether the lever is on.
var is_on := false

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _sound: AudioStreamPlayer2D = $Sound


# Connected in the Signals dock: Reach's used.
func _on_reach_used() -> void:
	is_on = not is_on
	_sprite.play(&"on" if is_on else &"off")
	_sound.play()
	toggled.emit(is_on)
```

`scripts/gate.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Gate
extends StaticBody2D
## A portcullis in a north archway. It is up while every one of its levers
## is on, and down again as soon as one is off.

## The levers that raise the gate: pick them in the Inspector.
@export var levers: Array[Lever] = []

## Whether the gate is up, or going up.
var is_open := false

## Which of the levers are on, in the same order as levers.
var _on: Array[bool] = []

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _shape: CollisionShape2D = $Shape
@onready var _sound: AudioStreamPlayer2D = $Sound


func _ready() -> void:
	for i in levers.size():
		_on.append(levers[i].is_on)
		# Every lever sends the same toggled(on). bind(i) adds the lever's
		# place in the list to each call, after the signal's own value, so
		# one function can tell the levers apart.
		levers[i].toggled.connect(_on_lever_toggled.bind(i))


func _on_lever_toggled(on: bool, index: int) -> void:
	_on[index] = on
	_set_open(not _on.has(false))


func _set_open(open: bool) -> void:
	if open == is_open:
		return
	is_open = open
	# As the door: the shape follows once physics has finished its step.
	_shape.set_deferred(&"disabled", open)
	if open:
		_sprite.play(&"opening")
	else:
		_sprite.play_backwards(&"opening")
	_sound.play()


# Connected in the Signals dock: the Sprite's animation_finished.
func _on_sprite_animation_finished() -> void:
	_sprite.play(&"open" if is_open else &"closed")
```

**Why it works:** the Reach does one job and reports it with one signal:
`has_overlapping_bodies()` says whether anything on its **Mask** stands in
it, which can only be the adventurer, and `used` says it was used. The
lever doesn't know about keys or the adventurer, only that it was used.
The levers are the gate's siblings, so the gate is given them in the
Inspector, as the room was given its chest at step 9; a typed
`Array[Lever]` is saved in the room's scene as three node paths.
`_on_lever_toggled`, with no brackets, is the function itself, a
*Callable*, and `bind(i)` makes a new Callable that adds `i` after
whatever values the signal sends. So when the third lever sends
`toggled(true)`, the gate hears `_on_lever_toggled(true, 2)`, one function
for every lever. The gate keeps one `bool` for each lever and rises when
none of them is `false`.

**A lambda instead of `bind()`:** this line connects the levers too, with
a function written in place, a *lambda*, that passes the index on:

<!-- snippet -->
```gdscript
levers[i].toggled.connect(func(on: bool) -> void: _on_lever_toggled(on, i))
```

It works the same, but it is harder to undo. A connection made with
`bind()` can be removed by naming the method, with or without its bound
values: `levers[i].toggled.disconnect(_on_lever_toggled)`. Each lambda is
a new function, though, so writing the same `func(...)` again in
`disconnect()` finds nothing, and Godot reports "Attempt to disconnect a
nonexistent connection from 'Lever1:<StaticBody2D#…>'. Signal: 'toggled',
callable: '<anonymous lambda>(self lambda)'" (a self lambda: it calls a
method of the gate). To disconnect a lambda, keep it in a variable when
you connect it, and pass that variable to `disconnect()`. The tests at the
end of the lesson look for `bind()`.

**Screenshot:** ![The levers room with Gate selected: the Scene dock's Lever1, Lever2, Lever3 and Gate rows are boxed; the 2D view shows the portcullis in the left archway and the three levers with their round reaches; the Inspector's Levers, unfolded, lists Lever1, Lever2 and Lever3, boxed](../../docs/img/07/step-12.png)

**Checkpoint:** press **F5**, choose **New Game > Slot 1**, open the
hall's door and go up into the levers room.

1. Walk up to the lever on the left and press **E** (or the bottom face
   button): it clanks over to the right, and its light turns from red to
   green. Press again: it goes back. Pressing **E** away from every lever
   does nothing.
2. Pull all three levers on. As the last one moves, the portcullis in the
   left archway rattles up.

   ![The adventurer beside the lever on the right, all three levers over to the right with green lights, and the portcullis in the left archway rising](../../docs/img/07/step-12-game.png)
3. Walk up into the left archway: you can now.

   ![The adventurer standing in the left archway with the gate raised](../../docs/img/07/step-12-game-open.png)
4. Pull one lever back: the gate drops again. Step 13 puts a way through
   behind it.

**If it goes wrong:**

- *The Debugger lists "Error calling from signal 'toggled' to callable:
  'StaticBody2D(gate.gd)::_on_lever_toggled': Method expected 2 argument(s),
  but called with 1".* The lever was connected without `.bind(i)`: the
  signal sends one value and the function wants two.
- *Pressing E next to a lever does nothing.* `Reach`'s `used` isn't
  connected to the lever (item 3), or the Reach's **Mask** isn't 2.
- *The gate never rises.* Its **Levers** list is empty or names a lever
  twice: each of the three must be there once.

**Solution:** [solutions/step-12/](solutions/step-12/)

### Step 13: Chests, pots and connect flags

**Goal:** go through the gate into a store room with a chest and four
pots; the room connects each chest with `CONNECT_ONE_SHOT`, so its coins
come out only the first time, and each pot with `CONNECT_DEFERRED`, so it
can safely add a coin while physics is busy.

**Nodes and settings:**

1. **A chest you can open.** Open `chest.tscn`. Drag `scenes/reach.tscn`
   onto `Chest` and set its **Position** to (0, −4). Add an
   **AudioStreamPlayer2D** child of `Chest` named `Lid`: **Stream**
   `assets/audio/sfx_chest.wav`, **Bus** `SFX`. Select `Reach`, and in the
   Signals dock double-click `used()` and click **Connect**. Select
   `Sprite`, double-click `animation_finished()` under
   **AnimatedSprite2D**, and click **Connect**. Save.

   ![The chest's scene with Reach selected: the Scene dock's Reach and Lid rows are boxed, the 2D view shows the chest inside its round reach, and in the Signals dock, under Reach, used() is unfolded with ".. :: _on_reach_used()" under it, both boxed](../../docs/img/07/step-13-chest.png)
2. **The pot's scene.** Choose **Scene > New Scene**, click **Other
   Node**, pick **StaticBody2D** and rename it `Pot`. Leave **Layer** on 1
   (`walls`) and untick **Mask** 1. Save it as `res://scenes/pot.tscn`,
   and add these children of `Pot`:

   | Node | Type | Settings |
   | --- | --- | --- |
   | `Shadow` | Sprite2D | **Texture** `dungeon_shadows.png`, **Hframes** 4, **Position** (0, −1) |
   | `Sprite` | Sprite2D | **Texture** `dungeon_props.png`, **Hframes** 5, **Frame** 0 (the pot), **Offset** (0, −12) |
   | `Shape` | CollisionShape2D | a new **RectangleShape2D** with **Size** (12, 6), **Position** (0, −3): the base |
   | `Bump` | Area2D | untick every **Layer** box, **Mask** 2 only (`adventurer`) |
   | `Shape`, a child of `Bump` | CollisionShape2D | a new **RectangleShape2D** with **Size** (16, 10), **Position** (0, −3): a little wider than the base |
   | `Shards` | AnimatedSprite2D | **Sprite Frames** `dungeon_effects.tres`, **Animation** `shards`, **Visible** off, **Z Index** 1, **Position** (0, −8) |
   | `Sound` | AudioStreamPlayer2D | **Stream** `sfx_pot.wav`, **Bus** `SFX` |

   Attach a script to `Pot` at `res://scripts/pot.gd`. Select `Bump`,
   double-click `body_entered(body: Node2D)` in the Signals dock and click
   **Connect**; select `Shards`, double-click `animation_finished()` and
   click **Connect**. Save.

   ![The pot's scene with Bump selected: the Scene dock's Shadow, Sprite, Shape, Bump, Shards and Sound rows are boxed, the 2D view shows the pot with its bump area round its base, and in the Signals dock body_entered is unfolded with ".. :: _on_bump_body_entered()" under it, both boxed](../../docs/img/07/step-13-pot.png)
3. **The code.** Replace `scripts/chest.gd` and `scripts/room.gd` and
   write `scripts/pot.gd`, with the code below. Save all three.
4. **The store, from a copy of the hall.** In the FileSystem dock,
   right-click `scenes/rooms/hall.tscn`, choose **Duplicate...**, name the
   copy `store.tscn`, and open it. Then:
   - Rename the root `Store`.
   - Delete `Coins`, `Door` and `Switch`. Keep `Chest`: set its
     **Position** to (160, 96) and untick **Hidden at Start**. Select
     `Store` and click the reset arrow beside **Coin Reward**: this chest
     isn't anyone's reward.
   - In `Entries`, delete `North`, rename `Start` to `South`, and set its
     **Position** to (80, 196).
   - In `Doorways`, rename `North` to `South`, set its **Position** to
     (80, 218), its **To Room** to `levers` and its **To Entry** to
     `NorthWest`.
   - Add a **Node2D** child of `Store` named `Pots` and tick its **Y Sort
     Enabled** (under **CanvasItem > Ordering**), so the pots sort with
     the adventurer. Drag `scenes/pot.tscn` onto `Pots` four times:

     | Pot | Position |
     | --- | --- |
     | `Pot1` | (232, 72) |
     | `Pot2` | (256, 72) |
     | `Pot3` | (280, 72) |
     | `Pot4` | (40, 184) |
5. **Repaint the copy.** The store has no archway in its north wall, the
   stairs in the south wall are on the left, and there is a grate in the
   floor. Paint these cells, boxed in yellow below:

   ![The store with a cell grid, columns 0 to 19 and rows 0 to 13: plain wall at columns 9 and 10 of rows 1 and 2, stairs at columns 4 and 5 of row 13 between two wall corners at 3 and 6, and a grate at column 12 of row 6; every cell to change is boxed in yellow, and the chest and four pots stand on the floor](../../docs/img/07/step-13-game-map.png)

   | Layer | Tile in the sheet | Cells (column, row) |
   | --- | --- | --- |
   | Walls | wall face, top and bottom (1, 3), (1, 4) | (9, 1), (10, 1); (9, 2), (10, 2) |
   | Walls | none: right-click to erase | (4, 13), (5, 13) |
   | Walls | wall top, top right corner (2, 0) | (3, 13) |
   | Walls | wall top, top left corner (0, 0) | (6, 13) |
   | Floor | stairs (3, 1) | (4, 13), (5, 13) |
   | Floor | grate (1, 1) | (12, 6) |

   Save. The east wall stays closed until step 15 opens a way into the
   slime den.
6. **The way in.** Open `levers.tscn`. Add a **Marker2D** child of
   `Entries` named `NorthWest` at (80, 72), just below the gate. Drag
   `scenes/doorway.tscn` onto `Doorways`, rename it `NorthWest`, and set
   its **Position** to (80, 24), at the back of the left archway, behind
   the gate; its **To Room** to `store`; and its **To Entry** to `South`.
   Save.

   ![The levers room with Doorways > NorthWest selected: the Scene dock's Entries > NorthWest and Doorways > NorthWest rows are boxed, the 2D view shows the doorway's shape at the back of the left archway, behind the gate, and the Inspector's To Room (store) and To Entry (South) are boxed](../../docs/img/07/step-13-levers.png)

**Code:** `scripts/chest.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Chest
extends StaticBody2D
## A chest. Using it lifts the lid, and using it again shuts it. It can wait
## hidden until its room shows it.

## Emitted each time the lid is lifted.
signal opened

## Hidden, and not in the way, until appear() is called.
@export var hidden_at_start := false

## Whether the lid is up, or going up.
var is_open := false

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _shape: CollisionShape2D = $Shape
@onready var _poof: AnimatedSprite2D = $Poof
@onready var _sound: AudioStreamPlayer2D = $Sound
@onready var _lid: AudioStreamPlayer2D = $Lid


func _ready() -> void:
	# A signal can be connected to any method of any object, a built-in one
	# included: when the puff of dust has played, it hides itself.
	_poof.animation_finished.connect(_poof.hide)
	if hidden_at_start:
		hide()
		_shape.disabled = true


## Shows the chest in a puff of dust, with a jingle.
func appear() -> void:
	show()
	# This may run while physics is reporting a touch (the last coin's), when
	# a shape can't be switched on, so it is switched on just after.
	_shape.set_deferred(&"disabled", false)
	_poof.show()
	_poof.play(&"poof")
	_sound.play()


# Connected in the Signals dock: Reach's used.
func _on_reach_used() -> void:
	# A chest still waiting to appear can't be used.
	if not visible:
		return
	is_open = not is_open
	if is_open:
		_sprite.play(&"opening")
	else:
		_sprite.play_backwards(&"opening")
	_lid.play()
	if is_open:
		opened.emit()


# Connected in the Signals dock: the Sprite's animation_finished.
func _on_sprite_animation_finished() -> void:
	_sprite.play(&"open" if is_open else &"closed")
```

`scripts/pot.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Pot
extends StaticBody2D
## A clay pot. Walking into it smashes it; it says where it broke, and its
## room decides what was inside.

## Emitted as the pot breaks, with where it stood in its room.
signal broken(at: Vector2)

## Seconds from breaking to being freed: the length of the crack, which
## lasts longer than the shards and would be cut short if the pot went first.
const GONE_AFTER := 0.6

@onready var _shadow: Sprite2D = $Shadow
@onready var _sprite: Sprite2D = $Sprite
@onready var _shape: CollisionShape2D = $Shape
@onready var _bump: Area2D = $Bump
@onready var _shards: AnimatedSprite2D = $Shards
@onready var _sound: AudioStreamPlayer2D = $Sound


# Connected in the Signals dock: Bump's body_entered. Bump reaches a little
# past the pot's base, so walking into the pot touches it.
func _on_bump_body_entered(_body: Node2D) -> void:
	# Physics is reporting the touch: both changes wait until it has finished.
	_bump.set_deferred(&"monitoring", false)
	_shape.set_deferred(&"disabled", true)
	_shadow.hide()
	_sprite.hide()
	_shards.show()
	_shards.play(&"shards")
	_sound.play()
	broken.emit(position)
	# A one-off timer from the scene tree, connected straight to the pot's
	# own queue_free. false: it stops while the game is paused, as the
	# crack's sound does, so a pause can't cut the sound short.
	get_tree().create_timer(GONE_AFTER, false).timeout.connect(queue_free)


# Connected in the Signals dock: Shards' animation_finished.
func _on_shards_animation_finished() -> void:
	_shards.hide()
```

`scripts/room.gd`, which now connects chests and pots with flags:

```gdscript
# SPDX-License-Identifier: MIT
class_name Room
extends Node2D
## A room of the dungeon: its tiles, the things in it, and the places where
## the adventurer comes in, the Marker2D nodes in Entries.

## Emitted when the adventurer steps into one of the room's doorways, with the
## room it leads to and the entry to come in by there.
signal exit_requested(room_name: String, entry: StringName)

## The coin a chest or a pot gives.
const COIN_SCENE := preload("res://scenes/coin.tscn")
## How many coins come out of a chest.
const CHEST_COINS := 5

## Shown when the last coin in the room is taken: one of the room's own
## chests, picked in the Inspector, or nothing.
@export var coin_reward: Chest

## How many of the room's coins are still there.
var _coins_left := 0


func _ready() -> void:
	# The room connects every coin it holds to one function of its own: the
	# parent listens to its children.
	for coin: Coin in find_children("*", "Coin"):
		coin.collected.connect(_on_coin_collected)
		_coins_left += 1
	# Passing a signal up: each doorway's entered is connected straight to
	# the room's own exit_requested, which sends it on with the same values.
	for doorway: Doorway in find_children("*", "Doorway"):
		doorway.entered.connect(exit_requested.emit)
	# CONNECT_ONE_SHOT: the connection is removed after its first call. A
	# chest can be opened again and again; its coins come out the first time.
	for chest: Chest in find_children("*", "Chest"):
		chest.opened.connect(_on_chest_opened.bind(chest), CONNECT_ONE_SHOT)
	# CONNECT_DEFERRED: the call waits until the end of the frame. A pot
	# breaks while physics reports the bump, and adding an area, such as a
	# coin, before physics has finished makes Godot print an error.
	for pot: Pot in find_children("*", "Pot"):
		pot.broken.connect(_on_pot_broken, CONNECT_DEFERRED)


## Where the adventurer stands on coming in by `entry`, the name of one of
## the markers in Entries.
func entry_position(entry: StringName) -> Vector2:
	var marker := get_node_or_null(NodePath("Entries/" + entry)) as Marker2D
	if marker == null:
		push_warning("%s has no entry named %s" % [name, entry])
		return Vector2(160, 112)
	return marker.position


func _on_coin_collected(_value: int) -> void:
	_coins_left -= 1
	if _coins_left == 0 and coin_reward != null:
		# Calling down: the room knows its own chest and tells it what to do.
		coin_reward.appear()


func _on_chest_opened(chest: Chest) -> void:
	# The coins land in a row in front of the chest.
	for i in CHEST_COINS:
		_drop_coin(chest.position + Vector2(-24 + i * 12, 20))


func _on_pot_broken(at: Vector2) -> void:
	_drop_coin(at)


func _drop_coin(at: Vector2) -> void:
	var coin := COIN_SCENE.instantiate() as Coin
	coin.position = at
	add_child(coin)
```

**Why it works:** `connect()` takes a second value, *flags*, that changes
how the connection behaves. `CONNECT_ONE_SHOT` removes the connection
after its first call. The chest still emits `opened` every time its lid
goes up, but after the first time the room no longer hears it, so the
coins come out once. Without the flag, the room would undo the connection
itself, in `_on_chest_opened`:

<!-- snippet -->
```gdscript
if chest.opened.is_connected(_on_chest_opened):
	chest.opened.disconnect(_on_chest_opened)
```

Both work with the bare method, even though it was connected with
`bind(chest)`. `CONNECT_DEFERRED` makes the call wait until the end of the
frame. The pot breaks in `body_entered`, while physics is still reporting
touches, and adding an area, such as a coin, then makes Godot print
"Can't change this state while flushing queries". With the flag, the
room's `_on_pot_broken` runs after physics has finished, and the coin
goes in cleanly. The pot's own changes, switching off
its bump and its shape, wait for the same reason, through `set_deferred()`.
`_drop_coin.call_deferred(at)` inside `_on_pot_broken` would work too; the
flag puts the choice in one place, where the room connects the pot. The
pot frees itself 0.6 s after it breaks, the length of its crack: freed when
the shards end, it would cut the sound short. `get_tree().create_timer()`
makes a one-off timer, and its `timeout` is connected straight to the
pot's own `queue_free`; step 14 says more about these timers.

**Screenshot:** ![The store with Doorways > South selected: the Scene dock's Entries > South, Chest, Doorways > South and Pots rows are boxed, with Pot1 to Pot4 under Pots, the 2D view shows the whole store with its chest, three pots by the north wall, one in the bottom-left corner and the stairs, and the Inspector's To Room (levers) and To Entry (NorthWest) are boxed](../../docs/img/07/step-13.png)

**Checkpoint:** press **F5**, choose **New Game > Slot 1**, open the
hall's door and go up into the levers room. Pull all three levers and walk
up into the left archway: the screen fades, and you are in the store, at
the stairs in the bottom-left corner.

1. Walk up to the chest and press **E**: its lid lifts with a knock, and
   five coins land in a row in front of it.

   ![The adventurer beside the open chest in the store, five coins in a row below it](../../docs/img/07/step-13-game.png)
2. Press **E** again: the lid shuts. Press it once more: the lid lifts,
   but no more coins come out.
3. Walk into one of the pots: it shatters with a crack, and a coin lies
   where it stood. Walk on over the coin to take it.

   ![The adventurer beside the pot that has just broken: shards fly round a coin where the pot stood, two pots still whole beside it](../../docs/img/07/step-13-game-pot.png)
4. Walk down the stairs: you are back in the levers room, under the gate.
   The room is made new as you come in, so the levers are off and the gate
   is down again; the store, too, has its pots and an unopened chest each
   time you go up, until step 21 makes the dungeon remember.

**If it goes wrong:**

- *The Debugger lists "Can't change this state while flushing
  queries. Use call_deferred() or set_deferred() to change
  monitoring state instead." when a pot breaks.* The room connects
  `broken` without `CONNECT_DEFERRED`, so the coin is added while physics
  is still reporting the bump.
- *Each time the chest opens, five more coins come out.* The room connects
  `opened` without `CONNECT_ONE_SHOT`.
- *Pressing E by the chest does nothing.* `Reach`'s `used` isn't connected
  to the chest (item 1), or the store's chest still has **Hidden at
  Start** ticked: a hidden chest can't be used.

**Solution:** [solutions/step-13/](solutions/step-13/)

### Step 14: Await

**Goal:** write the chest's opening as one function that waits for its
lid with `await`, and let the coins hop out one by one, each after a short
timer.

**Nodes and settings:**

1. **One function instead of two.** Open `chest.tscn` and select
   `Sprite`. In the Signals dock, under `animation_finished()`, right-click
   `.. :: _on_sprite_animation_finished()` and choose **Disconnect**. Save.
   The chest's code waits for the signal itself from now on.

   ![The chest's scene with Sprite selected: the Scene dock's Sprite row is boxed, the SpriteFrames panel is open below the 2D view, and in the Signals dock animation_finished() is boxed, with no connection under it](../../docs/img/07/step-14.png)
2. **The code.** Replace `scripts/chest.gd` and `scripts/room.gd` with
   the code below, and save both.

**Code:** `scripts/chest.gd`, which now opens in one function:

```gdscript
# SPDX-License-Identifier: MIT
class_name Chest
extends StaticBody2D
## A chest. Using it lifts the lid, and using it again shuts it. It can wait
## hidden until its room shows it.

## Emitted each time the lid is all the way up.
signal opened

## Hidden, and not in the way, until appear() is called.
@export var hidden_at_start := false

## Whether the lid is up, or going up.
var is_open := false

## True while the lid is moving: using the chest then does nothing.
var _moving := false

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _shape: CollisionShape2D = $Shape
@onready var _poof: AnimatedSprite2D = $Poof
@onready var _sound: AudioStreamPlayer2D = $Sound
@onready var _lid: AudioStreamPlayer2D = $Lid


func _ready() -> void:
	# A signal can be connected to any method of any object, a built-in one
	# included: when the puff of dust has played, it hides itself.
	_poof.animation_finished.connect(_poof.hide)
	if hidden_at_start:
		hide()
		_shape.disabled = true


## Shows the chest in a puff of dust, with a jingle.
func appear() -> void:
	show()
	# This may run while physics is reporting a touch (the last coin's), when
	# a shape can't be switched on, so it is switched on just after.
	_shape.set_deferred(&"disabled", false)
	_poof.show()
	_poof.play(&"poof")
	_sound.play()


# Connected in the Signals dock: Reach's used. A coroutine: at the await it
# hands control back to the game, and it goes on from there when the lid has
# finished moving.
func _on_reach_used() -> void:
	# A chest still waiting to appear, or one whose lid is moving, can't be
	# used.
	if not visible or _moving:
		return
	_moving = true
	is_open = not is_open
	if is_open:
		_sprite.play(&"opening")
	else:
		_sprite.play_backwards(&"opening")
	_lid.play()
	await _sprite.animation_finished
	_sprite.play(&"open" if is_open else &"closed")
	_moving = false
	if is_open:
		opened.emit()
```

`scripts/room.gd`, which now lets the coins out one by one:

```gdscript
# SPDX-License-Identifier: MIT
class_name Room
extends Node2D
## A room of the dungeon: its tiles, the things in it, and the places where
## the adventurer comes in, the Marker2D nodes in Entries.

## Emitted when the adventurer steps into one of the room's doorways, with the
## room it leads to and the entry to come in by there.
signal exit_requested(room_name: String, entry: StringName)

## The coin a chest or a pot gives.
const COIN_SCENE := preload("res://scenes/coin.tscn")
## How many coins come out of a chest.
const CHEST_COINS := 5
## Seconds the lid stays up before the first coin, between coins, and for a
## coin's hop to the floor.
const POP_WAIT := 0.3
const POP_GAP := 0.12
const POP_TIME := 0.25

## Shown when the last coin in the room is taken: one of the room's own
## chests, picked in the Inspector, or nothing.
@export var coin_reward: Chest

## How many of the room's coins are still there.
var _coins_left := 0


func _ready() -> void:
	# The room connects every coin it holds to one function of its own: the
	# parent listens to its children.
	for coin: Coin in find_children("*", "Coin"):
		coin.collected.connect(_on_coin_collected)
		_coins_left += 1
	# Passing a signal up: each doorway's entered is connected straight to
	# the room's own exit_requested, which sends it on with the same values.
	for doorway: Doorway in find_children("*", "Doorway"):
		doorway.entered.connect(exit_requested.emit)
	# CONNECT_ONE_SHOT: the connection is removed after its first call. A
	# chest can be opened again and again; its coins come out the first time.
	for chest: Chest in find_children("*", "Chest"):
		chest.opened.connect(_on_chest_opened.bind(chest), CONNECT_ONE_SHOT)
	# CONNECT_DEFERRED: the call waits until the end of the frame. A pot
	# breaks while physics reports the bump, and adding an area, such as a
	# coin, before physics has finished makes Godot print an error.
	for pot: Pot in find_children("*", "Pot"):
		pot.broken.connect(_on_pot_broken, CONNECT_DEFERRED)


## Where the adventurer stands on coming in by `entry`, the name of one of
## the markers in Entries.
func entry_position(entry: StringName) -> Vector2:
	var marker := get_node_or_null(NodePath("Entries/" + entry)) as Marker2D
	if marker == null:
		push_warning("%s has no entry named %s" % [name, entry])
		return Vector2(160, 112)
	return marker.position


func _on_coin_collected(_value: int) -> void:
	_coins_left -= 1
	if _coins_left == 0 and coin_reward != null:
		# Calling down: the room knows its own chest and tells it what to do.
		coin_reward.appear()


# A coroutine: each await hands control back to the game until its signal
# comes. The timers are made with process_always false, so they wait while the
# game is paused too.
func _on_chest_opened(chest: Chest) -> void:
	await get_tree().create_timer(POP_WAIT, false).timeout
	# The coins hop out of the chest one by one to a row in front of it.
	for i in CHEST_COINS:
		var coin := _drop_coin(chest.position + Vector2(0, -8))
		var to := chest.position + Vector2(-24 + i * 12, 20)
		var hop := coin.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		hop.tween_property(coin, ^"position", to, POP_TIME)
		await get_tree().create_timer(POP_GAP, false).timeout


func _on_pot_broken(at: Vector2) -> void:
	_drop_coin(at)


func _drop_coin(at: Vector2) -> Coin:
	var coin := COIN_SCENE.instantiate() as Coin
	coin.position = at
	add_child(coin)
	return coin
```

**Why it works:** a function with `await` in it is a *coroutine*. At the
`await` it stops and hands control back to whatever called it, here the
Reach's `used` signal, and the game goes on drawing frames. When the
awaited signal comes, the function carries on from the next line, with its
variables as it left them. So the chest's opening reads from top to
bottom: lift the lid, wait for the animation, show it open, say so.
`_moving` turns away a second use while the lid is moving, which would
otherwise start a second run of the same function halfway through the
first. The room waits too: once before the first coin, and once after
each. `get_tree().create_timer()` makes a *SceneTreeTimer*, a one-off
timer that isn't a node, emits `timeout` and then frees itself. Its second
value, `process_always`, is `true` unless you say otherwise, so a plain
`create_timer(0.12)` keeps counting while the game is paused; with `false`
it pauses with the game. Each coin hops with its own Tween, made by
`coin.create_tween()`, so it belongs to the coin and stops if the coin is
taken in mid-air.

**What `await` gives back:** the values the signal was emitted with.

<!-- snippet -->
```gdscript
await chest.opened                         # no values: null
var on: bool = await lever.toggled         # one value: that value
var values: Array = await doorway.entered  # two values: an Array, such as ["store", &"South"]
```

**When the node goes away mid-wait:** if you walk out of the store while
the coins are coming out, the Dungeon frees the room while its
`_on_chest_opened` is still waiting for a timer. Godot drops a waiting
function together with its node: when the timer runs out, nothing
happens, and no error is shown. A function waiting for a signal of another
node that is freed waits forever, just as silently. A node that is only
taken out of the tree with `remove_child()`, and not freed, is different:
its waiting functions do go on, outside the game, where `is_inside_tree()`
returns `false`. The tests at the end of the lesson leave the store in the
middle of the coins.

**Screenshot:** ![The adventurer beside the open chest in the store: two coins have hopped to the floor in front of it and a third is coming out of the chest](../../docs/img/07/step-14-game.png)

**Checkpoint:** press **F5**, choose **New Game > Slot 1**, and go up to
the store through the hall's door and the levers room's gate.

1. Open the chest, and press **Escape** as the first coin comes out: the
   pause menu opens, and no more coins come out behind it.
2. Choose **Resume**: the other coins hop out one at a time and land in a
   row in front of the chest.
3. Shut the chest and open it again: the lid goes up and down as before,
   and no more coins come out.

**If it goes wrong:**

- *Coins keep coming out behind the pause menu.* A timer was made with
  `create_timer(0.12)`: add `false` as its second value.
- *All five coins come out at once.* The `await` at the end of the loop is
  missing, or isn't inside the `for`: check its indentation.
- *The chest opens once and then never moves again.* `_moving` is never
  set back to `false`: the line after the `await` that does it is missing.

**Solution:** [solutions/step-14/](solutions/step-14/)

### Step 15: Slimes, a sword, and a room cleared

**Goal:** give the adventurer a sword and the den four slimes that hop on
their own timers; each slime emits `died`, the room counts them and emits
one `cleared`, and the den's door, torches and a jingle listen to that.

**Nodes and settings:**

1. **Two more layers.** Open **Project > Project Settings**. On the
   **General** tab, pick **Layer Names > 2D Physics** in the list on the
   left, and name **Layer 3** `slimes` and **Layer 4** `hurtboxes`. Close
   the window.

   ![Project Settings on the General tab, Layer Names > 2D Physics: Layer 1 to Layer 4 read walls, adventurer, slimes and hurtboxes, each boxed](../../docs/img/07/step-15-layers.png)
2. **The scripts first.** The scenes below connect to signals these
   scripts declare, so write them before building the scenes. In the
   FileSystem dock, right-click `scripts`, choose **Create New >
   Script...**, and make three, each with **Template** **Object: Empty**:
   `res://scripts/hurtbox.gd` inheriting `Area2D`,
   `res://scripts/slime.gd` inheriting `CharacterBody2D`, and
   `res://scripts/torch.gd` inheriting `AnimatedSprite2D`. Fill them with
   the code below, replace `scripts/adventurer.gd` and `scripts/room.gd`
   with theirs, and save all five. The adventurer's code now looks for a
   `SwingBox` and a `SwingSound`, which item 3 adds: run the game only
   after that.
3. **The sword.** Open `adventurer.tscn` and add these children of
   `Adventurer`:

   | Node | Type | Settings |
   | --- | --- | --- |
   | `SwingBox` | Area2D | untick every **Layer** box, **Mask** 4 only (`hurtboxes`), **Monitoring** off |
   | `Shape`, a child of `SwingBox` | CollisionShape2D | a new **CircleShape2D** with **Radius** 10 |
   | `SwingSound` | AudioStreamPlayer2D | **Stream** `sfx_swing.wav`, **Bus** `SFX` |

   Select `SwingBox`; in the Signals dock, under **Area2D**, double-click
   `area_entered(area: Area2D)` and click **Connect**. Save.

   ![The adventurer's scene with SwingBox selected: the Scene dock's SwingBox and SwingSound rows are boxed, the 2D view shows the round swing shape at the adventurer's feet, and in the Signals dock area_entered is unfolded with ".. :: _on_swing_box_area_entered()" under it, both boxed](../../docs/img/07/step-15-adventurer.png)
4. **The slime's scene.** Choose **Scene > New Scene**, click **Other
   Node**, pick **CharacterBody2D** and rename it `Slime`. Set **Motion
   Mode** to **Floating**, as the adventurer's is. Under **Collision**, set
   **Layer** to 3 only (`slimes`) and leave **Mask** on 1 (`walls`). Drag
   `scripts/slime.gd` from the FileSystem dock onto `Slime`, save the
   scene as `res://scenes/slime.tscn`, and add these children of `Slime`:

   | Node | Type | Settings |
   | --- | --- | --- |
   | `Shadow` | Sprite2D | **Texture** `dungeon_shadows.png`, **Hframes** 4, **Frame** 2 (the slime's), **Position** (0, −1) |
   | `Sprite` | AnimatedSprite2D | **Sprite Frames** `dungeon_slime.tres`, **Animation** `idle`, **Offset** (0, −12); in the SpriteFrames panel, click **Autoplay on Load** with `idle` picked |
   | `Shape` | CollisionShape2D | a new **RectangleShape2D** with **Size** (14, 6), **Position** (0, −3) |
   | `Hurtbox` | Area2D | **Layer** 4 only (`hurtboxes`), untick every **Mask** box; drag `scripts/hurtbox.gd` onto it |
   | `Shape`, a child of `Hurtbox` | CollisionShape2D | a new **CircleShape2D** with **Radius** 8, **Position** (0, −7): the jelly |
   | `HopTimer` | Timer | **Wait Time** 1.2, **Autostart** on |
   | `HopSound`, `HitSound`, `PopSound` | AudioStreamPlayer2D | **Stream** `sfx_slime_hop.wav`, `sfx_slime_hit.wav` and `sfx_slime_pop.wav`, **Bus** `SFX` |

   Then connect three signals in the Signals dock, each to `Slime` with
   the name the dialog suggests: `HopTimer`'s `timeout()`, `Hurtbox`'s
   `hit(damage: int)` (listed first, under **Hurtbox**), and `Sprite`'s
   `animation_finished()`. Save.

   ![The slime's scene with HopTimer selected: the Scene dock's Shadow, Sprite, Shape, Hurtbox, HopTimer, HopSound, HitSound and PopSound rows are boxed, the 2D view shows the blue slime inside its round hurtbox, and in the Signals dock timeout() is unfolded with ".. :: _on_hop_timer_timeout()" under it, both boxed](../../docs/img/07/step-15-slime.png)
5. **The torch's scene.** Choose **Scene > New Scene**, click **Other
   Node**, pick **AnimatedSprite2D** and rename it `Torch`. Set its
   **Sprite Frames** to `torch.tres`, **Animation** `unlit` and **Offset**
   (0, −16), as the door's sprite, so its origin is at the foot of the
   wall. Drag `scripts/torch.gd` onto it and save it as
   `res://scenes/torch.tscn`.
6. **The den, from a copy of the hall.** In the FileSystem dock,
   right-click `scenes/rooms/hall.tscn`, choose **Duplicate...**, name the
   copy `den.tscn`, and open it. Then:
   - Rename the root `Den`. Delete `Coins`, `Chest` and `Switch`, and
     click the reset arrow beside `Den`'s **Coin Reward**. Keep `Door`.
   - In `Entries`, delete `North`, rename `Start` to `West`, and set its
     **Position** to (24, 128).
   - In `Doorways`, rename `North` to `West`, and set its **Position** to
     (8, 128), its **Rotation** to 90 (under **Transform**), so it stands
     across the gap in the west wall, its **To Room** to `store` and its
     **To Entry** to `East`.
   - Add a **Node2D** child of `Den` named `Slimes`, tick its **Y Sort
     Enabled**, and drag `scenes/slime.tscn` onto it four times:

     | Slime | Position |
     | --- | --- |
     | `Slime1` | (96, 96) |
     | `Slime2` | (232, 96) |
     | `Slime3` | (112, 168) |
     | `Slime4` | (224, 168) |
   - Drag `scenes/torch.tscn` onto `Den` twice: `Torch1` at (128, 48) and
     `Torch2` at (192, 48), either side of the door.
   - Add an **AudioStreamPlayer** child of `Den` named `ClearSound`:
     **Stream** `sfx_clear.wav`, **Bus** `SFX`.
7. **Repaint the copy.** The den's west wall has a gap two tiles high, the
   way in from the store. Paint these cells, boxed in yellow below:

   ![The den with a cell grid, columns 0 to 19 and rows 0 to 13: a gap in the west wall at rows 7 and 8, with wall corners at rows 6 and 9 and floor in the gap and beside it; every cell to change is boxed in yellow, and the four slimes, the door and the two torches are in place](../../docs/img/07/step-15-game-map.png)

   | Layer | Tile in the sheet | Cells (column, row) |
   | --- | --- | --- |
   | Walls | wall top, bottom right corner (2, 2) | (0, 6) |
   | Walls | none: right-click to erase | (0, 7), (0, 8) |
   | Walls | wall top, top right corner (2, 0) | (0, 9) |
   | Floor | floor (1, 0) | (0, 7), (1, 7), (0, 8), (1, 8) |

8. **One signal, four listeners.** Select `Den`. In the Signals dock, the
   room's own signals are listed first, under **Room**. Double-click
   `cleared()`, pick `Door` in the list, type `open` in **Receiver
   Method**, and click **Connect**. Do it three more times: `Torch1` with
   `light`, `Torch2` with `light`, and `ClearSound` with `play`.
   `ClearSound` has no script, so it is greyed in the list, but you can
   still pick it: a signal can call any node's built-in functions too.
   Save.

   ![The Connect a Signal dialog for cleared(): ClearSound is picked in the list of nodes, greyed as it has no script, and Receiver Method reads play; both are boxed](../../docs/img/07/step-15-connect.png)
9. **A way east from the store.** Open `store.tscn` and paint these cells,
   boxed in yellow below:

   ![The store with a cell grid: a gap in the east wall at rows 7 and 8, with wall corners at rows 6 and 9; the four cells to change are boxed in yellow](../../docs/img/07/step-15-game-store-map.png)

   | Layer | Tile in the sheet | Cells (column, row) |
   | --- | --- | --- |
   | Walls | wall top, bottom left corner (0, 2) | (19, 6) |
   | Walls | none: right-click to erase | (19, 7), (19, 8) |
   | Walls | wall top, top left corner (0, 0) | (19, 9) |
   | Floor | floor (1, 0) | (19, 7), (19, 8) |

   Add a **Marker2D** child of `Entries` named `East` at (296, 128). Drag
   `scenes/doorway.tscn` onto `Doorways`, rename it `East`, and set its
   **Position** to (312, 128), **Rotation** 90, **To Room** `den` and **To
   Entry** `West`. Save.

**Code:** `scripts/hurtbox.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hurtbox
extends Area2D
## The part of something that a sword can hit. It only reports the hit: what
## a hit does is up to its owner, which connects to the signal.

## Emitted when something hits this hurtbox.
signal hit(damage: int)


## Called by whatever hits this hurtbox, such as the adventurer's sword.
func take_hit(damage: int) -> void:
	hit.emit(damage)
```

`scripts/slime.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Slime
extends CharacterBody2D
## A slime. It hops about on its own timer, flinches when hit, and pops when
## it has taken enough hits.

## Emitted once, as the slime pops.
signal died

## How fast a hop moves, in pixels a second, and for how long.
const HOP_SPEED := 45.0
const HOP_TIME := 0.3
## Seconds from popping to being freed: the splat lasts a moment longer than
## the picture.
const POP_TIME := 0.45

## Hits it takes to pop.
@export var health := 2

# Seconds of the current hop left.
var _hop_left := 0.0

@onready var _shadow: Sprite2D = $Shadow
@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _shape: CollisionShape2D = $Shape
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _hop_timer: Timer = $HopTimer
@onready var _hop_sound: AudioStreamPlayer2D = $HopSound
@onready var _hit_sound: AudioStreamPlayer2D = $HitSound
@onready var _pop_sound: AudioStreamPlayer2D = $PopSound


func _physics_process(delta: float) -> void:
	if _hop_left > 0.0:
		_hop_left -= delta
		move_and_slide()


# Connected in the Signals dock: HopTimer's timeout. Each hop goes a new way,
# and each slime waits a little more or less before the next one, so they
# don't all hop together.
func _on_hop_timer_timeout() -> void:
	velocity = Vector2.from_angle(randf() * TAU) * HOP_SPEED
	_hop_left = HOP_TIME
	_sprite.play(&"hop")
	_hop_sound.play()
	_hop_timer.start(randf_range(0.8, 1.6))


# Connected in the Signals dock: Hurtbox's hit.
func _on_hurtbox_hit(damage: int) -> void:
	_hop_left = 0.0
	health -= damage
	if health > 0:
		_sprite.play(&"hurt")
		_hit_sound.play()
	else:
		_pop()


# Connected in the Signals dock: the Sprite's animation_finished. A hop or a
# flinch ends back at idle; the pop stays on its last drops.
func _on_sprite_animation_finished() -> void:
	if _sprite.animation != &"pop":
		_sprite.play(&"idle")


func _pop() -> void:
	_hop_timer.stop()
	# The hit arrives while physics reports the sword's touch, so the shape
	# and the hurtbox are switched off just after.
	_shape.set_deferred(&"disabled", true)
	_hurtbox.set_deferred(&"monitorable", false)
	_shadow.hide()
	_sprite.play(&"pop")
	_pop_sound.play()
	died.emit()
	await get_tree().create_timer(POP_TIME, false).timeout
	queue_free()
```

`scripts/torch.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Torch
extends AnimatedSprite2D
## A torch on a wall. It burns once it is lit.


## Lights the torch.
func light() -> void:
	play(&"lit")
```

`scripts/adventurer.gd`, which now swings the sword:

```gdscript
# SPDX-License-Identifier: MIT
class_name Adventurer
extends CharacterBody2D
## The player's adventurer, seen from above. They walk in any direction,
## face the way they last walked, in one of four facings, and swing their
## sword that way.

## Walking speed, in pixels a second.
const SPEED := 70.0
## How far the sword's reach is from the middle of the adventurer, in pixels,
## and how much a hit takes.
const SWING_REACH := 12.0
const SWING_DAMAGE := 1
## Each facing as a direction.
const AIM: Dictionary[String, Vector2] = {
	"down": Vector2.DOWN, "up": Vector2.UP, "right": Vector2.RIGHT, "left": Vector2.LEFT,
}

## Which way they face: "down", "up", "right" or "left", as the animations
## are named.
var facing := "down"

# True while the sword is swinging: the adventurer stands still.
var _swinging := false

@onready var _layers: Array[AnimatedSprite2D] = [$Doll/Body, $Doll/Tunic, $Doll/Hair, $Doll/Sword]
@onready var _swing_box: Area2D = $SwingBox
@onready var _swing_sound: AudioStreamPlayer2D = $SwingSound


func _physics_process(_delta: float) -> void:
	if _swinging:
		return
	if Input.is_action_just_pressed(&"attack"):
		_swing()
		return
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = direction * SPEED
	move_and_slide()
	if direction != Vector2.ZERO:
		facing = _facing_for(direction)
		_play("walk_" + facing)
	else:
		_play("idle_" + facing)


# A coroutine, as the chest's opening is: the sword's reach goes in front of
# the adventurer and watches for hurtboxes until the swing has played.
func _swing() -> void:
	_swinging = true
	_swing_box.position = Vector2(0, -6) + AIM[facing] * SWING_REACH
	_swing_box.monitoring = true
	_play("attack_" + facing)
	_swing_sound.play()
	await _layers[0].animation_finished
	_swing_box.monitoring = false
	_swinging = false


# Connected in the Signals dock: SwingBox's area_entered. The sword hits
# whatever hurtbox it touches; what the hit does is up to the hurtbox's owner.
func _on_swing_box_area_entered(area: Area2D) -> void:
	if area is Hurtbox:
		(area as Hurtbox).take_hit(SWING_DAMAGE)


# The facing nearest a direction. Across wins a tie, so a diagonal faces the
# side.
func _facing_for(direction: Vector2) -> String:
	if absf(direction.x) >= absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"


# Plays one animation on every layer. Each starts it on the same frame, so the
# four pictures stay together.
func _play(animation: String) -> void:
	for layer in _layers:
		layer.play(animation)
```

`scripts/room.gd`, which now counts its slimes:

```gdscript
# SPDX-License-Identifier: MIT
class_name Room
extends Node2D
## A room of the dungeon: its tiles, the things in it, and the places where
## the adventurer comes in, the Marker2D nodes in Entries.

## Emitted when the adventurer steps into one of the room's doorways, with the
## room it leads to and the entry to come in by there.
signal exit_requested(room_name: String, entry: StringName)

## Emitted once, when the last slime in the room has died.
signal cleared

## The coin a chest or a pot gives.
const COIN_SCENE := preload("res://scenes/coin.tscn")
## How many coins come out of a chest.
const CHEST_COINS := 5
## Seconds the lid stays up before the first coin, between coins, and for a
## coin's hop to the floor.
const POP_WAIT := 0.3
const POP_GAP := 0.12
const POP_TIME := 0.25

## Shown when the last coin in the room is taken: one of the room's own
## chests, picked in the Inspector, or nothing.
@export var coin_reward: Chest

## How many of the room's coins are still there.
var _coins_left := 0
## How many of the room's slimes are still alive.
var _slimes_left := 0


func _ready() -> void:
	# The room connects every coin it holds to one function of its own: the
	# parent listens to its children.
	for coin: Coin in find_children("*", "Coin"):
		coin.collected.connect(_on_coin_collected)
		_coins_left += 1
	# Passing a signal up: each doorway's entered is connected straight to
	# the room's own exit_requested, which sends it on with the same values.
	for doorway: Doorway in find_children("*", "Doorway"):
		doorway.entered.connect(exit_requested.emit)
	# CONNECT_ONE_SHOT: the connection is removed after its first call. A
	# chest can be opened again and again; its coins come out the first time.
	for chest: Chest in find_children("*", "Chest"):
		chest.opened.connect(_on_chest_opened.bind(chest), CONNECT_ONE_SHOT)
	# CONNECT_DEFERRED: the call waits until the end of the frame. A pot
	# breaks while physics reports the bump, and adding an area, such as a
	# coin, before physics has finished makes Godot print an error.
	for pot: Pot in find_children("*", "Pot"):
		pot.broken.connect(_on_pot_broken, CONNECT_DEFERRED)
	# Many signals into one: every slime's died goes to the same function,
	# which counts them down and emits one cleared for the room.
	for slime: Slime in find_children("*", "Slime"):
		slime.died.connect(_on_slime_died)
		_slimes_left += 1


## Where the adventurer stands on coming in by `entry`, the name of one of
## the markers in Entries.
func entry_position(entry: StringName) -> Vector2:
	var marker := get_node_or_null(NodePath("Entries/" + entry)) as Marker2D
	if marker == null:
		push_warning("%s has no entry named %s" % [name, entry])
		return Vector2(160, 112)
	return marker.position


func _on_coin_collected(_value: int) -> void:
	_coins_left -= 1
	if _coins_left == 0 and coin_reward != null:
		# Calling down: the room knows its own chest and tells it what to do.
		coin_reward.appear()


func _on_slime_died() -> void:
	_slimes_left -= 1
	if _slimes_left == 0:
		cleared.emit()


# A coroutine: each await hands control back to the game until its signal
# comes. The timers are made with process_always false, so they wait while the
# game is paused too.
func _on_chest_opened(chest: Chest) -> void:
	await get_tree().create_timer(POP_WAIT, false).timeout
	# The coins hop out of the chest one by one to a row in front of it.
	for i in CHEST_COINS:
		var coin := _drop_coin(chest.position + Vector2(0, -8))
		var to := chest.position + Vector2(-24 + i * 12, 20)
		var hop := coin.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		hop.tween_property(coin, ^"position", to, POP_TIME)
		await get_tree().create_timer(POP_GAP, false).timeout


func _on_pot_broken(at: Vector2) -> void:
	_drop_coin(at)


func _drop_coin(at: Vector2) -> Coin:
	var coin := COIN_SCENE.instantiate() as Coin
	coin.position = at
	add_child(coin)
	return coin
```

**Why it works:** many signals come into one function and one goes out.
Four slimes each emit `died`; the room connects every one to
`_on_slime_died`, counts down, and emits its own `cleared` once, when the
count reaches nought. Whatever cares about the room being cleared listens
to the room, not to four slimes: the door, the two torches and the jingle
are connected in the den's scene, so `room.gd` never names a door or a
torch, and a room without slimes simply never emits `cleared`. The sword
is game 03's hitbox: `SwingBox`'s mask holds only the `hurtboxes` layer,
so `area_entered` only ever brings a hurtbox, and the sword tells it
`take_hit()`. The hurtbox only passes the hit on, as its own `hit` signal;
what a hit does is up to whoever owns the hurtbox, here a slime. The swing
is a coroutine, as the chest's opening was: `SwingBox` watches while the
attack animation plays, and a hurtbox already within reach when it starts
watching counts as entering. Each slime's hops come from its HopTimer's
`timeout`, and each picks its next wait at random, so four slimes don't
hop together.

**Screenshot:** ![The den with Den selected: the Scene dock's Door, Doorways > West, Slimes, Torch1, Torch2 and ClearSound rows are boxed, the 2D view shows the whole den with its four slimes, the door between two torches and the gap in the west wall, and in the Signals dock, under Room, cleared() is unfolded with Door :: open(), Torch1 :: light(), Torch2 :: light() and ClearSound :: play() under it, all boxed](../../docs/img/07/step-15.png)

**Checkpoint:** press **F5**, choose **New Game > Slot 1**, and go up to
the store as before.

1. Walk out through the gap in the store's east wall: you are in the den,
   with four slimes hopping about and two unlit torches beside a shut
   door.
2. Face a slime and press **J** (or **Space**, or the left face button):
   the sword swings with a swish, and the slime squashes flat with a
   wobble. Swing at a slime behind you: nothing happens. Hit the first
   one again: it bursts.

   ![The adventurer swinging their sword down at a slime, which is squashed flat beneath them; the den's door is shut and its torches unlit](../../docs/img/07/step-15-game.png)
3. Burst the other three. As the last one goes, a jingle plays, both
   torches light, and the door opens. There is only a dark alcove behind it
   until step 19.

   ![The den with every slime gone: both torches burn and the door is open on a dark arch, the adventurer below it](../../docs/img/07/step-15-game-cleared.png)

**If it goes wrong:**

- *The sword swings but never hits.* `SwingBox`'s **Mask** isn't 4, the
  slime's `Hurtbox` isn't on **Layer** 4, or `SwingBox`'s `area_entered`
  isn't connected (item 3).
- *The door opens and the torches light at the first slime.* `room.gd`
  emits `cleared` for every `died`: it must wait until `_slimes_left`
  reaches 0.
- *One torch stays dark.* `cleared` is connected to only one of them
  (item 8): the Signals dock should list four connections under it.

**Solution:** [solutions/step-15/](solutions/step-15/)

### Step 16: Health and hearts

**Goal:** let spikes and slimes hurt the adventurer, who says so with
`health_changed` and `died`; the dungeon, which holds the adventurer, the
HUD and the end screen, connects them, so the hearts empty and the last
one lost ends the run.

**Nodes and settings:**

1. **A layer for the adventurer's hurtbox.** Open **Project > Project
   Settings**, pick **Layer Names > 2D Physics** on the **General** tab,
   and name **Layer 5** `adventurer_hurtbox`. The slimes' hurtboxes stay on
   layer 4: the sword looks there, and must never find the adventurer.

   ![Project Settings on the General tab, Layer Names > 2D Physics: Layer 1 to Layer 5 read walls, adventurer, slimes, hurtboxes and adventurer_hurtbox; Layer 5 is boxed](../../docs/img/07/step-16-layers.png)
2. **The scripts first.** In the FileSystem dock, right-click `scripts`,
   choose **Create New > Script...**, and make two, each with **Template**
   **Object: Empty**: `res://scripts/spikes.gd` inheriting `Area2D`, and
   `res://scripts/hud.gd` inheriting `CanvasLayer`. Fill them with the code
   below, replace `scripts/adventurer.gd`, `scripts/slime.gd` and
   `scripts/dungeon.gd` with theirs, and save all five. The new code looks
   for nodes items 3 to 7 add: run the game only after item 7.
3. **The adventurer's hurtbox.** Open `adventurer.tscn` and add these
   children of `Adventurer`:

   | Node | Type | Settings |
   | --- | --- | --- |
   | `Hurtbox` | Area2D | **Layer** 5 only (`adventurer_hurtbox`), untick every **Mask** box; drag `scripts/hurtbox.gd` onto it |
   | `Shape`, a child of `Hurtbox` | CollisionShape2D | a new **RectangleShape2D** with **Size** (10, 8), **Position** (0, −4): the feet and shins |
   | `HurtSound` | AudioStreamPlayer2D | **Stream** `sfx_hurt.wav`, **Bus** `SFX` |

   Select `Hurtbox`. In the Signals dock its own signal is listed first,
   under **Hurtbox**: double-click `hit(damage: int)`, keep `Adventurer`
   and the suggested `_on_hurtbox_hit`, and click **Connect**. Save.

   ![The adventurer's scene with Hurtbox selected: the Scene dock's Hurtbox and HurtSound rows are boxed, and in the Signals dock, under Hurtbox, hit(damage: int) is unfolded with ".. :: _on_hurtbox_hit()" under it, both boxed](../../docs/img/07/step-16-adventurer.png)
4. **The slime's bite.** Open `slime.tscn` and add an **Area2D** child of
   `Slime` named `Bite`: untick every **Layer** box and set **Mask** to 5
   only. Give it a **CollisionShape2D** child named `Shape` with a new
   **CircleShape2D**, **Radius** 6, **Position** (0, −4): a little smaller
   than the slime's hurtbox, so the sword reaches a slime before it
   reaches you. Select `Bite`, double-click `area_entered(area: Area2D)` in
   the Signals dock, keep `Slime` and `_on_bite_area_entered`, and click
   **Connect**. Save.

   ![The slime's scene with Bite selected: its Scene dock row is boxed, the 2D view shows the small round bite inside the slime, and in the Signals dock area_entered is unfolded with ".. :: _on_bite_area_entered()" under it, both boxed](../../docs/img/07/step-16-slime.png)
5. **The spikes' scene.** Choose **Scene > New Scene**, click **Other
   Node**, pick **Area2D** and rename it `Spikes`. Under **Collision**,
   untick every **Layer** box and set **Mask** to 5 only; untick
   **Monitoring**, as the spikes start down. Drag `scripts/spikes.gd` onto
   it, save the scene as `res://scenes/spikes.tscn`, and add these children
   of `Spikes`:

   | Node | Type | Settings |
   | --- | --- | --- |
   | `Sprite` | AnimatedSprite2D | **Sprite Frames** `spikes.tres`, **Animation** `down`; in the SpriteFrames panel, click **Autoplay on Load** with `down` picked |
   | `Shape` | CollisionShape2D | a new **RectangleShape2D** with **Size** (12, 12) |
   | `Cycle` | Timer | **One Shot** on, **Autostart** off: `_ready()` starts it |
   | `Sound` | AudioStreamPlayer2D | **Stream** `sfx_spikes.wav`, **Bus** `SFX` |

   Select `Spikes` and connect its own `area_entered(area: Area2D)` to
   itself: for a node's own signal the dialog suggests `_on_area_entered`.
   Then select `Cycle` and connect its `timeout()` to `Spikes`, which
   suggests `_on_cycle_timeout`. Save.

   ![The spikes' scene with Spikes selected: the Scene dock's Sprite, Shape, Cycle and Sound rows are boxed, the 2D view shows the spike plate inside its square shape, and in the Signals dock area_entered is unfolded with ". :: _on_area_entered()" under it, both boxed](../../docs/img/07/step-16-spikes.png)

   ![The same scene with Cycle selected: its row is boxed, and in the Signals dock, under Timer, timeout() is unfolded with ".. :: _on_cycle_timeout()" under it, both boxed](../../docs/img/07/step-16-cycle.png)
6. **Three heart pictures.** Open `hud.tscn` and drag `scripts/hud.gd`
   onto `HUD`. The Inspector shows the script's three new properties.
   Click **Full Heart**'s empty slot, choose **New AtlasTexture**, and
   click the new texture to open it: drag `assets/ui/hud_icons.png` onto
   its **Atlas**, and set its **Region** to x 0, y 0, w 16, h 16. Do the
   same for **Half Heart**, Region x 16, y 0, w 16, h 16, and **Empty
   Heart**, Region x 32, y 0, w 16, h 16. Save.

   ![The HUD's scene with HUD selected: in the Inspector, under Hud, Full Heart, Half Heart and Empty Heart each show their picture, a whole, a half and an empty heart, all three boxed](../../docs/img/07/step-16-hud.png)
7. **A jingle for the end.** Open `dungeon.tscn` and add an
   **AudioStreamPlayer** child of `Dungeon` named `LoseSound`: **Stream**
   `sfx_lose.wav`, **Bus** `SFX`, and under **Node > Process**, **Mode**
   **Always**. The end screen pauses the game a second after the jingle
   starts, and a player that pauses with the game would stop it there.
   Save.

   ![The dungeon's scene with LoseSound selected: its Scene dock row is boxed, and in the Inspector its Stream (sfx_lose), Bus (SFX) and Process Mode (Always) are boxed](../../docs/img/07/step-16-dungeon.png)
8. **Spikes in the store.** Open `store.tscn`, add a **Node2D** child of
   `Store` named `Traps`, and leave its **Y Sort Enabled** off. Drag
   `scenes/spikes.tscn` onto `Traps` four times:

   | Spikes | Position |
   | --- | --- |
   | `Spikes1` | (264, 104) |
   | `Spikes2` | (264, 120) |
   | `Spikes3` | (264, 136) |
   | `Spikes4` | (264, 152) |

   `Store` sorts its children by their y, so a pot further down the room
   is drawn over one further up. Spikes are part of the floor, and must be
   drawn under the adventurer wherever they stand. `Traps` sits at y 0 and
   doesn't sort its own children, so all four are drawn with it, under
   everyone. Save.

**Code:** `scripts/spikes.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Spikes
extends Area2D
## Floor spikes. Over and over they lie down, shake in warning, stand up and
## lie down again. While up they hit any hurtbox on them.

## Seconds down, warning and up. Up lasts longer than the adventurer's
## SAFE_TIME, so standing on them costs a second half heart.
@export var down_time := 1.2
@export var warning_time := 0.6
@export var up_time := 1.5
## What they take, in half hearts.
@export var damage := 1

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _cycle: Timer = $Cycle
@onready var _sound: AudioStreamPlayer2D = $Sound


func _ready() -> void:
	_cycle.start(down_time)


# Connected in the Signals dock: Cycle's timeout. Each time it runs out the
# spikes go on to the next picture, and the timer starts again for that one.
func _on_cycle_timeout() -> void:
	match _sprite.animation:
		&"down":
			_sprite.play(&"warning")
			_cycle.start(warning_time)
		&"warning":
			_sprite.play(&"up")
			_sound.play()
			# Monitoring on: a hurtbox already standing here counts as one
			# coming in, so stepping on them early doesn't help.
			monitoring = true
			_cycle.start(up_time)
		_:
			_sprite.play(&"down")
			monitoring = false
			_cycle.start(down_time)


# Connected in the Signals dock: the spikes' own area_entered.
func _on_area_entered(area: Area2D) -> void:
	if area is Hurtbox:
		(area as Hurtbox).take_hit(damage)
```

`scripts/hud.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The strip along the top of the screen: the adventurer's hearts and the
## coins they carry. It shows what it is told and listens to no one itself.

## The three pictures a heart can show.
@export var full_heart: Texture2D
@export var half_heart: Texture2D
@export var empty_heart: Texture2D

@onready var _hearts: HBoxContainer = $Bar/Hearts


## Shows health in half hearts: 5 is two whole hearts and a half. A heart
## holds two halves, so it shows only while most reaches it.
func show_health(health: int, most: int) -> void:
	for i in _hearts.get_child_count():
		var heart := _hearts.get_child(i) as TextureRect
		# What is left for this heart once the hearts before it are full.
		var left := health - i * 2
		if left >= 2:
			heart.texture = full_heart
		elif left == 1:
			heart.texture = half_heart
		else:
			heart.texture = empty_heart
		heart.visible = i * 2 < most
```

`scripts/adventurer.gd`, which now takes hits:

```gdscript
# SPDX-License-Identifier: MIT
class_name Adventurer
extends CharacterBody2D
## The player's adventurer, seen from above. They walk in any direction,
## face the way they last walked, in one of four facings, and swing their
## sword that way. A hit on their hurtbox costs health, and for a moment
## after it nothing can hurt them.

## Emitted whenever their health changes, with the health and the most it can
## be, both in half hearts.
signal health_changed(health: int, most: int)
## Emitted once, when their health reaches zero.
signal died

## Walking speed, in pixels a second.
const SPEED := 70.0
## How far the sword's reach is from the middle of the adventurer, in pixels,
## and how much a hit takes.
const SWING_REACH := 12.0
const SWING_DAMAGE := 1
## Each facing as a direction.
const AIM: Dictionary[String, Vector2] = {
	"down": Vector2.DOWN, "up": Vector2.UP, "right": Vector2.RIGHT, "left": Vector2.LEFT,
}
## Seconds after a hit during which nothing can hurt them, and how many times
## they blink in it.
const SAFE_TIME := 1.0
const BLINKS := 5

## Which way they face: "down", "up", "right" or "left", as the animations
## are named.
var facing := "down"

# True while the sword is swinging: the adventurer stands still.
var _swinging := false
# True while the hurt plays: they stand still too.
var _hurting := false
# True from a hit until they stop blinking, and for good once they fall.
var _safe := false

@onready var _doll: Node2D = $Doll
@onready var _layers: Array[AnimatedSprite2D] = [$Doll/Body, $Doll/Tunic, $Doll/Hair, $Doll/Sword]
@onready var _swing_box: Area2D = $SwingBox
@onready var _swing_sound: AudioStreamPlayer2D = $SwingSound
@onready var _hurt_shape: CollisionShape2D = $Hurtbox/Shape
@onready var _hurt_sound: AudioStreamPlayer2D = $HurtSound


func _physics_process(_delta: float) -> void:
	if _swinging or _hurting:
		return
	if Input.is_action_just_pressed(&"attack"):
		_swing()
		return
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = direction * SPEED
	move_and_slide()
	if direction != Vector2.ZERO:
		facing = _facing_for(direction)
		_play("walk_" + facing)
	else:
		_play("idle_" + facing)


# A coroutine, as the chest's opening is: the sword's reach goes in front of
# the adventurer and watches for hurtboxes until the swing has played.
func _swing() -> void:
	_swinging = true
	_swing_box.position = Vector2(0, -6) + AIM[facing] * SWING_REACH
	_swing_box.monitoring = true
	_play("attack_" + facing)
	_swing_sound.play()
	await _layers[0].animation_finished
	_swing_box.monitoring = false
	_swinging = false


# Connected in the Signals dock: SwingBox's area_entered. The sword hits
# whatever hurtbox it touches; what the hit does is up to the hurtbox's owner.
func _on_swing_box_area_entered(area: Area2D) -> void:
	if area is Hurtbox:
		(area as Hurtbox).take_hit(SWING_DAMAGE)


# Connected in the Signals dock: Hurtbox's hit. The adventurer never learns
# what hit them, only how hard; and they never tell the hearts. They say what
# happened, and whoever listens shows it. The health lives in Game, so a save
# keeps it.
func _on_hurtbox_hit(damage: int) -> void:
	# Two things can hit in the same physics frame: the first one counts.
	if _safe:
		return
	_safe = true
	Game.set_health(Game.health() - damage)
	health_changed.emit(Game.health(), Game.MOST_HEALTH)
	_hurt_sound.play()
	_play("hurt_" + facing)
	if Game.health() == 0:
		# Out of hearts: they stay down, and stay safe.
		set_physics_process(false)
		died.emit()
		return
	_recover()


# Stands still while the hurt plays, then blinks until SAFE_TIME is up. The
# hurtbox's shape is off meanwhile: switched back on, it counts as coming in
# to every area still touching it, so spikes that are still up hit again.
func _recover() -> void:
	_hurting = true
	# Deferred: the hit came while physics was reporting a touch.
	_hurt_shape.set_deferred(&"disabled", true)
	var blink := create_tween().set_loops(BLINKS)
	blink.tween_property(_doll, ^"modulate:a", 0.25, SAFE_TIME / BLINKS / 2.0)
	blink.tween_property(_doll, ^"modulate:a", 1.0, SAFE_TIME / BLINKS / 2.0)
	await _layers[0].animation_finished
	_hurting = false
	await blink.finished
	_safe = false
	_hurt_shape.set_deferred(&"disabled", false)


# The facing nearest a direction. Across wins a tie, so a diagonal faces the
# side.
func _facing_for(direction: Vector2) -> String:
	if absf(direction.x) >= absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"


# Plays one animation on every layer. Each starts it on the same frame, so the
# four pictures stay together.
func _play(animation: String) -> void:
	for layer in _layers:
		layer.play(animation)
```

`scripts/slime.gd`, which now bites:

```gdscript
# SPDX-License-Identifier: MIT
class_name Slime
extends CharacterBody2D
## A slime. It hops about on its own timer, bites the adventurer when it
## touches them, flinches when hit, and pops when it has taken enough hits.

## Emitted once, as the slime pops.
signal died

## How fast a hop moves, in pixels a second, and for how long.
const HOP_SPEED := 45.0
const HOP_TIME := 0.3
## Seconds from popping to being freed: the splat lasts a moment longer than
## the picture.
const POP_TIME := 0.45
## What a bite takes, in half hearts.
const BITE_DAMAGE := 1

## Hits it takes to pop.
@export var health := 2

# Seconds of the current hop left.
var _hop_left := 0.0

@onready var _shadow: Sprite2D = $Shadow
@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _shape: CollisionShape2D = $Shape
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _bite: Area2D = $Bite
@onready var _hop_timer: Timer = $HopTimer
@onready var _hop_sound: AudioStreamPlayer2D = $HopSound
@onready var _hit_sound: AudioStreamPlayer2D = $HitSound
@onready var _pop_sound: AudioStreamPlayer2D = $PopSound


func _physics_process(delta: float) -> void:
	if _hop_left > 0.0:
		_hop_left -= delta
		move_and_slide()


# Connected in the Signals dock: HopTimer's timeout. Each hop goes a new way,
# and each slime waits a little more or less before the next one, so they
# don't all hop together.
func _on_hop_timer_timeout() -> void:
	velocity = Vector2.from_angle(randf() * TAU) * HOP_SPEED
	_hop_left = HOP_TIME
	_sprite.play(&"hop")
	_hop_sound.play()
	_hop_timer.start(randf_range(0.8, 1.6))


# Connected in the Signals dock: Hurtbox's hit.
func _on_hurtbox_hit(damage: int) -> void:
	_hop_left = 0.0
	health -= damage
	if health > 0:
		_sprite.play(&"hurt")
		_hit_sound.play()
	else:
		_pop()


# Connected in the Signals dock: Bite's area_entered. Bite masks only the
# adventurer's hurtbox, so it never bites another slime.
func _on_bite_area_entered(area: Area2D) -> void:
	if area is Hurtbox:
		(area as Hurtbox).take_hit(BITE_DAMAGE)


# Connected in the Signals dock: the Sprite's animation_finished. A hop or a
# flinch ends back at idle; the pop stays on its last drops.
func _on_sprite_animation_finished() -> void:
	if _sprite.animation != &"pop":
		_sprite.play(&"idle")


func _pop() -> void:
	_hop_timer.stop()
	# The hit arrives while physics reports the sword's touch, so the shape,
	# the hurtbox and the bite are switched off just after.
	_shape.set_deferred(&"disabled", true)
	_hurtbox.set_deferred(&"monitorable", false)
	_bite.set_deferred(&"monitoring", false)
	_shadow.hide()
	_sprite.play(&"pop")
	_pop_sound.play()
	died.emit()
	await get_tree().create_timer(POP_TIME, false).timeout
	queue_free()
```

`scripts/dungeon.gd`, which now connects its children:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The dungeon: the scene the game plays in. It holds the adventurer, the HUD
## and the menus, and shows one room at a time. Holding them all, it is the
## one that connects them.

## Where the rooms' scenes are: each is named after its room.
const ROOM_PATH := "res://scenes/rooms/%s.tscn"
## How long the screen takes to go black between rooms, and to come back.
const FADE_TIME := 0.25
## Seconds between the adventurer falling and the end screen.
const LOSE_WAIT := 1.0

## The room on show.
var room: Room

## The fade between two rooms, while it runs.
var _fade: Tween

@onready var _adventurer: Adventurer = $Adventurer
@onready var _black: ColorRect = $Fade/Black
@onready var _swish: AudioStreamPlayer = $Fade/Swish
@onready var _hud: Hud = $HUD
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _end_screen: EndScreen = $EndScreen
@onready var _music: AudioStreamPlayer = $Music
@onready var _lose_sound: AudioStreamPlayer = $LoseSound


func _ready() -> void:
	# The common parent wires its children. The adventurer only says what
	# happened to them, and the HUD and the end screen only show what they
	# are told: none of them knows the others are there. The dungeon holds
	# all three, so it can connect them.
	_adventurer.health_changed.connect(_hud.show_health)
	_adventurer.died.connect(_on_adventurer_died)
	# The hearts start as the save has them: a signal only tells of changes.
	_hud.show_health(Game.health(), Game.MOST_HEALTH)
	# The room and the way in that the run has reached: the hall's Start in a
	# new run, wherever the save says on Continue.
	_show_room(Game.room(), Game.entry())
	print("Signals and Event Bus ready: slot %d, the %s, %d of %d half hearts, %d coins" % [
			Saves.slot, Game.room(), Game.health(), Game.MOST_HEALTH, Game.coins()])


# Puts a room in the dungeon, with the adventurer at one of its entries.
func _show_room(room_name: String, entry: StringName) -> void:
	room = (load(ROOM_PATH % room_name) as PackedScene).instantiate() as Room
	add_child(room)
	# First in the Scene dock, so the room's floor is drawn under everything.
	move_child(room, 0)
	# Connected at run time: the room didn't exist until now, so nothing in
	# the editor could connect it.
	room.exit_requested.connect(_on_room_exit_requested)
	_adventurer.position = room.entry_position(entry)
	_adventurer.set_physics_process(true)
	Game.enter(room_name, entry)


func _on_adventurer_died() -> void:
	# No pausing from here on: a save now would keep a run with no hearts.
	_pause_menu.process_mode = Node.PROCESS_MODE_DISABLED
	_music.stop()
	_lose_sound.play()
	# A moment to see them fall: the end screen pauses everything.
	await get_tree().create_timer(LOSE_WAIT, false).timeout
	_end_screen.open("Fallen", "The dungeon wins this time.")


func _on_room_exit_requested(room_name: String, entry: StringName) -> void:
	# The adventurer stands still until the next room is in.
	_adventurer.set_physics_process(false)
	_swish.play()
	# One change at a time: if one is still running, stop it and start again
	# from here, or both would make a room.
	if _fade != null:
		_fade.kill()
	var old_room := room
	_fade = create_tween()
	_fade.tween_property(_black, ^"color:a", 1.0, FADE_TIME)
	_fade.tween_callback(old_room.queue_free)
	# tween_await (new in 4.7) holds the tween until a signal comes:
	# queue_free() frees the room only at the end of the frame, and it emits
	# tree_exited as it goes. Until then both rooms would be in the dungeon.
	_fade.tween_await(old_room.tree_exited).set_timeout(1.0)
	_fade.tween_callback(_show_room.bind(room_name, entry))
	_fade.tween_property(_black, ^"color:a", 0.0, FADE_TIME)
```

**Why it works:** the adventurer and the HUD are siblings, and neither
knows the other is there. The adventurer emits `health_changed` and
`died`; the HUD has `show_health()`. The one node that holds both is their
parent, the dungeon, so the dungeon connects them, in its `_ready()`:
`health_changed`'s two values arrive as `show_health()`'s two arguments,
and `died` goes to the dungeon's own function, which opens the end screen.
A connection made in the dungeon's Signals dock would do the same; here it
sits beside the death wiring, in the one script that knows all three. The
hits use the sword's pattern turned round: `Bite` and the spikes look only
on layer 5, so they find the adventurer's hurtbox and never a slime's.
After a hit the adventurer is safe while they blink: `_safe` turns away a
second hit in the same frame, such as two spikes under one pair of feet,
and the hurtbox's shape is off. When the shape comes back on, anything
still touching it reports it coming in again, so spikes that are still up
hit again. Switching the hurtbox's **Monitorable** off and on would not
do: in 4.7.2 an area still on top of it neither leaves nor comes in again.

**Screenshot:** ![The store with Traps selected: the Scene dock's Traps, Spikes1, Spikes2, Spikes3 and Spikes4 rows are boxed, the 2D view shows the four spike plates in a column before the gap in the east wall, and in the Inspector Y Sort Enabled is boxed, off](../../docs/img/07/step-16.png)

**Checkpoint:** press **F5**, choose **New Game > Slot 1**, and go up to
the store as before.

1. Four spike plates stand in a column before the east gap. Every few
   seconds they shake, then spring up with a swish, then sink.
2. Stand on them as they spring up: the adventurer flinches with a thud
   and blinks, and the third heart in the top left goes half. Stay there:
   as the blinking stops, the spikes, still up, take another half heart.

   ![The adventurer blinking on the raised spikes, half see-through; the hearts in the top left read two and a half](../../docs/img/07/step-16-game.png)
3. In the den, let a slime hop into you: half a heart goes.
4. Press **Escape**, choose **Save**, then **Return to Title**. Choose
   **Continue > Slot 1**: the hearts are as you saved them.
5. Lose every heart. The music stops, a sad jingle plays, and a second
   later the end screen says *Fallen* with only **Title**; **Escape** does
   nothing in that second. **Title** takes you to the title screen.

   ![The end screen over the dimmed store: Fallen, The dungeon wins this time., and a Title button; the three hearts in the top left are empty](../../docs/img/07/step-16-game-fallen.png)

**If it goes wrong:**

- *The hearts vanish as soon as the game starts.* `show_health()` set
  them to empty pictures: **Full Heart**, **Half Heart** or **Empty
  Heart** is unset on `HUD` (item 6).
- *You get hurt but the hearts stay full.* The dungeon doesn't connect
  `health_changed` to the HUD: check the first lines of its `_ready()`.
- *Standing on raised spikes hurts only once.* The adventurer's
  `_recover()` must switch the hurtbox's `Shape` off and back on, not its
  **Monitorable**.
- *Two half hearts go at once on the spikes.* `_on_hurtbox_hit()` is
  missing its `if _safe: return`.

**Solution:** [solutions/step-16/](solutions/step-16/)

## Part 3: across scenes, the event bus

Part 2's signals never left a room, or went past the dungeon that holds
it: whoever connected them could see both ends. A coin and the HUD can't
see each other. The coin is in a room scene the dungeon loads while the
game runs, and the HUD is in the dungeon's own scene. Part 3 first joins
them the way that looks easiest, and breaks it; then it builds an *event
bus*, one autoload whose signals anyone can emit and anyone can hear.

### Step 17: Coins on the HUD by path (the wrong way, on purpose)

**Goal:** have each coin count itself and tell the HUD the new total by
finding the HUD with its path, then break that path three ways, to see
why step 18 takes it out again.

**Nodes and settings:**

1. **Nothing new to build.** The HUD already has a `Count` label beside
   the coin icon (step 6). This step only changes three scripts: replace
   `scripts/hud.gd`, `scripts/coin.gd` and `scripts/dungeon.gd` with the
   code below and save them.
2. **The path.** `"/root/Dungeon/HUD"` starts at the root of the game,
   `/root`, the window every scene is shown in. The scene the title
   opens is its child, named after its root node, `Dungeon`, and the HUD is
   that scene's child `HUD`. The coin is far from both: in the dungeon,
   in a room, in its `Coins`.

**Code:** `scripts/hud.gd`, which can now show the coins:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The strip along the top of the screen: the adventurer's hearts and the
## coins they carry. It shows what it is told and listens to no one itself.

## The three pictures a heart can show.
@export var full_heart: Texture2D
@export var half_heart: Texture2D
@export var empty_heart: Texture2D

@onready var _hearts: HBoxContainer = $Bar/Hearts
@onready var _count: Label = $Bar/Coins/Count


## Shows health in half hearts: 5 is two whole hearts and a half. A heart
## holds two halves, so it shows only while most reaches it.
func show_health(health: int, most: int) -> void:
	for i in _hearts.get_child_count():
		var heart := _hearts.get_child(i) as TextureRect
		# What is left for this heart once the hearts before it are full.
		var left := health - i * 2
		if left >= 2:
			heart.texture = full_heart
		elif left == 1:
			heart.texture = half_heart
		else:
			heart.texture = empty_heart
		heart.visible = i * 2 < most


## Shows how many coins the adventurer carries.
func show_coins(total: int) -> void:
	_count.text = str(total)
```

`scripts/coin.gd`, which counts itself and finds the HUD:

```gdscript
# SPDX-License-Identifier: MIT
class_name Coin
extends Area2D
## A coin. It spins until the adventurer touches it, then sparkles, rings and
## is gone, and tells whoever is listening that it was collected.

## Emitted when the adventurer takes the coin, with what it is worth.
signal collected(value: int)

## What the coin is worth.
@export var value := 1

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _shadow: Sprite2D = $Shadow
@onready var _sparkle: AnimatedSprite2D = $Sparkle
@onready var _sound: AudioStreamPlayer2D = $Sound


# Connected in the Signals dock: the Coin's own body_entered.
func _on_body_entered(body: Node2D) -> void:
	if body is not Adventurer:
		return
	# Taken once only: the coin stops noticing bodies. Physics is busy
	# reporting this very touch, so the change waits until it has finished.
	set_deferred(&"monitoring", false)
	_sprite.hide()
	_shadow.hide()
	_sparkle.show()
	_sparkle.play(&"sparkle")
	_sound.play()
	collected.emit(value)
	# The wrong way, on purpose: the coin adds itself up, then finds the HUD
	# by its path from the root of the game and tells it the new total.
	# Step 18 takes this out again.
	Game.add_coins(value)
	var hud := get_node("/root/Dungeon/HUD") as Hud
	hud.show_coins(Game.coins())


# Connected in the Signals dock: the Sparkle's animation_finished. The
# sparkle outlasts the sound, so by now both are over.
func _on_sparkle_animation_finished() -> void:
	queue_free()
```

`scripts/dungeon.gd`, which shows the coins as the run starts, as it does
the hearts:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The dungeon: the scene the game plays in. It holds the adventurer, the HUD
## and the menus, and shows one room at a time. Holding them all, it is the
## one that connects them.

## Where the rooms' scenes are: each is named after its room.
const ROOM_PATH := "res://scenes/rooms/%s.tscn"
## How long the screen takes to go black between rooms, and to come back.
const FADE_TIME := 0.25
## Seconds between the adventurer falling and the end screen.
const LOSE_WAIT := 1.0

## The room on show.
var room: Room

## The fade between two rooms, while it runs.
var _fade: Tween

@onready var _adventurer: Adventurer = $Adventurer
@onready var _black: ColorRect = $Fade/Black
@onready var _swish: AudioStreamPlayer = $Fade/Swish
@onready var _hud: Hud = $HUD
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _end_screen: EndScreen = $EndScreen
@onready var _music: AudioStreamPlayer = $Music
@onready var _lose_sound: AudioStreamPlayer = $LoseSound


func _ready() -> void:
	# The common parent wires its children. The adventurer only says what
	# happened to them, and the HUD and the end screen only show what they
	# are told: none of them knows the others are there. The dungeon holds
	# all three, so it can connect them.
	_adventurer.health_changed.connect(_hud.show_health)
	_adventurer.died.connect(_on_adventurer_died)
	# The hearts and the coins start as the save has them: a signal only
	# tells of changes.
	_hud.show_health(Game.health(), Game.MOST_HEALTH)
	_hud.show_coins(Game.coins())
	# The room and the way in that the run has reached: the hall's Start in a
	# new run, wherever the save says on Continue.
	_show_room(Game.room(), Game.entry())
	print("Signals and Event Bus ready: slot %d, the %s, %d of %d half hearts, %d coins" % [
			Saves.slot, Game.room(), Game.health(), Game.MOST_HEALTH, Game.coins()])


# Puts a room in the dungeon, with the adventurer at one of its entries.
func _show_room(room_name: String, entry: StringName) -> void:
	room = (load(ROOM_PATH % room_name) as PackedScene).instantiate() as Room
	add_child(room)
	# First in the Scene dock, so the room's floor is drawn under everything.
	move_child(room, 0)
	# Connected at run time: the room didn't exist until now, so nothing in
	# the editor could connect it.
	room.exit_requested.connect(_on_room_exit_requested)
	_adventurer.position = room.entry_position(entry)
	_adventurer.set_physics_process(true)
	Game.enter(room_name, entry)


func _on_adventurer_died() -> void:
	# No pausing from here on: a save now would keep a run with no hearts.
	_pause_menu.process_mode = Node.PROCESS_MODE_DISABLED
	_music.stop()
	_lose_sound.play()
	# A moment to see them fall: the end screen pauses everything.
	await get_tree().create_timer(LOSE_WAIT, false).timeout
	_end_screen.open("Fallen", "The dungeon wins this time.")


func _on_room_exit_requested(room_name: String, entry: StringName) -> void:
	# The adventurer stands still until the next room is in.
	_adventurer.set_physics_process(false)
	_swish.play()
	# One change at a time: if one is still running, stop it and start again
	# from here, or both would make a room.
	if _fade != null:
		_fade.kill()
	var old_room := room
	_fade = create_tween()
	_fade.tween_property(_black, ^"color:a", 1.0, FADE_TIME)
	_fade.tween_callback(old_room.queue_free)
	# tween_await (new in 4.7) holds the tween until a signal comes:
	# queue_free() frees the room only at the end of the frame, and it emits
	# tree_exited as it goes. Until then both rooms would be in the dungeon.
	_fade.tween_await(old_room.tree_exited).set_timeout(1.0)
	_fade.tween_callback(_show_room.bind(room_name, entry))
	_fade.tween_property(_black, ^"color:a", 0.0, FADE_TIME)
```

**Why it works, for now:** `get_node()` with a path that starts with
`/root/` looks the node up from the top of the game, wherever the coin
is. While the game runs from the title, the dungeon is at
`/root/Dungeon` and its HUD at `/root/Dungeon/HUD`, so the coin finds it,
and `as Hud` lets the coin call `show_coins()`. But the path is a promise
about three things the coin's scene doesn't own: what the running scene
is, what its root is called, and where the HUD sits in it. None of them is
in `coin.tscn` or `hall.tscn`, so nothing in those scenes can check them,
and the editor shows no warning. The checkpoint breaks each promise in
turn.

**Screenshot:** ![coin.gd in the Script screen: at the end of _on_body_entered, Game.add_coins(value), then var hud := get_node("/root/Dungeon/HUD") as Hud on line 36, the line the caret is on, and hud.show_coins(Game.coins())](../../docs/img/07/step-17.png)

**Checkpoint:** press **F5** and choose **New Game > Slot 1**.

1. Walk into two coins: the count in the top right reads 1, then 2.

   ![The hall with two of its coins gone: the count beside the coin icon in the top right reads 2](../../docs/img/07/step-17-game.png)
2. **Break it by running the room alone.** Quit the game, open `hall.tscn`
   and drag `scenes/adventurer.tscn` from the FileSystem dock onto the
   2D view; set the new `Adventurer`'s **Position** to (160, 184). Press
   **F6**, which runs the scene in the editor on its own, and walk into a
   coin. The game stops at line 37 of `coin.gd` with `Invalid call.
   Nonexistent function 'show_coins' in base 'Nil'.`: `hud` is null. The
   Debugger's **Errors** tab says why: `Node not found:
   "/root/Dungeon/HUD" (absolute path attempted from
   "/root/Hall/Coins/Coin1").` Run alone, the hall is `/root/Hall`, and
   there is no dungeon. Stop the game and delete the `Adventurer` you
   added to the hall; save.

   ![The hall with an Adventurer instance added at the bottom middle, its row boxed in the Scene dock below the hall's own nodes](../../docs/img/07/step-17-alone.png)
3. **Break it by renaming.** Open `dungeon.tscn`, double-click its root
   `Dungeon` in the Scene dock and rename it `World`. Press **F5**, choose
   **New Game > Slot 1** and take a coin: the game stops in `coin.gd`
   again, with `Node not found: "/root/Dungeon/HUD" (absolute path
   attempted from "/root/World/Hall/Coins/Coin1").` Nothing in the
   dungeon's own scene broke: its paths, such as `$HUD`, start from the
   dungeon itself. Rename the root back to `Dungeon` and save.

   ![The dungeon's scene with its root renamed World, the row boxed](../../docs/img/07/step-17-renamed.png)
4. **Break it by tidying up.** Still in `dungeon.tscn`, add a **Node**
   child of the root named `UI` and drag `HUD` onto it. Press **F5** and
   choose **New Game > Slot 1**: this time the game stops before any coin,
   in `dungeon.gd`'s `_ready()`, and the **Errors** tab says `Node not
   found: "HUD" (relative to "/root/Dungeon").` That path, `$HUD`, is the
   dungeon's own, into its
   own scene: it fails at once, in the scene you just changed, and you
   would fix it by writing `$UI/HUD`. The coin's path is broken as well,
   but it would only tell you when a coin was taken, from another scene.
   Press **Ctrl+Z** in the dungeon's scene until `UI` is gone and `HUD` is
   back under the root, and save.

   ![The dungeon's scene with a new UI node holding the HUD, both rows boxed](../../docs/img/07/step-17-moved.png)

**If it goes wrong:**

- *Line 37 stops the game in the dungeon too.* The dungeon's root isn't
  called `Dungeon`, or `HUD` isn't its direct child: undo the changes from
  the checkpoint's items 3 and 4.
- *The count stays at 0 though the coins go.* `coin.gd` doesn't call
  `show_coins()`, or `hud.gd`'s `_count` isn't `$Bar/Coins/Count`.
- *After Continue the count reads 0 though you had coins.* The dungeon's
  `_ready()` doesn't call `_hud.show_coins(Game.coins())`.

**Solution:** [solutions/step-17/](solutions/step-17/)

### Step 18: The event bus

**Goal:** add an `Events` autoload that holds two signals, so a coin can
say it was taken without knowing who listens, `Game` can add it up, and
the HUD can show the total without knowing where coins come from.

**Nodes and settings:**

1. **The bus's script.** Right-click `scripts`, **Create New >
   Script...**, **Inherits** `Node`, **Path** `res://scripts/events.gd`,
   and fill it with the code below.
2. **Make it an autoload.** Open **Project > Project Settings > Globals >
   Autoload**, click **Select Script/Scene**, pick `scripts/events.gd` and
   click **Open**. It joins the list as `Events`, below `Game`, and that
   is fine: Godot makes every autoload before it adds any of them to the
   game, so `Events` already exists when `Game`'s `_ready()` connects to
   it. Close Project Settings.

   ![Project Settings' Globals > Autoload list: Settings, Prompts, Toast, Saves, Game and Events, all enabled, with Game and Events boxed](../../docs/img/07/step-18.png)
3. **Rewire the coin.** Replace `scripts/coin.gd`, `scripts/game.gd` and
   `scripts/hud.gd` with the code below and save them. `dungeon.gd` stays
   as it is: it still shows the coins as the run starts.

**Code:** `scripts/events.gd`, the bus:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## The event bus: news that crosses scenes. Any node may emit these signals
## and any node may connect to them, and neither side knows the other is
## there. It holds no state and no code: only the signals. An autoload,
## reached as Events.
##
## The bus emits none of its signals itself, others do. Each one's
## @warning_ignore tells the editor that is meant: without it, the editor
## warns that the signal is "declared but never explicitly used in the
## class".

## A coin was taken, in any room, worth value.
@warning_ignore("unused_signal")
signal coin_collected(value: int)
## The coins the adventurer carries changed; total is how many there are now.
@warning_ignore("unused_signal")
signal coins_changed(total: int)
```

`scripts/coin.gd`, which now only emits:

```gdscript
# SPDX-License-Identifier: MIT
class_name Coin
extends Area2D
## A coin. It spins until the adventurer touches it, then sparkles, rings and
## is gone, and tells whoever is listening that it was collected: its room,
## and through the bus, the rest of the game.

## Emitted when the adventurer takes the coin, with what it is worth.
signal collected(value: int)

## What the coin is worth.
@export var value := 1

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _shadow: Sprite2D = $Shadow
@onready var _sparkle: AnimatedSprite2D = $Sparkle
@onready var _sound: AudioStreamPlayer2D = $Sound


# Connected in the Signals dock: the Coin's own body_entered.
func _on_body_entered(body: Node2D) -> void:
	if body is not Adventurer:
		return
	# Taken once only: the coin stops noticing bodies. Physics is busy
	# reporting this very touch, so the change waits until it has finished.
	set_deferred(&"monitoring", false)
	_sprite.hide()
	_shadow.hide()
	_sparkle.show()
	_sparkle.play(&"sparkle")
	_sound.play()
	# Two signals, for two kinds of listener: the room it lies in counts its
	# own coins; the bus carries the news to the rest of the game, whoever
	# that is. The coin knows neither.
	collected.emit(value)
	Events.coin_collected.emit(value)


# Connected in the Signals dock: the Sparkle's animation_finished. The
# sparkle outlasts the sound, so by now both are over.
func _on_sparkle_animation_finished() -> void:
	queue_free()
```

`scripts/game.gd`, which listens on the bus and counts:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the adventurer's health,
## the coins they carry, and the room they are in with the way they came in.
## An autoload, reached as Game.

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The adventurer's health when full, in half hearts: three whole hearts.
const MOST_HEALTH := 6


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: full health, no coins, in the hall by the south wall.
	Saves.defaults = {"health": MOST_HEALTH, "coins": 0, "room": "hall", "entry": "Start"}
	# Listening on the bus: a coin taken in any room is added up here.
	Events.coin_collected.connect(add_coins)


## The adventurer's health in half hearts, from 0 to MOST_HEALTH.
func health() -> int:
	# JSON has one kind of number, so a loaded save holds 6.0, not 6.
	return int(Saves.state.get("health", MOST_HEALTH))


## Sets the adventurer's health, kept between 0 and MOST_HEALTH.
func set_health(value: int) -> void:
	Saves.state["health"] = clampi(value, 0, MOST_HEALTH)


## The coins the adventurer carries.
func coins() -> int:
	return int(Saves.state.get("coins", 0))


## Adds coins to the ones the adventurer carries, and puts the new total
## on the bus.
func add_coins(value: int) -> void:
	Saves.state["coins"] = coins() + value
	Events.coins_changed.emit(coins())


## The room the adventurer is in, by its scene's name: "hall".
func room() -> String:
	return str(Saves.state.get("room", "hall"))


## The marker in that room where they came in: Start, North and the like.
func entry() -> StringName:
	return StringName(str(Saves.state.get("entry", "Start")))


## Records the room the adventurer has come into and the way they came in,
## so a save puts them back there.
func enter(room_name: String, entry_name: StringName) -> void:
	Saves.state["room"] = room_name
	Saves.state["entry"] = String(entry_name)
```

`scripts/hud.gd`, which listens on the bus and shows the total:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The strip along the top of the screen: the adventurer's hearts and the
## coins they carry. The dungeon tells it the hearts; the coins it hears on
## the bus.

## The three pictures a heart can show.
@export var full_heart: Texture2D
@export var half_heart: Texture2D
@export var empty_heart: Texture2D

@onready var _hearts: HBoxContainer = $Bar/Hearts
@onready var _count: Label = $Bar/Coins/Count


func _ready() -> void:
	# The HUD doesn't know where coins come from, only that the total
	# changed. Nothing else needs to know the HUD is there.
	Events.coins_changed.connect(show_coins)


## Shows health in half hearts: 5 is two whole hearts and a half. A heart
## holds two halves, so it shows only while most reaches it.
func show_health(health: int, most: int) -> void:
	for i in _hearts.get_child_count():
		var heart := _hearts.get_child(i) as TextureRect
		# What is left for this heart once the hearts before it are full.
		var left := health - i * 2
		if left >= 2:
			heart.texture = full_heart
		elif left == 1:
			heart.texture = half_heart
		else:
			heart.texture = empty_heart
		heart.visible = i * 2 < most


## Shows how many coins the adventurer carries.
func show_coins(total: int) -> void:
	_count.text = str(total)
```

**Why it works:** an autoload is in the game from the first frame to the
last, whatever scene is running, and its name, `Events`, can be used in
any script. So it is a place every scene can reach that belongs to none of
them. A coin emits `Events.coin_collected`; it doesn't know who is
listening, or whether anyone is. `Game` connected `coin_collected` to its
own `add_coins()` when the game started, adds the coin up, and emits
`Events.coins_changed` with the total; the HUD connected that to
`show_coins()` in its `_ready()`. No script names another scene's node,
so none of step 17's breaks can happen: the hall run alone still counts
its coins into `Game`, with no HUD to show them and no error. The coin
still emits its own `collected` as well, because its room counts its own
coins (step 9): news for the room goes to the room, news for the game goes
on the bus. The bus emits none of its signals itself, so the editor warns
about each one, and `@warning_ignore("unused_signal")` says that is meant.

**Screenshot:** ![events.gd in the Script screen: a comment, then coin_collected(value: int) and coins_changed(total: int), each under @warning_ignore("unused_signal"); the status bar shows no warnings](../../docs/img/07/step-18-events.png)

**Checkpoint:** press **F5** and choose **New Game > Slot 1**.

1. Take a coin in the hall: the count in the top right reads 1. Go up to
   the store and walk into the pot in its bottom left corner, then onto
   its coin: the count reads 2, the coins of two rooms added up.

   ![The store with its bottom left pot gone and the adventurer where it stood; the count in the top right reads 2](../../docs/img/07/step-18-game.png)
2. Do step 17's first break again: drop an adventurer into `hall.tscn`,
   press **F6** and walk into a coin. It sparkles and goes, and the game
   runs on, with no error in the Debugger. Delete the adventurer and save.
3. Rename the dungeon's root to `World`, press **F5**, take a coin: it
   counts. Rename it back to `Dungeon` and save.

**If it goes wrong:**

- *`Identifier "Events" not declared in the current scope.`* The
  autoload's name isn't exactly `Events`, or its **Global Variable** box
  isn't ticked (item 2).
- *The coins go but the count stays at 0.* Either `Game` doesn't connect
  `coin_collected`, or `add_coins()` doesn't emit `coins_changed`, or the
  HUD doesn't connect it: each is one line.
- *A warning on each signal in `events.gd`: `The signal "coin_collected"
  is declared but never explicitly used in the class.`* Put
  `@warning_ignore("unused_signal")` on the line above each one.

**Solution:** [solutions/step-18/](solutions/step-18/)

### Step 19: The crossing and the vault

**Goal:** build the last two rooms in cave stone: the crossing behind the
den's door, with a ring of spikes that rise in a wave, and the vault
behind the levers room's right archway, whose treasure wins the run.

**Nodes and settings:**

1. **The code first.** Create `scripts/treasure.gd` (right-click
   `scripts`, **Create New > Script...**, **Inherits** `StaticBody2D`),
   then replace `scripts/spikes.gd`, `scripts/events.gd` and
   `scripts/dungeon.gd` with the code below, and save all four: the scenes
   below use the spikes' new **Delay** and connect to the treasure's
   function.
2. **The crossing, from a copy of the levers room.** Right-click
   `scenes/rooms/levers.tscn`, choose **Duplicate...**, name the copy
   `crossing.tscn`, and open it. Then:
   - Rename the root `Crossing`.
   - Delete `Lever1`, `Lever2`, `Lever3` and `Gate`, `Entries/NorthWest`
     and `Doorways/NorthWest`.
   - Select `Doorways/South` and set its **To Room** to `den` and its **To
     Entry** to `North`.
3. **Cave stone.** The cave sheets have the same layout as the dungeon's:
   every tile is in the same place, drawn in another stone. Right-click
   `scenes/dungeon_tiles.tres`, choose **Duplicate...** and name the copy
   `cave_tiles.tres`. Drag `cave_tiles.tres` onto the **Tile Set** of the
   crossing's `Floor`, then of its `Walls`. With `Walls` selected, the
   TileSet panel at the bottom shows the copy. In its list of tile
   sources, click `tiles_walls_dungeon`, then **Setup**, and drag
   `assets/art/tiles_walls_cave.png` onto its **Texture**. Click
   `tiles_ground_dungeon` and drag `tiles_ground_cave.png` onto its
   **Texture** the same way. The tiles, and which ones are solid, stay as
   they were, and the whole room turns to cave stone.

   ![The crossing with Walls selected and the TileSet panel open at the bottom: the walls source, now tiles_walls_cave, is selected in the tile sources list, Setup shows the cave walls sheet, and its Texture (boxed) is tiles_walls_cave.png; the Inspector's Tile Set (boxed) is cave_tiles.tres, and the 2D view shows the room in blue cave rock](../../docs/img/07/step-19-tiles.png)
4. **Repaint the crossing.** Its two archways are walled up, each with a
   crystal in moss. Paint these cells, boxed in yellow below:

   ![The crossing with a cell grid, columns 0 to 19 and rows 0 to 13: cave stone walls with a crystal at columns 4 and 15 of rows 1 and 2 and plain rock at 5 and 14, a crack at column 8, four runes in the middle of the floor, stairs at columns 9 and 10 of row 13, and a ring of spikes at the top middle; the eight cells to change are boxed in yellow](../../docs/img/07/step-19-game-map-crossing.png)

   | Layer | Tile in the sheet | Cells (column, row) |
   | --- | --- | --- |
   | Walls | crystal, top and bottom (5, 0), (5, 1) | (4, 1), (4, 2); (15, 1), (15, 2) |
   | Walls | wall face, top and bottom (1, 3), (1, 4) | (5, 1), (5, 2); (14, 1), (14, 2) |
5. **The ring of spikes.** Add a **Node2D** child of `Crossing` named
   `Traps`; leave its **Y Sort Enabled** off, so the spikes lie on the
   floor under everyone. Drag `scenes/spikes.tscn` onto `Traps` eight
   times, and set each one's **Position** and **Delay**, going round the
   ring from its top left, down, across and up again:

   | Spikes | Position | Delay |
   | --- | --- | --- |
   | `Spikes1` | (136, 56) | 0 |
   | `Spikes2` | (136, 72) | 0.4 |
   | `Spikes3` | (136, 88) | 0.8 |
   | `Spikes4` | (152, 88) | 1.2 |
   | `Spikes5` | (168, 88) | 1.6 |
   | `Spikes6` | (184, 88) | 2 |
   | `Spikes7` | (184, 72) | 2.4 |
   | `Spikes8` | (184, 56) | 2.8 |

   The ring leaves two floor cells free inside it, against the north wall:
   step 20 puts a lever there. Save.

   ![The crossing in cave stone with Spikes8 selected: the Scene dock's Traps row is boxed, with its eight Spikes under it, the 2D view shows the ring of spikes at the top middle of the room, open to the north wall, and the Inspector's Delay (2.8) is boxed](../../docs/img/07/step-19.png)
6. **The way north from the den.** Open `den.tscn`. Add a **Marker2D**
   child of `Entries` named `North` at (160, 64), below the door. Drag
   `scenes/doorway.tscn` onto `Doorways`, rename it `North`, and set its
   **Position** to (160, 24), at the back of the archway behind the door;
   its **To Room** to `crossing`; and its **To Entry** to `South`. Save.
7. **The vault, from a copy of the crossing.** Right-click
   `scenes/rooms/crossing.tscn`, choose **Duplicate...**, name the copy
   `vault.tscn`, and open it. Rename the root `Vault` and delete `Traps`.
   Set `Entries/South`'s **Position** to (240, 196), and `Doorways/South`'s
   to (240, 218), with **To Room** `levers` and **To Entry** `NorthEast`.
   The vault's stairs come up under the levers room's right archway, so
   they move right. Paint these cells:

   ![The vault with a cell grid, columns 0 to 19 and rows 0 to 13: the crossing's cave walls and floor, the gap in the south wall and its stairs now at columns 14 and 15 of row 13, with wall top from column 1 to 13 and wall corners at 13 and 16; the cells to change in row 13 are boxed in yellow, and the big chest stands above the runes](../../docs/img/07/step-19-game-map-vault.png)

   | Layer | Tile in the sheet | Cells (column, row) |
   | --- | --- | --- |
   | Walls | wall top, top edge (1, 0) | (8, 13), (9, 13), (10, 13), (11, 13) |
   | Walls | wall top, top right corner (2, 0) | (13, 13) |
   | Walls | none: right-click to erase | (14, 13), (15, 13) |
   | Walls | wall top, top left corner (0, 0) | (16, 13) |
   | Floor | none: right-click to erase | (9, 13), (10, 13) |
   | Floor | stairs (3, 1) | (14, 13), (15, 13) |

   Save.
8. **The treasure's scene.** Choose **Scene > New Scene**, click **Other
   Node**, pick **StaticBody2D** and rename it `Treasure`. Leave **Layer**
   on 1 (`walls`) and untick **Mask** 1. Add these children:

   | Node | Type | Settings |
   | --- | --- | --- |
   | `Shadow` | Sprite2D | **Texture** `dungeon_shadows.png`, **Hframes** 4, **Frame** 3, **Position** (0, −1) |
   | `Sprite` | AnimatedSprite2D | **Sprite Frames** `big_chest.tres`, **Animation** `closed`, **Offset** (0, −16) |
   | `Shape` | CollisionShape2D | a new **RectangleShape2D** with **Size** (28, 10), **Position** (0, −5) |
   | `Reach` | `scenes/reach.tscn` | **Position** (0, −5) |
   | `Lid` | AudioStreamPlayer2D | **Stream** `sfx_chest.wav`, **Bus** `SFX` |

   Drag `scripts/treasure.gd` onto `Treasure`. Select `Reach`, and in the
   Signals dock double-click `used()` and click **Connect**. Save it as
   `res://scenes/treasure.tscn`.

   ![The treasure's scene with Reach selected: the Scene dock's Shadow, Sprite, Shape, Reach and Lid rows are boxed, the 2D view shows the big gold-banded chest inside its round reach, and in the Signals dock, under Reach, used() is unfolded with ".. :: _on_reach_used()" under it, both boxed](../../docs/img/07/step-19-treasure.png)
9. **The treasure in the vault.** Open `vault.tscn`, drag
   `scenes/treasure.tscn` onto `Vault` and set its **Position** to
   (160, 112), just above the runes. Save.

   ![The vault with Treasure selected: the Scene dock's Entries > South, Doorways > South and Treasure rows are boxed, the 2D view shows the big chest above the four runes and the stairs at the bottom right, and the Inspector's Position (160, 112) is boxed](../../docs/img/07/step-19-vault.png)
10. **The way to the vault.** Open `levers.tscn`. Add a **Marker2D** child
    of `Entries` named `NorthEast` at (240, 72), below the right archway.
    Drag `scenes/doorway.tscn` onto `Doorways`, rename it `NorthEast`, and
    set its **Position** to (240, 24), at the back of the archway; its
    **To Room** to `vault`; and its **To Entry** to `South`. Save.
11. **The winning jingle.** Open `dungeon.tscn` and add an
    **AudioStreamPlayer** child of `Dungeon` named `WinSound`: **Stream**
    `assets/audio/sfx_win.wav`, **Bus** `SFX`, and under **Node >
    Process**, **Mode** `Always`, as `LoseSound`. Save.

    ![The dungeon with WinSound selected under LoseSound: its row in the Scene dock is boxed, and the Inspector's Stream (sfx_win.wav), Bus (SFX) and Process Mode (Always) are boxed](../../docs/img/07/step-19-dungeon.png)

**Code:** `scripts/spikes.gd`, with a delay before the first rise:

```gdscript
# SPDX-License-Identifier: MIT
class_name Spikes
extends Area2D
## Floor spikes. Over and over they lie down, shake in warning, stand up and
## lie down again. While up they hit any hurtbox on them.

## Seconds down, warning and up. Up lasts longer than the adventurer's
## SAFE_TIME, so standing on them costs a second half heart.
@export var down_time := 1.2
@export var warning_time := 0.6
@export var up_time := 1.5
## What they take, in half hearts.
@export var damage := 1
## Seconds added to the first wait only. Spikes side by side with delays one
## after another rise one after another, in a wave.
@export var delay := 0.0

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _cycle: Timer = $Cycle
@onready var _sound: AudioStreamPlayer2D = $Sound


func _ready() -> void:
	_cycle.start(down_time + delay)


# Connected in the Signals dock: Cycle's timeout. Each time it runs out the
# spikes go on to the next picture, and the timer starts again for that one.
func _on_cycle_timeout() -> void:
	match _sprite.animation:
		&"down":
			_sprite.play(&"warning")
			_cycle.start(warning_time)
		&"warning":
			_sprite.play(&"up")
			_sound.play()
			# Monitoring on: a hurtbox already standing here counts as one
			# coming in, so stepping on them early doesn't help.
			monitoring = true
			_cycle.start(up_time)
		_:
			_sprite.play(&"down")
			monitoring = false
			_cycle.start(down_time)


# Connected in the Signals dock: the spikes' own area_entered.
func _on_area_entered(area: Area2D) -> void:
	if area is Hurtbox:
		(area as Hurtbox).take_hit(damage)
```

`scripts/treasure.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Treasure
extends StaticBody2D
## The big chest in the vault, at the end of the dungeon. It opens once, and
## opening it wins the run.

## Whether the lid is up, or going up.
var is_open := false

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _lid: AudioStreamPlayer2D = $Lid


# Connected in the Signals dock: Reach's used.
func _on_reach_used() -> void:
	if is_open:
		return
	is_open = true
	_sprite.play(&"opening")
	_lid.play()
	await _sprite.animation_finished
	_sprite.play(&"open")
	# The end of the run matters to the dungeon, a scene the vault knows
	# nothing about: the news goes on the bus.
	Events.treasure_found.emit()
```

`scripts/events.gd`, with news of the treasure:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## The event bus: news that crosses scenes. Any node may emit these signals
## and any node may connect to them, and neither side knows the other is
## there. It holds no state and no code: only the signals. An autoload,
## reached as Events.
##
## The bus emits none of its signals itself, others do. Each one's
## @warning_ignore tells the editor that is meant: without it, the editor
## warns that the signal is "declared but never explicitly used in the
## class".

## A coin was taken, in any room, worth value.
@warning_ignore("unused_signal")
signal coin_collected(value: int)
## The coins the adventurer carries changed; total is how many there are now.
@warning_ignore("unused_signal")
signal coins_changed(total: int)
## The treasure in the vault was found: the run is won.
@warning_ignore("unused_signal")
signal treasure_found
```

`scripts/dungeon.gd`, with a second way for the run to end:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The dungeon: the scene the game plays in. It holds the adventurer, the HUD
## and the menus, and shows one room at a time. Holding them all, it is the
## one that connects them.

## Where the rooms' scenes are: each is named after its room.
const ROOM_PATH := "res://scenes/rooms/%s.tscn"
## How long the screen takes to go black between rooms, and to come back.
const FADE_TIME := 0.25
## Seconds between the adventurer falling and the end screen.
const LOSE_WAIT := 1.0
## Seconds between the treasure's lid going up and the end screen.
const WIN_WAIT := 1.5

## The room on show.
var room: Room

## The fade between two rooms, while it runs.
var _fade: Tween

@onready var _adventurer: Adventurer = $Adventurer
@onready var _black: ColorRect = $Fade/Black
@onready var _swish: AudioStreamPlayer = $Fade/Swish
@onready var _hud: Hud = $HUD
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _end_screen: EndScreen = $EndScreen
@onready var _music: AudioStreamPlayer = $Music
@onready var _lose_sound: AudioStreamPlayer = $LoseSound
@onready var _win_sound: AudioStreamPlayer = $WinSound


func _ready() -> void:
	# The common parent wires its children. The adventurer only says what
	# happened to them, and the HUD and the end screen only show what they
	# are told: none of them knows the others are there. The dungeon holds
	# all three, so it can connect them.
	_adventurer.health_changed.connect(_hud.show_health)
	_adventurer.died.connect(_on_adventurer_died)
	# The treasure is in a room the dungeon loads later, maybe never: the news
	# comes on the bus.
	Events.treasure_found.connect(_on_treasure_found)
	# The hearts and the coins start as the save has them: a signal only
	# tells of changes.
	_hud.show_health(Game.health(), Game.MOST_HEALTH)
	_hud.show_coins(Game.coins())
	# The room and the way in that the run has reached: the hall's Start in a
	# new run, wherever the save says on Continue.
	_show_room(Game.room(), Game.entry())
	print("Signals and Event Bus ready: slot %d, the %s, %d of %d half hearts, %d coins" % [
			Saves.slot, Game.room(), Game.health(), Game.MOST_HEALTH, Game.coins()])


# Puts a room in the dungeon, with the adventurer at one of its entries.
func _show_room(room_name: String, entry: StringName) -> void:
	room = (load(ROOM_PATH % room_name) as PackedScene).instantiate() as Room
	add_child(room)
	# First in the Scene dock, so the room's floor is drawn under everything.
	move_child(room, 0)
	# Connected at run time: the room didn't exist until now, so nothing in
	# the editor could connect it.
	room.exit_requested.connect(_on_room_exit_requested)
	_adventurer.position = room.entry_position(entry)
	_adventurer.set_physics_process(true)
	Game.enter(room_name, entry)


func _on_adventurer_died() -> void:
	_end_run(_lose_sound, LOSE_WAIT, "Fallen", "The dungeon wins this time.")


func _on_treasure_found() -> void:
	# Calling down: the adventurer stands still while the jingle plays.
	_adventurer.set_physics_process(false)
	_end_run(_win_sound, WIN_WAIT, "Treasure!", "The vault is yours, and %d coins with it." % Game.coins())


# Ends the run, lost or won: a jingle, a moment to take it in, then the end
# screen, which pauses everything and leads back to the title.
func _end_run(jingle: AudioStreamPlayer, wait: float, heading: String, message: String) -> void:
	# No pausing from here on: a save now would keep a run that is over.
	_pause_menu.process_mode = Node.PROCESS_MODE_DISABLED
	_music.stop()
	jingle.play()
	await get_tree().create_timer(wait, false).timeout
	_end_screen.open(heading, message)


func _on_room_exit_requested(room_name: String, entry: StringName) -> void:
	# The adventurer stands still until the next room is in.
	_adventurer.set_physics_process(false)
	_swish.play()
	# One change at a time: if one is still running, stop it and start again
	# from here, or both would make a room.
	if _fade != null:
		_fade.kill()
	var old_room := room
	_fade = create_tween()
	_fade.tween_property(_black, ^"color:a", 1.0, FADE_TIME)
	_fade.tween_callback(old_room.queue_free)
	# tween_await (new in 4.7) holds the tween until a signal comes:
	# queue_free() frees the room only at the end of the frame, and it emits
	# tree_exited as it goes. Until then both rooms would be in the dungeon.
	_fade.tween_await(old_room.tree_exited).set_timeout(1.0)
	_fade.tween_callback(_show_room.bind(room_name, entry))
	_fade.tween_property(_black, ^"color:a", 0.0, FADE_TIME)
```

**Why it works:** a TileMapLayer stores each cell as a place in its tile
set's sheets, not as a picture, so a tile set with the same layout and
other pictures shows the same room in another stone. The spikes' delay is
added to their first wait only; after that every spike runs the same
3.3-second turn, so the gaps between them stay as they started and the
wave goes round and round. The vault is a room scene the dungeon loads
only when you walk in, so the treasure can't be connected in the editor
to anything in the dungeon. It emits on the bus instead, and the dungeon,
which connected `Events.treasure_found` in its `_ready()`, hears it from
whichever room it comes. Both endings share `_end_run()`: what differs,
the jingle, the wait and the words, is passed in.

**Checkpoint:** press **F5** and choose **New Game > Slot 1**.

1. Go north to the levers room, raise the gate with the three levers, and
   go through the store into the den. Burst the slimes: the door opens.
   Walk through it: the screen fades to the crossing, cave stone with a
   ring of spikes against the north wall, rising one after another round
   the ring.

   ![The crossing in cave stone: the adventurer stands right of the ring of spikes at the top middle of the room, facing it; the three spikes down the ring's left side and the next one along its bottom are up, the rest are down](../../docs/img/07/step-19-game.png)
2. Walk down the stairs: you come into the den below its door, and the
   slimes are back, as each room is made new when you come in.
3. Go back to the levers room and walk up through the right archway: the
   vault. Walk up to the big chest and press **interact**. The lid goes
   up, a jingle plays, and the end screen says **Treasure!** with the
   coins you carry. **Title** takes you back to the title.

   ![The end screen over the dimmed vault: "Treasure!", "The vault is yours, and 7 coins with it.", and a Title button](../../docs/img/07/step-19-game-won.png)

**If it goes wrong:**

- *Part of the crossing or the vault is in the dungeon's grey stone.* One
  of its layers still uses `dungeon_tiles.tres`: drag `cave_tiles.tres`
  onto the **Tile Set** of both `Floor` and `Walls`.
- *Every room turned to cave stone.* The pictures were swapped in
  `dungeon_tiles.tres`, not in the copy: the TileSet panel shows the tile
  set of the layer you selected. Put the dungeon's sheets back on
  `dungeon_tiles.tres`'s two sources, then do item 3 again with the
  crossing's `Walls` using `cave_tiles.tres`.
- *Every spike in the ring rises at the same time.* The **Delay** values
  were set on the `spikes.tscn` scene, or not at all: each instance in
  `Traps` needs its own.
- *The lid goes up but the end screen never comes.* The dungeon doesn't
  connect `Events.treasure_found`, or `treasure.gd` doesn't emit it.
- *Walking into the levers room's right archway does nothing.*
  `Doorways/NorthEast` is missing, or isn't at the back of the archway at
  (240, 24).

**Solution:** [solutions/step-19/](solutions/step-19/)

### Step 20: A lever that opens a door three rooms away

**Goal:** put a lever in the crossing that opens the vault door in the
levers room, three rooms away, and make the dungeon remember it after the
room the door is in has been left, loaded again, or saved.

**Nodes and settings:**

1. **The code first.** Replace `scripts/events.gd`, `scripts/game.gd`,
   `scripts/lever.gd`, `scripts/door.gd` and `scripts/dungeon.gd` with the
   code below, and save all five: the scenes below use the lever's and the
   door's new **Channel**, and the door now needs a `Glints` child.
2. **Glints on the door.** Open `scenes/door.tscn` and add an
   **AnimatedSprite2D** child of `Door` named `Glints`:
   - **Sprite Frames** `assets/art/dungeon_effects.tres`, **Animation**
     `secret`, **Speed Scale** 0.4;
   - **Position** (0, −16), the middle of the door;
   - under **CanvasItem > Ordering**, **Z Index** 1, so the glints are
     drawn over the adventurer;
   - under **CanvasItem > Visibility**, untick **Visible**: the door shows
     them only when it is found open.

   Save. Every door in the dungeon is an instance of this scene, so each
   one has its glints now, and the den's door, which has no channel, never
   shows them.

   ![The door's scene with Glints selected under Sound: its row in the Scene dock is boxed; the Inspector's Sprite Frames (dungeon_effects.tres) and Speed Scale (0.4) are boxed, Animation is secret and Visible is unticked; the SpriteFrames panel at the bottom shows the four frames of secret, teal glints](../../docs/img/07/step-20-door.png)
3. **The vault door.** Right-click `scenes/door.tscn`, choose
   **Duplicate...** and name the copy `vault_door.tscn`. Open it, rename
   its root `VaultDoor`, select its `Sprite` and drag
   `assets/art/vault_n.tres` onto its **Sprite Frames**. Save. It is the
   same door with a stronger face: the copy keeps the script, the shape,
   the timer, the sound and the glints.
4. **The vault door in its archway.** Open `levers.tscn` and drag
   `scenes/vault_door.tscn` onto `Levers`. Set its **Position** to
   (240, 48), in the right archway, and type `vault` in its **Channel**.
   Save. The doorway to the vault, at the back of the archway, is behind it
   now.

   ![The levers room with VaultDoor selected: its row in the Scene dock is boxed, the 2D view shows the vault door, a round iron emblem on a green door, in the right archway, and the Inspector's Channel (vault) is boxed](../../docs/img/07/step-20-vault-door.png)
5. **The lever in the crossing.** Open `crossing.tscn` and drag
   `scenes/lever.tscn` onto `Crossing`. Set its **Position** to (160, 64),
   inside the ring of spikes against the north wall, and type `vault` in
   its **Channel**. Save.

   ![The crossing with Lever selected: its row in the Scene dock is boxed, the 2D view shows the lever inside the ring of spikes against the north wall, and the Inspector's Channel (vault) is boxed](../../docs/img/07/step-20-lever.png)
6. **The jingle.** Open `dungeon.tscn` and add an **AudioStreamPlayer**
   child of `Dungeon` named `SecretSound`: **Stream**
   `assets/audio/sfx_secret.wav`, **Bus** `SFX`. Save.

   ![The dungeon with SecretSound selected under WinSound: its row in the Scene dock is boxed, and the Inspector's Stream (sfx_secret.wav) and Bus (SFX) are boxed](../../docs/img/07/step-20-dungeon.png)

**Code:** `scripts/events.gd`, with news of a channel:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## The event bus: news that crosses scenes. Any node may emit these signals
## and any node may connect to them, and neither side knows the other is
## there. It holds no state and no code: only the signals. An autoload,
## reached as Events.
##
## The bus emits none of its signals itself, others do. Each one's
## @warning_ignore tells the editor that is meant: without it, the editor
## warns that the signal is "declared but never explicitly used in the
## class".

## A coin was taken, in any room, worth value.
@warning_ignore("unused_signal")
signal coin_collected(value: int)
## The coins the adventurer carries changed; total is how many there are now.
@warning_ignore("unused_signal")
signal coins_changed(total: int)
## The treasure in the vault was found: the run is won.
@warning_ignore("unused_signal")
signal treasure_found
## A lever with a channel was pulled, in any room: on is true when it is now
## on. Doors on the same channel open or shut, wherever they are.
@warning_ignore("unused_signal")
signal channel_changed(channel: StringName, on: bool)
```

`scripts/game.gd`, which remembers the channels that are on:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the adventurer's health,
## the coins they carry, the room they are in with the way they came in, and
## the channels that levers have turned on. An autoload, reached as Game.

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The adventurer's health when full, in half hearts: three whole hearts.
const MOST_HEALTH := 6


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: full health, no coins, in the hall by the south wall.
	Saves.defaults = {"health": MOST_HEALTH, "coins": 0, "room": "hall", "entry": "Start",
			"channels": []}
	# Listening on the bus: a coin taken in any room is added up here, and
	# every lever's channel is remembered, for doors in rooms not loaded yet.
	Events.coin_collected.connect(add_coins)
	Events.channel_changed.connect(_on_channel_changed)


## The adventurer's health in half hearts, from 0 to MOST_HEALTH.
func health() -> int:
	# JSON has one kind of number, so a loaded save holds 6.0, not 6.
	return int(Saves.state.get("health", MOST_HEALTH))


## Sets the adventurer's health, kept between 0 and MOST_HEALTH.
func set_health(value: int) -> void:
	Saves.state["health"] = clampi(value, 0, MOST_HEALTH)


## The coins the adventurer carries.
func coins() -> int:
	return int(Saves.state.get("coins", 0))


## Adds coins to the ones the adventurer carries, and puts the new total
## on the bus.
func add_coins(value: int) -> void:
	Saves.state["coins"] = coins() + value
	Events.coins_changed.emit(coins())


## The room the adventurer is in, by its scene's name: "hall".
func room() -> String:
	return str(Saves.state.get("room", "hall"))


## The marker in that room where they came in: Start, North and the like.
func entry() -> StringName:
	return StringName(str(Saves.state.get("entry", "Start")))


## Whether a channel is on: the last lever pulled on it was pulled on.
func is_channel_on(channel: StringName) -> bool:
	# The names are kept as text: a save is JSON, and loads back "vault".
	var names: Array = Saves.state.get("channels", [])
	return names.has(String(channel))


## Records the room the adventurer has come into and the way they came in,
## so a save puts them back there.
func enter(room_name: String, entry_name: StringName) -> void:
	Saves.state["room"] = room_name
	Saves.state["entry"] = String(entry_name)


# Listening on the bus: a lever with a channel was pulled somewhere.
func _on_channel_changed(channel: StringName, on: bool) -> void:
	var names: Array = Saves.state.get("channels", [])
	names.erase(String(channel))
	if on:
		names.append(String(channel))
	Saves.state["channels"] = names
```

`scripts/lever.gd`, which puts its channel on the bus:

```gdscript
# SPDX-License-Identifier: MIT
class_name Lever
extends StaticBody2D
## A lever on the floor. Using it pulls it over, one way or the other. A
## lever with a channel also works doors anywhere in the dungeon.

## Emitted each time the lever is pulled: on is true when it is now on.
signal toggled(on: bool)

## A name shared with doors anywhere in the dungeon, such as vault: pulling
## the lever opens them or shuts them. Empty for a lever that only works
## things in its own room.
@export var channel: StringName

## Whether the lever is on.
var is_on := false

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _sound: AudioStreamPlayer2D = $Sound


func _ready() -> void:
	# A lever on a channel shows how its channel stands: it may have been
	# pulled before this room was last left.
	if not channel.is_empty() and Game.is_channel_on(channel):
		is_on = true
		_sprite.play(&"on")


# Connected in the Signals dock: Reach's used.
func _on_reach_used() -> void:
	is_on = not is_on
	_sprite.play(&"on" if is_on else &"off")
	_sound.play()
	toggled.emit(is_on)
	# News for the whole dungeon goes on the bus: the doors on this channel
	# may be in rooms that aren't even loaded.
	if not channel.is_empty():
		Events.channel_changed.emit(channel, is_on)
```

`scripts/door.gd`, which listens for its channel and asks how it stands:

```gdscript
# SPDX-License-Identifier: MIT
class_name Door
extends StaticBody2D
## A door in the archway of a north wall. Closed, it fills the arch; open,
## the way through is free. It shuts a moment after it is told to close, so
## there is time to get through. A door with a channel is worked by a lever
## anywhere in the dungeon.

## A name shared with a lever somewhere in the dungeon, such as vault: the
## door opens when that lever is pulled on and shuts when it is pulled off.
## Empty for a door worked from its own room.
@export var channel: StringName

## Whether the door is open, or opening.
var is_open := false

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _shape: CollisionShape2D = $Shape
@onready var _close_timer: Timer = $CloseTimer
@onready var _sound: AudioStreamPlayer2D = $Sound
@onready var _glints: AnimatedSprite2D = $Glints


func _ready() -> void:
	_glints.animation_finished.connect(_glints.hide)
	if channel.is_empty():
		return
	# Heard while this room is loaded: a lever on the channel pulled now.
	Events.channel_changed.connect(_on_channel_changed)
	# The bus only tells of changes. A lever pulled while this room wasn't
	# loaded was heard by Game, so the door asks Game how things stand.
	if Game.is_channel_on(channel):
		_open_at_once()


## Opens the door, or keeps it open if it was about to shut.
func open() -> void:
	_close_timer.stop()
	if is_open:
		return
	is_open = true
	# A switch's signal arrives while physics reports the step onto it, when a
	# shape can't be switched off, so it is switched off just after.
	_shape.set_deferred(&"disabled", true)
	_sprite.play(&"opening")
	_sound.play()


## Shuts the door when CloseTimer runs out, unless open() comes first.
func close() -> void:
	if is_open:
		_close_timer.start()


## Opens the door when on is true and closes it when on is false. It takes
## what a switch's toggled signal sends, so the two can be connected.
func set_open(on: bool) -> void:
	if on:
		open()
	else:
		close()


# Connected in the Signals dock: CloseTimer's timeout.
func _on_close_timer_timeout() -> void:
	is_open = false
	_shape.set_deferred(&"disabled", false)
	_sprite.play_backwards(&"opening")
	_sound.play()


# Connected in the Signals dock: the Sprite's animation_finished. Opening
# ends with the leaves folded back, and open shows the empty arch; closing
# (opening played backwards) ends on closed.
func _on_sprite_animation_finished() -> void:
	_sprite.play(&"open" if is_open else &"closed")


func _on_channel_changed(changed: StringName, on: bool) -> void:
	if changed == channel:
		set_open(on)


# Opened while the adventurer was away: open from the start, with teal
# glints to show that this is the door that changed.
func _open_at_once() -> void:
	is_open = true
	_shape.set_deferred(&"disabled", true)
	_sprite.play(&"open")
	_glints.show()
	_glints.play(&"secret")
```

`scripts/dungeon.gd`, which plays the jingle and shows the toast:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The dungeon: the scene the game plays in. It holds the adventurer, the HUD
## and the menus, and shows one room at a time. Holding them all, it is the
## one that connects them.

## Where the rooms' scenes are: each is named after its room.
const ROOM_PATH := "res://scenes/rooms/%s.tscn"
## How long the screen takes to go black between rooms, and to come back.
const FADE_TIME := 0.25
## Seconds between the adventurer falling and the end screen.
const LOSE_WAIT := 1.0
## Seconds between the treasure's lid going up and the end screen.
const WIN_WAIT := 1.5

## The room on show.
var room: Room

## The fade between two rooms, while it runs.
var _fade: Tween

@onready var _adventurer: Adventurer = $Adventurer
@onready var _black: ColorRect = $Fade/Black
@onready var _swish: AudioStreamPlayer = $Fade/Swish
@onready var _hud: Hud = $HUD
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _end_screen: EndScreen = $EndScreen
@onready var _music: AudioStreamPlayer = $Music
@onready var _lose_sound: AudioStreamPlayer = $LoseSound
@onready var _win_sound: AudioStreamPlayer = $WinSound
@onready var _secret_sound: AudioStreamPlayer = $SecretSound


func _ready() -> void:
	# The common parent wires its children. The adventurer only says what
	# happened to them, and the HUD and the end screen only show what they
	# are told: none of them knows the others are there. The dungeon holds
	# all three, so it can connect them.
	_adventurer.health_changed.connect(_hud.show_health)
	_adventurer.died.connect(_on_adventurer_died)
	# News from rooms the dungeon loads later, or never: a lever's channel
	# and the treasure come on the bus.
	Events.channel_changed.connect(_on_channel_changed)
	Events.treasure_found.connect(_on_treasure_found)
	# The hearts and the coins start as the save has them: a signal only
	# tells of changes.
	_hud.show_health(Game.health(), Game.MOST_HEALTH)
	_hud.show_coins(Game.coins())
	# The room and the way in that the run has reached: the hall's Start in a
	# new run, wherever the save says on Continue.
	_show_room(Game.room(), Game.entry())
	print("Signals and Event Bus ready: slot %d, the %s, %d of %d half hearts, %d coins" % [
			Saves.slot, Game.room(), Game.health(), Game.MOST_HEALTH, Game.coins()])


# Puts a room in the dungeon, with the adventurer at one of its entries.
func _show_room(room_name: String, entry: StringName) -> void:
	room = (load(ROOM_PATH % room_name) as PackedScene).instantiate() as Room
	add_child(room)
	# First in the Scene dock, so the room's floor is drawn under everything.
	move_child(room, 0)
	# Connected at run time: the room didn't exist until now, so nothing in
	# the editor could connect it.
	room.exit_requested.connect(_on_room_exit_requested)
	_adventurer.position = room.entry_position(entry)
	_adventurer.set_physics_process(true)
	Game.enter(room_name, entry)


func _on_adventurer_died() -> void:
	_end_run(_lose_sound, LOSE_WAIT, "Fallen", "The dungeon wins this time.")


func _on_channel_changed(_channel: StringName, on: bool) -> void:
	# The doors on the channel are in other rooms, out of sight: a jingle and
	# a toast say that something happened.
	if on:
		_secret_sound.play()
	Toast.show_message("Somewhere, a door opened." if on else "Somewhere, a door shut.")


func _on_treasure_found() -> void:
	# Calling down: the adventurer stands still while the jingle plays.
	_adventurer.set_physics_process(false)
	_end_run(_win_sound, WIN_WAIT, "Treasure!", "The vault is yours, and %d coins with it." % Game.coins())


# Ends the run, lost or won: a jingle, a moment to take it in, then the end
# screen, which pauses everything and leads back to the title.
func _end_run(jingle: AudioStreamPlayer, wait: float, heading: String, message: String) -> void:
	# No pausing from here on: a save now would keep a run that is over.
	_pause_menu.process_mode = Node.PROCESS_MODE_DISABLED
	_music.stop()
	jingle.play()
	await get_tree().create_timer(wait, false).timeout
	_end_screen.open(heading, message)


func _on_room_exit_requested(room_name: String, entry: StringName) -> void:
	# The adventurer stands still until the next room is in.
	_adventurer.set_physics_process(false)
	_swish.play()
	# One change at a time: if one is still running, stop it and start again
	# from here, or both would make a room.
	if _fade != null:
		_fade.kill()
	var old_room := room
	_fade = create_tween()
	_fade.tween_property(_black, ^"color:a", 1.0, FADE_TIME)
	_fade.tween_callback(old_room.queue_free)
	# tween_await (new in 4.7) holds the tween until a signal comes:
	# queue_free() frees the room only at the end of the frame, and it emits
	# tree_exited as it goes. Until then both rooms would be in the dungeon.
	_fade.tween_await(old_room.tree_exited).set_timeout(1.0)
	_fade.tween_callback(_show_room.bind(room_name, entry))
	_fade.tween_property(_black, ^"color:a", 0.0, FADE_TIME)
```

**Why it works:** a signal reaches only the nodes connected to it at the
moment it is emitted. While you stand in the crossing, the levers room
isn't loaded, so the vault door isn't there to hear the lever: the bus
alone would lose the news. `Game` is an autoload, always there, so it
listens too and keeps the channels that are on in `Saves.state`, the
dictionary a save writes. A door on a channel does both things: when its
room loads it asks `Game` how its channel stands, and while its room is in
it listens on the bus for changes. That is the rule for every bus: signals
carry changes, and something that lives on keeps the state. The names go
into the save as text, `String(channel)`, because a save is JSON and
loads back text.

**Screenshot:** ![events.gd in the Script screen: coin_collected, coins_changed and treasure_found, then the new channel_changed(channel: StringName, on: bool) under its own comment and @warning_ignore("unused_signal")](../../docs/img/07/step-20.png)

**Checkpoint:** press **F5** and choose **New Game > Slot 1**.

1. Go north to the levers room: a door with a round emblem shuts the
   right archway, and walking into it you stop.
2. Raise the gate and go through the store and the den to the crossing.
   Step through the ring when the spikes in front of you are down, stand
   beside the lever and press **interact**. The lever goes over, a jingle
   plays, and a toast says **Somewhere, a door opened.** Press **interact**
   again: **Somewhere, a door shut.** Press it once more to open the door
   again.

   ![The crossing: the adventurer stands inside the ring of spikes beside the lever, now pulled over, and a toast at the bottom says "Somewhere, a door opened."](../../docs/img/07/step-20-game.png)
3. Go back down through the den and the store to the levers room. The
   vault door stands open, with teal glints flashing in its archway. Walk
   up through it: the vault.

   ![The levers room: the vault door in the right archway stands open, the dark arch full of teal glints, and the adventurer stands below it, facing it](../../docs/img/07/step-20-game-found.png)
4. Pause, choose **Save**, then **Return to Title** and **Continue**. Go
   to the levers room: the vault door is still open.

**If it goes wrong:**

- *`Node not found: "Glints" (relative to "/root/Dungeon/Levers/VaultDoor").`*
  `door.gd` needs a `Glints` child in every door scene. Add it to
  `door.tscn` (item 2) and to `vault_door.tscn` too if you made the copy
  first.
- *The toast says the door opened, but the vault door is shut.* The two
  **Channel** values don't match: both must be `vault`, in the same case.
- *The vault door opens while you watch, but is shut again when you come
  back.* `Game` doesn't connect `Events.channel_changed`, so nothing
  remembers it; or the door doesn't ask `Game.is_channel_on()` in its
  `_ready()`.
- *Every door has teal glints on it all the time.* `Glints` still has
  **Visible** ticked: untick it in `door.tscn`, and in `vault_door.tscn`
  if it was copied before.
- *Pulling the levers room's levers shows the toast too.* They have a
  **Channel**: leave it empty on levers that only work their own room.

**Solution:** [solutions/step-20/](solutions/step-20/)

### Step 21: Saving the dungeon

**Goal:** make the dungeon remember the coins taken, the chests opened,
the pots broken and the levers left on, room by room, both while you walk
between rooms and in a save, with no id typed on anything.

**Nodes and settings:**

1. **The code.** Replace `scripts/game.gd`, `scripts/room.gd`,
   `scripts/chest.gd`, `scripts/lever.gd` and `scripts/gate.gd` with the
   code below and save all five. No scene changes: every coin, chest, pot
   and lever already has a name in its room, and that name is its id.
2. **Look at the levers room's order.** Open `levers.tscn`: `Lever1`,
   `Lever2` and `Lever3` stand above `Gate` in the Scene dock. Leave them
   there. Godot calls `_ready()` on the nodes in that order, children
   before their parent, so the levers know whether they are on before the
   gate counts them.

   ![The levers room in the Scene dock: Lever1, Lever2 and Lever3 boxed above Gate, which is boxed too, and the 2D view shows the three levers and the gate](../../docs/img/07/step-21-levers.png)

**Code:** `scripts/game.gd`, which names things and marks them:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the adventurer's health,
## the coins they carry, the room they are in with the way they came in, the
## channels that levers have turned on, and the things in the rooms that were
## taken, opened, broken or pulled. An autoload, reached as Game.

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The adventurer's health when full, in half hearts: three whole hearts.
const MOST_HEALTH := 6


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: full health, no coins, in the hall by the south wall.
	Saves.defaults = {"health": MOST_HEALTH, "coins": 0, "room": "hall", "entry": "Start",
			"channels": [], "marked": []}
	# Listening on the bus: a coin taken in any room is added up here, and
	# every lever's channel is remembered, for doors in rooms not loaded yet.
	Events.coin_collected.connect(add_coins)
	Events.channel_changed.connect(_on_channel_changed)


## The adventurer's health in half hearts, from 0 to MOST_HEALTH.
func health() -> int:
	# JSON has one kind of number, so a loaded save holds 6.0, not 6.
	return int(Saves.state.get("health", MOST_HEALTH))


## Sets the adventurer's health, kept between 0 and MOST_HEALTH.
func set_health(value: int) -> void:
	Saves.state["health"] = clampi(value, 0, MOST_HEALTH)


## The coins the adventurer carries.
func coins() -> int:
	return int(Saves.state.get("coins", 0))


## Adds coins to the ones the adventurer carries, and puts the new total
## on the bus.
func add_coins(value: int) -> void:
	Saves.state["coins"] = coins() + value
	Events.coins_changed.emit(coins())


## The room the adventurer is in, by its scene's name: "hall".
func room() -> String:
	return str(Saves.state.get("room", "hall"))


## The marker in that room where they came in: Start, North and the like.
func entry() -> StringName:
	return StringName(str(Saves.state.get("entry", "Start")))


## Whether a channel is on: the last lever pulled on it was pulled on.
func is_channel_on(channel: StringName) -> bool:
	# The names are kept as text: a save is JSON, and loads back "vault".
	var names: Array = Saves.state.get("channels", [])
	return names.has(String(channel))


## A name for a thing in a room that no other thing in the dungeon has: the
## room's file name, then the thing's path in that room, as
## "hall/Coins/Coin1". Nobody has to type an id. A thing made in code, such
## as a coin out of a pot, belongs to no scene file and gets "".
func id_of(node: Node) -> String:
	if node.owner == null:
		return ""
	var room_name := node.owner.scene_file_path.get_file().get_basename()
	return "%s/%s" % [room_name, node.owner.get_path_to(node)]


## Whether a thing was marked: a coin taken, a chest opened, a pot broken, a
## lever left on.
func is_marked(id: String) -> bool:
	var marked: Array = Saves.state.get("marked", [])
	return marked.has(id)


## Marks a thing, or unmarks it with on false: a lever pulled back off.
func mark(id: String, on := true) -> void:
	if id.is_empty():
		return
	var marked: Array = Saves.state.get("marked", [])
	marked.erase(id)
	if on:
		marked.append(id)
	Saves.state["marked"] = marked


## Records the room the adventurer has come into and the way they came in,
## so a save puts them back there.
func enter(room_name: String, entry_name: StringName) -> void:
	Saves.state["room"] = room_name
	Saves.state["entry"] = String(entry_name)


# Listening on the bus: a lever with a channel was pulled somewhere.
func _on_channel_changed(channel: StringName, on: bool) -> void:
	var names: Array = Saves.state.get("channels", [])
	names.erase(String(channel))
	if on:
		names.append(String(channel))
	Saves.state["channels"] = names
```

`scripts/room.gd`, which puts back what was marked and marks what
happens:

```gdscript
# SPDX-License-Identifier: MIT
class_name Room
extends Node2D
## A room of the dungeon: its tiles, the things in it, and the places where
## the adventurer comes in, the Marker2D nodes in Entries.

## Emitted when the adventurer steps into one of the room's doorways, with the
## room it leads to and the entry to come in by there.
signal exit_requested(room_name: String, entry: StringName)

## Emitted once, when the last slime in the room has died.
signal cleared

## The coin a chest or a pot gives.
const COIN_SCENE := preload("res://scenes/coin.tscn")
## How many coins come out of a chest.
const CHEST_COINS := 5
## Seconds the lid stays up before the first coin, between coins, and for a
## coin's hop to the floor.
const POP_WAIT := 0.3
const POP_GAP := 0.12
const POP_TIME := 0.25

## Shown when the last coin in the room is taken: one of the room's own
## chests, picked in the Inspector, or nothing.
@export var coin_reward: Chest

## How many of the room's coins are still there.
var _coins_left := 0
## How many of the room's slimes are still alive.
var _slimes_left := 0


func _ready() -> void:
	# The room connects every coin it holds to one function of its own: the
	# parent listens to its children. A coin taken on an earlier visit is
	# gone before the room is seen.
	for coin: Coin in find_children("*", "Coin"):
		var id := Game.id_of(coin)
		if Game.is_marked(id):
			coin.queue_free()
			continue
		coin.collected.connect(_on_coin_collected.bind(id))
		_coins_left += 1
	# Passing a signal up: each doorway's entered is connected straight to
	# the room's own exit_requested, which sends it on with the same values.
	for doorway: Doorway in find_children("*", "Doorway"):
		doorway.entered.connect(exit_requested.emit)
	# CONNECT_ONE_SHOT: the connection is removed after its first call. A
	# chest can be opened again and again; its coins come out the first time.
	# A chest opened on an earlier visit has given its coins: it is shown
	# open, and not connected at all.
	for chest: Chest in find_children("*", "Chest"):
		var id := Game.id_of(chest)
		if Game.is_marked(id):
			chest.open_at_once()
		else:
			chest.opened.connect(_on_chest_opened.bind(chest, id), CONNECT_ONE_SHOT)
	# CONNECT_DEFERRED: the call waits until the end of the frame. A pot
	# breaks while physics reports the bump, and adding an area, such as a
	# coin, before physics has finished makes Godot print an error.
	for pot: Pot in find_children("*", "Pot"):
		var id := Game.id_of(pot)
		if Game.is_marked(id):
			pot.queue_free()
			continue
		pot.broken.connect(_on_pot_broken.bind(id), CONNECT_DEFERRED)
	# Many signals into one: every slime's died goes to the same function,
	# which counts them down and emits one cleared for the room.
	for slime: Slime in find_children("*", "Slime"):
		slime.died.connect(_on_slime_died)
		_slimes_left += 1
	# Every coin was taken on an earlier visit: the reward is there already.
	if coin_reward != null and _coins_left == 0:
		coin_reward.show_at_once()


## Where the adventurer stands on coming in by `entry`, the name of one of
## the markers in Entries.
func entry_position(entry: StringName) -> Vector2:
	var marker := get_node_or_null(NodePath("Entries/" + entry)) as Marker2D
	if marker == null:
		push_warning("%s has no entry named %s" % [name, entry])
		return Vector2(160, 112)
	return marker.position


# The id comes from bind(): the signal's own value comes first.
func _on_coin_collected(_value: int, id: String) -> void:
	Game.mark(id)
	_coins_left -= 1
	if _coins_left == 0 and coin_reward != null:
		# Calling down: the room knows its own chest and tells it what to do.
		coin_reward.appear()


func _on_slime_died() -> void:
	_slimes_left -= 1
	if _slimes_left == 0:
		cleared.emit()


# A coroutine: each await hands control back to the game until its signal
# comes. The timers are made with process_always false, so they wait while the
# game is paused too.
func _on_chest_opened(chest: Chest, id: String) -> void:
	# Marked at once: leave the room while the coins come out, and they are
	# lost, but the chest stays opened.
	Game.mark(id)
	await get_tree().create_timer(POP_WAIT, false).timeout
	# The coins hop out of the chest one by one to a row in front of it.
	for i in CHEST_COINS:
		var coin := _drop_coin(chest.position + Vector2(0, -8))
		var to := chest.position + Vector2(-24 + i * 12, 20)
		var hop := coin.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		hop.tween_property(coin, ^"position", to, POP_TIME)
		await get_tree().create_timer(POP_GAP, false).timeout


func _on_pot_broken(at: Vector2, id: String) -> void:
	Game.mark(id)
	_drop_coin(at)


func _drop_coin(at: Vector2) -> Coin:
	var coin := COIN_SCENE.instantiate() as Coin
	coin.position = at
	add_child(coin)
	return coin
```

`scripts/chest.gd`, which can be shown at once, shut or open:

```gdscript
# SPDX-License-Identifier: MIT
class_name Chest
extends StaticBody2D
## A chest. Using it lifts the lid, and using it again shuts it. It can wait
## hidden until its room shows it.

## Emitted each time the lid is all the way up.
signal opened

## Hidden, and not in the way, until appear() is called.
@export var hidden_at_start := false

## Whether the lid is up, or going up.
var is_open := false

## True while the lid is moving: using the chest then does nothing.
var _moving := false

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _shape: CollisionShape2D = $Shape
@onready var _poof: AnimatedSprite2D = $Poof
@onready var _sound: AudioStreamPlayer2D = $Sound
@onready var _lid: AudioStreamPlayer2D = $Lid


func _ready() -> void:
	# A signal can be connected to any method of any object, a built-in one
	# included: when the puff of dust has played, it hides itself.
	_poof.animation_finished.connect(_poof.hide)
	if hidden_at_start:
		hide()
		_shape.disabled = true


## Shows the chest in a puff of dust, with a jingle.
func appear() -> void:
	show()
	# This may run while physics is reporting a touch (the last coin's), when
	# a shape can't be switched on, so it is switched on just after.
	_shape.set_deferred(&"disabled", false)
	_poof.show()
	_poof.play(&"poof")
	_sound.play()


## Shows the chest at once, with no dust and no jingle: it appeared on an
## earlier visit.
func show_at_once() -> void:
	show()
	_shape.set_deferred(&"disabled", false)


## Shows the chest with its lid up already: it was opened on an earlier
## visit.
func open_at_once() -> void:
	show_at_once()
	is_open = true
	_sprite.play(&"open")


# Connected in the Signals dock: Reach's used. A coroutine: at the await it
# hands control back to the game, and it goes on from there when the lid has
# finished moving.
func _on_reach_used() -> void:
	# A chest still waiting to appear, or one whose lid is moving, can't be
	# used.
	if not visible or _moving:
		return
	_moving = true
	is_open = not is_open
	if is_open:
		_sprite.play(&"opening")
	else:
		_sprite.play_backwards(&"opening")
	_lid.play()
	await _sprite.animation_finished
	_sprite.play(&"open" if is_open else &"closed")
	_moving = false
	if is_open:
		opened.emit()
```

`scripts/lever.gd`, which marks itself:

```gdscript
# SPDX-License-Identifier: MIT
class_name Lever
extends StaticBody2D
## A lever on the floor. Using it pulls it over, one way or the other. A
## lever with a channel also works doors anywhere in the dungeon.

## Emitted each time the lever is pulled: on is true when it is now on.
signal toggled(on: bool)

## A name shared with doors anywhere in the dungeon, such as vault: pulling
## the lever opens them or shuts them. Empty for a lever that only works
## things in its own room.
@export var channel: StringName

## Whether the lever is on.
var is_on := false

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _sound: AudioStreamPlayer2D = $Sound


func _ready() -> void:
	# The lever may have been pulled before this room was last left. A lever
	# on a channel shows how its channel stands; any other asks whether it
	# was marked. It is ready before its room, and before the gate below it
	# in the Scene dock, so they read the right is_on.
	if channel.is_empty():
		is_on = Game.is_marked(Game.id_of(self))
	else:
		is_on = Game.is_channel_on(channel)
	if is_on:
		_sprite.play(&"on")


# Connected in the Signals dock: Reach's used.
func _on_reach_used() -> void:
	is_on = not is_on
	_sprite.play(&"on" if is_on else &"off")
	_sound.play()
	toggled.emit(is_on)
	# News for the whole dungeon goes on the bus: the doors on this channel
	# may be in rooms that aren't even loaded. A lever with no channel
	# remembers itself: marked while on.
	if channel.is_empty():
		Game.mark(Game.id_of(self), is_on)
	else:
		Events.channel_changed.emit(channel, is_on)
```

`scripts/gate.gd`, which is up already when every lever is on:

```gdscript
# SPDX-License-Identifier: MIT
class_name Gate
extends StaticBody2D
## A portcullis in a north archway. It is up while every one of its levers
## is on, and down again as soon as one is off.

## The levers that raise the gate: pick them in the Inspector.
@export var levers: Array[Lever] = []

## Whether the gate is up, or going up.
var is_open := false

## Which of the levers are on, in the same order as levers.
var _on: Array[bool] = []

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _shape: CollisionShape2D = $Shape
@onready var _sound: AudioStreamPlayer2D = $Sound


func _ready() -> void:
	for i in levers.size():
		_on.append(levers[i].is_on)
		# Every lever sends the same toggled(on). bind(i) adds the lever's
		# place in the list to each call, after the signal's own value, so
		# one function can tell the levers apart.
		levers[i].toggled.connect(_on_lever_toggled.bind(i))
	# Every lever was left on, on an earlier visit: the gate is up already.
	if not _on.is_empty() and not _on.has(false):
		is_open = true
		_shape.disabled = true
		_sprite.play(&"open")


func _on_lever_toggled(on: bool, index: int) -> void:
	_on[index] = on
	_set_open(not _on.has(false))


func _set_open(open: bool) -> void:
	if open == is_open:
		return
	is_open = open
	# As the door: the shape follows once physics has finished its step.
	_shape.set_deferred(&"disabled", open)
	if open:
		_sprite.play(&"opening")
	else:
		_sprite.play_backwards(&"opening")
	_sound.play()


# Connected in the Signals dock: the Sprite's animation_finished.
func _on_sprite_animation_finished() -> void:
	_sprite.play(&"open" if is_open else &"closed")
```

**Why it works:** a room is made new from its scene each time you come
in, so anything that happened in it has to be kept somewhere that lives
on: `Saves.state`, the dictionary a save writes, which `Game` looks
after. To find a thing again next time it needs a name no other thing in
the dungeon has, and it has one already: its room's file name and its
path in that room, `hall/Coins/Coin2`. `Game.id_of()` builds it from the
node's `owner`, the root of the scene file it was saved in. The room
connects its things in `_ready()` as before, and now binds each id to the
connection with `bind()`, so the function that hears the signal knows
which thing to mark. The signal's own values come first, the bound ones
after.

**Screenshot:** ![game.gd in the Script screen: id_of(node) builds "room/path" from the node's owner, then is_marked(id) and mark(id, on := true) over Saves.state["marked"]](../../docs/img/07/step-21.png)

**Checkpoint:** press **F5** and choose **New Game > Slot 1**.

1. Take two of the hall's coins, step on the switch and go north to the
   levers room, then back down the stairs. The two coins you took are
   still gone. Take the other two: the chest appears. Go up and down once
   more: the chest is there at once, with no puff and no jingle.
2. In the levers room pull all three levers and go up through the gate to
   the store. Open the chest and take its coins, and break a pot. Go down
   to the levers room: the levers are on and the gate is up, as you left
   them.
3. Go back up: the chest stands open and the pot is gone. Press
   **interact** at the chest: the lid shuts; press it again: it opens,
   with no more coins.

   ![The store as you come back: the chest stands open, the first pot is gone and three pots are left, and the adventurer stands at the stairs](../../docs/img/07/step-21-game.png)
4. Pause, choose **Save**, then **Return to Title** and **Continue**: you
   are in the store, the chest open and the pot gone. Go down: the gate is
   up.

   ![The levers room after Continue: all three levers pulled over, the gate up in the left archway, and the adventurer below it](../../docs/img/07/step-21-game-gate.png)
5. Pull one lever back off, leave, and come back: that lever is off and
   the gate is down. The den's slimes come back each time, as they should:
   they aren't marked.

**If it goes wrong:**

- *The Debugger lists "Error calling from signal 'collected' to callable:
  'Node2D(room.gd)::_on_coin_collected': Method expected 2 argument(s), but
  called with 1."* The room still connects `collected` without
  `.bind(id)`, so the id the function now takes never comes.
- *All three levers come back on, but the gate is down.* `Gate` is above
  the levers in the Scene dock, so its `_ready()` ran first and counted
  them all off. Drag it below `Lever3`.
- *The coins you took come back, but only in some rooms.* `id_of()` must
  use the node's `owner`, not `Game.room()`: the room is made, and its
  `_ready()` runs, before the dungeon calls `Game.enter()` for it, so
  `Game.room()` is still the room you came from.
- *A coin out of a pot or a chest is gone when you come back for it.*
  That is how it should be: a coin made in code belongs to no scene file,
  so `id_of()` gives it `""` and it is never marked. Pick such coins up
  before you leave.
- *A save made before this step* loads fine: `load_run()` gives a missing
  key its value from `Saves.defaults`, so it starts with nothing marked.

**Solution:** [solutions/step-21/](solutions/step-21/)

### Step 22: When not to use a bus

**Goal:** audit every signal on the bus against one rule, and light the
den's torches with a group call instead of a wire to each one.

**Nodes and settings:**

1. **The audit.** Open the **Script** screen, choose **Search > Find in
   Files...**, type `Events.` in **Find**, leave **Folder** `res://` and
   the **gd** filter ticked, and click **Find...**.

   ![The Find in Files dialog: Events. typed in the Find box, boxed; Folder res://, the gd and gdshader filters ticked, and the Replace..., Find... and Cancel buttons](../../docs/img/07/step-22-find.png)

   The **Search Results** panel lists every line that emits on the bus or
   connects to it. Sort them into a table, one row per signal:

   | Signal | Emitted by | Heard by | Verdict |
   | --- | --- | --- | --- |
   | `coin_collected(value)` | `coin.gd`, in any room | `game.gd`, an autoload | bus: from any room to what lives on |
   | `coins_changed(total)` | `game.gd`, an autoload | `hud.gd`, in the dungeon | bus: the HUD doesn't know where coins come from |
   | `treasure_found` | `treasure.gd`, in the vault | `dungeon.gd` | bus: one listener, but in another scene, which loads the vault later |
   | `channel_changed(channel, on)` | `lever.gd`, in the crossing | `game.gd`, `door.gd` in any room, `dungeon.gd` | bus: many listeners, most of them in rooms not loaded |

   The rule: **no signal on the bus has one emitter and one listener in
   the same scene.** Such a pair can see each other in the Scene dock, so
   connect them there, or in their parent's code. Every row passes. The
   coin shows the other side: its room counts it through the coin's own
   `collected`, connected in the room's `_ready()`, not through the bus,
   because the room and its coins are one scene.

   ![The Search Results panel for Events.: 13 matches in 9 files, every line that emits on the bus or connects to it, grouped by file: treasure.gd, lever.gd, hud.gd, game.gd, events.gd, dungeon.gd and more](../../docs/img/07/step-22-search.png)
2. **Torches in a group.** Lighting every torch when the room is cleared
   has three possible wires. Step 15 used an editor connection for each
   torch: a third torch needs a third connection. The bus is tempting
   (`Events.room_cleared`, every torch listening), but it fails the audit:
   one emitter, `room.gd`, one listener, `torch.gd`, both in `den.tscn`.
   The third way is a group. Open `scenes/torch.tscn` and select its root,
   `Torch`. In the **Groups** tab, beside **Signals**, type `torches` and
   press **Enter** (or click **+**): the group is ticked under **Scene
   Groups**. Save. Every torch in every room is in it now (see the
   screenshot below the code).
3. **Unwire the torches.** Open `den.tscn`, select `Den`, and in the
   **Signals** tab unfold `cleared`. Right-click the row
   `Torch1 :: light()` and choose **Disconnect**; do the same for
   `Torch2 :: light()`. The door and the sound stay connected: each is
   one node, wired once. Save.

   ![The den with its root selected: in the Scene dock Door, Torch1, Torch2 and ClearSound are boxed, the torches showing the group icon; in the Signals tab cleared is unfolded, and only Door :: open() and ClearSound :: play() hang under it, boxed](../../docs/img/07/step-22-den.png)
4. **The group call.** Replace `scripts/room.gd` and `scripts/torch.gd`
   with the code below and save them.

**Code:** `scripts/room.gd`, which lights the torches when it is cleared:

```gdscript
# SPDX-License-Identifier: MIT
class_name Room
extends Node2D
## A room of the dungeon: its tiles, the things in it, and the places where
## the adventurer comes in, the Marker2D nodes in Entries.

## Emitted when the adventurer steps into one of the room's doorways, with the
## room it leads to and the entry to come in by there.
signal exit_requested(room_name: String, entry: StringName)

## Emitted once, when the last slime in the room has died.
signal cleared

## The coin a chest or a pot gives.
const COIN_SCENE := preload("res://scenes/coin.tscn")
## How many coins come out of a chest.
const CHEST_COINS := 5
## Seconds the lid stays up before the first coin, between coins, and for a
## coin's hop to the floor.
const POP_WAIT := 0.3
const POP_GAP := 0.12
const POP_TIME := 0.25

## Shown when the last coin in the room is taken: one of the room's own
## chests, picked in the Inspector, or nothing.
@export var coin_reward: Chest

## How many of the room's coins are still there.
var _coins_left := 0
## How many of the room's slimes are still alive.
var _slimes_left := 0


func _ready() -> void:
	# The room connects every coin it holds to one function of its own: the
	# parent listens to its children. A coin taken on an earlier visit is
	# gone before the room is seen.
	for coin: Coin in find_children("*", "Coin"):
		var id := Game.id_of(coin)
		if Game.is_marked(id):
			coin.queue_free()
			continue
		coin.collected.connect(_on_coin_collected.bind(id))
		_coins_left += 1
	# Passing a signal up: each doorway's entered is connected straight to
	# the room's own exit_requested, which sends it on with the same values.
	for doorway: Doorway in find_children("*", "Doorway"):
		doorway.entered.connect(exit_requested.emit)
	# CONNECT_ONE_SHOT: the connection is removed after its first call. A
	# chest can be opened again and again; its coins come out the first time.
	# A chest opened on an earlier visit has given its coins: it is shown
	# open, and not connected at all.
	for chest: Chest in find_children("*", "Chest"):
		var id := Game.id_of(chest)
		if Game.is_marked(id):
			chest.open_at_once()
		else:
			chest.opened.connect(_on_chest_opened.bind(chest, id), CONNECT_ONE_SHOT)
	# CONNECT_DEFERRED: the call waits until the end of the frame. A pot
	# breaks while physics reports the bump, and adding an area, such as a
	# coin, before physics has finished makes Godot print an error.
	for pot: Pot in find_children("*", "Pot"):
		var id := Game.id_of(pot)
		if Game.is_marked(id):
			pot.queue_free()
			continue
		pot.broken.connect(_on_pot_broken.bind(id), CONNECT_DEFERRED)
	# Many signals into one: every slime's died goes to the same function,
	# which counts them down and emits one cleared for the room.
	for slime: Slime in find_children("*", "Slime"):
		slime.died.connect(_on_slime_died)
		_slimes_left += 1
	# Every coin was taken on an earlier visit: the reward is there already.
	if coin_reward != null and _coins_left == 0:
		coin_reward.show_at_once()


## Where the adventurer stands on coming in by `entry`, the name of one of
## the markers in Entries.
func entry_position(entry: StringName) -> Vector2:
	var marker := get_node_or_null(NodePath("Entries/" + entry)) as Marker2D
	if marker == null:
		push_warning("%s has no entry named %s" % [name, entry])
		return Vector2(160, 112)
	return marker.position


# The id comes from bind(): the signal's own value comes first.
func _on_coin_collected(_value: int, id: String) -> void:
	Game.mark(id)
	_coins_left -= 1
	if _coins_left == 0 and coin_reward != null:
		# Calling down: the room knows its own chest and tells it what to do.
		coin_reward.appear()


func _on_slime_died() -> void:
	_slimes_left -= 1
	if _slimes_left == 0:
		cleared.emit()
		# A group call: every node in the group torches gets light() called,
		# however many there are, with no wire to any of them. It reaches the
		# whole tree, and the dungeon holds one room at a time: these are the
		# room's own torches.
		get_tree().call_group(&"torches", &"light")


# A coroutine: each await hands control back to the game until its signal
# comes. The timers are made with process_always false, so they wait while the
# game is paused too.
func _on_chest_opened(chest: Chest, id: String) -> void:
	# Marked at once: leave the room while the coins come out, and they are
	# lost, but the chest stays opened.
	Game.mark(id)
	await get_tree().create_timer(POP_WAIT, false).timeout
	# The coins hop out of the chest one by one to a row in front of it.
	for i in CHEST_COINS:
		var coin := _drop_coin(chest.position + Vector2(0, -8))
		var to := chest.position + Vector2(-24 + i * 12, 20)
		var hop := coin.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		hop.tween_property(coin, ^"position", to, POP_TIME)
		await get_tree().create_timer(POP_GAP, false).timeout


func _on_pot_broken(at: Vector2, id: String) -> void:
	Game.mark(id)
	_drop_coin(at)


func _drop_coin(at: Vector2) -> Coin:
	var coin := COIN_SCENE.instantiate() as Coin
	coin.position = at
	add_child(coin)
	return coin
```

`scripts/torch.gd`, which only says it is in a group:

```gdscript
# SPDX-License-Identifier: MIT
class_name Torch
extends AnimatedSprite2D
## A torch on a wall. It burns once it is lit. Every torch is in the group
## torches, so a room lights all of its torches with one group call.


## Lights the torch.
func light() -> void:
	play(&"lit")
```

**Why it works:** `get_tree().call_group(&"torches", &"light")` calls
`light()` on every node in the group `torches`, wherever it is in the
tree, so the room needs no wire to any torch, and a torch added later is
lit with the others. A group reaches the whole tree, not one scene; here
that is the same thing, as the dungeon holds one room at a time. Each wire
has a job. Use this table to pick one:

| The news | The wire |
| --- | --- |
| something happened to a node, and the node itself cares | its own script, connected in the **Signals** tab |
| many children of one kind, and their parent cares | the parent connects them in `_ready()` |
| a node beside another in the same scene | an editor connection between siblings |
| many alike, and the listener must tell them apart | `bind()` |
| two siblings that don't know each other | the common parent wires them |
| the same call for every node of a kind | a group call |
| crossing scenes, or many listeners not loaded yet | the bus |
| wait for something to end | `await` |

**Screenshot:** ![The torch's scene with its root selected: the Groups tab is open, and the group torches is boxed, ticked under Scene Groups](../../docs/img/07/step-22.png)

**Checkpoint:** press **F5**, choose **New Game > Slot 1**, and go to the
den (the hall, the levers room, the store, then east).

1. Pop the four slimes: the door opens, the clear jingle plays, and both
   torches flare up, as before.

   ![The den cleared: the door at the top stands open, the torches either side of it burn, and the adventurer stands in the middle with no slimes left](../../docs/img/07/step-22-game.png)
2. Close the game. Open `den.tscn`, drag `scenes/torch.tscn` onto `Den`
   and set its **Position** to (96, 48). Play again and clear the den: all
   three torches light, with no new wire. Delete the third torch again
   and save.

**If it goes wrong:**

- *The torches stay dark, and the Debugger shows nothing.* A group call
  to a group with no members does nothing, silently. `torches` isn't
  ticked in `torch.tscn`, or it is spelt differently there and in
  `room.gd` (`torch`, `Torches`).
- *Only one of the torches lights.* The group was added to `Torch1` in
  `den.tscn`, an instance, so only that torch has it. Take it off there
  and add it to the root of `torch.tscn`, so every torch has it.
- *The Search Results panel is empty.* **Find in Files** looks only in
  the **Folder** given and in files whose filter is ticked: `res://`, with
  **gd** ticked.

**Solution:** [solutions/step-22/](solutions/step-22/)

### Step 23: Seeing the signals

**Goal:** add an event log that F3 or the controller's **Back** button
shows over the game: every signal on the bus as it goes by, with its
values, and every wire in the room on show.

**Nodes and settings:**

1. **The action.** In **Project > Project Settings > Input Map** add an
   action `show_events`. Give it the key **F3** and
   **Joypad Button 4** (Back, Sony Select, Xbox Back, Nintendo −). It is a tool for you, not a
   control for the player, so it isn't added to the Controls screen.

   ![Project Settings' Input Map with the new show_events action boxed: F3 (Physical) and Joypad Button 4 under it](../../docs/img/07/step-23-input.png)
2. **The script.** Right-click `scripts`, **Create New > Script...**,
   **Inherits** `CanvasLayer`, **Path** `res://scripts/event_log.gd`, and
   fill it with the code below.
3. **The scene.** **Scene > New Scene**, **Other Node**, a **CanvasLayer**
   named `EventLog`:
   - **Layer** 30, over the HUD (1) and the toast (20);
   - untick **Visible**: F3 shows it;
   - under **Node > Process**, **Mode** `Always`, so F3 works while the
     game is paused too;
   - attach `scripts/event_log.gd`.

   Give it three children:
   - a **ColorRect** named `Back`: **Anchors Preset** `Full Rect`,
     **Color** `0d0a1aeb` (nearly black, a little see-through), and under
     **Mouse**, **Filter** `Ignore`;
   - a **Label** named `Bus`: **Position** (4, 2), **Size** (312, 60),
     **Theme** `assets/ui/ui_kit.tres`, **Font Color** `ffdb73` and
     **Line Spacing** −1 under **Theme Overrides**, **Clip Text** on,
     **Max Lines Visible** 6;
   - a **Label** named `Wires`: **Position** (4, 66), **Size** (312, 112),
     the same **Theme**, **Line Spacing** −1, **Clip Text** on, **Max Lines
     Visible** 11.

   Save it as `res://scenes/event_log.tscn`.

   ![The event log's scene with EventLog selected: EventLog, Bus and Wires are boxed in the Scene dock, and the Inspector boxes Layer 30, Visible unticked and Process Mode Always](../../docs/img/07/step-23-scene.png)
4. **The log in the dungeon.** Open `dungeon.tscn` and drag
   `scenes/event_log.tscn` onto `Dungeon`. Replace `scripts/dungeon.gd`
   with the code below and save.

**Code:** `scripts/event_log.gd`, the log:

```gdscript
# SPDX-License-Identifier: MIT
class_name EventLog
extends CanvasLayer
## A developer's view of the signals. F3, or Back on a controller, shows it:
## at the top, the last signals on the bus, each with its values and the
## time it went by; below, the wires in the room on show, counted.

## How many of the bus's signals are shown.
const MOST_LINES := 5

## The bus's last signals, oldest first.
var _lines: PackedStringArray = []
## The room on show, whose wires are listed.
var _room: Node

@onready var _bus: Label = $Bus
@onready var _wires: Label = $Wires


func _ready() -> void:
	# One function hears every signal on the bus. The bus's own script lists
	# them, so a signal added to events.gd later is logged with no new code.
	# bind() adds the signal's name after the signal's own values.
	for info: Dictionary in (Events.get_script() as Script).get_script_signal_list():
		var signal_name: StringName = info["name"]
		Events.connect(signal_name, _on_bus_signal.bind(signal_name))
	_show_bus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"show_events"):
		visible = not visible
		_show_wires()
		get_viewport().set_input_as_handled()


## Lists the wires in a room: the dungeon calls it with each room it shows.
func show_room(room: Node) -> void:
	_room = room
	_show_wires()


# Variadic: ...args takes as many values as it is given, so one function can
# hear treasure_found with none, coin_collected with one, channel_changed
# with two. The last one is the name bind() added.
func _on_bus_signal(...args: Array) -> void:
	var signal_name: StringName = args.pop_back()
	var values := PackedStringArray()
	for value: Variant in args:
		values.append(str(value))
	var seconds := Time.get_ticks_msec() / 1000.0
	_lines.append("%6.1f  %s(%s)" % [seconds, signal_name, ", ".join(values)])
	if _lines.size() > MOST_LINES:
		_lines.remove_at(0)
	_show_bus()


func _show_bus() -> void:
	_bus.text = "BUS\n" + "\n".join(_lines)


func _show_wires() -> void:
	if not visible or not is_instance_valid(_room):
		return
	# Every connection from the room or anything in it, as "Coin.collected >
	# Hall._on_coin_collected", with how many there are of each.
	var counts: Dictionary[String, int] = {}
	var nodes: Array[Node] = [_room]
	nodes.append_array(_room.find_children("*", "", true, false))
	for node in nodes:
		for info: Dictionary in node.get_signal_list():
			for connection: Dictionary in node.get_signal_connection_list(info["name"]):
				var callable: Callable = connection["callable"]
				var target := callable.get_object() as Node
				# Left out: the engine's own wiring, whose methods have "::" in
				# their names, and a node's signal into its own script.
				if "::" in callable.get_method() or target == node:
					continue
				# A doorway's entered goes straight into its room's
				# exit_requested.emit (step 11): a signal's emit has no object,
				# and the engine doesn't say whose signal it is.
				var to := _kind(target) if target != null else "(a signal)"
				var line := "%s.%s > %s.%s" % [_kind(node), info["name"], to, callable.get_method()]
				counts[line] = counts.get(line, 0) + 1
	var lines := PackedStringArray(["WIRES IN " + String(_room.name).to_upper()])
	for line in counts:
		lines.append(line + (" x%d" % counts[line] if counts[line] > 1 else ""))
	_wires.text = "\n".join(lines)


# A node's name without the number on the end: Coin1, Coin2 and Coin3 are
# all a Coin.
func _kind(node: Node) -> String:
	return String(node.name).rstrip("0123456789")
```

`scripts/dungeon.gd`, which tells the log about each room:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The dungeon: the scene the game plays in. It holds the adventurer, the HUD
## and the menus, and shows one room at a time. Holding them all, it is the
## one that connects them.

## Where the rooms' scenes are: each is named after its room.
const ROOM_PATH := "res://scenes/rooms/%s.tscn"
## How long the screen takes to go black between rooms, and to come back.
const FADE_TIME := 0.25
## Seconds between the adventurer falling and the end screen.
const LOSE_WAIT := 1.0
## Seconds between the treasure's lid going up and the end screen.
const WIN_WAIT := 1.5

## The room on show.
var room: Room

## The fade between two rooms, while it runs.
var _fade: Tween

@onready var _adventurer: Adventurer = $Adventurer
@onready var _black: ColorRect = $Fade/Black
@onready var _swish: AudioStreamPlayer = $Fade/Swish
@onready var _hud: Hud = $HUD
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _end_screen: EndScreen = $EndScreen
@onready var _music: AudioStreamPlayer = $Music
@onready var _lose_sound: AudioStreamPlayer = $LoseSound
@onready var _win_sound: AudioStreamPlayer = $WinSound
@onready var _secret_sound: AudioStreamPlayer = $SecretSound
@onready var _event_log: EventLog = $EventLog


func _ready() -> void:
	# The common parent wires its children. The adventurer only says what
	# happened to them, and the HUD and the end screen only show what they
	# are told: none of them knows the others are there. The dungeon holds
	# all three, so it can connect them.
	_adventurer.health_changed.connect(_hud.show_health)
	_adventurer.died.connect(_on_adventurer_died)
	# News from rooms the dungeon loads later, or never: a lever's channel
	# and the treasure come on the bus.
	Events.channel_changed.connect(_on_channel_changed)
	Events.treasure_found.connect(_on_treasure_found)
	# The hearts and the coins start as the save has them: a signal only
	# tells of changes.
	_hud.show_health(Game.health(), Game.MOST_HEALTH)
	_hud.show_coins(Game.coins())
	# The room and the way in that the run has reached: the hall's Start in a
	# new run, wherever the save says on Continue.
	_show_room(Game.room(), Game.entry())
	print("Signals and Event Bus ready: slot %d, the %s, %d of %d half hearts, %d coins" % [
			Saves.slot, Game.room(), Game.health(), Game.MOST_HEALTH, Game.coins()])


# Puts a room in the dungeon, with the adventurer at one of its entries.
func _show_room(room_name: String, entry: StringName) -> void:
	room = (load(ROOM_PATH % room_name) as PackedScene).instantiate() as Room
	add_child(room)
	# First in the Scene dock, so the room's floor is drawn under everything.
	move_child(room, 0)
	# Connected at run time: the room didn't exist until now, so nothing in
	# the editor could connect it.
	room.exit_requested.connect(_on_room_exit_requested)
	# Calling down: the event log lists the new room's wires, the one just
	# made to the dungeon among them.
	_event_log.show_room(room)
	_adventurer.position = room.entry_position(entry)
	_adventurer.set_physics_process(true)
	Game.enter(room_name, entry)


func _on_adventurer_died() -> void:
	_end_run(_lose_sound, LOSE_WAIT, "Fallen", "The dungeon wins this time.")


func _on_channel_changed(_channel: StringName, on: bool) -> void:
	# The doors on the channel are in other rooms, out of sight: a jingle and
	# a toast say that something happened.
	if on:
		_secret_sound.play()
	Toast.show_message("Somewhere, a door opened." if on else "Somewhere, a door shut.")


func _on_treasure_found() -> void:
	# Calling down: the adventurer stands still while the jingle plays.
	_adventurer.set_physics_process(false)
	_end_run(_win_sound, WIN_WAIT, "Treasure!", "The vault is yours, and %d coins with it." % Game.coins())


# Ends the run, lost or won: a jingle, a moment to take it in, then the end
# screen, which pauses everything and leads back to the title.
func _end_run(jingle: AudioStreamPlayer, wait: float, heading: String, message: String) -> void:
	# No pausing from here on: a save now would keep a run that is over.
	_pause_menu.process_mode = Node.PROCESS_MODE_DISABLED
	_music.stop()
	jingle.play()
	await get_tree().create_timer(wait, false).timeout
	_end_screen.open(heading, message)


func _on_room_exit_requested(room_name: String, entry: StringName) -> void:
	# The adventurer stands still until the next room is in.
	_adventurer.set_physics_process(false)
	_swish.play()
	# One change at a time: if one is still running, stop it and start again
	# from here, or both would make a room.
	if _fade != null:
		_fade.kill()
	var old_room := room
	_fade = create_tween()
	_fade.tween_property(_black, ^"color:a", 1.0, FADE_TIME)
	_fade.tween_callback(old_room.queue_free)
	# tween_await (new in 4.7) holds the tween until a signal comes:
	# queue_free() frees the room only at the end of the frame, and it emits
	# tree_exited as it goes. Until then both rooms would be in the dungeon.
	_fade.tween_await(old_room.tree_exited).set_timeout(1.0)
	_fade.tween_callback(_show_room.bind(room_name, entry))
	_fade.tween_property(_black, ^"color:a", 0.0, FADE_TIME)
```

**Why it works:** a script's `get_script_signal_list()` lists only the
signals it declares, so the log finds the bus's four (`get_signal_list()`
would add the ones every Node has, such as `ready`). It connects every one
of them to the same function, with the signal's name added by `bind()`.
That function is **variadic**: `...args` gathers however many values it
is called with into one Array, none for `treasure_found`, two for
`channel_changed`, so one function fits signals of any shape. The wires
come from the other side: `get_signal_connection_list()` gives every
connection made from a signal, by the editor or by code, and the log asks
each node in the room for each of its signals. Watch the order when you
take a coin: `coins_changed` comes before `coin_collected`. A signal calls
its connections in the order they were made: `Game` connected first, and
its `add_coins()` emits `coins_changed` before the log hears the coin. The
doorways show as `(a signal).emit`: their `entered` goes straight into
the room's `exit_requested.emit` (step 11), and a signal's `emit` has no
object for the log to name.

**Screenshot:** ![event_log.gd in the Script screen: the comment on variadic functions, then func _on_bus_signal(...args: Array), which pops the signal's name off the end and writes the values](../../docs/img/07/step-23.png)

**Checkpoint:** press **F5** and choose **New Game > Slot 1**.

1. Press **F3**: the screen darkens, **BUS** is empty, and **WIRES IN
   HALL** lists the hall's wires, `Coin.collected > Hall._on_coin_collected
   x4` among them. Press **F3** again to hide it.
2. Take a coin and press **F3**: the bus shows `coins_changed(1)` and
   `coin_collected(1)`, with the seconds since the game started, and the
   coins line now ends in `x3`: the taken coin is gone, and its wire with
   it.

   ![The hall under the event log: BUS shows coins_changed(1) and coin_collected(1), and WIRES IN HALL lists Hall.exit_requested, Coin.collected x3, Sparkle.animation_finished x3, Chest.opened, Reach.used, the door's sprite and timer, Switch.toggled > Door.set_open and North.entered > (a signal).emit](../../docs/img/07/step-23-game.png)
3. On a controller, **Back** shows and hides it the same way.
4. Go through to the crossing and pull the lever, then come back to the
   levers room and press **F3**: `channel_changed(vault, true)` is on the
   bus, and the wires are the levers room's: three levers into the gate.

   ![The levers room under the event log: BUS shows channel_changed(vault, true), and WIRES IN LEVERS lists Levers.exit_requested, three doorways, Lever.toggled > Gate._on_lever_toggled x3, Reach.used x3 and the gate's and vault door's sprites and timer](../../docs/img/07/step-23-game-levers.png)

**If it goes wrong:**

- *The Debugger lists "Error calling from signal 'coin_collected' to
  callable: 'CanvasLayer(event_log.gd)::_on_bus_signal': Method expected 1
  argument(s), but called with 2."* The three dots are missing:
  `func _on_bus_signal(...args: Array)`, not `(args: Array)`.
- *F3 does nothing.* The action isn't named `show_events` in the Input
  Map, or the dungeon has no `EventLog`.
- *The bus fills, but WIRES is empty.* The dungeon doesn't call
  `_event_log.show_room(room)` in `_show_room()`.
- *The log shows behind the toast or the HUD.* Its **Layer** is too low:
  30 puts it over both.

**Solution:** [solutions/step-23/](solutions/step-23/)

### Step 24: Every room runs on its own

**Goal:** make every room playable on its own with **F6**, with a stand-in
adventurer and HUD, which proves that no room reaches into the dungeon.

**Nodes and settings:**

1. **The code.** Replace `scripts/room.gd` with the code below and save.
   No scene changes: every room already has `room.gd` and an `Entries`
   node, and the stand-ins are the adventurer's and the HUD's own scenes.
2. **Play a room alone.** Open `scenes/rooms/hall.tscn` and press **F6**,
   or click **Run Current Scene** at the top right. Close the game, then do
   the same for each of the other five rooms.

   ![The hall open in the editor, with the Run Current Scene button boxed at the top right, beside Run Project](../../docs/img/07/step-24-f6.png)

**Code:** `scripts/room.gd`, which brings stand-ins when it runs alone:

```gdscript
# SPDX-License-Identifier: MIT
class_name Room
extends Node2D
## A room of the dungeon: its tiles, the things in it, and the places where
## the adventurer comes in, the Marker2D nodes in Entries.

## Emitted when the adventurer steps into one of the room's doorways, with the
## room it leads to and the entry to come in by there.
signal exit_requested(room_name: String, entry: StringName)

## Emitted once, when the last slime in the room has died.
signal cleared

## The coin a chest or a pot gives.
const COIN_SCENE := preload("res://scenes/coin.tscn")
## The stand-ins a room brings when it runs on its own (F6).
const STAND_IN_ADVENTURER := preload("res://scenes/adventurer.tscn")
const STAND_IN_HUD := preload("res://scenes/hud.tscn")
## How many coins come out of a chest.
const CHEST_COINS := 5
## Seconds the lid stays up before the first coin, between coins, and for a
## coin's hop to the floor.
const POP_WAIT := 0.3
const POP_GAP := 0.12
const POP_TIME := 0.25

## Shown when the last coin in the room is taken: one of the room's own
## chests, picked in the Inspector, or nothing.
@export var coin_reward: Chest

## How many of the room's coins are still there.
var _coins_left := 0
## How many of the room's slimes are still alive.
var _slimes_left := 0


func _ready() -> void:
	# The room connects every coin it holds to one function of its own: the
	# parent listens to its children. A coin taken on an earlier visit is
	# gone before the room is seen.
	for coin: Coin in find_children("*", "Coin"):
		var id := Game.id_of(coin)
		if Game.is_marked(id):
			coin.queue_free()
			continue
		coin.collected.connect(_on_coin_collected.bind(id))
		_coins_left += 1
	# Passing a signal up: each doorway's entered is connected straight to
	# the room's own exit_requested, which sends it on with the same values.
	for doorway: Doorway in find_children("*", "Doorway"):
		doorway.entered.connect(exit_requested.emit)
	# CONNECT_ONE_SHOT: the connection is removed after its first call. A
	# chest can be opened again and again; its coins come out the first time.
	# A chest opened on an earlier visit has given its coins: it is shown
	# open, and not connected at all.
	for chest: Chest in find_children("*", "Chest"):
		var id := Game.id_of(chest)
		if Game.is_marked(id):
			chest.open_at_once()
		else:
			chest.opened.connect(_on_chest_opened.bind(chest, id), CONNECT_ONE_SHOT)
	# CONNECT_DEFERRED: the call waits until the end of the frame. A pot
	# breaks while physics reports the bump, and adding an area, such as a
	# coin, before physics has finished makes Godot print an error.
	for pot: Pot in find_children("*", "Pot"):
		var id := Game.id_of(pot)
		if Game.is_marked(id):
			pot.queue_free()
			continue
		pot.broken.connect(_on_pot_broken.bind(id), CONNECT_DEFERRED)
	# Many signals into one: every slime's died goes to the same function,
	# which counts them down and emits one cleared for the room.
	for slime: Slime in find_children("*", "Slime"):
		slime.died.connect(_on_slime_died)
		_slimes_left += 1
	# Every coin was taken on an earlier visit: the reward is there already.
	if coin_reward != null and _coins_left == 0:
		coin_reward.show_at_once()
	# Run on its own with F6, the room is the game's current scene, and no
	# dungeon is there to bring the adventurer and the HUD: the room brings
	# stand-ins. In the dungeon, the dungeon is the current scene.
	if get_tree().current_scene == self:
		_add_stand_ins()


## Where the adventurer stands on coming in by `entry`, the name of one of
## the markers in Entries.
func entry_position(entry: StringName) -> Vector2:
	var marker := get_node_or_null(NodePath("Entries/" + entry)) as Marker2D
	if marker == null:
		push_warning("%s has no entry named %s" % [name, entry])
		return Vector2(160, 112)
	return marker.position


# The id comes from bind(): the signal's own value comes first.
func _on_coin_collected(_value: int, id: String) -> void:
	Game.mark(id)
	_coins_left -= 1
	if _coins_left == 0 and coin_reward != null:
		# Calling down: the room knows its own chest and tells it what to do.
		coin_reward.appear()


func _on_slime_died() -> void:
	_slimes_left -= 1
	if _slimes_left == 0:
		cleared.emit()
		# A group call: every node in the group torches gets light() called,
		# however many there are, with no wire to any of them. It reaches the
		# whole tree, and the dungeon holds one room at a time: these are the
		# room's own torches.
		get_tree().call_group(&"torches", &"light")


# A coroutine: each await hands control back to the game until its signal
# comes. The timers are made with process_always false, so they wait while the
# game is paused too.
func _on_chest_opened(chest: Chest, id: String) -> void:
	# Marked at once: leave the room while the coins come out, and they are
	# lost, but the chest stays opened.
	Game.mark(id)
	await get_tree().create_timer(POP_WAIT, false).timeout
	# The coins hop out of the chest one by one to a row in front of it.
	for i in CHEST_COINS:
		var coin := _drop_coin(chest.position + Vector2(0, -8))
		var to := chest.position + Vector2(-24 + i * 12, 20)
		var hop := coin.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		hop.tween_property(coin, ^"position", to, POP_TIME)
		await get_tree().create_timer(POP_GAP, false).timeout


func _on_pot_broken(at: Vector2, id: String) -> void:
	Game.mark(id)
	_drop_coin(at)


# An adventurer at the room's first entry and a HUD, wired as the dungeon
# wires them. The doorways lead nowhere: a toast says where they would.
func _add_stand_ins() -> void:
	var adventurer := STAND_IN_ADVENTURER.instantiate() as Adventurer
	adventurer.position = (get_node("Entries").get_child(0) as Marker2D).position
	add_child(adventurer)
	var hud := STAND_IN_HUD.instantiate() as Hud
	add_child(hud)
	adventurer.health_changed.connect(hud.show_health)
	hud.show_health(Game.health(), Game.MOST_HEALTH)
	hud.show_coins(Game.coins())
	exit_requested.connect(_on_exit_requested_alone)


func _on_exit_requested_alone(room_name: String, entry: StringName) -> void:
	Toast.show_message("This way leads to the %s (%s)." % [room_name, entry])


func _drop_coin(at: Vector2) -> Coin:
	var coin := COIN_SCENE.instantiate() as Coin
	coin.position = at
	add_child(coin)
	return coin
```

**Why it works:** **F6** runs the scene open in the editor as the whole
game, so `get_tree().current_scene` is the room itself. In the dungeon it
is the dungeon, and the room is only one of its children. The autoloads
are there either way (`Game`, `Events`, `Saves`, `Toast`), so everything a
room does through them still works alone: the coin still goes on the bus,
`Game` still adds it up, and the stand-in HUD hears `coins_changed` as the
real one does. What the room can't have alone is anything it would find by
a path, so every room passing this check is the proof that none uses one.
The stand-ins are wired the way the dungeon wires the real ones: the room
connects the adventurer's `health_changed` to the HUD, as the common
parent of both. The test for this step also scans every script for paths
that leave its own scene (`"/root/`, `"../`, `get_parent()`) and finds
none.

**Screenshot:** ![room.gd in the Script screen: the comment on stand-ins, then _add_stand_ins(), which makes an adventurer at the first entry and a HUD, connects health_changed to show_health and shows the health and coins](../../docs/img/07/step-24.png)

**Checkpoint:** open `scenes/rooms/hall.tscn` and press **F6**.

1. The hall runs with the adventurer at the south wall and the hearts and
   coins at the top. Take a coin: the count says 1.
2. Step on the switch and walk up through the door into the archway: a
   toast says **This way leads to the levers (South).** The hall stays,
   and the adventurer can walk on, as nobody stops them: no dungeon is
   running to fade out and load the next room.

   ![The hall run on its own: the adventurer stands in the open north archway, the coin count says 1, and a toast at the bottom says "This way leads to the levers (South)."](../../docs/img/07/step-24-game.png)
3. Close the game, open `den.tscn` and press **F6**: the slimes hop, and a
   bite takes half a heart off the stand-in HUD. Clear the den: the door
   opens and the torches light.

   ![The den run on its own: four slimes, the adventurer at the west entry, and one heart of three gone](../../docs/img/07/step-24-game-den.png)
4. Do the same for the levers room, the store, the crossing and the vault:
   none of them lists an error in the **Debugger**.
5. Press **F5**: the game plays as before, with one adventurer and one
   HUD. The rooms add stand-ins only when they are the current scene.

**If it goes wrong:**

- *Two adventurers in the dungeon, or two rows of hearts.* The check
  `get_tree().current_scene == self` is missing, so every room adds
  stand-ins, in the dungeon too.
- *F6 shows the room, but no adventurer.* F6 was pressed with another
  scene's tab open, or `_add_stand_ins()` isn't called from `_ready()`.
- *The Debugger lists "Cannot call method 'get_child_count' on a null
  value" in `hud.gd`.* `show_health()` was called before the HUD was added
  to the room: its `@onready` variables are only set by `add_child()`.
- *A room lists "Node not found" when run alone.* One of its scripts
  still reaches into the dungeon by a path, as the coin did in step 17.
  Give it a signal, or put the news on the bus.

**Solution:** [solutions/step-24/](solutions/step-24/)

## Part 4: couch-friendly menus

A console game is played from a sofa, with a controller and no mouse, on
a screen across the room. The shell's menus already answer the keyboard,
a controller and the mouse alike. Part 4 makes them pleasant from the
couch: a pointer that shows where you are, no menu you can get stuck in,
and a way to type a name with nothing but a controller. This part changes
the shell itself, the files in `shell/` you copied in at step 2, and it
uses signals the engine gives you: the viewport's, the window's, and
`await` on a menu of your own.

### Step 25: A focus cursor

**Goal:** add a pointing hand that slides to whatever button has the
focus, in every menu, with a tick on each move, and hide the mouse pointer
while the keyboard or a controller is in use.

**Nodes and settings:**

1. **The script.** Right-click `shell`, **Create New > Script...**,
   **Inherits** `CanvasLayer`, **Path** `res://shell/focus_cursor.gd`, and
   fill it with the code below.
2. **The scene.** **Scene > New Scene**, **Other Node**, a **CanvasLayer**
   named `FocusCursor`:
   - **Layer** 40, over everything else: the pause menu (10), the toast
     (20) and the event log (30);
   - under **Node > Process**, **Mode** `Always`, so the hand moves in the
     pause menu while the game is paused;
   - attach `shell/focus_cursor.gd`.

   ![The FocusCursor scene with its root selected: FocusCursor, Hand and Tick are boxed in the Scene dock, and the Inspector boxes Layer 40 and Process Mode Always](../../docs/img/07/step-25.png)

   Give it two children:
   - an **AnimatedSprite2D** named `Hand`. In **Sprite Frames** choose
     **New SpriteFrames**, then click it to open the **SpriteFrames**
     panel at the bottom. Click **Add frames from a Sprite Sheet** (the
     grid button), open `assets/ui/hud_icons.png`, set **Horizontal** 4
     and **Vertical** 3, click the two hands in the second row, left one
     first, and **Add 2 Frame(s)**. Set the speed to **3 FPS** and click
     **Autoplay on Load**. In the Inspector, under **Offset**, untick
     **Centered**: the hand's position is then the top left of its
     picture, which the script counts from;
   - an **AudioStreamPlayer** named `Tick`: **Stream**
     `assets/audio/ui_move.wav`, **Bus** `SFX`.

   Save it as `res://shell/focus_cursor.tscn`.

   ![The Hand selected: the Inspector boxes Sprite Frames and Centered unticked, and the SpriteFrames panel below shows the default animation at 3 FPS with Autoplay on Load boxed and its two frames, the gloved hand pointing right](../../docs/img/07/step-25-hand.png)
3. **The autoload.** In **Project > Project Settings > Globals >
   Autoload**, click **Select Script/Scene**, pick
   `shell/focus_cursor.tscn` and click **Open**. It joins the bottom of
   the list as `FocusCursor`. A scene can be an autoload too: the cursor
   then lives above every scene the game changes to.

   ![The Autoload list with FocusCursor, res://shell/focus_cursor.tscn, boxed under Settings, Prompts, Toast, Saves, Game and Events](../../docs/img/07/step-25-autoload.png)
4. **One tick, not two.** Each menu played `ui_move` itself when its focus
   moved; now the cursor does it for every menu. Replace
   `shell/menu_buttons.gd` with the code below: `MOVE_SOUND` and the
   `_focused` variable that chose when to play it are gone.

**Code:** `shell/focus_cursor.gd`, the hand:

```gdscript
# SPDX-License-Identifier: MIT
extends CanvasLayer
## The focus cursor: a pointing hand beside whatever has the focus, in every
## menu of the game. It hears the viewport's gui_focus_changed, so no menu
## has to tell it anything. It slides to each new control, with a tick when
## the player moved the focus. The hand shows while the keyboard or a
## controller drives the game, and then the mouse pointer hides; moving the
## mouse brings the pointer back and hides the hand.

## How quickly the hand catches up with the focus: the larger, the quicker.
const SPEED := 20.0
## The hand's fingertip, from the top left of its picture.
const TIP := Vector2(13, 8)
## How far the fingertip reaches into the control, in pixels.
const REACH := 2.0
## The actions that move the focus.
const STEERS: Array[StringName] = [
	&"ui_up", &"ui_down", &"ui_left", &"ui_right", &"ui_focus_next", &"ui_focus_prev",
]

## The control the hand points at: the last one to take the focus.
var target: Control = null
## True while the mouse is the last thing the player used.
var mouse_in_use := false

# The frame in which the player last steered the focus, with a direction or
# the mouse. A focus change in that frame ticks; one made by a menu opening
# or closing doesn't, as its button already made a sound.
var _steered_frame := -1

@onready var _hand: AnimatedSprite2D = $Hand
@onready var _tick: AudioStreamPlayer = $Tick


func _ready() -> void:
	# Shown in the editor, hidden in the game until something has the focus.
	_hand.hide()
	get_viewport().gui_focus_changed.connect(_on_focus_changed)
	# The window hears every input before any node does, even a key press a
	# menu keeps for itself.
	get_tree().root.window_input.connect(_on_window_input)


func _process(delta: float) -> void:
	# A control that hides or leaves the tree loses the focus without a
	# signal, so the hand checks every frame.
	var shown := not mouse_in_use and is_instance_valid(target)
	if not shown or not target.has_focus() or not target.is_visible_in_tree():
		_hand.hide()
		return
	var goal := _goal(target)
	if _hand.visible:
		_hand.position = _hand.position.lerp(goal, 1.0 - exp(-SPEED * delta))
	else:
		_hand.position = goal
		_hand.show()


func _on_focus_changed(control: Control) -> void:
	target = control
	if Engine.get_process_frames() == _steered_frame:
		_tick.play()


func _on_window_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion or event is InputEventMouseButton:
		_use_mouse(true)
		if event is InputEventMouseMotion:
			_steered_frame = Engine.get_process_frames()
		return
	# A key, a controller button, a stick pushed past halfway.
	if not event.is_pressed():
		return
	_use_mouse(false)
	for action in STEERS:
		if event.is_action_pressed(action, true):
			_steered_frame = Engine.get_process_frames()


func _use_mouse(on: bool) -> void:
	mouse_in_use = on
	var mode := Input.MOUSE_MODE_VISIBLE if on else Input.MOUSE_MODE_HIDDEN
	if Input.mouse_mode != mode:
		Input.mouse_mode = mode


# Where the hand's picture goes, so that its fingertip touches the middle of
# the control's left side. The transform with the canvas counts the
# control's CanvasLayer offset (and a camera), which get_global_rect() leaves
# out, so the hand finds the control from its own layer.
func _goal(control: Control) -> Vector2:
	var to_screen := control.get_global_transform_with_canvas()
	var left_middle := to_screen * Vector2(0.0, control.size.y / 2.0)
	return left_middle + Vector2(REACH, 0.0) - TIP
```

`shell/menu_buttons.gd`, without its move sound:

```gdscript
# SPDX-License-Identifier: MIT
class_name MenuButtons
extends VBoxContainer
## A column of menu items, buttons and sliders, that the keyboard, a
## controller and the mouse all reach. The focused button slides right (a
## focused slider lights its grabber instead), the mouse moves the focus, and
## the focus wraps from the last item to the first, skipping disabled and
## hidden buttons.
## Other children, such as labels, are left alone. The focus cursor ticks
## when the focus moves, so a menu doesn't.
## While the mouse is in use nothing is picked out for the player: an item
## lights only when the pointer is on it. The first key or controller press
## after that picks out the menu's first item.

## How far the focused button slides right, in pixels.
const SLIDE := 4.0
## How long the slide takes, in seconds.
const SLIDE_TIME := 0.08

const CONFIRM_SOUND: AudioStream = preload("res://assets/audio/ui_confirm.wav")
const BACK_SOUND: AudioStream = preload("res://assets/audio/ui_back.wav")

# True after the mouse was the last thing used, in any menu.
static var _mouse_in_use := false
# The menu the player is in: the one that last took the focus.
static var _current: MenuButtons = null

# Made once the menu is ready, so a menu that never joins the tree makes none.
@onready var _sound := AudioStreamPlayer.new()
var _slides: Dictionary[Control, Tween] = {}


func _ready() -> void:
	_sound.bus = &"SFX"
	add_child(_sound)
	for item in _items():
		item.focus_entered.connect(_on_focus_entered.bind(item))
		item.mouse_entered.connect(_on_mouse_entered.bind(item))
		if item is BaseButton:
			item.offset_transform_enabled = true
			item.focus_exited.connect(_slide.bind(item, 0.0))
			(item as BaseButton).pressed.connect(_on_pressed.bind(item))
	_link_focus()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion or event is InputEventMouseButton:
		# Every menu hears this: each takes the focus off its own items.
		_mouse_in_use = true
		_drop_focus((event as InputEventMouse).global_position)
		return
	# Only the menu the player is in answers the keyboard or a controller,
	# so the flag the menus share changes once.
	if _current != self or not _mouse_in_use:
		return
	var stick := event as InputEventJoypadMotion
	if not (event is InputEventKey or event is InputEventJoypadButton
			or (stick != null and absf(stick.axis_value) > 0.5)):
		return
	_mouse_in_use = false
	# Back on the keyboard or a controller with nothing picked out: this
	# press picks out the first item and does nothing else.
	if is_visible_in_tree() and get_viewport().gui_get_focus_owner() == null and event.is_pressed():
		focus_first()
		get_viewport().set_input_as_handled()


## Makes this the menu the player is in, and focuses its first item that
## isn't disabled. While the mouse is in use it focuses nothing.
func focus_first() -> void:
	_current = self
	if _mouse_in_use:
		_drop_focus(get_global_mouse_position())
		return
	for item in _items():
		if not _is_disabled(item):
			item.grab_focus()
			return


# Takes the focus off this menu's items, unless the pointer, which is at
# `pointer`, is on one.
func _drop_focus(pointer: Vector2) -> void:
	for item in _items():
		if item.has_focus() and not item.get_global_rect().has_point(pointer):
			item.release_focus()


## Enables or disables a button, and adds it to or takes it out of the focus
## chain.
func set_button_enabled(button: BaseButton, enabled: bool) -> void:
	button.disabled = not enabled
	_link_focus()
	if not enabled and button.has_focus():
		focus_first()


## Shows or hides a button, and adds it to or takes it out of the focus
## chain.
func set_button_shown(button: BaseButton, shown: bool) -> void:
	button.visible = shown
	_link_focus()
	if not shown and button.has_focus():
		focus_first()


# The children the player can focus: buttons of every kind, and sliders.
func _items() -> Array[Control]:
	var items: Array[Control] = []
	for child in get_children():
		if child is BaseButton or child is Range:
			items.append(child)
	return items


# A hidden item, or a disabled button, can't take the focus.
func _is_disabled(item: Control) -> bool:
	return not item.visible or (item is BaseButton and (item as BaseButton).disabled)


# Down from the last enabled item goes to the first, and up from the first
# to the last. A disabled button can't take the focus at all.
func _link_focus() -> void:
	var enabled: Array[Control] = []
	for item in _items():
		item.focus_mode = Control.FOCUS_NONE if _is_disabled(item) else Control.FOCUS_ALL
		if not _is_disabled(item):
			enabled.append(item)
	for i in enabled.size():
		var item := enabled[i]
		item.focus_neighbor_top = item.get_path_to(enabled[i - 1])
		item.focus_neighbor_bottom = item.get_path_to(enabled[(i + 1) % enabled.size()])


func _on_focus_entered(item: Control) -> void:
	_current = self
	if item is BaseButton:
		_slide(item, SLIDE)


func _on_mouse_entered(item: Control) -> void:
	if not _is_disabled(item):
		item.grab_focus()


# A button named Back plays the back sound; every other button confirms.
func _on_pressed(button: BaseButton) -> void:
	_play(BACK_SOUND if button.name == "Back" else CONFIRM_SOUND)


func _slide(item: Control, to: float) -> void:
	if _slides.has(item):
		_slides[item].kill()
	var tween := create_tween()
	tween.tween_property(item, "offset_transform_position:x", to, SLIDE_TIME)
	_slides[item] = tween


func _play(stream: AudioStream) -> void:
	_sound.stream = stream
	_sound.play()
```

**Why it works:** the viewport emits `gui_focus_changed` every time a
control takes the focus, in any menu, whoever moved it: a key, the stick,
the mouse, or a script calling `grab_focus()`. The cursor connects to it
once, and no menu knows the cursor exists, the way the HUD hears coins on
the bus without knowing any room. Losing the focus has no signal: a
button that hides, or leaves with its scene, simply stops having it. So
`_process()` checks `has_focus()` every frame and hides the hand. The
input comes from the window's `window_input` signal, which hears every
event before any node's `_input()`. That matters here: after the mouse,
the menu keeps the first key press for itself (it only picks out the
first button), and an `_input()` in an autoload would never see it.
`Input.mouse_mode` hides the pointer over the game window and shows it
again; neither change sends a mouse event, so focus doesn't jump. Finally,
the tick plays only when the focus changes in the same frame as a
direction or a mouse movement: a menu that opens or closes moves the focus
too, but its button has already played its own sound.

**Screenshot:** ![The title screen with the gloved hand pointing at New Game from the left](../../docs/img/07/step-25-game.png)

**Checkpoint:** press **F5**.

1. Press **↓** a few times. The mouse pointer disappears over the game,
   and the hand slides from button to button with a tick, from **Quit**
   round to **New Game**.
2. Move the mouse: the pointer is back and the hand is gone. Point at a
   button: it lights with a tick, as before. Press **↓**: the pointer
   hides and the hand shows again.
3. Choose **Options > Controls**: the hand points into the list of
   bindings, a grid no `MenuButtons` manages, and it ticks as you move
   through it. **Esc** goes back to **Options**: the hand follows the
   focus back to **Controls** without a tick.

   ![The Controls screen with the hand pointing at the Move up row's keyboard binding, W, Up, which is lit](../../docs/img/07/step-25-game-controls.png)
4. Choose **New Game**, a slot, then press **Esc**: the hand points at
   **Resume**, though the game is paused. Choose **Resume**: the hand is
   gone while you walk.
5. On a controller, the D-pad and the stick move the hand the same way.
   A stick touched only lightly leaves the mouse pointer alone.

**If it goes wrong:**

- *After using the mouse, the first key press picks out a button but the
  hand doesn't show until the second.* The cursor reads input in
  `_input()`: connect `get_tree().root.window_input` instead, which hears
  the press the menu keeps.
- *The hand stays on screen while the adventurer walks.* `_process()`
  doesn't check `target.has_focus()`: the pause menu's button lost the
  focus when it hid, with no signal to say so.
- *The hand sits half over the button, or above it.* **Centered** is still
  ticked on the `Hand`, so its position is the middle of the picture.
- *Two ticks on every move, a little out of step.* `menu_buttons.gd` still
  plays `MOVE_SOUND`.
- *The hand freezes in the pause menu.* `FocusCursor`'s **Process Mode**
  isn't `Always`.

**Solution:** [solutions/step-25/](solutions/step-25/)

### Step 26: No dead ends

**Goal:** make sure no menu can strand the player: the Controls list wraps
in every direction, lists scroll to whatever has the focus, and every
menu you come back to puts you where you were.

**Nodes and settings:**

1. **Scrolling lists.** Open `shell/controls.tscn`, select `Panel/Scroll`
   and check that **Follow Focus** is ticked; do the same in
   `shell/options.tscn`. The shell came with it on: a list taller than
   its box scrolls so the focused button is always in view.

   ![The Controls scene with Panel/Scroll selected and boxed, and Follow Focus ticked and boxed at the top of the Inspector](../../docs/img/07/step-26-scroll.png)
2. **The code.** Replace six of the shell's scripts with the code below:
   `menu_buttons.gd` (menus remember the item you were on),
   `controls.gd` (the list's wrapping, and the binding you were on),
   `options.gd`, `title.gd`, `pause_menu.gd` and `slot_picker.gd` (each
   comes back to where you were).

**Code:** `shell/menu_buttons.gd`, with `focus_last()`:

```gdscript
# SPDX-License-Identifier: MIT
class_name MenuButtons
extends VBoxContainer
## A column of menu items, buttons and sliders, that the keyboard, a
## controller and the mouse all reach. The focused button slides right (a
## focused slider lights its grabber instead), the mouse moves the focus, and
## the focus wraps from the last item to the first, skipping disabled and
## hidden buttons.
## Other children, such as labels, are left alone. The focus cursor ticks
## when the focus moves, so a menu doesn't.
## While the mouse is in use nothing is picked out for the player: an item
## lights only when the pointer is on it. The first key or controller press
## after that picks out the item the player was on last, or the first item.
## A menu remembers the item the player was on, so that coming back to it
## (focus_last) puts them where they were.

## How far the focused button slides right, in pixels.
const SLIDE := 4.0
## How long the slide takes, in seconds.
const SLIDE_TIME := 0.08

const CONFIRM_SOUND: AudioStream = preload("res://assets/audio/ui_confirm.wav")
const BACK_SOUND: AudioStream = preload("res://assets/audio/ui_back.wav")

# True after the mouse was the last thing used, in any menu.
static var _mouse_in_use := false
# The menu the player is in: the one that last took the focus.
static var _current: MenuButtons = null

# Made once the menu is ready, so a menu that never joins the tree makes none.
@onready var _sound := AudioStreamPlayer.new()
var _slides: Dictionary[Control, Tween] = {}
# The item the player was on last, other than Back: where focus_last() goes.
var _last: Control = null


func _ready() -> void:
	_sound.bus = &"SFX"
	add_child(_sound)
	for item in _items():
		item.focus_entered.connect(_on_focus_entered.bind(item))
		item.mouse_entered.connect(_on_mouse_entered.bind(item))
		if item is BaseButton:
			item.offset_transform_enabled = true
			item.focus_exited.connect(_slide.bind(item, 0.0))
			(item as BaseButton).pressed.connect(_on_pressed.bind(item))
	_link_focus()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion or event is InputEventMouseButton:
		# Every menu hears this: each takes the focus off its own items.
		_mouse_in_use = true
		_drop_focus((event as InputEventMouse).global_position)
		return
	# Only the menu the player is in answers the keyboard or a controller,
	# so the flag the menus share changes once.
	if _current != self or not _mouse_in_use:
		return
	var stick := event as InputEventJoypadMotion
	if not (event is InputEventKey or event is InputEventJoypadButton
			or (stick != null and absf(stick.axis_value) > 0.5)):
		return
	_mouse_in_use = false
	# Back on the keyboard or a controller with nothing picked out: this
	# press picks out the item the player was on and does nothing else.
	if is_visible_in_tree() and get_viewport().gui_get_focus_owner() == null and event.is_pressed():
		focus_last()
		get_viewport().set_input_as_handled()


## Makes this the menu the player is in, and focuses its first item that
## isn't disabled. While the mouse is in use it focuses nothing.
func focus_first() -> void:
	_current = self
	if _mouse_in_use:
		_drop_focus(get_global_mouse_position())
		return
	for item in _items():
		if not _is_disabled(item):
			item.grab_focus()
			return


## Like focus_first(), but focuses the item the player was on when they
## last left this menu, if it can still take the focus. Back isn't
## remembered: a player who left by Back comes back to the item before it.
func focus_last() -> void:
	if _last != null and not _is_disabled(_last) and not _mouse_in_use:
		_current = self
		_last.grab_focus()
	else:
		focus_first()


# Takes the focus off this menu's items, unless the pointer, which is at
# `pointer`, is on one.
func _drop_focus(pointer: Vector2) -> void:
	for item in _items():
		if item.has_focus() and not item.get_global_rect().has_point(pointer):
			item.release_focus()


## Enables or disables a button, and adds it to or takes it out of the focus
## chain.
func set_button_enabled(button: BaseButton, enabled: bool) -> void:
	button.disabled = not enabled
	_link_focus()
	if not enabled and button.has_focus():
		focus_first()


## Shows or hides a button, and adds it to or takes it out of the focus
## chain.
func set_button_shown(button: BaseButton, shown: bool) -> void:
	button.visible = shown
	_link_focus()
	if not shown and button.has_focus():
		focus_first()


# The children the player can focus: buttons of every kind, and sliders.
func _items() -> Array[Control]:
	var items: Array[Control] = []
	for child in get_children():
		if child is BaseButton or child is Range:
			items.append(child)
	return items


# A hidden item, or a disabled button, can't take the focus.
func _is_disabled(item: Control) -> bool:
	return not item.visible or (item is BaseButton and (item as BaseButton).disabled)


# Down from the last enabled item goes to the first, and up from the first
# to the last. A disabled button can't take the focus at all.
func _link_focus() -> void:
	var enabled: Array[Control] = []
	for item in _items():
		item.focus_mode = Control.FOCUS_NONE if _is_disabled(item) else Control.FOCUS_ALL
		if not _is_disabled(item):
			enabled.append(item)
	for i in enabled.size():
		var item := enabled[i]
		item.focus_neighbor_top = item.get_path_to(enabled[i - 1])
		item.focus_neighbor_bottom = item.get_path_to(enabled[(i + 1) % enabled.size()])


func _on_focus_entered(item: Control) -> void:
	_current = self
	if item.name != "Back":
		_last = item
	if item is BaseButton:
		_slide(item, SLIDE)


func _on_mouse_entered(item: Control) -> void:
	if not _is_disabled(item):
		item.grab_focus()


# A button named Back plays the back sound; every other button confirms.
func _on_pressed(button: BaseButton) -> void:
	_play(BACK_SOUND if button.name == "Back" else CONFIRM_SOUND)


func _slide(item: Control, to: float) -> void:
	if _slides.has(item):
		_slides[item].kill()
	var tween := create_tween()
	tween.tween_property(item, "offset_transform_position:x", to, SLIDE_TIME)
	_slides[item] = tween


func _play(stream: AudioStream) -> void:
	_sound.stream = stream
	_sound.play()
```

`shell/controls.gd`, with `_link_grid()`:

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
# The binding the player was on last: where the screen opens next time.
var _last_cell: Button = null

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
	_link_grid()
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


## Shows the screen with the current bindings and focuses the one the
## player was on last, or the first.
func open() -> void:
	_show_bindings()
	_show_pad()
	_status.text = "Choose a key or button to change it."
	_clash.hide()
	show()
	# The binding the player was on last, else the first action's keys, or
	# Reset to defaults while the game has no actions listed yet.
	if _last_cell != null:
		_last_cell.grab_focus()
	elif Settings.REMAPPABLE.is_empty():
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
	cell.focus_entered.connect(_on_cell_focused.bind(cell))
	_grid.add_child(cell)
	return cell


# Up and down go along a column, left and right across a row, and every edge
# wraps round: off the top or the bottom of the keys column to Reset, of the
# controller column to Back, so no direction is ever a dead end, and none
# lets the focus wander out of the screen.
func _link_grid() -> void:
	var rows: Array = _cells.values()
	var bottom: Array[Button] = [_reset, _back]
	for row in rows.size():
		for column in 2:
			var cell: Button = rows[row][column]
			var other: Button = rows[row][1 - column]
			var above: Control = rows[row - 1][column] if row > 0 else bottom[column]
			var below: Control = rows[row + 1][column] if row < rows.size() - 1 else bottom[column]
			cell.focus_neighbor_top = cell.get_path_to(above)
			cell.focus_neighbor_bottom = cell.get_path_to(below)
			cell.focus_neighbor_left = cell.get_path_to(other)
			cell.focus_neighbor_right = cell.get_path_to(other)
	for column in 2:
		var button := bottom[column]
		var other := bottom[1 - column]
		button.focus_neighbor_left = button.get_path_to(other)
		button.focus_neighbor_right = button.get_path_to(other)
		if not rows.is_empty():
			button.focus_neighbor_top = button.get_path_to(rows[-1][column])
			button.focus_neighbor_bottom = button.get_path_to(rows[0][column])


func _on_cell_focused(cell: Button) -> void:
	_last_cell = cell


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

`shell/options.gd`, which opens on the item you left and comes back from
Controls with `focus_last`:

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
	_controls.closed.connect(_menu.focus_last)
	_back.pressed.connect(close)


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and (event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause")):
		close()
		get_viewport().set_input_as_handled()


## Shows the screen with the current options and focuses the item the
## player was on when they last left it.
func open() -> void:
	_master.set_value_no_signal(Settings.volumes[&"Master"])
	_music.set_value_no_signal(Settings.volumes[&"Music"])
	_sfx.set_value_no_signal(Settings.volumes[&"SFX"])
	_fullscreen.set_pressed_no_signal(Settings.fullscreen)
	_large_text.set_pressed_no_signal(Settings.large_text)
	_show_choices()
	show()
	_menu.focus_last()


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

`shell/title.gd`, which comes back from Options and the slot picker the
same way:

```gdscript
# SPDX-License-Identifier: MIT
extends Control
## The title screen: New Game, Continue, Options and Quit. New Game and
## Continue pick a save slot, then open the game's first scene, which each
## game sets in Game Scene in the Inspector.

## How long the screen takes to fade to black before the game starts.
const FADE_TIME := 0.25

## The scene New Game and Continue open.
@export_file("*.tscn") var game_scene := ""

@onready var _menu: MenuButtons = $Menu
@onready var _new_game: Button = $Menu/NewGame
@onready var _continue: Button = $Menu/Continue
@onready var _options_button: Button = $Menu/Options
@onready var _quit: Button = $Menu/Quit
@onready var _options: OptionsScreen = $Options
@onready var _slot_picker: SlotPicker = $SlotPicker

# Whether the slot picker is open for New Game (true) or Continue (false).
var _for_new_game := true


func _ready() -> void:
	_new_game.pressed.connect(_open_slot_picker.bind(true))
	_continue.pressed.connect(_open_slot_picker.bind(false))
	_slot_picker.chosen.connect(_on_slot_chosen)
	_slot_picker.closed.connect(_on_slot_picker_closed)
	_options_button.pressed.connect(_options.open)
	_options.closed.connect(_menu.focus_last)
	_quit.pressed.connect(_on_quit_pressed)
	_menu.set_button_enabled(_continue, Saves.has_any_save())
	_menu.focus_first()


func _open_slot_picker(for_new_game: bool) -> void:
	_for_new_game = for_new_game
	_slot_picker.open(for_new_game)


func _on_slot_picker_closed() -> void:
	_menu.focus_last()


func _on_slot_chosen(slot: int) -> void:
	if _for_new_game:
		Saves.new_run(slot)
	elif not Saves.load_run(slot):
		_continue.grab_focus()
		return
	if game_scene == "":
		Toast.show_message("No game scene yet: set Game Scene on Title")
		_on_slot_picker_closed()
		return
	# Stop the menu so a second press can't start the game twice.
	_menu.process_mode = Node.PROCESS_MODE_DISABLED
	var fade := create_tween()
	fade.tween_property(self, "modulate", Color.BLACK, FADE_TIME)
	await fade.finished
	get_tree().change_scene_to_file(game_scene)


func _on_quit_pressed() -> void:
	get_tree().quit()
```

`shell/pause_menu.gd`, the same for its Options, though the menu itself
still opens on Resume:

```gdscript
# SPDX-License-Identifier: MIT
class_name PauseMenu
extends CanvasLayer
## The pause menu: Resume, Options, Save and Return to Title. Put one in the
## game's scene. Its Process Mode is Always, so it keeps working while the
## rest of the game is paused. Save writes the run to its slot through Saves.

const TITLE_SCENE := "res://shell/title.tscn"

@onready var _menu: MenuButtons = $Dim/Panel/Menu
@onready var _heading: Label = $Dim/Panel/Menu/Heading
@onready var _resume: Button = $Dim/Panel/Menu/Resume
@onready var _options_button: Button = $Dim/Panel/Menu/Options
@onready var _save: Button = $Dim/Panel/Menu/Save
@onready var _return_to_title: Button = $Dim/Panel/Menu/ReturnToTitle
@onready var _options: OptionsScreen = $Options


func _ready() -> void:
	hide()
	_resume.pressed.connect(close)
	_options_button.pressed.connect(_options.open)
	_options.closed.connect(_menu.focus_last)
	_save.pressed.connect(_on_save_pressed)
	_return_to_title.pressed.connect(_on_return_to_title_pressed)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		if visible:
			close()
		# Already paused by something else, such as the end screen: Resume
		# would set the game running behind it, so the menu stays shut.
		elif not get_tree().paused:
			open()
		get_viewport().set_input_as_handled()
	elif visible and event.is_action_pressed(&"ui_cancel"):
		close()
		get_viewport().set_input_as_handled()


## Pauses the game and shows the menu, on Resume every time: Start, then
## the confirm button, goes straight back to the game.
func open() -> void:
	_heading.text = "Paused"
	show()
	get_tree().paused = true
	_menu.focus_first()


## Hides the menu and lets the game run again.
func close() -> void:
	hide()
	get_tree().paused = false


# Says in the heading whether the save worked.
func _on_save_pressed() -> void:
	_heading.text = "Saved" if Saves.save_run() == OK else "Save failed"


func _on_return_to_title_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(TITLE_SCENE)
```

`shell/slot_picker.gd`, which opens on the slot you were on:

```gdscript
# SPDX-License-Identifier: MIT
class_name SlotPicker
extends Control
## Picks one of the three save slots: any slot for a new game, or a slot with
## a save to continue. Emits chosen with the slot's number, or closed when the
## player backs out.

signal chosen(slot: int)
signal closed

@onready var _menu: MenuButtons = $Panel/Menu
@onready var _heading: Label = $Panel/Menu/Heading
@onready var _slots: Array[Button] = [$Panel/Menu/Slot1, $Panel/Menu/Slot2, $Panel/Menu/Slot3]
@onready var _back: Button = $Panel/Menu/Back


func _ready() -> void:
	hide()
	for i in _slots.size():
		_slots[i].pressed.connect(_on_slot_pressed.bind(i + 1))
	_back.pressed.connect(close)


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and (event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause")):
		close()
		get_viewport().set_input_as_handled()


## Shows the slots with the time each was saved. For a new game every slot
## can be picked (its save is replaced at the next save); to continue, only
## the slots with a save. The focus goes to the slot the player was on last,
## if it can be picked.
func open(for_new_game: bool) -> void:
	_heading.text = "New Game" if for_new_game else "Continue"
	for i in _slots.size():
		var saved := Saves.saved_at(i + 1)
		# "2026-12-05T14:03:00" shows as "12-05 14:03".
		var when := saved.substr(5, 11).replace("T", " ") if saved != "" else "empty"
		_slots[i].text = "Slot %d: %s" % [i + 1, when]
		_menu.set_button_enabled(_slots[i], for_new_game or saved != "")
	show()
	_menu.focus_last()


func close() -> void:
	hide()
	closed.emit()


func _on_slot_pressed(slot: int) -> void:
	hide()
	chosen.emit(slot)
```

**Why it works:** when a control has no `focus_neighbor_*` set for a
direction, Godot looks for the nearest focusable control that way, among
everything under the same top-level Control, whether it is in front or
behind. That is how **←** on **Swap** would reach the list behind the
question, if nothing told it to stop at **Cancel**. Setting the neighbours
yourself, as the swap question's answers and `MenuButtons` already did and
as `_link_grid()` now does for every binding, replaces the guess with a
rule, and the rule can wrap round. **Follow Focus** makes a `ScrollContainer` hear the viewport's
`gui_focus_changed`, as the cursor does, and scroll the newly focused
control into view. Remembering is the same idea as the bus: each button's
`focus_entered` tells its menu, which keeps `_last`, and every screen that
closes now connects its `closed` signal to `_menu.focus_last` instead of
naming one button, so the menu decides. **Back** isn't remembered (leaving
by it would bring you back to it), and the pause menu opens on **Resume**
on purpose: **Start**, then the confirm button, should always resume.

**Screenshot:** ![controls.gd in the Script screen at _link_grid(): the comment on wrapping, then the loop that sets each binding's top, bottom, left and right neighbours](../../docs/img/07/step-26.png)

**Checkpoint:** press **F5** and leave the mouse alone.

1. Choose **Options > Controls**. Press **←** on the first keys button:
   the hand jumps to its controller button; **→** brings it back. Press
   **↑**: the focus wraps to **Reset to defaults** at the bottom, and the
   list scrolls down to show it.

   ![The Controls screen scrolled to the bottom, with the hand on Reset to defaults beside Back, after pressing up from the Move left row](../../docs/img/07/step-26-game.png)
2. Go back up to **Move left**'s keys, press **Enter**, then **D**: the
   swap question shows. **←** and **→** go between **Swap** and **Cancel**
   and nowhere else. Choose **Cancel**.
3. Press **Esc**: back in Options, on **Controls**. Turn **Large text**
   on and press **↓** down to **Back**: the bigger list scrolls with you.
   Turn **Large text** off again.

   ![Options with Large text on, scrolled down, the hand on Back below Controls](../../docs/img/07/step-26-game-large.png)
4. Press **Esc**, then choose **Options** again: it opens on the item you
   left, not on **Master volume**. Leave it by its **Back** button and open
   it once more: it opens on the item before **Back**.
5. Choose **New Game**, press **↓** to **Slot 2**, then **Esc**. Choose
   **New Game** again: **Slot 2** is picked out.
6. Open **Options**, then move the mouse and click **Back**: nothing is
   picked out on the title, as the mouse is in use. Press **↓**: the hand
   is back on **Options**.
7. Start a game and press **Esc**: the pause menu is on **Resume**. Press
   **↓**, **Esc**, then **Esc** again: it is on **Resume** again.

**If it goes wrong:**

- *In the swap question, **←** on Swap jumps into the list behind it.*
  A neighbour is missing on one of the answers: set left, right, next and
  previous on both buttons, as the loop in `_ready()` does.
- *Up from the first row picks out **Reset to defaults**, but it stays
  hidden below the list.* **Follow Focus** isn't ticked on the Controls
  screen's `Scroll`.
- *Options always opens on **Master volume**.* `open()` in `options.gd`
  still calls `_menu.focus_first()`.
- *Options opens on **Back** after you left by it.* `menu_buttons.gd`
  remembers every item: `_on_focus_entered()` must skip the one named
  `Back`.
- *After clicking **Back** with the mouse, **Options** is picked out on the
  title though the mouse is in use.* `focus_last()` must fall back to
  `focus_first()` while `_mouse_in_use` is true, which keeps the rule.

**Solution:** [solutions/step-26/](solutions/step-26/)

### Step 27: An on-screen keyboard

**Goal:** build a keyboard on the screen, its keys made in code, so a
player holding only a controller can type a name.

**Nodes and settings:**

1. **Three typing actions.** In **Project > Project Settings > Input
   Map**, add three actions, each with a physical key and a controller
   button:
   - `text_delete`: **Backspace** and **Joypad Button 9** (left shoulder);
   - `text_space`: **Space** and **Joypad Button 10** (right shoulder);
   - `text_done`: **Enter**, **Kp Enter** and **Joypad Button 6** (Start).

   They stay out of Options > Controls, which lists only
   `Settings.REMAPPABLE`: like the `ui_*` actions, they are fixed.

   ![The Input Map with text_delete, text_space and text_done boxed at the bottom, each with its keys and its controller button](../../docs/img/07/step-27-input.png)
2. **The scene.** **Scene > New Scene**, **User Interface**, a **Control**
   named `Keyboard`: **Anchors Preset** `Full Rect`, **Theme**
   `assets/ui/ui_kit.tres`. Give it:
   - a **ColorRect** named `Dim`, `Full Rect`, **Color** `#141847` with
     **A** 153 (60%), which darkens whatever is behind;
   - a **PanelContainer** named `Panel`, **Anchors Preset** `Center`,
     with all four **Offsets** at ±20 (left and top -20, right and bottom
     20) and **Grow Direction** `Both` both ways, so it grows round the
     middle to fit the keys. Inside it:
     - a **VBoxContainer** named `Box`, **Separation** 3 (Theme Overrides >
       Constants), holding:
     - an **HBoxContainer** named `Top`, **Separation** 6, **Alignment**
       `Center`, with a **Label** named `Heading` (**Text** `Type a name`)
       and a **Label** named `Field` (**Custom Minimum Size** x 72,
       **Text** `_`, **Horizontal Alignment** `Center`);
     - a **VBoxContainer** named `Rows`, **Separation** 2, **Container
       Sizing > Horizontal** `Shrink Center`. It stays empty: the keys go
       in from code;
     - an **HBoxContainer** named `Hints`, **Separation** 6, **Alignment**
       `Center`, with three instances of `shell/prompt_hint.tscn`:
       `DeleteHint` (**Action** `text_delete`, **Text** `Delete`),
       `SpaceHint` (`text_space`, `Space`) and `DoneHint` (`text_done`,
       `Done`);
   - an **AudioStreamPlayer** named `Sound`, **Bus** `SFX`.

   Attach a new script, `res://shell/keyboard.gd`, and save the scene as
   `res://shell/keyboard.tscn`. In the editor the hints all read
   *Deliver*, the prompt's default: each one sets its own text when the
   game runs.

   ![The Keyboard scene: Heading, Field, Rows, Hints and Sound boxed in the Scene dock, and in the 2D view the small panel with Type a name and three hints, no keys yet](../../docs/img/07/step-27-scene.png)
3. **The code.** Fill `keyboard.gd` with the code below, and replace
   `shell/focus_cursor.gd`: the keys light up when they have the focus, so
   the hand leaves alone any control in the group `no_cursor`.

**Code:** `shell/keyboard.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name OnScreenKeyboard
extends Control
## A keyboard on the screen, for typing a name with a controller alone: the
## letters A to Z in rows of seven, with Space, Delete and Done below. Every
## key is a Button made in code. The shoulder buttons delete and add a
## space, Start is Done, and the cancel button backs out. A real keyboard
## types straight in, and Enter is Done. Open it with open(); it emits
## submitted with the text, or canceled.
##
## Run on its own (F6), it opens itself and prints what it gives back.

signal submitted(text: String)
signal canceled

## The letter keys, row by row. Space, Delete and Done make the last row.
const ROWS: Array[String] = ["ABCDEFG", "HIJKLMN", "OPQRSTU", "VWXYZ"]
## The longest text it takes.
const MOST_LETTERS := 10
## A letter key's smallest size, and the gap between keys, in pixels.
const KEY_SIZE := Vector2(16, 16)
const GAP := 2
## How big a key jumps when it types, and how long it takes to settle.
const BOUNCE := Vector2(1.3, 1.3)
const BOUNCE_TIME := 0.2
## Where the key pictures are in hud_icons.png: normal, lit, pressed; and
## the frame round the text.
const KEY_REGIONS: Array[Rect2] = [Rect2(0, 32, 16, 16), Rect2(16, 32, 16, 16), Rect2(32, 32, 16, 16)]
const FIELD_REGION := Rect2(32, 16, 16, 16)
## The letters' colour on a grey key; a lit key keeps the theme's.
const INK := Color(0.08, 0.09, 0.28)
const ICONS: Texture2D = preload("res://assets/ui/hud_icons.png")
const KEY_SOUND: AudioStream = preload("res://assets/audio/sfx_key.wav")
const DELETE_SOUND: AudioStream = preload("res://assets/audio/sfx_delete.wav")
const DONE_SOUND: AudioStream = preload("res://assets/audio/ui_confirm.wav")
const BACK_SOUND: AudioStream = preload("res://assets/audio/ui_back.wav")

## The text typed so far.
var text := ""

# The key for each letter, and " " for Space.
var _keys: Dictionary[String, Button] = {}
var _delete_key: Button
var _done_key: Button
# The keys row by row, how many letters wide each key is, and the column
# under the middle of each (the letters are columns 0 to 6), for moving the
# focus up and down.
var _rows: Array[Array] = []
var _widths: Dictionary[Button, int] = {}
var _middles: Dictionary[Button, float] = {}

@onready var _heading: Label = $Panel/Box/Top/Heading
@onready var _field: Label = $Panel/Box/Top/Field
@onready var _rows_box: VBoxContainer = $Panel/Box/Rows
@onready var _hints: HBoxContainer = $Panel/Box/Hints
@onready var _sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	hide()
	_field.add_theme_stylebox_override(&"normal", _picture(FIELD_REGION))
	for letters in ROWS:
		var row := _add_row()
		for column in letters.length():
			var letter := letters[column]
			var key := _add_key(row, letter, column, 1)
			key.pressed.connect(_type.bind(letter))
			_keys[letter] = key
	var last := _add_row()
	var space := _add_key(last, "Space", 0, 3)
	space.pressed.connect(_type.bind(" "))
	_keys[" "] = space
	_delete_key = _add_key(last, "Delete", 3, 2)
	_delete_key.pressed.connect(_delete)
	_done_key = _add_key(last, "Done", 5, 2)
	_done_key.pressed.connect(_done)
	_link_keys()
	if get_tree().current_scene == self:
		submitted.connect(func(typed: String) -> void: print("submitted: ", typed))
		canceled.connect(func() -> void: print("canceled"))
		open.call_deferred("Type a name")


# Every key press that types or ends the typing comes here first, before
# the menus behind: a letter on a real keyboard would otherwise move the
# focus, and Space or Enter would press the focused key.
func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	var letter := _letter_of(event)
	if event.is_action_pressed(&"text_delete", true):
		_delete()
	elif event.is_action_pressed(&"text_space", true):
		_type(" ")
	elif event.is_action_pressed(&"text_done"):
		_done()
	elif event.is_action_pressed(&"ui_cancel"):
		_cancel()
	elif letter != "":
		_type(letter)
	else:
		return
	get_viewport().set_input_as_handled()


## Shows the keyboard with a heading, such as "Name this slot", and the
## text to start from, and focuses A. With Large text there is no room for
## the button prompts: Space, Delete and Done are keys too.
func open(heading: String, start_text := "") -> void:
	_heading.text = heading
	text = start_text.left(MOST_LETTERS)
	_show_text()
	_hints.visible = not Settings.large_text
	_size_keys()
	show()
	_keys["A"].grab_focus()


func _type(letter: String) -> void:
	if text.length() >= MOST_LETTERS:
		return
	text += letter
	_show_text()
	_bounce(_keys[letter])
	_play(KEY_SOUND)


func _delete() -> void:
	if text.is_empty():
		return
	text = text.left(-1)
	_show_text()
	_bounce(_delete_key)
	_play(DELETE_SOUND)


func _done() -> void:
	_play(DONE_SOUND)
	hide()
	submitted.emit(text.strip_edges())


func _cancel() -> void:
	_play(BACK_SOUND)
	hide()
	canceled.emit()


# The text, with a line after it while there is room for more.
func _show_text() -> void:
	_field.text = text + ("_" if text.length() < MOST_LETTERS else "")


func _add_row() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", GAP)
	_rows_box.add_child(row)
	_rows.append([])
	return row


# A key `width` letters wide, its left side over `column`.
func _add_key(row: HBoxContainer, label: String, column: int, width: int) -> Button:
	var key := Button.new()
	key.text = label
	key.add_theme_stylebox_override(&"normal", _picture(KEY_REGIONS[0]))
	key.add_theme_stylebox_override(&"hover", _picture(KEY_REGIONS[1]))
	key.add_theme_stylebox_override(&"focus", _picture(KEY_REGIONS[1]))
	key.add_theme_stylebox_override(&"pressed", _picture(KEY_REGIONS[2]))
	key.add_theme_stylebox_override(&"hover_pressed", _picture(KEY_REGIONS[2]))
	for state: StringName in [&"font_color", &"font_pressed_color", &"font_hover_pressed_color"]:
		key.add_theme_color_override(state, INK)
	# A lit key shows the focus; the focus cursor's hand would cover the
	# key beside it, so the keys join the group it leaves alone.
	key.add_to_group(&"no_cursor")
	# 4.7's transform offsets: the key can grow and shrink round its middle
	# without moving any other key in the row.
	key.offset_transform_enabled = true
	key.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
	key.mouse_entered.connect(key.grab_focus)
	row.add_child(key)
	_rows[-1].append(key)
	_widths[key] = width
	_middles[key] = column + (width - 1) / 2.0
	return key


# Every letter key takes the width of the widest letter, at least KEY_SIZE,
# so the columns stay in line when Large text makes M and W wider than I.
# A wide key spans that many letters and the gaps between them.
func _size_keys() -> void:
	var letter_width := KEY_SIZE.x
	for key: Button in _widths:
		if _widths[key] == 1:
			letter_width = maxf(letter_width, key.get_minimum_size().x)
	for key: Button in _widths:
		var width := _widths[key]
		key.custom_minimum_size = Vector2(width * letter_width + (width - 1) * GAP, KEY_SIZE.y)


# Left and right go along a row, up and down to the key nearest above or
# below; every edge wraps round.
func _link_keys() -> void:
	for r in _rows.size():
		var row: Array = _rows[r]
		for i in row.size():
			var key: Button = row[i]
			key.focus_neighbor_left = key.get_path_to(row[i - 1])
			key.focus_neighbor_right = key.get_path_to(row[(i + 1) % row.size()])
			key.focus_neighbor_top = key.get_path_to(_nearest(_rows[r - 1], key))
			key.focus_neighbor_bottom = key.get_path_to(_nearest(_rows[(r + 1) % _rows.size()], key))


func _nearest(row: Array, key: Button) -> Button:
	var best: Button = row[0]
	for other: Button in row:
		if absf(_middles[other] - _middles[key]) < absf(_middles[best] - _middles[key]):
			best = other
	return best


# A nine-slice picture from hud_icons.png, for a key or the text's frame.
func _picture(region: Rect2) -> StyleBoxTexture:
	var picture := AtlasTexture.new()
	picture.atlas = ICONS
	picture.region = region
	var style := StyleBoxTexture.new()
	style.texture = picture
	style.set_texture_margin_all(5)
	style.set_content_margin_all(3)
	return style


# The letter a real keyboard's key types, in capitals, or "".
func _letter_of(event: InputEvent) -> String:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.unicode == 0 or key.ctrl_pressed or key.alt_pressed:
		return ""
	var letter := char(key.unicode).to_upper()
	return letter if _keys.has(letter) and letter != " " else ""


# The key grows, then settles back: 4.7 scales it about its middle.
func _bounce(key: Button) -> void:
	key.offset_transform_scale = BOUNCE
	var tween := key.create_tween()
	tween.tween_property(key, "offset_transform_scale", Vector2.ONE, BOUNCE_TIME) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _play(stream: AudioStream) -> void:
	_sound.stream = stream
	_sound.play()
```

`shell/focus_cursor.gd`, which skips the group `no_cursor`:

```gdscript
# SPDX-License-Identifier: MIT
extends CanvasLayer
## The focus cursor: a pointing hand beside whatever has the focus, in every
## menu of the game. It hears the viewport's gui_focus_changed, so no menu
## has to tell it anything. It slides to each new control, with a tick when
## the player moved the focus. The hand shows while the keyboard or a
## controller drives the game, and then the mouse pointer hides; moving the
## mouse brings the pointer back and hides the hand. A control in the group
## no_cursor shows its own focus, and the hand leaves it alone.

## How quickly the hand catches up with the focus: the larger, the quicker.
const SPEED := 20.0
## The hand's fingertip, from the top left of its picture.
const TIP := Vector2(13, 8)
## How far the fingertip reaches into the control, in pixels.
const REACH := 2.0
## The actions that move the focus.
const STEERS: Array[StringName] = [
	&"ui_up", &"ui_down", &"ui_left", &"ui_right", &"ui_focus_next", &"ui_focus_prev",
]

## The control the hand points at: the last one to take the focus.
var target: Control = null
## True while the mouse is the last thing the player used.
var mouse_in_use := false

# The frame in which the player last steered the focus, with a direction or
# the mouse. A focus change in that frame ticks; one made by a menu opening
# or closing doesn't, as its button already made a sound.
var _steered_frame := -1

@onready var _hand: AnimatedSprite2D = $Hand
@onready var _tick: AudioStreamPlayer = $Tick


func _ready() -> void:
	# Shown in the editor, hidden in the game until something has the focus.
	_hand.hide()
	get_viewport().gui_focus_changed.connect(_on_focus_changed)
	# The window hears every input before any node does, even a key press a
	# menu keeps for itself.
	get_tree().root.window_input.connect(_on_window_input)


func _process(delta: float) -> void:
	# A control that hides or leaves the tree loses the focus without a
	# signal, so the hand checks every frame.
	var shown := not mouse_in_use and is_instance_valid(target) and target.has_focus()
	if not shown or not target.is_visible_in_tree() or target.is_in_group(&"no_cursor"):
		_hand.hide()
		return
	var goal := _goal(target)
	if _hand.visible:
		_hand.position = _hand.position.lerp(goal, 1.0 - exp(-SPEED * delta))
	else:
		_hand.position = goal
		_hand.show()


func _on_focus_changed(control: Control) -> void:
	target = control
	if Engine.get_process_frames() == _steered_frame:
		_tick.play()


func _on_window_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion or event is InputEventMouseButton:
		_use_mouse(true)
		if event is InputEventMouseMotion:
			_steered_frame = Engine.get_process_frames()
		return
	# A key, a controller button, a stick pushed past halfway.
	if not event.is_pressed():
		return
	_use_mouse(false)
	for action in STEERS:
		if event.is_action_pressed(action, true):
			_steered_frame = Engine.get_process_frames()


func _use_mouse(on: bool) -> void:
	mouse_in_use = on
	var mode := Input.MOUSE_MODE_VISIBLE if on else Input.MOUSE_MODE_HIDDEN
	if Input.mouse_mode != mode:
		Input.mouse_mode = mode


# Where the hand's picture goes, so that its fingertip touches the middle of
# the control's left side. The transform with the canvas counts the
# control's CanvasLayer offset (and a camera), which get_global_rect() leaves
# out, so the hand finds the control from its own layer.
func _goal(control: Control) -> Vector2:
	var to_screen := control.get_global_transform_with_canvas()
	var left_middle := to_screen * Vector2(0.0, control.size.y / 2.0)
	return left_middle + Vector2(REACH, 0.0) - TIP
```

**Why it works:** the scene holds the frame and `_ready()` makes the 29
keys: `Button.new()`, a size and a picture, then `add_child()` into a row,
as the editor would have done 29 times. Every letter key connects
`pressed` to the same `_type()`, and `bind(letter)` adds the letter to the
call, so one function serves every key and the key never needs to know
what it types. The keyboard's `_input()` runs before any button hears the
event: it takes Space and Enter for itself (otherwise they would press the
focused key, as `ui_accept` does) and types a real key's letter straight
in. 4.7's Control transform offsets scale a key about its middle without
touching the layout, so a key can bounce while its row stays still. Up and
down are set by hand: each key goes to the key nearest its own middle in
the row above or below, wrapping round, so Space, three letters wide, is
reached from V, W or X. Godot has a keyboard of its own
(`DisplayServer.virtual_keyboard_show()`), but only phones and tablets
show it: on Windows it does nothing, so a console-style game draws its own.

**Screenshot:** ![keyboard.gd in the Script screen at _ready(): the loop that makes a key for each letter and connects its pressed signal to _type with the letter bound](../../docs/img/07/step-27.png)

**Checkpoint:** open `shell/keyboard.tscn` and press **F6** (Run Current
Scene). The keyboard opens itself, as a room does in step 24.

1. **A** is lit, and there is no hand: the lit key shows where you are.
2. Type `mira` on your keyboard: the field shows `MIRA_`, each key bounces
   as it types, with a click. **Backspace** deletes the last letter with a
   lower click; hold it and it keeps deleting. **Space** adds a space.
3. Type until the field holds ten letters: the line after them goes and
   more letters do nothing.
4. Delete back to `MIRA` and press **Enter**: the keyboard closes and the
   Output panel prints `submitted: MIRA`. Spaces at either end are left
   out.
5. Press **F6** again and **Esc**: the Output prints `canceled`.
6. Press **F6** again and use the arrows: **←** and **→** go along a row
   and wrap round; **↑** from **A** goes round to **Space**, and **↓**
   from **V** reaches **Space** too. Point at a key with the mouse: it
   lights; click it: it types.
7. On a controller: the D-pad moves, the bottom button types the lit key,
   the left shoulder deletes, the right shoulder adds a space, **Start**
   is Done and the right button backs out.
8. Run the game (**F5**), turn on **Large text** in Options, then open
   the keyboard scene and press **F6**: the button prompts are gone to make
   room, and the bigger keys still line up in columns.

   ![The keyboard run on its own, MIRA typed in the field and Done lit, with the Backspace, Space and Enter prompts below the keys](../../docs/img/07/step-27-game.png)

   ![The same keyboard with Large text: bigger letters, the keys still in columns, and no prompts](../../docs/img/07/step-27-game-large.png)

**If it goes wrong:**

- *Every key types A.* The loop binds a fixed letter: connect each key
  with `_type.bind(letter)`, the loop's own letter.
- *Space or Enter presses the lit key instead of adding a space or
  finishing.* The keyboard reads its keys in `_unhandled_input()`; the
  focused button takes them first. Use `_input()`, which runs before the
  GUI.
- *Typing `mira` gives `mira`, and the keys don't bounce.* `_letter_of()`
  is missing `to_upper()`: the lower-case letter has no key.
- *↑ from **A** does nothing.* The links stop at the top row: wrap with
  `_rows[r - 1]`, which for row 0 is the last row.
- *The hand covers the key beside the lit one.* The keys aren't in the
  group `no_cursor`, or `focus_cursor.gd` doesn't check it.
- *With Large text the columns wander.* `open()` doesn't call
  `_size_keys()`, so each key is only as wide as its own letter.

**Solution:** [solutions/step-27/](solutions/step-27/)

### Step 28: Naming the save slots

**Goal:** have New Game ask for a name on the on-screen keyboard, keep the
name in the save, and show each slot's name and save time in the slot
picker, with older saves still loading.

**Nodes and settings:**

1. **The keyboard in the slot picker.** Open `shell/slot_picker.tscn`,
   select the root, `SlotPicker`, and click **Instantiate Child Scene**
   (the chain-link button at the top of the Scene dock, **Ctrl+Shift+A**).
   Pick `shell/keyboard.tscn`. It arrives as `Keyboard`, the last child, so
   it draws over the panel, and it fills the screen as its own scene does.
   Save.

   ![The SlotPicker scene with the Keyboard instance boxed as its last child, under Dim and Panel, and the small keyboard frame drawn over the slots in the 2D view](../../docs/img/07/step-28-scene.png)
2. **The code.** Replace `shell/keyboard.gd` (a signal to await),
   `shell/saves.gd` (the name), `shell/slot_picker.gd` (asks and shows
   names) and `shell/title.gd` (passes the name on) with the code below.
3. **A comment that was wrong.** In `scripts/game.gd`, the comment on
   `SAVE_VERSION` says to raise it "when the save holds something new".
   This game has added keys since step 20 without raising it, and this
   step adds another. Replace the comment with: *A new key doesn't need a
   new version: a save without it gets the key's default when it loads.
   Raise it only when an old save can't be read the new way, such as a key
   whose meaning changed.*

**Code:** `shell/keyboard.gd`, with `answered`:

```gdscript
# SPDX-License-Identifier: MIT
class_name OnScreenKeyboard
extends Control
## A keyboard on the screen, for typing a name with a controller alone: the
## letters A to Z in rows of seven, with Space, Delete and Done below. Every
## key is a Button made in code. The shoulder buttons delete and add a
## space, Start is Done, and the cancel button backs out. A real keyboard
## types straight in, and Enter is Done. Open it with open(); it emits
## submitted with the text, or canceled, and then answered either way.
##
## Run on its own (F6), it opens itself and prints what it gives back.

signal submitted(text: String)
signal canceled
## Emitted after submitted or canceled: the text, or null when the player
## backed out. One signal for both, so a menu can await the answer.
signal answered(text: Variant)

## The letter keys, row by row. Space, Delete and Done make the last row.
const ROWS: Array[String] = ["ABCDEFG", "HIJKLMN", "OPQRSTU", "VWXYZ"]
## The longest text it takes.
const MOST_LETTERS := 10
## A letter key's smallest size, and the gap between keys, in pixels.
const KEY_SIZE := Vector2(16, 16)
const GAP := 2
## How big a key jumps when it types, and how long it takes to settle.
const BOUNCE := Vector2(1.3, 1.3)
const BOUNCE_TIME := 0.2
## Where the key pictures are in hud_icons.png: normal, lit, pressed; and
## the frame round the text.
const KEY_REGIONS: Array[Rect2] = [Rect2(0, 32, 16, 16), Rect2(16, 32, 16, 16), Rect2(32, 32, 16, 16)]
const FIELD_REGION := Rect2(32, 16, 16, 16)
## The letters' colour on a grey key; a lit key keeps the theme's.
const INK := Color(0.08, 0.09, 0.28)
const ICONS: Texture2D = preload("res://assets/ui/hud_icons.png")
const KEY_SOUND: AudioStream = preload("res://assets/audio/sfx_key.wav")
const DELETE_SOUND: AudioStream = preload("res://assets/audio/sfx_delete.wav")
const DONE_SOUND: AudioStream = preload("res://assets/audio/ui_confirm.wav")
const BACK_SOUND: AudioStream = preload("res://assets/audio/ui_back.wav")

## The text typed so far.
var text := ""

# The key for each letter, and " " for Space.
var _keys: Dictionary[String, Button] = {}
var _delete_key: Button
var _done_key: Button
# The keys row by row, how many letters wide each key is, and the column
# under the middle of each (the letters are columns 0 to 6), for moving the
# focus up and down.
var _rows: Array[Array] = []
var _widths: Dictionary[Button, int] = {}
var _middles: Dictionary[Button, float] = {}

@onready var _heading: Label = $Panel/Box/Top/Heading
@onready var _field: Label = $Panel/Box/Top/Field
@onready var _rows_box: VBoxContainer = $Panel/Box/Rows
@onready var _hints: HBoxContainer = $Panel/Box/Hints
@onready var _sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	hide()
	_field.add_theme_stylebox_override(&"normal", _picture(FIELD_REGION))
	for letters in ROWS:
		var row := _add_row()
		for column in letters.length():
			var letter := letters[column]
			var key := _add_key(row, letter, column, 1)
			key.pressed.connect(_type.bind(letter))
			_keys[letter] = key
	var last := _add_row()
	var space := _add_key(last, "Space", 0, 3)
	space.pressed.connect(_type.bind(" "))
	_keys[" "] = space
	_delete_key = _add_key(last, "Delete", 3, 2)
	_delete_key.pressed.connect(_delete)
	_done_key = _add_key(last, "Done", 5, 2)
	_done_key.pressed.connect(_done)
	_link_keys()
	if get_tree().current_scene == self:
		submitted.connect(func(typed: String) -> void: print("submitted: ", typed))
		canceled.connect(func() -> void: print("canceled"))
		open.call_deferred("Type a name")


# Every key press that types or ends the typing comes here first, before
# the menus behind: a letter on a real keyboard would otherwise move the
# focus, and Space or Enter would press the focused key.
func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	var letter := _letter_of(event)
	if event.is_action_pressed(&"text_delete", true):
		_delete()
	elif event.is_action_pressed(&"text_space", true):
		_type(" ")
	elif event.is_action_pressed(&"text_done"):
		_done()
	elif event.is_action_pressed(&"ui_cancel"):
		_cancel()
	elif letter != "":
		_type(letter)
	else:
		return
	get_viewport().set_input_as_handled()


## Shows the keyboard with a heading, such as "Name this slot", and the
## text to start from, and focuses A. With Large text there is no room for
## the button prompts: Space, Delete and Done are keys too.
func open(heading: String, start_text := "") -> void:
	_heading.text = heading
	text = start_text.left(MOST_LETTERS)
	_show_text()
	_hints.visible = not Settings.large_text
	_size_keys()
	show()
	_keys["A"].grab_focus()


func _type(letter: String) -> void:
	if text.length() >= MOST_LETTERS:
		return
	text += letter
	_show_text()
	_bounce(_keys[letter])
	_play(KEY_SOUND)


func _delete() -> void:
	if text.is_empty():
		return
	text = text.left(-1)
	_show_text()
	_bounce(_delete_key)
	_play(DELETE_SOUND)


func _done() -> void:
	_play(DONE_SOUND)
	hide()
	submitted.emit(text.strip_edges())
	answered.emit(text.strip_edges())


func _cancel() -> void:
	_play(BACK_SOUND)
	hide()
	canceled.emit()
	answered.emit(null)


# The text, with a line after it while there is room for more.
func _show_text() -> void:
	_field.text = text + ("_" if text.length() < MOST_LETTERS else "")


func _add_row() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", GAP)
	_rows_box.add_child(row)
	_rows.append([])
	return row


# A key `width` letters wide, its left side over `column`.
func _add_key(row: HBoxContainer, label: String, column: int, width: int) -> Button:
	var key := Button.new()
	key.text = label
	key.add_theme_stylebox_override(&"normal", _picture(KEY_REGIONS[0]))
	key.add_theme_stylebox_override(&"hover", _picture(KEY_REGIONS[1]))
	key.add_theme_stylebox_override(&"focus", _picture(KEY_REGIONS[1]))
	key.add_theme_stylebox_override(&"pressed", _picture(KEY_REGIONS[2]))
	key.add_theme_stylebox_override(&"hover_pressed", _picture(KEY_REGIONS[2]))
	for state: StringName in [&"font_color", &"font_pressed_color", &"font_hover_pressed_color"]:
		key.add_theme_color_override(state, INK)
	# A lit key shows the focus; the focus cursor's hand would cover the
	# key beside it, so the keys join the group it leaves alone.
	key.add_to_group(&"no_cursor")
	# 4.7's transform offsets: the key can grow and shrink round its middle
	# without moving any other key in the row.
	key.offset_transform_enabled = true
	key.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
	key.mouse_entered.connect(key.grab_focus)
	row.add_child(key)
	_rows[-1].append(key)
	_widths[key] = width
	_middles[key] = column + (width - 1) / 2.0
	return key


# Every letter key takes the width of the widest letter, at least KEY_SIZE,
# so the columns stay in line when Large text makes M and W wider than I.
# A wide key spans that many letters and the gaps between them.
func _size_keys() -> void:
	var letter_width := KEY_SIZE.x
	for key: Button in _widths:
		if _widths[key] == 1:
			letter_width = maxf(letter_width, key.get_minimum_size().x)
	for key: Button in _widths:
		var width := _widths[key]
		key.custom_minimum_size = Vector2(width * letter_width + (width - 1) * GAP, KEY_SIZE.y)


# Left and right go along a row, up and down to the key nearest above or
# below; every edge wraps round.
func _link_keys() -> void:
	for r in _rows.size():
		var row: Array = _rows[r]
		for i in row.size():
			var key: Button = row[i]
			key.focus_neighbor_left = key.get_path_to(row[i - 1])
			key.focus_neighbor_right = key.get_path_to(row[(i + 1) % row.size()])
			key.focus_neighbor_top = key.get_path_to(_nearest(_rows[r - 1], key))
			key.focus_neighbor_bottom = key.get_path_to(_nearest(_rows[(r + 1) % _rows.size()], key))


func _nearest(row: Array, key: Button) -> Button:
	var best: Button = row[0]
	for other: Button in row:
		if absf(_middles[other] - _middles[key]) < absf(_middles[best] - _middles[key]):
			best = other
	return best


# A nine-slice picture from hud_icons.png, for a key or the text's frame.
func _picture(region: Rect2) -> StyleBoxTexture:
	var picture := AtlasTexture.new()
	picture.atlas = ICONS
	picture.region = region
	var style := StyleBoxTexture.new()
	style.texture = picture
	style.set_texture_margin_all(5)
	style.set_content_margin_all(3)
	return style


# The letter a real keyboard's key types, in capitals, or "".
func _letter_of(event: InputEvent) -> String:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.unicode == 0 or key.ctrl_pressed or key.alt_pressed:
		return ""
	var letter := char(key.unicode).to_upper()
	return letter if _keys.has(letter) and letter != " " else ""


# The key grows, then settles back: 4.7 scales it about its middle.
func _bounce(key: Button) -> void:
	key.offset_transform_scale = BOUNCE
	var tween := key.create_tween()
	tween.tween_property(key, "offset_transform_scale", Vector2.ONE, BOUNCE_TIME) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _play(stream: AudioStream) -> void:
	_sound.stream = stream
	_sound.play()
```

`shell/saves.gd`, with `slot_name` and `name_of()`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## The three save slots, user://saves/slot_1.json to slot_3.json, and the run
## being played. A save is written to slot_N.json.tmp first and then renamed
## over slot_N.json, and the good save it replaces is kept as slot_N.json.bak.
## A crash while writing never leaves a half-written save, and a slot whose
## main file is missing or broken loads its .bak. An autoload, reached as
## Saves.
##
## Saves knows nothing about the game. The game says what a new run holds
## (defaults) and which save format it writes (version), and keeps its own
## values in state.

## Emitted just before a slot is written, so the game can put anything it
## keeps elsewhere into state first.
signal saving

const SLOTS := 3

## Where the saves go. The tests point it at a folder of their own.
var save_dir := "user://saves"
## The save format's version. A save from a later version counts as broken.
var version := 1
## A new run's state. A save that is missing a key gets the key's value from
## here when it loads.
var defaults: Dictionary = {}
## The slot this run saves to, 1 to 3.
var slot := 1
## The run's name, typed at New Game; "" for a run with none.
var slot_name := ""
## The run's state, saved and loaded whole.
var state: Dictionary = {}


## Starts a new run, with a name, that will save to a slot.
func new_run(to_slot: int, run_name := "") -> void:
	slot = to_slot
	slot_name = run_name
	state = defaults.duplicate(true)


func slot_path(n: int) -> String:
	return "%s/slot_%d.json" % [save_dir, n]


## Saves the run to its slot. Returns OK, or the error that stopped it.
func save_run() -> Error:
	saving.emit()
	DirAccess.make_dir_recursive_absolute(save_dir)
	var path := slot_path(slot)
	var data := {"version": version, "saved_at": Time.get_datetime_string_from_system(),
			"name": slot_name, "state": state}
	var file := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	# Only a good save becomes the backup; a broken one is just replaced.
	if not _read(path).is_empty():
		DirAccess.rename_absolute(path, path + ".bak")
	return DirAccess.rename_absolute(path + ".tmp", path)


## Loads a slot, from its .bak if the main file is missing or broken. Returns
## false, and changes nothing, if neither is good.
func load_run(n: int) -> bool:
	var data := _good_save(n)
	if data.is_empty():
		return false
	slot = n
	# A save made before saves had names has no "name": get() gives the
	# default instead, so old saves still load.
	slot_name = str(data.get("name", ""))
	state = defaults.duplicate(true)
	state.merge(data["state"], true)
	return true


## When the slot was last saved, as "2026-12-05T14:03:00", or "" if the slot
## has no good save.
func saved_at(n: int) -> String:
	return str(_good_save(n).get("saved_at", ""))


## The name the slot was saved with, or "" if it has none: an empty slot, or
## a save from before names.
func name_of(n: int) -> String:
	return str(_good_save(n).get("name", ""))


func has_any_save() -> bool:
	for n in range(1, SLOTS + 1):
		if saved_at(n) != "":
			return true
	return false


# A slot's save, from its .bak if the main file is missing or broken, or an
# empty Dictionary if neither is good.
func _good_save(n: int) -> Dictionary:
	var data := _read(slot_path(n))
	if data.is_empty():
		data = _read(slot_path(n) + ".bak")
	return data


# A save file's contents if it is good: JSON holding a version this game
# knows and a state. A missing or broken file gives an empty Dictionary.
func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or json.data is not Dictionary:
		return {}
	var data: Dictionary = json.data
	var saved_version: Variant = data.get("version")
	if saved_version is not float or saved_version < 1 or saved_version > version:
		return {}
	if data.get("state") is not Dictionary:
		return {}
	return data
```

`shell/slot_picker.gd`, which awaits the keyboard:

```gdscript
# SPDX-License-Identifier: MIT
class_name SlotPicker
extends Control
## Picks one of the three save slots: any slot for a new game, or a slot with
## a save to continue. Each slot shows its name and when it was saved. For a
## new game the player names the save on the on-screen keyboard. Emits chosen
## with the slot's number and name, or closed when the player backs out.

signal chosen(slot: int, slot_name: String)
signal closed

# Whether the picker is open for a new game (true) or to continue (false).
var _for_new_game := true

@onready var _menu: MenuButtons = $Panel/Menu
@onready var _heading: Label = $Panel/Menu/Heading
@onready var _slots: Array[Button] = [$Panel/Menu/Slot1, $Panel/Menu/Slot2, $Panel/Menu/Slot3]
@onready var _back: Button = $Panel/Menu/Back
@onready var _keyboard: OnScreenKeyboard = $Keyboard


func _ready() -> void:
	hide()
	for i in _slots.size():
		_slots[i].pressed.connect(_on_slot_pressed.bind(i + 1))
	_back.pressed.connect(close)


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and (event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause")):
		close()
		get_viewport().set_input_as_handled()


## Shows the slots with each one's name and the time it was saved. For a new
## game every slot can be picked (its save is replaced at the next save); to
## continue, only the slots with a save. The focus goes to the slot the
## player was on last, if it can be picked.
func open(for_new_game: bool) -> void:
	_for_new_game = for_new_game
	_heading.text = "New Game" if for_new_game else "Continue"
	for i in _slots.size():
		var saved := Saves.saved_at(i + 1)
		var slot_name := Saves.name_of(i + 1)
		# "2026-12-05T14:03:00" shows as "12-05 14:03".
		var when := saved.substr(5, 11).replace("T", " ") if saved != "" else "empty"
		_slots[i].text = "%s  %s" % [slot_name if slot_name != "" else "Slot %d" % (i + 1), when]
		_menu.set_button_enabled(_slots[i], for_new_game or saved != "")
	show()
	_menu.focus_last()


func close() -> void:
	hide()
	closed.emit()


# To continue, the slot is chosen with the name it was saved with. For a new
# game the keyboard opens over the picker, holding the slot's old name, and
# this function waits at await until the player answers: the game keeps
# running meanwhile. Back on the keyboard returns to the slots.
func _on_slot_pressed(slot: int) -> void:
	var slot_name := Saves.name_of(slot)
	if _for_new_game:
		_keyboard.open("Name this save", slot_name)
		var typed: Variant = await _keyboard.answered
		if typed == null:
			_menu.focus_last()
			return
		slot_name = typed
	hide()
	chosen.emit(slot, slot_name)
```

`shell/title.gd`, whose `_on_slot_chosen()` now takes the name too:

```gdscript
# SPDX-License-Identifier: MIT
extends Control
## The title screen: New Game, Continue, Options and Quit. New Game and
## Continue pick a save slot, then open the game's first scene, which each
## game sets in Game Scene in the Inspector.

## How long the screen takes to fade to black before the game starts.
const FADE_TIME := 0.25

## The scene New Game and Continue open.
@export_file("*.tscn") var game_scene := ""

@onready var _menu: MenuButtons = $Menu
@onready var _new_game: Button = $Menu/NewGame
@onready var _continue: Button = $Menu/Continue
@onready var _options_button: Button = $Menu/Options
@onready var _quit: Button = $Menu/Quit
@onready var _options: OptionsScreen = $Options
@onready var _slot_picker: SlotPicker = $SlotPicker

# Whether the slot picker is open for New Game (true) or Continue (false).
var _for_new_game := true


func _ready() -> void:
	_new_game.pressed.connect(_open_slot_picker.bind(true))
	_continue.pressed.connect(_open_slot_picker.bind(false))
	_slot_picker.chosen.connect(_on_slot_chosen)
	_slot_picker.closed.connect(_on_slot_picker_closed)
	_options_button.pressed.connect(_options.open)
	_options.closed.connect(_menu.focus_last)
	_quit.pressed.connect(_on_quit_pressed)
	_menu.set_button_enabled(_continue, Saves.has_any_save())
	_menu.focus_first()


func _open_slot_picker(for_new_game: bool) -> void:
	_for_new_game = for_new_game
	_slot_picker.open(for_new_game)


func _on_slot_picker_closed() -> void:
	_menu.focus_last()


func _on_slot_chosen(slot: int, slot_name: String) -> void:
	if _for_new_game:
		Saves.new_run(slot, slot_name)
	elif not Saves.load_run(slot):
		_continue.grab_focus()
		return
	if game_scene == "":
		Toast.show_message("No game scene yet: set Game Scene on Title")
		_on_slot_picker_closed()
		return
	# Stop the menu so a second press can't start the game twice.
	_menu.process_mode = Node.PROCESS_MODE_DISABLED
	var fade := create_tween()
	fade.tween_property(self, "modulate", Color.BLACK, FADE_TIME)
	await fade.finished
	get_tree().change_scene_to_file(game_scene)


func _on_quit_pressed() -> void:
	get_tree().quit()
```

**Why it works:** `await _keyboard.answered` stops `_on_slot_pressed()` at
that line and gives the frame back: the game keeps drawing and the
keyboard keeps taking keys. When the keyboard emits `answered`, the
function carries on from the same line, with the signal's value as the
result of `await`. One function then reads top to bottom: open the
keyboard, wait for a name, start the game. Without `await` it would be
split in two, the second half connected to the signal. The keyboard has
two ways to close, and `await` waits for one signal. If it waited for
`submitted` and the player pressed Back, it would never carry on, and it
would still be waiting when the player came back and pressed Done: both
waits would then carry on, starting the game twice. `answered` fires
either way, with `null` for Back, so every `await` ends. The name sits
beside `version` and `saved_at` in the save. A save from before this step
has no `name`: `data.get("name", "")` gives the default instead of an
error, so old saves load with no name and the picker shows them as
`Slot 2`. That is why the version stays 1.

**Screenshot:** ![slot_picker.gd at _on_slot_pressed(): the comment on waiting, then the keyboard opened with the slot's name and var typed: Variant = await _keyboard.answered](../../docs/img/07/step-28.png)

**Checkpoint:** press **F5** and leave the mouse alone.

1. Choose **New Game**, then **Slot 1**. The keyboard opens over the slots
   and asks you to name the save. Type `MIRA` and press **Enter**: the game
   starts.

   ![The keyboard over the slot picker, headed Name this save, with ROWAN typed](../../docs/img/07/step-28-game-name.png)
2. Press **Esc**, choose **Save**, then **Return to Title**. Choose
   **Continue**: Slot 1 reads `MIRA` and the date and time you saved. Choose
   it: the game carries on without asking for a name.

   ![The Continue picker: MIRA with its date and time, Slot 2 with a date from before names, and Slot 3 empty and greyed out](../../docs/img/07/step-28-game.png)
3. Return to the title and choose **New Game**, **Slot 1** again: the
   keyboard holds `MIRA`, ready to keep or change. Press **Esc**: you are
   back on **Slot 1**, and nothing started. Press **Esc** again.
4. Make an old save. Close the game, choose **Project > Open User Data
   Folder**, open `saves/slot_1.json` in a text editor and delete the line
   `"name": "MIRA",`. Save, and run the game again. **Continue** shows
   `Slot 1` and its time, and the save loads.
5. Turn on **Large text** and open **Continue**: names and times still fit
   on the screen.

   ![The same picker with Large text, every line still inside the panel](../../docs/img/07/step-28-game-large.png)

**If it goes wrong:**

- *Choosing a slot does nothing, and the Output says `Error calling from
  signal 'chosen' to callable: 'Control(title.gd)::_on_slot_chosen':
  Method expected 1 argument(s), but called with 2.`* `chosen` now sends
  the name too: give `_on_slot_chosen()` the second parameter,
  `slot_name: String`.
- *After Back, then Done, the game starts twice.* `_on_slot_pressed()`
  awaits `submitted`, which Back never sends: await `answered`.
- *Continue asks for a name.* `open()` doesn't keep `_for_new_game`, or
  `_on_slot_pressed()` doesn't check it.
- *An old save won't load: `Invalid access to property or key 'name' on a
  base object of type 'Dictionary'.`* `load_run()` reads `data["name"]`:
  use `data.get("name", "")`, which gives the default.
- *After Back the hand is gone and no slot is picked out.* The `null`
  branch doesn't call `_menu.focus_last()`.

**Solution:** [solutions/step-28/](solutions/step-28/)

## Wrap-up

### Step 29: How the art and sounds were made, and export

**Goal:** see how the lesson's art and sounds are rebuilt from their
sources, then build the game as a Windows program, `Signals and Event
Bus.exe`.

**Nodes and settings:** the first half is optional and changes nothing in
your project. It runs in the course folder, the one that holds the course's
`tools/` folder and this lesson's `source/` folder. The public copy of the
course has neither, because the art and sounds aren't released for reuse.
If your copy has no `source/` folder, read the table and go on to item 1.

The sources, in `source/` beside this README:

| File | What it is | What it makes |
| --- | --- | --- |
| `art/adventurer.lua` | A Lua script that Aseprite runs | The adventurer's paper doll on two pages, one sheet per layer: body, tunic, hair and sword (6tla), every row tagged with its frames' milliseconds |
| `art/slime.lua` | The same | The slime: idle, hop, hurt and pop, one row each |
| `art/dungeon_tiles.lua` | The same | The ground and wall tiles of the dungeon and of the cave: one layout and one set of tile names, two palettes (`lib/dungeon_themes.lua`) |
| `art/objects.lua` | The same | Everything with states, one row per state: the doors, gates and vault door, the floor switch, the lever, both chests, the spikes and the torch |
| `art/props.lua` | The same | The pot, sign, barrel, statue and bones on one fixed grid, and their shadows on another |
| `art/effects.lua` | The same | The spinning coin; the sparkle, a pot's shards, the hit, the poof and the secret's teal glints |
| `art/hud.lua`, `art/title_logo.lua` | The same | The hearts and coin icon, the focus cursor's hand, the keyboard's keys and text frame; the title |
| `art/course_ui.lua` | The same | Copies the course's font, menu kit, button prompts and brand glyphs into `assets/ui/` |
| `audio/*.bfxr` | Bfxr sound settings, as bfxr.net saves them | The twenty-three sound effects, from `sfx_coin` to `sfx_key` |
| `audio/music_dungeon.ceol` | A Boscaceoil Blue song | The dungeon music |

To run the builds you need Git Bash, Aseprite (1.2.15 or later), the Godot
4.7.2 console build (`Godot_v4.7.2-stable_win64_console.exe`), Node.js with
the Bfxr2 library, and Boscaceoil Blue 3.1.2. Copy
`tools/local.env.example` to `tools/local.env` and put the path to each one
in it; the course's own `README.md` lists them. Then, in Git Bash in the
course folder:

- `bash tools/build_art.sh projects/07-signals-event-bus` prints one line
  per script, then `art ok (33 sheets)`, `make_resources: wrote 19
  resource(s)` and `starter built (107 files)`, and ends with `manifest
  updated (112 files)`.
- `bash tools/build_audio.sh projects/07-signals-event-bus` prints a
  `rendered` line for each of the twenty-three sounds, then `exported` for
  `music_dungeon.wav` with `16 bars, 1693440 frames, 0 clipped`.
- `git status projects/07-signals-event-bus` then lists no file in
  `assets/`: both builds wrote them all again, and nothing changed.

Now the export, in your own project:

1. **Export templates.** If you installed them for an earlier game, Godot
   still has them. If not, choose **Editor > Manage Export Templates**,
   click **Go Online** if it says it's offline, tick **Windows x86_64**
   under **Available Templates > Desktop > Windows** and click **Install
   Selected Templates**.

   ![The Export Template Manager: version 4.7.2.stable on the left; under Installed Templates, Windows x86_64 is boxed](../../docs/img/07/step-29-templates.png)
2. **A folder for the build.** In the FileSystem dock, make a folder named
   `build`.
3. **The Windows preset.** Choose **Project > Export**, click **Add...**
   and pick **Windows Desktop**. Then set:

   | Where | Setting | Value |
   | --- | --- | --- |
   | Above the tabs | **Export Path** | `build/Signals and Event Bus.exe` |
   | **Options** tab | **Binary Format > Embed PCK** | On |
   | **Resources** tab | **Filters to exclude files/folders from project** | `tests/*` |

   ![The Export dialog's Resources tab for the Windows Desktop preset: the box under "Filters to exclude files/folders from project", boxed, reads tests/*](../../docs/img/07/step-29-resources.png)
4. **Export.** Click **Export Project...**, untick **Export With Debug** and
   click **Save**.

**Code:** none.

**Why it works:** an export template is Godot's engine built without the
editor; exporting packs the game's resources beside it, and **Embed PCK**
puts them inside the `.exe`. Signals travel with the scenes: a connection
made in the **Signals** tab is saved in the `.tscn` as a
`[connection]` line, and one made in code is made again every time the
code runs, so the exported game is wired exactly as the editor's. The
`Events` and `FocusCursor` autoloads are in `project.godot`, which is
packed too. Options and saves live in
`%APPDATA%\Godot\app_userdata\Signals and Event Bus`, with `settings.cfg`,
its `.bak` and the `saves` folder, whose slots now carry their names.

**Screenshot:** ![The Export dialog with the Windows Desktop preset: Export Path, boxed, reads build/Signals and Event Bus.exe; on the Options tab, Binary Format > Embed PCK, boxed, is On](../../docs/img/07/step-29.png)

**Checkpoint:** in Windows Explorer, open your project's `build` folder.
`Signals and Event Bus.exe` is there, a little over 100 MB. Double-click
it: the title opens with its music. Put the mouse aside and play with a
controller: name a save on the on-screen keyboard, pull the levers, open
the gate, and reach the vault.

**If it goes wrong:** *the Export dialog says the export templates for this
platform are missing.* Do item 1 again.

**Solution:** [solutions/step-29/](solutions/step-29/)

### Step 30: Run the tests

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
`test_s06_s27_new_game_opens_the_dungeon`, checks something a later step
replaces: from step 28, New Game asks for a name before the dungeon opens.
Many tests check the wiring itself rather than what you see: that a signal
exists with the right arguments, that a connection is made once, or that
no script reaches into another scene by path. The screen runs the tests in
a second Godot with `--fixed-fps 60`: the game's clock then moves a
sixtieth of a second each frame however fast the frames come, so the tests
give the same result on a fast machine and a slow one. Every test saves
into `user://test_saves`, its options too, never over your own saves or
options.

**Screenshot:** ![The test screen open in the editor: run_tests.tscn is boxed in the FileSystem dock, in the tests folder](../../docs/img/07/step-30.png)

**Checkpoint:** with `run_tests.tscn` open, press **F6** (Run Current
Scene).

- PASS lines appear one after another for about fifteen seconds.
- At the end the top line reads **209 passed, 0 failed, 0 pending**, and
  every line is a green PASS.
- Press **Up** and **Down**, or the D-pad or the stick, to scroll. Press
  **Escape**, or **B**, to close the window.

![The test screen after the run: "209 passed, 0 failed, 0 pending" at the top, then green PASS lines, a scroll bar on the right, and the keys along the bottom](../../docs/img/07/step-30-game.png)

**If it goes wrong:** *a red line reads `FAIL test_s23_...` or another
step's number.* The number after `test_s` is the step to look at again, and
the message says what the test expected.

**Solution:** [solutions/step-30/](solutions/step-30/)

## What you built

- **Part 1:** a game that starts, pauses and saves: a dungeon hall on tile
  layers, an adventurer who walks and swings a sword, and save data of the
  game's own in the shell's slots.
- **Part 2:** signals inside one room: a coin's first signal, signals of
  your own with typed arguments, switches and doors wired in the editor,
  a room loader, three levers and a gate counted by their parent, chests
  and pots with connect flags, `await`, slimes, and hearts.
- **Part 3:** signals across scenes: the HUD reached by path (the wrong
  way, on purpose), then the event bus, a lever that opens a door three
  rooms away, a dungeon that remembers, an audit of the bus, an event log
  that shows every signal, and rooms that run on their own.
- **Part 4:** menus from the couch: a focus cursor driven by the viewport's
  signal, menus with no dead ends that remember where you were, an
  on-screen keyboard built in code, and save slots named by awaiting it.
- **Wrap-up:** how the art and sounds are made, a Windows `.exe`, and tests
  that check every step.

Which wire fits, once more, with Part 4's wires added:

| The news | The wire |
| --- | --- |
| something happened to a node, and the node itself cares | its own script, connected in the **Signals** tab |
| many children of one kind, and their parent cares | the parent connects them in `_ready()` |
| a node beside another in the same scene | an editor connection between siblings |
| many alike, and the listener must tell them apart | `bind()`, as each keyboard key binds its letter |
| two siblings that don't know each other | the common parent wires them |
| the same call for every node of a kind | a group call |
| crossing scenes, or many listeners not loaded yet | the bus |
| something the engine already announces, such as the focus moving | the engine's own signal, such as the viewport's `gui_focus_changed` |
| wait for something to end, or for an answer | `await`, on one signal that fires whichever way it ends |

## Exercises

1. **A QWERTY keyboard.** Change `ROWS` in `keyboard.gd` to the three
   rows of a typewriter, `QWERTYUIOP`, `ASDFGHJKL` and `ZXCVBNM`. What does
   `_nearest()` do now that the rows have different lengths, and which keys
   does Space sit under?
2. **A coin streak.** Make a small node in the Dungeon that listens to
   `Events.coin_collected` and shows a toast when five coins are taken
   within three seconds. Which file did you change outside the Dungeon?
   (None should be needed.)
3. **A pressure plate on a channel.** Build a plate that turns a channel on
   while the adventurer stands on it and off when they step away, and put
   one in the store that opens the vault door. Which existing scripts did
   you have to touch?
4. **Audit your own bus.** Add a signal you think belongs on the bus, then
   run step 22's audit on it: who emits it, who hears it, and is any of
   them in the same scene? Open the event log (**F3**) to watch it fire.
5. **Renaming a save.** Add a **Rename** button to the pause menu that
   opens the keyboard with the run's name, awaits `answered`, and saves.
   What must happen when the player presses Back?
6. **A cursor of your own.** Give the focus cursor a second look for
   sliders: when the focused control is a `Range`, point at its grabber
   instead of its left side. Where does the cursor learn which control has
   the focus, and does anything else need to change?
