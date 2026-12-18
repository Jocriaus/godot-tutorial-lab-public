# 09 Random, Timers and Cooldowns

**Tested with:** Godot 4.7.2 stable, Compatibility renderer, Windows 10.

You build a week on a small farm, seen from above. The village fair is on
day 7, and the judge wants a basket: two turnips, a bean, an egg and a
pumpkin. Till the field, plant, water every morning, gather the hens' eggs
and get to the judge's stall between 09:00 and 18:00 on the last day. The
day runs on a clock, the church opens and closes by it, the bell rings the
hours, and at midnight the farmer falls asleep wherever they are.

**You will learn:** delta time, and a clock that runs the same at any frame
rate; the Timer node and the SceneTreeTimer, and which to use for what;
`await` on animations and timers; a TileMapLayer's custom data and terrains,
set from code; custom Resources as data; a CanvasModulate and lights for day
and night; doors that swap maps behind a fade. Part 3 makes the week random
but fair: a seed you can type in, seeded random number generators, weighted
tables, shuffles and noise. Part 4 adds cooldowns, and Part 5 saves the
way a console game does: an autosave with "do not turn off", a save when
the window closes, and achievements.

**Before you start:** game 01 for the shell's menus and saves; game 07 for
TileMapLayers, signals, `await`, `tween_await` and the event bus. This
lesson uses them and links back instead of teaching them again.

## How this lesson works

- **You build in your own new project,** not in this folder. Step 1 creates
  it.
- **The art, sounds and font are ready-made** in this lesson's `starter/`
  folder. You copy them in at step 2.
- **The menus come ready-made too.** `starter/shell/` holds the course's
  title screen, pause menu, options, controls, button prompts and save
  slots, with the earlier games taken out. This course calls it the
  *shell*. It has game 07's focus hand and the on-screen keyboard for
  naming saves. Part 1 connects it to this game; you write every other
  scene and script yourself.
- **Every step ends with a checkpoint:** what to press, and what you should
  see. Don't move on until yours matches.
- **Stuck?** Each step links to a `solutions/step-XX/` folder. That is the
  project as it should look after the step. Open it in Godot (Project
  Manager > Import) and compare it with yours.
- **Tiles:** the farm is drawn in 16 × 16 pixel tiles. A cell (3, 2) is the
  fourth column and the third row, counted from 0; it starts at pixel
  (48, 32).

## Part 1: a game that starts, pauses and saves

### Step 1: Create your project

**Goal:** make a new Godot project with this course's display settings and
a first scene that prints a message when the game starts.

**Nodes and settings:**

1. Open Godot 4.7.2. In the Project Manager, click **Create** and fill in:
   - **Project Name:** `Random, Timers and Cooldowns`. Godot names the
     project's folder after it.
   - **Project Path:** where that folder goes. Click **Browse**, pick a
     folder of your own, such as **Documents**, and leave **Create Folder**
     on.
   - **Renderer:** Compatibility

   Leave **Edit Now** ticked and click **Create**.

   ![The Create New Project dialog: Project Name reads Random, Timers and Cooldowns; Project Path ends in the project's folder, with Create Folder on; Compatibility is chosen under Renderer. All three are boxed](../../docs/img/09/step-01-create.png)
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

3. In the **FileSystem** dock, right-click `res://`, choose **Create New >
   Folder...** and make a folder named `scenes`. Make a second folder named
   `scripts`.
4. Choose **Scene > New Scene**. In the Scene dock, click **2D Scene**.
   Double-click the new `Node2D` and rename it `Farm`. Press **Ctrl+S** and
   save it as `res://scenes/farm.tscn`.
5. Right-click `Farm` and choose **Attach Script**. Set **Template** to
   **Object: Empty** and **Path** to `res://scripts/farm.gd`, then click
   **Create**.

**Code:** replace everything in `scripts/farm.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The farm: the scene the game plays in. For now it only says that the
## project runs.


func _ready() -> void:
	print("Random, Timers and Cooldowns ready")
```

**Why it works:** the game draws at 320 × 180 pixels and Godot scales that
up four times into the 1280 × 720 window. **Integer** scaling only ever
scales by whole numbers, so every art pixel becomes a square of screen
pixels, and **Nearest** keeps them sharp instead of blurring them. The two
snap settings put sprites and the camera on whole pixels, so a moving
sprite never draws half-way between two.

**Screenshot:** ![Project Settings on the General tab with Advanced Settings on and Display > Window selected; Viewport Width 320, Viewport Height 180, Window Width Override 1280, Window Height Override 720, Stretch Mode canvas_items and Scale Mode integer are boxed](../../docs/img/09/step-01.png)

![Project Settings with Rendering > 2D selected; Snap 2D Transforms to Pixel and Snap 2D Vertices to Pixel, both on, are boxed](../../docs/img/09/step-01-snap.png)

**Checkpoint:** press **F5**. The first time, Godot asks which scene to run:
click **Select Current**, which makes `farm.tscn` the main scene. A
1280 × 720 window opens, grey and empty. The **Output**
panel at the bottom of the editor shows `Random, Timers and Cooldowns
ready`. Close the window.

**If it goes wrong:** *The window is 320 × 180, tiny.* The two **Window
Override** settings are under **Size** and only show with **Advanced
Settings** on. Switch it on and set them.

**Solution:** [solutions/step-01/](solutions/step-01/)

### Step 2: Copy the starter files

**Goal:** bring in the lesson's art, sounds, font and SpriteFrames, and the
course shell, then show the shell's title screen with this game's logo,
music and focus hand.

**Nodes and settings:**

1. In Windows Explorer, open this lesson's `starter` folder. Copy its
   `assets` and `shell` folders into your project folder, next to
   `project.godot`. Don't copy `starter` itself: it holds a `.gdignore`
   file, which makes Godot skip the folder it is in.
2. Switch back to Godot. It imports the new files, which takes a few
   seconds. The FileSystem dock now shows `assets` and `shell`.
3. Make the song and the rain loop. In the FileSystem dock, select
   `assets/audio/music_farm.wav`, then click the **Import** tab beside
   the **Scene** tab. Set **Loop Mode** to **Forward** and click
   **Reimport** at the bottom of the dock. Do the same for
   `sfx_rain.wav`. Leave the other sounds as they are.
4. Open **Project > Project Settings**. Set **Audio > Buses > Default Bus
   Layout** (`default_bus_layout`) to `res://shell/default_bus_layout.tres`:
   click the folder icon at the end of the field and pick the file. This
   gives the game the Music and SFX buses the shell's volume sliders use.
5. Click the **Globals** tab, then **Autoload**. Add the shell's five
   autoloads, in this order. For each, click **Select Script/Scene**, pick
   the file and click **Open**: it joins the bottom of the list, named
   after its file. Check that the names read as below:

   | Name | Path |
   | --- | --- |
   | `Settings` | `res://shell/settings.gd` |
   | `Prompts` | `res://shell/prompts.gd` |
   | `Toast` | `res://shell/toast.tscn` |
   | `Saves` | `res://shell/saves.gd` |
   | `FocusCursor` | `res://shell/focus_cursor.tscn` |

   Leave **Enable** ticked on all five. Close Project Settings.
6. Double-click `shell/title.tscn` to open it. Select the `Music` node.
   Drag `assets/audio/music_farm.wav` from the FileSystem dock onto
   **Stream** in the Inspector. Press **Ctrl+S**.

**Code:** none in this step. Read `shell/saves.gd` once: it is game 01's
save code with the game taken out, and step 7 builds on it.

**Why it works:** an autoload is a script or scene that Godot starts before
any other scene and keeps running between scenes, so every scene can reach
it by its name, such as `Settings` or `Saves`. The shell's menus use the
five of them, so they work as soon as the autoloads are registered. The
song and the rain are each cut to exactly one loop, so with **Loop Mode**
Forward they start again with no gap. The import settings live in a
`.import` file Godot writes beside each file, and `starter/` holds none,
so the two come in with **Detect From WAV**, which plays them once: their
files mark no loop. The sounds keep it, as they should. The `.tres` files
in `assets/art` are SpriteFrames, one for each paper-doll picture (a
body, a smock, a hat, a tool) and for the hens, the lamp, the church bell
and the effects, holding every animation: step 5 stacks the farmer's.

**Screenshot:** ![Project Settings on the Globals tab, Autoload section: Settings, Prompts, Toast, Saves and FocusCursor are listed in that order with their paths under res://shell and Enable ticked; the five rows are boxed](../../docs/img/09/step-02.png)

**Checkpoint:**

1. Open `shell/title.tscn` and press **F6** (Run Current Scene). The title
   screen shows the Random, Timers and Cooldowns logo and the farm's music
   plays. A white hand points at **New Game**. Press **Down** and **Up**:
   the hand moves between the buttons with a tick.
2. Choose **Options**, then **Controls**. The list is empty: you make this
   game's actions in the next step. Press **Escape** twice, then choose
   **Quit**.

![The title screen: the Random, Timers and Cooldowns logo over New Game (in focus, with a white hand pointing at it), Continue (greyed out), Options and Quit](../../docs/img/09/step-02-game.png)

**If it goes wrong:**

- *Running the title screen stops on an error such as `Identifier "Saves"
  not declared`.* An autoload is missing or misnamed. Check the five names
  in **Globals > Autoload** against the table: they must match exactly.
- *The music plays once and stops.* Loop Mode isn't set: do item 3 again and
  click **Reimport**. The rain needs it too, from step 25.

**Solution:** [solutions/step-02/](solutions/step-02/)

### Step 3: Actions in the Input Map

**Goal:** make the eleven actions this game uses, each with a keyboard and
a controller binding, list them in the shell's Controls screen so the
player can bind them again, and add the three fixed actions the shell's
on-screen keyboard types with.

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
   | `use_tool` | J, Space | the left face button (Joypad Button 2) |
   | `interact` | E | the bottom face button (Joypad Button 0) |
   | `next_tool` | R | the right shoulder (Joypad Button 10) |
   | `previous_tool` | Q | the left shoulder (Joypad Button 9) |
   | `sprint` | Shift | the right face button (Joypad Button 1) |
   | `keen_eye` | F | the top face button (Joypad Button 3) |
   | `pause` | Escape | Start (Joypad Button 6) |
   | `text_delete` | Backspace | the left shoulder (Joypad Button 9) |
   | `text_space` | Space | the right shoulder (Joypad Button 10) |
   | `text_done` | Enter, Kp Enter | Start (Joypad Button 6) |

   Godot names controller buttons by where they are, not by the letter or
   shape printed on them: button 0 is the bottom face button on every
   controller. `sprint` and `keen_eye` wait for Part 4; making them now
   puts all of the game's controls in Options from the start. The last
   three are the on-screen keyboard's: they only work while the keyboard
   is open, so they may share keys and buttons with the game's actions.
2. Set **Deadzone** to `0.25` on the four move actions, so that a stick
   resting a little off centre doesn't walk the farmer. Leave the others
   at `0.2`. Close Project Settings.
3. Open `shell/settings.gd`. Near the top, `REMAPPABLE` is an empty list:
   `{}`. Replace that line with the eleven actions below, each with the
   name the Controls screen shows for it. The rest of the file stays as it
   is. The three `text_` actions stay out of the list: the keyboard's keys
   are fixed.

**Code:** in `shell/settings.gd`, `REMAPPABLE` now reads as below. The whole
file is in the box after it, for comparing with yours.

```text
const REMAPPABLE: Dictionary[StringName, String] = {
	&"move_left": "Move left",
	&"move_right": "Move right",
	&"move_up": "Move up",
	&"move_down": "Move down",
	&"use_tool": "Use tool",
	&"interact": "Interact",
	&"next_tool": "Next tool",
	&"previous_tool": "Previous tool",
	&"sprint": "Sprint",
	&"keen_eye": "Keen Eye",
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
	&"use_tool": "Use tool",
	&"interact": "Interact",
	&"next_tool": "Next tool",
	&"previous_tool": "Previous tool",
	&"sprint": "Sprint",
	&"keen_eye": "Keen Eye",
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

**Why it works:** the game asks for actions by name, `use_tool` or
`interact`, and never for a key, so the player can bind any key or button
to them in Options and the game doesn't change. `Settings` saves those
bindings in `user://settings.cfg` and puts them back each time the game
starts. The Controls screen lists `REMAPPABLE` in its order, with its
names.

**Screenshot:** ![Project Settings, Input Map tab: move_left, move_right, move_up, move_down, use_tool, interact, next_tool, previous_tool, sprint, keen_eye, pause, text_delete, text_space and text_done, each row boxed, with their keys and controller inputs under them](../../docs/img/09/step-03.png)

**Checkpoint:** run `shell/title.tscn` with **F6**. Choose **Options**, then
**Controls**. The eleven actions are listed with their keys. Pick **Use
tool**, press **K**: it now reads K. Choose **Reset to defaults**: it reads
J again. Do the same with a controller if you have one: the list shows its
buttons once you press one.

![The Controls screen listing Move left, Move right, Move up, Move down, Use tool, Interact, Next tool, Previous tool, Sprint, Keen Eye and Pause with their keys](../../docs/img/09/step-03-game.png)

**If it goes wrong:** *An action is missing from the Controls screen.* Its
name in `REMAPPABLE` doesn't match the Input Map's exactly: `use_tool`, not
`use tool` or `UseTool`.

**Solution:** [solutions/step-03/](solutions/step-03/)

### Step 4: The farm

**Goal:** draw the farm and the village south of it as one map, 64 × 48
tiles, with a TileSet that knows which tiles block, which earth can be
tilled and how paths and fences join up; and put the farm's buildings on
it as scenes of their own.

**Nodes and settings:**

1. **The TileSet.** In the FileSystem dock make a folder `scenes/maps` and
   a folder `scenes/places`. New scene: **2D Scene**, rename the root
   `Outside`, tick **Ordering > Y Sort Enabled** in the Inspector, and save
   it as `res://scenes/maps/outside.tscn`. Add a **TileMapLayer** child
   named `Ground`. In its Inspector click **Tile Set > New TileSet**, click
   the new TileSet to open it, set **Tile Size** to (16, 16), then click
   the down arrow beside it and choose **Save As...**:
   `res://scenes/farm_tiles.tres`. From now on every layer uses this file.
2. **Its layers.** Still in the TileSet's Inspector:
   - **Physics Layers:** click **Add Element** once.
   - **Terrain Sets:** **Add Element**; set its **Mode** to **Match
     Sides**, and under it **Add Element** twice: name the terrains `path`
     and `fence`.
   - **Custom Data Layers:** **Add Element**; name it `tillable`, type
     **bool**.
3. **The atlases.** Click **TileSet** at the bottom of the editor. Drag
   `assets/art/tiles_ground_summer.png`, then
   `tiles_walls_summer.png`, then `tiles_trees_summer.png` from the
   FileSystem dock into the panel's left column; answer **Yes** each time
   Godot offers to make tiles. Select the trees atlas and set **Texture
   Region Size** to (32, 48): each tree is two tiles wide and three tall.
4. **Collision.** Click **Paint**, choose **Physics Layer 0**, and paint a
   full square on: the water tiles (columns 7 and 8 of row 4, and all of
   row 5) and every fence tile (the first four columns and rows of the
   walls sheet). On each of the seven big tiles of the trees sheet, draw a
   rectangle from (−8, 0) to (8, 8): the trunk's foot, so the farmer walks
   behind the leaves but not through the trunk.
5. **The trees stand up.** Still in **Paint**, choose **Rendering >
   Texture Origin** and paint (0, 13) on all seven big tiles, then **Y Sort
   Origin** 7. A tile's picture is drawn round the middle of its cell; the
   origin lifts the 48-pixel tree so its trunk stands in the cell, and the
   y-sort origin sorts it by the trunk's foot.
6. **Tillable earth.** Choose **Custom Data > tillable**, tick it, and
   paint the two field-earth tiles: row 4, columns 5 and 6.
7. **Terrains.** Choose **Terrains**, terrain set 0, terrain `path`, and
   paint the 16 path tiles in the top-left four by four: on each, click the
   sides the path runs out of. The tile in column *c*, row *r* runs out of
   the sides that add up to *r* × 4 + *c*: north 1, east 2, south 4, west
   8. So (0, 0) is a lone patch, (1, 1), 5, runs north and south, and
   (3, 3), 15, is a crossing. Paint `fence` on the walls sheet's top-left
   four by four the same way.
8. **The map's layers.** Back in `outside.tscn`, give `Outside` three more
   **TileMapLayer** children with the same TileSet: `Water`, `Fences` and
   `Decor`. Set `Ground` and `Water` to **Z Index** −3, so everything is
   drawn over them; tick **Y Sort Enabled** on `Fences` and `Decor`, so
   the farmer goes behind a tree's top and in front of its foot.
9. **Paint the farm** with the **TileMap** panel, from this table. A line
   from (2, 16) to (45, 16) is drawn with the **Terrains** tab's
   **Line** tool: pick the terrain, click the first cell and drag to the
   last, and the joining tiles are chosen for you.

   | Layer | What | Where |
   | --- | --- | --- |
   | Ground | grass, row 4 column 0 | **Bucket** over all 64 × 48 cells, then a few of each of row 4's columns 1 to 4 here and there |
   | Ground | path terrain | the lane (2, 16) to (45, 16); the road (19, 16) to (19, 47); the street (5, 41) to (33, 41); door paths (14, 13) to (14, 16), (13, 38) to (13, 41) and (24, 38) to (24, 41) |
   | Water | the stream | column 39 the west bank (row 5, column 3), column 40 water (row 4, column 7, with column 8's glint now and then), column 41 the east bank (row 5, column 1), rows 0 to 47 |
   | Water | the bridge | row 16, columns 39 to 41: the walls sheet's (4, 0), (5, 0), (6, 0) |
   | Fences | fence terrain | (1, 1) to (37, 1); (1, 1) to (1, 27); (1, 27) to (18, 27); (20, 27) to (37, 27); (37, 1) to (37, 15); (37, 17) to (37, 27). The gaps at (19, 27) and (37, 16) are the gates |
   | Decor | trees | as you like in the wood, columns 43 to 63, and a few bushes in the village below row 30 |

10. **The places.** Each building is a scene of its own. New scene: **2D
    Scene**, root `Farmhouse`, **Y Sort Enabled** on. Give it:
    - `Shadow`, a **Sprite2D**: Texture `assets/art/places_shadows.png`,
      **Region** on with Rect (0, 0, 128, 128), **Centered** off, Offset
      (0, −32), **Modulate** alpha 0.35 (89 on the colour picker's A
      slider), Z Index −1.
    - `Picture`, a **Sprite2D**: Texture `assets/art/places.png`, Region
      (0, 0, 128, 128), Centered off, Position (0, 80), Offset (0, −112).
    - `Walls`, a **StaticBody2D**, with a **CollisionShape2D** `Shape`: a
      RectangleShape2D of size (108, 32) at Position (62, 64).

    Save it as `scenes/places/farmhouse.tscn`. The picture's **Position**
    is its foot, the y where the wall meets the ground, so the farmer sorts
    in front of the house below that line and behind it above. Its
    **Offset** moves the picture back up by the same amount, so it still
    covers the lot: the offset's y is always −32 minus the foot. Make the
    others the same way (**Scene > Save Scene As...**, rename the root and
    change the values):

    | Scene | Root | Region x, y | Foot | Picture offset | Walls size | Walls position |
    | --- | --- | --- | --- | --- | --- | --- |
    | `farmhouse` | `Farmhouse` | 0, 0 | 80 | (0, −112) | 108, 32 | 62, 64 |
    | `hen_house` | `HenHouse` | 128, 0 | 48 | (0, −80) | 60, 18 | 56, 39 |
    | `well` | `Well` | 256, 0 | 72 | (0, −104) | 36, 14 | 56, 65 |
    | `forecast_board` | `ForecastBoard` | 0, 128 | 80 | (0, −112) | 32, 8 | 56, 76 |
    | `church` | `Church` | 128, 128 | 80 | (0, −112) | 106, 34 | 59, 63 |
    | `neighbour_house` | `NeighbourHouse` | 256, 128 | 80 | (0, −112) | 90, 30 | 57, 65 |
    | `stall` | `Stall` | 384, 128 | 80 | (0, −112) | 68, 16 | 64, 72 |

    The shadow's Region is the same as the picture's. The pond lies flat,
    so it has no shadow and no foot: delete `Shadow`, and give `Picture`
    Region (384, 0, 128, 128), Position (0, 0), Offset (0, −32) and Z Index
    −2, under everything; its walls are 88 × 46 at (64, 61). Save it as
    `scenes/places/pond.tscn`, root `Pond`.
11. **The field.** New scene `Field` (**Y Sort Enabled** on) with a
    **TileMapLayer** `Earth` (the TileSet, Z Index −2): paint 8 × 6 cells
    of field earth (row 4, column 5) from (0, 0), with five of the second
    field-earth tile (column 6) among them. Save it as
    `scenes/places/field.tscn`.
12. **Put them on the map.** In `outside.tscn` add a **Node2D** `Places`
    with **Y Sort Enabled**, and drag the scenes into it at these
    positions: `forecast_board` (32, 128), `farmhouse` (176, 128),
    `hen_house` (320, 128), `well` (32, 304), `field` (176, 304), `pond`
    (464, 304), `stall` (32, 528), `church` (160, 528), `neighbour_house`
    (336, 528).
13. **The edges.** Add a **StaticBody2D** `Edges` with four
    **CollisionShape2D** children, each with a **WorldBoundaryShape2D**:
    `Top` at (0, 0) with Normal (0, 1), `Bottom` at (0, 768) with Normal
    (0, −1), `Left` at (0, 0) with Normal (1, 0), `Right` at (1024, 0) with
    Normal (−1, 0). A world boundary is an endless line; the normal points
    to the side that is open.
14. **In the farm.** Open `farm.tscn`. Add a **Node2D** `World` with **Y
    Sort Enabled**, and drag `outside.tscn` into it. Save.

**Code:** none in this step.

**Why it works:** a TileMapLayer draws thousands of tiles in a few calls,
and each tile brings its TileSet's data with it: its collision shape, its
custom data and its terrain. The game asks the layer about a cell, never
about a picture: "can this be tilled?" is `tillable` on whatever tile is
there. Terrains let Godot choose the tile for each cell of a path from its
neighbours, so you draw a line and the corners and crossings come out
right. With **Y Sort Enabled** on a node, its children are drawn in order
of their y, and a y-sorted child that is itself y-sorted, such as `Places`
in `Outside` in `World`, has its children sorted together with the
others: the farmer, step 5, will sort against every tree and house.

**Screenshot:** ![The TileSet panel at the bottom of the editor with outside.tscn open and Ground selected: the three atlases listed on the left, the ground sheet open in Setup, and Tile Set boxed in the Inspector](../../docs/img/09/step-04.png)

![The TileSet panel's Paint tab with Physics Layer 0 chosen and boxed: the water tiles and stream banks show their full squares](../../docs/img/09/step-04-physics.png)

![The TileSet panel's Paint tab with the tillable custom data chosen and boxed: the two field-earth tiles are ticked](../../docs/img/09/step-04-data.png)

![The TileSet panel's Paint tab with Terrains chosen and boxed: the path tiles show the sides each one runs out of](../../docs/img/09/step-04-terrain.png)

![The 2D editor with outside.tscn: the whole map, the farm inside its fence with the buildings on their lots, the stream and bridge to the east with the wood beyond, and the village to the south; Ground, Water, Fences, Decor, Places and Edges are boxed in the Scene dock](../../docs/img/09/step-04-map.png)

**Checkpoint:** press **F5**. The window shows the top-left corner of the
farm: the forecast board and the farmhouse over grass, the fence along the
top. There is no farmer and no camera yet, so nothing moves. In the editor,
open `outside.tscn` and check that the paths join with no gaps: the lane,
the road south to the village, and a short path from each door.

![The farm and the village from above, at half size: the fenced farm with the farmhouse, hen house, well, field and pond, the lane east to the bridge, the road south to the church, the stall and the neighbour's house](../../docs/img/09/step-04-game.png)

**If it goes wrong:** *A tree's trunk floats above its cell, or sinks into
the one below.* Its **Texture Origin** isn't (0, 13). Paint it again on
every big tile in the TileSet panel.

**Solution:** [solutions/step-04/](solutions/step-04/)

### Step 5: The farmer

**Goal:** make the farmer, a paper doll of five layers that walks in any
direction and faces the way they walk, with a camera that follows them and
stops at the map's edges.

**Nodes and settings:**

1. New scene: **Other Node > CharacterBody2D**, rename it `Farmer`. Set
   **Motion Mode** to **Floating** (seen from above, there is no floor),
   and **Collision > Layer** to layer 2 only, with **Mask** on layer 1. In
   **Project Settings > Layer Names > 2D Physics** name layer 1 `world` and
   layer 2 `farmer`.
2. Children:
   - `Shadow`, a **Sprite2D**: Texture `assets/art/farm_shadows.png`,
     **Hframes** 6, Position (0, −1), **Modulate** alpha 0.4, Z Index −1.
   - `Doll`, a **Node2D**, with five **AnimatedSprite2D** children, in this
     order: `Body` (`char_farm_0bas_body_v01.tres`), `Smock`
     (`char_farm_1out_smck_v01.tres`), `Hair` (`char_farm_4har_shag_v01.tres`),
     `Hat` (`char_farm_5hat_strw_v01.tres`) and `Tool`
     (`char_farm_6tla_till_v01.tres`). Give each Animation `idle_down` and
     Offset (0, −11).
   - `Shape`, a **CollisionShape2D**: a RectangleShape2D (10, 6) at
     (0, −3), round the feet.
   - `Camera`, a **Camera2D**: **Limit** Left 0, Top 0, Right 1024, Bottom
     768; **Position Smoothing > Enabled** on.
3. Save as `res://scenes/farmer.tscn` and attach a new script at
   `res://scripts/farmer.gd`.
4. Open `farm.tscn` and drag `farmer.tscn` into `World`, after `Outside`,
   at Position (232, 228), below the farmhouse door. Save.

**Code:** replace `scripts/farmer.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Farmer
extends CharacterBody2D
## The farmer, seen from above. They walk in any direction and face the way
## they last walked, in one of four facings.

## Walking speed, in pixels a second.
const SPEED := 64.0

## Which way they face: "down", "up", "right" or "left", as the animations
## are named.
var facing := "down"

@onready var _layers: Array[AnimatedSprite2D] = [$Doll/Body, $Doll/Smock, $Doll/Hair, $Doll/Hat, $Doll/Tool]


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
# five pictures stay together.
func _play(animation: String) -> void:
	for layer in _layers:
		layer.play(animation)
```

**Why it works:** `Input.get_vector()` reads the four move actions as one
direction, its length never more than 1, so going diagonally isn't faster.
`move_and_slide()` moves the body and slides it along whatever it hits: a
fence, a house's walls, a tree's trunk. Each picture of the doll is a layer
on the same grid, so playing the same animation on all five keeps them
together. The camera is the farmer's child, so it goes where they go, and
its limits keep it from showing past the map.

**Screenshot:** ![The 2D editor with farmer.tscn open, zoomed on the doll; Shadow, the five Doll layers, Shape and Camera are boxed in the Scene dock, and Motion Mode and Collision Layer in the Inspector](../../docs/img/09/step-05.png)

![The Body layer selected: Sprite Frames, Animation and Offset are boxed](../../docs/img/09/step-05-layer.png)

![The Camera selected: Limit Right 1024, Limit Bottom 768 and Position Smoothing Enabled are boxed](../../docs/img/09/step-05-camera.png)

**Checkpoint:** press **F5**. The farmer stands below the farmhouse door.
Walk with WASD, the arrows or the left stick: they face the way they walk
and the camera follows. Walk into the fence and the farmhouse: they stop.
Walk to the top-left corner: the camera stops at the map's edge.

![The farmer walking down and to the right past the farmhouse, on the path to the lane](../../docs/img/09/step-05-game.png)

**If it goes wrong:** *The farmer walks through the fences.* The fence tiles
have no collision, or the farmer's **Mask** doesn't include layer 1. Check
both.

**Solution:** [solutions/step-05/](solutions/step-05/)

### Step 6: Title, pause and the farm

**Goal:** start the game from the shell's title screen and pause it with the
shell's pause menu.

**Nodes and settings:**

1. Open `shell/title.tscn`, select `Title` and set **Game Scene** in the
   Inspector to `res://scenes/farm.tscn`. Save.
2. Open **Project > Project Settings**. Set **Application > Run > Main
   Scene** (`main_scene`) to `res://shell/title.tscn`.
3. Open `farm.tscn`. Drag `shell/pause_menu.tscn` and
   `shell/end_screen.tscn` onto `Farm`; they are named `PauseMenu` and
   `EndScreen`. The end screen hides itself when the game starts. Add an
   **AudioStreamPlayer** named `Music`: **Stream** `music_farm.wav`,
   **Autoplay** on, **Bus** `Music`. Save.

**Code:** none in this step.

**Why it works:** New Game picks a slot, and the shell's keyboard asks for a
name for the save before the title opens Game Scene. Pausing the tree
stops every node whose **Process Mode** is Inherit, the default: the
farmer stops mid-step. The pause menu's Process Mode is Always, so it alone
keeps working. The end screen waits, hidden, for step 17.

**Screenshot:** ![The 2D editor with title.tscn open: the Inspector shows Title's Game Scene, res://scenes/farm.tscn, boxed](../../docs/img/09/step-06.png)

![farm.tscn: World with the Farmer, PauseMenu, EndScreen and Music boxed in the Scene dock](../../docs/img/09/step-06-farm.png)

**Checkpoint:** press **F5**.

1. Choose **New Game**, then **Slot 1**: the keyboard asks you to name the
   save. Type a name and choose **Done**. The farm opens with its music.
2. Press **Escape** (or **Start**) while the farmer walks: the pause menu
   opens and they stop. Choose **Resume**: they walk on.
3. Pause again and choose **Return to Title**.

![The title screen with the logo, New Game in focus with the hand beside it, Continue, Options and Quit](../../docs/img/09/step-06-game.png)

![The pause menu over the dimmed farm: Paused, with Resume, Options, Save and Return to Title](../../docs/img/09/step-06-game-pause.png)

**If it goes wrong:** *New Game shows "No game scene yet: set Game Scene on
Title".* Title's **Game Scene** is empty: do item 1 again, and save
`title.tscn`.

**Solution:** [solutions/step-06/](solutions/step-06/)

### Step 7: Save data for this game

**Goal:** decide what a save holds for this game: the day and the time of
day, the week's seed, what the farmer carries and where they stand; and put
the farmer back there on Continue.

**Nodes and settings:**

1. Make a script on its own at `res://scripts/game.gd` that inherits
   `Node` (in the FileSystem dock, right-click `scripts`, **Create New >
   Script...**).
2. In **Project > Project Settings > Globals > Autoload**, click
   **Select Script/Scene**, pick it and click **Open**, as in step 2: it
   joins the list as `Game`, below `FocusCursor`.

**Code:** replace `scripts/game.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the day and the time of
## day, the week's seed, what the farmer carries, and where they stand. An
## autoload, reached as Game.

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The minute of the day a day starts at: 06:00.
const DAY_START := 6 * 60
## What the farmer carries at the start of a week: seeds for the field.
const START_ITEMS := {"seeds_turnip": 6, "seeds_bean": 4, "seeds_pumpkin": 2}


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new week: day 1 at 06:00, no seed yet, the first seeds in the bag,
	# outside by the farmhouse door ("spot" empty means the map's start).
	Saves.defaults = {"day": 1, "minute": DAY_START, "seed": 0, "items": START_ITEMS,
			"map": "outside", "spot": [], "facing": "down"}


## The day of the week, 1 to 7.
func day() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("day", 1))


## The time of day in minutes since midnight: 390.0 is 06:30.
func minute() -> float:
	return float(Saves.state.get("minute", DAY_START))


func set_minute(value: float) -> void:
	Saves.state["minute"] = value


## The week's seed: the same seed, the same week.
func run_seed() -> int:
	return int(Saves.state.get("seed", 0))


## How many of an item the farmer carries: count("seeds_bean").
func count(item: String) -> int:
	return int((Saves.state.get("items", START_ITEMS) as Dictionary).get(item, 0))


## Gives the farmer some of an item, or takes some away with a negative
## amount. An item the farmer has none of left is dropped from the list.
func add_item(item: String, amount: int) -> void:
	var items: Dictionary = (Saves.state.get("items", START_ITEMS) as Dictionary).duplicate()
	var left := count(item) + amount
	if left > 0:
		items[item] = left
	else:
		items.erase(item)
	Saves.state["items"] = items


## The map the farmer is on, by its scene's name: "outside".
func map() -> String:
	return str(Saves.state.get("map", "outside"))


## True if the save says where the farmer stands; false for a new week,
## which starts at the map's start.
func has_spot() -> bool:
	return (Saves.state.get("spot", []) as Array).size() == 2


## Where the farmer stands on the map, in pixels.
func spot() -> Vector2:
	var at: Array = Saves.state.get("spot", [0, 0])
	return Vector2(float(at[0]), float(at[1]))


## The way the farmer faces: "down", "up", "right" or "left".
func facing() -> String:
	return str(Saves.state.get("facing", "down"))


## Records where the farmer stands and the way they face, so a save puts
## them back there.
func set_spot(at: Vector2, face: String) -> void:
	Saves.state["spot"] = [at.x, at.y]
	Saves.state["facing"] = face


## The time as a clock shows it: 390.0 is "06:30", 1440.0 "24:00".
func clock_text(minutes: float) -> String:
	var whole := floori(minutes + 0.001)
	return "%02d:%02d" % [floori(whole / 60.0), whole % 60]
```

Replace `scripts/farmer.gd` with this. `place()` is new:

```gdscript
# SPDX-License-Identifier: MIT
class_name Farmer
extends CharacterBody2D
## The farmer, seen from above. They walk in any direction and face the way
## they last walked, in one of four facings.

## Walking speed, in pixels a second.
const SPEED := 64.0

## Which way they face: "down", "up", "right" or "left", as the animations
## are named.
var facing := "down"

@onready var _layers: Array[AnimatedSprite2D] = [$Doll/Body, $Doll/Smock, $Doll/Hair, $Doll/Hat, $Doll/Tool]
@onready var _camera: Camera2D = $Camera


func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = direction * SPEED
	move_and_slide()
	if direction != Vector2.ZERO:
		facing = _facing_for(direction)
		_play("walk_" + facing)
	else:
		_play("idle_" + facing)


## Puts the farmer somewhere at once, facing a way. The camera jumps there
## too, instead of gliding across the map from where they were.
func place(at: Vector2, face: String) -> void:
	position = at
	facing = face
	_play("idle_" + facing)
	_camera.reset_smoothing()


# The facing nearest a direction. Across wins a tie, so a diagonal faces the
# side.
func _facing_for(direction: Vector2) -> String:
	if absf(direction.x) >= absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"


# Plays one animation on every layer. Each starts it on the same frame, so the
# five pictures stay together.
func _play(animation: String) -> void:
	for layer in _layers:
		layer.play(animation)
```

And replace `scripts/farm.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The farm: the scene the game plays in. It holds the map, the farmer and
## the menus. The farmer starts where the save says, and a save records
## where they stand.

@onready var _farmer: Farmer = $World/Farmer


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	# A new week leaves the farmer where the scene has them, by the
	# farmhouse door; Continue puts them back where they were.
	if Game.has_spot():
		_farmer.place(Game.spot(), Game.facing())
	print("Random, Timers and Cooldowns ready: slot %d, day %d, %s, %d turnip seeds" % [
			Saves.slot, Game.day(), Game.clock_text(Game.minute()), Game.count("seeds_turnip")])


# Just before a save: where the farmer stands is where Continue will put them.
func _on_saving() -> void:
	Game.set_spot(_farmer.position, _farmer.facing)
```

**Why it works:** the shell's `Saves` writes whatever is in `Saves.state`,
and `Game` decides what that holds and gives the rest of the game named
ways to read and change it: `Game.day()` instead of `Saves.state["day"]`. A
new week starts from `Saves.defaults`, and a save missing a key, from an
older version of the game, gets that key's default when it loads. Just
before a save, `Saves` emits `saving`, and the farm writes down where the
farmer stands. The camera would glide from where it was to the farmer;
`reset_smoothing()` makes it jump.

**Screenshot:** ![Project Settings, Globals > Autoload: the shell's five autoloads and Game below them, its row boxed](../../docs/img/09/step-07.png)

**Checkpoint:** press **F5**.

1. Choose **New Game**, a slot and **Done**. The Output panel shows
   `Random, Timers and Cooldowns ready: slot 1, day 1, 06:00, 6 turnip
   seeds`.
2. Walk to the well. Pause, choose **Save**: the heading says **Saved**.
   Choose **Return to Title**.
3. Choose **Continue** and the same slot. The farmer stands by the well,
   facing the way they were, and the camera is there at once.

![The farm opened on Continue: the farmer stands by the well, facing left](../../docs/img/09/step-07-game.png)

**If it goes wrong:** *Continue starts at the farmhouse door.* The farm
didn't connect `Saves.saving`, so the save has no spot. Check the first
line of `_ready()` in `farm.gd`.

**Solution:** [solutions/step-07/](solutions/step-07/)

## Part 2: a day on the farm

Part 2 gives the farm its clock: days that start at 06:00 and end at
midnight, a church that keeps hours, crops that grow overnight and hens on
timers. It ends with a complete game in its first form: a week, a fixed
fair list, a win and a lose.

### Step 8: A clock that runs on delta

**Goal:** make the day's clock: game time that moves on by the real time
since the last frame, so an hour takes 15 seconds at any frame rate, shown
in a corner of the screen.

**Nodes and settings:**

1. New scene: **Other Node > CanvasLayer**, rename it `HUD`. Save it as
   `res://scenes/hud.tscn` and attach a script at `res://scripts/hud.gd`.
   A CanvasLayer draws its children on the screen, not in the world, so
   the camera doesn't move them.
2. Give `HUD` a **PanelContainer** named `Clock`: Position (4, 4), Size
   (54, 24), **Theme** `assets/ui/ui_kit.tres`, **Mouse > Filter**
   Ignore. In it, an **HBoxContainer** `Row` with **Theme Overrides >
   Constants > Separation** 2, holding:
   - `Icon`, a **TextureRect**: **Texture > New AtlasTexture**, its
     **Atlas** `assets/ui/hud_icons.png` and **Region** (0, 16, 16, 16),
     the sun. (Click **Edit Region** to pick it.)
   - `Time`, a **Label**: Text `06:00`, **Vertical Alignment** Center.
3. Open `farm.tscn` and drag `hud.tscn` onto `Farm`. Save.

**Code:** replace `scripts/game.gd` with this. `MINUTES_PER_SECOND`,
`running` and `_process()` are new:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the day and the time of
## day, the week's seed, what the farmer carries, and where they stand. An
## autoload, reached as Game.

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The minute of the day a day starts at: 06:00.
const DAY_START := 6 * 60
## What the farmer carries at the start of a week: seeds for the field.
const START_ITEMS := {"seeds_turnip": 6, "seeds_bean": 4, "seeds_pumpkin": 2}
## Game minutes that pass in one real second: an hour every 15 seconds.
const MINUTES_PER_SECOND := 4.0

## True while a week is being played: the Farm sets it. On the title screen
## the clock stands still.
var running := false


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new week: day 1 at 06:00, no seed yet, the first seeds in the bag,
	# outside by the farmhouse door ("spot" empty means the map's start).
	Saves.defaults = {"day": 1, "minute": DAY_START, "seed": 0, "items": START_ITEMS,
			"map": "outside", "spot": [], "facing": "down"}


# The clock moves on by the real time since the last frame, whatever the
# frame rate. Game is an autoload, so pausing the tree stops it too.
func _process(delta: float) -> void:
	if running:
		set_minute(minute() + delta * MINUTES_PER_SECOND)


## The day of the week, 1 to 7.
func day() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("day", 1))


## The time of day in minutes since midnight: 390.0 is 06:30.
func minute() -> float:
	return float(Saves.state.get("minute", DAY_START))


func set_minute(value: float) -> void:
	Saves.state["minute"] = value


## The week's seed: the same seed, the same week.
func run_seed() -> int:
	return int(Saves.state.get("seed", 0))


## How many of an item the farmer carries: count("seeds_bean").
func count(item: String) -> int:
	return int((Saves.state.get("items", START_ITEMS) as Dictionary).get(item, 0))


## Gives the farmer some of an item, or takes some away with a negative
## amount. An item the farmer has none of left is dropped from the list.
func add_item(item: String, amount: int) -> void:
	var items: Dictionary = (Saves.state.get("items", START_ITEMS) as Dictionary).duplicate()
	var left := count(item) + amount
	if left > 0:
		items[item] = left
	else:
		items.erase(item)
	Saves.state["items"] = items


## The map the farmer is on, by its scene's name: "outside".
func map() -> String:
	return str(Saves.state.get("map", "outside"))


## True if the save says where the farmer stands; false for a new week,
## which starts at the map's start.
func has_spot() -> bool:
	return (Saves.state.get("spot", []) as Array).size() == 2


## Where the farmer stands on the map, in pixels.
func spot() -> Vector2:
	var at: Array = Saves.state.get("spot", [0, 0])
	return Vector2(float(at[0]), float(at[1]))


## The way the farmer faces: "down", "up", "right" or "left".
func facing() -> String:
	return str(Saves.state.get("facing", "down"))


## Records where the farmer stands and the way they face, so a save puts
## them back there.
func set_spot(at: Vector2, face: String) -> void:
	Saves.state["spot"] = [at.x, at.y]
	Saves.state["facing"] = face


## The time as a clock shows it: 390.0 is "06:30", 1440.0 "24:00".
func clock_text(minutes: float) -> String:
	var whole := floori(minutes + 0.001)
	return "%02d:%02d" % [floori(whole / 60.0), whole % 60]
```

Replace `scripts/farm.gd` with this. The farm starts the clock and stops it
when it leaves:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The farm: the scene the game plays in. It holds the map, the farmer and
## the menus. The farmer starts where the save says, and a save records
## where they stand.

@onready var _farmer: Farmer = $World/Farmer


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	Game.running = true
	# A new week leaves the farmer where the scene has them, by the
	# farmhouse door; Continue puts them back where they were.
	if Game.has_spot():
		_farmer.place(Game.spot(), Game.facing())
	print("Random, Timers and Cooldowns ready: slot %d, day %d, %s, %d turnip seeds" % [
			Saves.slot, Game.day(), Game.clock_text(Game.minute()), Game.count("seeds_turnip")])


# Leaving the farm, for the title or a test: the clock stops.
func _exit_tree() -> void:
	Game.running = false


# Just before a save: where the farmer stands is where Continue will put them.
func _on_saving() -> void:
	Game.set_spot(_farmer.position, _farmer.facing)
```

And replace `scripts/hud.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The farm's heads-up display, drawn over the map: for now the clock.

@onready var _time: Label = $Clock/Row/Time


# Every frame, the clock shows the time Game keeps. The HUD pauses with the
# game, and so does the clock.
func _process(_delta: float) -> void:
	_time.text = Game.clock_text(Game.minute())
```

**Why it works:** `_process(delta)` runs once a frame, and `delta` is the
time in seconds since the frame before: about 0.0167 at 60 frames a
second, 0.1 at 10. Adding `delta * 4` minutes each frame adds 4 minutes
each second whatever the frame rate; adding a fixed amount each frame
would run the clock six times slower on a computer that manages only 10
frames a second. `Game` is an autoload, so it keeps the clock between
scenes, and like every node it stops when the tree is paused.

**Screenshot:** ![The 2D editor with hud.tscn open: the Clock panel in the top-left corner shows the sun and 06:00; Clock, Row, Icon and Time are boxed in the Scene dock and Theme in the Inspector](../../docs/img/09/step-08.png)

**Checkpoint:**

1. Press **F5** and start a new week. The clock in the top-left reads
   06:00 and moves on one minute every quarter of a second: 07:00 after 15
   seconds. Pause: it stops. Resume: it goes on.
2. Test the frame rate. In **Project Settings**, with **Advanced
   Settings** on, set **Application > Run > Max FPS** (`max_fps`) to 10
   and run again: the farmer moves in jerks, but the clock still reaches
   07:00 after 15 seconds. Set it back to 0.

![Project Settings with Application > Run selected and Max FPS boxed](../../docs/img/09/step-08-fps.png)

![The farm at 07:30: the clock in the top-left corner reads 07:30, the farmer by the farmhouse door](../../docs/img/09/step-08-game.png)

**If it goes wrong:** *The clock stands at 06:00.* `Game.running` is never
set. Check the line `Game.running = true` in the farm's `_ready()`.

**Solution:** [solutions/step-08/](solutions/step-08/)

### Step 9: Doors and a second map

**Goal:** give the farmhouse a door and an inside, a map of its own, and
swap the maps behind a fade to black when the farmer walks through a door.

**Nodes and settings:**

1. **The clear colour.** In **Project Settings**, set **Rendering >
   Environment > Defaults > Default Clear Color**
   (`default_clear_color`) to black, `000000`. A room is smaller than the
   screen; this is what shows round it.
2. **The door.** New scene: **Other Node > Area2D**, rename it `Door`.
   **Collision > Layer**: none; **Mask**: layer 2 only, the farmer. Give it
   a **CollisionShape2D** `Shape` with a RectangleShape2D of (14, 8). Save
   as `res://scenes/door.tscn` and attach a script at
   `res://scripts/door.gd`. Paste its code from below and save. Then in
   the **Node** dock, double-click **body_entered** and connect it to
   `Door` itself: `_on_body_entered`.
3. **The map script.** Open `maps/outside.tscn`, select `Outside` and
   attach a new script at `res://scripts/map.gd`. Paste its code from
   below and save, then set **Size** in the Inspector to (1024, 768).
4. **A door on the farmhouse.** Open `places/farmhouse.tscn` and drag
   `door.tscn` onto `Farmhouse` at Position (56, 84), on the doorstep. Set
   **Door Name** `farmhouse`, **To Map** `farmhouse_inside` and **To
   Door** `front`. Leave **Exit** at (0, 14): the farmer comes out 14
   pixels below the door.
5. **The inside tiles.** Make a second TileSet, as in step 4, and save it
   as `res://scenes/inside_tiles.tres`: Tile Size (16, 16), one **Physics
   Layer**. Add two atlases:
   - `assets/art/tiles_inside.png`, 16 × 16. Paint a full square of
     collision on every tile in columns 0 to 2, on (3, 3), and on all of
     rows 4 and 5: the wall caps and the wall faces.
   - `assets/art/furniture.png`, **Texture Region Size** (32, 32). On
     every tile, paint **Texture Origin** (0, 7) and **Y Sort Origin** 7,
     and on every tile but the rug, (0, 1), a collision rectangle from
     (−12, 0) to (12, 8).
6. **The room.** New scene: **2D Scene**, root `FarmhouseInside`, **Y
   Sort Enabled** on. Drag `scripts/map.gd` onto it and leave **Size** at
   (320, 180), one screen. Give it three **TileMapLayer** children with
   the inside TileSet: `Floor` and `Walls` with Z Index −3, and
   `Furniture` with **Y Sort Enabled**. Paint them from this table. Each
   tile is named as in the sheet's sidecar, `tiles_inside.json` or
   `furniture.json`, with its atlas (column, row):

   | Layer | Tile | Cells |
   | --- | --- | --- |
   | Walls | `cap_in_se` (0, 3), `cap_in_sw` (1, 3), `cap_in_ne` (2, 3), `cap_in_nw` (3, 3) | the corners (3, 1), (16, 1), (3, 10), (16, 10) |
   | Walls | `cap_s` (1, 2) | the top, row 1, columns 4 to 15 |
   | Walls | `cap_n` (1, 0) | the bottom, row 10, columns 4 to 15, but for the doorway: `cap_ne` (2, 0) at (8, 10), `mat` (7, 0) at (9, 10), `cap_nw` (0, 0) at (10, 10) |
   | Walls | `cap_e` (2, 1), `cap_w` (0, 1) | the sides, columns 3 and 16, rows 2 to 9 |
   | Walls | the plaster wall, `_hi` in row 2 and `_lo` in row 3 | column 4 the left piece (0, 4) and (0, 5); columns 5 to 14 the middle (1, 4) and (1, 5), with windows (3, 4) and (3, 5) in columns 6 and 13; column 15 the right piece (2, 4) and (2, 5) |
   | Walls | `rug`, furniture (0, 1) | (11, 8): on this layer, under everything |
   | Floor | `wood_shade_nw` (6, 1) | (4, 4) |
   | Floor | `wood_shade_n` (4, 1) | row 4, columns 5 to 15 |
   | Floor | `wood_shade_w` (5, 1) | column 4, rows 5 to 9 |
   | Floor | `wood_2` (5, 0) | everything else from (5, 5) to (15, 9) |
   | Furniture | `stove` (4, 0), `shelves` (5, 0), `calendar` (1, 1) | (5, 4), (11, 4), (9, 3) |
   | Furniture | `chair_n` (3, 0), `table` (1, 0), `chair_s` (2, 0) | (7, 5), (7, 6), (7, 7) |
   | Furniture | `bed` (0, 0) | (14, 5) |

   Drag `door.tscn` in at (152, 172), in the doorway: **Door Name**
   `front`, **To Map** `outside`, **To Door** `farmhouse`, **Exit** (0,
   −20), so the farmer comes in 20 pixels above it. Save as
   `res://scenes/maps/farmhouse_inside.tscn`.
7. **The farm loads its maps.** Open `farm.tscn`. Delete `Outside` from
   `World`: from now on the farm adds the map from code. Add a
   **CanvasLayer** `Fade` with **Layer** 5, over the HUD, holding:
   - `Black`, a **ColorRect**: **Anchors Preset** Full Rect, **Color**
     black with alpha 0, **Mouse > Filter** Ignore.
   - `DoorSound`, an **AudioStreamPlayer**: **Stream** `sfx_door.wav`,
     **Bus** `SFX`.

   Save.

**Code:** replace `scripts/door.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Door
extends Area2D
## A way into a building or out of one. It knows its own name, the map it
## leads to and the door it comes out of there, and says so when the farmer
## steps in. It doesn't know how maps are changed.

## Emitted when the farmer steps in, with the map this door leads to and the
## door to come out of there.
signal entered(to_map: String, to_door: StringName)

## This door's name, unique on its map: "farmhouse", "front".
@export var door_name: StringName
## The map this door leads to: a scene's name in scenes/maps/.
@export var to_map := ""
## The door on that map to come out of.
@export var to_door: StringName
## Where someone coming out of this door stands, from the door: below it for
## a door in a building's front, above it for one in a room's bottom wall.
@export var exit := Vector2(0, 14)


## The spot to stand on, coming out of this door.
func exit_position() -> Vector2:
	return global_position + exit


# Connected in the Node dock: the Door's own body_entered. The Mask finds
# only the farmer, so any body is them.
func _on_body_entered(_body: Node2D) -> void:
	entered.emit(to_map, to_door)
```

Replace `scripts/map.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Map
extends Node2D
## One of the farm's maps: the outside, or the inside of a building. The
## farm shows one at a time. A map knows its size and its doors, and finds a
## door by its name, wherever the door stands.

## Emitted when the farmer steps into one of the map's doors, with the map it
## leads to and the door to come out of there.
signal door_entered(to_map: String, to_door: StringName)

## The map's size in pixels: the camera stays inside it.
@export var size := Vector2i(320, 180)


func _ready() -> void:
	# Passing a signal up: each door's entered goes straight on as the map's
	# own door_entered, so the farm needs to know only the map. A door inside
	# a place's scene counts too: find_children looks inside instances when
	# its last argument, owned, is false.
	for found: Door in find_children("*", "Door", true, false):
		found.entered.connect(door_entered.emit)


## The door with this name, wherever it stands on the map: a door is found
## by its name, not its place, so a building can stand anywhere. Null if the
## map has none.
func door(door_name: StringName) -> Door:
	for found: Door in find_children("*", "Door", true, false):
		if found.door_name == door_name:
			return found
	push_warning("%s has no door named %s" % [name, door_name])
	return null
```

Replace `scripts/farm.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The farm: the scene the game plays in. It holds the farmer and the menus,
## and shows one map at a time: the outside, or the inside of a building.
## Going through a door fades to black, swaps the map and fades back.

## Where the maps' scenes are: each is named after its map.
const MAP_PATH := "res://scenes/maps/%s.tscn"
## How long the screen takes to go black between maps, and to come back.
const FADE_TIME := 0.25

## The map on show.
var map: Map

## The fade between two maps, while it runs.
var _fade: Tween

@onready var _world: Node2D = $World
@onready var _farmer: Farmer = $World/Farmer
@onready var _black: ColorRect = $Fade/Black
@onready var _door_sound: AudioStreamPlayer = $Fade/DoorSound


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	Game.running = true
	_show_map(Game.map())
	# Continue puts the farmer back where they were; a new week starts them
	# outside, at the farmhouse door.
	if Game.has_spot():
		_farmer.place(Game.spot(), Game.facing())
	else:
		_farmer.place(map.door(&"farmhouse").exit_position(), "down")
	print("Random, Timers and Cooldowns ready: slot %d, day %d, %s, %s" % [
			Saves.slot, Game.day(), Game.clock_text(Game.minute()), Game.map()])


# Leaving the farm, for the title or a test: the clock stops.
func _exit_tree() -> void:
	Game.running = false


# Puts a map in the World, under the farmer, and keeps the camera inside it.
func _show_map(map_name: String) -> void:
	map = (load(MAP_PATH % map_name) as PackedScene).instantiate() as Map
	_world.add_child(map)
	# First in the World: the World sorts its children by y, the map's
	# buildings and trees with the farmer, and the map's own ground layers
	# are drawn below them all by their z index.
	_world.move_child(map, 0)
	# Connected at run time: the map didn't exist until now.
	map.door_entered.connect(_on_door_entered)
	_farmer.set_limits(map.size)
	Game.set_map(map_name)


func _on_door_entered(to_map: String, to_door: StringName) -> void:
	# The farmer stands still until the next map is in.
	_farmer.set_physics_process(false)
	_door_sound.play()
	if _fade != null:
		_fade.kill()
	var old_map := map
	_fade = create_tween()
	_fade.tween_property(_black, ^"color:a", 1.0, FADE_TIME)
	_fade.tween_callback(old_map.queue_free)
	# tween_await (new in 4.7) holds the tween until the old map has left
	# the tree, so the two maps are never in the World together.
	_fade.tween_await(old_map.tree_exited).set_timeout(1.0)
	_fade.tween_callback(_arrive.bind(to_map, to_door))
	_fade.tween_property(_black, ^"color:a", 0.0, FADE_TIME)


# The middle of the fade, with the screen black: the new map, and the farmer
# just out of its door, facing away from it.
func _arrive(to_map: String, to_door: StringName) -> void:
	_show_map(to_map)
	var door := map.door(to_door)
	_farmer.place(door.exit_position(), "up" if door.exit.y < 0 else "down")
	_farmer.set_physics_process(true)


# Just before a save: where the farmer stands is where Continue will put them.
func _on_saving() -> void:
	Game.set_spot(_farmer.position, _farmer.facing)
```

Replace `scripts/farmer.gd` with this. `set_limits()` is new:

```gdscript
# SPDX-License-Identifier: MIT
class_name Farmer
extends CharacterBody2D
## The farmer, seen from above. They walk in any direction and face the way
## they last walked, in one of four facings.

## Walking speed, in pixels a second.
const SPEED := 64.0

## Which way they face: "down", "up", "right" or "left", as the animations
## are named.
var facing := "down"

@onready var _layers: Array[AnimatedSprite2D] = [$Doll/Body, $Doll/Smock, $Doll/Hair, $Doll/Hat, $Doll/Tool]
@onready var _camera: Camera2D = $Camera


func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = direction * SPEED
	move_and_slide()
	if direction != Vector2.ZERO:
		facing = _facing_for(direction)
		_play("walk_" + facing)
	else:
		_play("idle_" + facing)


## Puts the farmer somewhere at once, facing a way. The camera jumps there
## too, instead of gliding across the map from where they were.
func place(at: Vector2, face: String) -> void:
	position = at
	facing = face
	_play("idle_" + facing)
	_camera.reset_smoothing()


## Keeps the camera inside a map of this size, in pixels.
func set_limits(map_size: Vector2i) -> void:
	_camera.limit_right = map_size.x
	_camera.limit_bottom = map_size.y


# The facing nearest a direction. Across wins a tie, so a diagonal faces the
# side.
func _facing_for(direction: Vector2) -> String:
	if absf(direction.x) >= absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"


# Plays one animation on every layer. Each starts it on the same frame, so the
# five pictures stay together.
func _play(animation: String) -> void:
	for layer in _layers:
		layer.play(animation)
```

And replace `scripts/game.gd` with this. `set_map()` is new; `map()` has
been there since step 7:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the day and the time of
## day, the week's seed, what the farmer carries, and where they stand. An
## autoload, reached as Game.

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The minute of the day a day starts at: 06:00.
const DAY_START := 6 * 60
## What the farmer carries at the start of a week: seeds for the field.
const START_ITEMS := {"seeds_turnip": 6, "seeds_bean": 4, "seeds_pumpkin": 2}
## Game minutes that pass in one real second: an hour every 15 seconds.
const MINUTES_PER_SECOND := 4.0

## True while a week is being played: the Farm sets it. On the title screen
## the clock stands still.
var running := false


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new week: day 1 at 06:00, no seed yet, the first seeds in the bag,
	# outside by the farmhouse door ("spot" empty means the map's start).
	Saves.defaults = {"day": 1, "minute": DAY_START, "seed": 0, "items": START_ITEMS,
			"map": "outside", "spot": [], "facing": "down"}


# The clock moves on by the real time since the last frame, whatever the
# frame rate. Game is an autoload, so pausing the tree stops it too.
func _process(delta: float) -> void:
	if running:
		set_minute(minute() + delta * MINUTES_PER_SECOND)


## The day of the week, 1 to 7.
func day() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("day", 1))


## The time of day in minutes since midnight: 390.0 is 06:30.
func minute() -> float:
	return float(Saves.state.get("minute", DAY_START))


func set_minute(value: float) -> void:
	Saves.state["minute"] = value


## The week's seed: the same seed, the same week.
func run_seed() -> int:
	return int(Saves.state.get("seed", 0))


## How many of an item the farmer carries: count("seeds_bean").
func count(item: String) -> int:
	return int((Saves.state.get("items", START_ITEMS) as Dictionary).get(item, 0))


## Gives the farmer some of an item, or takes some away with a negative
## amount. An item the farmer has none of left is dropped from the list.
func add_item(item: String, amount: int) -> void:
	var items: Dictionary = (Saves.state.get("items", START_ITEMS) as Dictionary).duplicate()
	var left := count(item) + amount
	if left > 0:
		items[item] = left
	else:
		items.erase(item)
	Saves.state["items"] = items


## The map the farmer is on, by its scene's name: "outside".
func map() -> String:
	return str(Saves.state.get("map", "outside"))


## Records the map the farmer is on now.
func set_map(map_name: String) -> void:
	Saves.state["map"] = map_name


## True if the save says where the farmer stands; false for a new week,
## which starts at the map's start.
func has_spot() -> bool:
	return (Saves.state.get("spot", []) as Array).size() == 2


## Where the farmer stands on the map, in pixels.
func spot() -> Vector2:
	var at: Array = Saves.state.get("spot", [0, 0])
	return Vector2(float(at[0]), float(at[1]))


## The way the farmer faces: "down", "up", "right" or "left".
func facing() -> String:
	return str(Saves.state.get("facing", "down"))


## Records where the farmer stands and the way they face, so a save puts
## them back there.
func set_spot(at: Vector2, face: String) -> void:
	Saves.state["spot"] = [at.x, at.y]
	Saves.state["facing"] = face


## The time as a clock shows it: 390.0 is "06:30", 1440.0 "24:00".
func clock_text(minutes: float) -> String:
	var whole := floori(minutes + 0.001)
	return "%02d:%02d" % [floori(whole / 60.0), whole % 60]
```

**Why it works:** a door knows only its own name and where it leads, and
emits a signal; the map passes it on, and the farm, the only one that can
swap maps, does the swapping. Each step of the Tween waits for the one
before: fade to black, free the old map, wait until it has really left
the tree, add the new one, fade back. `tween_await()`, new in Godot 4.7,
makes a Tween wait for a signal, so the wait is part of the same sequence;
`set_timeout(1.0)` lets it go on after a second even if the signal never
comes. The farmer finds the door to come out of by its name, so a building
can be moved and its door comes with it.

**Screenshot:** ![The 2D editor with farmhouse_inside.tscn open: the room with its plank floor, the stove, shelves, table and chairs, the bed and the rug, the doorway in the bottom wall; Floor, Walls, Furniture and Door are boxed in the Scene dock, and Door Name, To Map, To Door and Exit in the Inspector](../../docs/img/09/step-09.png)

![farmhouse.tscn with the Door on the doorstep boxed, and its Door Name, To Map and To Door in the Inspector](../../docs/img/09/step-09-place.png)

![farm.tscn: World, Fade, Black and DoorSound boxed in the Scene dock, and Black's Color in the Inspector](../../docs/img/09/step-09-farm.png)

**Checkpoint:** press **F5** and start a new week. The farmer stands below
the farmhouse door. Walk up into it: the door creaks, the screen goes
black and comes back with the farmer inside, by the doorway, facing up.
The room sits in the middle of a black screen and the camera holds still.
Walk down into the doorway: you are back outside, below the door, facing
down. Save inside, return to the title and Continue: you are inside again.

![Inside the farmhouse: the room in the middle of the black screen, the farmer just in from the doorway, facing up towards the stove and the table](../../docs/img/09/step-09-game.png)

**If it goes wrong:** *Walking into the door does nothing.* The door's
**Mask** isn't layer 2, or `body_entered` isn't connected. Check both in
`door.tscn`; the Node dock shows a green icon beside a connected signal.

**Solution:** [solutions/step-09/](solutions/step-09/)

### Step 10: Days, a calendar and bed

**Goal:** end the day at midnight, start the next at 06:00 in bed, let the
farmer go to bed from 18:00, and show the week as seven boxes on the HUD.

**Nodes and settings:**

1. **Something to use.** Make a script on its own at
   `res://scripts/reach.gd` and paste its code from below. A Reach is an
   Area2D: the space round something the farmer can use with **interact**.
2. **The bed.** Open `maps/farmhouse_inside.tscn`. Add an **Area2D**
   named `Bed` at (232, 92): drag `reach.gd` onto it, **Collision >
   Layer** none, **Mask** layer 2. Give it a **CollisionShape2D** `Shape`,
   a RectangleShape2D of (40, 32), round the bed. Add a **Node2D**
   `Spots` with a **Marker2D** child named `Bed` at (232, 112): where the
   farmer wakes, by the bed. Save.
3. **The calendar.** Open `hud.tscn`. Add a **PanelContainer** `Week`:
   **Anchors Preset** Top Right, offsets left −156, top 4, right −4,
   bottom 28, **Theme** `ui_kit.tres`, **Mouse > Filter** Ignore. In it,
   an **HBoxContainer** `Row` (Separation 4) holding a **Label** `Day`
   (Text `Day 1`, Vertical Alignment Center) and an **HBoxContainer**
   `Days` (Separation 0). The script fills `Days` with seven boxes.
4. **Sleep sounds.** Open `farm.tscn`. In `Fade`, add two
   **AudioStreamPlayer**s on the `SFX` bus: `SleepSound` (`sfx_sleep.wav`)
   and `MorningSound` (`sfx_morning.wav`). Save.

**Code:** replace `scripts/reach.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Reach
extends Area2D
## The space round something the farmer can use. While they stand in it, the
## interact action uses it: the Reach says so, and whoever listens decides
## what using it means.

## Emitted when the farmer, standing in the Reach, presses interact.
signal used


func _unhandled_input(event: InputEvent) -> void:
	# The Mask finds only the farmer, so any body inside is them.
	if event.is_action_pressed(&"interact") and has_overlapping_bodies():
		# One press uses one thing, even where two Reaches overlap.
		get_viewport().set_input_as_handled()
		used.emit()
```

Replace `scripts/game.gd` with this. The day ends at `DAY_END`;
`start_day()` begins the next:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the day and the time of
## day, the week's seed, what the farmer carries, and where they stand. An
## autoload, reached as Game.

## Emitted when the clock passes the hour: 7 at 07:00.
signal hour_changed(hour: int)
## Emitted when the clock reaches 24:00. It stands there until start_day().
signal day_ended
## Emitted when a new day starts at 06:00, with its number.
signal day_started(day: int)

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The minute of the day a day starts at: 06:00.
const DAY_START := 6 * 60
## What the farmer carries at the start of a week: seeds for the field.
const START_ITEMS := {"seeds_turnip": 6, "seeds_bean": 4, "seeds_pumpkin": 2}
## Game minutes that pass in one real second: an hour every 15 seconds.
const MINUTES_PER_SECOND := 4.0
## Midnight, the end of a day: the clock stops there until the next day.
const DAY_END := 24 * 60
## The days in a week. The fair is on the last.
const WEEK_DAYS := 7

## True while a week is being played: the Farm sets it. On the title screen
## the clock stands still.
var running := false


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new week: day 1 at 06:00, no seed yet, the first seeds in the bag,
	# outside by the farmhouse door ("spot" empty means the map's start).
	Saves.defaults = {"day": 1, "minute": DAY_START, "seed": 0, "items": START_ITEMS,
			"map": "outside", "spot": [], "facing": "down"}


# The clock moves on by the real time since the last frame, whatever the
# frame rate. Game is an autoload, so pausing the tree stops it too.
func _process(delta: float) -> void:
	if running and minute() < DAY_END:
		set_minute(minute() + delta * MINUTES_PER_SECOND)


## The day of the week, 1 to 7.
func day() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("day", 1))


## The time of day in minutes since midnight: 390.0 is 06:30.
func minute() -> float:
	return float(Saves.state.get("minute", DAY_START))


## Sets the clock, and says so when that passes an hour or reaches midnight.
## The clock never goes past 24:00.
func set_minute(value: float) -> void:
	var before := minute()
	var after := minf(value, DAY_END)
	Saves.state["minute"] = after
	# Every hour passed is announced, even if one frame passes two.
	for hour in range(floori(before / 60.0) + 1, floori(after / 60.0) + 1):
		hour_changed.emit(hour)
	if before < DAY_END and after >= DAY_END:
		day_ended.emit()


## The next morning: the next day at 06:00.
func start_day() -> void:
	Saves.state["day"] = day() + 1
	Saves.state["minute"] = float(DAY_START)
	day_started.emit(day())


## The week's seed: the same seed, the same week.
func run_seed() -> int:
	return int(Saves.state.get("seed", 0))


## How many of an item the farmer carries: count("seeds_bean").
func count(item: String) -> int:
	return int((Saves.state.get("items", START_ITEMS) as Dictionary).get(item, 0))


## Gives the farmer some of an item, or takes some away with a negative
## amount. An item the farmer has none of left is dropped from the list.
func add_item(item: String, amount: int) -> void:
	var items: Dictionary = (Saves.state.get("items", START_ITEMS) as Dictionary).duplicate()
	var left := count(item) + amount
	if left > 0:
		items[item] = left
	else:
		items.erase(item)
	Saves.state["items"] = items


## The map the farmer is on, by its scene's name: "outside".
func map() -> String:
	return str(Saves.state.get("map", "outside"))


## Records the map the farmer is on now.
func set_map(map_name: String) -> void:
	Saves.state["map"] = map_name


## True if the save says where the farmer stands; false for a new week,
## which starts at the map's start.
func has_spot() -> bool:
	return (Saves.state.get("spot", []) as Array).size() == 2


## Where the farmer stands on the map, in pixels.
func spot() -> Vector2:
	var at: Array = Saves.state.get("spot", [0, 0])
	return Vector2(float(at[0]), float(at[1]))


## The way the farmer faces: "down", "up", "right" or "left".
func facing() -> String:
	return str(Saves.state.get("facing", "down"))


## Records where the farmer stands and the way they face, so a save puts
## them back there.
func set_spot(at: Vector2, face: String) -> void:
	Saves.state["spot"] = [at.x, at.y]
	Saves.state["facing"] = face


## The time as a clock shows it: 390.0 is "06:30", 1440.0 "24:00".
func clock_text(minutes: float) -> String:
	var whole := floori(minutes + 0.001)
	return "%02d:%02d" % [floori(whole / 60.0), whole % 60]
```

Replace `scripts/map.gd` with this. A map now passes on its Reaches too,
and knows its spots:

```gdscript
# SPDX-License-Identifier: MIT
class_name Map
extends Node2D
## One of the farm's maps: the outside, or the inside of a building. The
## farm shows one at a time. A map knows its size and its doors, and finds a
## door by its name, wherever the door stands.

## Emitted when the farmer steps into one of the map's doors, with the map it
## leads to and the door to come out of there.
signal door_entered(to_map: String, to_door: StringName)
## Emitted when the farmer uses something on the map, with the name of its
## Reach: "Bed".
signal used(what: StringName)

## The map's size in pixels: the camera stays inside it.
@export var size := Vector2i(320, 180)


func _ready() -> void:
	# Passing a signal up: each door's entered goes straight on as the map's
	# own door_entered, so the farm needs to know only the map. A door inside
	# a place's scene counts too: find_children looks inside instances when
	# its last argument, owned, is false.
	for found: Door in find_children("*", "Door", true, false):
		found.entered.connect(door_entered.emit)
	# The same for every Reach, with its name bound on, so the farm can
	# tell the bed from the next thing.
	for reach: Reach in find_children("*", "Reach", true, false):
		reach.used.connect(used.emit.bind(reach.name))


## The door with this name, wherever it stands on the map: a door is found
## by its name, not its place, so a building can stand anywhere. Null if the
## map has none.
func door(door_name: StringName) -> Door:
	for found: Door in find_children("*", "Door", true, false):
		if found.door_name == door_name:
			return found
	push_warning("%s has no door named %s" % [name, door_name])
	return null


## A named spot on the map: the position of a Marker2D in its Spots node.
func spot(spot_name: StringName) -> Vector2:
	return (get_node(NodePath("Spots/" + spot_name)) as Marker2D).global_position
```

Replace `scripts/farm.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The farm: the scene the game plays in. It holds the farmer and the menus,
## and shows one map at a time: the outside, or the inside of a building.
## Going through a door fades to black, swaps the map and fades back; so
## does a night's sleep, which ends in bed the next morning.

## Where the maps' scenes are: each is named after its map.
const MAP_PATH := "res://scenes/maps/%s.tscn"
## How long the screen takes to go black between maps, and to come back.
const FADE_TIME := 0.25
## How long the night takes to fall, and the morning to come.
const NIGHT_TIME := 1.0
## The first minute the bed lets the farmer sleep: 18:00.
const SLEEP_FROM := 18 * 60

## The map on show.
var map: Map

## The fade between two maps, while it runs.
var _fade: Tween

@onready var _world: Node2D = $World
@onready var _farmer: Farmer = $World/Farmer
@onready var _black: ColorRect = $Fade/Black
@onready var _door_sound: AudioStreamPlayer = $Fade/DoorSound
@onready var _sleep_sound: AudioStreamPlayer = $Fade/SleepSound
@onready var _morning_sound: AudioStreamPlayer = $Fade/MorningSound


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	# Game is an autoload, so its signals reach any scene: here, midnight.
	Game.day_ended.connect(_on_day_ended)
	Game.running = true
	_show_map(Game.map())
	# Continue puts the farmer back where they were; a new week starts them
	# outside, at the farmhouse door.
	if Game.has_spot():
		_farmer.place(Game.spot(), Game.facing())
	else:
		_farmer.place(map.door(&"farmhouse").exit_position(), "down")
	print("Random, Timers and Cooldowns ready: slot %d, day %d, %s, %s" % [
			Saves.slot, Game.day(), Game.clock_text(Game.minute()), Game.map()])


# Leaving the farm, for the title or a test: the clock stops.
func _exit_tree() -> void:
	Game.running = false


# Puts a map in the World, under the farmer, and keeps the camera inside it.
func _show_map(map_name: String) -> void:
	map = (load(MAP_PATH % map_name) as PackedScene).instantiate() as Map
	_world.add_child(map)
	# First in the World: the World sorts its children by y, the map's
	# buildings and trees with the farmer, and the map's own ground layers
	# are drawn below them all by their z index.
	_world.move_child(map, 0)
	# Connected at run time: the map didn't exist until now.
	map.door_entered.connect(_on_door_entered)
	map.used.connect(_on_used)
	_farmer.set_limits(map.size)
	Game.set_map(map_name)


# Fades to black over a time, frees the map on show, calls arrive (which
# shows the next one), and fades back in. The farmer stands still meanwhile.
func _change_map(time: float, arrive: Callable) -> void:
	_farmer.set_physics_process(false)
	var old_map := map
	_fade = create_tween()
	_fade.tween_property(_black, ^"color:a", 1.0, time)
	_fade.tween_callback(old_map.queue_free)
	# tween_await (new in 4.7) holds the tween until the old map has left
	# the tree, so the two maps are never in the World together.
	_fade.tween_await(old_map.tree_exited).set_timeout(1.0)
	_fade.tween_callback(arrive)
	_fade.tween_property(_black, ^"color:a", 0.0, time)
	_fade.tween_callback(_farmer.set_physics_process.bind(true))


func _on_door_entered(to_map: String, to_door: StringName) -> void:
	# One change at a time: a door touched during a fade is ignored.
	if _fade != null and _fade.is_running():
		return
	_door_sound.play()
	_change_map(FADE_TIME, _arrive.bind(to_map, to_door))


# The middle of a door's fade, with the screen black: the new map, and the
# farmer just out of its door, facing away from it.
func _arrive(to_map: String, to_door: StringName) -> void:
	_show_map(to_map)
	var door := map.door(to_door)
	_farmer.place(door.exit_position(), "up" if door.exit.y < 0 else "down")


func _on_used(what: StringName) -> void:
	if what == &"Bed":
		if Game.minute() >= SLEEP_FROM:
			_sleep()
		else:
			Toast.show_message("Too early for bed: you can sleep from 18:00.")


# 24:00: the farmer falls asleep wherever they are. If a door's fade is
# running, the night waits for it.
func _on_day_ended() -> void:
	if _fade != null and _fade.is_running():
		await _fade.finished
	_sleep()


# The night: the clock stops, the screen goes slowly black, and the next day
# starts in the farmhouse, the farmer by their bed.
func _sleep() -> void:
	Game.running = false
	_sleep_sound.play()
	_change_map(NIGHT_TIME, _wake)


func _wake() -> void:
	Game.start_day()
	_show_map("farmhouse_inside")
	_farmer.place(map.spot(&"Bed"), "down")
	_morning_sound.play()
	Game.running = true


# Just before a save: where the farmer stands is where Continue will put them.
func _on_saving() -> void:
	Game.set_spot(_farmer.position, _farmer.facing)
```

And replace `scripts/hud.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The farm's heads-up display, drawn over the map: the clock, and the week
## as seven boxes, the fair on the last.

const ICONS := preload("res://assets/ui/hud_icons.png")
## Where each kind of day box is on the icon sheet.
const DAY_BOX := Rect2(32, 16, 16, 16)
const DAY_PAST := Rect2(48, 16, 16, 16)
const DAY_TODAY := Rect2(64, 16, 16, 16)
const DAY_FAIR := Rect2(80, 16, 16, 16)

@onready var _time: Label = $Clock/Row/Time
@onready var _day: Label = $Week/Row/Day
@onready var _days: HBoxContainer = $Week/Row/Days


func _ready() -> void:
	# One box a day, made here rather than drawn seven times in the scene.
	for i in Game.WEEK_DAYS:
		var box := TextureRect.new()
		var icon := AtlasTexture.new()
		icon.atlas = ICONS
		box.texture = icon
		_days.add_child(box)
	Game.day_started.connect(show_day)
	show_day(Game.day())


# Every frame, the clock shows the time Game keeps. The HUD pauses with the
# game, and so does the clock.
func _process(_delta: float) -> void:
	_time.text = Game.clock_text(Game.minute())


## Shows the week with this day as today: the days gone crossed off, and the
## fair's rosette on the last until it comes.
func show_day(day: int) -> void:
	_day.text = "Day %d" % day
	for i in _days.get_child_count():
		var box_day := i + 1
		var region := DAY_BOX
		if box_day < day:
			region = DAY_PAST
		elif box_day == day:
			region = DAY_TODAY
		elif box_day == Game.WEEK_DAYS:
			region = DAY_FAIR
		((_days.get_child(i) as TextureRect).texture as AtlasTexture).region = region
```

**Why it works:** `set_minute()` is the only way the clock moves, so it is
the one place that notices midnight: it stops the clock there and emits
`day_ended` once. The farm listens and puts the farmer to bed, wherever
they are, behind a long fade; `start_day()` moves the calendar on and
emits `day_started`, and the HUD redraws its boxes. A Reach knows only
that the farmer pressed **interact** inside it, and its map passes on
*which* Reach it was, by its name; the farm decides that `Bed` means
sleep.

**Screenshot:** ![farmhouse_inside.tscn with the Bed reach over the bed and the Spots/Bed marker beside it boxed, and the reach's Collision Mask in the Inspector](../../docs/img/09/step-10.png)

![hud.tscn with the Week panel in the top-right corner, Day 1 and seven boxes; Week, Day and Days boxed](../../docs/img/09/step-10-hud.png)

**Checkpoint:** press **F5** and start a new week.

1. The top-right shows Day 1 and seven boxes, the first marked as today.
2. Go into the farmhouse and press **E** (or the bottom face button) by
   the bed before 18:00: a message says *Too early for bed: you can sleep
   from 18:00.*
3. Wait until 18:00, three minutes, and press **E** by the bed: the
   screen fades out with a lullaby and back in at 06:00 on Day 2, the
   farmer standing by the bed. The calendar has moved on one box.
4. Stay out until midnight: the farmer falls asleep where they stand and
   wakes in the farmhouse.

![Inside the farmhouse at 18:30 on day 3: the farmer stands by the bed, facing up; the calendar shows Day 3](../../docs/img/09/step-10-game.png)

**If it goes wrong:** *Pressing E by the bed does nothing.* The Reach's
**Mask** isn't layer 2, or the reach is named something other than `Bed`:
the farm matches it by name.

**Solution:** [solutions/step-10/](solutions/step-10/)

### Step 11: Dusk, night and lamps

**Goal:** colour the whole map by the time of day, from a gradient drawn
in Aseprite, and light the lamps and windows from 19:00 to 06:00.

**Nodes and settings:**

1. **The day's colour.** Open `farm.tscn` and add a **CanvasModulate**
   named `DayLight` to `Farm`. Attach a script at
   `res://scripts/day_light.gd`. A CanvasModulate tints everything in its
   canvas layer, the map and the farmer, but not the HUD, which is a
   CanvasLayer of its own.
2. **A light that knows the time.** Make a script on its own at
   `res://scripts/night_light.gd` and paste its code from below.
3. **The lamp.** New scene: **2D Scene**, root `Lamp`, saved as
   `res://scenes/lamp.tscn` with a script at `res://scripts/lamp.gd`:
   - `Shadow`, a **Sprite2D**: `farm_shadows.png`, Hframes 6, **Frame** 5,
     Position (0, −1), Modulate alpha 0.4, Z Index −1.
   - `Sprite`, an **AnimatedSprite2D**: Sprite Frames
     `assets/art/lamp.tres`, Animation `unlit`, Offset (0, −16).
   - `Light`, a **PointLight2D** at (0, −26): drag `night_light.gd` onto
     it; **Color** (1, 0.85, 0.55), **Energy** 0.7. Leave **Glow** at (0,
     0, 64, 64), the round glow in `glows.png`. In the Node dock, connect
     its **switched** signal to `Lamp`: `_on_light_switched`.
   - `Post`, a **StaticBody2D** with a **CollisionShape2D** `Shape` at
     (0, −2): a RectangleShape2D (6, 4).
4. **Lamps on the farm.** In `maps/outside.tscn`, add a **Node2D**
   `Lamps` with **Y Sort Enabled** and three `lamp.tscn` instances:
   `Lamp1` (250, 252) and `Lamp2` (296, 290) on the farm path, `Lamp3`
   (300, 652) in the village.
5. **Lit windows.** Each window light is a **PointLight2D** with
   `night_light.gd`, **Color** (1, 0.8, 0.45) and **Glow** (64, 0, 32, 32),
   the small square glow:

   | Scene | `WindowLeft` | `WindowRight` |
   | --- | --- | --- |
   | `places/farmhouse.tscn` | (30, 60) | (84, 60) |
   | `places/church.tscn` | (26, 58) | (86, 58) |
   | `places/neighbour_house.tscn` | (29, 59) | (83, 59) |

6. **The stove.** In `maps/farmhouse_inside.tscn`, add a **PointLight2D**
   `StoveGlow` at (88, 72) with `night_light.gd`: **Color** (1, 0.6, 0.3),
   **Texture Scale** 1.5.

**Code:** replace `scripts/day_light.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name DayLight
extends CanvasModulate
## Tints the whole map with the time of day: every colour on the map is
## multiplied by this one. The colours come from a strip drawn in Aseprite,
## one pixel an hour from midnight, blended between the hours.

## The day's colours, 24 x 1: pixel 0 is midnight, pixel 12 noon.
const GRADIENT := preload("res://assets/art/day_gradient.png")

# The strip's pixels, read once: a texture lives on the graphics card, an
# Image in memory, where get_pixel can read it.
var _image: Image


func _ready() -> void:
	_image = GRADIENT.get_image()


func _process(_delta: float) -> void:
	color = color_at(Game.minute())


## The colour for a time of day: this hour's pixel, blended toward the next
## one by how far the hour has gone.
func color_at(minute: float) -> Color:
	var hour := floori(minute / 60.0) % 24
	var next := (hour + 1) % 24
	var part := fmod(minute, 60.0) / 60.0
	return _image.get_pixel(hour, 0).lerp(_image.get_pixel(next, 0), part)
```

Replace `scripts/night_light.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name NightLight
extends PointLight2D
## A light that is on at night, from 19:00 to 06:00: a lamp, or a lit
## window. Its glow is cut from the glows sheet.

## Emitted when the light comes on or goes off.
signal switched(on: bool)

## The first hour the lights are on, and the first they are off.
const ON_FROM := 19
const OFF_FROM := 6
const GLOWS := preload("res://assets/art/glows.png")

## Which glow, as a region of glows.png: the lamp's (0, 0, 64, 64) or a
## window's (64, 0, 32, 32).
@export var glow := Rect2i(0, 0, 64, 64)


func _ready() -> void:
	# A light draws its whole texture: it ignores an AtlasTexture's region.
	# So the glow is copied out of the sheet into a texture of its own.
	texture = ImageTexture.create_from_image(GLOWS.get_image().get_region(glow))
	Game.hour_changed.connect(_on_hour_changed)
	Game.day_started.connect(_on_day_started)
	_set_on(is_night(Game.minute()))


## True from 19:00 until 06:00.
static func is_night(minute: float) -> bool:
	var hour := floori(minute / 60.0)
	return hour >= ON_FROM or hour < OFF_FROM


func _on_hour_changed(hour: int) -> void:
	if hour == ON_FROM:
		_set_on(true)


# A new day starts at 06:00, when the lights go off.
func _on_day_started(_day: int) -> void:
	_set_on(false)


func _set_on(on: bool) -> void:
	enabled = on
	switched.emit(on)
```

Replace `scripts/lamp.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## A lamp post: its flame burns while its light is on.


# Connected in the Node dock: the Light's switched. The Light first says
# whether it is on in its own _ready, which runs before the lamp's, so this
# finds the Sprite by its path rather than an @onready variable that isn't
# set yet.
func _on_light_switched(on: bool) -> void:
	($Sprite as AnimatedSprite2D).play(&"lit" if on else &"unlit")
```

And replace `scripts/hud.gd` with this. The clock's icon turns to the moon
at night:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The farm's heads-up display, drawn over the map: the clock, and the week
## as seven boxes, the fair on the last.

const ICONS := preload("res://assets/ui/hud_icons.png")
## Where each kind of day box is on the icon sheet.
const DAY_BOX := Rect2(32, 16, 16, 16)
const DAY_PAST := Rect2(48, 16, 16, 16)
const DAY_TODAY := Rect2(64, 16, 16, 16)
const DAY_FAIR := Rect2(80, 16, 16, 16)
## The clock's sun and moon.
const CLOCK_DAY := Rect2(0, 16, 16, 16)
const CLOCK_NIGHT := Rect2(16, 16, 16, 16)

@onready var _time: Label = $Clock/Row/Time
@onready var _clock_icon: AtlasTexture = ($Clock/Row/Icon as TextureRect).texture
@onready var _day: Label = $Week/Row/Day
@onready var _days: HBoxContainer = $Week/Row/Days


func _ready() -> void:
	# One box a day, made here rather than drawn seven times in the scene.
	for i in Game.WEEK_DAYS:
		var box := TextureRect.new()
		var icon := AtlasTexture.new()
		icon.atlas = ICONS
		box.texture = icon
		_days.add_child(box)
	Game.day_started.connect(show_day)
	show_day(Game.day())


# Every frame, the clock shows the time Game keeps, with a moon at night.
# The HUD pauses with the game, and so does the clock.
func _process(_delta: float) -> void:
	_time.text = Game.clock_text(Game.minute())
	_clock_icon.region = CLOCK_NIGHT if NightLight.is_night(Game.minute()) else CLOCK_DAY


## Shows the week with this day as today: the days gone crossed off, and the
## fair's rosette on the last until it comes.
func show_day(day: int) -> void:
	_day.text = "Day %d" % day
	for i in _days.get_child_count():
		var box_day := i + 1
		var region := DAY_BOX
		if box_day < day:
			region = DAY_PAST
		elif box_day == day:
			region = DAY_TODAY
		elif box_day == Game.WEEK_DAYS:
			region = DAY_FAIR
		((_days.get_child(i) as TextureRect).texture as AtlasTexture).region = region
```

**Why it works:** `day_gradient.png` holds one colour for each hour,
drawn in Aseprite; `DayLight` blends this hour's colour into the next by
the minutes past, so dusk comes on smoothly, and the CanvasModulate
multiplies every pixel of the map by it. A PointLight2D adds light on top,
so a lamp shows through the dark. Its texture must be an image of its own:
given an AtlasTexture, a light draws the whole sheet, so `NightLight` cuts
its glow out of `glows.png` into an ImageTexture. It switches on at 19:00
from the `hour_changed` signal and off when a new day starts.

**Screenshot:** ![farm.tscn with DayLight selected and boxed, and its Script in the Inspector](../../docs/img/09/step-11.png)

![lamp.tscn zoomed on the lamp: Shadow, Sprite, Light and Post boxed, and the light's Color, Energy and Glow in the Inspector](../../docs/img/09/step-11-lamp.png)

**Checkpoint:** press **F5**, start a new week and wait for the evening.
From 18:00 the farm turns orange and then blue. At 19:00 the lamps light
with a warm glow, the farmhouse windows shine and the clock shows the
moon. Indoors, the stove glows. At 06:00 the lights go out.

![The farm path at 19:30, at dusk: the light is dim and warm, the lamps are lit, and the farmhouse windows glow](../../docs/img/09/step-11-game-dusk.png)

![The farm path at 21:00, in the dark blue night: two lamps throw warm circles of light round the farmer, and the moon shows on the clock](../../docs/img/09/step-11-game.png)

**If it goes wrong:** *A lamp lights up as a big square with the whole
glow sheet in it.* The light's **Texture** was set to an AtlasTexture.
Clear it: `NightLight` makes its own from **Glow**.

**Solution:** [solutions/step-11/](solutions/step-11/)

### Step 12: The church keeps hours

**Goal:** give the church a bell that rings every hour from 07:00 to
21:00, a door that opens only from 08:00 to 18:00, and an inside.

**Nodes and settings:**

1. **A locked sound.** Open `door.tscn` and add an **AudioStreamPlayer**
   `LockedSound`: `sfx_locked.wav`, Bus `SFX`.
2. **The bell.** Open `places/church.tscn` and attach a new script at
   `res://scripts/church.gd` to `Church`. Give `Picture` an
   **AnimatedSprite2D** child `Bell` at (56, −92), in the tower: Sprite
   Frames `assets/art/church_bell.tres`, Animation `idle`. Give `Bell` an
   **AudioStreamPlayer2D** `Sound`: `sfx_bell.wav`, **Max Distance** 600,
   Bus `SFX`. A 2D player sounds louder the nearer the farmer is.
3. **The church door.** Drag `door.tscn` onto `Church` at (56, 84): Door
   Name `church`, To Map `church_inside`, To Door `front`, and, once the
   code below is in, **Opens** 8 and **Closes** 18.
4. **The inside.** Make `res://scenes/maps/church_inside.tscn` as you
   made the farmhouse's in step 9: root `ChurchInside` with `map.gd`, the
   three layers, and a door at (152, 172) with Door Name `front`, To Map
   `outside`, To Door `church` and Exit (0, −20). It is one tile wider on
   each side, and built of stone:

   | Layer | Tile | Cells |
   | --- | --- | --- |
   | Walls | the four `cap_in_` corners, as in the farmhouse | (2, 1), (17, 1), (2, 10), (17, 10) |
   | Walls | `cap_s`, `cap_n`, `cap_e`, `cap_w`, as in the farmhouse | rows 1 and 10, columns 3 to 16, with the same doorway at (8, 10) to (10, 10); columns 2 and 17, rows 2 to 9 |
   | Walls | the stone wall: left (4, 4) over (4, 5), middle (5, 4) over (5, 5), right (6, 4) over (6, 5), window (7, 4) over (7, 5) | rows 2 and 3: the left piece in column 3, windows in columns 5 and 14, the right piece in column 16, the middle everywhere else |
   | Floor | `stone_shade_nw` (6, 3), `stone_shade_n` (4, 3), `stone_shade_w` (5, 3), `stone_2` (5, 2) | (3, 4); row 4, columns 4 to 16; column 3, rows 5 to 9; the rest, to (16, 9) |
   | Furniture | `lectern` (3, 1), `candles` (4, 1), `notice_board` (5, 1), `plant_tall` (4, 2) | (9, 4); (7, 4) and (11, 4); (15, 4); (4, 4) |
   | Furniture | `pew` (2, 1) | (6, 6), (6, 8), (12, 6), (12, 8) |

   Add two **PointLight2D**s with `night_light.gd`, `CandleLeft` at (120,
   64) and `CandleRight` at (184, 64): Color (1, 0.75, 0.4), Energy 0.8.

**Code:** replace `scripts/church.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The church: its bell rings every hour from 07:00 to 21:00, swinging in
## the tower for as long as its sound lasts.

## The first hour and the last that the bell rings.
const FIRST_BELL := 7
const LAST_BELL := 21

@onready var _bell: AnimatedSprite2D = $Picture/Bell
@onready var _sound: AudioStreamPlayer2D = $Picture/Bell/Sound


func _ready() -> void:
	Game.hour_changed.connect(_on_hour_changed)


func _on_hour_changed(hour: int) -> void:
	if hour >= FIRST_BELL and hour <= LAST_BELL:
		ring()


## Swings the bell and rings it; the bell comes to rest when the sound ends.
func ring() -> void:
	_bell.play(&"ring")
	_sound.play()
	await _sound.finished
	_bell.play(&"idle")
```

And replace `scripts/door.gd` with this. `opens`, `closes` and `is_open()`
are new:

```gdscript
# SPDX-License-Identifier: MIT
class_name Door
extends Area2D
## A way into a building or out of one. It knows its own name, the map it
## leads to and the door it comes out of there, and says so when the farmer
## steps in. It doesn't know how maps are changed.

## Emitted when the farmer steps in, with the map this door leads to and the
## door to come out of there.
signal entered(to_map: String, to_door: StringName)

## This door's name, unique on its map: "farmhouse", "front".
@export var door_name: StringName
## The map this door leads to: a scene's name in scenes/maps/.
@export var to_map := ""
## The door on that map to come out of.
@export var to_door: StringName
## The hours the door lets the farmer in: from opens:00 until closes:00.
## Both -1, the default: always open.
@export var opens := -1
@export var closes := -1
## Where someone coming out of this door stands, from the door: below it for
## a door in a building's front, above it for one in a room's bottom wall.
@export var exit := Vector2(0, 14)


## The spot to stand on, coming out of this door.
func exit_position() -> Vector2:
	return global_position + exit


## True if the door lets the farmer in at this minute of the day.
func is_open(minute: float) -> bool:
	if opens < 0:
		return true
	return minute >= opens * 60 and minute < closes * 60


# Connected in the Node dock: the Door's own body_entered. The Mask finds
# only the farmer, so any body is them. Out of hours the door stays shut and
# says when it opens.
func _on_body_entered(_body: Node2D) -> void:
	if is_open(Game.minute()):
		entered.emit(to_map, to_door)
	else:
		($LockedSound as AudioStreamPlayer).play()
		Toast.show_message("Closed. Open %02d:00 to %02d:00." % [opens, closes])
```

**Why it works:** the church keeps no timer of its own: it listens to
`Game.hour_changed`, which the clock emits once for each hour it passes,
and rings between `FIRST_BELL` and `LAST_BELL`. `ring()` plays the swing,
then `await`s the sound's `finished` signal before the bell hangs still
again, so the bell moves exactly as long as it sounds. A door with
`opens` at −1 is always open; the church door compares the clock with its
hours each time the farmer steps in.

**Screenshot:** ![church.tscn with the Door boxed, and its To Map, Opens and Closes in the Inspector](../../docs/img/09/step-12.png)

![church.tscn with the Bell in the tower and its Sound boxed, and Sprite Frames in the Inspector](../../docs/img/09/step-12-bell.png)

![church_inside.tscn: the stone room with the lectern between two candles, four pews, the notice board and a tall plant; Floor, Walls, Furniture and Door boxed](../../docs/img/09/step-12-room.png)

**Checkpoint:** press **F5** and start a new week.

1. Walk south to the village before 08:00 and into the church door: a
   clunk, and *Closed. Open 08:00 to 18:00.*
2. Wait by the church for the hour: the bell swings and rings, louder the
   closer you stand.
3. After 08:00 the door lets you in. The candles inside light at 19:00.

![The church at 10:00 with the bell swinging in the tower](../../docs/img/09/step-12-game.png)

![The farmer at the church door at 07:00, with the message Closed. Open 08:00 to 18:00.](../../docs/img/09/step-12-game-closed.png)

![Inside the church: the farmer by the doorway facing up, the pews either side, the lectern and candles at the far wall](../../docs/img/09/step-12-game-inside.png)

**If it goes wrong:** *The bell never rings.* `church.gd` connects to
`Game.hour_changed` in `_ready()`; check that `Game` emits it in
`set_minute()` (step 10's `game.gd`).

**Solution:** [solutions/step-12/](solutions/step-12/)

### Step 13: Tilling the field

**Goal:** till the field's earth with the hoe, cell by cell in front of the
farmer, and draw the tilled soil with a terrain so its edges join.

**Nodes and settings:**

1. **A tilled terrain.** Open `scenes/farm_tiles.tres`. In the Inspector,
   under **Terrain Sets > Terrain Set 0**, add a third terrain named
   `tilled`. Then in the TileSet panel's **Paint > Terrains**, paint it on
   the ground sheet's four by four from column 4, row 0 to column 7, row
   3, with the same side numbers as the path (step 4): the tile in column
   4 + *c*, row *r* runs out of the sides that add up to *r* × 4 + *c*.
   The four by four to its right, columns 8 to 11, is the same soil wet;
   it isn't part of the terrain.
2. **The field's soil.** Open `places/field.tscn` and attach a new script
   at `res://scripts/field.gd` to `Field`. Add a **TileMapLayer** `Soil`
   with the farm TileSet and **Z Index** −2, after `Earth` so it draws over
   it, and an **AudioStreamPlayer2D** `TillSound`: `sfx_till.wav`, Bus
   `SFX`. Save.

**Code:** replace `scripts/field.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Field
extends Node2D
## The field: earth that the hoe tills into soil. The Earth layer says which
## tiles can be tilled (the "tillable" custom data); the Soil layer above it
## draws the tilled ones, joined up with their neighbours by the terrain.

## The tilled soil's terrain in the TileSet's terrain set 0.
const TILLED := 2

@onready var _earth: TileMapLayer = $Earth
@onready var _soil: TileMapLayer = $Soil
@onready var _till_sound: AudioStreamPlayer2D = $TillSound


func _ready() -> void:
	# The soil is in the save, not the scene: draw what has been tilled.
	_soil.set_cells_terrain_connect(Game.tilled_cells(), 0, TILLED)


## The field's cell under a point on the map.
func cell_at(point: Vector2) -> Vector2i:
	return _earth.local_to_map(_earth.to_local(point))


## Tills the tile under a point on the map if the earth there can be tilled
## and isn't yet. True if it did.
func till(point: Vector2) -> bool:
	var cell := cell_at(point)
	var data := _earth.get_cell_tile_data(cell)
	# No tile there (off the field) gives null.
	if data == null or not data.get_custom_data("tillable") or Game.is_tilled(cell):
		return false
	Game.till(cell)
	# The terrain picks the tile for this cell and fixes its neighbours, so a
	# row of tilled tiles reads as one strip of soil.
	_soil.set_cells_terrain_connect([cell], 0, TILLED)
	_till_sound.play()
	return true
```

Replace `scripts/game.gd` with this. The soil is part of the save:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the day and the time of
## day, the week's seed, what the farmer carries, and where they stand. An
## autoload, reached as Game.

## Emitted when the clock passes the hour: 7 at 07:00.
signal hour_changed(hour: int)
## Emitted when the clock reaches 24:00. It stands there until start_day().
signal day_ended
## Emitted when a new day starts at 06:00, with its number.
signal day_started(day: int)

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The minute of the day a day starts at: 06:00.
const DAY_START := 6 * 60
## What the farmer carries at the start of a week: seeds for the field.
const START_ITEMS := {"seeds_turnip": 6, "seeds_bean": 4, "seeds_pumpkin": 2}
## Game minutes that pass in one real second: an hour every 15 seconds.
const MINUTES_PER_SECOND := 4.0
## Midnight, the end of a day: the clock stops there until the next day.
const DAY_END := 24 * 60
## The days in a week. The fair is on the last.
const WEEK_DAYS := 7

## True while a week is being played: the Farm sets it. On the title screen
## the clock stands still.
var running := false


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new week: day 1 at 06:00, no seed yet, the first seeds in the bag,
	# outside by the farmhouse door ("spot" empty means the map's start).
	Saves.defaults = {"day": 1, "minute": DAY_START, "seed": 0, "items": START_ITEMS,
			"map": "outside", "spot": [], "facing": "down", "soil": {}}


# The clock moves on by the real time since the last frame, whatever the
# frame rate. Game is an autoload, so pausing the tree stops it too.
func _process(delta: float) -> void:
	if running and minute() < DAY_END:
		set_minute(minute() + delta * MINUTES_PER_SECOND)


## The day of the week, 1 to 7.
func day() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("day", 1))


## The time of day in minutes since midnight: 390.0 is 06:30.
func minute() -> float:
	return float(Saves.state.get("minute", DAY_START))


## Sets the clock, and says so when that passes an hour or reaches midnight.
## The clock never goes past 24:00.
func set_minute(value: float) -> void:
	var before := minute()
	var after := minf(value, DAY_END)
	Saves.state["minute"] = after
	# Every hour passed is announced, even if one frame passes two.
	for hour in range(floori(before / 60.0) + 1, floori(after / 60.0) + 1):
		hour_changed.emit(hour)
	if before < DAY_END and after >= DAY_END:
		day_ended.emit()


## The next morning: the next day at 06:00.
func start_day() -> void:
	Saves.state["day"] = day() + 1
	Saves.state["minute"] = float(DAY_START)
	day_started.emit(day())


## The week's seed: the same seed, the same week.
func run_seed() -> int:
	return int(Saves.state.get("seed", 0))


## How many of an item the farmer carries: count("seeds_bean").
func count(item: String) -> int:
	return int((Saves.state.get("items", START_ITEMS) as Dictionary).get(item, 0))


## Gives the farmer some of an item, or takes some away with a negative
## amount. An item the farmer has none of left is dropped from the list.
func add_item(item: String, amount: int) -> void:
	var items: Dictionary = (Saves.state.get("items", START_ITEMS) as Dictionary).duplicate()
	var left := count(item) + amount
	if left > 0:
		items[item] = left
	else:
		items.erase(item)
	Saves.state["items"] = items


## The map the farmer is on, by its scene's name: "outside".
func map() -> String:
	return str(Saves.state.get("map", "outside"))


## Records the map the farmer is on now.
func set_map(map_name: String) -> void:
	Saves.state["map"] = map_name


## True if the save says where the farmer stands; false for a new week,
## which starts at the map's start.
func has_spot() -> bool:
	return (Saves.state.get("spot", []) as Array).size() == 2


## Where the farmer stands on the map, in pixels.
func spot() -> Vector2:
	var at: Array = Saves.state.get("spot", [0, 0])
	return Vector2(float(at[0]), float(at[1]))


## The way the farmer faces: "down", "up", "right" or "left".
func facing() -> String:
	return str(Saves.state.get("facing", "down"))


## Records where the farmer stands and the way they face, so a save puts
## them back there.
func set_spot(at: Vector2, face: String) -> void:
	Saves.state["spot"] = [at.x, at.y]
	Saves.state["facing"] = face


## The time as a clock shows it: 390.0 is "06:30", 1440.0 "24:00".
func clock_text(minutes: float) -> String:
	var whole := floori(minutes + 0.001)
	return "%02d:%02d" % [floori(whole / 60.0), whole % 60]


## The field's tilled cells. The save keeps them as "x,y" keys, as JSON
## keys must be strings.
func tilled_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for key: String in _soil():
		var parts := key.split(",")
		cells.append(Vector2i(int(parts[0]), int(parts[1])))
	return cells


func is_tilled(cell: Vector2i) -> bool:
	return _soil().has(_key(cell))


## Records a field cell as tilled.
func till(cell: Vector2i) -> void:
	var soil := _soil().duplicate(true)
	soil[_key(cell)] = {}
	Saves.state["soil"] = soil


func _soil() -> Dictionary:
	return Saves.state.get("soil", {})


func _key(cell: Vector2i) -> String:
	return "%d,%d" % [cell.x, cell.y]
```

Replace `scripts/farmer.gd` with this. **use_tool** plays the hoe swing,
waits for it to end, then says where it landed:

```gdscript
# SPDX-License-Identifier: MIT
class_name Farmer
extends CharacterBody2D
## The farmer, seen from above. They walk in any direction and face the way
## they last walked, in one of four facings, and use a tool on the tile in
## front of them.

## Emitted when a tool's animation has played, with the tool and the point
## on the map it was used on: the middle of the tile in front.
signal tool_used(tool: String, at: Vector2)

## Walking speed, in pixels a second.
const SPEED := 64.0
## The animation row each tool plays.
const ACTIONS := {"hoe": "tilling"}
## Where a tool works, from the farmer's feet, for each facing: the middle of
## the tile in front of them.
const FRONT := {"down": Vector2(0, 8), "up": Vector2(0, -14), "right": Vector2(12, -3), "left": Vector2(-12, -3)}

## Which way they face: "down", "up", "right" or "left", as the animations
## are named.
var facing := "down"
## The tool in hand.
var tool := "hoe"
## True while a tool's animation plays: the farmer stands still.
var busy := false

@onready var _layers: Array[AnimatedSprite2D] = [$Doll/Body, $Doll/Smock, $Doll/Hair, $Doll/Hat, $Doll/Tool]
@onready var _camera: Camera2D = $Camera


func _physics_process(_delta: float) -> void:
	if busy:
		return
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = direction * SPEED
	move_and_slide()
	if direction != Vector2.ZERO:
		facing = _facing_for(direction)
		_play("walk_" + facing)
	else:
		_play("idle_" + facing)


func _unhandled_input(event: InputEvent) -> void:
	# Not while a tool is in use, nor while the farm holds them still.
	if event.is_action_pressed(&"use_tool") and not busy and is_physics_processing():
		get_viewport().set_input_as_handled()
		use_tool()


## Plays the tool's animation on the spot, then says the tool was used.
func use_tool() -> void:
	busy = true
	_play(ACTIONS[tool] + "_" + facing)
	# await stops this function here and lets the game run on; it carries
	# on when the body layer has played the row to its end, 480 ms for the
	# hoe. The row doesn't loop, so it does end.
	await _layers[0].animation_finished
	busy = false
	tool_used.emit(tool, front())
	_play("idle_" + facing)


## The middle of the tile in front of the farmer, on the map.
func front() -> Vector2:
	return position + (FRONT[facing] as Vector2)


## Puts the farmer somewhere at once, facing a way. The camera jumps there
## too, instead of gliding across the map from where they were.
func place(at: Vector2, face: String) -> void:
	position = at
	facing = face
	_play("idle_" + facing)
	_camera.reset_smoothing()


## Keeps the camera inside a map of this size, in pixels.
func set_limits(map_size: Vector2i) -> void:
	_camera.limit_right = map_size.x
	_camera.limit_bottom = map_size.y


# The facing nearest a direction. Across wins a tie, so a diagonal faces the
# side.
func _facing_for(direction: Vector2) -> String:
	if absf(direction.x) >= absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"


# Plays one animation on every layer. Each starts it on the same frame, so the
# five pictures stay together.
func _play(animation: String) -> void:
	for layer in _layers:
		layer.play(animation)
```

Replace `scripts/map.gd` with this. `field()` is new:

```gdscript
# SPDX-License-Identifier: MIT
class_name Map
extends Node2D
## One of the farm's maps: the outside, or the inside of a building. The
## farm shows one at a time. A map knows its size and its doors, and finds a
## door by its name, wherever the door stands.

## Emitted when the farmer steps into one of the map's doors, with the map it
## leads to and the door to come out of there.
signal door_entered(to_map: String, to_door: StringName)
## Emitted when the farmer uses something on the map, with the name of its
## Reach: "Bed".
signal used(what: StringName)

## The map's size in pixels: the camera stays inside it.
@export var size := Vector2i(320, 180)


func _ready() -> void:
	# Passing a signal up: each door's entered goes straight on as the map's
	# own door_entered, so the farm needs to know only the map. A door inside
	# a place's scene counts too: find_children looks inside instances when
	# its last argument, owned, is false.
	for found: Door in find_children("*", "Door", true, false):
		found.entered.connect(door_entered.emit)
	# The same for every Reach, with its name bound on, so the farm can
	# tell the bed from the next thing.
	for reach: Reach in find_children("*", "Reach", true, false):
		reach.used.connect(used.emit.bind(reach.name))


## The door with this name, wherever it stands on the map: a door is found
## by its name, not its place, so a building can stand anywhere. Null if the
## map has none.
func door(door_name: StringName) -> Door:
	for found: Door in find_children("*", "Door", true, false):
		if found.door_name == door_name:
			return found
	push_warning("%s has no door named %s" % [name, door_name])
	return null


## A named spot on the map: the position of a Marker2D in its Spots node.
func spot(spot_name: StringName) -> Vector2:
	return (get_node(NodePath("Spots/" + spot_name)) as Marker2D).global_position


## The map's field, if it has one: the outside does, the insides don't.
func field() -> Field:
	var found := find_children("*", "Field", true, false)
	return found[0] as Field if not found.is_empty() else null
```

And replace `scripts/farm.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The farm: the scene the game plays in. It holds the farmer and the menus,
## and shows one map at a time: the outside, or the inside of a building.
## Going through a door fades to black, swaps the map and fades back; so
## does a night's sleep, which ends in bed the next morning.

## Where the maps' scenes are: each is named after its map.
const MAP_PATH := "res://scenes/maps/%s.tscn"
## How long the screen takes to go black between maps, and to come back.
const FADE_TIME := 0.25
## How long the night takes to fall, and the morning to come.
const NIGHT_TIME := 1.0
## The first minute the bed lets the farmer sleep: 18:00.
const SLEEP_FROM := 18 * 60

## The map on show.
var map: Map

## The fade between two maps, while it runs.
var _fade: Tween

@onready var _world: Node2D = $World
@onready var _farmer: Farmer = $World/Farmer
@onready var _black: ColorRect = $Fade/Black
@onready var _door_sound: AudioStreamPlayer = $Fade/DoorSound
@onready var _sleep_sound: AudioStreamPlayer = $Fade/SleepSound
@onready var _morning_sound: AudioStreamPlayer = $Fade/MorningSound


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	# Game is an autoload, so its signals reach any scene: here, midnight.
	Game.day_ended.connect(_on_day_ended)
	_farmer.tool_used.connect(_on_tool_used)
	Game.running = true
	_show_map(Game.map())
	# Continue puts the farmer back where they were; a new week starts them
	# outside, at the farmhouse door.
	if Game.has_spot():
		_farmer.place(Game.spot(), Game.facing())
	else:
		_farmer.place(map.door(&"farmhouse").exit_position(), "down")
	print("Random, Timers and Cooldowns ready: slot %d, day %d, %s, %s" % [
			Saves.slot, Game.day(), Game.clock_text(Game.minute()), Game.map()])


# Leaving the farm, for the title or a test: the clock stops.
func _exit_tree() -> void:
	Game.running = false


# Puts a map in the World, under the farmer, and keeps the camera inside it.
func _show_map(map_name: String) -> void:
	map = (load(MAP_PATH % map_name) as PackedScene).instantiate() as Map
	_world.add_child(map)
	# First in the World: the World sorts its children by y, the map's
	# buildings and trees with the farmer, and the map's own ground layers
	# are drawn below them all by their z index.
	_world.move_child(map, 0)
	# Connected at run time: the map didn't exist until now.
	map.door_entered.connect(_on_door_entered)
	map.used.connect(_on_used)
	_farmer.set_limits(map.size)
	Game.set_map(map_name)


# Fades to black over a time, frees the map on show, calls arrive (which
# shows the next one), and fades back in. The farmer stands still meanwhile.
func _change_map(time: float, arrive: Callable) -> void:
	_farmer.set_physics_process(false)
	var old_map := map
	_fade = create_tween()
	_fade.tween_property(_black, ^"color:a", 1.0, time)
	_fade.tween_callback(old_map.queue_free)
	# tween_await (new in 4.7) holds the tween until the old map has left
	# the tree, so the two maps are never in the World together.
	_fade.tween_await(old_map.tree_exited).set_timeout(1.0)
	_fade.tween_callback(arrive)
	_fade.tween_property(_black, ^"color:a", 0.0, time)
	_fade.tween_callback(_farmer.set_physics_process.bind(true))


func _on_door_entered(to_map: String, to_door: StringName) -> void:
	# One change at a time: a door touched during a fade is ignored.
	if _fade != null and _fade.is_running():
		return
	_door_sound.play()
	_change_map(FADE_TIME, _arrive.bind(to_map, to_door))


# The middle of a door's fade, with the screen black: the new map, and the
# farmer just out of its door, facing away from it.
func _arrive(to_map: String, to_door: StringName) -> void:
	_show_map(to_map)
	var door := map.door(to_door)
	_farmer.place(door.exit_position(), "up" if door.exit.y < 0 else "down")


func _on_used(what: StringName) -> void:
	if what == &"Bed":
		if Game.minute() >= SLEEP_FROM:
			_sleep()
		else:
			Toast.show_message("Too early for bed: you can sleep from 18:00.")


# A tool works on the map's field, if the map has one.
func _on_tool_used(tool: String, at: Vector2) -> void:
	var field := map.field()
	if field == null:
		return
	if tool == "hoe":
		field.till(at)


# 24:00: the farmer falls asleep wherever they are. If a door's fade is
# running, the night waits for it.
func _on_day_ended() -> void:
	if _fade != null and _fade.is_running():
		await _fade.finished
	_sleep()


# The night: the clock stops, the screen goes slowly black, and the next day
# starts in the farmhouse, the farmer by their bed.
func _sleep() -> void:
	Game.running = false
	_sleep_sound.play()
	_change_map(NIGHT_TIME, _wake)


func _wake() -> void:
	Game.start_day()
	_show_map("farmhouse_inside")
	_farmer.place(map.spot(&"Bed"), "down")
	_morning_sound.play()
	Game.running = true


# Just before a save: where the farmer stands is where Continue will put them.
func _on_saving() -> void:
	Game.set_spot(_farmer.position, _farmer.facing)
```

**Why it works:** the farmer `await`s the swing's `animation_finished`,
so the hoe hits the ground when the animation does, and is `busy` until
then, which stops a second swing starting mid-swing. `front()` is the
point just ahead of their feet; the field turns it into a cell and asks
the Earth layer's `tillable` custom data whether it can be tilled.
`set_cells_terrain_connect()` takes the list of tilled cells and picks
each one's tile from its neighbours, so a row of tilled cells joins up
like the path does. The soil is kept in `Game` by cell, not in the layer,
so it is saved, and the field can draw itself again from it at any time.

**Screenshot:** ![The TileSet panel's Paint tab with Terrains chosen and boxed: the tilled soil tiles, columns 4 to 7, show the sides each one runs out of](../../docs/img/09/step-13.png)

![field.tscn: Earth, Soil and TillSound boxed in the Scene dock, and Soil's Z Index in the Inspector](../../docs/img/09/step-13-field.png)

**Checkpoint:** press **F5** and start a new week. Walk to the field below
the farmhouse and press **J** (or the left face button) facing the earth:
the farmer swings the hoe, and with a thud the cell in front turns to
tilled soil. Till a few cells in a row and round a corner: the soil joins
up. Swing on the grass: the hoe swings, but the grass stays. Save and Continue: the tilled
cells are still there.

![The farmer swinging the hoe at the field; a short row of tilled soil turns a corner and joins up](../../docs/img/09/step-13-game.png)

**If it goes wrong:** *The farmer swings but the earth doesn't change.*
The field earth tiles have no `tillable` custom data. Paint it on in the
TileSet panel (step 4, item 6).

**Solution:** [solutions/step-13/](solutions/step-13/)

### Step 14: Crops as Resources

**Goal:** describe each crop in a Resource file of its own, plant seeds,
water the soil, and grow the crops overnight: a stage for each watered
night, wilting after two dry ones.

**Nodes and settings:**

1. **The crop's data.** Make a script on its own at
   `res://scripts/crop_data.gd` and paste its code from below. It extends
   `Resource` and has a `class_name`, so it is a new kind of resource.
2. **Three crops.** Make a folder `data/crops`. Right-click it, **Create
   New > Resource...**, search for `CropData`, and save it as
   `turnip.tres`. Set its values in the Inspector; make `bean.tres` and
   `pumpkin.tres` the same way:

   | File | Id | Seeds | Row | Stages | Wilted |
   | --- | --- | --- | --- | --- | --- |
   | `turnip.tres` | `turnip` | `seeds_turnip` | 0 | 0, 1, 4 | 5 |
   | `bean.tres` | `bean` | `seeds_bean` | 1 | 0, 1, 2, 4 | 5 |
   | `pumpkin.tres` | `pumpkin` | `seeds_pumpkin` | 2 | 0, 1, 2, 3, 4 | 5 |

   **Row** is the crop's row in `crops.png`. **Stages** lists the column
   to draw after each night: the last is the crop ready to pick, and
   **Wilted** is the column of the wilted plant. So a turnip takes two
   watered nights and a pumpkin four.
3. **The field.** Open `places/field.tscn`. Add a **Node2D** `Crops` with
   **Y Sort Enabled**, and two more **AudioStreamPlayer2D**s on `SFX`:
   `WaterSound` (`sfx_water.wav`) and `PlantSound` (`sfx_plant.wav`).
4. **The tool bar.** Open `hud.tscn` and add an **HBoxContainer** `Tools`:
   **Anchors Preset** Center Bottom, offsets left −64, top −28, right 64,
   bottom −4, **Theme** `ui_kit.tres`, Separation 2, Mouse Filter Ignore.
   The script fills it with a slot for each tool.

**Code:** replace `scripts/crop_data.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name CropData
extends Resource
## One crop, as data: what it is, what its seeds are, and how it looks at
## each stage. A watered night moves it one stage on, so a crop with three
## stages is ready after two nights.

## The crop's name in the save and the item it gives: "turnip".
@export var id := ""
## The item that plants it: "seeds_turnip".
@export var seeds := ""
## Its row on crops.png, where each picture is 16 x 32.
@export var row := 0
## The columns on crops.png for each stage, from seed to ready.
@export var stages: Array[int] = [0, 1, 4]
## The column for a crop that went dry too long.
@export var wilted := 5


## Watered nights from planting to ready.
func days() -> int:
	return stages.size() - 1


## The picture for a stage, as a region of crops.png.
func region(stage: int) -> Rect2:
	var column := stages[clampi(stage, 0, stages.size() - 1)]
	return Rect2(column * 16, row * 32, 16, 32)
```

Replace `scripts/field.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Field
extends Node2D
## The field: earth that the hoe tills into soil, the can waters and seeds
## are planted in. The Earth layer says which tiles can be tilled (the
## "tillable" custom data); the Soil layer above it draws the tilled ones,
## joined up by the terrain; the crops stand on top. What is where lives in
## Game's save; the field only draws it.

## The tilled soil's terrain in the TileSet's terrain set 0.
const TILLED := 2
## A watered tile is four columns right of its dry twin on the sheet.
const WET := Vector2i(4, 0)
const CROPS_TEXTURE := preload("res://assets/art/crops.png")
const EFFECTS := preload("res://assets/art/farm_effects.tres")

@onready var _earth: TileMapLayer = $Earth
@onready var _soil: TileMapLayer = $Soil
@onready var _crops: Node2D = $Crops
@onready var _till_sound: AudioStreamPlayer2D = $TillSound
@onready var _water_sound: AudioStreamPlayer2D = $WaterSound
@onready var _plant_sound: AudioStreamPlayer2D = $PlantSound


func _ready() -> void:
	redraw()


## The field's cell under a point on the map.
func cell_at(point: Vector2) -> Vector2i:
	return _earth.local_to_map(_earth.to_local(point))


## Tills the tile under a point on the map if the earth there can be tilled
## and isn't yet, or digs up a wilted crop. True if it did.
func till(point: Vector2) -> bool:
	var cell := cell_at(point)
	if Game.is_wilted(cell):
		Game.clear_crop(cell)
		redraw()
		_till_sound.play()
		return true
	var data := _earth.get_cell_tile_data(cell)
	# No tile there (off the field) gives null.
	if data == null or not data.get_custom_data("tillable") or Game.is_tilled(cell):
		return false
	Game.till(cell)
	redraw()
	_till_sound.play()
	return true


## Waters the tilled tile under a point. True if it was dry.
func water(point: Vector2) -> bool:
	var cell := cell_at(point)
	if not Game.is_tilled(cell) or Game.is_wet(cell):
		return false
	Game.water(cell)
	redraw()
	_water_sound.play()
	return true


## Plants a crop in the tilled tile under a point, if nothing grows there.
## True if it did.
func plant(point: Vector2, crop: CropData) -> bool:
	var cell := cell_at(point)
	if not Game.is_tilled(cell) or Game.crop_at(cell) != "":
		return false
	Game.plant(cell, crop.id)
	redraw()
	_plant_sound.play()
	return true


## Draws the soil and the crops as the save has them.
func redraw() -> void:
	# The terrain knows only dry soil: the watered tiles aren't in it. So
	# the soil is drawn dry and joined up first, then each watered tile is
	# swapped for its wet twin.
	_soil.clear()
	_soil.set_cells_terrain_connect(Game.tilled_cells(), 0, TILLED)
	for cell in Game.wet_cells():
		_soil.set_cell(cell, 0, _soil.get_cell_atlas_coords(cell) + WET)
	for old in _crops.get_children():
		old.queue_free()
	for cell in Game.tilled_cells():
		if Game.crop_at(cell) != "":
			_crops.add_child(_crop_sprite(cell))


# A crop's picture, its foot at the bottom of its cell, so the farmer goes
# behind it from above and in front of it from below. A ready crop sparkles.
func _crop_sprite(cell: Vector2i) -> Sprite2D:
	var crop := Game.crop(Game.crop_at(cell))
	var sprite := Sprite2D.new()
	sprite.texture = CROPS_TEXTURE
	sprite.region_enabled = true
	if Game.is_wilted(cell):
		sprite.region_rect = Rect2(crop.wilted * 16, crop.row * 32, 16, 32)
	else:
		sprite.region_rect = crop.region(Game.crop_stage(cell))
	sprite.position = _soil.map_to_local(cell) + Vector2(0, 6)
	sprite.offset = Vector2(0, -14)
	if Game.is_ready(cell):
		var sparkle := AnimatedSprite2D.new()
		sparkle.name = "Sparkle"
		sparkle.sprite_frames = EFFECTS
		sparkle.offset = Vector2(0, -16)
		sparkle.play(&"sparkle")
		sprite.add_child(sparkle)
	return sprite
```

Replace `scripts/game.gd` with this. `_grow_crops()` runs at the start of
each day:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the day and the time of
## day, the week's seed, what the farmer carries, and where they stand. An
## autoload, reached as Game.

## Emitted when the clock passes the hour: 7 at 07:00.
signal hour_changed(hour: int)
## Emitted when the clock reaches 24:00. It stands there until start_day().
signal day_ended
## Emitted when a new day starts at 06:00, with its number.
signal day_started(day: int)
## Emitted when what the farmer carries changes.
signal items_changed

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The minute of the day a day starts at: 06:00.
const DAY_START := 6 * 60
## What the farmer carries at the start of a week: seeds for the field.
const START_ITEMS := {"seeds_turnip": 6, "seeds_bean": 4, "seeds_pumpkin": 2}
## Game minutes that pass in one real second: an hour every 15 seconds.
const MINUTES_PER_SECOND := 4.0
## Midnight, the end of a day: the clock stops there until the next day.
const DAY_END := 24 * 60
## The days in a week. The fair is on the last.
const WEEK_DAYS := 7

## True while a week is being played: the Farm sets it. On the title screen
## the clock stands still.
var running := false


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new week: day 1 at 06:00, no seed yet, the first seeds in the bag,
	# outside by the farmhouse door ("spot" empty means the map's start).
	Saves.defaults = {"day": 1, "minute": DAY_START, "seed": 0, "items": START_ITEMS,
			"map": "outside", "spot": [], "facing": "down", "soil": {}}


# The clock moves on by the real time since the last frame, whatever the
# frame rate. Game is an autoload, so pausing the tree stops it too.
func _process(delta: float) -> void:
	if running and minute() < DAY_END:
		set_minute(minute() + delta * MINUTES_PER_SECOND)


## The day of the week, 1 to 7.
func day() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("day", 1))


## The time of day in minutes since midnight: 390.0 is 06:30.
func minute() -> float:
	return float(Saves.state.get("minute", DAY_START))


## Sets the clock, and says so when that passes an hour or reaches midnight.
## The clock never goes past 24:00.
func set_minute(value: float) -> void:
	var before := minute()
	var after := minf(value, DAY_END)
	Saves.state["minute"] = after
	# Every hour passed is announced, even if one frame passes two.
	for hour in range(floori(before / 60.0) + 1, floori(after / 60.0) + 1):
		hour_changed.emit(hour)
	if before < DAY_END and after >= DAY_END:
		day_ended.emit()


## The next morning: the next day at 06:00. The crops grow overnight first.
func start_day() -> void:
	_grow_crops()
	Saves.state["day"] = day() + 1
	Saves.state["minute"] = float(DAY_START)
	day_started.emit(day())


# The night: a watered crop grows a stage; one left dry two nights running
# wilts; a ready crop waits. Then every tile dries out.
func _grow_crops() -> void:
	var soil := _soil().duplicate(true)
	for key: String in soil:
		var data: Dictionary = soil[key]
		var crop_id := String(data.get("crop", ""))
		if crop_id != "" and not data.get("wilted", false) and int(data["stage"]) < crop(crop_id).days():
			if data.get("wet", false):
				data["stage"] = int(data["stage"]) + 1
				data["dry"] = 0
			else:
				data["dry"] = int(data.get("dry", 0)) + 1
				if data["dry"] >= 2:
					data["wilted"] = true
		data["wet"] = false
	Saves.state["soil"] = soil


## The week's seed: the same seed, the same week.
func run_seed() -> int:
	return int(Saves.state.get("seed", 0))


## How many of an item the farmer carries: count("seeds_bean").
func count(item: String) -> int:
	return int((Saves.state.get("items", START_ITEMS) as Dictionary).get(item, 0))


## Gives the farmer some of an item, or takes some away with a negative
## amount. An item the farmer has none of left is dropped from the list.
func add_item(item: String, amount: int) -> void:
	var items: Dictionary = (Saves.state.get("items", START_ITEMS) as Dictionary).duplicate()
	var left := count(item) + amount
	if left > 0:
		items[item] = left
	else:
		items.erase(item)
	Saves.state["items"] = items
	items_changed.emit()


## The map the farmer is on, by its scene's name: "outside".
func map() -> String:
	return str(Saves.state.get("map", "outside"))


## Records the map the farmer is on now.
func set_map(map_name: String) -> void:
	Saves.state["map"] = map_name


## True if the save says where the farmer stands; false for a new week,
## which starts at the map's start.
func has_spot() -> bool:
	return (Saves.state.get("spot", []) as Array).size() == 2


## Where the farmer stands on the map, in pixels.
func spot() -> Vector2:
	var at: Array = Saves.state.get("spot", [0, 0])
	return Vector2(float(at[0]), float(at[1]))


## The way the farmer faces: "down", "up", "right" or "left".
func facing() -> String:
	return str(Saves.state.get("facing", "down"))


## Records where the farmer stands and the way they face, so a save puts
## them back there.
func set_spot(at: Vector2, face: String) -> void:
	Saves.state["spot"] = [at.x, at.y]
	Saves.state["facing"] = face


## The time as a clock shows it: 390.0 is "06:30", 1440.0 "24:00".
func clock_text(minutes: float) -> String:
	var whole := floori(minutes + 0.001)
	return "%02d:%02d" % [floori(whole / 60.0), whole % 60]


## The field's tilled cells. The save keeps them as "x,y" keys, as JSON
## keys must be strings.
func tilled_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for key: String in _soil():
		var parts := key.split(",")
		cells.append(Vector2i(int(parts[0]), int(parts[1])))
	return cells


func is_tilled(cell: Vector2i) -> bool:
	return _soil().has(_key(cell))


## Records a field cell as tilled: dry, nothing planted.
func till(cell: Vector2i) -> void:
	_set_soil(cell, {"wet": false, "crop": "", "stage": 0, "dry": 0})


## The watered cells.
func wet_cells() -> Array[Vector2i]:
	return tilled_cells().filter(func(cell: Vector2i) -> bool: return is_wet(cell))


func is_wet(cell: Vector2i) -> bool:
	return bool(_soil_at(cell).get("wet", false))


## Waters a tilled cell.
func water(cell: Vector2i) -> void:
	var data := _soil_at(cell)
	data["wet"] = true
	_set_soil(cell, data)


## The crop planted in a cell, by id ("turnip"), or "" for none.
func crop_at(cell: Vector2i) -> String:
	return String(_soil_at(cell).get("crop", ""))


## How far the crop in a cell has grown: 0 for a seed.
func crop_stage(cell: Vector2i) -> int:
	return int(_soil_at(cell).get("stage", 0))


## True if the crop in a cell went dry too long.
func is_wilted(cell: Vector2i) -> bool:
	return bool(_soil_at(cell).get("wilted", false))


## True if the crop in a cell is ready to pick.
func is_ready(cell: Vector2i) -> bool:
	var crop_id := crop_at(cell)
	return crop_id != "" and not is_wilted(cell) and crop_stage(cell) >= crop(crop_id).days()


## Takes the crop out of a cell, picked or dug up: the soil stays tilled.
func clear_crop(cell: Vector2i) -> void:
	var data := _soil_at(cell)
	data["crop"] = ""
	data["stage"] = 0
	data["dry"] = 0
	data.erase("wilted")
	_set_soil(cell, data)


## Plants a crop, by id, in a tilled cell.
func plant(cell: Vector2i, crop_id: String) -> void:
	var data := _soil_at(cell)
	data["crop"] = crop_id
	data["stage"] = 0
	data["dry"] = 0
	_set_soil(cell, data)


## A crop's data, by id: data/crops/turnip.tres for "turnip".
func crop(crop_id: String) -> CropData:
	return load("res://data/crops/%s.tres" % crop_id) as CropData


func _soil() -> Dictionary:
	return Saves.state.get("soil", {})


# One cell's soil, a copy to change and give back to _set_soil.
func _soil_at(cell: Vector2i) -> Dictionary:
	return (_soil().get(_key(cell), {}) as Dictionary).duplicate()


# Saves.state's dictionaries are never changed in place: a copy is changed
# and put back, so a dictionary from the save (or from defaults) stays as
# it was until this line.
func _set_soil(cell: Vector2i, data: Dictionary) -> void:
	var soil := _soil().duplicate(true)
	soil[_key(cell)] = data
	Saves.state["soil"] = soil


func _key(cell: Vector2i) -> String:
	return "%d,%d" % [cell.x, cell.y]
```

Replace `scripts/farmer.gd` with this. **next_tool** and
**previous_tool** go round the tools:

```gdscript
# SPDX-License-Identifier: MIT
class_name Farmer
extends CharacterBody2D
## The farmer, seen from above. They walk in any direction and face the way
## they last walked, in one of four facings, and use a tool on the tile in
## front of them.

## Emitted when a tool's animation has played, with the tool and the point
## on the map it was used on: the middle of the tile in front.
signal tool_used(tool: String, at: Vector2)
## Emitted when the farmer takes another tool in hand.
signal tool_changed(tool: String)

## Walking speed, in pixels a second.
const SPEED := 64.0
## The tools, in the order next_tool steps through them. Seeds are tools too.
const TOOLS: Array[String] = ["hoe", "can", "seeds_turnip", "seeds_bean", "seeds_pumpkin"]
## The animation row each kind of tool plays.
const ACTIONS := {"hoe": "tilling", "can": "watering", "seeds": "seeding"}
## The Tool layer's pictures for each kind of tool: one sheet per tool, on
## the same grid as the body.
const TOOL_FRAMES := {
	"hoe": preload("res://assets/art/char_farm_6tla_till_v01.tres"),
	"can": preload("res://assets/art/char_farm_6tla_wcan_v01.tres"),
	"seeds": preload("res://assets/art/char_farm_6tla_seed_v01.tres"),
}
## Where a tool works, from the farmer's feet, for each facing: the middle of
## the tile in front of them.
const FRONT := {"down": Vector2(0, 8), "up": Vector2(0, -14), "right": Vector2(12, -3), "left": Vector2(-12, -3)}

## Which way they face: "down", "up", "right" or "left", as the animations
## are named.
var facing := "down"
## The tool in hand.
var tool := "hoe"
## True while a tool's animation plays: the farmer stands still.
var busy := false

@onready var _layers: Array[AnimatedSprite2D] = [$Doll/Body, $Doll/Smock, $Doll/Hair, $Doll/Hat, $Doll/Tool]
@onready var _camera: Camera2D = $Camera
@onready var _tool_layer: AnimatedSprite2D = $Doll/Tool


func _physics_process(_delta: float) -> void:
	if busy:
		return
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = direction * SPEED
	move_and_slide()
	if direction != Vector2.ZERO:
		facing = _facing_for(direction)
		_play("walk_" + facing)
	else:
		_play("idle_" + facing)


func _unhandled_input(event: InputEvent) -> void:
	# Not while a tool is in use, nor while the farm holds them still.
	if busy or not is_physics_processing():
		return
	if event.is_action_pressed(&"use_tool"):
		get_viewport().set_input_as_handled()
		use_tool()
	elif event.is_action_pressed(&"next_tool"):
		get_viewport().set_input_as_handled()
		set_tool(TOOLS[(TOOLS.find(tool) + 1) % TOOLS.size()])
	elif event.is_action_pressed(&"previous_tool"):
		get_viewport().set_input_as_handled()
		# posmod keeps -1 at the end of the list, where % would give -1.
		set_tool(TOOLS[posmod(TOOLS.find(tool) - 1, TOOLS.size())])


## Takes a tool in hand: the Tool layer shows it, and the tool bar is told.
func set_tool(new_tool: String) -> void:
	tool = new_tool
	var animation := _tool_layer.animation
	_tool_layer.sprite_frames = TOOL_FRAMES[kind_of(tool)]
	# A new SpriteFrames starts again from its default animation: play the
	# one the other layers are on.
	_tool_layer.play(animation)
	tool_changed.emit(tool)


## The kind of a tool: "hoe", "can" or, for any seeds, "seeds".
static func kind_of(a_tool: String) -> String:
	return "seeds" if a_tool.begins_with("seeds_") else a_tool


## Plays the tool's animation on the spot, then says the tool was used.
func use_tool() -> void:
	busy = true
	_play(ACTIONS[kind_of(tool)] + "_" + facing)
	# await stops this function here and lets the game run on; it carries
	# on when the body layer has played the row to its end: 480 ms for the
	# hoe, 1120 for the can, 600 for seeds. The rows don't loop, so they end.
	await _layers[0].animation_finished
	busy = false
	tool_used.emit(tool, front())
	_play("idle_" + facing)


## The middle of the tile in front of the farmer, on the map.
func front() -> Vector2:
	return position + (FRONT[facing] as Vector2)


## Puts the farmer somewhere at once, facing a way. The camera jumps there
## too, instead of gliding across the map from where they were.
func place(at: Vector2, face: String) -> void:
	position = at
	facing = face
	# A row still playing, such as watering when the night comes, plays out:
	# idle in its place would cut it short, and a row cut short never sends
	# animation_finished, so the farmer would stay busy for good.
	if not busy:
		_play("idle_" + facing)
	_camera.reset_smoothing()


## Keeps the camera inside a map of this size, in pixels.
func set_limits(map_size: Vector2i) -> void:
	_camera.limit_right = map_size.x
	_camera.limit_bottom = map_size.y


# The facing nearest a direction. Across wins a tie, so a diagonal faces the
# side.
func _facing_for(direction: Vector2) -> String:
	if absf(direction.x) >= absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"


# Plays one animation on every layer. Each starts it on the same frame, so the
# five pictures stay together.
func _play(animation: String) -> void:
	for layer in _layers:
		layer.play(animation)
```

Replace `scripts/farm.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The farm: the scene the game plays in. It holds the farmer and the menus,
## and shows one map at a time: the outside, or the inside of a building.
## Going through a door fades to black, swaps the map and fades back; so
## does a night's sleep, which ends in bed the next morning.

## Where the maps' scenes are: each is named after its map.
const MAP_PATH := "res://scenes/maps/%s.tscn"
## How long the screen takes to go black between maps, and to come back.
const FADE_TIME := 0.25
## How long the night takes to fall, and the morning to come.
const NIGHT_TIME := 1.0
## The first minute the bed lets the farmer sleep: 18:00.
const SLEEP_FROM := 18 * 60

## The map on show.
var map: Map

## The fade between two maps, while it runs.
var _fade: Tween

@onready var _world: Node2D = $World
@onready var _farmer: Farmer = $World/Farmer
@onready var _hud: Hud = $HUD
@onready var _black: ColorRect = $Fade/Black
@onready var _door_sound: AudioStreamPlayer = $Fade/DoorSound
@onready var _sleep_sound: AudioStreamPlayer = $Fade/SleepSound
@onready var _morning_sound: AudioStreamPlayer = $Fade/MorningSound


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	# Game is an autoload, so its signals reach any scene: here, midnight.
	Game.day_ended.connect(_on_day_ended)
	_farmer.tool_used.connect(_on_tool_used)
	_farmer.tool_changed.connect(_hud.show_tool)
	Game.running = true
	_show_map(Game.map())
	# Continue puts the farmer back where they were; a new week starts them
	# outside, at the farmhouse door.
	if Game.has_spot():
		_farmer.place(Game.spot(), Game.facing())
	else:
		_farmer.place(map.door(&"farmhouse").exit_position(), "down")
	print("Random, Timers and Cooldowns ready: slot %d, day %d, %s, %s" % [
			Saves.slot, Game.day(), Game.clock_text(Game.minute()), Game.map()])


# Leaving the farm, for the title or a test: the clock stops.
func _exit_tree() -> void:
	Game.running = false


# Puts a map in the World, under the farmer, and keeps the camera inside it.
func _show_map(map_name: String) -> void:
	map = (load(MAP_PATH % map_name) as PackedScene).instantiate() as Map
	_world.add_child(map)
	# First in the World: the World sorts its children by y, the map's
	# buildings and trees with the farmer, and the map's own ground layers
	# are drawn below them all by their z index.
	_world.move_child(map, 0)
	# Connected at run time: the map didn't exist until now.
	map.door_entered.connect(_on_door_entered)
	map.used.connect(_on_used)
	_farmer.set_limits(map.size)
	Game.set_map(map_name)


# Fades to black over a time, frees the map on show, calls arrive (which
# shows the next one), and fades back in. The farmer stands still meanwhile.
func _change_map(time: float, arrive: Callable) -> void:
	_farmer.set_physics_process(false)
	var old_map := map
	_fade = create_tween()
	_fade.tween_property(_black, ^"color:a", 1.0, time)
	_fade.tween_callback(old_map.queue_free)
	# tween_await (new in 4.7) holds the tween until the old map has left
	# the tree, so the two maps are never in the World together.
	_fade.tween_await(old_map.tree_exited).set_timeout(1.0)
	_fade.tween_callback(arrive)
	_fade.tween_property(_black, ^"color:a", 0.0, time)
	_fade.tween_callback(_farmer.set_physics_process.bind(true))


func _on_door_entered(to_map: String, to_door: StringName) -> void:
	# One change at a time: a door touched during a fade is ignored.
	if _fade != null and _fade.is_running():
		return
	_door_sound.play()
	_change_map(FADE_TIME, _arrive.bind(to_map, to_door))


# The middle of a door's fade, with the screen black: the new map, and the
# farmer just out of its door, facing away from it.
func _arrive(to_map: String, to_door: StringName) -> void:
	_show_map(to_map)
	var door := map.door(to_door)
	_farmer.place(door.exit_position(), "up" if door.exit.y < 0 else "down")


func _on_used(what: StringName) -> void:
	if what == &"Bed":
		if Game.minute() >= SLEEP_FROM:
			_sleep()
		else:
			Toast.show_message("Too early for bed: you can sleep from 18:00.")


# A tool works on the map's field, if the map has one.
func _on_tool_used(tool: String, at: Vector2) -> void:
	var field := map.field()
	if field == null:
		return
	match Farmer.kind_of(tool):
		"hoe":
			field.till(at)
		"can":
			field.water(at)
		"seeds":
			if Game.count(tool) <= 0:
				Toast.show_message("No seeds of that kind left.")
			elif field.plant(at, Game.crop(tool.trim_prefix("seeds_"))):
				Game.add_item(tool, -1)


# 24:00: the farmer falls asleep wherever they are. If a door's fade is
# running, the night waits for it.
func _on_day_ended() -> void:
	if _fade != null and _fade.is_running():
		await _fade.finished
	_sleep()


# The night: the clock stops, the screen goes slowly black, and the next day
# starts in the farmhouse, the farmer by their bed.
func _sleep() -> void:
	Game.running = false
	_sleep_sound.play()
	_change_map(NIGHT_TIME, _wake)


func _wake() -> void:
	Game.start_day()
	_show_map("farmhouse_inside")
	_farmer.place(map.spot(&"Bed"), "down")
	_morning_sound.play()
	Game.running = true


# Just before a save: where the farmer stands is where Continue will put them.
func _on_saving() -> void:
	Game.set_spot(_farmer.position, _farmer.facing)
```

And replace `scripts/hud.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The farm's heads-up display, drawn over the map: the clock, the week as
## seven boxes with the fair on the last, and the tool bar.

const ICONS := preload("res://assets/ui/hud_icons.png")
## Where each kind of day box is on the icon sheet.
const DAY_BOX := Rect2(32, 16, 16, 16)
const DAY_PAST := Rect2(48, 16, 16, 16)
const DAY_TODAY := Rect2(64, 16, 16, 16)
const DAY_FAIR := Rect2(80, 16, 16, 16)
const RINGS := preload("res://assets/ui/hud_rings.png")
const SLOT := Rect2(0, 0, 24, 24)
const SLOT_SELECTED := Rect2(24, 0, 24, 24)
const ITEMS := preload("res://assets/art/items.png")
## Each tool's icon on items.png.
const TOOL_ICONS := {"hoe": Rect2(96, 32, 16, 16), "can": Rect2(112, 32, 16, 16),
		"seeds_turnip": Rect2(64, 0, 16, 16), "seeds_bean": Rect2(80, 0, 16, 16),
		"seeds_pumpkin": Rect2(96, 0, 16, 16)}
## The clock's sun and moon.
const CLOCK_DAY := Rect2(0, 16, 16, 16)
const CLOCK_NIGHT := Rect2(16, 16, 16, 16)

@onready var _time: Label = $Clock/Row/Time
@onready var _clock_icon: AtlasTexture = ($Clock/Row/Icon as TextureRect).texture
@onready var _day: Label = $Week/Row/Day
@onready var _days: HBoxContainer = $Week/Row/Days
@onready var _tools: HBoxContainer = $Tools


func _ready() -> void:
	# One box a day, made here rather than drawn seven times in the scene.
	for i in Game.WEEK_DAYS:
		var box := TextureRect.new()
		box.texture = _icon(ICONS, DAY_BOX)
		_days.add_child(box)
	Game.day_started.connect(show_day)
	show_day(Game.day())
	for tool in Farmer.TOOLS:
		_tools.add_child(_make_slot(tool))
	Game.items_changed.connect(_show_counts)
	show_tool(Farmer.TOOLS[0])
	_show_counts()


# Every frame, the clock shows the time Game keeps, with a moon at night.
# The HUD pauses with the game, and so does the clock.
func _process(_delta: float) -> void:
	_time.text = Game.clock_text(Game.minute())
	_clock_icon.region = CLOCK_NIGHT if NightLight.is_night(Game.minute()) else CLOCK_DAY


## Shows the week with this day as today: the days gone crossed off, and the
## fair's rosette on the last until it comes.
func show_day(day: int) -> void:
	_day.text = "Day %d" % day
	for i in _days.get_child_count():
		var box_day := i + 1
		var region := DAY_BOX
		if box_day < day:
			region = DAY_PAST
		elif box_day == day:
			region = DAY_TODAY
		elif box_day == Game.WEEK_DAYS:
			region = DAY_FAIR
		((_days.get_child(i) as TextureRect).texture as AtlasTexture).region = region


## Rings the tool in hand on the tool bar.
func show_tool(tool: String) -> void:
	for slot: TextureRect in _tools.get_children():
		(slot.texture as AtlasTexture).region = SLOT_SELECTED if slot.name == tool else SLOT


# One slot of the tool bar: a ring, the tool's icon in it and, for seeds,
# how many are left. The slot is named after its tool.
func _make_slot(tool: String) -> TextureRect:
	var slot := TextureRect.new()
	slot.name = tool
	slot.texture = _icon(RINGS, SLOT)
	var icon := TextureRect.new()
	icon.texture = _icon(ITEMS, TOOL_ICONS[tool])
	icon.position = Vector2(4, 4)
	slot.add_child(icon)
	if tool.begins_with("seeds_"):
		var count := Label.new()
		count.name = "Count"
		count.position = Vector2(8, 10)
		count.size = Vector2(13, 14)
		count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		slot.add_child(count)
	return slot


func _show_counts() -> void:
	for slot in _tools.get_children():
		var count := slot.get_node_or_null("Count") as Label
		if count != null:
			count.text = str(Game.count(slot.name))


# A picture cut from a sheet: an AtlasTexture of its region.
func _icon(sheet: Texture2D, region: Rect2) -> AtlasTexture:
	var icon := AtlasTexture.new()
	icon.atlas = sheet
	icon.region = region
	return icon
```

**Why it works:** a Resource is data saved as a file, loaded once and
shared by everything that loads the same path. The field and the game ask
a `CropData` how many nights a crop takes and which picture to draw, so a
new crop is a new `.tres` file and no new code. Each morning `Game` grows
every wet crop by one stage and dries the soil; a crop left two nights
dry wilts, and tilling its cell again digs it up. The farmer's tool layer
swaps its SpriteFrames when the tool changes, so the same `tilling`,
`watering` and `seeding` rows show the hoe, the can or the seed bag.

**Screenshot:** ![The FileSystem dock with data/crops/turnip.tres selected: its Id, Seeds, Row, Stages (open, 0, 1, 4) and Wilted are boxed in the Inspector](../../docs/img/09/step-14.png)

![field.tscn: Soil, Crops, WaterSound and PlantSound boxed in the Scene dock](../../docs/img/09/step-14-field.png)

![hud.tscn with the Tools bar at the bottom centre boxed, and its Separation in the Inspector](../../docs/img/09/step-14-hud.png)

**Checkpoint:** press **F5** and start a new week.

1. The tool bar at the bottom shows the hoe, the can and three seed bags
   with their counts, the hoe picked out. Press **R** and **Q** (or the
   shoulder buttons): the pick moves, and the farmer holds that tool.
2. Till a cell, pick the turnip seeds and press **J**: a seedling, and
   the turnip count goes down by one. Pick the can and press **J** on it:
   the soil darkens.
3. Go to bed. In the morning the turnip is bigger and the soil is dry.
   Water it and sleep again: it sparkles, ready. Leave another crop dry
   for two nights: it wilts.

![The farmer watering by two rows of tilled soil: three cells are wet and dark, with a turnip, a bean and a pumpkin seedling planted; the can is picked out in the tool bar](../../docs/img/09/step-14-game.png)

**If it goes wrong:** *`Game.crop()` fails with "Cannot open file".* A
crop file is missing or misnamed: they must be `data/crops/turnip.tres`,
`bean.tres` and `pumpkin.tres`, named after each crop's **Id**.

**Solution:** [solutions/step-14/](solutions/step-14/)

### Step 15: Harvest through an event bus

**Goal:** pick ripe crops with **interact**, and tell the game and the HUD
about it through a second autoload that only carries signals.

**Nodes and settings:**

1. Make a script on its own at `res://scripts/events.gd` and paste its
   code from below.
2. In **Project Settings > Globals > Autoload**, click
   **Select Script/Scene**, pick it and click **Open**: it joins the
   bottom of the list as `Events`. Click its up arrow once, so it sits
   above `Game` and the list reads in the order the game uses them.
   Here the order is only tidiness: Godot makes every autoload
   before the first one's `_ready()` runs, so `Game` can connect to
   `Events` from either place. It matters when one autoload's `_ready()`
   needs another's to have run first.
3. Open `places/field.tscn` and add an **AudioStreamPlayer2D**
   `HarvestSound`: `sfx_harvest.wav`, Bus `SFX`.
4. Open `hud.tscn` and add a **PanelContainer** `Bag` at (4, 30), Size
   (36, 24), Theme `ui_kit.tres`, Mouse Filter Ignore, with an
   **HBoxContainer** `Row` (Separation 2). It lists what the farmer has
   picked.

**Code:** replace `scripts/events.gd` with this:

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

## The farmer gained an item, from anywhere: a harvest, an egg, a find.
@warning_ignore("unused_signal")
signal item_gained(item: String, amount: int)
```

Replace `scripts/field.gd` with this. `harvest()` is new:

```gdscript
# SPDX-License-Identifier: MIT
class_name Field
extends Node2D
## The field: earth that the hoe tills into soil, the can waters and seeds
## are planted in. The Earth layer says which tiles can be tilled (the
## "tillable" custom data); the Soil layer above it draws the tilled ones,
## joined up by the terrain; the crops stand on top. What is where lives in
## Game's save; the field only draws it.

## The tilled soil's terrain in the TileSet's terrain set 0.
const TILLED := 2
## A watered tile is four columns right of its dry twin on the sheet.
const WET := Vector2i(4, 0)
const CROPS_TEXTURE := preload("res://assets/art/crops.png")
const EFFECTS := preload("res://assets/art/farm_effects.tres")

@onready var _earth: TileMapLayer = $Earth
@onready var _soil: TileMapLayer = $Soil
@onready var _crops: Node2D = $Crops
@onready var _till_sound: AudioStreamPlayer2D = $TillSound
@onready var _water_sound: AudioStreamPlayer2D = $WaterSound
@onready var _plant_sound: AudioStreamPlayer2D = $PlantSound
@onready var _harvest_sound: AudioStreamPlayer2D = $HarvestSound


func _ready() -> void:
	redraw()


## The field's cell under a point on the map.
func cell_at(point: Vector2) -> Vector2i:
	return _earth.local_to_map(_earth.to_local(point))


## Tills the tile under a point on the map if the earth there can be tilled
## and isn't yet, or digs up a wilted crop. True if it did.
func till(point: Vector2) -> bool:
	var cell := cell_at(point)
	if Game.is_wilted(cell):
		Game.clear_crop(cell)
		redraw()
		_till_sound.play()
		return true
	var data := _earth.get_cell_tile_data(cell)
	# No tile there (off the field) gives null.
	if data == null or not data.get_custom_data("tillable") or Game.is_tilled(cell):
		return false
	Game.till(cell)
	redraw()
	_till_sound.play()
	return true


## Waters the tilled tile under a point. True if it was dry.
func water(point: Vector2) -> bool:
	var cell := cell_at(point)
	if not Game.is_tilled(cell) or Game.is_wet(cell):
		return false
	Game.water(cell)
	redraw()
	_water_sound.play()
	return true


## Plants a crop in the tilled tile under a point, if nothing grows there.
## True if it did.
func plant(point: Vector2, crop: CropData) -> bool:
	var cell := cell_at(point)
	if not Game.is_tilled(cell) or Game.crop_at(cell) != "":
		return false
	Game.plant(cell, crop.id)
	redraw()
	_plant_sound.play()
	return true


## Picks the ready crop under a point: the item goes out on the bus, and
## the soil stays tilled for the next seed. True if there was one.
func harvest(point: Vector2) -> bool:
	var cell := cell_at(point)
	if not Game.is_ready(cell):
		return false
	var crop_id := Game.crop_at(cell)
	Game.clear_crop(cell)
	redraw()
	_harvest_sound.play()
	# The field doesn't know who keeps items, or who shows them: it says
	# what happened, and they listen.
	Events.item_gained.emit(crop_id, 1)
	return true


## Draws the soil and the crops as the save has them.
func redraw() -> void:
	# The terrain knows only dry soil: the watered tiles aren't in it. So
	# the soil is drawn dry and joined up first, then each watered tile is
	# swapped for its wet twin.
	_soil.clear()
	_soil.set_cells_terrain_connect(Game.tilled_cells(), 0, TILLED)
	for cell in Game.wet_cells():
		_soil.set_cell(cell, 0, _soil.get_cell_atlas_coords(cell) + WET)
	for old in _crops.get_children():
		old.queue_free()
	for cell in Game.tilled_cells():
		if Game.crop_at(cell) != "":
			_crops.add_child(_crop_sprite(cell))


# A crop's picture, its foot at the bottom of its cell, so the farmer goes
# behind it from above and in front of it from below. A ready crop sparkles.
func _crop_sprite(cell: Vector2i) -> Sprite2D:
	var crop := Game.crop(Game.crop_at(cell))
	var sprite := Sprite2D.new()
	sprite.texture = CROPS_TEXTURE
	sprite.region_enabled = true
	if Game.is_wilted(cell):
		sprite.region_rect = Rect2(crop.wilted * 16, crop.row * 32, 16, 32)
	else:
		sprite.region_rect = crop.region(Game.crop_stage(cell))
	sprite.position = _soil.map_to_local(cell) + Vector2(0, 6)
	sprite.offset = Vector2(0, -14)
	if Game.is_ready(cell):
		var sparkle := AnimatedSprite2D.new()
		sparkle.name = "Sparkle"
		sparkle.sprite_frames = EFFECTS
		sparkle.offset = Vector2(0, -16)
		sparkle.play(&"sparkle")
		sprite.add_child(sparkle)
	return sprite
```

Replace `scripts/game.gd` with this. It adds what `Events` says was
gained, and tells the HUD:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the day and the time of
## day, the week's seed, what the farmer carries, and where they stand. An
## autoload, reached as Game.

## Emitted when the clock passes the hour: 7 at 07:00.
signal hour_changed(hour: int)
## Emitted when the clock reaches 24:00. It stands there until start_day().
signal day_ended
## Emitted when a new day starts at 06:00, with its number.
signal day_started(day: int)
## Emitted when what the farmer carries changes.
signal items_changed

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The minute of the day a day starts at: 06:00.
const DAY_START := 6 * 60
## What the farmer carries at the start of a week: seeds for the field.
const START_ITEMS := {"seeds_turnip": 6, "seeds_bean": 4, "seeds_pumpkin": 2}
## Game minutes that pass in one real second: an hour every 15 seconds.
const MINUTES_PER_SECOND := 4.0
## Midnight, the end of a day: the clock stops there until the next day.
const DAY_END := 24 * 60
## The days in a week. The fair is on the last.
const WEEK_DAYS := 7

## True while a week is being played: the Farm sets it. On the title screen
## the clock stands still.
var running := false


func _ready() -> void:
	# Whoever gains an item says so on the bus; Game is the one that keeps
	# it. Events is an autoload too, so it exists by now, wherever it is in
	# the autoload list.
	Events.item_gained.connect(add_item)
	Saves.version = SAVE_VERSION
	# A new week: day 1 at 06:00, no seed yet, the first seeds in the bag,
	# outside by the farmhouse door ("spot" empty means the map's start).
	Saves.defaults = {"day": 1, "minute": DAY_START, "seed": 0, "items": START_ITEMS,
			"map": "outside", "spot": [], "facing": "down", "soil": {}}


# The clock moves on by the real time since the last frame, whatever the
# frame rate. Game is an autoload, so pausing the tree stops it too.
func _process(delta: float) -> void:
	if running and minute() < DAY_END:
		set_minute(minute() + delta * MINUTES_PER_SECOND)


## The day of the week, 1 to 7.
func day() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("day", 1))


## The time of day in minutes since midnight: 390.0 is 06:30.
func minute() -> float:
	return float(Saves.state.get("minute", DAY_START))


## Sets the clock, and says so when that passes an hour or reaches midnight.
## The clock never goes past 24:00.
func set_minute(value: float) -> void:
	var before := minute()
	var after := minf(value, DAY_END)
	Saves.state["minute"] = after
	# Every hour passed is announced, even if one frame passes two.
	for hour in range(floori(before / 60.0) + 1, floori(after / 60.0) + 1):
		hour_changed.emit(hour)
	if before < DAY_END and after >= DAY_END:
		day_ended.emit()


## The next morning: the next day at 06:00. The crops grow overnight first.
func start_day() -> void:
	_grow_crops()
	Saves.state["day"] = day() + 1
	Saves.state["minute"] = float(DAY_START)
	day_started.emit(day())


# The night: a watered crop grows a stage; one left dry two nights running
# wilts; a ready crop waits. Then every tile dries out.
func _grow_crops() -> void:
	var soil := _soil().duplicate(true)
	for key: String in soil:
		var data: Dictionary = soil[key]
		var crop_id := String(data.get("crop", ""))
		if crop_id != "" and not data.get("wilted", false) and int(data["stage"]) < crop(crop_id).days():
			if data.get("wet", false):
				data["stage"] = int(data["stage"]) + 1
				data["dry"] = 0
			else:
				data["dry"] = int(data.get("dry", 0)) + 1
				if data["dry"] >= 2:
					data["wilted"] = true
		data["wet"] = false
	Saves.state["soil"] = soil


## The week's seed: the same seed, the same week.
func run_seed() -> int:
	return int(Saves.state.get("seed", 0))


## How many of an item the farmer carries: count("seeds_bean").
func count(item: String) -> int:
	return int((Saves.state.get("items", START_ITEMS) as Dictionary).get(item, 0))


## Gives the farmer some of an item, or takes some away with a negative
## amount. An item the farmer has none of left is dropped from the list.
func add_item(item: String, amount: int) -> void:
	var items: Dictionary = (Saves.state.get("items", START_ITEMS) as Dictionary).duplicate()
	var left := count(item) + amount
	if left > 0:
		items[item] = left
	else:
		items.erase(item)
	Saves.state["items"] = items
	items_changed.emit()


## The map the farmer is on, by its scene's name: "outside".
func map() -> String:
	return str(Saves.state.get("map", "outside"))


## Records the map the farmer is on now.
func set_map(map_name: String) -> void:
	Saves.state["map"] = map_name


## True if the save says where the farmer stands; false for a new week,
## which starts at the map's start.
func has_spot() -> bool:
	return (Saves.state.get("spot", []) as Array).size() == 2


## Where the farmer stands on the map, in pixels.
func spot() -> Vector2:
	var at: Array = Saves.state.get("spot", [0, 0])
	return Vector2(float(at[0]), float(at[1]))


## The way the farmer faces: "down", "up", "right" or "left".
func facing() -> String:
	return str(Saves.state.get("facing", "down"))


## Records where the farmer stands and the way they face, so a save puts
## them back there.
func set_spot(at: Vector2, face: String) -> void:
	Saves.state["spot"] = [at.x, at.y]
	Saves.state["facing"] = face


## The time as a clock shows it: 390.0 is "06:30", 1440.0 "24:00".
func clock_text(minutes: float) -> String:
	var whole := floori(minutes + 0.001)
	return "%02d:%02d" % [floori(whole / 60.0), whole % 60]


## The field's tilled cells. The save keeps them as "x,y" keys, as JSON
## keys must be strings.
func tilled_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for key: String in _soil():
		var parts := key.split(",")
		cells.append(Vector2i(int(parts[0]), int(parts[1])))
	return cells


func is_tilled(cell: Vector2i) -> bool:
	return _soil().has(_key(cell))


## Records a field cell as tilled: dry, nothing planted.
func till(cell: Vector2i) -> void:
	_set_soil(cell, {"wet": false, "crop": "", "stage": 0, "dry": 0})


## The watered cells.
func wet_cells() -> Array[Vector2i]:
	return tilled_cells().filter(func(cell: Vector2i) -> bool: return is_wet(cell))


func is_wet(cell: Vector2i) -> bool:
	return bool(_soil_at(cell).get("wet", false))


## Waters a tilled cell.
func water(cell: Vector2i) -> void:
	var data := _soil_at(cell)
	data["wet"] = true
	_set_soil(cell, data)


## The crop planted in a cell, by id ("turnip"), or "" for none.
func crop_at(cell: Vector2i) -> String:
	return String(_soil_at(cell).get("crop", ""))


## How far the crop in a cell has grown: 0 for a seed.
func crop_stage(cell: Vector2i) -> int:
	return int(_soil_at(cell).get("stage", 0))


## True if the crop in a cell went dry too long.
func is_wilted(cell: Vector2i) -> bool:
	return bool(_soil_at(cell).get("wilted", false))


## True if the crop in a cell is ready to pick.
func is_ready(cell: Vector2i) -> bool:
	var crop_id := crop_at(cell)
	return crop_id != "" and not is_wilted(cell) and crop_stage(cell) >= crop(crop_id).days()


## Takes the crop out of a cell, picked or dug up: the soil stays tilled.
func clear_crop(cell: Vector2i) -> void:
	var data := _soil_at(cell)
	data["crop"] = ""
	data["stage"] = 0
	data["dry"] = 0
	data.erase("wilted")
	_set_soil(cell, data)


## Plants a crop, by id, in a tilled cell.
func plant(cell: Vector2i, crop_id: String) -> void:
	var data := _soil_at(cell)
	data["crop"] = crop_id
	data["stage"] = 0
	data["dry"] = 0
	_set_soil(cell, data)


## A crop's data, by id: data/crops/turnip.tres for "turnip".
func crop(crop_id: String) -> CropData:
	return load("res://data/crops/%s.tres" % crop_id) as CropData


func _soil() -> Dictionary:
	return Saves.state.get("soil", {})


# One cell's soil, a copy to change and give back to _set_soil.
func _soil_at(cell: Vector2i) -> Dictionary:
	return (_soil().get(_key(cell), {}) as Dictionary).duplicate()


# Saves.state's dictionaries are never changed in place: a copy is changed
# and put back, so a dictionary from the save (or from defaults) stays as
# it was until this line.
func _set_soil(cell: Vector2i, data: Dictionary) -> void:
	var soil := _soil().duplicate(true)
	soil[_key(cell)] = data
	Saves.state["soil"] = soil


func _key(cell: Vector2i) -> String:
	return "%d,%d" % [cell.x, cell.y]
```

Replace `scripts/farmer.gd` with this. **interact** now says where:

```gdscript
# SPDX-License-Identifier: MIT
class_name Farmer
extends CharacterBody2D
## The farmer, seen from above. They walk in any direction and face the way
## they last walked, in one of four facings, and use a tool on the tile in
## front of them.

## Emitted when a tool's animation has played, with the tool and the point
## on the map it was used on: the middle of the tile in front.
signal tool_used(tool: String, at: Vector2)
## Emitted when the farmer takes another tool in hand.
signal tool_changed(tool: String)
## Emitted when interact is pressed, with the point in front of the farmer.
## It isn't marked handled: a Reach the farmer stands in gets it too.
signal interacted(at: Vector2)

## Walking speed, in pixels a second.
const SPEED := 64.0
## The tools, in the order next_tool steps through them. Seeds are tools too.
const TOOLS: Array[String] = ["hoe", "can", "seeds_turnip", "seeds_bean", "seeds_pumpkin"]
## The animation row each kind of tool plays.
const ACTIONS := {"hoe": "tilling", "can": "watering", "seeds": "seeding"}
## The Tool layer's pictures for each kind of tool: one sheet per tool, on
## the same grid as the body.
const TOOL_FRAMES := {
	"hoe": preload("res://assets/art/char_farm_6tla_till_v01.tres"),
	"can": preload("res://assets/art/char_farm_6tla_wcan_v01.tres"),
	"seeds": preload("res://assets/art/char_farm_6tla_seed_v01.tres"),
}
## Where a tool works, from the farmer's feet, for each facing: the middle of
## the tile in front of them.
const FRONT := {"down": Vector2(0, 8), "up": Vector2(0, -14), "right": Vector2(12, -3), "left": Vector2(-12, -3)}

## Which way they face: "down", "up", "right" or "left", as the animations
## are named.
var facing := "down"
## The tool in hand.
var tool := "hoe"
## True while a tool's animation plays: the farmer stands still.
var busy := false

@onready var _layers: Array[AnimatedSprite2D] = [$Doll/Body, $Doll/Smock, $Doll/Hair, $Doll/Hat, $Doll/Tool]
@onready var _camera: Camera2D = $Camera
@onready var _tool_layer: AnimatedSprite2D = $Doll/Tool


func _physics_process(_delta: float) -> void:
	if busy:
		return
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = direction * SPEED
	move_and_slide()
	if direction != Vector2.ZERO:
		facing = _facing_for(direction)
		_play("walk_" + facing)
	else:
		_play("idle_" + facing)


func _unhandled_input(event: InputEvent) -> void:
	# Not while a tool is in use, nor while the farm holds them still.
	if busy or not is_physics_processing():
		return
	if event.is_action_pressed(&"use_tool"):
		get_viewport().set_input_as_handled()
		use_tool()
	elif event.is_action_pressed(&"interact"):
		interacted.emit(front())
	elif event.is_action_pressed(&"next_tool"):
		get_viewport().set_input_as_handled()
		set_tool(TOOLS[(TOOLS.find(tool) + 1) % TOOLS.size()])
	elif event.is_action_pressed(&"previous_tool"):
		get_viewport().set_input_as_handled()
		# posmod keeps -1 at the end of the list, where % would give -1.
		set_tool(TOOLS[posmod(TOOLS.find(tool) - 1, TOOLS.size())])


## Takes a tool in hand: the Tool layer shows it, and the tool bar is told.
func set_tool(new_tool: String) -> void:
	tool = new_tool
	var animation := _tool_layer.animation
	_tool_layer.sprite_frames = TOOL_FRAMES[kind_of(tool)]
	# A new SpriteFrames starts again from its default animation: play the
	# one the other layers are on.
	_tool_layer.play(animation)
	tool_changed.emit(tool)


## The kind of a tool: "hoe", "can" or, for any seeds, "seeds".
static func kind_of(a_tool: String) -> String:
	return "seeds" if a_tool.begins_with("seeds_") else a_tool


## Plays the tool's animation on the spot, then says the tool was used.
func use_tool() -> void:
	busy = true
	_play(ACTIONS[kind_of(tool)] + "_" + facing)
	# await stops this function here and lets the game run on; it carries
	# on when the body layer has played the row to its end: 480 ms for the
	# hoe, 1120 for the can, 600 for seeds. The rows don't loop, so they end.
	await _layers[0].animation_finished
	busy = false
	tool_used.emit(tool, front())
	_play("idle_" + facing)


## Bends to pick something up, standing still until the row has played.
func pick_up() -> void:
	busy = true
	_play("pickup_" + facing)
	await _layers[0].animation_finished
	busy = false
	_play("idle_" + facing)


## The middle of the tile in front of the farmer, on the map.
func front() -> Vector2:
	return position + (FRONT[facing] as Vector2)


## Puts the farmer somewhere at once, facing a way. The camera jumps there
## too, instead of gliding across the map from where they were.
func place(at: Vector2, face: String) -> void:
	position = at
	facing = face
	# A row still playing, such as watering when the night comes, plays out:
	# idle in its place would cut it short, and a row cut short never sends
	# animation_finished, so the farmer would stay busy for good.
	if not busy:
		_play("idle_" + facing)
	_camera.reset_smoothing()


## Keeps the camera inside a map of this size, in pixels.
func set_limits(map_size: Vector2i) -> void:
	_camera.limit_right = map_size.x
	_camera.limit_bottom = map_size.y


# The facing nearest a direction. Across wins a tie, so a diagonal faces the
# side.
func _facing_for(direction: Vector2) -> String:
	if absf(direction.x) >= absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"


# Plays one animation on every layer. Each starts it on the same frame, so the
# five pictures stay together.
func _play(animation: String) -> void:
	for layer in _layers:
		layer.play(animation)
```

Replace `scripts/farm.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The farm: the scene the game plays in. It holds the farmer and the menus,
## and shows one map at a time: the outside, or the inside of a building.
## Going through a door fades to black, swaps the map and fades back; so
## does a night's sleep, which ends in bed the next morning.

## Where the maps' scenes are: each is named after its map.
const MAP_PATH := "res://scenes/maps/%s.tscn"
## How long the screen takes to go black between maps, and to come back.
const FADE_TIME := 0.25
## How long the night takes to fall, and the morning to come.
const NIGHT_TIME := 1.0
## The first minute the bed lets the farmer sleep: 18:00.
const SLEEP_FROM := 18 * 60

## The map on show.
var map: Map

## The fade between two maps, while it runs.
var _fade: Tween

@onready var _world: Node2D = $World
@onready var _farmer: Farmer = $World/Farmer
@onready var _hud: Hud = $HUD
@onready var _black: ColorRect = $Fade/Black
@onready var _door_sound: AudioStreamPlayer = $Fade/DoorSound
@onready var _sleep_sound: AudioStreamPlayer = $Fade/SleepSound
@onready var _morning_sound: AudioStreamPlayer = $Fade/MorningSound


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	# Game is an autoload, so its signals reach any scene: here, midnight.
	Game.day_ended.connect(_on_day_ended)
	_farmer.tool_used.connect(_on_tool_used)
	_farmer.tool_changed.connect(_hud.show_tool)
	_farmer.interacted.connect(_on_interacted)
	Game.running = true
	_show_map(Game.map())
	# Continue puts the farmer back where they were; a new week starts them
	# outside, at the farmhouse door.
	if Game.has_spot():
		_farmer.place(Game.spot(), Game.facing())
	else:
		_farmer.place(map.door(&"farmhouse").exit_position(), "down")
	print("Random, Timers and Cooldowns ready: slot %d, day %d, %s, %s" % [
			Saves.slot, Game.day(), Game.clock_text(Game.minute()), Game.map()])


# Leaving the farm, for the title or a test: the clock stops.
func _exit_tree() -> void:
	Game.running = false


# Puts a map in the World, under the farmer, and keeps the camera inside it.
func _show_map(map_name: String) -> void:
	map = (load(MAP_PATH % map_name) as PackedScene).instantiate() as Map
	_world.add_child(map)
	# First in the World: the World sorts its children by y, the map's
	# buildings and trees with the farmer, and the map's own ground layers
	# are drawn below them all by their z index.
	_world.move_child(map, 0)
	# Connected at run time: the map didn't exist until now.
	map.door_entered.connect(_on_door_entered)
	map.used.connect(_on_used)
	_farmer.set_limits(map.size)
	Game.set_map(map_name)


# Fades to black over a time, frees the map on show, calls arrive (which
# shows the next one), and fades back in. The farmer stands still meanwhile.
func _change_map(time: float, arrive: Callable) -> void:
	_farmer.set_physics_process(false)
	var old_map := map
	_fade = create_tween()
	_fade.tween_property(_black, ^"color:a", 1.0, time)
	_fade.tween_callback(old_map.queue_free)
	# tween_await (new in 4.7) holds the tween until the old map has left
	# the tree, so the two maps are never in the World together.
	_fade.tween_await(old_map.tree_exited).set_timeout(1.0)
	_fade.tween_callback(arrive)
	_fade.tween_property(_black, ^"color:a", 0.0, time)
	_fade.tween_callback(_farmer.set_physics_process.bind(true))


func _on_door_entered(to_map: String, to_door: StringName) -> void:
	# One change at a time: a door touched during a fade is ignored.
	if _fade != null and _fade.is_running():
		return
	_door_sound.play()
	_change_map(FADE_TIME, _arrive.bind(to_map, to_door))


# The middle of a door's fade, with the screen black: the new map, and the
# farmer just out of its door, facing away from it.
func _arrive(to_map: String, to_door: StringName) -> void:
	_show_map(to_map)
	var door := map.door(to_door)
	_farmer.place(door.exit_position(), "up" if door.exit.y < 0 else "down")


func _on_used(what: StringName) -> void:
	if what == &"Bed":
		if Game.minute() >= SLEEP_FROM:
			_sleep()
		else:
			Toast.show_message("Too early for bed: you can sleep from 18:00.")


# A tool works on the map's field, if the map has one.
func _on_tool_used(tool: String, at: Vector2) -> void:
	var field := map.field()
	if field == null:
		return
	match Farmer.kind_of(tool):
		"hoe":
			field.till(at)
		"can":
			field.water(at)
		"seeds":
			if Game.count(tool) <= 0:
				Toast.show_message("No seeds of that kind left.")
			elif field.plant(at, Game.crop(tool.trim_prefix("seeds_"))):
				Game.add_item(tool, -1)


# Interact in front of a ready crop picks it.
func _on_interacted(at: Vector2) -> void:
	var field := map.field()
	if field != null and field.harvest(at):
		_farmer.pick_up()


# 24:00: the farmer falls asleep wherever they are. If a door's fade is
# running, the night waits for it.
func _on_day_ended() -> void:
	if _fade != null and _fade.is_running():
		await _fade.finished
	_sleep()


# The night: the clock stops, the screen goes slowly black, and the next day
# starts in the farmhouse, the farmer by their bed.
func _sleep() -> void:
	Game.running = false
	_sleep_sound.play()
	_change_map(NIGHT_TIME, _wake)


func _wake() -> void:
	Game.start_day()
	_show_map("farmhouse_inside")
	_farmer.place(map.spot(&"Bed"), "down")
	_morning_sound.play()
	Game.running = true


# Just before a save: where the farmer stands is where Continue will put them.
func _on_saving() -> void:
	Game.set_spot(_farmer.position, _farmer.facing)
```

And replace `scripts/hud.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The farm's heads-up display, drawn over the map: the clock, the week as
## seven boxes with the fair on the last, the tool bar, and the bag with
## what the farmer has gathered.

const ICONS := preload("res://assets/ui/hud_icons.png")
## Where each kind of day box is on the icon sheet.
const DAY_BOX := Rect2(32, 16, 16, 16)
const DAY_PAST := Rect2(48, 16, 16, 16)
const DAY_TODAY := Rect2(64, 16, 16, 16)
const DAY_FAIR := Rect2(80, 16, 16, 16)
const RINGS := preload("res://assets/ui/hud_rings.png")
const SLOT := Rect2(0, 0, 24, 24)
const SLOT_SELECTED := Rect2(24, 0, 24, 24)
const ITEMS := preload("res://assets/art/items.png")
## Each tool's icon on items.png.
const TOOL_ICONS := {"hoe": Rect2(96, 32, 16, 16), "can": Rect2(112, 32, 16, 16),
		"seeds_turnip": Rect2(64, 0, 16, 16), "seeds_bean": Rect2(80, 0, 16, 16),
		"seeds_pumpkin": Rect2(96, 0, 16, 16)}
## What the bag shows, and each item's icon on items.png.
const PRODUCE_ICONS := {"turnip": Rect2(0, 0, 16, 16), "bean": Rect2(16, 0, 16, 16),
		"pumpkin": Rect2(32, 0, 16, 16), "egg": Rect2(48, 0, 16, 16)}
## The clock's sun and moon.
const CLOCK_DAY := Rect2(0, 16, 16, 16)
const CLOCK_NIGHT := Rect2(16, 16, 16, 16)

@onready var _time: Label = $Clock/Row/Time
@onready var _clock_icon: AtlasTexture = ($Clock/Row/Icon as TextureRect).texture
@onready var _day: Label = $Week/Row/Day
@onready var _days: HBoxContainer = $Week/Row/Days
@onready var _tools: HBoxContainer = $Tools
@onready var _bag: PanelContainer = $Bag
@onready var _bag_row: HBoxContainer = $Bag/Row


func _ready() -> void:
	# One box a day, made here rather than drawn seven times in the scene.
	for i in Game.WEEK_DAYS:
		var box := TextureRect.new()
		box.texture = _icon(ICONS, DAY_BOX)
		_days.add_child(box)
	Game.day_started.connect(show_day)
	show_day(Game.day())
	for tool in Farmer.TOOLS:
		_tools.add_child(_make_slot(tool))
	Game.items_changed.connect(_show_counts)
	show_tool(Farmer.TOOLS[0])
	_show_counts()


# Every frame, the clock shows the time Game keeps, with a moon at night.
# The HUD pauses with the game, and so does the clock.
func _process(_delta: float) -> void:
	_time.text = Game.clock_text(Game.minute())
	_clock_icon.region = CLOCK_NIGHT if NightLight.is_night(Game.minute()) else CLOCK_DAY


## Shows the week with this day as today: the days gone crossed off, and the
## fair's rosette on the last until it comes.
func show_day(day: int) -> void:
	_day.text = "Day %d" % day
	for i in _days.get_child_count():
		var box_day := i + 1
		var region := DAY_BOX
		if box_day < day:
			region = DAY_PAST
		elif box_day == day:
			region = DAY_TODAY
		elif box_day == Game.WEEK_DAYS:
			region = DAY_FAIR
		((_days.get_child(i) as TextureRect).texture as AtlasTexture).region = region


## Rings the tool in hand on the tool bar.
func show_tool(tool: String) -> void:
	for slot: TextureRect in _tools.get_children():
		(slot.texture as AtlasTexture).region = SLOT_SELECTED if slot.name == tool else SLOT


# One slot of the tool bar: a ring, the tool's icon in it and, for seeds,
# how many are left. The slot is named after its tool.
func _make_slot(tool: String) -> TextureRect:
	var slot := TextureRect.new()
	slot.name = tool
	slot.texture = _icon(RINGS, SLOT)
	var icon := TextureRect.new()
	icon.texture = _icon(ITEMS, TOOL_ICONS[tool])
	icon.position = Vector2(4, 4)
	slot.add_child(icon)
	if tool.begins_with("seeds_"):
		var count := Label.new()
		count.name = "Count"
		count.position = Vector2(8, 10)
		count.size = Vector2(13, 14)
		count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		slot.add_child(count)
	return slot


# Called whenever what the farmer carries changes: the seed counts on the
# tool bar, and the bag, which lists each gathered item the farmer has.
func _show_counts() -> void:
	for slot in _tools.get_children():
		var count := slot.get_node_or_null("Count") as Label
		if count != null:
			count.text = str(Game.count(slot.name))
	for old in _bag_row.get_children():
		old.free()
	for item: String in PRODUCE_ICONS:
		if Game.count(item) > 0:
			var icon := TextureRect.new()
			icon.name = item
			icon.texture = _icon(ITEMS, PRODUCE_ICONS[item])
			_bag_row.add_child(icon)
			var count := Label.new()
			count.name = item + "_count"
			count.text = str(Game.count(item))
			_bag_row.add_child(count)
	# An empty bag isn't shown.
	_bag.visible = _bag_row.get_child_count() > 0


# A picture cut from a sheet: an AtlasTexture of its region.
func _icon(sheet: Texture2D, region: Rect2) -> AtlasTexture:
	var icon := AtlasTexture.new()
	icon.atlas = sheet
	icon.region = region
	return icon
```

**Why it works:** the field knows a turnip was picked but shouldn't need
to know who keeps the farmer's things; `Game` keeps them but shouldn't
need to know about fields. `Events.item_gained` sits between them: the
field emits it, and anything that cares connects to it. Step 16's eggs use
the same signal, and nothing else has to change. Game 07 used an event bus
the same way; this one has a single signal for now.

**Screenshot:** ![Project Settings, Globals > Autoload: Events above Game, both rows boxed](../../docs/img/09/step-15.png)

![hud.tscn with the Bag panel below the clock boxed, and its Row](../../docs/img/09/step-15-hud.png)

**Checkpoint:** press **F5** and start a new week. Plant and water a turnip
two days running. On the third morning it sparkles: stand in front of it
and press **E**. It comes up with a pop, and a turnip shows in the bag
under the clock, counted. Pressing **E** at a crop that isn't ready does
nothing.

![The farmer by the field in the morning: two ripe turnips sparkle, a bean and a pumpkin grow beside them, and the bag under the clock shows 2 turnips](../../docs/img/09/step-15-game.png)

**If it goes wrong:** *An error in `game.gd` says `Identifier "Events"
not declared in the current scope`.* `Events` isn't in the autoload list,
or its name there isn't exactly `Events`.

**Solution:** [solutions/step-15/](solutions/step-15/)

### Step 16: Hens on a Timer

**Goal:** give the hen house three hens that wander, peck and sit on random
timers, cluck when the farmer greets them, and lay eggs overnight.

**Nodes and settings:**

1. **The hen.** New scene: **2D Scene**, root `Hen`, saved as
   `res://scenes/hen.tscn` with a script at `res://scripts/hen.gd`:
   - `Shadow`, a **Sprite2D**: `farm_shadows.png`, Hframes 6, Frame 1,
     Position (0, −1), Modulate alpha 0.4, Z Index −1.
   - `Sprite`, an **AnimatedSprite2D**: `assets/art/hen.tres`, Animation
     and **Autoplay** `idle_down`, Offset (0, −13).
   - `Bubble`, an **AnimatedSprite2D**: `assets/art/farm_effects.tres`,
     Animation `cluck`, Offset (1, −14), hidden (click its eye).
   - `Timer`, a **Timer**: **One Shot** on, **Autostart** off. In the Node
     dock, connect its **timeout** to `Hen`: `_on_timer_timeout`.
   - `CluckSound`, an **AudioStreamPlayer2D**: `sfx_cluck.wav`, Bus `SFX`.
   - `Reach`, an **Area2D** with `reach.gd`, Layer none, Mask layer 2,
     and a **CollisionShape2D** `Shape` at (0, −4): a CircleShape2D of
     radius 12. Connect its **used** signal to `Hen`: `_on_reach_used`.
2. **The egg.** New scene: **2D Scene**, root `Egg`, saved as
   `res://scenes/egg.tscn` with a script at `res://scripts/egg.gd`:
   - `Sprite`, a **Sprite2D**: `assets/art/items.png`, Region (48, 0, 16,
     16), the egg, Offset (0, −6).
   - `Sound`, an **AudioStreamPlayer2D**: `sfx_egg.wav`, Bus `SFX`.
   - `Reach`, an **Area2D** with `reach.gd`, Layer none, Mask layer 2,
     and a **CollisionShape2D** `Shape` at (0, −3): a CircleShape2D of
     radius 10. Connect **used** to `Egg`: `_on_reach_used`.
3. **The hen house.** Open `places/hen_house.tscn` and attach a script at
   `res://scripts/hen_house.gd`. Add a **Node2D** `Hens` with **Y Sort
   Enabled** and three `hen.tscn` instances, `Hen1` (30, 70), `Hen2` (64,
   82) and `Hen3` (98, 64), and a **Node2D** `Eggs` with **Y Sort
   Enabled**. Leave the house's **Yard** at (8, 52, 112, 40): the open
   ground in front of the house, where the hens may walk.

**Code:** replace `scripts/hen.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hen
extends Node2D
## A hen in the yard. Her Timer says how long she keeps at what she is
## doing; at each timeout she picks something new (wander, peck or sit) and
## a new wait, drawn at random, so no two hens move in step. Talk to her and
## she clucks.

## Walking speed, in pixels a second.
const SPEED := 20.0
## How long the cluck bubble shows, in seconds.
const CLUCK_TIME := 1.2

## The yard she stays in, in her parent's coordinates. The hen house sets it.
var yard := Rect2(8, 52, 112, 40)

var _facing := "down"
var _target := Vector2.ZERO
var _walking := false
# Counts the clucks, so an older cluck's wait can tell a newer one started.
var _clucks := 0

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _timer: Timer = $Timer
@onready var _bubble: AnimatedSprite2D = $Bubble
@onready var _cluck_sound: AudioStreamPlayer2D = $CluckSound


func _ready() -> void:
	# Each hen's first wait is drawn too, so three hens don't all start at
	# once.
	_timer.start(randf_range(0.2, 2.0))


func _process(delta: float) -> void:
	if _walking:
		position = position.move_toward(_target, SPEED * delta)
		if position == _target:
			_walking = false
			_sprite.play("idle_" + _facing)


# Connected in the Node dock: the Timer's timeout. Timer is one-shot: it
# runs once, and start() runs it again with a new wait_time.
func _on_timer_timeout() -> void:
	var roll := randf()
	if roll < 0.5:
		_wander()
		_timer.start(randf_range(2.0, 4.0))
	elif roll < 0.8:
		_walking = false
		_sprite.play("peck_" + _facing)
		_timer.start(randf_range(1.0, 2.0))
	else:
		_walking = false
		_sprite.play("sit_" + _facing)
		_timer.start(randf_range(3.0, 6.0))


# Walks to a point in the yard drawn at random.
func _wander() -> void:
	_target = Vector2(randf_range(yard.position.x, yard.end.x), randf_range(yard.position.y, yard.end.y))
	var way := _target - position
	if absf(way.x) >= absf(way.y):
		_facing = "right" if way.x > 0.0 else "left"
	else:
		_facing = "down" if way.y > 0.0 else "up"
	_walking = true
	_sprite.play("walk_" + _facing)


## Shows the cluck bubble for 1.2 seconds. A SceneTreeTimer needs no node:
## create_timer makes one, and await waits for its timeout. Its second
## argument, false, makes it stop while the game is paused, as the hen does.
func cluck() -> void:
	_clucks += 1
	var this_cluck := _clucks
	_bubble.show()
	_bubble.play(&"cluck")
	_cluck_sound.play()
	await get_tree().create_timer(CLUCK_TIME, false).timeout
	# A SceneTreeTimer has no stop(): a second cluck makes a second timer,
	# and the first one's wait still ends. Only the newest cluck hides the
	# bubble.
	if this_cluck == _clucks:
		_bubble.hide()


# Connected in the Node dock: the Reach's used.
func _on_reach_used() -> void:
	cluck()
```

Replace `scripts/egg.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Egg
extends Node2D
## An egg in the yard, laid this morning. Interact picks it up.

## The hen that laid it: the egg's key in Game's save.
var hen := ""

@onready var _sound: AudioStreamPlayer2D = $Sound


# Connected in the Node dock: the Reach's used.
func _on_reach_used() -> void:
	Game.take_egg(hen)
	Events.item_gained.emit("egg", 1)
	# Gone at once, but freed only once its sound has played.
	hide()
	($Reach as Area2D).set_deferred(&"monitoring", false)
	_sound.play()
	await _sound.finished
	queue_free()
```

Replace `scripts/hen_house.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The hen house and its yard: the hens wander the yard, and this morning's
## eggs lie in it where they were laid.

const EGG := preload("res://scenes/egg.tscn")

## The yard in front of the coop, in the lot: x, y, width, height.
@export var yard := Rect2(8, 52, 112, 40)


func _ready() -> void:
	for hen: Hen in $Hens.get_children():
		hen.yard = yard
	# The save keeps each egg's place as a fraction of the yard, 0 to 1.
	var eggs := Game.eggs()
	for key: String in eggs:
		var spot: Array = eggs[key]
		var egg := EGG.instantiate() as Egg
		egg.hen = key
		egg.position = yard.position + Vector2(spot[0], spot[1]) * yard.size
		$Eggs.add_child(egg)
```

And replace `scripts/game.gd` with this. `_lay_eggs()` runs each morning:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the day and the time of
## day, the week's seed, what the farmer carries, and where they stand. An
## autoload, reached as Game.

## Emitted when the clock passes the hour: 7 at 07:00.
signal hour_changed(hour: int)
## Emitted when the clock reaches 24:00. It stands there until start_day().
signal day_ended
## Emitted when a new day starts at 06:00, with its number.
signal day_started(day: int)
## Emitted when what the farmer carries changes.
signal items_changed

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The minute of the day a day starts at: 06:00.
const DAY_START := 6 * 60
## What the farmer carries at the start of a week: seeds for the field.
const START_ITEMS := {"seeds_turnip": 6, "seeds_bean": 4, "seeds_pumpkin": 2}
## Game minutes that pass in one real second: an hour every 15 seconds.
const MINUTES_PER_SECOND := 4.0
## Midnight, the end of a day: the clock stops there until the next day.
const DAY_END := 24 * 60
## The days in a week. The fair is on the last.
const WEEK_DAYS := 7
## The hens in the yard.
const HENS := 3

## True while a week is being played: the Farm sets it. On the title screen
## the clock stands still.
var running := false


func _ready() -> void:
	# Whoever gains an item says so on the bus; Game is the one that keeps
	# it. Events is an autoload too, so it exists by now, wherever it is in
	# the autoload list.
	Events.item_gained.connect(add_item)
	Saves.version = SAVE_VERSION
	# A new week: day 1 at 06:00, no seed yet, the first seeds in the bag,
	# outside by the farmhouse door ("spot" empty means the map's start).
	Saves.defaults = {"day": 1, "minute": DAY_START, "seed": 0, "items": START_ITEMS,
			"map": "outside", "spot": [], "facing": "down", "soil": {}, "eggs": {}}


# The clock moves on by the real time since the last frame, whatever the
# frame rate. Game is an autoload, so pausing the tree stops it too.
func _process(delta: float) -> void:
	if running and minute() < DAY_END:
		set_minute(minute() + delta * MINUTES_PER_SECOND)


## The day of the week, 1 to 7.
func day() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("day", 1))


## The time of day in minutes since midnight: 390.0 is 06:30.
func minute() -> float:
	return float(Saves.state.get("minute", DAY_START))


## Sets the clock, and says so when that passes an hour or reaches midnight.
## The clock never goes past 24:00.
func set_minute(value: float) -> void:
	var before := minute()
	var after := minf(value, DAY_END)
	Saves.state["minute"] = after
	# Every hour passed is announced, even if one frame passes two.
	for hour in range(floori(before / 60.0) + 1, floori(after / 60.0) + 1):
		hour_changed.emit(hour)
	if before < DAY_END and after >= DAY_END:
		day_ended.emit()


## The next morning: the next day at 06:00. The crops grow overnight first.
func start_day() -> void:
	_grow_crops()
	_lay_eggs()
	Saves.state["day"] = day() + 1
	Saves.state["minute"] = float(DAY_START)
	day_started.emit(day())


# Each hen lays an egg half the time, somewhere in the yard. The places are
# fractions of the yard, 0 to 1, so the yard's size is the hen house's
# business. Yesterday's eggs that weren't picked up are gone.
func _lay_eggs() -> void:
	var laid := {}
	for hen in HENS:
		if randf() < 0.5:
			laid[str(hen)] = [randf(), randf()]
	Saves.state["eggs"] = laid


## This morning's eggs still in the yard: the hen's number to where it lies.
func eggs() -> Dictionary:
	return Saves.state.get("eggs", {})


## Takes the egg a hen laid out of the yard.
func take_egg(hen: String) -> void:
	var left := eggs().duplicate()
	left.erase(hen)
	Saves.state["eggs"] = left


# The night: a watered crop grows a stage; one left dry two nights running
# wilts; a ready crop waits. Then every tile dries out.
func _grow_crops() -> void:
	var soil := _soil().duplicate(true)
	for key: String in soil:
		var data: Dictionary = soil[key]
		var crop_id := String(data.get("crop", ""))
		if crop_id != "" and not data.get("wilted", false) and int(data["stage"]) < crop(crop_id).days():
			if data.get("wet", false):
				data["stage"] = int(data["stage"]) + 1
				data["dry"] = 0
			else:
				data["dry"] = int(data.get("dry", 0)) + 1
				if data["dry"] >= 2:
					data["wilted"] = true
		data["wet"] = false
	Saves.state["soil"] = soil


## The week's seed: the same seed, the same week.
func run_seed() -> int:
	return int(Saves.state.get("seed", 0))


## How many of an item the farmer carries: count("seeds_bean").
func count(item: String) -> int:
	return int((Saves.state.get("items", START_ITEMS) as Dictionary).get(item, 0))


## Gives the farmer some of an item, or takes some away with a negative
## amount. An item the farmer has none of left is dropped from the list.
func add_item(item: String, amount: int) -> void:
	var items: Dictionary = (Saves.state.get("items", START_ITEMS) as Dictionary).duplicate()
	var left := count(item) + amount
	if left > 0:
		items[item] = left
	else:
		items.erase(item)
	Saves.state["items"] = items
	items_changed.emit()


## The map the farmer is on, by its scene's name: "outside".
func map() -> String:
	return str(Saves.state.get("map", "outside"))


## Records the map the farmer is on now.
func set_map(map_name: String) -> void:
	Saves.state["map"] = map_name


## True if the save says where the farmer stands; false for a new week,
## which starts at the map's start.
func has_spot() -> bool:
	return (Saves.state.get("spot", []) as Array).size() == 2


## Where the farmer stands on the map, in pixels.
func spot() -> Vector2:
	var at: Array = Saves.state.get("spot", [0, 0])
	return Vector2(float(at[0]), float(at[1]))


## The way the farmer faces: "down", "up", "right" or "left".
func facing() -> String:
	return str(Saves.state.get("facing", "down"))


## Records where the farmer stands and the way they face, so a save puts
## them back there.
func set_spot(at: Vector2, face: String) -> void:
	Saves.state["spot"] = [at.x, at.y]
	Saves.state["facing"] = face


## The time as a clock shows it: 390.0 is "06:30", 1440.0 "24:00".
func clock_text(minutes: float) -> String:
	var whole := floori(minutes + 0.001)
	return "%02d:%02d" % [floori(whole / 60.0), whole % 60]


## The field's tilled cells. The save keeps them as "x,y" keys, as JSON
## keys must be strings.
func tilled_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for key: String in _soil():
		var parts := key.split(",")
		cells.append(Vector2i(int(parts[0]), int(parts[1])))
	return cells


func is_tilled(cell: Vector2i) -> bool:
	return _soil().has(_key(cell))


## Records a field cell as tilled: dry, nothing planted.
func till(cell: Vector2i) -> void:
	_set_soil(cell, {"wet": false, "crop": "", "stage": 0, "dry": 0})


## The watered cells.
func wet_cells() -> Array[Vector2i]:
	return tilled_cells().filter(func(cell: Vector2i) -> bool: return is_wet(cell))


func is_wet(cell: Vector2i) -> bool:
	return bool(_soil_at(cell).get("wet", false))


## Waters a tilled cell.
func water(cell: Vector2i) -> void:
	var data := _soil_at(cell)
	data["wet"] = true
	_set_soil(cell, data)


## The crop planted in a cell, by id ("turnip"), or "" for none.
func crop_at(cell: Vector2i) -> String:
	return String(_soil_at(cell).get("crop", ""))


## How far the crop in a cell has grown: 0 for a seed.
func crop_stage(cell: Vector2i) -> int:
	return int(_soil_at(cell).get("stage", 0))


## True if the crop in a cell went dry too long.
func is_wilted(cell: Vector2i) -> bool:
	return bool(_soil_at(cell).get("wilted", false))


## True if the crop in a cell is ready to pick.
func is_ready(cell: Vector2i) -> bool:
	var crop_id := crop_at(cell)
	return crop_id != "" and not is_wilted(cell) and crop_stage(cell) >= crop(crop_id).days()


## Takes the crop out of a cell, picked or dug up: the soil stays tilled.
func clear_crop(cell: Vector2i) -> void:
	var data := _soil_at(cell)
	data["crop"] = ""
	data["stage"] = 0
	data["dry"] = 0
	data.erase("wilted")
	_set_soil(cell, data)


## Plants a crop, by id, in a tilled cell.
func plant(cell: Vector2i, crop_id: String) -> void:
	var data := _soil_at(cell)
	data["crop"] = crop_id
	data["stage"] = 0
	data["dry"] = 0
	_set_soil(cell, data)


## A crop's data, by id: data/crops/turnip.tres for "turnip".
func crop(crop_id: String) -> CropData:
	return load("res://data/crops/%s.tres" % crop_id) as CropData


func _soil() -> Dictionary:
	return Saves.state.get("soil", {})


# One cell's soil, a copy to change and give back to _set_soil.
func _soil_at(cell: Vector2i) -> Dictionary:
	return (_soil().get(_key(cell), {}) as Dictionary).duplicate()


# Saves.state's dictionaries are never changed in place: a copy is changed
# and put back, so a dictionary from the save (or from defaults) stays as
# it was until this line.
func _set_soil(cell: Vector2i, data: Dictionary) -> void:
	var soil := _soil().duplicate(true)
	soil[_key(cell)] = data
	Saves.state["soil"] = soil


func _key(cell: Vector2i) -> String:
	return "%d,%d" % [cell.x, cell.y]
```

**Why it works:** each hen's Timer is one-shot: when it times out the hen
rolls `randf()` for what to do next, half the time wander, three times in
ten peck, twice in ten sit, and starts the Timer again with a random
length for that. Three hens started at random times never move together.
The cluck bubble uses the other kind of timer, `get_tree().create_timer()`,
which needs no node. The two behave differently:

| | Timer node | `create_timer()` |
| --- | --- | --- |
| Where it lives | a node in the scene: set it up in the Inspector, connect **timeout** in the Node dock | made in code, with no node; you `await` its `timeout` |
| Pause | stops while the game is paused, like its node | keeps running while paused, unless you pass `false` as its second argument, as `cluck()` does |
| Stop it early | `stop()`, or `start()` again for a new time | no `stop()`: let it run out and ignore it, as `cluck()` does by counting its clucks, so only the last one hides the bubble. Its `time_left` can be set, to wait longer or less |
| If its node is freed | goes with it: no timeout | runs out, but the function waiting for it never goes on |
| Frames | **Process Callback**: Idle (each frame) or Physics (each physics tick) | each frame, unless you pass `true` as its third argument |

Use the node for something that repeats or must be stopped, and
`create_timer()` for a one-off wait in a function.

**Screenshot:** ![hen.tscn zoomed on the hen: Sprite, Bubble, Timer and Reach boxed in the Scene dock, the Timer's One Shot and Autostart in the Inspector, and its timeout signal in the Node dock](../../docs/img/09/step-16.png)

![hen_house.tscn with the three hens in front of the house: Hens and Eggs boxed, and the house's Yard in the Inspector](../../docs/img/09/step-16-house.png)

**Checkpoint:** press **F5** and start a new week. Walk to the hen house:
the three hens wander, peck and sit, each at its own times. Stand by one
and press **E**: it clucks, with a bubble. Sleep a night or two: eggs lie
in the yard in the morning. Stand by one and press **E**: it goes into the
bag under the clock.

![The hen house in the morning: three hens in the yard, one clucking with a bubble over it, and two eggs on the ground](../../docs/img/09/step-16-game.png)

**If it goes wrong:** *The hens never move.* The Timer's **timeout**
isn't connected. The Node dock shows a green icon beside a connected
signal.

**Solution:** [solutions/step-16/](solutions/step-16/)

### Step 17: The fair

**Goal:** finish the week: a notice in the church says what the judge
wants, the HUD shows the basket, and on day 7 from 09:00 to 18:00 the
judge at the stall gives first prize for a full basket; after 18:00 the
week is lost.

**Nodes and settings:**

1. **The notice.** Open `maps/church_inside.tscn`. Add an **Area2D**
   `NoticeBoard` at (248, 86), by the notice board: `reach.gd`, Layer
   none, Mask layer 2, and a **CollisionShape2D** `Shape`, a
   RectangleShape2D (32, 20).
2. **The judge.** Open `places/stall.tscn`. Add an **Area2D** `Judge` at
   (64, 88), in front of the stall: `reach.gd`, Layer none, Mask layer 2,
   and a **CollisionShape2D** `Shape`, a RectangleShape2D (64, 20). Don't
   name it `Stall`: the farm matches a reach by its name, and the scene's
   root already has that one.
3. **The basket.** Open `hud.tscn` and add a **PanelContainer** `Basket`:
   **Anchors Preset** Top Right, offsets left −40, top 30, right −4,
   bottom 54, **Grow Direction > Horizontal** Begin, Theme `ui_kit.tres`,
   Mouse Filter Ignore, with an **HBoxContainer** `Row` (Separation 1).
4. **The jingles.** Open `farm.tscn` and add two **AudioStreamPlayer**s on
   `SFX`, `WinSound` (`sfx_win.wav`) and `LoseSound` (`sfx_lose.wav`),
   both with **Process > Mode** Always, so they play over the end screen.

**Code:** replace `scripts/game.gd` with this. The fair's list and hours
are constants:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the day and the time of
## day, the week's seed, what the farmer carries, and where they stand. An
## autoload, reached as Game.

## Emitted when the clock passes the hour: 7 at 07:00.
signal hour_changed(hour: int)
## Emitted when the clock reaches 24:00. It stands there until start_day().
signal day_ended
## Emitted when a new day starts at 06:00, with its number.
signal day_started(day: int)
## Emitted when what the farmer carries changes.
signal items_changed

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The minute of the day a day starts at: 06:00.
const DAY_START := 6 * 60
## What the farmer carries at the start of a week: seeds for the field.
const START_ITEMS := {"seeds_turnip": 6, "seeds_bean": 4, "seeds_pumpkin": 2}
## Game minutes that pass in one real second: an hour every 15 seconds.
const MINUTES_PER_SECOND := 4.0
## Midnight, the end of a day: the clock stops there until the next day.
const DAY_END := 24 * 60
## The days in a week. The fair is on the last.
const WEEK_DAYS := 7
## The hens in the yard.
const HENS := 3
## The fair: on the week's last day, from 09:00 until 18:00.
const FAIR_OPENS := 9 * 60
const FAIR_CLOSES := 18 * 60
## What the judge wants in the basket, and how many of each.
const FAIR_LIST := {"turnip": 2, "bean": 1, "egg": 1, "pumpkin": 1}

## True while a week is being played: the Farm sets it. On the title screen
## the clock stands still.
var running := false


func _ready() -> void:
	# Whoever gains an item says so on the bus; Game is the one that keeps
	# it. Events is an autoload too, so it exists by now, wherever it is in
	# the autoload list.
	Events.item_gained.connect(add_item)
	Saves.version = SAVE_VERSION
	# A new week: day 1 at 06:00, no seed yet, the first seeds in the bag,
	# outside by the farmhouse door ("spot" empty means the map's start).
	Saves.defaults = {"day": 1, "minute": DAY_START, "seed": 0, "items": START_ITEMS,
			"map": "outside", "spot": [], "facing": "down", "soil": {}, "eggs": {}}


# The clock moves on by the real time since the last frame, whatever the
# frame rate. Game is an autoload, so pausing the tree stops it too.
func _process(delta: float) -> void:
	if running and minute() < DAY_END:
		set_minute(minute() + delta * MINUTES_PER_SECOND)


## The day of the week, 1 to 7.
func day() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("day", 1))


## The time of day in minutes since midnight: 390.0 is 06:30.
func minute() -> float:
	return float(Saves.state.get("minute", DAY_START))


## Sets the clock, and says so when that passes an hour or reaches midnight.
## The clock never goes past 24:00.
func set_minute(value: float) -> void:
	var before := minute()
	var after := minf(value, DAY_END)
	Saves.state["minute"] = after
	# Every hour passed is announced, even if one frame passes two.
	for hour in range(floori(before / 60.0) + 1, floori(after / 60.0) + 1):
		hour_changed.emit(hour)
	if before < DAY_END and after >= DAY_END:
		day_ended.emit()


## The next morning: the next day at 06:00. The crops grow overnight first.
func start_day() -> void:
	_grow_crops()
	_lay_eggs()
	Saves.state["day"] = day() + 1
	Saves.state["minute"] = float(DAY_START)
	day_started.emit(day())


# Each hen lays an egg half the time, somewhere in the yard. The places are
# fractions of the yard, 0 to 1, so the yard's size is the hen house's
# business. Yesterday's eggs that weren't picked up are gone.
func _lay_eggs() -> void:
	var laid := {}
	for hen in HENS:
		if randf() < 0.5:
			laid[str(hen)] = [randf(), randf()]
	Saves.state["eggs"] = laid


## This morning's eggs still in the yard: the hen's number to where it lies.
func eggs() -> Dictionary:
	return Saves.state.get("eggs", {})


## Takes the egg a hen laid out of the yard.
func take_egg(hen: String) -> void:
	var left := eggs().duplicate()
	left.erase(hen)
	Saves.state["eggs"] = left


# The night: a watered crop grows a stage; one left dry two nights running
# wilts; a ready crop waits. Then every tile dries out.
func _grow_crops() -> void:
	var soil := _soil().duplicate(true)
	for key: String in soil:
		var data: Dictionary = soil[key]
		var crop_id := String(data.get("crop", ""))
		if crop_id != "" and not data.get("wilted", false) and int(data["stage"]) < crop(crop_id).days():
			if data.get("wet", false):
				data["stage"] = int(data["stage"]) + 1
				data["dry"] = 0
			else:
				data["dry"] = int(data.get("dry", 0)) + 1
				if data["dry"] >= 2:
					data["wilted"] = true
		data["wet"] = false
	Saves.state["soil"] = soil


## The week's seed: the same seed, the same week.
func run_seed() -> int:
	return int(Saves.state.get("seed", 0))


## How many of an item the farmer carries: count("seeds_bean").
func count(item: String) -> int:
	return int((Saves.state.get("items", START_ITEMS) as Dictionary).get(item, 0))


## Gives the farmer some of an item, or takes some away with a negative
## amount. An item the farmer has none of left is dropped from the list.
func add_item(item: String, amount: int) -> void:
	var items: Dictionary = (Saves.state.get("items", START_ITEMS) as Dictionary).duplicate()
	var left := count(item) + amount
	if left > 0:
		items[item] = left
	else:
		items.erase(item)
	Saves.state["items"] = items
	items_changed.emit()


## The fair's list: item to how many.
func fair_list() -> Dictionary:
	return FAIR_LIST


## True when the farmer carries everything on the fair's list.
func basket_full() -> bool:
	for item: String in fair_list():
		if count(item) < int(fair_list()[item]):
			return false
	return true


## True on the fair's day, from 09:00 until 18:00.
func fair_open() -> bool:
	return day() == WEEK_DAYS and minute() >= FAIR_OPENS and minute() < FAIR_CLOSES


## True once the fair has closed: 18:00 on the last day, or later.
func fair_over() -> bool:
	return day() > WEEK_DAYS or (day() == WEEK_DAYS and minute() >= FAIR_CLOSES)


## The map the farmer is on, by its scene's name: "outside".
func map() -> String:
	return str(Saves.state.get("map", "outside"))


## Records the map the farmer is on now.
func set_map(map_name: String) -> void:
	Saves.state["map"] = map_name


## True if the save says where the farmer stands; false for a new week,
## which starts at the map's start.
func has_spot() -> bool:
	return (Saves.state.get("spot", []) as Array).size() == 2


## Where the farmer stands on the map, in pixels.
func spot() -> Vector2:
	var at: Array = Saves.state.get("spot", [0, 0])
	return Vector2(float(at[0]), float(at[1]))


## The way the farmer faces: "down", "up", "right" or "left".
func facing() -> String:
	return str(Saves.state.get("facing", "down"))


## Records where the farmer stands and the way they face, so a save puts
## them back there.
func set_spot(at: Vector2, face: String) -> void:
	Saves.state["spot"] = [at.x, at.y]
	Saves.state["facing"] = face


## The time as a clock shows it: 390.0 is "06:30", 1440.0 "24:00".
func clock_text(minutes: float) -> String:
	var whole := floori(minutes + 0.001)
	return "%02d:%02d" % [floori(whole / 60.0), whole % 60]


## The field's tilled cells. The save keeps them as "x,y" keys, as JSON
## keys must be strings.
func tilled_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for key: String in _soil():
		var parts := key.split(",")
		cells.append(Vector2i(int(parts[0]), int(parts[1])))
	return cells


func is_tilled(cell: Vector2i) -> bool:
	return _soil().has(_key(cell))


## Records a field cell as tilled: dry, nothing planted.
func till(cell: Vector2i) -> void:
	_set_soil(cell, {"wet": false, "crop": "", "stage": 0, "dry": 0})


## The watered cells.
func wet_cells() -> Array[Vector2i]:
	return tilled_cells().filter(func(cell: Vector2i) -> bool: return is_wet(cell))


func is_wet(cell: Vector2i) -> bool:
	return bool(_soil_at(cell).get("wet", false))


## Waters a tilled cell.
func water(cell: Vector2i) -> void:
	var data := _soil_at(cell)
	data["wet"] = true
	_set_soil(cell, data)


## The crop planted in a cell, by id ("turnip"), or "" for none.
func crop_at(cell: Vector2i) -> String:
	return String(_soil_at(cell).get("crop", ""))


## How far the crop in a cell has grown: 0 for a seed.
func crop_stage(cell: Vector2i) -> int:
	return int(_soil_at(cell).get("stage", 0))


## True if the crop in a cell went dry too long.
func is_wilted(cell: Vector2i) -> bool:
	return bool(_soil_at(cell).get("wilted", false))


## True if the crop in a cell is ready to pick.
func is_ready(cell: Vector2i) -> bool:
	var crop_id := crop_at(cell)
	return crop_id != "" and not is_wilted(cell) and crop_stage(cell) >= crop(crop_id).days()


## Takes the crop out of a cell, picked or dug up: the soil stays tilled.
func clear_crop(cell: Vector2i) -> void:
	var data := _soil_at(cell)
	data["crop"] = ""
	data["stage"] = 0
	data["dry"] = 0
	data.erase("wilted")
	_set_soil(cell, data)


## Plants a crop, by id, in a tilled cell.
func plant(cell: Vector2i, crop_id: String) -> void:
	var data := _soil_at(cell)
	data["crop"] = crop_id
	data["stage"] = 0
	data["dry"] = 0
	_set_soil(cell, data)


## A crop's data, by id: data/crops/turnip.tres for "turnip".
func crop(crop_id: String) -> CropData:
	return load("res://data/crops/%s.tres" % crop_id) as CropData


func _soil() -> Dictionary:
	return Saves.state.get("soil", {})


# One cell's soil, a copy to change and give back to _set_soil.
func _soil_at(cell: Vector2i) -> Dictionary:
	return (_soil().get(_key(cell), {}) as Dictionary).duplicate()


# Saves.state's dictionaries are never changed in place: a copy is changed
# and put back, so a dictionary from the save (or from defaults) stays as
# it was until this line.
func _set_soil(cell: Vector2i, data: Dictionary) -> void:
	var soil := _soil().duplicate(true)
	soil[_key(cell)] = data
	Saves.state["soil"] = soil


func _key(cell: Vector2i) -> String:
	return "%d,%d" % [cell.x, cell.y]
```

Replace `scripts/farm.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The farm: the scene the game plays in. It holds the farmer and the menus,
## and shows one map at a time: the outside, or the inside of a building.
## Going through a door fades to black, swaps the map and fades back; so
## does a night's sleep, which ends in bed the next morning.

## Where the maps' scenes are: each is named after its map.
const MAP_PATH := "res://scenes/maps/%s.tscn"
## How long the screen takes to go black between maps, and to come back.
const FADE_TIME := 0.25
## How long the night takes to fall, and the morning to come.
const NIGHT_TIME := 1.0
## The first minute the bed lets the farmer sleep: 18:00.
const SLEEP_FROM := 18 * 60
## Seconds between the end of the week and the end screen, for the jingle.
const END_WAIT := 1.5

## The map on show.
var map: Map

## The fade between two maps, while it runs.
var _fade: Tween

@onready var _world: Node2D = $World
@onready var _farmer: Farmer = $World/Farmer
@onready var _hud: Hud = $HUD
@onready var _black: ColorRect = $Fade/Black
@onready var _door_sound: AudioStreamPlayer = $Fade/DoorSound
@onready var _sleep_sound: AudioStreamPlayer = $Fade/SleepSound
@onready var _morning_sound: AudioStreamPlayer = $Fade/MorningSound
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _end_screen: EndScreen = $EndScreen
@onready var _music: AudioStreamPlayer = $Music
@onready var _win_sound: AudioStreamPlayer = $WinSound
@onready var _lose_sound: AudioStreamPlayer = $LoseSound


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	# Game is an autoload, so its signals reach any scene: here, midnight.
	Game.day_ended.connect(_on_day_ended)
	Game.hour_changed.connect(_on_hour_changed)
	_farmer.tool_used.connect(_on_tool_used)
	_farmer.tool_changed.connect(_hud.show_tool)
	_farmer.interacted.connect(_on_interacted)
	Game.running = true
	_show_map(Game.map())
	# Continue puts the farmer back where they were; a new week starts them
	# outside, at the farmhouse door.
	if Game.has_spot():
		_farmer.place(Game.spot(), Game.facing())
	else:
		_farmer.place(map.door(&"farmhouse").exit_position(), "down")
	# A week loaded after the fair closed is already lost.
	if Game.fair_over():
		_lose.call_deferred()
	print("Random, Timers and Cooldowns ready: slot %d, day %d, %s, %s" % [
			Saves.slot, Game.day(), Game.clock_text(Game.minute()), Game.map()])


# Leaving the farm, for the title or a test: the clock stops.
func _exit_tree() -> void:
	Game.running = false


# Puts a map in the World, under the farmer, and keeps the camera inside it.
func _show_map(map_name: String) -> void:
	map = (load(MAP_PATH % map_name) as PackedScene).instantiate() as Map
	_world.add_child(map)
	# First in the World: the World sorts its children by y, the map's
	# buildings and trees with the farmer, and the map's own ground layers
	# are drawn below them all by their z index.
	_world.move_child(map, 0)
	# Connected at run time: the map didn't exist until now.
	map.door_entered.connect(_on_door_entered)
	map.used.connect(_on_used)
	_farmer.set_limits(map.size)
	Game.set_map(map_name)


# Fades to black over a time, frees the map on show, calls arrive (which
# shows the next one), and fades back in. The farmer stands still meanwhile.
func _change_map(time: float, arrive: Callable) -> void:
	_farmer.set_physics_process(false)
	var old_map := map
	_fade = create_tween()
	_fade.tween_property(_black, ^"color:a", 1.0, time)
	_fade.tween_callback(old_map.queue_free)
	# tween_await (new in 4.7) holds the tween until the old map has left
	# the tree, so the two maps are never in the World together.
	_fade.tween_await(old_map.tree_exited).set_timeout(1.0)
	_fade.tween_callback(arrive)
	_fade.tween_property(_black, ^"color:a", 0.0, time)
	_fade.tween_callback(_farmer.set_physics_process.bind(true))


func _on_door_entered(to_map: String, to_door: StringName) -> void:
	# One change at a time: a door touched during a fade is ignored.
	if _fade != null and _fade.is_running():
		return
	_door_sound.play()
	_change_map(FADE_TIME, _arrive.bind(to_map, to_door))


# The middle of a door's fade, with the screen black: the new map, and the
# farmer just out of its door, facing away from it.
func _arrive(to_map: String, to_door: StringName) -> void:
	_show_map(to_map)
	var door := map.door(to_door)
	_farmer.place(door.exit_position(), "up" if door.exit.y < 0 else "down")


func _on_used(what: StringName) -> void:
	match what:
		&"Bed":
			if Game.minute() >= SLEEP_FROM:
				_sleep()
			else:
				Toast.show_message("Too early for bed: you can sleep from 18:00.")
		&"NoticeBoard":
			Toast.show_message("The fair, day 7, 09:00 to 18:00. Bring %s." % _list_text(Game.fair_list()))
		&"Judge":
			_on_stall()


# The judge's stall: on the fair's day, in its hours, a full basket wins.
func _on_stall() -> void:
	if not Game.fair_open():
		Toast.show_message("The judge comes on day 7, 09:00 to 18:00.")
		return
	var missing := {}
	var wanted := Game.fair_list()
	for item: String in wanted:
		if Game.count(item) < int(wanted[item]):
			missing[item] = int(wanted[item]) - Game.count(item)
	if not missing.is_empty():
		Toast.show_message("Still missing: %s." % _list_text(missing))
		return
	_farmer.set_physics_process(false)
	_end_run(_win_sound, "First prize!", "The judge loves your basket.")


# "2 turnips, 1 bean and 1 egg" from {"turnip": 2, "bean": 1, "egg": 1}.
func _list_text(items: Dictionary) -> String:
	var parts: Array[String] = []
	for item: String in items:
		var amount := int(items[item])
		parts.append("%d %s%s" % [amount, item, "s" if amount > 1 else ""])
	if parts.size() == 1:
		return parts[0]
	return ", ".join(parts.slice(0, -1)) + " and " + parts[-1]


# 18:00 on the last day: the fair closes, and a week without a prize is lost.
func _on_hour_changed(_hour: int) -> void:
	if Game.fair_over():
		_lose()


func _lose() -> void:
	_farmer.set_physics_process(false)
	_end_run(_lose_sound, "The fair is over", "The judge has gone home. Next week, then.")


# Ends the week, won or lost: the clock stops, a jingle, a moment to take it
# in, then the end screen, which pauses everything and leads to the title.
func _end_run(jingle: AudioStreamPlayer, heading: String, message: String) -> void:
	# Only once, and no pausing from here on: a save now would keep a week
	# that is over.
	if _pause_menu.process_mode == Node.PROCESS_MODE_DISABLED:
		return
	_pause_menu.process_mode = Node.PROCESS_MODE_DISABLED
	Game.running = false
	_music.stop()
	jingle.play()
	await get_tree().create_timer(END_WAIT, false).timeout
	_end_screen.open(heading, message)


# A tool works on the map's field, if the map has one.
func _on_tool_used(tool: String, at: Vector2) -> void:
	var field := map.field()
	if field == null:
		return
	match Farmer.kind_of(tool):
		"hoe":
			field.till(at)
		"can":
			field.water(at)
		"seeds":
			if Game.count(tool) <= 0:
				Toast.show_message("No seeds of that kind left.")
			elif field.plant(at, Game.crop(tool.trim_prefix("seeds_"))):
				Game.add_item(tool, -1)


# Interact in front of a ready crop picks it.
func _on_interacted(at: Vector2) -> void:
	var field := map.field()
	if field != null and field.harvest(at):
		_farmer.pick_up()


# 24:00: the farmer falls asleep wherever they are. If a door's fade is
# running, the night waits for it.
func _on_day_ended() -> void:
	if _fade != null and _fade.is_running():
		await _fade.finished
	_sleep()


# The night: the clock stops, the screen goes slowly black, and the next day
# starts in the farmhouse, the farmer by their bed.
func _sleep() -> void:
	Game.running = false
	_sleep_sound.play()
	_change_map(NIGHT_TIME, _wake)


func _wake() -> void:
	Game.start_day()
	_show_map("farmhouse_inside")
	_farmer.place(map.spot(&"Bed"), "down")
	_morning_sound.play()
	Game.running = true


# Just before a save: where the farmer stands is where Continue will put them.
func _on_saving() -> void:
	Game.set_spot(_farmer.position, _farmer.facing)
```

And replace `scripts/hud.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The farm's heads-up display, drawn over the map: the clock, the week as
## seven boxes with the fair on the last, the fair's basket, the tool bar,
## and the bag with what the farmer has gathered.

const ICONS := preload("res://assets/ui/hud_icons.png")
## Where each kind of day box is on the icon sheet.
const DAY_BOX := Rect2(32, 16, 16, 16)
const DAY_PAST := Rect2(48, 16, 16, 16)
const DAY_TODAY := Rect2(64, 16, 16, 16)
const DAY_FAIR := Rect2(80, 16, 16, 16)
const RINGS := preload("res://assets/ui/hud_rings.png")
const SLOT := Rect2(0, 0, 24, 24)
const SLOT_SELECTED := Rect2(24, 0, 24, 24)
const ITEMS := preload("res://assets/art/items.png")
## Each tool's icon on items.png.
const TOOL_ICONS := {"hoe": Rect2(96, 32, 16, 16), "can": Rect2(112, 32, 16, 16),
		"seeds_turnip": Rect2(64, 0, 16, 16), "seeds_bean": Rect2(80, 0, 16, 16),
		"seeds_pumpkin": Rect2(96, 0, 16, 16)}
## What the bag shows, and each item's icon on items.png.
const PRODUCE_ICONS := {"turnip": Rect2(0, 0, 16, 16), "bean": Rect2(16, 0, 16, 16),
		"pumpkin": Rect2(32, 0, 16, 16), "egg": Rect2(48, 0, 16, 16)}
## The basket and the tick on hud_icons.png.
const BASKET := Rect2(96, 16, 16, 16)
const TICK := Rect2(112, 16, 16, 16)
## The clock's sun and moon.
const CLOCK_DAY := Rect2(0, 16, 16, 16)
const CLOCK_NIGHT := Rect2(16, 16, 16, 16)

@onready var _time: Label = $Clock/Row/Time
@onready var _clock_icon: AtlasTexture = ($Clock/Row/Icon as TextureRect).texture
@onready var _day: Label = $Week/Row/Day
@onready var _days: HBoxContainer = $Week/Row/Days
@onready var _tools: HBoxContainer = $Tools
@onready var _bag: PanelContainer = $Bag
@onready var _bag_row: HBoxContainer = $Bag/Row
@onready var _basket_row: HBoxContainer = $Basket/Row


func _ready() -> void:
	# One box a day, made here rather than drawn seven times in the scene.
	for i in Game.WEEK_DAYS:
		var box := TextureRect.new()
		box.texture = _icon(ICONS, DAY_BOX)
		_days.add_child(box)
	Game.day_started.connect(show_day)
	show_day(Game.day())
	for tool in Farmer.TOOLS:
		_tools.add_child(_make_slot(tool))
	Game.items_changed.connect(_show_counts)
	show_tool(Farmer.TOOLS[0])
	_show_counts()


# Every frame, the clock shows the time Game keeps, with a moon at night.
# The HUD pauses with the game, and so does the clock.
func _process(_delta: float) -> void:
	_time.text = Game.clock_text(Game.minute())
	_clock_icon.region = CLOCK_NIGHT if NightLight.is_night(Game.minute()) else CLOCK_DAY


## Shows the week with this day as today: the days gone crossed off, and the
## fair's rosette on the last until it comes.
func show_day(day: int) -> void:
	_day.text = "Day %d" % day
	for i in _days.get_child_count():
		var box_day := i + 1
		var region := DAY_BOX
		if box_day < day:
			region = DAY_PAST
		elif box_day == day:
			region = DAY_TODAY
		elif box_day == Game.WEEK_DAYS:
			region = DAY_FAIR
		((_days.get_child(i) as TextureRect).texture as AtlasTexture).region = region


## Rings the tool in hand on the tool bar.
func show_tool(tool: String) -> void:
	for slot: TextureRect in _tools.get_children():
		(slot.texture as AtlasTexture).region = SLOT_SELECTED if slot.name == tool else SLOT


# One slot of the tool bar: a ring, the tool's icon in it and, for seeds,
# how many are left. The slot is named after its tool.
func _make_slot(tool: String) -> TextureRect:
	var slot := TextureRect.new()
	slot.name = tool
	slot.texture = _icon(RINGS, SLOT)
	var icon := TextureRect.new()
	icon.texture = _icon(ITEMS, TOOL_ICONS[tool])
	icon.position = Vector2(4, 4)
	slot.add_child(icon)
	if tool.begins_with("seeds_"):
		var count := Label.new()
		count.name = "Count"
		count.position = Vector2(8, 10)
		count.size = Vector2(13, 14)
		count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		slot.add_child(count)
	return slot


# Called whenever what the farmer carries changes: the seed counts on the
# tool bar, and the bag, which lists each gathered item the farmer has.
func _show_counts() -> void:
	for slot in _tools.get_children():
		var count := slot.get_node_or_null("Count") as Label
		if count != null:
			count.text = str(Game.count(slot.name))
	for old in _bag_row.get_children():
		old.free()
	for item: String in PRODUCE_ICONS:
		if Game.count(item) > 0:
			var icon := TextureRect.new()
			icon.name = item
			icon.texture = _icon(ITEMS, PRODUCE_ICONS[item])
			_bag_row.add_child(icon)
			var count := Label.new()
			count.name = item + "_count"
			count.text = str(Game.count(item))
			_bag_row.add_child(count)
	# An empty bag isn't shown.
	_bag.visible = _bag_row.get_child_count() > 0
	_show_basket()


# The fair's list: each item with how many the farmer has of how many the
# judge wants, or a tick once there are enough.
func _show_basket() -> void:
	for old in _basket_row.get_children():
		old.free()
	var basket := TextureRect.new()
	basket.texture = _icon(ICONS, BASKET)
	_basket_row.add_child(basket)
	var wanted := Game.fair_list()
	for item: String in wanted:
		var icon := TextureRect.new()
		icon.texture = _icon(ITEMS, PRODUCE_ICONS[item])
		_basket_row.add_child(icon)
		var need := int(wanted[item])
		if Game.count(item) >= need:
			var tick := TextureRect.new()
			tick.name = item + "_tick"
			tick.texture = _icon(ICONS, TICK)
			_basket_row.add_child(tick)
		else:
			var count := Label.new()
			count.name = item + "_count"
			count.text = "%d/%d" % [Game.count(item), need]
			_basket_row.add_child(count)


# A picture cut from a sheet: an AtlasTexture of its region.
func _icon(sheet: Texture2D, region: Rect2) -> AtlasTexture:
	var icon := AtlasTexture.new()
	icon.atlas = sheet
	icon.region = region
	return icon
```

**Why it works:** the win and the lose are both decided by the clock and
the bag, which `Game` already keeps: the judge checks `fair_open()` and
then the basket, and on each `hour_changed` the farm checks
`fair_over()`. `_end_run()` runs once, whichever comes first: it stops the
clock and the music, plays the jingle, and waits `END_WAIT` seconds, on a
timer that pauses with the game, before it opens the shell's end screen.
This is a complete game, if a fixed one: every week has the same list.
Part 3 makes each week its own.

**Screenshot:** ![stall.tscn with the Judge reach in front of the stall boxed, and its Collision Mask in the Inspector](../../docs/img/09/step-17.png)

![church_inside.tscn with the NoticeBoard reach by the notice board boxed](../../docs/img/09/step-17-board.png)

![hud.tscn with the Basket panel in the top-right corner boxed, and its Row](../../docs/img/09/step-17-hud.png)

**Checkpoint:** press **F5** and start a new week.

1. In the church, press **E** by the notice board: *The fair, day 7,
   09:00 to 18:00. Bring 2 turnips, 1 bean, 1 egg and 1 pumpkin.* The
   basket at the top right shows each item, with a count or a tick.
2. Talk to the judge at the stall before day 7: *The judge comes on day
   7, 09:00 to 18:00.*
3. On day 7 with something missing: *Still missing:* and the list.
4. With a full basket: a fanfare, and the end screen says **First
   prize!** Choose **Return to Title**.
5. Start a new week and let day 7 pass 18:00: a sad jingle and **The fair
   is over**.

![At the stall on day 7, 10:00, with 2 turnips, a bean and an egg: the basket shows ticks for all but the pumpkin, and the message reads Still missing: 1 pumpkin.](../../docs/img/09/step-17-game.png)

![The end screen: First prize! The judge loves your basket.](../../docs/img/09/step-17-game-win.png)

![The end screen: The fair is over. The judge has gone home. Next week, then.](../../docs/img/09/step-17-game-lose.png)

**If it goes wrong:** *Pressing E at the stall does nothing.* The reach
isn't named `Judge`: the farm matches it by name. Rename it.

**Solution:** [solutions/step-17/](solutions/step-17/)


## Part 3: random, but fair

So far every week is the same week. Part 3 gives each one a seed: a word
or a number typed at New Game, from which the farm's layout, the wood, the
forage, the chests, the weather, the season and the fair's list all
follow. The same seed always gives the same week, so a week can be
shared, replayed and tested; another seed gives another week. Along the
way: weighted tables as Resources, and a debug panel that shows the odds.

### Step 18: A seed for the week

**Goal:** ask for a seed when a new week starts, on the on-screen keyboard
with a new row of digits; keep it in the save and show it on the pause
menu; and lay the eggs from a generator of the week's own, so the same
seed lays the same eggs.

**Nodes and settings:**

1. **The pause menu's footer.** Open `shell/pause_menu.tscn`. In
   `Dim/Panel/Menu`, below `Hints`, add a **Label** `Footer`:
   **Horizontal Alignment** Center, **Visible** off. The game fills it
   in; the menu shows it only when it has text.
2. **The NewWeek scene.** Make a new scene with a **Control** root named
   `NewWeek`: **Anchors Preset** Full Rect, **Theme** `ui_kit.tres`. Give
   it three children:
   - a **ColorRect** `Background`: Full Rect, **Color** `#141847`;
   - a **Label** `Hint`: **Anchors Preset** Bottom Wide, offsets top −16,
     bottom −4, **Horizontal Alignment** Center, **Text** *The same seed
     gives the same week. Empty: a random one.*;
   - an instance of `shell/keyboard.tscn`, named `Keyboard`.

   Save it as `scenes/new_week.tscn`, and attach `scripts/new_week.gd`
   (below) to `NewWeek`.
3. **The title opens it.** Open `shell/title.tscn`, select `Title`, and
   set **Game Scene** to `res://scenes/new_week.tscn`. New Game and
   Continue both go through it: a week that has a seed goes straight on
   to the farm.

The keyboard's row of digits needs no node: its keys are made in code,
as the letters are.

**Code:** replace `shell/keyboard.gd` with this. `open()` takes two more
arguments, the row of digits and the longest text; the slot picker's call
leaves them out, so names stay letters only, up to 10:

```gdscript
# SPDX-License-Identifier: MIT
class_name OnScreenKeyboard
extends Control
## A keyboard on the screen, for typing a name with a controller alone: the
## letters A to Z in rows of seven, with Space, Delete and Done below, and
## a row of digits above them when open() asks for one. Every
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
## The digit keys, a row above the letters, shown only when asked for.
const DIGITS := "1234567890"
## The longest text it takes, unless open() asks for another length.
const MOST_LETTERS := 10
## A letter key's smallest size, and the gap between keys, in pixels.
const KEY_SIZE := Vector2(16, 16)
const GAP := 2
## How big a key jumps when it types, and how long it takes to settle.
const BOUNCE := Vector2(1.3, 1.3)
const BOUNCE_TIME := 0.2
## Where the key pictures are in ui_focus.png, the course's sheet for the
## focus cursor and the keyboard: normal, lit, pressed; and the frame round
## the text.
const KEY_REGIONS: Array[Rect2] = [Rect2(32, 0, 16, 16), Rect2(48, 0, 16, 16), Rect2(64, 0, 16, 16)]
const FIELD_REGION := Rect2(80, 0, 16, 16)
## The letters' colour on a grey key; a lit key keeps the theme's.
const INK := Color(0.08, 0.09, 0.28)
const ICONS: Texture2D = preload("res://assets/ui/ui_focus.png")
const KEY_SOUND: AudioStream = preload("res://assets/audio/sfx_key.wav")
const DELETE_SOUND: AudioStream = preload("res://assets/audio/sfx_delete.wav")
const DONE_SOUND: AudioStream = preload("res://assets/audio/ui_confirm.wav")
const BACK_SOUND: AudioStream = preload("res://assets/audio/ui_back.wav")

## The text typed so far.
var text := ""
## The longest text it takes this time.
var most_letters := MOST_LETTERS

# The key for each letter, and " " for Space.
var _keys: Dictionary[String, Button] = {}
var _delete_key: Button
var _done_key: Button
var _digit_row: HBoxContainer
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
	_digit_row = _add_row()
	for column in DIGITS.length():
		var digit := DIGITS[column]
		var key := _add_key(_digit_row, digit, column, 1)
		key.pressed.connect(_type.bind(digit))
		_keys[digit] = key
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
## text to start from, and focuses A. with_digits adds the row of digits;
## most is the longest text it takes. With Large text there is no room for
## the button prompts: Space, Delete and Done are keys too.
func open(heading: String, start_text := "", with_digits := false, most := MOST_LETTERS) -> void:
	_heading.text = heading
	most_letters = most
	_digit_row.visible = with_digits
	# The focus moves only between the rows on show.
	_link_keys()
	text = start_text.left(most_letters)
	_show_text()
	_hints.visible = not Settings.large_text
	_size_keys()
	show()
	_keys["A"].grab_focus()


func _type(letter: String) -> void:
	if text.length() >= most_letters:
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
	_field.text = text + ("_" if text.length() < most_letters else "")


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
# below; every edge wraps round. A hidden row is left out.
func _link_keys() -> void:
	var rows := _rows.filter(func(row: Array) -> bool: return (row[0] as Control).get_parent().visible)
	for r in rows.size():
		var row: Array = rows[r]
		for i in row.size():
			var key: Button = row[i]
			key.focus_neighbor_left = key.get_path_to(row[i - 1])
			key.focus_neighbor_right = key.get_path_to(row[(i + 1) % row.size()])
			key.focus_neighbor_top = key.get_path_to(_nearest(rows[r - 1], key))
			key.focus_neighbor_bottom = key.get_path_to(_nearest(rows[(r + 1) % rows.size()], key))


func _nearest(row: Array, key: Button) -> Button:
	var best: Button = row[0]
	for other: Button in row:
		if absf(_middles[other] - _middles[key]) < absf(_middles[best] - _middles[key]):
			best = other
	return best


# A nine-slice picture from ui_focus.png, for a key or the text's frame.
func _picture(region: Rect2) -> StyleBoxTexture:
	var picture := AtlasTexture.new()
	picture.atlas = ICONS
	picture.region = region
	var style := StyleBoxTexture.new()
	style.texture = picture
	style.set_texture_margin_all(5)
	style.set_content_margin_all(3)
	return style


# The letter or digit a real keyboard's key types, in capitals, or "" if
# no key on show types it.
func _letter_of(event: InputEvent) -> String:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.unicode == 0 or key.ctrl_pressed or key.alt_pressed:
		return ""
	var letter := char(key.unicode).to_upper()
	return letter if _keys.has(letter) and letter != " " and _keys[letter].is_visible_in_tree() else ""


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

Replace `shell/pause_menu.gd` with this. It shows `footer` at the foot of
the menu:

```gdscript
# SPDX-License-Identifier: MIT
class_name PauseMenu
extends CanvasLayer
## The pause menu: Resume, Options, Save and Return to Title. Put one in the
## game's scene. Its Process Mode is Always, so it keeps working while the
## rest of the game is paused. Save writes the run to its slot through Saves.

const TITLE_SCENE := "res://shell/title.tscn"

## A line at the foot of the menu for the game to fill in, such as the
## week's seed; empty shows nothing.
var footer := ""

@onready var _menu: MenuButtons = $Dim/Panel/Menu
@onready var _heading: Label = $Dim/Panel/Menu/Heading
@onready var _footer: Label = $Dim/Panel/Menu/Footer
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
	_footer.text = footer
	_footer.visible = footer != ""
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

Make `scripts/new_week.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Control
## Between the title and the farm. A new week asks for its seed on the
## on-screen keyboard, with the row of digits: Done opens the farm, Back
## returns to the title. A week loaded with Continue has its seed already
## and goes straight on to the farm.

const FARM_SCENE := "res://scenes/farm.tscn"
const TITLE_SCENE := "res://shell/title.tscn"

@onready var _keyboard: OnScreenKeyboard = $Keyboard


func _ready() -> void:
	if Game.seed_text() != "":
		# Changing scene from _ready also waits for the end of the frame.
		get_tree().change_scene_to_file.call_deferred(FARM_SCENE)
		return
	_keyboard.open("Type a seed", "", true, Game.SEED_LENGTH)
	var typed: Variant = await _keyboard.answered
	# The keyboard is still handling the key that answered, and a scene
	# change takes this scene out of the tree at once: it waits for the end
	# of the frame.
	if typed == null:
		get_tree().change_scene_to_file.call_deferred(TITLE_SCENE)
		return
	Game.set_seed_text(typed)
	get_tree().change_scene_to_file.call_deferred(FARM_SCENE)
```

Replace `scripts/game.gd` with this. The seed's text and number, and the
week's own generator for the eggs, are new:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the day and the time of
## day, the week's seed, what the farmer carries, and where they stand. An
## autoload, reached as Game.

## Emitted when the clock passes the hour: 7 at 07:00.
signal hour_changed(hour: int)
## Emitted when the clock reaches 24:00. It stands there until start_day().
signal day_ended
## Emitted when a new day starts at 06:00, with its number.
signal day_started(day: int)
## Emitted when what the farmer carries changes.
signal items_changed

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The minute of the day a day starts at: 06:00.
const DAY_START := 6 * 60
## What the farmer carries at the start of a week: seeds for the field.
const START_ITEMS := {"seeds_turnip": 6, "seeds_bean": 4, "seeds_pumpkin": 2}
## Game minutes that pass in one real second: an hour every 15 seconds.
const MINUTES_PER_SECOND := 4.0
## Midnight, the end of a day: the clock stops there until the next day.
const DAY_END := 24 * 60
## The days in a week. The fair is on the last.
const WEEK_DAYS := 7
## The hens in the yard.
const HENS := 3
## The fair: on the week's last day, from 09:00 until 18:00.
const FAIR_OPENS := 9 * 60
const FAIR_CLOSES := 18 * 60
## The longest seed the keyboard takes: letters, digits and spaces.
const SEED_LENGTH := 12
## What the judge wants in the basket, and how many of each.
const FAIR_LIST := {"turnip": 2, "bean": 1, "egg": 1, "pumpkin": 1}

## True while a week is being played: the Farm sets it. On the title screen
## the clock stands still.
var running := false


func _ready() -> void:
	# Whoever gains an item says so on the bus; Game is the one that keeps
	# it. Events is an autoload too, so it exists by now, wherever it is in
	# the autoload list.
	Events.item_gained.connect(add_item)
	Saves.version = SAVE_VERSION
	# A new week: day 1 at 06:00, no seed yet, the first seeds in the bag,
	# outside by the farmhouse door ("spot" empty means the map's start).
	# "seed_text" is the seed as typed; "rng_state" where the week's
	# generator has got to ("" for not started).
	Saves.defaults = {"day": 1, "minute": DAY_START, "seed": 0, "seed_text": "", "rng_state": "",
			"items": START_ITEMS, "map": "outside", "spot": [], "facing": "down", "soil": {}, "eggs": {}}


# The clock moves on by the real time since the last frame, whatever the
# frame rate. Game is an autoload, so pausing the tree stops it too.
func _process(delta: float) -> void:
	if running and minute() < DAY_END:
		set_minute(minute() + delta * MINUTES_PER_SECOND)


## The day of the week, 1 to 7.
func day() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("day", 1))


## The time of day in minutes since midnight: 390.0 is 06:30.
func minute() -> float:
	return float(Saves.state.get("minute", DAY_START))


## Sets the clock, and says so when that passes an hour or reaches midnight.
## The clock never goes past 24:00.
func set_minute(value: float) -> void:
	var before := minute()
	var after := minf(value, DAY_END)
	Saves.state["minute"] = after
	# Every hour passed is announced, even if one frame passes two.
	for hour in range(floori(before / 60.0) + 1, floori(after / 60.0) + 1):
		hour_changed.emit(hour)
	if before < DAY_END and after >= DAY_END:
		day_ended.emit()


## The next morning: the next day at 06:00. The crops grow overnight first.
func start_day() -> void:
	_grow_crops()
	_lay_eggs()
	Saves.state["day"] = day() + 1
	Saves.state["minute"] = float(DAY_START)
	day_started.emit(day())


# Each hen lays an egg half the time, somewhere in the yard. The places are
# fractions of the yard, 0 to 1, so the yard's size is the hen house's
# business. Yesterday's eggs that weren't picked up are gone. The rolls
# come from the week's generator, and where it got to is saved after them.
func _lay_eggs() -> void:
	var rng := _week_rng()
	var laid := {}
	for hen in HENS:
		if rng.randf() < 0.5:
			laid[str(hen)] = [rng.randf(), rng.randf()]
	Saves.state["eggs"] = laid
	Saves.state["rng_state"] = str(rng.state)


# The week's own generator: started from the seed, then moved on to where
# the save left it. Nothing else draws from it, as the hens' wandering and
# any other randf() in the game draw from the global one. The state is a
# 64-bit number, so the save keeps it as text: JSON numbers are floats,
# exact only up to 2^53.
func _week_rng() -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = run_seed()
	var state := String(Saves.state.get("rng_state", ""))
	if state != "":
		rng.state = state.to_int()
	return rng


## This morning's eggs still in the yard: the hen's number to where it lies.
func eggs() -> Dictionary:
	return Saves.state.get("eggs", {})


## Takes the egg a hen laid out of the yard.
func take_egg(hen: String) -> void:
	var left := eggs().duplicate()
	left.erase(hen)
	Saves.state["eggs"] = left


# The night: a watered crop grows a stage; one left dry two nights running
# wilts; a ready crop waits. Then every tile dries out.
func _grow_crops() -> void:
	var soil := _soil().duplicate(true)
	for key: String in soil:
		var data: Dictionary = soil[key]
		var crop_id := String(data.get("crop", ""))
		if crop_id != "" and not data.get("wilted", false) and int(data["stage"]) < crop(crop_id).days():
			if data.get("wet", false):
				data["stage"] = int(data["stage"]) + 1
				data["dry"] = 0
			else:
				data["dry"] = int(data.get("dry", 0)) + 1
				if data["dry"] >= 2:
					data["wilted"] = true
		data["wet"] = false
	Saves.state["soil"] = soil


## The week's seed: the same seed, the same week.
func run_seed() -> int:
	return int(Saves.state.get("seed", 0))


## The seed as the player typed it, for the pause menu: "" until one is set.
func seed_text() -> String:
	return String(Saves.state.get("seed_text", ""))


## Sets the week's seed from what the player typed. Nothing at all picks a
## number at random, from the global generator: the one roll that should
## be different every time. The week's generator starts again from it.
func set_seed_text(typed: String) -> void:
	var text := typed.strip_edges()
	if text == "":
		text = str(randi() % 1000000)
	Saves.state["seed_text"] = text
	Saves.state["seed"] = seed_from_text(text)
	Saves.state["rng_state"] = ""


## The number a seed's text stands for. Digits alone are that number, so a
## seed read off the pause menu can be typed back in; anything else is
## hashed in capitals, so "Meadow" and "MEADOW" are the same seed.
func seed_from_text(text: String) -> int:
	if text.is_valid_int():
		return text.to_int()
	# FNV-1a, 32 bits: a hash of our own, so a word shared between players
	# gives the same number in every version of Godot. It stays below 2^32,
	# a number the JSON save keeps exactly.
	var number := 2166136261
	for byte in text.to_upper().to_utf8_buffer():
		number = ((number ^ byte) * 16777619) & 0xFFFFFFFF
	return number


## How many of an item the farmer carries: count("seeds_bean").
func count(item: String) -> int:
	return int((Saves.state.get("items", START_ITEMS) as Dictionary).get(item, 0))


## Gives the farmer some of an item, or takes some away with a negative
## amount. An item the farmer has none of left is dropped from the list.
func add_item(item: String, amount: int) -> void:
	var items: Dictionary = (Saves.state.get("items", START_ITEMS) as Dictionary).duplicate()
	var left := count(item) + amount
	if left > 0:
		items[item] = left
	else:
		items.erase(item)
	Saves.state["items"] = items
	items_changed.emit()


## The fair's list: item to how many.
func fair_list() -> Dictionary:
	return FAIR_LIST


## True when the farmer carries everything on the fair's list.
func basket_full() -> bool:
	for item: String in fair_list():
		if count(item) < int(fair_list()[item]):
			return false
	return true


## True on the fair's day, from 09:00 until 18:00.
func fair_open() -> bool:
	return day() == WEEK_DAYS and minute() >= FAIR_OPENS and minute() < FAIR_CLOSES


## True once the fair has closed: 18:00 on the last day, or later.
func fair_over() -> bool:
	return day() > WEEK_DAYS or (day() == WEEK_DAYS and minute() >= FAIR_CLOSES)


## The map the farmer is on, by its scene's name: "outside".
func map() -> String:
	return str(Saves.state.get("map", "outside"))


## Records the map the farmer is on now.
func set_map(map_name: String) -> void:
	Saves.state["map"] = map_name


## True if the save says where the farmer stands; false for a new week,
## which starts at the map's start.
func has_spot() -> bool:
	return (Saves.state.get("spot", []) as Array).size() == 2


## Where the farmer stands on the map, in pixels.
func spot() -> Vector2:
	var at: Array = Saves.state.get("spot", [0, 0])
	return Vector2(float(at[0]), float(at[1]))


## The way the farmer faces: "down", "up", "right" or "left".
func facing() -> String:
	return str(Saves.state.get("facing", "down"))


## Records where the farmer stands and the way they face, so a save puts
## them back there.
func set_spot(at: Vector2, face: String) -> void:
	Saves.state["spot"] = [at.x, at.y]
	Saves.state["facing"] = face


## The time as a clock shows it: 390.0 is "06:30", 1440.0 "24:00".
func clock_text(minutes: float) -> String:
	var whole := floori(minutes + 0.001)
	return "%02d:%02d" % [floori(whole / 60.0), whole % 60]


## The field's tilled cells. The save keeps them as "x,y" keys, as JSON
## keys must be strings.
func tilled_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for key: String in _soil():
		var parts := key.split(",")
		cells.append(Vector2i(int(parts[0]), int(parts[1])))
	return cells


func is_tilled(cell: Vector2i) -> bool:
	return _soil().has(_key(cell))


## Records a field cell as tilled: dry, nothing planted.
func till(cell: Vector2i) -> void:
	_set_soil(cell, {"wet": false, "crop": "", "stage": 0, "dry": 0})


## The watered cells.
func wet_cells() -> Array[Vector2i]:
	return tilled_cells().filter(func(cell: Vector2i) -> bool: return is_wet(cell))


func is_wet(cell: Vector2i) -> bool:
	return bool(_soil_at(cell).get("wet", false))


## Waters a tilled cell.
func water(cell: Vector2i) -> void:
	var data := _soil_at(cell)
	data["wet"] = true
	_set_soil(cell, data)


## The crop planted in a cell, by id ("turnip"), or "" for none.
func crop_at(cell: Vector2i) -> String:
	return String(_soil_at(cell).get("crop", ""))


## How far the crop in a cell has grown: 0 for a seed.
func crop_stage(cell: Vector2i) -> int:
	return int(_soil_at(cell).get("stage", 0))


## True if the crop in a cell went dry too long.
func is_wilted(cell: Vector2i) -> bool:
	return bool(_soil_at(cell).get("wilted", false))


## True if the crop in a cell is ready to pick.
func is_ready(cell: Vector2i) -> bool:
	var crop_id := crop_at(cell)
	return crop_id != "" and not is_wilted(cell) and crop_stage(cell) >= crop(crop_id).days()


## Takes the crop out of a cell, picked or dug up: the soil stays tilled.
func clear_crop(cell: Vector2i) -> void:
	var data := _soil_at(cell)
	data["crop"] = ""
	data["stage"] = 0
	data["dry"] = 0
	data.erase("wilted")
	_set_soil(cell, data)


## Plants a crop, by id, in a tilled cell.
func plant(cell: Vector2i, crop_id: String) -> void:
	var data := _soil_at(cell)
	data["crop"] = crop_id
	data["stage"] = 0
	data["dry"] = 0
	_set_soil(cell, data)


## A crop's data, by id: data/crops/turnip.tres for "turnip".
func crop(crop_id: String) -> CropData:
	return load("res://data/crops/%s.tres" % crop_id) as CropData


func _soil() -> Dictionary:
	return Saves.state.get("soil", {})


# One cell's soil, a copy to change and give back to _set_soil.
func _soil_at(cell: Vector2i) -> Dictionary:
	return (_soil().get(_key(cell), {}) as Dictionary).duplicate()


# Saves.state's dictionaries are never changed in place: a copy is changed
# and put back, so a dictionary from the save (or from defaults) stays as
# it was until this line.
func _set_soil(cell: Vector2i, data: Dictionary) -> void:
	var soil := _soil().duplicate(true)
	soil[_key(cell)] = data
	Saves.state["soil"] = soil


func _key(cell: Vector2i) -> String:
	return "%d,%d" % [cell.x, cell.y]
```

And replace `scripts/farm.gd` with this. Its `_ready()` hands the pause
menu the seed:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The farm: the scene the game plays in. It holds the farmer and the menus,
## and shows one map at a time: the outside, or the inside of a building.
## Going through a door fades to black, swaps the map and fades back; so
## does a night's sleep, which ends in bed the next morning.

## Where the maps' scenes are: each is named after its map.
const MAP_PATH := "res://scenes/maps/%s.tscn"
## How long the screen takes to go black between maps, and to come back.
const FADE_TIME := 0.25
## How long the night takes to fall, and the morning to come.
const NIGHT_TIME := 1.0
## The first minute the bed lets the farmer sleep: 18:00.
const SLEEP_FROM := 18 * 60
## Seconds between the end of the week and the end screen, for the jingle.
const END_WAIT := 1.5

## The map on show.
var map: Map

## The fade between two maps, while it runs.
var _fade: Tween

@onready var _world: Node2D = $World
@onready var _farmer: Farmer = $World/Farmer
@onready var _hud: Hud = $HUD
@onready var _black: ColorRect = $Fade/Black
@onready var _door_sound: AudioStreamPlayer = $Fade/DoorSound
@onready var _sleep_sound: AudioStreamPlayer = $Fade/SleepSound
@onready var _morning_sound: AudioStreamPlayer = $Fade/MorningSound
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _end_screen: EndScreen = $EndScreen
@onready var _music: AudioStreamPlayer = $Music
@onready var _win_sound: AudioStreamPlayer = $WinSound
@onready var _lose_sound: AudioStreamPlayer = $LoseSound


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	# Game is an autoload, so its signals reach any scene: here, midnight.
	Game.day_ended.connect(_on_day_ended)
	Game.hour_changed.connect(_on_hour_changed)
	_farmer.tool_used.connect(_on_tool_used)
	_farmer.tool_changed.connect(_hud.show_tool)
	_farmer.interacted.connect(_on_interacted)
	# The pause menu shows the seed as it was typed, to share the week.
	if Game.seed_text() != "":
		_pause_menu.footer = "Seed: %s" % Game.seed_text()
	Game.running = true
	_show_map(Game.map())
	# Continue puts the farmer back where they were; a new week starts them
	# outside, at the farmhouse door.
	if Game.has_spot():
		_farmer.place(Game.spot(), Game.facing())
	else:
		_farmer.place(map.door(&"farmhouse").exit_position(), "down")
	# A week loaded after the fair closed is already lost.
	if Game.fair_over():
		_lose.call_deferred()
	print("Random, Timers and Cooldowns ready: slot %d, day %d, %s, %s" % [
			Saves.slot, Game.day(), Game.clock_text(Game.minute()), Game.map()])


# Leaving the farm, for the title or a test: the clock stops.
func _exit_tree() -> void:
	Game.running = false


# Puts a map in the World, under the farmer, and keeps the camera inside it.
func _show_map(map_name: String) -> void:
	map = (load(MAP_PATH % map_name) as PackedScene).instantiate() as Map
	_world.add_child(map)
	# First in the World: the World sorts its children by y, the map's
	# buildings and trees with the farmer, and the map's own ground layers
	# are drawn below them all by their z index.
	_world.move_child(map, 0)
	# Connected at run time: the map didn't exist until now.
	map.door_entered.connect(_on_door_entered)
	map.used.connect(_on_used)
	_farmer.set_limits(map.size)
	Game.set_map(map_name)


# Fades to black over a time, frees the map on show, calls arrive (which
# shows the next one), and fades back in. The farmer stands still meanwhile.
func _change_map(time: float, arrive: Callable) -> void:
	_farmer.set_physics_process(false)
	var old_map := map
	_fade = create_tween()
	_fade.tween_property(_black, ^"color:a", 1.0, time)
	_fade.tween_callback(old_map.queue_free)
	# tween_await (new in 4.7) holds the tween until the old map has left
	# the tree, so the two maps are never in the World together.
	_fade.tween_await(old_map.tree_exited).set_timeout(1.0)
	_fade.tween_callback(arrive)
	_fade.tween_property(_black, ^"color:a", 0.0, time)
	_fade.tween_callback(_farmer.set_physics_process.bind(true))


func _on_door_entered(to_map: String, to_door: StringName) -> void:
	# One change at a time: a door touched during a fade is ignored.
	if _fade != null and _fade.is_running():
		return
	_door_sound.play()
	_change_map(FADE_TIME, _arrive.bind(to_map, to_door))


# The middle of a door's fade, with the screen black: the new map, and the
# farmer just out of its door, facing away from it.
func _arrive(to_map: String, to_door: StringName) -> void:
	_show_map(to_map)
	var door := map.door(to_door)
	_farmer.place(door.exit_position(), "up" if door.exit.y < 0 else "down")


func _on_used(what: StringName) -> void:
	match what:
		&"Bed":
			if Game.minute() >= SLEEP_FROM:
				_sleep()
			else:
				Toast.show_message("Too early for bed: you can sleep from 18:00.")
		&"NoticeBoard":
			Toast.show_message("The fair, day 7, 09:00 to 18:00. Bring %s." % _list_text(Game.fair_list()))
		&"Judge":
			_on_stall()


# The judge's stall: on the fair's day, in its hours, a full basket wins.
func _on_stall() -> void:
	if not Game.fair_open():
		Toast.show_message("The judge comes on day 7, 09:00 to 18:00.")
		return
	var missing := {}
	var wanted := Game.fair_list()
	for item: String in wanted:
		if Game.count(item) < int(wanted[item]):
			missing[item] = int(wanted[item]) - Game.count(item)
	if not missing.is_empty():
		Toast.show_message("Still missing: %s." % _list_text(missing))
		return
	_farmer.set_physics_process(false)
	_end_run(_win_sound, "First prize!", "The judge loves your basket.")


# "2 turnips, 1 bean and 1 egg" from {"turnip": 2, "bean": 1, "egg": 1}.
func _list_text(items: Dictionary) -> String:
	var parts: Array[String] = []
	for item: String in items:
		var amount := int(items[item])
		parts.append("%d %s%s" % [amount, item, "s" if amount > 1 else ""])
	if parts.size() == 1:
		return parts[0]
	return ", ".join(parts.slice(0, -1)) + " and " + parts[-1]


# 18:00 on the last day: the fair closes, and a week without a prize is lost.
func _on_hour_changed(_hour: int) -> void:
	if Game.fair_over():
		_lose()


func _lose() -> void:
	_farmer.set_physics_process(false)
	_end_run(_lose_sound, "The fair is over", "The judge has gone home. Next week, then.")


# Ends the week, won or lost: the clock stops, a jingle, a moment to take it
# in, then the end screen, which pauses everything and leads to the title.
func _end_run(jingle: AudioStreamPlayer, heading: String, message: String) -> void:
	# Only once, and no pausing from here on: a save now would keep a week
	# that is over.
	if _pause_menu.process_mode == Node.PROCESS_MODE_DISABLED:
		return
	_pause_menu.process_mode = Node.PROCESS_MODE_DISABLED
	Game.running = false
	_music.stop()
	jingle.play()
	await get_tree().create_timer(END_WAIT, false).timeout
	_end_screen.open(heading, message)


# A tool works on the map's field, if the map has one.
func _on_tool_used(tool: String, at: Vector2) -> void:
	var field := map.field()
	if field == null:
		return
	match Farmer.kind_of(tool):
		"hoe":
			field.till(at)
		"can":
			field.water(at)
		"seeds":
			if Game.count(tool) <= 0:
				Toast.show_message("No seeds of that kind left.")
			elif field.plant(at, Game.crop(tool.trim_prefix("seeds_"))):
				Game.add_item(tool, -1)


# Interact in front of a ready crop picks it.
func _on_interacted(at: Vector2) -> void:
	var field := map.field()
	if field != null and field.harvest(at):
		_farmer.pick_up()


# 24:00: the farmer falls asleep wherever they are. If a door's fade is
# running, the night waits for it.
func _on_day_ended() -> void:
	if _fade != null and _fade.is_running():
		await _fade.finished
	_sleep()


# The night: the clock stops, the screen goes slowly black, and the next day
# starts in the farmhouse, the farmer by their bed.
func _sleep() -> void:
	Game.running = false
	_sleep_sound.play()
	_change_map(NIGHT_TIME, _wake)


func _wake() -> void:
	Game.start_day()
	_show_map("farmhouse_inside")
	_farmer.place(map.spot(&"Bed"), "down")
	_morning_sound.play()
	Game.running = true


# Just before a save: where the farmer stands is where Continue will put them.
func _on_saving() -> void:
	Game.set_spot(_farmer.position, _farmer.facing)
```

**Why it works:** `randf()` and `randi()` draw from one generator for the
whole game, seeded from the clock when the game starts, and every script
shares it: the hens' wandering, the cluck, any `shuffle()` or
`pick_random()`. Even after `seed(1234)`, one extra draw anywhere moves
every roll after it. A `RandomNumberGenerator` of your own is drawn from
only by the code you hand it to: its `seed` says where its sequence
starts, and its `state` says how far along it has got. The save keeps
the state, as text because JSON keeps numbers as floats, exact only to
2^53, so a loaded week lays the eggs it would have laid anyway.

| | `randf()`, `randi()` | `RandomNumberGenerator.new()` |
| --- | --- | --- |
| Seeded | from the clock, at start: other rolls every run | by you: `rng.seed = 1234` |
| Drawn from by | every script in the game | only the code you give it to |
| Same seed, same rolls | only if nothing else draws in between | always |
| Saved and picked up again | no: you can't read where it got to | `rng.state`: save it, set it back |

A seed of digits alone is that number, so the seed on the pause menu can
be typed back in. Anything else goes through FNV-1a, a hash of our own
in a few lines: the engine's `hash()` is there for dictionaries, and its
documentation doesn't promise the same number in another version of
Godot, while a seed shared between two players must give one week. That
promise holds within one version of Godot: the week is then drawn by
`RandomNumberGenerator`, whose class reference calls its algorithm an
implementation detail that may change. Typing it in
capitals first makes "Meadow" and "MEADOW" one seed.

**Screenshot:** ![new_week.tscn in the 2D editor: Background, Hint and Keyboard boxed in the Scene dock, the hint along the bottom of the screen, and the Hint label's Text boxed in the Inspector](../../docs/img/09/step-18.png)

![title.tscn with Title selected and its Game Scene boxed in the Inspector, set to res://scenes/new_week.tscn](../../docs/img/09/step-18-title.png)

![pause_menu.tscn with the new Footer label boxed under Hints in Dim/Panel/Menu, and its Horizontal Alignment, Center, boxed in the Inspector](../../docs/img/09/step-18-footer.png)

**Checkpoint:** press **F5**.

1. Choose **New Game**, a slot, and **Done** on the name. The screen
   asks *Type a seed*, with a row of digits above the letters. Type
   `MEADOW` and choose **Done**: the farm opens.
2. Press **Esc**: at the foot of the pause menu, *Seed: MEADOW*. Save, and return
   to the title.
3. **Continue** that slot: no question this time, and the pause menu
   still shows *Seed: MEADOW*.
4. Start another week with an empty seed: the pause menu shows the number
   picked for it.
5. Try to type a thirteenth character: the field stops at 12. A save's
   name still takes letters only, up to 10.

![The seed keyboard: the heading Type a seed and the field MEADOW 4, a row of digits 1 to 0 above the letters with 2 lit, Space, Delete and Done, and the hint The same seed gives the same week. Empty: a random one.](../../docs/img/09/step-18-game.png)

![The farm paused at 06:01 on day 1: the pause menu ends with the line Seed: MEADOW 42 under its button prompts](../../docs/img/09/step-18-game-pause.png)

**If it goes wrong:** *Done on the seed stops the game with "Cannot call
method 'set_input_as_handled' on a null value".* `new_week.gd` changed
the scene straight away. The keyboard is still handling the Done key,
and a scene change takes the old scene out of the tree at once, the
keyboard with it. Change the scene with `call_deferred`, as the script
above does.

**Solution:** [solutions/step-18/](solutions/step-18/)

### Step 19: The farm laid out by the seed

**Goal:** let the seed deal the farm's six places into eight lots and the
village's three into four, with the farmhouse always beside the lane, and
paint a dirt path from each door; Continue deals the same farm again from
the seed alone.

**Nodes and settings:**

1. **Take out the door paths.** Open `maps/outside.tscn` and select
   `Ground`. In the **TileMap** panel's **Tiles** tab, pick grass (row 4,
   column 0) and paint over the three door paths from step 4: (14, 13) to
   (14, 15), (13, 38) to (13, 40) and (24, 38) to (24, 40). Then pick the
   path tile that runs east and west (column 2, row 2) and paint it on
   (14, 16), (13, 41) and (24, 41), where those paths met the lane and
   the street. The code paints the paths now, from wherever the doors
   stand.
2. **The farm's lots.** Add a **Node2D** `FarmLots` to `Outside` with
   eight **Marker2D** children, `Lot1` to `Lot8`:

   | Lot | Position | |
   | --- | --- | --- |
   | `Lot1` to `Lot4` | (32, 128), (176, 128), (320, 128), (464, 128) | beside the lane |
   | `Lot5` to `Lot8` | (32, 304), (176, 304), (320, 304), (464, 304) | below it |

   A marker stands where a place's top-left corner goes, as the places
   stand now; (464, 128) and (320, 304) are the two lots step 4 left
   empty. Keep the four beside the lane first: the code counts on it.
3. **The village's lots.** Add a **Node2D** `VillageLots` with four
   **Marker2D**s, `Lot1` to `Lot4`, at (32, 528), (160, 528), (336, 528)
   and (464, 528).
4. **The script.** Select `Outside` and drag `scripts/outside.gd` (below)
   onto its **Script** property in the Inspector, in place of `map.gd`. It
   extends `Map`, so the doors and reaches work as before, and **Size**
   keeps its value.

**Code:** replace `scripts/game.gd` with this. `rng_for()`, `shuffle()`
and `layout_matches()` are new, and the save gains `"layout_version"`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the day and the time of
## day, the week's seed, what the farmer carries, and where they stand. An
## autoload, reached as Game.

## Emitted when the clock passes the hour: 7 at 07:00.
signal hour_changed(hour: int)
## Emitted when the clock reaches 24:00. It stands there until start_day().
signal day_ended
## Emitted when a new day starts at 06:00, with its number.
signal day_started(day: int)
## Emitted when what the farmer carries changes.
signal items_changed

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The minute of the day a day starts at: 06:00.
const DAY_START := 6 * 60
## What the farmer carries at the start of a week: seeds for the field.
const START_ITEMS := {"seeds_turnip": 6, "seeds_bean": 4, "seeds_pumpkin": 2}
## Game minutes that pass in one real second: an hour every 15 seconds.
const MINUTES_PER_SECOND := 4.0
## Midnight, the end of a day: the clock stops there until the next day.
const DAY_END := 24 * 60
## The days in a week. The fair is on the last.
const WEEK_DAYS := 7
## The hens in the yard.
const HENS := 3
## The fair: on the week's last day, from 09:00 until 18:00.
const FAIR_OPENS := 9 * 60
const FAIR_CLOSES := 18 * 60
## The longest seed the keyboard takes: letters, digits and spaces.
const SEED_LENGTH := 12
## The version of the outside's layout. Raise it whenever a change would
## deal one seed's places into other lots: a week saved before is then
## refused, not loaded onto a farm that has moved.
const LAYOUT_VERSION := 1
## What the judge wants in the basket, and how many of each.
const FAIR_LIST := {"turnip": 2, "bean": 1, "egg": 1, "pumpkin": 1}

## True while a week is being played: the Farm sets it. On the title screen
## the clock stands still.
var running := false


func _ready() -> void:
	# Whoever gains an item says so on the bus; Game is the one that keeps
	# it. Events is an autoload too, so it exists by now, wherever it is in
	# the autoload list.
	Events.item_gained.connect(add_item)
	Saves.version = SAVE_VERSION
	# A new week: day 1 at 06:00, no seed yet, the first seeds in the bag,
	# outside by the farmhouse door ("spot" empty means the map's start).
	# "seed_text" is the seed as typed; "rng_state" where the week's
	# generator has got to ("" for not started).
	Saves.defaults = {"day": 1, "minute": DAY_START, "seed": 0, "seed_text": "", "rng_state": "",
			"layout_version": LAYOUT_VERSION, "items": START_ITEMS, "map": "outside", "spot": [], "facing": "down", "soil": {}, "eggs": {}}


# The clock moves on by the real time since the last frame, whatever the
# frame rate. Game is an autoload, so pausing the tree stops it too.
func _process(delta: float) -> void:
	if running and minute() < DAY_END:
		set_minute(minute() + delta * MINUTES_PER_SECOND)


## The day of the week, 1 to 7.
func day() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("day", 1))


## The time of day in minutes since midnight: 390.0 is 06:30.
func minute() -> float:
	return float(Saves.state.get("minute", DAY_START))


## Sets the clock, and says so when that passes an hour or reaches midnight.
## The clock never goes past 24:00.
func set_minute(value: float) -> void:
	var before := minute()
	var after := minf(value, DAY_END)
	Saves.state["minute"] = after
	# Every hour passed is announced, even if one frame passes two.
	for hour in range(floori(before / 60.0) + 1, floori(after / 60.0) + 1):
		hour_changed.emit(hour)
	if before < DAY_END and after >= DAY_END:
		day_ended.emit()


## The next morning: the next day at 06:00. The crops grow overnight first.
func start_day() -> void:
	_grow_crops()
	_lay_eggs()
	Saves.state["day"] = day() + 1
	Saves.state["minute"] = float(DAY_START)
	day_started.emit(day())


# Each hen lays an egg half the time, somewhere in the yard. The places are
# fractions of the yard, 0 to 1, so the yard's size is the hen house's
# business. Yesterday's eggs that weren't picked up are gone. The rolls
# come from the week's generator, and where it got to is saved after them.
func _lay_eggs() -> void:
	var rng := _week_rng()
	var laid := {}
	for hen in HENS:
		if rng.randf() < 0.5:
			laid[str(hen)] = [rng.randf(), rng.randf()]
	Saves.state["eggs"] = laid
	Saves.state["rng_state"] = str(rng.state)


# The week's own generator: started from the seed, then moved on to where
# the save left it. Nothing else draws from it, as the hens' wandering and
# any other randf() in the game draw from the global one. The state is a
# 64-bit number, so the save keeps it as text: JSON numbers are floats,
# exact only up to 2^53.
func _week_rng() -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = run_seed()
	var state := String(Saves.state.get("rng_state", ""))
	if state != "":
		rng.state = state.to_int()
	return rng


## This morning's eggs still in the yard: the hen's number to where it lies.
func eggs() -> Dictionary:
	return Saves.state.get("eggs", {})


## Takes the egg a hen laid out of the yard.
func take_egg(hen: String) -> void:
	var left := eggs().duplicate()
	left.erase(hen)
	Saves.state["eggs"] = left


# The night: a watered crop grows a stage; one left dry two nights running
# wilts; a ready crop waits. Then every tile dries out.
func _grow_crops() -> void:
	var soil := _soil().duplicate(true)
	for key: String in soil:
		var data: Dictionary = soil[key]
		var crop_id := String(data.get("crop", ""))
		if crop_id != "" and not data.get("wilted", false) and int(data["stage"]) < crop(crop_id).days():
			if data.get("wet", false):
				data["stage"] = int(data["stage"]) + 1
				data["dry"] = 0
			else:
				data["dry"] = int(data.get("dry", 0)) + 1
				if data["dry"] >= 2:
					data["wilted"] = true
		data["wet"] = false
	Saves.state["soil"] = soil


## The week's seed: the same seed, the same week.
func run_seed() -> int:
	return int(Saves.state.get("seed", 0))


## The seed as the player typed it, for the pause menu: "" until one is set.
func seed_text() -> String:
	return String(Saves.state.get("seed_text", ""))


## Sets the week's seed from what the player typed. Nothing at all picks a
## number at random, from the global generator: the one roll that should
## be different every time. The week's generator starts again from it.
func set_seed_text(typed: String) -> void:
	var text := typed.strip_edges()
	if text == "":
		text = str(randi() % 1000000)
	Saves.state["seed_text"] = text
	Saves.state["seed"] = seed_from_text(text)
	Saves.state["rng_state"] = ""


## A generator of its own for one use on one day: the seed, the day and the
## use's name hashed together, so each use draws from a stream of its own
## and drawing more for one never moves another. Day 0 is for what lasts
## the whole week, such as the layout: rng_for(0, "layout").
func rng_for(day_number: int, stream: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_from_text("%d:%d:%s" % [run_seed(), day_number, stream])
	return rng


## Shuffles an array in place with the generator given. Array.shuffle()
## takes none: it draws from the global generator, so a week would come out
## differently every run. This is Fisher-Yates: from the last item back to
## the second, each swaps with one at or before it, which makes every order
## as likely as any other.
func shuffle(items: Array, rng: RandomNumberGenerator) -> void:
	for i in range(items.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var held: Variant = items[i]
		items[i] = items[j]
		items[j] = held


## True if the week was saved with this layout of the outside: a save from
## before the version changed would put its places somewhere else.
func layout_matches() -> bool:
	return int(Saves.state.get("layout_version", 0)) == LAYOUT_VERSION


## The number a seed's text stands for. Digits alone are that number, so a
## seed read off the pause menu can be typed back in; anything else is
## hashed in capitals, so "Meadow" and "MEADOW" are the same seed.
func seed_from_text(text: String) -> int:
	if text.is_valid_int():
		return text.to_int()
	# FNV-1a, 32 bits: a hash of our own, so a word shared between players
	# gives the same number in every version of Godot. It stays below 2^32,
	# a number the JSON save keeps exactly.
	var number := 2166136261
	for byte in text.to_upper().to_utf8_buffer():
		number = ((number ^ byte) * 16777619) & 0xFFFFFFFF
	return number


## How many of an item the farmer carries: count("seeds_bean").
func count(item: String) -> int:
	return int((Saves.state.get("items", START_ITEMS) as Dictionary).get(item, 0))


## Gives the farmer some of an item, or takes some away with a negative
## amount. An item the farmer has none of left is dropped from the list.
func add_item(item: String, amount: int) -> void:
	var items: Dictionary = (Saves.state.get("items", START_ITEMS) as Dictionary).duplicate()
	var left := count(item) + amount
	if left > 0:
		items[item] = left
	else:
		items.erase(item)
	Saves.state["items"] = items
	items_changed.emit()


## The fair's list: item to how many.
func fair_list() -> Dictionary:
	return FAIR_LIST


## True when the farmer carries everything on the fair's list.
func basket_full() -> bool:
	for item: String in fair_list():
		if count(item) < int(fair_list()[item]):
			return false
	return true


## True on the fair's day, from 09:00 until 18:00.
func fair_open() -> bool:
	return day() == WEEK_DAYS and minute() >= FAIR_OPENS and minute() < FAIR_CLOSES


## True once the fair has closed: 18:00 on the last day, or later.
func fair_over() -> bool:
	return day() > WEEK_DAYS or (day() == WEEK_DAYS and minute() >= FAIR_CLOSES)


## The map the farmer is on, by its scene's name: "outside".
func map() -> String:
	return str(Saves.state.get("map", "outside"))


## Records the map the farmer is on now.
func set_map(map_name: String) -> void:
	Saves.state["map"] = map_name


## True if the save says where the farmer stands; false for a new week,
## which starts at the map's start.
func has_spot() -> bool:
	return (Saves.state.get("spot", []) as Array).size() == 2


## Where the farmer stands on the map, in pixels.
func spot() -> Vector2:
	var at: Array = Saves.state.get("spot", [0, 0])
	return Vector2(float(at[0]), float(at[1]))


## The way the farmer faces: "down", "up", "right" or "left".
func facing() -> String:
	return str(Saves.state.get("facing", "down"))


## Records where the farmer stands and the way they face, so a save puts
## them back there.
func set_spot(at: Vector2, face: String) -> void:
	Saves.state["spot"] = [at.x, at.y]
	Saves.state["facing"] = face


## The time as a clock shows it: 390.0 is "06:30", 1440.0 "24:00".
func clock_text(minutes: float) -> String:
	var whole := floori(minutes + 0.001)
	return "%02d:%02d" % [floori(whole / 60.0), whole % 60]


## The field's tilled cells. The save keeps them as "x,y" keys, as JSON
## keys must be strings.
func tilled_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for key: String in _soil():
		var parts := key.split(",")
		cells.append(Vector2i(int(parts[0]), int(parts[1])))
	return cells


func is_tilled(cell: Vector2i) -> bool:
	return _soil().has(_key(cell))


## Records a field cell as tilled: dry, nothing planted.
func till(cell: Vector2i) -> void:
	_set_soil(cell, {"wet": false, "crop": "", "stage": 0, "dry": 0})


## The watered cells.
func wet_cells() -> Array[Vector2i]:
	return tilled_cells().filter(func(cell: Vector2i) -> bool: return is_wet(cell))


func is_wet(cell: Vector2i) -> bool:
	return bool(_soil_at(cell).get("wet", false))


## Waters a tilled cell.
func water(cell: Vector2i) -> void:
	var data := _soil_at(cell)
	data["wet"] = true
	_set_soil(cell, data)


## The crop planted in a cell, by id ("turnip"), or "" for none.
func crop_at(cell: Vector2i) -> String:
	return String(_soil_at(cell).get("crop", ""))


## How far the crop in a cell has grown: 0 for a seed.
func crop_stage(cell: Vector2i) -> int:
	return int(_soil_at(cell).get("stage", 0))


## True if the crop in a cell went dry too long.
func is_wilted(cell: Vector2i) -> bool:
	return bool(_soil_at(cell).get("wilted", false))


## True if the crop in a cell is ready to pick.
func is_ready(cell: Vector2i) -> bool:
	var crop_id := crop_at(cell)
	return crop_id != "" and not is_wilted(cell) and crop_stage(cell) >= crop(crop_id).days()


## Takes the crop out of a cell, picked or dug up: the soil stays tilled.
func clear_crop(cell: Vector2i) -> void:
	var data := _soil_at(cell)
	data["crop"] = ""
	data["stage"] = 0
	data["dry"] = 0
	data.erase("wilted")
	_set_soil(cell, data)


## Plants a crop, by id, in a tilled cell.
func plant(cell: Vector2i, crop_id: String) -> void:
	var data := _soil_at(cell)
	data["crop"] = crop_id
	data["stage"] = 0
	data["dry"] = 0
	_set_soil(cell, data)


## A crop's data, by id: data/crops/turnip.tres for "turnip".
func crop(crop_id: String) -> CropData:
	return load("res://data/crops/%s.tres" % crop_id) as CropData


func _soil() -> Dictionary:
	return Saves.state.get("soil", {})


# One cell's soil, a copy to change and give back to _set_soil.
func _soil_at(cell: Vector2i) -> Dictionary:
	return (_soil().get(_key(cell), {}) as Dictionary).duplicate()


# Saves.state's dictionaries are never changed in place: a copy is changed
# and put back, so a dictionary from the save (or from defaults) stays as
# it was until this line.
func _set_soil(cell: Vector2i, data: Dictionary) -> void:
	var soil := _soil().duplicate(true)
	soil[_key(cell)] = data
	Saves.state["soil"] = soil


func _key(cell: Vector2i) -> String:
	return "%d,%d" % [cell.x, cell.y]
```

Make `scripts/outside.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Map
## The outside: the farm, the wood and the village. The week's seed deals the
## places into the lots, the same way every time for one seed, and a dirt
## path is painted from each door down to the lane or the street. Only the
## seed is saved: Continue deals the same layout again.

## How many of the farm's lots, the first ones, lie beside the lane. The
## farmhouse always gets one of them.
const LANE_LOTS := 4
## The places dealt into the farm's lots, the farmhouse first, and into the
## village's, by their names in Places.
const FARM_PLACES: Array[StringName] = [&"Farmhouse", &"Field", &"HenHouse", &"Well", &"Pond", &"ForecastBoard"]
const VILLAGE_PLACES: Array[StringName] = [&"Church", &"NeighbourHouse", &"Stall"]
## The TileSet's path terrain: terrain set 0, terrain 0.
const PATH_SET := 0
const PATH := 0
## The longest path from a door to the lane, in cells.
const LONGEST_PATH := 8

@onready var _ground: TileMapLayer = $Ground
@onready var _places: Node2D = $Places
@onready var _farm_lots: Node2D = $FarmLots
@onready var _village_lots: Node2D = $VillageLots


func _ready() -> void:
	# A week without a seed (this scene run on its own with F6, or a test)
	# keeps the places where you put them by hand.
	if Game.seed_text() != "":
		var rng := Game.rng_for(0, "layout")
		_deal(FARM_PLACES, _farm_lots, LANE_LOTS, rng)
		_deal(VILLAGE_PLACES, _village_lots, 0, rng)
	for found: Door in find_children("*", "Door", true, false):
		_paint_path(found)
	# Map's _ready finds the doors and reaches, wherever they now stand.
	super()


## Which lot each place gets, by number: one lot each out of lot_count,
## never two the same. With first_lots above 0, the first place gets one
## of the first first_lots lots, and the others share what is left.
static func deal(place_count: int, lot_count: int, first_lots: int, rng: RandomNumberGenerator) -> Array[int]:
	var left: Array[int] = []
	left.assign(range(lot_count))
	var picked: Array[int] = []
	if first_lots > 0:
		var first := rng.randi_range(0, first_lots - 1)
		picked.append(first)
		left.erase(first)
	Game.shuffle(left, rng)
	for lot in left:
		if picked.size() == place_count:
			break
		picked.append(lot)
	return picked


# Moves each place onto the lot dealt to it: the lot's marker stands where
# the place's top-left corner goes.
func _deal(places: Array[StringName], lots: Node2D, first_lots: int, rng: RandomNumberGenerator) -> void:
	var dealt := deal(places.size(), lots.get_child_count(), first_lots, rng)
	for i in places.size():
		var place := _places.get_node(NodePath(places[i])) as Node2D
		place.position = (lots.get_child(dealt[i]) as Node2D).position


# A path from the door's cell straight down until it meets a path, the lane
# or the street. set_cells_terrain_path chooses each cell's tile as the
# Line tool does, the cell it meets included, so the two join.
func _paint_path(start: Door) -> void:
	var cell := _ground.local_to_map(_ground.to_local(start.global_position))
	var cells: Array[Vector2i] = []
	while not _is_path(cell) and cells.size() < LONGEST_PATH:
		cells.append(cell)
		cell.y += 1
	cells.append(cell)
	_ground.set_cells_terrain_path(cells, PATH_SET, PATH)


func _is_path(cell: Vector2i) -> bool:
	var data := _ground.get_cell_tile_data(cell)
	return data != null and data.terrain_set == PATH_SET and data.terrain == PATH
```

And replace `scripts/new_week.gd` with this. Continue now checks the
layout's version first:

```gdscript
# SPDX-License-Identifier: MIT
extends Control
## Between the title and the farm. A new week asks for its seed on the
## on-screen keyboard, with the row of digits: Done opens the farm, Back
## returns to the title. A week loaded with Continue has its seed already
## and goes straight on to the farm, unless it was saved with another
## layout of the outside.

const FARM_SCENE := "res://scenes/farm.tscn"
const TITLE_SCENE := "res://shell/title.tscn"

@onready var _keyboard: OnScreenKeyboard = $Keyboard


func _ready() -> void:
	if Game.seed_text() != "":
		# The seed would deal this week's places into other lots now: the
		# save is refused rather than loaded onto a farm that has moved.
		if not Game.layout_matches():
			Toast.show_message("This week was saved with an older farm. Start a new week.")
			get_tree().change_scene_to_file.call_deferred(TITLE_SCENE)
			return
		# Changing scene from _ready also waits for the end of the frame.
		get_tree().change_scene_to_file.call_deferred(FARM_SCENE)
		return
	_keyboard.open("Type a seed", "", true, Game.SEED_LENGTH)
	var typed: Variant = await _keyboard.answered
	# The keyboard is still handling the key that answered, and a scene
	# change takes this scene out of the tree at once: it waits for the end
	# of the frame.
	if typed == null:
		get_tree().change_scene_to_file.call_deferred(TITLE_SCENE)
		return
	Game.set_seed_text(typed)
	get_tree().change_scene_to_file.call_deferred(FARM_SCENE)
```

**Why it works:** `rng_for(0, "layout")` hashes the seed, day 0 and the
word "layout" into a seed of its own, so the layout draws from a stream
no other roll touches: the weather or the forage, later, can draw as
much as they like without moving a building. `Array.shuffle()` would
have been one line, but it draws from the global generator, which the
week's seed doesn't control: `seed()` could set it, but any other draw
from it, anywhere in the game, would move every shuffle after it. So
`Game.shuffle()` is Fisher-Yates written out: from the
last item back, each one swaps with an item at or before it, chosen by
our generator, and every order is as likely as any other. The farmhouse
is dealt first, from the four lots beside the lane, and the others share
what is left. The save keeps only the seed: Continue runs the same
draws and gets the same farm. `"layout_version"` guards that promise:
change how the lots are dealt, raise `LAYOUT_VERSION`, and an old save is
refused with a message instead of opening onto a farm where nothing is
where the player left it.

| What | Dealt into | Rule |
| --- | --- | --- |
| Farmhouse | `FarmLots`, `Lot1` to `Lot4` | always beside the lane |
| Field, hen house, well, pond, forecast board | the farm's seven lots left | none: two lots stay grass |
| Church, neighbour's house, stall | `VillageLots` | none: one lot stays grass |

`set_cells_terrain_path()` paints its cells as a line, in order, and
joins each one to the next, the lane's cell at the end included, as the
**Line** tool does: the lane gains a branch where the path meets it.

**Screenshot:** ![outside.tscn in the 2D editor at about half size: FarmLots and VillageLots boxed in the Scene dock with Lot1 selected, the lots' crosses on the map, the door paths gone, and Lot1's Position (32, 128) boxed in the Inspector](../../docs/img/09/step-19.png)

**Checkpoint:** press **F5**.

1. Start a new week with the seed `MEADOW`. The farmer stands at the
   farmhouse door, with a dirt path down to the lane. Walk round: the
   pond is to the farmhouse's left, the field to its right, and the hen
   house in the lot at the bottom right.
2. Return to the title and start another week with the seed `BARLEY`: the
   farmhouse is in the top-left lot now, the hen house beside it, and the
   pond below the lane.
3. **Continue** the `MEADOW` week: the farm is laid out as it was.

![The farm from the seed MEADOW at half size: the pond, the farmhouse with a dirt path down to the lane, and the field in the lots above the lane; the well, the forecast board and the hen house with its hens below it](../../docs/img/09/step-19-game.png)

![The farm from the seed BARLEY at half size: the farmhouse in the top-left lot with its path, the hen house beside it and the field; below the lane the pond, the well and the forecast board](../../docs/img/09/step-19-game-barley.png)

![A new week with the seed BARLEY at 06:01: the farmer stands at the farmhouse door, on a dirt path that runs down to the lane](../../docs/img/09/step-19-game-door.png)

**If it goes wrong:** *The places move, but walking into the farmhouse
door does nothing.* `outside.gd`'s `_ready()` replaces `Map`'s, which
connects the doors and reaches. Its last line must be `super()`, which
runs `Map`'s `_ready()` too, after the places have moved.

**Solution:** [solutions/step-19/](solutions/step-19/)

### Step 20: A wood grown from the seed

**Goal:** grow the wood east of the stream from the seed, with noise:
trees in clumps and clearings between them, and a way cut to any clearing
the farmer couldn't otherwise reach.

**Nodes and settings:** none. The wood you painted by hand in step 4 stays
in `outside.tscn`: a week without a seed (F6 on the map) still shows it,
and a week with one clears it and grows its own.

**Code:** replace `scripts/outside.gd` with this. `grow_wood()`,
`_flood()` and `_plant_wood()` are new, and `_ready()` calls
`_plant_wood()` after dealing the lots:

```gdscript
# SPDX-License-Identifier: MIT
extends Map
## The outside: the farm, the wood and the village. The week's seed deals the
## places into the lots, the same way every time for one seed, and a dirt
## path is painted from each door down to the lane or the street. The seed
## grows the wood too, from noise. Only the seed is saved: Continue builds
## the same farm and the same wood again.

## How many of the farm's lots, the first ones, lie beside the lane. The
## farmhouse always gets one of them.
const LANE_LOTS := 4
## The places dealt into the farm's lots, the farmhouse first, and into the
## village's, by their names in Places.
const FARM_PLACES: Array[StringName] = [&"Farmhouse", &"Field", &"HenHouse", &"Well", &"Pond", &"ForecastBoard"]
const VILLAGE_PLACES: Array[StringName] = [&"Church", &"NeighbourHouse", &"Stall"]
## The TileSet's path terrain: terrain set 0, terrain 0.
const PATH_SET := 0
const PATH := 0
## The longest path from a door to the lane, in cells.
const LONGEST_PATH := 8
## The wood: every cell east of the stream. The lane comes in at the gate.
const WOOD := Rect2i(42, 0, 22, 48)
const WOOD_GATE := Vector2i(42, 16)
## The noise's frequency: lower makes bigger clumps and clearings. Cells
## where the noise is above TREE_LEVEL get a tree; it runs from -1 to 1.
const WOOD_FREQUENCY := 0.12
const TREE_LEVEL := 0.0
## The trees sheet's source in the TileSet, and its three trees: oak, pine
## and birch (the bush, stump, rock and log after them stay for decoration).
const TREE_SOURCE := 2
const TREE_KINDS := 3

## The wood's cells the farmer can walk to, once the wood has grown: where
## the forage and the chests go. Empty in a week without a seed.
var clearings: Array[Vector2i] = []

@onready var _ground: TileMapLayer = $Ground
@onready var _decor: TileMapLayer = $Decor
@onready var _places: Node2D = $Places
@onready var _farm_lots: Node2D = $FarmLots
@onready var _village_lots: Node2D = $VillageLots


func _ready() -> void:
	# A week without a seed (this scene run on its own with F6, or a test)
	# keeps the places where you put them by hand.
	if Game.seed_text() != "":
		var rng := Game.rng_for(0, "layout")
		_deal(FARM_PLACES, _farm_lots, LANE_LOTS, rng)
		_deal(VILLAGE_PLACES, _village_lots, 0, rng)
		_plant_wood()
	for found: Door in find_children("*", "Door", true, false):
		_paint_path(found)
	# Map's _ready finds the doors and reaches, wherever they now stand.
	super()


## Which lot each place gets, by number: one lot each out of lot_count,
## never two the same. With first_lots above 0, the first place gets one
## of the first first_lots lots, and the others share what is left.
static func deal(place_count: int, lot_count: int, first_lots: int, rng: RandomNumberGenerator) -> Array[int]:
	var left: Array[int] = []
	left.assign(range(lot_count))
	var picked: Array[int] = []
	if first_lots > 0:
		var first := rng.randi_range(0, first_lots - 1)
		picked.append(first)
		left.erase(first)
	Game.shuffle(left, rng)
	for lot in left:
		if picked.size() == place_count:
			break
		picked.append(lot)
	return picked


## Grows a wood from a seed, in an area: a tree wherever the noise is high,
## except on the cells in keep_open (the lane). A flood fill from the gate
## finds every open cell the farmer can walk to; from any it can't reach,
## a way is cut through the trees towards the gate. Returns the trees and
## the reachable cells, as {"trees": [...], "clearings": [...]}.
static func grow_wood(seed_number: int, area: Rect2i, gate: Vector2i, keep_open: Dictionary) -> Dictionary:
	# Noise changes smoothly from cell to cell, so neighbours get much the
	# same value: trees grow in clumps, with clearings between them. A roll
	# per cell would scatter them like salt.
	var noise := FastNoiseLite.new()
	noise.seed = seed_number
	noise.frequency = WOOD_FREQUENCY
	var trees := {}
	for x in range(area.position.x, area.end.x):
		for y in range(area.position.y, area.end.y):
			var cell := Vector2i(x, y)
			if not keep_open.has(cell) and noise.get_noise_2d(x, y) > TREE_LEVEL:
				trees[cell] = true
	var reached := {}
	_flood(reached, gate, area, trees)
	for x in range(area.position.x, area.end.x):
		for y in range(area.position.y, area.end.y):
			var cell := Vector2i(x, y)
			if trees.has(cell) or reached.has(cell):
				continue
			# A clearing the farmer can't reach: cut a way from it, across
			# towards the gate and then up or down, until it meets ground
			# already reached. Then the clearing and the way join the rest.
			var step := cell
			while not reached.has(step):
				trees.erase(step)
				if step.x != gate.x:
					step.x += signi(gate.x - step.x)
				else:
					step.y += signi(gate.y - step.y)
			_flood(reached, cell, area, trees)
	return {"trees": trees.keys(), "clearings": reached.keys()}


# A flood fill: from start, adds every open cell in the area that can be
# walked to, a step up, down, left or right at a time, to reached.
static func _flood(reached: Dictionary, start: Vector2i, area: Rect2i, trees: Dictionary) -> void:
	reached[start] = true
	var waiting: Array[Vector2i] = [start]
	while not waiting.is_empty():
		var cell: Vector2i = waiting.pop_back()
		for side: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var next := cell + side
			if area.has_point(next) and not trees.has(next) and not reached.has(next):
				reached[next] = true
				waiting.append(next)


# Clears the wood painted by hand and grows the seed's instead, each tree an
# oak, a pine or a birch from a stream of its own.
func _plant_wood() -> void:
	var lane := {}
	for x in range(WOOD.position.x, WOOD.end.x):
		for y in range(WOOD.position.y, WOOD.end.y):
			var cell := Vector2i(x, y)
			_decor.erase_cell(cell)
			if _is_path(cell):
				lane[cell] = true
	var wood := grow_wood(Game.run_seed(), WOOD, WOOD_GATE, lane)
	var rng := Game.rng_for(0, "wood")
	for cell: Vector2i in wood["trees"]:
		_decor.set_cell(cell, TREE_SOURCE, Vector2i(rng.randi_range(0, TREE_KINDS - 1), 0))
	clearings.assign(wood["clearings"])


# Moves each place onto the lot dealt to it: the lot's marker stands where
# the place's top-left corner goes.
func _deal(places: Array[StringName], lots: Node2D, first_lots: int, rng: RandomNumberGenerator) -> void:
	var dealt := deal(places.size(), lots.get_child_count(), first_lots, rng)
	for i in places.size():
		var place := _places.get_node(NodePath(places[i])) as Node2D
		place.position = (lots.get_child(dealt[i]) as Node2D).position


# A path from the door's cell straight down until it meets a path, the lane
# or the street. set_cells_terrain_path chooses each cell's tile as the
# Line tool does, the cell it meets included, so the two join.
func _paint_path(start: Door) -> void:
	var cell := _ground.local_to_map(_ground.to_local(start.global_position))
	var cells: Array[Vector2i] = []
	while not _is_path(cell) and cells.size() < LONGEST_PATH:
		cells.append(cell)
		cell.y += 1
	cells.append(cell)
	_ground.set_cells_terrain_path(cells, PATH_SET, PATH)


func _is_path(cell: Vector2i) -> bool:
	var data := _ground.get_cell_tile_data(cell)
	return data != null and data.terrain_set == PATH_SET and data.terrain == PATH
```

**Why it works:** a `FastNoiseLite` gives every point a value from −1 to 1
that changes smoothly: two cells side by side get much the same value, so
where one gets a tree its neighbours mostly do too, and the wood grows in
clumps with clearings between them. Its `seed` is the week's seed, and
noise with the same seed and frequency gives the same values every time.
Rolling `randf()` for each cell instead would scatter single trees like
salt. A clump can wall off a clearing, though, so `_flood()` spreads out
from the wood's gate, where the lane comes in, a step up, down, left or
right at a time, and marks every open cell it reaches. Any open cell left
unmarked is in a clearing that can't be reached: `grow_wood()` cuts a way
from it towards the gate, taking out the trees in its path until it meets
ground already reached, and floods again from there. What's reached at
the end is `clearings`: step 21 puts the forage there.

| Noise setting | Here | Higher | Lower |
| --- | --- | --- | --- |
| `frequency` | 0.12 | smaller clumps, closer together | bigger clumps and clearings |
| `TREE_LEVEL` | 0.0 (half the cells) | fewer trees | more trees |

**Screenshot:** ![The Script editor with outside.gd open at grow_wood(): the FastNoiseLite made with the seed and the frequency, and the loop that puts a tree wherever the noise is above TREE_LEVEL](../../docs/img/09/step-20.png)

**Checkpoint:** press **F5** and start a week with the seed `MEADOW`.
Walk east along the lane, over the bridge and into the wood: the trees
stand in clumps of oak, pine and birch, with clearings between them, and
you can walk into every clearing. Return to the title and start a week
with the seed `BARLEY`: another wood. Continue the `MEADOW` week: the same
wood as before.

![The wood from the seed MEADOW at half size: east of the stream and the bridge, oaks, pines and birches stand in clumps with grassy clearings between them, and the lane ends at the wood's edge](../../docs/img/09/step-20-game.png)

![The wood from the seed BARLEY at half size: other clumps and clearings, a wide clearing opening off the lane's end](../../docs/img/09/step-20-game-barley.png)

**If it goes wrong:** *The trees stand alone, scattered like salt, with no
clumps.* `WOOD_FREQUENCY` is too high: at 1.2 instead of 0.12, the noise
changes so much from one cell to the next that neighbours have nothing in
common. Set it back to 0.12.

**Solution:** [solutions/step-20/](solutions/step-20/)

### Step 21: A seed for every day

**Goal:** give each day its own rolls: every morning 8 to 12 forage items
lie in the wood's clearings, and the hens lay, each from a stream of the
seed, the day and a name, so the same seed gives the same morning
whatever happened the day before.

**Nodes and settings:**

1. **The forage scene.** Open `egg.tscn` and choose **Scene > Save Scene
   As...** `scenes/forage.tscn`. Rename the root `Forage`, set the
   `Sprite`'s **Region** Rect to (80, 16, 16, 16), the blackberry, and the
   `Sound`'s **Stream** to `sfx_pickup.wav`. Drag `scripts/forage.gd`
   (below) onto the root's **Script**. `Reach`'s `used` stays connected
   to `_on_reach_used`, which `forage.gd` has too.
2. **Where it lies.** In `maps/outside.tscn`, add a **Node2D** `Forage`
   to `Outside`, with **Y Sort Enabled**, so each item sorts with the
   trees round it.

**Code:** replace `scripts/game.gd` with this. `start_day()` now moves the
day on before the hens lay, the eggs come from `rng_for(day(), "eggs")`,
and step 18's week generator, with its saved state, is gone:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the day and the time of
## day, the week's seed, what the farmer carries, and where they stand. An
## autoload, reached as Game.

## Emitted when the clock passes the hour: 7 at 07:00.
signal hour_changed(hour: int)
## Emitted when the clock reaches 24:00. It stands there until start_day().
signal day_ended
## Emitted when a new day starts at 06:00, with its number.
signal day_started(day: int)
## Emitted when what the farmer carries changes.
signal items_changed

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The minute of the day a day starts at: 06:00.
const DAY_START := 6 * 60
## What the farmer carries at the start of a week: seeds for the field.
const START_ITEMS := {"seeds_turnip": 6, "seeds_bean": 4, "seeds_pumpkin": 2}
## Game minutes that pass in one real second: an hour every 15 seconds.
const MINUTES_PER_SECOND := 4.0
## Midnight, the end of a day: the clock stops there until the next day.
const DAY_END := 24 * 60
## The days in a week. The fair is on the last.
const WEEK_DAYS := 7
## The hens in the yard.
const HENS := 3
## The fair: on the week's last day, from 09:00 until 18:00.
const FAIR_OPENS := 9 * 60
const FAIR_CLOSES := 18 * 60
## The longest seed the keyboard takes: letters, digits and spaces.
const SEED_LENGTH := 12
## The version of the outside's layout. Raise it whenever a change would
## deal one seed's places into other lots: a week saved before is then
## refused, not loaded onto a farm that has moved.
const LAYOUT_VERSION := 1
## The wood's forage this season, and how many lie out each morning.
const FORAGE: Array[String] = ["blackberry", "chamomile", "honeycomb"]
const FORAGE_LEAST := 8
const FORAGE_MOST := 12
## What the judge wants in the basket, and how many of each.
const FAIR_LIST := {"turnip": 2, "bean": 1, "egg": 1, "pumpkin": 1}

## True while a week is being played: the Farm sets it. On the title screen
## the clock stands still.
var running := false


func _ready() -> void:
	# Whoever gains an item says so on the bus; Game is the one that keeps
	# it. Events is an autoload too, so it exists by now, wherever it is in
	# the autoload list.
	Events.item_gained.connect(add_item)
	Saves.version = SAVE_VERSION
	# A new week: day 1 at 06:00, no seed yet, the first seeds in the bag,
	# outside by the farmhouse door ("spot" empty means the map's start).
	# "seed_text" is the seed as typed; "forage_taken" the numbers of the
	# forage picked up today.
	Saves.defaults = {"day": 1, "minute": DAY_START, "seed": 0, "seed_text": "",
			"layout_version": LAYOUT_VERSION, "items": START_ITEMS, "map": "outside", "spot": [], "facing": "down",
			"soil": {}, "eggs": {}, "forage_taken": []}


# The clock moves on by the real time since the last frame, whatever the
# frame rate. Game is an autoload, so pausing the tree stops it too.
func _process(delta: float) -> void:
	if running and minute() < DAY_END:
		set_minute(minute() + delta * MINUTES_PER_SECOND)


## The day of the week, 1 to 7.
func day() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("day", 1))


## The time of day in minutes since midnight: 390.0 is 06:30.
func minute() -> float:
	return float(Saves.state.get("minute", DAY_START))


## Sets the clock, and says so when that passes an hour or reaches midnight.
## The clock never goes past 24:00.
func set_minute(value: float) -> void:
	var before := minute()
	var after := minf(value, DAY_END)
	Saves.state["minute"] = after
	# Every hour passed is announced, even if one frame passes two.
	for hour in range(floori(before / 60.0) + 1, floori(after / 60.0) + 1):
		hour_changed.emit(hour)
	if before < DAY_END and after >= DAY_END:
		day_ended.emit()


## The next morning: the next day at 06:00. The crops grow overnight first;
## then the hens lay, and the wood has new forage, none of it taken yet.
func start_day() -> void:
	_grow_crops()
	Saves.state["day"] = day() + 1
	Saves.state["minute"] = float(DAY_START)
	_lay_eggs()
	Saves.state["forage_taken"] = []
	day_started.emit(day())


# Each hen lays an egg half the time, somewhere in the yard. The places are
# fractions of the yard, 0 to 1, so the yard's size is the hen house's
# business. Yesterday's eggs that weren't picked up are gone. The rolls
# come from the day's own "eggs" stream: nothing else moves them.
func _lay_eggs() -> void:
	var rng := rng_for(day(), "eggs")
	var laid := {}
	for hen in HENS:
		if rng.randf() < 0.5:
			laid[str(hen)] = [rng.randf(), rng.randf()]
	Saves.state["eggs"] = laid


## The numbers of this morning's forage that have been picked up. A loaded
## save holds them as floats, 2.0, so they're made whole numbers again.
func forage_taken() -> Array[int]:
	var taken: Array[int] = []
	for index: Variant in Saves.state.get("forage_taken", []):
		taken.append(int(index))
	return taken


## Records that a forage item, by its number this morning, was picked up.
func take_forage(index: int) -> void:
	var taken := forage_taken()
	taken.append(index)
	Saves.state["forage_taken"] = taken


## This morning's eggs still in the yard: the hen's number to where it lies.
func eggs() -> Dictionary:
	return Saves.state.get("eggs", {})


## Takes the egg a hen laid out of the yard.
func take_egg(hen: String) -> void:
	var left := eggs().duplicate()
	left.erase(hen)
	Saves.state["eggs"] = left


# The night: a watered crop grows a stage; one left dry two nights running
# wilts; a ready crop waits. Then every tile dries out.
func _grow_crops() -> void:
	var soil := _soil().duplicate(true)
	for key: String in soil:
		var data: Dictionary = soil[key]
		var crop_id := String(data.get("crop", ""))
		if crop_id != "" and not data.get("wilted", false) and int(data["stage"]) < crop(crop_id).days():
			if data.get("wet", false):
				data["stage"] = int(data["stage"]) + 1
				data["dry"] = 0
			else:
				data["dry"] = int(data.get("dry", 0)) + 1
				if data["dry"] >= 2:
					data["wilted"] = true
		data["wet"] = false
	Saves.state["soil"] = soil


## The week's seed: the same seed, the same week.
func run_seed() -> int:
	return int(Saves.state.get("seed", 0))


## The seed as the player typed it, for the pause menu: "" until one is set.
func seed_text() -> String:
	return String(Saves.state.get("seed_text", ""))


## Sets the week's seed from what the player typed. Nothing at all picks a
## number at random, from the global generator: the one roll that should
## be different every time.
func set_seed_text(typed: String) -> void:
	var text := typed.strip_edges()
	if text == "":
		text = str(randi() % 1000000)
	Saves.state["seed_text"] = text
	Saves.state["seed"] = seed_from_text(text)


## A generator of its own for one use on one day: the seed, the day and the
## use's name hashed together, so each use draws from a stream of its own
## and drawing more for one never moves another. Day 0 is for what lasts
## the whole week, such as the layout: rng_for(0, "layout").
func rng_for(day_number: int, stream: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_from_text("%d:%d:%s" % [run_seed(), day_number, stream])
	return rng


## Shuffles an array in place with the generator given. Array.shuffle()
## takes none: it draws from the global generator, so a week would come out
## differently every run. This is Fisher-Yates: from the last item back to
## the second, each swaps with one at or before it, which makes every order
## as likely as any other.
func shuffle(items: Array, rng: RandomNumberGenerator) -> void:
	for i in range(items.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var held: Variant = items[i]
		items[i] = items[j]
		items[j] = held


## True if the week was saved with this layout of the outside: a save from
## before the version changed would put its places somewhere else.
func layout_matches() -> bool:
	return int(Saves.state.get("layout_version", 0)) == LAYOUT_VERSION


## The number a seed's text stands for. Digits alone are that number, so a
## seed read off the pause menu can be typed back in; anything else is
## hashed in capitals, so "Meadow" and "MEADOW" are the same seed.
func seed_from_text(text: String) -> int:
	if text.is_valid_int():
		return text.to_int()
	# FNV-1a, 32 bits: a hash of our own, so a word shared between players
	# gives the same number in every version of Godot. It stays below 2^32,
	# a number the JSON save keeps exactly.
	var number := 2166136261
	for byte in text.to_upper().to_utf8_buffer():
		number = ((number ^ byte) * 16777619) & 0xFFFFFFFF
	return number


## How many of an item the farmer carries: count("seeds_bean").
func count(item: String) -> int:
	return int((Saves.state.get("items", START_ITEMS) as Dictionary).get(item, 0))


## Gives the farmer some of an item, or takes some away with a negative
## amount. An item the farmer has none of left is dropped from the list.
func add_item(item: String, amount: int) -> void:
	var items: Dictionary = (Saves.state.get("items", START_ITEMS) as Dictionary).duplicate()
	var left := count(item) + amount
	if left > 0:
		items[item] = left
	else:
		items.erase(item)
	Saves.state["items"] = items
	items_changed.emit()


## The fair's list: item to how many.
func fair_list() -> Dictionary:
	return FAIR_LIST


## True when the farmer carries everything on the fair's list.
func basket_full() -> bool:
	for item: String in fair_list():
		if count(item) < int(fair_list()[item]):
			return false
	return true


## True on the fair's day, from 09:00 until 18:00.
func fair_open() -> bool:
	return day() == WEEK_DAYS and minute() >= FAIR_OPENS and minute() < FAIR_CLOSES


## True once the fair has closed: 18:00 on the last day, or later.
func fair_over() -> bool:
	return day() > WEEK_DAYS or (day() == WEEK_DAYS and minute() >= FAIR_CLOSES)


## The map the farmer is on, by its scene's name: "outside".
func map() -> String:
	return str(Saves.state.get("map", "outside"))


## Records the map the farmer is on now.
func set_map(map_name: String) -> void:
	Saves.state["map"] = map_name


## True if the save says where the farmer stands; false for a new week,
## which starts at the map's start.
func has_spot() -> bool:
	return (Saves.state.get("spot", []) as Array).size() == 2


## Where the farmer stands on the map, in pixels.
func spot() -> Vector2:
	var at: Array = Saves.state.get("spot", [0, 0])
	return Vector2(float(at[0]), float(at[1]))


## The way the farmer faces: "down", "up", "right" or "left".
func facing() -> String:
	return str(Saves.state.get("facing", "down"))


## Records where the farmer stands and the way they face, so a save puts
## them back there.
func set_spot(at: Vector2, face: String) -> void:
	Saves.state["spot"] = [at.x, at.y]
	Saves.state["facing"] = face


## The time as a clock shows it: 390.0 is "06:30", 1440.0 "24:00".
func clock_text(minutes: float) -> String:
	var whole := floori(minutes + 0.001)
	return "%02d:%02d" % [floori(whole / 60.0), whole % 60]


## The field's tilled cells. The save keeps them as "x,y" keys, as JSON
## keys must be strings.
func tilled_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for key: String in _soil():
		var parts := key.split(",")
		cells.append(Vector2i(int(parts[0]), int(parts[1])))
	return cells


func is_tilled(cell: Vector2i) -> bool:
	return _soil().has(_key(cell))


## Records a field cell as tilled: dry, nothing planted.
func till(cell: Vector2i) -> void:
	_set_soil(cell, {"wet": false, "crop": "", "stage": 0, "dry": 0})


## The watered cells.
func wet_cells() -> Array[Vector2i]:
	return tilled_cells().filter(func(cell: Vector2i) -> bool: return is_wet(cell))


func is_wet(cell: Vector2i) -> bool:
	return bool(_soil_at(cell).get("wet", false))


## Waters a tilled cell.
func water(cell: Vector2i) -> void:
	var data := _soil_at(cell)
	data["wet"] = true
	_set_soil(cell, data)


## The crop planted in a cell, by id ("turnip"), or "" for none.
func crop_at(cell: Vector2i) -> String:
	return String(_soil_at(cell).get("crop", ""))


## How far the crop in a cell has grown: 0 for a seed.
func crop_stage(cell: Vector2i) -> int:
	return int(_soil_at(cell).get("stage", 0))


## True if the crop in a cell went dry too long.
func is_wilted(cell: Vector2i) -> bool:
	return bool(_soil_at(cell).get("wilted", false))


## True if the crop in a cell is ready to pick.
func is_ready(cell: Vector2i) -> bool:
	var crop_id := crop_at(cell)
	return crop_id != "" and not is_wilted(cell) and crop_stage(cell) >= crop(crop_id).days()


## Takes the crop out of a cell, picked or dug up: the soil stays tilled.
func clear_crop(cell: Vector2i) -> void:
	var data := _soil_at(cell)
	data["crop"] = ""
	data["stage"] = 0
	data["dry"] = 0
	data.erase("wilted")
	_set_soil(cell, data)


## Plants a crop, by id, in a tilled cell.
func plant(cell: Vector2i, crop_id: String) -> void:
	var data := _soil_at(cell)
	data["crop"] = crop_id
	data["stage"] = 0
	data["dry"] = 0
	_set_soil(cell, data)


## A crop's data, by id: data/crops/turnip.tres for "turnip".
func crop(crop_id: String) -> CropData:
	return load("res://data/crops/%s.tres" % crop_id) as CropData


func _soil() -> Dictionary:
	return Saves.state.get("soil", {})


# One cell's soil, a copy to change and give back to _set_soil.
func _soil_at(cell: Vector2i) -> Dictionary:
	return (_soil().get(_key(cell), {}) as Dictionary).duplicate()


# Saves.state's dictionaries are never changed in place: a copy is changed
# and put back, so a dictionary from the save (or from defaults) stays as
# it was until this line.
func _set_soil(cell: Vector2i, data: Dictionary) -> void:
	var soil := _soil().duplicate(true)
	soil[_key(cell)] = data
	Saves.state["soil"] = soil


func _key(cell: Vector2i) -> String:
	return "%d,%d" % [cell.x, cell.y]
```

Make `scripts/forage.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## Something to forage in the wood, put there this morning by the seed.
## Interact picks it up.

## Each forage item's picture on items.png.
const ICONS := {"blackberry": Rect2(80, 16, 16, 16), "chamomile": Rect2(96, 16, 16, 16),
		"honeycomb": Rect2(112, 16, 16, 16)}

## What it is, by item id: "blackberry". Set before it joins the tree.
var item := ""
## Its number among this morning's forage: how Game remembers it was taken.
var index := 0

@onready var _sprite: Sprite2D = $Sprite
@onready var _sound: AudioStreamPlayer2D = $Sound


func _ready() -> void:
	_sprite.region_rect = ICONS[item]


# Connected in the Node dock: the Reach's used.
func _on_reach_used() -> void:
	Game.take_forage(index)
	Events.item_gained.emit(item, 1)
	# Gone at once, but freed only once its sound has played.
	hide()
	($Reach as Area2D).set_deferred(&"monitoring", false)
	_sound.play()
	await _sound.finished
	queue_free()
```

Replace `scripts/outside.gd` with this. `_spread_forage()` and
`_in_sight()` are new:

```gdscript
# SPDX-License-Identifier: MIT
extends Map
## The outside: the farm, the wood and the village. The week's seed deals the
## places into the lots, the same way every time for one seed, and a dirt
## path is painted from each door down to the lane or the street. The seed
## grows the wood too, from noise, and each morning the day's own stream
## puts forage in its clearings. Only the seed is saved, with what was
## picked up today: Continue builds the same farm, wood and forage again.

## How many of the farm's lots, the first ones, lie beside the lane. The
## farmhouse always gets one of them.
const LANE_LOTS := 4
## The places dealt into the farm's lots, the farmhouse first, and into the
## village's, by their names in Places.
const FARM_PLACES: Array[StringName] = [&"Farmhouse", &"Field", &"HenHouse", &"Well", &"Pond", &"ForecastBoard"]
const VILLAGE_PLACES: Array[StringName] = [&"Church", &"NeighbourHouse", &"Stall"]
## The TileSet's path terrain: terrain set 0, terrain 0.
const PATH_SET := 0
const PATH := 0
## The longest path from a door to the lane, in cells.
const LONGEST_PATH := 8
## The wood: every cell east of the stream. The lane comes in at the gate.
const WOOD := Rect2i(42, 0, 22, 48)
const WOOD_GATE := Vector2i(42, 16)
## The noise's frequency: lower makes bigger clumps and clearings. Cells
## where the noise is above TREE_LEVEL get a tree; it runs from -1 to 1.
const WOOD_FREQUENCY := 0.12
const TREE_LEVEL := 0.0
## The trees sheet's source in the TileSet, and its three trees: oak, pine
## and birch (the bush, stump, rock and log after them stay for decoration).
const TREE_SOURCE := 2
const TREE_KINDS := 3

## The forage scene, one per item lying in the wood.
const FORAGE_SCENE := preload("res://scenes/forage.tscn")

## The wood's cells the farmer can walk to, once the wood has grown: where
## the forage and the chests go. Empty in a week without a seed.
var clearings: Array[Vector2i] = []

@onready var _ground: TileMapLayer = $Ground
@onready var _decor: TileMapLayer = $Decor
@onready var _places: Node2D = $Places
@onready var _farm_lots: Node2D = $FarmLots
@onready var _village_lots: Node2D = $VillageLots
@onready var _forage: Node2D = $Forage


func _ready() -> void:
	# A week without a seed (this scene run on its own with F6, or a test)
	# keeps the places where you put them by hand.
	if Game.seed_text() != "":
		var rng := Game.rng_for(0, "layout")
		_deal(FARM_PLACES, _farm_lots, LANE_LOTS, rng)
		_deal(VILLAGE_PLACES, _village_lots, 0, rng)
		_plant_wood()
		_spread_forage()
	for found: Door in find_children("*", "Door", true, false):
		_paint_path(found)
	# Map's _ready finds the doors and reaches, wherever they now stand.
	super()


## Which lot each place gets, by number: one lot each out of lot_count,
## never two the same. With first_lots above 0, the first place gets one
## of the first first_lots lots, and the others share what is left.
static func deal(place_count: int, lot_count: int, first_lots: int, rng: RandomNumberGenerator) -> Array[int]:
	var left: Array[int] = []
	left.assign(range(lot_count))
	var picked: Array[int] = []
	if first_lots > 0:
		var first := rng.randi_range(0, first_lots - 1)
		picked.append(first)
		left.erase(first)
	Game.shuffle(left, rng)
	for lot in left:
		if picked.size() == place_count:
			break
		picked.append(lot)
	return picked


## Grows a wood from a seed, in an area: a tree wherever the noise is high,
## except on the cells in keep_open (the lane). A flood fill from the gate
## finds every open cell the farmer can walk to; from any it can't reach,
## a way is cut through the trees towards the gate. Returns the trees and
## the reachable cells, as {"trees": [...], "clearings": [...]}.
static func grow_wood(seed_number: int, area: Rect2i, gate: Vector2i, keep_open: Dictionary) -> Dictionary:
	# Noise changes smoothly from cell to cell, so neighbours get much the
	# same value: trees grow in clumps, with clearings between them. A roll
	# per cell would scatter them like salt.
	var noise := FastNoiseLite.new()
	noise.seed = seed_number
	noise.frequency = WOOD_FREQUENCY
	var trees := {}
	for x in range(area.position.x, area.end.x):
		for y in range(area.position.y, area.end.y):
			var cell := Vector2i(x, y)
			if not keep_open.has(cell) and noise.get_noise_2d(x, y) > TREE_LEVEL:
				trees[cell] = true
	var reached := {}
	_flood(reached, gate, area, trees)
	for x in range(area.position.x, area.end.x):
		for y in range(area.position.y, area.end.y):
			var cell := Vector2i(x, y)
			if trees.has(cell) or reached.has(cell):
				continue
			# A clearing the farmer can't reach: cut a way from it, across
			# towards the gate and then up or down, until it meets ground
			# already reached. Then the clearing and the way join the rest.
			var step := cell
			while not reached.has(step):
				trees.erase(step)
				if step.x != gate.x:
					step.x += signi(gate.x - step.x)
				else:
					step.y += signi(gate.y - step.y)
			_flood(reached, cell, area, trees)
	return {"trees": trees.keys(), "clearings": reached.keys()}


# A flood fill: from start, adds every open cell in the area that can be
# walked to, a step up, down, left or right at a time, to reached.
static func _flood(reached: Dictionary, start: Vector2i, area: Rect2i, trees: Dictionary) -> void:
	reached[start] = true
	var waiting: Array[Vector2i] = [start]
	while not waiting.is_empty():
		var cell: Vector2i = waiting.pop_back()
		for side: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var next := cell + side
			if area.has_point(next) and not trees.has(next) and not reached.has(next):
				reached[next] = true
				waiting.append(next)


# Clears the wood painted by hand and grows the seed's instead, each tree an
# oak, a pine or a birch from a stream of its own.
func _plant_wood() -> void:
	var lane := {}
	for x in range(WOOD.position.x, WOOD.end.x):
		for y in range(WOOD.position.y, WOOD.end.y):
			var cell := Vector2i(x, y)
			_decor.erase_cell(cell)
			if _is_path(cell):
				lane[cell] = true
	var wood := grow_wood(Game.run_seed(), WOOD, WOOD_GATE, lane)
	var rng := Game.rng_for(0, "wood")
	for cell: Vector2i in wood["trees"]:
		_decor.set_cell(cell, TREE_SOURCE, Vector2i(rng.randi_range(0, TREE_KINDS - 1), 0))
	clearings.assign(wood["clearings"])


# This morning's forage, from the day's "forage" stream: 8 to 12 items, each
# on a clearing cell of its own, none twice. The cells are shuffled and the
# first ones taken. An item picked up today is still drawn, so the ones
# after it keep their places and kinds, but isn't put out again.
func _spread_forage() -> void:
	var rng := Game.rng_for(Game.day(), "forage")
	var cells := clearings.filter(_in_sight)
	Game.shuffle(cells, rng)
	var taken := Game.forage_taken()
	for index in rng.randi_range(Game.FORAGE_LEAST, Game.FORAGE_MOST):
		var item := Game.FORAGE[rng.randi_range(0, Game.FORAGE.size() - 1)]
		if index in taken:
			continue
		var forage := FORAGE_SCENE.instantiate()
		forage.set(&"item", item)
		forage.set(&"index", index)
		forage.position = _ground.map_to_local(cells[index])
		_forage.add_child(forage)


# True for a clearing cell where forage can be seen: off the lane, and with
# no tree in the two rows below it, whose leaves would hide it.
func _in_sight(cell: Vector2i) -> bool:
	if _is_path(cell):
		return false
	for x in range(cell.x - 1, cell.x + 2):
		for y in range(cell.y + 1, cell.y + 3):
			if _decor.get_cell_source_id(Vector2i(x, y)) != -1:
				return false
	return true


# Moves each place onto the lot dealt to it: the lot's marker stands where
# the place's top-left corner goes.
func _deal(places: Array[StringName], lots: Node2D, first_lots: int, rng: RandomNumberGenerator) -> void:
	var dealt := deal(places.size(), lots.get_child_count(), first_lots, rng)
	for i in places.size():
		var place := _places.get_node(NodePath(places[i])) as Node2D
		place.position = (lots.get_child(dealt[i]) as Node2D).position


# A path from the door's cell straight down until it meets a path, the lane
# or the street. set_cells_terrain_path chooses each cell's tile as the
# Line tool does, the cell it meets included, so the two join.
func _paint_path(start: Door) -> void:
	var cell := _ground.local_to_map(_ground.to_local(start.global_position))
	var cells: Array[Vector2i] = []
	while not _is_path(cell) and cells.size() < LONGEST_PATH:
		cells.append(cell)
		cell.y += 1
	cells.append(cell)
	_ground.set_cells_terrain_path(cells, PATH_SET, PATH)


func _is_path(cell: Vector2i) -> bool:
	var data := _ground.get_cell_tile_data(cell)
	return data != null and data.terrain_set == PATH_SET and data.terrain == PATH
```

And replace `scripts/hud.gd` with this. The bag shows the three forage
items too:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The farm's heads-up display, drawn over the map: the clock, the week as
## seven boxes with the fair on the last, the fair's basket, the tool bar,
## and the bag with what the farmer has gathered.

const ICONS := preload("res://assets/ui/hud_icons.png")
## Where each kind of day box is on the icon sheet.
const DAY_BOX := Rect2(32, 16, 16, 16)
const DAY_PAST := Rect2(48, 16, 16, 16)
const DAY_TODAY := Rect2(64, 16, 16, 16)
const DAY_FAIR := Rect2(80, 16, 16, 16)
const RINGS := preload("res://assets/ui/hud_rings.png")
const SLOT := Rect2(0, 0, 24, 24)
const SLOT_SELECTED := Rect2(24, 0, 24, 24)
const ITEMS := preload("res://assets/art/items.png")
## Each tool's icon on items.png.
const TOOL_ICONS := {"hoe": Rect2(96, 32, 16, 16), "can": Rect2(112, 32, 16, 16),
		"seeds_turnip": Rect2(64, 0, 16, 16), "seeds_bean": Rect2(80, 0, 16, 16),
		"seeds_pumpkin": Rect2(96, 0, 16, 16)}
## What the bag shows, and each item's icon on items.png.
const PRODUCE_ICONS := {"turnip": Rect2(0, 0, 16, 16), "bean": Rect2(16, 0, 16, 16),
		"pumpkin": Rect2(32, 0, 16, 16), "egg": Rect2(48, 0, 16, 16),
		"blackberry": Rect2(80, 16, 16, 16), "chamomile": Rect2(96, 16, 16, 16),
		"honeycomb": Rect2(112, 16, 16, 16)}
## The basket and the tick on hud_icons.png.
const BASKET := Rect2(96, 16, 16, 16)
const TICK := Rect2(112, 16, 16, 16)
## The clock's sun and moon.
const CLOCK_DAY := Rect2(0, 16, 16, 16)
const CLOCK_NIGHT := Rect2(16, 16, 16, 16)

@onready var _time: Label = $Clock/Row/Time
@onready var _clock_icon: AtlasTexture = ($Clock/Row/Icon as TextureRect).texture
@onready var _day: Label = $Week/Row/Day
@onready var _days: HBoxContainer = $Week/Row/Days
@onready var _tools: HBoxContainer = $Tools
@onready var _bag: PanelContainer = $Bag
@onready var _bag_row: HBoxContainer = $Bag/Row
@onready var _basket_row: HBoxContainer = $Basket/Row


func _ready() -> void:
	# One box a day, made here rather than drawn seven times in the scene.
	for i in Game.WEEK_DAYS:
		var box := TextureRect.new()
		box.texture = _icon(ICONS, DAY_BOX)
		_days.add_child(box)
	Game.day_started.connect(show_day)
	show_day(Game.day())
	for tool in Farmer.TOOLS:
		_tools.add_child(_make_slot(tool))
	Game.items_changed.connect(_show_counts)
	show_tool(Farmer.TOOLS[0])
	_show_counts()


# Every frame, the clock shows the time Game keeps, with a moon at night.
# The HUD pauses with the game, and so does the clock.
func _process(_delta: float) -> void:
	_time.text = Game.clock_text(Game.minute())
	_clock_icon.region = CLOCK_NIGHT if NightLight.is_night(Game.minute()) else CLOCK_DAY


## Shows the week with this day as today: the days gone crossed off, and the
## fair's rosette on the last until it comes.
func show_day(day: int) -> void:
	_day.text = "Day %d" % day
	for i in _days.get_child_count():
		var box_day := i + 1
		var region := DAY_BOX
		if box_day < day:
			region = DAY_PAST
		elif box_day == day:
			region = DAY_TODAY
		elif box_day == Game.WEEK_DAYS:
			region = DAY_FAIR
		((_days.get_child(i) as TextureRect).texture as AtlasTexture).region = region


## Rings the tool in hand on the tool bar.
func show_tool(tool: String) -> void:
	for slot: TextureRect in _tools.get_children():
		(slot.texture as AtlasTexture).region = SLOT_SELECTED if slot.name == tool else SLOT


# One slot of the tool bar: a ring, the tool's icon in it and, for seeds,
# how many are left. The slot is named after its tool.
func _make_slot(tool: String) -> TextureRect:
	var slot := TextureRect.new()
	slot.name = tool
	slot.texture = _icon(RINGS, SLOT)
	var icon := TextureRect.new()
	icon.texture = _icon(ITEMS, TOOL_ICONS[tool])
	icon.position = Vector2(4, 4)
	slot.add_child(icon)
	if tool.begins_with("seeds_"):
		var count := Label.new()
		count.name = "Count"
		count.position = Vector2(8, 10)
		count.size = Vector2(13, 14)
		count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		slot.add_child(count)
	return slot


# Called whenever what the farmer carries changes: the seed counts on the
# tool bar, and the bag, which lists each gathered item the farmer has.
func _show_counts() -> void:
	for slot in _tools.get_children():
		var count := slot.get_node_or_null("Count") as Label
		if count != null:
			count.text = str(Game.count(slot.name))
	for old in _bag_row.get_children():
		old.free()
	for item: String in PRODUCE_ICONS:
		if Game.count(item) > 0:
			var icon := TextureRect.new()
			icon.name = item
			icon.texture = _icon(ITEMS, PRODUCE_ICONS[item])
			_bag_row.add_child(icon)
			var count := Label.new()
			count.name = item + "_count"
			count.text = str(Game.count(item))
			_bag_row.add_child(count)
	# An empty bag isn't shown.
	_bag.visible = _bag_row.get_child_count() > 0
	_show_basket()


# The fair's list: each item with how many the farmer has of how many the
# judge wants, or a tick once there are enough.
func _show_basket() -> void:
	for old in _basket_row.get_children():
		old.free()
	var basket := TextureRect.new()
	basket.texture = _icon(ICONS, BASKET)
	_basket_row.add_child(basket)
	var wanted := Game.fair_list()
	for item: String in wanted:
		var icon := TextureRect.new()
		icon.texture = _icon(ITEMS, PRODUCE_ICONS[item])
		_basket_row.add_child(icon)
		var need := int(wanted[item])
		if Game.count(item) >= need:
			var tick := TextureRect.new()
			tick.name = item + "_tick"
			tick.texture = _icon(ICONS, TICK)
			_basket_row.add_child(tick)
		else:
			var count := Label.new()
			count.name = item + "_count"
			count.text = "%d/%d" % [Game.count(item), need]
			_basket_row.add_child(count)


# A picture cut from a sheet: an AtlasTexture of its region.
func _icon(sheet: Texture2D, region: Rect2) -> AtlasTexture:
	var icon := AtlasTexture.new()
	icon.atlas = sheet
	icon.region = region
	return icon
```

**Why it works:** step 18's one generator for the week worked while only
the eggs drew from it, and only once a morning. Add the forage to it and
every roll depends on every roll before it: pick up a blackberry today,
the game draws one less tomorrow, and every egg and mushroom after that
moves. `rng_for(day, name)` gives each use on each day a generator of its
own, made from the seed, the day and the name hashed together: nothing
drawn today changes tomorrow's, and the forage never moves the eggs. A
stream also needs no saved state: Continue makes it again from the same
three things. What the player did is saved instead: `forage_taken` holds
the numbers of this morning's items picked up. `_spread_forage()` still
draws every item, taken or not, so the ones after a taken item keep
their places and kinds; it just doesn't put a taken one out.

| Roll | Stream | The same when |
| --- | --- | --- |
| Where the places go | `rng_for(0, "layout")` | all week |
| The trees' kinds | `rng_for(0, "wood")` | all week |
| The forage | `rng_for(day, "forage")` | all day, whatever happened before |
| The eggs | `rng_for(day, "eggs")` | all day, whatever happened before |

**Screenshot:** ![forage.tscn: Sprite and Reach boxed in the Scene dock, the blackberry inside the reach's circle in the 2D view, and in the Node dock's Signals tab Reach's used, connected to _on_reach_used, boxed](../../docs/img/09/step-21.png)

**Checkpoint:** press **F5** and start a week with the seed `MEADOW`.

1. Walk into the wood: berries, chamomile and honeycomb lie in the
   clearings, never under a tree. Press **E** by one: it goes into the
   bag at the top left.
2. Note where three or four of them lie, then save, return to the title
   and continue: the ones you picked are still gone, the others where
   they were.
3. Sleep, and look again on day 2: a new set. Start another `MEADOW`
   week, pick nothing on day 1, and sleep: day 2's forage lies exactly
   where it did before.

![Day 1, 10:00, in the wood with the seed MEADOW: the farmer stands in a clearing facing a bunch of blackberries, with chamomile and more blackberries in the clearings below](../../docs/img/09/step-21-game.png)

![The same clearing a minute later with three blackberries picked up, the one by the farmer among them: the bag panel at the top left shows a blackberry and 3](../../docs/img/09/step-21-game-bag.png)

**If it goes wrong:** *After picking up one item, the others have changed
kind when you come back out of a house: a blackberry is now chamomile.*
`_spread_forage()` skips the roll for a taken item. The `continue` must
come after the item's kind is drawn, not before, so every item draws the
same numbers whether it was taken or not.

**Solution:** [solutions/step-21/](solutions/step-21/)

### Step 22: Weighted tables as Resources

**Goal:** draw the forage from a table in which every item has a weight,
kept as Resources you edit in the Inspector, which shows each line's
chance as a percentage while you type.

**Nodes and settings:**

1. **Three scripts first.** Make `scripts/item_data.gd`,
   `scripts/loot_entry.gd` and `scripts/loot_table.gd` (below) and save
   them: their `class_name`s must exist before the Inspector can make
   resources of them.
2. **The items.** Make a folder `data/items`. Right-click it, choose
   **Create New > Resource...**, pick **ItemData** and save it as
   `blackberry.tres`. In the Inspector set **ID** `blackberry` and
   **Display Name** `Blackberry`; on **Icon** choose **New AtlasTexture**,
   click it open, drag `assets/art/items.png` onto its **Atlas** and set
   **Region** to (80, 16, 16, 16). Make the rest the same way (select
   `blackberry.tres` in the FileSystem dock, **Ctrl+D**, and change the
   copy's ID, name and region). The file name is always the ID:
   `ItemData.find()` loads `data/items/<id>.tres`.

   | ID | Display Name | Region x, y | | ID | Display Name | Region x, y |
   | --- | --- | --- | --- | --- | --- | --- |
   | `turnip` | Turnip | 0, 0 | | `honeycomb` | Honeycomb | 112, 16 |
   | `bean` | Bean | 16, 0 | | `wild_leek` | Wild leek | 48, 16 |
   | `pumpkin` | Pumpkin | 32, 0 | | `primrose` | Primrose | 64, 16 |
   | `egg` | Egg | 48, 0 | | `morel` | Morel | 32, 16 |
   | `golden_acorn` | Golden acorn | 16, 16 | | `chestnut` | Chestnut | 0, 32 |
   | `blackberry` | Blackberry | 80, 16 | | `rosehip` | Rosehip | 32, 32 |
   | `chamomile` | Chamomile | 96, 16 | | `porcini` | Porcini | 16, 32 |
   | `holly` | Holly | 48, 32 | | `pine_cone` | Pine cone | 80, 32 |
   | `snow_root` | Snow root | 64, 32 | | | | |

   Every region is 16 x 16. The seeds get no ItemData: the tool bar shows
   them, and the bag leaves out anything without one.
3. **The tables.** Make a folder `data/loot`, and in it a **LootTable**
   resource, `forage_summer.tres`. Set **Entries**' **Size** to 4; on each
   new line choose **New LootEntry**, click it open, drag an item's
   `.tres` onto **Item** and type its **Weight** (leave **Least** and
   **Most** at 1). The **Chance** group under the entries fills in as you
   go. Then the other three seasons, with the same golden acorn on the
   last line:

   | Table | Weight 12 | Weight 8 | Weight 4 | Weight 1 |
   | --- | --- | --- | --- | --- |
   | `forage_spring.tres` | `wild_leek` | `primrose` | `morel` | `golden_acorn` |
   | `forage_summer.tres` | `blackberry` | `chamomile` | `honeycomb` | `golden_acorn` |
   | `forage_autumn.tres` | `chestnut` | `rosehip` | `porcini` | `golden_acorn` |
   | `forage_winter.tres` | `holly` | `pine_cone` | `snow_root` | `golden_acorn` |

4. **The forage's picture.** In `forage.tscn`, select `Sprite`, clear its
   **Texture** (the script gives it the item's icon) and untick **Region
   > Enabled**.

**Code:** make `scripts/item_data.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name ItemData
extends Resource
## One kind of item, as data: what the save calls it, what the player reads,
## and its picture. Every item the bag can show has one, in data/items/,
## saved under its id: data/items/blackberry.tres.

const FOLDER := "res://data/items/"

## The item's name in the save and on the bus: "blackberry".
@export var id := ""
## What the player reads: "Blackberry".
@export var display_name := ""
## Its picture: an AtlasTexture cut from items.png.
@export var icon: Texture2D


## The ItemData for an item id, or null for an item that has none (the
## tools and the seeds, which the tool bar shows).
static func find(item_id: String) -> ItemData:
	var path := FOLDER + item_id + ".tres"
	if not ResourceLoader.exists(path):
		return null
	return load(path) as ItemData
```

Make `scripts/loot_entry.gd`:

```gdscript
# SPDX-License-Identifier: MIT
@tool
class_name LootEntry
extends Resource
## One line of a LootTable: an item, how often it comes up against the
## other lines, and how many of it come at once. @tool so that the table
## can show the chances in the Inspector while you edit the weights.

## What comes out.
@export var item: ItemData:
	set(value):
		item = value
		emit_changed()
## How often, against the other lines' weights: 2 comes up twice as often
## as 1, and 0 never.
@export_range(0.0, 100.0, 0.5) var weight := 1.0:
	set(value):
		weight = value
		emit_changed()
## How many at once: a whole number from least to most.
@export_range(1, 99) var least := 1
@export_range(1, 99) var most := 1
```

Make `scripts/loot_table.gd`:

```gdscript
# SPDX-License-Identifier: MIT
@tool
class_name LootTable
extends Resource
## A table to draw items from, each line with a weight: a Resource made and
## edited in the Inspector, which shows each line's chance as a percentage
## under Chance. roll() draws a line with the generator it is given, so a
## seeded generator gives the same draws every time.

## The lines. Change a weight and the chances below update at once.
@export var entries: Array[LootEntry] = []:
	set(value):
		for old in entries:
			if old != null and old.changed.is_connected(_on_entry_changed):
				old.changed.disconnect(_on_entry_changed)
		entries = value
		for entry in entries:
			if entry != null:
				entry.changed.connect(_on_entry_changed)
		_on_entry_changed()


## Draws a line and how many of its item come: {"item": ItemData, "count": 2}.
## Empty when nothing can come up (no lines, or every weight 0).
func roll(rng: RandomNumberGenerator) -> Dictionary:
	# rand_weighted() prints an error for an empty list, so no lines is
	# answered first.
	if entries.is_empty():
		return {}
	var index := rng.rand_weighted(weights())
	if index < 0:
		return {}
	var entry := entries[index]
	return {"item": entry.item, "count": rng.randi_range(entry.least, entry.most)}


## Each line's weight, in order: what rand_weighted() takes.
func weights() -> PackedFloat32Array:
	var all := PackedFloat32Array()
	for entry in entries:
		all.append(entry.weight if entry != null else 0.0)
	return all


## A line's chance of coming up in one roll, from 0 to 100.
func chance(index: int) -> float:
	var total := 0.0
	for weight in weights():
		total += weight
	if total <= 0.0:
		return 0.0
	return weights()[index] / total * 100.0


# Extra properties for the Inspector only: a Chance group with one line per
# entry, read-only and never saved (no PROPERTY_USAGE_STORAGE).
func _get_property_list() -> Array[Dictionary]:
	var list: Array[Dictionary] = [{"name": "Chance", "type": TYPE_NIL,
			"usage": PROPERTY_USAGE_GROUP, "hint_string": "chance_"}]
	for index in entries.size():
		list.append({"name": _chance_name(index), "type": TYPE_STRING,
				"usage": PROPERTY_USAGE_EDITOR | PROPERTY_USAGE_READ_ONLY})
	return list


# What the Inspector reads for those properties: "48.0 %".
func _get(property: StringName) -> Variant:
	for index in entries.size():
		if property == _chance_name(index):
			return "%.1f %%" % chance(index)
	return null


# chance_blackberry, or chance_3 for a line with no item yet.
func _chance_name(index: int) -> StringName:
	var entry := entries[index]
	if entry == null or entry.item == null or entry.item.id == "":
		return StringName("chance_%d" % index)
	return StringName("chance_" + entry.item.id)


func _on_entry_changed() -> void:
	notify_property_list_changed()
	emit_changed()
```

Replace `scripts/game.gd` with this. `FORAGE` is now the summer table,
and `carried()` lists what the farmer has:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the day and the time of
## day, the week's seed, what the farmer carries, and where they stand. An
## autoload, reached as Game.

## Emitted when the clock passes the hour: 7 at 07:00.
signal hour_changed(hour: int)
## Emitted when the clock reaches 24:00. It stands there until start_day().
signal day_ended
## Emitted when a new day starts at 06:00, with its number.
signal day_started(day: int)
## Emitted when what the farmer carries changes.
signal items_changed

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The minute of the day a day starts at: 06:00.
const DAY_START := 6 * 60
## What the farmer carries at the start of a week: seeds for the field.
const START_ITEMS := {"seeds_turnip": 6, "seeds_bean": 4, "seeds_pumpkin": 2}
## Game minutes that pass in one real second: an hour every 15 seconds.
const MINUTES_PER_SECOND := 4.0
## Midnight, the end of a day: the clock stops there until the next day.
const DAY_END := 24 * 60
## The days in a week. The fair is on the last.
const WEEK_DAYS := 7
## The hens in the yard.
const HENS := 3
## The fair: on the week's last day, from 09:00 until 18:00.
const FAIR_OPENS := 9 * 60
const FAIR_CLOSES := 18 * 60
## The longest seed the keyboard takes: letters, digits and spaces.
const SEED_LENGTH := 12
## The version of the outside's layout. Raise it whenever a change would
## deal one seed's places into other lots: a week saved before is then
## refused, not loaded onto a farm that has moved.
const LAYOUT_VERSION := 1
## The wood's forage: summer's table (step 26 lets the seed pick the
## season), and how many lie out each morning.
const FORAGE: LootTable = preload("res://data/loot/forage_summer.tres")
const FORAGE_LEAST := 8
const FORAGE_MOST := 12
## What the judge wants in the basket, and how many of each.
const FAIR_LIST := {"turnip": 2, "bean": 1, "egg": 1, "pumpkin": 1}

## True while a week is being played: the Farm sets it. On the title screen
## the clock stands still.
var running := false


func _ready() -> void:
	# Whoever gains an item says so on the bus; Game is the one that keeps
	# it. Events is an autoload too, so it exists by now, wherever it is in
	# the autoload list.
	Events.item_gained.connect(add_item)
	Saves.version = SAVE_VERSION
	# A new week: day 1 at 06:00, no seed yet, the first seeds in the bag,
	# outside by the farmhouse door ("spot" empty means the map's start).
	# "seed_text" is the seed as typed; "forage_taken" the numbers of the
	# forage picked up today.
	Saves.defaults = {"day": 1, "minute": DAY_START, "seed": 0, "seed_text": "",
			"layout_version": LAYOUT_VERSION, "items": START_ITEMS, "map": "outside", "spot": [], "facing": "down",
			"soil": {}, "eggs": {}, "forage_taken": []}


# The clock moves on by the real time since the last frame, whatever the
# frame rate. Game is an autoload, so pausing the tree stops it too.
func _process(delta: float) -> void:
	if running and minute() < DAY_END:
		set_minute(minute() + delta * MINUTES_PER_SECOND)


## The day of the week, 1 to 7.
func day() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("day", 1))


## The time of day in minutes since midnight: 390.0 is 06:30.
func minute() -> float:
	return float(Saves.state.get("minute", DAY_START))


## Sets the clock, and says so when that passes an hour or reaches midnight.
## The clock never goes past 24:00.
func set_minute(value: float) -> void:
	var before := minute()
	var after := minf(value, DAY_END)
	Saves.state["minute"] = after
	# Every hour passed is announced, even if one frame passes two.
	for hour in range(floori(before / 60.0) + 1, floori(after / 60.0) + 1):
		hour_changed.emit(hour)
	if before < DAY_END and after >= DAY_END:
		day_ended.emit()


## The next morning: the next day at 06:00. The crops grow overnight first;
## then the hens lay, and the wood has new forage, none of it taken yet.
func start_day() -> void:
	_grow_crops()
	Saves.state["day"] = day() + 1
	Saves.state["minute"] = float(DAY_START)
	_lay_eggs()
	Saves.state["forage_taken"] = []
	day_started.emit(day())


# Each hen lays an egg half the time, somewhere in the yard. The places are
# fractions of the yard, 0 to 1, so the yard's size is the hen house's
# business. Yesterday's eggs that weren't picked up are gone. The rolls
# come from the day's own "eggs" stream: nothing else moves them.
func _lay_eggs() -> void:
	var rng := rng_for(day(), "eggs")
	var laid := {}
	for hen in HENS:
		if rng.randf() < 0.5:
			laid[str(hen)] = [rng.randf(), rng.randf()]
	Saves.state["eggs"] = laid


## The numbers of this morning's forage that have been picked up. A loaded
## save holds them as floats, 2.0, so they're made whole numbers again.
func forage_taken() -> Array[int]:
	var taken: Array[int] = []
	for index: Variant in Saves.state.get("forage_taken", []):
		taken.append(int(index))
	return taken


## Records that a forage item, by its number this morning, was picked up.
func take_forage(index: int) -> void:
	var taken := forage_taken()
	taken.append(index)
	Saves.state["forage_taken"] = taken


## This morning's eggs still in the yard: the hen's number to where it lies.
func eggs() -> Dictionary:
	return Saves.state.get("eggs", {})


## Takes the egg a hen laid out of the yard.
func take_egg(hen: String) -> void:
	var left := eggs().duplicate()
	left.erase(hen)
	Saves.state["eggs"] = left


# The night: a watered crop grows a stage; one left dry two nights running
# wilts; a ready crop waits. Then every tile dries out.
func _grow_crops() -> void:
	var soil := _soil().duplicate(true)
	for key: String in soil:
		var data: Dictionary = soil[key]
		var crop_id := String(data.get("crop", ""))
		if crop_id != "" and not data.get("wilted", false) and int(data["stage"]) < crop(crop_id).days():
			if data.get("wet", false):
				data["stage"] = int(data["stage"]) + 1
				data["dry"] = 0
			else:
				data["dry"] = int(data.get("dry", 0)) + 1
				if data["dry"] >= 2:
					data["wilted"] = true
		data["wet"] = false
	Saves.state["soil"] = soil


## The week's seed: the same seed, the same week.
func run_seed() -> int:
	return int(Saves.state.get("seed", 0))


## The seed as the player typed it, for the pause menu: "" until one is set.
func seed_text() -> String:
	return String(Saves.state.get("seed_text", ""))


## Sets the week's seed from what the player typed. Nothing at all picks a
## number at random, from the global generator: the one roll that should
## be different every time.
func set_seed_text(typed: String) -> void:
	var text := typed.strip_edges()
	if text == "":
		text = str(randi() % 1000000)
	Saves.state["seed_text"] = text
	Saves.state["seed"] = seed_from_text(text)


## A generator of its own for one use on one day: the seed, the day and the
## use's name hashed together, so each use draws from a stream of its own
## and drawing more for one never moves another. Day 0 is for what lasts
## the whole week, such as the layout: rng_for(0, "layout").
func rng_for(day_number: int, stream: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_from_text("%d:%d:%s" % [run_seed(), day_number, stream])
	return rng


## Shuffles an array in place with the generator given. Array.shuffle()
## takes none: it draws from the global generator, so a week would come out
## differently every run. This is Fisher-Yates: from the last item back to
## the second, each swaps with one at or before it, which makes every order
## as likely as any other.
func shuffle(items: Array, rng: RandomNumberGenerator) -> void:
	for i in range(items.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var held: Variant = items[i]
		items[i] = items[j]
		items[j] = held


## True if the week was saved with this layout of the outside: a save from
## before the version changed would put its places somewhere else.
func layout_matches() -> bool:
	return int(Saves.state.get("layout_version", 0)) == LAYOUT_VERSION


## The number a seed's text stands for. Digits alone are that number, so a
## seed read off the pause menu can be typed back in; anything else is
## hashed in capitals, so "Meadow" and "MEADOW" are the same seed.
func seed_from_text(text: String) -> int:
	if text.is_valid_int():
		return text.to_int()
	# FNV-1a, 32 bits: a hash of our own, so a word shared between players
	# gives the same number in every version of Godot. It stays below 2^32,
	# a number the JSON save keeps exactly.
	var number := 2166136261
	for byte in text.to_upper().to_utf8_buffer():
		number = ((number ^ byte) * 16777619) & 0xFFFFFFFF
	return number


## How many of an item the farmer carries: count("seeds_bean").
func count(item: String) -> int:
	return int((Saves.state.get("items", START_ITEMS) as Dictionary).get(item, 0))


## Gives the farmer some of an item, or takes some away with a negative
## amount. An item the farmer has none of left is dropped from the list.
## Every item the farmer has, in the order they first got it.
func carried() -> Array[String]:
	var ids: Array[String] = []
	ids.assign((Saves.state.get("items", START_ITEMS) as Dictionary).keys())
	return ids


func add_item(item: String, amount: int) -> void:
	var items: Dictionary = (Saves.state.get("items", START_ITEMS) as Dictionary).duplicate()
	var left := count(item) + amount
	if left > 0:
		items[item] = left
	else:
		items.erase(item)
	Saves.state["items"] = items
	items_changed.emit()


## The fair's list: item to how many.
func fair_list() -> Dictionary:
	return FAIR_LIST


## True when the farmer carries everything on the fair's list.
func basket_full() -> bool:
	for item: String in fair_list():
		if count(item) < int(fair_list()[item]):
			return false
	return true


## True on the fair's day, from 09:00 until 18:00.
func fair_open() -> bool:
	return day() == WEEK_DAYS and minute() >= FAIR_OPENS and minute() < FAIR_CLOSES


## True once the fair has closed: 18:00 on the last day, or later.
func fair_over() -> bool:
	return day() > WEEK_DAYS or (day() == WEEK_DAYS and minute() >= FAIR_CLOSES)


## The map the farmer is on, by its scene's name: "outside".
func map() -> String:
	return str(Saves.state.get("map", "outside"))


## Records the map the farmer is on now.
func set_map(map_name: String) -> void:
	Saves.state["map"] = map_name


## True if the save says where the farmer stands; false for a new week,
## which starts at the map's start.
func has_spot() -> bool:
	return (Saves.state.get("spot", []) as Array).size() == 2


## Where the farmer stands on the map, in pixels.
func spot() -> Vector2:
	var at: Array = Saves.state.get("spot", [0, 0])
	return Vector2(float(at[0]), float(at[1]))


## The way the farmer faces: "down", "up", "right" or "left".
func facing() -> String:
	return str(Saves.state.get("facing", "down"))


## Records where the farmer stands and the way they face, so a save puts
## them back there.
func set_spot(at: Vector2, face: String) -> void:
	Saves.state["spot"] = [at.x, at.y]
	Saves.state["facing"] = face


## The time as a clock shows it: 390.0 is "06:30", 1440.0 "24:00".
func clock_text(minutes: float) -> String:
	var whole := floori(minutes + 0.001)
	return "%02d:%02d" % [floori(whole / 60.0), whole % 60]


## The field's tilled cells. The save keeps them as "x,y" keys, as JSON
## keys must be strings.
func tilled_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for key: String in _soil():
		var parts := key.split(",")
		cells.append(Vector2i(int(parts[0]), int(parts[1])))
	return cells


func is_tilled(cell: Vector2i) -> bool:
	return _soil().has(_key(cell))


## Records a field cell as tilled: dry, nothing planted.
func till(cell: Vector2i) -> void:
	_set_soil(cell, {"wet": false, "crop": "", "stage": 0, "dry": 0})


## The watered cells.
func wet_cells() -> Array[Vector2i]:
	return tilled_cells().filter(func(cell: Vector2i) -> bool: return is_wet(cell))


func is_wet(cell: Vector2i) -> bool:
	return bool(_soil_at(cell).get("wet", false))


## Waters a tilled cell.
func water(cell: Vector2i) -> void:
	var data := _soil_at(cell)
	data["wet"] = true
	_set_soil(cell, data)


## The crop planted in a cell, by id ("turnip"), or "" for none.
func crop_at(cell: Vector2i) -> String:
	return String(_soil_at(cell).get("crop", ""))


## How far the crop in a cell has grown: 0 for a seed.
func crop_stage(cell: Vector2i) -> int:
	return int(_soil_at(cell).get("stage", 0))


## True if the crop in a cell went dry too long.
func is_wilted(cell: Vector2i) -> bool:
	return bool(_soil_at(cell).get("wilted", false))


## True if the crop in a cell is ready to pick.
func is_ready(cell: Vector2i) -> bool:
	var crop_id := crop_at(cell)
	return crop_id != "" and not is_wilted(cell) and crop_stage(cell) >= crop(crop_id).days()


## Takes the crop out of a cell, picked or dug up: the soil stays tilled.
func clear_crop(cell: Vector2i) -> void:
	var data := _soil_at(cell)
	data["crop"] = ""
	data["stage"] = 0
	data["dry"] = 0
	data.erase("wilted")
	_set_soil(cell, data)


## Plants a crop, by id, in a tilled cell.
func plant(cell: Vector2i, crop_id: String) -> void:
	var data := _soil_at(cell)
	data["crop"] = crop_id
	data["stage"] = 0
	data["dry"] = 0
	_set_soil(cell, data)


## A crop's data, by id: data/crops/turnip.tres for "turnip".
func crop(crop_id: String) -> CropData:
	return load("res://data/crops/%s.tres" % crop_id) as CropData


func _soil() -> Dictionary:
	return Saves.state.get("soil", {})


# One cell's soil, a copy to change and give back to _set_soil.
func _soil_at(cell: Vector2i) -> Dictionary:
	return (_soil().get(_key(cell), {}) as Dictionary).duplicate()


# Saves.state's dictionaries are never changed in place: a copy is changed
# and put back, so a dictionary from the save (or from defaults) stays as
# it was until this line.
func _set_soil(cell: Vector2i, data: Dictionary) -> void:
	var soil := _soil().duplicate(true)
	soil[_key(cell)] = data
	Saves.state["soil"] = soil


func _key(cell: Vector2i) -> String:
	return "%d,%d" % [cell.x, cell.y]
```

Replace `scripts/forage.gd` with this. `item` is now an ItemData:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## Something to forage in the wood, put there this morning by the seed.
## Interact picks it up.

## What it is, drawn from the forage table. Set before it joins the tree.
var item: ItemData
## How many of it: the table line's least to most.
var count := 1
## Its number among this morning's forage: how Game remembers it was taken.
var index := 0

@onready var _sprite: Sprite2D = $Sprite
@onready var _sound: AudioStreamPlayer2D = $Sound


func _ready() -> void:
	_sprite.texture = item.icon


# Connected in the Node dock: the Reach's used.
func _on_reach_used() -> void:
	Game.take_forage(index)
	Events.item_gained.emit(item.id, count)
	# Gone at once, but freed only once its sound has played.
	hide()
	($Reach as Area2D).set_deferred(&"monitoring", false)
	_sound.play()
	await _sound.finished
	queue_free()
```

Replace `scripts/outside.gd` with this. `_spread_forage()` rolls the
table:

```gdscript
# SPDX-License-Identifier: MIT
extends Map
## The outside: the farm, the wood and the village. The week's seed deals the
## places into the lots, the same way every time for one seed, and a dirt
## path is painted from each door down to the lane or the street. The seed
## grows the wood too, from noise, and each morning the day's own stream
## puts forage in its clearings. Only the seed is saved, with what was
## picked up today: Continue builds the same farm, wood and forage again.

## How many of the farm's lots, the first ones, lie beside the lane. The
## farmhouse always gets one of them.
const LANE_LOTS := 4
## The places dealt into the farm's lots, the farmhouse first, and into the
## village's, by their names in Places.
const FARM_PLACES: Array[StringName] = [&"Farmhouse", &"Field", &"HenHouse", &"Well", &"Pond", &"ForecastBoard"]
const VILLAGE_PLACES: Array[StringName] = [&"Church", &"NeighbourHouse", &"Stall"]
## The TileSet's path terrain: terrain set 0, terrain 0.
const PATH_SET := 0
const PATH := 0
## The longest path from a door to the lane, in cells.
const LONGEST_PATH := 8
## The wood: every cell east of the stream. The lane comes in at the gate.
const WOOD := Rect2i(42, 0, 22, 48)
const WOOD_GATE := Vector2i(42, 16)
## The noise's frequency: lower makes bigger clumps and clearings. Cells
## where the noise is above TREE_LEVEL get a tree; it runs from -1 to 1.
const WOOD_FREQUENCY := 0.12
const TREE_LEVEL := 0.0
## The trees sheet's source in the TileSet, and its three trees: oak, pine
## and birch (the bush, stump, rock and log after them stay for decoration).
const TREE_SOURCE := 2
const TREE_KINDS := 3

## The forage scene, one per item lying in the wood.
const FORAGE_SCENE := preload("res://scenes/forage.tscn")

## The wood's cells the farmer can walk to, once the wood has grown: where
## the forage and the chests go. Empty in a week without a seed.
var clearings: Array[Vector2i] = []

@onready var _ground: TileMapLayer = $Ground
@onready var _decor: TileMapLayer = $Decor
@onready var _places: Node2D = $Places
@onready var _farm_lots: Node2D = $FarmLots
@onready var _village_lots: Node2D = $VillageLots
@onready var _forage: Node2D = $Forage


func _ready() -> void:
	# A week without a seed (this scene run on its own with F6, or a test)
	# keeps the places where you put them by hand.
	if Game.seed_text() != "":
		var rng := Game.rng_for(0, "layout")
		_deal(FARM_PLACES, _farm_lots, LANE_LOTS, rng)
		_deal(VILLAGE_PLACES, _village_lots, 0, rng)
		_plant_wood()
		_spread_forage()
	for found: Door in find_children("*", "Door", true, false):
		_paint_path(found)
	# Map's _ready finds the doors and reaches, wherever they now stand.
	super()


## Which lot each place gets, by number: one lot each out of lot_count,
## never two the same. With first_lots above 0, the first place gets one
## of the first first_lots lots, and the others share what is left.
static func deal(place_count: int, lot_count: int, first_lots: int, rng: RandomNumberGenerator) -> Array[int]:
	var left: Array[int] = []
	left.assign(range(lot_count))
	var picked: Array[int] = []
	if first_lots > 0:
		var first := rng.randi_range(0, first_lots - 1)
		picked.append(first)
		left.erase(first)
	Game.shuffle(left, rng)
	for lot in left:
		if picked.size() == place_count:
			break
		picked.append(lot)
	return picked


## Grows a wood from a seed, in an area: a tree wherever the noise is high,
## except on the cells in keep_open (the lane). A flood fill from the gate
## finds every open cell the farmer can walk to; from any it can't reach,
## a way is cut through the trees towards the gate. Returns the trees and
## the reachable cells, as {"trees": [...], "clearings": [...]}.
static func grow_wood(seed_number: int, area: Rect2i, gate: Vector2i, keep_open: Dictionary) -> Dictionary:
	# Noise changes smoothly from cell to cell, so neighbours get much the
	# same value: trees grow in clumps, with clearings between them. A roll
	# per cell would scatter them like salt.
	var noise := FastNoiseLite.new()
	noise.seed = seed_number
	noise.frequency = WOOD_FREQUENCY
	var trees := {}
	for x in range(area.position.x, area.end.x):
		for y in range(area.position.y, area.end.y):
			var cell := Vector2i(x, y)
			if not keep_open.has(cell) and noise.get_noise_2d(x, y) > TREE_LEVEL:
				trees[cell] = true
	var reached := {}
	_flood(reached, gate, area, trees)
	for x in range(area.position.x, area.end.x):
		for y in range(area.position.y, area.end.y):
			var cell := Vector2i(x, y)
			if trees.has(cell) or reached.has(cell):
				continue
			# A clearing the farmer can't reach: cut a way from it, across
			# towards the gate and then up or down, until it meets ground
			# already reached. Then the clearing and the way join the rest.
			var step := cell
			while not reached.has(step):
				trees.erase(step)
				if step.x != gate.x:
					step.x += signi(gate.x - step.x)
				else:
					step.y += signi(gate.y - step.y)
			_flood(reached, cell, area, trees)
	return {"trees": trees.keys(), "clearings": reached.keys()}


# A flood fill: from start, adds every open cell in the area that can be
# walked to, a step up, down, left or right at a time, to reached.
static func _flood(reached: Dictionary, start: Vector2i, area: Rect2i, trees: Dictionary) -> void:
	reached[start] = true
	var waiting: Array[Vector2i] = [start]
	while not waiting.is_empty():
		var cell: Vector2i = waiting.pop_back()
		for side: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var next := cell + side
			if area.has_point(next) and not trees.has(next) and not reached.has(next):
				reached[next] = true
				waiting.append(next)


# Clears the wood painted by hand and grows the seed's instead, each tree an
# oak, a pine or a birch from a stream of its own.
func _plant_wood() -> void:
	var lane := {}
	for x in range(WOOD.position.x, WOOD.end.x):
		for y in range(WOOD.position.y, WOOD.end.y):
			var cell := Vector2i(x, y)
			_decor.erase_cell(cell)
			if _is_path(cell):
				lane[cell] = true
	var wood := grow_wood(Game.run_seed(), WOOD, WOOD_GATE, lane)
	var rng := Game.rng_for(0, "wood")
	for cell: Vector2i in wood["trees"]:
		_decor.set_cell(cell, TREE_SOURCE, Vector2i(rng.randi_range(0, TREE_KINDS - 1), 0))
	clearings.assign(wood["clearings"])


# This morning's forage, from the day's "forage" stream: 8 to 12 items, each
# on a clearing cell of its own, none twice. The cells are shuffled and the
# first ones taken. An item picked up today is still drawn, so the ones
# after it keep their places and kinds, but isn't put out again.
func _spread_forage() -> void:
	var rng := Game.rng_for(Game.day(), "forage")
	var cells := clearings.filter(_in_sight)
	Game.shuffle(cells, rng)
	var taken := Game.forage_taken()
	for index in rng.randi_range(Game.FORAGE_LEAST, Game.FORAGE_MOST):
		var drawn := Game.FORAGE.roll(rng)
		if index in taken:
			continue
		var forage := FORAGE_SCENE.instantiate()
		forage.set(&"item", drawn["item"])
		forage.set(&"count", drawn["count"])
		forage.set(&"index", index)
		forage.position = _ground.map_to_local(cells[index])
		_forage.add_child(forage)


# True for a clearing cell where forage can be seen: off the lane, and with
# no tree in the two rows below it, whose leaves would hide it.
func _in_sight(cell: Vector2i) -> bool:
	if _is_path(cell):
		return false
	for x in range(cell.x - 1, cell.x + 2):
		for y in range(cell.y + 1, cell.y + 3):
			if _decor.get_cell_source_id(Vector2i(x, y)) != -1:
				return false
	return true


# Moves each place onto the lot dealt to it: the lot's marker stands where
# the place's top-left corner goes.
func _deal(places: Array[StringName], lots: Node2D, first_lots: int, rng: RandomNumberGenerator) -> void:
	var dealt := deal(places.size(), lots.get_child_count(), first_lots, rng)
	for i in places.size():
		var place := _places.get_node(NodePath(places[i])) as Node2D
		place.position = (lots.get_child(dealt[i]) as Node2D).position


# A path from the door's cell straight down until it meets a path, the lane
# or the street. set_cells_terrain_path chooses each cell's tile as the
# Line tool does, the cell it meets included, so the two join.
func _paint_path(start: Door) -> void:
	var cell := _ground.local_to_map(_ground.to_local(start.global_position))
	var cells: Array[Vector2i] = []
	while not _is_path(cell) and cells.size() < LONGEST_PATH:
		cells.append(cell)
		cell.y += 1
	cells.append(cell)
	_ground.set_cells_terrain_path(cells, PATH_SET, PATH)


func _is_path(cell: Vector2i) -> bool:
	var data := _ground.get_cell_tile_data(cell)
	return data != null and data.terrain_set == PATH_SET and data.terrain == PATH
```

And replace `scripts/hud.gd` with this. The bag and the basket take their
icons from the items, so `PRODUCE_ICONS` is gone:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The farm's heads-up display, drawn over the map: the clock, the week as
## seven boxes with the fair on the last, the fair's basket, the tool bar,
## and the bag with what the farmer has gathered.

const ICONS := preload("res://assets/ui/hud_icons.png")
## Where each kind of day box is on the icon sheet.
const DAY_BOX := Rect2(32, 16, 16, 16)
const DAY_PAST := Rect2(48, 16, 16, 16)
const DAY_TODAY := Rect2(64, 16, 16, 16)
const DAY_FAIR := Rect2(80, 16, 16, 16)
const RINGS := preload("res://assets/ui/hud_rings.png")
const SLOT := Rect2(0, 0, 24, 24)
const SLOT_SELECTED := Rect2(24, 0, 24, 24)
const ITEMS := preload("res://assets/art/items.png")
## Each tool's icon on items.png.
const TOOL_ICONS := {"hoe": Rect2(96, 32, 16, 16), "can": Rect2(112, 32, 16, 16),
		"seeds_turnip": Rect2(64, 0, 16, 16), "seeds_bean": Rect2(80, 0, 16, 16),
		"seeds_pumpkin": Rect2(96, 0, 16, 16)}
## The basket and the tick on hud_icons.png.
const BASKET := Rect2(96, 16, 16, 16)
const TICK := Rect2(112, 16, 16, 16)
## The clock's sun and moon.
const CLOCK_DAY := Rect2(0, 16, 16, 16)
const CLOCK_NIGHT := Rect2(16, 16, 16, 16)

@onready var _time: Label = $Clock/Row/Time
@onready var _clock_icon: AtlasTexture = ($Clock/Row/Icon as TextureRect).texture
@onready var _day: Label = $Week/Row/Day
@onready var _days: HBoxContainer = $Week/Row/Days
@onready var _tools: HBoxContainer = $Tools
@onready var _bag: PanelContainer = $Bag
@onready var _bag_row: HBoxContainer = $Bag/Row
@onready var _basket_row: HBoxContainer = $Basket/Row


func _ready() -> void:
	# One box a day, made here rather than drawn seven times in the scene.
	for i in Game.WEEK_DAYS:
		var box := TextureRect.new()
		box.texture = _icon(ICONS, DAY_BOX)
		_days.add_child(box)
	Game.day_started.connect(show_day)
	show_day(Game.day())
	for tool in Farmer.TOOLS:
		_tools.add_child(_make_slot(tool))
	Game.items_changed.connect(_show_counts)
	show_tool(Farmer.TOOLS[0])
	_show_counts()


# Every frame, the clock shows the time Game keeps, with a moon at night.
# The HUD pauses with the game, and so does the clock.
func _process(_delta: float) -> void:
	_time.text = Game.clock_text(Game.minute())
	_clock_icon.region = CLOCK_NIGHT if NightLight.is_night(Game.minute()) else CLOCK_DAY


## Shows the week with this day as today: the days gone crossed off, and the
## fair's rosette on the last until it comes.
func show_day(day: int) -> void:
	_day.text = "Day %d" % day
	for i in _days.get_child_count():
		var box_day := i + 1
		var region := DAY_BOX
		if box_day < day:
			region = DAY_PAST
		elif box_day == day:
			region = DAY_TODAY
		elif box_day == Game.WEEK_DAYS:
			region = DAY_FAIR
		((_days.get_child(i) as TextureRect).texture as AtlasTexture).region = region


## Rings the tool in hand on the tool bar.
func show_tool(tool: String) -> void:
	for slot: TextureRect in _tools.get_children():
		(slot.texture as AtlasTexture).region = SLOT_SELECTED if slot.name == tool else SLOT


# One slot of the tool bar: a ring, the tool's icon in it and, for seeds,
# how many are left. The slot is named after its tool.
func _make_slot(tool: String) -> TextureRect:
	var slot := TextureRect.new()
	slot.name = tool
	slot.texture = _icon(RINGS, SLOT)
	var icon := TextureRect.new()
	icon.texture = _icon(ITEMS, TOOL_ICONS[tool])
	icon.position = Vector2(4, 4)
	slot.add_child(icon)
	if tool.begins_with("seeds_"):
		var count := Label.new()
		count.name = "Count"
		count.position = Vector2(8, 10)
		count.size = Vector2(13, 14)
		count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		slot.add_child(count)
	return slot


# Called whenever what the farmer carries changes: the seed counts on the
# tool bar, and the bag, which lists each gathered item the farmer has.
func _show_counts() -> void:
	for slot in _tools.get_children():
		var count := slot.get_node_or_null("Count") as Label
		if count != null:
			count.text = str(Game.count(slot.name))
	for old in _bag_row.get_children():
		old.free()
	# Every item with an ItemData, in the order the farmer first got them;
	# the seeds have none, as the tool bar shows them.
	for item in Game.carried():
		var data := ItemData.find(item)
		if data == null:
			continue
		var icon := TextureRect.new()
		icon.name = item
		icon.texture = data.icon
		_bag_row.add_child(icon)
		var count := Label.new()
		count.name = item + "_count"
		count.text = str(Game.count(item))
		_bag_row.add_child(count)
	# An empty bag isn't shown.
	_bag.visible = _bag_row.get_child_count() > 0
	_show_basket()


# The fair's list: each item with how many the farmer has of how many the
# judge wants, or a tick once there are enough.
func _show_basket() -> void:
	for old in _basket_row.get_children():
		old.free()
	var basket := TextureRect.new()
	basket.texture = _icon(ICONS, BASKET)
	_basket_row.add_child(basket)
	var wanted := Game.fair_list()
	for item: String in wanted:
		var icon := TextureRect.new()
		icon.texture = ItemData.find(item).icon
		_basket_row.add_child(icon)
		var need := int(wanted[item])
		if Game.count(item) >= need:
			var tick := TextureRect.new()
			tick.name = item + "_tick"
			tick.texture = _icon(ICONS, TICK)
			_basket_row.add_child(tick)
		else:
			var count := Label.new()
			count.name = item + "_count"
			count.text = "%d/%d" % [Game.count(item), need]
			_basket_row.add_child(count)


# A picture cut from a sheet: an AtlasTexture of its region.
func _icon(sheet: Texture2D, region: Rect2) -> AtlasTexture:
	var icon := AtlasTexture.new()
	icon.atlas = sheet
	icon.region = region
	return icon
```

**Why it works:** a custom Resource is data with a script: the forage
table is a file you tune in the Inspector, not numbers buried in code,
and the same `LootTable` will serve the neighbour's gifts, the chests and
the weather. `rand_weighted()` picks line *i* with a chance of its weight
over the sum of all the weights, drawn from the generator you pass, so a
seeded stream still gives the same forage. `@tool` runs the scripts in
the editor too: there `_get_property_list()` adds a read-only **Chance**
line per entry (with no `PROPERTY_USAGE_STORAGE`, so it is never written
to the file), `_get()` works out its value, and each entry's setter calls
`emit_changed()` so the table can ask the Inspector to draw its list again.

| Weights | What `rand_weighted()` does |
| --- | --- |
| 12, 8, 4, 1 | each line in 48, 32, 16 and 4 % of draws |
| a line at 0 | never picks it |
| all 0 | returns -1, so `roll()` gives `{}` |
| no lines | prints an error and returns -1: `roll()` checks for no lines first, and gives `{}` |
| a negative weight | prints an error and returns -1 |

**Screenshot:** ![forage_summer.tres in the Inspector: Entries unfolded with four LootEntry lines and boxed, and below it the Chance group, boxed, reading Blackberry 48.0 %, Chamomile 32.0 %, Honeycomb 16.0 % and Golden Acorn 4.0 %](../../docs/img/09/step-22.png)

![golden_acorn.tres in the Inspector: ID golden_acorn, Display Name Golden acorn and the Icon, the acorn cut from items.png, each boxed](../../docs/img/09/step-22-item.png)

**Checkpoint:**

1. Select `data/loot/forage_summer.tres`: **Chance** reads 48.0 %,
   32.0 %, 16.0 % and 4.0 %. Open the third line and set its **Weight**
   to 9: the chances change at once to 40.0 %, 26.7 %, 30.0 % and 3.3 %.
   Set it back to 4.
2. Press **F5** and start a week with the seed `MEADOW`. Sleep once: on
   day 2 a golden acorn lies in one of the wood's clearings, among the
   berries. Press **E** by it: the bag shows the acorn and a 1.

![Day 2, 10:00, in the wood with the seed MEADOW: the farmer stands beside a golden acorn in a clearing, with blackberries and chamomile in the clearings round it](../../docs/img/09/step-22-game.png)

![The same clearing after picking up the acorn and two blackberries: the bag at the top left shows blackberries 2 and a golden acorn 1](../../docs/img/09/step-22-game-bag.png)

**If it goes wrong:** *The game stops as the farm opens, on
`ItemData.find(item).icon` in the HUD's `_show_basket()`.* `find()` gave
null: the fair's list wants an item with no file under that name in
`data/items/`. Each file must be named after its ID (`turnip.tres` for
`turnip`), and the turnip, bean, pumpkin and egg need one too, as the
basket and the bag now take every icon from the items.

**Solution:** [solutions/step-22/](solutions/step-22/)

### Step 23: The neighbour's house

**Goal:** open the neighbour's house from 09:00 to 17:00, with the
neighbour inside, who gives one gift a day drawn from their own table, the
same gift whatever hour you call.

**Nodes and settings:**

1. **The gift table.** In `data/loot`, make a **LootTable**
   `gifts.tres`, as in step 22. Here **Least** and **Most** matter: an egg
   comes one or two at a time.

   | Item | Weight | Least | Most |
   | --- | --- | --- | --- |
   | `egg` | 6 | 1 | 2 |
   | `turnip` | 4 | 1 | 2 |
   | `bean` | 3 | 1 | 1 |
   | `pumpkin` | 2 | 1 | 1 |
   | `golden_acorn` | 1 | 1 | 1 |

2. **The neighbour.** Make `res://scenes/neighbour.tscn` with a
   **StaticBody2D** root `Neighbour` (the farmer can't walk through them)
   and `scripts/neighbour.gd` (below). Give it, as the farmer has:
   - a **Sprite2D** `Shadow`: `farm_shadows.png`, **Hframes** 6, Position
     (0, −1), Z Index −1, Modulate alpha 0.4;
   - three **AnimatedSprite2D**s, `Body`, `Frock` and `Hair`, each with
     Offset (0, −11) and Animation `idle_down`, and the Sprite Frames
     `char_farm_0bas_body_v01.tres`, `char_farm_p1_1out_frck_v01.tres` and
     `char_farm_p1_4har_brad_v01.tres`;
   - a **CollisionShape2D** `Feet` at (0, −3), a RectangleShape2D 10 × 6;
   - an **Area2D** `Reach` with `reach.gd`, Collision Layer none, Mask 2,
     and a **CollisionShape2D** `Shape` at (0, −3), a CircleShape2D of
     radius 20;
   - an **AudioStreamPlayer** `GiftSound`: `sfx_gift.wav`, Bus `SFX`.

   In the **Node** dock connect `Reach`'s `used` to `_on_reach_used`.
3. **Their room.** Open `maps/farmhouse_inside.tscn` and choose **Scene >
   Save Scene As...** `scenes/maps/neighbour_inside.tscn`: the same walls,
   floor and door. Rename the root `NeighbourInside`, delete `Bed`,
   `Spots` and `StoveGlow`, and set the `Door`'s **To Door** to
   `neighbour`. On `Furniture`, erase the farmhouse's furniture (the
   eraser, or right-click a tile) and paint the neighbour's; on `Walls`,
   move the rug:

   | Layer | Tile on furniture.png | Cell |
   | --- | --- | --- |
   | Furniture | `bookcase` (2, 2) | (5, 4) |
   | Furniture | `plant_tall` (4, 2) | (12, 4) |
   | Furniture | `bed_neighbour` (0, 2) | (14, 5) |
   | Furniture | `table_round` (1, 2) | (8, 7) |
   | Furniture | `plant_pot` (3, 2) | (15, 8) |
   | Furniture | `calendar` (1, 1) | (10, 3) |
   | Walls | `rug` (0, 1) | (8, 7), and erase the old one at (11, 8) |

   Drag `neighbour.tscn` into the room at (184, 104).
4. **Their door.** Open `places/neighbour_house.tscn` and drag
   `door.tscn` onto `NeighbourHouse` at (56, 84): Door Name `neighbour`,
   To Map `neighbour_inside`, To Door `front`, **Opens** 9 and **Closes**
   17. `outside.gd` paints a path from every door it finds, so the
   house gets its path to the road by itself.

**Code:** replace `scripts/game.gd` with this. `GIFTS`, `todays_gift()`,
`gift_taken()`, `take_gift()` and the `"gift_day"` key are new:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the day and the time of
## day, the week's seed, what the farmer carries, and where they stand. An
## autoload, reached as Game.

## Emitted when the clock passes the hour: 7 at 07:00.
signal hour_changed(hour: int)
## Emitted when the clock reaches 24:00. It stands there until start_day().
signal day_ended
## Emitted when a new day starts at 06:00, with its number.
signal day_started(day: int)
## Emitted when what the farmer carries changes.
signal items_changed

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The minute of the day a day starts at: 06:00.
const DAY_START := 6 * 60
## What the farmer carries at the start of a week: seeds for the field.
const START_ITEMS := {"seeds_turnip": 6, "seeds_bean": 4, "seeds_pumpkin": 2}
## Game minutes that pass in one real second: an hour every 15 seconds.
const MINUTES_PER_SECOND := 4.0
## Midnight, the end of a day: the clock stops there until the next day.
const DAY_END := 24 * 60
## The days in a week. The fair is on the last.
const WEEK_DAYS := 7
## The hens in the yard.
const HENS := 3
## The fair: on the week's last day, from 09:00 until 18:00.
const FAIR_OPENS := 9 * 60
const FAIR_CLOSES := 18 * 60
## The longest seed the keyboard takes: letters, digits and spaces.
const SEED_LENGTH := 12
## The version of the outside's layout. Raise it whenever a change would
## deal one seed's places into other lots: a week saved before is then
## refused, not loaded onto a farm that has moved.
const LAYOUT_VERSION := 1
## The wood's forage: summer's table (step 26 lets the seed pick the
## season), and how many lie out each morning.
const FORAGE: LootTable = preload("res://data/loot/forage_summer.tres")
const FORAGE_LEAST := 8
const FORAGE_MOST := 12
## What the neighbour may give: their own table.
const GIFTS: LootTable = preload("res://data/loot/gifts.tres")
## What the judge wants in the basket, and how many of each.
const FAIR_LIST := {"turnip": 2, "bean": 1, "egg": 1, "pumpkin": 1}

## True while a week is being played: the Farm sets it. On the title screen
## the clock stands still.
var running := false


func _ready() -> void:
	# Whoever gains an item says so on the bus; Game is the one that keeps
	# it. Events is an autoload too, so it exists by now, wherever it is in
	# the autoload list.
	Events.item_gained.connect(add_item)
	Saves.version = SAVE_VERSION
	# A new week: day 1 at 06:00, no seed yet, the first seeds in the bag,
	# outside by the farmhouse door ("spot" empty means the map's start).
	# "seed_text" is the seed as typed; "forage_taken" the numbers of the
	# forage picked up today; "gift_day" the day of the neighbour's last gift.
	Saves.defaults = {"day": 1, "minute": DAY_START, "seed": 0, "seed_text": "",
			"layout_version": LAYOUT_VERSION, "items": START_ITEMS, "map": "outside", "spot": [], "facing": "down",
			"soil": {}, "eggs": {}, "forage_taken": [], "gift_day": 0}


# The clock moves on by the real time since the last frame, whatever the
# frame rate. Game is an autoload, so pausing the tree stops it too.
func _process(delta: float) -> void:
	if running and minute() < DAY_END:
		set_minute(minute() + delta * MINUTES_PER_SECOND)


## The day of the week, 1 to 7.
func day() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("day", 1))


## The time of day in minutes since midnight: 390.0 is 06:30.
func minute() -> float:
	return float(Saves.state.get("minute", DAY_START))


## Sets the clock, and says so when that passes an hour or reaches midnight.
## The clock never goes past 24:00.
func set_minute(value: float) -> void:
	var before := minute()
	var after := minf(value, DAY_END)
	Saves.state["minute"] = after
	# Every hour passed is announced, even if one frame passes two.
	for hour in range(floori(before / 60.0) + 1, floori(after / 60.0) + 1):
		hour_changed.emit(hour)
	if before < DAY_END and after >= DAY_END:
		day_ended.emit()


## The next morning: the next day at 06:00. The crops grow overnight first;
## then the hens lay, and the wood has new forage, none of it taken yet.
func start_day() -> void:
	_grow_crops()
	Saves.state["day"] = day() + 1
	Saves.state["minute"] = float(DAY_START)
	_lay_eggs()
	Saves.state["forage_taken"] = []
	day_started.emit(day())


# Each hen lays an egg half the time, somewhere in the yard. The places are
# fractions of the yard, 0 to 1, so the yard's size is the hen house's
# business. Yesterday's eggs that weren't picked up are gone. The rolls
# come from the day's own "eggs" stream: nothing else moves them.
func _lay_eggs() -> void:
	var rng := rng_for(day(), "eggs")
	var laid := {}
	for hen in HENS:
		if rng.randf() < 0.5:
			laid[str(hen)] = [rng.randf(), rng.randf()]
	Saves.state["eggs"] = laid


## The numbers of this morning's forage that have been picked up. A loaded
## save holds them as floats, 2.0, so they're made whole numbers again.
func forage_taken() -> Array[int]:
	var taken: Array[int] = []
	for index: Variant in Saves.state.get("forage_taken", []):
		taken.append(int(index))
	return taken


## Records that a forage item, by its number this morning, was picked up.
func take_forage(index: int) -> void:
	var taken := forage_taken()
	taken.append(index)
	Saves.state["forage_taken"] = taken


## The neighbour's gift today, {"item": ItemData, "count": 2}: drawn from
## the day's own stream, so it is the same whatever hour you call.
func todays_gift() -> Dictionary:
	return GIFTS.roll(rng_for(day(), "gift"))


## True once today's gift has been given.
func gift_taken() -> bool:
	return int(Saves.state.get("gift_day", 0)) == day()


## Gives today's gift through the bus and returns it, or {} if it was given
## already. The save keeps the day of the last gift, so tomorrow there is
## another without anything to reset.
func take_gift() -> Dictionary:
	if gift_taken():
		return {}
	var gift := todays_gift()
	Saves.state["gift_day"] = day()
	Events.item_gained.emit((gift["item"] as ItemData).id, gift["count"])
	return gift


## This morning's eggs still in the yard: the hen's number to where it lies.
func eggs() -> Dictionary:
	return Saves.state.get("eggs", {})


## Takes the egg a hen laid out of the yard.
func take_egg(hen: String) -> void:
	var left := eggs().duplicate()
	left.erase(hen)
	Saves.state["eggs"] = left


# The night: a watered crop grows a stage; one left dry two nights running
# wilts; a ready crop waits. Then every tile dries out.
func _grow_crops() -> void:
	var soil := _soil().duplicate(true)
	for key: String in soil:
		var data: Dictionary = soil[key]
		var crop_id := String(data.get("crop", ""))
		if crop_id != "" and not data.get("wilted", false) and int(data["stage"]) < crop(crop_id).days():
			if data.get("wet", false):
				data["stage"] = int(data["stage"]) + 1
				data["dry"] = 0
			else:
				data["dry"] = int(data.get("dry", 0)) + 1
				if data["dry"] >= 2:
					data["wilted"] = true
		data["wet"] = false
	Saves.state["soil"] = soil


## The week's seed: the same seed, the same week.
func run_seed() -> int:
	return int(Saves.state.get("seed", 0))


## The seed as the player typed it, for the pause menu: "" until one is set.
func seed_text() -> String:
	return String(Saves.state.get("seed_text", ""))


## Sets the week's seed from what the player typed. Nothing at all picks a
## number at random, from the global generator: the one roll that should
## be different every time.
func set_seed_text(typed: String) -> void:
	var text := typed.strip_edges()
	if text == "":
		text = str(randi() % 1000000)
	Saves.state["seed_text"] = text
	Saves.state["seed"] = seed_from_text(text)


## A generator of its own for one use on one day: the seed, the day and the
## use's name hashed together, so each use draws from a stream of its own
## and drawing more for one never moves another. Day 0 is for what lasts
## the whole week, such as the layout: rng_for(0, "layout").
func rng_for(day_number: int, stream: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_from_text("%d:%d:%s" % [run_seed(), day_number, stream])
	return rng


## Shuffles an array in place with the generator given. Array.shuffle()
## takes none: it draws from the global generator, so a week would come out
## differently every run. This is Fisher-Yates: from the last item back to
## the second, each swaps with one at or before it, which makes every order
## as likely as any other.
func shuffle(items: Array, rng: RandomNumberGenerator) -> void:
	for i in range(items.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var held: Variant = items[i]
		items[i] = items[j]
		items[j] = held


## True if the week was saved with this layout of the outside: a save from
## before the version changed would put its places somewhere else.
func layout_matches() -> bool:
	return int(Saves.state.get("layout_version", 0)) == LAYOUT_VERSION


## The number a seed's text stands for. Digits alone are that number, so a
## seed read off the pause menu can be typed back in; anything else is
## hashed in capitals, so "Meadow" and "MEADOW" are the same seed.
func seed_from_text(text: String) -> int:
	if text.is_valid_int():
		return text.to_int()
	# FNV-1a, 32 bits: a hash of our own, so a word shared between players
	# gives the same number in every version of Godot. It stays below 2^32,
	# a number the JSON save keeps exactly.
	var number := 2166136261
	for byte in text.to_upper().to_utf8_buffer():
		number = ((number ^ byte) * 16777619) & 0xFFFFFFFF
	return number


## How many of an item the farmer carries: count("seeds_bean").
func count(item: String) -> int:
	return int((Saves.state.get("items", START_ITEMS) as Dictionary).get(item, 0))


## Gives the farmer some of an item, or takes some away with a negative
## amount. An item the farmer has none of left is dropped from the list.
## Every item the farmer has, in the order they first got it.
func carried() -> Array[String]:
	var ids: Array[String] = []
	ids.assign((Saves.state.get("items", START_ITEMS) as Dictionary).keys())
	return ids


func add_item(item: String, amount: int) -> void:
	var items: Dictionary = (Saves.state.get("items", START_ITEMS) as Dictionary).duplicate()
	var left := count(item) + amount
	if left > 0:
		items[item] = left
	else:
		items.erase(item)
	Saves.state["items"] = items
	items_changed.emit()


## The fair's list: item to how many.
func fair_list() -> Dictionary:
	return FAIR_LIST


## True when the farmer carries everything on the fair's list.
func basket_full() -> bool:
	for item: String in fair_list():
		if count(item) < int(fair_list()[item]):
			return false
	return true


## True on the fair's day, from 09:00 until 18:00.
func fair_open() -> bool:
	return day() == WEEK_DAYS and minute() >= FAIR_OPENS and minute() < FAIR_CLOSES


## True once the fair has closed: 18:00 on the last day, or later.
func fair_over() -> bool:
	return day() > WEEK_DAYS or (day() == WEEK_DAYS and minute() >= FAIR_CLOSES)


## The map the farmer is on, by its scene's name: "outside".
func map() -> String:
	return str(Saves.state.get("map", "outside"))


## Records the map the farmer is on now.
func set_map(map_name: String) -> void:
	Saves.state["map"] = map_name


## True if the save says where the farmer stands; false for a new week,
## which starts at the map's start.
func has_spot() -> bool:
	return (Saves.state.get("spot", []) as Array).size() == 2


## Where the farmer stands on the map, in pixels.
func spot() -> Vector2:
	var at: Array = Saves.state.get("spot", [0, 0])
	return Vector2(float(at[0]), float(at[1]))


## The way the farmer faces: "down", "up", "right" or "left".
func facing() -> String:
	return str(Saves.state.get("facing", "down"))


## Records where the farmer stands and the way they face, so a save puts
## them back there.
func set_spot(at: Vector2, face: String) -> void:
	Saves.state["spot"] = [at.x, at.y]
	Saves.state["facing"] = face


## The time as a clock shows it: 390.0 is "06:30", 1440.0 "24:00".
func clock_text(minutes: float) -> String:
	var whole := floori(minutes + 0.001)
	return "%02d:%02d" % [floori(whole / 60.0), whole % 60]


## The field's tilled cells. The save keeps them as "x,y" keys, as JSON
## keys must be strings.
func tilled_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for key: String in _soil():
		var parts := key.split(",")
		cells.append(Vector2i(int(parts[0]), int(parts[1])))
	return cells


func is_tilled(cell: Vector2i) -> bool:
	return _soil().has(_key(cell))


## Records a field cell as tilled: dry, nothing planted.
func till(cell: Vector2i) -> void:
	_set_soil(cell, {"wet": false, "crop": "", "stage": 0, "dry": 0})


## The watered cells.
func wet_cells() -> Array[Vector2i]:
	return tilled_cells().filter(func(cell: Vector2i) -> bool: return is_wet(cell))


func is_wet(cell: Vector2i) -> bool:
	return bool(_soil_at(cell).get("wet", false))


## Waters a tilled cell.
func water(cell: Vector2i) -> void:
	var data := _soil_at(cell)
	data["wet"] = true
	_set_soil(cell, data)


## The crop planted in a cell, by id ("turnip"), or "" for none.
func crop_at(cell: Vector2i) -> String:
	return String(_soil_at(cell).get("crop", ""))


## How far the crop in a cell has grown: 0 for a seed.
func crop_stage(cell: Vector2i) -> int:
	return int(_soil_at(cell).get("stage", 0))


## True if the crop in a cell went dry too long.
func is_wilted(cell: Vector2i) -> bool:
	return bool(_soil_at(cell).get("wilted", false))


## True if the crop in a cell is ready to pick.
func is_ready(cell: Vector2i) -> bool:
	var crop_id := crop_at(cell)
	return crop_id != "" and not is_wilted(cell) and crop_stage(cell) >= crop(crop_id).days()


## Takes the crop out of a cell, picked or dug up: the soil stays tilled.
func clear_crop(cell: Vector2i) -> void:
	var data := _soil_at(cell)
	data["crop"] = ""
	data["stage"] = 0
	data["dry"] = 0
	data.erase("wilted")
	_set_soil(cell, data)


## Plants a crop, by id, in a tilled cell.
func plant(cell: Vector2i, crop_id: String) -> void:
	var data := _soil_at(cell)
	data["crop"] = crop_id
	data["stage"] = 0
	data["dry"] = 0
	_set_soil(cell, data)


## A crop's data, by id: data/crops/turnip.tres for "turnip".
func crop(crop_id: String) -> CropData:
	return load("res://data/crops/%s.tres" % crop_id) as CropData


func _soil() -> Dictionary:
	return Saves.state.get("soil", {})


# One cell's soil, a copy to change and give back to _set_soil.
func _soil_at(cell: Vector2i) -> Dictionary:
	return (_soil().get(_key(cell), {}) as Dictionary).duplicate()


# Saves.state's dictionaries are never changed in place: a copy is changed
# and put back, so a dictionary from the save (or from defaults) stays as
# it was until this line.
func _set_soil(cell: Vector2i, data: Dictionary) -> void:
	var soil := _soil().duplicate(true)
	soil[_key(cell)] = data
	Saves.state["soil"] = soil


func _key(cell: Vector2i) -> String:
	return "%d,%d" % [cell.x, cell.y]
```

Make `scripts/neighbour.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends StaticBody2D
## The neighbour, at home from 09:00 to 17:00 (their door keeps the hours).
## Interact for the day's gift: one a day, drawn by Game from the
## neighbour's own table.

@onready var _sound: AudioStreamPlayer = $GiftSound


func _ready() -> void:
	for layer: AnimatedSprite2D in [$Body, $Frock, $Hair]:
		layer.play(&"idle_down")


# Connected in the Node dock: the Reach's used.
func _on_reach_used() -> void:
	var gift := Game.take_gift()
	if gift.is_empty():
		Toast.show_message("That's all for today. Come back tomorrow!")
		return
	var item: ItemData = gift["item"]
	Toast.show_message("A gift from next door: %s x %d" % [item.display_name, gift["count"]])
	_sound.play()
```

**Why it works:** the gift is drawn from `rng_for(day(), "gift")`, a
generator made from the seed, the day and the name alone, so calling at
09:30 or at 16:30 rolls the same numbers and gets the same gift; nothing
about the visit is saved but the day it happened. `"gift_day"` holds the
day of the last gift, so `gift_taken()` is just "is that today?", and the
next morning needs nothing reset. The second use of `LootTable` costs one
resource and one line: the table, not the code, says what the neighbour
gives. The gift travels over the bus, `Events.item_gained`, as a harvest
does, so the bag and the basket update without the neighbour knowing
they exist. The door is the church's door with other hours: `opens` and
`closes` keep the farmer out at 17:00, and the room's own door, which has
no hours, always lets them out.

**Screenshot:** ![neighbour_inside.tscn: the wood-floored room with a bookcase, a tall plant, the neighbour's bed, a round table, a potted plant and the calendar, the neighbour standing by the bed with their reach's circle; Floor, Walls, Furniture, Door and Neighbour boxed in the Scene dock](../../docs/img/09/step-23.png)

![neighbour.tscn: the neighbour in a red dress with a white apron and long white hair, inside the reach's circle; Body, Frock, Hair, Feet, Reach and GiftSound boxed, and in the Signals tab Reach's used connected to _on_reach_used](../../docs/img/09/step-23-neighbour.png)

![neighbour_house.tscn with the Door at the house's front boxed, and in the Inspector Door Name neighbour, To Map neighbour_inside, Opens 9 and Closes 17 boxed](../../docs/img/09/step-23-door.png)

**Checkpoint:** press **F5** and start a week with the seed `MEADOW`.

1. Walk down the road into the village to the neighbour's house, with
   its path from the road to the door, before 09:00: the door stays shut
   and a toast says **Closed. Open 09:00 to 17:00.**
2. Come back after 09:00 and walk in. Stand beside the neighbour and
   press **E**: a chime, **A gift from next door: Turnip x 2**, and the
   bag and the basket count two turnips. Press **E** again: **That's all
   for today. Come back tomorrow!**
3. Note the gift, then start another `MEADOW` week and call at a
   different hour: the same two turnips. Stay inside past 17:00: the
   door still lets you out, but no longer back in.

![10:00 on day 1 in the neighbour's room: the farmer stands beside the neighbour, a toast reads A gift from next door: Turnip x 2, and the bag shows two turnips, ticked in the basket](../../docs/img/09/step-23-game.png)

![17:32 outside the neighbour's house: the farmer stands at the door at the end of a dirt path from the road, and a toast reads Closed. Open 09:00 to 17:00.](../../docs/img/09/step-23-game-closed.png)

**If it goes wrong:** *The gift changes when you call at another hour,
or after Continue.* It is being drawn from a generator that moves on, such
as the global `randf()` or one kept between calls. `todays_gift()` must
make its generator afresh each time with `rng_for(day(), "gift")`, so
nothing but the seed and the day decides it.

**Solution:** [solutions/step-23/](solutions/step-23/)

### Step 24: Chests

**Goal:** put one to three chests out each morning on the week's chest
spots in the wood, wooden or iron, each with contents from its own stream,
so the order you open them in changes nothing.

**Nodes and settings:**

1. **Five more items** in `data/items`, made as in step 22:

   | ID | Display Name | Region x, y |
   | --- | --- | --- |
   | `seeds_turnip` | Turnip seeds | 64, 0 |
   | `seeds_bean` | Bean seeds | 80, 0 |
   | `seeds_pumpkin` | Pumpkin seeds | 96, 0 |
   | `old_coin` | Old coin | 112, 0 |
   | `amber` | Amber | 0, 16 |

2. **Two tables** in `data/loot`:

   | Table | Item | Weight | Least | Most |
   | --- | --- | --- | --- | --- |
   | `wooden_chest.tres` | `seeds_turnip` | 5 | 2 | 4 |
   | | `seeds_bean` | 4 | 1 | 3 |
   | | `blackberry` | 3 | 2 | 3 |
   | | `chamomile` | 3 | 1 | 2 |
   | | `old_coin` | 2 | 1 | 1 |
   | `iron_chest.tres` | `amber` | 4 | 1 | 2 |
   | | `seeds_pumpkin` | 4 | 1 | 2 |
   | | `golden_acorn` | 2 | 1 | 1 |

3. **The chest.** Make `res://scenes/chest.tscn` with a **StaticBody2D**
   root `Chest` and `scripts/chest.gd` (below):
   - an **AnimatedSprite2D** `Sprite`: Sprite Frames
     `assets/art/chests.tres`, Animation `wooden_closed`, Offset (0, −8);
   - a **CollisionShape2D** `Feet` at (0, −3), a RectangleShape2D 14 × 6;
   - an **Area2D** `Reach` with `reach.gd`, Collision Layer none, Mask 2,
     and a **CollisionShape2D** `Shape` at (0, −3), a CircleShape2D of
     radius 16;
   - two **AudioStreamPlayer2D**s, `Sound` with `sfx_chest.wav` and
     `RareSound` with `sfx_rare.wav`, both on Bus `SFX`.

   Connect `Reach`'s `used` to `_on_reach_used`.
4. **Where they stand.** In `maps/outside.tscn`, add a **Node2D**
   `Chests` to `Outside`, with **Y Sort Enabled**, after `Forage`.

**Code:** replace `scripts/game.gd` with this. The chest tables and
numbers, `chest_opened()`, `chest_contents()`, `open_chest()` and the
`"chests_opened"` key, emptied each morning, are new:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the day and the time of
## day, the week's seed, what the farmer carries, and where they stand. An
## autoload, reached as Game.

## Emitted when the clock passes the hour: 7 at 07:00.
signal hour_changed(hour: int)
## Emitted when the clock reaches 24:00. It stands there until start_day().
signal day_ended
## Emitted when a new day starts at 06:00, with its number.
signal day_started(day: int)
## Emitted when what the farmer carries changes.
signal items_changed

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The minute of the day a day starts at: 06:00.
const DAY_START := 6 * 60
## What the farmer carries at the start of a week: seeds for the field.
const START_ITEMS := {"seeds_turnip": 6, "seeds_bean": 4, "seeds_pumpkin": 2}
## Game minutes that pass in one real second: an hour every 15 seconds.
const MINUTES_PER_SECOND := 4.0
## Midnight, the end of a day: the clock stops there until the next day.
const DAY_END := 24 * 60
## The days in a week. The fair is on the last.
const WEEK_DAYS := 7
## The hens in the yard.
const HENS := 3
## The fair: on the week's last day, from 09:00 until 18:00.
const FAIR_OPENS := 9 * 60
const FAIR_CLOSES := 18 * 60
## The longest seed the keyboard takes: letters, digits and spaces.
const SEED_LENGTH := 12
## The version of the outside's layout. Raise it whenever a change would
## deal one seed's places into other lots: a week saved before is then
## refused, not loaded onto a farm that has moved.
const LAYOUT_VERSION := 1
## The wood's forage: summer's table (step 26 lets the seed pick the
## season), and how many lie out each morning.
const FORAGE: LootTable = preload("res://data/loot/forage_summer.tres")
const FORAGE_LEAST := 8
const FORAGE_MOST := 12
## What the neighbour may give: their own table.
const GIFTS: LootTable = preload("res://data/loot/gifts.tres")
## What the chests hold, and how many stand out each morning, of which
## about one in four is iron.
const WOODEN_CHEST: LootTable = preload("res://data/loot/wooden_chest.tres")
const IRON_CHEST: LootTable = preload("res://data/loot/iron_chest.tres")
const CHESTS_LEAST := 1
const CHESTS_MOST := 3
const IRON_CHANCE := 0.25
## What the judge wants in the basket, and how many of each.
const FAIR_LIST := {"turnip": 2, "bean": 1, "egg": 1, "pumpkin": 1}

## True while a week is being played: the Farm sets it. On the title screen
## the clock stands still.
var running := false


func _ready() -> void:
	# Whoever gains an item says so on the bus; Game is the one that keeps
	# it. Events is an autoload too, so it exists by now, wherever it is in
	# the autoload list.
	Events.item_gained.connect(add_item)
	Saves.version = SAVE_VERSION
	# A new week: day 1 at 06:00, no seed yet, the first seeds in the bag,
	# outside by the farmhouse door ("spot" empty means the map's start).
	# "seed_text" is the seed as typed; "forage_taken" the numbers of the
	# forage picked up today; "gift_day" the day of the neighbour's last gift;
	# "chests_opened" the spots of the chests opened today.
	Saves.defaults = {"day": 1, "minute": DAY_START, "seed": 0, "seed_text": "",
			"layout_version": LAYOUT_VERSION, "items": START_ITEMS, "map": "outside", "spot": [], "facing": "down",
			"soil": {}, "eggs": {}, "forage_taken": [], "gift_day": 0, "chests_opened": []}


# The clock moves on by the real time since the last frame, whatever the
# frame rate. Game is an autoload, so pausing the tree stops it too.
func _process(delta: float) -> void:
	if running and minute() < DAY_END:
		set_minute(minute() + delta * MINUTES_PER_SECOND)


## The day of the week, 1 to 7.
func day() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("day", 1))


## The time of day in minutes since midnight: 390.0 is 06:30.
func minute() -> float:
	return float(Saves.state.get("minute", DAY_START))


## Sets the clock, and says so when that passes an hour or reaches midnight.
## The clock never goes past 24:00.
func set_minute(value: float) -> void:
	var before := minute()
	var after := minf(value, DAY_END)
	Saves.state["minute"] = after
	# Every hour passed is announced, even if one frame passes two.
	for hour in range(floori(before / 60.0) + 1, floori(after / 60.0) + 1):
		hour_changed.emit(hour)
	if before < DAY_END and after >= DAY_END:
		day_ended.emit()


## The next morning: the next day at 06:00. The crops grow overnight first;
## then the hens lay, and the wood has new forage, none of it taken yet.
func start_day() -> void:
	_grow_crops()
	Saves.state["day"] = day() + 1
	Saves.state["minute"] = float(DAY_START)
	_lay_eggs()
	Saves.state["forage_taken"] = []
	Saves.state["chests_opened"] = []
	day_started.emit(day())


# Each hen lays an egg half the time, somewhere in the yard. The places are
# fractions of the yard, 0 to 1, so the yard's size is the hen house's
# business. Yesterday's eggs that weren't picked up are gone. The rolls
# come from the day's own "eggs" stream: nothing else moves them.
func _lay_eggs() -> void:
	var rng := rng_for(day(), "eggs")
	var laid := {}
	for hen in HENS:
		if rng.randf() < 0.5:
			laid[str(hen)] = [rng.randf(), rng.randf()]
	Saves.state["eggs"] = laid


## The numbers of this morning's forage that have been picked up. A loaded
## save holds them as floats, 2.0, so they're made whole numbers again.
func forage_taken() -> Array[int]:
	var taken: Array[int] = []
	for index: Variant in Saves.state.get("forage_taken", []):
		taken.append(int(index))
	return taken


## Records that a forage item, by its number this morning, was picked up.
func take_forage(index: int) -> void:
	var taken := forage_taken()
	taken.append(index)
	Saves.state["forage_taken"] = taken


## The neighbour's gift today, {"item": ItemData, "count": 2}: drawn from
## the day's own stream, so it is the same whatever hour you call.
func todays_gift() -> Dictionary:
	return GIFTS.roll(rng_for(day(), "gift"))


## True once today's gift has been given.
func gift_taken() -> bool:
	return int(Saves.state.get("gift_day", 0)) == day()


## Gives today's gift through the bus and returns it, or {} if it was given
## already. The save keeps the day of the last gift, so tomorrow there is
## another without anything to reset.
func take_gift() -> Dictionary:
	if gift_taken():
		return {}
	var gift := todays_gift()
	Saves.state["gift_day"] = day()
	Events.item_gained.emit((gift["item"] as ItemData).id, gift["count"])
	return gift


## True if today's chest on the week's chest spot with this number has
## been opened.
func chest_opened(number: int) -> bool:
	for opened: Variant in Saves.state.get("chests_opened", []):
		if int(opened) == number:
			return true
	return false


## What today's chest on the spot with this number holds, {"item":
## ItemData, "count": 3}, from its own stream: opening another chest first
## changes nothing.
func chest_contents(number: int, iron: bool) -> Dictionary:
	var table := IRON_CHEST if iron else WOODEN_CHEST
	return table.roll(rng_for(day(), "chest:%d" % number))


## Opens today's chest on the spot with this number: gives what it holds
## through the bus and returns it, or {} if it was opened already.
func open_chest(number: int, iron: bool) -> Dictionary:
	if chest_opened(number):
		return {}
	var found := chest_contents(number, iron)
	var opened: Array = (Saves.state.get("chests_opened", []) as Array).duplicate()
	opened.append(number)
	Saves.state["chests_opened"] = opened
	Events.item_gained.emit((found["item"] as ItemData).id, found["count"])
	return found


## This morning's eggs still in the yard: the hen's number to where it lies.
func eggs() -> Dictionary:
	return Saves.state.get("eggs", {})


## Takes the egg a hen laid out of the yard.
func take_egg(hen: String) -> void:
	var left := eggs().duplicate()
	left.erase(hen)
	Saves.state["eggs"] = left


# The night: a watered crop grows a stage; one left dry two nights running
# wilts; a ready crop waits. Then every tile dries out.
func _grow_crops() -> void:
	var soil := _soil().duplicate(true)
	for key: String in soil:
		var data: Dictionary = soil[key]
		var crop_id := String(data.get("crop", ""))
		if crop_id != "" and not data.get("wilted", false) and int(data["stage"]) < crop(crop_id).days():
			if data.get("wet", false):
				data["stage"] = int(data["stage"]) + 1
				data["dry"] = 0
			else:
				data["dry"] = int(data.get("dry", 0)) + 1
				if data["dry"] >= 2:
					data["wilted"] = true
		data["wet"] = false
	Saves.state["soil"] = soil


## The week's seed: the same seed, the same week.
func run_seed() -> int:
	return int(Saves.state.get("seed", 0))


## The seed as the player typed it, for the pause menu: "" until one is set.
func seed_text() -> String:
	return String(Saves.state.get("seed_text", ""))


## Sets the week's seed from what the player typed. Nothing at all picks a
## number at random, from the global generator: the one roll that should
## be different every time.
func set_seed_text(typed: String) -> void:
	var text := typed.strip_edges()
	if text == "":
		text = str(randi() % 1000000)
	Saves.state["seed_text"] = text
	Saves.state["seed"] = seed_from_text(text)


## A generator of its own for one use on one day: the seed, the day and the
## use's name hashed together, so each use draws from a stream of its own
## and drawing more for one never moves another. Day 0 is for what lasts
## the whole week, such as the layout: rng_for(0, "layout").
func rng_for(day_number: int, stream: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_from_text("%d:%d:%s" % [run_seed(), day_number, stream])
	return rng


## Shuffles an array in place with the generator given. Array.shuffle()
## takes none: it draws from the global generator, so a week would come out
## differently every run. This is Fisher-Yates: from the last item back to
## the second, each swaps with one at or before it, which makes every order
## as likely as any other.
func shuffle(items: Array, rng: RandomNumberGenerator) -> void:
	for i in range(items.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var held: Variant = items[i]
		items[i] = items[j]
		items[j] = held


## True if the week was saved with this layout of the outside: a save from
## before the version changed would put its places somewhere else.
func layout_matches() -> bool:
	return int(Saves.state.get("layout_version", 0)) == LAYOUT_VERSION


## The number a seed's text stands for. Digits alone are that number, so a
## seed read off the pause menu can be typed back in; anything else is
## hashed in capitals, so "Meadow" and "MEADOW" are the same seed.
func seed_from_text(text: String) -> int:
	if text.is_valid_int():
		return text.to_int()
	# FNV-1a, 32 bits: a hash of our own, so a word shared between players
	# gives the same number in every version of Godot. It stays below 2^32,
	# a number the JSON save keeps exactly.
	var number := 2166136261
	for byte in text.to_upper().to_utf8_buffer():
		number = ((number ^ byte) * 16777619) & 0xFFFFFFFF
	return number


## How many of an item the farmer carries: count("seeds_bean").
func count(item: String) -> int:
	return int((Saves.state.get("items", START_ITEMS) as Dictionary).get(item, 0))


## Gives the farmer some of an item, or takes some away with a negative
## amount. An item the farmer has none of left is dropped from the list.
## Every item the farmer has, in the order they first got it.
func carried() -> Array[String]:
	var ids: Array[String] = []
	ids.assign((Saves.state.get("items", START_ITEMS) as Dictionary).keys())
	return ids


func add_item(item: String, amount: int) -> void:
	var items: Dictionary = (Saves.state.get("items", START_ITEMS) as Dictionary).duplicate()
	var left := count(item) + amount
	if left > 0:
		items[item] = left
	else:
		items.erase(item)
	Saves.state["items"] = items
	items_changed.emit()


## The fair's list: item to how many.
func fair_list() -> Dictionary:
	return FAIR_LIST


## True when the farmer carries everything on the fair's list.
func basket_full() -> bool:
	for item: String in fair_list():
		if count(item) < int(fair_list()[item]):
			return false
	return true


## True on the fair's day, from 09:00 until 18:00.
func fair_open() -> bool:
	return day() == WEEK_DAYS and minute() >= FAIR_OPENS and minute() < FAIR_CLOSES


## True once the fair has closed: 18:00 on the last day, or later.
func fair_over() -> bool:
	return day() > WEEK_DAYS or (day() == WEEK_DAYS and minute() >= FAIR_CLOSES)


## The map the farmer is on, by its scene's name: "outside".
func map() -> String:
	return str(Saves.state.get("map", "outside"))


## Records the map the farmer is on now.
func set_map(map_name: String) -> void:
	Saves.state["map"] = map_name


## True if the save says where the farmer stands; false for a new week,
## which starts at the map's start.
func has_spot() -> bool:
	return (Saves.state.get("spot", []) as Array).size() == 2


## Where the farmer stands on the map, in pixels.
func spot() -> Vector2:
	var at: Array = Saves.state.get("spot", [0, 0])
	return Vector2(float(at[0]), float(at[1]))


## The way the farmer faces: "down", "up", "right" or "left".
func facing() -> String:
	return str(Saves.state.get("facing", "down"))


## Records where the farmer stands and the way they face, so a save puts
## them back there.
func set_spot(at: Vector2, face: String) -> void:
	Saves.state["spot"] = [at.x, at.y]
	Saves.state["facing"] = face


## The time as a clock shows it: 390.0 is "06:30", 1440.0 "24:00".
func clock_text(minutes: float) -> String:
	var whole := floori(minutes + 0.001)
	return "%02d:%02d" % [floori(whole / 60.0), whole % 60]


## The field's tilled cells. The save keeps them as "x,y" keys, as JSON
## keys must be strings.
func tilled_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for key: String in _soil():
		var parts := key.split(",")
		cells.append(Vector2i(int(parts[0]), int(parts[1])))
	return cells


func is_tilled(cell: Vector2i) -> bool:
	return _soil().has(_key(cell))


## Records a field cell as tilled: dry, nothing planted.
func till(cell: Vector2i) -> void:
	_set_soil(cell, {"wet": false, "crop": "", "stage": 0, "dry": 0})


## The watered cells.
func wet_cells() -> Array[Vector2i]:
	return tilled_cells().filter(func(cell: Vector2i) -> bool: return is_wet(cell))


func is_wet(cell: Vector2i) -> bool:
	return bool(_soil_at(cell).get("wet", false))


## Waters a tilled cell.
func water(cell: Vector2i) -> void:
	var data := _soil_at(cell)
	data["wet"] = true
	_set_soil(cell, data)


## The crop planted in a cell, by id ("turnip"), or "" for none.
func crop_at(cell: Vector2i) -> String:
	return String(_soil_at(cell).get("crop", ""))


## How far the crop in a cell has grown: 0 for a seed.
func crop_stage(cell: Vector2i) -> int:
	return int(_soil_at(cell).get("stage", 0))


## True if the crop in a cell went dry too long.
func is_wilted(cell: Vector2i) -> bool:
	return bool(_soil_at(cell).get("wilted", false))


## True if the crop in a cell is ready to pick.
func is_ready(cell: Vector2i) -> bool:
	var crop_id := crop_at(cell)
	return crop_id != "" and not is_wilted(cell) and crop_stage(cell) >= crop(crop_id).days()


## Takes the crop out of a cell, picked or dug up: the soil stays tilled.
func clear_crop(cell: Vector2i) -> void:
	var data := _soil_at(cell)
	data["crop"] = ""
	data["stage"] = 0
	data["dry"] = 0
	data.erase("wilted")
	_set_soil(cell, data)


## Plants a crop, by id, in a tilled cell.
func plant(cell: Vector2i, crop_id: String) -> void:
	var data := _soil_at(cell)
	data["crop"] = crop_id
	data["stage"] = 0
	data["dry"] = 0
	_set_soil(cell, data)


## A crop's data, by id: data/crops/turnip.tres for "turnip".
func crop(crop_id: String) -> CropData:
	return load("res://data/crops/%s.tres" % crop_id) as CropData


func _soil() -> Dictionary:
	return Saves.state.get("soil", {})


# One cell's soil, a copy to change and give back to _set_soil.
func _soil_at(cell: Vector2i) -> Dictionary:
	return (_soil().get(_key(cell), {}) as Dictionary).duplicate()


# Saves.state's dictionaries are never changed in place: a copy is changed
# and put back, so a dictionary from the save (or from defaults) stays as
# it was until this line.
func _set_soil(cell: Vector2i, data: Dictionary) -> void:
	var soil := _soil().duplicate(true)
	soil[_key(cell)] = data
	Saves.state["soil"] = soil


func _key(cell: Vector2i) -> String:
	return "%d,%d" % [cell.x, cell.y]
```

Make `scripts/chest.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends StaticBody2D
## A chest put out this morning on one of the week's chest spots. Interact
## opens it, once: what is inside comes from the chest's own stream, so the
## order you open the chests in changes nothing.

## An iron chest or a wooden one. Set before it joins the tree.
var iron := false
## Which of the week's chest spots it stands on: how Game names its stream
## and remembers that it was opened.
var spot := 0

@onready var _sprite: AnimatedSprite2D = $Sprite


func _ready() -> void:
	_sprite.play(_kind() + ("_open" if Game.chest_opened(spot) else "_closed"))


# Connected in the Node dock: the Reach's used.
func _on_reach_used() -> void:
	var found := Game.open_chest(spot, iron)
	if found.is_empty():
		return
	var item: ItemData = found["item"]
	Toast.show_message("%s chest: %s x %d" % ["Iron" if iron else "Wooden", item.display_name, found["count"]])
	(($RareSound if iron else $Sound) as AudioStreamPlayer2D).play()
	_sprite.play(_kind() + "_opening")
	await _sprite.animation_finished
	_sprite.play(_kind() + "_open")


func _kind() -> String:
	return "iron" if iron else "wooden"
```

Replace `scripts/outside.gd` with this. `_pick_chest_spots()` and
`_place_chests()` are new, and the forage keeps off the chest spots:

```gdscript
# SPDX-License-Identifier: MIT
extends Map
## The outside: the farm, the wood and the village. The week's seed deals the
## places into the lots, the same way every time for one seed, and a dirt
## path is painted from each door down to the lane or the street. The seed
## grows the wood too, from noise, and each morning the day's own stream
## puts forage in its clearings. Only the seed is saved, with what was
## picked up today: Continue builds the same farm, wood and forage again.

## How many of the farm's lots, the first ones, lie beside the lane. The
## farmhouse always gets one of them.
const LANE_LOTS := 4
## The places dealt into the farm's lots, the farmhouse first, and into the
## village's, by their names in Places.
const FARM_PLACES: Array[StringName] = [&"Farmhouse", &"Field", &"HenHouse", &"Well", &"Pond", &"ForecastBoard"]
const VILLAGE_PLACES: Array[StringName] = [&"Church", &"NeighbourHouse", &"Stall"]
## The TileSet's path terrain: terrain set 0, terrain 0.
const PATH_SET := 0
const PATH := 0
## The longest path from a door to the lane, in cells.
const LONGEST_PATH := 8
## The wood: every cell east of the stream. The lane comes in at the gate.
const WOOD := Rect2i(42, 0, 22, 48)
const WOOD_GATE := Vector2i(42, 16)
## The noise's frequency: lower makes bigger clumps and clearings. Cells
## where the noise is above TREE_LEVEL get a tree; it runs from -1 to 1.
const WOOD_FREQUENCY := 0.12
const TREE_LEVEL := 0.0
## The trees sheet's source in the TileSet, and its three trees: oak, pine
## and birch (the bush, stump, rock and log after them stay for decoration).
const TREE_SOURCE := 2
const TREE_KINDS := 3

## The forage scene, one per item lying in the wood.
const FORAGE_SCENE := preload("res://scenes/forage.tscn")
## The chest scene, and how many spots in the wood chests can stand on.
const CHEST_SCENE := preload("res://scenes/chest.tscn")
const CHEST_SPOTS := 8

## The wood's cells the farmer can walk to, once the wood has grown: where
## the forage and the chests go. Empty in a week without a seed.
var clearings: Array[Vector2i] = []
## The week's chest spots: cells of the clearings, kept free of forage.
var chest_spots: Array[Vector2i] = []

@onready var _ground: TileMapLayer = $Ground
@onready var _decor: TileMapLayer = $Decor
@onready var _places: Node2D = $Places
@onready var _farm_lots: Node2D = $FarmLots
@onready var _village_lots: Node2D = $VillageLots
@onready var _forage: Node2D = $Forage
@onready var _chests: Node2D = $Chests


func _ready() -> void:
	# A week without a seed (this scene run on its own with F6, or a test)
	# keeps the places where you put them by hand.
	if Game.seed_text() != "":
		var rng := Game.rng_for(0, "layout")
		_deal(FARM_PLACES, _farm_lots, LANE_LOTS, rng)
		_deal(VILLAGE_PLACES, _village_lots, 0, rng)
		_plant_wood()
		_pick_chest_spots()
		_spread_forage()
		_place_chests()
	for found: Door in find_children("*", "Door", true, false):
		_paint_path(found)
	# Map's _ready finds the doors and reaches, wherever they now stand.
	super()


## Which lot each place gets, by number: one lot each out of lot_count,
## never two the same. With first_lots above 0, the first place gets one
## of the first first_lots lots, and the others share what is left.
static func deal(place_count: int, lot_count: int, first_lots: int, rng: RandomNumberGenerator) -> Array[int]:
	var left: Array[int] = []
	left.assign(range(lot_count))
	var picked: Array[int] = []
	if first_lots > 0:
		var first := rng.randi_range(0, first_lots - 1)
		picked.append(first)
		left.erase(first)
	Game.shuffle(left, rng)
	for lot in left:
		if picked.size() == place_count:
			break
		picked.append(lot)
	return picked


## Grows a wood from a seed, in an area: a tree wherever the noise is high,
## except on the cells in keep_open (the lane). A flood fill from the gate
## finds every open cell the farmer can walk to; from any it can't reach,
## a way is cut through the trees towards the gate. Returns the trees and
## the reachable cells, as {"trees": [...], "clearings": [...]}.
static func grow_wood(seed_number: int, area: Rect2i, gate: Vector2i, keep_open: Dictionary) -> Dictionary:
	# Noise changes smoothly from cell to cell, so neighbours get much the
	# same value: trees grow in clumps, with clearings between them. A roll
	# per cell would scatter them like salt.
	var noise := FastNoiseLite.new()
	noise.seed = seed_number
	noise.frequency = WOOD_FREQUENCY
	var trees := {}
	for x in range(area.position.x, area.end.x):
		for y in range(area.position.y, area.end.y):
			var cell := Vector2i(x, y)
			if not keep_open.has(cell) and noise.get_noise_2d(x, y) > TREE_LEVEL:
				trees[cell] = true
	var reached := {}
	_flood(reached, gate, area, trees)
	for x in range(area.position.x, area.end.x):
		for y in range(area.position.y, area.end.y):
			var cell := Vector2i(x, y)
			if trees.has(cell) or reached.has(cell):
				continue
			# A clearing the farmer can't reach: cut a way from it, across
			# towards the gate and then up or down, until it meets ground
			# already reached. Then the clearing and the way join the rest.
			var step := cell
			while not reached.has(step):
				trees.erase(step)
				if step.x != gate.x:
					step.x += signi(gate.x - step.x)
				else:
					step.y += signi(gate.y - step.y)
			_flood(reached, cell, area, trees)
	return {"trees": trees.keys(), "clearings": reached.keys()}


# A flood fill: from start, adds every open cell in the area that can be
# walked to, a step up, down, left or right at a time, to reached.
static func _flood(reached: Dictionary, start: Vector2i, area: Rect2i, trees: Dictionary) -> void:
	reached[start] = true
	var waiting: Array[Vector2i] = [start]
	while not waiting.is_empty():
		var cell: Vector2i = waiting.pop_back()
		for side: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var next := cell + side
			if area.has_point(next) and not trees.has(next) and not reached.has(next):
				reached[next] = true
				waiting.append(next)


# Clears the wood painted by hand and grows the seed's instead, each tree an
# oak, a pine or a birch from a stream of its own.
func _plant_wood() -> void:
	var lane := {}
	for x in range(WOOD.position.x, WOOD.end.x):
		for y in range(WOOD.position.y, WOOD.end.y):
			var cell := Vector2i(x, y)
			_decor.erase_cell(cell)
			if _is_path(cell):
				lane[cell] = true
	var wood := grow_wood(Game.run_seed(), WOOD, WOOD_GATE, lane)
	var rng := Game.rng_for(0, "wood")
	for cell: Vector2i in wood["trees"]:
		_decor.set_cell(cell, TREE_SOURCE, Vector2i(rng.randi_range(0, TREE_KINDS - 1), 0))
	clearings.assign(wood["clearings"])


# The week's eight chest spots, from the week's "chest_spots" stream: the
# clearing cells in sight, shuffled, and the first eight taken.
func _pick_chest_spots() -> void:
	var cells := clearings.filter(_in_sight)
	Game.shuffle(cells, Game.rng_for(0, "chest_spots"))
	chest_spots.assign(cells.slice(0, CHEST_SPOTS))


# This morning's chests, from the day's "chests" stream: one to three of
# the week's spots, never one twice (the spots' numbers shuffled and the
# first ones taken), each iron about one time in four. A chest opened today
# stands open.
func _place_chests() -> void:
	var rng := Game.rng_for(Game.day(), "chests")
	var order: Array = range(chest_spots.size())
	Game.shuffle(order, rng)
	for number: int in order.slice(0, rng.randi_range(Game.CHESTS_LEAST, Game.CHESTS_MOST)):
		var chest := CHEST_SCENE.instantiate()
		chest.set(&"spot", number)
		chest.set(&"iron", rng.randf() < Game.IRON_CHANCE)
		chest.position = _ground.map_to_local(chest_spots[number])
		_chests.add_child(chest)


# This morning's forage, from the day's "forage" stream: 8 to 12 items, each
# on a clearing cell of its own, none twice. The cells are shuffled and the
# first ones taken. An item picked up today is still drawn, so the ones
# after it keep their places and kinds, but isn't put out again.
func _spread_forage() -> void:
	var rng := Game.rng_for(Game.day(), "forage")
	var cells := clearings.filter(_in_sight)
	# The chest spots stay free, so a chest never stands on forage.
	cells = cells.filter(func(cell: Vector2i) -> bool: return cell not in chest_spots)
	Game.shuffle(cells, rng)
	var taken := Game.forage_taken()
	for index in rng.randi_range(Game.FORAGE_LEAST, Game.FORAGE_MOST):
		var drawn := Game.FORAGE.roll(rng)
		if index in taken:
			continue
		var forage := FORAGE_SCENE.instantiate()
		forage.set(&"item", drawn["item"])
		forage.set(&"count", drawn["count"])
		forage.set(&"index", index)
		forage.position = _ground.map_to_local(cells[index])
		_forage.add_child(forage)


# True for a clearing cell where forage can be seen: off the lane, and with
# no tree in the two rows below it, whose leaves would hide it.
func _in_sight(cell: Vector2i) -> bool:
	if _is_path(cell):
		return false
	for x in range(cell.x - 1, cell.x + 2):
		for y in range(cell.y + 1, cell.y + 3):
			if _decor.get_cell_source_id(Vector2i(x, y)) != -1:
				return false
	return true


# Moves each place onto the lot dealt to it: the lot's marker stands where
# the place's top-left corner goes.
func _deal(places: Array[StringName], lots: Node2D, first_lots: int, rng: RandomNumberGenerator) -> void:
	var dealt := deal(places.size(), lots.get_child_count(), first_lots, rng)
	for i in places.size():
		var place := _places.get_node(NodePath(places[i])) as Node2D
		place.position = (lots.get_child(dealt[i]) as Node2D).position


# A path from the door's cell straight down until it meets a path, the lane
# or the street. set_cells_terrain_path chooses each cell's tile as the
# Line tool does, the cell it meets included, so the two join.
func _paint_path(start: Door) -> void:
	var cell := _ground.local_to_map(_ground.to_local(start.global_position))
	var cells: Array[Vector2i] = []
	while not _is_path(cell) and cells.size() < LONGEST_PATH:
		cells.append(cell)
		cell.y += 1
	cells.append(cell)
	_ground.set_cells_terrain_path(cells, PATH_SET, PATH)


func _is_path(cell: Vector2i) -> bool:
	var data := _ground.get_cell_tile_data(cell)
	return data != null and data.terrain_set == PATH_SET and data.terrain == PATH
```

And replace `scripts/hud.gd` with this. The seeds now have an ItemData
too, so the bag leaves out what the tool bar counts:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The farm's heads-up display, drawn over the map: the clock, the week as
## seven boxes with the fair on the last, the fair's basket, the tool bar,
## and the bag with what the farmer has gathered.

const ICONS := preload("res://assets/ui/hud_icons.png")
## Where each kind of day box is on the icon sheet.
const DAY_BOX := Rect2(32, 16, 16, 16)
const DAY_PAST := Rect2(48, 16, 16, 16)
const DAY_TODAY := Rect2(64, 16, 16, 16)
const DAY_FAIR := Rect2(80, 16, 16, 16)
const RINGS := preload("res://assets/ui/hud_rings.png")
const SLOT := Rect2(0, 0, 24, 24)
const SLOT_SELECTED := Rect2(24, 0, 24, 24)
const ITEMS := preload("res://assets/art/items.png")
## Each tool's icon on items.png.
const TOOL_ICONS := {"hoe": Rect2(96, 32, 16, 16), "can": Rect2(112, 32, 16, 16),
		"seeds_turnip": Rect2(64, 0, 16, 16), "seeds_bean": Rect2(80, 0, 16, 16),
		"seeds_pumpkin": Rect2(96, 0, 16, 16)}
## The basket and the tick on hud_icons.png.
const BASKET := Rect2(96, 16, 16, 16)
const TICK := Rect2(112, 16, 16, 16)
## The clock's sun and moon.
const CLOCK_DAY := Rect2(0, 16, 16, 16)
const CLOCK_NIGHT := Rect2(16, 16, 16, 16)

@onready var _time: Label = $Clock/Row/Time
@onready var _clock_icon: AtlasTexture = ($Clock/Row/Icon as TextureRect).texture
@onready var _day: Label = $Week/Row/Day
@onready var _days: HBoxContainer = $Week/Row/Days
@onready var _tools: HBoxContainer = $Tools
@onready var _bag: PanelContainer = $Bag
@onready var _bag_row: HBoxContainer = $Bag/Row
@onready var _basket_row: HBoxContainer = $Basket/Row


func _ready() -> void:
	# One box a day, made here rather than drawn seven times in the scene.
	for i in Game.WEEK_DAYS:
		var box := TextureRect.new()
		box.texture = _icon(ICONS, DAY_BOX)
		_days.add_child(box)
	Game.day_started.connect(show_day)
	show_day(Game.day())
	for tool in Farmer.TOOLS:
		_tools.add_child(_make_slot(tool))
	Game.items_changed.connect(_show_counts)
	show_tool(Farmer.TOOLS[0])
	_show_counts()


# Every frame, the clock shows the time Game keeps, with a moon at night.
# The HUD pauses with the game, and so does the clock.
func _process(_delta: float) -> void:
	_time.text = Game.clock_text(Game.minute())
	_clock_icon.region = CLOCK_NIGHT if NightLight.is_night(Game.minute()) else CLOCK_DAY


## Shows the week with this day as today: the days gone crossed off, and the
## fair's rosette on the last until it comes.
func show_day(day: int) -> void:
	_day.text = "Day %d" % day
	for i in _days.get_child_count():
		var box_day := i + 1
		var region := DAY_BOX
		if box_day < day:
			region = DAY_PAST
		elif box_day == day:
			region = DAY_TODAY
		elif box_day == Game.WEEK_DAYS:
			region = DAY_FAIR
		((_days.get_child(i) as TextureRect).texture as AtlasTexture).region = region


## Rings the tool in hand on the tool bar.
func show_tool(tool: String) -> void:
	for slot: TextureRect in _tools.get_children():
		(slot.texture as AtlasTexture).region = SLOT_SELECTED if slot.name == tool else SLOT


# One slot of the tool bar: a ring, the tool's icon in it and, for seeds,
# how many are left. The slot is named after its tool.
func _make_slot(tool: String) -> TextureRect:
	var slot := TextureRect.new()
	slot.name = tool
	slot.texture = _icon(RINGS, SLOT)
	var icon := TextureRect.new()
	icon.texture = _icon(ITEMS, TOOL_ICONS[tool])
	icon.position = Vector2(4, 4)
	slot.add_child(icon)
	if tool.begins_with("seeds_"):
		var count := Label.new()
		count.name = "Count"
		count.position = Vector2(8, 10)
		count.size = Vector2(13, 14)
		count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		slot.add_child(count)
	return slot


# Called whenever what the farmer carries changes: the seed counts on the
# tool bar, and the bag, which lists each gathered item the farmer has.
func _show_counts() -> void:
	for slot in _tools.get_children():
		var count := slot.get_node_or_null("Count") as Label
		if count != null:
			count.text = str(Game.count(slot.name))
	for old in _bag_row.get_children():
		old.free()
	# Every item with an ItemData, in the order the farmer first got them,
	# but for the seeds: the tool bar counts those.
	for item in Game.carried():
		var data := ItemData.find(item)
		if data == null or TOOL_ICONS.has(item):
			continue
		var icon := TextureRect.new()
		icon.name = item
		icon.texture = data.icon
		_bag_row.add_child(icon)
		var count := Label.new()
		count.name = item + "_count"
		count.text = str(Game.count(item))
		_bag_row.add_child(count)
	# An empty bag isn't shown.
	_bag.visible = _bag_row.get_child_count() > 0
	_show_basket()


# The fair's list: each item with how many the farmer has of how many the
# judge wants, or a tick once there are enough.
func _show_basket() -> void:
	for old in _basket_row.get_children():
		old.free()
	var basket := TextureRect.new()
	basket.texture = _icon(ICONS, BASKET)
	_basket_row.add_child(basket)
	var wanted := Game.fair_list()
	for item: String in wanted:
		var icon := TextureRect.new()
		icon.texture = ItemData.find(item).icon
		_basket_row.add_child(icon)
		var need := int(wanted[item])
		if Game.count(item) >= need:
			var tick := TextureRect.new()
			tick.name = item + "_tick"
			tick.texture = _icon(ICONS, TICK)
			_basket_row.add_child(tick)
		else:
			var count := Label.new()
			count.name = item + "_count"
			count.text = "%d/%d" % [Game.count(item), need]
			_basket_row.add_child(count)


# A picture cut from a sheet: an AtlasTexture of its region.
func _icon(sheet: Texture2D, region: Rect2) -> AtlasTexture:
	var icon := AtlasTexture.new()
	icon.atlas = sheet
	icon.region = region
	return icon
```

**Why it works:** three streams, each with one job. The week's
`"chest_spots"` stream picks eight clearing cells once, so the spots
never move during the week. Each morning's `"chests"` stream shuffles the
spots' numbers and takes the first one to three: step 19's shuffle again,
which never gives a spot twice, where drawing a random spot three times
could. And each chest's contents come from a stream of their own,
`rng_for(day, "chest:%d" % spot)`: had every chest drawn from one stream,
opening the far chest first would hand it what the near one held. The
save keeps only which spots were opened today, so Continue builds the
same chests and shows the opened ones open.

| Roll | Stream | The same when |
| --- | --- | --- |
| The eight chest spots | `rng_for(0, "chest_spots")` | all week |
| Which spots get a chest, and iron or wood | `rng_for(day, "chests")` | all day |
| What a chest holds | `rng_for(day, "chest:%d" % spot)` | whichever chest you open first |

**Screenshot:** ![chest.tscn: the closed wooden chest inside its reach's circle; Sprite, Feet, Reach, Sound and RareSound boxed, and in the Signals tab Reach's used connected to _on_reach_used](../../docs/img/09/step-24.png)

![iron_chest.tres in the Inspector, Entries boxed, and the Chance group boxed: Amber 40.0 %, Seeds Pumpkin 40.0 % and Golden Acorn 20.0 %](../../docs/img/09/step-24-table.png)

**Checkpoint:** press **F5** and start a week with the seed `MEADOW`.

1. Walk into the wood: one to three chests stand in the clearings, none
   on top of the forage. Stand by one and press **E**: the lid opens
   with a creak (a sparkle jingle for an iron chest), and a toast says
   which kind it was and what was in it. On day 1 an iron chest holds a
   golden acorn.
2. Open a wooden one: seeds go to the tool bar's count, not the bag.
   Press **E** on an open chest: nothing more.
3. Save, return to the title and continue: the opened chests stand open.
   Start another `MEADOW` week and open the same chests in the other
   order: each gives what it gave before.

![10:00 on day 1 in the wood with the seed MEADOW: the farmer stands beside an iron chest in a clearing, with blackberries and chamomile in the grass round it](../../docs/img/09/step-24-game.png)

![The same clearing with the iron chest opened: a toast reads Iron chest: Golden acorn x 1, and the bag shows one golden acorn](../../docs/img/09/step-24-game-open.png)

**If it goes wrong:** *The bag shows the seeds as well as the tool bar.*
Once the seeds have an ItemData, `ItemData.find()` finds them too: the
bag's loop must also skip every id in `TOOL_ICONS`, which the tool bar
already counts.

**Solution:** [solutions/step-24/](solutions/step-24/)

### Step 25: Weather from the seed

**Goal:** give each day its weather from a weighted table and the day's
own stream, so rain waters the crops and falls over the farm, and the
forecast board can show tomorrow's weather, which the seed has already
decided.

**Nodes and settings:**

1. **Four weather kinds.** Make the folder `data/weather` and in it four
   **ItemData** resources, as in step 22, each with an AtlasTexture icon
   on `assets/ui/hud_icons.png`, Region w 16, h 16:

   | File | ID | Display Name | Region x, y |
   | --- | --- | --- | --- |
   | `sun.tres` | `sun` | Sunny | 0, 0 |
   | `cloud.tres` | `cloud` | Cloudy | 16, 0 |
   | `rain.tres` | `rain` | Rain | 32, 0 |
   | `snow.tres` | `snow` | Snow | 48, 0 |

   They live outside `data/items`, so `ItemData.find()` never finds them
   and the bag never lists the weather.
2. **Four tables** in `data/loot`, one per season, each line with Least
   and Most 1:

   | Table | sun | cloud | rain | snow |
   | --- | --- | --- | --- | --- |
   | `weather_spring.tres` | 5 | 3 | 3 | |
   | `weather_summer.tres` | 7 | 2 | 2 | |
   | `weather_autumn.tres` | 4 | 4 | 4 | |
   | `weather_winter.tres` | 3 | 4 | | 4 |

   Until step 26 picks the season, the game uses summer's.
3. **The falling weather.** Make `res://scenes/weather.tscn` with a
   **Node2D** root `Weather`, Z Index 100, and `scripts/weather.gd`
   (below):
   - a **TextureRect** `Fall`: Size 320 × 180, Stretch Mode **Tile**,
     Mouse Filter **Ignore**, and Texture a **New AtlasTexture** with
     Atlas `assets/art/weather.png` and Region 0, 0, 64, 64 (the first
     frame of the rain);
   - an **AudioStreamPlayer** `RainSound` with `sfx_rain.wav`, Bus `SFX`.
4. **On the farm.** In `farm.tscn`, instance `weather.tscn` as a child
   of `Farm`, after `World` and before `DayLight`, so the day's light
   tints the rain too.
5. **On the HUD.** In `hud.tscn`, add a **TextureRect** `Weather` to
   `Week/Row` between `Day` and `Days`, Stretch Mode **Keep Aspect
   Centered**.
6. **The forecast board.** Open `scenes/places/forecast_board.tscn` and
   attach a new script, `scripts/forecast_board.gd` (below). Then add:
   - a **Sprite2D** `Forecast` as a child of `Picture`, at (56, −20):
     Texture `assets/ui/hud_icons.png`, Region Enabled, Rect 0, 0, 16,
     16, on the board's paper;
   - an **Area2D** `Reach` with `reach.gd` at (56, 84), Collision Layer
     none, Mask 2, and a **CollisionShape2D** `Shape`, a CircleShape2D of
     radius 16.

   Connect `Reach`'s `used` to `_on_reach_used`.

**Code:** replace `scripts/game.gd` with this. `WEATHER`, `SUNNY`,
`weather()`, `weather_kind()` and `_rain_on_soil()` are new, and
`start_day()` waters the soil on a rainy morning:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the day and the time of
## day, the week's seed, what the farmer carries, and where they stand. An
## autoload, reached as Game.

## Emitted when the clock passes the hour: 7 at 07:00.
signal hour_changed(hour: int)
## Emitted when the clock reaches 24:00. It stands there until start_day().
signal day_ended
## Emitted when a new day starts at 06:00, with its number.
signal day_started(day: int)
## Emitted when what the farmer carries changes.
signal items_changed

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The minute of the day a day starts at: 06:00.
const DAY_START := 6 * 60
## What the farmer carries at the start of a week: seeds for the field.
const START_ITEMS := {"seeds_turnip": 6, "seeds_bean": 4, "seeds_pumpkin": 2}
## Game minutes that pass in one real second: an hour every 15 seconds.
const MINUTES_PER_SECOND := 4.0
## Midnight, the end of a day: the clock stops there until the next day.
const DAY_END := 24 * 60
## The days in a week. The fair is on the last.
const WEEK_DAYS := 7
## The hens in the yard.
const HENS := 3
## The fair: on the week's last day, from 09:00 until 18:00.
const FAIR_OPENS := 9 * 60
const FAIR_CLOSES := 18 * 60
## The longest seed the keyboard takes: letters, digits and spaces.
const SEED_LENGTH := 12
## The version of the outside's layout. Raise it whenever a change would
## deal one seed's places into other lots: a week saved before is then
## refused, not loaded onto a farm that has moved.
const LAYOUT_VERSION := 1
## The wood's forage: summer's table (step 26 lets the seed pick the
## season), and how many lie out each morning.
const FORAGE: LootTable = preload("res://data/loot/forage_summer.tres")
const FORAGE_LEAST := 8
const FORAGE_MOST := 12
## What the neighbour may give: their own table.
const GIFTS: LootTable = preload("res://data/loot/gifts.tres")
## What the chests hold, and how many stand out each morning, of which
## about one in four is iron.
const WOODEN_CHEST: LootTable = preload("res://data/loot/wooden_chest.tres")
const IRON_CHEST: LootTable = preload("res://data/loot/iron_chest.tres")
const CHESTS_LEAST := 1
const CHESTS_MOST := 3
const IRON_CHANCE := 0.25
## The weather's table: summer's until step 26 lets the seed pick the
## season. Its lines are ItemData too, kept in data/weather/, where the
## bag never looks.
const WEATHER: LootTable = preload("res://data/loot/weather_summer.tres")
## A week without a seed (a test, or a scene run on its own) stays sunny.
const SUNNY: ItemData = preload("res://data/weather/sun.tres")
## What the judge wants in the basket, and how many of each.
const FAIR_LIST := {"turnip": 2, "bean": 1, "egg": 1, "pumpkin": 1}

## True while a week is being played: the Farm sets it. On the title screen
## the clock stands still.
var running := false


func _ready() -> void:
	# Whoever gains an item says so on the bus; Game is the one that keeps
	# it. Events is an autoload too, so it exists by now, wherever it is in
	# the autoload list.
	Events.item_gained.connect(add_item)
	Saves.version = SAVE_VERSION
	# A new week: day 1 at 06:00, no seed yet, the first seeds in the bag,
	# outside by the farmhouse door ("spot" empty means the map's start).
	# "seed_text" is the seed as typed; "forage_taken" the numbers of the
	# forage picked up today; "gift_day" the day of the neighbour's last gift;
	# "chests_opened" the spots of the chests opened today.
	Saves.defaults = {"day": 1, "minute": DAY_START, "seed": 0, "seed_text": "",
			"layout_version": LAYOUT_VERSION, "items": START_ITEMS, "map": "outside", "spot": [], "facing": "down",
			"soil": {}, "eggs": {}, "forage_taken": [], "gift_day": 0, "chests_opened": []}


# The clock moves on by the real time since the last frame, whatever the
# frame rate. Game is an autoload, so pausing the tree stops it too.
func _process(delta: float) -> void:
	if running and minute() < DAY_END:
		set_minute(minute() + delta * MINUTES_PER_SECOND)


## The day of the week, 1 to 7.
func day() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("day", 1))


## The time of day in minutes since midnight: 390.0 is 06:30.
func minute() -> float:
	return float(Saves.state.get("minute", DAY_START))


## Sets the clock, and says so when that passes an hour or reaches midnight.
## The clock never goes past 24:00.
func set_minute(value: float) -> void:
	var before := minute()
	var after := minf(value, DAY_END)
	Saves.state["minute"] = after
	# Every hour passed is announced, even if one frame passes two.
	for hour in range(floori(before / 60.0) + 1, floori(after / 60.0) + 1):
		hour_changed.emit(hour)
	if before < DAY_END and after >= DAY_END:
		day_ended.emit()


## The next morning: the next day at 06:00. The crops grow overnight first;
## then the hens lay, and the wood has new forage, none of it taken yet.
func start_day() -> void:
	_grow_crops()
	Saves.state["day"] = day() + 1
	Saves.state["minute"] = float(DAY_START)
	_lay_eggs()
	if weather() == "rain":
		_rain_on_soil()
	Saves.state["forage_taken"] = []
	Saves.state["chests_opened"] = []
	day_started.emit(day())


# Each hen lays an egg half the time, somewhere in the yard. The places are
# fractions of the yard, 0 to 1, so the yard's size is the hen house's
# business. Yesterday's eggs that weren't picked up are gone. The rolls
# come from the day's own "eggs" stream: nothing else moves them.
func _lay_eggs() -> void:
	var rng := rng_for(day(), "eggs")
	var laid := {}
	for hen in HENS:
		if rng.randf() < 0.5:
			laid[str(hen)] = [rng.randf(), rng.randf()]
	Saves.state["eggs"] = laid


## The numbers of this morning's forage that have been picked up. A loaded
## save holds them as floats, 2.0, so they're made whole numbers again.
func forage_taken() -> Array[int]:
	var taken: Array[int] = []
	for index: Variant in Saves.state.get("forage_taken", []):
		taken.append(int(index))
	return taken


## Records that a forage item, by its number this morning, was picked up.
func take_forage(index: int) -> void:
	var taken := forage_taken()
	taken.append(index)
	Saves.state["forage_taken"] = taken


## The neighbour's gift today, {"item": ItemData, "count": 2}: drawn from
## the day's own stream, so it is the same whatever hour you call.
func todays_gift() -> Dictionary:
	return GIFTS.roll(rng_for(day(), "gift"))


## True once today's gift has been given.
func gift_taken() -> bool:
	return int(Saves.state.get("gift_day", 0)) == day()


## Gives today's gift through the bus and returns it, or {} if it was given
## already. The save keeps the day of the last gift, so tomorrow there is
## another without anything to reset.
func take_gift() -> Dictionary:
	if gift_taken():
		return {}
	var gift := todays_gift()
	Saves.state["gift_day"] = day()
	Events.item_gained.emit((gift["item"] as ItemData).id, gift["count"])
	return gift


## True if today's chest on the week's chest spot with this number has
## been opened.
func chest_opened(number: int) -> bool:
	for opened: Variant in Saves.state.get("chests_opened", []):
		if int(opened) == number:
			return true
	return false


## What today's chest on the spot with this number holds, {"item":
## ItemData, "count": 3}, from its own stream: opening another chest first
## changes nothing.
func chest_contents(number: int, iron: bool) -> Dictionary:
	var table := IRON_CHEST if iron else WOODEN_CHEST
	return table.roll(rng_for(day(), "chest:%d" % number))


## Opens today's chest on the spot with this number: gives what it holds
## through the bus and returns it, or {} if it was opened already.
func open_chest(number: int, iron: bool) -> Dictionary:
	if chest_opened(number):
		return {}
	var found := chest_contents(number, iron)
	var opened: Array = (Saves.state.get("chests_opened", []) as Array).duplicate()
	opened.append(number)
	Saves.state["chests_opened"] = opened
	Events.item_gained.emit((found["item"] as ItemData).id, found["count"])
	return found


## This morning's eggs still in the yard: the hen's number to where it lies.
func eggs() -> Dictionary:
	return Saves.state.get("eggs", {})


## Takes the egg a hen laid out of the yard.
func take_egg(hen: String) -> void:
	var left := eggs().duplicate()
	left.erase(hen)
	Saves.state["eggs"] = left


## The weather on a day, by id: "sun", "cloud", "rain" or "snow"; today's
## when no day is given. Each day's comes from its own stream, so
## tomorrow's is already known: the forecast board reads it.
func weather(on_day := -1) -> String:
	return weather_kind(on_day).id


## The weather on a day as its ItemData, for the name and the icon.
func weather_kind(on_day := -1) -> ItemData:
	if seed_text() == "":
		return SUNNY
	var which := day() if on_day < 0 else on_day
	return WEATHER.roll(rng_for(which, "weather"))["item"]


# Rain waters every tilled cell for the day, as the can would.
func _rain_on_soil() -> void:
	var soil := _soil().duplicate(true)
	for key: String in soil:
		(soil[key] as Dictionary)["wet"] = true
	Saves.state["soil"] = soil


# The night: a watered crop grows a stage; one left dry two nights running
# wilts; a ready crop waits. Then every tile dries out.
func _grow_crops() -> void:
	var soil := _soil().duplicate(true)
	for key: String in soil:
		var data: Dictionary = soil[key]
		var crop_id := String(data.get("crop", ""))
		if crop_id != "" and not data.get("wilted", false) and int(data["stage"]) < crop(crop_id).days():
			if data.get("wet", false):
				data["stage"] = int(data["stage"]) + 1
				data["dry"] = 0
			else:
				data["dry"] = int(data.get("dry", 0)) + 1
				if data["dry"] >= 2:
					data["wilted"] = true
		data["wet"] = false
	Saves.state["soil"] = soil


## The week's seed: the same seed, the same week.
func run_seed() -> int:
	return int(Saves.state.get("seed", 0))


## The seed as the player typed it, for the pause menu: "" until one is set.
func seed_text() -> String:
	return String(Saves.state.get("seed_text", ""))


## Sets the week's seed from what the player typed. Nothing at all picks a
## number at random, from the global generator: the one roll that should
## be different every time.
func set_seed_text(typed: String) -> void:
	var text := typed.strip_edges()
	if text == "":
		text = str(randi() % 1000000)
	Saves.state["seed_text"] = text
	Saves.state["seed"] = seed_from_text(text)


## A generator of its own for one use on one day: the seed, the day and the
## use's name hashed together, so each use draws from a stream of its own
## and drawing more for one never moves another. Day 0 is for what lasts
## the whole week, such as the layout: rng_for(0, "layout").
func rng_for(day_number: int, stream: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_from_text("%d:%d:%s" % [run_seed(), day_number, stream])
	return rng


## Shuffles an array in place with the generator given. Array.shuffle()
## takes none: it draws from the global generator, so a week would come out
## differently every run. This is Fisher-Yates: from the last item back to
## the second, each swaps with one at or before it, which makes every order
## as likely as any other.
func shuffle(items: Array, rng: RandomNumberGenerator) -> void:
	for i in range(items.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var held: Variant = items[i]
		items[i] = items[j]
		items[j] = held


## True if the week was saved with this layout of the outside: a save from
## before the version changed would put its places somewhere else.
func layout_matches() -> bool:
	return int(Saves.state.get("layout_version", 0)) == LAYOUT_VERSION


## The number a seed's text stands for. Digits alone are that number, so a
## seed read off the pause menu can be typed back in; anything else is
## hashed in capitals, so "Meadow" and "MEADOW" are the same seed.
func seed_from_text(text: String) -> int:
	if text.is_valid_int():
		return text.to_int()
	# FNV-1a, 32 bits: a hash of our own, so a word shared between players
	# gives the same number in every version of Godot. It stays below 2^32,
	# a number the JSON save keeps exactly.
	var number := 2166136261
	for byte in text.to_upper().to_utf8_buffer():
		number = ((number ^ byte) * 16777619) & 0xFFFFFFFF
	return number


## How many of an item the farmer carries: count("seeds_bean").
func count(item: String) -> int:
	return int((Saves.state.get("items", START_ITEMS) as Dictionary).get(item, 0))


## Gives the farmer some of an item, or takes some away with a negative
## amount. An item the farmer has none of left is dropped from the list.
## Every item the farmer has, in the order they first got it.
func carried() -> Array[String]:
	var ids: Array[String] = []
	ids.assign((Saves.state.get("items", START_ITEMS) as Dictionary).keys())
	return ids


func add_item(item: String, amount: int) -> void:
	var items: Dictionary = (Saves.state.get("items", START_ITEMS) as Dictionary).duplicate()
	var left := count(item) + amount
	if left > 0:
		items[item] = left
	else:
		items.erase(item)
	Saves.state["items"] = items
	items_changed.emit()


## The fair's list: item to how many.
func fair_list() -> Dictionary:
	return FAIR_LIST


## True when the farmer carries everything on the fair's list.
func basket_full() -> bool:
	for item: String in fair_list():
		if count(item) < int(fair_list()[item]):
			return false
	return true


## True on the fair's day, from 09:00 until 18:00.
func fair_open() -> bool:
	return day() == WEEK_DAYS and minute() >= FAIR_OPENS and minute() < FAIR_CLOSES


## True once the fair has closed: 18:00 on the last day, or later.
func fair_over() -> bool:
	return day() > WEEK_DAYS or (day() == WEEK_DAYS and minute() >= FAIR_CLOSES)


## The map the farmer is on, by its scene's name: "outside".
func map() -> String:
	return str(Saves.state.get("map", "outside"))


## Records the map the farmer is on now.
func set_map(map_name: String) -> void:
	Saves.state["map"] = map_name


## True if the save says where the farmer stands; false for a new week,
## which starts at the map's start.
func has_spot() -> bool:
	return (Saves.state.get("spot", []) as Array).size() == 2


## Where the farmer stands on the map, in pixels.
func spot() -> Vector2:
	var at: Array = Saves.state.get("spot", [0, 0])
	return Vector2(float(at[0]), float(at[1]))


## The way the farmer faces: "down", "up", "right" or "left".
func facing() -> String:
	return str(Saves.state.get("facing", "down"))


## Records where the farmer stands and the way they face, so a save puts
## them back there.
func set_spot(at: Vector2, face: String) -> void:
	Saves.state["spot"] = [at.x, at.y]
	Saves.state["facing"] = face


## The time as a clock shows it: 390.0 is "06:30", 1440.0 "24:00".
func clock_text(minutes: float) -> String:
	var whole := floori(minutes + 0.001)
	return "%02d:%02d" % [floori(whole / 60.0), whole % 60]


## The field's tilled cells. The save keeps them as "x,y" keys, as JSON
## keys must be strings.
func tilled_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for key: String in _soil():
		var parts := key.split(",")
		cells.append(Vector2i(int(parts[0]), int(parts[1])))
	return cells


func is_tilled(cell: Vector2i) -> bool:
	return _soil().has(_key(cell))


## Records a field cell as tilled: dry, nothing planted.
func till(cell: Vector2i) -> void:
	_set_soil(cell, {"wet": false, "crop": "", "stage": 0, "dry": 0})


## The watered cells.
func wet_cells() -> Array[Vector2i]:
	return tilled_cells().filter(func(cell: Vector2i) -> bool: return is_wet(cell))


func is_wet(cell: Vector2i) -> bool:
	return bool(_soil_at(cell).get("wet", false))


## Waters a tilled cell.
func water(cell: Vector2i) -> void:
	var data := _soil_at(cell)
	data["wet"] = true
	_set_soil(cell, data)


## The crop planted in a cell, by id ("turnip"), or "" for none.
func crop_at(cell: Vector2i) -> String:
	return String(_soil_at(cell).get("crop", ""))


## How far the crop in a cell has grown: 0 for a seed.
func crop_stage(cell: Vector2i) -> int:
	return int(_soil_at(cell).get("stage", 0))


## True if the crop in a cell went dry too long.
func is_wilted(cell: Vector2i) -> bool:
	return bool(_soil_at(cell).get("wilted", false))


## True if the crop in a cell is ready to pick.
func is_ready(cell: Vector2i) -> bool:
	var crop_id := crop_at(cell)
	return crop_id != "" and not is_wilted(cell) and crop_stage(cell) >= crop(crop_id).days()


## Takes the crop out of a cell, picked or dug up: the soil stays tilled.
func clear_crop(cell: Vector2i) -> void:
	var data := _soil_at(cell)
	data["crop"] = ""
	data["stage"] = 0
	data["dry"] = 0
	data.erase("wilted")
	_set_soil(cell, data)


## Plants a crop, by id, in a tilled cell.
func plant(cell: Vector2i, crop_id: String) -> void:
	var data := _soil_at(cell)
	data["crop"] = crop_id
	data["stage"] = 0
	data["dry"] = 0
	_set_soil(cell, data)


## A crop's data, by id: data/crops/turnip.tres for "turnip".
func crop(crop_id: String) -> CropData:
	return load("res://data/crops/%s.tres" % crop_id) as CropData


func _soil() -> Dictionary:
	return Saves.state.get("soil", {})


# One cell's soil, a copy to change and give back to _set_soil.
func _soil_at(cell: Vector2i) -> Dictionary:
	return (_soil().get(_key(cell), {}) as Dictionary).duplicate()


# Saves.state's dictionaries are never changed in place: a copy is changed
# and put back, so a dictionary from the save (or from defaults) stays as
# it was until this line.
func _set_soil(cell: Vector2i, data: Dictionary) -> void:
	var soil := _soil().duplicate(true)
	soil[_key(cell)] = data
	Saves.state["soil"] = soil


func _key(cell: Vector2i) -> String:
	return "%d,%d" % [cell.x, cell.y]
```

Make `scripts/weather.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The day's rain or snow, falling over the screen while the farmer is
## outside: one 64 px cell of weather.png tiled over the screen, its four
## frames played in turn. It is drawn in the world, above the map, so the
## day's light tints it too; the HUD's layer stays on top.

const CELL := 64
const FRAMES := 4
## Each falling kind's row on weather.png and how long a frame lasts.
const FALLS := {"rain": [0, 0.08], "snow": [1, 0.2]}

## False inside a building: no weather there. The Farm sets it.
var outdoors := true:
	set(value):
		outdoors = value
		_start()

var _row := 0
var _frame_time := 0.1
var _frame := 0
var _time := 0.0

@onready var _fall: TextureRect = $Fall
@onready var _cell: AtlasTexture = _fall.texture
@onready var _sound: AudioStreamPlayer = $RainSound


func _ready() -> void:
	Game.day_started.connect(_start.unbind(1))
	_start()


# Shows today's fall, if any, and plays the rain's sound.
func _start() -> void:
	if not is_node_ready():
		return
	var kind := Game.weather()
	visible = outdoors and FALLS.has(kind)
	if visible:
		_row = FALLS[kind][0]
		_frame_time = FALLS[kind][1]
		_show_frame()
	if visible and kind == "rain":
		if not _sound.playing:
			_sound.play()
	else:
		_sound.stop()


func _process(delta: float) -> void:
	if not visible:
		return
	# Over the screen wherever the camera is, even where it stops at the
	# map's edges.
	var camera := get_viewport().get_camera_2d()
	if camera != null:
		position = camera.get_screen_center_position() - get_viewport().get_visible_rect().size / 2
	_time += delta
	if _time >= _frame_time:
		_time -= _frame_time
		_frame = (_frame + 1) % FRAMES
		_show_frame()


# Moves the AtlasTexture's region to this frame's cell; the TextureRect
# tiles that cell, not the whole sheet.
func _show_frame() -> void:
	_cell.region = Rect2(_frame * CELL, _row * CELL, CELL, CELL)
```

Make `scripts/forecast_board.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The forecast board by the farmhouse: it shows tomorrow's weather, which
## the seed has already decided, and reads it out when the farmer uses it.

@onready var _forecast: Sprite2D = $Picture/Forecast


func _ready() -> void:
	Game.day_started.connect(_show.unbind(1))
	_show()


func _show() -> void:
	_forecast.region_rect = (Game.weather_kind(Game.day() + 1).icon as AtlasTexture).region


# Connected in the Node dock: the Reach's used.
func _on_reach_used() -> void:
	Toast.show_message("Tomorrow: %s" % Game.weather_kind(Game.day() + 1).display_name)
```

Replace `scripts/farm.gd` with this. `_show_map()` now tells the weather
whether the farmer is outside:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The farm: the scene the game plays in. It holds the farmer and the menus,
## and shows one map at a time: the outside, or the inside of a building.
## Going through a door fades to black, swaps the map and fades back; so
## does a night's sleep, which ends in bed the next morning.

## Where the maps' scenes are: each is named after its map.
const MAP_PATH := "res://scenes/maps/%s.tscn"
## How long the screen takes to go black between maps, and to come back.
const FADE_TIME := 0.25
## How long the night takes to fall, and the morning to come.
const NIGHT_TIME := 1.0
## The first minute the bed lets the farmer sleep: 18:00.
const SLEEP_FROM := 18 * 60
## Seconds between the end of the week and the end screen, for the jingle.
const END_WAIT := 1.5

## The map on show.
var map: Map

## The fade between two maps, while it runs.
var _fade: Tween

@onready var _world: Node2D = $World
@onready var _farmer: Farmer = $World/Farmer
@onready var _hud: Hud = $HUD
@onready var _weather: Node2D = $Weather
@onready var _black: ColorRect = $Fade/Black
@onready var _door_sound: AudioStreamPlayer = $Fade/DoorSound
@onready var _sleep_sound: AudioStreamPlayer = $Fade/SleepSound
@onready var _morning_sound: AudioStreamPlayer = $Fade/MorningSound
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _end_screen: EndScreen = $EndScreen
@onready var _music: AudioStreamPlayer = $Music
@onready var _win_sound: AudioStreamPlayer = $WinSound
@onready var _lose_sound: AudioStreamPlayer = $LoseSound


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	# Game is an autoload, so its signals reach any scene: here, midnight.
	Game.day_ended.connect(_on_day_ended)
	Game.hour_changed.connect(_on_hour_changed)
	_farmer.tool_used.connect(_on_tool_used)
	_farmer.tool_changed.connect(_hud.show_tool)
	_farmer.interacted.connect(_on_interacted)
	# The pause menu shows the seed as it was typed, to share the week.
	if Game.seed_text() != "":
		_pause_menu.footer = "Seed: %s" % Game.seed_text()
	Game.running = true
	_show_map(Game.map())
	# Continue puts the farmer back where they were; a new week starts them
	# outside, at the farmhouse door.
	if Game.has_spot():
		_farmer.place(Game.spot(), Game.facing())
	else:
		_farmer.place(map.door(&"farmhouse").exit_position(), "down")
	# A week loaded after the fair closed is already lost.
	if Game.fair_over():
		_lose.call_deferred()
	print("Random, Timers and Cooldowns ready: slot %d, day %d, %s, %s" % [
			Saves.slot, Game.day(), Game.clock_text(Game.minute()), Game.map()])


# Leaving the farm, for the title or a test: the clock stops.
func _exit_tree() -> void:
	Game.running = false


# Puts a map in the World, under the farmer, and keeps the camera inside it.
func _show_map(map_name: String) -> void:
	map = (load(MAP_PATH % map_name) as PackedScene).instantiate() as Map
	_world.add_child(map)
	# First in the World: the World sorts its children by y, the map's
	# buildings and trees with the farmer, and the map's own ground layers
	# are drawn below them all by their z index.
	_world.move_child(map, 0)
	# Connected at run time: the map didn't exist until now.
	map.door_entered.connect(_on_door_entered)
	map.used.connect(_on_used)
	_farmer.set_limits(map.size)
	Game.set_map(map_name)
	# Rain and snow fall outside only.
	_weather.set(&"outdoors", map_name == "outside")


# Fades to black over a time, frees the map on show, calls arrive (which
# shows the next one), and fades back in. The farmer stands still meanwhile.
func _change_map(time: float, arrive: Callable) -> void:
	_farmer.set_physics_process(false)
	var old_map := map
	_fade = create_tween()
	_fade.tween_property(_black, ^"color:a", 1.0, time)
	_fade.tween_callback(old_map.queue_free)
	# tween_await (new in 4.7) holds the tween until the old map has left
	# the tree, so the two maps are never in the World together.
	_fade.tween_await(old_map.tree_exited).set_timeout(1.0)
	_fade.tween_callback(arrive)
	_fade.tween_property(_black, ^"color:a", 0.0, time)
	_fade.tween_callback(_farmer.set_physics_process.bind(true))


func _on_door_entered(to_map: String, to_door: StringName) -> void:
	# One change at a time: a door touched during a fade is ignored.
	if _fade != null and _fade.is_running():
		return
	_door_sound.play()
	_change_map(FADE_TIME, _arrive.bind(to_map, to_door))


# The middle of a door's fade, with the screen black: the new map, and the
# farmer just out of its door, facing away from it.
func _arrive(to_map: String, to_door: StringName) -> void:
	_show_map(to_map)
	var door := map.door(to_door)
	_farmer.place(door.exit_position(), "up" if door.exit.y < 0 else "down")


func _on_used(what: StringName) -> void:
	match what:
		&"Bed":
			if Game.minute() >= SLEEP_FROM:
				_sleep()
			else:
				Toast.show_message("Too early for bed: you can sleep from 18:00.")
		&"NoticeBoard":
			Toast.show_message("The fair, day 7, 09:00 to 18:00. Bring %s." % _list_text(Game.fair_list()))
		&"Judge":
			_on_stall()


# The judge's stall: on the fair's day, in its hours, a full basket wins.
func _on_stall() -> void:
	if not Game.fair_open():
		Toast.show_message("The judge comes on day 7, 09:00 to 18:00.")
		return
	var missing := {}
	var wanted := Game.fair_list()
	for item: String in wanted:
		if Game.count(item) < int(wanted[item]):
			missing[item] = int(wanted[item]) - Game.count(item)
	if not missing.is_empty():
		Toast.show_message("Still missing: %s." % _list_text(missing))
		return
	_farmer.set_physics_process(false)
	_end_run(_win_sound, "First prize!", "The judge loves your basket.")


# "2 turnips, 1 bean and 1 egg" from {"turnip": 2, "bean": 1, "egg": 1}.
func _list_text(items: Dictionary) -> String:
	var parts: Array[String] = []
	for item: String in items:
		var amount := int(items[item])
		parts.append("%d %s%s" % [amount, item, "s" if amount > 1 else ""])
	if parts.size() == 1:
		return parts[0]
	return ", ".join(parts.slice(0, -1)) + " and " + parts[-1]


# 18:00 on the last day: the fair closes, and a week without a prize is lost.
func _on_hour_changed(_hour: int) -> void:
	if Game.fair_over():
		_lose()


func _lose() -> void:
	_farmer.set_physics_process(false)
	_end_run(_lose_sound, "The fair is over", "The judge has gone home. Next week, then.")


# Ends the week, won or lost: the clock stops, a jingle, a moment to take it
# in, then the end screen, which pauses everything and leads to the title.
func _end_run(jingle: AudioStreamPlayer, heading: String, message: String) -> void:
	# Only once, and no pausing from here on: a save now would keep a week
	# that is over.
	if _pause_menu.process_mode == Node.PROCESS_MODE_DISABLED:
		return
	_pause_menu.process_mode = Node.PROCESS_MODE_DISABLED
	Game.running = false
	_music.stop()
	jingle.play()
	await get_tree().create_timer(END_WAIT, false).timeout
	_end_screen.open(heading, message)


# A tool works on the map's field, if the map has one.
func _on_tool_used(tool: String, at: Vector2) -> void:
	var field := map.field()
	if field == null:
		return
	match Farmer.kind_of(tool):
		"hoe":
			field.till(at)
		"can":
			field.water(at)
		"seeds":
			if Game.count(tool) <= 0:
				Toast.show_message("No seeds of that kind left.")
			elif field.plant(at, Game.crop(tool.trim_prefix("seeds_"))):
				Game.add_item(tool, -1)


# Interact in front of a ready crop picks it.
func _on_interacted(at: Vector2) -> void:
	var field := map.field()
	if field != null and field.harvest(at):
		_farmer.pick_up()


# 24:00: the farmer falls asleep wherever they are. If a door's fade is
# running, the night waits for it.
func _on_day_ended() -> void:
	if _fade != null and _fade.is_running():
		await _fade.finished
	_sleep()


# The night: the clock stops, the screen goes slowly black, and the next day
# starts in the farmhouse, the farmer by their bed.
func _sleep() -> void:
	Game.running = false
	_sleep_sound.play()
	_change_map(NIGHT_TIME, _wake)


func _wake() -> void:
	Game.start_day()
	_show_map("farmhouse_inside")
	_farmer.place(map.spot(&"Bed"), "down")
	_morning_sound.play()
	Game.running = true


# Just before a save: where the farmer stands is where Continue will put them.
func _on_saving() -> void:
	Game.set_spot(_farmer.position, _farmer.facing)
```

And replace `scripts/hud.gd` with this. `show_day()` shows the day's
weather beside its number:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The farm's heads-up display, drawn over the map: the clock, the day's
## weather and the week as seven boxes with the fair on the last, the
## fair's basket, the tool bar, and the bag with what the farmer has
## gathered.

const ICONS := preload("res://assets/ui/hud_icons.png")
## Where each kind of day box is on the icon sheet.
const DAY_BOX := Rect2(32, 16, 16, 16)
const DAY_PAST := Rect2(48, 16, 16, 16)
const DAY_TODAY := Rect2(64, 16, 16, 16)
const DAY_FAIR := Rect2(80, 16, 16, 16)
const RINGS := preload("res://assets/ui/hud_rings.png")
const SLOT := Rect2(0, 0, 24, 24)
const SLOT_SELECTED := Rect2(24, 0, 24, 24)
const ITEMS := preload("res://assets/art/items.png")
## Each tool's icon on items.png.
const TOOL_ICONS := {"hoe": Rect2(96, 32, 16, 16), "can": Rect2(112, 32, 16, 16),
		"seeds_turnip": Rect2(64, 0, 16, 16), "seeds_bean": Rect2(80, 0, 16, 16),
		"seeds_pumpkin": Rect2(96, 0, 16, 16)}
## The basket and the tick on hud_icons.png.
const BASKET := Rect2(96, 16, 16, 16)
const TICK := Rect2(112, 16, 16, 16)
## The clock's sun and moon.
const CLOCK_DAY := Rect2(0, 16, 16, 16)
const CLOCK_NIGHT := Rect2(16, 16, 16, 16)

@onready var _time: Label = $Clock/Row/Time
@onready var _clock_icon: AtlasTexture = ($Clock/Row/Icon as TextureRect).texture
@onready var _day: Label = $Week/Row/Day
@onready var _weather: TextureRect = $Week/Row/Weather
@onready var _days: HBoxContainer = $Week/Row/Days
@onready var _tools: HBoxContainer = $Tools
@onready var _bag: PanelContainer = $Bag
@onready var _bag_row: HBoxContainer = $Bag/Row
@onready var _basket_row: HBoxContainer = $Basket/Row


func _ready() -> void:
	# One box a day, made here rather than drawn seven times in the scene.
	for i in Game.WEEK_DAYS:
		var box := TextureRect.new()
		box.texture = _icon(ICONS, DAY_BOX)
		_days.add_child(box)
	Game.day_started.connect(show_day)
	show_day(Game.day())
	for tool in Farmer.TOOLS:
		_tools.add_child(_make_slot(tool))
	Game.items_changed.connect(_show_counts)
	show_tool(Farmer.TOOLS[0])
	_show_counts()


# Every frame, the clock shows the time Game keeps, with a moon at night.
# The HUD pauses with the game, and so does the clock.
func _process(_delta: float) -> void:
	_time.text = Game.clock_text(Game.minute())
	_clock_icon.region = CLOCK_NIGHT if NightLight.is_night(Game.minute()) else CLOCK_DAY


## Shows the week with this day as today: the day's weather, the days gone
## crossed off, and the fair's rosette on the last until it comes.
func show_day(day: int) -> void:
	_day.text = "Day %d" % day
	_weather.texture = Game.weather_kind(day).icon
	for i in _days.get_child_count():
		var box_day := i + 1
		var region := DAY_BOX
		if box_day < day:
			region = DAY_PAST
		elif box_day == day:
			region = DAY_TODAY
		elif box_day == Game.WEEK_DAYS:
			region = DAY_FAIR
		((_days.get_child(i) as TextureRect).texture as AtlasTexture).region = region


## Rings the tool in hand on the tool bar.
func show_tool(tool: String) -> void:
	for slot: TextureRect in _tools.get_children():
		(slot.texture as AtlasTexture).region = SLOT_SELECTED if slot.name == tool else SLOT


# One slot of the tool bar: a ring, the tool's icon in it and, for seeds,
# how many are left. The slot is named after its tool.
func _make_slot(tool: String) -> TextureRect:
	var slot := TextureRect.new()
	slot.name = tool
	slot.texture = _icon(RINGS, SLOT)
	var icon := TextureRect.new()
	icon.texture = _icon(ITEMS, TOOL_ICONS[tool])
	icon.position = Vector2(4, 4)
	slot.add_child(icon)
	if tool.begins_with("seeds_"):
		var count := Label.new()
		count.name = "Count"
		count.position = Vector2(8, 10)
		count.size = Vector2(13, 14)
		count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		slot.add_child(count)
	return slot


# Called whenever what the farmer carries changes: the seed counts on the
# tool bar, and the bag, which lists each gathered item the farmer has.
func _show_counts() -> void:
	for slot in _tools.get_children():
		var count := slot.get_node_or_null("Count") as Label
		if count != null:
			count.text = str(Game.count(slot.name))
	for old in _bag_row.get_children():
		old.free()
	# Every item with an ItemData, in the order the farmer first got them,
	# but for the seeds: the tool bar counts those.
	for item in Game.carried():
		var data := ItemData.find(item)
		if data == null or TOOL_ICONS.has(item):
			continue
		var icon := TextureRect.new()
		icon.name = item
		icon.texture = data.icon
		_bag_row.add_child(icon)
		var count := Label.new()
		count.name = item + "_count"
		count.text = str(Game.count(item))
		_bag_row.add_child(count)
	# An empty bag isn't shown.
	_bag.visible = _bag_row.get_child_count() > 0
	_show_basket()


# The fair's list: each item with how many the farmer has of how many the
# judge wants, or a tick once there are enough.
func _show_basket() -> void:
	for old in _basket_row.get_children():
		old.free()
	var basket := TextureRect.new()
	basket.texture = _icon(ICONS, BASKET)
	_basket_row.add_child(basket)
	var wanted := Game.fair_list()
	for item: String in wanted:
		var icon := TextureRect.new()
		icon.texture = ItemData.find(item).icon
		_basket_row.add_child(icon)
		var need := int(wanted[item])
		if Game.count(item) >= need:
			var tick := TextureRect.new()
			tick.name = item + "_tick"
			tick.texture = _icon(ICONS, TICK)
			_basket_row.add_child(tick)
		else:
			var count := Label.new()
			count.name = item + "_count"
			count.text = "%d/%d" % [Game.count(item), need]
			_basket_row.add_child(count)


# A picture cut from a sheet: an AtlasTexture of its region.
func _icon(sheet: Texture2D, region: Rect2) -> AtlasTexture:
	var icon := AtlasTexture.new()
	icon.atlas = sheet
	icon.region = region
	return icon
```

**Why it works:** the weather is one more stream, `rng_for(day,
"weather")`, and a stream depends only on the seed and the day, never on
what happened before. So `weather_kind(day() + 1)` can roll tomorrow's
weather today and get exactly what tomorrow's own roll will get: that is
all a forecast is. The game never stores the weather: it rolls it again
whenever it asks, and the same stream always gives the same roll. A week
without a seed stays sunny, so the tests from earlier steps, which water
crops by hand, still see the crops they watered.

| Weather | What it does |
| --- | --- |
| Sunny, Cloudy | nothing but the icon |
| Rain | waters every tilled cell in the morning; rain falls outside, with its sound |
| Snow (winter only) | snow falls outside |

**Screenshot:** ![forecast_board.tscn: the board with a sun icon on its paper and the Reach circle under it; Forecast and Reach boxed in the Scene dock, and the Region Rect 0, 0, 16, 16 boxed in the Inspector](../../docs/img/09/step-25.png)

![weather_summer.tres in the Inspector, Entries boxed, and the Chance group boxed: Sun 63.6 %, Cloud 18.2 % and Rain 18.2 %](../../docs/img/09/step-25-table.png)

![weather.tscn: the Fall TextureRect selected, 320 by 180 and tiled with rain drops; Fall and RainSound boxed, and Texture (the AtlasTexture) and Stretch Mode Tile boxed in the Inspector](../../docs/img/09/step-25-weather.png)

**Checkpoint:** press **F5** and start a week with the seed `MEADOW`.

1. The HUD shows a weather icon beside the day. Sleep until a day with
   the rain cloud (day 3 with `MEADOW`): rain falls over the farm with its
   patter, and every tilled cell is dark and wet without the can. Go
   into the farmhouse: no rain inside, and the sound stops.
2. Stand below the forecast board by the farmhouse and press **E**: a
   toast says tomorrow's weather, the same picture as on the board.
   Sleep: the day's icon is what the board said.
3. Start another `MEADOW` week: the same days rain.

![10:00 on day 3 with the seed MEADOW: rain falls over the farm, the HUD shows the rain cloud beside Day 3, and the forecast board shows a sun](../../docs/img/09/step-25-game.png)

![The farmer below the forecast board in the rain: a toast reads Tomorrow: Sunny](../../docs/img/09/step-25-game-board.png)

**If it goes wrong:** *A few long streaks fall instead of a shower of
drops.* `Fall`'s Stretch Mode is still **Scale**, which stretches one
64 px cell over the whole screen. Set it to **Tile**: the TextureRect
then repeats the AtlasTexture's cell, only that cell, across its 320 × 180.

**Solution:** [solutions/step-25/](solutions/step-25/)

### Step 26: The season and the fair's list from the seed

**Goal:** let the seed pick the week's season, which repaints the farm's
tiles and sets the forage and the weather, and draw the fair's five items
from weighted tables without repeats, so that every list the game can
draw can be finished by day 7.

**Nodes and settings:**

1. **Five fair tables** in `data/loot`, made as in step 22. The crops:

   | Table | Item | Weight | Least | Most |
   | --- | --- | --- | --- | --- |
   | `fair_crops.tres` | `turnip` | 4 | 1 | 3 |
   | | `bean` | 3 | 1 | 2 |
   | | `pumpkin` | 2 | 1 | 1 |

   And one per season, `fair_spring.tres` to `fair_winter.tres`, each with
   the season's three forage items and the egg, in this order:

   | Line | Weight | Least | Most |
   | --- | --- | --- | --- |
   | the common one (wild leek, blackberry, chestnut, holly) | 4 | 1 | 3 |
   | the second (primrose, chamomile, rosehip, pine cone) | 3 | 1 | 2 |
   | the rare one (morel, honeycomb, porcini, snow root) | 2 | 1 | 1 |
   | `egg` | 3 | 1 | 2 |

   The golden acorn and the chest finds stay off these tables: a week can't
   promise them.
2. **On the HUD.** In `hud.tscn`, add a **TextureRect** `Season` to
   `Week/Row` before `Day`, Stretch Mode **Keep Aspect Centered**.

Nothing else changes in the scenes: the TileSet keeps summer's sheets, and
the code swaps them when the outside loads.

**Code:** replace `scripts/game.gd` with this. `SEASONS`, the tables by
season, `season()`, `eggs_on()`, `forage_on()`, `week_supply()` and the
drawn `fair_list()` are new, and `weather_kind()` reads the season's table:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the day and the time of
## day, the week's seed, what the farmer carries, and where they stand. An
## autoload, reached as Game.

## Emitted when the clock passes the hour: 7 at 07:00.
signal hour_changed(hour: int)
## Emitted when the clock reaches 24:00. It stands there until start_day().
signal day_ended
## Emitted when a new day starts at 06:00, with its number.
signal day_started(day: int)
## Emitted when what the farmer carries changes.
signal items_changed

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The minute of the day a day starts at: 06:00.
const DAY_START := 6 * 60
## What the farmer carries at the start of a week: seeds for the field.
const START_ITEMS := {"seeds_turnip": 6, "seeds_bean": 4, "seeds_pumpkin": 2}
## Game minutes that pass in one real second: an hour every 15 seconds.
const MINUTES_PER_SECOND := 4.0
## Midnight, the end of a day: the clock stops there until the next day.
const DAY_END := 24 * 60
## The days in a week. The fair is on the last.
const WEEK_DAYS := 7
## The hens in the yard.
const HENS := 3
## The fair: on the week's last day, from 09:00 until 18:00.
const FAIR_OPENS := 9 * 60
const FAIR_CLOSES := 18 * 60
## The longest seed the keyboard takes: letters, digits and spaces.
const SEED_LENGTH := 12
## The version of the outside's layout. Raise it whenever a change would
## deal one seed's places into other lots: a week saved before is then
## refused, not loaded onto a farm that has moved.
const LAYOUT_VERSION := 1
## The seasons, in the order the seed's roll counts them. A week without a
## seed is summer's: the season the TileSet was drawn in.
const SEASONS: Array[String] = ["spring", "summer", "autumn", "winter"]
const DEFAULT_SEASON := "summer"
## Each season's forage in the wood, and how many lie out each morning.
const FORAGE: Dictionary[String, LootTable] = {
	"spring": preload("res://data/loot/forage_spring.tres"),
	"summer": preload("res://data/loot/forage_summer.tres"),
	"autumn": preload("res://data/loot/forage_autumn.tres"),
	"winter": preload("res://data/loot/forage_winter.tres"),
}
const FORAGE_LEAST := 8
const FORAGE_MOST := 12
## What the neighbour may give: their own table.
const GIFTS: LootTable = preload("res://data/loot/gifts.tres")
## What the chests hold, and how many stand out each morning, of which
## about one in four is iron.
const WOODEN_CHEST: LootTable = preload("res://data/loot/wooden_chest.tres")
const IRON_CHEST: LootTable = preload("res://data/loot/iron_chest.tres")
const CHESTS_LEAST := 1
const CHESTS_MOST := 3
const IRON_CHANCE := 0.25
## Each season's weather. Its lines are ItemData too, kept in
## data/weather/, where the bag never looks.
const WEATHER: Dictionary[String, LootTable] = {
	"spring": preload("res://data/loot/weather_spring.tres"),
	"summer": preload("res://data/loot/weather_summer.tres"),
	"autumn": preload("res://data/loot/weather_autumn.tres"),
	"winter": preload("res://data/loot/weather_winter.tres"),
}
## A week without a seed (a test, or a scene run on its own) stays sunny.
const SUNNY: ItemData = preload("res://data/weather/sun.tres")
## The fair's list is drawn from two tables, each without repeats: two
## crops, and three of the season's things (its forage and the egg). Only
## what every week can supply is in them: no golden acorn, no chest finds.
const FAIR_CROPS: LootTable = preload("res://data/loot/fair_crops.tres")
const FAIR_CROPS_COUNT := 2
const FAIR_SEASON: Dictionary[String, LootTable] = {
	"spring": preload("res://data/loot/fair_spring.tres"),
	"summer": preload("res://data/loot/fair_summer.tres"),
	"autumn": preload("res://data/loot/fair_autumn.tres"),
	"winter": preload("res://data/loot/fair_winter.tres"),
}
const FAIR_SEASON_COUNT := 3
## The list of a week without a seed: what the judge wants, how many of each.
const FAIR_LIST := {"turnip": 2, "bean": 1, "egg": 1, "pumpkin": 1}

## True while a week is being played: the Farm sets it. On the title screen
## the clock stands still.
var running := false


func _ready() -> void:
	# Whoever gains an item says so on the bus; Game is the one that keeps
	# it. Events is an autoload too, so it exists by now, wherever it is in
	# the autoload list.
	Events.item_gained.connect(add_item)
	Saves.version = SAVE_VERSION
	# A new week: day 1 at 06:00, no seed yet, the first seeds in the bag,
	# outside by the farmhouse door ("spot" empty means the map's start).
	# "seed_text" is the seed as typed; "forage_taken" the numbers of the
	# forage picked up today; "gift_day" the day of the neighbour's last gift;
	# "chests_opened" the spots of the chests opened today.
	Saves.defaults = {"day": 1, "minute": DAY_START, "seed": 0, "seed_text": "",
			"layout_version": LAYOUT_VERSION, "items": START_ITEMS, "map": "outside", "spot": [], "facing": "down",
			"soil": {}, "eggs": {}, "forage_taken": [], "gift_day": 0, "chests_opened": []}


# The clock moves on by the real time since the last frame, whatever the
# frame rate. Game is an autoload, so pausing the tree stops it too.
func _process(delta: float) -> void:
	if running and minute() < DAY_END:
		set_minute(minute() + delta * MINUTES_PER_SECOND)


## The day of the week, 1 to 7.
func day() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("day", 1))


## The time of day in minutes since midnight: 390.0 is 06:30.
func minute() -> float:
	return float(Saves.state.get("minute", DAY_START))


## Sets the clock, and says so when that passes an hour or reaches midnight.
## The clock never goes past 24:00.
func set_minute(value: float) -> void:
	var before := minute()
	var after := minf(value, DAY_END)
	Saves.state["minute"] = after
	# Every hour passed is announced, even if one frame passes two.
	for hour in range(floori(before / 60.0) + 1, floori(after / 60.0) + 1):
		hour_changed.emit(hour)
	if before < DAY_END and after >= DAY_END:
		day_ended.emit()


## The next morning: the next day at 06:00. The crops grow overnight first;
## then the hens lay, and the wood has new forage, none of it taken yet.
func start_day() -> void:
	_grow_crops()
	Saves.state["day"] = day() + 1
	Saves.state["minute"] = float(DAY_START)
	_lay_eggs()
	if weather() == "rain":
		_rain_on_soil()
	Saves.state["forage_taken"] = []
	Saves.state["chests_opened"] = []
	day_started.emit(day())


# This morning's eggs. Yesterday's that weren't picked up are gone.
func _lay_eggs() -> void:
	Saves.state["eggs"] = eggs_on(day())


## The eggs laid on a day: each hen lays half the time, somewhere in the
## yard. The places are fractions of the yard, 0 to 1, so the yard's size
## is the hen house's business. The rolls come from the day's own "eggs"
## stream: nothing else moves them, so the fair can count on them.
func eggs_on(on_day: int) -> Dictionary:
	var rng := rng_for(on_day, "eggs")
	var laid := {}
	for hen in HENS:
		if rng.randf() < 0.5:
			laid[str(hen)] = [rng.randf(), rng.randf()]
	return laid


## The forage put out in the wood on a day: 8 to 12 rolls of the season's
## table, from the day's own "forage" stream, as {"item": ItemData,
## "count": 1}, in the order the wood lays them out. Only the seed and the
## day decide it, so the fair can count on it too.
func forage_on(on_day: int) -> Array[Dictionary]:
	var rng := rng_for(on_day, "forage")
	var table := FORAGE[season()]
	var found: Array[Dictionary] = []
	for index in rng.randi_range(FORAGE_LEAST, FORAGE_MOST):
		found.append(table.roll(rng))
	return found


## The numbers of this morning's forage that have been picked up. A loaded
## save holds them as floats, 2.0, so they're made whole numbers again.
func forage_taken() -> Array[int]:
	var taken: Array[int] = []
	for index: Variant in Saves.state.get("forage_taken", []):
		taken.append(int(index))
	return taken


## Records that a forage item, by its number this morning, was picked up.
func take_forage(index: int) -> void:
	var taken := forage_taken()
	taken.append(index)
	Saves.state["forage_taken"] = taken


## The neighbour's gift today, {"item": ItemData, "count": 2}: drawn from
## the day's own stream, so it is the same whatever hour you call.
func todays_gift() -> Dictionary:
	return GIFTS.roll(rng_for(day(), "gift"))


## True once today's gift has been given.
func gift_taken() -> bool:
	return int(Saves.state.get("gift_day", 0)) == day()


## Gives today's gift through the bus and returns it, or {} if it was given
## already. The save keeps the day of the last gift, so tomorrow there is
## another without anything to reset.
func take_gift() -> Dictionary:
	if gift_taken():
		return {}
	var gift := todays_gift()
	Saves.state["gift_day"] = day()
	Events.item_gained.emit((gift["item"] as ItemData).id, gift["count"])
	return gift


## True if today's chest on the week's chest spot with this number has
## been opened.
func chest_opened(number: int) -> bool:
	for opened: Variant in Saves.state.get("chests_opened", []):
		if int(opened) == number:
			return true
	return false


## What today's chest on the spot with this number holds, {"item":
## ItemData, "count": 3}, from its own stream: opening another chest first
## changes nothing.
func chest_contents(number: int, iron: bool) -> Dictionary:
	var table := IRON_CHEST if iron else WOODEN_CHEST
	return table.roll(rng_for(day(), "chest:%d" % number))


## Opens today's chest on the spot with this number: gives what it holds
## through the bus and returns it, or {} if it was opened already.
func open_chest(number: int, iron: bool) -> Dictionary:
	if chest_opened(number):
		return {}
	var found := chest_contents(number, iron)
	var opened: Array = (Saves.state.get("chests_opened", []) as Array).duplicate()
	opened.append(number)
	Saves.state["chests_opened"] = opened
	Events.item_gained.emit((found["item"] as ItemData).id, found["count"])
	return found


## This morning's eggs still in the yard: the hen's number to where it lies.
func eggs() -> Dictionary:
	return Saves.state.get("eggs", {})


## Takes the egg a hen laid out of the yard.
func take_egg(hen: String) -> void:
	var left := eggs().duplicate()
	left.erase(hen)
	Saves.state["eggs"] = left


## The weather on a day, by id: "sun", "cloud", "rain" or "snow"; today's
## when no day is given. Each day's comes from its own stream, so
## tomorrow's is already known: the forecast board reads it.
func weather(on_day := -1) -> String:
	return weather_kind(on_day).id


## The weather on a day as its ItemData, for the name and the icon.
func weather_kind(on_day := -1) -> ItemData:
	if seed_text() == "":
		return SUNNY
	var which := day() if on_day < 0 else on_day
	return WEATHER[season()].roll(rng_for(which, "weather"))["item"]


# Rain waters every tilled cell for the day, as the can would.
func _rain_on_soil() -> void:
	var soil := _soil().duplicate(true)
	for key: String in soil:
		(soil[key] as Dictionary)["wet"] = true
	Saves.state["soil"] = soil


# The night: a watered crop grows a stage; one left dry two nights running
# wilts; a ready crop waits. Then every tile dries out.
func _grow_crops() -> void:
	var soil := _soil().duplicate(true)
	for key: String in soil:
		var data: Dictionary = soil[key]
		var crop_id := String(data.get("crop", ""))
		if crop_id != "" and not data.get("wilted", false) and int(data["stage"]) < crop(crop_id).days():
			if data.get("wet", false):
				data["stage"] = int(data["stage"]) + 1
				data["dry"] = 0
			else:
				data["dry"] = int(data.get("dry", 0)) + 1
				if data["dry"] >= 2:
					data["wilted"] = true
		data["wet"] = false
	Saves.state["soil"] = soil


## The week's seed: the same seed, the same week.
func run_seed() -> int:
	return int(Saves.state.get("seed", 0))


## The seed as the player typed it, for the pause menu: "" until one is set.
func seed_text() -> String:
	return String(Saves.state.get("seed_text", ""))


## Sets the week's seed from what the player typed. Nothing at all picks a
## number at random, from the global generator: the one roll that should
## be different every time.
func set_seed_text(typed: String) -> void:
	var text := typed.strip_edges()
	if text == "":
		text = str(randi() % 1000000)
	Saves.state["seed_text"] = text
	Saves.state["seed"] = seed_from_text(text)


## A generator of its own for one use on one day: the seed, the day and the
## use's name hashed together, so each use draws from a stream of its own
## and drawing more for one never moves another. Day 0 is for what lasts
## the whole week, such as the layout: rng_for(0, "layout").
func rng_for(day_number: int, stream: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_from_text("%d:%d:%s" % [run_seed(), day_number, stream])
	return rng


## Shuffles an array in place with the generator given. Array.shuffle()
## takes none: it draws from the global generator, so a week would come out
## differently every run. This is Fisher-Yates: from the last item back to
## the second, each swaps with one at or before it, which makes every order
## as likely as any other.
func shuffle(items: Array, rng: RandomNumberGenerator) -> void:
	for i in range(items.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var held: Variant = items[i]
		items[i] = items[j]
		items[j] = held


## True if the week was saved with this layout of the outside: a save from
## before the version changed would put its places somewhere else.
func layout_matches() -> bool:
	return int(Saves.state.get("layout_version", 0)) == LAYOUT_VERSION


## The number a seed's text stands for. Digits alone are that number, so a
## seed read off the pause menu can be typed back in; anything else is
## hashed in capitals, so "Meadow" and "MEADOW" are the same seed.
func seed_from_text(text: String) -> int:
	if text.is_valid_int():
		return text.to_int()
	# FNV-1a, 32 bits: a hash of our own, so a word shared between players
	# gives the same number in every version of Godot. It stays below 2^32,
	# a number the JSON save keeps exactly.
	var number := 2166136261
	for byte in text.to_upper().to_utf8_buffer():
		number = ((number ^ byte) * 16777619) & 0xFFFFFFFF
	return number


## How many of an item the farmer carries: count("seeds_bean").
func count(item: String) -> int:
	return int((Saves.state.get("items", START_ITEMS) as Dictionary).get(item, 0))


## Gives the farmer some of an item, or takes some away with a negative
## amount. An item the farmer has none of left is dropped from the list.
## Every item the farmer has, in the order they first got it.
func carried() -> Array[String]:
	var ids: Array[String] = []
	ids.assign((Saves.state.get("items", START_ITEMS) as Dictionary).keys())
	return ids


func add_item(item: String, amount: int) -> void:
	var items: Dictionary = (Saves.state.get("items", START_ITEMS) as Dictionary).duplicate()
	var left := count(item) + amount
	if left > 0:
		items[item] = left
	else:
		items.erase(item)
	Saves.state["items"] = items
	items_changed.emit()


## The week's season, from the week's own "season" stream.
func season() -> String:
	if seed_text() == "":
		return DEFAULT_SEASON
	return SEASONS[rng_for(0, "season").randi_range(0, SEASONS.size() - 1)]


## The fair's list: item to how many. The week's "fair" stream draws two
## crops, then three of the season's things, each table without repeats.
## A week without a seed keeps the hand list.
func fair_list() -> Dictionary:
	if seed_text() == "":
		return FAIR_LIST
	var rng := rng_for(0, "fair")
	var wanted := {}
	# The season's things are drawn from what this week puts out, so the list
	# never asks for more than the week gives.
	for drawn: Dictionary in FAIR_CROPS.draw(rng, FAIR_CROPS_COUNT) + FAIR_SEASON[season()].draw(rng, FAIR_SEASON_COUNT, week_supply()):
		wanted[(drawn["item"] as ItemData).id] = drawn["count"]
	return wanted


## What the week puts out for the fair, item to how many: the eggs the hens
## lay and the forage on the paths, from day 1 to the fair's day. Crops
## aren't in it: they grow from the seeds the farmer starts with.
func week_supply() -> Dictionary:
	var supply := {"egg": 0}
	for each_day in range(1, WEEK_DAYS + 1):
		supply["egg"] = int(supply["egg"]) + eggs_on(each_day).size()
		for found: Dictionary in forage_on(each_day):
			var id := (found["item"] as ItemData).id
			supply[id] = int(supply.get(id, 0)) + int(found["count"])
	return supply


## True when the farmer carries everything on the fair's list.
func basket_full() -> bool:
	for item: String in fair_list():
		if count(item) < int(fair_list()[item]):
			return false
	return true


## True on the fair's day, from 09:00 until 18:00.
func fair_open() -> bool:
	return day() == WEEK_DAYS and minute() >= FAIR_OPENS and minute() < FAIR_CLOSES


## True once the fair has closed: 18:00 on the last day, or later.
func fair_over() -> bool:
	return day() > WEEK_DAYS or (day() == WEEK_DAYS and minute() >= FAIR_CLOSES)


## The map the farmer is on, by its scene's name: "outside".
func map() -> String:
	return str(Saves.state.get("map", "outside"))


## Records the map the farmer is on now.
func set_map(map_name: String) -> void:
	Saves.state["map"] = map_name


## True if the save says where the farmer stands; false for a new week,
## which starts at the map's start.
func has_spot() -> bool:
	return (Saves.state.get("spot", []) as Array).size() == 2


## Where the farmer stands on the map, in pixels.
func spot() -> Vector2:
	var at: Array = Saves.state.get("spot", [0, 0])
	return Vector2(float(at[0]), float(at[1]))


## The way the farmer faces: "down", "up", "right" or "left".
func facing() -> String:
	return str(Saves.state.get("facing", "down"))


## Records where the farmer stands and the way they face, so a save puts
## them back there.
func set_spot(at: Vector2, face: String) -> void:
	Saves.state["spot"] = [at.x, at.y]
	Saves.state["facing"] = face


## The time as a clock shows it: 390.0 is "06:30", 1440.0 "24:00".
func clock_text(minutes: float) -> String:
	var whole := floori(minutes + 0.001)
	return "%02d:%02d" % [floori(whole / 60.0), whole % 60]


## The field's tilled cells. The save keeps them as "x,y" keys, as JSON
## keys must be strings.
func tilled_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for key: String in _soil():
		var parts := key.split(",")
		cells.append(Vector2i(int(parts[0]), int(parts[1])))
	return cells


func is_tilled(cell: Vector2i) -> bool:
	return _soil().has(_key(cell))


## Records a field cell as tilled: dry, nothing planted.
func till(cell: Vector2i) -> void:
	_set_soil(cell, {"wet": false, "crop": "", "stage": 0, "dry": 0})


## The watered cells.
func wet_cells() -> Array[Vector2i]:
	return tilled_cells().filter(func(cell: Vector2i) -> bool: return is_wet(cell))


func is_wet(cell: Vector2i) -> bool:
	return bool(_soil_at(cell).get("wet", false))


## Waters a tilled cell.
func water(cell: Vector2i) -> void:
	var data := _soil_at(cell)
	data["wet"] = true
	_set_soil(cell, data)


## The crop planted in a cell, by id ("turnip"), or "" for none.
func crop_at(cell: Vector2i) -> String:
	return String(_soil_at(cell).get("crop", ""))


## How far the crop in a cell has grown: 0 for a seed.
func crop_stage(cell: Vector2i) -> int:
	return int(_soil_at(cell).get("stage", 0))


## True if the crop in a cell went dry too long.
func is_wilted(cell: Vector2i) -> bool:
	return bool(_soil_at(cell).get("wilted", false))


## True if the crop in a cell is ready to pick.
func is_ready(cell: Vector2i) -> bool:
	var crop_id := crop_at(cell)
	return crop_id != "" and not is_wilted(cell) and crop_stage(cell) >= crop(crop_id).days()


## Takes the crop out of a cell, picked or dug up: the soil stays tilled.
func clear_crop(cell: Vector2i) -> void:
	var data := _soil_at(cell)
	data["crop"] = ""
	data["stage"] = 0
	data["dry"] = 0
	data.erase("wilted")
	_set_soil(cell, data)


## Plants a crop, by id, in a tilled cell.
func plant(cell: Vector2i, crop_id: String) -> void:
	var data := _soil_at(cell)
	data["crop"] = crop_id
	data["stage"] = 0
	data["dry"] = 0
	_set_soil(cell, data)


## A crop's data, by id: data/crops/turnip.tres for "turnip".
func crop(crop_id: String) -> CropData:
	return load("res://data/crops/%s.tres" % crop_id) as CropData


func _soil() -> Dictionary:
	return Saves.state.get("soil", {})


# One cell's soil, a copy to change and give back to _set_soil.
func _soil_at(cell: Vector2i) -> Dictionary:
	return (_soil().get(_key(cell), {}) as Dictionary).duplicate()


# Saves.state's dictionaries are never changed in place: a copy is changed
# and put back, so a dictionary from the save (or from defaults) stays as
# it was until this line.
func _set_soil(cell: Vector2i, data: Dictionary) -> void:
	var soil := _soil().duplicate(true)
	soil[_key(cell)] = data
	Saves.state["soil"] = soil


func _key(cell: Vector2i) -> String:
	return "%d,%d" % [cell.x, cell.y]
```

Replace `scripts/loot_table.gd` with this. `draw()` is new:

```gdscript
# SPDX-License-Identifier: MIT
@tool
class_name LootTable
extends Resource
## A table to draw items from, each line with a weight: a Resource made and
## edited in the Inspector, which shows each line's chance as a percentage
## under Chance. roll() draws a line with the generator it is given, so a
## seeded generator gives the same draws every time.

## The lines. Change a weight and the chances below update at once.
@export var entries: Array[LootEntry] = []:
	set(value):
		for old in entries:
			if old != null and old.changed.is_connected(_on_entry_changed):
				old.changed.disconnect(_on_entry_changed)
		entries = value
		for entry in entries:
			if entry != null:
				entry.changed.connect(_on_entry_changed)
		_on_entry_changed()


## Draws a line and how many of its item come: {"item": ItemData, "count": 2}.
## Empty when nothing can come up (no lines, or every weight 0).
func roll(rng: RandomNumberGenerator) -> Dictionary:
	# rand_weighted() prints an error for an empty list, so no lines is
	# answered first.
	if entries.is_empty():
		return {}
	var index := rng.rand_weighted(weights())
	if index < 0:
		return {}
	var entry := entries[index]
	return {"item": entry.item, "count": rng.randi_range(entry.least, entry.most)}


## Draws up to how_many different lines, each with its chance among the
## lines still left: a line once drawn is set aside, as a card drawn from a
## deck is. Fewer come back when fewer lines can come up.
## With a supply (item id to how many the player can get; an item it doesn't
## name, none), a line the supply can't fill even at its least is set aside
## and another drawn, and no count is more than the supply.
func draw(rng: RandomNumberGenerator, how_many: int, supply := {}) -> Array[Dictionary]:
	var left := weights()
	var drawn: Array[Dictionary] = []
	if entries.is_empty():
		return drawn
	while drawn.size() < how_many:
		var index := rng.rand_weighted(left)
		if index < 0:
			break
		left[index] = 0.0
		var entry := entries[index]
		var count := rng.randi_range(entry.least, entry.most)
		if not supply.is_empty():
			var can_have := int(supply.get(entry.item.id, 0))
			if can_have < entry.least:
				continue
			count = mini(count, can_have)
		drawn.append({"item": entry.item, "count": count})
	return drawn


## Each line's weight, in order: what rand_weighted() takes.
func weights() -> PackedFloat32Array:
	var all := PackedFloat32Array()
	for entry in entries:
		all.append(entry.weight if entry != null else 0.0)
	return all


## A line's chance of coming up in one roll, from 0 to 100.
func chance(index: int) -> float:
	var total := 0.0
	for weight in weights():
		total += weight
	if total <= 0.0:
		return 0.0
	return weights()[index] / total * 100.0


# Extra properties for the Inspector only: a Chance group with one line per
# entry, read-only and never saved (no PROPERTY_USAGE_STORAGE).
func _get_property_list() -> Array[Dictionary]:
	var list: Array[Dictionary] = [{"name": "Chance", "type": TYPE_NIL,
			"usage": PROPERTY_USAGE_GROUP, "hint_string": "chance_"}]
	for index in entries.size():
		list.append({"name": _chance_name(index), "type": TYPE_STRING,
				"usage": PROPERTY_USAGE_EDITOR | PROPERTY_USAGE_READ_ONLY})
	return list


# What the Inspector reads for those properties: "48.0 %".
func _get(property: StringName) -> Variant:
	for index in entries.size():
		if property == _chance_name(index):
			return "%.1f %%" % chance(index)
	return null


# chance_blackberry, or chance_3 for a line with no item yet.
func _chance_name(index: int) -> StringName:
	var entry := entries[index]
	if entry == null or entry.item == null or entry.item.id == "":
		return StringName("chance_%d" % index)
	return StringName("chance_" + entry.item.id)


func _on_entry_changed() -> void:
	notify_property_list_changed()
	emit_changed()
```

Replace `scripts/outside.gd` with this. `_wear_season()` is new, and
`_spread_forage()` takes its items from `Game.forage_on()`:

```gdscript
# SPDX-License-Identifier: MIT
extends Map
## The outside: the farm, the wood and the village. The week's seed deals the
## places into the lots, the same way every time for one seed, and a dirt
## path is painted from each door down to the lane or the street. The seed
## grows the wood too, from noise, picks the season, whose sheets the tiles
## wear, and each morning the day's own stream puts forage in its
## clearings. Only the seed is saved, with what was picked up today:
## Continue builds the same farm, wood and forage again.

## How many of the farm's lots, the first ones, lie beside the lane. The
## farmhouse always gets one of them.
const LANE_LOTS := 4
## The places dealt into the farm's lots, the farmhouse first, and into the
## village's, by their names in Places.
const FARM_PLACES: Array[StringName] = [&"Farmhouse", &"Field", &"HenHouse", &"Well", &"Pond", &"ForecastBoard"]
const VILLAGE_PLACES: Array[StringName] = [&"Church", &"NeighbourHouse", &"Stall"]
## The TileSet's path terrain: terrain set 0, terrain 0.
const PATH_SET := 0
const PATH := 0
## The longest path from a door to the lane, in cells.
const LONGEST_PATH := 8
## The wood: every cell east of the stream. The lane comes in at the gate.
const WOOD := Rect2i(42, 0, 22, 48)
const WOOD_GATE := Vector2i(42, 16)
## The noise's frequency: lower makes bigger clumps and clearings. Cells
## where the noise is above TREE_LEVEL get a tree; it runs from -1 to 1.
const WOOD_FREQUENCY := 0.12
const TREE_LEVEL := 0.0
## The trees sheet's source in the TileSet, and its three trees: oak, pine
## and birch (the bush, stump, rock and log after them stay for decoration).
const TREE_SOURCE := 2
const TREE_KINDS := 3

## The TileSet's sheets that change with the season, by source ID: each is
## assets/art/tiles_<kind>_<season>.png, every season with the same layout.
const SEASON_SHEETS := {0: "ground", 1: "walls", 2: "trees"}
## The forage scene, one per item lying in the wood.
const FORAGE_SCENE := preload("res://scenes/forage.tscn")
## The chest scene, and how many spots in the wood chests can stand on.
const CHEST_SCENE := preload("res://scenes/chest.tscn")
const CHEST_SPOTS := 8

## The wood's cells the farmer can walk to, once the wood has grown: where
## the forage and the chests go. Empty in a week without a seed.
var clearings: Array[Vector2i] = []
## The week's chest spots: cells of the clearings, kept free of forage.
var chest_spots: Array[Vector2i] = []

@onready var _ground: TileMapLayer = $Ground
@onready var _decor: TileMapLayer = $Decor
@onready var _places: Node2D = $Places
@onready var _farm_lots: Node2D = $FarmLots
@onready var _village_lots: Node2D = $VillageLots
@onready var _forage: Node2D = $Forage
@onready var _chests: Node2D = $Chests


func _ready() -> void:
	_wear_season()
	# A week without a seed (this scene run on its own with F6, or a test)
	# keeps the places where you put them by hand.
	if Game.seed_text() != "":
		var rng := Game.rng_for(0, "layout")
		_deal(FARM_PLACES, _farm_lots, LANE_LOTS, rng)
		_deal(VILLAGE_PLACES, _village_lots, 0, rng)
		_plant_wood()
		_pick_chest_spots()
		_spread_forage()
		_place_chests()
	for found: Door in find_children("*", "Door", true, false):
		_paint_path(found)
	# Map's _ready finds the doors and reaches, wherever they now stand.
	super()


## Which lot each place gets, by number: one lot each out of lot_count,
## never two the same. With first_lots above 0, the first place gets one
## of the first first_lots lots, and the others share what is left.
static func deal(place_count: int, lot_count: int, first_lots: int, rng: RandomNumberGenerator) -> Array[int]:
	var left: Array[int] = []
	left.assign(range(lot_count))
	var picked: Array[int] = []
	if first_lots > 0:
		var first := rng.randi_range(0, first_lots - 1)
		picked.append(first)
		left.erase(first)
	Game.shuffle(left, rng)
	for lot in left:
		if picked.size() == place_count:
			break
		picked.append(lot)
	return picked


## Grows a wood from a seed, in an area: a tree wherever the noise is high,
## except on the cells in keep_open (the lane). A flood fill from the gate
## finds every open cell the farmer can walk to; from any it can't reach,
## a way is cut through the trees towards the gate. Returns the trees and
## the reachable cells, as {"trees": [...], "clearings": [...]}.
static func grow_wood(seed_number: int, area: Rect2i, gate: Vector2i, keep_open: Dictionary) -> Dictionary:
	# Noise changes smoothly from cell to cell, so neighbours get much the
	# same value: trees grow in clumps, with clearings between them. A roll
	# per cell would scatter them like salt.
	var noise := FastNoiseLite.new()
	noise.seed = seed_number
	noise.frequency = WOOD_FREQUENCY
	var trees := {}
	for x in range(area.position.x, area.end.x):
		for y in range(area.position.y, area.end.y):
			var cell := Vector2i(x, y)
			if not keep_open.has(cell) and noise.get_noise_2d(x, y) > TREE_LEVEL:
				trees[cell] = true
	var reached := {}
	_flood(reached, gate, area, trees)
	for x in range(area.position.x, area.end.x):
		for y in range(area.position.y, area.end.y):
			var cell := Vector2i(x, y)
			if trees.has(cell) or reached.has(cell):
				continue
			# A clearing the farmer can't reach: cut a way from it, across
			# towards the gate and then up or down, until it meets ground
			# already reached. Then the clearing and the way join the rest.
			var step := cell
			while not reached.has(step):
				trees.erase(step)
				if step.x != gate.x:
					step.x += signi(gate.x - step.x)
				else:
					step.y += signi(gate.y - step.y)
			_flood(reached, cell, area, trees)
	return {"trees": trees.keys(), "clearings": reached.keys()}


# A flood fill: from start, adds every open cell in the area that can be
# walked to, a step up, down, left or right at a time, to reached.
static func _flood(reached: Dictionary, start: Vector2i, area: Rect2i, trees: Dictionary) -> void:
	reached[start] = true
	var waiting: Array[Vector2i] = [start]
	while not waiting.is_empty():
		var cell: Vector2i = waiting.pop_back()
		for side: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var next := cell + side
			if area.has_point(next) and not trees.has(next) and not reached.has(next):
				reached[next] = true
				waiting.append(next)


# Dresses the farm for the week's season: each seasonal source in the
# TileSet gets that season's sheet. Every tile keeps its place, collision
# and terrain; only the picture changes. The TileSet is one resource, so
# the field's soil, on the same TileSet, changes with it.
func _wear_season() -> void:
	for source_id: int in SEASON_SHEETS:
		var source := _ground.tile_set.get_source(source_id) as TileSetAtlasSource
		source.texture = load("res://assets/art/tiles_%s_%s.png" % [SEASON_SHEETS[source_id], Game.season()])


# Clears the wood painted by hand and grows the seed's instead, each tree an
# oak, a pine or a birch from a stream of its own.
func _plant_wood() -> void:
	var lane := {}
	for x in range(WOOD.position.x, WOOD.end.x):
		for y in range(WOOD.position.y, WOOD.end.y):
			var cell := Vector2i(x, y)
			_decor.erase_cell(cell)
			if _is_path(cell):
				lane[cell] = true
	var wood := grow_wood(Game.run_seed(), WOOD, WOOD_GATE, lane)
	var rng := Game.rng_for(0, "wood")
	for cell: Vector2i in wood["trees"]:
		_decor.set_cell(cell, TREE_SOURCE, Vector2i(rng.randi_range(0, TREE_KINDS - 1), 0))
	clearings.assign(wood["clearings"])


# The week's eight chest spots, from the week's "chest_spots" stream: the
# clearing cells in sight, shuffled, and the first eight taken.
func _pick_chest_spots() -> void:
	var cells := clearings.filter(_in_sight)
	Game.shuffle(cells, Game.rng_for(0, "chest_spots"))
	chest_spots.assign(cells.slice(0, CHEST_SPOTS))


# This morning's chests, from the day's "chests" stream: one to three of
# the week's spots, never one twice (the spots' numbers shuffled and the
# first ones taken), each iron about one time in four. A chest opened today
# stands open.
func _place_chests() -> void:
	var rng := Game.rng_for(Game.day(), "chests")
	var order: Array = range(chest_spots.size())
	Game.shuffle(order, rng)
	for number: int in order.slice(0, rng.randi_range(Game.CHESTS_LEAST, Game.CHESTS_MOST)):
		var chest := CHEST_SCENE.instantiate()
		chest.set(&"spot", number)
		chest.set(&"iron", rng.randf() < Game.IRON_CHANCE)
		chest.position = _ground.map_to_local(chest_spots[number])
		_chests.add_child(chest)


# This morning's forage, Game.forage_on(today): each item on a clearing
# cell of its own, none twice. The cells are shuffled by the day's own
# "forage_cells" stream and the first ones taken. An item picked up today
# keeps its number, so the ones after it keep their places, but isn't put
# out again.
func _spread_forage() -> void:
	var cells := clearings.filter(_in_sight)
	# The chest spots stay free, so a chest never stands on forage.
	cells = cells.filter(func(cell: Vector2i) -> bool: return cell not in chest_spots)
	Game.shuffle(cells, Game.rng_for(Game.day(), "forage_cells"))
	var taken := Game.forage_taken()
	var found := Game.forage_on(Game.day())
	for index in found.size():
		if index in taken:
			continue
		var forage := FORAGE_SCENE.instantiate()
		forage.set(&"item", found[index]["item"])
		forage.set(&"count", found[index]["count"])
		forage.set(&"index", index)
		forage.position = _ground.map_to_local(cells[index])
		_forage.add_child(forage)


# True for a clearing cell where forage can be seen: off the lane, and with
# no tree in the two rows below it, whose leaves would hide it.
func _in_sight(cell: Vector2i) -> bool:
	if _is_path(cell):
		return false
	for x in range(cell.x - 1, cell.x + 2):
		for y in range(cell.y + 1, cell.y + 3):
			if _decor.get_cell_source_id(Vector2i(x, y)) != -1:
				return false
	return true


# Moves each place onto the lot dealt to it: the lot's marker stands where
# the place's top-left corner goes.
func _deal(places: Array[StringName], lots: Node2D, first_lots: int, rng: RandomNumberGenerator) -> void:
	var dealt := deal(places.size(), lots.get_child_count(), first_lots, rng)
	for i in places.size():
		var place := _places.get_node(NodePath(places[i])) as Node2D
		place.position = (lots.get_child(dealt[i]) as Node2D).position


# A path from the door's cell straight down until it meets a path, the lane
# or the street. set_cells_terrain_path chooses each cell's tile as the
# Line tool does, the cell it meets included, so the two join.
func _paint_path(start: Door) -> void:
	var cell := _ground.local_to_map(_ground.to_local(start.global_position))
	var cells: Array[Vector2i] = []
	while not _is_path(cell) and cells.size() < LONGEST_PATH:
		cells.append(cell)
		cell.y += 1
	cells.append(cell)
	_ground.set_cells_terrain_path(cells, PATH_SET, PATH)


func _is_path(cell: Vector2i) -> bool:
	var data := _ground.get_cell_tile_data(cell)
	return data != null and data.terrain_set == PATH_SET and data.terrain == PATH
```

Replace `scripts/hud.gd` with this. `show_day()` shows the season:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The farm's heads-up display, drawn over the map: the clock, the season,
## the day's weather and the week as seven boxes with the fair on the last, the
## fair's basket, the tool bar, and the bag with what the farmer has
## gathered.

const ICONS := preload("res://assets/ui/hud_icons.png")
## Where each kind of day box is on the icon sheet.
const DAY_BOX := Rect2(32, 16, 16, 16)
const DAY_PAST := Rect2(48, 16, 16, 16)
const DAY_TODAY := Rect2(64, 16, 16, 16)
const DAY_FAIR := Rect2(80, 16, 16, 16)
const RINGS := preload("res://assets/ui/hud_rings.png")
const SLOT := Rect2(0, 0, 24, 24)
const SLOT_SELECTED := Rect2(24, 0, 24, 24)
const ITEMS := preload("res://assets/art/items.png")
## Each tool's icon on items.png.
const TOOL_ICONS := {"hoe": Rect2(96, 32, 16, 16), "can": Rect2(112, 32, 16, 16),
		"seeds_turnip": Rect2(64, 0, 16, 16), "seeds_bean": Rect2(80, 0, 16, 16),
		"seeds_pumpkin": Rect2(96, 0, 16, 16)}
## The basket and the tick on hud_icons.png.
const BASKET := Rect2(96, 16, 16, 16)
const TICK := Rect2(112, 16, 16, 16)
## Each season's icon on hud_icons.png, after the weather's.
const SEASON_ICONS := {"spring": Rect2(64, 0, 16, 16), "summer": Rect2(80, 0, 16, 16),
		"autumn": Rect2(96, 0, 16, 16), "winter": Rect2(112, 0, 16, 16)}
## The clock's sun and moon.
const CLOCK_DAY := Rect2(0, 16, 16, 16)
const CLOCK_NIGHT := Rect2(16, 16, 16, 16)

@onready var _time: Label = $Clock/Row/Time
@onready var _clock_icon: AtlasTexture = ($Clock/Row/Icon as TextureRect).texture
@onready var _season: TextureRect = $Week/Row/Season
@onready var _day: Label = $Week/Row/Day
@onready var _weather: TextureRect = $Week/Row/Weather
@onready var _days: HBoxContainer = $Week/Row/Days
@onready var _tools: HBoxContainer = $Tools
@onready var _bag: PanelContainer = $Bag
@onready var _bag_row: HBoxContainer = $Bag/Row
@onready var _basket_row: HBoxContainer = $Basket/Row


func _ready() -> void:
	# One box a day, made here rather than drawn seven times in the scene.
	for i in Game.WEEK_DAYS:
		var box := TextureRect.new()
		box.texture = _icon(ICONS, DAY_BOX)
		_days.add_child(box)
	Game.day_started.connect(show_day)
	show_day(Game.day())
	for tool in Farmer.TOOLS:
		_tools.add_child(_make_slot(tool))
	Game.items_changed.connect(_show_counts)
	show_tool(Farmer.TOOLS[0])
	_show_counts()


# Every frame, the clock shows the time Game keeps, with a moon at night.
# The HUD pauses with the game, and so does the clock.
func _process(_delta: float) -> void:
	_time.text = Game.clock_text(Game.minute())
	_clock_icon.region = CLOCK_NIGHT if NightLight.is_night(Game.minute()) else CLOCK_DAY


## Shows the week with this day as today: the season, the day's weather,
## the days gone crossed off, and the fair's rosette on the last until it
## comes.
func show_day(day: int) -> void:
	_season.texture = _icon(ICONS, SEASON_ICONS[Game.season()])
	_day.text = "Day %d" % day
	_weather.texture = Game.weather_kind(day).icon
	for i in _days.get_child_count():
		var box_day := i + 1
		var region := DAY_BOX
		if box_day < day:
			region = DAY_PAST
		elif box_day == day:
			region = DAY_TODAY
		elif box_day == Game.WEEK_DAYS:
			region = DAY_FAIR
		((_days.get_child(i) as TextureRect).texture as AtlasTexture).region = region


## Rings the tool in hand on the tool bar.
func show_tool(tool: String) -> void:
	for slot: TextureRect in _tools.get_children():
		(slot.texture as AtlasTexture).region = SLOT_SELECTED if slot.name == tool else SLOT


# One slot of the tool bar: a ring, the tool's icon in it and, for seeds,
# how many are left. The slot is named after its tool.
func _make_slot(tool: String) -> TextureRect:
	var slot := TextureRect.new()
	slot.name = tool
	slot.texture = _icon(RINGS, SLOT)
	var icon := TextureRect.new()
	icon.texture = _icon(ITEMS, TOOL_ICONS[tool])
	icon.position = Vector2(4, 4)
	slot.add_child(icon)
	if tool.begins_with("seeds_"):
		var count := Label.new()
		count.name = "Count"
		count.position = Vector2(8, 10)
		count.size = Vector2(13, 14)
		count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		slot.add_child(count)
	return slot


# Called whenever what the farmer carries changes: the seed counts on the
# tool bar, and the bag, which lists each gathered item the farmer has.
func _show_counts() -> void:
	for slot in _tools.get_children():
		var count := slot.get_node_or_null("Count") as Label
		if count != null:
			count.text = str(Game.count(slot.name))
	for old in _bag_row.get_children():
		old.free()
	# Every item with an ItemData, in the order the farmer first got them,
	# but for the seeds: the tool bar counts those.
	for item in Game.carried():
		var data := ItemData.find(item)
		if data == null or TOOL_ICONS.has(item):
			continue
		var icon := TextureRect.new()
		icon.name = item
		icon.texture = data.icon
		_bag_row.add_child(icon)
		var count := Label.new()
		count.name = item + "_count"
		count.text = str(Game.count(item))
		_bag_row.add_child(count)
	# An empty bag isn't shown.
	_bag.visible = _bag_row.get_child_count() > 0
	_show_basket()


# The fair's list: each item with how many the farmer has of how many the
# judge wants, or a tick once there are enough.
func _show_basket() -> void:
	for old in _basket_row.get_children():
		old.free()
	var basket := TextureRect.new()
	basket.texture = _icon(ICONS, BASKET)
	_basket_row.add_child(basket)
	var wanted := Game.fair_list()
	for item: String in wanted:
		var icon := TextureRect.new()
		icon.texture = ItemData.find(item).icon
		_basket_row.add_child(icon)
		var need := int(wanted[item])
		if Game.count(item) >= need:
			var tick := TextureRect.new()
			tick.name = item + "_tick"
			tick.texture = _icon(ICONS, TICK)
			_basket_row.add_child(tick)
		else:
			var count := Label.new()
			count.name = item + "_count"
			count.text = "%d/%d" % [Game.count(item), need]
			_basket_row.add_child(count)


# A picture cut from a sheet: an AtlasTexture of its region.
func _icon(sheet: Texture2D, region: Rect2) -> AtlasTexture:
	var icon := AtlasTexture.new()
	icon.atlas = sheet
	icon.region = region
	return icon
```

And replace `scripts/farm.gd` with this. `_list_text()` names each item
by its ItemData, now that the list can hold any of them:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The farm: the scene the game plays in. It holds the farmer and the menus,
## and shows one map at a time: the outside, or the inside of a building.
## Going through a door fades to black, swaps the map and fades back; so
## does a night's sleep, which ends in bed the next morning.

## Where the maps' scenes are: each is named after its map.
const MAP_PATH := "res://scenes/maps/%s.tscn"
## How long the screen takes to go black between maps, and to come back.
const FADE_TIME := 0.25
## How long the night takes to fall, and the morning to come.
const NIGHT_TIME := 1.0
## The first minute the bed lets the farmer sleep: 18:00.
const SLEEP_FROM := 18 * 60
## Seconds between the end of the week and the end screen, for the jingle.
const END_WAIT := 1.5

## The map on show.
var map: Map

## The fade between two maps, while it runs.
var _fade: Tween

@onready var _world: Node2D = $World
@onready var _farmer: Farmer = $World/Farmer
@onready var _hud: Hud = $HUD
@onready var _weather: Node2D = $Weather
@onready var _black: ColorRect = $Fade/Black
@onready var _door_sound: AudioStreamPlayer = $Fade/DoorSound
@onready var _sleep_sound: AudioStreamPlayer = $Fade/SleepSound
@onready var _morning_sound: AudioStreamPlayer = $Fade/MorningSound
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _end_screen: EndScreen = $EndScreen
@onready var _music: AudioStreamPlayer = $Music
@onready var _win_sound: AudioStreamPlayer = $WinSound
@onready var _lose_sound: AudioStreamPlayer = $LoseSound


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	# Game is an autoload, so its signals reach any scene: here, midnight.
	Game.day_ended.connect(_on_day_ended)
	Game.hour_changed.connect(_on_hour_changed)
	_farmer.tool_used.connect(_on_tool_used)
	_farmer.tool_changed.connect(_hud.show_tool)
	_farmer.interacted.connect(_on_interacted)
	# The pause menu shows the seed as it was typed, to share the week.
	if Game.seed_text() != "":
		_pause_menu.footer = "Seed: %s" % Game.seed_text()
	Game.running = true
	_show_map(Game.map())
	# Continue puts the farmer back where they were; a new week starts them
	# outside, at the farmhouse door.
	if Game.has_spot():
		_farmer.place(Game.spot(), Game.facing())
	else:
		_farmer.place(map.door(&"farmhouse").exit_position(), "down")
	# A week loaded after the fair closed is already lost.
	if Game.fair_over():
		_lose.call_deferred()
	print("Random, Timers and Cooldowns ready: slot %d, day %d, %s, %s" % [
			Saves.slot, Game.day(), Game.clock_text(Game.minute()), Game.map()])


# Leaving the farm, for the title or a test: the clock stops.
func _exit_tree() -> void:
	Game.running = false


# Puts a map in the World, under the farmer, and keeps the camera inside it.
func _show_map(map_name: String) -> void:
	map = (load(MAP_PATH % map_name) as PackedScene).instantiate() as Map
	_world.add_child(map)
	# First in the World: the World sorts its children by y, the map's
	# buildings and trees with the farmer, and the map's own ground layers
	# are drawn below them all by their z index.
	_world.move_child(map, 0)
	# Connected at run time: the map didn't exist until now.
	map.door_entered.connect(_on_door_entered)
	map.used.connect(_on_used)
	_farmer.set_limits(map.size)
	Game.set_map(map_name)
	# Rain and snow fall outside only.
	_weather.set(&"outdoors", map_name == "outside")


# Fades to black over a time, frees the map on show, calls arrive (which
# shows the next one), and fades back in. The farmer stands still meanwhile.
func _change_map(time: float, arrive: Callable) -> void:
	_farmer.set_physics_process(false)
	var old_map := map
	_fade = create_tween()
	_fade.tween_property(_black, ^"color:a", 1.0, time)
	_fade.tween_callback(old_map.queue_free)
	# tween_await (new in 4.7) holds the tween until the old map has left
	# the tree, so the two maps are never in the World together.
	_fade.tween_await(old_map.tree_exited).set_timeout(1.0)
	_fade.tween_callback(arrive)
	_fade.tween_property(_black, ^"color:a", 0.0, time)
	_fade.tween_callback(_farmer.set_physics_process.bind(true))


func _on_door_entered(to_map: String, to_door: StringName) -> void:
	# One change at a time: a door touched during a fade is ignored.
	if _fade != null and _fade.is_running():
		return
	_door_sound.play()
	_change_map(FADE_TIME, _arrive.bind(to_map, to_door))


# The middle of a door's fade, with the screen black: the new map, and the
# farmer just out of its door, facing away from it.
func _arrive(to_map: String, to_door: StringName) -> void:
	_show_map(to_map)
	var door := map.door(to_door)
	_farmer.place(door.exit_position(), "up" if door.exit.y < 0 else "down")


func _on_used(what: StringName) -> void:
	match what:
		&"Bed":
			if Game.minute() >= SLEEP_FROM:
				_sleep()
			else:
				Toast.show_message("Too early for bed: you can sleep from 18:00.")
		&"NoticeBoard":
			Toast.show_message("The fair, day 7, 09:00 to 18:00. Bring %s." % _list_text(Game.fair_list()))
		&"Judge":
			_on_stall()


# The judge's stall: on the fair's day, in its hours, a full basket wins.
func _on_stall() -> void:
	if not Game.fair_open():
		Toast.show_message("The judge comes on day 7, 09:00 to 18:00.")
		return
	var missing := {}
	var wanted := Game.fair_list()
	for item: String in wanted:
		if Game.count(item) < int(wanted[item]):
			missing[item] = int(wanted[item]) - Game.count(item)
	if not missing.is_empty():
		Toast.show_message("Still missing: %s." % _list_text(missing))
		return
	_farmer.set_physics_process(false)
	_end_run(_win_sound, "First prize!", "The judge loves your basket.")


# "Turnip x2, Wild leek x1 and Egg x1" from {"turnip": 2, "wild_leek": 1,
# "egg": 1}: each item by the name in its ItemData.
func _list_text(items: Dictionary) -> String:
	var parts: Array[String] = []
	for item: String in items:
		parts.append("%s x%d" % [ItemData.find(item).display_name, int(items[item])])
	if parts.size() == 1:
		return parts[0]
	return ", ".join(parts.slice(0, -1)) + " and " + parts[-1]


# 18:00 on the last day: the fair closes, and a week without a prize is lost.
func _on_hour_changed(_hour: int) -> void:
	if Game.fair_over():
		_lose()


func _lose() -> void:
	_farmer.set_physics_process(false)
	_end_run(_lose_sound, "The fair is over", "The judge has gone home. Next week, then.")


# Ends the week, won or lost: the clock stops, a jingle, a moment to take it
# in, then the end screen, which pauses everything and leads to the title.
func _end_run(jingle: AudioStreamPlayer, heading: String, message: String) -> void:
	# Only once, and no pausing from here on: a save now would keep a week
	# that is over.
	if _pause_menu.process_mode == Node.PROCESS_MODE_DISABLED:
		return
	_pause_menu.process_mode = Node.PROCESS_MODE_DISABLED
	Game.running = false
	_music.stop()
	jingle.play()
	await get_tree().create_timer(END_WAIT, false).timeout
	_end_screen.open(heading, message)


# A tool works on the map's field, if the map has one.
func _on_tool_used(tool: String, at: Vector2) -> void:
	var field := map.field()
	if field == null:
		return
	match Farmer.kind_of(tool):
		"hoe":
			field.till(at)
		"can":
			field.water(at)
		"seeds":
			if Game.count(tool) <= 0:
				Toast.show_message("No seeds of that kind left.")
			elif field.plant(at, Game.crop(tool.trim_prefix("seeds_"))):
				Game.add_item(tool, -1)


# Interact in front of a ready crop picks it.
func _on_interacted(at: Vector2) -> void:
	var field := map.field()
	if field != null and field.harvest(at):
		_farmer.pick_up()


# 24:00: the farmer falls asleep wherever they are. If a door's fade is
# running, the night waits for it.
func _on_day_ended() -> void:
	if _fade != null and _fade.is_running():
		await _fade.finished
	_sleep()


# The night: the clock stops, the screen goes slowly black, and the next day
# starts in the farmhouse, the farmer by their bed.
func _sleep() -> void:
	Game.running = false
	_sleep_sound.play()
	_change_map(NIGHT_TIME, _wake)


func _wake() -> void:
	Game.start_day()
	_show_map("farmhouse_inside")
	_farmer.place(map.spot(&"Bed"), "down")
	_morning_sound.play()
	Game.running = true


# Just before a save: where the farmer stands is where Continue will put them.
func _on_saving() -> void:
	Game.set_spot(_farmer.position, _farmer.facing)
```

**Why it works:** the season is one roll of the week's `"season"`
stream, so one seed always gives the same season. The four sheets of each
kind share one layout, so a tile at atlas cell (3, 1) is the same tile in
every season: setting a `TileSetAtlasSource`'s `texture` repaints every
cell that uses it, with no cell set again, and the field's soil, on the
same TileSet resource, changes with it. `draw()` takes the deck's way: a
line once drawn has its weight set to 0, so it can't come again, and the
next pick shares the chance among the lines left. Given a supply, it also
passes over a line the supply can't fill and draws again, and keeps each
count within it: `fair_list()` hands it `week_supply()`, the eggs and
forage the seed puts out from day 1 to day 7, so the list never asks for
more than the week gives. A week that never meets such a line draws
exactly as it would without the supply.

The forage rolls moved into `Game.forage_on()`, and the cells are now
shuffled with a stream of their own, `"forage_cells"`. Before, the rolls
came after the shuffle on one stream, and a shuffle draws once for each
cell but one, so the items depended on how many clearings the wood had. Now the
week's forage and eggs are known from the seed alone, so a test can count
them for 1000 seeds without building a map, and check each list against
them; it also tries seed 207015, whose list would otherwise ask for a
porcini the wood never puts out that week. The test is also why the golden acorn stays off the fair's tables:
in 50 of 1000 weeks the wood never puts one out.

| Roll | Stream | The same |
| --- | --- | --- |
| The season | `rng_for(0, "season")` | all week |
| The fair's list | `rng_for(0, "fair")` | all week, however often it is read |
| What the forage is | `rng_for(day, "forage")` | all day, whatever the map is like |
| Where it lies | `rng_for(day, "forage_cells")` | all day |

**Screenshot:** ![fair_spring.tres in the Inspector, Entries boxed, and the Chance group boxed: Wild Leek 33.3 %, Primrose 25.0 %, Morel 16.7 % and Egg 25.0 %](../../docs/img/09/step-26.png)

![hud.tscn with Week/Row/Season selected and boxed in the Scene dock, and Stretch Mode Keep Aspect Centered boxed in the Inspector](../../docs/img/09/step-26-hud.png)

**Checkpoint:** press **F5**.

1. Start a week with the seed `1`: it is winter. The grass is snow, the
   HUD shows a snowflake before the day, and the basket wants winter
   things: holly and snow root, with two crops and an egg.
2. Start a week with the seed `MEADOW`: spring, with a pink blossom on
   the HUD. The basket shows a bean, a pumpkin, an egg, primroses and wild
   leeks. In the church, use the notice board: "Bring Bean x1, Pumpkin x1,
   Egg x1, Primrose x2 and Wild leek x3." Save, return to the title and
   continue: the same season and the same list.
3. Start a week with the seed `1234`: autumn, with chestnuts and porcini
   on its list.

![10:00 on day 1 with the seed 1: snow lies over the farm, the HUD shows a snowflake and a cloud beside Day 1, and the basket wants 2 turnips, 2 beans, 2 holly, 1 snow root and 1 egg](../../docs/img/09/step-26-game.png)

![10:00 on day 1 with the seed MEADOW: green spring grass, the blossom and a sun on the HUD, and a toast: The fair, day 7, 09:00 to 18:00. Bring Bean x1, Pumpkin x1, Egg x1, Primrose x2 and Wild leek x3.](../../docs/img/09/step-26-game-list.png)

**If it goes wrong:** *The basket's items change each time you pick
something up.* `fair_list()` is asked again whenever the HUD redraws, so
it must roll the same list every time: a new generator from
`rng_for(0, "fair")` on each call, never `randi_range()` or one generator
kept and drawn from again.

**Solution:** [solutions/step-26/](solutions/step-26/)

### Step 27: Seeing the odds

**Goal:** add a panel, opened with a new action, that shows the week's
seed, today's rolls and a chart of 10 000 draws beside the weights; and
make an iron chest come after four mornings without one, counted from
the seed alone so the week still repeats.

**Nodes and settings:**

1. **The action.** In **Project > Project Settings > Input Map**, add
   `show_odds` as in step 3, with F3 (Physical Keycode) and Back (Joypad
   Button 4, All Devices). Leave Deadzone at `0.2`.
2. **In Options.** In `shell/settings.gd`, add `show_odds` to the end of
   `REMAPPABLE`, after `pause`:

   ```text
   	&"pause": "Pause",
   	&"show_odds": "Show the odds",
   }
   ```

3. **The panel.** Make `res://scenes/odds.tscn` with a **CanvasLayer**
   root `Odds`, Layer `3`, and `scripts/odds.gd` (below):
   - a **PanelContainer** `Panel`: Anchors Preset **Center**, then Offset
     Left −120, Top −80, Right 120, Bottom 80 (240 × 160); Theme
     `assets/ui/ui_kit.tres`; Mouse Filter **Ignore**;
   - a **VBoxContainer** `Rows` in it;
   - in `Rows`, a **Label** `Facts` with the Text `Seed`, and a
     **Control** `Chart` with `scripts/odds_chart.gd` (below): Custom
     Minimum Size 0, 60, and Container Sizing Vertical **Expand** ticked.

   Leave `Odds` visible: `odds.gd` hides it when the game starts, and you
   can see the panel while you build it.
4. **On the farm.** In `farm.tscn`, instance `odds.tscn` as a child of
   `Farm`, after `HUD`.

**Code:** replace `scripts/game.gd` with this. `CHEST_SPOTS` moves here
from the outside's script, and `PITY_DAYS`, `chests_on()`,
`days_without_iron()`, `_walk_chests()`, `_roll_chests()` and
`_has_iron()` are new:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the day and the time of
## day, the week's seed, what the farmer carries, and where they stand. An
## autoload, reached as Game.

## Emitted when the clock passes the hour: 7 at 07:00.
signal hour_changed(hour: int)
## Emitted when the clock reaches 24:00. It stands there until start_day().
signal day_ended
## Emitted when a new day starts at 06:00, with its number.
signal day_started(day: int)
## Emitted when what the farmer carries changes.
signal items_changed

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The minute of the day a day starts at: 06:00.
const DAY_START := 6 * 60
## What the farmer carries at the start of a week: seeds for the field.
const START_ITEMS := {"seeds_turnip": 6, "seeds_bean": 4, "seeds_pumpkin": 2}
## Game minutes that pass in one real second: an hour every 15 seconds.
const MINUTES_PER_SECOND := 4.0
## Midnight, the end of a day: the clock stops there until the next day.
const DAY_END := 24 * 60
## The days in a week. The fair is on the last.
const WEEK_DAYS := 7
## The hens in the yard.
const HENS := 3
## The fair: on the week's last day, from 09:00 until 18:00.
const FAIR_OPENS := 9 * 60
const FAIR_CLOSES := 18 * 60
## The longest seed the keyboard takes: letters, digits and spaces.
const SEED_LENGTH := 12
## The version of the outside's layout. Raise it whenever a change would
## deal one seed's places into other lots: a week saved before is then
## refused, not loaded onto a farm that has moved.
const LAYOUT_VERSION := 1
## The seasons, in the order the seed's roll counts them. A week without a
## seed is summer's: the season the TileSet was drawn in.
const SEASONS: Array[String] = ["spring", "summer", "autumn", "winter"]
const DEFAULT_SEASON := "summer"
## Each season's forage in the wood, and how many lie out each morning.
const FORAGE: Dictionary[String, LootTable] = {
	"spring": preload("res://data/loot/forage_spring.tres"),
	"summer": preload("res://data/loot/forage_summer.tres"),
	"autumn": preload("res://data/loot/forage_autumn.tres"),
	"winter": preload("res://data/loot/forage_winter.tres"),
}
const FORAGE_LEAST := 8
const FORAGE_MOST := 12
## What the neighbour may give: their own table.
const GIFTS: LootTable = preload("res://data/loot/gifts.tres")
## What the chests hold; how many spots the wood keeps for them, and how
## many chests stand out each morning, of which about one in four is iron.
const WOODEN_CHEST: LootTable = preload("res://data/loot/wooden_chest.tres")
const IRON_CHEST: LootTable = preload("res://data/loot/iron_chest.tres")
const CHEST_SPOTS := 8
const CHESTS_LEAST := 1
const CHESTS_MOST := 3
const IRON_CHANCE := 0.25
## Bad-luck protection: after this many mornings in a row without an iron
## chest, the next morning's first chest is iron.
const PITY_DAYS := 4
## Each season's weather. Its lines are ItemData too, kept in
## data/weather/, where the bag never looks.
const WEATHER: Dictionary[String, LootTable] = {
	"spring": preload("res://data/loot/weather_spring.tres"),
	"summer": preload("res://data/loot/weather_summer.tres"),
	"autumn": preload("res://data/loot/weather_autumn.tres"),
	"winter": preload("res://data/loot/weather_winter.tres"),
}
## A week without a seed (a test, or a scene run on its own) stays sunny.
const SUNNY: ItemData = preload("res://data/weather/sun.tres")
## The fair's list is drawn from two tables, each without repeats: two
## crops, and three of the season's things (its forage and the egg). Only
## what every week can supply is in them: no golden acorn, no chest finds.
const FAIR_CROPS: LootTable = preload("res://data/loot/fair_crops.tres")
const FAIR_CROPS_COUNT := 2
const FAIR_SEASON: Dictionary[String, LootTable] = {
	"spring": preload("res://data/loot/fair_spring.tres"),
	"summer": preload("res://data/loot/fair_summer.tres"),
	"autumn": preload("res://data/loot/fair_autumn.tres"),
	"winter": preload("res://data/loot/fair_winter.tres"),
}
const FAIR_SEASON_COUNT := 3
## The list of a week without a seed: what the judge wants, how many of each.
const FAIR_LIST := {"turnip": 2, "bean": 1, "egg": 1, "pumpkin": 1}

## True while a week is being played: the Farm sets it. On the title screen
## the clock stands still.
var running := false


func _ready() -> void:
	# Whoever gains an item says so on the bus; Game is the one that keeps
	# it. Events is an autoload too, so it exists by now, wherever it is in
	# the autoload list.
	Events.item_gained.connect(add_item)
	Saves.version = SAVE_VERSION
	# A new week: day 1 at 06:00, no seed yet, the first seeds in the bag,
	# outside by the farmhouse door ("spot" empty means the map's start).
	# "seed_text" is the seed as typed; "forage_taken" the numbers of the
	# forage picked up today; "gift_day" the day of the neighbour's last gift;
	# "chests_opened" the spots of the chests opened today.
	Saves.defaults = {"day": 1, "minute": DAY_START, "seed": 0, "seed_text": "",
			"layout_version": LAYOUT_VERSION, "items": START_ITEMS, "map": "outside", "spot": [], "facing": "down",
			"soil": {}, "eggs": {}, "forage_taken": [], "gift_day": 0, "chests_opened": []}


# The clock moves on by the real time since the last frame, whatever the
# frame rate. Game is an autoload, so pausing the tree stops it too.
func _process(delta: float) -> void:
	if running and minute() < DAY_END:
		set_minute(minute() + delta * MINUTES_PER_SECOND)


## The day of the week, 1 to 7.
func day() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("day", 1))


## The time of day in minutes since midnight: 390.0 is 06:30.
func minute() -> float:
	return float(Saves.state.get("minute", DAY_START))


## Sets the clock, and says so when that passes an hour or reaches midnight.
## The clock never goes past 24:00.
func set_minute(value: float) -> void:
	var before := minute()
	var after := minf(value, DAY_END)
	Saves.state["minute"] = after
	# Every hour passed is announced, even if one frame passes two.
	for hour in range(floori(before / 60.0) + 1, floori(after / 60.0) + 1):
		hour_changed.emit(hour)
	if before < DAY_END and after >= DAY_END:
		day_ended.emit()


## The next morning: the next day at 06:00. The crops grow overnight first;
## then the hens lay, and the wood has new forage, none of it taken yet.
func start_day() -> void:
	_grow_crops()
	Saves.state["day"] = day() + 1
	Saves.state["minute"] = float(DAY_START)
	_lay_eggs()
	if weather() == "rain":
		_rain_on_soil()
	Saves.state["forage_taken"] = []
	Saves.state["chests_opened"] = []
	day_started.emit(day())


# This morning's eggs. Yesterday's that weren't picked up are gone.
func _lay_eggs() -> void:
	Saves.state["eggs"] = eggs_on(day())


## The eggs laid on a day: each hen lays half the time, somewhere in the
## yard. The places are fractions of the yard, 0 to 1, so the yard's size
## is the hen house's business. The rolls come from the day's own "eggs"
## stream: nothing else moves them, so the fair can count on them.
func eggs_on(on_day: int) -> Dictionary:
	var rng := rng_for(on_day, "eggs")
	var laid := {}
	for hen in HENS:
		if rng.randf() < 0.5:
			laid[str(hen)] = [rng.randf(), rng.randf()]
	return laid


## The forage put out in the wood on a day: 8 to 12 rolls of the season's
## table, from the day's own "forage" stream, as {"item": ItemData,
## "count": 1}, in the order the wood lays them out. Only the seed and the
## day decide it, so the fair can count on it too.
func forage_on(on_day: int) -> Array[Dictionary]:
	var rng := rng_for(on_day, "forage")
	var table := FORAGE[season()]
	var found: Array[Dictionary] = []
	for index in rng.randi_range(FORAGE_LEAST, FORAGE_MOST):
		found.append(table.roll(rng))
	return found


## The numbers of this morning's forage that have been picked up. A loaded
## save holds them as floats, 2.0, so they're made whole numbers again.
func forage_taken() -> Array[int]:
	var taken: Array[int] = []
	for index: Variant in Saves.state.get("forage_taken", []):
		taken.append(int(index))
	return taken


## Records that a forage item, by its number this morning, was picked up.
func take_forage(index: int) -> void:
	var taken := forage_taken()
	taken.append(index)
	Saves.state["forage_taken"] = taken


## The neighbour's gift today, {"item": ItemData, "count": 2}: drawn from
## the day's own stream, so it is the same whatever hour you call.
func todays_gift() -> Dictionary:
	return GIFTS.roll(rng_for(day(), "gift"))


## True once today's gift has been given.
func gift_taken() -> bool:
	return int(Saves.state.get("gift_day", 0)) == day()


## Gives today's gift through the bus and returns it, or {} if it was given
## already. The save keeps the day of the last gift, so tomorrow there is
## another without anything to reset.
func take_gift() -> Dictionary:
	if gift_taken():
		return {}
	var gift := todays_gift()
	Saves.state["gift_day"] = day()
	Events.item_gained.emit((gift["item"] as ItemData).id, gift["count"])
	return gift


## A morning's chests: one to three of the week's chest spots, never one
## twice, as [{"number": 5, "iron": false}, ...]. Each day rolls its own
## from its "chests" stream; then bad-luck protection makes the first one
## iron after PITY_DAYS mornings without. Those mornings are counted by
## rolling the week again from day 1, from the seed alone, so the week
## still comes out the same every time.
func chests_on(on_day: int) -> Array[Dictionary]:
	return _walk_chests(on_day)["chests"]


## How many mornings in a row before this one had no iron chest.
func days_without_iron(on_day: int) -> int:
	return _walk_chests(on_day)["dry"]


# Rolls each morning's chests from day 1 to this one, counting the mornings
# in a row without iron and making the first chest iron after PITY_DAYS of
# them. Returns this morning's chests and the count before it.
func _walk_chests(on_day: int) -> Dictionary:
	var chests: Array[Dictionary] = []
	var dry := 0
	for each_day in range(1, on_day + 1):
		if each_day > 1:
			dry = 0 if _has_iron(chests) else dry + 1
		chests = _roll_chests(each_day)
		if dry >= PITY_DAYS and not _has_iron(chests):
			chests[0]["iron"] = true
	return {"chests": chests, "dry": dry}


# One morning's chests as the dice fall, from the day's "chests" stream: the
# spots' numbers shuffled and the first one to three taken, each iron about
# one time in four.
func _roll_chests(on_day: int) -> Array[Dictionary]:
	var rng := rng_for(on_day, "chests")
	var order: Array = range(CHEST_SPOTS)
	shuffle(order, rng)
	var chests: Array[Dictionary] = []
	for number: int in order.slice(0, rng.randi_range(CHESTS_LEAST, CHESTS_MOST)):
		chests.append({"number": number, "iron": rng.randf() < IRON_CHANCE})
	return chests


func _has_iron(chests: Array[Dictionary]) -> bool:
	return chests.any(func(chest: Dictionary) -> bool: return chest["iron"])


## True if today's chest on the week's chest spot with this number has
## been opened.
func chest_opened(number: int) -> bool:
	for opened: Variant in Saves.state.get("chests_opened", []):
		if int(opened) == number:
			return true
	return false


## What today's chest on the spot with this number holds, {"item":
## ItemData, "count": 3}, from its own stream: opening another chest first
## changes nothing.
func chest_contents(number: int, iron: bool) -> Dictionary:
	var table := IRON_CHEST if iron else WOODEN_CHEST
	return table.roll(rng_for(day(), "chest:%d" % number))


## Opens today's chest on the spot with this number: gives what it holds
## through the bus and returns it, or {} if it was opened already.
func open_chest(number: int, iron: bool) -> Dictionary:
	if chest_opened(number):
		return {}
	var found := chest_contents(number, iron)
	var opened: Array = (Saves.state.get("chests_opened", []) as Array).duplicate()
	opened.append(number)
	Saves.state["chests_opened"] = opened
	Events.item_gained.emit((found["item"] as ItemData).id, found["count"])
	return found


## This morning's eggs still in the yard: the hen's number to where it lies.
func eggs() -> Dictionary:
	return Saves.state.get("eggs", {})


## Takes the egg a hen laid out of the yard.
func take_egg(hen: String) -> void:
	var left := eggs().duplicate()
	left.erase(hen)
	Saves.state["eggs"] = left


## The weather on a day, by id: "sun", "cloud", "rain" or "snow"; today's
## when no day is given. Each day's comes from its own stream, so
## tomorrow's is already known: the forecast board reads it.
func weather(on_day := -1) -> String:
	return weather_kind(on_day).id


## The weather on a day as its ItemData, for the name and the icon.
func weather_kind(on_day := -1) -> ItemData:
	if seed_text() == "":
		return SUNNY
	var which := day() if on_day < 0 else on_day
	return WEATHER[season()].roll(rng_for(which, "weather"))["item"]


# Rain waters every tilled cell for the day, as the can would.
func _rain_on_soil() -> void:
	var soil := _soil().duplicate(true)
	for key: String in soil:
		(soil[key] as Dictionary)["wet"] = true
	Saves.state["soil"] = soil


# The night: a watered crop grows a stage; one left dry two nights running
# wilts; a ready crop waits. Then every tile dries out.
func _grow_crops() -> void:
	var soil := _soil().duplicate(true)
	for key: String in soil:
		var data: Dictionary = soil[key]
		var crop_id := String(data.get("crop", ""))
		if crop_id != "" and not data.get("wilted", false) and int(data["stage"]) < crop(crop_id).days():
			if data.get("wet", false):
				data["stage"] = int(data["stage"]) + 1
				data["dry"] = 0
			else:
				data["dry"] = int(data.get("dry", 0)) + 1
				if data["dry"] >= 2:
					data["wilted"] = true
		data["wet"] = false
	Saves.state["soil"] = soil


## The week's seed: the same seed, the same week.
func run_seed() -> int:
	return int(Saves.state.get("seed", 0))


## The seed as the player typed it, for the pause menu: "" until one is set.
func seed_text() -> String:
	return String(Saves.state.get("seed_text", ""))


## Sets the week's seed from what the player typed. Nothing at all picks a
## number at random, from the global generator: the one roll that should
## be different every time.
func set_seed_text(typed: String) -> void:
	var text := typed.strip_edges()
	if text == "":
		text = str(randi() % 1000000)
	Saves.state["seed_text"] = text
	Saves.state["seed"] = seed_from_text(text)


## A generator of its own for one use on one day: the seed, the day and the
## use's name hashed together, so each use draws from a stream of its own
## and drawing more for one never moves another. Day 0 is for what lasts
## the whole week, such as the layout: rng_for(0, "layout").
func rng_for(day_number: int, stream: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_from_text("%d:%d:%s" % [run_seed(), day_number, stream])
	return rng


## Shuffles an array in place with the generator given. Array.shuffle()
## takes none: it draws from the global generator, so a week would come out
## differently every run. This is Fisher-Yates: from the last item back to
## the second, each swaps with one at or before it, which makes every order
## as likely as any other.
func shuffle(items: Array, rng: RandomNumberGenerator) -> void:
	for i in range(items.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var held: Variant = items[i]
		items[i] = items[j]
		items[j] = held


## True if the week was saved with this layout of the outside: a save from
## before the version changed would put its places somewhere else.
func layout_matches() -> bool:
	return int(Saves.state.get("layout_version", 0)) == LAYOUT_VERSION


## The number a seed's text stands for. Digits alone are that number, so a
## seed read off the pause menu can be typed back in; anything else is
## hashed in capitals, so "Meadow" and "MEADOW" are the same seed.
func seed_from_text(text: String) -> int:
	if text.is_valid_int():
		return text.to_int()
	# FNV-1a, 32 bits: a hash of our own, so a word shared between players
	# gives the same number in every version of Godot. It stays below 2^32,
	# a number the JSON save keeps exactly.
	var number := 2166136261
	for byte in text.to_upper().to_utf8_buffer():
		number = ((number ^ byte) * 16777619) & 0xFFFFFFFF
	return number


## How many of an item the farmer carries: count("seeds_bean").
func count(item: String) -> int:
	return int((Saves.state.get("items", START_ITEMS) as Dictionary).get(item, 0))


## Gives the farmer some of an item, or takes some away with a negative
## amount. An item the farmer has none of left is dropped from the list.
## Every item the farmer has, in the order they first got it.
func carried() -> Array[String]:
	var ids: Array[String] = []
	ids.assign((Saves.state.get("items", START_ITEMS) as Dictionary).keys())
	return ids


func add_item(item: String, amount: int) -> void:
	var items: Dictionary = (Saves.state.get("items", START_ITEMS) as Dictionary).duplicate()
	var left := count(item) + amount
	if left > 0:
		items[item] = left
	else:
		items.erase(item)
	Saves.state["items"] = items
	items_changed.emit()


## The week's season, from the week's own "season" stream.
func season() -> String:
	if seed_text() == "":
		return DEFAULT_SEASON
	return SEASONS[rng_for(0, "season").randi_range(0, SEASONS.size() - 1)]


## The fair's list: item to how many. The week's "fair" stream draws two
## crops, then three of the season's things, each table without repeats.
## A week without a seed keeps the hand list.
func fair_list() -> Dictionary:
	if seed_text() == "":
		return FAIR_LIST
	var rng := rng_for(0, "fair")
	var wanted := {}
	# The season's things are drawn from what this week puts out, so the list
	# never asks for more than the week gives.
	for drawn: Dictionary in FAIR_CROPS.draw(rng, FAIR_CROPS_COUNT) + FAIR_SEASON[season()].draw(rng, FAIR_SEASON_COUNT, week_supply()):
		wanted[(drawn["item"] as ItemData).id] = drawn["count"]
	return wanted


## What the week puts out for the fair, item to how many: the eggs the hens
## lay and the forage on the paths, from day 1 to the fair's day. Crops
## aren't in it: they grow from the seeds the farmer starts with.
func week_supply() -> Dictionary:
	var supply := {"egg": 0}
	for each_day in range(1, WEEK_DAYS + 1):
		supply["egg"] = int(supply["egg"]) + eggs_on(each_day).size()
		for found: Dictionary in forage_on(each_day):
			var id := (found["item"] as ItemData).id
			supply[id] = int(supply.get(id, 0)) + int(found["count"])
	return supply


## True when the farmer carries everything on the fair's list.
func basket_full() -> bool:
	for item: String in fair_list():
		if count(item) < int(fair_list()[item]):
			return false
	return true


## True on the fair's day, from 09:00 until 18:00.
func fair_open() -> bool:
	return day() == WEEK_DAYS and minute() >= FAIR_OPENS and minute() < FAIR_CLOSES


## True once the fair has closed: 18:00 on the last day, or later.
func fair_over() -> bool:
	return day() > WEEK_DAYS or (day() == WEEK_DAYS and minute() >= FAIR_CLOSES)


## The map the farmer is on, by its scene's name: "outside".
func map() -> String:
	return str(Saves.state.get("map", "outside"))


## Records the map the farmer is on now.
func set_map(map_name: String) -> void:
	Saves.state["map"] = map_name


## True if the save says where the farmer stands; false for a new week,
## which starts at the map's start.
func has_spot() -> bool:
	return (Saves.state.get("spot", []) as Array).size() == 2


## Where the farmer stands on the map, in pixels.
func spot() -> Vector2:
	var at: Array = Saves.state.get("spot", [0, 0])
	return Vector2(float(at[0]), float(at[1]))


## The way the farmer faces: "down", "up", "right" or "left".
func facing() -> String:
	return str(Saves.state.get("facing", "down"))


## Records where the farmer stands and the way they face, so a save puts
## them back there.
func set_spot(at: Vector2, face: String) -> void:
	Saves.state["spot"] = [at.x, at.y]
	Saves.state["facing"] = face


## The time as a clock shows it: 390.0 is "06:30", 1440.0 "24:00".
func clock_text(minutes: float) -> String:
	var whole := floori(minutes + 0.001)
	return "%02d:%02d" % [floori(whole / 60.0), whole % 60]


## The field's tilled cells. The save keeps them as "x,y" keys, as JSON
## keys must be strings.
func tilled_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for key: String in _soil():
		var parts := key.split(",")
		cells.append(Vector2i(int(parts[0]), int(parts[1])))
	return cells


func is_tilled(cell: Vector2i) -> bool:
	return _soil().has(_key(cell))


## Records a field cell as tilled: dry, nothing planted.
func till(cell: Vector2i) -> void:
	_set_soil(cell, {"wet": false, "crop": "", "stage": 0, "dry": 0})


## The watered cells.
func wet_cells() -> Array[Vector2i]:
	return tilled_cells().filter(func(cell: Vector2i) -> bool: return is_wet(cell))


func is_wet(cell: Vector2i) -> bool:
	return bool(_soil_at(cell).get("wet", false))


## Waters a tilled cell.
func water(cell: Vector2i) -> void:
	var data := _soil_at(cell)
	data["wet"] = true
	_set_soil(cell, data)


## The crop planted in a cell, by id ("turnip"), or "" for none.
func crop_at(cell: Vector2i) -> String:
	return String(_soil_at(cell).get("crop", ""))


## How far the crop in a cell has grown: 0 for a seed.
func crop_stage(cell: Vector2i) -> int:
	return int(_soil_at(cell).get("stage", 0))


## True if the crop in a cell went dry too long.
func is_wilted(cell: Vector2i) -> bool:
	return bool(_soil_at(cell).get("wilted", false))


## True if the crop in a cell is ready to pick.
func is_ready(cell: Vector2i) -> bool:
	var crop_id := crop_at(cell)
	return crop_id != "" and not is_wilted(cell) and crop_stage(cell) >= crop(crop_id).days()


## Takes the crop out of a cell, picked or dug up: the soil stays tilled.
func clear_crop(cell: Vector2i) -> void:
	var data := _soil_at(cell)
	data["crop"] = ""
	data["stage"] = 0
	data["dry"] = 0
	data.erase("wilted")
	_set_soil(cell, data)


## Plants a crop, by id, in a tilled cell.
func plant(cell: Vector2i, crop_id: String) -> void:
	var data := _soil_at(cell)
	data["crop"] = crop_id
	data["stage"] = 0
	data["dry"] = 0
	_set_soil(cell, data)


## A crop's data, by id: data/crops/turnip.tres for "turnip".
func crop(crop_id: String) -> CropData:
	return load("res://data/crops/%s.tres" % crop_id) as CropData


func _soil() -> Dictionary:
	return Saves.state.get("soil", {})


# One cell's soil, a copy to change and give back to _set_soil.
func _soil_at(cell: Vector2i) -> Dictionary:
	return (_soil().get(_key(cell), {}) as Dictionary).duplicate()


# Saves.state's dictionaries are never changed in place: a copy is changed
# and put back, so a dictionary from the save (or from defaults) stays as
# it was until this line.
func _set_soil(cell: Vector2i, data: Dictionary) -> void:
	var soil := _soil().duplicate(true)
	soil[_key(cell)] = data
	Saves.state["soil"] = soil


func _key(cell: Vector2i) -> String:
	return "%d,%d" % [cell.x, cell.y]
```

Replace `scripts/outside.gd` with this. `_place_chests()` now puts out
what `Game.chests_on()` rolls:

```gdscript
# SPDX-License-Identifier: MIT
extends Map
## The outside: the farm, the wood and the village. The week's seed deals the
## places into the lots, the same way every time for one seed, and a dirt
## path is painted from each door down to the lane or the street. The seed
## grows the wood too, from noise, picks the season, whose sheets the tiles
## wear, and each morning the day's own stream puts forage in its
## clearings. Only the seed is saved, with what was picked up today:
## Continue builds the same farm, wood and forage again.

## How many of the farm's lots, the first ones, lie beside the lane. The
## farmhouse always gets one of them.
const LANE_LOTS := 4
## The places dealt into the farm's lots, the farmhouse first, and into the
## village's, by their names in Places.
const FARM_PLACES: Array[StringName] = [&"Farmhouse", &"Field", &"HenHouse", &"Well", &"Pond", &"ForecastBoard"]
const VILLAGE_PLACES: Array[StringName] = [&"Church", &"NeighbourHouse", &"Stall"]
## The TileSet's path terrain: terrain set 0, terrain 0.
const PATH_SET := 0
const PATH := 0
## The longest path from a door to the lane, in cells.
const LONGEST_PATH := 8
## The wood: every cell east of the stream. The lane comes in at the gate.
const WOOD := Rect2i(42, 0, 22, 48)
const WOOD_GATE := Vector2i(42, 16)
## The noise's frequency: lower makes bigger clumps and clearings. Cells
## where the noise is above TREE_LEVEL get a tree; it runs from -1 to 1.
const WOOD_FREQUENCY := 0.12
const TREE_LEVEL := 0.0
## The trees sheet's source in the TileSet, and its three trees: oak, pine
## and birch (the bush, stump, rock and log after them stay for decoration).
const TREE_SOURCE := 2
const TREE_KINDS := 3

## The TileSet's sheets that change with the season, by source ID: each is
## assets/art/tiles_<kind>_<season>.png, every season with the same layout.
const SEASON_SHEETS := {0: "ground", 1: "walls", 2: "trees"}
## The forage scene, one per item lying in the wood.
const FORAGE_SCENE := preload("res://scenes/forage.tscn")
## The chest scene.
const CHEST_SCENE := preload("res://scenes/chest.tscn")

## The wood's cells the farmer can walk to, once the wood has grown: where
## the forage and the chests go. Empty in a week without a seed.
var clearings: Array[Vector2i] = []
## The week's chest spots: cells of the clearings, kept free of forage.
var chest_spots: Array[Vector2i] = []

@onready var _ground: TileMapLayer = $Ground
@onready var _decor: TileMapLayer = $Decor
@onready var _places: Node2D = $Places
@onready var _farm_lots: Node2D = $FarmLots
@onready var _village_lots: Node2D = $VillageLots
@onready var _forage: Node2D = $Forage
@onready var _chests: Node2D = $Chests


func _ready() -> void:
	_wear_season()
	# A week without a seed (this scene run on its own with F6, or a test)
	# keeps the places where you put them by hand.
	if Game.seed_text() != "":
		var rng := Game.rng_for(0, "layout")
		_deal(FARM_PLACES, _farm_lots, LANE_LOTS, rng)
		_deal(VILLAGE_PLACES, _village_lots, 0, rng)
		_plant_wood()
		_pick_chest_spots()
		_spread_forage()
		_place_chests()
	for found: Door in find_children("*", "Door", true, false):
		_paint_path(found)
	# Map's _ready finds the doors and reaches, wherever they now stand.
	super()


## Which lot each place gets, by number: one lot each out of lot_count,
## never two the same. With first_lots above 0, the first place gets one
## of the first first_lots lots, and the others share what is left.
static func deal(place_count: int, lot_count: int, first_lots: int, rng: RandomNumberGenerator) -> Array[int]:
	var left: Array[int] = []
	left.assign(range(lot_count))
	var picked: Array[int] = []
	if first_lots > 0:
		var first := rng.randi_range(0, first_lots - 1)
		picked.append(first)
		left.erase(first)
	Game.shuffle(left, rng)
	for lot in left:
		if picked.size() == place_count:
			break
		picked.append(lot)
	return picked


## Grows a wood from a seed, in an area: a tree wherever the noise is high,
## except on the cells in keep_open (the lane). A flood fill from the gate
## finds every open cell the farmer can walk to; from any it can't reach,
## a way is cut through the trees towards the gate. Returns the trees and
## the reachable cells, as {"trees": [...], "clearings": [...]}.
static func grow_wood(seed_number: int, area: Rect2i, gate: Vector2i, keep_open: Dictionary) -> Dictionary:
	# Noise changes smoothly from cell to cell, so neighbours get much the
	# same value: trees grow in clumps, with clearings between them. A roll
	# per cell would scatter them like salt.
	var noise := FastNoiseLite.new()
	noise.seed = seed_number
	noise.frequency = WOOD_FREQUENCY
	var trees := {}
	for x in range(area.position.x, area.end.x):
		for y in range(area.position.y, area.end.y):
			var cell := Vector2i(x, y)
			if not keep_open.has(cell) and noise.get_noise_2d(x, y) > TREE_LEVEL:
				trees[cell] = true
	var reached := {}
	_flood(reached, gate, area, trees)
	for x in range(area.position.x, area.end.x):
		for y in range(area.position.y, area.end.y):
			var cell := Vector2i(x, y)
			if trees.has(cell) or reached.has(cell):
				continue
			# A clearing the farmer can't reach: cut a way from it, across
			# towards the gate and then up or down, until it meets ground
			# already reached. Then the clearing and the way join the rest.
			var step := cell
			while not reached.has(step):
				trees.erase(step)
				if step.x != gate.x:
					step.x += signi(gate.x - step.x)
				else:
					step.y += signi(gate.y - step.y)
			_flood(reached, cell, area, trees)
	return {"trees": trees.keys(), "clearings": reached.keys()}


# A flood fill: from start, adds every open cell in the area that can be
# walked to, a step up, down, left or right at a time, to reached.
static func _flood(reached: Dictionary, start: Vector2i, area: Rect2i, trees: Dictionary) -> void:
	reached[start] = true
	var waiting: Array[Vector2i] = [start]
	while not waiting.is_empty():
		var cell: Vector2i = waiting.pop_back()
		for side: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var next := cell + side
			if area.has_point(next) and not trees.has(next) and not reached.has(next):
				reached[next] = true
				waiting.append(next)


# Dresses the farm for the week's season: each seasonal source in the
# TileSet gets that season's sheet. Every tile keeps its place, collision
# and terrain; only the picture changes. The TileSet is one resource, so
# the field's soil, on the same TileSet, changes with it.
func _wear_season() -> void:
	for source_id: int in SEASON_SHEETS:
		var source := _ground.tile_set.get_source(source_id) as TileSetAtlasSource
		source.texture = load("res://assets/art/tiles_%s_%s.png" % [SEASON_SHEETS[source_id], Game.season()])


# Clears the wood painted by hand and grows the seed's instead, each tree an
# oak, a pine or a birch from a stream of its own.
func _plant_wood() -> void:
	var lane := {}
	for x in range(WOOD.position.x, WOOD.end.x):
		for y in range(WOOD.position.y, WOOD.end.y):
			var cell := Vector2i(x, y)
			_decor.erase_cell(cell)
			if _is_path(cell):
				lane[cell] = true
	var wood := grow_wood(Game.run_seed(), WOOD, WOOD_GATE, lane)
	var rng := Game.rng_for(0, "wood")
	for cell: Vector2i in wood["trees"]:
		_decor.set_cell(cell, TREE_SOURCE, Vector2i(rng.randi_range(0, TREE_KINDS - 1), 0))
	clearings.assign(wood["clearings"])


# The week's eight chest spots, from the week's "chest_spots" stream: the
# clearing cells in sight, shuffled, and the first eight taken.
func _pick_chest_spots() -> void:
	var cells := clearings.filter(_in_sight)
	Game.shuffle(cells, Game.rng_for(0, "chest_spots"))
	chest_spots.assign(cells.slice(0, Game.CHEST_SPOTS))


# This morning's chests, Game.chests_on(today), each on its spot. A chest
# opened today stands open.
func _place_chests() -> void:
	for found: Dictionary in Game.chests_on(Game.day()):
		var number: int = found["number"]
		# A wood with fewer clearings in sight than spots has no chest there.
		if number >= chest_spots.size():
			continue
		var chest := CHEST_SCENE.instantiate()
		chest.set(&"spot", number)
		chest.set(&"iron", found["iron"])
		chest.position = _ground.map_to_local(chest_spots[number])
		_chests.add_child(chest)


# This morning's forage, Game.forage_on(today): each item on a clearing
# cell of its own, none twice. The cells are shuffled by the day's own
# "forage_cells" stream and the first ones taken. An item picked up today
# keeps its number, so the ones after it keep their places, but isn't put
# out again.
func _spread_forage() -> void:
	var cells := clearings.filter(_in_sight)
	# The chest spots stay free, so a chest never stands on forage.
	cells = cells.filter(func(cell: Vector2i) -> bool: return cell not in chest_spots)
	Game.shuffle(cells, Game.rng_for(Game.day(), "forage_cells"))
	var taken := Game.forage_taken()
	var found := Game.forage_on(Game.day())
	for index in found.size():
		if index in taken:
			continue
		var forage := FORAGE_SCENE.instantiate()
		forage.set(&"item", found[index]["item"])
		forage.set(&"count", found[index]["count"])
		forage.set(&"index", index)
		forage.position = _ground.map_to_local(cells[index])
		_forage.add_child(forage)


# True for a clearing cell where forage can be seen: off the lane, and with
# no tree in the two rows below it, whose leaves would hide it.
func _in_sight(cell: Vector2i) -> bool:
	if _is_path(cell):
		return false
	for x in range(cell.x - 1, cell.x + 2):
		for y in range(cell.y + 1, cell.y + 3):
			if _decor.get_cell_source_id(Vector2i(x, y)) != -1:
				return false
	return true


# Moves each place onto the lot dealt to it: the lot's marker stands where
# the place's top-left corner goes.
func _deal(places: Array[StringName], lots: Node2D, first_lots: int, rng: RandomNumberGenerator) -> void:
	var dealt := deal(places.size(), lots.get_child_count(), first_lots, rng)
	for i in places.size():
		var place := _places.get_node(NodePath(places[i])) as Node2D
		place.position = (lots.get_child(dealt[i]) as Node2D).position


# A path from the door's cell straight down until it meets a path, the lane
# or the street. set_cells_terrain_path chooses each cell's tile as the
# Line tool does, the cell it meets included, so the two join.
func _paint_path(start: Door) -> void:
	var cell := _ground.local_to_map(_ground.to_local(start.global_position))
	var cells: Array[Vector2i] = []
	while not _is_path(cell) and cells.size() < LONGEST_PATH:
		cells.append(cell)
		cell.y += 1
	cells.append(cell)
	_ground.set_cells_terrain_path(cells, PATH_SET, PATH)


func _is_path(cell: Vector2i) -> bool:
	var data := _ground.get_cell_tile_data(cell)
	return data != null and data.terrain_set == PATH_SET and data.terrain == PATH
```

Make `scripts/odds_chart.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name OddsChart
extends Control
## A bar chart of many draws from a table beside its weights: each line's
## bar is how often it came up in DRAWS rolls, the white tick across it is
## its chance from the weights, and its item's icon stands under it.

const DRAWS := 10000
const ICON := 16
const TEXT := 10
const BAR := Color("6dae4f")
const TICK := Color.WHITE

## The table to draw from. Setting it rolls the draws again.
var table: LootTable:
	set(value):
		table = value
		_count()

## How often each line came up, in percent, in the table's order.
var shares: Array[float] = []


# Rolls the table DRAWS times with a fresh generator, seeded at random: the
# chart is a picture of the odds, so it needn't repeat.
func _count() -> void:
	shares.clear()
	if table != null:
		var weights := table.weights()
		var counts: Array[int] = []
		counts.resize(weights.size())
		counts.fill(0)
		var rng := RandomNumberGenerator.new()
		for roll in DRAWS:
			var index := rng.rand_weighted(weights)
			if index >= 0:
				counts[index] += 1
		for count in counts:
			shares.append(100.0 * count / DRAWS)
	queue_redraw()


func _draw() -> void:
	if shares.is_empty():
		return
	var font := get_theme_font(&"font", &"Label")
	var width := size.x / shares.size()
	var tallest := 0.0
	for index in shares.size():
		tallest = maxf(tallest, maxf(shares[index], table.chance(index)))
	var bottom := size.y - ICON
	var height := bottom - TEXT
	for index in shares.size():
		var left := index * width
		var bar := shares[index] / tallest * height
		draw_rect(Rect2(left + 4, bottom - bar, width - 8, bar), BAR)
		var tick := bottom - table.chance(index) / tallest * height
		draw_line(Vector2(left + 2, tick), Vector2(left + width - 2, tick), TICK)
		draw_string(font, Vector2(left, bottom - bar - 2), "%.1f%%" % shares[index],
				HORIZONTAL_ALIGNMENT_CENTER, width, TEXT)
		draw_texture(table.entries[index].item.icon, Vector2(left + (width - ICON) / 2, bottom))
```

And make `scripts/odds.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends CanvasLayer
## A panel for seeing the odds: the week's seed and season, today's rolls,
## how many mornings have gone without an iron chest, tomorrow's weather,
## and a chart of 10 000 draws from the season's forage table beside its
## weights. show_odds (F3, or Back on a controller) opens and closes it.

@onready var _facts: Label = $Panel/Rows/Facts
@onready var _chart: OddsChart = $Panel/Rows/Chart


# Shown in the editor, so you can see the panel while you build it; hidden
# in the game until show_odds.
func _ready() -> void:
	hide()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"show_odds"):
		visible = not visible
		if visible:
			_show()
		get_viewport().set_input_as_handled()


func _show() -> void:
	var today := Game.day()
	if Game.seed_text() == "":
		_facts.text = "No seed: the week as drawn by hand."
		_chart.table = null
		return
	var chests := Game.chests_on(today)
	var iron := chests.filter(func(chest: Dictionary) -> bool: return chest["iron"]).size()
	var lines: Array[String] = [
		"Seed %s, a %s week" % [Game.seed_text(), Game.season()],
		"Today: %s, %d forage, %d eggs" % [Game.weather_kind(today).display_name,
				Game.forage_on(today).size(), Game.eggs_on(today).size()],
		"Chests: %d, %d of them iron" % [chests.size(), iron],
		"Mornings without iron before: %d of %d" % [Game.days_without_iron(today), Game.PITY_DAYS],
		"Tomorrow: %s" % Game.weather_kind(today + 1).display_name,
		"10 000 forage draws; ticks: the weights",
	]
	_facts.text = "\n".join(lines)
	_chart.table = Game.FORAGE[Game.season()]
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
	&"use_tool": "Use tool",
	&"interact": "Interact",
	&"next_tool": "Next tool",
	&"previous_tool": "Previous tool",
	&"sprint": "Sprint",
	&"keen_eye": "Keen Eye",
	&"pause": "Pause",
	&"show_odds": "Show the odds",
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

**Why it works:** the chart rolls the table 10 000 times with
`rand_weighted()` and draws each line's share as a bar, with a white tick
at the chance its weight gives. The bars land within a point or so of the
ticks, but a single day still makes streaks: with one iron chest in four,
some weeks go all seven mornings without one. Bad-luck protection keeps
count: after `PITY_DAYS` mornings without iron, if the dice give the next
morning none, its first chest is made iron. That count must not come from what the player did,
or the week would stop repeating. So `_walk_chests()` rolls every morning
again from day 1, from the seed alone, and counts there. Over 1000 weeks,
133 need the protection once.

| | Without protection | With it |
| --- | --- | --- |
| The longest run without an iron chest | the whole week | four mornings |
| What decides it | the day's `"chests"` stream | that stream, and the days before it, rolled again |
| The same for one seed | yes | yes |

The chart's own generator is never seeded: it is a picture of the odds,
and no part of the week depends on it.

**Screenshot:** ![Project Settings, Input Map tab: show_odds boxed, with F3 (Physical) and Joypad Button 4 (Back, Sony Select, Xbox Back, Nintendo -) for All Devices under it](../../docs/img/09/step-27.png)

![odds.tscn: the panel in the middle of the screen with the Facts label reading Seed and the Chart's area under it; Panel, Facts and Chart boxed in the Scene dock, and the Chart's Custom Minimum Size 0, 60 boxed in the Inspector](../../docs/img/09/step-27-scene.png)

**Checkpoint:** press **F5** and start a week with the seed `MEADOW`.

1. Press **F3** (or **Back**): the panel opens over the farm with the seed,
   "a spring week", today's weather, forage and eggs, the chests and the
   mornings without iron. Under it, four bars for the wild leek, primrose,
   morel and golden acorn, each close to its tick: about 48, 32, 16 and
   4 %. Press **F3** again: it closes. Open it again: the bars move by a
   few tenths, the ticks don't.
2. Sleep to day 6. The panel says "Mornings without iron before: 4 of 4",
   and "Chests: 1, 1 of them iron": in the wood, the one chest is iron.
   The dice made it wooden; the protection made it iron.
3. Open **Options > Controls**: **Show the odds** is the last line, with
   F3 and Back, and can be bound again like the others.

![10:00 on day 6 with the seed MEADOW, the panel open: Seed MEADOW, a spring week; Today: Rain, 11 forage, 3 eggs; Chests: 1, 1 of them iron; Mornings without iron before: 4 of 4; Tomorrow: Cloudy; and the chart's four bars at 48.0, 31.4, 16.4 and 4.3 % over the wild leek, primrose, morel and golden acorn icons](../../docs/img/09/step-27-game.png)

![Options > Controls scrolled to the end: Show the odds, with F3 under Keyboard and Back under Controller, the F3 button focused](../../docs/img/09/step-27-game-controls.png)

**If it goes wrong:** *Every key you press puts `The InputMap action
"show_odds" doesn't exist.` in the Output.* `odds.gd` asks about the action
on each input, and the Input Map has no action of that exact name. Add it
in Project Settings, or fix its spelling there: when the Input Map has a
name close to it, the error suggests that name, as in `Did you mean
"show_odd"?`.

**Solution:** [solutions/step-27/](solutions/step-27/)


## Part 4: cooldowns

Every week is now its own, and the same every time for its seed. Part 4
is about the other kind of time in a game: the wait after you use
something before you can use it again. The hoe and the can get short
cooldowns, the tool bar shows them as rings, two abilities get long ones,
and one of them, Keen Eye, gets a look of its own made with a shader.

### Step 28: A cooldown of your own

**Goal:** write a small `Cooldown` class and give the hoe a 0.8 s cooldown
and the can a 1.2 s one, started with the swing, so that a tool still
cooling down does nothing.

**Nodes and settings:** none. A cooldown is a plain object, not a node.

**Code:** make `scripts/cooldown.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Cooldown
extends RefCounted
## A wait after something is used before it can be used again. Its owner
## counts it down by calling tick() each frame, so it runs only while its
## owner runs: pause the owner and the cooldown waits too. A plain object,
## not a node: it needs no place in the scene tree, and a test can make one
## and tick it by hand.

## Emitted once, the moment the wait runs out.
signal ready

## How long the wait is, in seconds.
var duration := 1.0
## The seconds still to wait: 0 when ready.
var time_left := 0.0


func _init(seconds: float) -> void:
	duration = seconds


## Starts the wait again from the beginning.
func start() -> void:
	time_left = duration


## True once the wait is over, and before it has ever started.
func is_ready() -> bool:
	return time_left <= 0.0


## Counts the wait down by delta seconds, and says so when it ends.
func tick(delta: float) -> void:
	if time_left <= 0.0:
		return
	time_left = maxf(time_left - delta, 0.0)
	if time_left == 0.0:
		ready.emit()
```

Then replace `scripts/farmer.gd` with this. `COOLDOWNS`, `cooldowns`,
`_ready()` and the cooldown check at the top of `use_tool()` are new, and
`_physics_process()` now ticks the cooldowns:

```gdscript
# SPDX-License-Identifier: MIT
class_name Farmer
extends CharacterBody2D
## The farmer, seen from above. They walk in any direction and face the way
## they last walked, in one of four facings, and use a tool on the tile in
## front of them.

## Emitted when a tool's animation has played, with the tool and the point
## on the map it was used on: the middle of the tile in front.
signal tool_used(tool: String, at: Vector2)
## Emitted when the farmer takes another tool in hand.
signal tool_changed(tool: String)
## Emitted when interact is pressed, with the point in front of the farmer.
## It isn't marked handled: a Reach the farmer stands in gets it too.
signal interacted(at: Vector2)

## Walking speed, in pixels a second.
const SPEED := 64.0
## The tools, in the order next_tool steps through them. Seeds are tools too.
const TOOLS: Array[String] = ["hoe", "can", "seeds_turnip", "seeds_bean", "seeds_pumpkin"]
## The animation row each kind of tool plays.
const ACTIONS := {"hoe": "tilling", "can": "watering", "seeds": "seeding"}
## The Tool layer's pictures for each kind of tool: one sheet per tool, on
## the same grid as the body.
const TOOL_FRAMES := {
	"hoe": preload("res://assets/art/char_farm_6tla_till_v01.tres"),
	"can": preload("res://assets/art/char_farm_6tla_wcan_v01.tres"),
	"seeds": preload("res://assets/art/char_farm_6tla_seed_v01.tres"),
}
## How long each tool must rest after it is used, in seconds, counted from
## the moment it is used. Seeds have no cooldown.
const COOLDOWNS := {"hoe": 0.8, "can": 1.2}
## Where a tool works, from the farmer's feet, for each facing: the middle of
## the tile in front of them.
const FRONT := {"down": Vector2(0, 8), "up": Vector2(0, -14), "right": Vector2(12, -3), "left": Vector2(-12, -3)}

## Which way they face: "down", "up", "right" or "left", as the animations
## are named.
var facing := "down"
## The tool in hand.
var tool := "hoe"
## True while a tool's animation plays: the farmer stands still.
var busy := false
## Each tool's Cooldown, by tool: made from COOLDOWNS when the farmer is
## ready, and counted down in _physics_process().
var cooldowns: Dictionary[String, Cooldown] = {}

@onready var _layers: Array[AnimatedSprite2D] = [$Doll/Body, $Doll/Smock, $Doll/Hair, $Doll/Hat, $Doll/Tool]
@onready var _camera: Camera2D = $Camera
@onready var _tool_layer: AnimatedSprite2D = $Doll/Tool


func _ready() -> void:
	for each_tool: String in COOLDOWNS:
		cooldowns[each_tool] = Cooldown.new(COOLDOWNS[each_tool])


func _physics_process(delta: float) -> void:
	# The cooldowns run while the farmer does: before the busy return, so
	# they count down during a swing too, and not at all while paused.
	for cooldown: Cooldown in cooldowns.values():
		cooldown.tick(delta)
	if busy:
		return
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = direction * SPEED
	move_and_slide()
	if direction != Vector2.ZERO:
		facing = _facing_for(direction)
		_play("walk_" + facing)
	else:
		_play("idle_" + facing)


func _unhandled_input(event: InputEvent) -> void:
	# Not while a tool is in use, nor while the farm holds them still.
	if busy or not is_physics_processing():
		return
	if event.is_action_pressed(&"use_tool"):
		get_viewport().set_input_as_handled()
		use_tool()
	elif event.is_action_pressed(&"interact"):
		interacted.emit(front())
	elif event.is_action_pressed(&"next_tool"):
		get_viewport().set_input_as_handled()
		set_tool(TOOLS[(TOOLS.find(tool) + 1) % TOOLS.size()])
	elif event.is_action_pressed(&"previous_tool"):
		get_viewport().set_input_as_handled()
		# posmod keeps -1 at the end of the list, where % would give -1.
		set_tool(TOOLS[posmod(TOOLS.find(tool) - 1, TOOLS.size())])


## Takes a tool in hand: the Tool layer shows it, and the tool bar is told.
func set_tool(new_tool: String) -> void:
	tool = new_tool
	var animation := _tool_layer.animation
	_tool_layer.sprite_frames = TOOL_FRAMES[kind_of(tool)]
	# A new SpriteFrames starts again from its default animation: play the
	# one the other layers are on.
	_tool_layer.play(animation)
	tool_changed.emit(tool)


## The kind of a tool: "hoe", "can" or, for any seeds, "seeds".
static func kind_of(a_tool: String) -> String:
	return "seeds" if a_tool.begins_with("seeds_") else a_tool


## Plays the tool's animation on the spot, then says the tool was used. A
## tool still cooling down does nothing; one that is ready starts its
## cooldown now, with the swing.
func use_tool() -> void:
	var cooldown: Cooldown = cooldowns.get(tool)
	if cooldown != null:
		if not cooldown.is_ready():
			return
		cooldown.start()
	busy = true
	_play(ACTIONS[kind_of(tool)] + "_" + facing)
	# await stops this function here and lets the game run on; it carries
	# on when the body layer has played the row to its end: 480 ms for the
	# hoe, 1120 for the can, 600 for seeds. The rows don't loop, so they end.
	await _layers[0].animation_finished
	busy = false
	tool_used.emit(tool, front())
	_play("idle_" + facing)


## Bends to pick something up, standing still until the row has played.
func pick_up() -> void:
	busy = true
	_play("pickup_" + facing)
	await _layers[0].animation_finished
	busy = false
	_play("idle_" + facing)


## The middle of the tile in front of the farmer, on the map.
func front() -> Vector2:
	return position + (FRONT[facing] as Vector2)


## Puts the farmer somewhere at once, facing a way. The camera jumps there
## too, instead of gliding across the map from where they were.
func place(at: Vector2, face: String) -> void:
	position = at
	facing = face
	# A row still playing, such as watering when the night comes, plays out:
	# idle in its place would cut it short, and a row cut short never sends
	# animation_finished, so the farmer would stay busy for good.
	if not busy:
		_play("idle_" + facing)
	_camera.reset_smoothing()


## Keeps the camera inside a map of this size, in pixels.
func set_limits(map_size: Vector2i) -> void:
	_camera.limit_right = map_size.x
	_camera.limit_bottom = map_size.y


# The facing nearest a direction. Across wins a tie, so a diagonal faces the
# side.
func _facing_for(direction: Vector2) -> String:
	if absf(direction.x) >= absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"


# Plays one animation on every layer. Each starts it on the same frame, so the
# five pictures stay together.
func _play(animation: String) -> void:
	for layer in _layers:
		layer.play(animation)
```

**Why it works:** a cooldown is two numbers and a signal: how long the
wait is and how much of it is left. The farmer counts each one down in
`_physics_process()`, by the frame's `delta`, before the line that
returns while a tool swings, so the wait runs on during the swing. When
the tree pauses, `_physics_process()` stops, and the cooldowns stop with
it, with no code of their own for it. `use_tool()` checks the tool's
cooldown first and starts it as the swing starts: the hoe's 0.48 s swing
leaves 0.32 s of its 0.8 s to wait after it.

Why not a Timer node per tool, as the hens have? A Timer must sit in the
scene tree, so each tool would need its own node in `farmer.tscn`, and the
tools are only names in a list. A RefCounted is made in one line, a test
can make one and tick it by hand without a scene, and its `time_left` is a
plain number: step 32 saves the abilities' time left with the week.

| | A Timer node | `Cooldown` |
| --- | --- | --- |
| Lives in | the scene tree | a variable |
| Counted down by | the engine, each frame | its owner, in `tick()` |
| Stops with the pause | when its process mode lets the pause stop it | when its owner stops |
| Time left | `time_left`, read only | `time_left`, a number to save |

**Screenshot:** ![cooldown.gd in the script editor: the ready signal, duration and time_left, and start(), is_ready() and tick()](../../docs/img/09/step-28.png)

![farmer.gd in the script editor at use_tool(): the cooldown is fetched for the tool in hand, a tool not ready returns, and a ready one is started before the swing](../../docs/img/09/step-28-farmer.png)

**Checkpoint:** press **F5** and start a new week.

1. Stand above the field with the hoe and press **J** as fast as you can:
   the hoe swings, and the next press does nothing until 0.8 s after the
   swing began, a moment after the swing ends.
2. Take the can (**R**): its pour lasts 1.12 s and its cooldown 1.2 s, so
   it can pour again almost as soon as the pour ends.
3. Take the seeds and plant: there is no wait between them.

![10:00 on day 1: the farmer stands above the field, swinging the hoe at its top row](../../docs/img/09/step-28-game.png)

**If it goes wrong:** *The hoe swings once and never again.* Nothing
ticks the cooldowns: without the loop at the top of `_physics_process()`,
`time_left` stays at 0.8 and `is_ready()` never turns true.

**Solution:** [solutions/step-28/](solutions/step-28/)

### Step 29: Cooldown rings on the HUD

**Goal:** show each tool's cooldown as a ring that fills clockwise round
its slot on the tool bar and flashes with a blip when it is full, and put
the buttons that change tools either side of the bar.

**Nodes and settings:** open `scenes/hud.tscn`. The rings are made in
code, as the slots are; the scene gets the two prompts and a sound.

1. **The prompts.** Drag `shell/prompt_hint.tscn` from the FileSystem
   dock onto **HUD** twice, and name the copies **PreviousHint** and
   **NextHint**. Give both **Anchors Preset** Center Bottom, Theme
   `ui_kit.tres`, Mouse Filter Ignore, **Grow Direction > Vertical** Both
   and an empty **Text**, then:

   | | PreviousHint | NextHint |
   | --- | --- | --- |
   | Action | `previous_tool` | `next_tool` |
   | Offsets (left, top, right, bottom) | −84, −23, −68, −9 | 68, −23, 84, −9 |
   | Grow Direction > Horizontal | Begin | End |

   The tool bar runs from −64 to 64, so the prompts stand 4 px either
   side of it. Each grows from the edge next to the bar, so a wider prompt
   (a controller's "LB") spreads away from the bar, not into it. In the
   editor both still read "E Deliver", the prompt scene's own example:
   `PromptHint` sets the key and the text only when the game runs.
2. **The blip.** Add an **AudioStreamPlayer** `ReadySound` to **HUD** on
   `SFX`, with `sfx_ready.wav`.

**Code:** add `progress()` to the end of `scripts/cooldown.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Cooldown
extends RefCounted
## A wait after something is used before it can be used again. Its owner
## counts it down by calling tick() each frame, so it runs only while its
## owner runs: pause the owner and the cooldown waits too. A plain object,
## not a node: it needs no place in the scene tree, and a test can make one
## and tick it by hand.

## Emitted once, the moment the wait runs out.
signal ready

## How long the wait is, in seconds.
var duration := 1.0
## The seconds still to wait: 0 when ready.
var time_left := 0.0


func _init(seconds: float) -> void:
	duration = seconds


## Starts the wait again from the beginning.
func start() -> void:
	time_left = duration


## True once the wait is over, and before it has ever started.
func is_ready() -> bool:
	return time_left <= 0.0


## Counts the wait down by delta seconds, and says so when it ends.
func tick(delta: float) -> void:
	if time_left <= 0.0:
		return
	time_left = maxf(time_left - delta, 0.0)
	if time_left == 0.0:
		ready.emit()


## How much of the wait has passed, from 0 just after start() to 1 when
## ready: what a ring on the HUD fills to.
func progress() -> float:
	if duration <= 0.0:
		return 1.0
	return 1.0 - time_left / duration
```

Replace `scripts/hud.gd` with this. `RING_UNDER`, `RING_PROGRESS`,
`RING_FLASH`, `FLASH_TIME`, `_ready_sound`, `_cooldowns`,
`show_cooldowns()` and `_flash()` are new, `_make_slot()` adds the ring and
the flash to a tool with a cooldown, and `_process()` fills the rings:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The farm's heads-up display, drawn over the map: the clock, the season,
## the day's weather and the week as seven boxes with the fair on the last, the
## fair's basket, the tool bar with a ring on each tool that is cooling down
## and the buttons that step through it, and the bag with what the farmer
## has gathered.

const ICONS := preload("res://assets/ui/hud_icons.png")
## Where each kind of day box is on the icon sheet.
const DAY_BOX := Rect2(32, 16, 16, 16)
const DAY_PAST := Rect2(48, 16, 16, 16)
const DAY_TODAY := Rect2(64, 16, 16, 16)
const DAY_FAIR := Rect2(80, 16, 16, 16)
const RINGS := preload("res://assets/ui/hud_rings.png")
const SLOT := Rect2(0, 0, 24, 24)
const SLOT_SELECTED := Rect2(24, 0, 24, 24)
## A cooldown's ring: the dark track, the part that fills, and the flash
## when it is full.
const RING_UNDER := Rect2(48, 0, 24, 24)
const RING_PROGRESS := Rect2(72, 0, 24, 24)
const RING_FLASH := Rect2(96, 0, 24, 24)
## How long the flash takes to fade.
const FLASH_TIME := 0.4
const ITEMS := preload("res://assets/art/items.png")
## Each tool's icon on items.png.
const TOOL_ICONS := {"hoe": Rect2(96, 32, 16, 16), "can": Rect2(112, 32, 16, 16),
		"seeds_turnip": Rect2(64, 0, 16, 16), "seeds_bean": Rect2(80, 0, 16, 16),
		"seeds_pumpkin": Rect2(96, 0, 16, 16)}
## The basket and the tick on hud_icons.png.
const BASKET := Rect2(96, 16, 16, 16)
const TICK := Rect2(112, 16, 16, 16)
## Each season's icon on hud_icons.png, after the weather's.
const SEASON_ICONS := {"spring": Rect2(64, 0, 16, 16), "summer": Rect2(80, 0, 16, 16),
		"autumn": Rect2(96, 0, 16, 16), "winter": Rect2(112, 0, 16, 16)}
## The clock's sun and moon.
const CLOCK_DAY := Rect2(0, 16, 16, 16)
const CLOCK_NIGHT := Rect2(16, 16, 16, 16)

@onready var _time: Label = $Clock/Row/Time
@onready var _clock_icon: AtlasTexture = ($Clock/Row/Icon as TextureRect).texture
@onready var _season: TextureRect = $Week/Row/Season
@onready var _day: Label = $Week/Row/Day
@onready var _weather: TextureRect = $Week/Row/Weather
@onready var _days: HBoxContainer = $Week/Row/Days
@onready var _tools: HBoxContainer = $Tools
@onready var _bag: PanelContainer = $Bag
@onready var _bag_row: HBoxContainer = $Bag/Row
@onready var _basket_row: HBoxContainer = $Basket/Row
@onready var _ready_sound: AudioStreamPlayer = $ReadySound

## The cooldowns the rings show, by the name of their slot.
var _cooldowns: Dictionary[String, Cooldown] = {}


func _ready() -> void:
	# One box a day, made here rather than drawn seven times in the scene.
	for i in Game.WEEK_DAYS:
		var box := TextureRect.new()
		box.texture = _icon(ICONS, DAY_BOX)
		_days.add_child(box)
	Game.day_started.connect(show_day)
	show_day(Game.day())
	for tool in Farmer.TOOLS:
		_tools.add_child(_make_slot(tool))
	Game.items_changed.connect(_show_counts)
	show_tool(Farmer.TOOLS[0])
	_show_counts()


# Every frame, the clock shows the time Game keeps, with a moon at night.
# The HUD pauses with the game, and so does the clock.
func _process(_delta: float) -> void:
	_time.text = Game.clock_text(Game.minute())
	_clock_icon.region = CLOCK_NIGHT if NightLight.is_night(Game.minute()) else CLOCK_DAY
	# Each ring fills as its wait passes, and shows only while it runs.
	for slot_name in _cooldowns:
		var ring := _tools.get_node(slot_name + "/Ring") as TextureProgressBar
		var cooldown := _cooldowns[slot_name]
		ring.visible = not cooldown.is_ready()
		ring.value = cooldown.progress()


## Shows the week with this day as today: the season, the day's weather,
## the days gone crossed off, and the fair's rosette on the last until it
## comes.
func show_day(day: int) -> void:
	_season.texture = _icon(ICONS, SEASON_ICONS[Game.season()])
	_day.text = "Day %d" % day
	_weather.texture = Game.weather_kind(day).icon
	for i in _days.get_child_count():
		var box_day := i + 1
		var region := DAY_BOX
		if box_day < day:
			region = DAY_PAST
		elif box_day == day:
			region = DAY_TODAY
		elif box_day == Game.WEEK_DAYS:
			region = DAY_FAIR
		((_days.get_child(i) as TextureRect).texture as AtlasTexture).region = region


## Rings the tool in hand on the tool bar.
func show_tool(tool: String) -> void:
	for slot: TextureRect in _tools.get_children():
		(slot.texture as AtlasTexture).region = SLOT_SELECTED if slot.name == tool else SLOT


## Shows these cooldowns on the tool bar's rings, by tool, and flashes a
## ring when its wait ends. The farm calls this with the farmer's.
func show_cooldowns(cooldowns: Dictionary[String, Cooldown]) -> void:
	_cooldowns = cooldowns
	for slot_name in cooldowns:
		cooldowns[slot_name].ready.connect(_flash.bind(slot_name))


# A ring that has just filled lights up and fades, with a blip.
func _flash(slot_name: String) -> void:
	var flash := _tools.get_node(slot_name + "/Flash") as TextureRect
	flash.show()
	flash.modulate.a = 1.0
	var fade := flash.create_tween()
	fade.tween_property(flash, "modulate:a", 0.0, FLASH_TIME)
	fade.tween_callback(flash.hide)
	_ready_sound.play()


# One slot of the tool bar: a ring, the tool's icon in it and, for seeds,
# how many are left; a tool with a cooldown gets a ring that fills as it
# runs, and a flash for when it is full. The slot is named after its tool.
func _make_slot(tool: String) -> TextureRect:
	var slot := TextureRect.new()
	slot.name = tool
	slot.texture = _icon(RINGS, SLOT)
	var icon := TextureRect.new()
	icon.texture = _icon(ITEMS, TOOL_ICONS[tool])
	icon.position = Vector2(4, 4)
	slot.add_child(icon)
	if tool.begins_with("seeds_"):
		var count := Label.new()
		count.name = "Count"
		count.position = Vector2(8, 10)
		count.size = Vector2(13, 14)
		count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		slot.add_child(count)
	if Farmer.COOLDOWNS.has(tool):
		var ring := TextureProgressBar.new()
		ring.name = "Ring"
		ring.texture_under = _icon(RINGS, RING_UNDER)
		ring.texture_progress = _icon(RINGS, RING_PROGRESS)
		ring.fill_mode = TextureProgressBar.FILL_CLOCKWISE
		ring.max_value = 1.0
		ring.step = 0.0
		ring.hide()
		slot.add_child(ring)
		var flash := TextureRect.new()
		flash.name = "Flash"
		flash.texture = _icon(RINGS, RING_FLASH)
		flash.hide()
		slot.add_child(flash)
	return slot


# Called whenever what the farmer carries changes: the seed counts on the
# tool bar, and the bag, which lists each gathered item the farmer has.
func _show_counts() -> void:
	for slot in _tools.get_children():
		var count := slot.get_node_or_null("Count") as Label
		if count != null:
			count.text = str(Game.count(slot.name))
	for old in _bag_row.get_children():
		old.free()
	# Every item with an ItemData, in the order the farmer first got them,
	# but for the seeds: the tool bar counts those.
	for item in Game.carried():
		var data := ItemData.find(item)
		if data == null or TOOL_ICONS.has(item):
			continue
		var icon := TextureRect.new()
		icon.name = item
		icon.texture = data.icon
		_bag_row.add_child(icon)
		var count := Label.new()
		count.name = item + "_count"
		count.text = str(Game.count(item))
		_bag_row.add_child(count)
	# An empty bag isn't shown.
	_bag.visible = _bag_row.get_child_count() > 0
	_show_basket()


# The fair's list: each item with how many the farmer has of how many the
# judge wants, or a tick once there are enough.
func _show_basket() -> void:
	for old in _basket_row.get_children():
		old.free()
	var basket := TextureRect.new()
	basket.texture = _icon(ICONS, BASKET)
	_basket_row.add_child(basket)
	var wanted := Game.fair_list()
	for item: String in wanted:
		var icon := TextureRect.new()
		icon.texture = ItemData.find(item).icon
		_basket_row.add_child(icon)
		var need := int(wanted[item])
		if Game.count(item) >= need:
			var tick := TextureRect.new()
			tick.name = item + "_tick"
			tick.texture = _icon(ICONS, TICK)
			_basket_row.add_child(tick)
		else:
			var count := Label.new()
			count.name = item + "_count"
			count.text = "%d/%d" % [Game.count(item), need]
			_basket_row.add_child(count)


# A picture cut from a sheet: an AtlasTexture of its region.
func _icon(sheet: Texture2D, region: Rect2) -> AtlasTexture:
	var icon := AtlasTexture.new()
	icon.atlas = sheet
	icon.region = region
	return icon
```

In `scripts/farm.gd`, `_ready()` hands the farmer's cooldowns to the HUD,
on the line after the one that connects `tool_changed`:

<!-- snippet -->
```gdscript
	_hud.show_cooldowns(_farmer.cooldowns)
```

<details>
<summary>The whole of scripts/farm.gd after this step</summary>

`scripts/farm.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The farm: the scene the game plays in. It holds the farmer and the menus,
## and shows one map at a time: the outside, or the inside of a building.
## Going through a door fades to black, swaps the map and fades back; so
## does a night's sleep, which ends in bed the next morning.

## Where the maps' scenes are: each is named after its map.
const MAP_PATH := "res://scenes/maps/%s.tscn"
## How long the screen takes to go black between maps, and to come back.
const FADE_TIME := 0.25
## How long the night takes to fall, and the morning to come.
const NIGHT_TIME := 1.0
## The first minute the bed lets the farmer sleep: 18:00.
const SLEEP_FROM := 18 * 60
## Seconds between the end of the week and the end screen, for the jingle.
const END_WAIT := 1.5

## The map on show.
var map: Map

## The fade between two maps, while it runs.
var _fade: Tween

@onready var _world: Node2D = $World
@onready var _farmer: Farmer = $World/Farmer
@onready var _hud: Hud = $HUD
@onready var _weather: Node2D = $Weather
@onready var _black: ColorRect = $Fade/Black
@onready var _door_sound: AudioStreamPlayer = $Fade/DoorSound
@onready var _sleep_sound: AudioStreamPlayer = $Fade/SleepSound
@onready var _morning_sound: AudioStreamPlayer = $Fade/MorningSound
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _end_screen: EndScreen = $EndScreen
@onready var _music: AudioStreamPlayer = $Music
@onready var _win_sound: AudioStreamPlayer = $WinSound
@onready var _lose_sound: AudioStreamPlayer = $LoseSound


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	# Game is an autoload, so its signals reach any scene: here, midnight.
	Game.day_ended.connect(_on_day_ended)
	Game.hour_changed.connect(_on_hour_changed)
	_farmer.tool_used.connect(_on_tool_used)
	_farmer.tool_changed.connect(_hud.show_tool)
	_hud.show_cooldowns(_farmer.cooldowns)
	_farmer.interacted.connect(_on_interacted)
	# The pause menu shows the seed as it was typed, to share the week.
	if Game.seed_text() != "":
		_pause_menu.footer = "Seed: %s" % Game.seed_text()
	Game.running = true
	_show_map(Game.map())
	# Continue puts the farmer back where they were; a new week starts them
	# outside, at the farmhouse door.
	if Game.has_spot():
		_farmer.place(Game.spot(), Game.facing())
	else:
		_farmer.place(map.door(&"farmhouse").exit_position(), "down")
	# A week loaded after the fair closed is already lost.
	if Game.fair_over():
		_lose.call_deferred()
	print("Random, Timers and Cooldowns ready: slot %d, day %d, %s, %s" % [
			Saves.slot, Game.day(), Game.clock_text(Game.minute()), Game.map()])


# Leaving the farm, for the title or a test: the clock stops.
func _exit_tree() -> void:
	Game.running = false


# Puts a map in the World, under the farmer, and keeps the camera inside it.
func _show_map(map_name: String) -> void:
	map = (load(MAP_PATH % map_name) as PackedScene).instantiate() as Map
	_world.add_child(map)
	# First in the World: the World sorts its children by y, the map's
	# buildings and trees with the farmer, and the map's own ground layers
	# are drawn below them all by their z index.
	_world.move_child(map, 0)
	# Connected at run time: the map didn't exist until now.
	map.door_entered.connect(_on_door_entered)
	map.used.connect(_on_used)
	_farmer.set_limits(map.size)
	Game.set_map(map_name)
	# Rain and snow fall outside only.
	_weather.set(&"outdoors", map_name == "outside")


# Fades to black over a time, frees the map on show, calls arrive (which
# shows the next one), and fades back in. The farmer stands still meanwhile.
func _change_map(time: float, arrive: Callable) -> void:
	_farmer.set_physics_process(false)
	var old_map := map
	_fade = create_tween()
	_fade.tween_property(_black, ^"color:a", 1.0, time)
	_fade.tween_callback(old_map.queue_free)
	# tween_await (new in 4.7) holds the tween until the old map has left
	# the tree, so the two maps are never in the World together.
	_fade.tween_await(old_map.tree_exited).set_timeout(1.0)
	_fade.tween_callback(arrive)
	_fade.tween_property(_black, ^"color:a", 0.0, time)
	_fade.tween_callback(_farmer.set_physics_process.bind(true))


func _on_door_entered(to_map: String, to_door: StringName) -> void:
	# One change at a time: a door touched during a fade is ignored.
	if _fade != null and _fade.is_running():
		return
	_door_sound.play()
	_change_map(FADE_TIME, _arrive.bind(to_map, to_door))


# The middle of a door's fade, with the screen black: the new map, and the
# farmer just out of its door, facing away from it.
func _arrive(to_map: String, to_door: StringName) -> void:
	_show_map(to_map)
	var door := map.door(to_door)
	_farmer.place(door.exit_position(), "up" if door.exit.y < 0 else "down")


func _on_used(what: StringName) -> void:
	match what:
		&"Bed":
			if Game.minute() >= SLEEP_FROM:
				_sleep()
			else:
				Toast.show_message("Too early for bed: you can sleep from 18:00.")
		&"NoticeBoard":
			Toast.show_message("The fair, day 7, 09:00 to 18:00. Bring %s." % _list_text(Game.fair_list()))
		&"Judge":
			_on_stall()


# The judge's stall: on the fair's day, in its hours, a full basket wins.
func _on_stall() -> void:
	if not Game.fair_open():
		Toast.show_message("The judge comes on day 7, 09:00 to 18:00.")
		return
	var missing := {}
	var wanted := Game.fair_list()
	for item: String in wanted:
		if Game.count(item) < int(wanted[item]):
			missing[item] = int(wanted[item]) - Game.count(item)
	if not missing.is_empty():
		Toast.show_message("Still missing: %s." % _list_text(missing))
		return
	_farmer.set_physics_process(false)
	_end_run(_win_sound, "First prize!", "The judge loves your basket.")


# "Turnip x2, Wild leek x1 and Egg x1" from {"turnip": 2, "wild_leek": 1,
# "egg": 1}: each item by the name in its ItemData.
func _list_text(items: Dictionary) -> String:
	var parts: Array[String] = []
	for item: String in items:
		parts.append("%s x%d" % [ItemData.find(item).display_name, int(items[item])])
	if parts.size() == 1:
		return parts[0]
	return ", ".join(parts.slice(0, -1)) + " and " + parts[-1]


# 18:00 on the last day: the fair closes, and a week without a prize is lost.
func _on_hour_changed(_hour: int) -> void:
	if Game.fair_over():
		_lose()


func _lose() -> void:
	_farmer.set_physics_process(false)
	_end_run(_lose_sound, "The fair is over", "The judge has gone home. Next week, then.")


# Ends the week, won or lost: the clock stops, a jingle, a moment to take it
# in, then the end screen, which pauses everything and leads to the title.
func _end_run(jingle: AudioStreamPlayer, heading: String, message: String) -> void:
	# Only once, and no pausing from here on: a save now would keep a week
	# that is over.
	if _pause_menu.process_mode == Node.PROCESS_MODE_DISABLED:
		return
	_pause_menu.process_mode = Node.PROCESS_MODE_DISABLED
	Game.running = false
	_music.stop()
	jingle.play()
	await get_tree().create_timer(END_WAIT, false).timeout
	_end_screen.open(heading, message)


# A tool works on the map's field, if the map has one.
func _on_tool_used(tool: String, at: Vector2) -> void:
	var field := map.field()
	if field == null:
		return
	match Farmer.kind_of(tool):
		"hoe":
			field.till(at)
		"can":
			field.water(at)
		"seeds":
			if Game.count(tool) <= 0:
				Toast.show_message("No seeds of that kind left.")
			elif field.plant(at, Game.crop(tool.trim_prefix("seeds_"))):
				Game.add_item(tool, -1)


# Interact in front of a ready crop picks it.
func _on_interacted(at: Vector2) -> void:
	var field := map.field()
	if field != null and field.harvest(at):
		_farmer.pick_up()


# 24:00: the farmer falls asleep wherever they are. If a door's fade is
# running, the night waits for it.
func _on_day_ended() -> void:
	if _fade != null and _fade.is_running():
		await _fade.finished
	_sleep()


# The night: the clock stops, the screen goes slowly black, and the next day
# starts in the farmhouse, the farmer by their bed.
func _sleep() -> void:
	Game.running = false
	_sleep_sound.play()
	_change_map(NIGHT_TIME, _wake)


func _wake() -> void:
	Game.start_day()
	_show_map("farmhouse_inside")
	_farmer.place(map.spot(&"Bed"), "down")
	_morning_sound.play()
	Game.running = true


# Just before a save: where the farmer stands is where Continue will put them.
func _on_saving() -> void:
	Game.set_spot(_farmer.position, _farmer.facing)
```

</details>

**Why it works:** a `TextureProgressBar` draws its under texture, then as
much of its progress texture as its value covers. With **Fill Mode**
`FILL_CLOCKWISE` it cuts the progress texture as a slice of a pie,
starting at the top (a **Radial Initial Angle** of 0) and sweeping
clockwise, so a ring texture fills like a clock hand going round. The HUD
asks each cooldown for its `progress()` every frame, because it changes
every frame; the flash, which happens once, listens to the cooldown's
`ready` signal instead. The prompts are the shell's `PromptHint`: they
listen to `Prompts.changed`, so they swap to the controller's buttons the
moment one is used, and back to the keys the moment a key is.

**Screenshot:** ![The HUD scene with PreviousHint selected: PreviousHint and NextHint are boxed in the Scene dock under Tools, the Inspector's Action reads previous_tool with an empty Text, and in the 2D view both prompts still show the prompt scene's own E and Deliver](../../docs/img/09/step-29.png)

![hud.gd in the script editor at show_cooldowns(): each cooldown's ready signal is connected to _flash with its slot's name bound, and _flash shows the flash, fades it with a tween and plays the blip](../../docs/img/09/step-29-script.png)

**Checkpoint:** press **F5** and start a new week.

1. Q and R stand on keycaps either side of the tool bar.
2. Press **J** with the hoe: a teal ring runs clockwise round the hoe's
   slot from the top for 0.8 s, flashes yellow with a blip and goes.
3. Take the can (**R**) and pour: its ring takes 1.2 s.
4. Take the seeds: they plant with no ring.
5. Press a button on a controller: the prompts become its shoulder
   buttons. Press a key: they turn back.

![10:00 on day 1, the game paused: the hoe's slot has a teal ring most of the way round, the can's a quarter, and the Q and R keycaps stand either side of the tool bar](../../docs/img/09/step-29-game.png)

![The same with a controller last used: the prompts show the left and right shoulder buttons](../../docs/img/09/step-29-game-pad.png)

**If it goes wrong:** *The ring stays empty, then is suddenly full halfway
through.* The ring's **Step** is still 1, its default: a `Range` rounds
its value to a whole number of steps, so with a **Max Value** of 1 every
value below 0.5 becomes 0 and every value above it becomes 1. Set `step`
to 0 so any value between 0 and 1 is kept.

**Solution:** [solutions/step-29/](solutions/step-29/)

### Step 30: Sprint and Keen Eye

**Goal:** give the farmer two abilities with their own buttons and rings:
Sprint, double speed for 1.5 s with a 6 s cooldown, and Keen Eye, which
makes the forage and closed chests within 8 tiles glow for 8 s and then
cools down for 40 s.

**Nodes and settings:** the `sprint` and `keen_eye` actions have been in
the Input Map since step 3 (Shift and the right face button, F and the
top face button).

1. **The farmer's sounds.** Open `farmer.tscn` and add three
   **AudioStreamPlayer**s on `SFX`: `SprintSound` (`sfx_sprint.wav`),
   `KeenSound` (`sfx_keen.wav`) and `DeniedSound` (`sfx_denied.wav`), the
   low buzz for anything used while it cools down.
2. **The glow.** Open `forage.tscn` and add an **AnimatedSprite2D**
   `Glow` under the root: Sprite Frames `assets/art/farm_effects.tres`,
   Animation `keen_glow`, Position (0, −6), Visible off. Then select the
   root, **Forage**, and in the **Node** dock's **Groups** tab add it to a
   group named `keen`. Do the same in `chest.tscn`, with the Glow at
   (0, −8) and the root **Chest** in `keen`.
3. **The abilities bar.** Open `hud.tscn` and add an **HBoxContainer**
   `Abilities`: **Anchors Preset** Bottom Right, offsets left −56, top
   −43, right −4, bottom −4, **Grow Direction** Begin both ways, Theme
   `ui_kit.tres`, Separation 4, Mouse Filter Ignore. The script fills it
   with a column for each ability: its button over its slot.

**Code:** replace `scripts/farmer.gd` with this. `ability_started`,
`ability_ended`, `ABILITIES`, `SPRINT_FACTOR`, `lasting`, the sounds,
`use_ability()` and `is_active()` are new; `COOLDOWNS` has the abilities,
`_physics_process()` ticks `lasting` too and sprints, `_unhandled_input()`
reads the two buttons, and `use_tool()` buzzes:

```gdscript
# SPDX-License-Identifier: MIT
class_name Farmer
extends CharacterBody2D
## The farmer, seen from above. They walk in any direction and face the way
## they last walked, in one of four facings, and use a tool on the tile in
## front of them.

## Emitted when a tool's animation has played, with the tool and the point
## on the map it was used on: the middle of the tile in front.
signal tool_used(tool: String, at: Vector2)
## Emitted when the farmer takes another tool in hand.
signal tool_changed(tool: String)
## Emitted when interact is pressed, with the point in front of the farmer.
## It isn't marked handled: a Reach the farmer stands in gets it too.
signal interacted(at: Vector2)
## Emitted when an ability starts, and when it wears off.
signal ability_started(ability: String)
signal ability_ended(ability: String)

## Walking speed, in pixels a second.
const SPEED := 64.0
## The tools, in the order next_tool steps through them. Seeds are tools too.
const TOOLS: Array[String] = ["hoe", "can", "seeds_turnip", "seeds_bean", "seeds_pumpkin"]
## The animation row each kind of tool plays.
const ACTIONS := {"hoe": "tilling", "can": "watering", "seeds": "seeding"}
## The Tool layer's pictures for each kind of tool: one sheet per tool, on
## the same grid as the body.
const TOOL_FRAMES := {
	"hoe": preload("res://assets/art/char_farm_6tla_till_v01.tres"),
	"can": preload("res://assets/art/char_farm_6tla_wcan_v01.tres"),
	"seeds": preload("res://assets/art/char_farm_6tla_seed_v01.tres"),
}
## How long each tool and ability must rest after it is used, in seconds,
## counted from the moment it is used. Seeds have no cooldown.
const COOLDOWNS := {"hoe": 0.8, "can": 1.2, "sprint": 6.0, "keen_eye": 40.0}
## The abilities, each with how long it lasts once used, in seconds.
const ABILITIES := {"sprint": 1.5, "keen_eye": 8.0}
## How many times faster a sprint is than a walk.
const SPRINT_FACTOR := 2.0
## Where a tool works, from the farmer's feet, for each facing: the middle of
## the tile in front of them.
const FRONT := {"down": Vector2(0, 8), "up": Vector2(0, -14), "right": Vector2(12, -3), "left": Vector2(-12, -3)}

## Which way they face: "down", "up", "right" or "left", as the animations
## are named.
var facing := "down"
## The tool in hand.
var tool := "hoe"
## True while a tool's animation plays: the farmer stands still.
var busy := false
## Each tool's Cooldown, by tool: made from COOLDOWNS when the farmer is
## ready, and counted down in _physics_process().
var cooldowns: Dictionary[String, Cooldown] = {}
## Each ability's time left to last, by ability: a Cooldown too, counted
## down the same way, and over when it is ready.
var lasting: Dictionary[String, Cooldown] = {}

@onready var _layers: Array[AnimatedSprite2D] = [$Doll/Body, $Doll/Smock, $Doll/Hair, $Doll/Hat, $Doll/Tool]
@onready var _camera: Camera2D = $Camera
@onready var _tool_layer: AnimatedSprite2D = $Doll/Tool
@onready var _sounds := {"sprint": $SprintSound, "keen_eye": $KeenSound}
@onready var _denied_sound: AudioStreamPlayer = $DeniedSound


func _ready() -> void:
	for each_tool: String in COOLDOWNS:
		cooldowns[each_tool] = Cooldown.new(COOLDOWNS[each_tool])
	for ability: String in ABILITIES:
		lasting[ability] = Cooldown.new(ABILITIES[ability])
		# A lasting time that runs out is the ability wearing off.
		lasting[ability].ready.connect(ability_ended.emit.bind(ability))


func _physics_process(delta: float) -> void:
	# The cooldowns run while the farmer does: before the busy return, so
	# they count down during a swing too, and not at all while paused.
	for cooldown: Cooldown in cooldowns.values():
		cooldown.tick(delta)
	for time: Cooldown in lasting.values():
		time.tick(delta)
	if busy:
		return
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = direction * SPEED * (SPRINT_FACTOR if is_active("sprint") else 1.0)
	move_and_slide()
	if direction != Vector2.ZERO:
		facing = _facing_for(direction)
		_play("walk_" + facing)
	else:
		_play("idle_" + facing)


func _unhandled_input(event: InputEvent) -> void:
	# Not while a tool is in use, nor while the farm holds them still.
	if busy or not is_physics_processing():
		return
	if event.is_action_pressed(&"use_tool"):
		get_viewport().set_input_as_handled()
		use_tool()
	elif event.is_action_pressed(&"interact"):
		interacted.emit(front())
	elif event.is_action_pressed(&"sprint"):
		get_viewport().set_input_as_handled()
		use_ability("sprint")
	elif event.is_action_pressed(&"keen_eye"):
		get_viewport().set_input_as_handled()
		use_ability("keen_eye")
	elif event.is_action_pressed(&"next_tool"):
		get_viewport().set_input_as_handled()
		set_tool(TOOLS[(TOOLS.find(tool) + 1) % TOOLS.size()])
	elif event.is_action_pressed(&"previous_tool"):
		get_viewport().set_input_as_handled()
		# posmod keeps -1 at the end of the list, where % would give -1.
		set_tool(TOOLS[posmod(TOOLS.find(tool) - 1, TOOLS.size())])


## Takes a tool in hand: the Tool layer shows it, and the tool bar is told.
func set_tool(new_tool: String) -> void:
	tool = new_tool
	var animation := _tool_layer.animation
	_tool_layer.sprite_frames = TOOL_FRAMES[kind_of(tool)]
	# A new SpriteFrames starts again from its default animation: play the
	# one the other layers are on.
	_tool_layer.play(animation)
	tool_changed.emit(tool)


## The kind of a tool: "hoe", "can" or, for any seeds, "seeds".
static func kind_of(a_tool: String) -> String:
	return "seeds" if a_tool.begins_with("seeds_") else a_tool


## Plays the tool's animation on the spot, then says the tool was used. A
## tool still cooling down does nothing; one that is ready starts its
## cooldown now, with the swing.
func use_tool() -> void:
	var cooldown: Cooldown = cooldowns.get(tool)
	if cooldown != null:
		if not cooldown.is_ready():
			_denied_sound.play()
			return
		cooldown.start()
	busy = true
	_play(ACTIONS[kind_of(tool)] + "_" + facing)
	# await stops this function here and lets the game run on; it carries
	# on when the body layer has played the row to its end: 480 ms for the
	# hoe, 1120 for the can, 600 for seeds. The rows don't loop, so they end.
	await _layers[0].animation_finished
	busy = false
	tool_used.emit(tool, front())
	_play("idle_" + facing)


## Starts an ability, and its cooldown with it: Sprint doubles the walking
## speed for 1.5 s, and Keen Eye shows what is near for 8 s. One still
## cooling down only buzzes.
func use_ability(ability: String) -> void:
	if not cooldowns[ability].is_ready():
		_denied_sound.play()
		return
	cooldowns[ability].start()
	lasting[ability].start()
	(_sounds[ability] as AudioStreamPlayer).play()
	ability_started.emit(ability)


## True while an ability lasts.
func is_active(ability: String) -> bool:
	return not lasting[ability].is_ready()


## Bends to pick something up, standing still until the row has played.
func pick_up() -> void:
	busy = true
	_play("pickup_" + facing)
	await _layers[0].animation_finished
	busy = false
	_play("idle_" + facing)


## The middle of the tile in front of the farmer, on the map.
func front() -> Vector2:
	return position + (FRONT[facing] as Vector2)


## Puts the farmer somewhere at once, facing a way. The camera jumps there
## too, instead of gliding across the map from where they were.
func place(at: Vector2, face: String) -> void:
	position = at
	facing = face
	# A row still playing, such as watering when the night comes, plays out:
	# idle in its place would cut it short, and a row cut short never sends
	# animation_finished, so the farmer would stay busy for good.
	if not busy:
		_play("idle_" + facing)
	_camera.reset_smoothing()


## Keeps the camera inside a map of this size, in pixels.
func set_limits(map_size: Vector2i) -> void:
	_camera.limit_right = map_size.x
	_camera.limit_bottom = map_size.y


# The facing nearest a direction. Across wins a tie, so a diagonal faces the
# side.
func _facing_for(direction: Vector2) -> String:
	if absf(direction.x) >= absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"


# Plays one animation on every layer. Each starts it on the same frame, so the
# five pictures stay together.
func _play(animation: String) -> void:
	for layer in _layers:
		layer.play(animation)
```

Replace `scripts/hud.gd` with this. `ABILITY_ICONS`, `HINT`, `_abilities`,
`_slots`, `show_ability()` and `_make_ability()` are new; `_make_slot()`
now takes the slot's picture, so it makes the abilities' slots too:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The farm's heads-up display, drawn over the map: the clock, the season,
## the day's weather and the week as seven boxes with the fair on the last, the
## fair's basket, the tool bar with a ring on each tool that is cooling down
## and the buttons that step through it, the abilities with their buttons and
## rings, and the bag with what the farmer has gathered.

const ICONS := preload("res://assets/ui/hud_icons.png")
## Where each kind of day box is on the icon sheet.
const DAY_BOX := Rect2(32, 16, 16, 16)
const DAY_PAST := Rect2(48, 16, 16, 16)
const DAY_TODAY := Rect2(64, 16, 16, 16)
const DAY_FAIR := Rect2(80, 16, 16, 16)
const RINGS := preload("res://assets/ui/hud_rings.png")
const SLOT := Rect2(0, 0, 24, 24)
const SLOT_SELECTED := Rect2(24, 0, 24, 24)
## A cooldown's ring: the dark track, the part that fills, and the flash
## when it is full.
const RING_UNDER := Rect2(48, 0, 24, 24)
const RING_PROGRESS := Rect2(72, 0, 24, 24)
const RING_FLASH := Rect2(96, 0, 24, 24)
## How long the flash takes to fade.
const FLASH_TIME := 0.4
const ITEMS := preload("res://assets/art/items.png")
## Each tool's icon on items.png.
const TOOL_ICONS := {"hoe": Rect2(96, 32, 16, 16), "can": Rect2(112, 32, 16, 16),
		"seeds_turnip": Rect2(64, 0, 16, 16), "seeds_bean": Rect2(80, 0, 16, 16),
		"seeds_pumpkin": Rect2(96, 0, 16, 16)}
## The basket and the tick on hud_icons.png.
const BASKET := Rect2(96, 16, 16, 16)
const TICK := Rect2(112, 16, 16, 16)
## Each season's icon on hud_icons.png, after the weather's.
const SEASON_ICONS := {"spring": Rect2(64, 0, 16, 16), "summer": Rect2(80, 0, 16, 16),
		"autumn": Rect2(96, 0, 16, 16), "winter": Rect2(112, 0, 16, 16)}
## Each ability's icon on hud_icons.png.
const ABILITY_ICONS := {"sprint": Rect2(0, 32, 16, 16), "keen_eye": Rect2(16, 32, 16, 16)}
## A button prompt, put above each ability.
const HINT := preload("res://shell/prompt_hint.tscn")
## The clock's sun and moon.
const CLOCK_DAY := Rect2(0, 16, 16, 16)
const CLOCK_NIGHT := Rect2(16, 16, 16, 16)

@onready var _time: Label = $Clock/Row/Time
@onready var _clock_icon: AtlasTexture = ($Clock/Row/Icon as TextureRect).texture
@onready var _season: TextureRect = $Week/Row/Season
@onready var _day: Label = $Week/Row/Day
@onready var _weather: TextureRect = $Week/Row/Weather
@onready var _days: HBoxContainer = $Week/Row/Days
@onready var _tools: HBoxContainer = $Tools
@onready var _abilities: HBoxContainer = $Abilities
@onready var _bag: PanelContainer = $Bag
@onready var _bag_row: HBoxContainer = $Bag/Row
@onready var _basket_row: HBoxContainer = $Basket/Row
@onready var _ready_sound: AudioStreamPlayer = $ReadySound

## The cooldowns the rings show, by the name of their slot.
var _cooldowns: Dictionary[String, Cooldown] = {}
## Every slot, the tools' and the abilities', by name.
var _slots: Dictionary[String, TextureRect] = {}


func _ready() -> void:
	# One box a day, made here rather than drawn seven times in the scene.
	for i in Game.WEEK_DAYS:
		var box := TextureRect.new()
		box.texture = _icon(ICONS, DAY_BOX)
		_days.add_child(box)
	Game.day_started.connect(show_day)
	show_day(Game.day())
	for tool in Farmer.TOOLS:
		_tools.add_child(_make_slot(tool, _icon(ITEMS, TOOL_ICONS[tool])))
	for ability: String in Farmer.ABILITIES:
		_abilities.add_child(_make_ability(ability))
	Game.items_changed.connect(_show_counts)
	show_tool(Farmer.TOOLS[0])
	_show_counts()


# Every frame, the clock shows the time Game keeps, with a moon at night.
# The HUD pauses with the game, and so does the clock.
func _process(_delta: float) -> void:
	_time.text = Game.clock_text(Game.minute())
	_clock_icon.region = CLOCK_NIGHT if NightLight.is_night(Game.minute()) else CLOCK_DAY
	# Each ring fills as its wait passes, and shows only while it runs.
	for slot_name in _cooldowns:
		var ring := _slots[slot_name].get_node("Ring") as TextureProgressBar
		var cooldown := _cooldowns[slot_name]
		ring.visible = not cooldown.is_ready()
		ring.value = cooldown.progress()


## Shows the week with this day as today: the season, the day's weather,
## the days gone crossed off, and the fair's rosette on the last until it
## comes.
func show_day(day: int) -> void:
	_season.texture = _icon(ICONS, SEASON_ICONS[Game.season()])
	_day.text = "Day %d" % day
	_weather.texture = Game.weather_kind(day).icon
	for i in _days.get_child_count():
		var box_day := i + 1
		var region := DAY_BOX
		if box_day < day:
			region = DAY_PAST
		elif box_day == day:
			region = DAY_TODAY
		elif box_day == Game.WEEK_DAYS:
			region = DAY_FAIR
		((_days.get_child(i) as TextureRect).texture as AtlasTexture).region = region


## Rings the tool in hand on the tool bar.
func show_tool(tool: String) -> void:
	for slot: TextureRect in _tools.get_children():
		(slot.texture as AtlasTexture).region = SLOT_SELECTED if slot.name == tool else SLOT


## Lights an ability's slot while it lasts.
func show_ability(ability: String, on: bool) -> void:
	(_slots[ability].texture as AtlasTexture).region = SLOT_SELECTED if on else SLOT


## Shows these cooldowns on the slots' rings, by tool or ability, and
## flashes a ring when its wait ends. The farm calls this with the farmer's.
func show_cooldowns(cooldowns: Dictionary[String, Cooldown]) -> void:
	_cooldowns = cooldowns
	for slot_name in cooldowns:
		cooldowns[slot_name].ready.connect(_flash.bind(slot_name))


# A ring that has just filled lights up and fades, with a blip.
func _flash(slot_name: String) -> void:
	var flash := _slots[slot_name].get_node("Flash") as TextureRect
	flash.show()
	flash.modulate.a = 1.0
	var fade := flash.create_tween()
	fade.tween_property(flash, "modulate:a", 0.0, FLASH_TIME)
	fade.tween_callback(flash.hide)
	_ready_sound.play()


# One slot: a frame with an icon in it and, for seeds, how many are left; a
# tool or an ability with a cooldown gets a ring that fills as it runs, and
# a flash for when it is full. The slot is named after what it holds.
func _make_slot(tool: String, picture: Texture2D) -> TextureRect:
	var slot := TextureRect.new()
	slot.name = tool
	slot.texture = _icon(RINGS, SLOT)
	var icon := TextureRect.new()
	icon.texture = picture
	icon.position = Vector2(4, 4)
	slot.add_child(icon)
	_slots[tool] = slot
	if tool.begins_with("seeds_"):
		var count := Label.new()
		count.name = "Count"
		count.position = Vector2(8, 10)
		count.size = Vector2(13, 14)
		count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		slot.add_child(count)
	if Farmer.COOLDOWNS.has(tool):
		var ring := TextureProgressBar.new()
		ring.name = "Ring"
		ring.texture_under = _icon(RINGS, RING_UNDER)
		ring.texture_progress = _icon(RINGS, RING_PROGRESS)
		ring.fill_mode = TextureProgressBar.FILL_CLOCKWISE
		ring.max_value = 1.0
		ring.step = 0.0
		ring.hide()
		slot.add_child(ring)
		var flash := TextureRect.new()
		flash.name = "Flash"
		flash.texture = _icon(RINGS, RING_FLASH)
		flash.hide()
		slot.add_child(flash)
	return slot


# An ability's column: the button that uses it over its slot.
func _make_ability(ability: String) -> VBoxContainer:
	var column := VBoxContainer.new()
	column.name = ability
	column.add_theme_constant_override(&"separation", 1)
	var hint := HINT.instantiate() as PromptHint
	hint.action = StringName(ability)
	hint.text = ""
	hint.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(hint)
	var slot := _make_slot(ability, _icon(ICONS, ABILITY_ICONS[ability]))
	slot.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	column.add_child(slot)
	return column


# Called whenever what the farmer carries changes: the seed counts on the
# tool bar, and the bag, which lists each gathered item the farmer has.
func _show_counts() -> void:
	for slot in _tools.get_children():
		var count := slot.get_node_or_null("Count") as Label
		if count != null:
			count.text = str(Game.count(slot.name))
	for old in _bag_row.get_children():
		old.free()
	# Every item with an ItemData, in the order the farmer first got them,
	# but for the seeds: the tool bar counts those.
	for item in Game.carried():
		var data := ItemData.find(item)
		if data == null or TOOL_ICONS.has(item):
			continue
		var icon := TextureRect.new()
		icon.name = item
		icon.texture = data.icon
		_bag_row.add_child(icon)
		var count := Label.new()
		count.name = item + "_count"
		count.text = str(Game.count(item))
		_bag_row.add_child(count)
	# An empty bag isn't shown.
	_bag.visible = _bag_row.get_child_count() > 0
	_show_basket()


# The fair's list: each item with how many the farmer has of how many the
# judge wants, or a tick once there are enough.
func _show_basket() -> void:
	for old in _basket_row.get_children():
		old.free()
	var basket := TextureRect.new()
	basket.texture = _icon(ICONS, BASKET)
	_basket_row.add_child(basket)
	var wanted := Game.fair_list()
	for item: String in wanted:
		var icon := TextureRect.new()
		icon.texture = ItemData.find(item).icon
		_basket_row.add_child(icon)
		var need := int(wanted[item])
		if Game.count(item) >= need:
			var tick := TextureRect.new()
			tick.name = item + "_tick"
			tick.texture = _icon(ICONS, TICK)
			_basket_row.add_child(tick)
		else:
			var count := Label.new()
			count.name = item + "_count"
			count.text = "%d/%d" % [Game.count(item), need]
			_basket_row.add_child(count)


# A picture cut from a sheet: an AtlasTexture of its region.
func _icon(sheet: Texture2D, region: Rect2) -> AtlasTexture:
	var icon := AtlasTexture.new()
	icon.atlas = sheet
	icon.region = region
	return icon
```

In `scripts/chest.gd`, an opened chest leaves the `keen` group, in
`_ready()` and when it opens:

```gdscript
# SPDX-License-Identifier: MIT
extends StaticBody2D
## A chest put out this morning on one of the week's chest spots. Interact
## opens it, once: what is inside comes from the chest's own stream, so the
## order you open the chests in changes nothing.

## An iron chest or a wooden one. Set before it joins the tree.
var iron := false
## Which of the week's chest spots it stands on: how Game names its stream
## and remembers that it was opened.
var spot := 0

@onready var _sprite: AnimatedSprite2D = $Sprite


func _ready() -> void:
	_sprite.play(_kind() + ("_open" if Game.chest_opened(spot) else "_closed"))
	# Keen Eye looks for closed chests only.
	if Game.chest_opened(spot):
		remove_from_group(&"keen")


# Connected in the Node dock: the Reach's used.
func _on_reach_used() -> void:
	var found := Game.open_chest(spot, iron)
	if found.is_empty():
		return
	var item: ItemData = found["item"]
	remove_from_group(&"keen")
	($Glow as AnimatedSprite2D).hide()
	Toast.show_message("%s chest: %s x %d" % ["Iron" if iron else "Wooden", item.display_name, found["count"]])
	(($RareSound if iron else $Sound) as AudioStreamPlayer2D).play()
	_sprite.play(_kind() + "_opening")
	await _sprite.animation_finished
	_sprite.play(_kind() + "_open")


func _kind() -> String:
	return "iron" if iron else "wooden"
```

Replace `scripts/farm.gd` with this. `KEEN_RANGE`,
`_on_ability_started()`, `_on_ability_ended()` and `_show_keen()` are
new, `_ready()` connects the farmer's two new signals, and `_arrive()`
lights what is near in a map come into during Keen Eye:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The farm: the scene the game plays in. It holds the farmer and the menus,
## and shows one map at a time: the outside, or the inside of a building.
## Going through a door fades to black, swaps the map and fades back; so
## does a night's sleep, which ends in bed the next morning.

## Where the maps' scenes are: each is named after its map.
const MAP_PATH := "res://scenes/maps/%s.tscn"
## How long the screen takes to go black between maps, and to come back.
const FADE_TIME := 0.25
## How long the night takes to fall, and the morning to come.
const NIGHT_TIME := 1.0
## The first minute the bed lets the farmer sleep: 18:00.
const SLEEP_FROM := 18 * 60
## Seconds between the end of the week and the end screen, for the jingle.
const END_WAIT := 1.5
## How far Keen Eye sees from the farmer, in pixels: 8 tiles.
const KEEN_RANGE := 8 * 16.0

## The map on show.
var map: Map

## The fade between two maps, while it runs.
var _fade: Tween

@onready var _world: Node2D = $World
@onready var _farmer: Farmer = $World/Farmer
@onready var _hud: Hud = $HUD
@onready var _weather: Node2D = $Weather
@onready var _black: ColorRect = $Fade/Black
@onready var _door_sound: AudioStreamPlayer = $Fade/DoorSound
@onready var _sleep_sound: AudioStreamPlayer = $Fade/SleepSound
@onready var _morning_sound: AudioStreamPlayer = $Fade/MorningSound
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _end_screen: EndScreen = $EndScreen
@onready var _music: AudioStreamPlayer = $Music
@onready var _win_sound: AudioStreamPlayer = $WinSound
@onready var _lose_sound: AudioStreamPlayer = $LoseSound


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	# Game is an autoload, so its signals reach any scene: here, midnight.
	Game.day_ended.connect(_on_day_ended)
	Game.hour_changed.connect(_on_hour_changed)
	_farmer.tool_used.connect(_on_tool_used)
	_farmer.tool_changed.connect(_hud.show_tool)
	_hud.show_cooldowns(_farmer.cooldowns)
	_farmer.ability_started.connect(_on_ability_started)
	_farmer.ability_ended.connect(_on_ability_ended)
	_farmer.interacted.connect(_on_interacted)
	# The pause menu shows the seed as it was typed, to share the week.
	if Game.seed_text() != "":
		_pause_menu.footer = "Seed: %s" % Game.seed_text()
	Game.running = true
	_show_map(Game.map())
	# Continue puts the farmer back where they were; a new week starts them
	# outside, at the farmhouse door.
	if Game.has_spot():
		_farmer.place(Game.spot(), Game.facing())
	else:
		_farmer.place(map.door(&"farmhouse").exit_position(), "down")
	# A week loaded after the fair closed is already lost.
	if Game.fair_over():
		_lose.call_deferred()
	print("Random, Timers and Cooldowns ready: slot %d, day %d, %s, %s" % [
			Saves.slot, Game.day(), Game.clock_text(Game.minute()), Game.map()])


# Leaving the farm, for the title or a test: the clock stops.
func _exit_tree() -> void:
	Game.running = false


# Puts a map in the World, under the farmer, and keeps the camera inside it.
func _show_map(map_name: String) -> void:
	map = (load(MAP_PATH % map_name) as PackedScene).instantiate() as Map
	_world.add_child(map)
	# First in the World: the World sorts its children by y, the map's
	# buildings and trees with the farmer, and the map's own ground layers
	# are drawn below them all by their z index.
	_world.move_child(map, 0)
	# Connected at run time: the map didn't exist until now.
	map.door_entered.connect(_on_door_entered)
	map.used.connect(_on_used)
	_farmer.set_limits(map.size)
	Game.set_map(map_name)
	# Rain and snow fall outside only.
	_weather.set(&"outdoors", map_name == "outside")


# Fades to black over a time, frees the map on show, calls arrive (which
# shows the next one), and fades back in. The farmer stands still meanwhile.
func _change_map(time: float, arrive: Callable) -> void:
	_farmer.set_physics_process(false)
	var old_map := map
	_fade = create_tween()
	_fade.tween_property(_black, ^"color:a", 1.0, time)
	_fade.tween_callback(old_map.queue_free)
	# tween_await (new in 4.7) holds the tween until the old map has left
	# the tree, so the two maps are never in the World together.
	_fade.tween_await(old_map.tree_exited).set_timeout(1.0)
	_fade.tween_callback(arrive)
	_fade.tween_property(_black, ^"color:a", 0.0, time)
	_fade.tween_callback(_farmer.set_physics_process.bind(true))


func _on_door_entered(to_map: String, to_door: StringName) -> void:
	# One change at a time: a door touched during a fade is ignored.
	if _fade != null and _fade.is_running():
		return
	_door_sound.play()
	_change_map(FADE_TIME, _arrive.bind(to_map, to_door))


# The middle of a door's fade, with the screen black: the new map, and the
# farmer just out of its door, facing away from it.
func _arrive(to_map: String, to_door: StringName) -> void:
	_show_map(to_map)
	var door := map.door(to_door)
	_farmer.place(door.exit_position(), "up" if door.exit.y < 0 else "down")
	# A map come into during Keen Eye shows what is near too.
	if _farmer.is_active("keen_eye"):
		_show_keen(true)


func _on_ability_started(ability: String) -> void:
	_hud.show_ability(ability, true)
	if ability == "keen_eye":
		_show_keen(true)


func _on_ability_ended(ability: String) -> void:
	_hud.show_ability(ability, false)
	if ability == "keen_eye":
		_show_keen(false)


# Keen Eye: every forage and closed chest within KEEN_RANGE of the farmer
# glows, or, when it ends, none does. The forage and the chests are in the
# keen group, so this needs no path into the map.
func _show_keen(on: bool) -> void:
	for thing: Node2D in get_tree().get_nodes_in_group(&"keen"):
		var glow := thing.get_node("Glow") as AnimatedSprite2D
		glow.visible = on and thing.global_position.distance_to(_farmer.global_position) <= KEEN_RANGE
		if glow.visible:
			glow.play()


func _on_used(what: StringName) -> void:
	match what:
		&"Bed":
			if Game.minute() >= SLEEP_FROM:
				_sleep()
			else:
				Toast.show_message("Too early for bed: you can sleep from 18:00.")
		&"NoticeBoard":
			Toast.show_message("The fair, day 7, 09:00 to 18:00. Bring %s." % _list_text(Game.fair_list()))
		&"Judge":
			_on_stall()


# The judge's stall: on the fair's day, in its hours, a full basket wins.
func _on_stall() -> void:
	if not Game.fair_open():
		Toast.show_message("The judge comes on day 7, 09:00 to 18:00.")
		return
	var missing := {}
	var wanted := Game.fair_list()
	for item: String in wanted:
		if Game.count(item) < int(wanted[item]):
			missing[item] = int(wanted[item]) - Game.count(item)
	if not missing.is_empty():
		Toast.show_message("Still missing: %s." % _list_text(missing))
		return
	_farmer.set_physics_process(false)
	_end_run(_win_sound, "First prize!", "The judge loves your basket.")


# "Turnip x2, Wild leek x1 and Egg x1" from {"turnip": 2, "wild_leek": 1,
# "egg": 1}: each item by the name in its ItemData.
func _list_text(items: Dictionary) -> String:
	var parts: Array[String] = []
	for item: String in items:
		parts.append("%s x%d" % [ItemData.find(item).display_name, int(items[item])])
	if parts.size() == 1:
		return parts[0]
	return ", ".join(parts.slice(0, -1)) + " and " + parts[-1]


# 18:00 on the last day: the fair closes, and a week without a prize is lost.
func _on_hour_changed(_hour: int) -> void:
	if Game.fair_over():
		_lose()


func _lose() -> void:
	_farmer.set_physics_process(false)
	_end_run(_lose_sound, "The fair is over", "The judge has gone home. Next week, then.")


# Ends the week, won or lost: the clock stops, a jingle, a moment to take it
# in, then the end screen, which pauses everything and leads to the title.
func _end_run(jingle: AudioStreamPlayer, heading: String, message: String) -> void:
	# Only once, and no pausing from here on: a save now would keep a week
	# that is over.
	if _pause_menu.process_mode == Node.PROCESS_MODE_DISABLED:
		return
	_pause_menu.process_mode = Node.PROCESS_MODE_DISABLED
	Game.running = false
	_music.stop()
	jingle.play()
	await get_tree().create_timer(END_WAIT, false).timeout
	_end_screen.open(heading, message)


# A tool works on the map's field, if the map has one.
func _on_tool_used(tool: String, at: Vector2) -> void:
	var field := map.field()
	if field == null:
		return
	match Farmer.kind_of(tool):
		"hoe":
			field.till(at)
		"can":
			field.water(at)
		"seeds":
			if Game.count(tool) <= 0:
				Toast.show_message("No seeds of that kind left.")
			elif field.plant(at, Game.crop(tool.trim_prefix("seeds_"))):
				Game.add_item(tool, -1)


# Interact in front of a ready crop picks it.
func _on_interacted(at: Vector2) -> void:
	var field := map.field()
	if field != null and field.harvest(at):
		_farmer.pick_up()


# 24:00: the farmer falls asleep wherever they are. If a door's fade is
# running, the night waits for it.
func _on_day_ended() -> void:
	if _fade != null and _fade.is_running():
		await _fade.finished
	_sleep()


# The night: the clock stops, the screen goes slowly black, and the next day
# starts in the farmhouse, the farmer by their bed.
func _sleep() -> void:
	Game.running = false
	_sleep_sound.play()
	_change_map(NIGHT_TIME, _wake)


func _wake() -> void:
	Game.start_day()
	_show_map("farmhouse_inside")
	_farmer.place(map.spot(&"Bed"), "down")
	_morning_sound.play()
	Game.running = true


# Just before a save: where the farmer stands is where Continue will put them.
func _on_saving() -> void:
	Game.set_spot(_farmer.position, _farmer.facing)
```

**Why it works:** an ability is two `Cooldown`s: `lasting`, how long it
lasts, and its cooldown, how long until it can be used again. Both start
together; `lasting` runs out first and its `ready` signal is the ability
wearing off, and the cooldown's `ready` flashes the ring as the tools'
do. `is_active()` is only `lasting` not being ready, so Sprint is one
factor in the speed and nothing else. Keen Eye has no path into the map:
the forage and the chests put themselves in the `keen` group, and
`get_tree().get_nodes_in_group(&"keen")` finds them wherever they are.

**Screenshot:** ![The forage scene with Glow selected and boxed under Sprite: the Inspector's Animation reads keen_glow (boxed) at Position (0, -6) with Visible off, the 2D view shows only the Reach's circle, and the SpriteFrames panel below shows keen_glow's four yellow rings](../../docs/img/09/step-30.png)

![farmer.gd in the script editor at use_ability(): a cooldown not ready plays the buzz and returns; otherwise the cooldown and the lasting time start, the ability's sound plays and ability_started is emitted](../../docs/img/09/step-30-farmer.png)

**Checkpoint:** press **F5** and start a new week with the seed
`MEADOW`.

1. At the bottom right stand two slots, a boot and an eye, with Shift and
   F over them.
2. Walk into the wood and press **F**: the forage and chests within 8
   tiles glow with a yellow ring and a shimmer plays; the eye's slot
   lights and its ring starts on its 40 s. After 8 s the glows go out.
3. Press **Shift**: a whoosh, and the farmer runs at double speed for
   1.5 s. Press it again at once: a buzz, and nothing else.
4. Press **J** with the hoe, and again the moment the swing ends: the
   second press buzzes. A press during the swing is ignored, as before.

![MEADOW's first morning at 10:00: the farmer stands in a clearing by the river with a primrose and a wild leek near them, each ringed in yellow; at the bottom right Shift and F stand over the boot and the eye, and the eye's slot is lit gold](../../docs/img/09/step-30-game.png)

**If it goes wrong:** *Keen Eye plays its shimmer, but nothing glows.*
The group is missing: `get_nodes_in_group(&"keen")` returns only nodes in
that group, so if the forage scene's root isn't in `keen`, there is
nothing for `_show_keen()` to light. Check the **Node** dock's **Groups**
tab on the scene's root, not on its Sprite.

**Solution:** [solutions/step-30/](solutions/step-30/)

### Step 31: Keen Eye in blue and red

**Goal:** add a choice to Options, **Keen Eye: Glow** or **Blue and red**.
With Blue and red, Keen Eye turns the map blue in a ring that spreads out
from the farmer, and the things it found red, showing through the trees.

**Nodes and settings:**

1. **Two shader globals.** Open **Project > Project Settings**, the
   **Globals** tab, **Shader Globals**. Type `keen_centre` in **Name**,
   choose **vec2** in **Type** and press **Add**; then add `keen_radius`, a
   **float**. Every shader can read a global, and one call sets it for all
   of them.
2. **The shader.** In the FileSystem dock, right-click `res://` and choose
   **Create New > Folder...** `shaders`. Open `farm.tscn` and select
   **World**. In **CanvasItem > Material**, choose **New ShaderMaterial**
   and click it to open it. In its **Shader**, choose **New Shader...**:
   **Mode** Canvas Item, **Path** `res://shaders/keen.gdshader`, then
   **Create**. The Shader Editor opens at the bottom; type the code below
   into it.
3. **The ramps.** Once the code is in, the material shows **Shader
   Parameters > Ramps**: drag `assets/art/keen_ramps.png` onto it, 16
   colours of a blue ramp over 16 of a red one, dark to light.
4. **The choice.** Open `shell/options.tscn`, add a **Button** `KeenLook`
   to `Panel/Scroll/Menu` and drag it to just below `LargeText`. Set its
   **Text** to `Keen Eye: Glow` (the script writes the choice).

**Screenshot:** ![Project Settings on the Globals tab, Shader Globals: the rows keen_centre, a vec2 at (0, 0), and keen_radius, a float at 0, are boxed](../../docs/img/09/step-31.png)

![farm.tscn with World selected: the Inspector shows its Material, a ShaderMaterial, with Shader set to keen.gdshader and Shader Parameters > Ramps showing the ramp strip, both boxed](../../docs/img/09/step-31-world.png)

**Code:** `shaders/keen.gdshader`:

```glsl
// SPDX-License-Identifier: MIT
// Keen Eye in blue and red. Every sprite and tile layer of the map draws
// with this shader, through the World's material. Within keen_radius of the
// farmer, each pixel's brightness picks a colour from a ramp: the blue ramp
// for everything, the red one for the things Keen Eye found.
shader_type canvas_item;

// Where the farmer stands on the map, and how far the blue has spread from
// them. Global: the farm sets them once for every node that uses the shader.
global uniform vec2 keen_centre;
global uniform float keen_radius;
// The two ramps, dark to light: blue on the top row, red on the bottom.
uniform sampler2D ramps : filter_nearest, repeat_disable;
// Set on a found thing's sprite alone: an instance uniform belongs to the
// node, not to the material it shares.
instance uniform bool keen_found = false;

// The pixel's place on the map, worked out in vertex() and handed on.
varying vec2 map_position;

void vertex() {
	// MODEL_MATRIX takes the node's own coordinates to the map's.
	map_position = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	// COLOR is the texture's colour already, times the node's modulate.
	if (distance(map_position, keen_centre) < keen_radius) {
		float brightness = dot(COLOR.rgb, vec3(0.299, 0.587, 0.114));
		COLOR.rgb = texture(ramps, vec2(brightness, keen_found ? 0.75 : 0.25)).rgb;
	}
}
```

![keen.gdshader open in the Shader Editor at the bottom of the screen: its comment, shader_type canvas_item, the two global uniforms, the ramps sampler and the keen_found instance uniform](../../docs/img/09/step-31-shader.png)

`shell/settings.gd` gets `KeenLook` and `keen_look`, read and written with
the display options:

<details>
<summary>The whole of shell/settings.gd after this step</summary>

`shell/settings.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## The player's options: volumes, fullscreen, text size, the prompts, Keen
## Eye's look, and the keys and controller buttons bound to each action. They are saved in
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
	&"use_tool": "Use tool",
	&"interact": "Interact",
	&"next_tool": "Next tool",
	&"previous_tool": "Previous tool",
	&"sprint": "Sprint",
	&"keen_eye": "Keen Eye",
	&"pause": "Pause",
	&"show_odds": "Show the odds",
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
## How Keen Eye shows what it finds: a glow round each thing, or the map in
## blue with the things in red. This game's own option.
enum KeenLook { GLOW, BLUE_AND_RED }
var keen_look := KeenLook.GLOW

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
	keen_look = clampi(_read(config, "display", "keen_look", keen_look), 0, 1) as KeenLook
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
	config.set_value("display", "keen_look", keen_look)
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

Replace `shell/options.gd` with this. `KEEN_LOOKS`, `_keen_look` and
`_on_keen_look_pressed()` are new, and `_show_choices()` writes the
button's text:

```gdscript
# SPDX-License-Identifier: MIT
class_name OptionsScreen
extends Control
## The options screen, opened over the title or the pause menu. Each change
## applies at once, and closing the screen saves them all. Controls opens the
## list of bindings. Keen Eye, Button prompts and Menu confirm each step
## through their choices when pressed.

signal closed

## The Button prompts choices, in the order of Prompts.Brand.
const PROMPT_STYLES: Array[String] = ["Auto", "Xbox", "PlayStation", "Nintendo"]
## The Menu confirm choices, in the order of Settings.Confirm.
const CONFIRMS: Array[String] = ["Auto", "Bottom", "Right"]
## The Keen Eye choices, in the order of Settings.KeenLook.
const KEEN_LOOKS: Array[String] = ["Glow", "Blue and red"]

@onready var _menu: MenuButtons = $Panel/Scroll/Menu
@onready var _master: HSlider = $Panel/Scroll/Menu/Master
@onready var _music: HSlider = $Panel/Scroll/Menu/Music
@onready var _sfx: HSlider = $Panel/Scroll/Menu/Effects
@onready var _fullscreen: CheckButton = $Panel/Scroll/Menu/Fullscreen
@onready var _large_text: CheckButton = $Panel/Scroll/Menu/LargeText
@onready var _keen_look: Button = $Panel/Scroll/Menu/KeenLook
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
	_keen_look.pressed.connect(_on_keen_look_pressed)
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


func _on_keen_look_pressed() -> void:
	Settings.keen_look = ((Settings.keen_look + 1) % KEEN_LOOKS.size()) as Settings.KeenLook
	_show_choices()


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
	_keen_look.text = "Keen Eye: %s" % KEEN_LOOKS[Settings.keen_look]
	_prompt_style.text = "Button prompts: %s" % PROMPT_STYLES[Settings.prompt_style]
	var confirm := "Menu confirm: %s" % CONFIRMS[Settings.menu_confirm]
	if Settings.menu_confirm == Settings.Confirm.AUTO:
		confirm += " (right)" if Prompts.confirm_button() == JOY_BUTTON_B else " (bottom)"
	_menu_confirm.text = confirm
```

Replace `scripts/farm.gd` with this. `KEEN_SPREAD`, `KEEN_SPREAD_TIME`,
`FOUND_Z`, `keen_radius`, `_spread`, `_process()`, `_spread_blue()`,
`_use_world_material()` and `_on_node_added()` are new; `_ready()` hands
the World's material on, the ability handlers spread and draw back the
blue, and `_show_keen()` marks what it found:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The farm: the scene the game plays in. It holds the farmer and the menus,
## and shows one map at a time: the outside, or the inside of a building.
## Going through a door fades to black, swaps the map and fades back; so
## does a night's sleep, which ends in bed the next morning.

## Where the maps' scenes are: each is named after its map.
const MAP_PATH := "res://scenes/maps/%s.tscn"
## How long the screen takes to go black between maps, and to come back.
const FADE_TIME := 0.25
## How long the night takes to fall, and the morning to come.
const NIGHT_TIME := 1.0
## The first minute the bed lets the farmer sleep: 18:00.
const SLEEP_FROM := 18 * 60
## Seconds between the end of the week and the end screen, for the jingle.
const END_WAIT := 1.5
## How far Keen Eye sees from the farmer, in pixels: 8 tiles.
const KEEN_RANGE := 8 * 16.0
## How far Keen Eye's blue spreads, in pixels: past the screen's far corner
## from wherever the farmer stands on it.
const KEEN_SPREAD := 370.0
## How long the blue takes to spread out, and to draw back.
const KEEN_SPREAD_TIME := 0.5
## The z index of a thing Keen Eye found in blue and red: above the trees.
const FOUND_Z := 10

## The map on show.
var map: Map

## How far Keen Eye's blue has spread from the farmer: the shader's
## keen_radius, set for every node that uses it.
var keen_radius := 0.0:
	set(value):
		keen_radius = value
		RenderingServer.global_shader_parameter_set(&"keen_radius", value)

## The fade between two maps, while it runs.
var _fade: Tween
## The blue spreading out or drawing back, while it runs.
var _spread: Tween

@onready var _world: Node2D = $World
@onready var _farmer: Farmer = $World/Farmer
@onready var _hud: Hud = $HUD
@onready var _weather: Node2D = $Weather
@onready var _black: ColorRect = $Fade/Black
@onready var _door_sound: AudioStreamPlayer = $Fade/DoorSound
@onready var _sleep_sound: AudioStreamPlayer = $Fade/SleepSound
@onready var _morning_sound: AudioStreamPlayer = $Fade/MorningSound
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _end_screen: EndScreen = $EndScreen
@onready var _music: AudioStreamPlayer = $Music
@onready var _win_sound: AudioStreamPlayer = $WinSound
@onready var _lose_sound: AudioStreamPlayer = $LoseSound


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	# Game is an autoload, so its signals reach any scene: here, midnight.
	Game.day_ended.connect(_on_day_ended)
	Game.hour_changed.connect(_on_hour_changed)
	_farmer.tool_used.connect(_on_tool_used)
	_farmer.tool_changed.connect(_hud.show_tool)
	_hud.show_cooldowns(_farmer.cooldowns)
	_farmer.ability_started.connect(_on_ability_started)
	_farmer.ability_ended.connect(_on_ability_ended)
	# Everything drawn in the World draws with the World's material, the
	# Keen Eye shader: the farmer now, and each map's nodes as they come.
	_use_world_material(_farmer)
	get_tree().node_added.connect(_on_node_added)
	keen_radius = 0.0
	_farmer.interacted.connect(_on_interacted)
	# The pause menu shows the seed as it was typed, to share the week.
	if Game.seed_text() != "":
		_pause_menu.footer = "Seed: %s" % Game.seed_text()
	Game.running = true
	_show_map(Game.map())
	# Continue puts the farmer back where they were; a new week starts them
	# outside, at the farmhouse door.
	if Game.has_spot():
		_farmer.place(Game.spot(), Game.facing())
	else:
		_farmer.place(map.door(&"farmhouse").exit_position(), "down")
	# A week loaded after the fair closed is already lost.
	if Game.fair_over():
		_lose.call_deferred()
	print("Random, Timers and Cooldowns ready: slot %d, day %d, %s, %s" % [
			Saves.slot, Game.day(), Game.clock_text(Game.minute()), Game.map()])


# The shader's centre follows the farmer while the blue is out.
func _process(_delta: float) -> void:
	if keen_radius > 0.0:
		RenderingServer.global_shader_parameter_set(&"keen_centre", _farmer.global_position)


# Leaving the farm, for the title or a test: the clock stops.
func _exit_tree() -> void:
	Game.running = false


# Puts a map in the World, under the farmer, and keeps the camera inside it.
func _show_map(map_name: String) -> void:
	map = (load(MAP_PATH % map_name) as PackedScene).instantiate() as Map
	_world.add_child(map)
	# First in the World: the World sorts its children by y, the map's
	# buildings and trees with the farmer, and the map's own ground layers
	# are drawn below them all by their z index.
	_world.move_child(map, 0)
	# Connected at run time: the map didn't exist until now.
	map.door_entered.connect(_on_door_entered)
	map.used.connect(_on_used)
	_farmer.set_limits(map.size)
	Game.set_map(map_name)
	# Rain and snow fall outside only.
	_weather.set(&"outdoors", map_name == "outside")


# Fades to black over a time, frees the map on show, calls arrive (which
# shows the next one), and fades back in. The farmer stands still meanwhile.
func _change_map(time: float, arrive: Callable) -> void:
	_farmer.set_physics_process(false)
	var old_map := map
	_fade = create_tween()
	_fade.tween_property(_black, ^"color:a", 1.0, time)
	_fade.tween_callback(old_map.queue_free)
	# tween_await (new in 4.7) holds the tween until the old map has left
	# the tree, so the two maps are never in the World together.
	_fade.tween_await(old_map.tree_exited).set_timeout(1.0)
	_fade.tween_callback(arrive)
	_fade.tween_property(_black, ^"color:a", 0.0, time)
	_fade.tween_callback(_farmer.set_physics_process.bind(true))


func _on_door_entered(to_map: String, to_door: StringName) -> void:
	# One change at a time: a door touched during a fade is ignored.
	if _fade != null and _fade.is_running():
		return
	_door_sound.play()
	_change_map(FADE_TIME, _arrive.bind(to_map, to_door))


# The middle of a door's fade, with the screen black: the new map, and the
# farmer just out of its door, facing away from it.
func _arrive(to_map: String, to_door: StringName) -> void:
	_show_map(to_map)
	var door := map.door(to_door)
	_farmer.place(door.exit_position(), "up" if door.exit.y < 0 else "down")
	# A map come into during Keen Eye shows what is near too.
	if _farmer.is_active("keen_eye"):
		_show_keen(true)


func _on_ability_started(ability: String) -> void:
	_hud.show_ability(ability, true)
	if ability == "keen_eye":
		_show_keen(true)
		if Settings.keen_look == Settings.KeenLook.BLUE_AND_RED:
			RenderingServer.global_shader_parameter_set(&"keen_centre", _farmer.global_position)
			_spread_blue(KEEN_SPREAD)


func _on_ability_ended(ability: String) -> void:
	_hud.show_ability(ability, false)
	if ability != "keen_eye":
		return
	if keen_radius > 0.0:
		# The red things keep their mark until the blue has drawn back.
		_spread_blue(0.0).tween_callback(_show_keen.bind(false))
	else:
		_show_keen(false)


# Keen Eye: every forage and closed chest within KEEN_RANGE of the farmer is
# found, or, when it ends, none is. A found thing glows; in blue and red it
# is marked for the shader's red instead and drawn above the trees. The
# forage and the chests are in the keen group, so this needs no path into
# the map.
func _show_keen(on: bool) -> void:
	var blue := Settings.keen_look == Settings.KeenLook.BLUE_AND_RED
	for thing: Node2D in get_tree().get_nodes_in_group(&"keen"):
		var found := on and thing.global_position.distance_to(_farmer.global_position) <= KEEN_RANGE
		var glow := thing.get_node("Glow") as AnimatedSprite2D
		glow.visible = found and not blue
		if glow.visible:
			glow.play()
		thing.z_index = FOUND_Z if found and blue else 0
		(thing.get_node("Sprite") as CanvasItem).set_instance_shader_parameter(&"keen_found", found and blue)


# Spreads the blue out from the farmer to a radius, or draws it back to 0,
# over half a second. Returns the tween, to add a step after it.
func _spread_blue(radius: float) -> Tween:
	if _spread != null:
		_spread.kill()
	_spread = create_tween()
	_spread.tween_property(self, ^"keen_radius", radius, KEEN_SPREAD_TIME)
	return _spread


# A node and everything under it draw with their parent's material.
func _use_world_material(node: Node) -> void:
	if node is CanvasItem:
		(node as CanvasItem).use_parent_material = true
	for child in node.get_children():
		_use_world_material(child)


# Any node that enters the World, such as a map's, uses the World's
# material too.
func _on_node_added(node: Node) -> void:
	if node is CanvasItem and _world.is_ancestor_of(node):
		(node as CanvasItem).use_parent_material = true


func _on_used(what: StringName) -> void:
	match what:
		&"Bed":
			if Game.minute() >= SLEEP_FROM:
				_sleep()
			else:
				Toast.show_message("Too early for bed: you can sleep from 18:00.")
		&"NoticeBoard":
			Toast.show_message("The fair, day 7, 09:00 to 18:00. Bring %s." % _list_text(Game.fair_list()))
		&"Judge":
			_on_stall()


# The judge's stall: on the fair's day, in its hours, a full basket wins.
func _on_stall() -> void:
	if not Game.fair_open():
		Toast.show_message("The judge comes on day 7, 09:00 to 18:00.")
		return
	var missing := {}
	var wanted := Game.fair_list()
	for item: String in wanted:
		if Game.count(item) < int(wanted[item]):
			missing[item] = int(wanted[item]) - Game.count(item)
	if not missing.is_empty():
		Toast.show_message("Still missing: %s." % _list_text(missing))
		return
	_farmer.set_physics_process(false)
	_end_run(_win_sound, "First prize!", "The judge loves your basket.")


# "Turnip x2, Wild leek x1 and Egg x1" from {"turnip": 2, "wild_leek": 1,
# "egg": 1}: each item by the name in its ItemData.
func _list_text(items: Dictionary) -> String:
	var parts: Array[String] = []
	for item: String in items:
		parts.append("%s x%d" % [ItemData.find(item).display_name, int(items[item])])
	if parts.size() == 1:
		return parts[0]
	return ", ".join(parts.slice(0, -1)) + " and " + parts[-1]


# 18:00 on the last day: the fair closes, and a week without a prize is lost.
func _on_hour_changed(_hour: int) -> void:
	if Game.fair_over():
		_lose()


func _lose() -> void:
	_farmer.set_physics_process(false)
	_end_run(_lose_sound, "The fair is over", "The judge has gone home. Next week, then.")


# Ends the week, won or lost: the clock stops, a jingle, a moment to take it
# in, then the end screen, which pauses everything and leads to the title.
func _end_run(jingle: AudioStreamPlayer, heading: String, message: String) -> void:
	# Only once, and no pausing from here on: a save now would keep a week
	# that is over.
	if _pause_menu.process_mode == Node.PROCESS_MODE_DISABLED:
		return
	_pause_menu.process_mode = Node.PROCESS_MODE_DISABLED
	Game.running = false
	_music.stop()
	jingle.play()
	await get_tree().create_timer(END_WAIT, false).timeout
	_end_screen.open(heading, message)


# A tool works on the map's field, if the map has one.
func _on_tool_used(tool: String, at: Vector2) -> void:
	var field := map.field()
	if field == null:
		return
	match Farmer.kind_of(tool):
		"hoe":
			field.till(at)
		"can":
			field.water(at)
		"seeds":
			if Game.count(tool) <= 0:
				Toast.show_message("No seeds of that kind left.")
			elif field.plant(at, Game.crop(tool.trim_prefix("seeds_"))):
				Game.add_item(tool, -1)


# Interact in front of a ready crop picks it.
func _on_interacted(at: Vector2) -> void:
	var field := map.field()
	if field != null and field.harvest(at):
		_farmer.pick_up()


# 24:00: the farmer falls asleep wherever they are. If a door's fade is
# running, the night waits for it.
func _on_day_ended() -> void:
	if _fade != null and _fade.is_running():
		await _fade.finished
	_sleep()


# The night: the clock stops, the screen goes slowly black, and the next day
# starts in the farmhouse, the farmer by their bed.
func _sleep() -> void:
	Game.running = false
	_sleep_sound.play()
	_change_map(NIGHT_TIME, _wake)


func _wake() -> void:
	Game.start_day()
	_show_map("farmhouse_inside")
	_farmer.place(map.spot(&"Bed"), "down")
	_morning_sound.play()
	Game.running = true


# Just before a save: where the farmer stands is where Continue will put them.
func _on_saving() -> void:
	Game.set_spot(_farmer.position, _farmer.facing)
```

**Why it works:** the World has the material, and every sprite and tile
layer under it draws with it because its **Use Parent Material** is on:
`_ready()` turns it on for the farmer, and `get_tree().node_added` turns
it on for each node of a map as the map comes into the World, so a map
you walk into during Keen Eye turns blue too, and nothing outside the
World, such as the HUD, changes. In the shader, `MODEL_MATRIX` takes each
vertex from its node's own coordinates to the map's, so every pixel knows
where on the map it is and how far from `keen_centre`. Inside
`keen_radius` its brightness picks a colour along the ramp, so each
sprite keeps its own shading, only in blue. `keen_found` is an instance
uniform: set on one sprite, it doesn't change the material the others
share, so only the found things take the red ramp; their raised
`z_index` draws them over the trees. The farm tweens `keen_radius` from
0 to 370 px, past the screen's far corner, and back, and sets the global
once for every node. The blue and red ramps also differ in brightness,
so the two stay apart for players who see red and blue alike.

**Checkpoint:** press **F5**, open **Options** from the title and press
**Keen Eye** until it reads **Blue and red**; start a new week with the
seed `MEADOW` and walk into the wood.

1. Press **F**: the map turns blue in a ring that spreads out from the
   farmer for half a second, and the forage and chests within 8 tiles turn
   red, showing through the trees. The HUD keeps its colours.
2. After 8 s the blue draws back into the farmer and the red things turn
   back.
3. Once the eye's ring is full again (40 s), stand at the farmhouse door,
   press **F** and step in while the blue is out: the room is blue too.
4. Set **Keen Eye** back to **Glow** in Options: Keen Eye rings the
   things in yellow again, and nothing turns blue.

![A tenth of a second after F on MEADOW's first morning: a circle of blue round the farmer covers the clearing, the grass and trees beyond it still green, and the primrose and wild leek inside it red](../../docs/img/09/step-31-game-spread.png)

![Three quarters of a second after F: the whole map blue, each tree and the river shaded in blues, the primrose and wild leek red, and the HUD in its own colours](../../docs/img/09/step-31-game.png)

![The pause menu's Options with Keen Eye: Blue and red under Large text, the focus hand on it](../../docs/img/09/step-31-game-options.png)

**If it goes wrong:** *Blue and red changes nothing, and the Output
shows `Condition "!global_shader_uniforms.variables.has(p_name)" is
true.` and `Shader uses global parameter 'keen_radius', but it was removed
at some point.`* The shader globals are missing from Project Settings, or
one is spelt differently there: the shader then reads 0 for the radius,
and `global_shader_parameter_set()` has nothing to set. Add both on the
**Globals > Shader Globals** tab with the names the shader uses.

**Solution:** [solutions/step-31/](solutions/step-31/)

### Step 32: Game time or real time?

**Goal:** see why every wait in the game counts game time, add a
`fast_forward` button for test builds that runs the whole game 8 times
faster, let the end-of-week jingle wait in real time, and save the
abilities' cooldowns with the week.

**Game time or real time.** The computer has its own clock, and a
cooldown could have used it instead of counting `delta`:

<!-- snippet -->
```gdscript
# Not this game's: a cooldown on the computer's clock.
var _ready_at := 0

func start() -> void:
	_ready_at = Time.get_ticks_msec() + int(duration * 1000.0)

func is_ready() -> bool:
	return Time.get_ticks_msec() >= _ready_at
```

It works until the player pauses. Use Keen Eye, open the pause menu, and
read a page of a book: `Time.get_ticks_msec()` went on counting, so Keen
Eye is ready when you come back, and its 40 s wait cost nothing.
`Cooldown` counts the `delta` its owner is given, and a paused owner is
given none. Each clock in this game:

| | Stops with the pause | Runs faster with `Engine.time_scale` |
| --- | --- | --- |
| `delta` in `_process()` and `_physics_process()`: the clock, `Cooldown` | yes | yes |
| A Timer node: the hens' | yes | yes, unless **Ignore Time Scale** |
| `get_tree().create_timer(time, process_always, process_in_physics, ignore_time_scale)` | unless `process_always` | unless `ignore_time_scale` |
| `Time.get_ticks_msec()` | never | never |

**Nodes and settings:**

1. **The action.** In **Project Settings > Input Map** add
   `fast_forward`, last in the list, with **Tab** (Physical) and **Joypad
   Button 8** (the right stick pressed in). The right trigger would suit
   it too, but a trigger is an axis, and Options > Controls rebinds
   buttons only.
2. **In Options.** Add `&"fast_forward": "Fast-forward (test builds)"` at
   the end of `REMAPPABLE` in `shell/settings.gd`.

**Code:** in `scripts/game.gd`, add `set_cooldowns()` and
`cooldowns_left()` just above `clock_text()`:

<details>
<summary>The whole of scripts/game.gd after this step</summary>

`scripts/game.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the day and the time of
## day, the week's seed, what the farmer carries, and where they stand. An
## autoload, reached as Game.

## Emitted when the clock passes the hour: 7 at 07:00.
signal hour_changed(hour: int)
## Emitted when the clock reaches 24:00. It stands there until start_day().
signal day_ended
## Emitted when a new day starts at 06:00, with its number.
signal day_started(day: int)
## Emitted when what the farmer carries changes.
signal items_changed

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The minute of the day a day starts at: 06:00.
const DAY_START := 6 * 60
## What the farmer carries at the start of a week: seeds for the field.
const START_ITEMS := {"seeds_turnip": 6, "seeds_bean": 4, "seeds_pumpkin": 2}
## Game minutes that pass in one real second: an hour every 15 seconds.
const MINUTES_PER_SECOND := 4.0
## Midnight, the end of a day: the clock stops there until the next day.
const DAY_END := 24 * 60
## The days in a week. The fair is on the last.
const WEEK_DAYS := 7
## The hens in the yard.
const HENS := 3
## The fair: on the week's last day, from 09:00 until 18:00.
const FAIR_OPENS := 9 * 60
const FAIR_CLOSES := 18 * 60
## The longest seed the keyboard takes: letters, digits and spaces.
const SEED_LENGTH := 12
## The version of the outside's layout. Raise it whenever a change would
## deal one seed's places into other lots: a week saved before is then
## refused, not loaded onto a farm that has moved.
const LAYOUT_VERSION := 1
## The seasons, in the order the seed's roll counts them. A week without a
## seed is summer's: the season the TileSet was drawn in.
const SEASONS: Array[String] = ["spring", "summer", "autumn", "winter"]
const DEFAULT_SEASON := "summer"
## Each season's forage in the wood, and how many lie out each morning.
const FORAGE: Dictionary[String, LootTable] = {
	"spring": preload("res://data/loot/forage_spring.tres"),
	"summer": preload("res://data/loot/forage_summer.tres"),
	"autumn": preload("res://data/loot/forage_autumn.tres"),
	"winter": preload("res://data/loot/forage_winter.tres"),
}
const FORAGE_LEAST := 8
const FORAGE_MOST := 12
## What the neighbour may give: their own table.
const GIFTS: LootTable = preload("res://data/loot/gifts.tres")
## What the chests hold; how many spots the wood keeps for them, and how
## many chests stand out each morning, of which about one in four is iron.
const WOODEN_CHEST: LootTable = preload("res://data/loot/wooden_chest.tres")
const IRON_CHEST: LootTable = preload("res://data/loot/iron_chest.tres")
const CHEST_SPOTS := 8
const CHESTS_LEAST := 1
const CHESTS_MOST := 3
const IRON_CHANCE := 0.25
## Bad-luck protection: after this many mornings in a row without an iron
## chest, the next morning's first chest is iron.
const PITY_DAYS := 4
## Each season's weather. Its lines are ItemData too, kept in
## data/weather/, where the bag never looks.
const WEATHER: Dictionary[String, LootTable] = {
	"spring": preload("res://data/loot/weather_spring.tres"),
	"summer": preload("res://data/loot/weather_summer.tres"),
	"autumn": preload("res://data/loot/weather_autumn.tres"),
	"winter": preload("res://data/loot/weather_winter.tres"),
}
## A week without a seed (a test, or a scene run on its own) stays sunny.
const SUNNY: ItemData = preload("res://data/weather/sun.tres")
## The fair's list is drawn from two tables, each without repeats: two
## crops, and three of the season's things (its forage and the egg). Only
## what every week can supply is in them: no golden acorn, no chest finds.
const FAIR_CROPS: LootTable = preload("res://data/loot/fair_crops.tres")
const FAIR_CROPS_COUNT := 2
const FAIR_SEASON: Dictionary[String, LootTable] = {
	"spring": preload("res://data/loot/fair_spring.tres"),
	"summer": preload("res://data/loot/fair_summer.tres"),
	"autumn": preload("res://data/loot/fair_autumn.tres"),
	"winter": preload("res://data/loot/fair_winter.tres"),
}
const FAIR_SEASON_COUNT := 3
## The list of a week without a seed: what the judge wants, how many of each.
const FAIR_LIST := {"turnip": 2, "bean": 1, "egg": 1, "pumpkin": 1}

## True while a week is being played: the Farm sets it. On the title screen
## the clock stands still.
var running := false


func _ready() -> void:
	# Whoever gains an item says so on the bus; Game is the one that keeps
	# it. Events is an autoload too, so it exists by now, wherever it is in
	# the autoload list.
	Events.item_gained.connect(add_item)
	Saves.version = SAVE_VERSION
	# A new week: day 1 at 06:00, no seed yet, the first seeds in the bag,
	# outside by the farmhouse door ("spot" empty means the map's start).
	# "seed_text" is the seed as typed; "forage_taken" the numbers of the
	# forage picked up today; "gift_day" the day of the neighbour's last gift;
	# "chests_opened" the spots of the chests opened today.
	Saves.defaults = {"day": 1, "minute": DAY_START, "seed": 0, "seed_text": "",
			"layout_version": LAYOUT_VERSION, "items": START_ITEMS, "map": "outside", "spot": [], "facing": "down",
			"soil": {}, "eggs": {}, "forage_taken": [], "gift_day": 0, "chests_opened": []}


# The clock moves on by the real time since the last frame, whatever the
# frame rate. Game is an autoload, so pausing the tree stops it too.
func _process(delta: float) -> void:
	if running and minute() < DAY_END:
		set_minute(minute() + delta * MINUTES_PER_SECOND)


## The day of the week, 1 to 7.
func day() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("day", 1))


## The time of day in minutes since midnight: 390.0 is 06:30.
func minute() -> float:
	return float(Saves.state.get("minute", DAY_START))


## Sets the clock, and says so when that passes an hour or reaches midnight.
## The clock never goes past 24:00.
func set_minute(value: float) -> void:
	var before := minute()
	var after := minf(value, DAY_END)
	Saves.state["minute"] = after
	# Every hour passed is announced, even if one frame passes two.
	for hour in range(floori(before / 60.0) + 1, floori(after / 60.0) + 1):
		hour_changed.emit(hour)
	if before < DAY_END and after >= DAY_END:
		day_ended.emit()


## The next morning: the next day at 06:00. The crops grow overnight first;
## then the hens lay, and the wood has new forage, none of it taken yet.
func start_day() -> void:
	_grow_crops()
	Saves.state["day"] = day() + 1
	Saves.state["minute"] = float(DAY_START)
	_lay_eggs()
	if weather() == "rain":
		_rain_on_soil()
	Saves.state["forage_taken"] = []
	Saves.state["chests_opened"] = []
	day_started.emit(day())


# This morning's eggs. Yesterday's that weren't picked up are gone.
func _lay_eggs() -> void:
	Saves.state["eggs"] = eggs_on(day())


## The eggs laid on a day: each hen lays half the time, somewhere in the
## yard. The places are fractions of the yard, 0 to 1, so the yard's size
## is the hen house's business. The rolls come from the day's own "eggs"
## stream: nothing else moves them, so the fair can count on them.
func eggs_on(on_day: int) -> Dictionary:
	var rng := rng_for(on_day, "eggs")
	var laid := {}
	for hen in HENS:
		if rng.randf() < 0.5:
			laid[str(hen)] = [rng.randf(), rng.randf()]
	return laid


## The forage put out in the wood on a day: 8 to 12 rolls of the season's
## table, from the day's own "forage" stream, as {"item": ItemData,
## "count": 1}, in the order the wood lays them out. Only the seed and the
## day decide it, so the fair can count on it too.
func forage_on(on_day: int) -> Array[Dictionary]:
	var rng := rng_for(on_day, "forage")
	var table := FORAGE[season()]
	var found: Array[Dictionary] = []
	for index in rng.randi_range(FORAGE_LEAST, FORAGE_MOST):
		found.append(table.roll(rng))
	return found


## The numbers of this morning's forage that have been picked up. A loaded
## save holds them as floats, 2.0, so they're made whole numbers again.
func forage_taken() -> Array[int]:
	var taken: Array[int] = []
	for index: Variant in Saves.state.get("forage_taken", []):
		taken.append(int(index))
	return taken


## Records that a forage item, by its number this morning, was picked up.
func take_forage(index: int) -> void:
	var taken := forage_taken()
	taken.append(index)
	Saves.state["forage_taken"] = taken


## The neighbour's gift today, {"item": ItemData, "count": 2}: drawn from
## the day's own stream, so it is the same whatever hour you call.
func todays_gift() -> Dictionary:
	return GIFTS.roll(rng_for(day(), "gift"))


## True once today's gift has been given.
func gift_taken() -> bool:
	return int(Saves.state.get("gift_day", 0)) == day()


## Gives today's gift through the bus and returns it, or {} if it was given
## already. The save keeps the day of the last gift, so tomorrow there is
## another without anything to reset.
func take_gift() -> Dictionary:
	if gift_taken():
		return {}
	var gift := todays_gift()
	Saves.state["gift_day"] = day()
	Events.item_gained.emit((gift["item"] as ItemData).id, gift["count"])
	return gift


## A morning's chests: one to three of the week's chest spots, never one
## twice, as [{"number": 5, "iron": false}, ...]. Each day rolls its own
## from its "chests" stream; then bad-luck protection makes the first one
## iron after PITY_DAYS mornings without. Those mornings are counted by
## rolling the week again from day 1, from the seed alone, so the week
## still comes out the same every time.
func chests_on(on_day: int) -> Array[Dictionary]:
	return _walk_chests(on_day)["chests"]


## How many mornings in a row before this one had no iron chest.
func days_without_iron(on_day: int) -> int:
	return _walk_chests(on_day)["dry"]


# Rolls each morning's chests from day 1 to this one, counting the mornings
# in a row without iron and making the first chest iron after PITY_DAYS of
# them. Returns this morning's chests and the count before it.
func _walk_chests(on_day: int) -> Dictionary:
	var chests: Array[Dictionary] = []
	var dry := 0
	for each_day in range(1, on_day + 1):
		if each_day > 1:
			dry = 0 if _has_iron(chests) else dry + 1
		chests = _roll_chests(each_day)
		if dry >= PITY_DAYS and not _has_iron(chests):
			chests[0]["iron"] = true
	return {"chests": chests, "dry": dry}


# One morning's chests as the dice fall, from the day's "chests" stream: the
# spots' numbers shuffled and the first one to three taken, each iron about
# one time in four.
func _roll_chests(on_day: int) -> Array[Dictionary]:
	var rng := rng_for(on_day, "chests")
	var order: Array = range(CHEST_SPOTS)
	shuffle(order, rng)
	var chests: Array[Dictionary] = []
	for number: int in order.slice(0, rng.randi_range(CHESTS_LEAST, CHESTS_MOST)):
		chests.append({"number": number, "iron": rng.randf() < IRON_CHANCE})
	return chests


func _has_iron(chests: Array[Dictionary]) -> bool:
	return chests.any(func(chest: Dictionary) -> bool: return chest["iron"])


## True if today's chest on the week's chest spot with this number has
## been opened.
func chest_opened(number: int) -> bool:
	for opened: Variant in Saves.state.get("chests_opened", []):
		if int(opened) == number:
			return true
	return false


## What today's chest on the spot with this number holds, {"item":
## ItemData, "count": 3}, from its own stream: opening another chest first
## changes nothing.
func chest_contents(number: int, iron: bool) -> Dictionary:
	var table := IRON_CHEST if iron else WOODEN_CHEST
	return table.roll(rng_for(day(), "chest:%d" % number))


## Opens today's chest on the spot with this number: gives what it holds
## through the bus and returns it, or {} if it was opened already.
func open_chest(number: int, iron: bool) -> Dictionary:
	if chest_opened(number):
		return {}
	var found := chest_contents(number, iron)
	var opened: Array = (Saves.state.get("chests_opened", []) as Array).duplicate()
	opened.append(number)
	Saves.state["chests_opened"] = opened
	Events.item_gained.emit((found["item"] as ItemData).id, found["count"])
	return found


## This morning's eggs still in the yard: the hen's number to where it lies.
func eggs() -> Dictionary:
	return Saves.state.get("eggs", {})


## Takes the egg a hen laid out of the yard.
func take_egg(hen: String) -> void:
	var left := eggs().duplicate()
	left.erase(hen)
	Saves.state["eggs"] = left


## The weather on a day, by id: "sun", "cloud", "rain" or "snow"; today's
## when no day is given. Each day's comes from its own stream, so
## tomorrow's is already known: the forecast board reads it.
func weather(on_day := -1) -> String:
	return weather_kind(on_day).id


## The weather on a day as its ItemData, for the name and the icon.
func weather_kind(on_day := -1) -> ItemData:
	if seed_text() == "":
		return SUNNY
	var which := day() if on_day < 0 else on_day
	return WEATHER[season()].roll(rng_for(which, "weather"))["item"]


# Rain waters every tilled cell for the day, as the can would.
func _rain_on_soil() -> void:
	var soil := _soil().duplicate(true)
	for key: String in soil:
		(soil[key] as Dictionary)["wet"] = true
	Saves.state["soil"] = soil


# The night: a watered crop grows a stage; one left dry two nights running
# wilts; a ready crop waits. Then every tile dries out.
func _grow_crops() -> void:
	var soil := _soil().duplicate(true)
	for key: String in soil:
		var data: Dictionary = soil[key]
		var crop_id := String(data.get("crop", ""))
		if crop_id != "" and not data.get("wilted", false) and int(data["stage"]) < crop(crop_id).days():
			if data.get("wet", false):
				data["stage"] = int(data["stage"]) + 1
				data["dry"] = 0
			else:
				data["dry"] = int(data.get("dry", 0)) + 1
				if data["dry"] >= 2:
					data["wilted"] = true
		data["wet"] = false
	Saves.state["soil"] = soil


## The week's seed: the same seed, the same week.
func run_seed() -> int:
	return int(Saves.state.get("seed", 0))


## The seed as the player typed it, for the pause menu: "" until one is set.
func seed_text() -> String:
	return String(Saves.state.get("seed_text", ""))


## Sets the week's seed from what the player typed. Nothing at all picks a
## number at random, from the global generator: the one roll that should
## be different every time.
func set_seed_text(typed: String) -> void:
	var text := typed.strip_edges()
	if text == "":
		text = str(randi() % 1000000)
	Saves.state["seed_text"] = text
	Saves.state["seed"] = seed_from_text(text)


## A generator of its own for one use on one day: the seed, the day and the
## use's name hashed together, so each use draws from a stream of its own
## and drawing more for one never moves another. Day 0 is for what lasts
## the whole week, such as the layout: rng_for(0, "layout").
func rng_for(day_number: int, stream: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_from_text("%d:%d:%s" % [run_seed(), day_number, stream])
	return rng


## Shuffles an array in place with the generator given. Array.shuffle()
## takes none: it draws from the global generator, so a week would come out
## differently every run. This is Fisher-Yates: from the last item back to
## the second, each swaps with one at or before it, which makes every order
## as likely as any other.
func shuffle(items: Array, rng: RandomNumberGenerator) -> void:
	for i in range(items.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var held: Variant = items[i]
		items[i] = items[j]
		items[j] = held


## True if the week was saved with this layout of the outside: a save from
## before the version changed would put its places somewhere else.
func layout_matches() -> bool:
	return int(Saves.state.get("layout_version", 0)) == LAYOUT_VERSION


## The number a seed's text stands for. Digits alone are that number, so a
## seed read off the pause menu can be typed back in; anything else is
## hashed in capitals, so "Meadow" and "MEADOW" are the same seed.
func seed_from_text(text: String) -> int:
	if text.is_valid_int():
		return text.to_int()
	# FNV-1a, 32 bits: a hash of our own, so a word shared between players
	# gives the same number in every version of Godot. It stays below 2^32,
	# a number the JSON save keeps exactly.
	var number := 2166136261
	for byte in text.to_upper().to_utf8_buffer():
		number = ((number ^ byte) * 16777619) & 0xFFFFFFFF
	return number


## How many of an item the farmer carries: count("seeds_bean").
func count(item: String) -> int:
	return int((Saves.state.get("items", START_ITEMS) as Dictionary).get(item, 0))


## Gives the farmer some of an item, or takes some away with a negative
## amount. An item the farmer has none of left is dropped from the list.
## Every item the farmer has, in the order they first got it.
func carried() -> Array[String]:
	var ids: Array[String] = []
	ids.assign((Saves.state.get("items", START_ITEMS) as Dictionary).keys())
	return ids


func add_item(item: String, amount: int) -> void:
	var items: Dictionary = (Saves.state.get("items", START_ITEMS) as Dictionary).duplicate()
	var left := count(item) + amount
	if left > 0:
		items[item] = left
	else:
		items.erase(item)
	Saves.state["items"] = items
	items_changed.emit()


## The week's season, from the week's own "season" stream.
func season() -> String:
	if seed_text() == "":
		return DEFAULT_SEASON
	return SEASONS[rng_for(0, "season").randi_range(0, SEASONS.size() - 1)]


## The fair's list: item to how many. The week's "fair" stream draws two
## crops, then three of the season's things, each table without repeats.
## A week without a seed keeps the hand list.
func fair_list() -> Dictionary:
	if seed_text() == "":
		return FAIR_LIST
	var rng := rng_for(0, "fair")
	var wanted := {}
	# The season's things are drawn from what this week puts out, so the list
	# never asks for more than the week gives.
	for drawn: Dictionary in FAIR_CROPS.draw(rng, FAIR_CROPS_COUNT) + FAIR_SEASON[season()].draw(rng, FAIR_SEASON_COUNT, week_supply()):
		wanted[(drawn["item"] as ItemData).id] = drawn["count"]
	return wanted


## What the week puts out for the fair, item to how many: the eggs the hens
## lay and the forage on the paths, from day 1 to the fair's day. Crops
## aren't in it: they grow from the seeds the farmer starts with.
func week_supply() -> Dictionary:
	var supply := {"egg": 0}
	for each_day in range(1, WEEK_DAYS + 1):
		supply["egg"] = int(supply["egg"]) + eggs_on(each_day).size()
		for found: Dictionary in forage_on(each_day):
			var id := (found["item"] as ItemData).id
			supply[id] = int(supply.get(id, 0)) + int(found["count"])
	return supply


## True when the farmer carries everything on the fair's list.
func basket_full() -> bool:
	for item: String in fair_list():
		if count(item) < int(fair_list()[item]):
			return false
	return true


## True on the fair's day, from 09:00 until 18:00.
func fair_open() -> bool:
	return day() == WEEK_DAYS and minute() >= FAIR_OPENS and minute() < FAIR_CLOSES


## True once the fair has closed: 18:00 on the last day, or later.
func fair_over() -> bool:
	return day() > WEEK_DAYS or (day() == WEEK_DAYS and minute() >= FAIR_CLOSES)


## The map the farmer is on, by its scene's name: "outside".
func map() -> String:
	return str(Saves.state.get("map", "outside"))


## Records the map the farmer is on now.
func set_map(map_name: String) -> void:
	Saves.state["map"] = map_name


## True if the save says where the farmer stands; false for a new week,
## which starts at the map's start.
func has_spot() -> bool:
	return (Saves.state.get("spot", []) as Array).size() == 2


## Where the farmer stands on the map, in pixels.
func spot() -> Vector2:
	var at: Array = Saves.state.get("spot", [0, 0])
	return Vector2(float(at[0]), float(at[1]))


## The way the farmer faces: "down", "up", "right" or "left".
func facing() -> String:
	return str(Saves.state.get("facing", "down"))


## Records where the farmer stands and the way they face, so a save puts
## them back there.
func set_spot(at: Vector2, face: String) -> void:
	Saves.state["spot"] = [at.x, at.y]
	Saves.state["facing"] = face


## Keeps each ability's cooldown in the save as the seconds it has left, by
## ability.
func set_cooldowns(left: Dictionary) -> void:
	Saves.state["cooldowns"] = left


## The seconds each ability's cooldown had left at the last save, by
## ability: none before the first.
func cooldowns_left() -> Dictionary:
	return Saves.state.get("cooldowns", {})


## The time as a clock shows it: 390.0 is "06:30", 1440.0 "24:00".
func clock_text(minutes: float) -> String:
	var whole := floori(minutes + 0.001)
	return "%02d:%02d" % [floori(whole / 60.0), whole % 60]


## The field's tilled cells. The save keeps them as "x,y" keys, as JSON
## keys must be strings.
func tilled_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for key: String in _soil():
		var parts := key.split(",")
		cells.append(Vector2i(int(parts[0]), int(parts[1])))
	return cells


func is_tilled(cell: Vector2i) -> bool:
	return _soil().has(_key(cell))


## Records a field cell as tilled: dry, nothing planted.
func till(cell: Vector2i) -> void:
	_set_soil(cell, {"wet": false, "crop": "", "stage": 0, "dry": 0})


## The watered cells.
func wet_cells() -> Array[Vector2i]:
	return tilled_cells().filter(func(cell: Vector2i) -> bool: return is_wet(cell))


func is_wet(cell: Vector2i) -> bool:
	return bool(_soil_at(cell).get("wet", false))


## Waters a tilled cell.
func water(cell: Vector2i) -> void:
	var data := _soil_at(cell)
	data["wet"] = true
	_set_soil(cell, data)


## The crop planted in a cell, by id ("turnip"), or "" for none.
func crop_at(cell: Vector2i) -> String:
	return String(_soil_at(cell).get("crop", ""))


## How far the crop in a cell has grown: 0 for a seed.
func crop_stage(cell: Vector2i) -> int:
	return int(_soil_at(cell).get("stage", 0))


## True if the crop in a cell went dry too long.
func is_wilted(cell: Vector2i) -> bool:
	return bool(_soil_at(cell).get("wilted", false))


## True if the crop in a cell is ready to pick.
func is_ready(cell: Vector2i) -> bool:
	var crop_id := crop_at(cell)
	return crop_id != "" and not is_wilted(cell) and crop_stage(cell) >= crop(crop_id).days()


## Takes the crop out of a cell, picked or dug up: the soil stays tilled.
func clear_crop(cell: Vector2i) -> void:
	var data := _soil_at(cell)
	data["crop"] = ""
	data["stage"] = 0
	data["dry"] = 0
	data.erase("wilted")
	_set_soil(cell, data)


## Plants a crop, by id, in a tilled cell.
func plant(cell: Vector2i, crop_id: String) -> void:
	var data := _soil_at(cell)
	data["crop"] = crop_id
	data["stage"] = 0
	data["dry"] = 0
	_set_soil(cell, data)


## A crop's data, by id: data/crops/turnip.tres for "turnip".
func crop(crop_id: String) -> CropData:
	return load("res://data/crops/%s.tres" % crop_id) as CropData


func _soil() -> Dictionary:
	return Saves.state.get("soil", {})


# One cell's soil, a copy to change and give back to _set_soil.
func _soil_at(cell: Vector2i) -> Dictionary:
	return (_soil().get(_key(cell), {}) as Dictionary).duplicate()


# Saves.state's dictionaries are never changed in place: a copy is changed
# and put back, so a dictionary from the save (or from defaults) stays as
# it was until this line.
func _set_soil(cell: Vector2i, data: Dictionary) -> void:
	var soil := _soil().duplicate(true)
	soil[_key(cell)] = data
	Saves.state["soil"] = soil


func _key(cell: Vector2i) -> String:
	return "%d,%d" % [cell.x, cell.y]
```

</details>

<details>
<summary>The whole of shell/settings.gd after this step</summary>

`shell/settings.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## The player's options: volumes, fullscreen, text size, the prompts, Keen
## Eye's look, and the keys and controller buttons bound to each action. They are saved in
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
	&"use_tool": "Use tool",
	&"interact": "Interact",
	&"next_tool": "Next tool",
	&"previous_tool": "Previous tool",
	&"sprint": "Sprint",
	&"keen_eye": "Keen Eye",
	&"pause": "Pause",
	&"show_odds": "Show the odds",
	&"fast_forward": "Fast-forward (test builds)",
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
## How Keen Eye shows what it finds: a glow round each thing, or the map in
## blue with the things in red. This game's own option.
enum KeenLook { GLOW, BLUE_AND_RED }
var keen_look := KeenLook.GLOW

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
	keen_look = clampi(_read(config, "display", "keen_look", keen_look), 0, 1) as KeenLook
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
	config.set_value("display", "keen_look", keen_look)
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

Replace `scripts/farm.gd` with this. `FAST_FORWARD` and `_notification()`
are new; `_process()` sets `Engine.time_scale`, `_exit_tree()` puts it
back, `_end_run()` waits in real time, `_ready()` restores the abilities'
cooldowns and `_on_saving()` keeps them:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The farm: the scene the game plays in. It holds the farmer and the menus,
## and shows one map at a time: the outside, or the inside of a building.
## Going through a door fades to black, swaps the map and fades back; so
## does a night's sleep, which ends in bed the next morning.

## Where the maps' scenes are: each is named after its map.
const MAP_PATH := "res://scenes/maps/%s.tscn"
## How long the screen takes to go black between maps, and to come back.
const FADE_TIME := 0.25
## How long the night takes to fall, and the morning to come.
const NIGHT_TIME := 1.0
## The first minute the bed lets the farmer sleep: 18:00.
const SLEEP_FROM := 18 * 60
## Seconds between the end of the week and the end screen, for the jingle.
const END_WAIT := 1.5
## How many times faster the game runs while fast_forward is held, in a
## test build.
const FAST_FORWARD := 8.0
## How far Keen Eye sees from the farmer, in pixels: 8 tiles.
const KEEN_RANGE := 8 * 16.0
## How far Keen Eye's blue spreads, in pixels: past the screen's far corner
## from wherever the farmer stands on it.
const KEEN_SPREAD := 370.0
## How long the blue takes to spread out, and to draw back.
const KEEN_SPREAD_TIME := 0.5
## The z index of a thing Keen Eye found in blue and red: above the trees.
const FOUND_Z := 10

## The map on show.
var map: Map

## How far Keen Eye's blue has spread from the farmer: the shader's
## keen_radius, set for every node that uses it.
var keen_radius := 0.0:
	set(value):
		keen_radius = value
		RenderingServer.global_shader_parameter_set(&"keen_radius", value)

## The fade between two maps, while it runs.
var _fade: Tween
## The blue spreading out or drawing back, while it runs.
var _spread: Tween

@onready var _world: Node2D = $World
@onready var _farmer: Farmer = $World/Farmer
@onready var _hud: Hud = $HUD
@onready var _weather: Node2D = $Weather
@onready var _black: ColorRect = $Fade/Black
@onready var _door_sound: AudioStreamPlayer = $Fade/DoorSound
@onready var _sleep_sound: AudioStreamPlayer = $Fade/SleepSound
@onready var _morning_sound: AudioStreamPlayer = $Fade/MorningSound
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _end_screen: EndScreen = $EndScreen
@onready var _music: AudioStreamPlayer = $Music
@onready var _win_sound: AudioStreamPlayer = $WinSound
@onready var _lose_sound: AudioStreamPlayer = $LoseSound


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	# Game is an autoload, so its signals reach any scene: here, midnight.
	Game.day_ended.connect(_on_day_ended)
	Game.hour_changed.connect(_on_hour_changed)
	_farmer.tool_used.connect(_on_tool_used)
	_farmer.tool_changed.connect(_hud.show_tool)
	_hud.show_cooldowns(_farmer.cooldowns)
	# Continue: each ability's cooldown goes on from where the save left it.
	var left := Game.cooldowns_left()
	for ability: String in Farmer.ABILITIES:
		_farmer.cooldowns[ability].time_left = float(left.get(ability, 0.0))
	_farmer.ability_started.connect(_on_ability_started)
	_farmer.ability_ended.connect(_on_ability_ended)
	# Everything drawn in the World draws with the World's material, the
	# Keen Eye shader: the farmer now, and each map's nodes as they come.
	_use_world_material(_farmer)
	get_tree().node_added.connect(_on_node_added)
	keen_radius = 0.0
	_farmer.interacted.connect(_on_interacted)
	# The pause menu shows the seed as it was typed, to share the week.
	if Game.seed_text() != "":
		_pause_menu.footer = "Seed: %s" % Game.seed_text()
	Game.running = true
	_show_map(Game.map())
	# Continue puts the farmer back where they were; a new week starts them
	# outside, at the farmhouse door.
	if Game.has_spot():
		_farmer.place(Game.spot(), Game.facing())
	else:
		_farmer.place(map.door(&"farmhouse").exit_position(), "down")
	# A week loaded after the fair closed is already lost.
	if Game.fair_over():
		_lose.call_deferred()
	print("Random, Timers and Cooldowns ready: slot %d, day %d, %s, %s" % [
			Saves.slot, Game.day(), Game.clock_text(Game.minute()), Game.map()])


# The shader's centre follows the farmer while the blue is out. In a test
# build, holding fast_forward runs the whole game 8 times faster.
func _process(_delta: float) -> void:
	if keen_radius > 0.0:
		RenderingServer.global_shader_parameter_set(&"keen_centre", _farmer.global_position)
	if OS.is_debug_build():
		Engine.time_scale = FAST_FORWARD if Input.is_action_pressed(&"fast_forward") else 1.0


# The pause brings the speed back to normal: the pause menu's sliding
# buttons and the toasts are tweens, and would run 8 times faster too.
func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED:
		Engine.time_scale = 1.0


# Leaving the farm, for the title or a test: the clock stops, and the
# speed is normal again.
func _exit_tree() -> void:
	Game.running = false
	Engine.time_scale = 1.0


# Puts a map in the World, under the farmer, and keeps the camera inside it.
func _show_map(map_name: String) -> void:
	map = (load(MAP_PATH % map_name) as PackedScene).instantiate() as Map
	_world.add_child(map)
	# First in the World: the World sorts its children by y, the map's
	# buildings and trees with the farmer, and the map's own ground layers
	# are drawn below them all by their z index.
	_world.move_child(map, 0)
	# Connected at run time: the map didn't exist until now.
	map.door_entered.connect(_on_door_entered)
	map.used.connect(_on_used)
	_farmer.set_limits(map.size)
	Game.set_map(map_name)
	# Rain and snow fall outside only.
	_weather.set(&"outdoors", map_name == "outside")


# Fades to black over a time, frees the map on show, calls arrive (which
# shows the next one), and fades back in. The farmer stands still meanwhile.
func _change_map(time: float, arrive: Callable) -> void:
	_farmer.set_physics_process(false)
	var old_map := map
	_fade = create_tween()
	_fade.tween_property(_black, ^"color:a", 1.0, time)
	_fade.tween_callback(old_map.queue_free)
	# tween_await (new in 4.7) holds the tween until the old map has left
	# the tree, so the two maps are never in the World together.
	_fade.tween_await(old_map.tree_exited).set_timeout(1.0)
	_fade.tween_callback(arrive)
	_fade.tween_property(_black, ^"color:a", 0.0, time)
	_fade.tween_callback(_farmer.set_physics_process.bind(true))


func _on_door_entered(to_map: String, to_door: StringName) -> void:
	# One change at a time: a door touched during a fade is ignored.
	if _fade != null and _fade.is_running():
		return
	_door_sound.play()
	_change_map(FADE_TIME, _arrive.bind(to_map, to_door))


# The middle of a door's fade, with the screen black: the new map, and the
# farmer just out of its door, facing away from it.
func _arrive(to_map: String, to_door: StringName) -> void:
	_show_map(to_map)
	var door := map.door(to_door)
	_farmer.place(door.exit_position(), "up" if door.exit.y < 0 else "down")
	# A map come into during Keen Eye shows what is near too.
	if _farmer.is_active("keen_eye"):
		_show_keen(true)


func _on_ability_started(ability: String) -> void:
	_hud.show_ability(ability, true)
	if ability == "keen_eye":
		_show_keen(true)
		if Settings.keen_look == Settings.KeenLook.BLUE_AND_RED:
			RenderingServer.global_shader_parameter_set(&"keen_centre", _farmer.global_position)
			_spread_blue(KEEN_SPREAD)


func _on_ability_ended(ability: String) -> void:
	_hud.show_ability(ability, false)
	if ability != "keen_eye":
		return
	if keen_radius > 0.0:
		# The red things keep their mark until the blue has drawn back.
		_spread_blue(0.0).tween_callback(_show_keen.bind(false))
	else:
		_show_keen(false)


# Keen Eye: every forage and closed chest within KEEN_RANGE of the farmer is
# found, or, when it ends, none is. A found thing glows; in blue and red it
# is marked for the shader's red instead and drawn above the trees. The
# forage and the chests are in the keen group, so this needs no path into
# the map.
func _show_keen(on: bool) -> void:
	var blue := Settings.keen_look == Settings.KeenLook.BLUE_AND_RED
	for thing: Node2D in get_tree().get_nodes_in_group(&"keen"):
		var found := on and thing.global_position.distance_to(_farmer.global_position) <= KEEN_RANGE
		var glow := thing.get_node("Glow") as AnimatedSprite2D
		glow.visible = found and not blue
		if glow.visible:
			glow.play()
		thing.z_index = FOUND_Z if found and blue else 0
		(thing.get_node("Sprite") as CanvasItem).set_instance_shader_parameter(&"keen_found", found and blue)


# Spreads the blue out from the farmer to a radius, or draws it back to 0,
# over half a second. Returns the tween, to add a step after it.
func _spread_blue(radius: float) -> Tween:
	if _spread != null:
		_spread.kill()
	_spread = create_tween()
	_spread.tween_property(self, ^"keen_radius", radius, KEEN_SPREAD_TIME)
	return _spread


# A node and everything under it draw with their parent's material.
func _use_world_material(node: Node) -> void:
	if node is CanvasItem:
		(node as CanvasItem).use_parent_material = true
	for child in node.get_children():
		_use_world_material(child)


# Any node that enters the World, such as a map's, uses the World's
# material too.
func _on_node_added(node: Node) -> void:
	if node is CanvasItem and _world.is_ancestor_of(node):
		(node as CanvasItem).use_parent_material = true


func _on_used(what: StringName) -> void:
	match what:
		&"Bed":
			if Game.minute() >= SLEEP_FROM:
				_sleep()
			else:
				Toast.show_message("Too early for bed: you can sleep from 18:00.")
		&"NoticeBoard":
			Toast.show_message("The fair, day 7, 09:00 to 18:00. Bring %s." % _list_text(Game.fair_list()))
		&"Judge":
			_on_stall()


# The judge's stall: on the fair's day, in its hours, a full basket wins.
func _on_stall() -> void:
	if not Game.fair_open():
		Toast.show_message("The judge comes on day 7, 09:00 to 18:00.")
		return
	var missing := {}
	var wanted := Game.fair_list()
	for item: String in wanted:
		if Game.count(item) < int(wanted[item]):
			missing[item] = int(wanted[item]) - Game.count(item)
	if not missing.is_empty():
		Toast.show_message("Still missing: %s." % _list_text(missing))
		return
	_farmer.set_physics_process(false)
	_end_run(_win_sound, "First prize!", "The judge loves your basket.")


# "Turnip x2, Wild leek x1 and Egg x1" from {"turnip": 2, "wild_leek": 1,
# "egg": 1}: each item by the name in its ItemData.
func _list_text(items: Dictionary) -> String:
	var parts: Array[String] = []
	for item: String in items:
		parts.append("%s x%d" % [ItemData.find(item).display_name, int(items[item])])
	if parts.size() == 1:
		return parts[0]
	return ", ".join(parts.slice(0, -1)) + " and " + parts[-1]


# 18:00 on the last day: the fair closes, and a week without a prize is lost.
func _on_hour_changed(_hour: int) -> void:
	if Game.fair_over():
		_lose()


func _lose() -> void:
	_farmer.set_physics_process(false)
	_end_run(_lose_sound, "The fair is over", "The judge has gone home. Next week, then.")


# Ends the week, won or lost: the clock stops, a jingle, a moment to take it
# in, then the end screen, which pauses everything and leads to the title.
func _end_run(jingle: AudioStreamPlayer, heading: String, message: String) -> void:
	# Only once, and no pausing from here on: a save now would keep a week
	# that is over.
	if _pause_menu.process_mode == Node.PROCESS_MODE_DISABLED:
		return
	_pause_menu.process_mode = Node.PROCESS_MODE_DISABLED
	Game.running = false
	_music.stop()
	jingle.play()
	# The jingle plays at its own speed, whatever Engine.time_scale is: so
	# does this wait (ignore_time_scale, the timer's fourth argument).
	await get_tree().create_timer(END_WAIT, false, false, true).timeout
	_end_screen.open(heading, message)


# A tool works on the map's field, if the map has one.
func _on_tool_used(tool: String, at: Vector2) -> void:
	var field := map.field()
	if field == null:
		return
	match Farmer.kind_of(tool):
		"hoe":
			field.till(at)
		"can":
			field.water(at)
		"seeds":
			if Game.count(tool) <= 0:
				Toast.show_message("No seeds of that kind left.")
			elif field.plant(at, Game.crop(tool.trim_prefix("seeds_"))):
				Game.add_item(tool, -1)


# Interact in front of a ready crop picks it.
func _on_interacted(at: Vector2) -> void:
	var field := map.field()
	if field != null and field.harvest(at):
		_farmer.pick_up()


# 24:00: the farmer falls asleep wherever they are. If a door's fade is
# running, the night waits for it.
func _on_day_ended() -> void:
	if _fade != null and _fade.is_running():
		await _fade.finished
	_sleep()


# The night: the clock stops, the screen goes slowly black, and the next day
# starts in the farmhouse, the farmer by their bed.
func _sleep() -> void:
	Game.running = false
	_sleep_sound.play()
	_change_map(NIGHT_TIME, _wake)


func _wake() -> void:
	Game.start_day()
	_show_map("farmhouse_inside")
	_farmer.place(map.spot(&"Bed"), "down")
	_morning_sound.play()
	Game.running = true


# Just before a save: where the farmer stands is where Continue will put
# them, and the abilities' cooldowns go on from what they have left.
func _on_saving() -> void:
	Game.set_spot(_farmer.position, _farmer.facing)
	var left := {}
	for ability: String in Farmer.ABILITIES:
		left[ability] = _farmer.cooldowns[ability].time_left
	Game.set_cooldowns(left)
```

**Why it works:** `Engine.time_scale` multiplies every `delta` the engine
hands out, so the clock, the cooldowns and the hens all run 8 times
faster at once, with nothing of their own to change.
`OS.is_debug_build()` is true when the game runs from the editor or from
an export made with debug on, so a player's build never fast-forwards. The
pause menu's buttons slide in with tweens and the toasts fade with them,
which would be 8 times faster too, so the farm puts the speed back when it
is paused (`NOTIFICATION_PAUSED`) and when it leaves the tree. The jingle at the end of the week plays at its
own speed whatever the scale, so the wait after it ignores the time
scale; `process_always` stays `false`, so the pause still stops it. A
cooldown's `time_left` is a number, so saving it is one line, and the
farm sets it back as it starts.

**Screenshot:** ![The Input Map with fast_forward boxed at the bottom of the list: Tab (Physical) and Joypad Button 8](../../docs/img/09/step-32.png)

![farm.gd in the script editor at _process(): fast_forward held in a debug build sets Engine.time_scale to 8, and _notification() puts it back to 1 when the farm is paused](../../docs/img/09/step-32-farm.png)

**Checkpoint:** press **F5** and start a new week.

1. Hold **Tab**: the clock races, the hens hurry about, and the eye's
   ring fills 8 times faster after Keen Eye. Let go: everything is back
   to normal.
2. Press **F**, then **Esc**, and wait 40 s in the pause menu: when you
   resume, the eye's ring has not moved.
3. Press **F** again once it is ready, then **Esc** > **Save** and
   **Return to Title**, and **Continue**: the eye's ring goes on from
   where it was.

![A week continued at 10:00 with 25 s of Keen Eye's 40 s cooldown left: the eye's slot at the bottom right has its ring under half full](../../docs/img/09/step-32-game.png)

**If it goes wrong:** *With Tab held as you pause, the menu's buttons
whip into place and the "Saved" toast is gone in a blink.*
`Engine.time_scale` is still 8: the farm, which sets it, is paused now
and can't set it back in `_process()`. Its `_notification()` must set it
to 1 on `NOTIFICATION_PAUSED`.

**Solution:** [solutions/step-32/](solutions/step-32/)

## Part 5: console-style saving

The week saves when the player asks, from the pause menu. On a console a
game also saves by itself, at moments it chooses, and says so on screen
while it does, so that nobody switches off halfway through a save. Part 5
adds that: an autosave every morning with a "do not turn off" icon, a
save when the window is closed, and achievements, which belong to the
player rather than to a save slot.

### Step 33: Autosave, and "do not turn off"

**Goal:** make the game save by itself each morning after the night, with
a spinning icon and "Saving... Do not turn off" in the corner that is on
screen before the file is written and stays up for two seconds at least;
Pause > Save shows it too.

**Nodes and settings:** a new scene, **Scene > New Scene**, saved as
`shell/saving_icon.tscn`:

| Node | Type | Properties |
| --- | --- | --- |
| SavingIcon | CanvasLayer (root) | **Layer** 30 (over the pause menu's 10 and the toasts' 20); **Process > Mode** Always |
| Panel | PanelContainer | **Theme** `assets/ui/ui_kit.tres`; **Layout > Anchors Preset** Bottom Left; **Offsets** left 4, top -63, right 97, bottom -32 (just above the tool bar); **Grow Direction > Vertical** Begin; **Mouse > Filter** Ignore |
| Row | HBoxContainer, child of Panel | **Theme Overrides > Constants > Separation** 4; **Mouse > Filter** Ignore |
| Spinner | Control, child of Row | **Custom Minimum Size** (16, 16); **Container Sizing > Vertical** Shrink Center; **Mouse > Filter** Ignore |
| Spin | AnimatedSprite2D, child of Spinner | **Sprite Frames** `assets/ui/autosave.tres`; **Animation** spin; **Position** (8, 8); in the **SpriteFrames** panel at the bottom, with spin selected, press **Autoplay on Load** |
| Message | Label, child of Row | **Text** `Saving...`, a new line, `Do not turn off` |

An AnimatedSprite2D is a Node2D, which a container can neither size nor
place, so the 16 by 16 Spinner holds its place in the row and the sprite
sits at its middle. Autoplay is not in the Inspector: it is the button in
the SpriteFrames panel.

![saving_icon.tscn in the 2D editor: the panel with the leaf icon and "Saving... Do not turn off", Spin selected and boxed in the Scene dock, and the SpriteFrames panel's Autoplay on Load button boxed](../../docs/img/09/step-33.png)

**Code:** replace `shell/saves.gd` with this. `autosaved`, `SAVING_ICON`,
`SAVING_SHOWN`, `_icon`, `_autosaves`, `_ready()` and `autosave()` are
new:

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
## Emitted when autosave() is done, the slot written and the icon gone, with
## OK or the error that stopped the save.
signal autosaved(error: Error)

const SLOTS := 3
## The spinning icon and "Saving... Do not turn off" that autosave() shows.
const SAVING_ICON := preload("res://shell/saving_icon.tscn")
## The least time the icon stays up, in seconds, so it can be read.
const SAVING_SHOWN := 2.0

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

# The saving icon, a child of this autoload, so it shows over every scene.
var _icon: CanvasLayer
# How many autosaves are running: the icon stays up until the last one ends.
var _autosaves := 0


func _ready() -> void:
	_icon = SAVING_ICON.instantiate()
	_icon.hide()
	add_child(_icon)


## Starts a new run, with a name, that will save to a slot.
func new_run(to_slot: int, run_name := "") -> void:
	slot = to_slot
	slot_name = run_name
	state = defaults.duplicate(true)


func slot_path(n: int) -> String:
	return "%s/slot_%d.json" % [save_dir, n]


## Saves the run as save_run() does, with the saving icon up: on screen before
## the file is written, and for SAVING_SHOWN seconds at least. The game plays
## on meanwhile. Emits autosaved at the end, and returns OK or the error.
func autosave() -> Error:
	_autosaves += 1
	_icon.show()
	# Two frames, so the icon is drawn before the save starts: a button press
	# or a physics step comes before its frame is processed, so one wait
	# could still end before that frame is drawn.
	await get_tree().process_frame
	await get_tree().process_frame
	var error := save_run()
	# Process Always, so it counts down in the pause menu too; real seconds,
	# so fast_forward doesn't shorten it.
	await get_tree().create_timer(SAVING_SHOWN, true, false, true).timeout
	_autosaves -= 1
	if _autosaves == 0:
		_icon.hide()
	autosaved.emit(error)
	return error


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

![saves.gd in the script editor at autosave(): the icon shown, two process_frame waits, save_run(), then a two-second timer that runs while paused and ignores the time scale](../../docs/img/09/step-33-saves.png)

Replace `shell/pause_menu.gd` with this. Save now calls `Saves.autosave`
straight from its `pressed` signal, and the heading changes when
`autosaved` comes:

```gdscript
# SPDX-License-Identifier: MIT
class_name PauseMenu
extends CanvasLayer
## The pause menu: Resume, Options, Save and Return to Title. Put one in the
## game's scene. Its Process Mode is Always, so it keeps working while the
## rest of the game is paused. Save writes the run to its slot through Saves,
## with the saving icon up.

const TITLE_SCENE := "res://shell/title.tscn"

## A line at the foot of the menu for the game to fill in, such as the
## week's seed; empty shows nothing.
var footer := ""

@onready var _menu: MenuButtons = $Dim/Panel/Menu
@onready var _heading: Label = $Dim/Panel/Menu/Heading
@onready var _footer: Label = $Dim/Panel/Menu/Footer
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
	_save.pressed.connect(Saves.autosave)
	Saves.autosaved.connect(_on_autosaved)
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
	_footer.text = footer
	_footer.visible = footer != ""
	show()
	get_tree().paused = true
	_menu.focus_first()


## Hides the menu and lets the game run again.
func close() -> void:
	hide()
	get_tree().paused = false


# Says in the heading whether the save worked, once the icon is gone.
func _on_autosaved(error: Error) -> void:
	_heading.text = "Saved" if error == OK else "Save failed"


func _on_return_to_title_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(TITLE_SCENE)
```

In `scripts/farm.gd`, end `_wake()` with the autosave:

<!-- snippet -->
```gdscript
func _wake() -> void:
	Game.start_day()
	_show_map("farmhouse_inside")
	_farmer.place(map.spot(&"Bed"), "down")
	_morning_sound.play()
	Game.running = true
	# Each morning saves by itself, with the icon up; the day goes on.
	Saves.autosave()
```

<details>
<summary>The whole of scripts/farm.gd after this step</summary>

`scripts/farm.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The farm: the scene the game plays in. It holds the farmer and the menus,
## and shows one map at a time: the outside, or the inside of a building.
## Going through a door fades to black, swaps the map and fades back; so
## does a night's sleep, which ends in bed the next morning.

## Where the maps' scenes are: each is named after its map.
const MAP_PATH := "res://scenes/maps/%s.tscn"
## How long the screen takes to go black between maps, and to come back.
const FADE_TIME := 0.25
## How long the night takes to fall, and the morning to come.
const NIGHT_TIME := 1.0
## The first minute the bed lets the farmer sleep: 18:00.
const SLEEP_FROM := 18 * 60
## Seconds between the end of the week and the end screen, for the jingle.
const END_WAIT := 1.5
## How many times faster the game runs while fast_forward is held, in a
## test build.
const FAST_FORWARD := 8.0
## How far Keen Eye sees from the farmer, in pixels: 8 tiles.
const KEEN_RANGE := 8 * 16.0
## How far Keen Eye's blue spreads, in pixels: past the screen's far corner
## from wherever the farmer stands on it.
const KEEN_SPREAD := 370.0
## How long the blue takes to spread out, and to draw back.
const KEEN_SPREAD_TIME := 0.5
## The z index of a thing Keen Eye found in blue and red: above the trees.
const FOUND_Z := 10

## The map on show.
var map: Map

## How far Keen Eye's blue has spread from the farmer: the shader's
## keen_radius, set for every node that uses it.
var keen_radius := 0.0:
	set(value):
		keen_radius = value
		RenderingServer.global_shader_parameter_set(&"keen_radius", value)

## The fade between two maps, while it runs.
var _fade: Tween
## The blue spreading out or drawing back, while it runs.
var _spread: Tween

@onready var _world: Node2D = $World
@onready var _farmer: Farmer = $World/Farmer
@onready var _hud: Hud = $HUD
@onready var _weather: Node2D = $Weather
@onready var _black: ColorRect = $Fade/Black
@onready var _door_sound: AudioStreamPlayer = $Fade/DoorSound
@onready var _sleep_sound: AudioStreamPlayer = $Fade/SleepSound
@onready var _morning_sound: AudioStreamPlayer = $Fade/MorningSound
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _end_screen: EndScreen = $EndScreen
@onready var _music: AudioStreamPlayer = $Music
@onready var _win_sound: AudioStreamPlayer = $WinSound
@onready var _lose_sound: AudioStreamPlayer = $LoseSound


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	# Game is an autoload, so its signals reach any scene: here, midnight.
	Game.day_ended.connect(_on_day_ended)
	Game.hour_changed.connect(_on_hour_changed)
	_farmer.tool_used.connect(_on_tool_used)
	_farmer.tool_changed.connect(_hud.show_tool)
	_hud.show_cooldowns(_farmer.cooldowns)
	# Continue: each ability's cooldown goes on from where the save left it.
	var left := Game.cooldowns_left()
	for ability: String in Farmer.ABILITIES:
		_farmer.cooldowns[ability].time_left = float(left.get(ability, 0.0))
	_farmer.ability_started.connect(_on_ability_started)
	_farmer.ability_ended.connect(_on_ability_ended)
	# Everything drawn in the World draws with the World's material, the
	# Keen Eye shader: the farmer now, and each map's nodes as they come.
	_use_world_material(_farmer)
	get_tree().node_added.connect(_on_node_added)
	keen_radius = 0.0
	_farmer.interacted.connect(_on_interacted)
	# The pause menu shows the seed as it was typed, to share the week.
	if Game.seed_text() != "":
		_pause_menu.footer = "Seed: %s" % Game.seed_text()
	Game.running = true
	_show_map(Game.map())
	# Continue puts the farmer back where they were; a new week starts them
	# outside, at the farmhouse door.
	if Game.has_spot():
		_farmer.place(Game.spot(), Game.facing())
	else:
		_farmer.place(map.door(&"farmhouse").exit_position(), "down")
	# A week loaded after the fair closed is already lost.
	if Game.fair_over():
		_lose.call_deferred()
	print("Random, Timers and Cooldowns ready: slot %d, day %d, %s, %s" % [
			Saves.slot, Game.day(), Game.clock_text(Game.minute()), Game.map()])


# The shader's centre follows the farmer while the blue is out. In a test
# build, holding fast_forward runs the whole game 8 times faster.
func _process(_delta: float) -> void:
	if keen_radius > 0.0:
		RenderingServer.global_shader_parameter_set(&"keen_centre", _farmer.global_position)
	if OS.is_debug_build():
		Engine.time_scale = FAST_FORWARD if Input.is_action_pressed(&"fast_forward") else 1.0


# The pause brings the speed back to normal: the pause menu's sliding
# buttons and the toasts are tweens, and would run 8 times faster too.
func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED:
		Engine.time_scale = 1.0


# Leaving the farm, for the title or a test: the clock stops, and the
# speed is normal again.
func _exit_tree() -> void:
	Game.running = false
	Engine.time_scale = 1.0


# Puts a map in the World, under the farmer, and keeps the camera inside it.
func _show_map(map_name: String) -> void:
	map = (load(MAP_PATH % map_name) as PackedScene).instantiate() as Map
	_world.add_child(map)
	# First in the World: the World sorts its children by y, the map's
	# buildings and trees with the farmer, and the map's own ground layers
	# are drawn below them all by their z index.
	_world.move_child(map, 0)
	# Connected at run time: the map didn't exist until now.
	map.door_entered.connect(_on_door_entered)
	map.used.connect(_on_used)
	_farmer.set_limits(map.size)
	Game.set_map(map_name)
	# Rain and snow fall outside only.
	_weather.set(&"outdoors", map_name == "outside")


# Fades to black over a time, frees the map on show, calls arrive (which
# shows the next one), and fades back in. The farmer stands still meanwhile.
func _change_map(time: float, arrive: Callable) -> void:
	_farmer.set_physics_process(false)
	var old_map := map
	_fade = create_tween()
	_fade.tween_property(_black, ^"color:a", 1.0, time)
	_fade.tween_callback(old_map.queue_free)
	# tween_await (new in 4.7) holds the tween until the old map has left
	# the tree, so the two maps are never in the World together.
	_fade.tween_await(old_map.tree_exited).set_timeout(1.0)
	_fade.tween_callback(arrive)
	_fade.tween_property(_black, ^"color:a", 0.0, time)
	_fade.tween_callback(_farmer.set_physics_process.bind(true))


func _on_door_entered(to_map: String, to_door: StringName) -> void:
	# One change at a time: a door touched during a fade is ignored.
	if _fade != null and _fade.is_running():
		return
	_door_sound.play()
	_change_map(FADE_TIME, _arrive.bind(to_map, to_door))


# The middle of a door's fade, with the screen black: the new map, and the
# farmer just out of its door, facing away from it.
func _arrive(to_map: String, to_door: StringName) -> void:
	_show_map(to_map)
	var door := map.door(to_door)
	_farmer.place(door.exit_position(), "up" if door.exit.y < 0 else "down")
	# A map come into during Keen Eye shows what is near too.
	if _farmer.is_active("keen_eye"):
		_show_keen(true)


func _on_ability_started(ability: String) -> void:
	_hud.show_ability(ability, true)
	if ability == "keen_eye":
		_show_keen(true)
		if Settings.keen_look == Settings.KeenLook.BLUE_AND_RED:
			RenderingServer.global_shader_parameter_set(&"keen_centre", _farmer.global_position)
			_spread_blue(KEEN_SPREAD)


func _on_ability_ended(ability: String) -> void:
	_hud.show_ability(ability, false)
	if ability != "keen_eye":
		return
	if keen_radius > 0.0:
		# The red things keep their mark until the blue has drawn back.
		_spread_blue(0.0).tween_callback(_show_keen.bind(false))
	else:
		_show_keen(false)


# Keen Eye: every forage and closed chest within KEEN_RANGE of the farmer is
# found, or, when it ends, none is. A found thing glows; in blue and red it
# is marked for the shader's red instead and drawn above the trees. The
# forage and the chests are in the keen group, so this needs no path into
# the map.
func _show_keen(on: bool) -> void:
	var blue := Settings.keen_look == Settings.KeenLook.BLUE_AND_RED
	for thing: Node2D in get_tree().get_nodes_in_group(&"keen"):
		var found := on and thing.global_position.distance_to(_farmer.global_position) <= KEEN_RANGE
		var glow := thing.get_node("Glow") as AnimatedSprite2D
		glow.visible = found and not blue
		if glow.visible:
			glow.play()
		thing.z_index = FOUND_Z if found and blue else 0
		(thing.get_node("Sprite") as CanvasItem).set_instance_shader_parameter(&"keen_found", found and blue)


# Spreads the blue out from the farmer to a radius, or draws it back to 0,
# over half a second. Returns the tween, to add a step after it.
func _spread_blue(radius: float) -> Tween:
	if _spread != null:
		_spread.kill()
	_spread = create_tween()
	_spread.tween_property(self, ^"keen_radius", radius, KEEN_SPREAD_TIME)
	return _spread


# A node and everything under it draw with their parent's material.
func _use_world_material(node: Node) -> void:
	if node is CanvasItem:
		(node as CanvasItem).use_parent_material = true
	for child in node.get_children():
		_use_world_material(child)


# Any node that enters the World, such as a map's, uses the World's
# material too.
func _on_node_added(node: Node) -> void:
	if node is CanvasItem and _world.is_ancestor_of(node):
		(node as CanvasItem).use_parent_material = true


func _on_used(what: StringName) -> void:
	match what:
		&"Bed":
			if Game.minute() >= SLEEP_FROM:
				_sleep()
			else:
				Toast.show_message("Too early for bed: you can sleep from 18:00.")
		&"NoticeBoard":
			Toast.show_message("The fair, day 7, 09:00 to 18:00. Bring %s." % _list_text(Game.fair_list()))
		&"Judge":
			_on_stall()


# The judge's stall: on the fair's day, in its hours, a full basket wins.
func _on_stall() -> void:
	if not Game.fair_open():
		Toast.show_message("The judge comes on day 7, 09:00 to 18:00.")
		return
	var missing := {}
	var wanted := Game.fair_list()
	for item: String in wanted:
		if Game.count(item) < int(wanted[item]):
			missing[item] = int(wanted[item]) - Game.count(item)
	if not missing.is_empty():
		Toast.show_message("Still missing: %s." % _list_text(missing))
		return
	_farmer.set_physics_process(false)
	_end_run(_win_sound, "First prize!", "The judge loves your basket.")


# "Turnip x2, Wild leek x1 and Egg x1" from {"turnip": 2, "wild_leek": 1,
# "egg": 1}: each item by the name in its ItemData.
func _list_text(items: Dictionary) -> String:
	var parts: Array[String] = []
	for item: String in items:
		parts.append("%s x%d" % [ItemData.find(item).display_name, int(items[item])])
	if parts.size() == 1:
		return parts[0]
	return ", ".join(parts.slice(0, -1)) + " and " + parts[-1]


# 18:00 on the last day: the fair closes, and a week without a prize is lost.
func _on_hour_changed(_hour: int) -> void:
	if Game.fair_over():
		_lose()


func _lose() -> void:
	_farmer.set_physics_process(false)
	_end_run(_lose_sound, "The fair is over", "The judge has gone home. Next week, then.")


# Ends the week, won or lost: the clock stops, a jingle, a moment to take it
# in, then the end screen, which pauses everything and leads to the title.
func _end_run(jingle: AudioStreamPlayer, heading: String, message: String) -> void:
	# Only once, and no pausing from here on: a save now would keep a week
	# that is over.
	if _pause_menu.process_mode == Node.PROCESS_MODE_DISABLED:
		return
	_pause_menu.process_mode = Node.PROCESS_MODE_DISABLED
	Game.running = false
	_music.stop()
	jingle.play()
	# The jingle plays at its own speed, whatever Engine.time_scale is: so
	# does this wait (ignore_time_scale, the timer's fourth argument).
	await get_tree().create_timer(END_WAIT, false, false, true).timeout
	_end_screen.open(heading, message)


# A tool works on the map's field, if the map has one.
func _on_tool_used(tool: String, at: Vector2) -> void:
	var field := map.field()
	if field == null:
		return
	match Farmer.kind_of(tool):
		"hoe":
			field.till(at)
		"can":
			field.water(at)
		"seeds":
			if Game.count(tool) <= 0:
				Toast.show_message("No seeds of that kind left.")
			elif field.plant(at, Game.crop(tool.trim_prefix("seeds_"))):
				Game.add_item(tool, -1)


# Interact in front of a ready crop picks it.
func _on_interacted(at: Vector2) -> void:
	var field := map.field()
	if field != null and field.harvest(at):
		_farmer.pick_up()


# 24:00: the farmer falls asleep wherever they are. If a door's fade is
# running, the night waits for it.
func _on_day_ended() -> void:
	if _fade != null and _fade.is_running():
		await _fade.finished
	_sleep()


# The night: the clock stops, the screen goes slowly black, and the next day
# starts in the farmhouse, the farmer by their bed.
func _sleep() -> void:
	Game.running = false
	_sleep_sound.play()
	_change_map(NIGHT_TIME, _wake)


func _wake() -> void:
	Game.start_day()
	_show_map("farmhouse_inside")
	_farmer.place(map.spot(&"Bed"), "down")
	_morning_sound.play()
	Game.running = true
	# Each morning saves by itself, with the icon up; the day goes on.
	Saves.autosave()


# Just before a save: where the farmer stands is where Continue will put
# them, and the abilities' cooldowns go on from what they have left.
func _on_saving() -> void:
	Game.set_spot(_farmer.position, _farmer.facing)
	var left := {}
	for ability: String in Farmer.ABILITIES:
		left[ability] = _farmer.cooldowns[ability].time_left
	Game.set_cooldowns(left)
```

</details>

**Why it works:** Godot draws a frame after it has processed it, so an
icon shown just before a save would only be drawn once the save is over:
on a slow disk the game would stop with nothing on screen to say why.
`autosave()` shows the icon and waits two frames first. A button press
and a physics step both come before their frame is processed, so the
first wait can end in that same frame, before it is drawn; the second
ends after it. The farm doesn't `await` the autosave, so the morning goes
on while the icon is up, and the timer at the end, which runs while paused
and in real seconds, keeps the words up long enough to read.

**Checkpoint:** press **F5** and start a new week.

1. Hold **Tab** for about 25 seconds, until the clock passes 18:00, then
   go into the farmhouse and use the bed. As the morning comes back, the leaf spins in the bottom
   left with "Saving... Do not turn off" for two seconds.
2. Press **Esc** and choose **Save**: the icon shows over the pause menu
   and spins while the game stays paused, and the heading says **Saved**
   once it is gone.
3. Choose **Return to Title** and **Continue**: the week goes on from the
   save.

![Day 2 at 06:04 in the farmhouse, the farmer by the bed, and "Saving... Do not turn off" with the leaf icon in the bottom left above the tool bar](../../docs/img/09/step-33-game.png)

![The pause menu with Save focused and the saving icon over the bottom left: the heading still says Paused](../../docs/img/09/step-33-game-pause.png)

**If it goes wrong:** *After Pause > Save the icon shows but doesn't
spin.* The SavingIcon's **Process > Mode** is still Inherit. Saves,
the autoload it hangs from, stops with the pause, and so does the
AnimatedSprite2D. Set the root's mode to **Always**.

**Solution:** [solutions/step-33/](solutions/step-33/)

### Step 34: Save on quit

**Goal:** make closing the window (its X, or Alt+F4) while a week is being
played save first, with the icon, and then quit; Return to Title saves
too, while the title's Quit, with nothing to save, still quits at once.

**Nodes and settings:** none. The pause menu does it: every game scene has
one, so while a pause menu is in the tree a run is being played. The farm
already disables it once the week is over (step 17), and a week that is
over has nothing to save.

**Code:** replace `shell/pause_menu.gd` with this. `_closing`,
`_enter_tree()`, `_exit_tree()`, `_notification()`, `_close_window()` and
`_save_first()` are new, and `_on_return_to_title_pressed()` saves first:

```gdscript
# SPDX-License-Identifier: MIT
class_name PauseMenu
extends CanvasLayer
## The pause menu: Resume, Options, Save and Return to Title. Put one in the
## game's scene. Its Process Mode is Always, so it keeps working while the
## rest of the game is paused. Save writes the run to its slot through Saves,
## with the saving icon up. While the menu is in the tree a run is being
## played, so Return to Title and closing the window save first.

const TITLE_SCENE := "res://shell/title.tscn"

## A line at the foot of the menu for the game to fill in, such as the
## week's seed; empty shows nothing.
var footer := ""

# True once the window is closing, so a second click on its X waits for the
# first save.
var _closing := false

@onready var _menu: MenuButtons = $Dim/Panel/Menu
@onready var _heading: Label = $Dim/Panel/Menu/Heading
@onready var _footer: Label = $Dim/Panel/Menu/Footer
@onready var _resume: Button = $Dim/Panel/Menu/Resume
@onready var _options_button: Button = $Dim/Panel/Menu/Options
@onready var _save: Button = $Dim/Panel/Menu/Save
@onready var _return_to_title: Button = $Dim/Panel/Menu/ReturnToTitle
@onready var _options: OptionsScreen = $Options


# While a run is played, the window's X (or Alt+F4) doesn't quit by itself:
# it sends NOTIFICATION_WM_CLOSE_REQUEST, and the menu saves before quitting.
func _enter_tree() -> void:
	get_tree().set_auto_accept_quit(false)


func _exit_tree() -> void:
	get_tree().set_auto_accept_quit(true)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and not _closing:
		_closing = true
		_close_window()


func _ready() -> void:
	hide()
	_resume.pressed.connect(close)
	_options_button.pressed.connect(_options.open)
	_options.closed.connect(_menu.focus_last)
	_save.pressed.connect(Saves.autosave)
	Saves.autosaved.connect(_on_autosaved)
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
	_footer.text = footer
	_footer.visible = footer != ""
	show()
	get_tree().paused = true
	_menu.focus_first()


## Hides the menu and lets the game run again.
func close() -> void:
	hide()
	get_tree().paused = false


# Says in the heading whether the save worked, once the icon is gone.
func _on_autosaved(error: Error) -> void:
	_heading.text = "Saved" if error == OK else "Save failed"


func _on_return_to_title_pressed() -> void:
	await _save_first()
	get_tree().paused = false
	get_tree().change_scene_to_file(TITLE_SCENE)


# Saves, then quits. A run that is over has its menu disabled (the farm
# does that at the end of the week): it has nothing to save, and quits at
# once.
func _close_window() -> void:
	if can_process():
		await _save_first()
	get_tree().quit()


# Hides the menu and saves, with the icon up and the game paused, so
# nothing changes while the save is made.
func _save_first() -> void:
	hide()
	get_tree().paused = true
	await Saves.autosave()
```

**Why it works:** by default Godot quits as soon as the window is asked to
close, in the same frame, and an autosave waits two frames before it
writes, so it never would. `set_auto_accept_quit(false)` makes the close
only a request: every node is sent `NOTIFICATION_WM_CLOSE_REQUEST`, and
the game quits when it calls `get_tree().quit()` itself. The menu turns it
off when it enters the tree and back on when it leaves, so the title
closes at once again. `can_process()` is false for a disabled node, which
is how the menu knows the week is over. `_closing` keeps a second click on
the X from starting a second save.

![pause_menu.gd in the script editor at _enter_tree(): set_auto_accept_quit(false), _exit_tree() setting it back to true, and _notification() calling _close_window() on NOTIFICATION_WM_CLOSE_REQUEST](../../docs/img/09/step-34.png)

**Checkpoint:** press **F5** and start a new week.

1. Walk away from the door, then close the game's window with its **X**:
   the icon shows for two seconds, then the window closes. Press **F5**
   and choose **Continue**: the farmer is where you left them.
2. Press **Esc** and choose **Return to Title**: the menu goes, the farm
   holds still under the icon for two seconds, then the title shows.
3. On the title, choose **Quit**: the window closes at once.

![The farm held still after Return to Title, the pause menu gone and "Saving... Do not turn off" in the bottom left](../../docs/img/09/step-34-game.png)

**If it goes wrong:** *Closing the window quits at once, and Continue
starts from the last save, not from where you were.* Godot still accepts
the close by itself: the save starts, but the game is gone before it
writes. `_enter_tree()` must call `get_tree().set_auto_accept_quit(false)`.

**Solution:** [solutions/step-34/](solutions/step-34/)

### Step 35: Local achievements

**Goal:** add ten achievements as Resources, kept by an `Achievements`
autoload that counts what the game reports on the bus and unlocks each
one once, with a toast showing its badge and a fanfare; they belong to the
player, in `user://achievements.cfg`, whatever happens to the save slots.

**How they work.** The game doesn't unlock achievements itself. It only
reports counts on the bus, `Events.stat_added.emit(&"crops_harvested",
1)`, and each achievement names the count it follows and the goal it
needs. First Harvest and Green Thumb both follow `crops_harvested`, with
goals 1 and 20. The counts and the unlocks go in their own file, not in a
save slot: a new week in any slot leaves them alone.

**Nodes and settings:**

1. **The data class.** Make `shell/achievement_data.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name AchievementData
extends Resource
## One achievement: its name and words, its badge, and the count it follows.
## It unlocks once that count reaches its goal. Each is a .tres in
## data/achievements/, listed in Achievements.LIST.

## The name it is kept under in achievements.cfg: the file's, first_harvest.
@export var id: StringName
@export var title := ""
## What to do, as the achievements screen says it.
@export_multiline var description := ""
## The 24 by 24 badge.
@export var icon: Texture2D
## The count it follows, which the game adds to on the bus, such as
## crops_harvested.
@export var stat: StringName
## How high the count must get.
@export var goal := 1
## Shown as "???" until it unlocks.
@export var hidden := false
```

2. **The ten achievements.** In the FileSystem dock make the folder
   `data/achievements`, right-click it and choose **Create New >
   Resource...**, pick **AchievementData**, and save it as
   `first_harvest.tres`. Fill it in from the table. For **Icon** choose
   **New AtlasTexture**, click it open, set **Atlas** to
   `assets/ui/achievements.png` and **Region** to the table's x and y,
   with **w** and **h** 24. Then make the other nine the same way (or
   duplicate the first with **Duplicate...** and change it).

   | File and Id | Title | Description | Stat | Goal | Hidden | Region x, y |
   | --- | --- | --- | --- | --- | --- | --- |
   | first_harvest | First Harvest | Pick your first crop. | crops_harvested | 1 | | 0, 0 |
   | green_thumb | Green Thumb | Pick 20 crops. | crops_harvested | 20 | | 24, 0 |
   | early_bird | Early Bird | Be outside before 06:30. | early_starts | 1 | | 48, 0 |
   | night_owl | Night Owl | Still be up at midnight. | midnights | 1 | On | 72, 0 |
   | treasure_hunter | Treasure Hunter | Open 10 chests. | chests_opened | 10 | | 96, 0 |
   | lucky_find | Lucky Find | Open an iron chest. | iron_chests_opened | 1 | On | 120, 0 |
   | good_neighbour | Good Neighbour | Take three gifts from the neighbour. | gifts_received | 3 | | 0, 24 |
   | egg_collector | Egg Collector | Gather 20 eggs. | eggs_gathered | 20 | | 24, 24 |
   | rainy_day | Rainy Day | Work the field in the rain. | rain_work | 1 | | 48, 24 |
   | blue_ribbon | Blue Ribbon | Win first prize at the fair. | fairs_won | 1 | | 72, 24 |

3. **A badge in the toast.** Open `shell/toast.tscn`. Give `Row/Panel` a
   child **HBoxContainer** named `Line` (**Theme Overrides > Constants >
   Separation** 4, **Mouse > Filter** Ignore) and drag `Message` into
   it. Add a **TextureRect** named `Icon` to `Line`, above `Message`:
   **Visible** off, **Container Sizing > Vertical** Shrink Center,
   **Mouse > Filter** Ignore.
4. **The autoload.** In **Project Settings > Globals > Autoload**, click
   **Select Script/Scene**, pick `shell/achievements.gd` and click
   **Open**: it joins the end of the list as `Achievements`.

![green_thumb.tres in the Inspector: Id green_thumb, Title Green Thumb, Description "Pick 20 crops.", the badge as Icon, and Stat crops_harvested and Goal 20 boxed](../../docs/img/09/step-35.png)

![Project Settings > Globals > Autoload with Achievements, res://shell/achievements.gd, boxed at the end of the list](../../docs/img/09/step-35-autoload.png)

**Code:** make `shell/achievements.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## The player's achievements: the game's list, the counts they follow, and
## which are unlocked. The game adds to a count on the bus, such as
## Events.stat_added.emit(&"crops_harvested", 1); every achievement that
## follows that count and reaches its goal unlocks, once, with a toast. An
## autoload, reached as Achievements.
##
## They belong to the player, not to a save slot: they are kept in
## user://achievements.cfg, so New Game in any slot, or a slot saved over,
## leaves them as they are.

## Emitted once, when an achievement unlocks.
signal unlocked(achievement: AchievementData)

## The game's achievements, in the order the achievements screen lists
## them.
const LIST: Array[AchievementData] = [
	preload("res://data/achievements/first_harvest.tres"),
	preload("res://data/achievements/green_thumb.tres"),
	preload("res://data/achievements/early_bird.tres"),
	preload("res://data/achievements/night_owl.tres"),
	preload("res://data/achievements/treasure_hunter.tres"),
	preload("res://data/achievements/lucky_find.tres"),
	preload("res://data/achievements/good_neighbour.tres"),
	preload("res://data/achievements/egg_collector.tres"),
	preload("res://data/achievements/rainy_day.tres"),
	preload("res://data/achievements/blue_ribbon.tres"),
]
## The fanfare the unlock toast plays.
const FANFARE := preload("res://assets/audio/sfx_achievement.wav")

## Where they are kept. The tests point it at a file of their own.
var path := "user://achievements.cfg"

# How far each count has got, by its name.
var _counts: Dictionary[StringName, int] = {}
# The ids of the achievements unlocked.
var _unlocked: Array[StringName] = []


func _ready() -> void:
	load_file()
	Events.stat_added.connect(add)


## Adds to a count, and unlocks every achievement that follows it and has
## reached its goal. Saved straight away.
func add(stat: StringName, amount := 1) -> void:
	_counts[stat] = _counts.get(stat, 0) + amount
	for achievement in LIST:
		if achievement.stat == stat and not is_unlocked(achievement) \
				and _counts[stat] >= achievement.goal:
			_unlocked.append(achievement.id)
			Toast.show_message("Achievement: " + achievement.title, achievement.icon, FANFARE)
			unlocked.emit(achievement)
	save_file()


func is_unlocked(achievement: AchievementData) -> bool:
	return _unlocked.has(achievement.id)


## How far an achievement has got, 0 to its goal.
func progress(achievement: AchievementData) -> int:
	return mini(_counts.get(achievement.stat, 0), achievement.goal)


## Forgets every count and unlock, in memory only. The tests start each
## test from here.
func reset() -> void:
	_counts.clear()
	_unlocked.clear()


## Reads the counts and the unlocks from the file, or from its .bak if the
## file is missing or broken. With neither, nothing is unlocked.
func load_file() -> void:
	reset()
	var config := ConfigFile.new()
	if config.load(path) != OK and config.load(path + ".bak") != OK:
		return
	if config.has_section("counts"):
		for stat in config.get_section_keys("counts"):
			_counts[StringName(stat)] = int(config.get_value("counts", stat, 0))
	for achievement in LIST:
		if config.get_value("unlocked", achievement.id, false) == true:
			_unlocked.append(achievement.id)


## Writes the counts and the unlocks, as the saves and the options are
## written: to achievements.cfg.tmp first, then renamed over the file, with
## the good file it replaces kept as achievements.cfg.bak. A crash while
## writing leaves the old file or its .bak, never half of one.
func save_file() -> void:
	var config := ConfigFile.new()
	for stat in _counts:
		config.set_value("counts", stat, _counts[stat])
	for id in _unlocked:
		config.set_value("unlocked", id, true)
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	if config.save(path + ".tmp") != OK:
		return
	# Only a good file becomes the backup; a broken one is just replaced.
	if ConfigFile.new().load(path) == OK:
		DirAccess.rename_absolute(path, path + ".bak")
	DirAccess.rename_absolute(path + ".tmp", path)
```

![achievements.gd in the script editor at add(): the count goes up, and each achievement that follows it and reaches its goal unlocks with a toast](../../docs/img/09/step-35-script.png)

Replace `shell/toast.gd` with this. `show_message()` takes an icon and a
sound now, both optional, and a message that comes while another shows
waits its turn. Opening a chest can unlock an achievement inside the
chest's own signal, and the chest's toast comes a moment later: without
the wait it would replace the achievement's at once. A toast on its own
works as it did:

```gdscript
# SPDX-License-Identifier: MIT
extends CanvasLayer
## A short message at the bottom of the screen, such as "Controller
## connected", that fades away by itself, with an icon if it is given one.
## A message that comes while another shows waits its turn, so none is lost:
## an achievement isn't wiped by the find that earned it.
## An autoload scene, reached as Toast,
## so it shows over every scene. Its Process Mode is Always, so it also shows
## and fades while the game is paused.

## How long a message stays, in seconds, before it fades.
const SHOW_TIME := 2.5
## How long a message stays at least, in seconds, when another waits.
const SHORT_TIME := 1.0
## How long the fade takes, in seconds.
const FADE_TIME := 0.5

# The running wait or fade.
var _tween: Tween = null
# The messages waiting their turn, oldest first: [text, icon, sound] each.
var _waiting: Array[Array] = []
# True once the message on screen has shown for SHORT_TIME.
var _shown_enough := false

@onready var _row: HBoxContainer = $Row
@onready var _message: Label = $Row/Panel/Line/Message
@onready var _icon: TextureRect = $Row/Panel/Line/Icon
@onready var _chime: AudioStreamPlayer = $Chime
# The chime the scene gives the Chime player, played when no sound is given.
@onready var _usual_chime: AudioStream = _chime.stream


func _ready() -> void:
	hide()


## Shows a message with a chime, then fades it out. An icon, if given, shows
## before the words; a sound, if given, plays instead of the chime. While
## another message shows, this one waits; the same words again, while they
## show or wait, add nothing.
func show_message(text: String, icon: Texture2D = null, sound: AudioStream = null) -> void:
	if (visible and text == _message.text) or (not _waiting.is_empty() and str(_waiting[-1][0]) == text):
		return
	_waiting.append([text, icon, sound])
	if not visible:
		_show_next()
	elif _shown_enough:
		_fade()


## Takes the message off the screen at once, and drops any that wait.
func clear() -> void:
	_waiting.clear()
	if _tween != null:
		_tween.kill()
	_shown_enough = false
	hide()


# Shows the oldest waiting message, or hides the toast when none is left.
func _show_next() -> void:
	if _waiting.is_empty():
		hide()
		return
	var next: Array = _waiting.pop_front()
	var icon := next[1] as Texture2D
	var sound := next[2] as AudioStream
	_message.text = str(next[0])
	_icon.texture = icon
	_icon.visible = icon != null
	_chime.stream = sound if sound != null else _usual_chime
	_row.modulate.a = 1.0
	show()
	_chime.play()
	_shown_enough = false
	_restart_tween().tween_interval(SHORT_TIME)
	_tween.tween_callback(_on_shown_enough)


# After SHORT_TIME a message gives way to one that waits, or else stays the
# rest of SHOW_TIME.
func _on_shown_enough() -> void:
	_shown_enough = true
	if _waiting.is_empty():
		_restart_tween().tween_interval(SHOW_TIME - SHORT_TIME)
		_tween.tween_callback(_fade)
	else:
		_fade()


func _fade() -> void:
	_shown_enough = false
	_restart_tween().tween_property(_row, "modulate:a", 0.0, FADE_TIME)
	_tween.tween_callback(_show_next)


# Stops the running wait or fade, and starts a new tween in its place.
func _restart_tween() -> Tween:
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	return _tween
```

Add the signal to `scripts/events.gd`:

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

## The farmer gained an item, from anywhere: a harvest, an egg, a find.
@warning_ignore("unused_signal")
signal item_gained(item: String, amount: int)

## A count the achievements follow went up: crops_harvested, eggs_gathered,
## chests_opened and the others in data/achievements/.
@warning_ignore("unused_signal")
signal stat_added(stat: StringName, amount: int)
```

Then report the counts where they happen. In `scripts/field.gd`, in
`harvest()`, under the `item_gained` line:

<!-- snippet -->
```gdscript
	Events.stat_added.emit(&"crops_harvested", 1)
```

In `scripts/egg.gd`, in `_on_reach_used()`, under its `item_gained` line:

<!-- snippet -->
```gdscript
	Events.stat_added.emit(&"eggs_gathered", 1)
```

In `scripts/game.gd`, in `take_gift()`, under `item_gained`:

<!-- snippet -->
```gdscript
	Events.stat_added.emit(&"gifts_received", 1)
```

and in `open_chest()`, under `item_gained`:

<!-- snippet -->
```gdscript
	Events.stat_added.emit(&"chests_opened", 1)
	if iron:
		Events.stat_added.emit(&"iron_chests_opened", 1)
```

<details>
<summary>The whole of scripts/game.gd after this step</summary>

`scripts/game.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the day and the time of
## day, the week's seed, what the farmer carries, and where they stand. An
## autoload, reached as Game.

## Emitted when the clock passes the hour: 7 at 07:00.
signal hour_changed(hour: int)
## Emitted when the clock reaches 24:00. It stands there until start_day().
signal day_ended
## Emitted when a new day starts at 06:00, with its number.
signal day_started(day: int)
## Emitted when what the farmer carries changes.
signal items_changed

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The minute of the day a day starts at: 06:00.
const DAY_START := 6 * 60
## What the farmer carries at the start of a week: seeds for the field.
const START_ITEMS := {"seeds_turnip": 6, "seeds_bean": 4, "seeds_pumpkin": 2}
## Game minutes that pass in one real second: an hour every 15 seconds.
const MINUTES_PER_SECOND := 4.0
## Midnight, the end of a day: the clock stops there until the next day.
const DAY_END := 24 * 60
## The days in a week. The fair is on the last.
const WEEK_DAYS := 7
## The hens in the yard.
const HENS := 3
## The fair: on the week's last day, from 09:00 until 18:00.
const FAIR_OPENS := 9 * 60
const FAIR_CLOSES := 18 * 60
## The longest seed the keyboard takes: letters, digits and spaces.
const SEED_LENGTH := 12
## The version of the outside's layout. Raise it whenever a change would
## deal one seed's places into other lots: a week saved before is then
## refused, not loaded onto a farm that has moved.
const LAYOUT_VERSION := 1
## The seasons, in the order the seed's roll counts them. A week without a
## seed is summer's: the season the TileSet was drawn in.
const SEASONS: Array[String] = ["spring", "summer", "autumn", "winter"]
const DEFAULT_SEASON := "summer"
## Each season's forage in the wood, and how many lie out each morning.
const FORAGE: Dictionary[String, LootTable] = {
	"spring": preload("res://data/loot/forage_spring.tres"),
	"summer": preload("res://data/loot/forage_summer.tres"),
	"autumn": preload("res://data/loot/forage_autumn.tres"),
	"winter": preload("res://data/loot/forage_winter.tres"),
}
const FORAGE_LEAST := 8
const FORAGE_MOST := 12
## What the neighbour may give: their own table.
const GIFTS: LootTable = preload("res://data/loot/gifts.tres")
## What the chests hold; how many spots the wood keeps for them, and how
## many chests stand out each morning, of which about one in four is iron.
const WOODEN_CHEST: LootTable = preload("res://data/loot/wooden_chest.tres")
const IRON_CHEST: LootTable = preload("res://data/loot/iron_chest.tres")
const CHEST_SPOTS := 8
const CHESTS_LEAST := 1
const CHESTS_MOST := 3
const IRON_CHANCE := 0.25
## Bad-luck protection: after this many mornings in a row without an iron
## chest, the next morning's first chest is iron.
const PITY_DAYS := 4
## Each season's weather. Its lines are ItemData too, kept in
## data/weather/, where the bag never looks.
const WEATHER: Dictionary[String, LootTable] = {
	"spring": preload("res://data/loot/weather_spring.tres"),
	"summer": preload("res://data/loot/weather_summer.tres"),
	"autumn": preload("res://data/loot/weather_autumn.tres"),
	"winter": preload("res://data/loot/weather_winter.tres"),
}
## A week without a seed (a test, or a scene run on its own) stays sunny.
const SUNNY: ItemData = preload("res://data/weather/sun.tres")
## The fair's list is drawn from two tables, each without repeats: two
## crops, and three of the season's things (its forage and the egg). Only
## what every week can supply is in them: no golden acorn, no chest finds.
const FAIR_CROPS: LootTable = preload("res://data/loot/fair_crops.tres")
const FAIR_CROPS_COUNT := 2
const FAIR_SEASON: Dictionary[String, LootTable] = {
	"spring": preload("res://data/loot/fair_spring.tres"),
	"summer": preload("res://data/loot/fair_summer.tres"),
	"autumn": preload("res://data/loot/fair_autumn.tres"),
	"winter": preload("res://data/loot/fair_winter.tres"),
}
const FAIR_SEASON_COUNT := 3
## The list of a week without a seed: what the judge wants, how many of each.
const FAIR_LIST := {"turnip": 2, "bean": 1, "egg": 1, "pumpkin": 1}

## True while a week is being played: the Farm sets it. On the title screen
## the clock stands still.
var running := false


func _ready() -> void:
	# Whoever gains an item says so on the bus; Game is the one that keeps
	# it. Events is an autoload too, so it exists by now, wherever it is in
	# the autoload list.
	Events.item_gained.connect(add_item)
	Saves.version = SAVE_VERSION
	# A new week: day 1 at 06:00, no seed yet, the first seeds in the bag,
	# outside by the farmhouse door ("spot" empty means the map's start).
	# "seed_text" is the seed as typed; "forage_taken" the numbers of the
	# forage picked up today; "gift_day" the day of the neighbour's last gift;
	# "chests_opened" the spots of the chests opened today.
	Saves.defaults = {"day": 1, "minute": DAY_START, "seed": 0, "seed_text": "",
			"layout_version": LAYOUT_VERSION, "items": START_ITEMS, "map": "outside", "spot": [], "facing": "down",
			"soil": {}, "eggs": {}, "forage_taken": [], "gift_day": 0, "chests_opened": []}


# The clock moves on by the real time since the last frame, whatever the
# frame rate. Game is an autoload, so pausing the tree stops it too.
func _process(delta: float) -> void:
	if running and minute() < DAY_END:
		set_minute(minute() + delta * MINUTES_PER_SECOND)


## The day of the week, 1 to 7.
func day() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("day", 1))


## The time of day in minutes since midnight: 390.0 is 06:30.
func minute() -> float:
	return float(Saves.state.get("minute", DAY_START))


## Sets the clock, and says so when that passes an hour or reaches midnight.
## The clock never goes past 24:00.
func set_minute(value: float) -> void:
	var before := minute()
	var after := minf(value, DAY_END)
	Saves.state["minute"] = after
	# Every hour passed is announced, even if one frame passes two.
	for hour in range(floori(before / 60.0) + 1, floori(after / 60.0) + 1):
		hour_changed.emit(hour)
	if before < DAY_END and after >= DAY_END:
		day_ended.emit()


## The next morning: the next day at 06:00. The crops grow overnight first;
## then the hens lay, and the wood has new forage, none of it taken yet.
func start_day() -> void:
	_grow_crops()
	Saves.state["day"] = day() + 1
	Saves.state["minute"] = float(DAY_START)
	_lay_eggs()
	if weather() == "rain":
		_rain_on_soil()
	Saves.state["forage_taken"] = []
	Saves.state["chests_opened"] = []
	day_started.emit(day())


# This morning's eggs. Yesterday's that weren't picked up are gone.
func _lay_eggs() -> void:
	Saves.state["eggs"] = eggs_on(day())


## The eggs laid on a day: each hen lays half the time, somewhere in the
## yard. The places are fractions of the yard, 0 to 1, so the yard's size
## is the hen house's business. The rolls come from the day's own "eggs"
## stream: nothing else moves them, so the fair can count on them.
func eggs_on(on_day: int) -> Dictionary:
	var rng := rng_for(on_day, "eggs")
	var laid := {}
	for hen in HENS:
		if rng.randf() < 0.5:
			laid[str(hen)] = [rng.randf(), rng.randf()]
	return laid


## The forage put out in the wood on a day: 8 to 12 rolls of the season's
## table, from the day's own "forage" stream, as {"item": ItemData,
## "count": 1}, in the order the wood lays them out. Only the seed and the
## day decide it, so the fair can count on it too.
func forage_on(on_day: int) -> Array[Dictionary]:
	var rng := rng_for(on_day, "forage")
	var table := FORAGE[season()]
	var found: Array[Dictionary] = []
	for index in rng.randi_range(FORAGE_LEAST, FORAGE_MOST):
		found.append(table.roll(rng))
	return found


## The numbers of this morning's forage that have been picked up. A loaded
## save holds them as floats, 2.0, so they're made whole numbers again.
func forage_taken() -> Array[int]:
	var taken: Array[int] = []
	for index: Variant in Saves.state.get("forage_taken", []):
		taken.append(int(index))
	return taken


## Records that a forage item, by its number this morning, was picked up.
func take_forage(index: int) -> void:
	var taken := forage_taken()
	taken.append(index)
	Saves.state["forage_taken"] = taken


## The neighbour's gift today, {"item": ItemData, "count": 2}: drawn from
## the day's own stream, so it is the same whatever hour you call.
func todays_gift() -> Dictionary:
	return GIFTS.roll(rng_for(day(), "gift"))


## True once today's gift has been given.
func gift_taken() -> bool:
	return int(Saves.state.get("gift_day", 0)) == day()


## Gives today's gift through the bus and returns it, or {} if it was given
## already. The save keeps the day of the last gift, so tomorrow there is
## another without anything to reset.
func take_gift() -> Dictionary:
	if gift_taken():
		return {}
	var gift := todays_gift()
	Saves.state["gift_day"] = day()
	Events.item_gained.emit((gift["item"] as ItemData).id, gift["count"])
	Events.stat_added.emit(&"gifts_received", 1)
	return gift


## A morning's chests: one to three of the week's chest spots, never one
## twice, as [{"number": 5, "iron": false}, ...]. Each day rolls its own
## from its "chests" stream; then bad-luck protection makes the first one
## iron after PITY_DAYS mornings without. Those mornings are counted by
## rolling the week again from day 1, from the seed alone, so the week
## still comes out the same every time.
func chests_on(on_day: int) -> Array[Dictionary]:
	return _walk_chests(on_day)["chests"]


## How many mornings in a row before this one had no iron chest.
func days_without_iron(on_day: int) -> int:
	return _walk_chests(on_day)["dry"]


# Rolls each morning's chests from day 1 to this one, counting the mornings
# in a row without iron and making the first chest iron after PITY_DAYS of
# them. Returns this morning's chests and the count before it.
func _walk_chests(on_day: int) -> Dictionary:
	var chests: Array[Dictionary] = []
	var dry := 0
	for each_day in range(1, on_day + 1):
		if each_day > 1:
			dry = 0 if _has_iron(chests) else dry + 1
		chests = _roll_chests(each_day)
		if dry >= PITY_DAYS and not _has_iron(chests):
			chests[0]["iron"] = true
	return {"chests": chests, "dry": dry}


# One morning's chests as the dice fall, from the day's "chests" stream: the
# spots' numbers shuffled and the first one to three taken, each iron about
# one time in four.
func _roll_chests(on_day: int) -> Array[Dictionary]:
	var rng := rng_for(on_day, "chests")
	var order: Array = range(CHEST_SPOTS)
	shuffle(order, rng)
	var chests: Array[Dictionary] = []
	for number: int in order.slice(0, rng.randi_range(CHESTS_LEAST, CHESTS_MOST)):
		chests.append({"number": number, "iron": rng.randf() < IRON_CHANCE})
	return chests


func _has_iron(chests: Array[Dictionary]) -> bool:
	return chests.any(func(chest: Dictionary) -> bool: return chest["iron"])


## True if today's chest on the week's chest spot with this number has
## been opened.
func chest_opened(number: int) -> bool:
	for opened: Variant in Saves.state.get("chests_opened", []):
		if int(opened) == number:
			return true
	return false


## What today's chest on the spot with this number holds, {"item":
## ItemData, "count": 3}, from its own stream: opening another chest first
## changes nothing.
func chest_contents(number: int, iron: bool) -> Dictionary:
	var table := IRON_CHEST if iron else WOODEN_CHEST
	return table.roll(rng_for(day(), "chest:%d" % number))


## Opens today's chest on the spot with this number: gives what it holds
## through the bus and returns it, or {} if it was opened already.
func open_chest(number: int, iron: bool) -> Dictionary:
	if chest_opened(number):
		return {}
	var found := chest_contents(number, iron)
	var opened: Array = (Saves.state.get("chests_opened", []) as Array).duplicate()
	opened.append(number)
	Saves.state["chests_opened"] = opened
	Events.item_gained.emit((found["item"] as ItemData).id, found["count"])
	Events.stat_added.emit(&"chests_opened", 1)
	if iron:
		Events.stat_added.emit(&"iron_chests_opened", 1)
	return found


## This morning's eggs still in the yard: the hen's number to where it lies.
func eggs() -> Dictionary:
	return Saves.state.get("eggs", {})


## Takes the egg a hen laid out of the yard.
func take_egg(hen: String) -> void:
	var left := eggs().duplicate()
	left.erase(hen)
	Saves.state["eggs"] = left


## The weather on a day, by id: "sun", "cloud", "rain" or "snow"; today's
## when no day is given. Each day's comes from its own stream, so
## tomorrow's is already known: the forecast board reads it.
func weather(on_day := -1) -> String:
	return weather_kind(on_day).id


## The weather on a day as its ItemData, for the name and the icon.
func weather_kind(on_day := -1) -> ItemData:
	if seed_text() == "":
		return SUNNY
	var which := day() if on_day < 0 else on_day
	return WEATHER[season()].roll(rng_for(which, "weather"))["item"]


# Rain waters every tilled cell for the day, as the can would.
func _rain_on_soil() -> void:
	var soil := _soil().duplicate(true)
	for key: String in soil:
		(soil[key] as Dictionary)["wet"] = true
	Saves.state["soil"] = soil


# The night: a watered crop grows a stage; one left dry two nights running
# wilts; a ready crop waits. Then every tile dries out.
func _grow_crops() -> void:
	var soil := _soil().duplicate(true)
	for key: String in soil:
		var data: Dictionary = soil[key]
		var crop_id := String(data.get("crop", ""))
		if crop_id != "" and not data.get("wilted", false) and int(data["stage"]) < crop(crop_id).days():
			if data.get("wet", false):
				data["stage"] = int(data["stage"]) + 1
				data["dry"] = 0
			else:
				data["dry"] = int(data.get("dry", 0)) + 1
				if data["dry"] >= 2:
					data["wilted"] = true
		data["wet"] = false
	Saves.state["soil"] = soil


## The week's seed: the same seed, the same week.
func run_seed() -> int:
	return int(Saves.state.get("seed", 0))


## The seed as the player typed it, for the pause menu: "" until one is set.
func seed_text() -> String:
	return String(Saves.state.get("seed_text", ""))


## Sets the week's seed from what the player typed. Nothing at all picks a
## number at random, from the global generator: the one roll that should
## be different every time.
func set_seed_text(typed: String) -> void:
	var text := typed.strip_edges()
	if text == "":
		text = str(randi() % 1000000)
	Saves.state["seed_text"] = text
	Saves.state["seed"] = seed_from_text(text)


## A generator of its own for one use on one day: the seed, the day and the
## use's name hashed together, so each use draws from a stream of its own
## and drawing more for one never moves another. Day 0 is for what lasts
## the whole week, such as the layout: rng_for(0, "layout").
func rng_for(day_number: int, stream: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_from_text("%d:%d:%s" % [run_seed(), day_number, stream])
	return rng


## Shuffles an array in place with the generator given. Array.shuffle()
## takes none: it draws from the global generator, so a week would come out
## differently every run. This is Fisher-Yates: from the last item back to
## the second, each swaps with one at or before it, which makes every order
## as likely as any other.
func shuffle(items: Array, rng: RandomNumberGenerator) -> void:
	for i in range(items.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var held: Variant = items[i]
		items[i] = items[j]
		items[j] = held


## True if the week was saved with this layout of the outside: a save from
## before the version changed would put its places somewhere else.
func layout_matches() -> bool:
	return int(Saves.state.get("layout_version", 0)) == LAYOUT_VERSION


## The number a seed's text stands for. Digits alone are that number, so a
## seed read off the pause menu can be typed back in; anything else is
## hashed in capitals, so "Meadow" and "MEADOW" are the same seed.
func seed_from_text(text: String) -> int:
	if text.is_valid_int():
		return text.to_int()
	# FNV-1a, 32 bits: a hash of our own, so a word shared between players
	# gives the same number in every version of Godot. It stays below 2^32,
	# a number the JSON save keeps exactly.
	var number := 2166136261
	for byte in text.to_upper().to_utf8_buffer():
		number = ((number ^ byte) * 16777619) & 0xFFFFFFFF
	return number


## How many of an item the farmer carries: count("seeds_bean").
func count(item: String) -> int:
	return int((Saves.state.get("items", START_ITEMS) as Dictionary).get(item, 0))


## Gives the farmer some of an item, or takes some away with a negative
## amount. An item the farmer has none of left is dropped from the list.
## Every item the farmer has, in the order they first got it.
func carried() -> Array[String]:
	var ids: Array[String] = []
	ids.assign((Saves.state.get("items", START_ITEMS) as Dictionary).keys())
	return ids


func add_item(item: String, amount: int) -> void:
	var items: Dictionary = (Saves.state.get("items", START_ITEMS) as Dictionary).duplicate()
	var left := count(item) + amount
	if left > 0:
		items[item] = left
	else:
		items.erase(item)
	Saves.state["items"] = items
	items_changed.emit()


## The week's season, from the week's own "season" stream.
func season() -> String:
	if seed_text() == "":
		return DEFAULT_SEASON
	return SEASONS[rng_for(0, "season").randi_range(0, SEASONS.size() - 1)]


## The fair's list: item to how many. The week's "fair" stream draws two
## crops, then three of the season's things, each table without repeats.
## A week without a seed keeps the hand list.
func fair_list() -> Dictionary:
	if seed_text() == "":
		return FAIR_LIST
	var rng := rng_for(0, "fair")
	var wanted := {}
	# The season's things are drawn from what this week puts out, so the list
	# never asks for more than the week gives.
	for drawn: Dictionary in FAIR_CROPS.draw(rng, FAIR_CROPS_COUNT) + FAIR_SEASON[season()].draw(rng, FAIR_SEASON_COUNT, week_supply()):
		wanted[(drawn["item"] as ItemData).id] = drawn["count"]
	return wanted


## What the week puts out for the fair, item to how many: the eggs the hens
## lay and the forage on the paths, from day 1 to the fair's day. Crops
## aren't in it: they grow from the seeds the farmer starts with.
func week_supply() -> Dictionary:
	var supply := {"egg": 0}
	for each_day in range(1, WEEK_DAYS + 1):
		supply["egg"] = int(supply["egg"]) + eggs_on(each_day).size()
		for found: Dictionary in forage_on(each_day):
			var id := (found["item"] as ItemData).id
			supply[id] = int(supply.get(id, 0)) + int(found["count"])
	return supply


## True when the farmer carries everything on the fair's list.
func basket_full() -> bool:
	for item: String in fair_list():
		if count(item) < int(fair_list()[item]):
			return false
	return true


## True on the fair's day, from 09:00 until 18:00.
func fair_open() -> bool:
	return day() == WEEK_DAYS and minute() >= FAIR_OPENS and minute() < FAIR_CLOSES


## True once the fair has closed: 18:00 on the last day, or later.
func fair_over() -> bool:
	return day() > WEEK_DAYS or (day() == WEEK_DAYS and minute() >= FAIR_CLOSES)


## The map the farmer is on, by its scene's name: "outside".
func map() -> String:
	return str(Saves.state.get("map", "outside"))


## Records the map the farmer is on now.
func set_map(map_name: String) -> void:
	Saves.state["map"] = map_name


## True if the save says where the farmer stands; false for a new week,
## which starts at the map's start.
func has_spot() -> bool:
	return (Saves.state.get("spot", []) as Array).size() == 2


## Where the farmer stands on the map, in pixels.
func spot() -> Vector2:
	var at: Array = Saves.state.get("spot", [0, 0])
	return Vector2(float(at[0]), float(at[1]))


## The way the farmer faces: "down", "up", "right" or "left".
func facing() -> String:
	return str(Saves.state.get("facing", "down"))


## Records where the farmer stands and the way they face, so a save puts
## them back there.
func set_spot(at: Vector2, face: String) -> void:
	Saves.state["spot"] = [at.x, at.y]
	Saves.state["facing"] = face


## Keeps each ability's cooldown in the save as the seconds it has left, by
## ability.
func set_cooldowns(left: Dictionary) -> void:
	Saves.state["cooldowns"] = left


## The seconds each ability's cooldown had left at the last save, by
## ability: none before the first.
func cooldowns_left() -> Dictionary:
	return Saves.state.get("cooldowns", {})


## The time as a clock shows it: 390.0 is "06:30", 1440.0 "24:00".
func clock_text(minutes: float) -> String:
	var whole := floori(minutes + 0.001)
	return "%02d:%02d" % [floori(whole / 60.0), whole % 60]


## The field's tilled cells. The save keeps them as "x,y" keys, as JSON
## keys must be strings.
func tilled_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for key: String in _soil():
		var parts := key.split(",")
		cells.append(Vector2i(int(parts[0]), int(parts[1])))
	return cells


func is_tilled(cell: Vector2i) -> bool:
	return _soil().has(_key(cell))


## Records a field cell as tilled: dry, nothing planted.
func till(cell: Vector2i) -> void:
	_set_soil(cell, {"wet": false, "crop": "", "stage": 0, "dry": 0})


## The watered cells.
func wet_cells() -> Array[Vector2i]:
	return tilled_cells().filter(func(cell: Vector2i) -> bool: return is_wet(cell))


func is_wet(cell: Vector2i) -> bool:
	return bool(_soil_at(cell).get("wet", false))


## Waters a tilled cell.
func water(cell: Vector2i) -> void:
	var data := _soil_at(cell)
	data["wet"] = true
	_set_soil(cell, data)


## The crop planted in a cell, by id ("turnip"), or "" for none.
func crop_at(cell: Vector2i) -> String:
	return String(_soil_at(cell).get("crop", ""))


## How far the crop in a cell has grown: 0 for a seed.
func crop_stage(cell: Vector2i) -> int:
	return int(_soil_at(cell).get("stage", 0))


## True if the crop in a cell went dry too long.
func is_wilted(cell: Vector2i) -> bool:
	return bool(_soil_at(cell).get("wilted", false))


## True if the crop in a cell is ready to pick.
func is_ready(cell: Vector2i) -> bool:
	var crop_id := crop_at(cell)
	return crop_id != "" and not is_wilted(cell) and crop_stage(cell) >= crop(crop_id).days()


## Takes the crop out of a cell, picked or dug up: the soil stays tilled.
func clear_crop(cell: Vector2i) -> void:
	var data := _soil_at(cell)
	data["crop"] = ""
	data["stage"] = 0
	data["dry"] = 0
	data.erase("wilted")
	_set_soil(cell, data)


## Plants a crop, by id, in a tilled cell.
func plant(cell: Vector2i, crop_id: String) -> void:
	var data := _soil_at(cell)
	data["crop"] = crop_id
	data["stage"] = 0
	data["dry"] = 0
	_set_soil(cell, data)


## A crop's data, by id: data/crops/turnip.tres for "turnip".
func crop(crop_id: String) -> CropData:
	return load("res://data/crops/%s.tres" % crop_id) as CropData


func _soil() -> Dictionary:
	return Saves.state.get("soil", {})


# One cell's soil, a copy to change and give back to _set_soil.
func _soil_at(cell: Vector2i) -> Dictionary:
	return (_soil().get(_key(cell), {}) as Dictionary).duplicate()


# Saves.state's dictionaries are never changed in place: a copy is changed
# and put back, so a dictionary from the save (or from defaults) stays as
# it was until this line.
func _set_soil(cell: Vector2i, data: Dictionary) -> void:
	var soil := _soil().duplicate(true)
	soil[_key(cell)] = data
	Saves.state["soil"] = soil


func _key(cell: Vector2i) -> String:
	return "%d,%d" % [cell.x, cell.y]
```

</details>

In `scripts/farm.gd`, add `EARLY_UNTIL` under `FOUND_Z`, and four
reports: in `_arrive()` after `_farmer.place(...)`, at the top of
`_on_day_ended()`, in `_on_tool_used()` after the `field == null` return,
and in `_on_stall()` just before the winning `_end_run()`:

<!-- snippet -->
```gdscript
## Out of doors before this minute, 06:30, counts for Early Bird.
const EARLY_UNTIL := 6 * 60 + 30

	# in _arrive()
	if to_map == "outside" and Game.minute() < EARLY_UNTIL:
		Events.stat_added.emit(&"early_starts", 1)

	# at the top of _on_day_ended()
	Events.stat_added.emit(&"midnights", 1)

	# in _on_tool_used()
	if Game.weather() == "rain":
		Events.stat_added.emit(&"rain_work", 1)

	# before _end_run(_win_sound, ...)
	Events.stat_added.emit(&"fairs_won", 1)
```

<details>
<summary>The whole of scripts/farm.gd after this step</summary>

`scripts/farm.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D
## The farm: the scene the game plays in. It holds the farmer and the menus,
## and shows one map at a time: the outside, or the inside of a building.
## Going through a door fades to black, swaps the map and fades back; so
## does a night's sleep, which ends in bed the next morning.

## Where the maps' scenes are: each is named after its map.
const MAP_PATH := "res://scenes/maps/%s.tscn"
## How long the screen takes to go black between maps, and to come back.
const FADE_TIME := 0.25
## How long the night takes to fall, and the morning to come.
const NIGHT_TIME := 1.0
## The first minute the bed lets the farmer sleep: 18:00.
const SLEEP_FROM := 18 * 60
## Seconds between the end of the week and the end screen, for the jingle.
const END_WAIT := 1.5
## How many times faster the game runs while fast_forward is held, in a
## test build.
const FAST_FORWARD := 8.0
## How far Keen Eye sees from the farmer, in pixels: 8 tiles.
const KEEN_RANGE := 8 * 16.0
## How far Keen Eye's blue spreads, in pixels: past the screen's far corner
## from wherever the farmer stands on it.
const KEEN_SPREAD := 370.0
## How long the blue takes to spread out, and to draw back.
const KEEN_SPREAD_TIME := 0.5
## The z index of a thing Keen Eye found in blue and red: above the trees.
const FOUND_Z := 10
## Out of doors before this minute, 06:30, counts for Early Bird.
const EARLY_UNTIL := 6 * 60 + 30

## The map on show.
var map: Map

## How far Keen Eye's blue has spread from the farmer: the shader's
## keen_radius, set for every node that uses it.
var keen_radius := 0.0:
	set(value):
		keen_radius = value
		RenderingServer.global_shader_parameter_set(&"keen_radius", value)

## The fade between two maps, while it runs.
var _fade: Tween
## The blue spreading out or drawing back, while it runs.
var _spread: Tween

@onready var _world: Node2D = $World
@onready var _farmer: Farmer = $World/Farmer
@onready var _hud: Hud = $HUD
@onready var _weather: Node2D = $Weather
@onready var _black: ColorRect = $Fade/Black
@onready var _door_sound: AudioStreamPlayer = $Fade/DoorSound
@onready var _sleep_sound: AudioStreamPlayer = $Fade/SleepSound
@onready var _morning_sound: AudioStreamPlayer = $Fade/MorningSound
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _end_screen: EndScreen = $EndScreen
@onready var _music: AudioStreamPlayer = $Music
@onready var _win_sound: AudioStreamPlayer = $WinSound
@onready var _lose_sound: AudioStreamPlayer = $LoseSound


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	# Game is an autoload, so its signals reach any scene: here, midnight.
	Game.day_ended.connect(_on_day_ended)
	Game.hour_changed.connect(_on_hour_changed)
	_farmer.tool_used.connect(_on_tool_used)
	_farmer.tool_changed.connect(_hud.show_tool)
	_hud.show_cooldowns(_farmer.cooldowns)
	# Continue: each ability's cooldown goes on from where the save left it.
	var left := Game.cooldowns_left()
	for ability: String in Farmer.ABILITIES:
		_farmer.cooldowns[ability].time_left = float(left.get(ability, 0.0))
	_farmer.ability_started.connect(_on_ability_started)
	_farmer.ability_ended.connect(_on_ability_ended)
	# Everything drawn in the World draws with the World's material, the
	# Keen Eye shader: the farmer now, and each map's nodes as they come.
	_use_world_material(_farmer)
	get_tree().node_added.connect(_on_node_added)
	keen_radius = 0.0
	_farmer.interacted.connect(_on_interacted)
	# The pause menu shows the seed as it was typed, to share the week.
	if Game.seed_text() != "":
		_pause_menu.footer = "Seed: %s" % Game.seed_text()
	Game.running = true
	_show_map(Game.map())
	# Continue puts the farmer back where they were; a new week starts them
	# outside, at the farmhouse door.
	if Game.has_spot():
		_farmer.place(Game.spot(), Game.facing())
	else:
		_farmer.place(map.door(&"farmhouse").exit_position(), "down")
	# A week loaded after the fair closed is already lost.
	if Game.fair_over():
		_lose.call_deferred()
	print("Random, Timers and Cooldowns ready: slot %d, day %d, %s, %s" % [
			Saves.slot, Game.day(), Game.clock_text(Game.minute()), Game.map()])


# The shader's centre follows the farmer while the blue is out. In a test
# build, holding fast_forward runs the whole game 8 times faster.
func _process(_delta: float) -> void:
	if keen_radius > 0.0:
		RenderingServer.global_shader_parameter_set(&"keen_centre", _farmer.global_position)
	if OS.is_debug_build():
		Engine.time_scale = FAST_FORWARD if Input.is_action_pressed(&"fast_forward") else 1.0


# The pause brings the speed back to normal: the pause menu's sliding
# buttons and the toasts are tweens, and would run 8 times faster too.
func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED:
		Engine.time_scale = 1.0


# Leaving the farm, for the title or a test: the clock stops, and the
# speed is normal again.
func _exit_tree() -> void:
	Game.running = false
	Engine.time_scale = 1.0


# Puts a map in the World, under the farmer, and keeps the camera inside it.
func _show_map(map_name: String) -> void:
	map = (load(MAP_PATH % map_name) as PackedScene).instantiate() as Map
	_world.add_child(map)
	# First in the World: the World sorts its children by y, the map's
	# buildings and trees with the farmer, and the map's own ground layers
	# are drawn below them all by their z index.
	_world.move_child(map, 0)
	# Connected at run time: the map didn't exist until now.
	map.door_entered.connect(_on_door_entered)
	map.used.connect(_on_used)
	_farmer.set_limits(map.size)
	Game.set_map(map_name)
	# Rain and snow fall outside only.
	_weather.set(&"outdoors", map_name == "outside")


# Fades to black over a time, frees the map on show, calls arrive (which
# shows the next one), and fades back in. The farmer stands still meanwhile.
func _change_map(time: float, arrive: Callable) -> void:
	_farmer.set_physics_process(false)
	var old_map := map
	_fade = create_tween()
	_fade.tween_property(_black, ^"color:a", 1.0, time)
	_fade.tween_callback(old_map.queue_free)
	# tween_await (new in 4.7) holds the tween until the old map has left
	# the tree, so the two maps are never in the World together.
	_fade.tween_await(old_map.tree_exited).set_timeout(1.0)
	_fade.tween_callback(arrive)
	_fade.tween_property(_black, ^"color:a", 0.0, time)
	_fade.tween_callback(_farmer.set_physics_process.bind(true))


func _on_door_entered(to_map: String, to_door: StringName) -> void:
	# One change at a time: a door touched during a fade is ignored.
	if _fade != null and _fade.is_running():
		return
	_door_sound.play()
	_change_map(FADE_TIME, _arrive.bind(to_map, to_door))


# The middle of a door's fade, with the screen black: the new map, and the
# farmer just out of its door, facing away from it.
func _arrive(to_map: String, to_door: StringName) -> void:
	_show_map(to_map)
	var door := map.door(to_door)
	_farmer.place(door.exit_position(), "up" if door.exit.y < 0 else "down")
	if to_map == "outside" and Game.minute() < EARLY_UNTIL:
		Events.stat_added.emit(&"early_starts", 1)
	# A map come into during Keen Eye shows what is near too.
	if _farmer.is_active("keen_eye"):
		_show_keen(true)


func _on_ability_started(ability: String) -> void:
	_hud.show_ability(ability, true)
	if ability == "keen_eye":
		_show_keen(true)
		if Settings.keen_look == Settings.KeenLook.BLUE_AND_RED:
			RenderingServer.global_shader_parameter_set(&"keen_centre", _farmer.global_position)
			_spread_blue(KEEN_SPREAD)


func _on_ability_ended(ability: String) -> void:
	_hud.show_ability(ability, false)
	if ability != "keen_eye":
		return
	if keen_radius > 0.0:
		# The red things keep their mark until the blue has drawn back.
		_spread_blue(0.0).tween_callback(_show_keen.bind(false))
	else:
		_show_keen(false)


# Keen Eye: every forage and closed chest within KEEN_RANGE of the farmer is
# found, or, when it ends, none is. A found thing glows; in blue and red it
# is marked for the shader's red instead and drawn above the trees. The
# forage and the chests are in the keen group, so this needs no path into
# the map.
func _show_keen(on: bool) -> void:
	var blue := Settings.keen_look == Settings.KeenLook.BLUE_AND_RED
	for thing: Node2D in get_tree().get_nodes_in_group(&"keen"):
		var found := on and thing.global_position.distance_to(_farmer.global_position) <= KEEN_RANGE
		var glow := thing.get_node("Glow") as AnimatedSprite2D
		glow.visible = found and not blue
		if glow.visible:
			glow.play()
		thing.z_index = FOUND_Z if found and blue else 0
		(thing.get_node("Sprite") as CanvasItem).set_instance_shader_parameter(&"keen_found", found and blue)


# Spreads the blue out from the farmer to a radius, or draws it back to 0,
# over half a second. Returns the tween, to add a step after it.
func _spread_blue(radius: float) -> Tween:
	if _spread != null:
		_spread.kill()
	_spread = create_tween()
	_spread.tween_property(self, ^"keen_radius", radius, KEEN_SPREAD_TIME)
	return _spread


# A node and everything under it draw with their parent's material.
func _use_world_material(node: Node) -> void:
	if node is CanvasItem:
		(node as CanvasItem).use_parent_material = true
	for child in node.get_children():
		_use_world_material(child)


# Any node that enters the World, such as a map's, uses the World's
# material too.
func _on_node_added(node: Node) -> void:
	if node is CanvasItem and _world.is_ancestor_of(node):
		(node as CanvasItem).use_parent_material = true


func _on_used(what: StringName) -> void:
	match what:
		&"Bed":
			if Game.minute() >= SLEEP_FROM:
				_sleep()
			else:
				Toast.show_message("Too early for bed: you can sleep from 18:00.")
		&"NoticeBoard":
			Toast.show_message("The fair, day 7, 09:00 to 18:00. Bring %s." % _list_text(Game.fair_list()))
		&"Judge":
			_on_stall()


# The judge's stall: on the fair's day, in its hours, a full basket wins.
func _on_stall() -> void:
	if not Game.fair_open():
		Toast.show_message("The judge comes on day 7, 09:00 to 18:00.")
		return
	var missing := {}
	var wanted := Game.fair_list()
	for item: String in wanted:
		if Game.count(item) < int(wanted[item]):
			missing[item] = int(wanted[item]) - Game.count(item)
	if not missing.is_empty():
		Toast.show_message("Still missing: %s." % _list_text(missing))
		return
	_farmer.set_physics_process(false)
	Events.stat_added.emit(&"fairs_won", 1)
	_end_run(_win_sound, "First prize!", "The judge loves your basket.")


# "Turnip x2, Wild leek x1 and Egg x1" from {"turnip": 2, "wild_leek": 1,
# "egg": 1}: each item by the name in its ItemData.
func _list_text(items: Dictionary) -> String:
	var parts: Array[String] = []
	for item: String in items:
		parts.append("%s x%d" % [ItemData.find(item).display_name, int(items[item])])
	if parts.size() == 1:
		return parts[0]
	return ", ".join(parts.slice(0, -1)) + " and " + parts[-1]


# 18:00 on the last day: the fair closes, and a week without a prize is lost.
func _on_hour_changed(_hour: int) -> void:
	if Game.fair_over():
		_lose()


func _lose() -> void:
	_farmer.set_physics_process(false)
	_end_run(_lose_sound, "The fair is over", "The judge has gone home. Next week, then.")


# Ends the week, won or lost: the clock stops, a jingle, a moment to take it
# in, then the end screen, which pauses everything and leads to the title.
func _end_run(jingle: AudioStreamPlayer, heading: String, message: String) -> void:
	# Only once, and no pausing from here on: a save now would keep a week
	# that is over.
	if _pause_menu.process_mode == Node.PROCESS_MODE_DISABLED:
		return
	_pause_menu.process_mode = Node.PROCESS_MODE_DISABLED
	Game.running = false
	_music.stop()
	jingle.play()
	# The jingle plays at its own speed, whatever Engine.time_scale is: so
	# does this wait (ignore_time_scale, the timer's fourth argument).
	await get_tree().create_timer(END_WAIT, false, false, true).timeout
	_end_screen.open(heading, message)


# A tool works on the map's field, if the map has one.
func _on_tool_used(tool: String, at: Vector2) -> void:
	var field := map.field()
	if field == null:
		return
	if Game.weather() == "rain":
		Events.stat_added.emit(&"rain_work", 1)
	match Farmer.kind_of(tool):
		"hoe":
			field.till(at)
		"can":
			field.water(at)
		"seeds":
			if Game.count(tool) <= 0:
				Toast.show_message("No seeds of that kind left.")
			elif field.plant(at, Game.crop(tool.trim_prefix("seeds_"))):
				Game.add_item(tool, -1)


# Interact in front of a ready crop picks it.
func _on_interacted(at: Vector2) -> void:
	var field := map.field()
	if field != null and field.harvest(at):
		_farmer.pick_up()


# 24:00: the farmer falls asleep wherever they are. If a door's fade is
# running, the night waits for it.
func _on_day_ended() -> void:
	Events.stat_added.emit(&"midnights", 1)
	if _fade != null and _fade.is_running():
		await _fade.finished
	_sleep()


# The night: the clock stops, the screen goes slowly black, and the next day
# starts in the farmhouse, the farmer by their bed.
func _sleep() -> void:
	Game.running = false
	_sleep_sound.play()
	_change_map(NIGHT_TIME, _wake)


func _wake() -> void:
	Game.start_day()
	_show_map("farmhouse_inside")
	_farmer.place(map.spot(&"Bed"), "down")
	_morning_sound.play()
	Game.running = true
	# Each morning saves by itself, with the icon up; the day goes on.
	Saves.autosave()


# Just before a save: where the farmer stands is where Continue will put
# them, and the abilities' cooldowns go on from what they have left.
func _on_saving() -> void:
	Game.set_spot(_farmer.position, _farmer.facing)
	var left := {}
	for ability: String in Farmer.ABILITIES:
		left[ability] = _farmer.cooldowns[ability].time_left
	Game.set_cooldowns(left)
```

</details>

**Why it works:** the bus keeps the two sides apart: the field reports a
harvest and doesn't know achievements exist, and `Achievements` counts
whatever comes without knowing who sent it, so an eleventh achievement on
an existing count is one more `.tres` and one line in `LIST`. `LIST`
holds `preload()`s rather than reading the folder, so an exported game
finds every one. A `ConfigFile` in `user://` is the player's, as
`settings.cfg` is: `Saves` never reads or writes it, so New Game in any
slot keeps every unlock. It is written as safely as the slots: to a
`.tmp` first, then renamed over, with the last good file kept as
`achievements.cfg.bak` and read if the file is broken.

**Checkpoint:** press **F5** and start a new week.

1. The week starts at 06:00 by the farmhouse door. Go in and come straight
   back out: before 06:30, so the toast says **Achievement: Early Bird**
   with its badge, and the fanfare plays.
2. Go in and out again: no toast, as Early Bird is unlocked already.
3. Return to Title and start a **New Game** in another slot, then go in
   and out once more: still no toast. The achievements are yours, not the
   slot's. **Project > Open User Data Folder** shows `achievements.cfg`
   beside `saves/`.

![The farm on the first morning with the toast "Achievement: First Harvest" and First Harvest's turnip badge at the bottom](../../docs/img/09/step-35-game.png)

**If it goes wrong:** *Picking crops never unlocks First Harvest, and
nothing shows in the Output.* The **Stat** in `first_harvest.tres` must be
`crops_harvested`, exactly as the field reports it. A misspelt one is
simply another count that nothing ever adds to.

**Solution:** [solutions/step-35/](solutions/step-35/)

### Step 36: The achievements screen

**Goal:** add an Achievements button to the title that opens the list,
reached with the pad alone: unlocked ones in colour with what they were
for, locked ones grey with a bar for how far they have got, and hidden
ones as "???" until they unlock.

**How it works.** The screen is a panel with a **ScrollContainer** and a
Back button. The script makes one row for each achievement in
`Achievements.LIST`, so an eleventh `.tres` gets its row without touching
the scene. Each row is a **Button**: buttons take the focus, so the arrow
keys and the d-pad move down the list, and with **Follow Focus** on, the
ScrollContainer scrolls to keep the focused row in view.

**Nodes and settings:**

1. **The screen.** Make a new scene with a **Control** root named
   `AchievementsScreen`: **Layout** Full Rect, **Theme**
   `assets/ui/ui_kit.tres`. Save it as `shell/achievements_screen.tscn`.
   Add these children:

   | Node | Type | Parent | Settings |
   | --- | --- | --- | --- |
   | Dim | ColorRect | AchievementsScreen | **Layout** Full Rect, **Color** `141847` with **A** 153 (0.6) |
   | Panel | PanelContainer | AchievementsScreen | **Layout** Center, then **Offset Left/Top/Right/Bottom** -140, -84, 140, 84 |
   | Column | VBoxContainer | Panel | **Theme Overrides > Constants > Separation** 4 |
   | Heading | Label | Column | **Text** Achievements, **Horizontal Alignment** Center |
   | Scroll | ScrollContainer | Column | **Follow Focus** On, **Scrollbar > Horizontal** Disabled, **Custom Minimum Size y** 122, **Container Sizing > Vertical** Fill and **Expand** |
   | List | VBoxContainer | Scroll | **Container Sizing > Horizontal** Fill and **Expand**, **Separation** 2 |
   | Back | Button | Column | **Text** Back |

2. **The title.** Open `shell/title.tscn`. Add a **Button** named
   `Achievements` to `Menu`, between Options and Quit, with **Text**
   Achievements, and set `Menu`'s **Offset Bottom** to 77 so the column
   has room for it. Drag `shell/achievements_screen.tscn` onto `Title`
   (below `SlotPicker`) and turn its **Visible** off.

![achievements_screen.tscn in the 2D editor: Dim, Panel with Heading, Scroll and List, and Back; Scroll is selected with Follow Focus On boxed in the Inspector](../../docs/img/09/step-36.png)

![title.tscn with the new Achievements button between Options and Quit, and the AchievementsScreen instance under SlotPicker, both boxed](../../docs/img/09/step-36-title.png)

**Code:** attach a new script to `AchievementsScreen`, saved as
`shell/achievements_screen.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name AchievementsScreen
extends Control
## The achievements, opened from the title: one row for each in
## Achievements.LIST, with its badge and name. An unlocked one is in colour
## with what it was for; a locked one is grey, with a bar for how far it has
## got; a hidden one shows "???" until it unlocks. The rows are buttons, so
## the keyboard and a controller move down the list, and the list scrolls to
## follow them.

signal closed

## How tall a row is, in pixels: the 24 pixel badge and a little room.
const ROW_HEIGHT := 28.0
## How a locked row is tinted.
const LOCKED_TINT := Color(0.55, 0.55, 0.62)
## The badge a hidden achievement shows until it unlocks.
const LOCKED_REGION := Rect2(96, 24, 24, 24)
const BADGES := preload("res://assets/ui/achievements.png")

# Each achievement's row, by its id.
var _rows: Dictionary[StringName, Button] = {}
var _locked_badge := AtlasTexture.new()

@onready var _heading: Label = $Panel/Column/Heading
@onready var _scroll: ScrollContainer = $Panel/Column/Scroll
@onready var _list: VBoxContainer = $Panel/Column/Scroll/List
@onready var _back: Button = $Panel/Column/Back


func _ready() -> void:
	hide()
	_locked_badge.atlas = BADGES
	_locked_badge.region = LOCKED_REGION
	for achievement in Achievements.LIST:
		_rows[achievement.id] = _add_row(achievement)
	_back.pressed.connect(close)
	_back.mouse_entered.connect(_back.grab_focus)
	_link_focus()


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and (event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause")):
		close()
		get_viewport().set_input_as_handled()


## Shows the list as it stands now, from the top, the first row focused.
func open() -> void:
	var unlocked := 0
	for achievement in Achievements.LIST:
		_show_row(_rows[achievement.id], achievement)
		if Achievements.is_unlocked(achievement):
			unlocked += 1
	_heading.text = "Achievements  %d of %d" % [unlocked, Achievements.LIST.size()]
	show()
	_scroll.scroll_vertical = 0
	_rows[Achievements.LIST[0].id].grab_focus()


func close() -> void:
	hide()
	closed.emit()


# A row is a button, so it can take the focus, holding a line: the badge,
# then the name over either the words or a bar and a count.
func _add_row(achievement: AchievementData) -> Button:
	var row := Button.new()
	row.name = achievement.id
	row.custom_minimum_size = Vector2(0, ROW_HEIGHT)
	row.mouse_entered.connect(row.grab_focus)
	var line := HBoxContainer.new()
	line.name = "Line"
	line.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 2)
	line.add_theme_constant_override(&"separation", 4)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(line)
	var badge := TextureRect.new()
	badge.name = "Badge"
	badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(badge)
	var text := VBoxContainer.new()
	text.add_theme_constant_override(&"separation", 0)
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(text)
	var title := Label.new()
	title.name = "Title"
	text.add_child(title)
	var words := Label.new()
	words.name = "Words"
	text.add_child(words)
	var progress := HBoxContainer.new()
	progress.name = "Progress"
	text.add_child(progress)
	var bar := ProgressBar.new()
	bar.name = "Bar"
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(120, 6)
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	progress.add_child(bar)
	var count := Label.new()
	count.name = "Count"
	progress.add_child(count)
	for child in line.find_children("*", "Control", true, false):
		(child as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	_list.add_child(row)
	return row


# Fills a row in: in colour with its words once unlocked; grey with a bar
# while locked; and "???" while a hidden one is locked.
func _show_row(row: Button, achievement: AchievementData) -> void:
	var unlocked := Achievements.is_unlocked(achievement)
	var secret := achievement.hidden and not unlocked
	(row.find_child("Badge", true, false) as TextureRect).texture = _locked_badge if secret else achievement.icon
	(row.find_child("Title", true, false) as Label).text = "???" if secret else achievement.title
	var words := row.find_child("Words", true, false) as Label
	words.text = "???" if secret else achievement.description
	words.visible = unlocked or secret
	var progress := row.find_child("Progress", true, false) as Control
	progress.visible = not unlocked and not secret
	var bar := row.find_child("Bar", true, false) as ProgressBar
	bar.max_value = achievement.goal
	bar.value = Achievements.progress(achievement)
	(row.find_child("Count", true, false) as Label).text = "%d/%d" % [bar.value, achievement.goal]
	(row.find_child("Line", true, false) as Control).modulate = Color.WHITE if unlocked else LOCKED_TINT


# Down from the last row goes to Back, and from Back to the first row; up
# goes the other way. Left and right stay put.
func _link_focus() -> void:
	var items: Array[Control] = []
	for row in _rows.values():
		items.append(row)
	items.append(_back)
	for i in items.size():
		var item := items[i]
		item.focus_neighbor_top = item.get_path_to(items[i - 1])
		item.focus_neighbor_bottom = item.get_path_to(items[(i + 1) % items.size()])
		item.focus_neighbor_left = ^"."
		item.focus_neighbor_right = ^"."
```

![achievements_screen.gd in the script editor at _show_row(): "???" and the lock badge while a hidden one is locked, the words once unlocked, the bar and count while locked](../../docs/img/09/step-36-script.png)

Replace `shell/title.gd` with this. The button opens the screen, and when
it closes the focus goes back to the button, as it does after Options:

```gdscript
# SPDX-License-Identifier: MIT
extends Control
## The title screen: New Game, Continue, Options, Achievements and Quit.
## New Game and Continue pick a save slot, then open the game's first scene,
## which each game sets in Game Scene in the Inspector.

## How long the screen takes to fade to black before the game starts.
const FADE_TIME := 0.25

## The scene New Game and Continue open.
@export_file("*.tscn") var game_scene := ""

@onready var _menu: MenuButtons = $Menu
@onready var _new_game: Button = $Menu/NewGame
@onready var _continue: Button = $Menu/Continue
@onready var _options_button: Button = $Menu/Options
@onready var _achievements_button: Button = $Menu/Achievements
@onready var _quit: Button = $Menu/Quit
@onready var _options: OptionsScreen = $Options
@onready var _achievements: AchievementsScreen = $AchievementsScreen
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
	_achievements_button.pressed.connect(_achievements.open)
	_achievements.closed.connect(_menu.focus_last)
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

**Why it works:** each row is a Button with its badge and words inside,
all set to ignore the mouse, so the row itself takes the focus, the click
and the hover. `_link_focus()` gives every row a top and bottom neighbour
(the last row leads to Back, and Back to the first row), so the d-pad
never leaves the list. Follow Focus makes the ScrollContainer scroll by
itself whenever the focus moves to a row out of view: the script never
works out where to scroll.

**Checkpoint:** press **F5**.

1. The title has **Achievements** between Options and Quit. Choose it:
   the list opens with the hand on the first row. Early Bird, from step
   35's checkpoint, is in colour with "Be outside before 06:30."; the
   rest are grey, with bars like **0/20**, and Night Owl and Lucky Find
   show **???**.
2. Press **Down** (or the d-pad) again and again: the hand moves down the
   rows and the list scrolls to follow it, then reaches **Back**. Down
   once more goes back to the first row, at the top.
3. Press **Escape** (or the pad's **B**): the list closes and the hand is
   on **Achievements** again.

![The achievements screen, "Achievements 2 of 10": First Harvest and Early Bird in colour with their words, Green Thumb grey with a bar at 3/20, and a hidden one as ???](../../docs/img/09/step-36-game.png)

![The same list scrolled down to Egg Collector, focused, at 5/20, with Treasure Hunter at 4/10 and Good Neighbour at 0/3 above it](../../docs/img/09/step-36-game-down.png)

**If it goes wrong:** *pressing Down past the fourth row hides the hand,
and the list doesn't move.* The focus is moving, onto rows out of view.
Select `Scroll` and turn **Follow Focus** on.

**Solution:** [solutions/step-36/](solutions/step-36/)

## Wrap-up

### Step 37: How the art and sounds were made, and export

**Goal:** see how the lesson's art and sounds are rebuilt from their
sources, then build the game as a Windows program, `Random, Timers and
Cooldowns.exe`, and check that the built game autosaves, saves when its
window is closed, and continues from there.

**Nodes and settings:** the first half is optional and changes nothing in
your project. It runs in the course folder, the one that holds the
course's `tools/` folder and this lesson's `source/` folder. The public
copy of the course has neither, because the art and sounds aren't
released for reuse. If your copy has no `source/` folder, read the table
and go on to item 1.

The sources, in `source/` beside this README:

| File | What it is | What it makes |
| --- | --- | --- |
| `art/farmer.lua`, with `art/lib/farm_rig.lua` | A Lua script that Aseprite runs | The paper doll for the farmer and the neighbour on three pages, one sheet per layer: the body, the smock and the neighbour's dress, hair, the straw hat, and the hoe, can and seed bag; idle, walk, tilling, watering, seeding and picking up, in four facings |
| `art/hens.lua` | The same | The hen: idle, walk, peck and sit in four facings, and the cluck |
| `art/farm_tiles.lua`, `art/trees.lua` | The same | The farm's ground and walls, and the wood's trees, bushes, stumps and rocks: one layout in four seasons, so the game swaps the sheet with the season |
| `art/crops.lua`, `art/places.lua`, `art/insides.lua`, `art/props.lua` | The same | The three crops at every stage; the farmhouse, hen house, well, pond, board, church and the neighbour's house with their shadows; the three insides and their furniture; the chests, forage, lamps and their shadows |
| `art/effects.lua`, `art/strips.lua` | The same | Dust, splash, sparkle, rain, snow and the glows; Keen Eye's blue and red ramps and the day's colour strip |
| `art/hud.lua`, `art/items.lua`, `art/title_logo.lua` | The same | The clock, the weather and season icons, the tool bar and its rings, the spinning leaf, the ten badges; the item icons; the title |
| `art/course_ui.lua` | The same | Copies the course's font, menu kit, button prompts, brand glyphs, focus hand and keyboard keys into `assets/ui/` |
| `audio/*.bfxr` | Bfxr sound settings, as bfxr.net saves them | The 27 sound effects, from `sfx_achievement` to `ui_move` |
| `audio/music_farm.ceol`, `audio/sfx_rain.ceol` | Boscaceoil Blue songs | The farm music and the rain's loop |

To run the builds you need Git Bash, Aseprite (1.2.15 or later), the
Godot 4.7.2 console build (`Godot_v4.7.2-stable_win64_console.exe`),
Node.js with the Bfxr2 library, and Boscaceoil Blue 3.1.2. Copy
`tools/local.env.example` to `tools/local.env` and put the path to each
one in it; the course's own `README.md` lists them. Then, in Git Bash in
the course folder:

- `bash tools/build_art.sh projects/09-random-timers-cooldowns` prints
  one line per script, then `art ok (61 sheets)`, `make_resources: wrote
  17 resource(s)` and `starter built (144 files)`, and ends with
  `manifest updated (171 files)`.
- `bash tools/build_audio.sh projects/09-random-timers-cooldowns` prints
  a `rendered` line for each of the 27 sounds, then `exported` for
  `music_farm.wav` with `16 bars, 1693440 frames, 0 clipped` and for
  `sfx_rain.wav` with `2 bars, 211680 frames, 0 clipped`.
- `git status projects/09-random-timers-cooldowns` then lists no file in
  `assets/`: both builds wrote them all again, and nothing changed.

Now the export, in your own project:

1. **Export templates.** If you installed them for an earlier game, Godot
   still has them. If not, choose **Editor > Manage Export Templates**,
   click **Go Online** if it says it's offline, tick **Windows x86_64**
   under **Available Templates > Desktop > Windows** and click **Install
   Selected Templates**.

   ![The Export Template Manager: version 4.7.2.stable on the left; under Installed Templates, Windows x86_64 is boxed](../../docs/img/09/step-37-templates.png)
2. **A folder for the build.** In the FileSystem dock, make a folder
   named `build`.
3. **The Windows preset.** Choose **Project > Export**, click **Add...**
   and pick **Windows Desktop**. Then set:

   | Where | Setting | Value |
   | --- | --- | --- |
   | Above the tabs | **Export Path** | `build/Random, Timers and Cooldowns.exe` |
   | **Options** tab | **Binary Format > Embed PCK** | On |
   | **Resources** tab | **Filters to exclude files/folders from project** | `tests/*` |

   ![The Export dialog's Resources tab for the Windows Desktop preset: the box under "Filters to exclude files/folders from project", boxed, reads tests/*](../../docs/img/09/step-37-resources.png)
4. **Export.** Click **Export Project...**, untick **Export With Debug**
   and click **Save**.

**Code:** none.

**Why it works:** an export template is Godot's engine built without the
editor; exporting packs the game's resources beside it, and **Embed PCK**
puts them inside the `.exe`. The built game keeps its files where the
game run from the editor does, in `%APPDATA%\Godot\app_userdata\Random,
Timers and Cooldowns`, named after the project: `settings.cfg`,
`achievements.cfg` and the `saves` folder. A release build isn't a debug
build, so **Tab** (or the right stick's click) no longer fast-forwards:
`OS.is_debug_build()` is false there.

**Screenshot:** ![The Export dialog with the Windows Desktop preset: Export Path, boxed, reads build/Random, Timers and Cooldowns.exe; on the Options tab, Binary Format > Embed PCK, boxed, is On](../../docs/img/09/step-37.png)

**Checkpoint:** in Windows Explorer, open your project's `build` folder.
`Random, Timers and Cooldowns.exe` is there, a little over 100 MB. Double-click it.

1. Choose **New Game** and slot 1, keep the name, and choose **Done**
   with no seed for a random week. Play the first day, then go to bed:
   the next morning "Saving... Do not turn off" spins in the bottom left
   for two seconds.
2. Walk out and play on into the morning, then close the window with its
   **X**: the game stops, the icon spins, and two seconds later the
   window closes.
3. Double-click the game again. **Continue** is lit: choose it, then slot
   1, which shows when it was saved. The farm opens where you closed it,
   at the time on the clock when you did.

![The title's Continue list: slot 1, Farm, with the date and time it was saved, and the hand on it](../../docs/img/09/step-37-game.png)

**If it goes wrong:**

- *The Export dialog says the export templates for this platform are
  missing.* Do item 1 again.
- *Closing the window shut the game at once, with no icon.* It was
  closed on the title or after the week had ended, where there is nothing
  to save (step 34), so Continue goes back to the last save. Close it
  while you are on the farm.

**Solution:** [solutions/step-37/](solutions/step-37/)

### Step 38: Run the tests

**Goal:** copy the lesson's tests into your project and run them all on one
screen: every test should read PASS.

**Nodes and settings:**

1. In Windows Explorer, open this lesson's `starter` folder and copy its
   `tests` folder into your project folder, next to `project.godot`.
2. Switch back to Godot. The FileSystem dock now shows `tests` with ten
   files: `run_tests.gd`, `run_tests.tscn`, `run_tests_screen.gd`, the
   tests themselves, `test_part1.gd` to `test_part5.gd` and
   `test_wrapup.gd`, and `close_window.gd`, which step 34's test runs in a
   Godot of its own.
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
`test_s01_s05_main_scene_is_the_farm`, checks something a later step
replaces: from step 6 the game starts on the title, not on the farm. Many
tests check what the random rolls do rather than what you see: that one
seed always deals the same farm, that a table's weights come out in the
right shares over many draws, that the day's forage is the same whatever
happened earlier that day, and that four mornings without iron bring an
iron chest. The screen runs the tests in a second Godot with `--fixed-fps 60`:
the game's clock then moves a sixtieth of a second each frame however fast
the frames come, so a day, a cooldown and a hen's wait end at the same
frame on a fast machine and a slow one. Every test saves into
`user://test_saves`, its options and achievements too, never over your
own.

**Screenshot:** ![The test screen open in the editor: run_tests.tscn is boxed in the FileSystem dock, in the tests folder](../../docs/img/09/step-38.png)

**Checkpoint:** with `run_tests.tscn` open, press **F6** (Run Current
Scene).

- PASS lines appear one after another for about half a minute.
- At the end the top line reads **176 passed, 0 failed, 0 pending**, and
  every line is a green PASS.
- Press **Up** and **Down**, or the D-pad or the stick, to scroll. Press
  **Escape**, or **B**, to close the window.

![The test screen after the run: "176 passed, 0 failed, 0 pending" at the top, then green PASS lines ending with test_s37_no_paths_out_of_a_scene, a scroll bar on the right, and the keys along the bottom](../../docs/img/09/step-38-game.png)

**If it goes wrong:** *a red line reads `FAIL test_s24_...` or another
step's number.* The number after `test_s` is the step to look at again, and
the message says what the test expected.

**Solution:** [solutions/step-38/](solutions/step-38/)

## What you built

- **Part 1:** a game that starts, pauses and saves: a farm of
  TileMapLayers, a paper-doll farmer, the shell's menus wired to it, and
  save data of the game's own in the shell's slots.
- **Part 2:** a day on the farm: a clock that runs on `delta`, doors
  between maps, days and a calendar, dusk and lamps, a church that keeps
  its hours, a field tilled and planted with crops as Resources, a harvest
  on the bus, hens on Timers, and the fair, won or lost.
- **Part 3:** a week random but fair: a seed you type, the farm dealt into
  lots and a wood grown from noise, a stream for each day and use,
  weighted tables, the neighbour's gifts, chests with bad-luck protection,
  weather and seasons, and a screen to see the odds.
- **Part 4:** cooldowns: a `Cooldown` of your own, rings on the HUD,
  Sprint and Keen Eye with its blue and red look, and which clocks follow
  the pause and the time scale.
- **Part 5:** console-style saving: an autosave each morning with "do not
  turn off", a save when the window closes, and ten achievements with a
  screen of their own.
- **Wrap-up:** how the art and sounds are made, a Windows `.exe`, and
  tests that check every step.

Which timer, which random? Once more, with every part in it:

| You want | Use | As in |
| --- | --- | --- |
| A wait that comes round again and again, set up in the scene | a Timer node, its `wait_time` drawn again at each `timeout` | the hens (step 16) |
| One wait, in code | `await get_tree().create_timer(time).timeout` | the cluck (step 16), the saving icon (step 33) |
| A time of day that runs the same at any frame rate | `delta` added up in `_process()` | the clock (step 8) |
| A wait you can show, cut short and save | a `Cooldown` of your own, ticked by its owner | Sprint and Keen Eye (steps 28 to 32) |
| A wait that runs on in the pause, or ignores fast-forward | `create_timer()`'s `process_always` and `ignore_time_scale`, or a Process Mode of Always | the saving icon (step 33) |
| Real time, whatever the game does | `Time.get_ticks_msec()` | not for gameplay: it runs on in the pause (step 32) |
| A roll nobody needs to see again | `randf()`, `randf_range()` | the hens' wander (step 16) |
| The same week for the same seed | a seeded `RandomNumberGenerator` | the seed (step 18) |
| Rolls that don't move each other | a generator for each day and use, `rng_for(day, "stream")` | eggs, forage, chests (step 21) |
| Some outcomes more often than others | `rand_weighted()` on a table's weights | the tables (step 22) |
| Each place once, in a random order | a shuffle | the lots (step 19) |
| Clumps rather than salt and pepper | `FastNoiseLite` | the wood (step 20) |
| No long run of bad luck | count the dry days, and step in after a few | iron chests (step 27) |

## Exercises

1. **Hens in step.** In `hen.gd`, give every hen the same fixed
   `wait_time` instead of drawing it again at each `timeout`. Watch the
   yard for a minute: what has changed, and why did step 16 draw it
   again each time?
2. **Rarer iron.** Set `Game.IRON_CHANCE` to 0.05 and play a week,
   opening step 27's odds panel (**F3**) each morning: how often does
   "Mornings without iron before" reach 4, and what comes the morning
   after? Then set `PITY_DAYS` to 2: which of the two changes would a
   player notice?
3. **One stream more.** On day 2, draw one extra `randf()` from the
   day's `"forage"` stream before the forage is placed. Which rolls change
   that day, which stay the same, and what would have changed if the
   whole game drew from one generator?
4. **A thicker wood.** Change `TREE_LEVEL` in `outside.gd` to -0.3, then
   to 0.3, and the noise's `frequency` to 0.05. Does the same seed still
   give the same farm? What keeps the paths and the lots clear?
5. **An eleventh achievement.** Add "Busy Hands": use a tool 100 times.
   Report a `tools_used` count in the farm's `_on_tool_used()`, make
   `busy_hands.tres`, and add it to `Achievements.LIST`. What did the
   achievements screen need, and why?
6. **A noon autosave.** Make the farm autosave at 12:00 as well, from
   `Game.hour_changed`. Can noon come while the pause menu is open? What
   should happen if it comes after the week has ended, on the end screen?
