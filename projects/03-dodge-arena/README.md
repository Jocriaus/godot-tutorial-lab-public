# 03 Dodge Arena

**Tested with:** Godot 4.7.2 stable, Compatibility renderer, Windows 10.

You build a top-down arena fight on one screen. Turrets rise from the floor
in waves and fire at your fighter. You dodge their shots with a short dash,
or swing a bat to knock a shot back at the turret that fired it. Clear eight
waves to win. It plays the same on a keyboard and on a controller, and its
menus also take the mouse.

**You will learn:** collision shapes, Area2D, collision layers and masks,
hitboxes and hurtboxes, RayCast2D and ShapeCast2D, one-way collision in any
direction (new in Godot 4.7), and how to find a wrong layer or mask from what
the game does. Part 3 adds controller rumble and pauses the game when the
controller disconnects.

**Before you start:** the getting-started page, and games 01 and 02. This
lesson starts from the menus you built in game 01.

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
   - **Project Name:** `Dodge Arena`. Godot names the project's folder after
     it: `dodge-arena`.
   - **Project Path:** where that folder goes. Click **Browse**, pick a
     folder of your own, such as **Documents**, and leave **Create Folder**
     on.
   - **Renderer:** Compatibility

   Leave **Edit Now** ticked and click **Create**.

   ![The Create New Project dialog: Project Name reads Dodge Arena; Project Path ends in dodge-arena, with Create Folder on and a green tick; Compatibility is chosen under Renderer. All three are boxed](../../docs/img/03/step-01-create.png)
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
   Double-click the new `Node2D` and rename it `Arena`.
5. Press **Ctrl+S** and save the scene as `res://scenes/arena.tscn`.
6. Right-click `Arena` and choose **Attach Script**. Set **Template** to
   **Object: Empty** and **Path** to `res://scripts/arena.gd`, then click
   **Create**.

**Code:** replace everything in `scripts/arena.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The game scene. For now it only says that the game started.


func _ready() -> void:
	print("Dodge Arena ready")
```

**Why it works:** the game draws at 320×180 and is scaled up into the
1280×720 window in whole steps, so every game pixel becomes a sharp 4×4
square. A fighter moving at 80 pixels a second is often *between* two pixels;
without the snap settings Godot would draw them there, and the edges of the
sprite would shimmer as they move. Snapping draws every sprite on a whole
pixel while its real position stays exact.

**Screenshot:** ![Project Settings on the General tab with Advanced Settings on, showing Rendering > 2D: under Snap, Snap 2D Transforms to Pixel and Snap 2D Vertices to Pixel are both On and boxed](../../docs/img/03/step-01.png)

A circular arrow next to a setting means it has been changed; click the
arrow to put the default back.

**Checkpoint:** press **F5**. The first time, Godot asks which scene to run:
click **Select Current**. A 1280×720 window opens, empty and grey, because
the scene has nothing to show yet. The **Output** panel at the bottom of the
editor shows `Dodge Arena ready`. Close the window.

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
3. Click `assets/audio/music_arena.wav`. In the **Import** dock (the tab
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
   Drag `assets/audio/music_arena.wav` from the FileSystem dock onto
   **Stream** in the Inspector. Press **Ctrl+S**.

**Code:** none in this step. Read `shell/saves.gd` once: it is game 01's save
code with the game taken out, and step 7 builds on it.

**Why it works:** an autoload is a script or scene that Godot starts before
any other scene and keeps running between scenes, so every scene can reach
it by its name, such as `Settings` or `Saves`. The shell's menus use the
four of them, so they work as soon as the autoloads are registered. The
`.tres` files in `assets/art` are ready-made SpriteFrames, the animation
sets an AnimatedSprite2D plays: one for each layer of the fighter, one for
each colour of turret, one for the effects and one for the shots.

**Screenshot:** ![Project Settings on the Globals tab, Autoload section: Settings, Prompts, Toast and Saves are listed in that order with their paths under res://shell and Enable ticked; the list is boxed](../../docs/img/03/step-02.png)

**Checkpoint:**

1. Open `shell/title.tscn` and press **F6** (Run Current Scene). The title
   screen shows the Dodge Arena logo and the arena music plays. Press
   **Down** and **Up**: the focus moves between the buttons.
2. Choose **Options**, then **Controls**. The list is empty: you make this
   game's actions in the next step. Press **Escape** twice, then choose
   **Quit**.

![The title screen on a dark blue background: the Dodge Arena logo in red and gold over New Game (in focus), Continue (greyed out), Options and Quit](../../docs/img/03/step-02-game.png)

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
   | `dodge` | Space | A, the bottom face button (Joypad Button 0) |
   | `swing` | J | X, the left face button (Joypad Button 2) |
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
	&"dodge": "Dodge",
	&"swing": "Swing",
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
	&"dodge": "Dodge",
	&"swing": "Swing",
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

**Screenshot:** ![Project Settings on the Input Map tab: the seven actions move_left to pause, each with its keys and controller inputs listed under it; the four move actions show Deadzone 0.25, and each action's row is boxed](../../docs/img/03/step-03.png)

**Checkpoint:** open `shell/title.tscn` and press **F6**. Choose **Options >
Controls**. The list shows Move left, Move right, Move up, Move down, Dodge,
Swing and Pause, each with its keys and controller button. Choose Swing's
key, press **K**: it now reads `K`. Choose **Reset to defaults**: it reads
`J` again. Close the window.

![The Controls screen: a row each for Move left, Move right, Move up, Move down, Dodge, Swing and Pause; the Keyboard column reads A, Left down to Space, J and Escape, and the Controller column D-pad left down to A, X and Start](../../docs/img/03/step-03-game.png)

**If it goes wrong:** *a row in Controls shows `-` for both its key and its
button, and the Output panel says the InputMap action doesn't exist.* That
action is in `REMAPPABLE` but spelled differently in the Input Map. Compare
the two spellings letter by letter.

**Solution:** [solutions/step-03/](solutions/step-03/)

### Step 4: The arena

**Goal:** paint the arena on two tile layers, make its walls solid, stand two
pillars in it, and see every collision shape the game now has.

**Nodes and settings:**

1. **The pillar scene.** Choose **Scene > New Scene**, click **Other Node**,
   pick **StaticBody2D** and rename it `Pillar`. Give it three children:
   - a **Sprite2D** named `Shadow`: **Texture** `assets/art/arena_shadows.png`,
     **Region > Enabled** on and **Rect** (64, 0, 32, 16).
   - a **Sprite2D** named `Sprite`: **Texture**
     `assets/art/arena_props_day.png`, **Offset** (0, −16), **Region >
     Enabled** on and **Rect** (144, 96, 48, 48).
   - a **CollisionShape2D** named `Shape`: **Shape** a new
     **CircleShape2D** with **Radius** 7, and **Position** (0, −5).

   Save it as `res://scenes/pillar.tscn`. The scene's origin, where the two
   red and green lines cross, is the pillar's foot: the offset lifts the
   picture so the foot stands on it.

   ![The pillar scene: Pillar, Shadow, Sprite (boxed) and Shape in the Scene dock; the 2D view shows the stone pillar standing on its shadow with the collision circle round its foot; the Inspector's Offset (0, -16) and Region Rect (144, 96, 48, 48) are boxed](../../docs/img/03/step-04-pillar.png)
2. **The field.** Open `arena.tscn`. Add a **Node2D** child of `Arena` named
   `Field` and set its **Position** to (0, 20). Everything in the arena goes
   under `Field`; the 20 pixels above it are for the HUD in step 12.
3. **The TileSet.** Add a **TileMapLayer** child of `Field` named `Floor`.
   In the Inspector, click **Tile Set** and choose **New TileSet**, then
   click the new TileSet: the **TileSet** panel opens at the bottom. Drag
   `assets/art/arena_ground_day.png` from the FileSystem dock into the
   panel's list of tile sources. Godot offers to create the tiles in the
   picture; click **Yes**. Do the same with `arena_walls_day.png`. Then
   click the arrow next to **Tile Set** in the Inspector, choose **Save
   As...** and save it as `res://scenes/arena_tiles.tres`.
4. **Solid tiles.** Click the Tile Set in the Inspector to show the
   TileSet's own settings, open **Physics Layers** and click **Add
   Element**. In the TileSet panel, select `arena_walls_day`, click
   **Paint**, open **Select a property editor** and choose **Physics Layer
   0**. The square under it is the shape each click paints: the whole tile.
   Click every tile in the walls sheet, all twenty: each turns blue. Leave
   `arena_ground_day` alone: nothing on the floor is solid.

   ![The TileSet panel's Paint tool on arena_walls_day with Physics Layer 0 chosen (boxed): the square shape is shown on the left, and every tile of the walls sheet is tinted blue](../../docs/img/03/step-04-physics.png)
5. **Walls and Actors.** Add a second **TileMapLayer** child of `Field`
   named `Walls`, and drag `scenes/arena_tiles.tres` from the FileSystem
   dock onto its **Tile Set**. Then add a **Node2D** child of `Field` named
   `Actors` and switch on its **Ordering > Y Sort Enabled**. `Field`'s
   children are now `Floor`, `Walls` and `Actors`, in that order.
6. **Paint the arena.** Select `Floor`: the **TileMap** panel opens at the
   bottom, with the tile sources on the left and the tools along its top
   (**Paint**, **Line**, **Rect** and **Bucket**, boxed below; hold the
   mouse over an icon to see its name). Click a tile in the atlas, then
   click or drag in the 2D view. Right-click erases.

   ![The TileMap panel with Walls selected (boxed in the Scene dock) and arena_walls_day shown in the atlas; the Paint, Line, Rect and Bucket tools are boxed](../../docs/img/03/step-04-paint.png)

   Paint this map. The numbers count cells; each cell is 16 pixels.

   ![The whole arena with a cell grid, every column numbered 0 to 19 and every row 0 to 9: stone walls all round, the north wall's face along row 1 with two banners and a barred arch, pale paving on rows 2 and 3 and down columns 1 to 3 and 16 to 18, and the sand pit in the middle from column 4 to 15 and row 4 to 8, with six round hatches and two pillars](../../docs/img/03/step-04-game-map.png)

   Each tile is named here by its place in its sheet, as (column, row),
   counting from 0 at the top left.

   | Layer | Tile in the sheet | Cells (column, row) |
   | --- | --- | --- |
   | Floor | paving (0, 1) | **Rect** from (1, 2) to (18, 8) |
   | Floor | sand (1, 0) | **Rect** from (4, 4) to (15, 8) |
   | Floor | sand with stones (3, 0) | (12, 5), (9, 6), (6, 7) |
   | Floor | sand, shadow along the top (4, 0) | **Line** along row 4, columns 5 to 15 |
   | Floor | sand, shadow on the left (5, 0) | **Line** down column 4, rows 5 to 8 |
   | Floor | sand, shadow on both (6, 0) | (4, 4) |
   | Floor | paving, shadow along the top (2, 1) | **Line** along row 2, columns 2 to 18 |
   | Floor | paving, shadow on the left (3, 1) | **Line** down column 1, rows 3 to 8 |
   | Floor | paving, shadow on both (4, 1) | (1, 2) |
   | Floor | ledge with a stone face along the bottom (0, 2) | **Line** along row 3, columns 4 to 15 |
   | Floor | the two inner corners (5, 2) and (6, 2) | (3, 3) and (16, 3) |
   | Floor | ledge, edge on the right (1, 2) | **Line** down column 3, rows 4 to 7 |
   | Floor | ledge, edge on the left (2, 2) | **Line** down column 16, rows 4 to 7 |
   | Floor | stairs down to the east (0, 3) and to the west (1, 3) | (3, 8) and (16, 8) |
   | Floor | hatch on shaded paving (6, 1) | (6, 2), (13, 2) |
   | Floor | hatch on paving (5, 1) | (2, 6), (17, 6) |
   | Floor | hatch on sand (7, 0) | (5, 8), (14, 8) |
   | Walls | cap, edge along the bottom (1, 2) | **Line** along row 0, columns 1 to 18 |
   | Walls | cap, edge along the top (1, 0) | **Line** along row 9, columns 1 to 18 |
   | Walls | cap, edge on the right (2, 1) | **Line** down column 0, rows 1 to 8 |
   | Walls | cap, edge on the left (0, 1) | **Line** down column 19, rows 1 to 8 |
   | Walls | the four inner corners (3, 0), (4, 0), (3, 1), (4, 1) | (0, 0), (19, 0), (0, 9), (19, 9) |
   | Walls | wall face (1, 3) | **Line** along row 1, columns 1 to 18 |
   | Walls | the two banners (5, 0) and (5, 1) | (4, 1) and (15, 1) |
   | Walls | the arch's two halves (3, 3) and (4, 3) | (9, 1) and (10, 1) |

   Paint in the table's order: later rows go over earlier ones. The six
   hatches are where turrets will rise in step 19.
7. **The pillars.** Drag `scenes/pillar.tscn` onto `Actors` and name the
   new node `PillarLeft`, with **Position** (120, 104). Press **Ctrl+D** to
   duplicate it, name the copy `PillarRight` and set its **Position** to
   (200, 104). Save.
8. **See the shapes.** In the editor's menu, switch on **Debug > Visible
   Collision Shapes**. From now on a running game draws every collision
   shape over the picture. Leave it on for this lesson.

**Code:** none in this step.

**Why it works:** a TileMapLayer draws a grid of tiles from a TileSet, and
the TileSet's physics layer gives each painted wall tile a collision
polygon, here a square the size of the tile. The terraces round the pit are
only paint for now: step 9 gives their edges collision. Godot has eight kinds
of 2D shape. These do almost every job, and choosing one is choosing how
exact and how fast a collision is:

| Shape | Use it for | In this game |
| --- | --- | --- |
| Rectangle | boxes and anything tile-sized; fast and exact | crates, the swing's reach, ledges and gates |
| Circle | round things and anything that turns; the fastest | pillars, shots, turrets |
| Capsule | characters: its round ends slide past corners | the fighter's feet |
| Segment | a thin line with no inside | none: a thin rectangle does the same here |
| Polygon (convex or concave) | any other outline; keep it convex | the wall tiles |

The other two are for special cases: WorldBoundary is an endless line, such
as a floor nothing can fall through, and SeparationRay is a ray that pushes
its body away, for feet that ride up slopes.

**Screenshot:** ![The TileSet panel at the bottom of the editor: the tile sources list (boxed) holds arena_ground_day and arena_walls_day, the ground sheet is shown with its tiles outlined, and the Inspector's Tile Set (boxed) is the arena TileSet](../../docs/img/03/step-04.png)

**Checkpoint:** press **F5**. The arena fills the window under an empty grey
strip. With **Visible Collision Shapes** on, the walls are tinted blue and
each pillar has a blue circle round its foot. The paving, the sand and
the hatches have no tint: nothing there is solid.

![The arena running with collision shapes shown: the stone walls all round and the north wall's face are tinted blue, each pillar has a blue circle at its foot, and the floor has no tint](../../docs/img/03/step-04-game.png)

**If it goes wrong:**

- *A wall tile has no blue tint in the running game.* Its tile has no
  collision. Open the TileSet panel, select `arena_walls_day`, click
  **Paint** and choose **Physics Layer 0**: every tile must be blue. Click
  any that aren't.
- *The arena starts at the very top of the window and its bottom row is cut
  off or missing.* `Field`'s **Position** isn't (0, 20), or a layer was
  added under `Arena` instead of `Field`.

**Solution:** [solutions/step-04/](solutions/step-04/)

### Step 5: The fighter

**Goal:** build the fighter from five animated layers, walk them round the
arena in eight directions, and have walls and pillars stop them.

**Nodes and settings:**

1. **The fighter scene.** Choose **Scene > New Scene**, click **Other
   Node**, pick **CharacterBody2D** and rename it `Fighter`. In the
   Inspector, set **Motion Mode** to **Floating**.
2. **Shadow.** Add a **Sprite2D** child named `Shadow`: **Texture**
   `assets/art/arena_shadows.png`, **Region > Enabled** on, **Rect**
   (32, 0, 32, 16), and **Position** (0, −1).
3. **The first layer.** Add an **AnimatedSprite2D** child named `Body`.
   Drag `assets/art/char_fighter_0bas_body_v01.tres` from the FileSystem
   dock onto **Sprite Frames**. Set **Animation** to `idle_down` and
   **Offset** to (0, −12). The body's feet now stand on the scene's origin.
4. **The other four layers.** Select `Body` and press **Ctrl+D** four
   times. Rename the copies and drag each one's file onto its **Sprite
   Frames**. Their order in the Scene dock is the order they are drawn in,
   so keep it as in this table:

   | Node | Sprite Frames |
   | --- | --- |
   | `Body` | `char_fighter_0bas_body_v01.tres` |
   | `Outfit` | `char_fighter_1out_gear_v01.tres` |
   | `Hair` | `char_fighter_4har_tail_v01.tres` |
   | `Band` | `char_fighter_5hat_band_v01.tres` |
   | `Bat` | `char_fighter_6tla_wbat_v01.tres` |

   ![The fighter scene with Body selected (boxed in the Scene dock): the 2D view shows the fighter standing on the origin, and the Inspector's Sprite Frames, the body's SpriteFrames file, and Offset (0, -12) are boxed](../../docs/img/03/step-05-layer.png)
5. **The feet.** Add a **CollisionShape2D** child named `Shape`: **Shape** a
   new **CapsuleShape2D** with **Radius** 3 and **Height** 10. Set
   **Transform > Rotation** to 90 and **Position** to (0, −3). The capsule
   lies on its side across the fighter's feet, 10 pixels wide and 6 high.
6. Save the scene as `res://scenes/fighter.tscn`, then attach a script to
   `Fighter` at `res://scripts/fighter.gd`.
7. **Into the arena.** Open `arena.tscn`. Drag `scenes/fighter.tscn` onto
   `Actors` and set the new `Fighter`'s **Position** to (160, 120). Save.

**Code:** replace everything in `scripts/fighter.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Fighter
extends CharacterBody2D
## The fighter. The move actions walk them in eight directions, and they
## face the way they last moved.

## Walking speed, in pixels per second.
const SPEED := 80.0

## The way the fighter faces: "down", "up", "left" or "right".
var facing := "down"

@onready var _layers: Array[AnimatedSprite2D] = [$Body, $Outfit, $Hair, $Band, $Bat]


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
the fighter's head can overlap a wall behind them; and because `Actors`
sorts its children by Y, whoever stands lower on the screen is drawn in
front. A pillar's position is its foot, so the fighter goes behind its top
and in front of its base.

**Screenshot:** ![The fighter scene with Fighter selected: the Scene dock lists Shadow, Body, Outfit, Hair, Band, Bat and Shape, each boxed; the 2D view shows the fighter with the capsule across their feet; Motion Mode Floating is boxed in the Inspector](../../docs/img/03/step-05.png)

**Checkpoint:** press **F5**. The fighter stands in the pit, facing you.

1. Hold **D** (or **Right**, or push the left stick): the fighter walks
   right and faces that way. Try all four directions, then two keys at
   once: they walk diagonally at the same speed.
2. Walk into the south wall and into a pillar: the fighter stops, and
   slides along the wall if you hold a diagonal.
3. Walk up behind a pillar: its top hides the fighter's body. Walk in front
   of it: the fighter covers its base.
4. Walk up the paving and off its edges: nothing stops you yet. Step 9
   makes the edges ledges.

![The fighter walking right behind the left pillar: the pillar's shaft hides the front half of their body](../../docs/img/03/step-05-game.png)

**If it goes wrong:**

- *The game stops with `Node not found: "Band"` (or another layer).* A
  layer's name in the Scene dock isn't the one the script looks for. The
  five names are `Body`, `Outfit`, `Hair`, `Band` and `Bat`.
- *The fighter's feet hang in the air above the shadow.* A layer's
  **Offset** isn't (0, −12). Set it on all five.

**Solution:** [solutions/step-05/](solutions/step-05/)

### Step 6: Title and pause around the arena

**Goal:** start the game from the shell's title screen, play the arena's
music, and pause with the shell's pause menu.

**Nodes and settings:**

1. **From the title.** Open `shell/title.tscn`. Select `Title` and set
   **Game Scene** in the Inspector to `res://scenes/arena.tscn`. Save.
2. **The main scene.** Open **Project > Project Settings**. Set
   **Application > Run > Main Scene** (`main_scene`) to
   `res://shell/title.tscn`.
3. **Music and pause in the arena.** Open `arena.tscn`. Add an
   **AudioStreamPlayer** child of `Arena` named `Music`: **Stream**
   `music_arena.wav`, **Autoplay** on, **Bus** `Music`. Drag
   `shell/pause_menu.tscn` onto `Arena`; it is named `PauseMenu`. Click the
   eye next to `PauseMenu` to hide it: in the editor it covers the arena,
   and the game shows it when it's needed. Save.

**Code:** none in this step.

**Why it works:** pausing the tree stops every node whose **Process Mode**
is Inherit, which is the default: the fighter's script stops being called,
and their AnimatedSprite2D layers stop on the frame they were showing. The
pause menu's Process Mode is Always, so it alone keeps working, and its
`pause` action closes it again.

**Screenshot:** ![The game's title screen: the Dodge Arena logo over New Game (in focus), Continue (greyed out), Options and Quit](../../docs/img/03/step-06-game.png)

**Checkpoint:** press **F5**.

1. The title screen shows. Choose **New Game**, then **Slot 1**: the screen
   fades, the arena opens and its music plays.
2. Hold **D** and press **Escape** (or **Start**): the pause menu opens and
   the fighter stops in mid-stride. Choose **Resume**: they walk on.
3. Pause again and choose **Return to Title**.

![The pause menu over the dimmed arena: a panel headed Paused with Resume (in focus), Options, Save and Return to Title, and the prompts Enter Select and Escape Back](../../docs/img/03/step-06-game-pause.png)

**If it goes wrong:** *New Game shows "No game scene yet".* Title's **Game
Scene** is empty: do item 1 again, and save `title.tscn`.

**Solution:** [solutions/step-06/](solutions/step-06/)

### Step 7: Save data for this game

**Goal:** decide what a save holds for this game, the wave the run is on,
the fighter's health, the best wave cleared and the number of wins, and
check that a save round-trips through the shell's save slots.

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
## This game's save data, kept in the shell's Saves: the wave the run is on,
## the fighter's health, the best wave cleared and the number of wins. An
## autoload, reached as Game.

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The fighter's full health.
const MAX_HEALTH := 5


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: wave 1 at full health, with nothing cleared or won yet.
	Saves.defaults = {"wave": 1, "health": MAX_HEALTH, "best_wave": 0, "wins": 0}


## The wave the run is on, counting from 1.
func wave() -> int:
	return int(Saves.state.get("wave", 1))


## The fighter's health, from 0 to MAX_HEALTH.
func health() -> int:
	return int(Saves.state.get("health", MAX_HEALTH))


## The highest wave this save has cleared, or 0 if none.
func best_wave() -> int:
	return int(Saves.state.get("best_wave", 0))


## Sets the fighter's health, kept between 0 and MAX_HEALTH.
func set_health(value: int) -> void:
	Saves.state["health"] = clampi(value, 0, MAX_HEALTH)


## Records a cleared wave: the run moves on to the next one, the best wave
## is kept, and the fighter gets one health back.
func record_wave(cleared: int) -> void:
	Saves.state["best_wave"] = maxi(best_wave(), cleared)
	Saves.state["wave"] = cleared + 1
	set_health(health() + 1)
```

And replace `scripts/arena.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The game scene. For now it says which save slot it plays in and how far
## that save has got.


func _ready() -> void:
	print("Dodge Arena ready: slot %d, wave %d, best wave %d" % [Saves.slot, Game.wave(), Game.best_wave()])
```

**Why it works:** the shell's `Saves` writes and reads the slots, keeps the
`.tmp` and `.bak` files, and checks each save's version, but it knows nothing
about this game. `Game` tells it what a new run holds (`defaults`) and which
version it writes, and keeps its values in `Saves.state`. Autoloads start in
the order listed, so `Game` starts after `Saves` and can set it up. There
are no waves to clear yet, so the checkpoint changes the save by hand.

**Screenshot:** ![The game paused over the arena: the pause menu's heading reads Saved above Resume, Options, Save and Return to Title](../../docs/img/03/step-07-game.png)

**Checkpoint:**

1. Press **F5**, choose **New Game > Slot 1**. The Output panel shows
   `Dodge Arena ready: slot 1, wave 1, best wave 0`.
2. Press **Escape** and choose **Save**: the heading says **Saved**. Choose
   **Return to Title**: **Continue** is enabled now.
3. Leave the game running. In the editor, choose **Project > Open User Data
   Folder**, open `saves`, and open `slot_1.json` in Notepad. Change
   `"wave": 1` to `"wave": 4` and save the file.
4. In the game, choose **Continue > Slot 1**. The Output panel shows
   `wave 4`: the game loaded what you saved.

**If it goes wrong:** *Continue > Slot 1 says wave 1 after the edit.*
Notepad didn't save, or the file is broken (a missing comma, say), so the
game loaded the `.bak` copy instead. Fix the file and try again.

**Solution:** [solutions/step-07/](solutions/step-07/)

## Part 2: the arena fight

### Step 8: Collision layers and masks

**Goal:** name ten collision layers, and put the walls, the pillars and the
fighter on the right ones, so that from now on every object says what it is
and what it looks for.

**Nodes and settings:**

1. **Name the layers.** Open **Project > Project Settings**. On the
   **General** tab, pick **Layer Names > 2D Physics** in the list on the
   left, and type these names:

   | Layer | Name | On it |
   | --- | --- | --- |
   | Layer 1 | `walls` | arena walls, pillars, crates |
   | Layer 2 | `fighter` | the fighter's body |
   | Layer 3 | `ledges` | ledges and turnstile gates |
   | Layer 4 | `turrets` | turret bodies |
   | Layer 5 | `player_hurt` | the fighter's hurtbox |
   | Layer 6 | `enemy_hurt` | turret hurtboxes |
   | Layer 7 | `enemy_shot` | shots from turrets |
   | Layer 8 | `player_shot` | shots the fighter has knocked back |
   | Layer 9 | `pickups` | hearts |
   | Layer 10 | `props` | pots |

   Close Project Settings.
2. **The fighter.** Open `fighter.tscn` and select `Fighter`. In the
   Inspector, open **Collision**. Each of **Layer** and **Mask** is a grid of
   numbered squares; a lit square is on, and holding the mouse over one
   shows its name. Set:
   - **Layer:** 2 only (`fighter`). Click 1 to switch it off and 2 to switch
     it on.
   - **Mask:** 1, 3, 4 and 10 (`walls`, `ledges`, `turrets`, `props`).
     The grid shows layers 1 to 8: for layer 10, click the three dots at
     the end of the grid and tick `props` in the list.

   Save.
3. **The pillar.** Open `pillar.tscn` and select `Pillar`. Its **Layer** is
   1, `walls`, already. Click 1 in **Mask** to switch it off: a pillar never
   moves, so it looks for nothing. Save.
4. **The wall tiles** are on layer 1 already: a TileSet's physics layer
   starts on layer 1, which you have just named `walls`.

**Code:** none in this step.

**Why it works:** *layer* is what an object is, and *mask* is what it looks
for. When the fighter moves, `move_and_slide()` stops them at any body whose
layer is in the fighter's mask, and at nothing else. The other body's mask
plays no part in that: a wall doesn't need to look for the fighter to stop
them. Every object in this game from here on gets a layer from the table and
a mask that names only what it should touch, and "passes through" will
always mean "isn't in the mask".

**Screenshot:** ![Project Settings on the General tab, Layer Names > 2D Physics: Layer 1 to Layer 10 read walls, fighter, ledges, turrets, player_hurt, enemy_hurt, enemy_shot, player_shot, pickups and props, each boxed](../../docs/img/03/step-08.png)

The fighter's layer and mask:

![The fighter scene with Fighter selected: in the Inspector's Collision section, Layer has only 2 lit and Mask has 1, 3 and 4 lit (layer 10 is beyond the eight squares shown); both rows are boxed](../../docs/img/03/step-08-fighter.png)

**Checkpoint:**

1. Press **F5** and start a **New Game**. The fighter still stops at the
   walls and the pillars, as before. Close the window.
2. In `fighter.tscn`, click 1 in the fighter's **Mask** to switch `walls`
   off. Press **F5** and start a New Game: the fighter walks through the
   pillars and out through the walls.
3. Close the window, switch 1 back on in the **Mask**, and save.

![The fighter half-way into the south wall, walking down: with walls out of their mask nothing stops them](../../docs/img/03/step-08-game.png)

**If it goes wrong:** *holding the mouse over a square still says "Layer 1",
not "walls".* The names went into **Layer Names > 2D Render** or **3D
Physics**. They belong under **2D Physics**.

**Solution:** [solutions/step-08/](solutions/step-08/)

### Step 9: One-way ledges, any direction

**Goal:** make the edges of the two terraces and the balcony ledges the
fighter can hop down from but can't walk back up, each one blocking a
different direction.

**Nodes and settings:**

1. **The ledges' body.** Open `arena.tscn`. Add a **StaticBody2D** child of
   `Field` named `Ledges`, and drag it up so it sits between `Walls` and
   `Actors`. Set its **Collision > Layer** to 3 only (`ledges`) and switch
   its **Mask** off.
2. **The left terrace's edge.** Add a **CollisionShape2D** child of `Ledges`
   named `Left`:
   - **Shape:** a new **RectangleShape2D** with **Size** (4, 64)
   - **Position:** (62, 96)
   - **One Way Collision:** On (the tick in the group's heading)
   - **One Way Collision > Direction:** (−1, 0)

   The bar is 4 pixels wide and runs down the terrace's edge, from row 4 to
   row 7. Row 8 is the stairs, which stay open.
3. **The right terrace's edge.** Select `Left` and press **Ctrl+D**. Name
   the copy `Right`, and set its **Position** to (258, 96) and its **One Way
   Collision > Direction** to (1, 0). The two share one shape, which is fine:
   they are the same size.
4. **The balcony's edge.** Add another **CollisionShape2D** child of
   `Ledges` named `Balcony`:
   - **Shape:** a new **RectangleShape2D** with **Size** (192, 4)
   - **Position:** (160, 62)
   - **One Way Collision:** On
   - **One Way Collision > Direction:** (0, −1)

   Save.

**Code:** none in this step.

**Why it works:** a one-way shape only stops a body that moves *along* its
direction; a body moving against it, or across it, passes. Before Godot 4.7
the direction was always (0, 1), down, which suits a platform you jump up
through and land on. Now each shape has its own: (−1, 0) on the left bar
stops the fighter walking left, up on to the terrace, and lets them walk
right, off it. A contact only counts when it is within 45° of the direction,
so keep the arrow square to the bar. A tile's collision polygon can be
one-way too, but it has no direction of its own, which is why the ledges are
shapes on a body and not tiles.

**Screenshot:** ![The arena scene with Ledges > Left selected: Ledges and its three shapes Left, Right and Balcony are boxed in the Scene dock; in the Inspector, One Way Collision is ticked On and, under it, Direction, (-1, 0), is boxed](../../docs/img/03/step-09.png)

**Checkpoint:** press **F5** and start a New Game. With **Visible Collision
Shapes** on, each ledge is a thin bar with an arrow pointing the way it
blocks.

1. Walk left from the pit into the terrace's edge: the fighter stops.
2. Walk down to the pit's bottom-left corner and left up the stairs. On the
   terrace, walk right, off the edge: the fighter drops into the pit.
3. From a terrace walk up on to the balcony, then down off it into the pit.
   Try to walk back up: the balcony's edge stops you.
4. Do the same on the right terrace.

![The arena with collision shapes shown: a thin bar down each terrace's edge with an arrow pointing away from the pit, and a bar along the balcony's edge with an arrow pointing up; the fighter stands in the pit against the left bar](../../docs/img/03/step-09-game.png)

**If it goes wrong:**

- *You can walk up on to a terrace but not down off it.* That ledge's
  direction has the wrong sign. The direction is the movement the bar
  blocks: left for `Left`, right for `Right`, up for `Balcony`.
- *A ledge stops nothing.* `Ledges` isn't on layer 3, or the fighter's mask
  from step 8 has 3 switched off.

**Solution:** [solutions/step-09/](solutions/step-09/)

### Step 10: Turnstile gates

**Goal:** stand two gates in the pit that let the fighter through one way
only, and turn a quarter turn every four seconds, so the way through keeps
changing.

**Nodes and settings:**

1. **The gate scene.** Choose **Scene > New Scene**, click **Other Node**,
   pick **AnimatableBody2D** and rename it `Gate`. Set its **Collision >
   Layer** to 3 only (`ledges`) and switch its **Mask** off. Leave **Sync to
   Physics** on.
2. Add a **Sprite2D** child named `Sprite`: **Texture**
   `assets/art/arena_props_day.png`, **Region > Enabled** on and **Rect**
   (0, 144, 48, 48). It has no offset: the bar turns about its hub, in the
   middle of the picture.
3. Add a **CollisionShape2D** child named `Shape`:
   - **Shape:** a new **RectangleShape2D** with **Size** (40, 5)
   - **One Way Collision:** On
   - **One Way Collision > Direction:** (0, −1)
4. Save the scene as `res://scenes/gate.tscn`, then attach a script to
   `Gate` at `res://scripts/gate.gd`.
5. **Into the arena.** Open `arena.tscn`. Drag `scenes/gate.tscn` onto
   `Actors` twice. Name the first `GateLeft`, with **Position** (88, 104).
   Name the second `GateRight`, with **Position** (232, 104) and **Rotation**
   180. Save.

**Code:** replace everything in `scripts/gate.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends AnimatableBody2D
## A turnstile gate: a one-way bar that turns a quarter turn every few
## seconds. Its arrows show the way through.

## Seconds from the start of one turn to the start of the next.
@export var turn_every := 4.0
## Seconds a quarter turn takes.
@export var turn_time := 0.5


func _ready() -> void:
	# The Tween runs in step with physics, so the bar moves once per physics
	# frame, as the physics engine expects of an AnimatableBody2D.
	var tween := create_tween().set_loops().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_interval(turn_every - turn_time)
	tween.tween_property(self, "rotation", TAU / 4.0, turn_time).as_relative() \
			.set_trans(Tween.TRANS_SINE)
```

**Why it works:** an AnimatableBody2D is a body that a script or an
animation moves, and that other bodies still collide with properly. The
Tween runs in the physics process, so the bar turns once per physics frame.
The one-way direction is in the shape's own space: it turns with the gate,
so after a quarter turn the bar that blocked "up" blocks "right". The gold
arrows on the bar point the way you *can* go; the debug arrow points the way
that is blocked, which is the opposite. A turning bar doesn't push the
fighter: one-way collision stops a body's own movement, nothing more.

**Screenshot:** ![The gate scene with Shape selected: Gate, Sprite and Shape are boxed in the Scene dock; the 2D view shows the iron bar with its hub and two gold arrows pointing down; in the Inspector, One Way Collision is ticked On and, under it, Direction, (0, -1), is boxed](../../docs/img/03/step-10.png)

**Checkpoint:** press **F5** and start a New Game.

1. The left gate's arrows point down. Walk down through it from above: you
   pass. Walk back up: the bar stops you.
2. Wait. Every four seconds both gates turn a quarter turn. When the left
   gate's arrows point left, you can pass it leftwards only.
3. Stand where the bar is about to sweep: it turns straight through you.
4. The right gate started half a turn round: its arrows point up.

![The arena four seconds in, with collision shapes shown: both gates have turned to stand upright, the left one's blocked-way arrow pointing right and the right one's pointing left](../../docs/img/03/step-10-game.png)

**If it goes wrong:** *a gate stops the fighter both ways, or neither.*
Select `Shape` in `gate.tscn`: **One Way Collision** must be On and its
direction (0, −1). If neither way is blocked, check that `Gate` is on
layer 3.

**Solution:** [solutions/step-10/](solutions/step-10/)

### Step 11: A turret and its shots

**Goal:** stand a turret on the balcony that turns its head to follow the
fighter and fires a shot at them every 1.4 seconds; the shots burst on walls
and pillars.

**Nodes and settings:**

1. **The effect scene.** Choose **Scene > New Scene**, click **Other Node**,
   pick **AnimatedSprite2D** and rename it `Effect`. Drag
   `assets/art/arena_effects.tres` onto **Sprite Frames**, set **Animation**
   to `spark` and **Offset** to (0, −10). Save it as
   `res://scenes/effect.tscn` and attach a script at
   `res://scripts/effect.gd`.
2. **The shot scene.** New scene: **Other Node**, **Area2D**, rename it
   `Shot`. Set **Collision > Layer** to 7 only (`enemy_shot`) and **Mask**
   to 1 and 5 (`walls`, `player_hurt`). Give it three children:
   - a **Sprite2D** named `Shadow`: **Texture**
     `assets/art/arena_shadows.png`, **Region > Enabled** on, **Rect**
     (96, 0, 32, 16).
   - an **AnimatedSprite2D** named `Sprite`: **Sprite Frames**
     `assets/art/arena_shots.tres`, **Animation** `enemy`, **Autoplay**
     `enemy`, **Offset** (0, −10).
   - a **CollisionShape2D** named `Shape`: a new **CircleShape2D** with
     **Radius** 3.

   Save it as `res://scenes/shot.tscn` and attach a script at
   `res://scripts/shot.gd`.
3. **The turret scene.** New scene: **Other Node**, **StaticBody2D**, rename
   it `Turret`. Set **Collision > Layer** to 4 only (`turrets`) and switch
   its **Mask** off. Give it these children, in this order:

   | Node | Type | Settings |
   | --- | --- | --- |
   | `Shadow` | Sprite2D | Texture `arena_shadows.png`, Region Rect (64, 0, 32, 16), Position (0, 1) |
   | `Base` | AnimatedSprite2D | Sprite Frames `arena_turret_red.tres`, Animation `base`, Offset (0, −10) |
   | `Head` | AnimatedSprite2D | the same Sprite Frames, Animation `head`, Frame 2, Offset (0, −10) |
   | `Flash` | AnimatedSprite2D | the same Sprite Frames, Animation `flash`, Visible off |
   | `Muzzle` | Marker2D | none: the script moves it |
   | `Shape` | CollisionShape2D | a new CircleShape2D, Radius 8; Position (0, −1) |
   | `FireTimer` | Timer | Wait Time 1.4, Autostart on |
   | `ShootSound` | AudioStreamPlayer | Stream `sfx_shoot.wav`, Bus `SFX` |

   Save it as `res://scenes/turret.tscn` and attach a script at
   `res://scripts/turret.gd`.
4. **The fighter's group.** Open `fighter.tscn` and select `Fighter`. In the
   **Node** dock (the tab next to the Inspector), click **Groups**, then
   **+**, name the group `fighter` and click **OK**. Save.
5. **Into the arena.** Open `arena.tscn`.
   - Add a **Node2D** child of `Actors` named `Shots`, the last child.
     Switch on its **Ordering > Y Sort Enabled**, and add it to a group
     named `shots`.
   - Drag `scenes/turret.tscn` onto `Actors`, name it `Turret` and set its
     **Position** to (104, 41): the balcony's left hatch. Drag it above
     `Fighter` in the Scene dock.

   Save.

**Code:** replace everything in `scripts/effect.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Effect
extends AnimatedSprite2D
## A one-off effect: it plays one animation from arena_effects.tres, then
## frees itself.


func _ready() -> void:
	animation_finished.connect(queue_free)


## Plays the animation with this name, such as &"spark".
func start(effect: StringName) -> void:
	play(effect)
```

Replace everything in `scripts/shot.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Shot
extends Area2D
## A turret's shot. It flies in a straight line and bursts on the first wall
## it touches.

const EFFECT := preload("res://scenes/effect.tscn")

## Flying speed, in pixels per second.
@export var speed := 90.0
## Seconds before a shot that has hit nothing is removed.
@export var life := 6.0

## Where the shot is heading, in pixels per second.
var velocity := Vector2.ZERO


func _ready() -> void:
	body_entered.connect(_on_body_entered)


## Sends the shot off in a direction.
func launch(direction: Vector2) -> void:
	velocity = direction.normalized() * speed


func _physics_process(delta: float) -> void:
	position += velocity * delta
	life -= delta
	if life <= 0.0:
		queue_free()


# Walls, pillars and crates are bodies on the walls layer.
func _on_body_entered(_body: Node2D) -> void:
	# Touching two things in one frame sends two signals: only the first
	# counts, and the shot is already on its way out for the second.
	if is_queued_for_deletion():
		return
	burst()


## Leaves a spark where the shot is, and removes the shot.
func burst() -> void:
	var spark := EFFECT.instantiate() as Effect
	spark.position = position
	get_parent().add_child(spark)
	spark.start(&"spark")
	queue_free()
```

And replace everything in `scripts/turret.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Turret
extends StaticBody2D
## A turret. Its head follows the fighter, and each time its timer runs out
## it fires a shot at them.

const SHOT := preload("res://scenes/shot.tscn")
## How far from the turret's middle a shot starts, in pixels.
const MUZZLE_DISTANCE := 8.0

# The way the head points.
var _aim := Vector2.DOWN

@onready var _head: AnimatedSprite2D = $Head
@onready var _flash: AnimatedSprite2D = $Flash
@onready var _muzzle: Marker2D = $Muzzle
@onready var _fire_timer: Timer = $FireTimer
@onready var _shoot_sound: AudioStreamPlayer = $ShootSound


func _ready() -> void:
	_fire_timer.timeout.connect(fire)
	_flash.animation_finished.connect(_flash.hide)


func _physics_process(_delta: float) -> void:
	# The fighter is found by their group, not by a path into the arena.
	var fighter := get_tree().get_first_node_in_group(&"fighter") as Node2D
	if fighter != null:
		aim_at(fighter.global_position)


## Turns the head towards a point.
func aim_at(point: Vector2) -> void:
	_aim = global_position.direction_to(point)
	# Eight head frames, east first and then clockwise: one every 45 degrees.
	_head.frame = posmod(roundi(_aim.angle() / (TAU / 8.0)), 8)
	_muzzle.position = _aim * MUZZLE_DISTANCE


## Fires one shot the way the head points.
func fire() -> void:
	var shots := get_tree().get_first_node_in_group(&"shots")
	if shots == null:
		return
	var shot := SHOT.instantiate() as Shot
	shots.add_child(shot)
	shot.global_position = _muzzle.global_position
	shot.launch(_aim)
	# The flash is drawn at the barrel's tip, 11 pixels above the ground.
	_flash.position = Vector2(_aim.x * 11.0, _aim.y * 9.0 - 11.0)
	_flash.show()
	_flash.play(&"flash")
	_shoot_sound.play()
```

**Why it works:** an Area2D stops nothing: it reports what overlaps it. The
shot masks `walls`, so `body_entered` fires when it touches a wall tile or a
pillar, and it bursts. It doesn't mask `ledges` or `turrets`, so it flies
over ledges and gates and out of the turret that fired it. Everything in
this game collides on the *ground*: a shot's circle is where its shadow is,
and its picture is drawn 10 pixels higher, at the height of the barrel. The
turret finds the fighter, and the node its shots go under, by their groups,
so neither script holds a path into the arena scene.

**Screenshot:** ![The turret scene with Turret selected: Shadow, Base, Head, Flash, Muzzle, Shape, FireTimer and ShootSound are boxed in the Scene dock; the 2D view shows the red turret on its iron base; in the Inspector's Collision section, Layer, with only 4 lit, and Mask, with nothing lit, are boxed](../../docs/img/03/step-11.png)

The shot's layer and mask:

![The shot scene with Shot selected: an orange ball over its shadow in the 2D view; in the Inspector's Collision section, Layer has only 7 lit and Mask has 1 and 5 lit; both rows are boxed](../../docs/img/03/step-11-shot.png)

**Checkpoint:** press **F5** and start a New Game.

1. A red turret stands on the balcony. Walk about: its head turns to follow
   you, in eight steps.
2. Every 1.4 seconds it fires an orange shot at where you are, with a flash
   at the barrel. Each shot has a small shadow under it.
3. Shots burst in a spark on the walls and on the pillars. They fly over the
   ledges and through the gates.
4. Stand still: the shots fly straight through you. The fighter has nothing
   for a shot to hit yet.

![The red turret on the balcony aiming down at the fighter in the pit: one orange shot is in flight between them and a second is leaving the barrel in a flash](../../docs/img/03/step-11-game.png)

**If it goes wrong:**

- *The turret aims but no shot ever appears.* `fire()` gives up when it
  finds no node in the group `shots`. Select `Shots` in `arena.tscn` and
  check the **Node** dock's **Groups**: the name must be `shots` exactly.
- *The turret never turns its head.* `Fighter` isn't in the group `fighter`
  (item 4).

**Solution:** [solutions/step-11/](solutions/step-11/)

### Step 12: Hurtbox and health

**Goal:** give the fighter a hurtbox that shots hit, five health that the
HUD shows, a second of safety after each hit, and a knock-out at zero.

**Nodes and settings:**

1. **The hurtbox script.** Make a script on its own: right-click `scripts`,
   **Create New > Script...**, **Inherits** `Area2D`, **Path**
   `res://scripts/hurtbox.gd`.
2. **The fighter's hurtbox.** Open `fighter.tscn`.
   - Add an **Area2D** child of `Fighter` named `Hurtbox`, and drag
     `scripts/hurtbox.gd` onto it. Set its **Collision > Layer** to 5 only
     (`player_hurt`) and switch its **Mask** off.
   - Give `Hurtbox` a **CollisionShape2D** child named `Shape`: a new
     **CircleShape2D** with **Radius** 5, and **Position** (0, −3).
   - Add two **AudioStreamPlayer** children of `Fighter`: `HurtSound`
     (**Stream** `sfx_hurt.wav`, **Bus** `SFX`) and `KnockedOutSound`
     (**Stream** `sfx_knocked_out.wav`, **Bus** `SFX`, and **Process > Mode**
     Always, so it plays on while the end screen has the game paused).

   Save.
3. **The HUD scene.** Choose **Scene > New Scene**, click **Other Node**,
   pick **CanvasLayer** and rename it `Hud`.
   - Add a **ColorRect** child named `Strip`. In the toolbar above the 2D
     view, open the **Anchor Preset** menu and choose **Top Wide**; then in
     the Inspector set **Layout > Transform > Size** to (320, 20), **Color**
     to `18181a` and **Theme** to `assets/ui/ui_kit.tres`.
   - Add a **TextureRect** child of `Strip` named `Heart`: **Position**
     (4, 2). Click **Texture**, choose **New AtlasTexture**, open it, drag
     `assets/ui/hud_icons.png` onto **Atlas** and set **Region** to
     (0, 0, 16, 16).
   - Add a **TextureProgressBar** child of `Strip` named `Health`:
     **Position** (22, 6) and **Size** (64, 8); **Range > Max Value** 5 and
     **Value** 5; **Nine Patch Stretch** on, with all four **Stretch
     Margins** 3. Under **Textures**, give **Under** a new AtlasTexture of
     `hud_icons.png` with **Region** (64, 0, 16, 8), and **Progress** one
     with **Region** (64, 8, 16, 8).

   Save it as `res://scenes/hud.tscn` and attach a script to `Hud` at
   `res://scripts/hud.gd`.
4. **Into the arena.** Open `arena.tscn`. Drag `scenes/hud.tscn` onto
   `Arena`; it is named `Hud`. Drag `shell/end_screen.tscn` onto `Arena`; it
   is named `EndScreen`. Click the eye next to `EndScreen` to hide it, as
   you did with the pause menu. Save.

**Code:** replace everything in `scripts/hurtbox.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hurtbox
extends Area2D
## The part of a fighter or a turret that a shot can hit. It only reports the
## hit: what a hit does is up to its owner, which connects to the signal.

## Emitted when something hits this hurtbox.
signal hit(damage: int)


## Called by whatever hits this hurtbox, such as a shot.
func take_hit(damage: int) -> void:
	hit.emit(damage)
```

The shot gets a `damage`, and tells a hurtbox it enters about the hit.
Replace everything in `scripts/shot.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Shot
extends Area2D
## A turret's shot. It flies in a straight line and bursts on the first wall
## or hurtbox it touches.

const EFFECT := preload("res://scenes/effect.tscn")

## Flying speed, in pixels per second.
@export var speed := 90.0
## Seconds before a shot that has hit nothing is removed.
@export var life := 6.0
## The health a hit takes.
@export var damage := 1

## Where the shot is heading, in pixels per second.
var velocity := Vector2.ZERO


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)


## Sends the shot off in a direction.
func launch(direction: Vector2) -> void:
	velocity = direction.normalized() * speed


func _physics_process(delta: float) -> void:
	position += velocity * delta
	life -= delta
	if life <= 0.0:
		queue_free()


# Walls, pillars and crates are bodies on the walls layer.
func _on_body_entered(_body: Node2D) -> void:
	# Touching two things in one frame sends two signals: only the first
	# counts, and the shot is already on its way out for the second.
	if is_queued_for_deletion():
		return
	burst()


# A hurtbox is an area: the shot tells it about the hit.
func _on_area_entered(area: Area2D) -> void:
	if is_queued_for_deletion():
		return
	if area is Hurtbox:
		(area as Hurtbox).take_hit(damage)
		burst()


## Leaves a spark where the shot is, and removes the shot.
func burst() -> void:
	var spark := EFFECT.instantiate() as Effect
	spark.position = position
	get_parent().add_child(spark)
	spark.start(&"spark")
	queue_free()
```

The fighter listens to their hurtbox. Replace everything in
`scripts/fighter.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Fighter
extends CharacterBody2D
## The fighter. The move actions walk them in eight directions, and they
## face the way they last moved. A hit on their hurtbox costs health, and for
## a moment after it nothing can hurt them.

## Emitted when the fighter's health changes, with the new health.
signal health_changed(health: int)
## Emitted when the fighter has no health left, after they have fallen.
signal knocked_out

## Walking speed, in pixels per second.
const SPEED := 80.0
## Seconds after a hit during which nothing hurts.
const UNTOUCHABLE_TIME := 1.0

## The way the fighter faces: "down", "up", "left" or "right".
var facing := "down"

# Seconds of being untouchable left.
var _untouchable := 0.0
# True once the fighter is knocked out.
var _out := false

@onready var _layers: Array[AnimatedSprite2D] = [$Body, $Outfit, $Hair, $Band, $Bat]
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _hurt_sound: AudioStreamPlayer = $HurtSound
@onready var _knocked_out_sound: AudioStreamPlayer = $KnockedOutSound


func _ready() -> void:
	_hurtbox.hit.connect(_on_hurtbox_hit)


func _physics_process(delta: float) -> void:
	if _out:
		return
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = direction * SPEED
	move_and_slide()

	if direction != Vector2.ZERO:
		facing = _facing_for(direction)
	# Every layer plays the same animation, so the doll stays in one piece.
	var animation := ("walk_" if direction != Vector2.ZERO else "idle_") + facing
	for layer in _layers:
		layer.play(animation)

	# Blink while untouchable.
	_untouchable = maxf(_untouchable - delta, 0.0)
	modulate.a = 0.4 if fmod(_untouchable, 0.2) > 0.1 else 1.0


## True while a hit would do nothing: just after a hit, or once knocked out.
func is_untouchable() -> bool:
	return _untouchable > 0.0 or _out


func _on_hurtbox_hit(damage: int) -> void:
	if is_untouchable():
		return
	Game.set_health(Game.health() - damage)
	health_changed.emit(Game.health())
	if Game.health() > 0:
		_untouchable = UNTOUCHABLE_TIME
		_hurt_sound.play()
	else:
		_fall()


# Plays the knock-out, then says so.
func _fall() -> void:
	_out = true
	modulate.a = 1.0
	_knocked_out_sound.play()
	for layer in _layers:
		layer.play(&"knocked_out")
	await _layers[0].animation_finished
	knocked_out.emit()


func _facing_for(direction: Vector2) -> String:
	if absf(direction.x) > absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"
```

Replace everything in `scripts/hud.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The strip along the top of the screen. For now it shows the fighter's
## health.

@onready var _health: TextureProgressBar = $Strip/Health


func _ready() -> void:
	_health.max_value = Game.MAX_HEALTH
	_health.value = Game.health()
	# New in 4.7: a Control can be drawn away from where its layout puts it.
	_health.offset_transform_enabled = true


## Shows the fighter's health. If it went down, the bar shakes.
func set_health(health: int) -> void:
	var lost := health < _health.value
	_health.value = health
	if lost:
		_shake()


# Four quick steps left and right, then back to rest.
func _shake() -> void:
	var tween := create_tween()
	for shift: Vector2 in [Vector2(3, 0), Vector2(-3, 0), Vector2(2, 0), Vector2(-2, 0), Vector2.ZERO]:
		tween.tween_property(_health, "offset_transform_position", shift, 0.04)
```

And the arena connects the three. Replace everything in `scripts/arena.gd`
with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The game scene: the arena, the fighter and the HUD.

@onready var _fighter: Fighter = $Field/Actors/Fighter
@onready var _hud: Hud = $Hud
@onready var _end_screen: EndScreen = $EndScreen


func _ready() -> void:
	# A run saved at the moment of a knock-out starts again at full health.
	if Game.health() <= 0:
		Game.set_health(Game.MAX_HEALTH)
	_fighter.health_changed.connect(_hud.set_health)
	_fighter.knocked_out.connect(_on_fighter_knocked_out)
	_end_screen.next_pressed.connect(_on_retry_pressed)


func _on_fighter_knocked_out() -> void:
	_end_screen.open("Knocked out", "Wave %d" % Game.wave(), "Retry")


# The same wave again, at full health.
func _on_retry_pressed() -> void:
	Game.set_health(Game.MAX_HEALTH)
	get_tree().reload_current_scene()
```

**Why it works:** a *hitbox* is an area that looks for things to hurt, and a
*hurtbox* is an area that can be hurt. The fighter's hurtbox is on
`player_hurt` and looks for nothing; the shot, the hitbox, has `player_hurt`
in its mask, so the shot's `area_entered` fires and the shot calls
`take_hit`. The hurtbox only passes the hit on as a signal, so the same
script will do for turrets in step 14. Health lives in `Game`, in the save's
state, so the pause menu's Save keeps it. The bar shakes with
`offset_transform_position`, new in Godot 4.7: it moves where a Control is
*drawn* without touching its layout.

**Screenshot:** ![The fighter scene with Hurtbox selected: Hurtbox and its Shape are boxed in the Scene dock; the 2D view shows a small circle at the fighter's feet; in the Inspector's Collision section, Layer, with only 5 lit, and Mask, with nothing lit, are boxed](../../docs/img/03/step-12.png)

The health bar in the HUD scene:

![The HUD scene with Strip > Health selected: Strip, Heart and Health are boxed in the Scene dock; the 2D view shows the dark strip with a heart and a full red bar; in the Inspector, Nine Patch Stretch, On, and the Under and Progress textures are boxed](../../docs/img/03/step-12-hud.png)

**Checkpoint:** press **F5** and start a New Game. A dark strip along the
top shows a heart and a full red bar.

1. Stand still and let a shot hit you. It bursts on the fighter, the bar
   drops to four fifths and shakes, a sound plays, and the fighter blinks
   for a second.
2. While the fighter blinks, shots burst on them but cost nothing.
3. Take five hits. The fighter falls, and a second later the end screen
   says **Knocked out**, with **Retry** and **Title**.
4. Choose **Retry**: the arena starts again with a full bar.

![The moment after a hit: a spark on the fighter, and in the strip at the top the health bar four fifths full](../../docs/img/03/step-12-game.png)

![The end screen over the dimmed arena: Knocked out, Wave 1, and the buttons Retry (in focus) and Title](../../docs/img/03/step-12-game-out.png)

**If it goes wrong:** *shots still fly through the fighter.* Either
`Hurtbox` isn't on layer 5, or the shot's mask from step 11 doesn't have 5.
The two must name the same layer: a mask finds only what is on it.

**Solution:** [solutions/step-12/](solutions/step-12/)

### Step 13: Dodge

**Goal:** add a dodge: a short, fast dash that shots pass through, with a
half-second cooldown that the HUD shows.

**Nodes and settings:**

1. **The fighter.** Open `fighter.tscn` and add an **AudioStreamPlayer**
   child of `Fighter` named `DodgeSound`: **Stream** `sfx_dodge.wav`, **Bus**
   `SFX`. Save.
2. **The dodge pip.** Open `hud.tscn`. Add a **TextureRect** child of
   `Strip` named `DodgePip`: **Position** (92, 2), and a new AtlasTexture of
   `hud_icons.png` with **Region** (16, 0, 16, 16), the lit pip.
3. Replace `scripts/hud.gd` with the code below and save it. `Hud` now has
   two new properties in the Inspector. Select `Hud` and give each a new
   AtlasTexture of `hud_icons.png`: **Dodge Ready** with **Region**
   (16, 0, 16, 16), and **Dodge Cooling** with **Region** (32, 0, 16, 16),
   the grey pip. Save.

**Code:** the fighter gets the dodge and its three timers. Replace
everything in `scripts/fighter.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Fighter
extends CharacterBody2D
## The fighter. The move actions walk them in eight directions, and they
## face the way they last moved. A hit on their hurtbox costs health, and for
## a moment after it nothing can hurt them. dodge is a short dash that shots
## pass through.

## Emitted when the fighter's health changes, with the new health.
signal health_changed(health: int)
## Emitted when the fighter has no health left, after they have fallen.
signal knocked_out
## Emitted when a dodge starts (false) and when the next one is ready (true).
signal dodge_ready_changed(ready: bool)

const EFFECT := preload("res://scenes/effect.tscn")

## Walking speed, in pixels per second.
const SPEED := 80.0
## Seconds after a hit during which nothing hurts.
const UNTOUCHABLE_TIME := 1.0
## The dash: its speed in pixels per second, and how long it lasts.
const DODGE_SPEED := 220.0
const DODGE_TIME := 0.2
## Seconds from the start of a dodge during which shots pass through.
const DODGE_SAFE_TIME := 0.25
## Seconds from the start of a dodge until the next one.
const DODGE_COOLDOWN := 0.5
## The shadow's regions in arena_shadows.png: standing, and in the air.
const SHADOW_GROUND := Rect2(32, 0, 32, 16)
const SHADOW_AIR := Rect2(96, 0, 32, 16)

## The way the fighter faces: "down", "up", "left" or "right".
var facing := "down"

# Seconds of being untouchable left.
var _untouchable := 0.0
# True once the fighter is knocked out.
var _out := false
# The dash's direction, and the seconds of it, of safety and of cooldown left.
var _dodge_direction := Vector2.ZERO
var _dodge_left := 0.0
var _safe_left := 0.0
var _cooldown_left := 0.0

@onready var _layers: Array[AnimatedSprite2D] = [$Body, $Outfit, $Hair, $Band, $Bat]
@onready var _shadow: Sprite2D = $Shadow
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _dodge_sound: AudioStreamPlayer = $DodgeSound
@onready var _hurt_sound: AudioStreamPlayer = $HurtSound
@onready var _knocked_out_sound: AudioStreamPlayer = $KnockedOutSound


func _ready() -> void:
	_hurtbox.hit.connect(_on_hurtbox_hit)


func _physics_process(delta: float) -> void:
	if _out:
		return
	_count_down(delta)
	# Blink while untouchable. This comes before the returns below, so the
	# fighter blinks while dashing or swinging too.
	modulate.a = 0.4 if fmod(_untouchable, 0.2) > 0.1 else 1.0
	if _dodge_left > 0.0:
		# Mid-dash: the fighter can't steer.
		velocity = _dodge_direction * DODGE_SPEED
		move_and_slide()
		return
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	if Input.is_action_just_pressed(&"dodge") and _cooldown_left == 0.0:
		_start_dodge(direction)
		return
	velocity = direction * SPEED
	move_and_slide()

	if direction != Vector2.ZERO:
		facing = _facing_for(direction)
	# Every layer plays the same animation, so the doll stays in one piece.
	var animation := ("walk_" if direction != Vector2.ZERO else "idle_") + facing
	for layer in _layers:
		layer.play(animation)


## True while a hit would do nothing: just after a hit, or once knocked out.
func is_untouchable() -> bool:
	return _untouchable > 0.0 or _out


# Runs the timers down, and ends what each one times.
func _count_down(delta: float) -> void:
	_untouchable = maxf(_untouchable - delta, 0.0)
	if _dodge_left > 0.0:
		_dodge_left = maxf(_dodge_left - delta, 0.0)
		if _dodge_left == 0.0:
			_shadow.region_rect = SHADOW_GROUND
	if _safe_left > 0.0:
		_safe_left = maxf(_safe_left - delta, 0.0)
		if _safe_left == 0.0:
			_hurtbox.set_deferred(&"monitorable", true)
	if _cooldown_left > 0.0:
		_cooldown_left = maxf(_cooldown_left - delta, 0.0)
		if _cooldown_left == 0.0:
			dodge_ready_changed.emit(true)


# Dashes the way the fighter is moving, or the way they face if they stand.
func _start_dodge(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		direction = _vector_for(facing)
	else:
		facing = _facing_for(direction)
	_dodge_direction = direction.normalized()
	_dodge_left = DODGE_TIME
	_safe_left = DODGE_SAFE_TIME
	_cooldown_left = DODGE_COOLDOWN
	# Godot refuses to change an area inside a physics signal, such as a
	# shot's area_entered; set_deferred changes it at the end of the frame,
	# so this works wherever it is called from.
	_hurtbox.set_deferred(&"monitorable", false)
	dodge_ready_changed.emit(false)
	_shadow.region_rect = SHADOW_AIR
	_dodge_sound.play()
	for layer in _layers:
		layer.play("dodge_" + facing)
	var dust := EFFECT.instantiate() as Effect
	dust.position = position
	get_parent().add_child(dust)
	dust.start(&"dust")


func _on_hurtbox_hit(damage: int) -> void:
	if is_untouchable():
		return
	Game.set_health(Game.health() - damage)
	health_changed.emit(Game.health())
	if Game.health() > 0:
		_untouchable = UNTOUCHABLE_TIME
		_hurt_sound.play()
	else:
		_fall()


# Plays the knock-out, then says so.
func _fall() -> void:
	_out = true
	modulate.a = 1.0
	_knocked_out_sound.play()
	for layer in _layers:
		layer.play(&"knocked_out")
	await _layers[0].animation_finished
	knocked_out.emit()


func _vector_for(way: String) -> Vector2:
	match way:
		"up":
			return Vector2.UP
		"left":
			return Vector2.LEFT
		"right":
			return Vector2.RIGHT
	return Vector2.DOWN


func _facing_for(direction: Vector2) -> String:
	if absf(direction.x) > absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"
```

Replace everything in `scripts/hud.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The strip along the top of the screen: the fighter's health, and whether
## the dodge is ready.

## The dodge pip's two pictures.
@export var dodge_ready: Texture2D
@export var dodge_cooling: Texture2D

@onready var _health: TextureProgressBar = $Strip/Health
@onready var _dodge_pip: TextureRect = $Strip/DodgePip


func _ready() -> void:
	_health.max_value = Game.MAX_HEALTH
	_health.value = Game.health()
	# New in 4.7: a Control can be drawn away from where its layout puts it.
	_health.offset_transform_enabled = true


## Shows the fighter's health. If it went down, the bar shakes.
func set_health(health: int) -> void:
	var lost := health < _health.value
	_health.value = health
	if lost:
		_shake()


# Four quick steps left and right, then back to rest.
func _shake() -> void:
	var tween := create_tween()
	for shift: Vector2 in [Vector2(3, 0), Vector2(-3, 0), Vector2(2, 0), Vector2(-2, 0), Vector2.ZERO]:
		tween.tween_property(_health, "offset_transform_position", shift, 0.04)


## Shows the dodge pip lit (ready) or grey (cooling down).
func set_dodge_ready(is_ready: bool) -> void:
	_dodge_pip.texture = dodge_ready if is_ready else dodge_cooling
```

And the arena connects the new signal. Replace everything in
`scripts/arena.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The game scene: the arena, the fighter and the HUD.

@onready var _fighter: Fighter = $Field/Actors/Fighter
@onready var _hud: Hud = $Hud
@onready var _end_screen: EndScreen = $EndScreen


func _ready() -> void:
	# A run saved at the moment of a knock-out starts again at full health.
	if Game.health() <= 0:
		Game.set_health(Game.MAX_HEALTH)
	_fighter.health_changed.connect(_hud.set_health)
	_fighter.dodge_ready_changed.connect(_hud.set_dodge_ready)
	_fighter.knocked_out.connect(_on_fighter_knocked_out)
	_end_screen.next_pressed.connect(_on_retry_pressed)


func _on_fighter_knocked_out() -> void:
	_end_screen.open("Knocked out", "Wave %d" % Game.wave(), "Retry")


# The same wave again, at full health.
func _on_retry_pressed() -> void:
	Game.set_health(Game.MAX_HEALTH)
	get_tree().reload_current_scene()
```

**Why it works:** an area whose **Monitorable** is off can't be found by
other areas, so for a quarter of a second no shot's `area_entered` fires for
the hurtbox and shots fly on through. `set_deferred` makes the change at
the end of the frame. Here a direct change would work too, but inside a
physics signal, such as a shot's `area_entered`, Godot refuses to change an
area and says to use `set_deferred`, which works in both places. The dash, the safe time and the cooldown are plain
numbers counted down in `_physics_process`, so pausing the game freezes all
three. The dash still uses `move_and_slide()`: walls stop it, and it can go
down a ledge but not up one.

**Screenshot:** ![The fighter in mid-dodge, crouched into a dash to the right with a puff of dust behind them; the health bar is still full, and the dodge pip beside it is grey](../../docs/img/03/step-13-game.png)

**Checkpoint:** press **F5** and start a New Game.

1. Hold **D** and press **Space** (or **A** on a controller): the fighter
   dashes right, about three tiles, leaving a puff of dust. The pip beside
   the health bar turns grey for half a second.
2. Press **Space** twice quickly: the second press does nothing until the
   pip is lit again.
3. Stand still and press **Space**: the fighter dashes the way they face.
4. Dash through a shot: it flies on and the bar doesn't move.
5. Dash at a wall: the fighter stops against it.

**If it goes wrong:** *the dash works, but shots still hurt during it.* The
script must switch off the hurtbox's `monitorable`, not its `monitoring`.
**Monitoring** is whether an area looks for others; **Monitorable** is
whether others can find it.

**Solution:** [solutions/step-13/](solutions/step-13/)

### Step 14: Swing and deflect

**Goal:** swing the bat to knock a shot back the way the fighter faces; a
knocked-back shot changes sides, and three of them destroy a turret.

**Nodes and settings:**

1. **The swing's hitbox.** Open `fighter.tscn`.
   - Add an **Area2D** child of `Fighter` named `SwingBox`. Switch its
     **Collision > Layer** off (click 1), set its **Mask** to 7 only
     (`enemy_shot`), and switch **Monitoring** off. Leave **Monitorable**
     on. It needs no position: the script puts it in front of the fighter
     at each swing.
   - Give `SwingBox` a **CollisionShape2D** child named `Shape`: a new
     **RectangleShape2D** with **Size** (16, 20).
   - Add an **AudioStreamPlayer** child of `Fighter` named `DeflectSound`:
     **Stream** `sfx_deflect.wav`, **Bus** `SFX`.

   Save.
2. **The turret's hurtbox.** Open `turret.tscn`.
   - Add an **Area2D** child of `Turret` named `Hurtbox` and drag
     `scripts/hurtbox.gd` onto it. Set its **Collision > Layer** to 6 only
     (`enemy_hurt`) and switch its **Mask** off.
   - Give `Hurtbox` a **CollisionShape2D** child named `Shape`: a new
     **CircleShape2D** with **Radius** 8, and **Position** (0, −1).
   - Add two **AudioStreamPlayer** children of `Turret`: `HitSound`
     (**Stream** `sfx_turret_hit.wav`) and `DownSound` (**Stream**
     `sfx_turret_down.wav`), both on **Bus** `SFX`.

   Save.

**Code:** the shot learns to change sides. Replace everything in
`scripts/shot.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Shot
extends Area2D
## A turret's shot. It flies in a straight line and bursts on the first wall
## or hurtbox it touches. Knocked back by the fighter's swing, it changes
## sides: it stops looking for the fighter and looks for turrets.

const EFFECT := preload("res://scenes/effect.tscn")

## Flying speed, in pixels per second.
@export var speed := 90.0
## Seconds before a shot that has hit nothing is removed.
@export var life := 6.0
## The health a hit takes.
@export var damage := 1
## How much faster a knocked-back shot flies.
@export var knock_back_boost := 1.6

## Where the shot is heading, in pixels per second.
var velocity := Vector2.ZERO

@onready var _sprite: AnimatedSprite2D = $Sprite


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)


## Sends the shot off in a direction.
func launch(direction: Vector2) -> void:
	velocity = direction.normalized() * speed


## Sends the shot the given way, faster, and moves it from the enemy's side
## to the player's: off layer 7 (enemy_shot) and on to 8 (player_shot); its
## mask drops 5 (player_hurt) and takes 6 (enemy_hurt).
func knock_back(direction: Vector2) -> void:
	velocity = direction.normalized() * speed * knock_back_boost
	set_collision_layer_value(7, false)
	set_collision_layer_value(8, true)
	set_collision_mask_value(5, false)
	set_collision_mask_value(6, true)
	_sprite.play(&"player")


func _physics_process(delta: float) -> void:
	position += velocity * delta
	life -= delta
	if life <= 0.0:
		queue_free()


# Walls, pillars and crates are bodies on the walls layer.
func _on_body_entered(_body: Node2D) -> void:
	# Touching two things in one frame sends two signals: only the first
	# counts, and the shot is already on its way out for the second.
	if is_queued_for_deletion():
		return
	burst()


# A hurtbox is an area: the shot tells it about the hit.
func _on_area_entered(area: Area2D) -> void:
	if is_queued_for_deletion():
		return
	if area is Hurtbox:
		(area as Hurtbox).take_hit(damage)
		burst()


## Leaves a spark where the shot is, and removes the shot.
func burst() -> void:
	var spark := EFFECT.instantiate() as Effect
	spark.position = position
	get_parent().add_child(spark)
	spark.start(&"spark")
	queue_free()
```

The fighter gets the swing. Replace everything in `scripts/fighter.gd` with
this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Fighter
extends CharacterBody2D
## The fighter. The move actions walk them in eight directions, and they
## face the way they last moved. A hit on their hurtbox costs health, and for
## a moment after it nothing can hurt them. dodge is a short dash that shots
## pass through, and swing knocks back the shots in front of them.

## Emitted when the fighter's health changes, with the new health.
signal health_changed(health: int)
## Emitted when the fighter has no health left, after they have fallen.
signal knocked_out
## Emitted when a dodge starts (false) and when the next one is ready (true).
signal dodge_ready_changed(ready: bool)
## Emitted when the swing knocks a shot back.
signal deflected

const EFFECT := preload("res://scenes/effect.tscn")

## Walking speed, in pixels per second.
const SPEED := 80.0
## Seconds after a hit during which nothing hurts.
const UNTOUCHABLE_TIME := 1.0
## The dash: its speed in pixels per second, and how long it lasts.
const DODGE_SPEED := 220.0
const DODGE_TIME := 0.2
## Seconds from the start of a dodge during which shots pass through.
const DODGE_SAFE_TIME := 0.25
## Seconds from the start of a dodge until the next one.
const DODGE_COOLDOWN := 0.5
## The swing: how long it lasts, how long of that its hitbox is on, and how
## far in front of the fighter the hitbox's middle is, in pixels.
const SWING_TIME := 0.3
const SWING_HIT_TIME := 0.12
const SWING_REACH := 11.0
## The shadow's regions in arena_shadows.png: standing, and in the air.
const SHADOW_GROUND := Rect2(32, 0, 32, 16)
const SHADOW_AIR := Rect2(96, 0, 32, 16)

## The way the fighter faces: "down", "up", "left" or "right".
var facing := "down"

# Seconds of being untouchable left.
var _untouchable := 0.0
# True once the fighter is knocked out.
var _out := false
# The dash's direction, and the seconds of it, of safety and of cooldown left.
var _dodge_direction := Vector2.ZERO
var _dodge_left := 0.0
var _safe_left := 0.0
var _cooldown_left := 0.0
# The last way the fighter moved, one of eight directions: where a swing
# reaches and where it sends a shot.
var _aim := Vector2.DOWN
# Seconds of the swing and of its hitbox left.
var _swing_left := 0.0
var _swing_hit_left := 0.0

@onready var _layers: Array[AnimatedSprite2D] = [$Body, $Outfit, $Hair, $Band, $Bat]
@onready var _shadow: Sprite2D = $Shadow
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _swing_box: Area2D = $SwingBox
@onready var _dodge_sound: AudioStreamPlayer = $DodgeSound
@onready var _deflect_sound: AudioStreamPlayer = $DeflectSound
@onready var _hurt_sound: AudioStreamPlayer = $HurtSound
@onready var _knocked_out_sound: AudioStreamPlayer = $KnockedOutSound


func _ready() -> void:
	_hurtbox.hit.connect(_on_hurtbox_hit)
	_swing_box.area_entered.connect(_on_swing_box_area_entered)


func _physics_process(delta: float) -> void:
	if _out:
		return
	_count_down(delta)
	# Blink while untouchable. This comes before the returns below, so the
	# fighter blinks while dashing or swinging too.
	modulate.a = 0.4 if fmod(_untouchable, 0.2) > 0.1 else 1.0
	if _dodge_left > 0.0:
		# Mid-dash: the fighter can't steer.
		velocity = _dodge_direction * DODGE_SPEED
		move_and_slide()
		return
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	if Input.is_action_just_pressed(&"dodge") and _cooldown_left == 0.0:
		_start_dodge(direction)
		return
	velocity = direction * SPEED
	move_and_slide()

	if _swing_left > 0.0:
		# Mid-swing: the fighter can walk, but keeps facing the swing.
		return
	if direction != Vector2.ZERO:
		facing = _facing_for(direction)
		# The nearest of the eight directions, 45 degrees apart.
		_aim = Vector2.from_angle(snappedf(direction.angle(), TAU / 8.0))
	if Input.is_action_just_pressed(&"swing"):
		_start_swing()
		return
	# Every layer plays the same animation, so the doll stays in one piece.
	var animation := ("walk_" if direction != Vector2.ZERO else "idle_") + facing
	for layer in _layers:
		layer.play(animation)


## True while a hit would do nothing: just after a hit, or once knocked out.
func is_untouchable() -> bool:
	return _untouchable > 0.0 or _out


# Runs the timers down, and ends what each one times.
func _count_down(delta: float) -> void:
	_untouchable = maxf(_untouchable - delta, 0.0)
	if _dodge_left > 0.0:
		_dodge_left = maxf(_dodge_left - delta, 0.0)
		if _dodge_left == 0.0:
			_shadow.region_rect = SHADOW_GROUND
	if _safe_left > 0.0:
		_safe_left = maxf(_safe_left - delta, 0.0)
		if _safe_left == 0.0:
			_hurtbox.set_deferred(&"monitorable", true)
	if _cooldown_left > 0.0:
		_cooldown_left = maxf(_cooldown_left - delta, 0.0)
		if _cooldown_left == 0.0:
			dodge_ready_changed.emit(true)
	_swing_left = maxf(_swing_left - delta, 0.0)
	if _swing_hit_left > 0.0:
		_swing_hit_left = maxf(_swing_hit_left - delta, 0.0)
		if _swing_hit_left == 0.0:
			_swing_box.set_deferred(&"monitoring", false)


# Dashes the way the fighter is moving, or the way they face if they stand.
func _start_dodge(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		direction = _vector_for(facing)
	else:
		facing = _facing_for(direction)
	# A dodge cuts a swing short.
	_swing_left = 0.0
	_dodge_direction = direction.normalized()
	_dodge_left = DODGE_TIME
	_safe_left = DODGE_SAFE_TIME
	_cooldown_left = DODGE_COOLDOWN
	# Godot refuses to change an area inside a physics signal, such as a
	# shot's area_entered; set_deferred changes it at the end of the frame,
	# so this works wherever it is called from.
	_hurtbox.set_deferred(&"monitorable", false)
	dodge_ready_changed.emit(false)
	_shadow.region_rect = SHADOW_AIR
	_dodge_sound.play()
	for layer in _layers:
		layer.play("dodge_" + facing)
	var dust := EFFECT.instantiate() as Effect
	dust.position = position
	get_parent().add_child(dust)
	dust.start(&"dust")


# Swings the bat: the hitbox goes in front of the fighter, the way they
# aim, and looks for shots for a moment.
func _start_swing() -> void:
	_swing_left = SWING_TIME
	_swing_hit_left = SWING_HIT_TIME
	_swing_box.position = Vector2(0, -3) + _aim * SWING_REACH
	_swing_box.rotation = _aim.angle()
	_swing_box.set_deferred(&"monitoring", true)
	for layer in _layers:
		layer.play("swing_" + facing)


# The swing's hitbox masks enemy_shot, so every area it finds is a shot.
func _on_swing_box_area_entered(area: Area2D) -> void:
	if area is Shot:
		(area as Shot).knock_back(_aim)
		_deflect_sound.play()
		deflected.emit()


func _on_hurtbox_hit(damage: int) -> void:
	if is_untouchable():
		return
	Game.set_health(Game.health() - damage)
	health_changed.emit(Game.health())
	if Game.health() > 0:
		_untouchable = UNTOUCHABLE_TIME
		_hurt_sound.play()
	else:
		_fall()


# Plays the knock-out, then says so.
func _fall() -> void:
	_out = true
	modulate.a = 1.0
	_knocked_out_sound.play()
	for layer in _layers:
		layer.play(&"knocked_out")
	await _layers[0].animation_finished
	knocked_out.emit()


func _vector_for(way: String) -> Vector2:
	match way:
		"up":
			return Vector2.UP
		"left":
			return Vector2.LEFT
		"right":
			return Vector2.RIGHT
	return Vector2.DOWN


func _facing_for(direction: Vector2) -> String:
	if absf(direction.x) > absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"
```

And the turret takes hits. Replace everything in `scripts/turret.gd` with
this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Turret
extends StaticBody2D
## A turret. Its head follows the fighter, and each time its timer runs out
## it fires a shot at them. Knocked-back shots that reach its hurtbox damage
## it, and after enough of them it blows up and leaves a wreck.

## Emitted once, when the turret is destroyed.
signal destroyed

const SHOT := preload("res://scenes/shot.tscn")
const EFFECT := preload("res://scenes/effect.tscn")
## How far from the turret's middle a shot starts, in pixels.
const MUZZLE_DISTANCE := 8.0
## The base's frames in its "base" animation.
const BASE_INTACT := 0
const BASE_CRACKED := 1
const BASE_WRECK := 2

## The hits it takes to destroy the turret.
@export var hits := 3

# The way the head points.
var _aim := Vector2.DOWN
# Hits left before the turret is destroyed.
var _hits_left := 0

@onready var _base: AnimatedSprite2D = $Base
@onready var _head: AnimatedSprite2D = $Head
@onready var _flash: AnimatedSprite2D = $Flash
@onready var _muzzle: Marker2D = $Muzzle
@onready var _shape: CollisionShape2D = $Shape
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _fire_timer: Timer = $FireTimer
@onready var _shoot_sound: AudioStreamPlayer = $ShootSound
@onready var _hit_sound: AudioStreamPlayer = $HitSound
@onready var _down_sound: AudioStreamPlayer = $DownSound


func _ready() -> void:
	_hits_left = hits
	_fire_timer.timeout.connect(fire)
	_flash.animation_finished.connect(_flash.hide)
	_hurtbox.hit.connect(_on_hurtbox_hit)


func _physics_process(_delta: float) -> void:
	if is_destroyed():
		return
	# The fighter is found by their group, not by a path into the arena.
	var fighter := get_tree().get_first_node_in_group(&"fighter") as Node2D
	if fighter != null:
		aim_at(fighter.global_position)


## True once the turret has blown up.
func is_destroyed() -> bool:
	return _hits_left <= 0


## Turns the head towards a point.
func aim_at(point: Vector2) -> void:
	_aim = global_position.direction_to(point)
	# Eight head frames, east first and then clockwise: one every 45 degrees.
	_head.frame = posmod(roundi(_aim.angle() / (TAU / 8.0)), 8)
	_muzzle.position = _aim * MUZZLE_DISTANCE


## Fires one shot the way the head points.
func fire() -> void:
	var shots := get_tree().get_first_node_in_group(&"shots")
	if shots == null or is_destroyed():
		return
	var shot := SHOT.instantiate() as Shot
	shots.add_child(shot)
	shot.global_position = _muzzle.global_position
	shot.launch(_aim)
	# The flash is drawn at the barrel's tip, 11 pixels above the ground.
	_flash.position = Vector2(_aim.x * 11.0, _aim.y * 9.0 - 11.0)
	_flash.show()
	_flash.play(&"flash")
	_shoot_sound.play()


func _on_hurtbox_hit(damage: int) -> void:
	if is_destroyed():
		return
	_hits_left -= damage
	if _hits_left > 0:
		_base.frame = BASE_CRACKED
		_hit_sound.play()
	else:
		_blow_up()


# Leaves a wreck that nothing collides with.
func _blow_up() -> void:
	_fire_timer.stop()
	_base.frame = BASE_WRECK
	_head.hide()
	_flash.hide()
	# Shapes can't be switched off in the middle of a physics step.
	_shape.set_deferred(&"disabled", true)
	_hurtbox.set_deferred(&"monitorable", false)
	var blast := EFFECT.instantiate() as Effect
	blast.position = position
	get_parent().add_child(blast)
	blast.start(&"explosion")
	_down_sound.play()
	destroyed.emit()
```

**Why it works:** the swing's hitbox is an area that is switched off except
for the first 0.12 seconds of a swing. Its mask is `enemy_shot`, so the only
areas it can find are turrets' shots. `knock_back` turns the shot round and
then moves it between layers with `set_collision_layer_value` and
`set_collision_mask_value`: off `enemy_shot` and on to `player_shot`, and in
its mask `player_hurt` out and `enemy_hurt` in. It is the same shot with the
same script, but now the fighter's hurtbox is invisible to it and a turret's
is not. Nothing masks `player_shot`: a shot that has been knocked back can't
be knocked back again.

**Screenshot:** ![The fighter scene with SwingBox selected: SwingBox and its Shape are boxed in the Scene dock; in the Inspector, Monitoring, off, is boxed, and in the Collision section Layer, with nothing lit, and Mask, with only 7 lit, are boxed](../../docs/img/03/step-14.png)

**Checkpoint:** press **F5** and start a New Game.

1. Press **J** (or **X** on a controller): the fighter swings the bat the
   way they face.
2. Face the turret and swing just as a shot reaches you. It flies back,
   faster and blue, the way you last moved: there are eight directions, so
   move towards the turret first to aim at it.
3. A knocked-back shot that reaches the turret rings on it and cracks its
   base. The third blows it up and leaves a wreck that fires no more.
4. Swing too late and the shot hits you as before. Knocked-back shots fly
   through you without harm.

![The fighter in the pit, facing right just after a swing: the shot, now blue, flies away to the right over its shadow](../../docs/img/03/step-14-game.png)

![The turret on the balcony blowing up: a gold and orange blast over the wreck of its base](../../docs/img/03/step-14-game-wreck.png)

**If it goes wrong:** *the swing never knocks a shot back.* Select
`SwingBox`: its **Mask** must have 7 lit. If **Monitoring** is on in the
scene, the hitbox works all the time and
a shot is knocked back without a swing: switch it off.

**Solution:** [solutions/step-14/](solutions/step-14/)

### Step 15: Line of sight: RayCast2D and ShapeCast2D

**Goal:** make the turret hold its fire when a wall or a pillar is in the
way, and see why a ray alone isn't enough to decide that.

**Nodes and settings:**

1. Open `turret.tscn`. Add a **RayCast2D** child of `Turret` named `Sight`.
   Its **Collision Mask** is 1, `walls`, already: leave it.
2. Add a **ShapeCast2D** child of `Turret` named `Fit`: **Shape** a new
   **CircleShape2D** with **Radius** 3, the same as a shot's. Its
   **Collision Mask** is 1 already too.
3. Leave both **Target Position** values alone: the script aims the two
   casts at the fighter. Save.

**Code:** replace everything in `scripts/turret.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Turret
extends StaticBody2D
## A turret. Its head follows the fighter, and each time its timer runs out
## it fires a shot at them, if a shot would get there. Knocked-back shots
## that reach its hurtbox damage it, and after enough of them it blows up and
## leaves a wreck.

## Emitted once, when the turret is destroyed.
signal destroyed

const SHOT := preload("res://scenes/shot.tscn")
const EFFECT := preload("res://scenes/effect.tscn")
## How far from the turret's middle a shot starts, in pixels.
const MUZZLE_DISTANCE := 8.0
## The base's frames in its "base" animation.
const BASE_INTACT := 0
const BASE_CRACKED := 1
const BASE_WRECK := 2

## The hits it takes to destroy the turret.
@export var hits := 3

# The way the head points.
var _aim := Vector2.DOWN
# Hits left before the turret is destroyed.
var _hits_left := 0

@onready var _base: AnimatedSprite2D = $Base
@onready var _head: AnimatedSprite2D = $Head
@onready var _flash: AnimatedSprite2D = $Flash
@onready var _muzzle: Marker2D = $Muzzle
@onready var _shape: CollisionShape2D = $Shape
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _sight: RayCast2D = $Sight
@onready var _fit: ShapeCast2D = $Fit
@onready var _fire_timer: Timer = $FireTimer
@onready var _shoot_sound: AudioStreamPlayer = $ShootSound
@onready var _hit_sound: AudioStreamPlayer = $HitSound
@onready var _down_sound: AudioStreamPlayer = $DownSound


func _ready() -> void:
	_hits_left = hits
	_fire_timer.timeout.connect(_on_fire_timer_timeout)
	_flash.animation_finished.connect(_flash.hide)
	_hurtbox.hit.connect(_on_hurtbox_hit)


func _physics_process(_delta: float) -> void:
	if is_destroyed():
		return
	# The fighter is found by their group, not by a path into the arena.
	var fighter := get_tree().get_first_node_in_group(&"fighter") as Node2D
	if fighter != null:
		aim_at(fighter.global_position)


## True once the turret has blown up.
func is_destroyed() -> bool:
	return _hits_left <= 0


## Turns the head towards a point.
func aim_at(point: Vector2) -> void:
	_aim = global_position.direction_to(point)
	# Eight head frames, east first and then clockwise: one every 45 degrees.
	_head.frame = posmod(roundi(_aim.angle() / (TAU / 8.0)), 8)
	_muzzle.position = _aim * MUZZLE_DISTANCE
	# Both casts reach from the turret to the point.
	_sight.target_position = to_local(point)
	_fit.target_position = to_local(point)


## True if no wall is on the straight line to the point the turret aims at.
## A line has no width, so this alone would let a shot clip a corner.
func can_see() -> bool:
	_sight.force_raycast_update()
	return not _sight.is_colliding()


## True if a shot, a circle 6 pixels across, would reach the point the
## turret aims at without touching a wall.
func shot_fits() -> bool:
	_fit.force_shapecast_update()
	return not _fit.is_colliding()


func _on_fire_timer_timeout() -> void:
	if shot_fits():
		fire()


## Fires one shot the way the head points.
func fire() -> void:
	var shots := get_tree().get_first_node_in_group(&"shots")
	if shots == null or is_destroyed():
		return
	var shot := SHOT.instantiate() as Shot
	shots.add_child(shot)
	shot.global_position = _muzzle.global_position
	shot.launch(_aim)
	# The flash is drawn at the barrel's tip, 11 pixels above the ground.
	_flash.position = Vector2(_aim.x * 11.0, _aim.y * 9.0 - 11.0)
	_flash.show()
	_flash.play(&"flash")
	_shoot_sound.play()


func _on_hurtbox_hit(damage: int) -> void:
	if is_destroyed():
		return
	_hits_left -= damage
	if _hits_left > 0:
		_base.frame = BASE_CRACKED
		_hit_sound.play()
	else:
		_blow_up()


# Leaves a wreck that nothing collides with.
func _blow_up() -> void:
	_fire_timer.stop()
	_base.frame = BASE_WRECK
	_head.hide()
	_flash.hide()
	# Shapes can't be switched off in the middle of a physics step.
	_shape.set_deferred(&"disabled", true)
	_hurtbox.set_deferred(&"monitorable", false)
	var blast := EFFECT.instantiate() as Effect
	blast.position = position
	get_parent().add_child(blast)
	blast.start(&"explosion")
	_down_sound.play()
	destroyed.emit()
```

**Why it works:** a RayCast2D asks what a line from one point to another
hits first. A line has no width, so it can slip past a pillar's edge where a
shot six pixels across would clip it. A ShapeCast2D asks the same question
for a whole shape swept along the line: given the shot's own circle, it says
whether the shot would arrive. Both mask `walls` only. They must not mask
`ledges`: a ray or a cast hits a one-way shape from either side, so a ledge
between the turret and the fighter would blind it.

**Screenshot:** ![The turret scene with Fit selected: Sight and Fit are boxed in the Scene dock; in the Inspector, Shape, a CircleShape2D, and Collision Mask, with only 1 lit, are boxed](../../docs/img/03/step-15.png)

**Checkpoint:** press **F5** and start a New Game, with **Visible Collision
Shapes** on. The two casts are now drawn from the turret towards the
fighter, and turn red while something is in their way.

1. Stand in the open: the turret fires as before.
2. Stand straight behind the left pillar, seen from the turret: it stops
   firing.
3. Step sideways until you can just see the turret past the pillar's edge.
   The turret still holds its fire: a shot would clip the pillar.
4. To see what the ray alone would do, change `if shot_fits():` to
   `if can_see():` in `_on_fire_timer_timeout`, and stand in the same place:
   the turret fires and the shot bursts on the pillar. Change it back.

![The arena with collision shapes shown: a red line runs from the turret on the balcony past the left pillar's edge to the fighter standing just behind it; no shot is in flight](../../docs/img/03/step-15-game.png)

**If it goes wrong:** *the turret never fires, even in the open.* `Fit`
masks something that is always in its way. If its **Collision Mask** has 2,
`fighter`, the cast ends on the fighter it aims at and always touches them.
The mask must be 1 only. (The turret's own body never counts: a cast's
**Exclude Parent** is on.)

**Solution:** [solutions/step-15/](solutions/step-15/)

### Step 16: Three turret kinds

**Goal:** describe a kind of turret in a resource file, and make three: red
aims one shot, blue fires a spread of three, and green sweeps a laser beam.

**Nodes and settings:**

1. **The data script.** Make a script on its own: right-click `scripts`,
   **Create New > Script...**, **Inherits** `Resource`, **Path**
   `res://scripts/turret_data.gd`. Replace its contents with the code
   below and save it.
2. **Three data files.** In the FileSystem dock, make a folder named `data`.
   Right-click it, choose **Create New > Resource...**, pick **TurretData**
   and save it as `turret_red.tres`. Select the file: the Inspector shows
   the script's properties. Make three files with these values:

   | File | Kind | Frames | Hits | Fire Every | Shot Speed | Volley | Spread | Laser |
   | --- | --- | --- | --- | --- | --- | --- | --- | --- |
   | `turret_red.tres` | `red` | `arena_turret_red.tres` | 3 | 1.4 | 90 | 1 | 0 | off |
   | `turret_blue.tres` | `blue` | `arena_turret_blue.tres` | 4 | 2.0 | 80 | 3 | 20 | off |
   | `turret_green.tres` | `green` | `arena_turret_green.tres` | 4 | 3.0 | 90 | 1 | 0 | on |

   Press **Ctrl+S** after each.
3. **The laser's nodes.** Open `turret.tscn` and add these children of
   `Turret`:

   | Node | Type | Settings |
   | --- | --- | --- |
   | `Laser` | RayCast2D | Enabled off; Collision Mask 1 and 5 (`walls`, `player_hurt`); Collide With > Areas on |
   | `Warning` | Line2D | Width 1; Default Color `f27e73`; Visible off; Ordering > Z Index 1 |
   | `Beam` | Line2D | Width 8; Texture `assets/art/arena_laser.png`; Texture Mode Tile; Texture > Repeat Enabled; Visible off; Ordering > Z Index 1 |
   | `WarnSound` | AudioStreamPlayer | Stream `sfx_laser_warn.wav`, Bus `SFX` |
   | `LaserSound` | AudioStreamPlayer | Stream `sfx_laser.wav`, Bus `SFX` |

4. Replace `scripts/turret.gd` with the code below and save it. Select
   `Turret`: it has a new **Data** property. Drag `data/turret_red.tres`
   onto it. Save the scene.

**Code:** replace everything in `scripts/turret_data.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name TurretData
extends Resource
## What makes one kind of turret different from another. Each kind is a
## .tres file in data/ that a turret's Data points at.

## The kind's name: "red", "blue" or "green".
@export var kind := "red"
## Its animations: one of the arena_turret_<colour>.tres files.
@export var frames: SpriteFrames
## The knocked-back shots it takes to destroy it.
@export var hits := 3
## Seconds from one volley, or one beam, to the next.
@export var fire_every := 1.4
## A shot's speed, in pixels per second.
@export var shot_speed := 90.0
## The shots in a volley, and the angle between two neighbours, in degrees.
@export var volley := 1
@export var spread := 0.0
## True for a turret that fires a laser beam, not shots.
@export var laser := false
```

And replace everything in `scripts/turret.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Turret
extends StaticBody2D
## A turret. Its Data says which kind it is. Its head follows the fighter,
## and each time its timer runs out it fires at them, if a shot would get
## there: one shot, a spread of shots, or a sweeping laser beam.
## Knocked-back shots that reach its hurtbox damage it, and after enough of
## them it blows up and leaves a wreck.

## Emitted once, when the turret is destroyed.
signal destroyed

const SHOT := preload("res://scenes/shot.tscn")
const EFFECT := preload("res://scenes/effect.tscn")
## How far from the turret's middle a shot starts, in pixels.
const MUZZLE_DISTANCE := 8.0
## The base's frames in its "base" animation.
const BASE_INTACT := 0
const BASE_CRACKED := 1
const BASE_WRECK := 2
## The laser: seconds of thin warning line, seconds of beam, the angle the
## beam sweeps through in degrees, and how far it reaches in pixels.
const LASER_WARN_TIME := 0.8
const LASER_BEAM_TIME := 1.0
const LASER_SWEEP := 60.0
const LASER_REACH := 400.0
## How high above the ground the barrel is, in pixels: beams are drawn there.
const BARREL_HEIGHT := 11.0

## The kind of turret this is.
@export var data: TurretData

# The way the head points.
var _aim := Vector2.DOWN
# Hits left before the turret is destroyed.
var _hits_left := 0
# The laser: seconds of warning and of beam left, the angle the sweep starts
# from, and whether this beam has already hurt someone.
var _warn_left := 0.0
var _beam_left := 0.0
var _sweep_from := 0.0
var _beam_has_hit := false

@onready var _base: AnimatedSprite2D = $Base
@onready var _head: AnimatedSprite2D = $Head
@onready var _flash: AnimatedSprite2D = $Flash
@onready var _muzzle: Marker2D = $Muzzle
@onready var _shape: CollisionShape2D = $Shape
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _sight: RayCast2D = $Sight
@onready var _fit: ShapeCast2D = $Fit
@onready var _laser: RayCast2D = $Laser
@onready var _warning: Line2D = $Warning
@onready var _beam: Line2D = $Beam
@onready var _fire_timer: Timer = $FireTimer
@onready var _shoot_sound: AudioStreamPlayer = $ShootSound
@onready var _hit_sound: AudioStreamPlayer = $HitSound
@onready var _down_sound: AudioStreamPlayer = $DownSound
@onready var _warn_sound: AudioStreamPlayer = $WarnSound
@onready var _laser_sound: AudioStreamPlayer = $LaserSound


func _ready() -> void:
	# Everything that differs between kinds comes from the data.
	for sprite: AnimatedSprite2D in [_base, _head, _flash]:
		sprite.sprite_frames = data.frames
	_hits_left = data.hits
	_fire_timer.wait_time = data.fire_every
	_fire_timer.timeout.connect(_on_fire_timer_timeout)
	_flash.animation_finished.connect(_flash.hide)
	_hurtbox.hit.connect(_on_hurtbox_hit)


func _physics_process(delta: float) -> void:
	if is_destroyed():
		return
	if is_firing_laser():
		_run_laser(delta)
		return
	# The fighter is found by their group, not by a path into the arena.
	var fighter := get_tree().get_first_node_in_group(&"fighter") as Node2D
	if fighter != null:
		aim_at(fighter.global_position)


## True once the turret has blown up.
func is_destroyed() -> bool:
	return _hits_left <= 0


## True from the laser's warning line until its beam ends.
func is_firing_laser() -> bool:
	return _warn_left > 0.0 or _beam_left > 0.0


## Turns the head towards a point.
func aim_at(point: Vector2) -> void:
	_point(global_position.direction_to(point))
	# Both casts reach from the turret to the point.
	_sight.target_position = to_local(point)
	_fit.target_position = to_local(point)


## True if no wall is on the straight line to the point the turret aims at.
## A line has no width, so this alone would let a shot clip a corner.
func can_see() -> bool:
	_sight.force_raycast_update()
	return not _sight.is_colliding()


## True if a shot, a circle 6 pixels across, would reach the point the
## turret aims at without touching a wall.
func shot_fits() -> bool:
	_fit.force_shapecast_update()
	return not _fit.is_colliding()


## Fires the way the head points: a volley of shots, or the laser.
func fire() -> void:
	if is_destroyed():
		return
	if data.laser:
		_start_laser()
		return
	var shots := get_tree().get_first_node_in_group(&"shots")
	if shots == null:
		return
	for i in data.volley:
		# The volley fans out evenly either side of the aim.
		var angle := deg_to_rad(data.spread) * (i - (data.volley - 1) / 2.0)
		var shot := SHOT.instantiate() as Shot
		shot.speed = data.shot_speed
		shots.add_child(shot)
		shot.global_position = _muzzle.global_position
		shot.launch(_aim.rotated(angle))
	# The flash is drawn at the barrel's tip.
	_flash.position = Vector2(_aim.x * 11.0, _aim.y * 9.0 - BARREL_HEIGHT)
	_flash.show()
	_flash.play(&"flash")
	_shoot_sound.play()


# Points the head, and the muzzle with it, along a direction.
func _point(direction: Vector2) -> void:
	_aim = direction
	# Eight head frames, east first and then clockwise: one every 45 degrees.
	_head.frame = posmod(roundi(_aim.angle() / (TAU / 8.0)), 8)
	_muzzle.position = _aim * MUZZLE_DISTANCE


func _on_fire_timer_timeout() -> void:
	# A beam needs only a line of sight; a shot has to fit.
	var clear := can_see() if data.laser else shot_fits()
	if clear:
		fire()


# The laser sweeps across where the fighter is now, starting to one side.
func _start_laser() -> void:
	_sweep_from = _aim.angle() - deg_to_rad(LASER_SWEEP) / 2.0
	_warn_left = LASER_WARN_TIME
	_beam_has_hit = false
	_point(Vector2.from_angle(_sweep_from))
	_warn_sound.play()


# One physics frame of the laser: the thin warning line, then the beam.
func _run_laser(delta: float) -> void:
	if _warn_left > 0.0:
		_warn_left = maxf(_warn_left - delta, 0.0)
		_warning.show()
		_draw_line(_warning, _cast_laser())
		if _warn_left == 0.0:
			_warning.hide()
			_beam_left = LASER_BEAM_TIME
			_laser_sound.play()
		return
	_beam_left = maxf(_beam_left - delta, 0.0)
	var swept := 1.0 - _beam_left / LASER_BEAM_TIME
	_point(Vector2.from_angle(_sweep_from + deg_to_rad(LASER_SWEEP) * swept))
	_beam.show()
	_draw_line(_beam, _cast_laser())
	# The ray masks walls and player_hurt, so an area it finds is the
	# fighter's hurtbox. A ray finds an area even when its Monitorable is
	# off, so ask: a dodging fighter's hurtbox is off, and the beam passes.
	var hurtbox := _laser.get_collider() as Hurtbox
	if hurtbox != null and hurtbox.monitorable and not _beam_has_hit:
		hurtbox.take_hit(1)
		_beam_has_hit = true
	if _beam_left == 0.0:
		_beam.hide()


# Casts the laser's ray from the muzzle along the aim, and returns where it
# ends, in the turret's own coordinates: the first thing hit, or its reach.
func _cast_laser() -> Vector2:
	_laser.position = _muzzle.position
	_laser.target_position = _aim * LASER_REACH
	_laser.force_raycast_update()
	if _laser.is_colliding():
		return to_local(_laser.get_collision_point())
	return _laser.position + _laser.target_position


# Draws a line from the barrel's tip to a point on the ground, lifted to
# the barrel's height.
func _draw_line(line: Line2D, to: Vector2) -> void:
	var lift := Vector2(0, -BARREL_HEIGHT)
	line.points = PackedVector2Array([_muzzle.position + lift, to + lift])


func _on_hurtbox_hit(damage: int) -> void:
	if is_destroyed():
		return
	_hits_left -= damage
	if _hits_left > 0:
		_base.frame = BASE_CRACKED
		_hit_sound.play()
	else:
		_blow_up()


# Leaves a wreck that nothing collides with.
func _blow_up() -> void:
	_fire_timer.stop()
	_warn_left = 0.0
	_beam_left = 0.0
	_base.frame = BASE_WRECK
	for part: CanvasItem in [_head, _flash, _warning, _beam]:
		part.hide()
	# Shapes can't be switched off in the middle of a physics step.
	_shape.set_deferred(&"disabled", true)
	_hurtbox.set_deferred(&"monitorable", false)
	var blast := EFFECT.instantiate() as Effect
	blast.position = position
	get_parent().add_child(blast)
	blast.start(&"explosion")
	_down_sound.play()
	destroyed.emit()
```

**Why it works:** a custom Resource is a script whose exported properties
are saved in a file. The turret scene and script stay as one; what differs
between kinds is data the turret reads in `_ready`. The laser is a
RayCast2D with **Collide With > Areas** on and `player_hurt` in its mask, so
it stops at the first wall *or* at the fighter's hurtbox, and a Line2D is
drawn to where it stops. A ray finds an area even when its Monitorable is
off, unlike a shot; so the turret checks `monitorable` itself, and a
dodging fighter passes through the beam.

**Screenshot:** ![The Inspector showing data/turret_blue.tres, selected and boxed in the FileSystem dock: Kind blue, Frames arena_turret_blue.tres, Hits 4, Fire Every 2, Shot Speed 80, Volley 3, Spread 20 and Laser off, each boxed](../../docs/img/03/step-16.png)

The turret's new nodes and its Data:

![The turret scene with Turret selected: Laser, Warning and Beam are boxed in the Scene dock, and in the Inspector Data, set to turret_red.tres, is boxed](../../docs/img/03/step-16-turret.png)

**Checkpoint:** press **F5** and start a New Game: the red turret behaves as
before. Then try the other two. In `arena.tscn`, select `Turret` and drag a
data file onto its **Data**:

1. `turret_blue.tres`: a blue turret fires three shots at once, fanned 20°
   apart, every two seconds. It takes four knocked-back shots.
2. `turret_green.tres`: a green turret shows a thin red line for 0.8
   seconds, then a green beam that sweeps across where you stood, for one
   second. The beam stops at walls and pillars. Touching it costs one
   health, once per beam; dodge through it and it costs nothing. A swing
   does nothing to it.
3. Click the circular arrow beside **Data** to put the red turret back, and
   save.

![A green turret on the balcony sweeping its beam across the pit beside the fighter, while a blue turret on the right terrace fires a fan of three shots](../../docs/img/03/step-16-game.png)

**If it goes wrong:** *the game stops in `turret.gd` with `Invalid access
to property or key 'frames' on a base object of type 'Nil'`.* A turret has
no **Data**. Open `turret.tscn`, select `Turret` and drag
`data/turret_red.tres` onto **Data**.

**Solution:** [solutions/step-16/](solutions/step-16/)

### Step 17: Crates and pots

**Goal:** add crates that shots break and that give cover, pots that only
the bat breaks, and hearts that some pots leave behind.

**Nodes and settings:**

1. **Two scripts.** Make `res://scripts/breakable.gd` (**Inherits**
   `StaticBody2D`) and `res://scripts/heart.gd` (**Inherits** `Area2D`),
   and put the code below in each.
2. **The crate scene.** New scene: **Other Node**, **StaticBody2D**, rename
   it `Crate`, and drag `scripts/breakable.gd` onto it. Its **Collision >
   Layer** is 1, `walls`, already; switch its **Mask** off. Add:

   | Node | Type | Settings |
   | --- | --- | --- |
   | `Shadow` | Sprite2D | Texture `arena_shadows.png`, Region Rect (64, 0, 32, 16) |
   | `Sprite` | Sprite2D | Texture `arena_props_day.png`, Offset (0, −16), Animation > Hframes 6, Vframes 4, Frame 12 |
   | `Shape` | CollisionShape2D | a new RectangleShape2D, Size (16, 10); Position (0, −5) |
   | `BreakSound` | AudioStreamPlayer | Stream `sfx_break.wav`, Bus `SFX` |

   The script's own properties already suit a crate: **Hits** 3, **Frame
   Whole** 12, **Frame Cracked** 13, **Frame Broken** 14 and **Debris**
   `debris_crate`. Save it as `res://scenes/crate.tscn`.
3. **The pot scene.** In the FileSystem dock, right-click `crate.tscn`,
   choose **Duplicate...** and name the copy `pot.tscn`. Open it and
   change:
   - the root's name to `Pot`, its **Collision > Layer** to 10 only
     (`props`), **Hits** to 2, **Frame Whole** to 0, **Frame Cracked** to 6,
     **Frame Broken** to 7 and **Debris** to `debris_pot`;
   - `Shadow`'s **Region > Rect** to (0, 0, 32, 16);
   - `Sprite`'s **Frame** to 0;
   - `Shape`: a new **CircleShape2D** with **Radius** 5, and **Position**
     (0, −3).
4. **The heart scene.** New scene: **Other Node**, **Area2D**, rename it
   `Heart`, and drag `scripts/heart.gd` onto it. Set **Collision > Layer**
   to 9 only (`pickups`) and **Mask** to 2 only (`fighter`). Add:

   | Node | Type | Settings |
   | --- | --- | --- |
   | `Shadow` | Sprite2D | Texture `arena_shadows.png`, Region Rect (0, 0, 32, 16) |
   | `Sprite` | AnimatedSprite2D | Sprite Frames `arena_effects.tres`, Animation `heart`, Autoplay `heart`, Offset (0, −8) |
   | `Shape` | CollisionShape2D | a new CircleShape2D, Radius 6; Position (0, −3) |

   Save it as `res://scenes/heart.tscn`.
5. **The fighter.** Open `fighter.tscn`. Select `SwingBox` and add 10
   (`props`) to its **Mask**, which now has 7 and 10. Add an
   **AudioStreamPlayer** child of `Fighter` named `HealSound`: **Stream**
   `sfx_heart.wav`, **Bus** `SFX`. Save.
6. **Into the arena.** Open `arena.tscn` and drag the scenes onto `Actors`:

   | Node | Scene | Position | Other settings |
   | --- | --- | --- | --- |
   | `CrateTop` | `crate.tscn` | (160, 88) | |
   | `CrateLeft` | `crate.tscn` | (136, 136) | |
   | `CrateRight` | `crate.tscn` | (184, 136) | |
   | `PotTopLeft` | `pot.tscn` | (76, 74) | Drop: `heart.tscn` |
   | `PotTopRight` | `pot.tscn` | (244, 74) | Frame Whole 1, Frame Cracked 8, Frame Broken 9 |
   | `PotBottomLeft` | `pot.tscn` | (112, 140) | Frame Whole 2, Frame Cracked 10, Frame Broken 11 |
   | `PotBottomRight` | `pot.tscn` | (208, 140) | Frame Whole 1, Frame Cracked 8, Frame Broken 9; Drop: `heart.tscn` |

   The three frames choose the pot's colour: clay, teal or purple. In the
   editor every pot looks like the clay one; the game shows each in its own
   colour. Save.

**Code:** replace everything in `scripts/breakable.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Breakable
extends StaticBody2D
## Something that breaks after enough hits: a crate or a pot. Its Sprite's
## frame shows the damage, and it can leave something behind, such as a
## heart.

## Emitted once, when it breaks.
signal broken

const EFFECT := preload("res://scenes/effect.tscn")

## The hits it takes to break it.
@export var hits := 3
## The Sprite's frame when it is whole, damaged and broken.
@export var frame_whole := 12
@export var frame_cracked := 13
@export var frame_broken := 14
## The arena_effects animation to play as it breaks.
@export var debris: StringName = &"debris_crate"
## A scene to leave behind when it breaks, or nothing.
@export var drop: PackedScene

# Hits left before it breaks.
var _hits_left := 0

@onready var _sprite: Sprite2D = $Sprite
@onready var _shadow: Sprite2D = $Shadow
@onready var _shape: CollisionShape2D = $Shape
@onready var _break_sound: AudioStreamPlayer = $BreakSound


func _ready() -> void:
	_hits_left = hits
	_sprite.frame = frame_whole


## True once it has broken.
func is_broken() -> bool:
	return _hits_left <= 0


## Called by whatever hits it: a shot, or the fighter's swing.
func take_hit(damage: int) -> void:
	if is_broken():
		return
	_hits_left -= damage
	if _hits_left > 0:
		_sprite.frame = frame_cracked
		return
	_sprite.frame = frame_broken
	_shadow.hide()
	# Shapes can't be switched off in the middle of a physics step.
	_shape.set_deferred(&"disabled", true)
	_break_sound.play()
	var bits := EFFECT.instantiate() as Effect
	bits.position = position
	get_parent().add_child(bits)
	bits.start(debris)
	if drop != null:
		var thing := drop.instantiate() as Node2D
		thing.position = position
		# A new area can't join the tree in the middle of a physics step.
		get_parent().add_child.call_deferred(thing)
	broken.emit()
```

Replace everything in `scripts/heart.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Area2D
## A heart. It masks the fighter layer, so the only body that can enter it
## is the fighter, who gets one health back.

const EFFECT := preload("res://scenes/effect.tscn")

## The health it gives.
@export var health := 1


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is Fighter:
		(body as Fighter).heal(health)
		var sparkle := EFFECT.instantiate() as Effect
		sparkle.position = position
		get_parent().add_child(sparkle)
		sparkle.start(&"sparkle")
		queue_free()
```

A shot tells a crate about the hit. Replace everything in `scripts/shot.gd`
with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Shot
extends Area2D
## A turret's shot. It flies in a straight line and bursts on the first wall
## or hurtbox it touches. Knocked back by the fighter's swing, it changes
## sides: it stops looking for the fighter and looks for turrets.

const EFFECT := preload("res://scenes/effect.tscn")

## Flying speed, in pixels per second.
@export var speed := 90.0
## Seconds before a shot that has hit nothing is removed.
@export var life := 6.0
## The health a hit takes.
@export var damage := 1
## How much faster a knocked-back shot flies.
@export var knock_back_boost := 1.6

## Where the shot is heading, in pixels per second.
var velocity := Vector2.ZERO

@onready var _sprite: AnimatedSprite2D = $Sprite


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)


## Sends the shot off in a direction.
func launch(direction: Vector2) -> void:
	velocity = direction.normalized() * speed


## Sends the shot the given way, faster, and moves it from the enemy's side
## to the player's: off layer 7 (enemy_shot) and on to 8 (player_shot); its
## mask drops 5 (player_hurt) and takes 6 (enemy_hurt).
func knock_back(direction: Vector2) -> void:
	velocity = direction.normalized() * speed * knock_back_boost
	set_collision_layer_value(7, false)
	set_collision_layer_value(8, true)
	set_collision_mask_value(5, false)
	set_collision_mask_value(6, true)
	_sprite.play(&"player")


func _physics_process(delta: float) -> void:
	position += velocity * delta
	life -= delta
	if life <= 0.0:
		queue_free()


# Walls, pillars and crates are bodies on the walls layer. A crate takes
# the hit.
func _on_body_entered(body: Node2D) -> void:
	# Touching two things in one frame sends two signals: only the first
	# counts, and the shot is already on its way out for the second.
	if is_queued_for_deletion():
		return
	if body is Breakable:
		(body as Breakable).take_hit(damage)
	burst()


# A hurtbox is an area: the shot tells it about the hit.
func _on_area_entered(area: Area2D) -> void:
	if is_queued_for_deletion():
		return
	if area is Hurtbox:
		(area as Hurtbox).take_hit(damage)
		burst()


## Leaves a spark where the shot is, and removes the shot.
func burst() -> void:
	var spark := EFFECT.instantiate() as Effect
	spark.position = position
	get_parent().add_child(spark)
	spark.start(&"spark")
	queue_free()
```

And the fighter's swing breaks pots, and a heart heals. Replace everything
in `scripts/fighter.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Fighter
extends CharacterBody2D
## The fighter. The move actions walk them in eight directions, and they
## face the way they last moved. A hit on their hurtbox costs health, and for
## a moment after it nothing can hurt them. dodge is a short dash that shots
## pass through, and swing knocks back the shots in front of them and
## breaks pots.

## Emitted when the fighter's health changes, with the new health.
signal health_changed(health: int)
## Emitted when the fighter has no health left, after they have fallen.
signal knocked_out
## Emitted when a dodge starts (false) and when the next one is ready (true).
signal dodge_ready_changed(ready: bool)
## Emitted when the swing knocks a shot back.
signal deflected

const EFFECT := preload("res://scenes/effect.tscn")

## Walking speed, in pixels per second.
const SPEED := 80.0
## Seconds after a hit during which nothing hurts.
const UNTOUCHABLE_TIME := 1.0
## The dash: its speed in pixels per second, and how long it lasts.
const DODGE_SPEED := 220.0
const DODGE_TIME := 0.2
## Seconds from the start of a dodge during which shots pass through.
const DODGE_SAFE_TIME := 0.25
## Seconds from the start of a dodge until the next one.
const DODGE_COOLDOWN := 0.5
## The swing: how long it lasts, how long of that its hitbox is on, and how
## far in front of the fighter the hitbox's middle is, in pixels.
const SWING_TIME := 0.3
const SWING_HIT_TIME := 0.12
const SWING_REACH := 11.0
## The shadow's regions in arena_shadows.png: standing, and in the air.
const SHADOW_GROUND := Rect2(32, 0, 32, 16)
const SHADOW_AIR := Rect2(96, 0, 32, 16)

## The way the fighter faces: "down", "up", "left" or "right".
var facing := "down"

# Seconds of being untouchable left.
var _untouchable := 0.0
# True once the fighter is knocked out.
var _out := false
# The dash's direction, and the seconds of it, of safety and of cooldown left.
var _dodge_direction := Vector2.ZERO
var _dodge_left := 0.0
var _safe_left := 0.0
var _cooldown_left := 0.0
# The last way the fighter moved, one of eight directions: where a swing
# reaches and where it sends a shot.
var _aim := Vector2.DOWN
# Seconds of the swing and of its hitbox left.
var _swing_left := 0.0
var _swing_hit_left := 0.0

@onready var _layers: Array[AnimatedSprite2D] = [$Body, $Outfit, $Hair, $Band, $Bat]
@onready var _shadow: Sprite2D = $Shadow
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _swing_box: Area2D = $SwingBox
@onready var _dodge_sound: AudioStreamPlayer = $DodgeSound
@onready var _deflect_sound: AudioStreamPlayer = $DeflectSound
@onready var _heal_sound: AudioStreamPlayer = $HealSound
@onready var _hurt_sound: AudioStreamPlayer = $HurtSound
@onready var _knocked_out_sound: AudioStreamPlayer = $KnockedOutSound


func _ready() -> void:
	_hurtbox.hit.connect(_on_hurtbox_hit)
	_swing_box.area_entered.connect(_on_swing_box_area_entered)
	_swing_box.body_entered.connect(_on_swing_box_body_entered)


func _physics_process(delta: float) -> void:
	if _out:
		return
	_count_down(delta)
	# Blink while untouchable. This comes before the returns below, so the
	# fighter blinks while dashing or swinging too.
	modulate.a = 0.4 if fmod(_untouchable, 0.2) > 0.1 else 1.0
	if _dodge_left > 0.0:
		# Mid-dash: the fighter can't steer.
		velocity = _dodge_direction * DODGE_SPEED
		move_and_slide()
		return
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	if Input.is_action_just_pressed(&"dodge") and _cooldown_left == 0.0:
		_start_dodge(direction)
		return
	velocity = direction * SPEED
	move_and_slide()

	if _swing_left > 0.0:
		# Mid-swing: the fighter can walk, but keeps facing the swing.
		return
	if direction != Vector2.ZERO:
		facing = _facing_for(direction)
		# The nearest of the eight directions, 45 degrees apart.
		_aim = Vector2.from_angle(snappedf(direction.angle(), TAU / 8.0))
	if Input.is_action_just_pressed(&"swing"):
		_start_swing()
		return
	# Every layer plays the same animation, so the doll stays in one piece.
	var animation := ("walk_" if direction != Vector2.ZERO else "idle_") + facing
	for layer in _layers:
		layer.play(animation)


## Gives health back, up to full.
func heal(amount: int) -> void:
	Game.set_health(Game.health() + amount)
	health_changed.emit(Game.health())
	_heal_sound.play()


## True while a hit would do nothing: just after a hit, or once knocked out.
func is_untouchable() -> bool:
	return _untouchable > 0.0 or _out


# Runs the timers down, and ends what each one times.
func _count_down(delta: float) -> void:
	_untouchable = maxf(_untouchable - delta, 0.0)
	if _dodge_left > 0.0:
		_dodge_left = maxf(_dodge_left - delta, 0.0)
		if _dodge_left == 0.0:
			_shadow.region_rect = SHADOW_GROUND
	if _safe_left > 0.0:
		_safe_left = maxf(_safe_left - delta, 0.0)
		if _safe_left == 0.0:
			_hurtbox.set_deferred(&"monitorable", true)
	if _cooldown_left > 0.0:
		_cooldown_left = maxf(_cooldown_left - delta, 0.0)
		if _cooldown_left == 0.0:
			dodge_ready_changed.emit(true)
	_swing_left = maxf(_swing_left - delta, 0.0)
	if _swing_hit_left > 0.0:
		_swing_hit_left = maxf(_swing_hit_left - delta, 0.0)
		if _swing_hit_left == 0.0:
			_swing_box.set_deferred(&"monitoring", false)


# Dashes the way the fighter is moving, or the way they face if they stand.
func _start_dodge(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		direction = _vector_for(facing)
	else:
		facing = _facing_for(direction)
	# A dodge cuts a swing short.
	_swing_left = 0.0
	_dodge_direction = direction.normalized()
	_dodge_left = DODGE_TIME
	_safe_left = DODGE_SAFE_TIME
	_cooldown_left = DODGE_COOLDOWN
	# Godot refuses to change an area inside a physics signal, such as a
	# shot's area_entered; set_deferred changes it at the end of the frame,
	# so this works wherever it is called from.
	_hurtbox.set_deferred(&"monitorable", false)
	dodge_ready_changed.emit(false)
	_shadow.region_rect = SHADOW_AIR
	_dodge_sound.play()
	for layer in _layers:
		layer.play("dodge_" + facing)
	var dust := EFFECT.instantiate() as Effect
	dust.position = position
	get_parent().add_child(dust)
	dust.start(&"dust")


# Swings the bat: the hitbox goes in front of the fighter, the way they
# aim, and looks for shots for a moment.
func _start_swing() -> void:
	_swing_left = SWING_TIME
	_swing_hit_left = SWING_HIT_TIME
	_swing_box.position = Vector2(0, -3) + _aim * SWING_REACH
	_swing_box.rotation = _aim.angle()
	_swing_box.set_deferred(&"monitoring", true)
	for layer in _layers:
		layer.play("swing_" + facing)


# The swing's hitbox masks enemy_shot, so every area it finds is a shot.
func _on_swing_box_area_entered(area: Area2D) -> void:
	if area is Shot:
		(area as Shot).knock_back(_aim)
		_deflect_sound.play()
		deflected.emit()


# It masks props too, so every body it finds is a pot.
func _on_swing_box_body_entered(body: Node2D) -> void:
	if body is Breakable:
		(body as Breakable).take_hit(1)


func _on_hurtbox_hit(damage: int) -> void:
	if is_untouchable():
		return
	Game.set_health(Game.health() - damage)
	health_changed.emit(Game.health())
	if Game.health() > 0:
		_untouchable = UNTOUCHABLE_TIME
		_hurt_sound.play()
	else:
		_fall()


# Plays the knock-out, then says so.
func _fall() -> void:
	_out = true
	modulate.a = 1.0
	_knocked_out_sound.play()
	for layer in _layers:
		layer.play(&"knocked_out")
	await _layers[0].animation_finished
	knocked_out.emit()


func _vector_for(way: String) -> Vector2:
	match way:
		"up":
			return Vector2.UP
		"left":
			return Vector2.LEFT
		"right":
			return Vector2.RIGHT
	return Vector2.DOWN


func _facing_for(direction: Vector2) -> String:
	if absf(direction.x) > absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"
```

**Why it works:** a crate is on `walls`, so everything that looks for walls
finds it without one new line of mask: the fighter, both kinds of shot, the
turret's sight casts and the laser. That is why a crate is cover. A pot is
on `props`, which only the fighter's body and the swing look for, so shots
fly over it. The heart turns the idea round: it is an area that looks for
the `fighter` layer, and `body_entered` tells it when the fighter arrives.
This is also why `SwingBox` keeps **Monitorable** on: Godot treats an area
that isn't monitorable as one that never moves, and it never checks two
things that never move against each other, so the swing would miss every
pot.

**Screenshot:** ![The crate scene with Crate selected: Shadow, Sprite, Shape and BreakSound are boxed in the Scene dock; in the Inspector the script's Hits 3, Frame Whole 12, Frame Cracked 13, Frame Broken 14, Debris debris_crate and an empty Drop are boxed](../../docs/img/03/step-17.png)

The heart's layer and mask:

![The heart scene with Heart selected: in the Inspector's Collision section, Layer has only 9 on and Mask has only 2 lit; both are boxed](../../docs/img/03/step-17-heart.png)

**Checkpoint:** press **F5** and start a New Game. Three crates and four
pots stand in the pit.

1. Let the turret's shots hit a crate: it cracks at the first, and breaks
   into a heap at the third. A knocked-back shot counts too. A heap stops
   nothing.
2. Stand behind a whole crate, out of the turret's sight: it holds its
   fire, as it does behind a pillar.
3. Shots fly over the pots. Swing at a pot: it cracks; swing again: it
   breaks. The clay pot at the top left and the teal one at the bottom
   right each leave a heart.
4. Get hurt, then walk on to a heart: it sparkles away and the bar goes up
   by one. At full health a heart still disappears, and the bar stays full.

![The arena with a cracked crate and a heap where another stood, a cracked teal pot at the top right, and a heart bobbing over the pieces of a broken pot at the bottom right](../../docs/img/03/step-17-game.png)

**If it goes wrong:** *the swing breaks pots but no longer knocks shots
back, or the other way round.* `SwingBox`'s **Mask** must have both 7 and
10: adding a layer by typing a number in place of the old one loses the
other.

**Solution:** [solutions/step-17/](solutions/step-17/)

### Step 18: Bug hunt

**Goal:** build a small Practice Room in which five collision settings are
wrong, then find each one from what the game does, with a report that lists
every object's layers and mask.

**Nodes and settings:**

1. **The layer report.** Make `res://scripts/layer_report.gd` (**Inherits**
   `CanvasLayer`) with the code below. Then make a new scene: **Other
   Node**, **CanvasLayer**, rename it `LayerReport`, and drag the script
   onto it. Set its **Layer** to 5 and **Process > Mode** to Always. Add:
   - a **ColorRect** child named `Panel`: **Anchor Preset** Full Rect,
     **Color** `18181a` with **A** at 204, **Mouse > Filter** Ignore and
     **Theme** `assets/ui/ui_kit.tres`;
   - a **Label** child of `Panel` named `Label`: **Position** (4, 2) and
     **Size** (312, 176).

   Save it as `res://scenes/layer_report.tscn`.
2. **The room's script.** Make `res://scripts/practice_room.gd`
   (**Inherits** `Node2D`) with the code below.
3. **The Practice Room.** Make a new **2D Scene**, rename its root
   `PracticeRoom`, drag `scripts/practice_room.gd` onto it and save it as
   `res://scenes/practice_room.tscn`. Build it from this table, top to
   bottom, exactly as written:

   | Node | Type or scene | Child of | Settings |
   | --- | --- | --- | --- |
   | `Floor` | ColorRect | `PracticeRoom` | Size (320, 180); Color `d8c1a0`; Mouse > Filter Ignore |
   | `WallTop` | StaticBody2D | `PracticeRoom` | Position (160, 8); Layer 1; Mask none |
   | `WallBottom` | StaticBody2D | `PracticeRoom` | Position (160, 172); Layer 1; Mask none |
   | `WallLeft` | StaticBody2D | `PracticeRoom` | Position (8, 90); Layer 1; Mask none |
   | `WallRight` | StaticBody2D | `PracticeRoom` | Position (312, 90); Layer 3; Mask none |
   | `Actors` | Node2D | `PracticeRoom` | Y Sort Enabled on |
   | `Turret` | `turret.tscn` | `Actors` | Position (60, 96) |
   | `Pot` | `pot.tscn` | `Actors` | Position (120, 100); Layer 1 |
   | `Heart` | `heart.tscn` | `Actors` | Position (270, 150); Mask 4 |
   | `Fighter` | `fighter.tscn` | `Actors` | Position (200, 100) |
   | `Shots` | Node2D | `Actors` | Y Sort Enabled on; group `shots` |
   | `LayerReport` | `layer_report.tscn` | `PracticeRoom` | |

   Each wall needs two children of its own: a **CollisionShape2D** named
   `Shape` with a new **RectangleShape2D**, and a **ColorRect** named
   `Colour` with **Color** `7c818c` and **Mouse > Filter** Ignore, placed
   to cover the shape:

   | Wall | Shape's Size | Colour's Position | Colour's Size |
   | --- | --- | --- | --- |
   | `WallTop`, `WallBottom` | (320, 16) | (−160, −8) | (320, 16) |
   | `WallLeft`, `WallRight` | (16, 180) | (−8, −90) | (16, 180) |

4. **Inside two instances.** Right-click `Turret` and switch on **Editable
   Children**: its own nodes appear under it. Select its `Hurtbox` and set
   **Collision > Layer** to 5 only. Do the same for `Fighter`: select its
   `SwingBox` and set **Mask** to 8 and 10. Save.

**Code:** replace everything in `scripts/layer_report.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends CanvasLayer
## A debug overlay. F3 shows or hides a list of every physics body and area
## in the scene it is in: one line each, with the layers the object is on
## and, after the ">", the layers its mask looks for.

## Seconds between two refreshes of the list while it shows.
const REFRESH := 0.25

var _since_refresh := 0.0

@onready var _label: Label = $Panel/Label


func _ready() -> void:
	hide()


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key != null and key.pressed and not key.echo and key.keycode == KEY_F3:
		visible = not visible
		_label.text = report()


func _process(delta: float) -> void:
	if not visible:
		return
	_since_refresh += delta
	if _since_refresh >= REFRESH:
		_since_refresh = 0.0
		_label.text = report()


## The list: "Name: layers > mask" for every body and area under this
## node's parent. Objects that read the same share a line, with a count.
func report() -> String:
	var counts: Dictionary[String, int] = {}
	for node in get_parent().find_children("*", "CollisionObject2D", true, false):
		var object := node as CollisionObject2D
		var line := "%s: %s > %s" % [
				_title(object), layer_names(object.collision_layer), layer_names(object.collision_mask)]
		counts[line] = counts.get(line, 0) + 1
	var lines := PackedStringArray()
	for line in counts:
		lines.append(line if counts[line] == 1 else "%s  x%d" % [line, counts[line]])
	return "\n".join(lines)


## The names of the layers set in a layer or mask value, or "-" for none.
static func layer_names(bits: int) -> String:
	var names := PackedStringArray()
	for i in 32:
		if bits & (1 << i):
			var layer_name: String = ProjectSettings.get_setting("layer_names/2d_physics/layer_%d" % (i + 1), "")
			names.append(layer_name if layer_name != "" else str(i + 1))
	return ",".join(names) if not names.is_empty() else "-"


# An object's name; a hurtbox or hitbox is named with its owner, as in
# "Fighter/Hurtbox".
func _title(object: CollisionObject2D) -> String:
	var title := _plain(object)
	if object.get_parent() is CollisionObject2D:
		title = "%s/%s" % [_plain(object.get_parent()), title]
	return title


# Godot gives a node added while the game runs a name such as "@Area2D@12".
# Such a node is named after its scene's file here: shot.tscn reads "Shot".
func _plain(node: Node) -> String:
	if not String(node.name).begins_with("@") or node.scene_file_path == "":
		return node.name
	return node.scene_file_path.get_file().get_basename().capitalize()
```

And replace everything in `scripts/practice_room.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## A small room for trying things out: one turret, one pot, one heart.
## Nothing here is saved. A knocked-out fighter starts the room again.

@onready var _fighter: Fighter = $Actors/Fighter


func _ready() -> void:
	Game.set_health(Game.MAX_HEALTH)
	_fighter.knocked_out.connect(get_tree().reload_current_scene)
```

**The hunt.** Open `practice_room.tscn` and press **F6**. Five things are
wrong in this room, and none of them gives an error. Play, and watch for
what *should* have happened and didn't. For each one, ask two questions:
which object should have found which other? Then press **F3**: the report
lists every body and area as `Name: layers > mask`. Compare the two
objects' lines with the table in step 8, fix the setting in the editor, and
play again. The first bug hides the others, so start with it.

1. The turret blows itself up with its third shot.
2. Your swing passes straight through a shot.
3. Shots that miss you leave the room through a wall.
4. With the pot between you and the turret, the turret stops firing, and a
   shot that touches the pot bursts on it.
5. You can't pick up the heart.

![The Practice Room as first built: grey walls round a sand floor, the turret on the left, a clay pot, the fighter and, in the bottom right corner, a heart](../../docs/img/03/step-18-game.png)

![The layer report over the Practice Room with its five bugs: among the lines, WallRight: ledges, Turret/Hurtbox: player_hurt, Pot: walls, Heart: pickups > turrets and Fighter/SwingBox: - > player_shot,props](../../docs/img/03/step-18-game-report.png)

Try to find all five before you open the answers.

<details>
<summary>The five bugs and their fixes</summary>

1. `Turret/Hurtbox: player_hurt > -`. A turret's shots look for
   `player_hurt`, and they start inside the turret's own hurtbox. Set the
   hurtbox's **Layer** to 6, `enemy_hurt`.
2. `Fighter/SwingBox: - > player_shot,props`. The swing looks for shots
   that have already been knocked back. Set its **Mask** to 7 and 10,
   `enemy_shot` and `props`.
3. `WallRight: ledges > -`. Shots look for `walls`, and this wall is on
   `ledges`: the fighter, who looks for both, never notices. Set its
   **Layer** to 1.
4. `Pot: walls > -`. Everything that looks for walls finds the pot: shots,
   and the turret's sight. Set its **Layer** to 10, `props`.
5. `Heart: pickups > turrets`. The heart looks for a turret to walk into
   it. Set its **Mask** to 2, `fighter`.

</details>

**Why it works:** a wrong layer or mask is silent: Godot can't know that a
pot wasn't meant to be a wall. So the method is the one you just used. Put
the symptom as "A should have found B"; A's *mask* and B's *layer* are then
the only two values that can be wrong, and the report shows both by name.
The report reads them from the running game, so it also shows what scripts
change: press F3 while a knocked-back shot is in flight and its line reads
`player_shot > walls,enemy_hurt`.

**Screenshot:** ![The Practice Room in the editor: WallTop, WallRight, Actors with Turret, Pot, Heart, Fighter and Shots, and LayerReport are boxed in the Scene dock; the 2D view shows the sand floor inside four grey walls](../../docs/img/03/step-18.png)

**Checkpoint:** with all five fixed, press **F6** on the Practice Room.

1. The turret keeps firing, your swing knocks its shots back, and the third
   one that reaches it blows it up.
2. Shots that miss burst on all four walls.
3. Shots fly over the pot, the turret fires past it, and two swings break
   it.
4. Walk on to the heart: it sparkles away.
5. Press **F3**: the report matches step 8's table.

![The layer report once all five are fixed: the four walls on walls, Turret/Hurtbox on enemy_hurt, Pot on props, Heart: pickups > fighter, Fighter: fighter > walls,ledges,turrets,props, Fighter/Hurtbox on player_hurt and Fighter/SwingBox: - > enemy_shot,props](../../docs/img/03/step-18-game-fixed.png)

**If it goes wrong:** *F3 shows an empty list.* The report lists what is
under its own parent. `LayerReport` must be a child of `PracticeRoom`, not
of `Actors` or of a wall.

**Solution:** [solutions/step-18/](solutions/step-18/) (the room with all
five fixed)

### Step 19: Waves, the win and the best wave

**Goal:** raise the turrets in eight waves from the arena's hatches, save
the run each time a wave is cleared, and end the game with a win after the
last.

**Nodes and settings:**

1. **The wave script.** Make `res://scripts/wave_data.gd` (**Inherits**
   `Resource`) with the code below, and save it.
2. **Eight wave files.** In `data`, choose **Create New > Resource...**,
   pick **WaveData** and save it as `wave_1.tres`. In the Inspector, open
   **Turrets**, click **Add Element** and drag a turret data file onto the
   new slot; open **Markers**, click **Add Element** and type the marker's
   name. Add one element to each list for every turret in the wave:

   | File | Turrets and Markers, in order |
   | --- | --- |
   | `wave_1.tres` | red at `BalconyLeft` |
   | `wave_2.tres` | red at `TerraceLeft`, red at `TerraceRight` |
   | `wave_3.tres` | blue at `BalconyRight`, red at `PitLeft` |
   | `wave_4.tres` | blue at `PitLeft`, blue at `PitRight`, red at `BalconyLeft` |
   | `wave_5.tres` | green at `BalconyRight`, red at `TerraceLeft`, red at `TerraceRight` |
   | `wave_6.tres` | green at `TerraceLeft`, green at `TerraceRight`, blue at `BalconyLeft` |
   | `wave_7.tres` | red at `PitLeft`, red at `PitRight`, blue at `BalconyLeft`, blue at `BalconyRight` |
   | `wave_8.tres` | green at `BalconyLeft`, green at `BalconyRight`, blue at `TerraceLeft`, blue at `TerraceRight`, red at `PitLeft` |

   A laser can't be knocked back, so a green turret can only be destroyed
   with another turret's shot. Every wave with a green one has a red or a
   blue one too.
3. **The turret.** Open `turret.tscn`, select `FireTimer` and switch
   **Autostart** off: the turret now starts its timer once it has risen.
   Save.
4. **The HUD.** Open `hud.tscn`. Add these children of `Strip`. Each icon's
   **Texture** is a new AtlasTexture of `hud_icons.png`:

   | Node | Type | Position | Size | Settings |
   | --- | --- | --- | --- | --- |
   | `WaveIcon` | TextureRect | (120, 2) | | Region (48, 0, 16, 16) |
   | `Wave` | Label | (138, 2) | (30, 16) | Text `1/8`; Vertical Alignment Center |
   | `TurretIcon` | TextureRect | (176, 2) | | Region (0, 16, 16, 16) |
   | `Turrets` | Label | (194, 2) | (18, 16) | Text `0`; Vertical Alignment Center |
   | `Best` | Label | (232, 2) | (84, 16) | Text `Best 0`; Horizontal Alignment Right; Vertical Alignment Center |

   Then add two children of `Hud`:
   - a **ColorRect** named `Banner`: **Position** (96, 26), **Size**
     (128, 16), **Color** `18181a` with **A** at 217, **Theme**
     `assets/ui/ui_kit.tres`, and **Visible** off. Give it a **Label**
     child named `Text`: **Anchor Preset** Full Rect, **Text**
     `Wave 1 clear`, and both alignments Center.
   - a **Timer** named `BannerTimer`: **Wait Time** 2, **One Shot** on.

   Save.
5. **The arena.** Open `arena.tscn`.
   - Delete `Turret`: the waves raise the turrets from now on.
   - Add a **Node2D** child of `Field` named `Spawns`, and give it six
     **Marker2D** children, one on each hatch:

     | Marker | Position |
     | --- | --- |
     | `BalconyLeft` | (104, 41) |
     | `BalconyRight` | (216, 41) |
     | `TerraceLeft` | (40, 105) |
     | `TerraceRight` | (280, 105) |
     | `PitLeft` | (88, 137) |
     | `PitRight` | (232, 137) |

   - Add these children of `Arena`:

     | Node | Type | Settings |
     | --- | --- | --- |
     | `SpawnTimer` | Timer | Wait Time 1; One Shot on |
     | `NextWaveTimer` | Timer | Wait Time 2; One Shot on |
     | `SpawnSound` | AudioStreamPlayer | Stream `sfx_spawn.wav`, Bus `SFX` |
     | `WaveClearSound` | AudioStreamPlayer | Stream `sfx_wave_clear.wav`, Bus `SFX` |
     | `ArenaClearSound` | AudioStreamPlayer | Stream `sfx_arena_clear.wav`, Bus `SFX`; Process > Mode Always |

6. Replace `scripts/arena.gd` with the code below and save it. Select
   `Arena`: it has a new **Waves** property. Open it, and drag the eight
   wave files from the FileSystem dock onto it, `wave_1.tres` first. Save.

**Code:** replace everything in `scripts/wave_data.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name WaveData
extends Resource
## One wave: which kind of turret rises at which spawn marker. Each wave is
## a .tres file in data/, listed in order in the arena's Waves.

## The turrets' kinds.
@export var turrets: Array[TurretData] = []
## Where each one rises: the name of a Marker2D under the arena's Spawns.
## The first turret rises at the first marker, and so on.
@export var markers: Array[StringName] = []
```

`Game` gets the wins. Replace everything in `scripts/game.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the wave the run is on,
## the fighter's health, the best wave cleared and the number of wins. An
## autoload, reached as Game.

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The fighter's full health.
const MAX_HEALTH := 5


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: wave 1 at full health, with nothing cleared or won yet.
	Saves.defaults = {"wave": 1, "health": MAX_HEALTH, "best_wave": 0, "wins": 0}


## The wave the run is on, counting from 1.
func wave() -> int:
	return int(Saves.state.get("wave", 1))


## The fighter's health, from 0 to MAX_HEALTH.
func health() -> int:
	return int(Saves.state.get("health", MAX_HEALTH))


## The highest wave this save has cleared, or 0 if none.
func best_wave() -> int:
	return int(Saves.state.get("best_wave", 0))


## The times this save has cleared the last wave.
func wins() -> int:
	return int(Saves.state.get("wins", 0))


## Sets the fighter's health, kept between 0 and MAX_HEALTH.
func set_health(value: int) -> void:
	Saves.state["health"] = clampi(value, 0, MAX_HEALTH)


## Records a cleared wave: the run moves on to the next one, the best wave
## is kept, and the fighter gets one health back.
func record_wave(cleared: int) -> void:
	Saves.state["best_wave"] = maxi(best_wave(), cleared)
	Saves.state["wave"] = cleared + 1
	set_health(health() + 1)


## Records a win, after the last wave: the next run starts again from wave 1
## at full health. The best wave stays.
func record_win() -> void:
	Saves.state["wins"] = wins() + 1
	Saves.state["wave"] = 1
	set_health(MAX_HEALTH)
```

The turret rises before it fights. Replace everything in
`scripts/turret.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Turret
extends StaticBody2D
## A turret. Its Data says which kind it is. It rises through its hatch, then
## its head follows the fighter, and each time its timer runs out it fires
## at them, if a shot would get there: one shot, a spread of shots, or a
## sweeping laser beam.
## Knocked-back shots that reach its hurtbox damage it, and after enough of
## them it blows up and leaves a wreck.

## Emitted once, when the turret is destroyed.
signal destroyed

const SHOT := preload("res://scenes/shot.tscn")
const EFFECT := preload("res://scenes/effect.tscn")
## How far from the turret's middle a shot starts, in pixels.
const MUZZLE_DISTANCE := 8.0
## The base's frames in its "base" animation.
const BASE_INTACT := 0
const BASE_CRACKED := 1
const BASE_WRECK := 2
## The laser: seconds of thin warning line, seconds of beam, the angle the
## beam sweeps through in degrees, and how far it reaches in pixels.
const LASER_WARN_TIME := 0.8
const LASER_BEAM_TIME := 1.0
const LASER_SWEEP := 60.0
const LASER_REACH := 400.0
## How high above the ground the barrel is, in pixels: beams are drawn there.
const BARREL_HEIGHT := 11.0

## The kind of turret this is.
@export var data: TurretData

# The way the head points.
var _aim := Vector2.DOWN
# Hits left before the turret is destroyed.
var _hits_left := 0
# The laser: seconds of warning and of beam left, the angle the sweep starts
# from, and whether this beam has already hurt someone.
var _warn_left := 0.0
var _beam_left := 0.0
var _sweep_from := 0.0
var _beam_has_hit := false
# True while the turret is still coming up through its hatch.
var _rising := true

@onready var _base: AnimatedSprite2D = $Base
@onready var _head: AnimatedSprite2D = $Head
@onready var _flash: AnimatedSprite2D = $Flash
@onready var _muzzle: Marker2D = $Muzzle
@onready var _shape: CollisionShape2D = $Shape
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _sight: RayCast2D = $Sight
@onready var _fit: ShapeCast2D = $Fit
@onready var _laser: RayCast2D = $Laser
@onready var _warning: Line2D = $Warning
@onready var _beam: Line2D = $Beam
@onready var _fire_timer: Timer = $FireTimer
@onready var _shoot_sound: AudioStreamPlayer = $ShootSound
@onready var _hit_sound: AudioStreamPlayer = $HitSound
@onready var _down_sound: AudioStreamPlayer = $DownSound
@onready var _warn_sound: AudioStreamPlayer = $WarnSound
@onready var _laser_sound: AudioStreamPlayer = $LaserSound


func _ready() -> void:
	# Everything that differs between kinds comes from the data.
	for sprite: AnimatedSprite2D in [_base, _head, _flash]:
		sprite.sprite_frames = data.frames
	_hits_left = data.hits
	_fire_timer.wait_time = data.fire_every
	_fire_timer.timeout.connect(_on_fire_timer_timeout)
	_flash.animation_finished.connect(_flash.hide)
	_hurtbox.hit.connect(_on_hurtbox_hit)
	_rise()


func _physics_process(delta: float) -> void:
	if is_destroyed() or _rising:
		return
	if is_firing_laser():
		_run_laser(delta)
		return
	# The fighter is found by their group, not by a path into the arena.
	var fighter := get_tree().get_first_node_in_group(&"fighter") as Node2D
	if fighter != null:
		aim_at(fighter.global_position)


# Comes up through the hatch: the base plays "rise" with the head hidden,
# then the turret starts aiming and its timer starts counting.
func _rise() -> void:
	_head.hide()
	_base.play(&"rise")
	await _base.animation_finished
	_base.animation = &"base"
	_base.frame = BASE_INTACT
	_head.show()
	_rising = false
	_fire_timer.start()


## True once the turret has blown up.
func is_destroyed() -> bool:
	return _hits_left <= 0


## True from the laser's warning line until its beam ends.
func is_firing_laser() -> bool:
	return _warn_left > 0.0 or _beam_left > 0.0


## Turns the head towards a point.
func aim_at(point: Vector2) -> void:
	_point(global_position.direction_to(point))
	# Both casts reach from the turret to the point.
	_sight.target_position = to_local(point)
	_fit.target_position = to_local(point)


## True if no wall is on the straight line to the point the turret aims at.
## A line has no width, so this alone would let a shot clip a corner.
func can_see() -> bool:
	_sight.force_raycast_update()
	return not _sight.is_colliding()


## True if a shot, a circle 6 pixels across, would reach the point the
## turret aims at without touching a wall.
func shot_fits() -> bool:
	_fit.force_shapecast_update()
	return not _fit.is_colliding()


## Fires the way the head points: a volley of shots, or the laser.
func fire() -> void:
	if is_destroyed() or _rising:
		return
	if data.laser:
		_start_laser()
		return
	var shots := get_tree().get_first_node_in_group(&"shots")
	if shots == null:
		return
	for i in data.volley:
		# The volley fans out evenly either side of the aim.
		var angle := deg_to_rad(data.spread) * (i - (data.volley - 1) / 2.0)
		var shot := SHOT.instantiate() as Shot
		shot.speed = data.shot_speed
		shots.add_child(shot)
		shot.global_position = _muzzle.global_position
		shot.launch(_aim.rotated(angle))
	# The flash is drawn at the barrel's tip.
	_flash.position = Vector2(_aim.x * 11.0, _aim.y * 9.0 - BARREL_HEIGHT)
	_flash.show()
	_flash.play(&"flash")
	_shoot_sound.play()


# Points the head, and the muzzle with it, along a direction.
func _point(direction: Vector2) -> void:
	_aim = direction
	# Eight head frames, east first and then clockwise: one every 45 degrees.
	_head.frame = posmod(roundi(_aim.angle() / (TAU / 8.0)), 8)
	_muzzle.position = _aim * MUZZLE_DISTANCE


func _on_fire_timer_timeout() -> void:
	# A beam needs only a line of sight; a shot has to fit.
	var clear := can_see() if data.laser else shot_fits()
	if clear:
		fire()


# The laser sweeps across where the fighter is now, starting to one side.
func _start_laser() -> void:
	_sweep_from = _aim.angle() - deg_to_rad(LASER_SWEEP) / 2.0
	_warn_left = LASER_WARN_TIME
	_beam_has_hit = false
	_point(Vector2.from_angle(_sweep_from))
	_warn_sound.play()


# One physics frame of the laser: the thin warning line, then the beam.
func _run_laser(delta: float) -> void:
	if _warn_left > 0.0:
		_warn_left = maxf(_warn_left - delta, 0.0)
		_warning.show()
		_draw_line(_warning, _cast_laser())
		if _warn_left == 0.0:
			_warning.hide()
			_beam_left = LASER_BEAM_TIME
			_laser_sound.play()
		return
	_beam_left = maxf(_beam_left - delta, 0.0)
	var swept := 1.0 - _beam_left / LASER_BEAM_TIME
	_point(Vector2.from_angle(_sweep_from + deg_to_rad(LASER_SWEEP) * swept))
	_beam.show()
	_draw_line(_beam, _cast_laser())
	# The ray masks walls and player_hurt, so an area it finds is the
	# fighter's hurtbox. A ray finds an area even when its Monitorable is
	# off, so ask: a dodging fighter's hurtbox is off, and the beam passes.
	var hurtbox := _laser.get_collider() as Hurtbox
	if hurtbox != null and hurtbox.monitorable and not _beam_has_hit:
		hurtbox.take_hit(1)
		_beam_has_hit = true
	if _beam_left == 0.0:
		_beam.hide()


# Casts the laser's ray from the muzzle along the aim, and returns where it
# ends, in the turret's own coordinates: the first thing hit, or its reach.
func _cast_laser() -> Vector2:
	_laser.position = _muzzle.position
	_laser.target_position = _aim * LASER_REACH
	_laser.force_raycast_update()
	if _laser.is_colliding():
		return to_local(_laser.get_collision_point())
	return _laser.position + _laser.target_position


# Draws a line from the barrel's tip to a point on the ground, lifted to
# the barrel's height.
func _draw_line(line: Line2D, to: Vector2) -> void:
	var lift := Vector2(0, -BARREL_HEIGHT)
	line.points = PackedVector2Array([_muzzle.position + lift, to + lift])


func _on_hurtbox_hit(damage: int) -> void:
	if is_destroyed():
		return
	_hits_left -= damage
	if _hits_left > 0:
		_base.frame = BASE_CRACKED
		_hit_sound.play()
	else:
		_blow_up()


# Leaves a wreck that nothing collides with.
func _blow_up() -> void:
	_fire_timer.stop()
	_warn_left = 0.0
	_beam_left = 0.0
	_base.frame = BASE_WRECK
	for part: CanvasItem in [_head, _flash, _warning, _beam]:
		part.hide()
	# Shapes can't be switched off in the middle of a physics step.
	_shape.set_deferred(&"disabled", true)
	_hurtbox.set_deferred(&"monitorable", false)
	var blast := EFFECT.instantiate() as Effect
	blast.position = position
	get_parent().add_child(blast)
	blast.start(&"explosion")
	_down_sound.play()
	destroyed.emit()
```

Replace everything in `scripts/hud.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The strip along the top of the screen: the fighter's health, whether the
## dodge is ready, the wave, the turrets left and the best wave; and a
## banner under it for a moment when a wave is cleared.

## The dodge pip's two pictures.
@export var dodge_ready: Texture2D
@export var dodge_cooling: Texture2D

@onready var _health: TextureProgressBar = $Strip/Health
@onready var _dodge_pip: TextureRect = $Strip/DodgePip
@onready var _wave: Label = $Strip/Wave
@onready var _turrets: Label = $Strip/Turrets
@onready var _best: Label = $Strip/Best
@onready var _banner: ColorRect = $Banner
@onready var _banner_text: Label = $Banner/Text
@onready var _banner_timer: Timer = $BannerTimer


func _ready() -> void:
	_health.max_value = Game.MAX_HEALTH
	_health.value = Game.health()
	# New in 4.7: a Control can be drawn away from where its layout puts it.
	_health.offset_transform_enabled = true
	_banner.hide()
	_banner_timer.timeout.connect(_banner.hide)


## Shows the fighter's health. If it went down, the bar shakes.
func set_health(health: int) -> void:
	var lost := health < _health.value
	_health.value = health
	if lost:
		_shake()


# Four quick steps left and right, then back to rest.
func _shake() -> void:
	var tween := create_tween()
	for shift: Vector2 in [Vector2(3, 0), Vector2(-3, 0), Vector2(2, 0), Vector2(-2, 0), Vector2.ZERO]:
		tween.tween_property(_health, "offset_transform_position", shift, 0.04)


## Shows the dodge pip lit (ready) or grey (cooling down).
func set_dodge_ready(is_ready: bool) -> void:
	_dodge_pip.texture = dodge_ready if is_ready else dodge_cooling


## Shows the wave being played, out of how many, and the best wave cleared.
func set_wave(wave: int, of: int, best: int) -> void:
	_wave.text = "%d/%d" % [wave, of]
	_best.text = "Best %d" % best


## Shows how many of the wave's turrets still stand.
func set_turrets(left: int) -> void:
	_turrets.text = str(left)


## Shows a line under the strip for two seconds.
func show_banner(text: String) -> void:
	_banner_text.text = text
	_banner.show()
	_banner_timer.start()
```

And the arena runs the waves. Replace everything in `scripts/arena.gd` with
this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The game scene: the arena, the fighter, the HUD, and the waves of turrets
## that rise in it. Clearing a wave saves the run; clearing the last wins.

const TURRET := preload("res://scenes/turret.tscn")
const EFFECT := preload("res://scenes/effect.tscn")

## The waves, in the order they are played.
@export var waves: Array[WaveData] = []

# The turrets of the wave being played, wrecks included, and how many of
# them still stand.
var _turrets: Array[Turret] = []
var _standing := 0
# The warning rings on the hatches where turrets are about to rise.
var _rings: Array[Effect] = []

@onready var _actors: Node2D = $Field/Actors
@onready var _spawns: Node2D = $Field/Spawns
@onready var _fighter: Fighter = $Field/Actors/Fighter
@onready var _hud: Hud = $Hud
@onready var _end_screen: EndScreen = $EndScreen
@onready var _spawn_timer: Timer = $SpawnTimer
@onready var _next_wave_timer: Timer = $NextWaveTimer
@onready var _spawn_sound: AudioStreamPlayer = $SpawnSound
@onready var _wave_clear_sound: AudioStreamPlayer = $WaveClearSound
@onready var _arena_clear_sound: AudioStreamPlayer = $ArenaClearSound


func _ready() -> void:
	# A run saved at the moment of a knock-out starts again at full health.
	if Game.health() <= 0:
		Game.set_health(Game.MAX_HEALTH)
	_fighter.health_changed.connect(_hud.set_health)
	_fighter.dodge_ready_changed.connect(_hud.set_dodge_ready)
	_fighter.knocked_out.connect(_on_fighter_knocked_out)
	_end_screen.next_pressed.connect(_on_retry_pressed)
	_spawn_timer.timeout.connect(_raise_turrets)
	_next_wave_timer.timeout.connect(_start_wave)
	_start_wave()


# The wave being played. A save edited by hand, or made while the arena had
# more waves, may hold a number past the last one: then the last one plays.
func _current_wave() -> WaveData:
	return waves[clampi(Game.wave(), 1, waves.size()) - 1]


# Starts the run's wave: a ring blinks on each hatch a turret will rise
# from, and they rise when SpawnTimer runs out.
func _start_wave() -> void:
	for turret in _turrets:
		turret.queue_free()
	_turrets.clear()
	var wave := _current_wave()
	_hud.set_wave(Game.wave(), waves.size(), Game.best_wave())
	_hud.set_turrets(wave.turrets.size())
	for marker in wave.markers:
		var ring := EFFECT.instantiate() as Effect
		ring.position = _marker(marker).position
		ring.offset = Vector2(0, -3)
		_actors.add_child(ring)
		ring.start(&"spawn_ring")
		_rings.append(ring)
	_spawn_sound.play()
	_spawn_timer.start()


func _raise_turrets() -> void:
	for ring in _rings:
		ring.queue_free()
	_rings.clear()
	var wave := _current_wave()
	for i in wave.turrets.size():
		var turret := TURRET.instantiate() as Turret
		turret.data = wave.turrets[i]
		turret.position = _marker(wave.markers[i]).position
		turret.destroyed.connect(_on_turret_destroyed)
		_actors.add_child(turret)
		_turrets.append(turret)
	_standing = _turrets.size()


# The spawn marker with this name, a child of Spawns.
func _marker(marker: StringName) -> Marker2D:
	return _spawns.get_node(NodePath(marker)) as Marker2D


func _on_turret_destroyed() -> void:
	_standing -= 1
	_hud.set_turrets(_standing)
	if _standing == 0:
		_clear_wave()


# Records the wave, saves the run at once, and goes on: to the next wave,
# or after the last one to the win.
func _clear_wave() -> void:
	var cleared := Game.wave()
	Game.record_wave(cleared)
	_hud.set_health(Game.health())
	if cleared == waves.size():
		Game.record_win()
		Saves.save_run()
		_arena_clear_sound.play()
		_end_screen.open("Arena cleared", "You cleared all %d waves." % waves.size())
	else:
		Saves.save_run()
		_wave_clear_sound.play()
		_hud.show_banner("Wave %d clear" % cleared)
		_next_wave_timer.start()


func _on_fighter_knocked_out() -> void:
	_end_screen.open("Knocked out", "Wave %d" % Game.wave(), "Retry")


# The same wave again, at full health.
func _on_retry_pressed() -> void:
	Game.set_health(Game.MAX_HEALTH)
	get_tree().reload_current_scene()
```

**Why it works:** a wave is data, like a turret kind: the arena reads the
run's wave number from `Game`, looks the wave up in its list, and raises a
turret at each named marker. The two waits are Timer nodes, not `await`s,
so they stop when the game is paused and are gone when the scene is.
Clearing a wave calls `Game.record_wave` and then `Saves.save_run()` at
once, so a run always continues from the last wave cleared, and the best
wave is already in the file if the player quits. A knock-out changes
nothing in the save except health, so it can't lower the best wave.

**Screenshot:** ![The arena scene with Arena selected: Spawns, SpawnTimer and NextWaveTimer are boxed in the Scene dock, and in the Inspector the Waves array, holding eight WaveData files, is boxed](../../docs/img/03/step-19.png)

One wave's data:

![The Inspector showing data/wave_3.tres, boxed in the FileSystem dock: Turrets holds turret_blue.tres and turret_red.tres, and Markers holds BalconyRight and PitLeft; both lists are boxed](../../docs/img/03/step-19-wave.png)

**Checkpoint:** press **F5** and start a **New Game** in an empty slot.

1. A gold ring blinks on the balcony's left hatch for a second, then a red
   turret rises out of it. The strip shows a flag with `1/8`, a turret with
   `1`, and `Best 0`.
2. Knock three shots back into the turret. A banner says **Wave 1 clear**
   and a jingle plays; if you were hurt, the bar gains one. Two seconds
   later rings blink on both terraces and wave 2 begins: `2/8`, `Best 1`.
3. Pause, choose **Return to Title**, then **Continue** and the same slot:
   the run starts at wave 2 with `Best 1`. The wave was saved the moment
   you cleared it.
4. Get knocked out and choose **Retry**: the same wave starts again at full
   health, and `Best` is unchanged.
5. Clear wave 8: the screen says **Arena cleared**, with only **Title**.
   To see it without playing all eight, quit to the title, change
   `"wave"` to 8 in the slot's file as in step 7, and choose **Continue**.

![Wave 4 about to begin: gold rings on the two hatches in the pit and on the balcony's left hatch, and the strip showing 4/8, three turrets and Best 3](../../docs/img/03/step-19-game.png)

![Wave 1 just cleared: the turret on the balcony is a wreck, and a banner under the strip reads Wave 1 clear](../../docs/img/03/step-19-game-clear.png)

![The end screen over the dimmed arena: Arena cleared, You cleared all 8 waves., and the one button Title](../../docs/img/03/step-19-game-win.png)

**If it goes wrong:** *the game stops when a wave starts, with `Node not
found` and a marker's name.* A wave's **Markers** names a marker that
`Spawns` doesn't have. The names must match letter for letter, capitals
included.

**Solution:** [solutions/step-19/](solutions/step-19/)

## Part 3: rumble and controller events

Part 3 needs a controller that can rumble for its checkpoints. Every step
also says what you can check without one.

### Step 20: Hit rumble

**Goal:** make the controller rumble when the fighter is hit or knocked out,
when the bat knocks a shot back and when a turret blows up; and never while
the keyboard is in use.

**Nodes and settings:**

1. Make a script on its own: right-click `scripts`, **Create New >
   Script...**, **Inherits** `Node`, **Path** `res://scripts/rumble.gd`.
2. Open **Project > Project Settings > Globals > Autoload**, click
   **Select Script/Scene**, pick `scripts/rumble.gd` and click **Open**.
   It joins the bottom of the list as `Rumble`, below `Game`. Close
   Project Settings.

**Code:** replace everything in `scripts/rumble.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## Controller rumble. It remembers which controller sent the last input and
## pulses that one; after keyboard or mouse input it pulses nothing. An
## autoload, reached as Rumble.

## A stick must move this far to count as input from its controller.
const STICK_DEADZONE := 0.5

## The controller in use: its device number, or -1 after keyboard or mouse
## input.
var device := -1


func _ready() -> void:
	# Keep listening while the game is paused.
	process_mode = Node.PROCESS_MODE_ALWAYS


func _input(event: InputEvent) -> void:
	if event.device == InputEvent.DEVICE_ID_KEYBOARD or event.device == InputEvent.DEVICE_ID_MOUSE:
		device = -1
	elif event is InputEventJoypadButton:
		device = event.device
	elif event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) > STICK_DEADZONE:
		device = event.device


## Rumbles the controller in use. weak and strong are its two motors, from 0
## to 1: the weak one buzzes, the strong one thumps.
func pulse(weak: float, strong: float, seconds: float) -> void:
	if device < 0:
		return
	Input.start_joy_vibration(device, weak, strong, seconds)


## Stops the controller in use rumbling.
func stop() -> void:
	if device >= 0:
		Input.stop_joy_vibration(device)


## The fighter was hit.
func hurt() -> void:
	pulse(0.4, 0.8, 0.25)


## The fighter was knocked out.
func knocked_out() -> void:
	pulse(0.6, 1.0, 0.6)


## A turret blew up.
func turret_down() -> void:
	pulse(0.2, 0.6, 0.3)


## The bat knocked a shot back: a short buzz.
func deflect() -> void:
	pulse(0.3, 0.0, 0.08)
```

The fighter says when a hit lands. Replace everything in
`scripts/fighter.gd` with this (the new parts are the `hurt` signal and the
line that emits it):

```gdscript
# SPDX-License-Identifier: MIT
class_name Fighter
extends CharacterBody2D
## The fighter. The move actions walk them in eight directions, and they
## face the way they last moved. A hit on their hurtbox costs health, and for
## a moment after it nothing can hurt them. dodge is a short dash that shots
## pass through, and swing knocks back the shots in front of them and
## breaks pots.

## Emitted when the fighter's health changes, with the new health.
signal health_changed(health: int)
## Emitted when a hit lands, before health_changed.
signal hurt
## Emitted when the fighter has no health left, after they have fallen.
signal knocked_out
## Emitted when a dodge starts (false) and when the next one is ready (true).
signal dodge_ready_changed(ready: bool)
## Emitted when the swing knocks a shot back.
signal deflected

const EFFECT := preload("res://scenes/effect.tscn")

## Walking speed, in pixels per second.
const SPEED := 80.0
## Seconds after a hit during which nothing hurts.
const UNTOUCHABLE_TIME := 1.0
## The dash: its speed in pixels per second, and how long it lasts.
const DODGE_SPEED := 220.0
const DODGE_TIME := 0.2
## Seconds from the start of a dodge during which shots pass through.
const DODGE_SAFE_TIME := 0.25
## Seconds from the start of a dodge until the next one.
const DODGE_COOLDOWN := 0.5
## The swing: how long it lasts, how long of that its hitbox is on, and how
## far in front of the fighter the hitbox's middle is, in pixels.
const SWING_TIME := 0.3
const SWING_HIT_TIME := 0.12
const SWING_REACH := 11.0
## The shadow's regions in arena_shadows.png: standing, and in the air.
const SHADOW_GROUND := Rect2(32, 0, 32, 16)
const SHADOW_AIR := Rect2(96, 0, 32, 16)

## The way the fighter faces: "down", "up", "left" or "right".
var facing := "down"

# Seconds of being untouchable left.
var _untouchable := 0.0
# True once the fighter is knocked out.
var _out := false
# The dash's direction, and the seconds of it, of safety and of cooldown left.
var _dodge_direction := Vector2.ZERO
var _dodge_left := 0.0
var _safe_left := 0.0
var _cooldown_left := 0.0
# The last way the fighter moved, one of eight directions: where a swing
# reaches and where it sends a shot.
var _aim := Vector2.DOWN
# Seconds of the swing and of its hitbox left.
var _swing_left := 0.0
var _swing_hit_left := 0.0

@onready var _layers: Array[AnimatedSprite2D] = [$Body, $Outfit, $Hair, $Band, $Bat]
@onready var _shadow: Sprite2D = $Shadow
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _swing_box: Area2D = $SwingBox
@onready var _dodge_sound: AudioStreamPlayer = $DodgeSound
@onready var _deflect_sound: AudioStreamPlayer = $DeflectSound
@onready var _heal_sound: AudioStreamPlayer = $HealSound
@onready var _hurt_sound: AudioStreamPlayer = $HurtSound
@onready var _knocked_out_sound: AudioStreamPlayer = $KnockedOutSound


func _ready() -> void:
	_hurtbox.hit.connect(_on_hurtbox_hit)
	_swing_box.area_entered.connect(_on_swing_box_area_entered)
	_swing_box.body_entered.connect(_on_swing_box_body_entered)


func _physics_process(delta: float) -> void:
	if _out:
		return
	_count_down(delta)
	# Blink while untouchable. This comes before the returns below, so the
	# fighter blinks while dashing or swinging too.
	modulate.a = 0.4 if fmod(_untouchable, 0.2) > 0.1 else 1.0
	if _dodge_left > 0.0:
		# Mid-dash: the fighter can't steer.
		velocity = _dodge_direction * DODGE_SPEED
		move_and_slide()
		return
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	if Input.is_action_just_pressed(&"dodge") and _cooldown_left == 0.0:
		_start_dodge(direction)
		return
	velocity = direction * SPEED
	move_and_slide()

	if _swing_left > 0.0:
		# Mid-swing: the fighter can walk, but keeps facing the swing.
		return
	if direction != Vector2.ZERO:
		facing = _facing_for(direction)
		# The nearest of the eight directions, 45 degrees apart.
		_aim = Vector2.from_angle(snappedf(direction.angle(), TAU / 8.0))
	if Input.is_action_just_pressed(&"swing"):
		_start_swing()
		return
	# Every layer plays the same animation, so the doll stays in one piece.
	var animation := ("walk_" if direction != Vector2.ZERO else "idle_") + facing
	for layer in _layers:
		layer.play(animation)


## Gives health back, up to full.
func heal(amount: int) -> void:
	Game.set_health(Game.health() + amount)
	health_changed.emit(Game.health())
	_heal_sound.play()


## True while a hit would do nothing: just after a hit, or once knocked out.
func is_untouchable() -> bool:
	return _untouchable > 0.0 or _out


# Runs the timers down, and ends what each one times.
func _count_down(delta: float) -> void:
	_untouchable = maxf(_untouchable - delta, 0.0)
	if _dodge_left > 0.0:
		_dodge_left = maxf(_dodge_left - delta, 0.0)
		if _dodge_left == 0.0:
			_shadow.region_rect = SHADOW_GROUND
	if _safe_left > 0.0:
		_safe_left = maxf(_safe_left - delta, 0.0)
		if _safe_left == 0.0:
			_hurtbox.set_deferred(&"monitorable", true)
	if _cooldown_left > 0.0:
		_cooldown_left = maxf(_cooldown_left - delta, 0.0)
		if _cooldown_left == 0.0:
			dodge_ready_changed.emit(true)
	_swing_left = maxf(_swing_left - delta, 0.0)
	if _swing_hit_left > 0.0:
		_swing_hit_left = maxf(_swing_hit_left - delta, 0.0)
		if _swing_hit_left == 0.0:
			_swing_box.set_deferred(&"monitoring", false)


# Dashes the way the fighter is moving, or the way they face if they stand.
func _start_dodge(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		direction = _vector_for(facing)
	else:
		facing = _facing_for(direction)
	# A dodge cuts a swing short.
	_swing_left = 0.0
	_dodge_direction = direction.normalized()
	_dodge_left = DODGE_TIME
	_safe_left = DODGE_SAFE_TIME
	_cooldown_left = DODGE_COOLDOWN
	# Godot refuses to change an area inside a physics signal, such as a
	# shot's area_entered; set_deferred changes it at the end of the frame,
	# so this works wherever it is called from.
	_hurtbox.set_deferred(&"monitorable", false)
	dodge_ready_changed.emit(false)
	_shadow.region_rect = SHADOW_AIR
	_dodge_sound.play()
	for layer in _layers:
		layer.play("dodge_" + facing)
	var dust := EFFECT.instantiate() as Effect
	dust.position = position
	get_parent().add_child(dust)
	dust.start(&"dust")


# Swings the bat: the hitbox goes in front of the fighter, the way they
# aim, and looks for shots for a moment.
func _start_swing() -> void:
	_swing_left = SWING_TIME
	_swing_hit_left = SWING_HIT_TIME
	_swing_box.position = Vector2(0, -3) + _aim * SWING_REACH
	_swing_box.rotation = _aim.angle()
	_swing_box.set_deferred(&"monitoring", true)
	for layer in _layers:
		layer.play("swing_" + facing)


# The swing's hitbox masks enemy_shot, so every area it finds is a shot.
func _on_swing_box_area_entered(area: Area2D) -> void:
	if area is Shot:
		(area as Shot).knock_back(_aim)
		_deflect_sound.play()
		deflected.emit()


# It masks props too, so every body it finds is a pot.
func _on_swing_box_body_entered(body: Node2D) -> void:
	if body is Breakable:
		(body as Breakable).take_hit(1)


func _on_hurtbox_hit(damage: int) -> void:
	if is_untouchable():
		return
	Game.set_health(Game.health() - damage)
	hurt.emit()
	health_changed.emit(Game.health())
	if Game.health() > 0:
		_untouchable = UNTOUCHABLE_TIME
		_hurt_sound.play()
	else:
		_fall()


# Plays the knock-out, then says so.
func _fall() -> void:
	_out = true
	modulate.a = 1.0
	_knocked_out_sound.play()
	for layer in _layers:
		layer.play(&"knocked_out")
	await _layers[0].animation_finished
	knocked_out.emit()


func _vector_for(way: String) -> Vector2:
	match way:
		"up":
			return Vector2.UP
		"left":
			return Vector2.LEFT
		"right":
			return Vector2.RIGHT
	return Vector2.DOWN


func _facing_for(direction: Vector2) -> String:
	if absf(direction.x) > absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"
```

And the arena sends each event to `Rumble`. Replace everything in
`scripts/arena.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The game scene: the arena, the fighter, the HUD, and the waves of turrets
## that rise in it. Clearing a wave saves the run; clearing the last wins.

const TURRET := preload("res://scenes/turret.tscn")
const EFFECT := preload("res://scenes/effect.tscn")

## The waves, in the order they are played.
@export var waves: Array[WaveData] = []

# The turrets of the wave being played, wrecks included, and how many of
# them still stand.
var _turrets: Array[Turret] = []
var _standing := 0
# The warning rings on the hatches where turrets are about to rise.
var _rings: Array[Effect] = []

@onready var _actors: Node2D = $Field/Actors
@onready var _spawns: Node2D = $Field/Spawns
@onready var _fighter: Fighter = $Field/Actors/Fighter
@onready var _hud: Hud = $Hud
@onready var _end_screen: EndScreen = $EndScreen
@onready var _spawn_timer: Timer = $SpawnTimer
@onready var _next_wave_timer: Timer = $NextWaveTimer
@onready var _spawn_sound: AudioStreamPlayer = $SpawnSound
@onready var _wave_clear_sound: AudioStreamPlayer = $WaveClearSound
@onready var _arena_clear_sound: AudioStreamPlayer = $ArenaClearSound


func _ready() -> void:
	# A run saved at the moment of a knock-out starts again at full health.
	if Game.health() <= 0:
		Game.set_health(Game.MAX_HEALTH)
	_fighter.health_changed.connect(_hud.set_health)
	_fighter.dodge_ready_changed.connect(_hud.set_dodge_ready)
	_fighter.knocked_out.connect(_on_fighter_knocked_out)
	_fighter.hurt.connect(_on_fighter_hurt)
	_fighter.deflected.connect(Rumble.deflect)
	_end_screen.next_pressed.connect(_on_retry_pressed)
	_spawn_timer.timeout.connect(_raise_turrets)
	_next_wave_timer.timeout.connect(_start_wave)
	_start_wave()


# The wave being played. A save edited by hand, or made while the arena had
# more waves, may hold a number past the last one: then the last one plays.
func _current_wave() -> WaveData:
	return waves[clampi(Game.wave(), 1, waves.size()) - 1]


# Starts the run's wave: a ring blinks on each hatch a turret will rise
# from, and they rise when SpawnTimer runs out.
func _start_wave() -> void:
	for turret in _turrets:
		turret.queue_free()
	_turrets.clear()
	var wave := _current_wave()
	_hud.set_wave(Game.wave(), waves.size(), Game.best_wave())
	_hud.set_turrets(wave.turrets.size())
	for marker in wave.markers:
		var ring := EFFECT.instantiate() as Effect
		ring.position = _marker(marker).position
		ring.offset = Vector2(0, -3)
		_actors.add_child(ring)
		ring.start(&"spawn_ring")
		_rings.append(ring)
	_spawn_sound.play()
	_spawn_timer.start()


func _raise_turrets() -> void:
	for ring in _rings:
		ring.queue_free()
	_rings.clear()
	var wave := _current_wave()
	for i in wave.turrets.size():
		var turret := TURRET.instantiate() as Turret
		turret.data = wave.turrets[i]
		turret.position = _marker(wave.markers[i]).position
		turret.destroyed.connect(_on_turret_destroyed)
		_actors.add_child(turret)
		_turrets.append(turret)
	_standing = _turrets.size()


# The spawn marker with this name, a child of Spawns.
func _marker(marker: StringName) -> Marker2D:
	return _spawns.get_node(NodePath(marker)) as Marker2D


func _on_turret_destroyed() -> void:
	Rumble.turret_down()
	_standing -= 1
	_hud.set_turrets(_standing)
	if _standing == 0:
		_clear_wave()


# Records the wave, saves the run at once, and goes on: to the next wave,
# or after the last one to the win.
func _clear_wave() -> void:
	var cleared := Game.wave()
	Game.record_wave(cleared)
	_hud.set_health(Game.health())
	if cleared == waves.size():
		Game.record_win()
		Saves.save_run()
		_arena_clear_sound.play()
		_end_screen.open("Arena cleared", "You cleared all %d waves." % waves.size())
	else:
		Saves.save_run()
		_wave_clear_sound.play()
		_hud.show_banner("Wave %d clear" % cleared)
		_next_wave_timer.start()


# A hit that leaves health is a thump; the last one is longer and harder.
func _on_fighter_hurt() -> void:
	if Game.health() > 0:
		Rumble.hurt()
	else:
		Rumble.knocked_out()


func _on_fighter_knocked_out() -> void:
	_end_screen.open("Knocked out", "Wave %d" % Game.wave(), "Retry")


# The same wave again, at full health.
func _on_retry_pressed() -> void:
	Game.set_health(Game.MAX_HEALTH)
	get_tree().reload_current_scene()
```

**Why it works:** every input event carries the `device` it came from. In
Godot 4.7 the keyboard and the mouse have device IDs of their own,
`InputEvent.DEVICE_ID_KEYBOARD` and `DEVICE_ID_MOUSE`, so one test tells
them from controller 0. `Rumble` keeps the last controller's number, and
`Input.start_joy_vibration` takes that number, a strength for each of the
two motors and a time in seconds: the weak motor buzzes, the strong one
thumps. The pulses are about as long as the sounds they go with.

**Screenshot:** ![Project Settings on the Globals tab, Autoload section: Settings, Prompts, Toast, Saves, Game and, boxed, Rumble with the path res://scripts/rumble.gd](../../docs/img/03/step-20.png)

**Checkpoint:** press **F5** and start a New Game.

1. Play with a controller. Let a shot hit you: the controller thumps for a
   quarter of a second. Knock a shot back: a short, light buzz. Destroy the
   turret: a longer rumble. Get knocked out: the longest and hardest.
2. Press any key on the keyboard, then let a shot hit you: nothing rumbles.
   Move the stick, and the rumble is back.
3. Without a controller: play with the keyboard and check that nothing has
   changed and the Output panel shows no errors. Step 25's tests check the
   strengths: Godot records them even when no controller is connected.

**If it goes wrong:** *the game stops with `Identifier "Rumble" not
declared`.* The autoload is missing or its **Name** isn't `Rumble`: add
it in **Globals > Autoload** as in item 2.

**Solution:** [solutions/step-20/](solutions/step-20/)

### Step 21: Rumble in Options

**Goal:** let the player set the rumble to Full, Off or Low in Options, try
it there, and keep the choice in `settings.cfg`.

**Nodes and settings:**

1. Open `shell/options.tscn`. Under `Panel > Scroll > Menu`, add two
   **Button** nodes and drag them to sit between `LargeText` and
   `Controls`:
   - `Rumble`, with **Text** `Rumble: Full`
   - `RumbleTest`, with **Text** `Test rumble`

   Save.
2. The rest is code, in three of the shell's and the game's scripts.

**Code:** the setting is saved with the others. In `shell/settings.gd`, add
the `rumble` variable under `large_text`, one line to `load_settings` and
one to `save_settings`. The whole file:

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
	&"dodge": "Dodge",
	&"swing": "Swing",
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
## How strongly a controller rumbles: 0.0 (off), 0.5 (low) or 1.0 (full).
var rumble := 1.0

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
	rumble = clampf(config.get_value("controller", "rumble", rumble), 0.0, 1.0)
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
	config.set_value("controller", "rumble", rumble)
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

The Options screen gets the two buttons' code. Replace everything in
`shell/options.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name OptionsScreen
extends Control
## The options screen, opened over the title or the pause menu. Each change
## applies at once, and closing the screen saves them all. Controls opens the
## list of bindings. Rumble steps through Full, Off and Low, and Test rumble
## tries it; both are greyed out when no connected controller can rumble.

signal closed

## The Rumble button's steps, in the order a press goes through them.
const RUMBLE_STEPS: Array[float] = [1.0, 0.0, 0.5]
const RUMBLE_NAMES: Dictionary[float, String] = {1.0: "Full", 0.0: "Off", 0.5: "Low"}

@onready var _menu: MenuButtons = $Panel/Scroll/Menu
@onready var _master: HSlider = $Panel/Scroll/Menu/Master
@onready var _music: HSlider = $Panel/Scroll/Menu/Music
@onready var _sfx: HSlider = $Panel/Scroll/Menu/Effects
@onready var _fullscreen: CheckButton = $Panel/Scroll/Menu/Fullscreen
@onready var _large_text: CheckButton = $Panel/Scroll/Menu/LargeText
@onready var _rumble: Button = $Panel/Scroll/Menu/Rumble
@onready var _rumble_test: Button = $Panel/Scroll/Menu/RumbleTest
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
	_rumble.pressed.connect(_on_rumble_pressed)
	_rumble_test.pressed.connect(Rumble.test)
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
	_show_rumble()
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


# Each press moves on to the next step, and round again.
func _on_rumble_pressed() -> void:
	var at := RUMBLE_STEPS.find(Settings.rumble)
	Settings.rumble = RUMBLE_STEPS[(at + 1) % RUMBLE_STEPS.size()]
	_show_rumble()


# Shows the Rumble setting, and greys both rumble buttons out when no
# connected controller has rumble motors.
func _show_rumble() -> void:
	_rumble.text = "Rumble: %s" % RUMBLE_NAMES.get(Settings.rumble, "Full")
	var can := Rumble.can_rumble()
	_menu.set_button_enabled(_rumble, can)
	_menu.set_button_enabled(_rumble_test, can and Settings.rumble > 0.0)
```

And `Rumble` scales each pulse by the setting, and can say whether any
controller has motors. Replace everything in `scripts/rumble.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## Controller rumble. It remembers which controller sent the last input and
## pulses that one, as strongly as the Rumble option says; after keyboard or
## mouse input it pulses nothing. An autoload, reached as Rumble.

## A stick must move this far to count as input from its controller.
const STICK_DEADZONE := 0.5

## The controller in use: its device number, or -1 after keyboard or mouse
## input.
var device := -1


func _ready() -> void:
	# Keep listening while the game is paused.
	process_mode = Node.PROCESS_MODE_ALWAYS


func _input(event: InputEvent) -> void:
	if event.device == InputEvent.DEVICE_ID_KEYBOARD or event.device == InputEvent.DEVICE_ID_MOUSE:
		device = -1
	elif event is InputEventJoypadButton:
		device = event.device
	elif event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) > STICK_DEADZONE:
		device = event.device


## Rumbles the controller in use. weak and strong are its two motors, from 0
## to 1: the weak one buzzes, the strong one thumps.
func pulse(weak: float, strong: float, seconds: float) -> void:
	if device < 0 or Settings.rumble <= 0.0:
		return
	Input.start_joy_vibration(device, weak * Settings.rumble, strong * Settings.rumble, seconds)


## True if a connected controller has rumble motors.
func can_rumble() -> bool:
	for pad in Input.get_connected_joypads():
		if Input.has_joy_vibration(pad):
			return true
	return false


## The Options screen's Test button: a pulse on the controller in use, or,
## if the button was clicked with the mouse, on the first one that can
## rumble.
func test() -> void:
	if device < 0:
		for pad in Input.get_connected_joypads():
			if Input.has_joy_vibration(pad):
				Input.start_joy_vibration(pad, 0.5 * Settings.rumble, 1.0 * Settings.rumble, 0.4)
				return
	pulse(0.5, 1.0, 0.4)


## Stops the controller in use rumbling.
func stop() -> void:
	if device >= 0:
		Input.stop_joy_vibration(device)


## The fighter was hit.
func hurt() -> void:
	pulse(0.4, 0.8, 0.25)


## The fighter was knocked out.
func knocked_out() -> void:
	pulse(0.6, 1.0, 0.6)


## A turret blew up.
func turret_down() -> void:
	pulse(0.2, 0.6, 0.3)


## The bat knocked a shot back: a short buzz.
func deflect() -> void:
	pulse(0.3, 0.0, 0.08)
```

**Why it works:** the setting is one number, 1, 0.5 or 0, which `pulse`
multiplies both motors by; at 0 it doesn't call Godot at all.
`Input.has_joy_vibration` says whether a connected controller has rumble
motors, and when none does the two buttons are disabled through the menu's
own `set_button_enabled`, so the focus skips them. `Settings` writes the
value under `[controller]` in `user://settings.cfg` when Options closes,
beside the volumes and bindings.

**Screenshot:** ![The Options scene with Rumble selected: Rumble and RumbleTest are boxed in the Scene dock, between LargeText and Controls, and the Inspector's Text, Rumble: Full, is boxed](../../docs/img/03/step-21.png)

**Checkpoint:** press **F5** and choose **Options**.

1. With a controller connected: move down to **Rumble: Full** and press
   **A**: it reads **Rumble: Off**, then **Rumble: Low**, then **Full**
   again. On **Test rumble**, press **A**: the controller rumbles, half as
   hard on Low. On Off, **Test rumble** is greyed out.
2. Set it to Low, close Options, quit the game and start it again: Options
   still reads **Rumble: Low**.
3. With no controller connected: both buttons are greyed out, and the focus
   moves past them.

![The Options screen with no controller connected: under Fullscreen and Large text, Rumble: Full and Test rumble are greyed out, above Controls and Back](../../docs/img/03/step-21-game.png)

**If it goes wrong:** *opening Options stops the game with `Node not found:
"Panel/Scroll/Menu/Rumble"`.* The two buttons must be children of `Menu`,
beside `Controls`, and named `Rumble` and `RumbleTest` exactly.

**Solution:** [solutions/step-21/](solutions/step-21/)

### Step 22: Pause when the controller disconnects

**Goal:** pause the game the moment the controller in use is unplugged or
runs out of battery, and say why.

**Nodes and settings:** none. This step is three small changes in code.

**Code:** the pause menu can be opened under a heading of the game's
choosing. In `shell/pause_menu.gd`, `open` now reads as below; the whole
file follows it.

```text
## Pauses the game and shows the menu, under a heading that says why.
func open(heading := "Paused") -> void:
	_heading.text = heading
	show()
	get_tree().paused = true
	_menu.focus_first()
```

<details>
<summary>The whole of shell/pause_menu.gd after this step</summary>

`shell/pause_menu.gd`:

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
	_options.closed.connect(_options_button.grab_focus)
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


## Pauses the game and shows the menu, under a heading that says why.
func open(heading := "Paused") -> void:
	_heading.text = heading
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

</details>

`Rumble` already knows which controller is in use, so it is the one to
notice when that controller goes. Replace everything in `scripts/rumble.gd`
with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## Controller rumble. It remembers which controller sent the last input and
## pulses that one, as strongly as the Rumble option says; after keyboard or
## mouse input it pulses nothing. It also says when the controller in use is
## unplugged. An autoload, reached as Rumble.

## Emitted when the controller in use disconnects.
signal controller_lost

## A stick must move this far to count as input from its controller.
const STICK_DEADZONE := 0.5

## The controller in use: its device number, or -1 after keyboard or mouse
## input.
var device := -1


func _ready() -> void:
	# Keep listening while the game is paused.
	process_mode = Node.PROCESS_MODE_ALWAYS
	Input.joy_connection_changed.connect(_on_joy_connection_changed)


func _input(event: InputEvent) -> void:
	if event.device == InputEvent.DEVICE_ID_KEYBOARD or event.device == InputEvent.DEVICE_ID_MOUSE:
		device = -1
	elif event is InputEventJoypadButton:
		device = event.device
	elif event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) > STICK_DEADZONE:
		device = event.device


# Only the controller in use matters: a second one being unplugged changes
# nothing for the player.
func _on_joy_connection_changed(joy: int, connected: bool) -> void:
	if connected or joy != device:
		return
	stop()
	device = -1
	controller_lost.emit()


## Rumbles the controller in use. weak and strong are its two motors, from 0
## to 1: the weak one buzzes, the strong one thumps.
func pulse(weak: float, strong: float, seconds: float) -> void:
	if device < 0 or Settings.rumble <= 0.0:
		return
	Input.start_joy_vibration(device, weak * Settings.rumble, strong * Settings.rumble, seconds)


## True if a connected controller has rumble motors.
func can_rumble() -> bool:
	for pad in Input.get_connected_joypads():
		if Input.has_joy_vibration(pad):
			return true
	return false


## The Options screen's Test button: a pulse on the controller in use, or,
## if the button was clicked with the mouse, on the first one that can
## rumble.
func test() -> void:
	if device < 0:
		for pad in Input.get_connected_joypads():
			if Input.has_joy_vibration(pad):
				Input.start_joy_vibration(pad, 0.5 * Settings.rumble, 1.0 * Settings.rumble, 0.4)
				return
	pulse(0.5, 1.0, 0.4)


## Stops the controller in use rumbling.
func stop() -> void:
	if device >= 0:
		Input.stop_joy_vibration(device)


## The fighter was hit.
func hurt() -> void:
	pulse(0.4, 0.8, 0.25)


## The fighter was knocked out.
func knocked_out() -> void:
	pulse(0.6, 1.0, 0.6)


## A turret blew up.
func turret_down() -> void:
	pulse(0.2, 0.6, 0.3)


## The bat knocked a shot back: a short buzz.
func deflect() -> void:
	pulse(0.3, 0.0, 0.08)
```

And the arena pauses. Replace everything in `scripts/arena.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The game scene: the arena, the fighter, the HUD, and the waves of turrets
## that rise in it. Clearing a wave saves the run; clearing the last wins.
## If the controller in use is unplugged, the game pauses.

const TURRET := preload("res://scenes/turret.tscn")
const EFFECT := preload("res://scenes/effect.tscn")

## The waves, in the order they are played.
@export var waves: Array[WaveData] = []

# The turrets of the wave being played, wrecks included, and how many of
# them still stand.
var _turrets: Array[Turret] = []
var _standing := 0
# The warning rings on the hatches where turrets are about to rise.
var _rings: Array[Effect] = []

@onready var _actors: Node2D = $Field/Actors
@onready var _spawns: Node2D = $Field/Spawns
@onready var _fighter: Fighter = $Field/Actors/Fighter
@onready var _hud: Hud = $Hud
@onready var _end_screen: EndScreen = $EndScreen
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _spawn_timer: Timer = $SpawnTimer
@onready var _next_wave_timer: Timer = $NextWaveTimer
@onready var _spawn_sound: AudioStreamPlayer = $SpawnSound
@onready var _wave_clear_sound: AudioStreamPlayer = $WaveClearSound
@onready var _arena_clear_sound: AudioStreamPlayer = $ArenaClearSound


func _ready() -> void:
	# A run saved at the moment of a knock-out starts again at full health.
	if Game.health() <= 0:
		Game.set_health(Game.MAX_HEALTH)
	_fighter.health_changed.connect(_hud.set_health)
	_fighter.dodge_ready_changed.connect(_hud.set_dodge_ready)
	_fighter.knocked_out.connect(_on_fighter_knocked_out)
	_fighter.hurt.connect(_on_fighter_hurt)
	_fighter.deflected.connect(Rumble.deflect)
	Rumble.controller_lost.connect(_on_controller_lost)
	_end_screen.next_pressed.connect(_on_retry_pressed)
	_spawn_timer.timeout.connect(_raise_turrets)
	_next_wave_timer.timeout.connect(_start_wave)
	_start_wave()


# The wave being played. A save edited by hand, or made while the arena had
# more waves, may hold a number past the last one: then the last one plays.
func _current_wave() -> WaveData:
	return waves[clampi(Game.wave(), 1, waves.size()) - 1]


# Starts the run's wave: a ring blinks on each hatch a turret will rise
# from, and they rise when SpawnTimer runs out.
func _start_wave() -> void:
	for turret in _turrets:
		turret.queue_free()
	_turrets.clear()
	var wave := _current_wave()
	_hud.set_wave(Game.wave(), waves.size(), Game.best_wave())
	_hud.set_turrets(wave.turrets.size())
	for marker in wave.markers:
		var ring := EFFECT.instantiate() as Effect
		ring.position = _marker(marker).position
		ring.offset = Vector2(0, -3)
		_actors.add_child(ring)
		ring.start(&"spawn_ring")
		_rings.append(ring)
	_spawn_sound.play()
	_spawn_timer.start()


func _raise_turrets() -> void:
	for ring in _rings:
		ring.queue_free()
	_rings.clear()
	var wave := _current_wave()
	for i in wave.turrets.size():
		var turret := TURRET.instantiate() as Turret
		turret.data = wave.turrets[i]
		turret.position = _marker(wave.markers[i]).position
		turret.destroyed.connect(_on_turret_destroyed)
		_actors.add_child(turret)
		_turrets.append(turret)
	_standing = _turrets.size()


# The spawn marker with this name, a child of Spawns.
func _marker(marker: StringName) -> Marker2D:
	return _spawns.get_node(NodePath(marker)) as Marker2D


func _on_turret_destroyed() -> void:
	Rumble.turret_down()
	_standing -= 1
	_hud.set_turrets(_standing)
	if _standing == 0:
		_clear_wave()


# Records the wave, saves the run at once, and goes on: to the next wave,
# or after the last one to the win.
func _clear_wave() -> void:
	var cleared := Game.wave()
	Game.record_wave(cleared)
	_hud.set_health(Game.health())
	if cleared == waves.size():
		Game.record_win()
		Saves.save_run()
		_arena_clear_sound.play()
		_end_screen.open("Arena cleared", "You cleared all %d waves." % waves.size())
	else:
		Saves.save_run()
		_wave_clear_sound.play()
		_hud.show_banner("Wave %d clear" % cleared)
		_next_wave_timer.start()


# A hit that leaves health is a thump; the last one is longer and harder.
func _on_fighter_hurt() -> void:
	if Game.health() > 0:
		Rumble.hurt()
	else:
		Rumble.knocked_out()


# The player can't play on without noticing, so the game waits for them. If
# an end screen has already paused it, there is nothing to add.
func _on_controller_lost() -> void:
	if not get_tree().paused:
		_pause_menu.open("Controller disconnected")


func _on_fighter_knocked_out() -> void:
	_end_screen.open("Knocked out", "Wave %d" % Game.wave(), "Retry")


# The same wave again, at full health.
func _on_retry_pressed() -> void:
	Game.set_health(Game.MAX_HEALTH)
	get_tree().reload_current_scene()
```

**Why it works:** Godot emits `Input.joy_connection_changed` with a device
number and `true` or `false` each time a controller connects or
disconnects. Only the loss of the controller *in use* matters: a second
controller being unplugged, or any controller while the player is on the
keyboard, changes nothing. The game doesn't resume by itself when the
controller comes back, because the player may not be holding it yet; the
shell's toast says it has connected, and Resume is one press away. If an end
screen has already paused the game, the pause menu stays shut.

**Screenshot:** ![The pause menu over the dimmed arena, headed Controller disconnected, with Resume, Options, Save and Return to Title, and a toast reading Controller disconnected](../../docs/img/03/step-22-game.png)

**Checkpoint:** press **F5**, start a New Game and play with a controller.

1. Unplug it, or switch it off. The game pauses at once, and the pause
   menu's heading reads **Controller disconnected**. Any rumble stops.
2. Press **Enter** on **Resume** to carry on with the keyboard. Or plug the
   controller back in: a toast says it has connected, the game stays
   paused, and **A** on **Resume** carries on.
3. Play with the keyboard and unplug the controller: nothing happens.
4. Without a controller, this step can't be seen in play; step 25's tests
   fake the disconnection and check all of the above.

**If it goes wrong:** *the game stops in `arena.gd` with `Too many arguments
for "open()" call`.* `shell/pause_menu.gd` still has the old `open()`. Give
it the `heading` parameter as shown above.

**Solution:** [solutions/step-22/](solutions/step-22/)

## Wrap-up

### Step 23: How the art and sounds were made

**Goal:** rebuild the lesson's art and sounds from their sources, and learn
where to change one. This step is optional: nothing in your project changes,
and you can keep the files you copied in at step 2.

**Nodes and settings:** none in your project. This step runs in the course
folder, the one that holds the course's `tools/` folder and this lesson's
`source/` folder. The public copy of the course has neither, because the art
and sounds aren't released for reuse. If your copy has no `source/` folder,
read on to see how they were made, then go on to step 24.

The sources, in `source/` beside this README:

| File | What it is | What it makes |
| --- | --- | --- |
| `art/fighter.lua` | A Lua script that Aseprite runs | The fighter's five layers, body, outfit, hair, headband and bat, on three pages of animations |
| `art/turrets.lua` | The same | The red, blue and green turret sheets: one drawing, three colour ramps |
| `art/arena_tiles.lua` | The same | The ground and wall tiles, one sheet each for day, dusk and night |
| `art/props.lua` | The same | The pots, crates, pillar, torch and gate bar for each time of day, and the shadows |
| `art/effects.lua` | The same | The effect strips, the shots and the laser beam |
| `art/hud.lua`, `art/title_logo.lua` | The same | The HUD icons and the title |
| `art/course_ui.lua` | The same | Copies the course's font, menu kit and button prompts into `assets/ui/` |
| `audio/*.bfxr` | Bfxr sound settings, as bfxr.net saves them | The seventeen sound effects |
| `audio/music_arena.ceol` | A Boscaceoil Blue song | The arena music |

Each art script draws its sheets pixel by pixel, with the course's drawing
helpers (`shared/lua/`) and only the colours in `shared/palette.gpl`. The
turrets show the idea of a *ramp swap*: the script draws one turret with
named tones, light to dark, and exports it three times with a different
colour ramp each time. The arena's day, dusk and night sheets are made the
same way.

To run the builds you need Git Bash, Aseprite (1.2.15 or later), the Godot
4.7.2 console build (`Godot_v4.7.2-stable_win64_console.exe`), Node.js with
the Bfxr2 library, and Boscaceoil Blue 3.1.2. Copy
`tools/local.env.example` to `tools/local.env` and put the path to each one
in it; the course's own `README.md` lists them.

**Code:** none. This step runs the course's two build scripts.

**Why it works:** `tools/build_art.sh` runs each script in `source/art/`
with Aseprite's `-b` (batch) option, which draws and saves without opening a
window. Then Godot runs headless: `check_art` checks every sheet against the
art rules (64-pixel cells for the fighter, one shared layout for each set of
variants), `make_resources` writes the SpriteFrames and the menu Theme, and
`starter/` is filled again. `tools/build_audio.sh` plays each `.bfxr`
through the Bfxr2 library under Node, the same sound bfxr.net would export.
Boscaceoil Blue exports the song, which is then cut to exactly one loop, and
Godot sets its **Loop Mode** to Forward, as you did by hand in step 2. The
scripts make the same files every time, so a rebuild with nothing changed
writes every file again byte for byte the same.

**Screenshot:** ![The Godot editor with arena_turret_red.png selected and boxed in the FileSystem dock; the Inspector previews the sheet: the base whole, cracked and wrecked, the three frames of its rise, the head in eight directions and the muzzle flash](../../docs/img/03/step-23.png)

**Checkpoint:** open Git Bash in the course folder.

- Run `bash tools/build_art.sh projects/03-dodge-arena`. It prints one line
  per script, such as
  `== art: projects/03-dodge-arena/source/art/fighter.lua`, then
  `art ok (35 sheets)`, `make_resources: wrote 11 resource(s)` and
  `starter built (94 files)`, and ends with `manifest updated (102 files)`.
- Run `bash tools/build_audio.sh projects/03-dodge-arena`. It prints a
  `rendered` line for each of the seventeen sounds, each with
  `peak -6.0 dBFS`, then `exported` for `music_arena.wav` with
  `16 bars, 1128960 frames, 0 clipped`.
- Run `git status projects/03-dodge-arena`: no file in `assets/` or
  `starter/` is listed. Both builds wrote them all again, and nothing
  changed.
- In your own project, click `assets/art/arena_turret_red.png` in the
  FileSystem dock: the Inspector shows the sheet `turrets.lua` drew, as in
  the screenshot.

**To change a picture or a sound,** change its source, never the file in
`assets/`: the next build would draw over it.

- **Art:** edit the Lua script, for example a colour or a pixel map, and run
  `build_art.sh` again.
- **A sound:** open its `.bfxr` file at bfxr.net, change it, save it over
  the old file, and run `build_audio.sh` again.
- **The song:** open `music_arena.ceol` in Boscaceoil Blue, change it, save,
  and run `build_audio.sh` again.

Then copy the files that changed from
`projects/03-dodge-arena/starter/assets/` into your project's `assets/`,
over the old ones. Godot imports them again the next time its window comes
to the front.

**If it goes wrong:** *the build stops at once with `ASEPRITE is not set or
not found (set it in tools/local.env)`.* `tools/local.env` has no
`ASEPRITE=` line, or its path is wrong. Open the file and give the full path
to `Aseprite.exe`, with forward slashes, such as
`ASEPRITE="C:/Program Files/Aseprite/Aseprite.exe"`. The audio build says the
same about `NODE`, `BFXR2` or `BOSCA` when one of those is missing.

**Solution:** [solutions/step-23/](solutions/step-23/), the same as step 22:
this step changes nothing in your project.

### Step 24: Export for Windows

**Goal:** build the game as a Windows program, `Dodge Arena.exe`, that runs
without the Godot editor, and play it with only a controller.

**Nodes and settings:**

1. **Export templates.** If you installed them for game 01, Godot still has
   them. If not, choose **Editor > Manage Export Templates**; if the bottom
   of the window says "Offline mode, some functionality is not available.",
   click **Go Online**. Under **Available Templates**, open **Desktop >
   Windows**, tick **Windows x86_64**, then click **Install Selected
   Templates**. When the download ends, **Windows x86_64** moves down to
   **Installed Templates**. Click **Close**.

   ![The Export Template Manager: version 4.7.2.stable on the left; under Installed Templates, Windows x86_64 is boxed, with ICU Data below it under Common](../../docs/img/03/step-24-templates.png)
2. **A folder for the build.** In the **FileSystem** dock, right-click
   `res://`, choose **Create New > Folder...** and name it `build`.
3. **The Windows preset.** Choose **Project > Export**, click **Add...** and
   pick **Windows Desktop**. Then set:

   | Where | Setting | Value |
   | --- | --- | --- |
   | Above the tabs | **Export Path** | `build/Dodge Arena.exe` |
   | **Options** tab | **Binary Format > Embed PCK** | On |
   | **Resources** tab | **Filters to exclude files/folders from project** | `tests/*` |

   **Embed PCK** puts the game's files inside the `.exe`, so the whole game
   is one file you can copy anywhere. The filter keeps out the tests you
   add in step 25. Godot saves the preset in `export_presets.cfg`, beside
   `project.godot`.

   ![The Export dialog's Resources tab for the Windows Desktop preset: Export Mode reads "Export all resources in the project", and the box under "Filters to exclude files/folders from project", boxed, reads tests/*](../../docs/img/03/step-24-resources.png)
4. **Export.** Click **Export Project...** at the bottom of the dialog. The
   file dialog opens in `build` with the name `Dodge Arena.exe`. Untick
   **Export With Debug** and click **Save**. Godot packs the game in a few
   seconds.

**Code:** none. The export is all settings.

**Why it works:** an export template is Godot's engine built without the
editor. Exporting copies the Windows template and packs every resource the
game uses into a `.pck` file, which **Embed PCK** puts inside the `.exe`.
The `.tres` files in `data/` are resources too, so the turret kinds and the
waves travel with the game. The exported game keeps its options and saves in
`user://`, which is `%APPDATA%\Godot\app_userdata\Dodge Arena`, the same
folder as when you press F5: it finds the saves and the Rumble setting you
made while testing.

**Screenshot:** ![The Export dialog with the Windows Desktop preset: Export Path, boxed, reads build/Dodge Arena.exe; on the Options tab, Binary Format > Embed PCK, boxed, is On; the buttons Export All..., Export Project..., Export PCK/ZIP... and Close are along the bottom](../../docs/img/03/step-24.png)

**Checkpoint:** in Windows Explorer, open your project's folder, then
`build`.

- `Dodge Arena.exe` is there, a little over 100 MB, and nothing else.
- Double-click it. The title opens in its own 1280 × 720 window, with the
  music, and the Godot editor isn't needed.
- Put the keyboard and mouse aside and play with only a controller: press
  **A** on **New Game** and on a slot, and clear three waves with the stick,
  **A** to dodge and **X** to swing, with the rumble on.
- Unplug the controller: the game pauses under **Controller disconnected**.
  Plug it back in, press **A** on **Return to Title**, then on **Quit**.

**If it goes wrong:** *the Export dialog says "Export templates for this
platform are missing", and **Export Project...** is greyed out.* The Windows
templates aren't installed for this Godot version. Close the dialog and do
item 1 again; make sure **Windows x86_64** shows under **Installed
Templates**.

**Solution:** [solutions/step-24/](solutions/step-24/)

### Step 25: Run the tests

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
waits a number of physics frames, and returns `""` for a pass or a message
saying what it expected. This lesson's tests fire a shot at every kind of
object and check which ones it hits, which is the table from step 8 run as
code. They also fake what can't be done by hand in a test: Godot records a
rumble's strength with no controller connected, and a script may emit
`joy_connection_changed` itself. The screen starts a second, headless copy
of Godot to run them, as in game 01, and reads its report as it grows.

**Screenshot:** ![The test screen open in the editor: run_tests.tscn is boxed in the FileSystem dock, in the tests folder; the Scene dock shows RunTests, Background, Column, Summary, Results and Hint; the 2D view shows "Running the tests..." at the top and the keys along the bottom](../../docs/img/03/step-25.png)

**Checkpoint:** with `run_tests.tscn` open, press **F6** (Run Current
Scene).

- The top line counts the seconds, and PASS lines appear one after another
  for a minute or two.
- At the end the top line reads **136 passed, 0 failed, 0 pending**, and
  every line is a green PASS.
- Press **Up** and **Down**, or the D-pad or the stick, to scroll the list.
  Press **Escape**, or **B** on a controller, to close the window.

![The test screen after the run: "136 passed, 0 failed, 0 pending" at the top, then a list of green PASS lines, a scroll bar on the right, and the keys along the bottom](../../docs/img/03/step-25-game.png)

**If it goes wrong:** *a red line reads `FAIL test_s08_...` or another
step's number.* The number after `test_s` is the step to look at again, and
the message says what the test expected. Compare your project with that
step's solution folder.

**Solution:** [solutions/step-25/](solutions/step-25/)

## What you built

- **Part 1:** a game that starts, pauses and saves, on the course shell: an
  arena painted on two tile layers, a fighter built from five animated
  layers, and a save that holds the wave, health and best wave.
- **Part 2:** the arena fight. Ten named collision layers; ledges and
  turning gates that block one way only; turrets, shots, hurtboxes and a
  swing that changes a shot's side; a ray and a shape cast for line of
  sight; a laser; crates, pots and hearts; a bug hunt; and eight waves.
- **Part 3:** rumble that follows the controller in use, an option for it,
  and a pause when that controller disconnects.
- **Wrap-up:** how the art and sounds are made, a Windows `.exe`, and tests
  that check every step.

## Exercises

Try these in your own project. Run the tests after each one: most should
still pass, and a failing one will tell you what your change touched.

1. **An orange turret.** Duplicate `data/turret_red.tres` as
   `turret_orange.tres` and give it a **Volley** of 8 and a **Spread** of
   45: it fires a ring of eight shots. The ring leaves no gap to stand in,
   so you will need the dodge.
2. **A ninth wave.** Make `data/wave_9.tres` and add it to the arena's
   **Waves**. The HUD's `1/8` and the win follow the list's length without
   any other change. Two tests name eight waves: change them to match.
3. **The arena at dusk or at night.** `starter/assets/art/` has the ground,
   the walls and the props in three times of day, all on the same layout.
   In `scenes/arena_tiles.tres`, select each atlas in the **TileSet** panel
   and drag the `_dusk` or `_night` sheet onto its **Texture**; then swap
   `arena_props_day.png` for the same time's sheet in `pillar.tscn`,
   `gate.tscn`, `crate.tscn` and `pot.tscn`.
4. **Aim assist for the swing.** In `fighter.gd`, when a swing starts, look
   for a turret within about 30° of `_aim` and, if there is one, knock the
   shot back straight at it. `get_tree().get_nodes_in_group()` finds the
   turrets if you put them in a group.
