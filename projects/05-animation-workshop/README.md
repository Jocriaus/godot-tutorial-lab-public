# 05 Animation Workshop

**Tested with:** Godot 4.7.2 stable, Compatibility renderer, Windows 10.

You build a short platformer through a clockmaker's workshop, seen from
the side. A runner walks, runs and jumps across moving platforms, rides a
lift, pushes a crate onto a switch to open a door, collects coins and
rings the bell at the top. Everything that moves is animated, and each
kind of thing with the tool that suits it, so the game is also a tour of
Godot's animation tools.

**You will learn:** SpriteFrames made by hand, AnimatedSprite2D and frame
timing, AnimationPlayer keyframes, method tracks and audio tracks,
AnimationTree, Tween and `tween_await` (new in Godot 4.7), and which of
them to use for what. Part 3 makes the game fit a handheld PC: a 1280×800
screen, text for a small screen and a frame-rate cap for the battery.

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
   - **Project Name:** `Animation Workshop`. Godot names the project's folder after
     it: `animation-workshop`.
   - **Project Path:** where that folder goes. Click **Browse**, pick a
     folder of your own, such as **Documents**, and leave **Create Folder**
     on.
   - **Renderer:** Compatibility

   Leave **Edit Now** ticked and click **Create**.

   ![The Create New Project dialog: Project Name reads Animation Workshop; Project Path ends in animation-workshop, with Create Folder on and a green tick; Compatibility is chosen under Renderer. All three are boxed](../../docs/img/05/step-01-create.png)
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
   Double-click the new `Node2D` and rename it `Room`.
5. Press **Ctrl+S** and save the scene as `res://scenes/room_1.tscn`.
6. Right-click `Room` and choose **Attach Script**. Set **Template** to
   **Object: Empty** and **Path** to `res://scripts/room.gd`, then click
   **Create**.

**Code:** replace everything in `scripts/room.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## A room of the workshop. For now it only says that the project runs.


func _ready() -> void:
	print("Animation Workshop ready")
```

**Why it works:** the game draws at 320×180 and is scaled up into the
1280×720 window in whole steps, so every game pixel becomes a sharp 4×4
square. A runner walking at 60 pixels a second is often *between* two pixels;
without the snap settings Godot would draw them there, and the edges of the
sprite would shimmer as they move. Snapping draws every sprite on a whole
pixel while its real position stays exact.

**Screenshot:** ![Project Settings on the General tab with Advanced Settings on, showing Rendering > 2D: under Snap, Snap 2D Transforms to Pixel and Snap 2D Vertices to Pixel are both On and boxed](../../docs/img/05/step-01.png)

A circular arrow next to a setting means it has been changed; click the
arrow to put the default back.

**Checkpoint:** press **F5**. The first time, Godot asks which scene to run:
click **Select Current**. A 1280×720 window opens, empty and grey, because
the scene has nothing to show yet. The **Output** panel at the bottom of the
editor shows `Animation Workshop ready`. Close the window.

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
3. Click `assets/audio/music_workshop_run.wav`. In the **Import** dock (the tab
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
   Drag `assets/audio/music_workshop_run.wav` from the FileSystem dock onto
   **Stream** in the Inspector. Press **Ctrl+S**.

**Code:** none in this step. Read `shell/saves.gd` once: it is game 01's save
code with the game taken out, and step 7 builds on it.

**Why it works:** an autoload is a script or scene that Godot starts before
any other scene and keeps running between scenes, so every scene can reach
it by its name, such as `Settings` or `Saves`. The shell's menus use the
four of them, so they work as soon as the autoloads are registered. The
`.tres` files in `assets/art` are ready-made SpriteFrames, the animation
sets an AnimatedSprite2D plays: one for three of the runner's four
layers, and one each for the coin, the flag, the bell and the effects.
The runner's body has none on purpose: step 8 has you make it.

**Screenshot:** ![Project Settings on the Globals tab, Autoload section: Settings, Prompts, Toast and Saves are listed in that order with their paths under res://shell and Enable ticked; the list is boxed](../../docs/img/05/step-02.png)

**Checkpoint:**

1. Open `shell/title.tscn` and press **F6** (Run Current Scene). The title
   screen shows the Animation Workshop logo and the workshop music plays. Press
   **Down** and **Up**: the focus moves between the buttons.
2. Choose **Options**, then **Controls**. The list is empty: you make this
   game's actions in the next step. Press **Escape** twice, then choose
   **Quit**.

![The title screen on a dark blue background: the Animation Workshop logo over New Game (in focus), Continue (greyed out), Options and Quit](../../docs/img/05/step-02-game.png)

**If it goes wrong:**

- *Running the title screen stops on an error such as `Identifier "Saves"
  not declared`.* An autoload is missing or misnamed. Check the four names
  in **Globals > Autoload** against the table: they must match exactly.
- *The music plays once and stops.* Loop Mode isn't set: do item 3 again and
  click **Reimport**.

**Solution:** [solutions/step-02/](solutions/step-02/)

### Step 3: Actions in the Input Map

**Goal:** make the six actions this game uses, each with a keyboard and a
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
   | `run` | Shift | X, the left face button (Joypad Button 2) |
   | `jump` | Space | A, the bottom face button (Joypad Button 0) |
   | `interact` | E | B, the right face button (Joypad Button 1) |
   | `pause` | Escape | Start (Joypad Button 6) |

2. Set **Deadzone** to `0.25` on the two move actions. Leave the other
   four at `0.2`. Close Project Settings.
3. Open `shell/settings.gd`. Near the top, `REMAPPABLE` is an empty list:
   `{}`. Replace that line with the six actions below, each with the name
   the Controls screen shows for it. The rest of the file stays as it is.

**Code:** in `shell/settings.gd`, `REMAPPABLE` now reads as below. The whole
file is in the box after it, for comparing with yours.

```text
const REMAPPABLE: Dictionary[StringName, String] = {
	&"move_left": "Move left",
	&"move_right": "Move right",
	
	&"run": "Run",
	&"jump": "Jump",
	&"interact": "Use",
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
	&"run": "Run",
	&"jump": "Jump",
	&"interact": "Use",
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

**Screenshot:** ![Project Settings on the Input Map tab: the six actions move_left to pause, each with its keys and controller inputs listed under it; the two move actions show Deadzone 0.25, and each action's row is boxed](../../docs/img/05/step-03.png)

**Checkpoint:** open `shell/title.tscn` and press **F6**. Choose **Options >
Controls**. The list shows Move left, Move right, Run, Jump, Use and
Pause, each with its keys and controller button. Choose Use's key, press
**F**: it now reads `F`. Choose **Reset to defaults**: it reads `E` again. Close the window.

![The Controls screen: a row each for Move left, Move right, Run, Jump, Use and Pause; the Keyboard column reads A, Left and D, Right, then Shift, Space, E and Escape, and the Controller column D-pad left and D-pad right, then X, A, B and Start](../../docs/img/05/step-03-game.png)

**If it goes wrong:** *a row in Controls shows `-` for both its key and its
button, and the Output panel says the InputMap action doesn't exist.* That
action is in `REMAPPABLE` but spelled differently in the Input Map. Compare
the two spellings letter by letter.

**Solution:** [solutions/step-03/](solutions/step-03/)

### Step 4: The first room

**Goal:** paint the workshop's first room on two tile layers, the wall
behind and the floor, walls and ledges in front, and make the floor and
walls solid and the ledges one-way.

**Nodes and settings:**

1. **The TileSet.** Open `room_1.tscn`. Add a **TileMapLayer** child of
   `Room` named `Back`. In the Inspector, click **Tile Set** and choose
   **New TileSet**, then click the new TileSet: the **TileSet** panel opens
   at the bottom. Drag `assets/art/workshop_ground.png` from the FileSystem
   dock into the panel's list of tile sources. Godot offers to create the
   tiles in the picture; click **Yes**. Do the same with
   `workshop_back.png`. Then click the arrow next to **Tile Set** in the
   Inspector, choose **Save As...** and save it as
   `res://scenes/workshop_tiles.tres`.
2. **The front layer.** Add a second **TileMapLayer** child of `Room` named
   `Ground`, below `Back` in the Scene dock, and drag
   `scenes/workshop_tiles.tres` onto its **Tile Set**. `Back` is drawn
   first and `Ground` over it.
3. **Solid tiles.** Click the Tile Set in the Inspector to show the
   TileSet's own settings, open **Physics Layers** and click **Add
   Element**. In the TileSet panel, select `workshop_ground`, click
   **Paint**, open **Select a property editor** and choose **Physics Layer
   0**. The square under it is the shape each click paints: the whole tile.
   Click these nine tiles in the sheet: the whole top row except the three
   ledge pieces in the middle, (4, 0) to (6, 0), and the first four tiles
   of the second row. Each one you click turns blue. Leave the fifth tile
   of the second row, the shadow, alone: it is only a picture.
4. **One-way ledges.** Still painting **Physics Layer 0**, change the shape
   before you click the ledges. In the small square editor on the left,
   drag the square's two bottom corners straight up, until the shape
   covers only the top third of the tile: the wooden board is the top 5 of
   the tile's 16 pixels. Under the editor, switch **One Way** on. Now click
   the three ledge tiles, (4, 0), (5, 0) and (6, 0). Leave
   `workshop_back` alone: nothing behind is solid.

   ![The TileSet panel's Paint tool on workshop_ground with Physics Layer 0 chosen (boxed), the square shape in the editor on the left and its One Way switch below it (boxed); the solid tiles in the sheet are tinted](../../docs/img/05/step-04-physics.png)
5. **Paint the room.** Select a layer: the **TileMap** panel opens at the
   bottom, with the tile sources on the left and the tools along its top
   (**Paint**, **Line**, **Rect** and **Bucket**, boxed below; hold the
   mouse over an icon to see its name). Click a tile in the atlas, then
   click or drag in the 2D view. Right-click erases.

   ![The TileMap panel with Ground selected (boxed in the Scene dock) and workshop_ground shown in the atlas; the Paint, Line, Rect and Bucket tools are boxed](../../docs/img/05/step-04-paint.png)

   Paint this map. The numbers count cells; each cell is 16 pixels. The
   room is twice as wide as the screen: step 6 adds a camera that follows
   the runner across it.

   ![The whole room with a cell grid, every column numbered 0 to 39 and every row 0 to 10: a brick ceiling along the top, walls down both ends, floorboards along row 9 with a three-cell pit at columns 14 to 16, three wooden ledges at different heights, and the plaster wall behind with two windows, two shelves, gears, a clock, two lamps and a pipe down the right](../../docs/img/05/step-04-game-map.png)

   Each tile is named here by its place in its sheet, as (column, row),
   counting from 0 at the top left.

   | Layer | Tile in the sheet | Cells (column, row) |
   | --- | --- | --- |
   | Back | plaster (0, 0) | **Rect** from (0, 0) to (39, 10) |
   | Back | darker plaster (1, 0) | (5, 2), (18, 3), (36, 4), (30, 6), (12, 7) |
   | Back | window, top half (0, 1) and (1, 1) | (3, 3) and (4, 3); (32, 2) and (33, 2) |
   | Back | window, bottom half (2, 1) and (3, 1) | (3, 4) and (4, 4); (32, 3) and (33, 3) |
   | Back | shelf, left, middle and right (3, 0), (4, 0), (5, 0) | (10, 3), (11, 3), (12, 3) |
   | Back | shelf, left and right (3, 0), (5, 0) | (24, 2), (25, 2) |
   | Back | gears, large (4, 1) and small (5, 1) | (16, 5) and (17, 4) |
   | Back | clock (6, 1) | (28, 3) |
   | Back | lamp (7, 1) | (6, 6), (35, 6) |
   | Back | broken plaster (2, 0) | (22, 5) |
   | Back | pipe (6, 0) | **Line** down column 38, rows 1 to 8 |
   | Ground | ceiling (2, 1) | **Line** along row 0, columns 0 to 39 |
   | Ground | wall, shaded face (1, 1) | **Line** down column 0, rows 1 to 8 |
   | Ground | wall, lit face (0, 1) | **Line** down column 39, rows 1 to 8 |
   | Ground | floorboards (0, 0) | **Line** along row 9, columns 0 to 12, and columns 18 to 39 |
   | Ground | the floor's end, face on the right (3, 0) | (13, 9) |
   | Ground | the floor's end, face on the left (2, 0) | (17, 9) |
   | Ground | brick (1, 0) | **Line** along row 10, columns 0 to 13, and columns 17 to 39 |
   | Ground | ledge, left end (4, 0) | (8, 6), (20, 5), (27, 7) |
   | Ground | ledge, middle (5, 0) | (9, 6), (21, 5), (22, 5), (28, 7) |
   | Ground | ledge, right end (6, 0) | (10, 6), (23, 5), (29, 7) |

   Paint in the table's order: later rows go over earlier ones. Columns 14
   to 16 of rows 9 and 10 stay empty: that is the pit.
6. **See the shapes.** In the editor's menu, switch on **Debug > Visible
   Collision Shapes**. Switch it off again after this step.

**Code:** none in this step.

**Why it works:** in a side view the TileSet's physics layer is the
ground the runner stands on. Most tiles get the whole square, so the
floor, the walls and the ceiling are solid all over. A ledge gets only a
thin slab along its top, marked **One Way**: a one-way shape stops only
what comes down onto it from above, so the runner can jump up through a
ledge from below and land on top of it. The wall behind is on a layer of
its own with no physics at all, so it can be as busy as you like without
getting in the way.

**Screenshot:** ![The TileSet panel at the bottom of the editor: the tile sources list (boxed) holds workshop_ground and workshop_back, the ground sheet is shown with its tiles outlined, and the Inspector's Tile Set (boxed) is the workshop TileSet](../../docs/img/05/step-04.png)

**Checkpoint:** press **F5**. The left half of the room fills the window:
the screen is 320 pixels wide and the room 640, so the rest is off to the
right until step 6. With **Visible Collision Shapes** on, the ceiling, the
walls and the floor are tinted blue all over, each ledge has a thin blue
strip along its board, and the wall behind has no tint.

![The room running with collision shapes shown, zoomed out for this picture to show all of it: the ceiling, both walls and the floor tinted blue, a thin strip along the top of each ledge, and nothing on the wall behind](../../docs/img/05/step-04-game.png)

**If it goes wrong:**

- *A ledge shows a full blue square instead of a thin strip.* It was
  painted before you changed the shape. Change the shape as in item 4 and
  click that ledge tile again.
- *The pit isn't there.* Rows 9 and 10 were painted with **Rect** right
  across. Right-click the six cells at columns 14 to 16 to erase them.

**Solution:** [solutions/step-04/](solutions/step-04/)

### Step 5: The runner, as a box

**Goal:** build the runner from four picture layers, and make them walk,
run and jump with gravity, with two small allowances that make jumping
feel fair.

**Nodes and settings:**

1. **The runner's scene.** Choose **Scene > New Scene**, click **Other
   Node**, pick **CharacterBody2D** and rename it `Runner`. In the **Node**
   dock, click **Groups**, then **+**, and add it to a new group named
   `runner`.
2. **The doll.** Add a **Node2D** child of `Runner` named `Doll`. The
   picture layers go inside it, so turning `Doll` round turns them all.
3. **The first layer.** Add a **Sprite2D** child of `Doll` named `Body`.
   Drag `assets/art/char_runner_p1_0bas_body_v01.png` onto **Texture**. Set
   **Offset** to (0, −12), switch **Region > Enabled** on and set **Rect**
   to (0, 0, 64, 64): the first cell of the sheet, the runner standing.
4. **The other three layers.** Select `Body` and press **Ctrl+D** three
   times. Rename the copies and drag each one's sheet onto its
   **Texture**, keeping this order:

   | Node | Texture |
   | --- | --- |
   | `Body` | `char_runner_p1_0bas_body_v01.png` |
   | `Wear` | `char_runner_p1_1out_wear_v01.png` |
   | `Hair` | `char_runner_p1_4har_hair_v01.png` |
   | `Cap` | `char_runner_p1_5hat_pcap_v01.png` |

   ![The runner's scene with Body selected (boxed in the Scene dock): the 2D view shows the runner standing on the origin, and the Inspector's Texture, Offset (0, -12) and Region Rect (0, 0, 64, 64) are boxed](../../docs/img/05/step-05-layer.png)
5. **The collision box.** Add a **CollisionShape2D** child of `Runner`
   named `Shape`: **Shape** a new **RectangleShape2D** with **Size** (8, 22),
   and **Position** (0, −11). Its bottom edge is on the scene's origin, at
   the runner's feet.
6. Save the scene as `res://scenes/runner.tscn`, then attach a script to
   `Runner` at `res://scripts/runner.gd`.
7. **Into the room.** Open `room_1.tscn`. Drag `scenes/runner.tscn` onto
   `Room` and set the new `Runner`'s **Position** to (48, 144): the top of
   the floor, near the left wall. Save.

**Code:** replace everything in `scripts/runner.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Runner
extends CharacterBody2D
## The runner. They walk, run while the run action is held, and jump. Two
## small allowances make the jump feel fair: for a moment after walking off
## an edge they can still jump (coyote time), and a jump pressed just before
## landing happens on landing (a jump buffer).

## Walking and running speeds, in pixels per second.
const WALK_SPEED := 60.0
const RUN_SPEED := 120.0
## How fast the speed changes, in pixels per second each second.
const ACCELERATION := 600.0
## The upward speed a jump starts with, and the pull of gravity, in pixels
## per second and per second each second. Together they give a jump 52
## pixels high: enough for a ledge three tiles up.
const JUMP_SPEED := 270.0
const GRAVITY := 700.0
## The fastest the runner falls.
const MAX_FALL := 360.0
## How long after leaving the floor a jump still counts, and how long a
## jump pressed in the air waits for the floor, in seconds.
const COYOTE_TIME := 0.1
const JUMP_BUFFER := 0.1

## The way the runner faces: 1 for right, -1 for left.
var facing := 1

var _since_floor := 0.0
var _since_jump_press := JUMP_BUFFER

@onready var _doll: Node2D = $Doll


func _physics_process(delta: float) -> void:
	var direction := Input.get_axis(&"move_left", &"move_right")
	var top_speed := RUN_SPEED if Input.is_action_pressed(&"run") else WALK_SPEED
	velocity.x = move_toward(velocity.x, direction * top_speed, ACCELERATION * delta)

	# Count the time since the runner last stood on a floor and since jump
	# was last pressed.
	_since_floor = 0.0 if is_on_floor() else _since_floor + delta
	_since_jump_press += delta
	if Input.is_action_just_pressed(&"jump"):
		_since_jump_press = 0.0
	if _since_jump_press < JUMP_BUFFER and _since_floor < COYOTE_TIME:
		velocity.y = -JUMP_SPEED
		# Used up: neither allowance may start a second jump.
		_since_jump_press = JUMP_BUFFER
		_since_floor = COYOTE_TIME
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
whether it is on a floor. Across, the speed eases towards walking or
running speed with `move_toward`, so the runner doesn't start or stop
dead. Down, gravity adds to the falling speed every frame up to a limit,
and a jump sets an upward speed that gravity then wears away; letting go
of jump early wears it away three times as fast, so a tap is a hop and a
held press a full jump. *Coyote time* still allows a jump for a tenth of a
second after walking off an edge, and a *jump buffer* remembers a press
made a tenth of a second before landing: both forgive presses that are a
frame or two out. The runner is one still picture for now. Part 2 brings
it to life.

**Screenshot:** ![The runner's scene with Runner selected: the Scene dock lists Doll with Body, Wear, Hair and Cap, and Shape, each boxed; the 2D view shows the runner standing on the scene's origin](../../docs/img/05/step-05.png)

**Checkpoint:** press **F5**. The runner stands on the floor near the left
wall.

1. Hold **A** (or **Left**, or the left stick): they walk left and turn
   round. Hold **D**: they walk right again. Hold **Shift** (or **X** on a
   controller) as well: they run, twice as fast.
2. Press **Space** (or **A**): they jump. Tap it for a small hop; hold it
   for a full jump.
3. Stand under the first ledge and jump: you pass up through it and land
   on it. Walk off its end: you drop back to the floor.
4. Walk into the pit: you fall out of the bottom of the room. Nothing
   catches you yet; close the window and run the game again.

![The runner half way up through the first ledge, their head and shoulders above its board](../../docs/img/05/step-05-game.png)

**If it goes wrong:**

- *The runner falls through the floor at once.* The floor tiles have no
  collision. Do step 4's item 3 again: the floorboards (0, 0) and the brick
  (1, 0) must be blue.
- *Jumping under a ledge bumps the runner's head instead of passing
  through.* That ledge tile isn't **One Way**. Do step 4's item 4 again.
- *The runner faces the wrong way when walking.* The script turns `Doll`,
  so the four layers must be its children, not `Runner`'s.

**Solution:** [solutions/step-05/](solutions/step-05/)

### Step 6: Title, pause and a camera

**Goal:** start the game from the shell's title screen, play the workshop's
music, follow the runner with a camera, and pause with the shell's pause
menu.

**Nodes and settings:**

1. **From the title.** Open `shell/title.tscn`. Select `Title` and set
   **Game Scene** in the Inspector to `res://scenes/room_1.tscn`. Save.
2. **The main scene.** Open **Project > Project Settings**. Set
   **Application > Run > Main Scene** (`main_scene`) to
   `res://shell/title.tscn`.
3. **A camera.** Open `room_1.tscn`. Add a **Camera2D** child of `Runner`
   named `Camera`, with **Position** (0, −24). Under **Limit**, set **Left**
   to 0, **Top** to −4, **Right** to 640 and **Bottom** to 176.
4. **Music and pause in the room.** Add an **AudioStreamPlayer** child of
   `Room` named `Music`: **Stream**
   `music_workshop_run.wav`, **Autoplay** on, **Bus** `Music`. Drag `shell/pause_menu.tscn` onto `Room`; it is named `PauseMenu`. Click the
   eye next to `PauseMenu` to hide it: in the editor it covers the room,
   and the game shows it when it's needed. Save.

**Code:** none in this step.

**Why it works:** a Camera2D shows the view around
its parent, so as a child of `Runner` it goes wherever they go, 24 pixels
above their feet. Its limits stop it at the room's edges, so it never
shows what lies outside. The room is 176 pixels high and the screen 180,
so the top limit of −4 leaves the floor at the bottom of the screen.
Pausing the tree stops every node whose **Process Mode** is Inherit, which
is the default: the runner's script stops being called. The
pause menu's Process Mode is Always, so it alone keeps working, and its
`pause` action closes it again.

**Screenshot:** ![The game's title screen: the Animation Workshop logo over New Game (in focus), Continue (greyed out), Options and Quit](../../docs/img/05/step-06-game.png)

**Checkpoint:** press **F5**.

1. The title screen shows. Choose **New Game**, then **Slot 1**: the screen
   fades, the room opens and its music plays.
2. Hold **D** and walk right: the view scrolls with the runner and stops
   at the end of the room. Press **Escape** (or **Start**): the pause menu opens and
   the runner stops where they are. Choose **Resume**: they walk on.
3. Pause again and choose **Return to Title**.

![The pause menu over the dimmed room: a panel headed Paused with Resume (in focus), Options, Save and Return to Title, and the prompts Enter Select and Escape Back](../../docs/img/05/step-06-game-pause.png)

**If it goes wrong:** *New Game shows "No game scene yet".* Title's **Game
Scene** is empty: do item 1 again, and save `title.tscn`.

**Solution:** [solutions/step-06/](solutions/step-06/)

### Step 7: Save data for this game

**Goal:** decide what a save holds for this game, which coins are
collected, the checkpoint reached and the times, and check that a save round-trips through the shell's save slots.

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
## This game's save data, kept in the shell's Saves: the coins collected, the
## checkpoint reached, the time the run has taken and the best time for a
## whole run. An autoload, reached as Game.

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## How many coins the workshop holds.
const COINS := 24


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: no coins, at the start, no time spent and no best time yet.
	Saves.defaults = {"coins": [], "checkpoint": 0, "time": 0.0, "best_time": 0.0}


## The numbers of the coins collected so far, each from 0 to COINS - 1.
func coins() -> Array[int]:
	var numbers: Array[int] = []
	# JSON has one kind of number, so a loaded save holds 3.0, not 3.
	for number: Variant in Saves.state.get("coins", []):
		numbers.append(int(number))
	return numbers


## Whether the coin with this number has been collected.
func has_coin(number: int) -> bool:
	return number in coins()


## Records a collected coin. Collecting one twice changes nothing.
func collect(number: int) -> void:
	if has_coin(number):
		return
	var numbers := coins()
	numbers.append(number)
	Saves.state["coins"] = numbers


## The last checkpoint reached: 0 is the start of the workshop.
func checkpoint() -> int:
	return int(Saves.state.get("checkpoint", 0))


## Records a checkpoint. An earlier one never replaces a later one.
func reach(number: int) -> void:
	Saves.state["checkpoint"] = maxi(checkpoint(), number)


## The time this run has taken so far, in seconds.
func time() -> float:
	return float(Saves.state.get("time", 0.0))


## Adds to the time this run has taken.
func add_time(seconds: float) -> void:
	Saves.state["time"] = time() + seconds


## The fastest whole run in this save, in seconds, or 0 if none is finished.
func best_time() -> float:
	return float(Saves.state.get("best_time", 0.0))
```

And replace `scripts/room.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## A room of the workshop. For now it says which save slot it plays in and
## how far that save has got.


func _ready() -> void:
	print("Animation Workshop ready: slot %d, %d of %d coins, checkpoint %d" % [
			Saves.slot, Game.coins().size(), Game.COINS, Game.checkpoint()])
```

**Why it works:** the shell's `Saves` writes and reads the slots, keeps the
`.tmp` and `.bak` files, and checks each save's version, but it knows nothing
about this game. `Game` tells it what a new run holds (`defaults`) and which
version it writes, and keeps its values in `Saves.state`. Autoloads start in
the order listed, so `Game` starts after `Saves` and can set it up. JSON has only one kind
of number, so a loaded list of coins holds `3.0` where `3` was saved;
`coins()` turns each one back into an `int`. There are no coins to collect
yet, so the checkpoint changes the save by hand.

**Screenshot:** ![The game paused over the room: the pause menu's heading reads Saved above Resume, Options, Save and Return to Title](../../docs/img/05/step-07-game.png)

**Checkpoint:**

1. Press **F5**, choose **New Game > Slot 1**. The Output panel shows
   `Animation Workshop ready: slot 1, 0 of 24 coins, checkpoint 0`.
2. Press **Escape** and choose **Save**: the heading says **Saved**. Choose
   **Return to Title**: **Continue** is enabled now.
3. Leave the game running. In the editor, choose **Project > Open User Data
   Folder**, open `saves`, and open `slot_1.json` in Notepad. Change
   `"checkpoint": 0` to `"checkpoint": 2` and save the file.
4. In the game, choose **Continue > Slot 1**. The Output panel shows
   `checkpoint 2`: the game loaded what you saved.

**If it goes wrong:** *Continue > Slot 1 says checkpoint 0 after the edit.*
Notepad didn't save, or the file is broken (a missing comma, say), so the
game loaded the `.bak` copy instead. Fix the file and try again.

**Solution:** [solutions/step-07/](solutions/step-07/)

## Part 2: everything moves

Godot has four ways to make things move, and this part uses each one where
it fits best:

| Tool | What it animates | In this game |
| --- | --- | --- |
| AnimatedSprite2D with SpriteFrames | frames from a sheet, one after another | the runner, steps 8 to 16 |
| AnimationPlayer | any properties on a timeline, plus sounds and method calls | the coin and the door |
| Tween | a property towards a value worked out in code | the platforms and the lift |
| AnimationTree | which AnimationPlayer animation plays, and how one leads to the next | the runner, from step 17 |

### Step 8: SpriteFrames by hand

**Goal:** make the runner's body a sprite that plays animations, and build
its SpriteFrames yourself from the body's sheet.

The starter brings ready-made SpriteFrames for the other three layers. The
body has none: you make it here, and see what those files hold.

**Nodes and settings:**

1. **Change the body's type.** Open `runner.tscn`, right-click `Body` in the
   Doll, choose **Change Type** and pick **AnimatedSprite2D**. Its texture
   and region go: an AnimatedSprite2D takes its pictures from a SpriteFrames
   instead. Check that its **Offset** still reads (0, −12).
2. **A new SpriteFrames.** In the Inspector, click the empty **Sprite
   Frames** field and choose **New SpriteFrames**, then click it: the
   **SpriteFrames** panel opens at the bottom. It has one animation, named
   `default`. Double-click the name and rename it `idle`.
3. **Frames from the sheet.** In the panel's **Animation Frames** toolbar,
   click **Add frames from sprite sheet** (the grid icon) and pick
   `assets/art/char_runner_p1_0bas_body_v01.png`. In the dialog, set
   **Horizontal** and **Vertical** to 8: the sheet is cut into 64 × 64
   cells. Click the first two cells of the top row, in order, then **Add 2
   Frame(s)**.
4. **Walk and run.** Click **Add Animation** (the page icon left of the
   animation list) and name it `walk`. Add the six cells of the second row,
   left to right. Add an animation named `run` with the six cells of the
   third row. Leave every animation's **Loop** on.
5. **Save it as a file.** In the Inspector, click the arrow next to **Sprite
   Frames**, choose **Save As...** and save it as
   `res://scenes/runner_body_frames.tres`. Save the scene.

**Code:** replace everything in `scripts/runner.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Runner
extends CharacterBody2D
## The runner. They walk, run while the run action is held, and jump. Two
## small allowances make the jump feel fair: for a moment after walking off
## an edge they can still jump (coyote time), and a jump pressed just before
## landing happens on landing (a jump buffer). The body plays the animation
## that matches what they do.

## Walking and running speeds, in pixels per second.
const WALK_SPEED := 60.0
const RUN_SPEED := 120.0
## How fast the speed changes, in pixels per second each second.
const ACCELERATION := 600.0
## The upward speed a jump starts with, and the pull of gravity, in pixels
## per second and per second each second. Together they give a jump 52
## pixels high: enough for a ledge three tiles up.
const JUMP_SPEED := 270.0
const GRAVITY := 700.0
## The fastest the runner falls.
const MAX_FALL := 360.0
## How long after leaving the floor a jump still counts, and how long a
## jump pressed in the air waits for the floor, in seconds.
const COYOTE_TIME := 0.1
const JUMP_BUFFER := 0.1

## The way the runner faces: 1 for right, -1 for left.
var facing := 1

var _since_floor := 0.0
var _since_jump_press := JUMP_BUFFER

@onready var _doll: Node2D = $Doll
@onready var _body: AnimatedSprite2D = $Doll/Body


func _physics_process(delta: float) -> void:
	var direction := Input.get_axis(&"move_left", &"move_right")
	var top_speed := RUN_SPEED if Input.is_action_pressed(&"run") else WALK_SPEED
	velocity.x = move_toward(velocity.x, direction * top_speed, ACCELERATION * delta)

	# Count the time since the runner last stood on a floor and since jump
	# was last pressed.
	_since_floor = 0.0 if is_on_floor() else _since_floor + delta
	_since_jump_press += delta
	if Input.is_action_just_pressed(&"jump"):
		_since_jump_press = 0.0
	if _since_jump_press < JUMP_BUFFER and _since_floor < COYOTE_TIME:
		velocity.y = -JUMP_SPEED
		# Used up: neither allowance may start a second jump.
		_since_jump_press = JUMP_BUFFER
		_since_floor = COYOTE_TIME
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
	_body.play(_animation())


# The animation for what the runner is doing. In the air they keep the one
# they had, for now.
func _animation() -> StringName:
	if not is_on_floor():
		return _body.animation
	var speed := absf(velocity.x)
	if speed < 1.0:
		return &"idle"
	# Faster than walking means running, or speeding up towards it.
	return &"walk" if speed <= WALK_SPEED + 1.0 else &"run"
```

**Why it works:** a SpriteFrames is a list of named animations, each a list
of pictures; here every picture is an AtlasTexture, a rectangle cut out of
the sheet, which is what the sprite-sheet dialog makes for each cell you
click. An AnimatedSprite2D shows one animation at a time and `play()` starts
another; asking it to play the one it is already playing changes nothing
(only a non-looping one that has finished starts again), so
`_physics_process` can ask every frame. The runner's speed decides which:
standing still is `idle`, up to walking speed `walk`, faster `run`.

**Screenshot:** ![The SpriteFrames panel at the bottom of the editor with the run animation chosen: the animation list holds idle, run and walk, run plays at the default 5 FPS, and its six frames are shown in a row](../../docs/img/05/step-08.png)

**Checkpoint:** press **F5** and start a new game. The body breathes while
the runner stands, swings its legs as they walk, and strides as they run.
Its clothes, hair and cap don't move yet: they are still the still pictures
from step 5, so the body seems to move inside them. Step 10 fixes that.

![The runner running: the body's legs stride out from under the overalls, which stay in the standing pose with the hair and cap](../../docs/img/05/step-08-game.png)

**If it goes wrong:** *the body shows the whole sheet, or a cell is cut off
at the edges.* The sprite-sheet dialog's **Horizontal** and **Vertical**
weren't 8 when you added frames. Delete the animation's frames and add them
again.

**Solution:** [solutions/step-08/](solutions/step-08/)

### Step 9: Frame timing

**Goal:** give every frame its own length, taken from the milliseconds the
art was drawn with, so the walk has an even beat and the run a long stride,
and add a key that slows the doll down to watch it.

**Nodes and settings:**

1. Open `scenes/runner_body_frames.tres` (double-click it): the SpriteFrames
   panel opens. Choose `idle` and set its **FPS**, the box next to the
   animation list's speed icon, to 100. Each frame now lasts its **Frame
   Duration** in hundredths of a second: 10 ms each.
2. Click each frame and set its **Frame Duration** below the frames. The
   art's timings are in milliseconds, so divide each by 10: 135 ms is 13.5.

   | Animation | FPS | Frame durations |
   | --- | --- | --- |
   | `idle` | 100 | 70, 50 |
   | `walk` | 100 | 13.5 for all six |
   | `run` | 100 | 8, 5.5, 12.5, 8, 5.5, 12.5 |

   Save.

**Code:** replace `scripts/runner.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Runner
extends CharacterBody2D
## The runner. They walk, run while the run action is held, and jump. Two
## small allowances make the jump feel fair: for a moment after walking off
## an edge they can still jump (coyote time), and a jump pressed just before
## landing happens on landing (a jump buffer). The body plays the animation
## that matches what they do. F2 plays the doll at a quarter speed, to watch
## its frames: a debug key, not an action, so it isn't in Options.

## Walking and running speeds, in pixels per second.
const WALK_SPEED := 60.0
const RUN_SPEED := 120.0
## How fast the speed changes, in pixels per second each second.
const ACCELERATION := 600.0
## The upward speed a jump starts with, and the pull of gravity, in pixels
## per second and per second each second. Together they give a jump 52
## pixels high: enough for a ledge three tiles up.
const JUMP_SPEED := 270.0
const GRAVITY := 700.0
## The fastest the runner falls.
const MAX_FALL := 360.0
## The doll's speed in slow motion: a quarter of normal.
const SLOW_MOTION := 0.25
## How long after leaving the floor a jump still counts, and how long a
## jump pressed in the air waits for the floor, in seconds.
const COYOTE_TIME := 0.1
const JUMP_BUFFER := 0.1

## The way the runner faces: 1 for right, -1 for left.
var facing := 1

var _since_floor := 0.0
var _since_jump_press := JUMP_BUFFER

@onready var _doll: Node2D = $Doll
@onready var _body: AnimatedSprite2D = $Doll/Body


func _physics_process(delta: float) -> void:
	var direction := Input.get_axis(&"move_left", &"move_right")
	var top_speed := RUN_SPEED if Input.is_action_pressed(&"run") else WALK_SPEED
	velocity.x = move_toward(velocity.x, direction * top_speed, ACCELERATION * delta)

	# Count the time since the runner last stood on a floor and since jump
	# was last pressed.
	_since_floor = 0.0 if is_on_floor() else _since_floor + delta
	_since_jump_press += delta
	if Input.is_action_just_pressed(&"jump"):
		_since_jump_press = 0.0
	if _since_jump_press < JUMP_BUFFER and _since_floor < COYOTE_TIME:
		velocity.y = -JUMP_SPEED
		# Used up: neither allowance may start a second jump.
		_since_jump_press = JUMP_BUFFER
		_since_floor = COYOTE_TIME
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
	_body.play(_animation())


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key != null and key.pressed and not key.echo and key.physical_keycode == KEY_F2:
		_body.speed_scale = SLOW_MOTION if _body.speed_scale == 1.0 else 1.0


# The animation for what the runner is doing. In the air they keep the one
# they had, for now.
func _animation() -> StringName:
	if not is_on_floor():
		return _body.animation
	var speed := absf(velocity.x)
	if speed < 1.0:
		return &"idle"
	# Faster than walking means running, or speeding up towards it.
	return &"walk" if speed <= WALK_SPEED + 1.0 else &"run"
```

**Why it works:** FPS is how many *units* of time pass each second, and a
frame's duration is how many units it shows for: at 100 FPS a unit is a
hundredth of a second, so every timing the art was drawn with fits, and the
ready-made SpriteFrames for the other layers use the same 100. (1000, for
plain milliseconds, isn't possible: the FPS box stops at 120.) The run's
long frames, 3 and 6, have both feet off the ground, and holding them makes
the stride read as speed; `speed_scale` multiplies an AnimatedSprite2D's
speed, so 0.25 plays every frame four times as long.

**Screenshot:** ![The SpriteFrames panel with run chosen and its third frame selected: FPS reads 100 and Frame Duration reads 12.5, both boxed](../../docs/img/05/step-09.png)

**Checkpoint:** press **F5**, start a new game and walk. Press **F2**: the
body walks at a quarter speed, and you can see each of the six frames.
Hold **Shift** to run: frames 3 and 6, both feet in the air, last longest.
Press **F2** again for normal speed.

![The runner in the third run frame, both feet off the ground: the body has risen inside the overalls, hair and cap, which still stand still](../../docs/img/05/step-09-game.png)

**If it goes wrong:** *the animation races through its frames.* The frame
durations are still 1.0: each frame lasts a hundredth of a second. Set each
frame's duration as in the table.

**Solution:** [solutions/step-09/](solutions/step-09/)

### Step 10: The paper doll in step

**Goal:** animate all four layers of the runner, keep them on the same
frame at every moment, and give the body jump and fall.

**Nodes and settings:**

1. **The body's jump and fall.** Open `scenes/runner_body_frames.tres` and
   add two animations from page 2 of the body's sheet,
   `char_runner_p2_0bas_body_v01.png`, as in step 8, timed as in step 9:

   | Animation | Cells | FPS | Frame durations | Loop |
   | --- | --- | --- | --- | --- |
   | `jump` | the first three of the top row | 100 | 10, 8, 30 | off |
   | `fall` | the first two of the second row | 100 | 15, 15 | on |

   Save.
2. **The other layers.** Open `runner.tscn`. Change `Wear`, `Hair` and
   `Cap` to **AnimatedSprite2D** as you did `Body`, and give each its
   ready-made SpriteFrames from `assets/art`:

   | Node | Sprite Frames |
   | --- | --- |
   | `Wear` | `char_runner_1out_wear_v01.tres` |
   | `Hair` | `char_runner_4har_hair_v01.tres` |
   | `Cap` | `char_runner_5hat_pcap_v01.tres` |

   Check that each **Offset** reads (0, −12). Save.

**Code:** replace `scripts/runner.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Runner
extends CharacterBody2D
## The runner. They walk, run while the run action is held, and jump. Two
## small allowances make the jump feel fair: for a moment after walking off
## an edge they can still jump (coyote time), and a jump pressed just before
## landing happens on landing (a jump buffer). The doll's four layers play
## the animation that matches what they do, all on the same frame. F2 plays the doll at a quarter speed, to watch
## its frames: a debug key, not an action, so it isn't in Options.

## Walking and running speeds, in pixels per second.
const WALK_SPEED := 60.0
const RUN_SPEED := 120.0
## How fast the speed changes, in pixels per second each second.
const ACCELERATION := 600.0
## The upward speed a jump starts with, and the pull of gravity, in pixels
## per second and per second each second. Together they give a jump 52
## pixels high: enough for a ledge three tiles up.
const JUMP_SPEED := 270.0
const GRAVITY := 700.0
## The fastest the runner falls.
const MAX_FALL := 360.0
## The doll's speed in slow motion: a quarter of normal.
const SLOW_MOTION := 0.25
## How long after leaving the floor a jump still counts, and how long a
## jump pressed in the air waits for the floor, in seconds.
const COYOTE_TIME := 0.1
const JUMP_BUFFER := 0.1

## The way the runner faces: 1 for right, -1 for left.
var facing := 1

var _since_floor := 0.0
var _since_jump_press := JUMP_BUFFER

@onready var _doll: Node2D = $Doll
@onready var _body: AnimatedSprite2D = $Doll/Body
# The other three layers. They never play by themselves: they copy the body.
@onready var _followers: Array[AnimatedSprite2D] = [$Doll/Wear, $Doll/Hair, $Doll/Cap]


func _ready() -> void:
	_body.frame_changed.connect(_keep_in_step)


func _physics_process(delta: float) -> void:
	var direction := Input.get_axis(&"move_left", &"move_right")
	var top_speed := RUN_SPEED if Input.is_action_pressed(&"run") else WALK_SPEED
	velocity.x = move_toward(velocity.x, direction * top_speed, ACCELERATION * delta)

	# Count the time since the runner last stood on a floor and since jump
	# was last pressed.
	_since_floor = 0.0 if is_on_floor() else _since_floor + delta
	_since_jump_press += delta
	if Input.is_action_just_pressed(&"jump"):
		_since_jump_press = 0.0
	if _since_jump_press < JUMP_BUFFER and _since_floor < COYOTE_TIME:
		velocity.y = -JUMP_SPEED
		# Used up: neither allowance may start a second jump.
		_since_jump_press = JUMP_BUFFER
		_since_floor = COYOTE_TIME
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
	_body.play(_animation())
	_keep_in_step()


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key != null and key.pressed and not key.echo and key.physical_keycode == KEY_F2:
		_body.speed_scale = SLOW_MOTION if _body.speed_scale == 1.0 else 1.0


# The animation for what the runner is doing.
func _animation() -> StringName:
	if not is_on_floor():
		return &"jump" if velocity.y < 0.0 else &"fall"
	var speed := absf(velocity.x)
	if speed < 1.0:
		return &"idle"
	# Faster than walking means running, or speeding up towards it.
	return &"walk" if speed <= WALK_SPEED + 1.0 else &"run"


# The other layers show the body's animation and frame. The body is the only
# layer that plays, so it alone keeps time, and this runs each time it moves
# on to another frame: the doll can never come apart.
func _keep_in_step() -> void:
	for layer in _followers:
		if layer.animation != _body.animation:
			layer.animation = _body.animation
		layer.frame = _body.frame
```

**Why it works:** four AnimatedSprite2D nodes each keep their own time, so
four of them started together still come apart: each one moves on to the
next frame in its own turn, and for one frame the layers disagree. Here
only the body plays; the others never play by themselves, and
`frame_changed`, the signal the body sends each time it moves to another
frame, copies its animation and frame number onto them before anything is
drawn. One clock, four pictures. In the air the runner plays `jump` while
rising and `fall` once they come down.

**Screenshot:** ![The runner's scene with Cap selected: Body, Wear, Hair and Cap in the Doll are all AnimatedSprite2D nodes, and Cap's Sprite Frames, char_runner_5hat_pcap_v01.tres, is boxed in the Inspector](../../docs/img/05/step-10.png)

**Checkpoint:** press **F5** and start a new game. Walk, run and jump:
cap, hair, overalls and body move as one figure. Press **F2** and walk at a
quarter speed: no layer is ever a frame ahead of another.

![The runner in mid-jump beside a shelf, knees drawn up, every layer in the same pose](../../docs/img/05/step-10-game.png)

**If it goes wrong:** *the game stops with `Invalid set index 'animation'`
or the cap stays still.* One of the layers is still a Sprite2D. Change its
type as in item 2.

**Solution:** [solutions/step-10/](solutions/step-10/)

### Step 11: A coin with AnimationPlayer

**Goal:** make a coin that spins and bobs on one AnimationPlayer timeline,
and plays a second animation when the runner collects it.

**Nodes and settings:**

1. **The coin scene.** Choose **Scene > New Scene**, pick **Area2D** and
   rename it `Coin`. Add it to a new group named `coins`. Give it:
   - a **Sprite2D** named `Sprite`: **Texture**
     `assets/art/workshop_coin.png`, **Animation > Hframes** 6, and
     **Position** (0, −8).
   - a **CollisionShape2D** named `Shape`: a new **CircleShape2D**,
     **Radius** 6, **Position** (0, −8).
   - an **AnimationPlayer** named `Player`.

   Save it as `res://scenes/coin.tscn` and attach a script at
   `res://scripts/coin.gd`.
2. **The spin animation.** Select `Player`: the **Animation** panel opens at
   the bottom. Click **Animation > New** and name it `spin`. Set its length,
   the box with the clock icon at the panel's right, to 1.08, and switch on
   **Animation Looping** (the loop icon next to it).
3. **Frame keys.** Select `Sprite`. With the timeline's cursor at 0, set
   **Frame** to 0 and click the key icon next to **Frame** in the
   Inspector. Godot asks to create the track: click **Create**. Move the
   cursor to 0.09 and key **Frame** 1; carry on every 0.09 s to frame 5 at
   0.45, then frames 0 to 5 again from 0.54 to 0.99: twelve keys. Click the
   track's update mode icon at its right end and choose **Discrete**.
4. **Bob keys.** Key **Position** at 0 as (0, −8), at 0.54 as (0, −10) and
   at 1.08 as (0, −8). Click the track's interpolation icon and choose
   **Cubic**, which rounds the bob off.
5. **Autoplay.** Click the **Autoplay on Load** button (the A in a box) in
   the Animation panel's toolbar, with `spin` chosen.
6. **The collect animation.** **Animation > New**, named `collect`,
   length 0.3, looping off. Key the sprite at 0 and at 0.3: **Position**
   (0, −8) then (0, −20), **Scale** (1, 1) then (1.5, 1.5), and **Modulate**
   white then white with **A** 0. Save.
7. **Coins in the room.** Write `scripts/coin.gd` (below) first: **Number**
   is its `@export`, and the Inspector shows it once the script is saved.
   Open `room_1.tscn`, add a **Node2D** named `Coins`, and put eight coins
   in it, named `Coin0` to `Coin7`, each with its **Number**:

   | Node | Position | Number |
   | --- | --- | --- |
   | `Coin0` | (96, 144) | 0 |
   | `Coin1` | (144, 96) | 1 |
   | `Coin2` | (232, 112) | 2 |
   | `Coin3` | (248, 112) | 3 |
   | `Coin4` | (344, 80) | 4 |
   | `Coin5` | (376, 80) | 5 |
   | `Coin6` | (456, 112) | 6 |
   | `Coin7` | (568, 144) | 7 |

**Code:** `scripts/coin.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Coin
extends Area2D
## A coin. It spins and bobs on its AnimationPlayer's spin animation; when
## the runner touches it, it is collected, plays collect, and is gone.

## Sent when the runner collects the coin.
signal collected(coin: Coin)

## The coin's number in the workshop, from 0 to Game.COINS - 1, which the
## save records.
@export var number := -1

@onready var _player: AnimationPlayer = $Player


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is not Runner:
		return
	# Collected once only: the coin stops noticing bodies straight away.
	set_deferred(&"monitoring", false)
	Game.collect(number)
	collected.emit(self)
	_player.play(&"collect")
	await _player.animation_finished
	queue_free()
```

Replace `scripts/room.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## A room of the workshop. It says which save slot it plays in and how far
## that save has got, and takes away the coins the save has as collected.


func _ready() -> void:
	print("Animation Workshop ready: slot %d, %d of %d coins, checkpoint %d" % [
			Saves.slot, Game.coins().size(), Game.COINS, Game.checkpoint()])
	for coin in get_tree().get_nodes_in_group(&"coins"):
		if is_ancestor_of(coin) and Game.has_coin((coin as Coin).number):
			coin.queue_free()
```

**Why it works:** an AnimationPlayer animates any property of any node
below its parent, each on its own track, all on one timeline. The spin
needs two: the frame number, which must jump from one whole frame to the
next (Discrete), and the position, which may glide (Cubic), so two turns
of the coin ride on one slow bob. Keying a property for the first time
also adds it to a `RESET` animation, which holds each property's value at
rest; Godot puts it back when you save, so the scene is never saved
half-way through an animation. `await _player.animation_finished` waits
for `collect` to end before the coin goes.

**Screenshot:** ![The coin scene with Player selected: the Animation panel shows spin, 1.08 s long and looping, with a Sprite:frame track of twelve keys and a Sprite:position track of three](../../docs/img/05/step-11.png)

**Checkpoint:** press **F5** and start a new game. Eight coins spin and
bob. Walk into the first: it rises, grows and fades in a third of a second.
Collect a few, pause, **Save**, **Return to Title** and **Continue**: the
coins you collected are gone.

![A coin swelling and fading behind the runner as they walk through it, with more coins spinning ahead](../../docs/img/05/step-11-game.png)

**If it goes wrong:** *the coin turns into a blur of frames.* The frame
track isn't Discrete, so the frame number passes through fractions that
round to every frame in between. Set its update mode to Discrete.

**Solution:** [solutions/step-11/](solutions/step-11/)

### Step 12: Keyframes and easing

**Goal:** make a door that swings open on its hinge, and use easing to
make the swing feel heavy.

**Nodes and settings:**

1. **The door scene.** Choose **Scene > New Scene**, pick **StaticBody2D**
   and rename it `Door`; add it to a group named `doors`. Give it:
   - a **Sprite2D** named `Sprite`: **Texture**
     `assets/art/workshop_props.png`, **Region** on, **Rect** (0, 0, 48,
     48), **Offset** (0, −20).
   - a **CollisionShape2D** named `Shape`: a new **RectangleShape2D** of
     **Size** (24, 36), at **Position** (0, −18).
   - an **Area2D** named `Reach`, with its own **CollisionShape2D**: a
     **RectangleShape2D** of **Size** (56, 36) at (0, −18).
   - an **AnimationPlayer** named `Player`.

   Save it as `res://scenes/door.tscn` and attach a script at
   `res://scripts/door.gd`.
2. **The open animation.** In `Player`, make an animation named `open`,
   0.6 s long, not looping. Select `Sprite` and key **Scale** and
   **Position** together at four moments:

   | Time | Scale | Position |
   | --- | --- | --- |
   | 0 | (1, 1) | (0, 0) |
   | 0.45 | (0.2, 1) | (−9.6, 0) |
   | 0.52 | (0.3, 1) | (−8.4, 0) |
   | 0.6 | (0.25, 1) | (−9, 0) |

3. **Easing.** Click the first key of the scale track. In the Inspector,
   set its **Easing** to 0.3. Do the same for the first key of the
   position track. Save.
4. **Into the room.** Open `room_1.tscn` and drag `door.tscn` onto `Room`
   at (600, 144). Save.

**Code:** `scripts/door.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Door
extends StaticBody2D
## A door. It stands shut and solid until the runner, standing by it,
## presses the use action; then it plays its open animation, and once it
## is open the runner can walk through.

## Sent when the door has opened.
signal opened

var is_open := false

var _runner_near := false

@onready var _player: AnimationPlayer = $Player
@onready var _shape: CollisionShape2D = $Shape
@onready var _reach: Area2D = $Reach


func _ready() -> void:
	_reach.body_entered.connect(_on_reach.bind(true))
	_reach.body_exited.connect(_on_reach.bind(false))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"interact") and _runner_near:
		open()


## Opens the door, once.
func open() -> void:
	if is_open:
		return
	is_open = true
	_player.play(&"open")
	await _player.animation_finished
	# Shapes change between physics frames, so the change is deferred.
	_shape.set_deferred(&"disabled", true)
	opened.emit()


func _on_reach(body: Node2D, near: bool) -> void:
	if body is Runner:
		_runner_near = near
```

**Why it works:** seen from the side, a door swinging open turns edge-on,
so its picture narrows; moving it left as it narrows keeps its left edge,
the hinge, still. A key's **Easing** shapes the way to the next key:
1 is a straight line, below 1 starts fast and slows down, above 1 starts
slow. At 0.3 the door swings out quickly and slows into the end, like
something heavy. The two keys after it overshoot and settle, a small bounce
no single curve could give. `Reach` is a bigger area than the door, so the
runner can use it from beside it.

**Screenshot:** ![The door scene's open animation in the Animation panel: Sprite:scale and Sprite:position tracks with four keys each; the first scale key is selected and its Easing, 0.3, is boxed in the Inspector](../../docs/img/05/step-12.png)

**Checkpoint:** press **F5**, start a new game and go to the far end of
the room. Walk into the door: it stops you. Press **E** (or **B** on a
controller): it swings open, fast then slowing, bounces a little, and
stands open; walk through.

![The door part way through its swing beside the runner, narrowed to under half its width as it turns on its left edge](../../docs/img/05/step-12-game.png)

**If it goes wrong:** *the door narrows towards its middle.* The position
keys are missing or have the wrong sign: the door must move *left* as it
narrows.

**Solution:** [solutions/step-12/](solutions/step-12/)

### Step 13: Method tracks and audio tracks

**Goal:** let the open animation itself clear the way at the right moment
and play the door's sounds, and give the coin its chime.

**Nodes and settings:**

1. **The door's sound.** Open `door.tscn` and add an **AudioStreamPlayer**
   named `Sound` on the **SFX** bus.
2. **A method track.** In `open`, click **+ Add Track > Call Method Track**
   and pick `Door`. Right-click the track at 0.3 s, **Insert Key**, and
   choose `_let_through` (write the code below first, so the method is in
   the list).
3. **An audio track.** **+ Add Track > Audio Playback Track**, pick
   `Sound`. Drag `assets/audio/sfx_latch.wav` onto the track at 0, and
   `sfx_door.wav` at 0.1. Save.
4. **The coin's chime.** Open `coin.tscn`, add an **AudioStreamPlayer**
   named `Sound` on the **SFX** bus, and give `collect` an **Audio Playback
   Track** on it with `sfx_coin.wav` at 0. Save.

**Code:** replace `scripts/door.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Door
extends StaticBody2D
## A door. It stands shut and solid until the runner, standing by it,
## presses the use action; then it plays its open animation, which itself
## lets the runner through half way and plays the door's sounds.

## Sent when the door has opened.
signal opened

var is_open := false

var _runner_near := false

@onready var _player: AnimationPlayer = $Player
@onready var _shape: CollisionShape2D = $Shape
@onready var _reach: Area2D = $Reach


func _ready() -> void:
	_reach.body_entered.connect(_on_reach.bind(true))
	_reach.body_exited.connect(_on_reach.bind(false))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"interact") and _runner_near:
		open()


## Opens the door, once.
func open() -> void:
	if is_open:
		return
	is_open = true
	_player.play(&"open")


# Called by the open animation's method track, at the moment the door has
# swung far enough to pass. Shapes change between physics frames, so the
# change is deferred.
func _let_through() -> void:
	_shape.set_deferred(&"disabled", true)
	opened.emit()


func _on_reach(body: Node2D, near: bool) -> void:
	if body is Runner:
		_runner_near = near
```

**Why it works:** a method track calls a function on a node when the
playhead passes its key, and an audio track starts a sound; both keep to
the animation's own time, so they stay right if you change its speed or
length, and you can see and drag them in the timeline. The door no longer
waits for the animation to finish: half way through the swing, when the
gap is wide enough, `_let_through` clears the way. One player can play the
latch and then the hinges although the two clips overlap: an audio track
gives each clip its own voice, up to the AnimationPlayer's **Audio Max
Polyphony** (32), so the hinges starting at 0.1 s don't cut the latch
short.

**Screenshot:** ![The door's open animation: under the Sprite tracks, a Call Method track on Door with one key, _let_through(), at 0.3 s, and an Audio Playback track on Sound whose two clips start at 0 and 0.1 s](../../docs/img/05/step-13.png)

**Checkpoint:** press **F5** and open the door: the latch clicks, the
hinges creak, and you can walk through before the swing has finished.
Collect a coin: it chimes.

**If it goes wrong:** *`_let_through` isn't in the list when you insert the
key.* The script isn't saved, or the track isn't on `Door`. Save the
script and add the track again on the root node.

**Solution:** [solutions/step-13/](solutions/step-13/)

### Step 14: Footsteps on the right frame

**Goal:** play a footstep each time a foot comes down, read from the frame
number, taking two sounds in turn.

**Nodes and settings:** open `runner.tscn` and add an **AudioStreamPlayer**
child of `Runner` named `Steps`, on the **SFX** bus. Leave its **Stream**
empty: the script sets it. Save.

**Code:** replace `scripts/runner.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Runner
extends CharacterBody2D
## The runner. They walk, run while the run action is held, and jump. Two
## small allowances make the jump feel fair: for a moment after walking off
## an edge they can still jump (coyote time), and a jump pressed just before
## landing happens on landing (a jump buffer). The doll's four layers play
## the animation that matches what they do, all on the same frame, and a
## footstep sounds each time a foot lands. F2 plays the doll at a quarter speed, to watch
## its frames: a debug key, not an action, so it isn't in Options.

## Walking and running speeds, in pixels per second.
const WALK_SPEED := 60.0
const RUN_SPEED := 120.0
## How fast the speed changes, in pixels per second each second.
const ACCELERATION := 600.0
## The upward speed a jump starts with, and the pull of gravity, in pixels
## per second and per second each second. Together they give a jump 52
## pixels high: enough for a ledge three tiles up.
const JUMP_SPEED := 270.0
const GRAVITY := 700.0
## The fastest the runner falls.
const MAX_FALL := 360.0
## The frames of walk and run on which a foot comes down.
const CONTACT_FRAMES: Array[int] = [0, 3]
## Two footstep sounds, taken in turn, so the steps don't all sound alike.
const STEP_SOUNDS: Array[AudioStream] = [
	preload("res://assets/audio/sfx_step_a.wav"),
	preload("res://assets/audio/sfx_step_b.wav"),
]
## The doll's speed in slow motion: a quarter of normal.
const SLOW_MOTION := 0.25
## How long after leaving the floor a jump still counts, and how long a
## jump pressed in the air waits for the floor, in seconds.
const COYOTE_TIME := 0.1
const JUMP_BUFFER := 0.1

## The way the runner faces: 1 for right, -1 for left.
var facing := 1

var _since_floor := 0.0
var _since_jump_press := JUMP_BUFFER
var _steps_taken := 0

@onready var _doll: Node2D = $Doll
@onready var _body: AnimatedSprite2D = $Doll/Body
# The other three layers. They never play by themselves: they copy the body.
@onready var _followers: Array[AnimatedSprite2D] = [$Doll/Wear, $Doll/Hair, $Doll/Cap]
@onready var _steps: AudioStreamPlayer = $Steps


func _ready() -> void:
	_body.frame_changed.connect(_on_body_frame_changed)


func _physics_process(delta: float) -> void:
	var direction := Input.get_axis(&"move_left", &"move_right")
	var top_speed := RUN_SPEED if Input.is_action_pressed(&"run") else WALK_SPEED
	velocity.x = move_toward(velocity.x, direction * top_speed, ACCELERATION * delta)

	# Count the time since the runner last stood on a floor and since jump
	# was last pressed.
	_since_floor = 0.0 if is_on_floor() else _since_floor + delta
	_since_jump_press += delta
	if Input.is_action_just_pressed(&"jump"):
		_since_jump_press = 0.0
	if _since_jump_press < JUMP_BUFFER and _since_floor < COYOTE_TIME:
		velocity.y = -JUMP_SPEED
		# Used up: neither allowance may start a second jump.
		_since_jump_press = JUMP_BUFFER
		_since_floor = COYOTE_TIME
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
	_body.play(_animation())
	_keep_in_step()


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key != null and key.pressed and not key.echo and key.physical_keycode == KEY_F2:
		_body.speed_scale = SLOW_MOTION if _body.speed_scale == 1.0 else 1.0


# The animation for what the runner is doing.
func _animation() -> StringName:
	if not is_on_floor():
		return &"jump" if velocity.y < 0.0 else &"fall"
	var speed := absf(velocity.x)
	if speed < 1.0:
		return &"idle"
	# Faster than walking means running, or speeding up towards it.
	return &"walk" if speed <= WALK_SPEED + 1.0 else &"run"


# The other layers show the body's animation and frame. The body is the only
# layer that plays, so it alone keeps time, and this runs each time it moves
# on to another frame: the doll can never come apart.
func _keep_in_step() -> void:
	for layer in _followers:
		if layer.animation != _body.animation:
			layer.animation = _body.animation
		layer.frame = _body.frame


func _on_body_frame_changed() -> void:
	_keep_in_step()
	# The frame number says where the feet are: on a contact frame one has
	# just come down. In the air there is nothing to step on.
	var walking := _body.animation == &"walk" or _body.animation == &"run"
	if walking and is_on_floor() and _body.frame in CONTACT_FRAMES:
		_steps.stream = STEP_SOUNDS[_steps_taken % STEP_SOUNDS.size()]
		_steps.play()
		_steps_taken += 1
```

**Why it works:** the art says where the feet are. In both the walk and the
run, a foot touches the ground on frames 0 and 3, the frames drawn with the
body lowest; the frame number is the most exact clock the game has for
that. `frame_changed` already runs on every new frame to keep the doll in
step, so it also checks for a contact frame. Two recordings taken in turn
keep the steps from sounding like a machine.

**Screenshot:** ![The runner's scene with Steps selected and boxed: an AudioStreamPlayer on the SFX bus with no stream](../../docs/img/05/step-14.png)

**Checkpoint:** press **F5** and walk: one step sound each time a foot
lands, two to each stride, never one while standing or in the air. Run:
the steps come faster. Press **F2**: they slow down with the doll.

**If it goes wrong:** *the steps sound twice as fast as the feet.* The
contact frames are wrong: they are 0 and 3, counting from 0.

**Solution:** [solutions/step-14/](solutions/step-14/)

### Step 15: Moving platforms with Tween

**Goal:** make platforms that travel to and fro, carry the runner, and each
move with their own timing.

**Nodes and settings:**

1. **The platform scene.** Choose **Scene > New Scene**, pick
   **AnimatableBody2D** and rename it `Platform`. Give it a **Sprite2D**
   named `Sprite` (**Texture** `workshop_props.png`, **Region** on, **Rect**
   (96, 0, 48, 48), **Offset** (0, 4)) and a **CollisionShape2D** named
   `Shape`: a new **RectangleShape2D** of **Size** (46, 5) at **Position**
   (0, 2.5), with **One Way Collision** on. Save it as
   `res://scenes/platform.tscn` and attach a script at
   `res://scripts/moving_platform.gd`.
2. **Two platforms.** Write `scripts/moving_platform.gd` (below) first:
   **Travel**, **Duration**, **Pause** and **Transition** are its `@export`s,
   and the Inspector shows them once the script is saved. Open
   `room_1.tscn`, add a **Node2D** named `Platforms`, and put two platforms
   in it:

   | Node | Position | Travel | Duration | Pause | Transition |
   | --- | --- | --- | --- | --- | --- |
   | `AcrossThePit` | (200, 128) | (96, 0) | 2 | 0.5 | Sine |
   | `UpAndDown` | (520, 136) | (0, −56) | 1.5 | 0.8 | Sine |

   Save.

**Code:** `scripts/moving_platform.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name MovingPlatform
extends AnimatableBody2D
## A platform that travels to a point and back for ever, pausing at each
## end. A Tween moves it, and an AnimatableBody2D carries whatever stands on
## it.

## How far it travels from where it starts, in pixels.
@export var travel := Vector2(96, 0)
## How long one way takes, and the pause at each end, in seconds.
@export var duration := 2.0
@export var pause := 0.5
## The shape of its speed: Sine starts and stops gently, Linear doesn't.
@export var transition := Tween.TRANS_SINE


func _ready() -> void:
	var start := position
	# Moving a body is physics work, so the tween steps with the physics.
	var tween := create_tween().set_loops().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(self, "position", start + travel, duration) \
			.set_trans(transition).set_ease(Tween.EASE_IN_OUT)
	tween.tween_interval(pause)
	tween.tween_property(self, "position", start, duration) \
			.set_trans(transition).set_ease(Tween.EASE_IN_OUT)
	tween.tween_interval(pause)
```

**Why it works:** a Tween moves a property to a value over time, and its
steps run one after another: there, a pause, back, a pause, and
`set_loops()` starts again for ever. A Tween suits a platform because its
end points come from the scene (where you put it, and the **Travel** you
set), not from a timeline drawn in advance. **Sine** with **In Out** eases
it away from each end and into the next. An AnimatableBody2D moved this way
carries whatever stands on it, and stepping the tween with the physics
keeps the runner riding smoothly.

**Screenshot:** ![The room's AcrossThePit platform selected: Travel (96, 0), Duration 2, Pause 0.5 and Transition Sine are boxed in the Inspector](../../docs/img/05/step-15.png)

**Checkpoint:** press **F5**. One platform glides to and fro over the pit,
slowing at each end; the other rises and falls near the far end. Jump onto
the first and stand still: it carries you across.

![The runner riding the platform over the pit](../../docs/img/05/step-15-game.png)

**If it goes wrong:** *the runner slides off a moving platform, or jitters
on it.* The tween isn't stepping with the physics: check
`set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)`.

**Solution:** [solutions/step-15/](solutions/step-15/)

### Step 16: Sequences that wait: `tween_await`

**Goal:** make a lift that waits for the runner to step on, rises, waits
for them to step off, and comes down again: one Tween that waits for
signals.

**Nodes and settings:**

1. **The lift scene.** Choose **Scene > New Scene**, pick
   **AnimatableBody2D** and rename it `Lift`. Give it a **Sprite2D** named
   `Sprite` (**Rect** (144, 0, 48, 48) of `workshop_props.png`, **Offset**
   (0, 4)), a **CollisionShape2D** named `Shape` like the platform's (46 × 5
   at (0, 2.5), **One Way Collision** on), an **Area2D** named `Deck` with a
   **RectangleShape2D** of (40, 8) at (0, −4), and an **AudioStreamPlayer**
   named `Sound` with `sfx_lift.wav` on the **SFX** bus. Save it as
   `res://scenes/lift.tscn` and attach a script at `res://scripts/lift.gd`.
2. **Into the room.** Open `room_1.tscn` and drag `lift.tscn` onto `Room`
   at (296, 144): on the floor just past the pit, under the second ledge.
   Save.

**Code:** `scripts/lift.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Lift
extends AnimatableBody2D
## A lift. It waits at the bottom until the runner steps on, rises, waits at
## the top until they step off, and comes down again. One Tween runs it all,
## pausing on the two signals with tween_await.

## Sent when the runner steps onto the deck, and when they step off.
signal boarded
signal stepped_off

## How far it rises, in pixels, and how long the ride takes, in seconds.
@export var rise := 64.0
@export var duration := 1.5

var _rider_on := false

@onready var _deck: Area2D = $Deck
@onready var _sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	_deck.body_entered.connect(_on_deck.bind(true))
	_deck.body_exited.connect(_on_deck.bind(false))
	var start := position
	var tween := create_tween().set_loops().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	# The tween stops here until boarded is sent, however long that takes.
	tween.tween_await(boarded)
	tween.tween_interval(0.3)
	tween.tween_callback(_sound.play)
	tween.tween_property(self, "position", start + Vector2(0, -rise), duration) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_callback(_go_down_if_left)
	tween.tween_await(stepped_off)
	tween.tween_interval(0.5)
	tween.tween_callback(_sound.play)
	tween.tween_property(self, "position", start, duration) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_callback(_go_again_if_aboard)


func _on_deck(body: Node2D, on: bool) -> void:
	if body is not Runner:
		return
	_rider_on = on
	if on:
		boarded.emit()
	else:
		stepped_off.emit()


# Someone who stepped on while the lift was coming down is still aboard at
# the bottom. The tween starts its next round, and its wait for boarded, only
# after this callback, so the signal is sent a moment later.
func _go_again_if_aboard() -> void:
	if _rider_on:
		boarded.emit.call_deferred()


# The mirror of that: someone who stepped off during the wait or the ride up
# has gone before the tween waits for stepped_off, so it is sent again.
func _go_down_if_left() -> void:
	if not _rider_on:
		stepped_off.emit.call_deferred()
```

**Why it works:** `tween_await(signal)`, new in Godot 4.7, is a step that
waits until the signal is sent, however long that is; the next step starts
straight after. So the lift's whole life is one readable list: wait to be
boarded, rise, wait to be left, come down. The `Deck` area sends the
signals as the runner steps on and off. An `AwaitTweener` can also give up:
`.set_timeout(5)` after `tween_await` would go on after five seconds even if
nobody came. A signal sent while the tween is busy with another step is
missed, so the gaps are covered both ways: someone who steps on while the
lift is coming down is already aboard when it lands, so the last step sends
`boarded` again for them, and someone who steps off during the wait or the
rise is gone before the wait for `stepped_off`, so the step before it sends
that again.

**Screenshot:** ![The lift scene: Sprite, Shape, Deck with its Shape, and Sound boxed under Lift in the Scene dock, and Lift's Rise, 64, and Duration, 1.5, in the Inspector](../../docs/img/05/step-16.png)

**Checkpoint:** press **F5**, cross the pit and stand on the lift: after a
moment it rises to the second ledge, and stays while you stay. Walk off
onto the ledge: half a second later it goes back down.

![The runner riding the lift at the top, level with the ledge beside it](../../docs/img/05/step-16-game.png)

**If it goes wrong:** *the lift never moves.* `Deck` doesn't notice the
runner: its shape must sit just above the deck, where the runner's feet
are, at (0, −4).

**Solution:** [solutions/step-16/](solutions/step-16/)

### Step 17: AnimationTree, through the drawn transitions

**Goal:** move the runner's animations to an AnimationPlayer and let an
AnimationTree choose between them, going from walk to run and back through
the two transition animations drawn for it.

An AnimationTree can't drive an AnimatedSprite2D: it plays Animation
resources, an AnimationPlayer's or a library of its own. So the doll's frames
become animations first, in an AnimationPlayer, where the Animation panel can
play and edit each one.

**Nodes and settings:**

1. **The layers become sprites again.** Open `runner.tscn`. Change `Body`,
   `Wear`, `Hair` and `Cap` back to **Sprite2D**. Give each its page 1
   sheet as **Texture** (as in step 5), set **Animation > Hframes** and
   **Vframes** to 8, and leave **Offset** at (0, −12).
2. **The doll's script.** Attach `res://scripts/doll.gd` to `Doll`, with
   the code below. It has two properties, **Page** and **Cell**: setting
   them moves all four layers at once.
3. **Make the animations.** Make `scripts/animation_maker.gd` and
   `scripts/make_runner_animations.gd` with the code below. Open
   `make_runner_animations.gd` in the Script editor and choose **File >
   Run** (Ctrl+Shift+X). The Output panel shows
   `runner_animations.tres: OK`.
4. **The player.** Add an **AnimationPlayer** child of `Runner` named
   `Animator`. In the Animation panel choose **Animation > Manage
   Animations...**, click **Load Library** and pick
   `scenes/runner_animations.tres`. Its nine animations appear under a
   row named `runner_animations`, which makes their full names
   `runner_animations/walk` and so on. The code calls them plain `walk`,
   so make it the player's main library: double-click
   `runner_animations`, delete the name, and press **Enter**. The row
   now reads **[Global]**. Click **OK**.
5. **Look at walk.** Choose `walk` in the Animation panel: two tracks,
   `Doll:page` and `Doll:cell`, with a key on each frame's start, and a
   Call Method track with `_footstep` at 0 and 0.405, the two contact frames.
6. **The tree.** Add an **AnimationTree** child of `Runner` named `Tree`.
   Set **Anim Player** to `Animator`, **Tree Root** to a new
   **AnimationNodeStateMachine**, and **Callback Mode Process** to
   **Physics**. Switch **Active** on.
7. **The state machine.** The **AnimationTree** panel opens at the bottom.
   Right-click and **Add Animation** for each of `idle`, `walk`,
   `walk_to_run`, `run`, `run_to_walk`, `jump` and `fall`, and lay them
   out as in the screenshot. A new state machine puts **Start** where
   `walk` goes, so drag Start to the left first. With the **Connect** tool,
   draw transitions:

   | From | To | Switch Mode | Advance Mode |
   | --- | --- | --- | --- |
   | Start | `idle` | Immediate | Auto |
   | `idle` | `walk` | Immediate | Enabled |
   | `walk` | `idle` | Immediate | Enabled |
   | `walk` | `walk_to_run` | Immediate | Enabled |
   | `walk_to_run` | `run` | At End | Auto |
   | `run` | `run_to_walk` | Immediate | Enabled |
   | `run_to_walk` | `walk` | At End | Auto |

   Set every transition's **Xfade Time** to 0. Save.

**Code:** `scripts/doll.gd`:

```gdscript
# SPDX-License-Identifier: MIT
@tool
class_name Doll
extends Node2D
## The runner's four picture layers, moved as one. Each layer is a Sprite2D
## showing one cell of its sheet; an animation only has to set which page
## and which cell, and every layer follows.

## Each layer's two pages, by the layer's name.
const SHEETS: Dictionary[String, Array] = {
	"Body": [preload("res://assets/art/char_runner_p1_0bas_body_v01.png"),
			preload("res://assets/art/char_runner_p2_0bas_body_v01.png")],
	"Wear": [preload("res://assets/art/char_runner_p1_1out_wear_v01.png"),
			preload("res://assets/art/char_runner_p2_1out_wear_v01.png")],
	"Hair": [preload("res://assets/art/char_runner_p1_4har_hair_v01.png"),
			preload("res://assets/art/char_runner_p2_4har_hair_v01.png")],
	"Cap": [preload("res://assets/art/char_runner_p1_5hat_pcap_v01.png"),
			preload("res://assets/art/char_runner_p2_5hat_pcap_v01.png")],
}

## The page of the sheets the cell is on: 1 or 2.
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
	for layer: Sprite2D in get_children():
		layer.texture = SHEETS[layer.name][page - 1]
		layer.frame_coords = cell
```

`scripts/animation_maker.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name AnimationMaker
extends RefCounted
## Turns a SpriteFrames into an AnimationLibrary for the Doll: for each of its
## animations, an Animation with a Doll:page track and a Doll:cell track,
## keyed at the same moments and with the same timing: a frame lasts its
## duration divided by its animation's FPS, in seconds.


static func make(frames: SpriteFrames) -> AnimationLibrary:
	var library := AnimationLibrary.new()
	for anim_name in frames.get_animation_names():
		var animation := Animation.new()
		var page := animation.add_track(Animation.TYPE_VALUE)
		animation.track_set_path(page, "Doll:page")
		animation.value_track_set_update_mode(page, Animation.UPDATE_DISCRETE)
		var cell := animation.add_track(Animation.TYPE_VALUE)
		animation.track_set_path(cell, "Doll:cell")
		animation.value_track_set_update_mode(cell, Animation.UPDATE_DISCRETE)
		var time := 0.0
		for i in frames.get_frame_count(anim_name):
			var texture := frames.get_frame_texture(anim_name, i) as AtlasTexture
			# The sheet's file name says its page: ..._p1_... or ..._p2_...
			var on_page := 2 if texture.atlas.resource_path.contains("_p2_") else 1
			if i == 0:
				animation.track_insert_key(page, 0.0, on_page)
			animation.track_insert_key(cell, time, Vector2i(texture.region.position / 64.0))
			time += frames.get_frame_duration(anim_name, i) / frames.get_animation_speed(anim_name)
		animation.length = time
		if frames.get_animation_loop(anim_name):
			animation.loop_mode = Animation.LOOP_LINEAR
		library.add_animation(anim_name, animation)
	return library
```

`scripts/make_runner_animations.gd`:

```gdscript
# SPDX-License-Identifier: MIT
@tool
extends EditorScript
## Run once from the Script editor (File > Run, or Ctrl+Shift+X): writes the
## runner's animations, made from the overalls layer's SpriteFrames, which
## has all nine of them, to scenes/runner_animations.tres, with a footstep
## call on each frame of walk and run where a foot comes down.

const FRAMES := "res://assets/art/char_runner_1out_wear_v01.tres"
const OUT := "res://scenes/runner_animations.tres"
## The contact frames' times in walk and run, in seconds: frames 0 and 3.
const STEP_TIMES: Dictionary[String, Array] = {"walk": [0.0, 0.405], "run": [0.0, 0.26]}


func _run() -> void:
	var library := AnimationMaker.make(load(FRAMES) as SpriteFrames)
	for anim_name: String in STEP_TIMES:
		var animation := library.get_animation(anim_name)
		var calls := animation.add_track(Animation.TYPE_METHOD)
		# "." is the AnimationPlayer's root node: the Runner.
		animation.track_set_path(calls, ".")
		for time: float in STEP_TIMES[anim_name]:
			animation.track_insert_key(calls, time, {"method": &"_footstep", "args": []})
	print("runner_animations.tres: ", error_string(ResourceSaver.save(library, OUT)))
```

Replace `scripts/runner.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Runner
extends CharacterBody2D
## The runner. They walk, run while the run action is held, and jump. Two
## small allowances make the jump feel fair: for a moment after walking off
## an edge they can still jump (coyote time), and a jump pressed just before
## landing happens on landing (a jump buffer). An AnimationTree plays the
## doll's animations: the runner only says which one they want, and the
## tree's state machine finds the way there, through the drawn transitions
## between walking and running. A footstep sounds each time a foot lands. F2 plays the whole game at a quarter speed, to watch
## the doll's frames, until F2 again or the runner leaves the room: a debug
## key, not an action, so it isn't in Options.

## Walking and running speeds, in pixels per second.
const WALK_SPEED := 60.0
const RUN_SPEED := 120.0
## How fast the speed changes, in pixels per second each second.
const ACCELERATION := 600.0
## The upward speed a jump starts with, and the pull of gravity, in pixels
## per second and per second each second. Together they give a jump 52
## pixels high: enough for a ledge three tiles up.
const JUMP_SPEED := 270.0
const GRAVITY := 700.0
## The fastest the runner falls.
const MAX_FALL := 360.0
## Two footstep sounds, taken in turn, so the steps don't all sound alike.
const STEP_SOUNDS: Array[AudioStream] = [
	preload("res://assets/audio/sfx_step_a.wav"),
	preload("res://assets/audio/sfx_step_b.wav"),
]
## The game's speed in slow motion: a quarter of normal.
const SLOW_MOTION := 0.25
## How long after leaving the floor a jump still counts, and how long a
## jump pressed in the air waits for the floor, in seconds.
const COYOTE_TIME := 0.1
const JUMP_BUFFER := 0.1

## The way the runner faces: 1 for right, -1 for left.
var facing := 1

var _since_floor := 0.0
var _since_jump_press := JUMP_BUFFER
var _steps_taken := 0

@onready var _doll: Node2D = $Doll
@onready var _steps: AudioStreamPlayer = $Steps
# The state machine's playback: what it is playing, and where it is going.
@onready var _playback := $Tree.get(&"parameters/playback") as AnimationNodeStateMachinePlayback


func _physics_process(delta: float) -> void:
	var direction := Input.get_axis(&"move_left", &"move_right")
	var top_speed := RUN_SPEED if Input.is_action_pressed(&"run") else WALK_SPEED
	velocity.x = move_toward(velocity.x, direction * top_speed, ACCELERATION * delta)

	# Count the time since the runner last stood on a floor and since jump
	# was last pressed.
	_since_floor = 0.0 if is_on_floor() else _since_floor + delta
	_since_jump_press += delta
	if Input.is_action_just_pressed(&"jump"):
		_since_jump_press = 0.0
	if _since_jump_press < JUMP_BUFFER and _since_floor < COYOTE_TIME:
		velocity.y = -JUMP_SPEED
		# Used up: neither allowance may start a second jump.
		_since_jump_press = JUMP_BUFFER
		_since_floor = COYOTE_TIME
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
	_playback.travel(_animation())


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key != null and key.pressed and not key.echo and key.physical_keycode == KEY_F2:
		Engine.time_scale = SLOW_MOTION if Engine.time_scale == 1.0 else 1.0


# F2's slow motion is for this room: leaving it, for the title or the next
# room, puts the game back to full speed.
func _exit_tree() -> void:
	Engine.time_scale = 1.0


# The animation for what the runner is doing.
func _animation() -> StringName:
	if not is_on_floor():
		return &"jump" if velocity.y < 0.0 else &"fall"
	var speed := absf(velocity.x)
	if speed < 1.0:
		return &"idle"
	# Faster than walking means running, or speeding up towards it.
	return &"walk" if speed <= WALK_SPEED + 1.0 else &"run"


# Called by the walk and run animations' method tracks, on the frames where
# a foot comes down. In the air there is nothing to step on.
func _footstep() -> void:
	if not is_on_floor():
		return
	_steps.stream = STEP_SOUNDS[_steps_taken % STEP_SOUNDS.size()]
	_steps.play()
	_steps_taken += 1
```

**Why it works:** the AnimationMaker reads a SpriteFrames, the one place the
timing already lives, and writes each animation as two discrete tracks,
**Page** and **Cell**, keyed at the frames' own times: nothing to
type by hand, and a `@tool` script on the doll means the editor shows each
cell as you scrub. The runner no longer chooses frames: it tells the state
machine where it wants to be, and `travel()` finds the way there along the
transitions. From walk to run the only way is through `walk_to_run`, a
two-frame lean drawn for that moment, and back through `run_to_walk`; an
**At End** transition waits for the drawn frames to finish. Frame art can't
be cross-faded like a 3D skeleton (half a walk frame and half a run frame
is not a picture), so the transitions are drawn instead, and every Xfade
Time is 0. A state with no way to it, such as jump, is jumped to at once.
Footsteps are now method keys in the walk and run animations, put there by
the editor script at the contact frames' times; **F2**
slows the whole game, `Engine.time_scale`, since the tree has no speed of
its own to set. `Engine.time_scale` outlives the scene, so `_exit_tree` sets
it back to 1 when the runner leaves the room; without it, the title would
fade and the toasts slide at a quarter speed too.

**Screenshot:** ![The AnimationTree panel showing the state machine: Start leads to idle, idle and walk join both ways, walk leads through walk_to_run to run and run back through run_to_walk to walk, jump and fall stand on their own, and End is on the right](../../docs/img/05/step-17.png)

**Checkpoint:** press **F5**, start a new game and walk. Hold **Shift**:
for a moment the runner leans forward into the run, then runs. Let go of
**Shift**: they sit back on their heels, then walk. Press **F2** to watch
it slowly. Jump: jump and fall play as before.

![The runner in walk_to_run, the drawn step between walk and run: leaning forward in a long stride, the arms swinging](../../docs/img/05/step-17-game.png)

**If it goes wrong:**

- *Nothing moves: the runner stays in one pose.* The tree isn't **Active**,
  or its **Anim Player** is empty.
- *Running starts with a jump straight to the run pose.* The transitions
  from `walk` through `walk_to_run` to `run` are missing, so `travel()`
  finds no way and jumps.

**Solution:** [solutions/step-17/](solutions/step-17/)

### Step 18: Land and push, a crate and a switch

**Goal:** add a landing crouch and a push to the state machine, and a crate
the runner pushes onto a switch that opens the door.

**Nodes and settings:**

1. **Two more states.** In the Tree's state machine add `land` and `push`,
   and a transition from `land` to `idle`, **At End**, **Auto**, **Xfade
   Time** 0.
2. **The crate.** Choose **Scene > New Scene**, pick **CharacterBody2D**,
   rename it `Crate` and add it to a group named `crates`. Give it a
   **Sprite2D** named `Sprite` (**Rect** (48, 0, 48, 48) of
   `workshop_props.png`, **Offset** (0, −20)) and a **CollisionShape2D**
   named `Shape`: a **RectangleShape2D** of (20, 20) at (0, −10). Save it as
   `res://scenes/crate.tscn` and attach `res://scripts/crate.gd`.
3. **The switch.** Choose **Scene > New Scene**, pick **Area2D**, rename it
   `Switch`. Give it a **Sprite2D** named `Sprite` (**Rect** (192, 0, 48,
   48), **Offset** (0, −20)), a **CollisionShape2D** named `Shape` (a
   **RectangleShape2D** of (14, 6) at (0, −3)) and an **AudioStreamPlayer**
   named `Sound` with `sfx_switch.wav` on **SFX**. Save it as
   `res://scenes/floor_switch.tscn` and attach `res://scripts/floor_switch.gd`.
4. **In the room.** Open `room_1.tscn`. Add the switch at (480, 144) and the
   crate at (420, 144), below `Runner` in the Scene dock. Write the code
   below first: **Needs Switch** is new in `door.gd`, and `pressed` is
   `floor_switch.gd`'s signal. Then select `Door` and switch **Needs
   Switch** on. Select `Switch`, open the **Node** dock's
   **Signals**, double-click `pressed`, pick `Door` and type `open` as the
   method. Save.

**Code:** `scripts/crate.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Crate
extends CharacterBody2D
## A crate. It falls like the runner, and slides along the floor while the
## runner pushes it, stopping as soon as they stop. Once it has dropped into
## a switch it stays there.

const GRAVITY := 700.0
const MAX_FALL := 360.0
## How quickly it stops once nobody pushes, in pixels per second each second.
const FRICTION := 800.0
## How long a push keeps it going, in seconds. A runner pushing stops dead
## against the crate and needs a few frames to touch it again; the crate
## keeps sliding between those touches.
const PUSH_HOLD := 0.1

var _push_left := 0.0
var _settled := false
# Where a switch will hold the crate, once its middle gets there.
var _stop := INF
var _from_left := true


## Called by the runner when they push: the crate moves at this speed
## across for the next moment.
func push(speed: float) -> void:
	if _settled:
		return
	velocity.x = speed
	_push_left = PUSH_HOLD


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)
	move_and_slide()
	if _stop != INF and not _settled:
		var there := global_position.x >= _stop if _from_left else global_position.x <= _stop
		if there:
			_settled = true
			global_position.x = _stop
			velocity.x = 0.0
	_push_left = maxf(_push_left - delta, 0.0)
	if _push_left == 0.0:
		velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)


## Drops the crate into a switch at this x: once its middle gets there it
## stops for good, so it can't be pushed on past the switch and into the way.
func settle_at(x: float) -> void:
	_stop = x
	_from_left = global_position.x < x
```

`scripts/floor_switch.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name FloorSwitch
extends Area2D
## A switch in the floor that only something heavy presses: a crate. The
## crate drops into it and stays, and the switch stays down.

## Sent once, when a crate first presses the switch.
signal pressed

const UP := Rect2(192, 0, 48, 48)
const DOWN := Rect2(240, 0, 48, 48)

var is_pressed := false

@onready var _sprite: Sprite2D = $Sprite
@onready var _sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is not Crate or is_pressed:
		return
	is_pressed = true
	(body as Crate).settle_at(global_position.x)
	_sprite.region_rect = DOWN
	_sound.play()
	pressed.emit()
```

Replace `scripts/door.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Door
extends StaticBody2D
## A door. It stands shut and solid until the runner, standing by it,
## presses the use action, or, if it needs a switch, until something calls
## open(); then it plays its open animation, which itself
## lets the runner through half way and plays the door's sounds.

## Sent when the door has opened.
signal opened

## Whether only a switch can open it: then the use action does nothing.
@export var needs_switch := false

var is_open := false

var _runner_near := false

@onready var _player: AnimationPlayer = $Player
@onready var _shape: CollisionShape2D = $Shape
@onready var _reach: Area2D = $Reach


func _ready() -> void:
	_reach.body_entered.connect(_on_reach.bind(true))
	_reach.body_exited.connect(_on_reach.bind(false))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"interact") and _runner_near and not needs_switch:
		open()


## Opens the door, once.
func open() -> void:
	if is_open:
		return
	is_open = true
	_player.play(&"open")


# Called by the open animation's method track, at the moment the door has
# swung far enough to pass. Shapes change between physics frames, so the
# change is deferred.
func _let_through() -> void:
	_shape.set_deferred(&"disabled", true)
	opened.emit()


func _on_reach(body: Node2D, near: bool) -> void:
	if body is Runner:
		_runner_near = near
```

And `scripts/runner.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Runner
extends CharacterBody2D
## The runner. They walk, run while the run action is held, and jump. Two
## small allowances make the jump feel fair: for a moment after walking off
## an edge they can still jump (coyote time), and a jump pressed just before
## landing happens on landing (a jump buffer). An AnimationTree plays the
## doll's animations: the runner only says which one they want, and the
## tree's state machine finds the way there, through the drawn transitions
## between walking and running. They land with a crouch, push crates, and a
## footstep sounds each time a foot comes down. F2 plays the whole game at a quarter speed, to watch
## the doll's frames, until F2 again or the runner leaves the room: a debug
## key, not an action, so it isn't in Options.

## Walking and running speeds, in pixels per second.
const WALK_SPEED := 60.0
const RUN_SPEED := 120.0
## How fast the speed changes, in pixels per second each second.
const ACCELERATION := 600.0
## The upward speed a jump starts with, and the pull of gravity, in pixels
## per second and per second each second. Together they give a jump 52
## pixels high: enough for a ledge three tiles up.
const JUMP_SPEED := 270.0
const GRAVITY := 700.0
## The fastest the runner falls.
const MAX_FALL := 360.0
## Two footstep sounds, taken in turn, so the steps don't all sound alike.
const STEP_SOUNDS: Array[AudioStream] = [
	preload("res://assets/audio/sfx_step_a.wav"),
	preload("res://assets/audio/sfx_step_b.wav"),
]
## How long the landing crouch lasts: the land animation's 80 + 100 ms.
const LAND_TIME := 0.18
## How fast the runner must come down for it to count as a landing, in
## pixels per second: stepping off a kerb, or arriving at the start, doesn't.
const LAND_SPEED := 120.0
## How fast the runner pushes a crate along, in pixels per second, and how
## long the push animation goes on after the last touch, so it doesn't flicker
## between the touches.
const PUSH_SPEED := 40.0
const PUSH_HOLD := 0.15
## The game's speed in slow motion: a quarter of normal.
const SLOW_MOTION := 0.25
## How long after leaving the floor a jump still counts, and how long a
## jump pressed in the air waits for the floor, in seconds.
const COYOTE_TIME := 0.1
const JUMP_BUFFER := 0.1

## The way the runner faces: 1 for right, -1 for left.
var facing := 1

var _since_floor := 0.0
var _since_jump_press := JUMP_BUFFER
var _steps_taken := 0
var _landing := 0.0
var _push_left := 0.0

@onready var _doll: Node2D = $Doll
@onready var _steps: AudioStreamPlayer = $Steps
# The state machine's playback: what it is playing, and where it is going.
@onready var _playback := $Tree.get(&"parameters/playback") as AnimationNodeStateMachinePlayback


func _physics_process(delta: float) -> void:
	var direction := Input.get_axis(&"move_left", &"move_right")
	var top_speed := RUN_SPEED if Input.is_action_pressed(&"run") else WALK_SPEED
	velocity.x = move_toward(velocity.x, direction * top_speed, ACCELERATION * delta)

	# Count the time since the runner last stood on a floor and since jump
	# was last pressed.
	_since_floor = 0.0 if is_on_floor() else _since_floor + delta
	_since_jump_press += delta
	if Input.is_action_just_pressed(&"jump"):
		_since_jump_press = 0.0
	if _since_jump_press < JUMP_BUFFER and _since_floor < COYOTE_TIME:
		velocity.y = -JUMP_SPEED
		# Used up: neither allowance may start a second jump.
		_since_jump_press = JUMP_BUFFER
		_since_floor = COYOTE_TIME
	elif not is_on_floor():
		velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)
	# Letting go of jump early cuts the rise short.
	if velocity.y < 0.0 and not Input.is_action_pressed(&"jump"):
		velocity.y = move_toward(velocity.y, 0.0, GRAVITY * 2.0 * delta)

	var was_on_floor := is_on_floor()
	var fall_speed := velocity.y
	move_and_slide()
	if is_on_floor() and not was_on_floor and fall_speed > LAND_SPEED:
		_landing = LAND_TIME
	_landing = maxf(_landing - delta, 0.0)
	_push_crates(direction, delta)

	if direction != 0.0:
		facing = 1 if direction > 0.0 else -1
	# The doll is drawn facing right; a negative X scale turns it round.
	_doll.scale.x = facing
	_playback.travel(_animation())


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key != null and key.pressed and not key.echo and key.physical_keycode == KEY_F2:
		Engine.time_scale = SLOW_MOTION if Engine.time_scale == 1.0 else 1.0


# F2's slow motion is for this room: leaving it, for the title or the next
# room, puts the game back to full speed.
func _exit_tree() -> void:
	Engine.time_scale = 1.0


# Pushes any crate the runner walked into along the floor.
func _push_crates(direction: float, delta: float) -> void:
	_push_left = maxf(_push_left - delta, 0.0)
	if not is_on_floor() or direction == 0.0:
		_push_left = 0.0
		return
	for i in get_slide_collision_count():
		var hit := get_slide_collision(i)
		var crate := hit.get_collider() as Crate
		# Only a crate met side-on, in the way the runner is going.
		if crate != null and hit.get_normal().x * direction < -0.5:
			crate.push(direction * PUSH_SPEED)
			_push_left = PUSH_HOLD


# The animation for what the runner is doing.
func _animation() -> StringName:
	if not is_on_floor():
		return &"jump" if velocity.y < 0.0 else &"fall"
	if _landing > 0.0:
		return &"land"
	if _push_left > 0.0:
		return &"push"
	var speed := absf(velocity.x)
	if speed < 1.0:
		return &"idle"
	# Faster than walking means running, or speeding up towards it.
	return &"walk" if speed <= WALK_SPEED + 1.0 else &"run"


# Called by the walk and run animations' method tracks, on the frames where
# a foot comes down. In the air there is nothing to step on.
func _footstep() -> void:
	if not is_on_floor():
		return
	_steps.stream = STEP_SOUNDS[_steps_taken % STEP_SOUNDS.size()]
	_steps.play()
	_steps_taken += 1
```

**Why it works:** after `move_and_slide()` the runner can ask what it ran
into; a crate met side-on gets pushed, slower than walking. Pushing is
jerky by nature: the runner stops dead against the crate, the crate moves
on, and the runner takes a few frames to touch it again. Each side holds a
push for a moment, so the crate glides and the push animation doesn't
flicker between push and walk. A landing only counts after a real fall,
faster than 120 pixels a second, so stepping off a kerb doesn't crouch.
The crate drops into the switch and stays, so it can never be shoved past
it into the doorway, and the switch's `pressed` signal opens the door: the
door doesn't know the switch exists.

**Screenshot:** ![The room scene with Switch selected and its Node dock on Signals: pressed is connected to Door's open](../../docs/img/05/step-18.png)

**Checkpoint:** press **F5**. Jump and land: a short crouch. Cross the pit,
walk into the crate and keep walking: the runner leans into it and it
slides. Push it onto the switch: it clicks down, the door swings open, and
the crate won't go any further. Jump over it and walk through the door.
Pressing **E** at the door before that does nothing.

![The runner leaning into the crate, pushing it towards the switch in the floor](../../docs/img/05/step-18-game.png)

**If it goes wrong:** *the runner walks into the crate but it doesn't
move.* The crate must be a `Crate`, the class in `crate.gd`: check its
script, and that it is a CharacterBody2D.

**Solution:** [solutions/step-18/](solutions/step-18/)

### Step 19: The workshop

**Goal:** make the game: three rooms joined by doors, checkpoint flags that
save, a HUD, falling as the way to lose and the bell at the top as the way
to win.

**Nodes and settings:**

1. **The flag, the bell and the HUD.** Make three scenes, each with the
   script below:

   | Scene | Root | Children |
   | --- | --- | --- |
   | `scenes/checkpoint_flag.tscn` | Area2D `Flag`, group `flags` | AnimatedSprite2D `Sprite` (`workshop_flag.tres`, Offset (4, −16)); CollisionShape2D `Shape` (rectangle 12 × 24 at (0, −12)); AudioStreamPlayer `Sound` (`sfx_checkpoint.wav`, SFX) |
   | `scenes/bell.tscn` | Area2D `Bell` | AnimatedSprite2D `Sprite` (`workshop_bell.tres`, Offset (0, −24), Process Mode Always); CollisionShape2D `Shape` (rectangle 24 × 28 at (0, −14)); AudioStreamPlayer `Sound` (`sfx_bell.wav`, SFX, Process Mode Always) |
   | `scenes/hud.tscn` | CanvasLayer `Hud` | Control `Strip` (Top Wide, height 20, Theme `ui_kit.tres`), with TextureRect `CoinIcon` at (4, 2), Label `Coins` at (24, 3), TextureRect `ClockIcon` at (254, 2) and Label `Time` at (274, 3); the icons are AtlasTextures of `hud_icons.png` at (0, 0) and (32, 0), 16 × 16 |

2. **Room 1's new parts.** Open `room_1.tscn`. Add the HUD scene, the
   shell's `end_screen.tscn` (hidden with its eye), an **AudioStreamPlayer**
   named `FallSound` (`sfx_fall.wav`, SFX, **Process Mode** Always), and an
   **Area2D** named `Exit` at (618, 128) with a **RectangleShape2D** of
   (8, 32): the way out, just past the door.
3. **Rooms 2 and 3.** Right-click `room_1.tscn` in the FileSystem dock,
   **Duplicate...**, and name the copy `room_2.tscn`; again for
   `room_3.tscn`. In each copy set `Room`'s **Number** to 1 or 2, and delete
   the coins, platforms, lift, switch, crate and door. Then change the
   `Ground` layer, with the tiles of step 4:

   | Room | Floor, rows 9 and 10 | Ledges: row, columns |
   | --- | --- | --- |
   | 2 | open at columns 10 to 15 and 24 to 29, with the floor's end tiles beside each pit | row 6, 4 to 6; row 5, 33 to 35 |
   | 3 | whole, as room 1 but with no pit | row 7, 5 to 7; row 5, 10 to 12; row 4, 14 to 36 |

   Change the wall behind as you like: the pictures show the lesson's.
   Write `scripts/checkpoint_flag.gd` (below) first, for the flags'
   **Number**. Then add each room's things:

   | Room | Things |
   | --- | --- |
   | 2 | a Flag at (64, 144), **Number** 1; coins 8 to 15 at (80, 96), (184, 112), (208, 104), (232, 112), (408, 112), (432, 104), (456, 112), (544, 80); platform `Platform1` at (184, 144), Travel (48, 0), Duration 2, Pause 0.5; `Platform2` at (408, 144), Travel (48, 0), Duration 1.2, Pause 0.6, Transition Linear; a door at (600, 144); the `Exit` |
   | 3 | a Flag at (64, 144), **Number** 2; coins 16 to 23 at (96, 112), (176, 80), (264, 64), (312, 64), (360, 64), (408, 64), (456, 64), (504, 64); the Bell at (568, 64); no exit |

   In both, move `Runner` to (32, 144).

      ![Room 2 with a cell grid, columns 0 to 39 and rows 0 to 10: a floor with two pits, columns 10 to 15 and 24 to 29, each with a platform at floor level, a ledge on the left and one on the right, a door at the far end](../../docs/img/05/step-19-game-room-2.png)

      ![Room 3 with a cell grid: a solid floor, two short ledges climbing to a long shelf on row 4, and the bell at its right-hand end](../../docs/img/05/step-19-game-room-3.png)

4. Add `record_win()` to `scripts/game.gd`, below.

**Code:** `scripts/checkpoint_flag.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name CheckpointFlag
extends Area2D
## A checkpoint. It hangs limp until the runner reaches it, then waves for
## good; the save records it, and Continue starts in its room.

## Sent the first time the runner reaches it, with its number.
signal reached(number: int)

## The checkpoint's number: the room it stands in, counting the first as 0.
@export var number := 1

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	# A checkpoint the save already has stays raised.
	_sprite.play(&"wave" if Game.checkpoint() >= number else &"down")
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is not Runner or _sprite.animation == &"wave":
		return
	_sprite.play(&"wave")
	_sound.play()
	reached.emit(number)
```

`scripts/bell.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Bell
extends Area2D
## The bell at the top of the workshop. The runner reaching it rings it, and
## that ends the run.

## Sent once, when the runner rings it.
signal rung

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _sound: AudioStreamPlayer = $Sound


func _ready() -> void:
	_sprite.play(&"still")
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is not Runner or _sprite.animation == &"ring":
		return
	_sprite.play(&"ring")
	_sound.play()
	rung.emit()
```

`scripts/hud.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The strip along the top of the screen: the coins collected and the run's
## time.

@onready var _coins: Label = $Strip/Coins
@onready var _time: Label = $Strip/Time


## Shows how many coins are collected, out of how many.
func show_coins(collected: int, total: int) -> void:
	_coins.text = "%d/%d" % [collected, total]


## Shows the run's time as minutes and seconds.
func show_time(seconds: float) -> void:
	_time.text = clock(seconds)


## A time in seconds as minutes and seconds, such as 1:07.
static func clock(seconds: float) -> String:
	var whole := int(seconds)
	@warning_ignore("integer_division")
	return "%d:%02d" % [whole / 60, whole % 60]
```

`scripts/game.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the coins collected, the
## checkpoint reached, the time the run has taken and the best time for a
## whole run. An autoload, reached as Game.

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## How many coins the workshop holds.
const COINS := 24


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: no coins, at the start, no time spent and no best time yet.
	Saves.defaults = {"coins": [], "checkpoint": 0, "time": 0.0, "best_time": 0.0}


## The numbers of the coins collected so far, each from 0 to COINS - 1.
func coins() -> Array[int]:
	var numbers: Array[int] = []
	# JSON has one kind of number, so a loaded save holds 3.0, not 3.
	for number: Variant in Saves.state.get("coins", []):
		numbers.append(int(number))
	return numbers


## Whether the coin with this number has been collected.
func has_coin(number: int) -> bool:
	return number in coins()


## Records a collected coin. Collecting one twice changes nothing.
func collect(number: int) -> void:
	if has_coin(number):
		return
	var numbers := coins()
	numbers.append(number)
	Saves.state["coins"] = numbers


## The last checkpoint reached: 0 is the start of the workshop.
func checkpoint() -> int:
	return int(Saves.state.get("checkpoint", 0))


## Records a checkpoint. An earlier one never replaces a later one.
func reach(number: int) -> void:
	Saves.state["checkpoint"] = maxi(checkpoint(), number)


## The time this run has taken so far, in seconds.
func time() -> float:
	return float(Saves.state.get("time", 0.0))


## Adds to the time this run has taken.
func add_time(seconds: float) -> void:
	Saves.state["time"] = time() + seconds


## The fastest whole run in this save, in seconds, or 0 if none is finished.
func best_time() -> float:
	return float(Saves.state.get("best_time", 0.0))


## Records a finished run: the best time is kept, and the save goes back to
## the start, ready for a new run.
func record_win() -> void:
	var best := best_time()
	if best == 0.0 or time() < best:
		best = time()
	Saves.state = Saves.defaults.duplicate(true)
	Saves.state["best_time"] = best
```

Replace `scripts/room.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Room
extends Node2D
## A room of the workshop. It takes away the coins the save has as
## collected, keeps the HUD up to date, saves at a checkpoint, sends the
## runner on to the next room through its exit, and ends the run: lost when
## they fall out of the bottom, won when they ring the bell.

## The workshop's rooms, in order. A room's number is its place here.
const ROOMS: Array[String] = [
	"res://scenes/room_1.tscn", "res://scenes/room_2.tscn", "res://scenes/room_3.tscn",
]
## Below this the runner has fallen out of the room, in pixels.
const FALL_LIMIT := 220.0
## The pause before an end screen, in seconds.
const END_WAIT := 0.8

## This room's place in ROOMS.
@export var number := 0

var _over := false

@onready var _runner: Runner = $Runner
@onready var _hud: Hud = $Hud
@onready var _end_screen: EndScreen = $EndScreen
@onready var _fall_sound: AudioStreamPlayer = $FallSound


## The room a run with this checkpoint starts in.
static func scene_for(checkpoint: int) -> String:
	return ROOMS[clampi(checkpoint, 0, ROOMS.size() - 1)]


func _ready() -> void:
	# The title always opens the first room. Continue goes on to the room of
	# the last checkpoint.
	if number < Game.checkpoint():
		get_tree().change_scene_to_file.call_deferred(scene_for(Game.checkpoint()))
		return
	print("Animation Workshop ready: slot %d, %d of %d coins, checkpoint %d" % [
			Saves.slot, Game.coins().size(), Game.COINS, Game.checkpoint()])
	for coin in get_tree().get_nodes_in_group(&"coins"):
		if not is_ancestor_of(coin):
			continue
		if Game.has_coin((coin as Coin).number):
			coin.queue_free()
		else:
			(coin as Coin).collected.connect(_on_coin_collected)
	for flag in get_tree().get_nodes_in_group(&"flags"):
		if is_ancestor_of(flag):
			(flag as CheckpointFlag).reached.connect(_on_checkpoint_reached)
	if has_node("Exit"):
		($Exit as Area2D).body_entered.connect(_on_exit_entered)
	if has_node("Bell"):
		($Bell as Bell).rung.connect(_win)
	_end_screen.next_pressed.connect(get_tree().reload_current_scene)
	_hud.show_coins(Game.coins().size(), Game.COINS)
	_hud.show_time(Game.time())


func _process(delta: float) -> void:
	if _over:
		return
	Game.add_time(delta)
	_hud.show_time(Game.time())
	if _runner.position.y > FALL_LIMIT:
		_lose()


func _on_coin_collected(_coin: Coin) -> void:
	_hud.show_coins(Game.coins().size(), Game.COINS)


# A checkpoint saves the run at once.
func _on_checkpoint_reached(checkpoint: int) -> void:
	Game.reach(checkpoint)
	Saves.save_run()


func _on_exit_entered(body: Node2D) -> void:
	if body is Runner and not _over:
		_over = true
		get_tree().change_scene_to_file.call_deferred(scene_for(number + 1))


func _lose() -> void:
	_over = true
	_fall_sound.play()
	# A tween belongs to this room, so if the room goes first, so does it.
	var wait := create_tween()
	wait.tween_interval(END_WAIT)
	wait.tween_callback(func() -> void:
		_end_screen.open("You fell", "%d of %d coins so far." % [Game.coins().size(), Game.COINS], "Retry"))


func _win() -> void:
	_over = true
	var time := Game.time()
	Game.record_win()
	Saves.save_run()
	var wait := create_tween()
	wait.tween_interval(END_WAIT)
	wait.tween_callback(func() -> void:
		_end_screen.open("The bell rings", "To the top in %s. Best: %s." % [
				Hud.clock(time), Hud.clock(Game.best_time())]))
```

**Why it works:** each room is its own scene with the same script, and its
**Number** says where it stands in `ROOMS`. The title always opens room 1;
room 1 sees a later checkpoint in the save and passes the player on, so
Continue lands in the right room. A flag waves for good once reached and
the room saves at once, as game 01 saved on delivery. Falling below the
room and ringing the bell both end the run through the shell's end screen,
after a moment, using a Tween for the wait: a tween belongs to the room,
so if the room is closed first, the wait goes with it.

**Screenshot:** ![Room 2 in the editor: Coins, Flag and Platforms are boxed in the Scene dock, and Room's Number, 1, is boxed in the Inspector](../../docs/img/05/step-19.png)

**Checkpoint:** press **F5** and choose **New Game**.

1. The HUD shows `0/24` and the time counting. Collect a coin: `1/24`.
2. Push the crate onto the switch, go through the door: room 2 opens. Pass
   the flag: it waves. Pause, **Return to Title**, **Continue**: you start
   in room 2.
3. Fall into a pit: **You fell**, with **Retry**. Retry: room 2 again.
4. Ride the platforms across both pits, go through the door, climb the
   ledges in room 3 and walk into the bell: it swings and rings, and **The
   bell rings** shows your time and your best.

![The end of the run: the bell swinging and the end screen, The bell rings, with the time and the best time](../../docs/img/05/step-19-game.png)

**If it goes wrong:** *Continue starts in room 1 after reaching room 2's
flag.* Room 2's **Number** is still 0, or its flag's is: both must be 1.

**Solution:** [solutions/step-19/](solutions/step-19/)

## Part 3: a handheld PC

Handheld PCs such as the Steam Deck play Windows games on a 7-inch screen,
with a controller built in and a battery that runs down. Their screen is
1280 × 800, a little taller than the 1280 × 720 this course designs for.
This part makes the workshop fit that screen, keeps its text readable,
and lets the player trade frame rate for battery.

### Step 20: A 1280 × 800 layout

**Goal:** let a 16:10 screen show more of the game instead of black bars,
and keep the room's floor at the bottom whatever the screen's shape.

**Nodes and settings:**

1. Open **Project > Project Settings** and set **Display > Window >
   Stretch > Aspect** (`stretch/aspect`) to **expand**. Then set
   **Rendering > Environment > Defaults > Default Clear Color**
   (`default_clear_color`) to a dark brown, (0.1, 0.06, 0.06): the colour
   of the space above a room.
2. Make a script on its own at `res://scripts/room_camera.gd`, with the code
   below, and attach it to the `Camera` under `Runner` in each of the three
   rooms. Save them.

**Code:** `scripts/room_camera.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name RoomCamera
extends Camera2D
## The runner's camera. It keeps the room's floor at the bottom of the
## screen whatever the screen's shape: on a 16:10 screen, such as a handheld
## PC's 1280 x 800, the game sees 20 more pixels of height, and they go above
## the ceiling, under the HUD.

## The rooms' height, in pixels: 11 rows of 16.
const ROOM_HEIGHT := 176


func _ready() -> void:
	get_viewport().size_changed.connect(_on_size_changed)
	_on_size_changed()


## Sets the top limit for a view this many pixels high.
func fit(view_height: float) -> void:
	limit_top = int(ROOM_HEIGHT - view_height)


func _on_size_changed() -> void:
	fit(get_viewport_rect().size.y)
```

**Why it works:** with **Aspect** set to **keep**, the default, a screen
that isn't 16:9 gets black bars. **Expand** keeps the scale (1280 × 800 is
still four screen pixels to a game pixel) and shows the game more: here 20
more pixels of height, 320 × 200. The rooms are 176 pixels high, so the
camera's top limit decides where the extra space goes. `fit()` puts it
above the ceiling, under the HUD, and the clear colour fills it; at
1280 × 720 the limit stays at −4, as before. `size_changed` fits it again if
the window changes.

**Screenshot:** ![Project Settings on Display > Window with Advanced Settings on: under Stretch, Aspect reads expand and is boxed](../../docs/img/05/step-20.png)

**Checkpoint:** in **Project Settings > Display > Window > Size**, set
**Window Width Override** to 1280 and **Window Height Override** to 800,
press **F5** and start a game: the HUD sits in a dark strip above the
ceiling, and the room's floor is at the bottom of the window, with no
bars. Set the height override back to 720.

![The first room in a 1280 x 800 window: the HUD with its coin count and clock in a dark strip above the brick ceiling, and the room below it down to the floor](../../docs/img/05/step-20-game.png)

**If it goes wrong:** *a strip of grey shows below the floor.* The camera
script isn't attached in that room, so its top limit is still −4.

**Solution:** [solutions/step-20/](solutions/step-20/)

### Step 21: Text for a small screen

**Goal:** make the HUD grow with the shell's Large text option, and keep
its parts on the screen's edges whatever its width.

On a 7-inch screen a 10-pixel font is small. The shell's **Large text**
option doubles the menus' text; the HUD uses the same Theme, so its text
doubles too, but its icons and layout don't. The course's pixel font only
scales cleanly by whole steps, so there are two sizes, not more.

**Nodes and settings:**

1. Open `scenes/hud.tscn`. Select `ClockIcon` and set **Layout > Anchors
   Preset** to **Top Right**: it jumps to the corner. Put it back with
   **Transform > Position** (254, 2). Select `Time`: **Anchors Preset** Top
   Right, then **Size** (42, 14), **Position** (274, 3) and **Horizontal
   Alignment** Right. Save.
2. Change `shell/settings.gd` and `scripts/hud.gd` as below.

**Code:** in `shell/settings.gd`, there is a new `applied` signal, sent at
the end of `apply()`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## The player's options: volumes, fullscreen, text size, and the keys and
## controller buttons bound to each action. They are saved in
## user://settings.cfg and applied when the game starts. An autoload: every
## scene reaches it as Settings.

## Sent after apply() has put the options to work, for scenes that have
## something of their own to fit, such as the HUD.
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
	&"run": "Run",
	&"jump": "Jump",
	&"interact": "Use",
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

Replace `scripts/hud.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The strip along the top of the screen: the coins collected and the run's
## time. With the Large text option its icons and text grow, and its layout
## spreads out to fit them.

@onready var _coins: Label = $Strip/Coins
@onready var _time: Label = $Strip/Time
@onready var _coin_icon: TextureRect = $Strip/CoinIcon
@onready var _clock_icon: TextureRect = $Strip/ClockIcon


func _ready() -> void:
	Settings.applied.connect(_fit_text)
	_fit_text()


# Places the icons and labels for the text size in use. The text itself
# grows by itself: the labels use the menu Theme, whose size the option sets.
func _fit_text() -> void:
	var large := Settings.large_text
	var icon_scale := Vector2(2, 2) if large else Vector2.ONE
	_coin_icon.scale = icon_scale
	_clock_icon.scale = icon_scale
	_coins.offset_left = 40.0 if large else 24.0
	# The time and its clock keep to the right-hand edge, however wide the
	# screen is.
	_time.offset_left = -64.0 if large else -46.0
	_clock_icon.offset_left = -84.0 if large else -66.0
	_clock_icon.offset_right = _clock_icon.offset_left + 16.0


## Shows how many coins are collected, out of how many.
func show_coins(collected: int, total: int) -> void:
	_coins.text = "%d/%d" % [collected, total]


## Shows the run's time as minutes and seconds.
func show_time(seconds: float) -> void:
	_time.text = clock(seconds)


## A time in seconds as minutes and seconds, such as 1:07.
static func clock(seconds: float) -> String:
	var whole := int(seconds)
	@warning_ignore("integer_division")
	return "%d:%02d" % [whole / 60, whole % 60]
```

**Why it works:** anchors measure a control's place from its parent's
edges, so the time, anchored to the right, stays at the right-hand edge on
a 320-wide screen or a wider one. The HUD can't know when the player
changes an option in a menu, so `Settings` says so with `applied`, the same
way the switch told the door in step 18; the HUD answers by scaling its
icons and spreading its labels out to make room for the bigger text.

**Screenshot:** ![The HUD scene with Time selected and boxed: in the Inspector, Anchors Preset Top Right, Size (42, 14) and Position (274, 3) are boxed](../../docs/img/05/step-21.png)

**Checkpoint:** press **F5**, pause, open **Options** and switch **Large
text** on. Back in the game, the coin and the clock are twice the size,
with their numbers beside them, all inside the window. Switch it off
again.

![The HUD with Large text: a big coin and 1/24 on the left, a big clock and 0:00 on the right, above the room](../../docs/img/05/step-21-game.png)

**If it goes wrong:** *with Large text the time is cut off at the right.*
`Time` isn't anchored to the right, so its position counts from the left
edge. Do item 1 again.

**Solution:** [solutions/step-21/](solutions/step-21/)

### Step 22: Frame-rate caps for battery

**Goal:** let the player cap the frame rate at 60 or 30, saved with the
other options, and see that the game runs at the same speed at every cap.

**Nodes and settings:** open `shell/options.tscn`, add a **Button** child
of `Menu` named `FrameLimit` just above `Controls`, and save. Change
`shell/settings.gd` and `shell/options.gd` as below.

**Code:** in `shell/settings.gd`, there are `FRAME_LIMITS` and
`frame_limit`; loading, saving and `apply()` each gain a line or two:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## The player's options: volumes, fullscreen, text size, and the keys and
## controller buttons bound to each action. They are saved in
## user://settings.cfg and applied when the game starts. An autoload: every
## scene reaches it as Settings.

## Sent after apply() has put the options to work, for scenes that have
## something of their own to fit, such as the HUD.
signal applied

const BUSES: Array[StringName] = [&"Master", &"Music", &"SFX"]
## The frame limits Options steps through, in frames a second; 0 is no limit.
const FRAME_LIMITS: Array[int] = [0, 60, 30]
const NORMAL_TEXT := 10
const LARGE_TEXT := 20
## The actions the player can bind again in Options > Controls, in the order
## the list shows them, each with the name the list gives it. Each game lists
## its own actions here once it has made them in the Input Map.
const REMAPPABLE: Dictionary[StringName, String] = {
	&"move_left": "Move left",
	&"move_right": "Move right",
	&"run": "Run",
	&"jump": "Jump",
	&"interact": "Use",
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
## The most frames a second the game draws, or 0 for no limit. Fewer frames
## make a handheld's battery last longer.
var frame_limit := 0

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
	var saved_limit: int = config.get_value("display", "frame_limit", frame_limit)
	if saved_limit in FRAME_LIMITS:
		frame_limit = saved_limit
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
	config.set_value("display", "frame_limit", frame_limit)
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
	Engine.max_fps = frame_limit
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

In `shell/options.gd`, `_frame_limit` and its two functions are new:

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
@onready var _frame_limit: Button = $Panel/Scroll/Menu/FrameLimit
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
	_frame_limit.pressed.connect(_on_frame_limit_pressed)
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
	_show_frame_limit()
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


# Each press moves on to the next limit, and round to the first.
func _on_frame_limit_pressed() -> void:
	var limits := Settings.FRAME_LIMITS
	Settings.frame_limit = limits[(limits.find(Settings.frame_limit) + 1) % limits.size()]
	Settings.apply()
	_show_frame_limit()


func _show_frame_limit() -> void:
	var limit := Settings.frame_limit
	_frame_limit.text = "Frame limit: " + ("Off" if limit == 0 else "%d" % limit)
```

**Why it works:** `Engine.max_fps` stops Godot drawing more frames a
second than it says, and every frame not drawn is work the graphics card
doesn't do: on a handheld, battery saved. The caps divide the 60 physics
ticks a second evenly, one or two to every frame drawn. A cap of 40 would
give frames one tick, then two, in turn, and the runner would move in
uneven steps. The game itself doesn't slow down because nothing in it
counts frames: the runner, the platforms, the lift and the AnimationTree
all move with the physics, 60 times a second whatever is drawn, and the
coin's AnimationPlayer moves by time, not by frames.

**Screenshot:** ![The Options screen with Frame limit: 30 in focus, below Large text and above Controls](../../docs/img/05/step-22-game.png)

**Checkpoint:** press **F5**, open **Options** and press **Frame limit**
until it reads **30**. The game looks a little less smooth, but the runner
walks and the platforms move at the same speed as before. Close the game
and start it again: the option is still 30. Set it back to **Off**.

**If it goes wrong:** *the game stops when Options opens, with `Node not
found: "Panel/Scroll/Menu/FrameLimit"`.* The button has another name, or
it isn't a child of `Menu`.

**Solution:** [solutions/step-22/](solutions/step-22/)

## Wrap-up

### Step 23: How the art and sounds were made, and export

**Goal:** see how the lesson's art and sounds are rebuilt from their
sources, then build the game as a Windows program, `Animation
Workshop.exe`.

**Nodes and settings:** the first half is optional and changes nothing in
your project. It runs in the course folder, the one that holds the course's
`tools/` folder and this lesson's `source/` folder. The public copy of the
course has neither, because the art and sounds aren't released for reuse.
If your copy has no `source/` folder, read the table and go on to item 1.

The sources, in `source/` beside this README:

| File | What it is | What it makes |
| --- | --- | --- |
| `art/runner.lua` | A Lua script that Aseprite runs | The runner's four layers on two pages: idle, walk, run, the two transitions, jump, fall, land and push, each tagged with its frames' milliseconds |
| `art/workshop_tiles.lua` | The same | The floor, wall and ledge tiles, and the wall behind |
| `art/props.lua` | The same | The coin, flag, bell and effect animations, and the door, crate, platform, lift and switch |
| `art/hud.lua`, `art/title_logo.lua` | The same | The HUD icons and the title |
| `art/course_ui.lua` | The same | Copies the course's font, menu kit and button prompts into `assets/ui/` |
| `audio/*.bfxr` | Bfxr sound settings, as bfxr.net saves them | The fifteen sound effects |
| `audio/music_workshop_run.ceol` | A Boscaceoil Blue song | The workshop music |

The runner's timings, 135 ms for a walk frame, 80, 55 and 125 for the run,
are written in `runner.lua` as tags on the frames, and travel from there
into the SpriteFrames and, in step 17, into the AnimationPlayer: drawn
once, used everywhere.

To run the builds you need Git Bash, Aseprite (1.2.15 or later), the Godot
4.7.2 console build (`Godot_v4.7.2-stable_win64_console.exe`), Node.js with
the Bfxr2 library, and Boscaceoil Blue 3.1.2. Copy
`tools/local.env.example` to `tools/local.env` and put the path to each one
in it; the course's own `README.md` lists them. Then, in Git Bash in the
course folder:

- `bash tools/build_art.sh projects/05-animation-workshop` prints one line
  per script, then `art ok (19 sheets)`, `make_resources: wrote 9
  resource(s)` and `starter built (73 files)`, and ends with
  `manifest updated (66 files)`.
- `bash tools/build_audio.sh projects/05-animation-workshop` prints a
  `rendered` line for each of the fifteen sounds, then `exported` for
  `music_workshop_run.wav` with `16 bars, 1344000 frames, 0 clipped`.
- `git status projects/05-animation-workshop` then lists no file in
  `assets/` or `starter/`: both builds wrote them all again, and nothing
  changed.

Now the export, in your own project:

1. **Export templates.** If you installed them for game 01, Godot still has
   them. If not, choose **Editor > Manage Export Templates**, click **Go
   Online** if it says it's offline, tick **Windows x86_64** under
   **Available Templates > Desktop > Windows** and click **Install Selected
   Templates**.

   ![The Export Template Manager: version 4.7.2.stable on the left; under Installed Templates, Windows x86_64 is boxed](../../docs/img/05/step-23-templates.png)
2. **A folder for the build.** In the FileSystem dock, make a folder named
   `build`.
3. **The Windows preset.** Choose **Project > Export**, click **Add...**
   and pick **Windows Desktop**. Then set:

   | Where | Setting | Value |
   | --- | --- | --- |
   | Above the tabs | **Export Path** | `build/Animation Workshop.exe` |
   | **Options** tab | **Binary Format > Embed PCK** | On |
   | **Resources** tab | **Filters to exclude files/folders from project** | `tests/*, scripts/make_runner_animations.gd` |

   The second filter leaves out step 17's editor script: it only runs in
   the editor, and the game doesn't need it.

   ![The Export dialog's Resources tab for the Windows Desktop preset: the box under "Filters to exclude files/folders from project", boxed, reads tests/*, scripts/make_runner_animations.gd](../../docs/img/05/step-23-resources.png)
4. **Export.** Click **Export Project...**, untick **Export With Debug** and
   click **Save**.

**Code:** none.

**Why it works:** an export template is Godot's engine built without the
editor; exporting packs the game's resources beside it, and **Embed PCK**
puts them inside the `.exe`. The animation libraries, the SpriteFrames and
the AnimationTree's state machine are resources like any other, so the
whole animation system travels with the game. Options and saves live in
`%APPDATA%\Godot\app_userdata\Animation Workshop`.

**Screenshot:** ![The Export dialog with the Windows Desktop preset: Export Path, boxed, reads build/Animation Workshop.exe; on the Options tab, Binary Format > Embed PCK, boxed, is On](../../docs/img/05/step-23.png)

**Checkpoint:** in Windows Explorer, open your project's `build` folder.
`Animation Workshop.exe` is there, a little over 100 MB. Double-click it:
the title opens with its music. Put the keyboard aside and play with a
controller: the stick or D-pad to walk, **X** to run, **A** to jump and
**B** at a door.

**If it goes wrong:** *the Export dialog says the export templates for this
platform are missing.* Do item 1 again.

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
step that makes it pass. A test that ends at a step, `test_s08_s16_...`,
checks something a later step replaces: the AnimatedSprite2D doll is gone
after step 16. Some of these tests watch the AnimationTree's state change
by change and fail on any jump the state machine has no way for: the
lesson's "no pop", as a test. They wait in game time, not in frames, so
they pass on a fast machine and a slow one alike.

**Screenshot:** ![The test screen open in the editor: run_tests.tscn is boxed in the FileSystem dock, in the tests folder](../../docs/img/05/step-24.png)

**Checkpoint:** with `run_tests.tscn` open, press **F6** (Run Current
Scene).

- PASS lines appear one after another for about a minute.
- At the end the top line reads **93 passed, 0 failed, 0 pending**, and
  every line is a green PASS.
- Press **Up** and **Down**, or the D-pad or the stick, to scroll. Press
  **Escape**, or **B**, to close the window.

![The test screen after the run: "93 passed, 0 failed, 0 pending" at the top, then a list of green PASS lines, a scroll bar on the right, and the keys along the bottom](../../docs/img/05/step-24-game.png)

**If it goes wrong:** *a red line reads `FAIL test_s17_...` or another
step's number.* The number after `test_s` is the step to look at again, and
the message says what the test expected.

**Solution:** [solutions/step-24/](solutions/step-24/)

## What you built

- **Part 1:** a game that starts, pauses and saves: a room on two tile
  layers with one-way ledges, and a runner who walks, runs and jumps with
  coyote time and a jump buffer.
- **Part 2:** every animation tool, each where it fits. SpriteFrames by
  hand, timed from the art's milliseconds; four layers kept on one clock;
  a coin and a door on AnimationPlayer, with easing, method and audio tracks;
  footsteps on the contact frames; platforms on Tweens and a lift that
  waits with `tween_await`; and an AnimationTree whose state machine takes
  the runner from walk to run through drawn transitions, with no pops.
  Then three rooms, a HUD, checkpoints, a lose and a win.
- **Part 3:** a 16:10 layout for a handheld's screen, a HUD for large text,
  and a frame-rate cap for its battery.
- **Wrap-up:** how the art and sounds are made, a Windows `.exe`, and tests
  that check every step.

| Thing | Tool | Why |
| --- | --- | --- |
| The runner's frames | AnimatedSprite2D, then AnimationPlayer + AnimationTree | frames from a sheet; choosing between them needs the tree |
| The coin, the door | AnimationPlayer | several properties on one timeline, with sounds and calls |
| The platforms, the lift | Tween | movement worked out from where things are |

## Exercises

1. **A double jump.** Let the runner jump once more in the air, and add a
   `double_jump` state to the tree that plays `jump` again from its start.
2. **A swinging lamp.** Make a lamp that swings on its chain with an
   AnimationPlayer, using easing so it slows at each end.
3. **A conveyor belt.** A StaticBody2D whose **Constant Linear Velocity**
   moves anything standing on it, with its stripes moved by a Tween.
4. **A cutscene at the bell.** When the bell rings, take control away from
   the player and play a short AnimationPlayer sequence: the camera rises
   to the bell, the bell swings, and the music fades out.
