# 10 Dungeon Dash

**Tested with:** Godot 4.7.2 stable, Compatibility renderer, Jolt Physics,
Windows 10.

You build the course's capstone: a short dungeon run for one or two
players. The heroes go down into the Hollow Keep, three floors of rooms
laid out from the run's seed, to put an end to the Warden, the stone
guardian at the bottom. Fight what is in a room and its doors open; find
each floor's key to open the way to the stairs; break pots and open chests
for coins and hearts. Beat the Warden to win. If every hero is down at
once, the run is over. A second player joins at any time by pressing Start
on a controller of their own.

It is drawn in the HD-2D look: the heroes, enemies and props are pixel-art
sprites standing in rooms built from pixel-textured 3D blocks, seen from
an angled camera, lit by torches that throw real light and shadow, and
drawn at 320×180 and scaled up without smoothing, so the whole picture
stays pixel art.

**You will learn:** rooms painted in a GridMap from a MeshLibrary of
blocks; billboard sprites that torches light; drawing 3D at a low
resolution with 4.7's Nearest 3D scaling; fog, glow, a depth blur of your
own and light through a doorway with AreaLight3D; a camera that keeps the
pixels still; how to lay out a whole project so its parts don't reach into
each other; a Theme of your own; audio buses with a reverb send and music
that ducks under the boss; autosave with rolling backups; two players on
one screen with 4.7's device IDs; and a release build with an installer
and a Linux check.

**Before you start:** this lesson uses every core game and links back
instead of teaching again: 01 (input, paper dolls, saves), 02 (3D scenes,
materials, Jolt), 04 (shaders), 06 (the state machine), 07 (signals, the
event bus, `await`, focus), 08 (3D characters as billboards, navigation,
lights) and 09 (seeds, loot tables, cooldowns, the autosave icon and
achievements).

## How this lesson works

- **You build in your own new project,** not in this folder. Step 1 creates
  it.
- **The art, sounds and font are ready-made** in this lesson's `starter/`
  folder, with a material for every block and a SpriteFrames for every
  sprite sheet. You copy them in at step 2.
- **The menus come ready-made too.** `starter/shell/` holds the course's
  title screen, pause menu, options, controls, button prompts and save
  slots, with the earlier games taken out. This course calls it the
  *shell*. This lesson's shell is the newest: it has game 09's autosave
  with its icon, saving when you quit, and achievements. Part 1 connects it
  to this game; you write every other scene and script yourself.
- **Every step ends with a checkpoint:** what to press, and what you should
  see. Don't move on until yours matches.
- **Stuck?** Each step links to a `solutions/step-XX/` folder. That is the
  project as it should look after the step. Open it in Godot (Project
  Manager > Import) and compare it with yours.
- **3D in Godot:** positions are in metres. Y points up, and the camera
  looks along −Z, so "forward" means toward negative Z. In this dungeon −Z
  is north, at the top of the screen. One block is one metre, and every
  texture has 16 pixels a metre. Rotations in the Inspector are in degrees.

## Part 1: a game that starts, pauses and saves

### Step 1: Create your project

**Goal:** make a new Godot project with this course's display settings, the
Jolt physics engine, and a first 3D scene that prints a message when the
game starts.

**Nodes and settings:**

1. Open Godot 4.7.2. In the Project Manager, click **Create** and fill in:
   - **Project Name:** `Dungeon Dash`. Godot names the project's folder
     after it: `dungeon-dash`.
   - **Project Path:** where that folder goes. Click **Browse**, pick a
     folder of your own, such as **Documents**, and leave **Create Folder**
     on.
   - **Renderer:** Compatibility

   Leave **Edit Now** ticked and click **Create**.

   ![The Create New Project dialog: Project Name reads Dungeon Dash; Project Path ends in dungeon-dash, with Create Folder on and a green tick; Compatibility is chosen under Renderer. All three are boxed](../../docs/img/10/step-01-create.png)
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
   | Physics > 3D > Physics Engine (`physics_engine`) | Jolt Physics |

   These are game 08's settings.
3. Still in Project Settings, open the **Import Defaults** tab. Set
   **Importer** to **Texture2D**, set **Detect 3D > Compress To** to
   **Disabled**, and click **Save** at the bottom. Do this before step 2
   copies the pictures in: it applies to pictures imported after it.

   ![The Import Defaults tab of Project Settings: Importer reads Texture2D, Detect 3D > Compress To reads Disabled, and the Save button at the bottom; all three are boxed](../../docs/img/10/step-01-import-defaults.png)

   Godot says at the bottom of the window that the engine change needs a
   restart: click **Save & Restart**. The editor closes and opens the
   project again.
4. In the **FileSystem** dock, right-click `res://`, choose **Create New >
   Folder...** and make a folder named `scenes`. Make a second folder named
   `scripts`.
5. Choose **Scene > New Scene**. In the Scene dock, click **3D Scene**.
   Double-click the new `Node3D` and rename it `Dungeon`.
6. Press **Ctrl+S** and save the scene as `res://scenes/dungeon.tscn`.
7. Right-click `Dungeon` and choose **Attach Script**. Set **Template** to
   **Object: Empty** and **Path** to `res://scripts/dungeon.gd`, then click
   **Create**.

**Code:** replace everything in `scripts/dungeon.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The dungeon: the scene the game plays in. For now it only says that the
## project runs.


func _ready() -> void:
	print("Dungeon Dash ready")
```

**Why it works:** the menus and the HUD draw at 320×180 and are scaled up
into the 1280×720 window in whole steps, so their pixels stay square and
sharp. For now 3D is drawn at the window's full size; step 5 draws it at
320×180 too, which is what gives the HD-2D look. **Physics Engine** picks
the code that moves every body and answers every ray: Jolt is the one this
lesson uses, and the default would leave the choice to Godot, so name it.
Godot imports pictures lossless, but the first time the editor draws one on
a 3D object it re-imports it as **VRAM Compressed**, a format graphics cards
read quickly that stores each 4×4 block of pixels as shades between two
colours: faces turn grey and edges smear. **Compress To: Disabled** keeps
every picture as drawn.

**Screenshot:** ![Project Settings on the General tab with Advanced Settings on and Physics > 3D selected; Physics Engine, set to Jolt Physics, is boxed](../../docs/img/10/step-01.png)

The six Display settings and the texture filter are in the same places as
in game 08; this picture shows the physics engine. A circular arrow next to
a setting means it has been changed; click the arrow to put the default
back.

**Checkpoint:** press **F5**. The first time, Godot asks which scene to run:
click **Select Current**. A 1280×720 window opens, empty and grey, because
the scene has nothing to show yet. The **Output** panel at the bottom of the
editor shows `Dungeon Dash ready`. Close the window.

**If it goes wrong:** *Physics Engine still reads DEFAULT after the
restart.* You closed Project Settings before clicking **Save & Restart**, so
the editor never restarted. Set it again and click **Save & Restart**.

**Solution:** [solutions/step-01/](solutions/step-01/)

### Step 2: Copy the starter files

**Goal:** bring in the lesson's art, sounds, font, block materials and
SpriteFrames, and the course shell, then show the shell's title screen
with this game's logo, music and focus hand.

**Nodes and settings:**

1. In Windows Explorer, open this lesson's `starter` folder. Copy its
   `assets` and `shell` folders into your project folder, next to
   `project.godot`. Don't copy `starter` itself: it holds a `.gdignore`
   file, which makes Godot skip the folder it is in.
2. Switch back to Godot. It imports the new files, which takes a few
   seconds. The FileSystem dock now shows `assets` and `shell`.
3. Make the two songs loop. In the FileSystem dock, select
   `assets/audio/music_dungeon.wav`, then click the **Import** tab beside
   the **Scene** tab. Set **Loop Mode** to **Forward** and click
   **Reimport** at the bottom of the dock. Do the same for
   `music_boss.wav`. Leave the sounds as they are.
4. Open **Project > Project Settings**. Set **Audio > Buses > Default Bus
   Layout** (`default_bus_layout`) to `res://shell/default_bus_layout.tres`:
   click the folder icon at the end of the field and pick the file. This
   gives the game the Music and SFX buses the shell's volume sliders use.
5. Click the **Globals** tab, then **Autoload**. Add the shell's six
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
   | `Achievements` | `res://shell/achievements.gd` |

   Leave **Enable** ticked on all six. Close Project Settings.
6. Double-click `shell/title.tscn` to open it. Select the `Music` node.
   Drag `assets/audio/music_dungeon.wav` from the FileSystem dock onto
   **Stream** in the Inspector. Press **Ctrl+S**.

**Code:** none in this step. Read `shell/saves.gd` once: it is game 01's
save code with the game taken out, and step 8 builds on it.

**Why it works:** an autoload is a script or scene that Godot starts before
any other scene and keeps running between scenes, so every scene can reach
it by its name, such as `Settings` or `Saves`. The shell's menus use the
six of them, so they work as soon as the autoloads are registered.
`Achievements` is game 09's: this shell's title has an Achievements button,
which it hides while the game's list of achievements is empty, as it is
until step 28. Each song is cut to exactly one loop, so with **Loop Mode**
Forward it starts again with no gap. The import settings live in a
`.import` file Godot writes beside each file, and `starter/` holds none,
so the songs come in with **Detect From WAV**, which plays them once:
their files mark no loop. The sounds keep it, as they should. In
`assets/art`, each `block_<piece>_<floor>.tres` is a material for one
block in one floor's colours, and the other `.tres` files are
SpriteFrames, one for each paper-doll layer (a body, a tunic, a hair, a
helm, a sword) and for the enemies, the torches and the effects, holding
every animation: step 4 builds blocks from the materials, and step 6
stacks the hero's layers.

**Screenshot:** ![Project Settings on the Globals tab, Autoload section: Settings, Prompts, Toast, Saves, FocusCursor and Achievements are listed in that order with their paths under res://shell and Enable ticked; the six rows are boxed](../../docs/img/10/step-02.png)

**Checkpoint:**

1. Open `shell/title.tscn` and press **F6** (Run Current Scene). The title
   screen shows the Dungeon Dash logo and the dungeon's music plays. A
   white hand points at **New Game**. Press **Down** and **Up**: the hand
   moves between the buttons with a tick. There is no Achievements button
   yet.
2. Choose **Options**, then **Controls**. The list is empty: you make this
   game's actions in the next step. Press **Escape** twice, then choose
   **Quit**.

![The title screen: the Dungeon Dash logo, with a sword standing in place of the space, over New Game (in focus, with a white hand pointing at it), Continue (greyed out), Options and Quit](../../docs/img/10/step-02-game.png)

**If it goes wrong:**

- *Running the title screen stops on an error such as
  `Identifier "Achievements" not declared`.* An autoload is missing or
  misnamed. Check the six names in **Globals > Autoload** against the
  table: they must match exactly.
- *The music plays once and stops.* Loop Mode isn't set: do item 3 again and
  click **Reimport**.

**Solution:** [solutions/step-02/](solutions/step-02/)

### Step 3: Actions in the Input Map

**Goal:** make the eight actions this game uses, each with a keyboard and a
controller binding, list them in the shell's Controls screen so the player
can bind them again, and add the three fixed actions the shell's on-screen
keyboard types with.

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
   | `dodge` | K, Shift | the bottom face button (Joypad Button 0) |
   | `interact` | E | the right face button (Joypad Button 1) |
   | `pause` | Escape | Start (Joypad Button 6) |
   | `text_delete` | Backspace | the left shoulder (Joypad Button 9) |
   | `text_space` | Space | the right shoulder (Joypad Button 10) |
   | `text_done` | Enter, Kp Enter | Start (Joypad Button 6) |

   Godot names controller buttons by where they are, not by the letter or
   shape printed on them: button 0 is the bottom face button on every
   controller. `interact` opens chests and doors and, in Part 6, helps a
   partner back up. The last three are the on-screen keyboard's: they only
   work while the keyboard is open, so they may share keys and buttons with
   the game's actions. A second player joins by pressing `pause` on a
   controller nobody is using (step 35), so there is no join action.
2. Set **Deadzone** to `0.25` on the four move actions, so that a stick
   resting a little off centre doesn't walk the hero. Leave the others at
   `0.2`. Close Project Settings.
3. Open `shell/settings.gd`. Near the top, `REMAPPABLE` is an empty list:
   `{}`. Replace that line with the eight actions below, each with the name
   the Controls screen shows for it. The rest of the file stays as it is.
   The three `text_` actions stay out of the list: the keyboard's keys are
   fixed.

**Code:** in `shell/settings.gd`, `REMAPPABLE` now reads as below. The whole
file is in the box after it, for comparing with yours.

```text
const REMAPPABLE: Dictionary[StringName, String] = {
	&"move_left": "Move left",
	&"move_right": "Move right",
	&"move_up": "Move up",
	&"move_down": "Move down",
	&"attack": "Attack",
	&"dodge": "Dodge",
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
	&"dodge": "Dodge",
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

**Why it works:** the game asks for actions by name, `attack` or `dodge`,
and never for a key, so the player can bind any key or button to them in
Options and the game doesn't change. `Settings` saves those bindings in
`user://settings.cfg` and puts them back each time the game starts. The
Controls screen lists `REMAPPABLE` in its order, with its names.

**Screenshot:** ![Project Settings, Input Map tab: move_left, move_right, move_up, move_down, attack, dodge, interact, pause, text_delete, text_space and text_done, each row boxed, with their keys and controller inputs under them](../../docs/img/10/step-03.png)

**Checkpoint:** run `shell/title.tscn` with **F6**. Choose **Options**, then
**Controls**. The eight actions are listed with their keys. Pick
**Attack**, press **L**: it now reads L. Choose **Reset to defaults**: it
reads J, Space again. Do the same with a controller if you have one: the
list shows its buttons once you press one.

![The Controls screen listing Move left, Move right, Move up, Move down, Attack, Dodge and Interact with their keys and controller buttons; the hand points at Move left's keys](../../docs/img/10/step-03-game.png)

**If it goes wrong:** *An action is missing from the Controls screen.* Its
name in `REMAPPABLE` doesn't match the Input Map's exactly: `attack`, not
`Attack` or `attack `.

**Solution:** [solutions/step-03/](solutions/step-03/)

### Step 4: Blocks and a MeshLibrary

**Goal:** make a scene of the thirteen Cellars blocks, each a 1 m box with
its material and a collision box, and export it as the MeshLibrary that
step 5's GridMap paints rooms with.

**Nodes and settings:**

1. Choose **Scene > New Scene**, click **3D Scene**, and rename the root
   `Blocks`. Save it as `res://scenes/blocks.tscn`.
2. Add a child to `Blocks`: a **MeshInstance3D**, named `floor_a`. In the
   Inspector, click **Mesh** and choose **New BoxMesh**; its size stays
   1 × 1 × 1. Unfold **Surface Material Override** and drag
   `assets/art/block_floor_a_cellars.tres` from the FileSystem dock onto
   slot **0**.
3. Add a child to `floor_a`: a **StaticBody3D**. Add a child to that: a
   **CollisionShape3D**, and set its **Shape** to **New BoxShape3D**. Its
   size is 1 × 1 × 1 too, the size of the block.
4. Select `floor_a` and press **Ctrl+D** to duplicate it, with its body and
   shape. Rename the copy, set its **Position**, and drag its own material
   onto its **Surface Material Override** slot 0. Do this until there are
   thirteen blocks:

   | Block | Material in `assets/art/` | Position (x, y, z) |
   | --- | --- | --- |
   | `floor_a` | `block_floor_a_cellars.tres` | 0, 0, 0 |
   | `floor_b` | `block_floor_b_cellars.tres` | 2, 0, 0 |
   | `floor_c` | `block_floor_c_cellars.tres` | 4, 0, 0 |
   | `floor_cracked` | `block_floor_cracked_cellars.tres` | 6, 0, 0 |
   | `wall` | `block_wall_cellars.tres` | 8, 0, 0 |
   | `wall_b` | `block_wall_b_cellars.tres` | 0, 0, 2 |
   | `pillar` | `block_pillar_cellars.tres` | 2, 0, 2 |
   | `pillar_lo` | `block_pillar_lo_cellars.tres` | 4, 0, 2 |
   | `pillar_hi` | `block_pillar_hi_cellars.tres` | 6, 0, 2 |
   | `door_frame_l` | `block_door_frame_l_cellars.tres` | 8, 0, 2 |
   | `door_frame_r` | `block_door_frame_r_cellars.tres` | 0, 0, 4 |
   | `stairs` | `block_stairs_cellars.tres` | 2, 0, 4 |
   | `water` | `block_water_cellars.tres` | 4, 0, 4 |

   The copies share one BoxMesh and one BoxShape3D, which is fine: only
   the override material differs, and it belongs to each node. The
   positions only keep the blocks apart while you look at them.
5. Select `water/StaticBody3D/CollisionShape3D` and set its **Position**
   to (0, 1, 0). The water's box now floats one block above the water: an
   invisible wall, so nothing walks into it. Press **Ctrl+S**.
6. With `blocks.tscn` the open tab, choose **Scene > Export As >
   MeshLibrary...**. Pick the `scenes` folder, name the file
   `block_library.tres`, leave **Merge With Existing** ticked and **Apply
   MeshInstance Transforms** unticked, and click **Save**.

   ![The Export Mesh Library dialog in res://scenes with the file name block_library.tres; Merge With Existing is ticked and Apply MeshInstance Transforms unticked, both boxed](../../docs/img/10/step-04-export.png)

**Code:** none in this step.

**Why it works:** a GridMap places *items* from a MeshLibrary, one per
cell, and each item is a mesh, its collision shapes and a small preview
picture. Export As reads every MeshInstance3D in the open scene:
the node's name becomes the item's name, its override material is baked
into the item's own copy of the mesh, and the boxes under its StaticBody3D
become the item's shapes, offsets included. With **Apply MeshInstance
Transforms** off, the blocks' positions are left behind, so every item sits
in the middle of its cell. **Merge With Existing** keeps each item's number
when you export again after a change, so rooms you have painted keep their
blocks. The materials are the starter's: 16 pixels a metre on every face,
with the **Nearest** filter, so the pixels stay square.

**Screenshot:** ![The blocks scene in the 3D view: thirteen pixel-textured stone blocks in three rows (floors, walls, pillars, door frames, stairs and water); water/StaticBody3D/CollisionShape3D is selected and boxed in the Scene dock, its box outline floating one block above the water, and its Position of 0, 1, 0 m is boxed in the Inspector](../../docs/img/10/step-04.png)

**Checkpoint:** look at the 3D view: the thirteen blocks stand in three
rows, each with its own Cellars texture, and the water's collision box is
drawn one block above it. The FileSystem dock shows
`scenes/block_library.tres`.

**If it goes wrong:** *Every block shows `floor_a`'s texture.* You set the
material on the BoxMesh (**Mesh > Material**), which all the copies share,
instead of on each node's **Surface Material Override**. Clear the
BoxMesh's **Material**, set the override on each block, and export again.

**Solution:** [solutions/step-04/](solutions/step-04/)

### Step 5: A room and the HD-2D camera

**Goal:** paint the first room in a GridMap with the blocks from step 4,
look down on it with the HD-2D camera, and draw the 3D at 320×180, scaled
up with Nearest so every block stays pixel art.

**Nodes and settings:**

1. Choose **Scene > New Scene**, click **3D Scene**, rename the root `Room`
   and save it as `res://scenes/room.tscn`. Add a child: a **GridMap**,
   named `Blocks`. In the Inspector, drag `scenes/block_library.tres` onto
   **Mesh Library**, and set **Cell > Size** to (1, 1, 1): one block a
   metre. The default of 2 m would leave a gap round every block.
2. With `Blocks` selected, the **GridMap** panel opens at the bottom of the
   editor, with the thirteen blocks in its palette. Click a block in the
   palette, choose the **Paint** tool (the brush, or **E**), and click or
   drag in the 3D view to place it; **Erase** (**W**) takes blocks away.
   The number box beside the tools (**Change Grid Floor**) is the level
   you paint on. **Top View**, in the menu at the 3D view's top left (it
   reads **Perspective**), makes painting a floor easier. In this lesson a cell is
   (x, level, z): x grows to the right along the red line, z toward you
   along the blue line, and they cross at the corner of cell (0, 0).

   ![The room open in the editor: the GridMap panel at the bottom with the Paint tool boxed, the floor box set to -1 and boxed, and floor_a picked in the palette; the 3D view shows the room's floor and walls on the editor's grid](../../docs/img/10/step-05.png)
3. Paint the room, 13 cells wide (x 0 to 12) and 9 deep (z 0 to 8):

   - **Level -1, the floor:** `floor_a` in every cell, then a few
     `floor_b`, `floor_c` and `floor_cracked` over it, wherever you like
     (painting over a block replaces it). Add one more `floor_a` at (6, -1,
     -1), in front of the doorway. A floor on level -1 has its top at
     height 0, where everything will stand.
   - **Level 0:** walls all round, as below. `W` is `wall`, `L` and `R`
     are `door_frame_l` and `door_frame_r`, `P` is `pillar_lo`, and `.` is
     left empty.

     ```text
           x: 0 1 2 3 4 5 6 7 8 9 10 11 12
     z 0      W W W W W L . R W W W  W  W
     z 1      W . . . . . . . . . .  .  W
     z 2      W . . P . . . . . P .  .  W
     z 3..7   W . . . . . . . . . .  .  W
     z 8      W W W W W W W W W W W  W  W
     ```

   - **Level 1:** the same north row (`wall_b` at x 2 and 10 for a change,
     the frames at 5 and 7, x 6 empty), `wall` at x 0 and x 12 for z 1 to
     7, and `pillar_hi` on top of each `pillar_lo`. Nothing on the south
     row.
   - **Level 2:** `wall` along the north row, x 0 to 12, x 6 included: it
     closes the doorway's top.
   - **Behind the doorway:** `wall` at (6, 0, -2), (6, 1, -2) and
     (6, 2, -2), so the doorway is a dark niche until Part 4 opens it.

   The north wall is three blocks high, the sides two, the south one: the
   camera looks from the south, and a low south wall never hides the hero.
   Press **Ctrl+S**.
4. Open `dungeon.tscn` and drag `scenes/room.tscn` from the FileSystem dock
   onto `Dungeon`: an instance named `Room`. Add these children to
   `Dungeon`:

   | Node | Type | Properties |
   | --- | --- | --- |
   | `Camera` | Camera3D | **Position** (6.5, 15, 30.481), **Rotation** (-30, 0, 0), **Fov** 20 |
   | `Moon` | DirectionalLight3D | **Rotation** (-50, 30, 0), **Color** `bfccff`, **Energy** 0.6, **Shadow > Enabled** on |
   | `Environment` | WorldEnvironment | **Environment:** New Environment; **Background > Mode** Custom Color, **Color** `08050d`; **Ambient Light > Source** Color, **Color** `737399`, **Energy** 0.5 |

   The camera's position is the middle of the room's floor, (6.5, 0, 4.5),
   plus (0, 15, 25.981): 30 m back along a line 30° below level.
5. Open **Project > Project Settings** with **Advanced Settings** on and set
   **Rendering > Scaling 3D > Mode** (`scaling_3d/mode`) to **Nearest** and
   **Scale** (`scaling_3d/scale`) to 0.25.

**Code:** replace everything in `scripts/dungeon.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The dungeon: the scene the game plays in. It draws its 3D at the menus'
## pixel size, so the blocks are pixel art like everything else.


func _ready() -> void:
	print("Dungeon Dash ready")
	get_window().size_changed.connect(_fit_pixels)
	_fit_pixels()


# The window shows the 320x180 menus scaled up a whole number of times: 4 in
# a 1280x720 window, 6 at 1920x1080. Drawing the 3D at one over that keeps
# one 3D pixel the size of one menu pixel at any window size.
func _fit_pixels() -> void:
	var factor := get_window().get_stretch_transform().x.x
	get_viewport().scaling_3d_scale = 1.0 / factor
```

**Why it works:** a GridMap keeps one item number in each cell and draws
the cells in batches, with the items' collision boxes joined into a few
solid bodies, so a room of two hundred blocks costs little. The camera is
the course's HD-2D camera from game 08: 30° down and 30 m away through a
narrow 20° lens, which flattens the perspective until near and far blocks
are almost the same size, as in hand-drawn pixel art, while the light and
shadows stay 3D. **Scaling 3D** draws the 3D at a quarter of the 1280×720
window, 320×180, and **Nearest** scales it back up without smoothing, so
every 3D pixel is a 4×4 square, the size of a menu pixel. At 30 m the
camera sees about 17 pixels a metre, close to the textures' 16, so a block's
pixels and the screen's line up almost one for one. `_fit_pixels()` keeps
that true at other window sizes: full screen at 1920×1080 scales the menus
6 times, and the 3D is then drawn at one sixth.

**Checkpoint:** press **F5**. The room fills the window, seen from the
south: the high north wall with its doorway, the two pillars, the low south
wall in front, every edge and texture made of square pixels. Look at the
slanted side walls: their edges step in whole pixels.

![The room as the game draws it at 320×180: a stone room seen from the south at a slant, the north wall three blocks high with a dark doorway between two door frames, two pillars casting long shadows, side walls two blocks high and a one-block south wall in front, all in chunky square pixels](../../docs/img/10/step-05-game.png)

Now try the other way to get the same look. In Project Settings, set
**Display > Window > Stretch > Mode** to **viewport** and press **F5**
again: the room looks the same, because now the whole game, menus too, is
drawn at 320×180. That costs the menus their smooth motion
(the focus hand would jump in 4-pixel steps) and leaves black bars round
the picture in a window that isn't a whole number of 320×180s. Set **Mode**
back to **canvas_items**: this lesson keeps the 3D-only scaling. For
comparison, this is the room with neither, the 3D drawn at the window's
full 1280×720:

![The same room drawn at the full 1280×720: the textures are as blocky, but the blocks' edges and the slanted side walls step in finer, uneven pixels than the textures' own](../../docs/img/10/step-05-game-full-size.png)

**If it goes wrong:** *The blocks stand apart with a gap between each.*
**Cell > Size** on `Blocks` is still the default 2 m. Set it to 1, 1, 1:
the painted cells close up.

**Solution:** [solutions/step-05/](solutions/step-05/)

### Step 6: The hero as billboards

**Goal:** stand the hero in the room as a paper doll of flat pictures that
always face the camera, and walk them in eight directions until a wall
stops them.

**Nodes and settings:**

1. Open **Project > Project Settings**, go to **Layer Names > 3D Physics**
   and name **Layer 1** `world` and **Layer 2** `heroes`. The room's
   GridMap is already on layer 1.
2. Choose **Scene > New Scene**, click **Other Node**, pick
   **CharacterBody3D**, rename it `Hero` and save it as
   `res://scenes/hero.tscn`. In the Inspector, under
   **CollisionObject3D > Collision**, tick only **2** in **Layer** and only
   **1** in **Mask**: the hero is a hero, and bumps into the world.
3. Add these children to `Hero`:

   | Node | Type | Properties |
   | --- | --- | --- |
   | `Shape` | CollisionShape3D | **Shape:** New CapsuleShape3D, **Radius** 0.3, **Height** 1.6; **Position** (0, 0.8, 0) |
   | `Shadow` | Sprite3D | **Texture** `assets/art/dungeon_shadows.png`; **Region > Enabled** on, **Rect** (64, 48, 64, 48); **Pixel Size** 0.0625; **Modulate** `ffffff99`; **Flags > Texture Filter** Nearest; **Position** (0, 0.02, 0), **Rotation** (-90, 0, 0); **Cast Shadow** Off; **Sorting > Offset** -1 |
   | `Doll` | Node3D | **Scale** (1, 1.155, 1) |

   The shadow's region is the middle-sized navy blob, the dark set made
   for deep shade. Turned -90° about X it lies flat, 2 cm above the floor.
4. Add an **AnimatedSprite3D** as a child of `Doll`, named `Body`, and set:

   - **Sprite Frames:** `assets/art/char_hero_0bas_body_v01.tres`, and
     **Animation** `idle_down`
   - **Offset** (0, 11): the feet are 11 pixels below the middle of each
     64-pixel frame, and this lifts them onto the floor
   - **Pixel Size** 0.0625: 16 pixels a metre, as the blocks
   - **Flags > Billboard** Y-Billboard, **Shaded** on, **Alpha Cut**
     Opaque Pre-Pass, **Texture Filter** Nearest
   - **Cast Shadow** Off

   ![The hero scene in the editor: Hero with Shape, Shadow and Doll, Doll holding Body, Outfit, Hair, Helm and Sword; Body is boxed and the Inspector boxes its Sprite Frames, Offset (0, 11), Pixel Size 0.0625, Billboard Y-Billboard, Shaded on and Alpha Cut Opaque Pre-Pass](../../docs/img/10/step-06.png)
5. Select `Body` and press **Ctrl+D** four times. Rename the copies and
   change only their **Sprite Frames** and **Sorting > Offset**, so each
   layer draws over the one before:

   | Layer | Sprite Frames | Sorting Offset |
   | --- | --- | --- |
   | `Body` | `char_hero_0bas_body_v01.tres` | 0 |
   | `Outfit` | `char_hero_1out_tunc_v01.tres` | 0.01 |
   | `Hair` | `char_hero_4har_crop_v01.tres` | 0.02 |
   | `Helm` | `char_hero_5hat_helm_v01.tres` | 0.03 |
   | `Sword` | `char_hero_6tla_swrd_v01.tres` | 0.04 |

   ![The Sword layer selected: the Inspector boxes Cast Shadow Off and Sorting Offset 0.04](../../docs/img/10/step-06-sorting.png)
6. Right-click `Doll`, choose **Attach Script**, and save it as
   `res://scripts/doll.gd` with the code below. Then attach
   `res://scripts/hero.gd` to `Hero` the same way. Write `doll.gd` first:
   `hero.gd` names its `Doll` type.
7. Open `dungeon.tscn` and drag `scenes/hero.tscn` onto `Dungeon`: an
   instance named `Hero`. Set its **Position** to (6.5, 0, 5.5), on the
   floor just below the room's middle.

**Code:** `scripts/doll.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Doll
extends Node3D
## A paper doll in the 3D dungeon. Its children are AnimatedSprite3D layers,
## one per picture (body, tunic, hair, helm, sword), each a billboard that
## turns to face the camera. The doll plays one animation on every layer at
## once, and picks the facing row (down, up, right or left) from where it is
## heading and where the camera looks.

## What the doll is doing, as the animations are named before the facing:
## "idle" and "walk" now, the attacks, the dodge, "hurt" and "down" later.
var action := "idle"
## The way the doll faces in the world, along the ground.
var heading := Vector3.BACK
## The facing row on screen: "down", "up", "right" or "left".
var facing := "down"

var _layers: Array[AnimatedSprite3D] = []
var _playing := &""


func _ready() -> void:
	for child in get_children():
		if child is AnimatedSprite3D:
			_layers.append(child as AnimatedSprite3D)
	_show()


func _process(_delta: float) -> void:
	_show()


## The facing row for a heading, seen by a camera with this basis. Across the
## screen wins a tie, so a diagonal shows the side.
static func facing_for(direction: Vector3, view: Basis) -> String:
	var right := Vector3(view.x.x, 0.0, view.x.z).normalized()
	var forward := Vector3(-view.z.x, 0.0, -view.z.z).normalized()
	var across := direction.dot(right)
	var along := direction.dot(forward)
	if absf(across) >= absf(along):
		return "right" if across > 0.0 else "left"
	return "up" if along > 0.0 else "down"


# Plays action_facing on every layer. A new facing for the same action keeps
# the frame it was on, so turning doesn't restart a step.
func _show() -> void:
	var camera := get_viewport().get_camera_3d()
	if camera != null and heading.length_squared() > 0.0:
		facing = facing_for(heading, camera.global_basis)
	var animation := StringName("%s_%s" % [action, facing])
	if animation == _playing:
		return
	var same_action := _playing.begins_with(action + "_")
	_playing = animation
	for layer in _layers:
		if layer.sprite_frames == null or not layer.sprite_frames.has_animation(animation):
			continue
		var frame := layer.frame
		var progress := layer.frame_progress
		layer.play(animation)
		if same_action:
			layer.set_frame_and_progress(frame, progress)
```

`scripts/hero.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends CharacterBody3D
## The hero. They walk the way the stick or keys point, in eight directions,
## as the camera sees it: up walks away from the camera.

## Walking speed, in metres a second.
@export var speed := 3.0

@onready var _doll: Doll = $Doll


func _physics_process(delta: float) -> void:
	var input := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	var direction := _from_camera(input)
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * delta
	move_and_slide()
	if direction.is_zero_approx():
		_doll.action = "idle"
	else:
		_doll.action = "walk"
		_doll.heading = direction


# A direction on the ground for the stick's or keys' input, as the camera sees
# it: (0, -1), up, is away from the camera.
func _from_camera(input: Vector2) -> Vector3:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return Vector3(input.x, 0.0, input.y)
	var view := camera.global_basis
	var right := Vector3(view.x.x, 0.0, view.x.z).normalized()
	var back := Vector3(view.z.x, 0.0, view.z.z).normalized()
	return right * input.x + back * input.y
```

**Why it works:** a Y-billboard turns each picture about the up axis to
face the camera but keeps it standing upright, so the feet stay on the
floor while the picture faces you. A camera looking 30° down sees an
upright picture shortened to cos 30°, 0.866 of its height; the Doll's
Y scale of 1.155 (1 / 0.866) gives it back. **Alpha Cut Opaque Pre-Pass**
first writes each layer's solid pixels into the depth buffer, then paints
the layers in **Sorting Offset** order: the helm lands over the hair, and
the hero is in the depth buffer, where step 11's blur will look for them.
`facing_for()` measures the heading along the camera's right and forward
directions on the ground; whichever is longer picks the row, and a tie
goes to the side, so a diagonal shows the side.

**Checkpoint:** press **F5**. The hero stands below the room's middle on a
dark blob of shadow. Walk with **WASD**, the arrow keys or the left stick:
up walks away from the camera and shows the hero's back, down shows the
face, and up and right together walk the diagonal at the same speed and
show the side. Let go and the hero stands facing the last way they walked.
Walk up into the north wall: the hero stops against it.

![The hero in the room, in chunky pixels: a red-tunicked figure in a steel helm, sword in hand, walking right toward the right-hand pillar, with a navy blob of shadow under their feet](../../docs/img/10/step-06-game.png)

**If it goes wrong:** *One layer floats beside or below the others, or is
far too small.* That copy has a different **Offset** or **Pixel Size**
(a new AnimatedSprite3D starts at 0.01). Select each layer in turn and
check it has **Offset** (0, 11) and **Pixel Size** 0.0625; duplicating a
finished `Body` keeps them all the same.

**Solution:** [solutions/step-06/](solutions/step-06/)

### Step 7: Title, pause and the dungeon

**Goal:** start the game from the shell's title screen, pause it with the
shell's pause menu, and save from there with the game's own spinner.

**Nodes and settings:**

1. Open `shell/title.tscn`, select `Title` and set **Game Scene** in the
   Inspector to `res://scenes/dungeon.tscn`. Save.

   ![The 2D editor with title.tscn open: the title screen in the view, and in the Inspector Title's Game Scene boxed, its path cut short to res://scene](../../docs/img/10/step-07.png)
2. Open **Project > Project Settings**. Set **Application > Run > Main
   Scene** (`main_scene`) to `res://shell/title.tscn`.
3. Open `dungeon.tscn`. Drag `shell/pause_menu.tscn` and
   `shell/end_screen.tscn` onto `Dungeon`; they are named `PauseMenu` and
   `EndScreen`. The end screen hides itself when the game starts. Add an
   **AudioStreamPlayer** named `Music`: **Stream** `music_dungeon.wav`,
   **Autoplay** on, **Bus** `Music`. Save.

   ![dungeon.tscn: PauseMenu, EndScreen and Music boxed in the Scene dock, and Music's Stream music_dungeon.wav, Autoplay on and Bus Music boxed in the Inspector](../../docs/img/10/step-07-dungeon.png)

**Code:** none in this step.

**Why it works:** New Game picks a slot, and the shell's keyboard asks for a
name for the save before the title opens **Game Scene**. Pausing the tree
stops every node whose **Process Mode** is Inherit, the default: the hero
stops mid-step. The pause menu's Process Mode is Always, so it alone keeps
working. **Save** calls `Saves.autosave()`, which puts up the shell's
saving icon before it writes the slot; the icon plays
`assets/ui/autosave.tres`, the game's own spinning ember from the starter.
The `Achievements` autoload from step 2 has an empty list, so the title
keeps its **Achievements** button hidden until step 28 fills it.

**Checkpoint:** press **F5**.

1. Choose **New Game**, then **Slot 1**: the keyboard asks you to name the
   save. Type a name and choose **Done**. The dungeon opens with its music.
2. Press **Escape** (or **Start**) while the hero walks: the pause menu
   opens and they stop. Choose **Resume**: they walk on.
3. Pause again and choose **Save**. The ember spins at the bottom left
   beside "Saving... Do not turn off" for two seconds, and the menu's
   heading then reads **Saved**.
4. Choose **Return to Title**. **Continue** can be chosen now: slot 1 has
   a save.

![The pause menu over the dimmed dungeon: Paused, with Resume, Options, Save and Return to Title, and the focus hand at Resume](../../docs/img/10/step-07-game-pause.png)

![The pause menu after Save: the ember spinner and "Saving... Do not turn off" at the bottom left of the screen](../../docs/img/10/step-07-game-saving.png)

**If it goes wrong:** *New Game shows "No game scene yet: set Game Scene on
Title".* Title's **Game Scene** is empty: do item 1 again, and save
`title.tscn`.

**Solution:** [solutions/step-07/](solutions/step-07/)

### Step 8: Save data for this game

**Goal:** decide what a save holds for this game: the run's seed, the floor
and the room, the hero's hearts, coins and keys, and where they stand; and
put the hero back there on Continue.

**Nodes and settings:**

1. Make a script on its own at `res://scripts/game.gd` that inherits
   `Node` (in the FileSystem dock, right-click `scripts`, **Create New >
   Script...**).
2. In **Project > Project Settings > Globals > Autoload**, click
   **Select Script/Scene**, pick it and click **Open**, as in step 2: it
   joins the list as `Game`, below `Achievements`.

**Code:** replace `scripts/game.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the run's seed, the
## floor and the room the hero is in, the hero's hearts, coins and keys, and
## where they stand. An autoload, reached as Game.

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## Full health in half hearts: three hearts of two halves each.
const MAX_HEARTS := 6
## The room a floor starts in, on the floor's 5 x 5 grid of rooms: the middle.
const START_ROOM := [2, 2]


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: no seed yet, floor 1, the middle room, full hearts, empty
	# pockets, and the hero where the room puts them ("spot" empty), facing
	# the camera.
	Saves.defaults = {"seed": 0, "floor": 1, "room": START_ROOM, "hearts": MAX_HEARTS,
			"coins": 0, "keys": 0, "spot": [], "heading": [0.0, 1.0]}


## The run's seed: the same seed, the same floors.
func run_seed() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("seed", 0))


## The floor the hero is on: 1 the Cellars, 2 the Flooded Halls, 3 the Ember
## Vault.
func floor_number() -> int:
	return int(Saves.state.get("floor", 1))


## The room the hero is in, on the floor's 5 x 5 grid of rooms.
func room() -> Vector2i:
	var at: Array = Saves.state.get("room", START_ROOM)
	return Vector2i(int(at[0]), int(at[1]))


## The hero's health in half hearts, 0 to MAX_HEARTS.
func hearts() -> int:
	return int(Saves.state.get("hearts", MAX_HEARTS))


## Heals the hero, or hurts them with a negative amount, in half hearts. It
## never goes below none or above full.
func add_hearts(amount: int) -> void:
	Saves.state["hearts"] = clampi(hearts() + amount, 0, MAX_HEARTS)


func coins() -> int:
	return int(Saves.state.get("coins", 0))


## Adds coins, or takes some away with a negative amount, never below none.
func add_coins(amount: int) -> void:
	Saves.state["coins"] = maxi(coins() + amount, 0)


func keys() -> int:
	return int(Saves.state.get("keys", 0))


## Adds keys, or uses some with a negative amount, never below none.
func add_keys(amount: int) -> void:
	Saves.state["keys"] = maxi(keys() + amount, 0)


## True if the save says where the hero stands; false for a new run, which
## starts where the room puts them.
func has_spot() -> bool:
	return (Saves.state.get("spot", []) as Array).size() == 3


## Where the hero stands, in metres.
func spot() -> Vector3:
	var at: Array = Saves.state.get("spot", [0, 0, 0])
	return Vector3(float(at[0]), float(at[1]), float(at[2]))


## The way the hero faces along the ground.
func heading() -> Vector3:
	var way: Array = Saves.state.get("heading", [0.0, 1.0])
	return Vector3(float(way[0]), 0.0, float(way[1]))


## Records where the hero stands and the way they face, so a save puts them
## back there.
func set_spot(at: Vector3, way: Vector3) -> void:
	Saves.state["spot"] = [at.x, at.y, at.z]
	Saves.state["heading"] = [way.x, way.z]
```

Replace `scripts/hero.gd` with this. `class_name Hero`, `heading()` and
`place()` are new:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hero
extends CharacterBody3D
## The hero. They walk the way the stick or keys point, in eight directions,
## as the camera sees it: up walks away from the camera.

## Walking speed, in metres a second.
@export var speed := 3.0

@onready var _doll: Doll = $Doll


func _physics_process(delta: float) -> void:
	var input := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	var direction := _from_camera(input)
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * delta
	move_and_slide()
	if direction.is_zero_approx():
		_doll.action = "idle"
	else:
		_doll.action = "walk"
		_doll.heading = direction


## The way the hero faces along the ground.
func heading() -> Vector3:
	return _doll.heading


## Puts the hero somewhere at once, standing still, facing a way along the
## ground.
func place(at: Vector3, way: Vector3) -> void:
	position = at
	velocity = Vector3.ZERO
	_doll.heading = way


# A direction on the ground for the stick's or keys' input, as the camera sees
# it: (0, -1), up, is away from the camera.
func _from_camera(input: Vector2) -> Vector3:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return Vector3(input.x, 0.0, input.y)
	var view := camera.global_basis
	var right := Vector3(view.x.x, 0.0, view.x.z).normalized()
	var back := Vector3(view.z.x, 0.0, view.z.z).normalized()
	return right * input.x + back * input.y
```

And replace `scripts/dungeon.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The dungeon: the scene the game plays in. It draws its 3D at the menus'
## pixel size, so the blocks are pixel art like everything else. The hero
## starts where the save says, and a save records where they stand.

@onready var _hero: Hero = $Hero


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	# A new run leaves the hero where the scene has them; Continue puts them
	# back where they were.
	if Game.has_spot():
		_hero.place(Game.spot(), Game.heading())
	print("Dungeon Dash ready: slot %d, floor %d, %d half hearts, %d coins, %d keys" % [
			Saves.slot, Game.floor_number(), Game.hearts(), Game.coins(), Game.keys()])
	get_window().size_changed.connect(_fit_pixels)
	_fit_pixels()


# The window shows the 320x180 menus scaled up a whole number of times: 4 in
# a 1280x720 window, 6 at 1920x1080. Drawing the 3D at one over that keeps
# one 3D pixel the size of one menu pixel at any window size.
func _fit_pixels() -> void:
	var factor := get_window().get_stretch_transform().x.x
	get_viewport().scaling_3d_scale = 1.0 / factor


# Just before a save: where the hero stands is where Continue will put them.
func _on_saving() -> void:
	Game.set_spot(_hero.position, _hero.heading())
```

**Why it works:** the shell's `Saves` writes whatever is in `Saves.state`,
and `Game` decides what that holds and gives the rest of the game named
ways to read and change it: `Game.hearts()` instead of
`Saves.state["hearts"]`. Hearts are counted in halves, 6 for three full
hearts, so a half-heart hit is a whole number too. A new run starts from
`Saves.defaults`, and a save missing a key, from an older version of the
game, gets that key's default when it loads. Just before a save, `Saves`
emits `saving`, and the dungeon writes down where the hero stands and the
way they face; a `Vector3` isn't JSON, so it goes in as a list of numbers.
The seed, the floor and the room stay at their defaults until Part 4
builds floors from the seed.

**Screenshot:** ![Project Settings, Globals > Autoload: the shell's six autoloads and Game below them, its row boxed](../../docs/img/10/step-08.png)

**Checkpoint:** press **F5**.

1. Choose **New Game**, a slot and **Done**. The Output panel shows
   `Dungeon Dash ready: slot 1, floor 1, 6 half hearts, 0 coins, 0 keys`.
2. Walk to the west wall, near the front. Pause, choose **Save**: the
   heading says **Saved**. Choose **Return to Title**.
3. Choose **Continue** and the same slot. The hero stands by the west
   wall, facing the way they were.

![The dungeon opened on Continue: the hero stands by the west wall near the front, facing left](../../docs/img/10/step-08-game.png)

**If it goes wrong:** *Continue starts in the middle of the room.* The
dungeon didn't connect `Saves.saving`, so the save has no spot. Check the
first line of `_ready()` in `dungeon.gd`.

**Solution:** [solutions/step-08/](solutions/step-08/)

## Part 2: the HD-2D look

Part 1 left the room lit by a flat, cool moon. Part 2 gives it the look
the course is named for: torches and braziers that light the sprites
(step 9), shadows and fog (step 10), glow and a blur above and below the
playing field (step 11), light through a doorway (step 12), and a camera
that keeps the pixels still as it follows the hero (step 13).

### Step 9: Torches that light sprites

**Goal:** light the room with two flickering torches on the north wall and
two braziers on the floor, warm light that falls on the blocks and on the
hero.

**Nodes and settings:**

1. Choose **Scene > New Scene**, click **3D Scene**, rename the `Node3D`
   to `Torch` and save it as `res://scenes/torch.tscn`. Add these children
   to `Torch`:

   | Node | Type | Properties |
   | --- | --- | --- |
   | `Flame` | AnimatedSprite3D | **Sprite Frames** `assets/art/prop_torch.tres`, **Animation** `burn`, **Autoplay** `burn`; **Pixel Size** 0.0625; **Flags > Alpha Cut** Opaque Pre-Pass, **Texture Filter** Nearest; **Cast Shadow** Off; **Position** (0, 1.5, 0.01) |
   | `Light` | OmniLight3D | **Light > Color** `ffa64d`, **Energy** 2; **Omni > Range** 6; **Position** (0, 2, 0.4) |

   The flame hangs flat on the wall, 1 cm in front of it: no billboard,
   and **Shaded** left off, so the fire is drawn at full brightness
   whatever light reaches it. Its picture is 16 × 24 pixels, 1 × 1.5 m,
   so with its middle at 1.5 m its foot is 0.75 m up the wall. The light
   sits a little above the flame and 40 cm out from the wall, so it
   reaches the floor in front.

   ![The torch scene in the editor: Torch with Flame and Light, Light selected; the Inspector boxes Range 6, Color orange and Energy 2](../../docs/img/10/step-09-torch.png)
2. Attach a new script to `Torch`, `res://scripts/torch.gd`, and give it
   the code below.
3. Choose **Scene > New Scene**, click **Other Node**, pick
   **StaticBody3D**, rename it `Brazier` and save it as
   `res://scenes/brazier.tscn`. Drag `scripts/torch.gd` from the
   FileSystem dock onto `Brazier`: a StaticBody3D is a Node3D too, so the
   same script fits. Add these children to `Brazier`:

   | Node | Type | Properties |
   | --- | --- | --- |
   | `Shape` | CollisionShape3D | **Shape:** New CylinderShape3D, **Height** 1, **Radius** 0.35; **Position** (0, 0.5, 0) |
   | `Flame` | AnimatedSprite3D | **Sprite Frames** `assets/art/prop_brazier.tres`, **Animation** `burn`, **Autoplay** `burn`; **Offset** (0, 16); **Pixel Size** 0.0625; **Flags > Billboard** Y-Billboard, **Alpha Cut** Opaque Pre-Pass, **Texture Filter** Nearest; **Cast Shadow** Off; **Scale** (1, 1.155, 1) |
   | `Light` | OmniLight3D | **Light > Color** `ffa64d`, **Energy** 1.5; **Omni > Range** 5; **Position** (0, 1.4, 0) |

   The brazier stands in the room the way the hero does: a Y-billboard,
   stretched by the same 1.155 as in step 6, and lifted by Offset
   (0, 16) so the foot of its 32-pixel picture is on the floor. Its body
   stays on collision layer 1, `world`, so the hero bumps into it.
4. Open `scenes/dungeon.tscn`. Select `Moon` and set **Light > Energy** to
   0.25. Select `Environment`, click its **Environment** to open it, and
   set **Ambient Light > Energy** to 0.35. With the room darker, the fires
   are what lights it.
5. Add a **Node3D** child to `Dungeon`, named `Torches`, and drag it just
   above `Hero`. With `Torches` selected, click **Instantiate Child
   Scene** (the chain-link button at the top of the Scene dock) and add
   two `torch.tscn` and two `brazier.tscn`. Rename them and set their
   **Position**:

   | Node | Scene | Position |
   | --- | --- | --- |
   | `TorchWest` | `torch.tscn` | (4.5, 0, 1) |
   | `TorchEast` | `torch.tscn` | (8.5, 0, 1) |
   | `BrazierWest` | `brazier.tscn` | (3.5, 0, 6) |
   | `BrazierEast` | `brazier.tscn` | (9.5, 0, 6) |

   z 1 is the face of the north wall, so the torches hang on it; the
   braziers stand near the front of the room, between the hero and the
   camera.

**Code:** replace `scripts/torch.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## A fire, on a wall torch or a brazier: a burning picture and a warm light
## that flickers. The light's energy wanders round the energy it was given,
## never more than `flicker` of it above or below.

## How far the light's energy may wander, as a share of its own: 0.25 is up
## to a quarter brighter or dimmer.
@export_range(0.0, 1.0) var flicker := 0.25
## How fast the flicker wanders: higher is a nervous flame, lower a calm one.
@export var speed := 6.0

var _base_energy := 1.0
var _time := 0.0
var _noise := FastNoiseLite.new()

@onready var _light: OmniLight3D = $Light


func _ready() -> void:
	_base_energy = _light.light_energy
	# Every fire its own noise, so fires side by side don't pulse together.
	_noise.seed = randi()
	# The noise starts at Frequency 0.01, made for big maps: it rises or falls
	# about once in every hundred units. At 1.0 it does so about once a unit,
	# and _time grows by `speed` units a second.
	_noise.frequency = 1.0


func _process(delta: float) -> void:
	_time += delta * speed
	# Noise gives -1 to 1 and changes smoothly, so the light drifts instead
	# of jumping from one random value to the next.
	var wander := clampf(_noise.get_noise_1d(_time), -1.0, 1.0)
	_light.light_energy = _base_energy * (1.0 + flicker * wander)
```

**Why it works:** the hero's layers have **Shaded** on since step 6, so
every light that reaches them counts, while the flames have it off and
glow. Noise gives a value that drifts smoothly, so the light swells and
sinks instead of jumping, and a seed of its own keeps each fire out of
step with the others. A billboard always faces the camera, so a light
only brightens the hero's front when it is on the camera's side of them:
the torches behind the hero light the walls and the floor around them,
and the braziers, nearer the camera, light the hero. Compatibility lights
one object with at most 8 lights (**Project Settings > Rendering > Limits
> OpenGL > Max Lights Per Object**); a ninth that reaches it adds
nothing, so keep each room's fires few, with ranges short enough that no
spot is in more than 8.

**Screenshot:** ![The dungeon scene in the editor: the room lit warm around two torches on the north wall and two braziers on the floor; the Scene dock boxes Torches and its four children](../../docs/img/10/step-09.png)

**Checkpoint:** press **F5**, choose **New Game**, a slot and **Done**.

1. The two torches and the two braziers burn, and the light on the
   north wall swells and sinks around each torch, each in its own time.
2. Walk up between the braziers, towards the north wall: the hero's
   front is lit warm by the braziers.
3. Walk down in front of the braziers, towards the camera: the hero is
   dim, lit only by the moon and the ambient light.
4. Walk into a brazier: the hero stops against it.

![The hero between the braziers and the north wall, facing the camera, their front lit warm](../../docs/img/10/step-09-game.png)

![The hero in front of the braziers, nearer the camera: their front is dim and cool](../../docs/img/10/step-09-game-dim.png)

**If it goes wrong:** *the Debugger stops on `Invalid access to property
or key 'light_energy' on a base object of type 'null instance'`, after
`Node not found: "Light"` in the Output.* The light in `torch.tscn` or
`brazier.tscn` still has its own name, `OmniLight3D`; rename it `Light`,
the name `$Light` in the script asks for.

**Solution:** [solutions/step-09/](solutions/step-09/)

### Step 10: Shadows and depth

**Goal:** give the room depth: the wall torches throw the pillars'
shadows across the floor, each brazier stands on a blob shadow, and the
back of the room fades into the dark.

**Nodes and settings:**

1. Open `scenes/torch.tscn` and select `Light`. In the Inspector, tick
   **On** beside the **Shadow** group's name, and set **Light > Energy**
   to 1.5. Leave **Omni > Shadow Mode** at Cube: Compatibility draws only
   cube-map shadows, and Dual Paraboloid gives an error in the Output.

   ![The torch scene with Light selected; the Inspector boxes Energy 1.5 and the Shadow group, ticked On](../../docs/img/10/step-10.png)
2. Open `scenes/brazier.tscn`. Add a **Sprite3D** child to `Brazier`,
   named `Shadow`, and drag it above `Flame`. Give it the settings of the
   hero's `Shadow` from step 6:

   | Node | Type | Properties |
   | --- | --- | --- |
   | `Shadow` | Sprite3D | **Texture** `assets/art/dungeon_shadows.png`; **Region > Enabled** on, **Rect** (64, 48, 64, 48); **Pixel Size** 0.0625; **Modulate** `ffffff99`; **Flags > Texture Filter** Nearest; **Position** (0, 0.02, 0), **Rotation** (-90, 0, 0); **Cast Shadow** Off; **Sorting > Offset** -1 |

   ![The brazier scene with Shadow selected under the bowl; the Inspector boxes its Texture, Region Rect (64, 48, 64, 48), Modulate and Pixel Size 0.0625](../../docs/img/10/step-10-brazier.png)
3. Open `scenes/dungeon.tscn`, select `Environment` and click its
   **Environment** to open it. Tick **On** beside the **Fog** group's
   name and set:

   - **Mode** Depth
   - **Light Color** `08050d`, the background's colour
   - **Density** 1
   - **Depth Begin** 28 and **Depth End** 38

   Leave **Light Energy** at 1, **Sun Scatter** at 0 and **Depth Curve**
   at 1.

   ![The dungeon scene with Environment selected; the Inspector's Fog group boxes Mode Depth, the dark Light Color, Density 1, Depth Begin 28 m and Depth End 38 m](../../docs/img/10/step-10-fog.png)

**Code:** none in this step.

**Why it works:** a light with a shadow first draws the room as seen
from the light into a cube map, six pictures of how far away things are;
a spot farther from the light than what the cube map saw is in shadow,
so the pillars between the torches and the floor cut dark wedges across
it. In Compatibility a light with a shadow is drawn in a pass of its own
and added on top, so it brightens a place that other lights already
reach more than the same light without a shadow does: at Energy 1.5 the
torches light the wall about as brightly as 2 did without one. The braziers
keep no shadow, so the light on the hero stays as it was. The sprites
cast no shadows of their own, since a billboard's shadow would be its
flat picture, turning with the camera; the blob stands in for it. Depth
fog mixes the fog's colour in by distance from the camera: none before
**Depth Begin**, all of it (at **Density** 1) from **Depth End** on, and
about half in between. The front wall is about 26.5 m from the camera
and the back wall about 32.5 m, so the front stays clear and the back
fades about 40% of the way into the dark of the background.

**Checkpoint:** press **F5**, choose **New Game**, a slot and **Done**.

1. The pillars throw dark wedges across the floor, away from the
   torches, and the doorway between the torches is dark.
2. Each brazier stands on a dark blob.
3. The back of the room, the north wall and the floor in front of it,
   is dimmer than the front.
4. Walk up to the north wall: the hero dims as they go, and brightens
   again as they come back.

![The room in play: dark wedges behind the pillars, a blob under each brazier, the back of the room dimmer than the front](../../docs/img/10/step-10-game.png)

![The hero by the north wall, dim, between the torches](../../docs/img/10/step-10-game-back.png)

**If it goes wrong:** *the Output shows `Dual paraboloid shadow mode not
supported in the Compatibility renderer. Please use CubeMap shadow mode
instead.`* The torch's **Omni > Shadow Mode** was changed; set it back
to Cube. *The fog doesn't show at all:* **Density** is still 0.01, its
default, which in Depth mode is 1% of the fog at most; set it to 1.

**Solution:** [solutions/step-10/](solutions/step-10/)

### Step 11: Glow and depth of field

**Goal:** let the fires glow, and blur the blocks in front of and behind
the hero, the soft focus of the HD-2D look.

**Nodes and settings:**

1. In `scenes/dungeon.tscn`, select `Environment` and open its
   **Environment**. Tick **On** beside the **Glow** group's name and set
   **Intensity** to 1.5 and **HDR Threshold** to 0.2. Leave the rest.

   ![The Environment's Glow group ticked On, with Intensity 1.5 and HDR Threshold 0.2 boxed](../../docs/img/10/step-11-glow.png)
2. **The shader file.** In the FileSystem dock, make a folder named
   `shaders`. Right-click it, choose **Create New > Resource...**, pick
   **Shader** and click **Create**. In the dialog, leave **Type** on
   **Shader**, set **Mode** to **Spatial** and **Path** to
   `res://shaders/depth_blur.gdshader`, and click **Create**.
   Double-click the new file and replace everything in it with the first
   block of code below; press **Ctrl+S**.
3. **The quad.** Select `Camera` and add a **MeshInstance3D** child
   named `DepthBlur`, at **Position** (0, 0, -1). In the Inspector:

   - **Mesh:** New QuadMesh; click it and set **Size** (2, 2)
   - **Geometry > Material Override:** New ShaderMaterial; click it, drag
     `shaders/depth_blur.gdshader` onto its **Shader**, and set
     **Render Priority** to -1
   - **Geometry > Cast Shadow** Off

   A **Shader Parameters** group appears in the material, with **Focus**,
   **Sharp** 2, **Ramp** 3 and **Radius** 2.

   ![The ShaderMaterial of DepthBlur open in the Inspector: its Shader, Sharp 2, Ramp 3, Radius 2 and Render Priority -1 boxed](../../docs/img/10/step-11-material.png)
4. Attach a new script to `DepthBlur`, `res://scripts/depth_blur.gd`,
   and give it the second block of code below. Then click its **Target**
   in the Inspector, choose **Assign...** and pick `Hero`.

**Code:** `shaders/depth_blur.gdshader`:

```glsl
// SPDX-License-Identifier: MIT
// Depth of field of our own, as Compatibility draws none for the camera. A
// quad over the whole view copies what the camera has drawn so far, blurred
// by how far each pixel's spot is in front of or behind `focus`, measured
// along the ground the way the camera looks: sharp within `sharp` metres,
// fully blurred `ramp` metres further on. The sprites draw after it (its
// Render Priority is -1), so they stay sharp; the blocks in front and behind
// blur.
shader_type spatial;
render_mode unshaded, fog_disabled, depth_test_disabled, depth_draw_never, cull_disabled;

// What the camera has drawn so far: the blocks, lit and fogged.
uniform sampler2D screen_texture : hint_screen_texture, filter_linear;
// How far away each pixel is, as the depth buffer stores it.
uniform sampler2D depth_texture : hint_depth_texture, filter_nearest;
// The spot that is sharp, in the world; the script sets it to the hero's.
uniform vec3 focus = vec3(0.0);
// Metres in front of and behind the focus that stay sharp.
uniform float sharp : hint_range(0.0, 10.0) = 2.0;
// Metres beyond those over which the blur grows to its full radius.
uniform float ramp : hint_range(0.1, 20.0) = 3.0;
// The full blur's radius, in pixels of the 320 x 180 view.
uniform float radius : hint_range(0.0, 4.0) = 2.0;

void vertex() {
	// The quad is 2 x 2 metres, so its corners are -1 and 1: exactly the
	// corners of the screen. It covers the view wherever the camera looks.
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment() {
	// Compatibility stores depth from 0 to 1. Turn it into the point in the
	// world that this pixel shows.
	float depth = texture(depth_texture, SCREEN_UV).r;
	vec3 ndc = vec3(SCREEN_UV, depth) * 2.0 - 1.0;
	vec4 view = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
	vec3 world = (INV_VIEW_MATRIX * vec4(view.xyz / view.w, 1.0)).xyz;
	// The way the camera looks, flat along the ground. How far the point is
	// ahead of the focus that way, not counting height, so a wall's top and
	// its foot blur alike.
	vec3 ahead = -INV_VIEW_MATRIX[2].xyz;
	ahead = normalize(vec3(ahead.x, 0.0, ahead.z));
	float along = dot(world - focus, ahead);
	float blur = smoothstep(sharp, sharp + ramp, abs(along));
	// The pixel and eight around it in a ring, as far out as the blur says.
	vec2 reach = radius * blur / VIEWPORT_SIZE;
	vec3 sum = texture(screen_texture, SCREEN_UV).rgb;
	for (int i = 0; i < 8; i++) {
		float angle = float(i) * TAU / 8.0;
		sum += texture(screen_texture, SCREEN_UV + reach * vec2(cos(angle), sin(angle))).rgb;
	}
	ALBEDO = sum / 9.0;
}
```

**Code:** replace `scripts/depth_blur.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends MeshInstance3D
## A blur over the whole view, sharp round `target` and softer the farther
## a block is in front of it or behind it: depth of field, which
## Compatibility doesn't draw for the camera. The shader does the blurring;
## this keeps it focused on the target.

## What the blur keeps sharp.
@export var target: Node3D

@onready var _material := material_override as ShaderMaterial


func _process(_delta: float) -> void:
	if target != null:
		_material.set_shader_parameter(&"focus", target.global_position)
```

**Why it works:** glow takes the parts of the picture brighter than **HDR
Threshold**, blurs them wide and adds them back as a halo. Compatibility
draws a sprite no brighter than white, and in this room a threshold of
0.5 or more lets nothing through, not even the flames; 0.2 lets the
flames, the torch-lit wall and the helmet bloom, the brightest the most.
The blur quad's vertex shader puts
its corners on the screen's corners, so it covers the view wherever the
camera is. A shader that reads `hint_screen_texture` is drawn with the
see-through objects, after the blocks, so its copy of the screen holds
the room but not yet the sprites; with **Render Priority** -1 it draws
first of them, and the sprites, drawn after it, stay sharp over the
blurred blocks. For each pixel the shader turns the depth buffer's value
back into the spot in the world it shows, and blurs by how far that spot
is in front of or behind the hero along the ground, the way the camera
looks; the script hands it the hero's position every frame. Measuring
along the ground, not straight from the camera, matters with a camera
looking down: the top of the front wall is nearer the camera than its
cap or its foot, so a blur by distance from the camera striped the wall,
while along the ground the whole wall is one distance from the hero.

**Screenshot:** ![The dungeon scene with Camera > DepthBlur selected; the Inspector boxes its Target Hero, the QuadMesh, the Material Override and Cast Shadow Off](../../docs/img/10/step-11.png)

**Checkpoint:** press **F5**, choose **New Game**, a slot and **Done**.

1. The flames and the torch-lit wall have a soft, warm glow round them.
2. The front wall and, less, the north wall are soft; the floor round
   the hero, the hero and the braziers are sharp.
3. Walk up to the north wall: the back of the room sharpens round the
   hero, and the front of the room blurs.

![The room in play: the front wall blurred and the north wall a little, the floor round the hero, the hero and the braziers sharp, a glow round the flames](../../docs/img/10/step-11-game.png)

![The hero by the north wall: the back of the room is sharp round them and the front of the room is blurred](../../docs/img/10/step-11-game-back.png)

**If it goes wrong:** *the hero, the braziers and the torches are black
shapes.* The blur's material still has **Render Priority** 0, so it draws
after the sprites, from a copy of the screen made before they were
drawn. Set it to -1.

**Solution:** [solutions/step-11/](solutions/step-11/)

### Step 12: Light through a doorway

**Goal:** let a pale light spill into the room through the north doorway,
and stand a crystal in the west corner that tints the room cyan, both with
area lights.

**Nodes and settings:**

1. Open `scenes/dungeon.tscn`. Add an **AreaLight3D** child to `Dungeon`,
   named `DoorLight`, and drag it just above `Hero`. Set:

   - **Position** (6.5, 1, 1), **Rotation** (0, 180, 0)
   - **Area > Size** (1, 2), **Range** 3
   - **Light > Color** `9eb8ff`, **Energy** 16

   The light is the doorway's size, 1 m wide and 2 m tall, with its middle
   1 m up, on the face of the north wall (z 1). An area light shines out of
   its −Z side, which points up the corridor until the 180° turn points it
   into the room.

   ![The dungeon scene with DoorLight selected: its box reaches from the doorway into the room, and the Inspector boxes Range 3, Size (1, 2), Color pale blue and Energy 16](../../docs/img/10/step-12.png)
2. Choose **Scene > New Scene**, click **Other Node**, pick
   **StaticBody3D**, rename it `Crystal` and save it as
   `res://scenes/crystal.tscn`. Add these children to `Crystal`:

   | Node | Type | Properties |
   | --- | --- | --- |
   | `Shape` | CollisionShape3D | **Shape:** New CylinderShape3D, **Height** 1.4, **Radius** 0.4; **Position** (0, 0.7, 0) |
   | `Shadow` | Sprite3D | **Texture** `assets/art/dungeon_shadows.png`; **Region > Enabled** on, **Rect** (64, 48, 64, 48); **Pixel Size** 0.0625; **Modulate** `ffffff99`; **Flags > Texture Filter** Nearest; **Position** (0, 0.02, 0), **Rotation** (-90, 0, 0); **Cast Shadow** Off; **Sorting > Offset** -1 |
   | `Picture` | Sprite3D | **Texture** `assets/art/dungeon_props.png`; **Region > Enabled** on, **Rect** (96, 128, 32, 32); **Offset** (0, 16); **Pixel Size** 0.0625; **Flags > Billboard** Y-Billboard, **Alpha Cut** Opaque Pre-Pass, **Texture Filter** Nearest; **Cast Shadow** Off; **Scale** (1, 1.155, 1) |
   | `Light` | AreaLight3D | **Area > Size** (1, 1.4), **Range** 4; **Light > Color** `73e6ff`, **Energy** 4; **Position** (0, 0.9, 0.3), **Rotation** (0, 180, 0) |

   The crystal stands like a brazier: a Y-billboard on a blob, with a body
   the hero bumps into. Its picture has **Shaded** off, so it shows at
   full brightness, and its light, the crystal's own size, hangs just in
   front of it, shining into the room.

   ![The crystal scene with Light selected in front of the crystal; the Inspector boxes Range 4, Size (1, 1.4), Color cyan and Energy 4](../../docs/img/10/step-12-crystal.png)
3. Back in `scenes/dungeon.tscn`, select `Dungeon`, click **Instantiate
   Child Scene** and pick `crystal.tscn`. Rename it `CrystalWest`, set its
   **Position** to (2, 0, 1.8), in the corner west of the pillar, and drag
   it just above `DoorLight`.

**Code:** none in this step.

**Why it works:** an area light gives light from a whole rectangle, not
from one point, so the pool it lays on the floor takes the doorway's
shape with soft edges, where an omni light makes a round pool. It lights
only what is in front of its −Z side and within **Range**. Range 3 keeps
the light to the floor by the door; at Range 6 and Energy 5 it spread over
the whole room and barely showed beside the torches. Compatibility draws
area lights but not their shadows: turning **Shadow** on changes nothing,
and Godot doesn't warn, so the light passes through whatever stands in its
way; a short range keeps it from reaching far. The hero doesn't take
either light: as in step 9, a light only brightens a billboard from the
camera's side, and both shine toward the camera.

**Checkpoint:** press **F5**, choose **New Game**, a slot and **Done**.

1. A pale pool lies on the floor in front of the doorway, between the
   torches.
2. A crystal stands in the north-west corner, and the floor and the west
   wall round it are tinted cyan.
3. Walk into the crystal: the hero stops against it, as against a brazier.

![The room in play: a pale pool on the floor in front of the doorway, the crystal in the north-west corner with cyan light round it, the hero by the east pillar](../../docs/img/10/step-12-game.png)

**If it goes wrong:** *there is no pool in front of the doorway.* The
light still faces up the corridor: its **Rotation** must be (0, 180, 0),
so that the light's box in the editor reaches into the room, not out of
it.

**Solution:** [solutions/step-12/](solutions/step-12/)

### Step 13: Pixels that hold still

**Goal:** let the camera drift after the hero in steps of whole pixels,
so the blocks' pixels move together instead of crawling as it goes.

**Nodes and settings:**

1. In `scenes/dungeon.tscn`, select `Camera` and attach a new script,
   `res://scripts/follow_camera.gd`. Give it the first block of code below
   and press **Ctrl+S**. A **Follow Camera** group appears at the top of
   the Inspector: click its **Target**, choose **Assign...** and pick
   `Hero`. Leave **Centre** (6.5, 0, 4.5), **Reach** (1.5, 1) and
   **Speed** 4, the script's own values. Leave the camera's **Position**
   and **Rotation** as step 5 set them: the script starts from there.

   ![The dungeon scene with Camera selected; the Inspector's Follow Camera group boxes Target Hero, Centre (6.5, 0, 4.5), Reach (1.5, 1) and Speed 4](../../docs/img/10/step-13.png)
2. Replace `scripts/dungeon.gd` with the second block, so a loaded game
   starts with the camera already on the hero.

**Code:** replace `scripts/follow_camera.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name FollowCamera
extends Camera3D
## The dungeon's camera. It drifts after `target`, never turning, and moves
## only in whole texels: steps of exactly one pixel of the 3D picture at the
## spot it looks at, so the blocks' pixels move together instead of
## crawling as it goes.

## The 3D picture is 180 pixels tall (step 5).
const ROWS := 180.0

## What the camera follows.
@export var target: Node3D
## The spot the camera looks at where the scene places it: the room's middle.
@export var centre := Vector3(6.5, 0, 4.5)
## How far the spot looked at may drift from `centre`, in metres: x east and
## west, y north and south.
@export var reach := Vector2(1.5, 1.0)
## How quickly the camera catches up with the target: higher is quicker.
@export var speed := 4.0

var _home := Vector3.ZERO
var _focus := Vector3.ZERO
var _texel := 0.0


func _ready() -> void:
	_home = position
	# One pixel of the picture, in metres, at the spot looked at: the
	# picture's height at that distance over its rows.
	var depth := _home.distance_to(centre)
	_texel = 2.0 * depth * tan(deg_to_rad(fov) / 2.0) / ROWS
	jump()


## Looks at the target's spot at once, without gliding there: for a loaded
## game or a new room.
func jump() -> void:
	_focus = _aim()
	_place()


func _process(delta: float) -> void:
	_focus = _focus.lerp(_aim(), 1.0 - exp(-speed * delta))
	_place()


# Where the camera wants to look: at the target, no further than `reach`
# from the room's middle.
func _aim() -> Vector3:
	if target == null:
		return centre
	var spot := target.global_position - centre
	return centre + Vector3(clampf(spot.x, -reach.x, reach.x), 0.0,
			clampf(spot.z, -reach.y, reach.y))


# Slides the camera across its own view, never toward the room or away from
# it, so everything keeps its distance in the picture, and only by whole
# texels, so the picture moves by whole pixels.
func _place() -> void:
	var drift := _focus - centre
	# East and west is the camera's own X. Its own Y climbs as it leans back,
	# so to look a metre further south it slides sin(30°) = 0.5 m down that
	# Y; basis.z.y is that sine.
	var across := snappedf(drift.x, _texel)
	var up := snappedf(-drift.z * basis.z.y, _texel)
	position = _home + basis.x * across + basis.y * up
```

And replace `scripts/dungeon.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The dungeon: the scene the game plays in. It draws its 3D at the menus'
## pixel size, so the blocks are pixel art like everything else. The hero
## starts where the save says, and a save records where they stand.

@onready var _hero: Hero = $Hero
@onready var _camera: FollowCamera = $Camera


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	# A new run leaves the hero where the scene has them; Continue puts them
	# back where they were.
	if Game.has_spot():
		_hero.place(Game.spot(), Game.heading())
		# The camera looked at the scene's spot in its own _ready; look at the
		# hero's at once instead of gliding there.
		_camera.jump()
	print("Dungeon Dash ready: slot %d, floor %d, %d half hearts, %d coins, %d keys" % [
			Saves.slot, Game.floor_number(), Game.hearts(), Game.coins(), Game.keys()])
	get_window().size_changed.connect(_fit_pixels)
	_fit_pixels()


# The window shows the 320x180 menus scaled up a whole number of times: 4 in
# a 1280x720 window, 6 at 1920x1080. Drawing the 3D at one over that keeps
# one 3D pixel the size of one menu pixel at any window size.
func _fit_pixels() -> void:
	var factor := get_window().get_stretch_transform().x.x
	get_viewport().scaling_3d_scale = 1.0 / factor


# Just before a save: where the hero stands is where Continue will put them.
func _on_saving() -> void:
	Game.set_spot(_hero.position, _hero.heading())
```

**Why it works:** the 3D picture is 180 pixels tall, so at the spot the
camera looks at, 30 m away with a 20° field of view, one pixel covers
2 × 30 × tan 10° ÷ 180, about 5.9 cm. A camera that moves a fraction of
that puts every block's pixels part way between the screen's pixels, and
each frame rounds them differently: the bricks crawl and flicker. Rounding
the camera's move to whole texels moves the whole picture by whole pixels
instead. That only works while everything keeps its distance from the
camera, so the camera never moves toward the room: it slides along its
own X for east and west and along its own Y, which leans back with it,
for north and south. Measured on a walk west, the east of the room held
still or moved exactly one pixel each frame, with at most about 5% of its
pixels changing (the back wall, farther than the spot looked at, moves a
little less than a pixel a step); without the rounding, 7 to 30% changed
every frame. `Reach` keeps the camera near the room's middle, so the room
stays on screen, and `jump()` moves it at once where gliding would look
wrong, as when a saved game opens.

**Checkpoint:** press **F5**, choose **New Game**, a slot and **Done**.

1. Walk to the west wall: the room glides to the right behind the hero
   and stops when the hero is 1.5 m west of the middle.
2. Walk to the north-east corner: the room glides left and down.
3. Watch the north wall's bricks as the room glides: they step together, a
   pixel at a time, instead of shimmering.
4. Press **Esc**, choose **Save**, then **Return to Title** and
   **Continue**: the room opens already drifted toward the hero, without
   gliding there.

![The hero by the west wall; the room has drifted right, with dark space on the left of the screen](../../docs/img/10/step-13-game.png)

![The hero in the north-east corner; the room has drifted left and down](../../docs/img/10/step-13-game-east.png)

**If it goes wrong:** *the camera doesn't move at all.* Its **Target** is
empty, so it keeps looking at **Centre**; assign `Hero` to it. *Godot
reports `Could not find type "FollowCamera" in the current scope.`:*
`scripts/follow_camera.gd` isn't saved yet, or its `class_name` line is
missing; save it first.

**Solution:** [solutions/step-13/](solutions/step-13/)

## Part 3: the hero, enemies and fights

Part 2 made the room look the part; the hero can still only walk. Part 3
gives them a fight: a state machine for their moves (step 14), hits in 3D
(step 15), hearts, coins and keys on screen (step 16), three enemies that
think for themselves (steps 17, 19 and 20), hits that feel hard (step 18)
and rooms that lock until they are cleared (step 21).

### Step 14: The hero's state machine

**Goal:** give the hero a state machine, as in game 06: standing, running,
a combo of three swings, a dodge with a cooldown, and reeling and falling
from hits.

**Nodes and settings:**

1. Make three scripts on their own, each inheriting `Node` (in the
   FileSystem dock, right-click `scripts`, **Create New > Script...**):
   `res://scripts/state.gd`, `res://scripts/state_machine.gd` and
   `res://scripts/hero_state.gd`. Give them the first three blocks of code
   below, in that order, and save each: each names the one before by its
   `class_name`.
2. Right-click `scripts`, choose **Create New > Folder...** and name it
   `hero_states`. In it make six scripts on their own the same way:
   `idle.gd`, `run.gd`, `attack.gd`, `dodge.gd`, `hurt.gd` and `down.gd`,
   and give them the next six blocks.
3. Open `scenes/hero.tscn`. Add an **AudioStreamPlayer** child to `Hero`,
   named `Voice`, with **Bus** `SFX`. Add a **Node** child named
   `Machine` and drag `scripts/state_machine.gd` onto it.
4. Give `Machine` six **Node** children, drag each one's script onto it,
   and set its rules. **Goes To** is a list: click it, then **Add
   Element** once per name, and type the names. Leave the empty cells at
   their defaults.

   | Node | Script | Goes To | Time Limit | Fallback |
   | --- | --- | --- | --- | --- |
   | `Idle` | `hero_states/idle.gd` | Run, Attack, Dodge | | |
   | `Run` | `hero_states/run.gd` | Idle, Attack, Dodge | | |
   | `Attack` | `hero_states/attack.gd` | Idle, Run | 0.8 | Idle |
   | `Dodge` | `hero_states/dodge.gd` | Idle, Run | 0.5 | Idle |
   | `Hurt` | `hero_states/hurt.gd` | Idle, Run, Down | 0.5 | Idle |
   | `Down` | `hero_states/down.gd` | | | |

   Give `Dodge` a **Timer** child named `Cooldown`: **Process Callback**
   Physics, **Wait Time** 0.5, **One Shot** on.

   ![The hero scene with Attack selected; the Inspector boxes its Goes To list, Time Limit 0.8 and Fallback Idle](../../docs/img/10/step-14-attack.png)
5. Select `Machine`. Click **Initial State**, choose **Assign...** and pick
   `Idle`. Give **From Anywhere** one element, `Hurt`.

   ![The hero scene with Machine selected; the six states and the Cooldown timer are boxed in the Scene dock, and the Inspector boxes Initial State Idle and From Anywhere](../../docs/img/10/step-14.png)
6. Replace `scripts/doll.gd` and `scripts/hero.gd` with the last two
   blocks.

**Code:** replace `scripts/state.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name State
extends Node
## One state of a StateMachine: a child node of the machine, with a script
## of its own. The machine calls these functions on the current state only;
## each state overrides the ones it needs.

## The states this one may go to, by node name. The machine refuses a change
## to any other, with a warning.
@export var goes_to: Array[StringName] = []
## The longest this state may last, in seconds, or 0 for no limit. Set it a
## little above the time the state takes to end by itself, and the machine's
## watchdog catches a state that never ends.
@export var time_limit := 0.0
## Where the watchdog sends this state when it outstays its time limit.
@export var fallback: StringName

## The machine this state belongs to. The machine sets it.
var machine: StateMachine


## Asked before the machine enters this state. A state that isn't ready,
## such as a dodge still cooling down, returns false, and the machine stays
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
## when its time is up.
func physics_update(_delta: float) -> void:
	pass
```

Replace `scripts/state_machine.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name StateMachine
extends Node
## Holds a set of states, its children, and knows which one is current. Its
## owner calls physics_update() each physics frame, and the machine passes
## the call on to the current state, and to no other.
##
## It also keeps the rules: a state may only go to the states on its list,
## or to those any state may go to, and a state that outstays its time limit
## is sent to its fallback.

## Emitted after every change of state, with the new state's name.
signal state_changed(state_name: StringName)

## The state the machine starts in.
@export var initial_state: State
## States that any state may go to, on top of each state's own list: the
## hero can be hurt whatever they are doing.
@export var from_anywhere: Array[StringName] = []

## The current state.
var state: State
## How long the machine has been in the current state, in seconds.
var time_in_state := 0.0

var _states: Dictionary[StringName, State] = {}


func _ready() -> void:
	for child in get_children():
		var found := child as State
		if found != null:
			found.machine = self
			_states[found.name] = found
	# The states use their owner's nodes, which are ready only once the
	# owner is: the owner's _ready() runs after its children's.
	await owner.ready
	_change(initial_state)


## Runs the current state for one physics frame.
func physics_update(delta: float) -> void:
	if state == null:
		return
	time_in_state += delta
	# The watchdog. A state that outstays its limit is a bug: say so, and
	# send it to its fallback, whatever its list says.
	if state.time_limit > 0.0 and time_in_state > state.time_limit:
		push_warning("%s %s: %s lasted over its limit of %.2f s; going to %s" % [
				owner.name, name, state.name, state.time_limit, state.fallback])
		_change(_states[state.fallback])
		return
	var current := state
	state.handle_input()
	if state == current:
		state.physics_update(delta)


## Leaves the current state and enters the one named `target`, if the
## current state may go there and `target` is ready to be entered.
func transition_to(target: StringName) -> void:
	if not (target in from_anywhere or target in state.goes_to):
		push_warning("%s %s: %s may not go to %s" % [owner.name, name, state.name, target])
		return
	var next := _states[target]
	if next.can_enter():
		_change(next)


## Leaves the current state and enters it again: a new stay, which the
## watchdog counts from the start, with the state's own name as `previous`.
func restart() -> void:
	_change(state)


func _change(next: State) -> void:
	var previous := &""
	if state != null:
		previous = state.name
		state.exit()
	state = next
	time_in_state = 0.0
	state.enter(previous)
	state_changed.emit(state.name)
```

Replace `scripts/hero_state.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name HeroState
extends State
## A state of the hero. It reaches the hero, the root of its scene, as
## `hero`.

@onready var hero := owner as Hero


## Starts a swing or a dodge if its button was just pressed. Idle and Run
## both call it, so the hero can act standing or running.
func take_actions() -> void:
	if Input.is_action_just_pressed(&"attack"):
		machine.transition_to(&"Attack")
	elif Input.is_action_just_pressed(&"dodge"):
		machine.transition_to(&"Dodge")


## Ends a state that ends by itself: running if the stick says so, else
## standing.
func finish() -> void:
	if hero.input_direction().is_zero_approx():
		machine.transition_to(&"Idle")
	else:
		machine.transition_to(&"Run")
```

Replace `scripts/hero_states/idle.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## Standing still, until the stick moves or a button acts.


func enter(_previous: StringName) -> void:
	hero.show_action("idle")


func handle_input() -> void:
	take_actions()


func physics_update(_delta: float) -> void:
	hero.stop()
	if not hero.input_direction().is_zero_approx():
		machine.transition_to(&"Run")
```

Replace `scripts/hero_states/run.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## Running the way the stick points, until it lets go or a button acts.


func enter(_previous: StringName) -> void:
	hero.show_action("walk")


func handle_input() -> void:
	take_actions()


func physics_update(_delta: float) -> void:
	var direction := hero.input_direction()
	if direction.is_zero_approx():
		machine.transition_to(&"Idle")
	else:
		hero.walk(direction)
```

Replace `scripts/hero_states/attack.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## A swing of the sword, feet planted. A press during a swing chains the
## next one, up to three: the machine restarts this state, and enter() sees
## it came from itself.

## The most swings in a row.
const HITS := 3
const SWINGS: Array[AudioStream] = [
	preload("res://assets/audio/sfx_swing_1.wav"),
	preload("res://assets/audio/sfx_swing_2.wav"),
	preload("res://assets/audio/sfx_swing_3.wav"),
]

var _hit := 0
var _left := 0.0
var _chained := false


func enter(previous: StringName) -> void:
	# A restart from a swing is the next swing of the combo; anything else
	# starts a new one.
	_hit = _hit + 1 if previous == &"Attack" else 1
	_chained = false
	hero.stop()
	_left = hero.show_action("attack_%d" % _hit)
	hero.play_sound(SWINGS[_hit - 1])


func handle_input() -> void:
	if Input.is_action_just_pressed(&"attack") and _hit < HITS:
		_chained = true


func physics_update(delta: float) -> void:
	_left -= delta
	if _left <= 0.0:
		if _chained:
			machine.restart()
		else:
			finish()
```

Replace `scripts/hero_states/dodge.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## A quick roll the way the stick points, or else the way the hero faces.
## Hits can't hurt during it, and the next one waits for the Cooldown timer.

## How fast the roll goes, in metres a second.
const SPEED := 7.0
const SOUND := preload("res://assets/audio/sfx_dodge.wav")

var _left := 0.0
var _way := Vector3.ZERO

@onready var _cooldown: Timer = $Cooldown


# Not again until the cooldown is over.
func can_enter() -> bool:
	return _cooldown.is_stopped()


func enter(_previous: StringName) -> void:
	_way = hero.input_direction().normalized()
	if _way.is_zero_approx():
		_way = hero.heading()
	hero.face(_way)
	_left = hero.show_action("dodge")
	hero.invulnerable = true
	hero.play_sound(SOUND)


func exit() -> void:
	hero.invulnerable = false
	# The wait for the next dodge starts when this one ends.
	_cooldown.start()


func physics_update(delta: float) -> void:
	hero.velocity.x = _way.x * SPEED
	hero.velocity.z = _way.z * SPEED
	_left -= delta
	if _left <= 0.0:
		finish()
```

Replace `scripts/hero_states/hurt.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## Reeling from a hit. Any state may come here; once it has played, the hero
## stands again, or falls if no hearts are left.

const SOUND := preload("res://assets/audio/sfx_hurt.wav")

var _left := 0.0


# A fallen hero can't be hurt again.
func can_enter() -> bool:
	return machine.state == null or machine.state.name != &"Down"


func enter(_previous: StringName) -> void:
	hero.stop()
	_left = hero.show_action("hurt")
	hero.play_sound(SOUND)


func physics_update(delta: float) -> void:
	_left -= delta
	if _left <= 0.0:
		if Game.hearts() <= 0:
			machine.transition_to(&"Down")
		else:
			finish()
```

Replace `scripts/hero_states/down.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## Fallen, out of hearts. The hero lies still for good; once the fall has
## played, the hero says so with its `fell` signal.

var _left := 0.0


func enter(_previous: StringName) -> void:
	hero.stop()
	_left = hero.show_action("down")


func physics_update(delta: float) -> void:
	if _left > 0.0:
		_left -= delta
		if _left <= 0.0:
			hero.fell.emit()
```

Replace `scripts/doll.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Doll
extends Node3D
## A paper doll in the 3D dungeon. Its children are AnimatedSprite3D layers,
## one per picture (body, tunic, hair, helm, sword), each a billboard that
## turns to face the camera. The doll plays one animation on every layer at
## once, and picks the facing row (down, up, right or left) from where it is
## heading and where the camera looks.

## What the doll is doing, as the animations are named before the facing:
## "idle", "walk", "attack_1" to "attack_3", "dodge", "hurt" and "down".
var action := "idle"
## The way the doll faces in the world, along the ground.
var heading := Vector3.BACK
## The facing row on screen: "down", "up", "right" or "left".
var facing := "down"

var _layers: Array[AnimatedSprite3D] = []
var _playing := &""


func _ready() -> void:
	for child in get_children():
		if child is AnimatedSprite3D:
			_layers.append(child as AnimatedSprite3D)
	_show()


func _process(_delta: float) -> void:
	_show()


## Shows `new_action` from its first frame, even when it is showing already:
## a second hurt starts the hurt again.
func start(new_action: String) -> void:
	action = new_action
	_playing = &""
	_show()


## How long `of_action` takes to play once, in seconds: its frames' times
## added up, facing down, on the first layer. Every facing and layer has the
## same times.
func length(of_action: String) -> float:
	var frames := _layers[0].sprite_frames
	var animation := StringName(of_action + "_down")
	var total := 0.0
	for i in frames.get_frame_count(animation):
		total += frames.get_frame_duration(animation, i)
	return total / frames.get_animation_speed(animation)


## The facing row for a heading, seen by a camera with this basis. Across the
## screen wins a tie, so a diagonal shows the side.
static func facing_for(direction: Vector3, view: Basis) -> String:
	var right := Vector3(view.x.x, 0.0, view.x.z).normalized()
	var forward := Vector3(-view.z.x, 0.0, -view.z.z).normalized()
	var across := direction.dot(right)
	var along := direction.dot(forward)
	if absf(across) >= absf(along):
		return "right" if across > 0.0 else "left"
	return "up" if along > 0.0 else "down"


# Plays action_facing on every layer. A new facing for the same action keeps
# the frame it was on, so turning doesn't restart a step; a new action starts
# from its first frame.
func _show() -> void:
	var camera := get_viewport().get_camera_3d()
	if camera != null and heading.length_squared() > 0.0:
		facing = facing_for(heading, camera.global_basis)
	var animation := StringName("%s_%s" % [action, facing])
	if animation == _playing:
		return
	var same_action := _playing.begins_with(action + "_")
	_playing = animation
	for layer in _layers:
		if layer.sprite_frames == null or not layer.sprite_frames.has_animation(animation):
			continue
		var frame := layer.frame
		var progress := layer.frame_progress
		layer.play(animation)
		if same_action:
			layer.set_frame_and_progress(frame, progress)
		else:
			layer.set_frame_and_progress(0, 0.0)
```

And replace `scripts/hero.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hero
extends CharacterBody3D
## The hero. Their Machine decides what they do, one state at a time; the
## states move them with walk() and stop(), and show it with show_action().
## They walk the way the stick or keys point, in eight directions, as the
## camera sees it: up walks away from the camera.

## Emitted once the hero has fallen for good, out of hearts. The Down state
## emits it, not this script: the @warning_ignore tells the editor that is
## meant.
@warning_ignore("unused_signal")
signal fell

## Walking speed, in metres a second.
@export var speed := 3.0

## While on, hits can't hurt the hero: during a dodge.
var invulnerable := false

@onready var _doll: Doll = $Doll
@onready var _machine: StateMachine = $Machine
@onready var _voice: AudioStreamPlayer = $Voice


func _physics_process(delta: float) -> void:
	# The state sets the speed along the ground; falling is the same in every
	# state.
	_machine.physics_update(delta)
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * delta
	move_and_slide()


## The way the stick or keys point, along the ground, as the camera sees it;
## zero when they rest.
func input_direction() -> Vector3:
	var input := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	return _from_camera(input)


## Walks the way `direction` points, facing it.
func walk(direction: Vector3) -> void:
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	_doll.heading = direction


## Stands still on the ground.
func stop() -> void:
	velocity.x = 0.0
	velocity.z = 0.0


## Turns to face a way along the ground.
func face(way: Vector3) -> void:
	_doll.heading = way


## Shows an action from its first frame, and returns how long it takes, in
## seconds.
func show_action(action: String) -> float:
	_doll.start(action)
	return _doll.length(action)


## Plays a sound from the hero.
func play_sound(stream: AudioStream) -> void:
	_voice.stream = stream
	_voice.play()


## The way the hero faces along the ground.
func heading() -> Vector3:
	return _doll.heading


## Puts the hero somewhere at once, standing still, facing a way along the
## ground.
func place(at: Vector3, way: Vector3) -> void:
	position = at
	velocity = Vector3.ZERO
	_doll.heading = way


# A direction on the ground for the stick's or keys' input, as the camera sees
# it: (0, -1), up, is away from the camera.
func _from_camera(input: Vector2) -> Vector3:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return Vector3(input.x, 0.0, input.y)
	var view := camera.global_basis
	var right := Vector3(view.x.x, 0.0, view.x.z).normalized()
	var back := Vector3(view.z.x, 0.0, view.z.z).normalized()
	return right * input.x + back * input.y
```

**Why it works:** the hero no longer decides what to do; each physics
frame it asks the machine, and only the current state reads the buttons
and sets the speed, so a swing can't also run and a fallen hero can't
swing. A state may only go where its **Goes To** list says, or to Hurt,
which any state may reach: the machine refuses the rest with a warning, so
a wrong move shows up in the Output instead of as a stuck hero. The states
that end by themselves time themselves by their animation's length, which
the doll adds up from the SpriteFrames, and their **Time Limit**, a little
over the longest, lets the machine's watchdog rescue one that never ends.
The combo is one state the machine restarts: `enter()` is told the state it
came from, and coming from Attack means the next swing. The dodge's
cooldown is a Timer that starts when the dodge ends and that `can_enter()`
asks, so the machine simply refuses a dodge too soon. A tap is seen on the
physics frame after the press, and a state that plants the hero's feet
stops them in `enter()`, so they don't slide on for that one frame.

**Checkpoint:** press **F5**, choose **New Game**, a slot and **Done**.

1. Walk and let go: the hero runs and stands as before.
2. Press **J** (or the left face button) three times, quickly: three
   different swings, the last one longest, each with its own sound; then
   the hero stands. One press is one swing.
3. Hold a direction and press **J**: the hero stops to swing and runs on
   after it.
4. Press **K** (or the bottom button): the hero rolls a few steps the way
   they face. Press it again at once: nothing, until half a second after
   the roll.
5. The hero can't be hurt yet; step 15's hits use Hurt and Down.

![The hero mid-way through the third swing, facing right](../../docs/img/10/step-14-game.png)

![The hero mid-roll to the left; the camera has followed](../../docs/img/10/step-14-game-dodge.png)

**If it goes wrong:** *the Output shows `Hero Machine: Idle may not go to
Attack`.* That state's **Goes To** list is missing a name, or has it
spelled differently; the names must match the nodes', capitals too. *The
game stops on `Invalid call. Nonexistent function 'enter' in base 'Nil'`
in `state_machine.gd`:* the `Machine`'s **Initial State** is empty; assign
`Idle`.

**Solution:** [solutions/step-14/](solutions/step-14/)

### Step 15: Hits in 3D

**Goal:** let the sword hit: a reach in front of the hero that breaks pots,
a hurtbox through which hits take the hero's hearts, a moment after a hit
when no other can, and a white flash on the sprites, drawn by a shader of
our own.

**Nodes and settings:**

1. Open **Project > Project Settings**, go to **Layer Names > 3D Physics**
   and name **Layer 3** `heroes_hurt` and **Layer 4** `foes_hurt`: the
   hurtboxes of the heroes, and of everything the heroes can hit.
2. **The shader.** Right-click `shaders`, choose **Create New >
   Resource...**, pick **Shader**, set **Mode** to **Spatial** and **Path**
   to `res://shaders/sprite_flash.gdshader`, and give it the first block of
   code below.
3. Make two scripts on their own, each inheriting `Area3D`:
   `res://scripts/hitbox.gd` and `res://scripts/hurtbox.gd`, with the next
   two blocks.
4. **The pot.** Choose **Scene > New Scene**, click **Other Node**, pick
   **StaticBody3D**, rename it `Pot` and save it as
   `res://scenes/pot.tscn`. Attach a new script, `res://scripts/pot.gd`,
   with the fourth block. Add these children to `Pot`:

   | Node | Type | Properties |
   | --- | --- | --- |
   | `Shape` | CollisionShape3D | **Shape:** New CylinderShape3D, **Height** 0.8, **Radius** 0.3; **Position** (0, 0.4, 0) |
   | `Shadow` | Sprite3D | **Texture** `assets/art/dungeon_shadows.png`; **Region > Enabled** on, **Rect** (64, 48, 64, 48); **Pixel Size** 0.0625; **Modulate** `ffffff99`; **Flags > Texture Filter** Nearest; **Position** (0, 0.02, 0), **Rotation** (-90, 0, 0); **Cast Shadow** Off; **Sorting > Offset** -1 |
   | `Picture` | Sprite3D | **Texture** `assets/art/dungeon_props.png`; **Region > Enabled** on, **Rect** (0, 0, 32, 32); **Offset** (0, 16); **Pixel Size** 0.0625; **Flags > Texture Filter** Nearest; **Cast Shadow** Off; **Scale** (1, 1.155, 1); **Geometry > Material Override:** New ShaderMaterial (see below) |
   | `Break` | AnimatedSprite3D | **Sprite Frames** `assets/art/prop_pot_break.tres`, **Animation** `break_a`; **Visible** off; **Offset** (0, 16); **Pixel Size** 0.0625; **Flags > Billboard** Y-Billboard, **Shaded** on, **Alpha Cut** Opaque Pre-Pass, **Texture Filter** Nearest; **Cast Shadow** Off; **Scale** (1, 1.155, 1) |
   | `Hurtbox` | Area3D | drag `scripts/hurtbox.gd` onto it; **Collision > Layer** 4 only, **Mask** none |
   | `Voice` | AudioStreamPlayer | **Stream** `assets/audio/sfx_pot.wav`; **Bus** `SFX` |

   Give `Hurtbox` a **CollisionShape3D** child: New CylinderShape3D,
   **Height** 0.8, **Radius** 0.3, at **Position** (0, 0.4, 0). Then click
   `Picture`'s new ShaderMaterial to open it: drag
   `shaders/sprite_flash.gdshader` onto its **Shader**, drag
   `assets/art/dungeon_props.png` onto **Shader Parameters > Sprite
   Texture**, and under **Resource** tick **Local to Scene**.

   ![The pot scene with Picture selected; its ShaderMaterial is open with the Shader, Sprite Texture and Flash 0 boxed, and Hurtbox is boxed in the Scene dock](../../docs/img/10/step-15.png)
5. **The hero.** Open `scenes/hero.tscn` and add these children to `Hero`:

   | Node | Type | Properties |
   | --- | --- | --- |
   | `SwordHit` | Area3D | drag `scripts/hitbox.gd` onto it; **Collision > Layer** none, **Mask** 4 only |
   | `Hurtbox` | Area3D | drag `scripts/hurtbox.gd` onto it; **Collision > Layer** 3 only, **Mask** none |
   | `Grace` | Timer | **Process Callback** Physics, **Wait Time** 1, **One Shot** on |

   Give `SwordHit` a **CollisionShape3D** child: New BoxShape3D, **Size**
   (1, 1, 0.9), at **Position** (0, 0.6, 0.65), in front of the hero. Give
   `Hurtbox` a **CollisionShape3D** child: New CapsuleShape3D, **Radius**
   0.3, **Height** 1.6, at **Position** (0, 0.8, 0), the body's shape.

   ![The hero scene with SwordHit selected; its box stands in front of the hero, the Inspector boxes Layer none and Mask 4, and Hurtbox and Grace are boxed in the Scene dock](../../docs/img/10/step-15-hero.png)
6. Open `scenes/dungeon.tscn`, select `Dungeon`, and add two `pot.tscn`
   with **Instantiate Child Scene**: `PotWest` at (1.5, 0, 6.5) and
   `PotEast` at (11.5, 0, 6.5), the front corners. Drag them just above
   `Hero`.
7. Replace `scripts/doll.gd`, `scripts/hero.gd` and
   `scripts/hero_states/attack.gd` with the last three blocks.

**Code:** `shaders/sprite_flash.gdshader`:

```glsl
// SPDX-License-Identifier: MIT
// A sprite's picture that can turn white for a hit, as game 04's flash did.
// It takes the place of the material Godot makes for a Sprite3D or an
// AnimatedSprite3D, so it does that material's work too: the picture, lit by
// the room, drawn with an opaque pre-pass for its depth. Godot doesn't hand a
// material of our own the sprite's picture, so a script sets
// `sprite_texture`. It turns no billboard: the camera never turns, so a
// sprite facing +Z, as it does by itself, faces the camera.
shader_type spatial;
render_mode depth_prepass_alpha;

// The sheet the sprite's frame is on; the sprite's UVs pick the frame.
uniform sampler2D sprite_texture : source_color, filter_nearest;
// 0 shows the picture as it is, 1 all white.
uniform float flash : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec4 picture = texture(sprite_texture, UV) * COLOR;
	ALBEDO = mix(picture.rgb, vec3(1.0), flash);
	// Lit or not, a flash is white: it lights itself.
	EMISSION = vec3(flash);
	ALPHA = picture.a;
}
```

Replace `scripts/hitbox.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hitbox
extends Area3D
## A blow's reach. strike() hurts every Hurtbox inside the area at that
## moment, once. Its Collision Mask says whose hurtboxes it can reach: the
## hero's sword reaches the foes'.

## How many half hearts a strike takes.
@export var damage := 1


## Hurts every hurtbox in reach now, and says how many it hit.
func strike() -> int:
	var hits := 0
	for area in get_overlapping_areas():
		var hurtbox := area as Hurtbox
		if hurtbox != null:
			hurtbox.take_hit(damage, global_position)
			hits += 1
	return hits
```

Replace `scripts/hurtbox.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hurtbox
extends Area3D
## Where a body can be hurt. A Hitbox's strike calls take_hit(); the body
## listens to `hit` and decides what the hit does to it.

## Emitted for every hit, with its damage in half hearts and where it came
## from.
signal hit(damage: int, from: Vector3)


func take_hit(damage: int, from: Vector3) -> void:
	hit.emit(damage, from)
```

Replace `scripts/pot.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends StaticBody3D
## A pot that breaks at the first hit: it flashes white for a moment, then
## falls to shards and stops blocking the way.

## Emitted once, when the pot breaks.
signal broken

## How long the pot shows white before it breaks, in seconds.
const FLASH_TIME := 0.08

@onready var _picture: Sprite3D = $Picture
@onready var _break: AnimatedSprite3D = $Break
@onready var _shape: CollisionShape3D = $Shape
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _voice: AudioStreamPlayer = $Voice


func _ready() -> void:
	_hurtbox.hit.connect(_on_hit)


func _on_hit(_damage: int, _from: Vector3) -> void:
	# One break only: the pot can't be hit again, and no longer blocks.
	_hurtbox.set_deferred(&"monitorable", false)
	_shape.set_deferred(&"disabled", true)
	_voice.play()
	(_picture.material_override as ShaderMaterial).set_shader_parameter(&"flash", 1.0)
	# Counted in physics frames, as the game's clock is.
	await get_tree().create_timer(FLASH_TIME, false, true).timeout
	_picture.hide()
	_break.show()
	_break.play()
	broken.emit()
```

Replace `scripts/doll.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Doll
extends Node3D
## A paper doll in the 3D dungeon. Its children are AnimatedSprite3D layers,
## one per picture (body, tunic, hair, helm, sword), each a billboard that
## turns to face the camera. The doll plays one animation on every layer at
## once, and picks the facing row (down, up, right or left) from where it is
## heading and where the camera looks. Every layer draws with the flash
## shader, so the whole doll can flash white for a hit.

const FLASH_SHADER := preload("res://shaders/sprite_flash.gdshader")

## What the doll is doing, as the animations are named before the facing:
## "idle", "walk", "attack_1" to "attack_3", "dodge", "hurt" and "down".
var action := "idle"
## The way the doll faces in the world, along the ground.
var heading := Vector3.BACK
## The facing row on screen: "down", "up", "right" or "left".
var facing := "down"

var _layers: Array[AnimatedSprite3D] = []
var _playing := &""


func _ready() -> void:
	for child in get_children():
		if child is AnimatedSprite3D:
			var layer := child as AnimatedSprite3D
			# Each layer its own material: each shows a picture of its own.
			var material := ShaderMaterial.new()
			material.shader = FLASH_SHADER
			layer.material_override = material
			_layers.append(layer)
	_show()


func _process(_delta: float) -> void:
	_show()
	# Godot gives the layer's own material its picture, but not ours: hand
	# each layer's material the sheet its frame is on.
	for layer in _layers:
		(layer.material_override as ShaderMaterial).set_shader_parameter(&"sprite_texture",
				layer.sprite_frames.get_frame_texture(layer.animation, layer.frame))


## Turns every layer towards white: 0 shows the doll as it is, 1 all white.
func flash(amount: float) -> void:
	for layer in _layers:
		(layer.material_override as ShaderMaterial).set_shader_parameter(&"flash", amount)


## Shows `new_action` from its first frame, even when it is showing already:
## a second hurt starts the hurt again.
func start(new_action: String) -> void:
	action = new_action
	_playing = &""
	_show()


## How long `of_action` takes to play once, in seconds: its frames' times
## added up, facing down, on the first layer. Every facing and layer has the
## same times.
func length(of_action: String) -> float:
	var frames := _layers[0].sprite_frames
	var animation := StringName(of_action + "_down")
	var total := 0.0
	for i in frames.get_frame_count(animation):
		total += frames.get_frame_duration(animation, i)
	return total / frames.get_animation_speed(animation)


## The facing row for a heading, seen by a camera with this basis. Across the
## screen wins a tie, so a diagonal shows the side.
static func facing_for(direction: Vector3, view: Basis) -> String:
	var right := Vector3(view.x.x, 0.0, view.x.z).normalized()
	var forward := Vector3(-view.z.x, 0.0, -view.z.z).normalized()
	var across := direction.dot(right)
	var along := direction.dot(forward)
	if absf(across) >= absf(along):
		return "right" if across > 0.0 else "left"
	return "up" if along > 0.0 else "down"


# Plays action_facing on every layer. A new facing for the same action keeps
# the frame it was on, so turning doesn't restart a step; a new action starts
# from its first frame.
func _show() -> void:
	var camera := get_viewport().get_camera_3d()
	if camera != null and heading.length_squared() > 0.0:
		facing = facing_for(heading, camera.global_basis)
	var animation := StringName("%s_%s" % [action, facing])
	if animation == _playing:
		return
	var same_action := _playing.begins_with(action + "_")
	_playing = animation
	for layer in _layers:
		if layer.sprite_frames == null or not layer.sprite_frames.has_animation(animation):
			continue
		var frame := layer.frame
		var progress := layer.frame_progress
		layer.play(animation)
		if same_action:
			layer.set_frame_and_progress(frame, progress)
		else:
			layer.set_frame_and_progress(0, 0.0)
```

Replace `scripts/hero.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hero
extends CharacterBody3D
## The hero. Their Machine decides what they do, one state at a time; the
## states move them with walk() and stop(), and show it with show_action().
## Their sword's reach is a Hitbox, and hits reach them through a Hurtbox.
## They walk the way the stick or keys point, in eight directions, as the
## camera sees it: up walks away from the camera.

## Emitted once the hero has fallen for good, out of hearts. The Down state
## emits it, not this script: the @warning_ignore tells the editor that is
## meant.
@warning_ignore("unused_signal")
signal fell

## How long a hit's flash takes to fade, in seconds.
const FLASH_TIME := 0.2

## Walking speed, in metres a second.
@export var speed := 3.0

## While on, hits can't hurt the hero: during a dodge.
var invulnerable := false

@onready var _doll: Doll = $Doll
@onready var _machine: StateMachine = $Machine
@onready var _voice: AudioStreamPlayer = $Voice
@onready var _sword: Hitbox = $SwordHit
@onready var _grace: Timer = $Grace


func _ready() -> void:
	($Hurtbox as Hurtbox).hit.connect(_on_hit)


func _physics_process(delta: float) -> void:
	# The state sets the speed along the ground; falling is the same in every
	# state.
	_machine.physics_update(delta)
	# The sword's reach turns with the hero, so it is in front of them by the
	# time a swing strikes.
	_sword.rotation.y = atan2(heading().x, heading().z)
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * delta
	move_and_slide()


## The way the stick or keys point, along the ground, as the camera sees it;
## zero when they rest.
func input_direction() -> Vector3:
	var input := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	return _from_camera(input)


## Walks the way `direction` points, facing it.
func walk(direction: Vector3) -> void:
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	_doll.heading = direction


## Stands still on the ground.
func stop() -> void:
	velocity.x = 0.0
	velocity.z = 0.0


## Turns to face a way along the ground.
func face(way: Vector3) -> void:
	_doll.heading = way


## Shows an action from its first frame, and returns how long it takes, in
## seconds.
func show_action(action: String) -> float:
	_doll.start(action)
	return _doll.length(action)


## Swings the sword's reach: hurts whatever is in front of the hero now.
func strike() -> void:
	_sword.strike()


## Plays a sound from the hero.
func play_sound(stream: AudioStream) -> void:
	_voice.stream = stream
	_voice.play()


## The way the hero faces along the ground.
func heading() -> Vector3:
	return _doll.heading


## Puts the hero somewhere at once, standing still, facing a way along the
## ground.
func place(at: Vector3, way: Vector3) -> void:
	position = at
	velocity = Vector3.ZERO
	_doll.heading = way


# A hit reached the hero's hurtbox. During a dodge, for a moment after the
# last hit, or once fallen, it does nothing; else it takes its half hearts,
# flashes the hero white and sends them reeling.
func _on_hit(damage: int, _from: Vector3) -> void:
	if invulnerable or not _grace.is_stopped() or _machine.state.name == &"Down":
		return
	Game.add_hearts(-damage)
	_grace.start()
	create_tween().tween_method(_doll.flash, 1.0, 0.0, FLASH_TIME)
	_machine.transition_to(&"Hurt")


# A direction on the ground for the stick's or keys' input, as the camera sees
# it: (0, -1), up, is away from the camera.
func _from_camera(input: Vector2) -> Vector3:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return Vector3(input.x, 0.0, input.y)
	var view := camera.global_basis
	var right := Vector3(view.x.x, 0.0, view.x.z).normalized()
	var back := Vector3(view.z.x, 0.0, view.z.z).normalized()
	return right * input.x + back * input.y
```

And replace `scripts/hero_states/attack.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## A swing of the sword, feet planted; the blade lands just after the
## wind-up. A press during a swing chains the next one, up to three: the
## machine restarts this state, and enter() sees it came from itself.

## The most swings in a row.
const HITS := 3
## When the blade lands in each swing, in seconds: after the wind-up frame.
const STRIKE_AT := 0.05
const SWINGS: Array[AudioStream] = [
	preload("res://assets/audio/sfx_swing_1.wav"),
	preload("res://assets/audio/sfx_swing_2.wav"),
	preload("res://assets/audio/sfx_swing_3.wav"),
]

var _hit := 0
var _length := 0.0
var _time := 0.0
var _chained := false


func enter(previous: StringName) -> void:
	# A restart from a swing is the next swing of the combo; anything else
	# starts a new one.
	_hit = _hit + 1 if previous == &"Attack" else 1
	_chained = false
	hero.stop()
	_time = 0.0
	_length = hero.show_action("attack_%d" % _hit)
	hero.play_sound(SWINGS[_hit - 1])


func handle_input() -> void:
	if Input.is_action_just_pressed(&"attack") and _hit < HITS:
		_chained = true


func physics_update(delta: float) -> void:
	var before := _time
	_time += delta
	if before < STRIKE_AT and _time >= STRIKE_AT:
		hero.strike()
	if _time >= _length:
		if _chained:
			machine.restart()
		else:
			finish()
```

**Why it works:** an Area3D knows which areas overlap it. The sword's
reach turns with the hero every physics frame, and 0.05 s into each swing,
after the wind-up, `strike()` hurts every Hurtbox inside it at that
moment, once a swing. The layers keep the sides apart: the sword's
**Mask** sees only layer 4, so it never hits the hero's own hurtbox on
layer 3. A Hurtbox only reports the hit; the pot and the hero each decide
what it does to them, and the hero ignores it during a dodge, during the
second of **Grace** after a hit, and once down. The flash needs a shader:
**Modulate** can only darken a picture. A material of our own takes the
place of the one Godot makes for a sprite, and Godot then gives it no
picture (a probe drew a plain white rectangle), so the doll hands each
layer's material its frame's sheet every frame, and the pot's material is
given its sheet in the Inspector. The shader turns no billboard: the
camera never turns, so a sprite facing +Z faces it (a probe drew it the
same, pixel for pixel), and its emission keeps a flash white in the dark.
**Local to Scene** gives each pot a material of its own: without it the
two pots share one, and breaking one turned the other white.

**Checkpoint:** press **F5**, choose **New Game**, a slot and **Done**.

1. The hero looks as before: until a hit, the new material draws them the
   same.
2. Walk to a pot in a front corner and press **J** facing it: it flashes
   white, shatters with a crack, and the hero can walk where it stood.
3. Swing with your back to the other pot: it stays whole.
4. Nothing can hurt the hero yet; the first enemy, in step 17, will, and
   the hero will flash white.

![A swing at the west pot: it lies in shards by the hero; the east pot is whole](../../docs/img/10/step-15-game.png)

![The hero white from head to foot, the moment after a hit](../../docs/img/10/step-15-game-flash.png)

**If it goes wrong:** *breaking one pot turns the other white.* The pot's
material isn't **Local to Scene**, so both pots share it. *A pot is a white
rectangle:* its material's **Sprite Texture** is empty; drag
`dungeon_props.png` onto it.

**Solution:** [solutions/step-15/](solutions/step-15/)

### Step 16: Hearts, coins and keys on the HUD

**Goal:** show the hero's hearts, in halves, and the coins and keys they
carry, as Controls drawn over the 3D view, updated by a signal from Game.

**Nodes and settings:**

1. Choose **Scene > New Scene**, click **Other Node**, pick
   **CanvasLayer**, rename it `Hud` and save it as `res://scenes/hud.tscn`.
   Leave its **Layer** at 1: under the pause menu and the end screen, which
   are on 10. Attach a new script, `res://scripts/hud.gd`, with the second
   block below.
2. Add these children:

   | Node | Type | Parent | Properties |
   | --- | --- | --- | --- |
   | `Corner` | VBoxContainer | `Hud` | **Layout > Transform > Position** (4, 4), **Size** (48, 34); **Mouse > Filter** Ignore; **Theme** `assets/ui/ui_kit.tres`; **Theme Overrides > Constants > Separation** 2 |
   | `Hearts` | HBoxContainer | `Corner` | **Mouse > Filter** Ignore; **Separation** 1 |
   | `Pockets` | HBoxContainer | `Corner` | **Mouse > Filter** Ignore; **Separation** 2 |
   | `CoinIcon` | TextureRect | `Pockets` | **Texture:** New AtlasTexture, **Atlas** `assets/ui/hud_icons.png`, **Region** (48, 0, 16, 16); **Mouse > Filter** Ignore |
   | `Coins` | Label | `Pockets` | **Text** `0`; **Vertical Alignment** Center; **Mouse > Filter** Ignore |
   | `KeyIcon` | TextureRect | `Pockets` | **Texture:** New AtlasTexture, **Atlas** `assets/ui/hud_icons.png`, **Region** (64, 0, 16, 16); **Mouse > Filter** Ignore |
   | `Keys` | Label | `Pockets` | **Text** `0`; **Vertical Alignment** Center; **Mouse > Filter** Ignore |

   `Hearts` stays empty: the script makes a heart for every two halves.

   ![The HUD scene zoomed in: the coin, a 0, the key and a 0 at the top left, with Corner, Hearts, Pockets, Coins and Keys boxed in the Scene dock and Mouse Filter Ignore and the ui_kit Theme boxed in the Inspector](../../docs/img/10/step-16.png)
3. Open `scenes/dungeon.tscn`, select `Dungeon`, add `hud.tscn` with
   **Instantiate Child Scene**, and drag `Hud` just above `PauseMenu`.
4. Replace `scripts/game.gd` with the first block: it gains the signal
   `changed`.

**Code:** replace `scripts/game.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the run's seed, the
## floor and the room the hero is in, the hero's hearts, coins and keys, and
## where they stand. An autoload, reached as Game.

## The hearts, the coins or the keys went up or down. The HUD listens.
signal changed

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## Full health in half hearts: three hearts of two halves each.
const MAX_HEARTS := 6
## The room a floor starts in, on the floor's 5 x 5 grid of rooms: the middle.
const START_ROOM := [2, 2]


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: no seed yet, floor 1, the middle room, full hearts, empty
	# pockets, and the hero where the room puts them ("spot" empty), facing
	# the camera.
	Saves.defaults = {"seed": 0, "floor": 1, "room": START_ROOM, "hearts": MAX_HEARTS,
			"coins": 0, "keys": 0, "spot": [], "heading": [0.0, 1.0]}


## The run's seed: the same seed, the same floors.
func run_seed() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("seed", 0))


## The floor the hero is on: 1 the Cellars, 2 the Flooded Halls, 3 the Ember
## Vault.
func floor_number() -> int:
	return int(Saves.state.get("floor", 1))


## The room the hero is in, on the floor's 5 x 5 grid of rooms.
func room() -> Vector2i:
	var at: Array = Saves.state.get("room", START_ROOM)
	return Vector2i(int(at[0]), int(at[1]))


## The hero's health in half hearts, 0 to MAX_HEARTS.
func hearts() -> int:
	return int(Saves.state.get("hearts", MAX_HEARTS))


## Heals the hero, or hurts them with a negative amount, in half hearts. It
## never goes below none or above full.
func add_hearts(amount: int) -> void:
	Saves.state["hearts"] = clampi(hearts() + amount, 0, MAX_HEARTS)
	changed.emit()


func coins() -> int:
	return int(Saves.state.get("coins", 0))


## Adds coins, or takes some away with a negative amount, never below none.
func add_coins(amount: int) -> void:
	Saves.state["coins"] = maxi(coins() + amount, 0)
	changed.emit()


func keys() -> int:
	return int(Saves.state.get("keys", 0))


## Adds keys, or uses some with a negative amount, never below none.
func add_keys(amount: int) -> void:
	Saves.state["keys"] = maxi(keys() + amount, 0)
	changed.emit()


## True if the save says where the hero stands; false for a new run, which
## starts where the room puts them.
func has_spot() -> bool:
	return (Saves.state.get("spot", []) as Array).size() == 3


## Where the hero stands, in metres.
func spot() -> Vector3:
	var at: Array = Saves.state.get("spot", [0, 0, 0])
	return Vector3(float(at[0]), float(at[1]), float(at[2]))


## The way the hero faces along the ground.
func heading() -> Vector3:
	var way: Array = Saves.state.get("heading", [0.0, 1.0])
	return Vector3(float(way[0]), 0.0, float(way[1]))


## Records where the hero stands and the way they face, so a save puts them
## back there.
func set_spot(at: Vector3, way: Vector3) -> void:
	Saves.state["spot"] = [at.x, at.y, at.z]
	Saves.state["heading"] = [way.x, way.z]
```

`scripts/hud.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The heads-up display, drawn over the 3D view: the hero's hearts at the top
## left, in halves, and under them the coins and keys they carry. A heart
## that loses a half gives a shake.

const ICONS := preload("res://assets/ui/hud_icons.png")
## Where the three hearts are on hud_icons.png (hud_icons.json lists them).
const FULL_REGION := Rect2(0, 0, 16, 16)
const HALF_REGION := Rect2(16, 0, 16, 16)
const EMPTY_REGION := Rect2(32, 0, 16, 16)
## How far a shaken heart goes each way, in pixels, and how long each move
## takes.
const SHAKE: Array[float] = [3.0, -3.0, 2.0, -2.0, 0.0]
const SHAKE_STEP := 0.04

# One picture of each heart, shared by all three, by how many halves it
# holds: none, one or two.
var _pictures: Array[AtlasTexture] = [_icon(EMPTY_REGION), _icon(HALF_REGION), _icon(FULL_REGION)]
# How many halves the hearts showed last time, to find the one that lost one.
var _shown := 0

@onready var _hearts: HBoxContainer = $Corner/Hearts
@onready var _coins: Label = $Corner/Pockets/Coins
@onready var _keys: Label = $Corner/Pockets/Keys


func _ready() -> void:
	# A heart for every two halves, made here rather than drawn in the scene.
	for halves in range(0, Game.MAX_HEARTS, 2):
		var heart := TextureRect.new()
		heart.mouse_filter = Control.MOUSE_FILTER_IGNORE
		# The offset transform moves a control after its container has placed
		# it, so a shake never fights the row's layout.
		heart.offset_transform_enabled = true
		_hearts.add_child(heart)
	_shown = Game.hearts()
	Game.changed.connect(_show)
	_show()


# Called whenever the hearts, coins or keys change.
func _show() -> void:
	var halves := Game.hearts()
	for i in _hearts.get_child_count():
		var heart := _hearts.get_child(i) as TextureRect
		# Heart i holds halves 2i + 1 and 2i + 2: it is full, half or empty.
		var now := _fill(i, halves)
		heart.texture = _pictures[now]
		if now < _fill(i, _shown):
			_shake(heart)
	_shown = halves
	_coins.text = str(Game.coins())
	_keys.text = str(Game.keys())


# How many of its two halves heart i holds with this many halves in all.
static func _fill(i: int, halves: int) -> int:
	return clampi(halves - 2 * i, 0, 2)


func _shake(heart: Control) -> void:
	var tween := heart.create_tween()
	for x in SHAKE:
		tween.tween_property(heart, ^"offset_transform_position", Vector2(x, 0.0), SHAKE_STEP)


# A picture cut from the icon sheet: an AtlasTexture of its region.
static func _icon(region: Rect2) -> AtlasTexture:
	var icon := AtlasTexture.new()
	icon.atlas = ICONS
	icon.region = region
	return icon
```

**Why it works:** a CanvasLayer draws its Controls over the 3D view, at the
menus' 320 x 180 pixels scaled up like the menus, so the HUD stays sharp
while the 3D under it is drawn at its own pixel size, and step 11's blur,
a 3D mesh, never touches it. Game is the only place the numbers change, so
it is the one to say so: every add emits `changed`, and the HUD reads all
three again. Heart i holds halves 2i + 1 and 2i + 2, so `clampi(halves -
2 * i, 0, 2)` says whether it is empty, half or full, and comparing that
with the halves shown before finds the heart that lost one. Its shake moves
the offset transform, which shifts a Control after its container has
placed it, so the row's layout never fights it. **Mouse > Filter** Ignore
on every Control lets clicks go through to the game.

**Checkpoint:** press **F5**, choose **New Game**, a slot and **Done**.

1. Three full hearts sit at the top left, and under them a coin with 0
   and a key with 0, as sharp as the menus.
2. Press **Esc**: the pause menu covers the HUD. Resume.
3. Nothing changes the numbers until step 17. To watch them change now,
   add these lines at the end of `_ready()` in `scripts/dungeon.gd`:

   <!-- snippet -->
   ```gdscript
   	# For this checkpoint only: a hit, some coins and a key, two seconds in.
   	await get_tree().create_timer(2.0).timeout
   	Game.add_hearts(-3)
   	Game.add_coins(12)
   	Game.add_keys(1)
   ```

   Press **F5** and start a game: two seconds in, the hearts read full,
   half and empty, the two that lost a half shake, and the counts show 12
   and 1. Then delete the five lines.

![The dungeon two seconds in: a full heart, a half heart and an empty one at the top left, and under them a coin with 12 and a key with 1](../../docs/img/10/step-16-game.png)

**If it goes wrong:** *"Invalid access to property or key 'changed' on a
base object of type 'Node (game.gd)'"* when the game starts: `game.gd`
has no `signal changed`, or the HUD runs an old copy; replace `game.gd`
with the first block.

**Solution:** [solutions/step-16/](solutions/step-16/)

### Step 17: The first enemy

**Goal:** add the mire blob, which wanders, chases the hero round pillars
along a navigation mesh baked from the room, lunges and bites, and bursts
after three hits; and end the run when the hero falls.

**Nodes and settings:**

1. Open **Project > Project Settings > Layer Names > 3D Physics** and name
   **Layer 5** `foes`: the foes' bodies.
2. Open `scenes/hero.tscn` and select `Hero`. In the **Node** dock's
   **Groups** tab, type `heroes` and press **Enter**: the group is ticked
   under **Scene Groups**. Save. The blob finds heroes through it.
3. Make a script on its own, `res://scripts/blob.gd`, inheriting
   `CharacterBody3D`, with the first block of code below, then
   `res://scripts/blob_state.gd`, inheriting `Node`, with the second.
   Make a folder `scripts/blob_states` and in it four scripts inheriting
   `Node`: `wander.gd`, `chase.gd`, `lunge.gd` and `hurt.gd`, with the next
   four blocks.
4. **The blob.** Choose **Scene > New Scene**, click **Other Node**, pick
   **CharacterBody3D**, rename it `Blob` and save it as
   `res://scenes/blob.tscn`. Drag `scripts/blob.gd` onto it. Set
   **Collision > Layer** to 5 only and **Mask** to 1 only, and put it in a
   group `foes` as you did the hero. Add these children:

   | Node | Type | Properties |
   | --- | --- | --- |
   | `Shape` | CollisionShape3D | **Shape:** New SphereShape3D, **Radius** 0.4; **Position** (0, 0.4, 0) |
   | `Shadow` | Sprite3D | as the hero's `Shadow`, but **Region > Rect** (0, 48, 64, 48), the small shadow |
   | `Picture` | AnimatedSprite3D | **Sprite Frames** `assets/art/mob_blob.tres`, **Animation** `idle`; **Offset** (0, 13); **Pixel Size** 0.0625; **Flags > Billboard** Y-Billboard, **Shaded** on, **Alpha Cut** Opaque Pre-Pass, **Texture Filter** Nearest; **Cast Shadow** Off; **Scale** (1, 1.155, 1) |
   | `Hurtbox` | Area3D | drag `scripts/hurtbox.gd` onto it; **Collision > Layer** 4 only, **Mask** none |
   | `Bite` | Area3D | drag `scripts/hitbox.gd` onto it; **Collision > Layer** none, **Mask** 3 only |
   | `Agent` | NavigationAgent3D | **Path Desired Distance** 0.3, **Target Desired Distance** 0.3, **Path Height Offset** 0.5; **Avoidance > Height** 0.8, **Radius** 0.4 |
   | `Voice` | AudioStreamPlayer | **Bus** `SFX` |
   | `Machine` | Node | drag `scripts/state_machine.gd` onto it |

   Give `Hurtbox` a **CollisionShape3D** child, New SphereShape3D,
   **Radius** 0.55, and `Bite` one with **Radius** 0.5, both at **Position**
   (0, 0.4, 0). Give `Machine` four **Node** children, as you did the
   hero's:

   | Node | Script | Goes To | Time Limit | Fallback |
   | --- | --- | --- | --- | --- |
   | `Wander` | `blob_states/wander.gd` | Chase | | |
   | `Chase` | `blob_states/chase.gd` | Wander, Lunge | | |
   | `Lunge` | `blob_states/lunge.gd` | Chase | 0.8 | Chase |
   | `Hurt` | `blob_states/hurt.gd` | Chase | 0.8 | Chase |

   Give `Lunge` a **Timer** child named `Cooldown`: **Process Callback**
   Physics, **Wait Time** 1, **One Shot** on. Select `Machine`: **Initial
   State** `Wander`, and **From Anywhere** one element, `Hurt`.

   ![The blob scene with Agent selected; Hurtbox, Bite, the four states and Cooldown are boxed in the Scene dock, and the Inspector boxes Path Desired Distance 0.3, Target Desired Distance 0.3 and Path Height Offset 0.5](../../docs/img/10/step-17.png)
5. **The navigation mesh.** Open `scenes/dungeon.tscn`. Put `Room`,
   `Torches`, `CrystalWest`, `PotWest` and `PotEast` each in a group
   `navigation`. Add a **NavigationRegion3D** child of `Dungeon` named
   `Navigation`, set its **Navigation Mesh** to New NavigationMesh, and
   click the mesh to open it: **Geometry > Parsed Geometry Type** Static
   Colliders, **Source Geometry Mode** Group With Children, **Source Group
   Name** `navigation`. Leave the rest. Then click **Bake NavigationMesh**
   above the 3D view: a cyan mesh covers the floor, with holes round the
   pillars, braziers, crystal and pots.

   ![The dungeon with Navigation selected: the baked cyan mesh lies on the floor with holes round the pillars and props, the five grouped nodes are boxed in the Scene dock, and the Inspector boxes Static Colliders, Group With Children and navigation](../../docs/img/10/step-17-navigation.png)
6. Add `blob.tscn` as a child of `Dungeon` with **Instantiate Child
   Scene**, named `Blob` at (10.5, 0, 3.5), and drag it just above `Hero`.
   Add an **AudioStreamPlayer** child named `LoseSound`: **Stream**
   `assets/audio/sfx_lose.wav`, **Bus** `SFX`, **Process > Mode** Always.
7. Replace `scripts/dungeon.gd` with the last block.

**Code:** `scripts/blob.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Blob
extends CharacterBody3D
## The mire blob, the first foe. Its Machine decides what it does: wander
## near home, chase the nearest hero along the navigation mesh, lunge when
## near, and flinch when hit, or burst on its last hit. Its Bite is a Hitbox
## that reaches the heroes' hurtboxes; the sword reaches its Hurtbox.

## Emitted when the blob bursts, just before it is gone. Its Hurt state
## emits it, not this script: the @warning_ignore tells the editor that is
## meant.
@warning_ignore("unused_signal")
signal fell

const FLASH_SHADER := preload("res://shaders/sprite_flash.gdshader")
## How long a hit's flash takes to fade, in seconds.
const FLASH_TIME := 0.15

## Hits it takes to burst.
@export var health := 3
## Speeds, in metres a second: hopping about, and after a hero.
@export var wander_speed := 0.8
@export var chase_speed := 2.0
## How near a hero must come for the blob to give chase, and how far away
## they must get for it to give up, in metres.
@export var sight := 4.0
@export var give_up := 6.0
## How near it must be to lunge, in metres.
@export var lunge_range := 1.6

## Where it wanders about: where it started.
var home := Vector3.ZERO

@onready var agent: NavigationAgent3D = $Agent
@onready var _picture: AnimatedSprite3D = $Picture
@onready var _material := ShaderMaterial.new()
@onready var _machine: StateMachine = $Machine
@onready var _bite: Hitbox = $Bite
@onready var _voice: AudioStreamPlayer = $Voice


func _ready() -> void:
	home = global_position
	# The flash shader, as on the hero's doll: a material of its own, which
	# _process() hands the frame's sheet.
	_material.shader = FLASH_SHADER
	_picture.material_override = _material
	($Hurtbox as Hurtbox).hit.connect(_on_hit)


func _process(_delta: float) -> void:
	_material.set_shader_parameter(&"sprite_texture",
			_picture.sprite_frames.get_frame_texture(_picture.animation, _picture.frame))


func _physics_process(delta: float) -> void:
	_machine.physics_update(delta)
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * delta
	move_and_slide()


## The nearest hero, or null if there is none.
func nearest_hero() -> Node3D:
	var nearest: Node3D = null
	for hero: Node3D in get_tree().get_nodes_in_group(&"heroes"):
		if nearest == null or distance_to(hero) < distance_to(nearest):
			nearest = hero
	return nearest


## How far away `other` is along the ground, in metres.
func distance_to(other: Node3D) -> float:
	var gap := other.global_position - global_position
	return Vector2(gap.x, gap.z).length()


## Hops towards `point` along the navigation mesh at `speed`. Returns true
## once it is there, or as near as the mesh lets it go.
func go_to(point: Vector3, speed: float) -> bool:
	agent.target_position = point
	if agent.is_navigation_finished():
		stop()
		return true
	var way := agent.get_next_path_position() - global_position
	way.y = 0.0
	walk(way.normalized(), speed)
	return false


## Moves the way `direction` points at `speed`, facing it.
func walk(direction: Vector3, speed: float) -> void:
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	face(direction)


## Stands still on the ground.
func stop() -> void:
	velocity.x = 0.0
	velocity.z = 0.0


## Turns left or right: the sheet's blob looks right, so left is flipped.
func face(way: Vector3) -> void:
	if absf(way.x) > 0.01:
		_picture.flip_h = way.x < 0.0


## Shows an action from its first frame, and returns how long it takes, in
## seconds.
func show_action(action: StringName) -> float:
	_picture.play(action)
	_picture.set_frame_and_progress(0, 0.0)
	var frames := _picture.sprite_frames
	var total := 0.0
	for i in frames.get_frame_count(action):
		total += frames.get_frame_duration(action, i)
	return total / frames.get_animation_speed(action)


## Bites whatever hero is in reach now, and says how many it bit.
func bite() -> int:
	return _bite.strike()


## Plays a sound from the blob.
func play_sound(stream: AudioStream) -> void:
	_voice.stream = stream
	_voice.play()


# A hit reached the blob's hurtbox: it loses health, flashes and flinches,
# or bursts. A blob already bursting takes no more.
func _on_hit(damage: int, _from: Vector3) -> void:
	if health <= 0:
		return
	health -= damage
	create_tween().tween_method(_flash, 1.0, 0.0, FLASH_TIME)
	_machine.transition_to(&"Hurt")


func _flash(amount: float) -> void:
	_material.set_shader_parameter(&"flash", amount)
```

`scripts/blob_state.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name BlobState
extends State
## A state of the mire blob. It reaches the blob, the root of its scene, as
## `blob`.

@onready var blob := owner as Blob
```

`scripts/blob_states/wander.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends BlobState
## Hops about near home, resting between hops, until a hero comes in sight.

## How far from home a hop may end, in metres.
const ROAM := 2.0
## The longest a hop may take, in seconds, in case its spot can't be reached.
const HOP_LIMIT := 3.0

var _spot := Vector3.ZERO
var _rest := 0.0
var _hop_time := 0.0


func enter(_previous: StringName) -> void:
	_rest_a_while()


func physics_update(delta: float) -> void:
	var hero := blob.nearest_hero()
	if hero != null and blob.distance_to(hero) <= blob.sight:
		machine.transition_to(&"Chase")
		return
	if _rest > 0.0:
		_rest -= delta
		if _rest <= 0.0:
			_hop_somewhere()
		return
	_hop_time += delta
	if blob.go_to(_spot, blob.wander_speed) or _hop_time > HOP_LIMIT:
		_rest_a_while()


func _rest_a_while() -> void:
	blob.stop()
	blob.show_action(&"idle")
	_rest = randf_range(0.5, 1.5)


# A spot 1 to 2 m from home, any way round.
func _hop_somewhere() -> void:
	var way := Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU)
	_spot = blob.home + way * randf_range(1.0, ROAM)
	_hop_time = 0.0
	blob.show_action(&"hop")
```

`scripts/blob_states/chase.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends BlobState
## Hops after the nearest hero along the navigation mesh, round whatever is
## in the way, and lunges once near. A hero who gets far enough away is lost.


func enter(_previous: StringName) -> void:
	blob.show_action(&"hop")


func physics_update(_delta: float) -> void:
	var hero := blob.nearest_hero()
	if hero == null or blob.distance_to(hero) > blob.give_up:
		machine.transition_to(&"Wander")
		return
	# Near enough: lunge, unless the last lunge is still being rested off.
	if blob.distance_to(hero) <= blob.lunge_range:
		machine.transition_to(&"Lunge")
	if machine.state == self:
		blob.go_to(hero.global_position, blob.chase_speed)
```

`scripts/blob_states/lunge.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends BlobState
## A leap at the hero: a crouch that warns them, a spring that bites, and a
## landing. Then a rest, its Cooldown, before the next.

const SOUND := preload("res://assets/audio/sfx_blob.wav")
## When the leap starts, after the crouch frame, and how long it flies, in
## seconds: the spring and flight frames.
const LEAP_AT := 0.14
const LEAP_TIME := 0.2
## How fast the leap goes, in metres a second.
const LEAP_SPEED := 6.0

var _way := Vector3.ZERO
var _time := 0.0
var _length := 0.0
var _bitten := false

@onready var _cooldown: Timer = $Cooldown


func can_enter() -> bool:
	return _cooldown.is_stopped()


func enter(_previous: StringName) -> void:
	blob.stop()
	# The leap goes where the hero stands now: they can step out of its way.
	var hero := blob.nearest_hero()
	var gap := hero.global_position - blob.global_position if hero != null else Vector3.ZERO
	_way = Vector3(gap.x, 0.0, gap.z).normalized()
	blob.face(_way)
	_time = 0.0
	_bitten = false
	_length = blob.show_action(&"lunge")
	blob.play_sound(SOUND)


func exit() -> void:
	_cooldown.start()


func physics_update(delta: float) -> void:
	_time += delta
	if _time >= LEAP_AT and _time < LEAP_AT + LEAP_TIME:
		blob.walk(_way, LEAP_SPEED)
		# One bite a leap.
		if not _bitten:
			_bitten = blob.bite() > 0
	else:
		blob.stop()
	if _time >= _length:
		machine.transition_to(&"Chase")
```

`scripts/blob_states/hurt.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends BlobState
## Hit: the blob flinches and gives chase again, or, on its last hit, bursts
## and is gone.

const HIT_SOUND := preload("res://assets/audio/sfx_hit.wav")
const BURST_SOUND := preload("res://assets/audio/sfx_enemy_fall.wav")

var _left := 0.0
var _bursting := false


func enter(_previous: StringName) -> void:
	blob.stop()
	_bursting = blob.health <= 0
	if _bursting:
		_left = blob.show_action(&"burst")
		blob.play_sound(BURST_SOUND)
	else:
		_left = blob.show_action(&"hurt")
		blob.play_sound(HIT_SOUND)


func physics_update(delta: float) -> void:
	_left -= delta
	if _left > 0.0:
		return
	if _bursting:
		blob.fell.emit()
		blob.queue_free()
		# Once only: the blob is gone at the end of this frame.
		_left = INF
	else:
		machine.transition_to(&"Chase")
```

Replace `scripts/dungeon.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The dungeon: the scene the game plays in. It draws its 3D at the menus'
## pixel size, so the blocks are pixel art like everything else. The hero
## starts where the save says, and a save records where they stand. A hero
## out of hearts ends the run.

@onready var _hero: Hero = $Hero
@onready var _camera: FollowCamera = $Camera
@onready var _end_screen: EndScreen = $EndScreen
@onready var _lose_sound: AudioStreamPlayer = $LoseSound


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	_hero.fell.connect(_on_hero_fell)
	# A new run leaves the hero where the scene has them; Continue puts them
	# back where they were.
	if Game.has_spot():
		_hero.place(Game.spot(), Game.heading())
		# The camera looked at the scene's spot in its own _ready; look at the
		# hero's at once instead of gliding there.
		_camera.jump()
	print("Dungeon Dash ready: slot %d, floor %d, %d half hearts, %d coins, %d keys" % [
			Saves.slot, Game.floor_number(), Game.hearts(), Game.coins(), Game.keys()])
	get_window().size_changed.connect(_fit_pixels)
	_fit_pixels()


# The window shows the 320x180 menus scaled up a whole number of times: 4 in
# a 1280x720 window, 6 at 1920x1080. Drawing the 3D at one over that keeps
# one 3D pixel the size of one menu pixel at any window size.
func _fit_pixels() -> void:
	var factor := get_window().get_stretch_transform().x.x
	get_viewport().scaling_3d_scale = 1.0 / factor


# Just before a save: where the hero stands is where Continue will put them.
func _on_saving() -> void:
	Game.set_spot(_hero.position, _hero.heading())


# The hero is out of hearts: the run is lost. The end screen pauses the game,
# and the music with it; the sound plays on through the pause.
func _on_hero_fell() -> void:
	_lose_sound.play()
	_end_screen.open("Fallen", "The dungeon keeps you this time.")
```

**Why it works:** baking turns the colliders of the grouped nodes into a
mesh of the floor the blob can stand on, shrunk by the agent radius (0.5 m)
from every wall, pillar and prop, so a path along it never clips one. The
props are sprites, so Static Colliders is what makes them holes. Each frame
the Chase state hands the agent the hero's position, and the blob walks to
the next point of the agent's path, round the pillar rather than into it.
The baked mesh lies half a metre above the floor (measured), so **Path
Height Offset** 0.5 brings its points down to the blob's feet, where its
distances are measured. The machine is step 14's: the blob's states only
say what it does. Its Bite and Hurtbox are step 15's Hitbox and Hurtbox on
the other layers, and the hero's own `_on_hit()` decides what a bite does.
The dungeon listens for the hero's `fell` and opens the end screen, which
pauses the game; the lose sound is set to play through the pause.

**Checkpoint:** press **F5**, choose **New Game**, a slot and **Done**.

1. The blob sits by the right-hand pillar, hopping about now and then.
2. Walk towards it: within 4 m it hops after you. Stand behind the
   pillar, against the back wall: it comes round the pillar's side to you
   rather than pushing into it.
3. Stand still near it: it crouches, springs with a squelch, and half a
   heart goes as you flash.
4. Face it and press **J** three times: it flinches twice and bursts.
5. Press **Esc**, **Return to Title**, and start a new game. Let the blob
   bite you six times: you fall, the end screen says **Fallen**, and
   **Title** takes you back.

![The blob in mid-leap at the hero, three full hearts still on the HUD](../../docs/img/10/step-17-game.png)

![The end screen over the darkened dungeon: Fallen, The dungeon keeps you this time, and a Title button](../../docs/img/10/step-17-game-lose.png)

**If it goes wrong:** *the blob hops on the spot and never comes, with no
error:* the navigation mesh isn't baked, so the agent has no path. Select
`Navigation` and click **Bake NavigationMesh**; the floor should turn cyan.
Bake again whenever you move a block or a prop.

**Solution:** [solutions/step-17/](solutions/step-17/)

### Step 18: Hits that feel hard

**Goal:** make blows land: the game holds still for a twentieth of a second
when one does, the camera shakes, and whoever is hit is thrown back.

**Nodes and settings:**

1. Make a script on its own, `res://scripts/feel.gd`, inheriting `Node`,
   with the first block of code below. Open **Project > Project Settings >
   Globals > Autoload**, click **Select Script/Scene**, pick
   `scripts/feel.gd` and click **Open**: it joins the list last, as
   `Feel`, after `Game`.

   ![The Autoload list with Feel boxed, last, after Game](../../docs/img/10/step-18.png)
2. Replace `scripts/follow_camera.gd`, `scripts/hero.gd`,
   `scripts/hero_states/hurt.gd`, `scripts/blob.gd` and
   `scripts/blob_states/hurt.gd` with the next five blocks. No scene
   changes.

**Code:** `scripts/feel.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## Game feel, for any scene to use: a hit-stop, which holds the whole game
## still for a moment so a blow lands hard, and a shake, which the camera
## listens for. An autoload, reached as Feel.

## Something asked for a shake of about this many texels, dying away.
signal shaken(texels: float)

# Hit-stops running now. Two can overlap; the game runs again once the last
# of them ends.
var _stops := 0


## Holds the game still for `seconds` of real time: the time scale goes to
## 0, so nothing moves, counts down or animates.
func hit_stop(seconds: float) -> void:
	_stops += 1
	Engine.time_scale = 0.0
	# A timer that ignores the time scale, or it would stand still too.
	await get_tree().create_timer(seconds, true, false, true).timeout
	_stops -= 1
	if _stops == 0:
		Engine.time_scale = 1.0


## Asks the camera for a shake of about `texels` pixels each way.
func shake(texels: float) -> void:
	shaken.emit(texels)
```

Replace `scripts/follow_camera.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name FollowCamera
extends Camera3D
## The dungeon's camera. It drifts after `target`, never turning, and moves
## only in whole texels: steps of exactly one pixel of the 3D picture at the
## spot it looks at, so the blocks' pixels move together instead of
## crawling as it goes. It shakes when Feel asks, by whole texels too.

## The 3D picture is 180 pixels tall (step 5).
const ROWS := 180.0

## What the camera follows.
@export var target: Node3D
## The spot the camera looks at where the scene places it: the room's middle.
@export var centre := Vector3(6.5, 0, 4.5)
## How far the spot looked at may drift from `centre`, in metres: x east and
## west, y north and south.
@export var reach := Vector2(1.5, 1.0)
## How quickly the camera catches up with the target: higher is quicker.
@export var speed := 4.0
## How fast a shake dies away, in texels a second.
@export var shake_fade := 16.0

var _home := Vector3.ZERO
var _focus := Vector3.ZERO
var _texel := 0.0
# How far the shake throws the picture now, in texels.
var _shake := 0.0


func _ready() -> void:
	_home = position
	# One pixel of the picture, in metres, at the spot looked at: the
	# picture's height at that distance over its rows.
	var depth := _home.distance_to(centre)
	_texel = 2.0 * depth * tan(deg_to_rad(fov) / 2.0) / ROWS
	Feel.shaken.connect(_on_shaken)
	jump()


## Looks at the target's spot at once, without gliding there: for a loaded
## game or a new room.
func jump() -> void:
	_focus = _aim()
	_place()


func _process(delta: float) -> void:
	_focus = _focus.lerp(_aim(), 1.0 - exp(-speed * delta))
	_place()
	_shake = move_toward(_shake, 0.0, shake_fade * delta)
	_jolt()


# Where the camera wants to look: at the target, no further than `reach`
# from the room's middle.
func _aim() -> Vector3:
	if target == null:
		return centre
	var spot := target.global_position - centre
	return centre + Vector3(clampf(spot.x, -reach.x, reach.x), 0.0,
			clampf(spot.z, -reach.y, reach.y))


# Slides the camera across its own view, never toward the room or away from
# it, so everything keeps its distance in the picture, and only by whole
# texels, so the picture moves by whole pixels.
func _place() -> void:
	var drift := _focus - centre
	# East and west is the camera's own X. Its own Y climbs as it leans back,
	# so to look a metre further south it slides sin(30°) = 0.5 m down that
	# Y; basis.z.y is that sine.
	var across := snappedf(drift.x, _texel)
	var up := snappedf(-drift.z * basis.z.y, _texel)
	position = _home + basis.x * across + basis.y * up


# A bigger shake takes over from a smaller one; a smaller one adds nothing.
func _on_shaken(texels: float) -> void:
	_shake = maxf(_shake, texels)


# Throws the picture a whole number of texels each way, up to the shake's
# size. The offsets move the camera along its own X and Y, as _place() does,
# without touching its position.
func _jolt() -> void:
	var most := roundi(_shake)
	h_offset = randi_range(-most, most) * _texel
	v_offset = randi_range(-most, most) * _texel
```

Replace `scripts/hero.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hero
extends CharacterBody3D
## The hero. Their Machine decides what they do, one state at a time; the
## states move them with walk() and stop(), and show it with show_action().
## Their sword's reach is a Hitbox, and hits reach them through a Hurtbox.
## A blow that lands, either way, brings a hit-stop and a shake, and a hit
## throws them back.
## They walk the way the stick or keys point, in eight directions, as the
## camera sees it: up walks away from the camera.

## Emitted once the hero has fallen for good, out of hearts. The Down state
## emits it, not this script: the @warning_ignore tells the editor that is
## meant.
@warning_ignore("unused_signal")
signal fell

## How long a hit's flash takes to fade, in seconds.
const FLASH_TIME := 0.2
## How long a blow that lands holds the game still: a twentieth of a second.
const HIT_STOP := 0.05
## How far the camera shakes, in texels: for a blow the hero lands, and for
## one they take.
const SHAKE_DEALT := 2.0
const SHAKE_TAKEN := 4.0
## How fast a hit throws the hero back at first, in metres a second, and how
## quickly that dies away, in metres a second each second.
const KNOCKBACK := 6.0
const KNOCKBACK_DRAG := 30.0

## Walking speed, in metres a second.
@export var speed := 3.0

## While on, hits can't hurt the hero: during a dodge.
var invulnerable := false
## The way and speed the last hit threw the hero; the Hurt state spends it.
var knockback := Vector3.ZERO

@onready var _doll: Doll = $Doll
@onready var _machine: StateMachine = $Machine
@onready var _voice: AudioStreamPlayer = $Voice
@onready var _sword: Hitbox = $SwordHit
@onready var _grace: Timer = $Grace


func _ready() -> void:
	($Hurtbox as Hurtbox).hit.connect(_on_hit)


func _physics_process(delta: float) -> void:
	# The state sets the speed along the ground; falling is the same in every
	# state.
	_machine.physics_update(delta)
	# The sword's reach turns with the hero, so it is in front of them by the
	# time a swing strikes.
	_sword.rotation.y = atan2(heading().x, heading().z)
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * delta
	move_and_slide()


## The way the stick or keys point, along the ground, as the camera sees it;
## zero when they rest.
func input_direction() -> Vector3:
	var input := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	return _from_camera(input)


## Walks the way `direction` points, facing it.
func walk(direction: Vector3) -> void:
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	_doll.heading = direction


## Stands still on the ground.
func stop() -> void:
	velocity.x = 0.0
	velocity.z = 0.0


## Turns to face a way along the ground.
func face(way: Vector3) -> void:
	_doll.heading = way


## Shows an action from its first frame, and returns how long it takes, in
## seconds.
func show_action(action: String) -> float:
	_doll.start(action)
	return _doll.length(action)


## Swings the sword's reach: hurts whatever is in front of the hero now. A
## blow that lands holds the game still a moment and shakes the camera.
func strike() -> void:
	if _sword.strike() > 0:
		Feel.hit_stop(HIT_STOP)
		Feel.shake(SHAKE_DEALT)


## Slides the way the last hit threw the hero, slowing to a stop.
func reel(delta: float) -> void:
	velocity.x = knockback.x
	velocity.z = knockback.z
	knockback = knockback.move_toward(Vector3.ZERO, KNOCKBACK_DRAG * delta)


## Plays a sound from the hero.
func play_sound(stream: AudioStream) -> void:
	_voice.stream = stream
	_voice.play()


## The way the hero faces along the ground.
func heading() -> Vector3:
	return _doll.heading


## Puts the hero somewhere at once, standing still, facing a way along the
## ground.
func place(at: Vector3, way: Vector3) -> void:
	position = at
	velocity = Vector3.ZERO
	_doll.heading = way


# A hit reached the hero's hurtbox. During a dodge, for a moment after the
# last hit, or once fallen, it does nothing; else it takes its half hearts,
# flashes the hero white, holds the game still, shakes the camera and sends
# them reeling away from where it came.
func _on_hit(damage: int, from: Vector3) -> void:
	if invulnerable or not _grace.is_stopped() or _machine.state.name == &"Down":
		return
	Game.add_hearts(-damage)
	_grace.start()
	var away := global_position - from
	knockback = Vector3(away.x, 0.0, away.z).normalized() * KNOCKBACK
	create_tween().tween_method(_doll.flash, 1.0, 0.0, FLASH_TIME)
	Feel.hit_stop(HIT_STOP)
	Feel.shake(SHAKE_TAKEN)
	_machine.transition_to(&"Hurt")


# A direction on the ground for the stick's or keys' input, as the camera sees
# it: (0, -1), up, is away from the camera.
func _from_camera(input: Vector2) -> Vector3:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return Vector3(input.x, 0.0, input.y)
	var view := camera.global_basis
	var right := Vector3(view.x.x, 0.0, view.x.z).normalized()
	var back := Vector3(view.z.x, 0.0, view.z.z).normalized()
	return right * input.x + back * input.y
```

Replace `scripts/hero_states/hurt.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## Reeling from a hit, thrown back by it. Any state may come here; once it
## has played, the hero stands again, or falls if no hearts are left.

const SOUND := preload("res://assets/audio/sfx_hurt.wav")

var _left := 0.0


# A fallen hero can't be hurt again.
func can_enter() -> bool:
	return machine.state == null or machine.state.name != &"Down"


func enter(_previous: StringName) -> void:
	hero.stop()
	_left = hero.show_action("hurt")
	hero.play_sound(SOUND)


func physics_update(delta: float) -> void:
	hero.reel(delta)
	_left -= delta
	if _left <= 0.0:
		if Game.hearts() <= 0:
			machine.transition_to(&"Down")
		else:
			finish()
```

Replace `scripts/blob.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Blob
extends CharacterBody3D
## The mire blob, the first foe. Its Machine decides what it does: wander
## near home, chase the nearest hero along the navigation mesh, lunge when
## near, and flinch when hit, thrown back, or burst on its last hit. Its Bite
## is a Hitbox that reaches the heroes' hurtboxes; the sword reaches its
## Hurtbox.

## Emitted when the blob bursts, just before it is gone. Its Hurt state
## emits it, not this script: the @warning_ignore tells the editor that is
## meant.
@warning_ignore("unused_signal")
signal fell

const FLASH_SHADER := preload("res://shaders/sprite_flash.gdshader")
## How long a hit's flash takes to fade, in seconds.
const FLASH_TIME := 0.15
## How fast a hit throws the blob back at first, in metres a second, and how
## quickly that dies away, in metres a second each second.
const KNOCKBACK := 8.0
const KNOCKBACK_DRAG := 30.0

## Hits it takes to burst.
@export var health := 3
## Speeds, in metres a second: hopping about, and after a hero.
@export var wander_speed := 0.8
@export var chase_speed := 2.0
## How near a hero must come for the blob to give chase, and how far away
## they must get for it to give up, in metres.
@export var sight := 4.0
@export var give_up := 6.0
## How near it must be to lunge, in metres.
@export var lunge_range := 1.6

## Where it wanders about: where it started.
var home := Vector3.ZERO
## The way and speed the last hit threw the blob; the Hurt state spends it.
var knockback := Vector3.ZERO

@onready var agent: NavigationAgent3D = $Agent
@onready var _picture: AnimatedSprite3D = $Picture
@onready var _material := ShaderMaterial.new()
@onready var _machine: StateMachine = $Machine
@onready var _bite: Hitbox = $Bite
@onready var _voice: AudioStreamPlayer = $Voice


func _ready() -> void:
	home = global_position
	# The flash shader, as on the hero's doll: a material of its own, which
	# _process() hands the frame's sheet.
	_material.shader = FLASH_SHADER
	_picture.material_override = _material
	($Hurtbox as Hurtbox).hit.connect(_on_hit)


func _process(_delta: float) -> void:
	_material.set_shader_parameter(&"sprite_texture",
			_picture.sprite_frames.get_frame_texture(_picture.animation, _picture.frame))


func _physics_process(delta: float) -> void:
	_machine.physics_update(delta)
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * delta
	move_and_slide()


## The nearest hero, or null if there is none.
func nearest_hero() -> Node3D:
	var nearest: Node3D = null
	for hero: Node3D in get_tree().get_nodes_in_group(&"heroes"):
		if nearest == null or distance_to(hero) < distance_to(nearest):
			nearest = hero
	return nearest


## How far away `other` is along the ground, in metres.
func distance_to(other: Node3D) -> float:
	var gap := other.global_position - global_position
	return Vector2(gap.x, gap.z).length()


## Hops towards `point` along the navigation mesh at `speed`. Returns true
## once it is there, or as near as the mesh lets it go.
func go_to(point: Vector3, speed: float) -> bool:
	agent.target_position = point
	if agent.is_navigation_finished():
		stop()
		return true
	var way := agent.get_next_path_position() - global_position
	way.y = 0.0
	walk(way.normalized(), speed)
	return false


## Moves the way `direction` points at `speed`, facing it.
func walk(direction: Vector3, speed: float) -> void:
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	face(direction)


## Stands still on the ground.
func stop() -> void:
	velocity.x = 0.0
	velocity.z = 0.0


## Turns left or right: the sheet's blob looks right, so left is flipped.
func face(way: Vector3) -> void:
	if absf(way.x) > 0.01:
		_picture.flip_h = way.x < 0.0


## Shows an action from its first frame, and returns how long it takes, in
## seconds.
func show_action(action: StringName) -> float:
	_picture.play(action)
	_picture.set_frame_and_progress(0, 0.0)
	var frames := _picture.sprite_frames
	var total := 0.0
	for i in frames.get_frame_count(action):
		total += frames.get_frame_duration(action, i)
	return total / frames.get_animation_speed(action)


## Bites whatever hero is in reach now, and says how many it bit.
func bite() -> int:
	return _bite.strike()


## Slides the way the last hit threw the blob, slowing to a stop.
func reel(delta: float) -> void:
	velocity.x = knockback.x
	velocity.z = knockback.z
	knockback = knockback.move_toward(Vector3.ZERO, KNOCKBACK_DRAG * delta)


## Plays a sound from the blob.
func play_sound(stream: AudioStream) -> void:
	_voice.stream = stream
	_voice.play()


# A hit reached the blob's hurtbox: it loses health, flashes and flinches,
# thrown away from where the hit came, or bursts. A blob already bursting
# takes no more.
func _on_hit(damage: int, from: Vector3) -> void:
	if health <= 0:
		return
	health -= damage
	var away := global_position - from
	knockback = Vector3(away.x, 0.0, away.z).normalized() * KNOCKBACK
	create_tween().tween_method(_flash, 1.0, 0.0, FLASH_TIME)
	_machine.transition_to(&"Hurt")


func _flash(amount: float) -> void:
	_material.set_shader_parameter(&"flash", amount)
```

Replace `scripts/blob_states/hurt.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends BlobState
## Hit: the blob flinches, thrown back, and gives chase again, or, on its
## last hit, bursts and is gone.

const HIT_SOUND := preload("res://assets/audio/sfx_hit.wav")
const BURST_SOUND := preload("res://assets/audio/sfx_enemy_fall.wav")

var _left := 0.0
var _bursting := false


func enter(_previous: StringName) -> void:
	blob.stop()
	_bursting = blob.health <= 0
	if _bursting:
		_left = blob.show_action(&"burst")
		blob.play_sound(BURST_SOUND)
	else:
		_left = blob.show_action(&"hurt")
		blob.play_sound(HIT_SOUND)


func physics_update(delta: float) -> void:
	blob.reel(delta)
	_left -= delta
	if _left > 0.0:
		return
	if _bursting:
		blob.fell.emit()
		blob.queue_free()
		# Once only: the blob is gone at the end of this frame.
		_left = INF
	else:
		machine.transition_to(&"Chase")
```

**Why it works:** `Engine.time_scale` multiplies every delta the game
gets. At 0, physics frames still come but with a delta of 0, so nothing
moves, counts down or animates: the blow's white flash hangs on screen.
The timer that ends the stop is made with `ignore_time_scale` on, so it
counts real time; two stops that overlap are counted, and the last to end
sets the time going again. A shake is only a number of texels: the camera
picks a whole number of them each way every frame, smaller as it dies
away, and puts them in `h_offset` and `v_offset`, which Godot adds to the
camera's position along its own X and Y. Whole texels keep step 13's
steady pixels. Knockback is a velocity away from where the blow came from
(the hitbox's position), which the Hurt state hands to `move_and_slide()`
and lets fade, so walls still stop it.

**Checkpoint:** press **F5**, choose **New Game**, a slot and **Done**.

1. Walk to the blob and hit it with **J**: each hit lands with a tiny
   freeze, the picture jumps a pixel or two, and the blob is knocked back
   about a metre.
2. Let it bite you: a longer jolt, and you are thrown a step away from it.
3. The pixels of the blocks hold steady while the camera shakes.

![The moment a sword hit lands: the blob white beside the hero, the game held still and the room thrown a few pixels aside](../../docs/img/10/step-18-game.png)

**If it goes wrong:** *the first hit freezes the game for good:* the
timer in `hit_stop()` lacks its last argument, `true`, which makes it
ignore the time scale. A plain timer stands still with the rest of the
game: a probe's never fired in two seconds at a time scale of 0.

**Solution:** [solutions/step-18/](solutions/step-18/)

### Step 19: An archer

**Goal:** add the bone archer, which keeps its distance, aims only at a
hero it can see past the pillars, glints before it shoots, and looses
arrows that fly straight until they hit the hero or a wall.

**Nodes and settings:**

1. **What foes share.** Make a script on its own, `res://scripts/foe.gd`,
   inheriting `CharacterBody3D`, with the first block of code below.
   Replace `scripts/blob.gd` with the second block: the blob now extends
   `Foe` and keeps only what is its own. `blob.tscn` doesn't change; its
   **Health** now shows under **Foe** in the Inspector.
2. Make `res://scripts/arrow.gd`, inheriting `Area3D`, with the third
   block, `res://scripts/archer.gd`, inheriting `CharacterBody3D`, with the
   fourth, and `res://scripts/archer_state.gd`, inheriting `Node`, with the
   fifth. Make a folder `scripts/archer_states` and in it five scripts
   inheriting `Node`: `watch.gd`, `retreat.gd`, `aim.gd`, `shoot.gd` and
   `hurt.gd`, with the last five blocks.
3. **The arrow.** Choose **Scene > New Scene**, click **Other Node**, pick
   **Area3D**, rename it `Arrow` and save it as `res://scenes/arrow.tscn`.
   Drag `scripts/arrow.gd` onto it. Set **Collision > Layer** to none and
   **Mask** to 1 and 3, the world and the heroes' hurtboxes, and turn
   **Monitorable** off: nothing looks for arrows. Add these children:

   | Node | Type | Properties |
   | --- | --- | --- |
   | `Shape` | CollisionShape3D | **Shape:** New SphereShape3D, **Radius** 0.1 |
   | `Picture` | Sprite3D | **Texture** `assets/art/fx_arrow.png`; **Animation > HFrames** 8; **Pixel Size** 0.0625; **Flags > Billboard** Y-Billboard, **Shaded** on, **Alpha Cut** Opaque Pre-Pass, **Texture Filter** Nearest; **Cast Shadow** Off; **Scale** (1, 1.155, 1) |
   | `Shadow` | Sprite3D | as the blob's `Shadow`, but **Position** (0, -0.93, 0) and **Scale** (0.5, 0.5, 0.5): a small shadow on the floor under an arrow flying 0.95 m up |

   The sheet holds eight arrows: frame 0 points right, and each next one
   an eighth of a turn further round, clockwise on screen.
4. **The archer.** Make a new scene with a **CharacterBody3D** root named
   `Archer`, saved as `res://scenes/archer.tscn`. Drag `scripts/archer.gd`
   onto it and set **Foe > Health** to 2. Set **Collision > Layer** to 5
   only and **Mask** to 1 only, and put it in the group `foes`. Add these
   children:

   | Node | Type | Properties |
   | --- | --- | --- |
   | `Shape` | CollisionShape3D | as the hero's: New CapsuleShape3D, **Radius** 0.3, **Height** 1.6; **Position** (0, 0.8, 0) |
   | `Shadow` | Sprite3D | as the hero's `Shadow` |
   | `Doll` | Node3D | drag `scripts/doll.gd` onto it; **Scale** (1, 1.155, 1) |
   | `Glint` | AnimatedSprite3D | **Sprite Frames** `assets/art/fx_telegraph.tres`, **Animation** `glint`; **Pixel Size** 0.0625; **Flags > Billboard** Enabled, **No Depth Test** on, **Texture Filter** Nearest; **Cast Shadow** Off; **Position** (0, 0.95, 0.4); **Visible** off |
   | `Sight` | RayCast3D | **Position** (0, 0.95, 0); leave **Collision Mask** at 1 only, the world |
   | `Hurtbox` | Area3D | drag `scripts/hurtbox.gd` onto it; **Collision > Layer** 4 only, **Mask** none |
   | `Agent` | NavigationAgent3D | **Path Desired Distance** 0.3, **Target Desired Distance** 0.3, **Path Height Offset** 0.5; **Avoidance > Height** 1.6, **Radius** 0.3 |
   | `Voice` | AudioStreamPlayer | **Bus** `SFX` |
   | `Machine` | Node | drag `scripts/state_machine.gd` onto it |

   Give `Doll` three layers set as the hero's `Body` in step 6, each with
   **Animation** `idle_down`:

   | Layer | Sprite Frames | Sorting Offset |
   | --- | --- | --- |
   | `Body` | `char_archer_0bas_skel_v01.tres` | 0 |
   | `Hood` | `char_archer_1out_hood_v01.tres` | 0.01 |
   | `Bow` | `char_archer_6tla_bow_v01.tres` | 0.02 |

   Give `Hurtbox` a **CollisionShape3D** child the same as `Shape`. Give
   `Machine` five **Node** children:

   | Node | Script | Goes To | Time Limit | Fallback |
   | --- | --- | --- | --- | --- |
   | `Watch` | `archer_states/watch.gd` | Retreat, Aim | | |
   | `Retreat` | `archer_states/retreat.gd` | Watch | 1.4 | Watch |
   | `Aim` | `archer_states/aim.gd` | Shoot, Watch | 0.9 | Watch |
   | `Shoot` | `archer_states/shoot.gd` | Watch | 0.6 | Watch |
   | `Hurt` | `archer_states/hurt.gd` | Watch | 1.5 | Watch |

   Give `Retreat` and `Aim` each a **Timer** child named `Cooldown`:
   **Process Callback** Physics, **One Shot** on, **Wait Time** 1 for
   Retreat's and 1.5 for Aim's. Select `Machine`: **Initial State**
   `Watch`, and **From Anywhere** one element, `Hurt`.

   ![The archer scene with Sight selected; Glint, Sight, Hurtbox, Agent and the five states are boxed in the Scene dock, and the Inspector boxes Collision Mask with only layer 1 lit and Position (0, 0.95, 0)](../../docs/img/10/step-19.png)
5. Open `scenes/dungeon.tscn` and add `archer.tscn` as a child of
   `Dungeon` with **Instantiate Child Scene**, named `Archer` at (3, 0,
   1.5), north of the west pillar, and drag it just above `Hero`. From
   where the hero starts, the pillar hides it.

**Code:** `scripts/foe.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Foe
extends CharacterBody3D
## What every foe shares: health, a Machine of states, a Hurtbox that takes
## hits and a Hurt state they send it to, knockback, a Voice, and finding
## heroes and walking to them along the navigation mesh with its Agent. Each
## kind of foe extends this with its own picture and its own moves.

## Emitted when the foe falls to its last hit, just before it is gone. Its
## Hurt state emits it, not this script: the @warning_ignore tells the
## editor that is meant.
@warning_ignore("unused_signal")
signal fell

## How long a hit's flash takes to fade, in seconds.
const FLASH_TIME := 0.15
## How fast a hit throws a foe back at first, in metres a second, and how
## quickly that dies away, in metres a second each second.
const KNOCKBACK := 8.0
const KNOCKBACK_DRAG := 30.0

## Hits it takes to fall.
@export var health := 3

## The way and speed the last hit threw the foe; its Hurt state spends it.
var knockback := Vector3.ZERO

@onready var agent: NavigationAgent3D = $Agent
@onready var _machine: StateMachine = $Machine
@onready var _voice: AudioStreamPlayer = $Voice


func _ready() -> void:
	($Hurtbox as Hurtbox).hit.connect(_on_hit)


func _physics_process(delta: float) -> void:
	_machine.physics_update(delta)
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * delta
	move_and_slide()


## The nearest hero, or null if there is none.
func nearest_hero() -> Node3D:
	var nearest: Node3D = null
	for hero: Node3D in get_tree().get_nodes_in_group(&"heroes"):
		if nearest == null or distance_to(hero) < distance_to(nearest):
			nearest = hero
	return nearest


## How far away `other` is along the ground, in metres.
func distance_to(other: Node3D) -> float:
	var gap := other.global_position - global_position
	return Vector2(gap.x, gap.z).length()


## The way to `other` along the ground, one metre long.
func way_to(other: Node3D) -> Vector3:
	var gap := other.global_position - global_position
	return Vector3(gap.x, 0.0, gap.z).normalized()


## Walks towards `point` along the navigation mesh at `speed`. Returns true
## once it is there, or as near as the mesh lets it go.
func go_to(point: Vector3, speed: float) -> bool:
	agent.target_position = point
	if agent.is_navigation_finished():
		stop()
		return true
	var way := agent.get_next_path_position() - global_position
	way.y = 0.0
	walk(way.normalized(), speed)
	return false


## Moves the way `direction` points at `speed`, facing it.
func walk(direction: Vector3, speed: float) -> void:
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	face(direction)


## Stands still on the ground.
func stop() -> void:
	velocity.x = 0.0
	velocity.z = 0.0


## Turns the foe's picture to face a way along the ground. Each kind of foe
## does it its own way.
func face(_way: Vector3) -> void:
	pass


## Turns the foe's picture towards white: 0 as it is, 1 all white. Each kind
## of foe does it its own way.
func flash(_amount: float) -> void:
	pass


## Slides the way the last hit threw the foe, slowing to a stop.
func reel(delta: float) -> void:
	velocity.x = knockback.x
	velocity.z = knockback.z
	knockback = knockback.move_toward(Vector3.ZERO, KNOCKBACK_DRAG * delta)


## Plays a sound from the foe.
func play_sound(stream: AudioStream) -> void:
	_voice.stream = stream
	_voice.play()


# A hit reached the foe's hurtbox: it loses health, flashes, and goes to its
# Hurt state, thrown away from where the hit came. A foe already falling
# takes no more.
func _on_hit(damage: int, from: Vector3) -> void:
	if health <= 0:
		return
	health -= damage
	var away := global_position - from
	knockback = Vector3(away.x, 0.0, away.z).normalized() * KNOCKBACK
	create_tween().tween_method(flash, 1.0, 0.0, FLASH_TIME)
	_machine.transition_to(&"Hurt")
```

Replace `scripts/blob.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Blob
extends Foe
## The mire blob. Its Machine decides what it does: wander near home, chase
## the nearest hero along the navigation mesh, lunge when near, and flinch
## when hit, thrown back, or burst on its last hit. Its Bite is a Hitbox that
## reaches the heroes' hurtboxes. What every foe does is in Foe.

const FLASH_SHADER := preload("res://shaders/sprite_flash.gdshader")

## Speeds, in metres a second: hopping about, and after a hero.
@export var wander_speed := 0.8
@export var chase_speed := 2.0
## How near a hero must come for the blob to give chase, and how far away
## they must get for it to give up, in metres.
@export var sight := 4.0
@export var give_up := 6.0
## How near it must be to lunge, in metres.
@export var lunge_range := 1.6

## Where it wanders about: where it started.
var home := Vector3.ZERO

@onready var _picture: AnimatedSprite3D = $Picture
@onready var _material := ShaderMaterial.new()
@onready var _bite: Hitbox = $Bite


func _ready() -> void:
	super()
	home = global_position
	# The flash shader, as on the hero's doll: a material of its own, which
	# _process() hands the frame's sheet.
	_material.shader = FLASH_SHADER
	_picture.material_override = _material


func _process(_delta: float) -> void:
	_material.set_shader_parameter(&"sprite_texture",
			_picture.sprite_frames.get_frame_texture(_picture.animation, _picture.frame))


## Turns left or right: the sheet's blob looks right, so left is flipped.
func face(way: Vector3) -> void:
	if absf(way.x) > 0.01:
		_picture.flip_h = way.x < 0.0


func flash(amount: float) -> void:
	_material.set_shader_parameter(&"flash", amount)


## Shows an action from its first frame, and returns how long it takes, in
## seconds.
func show_action(action: StringName) -> float:
	_picture.play(action)
	_picture.set_frame_and_progress(0, 0.0)
	var frames := _picture.sprite_frames
	var total := 0.0
	for i in frames.get_frame_count(action):
		total += frames.get_frame_duration(action, i)
	return total / frames.get_animation_speed(action)


## Bites whatever hero is in reach now, and says how many it bit.
func bite() -> int:
	return _bite.strike()
```

`scripts/arrow.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Arrow
extends Area3D
## An arrow: it flies straight along the ground until it meets a hero's
## hurtbox, which it hurts, or a wall, and then it is gone. Its Collision Mask
## is the world and the heroes' hurtboxes, so it passes over foes.

## How fast it flies, in metres a second.
const SPEED := 7.0
## How long it may fly before it is gone anyway, in seconds.
const LIFETIME := 3.0
## The camera looks down at 30°, so a step towards it shows on screen at
## half its length: sin 30°.
const SQUASH := 0.5

## How many half hearts it takes.
@export var damage := 1

var _way := Vector3.RIGHT
var _flown := 0.0


func _ready() -> void:
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	position += _way * SPEED * delta
	_flown += delta
	if _flown >= LIFETIME:
		queue_free()


## Sets the arrow off from `from`, in its parent's space, flying along the
## ground the way `way` points. Call it before adding the arrow to the tree.
func launch(from: Vector3, way: Vector3) -> void:
	position = from
	_way = Vector3(way.x, 0.0, way.z).normalized()
	($Picture as Sprite3D).frame = frame_for(_way)


## The sheet's frame for an arrow flying `way`: frame 0 points right, and
## each next frame an eighth of a turn further round, clockwise on screen.
## The angle is measured as the screen shows it, depth squashed.
static func frame_for(way: Vector3) -> int:
	var angle := atan2(way.z * SQUASH, way.x)
	return posmod(roundi(angle / (PI / 4.0)), 8)


func _on_area_entered(area: Area3D) -> void:
	var hurtbox := area as Hurtbox
	if hurtbox != null:
		hurtbox.take_hit(damage, global_position)
		queue_free()


func _on_body_entered(_body: Node3D) -> void:
	queue_free()
```

`scripts/archer.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Archer
extends Foe
## The bone archer. Its Machine decides what it does: watch the nearest
## hero, back away from one who comes too near, and aim at one it can see,
## its bow glinting before it shoots. Sight, a RayCast3D, says whether a wall
## or a pillar is in the way. What every foe does is in Foe.

const ARROW := preload("res://scenes/arrow.tscn")
## How far in front of the archer an arrow starts, in metres.
const MUZZLE := 0.4

## How fast it backs away, in metres a second.
@export var walk_speed := 2.2
## Nearer than this, in metres, and it backs away.
@export var keep_away := 3.0
## How far it shoots, in metres.
@export var reach := 7.0

## The way it aims, along the ground. Aim sets it; Shoot shoots along it.
var aim_way := Vector3.BACK

@onready var _doll: Doll = $Doll
@onready var _sight: RayCast3D = $Sight
@onready var _glint: AnimatedSprite3D = $Glint


## True if nothing of the world stands between the archer's eye and `hero`:
## Sight is pointed at them, at the eye's height, and asked at once.
func can_see(hero: Node3D) -> bool:
	var chest := hero.global_position + Vector3.UP * _sight.position.y
	_sight.target_position = _sight.to_local(chest)
	_sight.force_raycast_update()
	return not _sight.is_colliding()


## Turns towards `hero` and aims there.
func aim_at(hero: Node3D) -> void:
	aim_way = way_to(hero)
	face(aim_way)


## Where an arrow starts and the bow glints, from the archer's feet: at the
## eye's height, a little along the aim.
func muzzle() -> Vector3:
	return Vector3.UP * _sight.position.y + aim_way * MUZZLE


## Shows the glint at the bow: the warning that a shot is coming.
func glint() -> void:
	_glint.position = muzzle()
	_glint.show()
	_glint.play(&"glint")


func hide_glint() -> void:
	_glint.hide()


## Shoots an arrow along `aim_way`. It flies in the archer's parent, the
## room, so it flies on when the archer moves or falls.
func loose() -> void:
	var arrow := ARROW.instantiate() as Arrow
	arrow.launch(position + muzzle(), aim_way)
	add_sibling(arrow)


func face(way: Vector3) -> void:
	if way.length_squared() > 0.0:
		_doll.heading = way


func flash(amount: float) -> void:
	_doll.flash(amount)


## Shows an action from its first frame, and returns how long it takes, in
## seconds.
func show_action(action: String) -> float:
	_doll.start(action)
	return _doll.length(action)
```

`scripts/archer_state.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name ArcherState
extends State
## A state of the bone archer. It reaches the archer, the root of its scene,
## as `archer`.

@onready var archer := owner as Archer
```

`scripts/archer_states/watch.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends ArcherState
## Stands and watches the nearest hero. Too near, and it backs away; in
## reach and in sight, and it aims.


func enter(_previous: StringName) -> void:
	archer.stop()
	archer.show_action("idle")


func physics_update(_delta: float) -> void:
	var hero := archer.nearest_hero()
	if hero == null:
		return
	archer.face(archer.way_to(hero))
	var distance := archer.distance_to(hero)
	# Each of these may say no, while its Cooldown runs: then the archer
	# stays and watches.
	if distance < archer.keep_away:
		machine.transition_to(&"Retreat")
	if machine.state == self and distance <= archer.reach and archer.can_see(hero):
		machine.transition_to(&"Aim")
```

`scripts/archer_states/retreat.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends ArcherState
## Backs away from the hero along the navigation mesh, to a spot a few metres
## further off, then watches again. A rest, its Cooldown, follows, so an
## archer with its back to a wall stands and shoots.

## How far it tries to go, in metres.
const STEP := 3.0
## The longest it walks, in seconds.
const WALK_LIMIT := 1.2

var _spot := Vector3.ZERO
var _left := 0.0

@onready var _cooldown: Timer = $Cooldown


func can_enter() -> bool:
	return _cooldown.is_stopped()


func enter(_previous: StringName) -> void:
	archer.show_action("walk")
	var hero := archer.nearest_hero()
	var away := -archer.way_to(hero) if hero != null else Vector3.ZERO
	_spot = archer.global_position + away * STEP
	_left = WALK_LIMIT


func exit() -> void:
	_cooldown.start()


func physics_update(delta: float) -> void:
	_left -= delta
	if archer.go_to(_spot, archer.walk_speed) or _left <= 0.0:
		machine.transition_to(&"Watch")
```

`scripts/archer_states/aim.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends ArcherState
## Draws the bow and follows the hero with it, then holds still: the aim is
## set and the bow glints, the warning, and then it shoots. If the hero
## slipped out of sight, it watches again. After a shot, a rest, its
## Cooldown, comes before the next aim.

const SOUND := preload("res://assets/audio/sfx_bow.wav")
## How long before the shot the aim is set and the bow glints, in seconds.
const WARNING := 0.2

var _left := 0.0
var _set := false

@onready var _cooldown: Timer = $Cooldown


func can_enter() -> bool:
	return _cooldown.is_stopped()


func enter(_previous: StringName) -> void:
	archer.stop()
	_left = archer.show_action("aim")
	_set = false
	archer.play_sound(SOUND)


func exit() -> void:
	archer.hide_glint()


func physics_update(delta: float) -> void:
	var hero := archer.nearest_hero()
	if hero != null and not _set:
		archer.aim_at(hero)
	_left -= delta
	if not _set and _left <= WARNING:
		_set = true
		archer.glint()
	if _left > 0.0:
		return
	if hero != null and archer.can_see(hero):
		_cooldown.start()
		machine.transition_to(&"Shoot")
	else:
		machine.transition_to(&"Watch")
```

`scripts/archer_states/shoot.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends ArcherState
## Lets the arrow go along the aim, and lowers the bow.

const SOUND := preload("res://assets/audio/sfx_arrow.wav")
## When the arrow leaves the bow, in seconds: the end of the first frame.
const LOOSE_AT := 0.07

var _time := 0.0
var _length := 0.0
var _loosed := false


func enter(_previous: StringName) -> void:
	archer.stop()
	_time = 0.0
	_loosed = false
	_length = archer.show_action("shoot")


func physics_update(delta: float) -> void:
	_time += delta
	if not _loosed and _time >= LOOSE_AT:
		_loosed = true
		archer.loose()
		archer.play_sound(SOUND)
	if _time >= _length:
		machine.transition_to(&"Watch")
```

`scripts/archer_states/hurt.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends ArcherState
## Hit: the archer reels, thrown back, and watches again, or, on its last
## hit, falls apart and is gone.

const HIT_SOUND := preload("res://assets/audio/sfx_hit.wav")
const FALL_SOUND := preload("res://assets/audio/sfx_enemy_fall.wav")

var _left := 0.0
var _falling := false


func enter(_previous: StringName) -> void:
	archer.stop()
	_falling = archer.health <= 0
	if _falling:
		_left = archer.show_action("fall")
		archer.play_sound(FALL_SOUND)
	else:
		_left = archer.show_action("hurt")
		archer.play_sound(HIT_SOUND)


func physics_update(delta: float) -> void:
	archer.reel(delta)
	_left -= delta
	if _left > 0.0:
		return
	if _falling:
		archer.fell.emit()
		archer.queue_free()
		# Once only: the archer is gone at the end of this frame.
		_left = INF
	else:
		machine.transition_to(&"Watch")
```

**Why it works:** `Foe` holds what every foe does, and `Blob` and `Archer`
extend it, so a fix to knockback is made once; each overrides `face()` and
`flash()` for its own picture, and Foe's `_on_hit()` calls whichever the foe
has. `Sight` is pointed at the hero's chest and asked at once with
`force_raycast_update()`; with only layer 1 in its mask it stops at walls,
pillars and props, and a ray that reaches the hero without stopping means
nothing is in the way. The aim follows the hero, then holds for its last
fifth of a second while the bow glints, and the arrow flies along that held
aim: a warning, and time to roll. The arrow is an Area3D moved by hand: its
mask lets `area_entered` see the hero's hurtbox, which it hurts, and
`body_entered` see the room's GridMap and props, which stop it. Its frame
comes from the angle the screen shows, with the depth squashed to half, as
the camera's 30° shows it.

**Checkpoint:** press **F5**, choose **New Game**, a slot and **Done**.

1. The archer stands north of the west pillar, hidden from where you
   start. Walk until nothing is between you: it turns to you and draws its
   bow, a star glints on the bow, and an arrow flies at you. A hit takes
   half a heart.
2. Step aside after the glint: the arrow flies past and stops at the wall.
3. Put the west pillar between you: the archer watches but doesn't draw.
4. Walk up close: it backs away before it shoots again.
5. Hit it twice with **J**: it falls apart and is gone.

![The archer across the room from the hero, its bow drawn and a star glinting on it](../../docs/img/10/step-19-game.png)

![A moment later: the arrow on its way across the floor to the hero](../../docs/img/10/step-19-game-arrow.png)

**If it goes wrong:** *the archer turns to follow you but never draws its
bow:* `Sight`'s **Collision Mask** has layer 2 lit as well as 1. The ray
then stops at the hero's own body, and a ray that hits something says the
way is blocked. In a probe with layers 1 and 2, `can_see()` was false with
the hero in plain view, the ray stopping at `Hero`. Leave only layer 1.

**Solution:** [solutions/step-19/](solutions/step-19/)

### Step 20: Bats and drops

**Goal:** add the cave bat, which flies straight at the hero over water
and low props and swoops down to bite, and let every foe leave coins or a
heart from a weighted table of its own, drawn from the run's seed.

**Nodes and settings:**

1. **Scripts.** Make `res://scripts/loot_entry.gd` and
   `res://scripts/loot_table.gd`, both inheriting `Resource`, and
   `res://scripts/pickup.gd`, inheriting `Area3D`, with the first three
   blocks of code below. Replace `scripts/game.gd` and `scripts/foe.gd`
   with the next two. Then make `res://scripts/bat.gd`, inheriting
   `CharacterBody3D`, and `res://scripts/bat_state.gd`, inheriting
   `Node`, and in a new folder `scripts/bat_states` three scripts
   inheriting `Node`: `hover.gd`, `swoop.gd` and `hurt.gd`, with the last
   five blocks.
2. **The coin.** Make a new scene with an **Area3D** root named `Coin`,
   saved as `res://scenes/coin.tscn`. Drag `scripts/pickup.gd` onto it and
   set **Coins** 1 and **Sound** `assets/audio/sfx_coin.wav`. Set
   **Collision > Layer** to none and **Mask** to 2 only, the heroes'
   bodies, turn **Monitorable** off, and put it in a group `pickups`. Add
   these children:

   | Node | Type | Properties |
   | --- | --- | --- |
   | `Shape` | CollisionShape3D | **Shape:** New SphereShape3D, **Radius** 0.35; **Position** (0, 0.35, 0) |
   | `Shadow` | Sprite3D | as the blob's `Shadow`, but **Scale** (0.5, 0.5, 0.5) |
   | `Picture` | Sprite3D | **Texture** `assets/ui/hud_icons.png`; **Region > Enabled** on, **Rect** (48, 0, 16, 16), the HUD's coin; **Pixel Size** 0.0625; **Flags > Billboard** Y-Billboard, **Shaded** on, **Alpha Cut** Opaque Pre-Pass, **Texture Filter** Nearest; **Cast Shadow** Off; **Position** (0, 0.4, 0), **Scale** (1, 1.155, 1) |

3. **The heart.** Choose **Scene > Save Scene As** and save a copy as
   `res://scenes/heart.tscn`. Rename its root `Heart` and set **Coins** 0,
   **Hearts** 2 (a whole heart) and **Sound** `assets/audio/sfx_heart.wav`,
   and set `Picture`'s **Region > Rect** to (0, 0, 16, 16), the full heart.
4. **The tables.** Make a folder `data/loot`. Right-click it, choose
   **Create New > Resource**, pick **LootTable** and save it as
   `blob.tres`. In the Inspector, set **Entries** to **Size** 3 and make
   each element a **New LootEntry**; click each to open it and set:

   | Line | Pickup | Weight | Least | Most |
   | --- | --- | --- | --- | --- |
   | 0 | none | 5 | 1 | 1 |
   | 1 | `coin.tscn` | 4 | 1 | 2 |
   | 2 | `heart.tscn` | 1 | 1 | 1 |

   ![The blob's table in the Inspector: Entries unfolded to three LootEntry lines, the second open with Pickup coin.tscn, Weight 4.0, Least 1 and Most 2, and Pickup, Weight and Most boxed](../../docs/img/10/step-20-table.png)

   Make `archer.tres` the same way with weights 3, 5 and 2 and the coins'
   **Most** 3, and `bat.tres` with weights 6, 3 and 1 and the coins'
   **Most** 1. Open `blob.tscn` and set the root's **Foe > Drops** to
   `blob.tres`; open `archer.tscn` and set it to `archer.tres`.
5. **The bat.** Make a new scene with a **CharacterBody3D** root named
   `Bat`, saved as `res://scenes/bat.tscn`. Drag `scripts/bat.gd` onto it
   and set **Foe > Health** 1 and **Drops** `data/loot/bat.tres`. Set
   **Collision > Layer** to 5 only and **Mask** to 1 only, and put it in
   the group `foes`. It has no Agent: it flies straight. Add these
   children:

   | Node | Type | Properties |
   | --- | --- | --- |
   | `Shape` | CollisionShape3D | **Shape:** New SphereShape3D, **Radius** 0.25 |
   | `Shadow` | Sprite3D | as the blob's `Shadow`, but **Position** (0, -1.68, 0) and **Scale** (0.75, 0.75, 0.75): on the floor below a bat flying 1.7 m up; the script keeps it there |
   | `Picture` | AnimatedSprite3D | **Sprite Frames** `assets/art/mob_bat.tres`, **Animation** `fly`; **Pixel Size** 0.0625; **Flags > Billboard** Y-Billboard, **Shaded** on, **Alpha Cut** Opaque Pre-Pass, **Texture Filter** Nearest; **Cast Shadow** Off; **Scale** (1, 1.155, 1) |
   | `Hurtbox` | Area3D | drag `scripts/hurtbox.gd` onto it; **Collision > Layer** 4 only, **Mask** none |
   | `Bite` | Area3D | drag `scripts/hitbox.gd` onto it; **Collision > Layer** none, **Mask** 3 only |
   | `Voice` | AudioStreamPlayer | **Bus** `SFX` |
   | `Machine` | Node | drag `scripts/state_machine.gd` onto it |

   Give `Hurtbox` a **CollisionShape3D** child, New SphereShape3D,
   **Radius** 0.45, and `Bite` one with **Radius** 0.35. Give `Machine`
   three **Node** children:

   | Node | Script | Goes To | Time Limit | Fallback |
   | --- | --- | --- | --- | --- |
   | `Hover` | `bat_states/hover.gd` | Swoop | | |
   | `Swoop` | `bat_states/swoop.gd` | Hover | 1.2 | Hover |
   | `Hurt` | `bat_states/hurt.gd` | Hover | 0.9 | Hover |

   Give `Swoop` a **Timer** child named `Cooldown`: **Process Callback**
   Physics, **Wait Time** 1.6, **One Shot** on. Select `Machine`:
   **Initial State** `Hover`, and **From Anywhere** one element, `Hurt`.

   ![The bat scene with the root selected: Shadow, Hurtbox, Bite, the three states and Cooldown are boxed in the Scene dock, the 3D view shows the bat with its shadow far below, and the Inspector boxes Health 1 and Drops bat.tres](../../docs/img/10/step-20.png)
6. Open `scenes/dungeon.tscn` and add `bat.tscn` as a child of `Dungeon`
   named `Bat` at (11, 1.7, 1.5), up in the north-east corner, just above
   `Hero`.

**Code:** `scripts/loot_entry.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name LootEntry
extends Resource
## One line of a LootTable: what a foe leaves, how often against the other
## lines, and how many at once. A line with no pickup leaves nothing.

## The pickup's scene, or none for a line that leaves nothing.
@export var pickup: PackedScene
## How often, against the other lines' weights: 2 comes up twice as often
## as 1, and 0 never.
@export_range(0.0, 100.0, 0.5) var weight := 1.0
## How many at once: a whole number from least to most.
@export_range(1, 9) var least := 1
@export_range(1, 9) var most := 1
```

`scripts/loot_table.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name LootTable
extends Resource
## What a foe may leave when it falls: lines drawn by weight, as game 09's
## tables were. roll() draws with the generator it is given, so a seeded
## generator gives the same drops every time.

## The lines.
@export var entries: Array[LootEntry] = []


## Draws a line: {"entry": the line, "pickup": its scene or null, "count":
## how many}. Empty when no line can come up (no lines, or every weight 0).
func roll(rng: RandomNumberGenerator) -> Dictionary:
	# rand_weighted() prints an error for an empty list, so no lines is
	# answered first.
	if entries.is_empty():
		return {}
	var index := rng.rand_weighted(weights())
	if index < 0:
		return {}
	var entry := entries[index]
	return {"entry": entry, "pickup": entry.pickup,
			"count": rng.randi_range(entry.least, entry.most)}


## Each line's weight, in order: what rand_weighted() takes.
func weights() -> PackedFloat32Array:
	var all := PackedFloat32Array()
	for entry in entries:
		all.append(entry.weight if entry != null else 0.0)
	return all
```

`scripts/pickup.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Pickup
extends Area3D
## A coin or a heart on the floor, bobbing. The first hero to touch it takes
## it: its coins and half hearts go to the Game, its sound plays, and it is
## gone.

## What it gives: coins, and half hearts.
@export var coins := 0
@export var hearts := 0
## What it sounds like, taken.
@export var sound: AudioStream

@onready var _picture: Sprite3D = $Picture


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	# Up and down, for ever, so it catches the eye.
	var bob := create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	bob.tween_property(_picture, ^"position:y", _picture.position.y + 0.15, 0.5)
	bob.tween_property(_picture, ^"position:y", _picture.position.y, 0.5)


func _on_body_entered(body: Node3D) -> void:
	# Two heroes on the same frame: the first takes it.
	if not body.is_in_group(&"heroes") or is_queued_for_deletion():
		return
	Game.add_coins(coins)
	Game.add_hearts(hearts)
	# The sound plays from a player of its own, left behind, which frees
	# itself when done: the pickup is gone at once.
	var voice := AudioStreamPlayer.new()
	voice.stream = sound
	voice.bus = &"SFX"
	voice.finished.connect(voice.queue_free)
	add_sibling(voice)
	voice.play()
	queue_free()
```

Replace `scripts/game.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the run's seed, the
## floor and the room the hero is in, the hero's hearts, coins and keys,
## where they stand, and how many drops the run has rolled. It also makes
## the run's seeded generators. An autoload, reached as Game.

## The hearts, the coins or the keys went up or down. The HUD listens.
signal changed

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## Full health in half hearts: three hearts of two halves each.
const MAX_HEARTS := 6
## The room a floor starts in, on the floor's 5 x 5 grid of rooms: the middle.
const START_ROOM := [2, 2]


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: no seed yet, floor 1, the middle room, full hearts, empty
	# pockets, the hero where the room puts them ("spot" empty), facing the
	# camera, and no drops rolled yet.
	Saves.defaults = {"seed": 0, "floor": 1, "room": START_ROOM, "hearts": MAX_HEARTS,
			"coins": 0, "keys": 0, "spot": [], "heading": [0.0, 1.0], "drops": 0}


## The run's seed: the same seed, the same floors.
func run_seed() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("seed", 0))


## The floor the hero is on: 1 the Cellars, 2 the Flooded Halls, 3 the Ember
## Vault.
func floor_number() -> int:
	return int(Saves.state.get("floor", 1))


## The room the hero is in, on the floor's 5 x 5 grid of rooms.
func room() -> Vector2i:
	var at: Array = Saves.state.get("room", START_ROOM)
	return Vector2i(int(at[0]), int(at[1]))


## The hero's health in half hearts, 0 to MAX_HEARTS.
func hearts() -> int:
	return int(Saves.state.get("hearts", MAX_HEARTS))


## Heals the hero, or hurts them with a negative amount, in half hearts. It
## never goes below none or above full.
func add_hearts(amount: int) -> void:
	Saves.state["hearts"] = clampi(hearts() + amount, 0, MAX_HEARTS)
	changed.emit()


func coins() -> int:
	return int(Saves.state.get("coins", 0))


## Adds coins, or takes some away with a negative amount, never below none.
func add_coins(amount: int) -> void:
	Saves.state["coins"] = maxi(coins() + amount, 0)
	changed.emit()


func keys() -> int:
	return int(Saves.state.get("keys", 0))


## Adds keys, or uses some with a negative amount, never below none.
func add_keys(amount: int) -> void:
	Saves.state["keys"] = maxi(keys() + amount, 0)
	changed.emit()


## True if the save says where the hero stands; false for a new run, which
## starts where the room puts them.
func has_spot() -> bool:
	return (Saves.state.get("spot", []) as Array).size() == 3


## Where the hero stands, in metres.
func spot() -> Vector3:
	var at: Array = Saves.state.get("spot", [0, 0, 0])
	return Vector3(float(at[0]), float(at[1]), float(at[2]))


## The way the hero faces along the ground.
func heading() -> Vector3:
	var way: Array = Saves.state.get("heading", [0.0, 1.0])
	return Vector3(float(way[0]), 0.0, float(way[1]))


## Records where the hero stands and the way they face, so a save puts them
## back there.
func set_spot(at: Vector3, way: Vector3) -> void:
	Saves.state["spot"] = [at.x, at.y, at.z]
	Saves.state["heading"] = [way.x, way.z]


## A generator for one use ("layout", "enemies", "drops") on one floor: the
## same seed, floor and use always give the same numbers, and drawing from
## one use never moves another's.
func rng_for(on_floor: int, use: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_from_text("%d:%d:%s" % [run_seed(), on_floor, use])
	return rng


## A generator for the next drop. The save counts the run's drops, so its
## nth drop draws the same numbers every time, and a loaded run goes on
## where it was.
func next_drop_rng() -> RandomNumberGenerator:
	var count := int(Saves.state.get("drops", 0))
	Saves.state["drops"] = count + 1
	return rng_for(floor_number(), "drops %d" % count)


## The number a seed's text stands for, as game 09's: digits alone are that
## number; anything else is hashed in capitals, so "Moss" and "MOSS" are the
## same seed.
func seed_from_text(text: String) -> int:
	if text.is_valid_int():
		return text.to_int()
	# FNV-1a, 32 bits: a hash of our own, the same in every version of Godot,
	# and below 2^32, a number the JSON save keeps exactly.
	var number := 2166136261
	for byte in text.to_upper().to_utf8_buffer():
		number = ((number ^ byte) * 16777619) & 0xFFFFFFFF
	return number
```

Replace `scripts/foe.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Foe
extends CharacterBody3D
## What every foe shares: health, a Machine of states, a Hurtbox that takes
## hits and a Hurt state they send it to, knockback, a Voice, finding heroes
## and walking to them along the navigation mesh with its Agent, and what it
## leaves when it falls. Each kind of foe extends this with its own picture
## and its own moves.

## Emitted when the foe falls to its last hit, just before it is gone.
signal fell

## How long a hit's flash takes to fade, in seconds.
const FLASH_TIME := 0.15
## How fast a hit throws a foe back at first, in metres a second, and how
## quickly that dies away, in metres a second each second.
const KNOCKBACK := 8.0
const KNOCKBACK_DRAG := 30.0

## Hits it takes to fall.
@export var health := 3
## What it may leave when it falls, drawn by weight; none leaves nothing.
@export var drops: LootTable

## The way and speed the last hit threw the foe; its Hurt state spends it.
var knockback := Vector3.ZERO

## Its way along the navigation mesh; a flyer has none.
@onready var agent := get_node_or_null(^"Agent") as NavigationAgent3D
@onready var _machine: StateMachine = $Machine
@onready var _voice: AudioStreamPlayer = $Voice


func _ready() -> void:
	($Hurtbox as Hurtbox).hit.connect(_on_hit)
	fell.connect(_leave_drops)


func _physics_process(delta: float) -> void:
	_machine.physics_update(delta)
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * delta
	move_and_slide()


## The nearest hero, or null if there is none.
func nearest_hero() -> Node3D:
	var nearest: Node3D = null
	for hero: Node3D in get_tree().get_nodes_in_group(&"heroes"):
		if nearest == null or distance_to(hero) < distance_to(nearest):
			nearest = hero
	return nearest


## How far away `other` is along the ground, in metres.
func distance_to(other: Node3D) -> float:
	var gap := other.global_position - global_position
	return Vector2(gap.x, gap.z).length()


## The way to `other` along the ground, one metre long.
func way_to(other: Node3D) -> Vector3:
	var gap := other.global_position - global_position
	return Vector3(gap.x, 0.0, gap.z).normalized()


## Walks towards `point` along the navigation mesh at `speed`. Returns true
## once it is there, or as near as the mesh lets it go.
func go_to(point: Vector3, speed: float) -> bool:
	agent.target_position = point
	if agent.is_navigation_finished():
		stop()
		return true
	var way := agent.get_next_path_position() - global_position
	way.y = 0.0
	walk(way.normalized(), speed)
	return false


## Moves the way `direction` points at `speed`, facing it.
func walk(direction: Vector3, speed: float) -> void:
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	face(direction)


## Stands still on the ground.
func stop() -> void:
	velocity.x = 0.0
	velocity.z = 0.0


## Turns the foe's picture to face a way along the ground. Each kind of foe
## does it its own way.
func face(_way: Vector3) -> void:
	pass


## Turns the foe's picture towards white: 0 as it is, 1 all white. Each kind
## of foe does it its own way.
func flash(_amount: float) -> void:
	pass


## Slides the way the last hit threw the foe, slowing to a stop.
func reel(delta: float) -> void:
	velocity.x = knockback.x
	velocity.z = knockback.z
	knockback = knockback.move_toward(Vector3.ZERO, KNOCKBACK_DRAG * delta)


## Plays a sound from the foe.
func play_sound(stream: AudioStream) -> void:
	_voice.stream = stream
	_voice.play()


# A hit reached the foe's hurtbox: it loses health, flashes, and goes to its
# Hurt state, thrown away from where the hit came. A foe already falling
# takes no more.
func _on_hit(damage: int, from: Vector3) -> void:
	if health <= 0:
		return
	health -= damage
	var away := global_position - from
	knockback = Vector3(away.x, 0.0, away.z).normalized() * KNOCKBACK
	create_tween().tween_method(flash, 1.0, 0.0, FLASH_TIME)
	_machine.transition_to(&"Hurt")


# The foe fell: what its table rolls lies on the floor where it fell, in a
# ring if more than one.
func _leave_drops() -> void:
	if drops == null:
		return
	var line := drops.roll(Game.next_drop_rng())
	if line.is_empty() or line["pickup"] == null:
		return
	var count: int = line["count"]
	for i in count:
		var pickup := (line["pickup"] as PackedScene).instantiate() as Node3D
		var ring := Vector3.ZERO
		if count > 1:
			ring = Vector3.RIGHT.rotated(Vector3.UP, TAU * i / count) * 0.4
		pickup.position = Vector3(position.x, 0.0, position.z) + ring
		add_sibling(pickup)
```

`scripts/bat.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Bat
extends Foe
## The cave bat. It flies: no gravity and no navigation mesh, straight over
## water and low props. Its Machine decides what it does: flutter about
## home, circle a hero, swoop down at them and climb back, flinch when hit,
## or drop to the floor on its last hit. What every foe does is in Foe.

const FLASH_SHADER := preload("res://shaders/sprite_flash.gdshader")
## How high it flies, in metres.
const FLY_HEIGHT := 1.7
## How high its middle is once it lies on the floor: half its picture's
## height, in metres.
const REST_HEIGHT := 1.15
## How fast it climbs or sinks to the height it wants, in metres a second.
const CLIMB := 2.0

## Speeds, in metres a second: flying about, and diving.
@export var fly_speed := 2.5
@export var swoop_speed := 6.0
## How near a hero must come for the bat to go for them, in metres.
@export var sight := 5.0
## How far from the hero it circles between swoops, in metres.
@export var circle := 2.5

## Where it flutters about: where it started.
var home := Vector3.ZERO

@onready var _picture: AnimatedSprite3D = $Picture
@onready var _shadow: Sprite3D = $Shadow
@onready var _material := ShaderMaterial.new()
@onready var _bite: Hitbox = $Bite


func _ready() -> void:
	super()
	home = global_position
	# The flash shader, as on the blob.
	_material.shader = FLASH_SHADER
	_picture.material_override = _material


func _process(_delta: float) -> void:
	_material.set_shader_parameter(&"sprite_texture",
			_picture.sprite_frames.get_frame_texture(_picture.animation, _picture.frame))
	# The shadow stays on the floor, at height 0, however high the bat is.
	_shadow.global_position.y = 0.02


# Foe's, without the gravity: a flyer's states set all of its velocity.
func _physics_process(delta: float) -> void:
	_machine.physics_update(delta)
	move_and_slide()


## Flies towards `point` at `speed` along the ground, slowing within a
## metre of it, and climbs or sinks to its height on its own, at up to CLIMB.
func fly_to(point: Vector3, speed: float) -> void:
	var gap := point - global_position
	var along := Vector3(gap.x, 0.0, gap.z).limit_length(1.0) * speed
	velocity = Vector3(along.x, clampf(gap.y, -1.0, 1.0) * CLIMB, along.z)


func flash(amount: float) -> void:
	_material.set_shader_parameter(&"flash", amount)


## Shows an action from its first frame, and returns how long it takes, in
## seconds.
func show_action(action: StringName) -> float:
	_picture.play(action)
	_picture.set_frame_and_progress(0, 0.0)
	var frames := _picture.sprite_frames
	var total := 0.0
	for i in frames.get_frame_count(action):
		total += frames.get_frame_duration(action, i)
	return total / frames.get_animation_speed(action)


## Bites whatever hero is in reach now, and says how many it bit.
func bite() -> int:
	return _bite.strike()
```

`scripts/bat_state.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name BatState
extends State
## A state of the cave bat. It reaches the bat, the root of its scene, as
## `bat`.

@onready var bat := owner as Bat
```

`scripts/bat_states/hover.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends BatState
## Up in the air, bobbing: round and round its home, or round the nearest
## hero in sight. It swoops once its last swoop is rested off.

## How fast it goes round, in turns a second.
const TURNS := 0.15
## How far round home it flutters, and how much it bobs, in metres.
const FLUTTER := 0.6
const BOB := 0.1

var _angle := 0.0


func enter(_previous: StringName) -> void:
	bat.show_action(&"fly")
	_angle = randf() * TAU


func physics_update(delta: float) -> void:
	_angle += TAU * TURNS * delta
	var height := Bat.FLY_HEIGHT + sin(_angle * 3.0) * BOB
	var hero := bat.nearest_hero()
	if hero != null and bat.distance_to(hero) <= bat.sight:
		# May say no, while its Cooldown runs: then it circles.
		machine.transition_to(&"Swoop")
		if machine.state != self:
			return
		var spot := hero.global_position + Vector3.RIGHT.rotated(Vector3.UP, _angle) * bat.circle
		bat.fly_to(Vector3(spot.x, height, spot.z), bat.fly_speed)
	else:
		var spot := bat.home + Vector3.RIGHT.rotated(Vector3.UP, _angle) * FLUTTER
		bat.fly_to(Vector3(spot.x, height, spot.z), bat.fly_speed * 0.5)
```

`scripts/bat_states/swoop.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends BatState
## A dive at the hero's chest where they stand now, on through and past,
## biting once; then Hover, which climbs back up. A rest, its Cooldown,
## follows.

const SOUND := preload("res://assets/audio/sfx_bat.wav")
## How high a hero's chest is, in metres.
const CHEST := 0.8
## How far past the hero the dive goes, in metres, and the longest it lasts,
## in seconds.
const OVERSHOOT := 0.8
const LONGEST := 1.0

var _way := Vector3.ZERO
var _left := 0.0
var _bitten := false

@onready var _cooldown: Timer = $Cooldown


func can_enter() -> bool:
	return _cooldown.is_stopped()


func enter(_previous: StringName) -> void:
	var hero := bat.nearest_hero()
	var target := hero.global_position + Vector3.UP * CHEST if hero != null else bat.global_position
	var gap := target - bat.global_position
	_way = gap.normalized()
	_left = minf((gap.length() + OVERSHOOT) / bat.swoop_speed, LONGEST)
	_bitten = false
	bat.show_action(&"swoop")
	bat.play_sound(SOUND)


func exit() -> void:
	_cooldown.start()


func physics_update(delta: float) -> void:
	bat.velocity = _way * bat.swoop_speed
	# One bite a dive.
	if not _bitten:
		_bitten = bat.bite() > 0
	_left -= delta
	if _left <= 0.0:
		machine.transition_to(&"Hover")
```

`scripts/bat_states/hurt.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends BatState
## Hit: the bat flinches, thrown back, and flies on, or, on its last hit,
## drops to the floor and is gone.

const HIT_SOUND := preload("res://assets/audio/sfx_hit.wav")
const FALL_SOUND := preload("res://assets/audio/sfx_enemy_fall.wav")
## How fast it drops, in metres a second.
const DROP_SPEED := 3.0

var _left := 0.0
var _falling := false


func enter(_previous: StringName) -> void:
	bat.velocity = Vector3.ZERO
	_falling = bat.health <= 0
	if _falling:
		_left = bat.show_action(&"fall")
		bat.play_sound(FALL_SOUND)
	else:
		_left = bat.show_action(&"hurt")
		bat.play_sound(HIT_SOUND)


func physics_update(delta: float) -> void:
	bat.reel(delta)
	# Falling, it drops until its picture lies on the floor.
	if _falling and bat.global_position.y > Bat.REST_HEIGHT:
		bat.velocity.y = -DROP_SPEED
	else:
		bat.velocity.y = 0.0
	_left -= delta
	if _left > 0.0:
		return
	if _falling:
		bat.fell.emit()
		bat.queue_free()
		# Once only: the bat is gone at the end of this frame.
		_left = INF
	else:
		machine.transition_to(&"Hover")
```

**Why it works:** the bat is a Foe that never asks the navigation mesh:
its states set its whole velocity, and its own `_physics_process()`
replaces Foe's, which adds gravity, so it stays up. Its body collides with
the world, but at 1.7 m it passes over pots, braziers and the invisible
wall above water, which stop anything that walks. A swoop aims at the
hero's chest where they stand, so a step aside makes it miss, and it comes
low enough for the sword only then. Each table is a resource of lines;
`rand_weighted()` picks a line with a chance of its weight over all the
weights, so the blob leaves nothing half the time. Foe connects its own
`fell` to `_leave_drops()`, so no Hurt state changes. Each drop gets a
generator made from the seed, the floor and the count of drops before it,
kept in the save: the same seed gives the same drops in the same order,
and drops never draw from the numbers that will lay out the floors.

**Checkpoint:** press **F5**, choose **New Game**, a slot and **Done**.

1. The bat flutters in the north-east corner. Walk towards it: it dives
   at you with a squeak, then climbs and circles you before the next dive.
   Step aside as it comes and it misses; stand still and you lose half a
   heart.
2. Swing with **J** as it dives: one hit fells it, and it drops to the
   floor.
3. Fell the blob, the archer and the bat. Some leave coins, one or more,
   or a heart, and some leave nothing. Walk over them: each coin adds one
   to the HUD, and a heart heals a whole heart.
4. Quit to the title, choose **New Game** again and fell them in the same
   order: the same drops come, as the seed is the same (Part 4 lets you
   choose it).

![The bat diving at the hero across the room, its shadow on the floor below it](../../docs/img/10/step-20-game.png)

![What three fallen foes left: a heart, a coin and three coins on the floor, bobbing](../../docs/img/10/step-20-game-drops.png)

**If it goes wrong:** *walking over a coin does nothing:* its **Collision
> Mask** is 3, the heroes' hurtboxes, as every hitbox so far, not 2, the
heroes' bodies. `body_entered` fires only for bodies, never for areas such
as a hurtbox. In a probe a coin with layer 3 for its mask was still there
after half a second with the hero standing on it, and the coins stayed at 0.

**Solution:** [solutions/step-20/](solutions/step-20/)

### Step 21: Rooms that lock until cleared

**Goal:** lock the hero in with the room's foes: bars drop across the
doorway when a foe wakes and rise when the last one falls, and the foes
tell the bars through an event bus, never directly.

**Nodes and settings:**

1. Make a script on its own, `res://scripts/events.gd`, inheriting `Node`,
   with the first block of code below. Open **Project > Project Settings >
   Globals > Autoload**, click **Select Script/Scene**, pick
   `scripts/events.gd` and click **Open**: it joins the list last, as
   `Events`, after `Feel`.

   ![The Autoload list with Events boxed, last, after Feel](../../docs/img/10/step-21-bus.png)
2. Replace `scripts/foe.gd` with the second block. Make
   `res://scripts/bars.gd`, inheriting `StaticBody3D`, with the third.
3. **The bars.** Make a new scene with a **StaticBody3D** root named
   `Bars`, saved as `res://scenes/bars.tscn`, and drag `scripts/bars.gd`
   onto it. Leave its **Collision > Layer** and **Mask** at 1, the
   world's layer, which stops heroes and foes alike. Add these children:

   | Node | Type | Properties |
   | --- | --- | --- |
   | `Shape` | CollisionShape3D | **Shape:** New BoxShape3D, **Size** (1, 2, 0.2); **Disabled** on; **Position** (0, 1, 0) |
   | `Picture` | AnimatedSprite3D | **Sprite Frames** `assets/art/prop_bars.tres`, **Animation** `open`; **Pixel Size** 0.0625; **Flags > Billboard** Disabled, **Shaded** on, **Alpha Cut** Opaque Pre-Pass, **Texture Filter** Nearest; **Cast Shadow** Off; **Position** (0, 1, 0) |
   | `Voice` | AudioStreamPlayer | **Stream** `assets/audio/sfx_bars.wav`, **Bus** `SFX` |

   Select `Picture`: the SpriteFrames panel lists the sheet's four
   animations. `open` (only the tips show, at the top) and `closed`
   are one frame each; `drop` and `rise` are four frames that play once.

   ![The bars scene with Picture selected: the 3D view shows the bars, the SpriteFrames panel lists closed, drop, open and rise, all four boxed, with drop's four frames beside them, and Shape and Voice are boxed in the Scene dock](../../docs/img/10/step-21.png)
4. Open `scenes/dungeon.tscn` and add `bars.tscn` as a child of `Dungeon`
   named `Bars` at (6.5, 0, 0.9), across the doorway in the north wall.
   Leave it out of the group `navigation`: the navigation mesh is baked
   without it.

**Code:** `scripts/events.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## The event bus: news that crosses scenes, as game 07's. Any node may emit
## these signals and any node may connect to them, and neither side knows
## the other is there. It holds no state and no code: only the signals. An
## autoload, reached as Events.
##
## The bus emits none of its signals itself, others do. Each one's
## @warning_ignore tells the editor that is meant: without it, the editor
## warns that the signal is "declared but never explicitly used in the
## class".

## A foe noticed a hero for the first time.
@warning_ignore("unused_signal")
signal foe_woke(foe: Node3D)
## A foe fell to its last hit. It is gone at the end of the frame.
@warning_ignore("unused_signal")
signal foe_fell(foe: Node3D)
```

`scripts/foe.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Foe
extends CharacterBody3D
## What every foe shares: health, a Machine of states, a Hurtbox that takes
## hits and a Hurt state they send it to, knockback, a Voice, finding heroes
## and walking to them along the navigation mesh with its Agent, what it
## leaves when it falls, and the news it gives the bus, Events: when it
## wakes and when it falls. Each kind of foe extends this with its own
## picture and its own moves.

## Emitted when the foe falls to its last hit, just before it is gone.
signal fell

## How long a hit's flash takes to fade, in seconds.
const FLASH_TIME := 0.15
## How fast a hit throws a foe back at first, in metres a second, and how
## quickly that dies away, in metres a second each second.
const KNOCKBACK := 8.0
const KNOCKBACK_DRAG := 30.0

## Hits it takes to fall.
@export var health := 3
## What it may leave when it falls, drawn by weight; none leaves nothing.
@export var drops: LootTable

## The way and speed the last hit threw the foe; its Hurt state spends it.
var knockback := Vector3.ZERO
## True once the foe has noticed a hero: its Machine has left the state it
## starts in, for the first time.
var awake := false

## Its way along the navigation mesh; a flyer has none.
@onready var agent := get_node_or_null(^"Agent") as NavigationAgent3D
@onready var _machine: StateMachine = $Machine
@onready var _voice: AudioStreamPlayer = $Voice


func _ready() -> void:
	($Hurtbox as Hurtbox).hit.connect(_on_hit)
	_machine.state_changed.connect(_on_state_changed)
	fell.connect(_on_fell)


func _physics_process(delta: float) -> void:
	_machine.physics_update(delta)
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * delta
	move_and_slide()


## The nearest hero, or null if there is none.
func nearest_hero() -> Node3D:
	var nearest: Node3D = null
	for hero: Node3D in get_tree().get_nodes_in_group(&"heroes"):
		if nearest == null or distance_to(hero) < distance_to(nearest):
			nearest = hero
	return nearest


## How far away `other` is along the ground, in metres.
func distance_to(other: Node3D) -> float:
	var gap := other.global_position - global_position
	return Vector2(gap.x, gap.z).length()


## The way to `other` along the ground, one metre long.
func way_to(other: Node3D) -> Vector3:
	var gap := other.global_position - global_position
	return Vector3(gap.x, 0.0, gap.z).normalized()


## Walks towards `point` along the navigation mesh at `speed`. Returns true
## once it is there, or as near as the mesh lets it go.
func go_to(point: Vector3, speed: float) -> bool:
	agent.target_position = point
	if agent.is_navigation_finished():
		stop()
		return true
	var way := agent.get_next_path_position() - global_position
	way.y = 0.0
	walk(way.normalized(), speed)
	return false


## Moves the way `direction` points at `speed`, facing it.
func walk(direction: Vector3, speed: float) -> void:
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	face(direction)


## Stands still on the ground.
func stop() -> void:
	velocity.x = 0.0
	velocity.z = 0.0


## Turns the foe's picture to face a way along the ground. Each kind of foe
## does it its own way.
func face(_way: Vector3) -> void:
	pass


## Turns the foe's picture towards white: 0 as it is, 1 all white. Each kind
## of foe does it its own way.
func flash(_amount: float) -> void:
	pass


## Slides the way the last hit threw the foe, slowing to a stop.
func reel(delta: float) -> void:
	velocity.x = knockback.x
	velocity.z = knockback.z
	knockback = knockback.move_toward(Vector3.ZERO, KNOCKBACK_DRAG * delta)


## Plays a sound from the foe.
func play_sound(stream: AudioStream) -> void:
	_voice.stream = stream
	_voice.play()


# A hit reached the foe's hurtbox: it loses health, flashes, and goes to its
# Hurt state, thrown away from where the hit came. A foe already falling
# takes no more.
func _on_hit(damage: int, from: Vector3) -> void:
	if health <= 0:
		return
	health -= damage
	var away := global_position - from
	knockback = Vector3(away.x, 0.0, away.z).normalized() * KNOCKBACK
	create_tween().tween_method(flash, 1.0, 0.0, FLASH_TIME)
	_machine.transition_to(&"Hurt")


# The first time the Machine leaves its first state, the foe has woken:
# it tells the bus, once.
func _on_state_changed(state_name: StringName) -> void:
	if not awake and state_name != _machine.initial_state.name:
		awake = true
		Events.foe_woke.emit(self)


# The foe fell: it leaves its drops and tells the bus.
func _on_fell() -> void:
	_leave_drops()
	Events.foe_fell.emit(self)


# What the foe's table rolls lies on the floor where it fell, in a ring if
# more than one.
func _leave_drops() -> void:
	if drops == null:
		return
	var line := drops.roll(Game.next_drop_rng())
	if line.is_empty() or line["pickup"] == null:
		return
	var count: int = line["count"]
	for i in count:
		var pickup := (line["pickup"] as PackedScene).instantiate() as Node3D
		var ring := Vector3.ZERO
		if count > 1:
			ring = Vector3.RIGHT.rotated(Vector3.UP, TAU * i / count) * 0.4
		pickup.position = Vector3(position.x, 0.0, position.z) + ring
		add_sibling(pickup)
```

`scripts/bars.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Bars
extends StaticBody3D
## Bars in a doorway. They drop shut when a foe in the room wakes, and rise
## again when the last foe falls. They hear both on the bus, Events, so the
## bars and the foes never know of each other. The room is on the bars' +Z
## side; they never drop on a hero still in the doorway, but wait until
## every hero is in the room.

## How far into the room a hero must be before the bars may drop, in
## metres: half the bars' depth (0.1) and the hero's radius (0.3), and a
## little more.
const CLEARANCE := 0.5

## True while the bars are down and block the way.
var shut := false
## True while a foe in the room is awake: the bars should be shut.
var wanted := false

@onready var _picture: AnimatedSprite3D = $Picture
@onready var _shape: CollisionShape3D = $Shape
@onready var _voice: AudioStreamPlayer = $Voice


func _ready() -> void:
	Events.foe_woke.connect(_on_foe_woke)
	Events.foe_fell.connect(_on_foe_fell)
	_picture.play(&"open")
	_shape.disabled = true


func _physics_process(_delta: float) -> void:
	if wanted and not shut and _heroes_clear():
		_move(true)


func _on_foe_woke(_foe: Node3D) -> void:
	wanted = true


func _on_foe_fell(foe: Node3D) -> void:
	# The fallen foe is still here until the end of the frame: look for any
	# other.
	for other in get_tree().get_nodes_in_group(&"foes"):
		if other != foe and not other.is_queued_for_deletion():
			return
	wanted = false
	if shut:
		_move(false)


# True when every hero is in the room, clear of the doorway.
func _heroes_clear() -> bool:
	for hero: Node3D in get_tree().get_nodes_in_group(&"heroes"):
		if to_local(hero.global_position).z < CLEARANCE:
			return false
	return true


# Drops the bars shut, or raises them, with their sound; the shape blocks
# the way from the moment they start to drop until they start to rise.
func _move(to_shut: bool) -> void:
	shut = to_shut
	_shape.disabled = not shut
	_picture.play(&"drop" if shut else &"rise")
	_voice.play()
	await _picture.animation_finished
	_picture.play(&"closed" if shut else &"open")
```

**Why it works:** Events holds signals and nothing else, so a foe can say
what happened without knowing who listens, and the bars can listen
without knowing which foes the room holds. Foe watches its own Machine:
the first move out of the state it starts in (Wander, Watch or Hover)
means it has noticed a hero, or been hit. A wake only sets the bars'
`wanted`; each physics frame they turn every hero's position into their
own space with `to_local()`, and drop only once every hero is 0.5 m on
the room's side, their +Z, so the shape never appears round a hero
standing in the doorway. A foe that falls is still in the group `foes`
until the end of the frame, so the bars look for any foe other than the
one that fell.

**Checkpoint:** press **F5**, choose **New Game**, a slot and **Done**.

1. The bars stand open in the north doorway; only their tips show, at
   the top.
2. Walk straight up towards the doorway. About two metres along, the
   blob notices you and the bars drop shut, with their sound.
3. Walk on up: the bars stop you short of the doorway.
4. Fell the blob, the archer and the bat. The bars stay down until the
   last of them falls, then rise. Walk up into the doorway: it lets you
   in.

![The hero beside the north doorway with the bars shut behind them and the blob coming across the room](../../docs/img/10/step-21-game.png)

**If it goes wrong:** *the bars never rise:* the loop in `_on_foe_fell()`
counted the foe that just fell. It leaves with `queue_free()`, at the end
of the frame, so it is still in the group `foes` when the news comes; the
`other != foe` test leaves it out. In a probe without that test, the bars
stayed shut after the last foe fell.

**Solution:** [solutions/step-21/](solutions/step-21/)

## Part 4: a run of seeded rooms

Part 4 turns the one room into a run: room templates (step 22), a floor
of them laid out from the seed (23), doors that take you from room to room
(24), keys, a locked door and treasure (25), three floors (26), the Warden
(27), and the run's end (28).

### Step 22: Rooms as scenes

**Goal:** make the room a base scene with a doorway in the middle of each
side, and three room templates inherited from it, each with its own
pillars or water, props and spawn points, and a navigation mesh it bakes
for itself.

4.7 has a Scene Paint tool for placing scenes on a grid, but in 4.7.2 it
works in 2D only, so the props in these 3D rooms are placed by hand.

**Nodes and settings:**

1. **Scripts.** Make `res://scripts/door.gd` and `res://scripts/room.gd`,
   both inheriting `Node3D`, with the two blocks of code below.
2. **The door.** Make a new scene with a **Node3D** root named `Door`,
   saved as `res://scenes/door.tscn`, and drag `scripts/door.gd` onto it.
   A door stands on the wall's inner face, its +Z (the blue arrow) into the
   room. Add these children:

   | Node | Type | Properties |
   | --- | --- | --- |
   | `Bars` | instance of `bars.tscn` | **Position** (0, 0, -0.1) |
   | `Light` | AreaLight3D | as step 12's `DoorLight`: **Area > Size** (1, 2), **Energy** 16, **Range** 3, **Color** `9eb8ff`; **Position** (0, 1, 0), **Rotation** (0, 180, 0) |
   | `Entry` | Marker3D | **Position** (0, 0, 1.5): where a hero who comes in by this door stands |

3. **The base room.** Open `scenes/room.tscn` and drag `scripts/room.gd`
   onto `Room`. Select `Blocks` and change the painting:

   - **Erase the two pillars**, `pillar_lo` and `pillar_hi` at (3, 0, 2),
     (3, 1, 2), (9, 0, 2) and (9, 1, 2): each template paints its own.
   - **Open the other three doorways** and close each in with a niche.
     "0, 1" means both levels:

     | Doorway | Erase | `door_frame_l` | `door_frame_r` | `floor_a` | `wall` |
     | --- | --- | --- | --- | --- | --- |
     | West | (0, 0, 4), (0, 1, 4) | (0, 0, 5), (0, 1, 5) | (0, 0, 3), (0, 1, 3) | (-1, -1, 4) | (-1, 0 and 1, 3), (-1, 0 and 1, 5), (-2, 0 and 1, 4) |
     | East | (12, 0, 4), (12, 1, 4) | (12, 0, 3), (12, 1, 3) | (12, 0, 5), (12, 1, 5) | (13, -1, 4) | (13, 0 and 1, 3), (13, 0 and 1, 5), (14, 0 and 1, 4) |
     | South | (6, 0, 8) | (7, 0, 8) | (5, 0, 8) | (6, -1, 9) | (5, 0, 9), (7, 0, 9), (6, 0, 10) |
     | North | | | | | (5, 0 to 2, -1) and (7, 0 to 2, -1), the niche's sides |

     Before painting a frame, turn it with **S** (**Cursor Rotate Y** in
     the GridMap panel, a quarter turn each press) until its carved side
     faces into the room; **Alt+G** (**Clear Rotation**) undoes the turn.
   - **Add these children** to `Room`:

     | Node | Type | Properties |
     | --- | --- | --- |
     | `Navigation` | NavigationRegion3D | **Navigation Mesh:** New NavigationMesh; **Geometry > Parsed Geometry Type** Static Colliders; leave **Source Geometry Mode** at Root Node Children. Don't bake it: the room bakes it when it runs |
     | `Torches` | Node3D | the torches and braziers, moved here from the dungeon (below) |
     | `North`, `East`, `South`, `West` | instances of `door.tscn` | as the table below |
     | `Spawns` | Node3D | empty: the templates fill it |

     | Door | Position | Rotation | Side | Height |
     | --- | --- | --- | --- | --- |
     | `North` | (6.5, 0, 1) | (0, 0, 0) | North | 2 |
     | `East` | (12, 0, 4.5) | (0, -90, 0) | East | 2 |
     | `South` | (6.5, 0, 8) | (0, 180, 0) | South | 1 |
     | `West` | (1, 0, 4.5) | (0, 90, 0) | West | 2 |

     ![The base room open in the editor with the West door selected: the Inspector boxes Side West and Height 2, and the Scene dock boxes North, East, South, Spawns and Navigation, with South opened to show Bars, Light and Entry](../../docs/img/10/step-22-base.png)
   - **The torches.** Open `dungeon.tscn`, select `Torches` and press
     **Ctrl+X**; in `room.tscn` select `Room` and press **Ctrl+V**. Its
     four fires keep their positions.
   - **No light from the south.** Right-click `South` and tick **Editable
     Children**, select its `Light` and turn **Visible** off: a light in
     the south doorway would shine on the face of every sprite.

   Press **Ctrl+S**.
4. **The templates.** Make a folder `scenes/rooms`. Choose **Scene > New
   Inherited Scene**, pick `scenes/room.tscn`, and save the new scene as
   `res://scenes/rooms/hall.tscn`. Paint and add what the table says. The
   props are children of `Room`; for the hall, cut `CrystalWest`,
   `PotWest` and `PotEast` from the dungeon and paste them here. Each
   spawn is a **Marker3D** in `Spawns`, named `Spawn1` to `Spawn4`. Then
   do the same for `crypt.tscn` and `pools.tscn`.

   | Template | Blocks | Props | Spawns |
   | --- | --- | --- | --- |
   | `hall` | `pillar_lo` at (3, 0, 2) and (9, 0, 2), `pillar_hi` on each at level 1 | `CrystalWest` (2, 0, 1.8), `PotWest` (1.5, 0, 6.5), `PotEast` (11.5, 0, 6.5) | (4.5, 0, 4.5), (8.5, 0, 4.5), (2.5, 0, 7), (10.5, 0, 7) |
   | `crypt` | `pillar_lo` and `pillar_hi` at (4, 3), (8, 3), (4, 5) and (8, 5) | pots `PotNorthWest` (1.5, 0, 1.5) and `PotNorthEast` (11.5, 0, 1.5) | (2.5, 0, 2.5), (10.5, 0, 2.5), (2.5, 0, 7.5), (10.5, 0, 7.5) |
   | `pools` | `water` on level -1 at x 2 to 4 and 8 to 10, z 1 and 2, over the floor | none | (4.5, 0, 6.5), (8.5, 0, 6.5), (1.5, 0, 7.5), (11.5, 0, 7.5) |

   Keep spawns on open floor and at least 2 m from the middle, where step
   25 puts what a room is for, and from each door's entry, so no foe
   starts in a doorway.

   ![The hall open in the editor, a scene inherited from room.tscn: the Scene dock boxes CrystalWest, PotWest, PotEast and Spawns with its four markers, and the Inspector boxes Open Doors with North, East, South and West ticked](../../docs/img/10/step-22.png)
5. **The dungeon.** In `dungeon.tscn`, delete `Navigation`, `DoorLight`
   and `Bars`: each room now has its own, and each door its light and
   bars. Delete `Room` too, drag `scenes/rooms/hall.tscn` onto `Dungeon`,
   rename it `Room`, and drag it to the top of the list. In the Inspector,
   untick East, South and West under **Open Doors**, leaving North.

**Code:** `scripts/door.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Door
extends Node3D
## A doorway in the middle of one side of a room: its bars, the light that
## comes through it, and Entry, where a hero who comes in by it stands. It
## sits on the wall's inner face with its +Z pointing into the room, the
## side the bars keep clear. A room walls up each door the floor doesn't
## open.

## The sides of a room, in the order of Room's open_doors flags.
enum Side { NORTH, EAST, SOUTH, WEST }

## Which side of the room it is on.
@export var side := Side.NORTH
## How many blocks high its gap in the wall is, from the floor.
@export_range(1, 3) var height := 2


## The cells of its gap in the room's Blocks, from the floor up. A door is a
## child of its room, so its position is in the room's space.
func gap_cells() -> Array[Vector3i]:
	# Half a block out of the room from the door is the middle of the gap.
	var middle := position - basis.z * 0.5
	var cells: Array[Vector3i] = []
	for level in height:
		cells.append(Vector3i(floori(middle.x), level, floori(middle.z)))
	return cells


## Where a hero who comes in by this door stands, in the room's space.
func entry() -> Vector3:
	return transform * ($Entry as Node3D).position
```

`scripts/room.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Room
extends Node3D
## A room of the dungeon. Every template is a scene inherited from
## room.tscn: 13 x 9 blocks, Blocks, with a Door in the middle of each
## side, wall torches and braziers, Spawns where foes may start, and the
## props and blocks the template adds. When it is ready it walls up the
## doors the floor didn't open, then bakes its own navigation mesh, so the
## mesh fits the room as it is.

## The doors the floor opens, one flag a side; the others are walled up
## when the room is ready.
@export_flags("North", "East", "South", "West") var open_doors := 15

@onready var _blocks: GridMap = $Blocks
@onready var _navigation: NavigationRegion3D = $Navigation


func _ready() -> void:
	for door in doors():
		if not is_open(door.side):
			_wall_up(door)
	# Blocks makes its colliders at the end of the frame: bake after that.
	_bake.call_deferred()


## True if the floor opened the door on `side`.
func is_open(side: Door.Side) -> bool:
	return open_doors & (1 << side) != 0


## The room's doors; once it is ready, only the open ones are left.
func doors() -> Array[Door]:
	var found: Array[Door] = []
	for child in get_children():
		if child is Door:
			found.append(child)
	return found


## The door on `side`, or null if there is none.
func door_on(side: Door.Side) -> Door:
	for door in doors():
		if door.side == side:
			return door
	return null


## Where foes may start, in the room's space.
func spawn_points() -> Array[Vector3]:
	var points: Array[Vector3] = []
	for marker: Node3D in $Spawns.get_children():
		points.append(marker.position)
	return points


# Fills the door's gap with wall blocks and takes the door away, with its
# bars and its light.
func _wall_up(door: Door) -> void:
	var wall := _blocks.mesh_library.find_item_by_name("wall")
	for cell in door.gap_cells():
		_blocks.set_cell_item(cell, wall)
	remove_child(door)
	door.free()


# Bakes a navigation mesh from the room's own colliders, its blocks and its
# props, with the settings of the one in the scene; the region then uses
# it. Baked here, every template gets a mesh of its own with nothing to
# redo after painting, and it fits the doors as the floor set them.
func _bake() -> void:
	var mesh := _navigation.navigation_mesh.duplicate() as NavigationMesh
	var source := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(mesh, source, self)
	NavigationServer3D.bake_from_source_geometry_data(mesh, source)
	_navigation.navigation_mesh = mesh
```

**Why it works:** an inherited scene starts as its base and stores only
what it changes, so a change to the doors or torches in `room.tscn`
reaches every template. Blocks is the exception: a template that paints
it stores its whole grid. `@export_flags` keeps the four doors in one
number, a bit for each side, shown as four checkboxes. When the room is
ready it fills each closed doorway with wall blocks, frees that door,
bars and light with it, and bakes its navigation mesh from its own
subtree. The bake waits for the end of the frame, when `Blocks` makes its
colliders. Each door works out its gap from its own position and +Z, so
the same scene serves all four sides.

**Checkpoint:** press **F5**, choose **New Game**, a slot and **Done**.

1. The hall looks as before: its pillars, crystal, pots and braziers, the
   north doorway open, and the east, west and south walls whole.
2. Walk towards the blob: it chases you round the pillars on a mesh the
   room baked as it loaded.
3. Quit the game. In `dungeon.tscn`, select `Room`, tick East and West
   under **Open Doors**, and press **F5** again. The side doorways stand
   open with their cool light. Walk into the west one: the niche stops you
   just beyond the wall. Untick them again afterwards.

![The crypt in the game with all four doors open: four pillars round the middle, braziers, the north doorway dark and the side and south walls opened](../../docs/img/10/step-22-game.png)

![The pools in the game with the north and west doors open: two pools of water by the north wall and the hero between the braziers](../../docs/img/10/step-22-game-pools.png)

**If it goes wrong:** *the blob stands still and the archer never backs
away:* `_bake()` is called straight from `_ready()`. `Blocks` makes its
colliders at the end of the frame, so the bake finds only the props and
gives a mesh with no polygons. Call it with `_bake.call_deferred()`. In a
probe that called it straight away, the mesh had no polygons and the
blob moved 0.00 m in 4 s.

**Solution:** [solutions/step-22/](solutions/step-22/)

### Step 23: A floor from the seed

**Goal:** ask for a seed at New Game and, from it, lay out each floor's
rooms on a 5 × 5 grid: the start, three to five fights, the key, the
chest and the stairs, every room reachable. Then build the start room
from that plan.

**Nodes and settings:**

1. **Scripts.** Make `res://scripts/floor_plan.gd`, inheriting
   `RefCounted`, and `res://scripts/new_run.gd`, inheriting `Control`,
   with the code below. Replace `game.gd`, `dungeon.gd`, `door.gd` and
   `room.gd` with theirs.
2. **The seed screen.** Make a new scene with a **Control** root named
   `NewRun`, saved as `res://scenes/new_run.tscn`, and drag
   `scripts/new_run.gd` onto it. Set its **Anchors Preset** to Full Rect
   and its **Theme** to `assets/ui/ui_kit.tres`. Add these children:

   | Node | Type | Properties |
   | --- | --- | --- |
   | `Background` | ColorRect | **Anchors Preset** Full Rect; **Color** `141847` |
   | `Hint` | Label | **Anchors Preset** Bottom Wide; **Offset Top** -16, **Offset Bottom** -4; **Text** "The same seed gives the same dungeon. Empty: a random one."; **Horizontal Alignment** Center |
   | `Keyboard` | instance of `shell/keyboard.tscn` | as it comes |

3. **The title.** Open `shell/title.tscn`, select `Title` and set **Game
   Scene** to `res://scenes/new_run.tscn`.
4. **A seed for F6.** Choose **Project > Project Settings**, turn on
   **Advanced Settings**, and under **Editor > Run** set **Main Run
   Args** to `-- --seed=MOSS`. Everything after `--` goes to the game,
   which reads it with `OS.get_cmdline_user_args()`. Empty the field
   again when you are done: a run with no seed plays the dungeon scene's
   own room.

   ![Project Settings with Advanced Settings on, at Editor > Run: Main Run Args boxed, set to -- --seed=MOSS](../../docs/img/10/step-23-args.png)

**Code:** `scripts/floor_plan.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name FloorPlan extends RefCounted
## One floor's rooms on a 5 x 5 grid, made from the seed: which cells hold a
## room, what each room is for, which of its doors open, and the template it
## is built from. The same two generators always make the same floor.

## What a room is for.
enum Kind { START, FIGHT, KEY, CHEST, STAIRS }

## The grid's width and height, in rooms.
const SIZE := 5
## The cell one step through each side, in Door.Side's order: north first.
## North is up the grid, as it is up the screen.
const STEPS: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]
## A letter for each Kind on the printed map: S start, F fight, K key,
## C chest, D the stairs down.
const LETTERS := "SFKCD"
## How many fight rooms a floor has.
const FIGHTS_LEAST := 3
const FIGHTS_MOST := 5

## The room a floor starts in: the middle of the grid.
var start := Vector2i(2, 2)
## Every room's Kind, by its cell, in the order the walk made them.
var kinds: Dictionary[Vector2i, Kind] = {}
## Every room's open doors, as Room.open_doors: one bit per Door.Side.
var doors: Dictionary[Vector2i, int] = {}
## Every room's template: the path of a scene in scenes/rooms.
var templates: Dictionary[Vector2i, String] = {}


## Makes a floor. `layout` walks out the rooms and `picks` chooses their
## templates from `scenes`, so a new template changes which rooms look how,
## never where they are.
static func make(layout: RandomNumberGenerator, picks: RandomNumberGenerator,
		scenes: PackedStringArray) -> FloorPlan:
	var plan := FloorPlan.new()
	var count := layout.randi_range(FIGHTS_LEAST, FIGHTS_MOST) + 4
	var made: Array[Vector2i] = [plan.start]
	plan.doors[plan.start] = 0
	# A walk from the start, one random side at a time. Stepping off the
	# grid is a step not taken; stepping into a room already made just walks
	# there. A door opens only when the walk steps into a new cell, so each
	# room has exactly one door back towards the start: no loops, and every
	# room is reachable.
	var at := plan.start
	while made.size() < count:
		var side := layout.randi_range(0, 3)
		var next := at + STEPS[side]
		if next.x < 0 or next.y < 0 or next.x >= SIZE or next.y >= SIZE:
			continue
		if not plan.doors.has(next):
			plan.doors[at] |= 1 << side
			plan.doors[next] = 1 << ((side + 2) % 4)
			made.append(next)
		at = next
	for room in made:
		plan.kinds[room] = Kind.FIGHT
		plan.templates[room] = scenes[picks.randi_range(0, scenes.size() - 1)]
	plan.kinds[plan.start] = Kind.START
	# The rooms but the start, farthest first; rooms as far as each other
	# keep the order the walk made them in.
	var steps := plan.steps_from_start()
	var rest := made.slice(1)
	rest.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return steps[a] > steps[b] or (steps[a] == steps[b] and made.find(a) < made.find(b)))
	# The stairs go in the farthest room. On a walk with no loops that room
	# has one door, so locking that door (step 25) shuts the stairs away and
	# nothing else. The key and the chest take the farthest rooms left with
	# one door, or else the farthest rooms left.
	plan.kinds[rest[0]] = Kind.STAIRS
	for kind: Kind in [Kind.KEY, Kind.CHEST]:
		plan.kinds[plan._farthest_fight(rest)] = kind
	return plan


## How many doors each room is from the start, by its cell.
func steps_from_start() -> Dictionary[Vector2i, int]:
	var steps: Dictionary[Vector2i, int] = {start: 0}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var at: Vector2i = queue.pop_front()
		for side in 4:
			var next := at + STEPS[side]
			if doors[at] & (1 << side) != 0 and not steps.has(next):
				steps[next] = steps[at] + 1
				queue.append(next)
	return steps


## How many doors a room has.
func door_count(at: Vector2i) -> int:
	var count := 0
	for side in 4:
		if doors[at] & (1 << side) != 0:
			count += 1
	return count


## The floor as a map, for the Output panel: a letter for each room, a dot
## for each empty cell, and a dash or a bar for each door between rooms.
func _to_string() -> String:
	var lines := PackedStringArray()
	for y in SIZE:
		var rooms := ""
		var below := ""
		for x in SIZE:
			var at := Vector2i(x, y)
			var open: int = doors.get(at, 0)
			rooms += LETTERS[kinds[at]] if kinds.has(at) else "."
			rooms += "-" if open & (1 << Door.Side.EAST) != 0 else " "
			below += "| " if open & (1 << Door.Side.SOUTH) != 0 else "  "
		lines.append(rooms.strip_edges(false, true))
		if y < SIZE - 1:
			lines.append(below.strip_edges(false, true))
	return "\n".join(lines)


# The first room in `rooms` that is still a fight and has one door, or if
# none has, the first that is still a fight.
func _farthest_fight(rooms: Array[Vector2i]) -> Vector2i:
	for room in rooms:
		if kinds[room] == Kind.FIGHT and door_count(room) == 1:
			return room
	for room in rooms:
		if kinds[room] == Kind.FIGHT:
			return room
	return start
```

`scripts/new_run.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Control
## Between the title and the dungeon. A new run asks for its seed on the
## on-screen keyboard, with the row of digits: Done opens the dungeon, Back
## returns to the title. A run loaded with Continue has its seed already and
## goes straight on to the dungeon.

const DUNGEON_SCENE := "res://scenes/dungeon.tscn"
const TITLE_SCENE := "res://shell/title.tscn"

@onready var _keyboard: OnScreenKeyboard = $Keyboard


func _ready() -> void:
	if Game.seed_text() != "":
		# Changing scene from _ready waits for the end of the frame.
		get_tree().change_scene_to_file.call_deferred(DUNGEON_SCENE)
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
	get_tree().change_scene_to_file.call_deferred(DUNGEON_SCENE)
```

Replace `scripts/game.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the run's seed, the
## floor and the room the hero is in, the hero's hearts, coins and keys,
## where they stand, and how many drops the run has rolled. It also makes
## the run's seeded generators and the plan of each floor. An autoload,
## reached as Game.

## The hearts, the coins or the keys went up or down. The HUD listens.
signal changed

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## Full health in half hearts: three hearts of two halves each.
const MAX_HEARTS := 6
## The room a floor starts in, on the floor's 5 x 5 grid of rooms: the middle.
const START_ROOM := [2, 2]
## The longest seed the keyboard takes: letters, digits and spaces.
const SEED_LENGTH := 12
## The room templates: every scene in this folder is a room a floor can use.
const ROOMS_DIR := "res://scenes/rooms"


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: no seed yet ("seed_text" is the seed as typed), floor 1, the
	# middle room, full hearts, empty pockets, the hero where the room puts
	# them ("spot" empty), facing the camera, and no drops rolled yet.
	Saves.defaults = {"seed": 0, "seed_text": "", "floor": 1, "room": START_ROOM,
			"hearts": MAX_HEARTS, "coins": 0, "keys": 0, "spot": [], "heading": [0.0, 1.0],
			"drops": 0}
	# A seed to try a floor with: run the dungeon on its own (F6) with
	# "-- --seed=MOSS" in Project Settings > Editor > Run > Main Run Args.
	# New Game starts a run afresh, so the title's way never sees it.
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--seed="):
			set_seed_text(arg.trim_prefix("--seed="))


## The run's seed: the same seed, the same floors.
func run_seed() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("seed", 0))


## The seed as the player typed it, for the pause menu: "" until one is set.
## A run without a seed (a test, or the dungeon run on its own) plays the
## dungeon scene's own room.
func seed_text() -> String:
	return String(Saves.state.get("seed_text", ""))


## Sets the run's seed from what the player typed. Nothing at all picks a
## number at random, from the global generator: the one roll that should be
## different every time.
func set_seed_text(typed: String) -> void:
	var text := typed.strip_edges()
	if text == "":
		text = str(randi() % 1000000)
	Saves.state["seed_text"] = text
	Saves.state["seed"] = seed_from_text(text)


## The floor the hero is on: 1 the Cellars, 2 the Flooded Halls, 3 the Ember
## Vault.
func floor_number() -> int:
	return int(Saves.state.get("floor", 1))


## The room the hero is in, on the floor's 5 x 5 grid of rooms.
func room() -> Vector2i:
	var at: Array = Saves.state.get("room", START_ROOM)
	return Vector2i(int(at[0]), int(at[1]))


## The hero's health in half hearts, 0 to MAX_HEARTS.
func hearts() -> int:
	return int(Saves.state.get("hearts", MAX_HEARTS))


## Heals the hero, or hurts them with a negative amount, in half hearts. It
## never goes below none or above full.
func add_hearts(amount: int) -> void:
	Saves.state["hearts"] = clampi(hearts() + amount, 0, MAX_HEARTS)
	changed.emit()


func coins() -> int:
	return int(Saves.state.get("coins", 0))


## Adds coins, or takes some away with a negative amount, never below none.
func add_coins(amount: int) -> void:
	Saves.state["coins"] = maxi(coins() + amount, 0)
	changed.emit()


func keys() -> int:
	return int(Saves.state.get("keys", 0))


## Adds keys, or uses some with a negative amount, never below none.
func add_keys(amount: int) -> void:
	Saves.state["keys"] = maxi(keys() + amount, 0)
	changed.emit()


## True if the save says where the hero stands; false for a new run, which
## starts where the room puts them.
func has_spot() -> bool:
	return (Saves.state.get("spot", []) as Array).size() == 3


## Where the hero stands, in metres.
func spot() -> Vector3:
	var at: Array = Saves.state.get("spot", [0, 0, 0])
	return Vector3(float(at[0]), float(at[1]), float(at[2]))


## The way the hero faces along the ground.
func heading() -> Vector3:
	var way: Array = Saves.state.get("heading", [0.0, 1.0])
	return Vector3(float(way[0]), 0.0, float(way[1]))


## Records where the hero stands and the way they face, so a save puts them
## back there.
func set_spot(at: Vector3, way: Vector3) -> void:
	Saves.state["spot"] = [at.x, at.y, at.z]
	Saves.state["heading"] = [way.x, way.z]


## A generator for one use ("layout", "enemies", "drops") on one floor: the
## same seed, floor and use always give the same numbers, and drawing from
## one use never moves another's.
func rng_for(on_floor: int, use: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_from_text("%d:%d:%s" % [run_seed(), on_floor, use])
	return rng


## The rooms of a floor, made from the run's seed: the "layout" stream walks
## them out and the "templates" stream picks each one's scene.
func floor_plan(on_floor: int) -> FloorPlan:
	return FloorPlan.make(rng_for(on_floor, "layout"), rng_for(on_floor, "templates"),
			room_templates())


## Every scene in ROOMS_DIR, in the order of their names, so a seed picks
## the same template on every computer.
func room_templates() -> PackedStringArray:
	var paths := PackedStringArray()
	for file in ResourceLoader.list_directory(ROOMS_DIR):
		if file.ends_with(".tscn"):
			paths.append(ROOMS_DIR.path_join(file))
	paths.sort()
	return paths


## A generator for the next drop. The save counts the run's drops, so its
## nth drop draws the same numbers every time, and a loaded run goes on
## where it was.
func next_drop_rng() -> RandomNumberGenerator:
	var count := int(Saves.state.get("drops", 0))
	Saves.state["drops"] = count + 1
	return rng_for(floor_number(), "drops %d" % count)


## The number a seed's text stands for, as game 09's: digits alone are that
## number; anything else is hashed in capitals, so "Moss" and "MOSS" are the
## same seed.
func seed_from_text(text: String) -> int:
	if text.is_valid_int():
		return text.to_int()
	# FNV-1a, 32 bits: a hash of our own, the same in every version of Godot,
	# and below 2^32, a number the JSON save keeps exactly.
	var number := 2166136261
	for byte in text.to_upper().to_utf8_buffer():
		number = ((number ^ byte) * 16777619) & 0xFFFFFFFF
	return number
```

Replace `scripts/dungeon.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The dungeon: the scene the game plays in. It draws its 3D at the menus'
## pixel size, so the blocks are pixel art like everything else. The hero
## starts where the save says, and a save records where they stand. A run
## with a seed builds its room from the floor's plan. A hero out of hearts
## ends the run.

@onready var _hero: Hero = $Hero
@onready var _camera: FollowCamera = $Camera
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _end_screen: EndScreen = $EndScreen
@onready var _lose_sound: AudioStreamPlayer = $LoseSound


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	_hero.fell.connect(_on_hero_fell)
	if Game.seed_text() != "":
		_build_room()
		# The pause menu shows the seed as it was typed, to share the run.
		_pause_menu.footer = "Seed: %s" % Game.seed_text()
	# A new run leaves the hero where the scene has them; Continue puts them
	# back where they were.
	if Game.has_spot():
		_hero.place(Game.spot(), Game.heading())
		# The camera looked at the scene's spot in its own _ready; look at the
		# hero's at once instead of gliding there.
		_camera.jump()
	print("Dungeon Dash ready: slot %d, floor %d, %d half hearts, %d coins, %d keys" % [
			Saves.slot, Game.floor_number(), Game.hearts(), Game.coins(), Game.keys()])
	get_window().size_changed.connect(_fit_pixels)
	_fit_pixels()


# A run with a seed: the room the hero is in comes from the floor's plan, its
# template with only the doors that lead to rooms. The scene's own room, and
# the foes it keeps for trying things out, are for a run without a seed.
func _build_room() -> void:
	var plan := Game.floor_plan(Game.floor_number())
	var at := Game.room()
	var room := (load(plan.templates[at]) as PackedScene).instantiate() as Room
	room.open_doors = plan.doors[at]
	var old := $Room
	remove_child(old)
	old.free()
	room.name = "Room"
	add_child(room)
	move_child(room, 0)
	# The start room is quiet. Step 24 fills the others.
	if plan.kinds[at] == FloorPlan.Kind.START:
		for child in get_children():
			if child.is_in_group(&"foes"):
				child.free()
	print("Floor %d of seed %s:\n%s" % [Game.floor_number(), Game.seed_text(), plan])


# The window shows the 320x180 menus scaled up a whole number of times: 4 in
# a 1280x720 window, 6 at 1920x1080. Drawing the 3D at one over that keeps
# one 3D pixel the size of one menu pixel at any window size.
func _fit_pixels() -> void:
	var factor := get_window().get_stretch_transform().x.x
	get_viewport().scaling_3d_scale = 1.0 / factor


# Just before a save: where the hero stands is where Continue will put them.
func _on_saving() -> void:
	Game.set_spot(_hero.position, _hero.heading())


# The hero is out of hearts: the run is lost. The end screen pauses the game,
# and the music with it; the sound plays on through the pause.
func _on_hero_fell() -> void:
	_lose_sound.play()
	_end_screen.open("Fallen", "The dungeon keeps you this time.")
```

A walled-up door used to leave its niche outside the room, which shows
now that most rooms have closed doors. Replace `scripts/door.gd` with
this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Door
extends Node3D
## A doorway in the middle of one side of a room: its bars, the light that
## comes through it, and Entry, where a hero who comes in by it stands. It
## sits on the wall's inner face with its +Z pointing into the room, the
## side the bars keep clear. A room walls up each door the floor doesn't
## open.

## The sides of a room, in the order of Room's open_doors flags.
enum Side { NORTH, EAST, SOUTH, WEST }

## Which side of the room it is on.
@export var side := Side.NORTH
## How many blocks high its gap in the wall is, from the floor.
@export_range(1, 3) var height := 2


## The cells of its gap in the room's Blocks, from the floor up. A door is a
## child of its room, so its position is in the room's space.
func gap_cells() -> Array[Vector3i]:
	# Half a block out of the room from the door is the middle of the gap.
	var middle := position - basis.z * 0.5
	var cells: Array[Vector3i] = []
	for level in height:
		cells.append(Vector3i(floori(middle.x), level, floori(middle.z)))
	return cells


## The cells of the niche outside its gap, from the floor below up to the
## tallest wall: the floor beyond the doorway and the walls round it. A room
## clears them when it walls the door up, so nothing sticks out of the room.
func niche_cells() -> Array[Vector3i]:
	var middle := position - basis.z * 0.5
	var cells: Array[Vector3i] = []
	for out in range(1, 3):
		for across in range(-1, 2):
			var at := middle - basis.z * out + basis.x * across
			for level in range(-1, 3):
				cells.append(Vector3i(floori(at.x), level, floori(at.z)))
	return cells


## Where a hero who comes in by this door stands, in the room's space.
func entry() -> Vector3:
	return transform * ($Entry as Node3D).position
```

Replace `scripts/room.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Room
extends Node3D
## A room of the dungeon. Every template is a scene inherited from
## room.tscn: 13 x 9 blocks, Blocks, with a Door in the middle of each
## side, wall torches and braziers, Spawns where foes may start, and the
## props and blocks the template adds. When it is ready it walls up the
## doors the floor didn't open, then bakes its own navigation mesh, so the
## mesh fits the room as it is.

## The doors the floor opens, one flag a side; the others are walled up
## when the room is ready.
@export_flags("North", "East", "South", "West") var open_doors := 15

@onready var _blocks: GridMap = $Blocks
@onready var _navigation: NavigationRegion3D = $Navigation


func _ready() -> void:
	for door in doors():
		if not is_open(door.side):
			_wall_up(door)
	# Blocks makes its colliders at the end of the frame: bake after that.
	_bake.call_deferred()


## True if the floor opened the door on `side`.
func is_open(side: Door.Side) -> bool:
	return open_doors & (1 << side) != 0


## The room's doors; once it is ready, only the open ones are left.
func doors() -> Array[Door]:
	var found: Array[Door] = []
	for child in get_children():
		if child is Door:
			found.append(child)
	return found


## The door on `side`, or null if there is none.
func door_on(side: Door.Side) -> Door:
	for door in doors():
		if door.side == side:
			return door
	return null


## Where foes may start, in the room's space.
func spawn_points() -> Array[Vector3]:
	var points: Array[Vector3] = []
	for marker: Node3D in $Spawns.get_children():
		points.append(marker.position)
	return points


# Fills the door's gap with wall blocks, clears its niche outside, and takes
# the door away, with its bars and its light.
func _wall_up(door: Door) -> void:
	var wall := _blocks.mesh_library.find_item_by_name("wall")
	for cell in door.gap_cells():
		_blocks.set_cell_item(cell, wall)
	for cell in door.niche_cells():
		_blocks.set_cell_item(cell, GridMap.INVALID_CELL_ITEM)
	remove_child(door)
	door.free()


# Bakes a navigation mesh from the room's own colliders, its blocks and its
# props, with the settings of the one in the scene; the region then uses
# it. Baked here, every template gets a mesh of its own with nothing to
# redo after painting, and it fits the doors as the floor set them.
func _bake() -> void:
	var mesh := _navigation.navigation_mesh.duplicate() as NavigationMesh
	var source := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(mesh, source, self)
	NavigationServer3D.bake_from_source_geometry_data(mesh, source)
	_navigation.navigation_mesh = mesh
```

**Why it works:** the walk opens a door only when it steps into a new
cell, so each room has exactly one door back towards the start. The
rooms form a tree: every room can be reached and there are no loops. On a
tree the room farthest from the start has one door, so step 25 can lock
the stairs behind it without cutting anything else off. Game makes the
plan from two streams of the run's seed, `"layout"` and `"templates"`,
so the same seed always gives the same floors, and a drop rolled in
between never moves them. A new template changes how rooms look, not
where they are. `print()` and `str()` call `_to_string()`, so printing
the plan draws the map.

**Checkpoint:** press **F5**, choose **New Game**, a slot and **Done**.

1. The keyboard asks for a seed, now with a row of digits. Type `MOSS`
   and choose **Done**. MOSS starts you in the hall with doors west and
   east only. The north and south walls are whole, nothing sticks out
   behind them, and no foes are there.

   ![The hall in the game for seed MOSS: doorways open to the west and east, the north and south walls whole, the hero between the braziers and no foes](../../docs/img/10/step-23-game.png)

2. The Output panel shows the floor, below Godot's own first lines. S is
   where you stand, F a fight, K the key, C the chest, D the stairs, and
   a dash or a bar is a door:

   ```text
   Floor 1 of seed MOSS:
   . . . F-F
         | |
   . . . F C
         | |
   . K-S-F D

   . . . . .

   . . . . .
   ```

3. Press **Esc**: the pause menu's footer says `Seed: MOSS`. Return to
   the title and start a New Game with MOSS again: the map is the same.
   Choose **Done** with no seed and the game picks a number, which the
   pause menu shows.
4. With `-- --seed=MOSS` in Main Run Args, open `dungeon.tscn` and press
   **F6**: the same map prints. Empty Main Run Args and press **F6**
   again: with no seed you get step 22's hall with its foes.

   ![The script editor showing floor_plan.gd's _to_string, with the Output panel boxed: Floor 1 of seed MOSS and its map of letters, dashes and bars, then Dungeon Dash ready](../../docs/img/10/step-23.png)

![The seed screen: Type a seed, MOSS typed, a row of digits above the letters, and the hint The same seed gives the same dungeon. Empty: a random one.](../../docs/img/10/step-23-game-seed.png)

**If it goes wrong:** *the same seed gives a different floor every
time:* the walk draws its side with `randi_range(0, 3)`, the global
generator, instead of `layout.randi_range(0, 3)`. Each `randi_range()`
must come from the generator Game handed in. In a test run with that
change, seed MOSS gave floor 1 two different sets of rooms.

**Solution:** [solutions/step-23/](solutions/step-23/)

### Step 24: Moving between rooms

**Goal:** walk out of a door into the room beyond it, built from the
plan with one room loaded at a time, with the camera cutting to you and
each fight room filled from the floor's table of foes.

**Nodes and settings:**

1. **Scripts.** Make `res://scripts/foe_table.gd`, inheriting
   `Resource`, with the code below. Replace `game.gd`, `dungeon.gd`,
   `door.gd` and `room.gd` with theirs.
2. **The foe tables.** Make a folder `data/foes`. Right-click it, choose
   **Create New > Resource...**, pick **FoeTable** and save it as
   `cellars.tres`. In the Inspector, add `blob.tscn`, `archer.tscn` and
   `bat.tscn` to **Foes**, in that order, and fill in the rest from the
   table. Then make `flooded.tres` and `ember.tres` the same way.

   | Table | Weights | Least | Most |
   | --- | --- | --- | --- |
   | `cellars.tres` | 3, 1, 1 | 2 | 3 |
   | `flooded.tres` | 2, 2, 3 | 3 | 4 |
   | `ember.tres` | 2, 3, 2 | 3 | 4 |

   ![cellars.tres in the Inspector: Foes holds blob.tscn, archer.tscn and bat.tscn, Weights 3, 1 and 1, Least 2 and Most 3, all boxed](../../docs/img/10/step-24-table.png)

   Write `weights`' default as `PackedFloat32Array()`, as the code does.
   With `= []` the Inspector showed the table's weights as empty, though
   the game still read them.
3. **The door's Exit.** Open `scenes/door.tscn` and add an **Area3D**
   named `Exit` to `Door`. Under **Collision**, untick every **Layer**
   and tick only **Mask** 2 (heroes). Give it a **CollisionShape3D**
   child named `Shape`, with **Shape** a New BoxShape3D of **Size**
   (1, 2, 0.5) and **Position** (0, 1, -1.5): the niche beyond the bars.

   ![door.tscn with Exit's Shape selected: a box beyond the bars, with Shape and Position (0, 1, -1.5) boxed in the Inspector](../../docs/img/10/step-24.png)

   ![Exit selected: the Inspector boxes Collision Layer with nothing ticked and Mask with only 2 ticked](../../docs/img/10/step-24-exit.png)

**Code:** `scripts/foe_table.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name FoeTable
extends Resource
## Which foes a floor's fight rooms hold: each foe's scene with a weight,
## and how many a room holds. Lower floors have tables of their own, with
## more foes and other weights. roll() draws with the generator it is
## given, so a room's own seeded generator fills it the same way every time.

## The foes' scenes.
@export var foes: Array[PackedScene] = []
## How often each foe comes up against the others, in the order of foes:
## 2 twice as often as 1, and 0 never.
@export var weights := PackedFloat32Array()
## How many foes a fight room holds: a whole number from least to most.
@export_range(1, 4) var least := 2
@export_range(1, 4) var most := 3


## Draws a room's foes: their scenes, as many as the room holds.
func roll(rng: RandomNumberGenerator) -> Array[PackedScene]:
	var drawn: Array[PackedScene] = []
	if foes.is_empty():
		return drawn
	for i in rng.randi_range(least, most):
		var index := rng.rand_weighted(weights)
		if index >= 0:
			drawn.append(foes[index])
	return drawn
```

Replace `scripts/door.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Door
extends Node3D
## A doorway in the middle of one side of a room: its bars, the light that
## comes through it, Entry, where a hero who comes in by it stands, and
## Exit, an area in the niche beyond the bars that tells when a hero walks
## out. It sits on the wall's inner face with its +Z pointing into the room,
## the side the bars keep clear. A room walls up each door the floor
## doesn't open.

## A hero walked out through the doorway, into the niche beyond it.
signal crossed

## The sides of a room, in the order of Room's open_doors flags.
enum Side { NORTH, EAST, SOUTH, WEST }

## Which side of the room it is on.
@export var side := Side.NORTH
## How many blocks high its gap in the wall is, from the floor.
@export_range(1, 3) var height := 2


func _ready() -> void:
	($Exit as Area3D).body_entered.connect(func(_body: Node3D) -> void: crossed.emit())


## The cells of its gap in the room's Blocks, from the floor up. A door is a
## child of its room, so its position is in the room's space.
func gap_cells() -> Array[Vector3i]:
	# Half a block out of the room from the door is the middle of the gap.
	var middle := position - basis.z * 0.5
	var cells: Array[Vector3i] = []
	for level in height:
		cells.append(Vector3i(floori(middle.x), level, floori(middle.z)))
	return cells


## The cells of the niche outside its gap, from the floor below up to the
## tallest wall: the floor beyond the doorway and the walls round it. A room
## clears them when it walls the door up, so nothing sticks out of the room.
func niche_cells() -> Array[Vector3i]:
	var middle := position - basis.z * 0.5
	var cells: Array[Vector3i] = []
	for out in range(1, 3):
		for across in range(-1, 2):
			var at := middle - basis.z * out + basis.x * across
			for level in range(-1, 3):
				cells.append(Vector3i(floori(at.x), level, floori(at.z)))
	return cells


## Where a hero who comes in by this door stands, in the room's space.
func entry() -> Vector3:
	return transform * ($Entry as Node3D).position
```

Replace `scripts/room.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Room
extends Node3D
## A room of the dungeon. Every template is a scene inherited from
## room.tscn: 13 x 9 blocks, Blocks, with a Door in the middle of each
## side, wall torches and braziers, Spawns where foes may start, and the
## props and blocks the template adds. When it is ready it walls up the
## doors the floor didn't open, then bakes its own navigation mesh, so the
## mesh fits the room as it is. It tells when a hero walks out of a door.

## A hero walked out through the open door on `side`.
signal left(side: Door.Side)

## The doors the floor opens, one flag a side; the others are walled up
## when the room is ready.
@export_flags("North", "East", "South", "West") var open_doors := 15

# The physics frame the room was built in.
var _built := 0

@onready var _blocks: GridMap = $Blocks
@onready var _navigation: NavigationRegion3D = $Navigation


func _ready() -> void:
	_built = Engine.get_physics_frames()
	for door in doors():
		if not is_open(door.side):
			_wall_up(door)
		else:
			door.crossed.connect(_on_door_crossed.bind(door.side))
	# Blocks makes its colliders at the end of the frame: bake after that.
	_bake.call_deferred()


# A hero walked out of the door on `side`. A hero coming in stands at a
# door's Entry from the frame the room is built, but on the next physics
# frame the Exit on the side they came out of, made where the old room's
# was, can still report them, though they stand across the room: a
# crossing that soon doesn't count.
func _on_door_crossed(side: Door.Side) -> void:
	if Engine.get_physics_frames() - _built < 2:
		return
	left.emit(side)


## True if the floor opened the door on `side`.
func is_open(side: Door.Side) -> bool:
	return open_doors & (1 << side) != 0


## The room's doors; once it is ready, only the open ones are left.
func doors() -> Array[Door]:
	var found: Array[Door] = []
	for child in get_children():
		if child is Door:
			found.append(child)
	return found


## The door on `side`, or null if there is none.
func door_on(side: Door.Side) -> Door:
	for door in doors():
		if door.side == side:
			return door
	return null


## Where foes may start, in the room's space.
func spawn_points() -> Array[Vector3]:
	var points: Array[Vector3] = []
	for marker: Node3D in $Spawns.get_children():
		points.append(marker.position)
	return points


# Fills the door's gap with wall blocks, clears its niche outside, and takes
# the door away, with its bars and its light.
func _wall_up(door: Door) -> void:
	var wall := _blocks.mesh_library.find_item_by_name("wall")
	for cell in door.gap_cells():
		_blocks.set_cell_item(cell, wall)
	for cell in door.niche_cells():
		_blocks.set_cell_item(cell, GridMap.INVALID_CELL_ITEM)
	remove_child(door)
	door.free()


# Bakes a navigation mesh from the room's own colliders, its blocks and its
# props, with the settings of the one in the scene; the region then uses
# it. Baked here, every template gets a mesh of its own with nothing to
# redo after painting, and it fits the doors as the floor set them.
func _bake() -> void:
	var mesh := _navigation.navigation_mesh.duplicate() as NavigationMesh
	var source := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(mesh, source, self)
	NavigationServer3D.bake_from_source_geometry_data(mesh, source)
	_navigation.navigation_mesh = mesh
```

Replace `scripts/game.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the run's seed, the
## floor and the room the hero is in, the hero's hearts, coins and keys,
## where they stand, and how many drops the run has rolled. It also makes
## the run's seeded generators and the plan of each floor. An autoload,
## reached as Game.

## The hearts, the coins or the keys went up or down. The HUD listens.
signal changed

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## Full health in half hearts: three hearts of two halves each.
const MAX_HEARTS := 6
## The room a floor starts in, on the floor's 5 x 5 grid of rooms: the middle.
const START_ROOM := [2, 2]
## The longest seed the keyboard takes: letters, digits and spaces.
const SEED_LENGTH := 12
## The room templates: every scene in this folder is a room a floor can use.
const ROOMS_DIR := "res://scenes/rooms"
## Each floor's foes, floor 1 first.
const FOE_TABLES: Array[String] = ["res://data/foes/cellars.tres",
		"res://data/foes/flooded.tres", "res://data/foes/ember.tres"]


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: no seed yet ("seed_text" is the seed as typed), floor 1, the
	# middle room, no rooms cleared, full hearts, empty pockets, the hero
	# where the room puts them ("spot" empty), facing the camera, and no
	# drops rolled yet.
	Saves.defaults = {"seed": 0, "seed_text": "", "floor": 1, "room": START_ROOM,
			"cleared": [], "hearts": MAX_HEARTS, "coins": 0, "keys": 0, "spot": [],
			"heading": [0.0, 1.0], "drops": 0}
	# A seed to try a floor with: run the dungeon on its own (F6) with
	# "-- --seed=MOSS" in Project Settings > Editor > Run > Main Run Args.
	# New Game starts a run afresh, so the title's way never sees it.
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--seed="):
			set_seed_text(arg.trim_prefix("--seed="))


## The run's seed: the same seed, the same floors.
func run_seed() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("seed", 0))


## The seed as the player typed it, for the pause menu: "" until one is set.
## A run without a seed (a test, or the dungeon run on its own) plays the
## dungeon scene's own room.
func seed_text() -> String:
	return String(Saves.state.get("seed_text", ""))


## Sets the run's seed from what the player typed. Nothing at all picks a
## number at random, from the global generator: the one roll that should be
## different every time.
func set_seed_text(typed: String) -> void:
	var text := typed.strip_edges()
	if text == "":
		text = str(randi() % 1000000)
	Saves.state["seed_text"] = text
	Saves.state["seed"] = seed_from_text(text)


## The floor the hero is on: 1 the Cellars, 2 the Flooded Halls, 3 the Ember
## Vault.
func floor_number() -> int:
	return int(Saves.state.get("floor", 1))


## The room the hero is in, on the floor's 5 x 5 grid of rooms.
func room() -> Vector2i:
	var at: Array = Saves.state.get("room", START_ROOM)
	return Vector2i(int(at[0]), int(at[1]))


## Moves the hero to another room of the floor.
func set_room(at: Vector2i) -> void:
	Saves.state["room"] = [at.x, at.y]


## True if the hero has cleared that room of the floor: its foes stay gone.
func is_cleared(at: Vector2i) -> bool:
	return _cell_text(at) in (Saves.state.get("cleared", []) as Array)


## Marks a room of the floor cleared.
func set_cleared(at: Vector2i) -> void:
	var cleared: Array = Saves.state.get("cleared", [])
	if not _cell_text(at) in cleared:
		cleared.append(_cell_text(at))
	Saves.state["cleared"] = cleared


## The hero's health in half hearts, 0 to MAX_HEARTS.
func hearts() -> int:
	return int(Saves.state.get("hearts", MAX_HEARTS))


## Heals the hero, or hurts them with a negative amount, in half hearts. It
## never goes below none or above full.
func add_hearts(amount: int) -> void:
	Saves.state["hearts"] = clampi(hearts() + amount, 0, MAX_HEARTS)
	changed.emit()


func coins() -> int:
	return int(Saves.state.get("coins", 0))


## Adds coins, or takes some away with a negative amount, never below none.
func add_coins(amount: int) -> void:
	Saves.state["coins"] = maxi(coins() + amount, 0)
	changed.emit()


func keys() -> int:
	return int(Saves.state.get("keys", 0))


## Adds keys, or uses some with a negative amount, never below none.
func add_keys(amount: int) -> void:
	Saves.state["keys"] = maxi(keys() + amount, 0)
	changed.emit()


## True if the save says where the hero stands; false for a new run, which
## starts where the room puts them.
func has_spot() -> bool:
	return (Saves.state.get("spot", []) as Array).size() == 3


## Where the hero stands, in metres.
func spot() -> Vector3:
	var at: Array = Saves.state.get("spot", [0, 0, 0])
	return Vector3(float(at[0]), float(at[1]), float(at[2]))


## The way the hero faces along the ground.
func heading() -> Vector3:
	var way: Array = Saves.state.get("heading", [0.0, 1.0])
	return Vector3(float(way[0]), 0.0, float(way[1]))


## Records where the hero stands and the way they face, so a save puts them
## back there.
func set_spot(at: Vector3, way: Vector3) -> void:
	Saves.state["spot"] = [at.x, at.y, at.z]
	Saves.state["heading"] = [way.x, way.z]


## A generator for one use ("layout", "enemies", "drops") on one floor: the
## same seed, floor and use always give the same numbers, and drawing from
## one use never moves another's.
func rng_for(on_floor: int, use: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_from_text("%d:%d:%s" % [run_seed(), on_floor, use])
	return rng


## The rooms of a floor, made from the run's seed: the "layout" stream walks
## them out and the "templates" stream picks each one's scene.
func floor_plan(on_floor: int) -> FloorPlan:
	return FloorPlan.make(rng_for(on_floor, "layout"), rng_for(on_floor, "templates"),
			room_templates())


## Every scene in ROOMS_DIR, in the order of their names, so a seed picks
## the same template on every computer.
func room_templates() -> PackedStringArray:
	var paths := PackedStringArray()
	for file in ResourceLoader.list_directory(ROOMS_DIR):
		if file.ends_with(".tscn"):
			paths.append(ROOMS_DIR.path_join(file))
	paths.sort()
	return paths


## The foes a floor's fight rooms are filled from.
func foe_table(on_floor: int) -> FoeTable:
	return load(FOE_TABLES[clampi(on_floor, 1, FOE_TABLES.size()) - 1]) as FoeTable


## A generator for the next drop. The save counts the run's drops, so its
## nth drop draws the same numbers every time, and a loaded run goes on
## where it was.
func next_drop_rng() -> RandomNumberGenerator:
	var count := int(Saves.state.get("drops", 0))
	Saves.state["drops"] = count + 1
	return rng_for(floor_number(), "drops %d" % count)


## The number a seed's text stands for, as game 09's: digits alone are that
## number; anything else is hashed in capitals, so "Moss" and "MOSS" are the
## same seed.
func seed_from_text(text: String) -> int:
	if text.is_valid_int():
		return text.to_int()
	# FNV-1a, 32 bits: a hash of our own, the same in every version of Godot,
	# and below 2^32, a number the JSON save keeps exactly.
	var number := 2166136261
	for byte in text.to_upper().to_utf8_buffer():
		number = ((number ^ byte) * 16777619) & 0xFFFFFFFF
	return number


# A room's cell as text, "3,2": a save keeps text exactly, where JSON would
# turn the numbers of a Vector2i into 3.0 and 2.0.
func _cell_text(at: Vector2i) -> String:
	return "%d,%d" % [at.x, at.y]
```

Replace `scripts/dungeon.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The dungeon: the scene the game plays in. It draws its 3D at the menus'
## pixel size, so the blocks are pixel art like everything else. The hero
## starts where the save says, and a save records where they stand. A run
## with a seed builds the room the hero is in from the floor's plan, one
## room at a time, and the next when they walk out of a door. A hero out of
## hearts ends the run.

@onready var _hero: Hero = $Hero
@onready var _camera: FollowCamera = $Camera
@onready var _pause_menu: PauseMenu = $PauseMenu

# The floor's plan, in a run with a seed.
var _plan: FloorPlan
@onready var _end_screen: EndScreen = $EndScreen
@onready var _lose_sound: AudioStreamPlayer = $LoseSound


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	_hero.fell.connect(_on_hero_fell)
	if Game.seed_text() != "":
		_plan = Game.floor_plan(Game.floor_number())
		print("Floor %d of seed %s:\n%s" % [Game.floor_number(), Game.seed_text(), _plan])
		# The scene's own foes are for a run without a seed.
		for child in get_children():
			if child.is_in_group(&"foes"):
				child.free()
		_build_room()
		Events.foe_fell.connect(_on_foe_fell)
		# The pause menu shows the seed as it was typed, to share the run.
		_pause_menu.footer = "Seed: %s" % Game.seed_text()
	# A new run leaves the hero where the scene has them; Continue puts them
	# back where they were.
	if Game.has_spot():
		_hero.place(Game.spot(), Game.heading())
		# The camera looked at the scene's spot in its own _ready; look at the
		# hero's at once instead of gliding there.
		_camera.jump()
	print("Dungeon Dash ready: slot %d, floor %d, %d half hearts, %d coins, %d keys" % [
			Saves.slot, Game.floor_number(), Game.hearts(), Game.coins(), Game.keys()])
	get_window().size_changed.connect(_fit_pixels)
	_fit_pixels()


# A run with a seed: the room the hero is in comes from the floor's plan, its
# template with only the doors that lead to rooms, in place of the room
# before. A fight room the hero hasn't cleared gets its foes. The scene's
# own room is for a run without a seed.
func _build_room() -> Room:
	var at := Game.room()
	var room := (load(_plan.templates[at]) as PackedScene).instantiate() as Room
	room.open_doors = _plan.doors[at]
	var old := $Room
	remove_child(old)
	old.free()
	room.name = "Room"
	add_child(room)
	move_child(room, 0)
	room.left.connect(_on_room_left)
	if _plan.kinds[at] == FloorPlan.Kind.FIGHT and not Game.is_cleared(at):
		_fill(room, at)
	return room


# Puts foes from the floor's table on the room's spawn points. The room has
# a generator of its own, so it holds the same foes whichever way the hero
# comes in.
func _fill(room: Room, at: Vector2i) -> void:
	var rng := Game.rng_for(Game.floor_number(), "enemies %d,%d" % [at.x, at.y])
	var spots := room.spawn_points()
	var foes := Game.foe_table(Game.floor_number()).roll(rng)
	for i in mini(foes.size(), spots.size()):
		var foe := foes[i].instantiate() as Node3D
		foe.position = spots[i]
		room.add_child(foe)


# The hero walked out of the door on `side`. The physics step that noticed
# is still running: change rooms once it is done.
func _on_room_left(side: Door.Side) -> void:
	_change_room.call_deferred(side)


# The room beyond the door on `side` takes this one's place. The hero stands
# just inside its door back, facing into the room, and the camera cuts to
# them.
func _change_room(side: Door.Side) -> void:
	Game.set_room(Game.room() + FloorPlan.STEPS[side])
	var room := _build_room()
	var door := room.door_on(((side + 2) % 4) as Door.Side)
	_hero.place(door.entry(), door.basis.z)
	_camera.jump()


# A foe fell. If no other foe is left, the room is cleared, and stays so.
func _on_foe_fell(foe: Node3D) -> void:
	for other in get_tree().get_nodes_in_group(&"foes"):
		if other != foe and not other.is_queued_for_deletion():
			return
	Game.set_cleared(Game.room())


# The window shows the 320x180 menus scaled up a whole number of times: 4 in
# a 1280x720 window, 6 at 1920x1080. Drawing the 3D at one over that keeps
# one 3D pixel the size of one menu pixel at any window size.
func _fit_pixels() -> void:
	var factor := get_window().get_stretch_transform().x.x
	get_viewport().scaling_3d_scale = 1.0 / factor


# Just before a save: where the hero stands is where Continue will put them.
func _on_saving() -> void:
	Game.set_spot(_hero.position, _hero.heading())


# The hero is out of hearts: the run is lost. The end screen pauses the game,
# and the music with it; the sound plays on through the pause.
func _on_hero_fell() -> void:
	_lose_sound.play()
	_end_screen.open("Fallen", "The dungeon keeps you this time.")
```

**Why it works:** the Exit sits in the niche, so only a hero who walks
past the bars sets it off, and shut bars keep them in. Changing rooms
frees the room whose area is reporting, and Godot won't remove a
collision object during the physics step that noticed it. So the dungeon
defers the change with `call_deferred()` to the end of the frame. The
new room is built from the plan as the start room was, and the hero is
placed at the Entry of the door they came in by. On the new room's first
physics frame, its Exit on the side the hero came out of, standing where
the old room's stood, still reports them once, though they stand across
the room; without `_on_door_crossed()` ignoring that, a hero who came into
a room with an open door straight ahead went on through it at once: in
seed MOSS, walking east from (1, 2) landed in (3, 2), and north from
(3, 2) in (3, 0). Each fight room draws its
foes from a generator of its own, `rng_for(floor, "enemies 3,2")`, so it
holds the same foes whichever way you reach it. When the last foe falls,
Game adds the room to `cleared`, and a cleared room gets no foes again.

**Checkpoint:** press **F5**, choose **New Game**, a slot, **Done**, and
the seed `MOSS`.

1. Walk west out of the start room. The picture cuts to a quiet room, the
   key room, with you just inside its east door.
2. Walk back east and on through the start room's east door. This is a
   fight room: an archer and a blob from the Cellars' table, and the bars
   drop once you are in.

   ![Seed MOSS's first fight room, the pools, just after the hero came in by the west door: a hooded archer and a blob by the braziers, the north door barred](../../docs/img/10/step-24-game.png)

3. Beat them: the bars rise. Walk out and back in: the room stays empty.

**If it goes wrong:** *walking into a doorway prints "Removing a
CollisionObject node during a physics callback is not allowed" and
"Attempted to free a locked object", and the room doesn't change:*
`_on_room_left()` calls `_change_room(side)` straight away. The Exit's
`body_entered` arrives during the physics step, which may not free the
room it belongs to. Call `_change_room.call_deferred(side)`. In a test
run with the direct call, walking west left the hero in the start room.

**Solution:** [solutions/step-24/](solutions/step-24/)

### Step 25: Keys, a locked door and treasure

**Goal:** lock the door into the stairs room, put its key in the key
room among foes, and give the chest room a chest that opens once, all
kept in the save.

**Nodes and settings:**

1. **Scripts.** Make `res://scripts/reach.gd`, inheriting `Area3D`, and
   `res://scripts/chest.gd`, inheriting `StaticBody3D`, with the code
   below. Replace `pickup.gd`, `door.gd`, `room.gd`, `floor_plan.gd`,
   `game.gd` and `dungeon.gd` with theirs.
2. **The key.** In the FileSystem dock, right-click `scenes/coin.tscn`,
   choose **Duplicate...** and name the copy `key.tscn`. Open it, rename
   its root `Key` and change these:

   | Node | Settings |
   | --- | --- |
   | `Key` | **Coins** 0, **Keys** 1; **Sound** `assets/audio/sfx_key_pickup.wav` |
   | `Shape` | **Shape > Radius** 0.4; **Position** (0, 0.4, 0) |
   | `Picture` | **Texture** `assets/art/dungeon_props.png`; **Region > Rect** (32, 64, 32, 32); **Position** (0, 0.6, 0) |

   ![key.tscn: Key selected, the Inspector boxes Keys 1 and Sound sfx_key_pickup.wav; the key floats in its pickup box in the viewport](../../docs/img/10/step-25-key.png)

3. **The chest.** Make a new scene with a **StaticBody3D** root named
   `Chest`, drag `scripts/chest.gd` onto it, and save it as
   `res://scenes/chest.tscn`. Add these children:

   | Node | Type | Settings |
   | --- | --- | --- |
   | `Shape` | CollisionShape3D | **Shape** New BoxShape3D, **Size** (1, 0.8, 0.7); **Position** (0, 0.4, 0) |
   | `Shadow` | Sprite3D | **Texture** `assets/art/dungeon_shadows.png`; **Region > Enabled** on, **Rect** (320, 48, 64, 48); **Pixel Size** 0.0625; **Modulate** `ffffff99`; **Flags > Texture Filter** Nearest; **Position** (0, 0.02, 0), **Rotation** (-90, 0, 0); **Cast Shadow** Off; **Sorting > Offset** -1 |
   | `Picture` | Sprite3D | **Texture** `assets/art/dungeon_props.png`; **Region > Enabled** on, **Rect** (64, 32, 32, 32); **Offset** (0, 16); **Pixel Size** 0.0625; **Flags > Shaded** on, **Alpha Cut** Opaque Pre-Pass, **Texture Filter** Nearest; **Cast Shadow** Off; **Scale** (1, 1.155, 1) |
   | `Reach` | Area3D | **Script** `scripts/reach.gd`; **Monitorable** off; **Collision > Layer** none, **Mask** 2 |
   | `Reach/Shape` | CollisionShape3D | **Shape** New BoxShape3D, **Size** (2, 1.5, 2); **Position** (0, 0.75, 0) |
   | `Voice` | AudioStreamPlayer | **Stream** `assets/audio/sfx_chest.wav`; **Bus** SFX |

   ![chest.tscn with Reach's Shape selected: a box round the chest, with Picture, Reach, Shape and Voice boxed in the Scene dock and Shape boxed in the Inspector](../../docs/img/10/step-25-chest.png)

4. **The door's Lock.** Open `scenes/door.tscn` and add a
   **StaticBody3D** named `Lock` to `Door`. Leave its **Collision**
   as it is, on layer 1 with the walls, and untick **Visibility >
   Visible**. Give it these children:

   | Node | Type | Settings |
   | --- | --- | --- |
   | `Shape` | CollisionShape3D | **Shape** New BoxShape3D, **Size** (1, 2, 0.2); **Position** (0, 1, -0.3); **Disabled** on |
   | `Picture` | Sprite3D | **Texture** `assets/art/dungeon_props.png`; **Region > Enabled** on, **Rect** (64, 64, 32, 32); **Pixel Size** 0.0625; **Flags > Shaded** on, **Alpha Cut** Opaque Pre-Pass, **Texture Filter** Nearest; **Cast Shadow** Off; **Position** (0, 1, -0.3) |
   | `Reach` | Area3D | **Script** `scripts/reach.gd`; **Monitorable** off; **Collision > Layer** none, **Mask** 2 |
   | `Reach/Shape` | CollisionShape3D | **Shape** New BoxShape3D, **Size** (1.6, 2, 1.5); **Position** (0, 1, 0.75): the floor just inside the doorway |
   | `Unlock` | AudioStreamPlayer | **Stream** `assets/audio/sfx_key.wav`; **Bus** SFX |
   | `Locked` | AudioStreamPlayer | **Stream** `assets/audio/sfx_locked.wav`; **Bus** SFX |

   ![door.tscn with Lock selected: Lock and its six children boxed in the Scene dock, and Visible boxed, unticked, in the Inspector](../../docs/img/10/step-25.png)

   ![Lock's Reach selected: the Inspector boxes Collision Layer with nothing ticked and Mask with only 2 ticked](../../docs/img/10/step-25-reach.png)

**Code:** `scripts/reach.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Reach
extends Area3D
## The space round something a hero can use, such as a chest or a locked
## door: a hero inside it who presses interact uses it. It watches the
## heroes' layer only.

## A hero inside pressed interact.
signal used(hero: Node3D)


func _physics_process(_delta: float) -> void:
	if not Input.is_action_just_pressed(&"interact"):
		return
	for body in get_overlapping_bodies():
		if body.is_in_group(&"heroes"):
			used.emit(body)
			return
```

`scripts/chest.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Chest
extends StaticBody3D
## The chest room's treasure. A hero who stands by it and presses interact
## opens it, once: its coins go to the Game, the lid opens and it creaks.

## Opened by a hero: the room's treasure is taken.
signal opened

## The picture's region on dungeon_props.png, closed and open.
const CLOSED := Rect2(64, 32, 32, 32)
const OPEN := Rect2(96, 32, 32, 32)

## The coins inside.
@export var coins := 10

var is_open := false

@onready var _picture: Sprite3D = $Picture
@onready var _voice: AudioStreamPlayer = $Voice


func _ready() -> void:
	($Reach as Reach).used.connect(_on_used)


## Shows the chest open, as one already emptied is.
func show_open() -> void:
	is_open = true
	_picture.region_rect = OPEN


func _on_used(_hero: Node3D) -> void:
	if is_open:
		return
	show_open()
	Game.add_coins(coins)
	_voice.play()
	opened.emit()
```

Replace `scripts/pickup.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Pickup
extends Area3D
## A coin, a heart or a key on the floor, bobbing. The first hero to touch
## it takes it: its coins, half hearts and keys go to the Game, its sound
## plays, and it is gone.

## A hero took it.
signal taken

## What it gives: coins, half hearts and keys.
@export var coins := 0
@export var hearts := 0
@export var keys := 0
## What it sounds like, taken.
@export var sound: AudioStream

@onready var _picture: Sprite3D = $Picture


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	# Up and down, for ever, so it catches the eye.
	var bob := create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	bob.tween_property(_picture, ^"position:y", _picture.position.y + 0.15, 0.5)
	bob.tween_property(_picture, ^"position:y", _picture.position.y, 0.5)


func _on_body_entered(body: Node3D) -> void:
	# Two heroes on the same frame: the first takes it.
	if not body.is_in_group(&"heroes") or is_queued_for_deletion():
		return
	Game.add_coins(coins)
	Game.add_hearts(hearts)
	Game.add_keys(keys)
	taken.emit()
	# The sound plays from a player of its own, left behind, which frees
	# itself when done: the pickup is gone at once.
	var voice := AudioStreamPlayer.new()
	voice.stream = sound
	voice.bus = &"SFX"
	voice.finished.connect(voice.queue_free)
	add_sibling(voice)
	voice.play()
	queue_free()
```

Replace `scripts/door.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Door
extends Node3D
## A doorway in the middle of one side of a room: its bars, the light that
## comes through it, Entry, where a hero who comes in by it stands, Exit, an
## area in the niche beyond the bars that tells when a hero walks out, and
## Lock, a locked door that the floor may put in the gap. It sits on the
## wall's inner face with its +Z pointing into the room, the side the bars
## keep clear. A room walls up each door the floor doesn't open.

## A hero walked out through the doorway, into the niche beyond it.
signal crossed
## A hero with a key unlocked the door.
signal unlocked

## The sides of a room, in the order of Room's open_doors flags.
enum Side { NORTH, EAST, SOUTH, WEST }

## Which side of the room it is on.
@export var side := Side.NORTH
## How many blocks high its gap in the wall is, from the floor.
@export_range(1, 3) var height := 2

## True while Lock blocks the gap.
var locked := false

@onready var _lock: StaticBody3D = $Lock


func _ready() -> void:
	($Exit as Area3D).body_entered.connect(func(_body: Node3D) -> void: crossed.emit())
	($Lock/Reach as Reach).used.connect(_on_lock_used)


## Locks the door: Lock shows in the gap and blocks it until a hero with a
## key uses it.
func lock() -> void:
	locked = true
	_show_lock(true)


## The cells of its gap in the room's Blocks, from the floor up. A door is a
## child of its room, so its position is in the room's space.
func gap_cells() -> Array[Vector3i]:
	# Half a block out of the room from the door is the middle of the gap.
	var middle := position - basis.z * 0.5
	var cells: Array[Vector3i] = []
	for level in height:
		cells.append(Vector3i(floori(middle.x), level, floori(middle.z)))
	return cells


## The cells of the niche outside its gap, from the floor below up to the
## tallest wall: the floor beyond the doorway and the walls round it. A room
## clears them when it walls the door up, so nothing sticks out of the room.
func niche_cells() -> Array[Vector3i]:
	var middle := position - basis.z * 0.5
	var cells: Array[Vector3i] = []
	for out in range(1, 3):
		for across in range(-1, 2):
			var at := middle - basis.z * out + basis.x * across
			for level in range(-1, 3):
				cells.append(Vector3i(floori(at.x), level, floori(at.z)))
	return cells


## Where a hero who comes in by this door stands, in the room's space.
func entry() -> Vector3:
	return transform * ($Entry as Node3D).position


# A hero by the locked door pressed interact. With a key, it opens for good;
# without one, it rattles and says why.
func _on_lock_used(_hero: Node3D) -> void:
	# A hidden Lock's Reach still sees heroes: hiding a node doesn't take it
	# out of physics.
	if not locked:
		return
	if Game.keys() == 0:
		($Lock/Locked as AudioStreamPlayer).play()
		Toast.show_message("Locked. The key is somewhere on this floor.")
		return
	Game.add_keys(-1)
	locked = false
	_show_lock(false)
	($Lock/Unlock as AudioStreamPlayer).play()
	unlocked.emit()


# Shows Lock in the gap with its shape on, on the walls' layer, so it stops
# heroes as a wall does; or hides it with its shape off.
func _show_lock(shown: bool) -> void:
	_lock.visible = shown
	($Lock/Shape as CollisionShape3D).disabled = not shown
```

Replace `scripts/room.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Room
extends Node3D
## A room of the dungeon. Every template is a scene inherited from
## room.tscn: 13 x 9 blocks, Blocks, with a Door in the middle of each
## side, wall torches and braziers, Spawns where foes may start, and the
## props and blocks the template adds. When it is ready it walls up the
## doors the floor didn't open, then bakes its own navigation mesh, so the
## mesh fits the room as it is. It tells when a hero walks out of a door.

## A hero walked out through the open door on `side`.
signal left(side: Door.Side)

## The room's middle, kept clear by every template: where the key and the
## chest stand.
const MIDDLE := Vector3(6.5, 0, 4.5)

## The doors the floor opens, one flag a side; the others are walled up
## when the room is ready.
@export_flags("North", "East", "South", "West") var open_doors := 15

# The physics frame the room was built in.
var _built := 0

@onready var _blocks: GridMap = $Blocks
@onready var _navigation: NavigationRegion3D = $Navigation


func _ready() -> void:
	_built = Engine.get_physics_frames()
	for door in doors():
		if not is_open(door.side):
			_wall_up(door)
		else:
			door.crossed.connect(_on_door_crossed.bind(door.side))
	# Blocks makes its colliders at the end of the frame: bake after that.
	_bake.call_deferred()


# A hero walked out of the door on `side`. A hero coming in stands at a
# door's Entry from the frame the room is built, but on the next physics
# frame the Exit on the side they came out of, made where the old room's
# was, can still report them, though they stand across the room: a
# crossing that soon doesn't count.
func _on_door_crossed(side: Door.Side) -> void:
	if Engine.get_physics_frames() - _built < 2:
		return
	left.emit(side)


## True if the floor opened the door on `side`.
func is_open(side: Door.Side) -> bool:
	return open_doors & (1 << side) != 0


## The room's doors; once it is ready, only the open ones are left.
func doors() -> Array[Door]:
	var found: Array[Door] = []
	for child in get_children():
		if child is Door:
			found.append(child)
	return found


## The door on `side`, or null if there is none.
func door_on(side: Door.Side) -> Door:
	for door in doors():
		if door.side == side:
			return door
	return null


## Where foes may start, in the room's space.
func spawn_points() -> Array[Vector3]:
	var points: Array[Vector3] = []
	for marker: Node3D in $Spawns.get_children():
		points.append(marker.position)
	return points


# Fills the door's gap with wall blocks, clears its niche outside, and takes
# the door away, with its bars and its light.
func _wall_up(door: Door) -> void:
	var wall := _blocks.mesh_library.find_item_by_name("wall")
	for cell in door.gap_cells():
		_blocks.set_cell_item(cell, wall)
	for cell in door.niche_cells():
		_blocks.set_cell_item(cell, GridMap.INVALID_CELL_ITEM)
	remove_child(door)
	door.free()


# Bakes a navigation mesh from the room's own colliders, its blocks and its
# props, with the settings of the one in the scene; the region then uses
# it. Baked here, every template gets a mesh of its own with nothing to
# redo after painting, and it fits the doors as the floor set them.
func _bake() -> void:
	var mesh := _navigation.navigation_mesh.duplicate() as NavigationMesh
	var source := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(mesh, source, self)
	NavigationServer3D.bake_from_source_geometry_data(mesh, source)
	_navigation.navigation_mesh = mesh
```

Replace `scripts/floor_plan.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name FloorPlan extends RefCounted
## One floor's rooms on a 5 x 5 grid, made from the seed: which cells hold a
## room, what each room is for, which of its doors open, and the template it
## is built from. The same two generators always make the same floor.

## What a room is for.
enum Kind { START, FIGHT, KEY, CHEST, STAIRS }

## The grid's width and height, in rooms.
const SIZE := 5
## The cell one step through each side, in Door.Side's order: north first.
## North is up the grid, as it is up the screen.
const STEPS: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]
## A letter for each Kind on the printed map: S start, F fight, K key,
## C chest, D the stairs down.
const LETTERS := "SFKCD"
## How many fight rooms a floor has.
const FIGHTS_LEAST := 3
const FIGHTS_MOST := 5

## The room a floor starts in: the middle of the grid.
var start := Vector2i(2, 2)
## Every room's Kind, by its cell, in the order the walk made them.
var kinds: Dictionary[Vector2i, Kind] = {}
## Every room's open doors, as Room.open_doors: one bit per Door.Side.
var doors: Dictionary[Vector2i, int] = {}
## Every room's template: the path of a scene in scenes/rooms.
var templates: Dictionary[Vector2i, String] = {}
## The locked door: the room beside the stairs room, and the side of it the
## stairs room is on.
var lock_room := Vector2i(2, 2)
var lock_side := Door.Side.NORTH


## Makes a floor. `layout` walks out the rooms and `picks` chooses their
## templates from `scenes`, so a new template changes which rooms look how,
## never where they are.
static func make(layout: RandomNumberGenerator, picks: RandomNumberGenerator,
		scenes: PackedStringArray) -> FloorPlan:
	var plan := FloorPlan.new()
	var count := layout.randi_range(FIGHTS_LEAST, FIGHTS_MOST) + 4
	var made: Array[Vector2i] = [plan.start]
	plan.doors[plan.start] = 0
	# A walk from the start, one random side at a time. Stepping off the
	# grid is a step not taken; stepping into a room already made just walks
	# there. A door opens only when the walk steps into a new cell, so each
	# room has exactly one door back towards the start: no loops, and every
	# room is reachable.
	var at := plan.start
	while made.size() < count:
		var side := layout.randi_range(0, 3)
		var next := at + STEPS[side]
		if next.x < 0 or next.y < 0 or next.x >= SIZE or next.y >= SIZE:
			continue
		if not plan.doors.has(next):
			plan.doors[at] |= 1 << side
			plan.doors[next] = 1 << ((side + 2) % 4)
			made.append(next)
		at = next
	for room in made:
		plan.kinds[room] = Kind.FIGHT
		plan.templates[room] = scenes[picks.randi_range(0, scenes.size() - 1)]
	plan.kinds[plan.start] = Kind.START
	# The rooms but the start, farthest first; rooms as far as each other
	# keep the order the walk made them in.
	var steps := plan.steps_from_start()
	var rest := made.slice(1)
	rest.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return steps[a] > steps[b] or (steps[a] == steps[b] and made.find(a) < made.find(b)))
	# The stairs go in the farthest room. On a walk with no loops that room
	# has one door, so locking that door (step 25) shuts the stairs away and
	# nothing else. The key and the chest take the farthest rooms left with
	# one door, or else the farthest rooms left.
	plan.kinds[rest[0]] = Kind.STAIRS
	for side in 4:
		if plan.doors[rest[0]] & (1 << side) != 0:
			plan.lock_room = rest[0] + STEPS[side]
			plan.lock_side = ((side + 2) % 4) as Door.Side
	for kind: Kind in [Kind.KEY, Kind.CHEST]:
		plan.kinds[plan._farthest_fight(rest)] = kind
	return plan


## How many doors each room is from the start, by its cell.
func steps_from_start() -> Dictionary[Vector2i, int]:
	var steps: Dictionary[Vector2i, int] = {start: 0}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var at: Vector2i = queue.pop_front()
		for side in 4:
			var next := at + STEPS[side]
			if doors[at] & (1 << side) != 0 and not steps.has(next):
				steps[next] = steps[at] + 1
				queue.append(next)
	return steps


## How many doors a room has.
func door_count(at: Vector2i) -> int:
	var count := 0
	for side in 4:
		if doors[at] & (1 << side) != 0:
			count += 1
	return count


## The floor as a map, for the Output panel: a letter for each room, a dot
## for each empty cell, and a dash or a bar for each door between rooms.
func _to_string() -> String:
	var lines := PackedStringArray()
	for y in SIZE:
		var rooms := ""
		var below := ""
		for x in SIZE:
			var at := Vector2i(x, y)
			var open: int = doors.get(at, 0)
			rooms += LETTERS[kinds[at]] if kinds.has(at) else "."
			rooms += "-" if open & (1 << Door.Side.EAST) != 0 else " "
			below += "| " if open & (1 << Door.Side.SOUTH) != 0 else "  "
		lines.append(rooms.strip_edges(false, true))
		if y < SIZE - 1:
			lines.append(below.strip_edges(false, true))
	return "\n".join(lines)


# The first room in `rooms` that is still a fight and has one door, or if
# none has, the first that is still a fight.
func _farthest_fight(rooms: Array[Vector2i]) -> Vector2i:
	for room in rooms:
		if kinds[room] == Kind.FIGHT and door_count(room) == 1:
			return room
	for room in rooms:
		if kinds[room] == Kind.FIGHT:
			return room
	return start
```

Replace `scripts/game.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the run's seed, the
## floor and the room the hero is in, the hero's hearts, coins and keys,
## where they stand, and how many drops the run has rolled. It also makes
## the run's seeded generators and the plan of each floor. An autoload,
## reached as Game.

## The hearts, the coins or the keys went up or down. The HUD listens.
signal changed

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## Full health in half hearts: three hearts of two halves each.
const MAX_HEARTS := 6
## The room a floor starts in, on the floor's 5 x 5 grid of rooms: the middle.
const START_ROOM := [2, 2]
## The longest seed the keyboard takes: letters, digits and spaces.
const SEED_LENGTH := 12
## The room templates: every scene in this folder is a room a floor can use.
const ROOMS_DIR := "res://scenes/rooms"
## Each floor's foes, floor 1 first.
const FOE_TABLES: Array[String] = ["res://data/foes/cellars.tres",
		"res://data/foes/flooded.tres", "res://data/foes/ember.tres"]


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: no seed yet ("seed_text" is the seed as typed), floor 1, the
	# middle room, no rooms cleared or looted, the locked door locked, full
	# hearts, empty pockets, the hero where the room puts them ("spot"
	# empty), facing the camera, and no drops rolled yet.
	Saves.defaults = {"seed": 0, "seed_text": "", "floor": 1, "room": START_ROOM,
			"cleared": [], "looted": [], "unlocked": false, "hearts": MAX_HEARTS,
			"coins": 0, "keys": 0, "spot": [], "heading": [0.0, 1.0], "drops": 0}
	# A seed to try a floor with: run the dungeon on its own (F6) with
	# "-- --seed=MOSS" in Project Settings > Editor > Run > Main Run Args.
	# New Game starts a run afresh, so the title's way never sees it.
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--seed="):
			set_seed_text(arg.trim_prefix("--seed="))


## The run's seed: the same seed, the same floors.
func run_seed() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("seed", 0))


## The seed as the player typed it, for the pause menu: "" until one is set.
## A run without a seed (a test, or the dungeon run on its own) plays the
## dungeon scene's own room.
func seed_text() -> String:
	return String(Saves.state.get("seed_text", ""))


## Sets the run's seed from what the player typed. Nothing at all picks a
## number at random, from the global generator: the one roll that should be
## different every time.
func set_seed_text(typed: String) -> void:
	var text := typed.strip_edges()
	if text == "":
		text = str(randi() % 1000000)
	Saves.state["seed_text"] = text
	Saves.state["seed"] = seed_from_text(text)


## The floor the hero is on: 1 the Cellars, 2 the Flooded Halls, 3 the Ember
## Vault.
func floor_number() -> int:
	return int(Saves.state.get("floor", 1))


## The room the hero is in, on the floor's 5 x 5 grid of rooms.
func room() -> Vector2i:
	var at: Array = Saves.state.get("room", START_ROOM)
	return Vector2i(int(at[0]), int(at[1]))


## Moves the hero to another room of the floor.
func set_room(at: Vector2i) -> void:
	Saves.state["room"] = [at.x, at.y]


## True if the hero has cleared that room of the floor: its foes stay gone.
func is_cleared(at: Vector2i) -> bool:
	return _cell_text(at) in (Saves.state.get("cleared", []) as Array)


## Marks a room of the floor cleared.
func set_cleared(at: Vector2i) -> void:
	var cleared: Array = Saves.state.get("cleared", [])
	if not _cell_text(at) in cleared:
		cleared.append(_cell_text(at))
	Saves.state["cleared"] = cleared


## True if that room's prize is taken: the key picked up, or the chest
## opened.
func is_looted(at: Vector2i) -> bool:
	return _cell_text(at) in (Saves.state.get("looted", []) as Array)


## Marks a room's prize taken.
func set_looted(at: Vector2i) -> void:
	var looted: Array = Saves.state.get("looted", [])
	if not _cell_text(at) in looted:
		looted.append(_cell_text(at))
	Saves.state["looted"] = looted


## True once the floor's locked door has been opened with a key.
func is_unlocked() -> bool:
	return bool(Saves.state.get("unlocked", false))


func set_unlocked() -> void:
	Saves.state["unlocked"] = true


## The hero's health in half hearts, 0 to MAX_HEARTS.
func hearts() -> int:
	return int(Saves.state.get("hearts", MAX_HEARTS))


## Heals the hero, or hurts them with a negative amount, in half hearts. It
## never goes below none or above full.
func add_hearts(amount: int) -> void:
	Saves.state["hearts"] = clampi(hearts() + amount, 0, MAX_HEARTS)
	changed.emit()


func coins() -> int:
	return int(Saves.state.get("coins", 0))


## Adds coins, or takes some away with a negative amount, never below none.
func add_coins(amount: int) -> void:
	Saves.state["coins"] = maxi(coins() + amount, 0)
	changed.emit()


func keys() -> int:
	return int(Saves.state.get("keys", 0))


## Adds keys, or uses some with a negative amount, never below none.
func add_keys(amount: int) -> void:
	Saves.state["keys"] = maxi(keys() + amount, 0)
	changed.emit()


## True if the save says where the hero stands; false for a new run, which
## starts where the room puts them.
func has_spot() -> bool:
	return (Saves.state.get("spot", []) as Array).size() == 3


## Where the hero stands, in metres.
func spot() -> Vector3:
	var at: Array = Saves.state.get("spot", [0, 0, 0])
	return Vector3(float(at[0]), float(at[1]), float(at[2]))


## The way the hero faces along the ground.
func heading() -> Vector3:
	var way: Array = Saves.state.get("heading", [0.0, 1.0])
	return Vector3(float(way[0]), 0.0, float(way[1]))


## Records where the hero stands and the way they face, so a save puts them
## back there.
func set_spot(at: Vector3, way: Vector3) -> void:
	Saves.state["spot"] = [at.x, at.y, at.z]
	Saves.state["heading"] = [way.x, way.z]


## A generator for one use ("layout", "enemies", "drops") on one floor: the
## same seed, floor and use always give the same numbers, and drawing from
## one use never moves another's.
func rng_for(on_floor: int, use: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_from_text("%d:%d:%s" % [run_seed(), on_floor, use])
	return rng


## The rooms of a floor, made from the run's seed: the "layout" stream walks
## them out and the "templates" stream picks each one's scene.
func floor_plan(on_floor: int) -> FloorPlan:
	return FloorPlan.make(rng_for(on_floor, "layout"), rng_for(on_floor, "templates"),
			room_templates())


## Every scene in ROOMS_DIR, in the order of their names, so a seed picks
## the same template on every computer.
func room_templates() -> PackedStringArray:
	var paths := PackedStringArray()
	for file in ResourceLoader.list_directory(ROOMS_DIR):
		if file.ends_with(".tscn"):
			paths.append(ROOMS_DIR.path_join(file))
	paths.sort()
	return paths


## The foes a floor's fight rooms are filled from.
func foe_table(on_floor: int) -> FoeTable:
	return load(FOE_TABLES[clampi(on_floor, 1, FOE_TABLES.size()) - 1]) as FoeTable


## A generator for the next drop. The save counts the run's drops, so its
## nth drop draws the same numbers every time, and a loaded run goes on
## where it was.
func next_drop_rng() -> RandomNumberGenerator:
	var count := int(Saves.state.get("drops", 0))
	Saves.state["drops"] = count + 1
	return rng_for(floor_number(), "drops %d" % count)


## The number a seed's text stands for, as game 09's: digits alone are that
## number; anything else is hashed in capitals, so "Moss" and "MOSS" are the
## same seed.
func seed_from_text(text: String) -> int:
	if text.is_valid_int():
		return text.to_int()
	# FNV-1a, 32 bits: a hash of our own, the same in every version of Godot,
	# and below 2^32, a number the JSON save keeps exactly.
	var number := 2166136261
	for byte in text.to_upper().to_utf8_buffer():
		number = ((number ^ byte) * 16777619) & 0xFFFFFFFF
	return number


# A room's cell as text, "3,2": a save keeps text exactly, where JSON would
# turn the numbers of a Vector2i into 3.0 and 2.0.
func _cell_text(at: Vector2i) -> String:
	return "%d,%d" % [at.x, at.y]
```

Replace `scripts/dungeon.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The dungeon: the scene the game plays in. It draws its 3D at the menus'
## pixel size, so the blocks are pixel art like everything else. The hero
## starts where the save says, and a save records where they stand. A run
## with a seed builds the room the hero is in from the floor's plan, one
## room at a time, and the next when they walk out of a door. A hero out of
## hearts ends the run.

## What the key room and the chest room hold.
const KEY_SCENE := preload("res://scenes/key.tscn")
const CHEST_SCENE := preload("res://scenes/chest.tscn")
## How many coins a chest holds, least and most.
const CHEST_COINS := Vector2i(8, 15)

# The floor's plan, in a run with a seed.
var _plan: FloorPlan

@onready var _hero: Hero = $Hero
@onready var _camera: FollowCamera = $Camera
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _end_screen: EndScreen = $EndScreen
@onready var _lose_sound: AudioStreamPlayer = $LoseSound


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	_hero.fell.connect(_on_hero_fell)
	if Game.seed_text() != "":
		_plan = Game.floor_plan(Game.floor_number())
		print("Floor %d of seed %s:\n%s" % [Game.floor_number(), Game.seed_text(), _plan])
		# The scene's own foes are for a run without a seed.
		for child in get_children():
			if child.is_in_group(&"foes"):
				child.free()
		_build_room()
		Events.foe_fell.connect(_on_foe_fell)
		# The pause menu shows the seed as it was typed, to share the run.
		_pause_menu.footer = "Seed: %s" % Game.seed_text()
	# A new run leaves the hero where the scene has them; Continue puts them
	# back where they were.
	if Game.has_spot():
		_hero.place(Game.spot(), Game.heading())
		# The camera looked at the scene's spot in its own _ready; look at the
		# hero's at once instead of gliding there.
		_camera.jump()
	print("Dungeon Dash ready: slot %d, floor %d, %d half hearts, %d coins, %d keys" % [
			Saves.slot, Game.floor_number(), Game.hearts(), Game.coins(), Game.keys()])
	get_window().size_changed.connect(_fit_pixels)
	_fit_pixels()


# A run with a seed: the room the hero is in comes from the floor's plan, its
# template with only the doors that lead to rooms, in place of the room
# before. A fight room or the key room gets its foes until it is cleared;
# the key room holds the key and the chest room the chest; the door to the
# stairs is locked until a key opens it. The scene's own room is for a run
# without a seed.
func _build_room() -> Room:
	var at := Game.room()
	var room := (load(_plan.templates[at]) as PackedScene).instantiate() as Room
	room.open_doors = _plan.doors[at]
	var old := $Room
	remove_child(old)
	old.free()
	room.name = "Room"
	add_child(room)
	move_child(room, 0)
	room.left.connect(_on_room_left)
	var kind := _plan.kinds[at]
	if (kind == FloorPlan.Kind.FIGHT or kind == FloorPlan.Kind.KEY) and not Game.is_cleared(at):
		_fill(room, at)
	if kind == FloorPlan.Kind.KEY and not Game.is_looted(at):
		var key := KEY_SCENE.instantiate() as Pickup
		key.position = Room.MIDDLE
		key.taken.connect(Game.set_looted.bind(at))
		room.add_child(key)
	elif kind == FloorPlan.Kind.CHEST:
		var chest := CHEST_SCENE.instantiate() as Chest
		chest.position = Room.MIDDLE
		var rng := Game.rng_for(Game.floor_number(), "chest")
		chest.coins = rng.randi_range(CHEST_COINS.x, CHEST_COINS.y)
		chest.opened.connect(Game.set_looted.bind(at))
		room.add_child(chest)
		if Game.is_looted(at):
			chest.show_open()
	if at == _plan.lock_room and not Game.is_unlocked():
		var door := room.door_on(_plan.lock_side)
		door.lock()
		door.unlocked.connect(Game.set_unlocked)
	return room


# Puts foes from the floor's table on the room's spawn points. The room has
# a generator of its own, so it holds the same foes whichever way the hero
# comes in.
func _fill(room: Room, at: Vector2i) -> void:
	var rng := Game.rng_for(Game.floor_number(), "enemies %d,%d" % [at.x, at.y])
	var spots := room.spawn_points()
	var foes := Game.foe_table(Game.floor_number()).roll(rng)
	for i in mini(foes.size(), spots.size()):
		var foe := foes[i].instantiate() as Node3D
		foe.position = spots[i]
		room.add_child(foe)


# The hero walked out of the door on `side`. The physics step that noticed
# is still running: change rooms once it is done.
func _on_room_left(side: Door.Side) -> void:
	_change_room.call_deferred(side)


# The room beyond the door on `side` takes this one's place. The hero stands
# just inside its door back, facing into the room, and the camera cuts to
# them.
func _change_room(side: Door.Side) -> void:
	Game.set_room(Game.room() + FloorPlan.STEPS[side])
	var room := _build_room()
	var door := room.door_on(((side + 2) % 4) as Door.Side)
	_hero.place(door.entry(), door.basis.z)
	_camera.jump()


# A foe fell. If no other foe is left, the room is cleared, and stays so.
func _on_foe_fell(foe: Node3D) -> void:
	for other in get_tree().get_nodes_in_group(&"foes"):
		if other != foe and not other.is_queued_for_deletion():
			return
	Game.set_cleared(Game.room())


# The window shows the 320x180 menus scaled up a whole number of times: 4 in
# a 1280x720 window, 6 at 1920x1080. Drawing the 3D at one over that keeps
# one 3D pixel the size of one menu pixel at any window size.
func _fit_pixels() -> void:
	var factor := get_window().get_stretch_transform().x.x
	get_viewport().scaling_3d_scale = 1.0 / factor


# Just before a save: where the hero stands is where Continue will put them.
func _on_saving() -> void:
	Game.set_spot(_hero.position, _hero.heading())


# The hero is out of hearts: the run is lost. The end screen pauses the game,
# and the music with it; the sound plays on through the pause.
func _on_hero_fell() -> void:
	_lose_sound.play()
	_end_screen.open("Fallen", "The dungeon keeps you this time.")
```

**Why it works:** every door has a Lock, hidden and with its shape off,
so any door can be locked. The plan names the door into the stairs room,
the only way in since that room has one door, and the dungeon calls
`lock()` when it builds the room on the near side. Shown, the Lock's
shape is on layer 1 with the walls, so it stops the hero like a wall. A
Reach sees only layer 2, the heroes, and reads interact in
`_physics_process()`, so the chest and the lock share one script. A
hidden Lock's Reach still sees heroes, because hiding a node doesn't take
it out of physics, so the door checks `locked` first. Game keeps the rooms
whose prize is taken in `looted` and the open lock in `unlocked`, so a key
taken or a chest opened stays that way after a room change or Continue.

**Checkpoint:** press **F5**, choose **New Game**, a slot, **Done**, and
the seed `MOSS`.

1. Fight your way east, north, north, east and south, into the chest
   room. Its south door is locked. Press **E** (the right face button) by
   it: it rattles, and a toast says "Locked. The key is somewhere on this
   floor."

   ![Seed MOSS's chest room: the hero beside the locked south door, the closed chest in the middle of the room, and the toast "Locked. The key is somewhere on this floor."](../../docs/img/10/step-25-game.png)

2. Press **E** by the chest: its lid opens and your coins go up by 11.
   Press again and nothing happens.
3. Walk back through the cleared rooms to the start room, and on west
   into the key room. Two archers guard the key in the middle, and the
   bars drop. Walk over the key: the HUD's key count goes to 1.

   ![Seed MOSS's key room: the hero by the gold key floating in the middle of the hall, a hooded archer on each side](../../docs/img/10/step-25-game-key.png)

4. Walk back to the chest room: the chest is still open. Press **E** by
   the locked door: it opens, and the key count drops to 0. Walk through
   into the stairs room, empty until step 26.

**If it goes wrong:** *pressing **E** by the chest or the locked door does
nothing:* the Reach still has the Area3D's default **Collision Mask** 1,
the walls' layer, so it never sees the hero on layer 2. Untick 1 and tick
2. In a test run with the chest's Reach on mask 1, interact by the chest
gave 0 coins.

**Solution:** [solutions/step-25/](solutions/step-25/)

### Step 26: Three floors

**Goal:** take the stairs down to the Flooded Halls and the Ember Vault,
each in its own blocks and named on a banner as it starts, with a map of
the rooms seen in the corner.

**Nodes and settings:**

1. **Scripts.** Make `res://scripts/mini_map.gd`, inheriting `Control`,
   with the code below. Replace `game.gd`, `room.gd`, `hud.gd` and
   `dungeon.gd` with theirs.
2. **The stairs.** Make a new scene with an **Area3D** root named
   `Stairs`. Untick **Monitorable**; under **Collision**, untick every
   **Layer** and tick only **Mask** 2. Save it as
   `res://scenes/stairs.tscn` and add:

   | Node | Type | Settings |
   | --- | --- | --- |
   | `Shape` | CollisionShape3D | **Shape** New BoxShape3D, **Size** (0.6, 1, 0.6); **Position** (0, 0.5, 0): the hero has to step onto the stairs, not brush them |
   | `Sign` | Sprite3D | **Texture** `assets/art/dungeon_props.png`; **Region > Enabled** on, **Rect** (128, 64, 32, 32); **Offset** (0, 16); **Pixel Size** 0.0625; **Flags > Billboard** Y-Billboard, **Shaded** on, **Alpha Cut** Opaque Pre-Pass, **Texture Filter** Nearest; **Cast Shadow** Off; **Position** (0, 0, -0.75), **Scale** (1, 1.155, 1) |

   ![stairs.tscn: Stairs selected, its small box and the sign behind it in the viewport, and Collision Layer with nothing ticked and Mask with only 2 ticked boxed in the Inspector](../../docs/img/10/step-26-stairs.png)

3. **The banner and the map.** Open `scenes/hud.tscn`.
   - Add a **NinePatchRect** named `Banner` to `Hud`: **Texture**
     `assets/ui/hud_banner.png`, **Patch Margin** 8, 5, 8, 5 (left, top,
     right, bottom), **Theme** `assets/ui/ui_kit.tres`, **Mouse > Filter**
     Ignore. Set **Layout > Anchors Preset** to Center Top, then
     **Size** (192, 20) and **Position** (64, 24).
   - Give it a **Label** child named `Text`: **Anchors Preset** Full
     Rect, **Text** `Floor 1: The Cellars`, **Horizontal Alignment** and
     **Vertical Alignment** Center. The game fills in the text; this one
     is for laying it out.
   - Add a **Control** named `Map` to `Hud` and drag
     `scripts/mini_map.gd` onto it. Set **Anchors Preset** to Top Right,
     then **Size** (40, 40) and **Position** (276, 4): five 8 px rooms
     each way, 4 px in from the corner. **Mouse > Filter** Ignore.

   ![hud.tscn with Banner selected: the banner across the top of the screen with "Floor 1: The Cellars" on it; Map, Banner and Text boxed in the Scene dock, and Texture and Patch Margin Left 8 boxed in the Inspector](../../docs/img/10/step-26.png)

   ![Map selected: a 40 x 40 box in the top right corner, with Anchors Preset Top Right boxed](../../docs/img/10/step-26-map.png)

4. **The stairs' sound.** Open `scenes/dungeon.tscn` and add an
   **AudioStreamPlayer** named `StairsSound`: **Stream**
   `assets/audio/sfx_stairs.wav`, **Bus** SFX.

**Code:** `scripts/mini_map.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name MiniMap
extends Control
## The floor's map, in the HUD's top right corner: one 8 px cell a room on
## the floor's 5 x 5 grid. The rooms the hero has been in show grey, with the
## key, the chest or the stairs drawn on them; the room they are in is lit
## gold; and a room beyond an open door of one of those shows dim, not yet
## entered. The rest of the floor stays hidden. A run without a seed has no
## floor plan, so no map.

## The map's sheet, and the size of one cell on it and on screen.
const SHEET := preload("res://assets/ui/hud_map.png")
const CELL := 8
## Where each picture is on hud_map.png, in cells (hud_map.json lists them).
const REGIONS := {
	"unseen": Vector2i(0, 0), "seen": Vector2i(1, 0), "current": Vector2i(2, 0),
	"key": Vector2i(3, 0), "chest": Vector2i(4, 0), "stairs": Vector2i(0, 1),
	"boss": Vector2i(1, 1), "door_e": Vector2i(2, 1), "door_s": Vector2i(3, 1),
}

# The plan drawn, and the run and floor it belongs to.
var _plan: FloorPlan
var _plan_for := ""


func _ready() -> void:
	custom_minimum_size = Vector2(FloorPlan.SIZE * CELL, FloorPlan.SIZE * CELL)
	Game.room_changed.connect(queue_redraw)
	Game.room_changed.connect(_show_if_seeded)
	_show_if_seeded()


## The picture the room at `at` shows: "current", "seen", "key", "chest",
## "stairs", "boss" or "unseen"; "" for a cell with no room, or one the hero
## knows nothing of yet.
func cell(at: Vector2i) -> String:
	var plan := _floor_plan()
	if plan == null or not plan.kinds.has(at):
		return ""
	if at == Game.room():
		return "current"
	if not Game.is_seen(at):
		return "unseen" if _beside_seen(plan, at) else ""
	match plan.kinds[at]:
		FloorPlan.Kind.KEY:
			return "seen" if Game.is_looted(at) else "key"
		FloorPlan.Kind.CHEST:
			return "seen" if Game.is_looted(at) else "chest"
		FloorPlan.Kind.STAIRS:
			return "boss" if Game.floor_number() == Game.LAST_FLOOR else "stairs"
	return "seen"


func _draw() -> void:
	var plan := _floor_plan()
	if plan == null:
		return
	for at: Vector2i in plan.kinds:
		var picture := cell(at)
		if picture == "":
			continue
		_put(at, picture)
		# A doorway in the gap east or south of the room, when the room
		# beyond shows too.
		for side: Door.Side in [Door.Side.EAST, Door.Side.SOUTH]:
			if plan.doors[at] & (1 << side) != 0 and cell(at + FloorPlan.STEPS[side]) != "":
				_put(at, "door_e" if side == Door.Side.EAST else "door_s")


# The floor's plan, made again only when the run or the floor changes; null
# in a run without a seed.
func _floor_plan() -> FloorPlan:
	if Game.seed_text() == "":
		return null
	var key := "%d:%d" % [Game.run_seed(), Game.floor_number()]
	if key != _plan_for:
		_plan = Game.floor_plan(Game.floor_number())
		_plan_for = key
	return _plan


# True if an open door leads from `at` into a room the hero has been in.
func _beside_seen(plan: FloorPlan, at: Vector2i) -> bool:
	for side in 4:
		if plan.doors[at] & (1 << side) != 0 and Game.is_seen(at + FloorPlan.STEPS[side]):
			return true
	return false


func _put(at: Vector2i, picture: String) -> void:
	var from: Vector2i = REGIONS[picture] * CELL
	draw_texture_rect_region(SHEET, Rect2(at * CELL, Vector2(CELL, CELL)),
			Rect2(from, Vector2(CELL, CELL)))


func _show_if_seeded() -> void:
	visible = Game.seed_text() != ""
```

Replace `scripts/game.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the run's seed, the
## floor and the room the hero is in, the rooms seen, cleared and looted,
## the hero's hearts, coins and keys, where they stand, and how many drops
## the run has rolled. It also names the floors and makes the run's seeded
## generators and the plan of each floor. An autoload, reached as Game.

## The hearts, the coins or the keys went up or down. The HUD listens.
signal changed
## The hero moved to another room, or down to another floor. The map listens.
signal room_changed
## The run went down to the next floor. The floor's banner listens.
signal floor_changed

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## Full health in half hearts: three hearts of two halves each.
const MAX_HEARTS := 6
## The room a floor starts in, on the floor's 5 x 5 grid of rooms: the middle.
const START_ROOM := [2, 2]
## The longest seed the keyboard takes: letters, digits and spaces.
const SEED_LENGTH := 12
## The room templates: every scene in this folder is a room a floor can use.
const ROOMS_DIR := "res://scenes/rooms"
## Each floor's foes, floor 1 first.
const FOE_TABLES: Array[String] = ["res://data/foes/cellars.tres",
		"res://data/foes/flooded.tres", "res://data/foes/ember.tres"]
## The floors' names, and the set of blocks each is built from.
const FLOOR_NAMES: Array[String] = ["The Cellars", "The Flooded Halls", "The Ember Vault"]
const PALETTES: Array[String] = ["cellars", "flooded", "ember"]
## The deepest floor: its stairs room is the Warden's arena.
const LAST_FLOOR := 3


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: no seed yet ("seed_text" is the seed as typed), floor 1, the
	# middle room, no rooms seen, cleared or looted, the locked door locked,
	# full hearts, empty pockets, the hero where the room puts them ("spot"
	# empty), facing the camera, and no drops rolled yet.
	Saves.defaults = {"seed": 0, "seed_text": "", "floor": 1, "room": START_ROOM,
			"seen": [], "cleared": [], "looted": [], "unlocked": false,
			"hearts": MAX_HEARTS, "coins": 0, "keys": 0, "spot": [],
			"heading": [0.0, 1.0], "drops": 0}
	# A seed to try a floor with: run the dungeon on its own (F6) with
	# "-- --seed=MOSS" in Project Settings > Editor > Run > Main Run Args.
	# New Game starts a run afresh, so the title's way never sees it.
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--seed="):
			set_seed_text(arg.trim_prefix("--seed="))


## The run's seed: the same seed, the same floors.
func run_seed() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("seed", 0))


## The seed as the player typed it, for the pause menu: "" until one is set.
## A run without a seed (a test, or the dungeon run on its own) plays the
## dungeon scene's own room.
func seed_text() -> String:
	return String(Saves.state.get("seed_text", ""))


## Sets the run's seed from what the player typed. Nothing at all picks a
## number at random, from the global generator: the one roll that should be
## different every time.
func set_seed_text(typed: String) -> void:
	var text := typed.strip_edges()
	if text == "":
		text = str(randi() % 1000000)
	Saves.state["seed_text"] = text
	Saves.state["seed"] = seed_from_text(text)


## The floor the hero is on: 1 the Cellars, 2 the Flooded Halls, 3 the Ember
## Vault.
func floor_number() -> int:
	return int(Saves.state.get("floor", 1))


## A floor's name, for its banner.
func floor_name(on_floor: int) -> String:
	return FLOOR_NAMES[clampi(on_floor, 1, LAST_FLOOR) - 1]


## The set of blocks a floor's rooms are built from: "cellars", "flooded" or
## "ember", as in the blocks' file names.
func palette(on_floor: int) -> String:
	return PALETTES[clampi(on_floor, 1, LAST_FLOOR) - 1]


## Takes the run down to the next floor: its start room, with none of its
## rooms seen, cleared or looted, its locked door locked, and the hero where
## a run starts. Hearts, coins and keys come along.
func go_down() -> void:
	Saves.state["floor"] = floor_number() + 1
	Saves.state["room"] = START_ROOM.duplicate()
	for list: String in ["seen", "cleared", "looted", "spot"]:
		Saves.state[list] = []
	Saves.state["unlocked"] = false
	floor_changed.emit()
	room_changed.emit()


## The room the hero is in, on the floor's 5 x 5 grid of rooms.
func room() -> Vector2i:
	var at: Array = Saves.state.get("room", START_ROOM)
	return Vector2i(int(at[0]), int(at[1]))


## Moves the hero to another room of the floor.
func set_room(at: Vector2i) -> void:
	Saves.state["room"] = [at.x, at.y]
	room_changed.emit()


## True if the hero has been in that room of the floor: the map shows it.
func is_seen(at: Vector2i) -> bool:
	return _cell_text(at) in (Saves.state.get("seen", []) as Array)


## Marks a room of the floor seen.
func set_seen(at: Vector2i) -> void:
	var seen: Array = Saves.state.get("seen", [])
	if not _cell_text(at) in seen:
		seen.append(_cell_text(at))
	Saves.state["seen"] = seen


## True if the hero has cleared that room of the floor: its foes stay gone.
func is_cleared(at: Vector2i) -> bool:
	return _cell_text(at) in (Saves.state.get("cleared", []) as Array)


## Marks a room of the floor cleared.
func set_cleared(at: Vector2i) -> void:
	var cleared: Array = Saves.state.get("cleared", [])
	if not _cell_text(at) in cleared:
		cleared.append(_cell_text(at))
	Saves.state["cleared"] = cleared


## True if that room's prize is taken: the key picked up, or the chest
## opened.
func is_looted(at: Vector2i) -> bool:
	return _cell_text(at) in (Saves.state.get("looted", []) as Array)


## Marks a room's prize taken.
func set_looted(at: Vector2i) -> void:
	var looted: Array = Saves.state.get("looted", [])
	if not _cell_text(at) in looted:
		looted.append(_cell_text(at))
	Saves.state["looted"] = looted


## True once the floor's locked door has been opened with a key.
func is_unlocked() -> bool:
	return bool(Saves.state.get("unlocked", false))


func set_unlocked() -> void:
	Saves.state["unlocked"] = true


## The hero's health in half hearts, 0 to MAX_HEARTS.
func hearts() -> int:
	return int(Saves.state.get("hearts", MAX_HEARTS))


## Heals the hero, or hurts them with a negative amount, in half hearts. It
## never goes below none or above full.
func add_hearts(amount: int) -> void:
	Saves.state["hearts"] = clampi(hearts() + amount, 0, MAX_HEARTS)
	changed.emit()


func coins() -> int:
	return int(Saves.state.get("coins", 0))


## Adds coins, or takes some away with a negative amount, never below none.
func add_coins(amount: int) -> void:
	Saves.state["coins"] = maxi(coins() + amount, 0)
	changed.emit()


func keys() -> int:
	return int(Saves.state.get("keys", 0))


## Adds keys, or uses some with a negative amount, never below none.
func add_keys(amount: int) -> void:
	Saves.state["keys"] = maxi(keys() + amount, 0)
	changed.emit()


## True if the save says where the hero stands; false for a new run, which
## starts where the room puts them.
func has_spot() -> bool:
	return (Saves.state.get("spot", []) as Array).size() == 3


## Where the hero stands, in metres.
func spot() -> Vector3:
	var at: Array = Saves.state.get("spot", [0, 0, 0])
	return Vector3(float(at[0]), float(at[1]), float(at[2]))


## The way the hero faces along the ground.
func heading() -> Vector3:
	var way: Array = Saves.state.get("heading", [0.0, 1.0])
	return Vector3(float(way[0]), 0.0, float(way[1]))


## Records where the hero stands and the way they face, so a save puts them
## back there.
func set_spot(at: Vector3, way: Vector3) -> void:
	Saves.state["spot"] = [at.x, at.y, at.z]
	Saves.state["heading"] = [way.x, way.z]


## A generator for one use ("layout", "enemies", "drops") on one floor: the
## same seed, floor and use always give the same numbers, and drawing from
## one use never moves another's.
func rng_for(on_floor: int, use: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_from_text("%d:%d:%s" % [run_seed(), on_floor, use])
	return rng


## The rooms of a floor, made from the run's seed: the "layout" stream walks
## them out and the "templates" stream picks each one's scene.
func floor_plan(on_floor: int) -> FloorPlan:
	return FloorPlan.make(rng_for(on_floor, "layout"), rng_for(on_floor, "templates"),
			room_templates())


## Every scene in ROOMS_DIR, in the order of their names, so a seed picks
## the same template on every computer.
func room_templates() -> PackedStringArray:
	var paths := PackedStringArray()
	for file in ResourceLoader.list_directory(ROOMS_DIR):
		if file.ends_with(".tscn"):
			paths.append(ROOMS_DIR.path_join(file))
	paths.sort()
	return paths


## The foes a floor's fight rooms are filled from.
func foe_table(on_floor: int) -> FoeTable:
	return load(FOE_TABLES[clampi(on_floor, 1, FOE_TABLES.size()) - 1]) as FoeTable


## A generator for the next drop. The save counts the run's drops, so its
## nth drop draws the same numbers every time, and a loaded run goes on
## where it was.
func next_drop_rng() -> RandomNumberGenerator:
	var count := int(Saves.state.get("drops", 0))
	Saves.state["drops"] = count + 1
	return rng_for(floor_number(), "drops %d" % count)


## The number a seed's text stands for, as game 09's: digits alone are that
## number; anything else is hashed in capitals, so "Moss" and "MOSS" are the
## same seed.
func seed_from_text(text: String) -> int:
	if text.is_valid_int():
		return text.to_int()
	# FNV-1a, 32 bits: a hash of our own, the same in every version of Godot,
	# and below 2^32, a number the JSON save keeps exactly.
	var number := 2166136261
	for byte in text.to_upper().to_utf8_buffer():
		number = ((number ^ byte) * 16777619) & 0xFFFFFFFF
	return number


# A room's cell as text, "3,2": a save keeps text exactly, where JSON would
# turn the numbers of a Vector2i into 3.0 and 2.0.
func _cell_text(at: Vector2i) -> String:
	return "%d,%d" % [at.x, at.y]
```

Replace `scripts/room.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Room
extends Node3D
## A room of the dungeon. Every template is a scene inherited from
## room.tscn: 13 x 9 blocks, Blocks, with a Door in the middle of each
## side, wall torches and braziers, Spawns where foes may start, and the
## props and blocks the template adds. When it is ready it takes its
## floor's blocks, walls up the doors the floor didn't open, then bakes its
## own navigation mesh, so the mesh fits the room as it is. It tells when a
## hero walks out of a door.

## A hero walked out through the open door on `side`.
signal left(side: Door.Side)

## The room's middle, kept clear by every template: where the key and the
## chest stand.
const MIDDLE := Vector3(6.5, 0, 4.5)

## The doors the floor opens, one flag a side; the others are walled up
## when the room is ready.
@export_flags("North", "East", "South", "West") var open_doors := 15
## The floor's set of blocks: "cellars" (the ones the templates are painted
## with), "flooded" or "ember".
@export_enum("cellars", "flooded", "ember") var palette := "cellars"

# The block library in each set, made the first time a room needs it and
# shared by every room after.
static var _libraries: Dictionary[String, MeshLibrary] = {}

# The physics frame the room was built in.
var _built := 0

@onready var _blocks: GridMap = $Blocks
@onready var _navigation: NavigationRegion3D = $Navigation


func _ready() -> void:
	_built = Engine.get_physics_frames()
	_paint()
	for door in doors():
		if not is_open(door.side):
			_wall_up(door)
		else:
			door.crossed.connect(_on_door_crossed.bind(door.side))
	# Blocks makes its colliders at the end of the frame: bake after that.
	_bake.call_deferred()


# A hero walked out of the door on `side`. A hero coming in stands at a
# door's Entry from the frame the room is built, but on the next physics
# frame the Exit on the side they came out of, made where the old room's
# was, can still report them, though they stand across the room: a
# crossing that soon doesn't count.
func _on_door_crossed(side: Door.Side) -> void:
	if Engine.get_physics_frames() - _built < 2:
		return
	left.emit(side)


## True if the floor opened the door on `side`.
func is_open(side: Door.Side) -> bool:
	return open_doors & (1 << side) != 0


## The room's doors; once it is ready, only the open ones are left.
func doors() -> Array[Door]:
	var found: Array[Door] = []
	for child in get_children():
		if child is Door:
			found.append(child)
	return found


## The door on `side`, or null if there is none.
func door_on(side: Door.Side) -> Door:
	for door in doors():
		if door.side == side:
			return door
	return null


## Puts the block named `block` (as in the block library: "stairs", "wall")
## in a cell of the room's Blocks.
func put_block(cell: Vector3i, block: String) -> void:
	_blocks.set_cell_item(cell, _blocks.mesh_library.find_item_by_name(block))


## Where foes may start, in the room's space.
func spawn_points() -> Array[Vector3]:
	var points: Array[Vector3] = []
	for marker: Node3D in $Spawns.get_children():
		points.append(marker.position)
	return points


# Fills the door's gap with wall blocks, clears its niche outside, and takes
# the door away, with its bars and its light.
func _wall_up(door: Door) -> void:
	var wall := _blocks.mesh_library.find_item_by_name("wall")
	for cell in door.gap_cells():
		_blocks.set_cell_item(cell, wall)
	for cell in door.niche_cells():
		_blocks.set_cell_item(cell, GridMap.INVALID_CELL_ITEM)
	remove_child(door)
	door.free()


# Gives Blocks the library of the floor's set: a copy of the templates' own,
# each block's mesh copied with the set's material on it. The library in
# the scene stays as it is, so the editor and the other floors keep theirs.
func _paint() -> void:
	if palette == "cellars":
		return
	if not _libraries.has(palette):
		var library := _blocks.mesh_library.duplicate() as MeshLibrary
		for id in library.get_item_list():
			var mesh := library.get_item_mesh(id).duplicate() as PrimitiveMesh
			mesh.material = load("res://assets/art/block_%s_%s.tres" % [
					library.get_item_name(id), palette])
			library.set_item_mesh(id, mesh)
		_libraries[palette] = library
	_blocks.mesh_library = _libraries[palette]


# Bakes a navigation mesh from the room's own colliders, its blocks and its
# props, with the settings of the one in the scene; the region then uses
# it. Baked here, every template gets a mesh of its own with nothing to
# redo after painting, and it fits the doors as the floor set them.
func _bake() -> void:
	var mesh := _navigation.navigation_mesh.duplicate() as NavigationMesh
	var source := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(mesh, source, self)
	NavigationServer3D.bake_from_source_geometry_data(mesh, source)
	_navigation.navigation_mesh = mesh
```

Replace `scripts/hud.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The heads-up display, drawn over the 3D view: the hero's hearts at the top
## left, in halves, and under them the coins and keys they carry; the map in
## the top right; and a banner with the floor's name as a floor starts. A
## heart that loses a half gives a shake.

const ICONS := preload("res://assets/ui/hud_icons.png")
## Where the three hearts are on hud_icons.png (hud_icons.json lists them).
const FULL_REGION := Rect2(0, 0, 16, 16)
const HALF_REGION := Rect2(16, 0, 16, 16)
const EMPTY_REGION := Rect2(32, 0, 16, 16)
## How far a shaken heart goes each way, in pixels, and how long each move
## takes.
const SHAKE: Array[float] = [3.0, -3.0, 2.0, -2.0, 0.0]
const SHAKE_STEP := 0.04
## How long the floor's banner stays up, then how long it takes to fade.
const BANNER_TIME := 2.5
const BANNER_FADE := 0.5

# One picture of each heart, shared by all three, by how many halves it
# holds: none, one or two.
var _pictures: Array[AtlasTexture] = [_icon(EMPTY_REGION), _icon(HALF_REGION), _icon(FULL_REGION)]
# How many halves the hearts showed last time, to find the one that lost one.
var _shown := 0
# The banner's fade, stopped if the next floor comes first.
var _banner_tween: Tween

@onready var _hearts: HBoxContainer = $Corner/Hearts
@onready var _coins: Label = $Corner/Pockets/Coins
@onready var _keys: Label = $Corner/Pockets/Keys
@onready var _banner: NinePatchRect = $Banner
@onready var _banner_text: Label = $Banner/Text


func _ready() -> void:
	# A heart for every two halves, made here rather than drawn in the scene.
	for halves in range(0, Game.MAX_HEARTS, 2):
		var heart := TextureRect.new()
		heart.mouse_filter = Control.MOUSE_FILTER_IGNORE
		# The offset transform moves a control after its container has placed
		# it, so a shake never fights the row's layout.
		heart.offset_transform_enabled = true
		_hearts.add_child(heart)
	_shown = Game.hearts()
	Game.changed.connect(_show)
	_show()
	# A run with a seed is on a floor of the dungeon: name it. The banner shows
	# in the editor, to lay it out; a run without a seed hides it.
	Game.floor_changed.connect(_show_floor)
	if Game.seed_text() != "":
		_show_floor()
	else:
		_banner.hide()


# Called whenever the hearts, coins or keys change.
func _show() -> void:
	var halves := Game.hearts()
	for i in _hearts.get_child_count():
		var heart := _hearts.get_child(i) as TextureRect
		# Heart i holds halves 2i + 1 and 2i + 2: it is full, half or empty.
		var now := _fill(i, halves)
		heart.texture = _pictures[now]
		if now < _fill(i, _shown):
			_shake(heart)
	_shown = halves
	_coins.text = str(Game.coins())
	_keys.text = str(Game.keys())


# Shows the floor's number and name on the banner for a moment, then fades
# it away.
func _show_floor() -> void:
	_banner_text.text = "Floor %d: %s" % [Game.floor_number(), Game.floor_name(Game.floor_number())]
	_banner.modulate.a = 1.0
	_banner.show()
	if _banner_tween:
		_banner_tween.kill()
	_banner_tween = create_tween()
	_banner_tween.tween_interval(BANNER_TIME)
	_banner_tween.tween_property(_banner, ^"modulate:a", 0.0, BANNER_FADE)
	_banner_tween.tween_callback(_banner.hide)


# How many of its two halves heart i holds with this many halves in all.
static func _fill(i: int, halves: int) -> int:
	return clampi(halves - 2 * i, 0, 2)


func _shake(heart: Control) -> void:
	var tween := heart.create_tween()
	for x in SHAKE:
		tween.tween_property(heart, ^"offset_transform_position", Vector2(x, 0.0), SHAKE_STEP)


# A picture cut from the icon sheet: an AtlasTexture of its region.
static func _icon(region: Rect2) -> AtlasTexture:
	var icon := AtlasTexture.new()
	icon.atlas = ICONS
	icon.region = region
	return icon
```

Replace `scripts/dungeon.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The dungeon: the scene the game plays in. It draws its 3D at the menus'
## pixel size, so the blocks are pixel art like everything else. The hero
## starts where the save says, and a save records where they stand. A run
## with a seed builds the room the hero is in from the floor's plan, one
## room at a time, and the next when they walk out of a door; the stairs
## take them down to the next floor. A hero out of hearts ends the run.

## What the key room and the chest room hold.
const KEY_SCENE := preload("res://scenes/key.tscn")
const CHEST_SCENE := preload("res://scenes/chest.tscn")
## The stairs down, in the middle of the stairs room on every floor but the
## last.
const STAIRS_SCENE := preload("res://scenes/stairs.tscn")
## How many coins a chest holds, least and most.
const CHEST_COINS := Vector2i(8, 15)

# The floor's plan, in a run with a seed.
var _plan: FloorPlan
# Where a run starts, the hero's spot in the scene: a new floor starts there.
var _start_spot := Vector3.ZERO

@onready var _hero: Hero = $Hero
@onready var _camera: FollowCamera = $Camera
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _end_screen: EndScreen = $EndScreen
@onready var _lose_sound: AudioStreamPlayer = $LoseSound
@onready var _stairs_sound: AudioStreamPlayer = $StairsSound


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	_hero.fell.connect(_on_hero_fell)
	_start_spot = _hero.position
	if Game.seed_text() != "":
		_plan = Game.floor_plan(Game.floor_number())
		print("Floor %d of seed %s:\n%s" % [Game.floor_number(), Game.seed_text(), _plan])
		# The scene's own foes are for a run without a seed.
		for child in get_children():
			if child.is_in_group(&"foes"):
				child.free()
		_build_room()
		Events.foe_fell.connect(_on_foe_fell)
		# The pause menu shows the seed as it was typed, to share the run.
		_pause_menu.footer = "Seed: %s" % Game.seed_text()
	# A new run leaves the hero where the scene has them; Continue puts them
	# back where they were.
	if Game.has_spot():
		_hero.place(Game.spot(), Game.heading())
		# The camera looked at the scene's spot in its own _ready; look at the
		# hero's at once instead of gliding there.
		_camera.jump()
	print("Dungeon Dash ready: slot %d, floor %d, %d half hearts, %d coins, %d keys" % [
			Saves.slot, Game.floor_number(), Game.hearts(), Game.coins(), Game.keys()])
	get_window().size_changed.connect(_fit_pixels)
	_fit_pixels()


# A run with a seed: the room the hero is in comes from the floor's plan, its
# template with only the doors that lead to rooms, in place of the room
# before, in the floor's blocks. A fight room or the key room gets its foes
# until it is cleared; the key room holds the key, the chest room the chest
# and the stairs room the stairs; the door to the stairs is locked until a
# key opens it. The scene's own room is for a run without a seed.
func _build_room() -> Room:
	var at := Game.room()
	var room := (load(_plan.templates[at]) as PackedScene).instantiate() as Room
	room.open_doors = _plan.doors[at]
	room.palette = Game.palette(Game.floor_number())
	var old := $Room
	remove_child(old)
	old.free()
	room.name = "Room"
	add_child(room)
	move_child(room, 0)
	room.left.connect(_on_room_left)
	Game.set_seen(at)
	var kind := _plan.kinds[at]
	if (kind == FloorPlan.Kind.FIGHT or kind == FloorPlan.Kind.KEY) and not Game.is_cleared(at):
		_fill(room, at)
	if kind == FloorPlan.Kind.KEY and not Game.is_looted(at):
		var key := KEY_SCENE.instantiate() as Pickup
		key.position = Room.MIDDLE
		key.taken.connect(Game.set_looted.bind(at))
		room.add_child(key)
	elif kind == FloorPlan.Kind.CHEST:
		var chest := CHEST_SCENE.instantiate() as Chest
		chest.position = Room.MIDDLE
		var rng := Game.rng_for(Game.floor_number(), "chest")
		chest.coins = rng.randi_range(CHEST_COINS.x, CHEST_COINS.y)
		chest.opened.connect(Game.set_looted.bind(at))
		room.add_child(chest)
		if Game.is_looted(at):
			chest.show_open()
	elif kind == FloorPlan.Kind.STAIRS and Game.floor_number() < Game.LAST_FLOOR:
		_add_stairs(room)
	if at == _plan.lock_room and not Game.is_unlocked():
		var door := room.door_on(_plan.lock_side)
		door.lock()
		door.unlocked.connect(Game.set_unlocked)
	return room


# The stairs down: the stairs block in the floor under the room's middle,
# and the area over it that takes a hero down.
func _add_stairs(room: Room) -> void:
	room.put_block(Vector3i(floori(Room.MIDDLE.x), -1, floori(Room.MIDDLE.z)), "stairs")
	var stairs := STAIRS_SCENE.instantiate() as Area3D
	stairs.position = Room.MIDDLE
	stairs.body_entered.connect(_on_stairs_entered)
	room.add_child(stairs)


# Puts foes from the floor's table on the room's spawn points. The room has
# a generator of its own, so it holds the same foes whichever way the hero
# comes in.
func _fill(room: Room, at: Vector2i) -> void:
	var rng := Game.rng_for(Game.floor_number(), "enemies %d,%d" % [at.x, at.y])
	var spots := room.spawn_points()
	var foes := Game.foe_table(Game.floor_number()).roll(rng)
	for i in mini(foes.size(), spots.size()):
		var foe := foes[i].instantiate() as Node3D
		foe.position = spots[i]
		room.add_child(foe)


# The hero walked out of the door on `side`. The physics step that noticed
# is still running: change rooms once it is done.
func _on_room_left(side: Door.Side) -> void:
	_change_room.call_deferred(side)


# The room beyond the door on `side` takes this one's place. The hero stands
# just inside its door back, facing into the room, and the camera cuts to
# them.
func _change_room(side: Door.Side) -> void:
	Game.set_room(Game.room() + FloorPlan.STEPS[side])
	var room := _build_room()
	var door := room.door_on(((side + 2) % 4) as Door.Side)
	_hero.place(door.entry(), door.basis.z)
	_camera.jump()


# A hero stepped onto the stairs. As with a door, go down once the physics
# step that noticed is done.
func _on_stairs_entered(_body: Node3D) -> void:
	_go_down.call_deferred()


# Down to the next floor: its plan, its start room, and the hero where a run
# starts, with the camera cut to them.
func _go_down() -> void:
	_stairs_sound.play()
	Game.go_down()
	_plan = Game.floor_plan(Game.floor_number())
	print("Floor %d of seed %s:\n%s" % [Game.floor_number(), Game.seed_text(), _plan])
	_build_room()
	_hero.place(_start_spot, Vector3.BACK)
	_camera.jump()


# A foe fell. If no other foe is left, the room is cleared, and stays so.
func _on_foe_fell(foe: Node3D) -> void:
	for other in get_tree().get_nodes_in_group(&"foes"):
		if other != foe and not other.is_queued_for_deletion():
			return
	Game.set_cleared(Game.room())


# The window shows the 320x180 menus scaled up a whole number of times: 4 in
# a 1280x720 window, 6 at 1920x1080. Drawing the 3D at one over that keeps
# one 3D pixel the size of one menu pixel at any window size.
func _fit_pixels() -> void:
	var factor := get_window().get_stretch_transform().x.x
	get_viewport().scaling_3d_scale = 1.0 / factor


# Just before a save: where the hero stands is where Continue will put them.
func _on_saving() -> void:
	Game.set_spot(_hero.position, _hero.heading())


# The hero is out of hearts: the run is lost. The end screen pauses the game,
# and the music with it; the sound plays on through the pause.
func _on_hero_fell() -> void:
	_lose_sound.play()
	_end_screen.open("Fallen", "The dungeon keeps you this time.")
```

**Why it works:** the art has every block in three sets, named
`block_<block>_<set>`. A room on a lower floor makes a copy of its
library with each block's mesh copied and given its set's material. A
library loaded from a file is shared by every room that uses it, so
changing it in place would change the Cellars too. The copies are kept in
a `static var`, so only the first room of a floor makes one: 25 ms in a
test run, under 1 ms for the rooms after. Going down is `Game.go_down()`,
which moves the save to the next floor's start room and empties the lists
of rooms seen, cleared and looted, since they name rooms by their cell
alone. Then the dungeon builds the room from the new plan, as it does at
a door. The banner and the map listen to Game's `floor_changed` and
`room_changed`. The map draws only from the plan and the save, so a
Continue shows it just as it was.

**Checkpoint:** press **F5**, choose **New Game**, a slot, **Done**, and
the seed `MOSS`.

1. A banner says "Floor 1: The Cellars" for three seconds, then fades.
   The map in the top right corner shows the start room lit gold, and
   dim rooms through its west and east doors.
2. Play on as in step 25. The map fills in behind you: grey rooms where
   you have been, and the key and the chest drawn on their rooms until
   you take them.
3. Through the unlocked door, the stairs room has the stairs down under a
   sign.

   ![Seed MOSS's stairs room on floor 1: the hero beside the stairs block and its sign, and the map in the corner showing the way from the start room to the stairs room, lit](../../docs/img/10/step-26-game.png)

4. Step onto the stairs. A sound plays, and you stand in floor 2's start
   room, in blue-grey blocks, with the banner "Floor 2: The Flooded
   Halls" and a map of one room.

   ![Floor 2's start room in the Flooded Halls' blue-grey blocks, the banner "Floor 2: The Flooded Halls" across the top, and the map showing one lit room and one dim room below it](../../docs/img/10/step-26-game-floor2.png)

**If it goes wrong:** *after floor 2, the Cellars of a new run are
blue-grey too:* `_paint()` changed `_blocks.mesh_library` itself rather
than a copy. Every room that loads `block_library.tres` shares that one
library, so the next run's Cellars get the last floor's materials. Make
the copy with `duplicate()`, and copy each mesh before you change its
material. In a test run that painted the library in place,
`block_library.tres` came back with a flooded wall.

**Solution:** [solutions/step-26/](solutions/step-26/)

### Step 27: The Warden

**Goal:** fight the Warden in the last floor's stairs room: a stone
guardian with a slam, a sweep and a summon, a stagger that leaves it open
to hits, a bar of its health, and music of its own.

**Nodes and settings:**

1. **Scripts.** Replace `scripts/events.gd` with the first block of code
   below. Make `res://scripts/shockwave.gd`, inheriting `Hitbox`, and
   `res://scripts/warden.gd`, inheriting `Foe`, with the next two.
   Make `res://scripts/warden_state.gd`, inheriting `State`, and a folder
   `res://scripts/warden_states/` holding seven scripts, each inheriting
   `WardenState`: `idle.gd`, `walk.gd`, `slam.gd`, `stagger.gd`,
   `sweep.gd`, `summon.gd` and `fall.gd`. Replace `hud.gd` and
   `dungeon.gd` with the last two blocks.
2. **The shockwave.** Make a new scene with an **Area3D** root named
   `Shockwave` and save it as `res://scenes/shockwave.tscn`. Drag
   `scripts/shockwave.gd` onto it and set **Hitbox > Damage** to 2. Untick
   **Monitorable**; under **Collision**, untick every **Layer** and tick
   only **Mask** 3, the heroes' hurtboxes. Add:

   | Node | Type | Properties |
   | --- | --- | --- |
   | `Shape` | CollisionShape3D | **Shape:** New BoxShape3D, **Size** (1.2, 0.8, 0.6); **Position** (0, 0.4, 0): wide across the way it runs, thin along it |
   | `Picture` | AnimatedSprite3D | **Sprite Frames** `assets/art/fx_shockwave.tres`, **Animation** `shockwave`; **Offset** (0, 16); **Pixel Size** 0.0625; **Flags > Billboard** Y-Billboard, **Shaded** on, **Alpha Cut** Opaque Pre-Pass, **Texture Filter** Nearest; **Cast Shadow** Off; **Speed Scale** 0.48; **Scale** (1, 1.155, 1) |

   The six frames last 0.38 s; at **Speed Scale** 0.48 they last the
   wave's 0.8 s.
3. **The Warden.** Make a new scene with a **CharacterBody3D** root named
   `Warden`, saved as `res://scenes/warden.tscn`. Drag
   `scripts/warden.gd` onto it and set **Foe > Health** to 24. Set
   **Collision > Layer** to 5 only and **Mask** to 1 only, and put it in
   the group `foes`. Add these children:

   | Node | Type | Properties |
   | --- | --- | --- |
   | `Shape` | CollisionShape3D | **Shape:** New CylinderShape3D, **Height** 3, **Radius** 0.9; **Position** (0, 1.5, 0) |
   | `Shadow` | Sprite3D | as the hero's `Shadow`, but **Region > Rect** (128, 48, 64, 48), the large shadow, and **Scale** (2, 2, 2) |
   | `Picture` | AnimatedSprite3D | **Sprite Frames** `assets/art/boss_warden.tres`, **Animation** `idle_down`; **Offset** (0, 58); **Pixel Size** 0.0625; **Flags > Billboard** Y-Billboard, **Shaded** on, **Alpha Cut** Opaque Pre-Pass, **Texture Filter** Nearest; **Cast Shadow** Off; **Scale** (1, 1.155, 1) |
   | `Hurtbox` | Area3D | drag `scripts/hurtbox.gd` onto it; **Collision > Layer** 4 only, **Mask** none |
   | `Sweep` | Area3D | drag `scripts/hitbox.gd` onto it; **Hitbox > Damage** 2; **Collision > Layer** none, **Mask** 3 only |
   | `Voice` | AudioStreamPlayer | **Bus** `SFX` |
   | `Machine` | Node | drag `scripts/state_machine.gd` onto it |

   Give `Hurtbox` a **CollisionShape3D** child: New CylinderShape3D,
   **Height** 3.5, **Radius** 1.1, at **Position** (0, 1.75, 0), a little
   larger than the body so a sword reaches it. Give `Sweep` a
   **CollisionShape3D** child: New BoxShape3D, **Size** (4, 2, 2.2), at
   **Position** (0, 1, 1.4), a wide arc in front; the code turns it
   towards the hero. Give `Machine` seven **Node** children:

   | Node | Script | Goes To | Time Limit | Fallback |
   | --- | --- | --- | --- | --- |
   | `Idle` | `warden_states/idle.gd` | Walk | | |
   | `Walk` | `warden_states/walk.gd` | Slam, Sweep, Summon | | |
   | `Slam` | `warden_states/slam.gd` | Stagger | 1.5 | Stagger |
   | `Stagger` | `warden_states/stagger.gd` | Walk | 2.3 | Walk |
   | `Sweep` | `warden_states/sweep.gd` | Walk | 1.2 | Walk |
   | `Summon` | `warden_states/summon.gd` | Walk | 1.4 | Walk |
   | `Fall` | `warden_states/fall.gd` | | | |

   Select `Machine`: **Initial State** `Idle`, and **From Anywhere** one
   element, `Fall`. There is no `Hurt`: nothing stops the Warden but its
   last hit.

   ![warden.tscn with Machine selected: the Warden standing in the viewport, Hurtbox, Sweep and the seven states boxed in the Scene dock, and From Anywhere boxed in the Inspector](../../docs/img/10/step-27.png)
4. **The boss bar.** Open `scenes/hud.tscn` and add a **VBoxContainer**
   named `BossBar` to `Hud`: **Visible** off, **Theme**
   `assets/ui/ui_kit.tres`, **Mouse > Filter** Ignore, **Theme Overrides
   > Constants > Separation** 1. Set **Layout > Anchors Preset** to
   Center Bottom, then **Size** (160, 22) and **Position** (80, 152).
   Give it two children:
   - a **Label** named `Name`: **Text** `The Warden`, **Horizontal
     Alignment** Center;
   - a **TextureProgressBar** named `Meter`: **Max Value** 24, **Value**
     24; **Custom Minimum Size** (0, 8); **Mouse > Filter** Ignore;
     **Nine Patch Stretch** on, **Stretch Margin** 3, 2, 3, 2 (left, top,
     right, bottom). Under **Textures**, give **Under** a New
     AtlasTexture with **Atlas** `assets/ui/hud_bar.png` and **Region**
     (0, 0, 16, 8), and **Progress** another with **Region** (16, 0, 16,
     8).

   ![hud.tscn with Meter selected: BossBar and Meter boxed in the Scene dock, and Nine Patch Stretch on and the Under texture boxed in the Inspector](../../docs/img/10/step-27-bar.png)

**Code:** `scripts/events.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## The event bus: news that crosses scenes, as game 07's. Any node may emit
## these signals and any node may connect to them, and neither side knows
## the other is there. It holds no state and no code: only the signals. An
## autoload, reached as Events.
##
## The bus emits none of its signals itself, others do. Each one's
## @warning_ignore tells the editor that is meant: without it, the editor
## warns that the signal is "declared but never explicitly used in the
## class".

## A foe noticed a hero for the first time.
@warning_ignore("unused_signal")
signal foe_woke(foe: Node3D)
## A foe fell to its last hit. It is gone at the end of the frame.
@warning_ignore("unused_signal")
signal foe_fell(foe: Node3D)
## A boss woke, with its name and its health out of its most.
@warning_ignore("unused_signal")
signal boss_woke(boss_name: String, health: int, most: int)
## A boss was hurt: its health now, out of its most.
@warning_ignore("unused_signal")
signal boss_hurt(health: int, most: int)
```

`scripts/shockwave.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Shockwave
extends Hitbox
## A shockwave from the Warden's slam. It runs along the floor, away from
## the Warden, and hurts each hero it reaches, once, as their hurtbox enters
## it; a hero dodging is not hurt. Then it dies away.

## How fast it runs, in metres a second, and for how long, in seconds: it
## reaches 4 m.
const SPEED := 5.0
const LIFE := 0.8

## The way it runs along the ground, one metre long.
var direction := Vector3.BACK

var _age := 0.0


func _ready() -> void:
	# Its box lies across the way it runs.
	rotation.y = atan2(direction.x, direction.z)
	area_entered.connect(_on_area_entered)
	($Picture as AnimatedSprite3D).play(&"shockwave")


func _physics_process(delta: float) -> void:
	position += direction * SPEED * delta
	_age += delta
	if _age >= LIFE:
		queue_free()


func _on_area_entered(area: Area3D) -> void:
	var hurtbox := area as Hurtbox
	if hurtbox != null:
		hurtbox.take_hit(damage, global_position)
```

`scripts/warden.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Warden
extends Foe
## The Warden, the stone guardian of the Ember Vault's arena, and the run's
## last foe. Its Machine walks it at the nearest hero and picks an attack by
## its phase: the slam alone at first, then the sweep too, and the summon
## as well in its last third. After each slam it staggers, and hits then do
## double. It tells the bus when it wakes and each time it is hurt, for the
## boss bar and the music. What every foe does is in Foe.

const FLASH_SHADER := preload("res://shaders/sprite_flash.gdshader")
const SHOCKWAVE := preload("res://scenes/shockwave.tscn")
const BLOB := preload("res://scenes/blob.tscn")
## Its name on the boss bar.
const NAME := "The Warden"
## Full health: the hits it takes to fall.
const MOST_HEALTH := 24
## Phase 2 starts at this much health left, and phase 3 at this.
const PHASE_2 := 16
const PHASE_3 := 8
## The attacks each phase takes turns with, by the names of their states,
## phase 1 first.
const ATTACKS: Array[Array] = [[&"Slam"], [&"Slam", &"Sweep"], [&"Slam", &"Sweep", &"Summon"]]
## The shockwaves' ways, in degrees either side of the way to the hero.
const WAVE_ANGLES: Array[float] = [-30.0, 0.0, 30.0]

## How fast it walks, in metres a second.
@export var walk_speed := 1.2
## How near a hero must come to wake it, and how near it walks before it
## attacks, in metres.
@export var sight := 5.0
@export var reach := 3.0

## True while it staggers: hits then do double.
var staggered := false

# How many attacks it has made, to take turns.
var _turn := 0
# The way it faces: "down" towards the camera, "up" away.
var _facing := "down"

@onready var _picture: AnimatedSprite3D = $Picture
@onready var _material := ShaderMaterial.new()
@onready var _sweep: Hitbox = $Sweep


func _ready() -> void:
	super()
	# The flash shader, as on the blob: a material of its own, which
	# _process() hands the frame's sheet.
	_material.shader = FLASH_SHADER
	_picture.material_override = _material


func _process(_delta: float) -> void:
	_material.set_shader_parameter(&"sprite_texture",
			_picture.sprite_frames.get_frame_texture(_picture.animation, _picture.frame))


## Its phase, 1 to 3, by how much health it has left.
func phase() -> int:
	if health > PHASE_2:
		return 1
	if health > PHASE_3:
		return 2
	return 3


## The next attack, by the name of its state: the phase's attacks in turn.
func next_attack() -> StringName:
	var attacks: Array = ATTACKS[phase() - 1]
	var attack: StringName = attacks[_turn % attacks.size()]
	_turn += 1
	return attack


## Turns towards the camera or away, as the sheet has it; the Sweep turns
## to the way itself.
func face(way: Vector3) -> void:
	if absf(way.z) > 0.01:
		_facing = "up" if way.z < 0.0 else "down"
	_sweep.rotation.y = atan2(way.x, way.z)


func flash(amount: float) -> void:
	_material.set_shader_parameter(&"flash", amount)


## Shows an action the way it faces, from its first frame, and returns how
## long it takes, in seconds.
func show_action(action: String) -> float:
	var animation := StringName("%s_%s" % [action, _facing])
	_picture.play(animation)
	_picture.set_frame_and_progress(0, 0.0)
	var frames := _picture.sprite_frames
	var total := 0.0
	for i in frames.get_frame_count(animation):
		total += frames.get_frame_duration(animation, i)
	return total / frames.get_animation_speed(animation)


## Keeps an action going the way it faces now; a turn changes the picture
## without starting the action again.
func keep_action(action: String) -> void:
	_picture.play(StringName("%s_%s" % [action, _facing]))


## Sends shockwaves along the floor from where its fists land, towards
## `way` and either side of it.
func slam(way: Vector3) -> void:
	for angle in WAVE_ANGLES:
		var wave := SHOCKWAVE.instantiate() as Shockwave
		wave.direction = way.rotated(Vector3.UP, deg_to_rad(angle))
		wave.position = position + way
		add_sibling(wave)


## Strikes every hero in the Sweep's arc now, and says how many it hit.
func sweep() -> int:
	return _sweep.strike()


## Calls two blobs to its aid, one on each side.
func summon() -> void:
	for side: float in [-1.0, 1.0]:
		var blob := BLOB.instantiate() as Node3D
		blob.position = position + Vector3(side * 2.0, 0.0, 1.0)
		add_sibling(blob)


# A hit takes 1 health, 2 while it staggers. No hit throws it back or stops
# what it is doing: it has no Hurt state. Its last hit sends it to Fall.
func _on_hit(damage: int, _from: Vector3) -> void:
	if health <= 0:
		return
	health = maxi(health - damage * (2 if staggered else 1), 0)
	create_tween().tween_method(flash, 1.0, 0.0, FLASH_TIME)
	Events.boss_hurt.emit(health, MOST_HEALTH)
	if health == 0:
		_machine.transition_to(&"Fall")
```

`scripts/warden_state.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name WardenState
extends State
## A state of the Warden. It reaches the Warden, the root of its scene, as
## `warden`.

@onready var warden := owner as Warden
```

`scripts/warden_states/idle.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends WardenState
## Still in the arena until a hero comes within sight, once it has had a
## moment to stir: a hero coming in has time to step clear of the door.
## Waking, it roars and tells the bus.

const ROAR := preload("res://assets/audio/sfx_roar.wav")
## How long it stirs before it can notice a hero, in seconds.
const STIR := 1.0


func enter(_previous: StringName) -> void:
	warden.stop()
	warden.show_action("idle")


func physics_update(_delta: float) -> void:
	if machine.time_in_state < STIR:
		return
	var hero := warden.nearest_hero()
	if hero != null and warden.distance_to(hero) < warden.sight:
		machine.transition_to(&"Walk")


func exit() -> void:
	warden.play_sound(ROAR)
	Events.boss_woke.emit(Warden.NAME, warden.health, Warden.MOST_HEALTH)
```

`scripts/warden_states/walk.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends WardenState
## Heavy steps towards the nearest hero. Near enough, after a step or two,
## it makes the phase's next attack; one that keeps away is attacked anyway,
## from where it stands.

## The least time it walks between attacks, in seconds: a moment for the
## heroes to strike back.
const REST := 0.8
## The longest it walks before it attacks.
const LONGEST := 3.0


func enter(_previous: StringName) -> void:
	warden.show_action("walk")


func exit() -> void:
	warden.stop()


func physics_update(_delta: float) -> void:
	var hero := warden.nearest_hero()
	if hero == null:
		warden.stop()
		return
	warden.walk(warden.way_to(hero), warden.walk_speed)
	warden.keep_action("walk")
	var near := warden.distance_to(hero) < warden.reach
	if machine.time_in_state > REST and (near or machine.time_in_state > LONGEST):
		machine.transition_to(warden.next_attack())
```

`scripts/warden_states/slam.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends WardenState
## Fists raised, then brought down: shockwaves run along the floor towards
## the hero and either side, the room shakes, and the Warden staggers.

const SOUND := preload("res://assets/audio/sfx_slam.wav")
## When the fists land, after the raise frames, in seconds.
const LAND_AT := 0.55
## How hard the camera shakes, in texels.
const SHAKE := 3.0

var _way := Vector3.BACK
var _length := 0.0
var _landed := false


func enter(_previous: StringName) -> void:
	warden.stop()
	# The waves go where the hero stands now: they can step out of the way.
	var hero := warden.nearest_hero()
	_way = warden.way_to(hero) if hero != null else Vector3.BACK
	warden.face(_way)
	_length = warden.show_action("slam")
	_landed = false


func physics_update(_delta: float) -> void:
	if not _landed and machine.time_in_state >= LAND_AT:
		_landed = true
		warden.slam(_way)
		warden.play_sound(SOUND)
		Feel.shake(SHAKE)
	if machine.time_in_state >= _length:
		machine.transition_to(&"Stagger")
```

`scripts/warden_states/stagger.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends WardenState
## Spent by its slam: it sinks down and holds there, open to hits, which do
## double. Then it gets up and walks on.

## How long it stays down, in seconds.
const TIME := 2.0

var _sink := 0.0
var _held := false


func enter(_previous: StringName) -> void:
	warden.stop()
	warden.staggered = true
	_sink = warden.show_action("stagger")
	_held = false


func exit() -> void:
	warden.staggered = false


func physics_update(_delta: float) -> void:
	if not _held and machine.time_in_state >= _sink:
		_held = true
		warden.show_action("stagger_hold")
	if machine.time_in_state >= TIME:
		machine.transition_to(&"Walk")
```

`scripts/warden_states/sweep.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends WardenState
## A wide swing of its arm towards the hero: as the arm passes, it strikes
## every hero in the Sweep's arc, once. A dodge roll goes through it.

const SOUND := preload("res://assets/audio/sfx_swing_3.wav")
## When the arm passes, after the wind-up and the first swing frame, in
## seconds.
const STRIKE_AT := 0.26

var _length := 0.0
var _struck := false


func enter(_previous: StringName) -> void:
	warden.stop()
	var hero := warden.nearest_hero()
	if hero != null:
		warden.face(warden.way_to(hero))
	_length = warden.show_action("sweep")
	_struck = false
	warden.play_sound(SOUND)


func physics_update(_delta: float) -> void:
	if not _struck and machine.time_in_state >= STRIKE_AT:
		_struck = true
		warden.sweep()
	if machine.time_in_state >= _length:
		machine.transition_to(&"Walk")
```

`scripts/warden_states/summon.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends WardenState
## Arms raised and its core flaring: two blobs come to its aid.

const ROAR := preload("res://assets/audio/sfx_roar.wav")
## When the blobs come, as the core flares, in seconds.
const CALL_AT := 0.54

var _length := 0.0
var _called := false


func enter(_previous: StringName) -> void:
	warden.stop()
	_length = warden.show_action("summon")
	_called = false
	warden.play_sound(ROAR)


func physics_update(_delta: float) -> void:
	if not _called and machine.time_in_state >= CALL_AT:
		_called = true
		warden.summon()
	if machine.time_in_state >= _length:
		machine.transition_to(&"Walk")
```

`scripts/warden_states/fall.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends WardenState
## Its last hit: it crumbles into a heap of stone, tells the bus it fell, and
## is gone.

const SOUND := preload("res://assets/audio/sfx_slam.wav")

var _length := 0.0
var _gone := false


func enter(_previous: StringName) -> void:
	warden.stop()
	warden.staggered = false
	_length = warden.show_action("fall")
	_gone = false
	warden.play_sound(SOUND)


func physics_update(_delta: float) -> void:
	if _gone or machine.time_in_state < _length:
		return
	_gone = true
	warden.fell.emit()
	warden.queue_free()
```

Replace `scripts/hud.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The heads-up display, drawn over the 3D view: the hero's hearts at the top
## left, in halves, and under them the coins and keys they carry; the map in
## the top right; a banner with the floor's name as a floor starts; and a
## boss's bar along the bottom while it is awake. A heart that loses a half
## gives a shake.

const ICONS := preload("res://assets/ui/hud_icons.png")
## Where the three hearts are on hud_icons.png (hud_icons.json lists them).
const FULL_REGION := Rect2(0, 0, 16, 16)
const HALF_REGION := Rect2(16, 0, 16, 16)
const EMPTY_REGION := Rect2(32, 0, 16, 16)
## How far a shaken heart goes each way, in pixels, and how long each move
## takes.
const SHAKE: Array[float] = [3.0, -3.0, 2.0, -2.0, 0.0]
const SHAKE_STEP := 0.04
## How long the floor's banner stays up, then how long it takes to fade.
const BANNER_TIME := 2.5
const BANNER_FADE := 0.5

# One picture of each heart, shared by all three, by how many halves it
# holds: none, one or two.
var _pictures: Array[AtlasTexture] = [_icon(EMPTY_REGION), _icon(HALF_REGION), _icon(FULL_REGION)]
# How many halves the hearts showed last time, to find the one that lost one.
var _shown := 0
# The banner's fade, stopped if the next floor comes first.
var _banner_tween: Tween

@onready var _hearts: HBoxContainer = $Corner/Hearts
@onready var _coins: Label = $Corner/Pockets/Coins
@onready var _keys: Label = $Corner/Pockets/Keys
@onready var _banner: NinePatchRect = $Banner
@onready var _banner_text: Label = $Banner/Text
@onready var _boss_bar: Control = $BossBar
@onready var _boss_name: Label = $BossBar/Name
@onready var _boss_meter: Range = $BossBar/Meter


func _ready() -> void:
	# A heart for every two halves, made here rather than drawn in the scene.
	for halves in range(0, Game.MAX_HEARTS, 2):
		var heart := TextureRect.new()
		heart.mouse_filter = Control.MOUSE_FILTER_IGNORE
		# The offset transform moves a control after its container has placed
		# it, so a shake never fights the row's layout.
		heart.offset_transform_enabled = true
		_hearts.add_child(heart)
	_shown = Game.hearts()
	Game.changed.connect(_show)
	_show()
	# A run with a seed is on a floor of the dungeon: name it. The banner shows
	# in the editor, to lay it out; a run without a seed hides it.
	Game.floor_changed.connect(_show_floor)
	if Game.seed_text() != "":
		_show_floor()
	else:
		_banner.hide()
	# A boss's bar, from the bus: no node path to the boss.
	Events.boss_woke.connect(_on_boss_woke)
	Events.boss_hurt.connect(_on_boss_hurt)


# Called whenever the hearts, coins or keys change.
func _show() -> void:
	var halves := Game.hearts()
	for i in _hearts.get_child_count():
		var heart := _hearts.get_child(i) as TextureRect
		# Heart i holds halves 2i + 1 and 2i + 2: it is full, half or empty.
		var now := _fill(i, halves)
		heart.texture = _pictures[now]
		if now < _fill(i, _shown):
			_shake(heart)
	_shown = halves
	_coins.text = str(Game.coins())
	_keys.text = str(Game.keys())


# Shows the floor's number and name on the banner for a moment, then fades
# it away.
func _show_floor() -> void:
	_banner_text.text = "Floor %d: %s" % [Game.floor_number(), Game.floor_name(Game.floor_number())]
	_banner.modulate.a = 1.0
	_banner.show()
	if _banner_tween:
		_banner_tween.kill()
	_banner_tween = create_tween()
	_banner_tween.tween_interval(BANNER_TIME)
	_banner_tween.tween_property(_banner, ^"modulate:a", 0.0, BANNER_FADE)
	_banner_tween.tween_callback(_banner.hide)


# A boss woke: its bar shows its name and health.
func _on_boss_woke(boss_name: String, health: int, most: int) -> void:
	_boss_name.text = boss_name
	_on_boss_hurt(health, most)
	_boss_bar.show()


# The bar follows the boss's health, and goes when it is gone.
func _on_boss_hurt(health: int, most: int) -> void:
	_boss_meter.max_value = most
	_boss_meter.value = health
	if health == 0:
		_boss_bar.hide()


# How many of its two halves heart i holds with this many halves in all.
static func _fill(i: int, halves: int) -> int:
	return clampi(halves - 2 * i, 0, 2)


func _shake(heart: Control) -> void:
	var tween := heart.create_tween()
	for x in SHAKE:
		tween.tween_property(heart, ^"offset_transform_position", Vector2(x, 0.0), SHAKE_STEP)


# A picture cut from the icon sheet: an AtlasTexture of its region.
static func _icon(region: Rect2) -> AtlasTexture:
	var icon := AtlasTexture.new()
	icon.atlas = ICONS
	icon.region = region
	return icon
```

Replace `scripts/dungeon.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The dungeon: the scene the game plays in. It draws its 3D at the menus'
## pixel size, so the blocks are pixel art like everything else. The hero
## starts where the save says, and a save records where they stand. A run
## with a seed builds the room the hero is in from the floor's plan, one
## room at a time, and the next when they walk out of a door; the stairs
## take them down to the next floor, and on the last the Warden waits in its
## arena, with music of its own. A hero out of hearts ends the run.

## What the key room and the chest room hold.
const KEY_SCENE := preload("res://scenes/key.tscn")
const CHEST_SCENE := preload("res://scenes/chest.tscn")
## The stairs down, in the middle of the stairs room on every floor but the
## last.
const STAIRS_SCENE := preload("res://scenes/stairs.tscn")
## The last floor's stairs room is the Warden's arena: the plain base room,
## with nothing in the Warden's way.
const ARENA := "res://scenes/room.tscn"
const WARDEN_SCENE := preload("res://scenes/warden.tscn")
const BOSS_MUSIC := preload("res://assets/audio/music_boss.wav")
## How many coins a chest holds, least and most.
const CHEST_COINS := Vector2i(8, 15)

# The floor's plan, in a run with a seed.
var _plan: FloorPlan
# Where a run starts, the hero's spot in the scene: a new floor starts there.
var _start_spot := Vector3.ZERO
# The floor's own music, to come back to after the Warden.
var _floor_music: AudioStream

@onready var _hero: Hero = $Hero
@onready var _camera: FollowCamera = $Camera
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _end_screen: EndScreen = $EndScreen
@onready var _lose_sound: AudioStreamPlayer = $LoseSound
@onready var _stairs_sound: AudioStreamPlayer = $StairsSound
@onready var _music: AudioStreamPlayer = $Music


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	_hero.fell.connect(_on_hero_fell)
	_start_spot = _hero.position
	_floor_music = _music.stream
	Events.boss_woke.connect(_on_boss_woke)
	if Game.seed_text() != "":
		_plan = Game.floor_plan(Game.floor_number())
		print("Floor %d of seed %s:\n%s" % [Game.floor_number(), Game.seed_text(), _plan])
		# The scene's own foes are for a run without a seed.
		for child in get_children():
			if child.is_in_group(&"foes"):
				child.free()
		_build_room()
		Events.foe_fell.connect(_on_foe_fell)
		# The pause menu shows the seed as it was typed, to share the run.
		_pause_menu.footer = "Seed: %s" % Game.seed_text()
	# A new run leaves the hero where the scene has them; Continue puts them
	# back where they were.
	if Game.has_spot():
		_hero.place(Game.spot(), Game.heading())
		# The camera looked at the scene's spot in its own _ready; look at the
		# hero's at once instead of gliding there.
		_camera.jump()
	print("Dungeon Dash ready: slot %d, floor %d, %d half hearts, %d coins, %d keys" % [
			Saves.slot, Game.floor_number(), Game.hearts(), Game.coins(), Game.keys()])
	get_window().size_changed.connect(_fit_pixels)
	_fit_pixels()


# A run with a seed: the room the hero is in comes from the floor's plan, its
# template with only the doors that lead to rooms, in place of the room
# before, in the floor's blocks. A fight room or the key room gets its foes
# until it is cleared; the key room holds the key, the chest room the chest
# and the stairs room the stairs, or on the last floor the Warden; the door
# to the stairs is locked until a key opens it. The scene's own room is for
# a run without a seed.
func _build_room() -> Room:
	var at := Game.room()
	var path := ARENA if _is_arena(at) else _plan.templates[at]
	var room := (load(path) as PackedScene).instantiate() as Room
	room.open_doors = _plan.doors[at]
	room.palette = Game.palette(Game.floor_number())
	var old := $Room
	remove_child(old)
	old.free()
	room.name = "Room"
	add_child(room)
	move_child(room, 0)
	room.left.connect(_on_room_left)
	Game.set_seen(at)
	var kind := _plan.kinds[at]
	if (kind == FloorPlan.Kind.FIGHT or kind == FloorPlan.Kind.KEY) and not Game.is_cleared(at):
		_fill(room, at)
	if kind == FloorPlan.Kind.KEY and not Game.is_looted(at):
		var key := KEY_SCENE.instantiate() as Pickup
		key.position = Room.MIDDLE
		key.taken.connect(Game.set_looted.bind(at))
		room.add_child(key)
	elif kind == FloorPlan.Kind.CHEST:
		var chest := CHEST_SCENE.instantiate() as Chest
		chest.position = Room.MIDDLE
		var rng := Game.rng_for(Game.floor_number(), "chest")
		chest.coins = rng.randi_range(CHEST_COINS.x, CHEST_COINS.y)
		chest.opened.connect(Game.set_looted.bind(at))
		room.add_child(chest)
		if Game.is_looted(at):
			chest.show_open()
	elif _is_arena(at):
		if not Game.is_cleared(at):
			_add_warden(room)
	elif kind == FloorPlan.Kind.STAIRS:
		_add_stairs(room)
	if at == _plan.lock_room and not Game.is_unlocked():
		var door := room.door_on(_plan.lock_side)
		door.lock()
		door.unlocked.connect(Game.set_unlocked)
	return room


# The stairs down: the stairs block in the floor under the room's middle,
# and the area over it that takes a hero down.
func _add_stairs(room: Room) -> void:
	room.put_block(Vector3i(floori(Room.MIDDLE.x), -1, floori(Room.MIDDLE.z)), "stairs")
	var stairs := STAIRS_SCENE.instantiate() as Area3D
	stairs.position = Room.MIDDLE
	stairs.body_entered.connect(_on_stairs_entered)
	room.add_child(stairs)


# True for the last floor's stairs room: the Warden's arena.
func _is_arena(at: Vector2i) -> bool:
	return _plan.kinds[at] == FloorPlan.Kind.STAIRS and Game.floor_number() == Game.LAST_FLOOR


# The Warden, a metre past the arena's middle, away from its one door, so a
# hero coming in has room.
func _add_warden(room: Room) -> void:
	var door := room.doors()[0]
	var warden := WARDEN_SCENE.instantiate() as Node3D
	warden.position = Room.MIDDLE + door.basis.z
	room.add_child(warden)


# Puts foes from the floor's table on the room's spawn points. The room has
# a generator of its own, so it holds the same foes whichever way the hero
# comes in.
func _fill(room: Room, at: Vector2i) -> void:
	var rng := Game.rng_for(Game.floor_number(), "enemies %d,%d" % [at.x, at.y])
	var spots := room.spawn_points()
	var foes := Game.foe_table(Game.floor_number()).roll(rng)
	for i in mini(foes.size(), spots.size()):
		var foe := foes[i].instantiate() as Node3D
		foe.position = spots[i]
		room.add_child(foe)


# The hero walked out of the door on `side`. The physics step that noticed
# is still running: change rooms once it is done.
func _on_room_left(side: Door.Side) -> void:
	_change_room.call_deferred(side)


# The room beyond the door on `side` takes this one's place. The hero stands
# just inside its door back, facing into the room, and the camera cuts to
# them.
func _change_room(side: Door.Side) -> void:
	Game.set_room(Game.room() + FloorPlan.STEPS[side])
	var room := _build_room()
	var door := room.door_on(((side + 2) % 4) as Door.Side)
	_hero.place(door.entry(), door.basis.z)
	_camera.jump()


# A hero stepped onto the stairs. As with a door, go down once the physics
# step that noticed is done.
func _on_stairs_entered(_body: Node3D) -> void:
	_go_down.call_deferred()


# Down to the next floor: its plan, its start room, and the hero where a run
# starts, with the camera cut to them.
func _go_down() -> void:
	_stairs_sound.play()
	Game.go_down()
	_plan = Game.floor_plan(Game.floor_number())
	print("Floor %d of seed %s:\n%s" % [Game.floor_number(), Game.seed_text(), _plan])
	_build_room()
	_hero.place(_start_spot, Vector3.BACK)
	_camera.jump()


# A boss woke: its music plays.
func _on_boss_woke(_boss_name: String, _health: int, _most: int) -> void:
	_play_music(BOSS_MUSIC)


# Plays `stream` from its start, unless it is playing already.
func _play_music(stream: AudioStream) -> void:
	if _music.stream != stream:
		_music.stream = stream
		_music.play()


# A foe fell. If it was the Warden, the floor's music comes back. If no
# other foe is left, the room is cleared, and stays so.
func _on_foe_fell(foe: Node3D) -> void:
	if foe is Warden:
		_play_music(_floor_music)
	for other in get_tree().get_nodes_in_group(&"foes"):
		if other != foe and not other.is_queued_for_deletion():
			return
	Game.set_cleared(Game.room())


# The window shows the 320x180 menus scaled up a whole number of times: 4 in
# a 1280x720 window, 6 at 1920x1080. Drawing the 3D at one over that keeps
# one 3D pixel the size of one menu pixel at any window size.
func _fit_pixels() -> void:
	var factor := get_window().get_stretch_transform().x.x
	get_viewport().scaling_3d_scale = 1.0 / factor


# Just before a save: where the hero stands is where Continue will put them.
func _on_saving() -> void:
	Game.set_spot(_hero.position, _hero.heading())


# The hero is out of hearts: the run is lost. The end screen pauses the game,
# and the music with it; the sound plays on through the pause.
func _on_hero_fell() -> void:
	_lose_sound.play()
	_end_screen.open("Fallen", "The dungeon keeps you this time.")
```

**Why it works:** the Warden is a Foe, so it walks, finds the nearest
hero, plays sounds and falls like the others. Its Machine leaving Idle
tells the bus a foe woke, which drops the bars, and its fall clears the
room, with no new code in either. It replaces `_on_hit` and has no Hurt
state, so a hit never stops an attack: the hit only flashes it and takes
health, twice as much while it staggers. Its phase comes from its health
alone, so a loaded save never needs to store it. Each attack state starts
an animation and acts once at a set time into it, the moment the fists
land or the arm passes. A shockwave is a Hitbox that moves. It hurts a
hurtbox as it enters, once, so a dodge roll, which makes the hero ignore
hits, carries them through it unhurt. The Warden says it woke and was
hurt on the bus, Events, so the HUD's bar and the dungeon's music follow
it without a path to it.

**Checkpoint:** press **F5**, choose **New Game**, a slot, **Done**, and
the seed `MOSS`. Play down to floor 3 as in step 26.

1. In the Ember Vault, go west, west, south, south and east from the
   start room, into the chest room. The key room is north of it, and the
   locked door is the chest room's east door.
2. Through it is the arena, with the Warden standing still across the
   room. Take a step in: it roars, the bars drop behind you, the music
   changes and its bar, "The Warden", shows along the bottom.
3. It walks at you and slams the floor: three shockwaves run along it,
   and the room shakes. One that reaches you takes a heart. Roll through
   them, or step out of their way.

   ![Seed MOSS's arena on floor 3: the Warden's fists on the floor and a shockwave leaving them towards the hero, by a brazier, with the bar "The Warden" along the bottom](../../docs/img/10/step-27-game.png)

4. After a slam it sinks down for two seconds. Hit it then: each hit
   takes twice as much off its bar.
5. With two thirds of its bar left it also sweeps its arm at you, and
   with a third left it calls two blobs as well.
6. Empty its bar. It crumbles, the bar goes, the floor's music comes back,
   and once the blobs are gone too, the bars rise. There is nothing past
   it yet: step 28 ends the run here.

**If it goes wrong:** *hits flash the Warden but its bar never moves, and
the Output says "Warden Machine: Walk may not go to Hurt":* `warden.gd`
has no `_on_hit`, or its name is misspelt, so Foe's own `_on_hit` runs. It
takes one point, never tells the bus, and sends the foe to Hurt, a state
the Warden doesn't have. Add the Warden's `_on_hit` as above. In a test
run without it, a hit in a stagger took 1 instead of 2, and the last hit
never reached Fall.

**Solution:** [solutions/step-27/](solutions/step-27/)

### Step 28: Win and lose

**Goal:** end the run: the Warden's fall wins it and the hero's fall
loses it, both with the run's numbers on the end screen, and the game's
eight achievements count what the player does.

**How the achievements work.** The shell's Achievements autoload (from
step 2) keeps the counts and the unlocks, in `user://achievements.cfg`.
The game never unlocks one itself: it tells the bus what happened,
`Events.stat_added.emit(&"pots_broken", 1)`, and each achievement names
the count it follows and the goal it needs. Now the game fills in the
list and starts telling the bus.

**Nodes and settings:**

1. **Scripts.** Replace `scripts/events.gd`, `shell/achievements.gd`,
   `scripts/game.gd` and `scripts/pot.gd` with the first four blocks of
   code below. Make `res://scripts/run_numbers.gd`, inheriting
   `GridContainer`, with the fifth, and replace `scripts/dungeon.gd` with
   the last.
2. **The run's numbers.** Make a new scene with a **GridContainer** root
   named `RunNumbers` and save it as `res://scenes/run_numbers.tscn`.
   Drag `scripts/run_numbers.gd` onto it. Set **Columns** to 2, **Mouse
   > Filter** to Ignore, and **Theme Overrides > Constants > H
   Separation** 12 and **V Separation** 0. Give it eight **Label**
   children, in this order:

   | Node | Text | Settings |
   | --- | --- | --- |
   | `FloorName` | Floor | **Container Sizing > Horizontal** Expand on |
   | `Floor` | 3: The Ember Vault | **Horizontal Alignment** Right |
   | `FoesName` | Foes felled | **Container Sizing > Horizontal** Expand on |
   | `Foes` | 0 | **Horizontal Alignment** Right |
   | `CoinsName` | Coins | **Container Sizing > Horizontal** Expand on |
   | `Coins` | 0 | **Horizontal Alignment** Right |
   | `TimeName` | Time | **Container Sizing > Horizontal** Expand on |
   | `Time` | 0:00 | **Horizontal Alignment** Right |

   The numbers are only for laying it out: the script fills them in. The
   end screen's Theme gives the labels the course font.

   ![run_numbers.tscn: the grid of names and numbers, with Columns 2 boxed in the Inspector and Floor, Foes, Coins and Time boxed in the Scene dock](../../docs/img/10/step-28.png)

3. **The win's sound.** Open `scenes/dungeon.tscn` and add an
   **AudioStreamPlayer** named `WinSound`, as `LoseSound` is: **Stream**
   `assets/audio/sfx_win.wav`, **Bus** SFX, **Process > Mode** Always, so
   it plays through the pause.
4. **The achievements.** In the FileSystem dock make the folder
   `data/achievements`, right-click it and choose **Create New >
   Resource...**, pick **AchievementData**, and save it as `stairs.tres`.
   Fill it in from the table. For **Icon** choose **New AtlasTexture**,
   click it open, set **Atlas** to `assets/ui/achievements.png` and
   **Region** to the table's x and y, with **w** and **h** 24. Make the
   other seven the same way (or duplicate the first with
   **Duplicate...** and change it).

   | File and Id | Title | Description | Stat | Goal | Hidden | Region x, y |
   | --- | --- | --- | --- | --- | --- | --- |
   | stairs | Down the Stairs | Reach the Flooded Halls. | reached_floor_2 | 1 | | 0, 0 |
   | embers | Into the Embers | Reach the Ember Vault. | reached_floor_3 | 1 | | 24, 0 |
   | warden | Wardenfall | Beat the Warden. | wardens_felled | 1 | | 48, 0 |
   | untouched | Untouched | Get through a floor without being hurt. | untouched_floors | 1 | | 72, 0 |
   | pots | Pot Smasher | Break 50 pots. | pots_broken | 50 | | 96, 0 |
   | hoard | Hoard | End a run with 100 coins. | hoards | 1 | On | 0, 24 |
   | together | Better Together | Clear a floor with two players. | floors_together | 1 | | 24, 24 |
   | revive | Back on Your Feet | Revive a partner. | revives | 1 | | 48, 24 |

   Then the locked badge, which a hidden achievement shows until it
   unlocks: **Create New > Resource...**, pick **AtlasTexture**, save it
   as `data/achievements/locked.tres`, and set **Atlas** to
   `assets/ui/achievements.png` and **Region** to (72, 24, 24, 24).
   Better Together and Back on Your Feet count what two players do:
   nothing tells the bus about them until Part 6, so they stay locked
   for now.

   ![pots.tres in the Inspector: Id pots, Title Pot Smasher, Description "Break 50 pots.", the pot badge as Icon, and Stat pots_broken and Goal 50 boxed](../../docs/img/10/step-28-data.png)

5. **The autoload order.** Open **Project > Project Settings > Globals >
   Autoload**, select `Achievements` and click its down arrow until it is
   last, after `Events`. Achievements now listens to the bus, and an
   autoload that uses another comes after it in the list.

   ![Project Settings > Globals > Autoload with Achievements, res://shell/achievements.gd, boxed at the end of the list, after Game, Feel and Events](../../docs/img/10/step-28-autoload.png)

**Code:** `scripts/events.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## The event bus: news that crosses scenes, as game 07's. Any node may emit
## these signals and any node may connect to them, and neither side knows
## the other is there. It holds no state and no code: only the signals. An
## autoload, reached as Events.
##
## The bus emits none of its signals itself, others do. Each one's
## @warning_ignore tells the editor that is meant: without it, the editor
## warns that the signal is "declared but never explicitly used in the
## class".

## A foe noticed a hero for the first time.
@warning_ignore("unused_signal")
signal foe_woke(foe: Node3D)
## A foe fell to its last hit. It is gone at the end of the frame.
@warning_ignore("unused_signal")
signal foe_fell(foe: Node3D)
## A boss woke, with its name and its health out of its most.
@warning_ignore("unused_signal")
signal boss_woke(boss_name: String, health: int, most: int)
## A boss was hurt: its health now, out of its most.
@warning_ignore("unused_signal")
signal boss_hurt(health: int, most: int)
## A count the achievements follow went up: pots_broken, reached_floor_2
## and the others in data/achievements/.
@warning_ignore("unused_signal")
signal stat_added(stat: StringName, amount: int)
```

Replace `shell/achievements.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## The player's achievements: the game's list, the counts they follow, and
## which are unlocked. The game adds to a count with add(), such as
## Achievements.add(&"crops_harvested"), or connects its event bus to it:
## Events.stat_added.connect(Achievements.add). Every achievement that
## follows that count and reaches its goal unlocks, once, with a toast. An
## autoload, reached as Achievements. A game with no achievements leaves
## LIST empty, and the title hides its Achievements button.
##
## They belong to the player, not to a save slot: they are kept in
## user://achievements.cfg, so New Game in any slot, or a slot saved over,
## leaves them as they are.

## Emitted once, when an achievement unlocks.
signal unlocked(achievement: AchievementData)

## The game's achievements, in the order the achievements screen lists
## them: preload() each AchievementData .tres here, so an exported game finds
## them all.
const LIST: Array[AchievementData] = [
	preload("res://data/achievements/stairs.tres"),
	preload("res://data/achievements/embers.tres"),
	preload("res://data/achievements/warden.tres"),
	preload("res://data/achievements/untouched.tres"),
	preload("res://data/achievements/pots.tres"),
	preload("res://data/achievements/hoard.tres"),
	preload("res://data/achievements/together.tres"),
	preload("res://data/achievements/revive.tres"),
]
## The badge a hidden achievement shows until it unlocks. With none, the
## screen shows no badge for it.
const LOCKED_ICON: Texture2D = preload("res://data/achievements/locked.tres")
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

Replace `scripts/game.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the run's seed, the
## floor and the room the hero is in, the rooms seen, cleared and looted,
## the hero's hearts, coins and keys, where they stand, how many drops the
## run has rolled, and the run's numbers: the foes felled, the time played,
## and whether the hero has been hurt on this floor. It also names the
## floors, makes the run's seeded generators and the plan of each floor,
## and tells the bus what the achievements count. An autoload, reached as
## Game.

## The hearts, the coins or the keys went up or down. The HUD listens.
signal changed
## The hero moved to another room, or down to another floor. The map listens.
signal room_changed
## The run went down to the next floor. The floor's banner listens.
signal floor_changed

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## Full health in half hearts: three hearts of two halves each.
const MAX_HEARTS := 6
## The room a floor starts in, on the floor's 5 x 5 grid of rooms: the middle.
const START_ROOM := [2, 2]
## The longest seed the keyboard takes: letters, digits and spaces.
const SEED_LENGTH := 12
## The room templates: every scene in this folder is a room a floor can use.
const ROOMS_DIR := "res://scenes/rooms"
## Each floor's foes, floor 1 first.
const FOE_TABLES: Array[String] = ["res://data/foes/cellars.tres",
		"res://data/foes/flooded.tres", "res://data/foes/ember.tres"]
## The floors' names, and the set of blocks each is built from.
const FLOOR_NAMES: Array[String] = ["The Cellars", "The Flooded Halls", "The Ember Vault"]
const PALETTES: Array[String] = ["cellars", "flooded", "ember"]
## The deepest floor: its stairs room is the Warden's arena.
const LAST_FLOOR := 3
## The coins a run must end with for the Hoard achievement.
const HOARD := 100


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: no seed yet ("seed_text" is the seed as typed), floor 1, the
	# middle room, no rooms seen, cleared or looted, the locked door locked,
	# full hearts, empty pockets, the hero where the room puts them ("spot"
	# empty), facing the camera, no drops rolled yet, no foes felled, no time
	# played, and not hurt.
	Saves.defaults = {"seed": 0, "seed_text": "", "floor": 1, "room": START_ROOM,
			"seen": [], "cleared": [], "looted": [], "unlocked": false,
			"hearts": MAX_HEARTS, "coins": 0, "keys": 0, "spot": [],
			"heading": [0.0, 1.0], "drops": 0, "felled": 0, "time": 0.0, "hurt": false}
	# A seed to try a floor with: run the dungeon on its own (F6) with
	# "-- --seed=MOSS" in Project Settings > Editor > Run > Main Run Args.
	# New Game starts a run afresh, so the title's way never sees it.
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--seed="):
			set_seed_text(arg.trim_prefix("--seed="))


## The run's seed: the same seed, the same floors.
func run_seed() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("seed", 0))


## The seed as the player typed it, for the pause menu: "" until one is set.
## A run without a seed (a test, or the dungeon run on its own) plays the
## dungeon scene's own room.
func seed_text() -> String:
	return String(Saves.state.get("seed_text", ""))


## Sets the run's seed from what the player typed. Nothing at all picks a
## number at random, from the global generator: the one roll that should be
## different every time.
func set_seed_text(typed: String) -> void:
	var text := typed.strip_edges()
	if text == "":
		text = str(randi() % 1000000)
	Saves.state["seed_text"] = text
	Saves.state["seed"] = seed_from_text(text)


## The floor the hero is on: 1 the Cellars, 2 the Flooded Halls, 3 the Ember
## Vault.
func floor_number() -> int:
	return int(Saves.state.get("floor", 1))


## A floor's name, for its banner.
func floor_name(on_floor: int) -> String:
	return FLOOR_NAMES[clampi(on_floor, 1, LAST_FLOOR) - 1]


## The set of blocks a floor's rooms are built from: "cellars", "flooded" or
## "ember", as in the blocks' file names.
func palette(on_floor: int) -> String:
	return PALETTES[clampi(on_floor, 1, LAST_FLOOR) - 1]


## Takes the run down to the next floor: its start room, with none of its
## rooms seen, cleared or looted, its locked door locked, and the hero where
## a run starts, not yet hurt there. Hearts, coins and keys come along. The
## bus hears that the run reached the floor, and if the floor left behind
## was got through unhurt.
func go_down() -> void:
	_leave_floor()
	Saves.state["floor"] = floor_number() + 1
	Saves.state["room"] = START_ROOM.duplicate()
	for list: String in ["seen", "cleared", "looted", "spot"]:
		Saves.state[list] = []
	Saves.state["unlocked"] = false
	Saves.state["hurt"] = false
	Events.stat_added.emit(StringName("reached_floor_%d" % floor_number()), 1)
	floor_changed.emit()
	room_changed.emit()


## The room the hero is in, on the floor's 5 x 5 grid of rooms.
func room() -> Vector2i:
	var at: Array = Saves.state.get("room", START_ROOM)
	return Vector2i(int(at[0]), int(at[1]))


## Moves the hero to another room of the floor.
func set_room(at: Vector2i) -> void:
	Saves.state["room"] = [at.x, at.y]
	room_changed.emit()


## True if the hero has been in that room of the floor: the map shows it.
func is_seen(at: Vector2i) -> bool:
	return _cell_text(at) in (Saves.state.get("seen", []) as Array)


## Marks a room of the floor seen.
func set_seen(at: Vector2i) -> void:
	var seen: Array = Saves.state.get("seen", [])
	if not _cell_text(at) in seen:
		seen.append(_cell_text(at))
	Saves.state["seen"] = seen


## True if the hero has cleared that room of the floor: its foes stay gone.
func is_cleared(at: Vector2i) -> bool:
	return _cell_text(at) in (Saves.state.get("cleared", []) as Array)


## Marks a room of the floor cleared.
func set_cleared(at: Vector2i) -> void:
	var cleared: Array = Saves.state.get("cleared", [])
	if not _cell_text(at) in cleared:
		cleared.append(_cell_text(at))
	Saves.state["cleared"] = cleared


## True if that room's prize is taken: the key picked up, or the chest
## opened.
func is_looted(at: Vector2i) -> bool:
	return _cell_text(at) in (Saves.state.get("looted", []) as Array)


## Marks a room's prize taken.
func set_looted(at: Vector2i) -> void:
	var looted: Array = Saves.state.get("looted", [])
	if not _cell_text(at) in looted:
		looted.append(_cell_text(at))
	Saves.state["looted"] = looted


## True once the floor's locked door has been opened with a key.
func is_unlocked() -> bool:
	return bool(Saves.state.get("unlocked", false))


func set_unlocked() -> void:
	Saves.state["unlocked"] = true


## The hero's health in half hearts, 0 to MAX_HEARTS.
func hearts() -> int:
	return int(Saves.state.get("hearts", MAX_HEARTS))


## Heals the hero, or hurts them with a negative amount, in half hearts. It
## never goes below none or above full. A hurt is remembered for the floor.
func add_hearts(amount: int) -> void:
	Saves.state["hearts"] = clampi(hearts() + amount, 0, MAX_HEARTS)
	if amount < 0:
		Saves.state["hurt"] = true
	changed.emit()


func coins() -> int:
	return int(Saves.state.get("coins", 0))


## Adds coins, or takes some away with a negative amount, never below none.
func add_coins(amount: int) -> void:
	Saves.state["coins"] = maxi(coins() + amount, 0)
	changed.emit()


func keys() -> int:
	return int(Saves.state.get("keys", 0))


## Adds keys, or uses some with a negative amount, never below none.
func add_keys(amount: int) -> void:
	Saves.state["keys"] = maxi(keys() + amount, 0)
	changed.emit()


## How many foes the run has felled.
func felled() -> int:
	return int(Saves.state.get("felled", 0))


func add_felled() -> void:
	Saves.state["felled"] = felled() + 1


## How long the run has been played, in seconds: the dungeon adds each
## frame it runs, so the menus and the pause don't count.
func run_time() -> float:
	return float(Saves.state.get("time", 0.0))


func add_time(seconds: float) -> void:
	Saves.state["time"] = run_time() + seconds


## The run is over, won or lost: the bus hears what the achievements count.
## A win also gets the last floor through, and beats the Warden.
func end_run(won: bool) -> void:
	if won:
		_leave_floor()
		Events.stat_added.emit(&"wardens_felled", 1)
	if coins() >= HOARD:
		Events.stat_added.emit(&"hoards", 1)


## True if the save says where the hero stands; false for a new run, which
## starts where the room puts them.
func has_spot() -> bool:
	return (Saves.state.get("spot", []) as Array).size() == 3


## Where the hero stands, in metres.
func spot() -> Vector3:
	var at: Array = Saves.state.get("spot", [0, 0, 0])
	return Vector3(float(at[0]), float(at[1]), float(at[2]))


## The way the hero faces along the ground.
func heading() -> Vector3:
	var way: Array = Saves.state.get("heading", [0.0, 1.0])
	return Vector3(float(way[0]), 0.0, float(way[1]))


## Records where the hero stands and the way they face, so a save puts them
## back there.
func set_spot(at: Vector3, way: Vector3) -> void:
	Saves.state["spot"] = [at.x, at.y, at.z]
	Saves.state["heading"] = [way.x, way.z]


## A generator for one use ("layout", "enemies", "drops") on one floor: the
## same seed, floor and use always give the same numbers, and drawing from
## one use never moves another's.
func rng_for(on_floor: int, use: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_from_text("%d:%d:%s" % [run_seed(), on_floor, use])
	return rng


## The rooms of a floor, made from the run's seed: the "layout" stream walks
## them out and the "templates" stream picks each one's scene.
func floor_plan(on_floor: int) -> FloorPlan:
	return FloorPlan.make(rng_for(on_floor, "layout"), rng_for(on_floor, "templates"),
			room_templates())


## Every scene in ROOMS_DIR, in the order of their names, so a seed picks
## the same template on every computer.
func room_templates() -> PackedStringArray:
	var paths := PackedStringArray()
	for file in ResourceLoader.list_directory(ROOMS_DIR):
		if file.ends_with(".tscn"):
			paths.append(ROOMS_DIR.path_join(file))
	paths.sort()
	return paths


## The foes a floor's fight rooms are filled from.
func foe_table(on_floor: int) -> FoeTable:
	return load(FOE_TABLES[clampi(on_floor, 1, FOE_TABLES.size()) - 1]) as FoeTable


## A generator for the next drop. The save counts the run's drops, so its
## nth drop draws the same numbers every time, and a loaded run goes on
## where it was.
func next_drop_rng() -> RandomNumberGenerator:
	var count := int(Saves.state.get("drops", 0))
	Saves.state["drops"] = count + 1
	return rng_for(floor_number(), "drops %d" % count)


## The number a seed's text stands for, as game 09's: digits alone are that
## number; anything else is hashed in capitals, so "Moss" and "MOSS" are the
## same seed.
func seed_from_text(text: String) -> int:
	if text.is_valid_int():
		return text.to_int()
	# FNV-1a, 32 bits: a hash of our own, the same in every version of Godot,
	# and below 2^32, a number the JSON save keeps exactly.
	var number := 2166136261
	for byte in text.to_upper().to_utf8_buffer():
		number = ((number ^ byte) * 16777619) & 0xFFFFFFFF
	return number


# A room's cell as text, "3,2": a save keeps text exactly, where JSON would
# turn the numbers of a Vector2i into 3.0 and 2.0.
func _cell_text(at: Vector2i) -> String:
	return "%d,%d" % [at.x, at.y]


# The hero is leaving the floor, down the stairs or by beating the Warden:
# got through without a hurt, it counts for Untouched.
func _leave_floor() -> void:
	if not bool(Saves.state.get("hurt", false)):
		Events.stat_added.emit(&"untouched_floors", 1)
```

Replace `scripts/pot.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends StaticBody3D
## A pot that breaks at the first hit: it flashes white for a moment, then
## falls to shards and stops blocking the way. Each one broken counts
## towards Pot Smasher.

## Emitted once, when the pot breaks.
signal broken

## How long the pot shows white before it breaks, in seconds.
const FLASH_TIME := 0.08

@onready var _picture: Sprite3D = $Picture
@onready var _break: AnimatedSprite3D = $Break
@onready var _shape: CollisionShape3D = $Shape
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _voice: AudioStreamPlayer = $Voice


func _ready() -> void:
	_hurtbox.hit.connect(_on_hit)


func _on_hit(_damage: int, _from: Vector3) -> void:
	# One break only: the pot can't be hit again, and no longer blocks.
	_hurtbox.set_deferred(&"monitorable", false)
	_shape.set_deferred(&"disabled", true)
	_voice.play()
	(_picture.material_override as ShaderMaterial).set_shader_parameter(&"flash", 1.0)
	# Counted in physics frames, as the game's clock is.
	await get_tree().create_timer(FLASH_TIME, false, true).timeout
	_picture.hide()
	_break.show()
	_break.play()
	broken.emit()
	Events.stat_added.emit(&"pots_broken", 1)
```

`scripts/run_numbers.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name RunNumbers
extends GridContainer
## The run's numbers, for the end screen: the floor it reached, the foes
## felled, the coins and the time played, from Game as the run ended.

@onready var _floor: Label = $Floor
@onready var _foes: Label = $Foes
@onready var _coins: Label = $Coins
@onready var _time: Label = $Time


func _ready() -> void:
	var on_floor := Game.floor_number()
	_floor.text = "%d: %s" % [on_floor, Game.floor_name(on_floor)]
	_foes.text = str(Game.felled())
	_coins.text = str(Game.coins())
	# Minutes and seconds, as 12:05.
	var seconds := int(Game.run_time())
	_time.text = "%d:%02d" % [floori(seconds / 60.0), seconds % 60]
```

Replace `scripts/dungeon.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The dungeon: the scene the game plays in. It draws its 3D at the menus'
## pixel size, so the blocks are pixel art like everything else. The hero
## starts where the save says, and a save records where they stand. A run
## with a seed builds the room the hero is in from the floor's plan, one
## room at a time, and the next when they walk out of a door; the stairs
## take them down to the next floor, and on the last the Warden waits in its
## arena, with music of its own. The Warden's fall wins the run, and a hero
## out of hearts loses it; either way the end screen shows the run's
## numbers. The run's time counts while the dungeon runs.

## What the key room and the chest room hold.
const KEY_SCENE := preload("res://scenes/key.tscn")
const CHEST_SCENE := preload("res://scenes/chest.tscn")
## The stairs down, in the middle of the stairs room on every floor but the
## last.
const STAIRS_SCENE := preload("res://scenes/stairs.tscn")
## The last floor's stairs room is the Warden's arena: the plain base room,
## with nothing in the Warden's way.
const ARENA := "res://scenes/room.tscn"
const WARDEN_SCENE := preload("res://scenes/warden.tscn")
const BOSS_MUSIC := preload("res://assets/audio/music_boss.wav")
## The run's numbers, under the end screen's message.
const RUN_NUMBERS := preload("res://scenes/run_numbers.tscn")
## How many coins a chest holds, least and most.
const CHEST_COINS := Vector2i(8, 15)

# The floor's plan, in a run with a seed.
var _plan: FloorPlan
# Where a run starts, the hero's spot in the scene: a new floor starts there.
var _start_spot := Vector3.ZERO
# The floor's own music, to come back to after the Warden.
var _floor_music: AudioStream

@onready var _hero: Hero = $Hero
@onready var _camera: FollowCamera = $Camera
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _end_screen: EndScreen = $EndScreen
@onready var _lose_sound: AudioStreamPlayer = $LoseSound
@onready var _win_sound: AudioStreamPlayer = $WinSound
@onready var _stairs_sound: AudioStreamPlayer = $StairsSound
@onready var _music: AudioStreamPlayer = $Music


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	_hero.fell.connect(_on_hero_fell)
	_start_spot = _hero.position
	_floor_music = _music.stream
	Events.boss_woke.connect(_on_boss_woke)
	if Game.seed_text() != "":
		_plan = Game.floor_plan(Game.floor_number())
		print("Floor %d of seed %s:\n%s" % [Game.floor_number(), Game.seed_text(), _plan])
		# The scene's own foes are for a run without a seed.
		for child in get_children():
			if child.is_in_group(&"foes"):
				child.free()
		_build_room()
		Events.foe_fell.connect(_on_foe_fell)
		# The pause menu shows the seed as it was typed, to share the run.
		_pause_menu.footer = "Seed: %s" % Game.seed_text()
	# A new run leaves the hero where the scene has them; Continue puts them
	# back where they were.
	if Game.has_spot():
		_hero.place(Game.spot(), Game.heading())
		# The camera looked at the scene's spot in its own _ready; look at the
		# hero's at once instead of gliding there.
		_camera.jump()
	print("Dungeon Dash ready: slot %d, floor %d, %d half hearts, %d coins, %d keys" % [
			Saves.slot, Game.floor_number(), Game.hearts(), Game.coins(), Game.keys()])
	get_window().size_changed.connect(_fit_pixels)
	_fit_pixels()


# Paused, the dungeon doesn't process, so the time stops with it.
func _process(delta: float) -> void:
	Game.add_time(delta)


# A run with a seed: the room the hero is in comes from the floor's plan, its
# template with only the doors that lead to rooms, in place of the room
# before, in the floor's blocks. A fight room or the key room gets its foes
# until it is cleared; the key room holds the key, the chest room the chest
# and the stairs room the stairs, or on the last floor the Warden; the door
# to the stairs is locked until a key opens it. The scene's own room is for
# a run without a seed.
func _build_room() -> Room:
	var at := Game.room()
	var path := ARENA if _is_arena(at) else _plan.templates[at]
	var room := (load(path) as PackedScene).instantiate() as Room
	room.open_doors = _plan.doors[at]
	room.palette = Game.palette(Game.floor_number())
	var old := $Room
	remove_child(old)
	old.free()
	room.name = "Room"
	add_child(room)
	move_child(room, 0)
	room.left.connect(_on_room_left)
	Game.set_seen(at)
	var kind := _plan.kinds[at]
	if (kind == FloorPlan.Kind.FIGHT or kind == FloorPlan.Kind.KEY) and not Game.is_cleared(at):
		_fill(room, at)
	if kind == FloorPlan.Kind.KEY and not Game.is_looted(at):
		var key := KEY_SCENE.instantiate() as Pickup
		key.position = Room.MIDDLE
		key.taken.connect(Game.set_looted.bind(at))
		room.add_child(key)
	elif kind == FloorPlan.Kind.CHEST:
		var chest := CHEST_SCENE.instantiate() as Chest
		chest.position = Room.MIDDLE
		var rng := Game.rng_for(Game.floor_number(), "chest")
		chest.coins = rng.randi_range(CHEST_COINS.x, CHEST_COINS.y)
		chest.opened.connect(Game.set_looted.bind(at))
		room.add_child(chest)
		if Game.is_looted(at):
			chest.show_open()
	elif _is_arena(at):
		if not Game.is_cleared(at):
			_add_warden(room)
	elif kind == FloorPlan.Kind.STAIRS:
		_add_stairs(room)
	if at == _plan.lock_room and not Game.is_unlocked():
		var door := room.door_on(_plan.lock_side)
		door.lock()
		door.unlocked.connect(Game.set_unlocked)
	return room


# The stairs down: the stairs block in the floor under the room's middle,
# and the area over it that takes a hero down.
func _add_stairs(room: Room) -> void:
	room.put_block(Vector3i(floori(Room.MIDDLE.x), -1, floori(Room.MIDDLE.z)), "stairs")
	var stairs := STAIRS_SCENE.instantiate() as Area3D
	stairs.position = Room.MIDDLE
	stairs.body_entered.connect(_on_stairs_entered)
	room.add_child(stairs)


# True for the last floor's stairs room: the Warden's arena.
func _is_arena(at: Vector2i) -> bool:
	return _plan.kinds[at] == FloorPlan.Kind.STAIRS and Game.floor_number() == Game.LAST_FLOOR


# The Warden, a metre past the arena's middle, away from its one door, so a
# hero coming in has room.
func _add_warden(room: Room) -> void:
	var door := room.doors()[0]
	var warden := WARDEN_SCENE.instantiate() as Node3D
	warden.position = Room.MIDDLE + door.basis.z
	room.add_child(warden)


# Puts foes from the floor's table on the room's spawn points. The room has
# a generator of its own, so it holds the same foes whichever way the hero
# comes in.
func _fill(room: Room, at: Vector2i) -> void:
	var rng := Game.rng_for(Game.floor_number(), "enemies %d,%d" % [at.x, at.y])
	var spots := room.spawn_points()
	var foes := Game.foe_table(Game.floor_number()).roll(rng)
	for i in mini(foes.size(), spots.size()):
		var foe := foes[i].instantiate() as Node3D
		foe.position = spots[i]
		room.add_child(foe)


# The hero walked out of the door on `side`. The physics step that noticed
# is still running: change rooms once it is done.
func _on_room_left(side: Door.Side) -> void:
	_change_room.call_deferred(side)


# The room beyond the door on `side` takes this one's place. The hero stands
# just inside its door back, facing into the room, and the camera cuts to
# them.
func _change_room(side: Door.Side) -> void:
	Game.set_room(Game.room() + FloorPlan.STEPS[side])
	var room := _build_room()
	var door := room.door_on(((side + 2) % 4) as Door.Side)
	_hero.place(door.entry(), door.basis.z)
	_camera.jump()


# A hero stepped onto the stairs. As with a door, go down once the physics
# step that noticed is done.
func _on_stairs_entered(_body: Node3D) -> void:
	_go_down.call_deferred()


# Down to the next floor: its plan, its start room, and the hero where a run
# starts, with the camera cut to them.
func _go_down() -> void:
	_stairs_sound.play()
	Game.go_down()
	_plan = Game.floor_plan(Game.floor_number())
	print("Floor %d of seed %s:\n%s" % [Game.floor_number(), Game.seed_text(), _plan])
	_build_room()
	_hero.place(_start_spot, Vector3.BACK)
	_camera.jump()


# A boss woke: its music plays.
func _on_boss_woke(_boss_name: String, _health: int, _most: int) -> void:
	_play_music(BOSS_MUSIC)


# Plays `stream` from its start, unless it is playing already.
func _play_music(stream: AudioStream) -> void:
	if _music.stream != stream:
		_music.stream = stream
		_music.play()


# A foe fell, and counts. If it was the Warden, the floor's music comes back
# and the run is won. If no other foe is left, the room is cleared, and
# stays so.
func _on_foe_fell(foe: Node3D) -> void:
	Game.add_felled()
	if foe is Warden:
		_play_music(_floor_music)
		_win()
	for other in get_tree().get_nodes_in_group(&"foes"):
		if other != foe and not other.is_queued_for_deletion():
			return
	Game.set_cleared(Game.room())


# The window shows the 320x180 menus scaled up a whole number of times: 4 in
# a 1280x720 window, 6 at 1920x1080. Drawing the 3D at one over that keeps
# one 3D pixel the size of one menu pixel at any window size.
func _fit_pixels() -> void:
	var factor := get_window().get_stretch_transform().x.x
	get_viewport().scaling_3d_scale = 1.0 / factor


# Just before a save: where the hero stands is where Continue will put them.
func _on_saving() -> void:
	Game.set_spot(_hero.position, _hero.heading())


# The Warden fell: the run is won. The end screen pauses the game, and the
# music with it; the fanfare plays on through the pause.
func _win() -> void:
	Game.end_run(true)
	_win_sound.play()
	_end_screen.open("Victory", "The Warden falls, and the Ember Vault is still.", "",
			RUN_NUMBERS.instantiate())


# The hero is out of hearts: the run is lost. The end screen pauses the game,
# and the music with it; the sound plays on through the pause.
func _on_hero_fell() -> void:
	Game.end_run(false)
	_lose_sound.play()
	_end_screen.open("Fallen", "The dungeon keeps you this time.", "",
			RUN_NUMBERS.instantiate())
```

**Why it works:** the Warden is a foe, so its fall reaches the dungeon's
`_on_foe_fell()` like any other; there it counts, and wins the run. The
win and the lose both call `Game.end_run()` and open the shell's end
screen with a new RunNumbers under the message. RunNumbers reads Game in
its `_ready()`, which runs as the end screen adds it, so it shows the
numbers as the run ended. The time is added up in the dungeon's
`_process()`: the end screen and the pause menu pause the tree, the
dungeon stops processing, and the time stops with it. It is kept in the
save, so a loaded run goes on counting from where it was. For the
achievements, Game says on the bus when the run reaches a floor, gets
through one unhurt (a hurt is kept for the floor and forgotten on the
stairs), beats the Warden, or ends with 100 coins; a pot says when it
breaks. Achievements adds each to its count and unlocks what has
reached its goal, once, with a toast.

**Checkpoint:** press **F5**.

1. The title has an **Achievements** button now. It lists eight, none
   unlocked; Hoard shows as ??? under a locked badge. Press **Back**.
2. Choose **New Game**, a slot, **Done**, and the seed `MOSS`. Break one
   of the start room's pots, then play down the stairs as in step 26. On floor 2 a toast says
   "Achievement: Down the Stairs"; if nothing hurt you on floor 1,
   another says "Achievement: Untouched".
3. Play on to floor 3 ("Achievement: Into the Embers") and beat the
   Warden. A fanfare plays, the end screen says Victory over the run's
   numbers, and a toast says "Achievement: Wardenfall".

   ![The Victory screen over the arena: "The Warden falls, and the Ember Vault is still.", then Floor 3: The Ember Vault, Foes felled 24, Coins 47 and Time 12:35, the Title button, and the toast "Achievement: Wardenfall" with its badge](../../docs/img/10/step-28-game.png)

4. Press **Title**, then **Achievements**: the ones you unlocked are in
   colour, and Pot Smasher's bar shows the pots you broke.

   ![The achievements screen, 3 of 8: Wardenfall in colour, Untouched and Pot Smasher grey with their bars (Pot Smasher at 23/50), and the hidden Hoard as ??? under the locked badge](../../docs/img/10/step-28-game-achievements.png)

5. Start another run and let the foes beat you: the end screen says
   Fallen, with that run's numbers.

**If it goes wrong:** *the toasts never come, and Achievements shows no
progress, though the game sends its counts:* `shell/achievements.gd`
doesn't connect the bus. Check that its `_ready()` has
`Events.stat_added.connect(add)`. In a test run without that line, 50
pots left Pot Smasher locked, and a broken pot counted 0 towards it.

**Solution:** [solutions/step-28/](solutions/step-28/)

## Part 5: architecture, Themes, audio and saves

Part 5 adds no new play. It looks at the project as it stands (step 29),
gives the HUD a Theme of its own (30), sets up the audio buses (31),
saves by itself with backups that roll (32), and makes a run's save
rebuild the same floor (33).

### Step 29: How the project fits together

**Goal:** see the whole project as a map, with the rules that keep its
scenes apart, and move the flash code that the blob, the bat and the
Warden each copied into one script they share.

**The map.** Every file has its folder:

```text
res://
  assets/      art, audio and the course UI, from the art and audio scripts
  data/        resources the game reads: achievements/, foes/ (a FoeTable
               per floor) and loot/ (a LootTable per foe)
  scenes/      one scene for each thing: the hero, each foe, a pot, a chest,
               a door, the HUD, the dungeon...
    rooms/     the room templates, inherited from room.tscn
  scripts/     a script for each scene, and each machine's states in
               hero_states/, blob_states/, bat_states/, archer_states/
               and warden_states/
  shaders/     the flash and the depth blur
  shell/       the course shell: title, options, saves, prompts, toast,
               achievements
```

The autoloads hold what outlives a scene, in this order:

| Autoload | What it holds | Its signals, and who follows them |
| --- | --- | --- |
| `Settings` | the options, in `settings.cfg` | |
| `Prompts` | the device used last, and its button pictures | `changed`: the prompt labels |
| `Toast` | the message that pops up | |
| `Saves` | the save slots: writing, reading, backups | `saving`: the dungeon, which notes where the hero stands; `autosaved`: the pause menu |
| `FocusCursor` | the hand that points at the focused button | |
| `Game` | the run: seed, floor, room, hearts, coins, keys, the rooms seen, cleared and looted, the run's numbers | `changed` and `floor_changed`: the HUD; `room_changed`: the mini-map |
| `Feel` | hit stop and screen shake | `shaken`: the camera |
| `Events` | nothing of its own: it is the bus | `foe_woke`: the bars; `foe_fell`: the bars and the dungeon; `boss_woke`: the HUD and the dungeon; `boss_hurt`: the HUD; `stat_added`: Achievements |
| `Achievements` | the eight achievements and their counts | |

**The rules.** Every scene in the game keeps to four:

1. **Down by paths.** A script reaches only the nodes of its own scene,
   with `$`: the door's `$Lock/Reach`, the HUD's `$BossBar/Meter`. A scene
   placed inside another counts as one node there: the dungeon has `$Hero`,
   never `$Hero/Hurtbox`.
2. **Up by signals.** A node tells what happened and doesn't know who
   listens: the hero's and a foe's `fell`, a room's `left`, a door's
   `crossed` and `unlocked`, the chest's `opened`, a pickup's `taken`, the
   Reach's `used`, a Hurtbox's `hit`. The scene that placed it connects
   the signal and decides.
3. **Across by autoloads.** Scenes that aren't parent and child talk
   through the Events bus (what happened) or Game (the state of the run).
   A foe's scene doesn't know the bars exist; the bars hear `foe_woke` on
   the bus. Groups find every node of a kind: `heroes`, `foes`, `pickups`.
4. **Autoloads know no scene.** They hold data and send signals, and
   never look for a node.

So you can open any scene and run it on its own (**F6**), and a change
inside a scene can't break another. The tests you copy in at the end
check rule 1 for you: one reads every script and fails on a path that
starts with `..` or `/`, or goes through `get_parent()`, the root or the
current scene.

**One shortcut tidied.** In steps 17, 20 and 27 the blob, the bat and the
Warden each made the flash shader's material and handed it their frame
every frame: the same code three times. Now that code is
FlashSprite, a script on their Picture node, and each foe only calls it.

**Nodes and settings:**

1. **The script.** Make `res://scripts/flash_sprite.gd`, inheriting
   `AnimatedSprite3D`, with the first block of code below.

   ![The script editor with flash_sprite.gd open: class_name FlashSprite, extends AnimatedSprite3D, its _ready, _process and flash, and the file boxed in the FileSystem dock](../../docs/img/10/step-29-files.png)

2. **On the Pictures.** Open `scenes/blob.tscn`, select `Picture` and drag
   `scripts/flash_sprite.gd` from the FileSystem dock onto it (or click
   the **Script** property at the bottom of the Inspector and choose
   **Load**). Do the same for the `Picture` of `scenes/bat.tscn` and of
   `scenes/warden.tscn`. The node stays an AnimatedSprite3D with the same
   frames; it gains the flash.

   ![blob.tscn with Picture boxed in the Scene dock and its Script property, flash_sprite.gd, boxed at the bottom of the Inspector](../../docs/img/10/step-29.png)

3. **The foes.** Replace `scripts/blob.gd`, `scripts/bat.gd` and
   `scripts/warden.gd` with the other three blocks.

**Code:** `scripts/flash_sprite.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name FlashSprite
extends AnimatedSprite3D
## A foe's picture: an AnimatedSprite3D that can flash white for a hit, and
## plays an action from its first frame. It draws with the flash shader, in a
## material of its own, and hands the shader each frame's sheet: the shader
## draws the texture it is given, not the sprite's. The blob, the bat and the
## Warden share it; the hero's and the archer's dolls flash every layer
## themselves.

const FLASH_SHADER := preload("res://shaders/sprite_flash.gdshader")

var _material := ShaderMaterial.new()


func _ready() -> void:
	_material.shader = FLASH_SHADER
	material_override = _material


func _process(_delta: float) -> void:
	_material.set_shader_parameter(&"sprite_texture", sprite_frames.get_frame_texture(animation, frame))


## Whitens the picture: 1 all white, 0 as drawn.
func flash(amount: float) -> void:
	_material.set_shader_parameter(&"flash", amount)


## Plays an action from its first frame, and returns how long it takes, in
## seconds.
func play_action(action: StringName) -> float:
	play(action)
	set_frame_and_progress(0, 0.0)
	var total := 0.0
	for i in sprite_frames.get_frame_count(action):
		total += sprite_frames.get_frame_duration(action, i)
	return total / sprite_frames.get_animation_speed(action)
```

`scripts/blob.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Blob
extends Foe
## The mire blob. Its Machine decides what it does: wander near home, chase
## the nearest hero along the navigation mesh, lunge when near, and flinch
## when hit, thrown back, or burst on its last hit. Its Bite is a Hitbox that
## reaches the heroes' hurtboxes. What every foe does is in Foe.

## Speeds, in metres a second: hopping about, and after a hero.
@export var wander_speed := 0.8
@export var chase_speed := 2.0
## How near a hero must come for the blob to give chase, and how far away
## they must get for it to give up, in metres.
@export var sight := 4.0
@export var give_up := 6.0
## How near it must be to lunge, in metres.
@export var lunge_range := 1.6

## Where it wanders about: where it started.
var home := Vector3.ZERO

@onready var _picture: FlashSprite = $Picture
@onready var _bite: Hitbox = $Bite


func _ready() -> void:
	super()
	home = global_position


## Turns left or right: the sheet's blob looks right, so left is flipped.
func face(way: Vector3) -> void:
	if absf(way.x) > 0.01:
		_picture.flip_h = way.x < 0.0


func flash(amount: float) -> void:
	_picture.flash(amount)


## Shows an action from its first frame, and returns how long it takes, in
## seconds.
func show_action(action: StringName) -> float:
	return _picture.play_action(action)


## Bites whatever hero is in reach now, and says how many it bit.
func bite() -> int:
	return _bite.strike()
```

`scripts/bat.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Bat
extends Foe
## The cave bat. It flies: no gravity and no navigation mesh, straight over
## water and low props. Its Machine decides what it does: flutter about
## home, circle a hero, swoop down at them and climb back, flinch when hit,
## or drop to the floor on its last hit. What every foe does is in Foe.

## How high it flies, in metres.
const FLY_HEIGHT := 1.7
## How high its middle is once it lies on the floor: half its picture's
## height, in metres.
const REST_HEIGHT := 1.15
## How fast it climbs or sinks to the height it wants, in metres a second.
const CLIMB := 2.0

## Speeds, in metres a second: flying about, and diving.
@export var fly_speed := 2.5
@export var swoop_speed := 6.0
## How near a hero must come for the bat to go for them, in metres.
@export var sight := 5.0
## How far from the hero it circles between swoops, in metres.
@export var circle := 2.5

## Where it flutters about: where it started.
var home := Vector3.ZERO

@onready var _picture: FlashSprite = $Picture
@onready var _shadow: Sprite3D = $Shadow
@onready var _bite: Hitbox = $Bite


func _ready() -> void:
	super()
	home = global_position


func _process(_delta: float) -> void:
	# The shadow stays on the floor, at height 0, however high the bat is.
	_shadow.global_position.y = 0.02


# Foe's, without the gravity: a flyer's states set all of its velocity.
func _physics_process(delta: float) -> void:
	_machine.physics_update(delta)
	move_and_slide()


## Flies towards `point` at `speed` along the ground, slowing within a
## metre of it, and climbs or sinks to its height on its own, at up to CLIMB.
func fly_to(point: Vector3, speed: float) -> void:
	var gap := point - global_position
	var along := Vector3(gap.x, 0.0, gap.z).limit_length(1.0) * speed
	velocity = Vector3(along.x, clampf(gap.y, -1.0, 1.0) * CLIMB, along.z)


func flash(amount: float) -> void:
	_picture.flash(amount)


## Shows an action from its first frame, and returns how long it takes, in
## seconds.
func show_action(action: StringName) -> float:
	return _picture.play_action(action)


## Bites whatever hero is in reach now, and says how many it bit.
func bite() -> int:
	return _bite.strike()
```

`scripts/warden.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Warden
extends Foe
## The Warden, the stone guardian of the Ember Vault's arena, and the run's
## last foe. Its Machine walks it at the nearest hero and picks an attack by
## its phase: the slam alone at first, then the sweep too, and the summon
## as well in its last third. After each slam it staggers, and hits then do
## double. It tells the bus when it wakes and each time it is hurt, for the
## boss bar and the music. What every foe does is in Foe.

const SHOCKWAVE := preload("res://scenes/shockwave.tscn")
const BLOB := preload("res://scenes/blob.tscn")
## Its name on the boss bar.
const NAME := "The Warden"
## Full health: the hits it takes to fall.
const MOST_HEALTH := 24
## Phase 2 starts at this much health left, and phase 3 at this.
const PHASE_2 := 16
const PHASE_3 := 8
## The attacks each phase takes turns with, by the names of their states,
## phase 1 first.
const ATTACKS: Array[Array] = [[&"Slam"], [&"Slam", &"Sweep"], [&"Slam", &"Sweep", &"Summon"]]
## The shockwaves' ways, in degrees either side of the way to the hero.
const WAVE_ANGLES: Array[float] = [-30.0, 0.0, 30.0]

## How fast it walks, in metres a second.
@export var walk_speed := 1.2
## How near a hero must come to wake it, and how near it walks before it
## attacks, in metres.
@export var sight := 5.0
@export var reach := 3.0

## True while it staggers: hits then do double.
var staggered := false

# How many attacks it has made, to take turns.
var _turn := 0
# The way it faces: "down" towards the camera, "up" away.
var _facing := "down"

@onready var _picture: FlashSprite = $Picture
@onready var _sweep: Hitbox = $Sweep


## Its phase, 1 to 3, by how much health it has left.
func phase() -> int:
	if health > PHASE_2:
		return 1
	if health > PHASE_3:
		return 2
	return 3


## The next attack, by the name of its state: the phase's attacks in turn.
func next_attack() -> StringName:
	var attacks: Array = ATTACKS[phase() - 1]
	var attack: StringName = attacks[_turn % attacks.size()]
	_turn += 1
	return attack


## Turns towards the camera or away, as the sheet has it; the Sweep turns
## to the way itself.
func face(way: Vector3) -> void:
	if absf(way.z) > 0.01:
		_facing = "up" if way.z < 0.0 else "down"
	_sweep.rotation.y = atan2(way.x, way.z)


func flash(amount: float) -> void:
	_picture.flash(amount)


## Shows an action the way it faces, from its first frame, and returns how
## long it takes, in seconds.
func show_action(action: String) -> float:
	return _picture.play_action(StringName("%s_%s" % [action, _facing]))


## Keeps an action going the way it faces now; a turn changes the picture
## without starting the action again.
func keep_action(action: String) -> void:
	_picture.play(StringName("%s_%s" % [action, _facing]))


## Sends shockwaves along the floor from where its fists land, towards
## `way` and either side of it.
func slam(way: Vector3) -> void:
	for angle in WAVE_ANGLES:
		var wave := SHOCKWAVE.instantiate() as Shockwave
		wave.direction = way.rotated(Vector3.UP, deg_to_rad(angle))
		wave.position = position + way
		add_sibling(wave)


## Strikes every hero in the Sweep's arc now, and says how many it hit.
func sweep() -> int:
	return _sweep.strike()


## Calls two blobs to its aid, one on each side.
func summon() -> void:
	for side: float in [-1.0, 1.0]:
		var blob := BLOB.instantiate() as Node3D
		blob.position = position + Vector3(side * 2.0, 0.0, 1.0)
		add_sibling(blob)


# A hit takes 1 health, 2 while it staggers. No hit throws it back or stops
# what it is doing: it has no Hurt state. Its last hit sends it to Fall.
func _on_hit(damage: int, _from: Vector3) -> void:
	if health <= 0:
		return
	health = maxi(health - damage * (2 if staggered else 1), 0)
	create_tween().tween_method(flash, 1.0, 0.0, FLASH_TIME)
	Events.boss_hurt.emit(health, MOST_HEALTH)
	if health == 0:
		_machine.transition_to(&"Fall")
```

**Why it works:** FlashSprite extends AnimatedSprite3D, so the Picture is
still the same sprite, with one more job: it keeps its own material and
hands it the frame it shows. Each foe reaches its Picture with `$Picture`,
inside its own scene, and calls `flash()` and `play_action()` on it. The
`FlashSprite` type on `_picture` makes Godot check, as the foe starts,
that the Picture really has the script. The hero's and the archer's dolls
flash every layer themselves, so they keep their own code.

**Checkpoint:**

1. Choose **Search > Find in Files...** (**Ctrl+Shift+F**), search for
   `"../` in the whole project and press **Find...**: no matches. No
   script reaches out of its scene by its parent.
2. Make sure **Main Run Args** is empty (step 23), open
   `scenes/dungeon.tscn` and press **F6**: step 22's hall with its foes.
   Hit the blob and the bat: each flashes white for a moment, as before.

   ![The hall at the moment of the hits: the blob on the floor and the bat in the air both drawn white](../../docs/img/10/step-29-game.png)

**If it goes wrong:** *the game stops as the hall opens, on the blob's
`_picture` line, with "Trying to assign value of type 'AnimatedSprite3D'
to a variable of type 'flash_sprite.gd'":* the blob's Picture has no
script. Open `scenes/blob.tscn`, select `Picture` and drag
`scripts/flash_sprite.gd` onto it, as in step 2; check the bat's and the
Warden's too. In a test run with the script taken off the blob's Picture,
that error came, and the blob's tests failed.

**Solution:** [solutions/step-29/](solutions/step-29/)

### Step 30: A Theme of your own

**Goal:** give the HUD a Theme of its own, with a type variation for each
of its parts, that still follows the text size option.

**How a Control finds its look.** Every colour, font, size and style a
Control draws with is a theme item, which it looks for in order: in its
own theme, then in the theme of each Control above it, then in the
project's theme, then in Godot's own. In each theme it looks first under
its **type variation**, then under its type. A type variation is a new
type name built on a Godot type: `Count` is a Label with a gold
`font_color`, and anything Count doesn't set, it takes from Label. So the
HUD theme holds only what is the HUD's own. Once the UI kit is the
project's theme, the font, the shadow and the text size come from there,
and large text, which changes the kit's size, reaches the HUD too.

**Nodes and settings:**

1. **The project's theme.** Choose **Project > Project Settings**, turn
   on **Advanced Settings**, and under **GUI > Theme** set **Custom** to
   `res://assets/ui/ui_kit.tres`.

   ![Project Settings with Advanced Settings on, at GUI > Theme: Custom boxed, set to res://assets/ui/ui_kit.tres](../../docs/img/10/step-30-settings.png)

2. **The HUD's theme.** In the FileSystem dock right-click `scenes`,
   choose **Create New > Resource...**, pick **Theme** and save it as
   `hud_theme.tres`. Double-click it: the Theme editor opens at the
   bottom. Make each type in the table:
   - Click the **+** beside **Type**, type the name and confirm.
   - Open the type's last tab (its settings), type the Godot type into
     **Base Type** and press **Enter**.
   - On the item tabs, click the **+** beside an item to give the type
     its own value, then set it. For a style, click its empty slot,
     choose **New StyleBoxTexture** and click it open in the Inspector.

   | Type | Base Type | Items |
   | --- | --- | --- |
   | `HeartRow` | HBoxContainer | Constants: **separation** 1 |
   | `Count` | Label | Colors: **font_color** `fcf178` |
   | `BossName` | Label | Colors: **font_color** `f27e73` |
   | `FloorBanner` | PanelContainer | StyleBoxes: **panel**, a StyleBoxTexture: **Texture** `assets/ui/hud_banner.png`, **Texture Margins** left 8, top 5, right 8, bottom 5, **Content Margins** top 3, bottom 3 |
   | `BossMeter` | ProgressBar | StyleBoxes: **background** and **fill**, each a StyleBoxTexture: **Texture** `assets/ui/hud_bar.png`, **Sub-Region > Rect** (0, 0, 16, 8) for the background and (16, 0, 16, 8) for the fill, **Texture Margins** left 3, top 2, right 3, bottom 2 |

   Leave the theme's own **Default Font** and **Default Font Size**
   empty: those come from the UI kit.

   ![The Theme editor with hud_theme.tres at the type Count: Count boxed in the Type list, and font_color, set to a pale gold, boxed on its Colors tab](../../docs/img/10/step-30.png)

   ![The same type on its last tab: Base Type Label boxed](../../docs/img/10/step-30-base.png)

3. **The HUD's nodes.** Open `scenes/hud.tscn`.
   - `Corner` and `BossBar`: **Theme** `scenes/hud_theme.tres`.
   - `Hearts`: **Theme Type Variation** HeartRow, and click the revert
     arrow by its **Theme Overrides > Constants > Separation**: the
     variation sets it now.
   - `Coins` and `Keys`: **Theme Type Variation** Count.
   - `Banner`: right-click it, choose **Change Type...** and pick
     **PanelContainer**, which sizes itself to its text, as a
     NinePatchRect can't. Set **Theme** `scenes/hud_theme.tres`, **Theme
     Type Variation** FloorBanner and **Custom Minimum Size** (192, 0).
     Then move it low in the view, above the boss bar: **Layout > Anchors
     Preset** Center Bottom, **Size** (192, 20), **Position** (64, 120).
     Large text makes the corner wider, and at the top of the view it
     would run under the banner.
   - `Name`: **Theme Type Variation** BossName.
   - `Meter`: right-click it, choose **Change Type...** and pick
     **ProgressBar**. A TextureProgressBar draws its own textures and has
     nothing a theme can set; a ProgressBar draws the theme's
     **background** and **fill** styles. Set **Theme Type Variation**
     BossMeter and turn **Show Percentage** off. Keep its **Custom
     Minimum Size** (0, 8) and **Max Value** 24.

   ![hud.tscn with Coins selected: Coins boxed in the Scene dock, and Theme Type Variation Count boxed in the Inspector](../../docs/img/10/step-30-node.png)

4. **The script.** In `scripts/hud.gd` the banner is a PanelContainer
   now: replace the script with the block below.

**Code:** `scripts/hud.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The heads-up display, drawn over the 3D view: the hero's hearts at the top
## left, in halves, and under them the coins and keys they carry; the map in
## the top right; a banner with the floor's name as a floor starts; and a
## boss's bar along the bottom while it is awake. A heart that loses a half
## gives a shake. Its look is in its own theme, scenes/hud_theme.tres: a type
## variation for each part. What that theme leaves out, the font and its
## size, comes from the UI kit, the project's theme, so large text reaches
## the HUD too.

const ICONS := preload("res://assets/ui/hud_icons.png")
## Where the three hearts are on hud_icons.png (hud_icons.json lists them).
const FULL_REGION := Rect2(0, 0, 16, 16)
const HALF_REGION := Rect2(16, 0, 16, 16)
const EMPTY_REGION := Rect2(32, 0, 16, 16)
## How far a shaken heart goes each way, in pixels, and how long each move
## takes.
const SHAKE: Array[float] = [3.0, -3.0, 2.0, -2.0, 0.0]
const SHAKE_STEP := 0.04
## How long the floor's banner stays up, then how long it takes to fade.
const BANNER_TIME := 2.5
const BANNER_FADE := 0.5

# One picture of each heart, shared by all three, by how many halves it
# holds: none, one or two.
var _pictures: Array[AtlasTexture] = [_icon(EMPTY_REGION), _icon(HALF_REGION), _icon(FULL_REGION)]
# How many halves the hearts showed last time, to find the one that lost one.
var _shown := 0
# The banner's fade, stopped if the next floor comes first.
var _banner_tween: Tween

@onready var _hearts: HBoxContainer = $Corner/Hearts
@onready var _coins: Label = $Corner/Pockets/Coins
@onready var _keys: Label = $Corner/Pockets/Keys
@onready var _banner: PanelContainer = $Banner
@onready var _banner_text: Label = $Banner/Text
@onready var _boss_bar: Control = $BossBar
@onready var _boss_name: Label = $BossBar/Name
@onready var _boss_meter: Range = $BossBar/Meter


func _ready() -> void:
	# A heart for every two halves, made here rather than drawn in the scene.
	for halves in range(0, Game.MAX_HEARTS, 2):
		var heart := TextureRect.new()
		heart.mouse_filter = Control.MOUSE_FILTER_IGNORE
		# The offset transform moves a control after its container has placed
		# it, so a shake never fights the row's layout.
		heart.offset_transform_enabled = true
		_hearts.add_child(heart)
	_shown = Game.hearts()
	Game.changed.connect(_show)
	_show()
	# A run with a seed is on a floor of the dungeon: name it. The banner shows
	# in the editor, to lay it out; a run without a seed hides it.
	Game.floor_changed.connect(_show_floor)
	if Game.seed_text() != "":
		_show_floor()
	else:
		_banner.hide()
	# A boss's bar, from the bus: no node path to the boss.
	Events.boss_woke.connect(_on_boss_woke)
	Events.boss_hurt.connect(_on_boss_hurt)


# Called whenever the hearts, coins or keys change.
func _show() -> void:
	var halves := Game.hearts()
	for i in _hearts.get_child_count():
		var heart := _hearts.get_child(i) as TextureRect
		# Heart i holds halves 2i + 1 and 2i + 2: it is full, half or empty.
		var now := _fill(i, halves)
		heart.texture = _pictures[now]
		if now < _fill(i, _shown):
			_shake(heart)
	_shown = halves
	_coins.text = str(Game.coins())
	_keys.text = str(Game.keys())


# Shows the floor's number and name on the banner for a moment, then fades
# it away.
func _show_floor() -> void:
	_banner_text.text = "Floor %d: %s" % [Game.floor_number(), Game.floor_name(Game.floor_number())]
	_banner.modulate.a = 1.0
	_banner.show()
	if _banner_tween:
		_banner_tween.kill()
	_banner_tween = create_tween()
	_banner_tween.tween_interval(BANNER_TIME)
	_banner_tween.tween_property(_banner, ^"modulate:a", 0.0, BANNER_FADE)
	_banner_tween.tween_callback(_banner.hide)


# A boss woke: its bar shows its name and health.
func _on_boss_woke(boss_name: String, health: int, most: int) -> void:
	_boss_name.text = boss_name
	_on_boss_hurt(health, most)
	_boss_bar.show()


# The bar follows the boss's health, and goes when it is gone.
func _on_boss_hurt(health: int, most: int) -> void:
	_boss_meter.max_value = most
	_boss_meter.value = health
	if health == 0:
		_boss_bar.hide()


# How many of its two halves heart i holds with this many halves in all.
static func _fill(i: int, halves: int) -> int:
	return clampi(halves - 2 * i, 0, 2)


func _shake(heart: Control) -> void:
	var tween := heart.create_tween()
	for x in SHAKE:
		tween.tween_property(heart, ^"offset_transform_position", Vector2(x, 0.0), SHAKE_STEP)


# A picture cut from the icon sheet: an AtlasTexture of its region.
static func _icon(region: Rect2) -> AtlasTexture:
	var icon := AtlasTexture.new()
	icon.atlas = ICONS
	icon.region = region
	return icon
```

**Why it works:** each HUD node names its variation, and its theme, the
HUD theme, holds that variation's few items. The coin count's gold comes
from Count; its font, size and shadow aren't in the HUD theme, so Godot
goes on to the project's theme, the UI kit, and finds them under Label,
Count's base type. Large text sets the kit's **Default Font Size** to 20,
and every Control that takes its size from the kit, the HUD's labels now
included, redraws at the new size. A PanelContainer is as big as its
child plus the style's margins, so the banner grows with its text.

**Checkpoint:** press **F5**, choose **New Game**, a slot, **Done** and
the seed `MOSS`.

1. The coin and key counts are gold, and the floor's banner shows low in
   the view, above where the boss bar goes.

   ![The HUD over the start room: gold counts 47 and 1 beside the coin and key, the banner "Floor 1: The Cellars" low in the view, and the Warden's bar along the bottom with its name in red](../../docs/img/10/step-30-game.png)

2. Press **Esc** and choose **Options**, then turn **Large text** on:
   behind the menu the counts double in size at once. Choose **Return to
   Title** and start a New Game with `MOSS` again: the banner's text is
   twice the size too, the banner is taller, and nothing runs under it.

   ![The same with Large text on: the counts, the banner's text and the Warden's name twice the size, the banner grown taller, and the corner clear of it](../../docs/img/10/step-30-game-large.png)

3. Turn **Large text** off again: the HUD goes back to its small size.

**If it goes wrong:** *the HUD's text is in a plain font, larger than
before and with no shadow, and Large text doesn't change it:* the
project's theme isn't set. Check **Project Settings > GUI > Theme >
Custom** (with **Advanced Settings** on). In a test run without it, the
coin count drew in Godot's own font at 16 px, with no shadow, and stayed
16 px with Large text on.

**Solution:** [solutions/step-30/](solutions/step-30/)

### Step 31: Audio buses

**Goal:** route the game's sounds through buses of their own: the
dungeon's sounds through a reverb, the menus' sounds dry, and the music
turned down under the Warden's roar.

**How buses work.** Every player sends its sound to a bus, and every bus
sends on to another until it reaches Master. A bus has a volume and a
rack of effects, which change everything that passes through it. So far
the game has Music and SFX, each with a slider in the options. Three
more buses sit behind SFX, so its slider still turns them all down:

```text
Master
  Music      a Compressor that listens to Roar
  SFX        the win, lose and stairs sounds
    UI       the menus' sounds, dry
    Dungeon  a Reverb: every sound in the rooms
      Roar   the Warden's roar
```

**Nodes and settings:**

1. **The buses.** Open the **Audio** panel at the bottom of the editor.
   Click **Add Bus** three times and name the new buses `UI`, `Dungeon`
   and `Roar`, in that order: a bus can only send to a bus on its left.
   At the bottom of each, choose where it sends: `UI` to SFX, `Dungeon`
   to SFX, `Roar` to Dungeon.
2. **The reverb.** On `Dungeon`, click **Add Effect** and choose
   **Reverb**. Click it, and in the Inspector set **Room Size** 0.5,
   **Damping** 0.6 and **Wet** 0.2.
3. **The duck.** On `Music`, click **Add Effect** and choose
   **Compressor**. Set **Threshold** -24, **Ratio** 4, **Attack µs**
   20000, **Release ms** 300 and **Sidechain** Roar. The panel saves the
   layout as you go, in `shell/default_bus_layout.tres`.

   ![The Audio panel under warden.tscn: the buses Master, Music with a Compressor, SFX, UI, Dungeon with a Reverb, and Roar; UI and Dungeon send to SFX, and Roar to Dungeon](../../docs/img/10/step-31.png)

4. **The dungeon's sounds.** Set **Bus** to Dungeon on every
   AudioStreamPlayer in these scenes: `Voice` in `blob.tscn`, `bat.tscn`,
   `archer.tscn` and `warden.tscn`, and the players in `hero.tscn`,
   `pot.tscn`, `chest.tscn`, `bars.tscn` and `door.tscn` (two, under
   `Lock`). Leave the dungeon scene's own `LoseSound`, `WinSound` and
   `StairsSound` on SFX: they belong to the run, not to a room.
5. **The menus' sounds.** Set **Bus** to UI on the AudioStreamPlayer in
   `shell/toast.tscn`, `shell/keyboard.tscn` and
   `shell/focus_cursor.tscn`.
6. **The roar.** Open `scenes/warden.tscn` and add an
   **AudioStreamPlayer** named `Roar` to `Warden`: **Stream**
   `assets/audio/sfx_roar.wav`, **Bus** Roar.

   ![warden.tscn with Roar selected: Roar boxed in the Scene dock, and its Stream, sfx_roar.wav, and Bus, Roar, boxed in the Inspector, over the Audio panel](../../docs/img/10/step-31-roar.png)

7. **Scripts.** Replace `scripts/warden.gd`,
   `scripts/warden_states/idle.gd`, `scripts/warden_states/summon.gd` and
   `scripts/pickup.gd` with the blocks below.

**Code:** `scripts/warden.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Warden
extends Foe
## The Warden, the stone guardian of the Ember Vault's arena, and the run's
## last foe. Its Machine walks it at the nearest hero and picks an attack by
## its phase: the slam alone at first, then the sweep too, and the summon
## as well in its last third. After each slam it staggers, and hits then do
## double. It tells the bus when it wakes and each time it is hurt, for the
## boss bar and the music. What every foe does is in Foe.

const SHOCKWAVE := preload("res://scenes/shockwave.tscn")
const BLOB := preload("res://scenes/blob.tscn")
## Its name on the boss bar.
const NAME := "The Warden"
## Full health: the hits it takes to fall.
const MOST_HEALTH := 24
## Phase 2 starts at this much health left, and phase 3 at this.
const PHASE_2 := 16
const PHASE_3 := 8
## The attacks each phase takes turns with, by the names of their states,
## phase 1 first.
const ATTACKS: Array[Array] = [[&"Slam"], [&"Slam", &"Sweep"], [&"Slam", &"Sweep", &"Summon"]]
## The shockwaves' ways, in degrees either side of the way to the hero.
const WAVE_ANGLES: Array[float] = [-30.0, 0.0, 30.0]

## How fast it walks, in metres a second.
@export var walk_speed := 1.2
## How near a hero must come to wake it, and how near it walks before it
## attacks, in metres.
@export var sight := 5.0
@export var reach := 3.0

## True while it staggers: hits then do double.
var staggered := false

# How many attacks it has made, to take turns.
var _turn := 0
# The way it faces: "down" towards the camera, "up" away.
var _facing := "down"

@onready var _picture: FlashSprite = $Picture
@onready var _sweep: Hitbox = $Sweep
@onready var _roar: AudioStreamPlayer = $Roar


## Its phase, 1 to 3, by how much health it has left.
func phase() -> int:
	if health > PHASE_2:
		return 1
	if health > PHASE_3:
		return 2
	return 3


## The next attack, by the name of its state: the phase's attacks in turn.
func next_attack() -> StringName:
	var attacks: Array = ATTACKS[phase() - 1]
	var attack: StringName = attacks[_turn % attacks.size()]
	_turn += 1
	return attack


## Turns towards the camera or away, as the sheet has it; the Sweep turns
## to the way itself.
func face(way: Vector3) -> void:
	if absf(way.z) > 0.01:
		_facing = "up" if way.z < 0.0 else "down"
	_sweep.rotation.y = atan2(way.x, way.z)


## Roars, on a bus of its own: the music's compressor listens to that bus
## and ducks under the roar.
func roar() -> void:
	_roar.play()


func flash(amount: float) -> void:
	_picture.flash(amount)


## Shows an action the way it faces, from its first frame, and returns how
## long it takes, in seconds.
func show_action(action: String) -> float:
	return _picture.play_action(StringName("%s_%s" % [action, _facing]))


## Keeps an action going the way it faces now; a turn changes the picture
## without starting the action again.
func keep_action(action: String) -> void:
	_picture.play(StringName("%s_%s" % [action, _facing]))


## Sends shockwaves along the floor from where its fists land, towards
## `way` and either side of it.
func slam(way: Vector3) -> void:
	for angle in WAVE_ANGLES:
		var wave := SHOCKWAVE.instantiate() as Shockwave
		wave.direction = way.rotated(Vector3.UP, deg_to_rad(angle))
		wave.position = position + way
		add_sibling(wave)


## Strikes every hero in the Sweep's arc now, and says how many it hit.
func sweep() -> int:
	return _sweep.strike()


## Calls two blobs to its aid, one on each side.
func summon() -> void:
	for side: float in [-1.0, 1.0]:
		var blob := BLOB.instantiate() as Node3D
		blob.position = position + Vector3(side * 2.0, 0.0, 1.0)
		add_sibling(blob)


# A hit takes 1 health, 2 while it staggers. No hit throws it back or stops
# what it is doing: it has no Hurt state. Its last hit sends it to Fall.
func _on_hit(damage: int, _from: Vector3) -> void:
	if health <= 0:
		return
	health = maxi(health - damage * (2 if staggered else 1), 0)
	create_tween().tween_method(flash, 1.0, 0.0, FLASH_TIME)
	Events.boss_hurt.emit(health, MOST_HEALTH)
	if health == 0:
		_machine.transition_to(&"Fall")
```

`scripts/warden_states/idle.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends WardenState
## Still in the arena until a hero comes within sight, once it has had a
## moment to stir: a hero coming in has time to step clear of the door.
## Waking, it roars and tells the bus.

## How long it stirs before it can notice a hero, in seconds.
const STIR := 1.0


func enter(_previous: StringName) -> void:
	warden.stop()
	warden.show_action("idle")


func physics_update(_delta: float) -> void:
	if machine.time_in_state < STIR:
		return
	var hero := warden.nearest_hero()
	if hero != null and warden.distance_to(hero) < warden.sight:
		machine.transition_to(&"Walk")


func exit() -> void:
	warden.roar()
	Events.boss_woke.emit(Warden.NAME, warden.health, Warden.MOST_HEALTH)
```

`scripts/warden_states/summon.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends WardenState
## Arms raised and its core flaring: two blobs come to its aid.

## When the blobs come, as the core flares, in seconds.
const CALL_AT := 0.54

var _length := 0.0
var _called := false


func enter(_previous: StringName) -> void:
	warden.stop()
	_length = warden.show_action("summon")
	_called = false
	warden.roar()


func physics_update(_delta: float) -> void:
	if not _called and machine.time_in_state >= CALL_AT:
		_called = true
		warden.summon()
	if machine.time_in_state >= _length:
		machine.transition_to(&"Walk")
```

`scripts/pickup.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Pickup
extends Area3D
## A coin, a heart or a key on the floor, bobbing. The first hero to touch
## it takes it: its coins, half hearts and keys go to the Game, its sound
## plays, and it is gone.

## A hero took it.
signal taken

## What it gives: coins, half hearts and keys.
@export var coins := 0
@export var hearts := 0
@export var keys := 0
## What it sounds like, taken.
@export var sound: AudioStream

@onready var _picture: Sprite3D = $Picture


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	# Up and down, for ever, so it catches the eye.
	var bob := create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	bob.tween_property(_picture, ^"position:y", _picture.position.y + 0.15, 0.5)
	bob.tween_property(_picture, ^"position:y", _picture.position.y, 0.5)


func _on_body_entered(body: Node3D) -> void:
	# Two heroes on the same frame: the first takes it.
	if not body.is_in_group(&"heroes") or is_queued_for_deletion():
		return
	Game.add_coins(coins)
	Game.add_hearts(hearts)
	Game.add_keys(keys)
	taken.emit()
	# The sound plays from a player of its own, left behind, which frees
	# itself when done: the pickup is gone at once.
	var voice := AudioStreamPlayer.new()
	voice.stream = sound
	voice.bus = &"Dungeon"
	voice.finished.connect(voice.queue_free)
	add_sibling(voice)
	voice.play()
	queue_free()
```

**Why it works:** a compressor turns a sound down when a signal goes over
its threshold. With a sidechain, the signal it watches is another bus:
the music is left alone until something plays on Roar, then drops, and
comes back over the release time. The roar has a player and a bus of its
own so that only it does this, not every slam and step. Roar sends into
Dungeon, so the roar still gets the room's reverb, and Dungeon and UI
send into SFX, so the options' slider needs no change.

**Checkpoint:** press **F5** and play with the sound on.

1. On the title and in the menus, the move and confirm sounds are dry.
   In the dungeon, a swing, a pot breaking and a door's lock ring a
   little: the reverb.
2. With the Audio panel open while the game runs, the meters of Dungeon
   and SFX move with each sound in a room, and UI's only in the menus.
3. Play seed `MOSS` to the Warden (or set the dungeon up as step 27's
   checkpoint does). As it wakes and roars, the music dips and comes
   back; it dips again each time it calls its blobs.

   ![The Warden awake in the arena, the hero by a brazier, the floor's banner and the boss bar full](../../docs/img/10/step-31-game.png)

**If it goes wrong:** *the music doesn't dip under the roar, or sounds
flat and quiet all the time:* the Compressor's **Sidechain** is empty, so
it listens to the music itself. Set it to Roar. In a test run with it
empty, a steady tone on Music came out the same with and without the
roar (-31.7 dB and -31.8 dB); with it set, the dungeon's music fell from
-9.6 dB to -21.1 dB under the roar.

**Solution:** [solutions/step-31/](solutions/step-31/)

### Step 32: Autosave and rolling backups

**Goal:** save the run by itself at every cleared room and every
staircase, and keep three backups of each slot, so one bad file never
costs the run.

**Nodes and settings:** none; this step is two scripts.

1. Replace `shell/saves.gd` with the first block of code below. It is
   the shell's script, changed in three places: the `BACKUPS` list,
   `_roll_backups()`, and `_good_save()`, which now tries each backup.

   ![saves.gd in the script editor at _good_save and _roll_backups, with the file boxed in the FileSystem dock](../../docs/img/10/step-32.png)

2. Replace `scripts/dungeon.gd` with the second.

**Code:** `shell/saves.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## The three save slots, user://saves/slot_1.json to slot_3.json, and the run
## being played. A save is written to slot_N.json.tmp first and then renamed
## over slot_N.json, and the good save it replaces is kept as slot_N.json.bak.
## The backups roll: the .bak before it becomes .bak2, and that one .bak3. A
## crash while writing never leaves a half-written save, and a slot whose
## main file is missing or broken loads the newest backup that is good. An
## autoload, reached as Saves.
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
## The backups kept of each slot's file, newest first.
const BACKUPS: Array[String] = [".bak", ".bak2", ".bak3"]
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
	# Only a good save becomes a backup; a broken one is just replaced.
	if not _read(path).is_empty():
		_roll_backups(path)
	return DirAccess.rename_absolute(path + ".tmp", path)


## Loads a slot, from its newest good backup if the main file is missing or
## broken. Returns false, and changes nothing, if none is good.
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


# A slot's save: its main file, or if that is missing or broken the newest
# backup that is good, or an empty Dictionary if none is.
func _good_save(n: int) -> Dictionary:
	var data := _read(slot_path(n))
	for backup in BACKUPS:
		if not data.is_empty():
			break
		data = _read(slot_path(n) + backup)
	return data


# Makes room for a new backup: each one moves down a place, oldest first, the
# last dropping out, and the file at `path` becomes the newest.
func _roll_backups(path: String) -> void:
	for i in range(BACKUPS.size() - 1, 0, -1):
		if FileAccess.file_exists(path + BACKUPS[i - 1]):
			DirAccess.rename_absolute(path + BACKUPS[i - 1], path + BACKUPS[i])
	DirAccess.rename_absolute(path, path + BACKUPS[0])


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

`scripts/dungeon.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The dungeon: the scene the game plays in. It draws its 3D at the menus'
## pixel size, so the blocks are pixel art like everything else. The hero
## starts where the save says, and a save records where they stand. A run
## with a seed builds the room the hero is in from the floor's plan, one
## room at a time, and the next when they walk out of a door; the stairs
## take them down to the next floor, and on the last the Warden waits in its
## arena, with music of its own. The Warden's fall wins the run, and a hero
## out of hearts loses it; either way the end screen shows the run's
## numbers. The run's time counts while the dungeon runs.

## What the key room and the chest room hold.
const KEY_SCENE := preload("res://scenes/key.tscn")
const CHEST_SCENE := preload("res://scenes/chest.tscn")
## The stairs down, in the middle of the stairs room on every floor but the
## last.
const STAIRS_SCENE := preload("res://scenes/stairs.tscn")
## The last floor's stairs room is the Warden's arena: the plain base room,
## with nothing in the Warden's way.
const ARENA := "res://scenes/room.tscn"
const WARDEN_SCENE := preload("res://scenes/warden.tscn")
const BOSS_MUSIC := preload("res://assets/audio/music_boss.wav")
## The run's numbers, under the end screen's message.
const RUN_NUMBERS := preload("res://scenes/run_numbers.tscn")
## How many coins a chest holds, least and most.
const CHEST_COINS := Vector2i(8, 15)

# The floor's plan, in a run with a seed.
var _plan: FloorPlan
# Where a run starts, the hero's spot in the scene: a new floor starts there.
var _start_spot := Vector3.ZERO
# The floor's own music, to come back to after the Warden.
var _floor_music: AudioStream
# The run is won or lost: nothing saves by itself after that, so Continue
# never comes back to a run that is over.
var _ended := false

@onready var _hero: Hero = $Hero
@onready var _camera: FollowCamera = $Camera
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _end_screen: EndScreen = $EndScreen
@onready var _lose_sound: AudioStreamPlayer = $LoseSound
@onready var _win_sound: AudioStreamPlayer = $WinSound
@onready var _stairs_sound: AudioStreamPlayer = $StairsSound
@onready var _music: AudioStreamPlayer = $Music


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	_hero.fell.connect(_on_hero_fell)
	_start_spot = _hero.position
	_floor_music = _music.stream
	Events.boss_woke.connect(_on_boss_woke)
	if Game.seed_text() != "":
		_plan = Game.floor_plan(Game.floor_number())
		print("Floor %d of seed %s:\n%s" % [Game.floor_number(), Game.seed_text(), _plan])
		# The scene's own foes are for a run without a seed.
		for child in get_children():
			if child.is_in_group(&"foes"):
				child.free()
		_build_room()
		Events.foe_fell.connect(_on_foe_fell)
		# The pause menu shows the seed as it was typed, to share the run.
		_pause_menu.footer = "Seed: %s" % Game.seed_text()
	# A new run leaves the hero where the scene has them; Continue puts them
	# back where they were.
	if Game.has_spot():
		_hero.place(Game.spot(), Game.heading())
		# The camera looked at the scene's spot in its own _ready; look at the
		# hero's at once instead of gliding there.
		_camera.jump()
	print("Dungeon Dash ready: slot %d, floor %d, %d half hearts, %d coins, %d keys" % [
			Saves.slot, Game.floor_number(), Game.hearts(), Game.coins(), Game.keys()])
	get_window().size_changed.connect(_fit_pixels)
	_fit_pixels()


# Paused, the dungeon doesn't process, so the time stops with it.
func _process(delta: float) -> void:
	Game.add_time(delta)


# A run with a seed: the room the hero is in comes from the floor's plan, its
# template with only the doors that lead to rooms, in place of the room
# before, in the floor's blocks. A fight room or the key room gets its foes
# until it is cleared; the key room holds the key, the chest room the chest
# and the stairs room the stairs, or on the last floor the Warden; the door
# to the stairs is locked until a key opens it. The scene's own room is for
# a run without a seed.
func _build_room() -> Room:
	var at := Game.room()
	var path := ARENA if _is_arena(at) else _plan.templates[at]
	var room := (load(path) as PackedScene).instantiate() as Room
	room.open_doors = _plan.doors[at]
	room.palette = Game.palette(Game.floor_number())
	var old := $Room
	remove_child(old)
	old.free()
	room.name = "Room"
	add_child(room)
	move_child(room, 0)
	room.left.connect(_on_room_left)
	Game.set_seen(at)
	var kind := _plan.kinds[at]
	if (kind == FloorPlan.Kind.FIGHT or kind == FloorPlan.Kind.KEY) and not Game.is_cleared(at):
		_fill(room, at)
	if kind == FloorPlan.Kind.KEY and not Game.is_looted(at):
		var key := KEY_SCENE.instantiate() as Pickup
		key.position = Room.MIDDLE
		key.taken.connect(Game.set_looted.bind(at))
		room.add_child(key)
	elif kind == FloorPlan.Kind.CHEST:
		var chest := CHEST_SCENE.instantiate() as Chest
		chest.position = Room.MIDDLE
		var rng := Game.rng_for(Game.floor_number(), "chest")
		chest.coins = rng.randi_range(CHEST_COINS.x, CHEST_COINS.y)
		chest.opened.connect(Game.set_looted.bind(at))
		room.add_child(chest)
		if Game.is_looted(at):
			chest.show_open()
	elif _is_arena(at):
		if not Game.is_cleared(at):
			_add_warden(room)
	elif kind == FloorPlan.Kind.STAIRS:
		_add_stairs(room)
	if at == _plan.lock_room and not Game.is_unlocked():
		var door := room.door_on(_plan.lock_side)
		door.lock()
		door.unlocked.connect(Game.set_unlocked)
	return room


# The stairs down: the stairs block in the floor under the room's middle,
# and the area over it that takes a hero down.
func _add_stairs(room: Room) -> void:
	room.put_block(Vector3i(floori(Room.MIDDLE.x), -1, floori(Room.MIDDLE.z)), "stairs")
	var stairs := STAIRS_SCENE.instantiate() as Area3D
	stairs.position = Room.MIDDLE
	stairs.body_entered.connect(_on_stairs_entered)
	room.add_child(stairs)


# True for the last floor's stairs room: the Warden's arena.
func _is_arena(at: Vector2i) -> bool:
	return _plan.kinds[at] == FloorPlan.Kind.STAIRS and Game.floor_number() == Game.LAST_FLOOR


# The Warden, a metre past the arena's middle, away from its one door, so a
# hero coming in has room.
func _add_warden(room: Room) -> void:
	var door := room.doors()[0]
	var warden := WARDEN_SCENE.instantiate() as Node3D
	warden.position = Room.MIDDLE + door.basis.z
	room.add_child(warden)


# Puts foes from the floor's table on the room's spawn points. The room has
# a generator of its own, so it holds the same foes whichever way the hero
# comes in.
func _fill(room: Room, at: Vector2i) -> void:
	var rng := Game.rng_for(Game.floor_number(), "enemies %d,%d" % [at.x, at.y])
	var spots := room.spawn_points()
	var foes := Game.foe_table(Game.floor_number()).roll(rng)
	for i in mini(foes.size(), spots.size()):
		var foe := foes[i].instantiate() as Node3D
		foe.position = spots[i]
		room.add_child(foe)


# The hero walked out of the door on `side`. The physics step that noticed
# is still running: change rooms once it is done.
func _on_room_left(side: Door.Side) -> void:
	_change_room.call_deferred(side)


# The room beyond the door on `side` takes this one's place. The hero stands
# just inside its door back, facing into the room, and the camera cuts to
# them.
func _change_room(side: Door.Side) -> void:
	Game.set_room(Game.room() + FloorPlan.STEPS[side])
	var room := _build_room()
	var door := room.door_on(((side + 2) % 4) as Door.Side)
	_hero.place(door.entry(), door.basis.z)
	_camera.jump()


# A hero stepped onto the stairs. As with a door, go down once the physics
# step that noticed is done.
func _on_stairs_entered(_body: Node3D) -> void:
	_go_down.call_deferred()


# Down to the next floor: its plan, its start room, and the hero where a run
# starts, with the camera cut to them.
func _go_down() -> void:
	_stairs_sound.play()
	Game.go_down()
	_plan = Game.floor_plan(Game.floor_number())
	print("Floor %d of seed %s:\n%s" % [Game.floor_number(), Game.seed_text(), _plan])
	_build_room()
	_hero.place(_start_spot, Vector3.BACK)
	_camera.jump()
	_autosave()


# A boss woke: its music plays.
func _on_boss_woke(_boss_name: String, _health: int, _most: int) -> void:
	_play_music(BOSS_MUSIC)


# Plays `stream` from its start, unless it is playing already.
func _play_music(stream: AudioStream) -> void:
	if _music.stream != stream:
		_music.stream = stream
		_music.play()


# A foe fell, and counts. If it was the Warden, the floor's music comes back
# and the run is won. If no other foe is left, the room is cleared, and
# stays so.
func _on_foe_fell(foe: Node3D) -> void:
	Game.add_felled()
	if foe is Warden:
		_play_music(_floor_music)
		_win()
	for other in get_tree().get_nodes_in_group(&"foes"):
		if other != foe and not other.is_queued_for_deletion():
			return
	Game.set_cleared(Game.room())
	_autosave()


# The window shows the 320x180 menus scaled up a whole number of times: 4 in
# a 1280x720 window, 6 at 1920x1080. Drawing the 3D at one over that keeps
# one 3D pixel the size of one menu pixel at any window size.
func _fit_pixels() -> void:
	var factor := get_window().get_stretch_transform().x.x
	get_viewport().scaling_3d_scale = 1.0 / factor


# Saves the run with the saving icon up, while it is still going: after a
# room is cleared, and at the foot of a staircase.
func _autosave() -> void:
	if not _ended:
		Saves.autosave()


# Just before a save: where the hero stands is where Continue will put them.
func _on_saving() -> void:
	Game.set_spot(_hero.position, _hero.heading())


# The Warden fell: the run is won. The end screen pauses the game, and the
# music with it; the fanfare plays on through the pause.
func _win() -> void:
	_ended = true
	Game.end_run(true)
	_win_sound.play()
	_end_screen.open("Victory", "The Warden falls, and the Ember Vault is still.", "",
			RUN_NUMBERS.instantiate())


# The hero is out of hearts: the run is lost. The end screen pauses the game,
# and the music with it; the sound plays on through the pause.
func _on_hero_fell() -> void:
	_ended = true
	Game.end_run(false)
	_lose_sound.play()
	_end_screen.open("Fallen", "The dungeon keeps you this time.", "",
			RUN_NUMBERS.instantiate())
```

**Why it works:** `save_run()` still writes `slot_1.json.tmp` and renames
it over `slot_1.json`. Just before, if the old file is good,
`_roll_backups()` moves each backup down a place, oldest first so
nothing is overwritten too soon: `.bak2` to `.bak3`, `.bak` to `.bak2`,
the file to `.bak`. `_good_save()` reads the file and then each backup
until one is good, so the title's Continue and the slot list use the
newest save that loads. The dungeon calls `_autosave()` where the run is
safe: the room is empty of foes, or the hero has just come down the
stairs. `_ended` stops it once the run is won or lost, so Continue never
comes back to a finished run.

**Checkpoint:** press **F5**, start a New Game with the seed `MOSS`.

1. Clear a fight room: as its last foe falls, "Saving... Do not turn
   off" shows in the corner for two seconds while you play on.

   ![The start room with the saving icon up in the bottom left corner: a spinning ember, Saving... Do not turn off](../../docs/img/10/step-32-game.png)

2. Clear three more rooms, then choose **Project > Open User Data
   Folder** in the editor and open `saves`: `slot_1.json`,
   `slot_1.json.bak`, `slot_1.json.bak2` and `slot_1.json.bak3`.
3. Quit the game. Open `slot_1.json` in a text editor, delete its first
   `{` and save it; do the same to `slot_1.json.bak`. Run the game:
   **Continue** still works, from two saves back.

**If it goes wrong:** *after the hero falls, Continue starts with that
room already cleared:* the game saved after the run ended. Check that
`_win()` and `_on_hero_fell()` set `_ended = true` and that
`_autosave()` tests it. In a test run without the check, a foe that fell
after the hero did saved the run a third time.

**Solution:** [solutions/step-32/](solutions/step-32/)

### Step 33: What a run's save holds

**Goal:** read what a run's save keeps, and make sure Continue builds the
floor the save was made on, or starts that floor again when the game's
floors have changed since.

**The save file:** this is `slot_2.json` for a run on the seed `MOSS`,
saved on floor 2 in the room south of the start, a second after the hero
walked in (a foe had already hit them once):

```json
{
	"name": "Moss run",
	"saved_at": "2026-12-13T12:52:55",
	"state": {
		"cleared": [],
		"coins": 12,
		"drops": 0,
		"felled": 0,
		"floor": 2,
		"heading": [
			0.0,
			1.0
		],
		"hearts": 2,
		"hurt": true,
		"keys": 1,
		"looted": [],
		"plan": 1542057070,
		"room": [
			2,
			3
		],
		"seed": 2685192083,
		"seed_text": "MOSS",
		"seen": [
			"2,2",
			"2,3"
		],
		"spot": [
			6.79069375991821,
			-0.0000126034719869494,
			1.91871786117554
		],
		"time": 1.03333333333333,
		"unlocked": false
	},
	"version": 1
}
```

| Key | What it holds | Why it is kept this way |
| --- | --- | --- |
| `version` | The save format, 1 | The shell counts a save from a later version as broken. |
| `name`, `saved_at` | The run's name and when it was saved | The slot list shows them. |
| `seed`, `seed_text` | The seed's number, and the seed as typed | The number makes every floor; the text shows in the pause menu. |
| `floor`, `room` | Floor 2, and the cell `[2, 3]` on its 5 x 5 grid | JSON has no `Vector2i`: it would write the text `"(2, 3)"`. |
| `plan` | The fingerprint of the floor's plan (this step) | Continue checks that the game still makes this floor. |
| `seen`, `cleared`, `looted` | Rooms as text, `"2,3"` | JSON keeps text exactly, and `in` finds it. |
| `unlocked` | The floor's locked door | False until a key opens it. |
| `hearts`, `coins`, `keys` | Half hearts, and the hero's pockets | Come along to the next floor. |
| `spot`, `heading` | Where the hero stands, and the way they face | The pause menu's Save and every autosave write them. |
| `drops` | How many drops the run has rolled | The next drop draws the same numbers after a reload. |
| `felled`, `time`, `hurt` | The run's numbers, and a hurt on this floor | The end screen and the Untouched achievement. |

The save never holds the floor's map. Continue makes the plan again from
the seed, and builds the room the save names. Each room puts its foes on
their spawn points from a generator of its own, so the same foes stand in
it every time, back at full health: Continue in a fight room starts that
fight again. Coins still lying on the floor are not saved either.

That works only while the game makes the same floor from the same seed.
Add a room template to `scenes/rooms/` and the templates list grows, so
the rooms pick their templates differently: in a test, one more template
left floor 2 of `MOSS` the same map, with other templates in its rooms.
A save made before such an update would put the hero inside a wall, or
in a room that is no longer there. So the save keeps a fingerprint of the
plan, and a floor that no longer matches starts again from its first room.

**Nodes and settings:** none; this step is two scripts.

1. Replace `scripts/game.gd` with the first block of code below. It
   gains a `"plan"` key in the defaults, `check_plan()`,
   `plan_fingerprint()` and `_start_floor()`, which `go_down()` now uses
   too; the comment on `SAVE_VERSION` says when to raise it.

   ![game.gd in the script editor at check_plan and plan_fingerprint, with the file boxed in the FileSystem dock](../../docs/img/10/step-33.png)

2. Replace `scripts/dungeon.gd` with the second. Its `_ready()` checks
   the plan before it builds the room, and a toast says so if the floor
   starts again.

**Code:** `scripts/game.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the run's seed, the
## floor and the room the hero is in, the rooms seen, cleared and looted,
## the hero's hearts, coins and keys, where they stand, how many drops the
## run has rolled, and the run's numbers: the foes felled, the time played,
## and whether the hero has been hurt on this floor. It also names the
## floors, makes the run's seeded generators and the plan of each floor,
## keeps the plan's fingerprint, so a save made on a floor this game no
## longer makes starts the floor again, and tells the bus what the
## achievements count. An autoload, reached as Game.

## The hearts, the coins or the keys went up or down. The HUD listens.
signal changed
## The hero moved to another room, or down to another floor. The map listens.
signal room_changed
## The run went down to the next floor. The floor's banner listens.
signal floor_changed

## The save format's version. Raise it when a key changes what it means: an
## older game then counts the newer save as broken instead of misreading it.
## A new key needs no raise, as a save without it loads with its default.
const SAVE_VERSION := 1
## Full health in half hearts: three hearts of two halves each.
const MAX_HEARTS := 6
## The room a floor starts in, on the floor's 5 x 5 grid of rooms: the middle.
const START_ROOM := [2, 2]
## The longest seed the keyboard takes: letters, digits and spaces.
const SEED_LENGTH := 12
## The room templates: every scene in this folder is a room a floor can use.
const ROOMS_DIR := "res://scenes/rooms"
## Each floor's foes, floor 1 first.
const FOE_TABLES: Array[String] = ["res://data/foes/cellars.tres",
		"res://data/foes/flooded.tres", "res://data/foes/ember.tres"]
## The floors' names, and the set of blocks each is built from.
const FLOOR_NAMES: Array[String] = ["The Cellars", "The Flooded Halls", "The Ember Vault"]
const PALETTES: Array[String] = ["cellars", "flooded", "ember"]
## The deepest floor: its stairs room is the Warden's arena.
const LAST_FLOOR := 3
## The coins a run must end with for the Hoard achievement.
const HOARD := 100


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: no seed yet ("seed_text" is the seed as typed), floor 1, the
	# middle room, no rooms seen, cleared or looted, the locked door locked,
	# full hearts, empty pockets, the hero where the room puts them ("spot"
	# empty), facing the camera, no drops rolled yet, no foes felled, no time
	# played, not hurt, and no plan's fingerprint yet ("plan" 0).
	Saves.defaults = {"seed": 0, "seed_text": "", "floor": 1, "room": START_ROOM,
			"seen": [], "cleared": [], "looted": [], "unlocked": false,
			"hearts": MAX_HEARTS, "coins": 0, "keys": 0, "spot": [],
			"heading": [0.0, 1.0], "drops": 0, "felled": 0, "time": 0.0, "hurt": false,
			"plan": 0}
	# A seed to try a floor with: run the dungeon on its own (F6) with
	# "-- --seed=MOSS" in Project Settings > Editor > Run > Main Run Args.
	# New Game starts a run afresh, so the title's way never sees it.
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--seed="):
			set_seed_text(arg.trim_prefix("--seed="))


## The run's seed: the same seed, the same floors.
func run_seed() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("seed", 0))


## The seed as the player typed it, for the pause menu: "" until one is set.
## A run without a seed (a test, or the dungeon run on its own) plays the
## dungeon scene's own room.
func seed_text() -> String:
	return String(Saves.state.get("seed_text", ""))


## Sets the run's seed from what the player typed. Nothing at all picks a
## number at random, from the global generator: the one roll that should be
## different every time.
func set_seed_text(typed: String) -> void:
	var text := typed.strip_edges()
	if text == "":
		text = str(randi() % 1000000)
	Saves.state["seed_text"] = text
	Saves.state["seed"] = seed_from_text(text)


## The floor the hero is on: 1 the Cellars, 2 the Flooded Halls, 3 the Ember
## Vault.
func floor_number() -> int:
	return int(Saves.state.get("floor", 1))


## A floor's name, for its banner.
func floor_name(on_floor: int) -> String:
	return FLOOR_NAMES[clampi(on_floor, 1, LAST_FLOOR) - 1]


## The set of blocks a floor's rooms are built from: "cellars", "flooded" or
## "ember", as in the blocks' file names.
func palette(on_floor: int) -> String:
	return PALETTES[clampi(on_floor, 1, LAST_FLOOR) - 1]


## Takes the run down to the next floor, from its start, and not yet hurt
## there. Hearts, coins and keys come along. The bus hears that the run
## reached the floor, and if the floor left behind was got through unhurt.
func go_down() -> void:
	_leave_floor()
	Saves.state["floor"] = floor_number() + 1
	Saves.state["hurt"] = false
	_start_floor()
	Events.stat_added.emit(StringName("reached_floor_%d" % floor_number()), 1)
	floor_changed.emit()
	room_changed.emit()


## The room the hero is in, on the floor's 5 x 5 grid of rooms.
func room() -> Vector2i:
	var at: Array = Saves.state.get("room", START_ROOM)
	return Vector2i(int(at[0]), int(at[1]))


## Moves the hero to another room of the floor.
func set_room(at: Vector2i) -> void:
	Saves.state["room"] = [at.x, at.y]
	room_changed.emit()


## True if the hero has been in that room of the floor: the map shows it.
func is_seen(at: Vector2i) -> bool:
	return _cell_text(at) in (Saves.state.get("seen", []) as Array)


## Marks a room of the floor seen.
func set_seen(at: Vector2i) -> void:
	var seen: Array = Saves.state.get("seen", [])
	if not _cell_text(at) in seen:
		seen.append(_cell_text(at))
	Saves.state["seen"] = seen


## True if the hero has cleared that room of the floor: its foes stay gone.
func is_cleared(at: Vector2i) -> bool:
	return _cell_text(at) in (Saves.state.get("cleared", []) as Array)


## Marks a room of the floor cleared.
func set_cleared(at: Vector2i) -> void:
	var cleared: Array = Saves.state.get("cleared", [])
	if not _cell_text(at) in cleared:
		cleared.append(_cell_text(at))
	Saves.state["cleared"] = cleared


## True if that room's prize is taken: the key picked up, or the chest
## opened.
func is_looted(at: Vector2i) -> bool:
	return _cell_text(at) in (Saves.state.get("looted", []) as Array)


## Marks a room's prize taken.
func set_looted(at: Vector2i) -> void:
	var looted: Array = Saves.state.get("looted", [])
	if not _cell_text(at) in looted:
		looted.append(_cell_text(at))
	Saves.state["looted"] = looted


## True once the floor's locked door has been opened with a key.
func is_unlocked() -> bool:
	return bool(Saves.state.get("unlocked", false))


func set_unlocked() -> void:
	Saves.state["unlocked"] = true


## The hero's health in half hearts, 0 to MAX_HEARTS.
func hearts() -> int:
	return int(Saves.state.get("hearts", MAX_HEARTS))


## Heals the hero, or hurts them with a negative amount, in half hearts. It
## never goes below none or above full. A hurt is remembered for the floor.
func add_hearts(amount: int) -> void:
	Saves.state["hearts"] = clampi(hearts() + amount, 0, MAX_HEARTS)
	if amount < 0:
		Saves.state["hurt"] = true
	changed.emit()


func coins() -> int:
	return int(Saves.state.get("coins", 0))


## Adds coins, or takes some away with a negative amount, never below none.
func add_coins(amount: int) -> void:
	Saves.state["coins"] = maxi(coins() + amount, 0)
	changed.emit()


func keys() -> int:
	return int(Saves.state.get("keys", 0))


## Adds keys, or uses some with a negative amount, never below none.
func add_keys(amount: int) -> void:
	Saves.state["keys"] = maxi(keys() + amount, 0)
	changed.emit()


## How many foes the run has felled.
func felled() -> int:
	return int(Saves.state.get("felled", 0))


func add_felled() -> void:
	Saves.state["felled"] = felled() + 1


## How long the run has been played, in seconds: the dungeon adds each
## frame it runs, so the menus and the pause don't count.
func run_time() -> float:
	return float(Saves.state.get("time", 0.0))


func add_time(seconds: float) -> void:
	Saves.state["time"] = run_time() + seconds


## The run is over, won or lost: the bus hears what the achievements count.
## A win also gets the last floor through, and beats the Warden.
func end_run(won: bool) -> void:
	if won:
		_leave_floor()
		Events.stat_added.emit(&"wardens_felled", 1)
	if coins() >= HOARD:
		Events.stat_added.emit(&"hoards", 1)


## True if the save says where the hero stands; false for a new run, which
## starts where the room puts them.
func has_spot() -> bool:
	return (Saves.state.get("spot", []) as Array).size() == 3


## Where the hero stands, in metres.
func spot() -> Vector3:
	var at: Array = Saves.state.get("spot", [0, 0, 0])
	return Vector3(float(at[0]), float(at[1]), float(at[2]))


## The way the hero faces along the ground.
func heading() -> Vector3:
	var way: Array = Saves.state.get("heading", [0.0, 1.0])
	return Vector3(float(way[0]), 0.0, float(way[1]))


## Records where the hero stands and the way they face, so a save puts them
## back there.
func set_spot(at: Vector3, way: Vector3) -> void:
	Saves.state["spot"] = [at.x, at.y, at.z]
	Saves.state["heading"] = [way.x, way.z]


## A generator for one use ("layout", "enemies", "drops") on one floor: the
## same seed, floor and use always give the same numbers, and drawing from
## one use never moves another's.
func rng_for(on_floor: int, use: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_from_text("%d:%d:%s" % [run_seed(), on_floor, use])
	return rng


## True if the floor is the one the save was made on. The save keeps the
## fingerprint of the floor's plan; if this game makes a different plan from
## the same seed (an update added a room template, or changed how floors are
## laid out), the rooms the save names may not be there, so the floor starts
## again, and the hero keeps their hearts, coins and keys. A save from before
## fingerprints ("plan" 0) is taken as it is.
func check_plan() -> bool:
	var saved := int(Saves.state.get("plan", 0))
	var now := plan_fingerprint(floor_number())
	if saved == now or saved == 0:
		Saves.state["plan"] = now
		return true
	_start_floor()
	room_changed.emit()
	return false


## A floor's plan as one number, its fingerprint: the same rooms, doors,
## templates and locked door give the same number, and a change to any of
## them another. It is the plan written out as text and hashed as a seed's
## text is, so it is the same in every version of Godot.
func plan_fingerprint(on_floor: int) -> int:
	var plan := floor_plan(on_floor)
	var text := str(plan)
	for at in plan.templates:
		text += "\n%s %s" % [_cell_text(at), plan.templates[at]]
	text += "\nlock %s %d" % [_cell_text(plan.lock_room), plan.lock_side]
	return seed_from_text(text)


## The rooms of a floor, made from the run's seed: the "layout" stream walks
## them out and the "templates" stream picks each one's scene.
func floor_plan(on_floor: int) -> FloorPlan:
	return FloorPlan.make(rng_for(on_floor, "layout"), rng_for(on_floor, "templates"),
			room_templates())


## Every scene in ROOMS_DIR, in the order of their names, so a seed picks
## the same template on every computer.
func room_templates() -> PackedStringArray:
	var paths := PackedStringArray()
	for file in ResourceLoader.list_directory(ROOMS_DIR):
		if file.ends_with(".tscn"):
			paths.append(ROOMS_DIR.path_join(file))
	paths.sort()
	return paths


## The foes a floor's fight rooms are filled from.
func foe_table(on_floor: int) -> FoeTable:
	return load(FOE_TABLES[clampi(on_floor, 1, FOE_TABLES.size()) - 1]) as FoeTable


## A generator for the next drop. The save counts the run's drops, so its
## nth drop draws the same numbers every time, and a loaded run goes on
## where it was.
func next_drop_rng() -> RandomNumberGenerator:
	var count := int(Saves.state.get("drops", 0))
	Saves.state["drops"] = count + 1
	return rng_for(floor_number(), "drops %d" % count)


## The number a seed's text stands for, as game 09's: digits alone are that
## number; anything else is hashed in capitals, so "Moss" and "MOSS" are the
## same seed.
func seed_from_text(text: String) -> int:
	if text.is_valid_int():
		return text.to_int()
	# FNV-1a, 32 bits: a hash of our own, the same in every version of Godot,
	# and below 2^32, a number the JSON save keeps exactly.
	var number := 2166136261
	for byte in text.to_upper().to_utf8_buffer():
		number = ((number ^ byte) * 16777619) & 0xFFFFFFFF
	return number


# A room's cell as text, "3,2": a save keeps text exactly, where JSON would
# turn the numbers of a Vector2i into 3.0 and 2.0.
func _cell_text(at: Vector2i) -> String:
	return "%d,%d" % [at.x, at.y]


# The floor from its start: its first room, none of its rooms seen, cleared
# or looted, its locked door locked, the hero where a run starts, and the
# fingerprint of its plan for the save.
func _start_floor() -> void:
	Saves.state["room"] = START_ROOM.duplicate()
	for list: String in ["seen", "cleared", "looted", "spot"]:
		Saves.state[list] = []
	Saves.state["unlocked"] = false
	Saves.state["plan"] = plan_fingerprint(floor_number())


# The hero is leaving the floor, down the stairs or by beating the Warden:
# got through without a hurt, it counts for Untouched.
func _leave_floor() -> void:
	if not bool(Saves.state.get("hurt", false)):
		Events.stat_added.emit(&"untouched_floors", 1)
```

`scripts/dungeon.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The dungeon: the scene the game plays in. It draws its 3D at the menus'
## pixel size, so the blocks are pixel art like everything else. The hero
## starts where the save says, and a save records where they stand. A run
## with a seed builds the room the hero is in from the floor's plan, one
## room at a time, and the next when they walk out of a door; the stairs
## take them down to the next floor, and on the last the Warden waits in its
## arena, with music of its own. The Warden's fall wins the run, and a hero
## out of hearts loses it; either way the end screen shows the run's
## numbers. The run's time counts while the dungeon runs. A save made on a
## floor this game no longer makes starts that floor again, and says so.

## What the key room and the chest room hold.
const KEY_SCENE := preload("res://scenes/key.tscn")
const CHEST_SCENE := preload("res://scenes/chest.tscn")
## The stairs down, in the middle of the stairs room on every floor but the
## last.
const STAIRS_SCENE := preload("res://scenes/stairs.tscn")
## The last floor's stairs room is the Warden's arena: the plain base room,
## with nothing in the Warden's way.
const ARENA := "res://scenes/room.tscn"
const WARDEN_SCENE := preload("res://scenes/warden.tscn")
const BOSS_MUSIC := preload("res://assets/audio/music_boss.wav")
## The run's numbers, under the end screen's message.
const RUN_NUMBERS := preload("res://scenes/run_numbers.tscn")
## How many coins a chest holds, least and most.
const CHEST_COINS := Vector2i(8, 15)
## What the toast says when a save's floor has changed since it was made.
const FLOOR_CHANGED := "This floor has changed since the save: it starts again."

# The floor's plan, in a run with a seed.
var _plan: FloorPlan
# Where a run starts, the hero's spot in the scene: a new floor starts there.
var _start_spot := Vector3.ZERO
# The floor's own music, to come back to after the Warden.
var _floor_music: AudioStream
# The run is won or lost: nothing saves by itself after that, so Continue
# never comes back to a run that is over.
var _ended := false

@onready var _hero: Hero = $Hero
@onready var _camera: FollowCamera = $Camera
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _end_screen: EndScreen = $EndScreen
@onready var _lose_sound: AudioStreamPlayer = $LoseSound
@onready var _win_sound: AudioStreamPlayer = $WinSound
@onready var _stairs_sound: AudioStreamPlayer = $StairsSound
@onready var _music: AudioStreamPlayer = $Music


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	_hero.fell.connect(_on_hero_fell)
	_start_spot = _hero.position
	_floor_music = _music.stream
	Events.boss_woke.connect(_on_boss_woke)
	if Game.seed_text() != "":
		if not Game.check_plan():
			Toast.show_message(FLOOR_CHANGED)
		_plan = Game.floor_plan(Game.floor_number())
		print("Floor %d of seed %s:\n%s" % [Game.floor_number(), Game.seed_text(), _plan])
		# The scene's own foes are for a run without a seed.
		for child in get_children():
			if child.is_in_group(&"foes"):
				child.free()
		_build_room()
		Events.foe_fell.connect(_on_foe_fell)
		# The pause menu shows the seed as it was typed, to share the run.
		_pause_menu.footer = "Seed: %s" % Game.seed_text()
	# A new run leaves the hero where the scene has them; Continue puts them
	# back where they were.
	if Game.has_spot():
		_hero.place(Game.spot(), Game.heading())
		# The camera looked at the scene's spot in its own _ready; look at the
		# hero's at once instead of gliding there.
		_camera.jump()
	print("Dungeon Dash ready: slot %d, floor %d, %d half hearts, %d coins, %d keys" % [
			Saves.slot, Game.floor_number(), Game.hearts(), Game.coins(), Game.keys()])
	get_window().size_changed.connect(_fit_pixels)
	_fit_pixels()


# Paused, the dungeon doesn't process, so the time stops with it.
func _process(delta: float) -> void:
	Game.add_time(delta)


# A run with a seed: the room the hero is in comes from the floor's plan, its
# template with only the doors that lead to rooms, in place of the room
# before, in the floor's blocks. A fight room or the key room gets its foes
# until it is cleared; the key room holds the key, the chest room the chest
# and the stairs room the stairs, or on the last floor the Warden; the door
# to the stairs is locked until a key opens it. The scene's own room is for
# a run without a seed.
func _build_room() -> Room:
	var at := Game.room()
	var path := ARENA if _is_arena(at) else _plan.templates[at]
	var room := (load(path) as PackedScene).instantiate() as Room
	room.open_doors = _plan.doors[at]
	room.palette = Game.palette(Game.floor_number())
	var old := $Room
	remove_child(old)
	old.free()
	room.name = "Room"
	add_child(room)
	move_child(room, 0)
	room.left.connect(_on_room_left)
	Game.set_seen(at)
	var kind := _plan.kinds[at]
	if (kind == FloorPlan.Kind.FIGHT or kind == FloorPlan.Kind.KEY) and not Game.is_cleared(at):
		_fill(room, at)
	if kind == FloorPlan.Kind.KEY and not Game.is_looted(at):
		var key := KEY_SCENE.instantiate() as Pickup
		key.position = Room.MIDDLE
		key.taken.connect(Game.set_looted.bind(at))
		room.add_child(key)
	elif kind == FloorPlan.Kind.CHEST:
		var chest := CHEST_SCENE.instantiate() as Chest
		chest.position = Room.MIDDLE
		var rng := Game.rng_for(Game.floor_number(), "chest")
		chest.coins = rng.randi_range(CHEST_COINS.x, CHEST_COINS.y)
		chest.opened.connect(Game.set_looted.bind(at))
		room.add_child(chest)
		if Game.is_looted(at):
			chest.show_open()
	elif _is_arena(at):
		if not Game.is_cleared(at):
			_add_warden(room)
	elif kind == FloorPlan.Kind.STAIRS:
		_add_stairs(room)
	if at == _plan.lock_room and not Game.is_unlocked():
		var door := room.door_on(_plan.lock_side)
		door.lock()
		door.unlocked.connect(Game.set_unlocked)
	return room


# The stairs down: the stairs block in the floor under the room's middle,
# and the area over it that takes a hero down.
func _add_stairs(room: Room) -> void:
	room.put_block(Vector3i(floori(Room.MIDDLE.x), -1, floori(Room.MIDDLE.z)), "stairs")
	var stairs := STAIRS_SCENE.instantiate() as Area3D
	stairs.position = Room.MIDDLE
	stairs.body_entered.connect(_on_stairs_entered)
	room.add_child(stairs)


# True for the last floor's stairs room: the Warden's arena.
func _is_arena(at: Vector2i) -> bool:
	return _plan.kinds[at] == FloorPlan.Kind.STAIRS and Game.floor_number() == Game.LAST_FLOOR


# The Warden, a metre past the arena's middle, away from its one door, so a
# hero coming in has room.
func _add_warden(room: Room) -> void:
	var door := room.doors()[0]
	var warden := WARDEN_SCENE.instantiate() as Node3D
	warden.position = Room.MIDDLE + door.basis.z
	room.add_child(warden)


# Puts foes from the floor's table on the room's spawn points. The room has
# a generator of its own, so it holds the same foes whichever way the hero
# comes in.
func _fill(room: Room, at: Vector2i) -> void:
	var rng := Game.rng_for(Game.floor_number(), "enemies %d,%d" % [at.x, at.y])
	var spots := room.spawn_points()
	var foes := Game.foe_table(Game.floor_number()).roll(rng)
	for i in mini(foes.size(), spots.size()):
		var foe := foes[i].instantiate() as Node3D
		foe.position = spots[i]
		room.add_child(foe)


# The hero walked out of the door on `side`. The physics step that noticed
# is still running: change rooms once it is done.
func _on_room_left(side: Door.Side) -> void:
	_change_room.call_deferred(side)


# The room beyond the door on `side` takes this one's place. The hero stands
# just inside its door back, facing into the room, and the camera cuts to
# them.
func _change_room(side: Door.Side) -> void:
	Game.set_room(Game.room() + FloorPlan.STEPS[side])
	var room := _build_room()
	var door := room.door_on(((side + 2) % 4) as Door.Side)
	_hero.place(door.entry(), door.basis.z)
	_camera.jump()


# A hero stepped onto the stairs. As with a door, go down once the physics
# step that noticed is done.
func _on_stairs_entered(_body: Node3D) -> void:
	_go_down.call_deferred()


# Down to the next floor: its plan, its start room, and the hero where a run
# starts, with the camera cut to them.
func _go_down() -> void:
	_stairs_sound.play()
	Game.go_down()
	_plan = Game.floor_plan(Game.floor_number())
	print("Floor %d of seed %s:\n%s" % [Game.floor_number(), Game.seed_text(), _plan])
	_build_room()
	_hero.place(_start_spot, Vector3.BACK)
	_camera.jump()
	_autosave()


# A boss woke: its music plays.
func _on_boss_woke(_boss_name: String, _health: int, _most: int) -> void:
	_play_music(BOSS_MUSIC)


# Plays `stream` from its start, unless it is playing already.
func _play_music(stream: AudioStream) -> void:
	if _music.stream != stream:
		_music.stream = stream
		_music.play()


# A foe fell, and counts. If it was the Warden, the floor's music comes back
# and the run is won. If no other foe is left, the room is cleared, and
# stays so.
func _on_foe_fell(foe: Node3D) -> void:
	Game.add_felled()
	if foe is Warden:
		_play_music(_floor_music)
		_win()
	for other in get_tree().get_nodes_in_group(&"foes"):
		if other != foe and not other.is_queued_for_deletion():
			return
	Game.set_cleared(Game.room())
	_autosave()


# The window shows the 320x180 menus scaled up a whole number of times: 4 in
# a 1280x720 window, 6 at 1920x1080. Drawing the 3D at one over that keeps
# one 3D pixel the size of one menu pixel at any window size.
func _fit_pixels() -> void:
	var factor := get_window().get_stretch_transform().x.x
	get_viewport().scaling_3d_scale = 1.0 / factor


# Saves the run with the saving icon up, while it is still going: after a
# room is cleared, and at the foot of a staircase.
func _autosave() -> void:
	if not _ended:
		Saves.autosave()


# Just before a save: where the hero stands is where Continue will put them.
func _on_saving() -> void:
	Game.set_spot(_hero.position, _hero.heading())


# The Warden fell: the run is won. The end screen pauses the game, and the
# music with it; the fanfare plays on through the pause.
func _win() -> void:
	_ended = true
	Game.end_run(true)
	_win_sound.play()
	_end_screen.open("Victory", "The Warden falls, and the Ember Vault is still.", "",
			RUN_NUMBERS.instantiate())


# The hero is out of hearts: the run is lost. The end screen pauses the game,
# and the music with it; the sound plays on through the pause.
func _on_hero_fell() -> void:
	_ended = true
	Game.end_run(false)
	_lose_sound.play()
	_end_screen.open("Fallen", "The dungeon keeps you this time.", "",
			RUN_NUMBERS.instantiate())
```

**Why it works:** `plan_fingerprint()` writes the plan out as text (the
map with its doors, each room's template, and the locked door) and
hashes it with the same FNV-1a as the seed, so it is the same number on
every computer and in every version of Godot, and below 2^32, which a
JSON number keeps exactly. The dungeon calls `check_plan()` before it
builds a room. A matching fingerprint leaves the save as it is, and so
does 0, the default a save from before this step loads with. A different
one calls `_start_floor()`, the reset `go_down()` uses, which also
records the new fingerprint. The version stays 1: an older game would
just ignore the new key.

**Checkpoint:** press **F5**, start a New Game with the seed `MOSS`.

1. Walk through a door into the next room, take a few steps, then
   **Pause > Save** and **Return to Title**. **Continue**: the same
   room, its foes back on their spots, and the hero where they stood,
   with the same hearts, coins and keys.
2. Choose **Project > Open User Data Folder** in the editor and open
   `saves/slot_1.json` in a text editor: find `"seed_text": "MOSS"`,
   `"room"` and `"plan"`.
3. Quit the game. Change the `"plan"` number to any other number, save
   the file, and run the game. **Continue**: the hero is back in the
   floor's first room with their pockets as they were, and the toast
   says "This floor has changed since the save: it starts again."

   ![The Cellars' first room after Continue, with the toast This floor has changed since the save: it starts again, under the floor's banner](../../docs/img/10/step-33-game.png)

**If it goes wrong:** *every save made before this step starts its floor
again:* `check_plan()` must take a saved 0 as "no fingerprint yet". Check
that its `if` reads `saved == now or saved == 0`. In a test run without
`or saved == 0`, eight tests failed, and in each the floor had started
again.

**Solution:** [solutions/step-33/](solutions/step-33/)

## Part 6: two players

Part 6 lets a second player join on the same screen. Each player plays
with one device: which device pressed a button (step 34), a second hero
who joins with Start (35), one camera for both (36), the rules for
playing together (37), and each player's own button prompts (38). The
actions stay shared, so Options keeps one set of bindings for everyone.

### Step 34: Which device pressed it

**Goal:** give the hero a PlayerInput that reads the presses of one
device only, so that later each player moves their own hero.

Godot's `Input` answers for every device at once: every binding in the
Input Map, and every one the Options screen makes, names device -1, all
devices, so a key or any controller presses `attack`. With two players that would move both
heroes. But every input event says which device sent it, in its
`device`: the keyboard is 16 (`InputEvent.DEVICE_ID_KEYBOARD`), the mouse
32 (`DEVICE_ID_MOUSE`), and a controller its number, from 0. A
PlayerInput keeps the presses from its own device, and asks `Input` what
that device holds: `Input` keeps each controller's buttons and sticks
by its number. Set to All Devices, it hands every question to `Input`,
so one player alone plays as before.

**Nodes and settings:**

1. Create `scripts/player_input.gd` with the first block of code below.

   ![player_input.gd in the script editor at _input and owns, with the file boxed in the FileSystem dock](../../docs/img/10/step-34-script.png)

2. Open `scenes/hero.tscn`. Add a **Node** as the last child of Hero, name
   it `PlayerInput`, and attach `scripts/player_input.gd`. Its **Device**
   stays **All Devices**.

   ![hero.tscn with PlayerInput selected, and its Device, All Devices, boxed in the Inspector](../../docs/img/10/step-34.png)

3. Replace `scripts/hero.gd`, `scripts/hero_state.gd`,
   `scripts/hero_states/attack.gd` and `scripts/reach.gd` with the other
   blocks. Each asks the hero's `input` where it asked `Input`; `hero.gd`
   also renames `_from_camera()`'s argument to `way`, as `input` is now
   the hero's PlayerInput.

**Code:** `scripts/player_input.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name PlayerInput
extends Node
## One player's actions, read from their own device only. Godot's Input
## answers for every device at once, which is right for one player; with two,
## a press on either would move both heroes. Every input event says which
## device sent it, in InputEvent.device: a controller's number from 0, 16
## (DEVICE_ID_KEYBOARD) for the keyboard and 32 (DEVICE_ID_MOUSE) for the
## mouse. A player on one device takes only that device's presses, and asks
## Input what that device holds; the keyboard's player has the mouse too. A
## player on ALL_DEVICES plays alone, and asks Input as before.

## Every device at once: the player plays alone.
const ALL_DEVICES := -1
## The keyboard; its player has the mouse too.
const KEYBOARD := InputEvent.DEVICE_ID_KEYBOARD

## The device this player plays with.
@export_enum("All Devices:-1", "Keyboard:16", "Controller 1:0", "Controller 2:1",
		"Controller 3:2", "Controller 4:3") var device := ALL_DEVICES:
	set(value):
		device = value
		_down.clear()
		_pressed.clear()

# The actions held down on this player's device, as its events said.
var _down: Dictionary[StringName, bool] = {}
# The actions pressed on this player's device since the last physics step
# ended.
var _pressed: Dictionary[StringName, bool] = {}


func _ready() -> void:
	# Last in every physics step, after the hero and everything that reads
	# this, so a press counts for one whole step. Always, so a press in the
	# pause menu is gone by the time the game goes on.
	process_physics_priority = 100
	process_mode = Node.PROCESS_MODE_ALWAYS


# A press counts once, when the action goes down: a stick held over sends
# event after event, and a held key repeats.
func _input(event: InputEvent) -> void:
	if device == ALL_DEVICES or not owns(event.device):
		return
	for action in InputMap.get_actions():
		if event.is_action_pressed(action) and not _down.has(action):
			_down[action] = true
			_pressed[action] = true
		elif event.is_action_released(action):
			_down.erase(action)


func _physics_process(_delta: float) -> void:
	_pressed.clear()


## True if events from `from_device` are this player's.
func owns(from_device: int) -> bool:
	return device == ALL_DEVICES or from_device == device \
			or (device == KEYBOARD and from_device == InputEvent.DEVICE_ID_MOUSE)


## True on the physics step after the action was pressed on this player's
## device, as Input.is_action_just_pressed() is for every device.
func is_action_just_pressed(action: StringName) -> bool:
	if device == ALL_DEVICES:
		return Input.is_action_just_pressed(action)
	return _pressed.has(action)


## How far the action is held on this player's device, 0 to 1.
func get_action_strength(action: StringName) -> float:
	if device == ALL_DEVICES:
		return Input.get_action_strength(action)
	var most := 0.0
	for event in InputMap.action_get_events(action):
		most = maxf(most, _held(event, InputMap.action_get_deadzone(action)))
	return most


## The way four actions point, as Input.get_vector() gives it, from this
## player's device.
func get_vector(left: StringName, right: StringName, up: StringName, down: StringName) -> Vector2:
	if device == ALL_DEVICES:
		return Input.get_vector(left, right, up, down)
	var way := Vector2(get_action_strength(right) - get_action_strength(left),
			get_action_strength(down) - get_action_strength(up))
	return way.limit_length(1.0)


# How far one of an action's bindings is held on this player's device: Input
# keeps each controller's buttons and sticks by its number.
func _held(binding: InputEvent, deadzone: float) -> float:
	if binding is InputEventKey and device == KEYBOARD:
		var key := binding as InputEventKey
		if key.physical_keycode != KEY_NONE:
			return 1.0 if Input.is_physical_key_pressed(key.physical_keycode) else 0.0
		return 1.0 if Input.is_key_pressed(key.keycode) else 0.0
	if binding is InputEventMouseButton and device == KEYBOARD:
		return 1.0 if Input.is_mouse_button_pressed((binding as InputEventMouseButton).button_index) else 0.0
	if binding is InputEventJoypadButton and device != KEYBOARD:
		return 1.0 if Input.is_joy_button_pressed(device, (binding as InputEventJoypadButton).button_index) else 0.0
	if binding is InputEventJoypadMotion and device != KEYBOARD:
		var motion := binding as InputEventJoypadMotion
		var along := Input.get_joy_axis(device, motion.axis) * signf(motion.axis_value)
		return clampf(inverse_lerp(deadzone, 1.0, along), 0.0, 1.0)
	return 0.0
```

`scripts/hero.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hero
extends CharacterBody3D
## The hero. Their Machine decides what they do, one state at a time; the
## states move them with walk() and stop(), and show it with show_action().
## Their sword's reach is a Hitbox, and hits reach them through a Hurtbox.
## A blow that lands, either way, brings a hit-stop and a shake, and a hit
## throws them back.
## They walk the way the stick or keys point, in eight directions, as the
## camera sees it: up walks away from the camera. Their PlayerInput says
## what their player presses, on their own device.

## Emitted once the hero has fallen for good, out of hearts. The Down state
## emits it, not this script: the @warning_ignore tells the editor that is
## meant.
@warning_ignore("unused_signal")
signal fell

## How long a hit's flash takes to fade, in seconds.
const FLASH_TIME := 0.2
## How long a blow that lands holds the game still: a twentieth of a second.
const HIT_STOP := 0.05
## How far the camera shakes, in texels: for a blow the hero lands, and for
## one they take.
const SHAKE_DEALT := 2.0
const SHAKE_TAKEN := 4.0
## How fast a hit throws the hero back at first, in metres a second, and how
## quickly that dies away, in metres a second each second.
const KNOCKBACK := 6.0
const KNOCKBACK_DRAG := 30.0

## Walking speed, in metres a second.
@export var speed := 3.0

## While on, hits can't hurt the hero: during a dodge.
var invulnerable := false
## The way and speed the last hit threw the hero; the Hurt state spends it.
var knockback := Vector3.ZERO

## What this hero's player presses: their states and anything the hero
## uses ask it, never Input.
@onready var input: PlayerInput = $PlayerInput
@onready var _doll: Doll = $Doll
@onready var _machine: StateMachine = $Machine
@onready var _voice: AudioStreamPlayer = $Voice
@onready var _sword: Hitbox = $SwordHit
@onready var _grace: Timer = $Grace


func _ready() -> void:
	($Hurtbox as Hurtbox).hit.connect(_on_hit)


func _physics_process(delta: float) -> void:
	# The state sets the speed along the ground; falling is the same in every
	# state.
	_machine.physics_update(delta)
	# The sword's reach turns with the hero, so it is in front of them by the
	# time a swing strikes.
	_sword.rotation.y = atan2(heading().x, heading().z)
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * delta
	move_and_slide()


## The way the stick or keys point, along the ground, as the camera sees it;
## zero when they rest.
func input_direction() -> Vector3:
	var way := input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	return _from_camera(way)


## Walks the way `direction` points, facing it.
func walk(direction: Vector3) -> void:
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	_doll.heading = direction


## Stands still on the ground.
func stop() -> void:
	velocity.x = 0.0
	velocity.z = 0.0


## Turns to face a way along the ground.
func face(way: Vector3) -> void:
	_doll.heading = way


## Shows an action from its first frame, and returns how long it takes, in
## seconds.
func show_action(action: String) -> float:
	_doll.start(action)
	return _doll.length(action)


## Swings the sword's reach: hurts whatever is in front of the hero now. A
## blow that lands holds the game still a moment and shakes the camera.
func strike() -> void:
	if _sword.strike() > 0:
		Feel.hit_stop(HIT_STOP)
		Feel.shake(SHAKE_DEALT)


## Slides the way the last hit threw the hero, slowing to a stop.
func reel(delta: float) -> void:
	velocity.x = knockback.x
	velocity.z = knockback.z
	knockback = knockback.move_toward(Vector3.ZERO, KNOCKBACK_DRAG * delta)


## Plays a sound from the hero.
func play_sound(stream: AudioStream) -> void:
	_voice.stream = stream
	_voice.play()


## The way the hero faces along the ground.
func heading() -> Vector3:
	return _doll.heading


## Puts the hero somewhere at once, standing still, facing a way along the
## ground.
func place(at: Vector3, way: Vector3) -> void:
	position = at
	velocity = Vector3.ZERO
	_doll.heading = way


# A hit reached the hero's hurtbox. During a dodge, for a moment after the
# last hit, or once fallen, it does nothing; else it takes its half hearts,
# flashes the hero white, holds the game still, shakes the camera and sends
# them reeling away from where it came.
func _on_hit(damage: int, from: Vector3) -> void:
	if invulnerable or not _grace.is_stopped() or _machine.state.name == &"Down":
		return
	Game.add_hearts(-damage)
	_grace.start()
	var away := global_position - from
	knockback = Vector3(away.x, 0.0, away.z).normalized() * KNOCKBACK
	create_tween().tween_method(_doll.flash, 1.0, 0.0, FLASH_TIME)
	Feel.hit_stop(HIT_STOP)
	Feel.shake(SHAKE_TAKEN)
	_machine.transition_to(&"Hurt")


# A direction on the ground for the stick's or keys' input, as the camera sees
# it: (0, -1), up, is away from the camera.
func _from_camera(way: Vector2) -> Vector3:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return Vector3(way.x, 0.0, way.y)
	var view := camera.global_basis
	var right := Vector3(view.x.x, 0.0, view.x.z).normalized()
	var back := Vector3(view.z.x, 0.0, view.z.z).normalized()
	return right * way.x + back * way.y
```

`scripts/hero_state.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name HeroState
extends State
## A state of the hero. It reaches the hero, the root of its scene, as
## `hero`.

@onready var hero := owner as Hero


## Starts a swing or a dodge if its button was just pressed. Idle and Run
## both call it, so the hero can act standing or running.
func take_actions() -> void:
	if hero.input.is_action_just_pressed(&"attack"):
		machine.transition_to(&"Attack")
	elif hero.input.is_action_just_pressed(&"dodge"):
		machine.transition_to(&"Dodge")


## Ends a state that ends by itself: running if the stick says so, else
## standing.
func finish() -> void:
	if hero.input_direction().is_zero_approx():
		machine.transition_to(&"Idle")
	else:
		machine.transition_to(&"Run")
```

`scripts/hero_states/attack.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## A swing of the sword, feet planted; the blade lands just after the
## wind-up. A press during a swing chains the next one, up to three: the
## machine restarts this state, and enter() sees it came from itself.

## The most swings in a row.
const HITS := 3
## When the blade lands in each swing, in seconds: after the wind-up frame.
const STRIKE_AT := 0.05
const SWINGS: Array[AudioStream] = [
	preload("res://assets/audio/sfx_swing_1.wav"),
	preload("res://assets/audio/sfx_swing_2.wav"),
	preload("res://assets/audio/sfx_swing_3.wav"),
]

var _hit := 0
var _length := 0.0
var _time := 0.0
var _chained := false


func enter(previous: StringName) -> void:
	# A restart from a swing is the next swing of the combo; anything else
	# starts a new one.
	_hit = _hit + 1 if previous == &"Attack" else 1
	_chained = false
	hero.stop()
	_time = 0.0
	_length = hero.show_action("attack_%d" % _hit)
	hero.play_sound(SWINGS[_hit - 1])


func handle_input() -> void:
	if hero.input.is_action_just_pressed(&"attack") and _hit < HITS:
		_chained = true


func physics_update(delta: float) -> void:
	var before := _time
	_time += delta
	if before < STRIKE_AT and _time >= STRIKE_AT:
		hero.strike()
	if _time >= _length:
		if _chained:
			machine.restart()
		else:
			finish()
```

`scripts/reach.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Reach
extends Area3D
## The space round something a hero can use, such as a chest or a locked
## door: a hero inside it who presses interact, on their own device, uses
## it. It watches the heroes' layer only.

## A hero inside pressed interact.
signal used(hero: Node3D)


func _physics_process(_delta: float) -> void:
	for body in get_overlapping_bodies():
		var hero := body as Hero
		if hero != null and hero.input.is_action_just_pressed(&"interact"):
			used.emit(hero)
			return
```

**Why it works:** `_input()` sees every event first. On one device,
PlayerInput skips any event whose `device` isn't its player's (the
keyboard's player has the mouse too), and notes an action in `_pressed`
only when it goes down: a stick held over sends event after event, and
`_down` keeps it from counting twice. Its `_physics_process()` runs last
in each physics step (`process_physics_priority` 100), so a press counts
for one whole step and then is gone, as `Input.is_action_just_pressed()`
does. What is held it reads from `Input` by the device's number, so a
stick that comes to rest can't cancel a D-pad still held on the same
action. Its process mode is Always: a press made in the pause menu is
cleared before the game goes on.

**Checkpoint:**

1. Add this line at the top of PlayerInput's `_input()` for a moment:

   <!-- snippet -->
   ```gdscript
   	print("%s from device %d" % [event.get_class(), event.device])
   ```

   Press **F5**, start a New Game, press **J** and move the mouse over
   the game. The Output shows `InputEventKey from device 16` and
   `InputEventMouseMotion from device 32`. Take the line out again.
2. In `hero.tscn`, set PlayerInput's **Device** to **Controller 1** and
   run a New Game with the seed `MOSS`. The keyboard no longer moves the
   hero, swings the sword, or opens a chest. A controller, if one is
   plugged in, does all three.

   ![Seed MOSS's start room, the hero swinging their sword at the first controller's attack button while the keyboard does nothing](../../docs/img/10/step-34-game.png)

3. Set **Device** back to **All Devices**: the keyboard and any
   controller play again.

**If it goes wrong:** *on Controller 1, the keyboard still opens chests
and locked doors:* `reach.gd` still asks `Input`. Check that it asks
each hero inside it, `hero.input.is_action_just_pressed(&"interact")`. In
a test run with `Input` there, the keyboard's interact opened the chest
for the first controller's player.

**Solution:** [solutions/step-34/](solutions/step-34/)

### Step 35: Player 2 joins

**Goal:** let a second player join with Start on a device nobody plays
with, as a hero in other colours with their own hearts, and leave again
from the pause menu.

Player 1 plays alone on every device, and their PlayerInput notes the
device they last played with. A Start from any other device is someone
new: the dungeon hears it in `_input()`, before the pause menu (which
listens in `_unhandled_input()`), brings in Player 2's hero on that
device, gives Player 1 theirs, and marks the event handled so the game
doesn't pause. Pause itself never counts as playing, so a Start can't
make its own device Player 1's.

**Nodes and settings:**

1. Replace `shell/menu_buttons.gd` and `shell/pause_menu.gd` with the
   first two blocks of code below: a menu can now take a button after it
   is ready, and the pause menu lets the game add its own above Return
   to Title. Replace `scripts/hero.gd` with the third block: a hero
   belongs to Player 1 or Player 2.
2. Choose **Scene > New Inherited Scene**, pick `scenes/hero.tscn`, and
   save the new scene as `scenes/hero_2.tscn`. Select its root, Hero, and
   set **Player** to 2.

   ![hero_2.tscn with its root selected and Player, 2, boxed in the Inspector](../../docs/img/10/step-35-player.png)

3. Still in `hero_2.tscn`, give three of the Doll's layers Player 2's
   pictures: drag each file from `assets/art/` onto the layer's **Sprite
   Frames**.

   | Layer | Sprite Frames |
   | --- | --- |
   | Doll/Body | `char_hero_0bas_body_v02.tres` (the second skin) |
   | Doll/Outfit | `char_hero_1out_tunc_v02.tres` (the blue tunic) |
   | Doll/Hair | `char_hero_4har_tail_v01.tres` (the tail) |

   ![hero_2.tscn with Doll/Outfit selected, wearing the blue tunic, and its Sprite Frames boxed](../../docs/img/10/step-35.png)

4. Open `scenes/hud.tscn`, select `Corner/Hearts` and press **Ctrl+D**.
   Name the copy `Hearts2`; it lands just under Hearts, above Pockets.
   Turn its **Visible** off and set **Modulate** to `99ccff` (a pale
   blue), so Player 2's hearts read as theirs.
5. Replace the other scripts with the blocks below: the hurt state and a
   heart pickup use the hero's own player, Game keeps each player's
   hearts, the HUD fills both rows, and the dungeon lets Player 2 in and
   out.

   ![dungeon.gd in the script editor at _join, with the file boxed in the FileSystem dock](../../docs/img/10/step-35-script.png)

**Code:** `shell/menu_buttons.gd`:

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
		_wire(item)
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


## Adds a button to the menu after it is ready, before `before` if given,
## or at the end: it slides, sounds and takes the focus as the others do.
func add_button(button: BaseButton, before: Control = null) -> void:
	add_child(button)
	if before != null:
		move_child(button, before.get_index())
	_wire(button)
	_link_focus()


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


# Hooks an item up: it takes the focus from the mouse, and a button slides
# while focused and sounds when pressed.
func _wire(item: Control) -> void:
	item.focus_entered.connect(_on_focus_entered.bind(item))
	item.mouse_entered.connect(_on_mouse_entered.bind(item))
	if item is BaseButton:
		item.offset_transform_enabled = true
		item.focus_exited.connect(_slide.bind(item, 0.0))
		(item as BaseButton).pressed.connect(_on_pressed.bind(item))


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

`shell/pause_menu.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name PauseMenu
extends CanvasLayer
## The pause menu: Resume, Options, Save and Return to Title, and any
## buttons the game adds above Return to Title. Put one in the game's scene. Its Process Mode is Always, so it keeps working while the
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


## Adds a button of the game's own above Return to Title, and returns it:
## the game connects its pressed signal, and shows or hides it with
## show_button().
func add_button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	_menu.add_button(button, _return_to_title)
	return button


## Shows or hides a button the game added; a hidden one can't take the focus.
func show_button(button: Button, shown: bool) -> void:
	_menu.set_button_shown(button, shown)


# Says in the heading whether the save worked, once the icon is gone.
func _on_autosaved(error: Error) -> void:
	_heading.text = "Saved" if error == OK else "Save failed"


func _on_return_to_title_pressed() -> void:
	await _save_first()
	get_tree().paused = false
	get_tree().change_scene_to_file(TITLE_SCENE)


# Saves, then quits. A run that is over has its menu disabled (the game
# does that when it shows its end screen): it has nothing to save, and
# quits at once.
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

`scripts/hero.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hero
extends CharacterBody3D
## The hero. Their Machine decides what they do, one state at a time; the
## states move them with walk() and stop(), and show it with show_action().
## Their sword's reach is a Hitbox, and hits reach them through a Hurtbox.
## A blow that lands, either way, brings a hit-stop and a shake, and a hit
## throws them back.
## They walk the way the stick or keys point, in eight directions, as the
## camera sees it: up walks away from the camera. Their PlayerInput says
## what their player presses, on their own device.

## Emitted once the hero has fallen for good, out of hearts. The Down state
## emits it, not this script: the @warning_ignore tells the editor that is
## meant.
@warning_ignore("unused_signal")
signal fell

## How long a hit's flash takes to fade, in seconds.
const FLASH_TIME := 0.2
## How long a blow that lands holds the game still: a twentieth of a second.
const HIT_STOP := 0.05
## How far the camera shakes, in texels: for a blow the hero lands, and for
## one they take.
const SHAKE_DEALT := 2.0
const SHAKE_TAKEN := 4.0
## How fast a hit throws the hero back at first, in metres a second, and how
## quickly that dies away, in metres a second each second.
const KNOCKBACK := 6.0
const KNOCKBACK_DRAG := 30.0

## Walking speed, in metres a second.
@export var speed := 3.0
## Whose hero this is: Player 1 or Player 2. Their hearts are that player's.
@export_range(1, 2) var player := 1

## While on, hits can't hurt the hero: during a dodge.
var invulnerable := false
## The way and speed the last hit threw the hero; the Hurt state spends it.
var knockback := Vector3.ZERO

## What this hero's player presses: their states and anything the hero
## uses ask it, never Input.
@onready var input: PlayerInput = $PlayerInput
@onready var _doll: Doll = $Doll
@onready var _machine: StateMachine = $Machine
@onready var _voice: AudioStreamPlayer = $Voice
@onready var _sword: Hitbox = $SwordHit
@onready var _grace: Timer = $Grace


func _ready() -> void:
	($Hurtbox as Hurtbox).hit.connect(_on_hit)


func _physics_process(delta: float) -> void:
	# The state sets the speed along the ground; falling is the same in every
	# state.
	_machine.physics_update(delta)
	# The sword's reach turns with the hero, so it is in front of them by the
	# time a swing strikes.
	_sword.rotation.y = atan2(heading().x, heading().z)
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * delta
	move_and_slide()


## The way the stick or keys point, along the ground, as the camera sees it;
## zero when they rest.
func input_direction() -> Vector3:
	var way := input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	return _from_camera(way)


## Walks the way `direction` points, facing it.
func walk(direction: Vector3) -> void:
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	_doll.heading = direction


## Stands still on the ground.
func stop() -> void:
	velocity.x = 0.0
	velocity.z = 0.0


## Turns to face a way along the ground.
func face(way: Vector3) -> void:
	_doll.heading = way


## Shows an action from its first frame, and returns how long it takes, in
## seconds.
func show_action(action: String) -> float:
	_doll.start(action)
	return _doll.length(action)


## Swings the sword's reach: hurts whatever is in front of the hero now. A
## blow that lands holds the game still a moment and shakes the camera.
func strike() -> void:
	if _sword.strike() > 0:
		Feel.hit_stop(HIT_STOP)
		Feel.shake(SHAKE_DEALT)


## Slides the way the last hit threw the hero, slowing to a stop.
func reel(delta: float) -> void:
	velocity.x = knockback.x
	velocity.z = knockback.z
	knockback = knockback.move_toward(Vector3.ZERO, KNOCKBACK_DRAG * delta)


## Plays a sound from the hero.
func play_sound(stream: AudioStream) -> void:
	_voice.stream = stream
	_voice.play()


## The way the hero faces along the ground.
func heading() -> Vector3:
	return _doll.heading


## Puts the hero somewhere at once, standing still, facing a way along the
## ground.
func place(at: Vector3, way: Vector3) -> void:
	position = at
	velocity = Vector3.ZERO
	_doll.heading = way


# A hit reached the hero's hurtbox. During a dodge, for a moment after the
# last hit, or once fallen, it does nothing; else it takes its half hearts,
# flashes the hero white, holds the game still, shakes the camera and sends
# them reeling away from where it came.
func _on_hit(damage: int, from: Vector3) -> void:
	if invulnerable or not _grace.is_stopped() or _machine.state.name == &"Down":
		return
	Game.add_hearts(-damage, player)
	_grace.start()
	var away := global_position - from
	knockback = Vector3(away.x, 0.0, away.z).normalized() * KNOCKBACK
	create_tween().tween_method(_doll.flash, 1.0, 0.0, FLASH_TIME)
	Feel.hit_stop(HIT_STOP)
	Feel.shake(SHAKE_TAKEN)
	_machine.transition_to(&"Hurt")


# A direction on the ground for the stick's or keys' input, as the camera sees
# it: (0, -1), up, is away from the camera.
func _from_camera(way: Vector2) -> Vector3:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return Vector3(way.x, 0.0, way.y)
	var view := camera.global_basis
	var right := Vector3(view.x.x, 0.0, view.x.z).normalized()
	var back := Vector3(view.z.x, 0.0, view.z.z).normalized()
	return right * way.x + back * way.y
```

`scripts/hero_states/hurt.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## Reeling from a hit, thrown back by it. Any state may come here; once it
## has played, the hero stands again, or falls if no hearts are left.

const SOUND := preload("res://assets/audio/sfx_hurt.wav")

var _left := 0.0


# A fallen hero can't be hurt again.
func can_enter() -> bool:
	return machine.state == null or machine.state.name != &"Down"


func enter(_previous: StringName) -> void:
	hero.stop()
	_left = hero.show_action("hurt")
	hero.play_sound(SOUND)


func physics_update(delta: float) -> void:
	hero.reel(delta)
	_left -= delta
	if _left <= 0.0:
		if Game.hearts(hero.player) <= 0:
			machine.transition_to(&"Down")
		else:
			finish()
```

`scripts/pickup.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Pickup
extends Area3D
## A coin, a heart or a key on the floor, bobbing. The first hero to touch
## it takes it: its coins, half hearts and keys go to the Game, its sound
## plays, and it is gone.

## A hero took it.
signal taken

## What it gives: coins, half hearts and keys.
@export var coins := 0
@export var hearts := 0
@export var keys := 0
## What it sounds like, taken.
@export var sound: AudioStream

@onready var _picture: Sprite3D = $Picture


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	# Up and down, for ever, so it catches the eye.
	var bob := create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	bob.tween_property(_picture, ^"position:y", _picture.position.y + 0.15, 0.5)
	bob.tween_property(_picture, ^"position:y", _picture.position.y, 0.5)


func _on_body_entered(body: Node3D) -> void:
	# Two heroes on the same frame: the first takes it. Hearts heal the hero
	# who took them.
	var hero := body as Hero
	if hero == null or is_queued_for_deletion():
		return
	Game.add_coins(coins)
	Game.add_hearts(hearts, hero.player)
	Game.add_keys(keys)
	taken.emit()
	# The sound plays from a player of its own, left behind, which frees
	# itself when done: the pickup is gone at once.
	var voice := AudioStreamPlayer.new()
	voice.stream = sound
	voice.bus = &"Dungeon"
	voice.finished.connect(voice.queue_free)
	add_sibling(voice)
	voice.play()
	queue_free()
```

`scripts/game.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the run's seed, the
## floor and the room the hero is in, the rooms seen, cleared and looted,
## each player's hearts, the coins and keys, where they stand, how many drops the
## run has rolled, and the run's numbers: the foes felled, the time played,
## and whether the hero has been hurt on this floor. It also names the
## floors, makes the run's seeded generators and the plan of each floor,
## keeps the plan's fingerprint, so a save made on a floor this game no
## longer makes starts the floor again, and tells the bus what the
## achievements count. An autoload, reached as Game.

## The hearts, the coins or the keys went up or down. The HUD listens.
signal changed
## The hero moved to another room, or down to another floor. The map listens.
signal room_changed
## The run went down to the next floor. The floor's banner listens.
signal floor_changed

## The save format's version. Raise it when a key changes what it means: an
## older game then counts the newer save as broken instead of misreading it.
## A new key needs no raise, as a save without it loads with its default.
const SAVE_VERSION := 1
## Full health in half hearts: three hearts of two halves each.
const MAX_HEARTS := 6
## The room a floor starts in, on the floor's 5 x 5 grid of rooms: the middle.
const START_ROOM := [2, 2]
## The longest seed the keyboard takes: letters, digits and spaces.
const SEED_LENGTH := 12
## The room templates: every scene in this folder is a room a floor can use.
const ROOMS_DIR := "res://scenes/rooms"
## Each floor's foes, floor 1 first.
const FOE_TABLES: Array[String] = ["res://data/foes/cellars.tres",
		"res://data/foes/flooded.tres", "res://data/foes/ember.tres"]
## The floors' names, and the set of blocks each is built from.
const FLOOR_NAMES: Array[String] = ["The Cellars", "The Flooded Halls", "The Ember Vault"]
const PALETTES: Array[String] = ["cellars", "flooded", "ember"]
## The deepest floor: its stairs room is the Warden's arena.
const LAST_FLOOR := 3
## The coins a run must end with for the Hoard achievement.
const HOARD := 100


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: no seed yet ("seed_text" is the seed as typed), floor 1, the
	# middle room, no rooms seen, cleared or looted, the locked door locked,
	# full hearts, empty pockets, the hero where the room puts them ("spot"
	# empty), facing the camera, no drops rolled yet, no foes felled, no time
	# played, not hurt, and no plan's fingerprint yet ("plan" 0). Player 2's
	# hearts are "hearts_2", full until they join.
	Saves.defaults = {"seed": 0, "seed_text": "", "floor": 1, "room": START_ROOM,
			"seen": [], "cleared": [], "looted": [], "unlocked": false,
			"hearts": MAX_HEARTS, "hearts_2": MAX_HEARTS, "coins": 0, "keys": 0, "spot": [],
			"heading": [0.0, 1.0], "drops": 0, "felled": 0, "time": 0.0, "hurt": false,
			"plan": 0}
	# A seed to try a floor with: run the dungeon on its own (F6) with
	# "-- --seed=MOSS" in Project Settings > Editor > Run > Main Run Args.
	# New Game starts a run afresh, so the title's way never sees it.
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--seed="):
			set_seed_text(arg.trim_prefix("--seed="))


## The run's seed: the same seed, the same floors.
func run_seed() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("seed", 0))


## The seed as the player typed it, for the pause menu: "" until one is set.
## A run without a seed (a test, or the dungeon run on its own) plays the
## dungeon scene's own room.
func seed_text() -> String:
	return String(Saves.state.get("seed_text", ""))


## Sets the run's seed from what the player typed. Nothing at all picks a
## number at random, from the global generator: the one roll that should be
## different every time.
func set_seed_text(typed: String) -> void:
	var text := typed.strip_edges()
	if text == "":
		text = str(randi() % 1000000)
	Saves.state["seed_text"] = text
	Saves.state["seed"] = seed_from_text(text)


## The floor the hero is on: 1 the Cellars, 2 the Flooded Halls, 3 the Ember
## Vault.
func floor_number() -> int:
	return int(Saves.state.get("floor", 1))


## A floor's name, for its banner.
func floor_name(on_floor: int) -> String:
	return FLOOR_NAMES[clampi(on_floor, 1, LAST_FLOOR) - 1]


## The set of blocks a floor's rooms are built from: "cellars", "flooded" or
## "ember", as in the blocks' file names.
func palette(on_floor: int) -> String:
	return PALETTES[clampi(on_floor, 1, LAST_FLOOR) - 1]


## Takes the run down to the next floor, from its start, and not yet hurt
## there. Hearts, coins and keys come along. The bus hears that the run
## reached the floor, and if the floor left behind was got through unhurt.
func go_down() -> void:
	_leave_floor()
	Saves.state["floor"] = floor_number() + 1
	Saves.state["hurt"] = false
	_start_floor()
	Events.stat_added.emit(StringName("reached_floor_%d" % floor_number()), 1)
	floor_changed.emit()
	room_changed.emit()


## The room the hero is in, on the floor's 5 x 5 grid of rooms.
func room() -> Vector2i:
	var at: Array = Saves.state.get("room", START_ROOM)
	return Vector2i(int(at[0]), int(at[1]))


## Moves the hero to another room of the floor.
func set_room(at: Vector2i) -> void:
	Saves.state["room"] = [at.x, at.y]
	room_changed.emit()


## True if the hero has been in that room of the floor: the map shows it.
func is_seen(at: Vector2i) -> bool:
	return _cell_text(at) in (Saves.state.get("seen", []) as Array)


## Marks a room of the floor seen.
func set_seen(at: Vector2i) -> void:
	var seen: Array = Saves.state.get("seen", [])
	if not _cell_text(at) in seen:
		seen.append(_cell_text(at))
	Saves.state["seen"] = seen


## True if the hero has cleared that room of the floor: its foes stay gone.
func is_cleared(at: Vector2i) -> bool:
	return _cell_text(at) in (Saves.state.get("cleared", []) as Array)


## Marks a room of the floor cleared.
func set_cleared(at: Vector2i) -> void:
	var cleared: Array = Saves.state.get("cleared", [])
	if not _cell_text(at) in cleared:
		cleared.append(_cell_text(at))
	Saves.state["cleared"] = cleared


## True if that room's prize is taken: the key picked up, or the chest
## opened.
func is_looted(at: Vector2i) -> bool:
	return _cell_text(at) in (Saves.state.get("looted", []) as Array)


## Marks a room's prize taken.
func set_looted(at: Vector2i) -> void:
	var looted: Array = Saves.state.get("looted", [])
	if not _cell_text(at) in looted:
		looted.append(_cell_text(at))
	Saves.state["looted"] = looted


## True once the floor's locked door has been opened with a key.
func is_unlocked() -> bool:
	return bool(Saves.state.get("unlocked", false))


func set_unlocked() -> void:
	Saves.state["unlocked"] = true


## A player's health in half hearts, 0 to MAX_HEARTS: Player 1's, or
## Player 2's.
func hearts(player := 1) -> int:
	return int(Saves.state.get(_hearts_key(player), MAX_HEARTS))


## Heals a player's hero, or hurts them with a negative amount, in half
## hearts. It never goes below none or above full. A hurt to either is
## remembered for the floor.
func add_hearts(amount: int, player := 1) -> void:
	Saves.state[_hearts_key(player)] = clampi(hearts(player) + amount, 0, MAX_HEARTS)
	if amount < 0:
		Saves.state["hurt"] = true
	changed.emit()


func coins() -> int:
	return int(Saves.state.get("coins", 0))


## Adds coins, or takes some away with a negative amount, never below none.
func add_coins(amount: int) -> void:
	Saves.state["coins"] = maxi(coins() + amount, 0)
	changed.emit()


func keys() -> int:
	return int(Saves.state.get("keys", 0))


## Adds keys, or uses some with a negative amount, never below none.
func add_keys(amount: int) -> void:
	Saves.state["keys"] = maxi(keys() + amount, 0)
	changed.emit()


## How many foes the run has felled.
func felled() -> int:
	return int(Saves.state.get("felled", 0))


func add_felled() -> void:
	Saves.state["felled"] = felled() + 1


## How long the run has been played, in seconds: the dungeon adds each
## frame it runs, so the menus and the pause don't count.
func run_time() -> float:
	return float(Saves.state.get("time", 0.0))


func add_time(seconds: float) -> void:
	Saves.state["time"] = run_time() + seconds


## The run is over, won or lost: the bus hears what the achievements count.
## A win also gets the last floor through, and beats the Warden.
func end_run(won: bool) -> void:
	if won:
		_leave_floor()
		Events.stat_added.emit(&"wardens_felled", 1)
	if coins() >= HOARD:
		Events.stat_added.emit(&"hoards", 1)


## True if the save says where the hero stands; false for a new run, which
## starts where the room puts them.
func has_spot() -> bool:
	return (Saves.state.get("spot", []) as Array).size() == 3


## Where the hero stands, in metres.
func spot() -> Vector3:
	var at: Array = Saves.state.get("spot", [0, 0, 0])
	return Vector3(float(at[0]), float(at[1]), float(at[2]))


## The way the hero faces along the ground.
func heading() -> Vector3:
	var way: Array = Saves.state.get("heading", [0.0, 1.0])
	return Vector3(float(way[0]), 0.0, float(way[1]))


## Records where the hero stands and the way they face, so a save puts them
## back there.
func set_spot(at: Vector3, way: Vector3) -> void:
	Saves.state["spot"] = [at.x, at.y, at.z]
	Saves.state["heading"] = [way.x, way.z]


## A generator for one use ("layout", "enemies", "drops") on one floor: the
## same seed, floor and use always give the same numbers, and drawing from
## one use never moves another's.
func rng_for(on_floor: int, use: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_from_text("%d:%d:%s" % [run_seed(), on_floor, use])
	return rng


## True if the floor is the one the save was made on. The save keeps the
## fingerprint of the floor's plan; if this game makes a different plan from
## the same seed (an update added a room template, or changed how floors are
## laid out), the rooms the save names may not be there, so the floor starts
## again, and the hero keeps their hearts, coins and keys. A save from before
## fingerprints ("plan" 0) is taken as it is.
func check_plan() -> bool:
	var saved := int(Saves.state.get("plan", 0))
	var now := plan_fingerprint(floor_number())
	if saved == now or saved == 0:
		Saves.state["plan"] = now
		return true
	_start_floor()
	room_changed.emit()
	return false


## A floor's plan as one number, its fingerprint: the same rooms, doors,
## templates and locked door give the same number, and a change to any of
## them another. It is the plan written out as text and hashed as a seed's
## text is, so it is the same in every version of Godot.
func plan_fingerprint(on_floor: int) -> int:
	var plan := floor_plan(on_floor)
	var text := str(plan)
	for at in plan.templates:
		text += "\n%s %s" % [_cell_text(at), plan.templates[at]]
	text += "\nlock %s %d" % [_cell_text(plan.lock_room), plan.lock_side]
	return seed_from_text(text)


## The rooms of a floor, made from the run's seed: the "layout" stream walks
## them out and the "templates" stream picks each one's scene.
func floor_plan(on_floor: int) -> FloorPlan:
	return FloorPlan.make(rng_for(on_floor, "layout"), rng_for(on_floor, "templates"),
			room_templates())


## Every scene in ROOMS_DIR, in the order of their names, so a seed picks
## the same template on every computer.
func room_templates() -> PackedStringArray:
	var paths := PackedStringArray()
	for file in ResourceLoader.list_directory(ROOMS_DIR):
		if file.ends_with(".tscn"):
			paths.append(ROOMS_DIR.path_join(file))
	paths.sort()
	return paths


## The foes a floor's fight rooms are filled from.
func foe_table(on_floor: int) -> FoeTable:
	return load(FOE_TABLES[clampi(on_floor, 1, FOE_TABLES.size()) - 1]) as FoeTable


## A generator for the next drop. The save counts the run's drops, so its
## nth drop draws the same numbers every time, and a loaded run goes on
## where it was.
func next_drop_rng() -> RandomNumberGenerator:
	var count := int(Saves.state.get("drops", 0))
	Saves.state["drops"] = count + 1
	return rng_for(floor_number(), "drops %d" % count)


## The number a seed's text stands for, as game 09's: digits alone are that
## number; anything else is hashed in capitals, so "Moss" and "MOSS" are the
## same seed.
func seed_from_text(text: String) -> int:
	if text.is_valid_int():
		return text.to_int()
	# FNV-1a, 32 bits: a hash of our own, the same in every version of Godot,
	# and below 2^32, a number the JSON save keeps exactly.
	var number := 2166136261
	for byte in text.to_upper().to_utf8_buffer():
		number = ((number ^ byte) * 16777619) & 0xFFFFFFFF
	return number


# Where a player's hearts are kept: "hearts" for Player 1, as before Player 2
# could join, and "hearts_2".
func _hearts_key(player: int) -> String:
	return "hearts" if player == 1 else "hearts_%d" % player


# A room's cell as text, "3,2": a save keeps text exactly, where JSON would
# turn the numbers of a Vector2i into 3.0 and 2.0.
func _cell_text(at: Vector2i) -> String:
	return "%d,%d" % [at.x, at.y]


# The floor from its start: its first room, none of its rooms seen, cleared
# or looted, its locked door locked, the hero where a run starts, and the
# fingerprint of its plan for the save.
func _start_floor() -> void:
	Saves.state["room"] = START_ROOM.duplicate()
	for list: String in ["seen", "cleared", "looted", "spot"]:
		Saves.state[list] = []
	Saves.state["unlocked"] = false
	Saves.state["plan"] = plan_fingerprint(floor_number())


# The hero is leaving the floor, down the stairs or by beating the Warden:
# got through without a hurt, it counts for Untouched.
func _leave_floor() -> void:
	if not bool(Saves.state.get("hurt", false)):
		Events.stat_added.emit(&"untouched_floors", 1)
```

`scripts/player_input.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name PlayerInput
extends Node
## One player's actions, read from their own device only. Godot's Input
## answers for every device at once, which is right for one player; with two,
## a press on either would move both heroes. Every input event says which
## device sent it, in InputEvent.device: a controller's number from 0, 16
## (DEVICE_ID_KEYBOARD) for the keyboard and 32 (DEVICE_ID_MOUSE) for the
## mouse. A player on one device takes only that device's presses, and asks
## Input what that device holds; the keyboard's player has the mouse too. A
## player on ALL_DEVICES plays alone, and asks Input as before, noting the
## device they last played with.

## Every device at once: the player plays alone.
const ALL_DEVICES := -1
## The keyboard; its player has the mouse too.
const KEYBOARD := InputEvent.DEVICE_ID_KEYBOARD

## The device this player plays with.
@export_enum("All Devices:-1", "Keyboard:16", "Controller 1:0", "Controller 2:1",
		"Controller 3:2", "Controller 4:3") var device := ALL_DEVICES:
	set(value):
		device = value
		_down.clear()
		_pressed.clear()

## The device the player last played with while on All Devices: the one
## they keep when a second player joins. Pause doesn't count, so a Start
## from another device can mean someone joining.
var last_device := KEYBOARD

# The actions held down on this player's device, as its events said.
var _down: Dictionary[StringName, bool] = {}
# The actions pressed on this player's device since the last physics step
# ended.
var _pressed: Dictionary[StringName, bool] = {}


func _ready() -> void:
	# Last in every physics step, after the hero and everything that reads
	# this, so a press counts for one whole step. Always, so a press in the
	# pause menu is gone by the time the game goes on.
	process_physics_priority = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Until they press something, the device they used in the menus.
	if Prompts.using_controller and Prompts.pad >= 0:
		last_device = Prompts.pad


# A press counts once, when the action goes down: a stick held over sends
# event after event, and a held key repeats.
func _input(event: InputEvent) -> void:
	if device == ALL_DEVICES:
		if from_a_device(event) and not event.is_action_pressed(&"pause") \
				and _presses_an_action(event):
			last_device = device_of(event)
		return
	if not from_a_device(event) or not owns(event.device):
		return
	for action in InputMap.get_actions():
		if event.is_action_pressed(action) and not _down.has(action):
			_down[action] = true
			_pressed[action] = true
		elif event.is_action_released(action):
			_down.erase(action)


func _physics_process(_delta: float) -> void:
	_pressed.clear()


## False for an InputEventAction: on-screen buttons and tests send those,
## and its device, 0 unless set, names no controller.
static func from_a_device(event: InputEvent) -> bool:
	return not event is InputEventAction


## The device that sent `event`, the mouse counted as the keyboard: a player
## has both.
static func device_of(event: InputEvent) -> int:
	return KEYBOARD if event.device == InputEvent.DEVICE_ID_MOUSE else event.device


## True if events from `from_device` are this player's.
func owns(from_device: int) -> bool:
	return device == ALL_DEVICES or from_device == device \
			or (device == KEYBOARD and from_device == InputEvent.DEVICE_ID_MOUSE)


## True on the physics step after the action was pressed on this player's
## device, as Input.is_action_just_pressed() is for every device.
func is_action_just_pressed(action: StringName) -> bool:
	if device == ALL_DEVICES:
		return Input.is_action_just_pressed(action)
	return _pressed.has(action)


## How far the action is held on this player's device, 0 to 1.
func get_action_strength(action: StringName) -> float:
	if device == ALL_DEVICES:
		return Input.get_action_strength(action)
	var most := 0.0
	for event in InputMap.action_get_events(action):
		most = maxf(most, _held(event, InputMap.action_get_deadzone(action)))
	return most


## The way four actions point, as Input.get_vector() gives it, from this
## player's device.
func get_vector(left: StringName, right: StringName, up: StringName, down: StringName) -> Vector2:
	if device == ALL_DEVICES:
		return Input.get_vector(left, right, up, down)
	var way := Vector2(get_action_strength(right) - get_action_strength(left),
			get_action_strength(down) - get_action_strength(up))
	return way.limit_length(1.0)


# True if `event` presses any action.
static func _presses_an_action(event: InputEvent) -> bool:
	for action in InputMap.get_actions():
		if event.is_action_pressed(action):
			return true
	return false


# How far one of an action's bindings is held on this player's device: Input
# keeps each controller's buttons and sticks by its number.
func _held(binding: InputEvent, deadzone: float) -> float:
	if binding is InputEventKey and device == KEYBOARD:
		var key := binding as InputEventKey
		if key.physical_keycode != KEY_NONE:
			return 1.0 if Input.is_physical_key_pressed(key.physical_keycode) else 0.0
		return 1.0 if Input.is_key_pressed(key.keycode) else 0.0
	if binding is InputEventMouseButton and device == KEYBOARD:
		return 1.0 if Input.is_mouse_button_pressed((binding as InputEventMouseButton).button_index) else 0.0
	if binding is InputEventJoypadButton and device != KEYBOARD:
		return 1.0 if Input.is_joy_button_pressed(device, (binding as InputEventJoypadButton).button_index) else 0.0
	if binding is InputEventJoypadMotion and device != KEYBOARD:
		var motion := binding as InputEventJoypadMotion
		var along := Input.get_joy_axis(device, motion.axis) * signf(motion.axis_value)
		return clampf(inverse_lerp(deadzone, 1.0, along), 0.0, 1.0)
	return 0.0
```

`scripts/hud.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The heads-up display, drawn over the 3D view: each player's hearts at the
## top left, in halves (Player 2's, tinted blue, under Player 1's while they
## play), and under them the coins and keys the heroes carry; the map in
## the top right; a banner with the floor's name as a floor starts; and a
## boss's bar along the bottom while it is awake. A heart that loses a half
## gives a shake. Its look is in its own theme, scenes/hud_theme.tres: a type
## variation for each part. What that theme leaves out, the font and its
## size, comes from the UI kit, the project's theme, so large text reaches
## the HUD too.

const ICONS := preload("res://assets/ui/hud_icons.png")
## Where the three hearts are on hud_icons.png (hud_icons.json lists them).
const FULL_REGION := Rect2(0, 0, 16, 16)
const HALF_REGION := Rect2(16, 0, 16, 16)
const EMPTY_REGION := Rect2(32, 0, 16, 16)
## How far a shaken heart goes each way, in pixels, and how long each move
## takes.
const SHAKE: Array[float] = [3.0, -3.0, 2.0, -2.0, 0.0]
const SHAKE_STEP := 0.04
## How long the floor's banner stays up, then how long it takes to fade.
const BANNER_TIME := 2.5
const BANNER_FADE := 0.5

# One picture of each heart, shared by all three, by how many halves it
# holds: none, one or two.
var _pictures: Array[AtlasTexture] = [_icon(EMPTY_REGION), _icon(HALF_REGION), _icon(FULL_REGION)]
# How many halves each row showed last time, to find the heart that lost one.
var _shown: Array[int] = [0, 0]
# The banner's fade, stopped if the next floor comes first.
var _banner_tween: Tween

# Each player's row of hearts, Player 1's first.
@onready var _rows: Array[HBoxContainer] = [$Corner/Hearts, $Corner/Hearts2]
@onready var _coins: Label = $Corner/Pockets/Coins
@onready var _keys: Label = $Corner/Pockets/Keys
@onready var _banner: PanelContainer = $Banner
@onready var _banner_text: Label = $Banner/Text
@onready var _boss_bar: Control = $BossBar
@onready var _boss_name: Label = $BossBar/Name
@onready var _boss_meter: Range = $BossBar/Meter


func _ready() -> void:
	# A heart for every two halves, made here rather than drawn in the scene.
	for row in _rows:
		for halves in range(0, Game.MAX_HEARTS, 2):
			var heart := TextureRect.new()
			heart.mouse_filter = Control.MOUSE_FILTER_IGNORE
			# The offset transform moves a control after its container has
			# placed it, so a shake never fights the row's layout.
			heart.offset_transform_enabled = true
			row.add_child(heart)
	_shown = [Game.hearts(1), Game.hearts(2)]
	Game.changed.connect(_show)
	_show()
	# A run with a seed is on a floor of the dungeon: name it. The banner shows
	# in the editor, to lay it out; a run without a seed hides it.
	Game.floor_changed.connect(_show_floor)
	if Game.seed_text() != "":
		_show_floor()
	else:
		_banner.hide()
	# A boss's bar, from the bus: no node path to the boss.
	Events.boss_woke.connect(_on_boss_woke)
	Events.boss_hurt.connect(_on_boss_hurt)


## Shows Player 2's hearts while two play, and hides them when one does.
func set_players(count: int) -> void:
	_rows[1].visible = count > 1


# Called whenever the hearts, coins or keys change.
func _show() -> void:
	for row in _rows.size():
		var halves := Game.hearts(row + 1)
		for i in _rows[row].get_child_count():
			var heart := _rows[row].get_child(i) as TextureRect
			# Heart i holds halves 2i + 1 and 2i + 2: it is full, half or empty.
			var now := _fill(i, halves)
			heart.texture = _pictures[now]
			if now < _fill(i, _shown[row]):
				_shake(heart)
		_shown[row] = halves
	_coins.text = str(Game.coins())
	_keys.text = str(Game.keys())


# Shows the floor's number and name on the banner for a moment, then fades
# it away.
func _show_floor() -> void:
	_banner_text.text = "Floor %d: %s" % [Game.floor_number(), Game.floor_name(Game.floor_number())]
	_banner.modulate.a = 1.0
	_banner.show()
	if _banner_tween:
		_banner_tween.kill()
	_banner_tween = create_tween()
	_banner_tween.tween_interval(BANNER_TIME)
	_banner_tween.tween_property(_banner, ^"modulate:a", 0.0, BANNER_FADE)
	_banner_tween.tween_callback(_banner.hide)


# A boss woke: its bar shows its name and health.
func _on_boss_woke(boss_name: String, health: int, most: int) -> void:
	_boss_name.text = boss_name
	_on_boss_hurt(health, most)
	_boss_bar.show()


# The bar follows the boss's health, and goes when it is gone.
func _on_boss_hurt(health: int, most: int) -> void:
	_boss_meter.max_value = most
	_boss_meter.value = health
	if health == 0:
		_boss_bar.hide()


# How many of its two halves heart i holds with this many halves in all.
static func _fill(i: int, halves: int) -> int:
	return clampi(halves - 2 * i, 0, 2)


func _shake(heart: Control) -> void:
	var tween := heart.create_tween()
	for x in SHAKE:
		tween.tween_property(heart, ^"offset_transform_position", Vector2(x, 0.0), SHAKE_STEP)


# A picture cut from the icon sheet: an AtlasTexture of its region.
static func _icon(region: Rect2) -> AtlasTexture:
	var icon := AtlasTexture.new()
	icon.atlas = ICONS
	icon.region = region
	return icon
```

`scripts/dungeon.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The dungeon: the scene the game plays in. It draws its 3D at the menus'
## pixel size, so the blocks are pixel art like everything else. The hero
## starts where the save says, and a save records where they stand. A run
## with a seed builds the room the hero is in from the floor's plan, one
## room at a time, and the next when they walk out of a door; the stairs
## take them down to the next floor, and on the last the Warden waits in its
## arena, with music of its own. The Warden's fall wins the run, and a hero
## out of hearts loses it; either way the end screen shows the run's
## numbers. The run's time counts while the dungeon runs. A save made on a
## floor this game no longer makes starts that floor again, and says so.
## Start on a device Player 1 isn't playing with brings in Player 2's hero,
## who leaves from the pause menu, or when out of hearts.

## What the key room and the chest room hold.
const KEY_SCENE := preload("res://scenes/key.tscn")
const CHEST_SCENE := preload("res://scenes/chest.tscn")
## The stairs down, in the middle of the stairs room on every floor but the
## last.
const STAIRS_SCENE := preload("res://scenes/stairs.tscn")
## The last floor's stairs room is the Warden's arena: the plain base room,
## with nothing in the Warden's way.
const ARENA := "res://scenes/room.tscn"
const WARDEN_SCENE := preload("res://scenes/warden.tscn")
const BOSS_MUSIC := preload("res://assets/audio/music_boss.wav")
## The run's numbers, under the end screen's message.
const RUN_NUMBERS := preload("res://scenes/run_numbers.tscn")
## How many coins a chest holds, least and most.
const CHEST_COINS := Vector2i(8, 15)
## What the toast says when a save's floor has changed since it was made.
const FLOOR_CHANGED := "This floor has changed since the save: it starts again."
## Player 2's hero, the sound of their joining, and the pause menu's button
## for leaving.
const HERO_2_SCENE := preload("res://scenes/hero_2.tscn")
const JOIN_SOUND := preload("res://assets/audio/sfx_join.wav")
const LEAVE_TEXT := "Player 2 Leaves"

# The floor's plan, in a run with a seed.
var _plan: FloorPlan
# Where a run starts, the hero's spot in the scene: a new floor starts there.
var _start_spot := Vector3.ZERO
# The floor's own music, to come back to after the Warden.
var _floor_music: AudioStream
# The run is won or lost: nothing saves by itself after that, so Continue
# never comes back to a run that is over.
var _ended := false
# Player 2's hero while they play, or null.
var _hero_2: Hero = null
# The pause menu's Player 2 Leaves, shown while they play.
var _leave_button: Button

@onready var _hero: Hero = $Hero
@onready var _hud: Hud = $Hud
@onready var _camera: FollowCamera = $Camera
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _end_screen: EndScreen = $EndScreen
@onready var _lose_sound: AudioStreamPlayer = $LoseSound
@onready var _win_sound: AudioStreamPlayer = $WinSound
@onready var _stairs_sound: AudioStreamPlayer = $StairsSound
@onready var _music: AudioStreamPlayer = $Music


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	_hero.fell.connect(_on_hero_fell)
	_leave_button = _pause_menu.add_button(LEAVE_TEXT)
	_leave_button.pressed.connect(_leave)
	_pause_menu.show_button(_leave_button, false)
	_start_spot = _hero.position
	_floor_music = _music.stream
	Events.boss_woke.connect(_on_boss_woke)
	if Game.seed_text() != "":
		if not Game.check_plan():
			Toast.show_message(FLOOR_CHANGED)
		_plan = Game.floor_plan(Game.floor_number())
		print("Floor %d of seed %s:\n%s" % [Game.floor_number(), Game.seed_text(), _plan])
		# The scene's own foes are for a run without a seed.
		for child in get_children():
			if child.is_in_group(&"foes"):
				child.free()
		_build_room()
		Events.foe_fell.connect(_on_foe_fell)
		# The pause menu shows the seed as it was typed, to share the run.
		_pause_menu.footer = "Seed: %s" % Game.seed_text()
	# A new run leaves the hero where the scene has them; Continue puts them
	# back where they were.
	if Game.has_spot():
		_hero.place(Game.spot(), Game.heading())
		# The camera looked at the scene's spot in its own _ready; look at the
		# hero's at once instead of gliding there.
		_camera.jump()
	print("Dungeon Dash ready: slot %d, floor %d, %d half hearts, %d coins, %d keys" % [
			Saves.slot, Game.floor_number(), Game.hearts(), Game.coins(), Game.keys()])
	get_window().size_changed.connect(_fit_pixels)
	_fit_pixels()


# Start on a device Player 1 isn't playing with: Player 2 joins on it, and
# the pause menu never hears that Start. The dungeon gets no input while
# paused, so in the pause menu Start only closes it.
func _input(event: InputEvent) -> void:
	if _hero_2 != null or _ended or not PlayerInput.from_a_device(event) \
			or not event.is_action_pressed(&"pause"):
		return
	var device := PlayerInput.device_of(event)
	if device != _hero.input.last_device:
		_join(device)
		get_viewport().set_input_as_handled()


# Paused, the dungeon doesn't process, so the time stops with it.
func _process(delta: float) -> void:
	Game.add_time(delta)


# A run with a seed: the room the hero is in comes from the floor's plan, its
# template with only the doors that lead to rooms, in place of the room
# before, in the floor's blocks. A fight room or the key room gets its foes
# until it is cleared; the key room holds the key, the chest room the chest
# and the stairs room the stairs, or on the last floor the Warden; the door
# to the stairs is locked until a key opens it. The scene's own room is for
# a run without a seed.
func _build_room() -> Room:
	var at := Game.room()
	var path := ARENA if _is_arena(at) else _plan.templates[at]
	var room := (load(path) as PackedScene).instantiate() as Room
	room.open_doors = _plan.doors[at]
	room.palette = Game.palette(Game.floor_number())
	var old := $Room
	remove_child(old)
	old.free()
	room.name = "Room"
	add_child(room)
	move_child(room, 0)
	room.left.connect(_on_room_left)
	Game.set_seen(at)
	var kind := _plan.kinds[at]
	if (kind == FloorPlan.Kind.FIGHT or kind == FloorPlan.Kind.KEY) and not Game.is_cleared(at):
		_fill(room, at)
	if kind == FloorPlan.Kind.KEY and not Game.is_looted(at):
		var key := KEY_SCENE.instantiate() as Pickup
		key.position = Room.MIDDLE
		key.taken.connect(Game.set_looted.bind(at))
		room.add_child(key)
	elif kind == FloorPlan.Kind.CHEST:
		var chest := CHEST_SCENE.instantiate() as Chest
		chest.position = Room.MIDDLE
		var rng := Game.rng_for(Game.floor_number(), "chest")
		chest.coins = rng.randi_range(CHEST_COINS.x, CHEST_COINS.y)
		chest.opened.connect(Game.set_looted.bind(at))
		room.add_child(chest)
		if Game.is_looted(at):
			chest.show_open()
	elif _is_arena(at):
		if not Game.is_cleared(at):
			_add_warden(room)
	elif kind == FloorPlan.Kind.STAIRS:
		_add_stairs(room)
	if at == _plan.lock_room and not Game.is_unlocked():
		var door := room.door_on(_plan.lock_side)
		door.lock()
		door.unlocked.connect(Game.set_unlocked)
	return room


# The stairs down: the stairs block in the floor under the room's middle,
# and the area over it that takes a hero down.
func _add_stairs(room: Room) -> void:
	room.put_block(Vector3i(floori(Room.MIDDLE.x), -1, floori(Room.MIDDLE.z)), "stairs")
	var stairs := STAIRS_SCENE.instantiate() as Area3D
	stairs.position = Room.MIDDLE
	stairs.body_entered.connect(_on_stairs_entered)
	room.add_child(stairs)


# True for the last floor's stairs room: the Warden's arena.
func _is_arena(at: Vector2i) -> bool:
	return _plan.kinds[at] == FloorPlan.Kind.STAIRS and Game.floor_number() == Game.LAST_FLOOR


# The Warden, a metre past the arena's middle, away from its one door, so a
# hero coming in has room.
func _add_warden(room: Room) -> void:
	var door := room.doors()[0]
	var warden := WARDEN_SCENE.instantiate() as Node3D
	warden.position = Room.MIDDLE + door.basis.z
	room.add_child(warden)


# Puts foes from the floor's table on the room's spawn points. The room has
# a generator of its own, so it holds the same foes whichever way the hero
# comes in.
func _fill(room: Room, at: Vector2i) -> void:
	var rng := Game.rng_for(Game.floor_number(), "enemies %d,%d" % [at.x, at.y])
	var spots := room.spawn_points()
	var foes := Game.foe_table(Game.floor_number()).roll(rng)
	for i in mini(foes.size(), spots.size()):
		var foe := foes[i].instantiate() as Node3D
		foe.position = spots[i]
		room.add_child(foe)


# The hero walked out of the door on `side`. The physics step that noticed
# is still running: change rooms once it is done.
func _on_room_left(side: Door.Side) -> void:
	_change_room.call_deferred(side)


# The room beyond the door on `side` takes this one's place. The hero stands
# just inside its door back, facing into the room, and the camera cuts to
# them.
func _change_room(side: Door.Side) -> void:
	Game.set_room(Game.room() + FloorPlan.STEPS[side])
	var room := _build_room()
	var door := room.door_on(((side + 2) % 4) as Door.Side)
	_hero.place(door.entry(), door.basis.z)
	_place_hero_2()
	_camera.jump()


# Player 2's hero comes in beside Player 1's, on the device that pressed
# Start, with their own hearts on the HUD; Player 1 keeps the device they
# last played with. Player 2 out of hearts joins again with full ones.
func _join(device: int) -> void:
	_hero.input.device = _hero.input.last_device
	if Game.hearts(2) == 0:
		Game.add_hearts(Game.MAX_HEARTS, 2)
	_hero_2 = HERO_2_SCENE.instantiate() as Hero
	_hero_2.name = "Hero2"
	add_child(_hero_2)
	_hero_2.input.device = device
	# Beside Player 1, so both show: heroes don't block each other.
	var beside := Vector3.UP.cross(_hero.heading()) * 0.6
	_hero_2.place(_hero.position + beside, _hero.heading())
	_hero_2.fell.connect(_leave)
	_hud.set_players(2)
	_pause_menu.show_button(_leave_button, true)
	Toast.show_message("Player 2 joins", null, JOIN_SOUND)


# Player 2's hero leaves, by the pause menu or out of hearts, and Player 1
# plays on every device again.
func _leave() -> void:
	if _hero_2 == null:
		return
	_hero_2.queue_free()
	_hero_2 = null
	_hero.input.device = PlayerInput.ALL_DEVICES
	_hud.set_players(1)
	_pause_menu.show_button(_leave_button, false)
	Toast.show_message("Player 2 leaves")


# Puts Player 2's hero, if they play, a step from where Player 1's stands.
func _place_hero_2() -> void:
	if _hero_2 != null:
		_hero_2.place(_hero.position + _hero.heading() * 0.6, _hero.heading())


# A hero stepped onto the stairs. As with a door, go down once the physics
# step that noticed is done.
func _on_stairs_entered(_body: Node3D) -> void:
	_go_down.call_deferred()


# Down to the next floor: its plan, its start room, and the hero where a run
# starts, with the camera cut to them.
func _go_down() -> void:
	_stairs_sound.play()
	Game.go_down()
	_plan = Game.floor_plan(Game.floor_number())
	print("Floor %d of seed %s:\n%s" % [Game.floor_number(), Game.seed_text(), _plan])
	_build_room()
	_hero.place(_start_spot, Vector3.BACK)
	_place_hero_2()
	_camera.jump()
	_autosave()


# A boss woke: its music plays.
func _on_boss_woke(_boss_name: String, _health: int, _most: int) -> void:
	_play_music(BOSS_MUSIC)


# Plays `stream` from its start, unless it is playing already.
func _play_music(stream: AudioStream) -> void:
	if _music.stream != stream:
		_music.stream = stream
		_music.play()


# A foe fell, and counts. If it was the Warden, the floor's music comes back
# and the run is won. If no other foe is left, the room is cleared, and
# stays so.
func _on_foe_fell(foe: Node3D) -> void:
	Game.add_felled()
	if foe is Warden:
		_play_music(_floor_music)
		_win()
	for other in get_tree().get_nodes_in_group(&"foes"):
		if other != foe and not other.is_queued_for_deletion():
			return
	Game.set_cleared(Game.room())
	_autosave()


# The window shows the 320x180 menus scaled up a whole number of times: 4 in
# a 1280x720 window, 6 at 1920x1080. Drawing the 3D at one over that keeps
# one 3D pixel the size of one menu pixel at any window size.
func _fit_pixels() -> void:
	var factor := get_window().get_stretch_transform().x.x
	get_viewport().scaling_3d_scale = 1.0 / factor


# Saves the run with the saving icon up, while it is still going: after a
# room is cleared, and at the foot of a staircase.
func _autosave() -> void:
	if not _ended:
		Saves.autosave()


# Just before a save: where the hero stands is where Continue will put them.
func _on_saving() -> void:
	Game.set_spot(_hero.position, _hero.heading())


# The Warden fell: the run is won. The end screen pauses the game, and the
# music with it; the fanfare plays on through the pause.
func _win() -> void:
	_ended = true
	Game.end_run(true)
	_win_sound.play()
	_end_screen.open("Victory", "The Warden falls, and the Ember Vault is still.", "",
			RUN_NUMBERS.instantiate())


# The hero is out of hearts: the run is lost. The end screen pauses the game,
# and the music with it; the sound plays on through the pause.
func _on_hero_fell() -> void:
	_ended = true
	Game.end_run(false)
	_lose_sound.play()
	_end_screen.open("Fallen", "The dungeon keeps you this time.", "",
			RUN_NUMBERS.instantiate())
```

**Why it works:** Player 2's hero is Player 1's scene with three layers'
pictures and one number changed, so every state, sound and hitbox comes
along, and a change to `hero.tscn` reaches both. The number decides whose
hearts a hit takes (`Game.add_hearts(-damage, player)`), and Game keeps
Player 2's as `"hearts_2"`, a key with a default, so a save from before
still loads. `_join()` runs from `_input()`, which the dungeon only gets
while the game runs, so in the pause menu Start just closes it. Player 2
Leaves frees the hero, gives Player 1 every device again, and hides the
row and the button. Until step 37 brings reviving, a Player 2 out of
hearts leaves, and joins again with full hearts.

**Checkpoint:** you need one controller. Press **F5** and start a New
Game with the seed `MOSS`.

1. Walk a step with the keyboard, then press **Esc**: the pause menu
   opens and nobody joins. Resume.
2. Press **Start** on the controller: "Player 2 joins" with its sound, a
   hero in blue beside yours, and a second row of hearts, tinted blue,
   under yours. The keyboard moves only your hero, the controller only
   theirs.

   ![Seed MOSS's start room with two heroes, Player 1 in red and Player 2 in blue, two rows of hearts top left and the toast Player 2 joins](../../docs/img/10/step-35-game.png)

3. Press **Start** on the controller again: the pause menu opens, with
   **Player 2 Leaves** above Return to Title. Choose it: the blue hero
   and their hearts go, and the controller moves your hero again.

   ![The pause menu with Resume, Options, Save, Player 2 Leaves and Return to Title](../../docs/img/10/step-35-game-pause.png)

**If it goes wrong:** *Player 2 joins, but the pause menu opens too:*
the dungeon's `_input()` must call `get_viewport().set_input_as_handled()`
after `_join()`, or the same Start goes on to the pause menu. In a test
run without it, the game was paused the moment Player 2 joined.

**Solution:** [solutions/step-35/](solutions/step-35/)


### Step 36: One camera for two

**Goal:** frame both heroes with the one camera, keep the blocks round
both of them sharp, and hold the two within 8 m of each other with a
leash.

Since step 13 the camera has followed one hero, and since step 11 the
blur has kept the blocks round that hero sharp. With two playing, both should
follow the pair. Each gets a `partner` beside its `target`, and looks at
the middle of the two. The blur also widens its sharp band so that both
heroes are inside it. Every room in this game fits on the screen, so
neither hero can walk out of the picture. The leash is there to keep the
pair together: whoever heads for a door brings their partner along,
instead of leaving them fighting on the far side of the room. In a game
whose world scrolls past the screen's edge, a leash is also what keeps
both heroes on screen: make it the picture's width, less a margin.

**Nodes and settings:**

1. Replace `scripts/follow_camera.gd` and `scripts/depth_blur.gd` with
   the first two blocks of code below. The blur now has a class name,
   DepthBlur, so the dungeon can hold it in a typed variable. Its sharp
   band's width is now **Sharp** in the Inspector, 2 m, which is the
   shader's default; the script sets the shader's `sharp` every frame.
2. Replace `scripts/hero.gd` with the third block. Open
   `scenes/hero.tscn` and select its root, Hero: **Leash** is 8 m. Player
   2's hero inherits it.

   ![hero.tscn with its root selected and Leash, 8.0, boxed in the Inspector](../../docs/img/10/step-36.png)

3. Replace `scripts/dungeon.gd` with the last block: `_pair()` ties the
   two heroes together when Player 2 joins, and unties them when they
   leave.

   ![hero.gd in the script editor at _keep_near_partner, with the file boxed in the FileSystem dock](../../docs/img/10/step-36-script.png)

**Code:** `scripts/follow_camera.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name FollowCamera
extends Camera3D
## The dungeon's camera. It drifts after `target`, or after the middle of
## `target` and `partner` while two play, never turning, and moves only in
## whole texels: steps of exactly one pixel of the 3D picture at the
## spot it looks at, so the blocks' pixels move together instead of
## crawling as it goes. It shakes when Feel asks, by whole texels too.

## The 3D picture is 180 pixels tall (step 5).
const ROWS := 180.0

## What the camera follows.
@export var target: Node3D
## The spot the camera looks at where the scene places it: the room's middle.
@export var centre := Vector3(6.5, 0, 4.5)
## How far the spot looked at may drift from `centre`, in metres: x east and
## west, y north and south.
@export var reach := Vector2(1.5, 1.0)
## How quickly the camera catches up with the target: higher is quicker.
@export var speed := 4.0
## How fast a shake dies away, in texels a second.
@export var shake_fade := 16.0

## The second hero while two play, or null. The camera then looks at the
## middle of the two.
var partner: Node3D = null

var _home := Vector3.ZERO
var _focus := Vector3.ZERO
var _texel := 0.0
# How far the shake throws the picture now, in texels.
var _shake := 0.0


func _ready() -> void:
	_home = position
	# One pixel of the picture, in metres, at the spot looked at: the
	# picture's height at that distance over its rows.
	var depth := _home.distance_to(centre)
	_texel = 2.0 * depth * tan(deg_to_rad(fov) / 2.0) / ROWS
	Feel.shaken.connect(_on_shaken)
	jump()


## Looks at the target's spot at once, without gliding there: for a loaded
## game or a new room.
func jump() -> void:
	_focus = _aim()
	_place()


func _process(delta: float) -> void:
	_focus = _focus.lerp(_aim(), 1.0 - exp(-speed * delta))
	_place()
	_shake = move_toward(_shake, 0.0, shake_fade * delta)
	_jolt()


# Where the camera wants to look: at the target, or the middle of the target
# and the partner, no further than `reach` from the room's middle.
func _aim() -> Vector3:
	if target == null:
		return centre
	var spot := target.global_position
	if partner != null:
		spot = (spot + partner.global_position) / 2.0
	spot -= centre
	return centre + Vector3(clampf(spot.x, -reach.x, reach.x), 0.0,
			clampf(spot.z, -reach.y, reach.y))


# Slides the camera across its own view, never toward the room or away from
# it, so everything keeps its distance in the picture, and only by whole
# texels, so the picture moves by whole pixels.
func _place() -> void:
	var drift := _focus - centre
	# East and west is the camera's own X. Its own Y climbs as it leans back,
	# so to look a metre further south it slides sin(30°) = 0.5 m down that
	# Y; basis.z.y is that sine.
	var across := snappedf(drift.x, _texel)
	var up := snappedf(-drift.z * basis.z.y, _texel)
	position = _home + basis.x * across + basis.y * up


# A bigger shake takes over from a smaller one; a smaller one adds nothing.
func _on_shaken(texels: float) -> void:
	_shake = maxf(_shake, texels)


# Throws the picture a whole number of texels each way, up to the shake's
# size. The offsets move the camera along its own X and Y, as _place() does,
# without touching its position.
func _jolt() -> void:
	var most := roundi(_shake)
	h_offset = randi_range(-most, most) * _texel
	v_offset = randi_range(-most, most) * _texel
```

**Code:** `scripts/depth_blur.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name DepthBlur
extends MeshInstance3D
## A blur over the whole view, sharp round `target` and softer the farther
## a block is in front of it or behind it: depth of field, which
## Compatibility doesn't draw for the camera. The shader does the blurring;
## this keeps it focused on the target, or while two play on the middle of
## the two, with a sharp band wide enough to hold both.

## What the blur keeps sharp.
@export var target: Node3D
## Metres in front of and behind the target that stay sharp.
@export var sharp := 2.0

## The second hero while two play, or null.
var partner: Node3D = null

@onready var _material := material_override as ShaderMaterial


func _process(_delta: float) -> void:
	if target == null:
		return
	var focus := target.global_position
	var band := sharp
	if partner != null:
		focus = (focus + partner.global_position) / 2.0
		# Each hero is half the gap between them from the middle, measured
		# along the ground the way the camera looks, as the shader measures.
		var ahead := -global_basis.z
		ahead = Vector3(ahead.x, 0.0, ahead.z).normalized()
		band += absf((partner.global_position - target.global_position).dot(ahead)) / 2.0
	_material.set_shader_parameter(&"focus", focus)
	_material.set_shader_parameter(&"sharp", band)
```

**Code:** `scripts/hero.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hero
extends CharacterBody3D
## The hero. Their Machine decides what they do, one state at a time; the
## states move them with walk() and stop(), and show it with show_action().
## Their sword's reach is a Hitbox, and hits reach them through a Hurtbox.
## A blow that lands, either way, brings a hit-stop and a shake, and a hit
## throws them back.
## They walk the way the stick or keys point, in eight directions, as the
## camera sees it: up walks away from the camera. Their PlayerInput says
## what their player presses, on their own device. While two play, a leash
## holds them within `leash` metres of their partner.

## Emitted once the hero has fallen for good, out of hearts. The Down state
## emits it, not this script: the @warning_ignore tells the editor that is
## meant.
@warning_ignore("unused_signal")
signal fell

## How long a hit's flash takes to fade, in seconds.
const FLASH_TIME := 0.2
## How long a blow that lands holds the game still: a twentieth of a second.
const HIT_STOP := 0.05
## How far the camera shakes, in texels: for a blow the hero lands, and for
## one they take.
const SHAKE_DEALT := 2.0
const SHAKE_TAKEN := 4.0
## How fast a hit throws the hero back at first, in metres a second, and how
## quickly that dies away, in metres a second each second.
const KNOCKBACK := 6.0
const KNOCKBACK_DRAG := 30.0

## Walking speed, in metres a second.
@export var speed := 3.0
## Whose hero this is: Player 1 or Player 2. Their hearts are that player's.
@export_range(1, 2) var player := 1
## How far the hero may walk from their partner, in metres.
@export var leash := 8.0

## While on, hits can't hurt the hero: during a dodge.
var invulnerable := false
## The way and speed the last hit threw the hero; the Hurt state spends it.
var knockback := Vector3.ZERO
## The other player's hero while two play, or null.
var partner: Hero = null

## What this hero's player presses: their states and anything the hero
## uses ask it, never Input.
@onready var input: PlayerInput = $PlayerInput
@onready var _doll: Doll = $Doll
@onready var _machine: StateMachine = $Machine
@onready var _voice: AudioStreamPlayer = $Voice
@onready var _sword: Hitbox = $SwordHit
@onready var _grace: Timer = $Grace


func _ready() -> void:
	($Hurtbox as Hurtbox).hit.connect(_on_hit)


func _physics_process(delta: float) -> void:
	# The state sets the speed along the ground; falling is the same in every
	# state.
	_machine.physics_update(delta)
	# The sword's reach turns with the hero, so it is in front of them by the
	# time a swing strikes.
	_sword.rotation.y = atan2(heading().x, heading().z)
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * delta
	_keep_near_partner(delta)
	move_and_slide()


## The way the stick or keys point, along the ground, as the camera sees it;
## zero when they rest.
func input_direction() -> Vector3:
	var way := input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	return _from_camera(way)


## Walks the way `direction` points, facing it.
func walk(direction: Vector3) -> void:
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	_doll.heading = direction


## Stands still on the ground.
func stop() -> void:
	velocity.x = 0.0
	velocity.z = 0.0


## Turns to face a way along the ground.
func face(way: Vector3) -> void:
	_doll.heading = way


## Shows an action from its first frame, and returns how long it takes, in
## seconds.
func show_action(action: String) -> float:
	_doll.start(action)
	return _doll.length(action)


## Swings the sword's reach: hurts whatever is in front of the hero now. A
## blow that lands holds the game still a moment and shakes the camera.
func strike() -> void:
	if _sword.strike() > 0:
		Feel.hit_stop(HIT_STOP)
		Feel.shake(SHAKE_DEALT)


## Slides the way the last hit threw the hero, slowing to a stop.
func reel(delta: float) -> void:
	velocity.x = knockback.x
	velocity.z = knockback.z
	knockback = knockback.move_toward(Vector3.ZERO, KNOCKBACK_DRAG * delta)


## Plays a sound from the hero.
func play_sound(stream: AudioStream) -> void:
	_voice.stream = stream
	_voice.play()


## The way the hero faces along the ground.
func heading() -> Vector3:
	return _doll.heading


## Puts the hero somewhere at once, standing still, facing a way along the
## ground.
func place(at: Vector3, way: Vector3) -> void:
	position = at
	velocity = Vector3.ZERO
	_doll.heading = way


# The leash: of the hero's speed away from their partner, only as much is
# kept as takes them to `leash` metres from them this step, so they stop
# there. Speed round the partner or towards them is kept whole. A hit-stop
# holds time still (delta is 0): nothing moves, so nothing to hold.
func _keep_near_partner(delta: float) -> void:
	if partner == null or delta == 0.0:
		return
	var away := global_position - partner.global_position
	away.y = 0.0
	var out := away.normalized()
	var outward := velocity.dot(out)
	var room := maxf(leash - away.length(), 0.0) / delta
	if outward > room:
		velocity -= out * (outward - room)


# A hit reached the hero's hurtbox. During a dodge, for a moment after the
# last hit, or once fallen, it does nothing; else it takes its half hearts,
# flashes the hero white, holds the game still, shakes the camera and sends
# them reeling away from where it came.
func _on_hit(damage: int, from: Vector3) -> void:
	if invulnerable or not _grace.is_stopped() or _machine.state.name == &"Down":
		return
	Game.add_hearts(-damage, player)
	_grace.start()
	var away := global_position - from
	knockback = Vector3(away.x, 0.0, away.z).normalized() * KNOCKBACK
	create_tween().tween_method(_doll.flash, 1.0, 0.0, FLASH_TIME)
	Feel.hit_stop(HIT_STOP)
	Feel.shake(SHAKE_TAKEN)
	_machine.transition_to(&"Hurt")


# A direction on the ground for the stick's or keys' input, as the camera sees
# it: (0, -1), up, is away from the camera.
func _from_camera(way: Vector2) -> Vector3:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return Vector3(way.x, 0.0, way.y)
	var view := camera.global_basis
	var right := Vector3(view.x.x, 0.0, view.x.z).normalized()
	var back := Vector3(view.z.x, 0.0, view.z.z).normalized()
	return right * way.x + back * way.y
```

**Code:** `scripts/dungeon.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The dungeon: the scene the game plays in. It draws its 3D at the menus'
## pixel size, so the blocks are pixel art like everything else. The hero
## starts where the save says, and a save records where they stand. A run
## with a seed builds the room the hero is in from the floor's plan, one
## room at a time, and the next when they walk out of a door; the stairs
## take them down to the next floor, and on the last the Warden waits in its
## arena, with music of its own. The Warden's fall wins the run, and a hero
## out of hearts loses it; either way the end screen shows the run's
## numbers. The run's time counts while the dungeon runs. A save made on a
## floor this game no longer makes starts that floor again, and says so.
## Start on a device Player 1 isn't playing with brings in Player 2's hero,
## who leaves from the pause menu, or when out of hearts. While two play,
## the camera frames both and a leash keeps them close.

## What the key room and the chest room hold.
const KEY_SCENE := preload("res://scenes/key.tscn")
const CHEST_SCENE := preload("res://scenes/chest.tscn")
## The stairs down, in the middle of the stairs room on every floor but the
## last.
const STAIRS_SCENE := preload("res://scenes/stairs.tscn")
## The last floor's stairs room is the Warden's arena: the plain base room,
## with nothing in the Warden's way.
const ARENA := "res://scenes/room.tscn"
const WARDEN_SCENE := preload("res://scenes/warden.tscn")
const BOSS_MUSIC := preload("res://assets/audio/music_boss.wav")
## The run's numbers, under the end screen's message.
const RUN_NUMBERS := preload("res://scenes/run_numbers.tscn")
## How many coins a chest holds, least and most.
const CHEST_COINS := Vector2i(8, 15)
## What the toast says when a save's floor has changed since it was made.
const FLOOR_CHANGED := "This floor has changed since the save: it starts again."
## Player 2's hero, the sound of their joining, and the pause menu's button
## for leaving.
const HERO_2_SCENE := preload("res://scenes/hero_2.tscn")
const JOIN_SOUND := preload("res://assets/audio/sfx_join.wav")
const LEAVE_TEXT := "Player 2 Leaves"

# The floor's plan, in a run with a seed.
var _plan: FloorPlan
# Where a run starts, the hero's spot in the scene: a new floor starts there.
var _start_spot := Vector3.ZERO
# The floor's own music, to come back to after the Warden.
var _floor_music: AudioStream
# The run is won or lost: nothing saves by itself after that, so Continue
# never comes back to a run that is over.
var _ended := false
# Player 2's hero while they play, or null.
var _hero_2: Hero = null
# The pause menu's Player 2 Leaves, shown while they play.
var _leave_button: Button

@onready var _hero: Hero = $Hero
@onready var _hud: Hud = $Hud
@onready var _camera: FollowCamera = $Camera
@onready var _blur: DepthBlur = $Camera/DepthBlur
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _end_screen: EndScreen = $EndScreen
@onready var _lose_sound: AudioStreamPlayer = $LoseSound
@onready var _win_sound: AudioStreamPlayer = $WinSound
@onready var _stairs_sound: AudioStreamPlayer = $StairsSound
@onready var _music: AudioStreamPlayer = $Music


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	_hero.fell.connect(_on_hero_fell)
	_leave_button = _pause_menu.add_button(LEAVE_TEXT)
	_leave_button.pressed.connect(_leave)
	_pause_menu.show_button(_leave_button, false)
	_start_spot = _hero.position
	_floor_music = _music.stream
	Events.boss_woke.connect(_on_boss_woke)
	if Game.seed_text() != "":
		if not Game.check_plan():
			Toast.show_message(FLOOR_CHANGED)
		_plan = Game.floor_plan(Game.floor_number())
		print("Floor %d of seed %s:\n%s" % [Game.floor_number(), Game.seed_text(), _plan])
		# The scene's own foes are for a run without a seed.
		for child in get_children():
			if child.is_in_group(&"foes"):
				child.free()
		_build_room()
		Events.foe_fell.connect(_on_foe_fell)
		# The pause menu shows the seed as it was typed, to share the run.
		_pause_menu.footer = "Seed: %s" % Game.seed_text()
	# A new run leaves the hero where the scene has them; Continue puts them
	# back where they were.
	if Game.has_spot():
		_hero.place(Game.spot(), Game.heading())
		# The camera looked at the scene's spot in its own _ready; look at the
		# hero's at once instead of gliding there.
		_camera.jump()
	print("Dungeon Dash ready: slot %d, floor %d, %d half hearts, %d coins, %d keys" % [
			Saves.slot, Game.floor_number(), Game.hearts(), Game.coins(), Game.keys()])
	get_window().size_changed.connect(_fit_pixels)
	_fit_pixels()


# Start on a device Player 1 isn't playing with: Player 2 joins on it, and
# the pause menu never hears that Start. The dungeon gets no input while
# paused, so in the pause menu Start only closes it.
func _input(event: InputEvent) -> void:
	if _hero_2 != null or _ended or not PlayerInput.from_a_device(event) \
			or not event.is_action_pressed(&"pause"):
		return
	var device := PlayerInput.device_of(event)
	if device != _hero.input.last_device:
		_join(device)
		get_viewport().set_input_as_handled()


# Paused, the dungeon doesn't process, so the time stops with it.
func _process(delta: float) -> void:
	Game.add_time(delta)


# A run with a seed: the room the hero is in comes from the floor's plan, its
# template with only the doors that lead to rooms, in place of the room
# before, in the floor's blocks. A fight room or the key room gets its foes
# until it is cleared; the key room holds the key, the chest room the chest
# and the stairs room the stairs, or on the last floor the Warden; the door
# to the stairs is locked until a key opens it. The scene's own room is for
# a run without a seed.
func _build_room() -> Room:
	var at := Game.room()
	var path := ARENA if _is_arena(at) else _plan.templates[at]
	var room := (load(path) as PackedScene).instantiate() as Room
	room.open_doors = _plan.doors[at]
	room.palette = Game.palette(Game.floor_number())
	var old := $Room
	remove_child(old)
	old.free()
	room.name = "Room"
	add_child(room)
	move_child(room, 0)
	room.left.connect(_on_room_left)
	Game.set_seen(at)
	var kind := _plan.kinds[at]
	if (kind == FloorPlan.Kind.FIGHT or kind == FloorPlan.Kind.KEY) and not Game.is_cleared(at):
		_fill(room, at)
	if kind == FloorPlan.Kind.KEY and not Game.is_looted(at):
		var key := KEY_SCENE.instantiate() as Pickup
		key.position = Room.MIDDLE
		key.taken.connect(Game.set_looted.bind(at))
		room.add_child(key)
	elif kind == FloorPlan.Kind.CHEST:
		var chest := CHEST_SCENE.instantiate() as Chest
		chest.position = Room.MIDDLE
		var rng := Game.rng_for(Game.floor_number(), "chest")
		chest.coins = rng.randi_range(CHEST_COINS.x, CHEST_COINS.y)
		chest.opened.connect(Game.set_looted.bind(at))
		room.add_child(chest)
		if Game.is_looted(at):
			chest.show_open()
	elif _is_arena(at):
		if not Game.is_cleared(at):
			_add_warden(room)
	elif kind == FloorPlan.Kind.STAIRS:
		_add_stairs(room)
	if at == _plan.lock_room and not Game.is_unlocked():
		var door := room.door_on(_plan.lock_side)
		door.lock()
		door.unlocked.connect(Game.set_unlocked)
	return room


# The stairs down: the stairs block in the floor under the room's middle,
# and the area over it that takes a hero down.
func _add_stairs(room: Room) -> void:
	room.put_block(Vector3i(floori(Room.MIDDLE.x), -1, floori(Room.MIDDLE.z)), "stairs")
	var stairs := STAIRS_SCENE.instantiate() as Area3D
	stairs.position = Room.MIDDLE
	stairs.body_entered.connect(_on_stairs_entered)
	room.add_child(stairs)


# True for the last floor's stairs room: the Warden's arena.
func _is_arena(at: Vector2i) -> bool:
	return _plan.kinds[at] == FloorPlan.Kind.STAIRS and Game.floor_number() == Game.LAST_FLOOR


# The Warden, a metre past the arena's middle, away from its one door, so a
# hero coming in has room.
func _add_warden(room: Room) -> void:
	var door := room.doors()[0]
	var warden := WARDEN_SCENE.instantiate() as Node3D
	warden.position = Room.MIDDLE + door.basis.z
	room.add_child(warden)


# Puts foes from the floor's table on the room's spawn points. The room has
# a generator of its own, so it holds the same foes whichever way the hero
# comes in.
func _fill(room: Room, at: Vector2i) -> void:
	var rng := Game.rng_for(Game.floor_number(), "enemies %d,%d" % [at.x, at.y])
	var spots := room.spawn_points()
	var foes := Game.foe_table(Game.floor_number()).roll(rng)
	for i in mini(foes.size(), spots.size()):
		var foe := foes[i].instantiate() as Node3D
		foe.position = spots[i]
		room.add_child(foe)


# The hero walked out of the door on `side`. The physics step that noticed
# is still running: change rooms once it is done.
func _on_room_left(side: Door.Side) -> void:
	_change_room.call_deferred(side)


# The room beyond the door on `side` takes this one's place. The hero stands
# just inside its door back, facing into the room, and the camera cuts to
# them.
func _change_room(side: Door.Side) -> void:
	Game.set_room(Game.room() + FloorPlan.STEPS[side])
	var room := _build_room()
	var door := room.door_on(((side + 2) % 4) as Door.Side)
	_hero.place(door.entry(), door.basis.z)
	_place_hero_2()
	_camera.jump()


# Player 2's hero comes in beside Player 1's, on the device that pressed
# Start, with their own hearts on the HUD; Player 1 keeps the device they
# last played with. Player 2 out of hearts joins again with full ones.
func _join(device: int) -> void:
	_hero.input.device = _hero.input.last_device
	if Game.hearts(2) == 0:
		Game.add_hearts(Game.MAX_HEARTS, 2)
	_hero_2 = HERO_2_SCENE.instantiate() as Hero
	_hero_2.name = "Hero2"
	add_child(_hero_2)
	_hero_2.input.device = device
	# Beside Player 1, so both show: heroes don't block each other.
	var beside := Vector3.UP.cross(_hero.heading()) * 0.6
	_hero_2.place(_hero.position + beside, _hero.heading())
	_hero_2.fell.connect(_leave)
	_pair(_hero_2)
	_hud.set_players(2)
	_pause_menu.show_button(_leave_button, true)
	Toast.show_message("Player 2 joins", null, JOIN_SOUND)


# Player 2's hero leaves, by the pause menu or out of hearts, and Player 1
# plays on every device again.
func _leave() -> void:
	if _hero_2 == null:
		return
	_pair(null)
	_hero_2.queue_free()
	_hero_2 = null
	_hero.input.device = PlayerInput.ALL_DEVICES
	_hud.set_players(1)
	_pause_menu.show_button(_leave_button, false)
	Toast.show_message("Player 2 leaves")


# Ties the two heroes together, or with null unties Player 1: each hero's
# leash holds them near the other, and the camera and the blur frame both.
func _pair(hero_2: Hero) -> void:
	_hero.partner = hero_2
	_camera.partner = hero_2
	_blur.partner = hero_2
	if hero_2 != null:
		hero_2.partner = _hero


# Puts Player 2's hero, if they play, a step from where Player 1's stands.
func _place_hero_2() -> void:
	if _hero_2 != null:
		_hero_2.place(_hero.position + _hero.heading() * 0.6, _hero.heading())


# A hero stepped onto the stairs. As with a door, go down once the physics
# step that noticed is done.
func _on_stairs_entered(_body: Node3D) -> void:
	_go_down.call_deferred()


# Down to the next floor: its plan, its start room, and the hero where a run
# starts, with the camera cut to them.
func _go_down() -> void:
	_stairs_sound.play()
	Game.go_down()
	_plan = Game.floor_plan(Game.floor_number())
	print("Floor %d of seed %s:\n%s" % [Game.floor_number(), Game.seed_text(), _plan])
	_build_room()
	_hero.place(_start_spot, Vector3.BACK)
	_place_hero_2()
	_camera.jump()
	_autosave()


# A boss woke: its music plays.
func _on_boss_woke(_boss_name: String, _health: int, _most: int) -> void:
	_play_music(BOSS_MUSIC)


# Plays `stream` from its start, unless it is playing already.
func _play_music(stream: AudioStream) -> void:
	if _music.stream != stream:
		_music.stream = stream
		_music.play()


# A foe fell, and counts. If it was the Warden, the floor's music comes back
# and the run is won. If no other foe is left, the room is cleared, and
# stays so.
func _on_foe_fell(foe: Node3D) -> void:
	Game.add_felled()
	if foe is Warden:
		_play_music(_floor_music)
		_win()
	for other in get_tree().get_nodes_in_group(&"foes"):
		if other != foe and not other.is_queued_for_deletion():
			return
	Game.set_cleared(Game.room())
	_autosave()


# The window shows the 320x180 menus scaled up a whole number of times: 4 in
# a 1280x720 window, 6 at 1920x1080. Drawing the 3D at one over that keeps
# one 3D pixel the size of one menu pixel at any window size.
func _fit_pixels() -> void:
	var factor := get_window().get_stretch_transform().x.x
	get_viewport().scaling_3d_scale = 1.0 / factor


# Saves the run with the saving icon up, while it is still going: after a
# room is cleared, and at the foot of a staircase.
func _autosave() -> void:
	if not _ended:
		Saves.autosave()


# Just before a save: where the hero stands is where Continue will put them.
func _on_saving() -> void:
	Game.set_spot(_hero.position, _hero.heading())


# The Warden fell: the run is won. The end screen pauses the game, and the
# music with it; the fanfare plays on through the pause.
func _win() -> void:
	_ended = true
	Game.end_run(true)
	_win_sound.play()
	_end_screen.open("Victory", "The Warden falls, and the Ember Vault is still.", "",
			RUN_NUMBERS.instantiate())


# The hero is out of hearts: the run is lost. The end screen pauses the game,
# and the music with it; the sound plays on through the pause.
func _on_hero_fell() -> void:
	_ended = true
	Game.end_run(false)
	_lose_sound.play()
	_end_screen.open("Fallen", "The dungeon keeps you this time.", "",
			RUN_NUMBERS.instantiate())
```

**Why it works:** the camera and the blur keep their `target`, and
`partner` stays null while one plays, so a lone hero is framed as
before. The middle of the two is still held within `reach` of the
room's middle. The blur measures along the ground the way the camera
looks, as its shader does, so each hero is half the gap from the middle
and the band grows by that much. The leash works on the hero's speed
before `move_and_slide()`, so walls still stop them as usual. `dot()`
measures how much of the speed points away from the partner, and only
that part is cut, so walking round the partner or back towards them
stays free. Both heroes wear the leash, so neither can drag the other.

**Checkpoint:** you need one controller. Press **F5** and start a New
Game with the seed `MOSS`.

1. Walk your hero to the west wall with the keyboard, then press
   **Start** on the controller: Player 2 joins beside you.
2. Push the controller's stick right: the blue hero walks east and stops
   just past the east brazier, 8 m from yours, while the camera drifts
   to the middle of the two.

   ![Seed MOSS's start room with Player 1 by the west wall and Player 2 stopped past the east brazier, the camera between them](../../docs/img/10/step-36-game.png)

3. Push the stick down, then left: at the leash the blue hero still
   walks round yours and back towards it.
4. Press **Start** on the controller and choose **Player 2 Leaves**: the
   camera glides back to your hero, who now walks anywhere.

**If it goes wrong:** *Player 2 walks on past 8 m:* in `hero.gd`'s
`_physics_process()`, `_keep_near_partner(delta)` must come before
`move_and_slide()`. After it, the hero has already moved, and the next
frame's state sets the speed afresh, so the leash changes nothing: in a
test run with the two lines swapped, Player 2 walked on until a prop
stopped them 8.42 m away.

**Solution:** [solutions/step-36/](solutions/step-36/)


### Step 37: Playing together

**Goal:** let a partner help a fallen hero up, lose the run only when
both heroes are down, send foes after the nearest hero still standing,
and make the foes tougher for two.

Until now a hero out of hearts lay in Down for good, and Player 2 out of
hearts simply left. Now the Down state watches the partner: if they are
on their feet, within 1.2 m, and press interact, the fallen hero goes to
a new state, Rise. Rise plays the fall backwards, plays `sfx_revive`,
gives back one heart, and keeps hits off until the hero stands. A
cleared room gets a fallen hero up too. Coins and keys need nothing new:
Game has kept one count of each since step 16, so whatever either hero
picks up is for both. Hearts still go to the hero who takes them.

**Nodes and settings:**

1. Replace `scripts/game.gd`, `scripts/doll.gd` and `scripts/hero.gd`
   with the first three blocks of code below. Game gains
   `REVIVE_HEARTS`, the Doll can play an action backwards, and a hero
   can say whether they are down and be helped up.
2. Open `scenes/hero.tscn`, select **Machine** and add a child **Node**
   named `Rise`, below Down. Attach a new script to it,
   `res://scripts/hero_states/rise.gd`, and give it the fourth block. In
   the Inspector, set **Goes To** to two elements, `Idle` and `Run`;
   **Time Limit** to 1.5 (the fall takes 1.04 s); and **Fallback** to
   `Idle`.

   ![hero.tscn with Machine/Rise selected, Goes To unfolded to Idle and Run, and Time Limit, 1.5, boxed](../../docs/img/10/step-37-rise.png)

3. Select **Machine/Down**. Its **Goes To** is empty, as a fallen hero
   used to stay down: add one element, `Rise`. Player 2's hero inherits
   both changes.

   ![hero.tscn with Machine/Down selected and its Goes To unfolded to one element, Rise](../../docs/img/10/step-37.png)

4. Replace `scripts/hero_states/down.gd` with the fifth block, and
   `scripts/foe.gd`, `scripts/pickup.gd` and `scripts/dungeon.gd` with
   the last three.

   ![down.gd in the script editor at physics_update, with the file boxed in the FileSystem dock](../../docs/img/10/step-37-script.png)

**Code:** `scripts/game.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the run's seed, the
## floor and the room the hero is in, the rooms seen, cleared and looted,
## each player's hearts, the coins and keys, where they stand, how many drops the
## run has rolled, and the run's numbers: the foes felled, the time played,
## and whether the hero has been hurt on this floor. It also names the
## floors, makes the run's seeded generators and the plan of each floor,
## keeps the plan's fingerprint, so a save made on a floor this game no
## longer makes starts the floor again, and tells the bus what the
## achievements count. An autoload, reached as Game.

## The hearts, the coins or the keys went up or down. The HUD listens.
signal changed
## The hero moved to another room, or down to another floor. The map listens.
signal room_changed
## The run went down to the next floor. The floor's banner listens.
signal floor_changed

## The save format's version. Raise it when a key changes what it means: an
## older game then counts the newer save as broken instead of misreading it.
## A new key needs no raise, as a save without it loads with its default.
const SAVE_VERSION := 1
## Full health in half hearts: three hearts of two halves each.
const MAX_HEARTS := 6
## The half hearts a fallen hero gets up with: one heart.
const REVIVE_HEARTS := 2
## The room a floor starts in, on the floor's 5 x 5 grid of rooms: the middle.
const START_ROOM := [2, 2]
## The longest seed the keyboard takes: letters, digits and spaces.
const SEED_LENGTH := 12
## The room templates: every scene in this folder is a room a floor can use.
const ROOMS_DIR := "res://scenes/rooms"
## Each floor's foes, floor 1 first.
const FOE_TABLES: Array[String] = ["res://data/foes/cellars.tres",
		"res://data/foes/flooded.tres", "res://data/foes/ember.tres"]
## The floors' names, and the set of blocks each is built from.
const FLOOR_NAMES: Array[String] = ["The Cellars", "The Flooded Halls", "The Ember Vault"]
const PALETTES: Array[String] = ["cellars", "flooded", "ember"]
## The deepest floor: its stairs room is the Warden's arena.
const LAST_FLOOR := 3
## The coins a run must end with for the Hoard achievement.
const HOARD := 100


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: no seed yet ("seed_text" is the seed as typed), floor 1, the
	# middle room, no rooms seen, cleared or looted, the locked door locked,
	# full hearts, empty pockets, the hero where the room puts them ("spot"
	# empty), facing the camera, no drops rolled yet, no foes felled, no time
	# played, not hurt, and no plan's fingerprint yet ("plan" 0). Player 2's
	# hearts are "hearts_2", full until they join.
	Saves.defaults = {"seed": 0, "seed_text": "", "floor": 1, "room": START_ROOM,
			"seen": [], "cleared": [], "looted": [], "unlocked": false,
			"hearts": MAX_HEARTS, "hearts_2": MAX_HEARTS, "coins": 0, "keys": 0, "spot": [],
			"heading": [0.0, 1.0], "drops": 0, "felled": 0, "time": 0.0, "hurt": false,
			"plan": 0}
	# A seed to try a floor with: run the dungeon on its own (F6) with
	# "-- --seed=MOSS" in Project Settings > Editor > Run > Main Run Args.
	# New Game starts a run afresh, so the title's way never sees it.
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--seed="):
			set_seed_text(arg.trim_prefix("--seed="))


## The run's seed: the same seed, the same floors.
func run_seed() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("seed", 0))


## The seed as the player typed it, for the pause menu: "" until one is set.
## A run without a seed (a test, or the dungeon run on its own) plays the
## dungeon scene's own room.
func seed_text() -> String:
	return String(Saves.state.get("seed_text", ""))


## Sets the run's seed from what the player typed. Nothing at all picks a
## number at random, from the global generator: the one roll that should be
## different every time.
func set_seed_text(typed: String) -> void:
	var text := typed.strip_edges()
	if text == "":
		text = str(randi() % 1000000)
	Saves.state["seed_text"] = text
	Saves.state["seed"] = seed_from_text(text)


## The floor the hero is on: 1 the Cellars, 2 the Flooded Halls, 3 the Ember
## Vault.
func floor_number() -> int:
	return int(Saves.state.get("floor", 1))


## A floor's name, for its banner.
func floor_name(on_floor: int) -> String:
	return FLOOR_NAMES[clampi(on_floor, 1, LAST_FLOOR) - 1]


## The set of blocks a floor's rooms are built from: "cellars", "flooded" or
## "ember", as in the blocks' file names.
func palette(on_floor: int) -> String:
	return PALETTES[clampi(on_floor, 1, LAST_FLOOR) - 1]


## Takes the run down to the next floor, from its start, and not yet hurt
## there. Hearts, coins and keys come along. The bus hears that the run
## reached the floor, and if the floor left behind was got through unhurt.
func go_down() -> void:
	_leave_floor()
	Saves.state["floor"] = floor_number() + 1
	Saves.state["hurt"] = false
	_start_floor()
	Events.stat_added.emit(StringName("reached_floor_%d" % floor_number()), 1)
	floor_changed.emit()
	room_changed.emit()


## The room the hero is in, on the floor's 5 x 5 grid of rooms.
func room() -> Vector2i:
	var at: Array = Saves.state.get("room", START_ROOM)
	return Vector2i(int(at[0]), int(at[1]))


## Moves the hero to another room of the floor.
func set_room(at: Vector2i) -> void:
	Saves.state["room"] = [at.x, at.y]
	room_changed.emit()


## True if the hero has been in that room of the floor: the map shows it.
func is_seen(at: Vector2i) -> bool:
	return _cell_text(at) in (Saves.state.get("seen", []) as Array)


## Marks a room of the floor seen.
func set_seen(at: Vector2i) -> void:
	var seen: Array = Saves.state.get("seen", [])
	if not _cell_text(at) in seen:
		seen.append(_cell_text(at))
	Saves.state["seen"] = seen


## True if the hero has cleared that room of the floor: its foes stay gone.
func is_cleared(at: Vector2i) -> bool:
	return _cell_text(at) in (Saves.state.get("cleared", []) as Array)


## Marks a room of the floor cleared.
func set_cleared(at: Vector2i) -> void:
	var cleared: Array = Saves.state.get("cleared", [])
	if not _cell_text(at) in cleared:
		cleared.append(_cell_text(at))
	Saves.state["cleared"] = cleared


## True if that room's prize is taken: the key picked up, or the chest
## opened.
func is_looted(at: Vector2i) -> bool:
	return _cell_text(at) in (Saves.state.get("looted", []) as Array)


## Marks a room's prize taken.
func set_looted(at: Vector2i) -> void:
	var looted: Array = Saves.state.get("looted", [])
	if not _cell_text(at) in looted:
		looted.append(_cell_text(at))
	Saves.state["looted"] = looted


## True once the floor's locked door has been opened with a key.
func is_unlocked() -> bool:
	return bool(Saves.state.get("unlocked", false))


func set_unlocked() -> void:
	Saves.state["unlocked"] = true


## A player's health in half hearts, 0 to MAX_HEARTS: Player 1's, or
## Player 2's.
func hearts(player := 1) -> int:
	return int(Saves.state.get(_hearts_key(player), MAX_HEARTS))


## Heals a player's hero, or hurts them with a negative amount, in half
## hearts. It never goes below none or above full. A hurt to either is
## remembered for the floor.
func add_hearts(amount: int, player := 1) -> void:
	Saves.state[_hearts_key(player)] = clampi(hearts(player) + amount, 0, MAX_HEARTS)
	if amount < 0:
		Saves.state["hurt"] = true
	changed.emit()


func coins() -> int:
	return int(Saves.state.get("coins", 0))


## Adds coins, or takes some away with a negative amount, never below none.
func add_coins(amount: int) -> void:
	Saves.state["coins"] = maxi(coins() + amount, 0)
	changed.emit()


func keys() -> int:
	return int(Saves.state.get("keys", 0))


## Adds keys, or uses some with a negative amount, never below none.
func add_keys(amount: int) -> void:
	Saves.state["keys"] = maxi(keys() + amount, 0)
	changed.emit()


## How many foes the run has felled.
func felled() -> int:
	return int(Saves.state.get("felled", 0))


func add_felled() -> void:
	Saves.state["felled"] = felled() + 1


## How long the run has been played, in seconds: the dungeon adds each
## frame it runs, so the menus and the pause don't count.
func run_time() -> float:
	return float(Saves.state.get("time", 0.0))


func add_time(seconds: float) -> void:
	Saves.state["time"] = run_time() + seconds


## The run is over, won or lost: the bus hears what the achievements count.
## A win also gets the last floor through, and beats the Warden.
func end_run(won: bool) -> void:
	if won:
		_leave_floor()
		Events.stat_added.emit(&"wardens_felled", 1)
	if coins() >= HOARD:
		Events.stat_added.emit(&"hoards", 1)


## True if the save says where the hero stands; false for a new run, which
## starts where the room puts them.
func has_spot() -> bool:
	return (Saves.state.get("spot", []) as Array).size() == 3


## Where the hero stands, in metres.
func spot() -> Vector3:
	var at: Array = Saves.state.get("spot", [0, 0, 0])
	return Vector3(float(at[0]), float(at[1]), float(at[2]))


## The way the hero faces along the ground.
func heading() -> Vector3:
	var way: Array = Saves.state.get("heading", [0.0, 1.0])
	return Vector3(float(way[0]), 0.0, float(way[1]))


## Records where the hero stands and the way they face, so a save puts them
## back there.
func set_spot(at: Vector3, way: Vector3) -> void:
	Saves.state["spot"] = [at.x, at.y, at.z]
	Saves.state["heading"] = [way.x, way.z]


## A generator for one use ("layout", "enemies", "drops") on one floor: the
## same seed, floor and use always give the same numbers, and drawing from
## one use never moves another's.
func rng_for(on_floor: int, use: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_from_text("%d:%d:%s" % [run_seed(), on_floor, use])
	return rng


## True if the floor is the one the save was made on. The save keeps the
## fingerprint of the floor's plan; if this game makes a different plan from
## the same seed (an update added a room template, or changed how floors are
## laid out), the rooms the save names may not be there, so the floor starts
## again, and the hero keeps their hearts, coins and keys. A save from before
## fingerprints ("plan" 0) is taken as it is.
func check_plan() -> bool:
	var saved := int(Saves.state.get("plan", 0))
	var now := plan_fingerprint(floor_number())
	if saved == now or saved == 0:
		Saves.state["plan"] = now
		return true
	_start_floor()
	room_changed.emit()
	return false


## A floor's plan as one number, its fingerprint: the same rooms, doors,
## templates and locked door give the same number, and a change to any of
## them another. It is the plan written out as text and hashed as a seed's
## text is, so it is the same in every version of Godot.
func plan_fingerprint(on_floor: int) -> int:
	var plan := floor_plan(on_floor)
	var text := str(plan)
	for at in plan.templates:
		text += "\n%s %s" % [_cell_text(at), plan.templates[at]]
	text += "\nlock %s %d" % [_cell_text(plan.lock_room), plan.lock_side]
	return seed_from_text(text)


## The rooms of a floor, made from the run's seed: the "layout" stream walks
## them out and the "templates" stream picks each one's scene.
func floor_plan(on_floor: int) -> FloorPlan:
	return FloorPlan.make(rng_for(on_floor, "layout"), rng_for(on_floor, "templates"),
			room_templates())


## Every scene in ROOMS_DIR, in the order of their names, so a seed picks
## the same template on every computer.
func room_templates() -> PackedStringArray:
	var paths := PackedStringArray()
	for file in ResourceLoader.list_directory(ROOMS_DIR):
		if file.ends_with(".tscn"):
			paths.append(ROOMS_DIR.path_join(file))
	paths.sort()
	return paths


## The foes a floor's fight rooms are filled from.
func foe_table(on_floor: int) -> FoeTable:
	return load(FOE_TABLES[clampi(on_floor, 1, FOE_TABLES.size()) - 1]) as FoeTable


## A generator for the next drop. The save counts the run's drops, so its
## nth drop draws the same numbers every time, and a loaded run goes on
## where it was.
func next_drop_rng() -> RandomNumberGenerator:
	var count := int(Saves.state.get("drops", 0))
	Saves.state["drops"] = count + 1
	return rng_for(floor_number(), "drops %d" % count)


## The number a seed's text stands for, as game 09's: digits alone are that
## number; anything else is hashed in capitals, so "Moss" and "MOSS" are the
## same seed.
func seed_from_text(text: String) -> int:
	if text.is_valid_int():
		return text.to_int()
	# FNV-1a, 32 bits: a hash of our own, the same in every version of Godot,
	# and below 2^32, a number the JSON save keeps exactly.
	var number := 2166136261
	for byte in text.to_upper().to_utf8_buffer():
		number = ((number ^ byte) * 16777619) & 0xFFFFFFFF
	return number


# Where a player's hearts are kept: "hearts" for Player 1, as before Player 2
# could join, and "hearts_2".
func _hearts_key(player: int) -> String:
	return "hearts" if player == 1 else "hearts_%d" % player


# A room's cell as text, "3,2": a save keeps text exactly, where JSON would
# turn the numbers of a Vector2i into 3.0 and 2.0.
func _cell_text(at: Vector2i) -> String:
	return "%d,%d" % [at.x, at.y]


# The floor from its start: its first room, none of its rooms seen, cleared
# or looted, its locked door locked, the hero where a run starts, and the
# fingerprint of its plan for the save.
func _start_floor() -> void:
	Saves.state["room"] = START_ROOM.duplicate()
	for list: String in ["seen", "cleared", "looted", "spot"]:
		Saves.state[list] = []
	Saves.state["unlocked"] = false
	Saves.state["plan"] = plan_fingerprint(floor_number())


# The hero is leaving the floor, down the stairs or by beating the Warden:
# got through without a hurt, it counts for Untouched.
func _leave_floor() -> void:
	if not bool(Saves.state.get("hurt", false)):
		Events.stat_added.emit(&"untouched_floors", 1)
```

**Code:** `scripts/doll.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Doll
extends Node3D
## A paper doll in the 3D dungeon. Its children are AnimatedSprite3D layers,
## one per picture (body, tunic, hair, helm, sword), each a billboard that
## turns to face the camera. The doll plays one animation on every layer at
## once, and picks the facing row (down, up, right or left) from where it is
## heading and where the camera looks. Every layer draws with the flash
## shader, so the whole doll can flash white for a hit.

const FLASH_SHADER := preload("res://shaders/sprite_flash.gdshader")

## What the doll is doing, as the animations are named before the facing:
## "idle", "walk", "attack_1" to "attack_3", "dodge", "hurt" and "down".
var action := "idle"
## The way the doll faces in the world, along the ground.
var heading := Vector3.BACK
## The facing row on screen: "down", "up", "right" or "left".
var facing := "down"

var _layers: Array[AnimatedSprite3D] = []
var _playing := &""
var _backwards := false


func _ready() -> void:
	for child in get_children():
		if child is AnimatedSprite3D:
			var layer := child as AnimatedSprite3D
			# Each layer its own material: each shows a picture of its own.
			var material := ShaderMaterial.new()
			material.shader = FLASH_SHADER
			layer.material_override = material
			_layers.append(layer)
	_show()


func _process(_delta: float) -> void:
	_show()
	# Godot gives the layer's own material its picture, but not ours: hand
	# each layer's material the sheet its frame is on.
	for layer in _layers:
		(layer.material_override as ShaderMaterial).set_shader_parameter(&"sprite_texture",
				layer.sprite_frames.get_frame_texture(layer.animation, layer.frame))


## Turns every layer towards white: 0 shows the doll as it is, 1 all white.
func flash(amount: float) -> void:
	for layer in _layers:
		(layer.material_override as ShaderMaterial).set_shader_parameter(&"flash", amount)


## Shows `new_action` from its first frame, even when it is showing already:
## a second hurt starts the hurt again. Backwards, it plays from the frame it
## is on back to the first: getting up is the fall played backwards.
func start(new_action: String, backwards := false) -> void:
	action = new_action
	_backwards = backwards
	_playing = &""
	_show()


## How long `of_action` takes to play once, in seconds: its frames' times
## added up, facing down, on the first layer. Every facing and layer has the
## same times.
func length(of_action: String) -> float:
	var frames := _layers[0].sprite_frames
	var animation := StringName(of_action + "_down")
	var total := 0.0
	for i in frames.get_frame_count(animation):
		total += frames.get_frame_duration(animation, i)
	return total / frames.get_animation_speed(animation)


## The facing row for a heading, seen by a camera with this basis. Across the
## screen wins a tie, so a diagonal shows the side.
static func facing_for(direction: Vector3, view: Basis) -> String:
	var right := Vector3(view.x.x, 0.0, view.x.z).normalized()
	var forward := Vector3(-view.z.x, 0.0, -view.z.z).normalized()
	var across := direction.dot(right)
	var along := direction.dot(forward)
	if absf(across) >= absf(along):
		return "right" if across > 0.0 else "left"
	return "up" if along > 0.0 else "down"


# Plays action_facing on every layer. A new facing for the same action keeps
# the frame it was on, so turning doesn't restart a step; a new action starts
# from its first frame.
func _show() -> void:
	var camera := get_viewport().get_camera_3d()
	if camera != null and heading.length_squared() > 0.0:
		facing = facing_for(heading, camera.global_basis)
	var animation := StringName("%s_%s" % [action, facing])
	if animation == _playing:
		return
	var same_action := _playing.begins_with(action + "_")
	_playing = animation
	for layer in _layers:
		if layer.sprite_frames == null or not layer.sprite_frames.has_animation(animation):
			continue
		var frame := layer.frame
		var progress := layer.frame_progress
		# A speed of -1 plays it backwards; from the end, when it isn't showing.
		layer.play(animation, -1.0 if _backwards else 1.0, _backwards)
		if same_action:
			layer.set_frame_and_progress(frame, progress)
		elif not _backwards:
			layer.set_frame_and_progress(0, 0.0)
```

**Code:** `scripts/hero.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hero
extends CharacterBody3D
## The hero. Their Machine decides what they do, one state at a time; the
## states move them with walk() and stop(), and show it with show_action().
## Their sword's reach is a Hitbox, and hits reach them through a Hurtbox.
## A blow that lands, either way, brings a hit-stop and a shake, and a hit
## throws them back.
## They walk the way the stick or keys point, in eight directions, as the
## camera sees it: up walks away from the camera. Their PlayerInput says
## what their player presses, on their own device. While two play, a leash
## holds them within `leash` metres of their partner.

## Emitted once the hero has fallen, out of hearts: alone, the run is lost;
## with a partner standing, they lie until helped up. The Down state emits
## it, not this script: the @warning_ignore tells the editor that is meant.
@warning_ignore("unused_signal")
signal fell

## How long a hit's flash takes to fade, in seconds.
const FLASH_TIME := 0.2
## How long a blow that lands holds the game still: a twentieth of a second.
const HIT_STOP := 0.05
## How far the camera shakes, in texels: for a blow the hero lands, and for
## one they take.
const SHAKE_DEALT := 2.0
const SHAKE_TAKEN := 4.0
## How fast a hit throws the hero back at first, in metres a second, and how
## quickly that dies away, in metres a second each second.
const KNOCKBACK := 6.0
const KNOCKBACK_DRAG := 30.0

## Walking speed, in metres a second.
@export var speed := 3.0
## Whose hero this is: Player 1 or Player 2. Their hearts are that player's.
@export_range(1, 2) var player := 1
## How far the hero may walk from their partner, in metres.
@export var leash := 8.0

## While on, hits can't hurt the hero: during a dodge.
var invulnerable := false
## The way and speed the last hit threw the hero; the Hurt state spends it.
var knockback := Vector3.ZERO
## The other player's hero while two play, or null.
var partner: Hero = null

## What this hero's player presses: their states and anything the hero
## uses ask it, never Input.
@onready var input: PlayerInput = $PlayerInput
@onready var _doll: Doll = $Doll
@onready var _machine: StateMachine = $Machine
@onready var _voice: AudioStreamPlayer = $Voice
@onready var _sword: Hitbox = $SwordHit
@onready var _grace: Timer = $Grace


func _ready() -> void:
	($Hurtbox as Hurtbox).hit.connect(_on_hit)


func _physics_process(delta: float) -> void:
	# The state sets the speed along the ground; falling is the same in every
	# state.
	_machine.physics_update(delta)
	# The sword's reach turns with the hero, so it is in front of them by the
	# time a swing strikes.
	_sword.rotation.y = atan2(heading().x, heading().z)
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * delta
	_keep_near_partner(delta)
	move_and_slide()


## The way the stick or keys point, along the ground, as the camera sees it;
## zero when they rest.
func input_direction() -> Vector3:
	var way := input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	return _from_camera(way)


## Walks the way `direction` points, facing it.
func walk(direction: Vector3) -> void:
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	_doll.heading = direction


## Stands still on the ground.
func stop() -> void:
	velocity.x = 0.0
	velocity.z = 0.0


## Turns to face a way along the ground.
func face(way: Vector3) -> void:
	_doll.heading = way


## Shows an action from its first frame, or backwards from the frame it is
## on, and returns how long it takes, in seconds.
func show_action(action: String, backwards := false) -> float:
	_doll.start(action, backwards)
	return _doll.length(action)


## Swings the sword's reach: hurts whatever is in front of the hero now. A
## blow that lands holds the game still a moment and shakes the camera.
func strike() -> void:
	if _sword.strike() > 0:
		Feel.hit_stop(HIT_STOP)
		Feel.shake(SHAKE_DEALT)


## Slides the way the last hit threw the hero, slowing to a stop.
func reel(delta: float) -> void:
	velocity.x = knockback.x
	velocity.z = knockback.z
	knockback = knockback.move_toward(Vector3.ZERO, KNOCKBACK_DRAG * delta)


## Plays a sound from the hero.
func play_sound(stream: AudioStream) -> void:
	_voice.stream = stream
	_voice.play()


## The way the hero faces along the ground.
func heading() -> Vector3:
	return _doll.heading


## True while the hero lies fallen, out of hearts.
func is_down() -> bool:
	return _machine.state != null and _machine.state.name == &"Down"


## Helps a fallen hero up, with a heart to go on with. A hero on their feet
## stays as they are.
func revive() -> void:
	if is_down():
		_machine.transition_to(&"Rise")


## Puts the hero somewhere at once, standing still, facing a way along the
## ground.
func place(at: Vector3, way: Vector3) -> void:
	position = at
	velocity = Vector3.ZERO
	_doll.heading = way


# The leash: of the hero's speed away from their partner, only as much is
# kept as takes them to `leash` metres from them this step, so they stop
# there. Speed round the partner or towards them is kept whole. A hit-stop
# holds time still (delta is 0): nothing moves, so nothing to hold.
func _keep_near_partner(delta: float) -> void:
	if partner == null or delta == 0.0:
		return
	var away := global_position - partner.global_position
	away.y = 0.0
	var out := away.normalized()
	var outward := velocity.dot(out)
	var room := maxf(leash - away.length(), 0.0) / delta
	if outward > room:
		velocity -= out * (outward - room)


# A hit reached the hero's hurtbox. During a dodge, for a moment after the
# last hit, or once fallen, it does nothing; else it takes its half hearts,
# flashes the hero white, holds the game still, shakes the camera and sends
# them reeling away from where it came.
func _on_hit(damage: int, from: Vector3) -> void:
	if invulnerable or not _grace.is_stopped() or _machine.state.name == &"Down":
		return
	Game.add_hearts(-damage, player)
	_grace.start()
	var away := global_position - from
	knockback = Vector3(away.x, 0.0, away.z).normalized() * KNOCKBACK
	create_tween().tween_method(_doll.flash, 1.0, 0.0, FLASH_TIME)
	Feel.hit_stop(HIT_STOP)
	Feel.shake(SHAKE_TAKEN)
	_machine.transition_to(&"Hurt")


# A direction on the ground for the stick's or keys' input, as the camera sees
# it: (0, -1), up, is away from the camera.
func _from_camera(way: Vector2) -> Vector3:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return Vector3(way.x, 0.0, way.y)
	var view := camera.global_basis
	var right := Vector3(view.x.x, 0.0, view.x.z).normalized()
	var back := Vector3(view.z.x, 0.0, view.z.z).normalized()
	return right * way.x + back * way.y
```

**Code:** `scripts/hero_states/rise.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## Getting up, helped by a partner: the fall played backwards, the revive
## sound, and a heart to go on with. Hits can't hurt during it.

const SOUND := preload("res://assets/audio/sfx_revive.wav")

var _left := 0.0


func enter(_previous: StringName) -> void:
	var short := Game.REVIVE_HEARTS - Game.hearts(hero.player)
	Game.add_hearts(maxi(short, 0), hero.player)
	hero.invulnerable = true
	hero.play_sound(SOUND)
	_left = hero.show_action("down", true)


func exit() -> void:
	hero.invulnerable = false


func physics_update(delta: float) -> void:
	_left -= delta
	if _left <= 0.0:
		finish()
```

**Code:** `scripts/hero_states/down.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## Fallen, out of hearts. The hero lies still; once the fall has played, the
## hero says so with its `fell` signal. While two play, a partner on their
## feet who stands within REACH metres and presses interact helps them up.

## How near the partner must stand, in metres.
const REACH := 1.2

var _left := 0.0


func enter(_previous: StringName) -> void:
	hero.stop()
	_left = hero.show_action("down")


func physics_update(delta: float) -> void:
	if _left > 0.0:
		_left -= delta
		if _left <= 0.0:
			hero.fell.emit()
	var partner := hero.partner
	if partner != null and not partner.is_down() \
			and hero.global_position.distance_to(partner.global_position) <= REACH \
			and partner.input.is_action_just_pressed(&"interact"):
		hero.revive()
```

**Code:** `scripts/foe.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Foe
extends CharacterBody3D
## What every foe shares: health, a Machine of states, a Hurtbox that takes
## hits and a Hurt state they send it to, knockback, a Voice, finding heroes
## and walking to them along the navigation mesh with its Agent, what it
## leaves when it falls, and the news it gives the bus, Events: when it
## wakes and when it falls. Each kind of foe extends this with its own
## picture and its own moves.

## Emitted when the foe falls to its last hit, just before it is gone.
signal fell

## How long a hit's flash takes to fade, in seconds.
const FLASH_TIME := 0.15
## How fast a hit throws a foe back at first, in metres a second, and how
## quickly that dies away, in metres a second each second.
const KNOCKBACK := 8.0
const KNOCKBACK_DRAG := 30.0

## Hits it takes to fall.
@export var health := 3
## What it may leave when it falls, drawn by weight; none leaves nothing.
@export var drops: LootTable

## The way and speed the last hit threw the foe; its Hurt state spends it.
var knockback := Vector3.ZERO
## True once the foe has noticed a hero: its Machine has left the state it
## starts in, for the first time.
var awake := false

## Its way along the navigation mesh; a flyer has none.
@onready var agent := get_node_or_null(^"Agent") as NavigationAgent3D
@onready var _machine: StateMachine = $Machine
@onready var _voice: AudioStreamPlayer = $Voice


func _ready() -> void:
	($Hurtbox as Hurtbox).hit.connect(_on_hit)
	_machine.state_changed.connect(_on_state_changed)
	fell.connect(_on_fell)


func _physics_process(delta: float) -> void:
	_machine.physics_update(delta)
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * delta
	move_and_slide()


## The nearest hero on their feet, or null if there is none: a hero lying
## down is no threat.
func nearest_hero() -> Node3D:
	var nearest: Node3D = null
	for hero: Hero in get_tree().get_nodes_in_group(&"heroes"):
		if hero.is_down():
			continue
		if nearest == null or distance_to(hero) < distance_to(nearest):
			nearest = hero
	return nearest


## How far away `other` is along the ground, in metres.
func distance_to(other: Node3D) -> float:
	var gap := other.global_position - global_position
	return Vector2(gap.x, gap.z).length()


## The way to `other` along the ground, one metre long.
func way_to(other: Node3D) -> Vector3:
	var gap := other.global_position - global_position
	return Vector3(gap.x, 0.0, gap.z).normalized()


## Walks towards `point` along the navigation mesh at `speed`. Returns true
## once it is there, or as near as the mesh lets it go.
func go_to(point: Vector3, speed: float) -> bool:
	agent.target_position = point
	if agent.is_navigation_finished():
		stop()
		return true
	var way := agent.get_next_path_position() - global_position
	way.y = 0.0
	walk(way.normalized(), speed)
	return false


## Moves the way `direction` points at `speed`, facing it.
func walk(direction: Vector3, speed: float) -> void:
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	face(direction)


## Stands still on the ground.
func stop() -> void:
	velocity.x = 0.0
	velocity.z = 0.0


## Turns the foe's picture to face a way along the ground. Each kind of foe
## does it its own way.
func face(_way: Vector3) -> void:
	pass


## Turns the foe's picture towards white: 0 as it is, 1 all white. Each kind
## of foe does it its own way.
func flash(_amount: float) -> void:
	pass


## Slides the way the last hit threw the foe, slowing to a stop.
func reel(delta: float) -> void:
	velocity.x = knockback.x
	velocity.z = knockback.z
	knockback = knockback.move_toward(Vector3.ZERO, KNOCKBACK_DRAG * delta)


## Plays a sound from the foe.
func play_sound(stream: AudioStream) -> void:
	_voice.stream = stream
	_voice.play()


# A hit reached the foe's hurtbox: it loses health, flashes, and goes to its
# Hurt state, thrown away from where the hit came. A foe already falling
# takes no more.
func _on_hit(damage: int, from: Vector3) -> void:
	if health <= 0:
		return
	health -= damage
	var away := global_position - from
	knockback = Vector3(away.x, 0.0, away.z).normalized() * KNOCKBACK
	create_tween().tween_method(flash, 1.0, 0.0, FLASH_TIME)
	_machine.transition_to(&"Hurt")


# The first time the Machine leaves its first state, the foe has woken:
# it tells the bus, once.
func _on_state_changed(state_name: StringName) -> void:
	if not awake and state_name != _machine.initial_state.name:
		awake = true
		Events.foe_woke.emit(self)


# The foe fell: it leaves its drops and tells the bus.
func _on_fell() -> void:
	_leave_drops()
	Events.foe_fell.emit(self)


# What the foe's table rolls lies on the floor where it fell, in a ring if
# more than one.
func _leave_drops() -> void:
	if drops == null:
		return
	var line := drops.roll(Game.next_drop_rng())
	if line.is_empty() or line["pickup"] == null:
		return
	var count: int = line["count"]
	for i in count:
		var pickup := (line["pickup"] as PackedScene).instantiate() as Node3D
		var ring := Vector3.ZERO
		if count > 1:
			ring = Vector3.RIGHT.rotated(Vector3.UP, TAU * i / count) * 0.4
		pickup.position = Vector3(position.x, 0.0, position.z) + ring
		add_sibling(pickup)
```

**Code:** `scripts/pickup.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Pickup
extends Area3D
## A coin, a heart or a key on the floor, bobbing. The first hero to touch
## it takes it: its coins, half hearts and keys go to the Game, its sound
## plays, and it is gone.

## A hero took it.
signal taken

## What it gives: coins, half hearts and keys.
@export var coins := 0
@export var hearts := 0
@export var keys := 0
## What it sounds like, taken.
@export var sound: AudioStream

@onready var _picture: Sprite3D = $Picture


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	# Up and down, for ever, so it catches the eye.
	var bob := create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	bob.tween_property(_picture, ^"position:y", _picture.position.y + 0.15, 0.5)
	bob.tween_property(_picture, ^"position:y", _picture.position.y, 0.5)


func _on_body_entered(body: Node3D) -> void:
	# Two heroes on the same frame: the first takes it. Hearts heal the hero
	# who took them; coins and keys are both heroes'. A hero lying down takes
	# nothing.
	var hero := body as Hero
	if hero == null or hero.is_down() or is_queued_for_deletion():
		return
	Game.add_coins(coins)
	Game.add_hearts(hearts, hero.player)
	Game.add_keys(keys)
	taken.emit()
	# The sound plays from a player of its own, left behind, which frees
	# itself when done: the pickup is gone at once.
	var voice := AudioStreamPlayer.new()
	voice.stream = sound
	voice.bus = &"Dungeon"
	voice.finished.connect(voice.queue_free)
	add_sibling(voice)
	voice.play()
	queue_free()
```

**Code:** `scripts/dungeon.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The dungeon: the scene the game plays in. It draws its 3D at the menus'
## pixel size, so the blocks are pixel art like everything else. The hero
## starts where the save says, and a save records where they stand. A run
## with a seed builds the room the hero is in from the floor's plan, one
## room at a time, and the next when they walk out of a door; the stairs
## take them down to the next floor, and on the last the Warden waits in its
## arena, with music of its own. The Warden's fall wins the run, and a hero
## out of hearts loses it; either way the end screen shows the run's
## numbers. The run's time counts while the dungeon runs. A save made on a
## floor this game no longer makes starts that floor again, and says so.
## Start on a device Player 1 isn't playing with brings in Player 2's hero,
## who leaves from the pause menu. While two play, the camera frames both, a
## leash keeps them close, a hero out of hearts lies down until their partner
## helps them up or the room is cleared, the run is lost only when both are
## down, and the foes in each new room are tougher.

## What the key room and the chest room hold.
const KEY_SCENE := preload("res://scenes/key.tscn")
const CHEST_SCENE := preload("res://scenes/chest.tscn")
## The stairs down, in the middle of the stairs room on every floor but the
## last.
const STAIRS_SCENE := preload("res://scenes/stairs.tscn")
## The last floor's stairs room is the Warden's arena: the plain base room,
## with nothing in the Warden's way.
const ARENA := "res://scenes/room.tscn"
const WARDEN_SCENE := preload("res://scenes/warden.tscn")
const BOSS_MUSIC := preload("res://assets/audio/music_boss.wav")
## The run's numbers, under the end screen's message.
const RUN_NUMBERS := preload("res://scenes/run_numbers.tscn")
## How many coins a chest holds, least and most.
const CHEST_COINS := Vector2i(8, 15)
## What the toast says when a save's floor has changed since it was made.
const FLOOR_CHANGED := "This floor has changed since the save: it starts again."
## Player 2's hero, the sound of their joining, and the pause menu's button
## for leaving.
const HERO_2_SCENE := preload("res://scenes/hero_2.tscn")
const JOIN_SOUND := preload("res://assets/audio/sfx_join.wav")
const LEAVE_TEXT := "Player 2 Leaves"
## How many times the hits a foe takes to fall, in a room entered while two
## play; rounded up.
const TWO_PLAYER_HEALTH := 1.5

# The floor's plan, in a run with a seed.
var _plan: FloorPlan
# Where a run starts, the hero's spot in the scene: a new floor starts there.
var _start_spot := Vector3.ZERO
# The floor's own music, to come back to after the Warden.
var _floor_music: AudioStream
# The run is won or lost: nothing saves by itself after that, so Continue
# never comes back to a run that is over.
var _ended := false
# Player 2's hero while they play, or null.
var _hero_2: Hero = null
# The pause menu's Player 2 Leaves, shown while they play.
var _leave_button: Button

@onready var _hero: Hero = $Hero
@onready var _hud: Hud = $Hud
@onready var _camera: FollowCamera = $Camera
@onready var _blur: DepthBlur = $Camera/DepthBlur
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _end_screen: EndScreen = $EndScreen
@onready var _lose_sound: AudioStreamPlayer = $LoseSound
@onready var _win_sound: AudioStreamPlayer = $WinSound
@onready var _stairs_sound: AudioStreamPlayer = $StairsSound
@onready var _music: AudioStreamPlayer = $Music


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	_hero.fell.connect(_on_hero_fell)
	_leave_button = _pause_menu.add_button(LEAVE_TEXT)
	_leave_button.pressed.connect(_leave)
	_pause_menu.show_button(_leave_button, false)
	_start_spot = _hero.position
	_floor_music = _music.stream
	Events.boss_woke.connect(_on_boss_woke)
	if Game.seed_text() != "":
		if not Game.check_plan():
			Toast.show_message(FLOOR_CHANGED)
		_plan = Game.floor_plan(Game.floor_number())
		print("Floor %d of seed %s:\n%s" % [Game.floor_number(), Game.seed_text(), _plan])
		# The scene's own foes are for a run without a seed.
		for child in get_children():
			if child.is_in_group(&"foes"):
				child.free()
		_build_room()
		Events.foe_fell.connect(_on_foe_fell)
		# The pause menu shows the seed as it was typed, to share the run.
		_pause_menu.footer = "Seed: %s" % Game.seed_text()
	# A new run leaves the hero where the scene has them; Continue puts them
	# back where they were.
	if Game.has_spot():
		_hero.place(Game.spot(), Game.heading())
		# The camera looked at the scene's spot in its own _ready; look at the
		# hero's at once instead of gliding there.
		_camera.jump()
	# A save made while Player 1 lay down, with Player 2 on their feet, brings
	# them back standing, with a heart.
	if Game.hearts() == 0:
		Game.add_hearts(Game.REVIVE_HEARTS)
	print("Dungeon Dash ready: slot %d, floor %d, %d half hearts, %d coins, %d keys" % [
			Saves.slot, Game.floor_number(), Game.hearts(), Game.coins(), Game.keys()])
	get_window().size_changed.connect(_fit_pixels)
	_fit_pixels()


# Start on a device Player 1 isn't playing with: Player 2 joins on it, and
# the pause menu never hears that Start. The dungeon gets no input while
# paused, so in the pause menu Start only closes it.
func _input(event: InputEvent) -> void:
	if _hero_2 != null or _ended or not PlayerInput.from_a_device(event) \
			or not event.is_action_pressed(&"pause"):
		return
	var device := PlayerInput.device_of(event)
	if device != _hero.input.last_device:
		_join(device)
		get_viewport().set_input_as_handled()


# Paused, the dungeon doesn't process, so the time stops with it.
func _process(delta: float) -> void:
	Game.add_time(delta)


# A run with a seed: the room the hero is in comes from the floor's plan, its
# template with only the doors that lead to rooms, in place of the room
# before, in the floor's blocks. A fight room or the key room gets its foes
# until it is cleared; the key room holds the key, the chest room the chest
# and the stairs room the stairs, or on the last floor the Warden; the door
# to the stairs is locked until a key opens it. The scene's own room is for
# a run without a seed.
func _build_room() -> Room:
	var at := Game.room()
	var path := ARENA if _is_arena(at) else _plan.templates[at]
	var room := (load(path) as PackedScene).instantiate() as Room
	room.open_doors = _plan.doors[at]
	room.palette = Game.palette(Game.floor_number())
	var old := $Room
	remove_child(old)
	old.free()
	room.name = "Room"
	add_child(room)
	move_child(room, 0)
	room.left.connect(_on_room_left)
	Game.set_seen(at)
	var kind := _plan.kinds[at]
	if (kind == FloorPlan.Kind.FIGHT or kind == FloorPlan.Kind.KEY) and not Game.is_cleared(at):
		_fill(room, at)
	if kind == FloorPlan.Kind.KEY and not Game.is_looted(at):
		var key := KEY_SCENE.instantiate() as Pickup
		key.position = Room.MIDDLE
		key.taken.connect(Game.set_looted.bind(at))
		room.add_child(key)
	elif kind == FloorPlan.Kind.CHEST:
		var chest := CHEST_SCENE.instantiate() as Chest
		chest.position = Room.MIDDLE
		var rng := Game.rng_for(Game.floor_number(), "chest")
		chest.coins = rng.randi_range(CHEST_COINS.x, CHEST_COINS.y)
		chest.opened.connect(Game.set_looted.bind(at))
		room.add_child(chest)
		if Game.is_looted(at):
			chest.show_open()
	elif _is_arena(at):
		if not Game.is_cleared(at):
			_add_warden(room)
	elif kind == FloorPlan.Kind.STAIRS:
		_add_stairs(room)
	if at == _plan.lock_room and not Game.is_unlocked():
		var door := room.door_on(_plan.lock_side)
		door.lock()
		door.unlocked.connect(Game.set_unlocked)
	return room


# The stairs down: the stairs block in the floor under the room's middle,
# and the area over it that takes a hero down.
func _add_stairs(room: Room) -> void:
	room.put_block(Vector3i(floori(Room.MIDDLE.x), -1, floori(Room.MIDDLE.z)), "stairs")
	var stairs := STAIRS_SCENE.instantiate() as Area3D
	stairs.position = Room.MIDDLE
	stairs.body_entered.connect(_on_stairs_entered)
	room.add_child(stairs)


# True for the last floor's stairs room: the Warden's arena.
func _is_arena(at: Vector2i) -> bool:
	return _plan.kinds[at] == FloorPlan.Kind.STAIRS and Game.floor_number() == Game.LAST_FLOOR


# The Warden, a metre past the arena's middle, away from its one door, so a
# hero coming in has room.
func _add_warden(room: Room) -> void:
	var door := room.doors()[0]
	var warden := WARDEN_SCENE.instantiate() as Node3D
	warden.position = Room.MIDDLE + door.basis.z
	room.add_child(warden)


# Puts foes from the floor's table on the room's spawn points. The room has
# a generator of its own, so it holds the same foes whichever way the hero
# comes in.
func _fill(room: Room, at: Vector2i) -> void:
	var rng := Game.rng_for(Game.floor_number(), "enemies %d,%d" % [at.x, at.y])
	var spots := room.spawn_points()
	var foes := Game.foe_table(Game.floor_number()).roll(rng)
	for i in mini(foes.size(), spots.size()):
		var foe := foes[i].instantiate() as Foe
		foe.position = spots[i]
		if _hero_2 != null:
			foe.health = ceili(foe.health * TWO_PLAYER_HEALTH)
		room.add_child(foe)


# The hero walked out of the door on `side`. The physics step that noticed
# is still running: change rooms once it is done.
func _on_room_left(side: Door.Side) -> void:
	_change_room.call_deferred(side)


# The room beyond the door on `side` takes this one's place. The hero stands
# just inside its door back, facing into the room, and the camera cuts to
# them.
func _change_room(side: Door.Side) -> void:
	Game.set_room(Game.room() + FloorPlan.STEPS[side])
	var room := _build_room()
	var door := room.door_on(((side + 2) % 4) as Door.Side)
	_hero.place(door.entry(), door.basis.z)
	_place_hero_2()
	_camera.jump()


# Player 2's hero comes in beside Player 1's, on the device that pressed
# Start, with their own hearts on the HUD; Player 1 keeps the device they
# last played with. Player 2 who left out of hearts joins again with full
# ones.
func _join(device: int) -> void:
	_hero.input.device = _hero.input.last_device
	if Game.hearts(2) == 0:
		Game.add_hearts(Game.MAX_HEARTS, 2)
	_hero_2 = HERO_2_SCENE.instantiate() as Hero
	_hero_2.name = "Hero2"
	add_child(_hero_2)
	_hero_2.input.device = device
	# Beside Player 1, so both show: heroes don't block each other.
	var beside := Vector3.UP.cross(_hero.heading()) * 0.6
	_hero_2.place(_hero.position + beside, _hero.heading())
	_hero_2.fell.connect(_on_hero_fell)
	_pair(_hero_2)
	_hud.set_players(2)
	_pause_menu.show_button(_leave_button, true)
	Toast.show_message("Player 2 joins", null, JOIN_SOUND)


# Player 2's hero leaves, by the pause menu, and Player 1 plays on every
# device again. If Player 1 lies down, alone now, the run is lost.
func _leave() -> void:
	if _hero_2 == null:
		return
	_pair(null)
	_hero_2.queue_free()
	_hero_2 = null
	_hero.input.device = PlayerInput.ALL_DEVICES
	_hud.set_players(1)
	_pause_menu.show_button(_leave_button, false)
	Toast.show_message("Player 2 leaves")
	if _hero.is_down():
		_on_hero_fell()


# Ties the two heroes together, or with null unties Player 1: each hero's
# leash holds them near the other, and the camera and the blur frame both.
func _pair(hero_2: Hero) -> void:
	_hero.partner = hero_2
	_camera.partner = hero_2
	_blur.partner = hero_2
	if hero_2 != null:
		hero_2.partner = _hero


# Puts Player 2's hero, if they play, a step from where Player 1's stands.
func _place_hero_2() -> void:
	if _hero_2 != null:
		_hero_2.place(_hero.position + _hero.heading() * 0.6, _hero.heading())


# A hero stepped onto the stairs. As with a door, go down once the physics
# step that noticed is done.
func _on_stairs_entered(_body: Node3D) -> void:
	_go_down.call_deferred()


# Down to the next floor: its plan, its start room, and the hero where a run
# starts, with the camera cut to them.
func _go_down() -> void:
	_stairs_sound.play()
	Game.go_down()
	_plan = Game.floor_plan(Game.floor_number())
	print("Floor %d of seed %s:\n%s" % [Game.floor_number(), Game.seed_text(), _plan])
	_build_room()
	_hero.place(_start_spot, Vector3.BACK)
	_place_hero_2()
	_camera.jump()
	_autosave()


# A boss woke: its music plays.
func _on_boss_woke(_boss_name: String, _health: int, _most: int) -> void:
	_play_music(BOSS_MUSIC)


# Plays `stream` from its start, unless it is playing already.
func _play_music(stream: AudioStream) -> void:
	if _music.stream != stream:
		_music.stream = stream
		_music.play()


# A foe fell, and counts. If it was the Warden, the floor's music comes back
# and the run is won. If no other foe is left, the room is cleared, and
# stays so; while two play, a hero lying down gets up.
func _on_foe_fell(foe: Node3D) -> void:
	Game.add_felled()
	if foe is Warden:
		_play_music(_floor_music)
		_win()
	for other in get_tree().get_nodes_in_group(&"foes"):
		if other != foe and not other.is_queued_for_deletion():
			return
	Game.set_cleared(Game.room())
	if _hero_2 != null:
		_hero.revive()
		_hero_2.revive()
	_autosave()


# The window shows the 320x180 menus scaled up a whole number of times: 4 in
# a 1280x720 window, 6 at 1920x1080. Drawing the 3D at one over that keeps
# one 3D pixel the size of one menu pixel at any window size.
func _fit_pixels() -> void:
	var factor := get_window().get_stretch_transform().x.x
	get_viewport().scaling_3d_scale = 1.0 / factor


# Saves the run with the saving icon up, while it is still going: after a
# room is cleared, and at the foot of a staircase.
func _autosave() -> void:
	if not _ended:
		Saves.autosave()


# Just before a save: where the hero stands is where Continue will put them.
func _on_saving() -> void:
	Game.set_spot(_hero.position, _hero.heading())


# The Warden fell: the run is won. The end screen pauses the game, and the
# music with it; the fanfare plays on through the pause.
func _win() -> void:
	_ended = true
	Game.end_run(true)
	_win_sound.play()
	_end_screen.open("Victory", "The Warden falls, and the Ember Vault is still.", "",
			RUN_NUMBERS.instantiate())


# A hero has fallen, out of hearts. Alone, the run is lost; with two, only
# once both are down, as while one stands they can help the other up. The
# end screen pauses the game, and the music with it; the sound plays on
# through the pause.
func _on_hero_fell() -> void:
	if _ended or (_hero_2 != null and not (_hero.is_down() and _hero_2.is_down())):
		return
	_ended = true
	Game.end_run(false)
	_lose_sound.play()
	_end_screen.open("Fallen", "The dungeon keeps you this time.", "",
			RUN_NUMBERS.instantiate())
```

**Why it works:** the Down state already runs every physics frame, and
since step 36 the hero knows their partner, whose PlayerInput (step 34)
says what their own player pressed, so helping needs no new node. The
Machine only takes a state where its **Goes To** allows, which is why
Down must list Rise. Rise is a timed state like Attack: if it never
finishes, the watchdog sends the hero to its Fallback. Played backwards
(a speed of -1), the fall starts from the frame the hero lies on and
stops on its first. `nearest_hero()` skips a hero who is down, and every
foe's states already cope when it finds nobody. Alone, `fell`
still ends the run at once, as in step 28; with two, the dungeon waits
until both are down, or until Player 2 leaves a fallen Player 1. The
Warden keeps its health, as its phases are set by it.

**Checkpoint:** you need one controller. Press **F5**, start a New Game
with the seed `MOSS`, and press **Start** on the controller.

1. Walk both heroes east into the fight room, a blob and an archer. For
   two, the blob takes five hits to fall instead of three, and the
   archer three instead of two.
2. Let the foes knock the blue hero out of hearts: they fall and lie
   still, their row of hearts is empty, the run goes on, and the foes
   turn to your hero.
3. Walk beside them and press **E**: they get up as the fall plays
   backwards, with the revive sound and one heart.

   ![Seed MOSS's start room with Player 1 standing beside Player 2, who lies on the floor with no hearts left](../../docs/img/10/step-37-game.png)

4. Let both heroes fall: the end screen says Fallen.

**If it goes wrong:** *pressing E beside the fallen hero does nothing,
and the Output says "Hero2 Machine: Down may not go to Rise":* add
`Rise` to **Machine/Down**'s **Goes To** in `hero.tscn`. In a test run
without it, the Machine refused every attempt and the hero stayed down.

**Solution:** [solutions/step-37/](solutions/step-37/)


### Step 38: Prompts for each player

**Goal:** show each player, over their hero's head, what they can do
there and the key or button that does it, on their own device.

The shell's PromptHint shows an action's binding for the device the
player used last. That is right for one player. With a keyboard player
and a controller player, every prompt would flip each time either of
them pressed something. A PromptHint now gets a **Device**, as the
hero's PlayerInput has. On Last Used (-1) it works as before; on one
device it always shows that device's binding. Prompts also learns each
controller's own brand, so a PlayStation pad and an Xbox pad each show
their own glyphs. Then the game uses it:

- each Reach names what using it does (its **Verb**: Open on a chest,
  Unlock on a locked door);
- a hero's `offer()` says what they can do where they stand: Help up
  beside a fallen partner, otherwise a Reach's verb;
- the HUD puts each player's prompt over their hero's head.

**Nodes and settings:**

1. Replace `shell/prompts.gd` and `shell/prompt_hint.gd` with the first
   two blocks of code below:
   - Prompts gains `brand_for()`, and its button names and glyphs can
     be asked for any brand;
   - PromptHint gains **Device**, and its **Text** can change while it
     shows.

   Then open `shell/prompt_hint.tscn` and set **Mouse > Filter** to
   Ignore on **PromptHint**, **Key** and **Glyph** (the two labels
   already ignore the mouse). Since step 16 every control on the HUD
   lets clicks through to the game, and the prompts are about to join
   it.
2. Replace `scripts/reach.gd`, `scripts/chest.gd` and `scripts/door.gd`
   with the next three blocks. Open `scenes/chest.tscn`, select
   **Reach** and set its new **Verb** to `Open`. Leave the Verb of the
   door's **Lock/Reach** empty: the door sets it to Unlock while it is
   locked. An empty verb offers nothing.

   ![chest.tscn with Reach selected and its Verb, Open, boxed in the Inspector](../../docs/img/10/step-38-chest.png)

3. Replace `scripts/hero.gd` and `scripts/hero_states/down.gd` with the
   next two blocks. Help up's distance, 1.2 m, moves from the Down state
   to the hero, so that the hero's offer and the Down state use the same
   number.
4. Open `scenes/hud.tscn`. Drag `shell/prompt_hint.tscn` from the
   FileSystem dock onto **Hud** twice, and name the two `Prompt1` and
   `Prompt2`. Drag both above **Corner**, so that the HUD's panels
   draw over them. Hide both with their eye icons. Leave **Device** on
   Last Used and **Text** as it is: the dungeon sets them.

   ![hud.tscn with Prompt1 and Prompt2 above Corner, and Prompt2's Device, Last Used, boxed in the Inspector](../../docs/img/10/step-38.png)

5. Replace `scripts/hud.gd` and `scripts/dungeon.gd` with the last two
   blocks.

   ![dungeon.gd in the script editor at _show_prompt, with the file boxed in the FileSystem dock](../../docs/img/10/step-38-script.png)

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
## last, and from its name and maker, which brand it is. With two players,
## each on their own controller, each brand can be asked for by number.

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


## The brand whose glyphs a prompt for one controller shows, by its device
## number: the one picked in Options, or on Auto that controller's own, from
## its maker's ID or its name. Two players can hold two brands.
func brand_for(device: int) -> Brand:
	if Settings.prompt_style != Brand.UNKNOWN:
		return Settings.prompt_style as Brand
	if device == pad:
		return brand
	return brand_of(Input.get_joy_name(device), Input.get_joy_info(device))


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


## A controller button's name as a brand prints it, such as "A", "Cross" or
## "RB": the shown brand, or `for_brand` if it is given.
func button_name(button: JoyButton, for_brand: int = -1) -> String:
	var names: Dictionary = BRAND_BUTTONS.get(_brand_or_shown(for_brand), {})
	if names.has(button):
		return names[button]
	if PAD_NAMES.has(button):
		return PAD_NAMES[button]
	return "Button %d" % button


## A controller button's glyph, or null if it has none: from the shown
## brand's row of BRAND_ICONS (or `for_brand`'s, if it is given), or from the
## course's glyphs for a controller of no known brand.
func button_glyph(button: JoyButton, for_brand: int = -1) -> Texture2D:
	var shown := _brand_or_shown(for_brand)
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
## if it has no button: as the shown brand prints it, or `for_brand`.
func pad_name(action: StringName, for_brand: int = -1) -> String:
	var buttons := Settings.bindings(action, true)
	if buttons.is_empty():
		return ""
	return button_name((buttons[0] as InputEventJoypadButton).button_index, for_brand)


## The glyph of the controller button bound to an action, or null if it has
## no button or the button has no glyph: the shown brand's, or `for_brand`'s.
func pad_glyph(action: StringName, for_brand: int = -1) -> Texture2D:
	var buttons := Settings.bindings(action, true)
	if buttons.is_empty():
		return null
	return button_glyph((buttons[0] as InputEventJoypadButton).button_index, for_brand)


# `for_brand` as a Brand, or the shown brand for -1.
func _brand_or_shown(for_brand: int) -> Brand:
	return shown_brand() if for_brand < 0 else for_brand as Brand
```

**Code:** `shell/prompt_hint.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name PromptHint
extends HBoxContainer
## A button prompt: what to press for an action, then what it does, such as
## a keycap reading "E" and "Deliver". It shows the controller's button
## instead after the player last used a controller, and the new binding
## after the player changes one in Options > Controls. A prompt for one
## player of two shows their own device's binding, whatever was used last.

## The action to show the binding of.
@export var action: StringName = &"interact"
## What the action does, shown after the key or button.
@export var text := "Deliver":
	set(value):
		text = value
		if is_node_ready():
			_text.text = value
## Whose binding it shows: Last Used follows the device the player used last;
## a device number always shows that device's, the keyboard's or that
## controller's, in its own brand.
@export_enum("Last Used:-1", "Keyboard:16", "Controller 1:0", "Controller 2:1",
		"Controller 3:2", "Controller 4:3") var device := -1:
	set(value):
		device = value
		if is_node_ready():
			refresh()

@onready var _key: PanelContainer = $Key
@onready var _key_name: Label = $Key/KeyName
@onready var _glyph: TextureRect = $Glyph
@onready var _text: Label = $Text


func _ready() -> void:
	_text.text = text
	Prompts.changed.connect(refresh)
	refresh()


## Shows the key or the button, for its device or the device the player
## used last: the button's glyph, or its name on the keycap if the atlas has
## no glyph for it. An action with no button falls back to its key.
func refresh() -> void:
	var on_pad := Prompts.using_controller
	# -1 asks for the shown brand, as before.
	var brand := -1
	if device != -1:
		on_pad = device != InputEvent.DEVICE_ID_KEYBOARD and device != InputEvent.DEVICE_ID_MOUSE
		if on_pad:
			brand = Prompts.brand_for(device)
	var glyph: Texture2D = null
	var label := Prompts.key_name(action)
	if on_pad and Prompts.pad_name(action, brand) != "":
		glyph = Prompts.pad_glyph(action, brand)
		label = Prompts.pad_name(action, brand)
	_glyph.texture = glyph
	_glyph.visible = glyph != null
	_key_name.text = label
	_key.visible = glyph == null
```

**Code:** `scripts/reach.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Reach
extends Area3D
## The space round something a hero can use, such as a chest or a locked
## door: a hero inside it who presses interact, on their own device, uses
## it. It watches the heroes' layer only. Its verb, what using it does, is
## what a hero inside is offered on their prompt. Every Reach is in the
## group "reaches", so a hero can find the ones round them.

## A hero inside pressed interact.
signal used(hero: Node3D)

## What a hero does with it, such as "Open", shown on their prompt; empty
## while there is nothing to do, such as at an open chest.
@export var verb := ""


func _ready() -> void:
	add_to_group(&"reaches")


func _physics_process(_delta: float) -> void:
	for body in get_overlapping_bodies():
		var hero := body as Hero
		if hero != null and hero.input.is_action_just_pressed(&"interact"):
			used.emit(hero)
			return
```

**Code:** `scripts/chest.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Chest
extends StaticBody3D
## The chest room's treasure. A hero who stands by it and presses interact
## opens it, once: its coins go to the Game, the lid opens and it creaks.
## Its Reach offers "Open" until then, and nothing after.

## Opened by a hero: the room's treasure is taken.
signal opened

## The picture's region on dungeon_props.png, closed and open.
const CLOSED := Rect2(64, 32, 32, 32)
const OPEN := Rect2(96, 32, 32, 32)

## The coins inside.
@export var coins := 10

var is_open := false

@onready var _picture: Sprite3D = $Picture
@onready var _voice: AudioStreamPlayer = $Voice


func _ready() -> void:
	($Reach as Reach).used.connect(_on_used)


## Shows the chest open, as one already emptied is: nothing more to do.
func show_open() -> void:
	is_open = true
	_picture.region_rect = OPEN
	($Reach as Reach).verb = ""


func _on_used(_hero: Node3D) -> void:
	if is_open:
		return
	show_open()
	Game.add_coins(coins)
	_voice.play()
	opened.emit()
```

**Code:** `scripts/door.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Door
extends Node3D
## A doorway in the middle of one side of a room: its bars, the light that
## comes through it, Entry, where a hero who comes in by it stands, Exit, an
## area in the niche beyond the bars that tells when a hero walks out, and
## Lock, a locked door that the floor may put in the gap. It sits on the
## wall's inner face with its +Z pointing into the room, the side the bars
## keep clear. A room walls up each door the floor doesn't open.

## A hero walked out through the doorway, into the niche beyond it.
signal crossed
## A hero with a key unlocked the door.
signal unlocked

## The sides of a room, in the order of Room's open_doors flags.
enum Side { NORTH, EAST, SOUTH, WEST }

## What the locked door offers a hero by it, on their prompt.
const LOCK_VERB := "Unlock"

## Which side of the room it is on.
@export var side := Side.NORTH
## How many blocks high its gap in the wall is, from the floor.
@export_range(1, 3) var height := 2

## True while Lock blocks the gap.
var locked := false

@onready var _lock: StaticBody3D = $Lock


func _ready() -> void:
	($Exit as Area3D).body_entered.connect(func(_body: Node3D) -> void: crossed.emit())
	($Lock/Reach as Reach).used.connect(_on_lock_used)


## Locks the door: Lock shows in the gap and blocks it until a hero with a
## key uses it.
func lock() -> void:
	locked = true
	_show_lock(true)


## The cells of its gap in the room's Blocks, from the floor up. A door is a
## child of its room, so its position is in the room's space.
func gap_cells() -> Array[Vector3i]:
	# Half a block out of the room from the door is the middle of the gap.
	var middle := position - basis.z * 0.5
	var cells: Array[Vector3i] = []
	for level in height:
		cells.append(Vector3i(floori(middle.x), level, floori(middle.z)))
	return cells


## The cells of the niche outside its gap, from the floor below up to the
## tallest wall: the floor beyond the doorway and the walls round it. A room
## clears them when it walls the door up, so nothing sticks out of the room.
func niche_cells() -> Array[Vector3i]:
	var middle := position - basis.z * 0.5
	var cells: Array[Vector3i] = []
	for out in range(1, 3):
		for across in range(-1, 2):
			var at := middle - basis.z * out + basis.x * across
			for level in range(-1, 3):
				cells.append(Vector3i(floori(at.x), level, floori(at.z)))
	return cells


## Where a hero who comes in by this door stands, in the room's space.
func entry() -> Vector3:
	return transform * ($Entry as Node3D).position


# A hero by the locked door pressed interact. With a key, it opens for good;
# without one, it rattles and says why.
func _on_lock_used(_hero: Node3D) -> void:
	# A hidden Lock's Reach still sees heroes: hiding a node doesn't take it
	# out of physics.
	if not locked:
		return
	if Game.keys() == 0:
		($Lock/Locked as AudioStreamPlayer).play()
		Toast.show_message("Locked. The key is somewhere on this floor.")
		return
	Game.add_keys(-1)
	locked = false
	_show_lock(false)
	($Lock/Unlock as AudioStreamPlayer).play()
	unlocked.emit()


# Shows Lock in the gap with its shape on, on the walls' layer, so it stops
# heroes as a wall does, and offers to unlock it; or hides it with its shape
# off, offering nothing.
func _show_lock(shown: bool) -> void:
	_lock.visible = shown
	($Lock/Shape as CollisionShape3D).disabled = not shown
	($Lock/Reach as Reach).verb = LOCK_VERB if shown else ""
```

**Code:** `scripts/hero.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hero
extends CharacterBody3D
## The hero. Their Machine decides what they do, one state at a time; the
## states move them with walk() and stop(), and show it with show_action().
## Their sword's reach is a Hitbox, and hits reach them through a Hurtbox.
## A blow that lands, either way, brings a hit-stop and a shake, and a hit
## throws them back.
## They walk the way the stick or keys point, in eight directions, as the
## camera sees it: up walks away from the camera. Their PlayerInput says
## what their player presses, on their own device. While two play, a leash
## holds them within `leash` metres of their partner. offer() says what they
## can do where they stand, for their prompt.

## Emitted once the hero has fallen, out of hearts: alone, the run is lost;
## with a partner standing, they lie until helped up. The Down state emits
## it, not this script: the @warning_ignore tells the editor that is meant.
@warning_ignore("unused_signal")
signal fell

## How long a hit's flash takes to fade, in seconds.
const FLASH_TIME := 0.2
## How long a blow that lands holds the game still: a twentieth of a second.
const HIT_STOP := 0.05
## How far the camera shakes, in texels: for a blow the hero lands, and for
## one they take.
const SHAKE_DEALT := 2.0
const SHAKE_TAKEN := 4.0
## How fast a hit throws the hero back at first, in metres a second, and how
## quickly that dies away, in metres a second each second.
const KNOCKBACK := 6.0
const KNOCKBACK_DRAG := 30.0
## How near a hero must stand to help their fallen partner up, in metres,
## and what their prompt says there.
const HELP_REACH := 1.2
const HELP_VERB := "Help up"

## Walking speed, in metres a second.
@export var speed := 3.0
## Whose hero this is: Player 1 or Player 2. Their hearts are that player's.
@export_range(1, 2) var player := 1
## How far the hero may walk from their partner, in metres.
@export var leash := 8.0

## While on, hits can't hurt the hero: during a dodge.
var invulnerable := false
## The way and speed the last hit threw the hero; the Hurt state spends it.
var knockback := Vector3.ZERO
## The other player's hero while two play, or null.
var partner: Hero = null

## What this hero's player presses: their states and anything the hero
## uses ask it, never Input.
@onready var input: PlayerInput = $PlayerInput
@onready var _doll: Doll = $Doll
@onready var _machine: StateMachine = $Machine
@onready var _voice: AudioStreamPlayer = $Voice
@onready var _sword: Hitbox = $SwordHit
@onready var _grace: Timer = $Grace


func _ready() -> void:
	($Hurtbox as Hurtbox).hit.connect(_on_hit)


func _physics_process(delta: float) -> void:
	# The state sets the speed along the ground; falling is the same in every
	# state.
	_machine.physics_update(delta)
	# The sword's reach turns with the hero, so it is in front of them by the
	# time a swing strikes.
	_sword.rotation.y = atan2(heading().x, heading().z)
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * delta
	_keep_near_partner(delta)
	move_and_slide()


## The way the stick or keys point, along the ground, as the camera sees it;
## zero when they rest.
func input_direction() -> Vector3:
	var way := input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	return _from_camera(way)


## Walks the way `direction` points, facing it.
func walk(direction: Vector3) -> void:
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	_doll.heading = direction


## Stands still on the ground.
func stop() -> void:
	velocity.x = 0.0
	velocity.z = 0.0


## Turns to face a way along the ground.
func face(way: Vector3) -> void:
	_doll.heading = way


## Shows an action from its first frame, or backwards from the frame it is
## on, and returns how long it takes, in seconds.
func show_action(action: String, backwards := false) -> float:
	_doll.start(action, backwards)
	return _doll.length(action)


## Swings the sword's reach: hurts whatever is in front of the hero now. A
## blow that lands holds the game still a moment and shakes the camera.
func strike() -> void:
	if _sword.strike() > 0:
		Feel.hit_stop(HIT_STOP)
		Feel.shake(SHAKE_DEALT)


## Slides the way the last hit threw the hero, slowing to a stop.
func reel(delta: float) -> void:
	velocity.x = knockback.x
	velocity.z = knockback.z
	knockback = knockback.move_toward(Vector3.ZERO, KNOCKBACK_DRAG * delta)


## Plays a sound from the hero.
func play_sound(stream: AudioStream) -> void:
	_voice.stream = stream
	_voice.play()


## The way the hero faces along the ground.
func heading() -> Vector3:
	return _doll.heading


## True while the hero lies fallen, out of hearts.
func is_down() -> bool:
	return _machine.state != null and _machine.state.name == &"Down"


## Helps a fallen hero up, with a heart to go on with. A hero on their feet
## stays as they are.
func revive() -> void:
	if is_down():
		_machine.transition_to(&"Rise")


## True while this hero, on their feet, stands near enough to their fallen
## partner to help them up.
func can_help_partner() -> bool:
	return partner != null and partner.is_down() and not is_down() \
			and global_position.distance_to(partner.global_position) <= HELP_REACH


## What this hero can do where they stand, for their prompt: help their
## fallen partner up, or else what a Reach round them offers, such as
## "Open" by a closed chest. "" for nothing, and always while they are down.
func offer() -> String:
	if is_down():
		return ""
	if can_help_partner():
		return HELP_VERB
	for reach: Reach in get_tree().get_nodes_in_group(&"reaches"):
		if reach.verb != "" and reach.overlaps_body(self):
			return reach.verb
	return ""


## Puts the hero somewhere at once, standing still, facing a way along the
## ground.
func place(at: Vector3, way: Vector3) -> void:
	position = at
	velocity = Vector3.ZERO
	_doll.heading = way


# The leash: of the hero's speed away from their partner, only as much is
# kept as takes them to `leash` metres from them this step, so they stop
# there. Speed round the partner or towards them is kept whole. A hit-stop
# holds time still (delta is 0): nothing moves, so nothing to hold.
func _keep_near_partner(delta: float) -> void:
	if partner == null or delta == 0.0:
		return
	var away := global_position - partner.global_position
	away.y = 0.0
	var out := away.normalized()
	var outward := velocity.dot(out)
	var room := maxf(leash - away.length(), 0.0) / delta
	if outward > room:
		velocity -= out * (outward - room)


# A hit reached the hero's hurtbox. During a dodge, for a moment after the
# last hit, or once fallen, it does nothing; else it takes its half hearts,
# flashes the hero white, holds the game still, shakes the camera and sends
# them reeling away from where it came.
func _on_hit(damage: int, from: Vector3) -> void:
	if invulnerable or not _grace.is_stopped() or _machine.state.name == &"Down":
		return
	Game.add_hearts(-damage, player)
	_grace.start()
	var away := global_position - from
	knockback = Vector3(away.x, 0.0, away.z).normalized() * KNOCKBACK
	create_tween().tween_method(_doll.flash, 1.0, 0.0, FLASH_TIME)
	Feel.hit_stop(HIT_STOP)
	Feel.shake(SHAKE_TAKEN)
	_machine.transition_to(&"Hurt")


# A direction on the ground for the stick's or keys' input, as the camera sees
# it: (0, -1), up, is away from the camera.
func _from_camera(way: Vector2) -> Vector3:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return Vector3(way.x, 0.0, way.y)
	var view := camera.global_basis
	var right := Vector3(view.x.x, 0.0, view.x.z).normalized()
	var back := Vector3(view.z.x, 0.0, view.z.z).normalized()
	return right * way.x + back * way.y
```

**Code:** `scripts/hero_states/down.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends HeroState
## Fallen, out of hearts. The hero lies still; once the fall has played, the
## hero says so with its `fell` signal. While two play, a partner on their
## feet who stands near enough (the hero's HELP_REACH) and presses interact
## helps them up.

var _left := 0.0


func enter(_previous: StringName) -> void:
	hero.stop()
	_left = hero.show_action("down")


func physics_update(delta: float) -> void:
	if _left > 0.0:
		_left -= delta
		if _left <= 0.0:
			hero.fell.emit()
	var partner := hero.partner
	if partner != null and partner.can_help_partner() \
			and partner.input.is_action_just_pressed(&"interact"):
		hero.revive()
```

**Code:** `scripts/hud.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The heads-up display, drawn over the 3D view: each player's hearts at the
## top left, in halves (Player 2's, tinted blue, under Player 1's while they
## play), and under them the coins and keys the heroes carry; the map in
## the top right; a banner with the floor's name as a floor starts; and a
## boss's bar along the bottom while it is awake. A heart that loses a half
## gives a shake. Over each hero's head, a prompt says what they can do
## there, with the key or button of their own player's device. Its look is in its own theme, scenes/hud_theme.tres: a type
## variation for each part. What that theme leaves out, the font and its
## size, comes from the UI kit, the project's theme, so large text reaches
## the HUD too.

const ICONS := preload("res://assets/ui/hud_icons.png")
## Where the three hearts are on hud_icons.png (hud_icons.json lists them).
const FULL_REGION := Rect2(0, 0, 16, 16)
const HALF_REGION := Rect2(16, 0, 16, 16)
const EMPTY_REGION := Rect2(32, 0, 16, 16)
## How far a shaken heart goes each way, in pixels, and how long each move
## takes.
const SHAKE: Array[float] = [3.0, -3.0, 2.0, -2.0, 0.0]
const SHAKE_STEP := 0.04
## How long the floor's banner stays up, then how long it takes to fade.
const BANNER_TIME := 2.5
const BANNER_FADE := 0.5

# One picture of each heart, shared by all three, by how many halves it
# holds: none, one or two.
var _pictures: Array[AtlasTexture] = [_icon(EMPTY_REGION), _icon(HALF_REGION), _icon(FULL_REGION)]
# How many halves each row showed last time, to find the heart that lost one.
var _shown: Array[int] = [0, 0]
# The banner's fade, stopped if the next floor comes first.
var _banner_tween: Tween

# Each player's row of hearts, Player 1's first.
@onready var _rows: Array[HBoxContainer] = [$Corner/Hearts, $Corner/Hearts2]
# Each player's prompt, Player 1's first.
@onready var _prompts: Array[PromptHint] = [$Prompt1, $Prompt2]
@onready var _coins: Label = $Corner/Pockets/Coins
@onready var _keys: Label = $Corner/Pockets/Keys
@onready var _banner: PanelContainer = $Banner
@onready var _banner_text: Label = $Banner/Text
@onready var _boss_bar: Control = $BossBar
@onready var _boss_name: Label = $BossBar/Name
@onready var _boss_meter: Range = $BossBar/Meter


func _ready() -> void:
	# A heart for every two halves, made here rather than drawn in the scene.
	for row in _rows:
		for halves in range(0, Game.MAX_HEARTS, 2):
			var heart := TextureRect.new()
			heart.mouse_filter = Control.MOUSE_FILTER_IGNORE
			# The offset transform moves a control after its container has
			# placed it, so a shake never fights the row's layout.
			heart.offset_transform_enabled = true
			row.add_child(heart)
	_shown = [Game.hearts(1), Game.hearts(2)]
	Game.changed.connect(_show)
	_show()
	# A run with a seed is on a floor of the dungeon: name it. The banner shows
	# in the editor, to lay it out; a run without a seed hides it.
	Game.floor_changed.connect(_show_floor)
	if Game.seed_text() != "":
		_show_floor()
	else:
		_banner.hide()
	# A boss's bar, from the bus: no node path to the boss.
	Events.boss_woke.connect(_on_boss_woke)
	Events.boss_hurt.connect(_on_boss_hurt)


## Shows Player 2's hearts while two play, and hides them, and their
## prompt, when one does.
func set_players(count: int) -> void:
	_rows[1].visible = count > 1
	if count < 2:
		_prompts[1].hide()


## Which device each player's prompt shows the binding of: -1, Last Used,
## for a player alone, who plays on every device.
func set_devices(device_1: int, device_2: int) -> void:
	_prompts[0].device = device_1
	_prompts[1].device = device_2


## Shows Player `player`'s prompt, what to press and then `text`, centred
## just above `at`, a point on the screen; with no text, hides it.
func show_prompt(player: int, text: String, at: Vector2) -> void:
	var prompt := _prompts[player - 1]
	prompt.visible = text != ""
	if text == "":
		return
	prompt.text = text
	# Fits it to the new text now: its size would catch up only next frame.
	prompt.reset_size()
	prompt.position = (at - Vector2(prompt.size.x / 2.0, prompt.size.y)).round()


# Called whenever the hearts, coins or keys change.
func _show() -> void:
	for row in _rows.size():
		var halves := Game.hearts(row + 1)
		for i in _rows[row].get_child_count():
			var heart := _rows[row].get_child(i) as TextureRect
			# Heart i holds halves 2i + 1 and 2i + 2: it is full, half or empty.
			var now := _fill(i, halves)
			heart.texture = _pictures[now]
			if now < _fill(i, _shown[row]):
				_shake(heart)
		_shown[row] = halves
	_coins.text = str(Game.coins())
	_keys.text = str(Game.keys())


# Shows the floor's number and name on the banner for a moment, then fades
# it away.
func _show_floor() -> void:
	_banner_text.text = "Floor %d: %s" % [Game.floor_number(), Game.floor_name(Game.floor_number())]
	_banner.modulate.a = 1.0
	_banner.show()
	if _banner_tween:
		_banner_tween.kill()
	_banner_tween = create_tween()
	_banner_tween.tween_interval(BANNER_TIME)
	_banner_tween.tween_property(_banner, ^"modulate:a", 0.0, BANNER_FADE)
	_banner_tween.tween_callback(_banner.hide)


# A boss woke: its bar shows its name and health.
func _on_boss_woke(boss_name: String, health: int, most: int) -> void:
	_boss_name.text = boss_name
	_on_boss_hurt(health, most)
	_boss_bar.show()


# The bar follows the boss's health, and goes when it is gone.
func _on_boss_hurt(health: int, most: int) -> void:
	_boss_meter.max_value = most
	_boss_meter.value = health
	if health == 0:
		_boss_bar.hide()


# How many of its two halves heart i holds with this many halves in all.
static func _fill(i: int, halves: int) -> int:
	return clampi(halves - 2 * i, 0, 2)


func _shake(heart: Control) -> void:
	var tween := heart.create_tween()
	for x in SHAKE:
		tween.tween_property(heart, ^"offset_transform_position", Vector2(x, 0.0), SHAKE_STEP)


# A picture cut from the icon sheet: an AtlasTexture of its region.
static func _icon(region: Rect2) -> AtlasTexture:
	var icon := AtlasTexture.new()
	icon.atlas = ICONS
	icon.region = region
	return icon
```

**Code:** `scripts/dungeon.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The dungeon: the scene the game plays in. It draws its 3D at the menus'
## pixel size, so the blocks are pixel art like everything else. The hero
## starts where the save says, and a save records where they stand. A run
## with a seed builds the room the hero is in from the floor's plan, one
## room at a time, and the next when they walk out of a door; the stairs
## take them down to the next floor, and on the last the Warden waits in its
## arena, with music of its own. The Warden's fall wins the run, and a hero
## out of hearts loses it; either way the end screen shows the run's
## numbers. The run's time counts while the dungeon runs. A save made on a
## floor this game no longer makes starts that floor again, and says so.
## Start on a device Player 1 isn't playing with brings in Player 2's hero,
## who leaves from the pause menu. While two play, the camera frames both, a
## leash keeps them close, a hero out of hearts lies down until their partner
## helps them up or the room is cleared, the run is lost only when both are
## down, and the foes in each new room are tougher. Over each hero's head,
## the HUD shows what they can do there, in their own device's buttons.

## What the key room and the chest room hold.
const KEY_SCENE := preload("res://scenes/key.tscn")
const CHEST_SCENE := preload("res://scenes/chest.tscn")
## The stairs down, in the middle of the stairs room on every floor but the
## last.
const STAIRS_SCENE := preload("res://scenes/stairs.tscn")
## The last floor's stairs room is the Warden's arena: the plain base room,
## with nothing in the Warden's way.
const ARENA := "res://scenes/room.tscn"
const WARDEN_SCENE := preload("res://scenes/warden.tscn")
const BOSS_MUSIC := preload("res://assets/audio/music_boss.wav")
## The run's numbers, under the end screen's message.
const RUN_NUMBERS := preload("res://scenes/run_numbers.tscn")
## How many coins a chest holds, least and most.
const CHEST_COINS := Vector2i(8, 15)
## What the toast says when a save's floor has changed since it was made.
const FLOOR_CHANGED := "This floor has changed since the save: it starts again."
## Player 2's hero, the sound of their joining, and the pause menu's button
## for leaving.
const HERO_2_SCENE := preload("res://scenes/hero_2.tscn")
const JOIN_SOUND := preload("res://assets/audio/sfx_join.wav")
const LEAVE_TEXT := "Player 2 Leaves"
## How many times the hits a foe takes to fall, in a room entered while two
## play; rounded up.
const TWO_PLAYER_HEALTH := 1.5
## How high over a hero's feet their prompt sits, in metres: over their head.
const PROMPT_HEIGHT := 2.4

# The floor's plan, in a run with a seed.
var _plan: FloorPlan
# Where a run starts, the hero's spot in the scene: a new floor starts there.
var _start_spot := Vector3.ZERO
# The floor's own music, to come back to after the Warden.
var _floor_music: AudioStream
# The run is won or lost: nothing saves by itself after that, so Continue
# never comes back to a run that is over.
var _ended := false
# Player 2's hero while they play, or null.
var _hero_2: Hero = null
# The pause menu's Player 2 Leaves, shown while they play.
var _leave_button: Button

@onready var _hero: Hero = $Hero
@onready var _hud: Hud = $Hud
@onready var _camera: FollowCamera = $Camera
@onready var _blur: DepthBlur = $Camera/DepthBlur
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _end_screen: EndScreen = $EndScreen
@onready var _lose_sound: AudioStreamPlayer = $LoseSound
@onready var _win_sound: AudioStreamPlayer = $WinSound
@onready var _stairs_sound: AudioStreamPlayer = $StairsSound
@onready var _music: AudioStreamPlayer = $Music


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	_hero.fell.connect(_on_hero_fell)
	_leave_button = _pause_menu.add_button(LEAVE_TEXT)
	_leave_button.pressed.connect(_leave)
	_pause_menu.show_button(_leave_button, false)
	_start_spot = _hero.position
	_floor_music = _music.stream
	Events.boss_woke.connect(_on_boss_woke)
	if Game.seed_text() != "":
		if not Game.check_plan():
			Toast.show_message(FLOOR_CHANGED)
		_plan = Game.floor_plan(Game.floor_number())
		print("Floor %d of seed %s:\n%s" % [Game.floor_number(), Game.seed_text(), _plan])
		# The scene's own foes are for a run without a seed.
		for child in get_children():
			if child.is_in_group(&"foes"):
				child.free()
		_build_room()
		Events.foe_fell.connect(_on_foe_fell)
		# The pause menu shows the seed as it was typed, to share the run.
		_pause_menu.footer = "Seed: %s" % Game.seed_text()
	# A new run leaves the hero where the scene has them; Continue puts them
	# back where they were.
	if Game.has_spot():
		_hero.place(Game.spot(), Game.heading())
		# The camera looked at the scene's spot in its own _ready; look at the
		# hero's at once instead of gliding there.
		_camera.jump()
	# A save made while Player 1 lay down, with Player 2 on their feet, brings
	# them back standing, with a heart.
	if Game.hearts() == 0:
		Game.add_hearts(Game.REVIVE_HEARTS)
	print("Dungeon Dash ready: slot %d, floor %d, %d half hearts, %d coins, %d keys" % [
			Saves.slot, Game.floor_number(), Game.hearts(), Game.coins(), Game.keys()])
	get_window().size_changed.connect(_fit_pixels)
	_fit_pixels()


# Start on a device Player 1 isn't playing with: Player 2 joins on it, and
# the pause menu never hears that Start. The dungeon gets no input while
# paused, so in the pause menu Start only closes it.
func _input(event: InputEvent) -> void:
	if _hero_2 != null or _ended or not PlayerInput.from_a_device(event) \
			or not event.is_action_pressed(&"pause"):
		return
	var device := PlayerInput.device_of(event)
	if device != _hero.input.last_device:
		_join(device)
		get_viewport().set_input_as_handled()


# Paused, the dungeon doesn't process, so the time stops with it. Each
# frame, each hero's prompt goes over their head, saying what they can do.
func _process(delta: float) -> void:
	Game.add_time(delta)
	_show_prompt(1, _hero)
	_show_prompt(2, _hero_2)


# Shows Player `player`'s prompt over their hero's head: the point over it,
# PROMPT_HEIGHT up, as the camera puts it on the screen. Without a hero,
# Player 2 not playing, there is none.
func _show_prompt(player: int, hero: Hero) -> void:
	if hero == null:
		_hud.show_prompt(player, "", Vector2.ZERO)
		return
	var head := hero.global_position + Vector3.UP * PROMPT_HEIGHT
	_hud.show_prompt(player, hero.offer(), _camera.unproject_position(head))


# A run with a seed: the room the hero is in comes from the floor's plan, its
# template with only the doors that lead to rooms, in place of the room
# before, in the floor's blocks. A fight room or the key room gets its foes
# until it is cleared; the key room holds the key, the chest room the chest
# and the stairs room the stairs, or on the last floor the Warden; the door
# to the stairs is locked until a key opens it. The scene's own room is for
# a run without a seed.
func _build_room() -> Room:
	var at := Game.room()
	var path := ARENA if _is_arena(at) else _plan.templates[at]
	var room := (load(path) as PackedScene).instantiate() as Room
	room.open_doors = _plan.doors[at]
	room.palette = Game.palette(Game.floor_number())
	var old := $Room
	remove_child(old)
	old.free()
	room.name = "Room"
	add_child(room)
	move_child(room, 0)
	room.left.connect(_on_room_left)
	Game.set_seen(at)
	var kind := _plan.kinds[at]
	if (kind == FloorPlan.Kind.FIGHT or kind == FloorPlan.Kind.KEY) and not Game.is_cleared(at):
		_fill(room, at)
	if kind == FloorPlan.Kind.KEY and not Game.is_looted(at):
		var key := KEY_SCENE.instantiate() as Pickup
		key.position = Room.MIDDLE
		key.taken.connect(Game.set_looted.bind(at))
		room.add_child(key)
	elif kind == FloorPlan.Kind.CHEST:
		var chest := CHEST_SCENE.instantiate() as Chest
		chest.position = Room.MIDDLE
		var rng := Game.rng_for(Game.floor_number(), "chest")
		chest.coins = rng.randi_range(CHEST_COINS.x, CHEST_COINS.y)
		chest.opened.connect(Game.set_looted.bind(at))
		room.add_child(chest)
		if Game.is_looted(at):
			chest.show_open()
	elif _is_arena(at):
		if not Game.is_cleared(at):
			_add_warden(room)
	elif kind == FloorPlan.Kind.STAIRS:
		_add_stairs(room)
	if at == _plan.lock_room and not Game.is_unlocked():
		var door := room.door_on(_plan.lock_side)
		door.lock()
		door.unlocked.connect(Game.set_unlocked)
	return room


# The stairs down: the stairs block in the floor under the room's middle,
# and the area over it that takes a hero down.
func _add_stairs(room: Room) -> void:
	room.put_block(Vector3i(floori(Room.MIDDLE.x), -1, floori(Room.MIDDLE.z)), "stairs")
	var stairs := STAIRS_SCENE.instantiate() as Area3D
	stairs.position = Room.MIDDLE
	stairs.body_entered.connect(_on_stairs_entered)
	room.add_child(stairs)


# True for the last floor's stairs room: the Warden's arena.
func _is_arena(at: Vector2i) -> bool:
	return _plan.kinds[at] == FloorPlan.Kind.STAIRS and Game.floor_number() == Game.LAST_FLOOR


# The Warden, a metre past the arena's middle, away from its one door, so a
# hero coming in has room.
func _add_warden(room: Room) -> void:
	var door := room.doors()[0]
	var warden := WARDEN_SCENE.instantiate() as Node3D
	warden.position = Room.MIDDLE + door.basis.z
	room.add_child(warden)


# Puts foes from the floor's table on the room's spawn points. The room has
# a generator of its own, so it holds the same foes whichever way the hero
# comes in.
func _fill(room: Room, at: Vector2i) -> void:
	var rng := Game.rng_for(Game.floor_number(), "enemies %d,%d" % [at.x, at.y])
	var spots := room.spawn_points()
	var foes := Game.foe_table(Game.floor_number()).roll(rng)
	for i in mini(foes.size(), spots.size()):
		var foe := foes[i].instantiate() as Foe
		foe.position = spots[i]
		if _hero_2 != null:
			foe.health = ceili(foe.health * TWO_PLAYER_HEALTH)
		room.add_child(foe)


# The hero walked out of the door on `side`. The physics step that noticed
# is still running: change rooms once it is done.
func _on_room_left(side: Door.Side) -> void:
	_change_room.call_deferred(side)


# The room beyond the door on `side` takes this one's place. The hero stands
# just inside its door back, facing into the room, and the camera cuts to
# them.
func _change_room(side: Door.Side) -> void:
	Game.set_room(Game.room() + FloorPlan.STEPS[side])
	var room := _build_room()
	var door := room.door_on(((side + 2) % 4) as Door.Side)
	_hero.place(door.entry(), door.basis.z)
	_place_hero_2()
	_camera.jump()


# Player 2's hero comes in beside Player 1's, on the device that pressed
# Start, with their own hearts on the HUD; Player 1 keeps the device they
# last played with. Each player's prompt shows their own device's buttons.
# Player 2 who left out of hearts joins again with full ones.
func _join(device: int) -> void:
	_hero.input.device = _hero.input.last_device
	if Game.hearts(2) == 0:
		Game.add_hearts(Game.MAX_HEARTS, 2)
	_hero_2 = HERO_2_SCENE.instantiate() as Hero
	_hero_2.name = "Hero2"
	add_child(_hero_2)
	_hero_2.input.device = device
	# Beside Player 1, so both show: heroes don't block each other.
	var beside := Vector3.UP.cross(_hero.heading()) * 0.6
	_hero_2.place(_hero.position + beside, _hero.heading())
	_hero_2.fell.connect(_on_hero_fell)
	_pair(_hero_2)
	_hud.set_players(2)
	_hud.set_devices(_hero.input.device, device)
	_pause_menu.show_button(_leave_button, true)
	Toast.show_message("Player 2 joins", null, JOIN_SOUND)


# Player 2's hero leaves, by the pause menu, and Player 1 plays on every
# device again, their prompt following the device used last. If Player 1
# lies down, alone now, the run is lost.
func _leave() -> void:
	if _hero_2 == null:
		return
	_pair(null)
	_hero_2.queue_free()
	_hero_2 = null
	_hero.input.device = PlayerInput.ALL_DEVICES
	_hud.set_players(1)
	_hud.set_devices(PlayerInput.ALL_DEVICES, PlayerInput.ALL_DEVICES)
	_pause_menu.show_button(_leave_button, false)
	Toast.show_message("Player 2 leaves")
	if _hero.is_down():
		_on_hero_fell()


# Ties the two heroes together, or with null unties Player 1: each hero's
# leash holds them near the other, and the camera and the blur frame both.
func _pair(hero_2: Hero) -> void:
	_hero.partner = hero_2
	_camera.partner = hero_2
	_blur.partner = hero_2
	if hero_2 != null:
		hero_2.partner = _hero


# Puts Player 2's hero, if they play, a step from where Player 1's stands.
func _place_hero_2() -> void:
	if _hero_2 != null:
		_hero_2.place(_hero.position + _hero.heading() * 0.6, _hero.heading())


# A hero stepped onto the stairs. As with a door, go down once the physics
# step that noticed is done.
func _on_stairs_entered(_body: Node3D) -> void:
	_go_down.call_deferred()


# Down to the next floor: its plan, its start room, and the hero where a run
# starts, with the camera cut to them.
func _go_down() -> void:
	_stairs_sound.play()
	Game.go_down()
	_plan = Game.floor_plan(Game.floor_number())
	print("Floor %d of seed %s:\n%s" % [Game.floor_number(), Game.seed_text(), _plan])
	_build_room()
	_hero.place(_start_spot, Vector3.BACK)
	_place_hero_2()
	_camera.jump()
	_autosave()


# A boss woke: its music plays.
func _on_boss_woke(_boss_name: String, _health: int, _most: int) -> void:
	_play_music(BOSS_MUSIC)


# Plays `stream` from its start, unless it is playing already.
func _play_music(stream: AudioStream) -> void:
	if _music.stream != stream:
		_music.stream = stream
		_music.play()


# A foe fell, and counts. If it was the Warden, the floor's music comes back
# and the run is won. If no other foe is left, the room is cleared, and
# stays so; while two play, a hero lying down gets up.
func _on_foe_fell(foe: Node3D) -> void:
	Game.add_felled()
	if foe is Warden:
		_play_music(_floor_music)
		_win()
	for other in get_tree().get_nodes_in_group(&"foes"):
		if other != foe and not other.is_queued_for_deletion():
			return
	Game.set_cleared(Game.room())
	if _hero_2 != null:
		_hero.revive()
		_hero_2.revive()
	_autosave()


# The window shows the 320x180 menus scaled up a whole number of times: 4 in
# a 1280x720 window, 6 at 1920x1080. Drawing the 3D at one over that keeps
# one 3D pixel the size of one menu pixel at any window size.
func _fit_pixels() -> void:
	var factor := get_window().get_stretch_transform().x.x
	get_viewport().scaling_3d_scale = 1.0 / factor


# Saves the run with the saving icon up, while it is still going: after a
# room is cleared, and at the foot of a staircase.
func _autosave() -> void:
	if not _ended:
		Saves.autosave()


# Just before a save: where the hero stands is where Continue will put them.
func _on_saving() -> void:
	Game.set_spot(_hero.position, _hero.heading())


# The Warden fell: the run is won. The end screen pauses the game, and the
# music with it; the fanfare plays on through the pause.
func _win() -> void:
	_ended = true
	Game.end_run(true)
	_win_sound.play()
	_end_screen.open("Victory", "The Warden falls, and the Ember Vault is still.", "",
			RUN_NUMBERS.instantiate())


# A hero has fallen, out of hearts. Alone, the run is lost; with two, only
# once both are down, as while one stands they can help the other up. The
# end screen pauses the game, and the music with it; the sound plays on
# through the pause.
func _on_hero_fell() -> void:
	if _ended or (_hero_2 != null and not (_hero.is_down() and _hero_2.is_down())):
		return
	_ended = true
	Game.end_run(false)
	_lose_sound.play()
	_end_screen.open("Fallen", "The dungeon keeps you this time.", "",
			RUN_NUMBERS.instantiate())
```

**Why it works:** a PromptHint on Last Used asks Prompts which device
was used last, so all such prompts flip together. One on a device
number never asks. Its brand comes from `Prompts.brand_for()`, which
reads that controller's name and maker with `Input.get_joy_name()` and
`Input.get_joy_info()`; a brand picked in Options still wins. Every
frame the dungeon asks each hero for their offer:
`Area3D.overlaps_body()` says whether the hero stands in a Reach, and a
Reach with no verb, such as an open chest or the hidden lock of an
open door, offers nothing. `Camera3D.unproject_position()` turns the
point over the hero's head into a point on the 320 x 180 screen the
HUD is drawn on. `reset_size()` fits the prompt to its new text at
once, so it can be centred in the same frame. Without it, the size
catches up a frame later, and the prompt jumps sideways for that frame.

**Checkpoint:** you need one controller. Press **F5**, start a New Game
with the seed `MOSS`, and press **Start** on the controller.

1. Walk both heroes east into the fight room, and let the foes knock the
   blue hero out of hearts. Walk your hero beside them: the prompt over
   your hero reads **E Help up**. Press **E** to help them up.
2. Fight on north, north, east and south into the chest room. Stand
   one hero on each side of the chest. Your hero's prompt reads
   **E Open**. The blue hero's shows the controller's interact button
   (in your controller's own look, if Godot knows its brand) and
   **Open**. Move the blue hero a little with the controller: your
   prompt still shows **E**.

   ![Seed MOSS's chest room: the red hero left of the closed chest under the prompt "E Open", the blue hero right of it under a controller button and "Open"](../../docs/img/10/step-38-game.png)

3. Press **E** by the chest: it opens, and both prompts go. Walk your
   hero to the locked south door: the prompt reads **E Unlock**.
4. Pause and choose **Player 2 Leaves**. By the locked door, press a
   button on the controller: the prompt shows the controller's button.
   Press a key: it shows **E** again. Alone, your prompt follows the
   device you used last, as the shell's prompts always have.

**If it goes wrong:** *both prompts show the controller's button after
Player 2 presses one, and the keycap after you do:* the dungeon's
`_join()` must call `_hud.set_devices()`. Without it, both prompts stay
on Last Used. In a test run without that line, Player 1's prompt
showed Player 2's glyph.

**Solution:** [solutions/step-38/](solutions/step-38/)


## Wrap-up: a release build

The game is finished. These five steps make it something to hand to a
player: a release build with its own icon and version, a portable zip
and an installer, a Linux build for the Steam Deck, a look at how the
art and sounds were made, and the tests.

### Step 39: A release checklist

**Goal:** give the game a version and an icon, build it as a Windows
release, and check that the release quits cleanly, with nothing in its
log but Godot's own first lines.

A release build is the game as players get it: no editor, no debug
tools, and a log file instead of the Output dock. Before the first one,
go through a short checklist:

| Item | Where | Why |
| --- | --- | --- |
| Version | Project Settings > Application > Config > **Version** | Shown on the title, written into the `.exe`, printed in the log |
| Icon | **Config > Icon**, and the preset's **Icon** | The window's icon, and the `.exe`'s in Windows Explorer |
| Product name and description | The preset's **Product Name**, **File Description** | What Windows shows in the file's details |
| Debug off | **Export With Debug** unticked | Players get the release build |
| A clean quit | `Settings.quit_game()` | A sound still playing as the game quits is reported in the log as leaked |
| The log | `%APPDATA%\Godot\app_userdata\Dungeon Dash\logs\godot.log` | Where a player finds what went wrong, to send it to you |

**Nodes and settings:**

1. **Version and icon.** Choose **Project > Project Settings**. On the
   **General** tab, under **Application > Config**, set **Version** to
   `1.0.0` and **Icon** to `res://assets/ui/app_icon.png`, the 16 by 16
   sword icon that came with the starter.

   ![Project Settings, Application > Config: Version 1.0.0 and Icon res://assets/ui/app_icon.png, both boxed](../../docs/img/10/step-39.png)

2. **The version on the title.** Open `shell/title.tscn`. Add a
   **Label** to **Title**, name it `Version`, and drag it just above
   **Music**. Set **Layout > Anchors Preset** to Bottom Right, then
   **Size** (76, 14) and **Position** (240, 164): its bottom right corner
   4 px in from the screen's corner and 2 px up. Set **Horizontal
   Alignment** to Right and **Vertical Alignment** to Bottom. Leave
   **Text** empty: the title fills it in.

   ![title.tscn with Version selected: a small box in the bottom right corner of the title screen, Version boxed in the Scene dock](../../docs/img/10/step-39-title.png)

3. Replace `shell/title.gd`, `shell/settings.gd`, `shell/pause_menu.gd`
   and `scripts/dungeon.gd` with the four blocks of code below:
   - the title shows the version, and its **Quit** calls
     `Settings.quit_game()`;
   - Settings gets `quit_game()`, which stops every sound and then quits,
     and stops every sound when the window's **X** is clicked;
   - the pause menu's close quits through `Settings.quit_game()` after
     saving;
   - the dungeon's line in the log names the version.

   ![settings.gd in the script editor at quit_game() and stop_sounds(), with the file boxed in the FileSystem dock](../../docs/img/10/step-39-script.png)

4. **Export templates.** If you installed them for an earlier game,
   Godot still has them. If not, choose **Editor > Manage Export
   Templates**, click **Go Online** if it says it's offline, tick
   **Windows x86_64** under **Available Templates > Desktop > Windows**
   and click **Install Selected Templates**.
5. **A folder for the build.** In the FileSystem dock, make a folder
   named `build`.
6. **The Windows preset.** Choose **Project > Export**, click **Add...**
   and pick **Windows Desktop**. Switch on **Advanced Options** (top
   right): **Icon Interpolation** only shows with it on. Then set:

   | Where | Setting | Value |
   | --- | --- | --- |
   | Above the tabs | **Export Path** | `build/Dungeon Dash.exe` |
   | **Options** tab | **Binary Format > Embed PCK** | On |
   | | **Application > Icon** | `res://assets/ui/app_icon.png` |
   | | **Application > Icon Interpolation** | Nearest neighbor |
   | | **Application > File Version**, **Product Version** | Leave empty: the export uses the project's version |
   | | **Application > Company Name**, **Copyright** | Your own, or leave empty |
   | | **Application > Product Name** | `Dungeon Dash` |
   | | **Application > File Description** | `Dungeon Dash` |
   | **Resources** tab | **Filters to exclude files/folders from project** | `tests/*` |

   ![The Export dialog's Windows Desktop preset with Advanced Options on; on the Options tab, Application > Icon (res://assets/ui/app_icon.png), Icon Interpolation (Nearest neighbor) and Product Name (Dungeon Dash) are boxed](../../docs/img/10/step-39-export.png)

7. **Export.** Click **Export Project...**, untick **Export With Debug**
   and click **Save**.

**Code:** `shell/title.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Control
## The title screen: New Game, Continue, Options, Achievements and Quit.
## New Game and Continue pick a save slot, then open the game's first scene,
## which each game sets in Game Scene in the Inspector. The game's version
## shows in the bottom right corner.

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
@onready var _version: Label = $Version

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
	_menu.set_button_shown(_achievements_button, not Achievements.LIST.is_empty())
	_quit.pressed.connect(_on_quit_pressed)
	_menu.set_button_enabled(_continue, Saves.has_any_save())
	_menu.focus_first()
	# Project Settings > Application > Config > Version, for players to quote
	# when they report a bug; nothing for a game without one.
	var version := str(ProjectSettings.get_setting("application/config/version", ""))
	_version.text = "v%s" % version if version != "" else ""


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
	Settings.quit_game()
```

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
##
## It owns the sound's volumes, so it also stops every sound before the game
## quits: quit_game(), and the window's X.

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
	&"dodge": "Dodge",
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


# The window's X, or Alt+F4: the game quits at once (or, during a run, once
# the pause menu has saved), so the sounds stop now.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		stop_sounds()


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


## Stops every sound, then quits. A sound still playing as the game quits is
## reported at exit as leaked, a warning and an error in the player's log.
## The title's Quit and the pause menu's close quit with it.
func quit_game() -> void:
	stop_sounds()
	get_tree().quit()


## Stops every sound in the game.
func stop_sounds() -> void:
	for type: String in ["AudioStreamPlayer", "AudioStreamPlayer2D", "AudioStreamPlayer3D"]:
		for player in get_tree().root.find_children("*", type, true, false):
			player.call(&"stop")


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

**Code:** `shell/pause_menu.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name PauseMenu
extends CanvasLayer
## The pause menu: Resume, Options, Save and Return to Title, and any
## buttons the game adds above Return to Title. Put one in the game's scene. Its Process Mode is Always, so it keeps working while the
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


## Adds a button of the game's own above Return to Title, and returns it:
## the game connects its pressed signal, and shows or hides it with
## show_button().
func add_button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	_menu.add_button(button, _return_to_title)
	return button


## Shows or hides a button the game added; a hidden one can't take the focus.
func show_button(button: Button, shown: bool) -> void:
	_menu.set_button_shown(button, shown)


# Says in the heading whether the save worked, once the icon is gone.
func _on_autosaved(error: Error) -> void:
	_heading.text = "Saved" if error == OK else "Save failed"


func _on_return_to_title_pressed() -> void:
	await _save_first()
	get_tree().paused = false
	get_tree().change_scene_to_file(TITLE_SCENE)


# Saves, then quits. A run that is over has its menu disabled (the game
# does that when it shows its end screen): it has nothing to save, and
# quits at once.
func _close_window() -> void:
	if can_process():
		await _save_first()
	Settings.quit_game()


# Hides the menu and saves, with the icon up and the game paused, so
# nothing changes while the save is made.
func _save_first() -> void:
	hide()
	get_tree().paused = true
	await Saves.autosave()
```

**Code:** `scripts/dungeon.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The dungeon: the scene the game plays in. It draws its 3D at the menus'
## pixel size, so the blocks are pixel art like everything else. The hero
## starts where the save says, and a save records where they stand. A run
## with a seed builds the room the hero is in from the floor's plan, one
## room at a time, and the next when they walk out of a door; the stairs
## take them down to the next floor, and on the last the Warden waits in its
## arena, with music of its own. The Warden's fall wins the run, and a hero
## out of hearts loses it; either way the end screen shows the run's
## numbers. The run's time counts while the dungeon runs. A save made on a
## floor this game no longer makes starts that floor again, and says so.
## Start on a device Player 1 isn't playing with brings in Player 2's hero,
## who leaves from the pause menu. While two play, the camera frames both, a
## leash keeps them close, a hero out of hearts lies down until their partner
## helps them up or the room is cleared, the run is lost only when both are
## down, and the foes in each new room are tougher. Over each hero's head,
## the HUD shows what they can do there, in their own device's buttons.

## What the key room and the chest room hold.
const KEY_SCENE := preload("res://scenes/key.tscn")
const CHEST_SCENE := preload("res://scenes/chest.tscn")
## The stairs down, in the middle of the stairs room on every floor but the
## last.
const STAIRS_SCENE := preload("res://scenes/stairs.tscn")
## The last floor's stairs room is the Warden's arena: the plain base room,
## with nothing in the Warden's way.
const ARENA := "res://scenes/room.tscn"
const WARDEN_SCENE := preload("res://scenes/warden.tscn")
const BOSS_MUSIC := preload("res://assets/audio/music_boss.wav")
## The run's numbers, under the end screen's message.
const RUN_NUMBERS := preload("res://scenes/run_numbers.tscn")
## How many coins a chest holds, least and most.
const CHEST_COINS := Vector2i(8, 15)
## What the toast says when a save's floor has changed since it was made.
const FLOOR_CHANGED := "This floor has changed since the save: it starts again."
## Player 2's hero, the sound of their joining, and the pause menu's button
## for leaving.
const HERO_2_SCENE := preload("res://scenes/hero_2.tscn")
const JOIN_SOUND := preload("res://assets/audio/sfx_join.wav")
const LEAVE_TEXT := "Player 2 Leaves"
## How many times the hits a foe takes to fall, in a room entered while two
## play; rounded up.
const TWO_PLAYER_HEALTH := 1.5
## How high over a hero's feet their prompt sits, in metres: over their head.
const PROMPT_HEIGHT := 2.4

# The floor's plan, in a run with a seed.
var _plan: FloorPlan
# Where a run starts, the hero's spot in the scene: a new floor starts there.
var _start_spot := Vector3.ZERO
# The floor's own music, to come back to after the Warden.
var _floor_music: AudioStream
# The run is won or lost: nothing saves by itself after that, so Continue
# never comes back to a run that is over.
var _ended := false
# Player 2's hero while they play, or null.
var _hero_2: Hero = null
# The pause menu's Player 2 Leaves, shown while they play.
var _leave_button: Button

@onready var _hero: Hero = $Hero
@onready var _hud: Hud = $Hud
@onready var _camera: FollowCamera = $Camera
@onready var _blur: DepthBlur = $Camera/DepthBlur
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _end_screen: EndScreen = $EndScreen
@onready var _lose_sound: AudioStreamPlayer = $LoseSound
@onready var _win_sound: AudioStreamPlayer = $WinSound
@onready var _stairs_sound: AudioStreamPlayer = $StairsSound
@onready var _music: AudioStreamPlayer = $Music


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	_hero.fell.connect(_on_hero_fell)
	_leave_button = _pause_menu.add_button(LEAVE_TEXT)
	_leave_button.pressed.connect(_leave)
	_pause_menu.show_button(_leave_button, false)
	_start_spot = _hero.position
	_floor_music = _music.stream
	Events.boss_woke.connect(_on_boss_woke)
	if Game.seed_text() != "":
		if not Game.check_plan():
			Toast.show_message(FLOOR_CHANGED)
		_plan = Game.floor_plan(Game.floor_number())
		print("Floor %d of seed %s:\n%s" % [Game.floor_number(), Game.seed_text(), _plan])
		# The scene's own foes are for a run without a seed.
		for child in get_children():
			if child.is_in_group(&"foes"):
				child.free()
		_build_room()
		Events.foe_fell.connect(_on_foe_fell)
		# The pause menu shows the seed as it was typed, to share the run.
		_pause_menu.footer = "Seed: %s" % Game.seed_text()
	# A new run leaves the hero where the scene has them; Continue puts them
	# back where they were.
	if Game.has_spot():
		_hero.place(Game.spot(), Game.heading())
		# The camera looked at the scene's spot in its own _ready; look at the
		# hero's at once instead of gliding there.
		_camera.jump()
	# A save made while Player 1 lay down, with Player 2 on their feet, brings
	# them back standing, with a heart.
	if Game.hearts() == 0:
		Game.add_hearts(Game.REVIVE_HEARTS)
	# The log keeps what print() says: with the game's version, a player's
	# log says which build they played.
	print("Dungeon Dash %s ready: slot %d, floor %d, %d half hearts, %d coins, %d keys" % [
			ProjectSettings.get_setting("application/config/version", ""), Saves.slot,
			Game.floor_number(), Game.hearts(), Game.coins(), Game.keys()])
	get_window().size_changed.connect(_fit_pixels)
	_fit_pixels()


# Start on a device Player 1 isn't playing with: Player 2 joins on it, and
# the pause menu never hears that Start. The dungeon gets no input while
# paused, so in the pause menu Start only closes it.
func _input(event: InputEvent) -> void:
	if _hero_2 != null or _ended or not PlayerInput.from_a_device(event) \
			or not event.is_action_pressed(&"pause"):
		return
	var device := PlayerInput.device_of(event)
	if device != _hero.input.last_device:
		_join(device)
		get_viewport().set_input_as_handled()


# Paused, the dungeon doesn't process, so the time stops with it. Each
# frame, each hero's prompt goes over their head, saying what they can do.
func _process(delta: float) -> void:
	Game.add_time(delta)
	_show_prompt(1, _hero)
	_show_prompt(2, _hero_2)


# Shows Player `player`'s prompt over their hero's head: the point over it,
# PROMPT_HEIGHT up, as the camera puts it on the screen. Without a hero,
# Player 2 not playing, there is none.
func _show_prompt(player: int, hero: Hero) -> void:
	if hero == null:
		_hud.show_prompt(player, "", Vector2.ZERO)
		return
	var head := hero.global_position + Vector3.UP * PROMPT_HEIGHT
	_hud.show_prompt(player, hero.offer(), _camera.unproject_position(head))


# A run with a seed: the room the hero is in comes from the floor's plan, its
# template with only the doors that lead to rooms, in place of the room
# before, in the floor's blocks. A fight room or the key room gets its foes
# until it is cleared; the key room holds the key, the chest room the chest
# and the stairs room the stairs, or on the last floor the Warden; the door
# to the stairs is locked until a key opens it. The scene's own room is for
# a run without a seed.
func _build_room() -> Room:
	var at := Game.room()
	var path := ARENA if _is_arena(at) else _plan.templates[at]
	var room := (load(path) as PackedScene).instantiate() as Room
	room.open_doors = _plan.doors[at]
	room.palette = Game.palette(Game.floor_number())
	var old := $Room
	remove_child(old)
	old.free()
	room.name = "Room"
	add_child(room)
	move_child(room, 0)
	room.left.connect(_on_room_left)
	Game.set_seen(at)
	var kind := _plan.kinds[at]
	if (kind == FloorPlan.Kind.FIGHT or kind == FloorPlan.Kind.KEY) and not Game.is_cleared(at):
		_fill(room, at)
	if kind == FloorPlan.Kind.KEY and not Game.is_looted(at):
		var key := KEY_SCENE.instantiate() as Pickup
		key.position = Room.MIDDLE
		key.taken.connect(Game.set_looted.bind(at))
		room.add_child(key)
	elif kind == FloorPlan.Kind.CHEST:
		var chest := CHEST_SCENE.instantiate() as Chest
		chest.position = Room.MIDDLE
		var rng := Game.rng_for(Game.floor_number(), "chest")
		chest.coins = rng.randi_range(CHEST_COINS.x, CHEST_COINS.y)
		chest.opened.connect(Game.set_looted.bind(at))
		room.add_child(chest)
		if Game.is_looted(at):
			chest.show_open()
	elif _is_arena(at):
		if not Game.is_cleared(at):
			_add_warden(room)
	elif kind == FloorPlan.Kind.STAIRS:
		_add_stairs(room)
	if at == _plan.lock_room and not Game.is_unlocked():
		var door := room.door_on(_plan.lock_side)
		door.lock()
		door.unlocked.connect(Game.set_unlocked)
	return room


# The stairs down: the stairs block in the floor under the room's middle,
# and the area over it that takes a hero down.
func _add_stairs(room: Room) -> void:
	room.put_block(Vector3i(floori(Room.MIDDLE.x), -1, floori(Room.MIDDLE.z)), "stairs")
	var stairs := STAIRS_SCENE.instantiate() as Area3D
	stairs.position = Room.MIDDLE
	stairs.body_entered.connect(_on_stairs_entered)
	room.add_child(stairs)


# True for the last floor's stairs room: the Warden's arena.
func _is_arena(at: Vector2i) -> bool:
	return _plan.kinds[at] == FloorPlan.Kind.STAIRS and Game.floor_number() == Game.LAST_FLOOR


# The Warden, a metre past the arena's middle, away from its one door, so a
# hero coming in has room.
func _add_warden(room: Room) -> void:
	var door := room.doors()[0]
	var warden := WARDEN_SCENE.instantiate() as Node3D
	warden.position = Room.MIDDLE + door.basis.z
	room.add_child(warden)


# Puts foes from the floor's table on the room's spawn points. The room has
# a generator of its own, so it holds the same foes whichever way the hero
# comes in.
func _fill(room: Room, at: Vector2i) -> void:
	var rng := Game.rng_for(Game.floor_number(), "enemies %d,%d" % [at.x, at.y])
	var spots := room.spawn_points()
	var foes := Game.foe_table(Game.floor_number()).roll(rng)
	for i in mini(foes.size(), spots.size()):
		var foe := foes[i].instantiate() as Foe
		foe.position = spots[i]
		if _hero_2 != null:
			foe.health = ceili(foe.health * TWO_PLAYER_HEALTH)
		room.add_child(foe)


# The hero walked out of the door on `side`. The physics step that noticed
# is still running: change rooms once it is done.
func _on_room_left(side: Door.Side) -> void:
	_change_room.call_deferred(side)


# The room beyond the door on `side` takes this one's place. The hero stands
# just inside its door back, facing into the room, and the camera cuts to
# them.
func _change_room(side: Door.Side) -> void:
	Game.set_room(Game.room() + FloorPlan.STEPS[side])
	var room := _build_room()
	var door := room.door_on(((side + 2) % 4) as Door.Side)
	_hero.place(door.entry(), door.basis.z)
	_place_hero_2()
	_camera.jump()


# Player 2's hero comes in beside Player 1's, on the device that pressed
# Start, with their own hearts on the HUD; Player 1 keeps the device they
# last played with. Each player's prompt shows their own device's buttons.
# Player 2 who left out of hearts joins again with full ones.
func _join(device: int) -> void:
	_hero.input.device = _hero.input.last_device
	if Game.hearts(2) == 0:
		Game.add_hearts(Game.MAX_HEARTS, 2)
	_hero_2 = HERO_2_SCENE.instantiate() as Hero
	_hero_2.name = "Hero2"
	add_child(_hero_2)
	_hero_2.input.device = device
	# Beside Player 1, so both show: heroes don't block each other.
	var beside := Vector3.UP.cross(_hero.heading()) * 0.6
	_hero_2.place(_hero.position + beside, _hero.heading())
	_hero_2.fell.connect(_on_hero_fell)
	_pair(_hero_2)
	_hud.set_players(2)
	_hud.set_devices(_hero.input.device, device)
	_pause_menu.show_button(_leave_button, true)
	Toast.show_message("Player 2 joins", null, JOIN_SOUND)


# Player 2's hero leaves, by the pause menu, and Player 1 plays on every
# device again, their prompt following the device used last. If Player 1
# lies down, alone now, the run is lost.
func _leave() -> void:
	if _hero_2 == null:
		return
	_pair(null)
	_hero_2.queue_free()
	_hero_2 = null
	_hero.input.device = PlayerInput.ALL_DEVICES
	_hud.set_players(1)
	_hud.set_devices(PlayerInput.ALL_DEVICES, PlayerInput.ALL_DEVICES)
	_pause_menu.show_button(_leave_button, false)
	Toast.show_message("Player 2 leaves")
	if _hero.is_down():
		_on_hero_fell()


# Ties the two heroes together, or with null unties Player 1: each hero's
# leash holds them near the other, and the camera and the blur frame both.
func _pair(hero_2: Hero) -> void:
	_hero.partner = hero_2
	_camera.partner = hero_2
	_blur.partner = hero_2
	if hero_2 != null:
		hero_2.partner = _hero


# Puts Player 2's hero, if they play, a step from where Player 1's stands.
func _place_hero_2() -> void:
	if _hero_2 != null:
		_hero_2.place(_hero.position + _hero.heading() * 0.6, _hero.heading())


# A hero stepped onto the stairs. As with a door, go down once the physics
# step that noticed is done.
func _on_stairs_entered(_body: Node3D) -> void:
	_go_down.call_deferred()


# Down to the next floor: its plan, its start room, and the hero where a run
# starts, with the camera cut to them.
func _go_down() -> void:
	_stairs_sound.play()
	Game.go_down()
	_plan = Game.floor_plan(Game.floor_number())
	print("Floor %d of seed %s:\n%s" % [Game.floor_number(), Game.seed_text(), _plan])
	_build_room()
	_hero.place(_start_spot, Vector3.BACK)
	_place_hero_2()
	_camera.jump()
	_autosave()


# A boss woke: its music plays.
func _on_boss_woke(_boss_name: String, _health: int, _most: int) -> void:
	_play_music(BOSS_MUSIC)


# Plays `stream` from its start, unless it is playing already.
func _play_music(stream: AudioStream) -> void:
	if _music.stream != stream:
		_music.stream = stream
		_music.play()


# A foe fell, and counts. If it was the Warden, the floor's music comes back
# and the run is won. If no other foe is left, the room is cleared, and
# stays so; while two play, a hero lying down gets up.
func _on_foe_fell(foe: Node3D) -> void:
	Game.add_felled()
	if foe is Warden:
		_play_music(_floor_music)
		_win()
	for other in get_tree().get_nodes_in_group(&"foes"):
		if other != foe and not other.is_queued_for_deletion():
			return
	Game.set_cleared(Game.room())
	if _hero_2 != null:
		_hero.revive()
		_hero_2.revive()
	_autosave()


# The window shows the 320x180 menus scaled up a whole number of times: 4 in
# a 1280x720 window, 6 at 1920x1080. Drawing the 3D at one over that keeps
# one 3D pixel the size of one menu pixel at any window size.
func _fit_pixels() -> void:
	var factor := get_window().get_stretch_transform().x.x
	get_viewport().scaling_3d_scale = 1.0 / factor


# Saves the run with the saving icon up, while it is still going: after a
# room is cleared, and at the foot of a staircase.
func _autosave() -> void:
	if not _ended:
		Saves.autosave()


# Just before a save: where the hero stands is where Continue will put them.
func _on_saving() -> void:
	Game.set_spot(_hero.position, _hero.heading())


# The Warden fell: the run is won. The end screen pauses the game, and the
# music with it; the fanfare plays on through the pause.
func _win() -> void:
	_ended = true
	Game.end_run(true)
	_win_sound.play()
	_end_screen.open("Victory", "The Warden falls, and the Ember Vault is still.", "",
			RUN_NUMBERS.instantiate())


# A hero has fallen, out of hearts. Alone, the run is lost; with two, only
# once both are down, as while one stands they can help the other up. The
# end screen pauses the game, and the music with it; the sound plays on
# through the pause.
func _on_hero_fell() -> void:
	if _ended or (_hero_2 != null and not (_hero.is_down() and _hero_2.is_down())):
		return
	_ended = true
	Game.end_run(false)
	_lose_sound.play()
	_end_screen.open("Fallen", "The dungeon keeps you this time.", "",
			RUN_NUMBERS.instantiate())
```

**Why it works:** the Windows export, with **Modify Resources** on (it
is by default), writes the icon and the details into the `.exe` itself.
It makes the icon at 16, 32, 48, 64, 128 and 256 pixels from the one
16 pixel picture, with the preset's interpolation. Each size is a whole
multiple of 16, so Nearest neighbor makes every pixel a square of equal
size. The default, Lanczos, blurs them: in a probe, scaling the
icon to 32 pixels with Lanczos turned its 15 colours into 781. An empty File Version or
Product Version takes the project's **Version**, as Windows' four
numbers: 1.0.0 becomes 1.0.0.0. A release build writes what `print()`,
warnings and errors say to `user://logs/godot.log`, and keeps the 5
newest logs (**Debug > File Logging**). When a game quits while a sound
plays, Godot reports the sound as leaked at exit, a warning and an error
in that log. `quit_game()` stops every AudioStreamPlayer, 2D and 3D
player in the tree first. The window's **X** sends the close request,
`NOTIFICATION_WM_CLOSE_REQUEST`, to every node; Settings stops the sounds
there. Then the game quits at once, or, during a run, after the pause
menu has saved.

**Checkpoint:** in Windows Explorer, open your project's `build` folder.

1. `Dungeon Dash.exe` is there, a little over 100 MB, with the sword
   icon. Right-click it and choose **Properties > Details**: File
   description and Product name read `Dungeon Dash`, File version and
   Product version `1.0.0.0`.
2. Double-click it. The title opens with `v1.0.0` in its bottom right
   corner.

   ![The title screen: New Game, Continue, Options, Achievements and Quit, with v1.0.0 small in the bottom right corner](../../docs/img/10/step-39-game.png)

3. Close the window with its **X**. Open
   `%APPDATA%\Godot\app_userdata\Dungeon Dash\logs\godot.log` in
   Notepad (paste the path into Explorer's address bar). It holds two
   lines: Godot's version, and the OpenGL version of your graphics card.
   No WARNING or ERROR.

**If it goes wrong:**

- *The log ends with `WARNING: 2 ObjectDB instances were leaked at
  exit` and `ERROR: 1 resources still in use at exit`:* a sound was
  still playing when the game quit. Every way out must go through
  `Settings.quit_game()`: check that `title.gd` and `pause_menu.gd` no
  longer call `get_tree().quit()` themselves. In a test run that quit
  with `get_tree().quit()` while a sound played, the warning showed 3
  times out of 3; with the sound stopped in the same frame, 0 times out
  of 5.
- *There is no Icon Interpolation in the list:* switch on **Advanced
  Options** at the top of the Export dialog.
- *The Export dialog says the export templates for this platform are
  missing:* do item 4 again.

**Solution:** [solutions/step-39/](solutions/step-39/)


### Step 40: A portable build and an installer

**Goal:** ship the game two ways: a zip that plays from any folder and
keeps its saves beside it, and an installer that puts it in the Start
menu and can remove it again.

Some players want a game they can unzip anywhere, a USB stick for
example, with the saves travelling along. Others want an installer.
Godot's editor has a self-contained mode for the first: a file named
`._sc_` beside the editor's `.exe` keeps its settings in a folder beside
it. An exported game doesn't follow the mark: with `._sc_` beside the
lesson's first release build, the game still wrote to `%APPDATA%`. So the
game checks for the mark itself. A new shell script, UserFolder, says where
the game's own files go: `user://`, or, in an exported game with `._sc_`
or `_sc_` beside its `.exe`, a `user_data` folder beside it. Settings, the
saves and the achievements ask it for their paths.

**Nodes and settings:**

1. In the FileSystem dock, right-click `shell`, choose **Create New >
   Script...**, set **Inherits** to `RefCounted` and **Path** to
   `res://shell/user_folder.gd`, and click **Create**. Replace its text
   with the first block of code below.

   ![user_folder.gd in the script editor: root() returns user_data beside the .exe when an exported game has ._sc_ or _sc_ beside it, else user://; the file boxed in the FileSystem dock](../../docs/img/10/step-40.png)

2. Replace `shell/settings.gd`, `shell/saves.gd` and
   `shell/achievements.gd` with the next three blocks. Only their paths
   change: each asks `UserFolder.path()`.

   ![saves.gd in the script editor at save_dir, which is now UserFolder.path("saves")](../../docs/img/10/step-40-saves.png)

3. **Export again**, as in step 39: **Project > Export**, **Export
   Project...**, untick **Export With Debug**, **Save**.
4. **The portable zip.** In Windows Explorer, tick **View > File name
   extensions** first, so that you can see a file's real name. Open your
   project's `build` folder and make a folder named `Dungeon Dash` in it.
   Copy `Dungeon Dash.exe` into that folder. Inside it, right-click,
   choose **New > Text Document** and name it `_sc_` (no `.txt` at the
   end; say **Yes** when Windows asks about changing the extension). Then
   right-click the `Dungeon Dash` folder, choose **Send to > Compressed
   (zipped) folder**, and name the zip `Dungeon Dash 1.0.0 portable.zip`.
5. **Inno Setup.** Download Inno Setup 6 from jrsoftware.org and install
   it. Its license lets you use it for any game, also one you sell.
6. **The installer's script.** In Explorer, make a folder named
   `installer` in your project, and in it a text file named
   `dungeon_dash.iss` holding the last block below (Notepad will do; Godot
   doesn't show `.iss` files). Put your own name in `AppPublisher`. Open
   the file in Inno Setup and choose **Build > Compile**. The installer,
   `Dungeon Dash 1.0.0 Setup.exe`, appears in `build`. The same from a
   command line: `ISCC.exe installer\dungeon_dash.iss`.

**Code:** `shell/user_folder.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name UserFolder
extends RefCounted
## Where the game keeps its own files (settings, saves, achievements):
## user://, or, in a portable build, a user_data folder beside the .exe.
## A portable build is an exported game with a file named ._sc_ (or _sc_)
## beside its .exe: the mark Godot's editor uses for its self-contained
## mode. An exported game doesn't follow the mark by itself, so the game
## checks for it here. Godot's log still goes to user://logs: the engine
## opens it before any script runs.

## The files beside the .exe that make a build portable.
const MARKS: Array[String] = ["._sc_", "_sc_"]
## The folder beside the .exe that a portable build keeps its files in.
const PORTABLE_FOLDER := "user_data"


## The folder for the game's files, ending in "/". The arguments are for
## the tests: the folder of the .exe, and whether the game is exported.
static func root(exe_folder := OS.get_executable_path().get_base_dir(),
		exported := OS.has_feature("template")) -> String:
	if exported:
		for mark in MARKS:
			if FileAccess.file_exists(exe_folder.path_join(mark)):
				return exe_folder.path_join(PORTABLE_FOLDER) + "/"
	return "user://"


## Where the file or folder `name` goes, such as "settings.cfg".
static func path(name: String) -> String:
	return root() + name


## Whether this is a portable build.
static func is_portable() -> bool:
	return root() != "user://"
```

**Code:** `shell/settings.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## The player's options: volumes, fullscreen, text size, the prompts, and the
## keys and controller buttons bound to each action. They are saved in
## settings.cfg and applied when the game starts. An autoload: every
## scene reaches it as Settings.
##
## The file is written safely: to settings.cfg.tmp first, then renamed over
## settings.cfg, with the good file it replaces kept as settings.cfg.bak. A
## missing or broken file loads the .bak, and a value that is missing or of
## the wrong kind keeps its default without losing the others.
##
## It owns the sound's volumes, so it also stops every sound before the game
## quits: quit_game(), and the window's X.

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
	&"dodge": "Dodge",
	&"interact": "Interact",
	&"pause": "Pause",
}
## The device an Input Map event names to mean every keyboard and every
## controller, as the project's own bindings do.
const ALL_DEVICES := -1

## Where the options are saved: user://settings.cfg, or beside a portable
## build's .exe (UserFolder). The tests point it at a file of their own.
var path := UserFolder.path("settings.cfg")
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


# The window's X, or Alt+F4: the game quits at once (or, during a run, once
# the pause menu has saved), so the sounds stop now.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		stop_sounds()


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


## Stops every sound, then quits. A sound still playing as the game quits is
## reported at exit as leaked, a warning and an error in the player's log.
## The title's Quit and the pause menu's close quit with it.
func quit_game() -> void:
	stop_sounds()
	get_tree().quit()


## Stops every sound in the game.
func stop_sounds() -> void:
	for type: String in ["AudioStreamPlayer", "AudioStreamPlayer2D", "AudioStreamPlayer3D"]:
		for player in get_tree().root.find_children("*", type, true, false):
			player.call(&"stop")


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

**Code:** `shell/saves.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## The three save slots, saves/slot_1.json to slot_3.json, and the run
## being played. A save is written to slot_N.json.tmp first and then renamed
## over slot_N.json, and the good save it replaces is kept as slot_N.json.bak.
## The backups roll: the .bak before it becomes .bak2, and that one .bak3. A
## crash while writing never leaves a half-written save, and a slot whose
## main file is missing or broken loads the newest backup that is good. An
## autoload, reached as Saves.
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
## The backups kept of each slot's file, newest first.
const BACKUPS: Array[String] = [".bak", ".bak2", ".bak3"]
## The spinning icon and "Saving... Do not turn off" that autosave() shows.
const SAVING_ICON := preload("res://shell/saving_icon.tscn")
## The least time the icon stays up, in seconds, so it can be read.
const SAVING_SHOWN := 2.0

## Where the saves go: user://saves, or beside a portable build's .exe
## (UserFolder). The tests point it at a folder of their own.
var save_dir := UserFolder.path("saves")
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
	# Only a good save becomes a backup; a broken one is just replaced.
	if not _read(path).is_empty():
		_roll_backups(path)
	return DirAccess.rename_absolute(path + ".tmp", path)


## Loads a slot, from its newest good backup if the main file is missing or
## broken. Returns false, and changes nothing, if none is good.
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


# A slot's save: its main file, or if that is missing or broken the newest
# backup that is good, or an empty Dictionary if none is.
func _good_save(n: int) -> Dictionary:
	var data := _read(slot_path(n))
	for backup in BACKUPS:
		if not data.is_empty():
			break
		data = _read(slot_path(n) + backup)
	return data


# Makes room for a new backup: each one moves down a place, oldest first, the
# last dropping out, and the file at `path` becomes the newest.
func _roll_backups(path: String) -> void:
	for i in range(BACKUPS.size() - 1, 0, -1):
		if FileAccess.file_exists(path + BACKUPS[i - 1]):
			DirAccess.rename_absolute(path + BACKUPS[i - 1], path + BACKUPS[i])
	DirAccess.rename_absolute(path, path + BACKUPS[0])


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

**Code:** `shell/achievements.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## The player's achievements: the game's list, the counts they follow, and
## which are unlocked. The game adds to a count with add(), such as
## Achievements.add(&"crops_harvested"), or connects its event bus to it:
## Events.stat_added.connect(Achievements.add). Every achievement that
## follows that count and reaches its goal unlocks, once, with a toast. An
## autoload, reached as Achievements. A game with no achievements leaves
## LIST empty, and the title hides its Achievements button.
##
## They belong to the player, not to a save slot: they are kept in
## achievements.cfg, so New Game in any slot, or a slot saved over,
## leaves them as they are.

## Emitted once, when an achievement unlocks.
signal unlocked(achievement: AchievementData)

## The game's achievements, in the order the achievements screen lists
## them: preload() each AchievementData .tres here, so an exported game finds
## them all.
const LIST: Array[AchievementData] = [
	preload("res://data/achievements/stairs.tres"),
	preload("res://data/achievements/embers.tres"),
	preload("res://data/achievements/warden.tres"),
	preload("res://data/achievements/untouched.tres"),
	preload("res://data/achievements/pots.tres"),
	preload("res://data/achievements/hoard.tres"),
	preload("res://data/achievements/together.tres"),
	preload("res://data/achievements/revive.tres"),
]
## The badge a hidden achievement shows until it unlocks. With none, the
## screen shows no badge for it.
const LOCKED_ICON: Texture2D = preload("res://data/achievements/locked.tres")
## The fanfare the unlock toast plays.
const FANFARE := preload("res://assets/audio/sfx_achievement.wav")

## Where they are kept: user://achievements.cfg, or beside a portable
## build's .exe (UserFolder). The tests point it at a file of their own.
var path := UserFolder.path("achievements.cfg")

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

**Code:** `installer/dungeon_dash.iss`:

```ini
; SPDX-License-Identifier: MIT
; Inno Setup script for Dungeon Dash's installer. Export the game to
; build/Dungeon Dash.exe first, then compile this file in Inno Setup (or run
; ISCC.exe installer\dungeon_dash.iss): the installer is written to build/.
; It installs for the player alone, with no administrator needed, and makes
; a Start menu entry; Settings > Apps can uninstall it. The installed game
; keeps its files in %APPDATA%, so no ._sc_ goes with it.

[Setup]
AppName=Dungeon Dash
AppVersion=1.0.0
AppPublisher=Your Name
DefaultDirName={autopf}\Dungeon Dash
DefaultGroupName=Dungeon Dash
PrivilegesRequired=lowest
OutputDir=..\build
OutputBaseFilename=Dungeon Dash 1.0.0 Setup
UninstallDisplayIcon={app}\Dungeon Dash.exe
Compression=lzma2
SolidCompression=yes
WizardStyle=modern

[Files]
Source: "..\build\Dungeon Dash.exe"; DestDir: "{app}"

[Icons]
Name: "{group}\Dungeon Dash"; Filename: "{app}\Dungeon Dash.exe"
Name: "{autodesktop}\Dungeon Dash"; Filename: "{app}\Dungeon Dash.exe"; Tasks: desktopicon

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Run]
Filename: "{app}\Dungeon Dash.exe"; Description: "{cm:LaunchProgram,Dungeon Dash}"; Flags: nowait postinstall skipifsilent
```

**Why it works:** `OS.has_feature("template")` is true only in an
exported game, so the game run from Godot always keeps its files in
user://, and the tests' own folders are left alone.
`OS.get_executable_path()` is the `.exe`'s full path, and its folder is
where `_sc_` is looked for. Every load and save already used the
`_absolute` versions of `DirAccess`'s functions, which take a full
Windows path as well as a `user://` one, so nothing else changes. Godot's
log is the one file the game can't move: the engine opens it before any
script runs, so a portable game still writes it to
`%APPDATA%\Godot\app_userdata\Dungeon Dash\logs`. The installer
installs with `PrivilegesRequired=lowest`, for the player alone, so it
needs no administrator; `{autopf}` is then their own
`AppData\Local\Programs` folder. It has no `_sc_`, so the installed game
keeps its files in `%APPDATA%`, as the game run from Godot does.

**Checkpoint:**

1. Unzip `Dungeon Dash 1.0.0 portable.zip` somewhere else, such as your
   Desktop, and double-click `Dungeon Dash.exe` in the unzipped folder.
   Choose **New Game** and slot 1, type a name and choose **Done**, then
   **Done** again with no seed, and close the window with its **X** in the
   first room. The unzipped folder
   now holds `user_data\saves\slot_1.json` beside the `.exe`. Start the
   game again: **Continue** is lit.
2. Double-click `build\Dungeon Dash 1.0.0 Setup.exe`. Click **Next**
   three times (the folder, which is in your own
   `AppData\Local\Programs`; the Start menu folder; the desktop shortcut,
   left unticked), then **Install**, then **Finish** with **Launch
   Dungeon Dash** ticked. The game opens on the title. Its saves are
   those of the game you run from Godot, not the portable copy's: both
   keep their files in `%APPDATA%\Godot\app_userdata\Dungeon Dash`.
3. Close it. The Start menu has a **Dungeon Dash** folder with the game
   in it, and **Settings > Apps** lists **Dungeon Dash version 1.0.0**.
   Uninstall it from there: the game's folder, the Start menu entry and
   the list's entry go; the saves in `%APPDATA%` stay.

**If it goes wrong:**

- *The portable copy's saves go to `%APPDATA%`, and there is no
  `user_data` folder:* the mark is probably `_sc_.txt`, with Explorer
  hiding the `.txt`. Tick **View > File name extensions** and rename it.
  In a test, UserFolder with only `_sc_.txt` beside the `.exe` chose
  user://.
- *Inno Setup stops with `Source file "...\build\Dungeon Dash.exe" does
  not exist`:* export the game first (item 3), and keep the `.iss` file
  in `installer`, beside `build`.

**Solution:** [solutions/step-40/](solutions/step-40/)


### Step 41: Linux and the Steam Deck

**Goal:** export the game for Linux as one file, and check it as a Steam
Deck would show it: in a 1280 x 800 window, with the Deck's controls
showing Xbox buttons.

The Steam Deck runs Linux, and its screen is 1280 x 800. Godot exports
for Linux from the same project with a second preset. This step checks
the build on Linux running inside Windows (WSL, the Windows Subsystem for
Linux), which shows a Linux program in a window of its own. If you have a
Linux PC or a Deck, use that instead: the same file runs there. Prompts
also learns the Deck's maker, Valve, so the Deck's controls show Xbox
buttons, as its A, B, X and Y sit where an Xbox controller's do.

**Nodes and settings:**

1. **Project > Export**, then **Add... > Linux**. Leave **Runnable**
   ticked. Set **Export Path** to `build/linux/Dungeon Dash.x86_64`. In
   **Options**, under **Binary Format**, tick **Embed PCK** and leave
   **Architecture** at `x86_64`. In **Resources**, set **Filters to
   exclude files/folders** to `tests/*`, as for Windows. The Linux export
   templates came with the Windows ones in step 39.

   ![Project > Export with the Linux preset: Export Path build/linux/Dungeon Dash.x86_64, Embed PCK on, Architecture x86_64](../../docs/img/10/step-41.png)

2. Replace `shell/prompts.gd` with the code below. `VENDORS` gets
   Valve's vendor ID, `0x28DE`, and `NAME_WORDS` gets `"steam"`.

   ![prompts.gd in the script editor: 0x28DE: Brand.XBOX in VENDORS and "steam": Brand.XBOX in NAME_WORDS](../../docs/img/10/step-41-prompts.png)

3. **Export:** with the Linux preset picked, click **Export
   Project...**, untick **Export With Debug** and click **Save**. The file
   is about 78 MB: the engine and the game in one.
4. **Linux on Windows.** Open PowerShell and run
   `wsl --install -d Ubuntu-24.04`. Restart Windows if it asks; when
   Ubuntu first opens, it asks for a user name and a password for Linux.
   Then, in Ubuntu, install the libraries the game draws, plays sound
   and reads input with:

   ```
   sudo apt update
   sudo apt install libgl1 libegl1 libgl1-mesa-dri libxcursor1 libxinerama1 libxrandr2 libxi6 libxkbcommon0 libxkbcommon-x11-0 libwayland-client0 libwayland-cursor0 libwayland-egl1 libdecor-0-0 libfontconfig1 libasound2t64 libpulse0 libdbus-1-3 libudev1
   ```

5. **Copy it and run it** at the Deck's size. Windows' C: drive is
   `/mnt/c` in Ubuntu, so a project in `C:\Games\dungeon-dash` is
   `/mnt/c/Games/dungeon-dash`:

   ```
   mkdir -p ~/dd
   cp "/mnt/c/Games/dungeon-dash/build/linux/Dungeon Dash.x86_64" ~/dd/
   cd ~/dd
   chmod +x "Dungeon Dash.x86_64"
   "./Dungeon Dash.x86_64" --resolution 1280x800
   ```

6. **On a Steam Deck** (not tried on a Deck for this lesson): copy the
   file to the Deck, for example on a USB stick. In Desktop Mode,
   right-click it, choose **Properties > Permissions** and tick **Is
   executable**. In Steam, choose **Games > Add a Non-Steam Game to My
   Library...**, **Browse...** to the file and add it. Back in Game Mode,
   it is in your library, and Steam gives it the Deck's controls as an
   Xbox-style controller.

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
## last, and from its name and maker, which brand it is. With two players,
## each on their own controller, each brand can be asked for by number.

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
## The makers' USB vendor IDs: Microsoft, Sony and Nintendo, and Valve, whose
## Steam Deck controls and Steam Input controller are laid out as Xbox's.
const VENDORS: Dictionary[int, Brand] = {
	0x045E: Brand.XBOX,
	0x054C: Brand.PLAYSTATION,
	0x057E: Brand.NINTENDO,
	0x28DE: Brand.XBOX,
}
## Words in a controller's name that give its layout away, for pads made by
## others in a brand's layout, or when the system gives no vendor ID.
const NAME_WORDS: Dictionary[String, Brand] = {
	"xbox": Brand.XBOX,
	"xinput": Brand.XBOX,
	"steam": Brand.XBOX,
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


## The brand whose glyphs a prompt for one controller shows, by its device
## number: the one picked in Options, or on Auto that controller's own, from
## its maker's ID or its name. Two players can hold two brands.
func brand_for(device: int) -> Brand:
	if Settings.prompt_style != Brand.UNKNOWN:
		return Settings.prompt_style as Brand
	if device == pad:
		return brand
	return brand_of(Input.get_joy_name(device), Input.get_joy_info(device))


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


## A controller button's name as a brand prints it, such as "A", "Cross" or
## "RB": the shown brand, or `for_brand` if it is given.
func button_name(button: JoyButton, for_brand: int = -1) -> String:
	var names: Dictionary = BRAND_BUTTONS.get(_brand_or_shown(for_brand), {})
	if names.has(button):
		return names[button]
	if PAD_NAMES.has(button):
		return PAD_NAMES[button]
	return "Button %d" % button


## A controller button's glyph, or null if it has none: from the shown
## brand's row of BRAND_ICONS (or `for_brand`'s, if it is given), or from the
## course's glyphs for a controller of no known brand.
func button_glyph(button: JoyButton, for_brand: int = -1) -> Texture2D:
	var shown := _brand_or_shown(for_brand)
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
## if it has no button: as the shown brand prints it, or `for_brand`.
func pad_name(action: StringName, for_brand: int = -1) -> String:
	var buttons := Settings.bindings(action, true)
	if buttons.is_empty():
		return ""
	return button_name((buttons[0] as InputEventJoypadButton).button_index, for_brand)


## The glyph of the controller button bound to an action, or null if it has
## no button or the button has no glyph: the shown brand's, or `for_brand`'s.
func pad_glyph(action: StringName, for_brand: int = -1) -> Texture2D:
	var buttons := Settings.bindings(action, true)
	if buttons.is_empty():
		return null
	return button_glyph((buttons[0] as InputEventJoypadButton).button_index, for_brand)


# `for_brand` as a Brand, or the shown brand for -1.
func _brand_or_shown(for_brand: int) -> Brand:
	return shown_brand() if for_brand < 0 else for_brand as Brand
```

**Why it works:** each platform has its own export template, and the
templates you downloaded in step 39 hold Linux's as well. Embed PCK puts
the game's data inside the program, so the build is one file. Linux knows
a program by a permission, not by a `.exe` ending: `chmod +x` gives the
file that permission. On Linux, `user://` is
`~/.local/share/godot/app_userdata/Dungeon Dash`, so the saves go there.
The stretch keeps whole pixels: 1280 / 320 is 4 and 800 / 180 is 4.4, so
the game is drawn 4 times over, 1280 x 720, with a 40 pixel band above
and below. On a Deck the game sees its controls by Valve's vendor ID, or,
through Steam Input, as a controller named "Steam Virtual Gamepad"; the
ID and the word `steam` both give the Xbox brand.

**Checkpoint:**

1. Run the game as in item 5. A 1280 x 800 window opens on the title,
   with `v1.0.0` in the corner and a black band above and below the
   picture. Press **Down** twice: the hand moves to **Options**. Press
   **Up** twice.
2. Press **Enter** on **New Game**, **Enter** on slot 1, **Enter** (Done)
   on the name and **Enter** (Done) on the seed: the dungeon's first room
   opens. Press **Escape**: the pause menu opens with the seed at its
   foot. Close the window with its **X**.
3. In Ubuntu, `ls ~/.local/share/godot/app_userdata/"Dungeon Dash"/saves`
   shows `slot_1.json`. Run the game again: **Continue** is lit.

Under WSL the terminal shows `WARNING: Could not set V-Sync mode, as
changing V-Sync mode is not supported by the graphics driver.` That is
WSL's graphics driver; the game runs on.

**If it goes wrong:**

- *`Permission denied` when you start the game:* the file has lost its
  executable permission. A zip made on Windows does that: in a test, the
  game unpacked from one on Linux stopped with `Permission denied` until
  `chmod +x`. Run `chmod +x "Dungeon Dash.x86_64"`, or, on a Deck, tick
  **Is executable** again.
- *The Deck test fails with `Valve's ID should show Xbox buttons (brand
  1), not brand 0`:* `VENDORS` is missing the `0x28DE: Brand.XBOX,` line,
  so a Deck seen only by its ID shows Unknown's glyphs.

**Solution:** [solutions/step-41/](solutions/step-41/)


### Step 42: How the art and sounds were made

**Goal:** see where every picture, sound and song in the game comes from,
rebuild them all from their sources, and find what the builds made in
your own project.

Nothing in `assets/` was drawn or recorded by hand. Each picture comes
from a Lua script that Aseprite runs, each sound from Bfxr's settings, and
each song from a Boscaceoil Blue file; the course's tools turn them into
the files you copied from `starter/`.

**Nodes and settings:** items 1 and 2 are optional and change nothing in
your project. They run in the course folder, the one that holds the
course's `tools/` folder and this lesson's `source/` folder. The public
copy of the course has neither, because the art and sounds aren't
released for reuse. If your copy has no `source/` folder, read the table
and go on to item 3.

The sources, in `source/` beside this README:

| File | What it is | What it makes |
| --- | --- | --- |
| `art/heroes.lua`, with `art/lib/hero_rig.lua` | A Lua script that Aseprite runs | The heroes' paper doll on four pages, one sheet per layer item: the body in two skins, the tunic in two colours, the cropped hair and the tail, the helmet and the sword; idle and walk, the three swings, the dodge, hurt and down, in four facings |
| `art/archer.lua` | The same | The bone archer on the heroes' rig: the skeleton, its hood and its bow; idle and walk, aim and shoot, hurt and fall |
| `art/creatures.lua` | The same | The mire blob, the bat and the Warden, one animation per row |
| `art/blocks.lua` | The same | The rooms' blocks (floors, walls, pillars, door frames, stairs and water), each a 48 x 32 texture holding a BoxMesh's six faces, in the three floors' colours, and a material for each |
| `art/props.lua` | The same | The props and their shadows, the bars, the brazier's and the torch's flames, and the pot breaking |
| `art/effects.lua` | The same | The sword's arcs, the hits, dust and bursts, the arrow, the heal and revive glows, the Warden's shockwave and the archer's glint |
| `art/hud.lua` | The same | The hearts, coin and key, the floor banner, the boss bar, the map's cells, the saving icon and the badges |
| `art/title_logo.lua`, `art/app_icon.lua` | The same | The title and the 16 x 16 icon |
| `art/course_ui.lua` | The same | Copies the course's font, menu kit, button prompts, brand glyphs, focus hand and keyboard keys into `assets/ui/` |
| `audio/*.bfxr` | Bfxr sound settings, as bfxr.net saves them | The 31 sound effects, from `sfx_achievement` to `ui_move` |
| `audio/music_dungeon.ceol`, `audio/music_boss.ceol` | Boscaceoil Blue songs | The dungeon's music and the Warden's |

To run the builds you need Git Bash, Aseprite (1.2.15 or later), the
Godot 4.7.2 console build (`Godot_v4.7.2-stable_win64_console.exe`),
Node.js with the Bfxr2 library, and Boscaceoil Blue 3.1.2. Copy
`tools/local.env.example` to `tools/local.env` and put the path to each
one in it; the course's own `README.md` lists them. Then, in Git Bash in
the course folder:

1. `bash tools/build_art.sh projects/10-dungeon-dash` prints one `== art:`
   line per script, then `art ok (110 sheets)`, `make_resources: wrote 68
   resource(s)`, `placeholders: 145 file(s), 0 written, 0 removed` and
   `starter built (253 files)`, and ends with `manifest updated (324
   files)`. It took about 30 seconds.
2. `bash tools/build_audio.sh projects/10-dungeon-dash` prints a
   `rendered` line for each of the 31 sounds, then `exported` for
   `music_boss.wav` with `16 bars, 1209600 frames, 0 clipped` and for
   `music_dungeon.wav` with `16 bars, 1693440 frames, 0 clipped`. It took
   under 3 minutes. `git status projects/10-dungeon-dash` then lists no
   file: both builds wrote everything again, and nothing changed.

Now, in your own project, what the builds made:

3. Open `scenes/blob.tscn` and select **Picture**. Its **Sprite Frames**
   is `assets/art/mob_blob.tres`, which `tools/make_resources.gd` wrote
   from the sheet `creatures.lua` drew and the JSON file beside it. The
   **SpriteFrames** panel at the bottom lists its animations.

   ![blob.tscn with Picture selected: Sprite Frames, boxed, is mob_blob.tres; the SpriteFrames panel lists burst, hop, hurt, idle and lunge, with idle's four frames at x 16.0; mob_blob.tres boxed in the FileSystem dock](../../docs/img/10/step-42.png)

4. In the FileSystem dock, select `assets/audio/music_dungeon.wav` and
   open the **Import** dock beside the Scene dock.

   ![The Import dock for music_dungeon.wav: Loop Mode, boxed, is Forward; the Inspector shows Loop Begin 0 and Loop End 1693439](../../docs/img/10/step-42-song.png)

**Code:** none. The step's test, `test_s42_every_asset_loads` in
`tests/test_wrapup.gd`, comes with the tests in step 43.

**Why it works:** Aseprite runs a script with `-b --script` without
opening its window, so a build can draw every picture again, the same
way each time. Each export has a JSON file beside it that names its
script and, for an animated sheet, its cell size, rows and each frame's
time in milliseconds; `make_resources.gd` turns that into a SpriteFrames
at 100 FPS, so a frame's duration is its time in hundredths of a second.
A sound's Bfxr settings give the same sound every time, and the song is
cut to exactly one loop with its Loop Mode set to Forward in its
`.import`, so it repeats with no gap. `assets/manifest.json` lists every
file with the script it came from and a hash of its bytes, which is how
the builds can tell that nothing changed.

**Checkpoint:** in your project, open `scenes/blob.tscn`, select
**Picture** and click **idle** in the SpriteFrames panel: four green
blob frames, each `x 16.0` at 100 FPS, 160 ms, the time `creatures.lua`
gave it. Select `assets/audio/music_dungeon.wav`: the Import dock shows
**Loop Mode** Forward.

**If it goes wrong:**

- *`build_art.sh` stops with `ASEPRITE is not set or not found (set it in
  tools/local.env)`:* the path in `tools/local.env` is still the
  example's, or points to no file. Put the full path to `Aseprite.exe`
  there; the other tools are checked the same way.
- *In step 43, `test_s42_every_asset_loads` says a file `doesn't load:
  copy it from starter/ again`:* the file was cut short while copying (in
  a test, `fx_hit.tres` cut to half its length failed with that line, and
  no other test noticed). Copy it from `starter/assets/` again.
- *The Import dock shows **Loop Mode** Detect From WAV for
  `music_dungeon.wav`.* Step 2's item 3 was skipped. Set it to **Forward**
  and click **Reimport**, and the same for `music_boss.wav`: without it
  each song plays once and stops.

**Solution:** [solutions/step-42/](solutions/step-42/)


### Step 43: Run the tests

**Goal:** copy the lesson's tests into your project and run them all on one
screen: every test should read PASS.

**Nodes and settings:**

1. In Windows Explorer, open this lesson's `starter` folder and copy its
   `tests` folder into your project folder, next to `project.godot`.
2. Switch back to Godot. The FileSystem dock now shows `tests` with ten
   files: `run_tests.gd`, `run_tests.tscn`, `run_tests_screen.gd`, and the
   tests themselves, `test_part1.gd` to `test_part6.gd` and
   `test_wrapup.gd`.
3. Double-click `tests/run_tests.tscn` to open it.

   ![The test screen open in the editor: run_tests.tscn is boxed in the FileSystem dock, in the tests folder](../../docs/img/10/step-43.png)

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
`test_s01_s06_main_scene_is_the_dungeon`, checks something a later step
replaces: from step 7 the game starts on the title, not in the dungeon.
The tests reach the game only through scene paths, node names and calls
by name, never its class names, so each file loads in your project
however far it has come. Many tests play the game for you, pressing
actions as a player would: the longest, `test_s28_a_bot_plays_a_seeded_run`,
is a bot that plays seed MOSS from the first room to the Warden. On each
floor it finds the way through the plan's doors to the key, then to the
stairs, unlocking the locked door on the way, and clears every room it
enters, its foes falling to one hit. The screen runs the tests in a second
Godot with `--fixed-fps 60`: the game's clock then moves a sixtieth of a
second each frame however fast the frames come, so a cooldown, a lunge
and a room's bars take the same frames on a fast machine and a slow one.
Every test saves into `user://test_saves`, its options and achievements
too, never over your own.

**Checkpoint:** with `run_tests.tscn` open, press **F6** (Run Current
Scene).

- PASS lines appear one after another for about half a minute.
- At the end the top line reads **219 passed, 0 failed, 0 pending**, and
  every line is a green PASS.
- Press **Up** and **Down**, or the D-pad or the stick, to scroll. Press
  **Escape**, or **B**, to close the window.

![The test screen after the run: "219 passed, 0 failed, 0 pending" at the top, then green PASS lines ending with test_s42_every_asset_loads, a scroll bar on the right, and the keys along the bottom](../../docs/img/10/step-43-game.png)

**If it goes wrong:** *a red line reads `FAIL test_s24_...` or another
step's number.* The number after `test_s` is the step to look at again, and
the message says what the test expected. If the bot's test fails, its
message names the floor and the room it was in.

**Solution:** [solutions/step-43/](solutions/step-43/)

## What you built

- **Part 1:** a game that starts, pauses and saves: blocks in a
  MeshLibrary painted into a GridMap, a camera that draws the 3D at
  320 x 180 and scales it up with Nearest, the paper-doll hero as
  billboards in eight directions, the shell's menus wired to the dungeon,
  and save data of the game's own.
- **Part 2:** the HD-2D look: torches that light the sprites, shadows and
  fog, glow and a blur of our own above and below the playing field, light
  through a doorway, and a camera that moves by whole pixels.
- **Part 3:** the hero, enemies and fights: the hero's state machine,
  hits in 3D with a flash, the HUD over the 3D, the blob on a baked
  navigation mesh, hit-stop, knockback and shake, the archer's line of
  sight, the bat and weighted drops, and rooms whose bars hold you in
  until they are cleared.
- **Part 4:** a run of seeded rooms: room templates, a floor from the
  seed, doors between rooms, a key, a locked door and a chest, three
  floors with a map, the Warden in three phases, and the win and the lose.
- **Part 5:** a map of how the project fits together, a Theme of the HUD's
  own, audio buses with a reverb send and a sidechain, an autosave with
  rolling backups, and a save that rebuilds a generated run.
- **Part 6:** two players: which device pressed what, Player 2 joining,
  one camera for two, reviving a partner, and prompts for each player's
  own device.
- **Wrap-up:** a release build, a portable zip and an installer, Linux
  and the Steam Deck, how the art and sounds are made, and tests that
  check every step, one of them a bot that plays a whole run.

How the HD-2D look is made, once more:

| You want | Use | As in |
| --- | --- | --- |
| Rooms you paint in 3D | a MeshLibrary of block meshes, painted into a GridMap | the blocks and the first room (steps 4 and 5) |
| Big, steady pixels in 3D | the 3D drawn at 320 x 180 and scaled up with Nearest (`scaling_3d_mode`) | the camera (step 5) |
| 2D characters in a 3D world | AnimatedSprite3D billboards, the facing row picked from the camera | the hero (step 6) |
| Sprites the torches light | `shaded` sprites and OmniLight3Ds | the torches (step 9) |
| Shadows and a dark far edge | light shadows, blob shadows and fog | step 10 |
| The blur above and below the playing field | a blur shader of our own, as Compatibility draws no depth of field | DepthBlur (step 11) |
| Light pouring through a door | an AreaLight3D | step 12 |
| A camera that doesn't shimmer | its moves snapped to whole texels | step 13 |
| A flash on a sprite in 3D | a sprite shader with an instance uniform | hits (step 15), FlashSprite (step 29) |
| Foes that find their way | a NavigationRegion3D baked from the room | the blob (step 17), each room (step 22) |
| A hit that feels hard | hit-stop, knockback and a shake in whole texels | step 18 |
| One hero for each controller | `event.device` on every input event | PlayerInput (step 34) |

## Exercises

1. **A wider band.** Select the dungeon's **DepthBlur** (under **Camera**)
   and set **Sharp** to 0.5, then to 6. Which parts of the room blur each
   time, and what would the look lose if nothing blurred at all?
2. **Shimmer.** In `follow_camera.gd`'s `_place()`, use `drift.x` and
   `-drift.z * basis.z.y` as they are, without `snappedf()`. Walk slowly
   along a wall: what do the blocks' edges do, and why does step 13 move
   the camera by whole texels?
3. **Hits without weight.** In `hero.gd`, set `HIT_STOP` and
   `SHAKE_DEALT` to 0.0 and fight a blob. What is missing? Then set
   `HIT_STOP` to 0.2: why is a twentieth of a second enough?
4. **Bigger floors.** In `floor_plan.gd`, set `FIGHTS_LEAST` and
   `FIGHTS_MOST` to 6 and 8. Do the tests still pass, and which ones tell
   you that every seed still makes a whole floor that the bot can play?
5. **Tougher for two.** Change `TWO_PLAYER_HEALTH` in `dungeon.gd` from
   1.5 to 2.0. How many hits does each foe take now? The bat takes 2
   either way: why, and why does the Warden keep its own health?
6. **A ninth achievement.** Add "Treasure Hunter": open 10 chests. Report
   a `chests_opened` stat with `Events.stat_added` in `chest.gd`'s
   `_on_used()`, make `data/achievements/chests.tres` with that stat and a
   goal of 10 (borrow a badge from `achievements.png` for now), and add it
   to `Achievements.LIST`. What would go wrong if the stat were reported in
   `show_open()` instead?
