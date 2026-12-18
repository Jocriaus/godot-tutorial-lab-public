# 04 Shader Studio

**Tested with:** Godot 4.7.2 stable, Compatibility renderer, Windows 10.

You build a spirit hunt in a shrine garden at night, on one screen. A
lantern-bearer walks the garden; the nearest spirit lights up with an
outline, a zap from the lantern makes it flash, and enough zaps dissolve it
into a wisp to collect. A spirit's touch dims the lantern. Collect all
twelve to win. Every one of those effects is a shader you write, and each is
driven by a value your GDScript sets.

**You will learn:** canvas item shaders, `fragment()` and `vertex()`,
uniforms and their hints, UV and TIME, ShaderMaterial, NoiseTexture2D,
shader includes, per-sprite values, global shader uniforms, effects that
read the screen, and how to set all of them from code. Part 3 adds graphics
settings: switches for the costly effects, quality presets and V-Sync.

**Before you start:** the getting-started page and game 01. This lesson
starts from the menus you built there.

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
   - **Project Name:** `Shader Studio`. Godot names the project's folder after
     it: `shader-studio`.
   - **Project Path:** where that folder goes. Click **Browse**, pick a
     folder of your own, such as **Documents**, and leave **Create Folder**
     on.
   - **Renderer:** Compatibility

   Leave **Edit Now** ticked and click **Create**.

   ![The Create New Project dialog: Project Name reads Shader Studio; Project Path ends in shader-studio, with Create Folder on and a green tick; Compatibility is chosen under Renderer. All three are boxed](../../docs/img/04/step-01-create.png)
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

   The first seven are game 01's display settings. The two snap settings
   are new. Close Project Settings.
3. In the **FileSystem** dock, right-click `res://`, choose **Create New >
   Folder...** and make a folder named `scenes`. Make a second folder named
   `scripts`.
4. Choose **Scene > New Scene**. In the Scene dock, click **2D Scene**.
   Double-click the new `Node2D` and rename it `Garden`.
5. Press **Ctrl+S** and save the scene as `res://scenes/garden.tscn`.
6. Right-click `Garden` and choose **Attach Script**. Set **Template** to
   **Object: Empty** and **Path** to `res://scripts/garden.gd`, then click
   **Create**.

**Code:** replace everything in `scripts/garden.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The game scene. For now it only says that the project runs.


func _ready() -> void:
	print("Shader Studio ready")
```

**Why it works:** the game draws at 320×180 and is scaled up into the
1280×720 window in whole steps, so every game pixel becomes a sharp 4×4
square. A lantern-bearer walking at 70 pixels a
second is often *between* two pixels;
without the snap settings Godot would draw them there, and the edges of the
sprite would shimmer as they move. Snapping draws every sprite on a whole
pixel while its real position stays exact.

**Screenshot:** ![Project Settings on the General tab with Advanced Settings on, showing Rendering > 2D: under Snap, Snap 2D Transforms to Pixel and Snap 2D Vertices to Pixel are both On and boxed](../../docs/img/04/step-01.png)

A circular arrow next to a setting means it has been changed; click the
arrow to put the default back.

**Checkpoint:** press **F5**. The first time, Godot asks which scene to run:
click **Select Current**. A 1280×720 window opens, empty and grey, because
the scene has nothing to show yet. The **Output** panel at the bottom of the
editor shows `Shader Studio ready`. Close the window.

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
3. Click `assets/audio/music_garden.wav`. In the **Import** dock (the tab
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
   Drag `assets/audio/music_garden.wav` from the FileSystem dock onto
   **Stream** in the Inspector. Press **Ctrl+S**.

**Code:** none in this step. Read `shell/saves.gd` once: it is game 01's save
code with the game taken out, and step 7 builds on it.

**Why it works:** an autoload is a script or scene that Godot starts before
any other scene and keeps running between scenes, so every scene can reach
it by its name, such as `Settings` or `Saves`. The shell's menus use the
four of them, so they work as soon as the autoloads are registered. The
`.tres` files in `assets/art` are ready-made SpriteFrames, the animation
sets an AnimatedSprite2D plays: one for each layer of the
lantern-bearer, one for each kind of spirit and one for the effects.

**Screenshot:** ![Project Settings on the Globals tab, Autoload section: Settings, Prompts, Toast and Saves are listed in that order with their paths under res://shell and Enable ticked; the list is boxed](../../docs/img/04/step-02.png)

**Checkpoint:**

1. Open `shell/title.tscn` and press **F6** (Run Current Scene). The title
   screen shows the Shader Studio logo and the garden music plays. Press
   **Down** and **Up**: the focus moves between the buttons.
2. Choose **Options**, then **Controls**. The list is empty: you make this
   game's actions in the next step. Press **Escape** twice, then choose
   **Quit**.

![The title screen on a dark blue background: the Shader Studio logo over New Game (in focus), Continue (greyed out), Options and Quit](../../docs/img/04/step-02-game.png)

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
   | `zap` | J | X, the left face button (Joypad Button 2) |
   | `next_target` | K | Right shoulder (Joypad Button 10) |
   | `pause` | Escape | Start (Joypad Button 6) |

2. Set **Deadzone** to `0.25` on the four move actions. Leave the other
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
	&"zap": "Zap",
	&"next_target": "Next target",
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
	&"move_up": "Move up",
	&"move_down": "Move down",
	&"zap": "Zap",
	&"next_target": "Next target",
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

**Screenshot:** ![Project Settings on the Input Map tab: the seven actions move_left to pause, each with its keys and controller inputs listed under it; the four move actions show Deadzone 0.25, and each action's row is boxed](../../docs/img/04/step-03.png)

**Checkpoint:** open `shell/title.tscn` and press **F6**. Choose **Options >
Controls**. The list shows Move left, Move right, Move up, Move down, Zap,
Next target and Pause, each with its keys and controller button. Choose
Zap's key, press **L**: it now reads `L`. Choose **Reset to defaults**: it
reads `J` again. Close the window.

![The Controls screen: a row each for Move left, Move right, Move up, Move down, Zap, Next target and Pause; the Keyboard column reads A, Left down to J, K and Escape, and the Controller column D-pad left down to X, RB and Start](../../docs/img/04/step-03-game.png)

**If it goes wrong:** *a row in Controls shows `-` for both its key and its
button, and the Output panel says the InputMap action doesn't exist.* That
action is in `REMAPPABLE` but spelled differently in the Input Map. Compare
the two spellings letter by letter.

**Solution:** [solutions/step-03/](solutions/step-03/)

### Step 4: The shrine garden

**Goal:** paint the garden on three tile layers, a pond's water under the
moss and hedges round it all, make the hedges and the water solid, and stand
a few props in it.

**Nodes and settings:**

1. **The prop scene.** Choose **Scene > New Scene**, click **Other Node**,
   pick **StaticBody2D** and rename it `Prop`. Give it three children:
   - a **Sprite2D** named `Shadow`: **Texture**
     `assets/art/garden_shadows.png`, **Region > Enabled** on, **Rect**
     (64, 0, 32, 16), and **Position** (0, −1).
   - a **Sprite2D** named `Sprite`: **Texture**
     `assets/art/garden_props.png`, **Offset** (0, −16), **Region >
     Enabled** on and **Rect** (48, 0, 48, 48).
   - a **CollisionShape2D** named `Shape`: **Shape** a new
     **CircleShape2D** with **Radius** 6, and **Position** (0, −3).

   Save it as `res://scenes/prop.tscn`, then attach a script to `Prop` at
   `res://scripts/prop.gd` and give it the code below. Save the script,
   then select `Prop`: the Inspector now has a **Kind** list. Choose
   **Offering Box**, then **Stone Lantern** again: the picture changes in
   the editor, because the script is a `@tool` script.

   ![The prop scene with Prop selected (boxed in the Scene dock): the 2D view shows the stone lantern standing on its shadow with the collision circle round its foot, and the Inspector's Kind, Stone Lantern, is boxed](../../docs/img/04/step-04-prop.png)
2. **The field.** Open `garden.tscn`. Add a **Node2D** child of `Garden`
   named `Field` and set its **Position** to (0, 20). Everything in the
   garden goes under `Field`; the 20 pixels above it are for the HUD in
   step 16.
3. **The TileSet.** Add a **TileMapLayer** child of `Field` named `Floor`.
   In the Inspector, click **Tile Set** and choose **New TileSet**, then
   click the new TileSet: the **TileSet** panel opens at the bottom. Drag
   `assets/art/garden_ground.png` from the FileSystem dock into the panel's
   list of tile sources. Godot offers to create the tiles in the picture;
   click **Yes**. Do the same with `garden_walls.png`, then with
   `garden_water.png`, in that order. Then click the arrow next to **Tile
   Set** in the Inspector, choose **Save As...** and save it as
   `res://scenes/garden_tiles.tres`.
4. **Solid tiles.** Click the Tile Set in the Inspector to show the
   TileSet's own settings, open **Physics Layers** and click **Add
   Element**. In the TileSet panel, select `garden_walls`, click **Paint**,
   open **Select a property editor** and choose **Physics Layer 0**. The
   square under it is the shape each click paints: the whole tile. Click
   every tile in the walls sheet, all eighteen: each turns blue. Then
   select `garden_water` and click its one tile. Leave `garden_ground`
   alone: nothing on the floor is solid.

   ![The TileSet panel's Paint tool on garden_walls with Physics Layer 0 chosen (boxed): the square shape is shown on the left, and every tile of the walls sheet is tinted blue](../../docs/img/04/step-04-physics.png)
5. **Water, Walls and Actors.** Add two more **TileMapLayer** children of
   `Field`, named `Water` and `Walls`, and drag `scenes/garden_tiles.tres`
   from the FileSystem dock onto each one's **Tile Set**. Drag `Water`
   above `Floor` in the Scene dock: the water is drawn first, and the moss
   over it. Then add a **Node2D** child of `Field` named `Actors` and
   switch on its **Ordering > Y Sort Enabled**. `Field`'s children are now
   `Water`, `Floor`, `Walls` and `Actors`, in that order.
6. **Paint the garden.** Select a layer: the **TileMap** panel opens at
   the bottom, with the tile sources on the left and the tools along its
   top (**Paint**, **Line**, **Rect** and **Bucket**, boxed below; hold the
   mouse over an icon to see its name). Click a tile in the atlas, then
   click or drag in the 2D view. Right-click erases.

   ![The TileMap panel with Walls selected (boxed in the Scene dock) and garden_walls shown in the atlas; the Paint, Line, Rect and Bucket tools are boxed](../../docs/img/04/step-04-paint.png)

   Paint this map. The numbers count cells; each cell is 16 pixels.

   ![The whole garden with a cell grid, every column numbered 0 to 19 and every row 0 to 9: hedges all round, the shrine's doorway in the north hedge at columns 9 and 10, a stepping-stone path from there down to a red gate at the bottom, a pond on the left from column 3 to 7 with a plank bridge across its middle row, and two stone lanterns on the right](../../docs/img/04/step-04-game-map.png)

   Each tile is named here by its place in its sheet, as (column, row),
   counting from 0 at the top left.

   | Layer | Tile in the sheet | Cells (column, row) |
   | --- | --- | --- |
   | Water | water (0, 0) | **Rect** from (3, 3) to (7, 4), and from (3, 6) to (7, 7) |
   | Floor | dark moss (0, 0) | **Rect** from (1, 2) to (18, 8) |
   | Floor | *erase* (right-click) | (4, 4), (5, 4), (6, 4), (4, 6), (5, 6), (6, 6): the pond's middle |
   | Floor | light moss (1, 0) | (2, 2), (14, 2), (15, 4), (16, 4), (15, 5), (16, 5), (1, 6), (1, 7), (2, 7), (17, 8) |
   | Floor | moss with flowers (2, 0) | (16, 3), (2, 4), (13, 6), (5, 8) |
   | Floor | stepping stones (3, 0) | (9, 3), (10, 4), (8, 5), (9, 5), (10, 6), (9, 7), (10, 8) |
   | Floor | stepping stones, the other way (4, 0) | (10, 3), (9, 4), (10, 5), (9, 6), (10, 7), (9, 8) |
   | Floor | steps (6, 0) | (9, 2), (10, 2) |
   | Floor | stone slab (7, 0) | (13, 3), (16, 7) |
   | Floor | bank, the pond's four corners (0, 1), (2, 1), (5, 1), (7, 1) | (3, 3), (7, 3), (3, 7), (7, 7) |
   | Floor | bank along the top (1, 1) and the bottom (6, 1) | **Line** along row 3, columns 4 to 6, and along row 7, columns 4 to 6 |
   | Floor | bank on the left (3, 1) and the right (4, 1) | (3, 4) and (3, 6); (7, 4) and (7, 6) |
   | Floor | bridge (5, 0) | **Line** along row 5, columns 3 to 7 |
   | Walls | hedge, edge along the bottom (1, 2) | **Line** along row 0, columns 1 to 18 |
   | Walls | hedge, edge along the top (1, 0) | **Line** along row 9, columns 1 to 18 |
   | Walls | hedge, edge on the right (2, 1) | **Line** down column 0, rows 1 to 8 |
   | Walls | hedge, edge on the left (0, 1) | **Line** down column 19, rows 1 to 8 |
   | Walls | the four inner corners (3, 0), (4, 0), (3, 1), (4, 1) | (0, 0), (19, 0), (0, 9), (19, 9) |
   | Walls | hedge face (5, 0) | **Line** along row 1, columns 1 to 18 |
   | Walls | the shrine's roof (3, 2) and (4, 2) | (9, 0) and (10, 0) |
   | Walls | the shrine's front (5, 1) and (5, 2) | (9, 1) and (10, 1) |

   Paint in the table's order: later rows go over earlier ones. A bank
   tile is moss along one or two sides and empty elsewhere, so the water
   under it shows through.
7. **The props.** Drag `scenes/prop.tscn` onto `Actors` four times, and
   set each one's name, **Kind** and **Position**:

   | Node | Kind | Position |
   | --- | --- | --- |
   | `LanternNorth` | Stone Lantern | (216, 60) |
   | `LanternSouth` | Stone Lantern | (264, 124) |
   | `OfferingBox` | Offering Box | (136, 44) |
   | `BellPost` | Bell Post | (184, 44) |

   Then add a **Sprite2D** child of `Actors` named `Gate`: **Texture**
   `assets/art/garden_props.png`, **Offset** (0, −16), **Region > Enabled**
   on, **Rect** (192, 0, 48, 48), and **Position** (160, 142). The gate is
   only a picture: the lantern-bearer will walk under it. Save.
8. **See the shapes.** In the editor's menu, switch on **Debug > Visible
   Collision Shapes**. From now on a running game draws every collision
   shape over the picture. Switch it off again after this step: the
   effects in Part 2 are easier to see without it.

**Code:** `scripts/prop.gd`:

```gdscript
# SPDX-License-Identifier: MIT
@tool
class_name Prop
extends StaticBody2D
## A solid garden prop. One scene serves for all of them: `kind` picks which
## picture of the props sheet the sprite shows.

## The props, in the order they stand in assets/art/garden_props.png.
enum Kind { REEDS, STONE_LANTERN, OFFERING_BOX, BELL_POST, GATE }

## The size of one cell of the props sheet, in pixels.
const CELL := Vector2(48, 48)

## Which prop this is.
@export var kind := Kind.STONE_LANTERN:
	set(value):
		kind = value
		_show_kind()


func _ready() -> void:
	_show_kind()


func _show_kind() -> void:
	# The setter also runs while the scene loads, before the sprite exists.
	if not is_node_ready():
		return
	($Sprite as Sprite2D).region_rect = Rect2(Vector2(kind * CELL.x, 0), CELL)
```

**Why it works:** a TileMapLayer draws a grid of tiles from a TileSet, and
the TileSet's physics layer gives each painted hedge and water tile a
collision polygon, a square the size of the tile. The water is a layer of
its own *under* the floor so that step 14 can put one shader on it and move
all of it at once. In `prop.gd`, `@export` puts `kind` in the Inspector,
its `set` block runs whenever the value changes, and `@tool` makes the
script run in the editor too, so you see the prop you chose while you place
it. Each picture in the props sheet is 48 pixels wide, so prop number
`kind` starts at `kind * 48`.

**Screenshot:** ![The TileSet panel at the bottom of the editor: the tile sources list (boxed) holds garden_ground, garden_walls and garden_water, the ground sheet is shown with its tiles outlined, and the Inspector's Tile Set (boxed) is the garden TileSet](../../docs/img/04/step-04.png)

**Checkpoint:** press **F5**. The garden fills the window under an empty
grey strip. With **Visible Collision Shapes** on, the hedges, the shrine and
the pond are tinted blue, and each of the four props has a blue circle
round its foot. The moss, the path and the bridge have no tint: nothing
there is solid.

![The garden running with collision shapes shown: the hedges all round, the shrine's front and the pond's two halves are tinted blue, each prop has a blue circle at its foot, and the moss, the path and the bridge have no tint](../../docs/img/04/step-04-game.png)

**If it goes wrong:**

- *The pond is plain green, with no water.* The pond's middle still has
  floor tiles over the water: erase the six cells in the table's third row.
- *The water covers the bank's moss.* `Water` is below `Floor` in the Scene
  dock, so it is drawn last. Drag it above `Floor`.
- *The Inspector has no Kind list on a prop.* The script has an error, or
  isn't saved. Open `prop.gd` and compare it with the code above.

**Solution:** [solutions/step-04/](solutions/step-04/)

### Step 5: The lantern-bearer

**Goal:** build the lantern-bearer from five animated layers, walk them round
the garden in eight directions, and have the hedges, the pond and the props
stop them.

**Nodes and settings:**

1. **The lantern-bearer's scene.** Choose **Scene > New Scene**, click **Other
   Node**, pick **CharacterBody2D** and rename it `Bearer`. In the
   Inspector, set **Motion Mode** to **Floating**.
2. **Shadow.** Add a **Sprite2D** child named `Shadow`: **Texture**
   `assets/art/garden_shadows.png`, **Region > Enabled** on, **Rect**
   (32, 0, 32, 16), and **Position** (0, −1).
3. **The first layer.** Add an **AnimatedSprite2D** child named `Body`.
   Drag `assets/art/char_bearer_0bas_body_v01.tres` from the FileSystem
   dock onto **Sprite Frames**. Set **Animation** to `idle_down` and
   **Offset** to (0, −12). The body's feet now stand on the scene's origin.
4. **The other four layers.** Select `Body` and press **Ctrl+D** four
   times. Rename the copies and drag each one's file onto its **Sprite
   Frames**. Their order in the Scene dock is the order they are drawn in,
   so keep it as in this table:

   | Node | Sprite Frames |
   | --- | --- |
   | `Body` | `char_bearer_0bas_body_v01.tres` |
   | `Robe` | `char_bearer_1out_robe_v01.tres` |
   | `Hair` | `char_bearer_4har_hair_v01.tres` |
   | `Hat` | `char_bearer_5hat_shat_v01.tres` |
   | `Lantern` | `char_bearer_6tla_lant_v01.tres` |

   ![The lantern-bearer's scene with Body selected (boxed in the Scene dock): the 2D view shows the lantern-bearer standing on the origin, and the Inspector's Sprite Frames, the body's SpriteFrames file, and Offset (0, -12) are boxed](../../docs/img/04/step-05-layer.png)
5. **The feet.** Add a **CollisionShape2D** child named `Shape`: **Shape** a
   new **CapsuleShape2D** with **Radius** 3 and **Height** 10. Set
   **Transform > Rotation** to 90 and **Position** to (0, −3). The capsule
   lies on its side across the lantern-bearer's feet, 10 pixels wide and 6 high.
6. Save the scene as `res://scenes/bearer.tscn`, then attach a script to
   `Bearer` at `res://scripts/bearer.gd`.
7. **Into the garden.** Open `garden.tscn`. Drag `scenes/bearer.tscn` onto
   `Actors` and set the new `Bearer`'s **Position** to (160, 120). Save.

**Code:** replace everything in `scripts/bearer.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Bearer
extends CharacterBody2D
## The lantern-bearer. The move actions walk them in eight directions, and
## they face the way they last moved.

## Walking speed, in pixels per second.
const SPEED := 70.0

## The way the lantern-bearer faces: "down", "up", "left" or "right".
var facing := "down"

@onready var _layers: Array[AnimatedSprite2D] = [$Body, $Robe, $Hair, $Hat, $Lantern]


func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = direction * SPEED
	move_and_slide()

	if direction != Vector2.ZERO:
		facing = _facing_for(direction)
	# Every layer plays the same animation, so the doll stays in one piece.
	var animation := ("walk_" if direction != Vector2.ZERO else "idle_") + facing
	for layer in _layers:
		layer.play(animation)


func _facing_for(direction: Vector2) -> String:
	if absf(direction.x) > absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"
```

**Why it works:** a CharacterBody2D moves only when its script says so.
`move_and_slide()` moves it by `velocity` and slides it along anything
solid, and Floating mode leaves out floors and gravity, which a top-down
game doesn't have. `Input.get_vector` never returns a vector longer than 1,
so a diagonal is no faster than a straight line. Only the feet collide, so
the lantern-bearer's hat can overlap the hedge behind them; and because
`Actors` sorts its children by Y, whoever stands lower on the screen is
drawn in front. A prop's position is its foot, so the lantern-bearer goes
behind its top and in front of its base.

**Screenshot:** ![The lantern-bearer's scene with Bearer selected: the Scene dock lists Shadow, Body, Robe, Hair, Hat, Lantern and Shape, each boxed; the 2D view shows the lantern-bearer with the capsule across their feet; Motion Mode Floating is boxed in the Inspector](../../docs/img/04/step-05.png)

**Checkpoint:** press **F5**. The lantern-bearer stands on the path, facing
you.

1. Hold **D** (or **Right**, or push the left stick): the lantern-bearer
   walks right and faces that way. Try all four directions, then two keys
   at once: they walk diagonally at the same speed.
2. Walk into the south hedge and into a stone lantern: the lantern-bearer
   stops, and slides along the hedge if you hold a diagonal.
3. Walk left from the path into the pond: its bank stops you. Then walk
   left along the bridge: you cross to the far side.
4. Walk up the path from the bottom: the gate's beam passes in front of the
   lantern-bearer. Walk up behind a stone lantern: its top hides their
   body.

![The lantern-bearer walking up the path at the bottom of the garden: the gate's dark beam crosses in front of their body](../../docs/img/04/step-05-game.png)

**If it goes wrong:**

- *The game stops with `Node not found: "Hat"` (or another layer).* A
  layer's name in the Scene dock isn't the one the script looks for. The
  five names are `Body`, `Robe`, `Hair`, `Hat` and `Lantern`.
- *The lantern-bearer's feet hang in the air above the shadow.* A layer's
  **Offset** isn't (0, −12). Set it on all five.

**Solution:** [solutions/step-05/](solutions/step-05/)

### Step 6: Title and pause around the garden

**Goal:** start the game from the shell's title screen, play the garden's
music, and pause with the shell's pause menu.

**Nodes and settings:**

1. **From the title.** Open `shell/title.tscn`. Select `Title` and set
   **Game Scene** in the Inspector to `res://scenes/garden.tscn`. Save.
2. **The main scene.** Open **Project > Project Settings**. Set
   **Application > Run > Main Scene** (`main_scene`) to
   `res://shell/title.tscn`.
3. **Music and pause in the garden.** Open `garden.tscn`. Add an
   **AudioStreamPlayer** child of `Garden` named `Music`: **Stream**
   `music_garden.wav`, **Autoplay** on, **Bus** `Music`. Drag
   `shell/pause_menu.tscn` onto `Garden`; it is named `PauseMenu`. Click the
   eye next to `PauseMenu` to hide it: in the editor it covers the garden,
   and the game shows it when it's needed. Save.

**Code:** none in this step.

**Why it works:** pausing the tree stops every node whose **Process Mode**
is Inherit, which is the default: the lantern-bearer's script stops being called,
and their AnimatedSprite2D layers stop on the frame they were showing. The
pause menu's Process Mode is Always, so it alone keeps working, and its
`pause` action closes it again.

**Screenshot:** ![The game's title screen: the Shader Studio logo over New Game (in focus), Continue (greyed out), Options and Quit](../../docs/img/04/step-06-game.png)

**Checkpoint:** press **F5**.

1. The title screen shows. Choose **New Game**, then **Slot 1**: the screen
   fades, the garden opens and its music plays.
2. Hold **D** and press **Escape** (or **Start**): the pause menu opens and
   the lantern-bearer stops in mid-stride. Choose **Resume**: they walk on.
3. Pause again and choose **Return to Title**.

![The pause menu over the dimmed garden: a panel headed Paused with Resume (in focus), Options, Save and Return to Title, and the prompts Enter Select and Escape Back](../../docs/img/04/step-06-game-pause.png)

**If it goes wrong:** *New Game shows "No game scene yet".* Title's **Game
Scene** is empty: do item 1 again, and save `title.tscn`.

**Solution:** [solutions/step-06/](solutions/step-06/)

### Step 7: Save data for this game

**Goal:** decide what a save holds for this game, which spirits are
collected, the light left in the lantern and the best time, and check that a save round-trips through the shell's save slots.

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
## This game's save data, kept in the shell's Saves: which spirits have been
## collected, the light left in the lantern, the time the hunt has taken and
## the best time for a whole hunt. An autoload, reached as Game.

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The lantern's full light.
const MAX_LIGHT := 5
## How many spirits the garden holds.
const SPIRITS := 12


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new hunt: nothing collected, a full lantern, no time spent and no
	# best time yet.
	Saves.defaults = {"collected": [], "light": MAX_LIGHT, "time": 0.0, "best_time": 0.0}


## The numbers of the spirits collected so far, each from 0 to SPIRITS - 1.
func collected() -> Array[int]:
	var numbers: Array[int] = []
	# JSON has one kind of number, so a loaded save holds 3.0, not 3.
	for number: Variant in Saves.state.get("collected", []):
		numbers.append(int(number))
	return numbers


## Whether the spirit with this number has been collected.
func is_collected(number: int) -> bool:
	return number in collected()


## Records a collected spirit. Collecting one twice changes nothing.
func collect(number: int) -> void:
	if is_collected(number):
		return
	var numbers := collected()
	numbers.append(number)
	Saves.state["collected"] = numbers


## The light left in the lantern, from 0 to MAX_LIGHT.
func light() -> int:
	return int(Saves.state.get("light", MAX_LIGHT))


## Sets the light left, kept between 0 and MAX_LIGHT.
func set_light(value: int) -> void:
	Saves.state["light"] = clampi(value, 0, MAX_LIGHT)


## The time this hunt has taken so far, in seconds.
func time() -> float:
	return float(Saves.state.get("time", 0.0))


## Adds to the time this hunt has taken.
func add_time(seconds: float) -> void:
	Saves.state["time"] = time() + seconds


## The fastest whole hunt in this save, in seconds, or 0 if none is finished.
func best_time() -> float:
	return float(Saves.state.get("best_time", 0.0))
```

And replace `scripts/garden.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The game scene. For now it says which save slot it plays in and how far
## that save has got.


func _ready() -> void:
	print("Shader Studio ready: slot %d, %d of %d spirits, light %d" % [
			Saves.slot, Game.collected().size(), Game.SPIRITS, Game.light()])
```

**Why it works:** the shell's `Saves` writes and reads the slots, keeps the
`.tmp` and `.bak` files, and checks each save's version, but it knows nothing
about this game. `Game` tells it what a new hunt holds (`defaults`) and which
version it writes, and keeps its values in `Saves.state`. Autoloads start in
the order listed, so `Game` starts after `Saves` and can set it up. JSON has only one kind
of number, so a loaded list of spirits holds `3.0` where `3` was saved;
`collected()` turns each one back into an `int`. There are no spirits to
collect yet, so the checkpoint changes the save by hand.

**Screenshot:** ![The game paused over the garden: the pause menu's heading reads Saved above Resume, Options, Save and Return to Title](../../docs/img/04/step-07-game.png)

**Checkpoint:**

1. Press **F5**, choose **New Game > Slot 1**. The Output panel shows
   `Shader Studio ready: slot 1, 0 of 12 spirits, light 5`.
2. Press **Escape** and choose **Save**: the heading says **Saved**. Choose
   **Return to Title**: **Continue** is enabled now.
3. Leave the game running. In the editor, choose **Project > Open User Data
   Folder**, open `saves`, and open `slot_1.json` in Notepad. Change
   `"light": 5` to `"light": 2` and save the file.
4. In the game, choose **Continue > Slot 1**. The Output panel shows
   `light 2`: the game loaded what you saved.

**If it goes wrong:** *Continue > Slot 1 says light 5 after the edit.*
Notepad didn't save, or the file is broken (a missing comma, say), so the
game loaded the `.bak` copy instead. Fix the file and try again.

**Solution:** [solutions/step-07/](solutions/step-07/)

## Part 2: the effects

A *shader* is a small program that runs on the graphics card. This part
uses the kind Godot calls a `canvas_item` shader, which is for anything 2D.
It can have two functions: `vertex()` runs once for each corner of what is
drawn, and `fragment()` runs once for every pixel, and decides that pixel's
colour. A shader's settings are called *uniforms*; a script changes what a
shader does by setting them.

Switch **Debug > Visible Collision Shapes** off before you go on.

### Step 8: A first shader: flash

**Goal:** make a spirit, give its sprite a shader that can turn it white, and
set the shader's one uniform from the Inspector and then from a script.

**Nodes and settings:**

1. **The spirit scene.** Choose **Scene > New Scene**, click **Other Node**,
   pick **Area2D** and rename it `Spirit`. Give it three children:
   - a **Sprite2D** named `Shadow`: **Texture**
     `assets/art/garden_shadows.png`, **Region > Enabled** on and **Rect**
     (0, 0, 32, 16).
   - an **AnimatedSprite2D** named `Sprite`: **Sprite Frames**
     `assets/art/garden_spirit_wisp.tres`, **Animation** `drift` and
     **Offset** (0, −12).
   - a **CollisionShape2D** named `Shape`: **Shape** a new
     **CircleShape2D** with **Radius** 6, and **Position** (0, −6).

   Save it as `res://scenes/spirit.tscn`.
2. **The shader file.** In the FileSystem dock, make a folder named
   `shaders`. Right-click it, choose **Create New > Resource...**, pick
   **Shader** and click **Create**. In the dialog, leave **Type** on
   **Shader** and **Mode** on **Canvas Item**, set **Path** to
   `res://shaders/spirit.gdshader` and click **Create**. Double-click the
   new file: the **Shader Editor** opens at the bottom. Replace everything
   in it with the code below and press **Ctrl+S**.
3. **The material.** Select `Sprite`. In the Inspector, open **CanvasItem >
   Material**, click the empty **Material** field and choose **New
   ShaderMaterial**. Click the new material to open it, and drag
   `shaders/spirit.gdshader` from the FileSystem dock onto its **Shader**
   field. A **Shader Parameters** group appears, with one slider:
   **Flash**.
4. **Try it.** Drag **Flash** from 0 to 1 and back: in the 2D view the
   spirit turns white and back. Leave it at 0.
5. Attach a script to `Spirit` at `res://scripts/spirit.gd`, with the code
   below.
6. **Into the garden.** Open `garden.tscn`, drag `scenes/spirit.tscn` onto
   `Actors` and set the new `Spirit`'s **Position** to (208, 104). Save.

**Code:** `shaders/spirit.gdshader`:

```glsl
shader_type canvas_item;

// How far the sprite is turned to white: 0 leaves it as drawn, 1 is all white.
uniform float flash : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	// COLOR arrives holding the sprite's own pixel. mix() blends from its
	// first value to its second by the third.
	COLOR.rgb = mix(COLOR.rgb, vec3(1.0), flash);
}
```

`scripts/spirit.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Spirit
extends Area2D
## A spirit. For now it drifts on the spot, and flashes white when the
## lantern-bearer touches it.

## How long a flash takes to fade, in seconds.
const FLASH_TIME := 0.3

@onready var _sprite: AnimatedSprite2D = $Sprite


func _ready() -> void:
	_sprite.play(&"drift")
	body_entered.connect(_on_body_entered)


## Turns the spirit white, then fades it back to its own colours.
func flash() -> void:
	var sprite_material := _sprite.material as ShaderMaterial
	sprite_material.set_shader_parameter(&"flash", 1.0)
	# A shader's uniforms are properties of its material, named
	# shader_parameter/<uniform>, so a tween can run one like any other.
	var tween := create_tween()
	tween.tween_property(sprite_material, "shader_parameter/flash", 0.0, FLASH_TIME)


func _on_body_entered(body: Node2D) -> void:
	if body is Bearer:
		flash()
```

**Why it works:** `fragment()` runs for every pixel the sprite covers, and
`COLOR` is that pixel's colour: it arrives holding the sprite's own picture,
and whatever the function leaves in it is drawn. A `uniform` is a value the
shader is given from outside, and the hint after its colon tells the
Inspector to show a slider from 0 to 1. A material's uniforms are also
properties named `shader_parameter/<name>`, so `set_shader_parameter` sets
one at once and a Tween can run one over time.

**Screenshot:** ![The spirit scene with the sprite's material open in the Inspector: a ShaderMaterial with spirit.gdshader in Shader and Flash under Shader Parameters, both boxed](../../docs/img/04/step-08.png)

**Checkpoint:** press **F5** and choose **New Game > Slot 1**. A pale spirit
floats to the right of the path. Walk into it: it flashes white and fades
back over a third of a second. Walk away and into it again: it flashes
again.

![The lantern-bearer standing against a spirit that has turned white](../../docs/img/04/step-08-game.png)

**If it goes wrong:**

- *The Shader Editor marks a line in red and shows an error under the
  code.* A shader with a mistake in it doesn't run at all. Shader code is
  stricter than GDScript: every statement ends
  with `;`, and a number that can have a fraction needs its point, `1.0`
  and never `1`.
- *Nothing flashes.* The material isn't on `Sprite`, or its **Shader** field
  is empty. Do item 3 again.

**Solution:** [solutions/step-08/](solutions/step-08/)

### Step 9: Spirits and the zap

**Goal:** let the spirits drift, fire the lantern at the nearest one with the
`zap` action, and have each hit flash it and the last one remove it.

**Nodes and settings:**

1. **The spirits group.** Open `spirit.tscn` and select `Spirit`. In the
   **Node** dock (next to the Inspector), click **Groups**, click **+**,
   name the group `spirits` and click **OK**. Every spirit is now in it.
2. **Its sound.** Add an **AudioStreamPlayer** child of `Spirit` named
   `HitSound`: **Stream** `assets/audio/sfx_spirit_hit.wav`, **Bus** `SFX`.
   Save.
3. **The bolt.** Choose **Scene > New Scene**, click **Other Node** and
   pick **AnimatedSprite2D**; rename it `Bolt`. Set **Sprite Frames** to
   `assets/art/garden_effects.tres`, **Animation** to `zap`, and
   **Ordering > Z Index** to 1. Save it as `res://scenes/bolt.tscn` and
   attach a script at `res://scripts/bolt.gd`.
4. **The lantern-bearer's sound.** Open `bearer.tscn` and add an
   **AudioStreamPlayer** child of `Bearer` named `ZapSound`: **Stream**
   `assets/audio/sfx_zap.wav`, **Bus** `SFX`. Save.
5. **Three spirits.** Open `garden.tscn`. Select `Spirit` and press
   **Ctrl+D** twice. Set `Spirit2`'s **Position** to (248, 84), and
   `Spirit3`'s to (56, 120) and its **Zaps** to 2. Save.

**Code:** replace `scripts/spirit.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Spirit
extends Area2D
## A spirit. It drifts round the place it started, flashes white when the
## lantern's zap hits it, and is gone after its last hit.

## Sent on the hit that defeats the spirit.
signal defeated(spirit: Spirit)

## How long a flash takes to fade, in seconds.
const FLASH_TIME := 0.3
## Drifting speed, in pixels per second.
const DRIFT_SPEED := 10.0
## How far from home a spirit drifts, in pixels, across and up or down.
const DRIFT_RANGE := Vector2(20, 10)

## How many zaps the spirit takes.
@export var zaps := 1

var _home := Vector2.ZERO
var _goal := Vector2.ZERO
var _zaps_left := 0

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _hit_sound: AudioStreamPlayer = $HitSound


func _ready() -> void:
	_home = position
	_goal = position
	_zaps_left = zaps
	_sprite.play(&"drift")


func _physics_process(delta: float) -> void:
	# At its goal, the spirit picks a new one somewhere round its home.
	if position.distance_to(_goal) < 1.0:
		_goal = _home + Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * DRIFT_RANGE
	position = position.move_toward(_goal, DRIFT_SPEED * delta)


## Whether the spirit can still be zapped.
func is_active() -> bool:
	return _zaps_left > 0


## One zap from the lantern: a flash, and on the last one the spirit goes.
func hit() -> void:
	if not is_active():
		return
	_zaps_left -= 1
	flash()
	_hit_sound.play()
	if _zaps_left == 0:
		# Out of the group at once, so the next zap looks for another spirit.
		remove_from_group(&"spirits")
		defeated.emit(self)
		await get_tree().create_timer(FLASH_TIME).timeout
		queue_free()


## Turns the spirit white, then fades it back to its own colours.
func flash() -> void:
	var sprite_material := _sprite.material as ShaderMaterial
	sprite_material.set_shader_parameter(&"flash", 1.0)
	# A shader's uniforms are properties of its material, named
	# shader_parameter/<uniform>, so a tween can run one like any other.
	var tween := create_tween()
	tween.tween_property(sprite_material, "shader_parameter/flash", 0.0, FLASH_TIME)
```

`scripts/bolt.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Bolt
extends AnimatedSprite2D
## The lantern's bolt: a short flash of lightning drawn from one point to
## another, which frees itself when its animation ends.

## How long the bolt's picture is, in pixels, from its first to its last.
const LENGTH := 28.0


## Draws the bolt from one place to another, both in global coordinates.
func strike(from: Vector2, to: Vector2) -> void:
	global_position = (from + to) / 2.0
	rotation = from.angle_to_point(to)
	# The picture runs left to right, so stretching X makes it reach.
	scale.x = maxf(from.distance_to(to), 1.0) / LENGTH
	play(&"zap")
	await animation_finished
	queue_free()
```

Replace `scripts/bearer.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Bearer
extends CharacterBody2D
## The lantern-bearer. The move actions walk them in eight directions, and
## they face the way they last moved. The zap action fires the lantern at
## the nearest spirit in reach.

## Walking speed, in pixels per second.
const SPEED := 70.0
## How far the lantern's zap reaches, in pixels.
const REACH := 72.0
## How long a zap takes, in seconds: the zap animation's length.
const ZAP_TIME := 0.3
## Where the raised lantern is, from the lantern-bearer's feet.
const LANTERN_AT := Vector2(0, -22)
## Where a spirit's middle is, from the point on the ground under it.
const SPIRIT_MIDDLE := Vector2(0, -12)
const BOLT_SCENE: PackedScene = preload("res://scenes/bolt.tscn")

## The way the lantern-bearer faces: "down", "up", "left" or "right".
var facing := "down"

var _zapping := false

@onready var _layers: Array[AnimatedSprite2D] = [$Body, $Robe, $Hair, $Hat, $Lantern]
@onready var _zap_sound: AudioStreamPlayer = $ZapSound


func _physics_process(_delta: float) -> void:
	# A zap roots the lantern-bearer to the spot until it is over.
	if _zapping:
		return
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = direction * SPEED
	move_and_slide()

	if direction != Vector2.ZERO:
		facing = _facing_for(direction)
	# Every layer plays the same animation, so the doll stays in one piece.
	_play(("walk_" if direction != Vector2.ZERO else "idle_") + facing)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"zap") and not _zapping:
		_zap()


## The nearest spirit within REACH, or null if there is none.
func nearest_spirit() -> Spirit:
	var nearest: Spirit = null
	var nearest_distance := REACH
	for node in get_tree().get_nodes_in_group(&"spirits"):
		var spirit := node as Spirit
		var distance := global_position.distance_to(spirit.global_position)
		if distance <= nearest_distance:
			nearest = spirit
			nearest_distance = distance
	return nearest


func _zap() -> void:
	_zapping = true
	var spirit := nearest_spirit()
	if spirit != null:
		facing = _facing_for(spirit.global_position - global_position)
		var bolt := BOLT_SCENE.instantiate() as Bolt
		get_parent().add_child(bolt)
		bolt.strike(global_position + LANTERN_AT, spirit.global_position + SPIRIT_MIDDLE)
		spirit.hit()
	_play("zap_" + facing)
	_zap_sound.play()
	await get_tree().create_timer(ZAP_TIME).timeout
	_zapping = false


func _play(animation: String) -> void:
	for layer in _layers:
		layer.play(animation)


func _facing_for(direction: Vector2) -> String:
	if absf(direction.x) > absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"
```

**Why it works:** a group is a named list of nodes that any script can ask
the tree for, so the lantern-bearer finds the spirits without knowing where
they are in the scene. The bolt's picture is 28 pixels of lightning drawn
left to right: turning it to face the spirit and stretching its X scale
makes it reach exactly from the lantern to the spirit. `await` lets `_zap()`
wait for the animation's length without stopping the game, and `_zapping`
keeps the lantern-bearer still until it is over.

**Screenshot:** ![The garden scene with Spirit3 selected: Spirit, Spirit2 and Spirit3 are boxed in the Scene dock, the three stand in the 2D view, and Zaps, 2, is boxed in the Inspector](../../docs/img/04/step-09.png)

**Checkpoint:** press **F5** and start a new game.

1. The three spirits drift slowly round where they started.
2. Walk near the two on the right and press **J** (or **X** on a
   controller): the lantern-bearer raises the lantern, a bolt jumps to the
   nearer spirit, and it flashes and is gone.
3. But look at the other spirit as you zap: *it flashes too*, and so does
   the one by the pond. Every spirit shares one material, so they share one
   `flash`. Step 10 fixes that.
4. Walk to the spirit by the pond. It takes two zaps.

![The lantern-bearer with the lantern raised and a bolt of lightning reaching a spirit to the right; both spirits on that side are white](../../docs/img/04/step-09-game.png)

**If it goes wrong:**

- *Pressing J does nothing at all.* The `zap` action isn't in the Input Map
  under that name. Check step 3's table.
- *The lantern-bearer raises the lantern but no bolt appears.* No spirit is
  within 72 pixels, or `Spirit` isn't in the `spirits` group: do item 1
  again, and check the spelling.

**Solution:** [solutions/step-09/](solutions/step-09/)

### Step 10: One spirit, not all of them

**Goal:** give each spirit its own `flash`, and see the two ways Godot
offers to do it.

**Nodes and settings:**

1. **The first way: a material each.** Open `spirit.tscn`, select `Sprite`
   and open its material in the Inspector. Under **Resource**, switch
   **Local to Scene** on. Save, press **F5** and zap a spirit: only that
   one flashes. Each spirit now gets a copy of the material when it is
   made. That is simple, and for three spirits it is fine. But every copy
   is a separate material, and Godot can draw sprites that share a material
   in one batch; a hundred copies would be a hundred batches.
2. **The second way: an instance uniform.** Switch **Local to Scene** off
   again. Open `shaders/spirit.gdshader` and add one word, `instance`,
   in front of `uniform`, as in the code below. Save the shader.
3. Select `Sprite` again. **Flash** has left the material's Shader
   Parameters and is now on the sprite itself, under **CanvasItem >
   Instance Shader Parameters**. Leave it at 0.
4. Change `flash()` in `scripts/spirit.gd` and add `_set_flash()` under it,
   as in the code below; `_ready()` gains one line.

**Code:** `shaders/spirit.gdshader`:

```glsl
shader_type canvas_item;

// How far the sprite is turned to white: 0 leaves it as drawn, 1 is all white.
// An instance uniform: each sprite that uses this shader has its own value.
instance uniform float flash : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	// COLOR arrives holding the sprite's own pixel. mix() blends from its
	// first value to its second by the third.
	COLOR.rgb = mix(COLOR.rgb, vec3(1.0), flash);
}
```

`scripts/spirit.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Spirit
extends Area2D
## A spirit. It drifts round the place it started, flashes white when the
## lantern's zap hits it, and is gone after its last hit.

## Sent on the hit that defeats the spirit.
signal defeated(spirit: Spirit)

## How long a flash takes to fade, in seconds.
const FLASH_TIME := 0.3
## Drifting speed, in pixels per second.
const DRIFT_SPEED := 10.0
## How far from home a spirit drifts, in pixels, across and up or down.
const DRIFT_RANGE := Vector2(20, 10)

## How many zaps the spirit takes.
@export var zaps := 1

var _home := Vector2.ZERO
var _goal := Vector2.ZERO
var _zaps_left := 0

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _hit_sound: AudioStreamPlayer = $HitSound


func _ready() -> void:
	_home = position
	_goal = position
	_zaps_left = zaps
	_set_flash(0.0)
	_sprite.play(&"drift")


func _physics_process(delta: float) -> void:
	# At its goal, the spirit picks a new one somewhere round its home.
	if position.distance_to(_goal) < 1.0:
		_goal = _home + Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * DRIFT_RANGE
	position = position.move_toward(_goal, DRIFT_SPEED * delta)


## Whether the spirit can still be zapped.
func is_active() -> bool:
	return _zaps_left > 0


## One zap from the lantern: a flash, and on the last one the spirit goes.
func hit() -> void:
	if not is_active():
		return
	_zaps_left -= 1
	flash()
	_hit_sound.play()
	if _zaps_left == 0:
		# Out of the group at once, so the next zap looks for another spirit.
		remove_from_group(&"spirits")
		defeated.emit(self)
		await get_tree().create_timer(FLASH_TIME).timeout
		queue_free()


## Turns the spirit white, then fades it back to its own colours.
func flash() -> void:
	_set_flash(1.0)
	# An instance uniform belongs to the sprite, not to the material, and is
	# set through a method. tween_method calls it with each value on the way.
	var tween := create_tween()
	tween.tween_method(_set_flash, 1.0, 0.0, FLASH_TIME)


func _set_flash(value: float) -> void:
	_sprite.set_instance_shader_parameter(&"flash", value)
```

**Why it works:** an instance uniform is stored with the node that is drawn,
not with the material, so a thousand sprites can share one material and
still differ. It is set with `set_instance_shader_parameter` on the sprite,
and the sprite also has it as the property
`instance_shader_parameters/flash`, the one the Inspector edits. The tween
uses `tween_method`, which calls `_set_flash` with each value on the way
from 1 to 0; `tween_property` on that property would do the same. Instance
uniforms can be numbers, vectors and colours, but not textures.

**Screenshot:** ![The spirit scene with Sprite selected: under CanvasItem in the Inspector, Instance Shader Parameters holds Flash, boxed; the material's own Shader Parameters group is gone](../../docs/img/04/step-10.png)

**Checkpoint:** press **F5**, start a new game and zap a spirit on the
right. Only the one the bolt hits flashes; the other stays as it was.

![A bolt reaching a white spirit while the spirit beside it keeps its own colours](../../docs/img/04/step-10-game.png)

**If it goes wrong:** *nothing flashes any more.* The shader and the script
must change together: with `instance uniform` in the shader, the material
no longer has a `flash` for the old
`sprite_material.set_shader_parameter` to set. Compare `flash()` with the
code above.

**Solution:** [solutions/step-10/](solutions/step-10/)

### Step 11: Target outline

**Goal:** draw an outline round the spirit the lantern is aimed at, keep
that target until it is out of reach, and move to another with
`next_target`.

**Nodes and settings:**

1. Replace `shaders/spirit.gdshader` with the code below and save it.
2. Open `spirit.tscn` and select `Sprite`. Under **Instance Shader
   Parameters** there is now an **Outline On** slider: drag it to 1 to see
   the outline in the 2D view, then back to 0. Open the material: its
   **Shader Parameters** group is back, with **Outline Color**. Click the
   colour to change it if you like.
3. Open `bearer.tscn` and add an **AudioStreamPlayer** child of `Bearer`
   named `TargetSound`: **Stream** `assets/audio/sfx_target.wav`, **Bus**
   `SFX`. Save.

**Code:** `shaders/spirit.gdshader`:

```glsl
shader_type canvas_item;

// How far the sprite is turned to white: 0 leaves it as drawn, 1 is all white.
// An instance uniform: each sprite that uses this shader has its own value.
instance uniform float flash : hint_range(0.0, 1.0) = 0.0;
// Whether this sprite has its outline: 0 for off, 1 for on.
instance uniform float outline_on : hint_range(0.0, 1.0) = 0.0;
// The outline's colour, the same for every sprite.
uniform vec4 outline_color : source_color = vec4(1.0, 0.82, 0.25, 1.0);

void fragment() {
	// The outline goes on each empty pixel that has a filled pixel beside it.
	// TEXTURE_PIXEL_SIZE is the size of one pixel of the sprite's picture in
	// UV, so adding it to UV steps one pixel across or down.
	if (outline_on > 0.5 && COLOR.a < 0.5) {
		float beside = texture(TEXTURE, UV + vec2(TEXTURE_PIXEL_SIZE.x, 0.0)).a
				+ texture(TEXTURE, UV - vec2(TEXTURE_PIXEL_SIZE.x, 0.0)).a
				+ texture(TEXTURE, UV + vec2(0.0, TEXTURE_PIXEL_SIZE.y)).a
				+ texture(TEXTURE, UV - vec2(0.0, TEXTURE_PIXEL_SIZE.y)).a;
		if (beside > 0.5) {
			COLOR = outline_color;
		}
	}
	// COLOR arrives holding the sprite's own pixel. mix() blends from its
	// first value to its second by the third.
	COLOR.rgb = mix(COLOR.rgb, vec3(1.0), flash);
}
```

In `scripts/spirit.gd`, `_ready()` gains a line and there is a new
`set_targeted()`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Spirit
extends Area2D
## A spirit. It drifts round the place it started, wears an outline while it
## is the lantern's target, flashes white when the zap hits it, and is gone
## after its last hit.

## Sent on the hit that defeats the spirit.
signal defeated(spirit: Spirit)

## How long a flash takes to fade, in seconds.
const FLASH_TIME := 0.3
## Drifting speed, in pixels per second.
const DRIFT_SPEED := 10.0
## How far from home a spirit drifts, in pixels, across and up or down.
const DRIFT_RANGE := Vector2(20, 10)

## How many zaps the spirit takes.
@export var zaps := 1

var _home := Vector2.ZERO
var _goal := Vector2.ZERO
var _zaps_left := 0

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _hit_sound: AudioStreamPlayer = $HitSound


func _ready() -> void:
	_home = position
	_goal = position
	_zaps_left = zaps
	_set_flash(0.0)
	set_targeted(false)
	_sprite.play(&"drift")


func _physics_process(delta: float) -> void:
	# At its goal, the spirit picks a new one somewhere round its home.
	if position.distance_to(_goal) < 1.0:
		_goal = _home + Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * DRIFT_RANGE
	position = position.move_toward(_goal, DRIFT_SPEED * delta)


## Whether the spirit can still be zapped.
func is_active() -> bool:
	return _zaps_left > 0


## Shows or hides the outline that marks the lantern's target.
func set_targeted(on: bool) -> void:
	_sprite.set_instance_shader_parameter(&"outline_on", 1.0 if on else 0.0)


## One zap from the lantern: a flash, and on the last one the spirit goes.
func hit() -> void:
	if not is_active():
		return
	_zaps_left -= 1
	flash()
	_hit_sound.play()
	if _zaps_left == 0:
		# Out of the group at once, so the next zap looks for another spirit.
		remove_from_group(&"spirits")
		defeated.emit(self)
		await get_tree().create_timer(FLASH_TIME).timeout
		queue_free()


## Turns the spirit white, then fades it back to its own colours.
func flash() -> void:
	_set_flash(1.0)
	# An instance uniform belongs to the sprite, not to the material, and is
	# set through a method. tween_method calls it with each value on the way.
	var tween := create_tween()
	tween.tween_method(_set_flash, 1.0, 0.0, FLASH_TIME)


func _set_flash(value: float) -> void:
	_sprite.set_instance_shader_parameter(&"flash", value)
```

Replace `scripts/bearer.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Bearer
extends CharacterBody2D
## The lantern-bearer. The move actions walk them in eight directions, and
## they face the way they last moved. The nearest spirit in reach becomes the
## lantern's target, next_target moves on to another, and the zap action
## fires the lantern at the target.

## Walking speed, in pixels per second.
const SPEED := 70.0
## How far the lantern's zap reaches, in pixels.
const REACH := 72.0
## How long a zap takes, in seconds: the zap animation's length.
const ZAP_TIME := 0.3
## Where the raised lantern is, from the lantern-bearer's feet.
const LANTERN_AT := Vector2(0, -22)
## Where a spirit's middle is, from the point on the ground under it.
const SPIRIT_MIDDLE := Vector2(0, -12)
const BOLT_SCENE: PackedScene = preload("res://scenes/bolt.tscn")

## The way the lantern-bearer faces: "down", "up", "left" or "right".
var facing := "down"
## The spirit the lantern is aimed at, or null.
var target: Spirit = null

var _zapping := false

@onready var _layers: Array[AnimatedSprite2D] = [$Body, $Robe, $Hair, $Hat, $Lantern]
@onready var _zap_sound: AudioStreamPlayer = $ZapSound
@onready var _target_sound: AudioStreamPlayer = $TargetSound


func _physics_process(_delta: float) -> void:
	_update_target()
	# A zap roots the lantern-bearer to the spot until it is over.
	if _zapping:
		return
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = direction * SPEED
	move_and_slide()

	if direction != Vector2.ZERO:
		facing = _facing_for(direction)
	# Every layer plays the same animation, so the doll stays in one piece.
	_play(("walk_" if direction != Vector2.ZERO else "idle_") + facing)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"zap") and not _zapping:
		_zap()
	elif event.is_action_pressed(&"next_target"):
		_next_target()


## The spirits within REACH, nearest first.
func spirits_in_reach() -> Array[Spirit]:
	var in_reach: Array[Spirit] = []
	for node in get_tree().get_nodes_in_group(&"spirits"):
		var spirit := node as Spirit
		if _distance_to(spirit) <= REACH:
			in_reach.append(spirit)
	in_reach.sort_custom(func(a: Spirit, b: Spirit) -> bool:
		return _distance_to(a) < _distance_to(b))
	return in_reach


func _distance_to(spirit: Spirit) -> float:
	return global_position.distance_to(spirit.global_position)


# Keeps the target while it is in reach; otherwise takes the nearest spirit.
func _update_target() -> void:
	var in_reach := spirits_in_reach()
	if not is_instance_valid(target) or target not in in_reach:
		_set_target(in_reach[0] if not in_reach.is_empty() else null)


# Moves the target on to the next nearest spirit, and round to the first.
func _next_target() -> void:
	var in_reach := spirits_in_reach()
	if in_reach.size() < 2:
		return
	_set_target(in_reach[(in_reach.find(target) + 1) % in_reach.size()])


func _set_target(spirit: Spirit) -> void:
	if spirit == target:
		return
	# The old target may have been freed since it was chosen.
	if is_instance_valid(target):
		target.set_targeted(false)
	target = spirit
	if target != null:
		target.set_targeted(true)
		_target_sound.play()


func _zap() -> void:
	_zapping = true
	if is_instance_valid(target):
		facing = _facing_for(target.global_position - global_position)
		var bolt := BOLT_SCENE.instantiate() as Bolt
		get_parent().add_child(bolt)
		bolt.strike(global_position + LANTERN_AT, target.global_position + SPIRIT_MIDDLE)
		target.hit()
	_play("zap_" + facing)
	_zap_sound.play()
	await get_tree().create_timer(ZAP_TIME).timeout
	_zapping = false


func _play(animation: String) -> void:
	for layer in _layers:
		layer.play(animation)


func _facing_for(direction: Vector2) -> String:
	if absf(direction.x) > absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"
```

**Why it works:** `texture(TEXTURE, UV)` reads the sprite's picture at a
place given in *UV*: two numbers from 0 to 1, across and down the picture.
`TEXTURE_PIXEL_SIZE` is the size of one of its pixels in UV, so adding it to
`UV` reads the pixel next door. A pixel that is empty (`COLOR.a` near 0)
but has a filled neighbour is just outside the sprite's edge, and that is
where the outline goes. The spirits' pictures have empty pixels all round
them for exactly this: a shader can't draw outside the sprite's rectangle.
`outline_on` is an instance uniform, as each spirit needs its own;
`outline_color` is an ordinary one, shared by all, and `source_color` makes
the Inspector show a colour picker.

**Screenshot:** ![The spirit scene with Sprite selected and Outline On dragged to 1: the spirit in the 2D view has a gold outline, and Outline On under Instance Shader Parameters is boxed](../../docs/img/04/step-11.png)

**Checkpoint:** press **F5** and start a new game.

1. Walk towards the two spirits on the right. As the first comes within
   reach, a gold outline appears round it and a blip sounds.
2. With both in reach, press **K** (or the right shoulder button): the
   outline jumps to the other spirit. Press **J**: the bolt hits the one
   with the outline.
3. Walk away: the outline goes when the spirit is out of reach.

![Two spirits near the lantern-bearer: the nearer one has a gold outline, the other has none](../../docs/img/04/step-11-game.png)

**If it goes wrong:** *the outline is cut off flat on one side of a
spirit.* The outline is drawn in the sprite's own empty margin, and that
side has none. This lesson's spirits have a margin; for your own art, leave
at least one empty pixel round every frame.

**Solution:** [solutions/step-11/](solutions/step-11/)

### Step 12: Dissolve with noise

**Goal:** make a noise texture in the Inspector, use it to dissolve a
defeated spirit pixel by pixel, and leave a wisp for the lantern-bearer to
collect.

**Nodes and settings:**

1. **The noise.** Right-click `shaders` in the FileSystem dock, choose
   **Create New > Resource...**, pick **NoiseTexture2D** and save it as
   `res://shaders/dissolve_noise.tres`. Double-click it. In the Inspector
   set **Width** and **Height** to 64 and switch **Seamless** on. Click the
   empty **Noise** field and choose **New FastNoiseLite**; click it to open
   it and set **Frequency** to 0.12. The preview shows fine grey grain.
   Press **Ctrl+S**.
2. Replace `shaders/spirit.gdshader` with the code below and save it.
3. **Give the shader its noise.** Open `spirit.tscn`, select `Sprite` and
   open its material. Under **Shader Parameters**, drag
   `shaders/dissolve_noise.tres` onto **Noise**. Then drag **Dissolve**
   (under **Instance Shader Parameters**) slowly from 0 to 1: the spirit is
   eaten away, with a bright edge. Put it back to 0.
4. Add an **AudioStreamPlayer** child of `Spirit` named `DissolveSound`:
   **Stream** `assets/audio/sfx_dissolve.wav`, **Bus** `SFX`. Save.
5. **The wisp scene.** Choose **Scene > New Scene**, pick **Area2D** as the
   root and rename it `Wisp`. Give it:
   - an **AnimatedSprite2D** named `Sprite`: **Sprite Frames**
     `assets/art/garden_effects.tres`, **Animation** `wisp`, **Offset**
     (0, −10).
   - a **CollisionShape2D** named `Shape`: a new **CircleShape2D** with
     **Radius** 6, and **Position** (0, −4).
   - an **AudioStreamPlayer** named `Sound`: **Stream**
     `assets/audio/sfx_wisp.wav`, **Bus** `SFX`.

   Add `Wisp` to a new group named `wisps`, save the scene as
   `res://scenes/wisp.tscn` and attach a script at `res://scripts/wisp.gd`.

**Code:** `shaders/spirit.gdshader`:

```glsl
shader_type canvas_item;

// How far the sprite is turned to white: 0 leaves it as drawn, 1 is all white.
// An instance uniform: each sprite that uses this shader has its own value.
instance uniform float flash : hint_range(0.0, 1.0) = 0.0;
// Whether this sprite has its outline: 0 for off, 1 for on.
instance uniform float outline_on : hint_range(0.0, 1.0) = 0.0;
// The outline's colour, the same for every sprite.
uniform vec4 outline_color : source_color = vec4(1.0, 0.82, 0.25, 1.0);
// How far the sprite has dissolved: 0 is whole, 1 is gone.
instance uniform float dissolve : hint_range(0.0, 1.0) = 0.0;
// A picture of noise. Each pixel goes when dissolve passes its noise value.
uniform sampler2D noise : repeat_enable, filter_nearest;
// The colour of the edge that eats into the sprite.
uniform vec4 edge_color : source_color = vec4(0.45, 1.0, 0.9, 1.0);

void fragment() {
	// The outline goes on each empty pixel that has a filled pixel beside it.
	// TEXTURE_PIXEL_SIZE is the size of one pixel of the sprite's picture in
	// UV, so adding it to UV steps one pixel across or down.
	if (outline_on > 0.5 && COLOR.a < 0.5) {
		float beside = texture(TEXTURE, UV + vec2(TEXTURE_PIXEL_SIZE.x, 0.0)).a
				+ texture(TEXTURE, UV - vec2(TEXTURE_PIXEL_SIZE.x, 0.0)).a
				+ texture(TEXTURE, UV + vec2(0.0, TEXTURE_PIXEL_SIZE.y)).a
				+ texture(TEXTURE, UV - vec2(0.0, TEXTURE_PIXEL_SIZE.y)).a;
		if (beside > 0.5) {
			COLOR = outline_color;
		}
	}
	// COLOR arrives holding the sprite's own pixel. mix() blends from its
	// first value to its second by the third.
	COLOR.rgb = mix(COLOR.rgb, vec3(1.0), flash);

	// Dissolve. UV / TEXTURE_PIXEL_SIZE counts in the picture's pixels, so one
	// pixel of the sprite reads one pixel of the 64 x 64 noise. The noise is
	// kept just under 1, so that dissolve = 1 clears every pixel.
	float grain = texture(noise, UV / TEXTURE_PIXEL_SIZE / 64.0).r * 0.99;
	// smoothstep() rises from 0 to 1 as grain goes from its first value to
	// its second: the pixels about to go take the edge colour.
	float edge = 1.0 - smoothstep(dissolve, dissolve + 0.1, grain);
	COLOR.rgb = mix(COLOR.rgb, edge_color.rgb, edge * step(0.001, dissolve));
	// step(a, b) is 0 where b is less than a, and 1 elsewhere.
	COLOR.a *= step(dissolve, grain);
}
```

`scripts/wisp.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Wisp
extends Area2D
## What a defeated spirit leaves behind. The lantern-bearer collects it by
## walking into it.

## Sent when the lantern-bearer collects the wisp.
signal collected(wisp: Wisp)

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	_sprite.play(&"wisp")
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is not Bearer:
		return
	collected.emit(self)
	# Out of sight and out of reach at once, and freed when its sound is over.
	hide()
	set_deferred(&"monitoring", false)
	_sound.play()
	await get_tree().create_timer(_sound.stream.get_length()).timeout
	queue_free()
```

Replace `scripts/spirit.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Spirit
extends Area2D
## A spirit. It drifts round the place it started, wears an outline while it
## is the lantern's target, flashes white when the zap hits it, and on its
## last hit dissolves and leaves a wisp to collect.

## Sent on the hit that defeats the spirit.
signal defeated(spirit: Spirit)

## How long a flash takes to fade, in seconds.
const FLASH_TIME := 0.3
## Drifting speed, in pixels per second.
const DRIFT_SPEED := 10.0
## How far from home a spirit drifts, in pixels, across and up or down.
const DRIFT_RANGE := Vector2(20, 10)
## How long a defeated spirit takes to dissolve, in seconds.
const DISSOLVE_TIME := 0.6
const WISP_SCENE: PackedScene = preload("res://scenes/wisp.tscn")

## How many zaps the spirit takes.
@export var zaps := 1

var _home := Vector2.ZERO
var _goal := Vector2.ZERO
var _zaps_left := 0

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _hit_sound: AudioStreamPlayer = $HitSound
@onready var _dissolve_sound: AudioStreamPlayer = $DissolveSound


func _ready() -> void:
	_home = position
	_goal = position
	_zaps_left = zaps
	_set_flash(0.0)
	_set_dissolve(0.0)
	set_targeted(false)
	_sprite.play(&"drift")


func _physics_process(delta: float) -> void:
	if not is_active():
		return
	# At its goal, the spirit picks a new one somewhere round its home.
	if position.distance_to(_goal) < 1.0:
		_goal = _home + Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * DRIFT_RANGE
	position = position.move_toward(_goal, DRIFT_SPEED * delta)


## Whether the spirit can still be zapped.
func is_active() -> bool:
	return _zaps_left > 0


## Shows or hides the outline that marks the lantern's target.
func set_targeted(on: bool) -> void:
	_sprite.set_instance_shader_parameter(&"outline_on", 1.0 if on else 0.0)


## One zap from the lantern: a flash, and on the last one the spirit goes.
func hit() -> void:
	if not is_active():
		return
	_zaps_left -= 1
	flash()
	_hit_sound.play()
	if _zaps_left == 0:
		_dissolve_away()


# Dissolves the spirit, leaves a wisp where it was, and frees it.
func _dissolve_away() -> void:
	# Out of the group at once, so the lantern looks for another target.
	remove_from_group(&"spirits")
	defeated.emit(self)
	# Each frame of the animation would read a different patch of noise.
	_sprite.pause()
	_dissolve_sound.play()
	var tween := create_tween()
	tween.tween_method(_set_dissolve, 0.0, 1.0, DISSOLVE_TIME)
	await tween.finished
	var wisp := WISP_SCENE.instantiate() as Wisp
	wisp.position = position
	get_parent().add_child(wisp)
	queue_free()


## Turns the spirit white, then fades it back to its own colours.
func flash() -> void:
	_set_flash(1.0)
	# An instance uniform belongs to the sprite, not to the material, and is
	# set through a method. tween_method calls it with each value on the way.
	var tween := create_tween()
	tween.tween_method(_set_flash, 1.0, 0.0, FLASH_TIME)


func _set_flash(value: float) -> void:
	_sprite.set_instance_shader_parameter(&"flash", value)


func _set_dissolve(value: float) -> void:
	_sprite.set_instance_shader_parameter(&"dissolve", value)
```

**Why it works:** a noise texture is a picture of smooth random greys, and
each pixel of the spirit reads the grey that lies under it. As `dissolve`
rises from 0 to 1 it passes those greys one by one, and `step()` clears
each pixel as it is passed: dark patches of the noise go first, bright ones
last. `smoothstep()` finds the pixels that are about to go and paints them
the edge colour. `noise` is a `sampler2D`, a uniform that holds a texture;
`repeat_enable` lets a reading run off its edge and come back in at the
other side, which is why the texture is seamless.

**Screenshot:** ![The noise texture open in the Inspector: Width 64, Height 64, Seamless on and Noise, a FastNoiseLite, each boxed](../../docs/img/04/step-12.png)

**Checkpoint:** press **F5** and start a new game.

1. Zap a spirit on the right. It flashes, then dissolves from the inside
   out with a pale green edge, and a small glowing wisp is left where it
   was.
2. Walk into the wisp: a chime plays and it is gone.

![A spirit half dissolved, its remaining pixels edged in pale green, beside the lantern-bearer](../../docs/img/04/step-12-game.png)

**If it goes wrong:**

- *A zapped spirit vanishes all at once instead of dissolving.* The
  material has no noise, so every pixel reads the same grey. Do item 3
  again.
- *The spirit's pattern of holes jumps about as it dissolves.* The sprite
  is still playing: each frame of its animation is a different part of the
  sheet, and reads a different patch of noise. `_dissolve_away()` must
  call `_sprite.pause()`.

**Solution:** [solutions/step-12/](solutions/step-12/)

### Step 13: Three effects, one material

**Goal:** move each effect into a file of its own that any shader can
include, and meet the shader preprocessor.

A sprite has one material and a material has one shader, which is why the
three effects grew in one file. But the next sprite that needs to flash
shouldn't need a copy of the outline and the dissolve too.

**Nodes and settings:**

1. Right-click `shaders`, choose **Create New > Resource...**, pick
   **ShaderInclude** and save it as `res://shaders/flash.gdshaderinc`.
   Make `outline.gdshaderinc` and `dissolve.gdshaderinc` the same way.
2. Double-click each one and give it its code from below.
3. Replace `shaders/spirit.gdshader` with the code below. Save all four
   files.

**Code:** `shaders/flash.gdshaderinc`:

```glsl
// A colour turned towards white: amount 0 leaves it as it is, 1 is all white.
vec3 flash_color(vec3 color, float amount) {
	return mix(color, vec3(1.0), amount);
}
```

`shaders/outline.gdshaderinc`:

```glsl
// The neighbours an outline looks at, as steps in pixels from a pixel: the
// four beside it, then the four diagonals. Write `#define OUTLINE_CORNERS`
// before including this file to count the diagonals too, which gives the
// outline square corners.
#ifdef OUTLINE_CORNERS
const int OUTLINE_NEIGHBOURS = 8;
#else
const int OUTLINE_NEIGHBOURS = 4;
#endif
const vec2 OUTLINE_OFFSETS[8] = vec2[](
		vec2(1.0, 0.0), vec2(-1.0, 0.0), vec2(0.0, 1.0), vec2(0.0, -1.0),
		vec2(1.0, 1.0), vec2(-1.0, -1.0), vec2(1.0, -1.0), vec2(-1.0, 1.0));

// Whether an outline belongs on a pixel: it is empty itself (alpha `here`)
// and its neighbours' alphas, added up in `beside`, show one that is filled.
bool on_outline(float here, float beside) {
	return here < 0.5 && beside > 0.5;
}
```

`shaders/dissolve.gdshaderinc`:

```glsl
// A colour as it dissolves: amount 0 leaves it whole, 1 clears it. `grain` is
// this pixel's noise value: the pixel goes when amount passes it, and takes
// the edge colour just before.
vec4 dissolve_color(vec4 color, float amount, float grain, vec3 edge_rgb) {
	// smoothstep() rises from 0 to 1 as grain goes from its first value to
	// its second.
	float edge = 1.0 - smoothstep(amount, amount + 0.1, grain);
	color.rgb = mix(color.rgb, edge_rgb, edge * step(0.001, amount));
	// step(a, b) is 0 where b is less than a, and 1 elsewhere.
	color.a *= step(amount, grain);
	return color;
}
```

`shaders/spirit.gdshader`:

```glsl
shader_type canvas_item;

// Each effect is a function in a file of its own.
#include "res://shaders/flash.gdshaderinc"
#include "res://shaders/outline.gdshaderinc"
#include "res://shaders/dissolve.gdshaderinc"

// How far the sprite is turned to white: 0 leaves it as drawn, 1 is all white.
// An instance uniform: each sprite that uses this shader has its own value.
instance uniform float flash : hint_range(0.0, 1.0) = 0.0;
// Whether this sprite has its outline: 0 for off, 1 for on.
instance uniform float outline_on : hint_range(0.0, 1.0) = 0.0;
// The outline's colour, the same for every sprite.
uniform vec4 outline_color : source_color = vec4(1.0, 0.82, 0.25, 1.0);
// How far the sprite has dissolved: 0 is whole, 1 is gone.
instance uniform float dissolve : hint_range(0.0, 1.0) = 0.0;
// A picture of noise. Each pixel goes when dissolve passes its noise value.
uniform sampler2D noise : repeat_enable, filter_nearest;
// The colour of the edge that eats into the sprite.
uniform vec4 edge_color : source_color = vec4(0.45, 1.0, 0.9, 1.0);

void fragment() {
	// The outline goes on each empty pixel that has a filled pixel beside it.
	// TEXTURE only exists inside fragment(), so the include gives the steps
	// to take and the lookups happen here.
	if (outline_on > 0.5) {
		float beside = 0.0;
		for (int i = 0; i < OUTLINE_NEIGHBOURS; i++) {
			beside += texture(TEXTURE, UV + OUTLINE_OFFSETS[i] * TEXTURE_PIXEL_SIZE).a;
		}
		if (on_outline(COLOR.a, beside)) {
			COLOR = outline_color;
		}
	}
	COLOR.rgb = flash_color(COLOR.rgb, flash);
	// UV / TEXTURE_PIXEL_SIZE counts in the picture's pixels, so one pixel of
	// the sprite reads one pixel of the 64 x 64 noise. The noise is kept just
	// under 1, so that dissolve = 1 clears every pixel.
	float grain = texture(noise, UV / TEXTURE_PIXEL_SIZE / 64.0).r * 0.99;
	COLOR = dissolve_color(COLOR, dissolve, grain, edge_color.rgb);
}
```

**Why it works:** before a shader is compiled, a *preprocessor* reads it
and obeys the lines that start with `#`. `#include` is replaced by the
whole of the named file, so the three functions are in `spirit.gdshader`
by the time it runs, and the picture is the same as in step 12. `#ifdef
NAME` keeps the lines down to `#else` or `#endif` only if `NAME` has been
defined, which is how one include can serve two uses: write `#define
OUTLINE_CORNERS` above the `#include` lines and the outline also looks at
the four diagonal neighbours, which squares its corners. The texture
lookups stay in `fragment()`, where `TEXTURE` is; a function in the include
could do them too, if `fragment()` passes `TEXTURE` to it as a `sampler2D`
argument.

Godot 4.7's preprocessor is strict about conditions. These were tried in
4.7.2 and each stops the shader from compiling:

| Line | What is wrong |
| --- | --- |
| `#if QUALITY > 1` when `QUALITY` was never defined | a name in an `#if` must be defined first; use `#ifdef` to ask whether it is |
| `#ifdef OUTLINE_CORNERS extra` | nothing may follow the name |
| `#else something` or `#endif OUTLINE_CORNERS` | nothing may follow these but a `//` comment |
| `#define X` then `#if X` | `X` is defined, but as nothing, so `#if` has no value to test |

**Screenshot:** ![The Shader Editor at the bottom of the editor with spirit.gdshader open: its three #include lines are at the top of the code, above the uniforms](../../docs/img/04/step-13.png)

**Checkpoint:** press **F5**, start a new game, and zap a spirit: outline,
flash and dissolve all look as they did in step 12. Then add a line reading
`#define OUTLINE_CORNERS` above the first `#include` in `spirit.gdshader`,
save, and run again: the outline's corners are now square where they were
stepped. Keep whichever you like.

![The garden seen close: the spirit beside the lantern-bearer has a gold outline one pixel wide that follows its shape](../../docs/img/04/step-13-game.png)

**If it goes wrong:**

- *The Output panel says `SHADER ERROR: Tokenizer: Unknown character #35:
  '#'`.* Character 35 is `#`: the preprocessor gave up on a line it couldn't
  accept, and the compiler then met the `#` itself. Look for one of the
  four mistakes in the table.
- *The Output panel says `SHADER ERROR: No matching function found for:
  'flash_color'`.* The `#include` line for that file is missing. The three
  includes go above `fragment()`.

**Solution:** [solutions/step-13/](solutions/step-13/)

### Step 14: Scrolling water

**Goal:** make the pond's water slide and wobble, with one shader on the
whole `Water` layer.

**Nodes and settings:**

1. **Smoother noise.** Make a second **NoiseTexture2D** as in step 12, saved
   as `res://shaders/water_noise.tres`: **Width** and **Height** 64,
   **Seamless** on, a new **FastNoiseLite** with **Frequency** 0.03. This
   one is soft blobs, not grain.
2. Make a new shader, `res://shaders/water.gdshader`, as in step 8, with
   the code below.
3. **The material.** Open `garden.tscn` and select `Water`. Give it a
   **New ShaderMaterial** under **CanvasItem > Material**, drag
   `shaders/water.gdshader` onto its **Shader**, and drag
   `shaders/water_noise.tres` onto **Noise** under **Shader Parameters**.
4. **Let the picture repeat.** Still on `Water`, set **CanvasItem > Texture
   > Repeat** to **Enabled**. The shader reads the tile's picture beyond
   its edge; with Repeat on, the picture starts again there.
5. **No padding.** With `Water` selected, open the **TileSet** panel,
   select `garden_water`, click **Setup**, and under the atlas's settings
   switch **Use Texture Padding** off. Save.

**Code:** `shaders/water.gdshader`:

```glsl
shader_type canvas_item;

// How fast the water's picture slides, in pixels per second.
uniform vec2 speed = vec2(3.0, 1.5);
// How far the noise bends the picture, in pixels.
uniform float strength : hint_range(0.0, 4.0) = 2.0;
// Smooth noise that repeats at its edges.
uniform sampler2D noise : repeat_enable, filter_nearest;

// The size of one water tile, in pixels.
const float TILE = 16.0;

// Where this pixel is in the layer, in pixels: the same for every tile, so
// the noise runs across the whole pond and not tile by tile.
varying vec2 place;

void vertex() {
	place = VERTEX;
}

void fragment() {
	// Whole pixels only: floor() and round() keep the water on the game's
	// pixel grid, like the rest of the art.
	// The half is the middle of the pixel, where a noise reading is safest.
	vec2 at = floor(place) + 0.5;
	vec2 slide = floor(TIME * speed);
	// Two readings of the same noise, moving against each other: one bends
	// the picture across, the other up and down.
	float across = texture(noise, at / 64.0 + TIME * vec2(0.03, 0.02)).r;
	float down = texture(noise, at / 64.0 - TIME * vec2(0.02, 0.035) + vec2(0.5)).r;
	vec2 bend = round((vec2(across, down) - 0.5) * 2.0 * strength);
	// UV runs from 0 to 1 across the tile's picture, so a pixel is 1 / TILE.
	COLOR = texture(TEXTURE, UV + (slide + bend) / TILE);
}
```

**Why it works:** `TIME` is the number of seconds the game has run, and it
is the same for every pixel, so adding it to where a pixel reads the
picture slides the whole picture along. It starts again from 0 every hour
(**Project Settings > Rendering > Limits > Time > Time Rollover Secs**,
3600). With `speed.y` at 1.5 the water has slid 5400 pixels by then, not a
whole number of 16-pixel tiles, so once an hour it jumps half a tile; a
speed that slides a multiple of 16 pixels an hour, such as 1.6, never jumps. The bend comes from the noise: each
pixel reads two greys that drift in opposite directions and moves its
lookup by up to `strength` pixels, so neighbouring pixels wobble together
but the pond never moves as one. `vertex()` runs first, once per corner of
each tile, and passes the pixel's place in the layer on to `fragment()`
through the `varying`; without it the noise would repeat tile by tile.
`UV` is the place on the whole texture, and `garden_water.png` holds one
tile, so here it runs from 0 to 1 across one tile and a pixel is 1 / `TILE`.
On a sheet of several tiles it would run across all of them, and so would
the slide. Texture padding makes Godot draw tiles from a copy of the sheet
with a margin round each tile, which breaks the same thing: keep it off.

**Screenshot:** ![The garden scene with the Water layer's material open in the Inspector: water.gdshader in Shader, and Speed, Strength and Noise under Shader Parameters, each boxed](../../docs/img/04/step-14.png)

![The garden scene with Water selected and boxed in the Scene dock: in the Inspector, under Texture, Repeat reads Enabled and is boxed](../../docs/img/04/step-14-repeat.png)

**Checkpoint:** press **F5** and start a new game. The pond's ripples slide
slowly to the left and up, and each one wobbles as it goes. Every ripple
is still made of whole pixels. Open `Water`'s material while the game
isn't running and set **Strength** to 0: the water slides without
wobbling. Put it back to 2.

![The pond with its ripples bent out of their rows, each still made of whole pixels](../../docs/img/04/step-14-game.png)

**If it goes wrong:**

- *Thin slivers of ripple flicker at the edges of the tiles.* **Use Texture
  Padding** is still on for `garden_water`. Do item 5 again.
- *The water doesn't move.* The material is on another node, or its
  **Shader** field is empty. It belongs on `Water`.

**Solution:** [solutions/step-14/](solutions/step-14/)

### Step 15: Wind in the reeds

**Goal:** stand reeds round the pond and make them sway with a shader that
moves the sprite's corners, and blow a gust through them from a script.

**Nodes and settings:**

1. Make a new shader, `res://shaders/sway.gdshader`, with the code below.
2. **A material in a file.** Right-click `shaders`, **Create New >
   Resource...**, pick **ShaderMaterial** and save it as
   `res://shaders/sway_material.tres`. Double-click it and drag
   `shaders/sway.gdshader` onto its **Shader**. Leave **Amount** at 1 and
   **Speed** at 2.
3. **The reeds scene.** Choose **Scene > New Scene**, pick **Sprite2D** as
   the root and rename it `Reeds`: **Texture**
   `assets/art/garden_props.png`, **Offset** (0, −16), **Region > Enabled**
   on, **Rect** (0, 0, 48, 48). Drag `shaders/sway_material.tres` onto
   **CanvasItem > Material**. Save it as `res://scenes/reeds.tscn`.
4. **Round the pond.** Open `garden.tscn` and drag `scenes/reeds.tscn` onto
   `Actors` five times, at these positions:

   | Node | Position |
   | --- | --- |
   | `Reeds` | (40, 72) |
   | `Reeds2` | (36, 110) |
   | `Reeds3` | (76, 138) |
   | `Reeds4` | (108, 136) |
   | `Reeds5` | (134, 58) |

5. Replace `scripts/garden.gd` with the code below. Then select `Garden`
   and drag `shaders/sway_material.tres` onto its new **Sway** property.
   Save.

**Code:** `shaders/sway.gdshader`:

```glsl
shader_type canvas_item;

// How far the top of the sprite leans to each side, in pixels.
uniform float amount : hint_range(0.0, 6.0) = 1.0;
// How fast it sways.
uniform float speed = 2.0;

void vertex() {
	// vertex() runs once for each corner of the sprite, before any pixel is
	// drawn. MODEL_MATRIX[3] holds where the sprite stands, which gives each
	// one a different place in the sway, so they don't all lean together.
	float phase = MODEL_MATRIX[3].x * 0.37;
	// UV.y is 0 at the sprite's top corners and 1 at its bottom ones, so the
	// top moves all the way and the root not at all.
	VERTEX.x += sin(TIME * speed + phase) * amount * (1.0 - UV.y);
}
```

`scripts/garden.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The game scene. It says which save slot it plays in, and blows a gust of
## wind through the reeds every few seconds.

## How far the reeds lean between gusts and in one, in pixels.
const CALM := 1.0
const GUST := 3.0
## The time from one gust to the next, in seconds.
const GUST_EVERY := 4.0

## The reeds' material. Every clump of reeds shares it, so changing its
## amount here changes them all.
@export var sway: ShaderMaterial


func _ready() -> void:
	print("Shader Studio ready: slot %d, %d of %d spirits, light %d" % [
			Saves.slot, Game.collected().size(), Game.SPIRITS, Game.light()])
	_blow()


# Runs the wind for as long as the garden is open: a wait, a gust that
# rises quickly, and a slow fall back to calm.
func _blow() -> void:
	sway.set_shader_parameter(&"amount", CALM)
	var wind := create_tween().set_loops()
	wind.tween_interval(GUST_EVERY - 2.0)
	wind.tween_property(sway, "shader_parameter/amount", GUST, 0.4)
	wind.tween_property(sway, "shader_parameter/amount", CALM, 1.6)
```

**Why it works:** a sprite is drawn as a rectangle with four corners, and
`vertex()` runs once for each, with `VERTEX` as that corner's position. The
shader moves the two top corners sideways and leaves the two bottom ones
alone, so the picture leans as a whole and its root stays planted. `sin()`
swings between −1 and 1 as `TIME` grows; adding the sprite's own position
to `TIME` puts each clump at a different point of the swing. All five
clumps use the one material file, so when the script's tween changes its
`amount`, all of them lean further. `UV` is the place on the whole texture,
not on the sprite's region: `garden_props.png` is one row of props, so `UV.y`
runs from 0 at the reeds' tips to 1 at their roots. On a sheet with several
rows it would stop short of 1 at the roots, and they would sway too.

**Screenshot:** ![The reeds scene with its material, sway_material.tres, open in the Inspector: sway.gdshader in Shader, and Amount and Speed under Shader Parameters, each boxed](../../docs/img/04/step-15.png)

**Checkpoint:** press **F5** and start a new game. Five clumps of reeds
stand round the pond, each leaning gently from side to side, out of step
with the others. Every four seconds a gust makes them all lean much
further, and they settle again. Walk behind a clump: it hides the
lantern-bearer's legs.

![The pond with five clumps of reeds round it, each leaning a different way](../../docs/img/04/step-15-game.png)

**If it goes wrong:** *the game stops in `_blow()` with `Cannot call method
'set_shader_parameter' on a null value`.* `Garden`'s **Sway** is empty: do
the second half of item 5.

**Solution:** [solutions/step-15/](solutions/step-15/)

### Step 16: The lantern's glow

**Goal:** give the lantern and the wisps a glow that adds light to the
picture, and build a HUD whose light meter is filled by a shader.

**Nodes and settings:**

1. **A soft round picture.** Right-click `shaders`, **Create New >
   Resource...**, pick **GradientTexture2D** and save it as
   `res://shaders/glow_gradient.tres`. Double-click it: set **Width** and
   **Height** to 48, **Fill** to **Radial**, **From** to (0.5, 0.5) and
   **To** to (1, 0.5). Click the **Gradient**, then click the stop at its
   right-hand end and set its colour to white with **A** (alpha) 0; set
   the left-hand stop to plain white. The preview is a white disc fading
   to nothing at its rim.
2. Make two new shaders with the code below: `res://shaders/glow.gdshader`
   and `res://shaders/meter.gdshader`.
3. **The lantern's glow.** Open `bearer.tscn`. Add a **Sprite2D** child of
   `Bearer` named `Glow` and drag it up the Scene dock to just under
   `Shadow`, so it is drawn before the body. Set **Texture** to
   `shaders/glow_gradient.tres` and **Position** to (0, −10). Give it a
   **New ShaderMaterial** with `shaders/glow.gdshader`. Save.
4. **The wisp's glow.** Open `wisp.tscn`. Add the same kind of `Glow`
   sprite as the first child of `Wisp`: the same texture and **Position**,
   **Scale** (0.6, 0.6), and a **New ShaderMaterial** with `glow.gdshader`
   whose **Tint** is a pale green, (0.45, 1, 0.9), and **Strength** 0.8.
   Save.
5. **The HUD.** Choose **Scene > New Scene**, pick **CanvasLayer** as the
   root and rename it `Hud`. Add a **Control** child named `Strip`: in the
   toolbar's **Anchor preset** menu choose **Top Wide**, set **Size** Y to
   20, and set **Theme** to `assets/ui/ui_kit.tres`. Give `Strip` these
   children:

   | Node | Type | Settings |
   | --- | --- | --- |
   | `Bar` | ColorRect | Anchor preset **Full Rect**; **Color** (0.09, 0.09, 0.15) |
   | `LightIcon` | TextureRect | **Position** (4, 2), **Size** (16, 16); **Texture** a new **AtlasTexture**: **Atlas** `assets/ui/hud_icons.png`, **Region** (0, 0, 16, 16) |
   | `Frame` | NinePatchRect | **Position** (24, 6), **Size** (64, 8); **Texture** `hud_icons.png`, **Region Rect** (64, 0, 16, 8), all four **Patch Margin** values 3 |
   | `Fill` | NinePatchRect | as `Frame`, but **Region Rect** (64, 8, 16, 8); and a **New ShaderMaterial** with `shaders/meter.gdshader` |
   | `SpiritIcon` | TextureRect | **Position** (250, 2), **Size** (16, 16); a new **AtlasTexture** with **Region** (16, 0, 16, 16) |
   | `Count` | Label | **Position** (270, 3), **Size** (46, 14); **Text** `0/12` |

   Save it as `res://scenes/hud.tscn` and attach a script to `Hud` at
   `res://scripts/hud.gd`.
6. **Into the garden.** Open `garden.tscn` and drag `scenes/hud.tscn` onto
   `Garden`.

**Code:** `shaders/glow.gdshader`:

```glsl
shader_type canvas_item;
// Additive blending: the sprite's colour is added to what is already on the
// screen, so it can only make things brighter, as light does.
render_mode blend_add;

// The glow's colour.
uniform vec4 tint : source_color = vec4(1.0, 0.8, 0.35, 1.0);
// How strong the glow is: 0 is dark, 1 is full.
uniform float strength : hint_range(0.0, 1.0) = 1.0;
// How many flat rings the glow is drawn in.
uniform float bands = 4.0;

void fragment() {
	// A flame is never still: sin() swings between -1 and 1 for ever.
	float flicker = 0.9 + 0.1 * sin(TIME * 7.0);
	// The picture is a soft gradient. floor() cuts its alpha into flat
	// rings, which sit better beside pixel art.
	float ring = floor(COLOR.a * bands + 0.5) / bands;
	COLOR = vec4(tint.rgb, ring * strength * flicker * 0.6);
}
```

`shaders/meter.gdshader`:

```glsl
shader_type canvas_item;

// How full the meter is: 0 is empty, 1 is full.
uniform float progress : hint_range(0.0, 1.0) = 1.0;
// The meter's width, in pixels.
uniform float width = 64.0;

// Where this pixel is in the control, in pixels from its top left corner.
varying vec2 at;

void vertex() {
	at = VERTEX;
}

void fragment() {
	// step(a, b) is 1 where b is at least a: the fill shows only to the
	// left of the point progress has reached.
	COLOR.a *= step(at.x, progress * width);
	// Under a quarter full, the fill blinks towards red.
	float low = step(progress, 0.25) * (0.5 + 0.5 * sin(TIME * 8.0));
	COLOR.rgb = mix(COLOR.rgb, vec3(1.0, 0.25, 0.2), low);
}
```

`scripts/hud.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The strip along the top of the screen: the lantern's light as a meter,
## and the number of spirits collected.

## How long the meter takes to move to a new value, in seconds.
const METER_TIME := 0.25

@onready var _fill: NinePatchRect = $Strip/Fill
@onready var _count: Label = $Strip/Count


## Moves the meter to show `light` out of `full`.
func show_light(light: int, full: int) -> void:
	var material := _fill.material as ShaderMaterial
	var tween := create_tween()
	tween.tween_property(material, "shader_parameter/progress", float(light) / full, METER_TIME)


## Shows how many spirits are collected, out of how many.
func show_count(collected: int, total: int) -> void:
	_count.text = "%d/%d" % [collected, total]
```

In `scripts/bearer.gd`, there is a new `_glow`, a `_ready()` and a
`show_light()`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Bearer
extends CharacterBody2D
## The lantern-bearer. The move actions walk them in eight directions, and
## they face the way they last moved. The nearest spirit in reach becomes the
## lantern's target, next_target moves on to another, and the zap action
## fires the lantern at the target.

## Walking speed, in pixels per second.
const SPEED := 70.0
## How far the lantern's zap reaches, in pixels.
const REACH := 72.0
## How long a zap takes, in seconds: the zap animation's length.
const ZAP_TIME := 0.3
## Where the raised lantern is, from the lantern-bearer's feet.
const LANTERN_AT := Vector2(0, -22)
## Where a spirit's middle is, from the point on the ground under it.
const SPIRIT_MIDDLE := Vector2(0, -12)
const BOLT_SCENE: PackedScene = preload("res://scenes/bolt.tscn")

## The way the lantern-bearer faces: "down", "up", "left" or "right".
var facing := "down"
## The spirit the lantern is aimed at, or null.
var target: Spirit = null

var _zapping := false

@onready var _layers: Array[AnimatedSprite2D] = [$Body, $Robe, $Hair, $Hat, $Lantern]
@onready var _glow: Sprite2D = $Glow
@onready var _zap_sound: AudioStreamPlayer = $ZapSound
@onready var _target_sound: AudioStreamPlayer = $TargetSound


func _ready() -> void:
	show_light(Game.light(), Game.MAX_LIGHT)


## Sets the lantern's glow for `light` out of `full`.
func show_light(light: int, full: int) -> void:
	var glow_material := _glow.material as ShaderMaterial
	glow_material.set_shader_parameter(&"strength", float(light) / full)


func _physics_process(_delta: float) -> void:
	_update_target()
	# A zap roots the lantern-bearer to the spot until it is over.
	if _zapping:
		return
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = direction * SPEED
	move_and_slide()

	if direction != Vector2.ZERO:
		facing = _facing_for(direction)
	# Every layer plays the same animation, so the doll stays in one piece.
	_play(("walk_" if direction != Vector2.ZERO else "idle_") + facing)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"zap") and not _zapping:
		_zap()
	elif event.is_action_pressed(&"next_target"):
		_next_target()


## The spirits within REACH, nearest first.
func spirits_in_reach() -> Array[Spirit]:
	var in_reach: Array[Spirit] = []
	for node in get_tree().get_nodes_in_group(&"spirits"):
		var spirit := node as Spirit
		if _distance_to(spirit) <= REACH:
			in_reach.append(spirit)
	in_reach.sort_custom(func(a: Spirit, b: Spirit) -> bool:
		return _distance_to(a) < _distance_to(b))
	return in_reach


func _distance_to(spirit: Spirit) -> float:
	return global_position.distance_to(spirit.global_position)


# Keeps the target while it is in reach; otherwise takes the nearest spirit.
func _update_target() -> void:
	var in_reach := spirits_in_reach()
	if not is_instance_valid(target) or target not in in_reach:
		_set_target(in_reach[0] if not in_reach.is_empty() else null)


# Moves the target on to the next nearest spirit, and round to the first.
func _next_target() -> void:
	var in_reach := spirits_in_reach()
	if in_reach.size() < 2:
		return
	_set_target(in_reach[(in_reach.find(target) + 1) % in_reach.size()])


func _set_target(spirit: Spirit) -> void:
	if spirit == target:
		return
	# The old target may have been freed since it was chosen.
	if is_instance_valid(target):
		target.set_targeted(false)
	target = spirit
	if target != null:
		target.set_targeted(true)
		_target_sound.play()


func _zap() -> void:
	_zapping = true
	if is_instance_valid(target):
		facing = _facing_for(target.global_position - global_position)
		var bolt := BOLT_SCENE.instantiate() as Bolt
		get_parent().add_child(bolt)
		bolt.strike(global_position + LANTERN_AT, target.global_position + SPIRIT_MIDDLE)
		target.hit()
	_play("zap_" + facing)
	_zap_sound.play()
	await get_tree().create_timer(ZAP_TIME).timeout
	_zapping = false


func _play(animation: String) -> void:
	for layer in _layers:
		layer.play(animation)


func _facing_for(direction: Vector2) -> String:
	if absf(direction.x) > absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"
```

Replace `scripts/garden.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The game scene. It blows a gust of wind through the reeds every few
## seconds, and keeps the HUD's light meter and spirit count up to date.

## How far the reeds lean between gusts and in one, in pixels.
const CALM := 1.0
const GUST := 3.0
## The time from one gust to the next, in seconds.
const GUST_EVERY := 4.0

## The reeds' material. Every clump of reeds shares it, so changing its
## amount here changes them all.
@export var sway: ShaderMaterial

# How many wisps have been collected since the garden opened.
var _wisps := 0

@onready var _hud: Hud = $Hud
@onready var _actors: Node2D = $Field/Actors


func _ready() -> void:
	print("Shader Studio ready: slot %d, %d of %d spirits, light %d" % [
			Saves.slot, Game.collected().size(), Game.SPIRITS, Game.light()])
	_hud.show_light(Game.light(), Game.MAX_LIGHT)
	_hud.show_count(_wisps, Game.SPIRITS)
	# A defeated spirit adds its wisp to Actors: listen to each one that comes.
	_actors.child_entered_tree.connect(_on_actor_added)
	_blow()


func _on_actor_added(actor: Node) -> void:
	if actor is Wisp:
		(actor as Wisp).collected.connect(_on_wisp_collected)


func _on_wisp_collected(_wisp: Wisp) -> void:
	_wisps += 1
	_hud.show_count(_wisps, Game.SPIRITS)


# Runs the wind for as long as the garden is open: a wait, a gust that
# rises quickly, and a slow fall back to calm.
func _blow() -> void:
	sway.set_shader_parameter(&"amount", CALM)
	var wind := create_tween().set_loops()
	wind.tween_interval(GUST_EVERY - 2.0)
	wind.tween_property(sway, "shader_parameter/amount", GUST, 0.4)
	wind.tween_property(sway, "shader_parameter/amount", CALM, 1.6)
```

**Why it works:** a sprite is normally drawn *over* what is behind it.
`render_mode blend_add` adds its colour to what is there instead, so a glow
brightens the moss under it and never darkens anything, the way light
behaves. The gradient picture supplies only a shape: the shader throws its
colour away, keeps its alpha, cuts that into four flat rings with `floor()`
and tints it. The meter's shader hides every pixel of the gold fill that
lies to the right of `progress`; the control's own `VERTEX` positions, passed
through a `varying`, tell each pixel how far along it is. A shader works on
a Control exactly as on a sprite.

**Screenshot:** ![The HUD scene: the Scene dock lists Strip with Bar, LightIcon, Frame, Fill (boxed), SpiritIcon and Count, the strip shows in the 2D view, and the Inspector has Fill's material open with meter.gdshader in Shader and Progress under Shader Parameters, both boxed](../../docs/img/04/step-16.png)

**Checkpoint:** press **F5** and start a new game.

1. A strip along the top shows a lantern icon, a full gold meter, a spirit
   icon and `0/12`.
2. The lantern-bearer stands in a soft pool of warm light that flickers
   slightly, drawn in four flat rings.
3. Zap a spirit and collect its wisp, which glows pale green: the count
   reads `1/12`.
4. Stop the game, open `hud.tscn`, select `Fill` and drag **Progress** in
   its material down to 0.2: the meter empties from the right, and in the
   running game it would blink red. Put it back to 1.

![The lantern-bearer in a pool of warm light, a wisp glowing pale green beside them, and the HUD strip above with its meter and 0/12](../../docs/img/04/step-16-game.png)

**If it goes wrong:**

- *The glow is a plain white disc with no rings.* The sprite has the
  gradient but no material, or the material has no shader. Do item 3 again.
- *The glow hides the lantern-bearer's body.* `Glow` is below the body's
  layers in the Scene dock. Drag it up to just under `Shadow`.

**Solution:** [solutions/step-16/](solutions/step-16/)

### Step 17: Darkness and the lantern's light

**Goal:** turn the garden to night with a shader that reads the finished
picture and darkens it everywhere but round the lantern, and move that
light with the lantern-bearer from a script.

**Nodes and settings:**

1. Make a new shader, `res://shaders/darkness.gdshader`, with the code
   below.
2. Open `garden.tscn`. Add a **ColorRect** child of `Garden` named
   `Darkness` and drag it to just above `Hud` in the Scene dock. Set its
   **Size** to (320, 180), leave its **Position** at (0, 0), and set
   **Mouse > Filter** to **Ignore**. Give it a **New ShaderMaterial** with
   `shaders/darkness.gdshader`. The garden in the 2D view goes dark except
   for a circle in the middle.
3. Click the eye next to `Darkness` to hide it: in the editor it is in the
   way. The script shows it when the game runs.
4. Replace `scripts/garden.gd` with the code below.

**Code:** `shaders/darkness.gdshader`:

```glsl
shader_type canvas_item;

// The picture drawn so far. hint_screen_texture makes Godot copy the screen
// for this shader to read.
uniform sampler2D screen : hint_screen_texture, filter_nearest;
// Where the lantern is, in pixels from the rect's top left corner.
uniform vec2 light_at = vec2(160.0, 90.0);
// How far the light reaches, in pixels.
uniform float radius = 100.0;
// What the dark does to a colour: each channel is multiplied by this.
uniform vec4 night : source_color = vec4(0.22, 0.28, 0.5, 1.0);
// The rect's size, in pixels.
uniform vec2 size = vec2(320.0, 180.0);

void fragment() {
	// SCREEN_UV is this pixel's place on the screen, from 0 to 1.
	vec3 seen = texture(screen, SCREEN_UV).rgb;
	// UV runs from 0 to 1 across the rect, so UV * size counts in pixels.
	float away = distance(floor(UV * size) + 0.5, light_at);
	// 1 in the light and 0 in the dark, falling over the outer part of the
	// radius, then cut into three flat steps.
	float lit = 1.0 - smoothstep(radius * 0.5, radius, away);
	lit = floor(lit * 3.0 + 0.5) / 3.0;
	COLOR = vec4(mix(seen * night.rgb, seen, lit), 1.0);
}
```

`scripts/garden.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The game scene. It blows a gust of wind through the reeds every few
## seconds, keeps the HUD's light meter and spirit count up to date, and tells
## the darkness where the lantern is and how far its light reaches.

## How far the reeds lean between gusts and in one, in pixels.
const CALM := 1.0
const GUST := 3.0
## The time from one gust to the next, in seconds.
const GUST_EVERY := 4.0
## How far the lantern lights the garden, in pixels: with no light left, and
## what each point of light adds.
const DARK_RADIUS := 36.0
const RADIUS_PER_LIGHT := 14.0
## Where the lantern's light is centred, from the lantern-bearer's feet.
const LIGHT_AT := Vector2(0, -10)

## The reeds' material. Every clump of reeds shares it, so changing its
## amount here changes them all.
@export var sway: ShaderMaterial

# How many wisps have been collected since the garden opened.
var _wisps := 0

@onready var _hud: Hud = $Hud
@onready var _actors: Node2D = $Field/Actors
@onready var _bearer: Bearer = $Field/Actors/Bearer
@onready var _darkness: ColorRect = $Darkness


func _ready() -> void:
	print("Shader Studio ready: slot %d, %d of %d spirits, light %d" % [
			Saves.slot, Game.collected().size(), Game.SPIRITS, Game.light()])
	_hud.show_light(Game.light(), Game.MAX_LIGHT)
	_hud.show_count(_wisps, Game.SPIRITS)
	# A defeated spirit adds its wisp to Actors: listen to each one that comes.
	_actors.child_entered_tree.connect(_on_actor_added)
	# The darkness is hidden in the editor, where it would cover the garden.
	_darkness.show()
	_set_darkness(&"radius", light_radius(Game.light()))
	_blow()


func _process(_delta: float) -> void:
	# The rect starts at the screen's top left corner and nothing scrolls, so
	# a position in the garden is also a position in the rect.
	_set_darkness(&"light_at", _bearer.global_position + LIGHT_AT)


## How far the lantern lights the garden with this much light left.
func light_radius(light: int) -> float:
	return DARK_RADIUS + RADIUS_PER_LIGHT * light


func _set_darkness(uniform: StringName, value: Variant) -> void:
	(_darkness.material as ShaderMaterial).set_shader_parameter(uniform, value)


func _on_actor_added(actor: Node) -> void:
	if actor is Wisp:
		(actor as Wisp).collected.connect(_on_wisp_collected)


func _on_wisp_collected(_wisp: Wisp) -> void:
	_wisps += 1
	_hud.show_count(_wisps, Game.SPIRITS)


# Runs the wind for as long as the garden is open: a wait, a gust that
# rises quickly, and a slow fall back to calm.
func _blow() -> void:
	sway.set_shader_parameter(&"amount", CALM)
	var wind := create_tween().set_loops()
	wind.tween_interval(GUST_EVERY - 2.0)
	wind.tween_property(sway, "shader_parameter/amount", GUST, 0.4)
	wind.tween_property(sway, "shader_parameter/amount", CALM, 1.6)
```

**Why it works:** a uniform with `hint_screen_texture` is filled with a
copy of everything drawn so far, so this shader's input is the whole
picture, not one sprite. For each pixel it reads what is already there at
`SCREEN_UV`, measures how far the pixel is from `light_at`, and multiplies
the colour by the night's blue where that is further than the radius.
Because the rect is drawn after `Field` and before the HUD's CanvasLayer,
the garden darkens and the HUD does not. `_process()` sends the lantern's
position every frame, and `light_radius()` makes the pool smaller as the
light runs down: both are plain uniforms set from GDScript.

**Screenshot:** ![The garden scene with Darkness shown and boxed in the Scene dock: the 2D view is dark blue outside a stepped circle of light in the middle, and the Inspector has its material open with Light At, Radius and Night under Shader Parameters boxed](../../docs/img/04/step-17.png)

**Checkpoint:** press **F5** and start a new game. It is night: the garden
is dark blue except for a pool of light round the lantern-bearer, which
falls away in three steps. Walk about: the light goes with you, and the
spirits beyond it are dim shapes until you come near. The HUD stays
bright.

![The garden at night: a stepped pool of light round the lantern-bearer on the path, dim blue spirits, lanterns and reeds beyond it, and the HUD strip bright above](../../docs/img/04/step-17-game.png)

**If it goes wrong:**

- *The game looks as it did before.* `Darkness` is still hidden and the
  script isn't showing it: check that `_ready()` calls `_darkness.show()`.
- *The HUD is dark too.* `Darkness` isn't a child of `Garden` but of `Hud`,
  or the HUD's root isn't a CanvasLayer.

**Solution:** [solutions/step-17/](solutions/step-17/)

### Step 18: A ripple on every zap

**Goal:** send a ring out from each zap that bends the picture as it
passes, and learn what a second screen-reading shader needs.

**Nodes and settings:**

1. Make a new shader, `res://shaders/ripple.gdshader`, with the code
   below.
2. Open `garden.tscn`. Add a **ColorRect** child of `Garden` named
   `Ripple` and drag it to just above `Darkness`. Set its **Size** to
   (320, 180) and **Mouse > Filter** to **Ignore**, give it a **New
   ShaderMaterial** with `shaders/ripple.gdshader`, and hide it with its
   eye.
3. Add a **BackBufferCopy** child of `Garden` named `ScreenCopy`, and drag
   it between `Ripple` and `Darkness`. Set its **Copy Mode** to
   **Viewport**. The order is now `Field`, `Ripple`, `ScreenCopy`,
   `Darkness`, `Hud`.
4. In `scripts/bearer.gd`, add the `zapped` signal and emit it in `_zap()`,
   as in the code below. Replace `scripts/garden.gd`.

**Code:** `shaders/ripple.gdshader`:

```glsl
shader_type canvas_item;

// The picture drawn so far.
uniform sampler2D screen : hint_screen_texture, filter_nearest;
// Where the ripple starts, in pixels from the rect's top left corner.
uniform vec2 center = vec2(160.0, 90.0);
// How far the ripple has spread: 0 at its start, 1 at its end.
uniform float progress : hint_range(0.0, 1.0) = 0.0;
// How far the ring travels, how wide it is and how far it pushes the
// picture, all in pixels.
uniform float reach = 44.0;
uniform float width = 7.0;
uniform float push = 4.0;
// The rect's size, in pixels.
uniform vec2 size = vec2(320.0, 180.0);

void fragment() {
	vec2 from_center = floor(UV * size) + 0.5 - center;
	float away = length(from_center);
	// 1 on the ring, falling to 0 a ring's width to either side of it.
	float on_ring = 1.0 - smoothstep(0.0, width, abs(away - progress * reach));
	// The push fades as the ring spreads, and is kept to whole pixels.
	float force = round(on_ring * (1.0 - progress) * push);
	// normalize() gives the direction away from the centre, 1 long.
	vec2 shift = normalize(from_center) * force;
	// One pixel of the game is 1 / size of the screen.
	COLOR = vec4(texture(screen, SCREEN_UV - shift / size).rgb, 1.0);
}
```

`scripts/bearer.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Bearer
extends CharacterBody2D
## The lantern-bearer. The move actions walk them in eight directions, and
## they face the way they last moved. The nearest spirit in reach becomes the
## lantern's target, next_target moves on to another, and the zap action
## fires the lantern at the target.

## Sent when a zap hits a spirit, with the place it hit, in global coordinates.
signal zapped(at: Vector2)

## Walking speed, in pixels per second.
const SPEED := 70.0
## How far the lantern's zap reaches, in pixels.
const REACH := 72.0
## How long a zap takes, in seconds: the zap animation's length.
const ZAP_TIME := 0.3
## Where the raised lantern is, from the lantern-bearer's feet.
const LANTERN_AT := Vector2(0, -22)
## Where a spirit's middle is, from the point on the ground under it.
const SPIRIT_MIDDLE := Vector2(0, -12)
const BOLT_SCENE: PackedScene = preload("res://scenes/bolt.tscn")

## The way the lantern-bearer faces: "down", "up", "left" or "right".
var facing := "down"
## The spirit the lantern is aimed at, or null.
var target: Spirit = null

var _zapping := false

@onready var _layers: Array[AnimatedSprite2D] = [$Body, $Robe, $Hair, $Hat, $Lantern]
@onready var _glow: Sprite2D = $Glow
@onready var _zap_sound: AudioStreamPlayer = $ZapSound
@onready var _target_sound: AudioStreamPlayer = $TargetSound


func _ready() -> void:
	show_light(Game.light(), Game.MAX_LIGHT)


## Sets the lantern's glow for `light` out of `full`.
func show_light(light: int, full: int) -> void:
	var glow_material := _glow.material as ShaderMaterial
	glow_material.set_shader_parameter(&"strength", float(light) / full)


func _physics_process(_delta: float) -> void:
	_update_target()
	# A zap roots the lantern-bearer to the spot until it is over.
	if _zapping:
		return
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = direction * SPEED
	move_and_slide()

	if direction != Vector2.ZERO:
		facing = _facing_for(direction)
	# Every layer plays the same animation, so the doll stays in one piece.
	_play(("walk_" if direction != Vector2.ZERO else "idle_") + facing)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"zap") and not _zapping:
		_zap()
	elif event.is_action_pressed(&"next_target"):
		_next_target()


## The spirits within REACH, nearest first.
func spirits_in_reach() -> Array[Spirit]:
	var in_reach: Array[Spirit] = []
	for node in get_tree().get_nodes_in_group(&"spirits"):
		var spirit := node as Spirit
		if _distance_to(spirit) <= REACH:
			in_reach.append(spirit)
	in_reach.sort_custom(func(a: Spirit, b: Spirit) -> bool:
		return _distance_to(a) < _distance_to(b))
	return in_reach


func _distance_to(spirit: Spirit) -> float:
	return global_position.distance_to(spirit.global_position)


# Keeps the target while it is in reach; otherwise takes the nearest spirit.
func _update_target() -> void:
	var in_reach := spirits_in_reach()
	if not is_instance_valid(target) or target not in in_reach:
		_set_target(in_reach[0] if not in_reach.is_empty() else null)


# Moves the target on to the next nearest spirit, and round to the first.
func _next_target() -> void:
	var in_reach := spirits_in_reach()
	if in_reach.size() < 2:
		return
	_set_target(in_reach[(in_reach.find(target) + 1) % in_reach.size()])


func _set_target(spirit: Spirit) -> void:
	if spirit == target:
		return
	# The old target may have been freed since it was chosen.
	if is_instance_valid(target):
		target.set_targeted(false)
	target = spirit
	if target != null:
		target.set_targeted(true)
		_target_sound.play()


func _zap() -> void:
	_zapping = true
	if is_instance_valid(target):
		facing = _facing_for(target.global_position - global_position)
		var bolt := BOLT_SCENE.instantiate() as Bolt
		get_parent().add_child(bolt)
		var at := target.global_position + SPIRIT_MIDDLE
		bolt.strike(global_position + LANTERN_AT, at)
		target.hit()
		zapped.emit(at)
	_play("zap_" + facing)
	_zap_sound.play()
	await get_tree().create_timer(ZAP_TIME).timeout
	_zapping = false


func _play(animation: String) -> void:
	for layer in _layers:
		layer.play(animation)


func _facing_for(direction: Vector2) -> String:
	if absf(direction.x) > absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"
```

`scripts/garden.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The game scene. It blows a gust of wind through the reeds every few
## seconds, keeps the HUD's light meter and spirit count up to date, and tells
## the darkness where the lantern is and how far its light reaches, and
## sends a ripple out from every zap that hits.

## How far the reeds lean between gusts and in one, in pixels.
const CALM := 1.0
const GUST := 3.0
## The time from one gust to the next, in seconds.
const GUST_EVERY := 4.0
## How far the lantern lights the garden, in pixels: with no light left, and
## what each point of light adds.
const DARK_RADIUS := 36.0
const RADIUS_PER_LIGHT := 14.0
## Where the lantern's light is centred, from the lantern-bearer's feet.
const LIGHT_AT := Vector2(0, -10)
## How long a zap's ripple takes to spread, in seconds.
const RIPPLE_TIME := 0.4

## The reeds' material. Every clump of reeds shares it, so changing its
## amount here changes them all.
@export var sway: ShaderMaterial

# How many wisps have been collected since the garden opened.
var _wisps := 0

# The ripple's tween while its ring spreads, so the next zap can stop it.
var _ripple_tween: Tween

@onready var _hud: Hud = $Hud
@onready var _actors: Node2D = $Field/Actors
@onready var _bearer: Bearer = $Field/Actors/Bearer
@onready var _darkness: ColorRect = $Darkness
@onready var _ripple: ColorRect = $Ripple


func _ready() -> void:
	print("Shader Studio ready: slot %d, %d of %d spirits, light %d" % [
			Saves.slot, Game.collected().size(), Game.SPIRITS, Game.light()])
	_hud.show_light(Game.light(), Game.MAX_LIGHT)
	_hud.show_count(_wisps, Game.SPIRITS)
	# A defeated spirit adds its wisp to Actors: listen to each one that comes.
	_actors.child_entered_tree.connect(_on_actor_added)
	# The darkness is hidden in the editor, where it would cover the garden.
	_darkness.show()
	_set_darkness(&"radius", light_radius(Game.light()))
	_bearer.zapped.connect(_on_bearer_zapped)
	_blow()


func _process(_delta: float) -> void:
	# The rect starts at the screen's top left corner and nothing scrolls, so
	# a position in the garden is also a position in the rect.
	_set_darkness(&"light_at", _bearer.global_position + LIGHT_AT)


## How far the lantern lights the garden with this much light left.
func light_radius(light: int) -> float:
	return DARK_RADIUS + RADIUS_PER_LIGHT * light


func _set_darkness(uniform: StringName, value: Variant) -> void:
	(_darkness.material as ShaderMaterial).set_shader_parameter(uniform, value)


func _on_actor_added(actor: Node) -> void:
	if actor is Wisp:
		(actor as Wisp).collected.connect(_on_wisp_collected)


func _on_wisp_collected(_wisp: Wisp) -> void:
	_wisps += 1
	_hud.show_count(_wisps, Game.SPIRITS)


# Runs the wind for as long as the garden is open: a wait, a gust that
# rises quickly, and a slow fall back to calm.
func _blow() -> void:
	sway.set_shader_parameter(&"amount", CALM)
	var wind := create_tween().set_loops()
	wind.tween_interval(GUST_EVERY - 2.0)
	wind.tween_property(sway, "shader_parameter/amount", GUST, 0.4)
	wind.tween_property(sway, "shader_parameter/amount", CALM, 1.6)


# A ring spreads from where the zap hit. The ripple's rect only shows while
# its ring is moving: a shader that reads the screen costs time even when it
# changes nothing.
func _on_bearer_zapped(at: Vector2) -> void:
	var ripple_material := _ripple.material as ShaderMaterial
	ripple_material.set_shader_parameter(&"center", at)
	ripple_material.set_shader_parameter(&"progress", 0.0)
	_ripple.show()
	# A zap while a ring still spreads starts a new ring: stop the last tween,
	# or it would hide the new ring when it ends.
	if _ripple_tween != null:
		_ripple_tween.kill()
	_ripple_tween = create_tween()
	_ripple_tween.tween_property(ripple_material, "shader_parameter/progress", 1.0, RIPPLE_TIME)
	_ripple_tween.tween_callback(_ripple.hide)
```

**Why it works:** the ripple doesn't change a pixel's colour, it changes
*where the pixel reads the screen from*: on the ring, each pixel takes the
colour of a pixel a little nearer the centre, which pushes the picture
outwards there. The script tweens `progress` from 0 to 1 and the ring's
radius follows. Godot copies the screen for `hint_screen_texture` only
once, the first time a shader asks. `Darkness` asks second, so without help
it would be given the picture from before the ripple, and the ripple would
vanish under it. A BackBufferCopy copies the screen again at its place in
the scene, so what comes after it sees what came before.

**Screenshot:** ![The garden scene with ScreenCopy selected: Ripple and ScreenCopy are boxed in the Scene dock, one above the other, and Copy Mode, Viewport, is boxed in the Inspector](../../docs/img/04/step-18.png)

**Checkpoint:** press **F5**, start a new game and zap a spirit. A ring
spreads from the spirit and the moss and stones bend as it passes over
them, for less than half a second. Then delete `ScreenCopy` for a moment
and try again: the ripple is gone, though the script still runs it. Undo
the delete with **Ctrl+Z**.

![A zap just after it hits: the stepping stones and moss round the spirit are pushed out of place along a ring](../../docs/img/04/step-18-game.png)

**If it goes wrong:** *no ring shows, though the zap works.* `ScreenCopy`
is missing, or isn't between `Ripple` and `Darkness` in the Scene dock, so
the darkness is drawn from the picture as it was before the ripple.

**Solution:** [solutions/step-18/](solutions/step-18/)

### Step 19: The hunt

**Goal:** turn the garden into the game: twelve spirits of three kinds made
from data, light that a spirit's touch takes away, a win and a lose screen,
a save on every wisp, and a wipe that opens the garden.

**Nodes and settings:**

1. **A kind of spirit.** Make a script on its own at
   `res://scripts/spirit_kind.gd`, with the code below. It defines a new
   type of resource.
2. **Three kinds.** In the FileSystem dock make a folder named `data`.
   Right-click it, **Create New > Resource...**, pick **SpiritKind** and
   save it as `res://data/wisp.tres`. Make `mask.tres` and `ghost.tres` the
   same way, and set them in the Inspector:

   | File | Frames | Zaps | Speed | Behaviour |
   | --- | --- | --- | --- | --- |
   | `wisp.tres` | `assets/art/garden_spirit_wisp.tres` | 1 | 10 | Drift |
   | `mask.tres` | `assets/art/garden_spirit_mask.tres` | 2 | 34 | Circle |
   | `ghost.tres` | `assets/art/garden_spirit_ghost.tres` | 3 | 24 | Hide |

3. **The lantern-bearer's group.** Open `bearer.tscn`, select `Bearer` and
   add it to a new group named `bearer`, as you did for the spirits. Save.
4. **The wipe.** Make a new shader, `res://shaders/wipe.gdshader`, with the
   code below. Open `garden.tscn`, add a **CanvasLayer** child of `Garden`
   named `Wipe` with **Layer** 2, and give it a **ColorRect** child named
   `Cover`: **Size** (320, 180), **Color** (0.05, 0.05, 0.1), **Mouse >
   Filter** **Ignore**, a **New ShaderMaterial** with `wipe.gdshader`, and
   hidden with its eye.
5. **The end of a hunt.** Drag `shell/end_screen.tscn` onto `Garden` and
   hide it with its eye. Add three **AudioStreamPlayer** children of
   `Garden`, all on the `SFX` bus:

   | Node | Stream | Process > Mode |
   | --- | --- | --- |
   | `DimSound` | `sfx_dim.wav` | Inherit |
   | `LanternOutSound` | `sfx_lantern_out.wav` | Always |
   | `HuntDoneSound` | `sfx_hunt_done.wav` | Always |

   The last two keep playing after the end screen pauses the game.
6. **Out with the three.** Delete `Spirit`, `Spirit2` and `Spirit3` from
   `Actors`: the script adds the hunt's twelve. Save.
7. Replace `scripts/spirit.gd`, `scripts/garden.gd` and the others below.

**Code:** `scripts/spirit_kind.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name SpiritKind
extends Resource
## What one kind of spirit is like. Each kind is a .tres file in data/, made
## and edited in the Inspector.

## How a spirit behaves: it drifts round its home, circles the
## lantern-bearer and darts in, or hides until the lantern-bearer is near
## and then gives chase.
enum Behaviour { DRIFT, CIRCLE, HIDE }

## The spirit's animations.
@export var frames: SpriteFrames
## How many zaps it takes.
@export var zaps := 1
## How fast it moves, in pixels per second.
@export var speed := 10.0
@export var behaviour := Behaviour.DRIFT
```

`shaders/wipe.gdshader`:

```glsl
shader_type canvas_item;

// How much of the screen is covered: 0 is all clear, 1 is all dark.
uniform float progress : hint_range(0.0, 1.0) = 0.0;
// The middle of the opening, in pixels from the rect's top left corner.
uniform vec2 center = vec2(160.0, 90.0);
// The rect's size, in pixels.
uniform vec2 size = vec2(320.0, 180.0);

void fragment() {
	float away = distance(floor(UV * size) + 0.5, center);
	// The opening is a circle that shrinks as progress grows. length(size)
	// is the screen's diagonal: no pixel is further from the centre.
	float opening = (1.0 - progress) * length(size);
	// The rect's own colour, shown only outside the opening.
	COLOR.a *= step(opening, away);
}
```

`scripts/spirit.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Spirit
extends Area2D
## A spirit. Its kind says how it looks, how many zaps it takes and how it
## moves. It wears an outline while it is the lantern's target, flashes white
## when the zap hits it, and on its last hit dissolves and leaves a wisp to
## collect.

## Sent on the hit that defeats the spirit.
signal defeated(spirit: Spirit)
## Sent when the spirit touches the lantern-bearer.
signal touched(spirit: Spirit)

## How long a flash takes to fade, in seconds.
const FLASH_TIME := 0.3
## How far from home a spirit drifts, in pixels, across and up or down.
const DRIFT_RANGE := Vector2(20, 10)
## How long a defeated spirit takes to dissolve, in seconds.
const DISSOLVE_TIME := 0.6
## How close the lantern-bearer comes before a circling spirit takes notice.
const NOTICE := 72.0
## A circling spirit's distance from the lantern-bearer, and how long it
## circles and then darts in, in seconds.
const CIRCLE_RADIUS := 44.0
const CIRCLE_TIME := 2.4
const DART_TIME := 0.7
## How close the lantern-bearer comes before a hiding spirit shows itself.
const WAKE := 56.0
## How far a spirit springs back after touching the lantern-bearer.
const SPRING_BACK := 30.0
const WISP_SCENE: PackedScene = preload("res://scenes/wisp.tscn")

## What kind of spirit this is. With none, it is a drifting one.
@export var kind: SpiritKind
## How many zaps the spirit takes. Its kind, if it has one, sets this.
@export var zaps := 1

## The spirit's number in the hunt, which its wisp carries on. -1 if it
## isn't one of the hunt's.
var number := -1

var _home := Vector2.ZERO
var _goal := Vector2.ZERO
var _zaps_left := 0
var _speed := 10.0
var _behaviour := SpiritKind.Behaviour.DRIFT
var _hidden := false
var _clock := 0.0

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _shadow: Sprite2D = $Shadow
@onready var _hit_sound: AudioStreamPlayer = $HitSound
@onready var _dissolve_sound: AudioStreamPlayer = $DissolveSound


func _ready() -> void:
	if kind != null:
		_sprite.sprite_frames = kind.frames
		zaps = kind.zaps
		_speed = kind.speed
		_behaviour = kind.behaviour
	_home = position
	_goal = position
	_zaps_left = zaps
	_set_flash(0.0)
	_set_dissolve(0.0)
	set_targeted(false)
	_sprite.play(&"drift")
	body_entered.connect(_on_body_entered)
	if _behaviour == SpiritKind.Behaviour.HIDE:
		_hide_away()


func _physics_process(delta: float) -> void:
	if not is_active():
		return
	var bearer := get_tree().get_first_node_in_group(&"bearer") as Node2D
	match _behaviour:
		SpiritKind.Behaviour.CIRCLE when bearer != null:
			_circle(bearer, delta)
		SpiritKind.Behaviour.HIDE when bearer != null:
			_lurk(bearer, delta)
		_:
			_drift(delta)


## Whether the spirit can still be zapped.
func is_active() -> bool:
	return _zaps_left > 0


## Shows or hides the outline that marks the lantern's target.
func set_targeted(on: bool) -> void:
	_sprite.set_instance_shader_parameter(&"outline_on", 1.0 if on else 0.0)


## One zap from the lantern: a flash, and on the last one the spirit goes.
func hit() -> void:
	if not is_active():
		return
	_zaps_left -= 1
	flash()
	_hit_sound.play()
	if _zaps_left == 0:
		_dissolve_away()


## Turns the spirit white, then fades it back to its own colours.
func flash() -> void:
	_set_flash(1.0)
	# An instance uniform belongs to the sprite, not to the material, and is
	# set through a method. tween_method calls it with each value on the way.
	var tween := create_tween()
	tween.tween_method(_set_flash, 1.0, 0.0, FLASH_TIME)


# At its goal, the spirit picks a new one somewhere round its home.
func _drift(delta: float) -> void:
	if position.distance_to(_goal) < 1.0:
		_goal = _home + Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * DRIFT_RANGE
	position = position.move_toward(_goal, _speed * delta)


# Round the lantern-bearer at a distance for a while, then straight at them.
func _circle(bearer: Node2D, delta: float) -> void:
	if global_position.distance_to(bearer.global_position) > NOTICE:
		_drift(delta)
		return
	_clock += delta
	if fmod(_clock, CIRCLE_TIME + DART_TIME) < CIRCLE_TIME:
		# A point on a ring round the lantern-bearer, which moves round it.
		var on_ring := bearer.global_position + Vector2.from_angle(_clock * 1.3) * CIRCLE_RADIUS
		global_position = global_position.move_toward(on_ring, _speed * delta)
	else:
		global_position = global_position.move_toward(bearer.global_position, _speed * 2.0 * delta)
	_home = position
	_goal = position


# Hidden until the lantern-bearer is near; after that, a slow chase.
func _lurk(bearer: Node2D, delta: float) -> void:
	if _hidden:
		if global_position.distance_to(bearer.global_position) <= WAKE:
			_appear()
		return
	global_position = global_position.move_toward(bearer.global_position, _speed * delta)


# Fully dissolved, with no shadow, out of the lantern's reach and harmless.
func _hide_away() -> void:
	_hidden = true
	_set_dissolve(1.0)
	_shadow.hide()
	remove_from_group(&"spirits")
	set_deferred(&"monitoring", false)


# The dissolve run backwards: the spirit forms out of nothing.
func _appear() -> void:
	_hidden = false
	_shadow.show()
	add_to_group(&"spirits")
	monitoring = true
	var tween := create_tween()
	tween.tween_method(_set_dissolve, 1.0, 0.0, DISSOLVE_TIME)


# Dissolves the spirit, leaves a wisp where it was, and frees it.
func _dissolve_away() -> void:
	# Out of the group at once, so the lantern looks for another target.
	remove_from_group(&"spirits")
	defeated.emit(self)
	# Each frame of the animation would read a different patch of noise.
	_sprite.pause()
	_dissolve_sound.play()
	var tween := create_tween()
	tween.tween_method(_set_dissolve, 0.0, 1.0, DISSOLVE_TIME)
	await tween.finished
	var wisp := WISP_SCENE.instantiate() as Wisp
	wisp.number = number
	wisp.position = position
	get_parent().add_child(wisp)
	queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body is not Bearer or not is_active():
		return
	touched.emit(self)
	# Spring back, so that staying close doesn't count as touch after touch.
	var away := (global_position - body.global_position).normalized()
	if away == Vector2.ZERO:
		away = Vector2.UP
	global_position += away * SPRING_BACK
	_home = position
	_goal = position
	_clock = 0.0


func _set_flash(value: float) -> void:
	_sprite.set_instance_shader_parameter(&"flash", value)


func _set_dissolve(value: float) -> void:
	_sprite.set_instance_shader_parameter(&"dissolve", value)
```

In `scripts/wisp.gd`, a wisp now carries its spirit's number:

```gdscript
# SPDX-License-Identifier: MIT
class_name Wisp
extends Area2D
## What a defeated spirit leaves behind. The lantern-bearer collects it by
## walking into it.

## Sent when the lantern-bearer collects the wisp.
signal collected(wisp: Wisp)

## The number of the spirit that left this wisp, or -1.
var number := -1

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	_sprite.play(&"wisp")
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is not Bearer:
		return
	collected.emit(self)
	# Out of sight and out of reach at once, and freed when its sound is over.
	hide()
	set_deferred(&"monitoring", false)
	_sound.play()
	await get_tree().create_timer(_sound.stream.get_length()).timeout
	queue_free()
```

In `scripts/bearer.gd`, there are a `_done` flag, `lantern_out()`, `cheer()`
and `_finish()`, and `_physics_process()` and `_unhandled_input()` start by
checking the flag:

```gdscript
# SPDX-License-Identifier: MIT
class_name Bearer
extends CharacterBody2D
## The lantern-bearer. The move actions walk them in eight directions, and
## they face the way they last moved. The nearest spirit in reach becomes the
## lantern's target, next_target moves on to another, and the zap action
## fires the lantern at the target.

## Sent when a zap hits a spirit, with the place it hit, in global coordinates.
signal zapped(at: Vector2)

## Walking speed, in pixels per second.
const SPEED := 70.0
## How far the lantern's zap reaches, in pixels.
const REACH := 72.0
## How long a zap takes, in seconds: the zap animation's length.
const ZAP_TIME := 0.3
## Where the raised lantern is, from the lantern-bearer's feet.
const LANTERN_AT := Vector2(0, -22)
## Where a spirit's middle is, from the point on the ground under it.
const SPIRIT_MIDDLE := Vector2(0, -12)
const BOLT_SCENE: PackedScene = preload("res://scenes/bolt.tscn")

## The way the lantern-bearer faces: "down", "up", "left" or "right".
var facing := "down"
## The spirit the lantern is aimed at, or null.
var target: Spirit = null

var _zapping := false
# Set when the hunt is over: the lantern-bearer no longer answers.
var _done := false

@onready var _layers: Array[AnimatedSprite2D] = [$Body, $Robe, $Hair, $Hat, $Lantern]
@onready var _glow: Sprite2D = $Glow
@onready var _zap_sound: AudioStreamPlayer = $ZapSound
@onready var _target_sound: AudioStreamPlayer = $TargetSound


func _ready() -> void:
	show_light(Game.light(), Game.MAX_LIGHT)


## Sets the lantern's glow for `light` out of `full`.
func show_light(light: int, full: int) -> void:
	var glow_material := _glow.material as ShaderMaterial
	glow_material.set_shader_parameter(&"strength", float(light) / full)


## The hunt is lost: the lantern-bearer kneels by the dark lantern.
func lantern_out() -> void:
	_finish("lantern_out")


## The hunt is won.
func cheer() -> void:
	_finish("cheer")


func _finish(animation: String) -> void:
	_done = true
	velocity = Vector2.ZERO
	_set_target(null)
	_play(animation)


func _physics_process(_delta: float) -> void:
	if _done:
		return
	_update_target()
	# A zap roots the lantern-bearer to the spot until it is over.
	if _zapping:
		return
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = direction * SPEED
	move_and_slide()

	if direction != Vector2.ZERO:
		facing = _facing_for(direction)
	# Every layer plays the same animation, so the doll stays in one piece.
	_play(("walk_" if direction != Vector2.ZERO else "idle_") + facing)


func _unhandled_input(event: InputEvent) -> void:
	if _done:
		return
	if event.is_action_pressed(&"zap") and not _zapping:
		_zap()
	elif event.is_action_pressed(&"next_target"):
		_next_target()


## The spirits within REACH, nearest first.
func spirits_in_reach() -> Array[Spirit]:
	var in_reach: Array[Spirit] = []
	for node in get_tree().get_nodes_in_group(&"spirits"):
		var spirit := node as Spirit
		if _distance_to(spirit) <= REACH:
			in_reach.append(spirit)
	in_reach.sort_custom(func(a: Spirit, b: Spirit) -> bool:
		return _distance_to(a) < _distance_to(b))
	return in_reach


func _distance_to(spirit: Spirit) -> float:
	return global_position.distance_to(spirit.global_position)


# Keeps the target while it is in reach; otherwise takes the nearest spirit.
func _update_target() -> void:
	var in_reach := spirits_in_reach()
	if not is_instance_valid(target) or target not in in_reach:
		_set_target(in_reach[0] if not in_reach.is_empty() else null)


# Moves the target on to the next nearest spirit, and round to the first.
func _next_target() -> void:
	var in_reach := spirits_in_reach()
	if in_reach.size() < 2:
		return
	_set_target(in_reach[(in_reach.find(target) + 1) % in_reach.size()])


func _set_target(spirit: Spirit) -> void:
	if spirit == target:
		return
	# The old target may have been freed since it was chosen.
	if is_instance_valid(target):
		target.set_targeted(false)
	target = spirit
	if target != null:
		target.set_targeted(true)
		_target_sound.play()


func _zap() -> void:
	_zapping = true
	if is_instance_valid(target):
		facing = _facing_for(target.global_position - global_position)
		var bolt := BOLT_SCENE.instantiate() as Bolt
		get_parent().add_child(bolt)
		var at := target.global_position + SPIRIT_MIDDLE
		bolt.strike(global_position + LANTERN_AT, at)
		target.hit()
		zapped.emit(at)
	_play("zap_" + facing)
	_zap_sound.play()
	await get_tree().create_timer(ZAP_TIME).timeout
	_zapping = false


func _play(animation: String) -> void:
	for layer in _layers:
		layer.play(animation)


func _facing_for(direction: Vector2) -> String:
	if absf(direction.x) > absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"
```

At the end of `scripts/game.gd`, add `record_win()`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: which spirits have been
## collected, the light left in the lantern, the time the hunt has taken and
## the best time for a whole hunt. An autoload, reached as Game.

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The lantern's full light.
const MAX_LIGHT := 5
## How many spirits the garden holds.
const SPIRITS := 12


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new hunt: nothing collected, a full lantern, no time spent and no
	# best time yet.
	Saves.defaults = {"collected": [], "light": MAX_LIGHT, "time": 0.0, "best_time": 0.0}


## The numbers of the spirits collected so far, each from 0 to SPIRITS - 1.
func collected() -> Array[int]:
	var numbers: Array[int] = []
	# JSON has one kind of number, so a loaded save holds 3.0, not 3.
	for number: Variant in Saves.state.get("collected", []):
		numbers.append(int(number))
	return numbers


## Whether the spirit with this number has been collected.
func is_collected(number: int) -> bool:
	return number in collected()


## Records a collected spirit. Collecting one twice changes nothing.
func collect(number: int) -> void:
	if is_collected(number):
		return
	var numbers := collected()
	numbers.append(number)
	Saves.state["collected"] = numbers


## The light left in the lantern, from 0 to MAX_LIGHT.
func light() -> int:
	return int(Saves.state.get("light", MAX_LIGHT))


## Sets the light left, kept between 0 and MAX_LIGHT.
func set_light(value: int) -> void:
	Saves.state["light"] = clampi(value, 0, MAX_LIGHT)


## The time this hunt has taken so far, in seconds.
func time() -> float:
	return float(Saves.state.get("time", 0.0))


## Adds to the time this hunt has taken.
func add_time(seconds: float) -> void:
	Saves.state["time"] = time() + seconds


## The fastest whole hunt in this save, in seconds, or 0 if none is finished.
func best_time() -> float:
	return float(Saves.state.get("best_time", 0.0))


## Records a finished hunt: the best time is kept, and the save goes back to
## the start, ready for a new hunt.
func record_win() -> void:
	var best := best_time()
	if best == 0.0 or time() < best:
		best = time()
	Saves.state = Saves.defaults.duplicate(true)
	Saves.state["best_time"] = best
```

`scripts/garden.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The game scene: the hunt. It puts the spirits in the garden, counts the
## wisps collected and saves on each one, takes light away when a spirit
## touches the lantern-bearer, and ends the hunt as won or lost. It also
## drives the effects that belong to the whole garden: the wind in the reeds,
## the darkness, the ripple and the opening wipe.

const SPIRIT_SCENE: PackedScene = preload("res://scenes/spirit.tscn")
const WISP_KIND: SpiritKind = preload("res://data/wisp.tres")
const MASK_KIND: SpiritKind = preload("res://data/mask.tres")
const GHOST_KIND: SpiritKind = preload("res://data/ghost.tres")
## The hunt: each spirit's kind and where it starts, in the field. A spirit's
## place in this list is its number in the save.
const HUNT: Array[Array] = [
	[WISP_KIND, Vector2(220, 104)], [WISP_KIND, Vector2(250, 56)],
	[WISP_KIND, Vector2(30, 40)], [WISP_KIND, Vector2(104, 40)],
	[WISP_KIND, Vector2(30, 132)], [MASK_KIND, Vector2(272, 124)],
	[MASK_KIND, Vector2(292, 76)], [MASK_KIND, Vector2(24, 88)],
	[MASK_KIND, Vector2(64, 44)], [GHOST_KIND, Vector2(296, 40)],
	[GHOST_KIND, Vector2(88, 92)], [GHOST_KIND, Vector2(228, 138)],
]

## How far the reeds lean between gusts and in one, in pixels.
const CALM := 1.0
const GUST := 3.0
## The time from one gust to the next, in seconds.
const GUST_EVERY := 4.0
## How far the lantern lights the garden, in pixels: with no light left, and
## what each point of light adds.
const DARK_RADIUS := 36.0
const RADIUS_PER_LIGHT := 14.0
## Where the lantern's light is centred, from the lantern-bearer's feet.
const LIGHT_AT := Vector2(0, -10)
## How long a zap's ripple takes to spread, in seconds.
const RIPPLE_TIME := 0.4
## How long the lantern-bearer is safe after a spirit's touch, in seconds.
const SAFE_TIME := 1.0
## How long the opening wipe takes, and the pause before an end screen.
const WIPE_TIME := 0.7
const END_WAIT := 1.2

## The reeds' material. Every clump of reeds shares it, so changing its
## amount here changes them all.
@export var sway: ShaderMaterial

var _safe_for := 0.0
var _over := false

# The ripple's tween while its ring spreads, so the next zap can stop it.
var _ripple_tween: Tween

@onready var _hud: Hud = $Hud
@onready var _actors: Node2D = $Field/Actors
@onready var _bearer: Bearer = $Field/Actors/Bearer
@onready var _darkness: ColorRect = $Darkness
@onready var _ripple: ColorRect = $Ripple
@onready var _cover: ColorRect = $Wipe/Cover
@onready var _end_screen: EndScreen = $EndScreen
@onready var _dim_sound: AudioStreamPlayer = $DimSound
@onready var _lantern_out_sound: AudioStreamPlayer = $LanternOutSound
@onready var _hunt_done_sound: AudioStreamPlayer = $HuntDoneSound


func _ready() -> void:
	print("Shader Studio ready: slot %d, %d of %d spirits, light %d" % [
			Saves.slot, Game.collected().size(), Game.SPIRITS, Game.light()])
	_hud.show_light(Game.light(), Game.MAX_LIGHT)
	_hud.show_count(Game.collected().size(), Game.SPIRITS)
	# A defeated spirit adds its wisp to Actors: listen to each one that comes.
	_actors.child_entered_tree.connect(_on_actor_added)
	_add_spirits()
	# The darkness is hidden in the editor, where it would cover the garden.
	_darkness.show()
	_set_darkness(&"radius", light_radius(Game.light()))
	_bearer.zapped.connect(_on_bearer_zapped)
	_end_screen.next_pressed.connect(_on_retry_pressed)
	_blow()
	_open_wipe()


func _process(delta: float) -> void:
	# The rect starts at the screen's top left corner and nothing scrolls, so
	# a position in the garden is also a position in the rect.
	_set_darkness(&"light_at", _bearer.global_position + LIGHT_AT)
	if not _over:
		Game.add_time(delta)
		_safe_for = maxf(_safe_for - delta, 0.0)


## How far the lantern lights the garden with this much light left.
func light_radius(light: int) -> float:
	return DARK_RADIUS + RADIUS_PER_LIGHT * light


# Every spirit of the hunt that the save doesn't have as collected.
func _add_spirits() -> void:
	for number in HUNT.size():
		if Game.is_collected(number):
			continue
		var spirit := SPIRIT_SCENE.instantiate() as Spirit
		spirit.kind = HUNT[number][0]
		spirit.number = number
		spirit.position = HUNT[number][1]
		spirit.touched.connect(_on_spirit_touched)
		_actors.add_child(spirit)


func _on_actor_added(actor: Node) -> void:
	if actor is Wisp:
		(actor as Wisp).collected.connect(_on_wisp_collected)


# A wisp collected is a spirit caught: the save records it at once.
func _on_wisp_collected(wisp: Wisp) -> void:
	if wisp.number < 0 or _over:
		return
	Game.collect(wisp.number)
	_hud.show_count(Game.collected().size(), Game.SPIRITS)
	if Game.collected().size() == Game.SPIRITS:
		_win()
	else:
		Saves.save_run()


# A touch costs one point of light, but not while the last touch is fresh.
func _on_spirit_touched(_spirit: Spirit) -> void:
	if _safe_for > 0.0 or _over:
		return
	_safe_for = SAFE_TIME
	Game.set_light(Game.light() - 1)
	_hud.show_light(Game.light(), Game.MAX_LIGHT)
	_bearer.show_light(Game.light(), Game.MAX_LIGHT)
	var shrink := create_tween()
	shrink.tween_property(_darkness.material, "shader_parameter/radius",
			light_radius(Game.light()), 0.3)
	if Game.light() == 0:
		_lose()
	else:
		_dim_sound.play()


func _win() -> void:
	_over = true
	var time := Game.time()
	Game.record_win()
	Saves.save_run()
	_bearer.cheer()
	_hunt_done_sound.play()
	await get_tree().create_timer(END_WAIT).timeout
	_end_screen.open("The garden is quiet", "All %d spirits in %s. Best: %s." % [
			Game.SPIRITS, clock(time), clock(Game.best_time())])


func _lose() -> void:
	_over = true
	_bearer.lantern_out()
	_lantern_out_sound.play()
	await get_tree().create_timer(END_WAIT).timeout
	_end_screen.open("The lantern went out", "%d of %d spirits collected." % [
			Game.collected().size(), Game.SPIRITS], "Retry")


# The hunt goes on from the spirits already collected, with a full lantern.
func _on_retry_pressed() -> void:
	Game.set_light(Game.MAX_LIGHT)
	get_tree().reload_current_scene()


## A time in seconds as minutes and seconds, such as 1:07.
func clock(seconds: float) -> String:
	var whole := int(seconds)
	@warning_ignore("integer_division")
	return "%d:%02d" % [whole / 60, whole % 60]


func _set_darkness(uniform: StringName, value: Variant) -> void:
	(_darkness.material as ShaderMaterial).set_shader_parameter(uniform, value)


# Runs the wind for as long as the garden is open: a wait, a gust that
# rises quickly, and a slow fall back to calm.
func _blow() -> void:
	sway.set_shader_parameter(&"amount", CALM)
	var wind := create_tween().set_loops()
	wind.tween_interval(GUST_EVERY - 2.0)
	wind.tween_property(sway, "shader_parameter/amount", GUST, 0.4)
	wind.tween_property(sway, "shader_parameter/amount", CALM, 1.6)


# The garden appears through a circle that opens from the lantern.
func _open_wipe() -> void:
	var cover_material := _cover.material as ShaderMaterial
	cover_material.set_shader_parameter(&"center", _bearer.global_position + LIGHT_AT)
	cover_material.set_shader_parameter(&"progress", 1.0)
	_cover.show()
	var tween := create_tween()
	tween.tween_property(cover_material, "shader_parameter/progress", 0.0, WIPE_TIME)
	tween.tween_callback(_cover.hide)


# A ring spreads from where the zap hit. The ripple's rect only shows while
# its ring is moving: a shader that reads the screen costs time even when it
# changes nothing.
func _on_bearer_zapped(at: Vector2) -> void:
	var ripple_material := _ripple.material as ShaderMaterial
	ripple_material.set_shader_parameter(&"center", at)
	ripple_material.set_shader_parameter(&"progress", 0.0)
	_ripple.show()
	# A zap while a ring still spreads starts a new ring: stop the last tween,
	# or it would hide the new ring when it ends.
	if _ripple_tween != null:
		_ripple_tween.kill()
	_ripple_tween = create_tween()
	_ripple_tween.tween_property(ripple_material, "shader_parameter/progress", 1.0, RIPPLE_TIME)
	_ripple_tween.tween_callback(_ripple.hide)
```

**Why it works:** a script that `extends Resource` and has a `class_name`
becomes a kind of file you can make in the editor, with its `@export`
values in the Inspector, so a spirit's looks and numbers are data and the
code holds only what spirits *do*. Every effect you wrote is reused here
without a new line of shader code: a hiding spirit is one whose `dissolve`
starts at 1 and is tweened back to 0, the meter and the glow follow
`Game.light()`, and the darkness shrinks by a tween on its `radius`. The
wipe is the darkness's idea turned inside out: its rect is dark outside a
circle whose size comes from `progress`. Each wisp collected is recorded
and saved at once, so a hunt can be left at any time and goes on from the
spirits still at large.

**Screenshot:** ![The mask's SpiritKind file open in the Inspector: Frames holds garden_spirit_mask.tres, Zaps is 2, Speed 34 and Behaviour Circle, each boxed](../../docs/img/04/step-19.png)

**Checkpoint:** press **F5** and choose **New Game > Slot 1**.

1. The garden opens through a circle that widens from the lantern. Twelve
   spirits are in it: five pale wisps that drift, four masks with red
   ribbons, and three paper-lantern ghosts you can't see yet.
2. Walk towards a mask. When you are in its reach it circles you, then
   darts in. Let it touch you: the meter loses a fifth, the light round
   you shrinks and the mask springs back. It takes two zaps.
3. Walk on to the bridge: a ghost forms out of nothing beside you and
   follows. It takes three zaps.
4. Collect a wisp, then pause and choose **Return to Title**. Choose
   **Continue > Slot 1**: the count is as you left it, and the spirits you
   collected are gone.
5. Let spirits touch you until the meter is empty: the lantern-bearer
   kneels, and **The lantern went out** shows, with how many you
   collected. Choose **Retry**: the hunt goes on with a full lantern.
6. Collect all twelve: the lantern-bearer cheers, and **The garden is
   quiet** shows your time and your best.

![The hunt in progress at night: masks and a paper-lantern ghost close round the lantern-bearer inside the pool of light, wisps and other masks are dim in the dark, and the HUD reads 3/12 with the meter part empty](../../docs/img/04/step-19-game.png)

![The lose screen over the dimmed garden: The lantern went out, 3 of 12 spirits collected, with Retry and Title buttons](../../docs/img/04/step-19-game-lose.png)

**If it goes wrong:**

- *SpiritKind isn't in the Create New Resource list.* The script has an
  error or isn't saved, or its `class_name` line is missing.
- *The masks and ghosts never move towards you.* `Bearer` isn't in the
  `bearer` group, so they can't find it. Do item 3 again.
- *The game stops with `Node not found: "Wipe/Cover"` (or `EndScreen`, or
  a sound).* That node is missing from `garden.tscn` or has another name.

**Solution:** [solutions/step-19/](solutions/step-19/)

## Part 3: graphics settings

A console game runs on one known machine. A PC game runs on thousands, and
some of them are slow laptops, so PC games let the player trade looks for
speed. This part gives every costly effect a switch, groups the switches
into quality presets, adds V-Sync, and measures what each effect costs.

### Step 20: Switches for every effect

**Goal:** let the player switch off the water's ripples, the reeds' sway,
the zap's ripple and the darkness, each from Options, in two different
ways.

**Nodes and settings:**

1. **Two global uniforms.** Open **Project > Project Settings**, click the
   **Globals** tab and then **Shader Globals**. Type `fx_water` in the name
   box, choose **bool** as its type and click **Add**; tick its **Value**.
   Add `fx_sway` the same way, also ticked. Close Project Settings.
2. Change `shaders/water.gdshader` and `shaders/sway.gdshader` as in the
   code below: each declares its global uniform and does its costly work
   only when that is true.
3. **Four switches in Options.** Open `shell/options.tscn`. Select
   `LargeText` and press **Ctrl+D** four times. Rename the copies, top to
   bottom, `WaterFx`, `SwayFx`, `RippleFx` and `DarknessFx`. Their text is
   set by the script. Save.
4. Change `shell/settings.gd`, `shell/options.gd` and `scripts/garden.gd`
   as in the code below.

**Code:** `shaders/water.gdshader`:

```glsl
shader_type canvas_item;

// How fast the water's picture slides, in pixels per second.
uniform vec2 speed = vec2(3.0, 1.5);
// How far the noise bends the picture, in pixels.
uniform float strength : hint_range(0.0, 4.0) = 2.0;
// Smooth noise that repeats at its edges.
uniform sampler2D noise : repeat_enable, filter_nearest;

// Options > Water ripples. A global uniform is declared in Project Settings
// and has one value for every shader that uses it.
global uniform bool fx_water;

// The size of one water tile, in pixels.
const float TILE = 16.0;

// Where this pixel is in the layer, in pixels: the same for every tile, so
// the noise runs across the whole pond and not tile by tile.
varying vec2 place;

void vertex() {
	place = VERTEX;
}

void fragment() {
	// Whole pixels only: floor() and round() keep the water on the game's
	// pixel grid, like the rest of the art.
	// The half is the middle of the pixel, where a noise reading is safest.
	vec2 at = floor(place) + 0.5;
	vec2 slide = floor(TIME * speed);
	vec2 bend = vec2(0.0);
	// With the effect off the two noise readings are skipped altogether, and
	// the water only slides.
	if (fx_water) {
		// Two readings of the same noise, moving against each other: one
		// bends the picture across, the other up and down.
		float across = texture(noise, at / 64.0 + TIME * vec2(0.03, 0.02)).r;
		float down = texture(noise, at / 64.0 - TIME * vec2(0.02, 0.035) + vec2(0.5)).r;
		bend = round((vec2(across, down) - 0.5) * 2.0 * strength);
	}
	// UV runs from 0 to 1 across the tile's picture, so a pixel is 1 / TILE.
	COLOR = texture(TEXTURE, UV + (slide + bend) / TILE);
}
```

`shaders/sway.gdshader`:

```glsl
shader_type canvas_item;

// How far the top of the sprite leans to each side, in pixels.
uniform float amount : hint_range(0.0, 6.0) = 1.0;
// How fast it sways.
uniform float speed = 2.0;

// Options > Swaying reeds.
global uniform bool fx_sway;

void vertex() {
	// vertex() runs once for each corner of the sprite, before any pixel is
	// drawn. With the effect off, the corner stays where it was.
	if (fx_sway) {
		// MODEL_MATRIX[3] holds where the sprite stands, which gives each
		// one a different place in the sway, so they don't all lean together.
		float phase = MODEL_MATRIX[3].x * 0.37;
		// UV.y is 0 at the sprite's top corners and 1 at its bottom ones, so
		// the top moves all the way and the root not at all.
		VERTEX.x += sin(TIME * speed + phase) * amount * (1.0 - UV.y);
	}
}
```

In `shell/settings.gd`, there are a new `applied` signal, `EFFECTS` and
`effects`; `load_settings()` and `save_settings()` each gain a loop, and
`apply()` gains its last three lines:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## The player's options: volumes, fullscreen, text size, which effects are
## on, and the keys and controller buttons bound to each action. They are saved in
## user://settings.cfg and applied when the game starts. An autoload: every
## scene reaches it as Settings.

## Sent after apply() has put the options to work, for scenes that have
## something of their own to switch.
signal applied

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
	&"zap": "Zap",
	&"next_target": "Next target",
	&"pause": "Pause",
}
## The effects the player can switch off, in the order Options shows them,
## each with the name it has there.
const EFFECTS: Dictionary[StringName, String] = {
	&"water": "Water ripples",
	&"sway": "Swaying reeds",
	&"ripple": "Zap ripple",
	&"darkness": "Darkness",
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
## Whether each effect is on.
var effects: Dictionary[StringName, bool] = {
	&"water": true, &"sway": true, &"ripple": true, &"darkness": true,
}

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
	for effect in EFFECTS:
		effects[effect] = config.get_value("effects", effect, effects[effect])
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
	for effect in EFFECTS:
		config.set_value("effects", effect, effects[effect])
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


## Applies the options to the audio buses, the window, the menu theme and
## the shaders' global uniforms, then says so.
func apply() -> void:
	for bus in BUSES:
		var index := AudioServer.get_bus_index(bus)
		if index >= 0:
			AudioServer.set_bus_volume_linear(index, volumes[bus])
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != mode:
		DisplayServer.window_set_mode(mode)
	_theme.default_font_size = LARGE_TEXT if large_text else NORMAL_TEXT
	# A global uniform has one value for every shader that declares it.
	RenderingServer.global_shader_parameter_set(&"fx_water", effects[&"water"])
	RenderingServer.global_shader_parameter_set(&"fx_sway", effects[&"sway"])
	applied.emit()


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

In `shell/options.gd`, there are `_effect_buttons`, two loops in `_ready()`
and `open()`, and `_on_effect_toggled()`:

```gdscript
# SPDX-License-Identifier: MIT
class_name OptionsScreen
extends Control
## The options screen, opened over the title or the pause menu. Each change
## applies at once, and closing the screen saves them all. Controls opens the
## list of bindings.

signal closed

@onready var _menu: MenuButtons = $Panel/Scroll/Menu
@onready var _master: HSlider = $Panel/Scroll/Menu/Master
@onready var _music: HSlider = $Panel/Scroll/Menu/Music
@onready var _sfx: HSlider = $Panel/Scroll/Menu/Effects
@onready var _fullscreen: CheckButton = $Panel/Scroll/Menu/Fullscreen
@onready var _large_text: CheckButton = $Panel/Scroll/Menu/LargeText
# The check button for each effect in Settings.EFFECTS.
@onready var _effect_buttons: Dictionary[StringName, CheckButton] = {
	&"water": $Panel/Scroll/Menu/WaterFx,
	&"sway": $Panel/Scroll/Menu/SwayFx,
	&"ripple": $Panel/Scroll/Menu/RippleFx,
	&"darkness": $Panel/Scroll/Menu/DarknessFx,
}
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
	for effect in _effect_buttons:
		_effect_buttons[effect].text = Settings.EFFECTS[effect]
		_effect_buttons[effect].toggled.connect(_on_effect_toggled.bind(effect))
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
	for effect in _effect_buttons:
		_effect_buttons[effect].set_pressed_no_signal(Settings.effects[effect])
	show()
	_menu.focus_first()


## Saves the options and hides the screen.
func close() -> void:
	Settings.save_settings()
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


func _on_effect_toggled(on: bool, effect: StringName) -> void:
	Settings.effects[effect] = on
	Settings.apply()
```

In `scripts/garden.gd`, there are `FLAT_NIGHT`, `_field`, `_screen_copy`
and `_use_effects()`, and `_on_bearer_zapped()` starts with a check:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The game scene: the hunt. It puts the spirits in the garden, counts the
## wisps collected and saves on each one, takes light away when a spirit
## touches the lantern-bearer, and ends the hunt as won or lost. It also
## drives the effects that belong to the whole garden: the wind in the reeds,
## the darkness, the ripple and the opening wipe.

const SPIRIT_SCENE: PackedScene = preload("res://scenes/spirit.tscn")
const WISP_KIND: SpiritKind = preload("res://data/wisp.tres")
const MASK_KIND: SpiritKind = preload("res://data/mask.tres")
const GHOST_KIND: SpiritKind = preload("res://data/ghost.tres")
## The hunt: each spirit's kind and where it starts, in the field. A spirit's
## place in this list is its number in the save.
const HUNT: Array[Array] = [
	[WISP_KIND, Vector2(220, 104)], [WISP_KIND, Vector2(250, 56)],
	[WISP_KIND, Vector2(30, 40)], [WISP_KIND, Vector2(104, 40)],
	[WISP_KIND, Vector2(30, 132)], [MASK_KIND, Vector2(272, 124)],
	[MASK_KIND, Vector2(292, 76)], [MASK_KIND, Vector2(24, 88)],
	[MASK_KIND, Vector2(64, 44)], [GHOST_KIND, Vector2(296, 40)],
	[GHOST_KIND, Vector2(88, 92)], [GHOST_KIND, Vector2(228, 138)],
]

## How far the reeds lean between gusts and in one, in pixels.
const CALM := 1.0
const GUST := 3.0
## The time from one gust to the next, in seconds.
const GUST_EVERY := 4.0
## How far the lantern lights the garden, in pixels: with no light left, and
## what each point of light adds.
const DARK_RADIUS := 36.0
const RADIUS_PER_LIGHT := 14.0
## Where the lantern's light is centred, from the lantern-bearer's feet.
const LIGHT_AT := Vector2(0, -10)
## How long a zap's ripple takes to spread, in seconds.
const RIPPLE_TIME := 0.4
## How long the lantern-bearer is safe after a spirit's touch, in seconds.
const SAFE_TIME := 1.0
## How long the opening wipe takes, and the pause before an end screen.
const WIPE_TIME := 0.7
const END_WAIT := 1.2
## The field's tint when the darkness is switched off: night, but the same
## everywhere.
const FLAT_NIGHT := Color(0.5, 0.56, 0.8)

## The reeds' material. Every clump of reeds shares it, so changing its
## amount here changes them all.
@export var sway: ShaderMaterial

var _safe_for := 0.0
var _over := false

# The ripple's tween while its ring spreads, so the next zap can stop it.
var _ripple_tween: Tween

@onready var _hud: Hud = $Hud
@onready var _field: Node2D = $Field
@onready var _actors: Node2D = $Field/Actors
@onready var _bearer: Bearer = $Field/Actors/Bearer
@onready var _darkness: ColorRect = $Darkness
@onready var _ripple: ColorRect = $Ripple
@onready var _screen_copy: BackBufferCopy = $ScreenCopy
@onready var _cover: ColorRect = $Wipe/Cover
@onready var _end_screen: EndScreen = $EndScreen
@onready var _dim_sound: AudioStreamPlayer = $DimSound
@onready var _lantern_out_sound: AudioStreamPlayer = $LanternOutSound
@onready var _hunt_done_sound: AudioStreamPlayer = $HuntDoneSound


func _ready() -> void:
	print("Shader Studio ready: slot %d, %d of %d spirits, light %d" % [
			Saves.slot, Game.collected().size(), Game.SPIRITS, Game.light()])
	_hud.show_light(Game.light(), Game.MAX_LIGHT)
	_hud.show_count(Game.collected().size(), Game.SPIRITS)
	# A defeated spirit adds its wisp to Actors: listen to each one that comes.
	_actors.child_entered_tree.connect(_on_actor_added)
	_add_spirits()
	# The darkness is hidden in the editor, where it would cover the garden.
	# Options can switch it off, and can do so while the game is paused.
	_use_effects()
	Settings.applied.connect(_use_effects)
	_set_darkness(&"radius", light_radius(Game.light()))
	_bearer.zapped.connect(_on_bearer_zapped)
	_end_screen.next_pressed.connect(_on_retry_pressed)
	_blow()
	_open_wipe()


func _process(delta: float) -> void:
	# The rect starts at the screen's top left corner and nothing scrolls, so
	# a position in the garden is also a position in the rect.
	_set_darkness(&"light_at", _bearer.global_position + LIGHT_AT)
	if not _over:
		Game.add_time(delta)
		_safe_for = maxf(_safe_for - delta, 0.0)


## How far the lantern lights the garden with this much light left.
func light_radius(light: int) -> float:
	return DARK_RADIUS + RADIUS_PER_LIGHT * light


# Every spirit of the hunt that the save doesn't have as collected.
func _add_spirits() -> void:
	for number in HUNT.size():
		if Game.is_collected(number):
			continue
		var spirit := SPIRIT_SCENE.instantiate() as Spirit
		spirit.kind = HUNT[number][0]
		spirit.number = number
		spirit.position = HUNT[number][1]
		spirit.touched.connect(_on_spirit_touched)
		_actors.add_child(spirit)


func _on_actor_added(actor: Node) -> void:
	if actor is Wisp:
		(actor as Wisp).collected.connect(_on_wisp_collected)


# A wisp collected is a spirit caught: the save records it at once.
func _on_wisp_collected(wisp: Wisp) -> void:
	if wisp.number < 0 or _over:
		return
	Game.collect(wisp.number)
	_hud.show_count(Game.collected().size(), Game.SPIRITS)
	if Game.collected().size() == Game.SPIRITS:
		_win()
	else:
		Saves.save_run()


# A touch costs one point of light, but not while the last touch is fresh.
func _on_spirit_touched(_spirit: Spirit) -> void:
	if _safe_for > 0.0 or _over:
		return
	_safe_for = SAFE_TIME
	Game.set_light(Game.light() - 1)
	_hud.show_light(Game.light(), Game.MAX_LIGHT)
	_bearer.show_light(Game.light(), Game.MAX_LIGHT)
	var shrink := create_tween()
	shrink.tween_property(_darkness.material, "shader_parameter/radius",
			light_radius(Game.light()), 0.3)
	if Game.light() == 0:
		_lose()
	else:
		_dim_sound.play()


func _win() -> void:
	_over = true
	var time := Game.time()
	Game.record_win()
	Saves.save_run()
	_bearer.cheer()
	_hunt_done_sound.play()
	await get_tree().create_timer(END_WAIT).timeout
	_end_screen.open("The garden is quiet", "All %d spirits in %s. Best: %s." % [
			Game.SPIRITS, clock(time), clock(Game.best_time())])


func _lose() -> void:
	_over = true
	_bearer.lantern_out()
	_lantern_out_sound.play()
	await get_tree().create_timer(END_WAIT).timeout
	_end_screen.open("The lantern went out", "%d of %d spirits collected." % [
			Game.collected().size(), Game.SPIRITS], "Retry")


# The hunt goes on from the spirits already collected, with a full lantern.
func _on_retry_pressed() -> void:
	Game.set_light(Game.MAX_LIGHT)
	get_tree().reload_current_scene()


## A time in seconds as minutes and seconds, such as 1:07.
func clock(seconds: float) -> String:
	var whole := int(seconds)
	@warning_ignore("integer_division")
	return "%d:%02d" % [whole / 60, whole % 60]


# Shows the darkness and the screen copy it needs, or neither. A node that
# isn't drawn costs nothing; without the darkness a flat tint keeps it night.
func _use_effects() -> void:
	var dark := Settings.effects[&"darkness"]
	_darkness.visible = dark
	_screen_copy.visible = dark
	_field.modulate = Color.WHITE if dark else FLAT_NIGHT


func _set_darkness(uniform: StringName, value: Variant) -> void:
	(_darkness.material as ShaderMaterial).set_shader_parameter(uniform, value)


# Runs the wind for as long as the garden is open: a wait, a gust that
# rises quickly, and a slow fall back to calm.
func _blow() -> void:
	sway.set_shader_parameter(&"amount", CALM)
	var wind := create_tween().set_loops()
	wind.tween_interval(GUST_EVERY - 2.0)
	wind.tween_property(sway, "shader_parameter/amount", GUST, 0.4)
	wind.tween_property(sway, "shader_parameter/amount", CALM, 1.6)


# The garden appears through a circle that opens from the lantern.
func _open_wipe() -> void:
	var cover_material := _cover.material as ShaderMaterial
	cover_material.set_shader_parameter(&"center", _bearer.global_position + LIGHT_AT)
	cover_material.set_shader_parameter(&"progress", 1.0)
	_cover.show()
	var tween := create_tween()
	tween.tween_property(cover_material, "shader_parameter/progress", 0.0, WIPE_TIME)
	tween.tween_callback(_cover.hide)


# A ring spreads from where the zap hit. The ripple's rect only shows while
# its ring is moving: a shader that reads the screen costs time even when it
# changes nothing.
func _on_bearer_zapped(at: Vector2) -> void:
	if not Settings.effects[&"ripple"]:
		return
	var ripple_material := _ripple.material as ShaderMaterial
	ripple_material.set_shader_parameter(&"center", at)
	ripple_material.set_shader_parameter(&"progress", 0.0)
	_ripple.show()
	# A zap while a ring still spreads starts a new ring: stop the last tween,
	# or it would hide the new ring when it ends.
	if _ripple_tween != null:
		_ripple_tween.kill()
	_ripple_tween = create_tween()
	_ripple_tween.tween_property(ripple_material, "shader_parameter/progress", 1.0, RIPPLE_TIME)
	_ripple_tween.tween_callback(_ripple.hide)
```

**Why it works:** a *global* uniform is declared once, in Project Settings,
and has one value for every shader that names it, so one line of GDScript
switches an effect in every material at once. The shader still runs, but
its `if` skips the expensive part: the water's two noise readings, the
reeds' `sin()`. That suits effects that are part of something which must be
drawn anyway. The two screen-reading effects are switched the other way:
their nodes are hidden, and a node that isn't drawn costs nothing at all,
not even the copy of the screen. With the darkness off, the field is tinted
one flat night colour through its **Modulate**, which is nearly free, so
the game still looks like night and plays the same.

**Screenshot:** ![Project Settings on the Globals tab, Shader Globals section: fx_sway and fx_water are listed, each with its value ticked, under a row for adding a new one with its type set to bool](../../docs/img/04/step-20.png)

**Checkpoint:** press **F5**, start a new game, pause and choose
**Options**. Scroll down: there are four new switches, all on.

1. Switch **Water ripples** off: behind the menu the pond's ripples
   straighten into rows that only slide.
2. Switch **Swaying reeds** off: the reeds stand still.
3. Switch **Darkness** off: the whole garden shows in a flat blue tint.
   Switch it on again.
4. Switch **Zap ripple** off, go back to the game and zap a spirit: no
   ring. Close the game and start it again: the switches are as you left
   them.

![The garden with every effect off: the pond's ripples in straight rows, the reeds upright, and the whole garden in one flat blue tint with every spirit in view](../../docs/img/04/step-20-game.png)

**If it goes wrong:** *the Output panel says `Shader uses global parameter
'fx_water', but it was removed at some point. Material will not display
correctly.`* The name in **Shader Globals** isn't spelled exactly as in the
shader and in `settings.gd`. All three must match.

**Solution:** [solutions/step-20/](solutions/step-20/)

### Step 21: Quality presets and V-Sync

**Goal:** set the four switches together with a Low, Medium or High preset,
and let the player choose the V-Sync mode.

**Nodes and settings:**

1. Open `shell/options.tscn`. Add two **Button** children of `Menu` and drag
   them to just above `WaterFx`: `VSync` first, then `Quality`. The script
   sets their text. Save.
2. Change `shell/settings.gd` and `shell/options.gd` as in the code below.

**Code:** in `shell/settings.gd`, there are `PRESETS`, `VSYNC_MODES` and
`vsync`, `preset()` and `use_preset()`; loading, saving and `apply()` each
gain V-Sync:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## The player's options: volumes, fullscreen, V-Sync, text size, which
## effects are on, and the keys and controller buttons bound to each action. They are saved in
## user://settings.cfg and applied when the game starts. An autoload: every
## scene reaches it as Settings.

## Sent after apply() has put the options to work, for scenes that have
## something of their own to switch.
signal applied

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
	&"zap": "Zap",
	&"next_target": "Next target",
	&"pause": "Pause",
}
## The effects the player can switch off, in the order Options shows them,
## each with the name it has there.
const EFFECTS: Dictionary[StringName, String] = {
	&"water": "Water ripples",
	&"sway": "Swaying reeds",
	&"ripple": "Zap ripple",
	&"darkness": "Darkness",
}
## The quality presets, in the order Options steps through them: the effects
## each one has on. Any other mix of effects is called "Custom".
const PRESETS: Dictionary[String, Array] = {
	"Low": [],
	"Medium": [&"water", &"sway"],
	"High": [&"water", &"sway", &"ripple", &"darkness"],
}
## The V-Sync modes, by their names in Options.
const VSYNC_MODES: Dictionary[String, DisplayServer.VSyncMode] = {
	"Off": DisplayServer.VSYNC_DISABLED,
	"On": DisplayServer.VSYNC_ENABLED,
	"Adaptive": DisplayServer.VSYNC_ADAPTIVE,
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
## The V-Sync mode, by its name in VSYNC_MODES.
var vsync := "On"
## Whether each effect is on.
var effects: Dictionary[StringName, bool] = {
	&"water": true, &"sway": true, &"ripple": true, &"darkness": true,
}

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
	var saved_vsync: String = config.get_value("display", "vsync", vsync)
	if VSYNC_MODES.has(saved_vsync):
		vsync = saved_vsync
	for effect in EFFECTS:
		effects[effect] = config.get_value("effects", effect, effects[effect])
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
	config.set_value("display", "vsync", vsync)
	for effect in EFFECTS:
		config.set_value("effects", effect, effects[effect])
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


## Applies the options to the audio buses, the window, the menu theme and
## the shaders' global uniforms, then says so.
func apply() -> void:
	for bus in BUSES:
		var index := AudioServer.get_bus_index(bus)
		if index >= 0:
			AudioServer.set_bus_volume_linear(index, volumes[bus])
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != mode:
		DisplayServer.window_set_mode(mode)
	if DisplayServer.window_get_vsync_mode() != VSYNC_MODES[vsync]:
		DisplayServer.window_set_vsync_mode(VSYNC_MODES[vsync])
	_theme.default_font_size = LARGE_TEXT if large_text else NORMAL_TEXT
	# A global uniform has one value for every shader that declares it.
	RenderingServer.global_shader_parameter_set(&"fx_water", effects[&"water"])
	RenderingServer.global_shader_parameter_set(&"fx_sway", effects[&"sway"])
	applied.emit()


## The name of the preset the effects now match, or "Custom" if none does.
func preset() -> String:
	for preset_name in PRESETS:
		var matches := true
		for effect in EFFECTS:
			if effects[effect] != (effect in PRESETS[preset_name]):
				matches = false
		if matches:
			return preset_name
	return "Custom"


## Switches every effect on or off as a preset has it. apply() puts it to
## work.
func use_preset(preset_name: String) -> void:
	for effect in EFFECTS:
		effects[effect] = effect in PRESETS[preset_name]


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

In `shell/options.gd`, there are the two buttons, their handlers, and
`_show_graphics()`, which `open()` and every handler now call:

```gdscript
# SPDX-License-Identifier: MIT
class_name OptionsScreen
extends Control
## The options screen, opened over the title or the pause menu. Each change
## applies at once, and closing the screen saves them all. Controls opens the
## list of bindings.

signal closed

@onready var _menu: MenuButtons = $Panel/Scroll/Menu
@onready var _master: HSlider = $Panel/Scroll/Menu/Master
@onready var _music: HSlider = $Panel/Scroll/Menu/Music
@onready var _sfx: HSlider = $Panel/Scroll/Menu/Effects
@onready var _fullscreen: CheckButton = $Panel/Scroll/Menu/Fullscreen
@onready var _large_text: CheckButton = $Panel/Scroll/Menu/LargeText
@onready var _vsync: Button = $Panel/Scroll/Menu/VSync
@onready var _quality: Button = $Panel/Scroll/Menu/Quality
# The check button for each effect in Settings.EFFECTS.
@onready var _effect_buttons: Dictionary[StringName, CheckButton] = {
	&"water": $Panel/Scroll/Menu/WaterFx,
	&"sway": $Panel/Scroll/Menu/SwayFx,
	&"ripple": $Panel/Scroll/Menu/RippleFx,
	&"darkness": $Panel/Scroll/Menu/DarknessFx,
}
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
	_vsync.pressed.connect(_on_vsync_pressed)
	_quality.pressed.connect(_on_quality_pressed)
	for effect in _effect_buttons:
		_effect_buttons[effect].text = Settings.EFFECTS[effect]
		_effect_buttons[effect].toggled.connect(_on_effect_toggled.bind(effect))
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
	_show_graphics()
	show()
	_menu.focus_first()


## Saves the options and hides the screen.
func close() -> void:
	Settings.save_settings()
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


func _on_effect_toggled(on: bool, effect: StringName) -> void:
	Settings.effects[effect] = on
	Settings.apply()
	_show_graphics()


# Each press moves on to the next V-Sync mode, and round to the first.
func _on_vsync_pressed() -> void:
	var modes := Settings.VSYNC_MODES.keys()
	Settings.vsync = modes[(modes.find(Settings.vsync) + 1) % modes.size()]
	Settings.apply()
	_show_graphics()


# Each press moves on to the next preset. From Custom, the first press goes
# to the first preset.
func _on_quality_pressed() -> void:
	var presets := Settings.PRESETS.keys()
	Settings.use_preset(presets[(presets.find(Settings.preset()) + 1) % presets.size()])
	Settings.apply()
	_show_graphics()


# Writes the V-Sync mode and the preset on their buttons, and ticks the
# effects that are on.
func _show_graphics() -> void:
	_vsync.text = "V-Sync: " + Settings.vsync
	_quality.text = "Quality: " + Settings.preset()
	for effect in _effect_buttons:
		_effect_buttons[effect].set_pressed_no_signal(Settings.effects[effect])
```

**Why it works:** a preset is only a list of the effects it has on, so
`use_preset()` is one loop and `preset()` is the same loop backwards: it
looks for the preset whose list matches the switches, and says "Custom"
when the player has mixed their own. *V-Sync* makes the graphics card wait
for the monitor before showing each frame. **On** stops the picture
tearing and stops the game drawing more frames than the screen can show;
**Off** shows frames as fast as they are made, which tears but wastes no
time waiting; **Adaptive** waits only while the game keeps up with the
monitor. `DisplayServer.window_set_vsync_mode()` changes it at once, with
no restart.

**Screenshot:** ![The Options scene with Quality selected: at the end of the Scene dock's list under Menu, VSync and Quality are boxed, below Fullscreen and LargeText](../../docs/img/04/step-21.png)

**Checkpoint:** press **F5**, start a new game, pause and open
**Options**.

1. The new buttons read **V-Sync: On** and **Quality: High**. Press
   **Quality**: it reads **Low** and all four switches go off, and the
   garden behind the menu changes with them. Press again for **Medium**:
   the water and the reeds come back. Again for **High**.
2. Switch **Swaying reeds** off: the button reads **Quality: Custom**.
3. Press **V-Sync** three times: it reads **Adaptive**, **Off**, then
   **On** again.

![The Options screen scrolled down over the paused garden: Quality: Medium, Water ripples and Swaying reeds switched on, Zap ripple and Darkness (in focus) switched off, then Controls and Back](../../docs/img/04/step-21-game.png)

**If it goes wrong:** *the game stops when Options opens, with `Node not
found: "Panel/Scroll/Menu/Quality"`.* The button has another name, or it
isn't a child of `Menu`. The script looks for `VSync` and `Quality` by
those exact names.

**Solution:** [solutions/step-21/](solutions/step-21/)

### Step 22: What an effect costs

**Goal:** show the frame rate and the time one frame takes, and use them to
find out what each effect costs on your own computer.

**Nodes and settings:**

1. **The readout.** Choose **Scene > New Scene**, pick **CanvasLayer** as
   the root and rename it `Perf`. Set its **Layer** to 20 and its **Process
   > Mode** to **Always**. Add a **Label** child named `Text`: Anchor
   preset **Bottom Left**, **Theme** `assets/ui/ui_kit.tres`, **Size**
   (156, 28), **Position** (4, 150), and **Vertical Alignment** **Bottom**.
   Save it as `res://scenes/perf.tscn` and attach a script at
   `res://scripts/perf.gd`.
2. Open `garden.tscn` and drag `scenes/perf.tscn` onto `Garden`.
3. Open `shell/options.tscn`, duplicate `LargeText` once more, rename the
   copy `ShowFps`, set its **Text** to `Show FPS` and drag it to just above
   `Controls`. Save.
4. Change `shell/settings.gd` and `shell/options.gd` as in the code below.

**Code:** `scripts/perf.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Perf
extends CanvasLayer
## A readout of how fast the game is running: frames per second, the time
## one frame takes, and the graphics options in use. Options > Show FPS
## switches it on.

## How often the numbers change, in seconds: any faster is hard to read.
const EVERY := 0.5

var _frames := 0
var _since := 0.0

@onready var _text: Label = $Text


func _ready() -> void:
	Settings.applied.connect(_show_or_hide)
	_show_or_hide()


func _process(delta: float) -> void:
	_frames += 1
	_since += delta
	if _since < EVERY:
		return
	# The average over the last half second: frames a second, and the
	# thousandths of a second each one took.
	_text.text = "%d FPS  %.1f ms\n%s, V-Sync %s" % [
			roundi(_frames / _since), 1000.0 * _since / _frames, Settings.preset(), Settings.vsync]
	_frames = 0
	_since = 0.0


func _show_or_hide() -> void:
	visible = Settings.show_fps
	set_process(visible)
```

In `shell/settings.gd`, `show_fps` is new, and is loaded and saved with the
other display options:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## The player's options: volumes, fullscreen, V-Sync, text size, which
## effects are on, and the keys and controller buttons bound to each action. They are saved in
## user://settings.cfg and applied when the game starts. An autoload: every
## scene reaches it as Settings.

## Sent after apply() has put the options to work, for scenes that have
## something of their own to switch.
signal applied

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
	&"zap": "Zap",
	&"next_target": "Next target",
	&"pause": "Pause",
}
## The effects the player can switch off, in the order Options shows them,
## each with the name it has there.
const EFFECTS: Dictionary[StringName, String] = {
	&"water": "Water ripples",
	&"sway": "Swaying reeds",
	&"ripple": "Zap ripple",
	&"darkness": "Darkness",
}
## The quality presets, in the order Options steps through them: the effects
## each one has on. Any other mix of effects is called "Custom".
const PRESETS: Dictionary[String, Array] = {
	"Low": [],
	"Medium": [&"water", &"sway"],
	"High": [&"water", &"sway", &"ripple", &"darkness"],
}
## The V-Sync modes, by their names in Options.
const VSYNC_MODES: Dictionary[String, DisplayServer.VSyncMode] = {
	"Off": DisplayServer.VSYNC_DISABLED,
	"On": DisplayServer.VSYNC_ENABLED,
	"Adaptive": DisplayServer.VSYNC_ADAPTIVE,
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
## The V-Sync mode, by its name in VSYNC_MODES.
var vsync := "On"
## Whether the game shows its frame rate.
var show_fps := false
## Whether each effect is on.
var effects: Dictionary[StringName, bool] = {
	&"water": true, &"sway": true, &"ripple": true, &"darkness": true,
}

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
	show_fps = config.get_value("display", "show_fps", show_fps)
	var saved_vsync: String = config.get_value("display", "vsync", vsync)
	if VSYNC_MODES.has(saved_vsync):
		vsync = saved_vsync
	for effect in EFFECTS:
		effects[effect] = config.get_value("effects", effect, effects[effect])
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
	config.set_value("display", "vsync", vsync)
	config.set_value("display", "show_fps", show_fps)
	for effect in EFFECTS:
		config.set_value("effects", effect, effects[effect])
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


## Applies the options to the audio buses, the window, the menu theme and
## the shaders' global uniforms, then says so.
func apply() -> void:
	for bus in BUSES:
		var index := AudioServer.get_bus_index(bus)
		if index >= 0:
			AudioServer.set_bus_volume_linear(index, volumes[bus])
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != mode:
		DisplayServer.window_set_mode(mode)
	if DisplayServer.window_get_vsync_mode() != VSYNC_MODES[vsync]:
		DisplayServer.window_set_vsync_mode(VSYNC_MODES[vsync])
	_theme.default_font_size = LARGE_TEXT if large_text else NORMAL_TEXT
	# A global uniform has one value for every shader that declares it.
	RenderingServer.global_shader_parameter_set(&"fx_water", effects[&"water"])
	RenderingServer.global_shader_parameter_set(&"fx_sway", effects[&"sway"])
	applied.emit()


## The name of the preset the effects now match, or "Custom" if none does.
func preset() -> String:
	for preset_name in PRESETS:
		var matches := true
		for effect in EFFECTS:
			if effects[effect] != (effect in PRESETS[preset_name]):
				matches = false
		if matches:
			return preset_name
	return "Custom"


## Switches every effect on or off as a preset has it. apply() puts it to
## work.
func use_preset(preset_name: String) -> void:
	for effect in EFFECTS:
		effects[effect] = effect in PRESETS[preset_name]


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

In `shell/options.gd`, `_show_fps` and `_on_show_fps_toggled()` are new,
and `_show_graphics()` ticks the button:

```gdscript
# SPDX-License-Identifier: MIT
class_name OptionsScreen
extends Control
## The options screen, opened over the title or the pause menu. Each change
## applies at once, and closing the screen saves them all. Controls opens the
## list of bindings.

signal closed

@onready var _menu: MenuButtons = $Panel/Scroll/Menu
@onready var _master: HSlider = $Panel/Scroll/Menu/Master
@onready var _music: HSlider = $Panel/Scroll/Menu/Music
@onready var _sfx: HSlider = $Panel/Scroll/Menu/Effects
@onready var _fullscreen: CheckButton = $Panel/Scroll/Menu/Fullscreen
@onready var _large_text: CheckButton = $Panel/Scroll/Menu/LargeText
@onready var _show_fps: CheckButton = $Panel/Scroll/Menu/ShowFps
@onready var _vsync: Button = $Panel/Scroll/Menu/VSync
@onready var _quality: Button = $Panel/Scroll/Menu/Quality
# The check button for each effect in Settings.EFFECTS.
@onready var _effect_buttons: Dictionary[StringName, CheckButton] = {
	&"water": $Panel/Scroll/Menu/WaterFx,
	&"sway": $Panel/Scroll/Menu/SwayFx,
	&"ripple": $Panel/Scroll/Menu/RippleFx,
	&"darkness": $Panel/Scroll/Menu/DarknessFx,
}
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
	_show_fps.toggled.connect(_on_show_fps_toggled)
	_vsync.pressed.connect(_on_vsync_pressed)
	_quality.pressed.connect(_on_quality_pressed)
	for effect in _effect_buttons:
		_effect_buttons[effect].text = Settings.EFFECTS[effect]
		_effect_buttons[effect].toggled.connect(_on_effect_toggled.bind(effect))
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
	_show_graphics()
	show()
	_menu.focus_first()


## Saves the options and hides the screen.
func close() -> void:
	Settings.save_settings()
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


func _on_show_fps_toggled(on: bool) -> void:
	Settings.show_fps = on
	Settings.apply()


func _on_effect_toggled(on: bool, effect: StringName) -> void:
	Settings.effects[effect] = on
	Settings.apply()
	_show_graphics()


# Each press moves on to the next V-Sync mode, and round to the first.
func _on_vsync_pressed() -> void:
	var modes := Settings.VSYNC_MODES.keys()
	Settings.vsync = modes[(modes.find(Settings.vsync) + 1) % modes.size()]
	Settings.apply()
	_show_graphics()


# Each press moves on to the next preset. From Custom, the first press goes
# to the first preset.
func _on_quality_pressed() -> void:
	var presets := Settings.PRESETS.keys()
	Settings.use_preset(presets[(presets.find(Settings.preset()) + 1) % presets.size()])
	Settings.apply()
	_show_graphics()


# Writes the V-Sync mode and the preset on their buttons, and ticks Show
# FPS and the effects that are on.
func _show_graphics() -> void:
	_show_fps.set_pressed_no_signal(Settings.show_fps)
	_vsync.text = "V-Sync: " + Settings.vsync
	_quality.text = "Quality: " + Settings.preset()
	for effect in _effect_buttons:
		_effect_buttons[effect].set_pressed_no_signal(Settings.effects[effect])
```

**Why it works:** frames per second is the number people quote, but *frame
time* is the one to reason with: it is a cost you can add up. At 60 frames
a second the game has 16.7 ms for each frame; an effect that takes 2 ms
uses an eighth of that, whatever the frame rate was before. The readout
counts frames over half a second and divides, which gives a steady number.
With V-Sync on, the game never runs faster than the monitor, so every
setting reads the same 60: to see what the effects cost, V-Sync must be
off. The two effects that read the screen ask the most of the
graphics card: each needs a copy of the whole picture and then runs its
shader on every pixel of it, and this window has 1280 × 720 of them. How
much time that takes depends entirely on the card.

**Screenshot:** ![The perf scene with Perf selected and boxed in the Scene dock: the Inspector shows Layer 20, and Process > Mode, Always, is boxed; the Text label reads 0 FPS 0.0 ms in the 2D view](../../docs/img/04/step-22.png)

**Checkpoint:** press **F5**, start a new game, pause, open **Options** and
tick **Show FPS**. Set **V-Sync** to **Off**.

1. The readout at the bottom left shows a frame rate, most likely well
   above your monitor's, the frame time in milliseconds, and
   `High, V-Sync Off`.
2. Press **Quality** to step through **Low**, **Medium** and **High**, and
   wait a second each time for the numbers to settle. Write them down.
3. On **High**, switch each effect off by itself, note the frame time, and
   switch it on again.
4. Set **V-Sync** back to **On**: every setting now reads your monitor's
   rate.

The course's test laptop, which has a fast dedicated graphics card,
measured this in the 1280 × 720 window with V-Sync off:

| Setting | Frames a second | Frame time |
| --- | --- | --- |
| Low | 825 | 1.21 ms |
| Medium | 824 | 1.21 ms |
| High | 821 | 1.22 ms |
| High with Water ripples off | 821 | 1.22 ms |
| High with Swaying reeds off | 822 | 1.22 ms |
| High with Darkness off | 825 | 1.21 ms |

On that machine all four effects together cost about a hundredth of a
millisecond, too little to matter: a small 2D game on a fast card spends
its frame on other things. That is a result too. Measure before you cut
an effect, and measure on the slowest computer you want the game to run
on, because that is where the switches earn their place. Your own numbers
go in a table like this one.

![The garden at night with the readout at the bottom left: 821 FPS 1.2 ms, and under it High, V-Sync Off](../../docs/img/04/step-22-game.png)

**If it goes wrong:** *the readout always shows your monitor's rate, such
as 60 FPS, whatever you switch.* V-Sync is on, or the graphics card's own
control panel forces it on for every program.

**Solution:** [solutions/step-22/](solutions/step-22/)

## Wrap-up

### Step 23: How the art and sounds were made, and export

**Goal:** see how the lesson's art and sounds are rebuilt from their
sources, then build the game as a Windows program, `Shader Studio.exe`, that
runs without the Godot editor.

**Nodes and settings:** the first half is optional and changes nothing in
your project. It runs in the course folder, the one that holds the course's
`tools/` folder and this lesson's `source/` folder. The public copy of the
course has neither, because the art and sounds aren't released for reuse.
If your copy has no `source/` folder, read the table and go on to item 1.

The sources, in `source/` beside this README:

| File | What it is | What it makes |
| --- | --- | --- |
| `art/bearer.lua` | A Lua script that Aseprite runs | The lantern-bearer's five layers, body, robe, hair, hat and lantern, on three pages of animations |
| `art/spirits.lua` | The same | The wisp, the mask and the ghost, each with empty space round it for the outline, and the effect strips |
| `art/garden_tiles.lua` | The same | The ground and hedge tiles and the water tile, which repeats at its edges |
| `art/props.lua` | The same | The reeds, the stone lantern, the offering box, the bell post and the gate, and the shadows |
| `art/hud.lua`, `art/title_logo.lua` | The same | The HUD icons, the meter's frame and fill, and the title |
| `art/course_ui.lua` | The same | Copies the course's font, menu kit and button prompts into `assets/ui/` |
| `audio/*.bfxr` | Bfxr sound settings, as bfxr.net saves them | The eleven sound effects |
| `audio/music_garden.ceol` | A Boscaceoil Blue song | The garden music |

Each art script draws its sheets pixel by pixel, with the course's drawing
helpers (`shared/lua/`) and only the colours in `shared/palette.gpl`. Two
things in them were drawn *for* the shaders: every spirit has a margin of
empty pixels, where step 11's outline is drawn, and the reeds stand on the
bottom edge of their cell, the edge step 15's shader holds still. The noise
and the glow are not drawn at all: you made them in the Inspector.

To run the builds you need Git Bash, Aseprite (1.2.15 or later), the Godot
4.7.2 console build (`Godot_v4.7.2-stable_win64_console.exe`), Node.js with
the Bfxr2 library, and Boscaceoil Blue 3.1.2. Copy
`tools/local.env.example` to `tools/local.env` and put the path to each one
in it; the course's own `README.md` lists them. Then, in Git Bash in the
course folder:

- `bash tools/build_art.sh projects/04-shader-studio` prints one line per
  script, such as `== art: projects/04-shader-studio/source/art/bearer.lua`,
  then `art ok (28 sheets)`, `make_resources: wrote 10 resource(s)` and
  `starter built (80 files)`, and ends with `manifest updated (81 files)`.
- `bash tools/build_audio.sh projects/04-shader-studio` prints a `rendered`
  line for each of the eleven sounds, each with `peak -6.0 dBFS`, then
  `exported` for `music_garden.wav` with `8 bars, 1008000 frames, 0 clipped`.
- `git status projects/04-shader-studio` then lists no file in `assets/` or
  `starter/`: both builds wrote them all again, and nothing changed.

To change a picture or a sound, change its source, never the file in
`assets/`, run the build again, and copy the files that changed from
`starter/assets/` into your project.

Now the export, in your own project:

1. **Export templates.** If you installed them for game 01, Godot still has
   them. If not, choose **Editor > Manage Export Templates**; if the bottom
   of the window says "Offline mode, some functionality is not available.",
   click **Go Online**. Under **Available Templates**, open **Desktop >
   Windows**, tick **Windows x86_64**, then click **Install Selected
   Templates**. When the download ends, **Windows x86_64** moves down to
   **Installed Templates**. Click **Close**.

   ![The Export Template Manager: version 4.7.2.stable on the left; under Installed Templates, Windows x86_64 is boxed, with ICU Data below it under Common](../../docs/img/04/step-23-templates.png)
2. **A folder for the build.** In the **FileSystem** dock, right-click
   `res://`, choose **Create New > Folder...** and name it `build`.
3. **The Windows preset.** Choose **Project > Export**, click **Add...** and
   pick **Windows Desktop**. Then set:

   | Where | Setting | Value |
   | --- | --- | --- |
   | Above the tabs | **Export Path** | `build/Shader Studio.exe` |
   | **Options** tab | **Binary Format > Embed PCK** | On |
   | **Resources** tab | **Filters to exclude files/folders from project** | `tests/*` |

   **Embed PCK** puts the game's files inside the `.exe`, so the whole game
   is one file you can copy anywhere. The filter keeps out the tests you
   add in step 24. Godot saves the preset in `export_presets.cfg`, beside
   `project.godot`.

   ![The Export dialog's Resources tab for the Windows Desktop preset: Export Mode reads "Export all resources in the project", and the box under "Filters to exclude files/folders from project", boxed, reads tests/*](../../docs/img/04/step-23-resources.png)
4. **Export.** Click **Export Project...** at the bottom of the dialog. The
   file dialog opens in `build` with the name `Shader Studio.exe`. Untick
   **Export With Debug** and click **Save**. Godot packs the game in a few
   seconds.

**Code:** none. The builds are the course's scripts, and the export is all
settings.

**Why it works:** `tools/build_art.sh` runs each script in `source/art/`
with Aseprite's `-b` (batch) option, which draws and saves without opening
a window, and `tools/build_audio.sh` renders each sound and the song the
same way; the scripts make the same files every time. An export template
is Godot's engine built without the editor. Exporting copies the Windows
template and packs every resource the game uses beside it, and **Embed
PCK** puts that pack inside the `.exe`. Shaders are resources like any
other: the `.gdshader` and `.gdshaderinc` files, the noise textures and the
`.tres` files in `data/` all travel with the game, and the two global
uniforms travel in the project's settings. The exported game keeps its
options and saves in `user://`, which is
`%APPDATA%\Godot\app_userdata\Shader Studio`, the same folder as when you
press F5.

**Screenshot:** ![The Export dialog with the Windows Desktop preset: Export Path, boxed, reads build/Shader Studio.exe; on the Options tab, Binary Format > Embed PCK, boxed, is On; the buttons Export All..., Export Project..., Export PCK/ZIP... and Close are along the bottom](../../docs/img/04/step-23.png)

**Checkpoint:** in Windows Explorer, open your project's folder, then
`build`.

- `Shader Studio.exe` is there, a little over 100 MB, and nothing else.
- Double-click it. The title opens in its own 1280 × 720 window, with the
  music, and the Godot editor isn't needed.
- Put the keyboard and mouse aside and play with only a controller: press
  **A** on **New Game** and on a slot, and hunt with the stick, **X** to
  zap and the right shoulder button to change target.
- Press **Start**, open **Options** and step **Quality** down to **Low**:
  the effects switch off in the exported game as they did in the editor.

**If it goes wrong:** *the Export dialog says "Export templates for this
platform are missing", and **Export Project...** is greyed out.* The Windows
templates aren't installed for this Godot version. Close the dialog and do
item 1 again; make sure **Windows x86_64** shows under **Installed
Templates**.

**Solution:** [solutions/step-23/](solutions/step-23/)

### Step 24: Run the tests

**Goal:** copy the lesson's tests into your project and run them all on one
screen: every test should read PASS.

**Nodes and settings:**

1. In Windows Explorer, open this lesson's `starter` folder and copy its
   `tests` folder into your project folder, next to `project.godot`.
2. Switch back to Godot. The FileSystem dock now shows `tests` with seven
   files: `run_tests.gd`, `run_tests.tscn`, `run_tests_screen.gd`, and the
   tests themselves, `test_part1.gd` to `test_part3.gd` and
   `test_wrapup.gd`.
3. Double-click `tests/run_tests.tscn` to open it. It is ready-made, the
   same screen as game 01's: a **Label** for the totals, a
   **RichTextLabel** for the results and a **Label** with the keys.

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
	var arguments := PackedStringArray([
		"--headless",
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
step that makes it pass. It loads part of the game, presses actions or
waits, and returns `""` for a pass or a message saying what it expected.
The tests run with no window, where no shader is ever compiled or drawn,
so they can't see what an effect looks like. They check the other half of
the lesson instead: that the game's own code sets each uniform. A zap must
leave the spirit's `flash` at 1 and falling, a defeat must run `dissolve`
from 0 to 1, the darkness's `light_at` must follow the lantern-bearer, and
each switch in Options must reach its effect. The screen starts a second,
headless copy of Godot to run them, as in game 01, and reads its report as
it grows.

**Screenshot:** ![The test screen open in the editor: run_tests.tscn is boxed in the FileSystem dock, in the tests folder; the Scene dock shows RunTests, Background, Column, Summary, Results and Hint; the 2D view shows "Running the tests..." at the top and the keys along the bottom](../../docs/img/04/step-24.png)

**Checkpoint:** with `run_tests.tscn` open, press **F6** (Run Current
Scene).

- The top line counts the seconds, and PASS lines appear one after another
  for most of a minute.
- At the end the top line reads **107 passed, 0 failed, 0 pending**, and
  every line is a green PASS.
- Press **Up** and **Down**, or the D-pad or the stick, to scroll the list.
  Press **Escape**, or **B** on a controller, to close the window.

![The test screen after the run: "107 passed, 0 failed, 0 pending" at the top, then a list of green PASS lines, a scroll bar on the right, and the keys along the bottom](../../docs/img/04/step-24-game.png)

**If it goes wrong:** *a red line reads `FAIL test_s08_...` or another
step's number.* The number after `test_s` is the step to look at again, and
the message says what the test expected. Compare your project with that
step's solution folder.

**Solution:** [solutions/step-24/](solutions/step-24/)

## What you built

- **Part 1:** a game that starts, pauses and saves, on the course shell: a
  garden painted on three tile layers, a lantern-bearer built from five
  animated layers, and a save that holds the spirits collected, the light
  left and the times.
- **Part 2:** eleven shader files. A flash, an outline and a dissolve on
  one material, split into includes and given per-sprite values with
  instance uniforms; water that scrolls and bends with noise; reeds that
  sway in `vertex()`; an additive glow and a meter on a Control; and two
  effects that read the screen, the darkness and the ripple. Every one of
  them is driven by a uniform your GDScript sets, and the hunt reuses them
  all.
- **Part 3:** a switch for each costly effect, by a global uniform or by
  hiding a node; quality presets; V-Sync; and a readout that shows what
  each effect costs.
- **Wrap-up:** how the art and sounds are made, a Windows `.exe`, and tests
  that check every step.

## Exercises

Try these in your own project. Run the tests after each one: most should
still pass, and a failing one will tell you what your change touched.

1. **A fourth kind of spirit.** Duplicate `data/mask.tres` as
   `data/fast_mask.tres`, give it a **Speed** of 50 and **Zaps** of 1, and
   put it in `HUNT` in place of one mask. To tell it apart, give
   `spirit.gdshader` a `tint` instance uniform that multiplies `COLOR.rgb`,
   and set it from a new `tint` property of SpiritKind.
2. **Heat haze over a stone lantern.** A third screen-reading ColorRect,
   32 by 24 pixels, placed above a stone lantern: move each pixel's lookup
   sideways by a pixel with `sin(TIME * 6.0 + UV.y * 20.0)`. Remember what
   a second screen-reading shader needs.
3. **A high-contrast outline option.** Add a switch to Options that sets
   the spirit material's `outline_color` to white. It is
   an ordinary uniform, so one `set_shader_parameter` changes every spirit.
4. **A pixelate transition.** Write a shader that reads the screen and
   snaps `SCREEN_UV` to a grid whose cells grow with a `progress` uniform:
   `floor(SCREEN_UV * cells) / cells`. Use it in place of the wipe when the
   hunt is won.
