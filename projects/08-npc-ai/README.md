# 08 NPC AI

**Tested with:** Godot 4.7.2 stable, Compatibility renderer, Jolt Physics,
Windows 10.

You build a stealth delivery in a small village, seen from above in 3D. The
villagers are planning a surprise party for the strict old reeve, and you
are the messenger who carries their three invitations. The reeve's guards
must not see you. Guards patrol, spot you, chase, search, give up and go
back to their posts. Villagers keep a daily timetable: they work at the
market by day, eat at the inn at dusk and sleep at home at night. Each
letter goes to a person, not a door, so you must find them where their
timetable puts them at that hour. A guard who catches you walks you back to
the inn, and an hour is lost. The party starts at midnight: an invitation
still in your satchel then, and the surprise is spoiled.

**You will learn:** navigation meshes, baked in the editor and at run time;
agents that find a path round the houses and step round each other; how a
guard sees, with a vision cone, an angle check and a ray, and how it hears;
the guard as a state machine; a small behavior tree for the villagers, and
when a tree fits better than a state machine; daily schedules as resources
driven by a clock; a debug overlay that shows what every character is
thinking; lit windows with AreaLight3D, new in 4.7. Part 4 keeps the game
at a steady 60 frames a second, even on a laptop's built-in graphics.

**Before you start:** game 02 for 3D scenes, materials, CharacterBody3D and
the follow camera; game 06 for node states and the state machine; game 07
for signals, `await` and the event bus. This lesson uses them and links
back instead of teaching them again.

## How this lesson works

- **You build in your own new project,** not in this folder. Step 1 creates
  it.
- **The art, sounds and font are ready-made** in this lesson's `starter/`
  folder. You copy them in at step 2.
- **The menus come ready-made too.** `starter/shell/` holds the course's
  title screen, pause menu, options, controls, button prompts and save
  slots, with the earlier games taken out. This course calls it the
  *shell*. This lesson's shell is the newest: it has game 07's focus hand,
  menus that remember where you were, and an on-screen keyboard for naming
  saves. Part 1 connects it to this game; you write every other scene and
  script yourself.
- **Every step ends with a checkpoint:** what to press, and what you should
  see. Don't move on until yours matches.
- **Stuck?** Each step links to a `solutions/step-XX/` folder. That is the
  project as it should look after the step. Open it in Godot (Project
  Manager > Import) and compare it with yours.
- **3D in Godot:** positions are in metres. Y points up, and the camera
  looks along −Z, so "forward" means toward negative Z. In this village −Z
  is north. Rotations in the Inspector are in degrees.

## Part 1: a game that starts, pauses and saves

### Step 1: Create your project

**Goal:** make a new Godot project with this course's display settings, the
Jolt physics engine, and a first 3D scene that prints a message when the
game starts.

**Nodes and settings:**

1. Open Godot 4.7.2. In the Project Manager, click **Create** and fill in:
   - **Project Name:** `NPC AI`. Godot names the project's folder after
     it: `npc-ai`.
   - **Project Path:** where that folder goes. Click **Browse**, pick a
     folder of your own, such as **Documents**, and leave **Create Folder**
     on.
   - **Renderer:** Compatibility

   Leave **Edit Now** ticked and click **Create**.

   ![The Create New Project dialog: Project Name reads NPC AI; Project Path ends in npc-ai, with Create Folder on and a green tick; Compatibility is chosen under Renderer. All three are boxed](../../docs/img/08/step-01-create.png)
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

   These are game 02's settings. Godot says at the bottom of the window
   that the engine change needs a restart: click **Save & Restart**. The
   editor closes and opens the project again.
3. In the **FileSystem** dock, right-click `res://`, choose **Create New >
   Folder...** and make a folder named `scenes`. Make a second folder named
   `scripts`.
4. Choose **Scene > New Scene**. In the Scene dock, click **3D Scene**.
   Double-click the new `Node3D` and rename it `Village`.
5. Press **Ctrl+S** and save the scene as `res://scenes/village.tscn`.
6. Right-click `Village` and choose **Attach Script**. Set **Template** to
   **Object: Empty** and **Path** to `res://scripts/village.gd`, then click
   **Create**.

**Code:** replace everything in `scripts/village.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The village: the scene the game plays in. For now it only says that the
## project runs.


func _ready() -> void:
	print("NPC AI ready")
```

**Why it works:** the menus and the HUD draw at 320×180 and are scaled up
into the 1280×720 window in whole steps, so their pixels stay square and
sharp. 3D is drawn at the window's full size, so the 320×180 setting
doesn't blur the village. **Physics Engine** picks the code that moves
every body and answers every ray: Jolt is the one this lesson uses, and the
default would leave the choice to Godot, so name it.

**Screenshot:** ![Project Settings on the General tab with Advanced Settings on and Physics > 3D selected; Physics Engine, set to Jolt Physics, is boxed](../../docs/img/08/step-01.png)

The six Display settings and the texture filter are in the same places as
in game 02; this picture shows the physics engine. A circular arrow next to
a setting means it has been changed; click the arrow to put the default
back.

**Checkpoint:** press **F5**. The first time, Godot asks which scene to run:
click **Select Current**. A 1280×720 window opens, empty and grey, because
the scene has nothing to show yet. The **Output** panel at the bottom of the
editor shows `NPC AI ready`. Close the window.

**If it goes wrong:** *Physics Engine still reads DEFAULT after the
restart.* You closed Project Settings before clicking **Save & Restart**, so
the editor never restarted. Set it again and click **Save & Restart**.

**Solution:** [solutions/step-01/](solutions/step-01/)

### Step 2: Copy the starter files

**Goal:** bring in the lesson's textures, materials, paper-doll sprites,
sounds and font, and the course shell, then show the shell's title screen
with this game's logo, music and focus hand.

**Nodes and settings:**

1. In Windows Explorer, open this lesson's `starter` folder. Copy its
   `assets` and `shell` folders into your project folder, next to
   `project.godot`. Don't copy `starter` itself: it holds a `.gdignore`
   file, which makes Godot skip the folder it is in.
2. Switch back to Godot. It imports the new files, which takes a few
   seconds. The FileSystem dock now shows `assets` and `shell`.
3. Click `assets/audio/music_village.wav`. In the **Import** dock (the tab
   next to **Scene**), set **Loop Mode** to **Forward** and click
   **Reimport**.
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
   Drag `assets/audio/music_village.wav` from the FileSystem dock onto
   **Stream** in the Inspector. Press **Ctrl+S**.

**Code:** none in this step. Read `shell/saves.gd` once: it is game 01's
save code with the game taken out, and step 7 builds on it.

**Why it works:** an autoload is a script or scene that Godot starts before
any other scene and keeps running between scenes, so every scene can reach
it by its name, such as `Settings` or `Saves`. The shell's menus use the
five of them, so they work as soon as the autoloads are registered;
`FocusCursor` is game 07's pointing hand, which follows the focus from
button to button. The `.tres` files in `assets/art` come in two kinds.
Each `tex_*.tres` is a ready-made material for one texture, set up as
step 4 shows you by making one yourself; `tex_plaster` has no material,
because that one is yours to make. Each `char_folk_*.tres` is a
SpriteFrames for one paper-doll picture, such as a body, a tunic or a
helmet, holding every animation in all four facings: step 5 stacks them.

**Screenshot:** ![Project Settings on the Globals tab, Autoload section: Settings, Prompts, Toast, Saves and FocusCursor are listed in that order with their paths under res://shell and Enable ticked; the five rows are boxed](../../docs/img/08/step-02.png)

**Checkpoint:**

1. Open `shell/title.tscn` and press **F6** (Run Current Scene). The title
   screen shows the NPC AI logo and the village music plays. A white hand
   points at **New Game**. Press **Down** and **Up**: the hand moves
   between the buttons with a tick.
2. Choose **Options**, then **Controls**. The list is empty: you make this
   game's actions in the next step. Press **Escape** twice, then choose
   **Quit**.

![The title screen on a dark blue background: the NPC AI logo in gold over New Game (in focus, with a white hand pointing at it), Continue (greyed out), Options and Quit](../../docs/img/08/step-02-game.png)

**If it goes wrong:**

- *Running the title screen stops on an error such as `Identifier "Saves"
  not declared`.* An autoload is missing or misnamed. Check the five names
  in **Globals > Autoload** against the table: they must match exactly.
- *The music plays once and stops.* Loop Mode isn't set: do item 3 again and
  click **Reimport**.

**Solution:** [solutions/step-02/](solutions/step-02/)

### Step 3: Actions in the Input Map

**Goal:** make the nine actions this game uses, each with a keyboard and a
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
   | `run` | Shift | the right face button (Joypad Button 1) |
   | `interact` | Space | the bottom face button (Joypad Button 0) |
   | `camera_left` | Q | the left shoulder (Joypad Button 9) |
   | `camera_right` | E | the right shoulder (Joypad Button 10) |
   | `pause` | Escape | Start (Joypad Button 6) |
   | `text_delete` | Backspace | the left shoulder (Joypad Button 9) |
   | `text_space` | Space | the right shoulder (Joypad Button 10) |
   | `text_done` | Enter, Kp Enter | Start (Joypad Button 6) |

   Godot names controller buttons by where they are, not by the letter or
   shape printed on them: button 0 is the bottom face button on every
   controller, whether it reads A, a cross or B. The last three are the
   on-screen keyboard's, as in game 07's step 27: they only work while the
   keyboard is open, so they may share buttons with the game's actions.
2. Set **Deadzone** to `0.25` on the four move actions, so that a stick
   resting a little off centre doesn't walk the messenger. Leave the others
   at `0.2`. Close Project Settings.
3. Open `shell/settings.gd`. Near the top, `REMAPPABLE` is an empty list:
   `{}`. Replace that line with the nine actions below, each with the name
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
	&"run": "Run",
	&"interact": "Interact",
	&"camera_left": "Turn camera left",
	&"camera_right": "Turn camera right",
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
	&"run": "Run",
	&"interact": "Interact",
	&"camera_left": "Turn camera left",
	&"camera_right": "Turn camera right",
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

**Why it works:** an action is a name the game asks about, such as "is
`run` held?", instead of asking about a key. The Controls screen goes
through `REMAPPABLE` and makes a row for each action in it, with a button
for its keys and one for its controller buttons. Rebinding changes the
action's inputs, so every script that asks about `run` follows the new
key without a change.

**Screenshot:** ![The Input Map tab listing move_left, move_right, move_up, move_down, run, interact, camera_left, camera_right, pause, text_delete, text_space and text_done, each boxed, with their keys and controller inputs under them](../../docs/img/08/step-03.png)

**Checkpoint:** run `shell/title.tscn` with **F6**. Choose **Options >
Controls**: the list shows the nine actions with their keys and controller
buttons. Scroll down to see Turn camera right and Pause. Press **Escape**
twice and **Quit**.

![The Controls screen: Move left (A, Left; D-pad left), Move right, Move up, Move down, Run (Shift; B), Interact (Space; A) and Turn camera left (Q; LB), with the focus hand on Move left's keyboard button](../../docs/img/08/step-03-game.png)

**If it goes wrong:** *An action is missing from the Controls screen.* Its
name in `REMAPPABLE` doesn't match the Input Map's exactly: check the
spelling, and that each line ends with a comma.

**Solution:** [solutions/step-03/](solutions/step-03/)

### Step 4: The village green

**Goal:** build the start of the village in 3D: a sky, the sun, grass, a
dirt road and two houses made from one house scene, with a plaster
material you make yourself.

**Nodes and settings:**

1. **The house.** Choose **Scene > New Scene**, click **Other Node**, pick
   **StaticBody3D** and rename it `House`. Give it these children:

   | Node | Type | Position | Rotation | Mesh or shape | Material Override |
   | --- | --- | --- | --- | --- | --- |
   | `Walls` | MeshInstance3D | (0, 1.5, 0) | | BoxMesh (6, 3, 5) | made in item 2 |
   | `Roof` | MeshInstance3D | (0, 3.9, 0) | (0, 90, 0) | PrismMesh (5.6, 1.8, 6.6) | `tex_thatch.tres` |
   | `Door` | MeshInstance3D | (0, 1, 2.51) | | QuadMesh, Size (1, 2) | `tex_door.tres` |
   | `WindowLeft` | MeshInstance3D | (−1.8, 1.6, 2.51) | | QuadMesh, Size (1, 1) | `tex_window.tres` |
   | `WindowRight` | MeshInstance3D | (1.8, 1.6, 2.51) | | the same QuadMesh | `tex_window.tres` |
   | `Shape` | CollisionShape3D | (0, 1.5, 0) | | BoxShape3D (6, 3, 5) | |

   A PrismMesh is a triangle pushed out along Z; turned 90° it makes a
   roof with its ridge along the house. The door and windows sit 1 cm in
   front of the front wall (z 2.5), so they don't flicker into it. Make
   `WindowRight` by selecting `WindowLeft`, pressing **Ctrl+D** and
   changing the copy's name and position. Save the scene as
   `res://scenes/house.tscn`.
2. **The plaster, by hand.** Select `Walls`. Click **Geometry > Material
   Override** and choose **New StandardMaterial3D**, then click the new
   material to open it and set:
   - **Albedo > Texture:** drag `assets/art/tex_plaster.png` onto it
   - **Roughness > Roughness:** 0.95
   - **UV1 > Triplanar:** on
   - **UV1 > Offset:** (0.5, 0.5, 0.5)
   - **Sampling > Filter:** Nearest

   Save the scene.
3. **The map.** Choose **Scene > New Scene**, click **3D Scene** and rename
   the root `Map`. Save it as `res://scenes/map.tscn`. Give it these
   children:
   - **WorldEnvironment** named `Environment`. Click **Environment > New
     Environment**, then click it to open it and set **Background > Mode**
     to Sky; **Sky** to New Sky, and that Sky's **Sky Material** to New
     ProceduralSkyMaterial, with **Ground > Bottom Color** `4d6b40` and
     **Ground > Horizon Color** `8ca680`; **Ambient Light > Source** Sky,
     **Energy** `0.5`.
   - **DirectionalLight3D** named `Sun`: **Rotation** (−50, −30, 0), **Light
     > Energy** `0.8`, **Shadow > Enabled** on.
   - **StaticBody3D** named `Ground` at Position (0, −0.5, 0), with a
     **MeshInstance3D** child named `Mesh` (BoxMesh, Size (64, 1, 48),
     Material Override `tex_grass.tres`) and a **CollisionShape3D** child
     named `Shape` (BoxShape3D, Size (64, 1, 48)). The grass's top is at
     y = 0.
   - **MeshInstance3D** named `Road` at Position (0, 0.02, 0): BoxMesh,
     Size (3, 0.04, 48), Material Override `tex_road.tres`. Nothing
     collides with it, so it needs no body.
   - **Node3D** named `Houses`.
4. **Two houses, on the grid.** Turn on snapping: click the magnet button
   in the 3D view's toolbar (**Use Snap**, or press **Y**). Open
   **Transform > Configure Snap...** and check that **Translate Snap** is 1
   and **Rotate Snap** is 15. Drag `scenes/house.tscn` from the FileSystem
   dock onto `Houses` twice. Rename the instances and place them with the
   move and rotate handles; with snapping on they land on whole metres and
   turn in 15° steps. Check the values in the Inspector:

   | House | Position | Rotation |
   | --- | --- | --- |
   | `HouseWest` | (−6, 0, 8) | (0, 90, 0) |
   | `HouseEast` | (6, 0, 8) | (0, −90, 0) |

   Turned like this, each house's door faces the road. Save.
5. **The village shows the map.** Open `village.tscn`. Drag
   `scenes/map.tscn` onto `Village`. Add a child **Camera3D** named
   `Camera` at **Position** (0, 15, 33.981), **Rotation** (−30, 0, 0),
   **FOV** 20. Save.

**Code:** none in this step.

**Why it works:** a StaticBody3D never moves, but other bodies collide with
it, so it suits ground and houses. Its mesh is only what you see; the
CollisionShape3D is what bodies hit, so each mesh that should stop the
messenger has a shape the same size. Triplanar mapping projects the
texture onto the mesh from its three sides at one copy per metre, so walls
of any size show square, unstretched plaster at 32 pixels a metre. The 0.5
offset puts whole copies at the corners of the 5 m sides and of the 3 m
height; the 6 m front and back start and end with half a copy (an X
offset of 0 would line those up too). The map is its own scene so
that the title screen can show the same village behind its buttons in
step 6.

**Screenshot:** ![The 3D editor with house.tscn open: the house with its thatched roof, door and two windows; Walls is boxed in the Scene dock, and the Inspector shows its StandardMaterial3D with Albedo > Texture set to tex_plaster.png, boxed](../../docs/img/08/step-04.png)

The same material further down, at the UV1 and Sampling groups:

![The plaster material in the Inspector scrolled down: under UV1, Offset 0.5, 0.5, 0.5 and Triplanar on are boxed; under Sampling, Filter Nearest is boxed](../../docs/img/08/step-04-uv.png)

**Checkpoint:** press **F5**. The camera looks down the road from the south:
the two houses stand on the grass either side of it, their roofs catching
the sun, and the west house's shadow falls north-east toward the road (the
east house's falls off the right of the screen). Close the window.

![The game window: a dirt road running up the middle of the grass between two plaster houses with thatched roofs, one shadow falling beside the west house](../../docs/img/08/step-04-game.png)

**If it goes wrong:**

- *The walls are blurry or stretched.* Check the plaster material:
  **Filter** must be Nearest and **Triplanar** on.
- *The houses' doors face away from the road.* Swap the two rotations: the
  door is on the house's +Z side, and turning by 90° about Y points +Z
  toward +X.

**Solution:** [solutions/step-04/](solutions/step-04/)

### Step 5: The messenger

**Goal:** make the messenger, a paper doll of four stacked sprites standing
in 3D, who walks and runs the way the camera sees it; and a high camera
that follows them, turns a quarter turn at a time, and fades a house that
hides them.

**Nodes and settings:**

1. **Layer names.** Open **Project > Project Settings > Layer Names > 3D
   Physics** and name layer 1 `world` and layer 2 `messenger`.
2. **The messenger.** New scene: **Other Node**, **CharacterBody3D**, rename
   it `Messenger`. In **Collision**, set **Layer** to 2 only and **Mask** to
   1 only: the messenger is on the messenger layer and bumps into the
   world. Add:
   - **CollisionShape3D** named `Shape` at (0, 0.7, 0): New CapsuleShape3D,
     **Radius** 0.3, **Height** 1.4.
   - **Sprite3D** named `Shadow` at (0, 0.06, 0), **Rotation** (−90, 0, 0),
     so it lies flat on the ground: **Texture** `village_shadows.png`,
     **Region > Enabled** on with **Rect** (0, 0, 32, 16), **Pixel Size**
     0.05, **Texture Filter** Nearest, **Geometry > Cast Shadow** Off, and
     **Sorting > Offset** −1, so it is drawn before the doll.
   - **Node3D** named `Doll` with **Scale** (1, 1.155, 1). The Inspector
     shows 1.15, rounded, but keeps the 1.155 you type.
3. **The doll's four layers.** Give `Doll` an **AnimatedSprite3D** child
   named `Body` and set:
   - **Sprite Frames:** drag `assets/art/char_folk_0bas_body_v02.tres` onto it
   - **Animation:** idle_down
   - **Offset:** (0, 12)
   - **Pixel Size:** 0.05
   - **Flags > Billboard:** Y-Billboard
   - **Flags > Shaded:** on
   - **Flags > Texture Filter:** Nearest
   - **Geometry > Cast Shadow:** Off

   Copy it three times with **Ctrl+D** and change each copy's name, Sprite
   Frames and **Sorting > Offset**:

   | Layer | Sprite Frames | Sorting Offset |
   | --- | --- | --- |
   | `Body` | `char_folk_0bas_body_v02.tres` | 0 |
   | `Outfit` | `char_folk_1out_tunc_v01.tres` | 0.01 |
   | `Satchel` | `char_folk_2clo_stch_v01.tres` | 0.02 |
   | `Hair` | `char_folk_4har_crop_v01.tres` | 0.03 |

   Save the scene as `res://scenes/messenger.tscn`.
4. **Scripts.** Attach a script to `Messenger` at
   `res://scripts/messenger.gd`, and one to `Doll` at
   `res://scripts/doll.gd`. Make a third on its own: right-click `scripts`
   in the FileSystem dock, choose **Create New > Script...**, set
   **Inherits** to `Node3D` and **Path** to `res://scripts/camera_rig.gd`.
5. **Into the village.** Open `village.tscn` and delete `Camera`. Drag
   `scenes/messenger.tscn` onto `Village` and set its **Position** to
   (0, 0, 12). Add a **Node3D** named `CameraRig` at (0, 0, 12), drag
   `scripts/camera_rig.gd` onto it, and in the Inspector click **Target**,
   pick `Messenger` and click **OK**. Give `CameraRig` a child **Camera3D**
   named `Camera` at **Position** (0, 15, 25.981), **Rotation**
   (−30, 0, 0), **FOV** 20: 30 m from the rig, looking down at 30°. Save.

**Code:** replace `scripts/doll.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Doll
extends Node3D
## A paper doll in the 3D village. Its children are AnimatedSprite3D layers,
## one per picture (body, outfit, hair...), each a billboard that turns to
## face the camera. The doll plays one animation on every layer at once, and
## picks the facing row (down, up, right or left) from where it is heading
## and where the camera looks: a guard walking north shows its back while the
## camera looks north, and its side once the camera has turned.

## What the doll is doing: "idle", "walk", "run", "look" or "work", as the
## animations are named before the facing.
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

Replace `scripts/messenger.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends CharacterBody3D
## The messenger, the player's character. They walk the way the stick or keys
## point, as the camera sees it: up walks away from the camera, whichever way
## it looks. Holding run makes them run.

## Walking and running speed, in metres a second.
@export var walk_speed := 2.5
@export var run_speed := 5.0

@onready var _doll: Doll = $Doll


func _physics_process(delta: float) -> void:
	var input := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	var direction := _from_camera(input)
	var running := Input.is_action_pressed(&"run")
	var speed := run_speed if running else walk_speed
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
		_doll.action = "run" if running else "walk"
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

And replace `scripts/camera_rig.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## A high camera that follows a target, such as the messenger. The rig sits
## at the target's feet and the Camera3D child hangs above and behind it, so
## turning the rig swings the camera round the target. camera_left and
## camera_right turn it a quarter turn at a time. A house that stands between
## the camera and the target fades until the target is in view again.

## The node to follow.
@export var target: Node3D
## How quickly the rig catches up: higher is snappier.
@export var catch_up := 6.0
## How long a quarter turn takes, in seconds.
@export var turn_time := 0.35
## How see-through a house in the way gets: 0 keeps it solid, 1 hides it.
@export_range(0.0, 1.0) var see_through := 0.7
## How long a house takes to fade out or back in, in seconds.
@export var fade_time := 0.2
## How high above the target's feet the camera must see: the top of its head.
## Anything lower, such as a hedge, never hides the target, so never fades.
@export var aim_height := 1.4

# The turn the rig is heading for, in degrees about Y.
var _yaw := 0.0
var _turn: Tween
# The bodies faded now, each with its fade.
var _faded: Dictionary[CollisionObject3D, Fade] = {}

@onready var _camera: Camera3D = $Camera


func _ready() -> void:
	_yaw = rotation_degrees.y
	if target != null:
		global_position = target.global_position


func _physics_process(delta: float) -> void:
	if not is_instance_valid(target):
		return
	global_position = global_position.lerp(target.global_position, minf(1.0, catch_up * delta))
	var in_the_way := _bodies_between(_camera.global_position,
			target.global_position + Vector3.UP * aim_height)
	for body in in_the_way:
		if not _faded.has(body):
			_faded[body] = Fade.new(body)
	# Each fade moves toward 1 while its body is in the way, back toward 0
	# once it is not, and ends at 0.
	for body: CollisionObject3D in _faded.keys():
		var fade := _faded[body]
		fade.amount = move_toward(fade.amount, 1.0 if body in in_the_way else 0.0,
				delta / fade_time)
		if fade.amount == 0.0:
			fade.restore()
			_faded.erase(body)
		else:
			fade.set_alpha(1.0 - fade.amount * see_through)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"camera_left"):
		turn(-1)
	elif event.is_action_pressed(&"camera_right"):
		turn(1)


## Turns the camera by this many quarter turns: negative to the left, so the
## camera moves to its left round the target. A second press while turning
## adds to the turn.
func turn(quarters: int) -> void:
	_yaw += 90.0 * quarters
	if _turn != null:
		_turn.kill()
	_turn = create_tween()
	_turn.tween_property(self, "rotation_degrees:y", _yaw, turn_time) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


# The bodies on layer 1 (world) that the line from one point to the other
# passes through, nearest first. Each ray stops at the first body it hits, so
# the next one leaves the bodies already found out.
func _bodies_between(from: Vector3, to: Vector3) -> Array[CollisionObject3D]:
	var found: Array[CollisionObject3D] = []
	var skip: Array[RID] = []
	var query := PhysicsRayQueryParameters3D.create(from, to, 1)
	var space := get_world_3d().direct_space_state
	for i in 4:
		query.exclude = skip
		var hit := space.intersect_ray(query)
		if hit.is_empty():
			break
		found.append(hit["collider"] as CollisionObject3D)
		skip.append(hit["rid"] as RID)
	return found


# A body fading out or back in. Every house shares its materials with the
# other houses, so the fade gives each of the body's meshes its own
# see-through copy and puts the shared material back at the end.
class Fade:
	## How far the fade has gone: 0 is solid, 1 as see-through as it gets.
	var amount := 0.0
	var _meshes: Array[MeshInstance3D] = []
	var _solid: Array[BaseMaterial3D] = []
	var _clear: Array[BaseMaterial3D] = []

	func _init(body: Node) -> void:
		for node in body.find_children("*", "MeshInstance3D", true, false):
			var mesh := node as MeshInstance3D
			var solid := mesh.material_override as BaseMaterial3D
			if solid == null:
				continue
			var clear := solid.duplicate() as BaseMaterial3D
			clear.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
			mesh.material_override = clear
			_meshes.append(mesh)
			_solid.append(solid)
			_clear.append(clear)

	## Shows every mesh with this share of its own alpha: 1 is solid.
	func set_alpha(alpha: float) -> void:
		for i in _clear.size():
			_clear[i].albedo_color.a = _solid[i].albedo_color.a * alpha

	## Puts every mesh's own material back.
	func restore() -> void:
		for i in _meshes.size():
			_meshes[i].material_override = _solid[i]
```

**Why it works:** each AnimatedSprite3D draws a SpriteFrames picture flat in
3D, at Pixel Size metres per pixel, so the 29-pixel figure stands 1.45 m
tall. A Y-Billboard turns the picture about Y to face the camera, but keeps
it upright. Seen from 30° above, an upright picture looks only cos 30°, or
0.87, as tall as it is: scaling the doll 1.155 times on Y puts that back.
The layers stand in the same place, so **Sorting Offset** decides which
is drawn over which. The doll picks its facing row from where the messenger
heads and where the camera looks, every frame, so turning the camera turns
the picture too. The messenger reads the stick the same way: "up" is the
camera's forward, flattened onto the ground.

The camera stands far back with a narrow lens, **FOV** 20: from 30 m away,
near and far things differ little in size, so the village looks almost
flat, like a 2D game's, while the 30° tilt still shows the fronts of the
houses and the dolls. Low as it is, the camera can lose the messenger
behind a house, so the rig keeps them in view. Each physics frame,
`_bodies_between()` casts a ray from the camera to the top of the
messenger's head, on physics layer 1 (world) only. A ray stops at the
first body it hits, so it casts again with that body left out, up to four
times. Aiming at the head leaves low things, such as hedges, solid: they
never hide it. The houses share their plaster and thatch materials, so
making the material see-through would fade every house. Instead a `Fade`
gives each mesh of the house in the way its own copy of the material, with
**Transparency** set to Alpha, Depth Pre-Pass, and lowers the copy's alpha
a little each frame. Once the house is out of the way, the alpha climbs
back and the fade puts the shared material back. A plain Alpha copy would
fade too, but the house would stop casting its shadow. A mesh's own
**Geometry > Transparency**, which fades a whole mesh at once, draws
nothing in Compatibility.

**Screenshot:** ![The 3D editor with messenger.tscn open: Doll > Body is boxed in the Scene dock, and the Inspector shows its Sprite Frames, Offset (0, 12), Pixel Size 0.05 and Billboard Y-Billboard, each boxed](../../docs/img/08/step-05.png)

The Doll's stretch, with the Doll selected:

![The Inspector for Doll: Transform > Scale reads 1.0, 1.15, 1.0 and is boxed](../../docs/img/08/step-05-doll.png)

**Checkpoint:** press **F5**.

1. The messenger stands on the road between the houses, with a soft shadow
   at their feet. Hold **W** (or the left stick up): they walk away from
   the camera, showing their back, and the camera follows. Hold **Shift**
   too (or the right face button): they run.
2. Walk into a house: the messenger stops at its wall.
3. Press **E** (or the right shoulder): the camera swings a quarter turn
   round the messenger. Now **W** walks the way the camera looks, and the
   doll shows the side or back that the camera sees. Press **Q** to turn
   back.
4. Walk round a house and stand just north of it, behind it as the camera
   sees it: its walls and roof fade, and the messenger shows through them.
   Walk out again: the house turns solid.

![The game window: the messenger in a blue tunic and brown satchel walking down the road between the two houses, a small oval shadow under their feet](../../docs/img/08/step-05-game.png)

![The game window: the west house faded to a see-through ghost of its walls and thatched roof, with the messenger standing behind it, seen through the roof](../../docs/img/08/step-05-game-fade.png)

**If it goes wrong:**

- *The messenger looks short and wide.* The Doll's **Scale** isn't
  (1, 1.155, 1).
- *The hair or the satchel disappears behind the body.* Each layer's
  **Sorting > Offset** must be higher than the one below it.
- *The messenger sinks into the ground.* `Shape` must be at (0, 0.7, 0):
  the capsule's bottom then touches y = 0.
- *The game stops with an error in `camera_rig.gd` about `Camera`.* The rig
  finds its camera with `$Camera`: the Camera3D under `CameraRig` must be
  named `Camera`.

**Solution:** [solutions/step-05/](solutions/step-05/)

### Step 6: Title, pause and the village

**Goal:** start the game from the shell's title screen, with the village
turning slowly behind it, give the village its music, and pause it with
the shell's pause menu.

**Nodes and settings:**

1. **The backdrop.** New scene: **3D Scene**, rename it `Backdrop`. Drag in
   `scenes/map.tscn`. Add a child **Node3D** named `Pivot` at (0, 0, 8), and
   give `Pivot` a child **Camera3D** named `Camera` at Position (0, 12, 20),
   Rotation (−32, 0, 0), FOV 40. Save as `res://scenes/backdrop.tscn` and
   attach a script to `Backdrop` at `res://scripts/backdrop.gd`.
2. **Behind the title.** Open `shell/title.tscn`. Delete `Background`: it is
   an opaque colour that would hide the village. Drag
   `scenes/backdrop.tscn` onto `Title`, then drag the new `Backdrop` up to
   be `Title`'s first child. Select `Title` and set **Game Scene** in the
   Inspector to `res://scenes/village.tscn`. Save.
3. **The main scene.** Open **Project > Project Settings**. Set
   **Application > Run > Main Scene** (`main_scene`) to
   `res://shell/title.tscn`.
4. **Music and pause in the village.** Open `village.tscn`. Add an
   **AudioStreamPlayer** named `Music`: **Stream** `music_village.wav`,
   **Autoplay** on, **Bus** `Music`. Drag `shell/pause_menu.tscn` onto
   `Village`; it is named `PauseMenu`. Save.

**Code:** replace `scripts/backdrop.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The village behind the title screen, seen from a camera that circles it
## slowly.

## How fast the camera circles the village, in degrees per second.
@export var turn_speed := 4.0

@onready var _pivot: Node3D = $Pivot


func _process(delta: float) -> void:
	_pivot.rotation_degrees.y += turn_speed * delta
```

**Why it works:** a 3D node under a Control still draws in 3D, and Godot
draws all of 3D first and the menus on top, so the title's buttons stay in
front of the village. The backdrop turns `Pivot`, and the camera, a child
of `Pivot`, swings round with it. New Game picks a slot, and the shell's
keyboard asks for a name for the save before the title opens Game Scene.
Pausing the tree stops every node whose **Process Mode** is Inherit, the
default, and the physics with them. The pause menu's Process Mode is
Always, so it alone keeps working.

**Screenshot:** ![The 2D editor with title.tscn open: Backdrop is boxed as Title's first child in the Scene dock, and the Inspector shows Title's Game Scene, boxed](../../docs/img/08/step-06.png)

**Checkpoint:** press **F5**.

1. The title screen shows over the village, which turns slowly. Choose
   **New Game**, then **Slot 1**: the keyboard asks you to name the save.
   Type a name with the arrows and the confirm button, or on your own
   keyboard, and choose **Done**. The screen fades and the village opens
   with the music.
2. Press **Escape** (or **Start**) while the messenger walks: the pause menu
   opens and they stop mid-step. Choose **Resume**: they walk on.
3. Pause again and choose **Return to Title**.

![The game's title screen: the NPC AI logo and the New Game, Continue, Options and Quit buttons over the village, seen from above the road with the two houses either side](../../docs/img/08/step-06-game.png)

![The pause menu over the dimmed village: Paused, with Resume (in focus), Options, Save and Return to Title, and Enter Select and Escape Back prompts](../../docs/img/08/step-06-game-pause.png)

**If it goes wrong:** *New Game shows "No game scene yet".* Title's **Game
Scene** is empty: do item 2's last part again, and save `title.tscn`.

**Solution:** [solutions/step-06/](solutions/step-06/)

### Step 7: Save data for this game

**Goal:** decide what a save holds for this game, the hour, the catches,
the letters delivered and the safe spot, and start the messenger at the
safe spot the save names.

**Nodes and settings:**

1. **Safe spots.** Open `map.tscn`. Add a **Node3D** named `Spots` with two
   **Marker3D** children: `Inn` at (0, 0, 18), on the road south of the
   houses, and `Green` at (0, 0, 2), north of them. Select `Inn`, click
   the **Groups** tab beside the Inspector, click **+**, type `safe_spots`
   and click **OK**. Then select `Green` and tick `safe_spots` in the same
   list. Save.
2. **The Game autoload.** Make a script on its own at
   `res://scripts/game.gd` that inherits `Node`. In **Project > Project
   Settings > Globals > Autoload**, click **Select Script/Scene**, pick it
   and click **Open**, as in step 2: it joins the list as `Game`, below
   `FocusCursor`.

**Code:** replace `scripts/game.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the time of day, how
## many times a guard has caught the messenger, the letters delivered, and
## the safe spot where Continue puts the messenger. An autoload, reached as
## Game.

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The hour a run starts at: eight in the morning.
const START_HOUR := 8.0


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: eight in the morning, never caught, every letter still in the
	# satchel, at the inn.
	Saves.defaults = {"hour": START_HOUR, "caught": 0, "letters": [], "spot": "Inn"}


## The time of day in hours: 19.5 is half past seven in the evening.
func hour() -> float:
	return float(Saves.state.get("hour", START_HOUR))


func set_hour(value: float) -> void:
	Saves.state["hour"] = value


## How many times a guard has caught the messenger.
func caught() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("caught", 0))


func add_catch() -> void:
	Saves.state["caught"] = caught() + 1


## The people who have had their letter, by name: "baker".
func letters() -> Array[String]:
	var out: Array[String] = []
	for recipient: Variant in Saves.state.get("letters", []):
		out.append(str(recipient))
	return out


## Records that a person has had their letter.
func deliver(recipient: String) -> void:
	var delivered := letters()
	if recipient not in delivered:
		delivered.append(recipient)
	Saves.state["letters"] = delivered


## The safe spot Continue puts the messenger at, by its marker's name: Inn.
func spot() -> StringName:
	return StringName(str(Saves.state.get("spot", "Inn")))


func set_spot(spot_name: StringName) -> void:
	Saves.state["spot"] = String(spot_name)


## The time as a clock shows it: 19.5 is "19:30".
func clock_text(hours: float) -> String:
	var whole := floori(hours)
	var minutes := floori((hours - whole) * 60.0 + 0.001)
	return "%02d:%02d" % [whole % 24, minutes]
```

And replace `scripts/village.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The village: the scene the game plays in. It holds the map, the messenger,
## the camera and the menus. The messenger starts at the run's safe spot, and
## a save records the safe spot nearest to them.

@onready var _messenger: CharacterBody3D = $Messenger
@onready var _rig: Node3D = $CameraRig


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	var spot := _find_spot(Game.spot())
	if spot != null:
		_messenger.global_position = spot.global_position
		_rig.global_position = spot.global_position
	print("NPC AI ready: slot %d, %s, caught %d, %d letters delivered, at the %s" % [
			Saves.slot, Game.clock_text(Game.hour()), Game.caught(), Game.letters().size(),
			Game.spot()])


# The safe spot with this name: a Marker3D in the safe_spots group.
func _find_spot(spot_name: StringName) -> Node3D:
	for spot: Node3D in get_tree().get_nodes_in_group(&"safe_spots"):
		if spot.name == spot_name:
			return spot
	return null


# Just before a save: the safe spot nearest the messenger is where Continue
# will put them.
func _on_saving() -> void:
	var nearest: Node3D = null
	var best := INF
	for spot: Node3D in get_tree().get_nodes_in_group(&"safe_spots"):
		var distance := spot.global_position.distance_to(_messenger.global_position)
		if distance < best:
			best = distance
			nearest = spot
	if nearest != null:
		Game.set_spot(nearest.name)
```

**Why it works:** the shell's `Saves` writes whatever is in `Saves.state`,
and `Game` decides what that holds and gives the rest of the game named
ways to read and change it: `Game.hour()` instead of
`Saves.state["hour"]`. A new run starts from `Saves.defaults`, and a save
missing a key, from an older version of the game, gets that key's default
when it loads. The village doesn't save the messenger's exact position:
just before a save, `Saves` emits `saving`, and the village writes down the
nearest safe spot. Continue starts there, never in the middle of a chase.

**Screenshot:** ![Project Settings, Globals > Autoload: the shell's five autoloads and Game below them, its row boxed](../../docs/img/08/step-07.png)

The two safe spots in the map, with the safe_spots group:

![The 3D editor with map.tscn open: Spots > Inn and Spots > Green are boxed in the Scene dock, and the Groups tab shows safe_spots ticked](../../docs/img/08/step-07-spots.png)

**Checkpoint:** press **F5**.

1. Choose **New Game**, a slot and **Done**. The messenger starts by the
   inn marker, at the south end of the road. The Output panel shows
   `NPC AI ready: slot 1, 08:00, caught 0, 0 letters delivered, at the Inn`.
2. Walk north past the houses. Pause, choose **Save**: the heading says
   **Saved**. Choose **Return to Title**.
3. Choose **Continue** and the same slot. The messenger starts on the
   Green, north of the houses, and the Output panel says `at the Green`.

![The village opened on Continue: the messenger stands on the road north of the two houses, at the Green](../../docs/img/08/step-07-game.png)

**If it goes wrong:** *Continue still starts at the inn.* The markers aren't
in the `safe_spots` group, so the village finds no spot near the messenger
to record: select `Inn`, then `Green`, and check that the **Groups** tab
shows `safe_spots` ticked for each.

**Solution:** [solutions/step-07/](solutions/step-07/)

## Part 2: one guard

Part 2 makes one guard who patrols, notices the messenger, chases, searches
and gives up. Then it adds the clock and the midnight deadline, a catch, and
the first letter. Navigation comes first: a guard can only walk round the
village once the village knows where walking is possible.

### Step 8: Bake the navigation mesh

**Goal:** build the rest of the village, then bake a navigation mesh over it:
the map of where an agent can walk.

**Nodes and settings:**

1. **Five new scenes.** Each one is a **StaticBody3D** with meshes to see and
   a **CollisionShape3D** named `Shape` that bodies, and the bake, can hit.
   Make each one with **Scene > New Scene** and **Other Node**, and save it in
   `scenes/` under the name given.
   - **`hall.tscn`, the inn and the manor.** In the FileSystem dock,
     right-click `house.tscn`, choose **Duplicate...** and name the copy
     `hall.tscn`. Open it, rename the root `Hall` and change:

     | Node | Position | Change |
     | --- | --- | --- |
     | `Walls` | (0, 1.5, 0) | BoxMesh Size (10, 3, 6); Material Override `tex_timber.tres` in place of the plaster |
     | `Roof` | (0, 4, 0) | PrismMesh Size (6.6, 2, 10.6); Material Override `tex_roof_tiles.tres` |
     | `Door` | (0, 1, 3.01) | |
     | `WindowLeft` | (−3, 1.6, 3.01) | |
     | `WindowRight` | (3, 1.6, 3.01) | |
     | `Shape` | (0, 1.5, 0) | BoxShape3D Size (10, 3, 6) |

     The copy's meshes are its own: changing them leaves `house.tscn` as it
     was.
   - **`wall.tscn`, a piece of stone wall.** Root `Wall`; a MeshInstance3D
     `Mesh` and a CollisionShape3D `Shape`, both at (0, 1, 0): BoxMesh and
     BoxShape3D, Size (5, 2, 0.5); Material Override `tex_stone_wall.tres`.
   - **`hedge.tscn`, a piece of hedge.** Root `Hedge`; `Mesh` and `Shape` at
     (0, 0.75, 0): BoxMesh and BoxShape3D, Size (4, 1.5, 1); Material
     Override `tex_hedge.tres`.
   - **`well.tscn`.** Root `Well`:

     | Node | Type | Position | Mesh or shape | Material Override |
     | --- | --- | --- | --- | --- |
     | `Ring` | MeshInstance3D | (0, 0.45, 0) | CylinderMesh: Top Radius 1, Bottom Radius 1, Height 0.9 | `tex_stone_wall.tres` |
     | `Water` | MeshInstance3D | (0, 0.91, 0) | CylinderMesh: radii 0.8, Height 0.02 | `tex_water.tres` |
     | `PostLeft` | MeshInstance3D | (−0.85, 1.4, 0) | BoxMesh (0.15, 1.9, 0.15) | `tex_planks.tres` |
     | `PostRight` | MeshInstance3D | (0.85, 1.4, 0) | the same BoxMesh | `tex_planks.tres` |
     | `Roof` | MeshInstance3D | (0, 2.75, 0) | PrismMesh (2.4, 0.8, 1.6) | `tex_thatch.tres` |
     | `Shape` | CollisionShape3D | (0, 0.45, 0) | CylinderShape3D: Height 0.9, Radius 1 | |

   - **`stall.tscn`, a market stall.** Root `Stall`:

     | Node | Type | Position | Rotation | Mesh or shape | Material Override |
     | --- | --- | --- | --- | --- | --- |
     | `Counter` | MeshInstance3D | (0, 0.5, 0) | | BoxMesh (2.4, 1, 1) | `tex_planks.tres` |
     | `PostLeft` | MeshInstance3D | (−1.14, 1.1, −0.44) | | BoxMesh (0.12, 2.2, 0.12) | `tex_planks.tres` |
     | `PostRight` | MeshInstance3D | (1.14, 1.1, −0.44) | | the same BoxMesh | `tex_planks.tres` |
     | `Awning` | MeshInstance3D | (0, 2.05, 0.15) | (15, 0, 0) | BoxMesh (2.6, 0.05, 1.5) | `tex_awning.tres` |
     | `Shape` | CollisionShape3D | (0, 0.5, 0) | | BoxShape3D (2.4, 1, 1) | |

     The counter is the only part that blocks: people walk under the
     awning, so it needs no shape.
2. **The village grows.** Open `map.tscn`. First shorten the road so that it
   ends at the manor's door: select `Road` and set its BoxMesh **Size** to
   (3, 0.04, 39) and its **Position** to (0, 0.02, 3.5). Then add these, all
   as children of `Map` unless the table says otherwise. Drag a scene from
   the FileSystem dock onto its parent to make an instance, then type the
   position and rotation into the Inspector: the walls meet at their corners
   only at these exact values, which are not all whole metres.

   | Node | Type or scene | Parent | Position | Rotation | Notes |
   | --- | --- | --- | --- | --- | --- |
   | `Edge` | StaticBody3D | `Map` | (0, 0, 0) | | the hedge round the village |
   | `HedgeNorth`, `HedgeSouth` | MeshInstance3D | `Edge` | (0, 0.75, −23.5), (0, 0.75, 23.5) | | BoxMesh (64, 1.5, 1), `tex_hedge.tres` |
   | `HedgeWest`, `HedgeEast` | MeshInstance3D | `Edge` | (−31.5, 0.75, 0), (31.5, 0.75, 0) | | BoxMesh (1, 1.5, 46), `tex_hedge.tres` |
   | `ShapeNorth`, `ShapeSouth`, `ShapeWest`, `ShapeEast` | CollisionShape3D | `Edge` | as the four hedges | | BoxShape3D, the same sizes |
   | `RoadEast` | MeshInstance3D | `Map` | (13.5, 0.02, 0) | | BoxMesh (11, 0.04, 3), `tex_road.tres`: the road to the bridge |
   | `HouseBaker` | `house.tscn` | `Houses` | (−12, 0, −4) | (0, 90, 0) | |
   | `HouseField` | `house.tscn` | `Houses` | (−15, 0, 8) | (0, 90, 0) | |
   | `Inn` | `hall.tscn` | `Houses` | (−7, 0, 18) | (0, 90, 0) | |
   | `Manor` | `hall.tscn` | `Houses` | (0, 0, −19) | | |
   | `Market` | Node3D | `Map` | (0, 0, 0) | | |
   | `Square` | MeshInstance3D | `Market` | (0, 0.03, −2) | | BoxMesh (16, 0.06, 12), `tex_cobbles.tres` |
   | `Well` | `well.tscn` | `Market` | (0, 0, −2) | | |
   | `StallBaker` | `stall.tscn` | `Market` | (−5, 0, −6) | | |
   | `StallFruit` | `stall.tscn` | `Market` | (5, 0, −6) | | |
   | `StallCloth` | `stall.tscn` | `Market` | (5, 0, 1) | (0, −90, 0) | |
   | `Walls` | Node3D | `Map` | (0, 0, 0) | | the manor grounds |
   | `WallSouth1` to `WallSouth4` | `wall.tscn` | `Walls` | x −9.75, −4.75, 4.75 and 9.75; y 0; z −13 | | the gap in the middle is the gate |
   | `WallWest1`, `WallWest2` | `wall.tscn` | `Walls` | (−12, 0, −15.75), (−12, 0, −20.75) | (0, 90, 0) | |
   | `HedgeEast1`, `HedgeEast2` | `hedge.tscn` | `Walls` | (12, 0, −15.25), (12, 0, −21.25) | (0, 90, 0) | the garden side, with a gap |
   | `Stream` | StaticBody3D | `Map` | (21.5, 0, 0) | | |
   | `WaterNorth`, `WaterSouth` | MeshInstance3D | `Stream` | (0, 0.02, −12.25), (0, 0.02, 12.25) | | BoxMesh (3, 0.04, 21.5), `tex_water.tres` |
   | `ShapeNorth`, `ShapeSouth` | CollisionShape3D | `Stream` | (0, 0.5, −12.25), (0, 0.5, 12.25) | | BoxShape3D (3, 1, 21.5) |
   | `Bridge` | Node3D | `Map` | (21.5, 0, 0) | | over the 3 m gap between the waters |
   | `Deck` | MeshInstance3D | `Bridge` | (0, 0.03, 0) | | BoxMesh (5, 0.06, 3), `tex_planks.tres` |
   | `RailNorth`, `RailSouth` | MeshInstance3D | `Bridge` | (0, 0.4, −1.45), (0, 0.4, 1.45) | | BoxMesh (5, 0.8, 0.15), `tex_planks.tres` |

   To make a second node like one you have, select it, press **Ctrl+D** and
   change the copy's name and position. Save.
3. **The navigation region.** Add a **NavigationRegion3D** to `Map`, last,
   named `Navigation`. In the Inspector, click **Navigation Mesh > New
   NavigationMesh**, click it to open it and set:
   - **Geometry > Parsed Geometry Type:** Static Colliders
   - **Geometry > Source Geometry Mode:** Group With Children (leave
     **Source Group Name** as `navigation_mesh_source_group`)
   - **Regions > Min Size:** 40

   Leave the rest as it is: **Cells > Size** 0.25, **Agents > Height** 1.5,
   **Radius** 0.5 and **Max Climb** 0.25.
4. **What the bake reads.** Select `Map`. In the **Groups** tab beside the
   Inspector, click **+**, type `navigation_mesh_source_group` and click
   **OK**. The group is ticked for `Map`.
5. **Bake.** Select `Navigation` and click **Bake NavigationMesh** in the 3D
   view's toolbar. The walkable ground turns pale blue with cyan edges,
   with a gap round every building, wall, hedge, stall and the well, and
   none on the water. Save.

**Code:** none in this step.

**Why it works:** baking cuts the level into cells 0.25 m wide and tall,
keeps the cells an agent 1.5 m tall can stand in and reach (no steeper
than 45°, no step higher than 0.25 m), and then pulls the edges in by the
agent's radius, 0.5 m. A guard's centre can then follow any line inside the
mesh without its body touching a wall. **Static Colliders** makes the bake
read the collision shapes, the same ones that stop the messenger, not the
meshes you see. With **Group With Children** it reads every one under the
nodes in the group, here the whole map, so the region doesn't need to be
their parent. The bake sees only the
outside of each box, so the top of a roof is ground to it, and so is the
floor inside a house. Those patches join nothing else, and **Min Size**
drops any lone patch smaller than 40 × 40 cells. The stream's shapes are
a metre tall, too high to step onto, so the water's top is a lone patch
too, and the mesh crosses the stream only at the bridge.

**Screenshot:** ![The 3D editor with map.tscn open, seen from above the south-east corner: the whole village, its ground pale blue with cyan polygon edges and clear gaps round the houses, walls and stream; Navigation is boxed in the Scene dock and Bake NavigationMesh is boxed in the toolbar](../../docs/img/08/step-08.png)

The NavigationMesh's settings:

![The Inspector showing the NavigationMesh: Parsed Geometry Type Static Colliders, Source Geometry Mode Group With Children and Regions > Min Size 40 are boxed](../../docs/img/08/step-08-mesh.png)

`Map` in the group the bake reads:

![The Groups tab for Map: navigation_mesh_source_group is ticked and boxed](../../docs/img/08/step-08-group.png)

The hall, the house scene made bigger:

![hall.tscn in the 3D editor: a timber-framed hall with a tiled roof; Walls is boxed in the Scene dock and its BoxMesh's Size (10, 3, 6) is boxed in the Inspector](../../docs/img/08/step-08-hall.png)

**Checkpoint:**

1. In `map.tscn`, select `HouseField` and change its **Position** to
   (−15, 0, 2). Select `Navigation` and bake again: the gap in the blue
   moves with the house. Put it back at (−15, 0, 8), bake once more and
   save.
2. Open the **Debug** menu and tick **Visible Navigation**. Press **F5**
   and start a **New Game**. The ground is drawn with the mesh's cyan
   triangles, with half a metre of plain ground round the stalls, the well
   and the houses. Walk east along the road to the bridge: the triangles
   cross the stream only there.

![The game with Visible Navigation on: the messenger on the market square, the ground covered in cyan triangles that stop short of the stalls, the well and the houses](../../docs/img/08/step-08-game.png)

**If it goes wrong:**

- *Bake NavigationMesh makes no blue at all.* The bake found nothing to
  read: `Map` isn't in the `navigation_mesh_source_group` group. Select
  `Map`, tick the group in the **Groups** tab and bake again.
- *There is blue on the roofs and on the water.* Set **Regions > Min Size**
  to 40 and bake again. If the water still has blue on it, check that the
  `Stream`'s shapes are (3, 1, 21.5): a lower shape joins its top to the
  bank.

**Solution:** [solutions/step-08/](solutions/step-08/)

### Step 9: A guard walks to a point

**Goal:** make a guard, a paper doll like the messenger, with a
NavigationAgent3D that finds the way to a point and steers them along it.

**Nodes and settings:**

1. **A layer for people.** In **Project > Project Settings > Layer Names >
   3D Physics**, name layer 3 `people`. Guards, and the villagers later, go
   on it.
2. **The guard, from the messenger.** In the FileSystem dock, right-click
   `scenes/messenger.tscn`, choose **Duplicate...** and name the copy
   `guard.tscn`. Open it and rename the root `Guard`. Right-click `Guard`
   and choose **Detach Script**, then **Attach Script** with **Path**
   `res://scripts/guard.gd`. In **Collision**, set **Layer** to 3 only and
   leave **Mask** on 1.
3. **The guard's look.** Rename `Doll/Satchel` to `Hat` and `Doll/Hair` to
   `Spear`, then set each layer's **Sprite Frames**:

   | Layer | Sprite Frames | Sorting > Offset |
   | --- | --- | --- |
   | `Body` | `char_folk_0bas_body_v01.tres` | 0 |
   | `Outfit` | `char_folk_1out_tabd_v01.tres` | 0.01 |
   | `Hat` | `char_folk_5hat_helm_v01.tres` | 0.02 |
   | `Spear` | `char_folk_6tla_sper_v01.tres` | 0.03 |
   | `Lantern` | `char_folk_7tlb_lant_v01.tres` | 0.04 |

   Make `Lantern` by selecting `Spear` and pressing **Ctrl+D**. Turn its
   **Visible** off: the guard lights it at night, in step 19.
4. **The agent.** Add a **NavigationAgent3D** to `Guard`, named `Agent`, and
   set:
   - **Pathfinding > Path Desired Distance:** 0.5
   - **Pathfinding > Target Desired Distance:** 0.5
   - **Pathfinding > Path Height Offset:** 0.5
   - **Debug > Enabled:** on

   Save.
5. **A guard in the village.** Open `village.tscn`. Drag `guard.tscn` onto
   `Village`, name it `Guard` and put it at (3, 0, 3), on the market
   square. Add a **Marker3D** to `Village` named `GuardTarget` at
   (−2.5, 0, −7.5), behind the baker's stall. The well stands between them.
   Save.

**Code:** replace `scripts/guard.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Guard
extends CharacterBody3D
## A village guard: a paper doll like the messenger, who walks wherever the
## navigation mesh lets them. go_to() sends them to a point; they find the
## way round houses and walls, and stop when they get there.

## Emitted when the guard reaches the point go_to() sent them to.
signal arrived

## Walking speed, in metres a second.
@export var walk_speed := 2.0

@onready var _agent: NavigationAgent3D = $Agent
@onready var _doll: Doll = $Doll


func _ready() -> void:
	_agent.navigation_finished.connect(_on_navigation_finished)


## Sends the guard walking to a point. The agent asks the navigation map for
## a path there.
func go_to(point: Vector3) -> void:
	_agent.target_position = point


func _physics_process(delta: float) -> void:
	var direction := Vector3.ZERO
	if not _agent.is_navigation_finished():
		# The next corner of the path, on the ground: the guard steers along
		# the ground and ignores the path's height.
		var next := _agent.get_next_path_position()
		direction = Vector3(next.x - global_position.x, 0.0, next.z - global_position.z).normalized()
	velocity.x = direction.x * walk_speed
	velocity.z = direction.z * walk_speed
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


func _on_navigation_finished() -> void:
	arrived.emit()
```

Then in `scripts/village.gd`, get the guard and its target, and send the
guard on its way at the end of the messenger's placing. The whole file:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The village: the scene the game plays in. It holds the map, the messenger,
## a guard, the camera and the menus. The messenger starts at the run's safe
## spot, and a save records the safe spot nearest to them.

@onready var _messenger: CharacterBody3D = $Messenger
@onready var _rig: Node3D = $CameraRig
@onready var _guard: Guard = $Guard
@onready var _guard_target: Marker3D = $GuardTarget


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	var spot := _find_spot(Game.spot())
	if spot != null:
		_messenger.global_position = spot.global_position
		_rig.global_position = spot.global_position
	_guard.go_to(_guard_target.global_position)
	print("NPC AI ready: slot %d, %s, caught %d, %d letters delivered, at the %s" % [
			Saves.slot, Game.clock_text(Game.hour()), Game.caught(), Game.letters().size(),
			Game.spot()])


# The safe spot with this name: a Marker3D in the safe_spots group.
func _find_spot(spot_name: StringName) -> Node3D:
	for spot: Node3D in get_tree().get_nodes_in_group(&"safe_spots"):
		if spot.name == spot_name:
			return spot
	return null


# Just before a save: the safe spot nearest the messenger is where Continue
# will put them.
func _on_saving() -> void:
	var nearest: Node3D = null
	var best := INF
	for spot: Node3D in get_tree().get_nodes_in_group(&"safe_spots"):
		var distance := spot.global_position.distance_to(_messenger.global_position)
		if distance < best:
			best = distance
			nearest = spot
	if nearest != null:
		Game.set_spot(nearest.name)
```

**Why it works:** setting `target_position` makes the agent ask the
navigation map for a path from where its parent stands. `get_next_path_position()`
gives the next corner of that path. Once the guard is within **Path Desired
Distance** of a corner, it moves on to the next one, and within **Target
Desired Distance** of the end it emits `navigation_finished`. The agent
doesn't move anything itself. The guard turns the next corner into a
direction on the ground and walks with `move_and_slide()`, just as the
messenger does with the stick. The mesh lies two cells, half a metre, above
the ground it was baked from. **Path Height Offset** brings the path's
corners down to the guard's feet, so the distances the agent measures are
along the ground. The first path comes a few frames after the scene starts,
once the navigation map has taken in the region's mesh. Until then
`get_next_path_position()` gives the guard's own position, so it waits.

**Screenshot:** ![guard.tscn in the 3D editor: the guard doll in its kettle helmet and tabard with a spear; Agent is boxed in the Scene dock, and Path Desired Distance, Target Desired Distance and Path Height Offset, all 0.5, and Debug On are boxed in the Inspector](../../docs/img/08/step-09.png)

The five layers, with the lantern hidden:

![The guard's Doll in the Scene dock with Body, Outfit, Hat, Spear and Lantern boxed; Lantern is selected, its eye closed, and its Sprite Frames is boxed in the Inspector](../../docs/img/08/step-09-layers.png)

**Checkpoint:** press **F5** and start a **New Game**, then walk north up
the road to the market square. The guard starts east of the well, walks
north past it, then on to the back of the baker's stall, and stops there.
The red line is the path the agent asked for,
drawn because **Debug > Enabled** is on. The Output panel still says
`NPC AI ready`.

![The game on the market square: the guard walking north past the east side of the well, a thin red line running from the square's south-east part, through the guard and past the well's north-east side, to the baker's stall](../../docs/img/08/step-09-game.png)

**If it goes wrong:**

- *The guard stands still where they start, with the red path drawn, and
  never sets off.* **Path Height Offset** is 0: the path's corners float
  half a metre over the guard's feet, so they are always more than 0.5 m
  away and never reached. Set it to 0.5.
- *The guard walks straight into the well.* The map has no navigation mesh
  in the village: open `map.tscn`, check that `Navigation` has its blue,
  and save it.

**Solution:** [solutions/step-09/](solutions/step-09/)

### Step 10: A patrol route

**Goal:** give the guard a patrol: a loop of points round the market square,
with a wait and a look round at two corners.

**Nodes and settings:**

1. **The route point script.** In the FileSystem dock, right-click
   `scripts/` and choose **Create New > Script...**: **Inherits** Marker3D,
   **Path** `res://scripts/route_point.gd`. Replace it with the code below.
2. **The guard's Wait timer.** Open `guard.tscn` and add a **Timer** named
   `Wait` to `Guard`, with **One Shot** on. Save.
3. **The market route.** Open `village.tscn`. Delete `GuardTarget`, and add a
   **Node3D** to `Village` named `MarketRoute`. Give it four **Marker3D**
   children, in this order, and drag `scripts/route_point.gd` onto each one
   to give it the script. Then set:

   | Point | Position | Rotation | Wait | Look Round |
   | --- | --- | --- | --- | --- |
   | `SouthEast` | (7, 0, 3.5) | | 0 | off |
   | `NorthEast` | (7, 0, −7.5) | (0, −90, 0) | 2 | on |
   | `NorthWest` | (−7, 0, −7.5) | | 0 | off |
   | `SouthWest` | (−7, 0, 3.5) | (0, 90, 0) | 3 | on |

   A guard waiting at a point faces along the marker's −Z axis, its
   forward, as a camera looks. Unturned, that is north. `NorthEast` turned
   −90° faces east, toward the bridge, and `SouthWest` turned 90° faces
   west, along the gap between the baker's house and the field house.
4. **The guard on the route.** Select `Guard`, move it to (7, 0, 3.5), the
   first point, and in the Inspector set **Route** to `MarketRoute` (click
   **Assign...** and pick it). Save.

**Code:** replace `scripts/route_point.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name RoutePoint
extends Marker3D
## A point on a guard's patrol route: a child of the route's Node3D, in the
## order the guard walks them. Arriving here, the guard waits `wait` seconds
## facing the way the marker points (its −Z axis, forward), and looks round
## while it waits if `look_round` is on.

## How long the guard waits here, in seconds. 0 walks straight on.
@export_range(0.0, 30.0, 0.5, "suffix:s") var wait := 0.0
## Whether the guard looks left and right while it waits.
@export var look_round := false
```

Replace `scripts/guard.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Guard
extends CharacterBody3D
## A village guard: a paper doll like the messenger, who walks wherever the
## navigation mesh lets them. Given a route, they patrol it: they walk from
## point to point round the loop, waiting and looking where a point says so.

## Emitted when the guard reaches the point go_to() sent them to.
signal arrived

## Walking speed, in metres a second.
@export var walk_speed := 2.0
## The patrol route: a Node3D whose children are RoutePoints, in order.
@export var route: Node3D

## The route point the guard is walking to or waiting at.
var _point := 0
var _looking := false

@onready var _agent: NavigationAgent3D = $Agent
@onready var _doll: Doll = $Doll
@onready var _wait: Timer = $Wait


func _ready() -> void:
	_agent.navigation_finished.connect(_on_navigation_finished)
	_wait.timeout.connect(_walk_on)
	if route != null and route.get_child_count() > 0:
		go_to(_route_point(0).global_position)


## Sends the guard walking to a point. The agent asks the navigation map for
## a path there.
func go_to(point: Vector3) -> void:
	_agent.target_position = point


func _physics_process(delta: float) -> void:
	var direction := Vector3.ZERO
	if not _agent.is_navigation_finished():
		# The next corner of the path, on the ground: the guard steers along
		# the ground and ignores the path's height.
		var next := _agent.get_next_path_position()
		direction = Vector3(next.x - global_position.x, 0.0, next.z - global_position.z).normalized()
	velocity.x = direction.x * walk_speed
	velocity.z = direction.z * walk_speed
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * delta
	move_and_slide()
	if not direction.is_zero_approx():
		_doll.action = "walk"
		_doll.heading = direction
	else:
		_doll.action = "look" if _looking else "idle"


func _route_point(index: int) -> RoutePoint:
	return route.get_child(index) as RoutePoint


func _on_navigation_finished() -> void:
	arrived.emit()
	if route == null or route.get_child_count() == 0:
		return
	var point := _route_point(_point)
	if point.wait > 0.0:
		# Face the way the marker points, and wait there.
		_doll.heading = -point.global_basis.z
		_looking = point.look_round
		_wait.start(point.wait)
	else:
		_walk_on()


# On to the next point of the route, back to the first after the last.
func _walk_on() -> void:
	_looking = false
	_point = (_point + 1) % route.get_child_count()
	go_to(_route_point(_point).global_position)
```

In `scripts/village.gd`, take out what step 9 added: the `_guard` and
`_guard_target` lines and the `go_to()` call. The guard now finds its own
way. The whole file:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The village: the scene the game plays in. It holds the map, the messenger,
## a guard and their patrol route, the camera and the menus. The messenger
## starts at the run's safe spot, and a save records the safe spot nearest to
## them.

@onready var _messenger: CharacterBody3D = $Messenger
@onready var _rig: Node3D = $CameraRig


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	var spot := _find_spot(Game.spot())
	if spot != null:
		_messenger.global_position = spot.global_position
		_rig.global_position = spot.global_position
	print("NPC AI ready: slot %d, %s, caught %d, %d letters delivered, at the %s" % [
			Saves.slot, Game.clock_text(Game.hour()), Game.caught(), Game.letters().size(),
			Game.spot()])


# The safe spot with this name: a Marker3D in the safe_spots group.
func _find_spot(spot_name: StringName) -> Node3D:
	for spot: Node3D in get_tree().get_nodes_in_group(&"safe_spots"):
		if spot.name == spot_name:
			return spot
	return null


# Just before a save: the safe spot nearest the messenger is where Continue
# will put them.
func _on_saving() -> void:
	var nearest: Node3D = null
	var best := INF
	for spot: Node3D in get_tree().get_nodes_in_group(&"safe_spots"):
		var distance := spot.global_position.distance_to(_messenger.global_position)
		if distance < best:
			best = distance
			nearest = spot
	if nearest != null:
		Game.set_spot(nearest.name)
```

**Why it works:** `class_name RoutePoint` makes the script a new kind of
node, so `route.get_child(i) as RoutePoint` gives the guard each point's
`wait` and `look_round` along with its position. A route is just a parent
node: its children's order is the patrol's order, and you change the
patrol by moving and reordering markers in the editor, with no code to
change. Each `navigation_finished` moves the guard on: at a point with a
wait, the doll turns to face the marker's −Z (`global_basis.z` is its
back) and the one-shot Timer counts the wait down, then `timeout` calls
`_walk_on()`. `%` wraps the point number back to 0 after the last point,
so the route loops.

**Screenshot:** ![village.tscn in the 3D editor: the village round the market square, NorthEast's move gizmo at the square's north-east corner; the four points are boxed in the Scene dock under MarketRoute, and NorthEast's Wait 2 s, Look Round on and Rotation (0, -90, 0) are boxed in the Inspector](../../docs/img/08/step-10.png)

The guard's Route:

![The Guard selected in village.tscn: Route set to MarketRoute is boxed in the Inspector](../../docs/img/08/step-10-guard.png)

**Checkpoint:** press **F5**, start a **New Game** and walk north to the
square. The guard walks up the east side of the square, stops at the
north-east corner facing east and looks left and right for two seconds,
then crosses the north side, comes down the west side and looks round for
three seconds facing west, then crosses back to the start and goes round
again.

![The game: the guard standing at the north-east corner of the market square beside the fruit stall, side-on, looking east; the red line of the leg it just walked runs up the east side of the square](../../docs/img/08/step-10-game.png)

**If it goes wrong:**

- *The guard walks the points in a strange order.* The route's order is
  the order of `MarketRoute`'s children in the Scene dock. Drag them into
  the order in the table.
- *The guard never sets off, and the Debugger shows `Node not found:
  "Wait"`.* The Timer is missing from `guard.tscn` or named differently.
  `_ready()` stops at the error, before the first `go_to()`.

**Solution:** [solutions/step-10/](solutions/step-10/)

### Step 11: What a guard sees

**Goal:** give the guard eyes: a cone 12 m long and 90° wide that finds the
messenger and stops at walls, drawn on the ground so the player sees exactly
what the guard sees.

**Nodes and settings:** open `guard.tscn`.

1. **Sight.** Add an **Area3D** to `Guard`, named `Sight`. Under
   **Collision**, untick every **Layer** box and set **Mask** to 2 only
   (the messenger). Turn **Monitorable** off: nothing needs to find the
   cone. Give `Sight` a **CollisionShape3D** child named `Shape` and leave
   its **Shape** empty. The code builds the cone from **Sight Range** and
   **Sight Angle** when the game starts, so the shape always matches those
   numbers; until then the Scene dock shows a warning triangle on `Shape`.
2. **Ray.** Add a **RayCast3D** to `Guard`, named `Ray`, at position
   (0, 1.4, 0): the guard's eyes. From there they see over a stall's
   counter (1 m) and the well's rim (0.9 m), but not over a hedge (1.5 m)
   or a wall (2 m). Turn **Enabled** off: the code casts the ray itself,
   when it needs to. Leave **Collision Mask** at 1, the world.
3. **Cone.** Add a **MeshInstance3D** to `Guard`, named `Cone`, at
   (0, 0.1, 0), just above the market's cobbles, whose top is at 0.06 m.
   Leave **Mesh** empty (the code makes it; another warning triangle until
   then). Set **Geometry > Cast Shadow** to Off and **Sorting > Offset** to
   −1, so the cone draws before the dolls standing in it. In **Geometry >
   Material Override** choose **New StandardMaterial3D**, click it, and
   set:

   | Property | Value |
   | --- | --- |
   | **Transparency > Transparency** | Alpha |
   | **Transparency > Cull Mode** | Disabled |
   | **Shading > Shading Mode** | Unshaded |
   | **Vertex Color > Use as Albedo** | On |

4. **The Agent's path.** Select `Agent` and turn **Debug > Enabled** off.
   The red line showed the path in steps 9 and 10; from now on the cone
   shows what the guard is doing. Step 25 brings the path back in the AI
   overlay.

Save.

**Code:** replace `scripts/guard.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Guard
extends CharacterBody3D
## A village guard: a paper doll like the messenger, who walks wherever the
## navigation mesh lets them. Given a route, they patrol it: they walk from
## point to point round the loop, waiting and looking where a point says so.
## They see ahead of them in a cone, drawn on the ground, that walls cut short.

## Emitted when the guard reaches the point go_to() sent them to.
signal arrived

## How high on a body the guard looks for it: the messenger's chest.
const TARGET_HEIGHT := 1.0
## How many rays draw the cone on the ground.
const FAN_RAYS := 24
const CONE_COLOR := Color(1.0, 0.85, 0.3, 0.4)
const SEEN_COLOR := Color(1.0, 0.3, 0.2, 0.45)

## Walking speed, in metres a second.
@export var walk_speed := 2.0
## The patrol route: a Node3D whose children are RoutePoints, in order.
@export var route: Node3D
## How far the guard sees, in metres.
@export var sight_range := 12.0
## How wide the guard sees, in degrees, from one edge of the cone to the other.
@export_range(10.0, 180.0, 1.0, "suffix:°") var sight_angle := 90.0

## The body the guard sees this frame, or null.
var seen: Node3D = null

## The route point the guard is walking to or waiting at.
var _point := 0
var _looking := false
var _fan := ArrayMesh.new()

@onready var _agent: NavigationAgent3D = $Agent
@onready var _doll: Doll = $Doll
@onready var _wait: Timer = $Wait
@onready var _sight: Area3D = $Sight
@onready var _ray: RayCast3D = $Ray
@onready var _cone: MeshInstance3D = $Cone


func _ready() -> void:
	_agent.navigation_finished.connect(_on_navigation_finished)
	_wait.timeout.connect(_walk_on)
	(_sight.get_node("Shape") as CollisionShape3D).shape = _cone_shape()
	_cone.mesh = _fan
	if route != null and route.get_child_count() > 0:
		go_to(_route_point(0).global_position)


## Sends the guard walking to a point. The agent asks the navigation map for
## a path there.
func go_to(point: Vector3) -> void:
	_agent.target_position = point


## Turns the guard to face a direction along the ground.
func face(direction: Vector3) -> void:
	direction.y = 0.0
	if not direction.is_zero_approx():
		_doll.heading = direction.normalized()


## Whether the guard sees this body: near enough, inside the cone's angle, and
## with no wall between the guard's eyes and the body's chest.
func sees(body: Node3D) -> bool:
	var to_body := body.global_position - global_position
	to_body.y = 0.0
	if to_body.length() > sight_range:
		return false
	if rad_to_deg(_facing().angle_to(to_body)) > sight_angle / 2.0:
		return false
	_ray.target_position = _ray.to_local(body.global_position + Vector3.UP * TARGET_HEIGHT)
	_ray.force_raycast_update()
	return not _ray.is_colliding()


func _physics_process(delta: float) -> void:
	var direction := Vector3.ZERO
	if not _agent.is_navigation_finished():
		# The next corner of the path, on the ground: the guard steers along
		# the ground and ignores the path's height.
		var next := _agent.get_next_path_position()
		direction = Vector3(next.x - global_position.x, 0.0, next.z - global_position.z).normalized()
	velocity.x = direction.x * walk_speed
	velocity.z = direction.z * walk_speed
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * delta
	move_and_slide()
	if not direction.is_zero_approx():
		_doll.action = "walk"
		_doll.heading = direction
	else:
		_doll.action = "look" if _looking else "idle"
	_look()


# Turns the cone to the way the guard faces, finds who in it the guard can
# see, and draws it.
func _look() -> void:
	var facing := _facing()
	_sight.rotation.y = atan2(-facing.x, -facing.z)
	seen = null
	for body: Node3D in _sight.get_overlapping_bodies():
		if sees(body):
			seen = body
	_draw_cone()


func _facing() -> Vector3:
	return _doll.heading


# The cone as a solid the Area3D can use: a wedge from the guard's feet to
# sight_range ahead, as wide as sight_angle and taller than anyone.
func _cone_shape() -> ConvexPolygonShape3D:
	var half := deg_to_rad(sight_angle / 2.0)
	var points := PackedVector3Array([Vector3(0, -0.5, 0), Vector3(0, 3.0, 0)])
	for i in 7:
		var edge := Vector3.FORWARD.rotated(Vector3.UP, lerpf(-half, half, i / 6.0)) * sight_range * 1.02
		points.append(edge + Vector3(0, -0.5, 0))
		points.append(edge + Vector3(0, 3.0, 0))
	var shape := ConvexPolygonShape3D.new()
	shape.points = points
	return shape


# The cone on the ground: a fan of triangles from the guard's feet, each edge
# as long as a ray at eye height gets before it hits a wall. The mesh is made
# again every frame from an array of corners, three to a triangle.
func _draw_cone() -> void:
	var half := deg_to_rad(sight_angle / 2.0)
	var corners := PackedVector3Array()
	var previous := Vector3.ZERO
	for i in FAN_RAYS + 1:
		var direction := _facing().rotated(Vector3.UP, lerpf(half, -half, float(i) / FAN_RAYS))
		var edge := direction * _clear_distance(direction)
		if i > 0:
			corners.append_array([Vector3.ZERO, previous, edge])
		previous = edge
	var colors := PackedColorArray()
	colors.resize(corners.size())
	colors.fill(SEEN_COLOR if seen != null else CONE_COLOR)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = corners
	arrays[Mesh.ARRAY_COLOR] = colors
	_fan.clear_surfaces()
	_fan.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)


# How far the guard sees along a direction before a wall stops the view.
func _clear_distance(direction: Vector3) -> float:
	_ray.target_position = direction * sight_range
	_ray.force_raycast_update()
	if not _ray.is_colliding():
		return sight_range
	var hit := _ray.get_collision_point() - _ray.global_position
	return Vector2(hit.x, hit.z).length()


func _route_point(index: int) -> RoutePoint:
	return route.get_child(index) as RoutePoint


func _on_navigation_finished() -> void:
	arrived.emit()
	if route == null or route.get_child_count() == 0:
		return
	var point := _route_point(_point)
	if point.wait > 0.0:
		# Face the way the marker points, and wait there.
		face(-point.global_basis.z)
		_looking = point.look_round
		_wait.start(point.wait)
	else:
		_walk_on()


# On to the next point of the route, back to the first after the last.
func _walk_on() -> void:
	_looking = false
	_point = (_point + 1) % route.get_child_count()
	go_to(_route_point(_point).global_position)
```

**Why it works:** the Area3D does the cheap first test. Godot's physics
lists every body on layer 2 inside the wedge, and turning `Sight` to the
doll's heading every frame keeps the wedge in front of the guard
(`atan2(-x, -z)` is the turn that points −Z, the wedge's forward, along the
heading). The wedge is a little bigger than the cone (its round end is
six flat sides, pushed 2% out), so `sees()` then checks range and angle
exactly, and casts the ray from the eyes to the messenger's chest: a hit
means something solid is in the way. The fan on the ground uses the same
ray: 25 directions across the cone, each cut where its ray hits, joined
into 24 triangles from the guard's feet. The ArrayMesh is rebuilt every
physics frame, so it follows the guard as they turn, and its vertex colours
turn it red while the guard sees someone.

**Screenshot:** ![guard.tscn in the 3D editor: the guard doll on the grid; Sight, its Shape, Ray and Cone are boxed in the Scene dock, with warning triangles on Shape and Cone, and Sight's Collision Layer (no boxes ticked) and Mask (2) are boxed in the Inspector](../../docs/img/08/step-11.png)

The cone's material:

![Cone selected in guard.tscn, its Material Override open in the Inspector: Transparency Alpha, Shading Unshaded and Vertex Color > Use as Albedo On are boxed](../../docs/img/08/step-11-cone.png)

**Checkpoint:** press **F5**, start a **New Game** and walk north to the
square. A yellow cone spreads on the ground in front of the guard and turns
with them at each corner. Step into it: it turns red. Then watch the guard
wait at the south-west corner, looking west: houses on both sides cut the
cone short, and it reaches its full 12 m only through the gap between them.
(To see that from behind the guard, as below, turn the camera with **Q**
or **E**, or the shoulder buttons.)

![The game: the guard walking north up the east side of the market square, a red cone spreading 12 m ahead of them over the square and the grass, the messenger standing inside it by the fruit stall](../../docs/img/08/step-11-game.png)

![The game with the camera turned to look west: the guard, seen from behind at the west edge of the square, looks west between three houses; the yellow cone on the grass stops at the side wall of the house on the right and at the front of the house ahead on the left, and reaches its full length only in the gap between them](../../docs/img/08/step-11-game-walls.png)

**If it goes wrong:**

- *The cone shows on the grass but vanishes on the square.* `Cone` is
  below the cobbles, whose top is at 0.06 m. Set its position to
  (0, 0.1, 0).
- *The guard never sees the messenger, though the cone covers them.*
  `Sight`'s **Mask** must include layer 2, and the messenger must be on
  layer 2 (step 5 set its **Collision > Layer**).
- *The guard sees the messenger through a house.* `Ray`'s **Collision
  Mask** must include layer 1, where the houses' StaticBody3Ds are.

**Solution:** [solutions/step-11/](solutions/step-11/)

### Step 12: Suspicion

**Goal:** a guard who sees the messenger doesn't know at once: a meter fills,
faster when the messenger is near and slower at the cone's edge, shown as a
"?" over the guard's head that grows, then a "!" when it is full. Out of
sight, the meter drains.

**Nodes and settings:** open `guard.tscn`.

1. **Emote.** Add an **AnimatedSprite3D** to `Guard`, named `Emote`, at
   (0, 2.25, 0), just above the helmet. Drag `assets/art/village_emotes.tres`
   onto its **Sprite Frames** and set **Animation** to `question`. Then set:

   | Property | Value | Why |
   | --- | --- | --- |
   | **Pixel Size** | 0.002 | with Fixed Size on, the size as if 1 m from the camera: the 16 px bubble is about 65 px tall on a 720 px screen |
   | **Flags > Billboard** | Enabled | a full billboard faces the camera from every side; the dolls' Y-billboard stays upright |
   | **Flags > No Depth Test** | On | drawn over roofs and walls: the player always sees a guard's alarm |
   | **Flags > Fixed Size** | On | the same size on screen however far the guard is from the camera |
   | **Flags > Texture Filter** | Nearest | sharp pixels, as on the dolls |
   | **Flags > Render Priority** | 10 | drawn after the other see-through things, such as the cone |
   | **Geometry > Cast Shadow** | Off | |

   Hide `Emote` (click its eye in the Scene dock): the guard shows it only
   when suspicious.
2. **Sounds.** Add an **AudioStreamPlayer3D** to `Guard`, named `Question`,
   at (0, 1.5, 0), with **Stream** `assets/audio/sfx_question.wav` and
   **Bus** SFX. Add another, `Alert`, the same but with `sfx_alert.wav`.
   A 3D player sounds from where the guard stands: louder near the camera,
   and from the left or right.

Save.

**Code:** replace `scripts/guard.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Guard
extends CharacterBody3D
## A village guard: a paper doll like the messenger, who walks wherever the
## navigation mesh lets them. Given a route, they patrol it: they walk from
## point to point round the loop, waiting and looking where a point says so.
## They see ahead of them in a cone, drawn on the ground, that walls cut short.
## Seeing someone fills a suspicion meter, shown as a "?" over their head that
## grows, then a "!" when the meter is full.

## Emitted when the guard reaches the point go_to() sent them to.
signal arrived
## Emitted when the suspicion meter fills: the guard is sure they saw someone.
signal spotted(body: Node3D)

## How high on a body the guard looks for it: the messenger's chest.
const TARGET_HEIGHT := 1.0
## How many rays draw the cone on the ground.
const FAN_RAYS := 24
const CONE_COLOR := Color(1.0, 0.85, 0.3, 0.4)
const SEEN_COLOR := Color(1.0, 0.3, 0.2, 0.45)

## Walking speed, in metres a second.
@export var walk_speed := 2.0
## The patrol route: a Node3D whose children are RoutePoints, in order.
@export var route: Node3D
## How far the guard sees, in metres.
@export var sight_range := 12.0
## How wide the guard sees, in degrees, from one edge of the cone to the other.
@export_range(10.0, 180.0, 1.0, "suffix:°") var sight_angle := 90.0
## Seconds the meter takes to fill when the guard sees someone right in front
## of them, and at the far end of their sight. At the cone's edge it takes
## twice as long.
@export var notice_time_near := 0.5
@export var notice_time_far := 3.0
## Seconds the full meter takes to empty once the guard sees no one.
@export var forget_time := 4.0

## The body the guard sees this frame, or null.
var seen: Node3D = null
## How sure the guard is that someone is there, from 0 to 1.
var suspicion := 0.0

## The route point the guard is walking to or waiting at.
var _point := 0
var _looking := false
## Whether the meter has filled; it stays so until the meter is empty again.
var _alarmed := false
var _fan := ArrayMesh.new()

@onready var _agent: NavigationAgent3D = $Agent
@onready var _doll: Doll = $Doll
@onready var _wait: Timer = $Wait
@onready var _sight: Area3D = $Sight
@onready var _ray: RayCast3D = $Ray
@onready var _cone: MeshInstance3D = $Cone
@onready var _emote: AnimatedSprite3D = $Emote
@onready var _question: AudioStreamPlayer3D = $Question
@onready var _alert: AudioStreamPlayer3D = $Alert


func _ready() -> void:
	_agent.navigation_finished.connect(_on_navigation_finished)
	_wait.timeout.connect(_walk_on)
	(_sight.get_node("Shape") as CollisionShape3D).shape = _cone_shape()
	_cone.mesh = _fan
	if route != null and route.get_child_count() > 0:
		go_to(_route_point(0).global_position)


## Sends the guard walking to a point. The agent asks the navigation map for
## a path there.
func go_to(point: Vector3) -> void:
	_agent.target_position = point


## Turns the guard to face a direction along the ground.
func face(direction: Vector3) -> void:
	direction.y = 0.0
	if not direction.is_zero_approx():
		_doll.heading = direction.normalized()


## Whether the guard sees this body: near enough, inside the cone's angle, and
## with no wall between the guard's eyes and the body's chest.
func sees(body: Node3D) -> bool:
	var to_body := body.global_position - global_position
	to_body.y = 0.0
	if to_body.length() > sight_range:
		return false
	if rad_to_deg(_facing().angle_to(to_body)) > sight_angle / 2.0:
		return false
	_ray.target_position = _ray.to_local(body.global_position + Vector3.UP * TARGET_HEIGHT)
	_ray.force_raycast_update()
	return not _ray.is_colliding()


func _physics_process(delta: float) -> void:
	var direction := Vector3.ZERO
	if not _agent.is_navigation_finished():
		# The next corner of the path, on the ground: the guard steers along
		# the ground and ignores the path's height.
		var next := _agent.get_next_path_position()
		direction = Vector3(next.x - global_position.x, 0.0, next.z - global_position.z).normalized()
	velocity.x = direction.x * walk_speed
	velocity.z = direction.z * walk_speed
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * delta
	move_and_slide()
	if not direction.is_zero_approx():
		_doll.action = "walk"
		_doll.heading = direction
	else:
		_doll.action = "look" if _looking else "idle"
	_look()
	_suspect(delta)


# Turns the cone to the way the guard faces, finds who in it the guard can
# see, and draws it.
func _look() -> void:
	var facing := _facing()
	_sight.rotation.y = atan2(-facing.x, -facing.z)
	seen = null
	for body: Node3D in _sight.get_overlapping_bodies():
		if sees(body):
			seen = body
	_draw_cone()


## How long the meter takes to fill, in seconds, while the guard sees someone
## `distance` metres away and `angle` degrees off the way they face: from
## notice_time_near at their feet to notice_time_far at the end of their
## sight, and twice that at the cone's edge.
func fill_time(distance: float, angle: float) -> float:
	var far := clampf(distance / sight_range, 0.0, 1.0)
	var edge := clampf(angle / (sight_angle / 2.0), 0.0, 1.0)
	return lerpf(notice_time_near, notice_time_far, far) * lerpf(1.0, 2.0, edge)


# Fills the meter while the guard sees someone, drains it otherwise, and
# shows it over the guard's head.
func _suspect(delta: float) -> void:
	if seen != null:
		var to_seen := seen.global_position - global_position
		to_seen.y = 0.0
		var time := fill_time(to_seen.length(), rad_to_deg(_facing().angle_to(to_seen)))
		suspicion = minf(1.0, suspicion + delta / time)
	else:
		suspicion = maxf(0.0, suspicion - delta / forget_time)
	if suspicion >= 1.0 and not _alarmed:
		_alarmed = true
		_alert.play()
		spotted.emit(seen)
	elif suspicion <= 0.0:
		_alarmed = false
	_show_emote()


# "!" while alarmed; otherwise "?" while the meter is above 0, growing from
# half size to full as it fills; nothing when it is empty.
func _show_emote() -> void:
	if _alarmed:
		_emote.play(&"alert")
		_emote.scale = Vector3.ONE
	elif suspicion > 0.0:
		if not _emote.visible:
			_question.play()
		_emote.play(&"question")
		_emote.scale = Vector3.ONE * lerpf(0.5, 1.0, suspicion)
	_emote.visible = _alarmed or suspicion > 0.0


func _facing() -> Vector3:
	return _doll.heading


# The cone as a solid the Area3D can use: a wedge from the guard's feet to
# sight_range ahead, as wide as sight_angle and taller than anyone.
func _cone_shape() -> ConvexPolygonShape3D:
	var half := deg_to_rad(sight_angle / 2.0)
	var points := PackedVector3Array([Vector3(0, -0.5, 0), Vector3(0, 3.0, 0)])
	for i in 7:
		var edge := Vector3.FORWARD.rotated(Vector3.UP, lerpf(-half, half, i / 6.0)) * sight_range * 1.02
		points.append(edge + Vector3(0, -0.5, 0))
		points.append(edge + Vector3(0, 3.0, 0))
	var shape := ConvexPolygonShape3D.new()
	shape.points = points
	return shape


# The cone on the ground: a fan of triangles from the guard's feet, each edge
# as long as a ray at eye height gets before it hits a wall. The mesh is made
# again every frame from an array of corners, three to a triangle.
func _draw_cone() -> void:
	var half := deg_to_rad(sight_angle / 2.0)
	var corners := PackedVector3Array()
	var previous := Vector3.ZERO
	for i in FAN_RAYS + 1:
		var direction := _facing().rotated(Vector3.UP, lerpf(half, -half, float(i) / FAN_RAYS))
		var edge := direction * _clear_distance(direction)
		if i > 0:
			corners.append_array([Vector3.ZERO, previous, edge])
		previous = edge
	var colors := PackedColorArray()
	colors.resize(corners.size())
	colors.fill(SEEN_COLOR if seen != null else CONE_COLOR)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = corners
	arrays[Mesh.ARRAY_COLOR] = colors
	_fan.clear_surfaces()
	_fan.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)


# How far the guard sees along a direction before a wall stops the view.
func _clear_distance(direction: Vector3) -> float:
	_ray.target_position = direction * sight_range
	_ray.force_raycast_update()
	if not _ray.is_colliding():
		return sight_range
	var hit := _ray.get_collision_point() - _ray.global_position
	return Vector2(hit.x, hit.z).length()


func _route_point(index: int) -> RoutePoint:
	return route.get_child(index) as RoutePoint


func _on_navigation_finished() -> void:
	arrived.emit()
	if route == null or route.get_child_count() == 0:
		return
	var point := _route_point(_point)
	if point.wait > 0.0:
		# Face the way the marker points, and wait there.
		face(-point.global_basis.z)
		_looking = point.look_round
		_wait.start(point.wait)
	else:
		_walk_on()


# On to the next point of the route, back to the first after the last.
func _walk_on() -> void:
	_looking = false
	_point = (_point + 1) % route.get_child_count()
	go_to(_route_point(_point).global_position)
```

**Why it works:** the meter is just a number, `suspicion`, that the guard
moves every physics frame. While they see someone it gains `delta` divided
by `fill_time()`, which slides from `notice_time_near` to
`notice_time_far` with the distance and doubles toward the cone's edge;
while they see no one it loses `delta / forget_time`. Reaching 1 sets
`_alarmed`, which plays the sting and emits `spotted` once. `_alarmed`
holds until the meter is empty, so the "!" doesn't flicker when the
messenger steps out of sight for a moment. The "?" grows with the meter, so
the player can read how close the guard is to sure. Nothing else changes
yet: step 13 turns `spotted` into a chase.

**Screenshot:** ![guard.tscn with Doll and Sight folded: Emote, Question and Alert are boxed in the Scene dock; the SpriteFrames panel below shows the emotes' animations, question selected with its two frames; the Inspector boxes Emote's Pixel Size 0.003, Billboard Enabled, No Depth Test On, Fixed Size On and Render Priority 10](../../docs/img/08/step-12.png)

The Question sound:

![Question selected in guard.tscn: its Stream, sfx_question.wav, and Bus SFX are boxed in the Inspector](../../docs/img/08/step-12-sound.png)

**Checkpoint:** press **F5**, start a **New Game** and walk north to the
square. Step into the far end of the guard's cone: a small "?" pops up over
them with a rising blip and grows while you stay. Step out and it shrinks
and goes. Stand in the guard's path, nearer: the "?" grows fast, then turns
into a red "!" with a sting. Walk out of sight and the "!" stays about four
seconds, then goes. The guard keeps patrolling all the while.

![The game, the camera between the guard and the messenger: the guard walks north up the east side of the square with a small "?" bubble over their helmet; the red cone reaches the messenger, standing by the fruit stall at its far end](../../docs/img/08/step-12-game.png)

![The game: the guard walks north toward the messenger, about 5 m ahead of them and a little to their right, a red "!" bubble over their helmet and the cone red](../../docs/img/08/step-12-game-alert.png)

**If it goes wrong:**

- *The bubble is a speck.* **Fixed Size** is off, so **Pixel Size** 0.002
  makes it 3 cm across in the world. Turn **Fixed Size** on.
- *The bubble vanishes when the guard walks behind a house.* Turn **No
  Depth Test** on.

**Solution:** [solutions/step-12/](solutions/step-12/)

### Step 13: The guard's states

**Goal:** make the guard act on what they see. A state machine, as in game
06, gives them four states: Patrol, Suspicious (stop, turn to look, creep
closer), Chase (run at the messenger, finding a new path four times a
second) and Caught. A guard who reaches the messenger catches them.

**Nodes and settings:**

1. **The scripts.** Make these scripts, with the code below, before the
   nodes that use them. In the FileSystem dock, right-click `scripts/` and
   choose **Create New > Script...** for each:

   | Path | Inherits |
   | --- | --- |
   | `res://scripts/state_machine.gd` | Node |
   | `res://scripts/state.gd` | Node |
   | `res://scripts/guard_state.gd` | Node (the code changes it to State) |

   Then right-click `scripts/`, choose **Create New > Folder...**, name it
   `guard_states`, and make four scripts in it the same way, each
   inheriting Node: `patrol.gd`, `suspicious.gd`, `chase.gd` and
   `caught.gd`. Paste each one's code and save it before the next:
   `guard_state.gd` needs `state.gd`, and the four states need
   `guard_state.gd`.
2. **The machine.** Open `guard.tscn`. Delete the `Wait` timer: the Patrol
   state counts its own waits. Add a **Node** to `Guard` named `Machine`
   and drag `scripts/state_machine.gd` onto it. Give `Machine` four
   **Node** children and drag a script onto each:

   | State | Script | Goes To |
   | --- | --- | --- |
   | `Patrol` | `guard_states/patrol.gd` | `Suspicious` |
   | `Suspicious` | `guard_states/suspicious.gd` | `Chase`, `Patrol` |
   | `Chase` | `guard_states/chase.gd` | `Caught`, `Suspicious` |
   | `Caught` | `guard_states/caught.gd` | `Patrol` |

   For **Goes To**, click the array, set its **Size**, and type each name
   exactly as the node is named. Select `Machine` and set **Initial
   State** to `Patrol` (click **Assign...** and pick it). Save.

**Code:** `scripts/state_machine.gd`, game 06's machine with only what the
guards need:

```gdscript
# SPDX-License-Identifier: MIT
class_name StateMachine
extends Node
## Holds a set of states, its children, and knows which one is current. Its
## owner calls physics_update() each physics frame, and the machine passes
## the call on to the current state, and to no other. It keeps the rules: a
## state may only go to the states on its list.
##
## This is game 06's machine with only what the guards need: no parent
## states, no stack, no watchdog and no history.

## Emitted after every change of state, with the new state's name.
signal state_changed(state_name: StringName)

## The state the machine starts in.
@export var initial_state: State

## The current state.
var state: State
## How long the machine has been in the current state, in seconds.
var time_in_state := 0.0

# The states, by name.
var _states: Dictionary[StringName, State] = {}


func _ready() -> void:
	for child in get_children():
		var child_state := child as State
		if child_state != null:
			child_state.machine = self
			_states[child_state.name] = child_state
	# The states use their owner's nodes, which are ready only once the
	# owner is: the owner's _ready() runs after its children's.
	await owner.ready
	_change(initial_state)


## Runs the current state for one physics frame.
func physics_update(delta: float) -> void:
	if state == null:
		return
	time_in_state += delta
	state.physics_update(delta)


## Leaves the current state and enters the one named `target`, if the
## current state may go there. If not, it says so and stays.
func transition_to(target: StringName) -> void:
	if not target in state.goes_to:
		push_warning("%s %s: %s may not go to %s" % [owner.name, name, state.name, target])
		return
	_change(_states[target])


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

`scripts/state.gd`:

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

## The machine this state belongs to. The machine sets it.
var machine: StateMachine


## Called when the machine enters this state. `previous` is the name of the
## state it left, or empty when the machine starts.
func enter(_previous: StringName) -> void:
	pass


## Called when the machine leaves this state.
func exit() -> void:
	pass


## Called once each physics frame while this is the current state: moves,
## counts down, and changes state when the world says so.
func physics_update(_delta: float) -> void:
	pass
```

`scripts/guard_state.gd`, which gives every guard state the guard's body:

```gdscript
# SPDX-License-Identifier: MIT
class_name GuardState
extends State
## A state of a guard: a State that knows the guard's body, its owner.

@onready var guard := owner as Guard
```

`scripts/guard_states/patrol.gd`, the route walking that was in the guard's own
script:

```gdscript
# SPDX-License-Identifier: MIT
extends GuardState
## Walks the guard's route: from point to point round the loop, waiting and
## looking round where a point says so. A guard with no route stands still.
## Seeing anyone at all makes the guard Suspicious.

## The route point the guard is walking to or waiting at.
var _point := 0
## Seconds left to wait at the point; 0 while walking.
var _wait := 0.0


func enter(_previous: StringName) -> void:
	guard.alarmed = false
	guard.looking = false
	_wait = 0.0
	# Back to the point the guard was making for when something else came up.
	if _has_route():
		guard.go_to(_route_point().global_position)
	else:
		guard.stop()


func exit() -> void:
	guard.looking = false


func physics_update(delta: float) -> void:
	if guard.suspicion > 0.0:
		machine.transition_to(&"Suspicious")
		return
	if not _has_route():
		return
	if _wait > 0.0:
		_wait -= delta
		if _wait <= 0.0:
			_walk_on()
	elif guard.is_standing():
		var point := _route_point()
		if point.wait > 0.0:
			# Face the way the marker points, and wait there.
			guard.face(-point.global_basis.z)
			guard.looking = point.look_round
			_wait = point.wait
		else:
			_walk_on()


func _has_route() -> bool:
	return guard.route != null and guard.route.get_child_count() > 0


func _route_point() -> RoutePoint:
	return guard.route.get_child(_point) as RoutePoint


# On to the next point of the route, back to the first after the last.
func _walk_on() -> void:
	guard.looking = false
	_point = (_point + 1) % guard.route.get_child_count()
	guard.go_to(_route_point().global_position)
```

`scripts/guard_states/suspicious.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends GuardState
## The guard noticed something: they stop and turn to look, then creep to
## where they last saw it. A full meter starts a Chase; once the meter is
## empty they forget it and go back to their Patrol.

## How long the guard stands and looks before creeping closer, in seconds.
@export var look_time := 1.0

# Where the guard is creeping to.
var _target := Vector3.INF


func enter(_previous: StringName) -> void:
	guard.alarmed = false
	guard.stop()
	guard.face(guard.last_seen - guard.global_position)
	_target = Vector3.INF


func physics_update(_delta: float) -> void:
	if guard.suspicion >= 1.0:
		machine.transition_to(&"Chase")
		return
	if guard.suspicion <= 0.0:
		machine.transition_to(&"Patrol")
		return
	if machine.time_in_state < look_time:
		# Still looking: keep facing whoever they can see.
		if guard.seen != null:
			guard.face(guard.last_seen - guard.global_position)
	elif _target.distance_to(guard.last_seen) > 0.5:
		# Creep to where they saw them last, and on again if that moves.
		_target = guard.last_seen
		guard.go_to(_target, guard.creep_speed)
```

`scripts/guard_states/chase.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends GuardState
## The guard is sure: they run at whoever they saw, finding a new path to
## them four times a second. Close enough, they catch them. Out of sight for
## a second, they have lost them, and turn Suspicious again.

## How often the guard finds a new path, in seconds.
const REPATH_TIME := 0.25

## How near the guard must get to catch someone, in metres.
@export var catch_distance := 1.0
## How long the guard may go without seeing them before they are lost, in
## seconds.
@export var lose_time := 1.0

var _unseen := 0.0
var _repath := 0.0


func enter(_previous: StringName) -> void:
	guard.alarmed = true
	_unseen = 0.0
	_repath = 0.0


func physics_update(delta: float) -> void:
	if guard.seen != null:
		_unseen = 0.0
		var to_seen := guard.seen.global_position - guard.global_position
		to_seen.y = 0.0
		if to_seen.length() <= catch_distance:
			machine.transition_to(&"Caught")
			return
	else:
		_unseen += delta
		if _unseen >= lose_time:
			machine.transition_to(&"Suspicious")
			return
	_repath -= delta
	if _repath <= 0.0:
		_repath = REPATH_TIME
		guard.go_to(guard.last_seen, guard.run_speed)
```

`scripts/guard_states/caught.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends GuardState
## The guard has caught someone: they say so with the caught signal, for the
## village to deal with, and stand still with "!" over their head. Then they
## forget it and patrol again.

## How long the guard stands still after a catch, in seconds.
@export var hold_time := 2.0


func enter(_previous: StringName) -> void:
	guard.alarmed = true
	guard.stop()
	guard.caught.emit(guard.suspect)


func exit() -> void:
	guard.forget()


func physics_update(_delta: float) -> void:
	if machine.time_in_state >= hold_time:
		machine.transition_to(&"Patrol")
```

Replace `scripts/guard.gd` with this. The guard now only senses, moves where
a state sends them and shows the emote; `go_to()` takes a speed, and
`stop()`, `is_standing()` and `forget()` are new:

```gdscript
# SPDX-License-Identifier: MIT
class_name Guard
extends CharacterBody3D
## A village guard: a paper doll like the messenger, who walks wherever the
## navigation mesh lets them. They see ahead of them in a cone, drawn on the
## ground, that walls cut short, and seeing someone fills a suspicion meter,
## shown as a "?" over their head that grows.
##
## What the guard does about it is up to their states, the children of
## Machine. The guard's own script only senses, moves where a state sends
## them, and shows the emote.

## Emitted when the guard reaches the point go_to() sent them to.
signal arrived
## Emitted when the suspicion meter fills: the guard is sure they saw someone.
signal spotted(body: Node3D)
## Emitted when the guard catches someone. The Caught state emits it, not
## this script: @warning_ignore tells the editor that is meant.
@warning_ignore("unused_signal")
signal caught(body: Node3D)

## How high on a body the guard looks for it: the messenger's chest.
const TARGET_HEIGHT := 1.0
## How many rays draw the cone on the ground.
const FAN_RAYS := 24
const CONE_COLOR := Color(1.0, 0.85, 0.3, 0.4)
const SEEN_COLOR := Color(1.0, 0.3, 0.2, 0.45)

## Speeds in metres a second: walking on patrol, creeping up on something
## suspicious, and running in a chase.
@export var walk_speed := 2.0
@export var creep_speed := 1.2
@export var run_speed := 4.0
## The patrol route: a Node3D whose children are RoutePoints, in order.
@export var route: Node3D
## How far the guard sees, in metres.
@export var sight_range := 12.0
## How wide the guard sees, in degrees, from one edge of the cone to the other.
@export_range(10.0, 180.0, 1.0, "suffix:°") var sight_angle := 90.0
## Seconds the meter takes to fill when the guard sees someone right in front
## of them, and at the far end of their sight. At the cone's edge it takes
## twice as long.
@export var notice_time_near := 0.5
@export var notice_time_far := 3.0
## Seconds the full meter takes to empty once the guard sees no one.
@export var forget_time := 4.0

## The body the guard sees this frame, or null.
var seen: Node3D = null
## The last body the guard saw, and where they were then.
var suspect: Node3D = null
var last_seen := Vector3.ZERO
## How sure the guard is that someone is there, from 0 to 1.
var suspicion := 0.0
## Whether the guard looks round while standing still.
var looking := false
## Whether the guard shows "!" instead of "?". The states set it; turning it
## on plays the alert sting.
var alarmed := false:
	set(value):
		if value and not alarmed:
			_alert.play()
		alarmed = value

# Whether go_to() has sent the guard somewhere, and how fast.
var _moving := false
var _speed := 2.0
var _fan := ArrayMesh.new()

@onready var _agent: NavigationAgent3D = $Agent
@onready var _doll: Doll = $Doll
@onready var _sight: Area3D = $Sight
@onready var _ray: RayCast3D = $Ray
@onready var _cone: MeshInstance3D = $Cone
@onready var _emote: AnimatedSprite3D = $Emote
@onready var _question: AudioStreamPlayer3D = $Question
@onready var _alert: AudioStreamPlayer3D = $Alert
@onready var _machine: StateMachine = $Machine


func _ready() -> void:
	_agent.navigation_finished.connect(arrived.emit)
	(_sight.get_node("Shape") as CollisionShape3D).shape = _cone_shape()
	_cone.mesh = _fan


## Sends the guard to a point, walking unless told another speed. The agent
## asks the navigation map for a path there.
func go_to(point: Vector3, speed := walk_speed) -> void:
	_moving = true
	_speed = speed
	_agent.target_position = point


## Stops the guard where they stand.
func stop() -> void:
	_moving = false


## Whether the guard is standing still: stopped, or arrived where go_to()
## sent them.
func is_standing() -> bool:
	return not _moving or _agent.is_navigation_finished()


## Empties the suspicion meter: the guard forgets what they saw.
func forget() -> void:
	suspicion = 0.0


## Turns the guard to face a direction along the ground.
func face(direction: Vector3) -> void:
	direction.y = 0.0
	if not direction.is_zero_approx():
		_doll.heading = direction.normalized()


## Whether the guard sees this body: near enough, inside the cone's angle, and
## with no wall between the guard's eyes and the body's chest.
func sees(body: Node3D) -> bool:
	var to_body := body.global_position - global_position
	to_body.y = 0.0
	if to_body.length() > sight_range:
		return false
	if rad_to_deg(_facing().angle_to(to_body)) > sight_angle / 2.0:
		return false
	_ray.target_position = _ray.to_local(body.global_position + Vector3.UP * TARGET_HEIGHT)
	_ray.force_raycast_update()
	return not _ray.is_colliding()


# Each physics frame the guard senses, the current state decides what to do
# about it, and the guard moves and shows it.
func _physics_process(delta: float) -> void:
	_look()
	_suspect(delta)
	_machine.physics_update(delta)
	_move(delta)
	_show_emote()


func _move(delta: float) -> void:
	var direction := Vector3.ZERO
	if not is_standing():
		# The next corner of the path, on the ground: the guard steers along
		# the ground and ignores the path's height.
		var next := _agent.get_next_path_position()
		direction = Vector3(next.x - global_position.x, 0.0, next.z - global_position.z).normalized()
	velocity.x = direction.x * _speed
	velocity.z = direction.z * _speed
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * delta
	move_and_slide()
	if not direction.is_zero_approx():
		_doll.action = "run" if _speed > walk_speed else "walk"
		_doll.heading = direction
	else:
		_doll.action = "look" if looking else "idle"


# Turns the cone to the way the guard faces, finds who in it the guard can
# see, and draws it.
func _look() -> void:
	var facing := _facing()
	_sight.rotation.y = atan2(-facing.x, -facing.z)
	seen = null
	for body: Node3D in _sight.get_overlapping_bodies():
		if sees(body):
			seen = body
			suspect = body
			last_seen = body.global_position
	_draw_cone()


## How long the meter takes to fill, in seconds, while the guard sees someone
## `distance` metres away and `angle` degrees off the way they face: from
## notice_time_near at their feet to notice_time_far at the end of their
## sight, and twice that at the cone's edge.
func fill_time(distance: float, angle: float) -> float:
	var far := clampf(distance / sight_range, 0.0, 1.0)
	var edge := clampf(angle / (sight_angle / 2.0), 0.0, 1.0)
	return lerpf(notice_time_near, notice_time_far, far) * lerpf(1.0, 2.0, edge)


# Fills the meter while the guard sees someone and drains it otherwise.
# spotted is emitted when it fills.
func _suspect(delta: float) -> void:
	var was_full := suspicion >= 1.0
	if seen != null:
		var to_seen := seen.global_position - global_position
		to_seen.y = 0.0
		var time := fill_time(to_seen.length(), rad_to_deg(_facing().angle_to(to_seen)))
		suspicion = minf(1.0, suspicion + delta / time)
	else:
		suspicion = maxf(0.0, suspicion - delta / forget_time)
	if suspicion >= 1.0 and not was_full:
		spotted.emit(seen)


# "!" while alarmed; otherwise "?" while the meter is above 0, growing from
# half size to full as it fills; nothing when it is empty.
func _show_emote() -> void:
	if alarmed:
		_emote.play(&"alert")
		_emote.scale = Vector3.ONE
	elif suspicion > 0.0:
		if not _emote.visible:
			_question.play()
		_emote.play(&"question")
		_emote.scale = Vector3.ONE * lerpf(0.5, 1.0, suspicion)
	_emote.visible = alarmed or suspicion > 0.0


func _facing() -> Vector3:
	return _doll.heading


# The cone as a solid the Area3D can use: a wedge from the guard's feet to
# sight_range ahead, as wide as sight_angle and taller than anyone.
func _cone_shape() -> ConvexPolygonShape3D:
	var half := deg_to_rad(sight_angle / 2.0)
	var points := PackedVector3Array([Vector3(0, -0.5, 0), Vector3(0, 3.0, 0)])
	for i in 7:
		var edge := Vector3.FORWARD.rotated(Vector3.UP, lerpf(-half, half, i / 6.0)) * sight_range * 1.02
		points.append(edge + Vector3(0, -0.5, 0))
		points.append(edge + Vector3(0, 3.0, 0))
	var shape := ConvexPolygonShape3D.new()
	shape.points = points
	return shape


# The cone on the ground: a fan of triangles from the guard's feet, each edge
# as long as a ray at eye height gets before it hits a wall. The mesh is made
# again every frame from an array of corners, three to a triangle.
func _draw_cone() -> void:
	var half := deg_to_rad(sight_angle / 2.0)
	var corners := PackedVector3Array()
	var previous := Vector3.ZERO
	for i in FAN_RAYS + 1:
		var direction := _facing().rotated(Vector3.UP, lerpf(half, -half, float(i) / FAN_RAYS))
		var edge := direction * _clear_distance(direction)
		if i > 0:
			corners.append_array([Vector3.ZERO, previous, edge])
		previous = edge
	var colors := PackedColorArray()
	colors.resize(corners.size())
	colors.fill(SEEN_COLOR if seen != null else CONE_COLOR)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = corners
	arrays[Mesh.ARRAY_COLOR] = colors
	_fan.clear_surfaces()
	_fan.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)


# How far the guard sees along a direction before a wall stops the view.
func _clear_distance(direction: Vector3) -> float:
	_ray.target_position = direction * sight_range
	_ray.force_raycast_update()
	if not _ray.is_colliding():
		return sight_range
	var hit := _ray.get_collision_point() - _ray.global_position
	return Vector2(hit.x, hit.z).length()
```

Replace `scripts/village.gd` with this, which sends a caught messenger back
to the inn:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The village: the scene the game plays in. It holds the map, the messenger,
## a guard and their patrol route, the camera and the menus. The messenger
## starts at the run's safe spot, and a save records the safe spot nearest to
## them. A guard who catches the messenger sends them back to the inn.

@onready var _messenger: CharacterBody3D = $Messenger
@onready var _rig: Node3D = $CameraRig
@onready var _guard: Guard = $Guard


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	_guard.caught.connect(_on_caught)
	var spot := _find_spot(Game.spot())
	if spot != null:
		_messenger.global_position = spot.global_position
		_rig.global_position = spot.global_position
	print("NPC AI ready: slot %d, %s, caught %d, %d letters delivered, at the %s" % [
			Saves.slot, Game.clock_text(Game.hour()), Game.caught(), Game.letters().size(),
			Game.spot()])


# The safe spot with this name: a Marker3D in the safe_spots group.
func _find_spot(spot_name: StringName) -> Node3D:
	for spot: Node3D in get_tree().get_nodes_in_group(&"safe_spots"):
		if spot.name == spot_name:
			return spot
	return null


# Just before a save: the safe spot nearest the messenger is where Continue
# will put them.
func _on_saving() -> void:
	var nearest: Node3D = null
	var best := INF
	for spot: Node3D in get_tree().get_nodes_in_group(&"safe_spots"):
		var distance := spot.global_position.distance_to(_messenger.global_position)
		if distance < best:
			best = distance
			nearest = spot
	if nearest != null:
		Game.set_spot(nearest.name)


# A guard caught the messenger: for now, back to the inn. Step 17 makes a
# catch cost an hour.
func _on_caught(_body: Node3D) -> void:
	Toast.show_message("Caught! Back to the inn.")
	var inn := _find_spot(&"Inn")
	_messenger.global_position = inn.global_position
	_rig.global_position = inn.global_position
```

**Why it works:** each frame the guard senses (`_look()` and `_suspect()`),
then the machine runs the current state and no other, then the guard moves
where that state sent them. A state only decides: Patrol walks the route
until the meter rises; Suspicious waits `look_time` facing what it saw,
then creeps to `last_seen`; Chase runs there, sent again every 0.25 s as
the messenger moves; Caught emits `caught` and stands still. Each state's
**Goes To** list is the arrows of the diagram: the machine refuses any
other change with a warning, so a mistake shows up in the Output instead
of as a guard doing two things at once. Every state sets `alarmed` when it
starts, so the "!" is right whichever way the guard came in, and the alert
sting plays once as a chase begins.

```text
  ┌──────────────────── 2 s after a catch ────────────────────┐
  ▼                                                           │
Patrol ──seen──▶ Suspicious ──full──▶ Chase ──within 1 m──▶ Caught
  ▲                │    ▲               │
  └──── empty ─────┘    └── lost 1 s ───┘
```

**Screenshot:** ![guard.tscn with Doll and Sight folded: Machine and its four states, Patrol, Suspicious, Chase and Caught, are boxed in the Scene dock, each with a script icon, and Machine's Initial State, Patrol, is boxed in the Inspector](../../docs/img/08/step-13.png)

The Chase state's settings:

![Chase selected in guard.tscn: the Inspector boxes chase.gd's Catch Distance 1.0 and Lose Time 1.0, and the State section's Goes To array, unfolded, with Caught and Suspicious](../../docs/img/08/step-13-chase.png)

**Checkpoint:** press **F5**, start a **New Game** and walk north to the
square. Stand in the guard's path. They stop with a "?", turn to you and
look, then creep closer; when the "!" shows, they run at you. Let them
reach you: "Caught! Back to the inn." and you are at the inn, while the
guard stands a moment and goes back to their route. Go back and, this time,
run behind a house when you see the "!": a second out of sight and the "?"
returns, the guard creeps to where they last saw you, and once the "?" has
gone they walk their route again.

![The game: the guard running north toward the messenger with a red "!" over their helmet, the cone red, the messenger standing ahead of them just east of the fruit stall](../../docs/img/08/step-13-game.png)

![The game after the catch: the messenger on the road outside the inn, its tiled roof on the left, and the message "Caught! Back to the inn." at the bottom of the screen](../../docs/img/08/step-13-game-caught.png)

**If it goes wrong:**

- *The Debugger stops in `state_machine.gd` with `Invalid call. Nonexistent
  function 'enter' in base 'Nil'.`* `Machine`'s **Initial State** is
  empty, so the machine has no state to start in. Set it to `Patrol`.
- *The guard ignores you, and the Output says `Guard Machine: Patrol may
  not go to Suspicious`.* `Patrol`'s **Goes To** is missing `Suspicious`,
  or it is spelled differently from the node's name.

**Solution:** [solutions/step-13/](solutions/step-13/)

### Step 14: Search, give up, return

**Goal:** when a chase loses the messenger, make the guard search: run to
where they last saw them, look round, check three places nearby, and after
10 seconds give up and walk back to their route.

**Nodes and settings:**

1. **The scripts.** In the FileSystem dock, right-click
   `scripts/guard_states/` and choose **Create New > Script...** twice,
   both inheriting Node: `search.gd` and `return.gd`. Paste the code below
   into each, after replacing `guard_state.gd`: both new states use the
   helper it gains.
2. **The states.** Open `guard.tscn` and give `Machine` two more **Node**
   children, with a script dragged onto each:

   | State | Script | Goes To |
   | --- | --- | --- |
   | `Search` | `guard_states/search.gd` | `Suspicious`, `Return` |
   | `Return` | `guard_states/return.gd` | `Patrol`, `Suspicious` |

   Leave Search's settings as they are: **Search Time** 10, **Search
   Radius** 6 and **Look Time** 1.5.
3. **Chase goes to Search.** Select `Chase` and change the second name in
   its **Goes To** from `Suspicious` to `Search`: a lost chase now
   searches. Save.

**Code:** replace `scripts/guard_state.gd` with this. Its new
`nearest_route_point()` is for every guard state; Return and Patrol use it:

```gdscript
# SPDX-License-Identifier: MIT
class_name GuardState
extends State
## A state of a guard: a State that knows the guard's body, its owner.

@onready var guard := owner as Guard


## The number of the guard's route point nearest them, as the crow flies, or
## -1 if they have no route.
func nearest_route_point() -> int:
	if guard.route == null:
		return -1
	var nearest := -1
	var best := INF
	for i in guard.route.get_child_count():
		var point := guard.route.get_child(i) as Node3D
		var distance := point.global_position.distance_to(guard.global_position)
		if distance < best:
			best = distance
			nearest = i
	return nearest
```

`scripts/guard_states/search.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends GuardState
## Lost them: the guard runs to where they last saw the messenger and looks
## round, then walks to three points nearby, looking round at each. The "?"
## stays while they search. Seeing anyone makes them Suspicious, with the
## meter already half full; after search_time they give up and Return.

## How many points near the last sighting the guard checks.
const POINTS := 3

## How long the guard searches before giving up, in seconds.
@export var search_time := 10.0
## How far from the last sighting the points may be, on foot, in metres.
@export var search_radius := 6.0
## How long the guard looks round at each place, in seconds.
@export var look_time := 1.5

## The places still to check, the one the guard is at or going to first.
var points: Array[Vector3] = []

# How long the guard has looked round at the current place.
var _looked := 0.0


func enter(_previous: StringName) -> void:
	guard.alarmed = false
	points = [guard.last_seen]
	for i in POINTS:
		points.append(_nearby(guard.last_seen))
	_looked = 0.0
	guard.go_to(points[0], guard.run_speed)


func exit() -> void:
	guard.looking = false


func physics_update(delta: float) -> void:
	if guard.seen != null:
		machine.transition_to(&"Suspicious")
		return
	if machine.time_in_state >= search_time:
		machine.transition_to(&"Return")
		return
	# Still on edge: the meter stays half full, so the "?" stays.
	guard.suspicion = maxf(guard.suspicion, 0.5)
	if not guard.is_standing():
		return
	guard.looking = true
	if points.is_empty():
		return
	_looked += delta
	if _looked >= look_time:
		_looked = 0.0
		points.pop_front()
		if not points.is_empty():
			guard.looking = false
			guard.go_to(points[0])


# A point on the navigation mesh near `around`: the mesh's closest point to
# a spot 2 m to search_radius away in a random direction. A spot behind a
# wall is close as the crow flies but a long walk round, so a point whose
# path is longer than search_radius, or doesn't get there at all, is thrown
# away and another spot tried.
func _nearby(around: Vector3) -> Vector3:
	var map := guard.get_world_3d().navigation_map
	for attempt in 10:
		var offset := Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * randf_range(2.0, search_radius)
		var point := NavigationServer3D.map_get_closest_point(map, around + offset)
		var path := NavigationServer3D.map_get_path(map, around, point, true)
		if _reaches(path, point) and _length(path) <= search_radius:
			point.y = around.y
			return point
	return around


# Whether a path gets to `point`. To a point on a patch of the mesh the
# guard can't walk to, such as a yard behind a closed gate, map_get_path()
# gives the way to the nearest place he can reach, which stops short.
func _reaches(path: PackedVector3Array, point: Vector3) -> bool:
	if path.is_empty():
		return false
	var last := path[path.size() - 1]
	return Vector2(last.x, last.z).distance_to(Vector2(point.x, point.z)) < 0.5


# The length of a path along the ground.
func _length(path: PackedVector3Array) -> float:
	var length := 0.0
	for i in range(1, path.size()):
		length += Vector2(path[i].x, path[i].z).distance_to(Vector2(path[i - 1].x, path[i - 1].z))
	return length
```

`scripts/guard_states/return.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends GuardState
## The guard gives up the search, forgets, and walks back to the nearest
## point of their route, to patrol again from there. Seeing anyone on the
## way makes them Suspicious.


func enter(_previous: StringName) -> void:
	guard.alarmed = false
	guard.forget()
	var index := nearest_route_point()
	if index >= 0:
		guard.go_to((guard.route.get_child(index) as Node3D).global_position)
	else:
		guard.stop()


func physics_update(_delta: float) -> void:
	if guard.seen != null:
		machine.transition_to(&"Suspicious")
		return
	if guard.is_standing():
		machine.transition_to(&"Patrol")
```

Replace `scripts/guard_states/chase.gd` with this; only the state a lost chase
goes to has changed:

```gdscript
# SPDX-License-Identifier: MIT
extends GuardState
## The guard is sure: they run at whoever they saw, finding a new path to
## them four times a second. Close enough, they catch them. Out of sight for
## a second, they have lost them, and Search.

## How often the guard finds a new path, in seconds.
const REPATH_TIME := 0.25

## How near the guard must get to catch someone, in metres.
@export var catch_distance := 1.0
## How long the guard may go without seeing them before they are lost, in
## seconds.
@export var lose_time := 1.0

var _unseen := 0.0
var _repath := 0.0


func enter(_previous: StringName) -> void:
	guard.alarmed = true
	_unseen = 0.0
	_repath = 0.0


func physics_update(delta: float) -> void:
	if guard.seen != null:
		_unseen = 0.0
		var to_seen := guard.seen.global_position - guard.global_position
		to_seen.y = 0.0
		if to_seen.length() <= catch_distance:
			machine.transition_to(&"Caught")
			return
	else:
		_unseen += delta
		if _unseen >= lose_time:
			machine.transition_to(&"Search")
			return
	_repath -= delta
	if _repath <= 0.0:
		_repath = REPATH_TIME
		guard.go_to(guard.last_seen, guard.run_speed)
```

Replace `scripts/guard_states/patrol.gd` with this. Back from a search, the
guard goes on from the route point they returned to, not the one they were
walking to when the chase began:

```gdscript
# SPDX-License-Identifier: MIT
extends GuardState
## Walks the guard's route: from point to point round the loop, waiting and
## looking round where a point says so. A guard with no route stands still.
## Seeing anyone at all makes the guard Suspicious. Back from a search, they
## go on from the route point they returned to.

## The route point the guard is walking to or waiting at.
var _point := 0
## Seconds left to wait at the point; 0 while walking.
var _wait := 0.0


func enter(previous: StringName) -> void:
	guard.alarmed = false
	guard.looking = false
	_wait = 0.0
	if previous == &"Return" and _has_route():
		_point = nearest_route_point()
	# Back to the point the guard was making for when something else came up.
	if _has_route():
		guard.go_to(_route_point().global_position)
	else:
		guard.stop()


func exit() -> void:
	guard.looking = false


func physics_update(delta: float) -> void:
	if guard.suspicion > 0.0:
		machine.transition_to(&"Suspicious")
		return
	if not _has_route():
		return
	if _wait > 0.0:
		_wait -= delta
		if _wait <= 0.0:
			_walk_on()
	elif guard.is_standing():
		var point := _route_point()
		if point.wait > 0.0:
			# Face the way the marker points, and wait there.
			guard.face(-point.global_basis.z)
			guard.looking = point.look_round
			_wait = point.wait
		else:
			_walk_on()


func _has_route() -> bool:
	return guard.route != null and guard.route.get_child_count() > 0


func _route_point() -> RoutePoint:
	return guard.route.get_child(_point) as RoutePoint


# On to the next point of the route, back to the first after the last.
func _walk_on() -> void:
	guard.looking = false
	_point = (_point + 1) % guard.route.get_child_count()
	guard.go_to(_route_point().global_position)
```

**Why it works:** Search fills `points` when it starts: where the guard
last saw the messenger, then three spots nearby, each moved onto the
navigation mesh by `map_get_closest_point()` and kept only if
`map_get_path()` makes it a short walk, since a spot just behind a wall is
close but a long way round (`map_get_random_point()` would pick a point
anywhere on the map). `_reaches()` also checks that the path ends at the
point: to a patch of mesh he can't walk to, the path stops short at the
nearest place he can reach. While searching, the guard holds the meter at half,
so the "?" stays and a second sighting makes them sure sooner, until
`machine.time_in_state` reaches `search_time`. Return forgets and walks to
the nearest route point, and Patrol, entered from Return, goes on from
there.

```text
Chase ──lost 1 s──▶ Search ──10 s──▶ Return ──back on the route──▶ Patrol
                      │                │
                      └──── seen ──────┴──────────────────────────▶ Suspicious
```

**Screenshot:** ![guard.tscn with Search selected: the new Search and Return states are boxed in the Scene dock under Machine, and the Inspector boxes search.gd's Search Time 10.0, Search Radius 6.0 and Look Time 1.5 and the Goes To array, unfolded, with Suspicious and Return](../../docs/img/08/step-14.png)

Chase now goes to Search:

![Chase selected in guard.tscn: its Goes To array, boxed and unfolded, holds Caught and Search](../../docs/img/08/step-14-chase.png)

**Checkpoint:** press **F5**, start a **New Game** and walk to the square.
Let the guard see you until the "!" shows, then run behind the east house.
A second later the guard runs to where they last saw you, a "?" over their
helmet, and looks round; then they walk to three places nearby, looking
round at each. Stay hidden: after 10 seconds the "?" goes and the guard
walks back to the nearest corner of the market and patrols on. Try again
and peek out while they search: they turn to you at once, the "?" already
half grown.

![The game: the guard alone on the grass north-east of the market square, a "?" over their helmet and the cone pointing north-east, looking round where they last saw the messenger](../../docs/img/08/step-14-game.png)

![The game ten seconds later: the guard, with no emote, walking back south-west toward the corner of the market square, the cone ahead of them](../../docs/img/08/step-14-game-return.png)

**If it goes wrong:**

- *After losing you the guard keeps running to the same spot, and the
  Output says `Guard Machine: Chase may not go to Search`.* Chase's **Goes
  To** still names `Suspicious`. Change it to `Search`.
- *The Debugger stops with `Function "nearest_route_point()" not found in
  base self.`* `guard_state.gd` is still step 13's. Replace it with the code
  above.

**Solution:** [solutions/step-14/](solutions/step-14/)

### Step 15: Noise and hiding

**Goal:** make running loud and give the messenger places to hide. Every
running footstep is a noise on a new event bus, and a guard within 8 m
hears it and turns toward it. Haystacks and barrels hide the messenger
from sight, but a searching guard peeks into the ones near where they lost
them.

**Nodes and settings:**

1. **The event bus.** Right-click `scripts/`, choose **Create New >
   Script...**, name it `events.gd` (Inherits Node) and paste its code from
   below. In **Project > Project Settings > Globals > Autoload**, click
   **Select Script/Scene**, pick the script and click **Open**, as for
   `Game` in step 7: it joins the list as `Events`, below `Game`.
2. **The hiding spot script.** Make `scripts/hiding_spot.gd` (Inherits
   StaticBody3D) and paste its code. It names `Messenger`, a class the new
   `messenger.gd` below brings, so the editor marks an error in it until
   you have replaced `messenger.gd` too.
3. **The haystack.** **Scene > New Scene**, choose **Other Node** and pick
   **StaticBody3D**. Name it `Haystack`, drag `hiding_spot.gd` onto it, and
   in the **Groups** tab click **+**, type `hiding_spots` and click
   **OK**. Give it three children:

   | Node | Type | Position | Settings |
   | --- | --- | --- | --- |
   | `Mesh` | MeshInstance3D | (0, 0.85, 0) | **Mesh:** New CylinderMesh, **Top Radius** 0.5, **Bottom Radius** 0.9, **Height** 1.7; **Material Override:** `assets/art/tex_hay.tres` |
   | `Shape` | CollisionShape3D | (0, 0.85, 0) | **Shape:** New CylinderShape3D, **Height** 1.7, **Radius** 0.9 |
   | `Rustle` | AudioStreamPlayer3D | (0, 0.85, 0) | **Stream:** `assets/audio/sfx_hide.wav`; **Bus:** SFX |

   Save it as `scenes/haystack.tscn`.
4. **The barrel.** With the haystack open, **Scene > Save Scene As...**
   `scenes/barrel.tscn`, rename the root `Barrel`, and change: the three
   children's **Position** to (0, 0.6, 0); the CylinderMesh to **Top
   Radius** and **Bottom Radius** 0.5, **Height** 1.2, with **Material
   Override** `tex_barrel.tres`; the CylinderShape3D to **Height** 1.2,
   **Radius** 0.5. The script and the group come with the copy. Save.
5. **The barn.** Open `hall.tscn` and **Save Scene As...**
   `scenes/barn.tscn`. Rename the root `Barn` and delete `WindowLeft` and
   `WindowRight`. Then:

   | Node | Position | Settings |
   | --- | --- | --- |
   | `Walls` | (0, 2, 0) | BoxMesh **Size** (8, 4, 6); **Material Override:** `tex_planks.tres` |
   | `Roof` | (0, 5.1, 0) | PrismMesh **Size** (6.6, 2.2, 8.6); **Material Override:** `tex_thatch.tres` |
   | `Door`, renamed `DoorLeft` | (−0.5, 1, 3.01) | |
   | `DoorRight`, a copy of it (**Ctrl+D**) | (0.5, 1, 3.01) | |
   | `Shape` | (0, 2, 0) | BoxShape3D **Size** (8, 4, 6) |

   The meshes and shapes were copied with the scene, so the hall keeps its
   own. Save.
6. **The field.** A new scene, a **StaticBody3D** named `Field`, with a
   patch of crops and a fence along two sides. The rails are only to look
   at; the two collision boxes are the fence:

   | Node | Type | Position | Settings |
   | --- | --- | --- | --- |
   | `Crops` | MeshInstance3D | (0, 0.02, 0) | BoxMesh (10, 0.04, 7), `tex_field.tres`; **Cast Shadow:** Off |
   | `RailNorthLow`, `RailNorthHigh` | MeshInstance3D | (0, 0.4, −3.5), (0, 0.85, −3.5) | BoxMesh (10, 0.12, 0.08), `tex_planks.tres` |
   | `RailEastLow`, `RailEastHigh` | MeshInstance3D | (5, 0.4, −1), (5, 0.85, −1) | BoxMesh (0.08, 0.12, 5), `tex_planks.tres` |
   | `FenceNorth` | CollisionShape3D | (0, 0.5, −3.5) | BoxShape3D (10, 1, 0.1) |
   | `FenceEast` | CollisionShape3D | (5, 0.5, −1) | BoxShape3D (0.1, 1, 5) |

   The east fence stops 2 m short of the field's south corner: that is the
   way in. Save it as `scenes/field.tscn`.
7. **The farm and the barrels.** Open `map.tscn` and add two **Node3D**
   children of `Map`, `Farm` and `Barrels`, then drag in the new scenes:

   | Node | Scene | Parent | Position | Rotation |
   | --- | --- | --- | --- | --- |
   | `Barn` | `barn.tscn` | `Farm` | (−24, 0, −3) | (0, 90, 0) |
   | `HaystackNorth` | `haystack.tscn` | `Farm` | (−19.2, 0, −6.2) | |
   | `HaystackSouth` | `haystack.tscn` | `Farm` | (−19.2, 0, 0.2) | |
   | `HaystackBack` | `haystack.tscn` | `Farm` | (−25.5, 0, 3.2) | |
   | `FieldSouth` | `field.tscn` | `Farm` | (−25.75, 0, 18.75) | |
   | `FieldNorth` | `field.tscn` | `Farm` | (−26, 0, −18) | (0, −90, 0) |
   | `BarrelMarket` | `barrel.tscn` | `Barrels` | (−3.2, 0, −6) | |
   | `BarrelCloth` | `barrel.tscn` | `Barrels` | (5, 0, −1.3) | |
   | `BarrelInn` | `barrel.tscn` | `Barrels` | (−3.3, 0, 14.5) | |
   | `BarrelBarn` | `barrel.tscn` | `Barrels` | (−20.3, 0, −8.3) | |

   Select `Navigation` and click **Bake NavigationMesh** again: the blue
   now has holes round the barn, the haystacks, the barrels and the fences.
   Save.
8. **Footsteps.** Open `messenger.tscn` and add two **AudioStreamPlayer3D**
   children: `Step`, with **Stream** `assets/audio/sfx_step.wav`, and
   `StepRun`, with `sfx_step_run.wav`, both on **Bus** SFX. Save.
9. **The prompt.** Open `village.tscn` and add a **CanvasLayer** named
   `Hud`. Give it a **PanelContainer** named `Prompt`: in the toolbar's
   anchor menu pick **Bottom Right**, then set **Layout > Transform**
   offsets **Left** −76, **Top** −46, **Right** −6 and **Bottom** −28,
   **Theme** `assets/ui/ui_kit.tres`, **Mouse > Filter** Ignore, and untick
   **Visible**. Drag `shell/prompt_hint.tscn` onto `Prompt` twice: `Hide`,
   with **Text** `Hide`, and `ComeOut`, with **Text** `Come out` and
   **Visible** unticked. Save.

**Code:** `scripts/events.gd`, the event bus:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## The event bus, as in game 07: signals that any node may emit and any node
## may connect to, so the one who makes a noise and the ones who hear it
## needn't know of each other. An autoload, reached as Events.
##
## The bus emits none of its signals itself; others do. As in game 07, each
## one's @warning_ignore tells the editor that is meant.

## A noise at a place, heard by every guard within `radius` metres of it.
@warning_ignore("unused_signal")
signal noise_made(at: Vector3, radius: float)
```

`scripts/hiding_spot.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name HidingSpot
extends StaticBody3D
## A place the messenger can hide in: a haystack or a barrel, in the group
## hiding_spots. Nobody sees whoever is inside, but a guard searching nearby
## peeks in, and finds them.

## Who is hiding inside, or null.
var occupant: Messenger = null

@onready var _rustle: AudioStreamPlayer3D = $Rustle


## Plays the rustle of someone getting in, getting out or looking in.
func rustle() -> void:
	_rustle.play()


## A guard looks inside: whoever is hiding there comes out, found.
func peek() -> void:
	rustle()
	if occupant != null:
		occupant.come_out()
```

The hiding spot script was waiting for the class name `Messenger`, which
comes with the new messenger. Replace `scripts/messenger.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Messenger
extends CharacterBody3D
## The messenger, the player's character. They walk the way the stick or keys
## point, as the camera sees it: up walks away from the camera, whichever way
## it looks. Holding run makes them run, and running is loud: every running
## footstep is a noise on the event bus. Next to a haystack or a barrel,
## interact hides them in it; interact again brings them out.

## Says what interact does where the messenger is now: "Hide", "Come out",
## or "" for nothing.
signal prompt_changed(text: String)

## How far apart footsteps are, walking and running, in metres.
const WALK_STRIDE := 0.8
const RUN_STRIDE := 1.25

## Walking and running speed, in metres a second.
@export var walk_speed := 2.5
@export var run_speed := 5.0
## How far away a guard hears a running footstep, in metres.
@export var run_noise := 8.0
## How near the middle of a hiding spot the messenger must be to hide in it,
## in metres.
@export var reach := 1.8

## The hiding spot the messenger is in, or null.
var hiding_in: HidingSpot = null

# Metres walked since the last footstep.
var _stride := 0.0
# Where the messenger stood before hiding, to come out there.
var _came_from := Vector3.ZERO
# What the prompt says now.
var _prompt := ""

@onready var _doll: Doll = $Doll
@onready var _step: AudioStreamPlayer3D = $Step
@onready var _step_run: AudioStreamPlayer3D = $StepRun


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed(&"interact"):
		return
	if hiding_in != null:
		come_out()
	else:
		var spot := spot_in_reach()
		if spot == null:
			return
		hide_in(spot)
	get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	if hiding_in == null:
		_walk(delta)
	_show_prompt()


## The nearest empty hiding spot within reach, or null.
func spot_in_reach() -> HidingSpot:
	var nearest: HidingSpot = null
	var best := reach
	for spot: HidingSpot in get_tree().get_nodes_in_group(&"hiding_spots"):
		var distance := Vector2(spot.global_position.x - global_position.x,
				spot.global_position.z - global_position.z).length()
		if spot.occupant == null and distance <= best:
			best = distance
			nearest = spot
	return nearest


## Climbs into a hiding spot. Inside, the messenger is invisible and on no
## physics layer, so no guard's sight finds them.
func hide_in(spot: HidingSpot) -> void:
	hiding_in = spot
	spot.occupant = self
	spot.rustle()
	_came_from = global_position
	velocity = Vector3.ZERO
	visible = false
	collision_layer = 0
	# The camera follows the messenger, so it looks at the hiding spot.
	global_position = spot.global_position


## Climbs out again, where they climbed in.
func come_out() -> void:
	hiding_in.occupant = null
	hiding_in.rustle()
	hiding_in = null
	global_position = _came_from
	visible = true
	collision_layer = 2


func _walk(delta: float) -> void:
	var input := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	var direction := _from_camera(input)
	var running := Input.is_action_pressed(&"run")
	var speed := run_speed if running else walk_speed
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * delta
	move_and_slide()
	if direction.is_zero_approx():
		_doll.action = "idle"
		_stride = 0.0
	else:
		_doll.action = "run" if running else "walk"
		_doll.heading = direction
		_footsteps(delta, running)


# Counts the metres walked and plays a footstep every stride. A running
# footstep is also a noise, for the guards to hear.
func _footsteps(delta: float, running: bool) -> void:
	_stride += Vector2(velocity.x, velocity.z).length() * delta
	if _stride < (RUN_STRIDE if running else WALK_STRIDE):
		return
	_stride = 0.0
	if running:
		_step_run.play()
		Events.noise_made.emit(global_position, run_noise)
	else:
		_step.play()


# Tells the HUD when what interact would do changes.
func _show_prompt() -> void:
	var text := ""
	if hiding_in != null:
		text = "Come out"
	elif spot_in_reach() != null:
		text = "Hide"
	if text != _prompt:
		_prompt = text
		prompt_changed.emit(text)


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

Replace `scripts/guard.gd` with this. The guard listens to the bus: a noise
in earshot moves `last_seen` to it and fills the meter halfway:

```gdscript
# SPDX-License-Identifier: MIT
class_name Guard
extends CharacterBody3D
## A village guard: a paper doll like the messenger, who walks wherever the
## navigation mesh lets them. They see ahead of them in a cone, drawn on the
## ground, that walls cut short, and seeing someone fills a suspicion meter,
## shown as a "?" over their head that grows. They hear noises on the event
## bus too: a noise in earshot fills the meter halfway, at least.
##
## What the guard does about it is up to their states, the children of
## Machine. The guard's own script only senses, moves where a state sends
## them, and shows the emote.

## Emitted when the guard reaches the point go_to() sent them to.
signal arrived
## Emitted when the suspicion meter fills: the guard is sure they saw someone.
signal spotted(body: Node3D)
## Emitted when the guard catches someone. The Caught state emits it, not
## this script: @warning_ignore tells the editor that is meant.
@warning_ignore("unused_signal")
signal caught(body: Node3D)

## How high on a body the guard looks for it: the messenger's chest.
const TARGET_HEIGHT := 1.0
## How many rays draw the cone on the ground.
const FAN_RAYS := 24
const CONE_COLOR := Color(1.0, 0.85, 0.3, 0.4)
const SEEN_COLOR := Color(1.0, 0.3, 0.2, 0.45)

## Speeds in metres a second: walking on patrol, creeping up on something
## suspicious, and running in a chase.
@export var walk_speed := 2.0
@export var creep_speed := 1.2
@export var run_speed := 4.0
## The patrol route: a Node3D whose children are RoutePoints, in order.
@export var route: Node3D
## How far the guard sees, in metres.
@export var sight_range := 12.0
## How wide the guard sees, in degrees, from one edge of the cone to the other.
@export_range(10.0, 180.0, 1.0, "suffix:°") var sight_angle := 90.0
## Seconds the meter takes to fill when the guard sees someone right in front
## of them, and at the far end of their sight. At the cone's edge it takes
## twice as long.
@export var notice_time_near := 0.5
@export var notice_time_far := 3.0
## Seconds the full meter takes to empty once the guard sees no one.
@export var forget_time := 4.0
## How full a noise in earshot makes the meter, at least, from 0 to 1.
@export_range(0.0, 1.0) var noise_suspicion := 0.5

## The body the guard sees this frame, or null.
var seen: Node3D = null
## The last body the guard saw, and where the guard last saw or heard
## someone.
var suspect: Node3D = null
var last_seen := Vector3.ZERO
## Whether the guard heard a noise this frame.
var heard := false
## How sure the guard is that someone is there, from 0 to 1.
var suspicion := 0.0
## Whether the guard looks round while standing still.
var looking := false
## Whether the guard shows "!" instead of "?". The states set it; turning it
## on plays the alert sting.
var alarmed := false:
	set(value):
		if value and not alarmed:
			_alert.play()
		alarmed = value

# Whether go_to() has sent the guard somewhere, and how fast.
var _moving := false
var _speed := 2.0
var _fan := ArrayMesh.new()

@onready var _agent: NavigationAgent3D = $Agent
@onready var _doll: Doll = $Doll
@onready var _sight: Area3D = $Sight
@onready var _ray: RayCast3D = $Ray
@onready var _cone: MeshInstance3D = $Cone
@onready var _emote: AnimatedSprite3D = $Emote
@onready var _question: AudioStreamPlayer3D = $Question
@onready var _alert: AudioStreamPlayer3D = $Alert
@onready var _machine: StateMachine = $Machine


func _ready() -> void:
	_agent.navigation_finished.connect(arrived.emit)
	(_sight.get_node("Shape") as CollisionShape3D).shape = _cone_shape()
	_cone.mesh = _fan
	Events.noise_made.connect(_on_noise_made)


## Sends the guard to a point, walking unless told another speed. The agent
## asks the navigation map for a path there.
func go_to(point: Vector3, speed := walk_speed) -> void:
	_moving = true
	_speed = speed
	_agent.target_position = point


## Stops the guard where they stand.
func stop() -> void:
	_moving = false


## Whether the guard is standing still: stopped, or arrived where go_to()
## sent them.
func is_standing() -> bool:
	return not _moving or _agent.is_navigation_finished()


## Empties the suspicion meter: the guard forgets what they saw.
func forget() -> void:
	suspicion = 0.0


## Turns the guard to face a direction along the ground.
func face(direction: Vector3) -> void:
	direction.y = 0.0
	if not direction.is_zero_approx():
		_doll.heading = direction.normalized()


## Whether the guard sees this body: near enough, inside the cone's angle, and
## with no wall between the guard's eyes and the body's chest.
func sees(body: Node3D) -> bool:
	var to_body := body.global_position - global_position
	to_body.y = 0.0
	if to_body.length() > sight_range:
		return false
	if rad_to_deg(_facing().angle_to(to_body)) > sight_angle / 2.0:
		return false
	_ray.target_position = _ray.to_local(body.global_position + Vector3.UP * TARGET_HEIGHT)
	_ray.force_raycast_update()
	return not _ray.is_colliding()


# Each physics frame the guard senses, the current state decides what to do
# about it, and the guard moves and shows it.
func _physics_process(delta: float) -> void:
	_look()
	_suspect(delta)
	_machine.physics_update(delta)
	_move(delta)
	_show_emote()
	heard = false


func _move(delta: float) -> void:
	var direction := Vector3.ZERO
	if not is_standing():
		# The next corner of the path, on the ground: the guard steers along
		# the ground and ignores the path's height.
		var next := _agent.get_next_path_position()
		direction = Vector3(next.x - global_position.x, 0.0, next.z - global_position.z).normalized()
	velocity.x = direction.x * _speed
	velocity.z = direction.z * _speed
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * delta
	move_and_slide()
	if not direction.is_zero_approx():
		_doll.action = "run" if _speed > walk_speed else "walk"
		_doll.heading = direction
	else:
		_doll.action = "look" if looking else "idle"


# Turns the cone to the way the guard faces, finds who in it the guard can
# see, and draws it.
func _look() -> void:
	var facing := _facing()
	_sight.rotation.y = atan2(-facing.x, -facing.z)
	seen = null
	for body: Node3D in _sight.get_overlapping_bodies():
		if sees(body):
			seen = body
			suspect = body
			last_seen = body.global_position
	_draw_cone()


## How long the meter takes to fill, in seconds, while the guard sees someone
## `distance` metres away and `angle` degrees off the way they face: from
## notice_time_near at their feet to notice_time_far at the end of their
## sight, and twice that at the cone's edge.
func fill_time(distance: float, angle: float) -> float:
	var far := clampf(distance / sight_range, 0.0, 1.0)
	var edge := clampf(angle / (sight_angle / 2.0), 0.0, 1.0)
	return lerpf(notice_time_near, notice_time_far, far) * lerpf(1.0, 2.0, edge)


# A noise on the bus. Within its radius the guard hears it: they turn
# suspicious of where it came from, the meter at least noise_suspicion
# full, and the states see `heard` this frame or the next.
func _on_noise_made(at: Vector3, radius: float) -> void:
	if at.distance_to(global_position) > radius:
		return
	heard = true
	last_seen = at
	suspicion = maxf(suspicion, noise_suspicion)


# Fills the meter while the guard sees someone and drains it otherwise.
# spotted is emitted when it fills.
func _suspect(delta: float) -> void:
	var was_full := suspicion >= 1.0
	if seen != null:
		var to_seen := seen.global_position - global_position
		to_seen.y = 0.0
		var time := fill_time(to_seen.length(), rad_to_deg(_facing().angle_to(to_seen)))
		suspicion = minf(1.0, suspicion + delta / time)
	else:
		suspicion = maxf(0.0, suspicion - delta / forget_time)
	if suspicion >= 1.0 and not was_full:
		spotted.emit(seen)


# "!" while alarmed; otherwise "?" while the meter is above 0, growing from
# half size to full as it fills; nothing when it is empty.
func _show_emote() -> void:
	if alarmed:
		_emote.play(&"alert")
		_emote.scale = Vector3.ONE
	elif suspicion > 0.0:
		if not _emote.visible:
			_question.play()
		_emote.play(&"question")
		_emote.scale = Vector3.ONE * lerpf(0.5, 1.0, suspicion)
	_emote.visible = alarmed or suspicion > 0.0


func _facing() -> Vector3:
	return _doll.heading


# The cone as a solid the Area3D can use: a wedge from the guard's feet to
# sight_range ahead, as wide as sight_angle and taller than anyone.
func _cone_shape() -> ConvexPolygonShape3D:
	var half := deg_to_rad(sight_angle / 2.0)
	var points := PackedVector3Array([Vector3(0, -0.5, 0), Vector3(0, 3.0, 0)])
	for i in 7:
		var edge := Vector3.FORWARD.rotated(Vector3.UP, lerpf(-half, half, i / 6.0)) * sight_range * 1.02
		points.append(edge + Vector3(0, -0.5, 0))
		points.append(edge + Vector3(0, 3.0, 0))
	var shape := ConvexPolygonShape3D.new()
	shape.points = points
	return shape


# The cone on the ground: a fan of triangles from the guard's feet, each edge
# as long as a ray at eye height gets before it hits a wall. The mesh is made
# again every frame from an array of corners, three to a triangle.
func _draw_cone() -> void:
	var half := deg_to_rad(sight_angle / 2.0)
	var corners := PackedVector3Array()
	var previous := Vector3.ZERO
	for i in FAN_RAYS + 1:
		var direction := _facing().rotated(Vector3.UP, lerpf(half, -half, float(i) / FAN_RAYS))
		var edge := direction * _clear_distance(direction)
		if i > 0:
			corners.append_array([Vector3.ZERO, previous, edge])
		previous = edge
	var colors := PackedColorArray()
	colors.resize(corners.size())
	colors.fill(SEEN_COLOR if seen != null else CONE_COLOR)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = corners
	arrays[Mesh.ARRAY_COLOR] = colors
	_fan.clear_surfaces()
	_fan.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)


# How far the guard sees along a direction before a wall stops the view.
func _clear_distance(direction: Vector3) -> float:
	_ray.target_position = direction * sight_range
	_ray.force_raycast_update()
	if not _ray.is_colliding():
		return sight_range
	var hit := _ray.get_collision_point() - _ray.global_position
	return Vector2(hit.x, hit.z).length()
```

Replace `scripts/guard_states/search.gd` with this, which looks in the hiding
spots near where the guard lost the messenger:

```gdscript
# SPDX-License-Identifier: MIT
extends GuardState
## Lost them: the guard runs to where they last saw the messenger and looks
## round, then walks to the hiding spots near there and to three points
## nearby, looking round at each, and peeking into any hiding spot within
## reach. The "?" stays while they search. Seeing or hearing anyone makes
## them Suspicious, with the meter already half full; after search_time they
## give up and Return.

## How many random points near the last sighting the guard checks.
const POINTS := 3

## How long the guard searches before giving up, in seconds.
@export var search_time := 10.0
## How far from the last sighting the points may be, on foot, in metres.
@export var search_radius := 6.0
## How long the guard looks round at each place, in seconds.
@export var look_time := 1.5
## How near the middle of a hiding spot the guard must stand to peek in, in
## metres.
@export var peek_reach := 2.2

## The places still to check, the one the guard is at or going to first.
var points: Array[Vector3] = []

# How long the guard has looked round at the current place.
var _looked := 0.0


func enter(_previous: StringName) -> void:
	guard.alarmed = false
	guard.looking = false
	points = [guard.last_seen]
	points.append_array(_hiding_places(guard.last_seen))
	for i in POINTS:
		points.append(_nearby(guard.last_seen))
	_looked = 0.0
	guard.go_to(points[0], guard.run_speed)


func exit() -> void:
	guard.looking = false


func physics_update(delta: float) -> void:
	if guard.seen != null or guard.heard:
		machine.transition_to(&"Suspicious")
		return
	if machine.time_in_state >= search_time:
		machine.transition_to(&"Return")
		return
	# Still on edge: the meter stays half full, so the "?" stays.
	guard.suspicion = maxf(guard.suspicion, 0.5)
	if not guard.is_standing():
		return
	if not guard.looking:
		# Just arrived: a look into any hiding spot within reach first.
		guard.looking = true
		_peek()
	if points.is_empty():
		return
	_looked += delta
	if _looked >= look_time:
		_looked = 0.0
		points.pop_front()
		if not points.is_empty():
			guard.looking = false
			guard.go_to(points[0])


# Where the guard stands to peek into each hiding spot within a short walk of
# `around`, nearest first: the closest point of the navigation mesh to it.
func _hiding_places(around: Vector3) -> Array[Vector3]:
	var map := guard.get_world_3d().navigation_map
	var places: Array[Vector3] = []
	var walks: Dictionary[Vector3, float] = {}
	for spot: HidingSpot in get_tree().get_nodes_in_group(&"hiding_spots"):
		var place := NavigationServer3D.map_get_closest_point(map, spot.global_position)
		var path := NavigationServer3D.map_get_path(map, around, place, true)
		var walk := _length(path)
		if _reaches(path, place) and walk <= search_radius:
			place.y = around.y
			places.append(place)
			walks[place] = walk
	places.sort_custom(func(a: Vector3, b: Vector3) -> bool: return walks[a] < walks[b])
	return places


# Peeks into every hiding spot within reach: whoever hides there is found.
func _peek() -> void:
	for spot: HidingSpot in get_tree().get_nodes_in_group(&"hiding_spots"):
		var to_spot := spot.global_position - guard.global_position
		if Vector2(to_spot.x, to_spot.z).length() <= peek_reach:
			spot.peek()


# A point on the navigation mesh near `around`: the mesh's closest point to
# a spot 2 m to search_radius away in a random direction. A spot behind a
# wall is close as the crow flies but a long walk round, so a point whose
# path is longer than search_radius, or doesn't get there at all, is thrown
# away and another spot tried.
func _nearby(around: Vector3) -> Vector3:
	var map := guard.get_world_3d().navigation_map
	for attempt in 10:
		var offset := Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * randf_range(2.0, search_radius)
		var point := NavigationServer3D.map_get_closest_point(map, around + offset)
		var path := NavigationServer3D.map_get_path(map, around, point, true)
		if _reaches(path, point) and _length(path) <= search_radius:
			point.y = around.y
			return point
	return around


# Whether a path gets to `point`. To a point on a patch of the mesh the
# guard can't walk to, such as a yard behind a closed gate, map_get_path()
# gives the way to the nearest place he can reach, which stops short.
func _reaches(path: PackedVector3Array, point: Vector3) -> bool:
	if path.is_empty():
		return false
	var last := path[path.size() - 1]
	return Vector2(last.x, last.z).distance_to(Vector2(point.x, point.z)) < 0.5


# The length of a path along the ground.
func _length(path: PackedVector3Array) -> float:
	var length := 0.0
	for i in range(1, path.size()):
		length += Vector2(path[i].x, path[i].z).distance_to(Vector2(path[i - 1].x, path[i - 1].z))
	return length
```

Replace `scripts/guard_states/return.gd` with this; hearing someone on the way
back makes the guard Suspicious too:

```gdscript
# SPDX-License-Identifier: MIT
extends GuardState
## The guard gives up the search, forgets, and walks back to the nearest
## point of their route, to patrol again from there. Seeing or hearing
## anyone on the way makes them Suspicious.


func enter(_previous: StringName) -> void:
	guard.alarmed = false
	guard.forget()
	var index := nearest_route_point()
	if index >= 0:
		guard.go_to((guard.route.get_child(index) as Node3D).global_position)
	else:
		guard.stop()


func physics_update(_delta: float) -> void:
	if guard.seen != null or guard.heard:
		machine.transition_to(&"Suspicious")
		return
	if guard.is_standing():
		machine.transition_to(&"Patrol")
```

Replace `scripts/village.gd` with this, which shows the prompt:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The village: the scene the game plays in. It holds the map, the messenger,
## a guard and their patrol route, the camera and the menus. The messenger
## starts at the run's safe spot, and a save records the safe spot nearest to
## them. A guard who catches the messenger sends them back to the inn. The
## HUD shows what interact does where the messenger stands.

@onready var _messenger: Messenger = $Messenger
@onready var _rig: Node3D = $CameraRig
@onready var _guard: Guard = $Guard
@onready var _prompt: PanelContainer = $Hud/Prompt
@onready var _hide_hint: PromptHint = $Hud/Prompt/Hide
@onready var _out_hint: PromptHint = $Hud/Prompt/ComeOut


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	_guard.caught.connect(_on_caught)
	_messenger.prompt_changed.connect(_on_prompt_changed)
	var spot := _find_spot(Game.spot())
	if spot != null:
		_messenger.global_position = spot.global_position
		_rig.global_position = spot.global_position
	print("NPC AI ready: slot %d, %s, caught %d, %d letters delivered, at the %s" % [
			Saves.slot, Game.clock_text(Game.hour()), Game.caught(), Game.letters().size(),
			Game.spot()])


# The safe spot with this name: a Marker3D in the safe_spots group.
func _find_spot(spot_name: StringName) -> Node3D:
	for spot: Node3D in get_tree().get_nodes_in_group(&"safe_spots"):
		if spot.name == spot_name:
			return spot
	return null


# Just before a save: the safe spot nearest the messenger is where Continue
# will put them.
func _on_saving() -> void:
	var nearest: Node3D = null
	var best := INF
	for spot: Node3D in get_tree().get_nodes_in_group(&"safe_spots"):
		var distance := spot.global_position.distance_to(_messenger.global_position)
		if distance < best:
			best = distance
			nearest = spot
	if nearest != null:
		Game.set_spot(nearest.name)


# The messenger says what interact does now: the HUD shows that prompt, or
# none.
func _on_prompt_changed(text: String) -> void:
	_prompt.visible = text != ""
	_hide_hint.visible = text == "Hide"
	_out_hint.visible = text == "Come out"


# A guard caught the messenger: for now, back to the inn. Step 17 makes a
# catch cost an hour.
func _on_caught(_body: Node3D) -> void:
	Toast.show_message("Caught! Back to the inn.")
	var inn := _find_spot(&"Inn")
	_messenger.global_position = inn.global_position
	_rig.global_position = inn.global_position
```

**Why it works:** the messenger counts the metres walked and plays a
footstep every stride; a running one also emits `Events.noise_made`, and
each guard, connected to the bus, checks the distance for themselves, so
the messenger never needs to know who is listening. A noise in earshot
moves `last_seen` to where it was made and fills the meter halfway, so
Patrol's own rule, suspicion above 0, sends the guard Suspicious toward it,
while Search and Return check `heard`. Hiding puts the messenger inside the
spot, invisible and on no physics layer, so the Sight area never finds
them; only a searching guard calls `peek()`, on every spot within reach of
where they stand, and that brings anyone inside out in front of them.

**Screenshot:** ![haystack.tscn: the haystack, a tapering cylinder of hay, with its Mesh, Shape and Rustle boxed in the Scene dock and the Groups tab beside the Inspector showing hiding_spots ticked and boxed](../../docs/img/08/step-15.png)

The haystack's rustle:

![Rustle selected in haystack.tscn: the Inspector boxes its Stream, sfx_hide.wav, and its Bus, SFX](../../docs/img/08/step-15-rustle.png)

The event bus in the autoloads:

![Project Settings, Globals, Autoload: Events, res://scripts/events.gd, boxed under Settings, Prompts, Toast, Saves, FocusCursor and Game](../../docs/img/08/step-15-autoload.png)

The farm on the map:

![map.tscn seen from above the west of the village: the plank barn with a thatched roof, two haystacks by its door and one behind it, and the fenced field in the south-west corner; Farm and its six children and Barrels are boxed in the Scene dock](../../docs/img/08/step-15-farm.png)

**Checkpoint:** press **F5**, start a **New Game** and walk to the square.
Walk up behind the guard: they don't turn. Hold run: they turn to you with
a "?". Go to the barrel beside the baker's stall, on the square's west
side: the HUD shows the Hide prompt. Press interact (**Space**, or the
bottom face button): you vanish with a rustle, the camera on the barrel,
and the prompt says Come out. Wait there while the guard walks past: they
don't see you. Now let the guard chase you, run round the stall and hide in
the barrel: the guard searches where you vanished, peeks in with a rustle,
and catches you.

![The game: the messenger stands beside the barrel at the baker's stall, the prompt "Space Hide" at the bottom right, and the guard at the square's north-east corner, looking east](../../docs/img/08/step-15-game.png)

![The game: the messenger hidden in the barrel, the prompt now "Space Come out", while the guard walks past along the north of the square, their cone over the barrel](../../docs/img/08/step-15-game-hidden.png)

![The game: the messenger, running up from the west, stands in the square with the guard turned toward them, a "?" over the guard's helmet and the cone red round the messenger](../../docs/img/08/step-15-game-heard.png)

**If it goes wrong:**

- *The Debugger stops with `Identifier "Events" not declared in the
  current scope.`* `events.gd` isn't an autoload yet, or it is named
  differently. Add it in **Globals > Autoload** as `Events`.
- *No Hide prompt next to a barrel.* The barrel isn't in the group
  `hiding_spots`, so `spot_in_reach()` doesn't find it. Select the root of
  `haystack.tscn` or `barrel.tscn` and tick the group in the **Groups** tab.
- *The guard walks into the haystacks.* The navigation mesh is from before
  they were there. Bake it again.

**Solution:** [solutions/step-15/](solutions/step-15/)

### Step 16: The clock and the deadline

**Goal:** give the day a clock that ends the run: one hour of the day is
30 seconds of play, from 08:00, the HUD shows the time, and at midnight,
with the letter still undelivered, the lose screen says so and leads back
to the title.

**Nodes and settings:**

1. **The HUD's script.** Right-click `scripts/`, choose **Create New >
   Script...**, name it `hud.gd` (Inherits CanvasLayer) and paste its code
   from below. Open `village.tscn` and drag `hud.gd` onto `Hud`. The
   prompt's code moves into it from `village.gd`.
2. **The clock.** Select `Hud` and add a **PanelContainer** child named
   `Clock`: **Layout > Transform > Position** (6, 6) and **Size** (52, 24),
   **Mouse > Filter** Ignore, and **Theme** `assets/ui/ui_kit.tres`. Inside
   it:

   | Node | Type | Parent | Settings |
   | --- | --- | --- | --- |
   | `Row` | HBoxContainer | `Clock` | **Theme Overrides > Constants > Separation** 2 |
   | `Icon` | TextureRect | `Row` | **Texture:** New AtlasTexture; click it to open it, drag `assets/ui/hud_icons.png` onto **Atlas** and set **Region** to x 0, y 0, w 16, h 16, the clock |
   | `Time` | Label | `Row` | **Text** `08:00`; **Vertical Alignment** Center |

   The pause menu's dim is drawn over the 2D view too. To see the HUD
   clearly, click the eye beside `PauseMenu` in the Scene dock: the menu
   hides itself when the game starts anyway, so it makes no difference to
   the game.
3. **A jingle and the end screen.** Add an **AudioStreamPlayer** child of
   `Village` named `LoseSound`: **Stream** `assets/audio/sfx_lose.wav`,
   **Bus** `SFX`, and under **Node > Process**, **Mode** **Always**. Then
   drag `shell/end_screen.tscn` onto `Village`; it is named `EndScreen`.
   Click its eye too, for the same reason. Save.

**Code:** replace `scripts/game.gd` with this. `Game` keeps the clock:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the time of day, how
## many times a guard has caught the messenger, the letters delivered, and
## the safe spot where Continue puts the messenger. It also keeps the clock:
## the village moves it on while it plays, and every hour it tells whoever
## listens. An autoload, reached as Game.

## The clock reached a new hour: 9 at nine o'clock, 24 at midnight.
signal hour_changed(hour: int)

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The hour a run starts at: eight in the morning.
const START_HOUR := 8.0
## The hour the clock stops at, and the run is lost: midnight.
const MIDNIGHT := 24.0
## Real seconds in one hour of the game's day: from 08:00, midnight comes
## after 8 minutes.
const HOUR_SECONDS := 30.0


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: eight in the morning, never caught, every letter still in the
	# satchel, at the inn.
	Saves.defaults = {"hour": START_HOUR, "caught": 0, "letters": [], "spot": "Inn"}


## The time of day in hours: 19.5 is half past seven in the evening.
func hour() -> float:
	return float(Saves.state.get("hour", START_HOUR))


func set_hour(value: float) -> void:
	Saves.state["hour"] = value


## Moves the clock on by some real seconds, never past midnight, and fires
## hour_changed when that reaches a new hour.
func pass_time(seconds: float) -> void:
	var before := floori(hour())
	set_hour(minf(hour() + seconds / HOUR_SECONDS, MIDNIGHT))
	var now := floori(hour())
	if now != before:
		hour_changed.emit(now)


## How many times a guard has caught the messenger.
func caught() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("caught", 0))


func add_catch() -> void:
	Saves.state["caught"] = caught() + 1


## The people who have had their letter, by name: "baker".
func letters() -> Array[String]:
	var out: Array[String] = []
	for recipient: Variant in Saves.state.get("letters", []):
		out.append(str(recipient))
	return out


## Records that a person has had their letter.
func deliver(recipient: String) -> void:
	var delivered := letters()
	if recipient not in delivered:
		delivered.append(recipient)
	Saves.state["letters"] = delivered


## The safe spot Continue puts the messenger at, by its marker's name: Inn.
func spot() -> StringName:
	return StringName(str(Saves.state.get("spot", "Inn")))


func set_spot(spot_name: StringName) -> void:
	Saves.state["spot"] = String(spot_name)


## The time as a clock shows it: 19.5 is "19:30".
func clock_text(hours: float) -> String:
	var whole := floori(hours)
	var minutes := floori((hours - whole) * 60.0 + 0.001)
	return "%02d:%02d" % [whole % 24, minutes]
```

`scripts/hud.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The village's HUD: the time at the top left and, at the bottom right, what
## interact does where the messenger stands.

@onready var _time: Label = $Clock/Row/Time
@onready var _prompt: PanelContainer = $Prompt
@onready var _hide_hint: PromptHint = $Prompt/Hide
@onready var _out_hint: PromptHint = $Prompt/ComeOut


## Shows the time of day, in hours: 19.5 shows "19:30".
func show_time(hours: float) -> void:
	_time.text = Game.clock_text(hours)


## Shows what interact does, "Hide" or "Come out", or no prompt for "".
func show_prompt(text: String) -> void:
	_prompt.visible = text != ""
	_hide_hint.visible = text == "Hide"
	_out_hint.visible = text == "Come out"
```

Replace `scripts/village.gd` with this, which runs the clock and ends the
run at midnight:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The village: the scene the game plays in. It holds the map, the messenger,
## a guard and their patrol route, the camera, the HUD and the menus. The
## messenger starts at the run's safe spot, and a save records the safe spot
## nearest to them. While the village plays, the clock runs; at midnight the
## run is lost. A guard who catches the messenger sends them back to the inn.

## How long the end's jingle plays before the end screen opens, in seconds.
const END_WAIT := 1.5

@onready var _messenger: Messenger = $Messenger
@onready var _rig: Node3D = $CameraRig
@onready var _guard: Guard = $Guard
@onready var _hud: Hud = $Hud
@onready var _lose_sound: AudioStreamPlayer = $LoseSound
@onready var _end_screen: EndScreen = $EndScreen


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	Game.hour_changed.connect(_on_hour_changed)
	_guard.caught.connect(_on_caught)
	_messenger.prompt_changed.connect(_hud.show_prompt)
	_hud.show_time(Game.hour())
	var spot := _find_spot(Game.spot())
	if spot != null:
		_messenger.global_position = spot.global_position
		_rig.global_position = spot.global_position
	print("NPC AI ready: slot %d, %s, caught %d, %d letters delivered, at the %s" % [
			Saves.slot, Game.clock_text(Game.hour()), Game.caught(), Game.letters().size(),
			Game.spot()])


# The clock runs while the village does: paused, neither moves.
func _process(delta: float) -> void:
	Game.pass_time(delta)
	_hud.show_time(Game.hour())


# The safe spot with this name: a Marker3D in the safe_spots group.
func _find_spot(spot_name: StringName) -> Node3D:
	for spot: Node3D in get_tree().get_nodes_in_group(&"safe_spots"):
		if spot.name == spot_name:
			return spot
	return null


# Just before a save: the safe spot nearest the messenger is where Continue
# will put them.
func _on_saving() -> void:
	var nearest: Node3D = null
	var best := INF
	for spot: Node3D in get_tree().get_nodes_in_group(&"safe_spots"):
		var distance := spot.global_position.distance_to(_messenger.global_position)
		if distance < best:
			best = distance
			nearest = spot
	if nearest != null:
		Game.set_spot(nearest.name)


# Midnight, and the letter is still in the satchel: the run is lost.
func _on_hour_changed(hour: int) -> void:
	if hour >= Game.MIDNIGHT:
		_end_run(_lose_sound, "Midnight", "The surprise is spoiled.")


# Ends the run: everything stops, a jingle plays, then the end screen, which
# leads back to the title.
func _end_run(jingle: AudioStreamPlayer, heading: String, message: String) -> void:
	# Paused, the guards, the messenger, the clock and the music all stand
	# still, and the pause menu stays shut, so a run that is over can't be
	# saved. The jingle's Process Mode is Always, so it plays all the same,
	# and a timer from create_timer() runs while paused too.
	get_tree().paused = true
	jingle.play()
	await get_tree().create_timer(END_WAIT).timeout
	_end_screen.open(heading, message)


# A guard caught the messenger: for now, back to the inn. Step 17 makes a
# catch cost an hour.
func _on_caught(_body: Node3D) -> void:
	Toast.show_message("Caught! Back to the inn.")
	var inn := _find_spot(&"Inn")
	_messenger.global_position = inn.global_position
	_rig.global_position = inn.global_position
```

**Why it works:** the hour was already in the save data, so the clock
needs no new save code: `pass_time()` moves that hour on, Pause > Save
writes it, and Continue reads it back. The village calls `pass_time()`
from `_process()`, so the clock runs only while the village plays, and
stops with everything else when the game pauses; `Game` sends
`hour_changed` to whoever listens, and the village listens for midnight.
Ending the run pauses the whole game at once, the guards, the messenger,
the music and the pause menu with it, while the jingle, its Process Mode
Always, and the timer from `create_timer()` run on to open the end screen.

**Screenshot:** ![village.tscn in the 2D view: the clock panel at the top left, the clock icon and 08:00; Hud, Clock, Row, Icon and Time are boxed in the Scene dock, and the Inspector shows Icon's AtlasTexture with its Region (0, 0, 16, 16) boxed](../../docs/img/08/step-16.png)

The jingle and the end screen:

![village.tscn with LoseSound selected: LoseSound and EndScreen are boxed in the Scene dock, and in the Inspector LoseSound's Stream (sfx_lose), Bus (SFX) and Process Mode (Always) are boxed](../../docs/img/08/step-16-end.png)

**Checkpoint:** press **F5** and start a **New Game**. The clock at the
top left reads 08:00 and goes on two minutes every second. Pause: it
stops. Choose **Save** at, say, 08:20, then **Return to Title** and
**Continue**: the clock reads 08:20 again. Midnight is eight minutes away;
to see it sooner, set `HOUR_SECONDS` in `game.gd` to `1.0` for a moment,
so the day takes 16 seconds. At midnight the clock reads 00:00, everything
stops, the jingle plays, and the end screen says "Midnight" and "The
surprise is spoiled."; pause does nothing now, and **Title** goes back to
the title screen. Set `HOUR_SECONDS` back to `30.0`.

![The game ten minutes into the day: the clock at the top left reads 08:10, the messenger on the market square](../../docs/img/08/step-16-game.png)

![Midnight: the village dimmed behind the end screen, which says Midnight and The surprise is spoiled. above a Title button; the clock reads 00:00](../../docs/img/08/step-16-game-lose.png)

**If it goes wrong:**

- *At midnight the end screen opens, but no jingle plays.* `LoseSound`'s
  **Process > Mode** isn't Always: it pauses with the rest of the game,
  before it has played a note.
- *The Debugger stops in `show_time()` with `Invalid assignment of
  property or key 'text' with value of type 'String' on a base object of
  type 'null instance'.`* The label isn't where `hud.gd` looks for it: the
  nodes must be `Hud > Clock > Row > Time`, named exactly so.

**Solution:** [solutions/step-16/](solutions/step-16/)

### Step 17: Caught, a letter and the win

**Goal:** make a catch cost an hour and give the messenger a letter to
deliver. Caught, the messenger stands still while a jingle plays, the
screen goes black, and it clears on them back at the inn, the clock an
hour on and the catch counted. The letter goes to the baker's door, and
delivering it wins.

**Nodes and settings:**

1. **The recipient's script.** Right-click `scripts/`, choose **Create
   New > Script...**, name it `recipient.gd` (Inherits Marker3D) and paste
   its code from below. Replace `events.gd`, `game.gd`, `messenger.gd`,
   `hud.gd` and `village.gd` with their code from below too: the HUD's new
   settings appear in the Inspector only once `hud.gd` has them.
2. **The baker's door.** Open `village.tscn` and add a **Marker3D** child
   of `Village` named `BakerDoor`, at **Position** (−9, 0, −4): just
   outside the door of the baker's house, which faces the square from the
   west. Drag `recipient.gd` onto it; its **Person** is already `baker`. In
   the **Groups** tab, click **+**, type `recipients` and click **OK**.
3. **The fade.** Select `Hud` and add a **ColorRect** child named `Fade`.
   Drag it up to be `Hud`'s first child, so it is drawn under the panels.
   In the toolbar's anchor menu pick **Full Rect**; set **Color** to black
   with its **A** at 0, so it starts clear, and **Mouse > Filter** to
   Ignore.
4. **The status panel.** Add a **PanelContainer** child of `Hud` named
   `Status`. In the anchor menu pick **Top Right**, then set **Layout >
   Transform > Position** (264, 6) and **Size** (50, 24), **Mouse >
   Filter** Ignore and **Theme** `assets/ui/ui_kit.tres`. Inside it:

   | Node | Type | Parent | Settings |
   | --- | --- | --- | --- |
   | `Row` | HBoxContainer | `Status` | **Theme Overrides > Constants > Separation** 2 |
   | `Letter` | TextureRect | `Row` | **Texture:** New AtlasTexture of `hud_icons.png`, **Region** (48, 0, 16, 16), the letter |
   | `Caught` | TextureRect | `Row` | **Texture:** New AtlasTexture of `hud_icons.png`, **Region** (80, 0, 16, 16), the manacles |
   | `Catches` | Label | `Row` | **Text** `0`; **Vertical Alignment** Center |

   Then select `Hud`. Under **Hud** in the Inspector, give **Letter Icon**
   a New AtlasTexture of `hud_icons.png` at **Region** (48, 0, 16, 16), and
   **Letter Done Icon** one at (64, 0, 16, 16), the letter with a tick.
5. **A third prompt.** Drag `shell/prompt_hint.tscn` onto `Prompt` once
   more: `Deliver`, with **Text** `Deliver` and **Visible** unticked.
6. **Two jingles.** Add two **AudioStreamPlayer** children of `Village`:
   `CaughtSound`, with **Stream** `assets/audio/sfx_caught.wav` and **Bus**
   `SFX`; and `WinSound`, with `sfx_win.wav`, **Bus** `SFX` and **Node >
   Process > Mode** Always, as `LoseSound` has. Save.

**Code:** `scripts/events.gd`, with a second signal:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## The event bus, as in game 07: signals that any node may emit and any node
## may connect to, so the one who makes a noise and the ones who hear it
## needn't know of each other. An autoload, reached as Events.
##
## The bus emits none of its signals itself; others do. As in game 07, each
## one's @warning_ignore tells the editor that is meant.

## A noise at a place, heard by every guard within `radius` metres of it.
@warning_ignore("unused_signal")
signal noise_made(at: Vector3, radius: float)
## The messenger has handed a letter to the person it is for: "baker".
@warning_ignore("unused_signal")
signal letter_delivered(person: String)
```

`scripts/game.gd`, which now knows who the letters are for:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the time of day, how
## many times a guard has caught the messenger, the letters delivered, and
## the safe spot where Continue puts the messenger. It also keeps the clock:
## the village moves it on while it plays, and every hour it tells whoever
## listens. An autoload, reached as Game.

## The clock reached a new hour: 9 at nine o'clock, 24 at midnight.
signal hour_changed(hour: int)

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The hour a run starts at: eight in the morning.
const START_HOUR := 8.0
## The hour the clock stops at, and the run is lost: midnight.
const MIDNIGHT := 24.0
## Real seconds in one hour of the game's day: from 08:00, midnight comes
## after 8 minutes.
const HOUR_SECONDS := 30.0
## Who the satchel holds letters for. Delivering them all wins.
const RECIPIENTS: Array[String] = ["baker"]


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: eight in the morning, never caught, every letter still in the
	# satchel, at the inn.
	Saves.defaults = {"hour": START_HOUR, "caught": 0, "letters": [], "spot": "Inn"}


## The time of day in hours: 19.5 is half past seven in the evening.
func hour() -> float:
	return float(Saves.state.get("hour", START_HOUR))


func set_hour(value: float) -> void:
	Saves.state["hour"] = value


## Moves the clock on by some real seconds, never past midnight, and fires
## hour_changed when that reaches a new hour.
func pass_time(seconds: float) -> void:
	var before := floori(hour())
	set_hour(minf(hour() + seconds / HOUR_SECONDS, MIDNIGHT))
	var now := floori(hour())
	if now != before:
		hour_changed.emit(now)


## How many times a guard has caught the messenger.
func caught() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("caught", 0))


func add_catch() -> void:
	Saves.state["caught"] = caught() + 1


## The people who have had their letter, by name: "baker".
func letters() -> Array[String]:
	var out: Array[String] = []
	for recipient: Variant in Saves.state.get("letters", []):
		out.append(str(recipient))
	return out


## Records that a person has had their letter.
func deliver(recipient: String) -> void:
	var delivered := letters()
	if recipient not in delivered:
		delivered.append(recipient)
	Saves.state["letters"] = delivered


## Whether every letter in the satchel has been delivered.
func all_delivered() -> bool:
	var delivered := letters()
	for recipient in RECIPIENTS:
		if recipient not in delivered:
			return false
	return true


## The safe spot Continue puts the messenger at, by its marker's name: Inn.
func spot() -> StringName:
	return StringName(str(Saves.state.get("spot", "Inn")))


func set_spot(spot_name: StringName) -> void:
	Saves.state["spot"] = String(spot_name)


## The time as a clock shows it: 19.5 is "19:30".
func clock_text(hours: float) -> String:
	var whole := floori(hours)
	var minutes := floori((hours - whole) * 60.0 + 0.001)
	return "%02d:%02d" % [whole % 24, minutes]
```

`scripts/recipient.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Recipient
extends Marker3D
## Where a letter is delivered: for now, the door of the person it is for.
## In the group recipients, so the messenger finds it; within reach, interact
## hands the letter over.

## Who the letter is for, as Game records it: "baker".
@export var person := "baker"
```

`scripts/messenger.gd`, which delivers before it hides, and can be held
still:

```gdscript
# SPDX-License-Identifier: MIT
class_name Messenger
extends CharacterBody3D
## The messenger, the player's character. They walk the way the stick or keys
## point, as the camera sees it: up walks away from the camera, whichever way
## it looks. Holding run makes them run, and running is loud: every running
## footstep is a noise on the event bus. Next to someone waiting for a
## letter, interact delivers it; next to a haystack or a barrel, it hides
## them in it, and interact again brings them out.

## Says what interact does where the messenger is now: "Deliver", "Hide",
## "Come out", or "" for nothing.
signal prompt_changed(text: String)

## How far apart footsteps are, walking and running, in metres.
const WALK_STRIDE := 0.8
const RUN_STRIDE := 1.25

## Walking and running speed, in metres a second.
@export var walk_speed := 2.5
@export var run_speed := 5.0
## How far away a guard hears a running footstep, in metres.
@export var run_noise := 8.0
## How near a recipient, or the middle of a hiding spot, the messenger must
## be to deliver or hide, in metres.
@export var reach := 1.8

## The hiding spot the messenger is in, or null.
var hiding_in: HidingSpot = null
## Whether something holds the messenger still, such as a catch: then they
## neither walk nor answer interact.
var held := false

# Metres walked since the last footstep.
var _stride := 0.0
# Where the messenger stood before hiding, to come out there.
var _came_from := Vector3.ZERO
# What the prompt says now.
var _prompt := ""

@onready var _doll: Doll = $Doll
@onready var _step: AudioStreamPlayer3D = $Step
@onready var _step_run: AudioStreamPlayer3D = $StepRun


func _unhandled_input(event: InputEvent) -> void:
	if held or not event.is_action_pressed(&"interact"):
		return
	var recipient := recipient_in_reach()
	var spot := spot_in_reach()
	if hiding_in != null:
		come_out()
	elif recipient != null:
		deliver(recipient)
	elif spot != null:
		hide_in(spot)
	else:
		return
	get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	if hiding_in == null and not held:
		_walk(delta)
	_show_prompt()


## Holds the messenger still, standing, or lets them go again.
func hold(still: bool) -> void:
	held = still
	velocity = Vector3.ZERO
	_doll.action = "idle"


## The nearest recipient within reach whose letter is still in the satchel,
## or null.
func recipient_in_reach() -> Recipient:
	var nearest: Recipient = null
	var best := reach
	for recipient: Recipient in get_tree().get_nodes_in_group(&"recipients"):
		var distance := _flat_distance(recipient.global_position)
		if recipient.person not in Game.letters() and distance <= best:
			best = distance
			nearest = recipient
	return nearest


## Hands a recipient their letter, facing them, and says so on the event bus.
func deliver(recipient: Recipient) -> void:
	_doll.heading = recipient.global_position - global_position
	Events.letter_delivered.emit(recipient.person)
	# The letter is out of the satchel now, so the prompt changes at once: the
	# last letter pauses the game before another physics frame comes.
	_show_prompt()


## The nearest empty hiding spot within reach, or null.
func spot_in_reach() -> HidingSpot:
	var nearest: HidingSpot = null
	var best := reach
	for spot: HidingSpot in get_tree().get_nodes_in_group(&"hiding_spots"):
		var distance := _flat_distance(spot.global_position)
		if spot.occupant == null and distance <= best:
			best = distance
			nearest = spot
	return nearest


## Climbs into a hiding spot. Inside, the messenger is invisible and on no
## physics layer, so no guard's sight finds them.
func hide_in(spot: HidingSpot) -> void:
	hiding_in = spot
	spot.occupant = self
	spot.rustle()
	_came_from = global_position
	velocity = Vector3.ZERO
	visible = false
	collision_layer = 0
	# The camera follows the messenger, so it looks at the hiding spot.
	global_position = spot.global_position


## Climbs out again, where they climbed in.
func come_out() -> void:
	hiding_in.occupant = null
	hiding_in.rustle()
	hiding_in = null
	global_position = _came_from
	visible = true
	collision_layer = 2


func _walk(delta: float) -> void:
	var input := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	var direction := _from_camera(input)
	var running := Input.is_action_pressed(&"run")
	var speed := run_speed if running else walk_speed
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * delta
	move_and_slide()
	if direction.is_zero_approx():
		_doll.action = "idle"
		_stride = 0.0
	else:
		_doll.action = "run" if running else "walk"
		_doll.heading = direction
		_footsteps(delta, running)


# Counts the metres walked and plays a footstep every stride. A running
# footstep is also a noise, for the guards to hear.
func _footsteps(delta: float, running: bool) -> void:
	_stride += Vector2(velocity.x, velocity.z).length() * delta
	if _stride < (RUN_STRIDE if running else WALK_STRIDE):
		return
	_stride = 0.0
	if running:
		_step_run.play()
		Events.noise_made.emit(global_position, run_noise)
	else:
		_step.play()


# Tells the HUD when what interact would do changes.
func _show_prompt() -> void:
	var text := _what_interact_does()
	if text != _prompt:
		_prompt = text
		prompt_changed.emit(text)


# What interact would do now, in the order _unhandled_input() tries.
func _what_interact_does() -> String:
	if held:
		return ""
	if hiding_in != null:
		return "Come out"
	if recipient_in_reach() != null:
		return "Deliver"
	if spot_in_reach() != null:
		return "Hide"
	return ""


# How far a point is from the messenger, measured on the ground.
func _flat_distance(to: Vector3) -> float:
	return Vector2(to.x - global_position.x, to.z - global_position.z).length()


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

`scripts/hud.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The village's HUD: the time at the top left; at the top right the letter,
## in the satchel or delivered, and how many times a guard has caught the
## messenger; at the bottom right, what interact does where the messenger
## stands. Under them all, a black Fade can darken the whole village.

## How long the screen takes to go black, or to clear, in seconds.
const FADE_TIME := 0.4

## The letter's icon while it is in the satchel, and once it is delivered.
@export var letter_icon: Texture2D
@export var letter_done_icon: Texture2D

@onready var _fade: ColorRect = $Fade
@onready var _time: Label = $Clock/Row/Time
@onready var _letter: TextureRect = $Status/Row/Letter
@onready var _catches: Label = $Status/Row/Catches
@onready var _prompt: PanelContainer = $Prompt
@onready var _deliver_hint: PromptHint = $Prompt/Deliver
@onready var _hide_hint: PromptHint = $Prompt/Hide
@onready var _out_hint: PromptHint = $Prompt/ComeOut


## Shows the time of day, in hours: 19.5 shows "19:30".
func show_time(hours: float) -> void:
	_time.text = Game.clock_text(hours)


## Shows the letter as still in the satchel, or as delivered.
func show_letter(delivered: bool) -> void:
	_letter.texture = letter_done_icon if delivered else letter_icon


## Shows how many times a guard has caught the messenger.
func show_catches(count: int) -> void:
	_catches.text = str(count)


## Shows what interact does, "Deliver", "Hide" or "Come out", or no prompt
## for "".
func show_prompt(text: String) -> void:
	_prompt.visible = text != ""
	_deliver_hint.visible = text == "Deliver"
	_hide_hint.visible = text == "Hide"
	_out_hint.visible = text == "Come out"


## Turns the screen black, or clears it again. Await it to wait until it has.
func fade(to_black: bool) -> void:
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", 1.0 if to_black else 0.0, FADE_TIME)
	await tween.finished
```

`scripts/village.gd`, where the catch and the win play out:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The village: the scene the game plays in. It holds the map, the messenger,
## a guard and their patrol route, the camera, the HUD and the menus. The
## messenger starts at the run's safe spot, and a save records the safe spot
## nearest to them. While the village plays, the clock runs; at midnight the
## run is lost. A guard who catches the messenger sends them back to the inn,
## an hour later. Delivering the letter wins.

## How long the end's jingle plays before the end screen opens, in seconds.
const END_WAIT := 1.5
## How long a catch's jingle plays before the screen goes black, in seconds.
const CATCH_WAIT := 1.0

@onready var _messenger: Messenger = $Messenger
@onready var _rig: Node3D = $CameraRig
@onready var _guard: Guard = $Guard
@onready var _hud: Hud = $Hud
@onready var _caught_sound: AudioStreamPlayer = $CaughtSound
@onready var _lose_sound: AudioStreamPlayer = $LoseSound
@onready var _win_sound: AudioStreamPlayer = $WinSound
@onready var _end_screen: EndScreen = $EndScreen


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	Game.hour_changed.connect(_on_hour_changed)
	Events.letter_delivered.connect(_on_letter_delivered)
	_guard.caught.connect(_on_caught)
	_messenger.prompt_changed.connect(_hud.show_prompt)
	_hud.show_time(Game.hour())
	_hud.show_letter(Game.all_delivered())
	_hud.show_catches(Game.caught())
	var spot := _find_spot(Game.spot())
	if spot != null:
		_messenger.global_position = spot.global_position
		_rig.global_position = spot.global_position
	print("NPC AI ready: slot %d, %s, caught %d, %d letters delivered, at the %s" % [
			Saves.slot, Game.clock_text(Game.hour()), Game.caught(), Game.letters().size(),
			Game.spot()])


# The clock runs while the village does: paused, neither moves.
func _process(delta: float) -> void:
	Game.pass_time(delta)
	_hud.show_time(Game.hour())


# The safe spot with this name: a Marker3D in the safe_spots group.
func _find_spot(spot_name: StringName) -> Node3D:
	for spot: Node3D in get_tree().get_nodes_in_group(&"safe_spots"):
		if spot.name == spot_name:
			return spot
	return null


# Just before a save: the safe spot nearest the messenger is where Continue
# will put them.
func _on_saving() -> void:
	var nearest: Node3D = null
	var best := INF
	for spot: Node3D in get_tree().get_nodes_in_group(&"safe_spots"):
		var distance := spot.global_position.distance_to(_messenger.global_position)
		if distance < best:
			best = distance
			nearest = spot
	if nearest != null:
		Game.set_spot(nearest.name)


# Midnight, and the letter is still in the satchel: the run is lost.
func _on_hour_changed(hour: int) -> void:
	if hour >= Game.MIDNIGHT:
		_end_run(_lose_sound, "Midnight", "The surprise is spoiled.")


# The messenger handed over a letter. With every letter delivered, the run is
# won.
func _on_letter_delivered(person: String) -> void:
	Game.deliver(person)
	_hud.show_letter(Game.all_delivered())
	if Game.all_delivered():
		_end_run(_win_sound, "Delivered", "The baker has the invitation, and the surprise is safe.")


# Ends the run: everything stops, a jingle plays, then the end screen, which
# leads back to the title.
func _end_run(jingle: AudioStreamPlayer, heading: String, message: String) -> void:
	# Paused, the guards, the messenger, the clock and the music all stand
	# still, and the pause menu stays shut, so a run that is over can't be
	# saved. The jingle's Process Mode is Always, so it plays all the same,
	# and a timer from create_timer() runs while paused too.
	get_tree().paused = true
	jingle.play()
	await get_tree().create_timer(END_WAIT).timeout
	_end_screen.open(heading, message)


# A guard caught the messenger. It costs an hour, and past 23:00 that hour is
# midnight, which ends the run. Otherwise the messenger stands still while the
# jingle plays, the screen goes black, and it clears on them back at the inn.
func _on_caught(_body: Node3D) -> void:
	Game.add_catch()
	_hud.show_catches(Game.caught())
	Game.pass_time(Game.HOUR_SECONDS)
	if Game.hour() >= Game.MIDNIGHT:
		return
	_messenger.hold(true)
	_caught_sound.play()
	# This timer pauses with the game, as the HUD's fade does.
	await get_tree().create_timer(CATCH_WAIT, false).timeout
	await _hud.fade(true)
	var inn := _find_spot(&"Inn")
	_messenger.global_position = inn.global_position
	_rig.global_position = inn.global_position
	await _hud.fade(false)
	_messenger.hold(false)
```

**Why it works:** the messenger doesn't know who cares about a delivery: it
emits `letter_delivered` on the bus, and the village, listening, records
the letter, updates the HUD and wins once every name in `RECIPIENTS` has
had one. The catch is one function that plays out over two seconds: each
`await` hands the frame back to the game until a timer runs out or the
HUD's tween has finished, so the clock and the guard go on as usual while
the messenger, held, stands still. The hour is taken first, through
`pass_time()`, so a catch after 23:00 reaches midnight by the same
`hour_changed` as the clock does, and the run ends there instead of fading.

**Screenshot:** ![village.tscn in the 2D view with Hud selected: the status panel at the top right shows a letter, the manacles and 0; Fade, Status, Row, Letter, Caught and Catches are boxed in the Scene dock, and the Inspector's Letter Icon and Letter Done Icon, a letter and a letter with a tick, are boxed](../../docs/img/08/step-17.png)

The baker's door:

![village.tscn with BakerDoor selected: its gizmo stands by the door of the baker's house at the west edge of the square, its row is boxed in the Scene dock, and the Inspector's Person, baker, is boxed](../../docs/img/08/step-17-door.png)

The two jingles:

![village.tscn with WinSound selected: CaughtSound and WinSound are boxed in the Scene dock, and the Inspector's Stream (sfx_win), Bus (SFX) and Process Mode (Always) are boxed](../../docs/img/08/step-17-sounds.png)

**Checkpoint:** press **F5** and start a **New Game**. At the top right the
HUD shows the letter, the manacles and 0. Walk into the guard's sight and
let them catch you: you stop where you are, the jingle plays, the screen
goes black, and it clears on you at the inn, with the clock an hour on and
the count at 1. Then walk to the baker's house, on the west side of the
square, and stand by its door: the prompt says Deliver. Press interact
(**Space**, or the bottom face button): the letter on the HUD gets its
tick, the win jingle plays and the end screen says "Delivered".

![The game at the baker's house, the camera turned a quarter to face its door: the messenger stands beside the door, the prompt "Space Deliver" at the bottom right, the clock at 08:01 and the status panel showing the letter and 0](../../docs/img/08/step-17-game.png)

![A catch, seen with the camera turned a quarter: the guard, with "!" over the helmet, stands beside the messenger as the village darkens; the clock already reads 09:09 and the count 1](../../docs/img/08/step-17-game-caught.png)

![The win: the village dimmed behind the end screen, which says Delivered and The baker has the invitation, and the surprise is safe. above a Title button; the HUD's letter has its tick](../../docs/img/08/step-17-game-win.png)

**If it goes wrong:**

- *By the baker's door there is no Deliver prompt.* `BakerDoor` isn't in
  the group `recipients`, or it is too far from where you stand: check its
  Groups tab and its **Position**, (−9, 0, −4).
- *Once the letter is delivered, the HUD's letter disappears.* `Hud`'s
  **Letter Done Icon** is empty: give it the AtlasTexture at (64, 0, 16,
  16).

**Solution:** [solutions/step-17/](solutions/step-17/)

## Part 3: a living village

Part 3 fills the village with life: the light follows the clock from morning
to midnight, lamps and windows light up at dusk, villagers walk their daily
rounds and step round each other, and a small behavior tree lets them react
to what they see. Then the letters go to three people who are where their
day takes them, and a debug overlay shows what every character is thinking.

### Step 18: Day and night

**Goal:** light the village by the clock: the sun rises in the east, climbs
high in the south and sets in the west, turning orange at dusk, then a dim
blue moon takes its place; the sky darkens with it, and a bell rings every
hour.

**Nodes and settings:**

1. **The map's script.** Right-click `scripts/`, choose **Create New >
   Script...**, name it `map.gd` (Inherits Node3D) and paste its code from
   below. Open `map.tscn` and drag `map.gd` onto its root, `Map`. Replace
   `game.gd`, `backdrop.gd`, `hud.gd` and `village.gd` with their code from
   below too.
2. **The sky on the HUD.** Open `village.tscn`. Select `Hud > Clock > Row`
   and add a **TextureRect** child named `Sky`, below `Time`, with
   **Texture** a New AtlasTexture of `assets/ui/hud_icons.png` at **Region**
   (16, 0, 16, 16): the sun. Select `Clock` and set its **Size** to (70,
   24), to fit the icon. Then select `Hud`. Under **Hud** in the Inspector,
   give **Sun Icon** a New AtlasTexture of `hud_icons.png` at **Region**
   (16, 0, 16, 16), and **Moon Icon** one at (32, 0, 16, 16).
3. **The bell.** Add an **AudioStreamPlayer** child of `Village` named
   `Bell`, with **Stream** `assets/audio/sfx_bell.wav` and **Bus** `SFX`.
   Save.

**Code:** `scripts/map.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Map
extends Node3D
## The village's ground, buildings and light, used by the village and by the
## title's backdrop. show_hour() lights it for a time of day: the sun crosses
## the sky from sunrise to sunset, then the moon does, and the light and the
## sky change colour with the hour.

## How high the sun and the moon climb, in degrees above the horizon.
const HIGHEST := 60.0
## The light's colour through the day, by hour. Its brightness is in the
## colour: it is dark at sunset, as the moon takes the sun's place on the
## other side of the sky, and again at sunrise, so the swap is never seen.
const LIGHT_COLORS: Dictionary[float, Color] = {
	0.0: Color(0.35, 0.42, 0.6),
	6.0: Color(0.15, 0.13, 0.18),
	7.0: Color(1.0, 0.65, 0.4),
	9.0: Color(1.0, 0.95, 0.85),
	18.0: Color(1.0, 0.92, 0.8),
	19.25: Color(1.0, 0.55, 0.3),
	20.0: Color(0.15, 0.13, 0.18),
	21.0: Color(0.35, 0.42, 0.6),
}
## The sky's colour overhead through the day, by hour.
const SKY_COLORS: Dictionary[float, Color] = {
	0.0: Color(0.04, 0.06, 0.14),
	6.0: Color(0.1, 0.1, 0.2),
	7.0: Color(0.45, 0.5, 0.68),
	9.0: Color(0.385, 0.454, 0.55),
	18.0: Color(0.385, 0.454, 0.55),
	19.25: Color(0.33, 0.33, 0.52),
	20.0: Color(0.12, 0.12, 0.25),
	21.0: Color(0.04, 0.06, 0.14),
}

var _light_colors := _gradient(LIGHT_COLORS)
var _sky_colors := _gradient(SKY_COLORS)
# The hour the light was last set for.
var _shown := -1.0

@onready var _sun: DirectionalLight3D = $Sun
@onready var _sky := ($Environment as WorldEnvironment).environment.sky.sky_material \
		as ProceduralSkyMaterial


## Lights the village for a time of day, in hours: 19.5 is dusk. Godot works
## out the sky's light again whenever it changes, so the light changes once a
## game minute rather than every frame.
func show_hour(hour: float) -> void:
	if absf(hour - _shown) < 1.0 / 60.0:
		return
	_shown = hour
	var at := fposmod(hour, 24.0)
	var light := _light_colors.sample(at / 24.0)
	var sky := _sky_colors.sample(at / 24.0)
	_sun.light_color = light
	_sun.rotation_degrees = _light_angle(at)
	_sky.sky_top_color = sky
	# The horizon glows with the light's colour: orange at dawn and dusk.
	_sky.sky_horizon_color = sky.lerp(light, 0.5)


# Which way the light shines at an hour: by day from the sun, by night from
# the moon, each rising in the east and setting in the west.
func _light_angle(hour: float) -> Vector3:
	# 0 as the sun or the moon rises, 1 as it sets.
	var across: float
	if Game.is_day(hour):
		across = inverse_lerp(Game.SUNRISE, Game.SUNSET, hour)
	else:
		var night_hour := hour if hour >= Game.SUNSET else hour + 24.0
		across = inverse_lerp(Game.SUNSET, Game.SUNRISE + 24.0, night_hour)
	# A light shines along its -Z: tipped down by how high it stands, and
	# turned from shining west, risen in the east, through north to east.
	return Vector3(-HIGHEST * sin(PI * across), lerpf(90.0, -90.0, across), 0.0)


# A Gradient over a day, from colours by hour: hour 0 at offset 0, 24 at 1.
static func _gradient(colors: Dictionary[float, Color]) -> Gradient:
	var gradient := Gradient.new()
	var offsets := PackedFloat32Array()
	for hour in colors:
		offsets.append(hour / 24.0)
	gradient.offsets = offsets
	gradient.colors = PackedColorArray(colors.values())
	return gradient
```

`scripts/game.gd`, which now knows when the sun is up:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the time of day, how
## many times a guard has caught the messenger, the letters delivered, and
## the safe spot where Continue puts the messenger. It also keeps the clock:
## the village moves it on while it plays, and every hour it tells whoever
## listens. An autoload, reached as Game.

## The clock reached a new hour: 9 at nine o'clock, 24 at midnight.
signal hour_changed(hour: int)

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The hour a run starts at: eight in the morning.
const START_HOUR := 8.0
## The hour the clock stops at, and the run is lost: midnight.
const MIDNIGHT := 24.0
## Real seconds in one hour of the game's day: from 08:00, midnight comes
## after 8 minutes.
const HOUR_SECONDS := 30.0
## Who the satchel holds letters for. Delivering them all wins.
const RECIPIENTS: Array[String] = ["baker"]
## The hours the sun rises and sets. In between, it is day.
const SUNRISE := 6.0
const SUNSET := 20.0


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: eight in the morning, never caught, every letter still in the
	# satchel, at the inn.
	Saves.defaults = {"hour": START_HOUR, "caught": 0, "letters": [], "spot": "Inn"}


## The time of day in hours: 19.5 is half past seven in the evening.
func hour() -> float:
	return float(Saves.state.get("hour", START_HOUR))


func set_hour(value: float) -> void:
	Saves.state["hour"] = value


## Whether the sun is up at a time of day, in hours.
func is_day(hours: float) -> bool:
	var time := fposmod(hours, 24.0)
	return time >= SUNRISE and time < SUNSET


## Moves the clock on by some real seconds, never past midnight, and fires
## hour_changed when that reaches a new hour.
func pass_time(seconds: float) -> void:
	var before := floori(hour())
	set_hour(minf(hour() + seconds / HOUR_SECONDS, MIDNIGHT))
	var now := floori(hour())
	if now != before:
		hour_changed.emit(now)


## How many times a guard has caught the messenger.
func caught() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("caught", 0))


func add_catch() -> void:
	Saves.state["caught"] = caught() + 1


## The people who have had their letter, by name: "baker".
func letters() -> Array[String]:
	var out: Array[String] = []
	for recipient: Variant in Saves.state.get("letters", []):
		out.append(str(recipient))
	return out


## Records that a person has had their letter.
func deliver(recipient: String) -> void:
	var delivered := letters()
	if recipient not in delivered:
		delivered.append(recipient)
	Saves.state["letters"] = delivered


## Whether every letter in the satchel has been delivered.
func all_delivered() -> bool:
	var delivered := letters()
	for recipient in RECIPIENTS:
		if recipient not in delivered:
			return false
	return true


## The safe spot Continue puts the messenger at, by its marker's name: Inn.
func spot() -> StringName:
	return StringName(str(Saves.state.get("spot", "Inn")))


func set_spot(spot_name: StringName) -> void:
	Saves.state["spot"] = String(spot_name)


## The time as a clock shows it: 19.5 is "19:30".
func clock_text(hours: float) -> String:
	var whole := floori(hours)
	var minutes := floori((hours - whole) * 60.0 + 0.001)
	return "%02d:%02d" % [whole % 24, minutes]
```

`scripts/backdrop.gd`, which shows the title's village at dusk:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The village behind the title screen, at dusk, seen from a camera that
## circles it slowly.

## The time of day the title shows: half past seven in the evening.
const DUSK := 19.5

## How fast the camera circles the village, in degrees per second.
@export var turn_speed := 4.0

@onready var _map: Map = $Map
@onready var _pivot: Node3D = $Pivot


func _ready() -> void:
	_map.show_hour(DUSK)


func _process(delta: float) -> void:
	_pivot.rotation_degrees.y += turn_speed * delta
```

`scripts/hud.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The village's HUD: the time, with the sun or the moon, at the top left; at
## the top right the letter, in the satchel or delivered, and how many times a
## guard has caught the messenger; at the bottom right, what interact does
## where the messenger stands. Under them all, a black Fade can darken the
## whole village.

## How long the screen takes to go black, or to clear, in seconds.
const FADE_TIME := 0.4

## The letter's icon while it is in the satchel, and once it is delivered.
@export var letter_icon: Texture2D
@export var letter_done_icon: Texture2D
## The sky's icon by day and by night.
@export var sun_icon: Texture2D
@export var moon_icon: Texture2D

@onready var _fade: ColorRect = $Fade
@onready var _time: Label = $Clock/Row/Time
@onready var _sky: TextureRect = $Clock/Row/Sky
@onready var _letter: TextureRect = $Status/Row/Letter
@onready var _catches: Label = $Status/Row/Catches
@onready var _prompt: PanelContainer = $Prompt
@onready var _deliver_hint: PromptHint = $Prompt/Deliver
@onready var _hide_hint: PromptHint = $Prompt/Hide
@onready var _out_hint: PromptHint = $Prompt/ComeOut


## Shows the time of day, in hours: 19.5 shows "19:30", with the moon.
func show_time(hours: float) -> void:
	_time.text = Game.clock_text(hours)
	_sky.texture = sun_icon if Game.is_day(hours) else moon_icon


## Shows the letter as still in the satchel, or as delivered.
func show_letter(delivered: bool) -> void:
	_letter.texture = letter_done_icon if delivered else letter_icon


## Shows how many times a guard has caught the messenger.
func show_catches(count: int) -> void:
	_catches.text = str(count)


## Shows what interact does, "Deliver", "Hide" or "Come out", or no prompt
## for "".
func show_prompt(text: String) -> void:
	_prompt.visible = text != ""
	_deliver_hint.visible = text == "Deliver"
	_hide_hint.visible = text == "Hide"
	_out_hint.visible = text == "Come out"


## Turns the screen black, or clears it again. Await it to wait until it has.
func fade(to_black: bool) -> void:
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", 1.0 if to_black else 0.0, FADE_TIME)
	await tween.finished
```

`scripts/village.gd`, which lights the map by the clock and rings the bell:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The village: the scene the game plays in. It holds the map, the messenger,
## a guard and their patrol route, the camera, the HUD and the menus. The
## messenger starts at the run's safe spot, and a save records the safe spot
## nearest to them. While the village plays, the clock runs, the light
## follows it and a bell rings each hour; at midnight the run is lost. A guard
## who catches the messenger sends them back to the inn, an hour later.
## Delivering the letter wins.

## How long the end's jingle plays before the end screen opens, in seconds.
const END_WAIT := 1.5
## How long a catch's jingle plays before the screen goes black, in seconds.
const CATCH_WAIT := 1.0

@onready var _map: Map = $Map
@onready var _messenger: Messenger = $Messenger
@onready var _rig: Node3D = $CameraRig
@onready var _guard: Guard = $Guard
@onready var _hud: Hud = $Hud
@onready var _bell: AudioStreamPlayer = $Bell
@onready var _caught_sound: AudioStreamPlayer = $CaughtSound
@onready var _lose_sound: AudioStreamPlayer = $LoseSound
@onready var _win_sound: AudioStreamPlayer = $WinSound
@onready var _end_screen: EndScreen = $EndScreen


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	Game.hour_changed.connect(_on_hour_changed)
	Events.letter_delivered.connect(_on_letter_delivered)
	_guard.caught.connect(_on_caught)
	_messenger.prompt_changed.connect(_hud.show_prompt)
	_map.show_hour(Game.hour())
	_hud.show_time(Game.hour())
	_hud.show_letter(Game.all_delivered())
	_hud.show_catches(Game.caught())
	var spot := _find_spot(Game.spot())
	if spot != null:
		_messenger.global_position = spot.global_position
		_rig.global_position = spot.global_position
	print("NPC AI ready: slot %d, %s, caught %d, %d letters delivered, at the %s" % [
			Saves.slot, Game.clock_text(Game.hour()), Game.caught(), Game.letters().size(),
			Game.spot()])


# The clock runs while the village does: paused, neither moves.
func _process(delta: float) -> void:
	Game.pass_time(delta)
	_map.show_hour(Game.hour())
	_hud.show_time(Game.hour())


# The safe spot with this name: a Marker3D in the safe_spots group.
func _find_spot(spot_name: StringName) -> Node3D:
	for spot: Node3D in get_tree().get_nodes_in_group(&"safe_spots"):
		if spot.name == spot_name:
			return spot
	return null


# Just before a save: the safe spot nearest the messenger is where Continue
# will put them.
func _on_saving() -> void:
	var nearest: Node3D = null
	var best := INF
	for spot: Node3D in get_tree().get_nodes_in_group(&"safe_spots"):
		var distance := spot.global_position.distance_to(_messenger.global_position)
		if distance < best:
			best = distance
			nearest = spot
	if nearest != null:
		Game.set_spot(nearest.name)


# The bell rings the hour. Midnight, with the letter still in the satchel,
# loses the run.
func _on_hour_changed(hour: int) -> void:
	if hour >= Game.MIDNIGHT:
		_end_run(_lose_sound, "Midnight", "The surprise is spoiled.")
	else:
		_bell.play()


# The messenger handed over a letter. With every letter delivered, the run is
# won.
func _on_letter_delivered(person: String) -> void:
	Game.deliver(person)
	_hud.show_letter(Game.all_delivered())
	if Game.all_delivered():
		_end_run(_win_sound, "Delivered", "The baker has the invitation, and the surprise is safe.")


# Ends the run: everything stops, a jingle plays, then the end screen, which
# leads back to the title.
func _end_run(jingle: AudioStreamPlayer, heading: String, message: String) -> void:
	# Paused, the guards, the messenger, the clock and the music all stand
	# still, and the pause menu stays shut, so a run that is over can't be
	# saved. The jingle's Process Mode is Always, so it plays all the same,
	# and a timer from create_timer() runs while paused too.
	get_tree().paused = true
	jingle.play()
	await get_tree().create_timer(END_WAIT).timeout
	_end_screen.open(heading, message)


# A guard caught the messenger. It costs an hour, and past 23:00 that hour is
# midnight, which ends the run. Otherwise the messenger stands still while the
# jingle plays, the screen goes black, and it clears on them back at the inn.
func _on_caught(_body: Node3D) -> void:
	Game.add_catch()
	_hud.show_catches(Game.caught())
	Game.pass_time(Game.HOUR_SECONDS)
	if Game.hour() >= Game.MIDNIGHT:
		return
	_messenger.hold(true)
	_caught_sound.play()
	# This timer pauses with the game, as the HUD's fade does.
	await get_tree().create_timer(CATCH_WAIT, false).timeout
	await _hud.fade(true)
	var inn := _find_spot(&"Inn")
	_messenger.global_position = inn.global_position
	_rig.global_position = inn.global_position
	await _hud.fade(false)
	_messenger.hold(false)
```

**Why it works:** a DirectionalLight3D lights the whole map from one
direction, its −Z, so only its rotation matters, not where it stands:
`_light_angle()` tips it down by the sun's height (highest at noon) and
turns it from shining west at sunrise, through north, to east at sunset. A
`Gradient` holds a colour for each hour, and `sample(hour / 24)` blends
between them; the light's colour carries its brightness too, dark at 20:00
just as the moon replaces the sun on the other side of the sky, so the jump
is never seen. The sky's colours change with the light, and because
`Map`'s Environment takes its **Ambient Light** from the sky, the shadows
turn blue at night with no extra code.

**Screenshot:** ![map.tscn with its root, Map, selected: its row is boxed in the Scene dock, and the Inspector's Script, map.gd, is boxed at the bottom](../../docs/img/08/step-18.png)

The sky on the HUD:

![village.tscn in the 2D view with Hud selected: the clock panel shows the clock, 08:00 and a sun; Sky is boxed in the Scene dock, and the Inspector's Sun Icon and Moon Icon, a sun and a crescent moon, are boxed](../../docs/img/08/step-18-hud.png)

The bell:

![village.tscn with Bell selected: its row is boxed in the Scene dock, and the Inspector's Stream (sfx_bell) and Bus (SFX) are boxed](../../docs/img/08/step-18-bell.png)

**Checkpoint:** press **F5**. Behind the title, the village is at dusk:
orange light from the west, long shadows. Start a **New Game**: it is
morning, the sun low in the east, and the HUD shows a sun beside the time.
Wait half a minute: at 09:00 the bell rings. To see the evening without
waiting six minutes, set `START_HOUR` in `game.gd` to `19.0` for a moment
and start a New Game again: the light is orange and low, and at 20:00 the
bell rings, the light fades, the moonlight comes up blue from the east, and
the HUD shows the moon. Set `START_HOUR` back to `8.0`.

![The village at one in the afternoon: the sun high in the south, short shadows, the HUD showing 13:01 and a sun](../../docs/img/08/step-18-game.png)

![The village at half past seven in the evening: low orange light from the west on the roofs, long shadows, everything darker and bluer, the HUD showing 19:31 and a sun](../../docs/img/08/step-18-game-dusk.png)

![The village at half past nine at night: dim blue moonlight from the east, long shadows across the square, the HUD showing 21:31 and the moon](../../docs/img/08/step-18-game-night.png)

![The title screen over the village at dusk, the roofs lit orange from the west](../../docs/img/08/step-18-game-title.png)

**If it goes wrong:**

- *Godot reports `Could not find type "Map"` in `village.gd` or
  `backdrop.gd`.* `map.gd` must start with `class_name Map`, and be saved:
  Godot learns a class name when its script is saved.
- *The light never changes.* `map.gd` isn't on `map.tscn`'s root: select
  `Map` and check **Script** at the bottom of the Inspector.
- *An error about `sky_material` on a `null` value.* The map's Environment
  has no sky: open it and check that **Background > Mode** is Sky, with a
  Sky whose **Sky Material** is a ProceduralSkyMaterial (step 4).

**Solution:** [solutions/step-18/](solutions/step-18/)

### Step 19: Night lights

**Goal:** light the village at night: lamp posts and lit windows glow from
20:00, a guard sees only half as far in the dark but as far as by day into
a pool of light, and a second guard, the manor watch, walks inside the manor
wall with a lantern.

**Nodes and settings:**

1. **The scripts.** Replace `map.gd`, `guard.gd`, `messenger.gd` and
   `village.gd` with their code from below.
2. **The lamp post.** Choose **Scene > New Scene**, click **Other Node**,
   pick **StaticBody3D** and name it `LampPost`. Give it these children:

   | Node | Type | Parent | Settings |
   | --- | --- | --- | --- |
   | `Post` | MeshInstance3D | `LampPost` | **Position** (0, 1.2, 0); **Mesh** New CylinderMesh, **Top Radius** 0.06, **Bottom Radius** 0.09, **Height** 2.4; **Material Override** `tex_iron.tres` |
   | `Glass` | MeshInstance3D | `LampPost` | **Position** (0, 2.58, 0); **Mesh** New BoxMesh, **Size** (0.3, 0.36, 0.3); **Material Override** `tex_window.tres` |
   | `Cap` | MeshInstance3D | `LampPost` | **Position** (0, 2.8, 0); **Mesh** New BoxMesh, **Size** (0.42, 0.08, 0.42); **Material Override** `tex_iron.tres` |
   | `Shape` | CollisionShape3D | `LampPost` | **Position** (0, 1.2, 0); **Shape** New CylinderShape3D, **Height** 2.4, **Radius** 0.12 |
   | `Lit` | Area3D | `LampPost` | **Collision > Layer** none, **Mask** 2 only; in the **Groups** tab, click **+**, type `night_lights` and click **OK**; then click its eye in the Scene dock to hide it |
   | `Glow` | MeshInstance3D | `Lit` | **Position** (0, 2.58, 0); **Mesh** New BoxMesh, **Size** (0.32, 0.38, 0.32); **Material Override** `tex_window_lit.tres`; **Geometry > Cast Shadow** Off |
   | `Light` | OmniLight3D | `Lit` | **Position** (0, 2.3, 0); **Light > Color** `ffc773`, **Energy** 1.5; **Omni > Range** 6 |
   | `Pool` | CollisionShape3D | `Lit` | **Position** (0, 1.5, 0); **Shape** New CylinderShape3D, **Height** 3, **Radius** 3 |

   Save it as `res://scenes/lamp_post.tscn`.
3. **Lit windows.** Open `house.tscn` and add an **Area3D** child of
   `House` named `Lit`, set up as the lamp's: **Layer** none, **Mask** 2,
   the group `night_lights`, hidden. Select `WindowLeft` and `WindowRight`,
   press **Ctrl+D** to duplicate them, drag the copies onto `Lit` and name
   them `WindowLeft` and `WindowRight` again. Set both copies' **Position**
   z to 2.52, just in front of the dark windows, and their **Material
   Override** to `tex_window_lit.tres`. Then add to `Lit`:

   | Node | Type | Settings |
   | --- | --- | --- |
   | `Light` | AreaLight3D | **Position** (0, 1.6, 2.6), **Rotation** (0, 180, 0); **Light > Color** `ffbf73`, **Energy** 3; **Area > Size** (4.6, 1) |
   | `Pool` | CollisionShape3D | **Position** (0, 1.5, 4); **Shape** New BoxShape3D, **Size** (6, 3, 3) |

   Save. Do the same in `hall.tscn`, where the copies of the windows go to
   z 3.02, `Light` to (0, 1.6, 3.1) with **Size** (7, 1), and `Pool` to
   (0, 1.5, 4.5) with **Size** (10, 3, 3). Save.
4. **The lamps.** Open `map.tscn` and add a **Node3D** child of `Map` named
   `Lamps`. Drag `lamp_post.tscn` onto it four times: `GateWest` at (−3.4,
   0, −11.8) and `GateEast` at (3.4, 0, −11.8), either side of the manor
   gate, and `InnWest` at (−2.4, 0, 4.6) and `InnEast` at (2.4, 0, 4.6),
   where the road from the inn reaches the square. Select `Navigation` and
   click **Bake NavigationMesh** again, so the guards walk round the posts.
   Save.
5. **The lantern.** Open `guard.tscn`. Select `Guard` and, in the
   **Groups** tab, add it to a new group `guards`. Select `Doll > Lantern`
   and add an **OmniLight3D** child named `Glow` at **Position** (0, 0.9,
   0), with **Light > Color** `ffc773` and **Omni > Range** 4. Save.
6. **The manor watch.** Open `village.tscn` and drag `guard.tscn` onto
   `Village`: name it `ManorGuard`, put it at (−8.5, 0, −21) and tick
   **Lantern**. Add a **Node3D** child of `Village` named `ManorRoute` with
   four **Marker3D** children, in this order, each with
   `scripts/route_point.gd`:

   | Point | Position | Rotation | Wait | Look Round |
   | --- | --- | --- | --- | --- |
   | `WestBack` | (−8.5, 0, −21) | (0, 180, 0) | 2 | on |
   | `WestFront` | (−8.5, 0, −14.6) | | 0 | off |
   | `EastFront` | (8.5, 0, −14.6) | | 0 | off |
   | `EastBack` | (8.5, 0, −21) | (0, 180, 0) | 2 | on |

   The watch walks down one side of the manor, across its front garden and
   up the other side, and looks round at the back corners. Select
   `ManorGuard` and set **Route** to `ManorRoute`. Save.

**Code:** `scripts/map.gd`, which lights the lamps and the windows at
night:

```gdscript
# SPDX-License-Identifier: MIT
class_name Map
extends Node3D
## The village's ground, buildings and light, used by the village and by the
## title's backdrop. show_hour() lights it for a time of day: the sun crosses
## the sky from sunrise to sunset, then the moon does, and the light and the
## sky change colour with the hour. At night the lamps and the windows light
## up: the nodes in the group night_lights.

## How high the sun and the moon climb, in degrees above the horizon.
const HIGHEST := 60.0
## The light's colour through the day, by hour. Its brightness is in the
## colour: it is dark at sunset, as the moon takes the sun's place on the
## other side of the sky, and again at sunrise, so the swap is never seen.
const LIGHT_COLORS: Dictionary[float, Color] = {
	0.0: Color(0.35, 0.42, 0.6),
	6.0: Color(0.15, 0.13, 0.18),
	7.0: Color(1.0, 0.65, 0.4),
	9.0: Color(1.0, 0.95, 0.85),
	18.0: Color(1.0, 0.92, 0.8),
	19.25: Color(1.0, 0.55, 0.3),
	20.0: Color(0.15, 0.13, 0.18),
	21.0: Color(0.35, 0.42, 0.6),
}
## The sky's colour overhead through the day, by hour.
const SKY_COLORS: Dictionary[float, Color] = {
	0.0: Color(0.04, 0.06, 0.14),
	6.0: Color(0.1, 0.1, 0.2),
	7.0: Color(0.45, 0.5, 0.68),
	9.0: Color(0.385, 0.454, 0.55),
	18.0: Color(0.385, 0.454, 0.55),
	19.25: Color(0.33, 0.33, 0.52),
	20.0: Color(0.12, 0.12, 0.25),
	21.0: Color(0.04, 0.06, 0.14),
}

var _light_colors := _gradient(LIGHT_COLORS)
var _sky_colors := _gradient(SKY_COLORS)
# The hour the light was last set for.
var _shown := -1.0

@onready var _sun: DirectionalLight3D = $Sun
@onready var _sky := ($Environment as WorldEnvironment).environment.sky.sky_material \
		as ProceduralSkyMaterial


## Lights the village for a time of day, in hours: 19.5 is dusk. Godot works
## out the sky's light again whenever it changes, so the light changes once a
## game minute rather than every frame.
func show_hour(hour: float) -> void:
	if absf(hour - _shown) < 1.0 / 60.0:
		return
	_shown = hour
	var at := fposmod(hour, 24.0)
	var light := _light_colors.sample(at / 24.0)
	var sky := _sky_colors.sample(at / 24.0)
	_sun.light_color = light
	_sun.rotation_degrees = _light_angle(at)
	_sky.sky_top_color = sky
	# The horizon glows with the light's colour: orange at dawn and dusk.
	_sky.sky_horizon_color = sky.lerp(light, 0.5)
	# At night the lamps and the windows light up.
	get_tree().call_group(&"night_lights", &"set_visible", not Game.is_day(hour))


# Which way the light shines at an hour: by day from the sun, by night from
# the moon, each rising in the east and setting in the west.
func _light_angle(hour: float) -> Vector3:
	# 0 as the sun or the moon rises, 1 as it sets.
	var across: float
	if Game.is_day(hour):
		across = inverse_lerp(Game.SUNRISE, Game.SUNSET, hour)
	else:
		var night_hour := hour if hour >= Game.SUNSET else hour + 24.0
		across = inverse_lerp(Game.SUNSET, Game.SUNRISE + 24.0, night_hour)
	# A light shines along its -Z: tipped down by how high it stands, and
	# turned from shining west, risen in the east, through north to east.
	return Vector3(-HIGHEST * sin(PI * across), lerpf(90.0, -90.0, across), 0.0)


# A Gradient over a day, from colours by hour: hour 0 at offset 0, 24 at 1.
static func _gradient(colors: Dictionary[float, Color]) -> Gradient:
	var gradient := Gradient.new()
	var offsets := PackedFloat32Array()
	for hour in colors:
		offsets.append(hour / 24.0)
	gradient.offsets = offsets
	gradient.colors = PackedColorArray(colors.values())
	return gradient
```

`scripts/guard.gd`, who sees less in the dark and may carry a lantern:

```gdscript
# SPDX-License-Identifier: MIT
class_name Guard
extends CharacterBody3D
## A village guard: a paper doll like the messenger, who walks wherever the
## navigation mesh lets them. They see ahead of them in a cone, drawn on the
## ground, that walls cut short, and seeing someone fills a suspicion meter,
## shown as a "?" over their head that grows. They hear noises on the event
## bus too: a noise in earshot fills the meter halfway, at least. At night
## they see half as far, but as far as by day into a night light's pool,
## and a guard with a lantern lights it.
##
## What the guard does about it is up to their states, the children of
## Machine. The guard's own script only senses, moves where a state sends
## them, and shows the emote.

## Emitted when the guard reaches the point go_to() sent them to.
signal arrived
## Emitted when the suspicion meter fills: the guard is sure they saw someone.
signal spotted(body: Node3D)
## Emitted when the guard catches someone. The Caught state emits it, not
## this script: @warning_ignore tells the editor that is meant.
@warning_ignore("unused_signal")
signal caught(body: Node3D)

## How high on a body the guard looks for it: the messenger's chest.
const TARGET_HEIGHT := 1.0
## How many rays draw the cone on the ground.
const FAN_RAYS := 24
const CONE_COLOR := Color(1.0, 0.85, 0.3, 0.4)
const SEEN_COLOR := Color(1.0, 0.3, 0.2, 0.45)

## Speeds in metres a second: walking on patrol, creeping up on something
## suspicious, and running in a chase.
@export var walk_speed := 2.0
@export var creep_speed := 1.2
@export var run_speed := 4.0
## The patrol route: a Node3D whose children are RoutePoints, in order.
@export var route: Node3D
## How far the guard sees by day, in metres.
@export var sight_range := 12.0
## How far the guard sees at night, as a share of sight_range. Someone who
## stands in a night light's pool is seen from the full sight_range.
@export_range(0.0, 1.0) var night_sight := 0.5
## How wide the guard sees, in degrees, from one edge of the cone to the other.
@export_range(10.0, 180.0, 1.0, "suffix:°") var sight_angle := 90.0
## Seconds the meter takes to fill when the guard sees someone right in front
## of them, and at the far end of their sight. At the cone's edge it takes
## twice as long.
@export var notice_time_near := 0.5
@export var notice_time_far := 3.0
## Seconds the full meter takes to empty once the guard sees no one.
@export var forget_time := 4.0
## How full a noise in earshot makes the meter, at least, from 0 to 1.
@export_range(0.0, 1.0) var noise_suspicion := 0.5
## Whether the guard carries a lantern, lit at night.
@export var lantern := false

## The body the guard sees this frame, or null.
var seen: Node3D = null
## The last body the guard saw, and where the guard last saw or heard
## someone.
var suspect: Node3D = null
var last_seen := Vector3.ZERO
## Whether the guard heard a noise this frame.
var heard := false
## How sure the guard is that someone is there, from 0 to 1.
var suspicion := 0.0
## Whether the guard looks round while standing still.
var looking := false
## Whether the guard shows "!" instead of "?". The states set it; turning it
## on plays the alert sting.
var alarmed := false:
	set(value):
		if value and not alarmed:
			_alert.play()
		alarmed = value

# Whether go_to() has sent the guard somewhere, and how fast.
var _moving := false
var _speed := 2.0
var _fan := ArrayMesh.new()

@onready var _agent: NavigationAgent3D = $Agent
@onready var _doll: Doll = $Doll
@onready var _sight: Area3D = $Sight
@onready var _ray: RayCast3D = $Ray
@onready var _cone: MeshInstance3D = $Cone
@onready var _emote: AnimatedSprite3D = $Emote
@onready var _lantern: AnimatedSprite3D = $Doll/Lantern
@onready var _question: AudioStreamPlayer3D = $Question
@onready var _alert: AudioStreamPlayer3D = $Alert
@onready var _machine: StateMachine = $Machine


func _ready() -> void:
	_agent.navigation_finished.connect(arrived.emit)
	(_sight.get_node("Shape") as CollisionShape3D).shape = _cone_shape()
	_cone.mesh = _fan
	Events.noise_made.connect(_on_noise_made)


## Sends the guard to a point, walking unless told another speed. The agent
## asks the navigation map for a path there.
func go_to(point: Vector3, speed := walk_speed) -> void:
	_moving = true
	_speed = speed
	_agent.target_position = point


## Stops the guard where they stand.
func stop() -> void:
	_moving = false


## Whether the guard is standing still: stopped, or arrived where go_to()
## sent them.
func is_standing() -> bool:
	return not _moving or _agent.is_navigation_finished()


## Empties the suspicion meter: the guard forgets what they saw.
func forget() -> void:
	suspicion = 0.0


## Turns the guard to face a direction along the ground.
func face(direction: Vector3) -> void:
	direction.y = 0.0
	if not direction.is_zero_approx():
		_doll.heading = direction.normalized()


## How far the guard sees now: sight_range by day, night_sight of it at night.
func view_range() -> float:
	return sight_range if Game.is_day(Game.hour()) else sight_range * night_sight


## Whether the guard sees this body: near enough, inside the cone's angle, and
## with no wall between the guard's eyes and the body's chest. At night they
## see only as far as view_range(), unless the body stands in the light.
func sees(body: Node3D) -> bool:
	var to_body := body.global_position - global_position
	to_body.y = 0.0
	var lit := body is Messenger and (body as Messenger).in_light()
	if to_body.length() > (sight_range if lit else view_range()):
		return false
	if rad_to_deg(_facing().angle_to(to_body)) > sight_angle / 2.0:
		return false
	_ray.target_position = _ray.to_local(body.global_position + Vector3.UP * TARGET_HEIGHT)
	_ray.force_raycast_update()
	return not _ray.is_colliding()


# Each physics frame the guard senses, the current state decides what to do
# about it, and the guard moves and shows it.
func _physics_process(delta: float) -> void:
	_look()
	_suspect(delta)
	_machine.physics_update(delta)
	_move(delta)
	_show_emote()
	_lantern.visible = lantern and not Game.is_day(Game.hour())
	heard = false


func _move(delta: float) -> void:
	var direction := Vector3.ZERO
	if not is_standing():
		# The next corner of the path, on the ground: the guard steers along
		# the ground and ignores the path's height.
		var next := _agent.get_next_path_position()
		direction = Vector3(next.x - global_position.x, 0.0, next.z - global_position.z).normalized()
	velocity.x = direction.x * _speed
	velocity.z = direction.z * _speed
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * delta
	move_and_slide()
	if not direction.is_zero_approx():
		_doll.action = "run" if _speed > walk_speed else "walk"
		_doll.heading = direction
	else:
		_doll.action = "look" if looking else "idle"


# Turns the cone to the way the guard faces, finds who in it the guard can
# see, and draws it.
func _look() -> void:
	var facing := _facing()
	_sight.rotation.y = atan2(-facing.x, -facing.z)
	seen = null
	for body: Node3D in _sight.get_overlapping_bodies():
		if sees(body):
			seen = body
			suspect = body
			last_seen = body.global_position
	_draw_cone()


## How long the meter takes to fill, in seconds, while the guard sees someone
## `distance` metres away and `angle` degrees off the way they face: from
## notice_time_near at their feet to notice_time_far at the end of their
## sight, and twice that at the cone's edge.
func fill_time(distance: float, angle: float) -> float:
	var far := clampf(distance / sight_range, 0.0, 1.0)
	var edge := clampf(angle / (sight_angle / 2.0), 0.0, 1.0)
	return lerpf(notice_time_near, notice_time_far, far) * lerpf(1.0, 2.0, edge)


# A noise on the bus. Within its radius the guard hears it: they turn
# suspicious of where it came from, the meter at least noise_suspicion
# full, and the states see `heard` this frame or the next.
func _on_noise_made(at: Vector3, radius: float) -> void:
	if at.distance_to(global_position) > radius:
		return
	heard = true
	last_seen = at
	suspicion = maxf(suspicion, noise_suspicion)


# Fills the meter while the guard sees someone and drains it otherwise.
# spotted is emitted when it fills.
func _suspect(delta: float) -> void:
	var was_full := suspicion >= 1.0
	if seen != null:
		var to_seen := seen.global_position - global_position
		to_seen.y = 0.0
		var time := fill_time(to_seen.length(), rad_to_deg(_facing().angle_to(to_seen)))
		suspicion = minf(1.0, suspicion + delta / time)
	else:
		suspicion = maxf(0.0, suspicion - delta / forget_time)
	if suspicion >= 1.0 and not was_full:
		spotted.emit(seen)


# "!" while alarmed; otherwise "?" while the meter is above 0, growing from
# half size to full as it fills; nothing when it is empty.
func _show_emote() -> void:
	if alarmed:
		_emote.play(&"alert")
		_emote.scale = Vector3.ONE
	elif suspicion > 0.0:
		if not _emote.visible:
			_question.play()
		_emote.play(&"question")
		_emote.scale = Vector3.ONE * lerpf(0.5, 1.0, suspicion)
	_emote.visible = alarmed or suspicion > 0.0


func _facing() -> Vector3:
	return _doll.heading


# The cone as a solid the Area3D can use: a wedge from the guard's feet to
# sight_range ahead, as wide as sight_angle and taller than anyone.
func _cone_shape() -> ConvexPolygonShape3D:
	var half := deg_to_rad(sight_angle / 2.0)
	var points := PackedVector3Array([Vector3(0, -0.5, 0), Vector3(0, 3.0, 0)])
	for i in 7:
		var edge := Vector3.FORWARD.rotated(Vector3.UP, lerpf(-half, half, i / 6.0)) * sight_range * 1.02
		points.append(edge + Vector3(0, -0.5, 0))
		points.append(edge + Vector3(0, 3.0, 0))
	var shape := ConvexPolygonShape3D.new()
	shape.points = points
	return shape


# The cone on the ground: a fan of triangles from the guard's feet, each edge
# as long as a ray at eye height gets before it hits a wall. The mesh is made
# again every frame from an array of corners, three to a triangle.
func _draw_cone() -> void:
	var half := deg_to_rad(sight_angle / 2.0)
	var corners := PackedVector3Array()
	var previous := Vector3.ZERO
	for i in FAN_RAYS + 1:
		var direction := _facing().rotated(Vector3.UP, lerpf(half, -half, float(i) / FAN_RAYS))
		var edge := direction * _clear_distance(direction)
		if i > 0:
			corners.append_array([Vector3.ZERO, previous, edge])
		previous = edge
	var colors := PackedColorArray()
	colors.resize(corners.size())
	colors.fill(SEEN_COLOR if seen != null else CONE_COLOR)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = corners
	arrays[Mesh.ARRAY_COLOR] = colors
	_fan.clear_surfaces()
	_fan.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)


# How far the guard sees along a direction before a wall stops the view.
func _clear_distance(direction: Vector3) -> float:
	_ray.target_position = direction * view_range()
	_ray.force_raycast_update()
	if not _ray.is_colliding():
		return view_range()
	var hit := _ray.get_collision_point() - _ray.global_position
	return Vector2(hit.x, hit.z).length()
```

`scripts/messenger.gd`, who knows whether they stand in the light:

```gdscript
# SPDX-License-Identifier: MIT
class_name Messenger
extends CharacterBody3D
## The messenger, the player's character. They walk the way the stick or keys
## point, as the camera sees it: up walks away from the camera, whichever way
## it looks. Holding run makes them run, and running is loud: every running
## footstep is a noise on the event bus. Next to someone waiting for a
## letter, interact delivers it; next to a haystack or a barrel, it hides
## them in it, and interact again brings them out. At night, a lamp or a lit
## window shows them to the guards from further off.

## Says what interact does where the messenger is now: "Deliver", "Hide",
## "Come out", or "" for nothing.
signal prompt_changed(text: String)

## How far apart footsteps are, walking and running, in metres.
const WALK_STRIDE := 0.8
const RUN_STRIDE := 1.25

## Walking and running speed, in metres a second.
@export var walk_speed := 2.5
@export var run_speed := 5.0
## How far away a guard hears a running footstep, in metres.
@export var run_noise := 8.0
## How near a recipient, or the middle of a hiding spot, the messenger must
## be to deliver or hide, in metres.
@export var reach := 1.8

## The hiding spot the messenger is in, or null.
var hiding_in: HidingSpot = null
## Whether something holds the messenger still, such as a catch: then they
## neither walk nor answer interact.
var held := false

# Metres walked since the last footstep.
var _stride := 0.0
# Where the messenger stood before hiding, to come out there.
var _came_from := Vector3.ZERO
# What the prompt says now.
var _prompt := ""

@onready var _doll: Doll = $Doll
@onready var _step: AudioStreamPlayer3D = $Step
@onready var _step_run: AudioStreamPlayer3D = $StepRun


func _unhandled_input(event: InputEvent) -> void:
	if held or not event.is_action_pressed(&"interact"):
		return
	var recipient := recipient_in_reach()
	var spot := spot_in_reach()
	if hiding_in != null:
		come_out()
	elif recipient != null:
		deliver(recipient)
	elif spot != null:
		hide_in(spot)
	else:
		return
	get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	if hiding_in == null and not held:
		_walk(delta)
	_show_prompt()


## Holds the messenger still, standing, or lets them go again.
func hold(still: bool) -> void:
	held = still
	velocity = Vector3.ZERO
	_doll.action = "idle"


## The nearest recipient within reach whose letter is still in the satchel,
## or null.
func recipient_in_reach() -> Recipient:
	var nearest: Recipient = null
	var best := reach
	for recipient: Recipient in get_tree().get_nodes_in_group(&"recipients"):
		var distance := _flat_distance(recipient.global_position)
		if recipient.person not in Game.letters() and distance <= best:
			best = distance
			nearest = recipient
	return nearest


## Hands a recipient their letter, facing them, and says so on the event bus.
func deliver(recipient: Recipient) -> void:
	_doll.heading = recipient.global_position - global_position
	Events.letter_delivered.emit(recipient.person)
	# The letter is out of the satchel now, so the prompt changes at once: the
	# last letter pauses the game before another physics frame comes.
	_show_prompt()


## The nearest empty hiding spot within reach, or null.
func spot_in_reach() -> HidingSpot:
	var nearest: HidingSpot = null
	var best := reach
	for spot: HidingSpot in get_tree().get_nodes_in_group(&"hiding_spots"):
		var distance := _flat_distance(spot.global_position)
		if spot.occupant == null and distance <= best:
			best = distance
			nearest = spot
	return nearest


## Climbs into a hiding spot. Inside, the messenger is invisible and on no
## physics layer, so no guard's sight finds them.
func hide_in(spot: HidingSpot) -> void:
	hiding_in = spot
	spot.occupant = self
	spot.rustle()
	_came_from = global_position
	velocity = Vector3.ZERO
	visible = false
	collision_layer = 0
	# The camera follows the messenger, so it looks at the hiding spot.
	global_position = spot.global_position


## Climbs out again, where they climbed in.
func come_out() -> void:
	hiding_in.occupant = null
	hiding_in.rustle()
	hiding_in = null
	global_position = _came_from
	visible = true
	collision_layer = 2


## Whether the messenger stands in a night light's pool: under a lit lamp or
## before a lit window, where a guard sees them from as far as by day. Each
## night light is an Area3D in the group night_lights, shown only at night.
func in_light() -> bool:
	for light: Area3D in get_tree().get_nodes_in_group(&"night_lights"):
		if light.is_visible_in_tree() and light.overlaps_body(self):
			return true
	return false


func _walk(delta: float) -> void:
	var input := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	var direction := _from_camera(input)
	var running := Input.is_action_pressed(&"run")
	var speed := run_speed if running else walk_speed
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * delta
	move_and_slide()
	if direction.is_zero_approx():
		_doll.action = "idle"
		_stride = 0.0
	else:
		_doll.action = "run" if running else "walk"
		_doll.heading = direction
		_footsteps(delta, running)


# Counts the metres walked and plays a footstep every stride. A running
# footstep is also a noise, for the guards to hear.
func _footsteps(delta: float, running: bool) -> void:
	_stride += Vector2(velocity.x, velocity.z).length() * delta
	if _stride < (RUN_STRIDE if running else WALK_STRIDE):
		return
	_stride = 0.0
	if running:
		_step_run.play()
		Events.noise_made.emit(global_position, run_noise)
	else:
		_step.play()


# Tells the HUD when what interact would do changes.
func _show_prompt() -> void:
	var text := _what_interact_does()
	if text != _prompt:
		_prompt = text
		prompt_changed.emit(text)


# What interact would do now, in the order _unhandled_input() tries.
func _what_interact_does() -> String:
	if held:
		return ""
	if hiding_in != null:
		return "Come out"
	if recipient_in_reach() != null:
		return "Deliver"
	if spot_in_reach() != null:
		return "Hide"
	return ""


# How far a point is from the messenger, measured on the ground.
func _flat_distance(to: Vector3) -> float:
	return Vector2(to.x - global_position.x, to.z - global_position.z).length()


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

`scripts/village.gd`, where a catch by any guard counts:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The village: the scene the game plays in. It holds the map, the messenger,
## the guards and their patrol routes, the camera, the HUD and the menus. The
## messenger starts at the run's safe spot, and a save records the safe spot
## nearest to them. While the village plays, the clock runs, the light
## follows it and a bell rings each hour; at midnight the run is lost. A guard
## who catches the messenger sends them back to the inn, an hour later.
## Delivering the letter wins.

## How long the end's jingle plays before the end screen opens, in seconds.
const END_WAIT := 1.5
## How long a catch's jingle plays before the screen goes black, in seconds.
const CATCH_WAIT := 1.0

@onready var _map: Map = $Map
@onready var _messenger: Messenger = $Messenger
@onready var _rig: Node3D = $CameraRig
@onready var _hud: Hud = $Hud
@onready var _bell: AudioStreamPlayer = $Bell
@onready var _caught_sound: AudioStreamPlayer = $CaughtSound
@onready var _lose_sound: AudioStreamPlayer = $LoseSound
@onready var _win_sound: AudioStreamPlayer = $WinSound
@onready var _end_screen: EndScreen = $EndScreen


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	Game.hour_changed.connect(_on_hour_changed)
	Events.letter_delivered.connect(_on_letter_delivered)
	for guard: Guard in get_tree().get_nodes_in_group(&"guards"):
		guard.caught.connect(_on_caught)
	_messenger.prompt_changed.connect(_hud.show_prompt)
	_map.show_hour(Game.hour())
	_hud.show_time(Game.hour())
	_hud.show_letter(Game.all_delivered())
	_hud.show_catches(Game.caught())
	var spot := _find_spot(Game.spot())
	if spot != null:
		_messenger.global_position = spot.global_position
		_rig.global_position = spot.global_position
	print("NPC AI ready: slot %d, %s, caught %d, %d letters delivered, at the %s" % [
			Saves.slot, Game.clock_text(Game.hour()), Game.caught(), Game.letters().size(),
			Game.spot()])


# The clock runs while the village does: paused, neither moves.
func _process(delta: float) -> void:
	Game.pass_time(delta)
	_map.show_hour(Game.hour())
	_hud.show_time(Game.hour())


# The safe spot with this name: a Marker3D in the safe_spots group.
func _find_spot(spot_name: StringName) -> Node3D:
	for spot: Node3D in get_tree().get_nodes_in_group(&"safe_spots"):
		if spot.name == spot_name:
			return spot
	return null


# Just before a save: the safe spot nearest the messenger is where Continue
# will put them.
func _on_saving() -> void:
	var nearest: Node3D = null
	var best := INF
	for spot: Node3D in get_tree().get_nodes_in_group(&"safe_spots"):
		var distance := spot.global_position.distance_to(_messenger.global_position)
		if distance < best:
			best = distance
			nearest = spot
	if nearest != null:
		Game.set_spot(nearest.name)


# The bell rings the hour. Midnight, with the letter still in the satchel,
# loses the run.
func _on_hour_changed(hour: int) -> void:
	if hour >= Game.MIDNIGHT:
		_end_run(_lose_sound, "Midnight", "The surprise is spoiled.")
	else:
		_bell.play()


# The messenger handed over a letter. With every letter delivered, the run is
# won.
func _on_letter_delivered(person: String) -> void:
	Game.deliver(person)
	_hud.show_letter(Game.all_delivered())
	if Game.all_delivered():
		_end_run(_win_sound, "Delivered", "The baker has the invitation, and the surprise is safe.")


# Ends the run: everything stops, a jingle plays, then the end screen, which
# leads back to the title.
func _end_run(jingle: AudioStreamPlayer, heading: String, message: String) -> void:
	# Paused, the guards, the messenger, the clock and the music all stand
	# still, and the pause menu stays shut, so a run that is over can't be
	# saved. The jingle's Process Mode is Always, so it plays all the same,
	# and a timer from create_timer() runs while paused too.
	get_tree().paused = true
	jingle.play()
	await get_tree().create_timer(END_WAIT).timeout
	_end_screen.open(heading, message)


# A guard caught the messenger. It costs an hour, and past 23:00 that hour is
# midnight, which ends the run. Otherwise the messenger stands still while the
# jingle plays, the screen goes black, and it clears on them back at the inn.
func _on_caught(_body: Node3D) -> void:
	Game.add_catch()
	_hud.show_catches(Game.caught())
	Game.pass_time(Game.HOUR_SECONDS)
	if Game.hour() >= Game.MIDNIGHT:
		return
	_messenger.hold(true)
	_caught_sound.play()
	# This timer pauses with the game, as the HUD's fade does.
	await get_tree().create_timer(CATCH_WAIT, false).timeout
	await _hud.fade(true)
	var inn := _find_spot(&"Inn")
	_messenger.global_position = inn.global_position
	_rig.global_position = inn.global_position
	await _hud.fade(false)
	_messenger.hold(false)
```

**Why it works:** every night light is one Area3D in the group
`night_lights` holding its glass, its light and its pool, so a single
`call_group()` shows or hides them all, and hiding a node hides its
children: the light stops lighting and the glow stops showing. An
OmniLight3D shines every way from a point, like a flame; an AreaLight3D,
new in 4.7, shines from a rectangle along its −Z, like a window, which is
why it is turned to face out of the house. A hidden Area3D still finds the
bodies in it, so `in_light()` counts a pool only while it is visible, and
the guard's Sight cone stays 12 m long, so a lit messenger 9 m off is
still in it at night.

**Screenshot:** ![lamp_post.tscn in the 3D editor with Lit selected: the lamp post stands at the centre; Lit, Glow, Light and Pool are boxed in the Scene dock, and the Inspector's Collision Layer, with no layer, and Mask, with only 2, are boxed](../../docs/img/08/step-19.png)

A house's lit windows:

![house.tscn with Lit > Light selected: the AreaLight3D's gizmo in front of the door; Lit, WindowLeft, WindowRight, Light and Pool are boxed in the Scene dock, and the Inspector's Size (4.6, 1), the orange Color and Energy 3 are boxed](../../docs/img/08/step-19-window.png)

The lamps on the map:

![map.tscn with Lamps > InnWest selected: the lamp posts stand by the road from the inn; Lamps and its four lamps are boxed in the Scene dock, and InnWest's Position (−2.4, 0, 4.6) is boxed](../../docs/img/08/step-19-lamps.png)

The lantern's light:

![guard.tscn with Doll > Lantern > Glow selected: Glow is boxed in the Scene dock, and the Inspector's Range 4 and orange Color are boxed](../../docs/img/08/step-19-lantern.png)

The manor watch:

![village.tscn with ManorGuard selected inside the manor wall, beside the manor; ManorGuard, ManorRoute and its four points are boxed in the Scene dock, and the Inspector's Route (ManorRoute) and Lantern (on) are boxed](../../docs/img/08/step-19-watch.png)

**Checkpoint:** to see the night without waiting, set `START_HOUR` in
`game.gd` to `21.0` for a moment and press **F5**, then **New Game**. The
lamps by the inn glow, warm light pools on the road, the windows shine and
throw light in front of the houses, and the market guard's cone is half as
long. Walk north up the road to the manor gate: inside the wall the manor
watch walks with a lantern. Then stand just south of the east lamp by the
inn and wait for the market guard to walk along the square's south edge
toward you: the "?" appears as they turn the corner, almost 10 m away,
well past the end of their cone. Stand 4 m north instead, on the square and
out of the light: they come within 6 m first. Set `START_HOUR` back to
`8.0`.

![The road from the inn at half past nine at night: the two lamps lit either side of it, pools of warm light on the road and the grass, the windows of the houses glowing, and the market guard's short cone at the top right](../../docs/img/08/step-19-game.png)

![Outside the manor wall at night: inside it, the manor watch walks in the light of their lantern, their short cone stopped by the wall; the gate lamps are lit and the manor's windows glow](../../docs/img/08/step-19-game-manor.png)

**If it goes wrong:**

- *The lamps never light.* A `Lit` node isn't in the group `night_lights`:
  select it and check the **Groups** tab.
- *The windows glow, but no light falls in front of the house.* The
  AreaLight3D shines into the wall: its **Rotation** must be (0, 180, 0).
- *A catch by the manor watch sends you nowhere.* `Guard` in `guard.tscn`
  isn't in the group `guards`, so the village never hears its `caught`.

**Solution:** [solutions/step-19/](solutions/step-19/)

### Step 20: Villagers on schedules

**Goal:** eight villagers keep a timetable: when an entry's hour comes they
walk to its place and work or chat there, going home they knock and go in,
and Continue puts each of them where the clock says.

**Nodes and settings:**

1. **The scripts.** Create `scripts/schedule_entry.gd`,
   `scripts/schedule.gd` and `scripts/villager.gd` with their code from
   below, and save all three, so the Inspector knows the new classes.
2. **The mill and the miller's cottage.** Open `map.tscn` and drag
   `house.tscn` onto `Houses` twice: `Mill` at (26, 0, −8) and
   `MillerCottage` at (26, 0, 8) with **Rotation** (0, 180, 0), so their
   doors face each other across the east bank. Add a **MeshInstance3D**
   child of `Map` named `MillWheel`, at **Position** (22.8, 1.2, −8) and
   **Rotation** (0, 0, 90), with **Mesh** New CylinderMesh, **Top Radius**
   and **Bottom Radius** 1.2, **Height** 0.4, and **Material Override**
   `tex_planks.tres`: the wheel stands in the stream against the mill's
   west wall.
3. **The places.** Add a **Node3D** child of `Map` named `Places`, and give
   it a **Marker3D** child named `BakerStall`. In its **Groups** tab, click
   **+**, type `places` and click **OK**. Then press **Ctrl+D** for each
   of the other places (a copy keeps the group), and name and place them:

   | Place | Position | Rotation | Where |
   | --- | --- | --- | --- |
   | `BakerStall` | (−5, 0, −7.2) | (0, 180, 0) | behind the baker's stall |
   | `FruitStall` | (5, 0, −7.2) | (0, 180, 0) | behind the fruit stall |
   | `ClothStall` | (6.2, 0, 1) | (0, 90, 0) | behind the cloth stall |
   | `BakerFront` | (−5, 0, −4.8) | (0, 0, 0) | in front of the baker's stall |
   | `FruitFront` | (5, 0, −4.8) | (0, 0, 0) | in front of the fruit stall |
   | `Well` | (1.6, 0, −2) | (0, 90, 0) | beside the well |
   | `InnDoor` | (−2.6, 0, 18) | (0, −90, 0) | at the inn's door, looking out |
   | `InnYard` | (−2.6, 0, 16.2) | (0, 90, 0) | in front of the inn |
   | `InnBench` | (−2.6, 0, 20) | (0, 90, 0) | in front of the inn |
   | `ManorKitchen` | (6, 0, −19) | (0, 90, 0) | at the manor's east side |
   | `Mill` | (26, 0, −4.5) | (0, 0, 0) | at the mill's door |
   | `Field` | (−24, 0, 20.5) | (0, 90, 0) | in the south field |
   | `Barn` | (−20, 0, −3) | (0, 90, 0) | at the barn door |
   | `BakerHome` | (−8.5, 0, −4) | (0, 90, 0) | at the baker's door |
   | `WestHome` | (−2.5, 0, 8) | (0, 90, 0) | at the west house's door |
   | `EastHome` | (2.5, 0, 8) | (0, −90, 0) | at the east house's door |
   | `FieldHome` | (−11.5, 0, 8) | (0, 90, 0) | at the field house's door |
   | `MillerHome` | (26, 0, 4.5) | (0, 180, 0) | at the cottage door |

   A villager there faces the marker's −Z: away from the blue arrow, toward
   the stall, the well or the door. The homes stand a metre from their
   doors, so a villager isn't hidden under the eaves. Select `Navigation`
   and click **Bake NavigationMesh** again, for the new buildings. Save.
4. **The villager.** Open `guard.tscn` and choose **Scene > Save Scene
   As...**, `res://scenes/villager.tscn`. In the copy:
   - Rename `Guard` to `Villager`. In its **Groups** tab, remove `guards`
     and add a new group `villagers`. Right-click it, choose **Detach
     Script**, and drag `scripts/villager.gd` onto it.
   - Select `Sight`, `Ray`, `Cone`, `Alert`, `Machine`, `Doll > Spear` and
     `Doll > Lantern` (hold **Ctrl** to pick several) and press **Delete**.
   - Rename `Question` to `Door` and set its **Stream** to `sfx_door.wav`.
   - Select `Doll > Outfit` and press **Ctrl+D**: name the copy `Hair`. It
     sits between `Outfit` and `Hat`. Set its **Sprite Frames** to
     `char_folk_4har_crop_v01.tres` and **Sorting > Offset** to 0.02, and
     set `Hat`'s **Sorting > Offset** to 0.03, so the hat stays on top.
   - Set `Outfit`'s **Sprite Frames** to `char_folk_1out_apro_v01.tres` and
     `Hat`'s to `char_folk_5hat_strw_v01.tres`.
   - Select `Villager` and set **Body**, **Outfit**, **Hair** and **Hat**
     to the same four files: `char_folk_0bas_body_v01.tres`,
     `char_folk_1out_apro_v01.tres`, `char_folk_4har_crop_v01.tres` and
     `char_folk_5hat_strw_v01.tres`. Save.
5. **The baker.** Open `village.tscn` and add a **Node3D** child of
   `Village` named `Villagers`. Drag `villager.tscn` onto it and name it
   `Baker`; where you drop it doesn't matter, as the game moves every
   villager to their place. In the Inspector:
   - Set **Person** to `baker`. Click **Hat**'s arrow and choose **Clear**:
     the baker wears no hat.
   - Click **Schedule**'s `<empty>` and choose **New Schedule**, then click
     the new Schedule to open it. Click **Entries**, then **Add Element**
     twice. On each element, click `<empty>`, choose **New ScheduleEntry**
     and click it open. Set the first to **Hour** 7, **Place**
     `BakerStall`, **Activity** work, and the second to **Hour** 15,
     **Place** `BakerHome`, **Activity** home. (The `&` beside Place marks
     a StringName: type only the name.)
6. **Everyone else.** Do the same for the other seven villagers: a new
   villager.tscn in `Villagers`, its **Person**, its clothes (each a
   `char_folk_` file in `assets/art/`, so `body_v02` is
   `char_folk_0bas_body_v02.tres` and `smck_v01` is
   `char_folk_1out_smck_v01.tres`; **Clear** for no hat) and a **New
   Schedule** of its own, entries in the order of their hours:

   | Villager | Person | Body | Outfit | Hair | Hat | Schedule: hour, place, activity |
   | --- | --- | --- | --- | --- | --- | --- |
   | `Baker` | baker | body_v01 | apro_v01 | crop_v01 | none | 7 BakerStall work · 15 BakerHome home |
   | `Miller` | miller | body_v02 | smck_v01 | crop_v02 | strw_v01 | 7 Mill work · 12 InnYard chat · 13 Mill work · 18 MillerHome home |
   | `Housekeeper` | housekeeper | body_v03 | drss_v01 | bunn_v01 | kerc_v01 | 8 Well chat · 11 FruitFront chat · 14 BakerFront chat · 18 ManorKitchen work |
   | `FruitSeller` | fruit_seller | body_v02 | apro_v02 | tail_v01 | kerc_v02 | 7 FruitStall work · 19 EastHome home |
   | `ClothSeller` | cloth_seller | body_v01 | drss_v02 | long_v01 | none | 8 ClothStall work · 17 Well chat · 20 WestHome home |
   | `Farmer` | farmer | body_v03 | smck_v02 | crop_v03 | strw_v01 | 6 Field work · 12 InnBench chat · 13 Field work · 19 FieldHome home |
   | `Farmhand` | farmhand | body_v01 | smck_v03 | long_v02 | none | 7 Barn work · 16 Field work · 21 InnYard chat · 23 FieldHome home |
   | `Innkeeper` | innkeeper | body_v02 | drss_v03 | bunn_v02 | none | 7 InnDoor work · 22 InnDoor home |

   The baker, the miller and the housekeeper are the people the letters go
   to in step 24. Make each Schedule new: a copied villager would share
   the Baker's. Save.

**Code:** `scripts/schedule_entry.gd`, one line of a timetable:

```gdscript
# SPDX-License-Identifier: MIT
class_name ScheduleEntry
extends Resource
## One line of a villager's day: from `hour` on they are at `place`, doing
## `activity`, until the next entry's hour.

## When the entry starts, in hours from midnight: 7.5 is half past seven.
@export_range(0.0, 24.0, 0.25) var hour := 8.0
## The name of a Marker3D in the group places.
@export var place: StringName
## What the villager does there: work, chat, or go home, in and out of sight.
@export_enum("work", "chat", "home") var activity := "work"
```

`scripts/schedule.gd`, a villager's day:

```gdscript
# SPDX-License-Identifier: MIT
class_name Schedule
extends Resource
## A villager's day: entries in the order of their hours. Each holds from its
## hour until the next one's, and before the first, the day's last entry
## still holds, from the day before.

@export var entries: Array[ScheduleEntry] = []


## The entry that holds at a time of day, in hours, or null with no entries.
func entry_at(hour: float) -> ScheduleEntry:
	if entries.is_empty():
		return null
	var current: ScheduleEntry = entries[-1]
	for entry in entries:
		if entry.hour <= hour:
			current = entry
	return current
```

`scripts/villager.gd`, who keeps it:

```gdscript
# SPDX-License-Identifier: MIT
class_name Villager
extends CharacterBody3D
## A villager who keeps a daily Schedule. When an entry starts, they walk to
## its place, a Marker3D in the group places, and there they work or chat,
## facing the way the marker points. Going home, they open their door and go
## in, out of sight, until the next entry. The village is laid out from the
## clock: a villager starts where their schedule puts them at that hour.

## Who the villager is: "baker", "miller", "housekeeper" or another name.
@export var person := ""
## Their day.
@export var schedule: Schedule
## Their clothes: a SpriteFrames for each of the doll's layers. With no hat,
## the Hat layer is hidden.
@export var body: SpriteFrames
@export var outfit: SpriteFrames
@export var hair: SpriteFrames
@export var hat: SpriteFrames
## How fast they walk, in metres a second.
@export var walk_speed := 1.5

## The schedule entry the villager follows now.
var entry: ScheduleEntry = null
## Whether they are at home, indoors and out of sight.
var inside := false

# Whether they are on their way to the entry's place.
var _walking := false

@onready var _agent: NavigationAgent3D = $Agent
@onready var _doll: Doll = $Doll
@onready var _emote: AnimatedSprite3D = $Emote
@onready var _door: AudioStreamPlayer3D = $Door


# The clothes go on as the villager enters the tree, before the doll's own
# _ready() starts its layers playing.
func _enter_tree() -> void:
	var clothes: Dictionary[String, SpriteFrames] = {
		"Body": body, "Outfit": outfit, "Hair": hair, "Hat": hat,
	}
	for layer: String in clothes:
		var sprite := get_node("Doll/" + layer) as AnimatedSprite3D
		sprite.sprite_frames = clothes[layer]
		sprite.visible = clothes[layer] != null


func _ready() -> void:
	Game.hour_changed.connect(_on_hour_changed)
	# Laid out from the clock: at the place of the entry that holds now, and
	# indoors already if that is home.
	entry = schedule.entry_at(Game.hour())
	global_position = place_of(entry).global_position
	_settle()
	_set_inside(entry.activity == "home")


## The Marker3D in the group places that an entry names, or null.
func place_of(at: ScheduleEntry) -> Marker3D:
	for place: Marker3D in get_tree().get_nodes_in_group(&"places"):
		if place.name == at.place:
			return place
	return null


func _physics_process(delta: float) -> void:
	var direction := Vector3.ZERO
	if _walking:
		if _agent.is_navigation_finished():
			_walking = false
			_arrive()
		else:
			var next := _agent.get_next_path_position() - global_position
			direction = Vector3(next.x, 0.0, next.z).normalized()
	velocity.x = direction.x * walk_speed
	velocity.z = direction.z * walk_speed
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * delta
	move_and_slide()
	if not direction.is_zero_approx():
		_doll.heading = direction
	_show_activity()


# A new hour: if a new entry starts, out of the door if at home, and off to
# its place.
func _on_hour_changed(hour: int) -> void:
	var next := schedule.entry_at(hour)
	if next == entry:
		return
	entry = next
	if inside:
		_set_inside(false)
		_door.play()
	_agent.target_position = place_of(entry).global_position
	_walking = true


# At the entry's place: face the way the marker points, and at home go in.
func _arrive() -> void:
	_settle()
	if entry.activity == "home":
		_set_inside(true)
		_door.play()


func _settle() -> void:
	var facing := -place_of(entry).global_basis.z
	_doll.heading = Vector3(facing.x, 0.0, facing.z).normalized()


# Indoors the villager is out of sight and out of everyone's way.
func _set_inside(value: bool) -> void:
	inside = value
	visible = not inside
	collision_layer = 0 if inside else 4


# Walking, working or idle, with a note over the head at work and dots while
# chatting.
func _show_activity() -> void:
	var working := not _walking and entry.activity == "work"
	var chatting := not _walking and entry.activity == "chat"
	_doll.action = "walk" if _walking else ("work" if working else "idle")
	_emote.visible = working or chatting
	if _emote.visible:
		_emote.play(&"note" if working else &"talk")
```

**Why it works:** a script that extends Resource with a `class_name` is a
new kind of data: the Inspector offers it under **New**, edits its
`@export` variables and saves it inside the scene, so a timetable is data
you fill in, not code. `entry_at()` keeps the last entry whose hour has
come, and before the first one the day's last entry still holds from the
night before, so the innkeeper is indoors at 03:00. A villager acts only
when `Game.hour_changed` brings a new entry, and `_ready()` puts them where
the entry for `Game.hour()` says, so New Game, Continue and every test
build the same village from the clock alone, and the save needs nothing
new.

**Screenshot:** ![village.tscn with Villagers > Baker selected: the Inspector shows Person baker and the Schedule opened under it, with Entries boxed: two ScheduleEntry elements and Add Element](../../docs/img/08/step-20.png)

One entry, opened:

![The same Inspector with the baker's second entry opened: Hour 15, Place BakerHome and Activity home are boxed](../../docs/img/08/step-20-entry.png)

The villager scene:

![villager.tscn with Villager selected: Villager, Hat, Agent, Emote and Door are boxed in the Scene dock, and the Inspector's Person, Schedule, Body, Outfit, Hair and Hat are boxed](../../docs/img/08/step-20-villager.png)

The places:

![map.tscn with Places > Mill selected before the mill's door, the cottage and the bridge beside it; Places and Mill are boxed in the Scene dock, and Mill's Position (26, 0, −4.5) is boxed](../../docs/img/08/step-20-places.png)

A villager dressed in the village:

![village.tscn with Villagers > Miller selected at the mill door; Villagers is boxed in the Scene dock, and the Inspector's Person miller, Schedule, Body, Outfit, Hair and Hat are boxed](../../docs/img/08/step-20-dress.png)

In the editor every villager wears the scene's clothes; the game dresses
each of them in `_enter_tree()`, before their doll starts playing.

**Checkpoint:** press **F5** and choose **New Game**. At 08:00 the baker
and the fruit seller stand behind their stalls with a note over their
heads, the cloth seller behind the cloth stall, and the housekeeper chats
at the well, with dots. The awnings hide the sellers from the south: press
**E** twice to look at the market from the north, then **Q** twice to turn
back. Walk south to the inn: the innkeeper works at its door, which faces
east, so press **E** once to see it. Now set `START_HOUR` in `game.gd` to `19.5` for a moment, press
**F5** and choose **New Game**, and walk north up the road to the square.
The baker's and the fruit seller's stalls are empty, as they are home, and
the cloth seller chats at the well. When the bell rings 20:00, the cloth
seller walks to the west house by the road, knocks and goes in. Pause,
save, return to the title and **Continue**: everyone is back where the
clock puts them, and the cloth seller is still indoors. Set `START_HOUR`
back to `8.0`.

![Eight in the morning at the market, the camera turned half round to look south: the fruit seller and the baker at work behind their stalls and the cloth seller at the cloth stall, each with a note over their head, the housekeeper chatting at the well, with dots, and the guard walking north past the cloth stall](../../docs/img/08/step-20-game.png)

![Noon by the inn, the camera turned a quarter to face its door: the innkeeper at the door with a note, between the miller and the farmer, both in straw hats, chatting with dots](../../docs/img/08/step-20-game-noon.png)

**If it goes wrong:**

- *"Invalid access to property or key 'global_position' on a base object
  of type 'Nil'" in `villager.gd`.* A schedule names a place that no
  Marker3D in the group `places` has: check the spelling, and the marker's
  **Groups** tab.
- *Two villagers change together when you edit one's schedule.* They share
  one Schedule: on one of them, click the Schedule's arrow, choose **Make
  Unique**, and fix its entries.
- *A villager stops short against a wall.* The navigation mesh was baked
  before the mill and the cottage: bake it again in `map.tscn`.

**Solution:** [solutions/step-20/](solutions/step-20/)

### Step 21: A crowd at the market

**Goal:** villagers and guards step round each other and round the
messenger instead of walking through them, and a hand cart in the market
is baked into the navigation mesh, so paths go round it.

**Nodes and settings:**

1. **Avoidance on the agents.** Open `villager.tscn` and select `Agent`.
   Unfold **Avoidance**, tick its **On** box (Avoidance Enabled) and set
   **Radius** to 0.4. Save, then do the same on `Agent` in `guard.tscn`:
   the villager scene was copied from the guard before this step, so each
   needs it. The radius is the room the agent keeps round itself: two
   people pass about 0.8 m apart.
2. **The messenger as an obstacle.** Open `messenger.tscn` and add a
   **NavigationObstacle3D** child of `Messenger` named `Obstacle`. Set
   **Radius** to 0.3 and **Height** to 1.4, and leave **Avoidance** on
   and **Vertices** empty: an obstacle drawn with vertices is fixed in
   place, and the messenger moves. Save.
3. **The hand cart.** Choose **Scene > New Scene**, click **Other Node**
   and pick **StaticBody3D**; name it `HandCart`. Give it these children:

   | Node | Type | Position | Mesh or shape | Material Override |
   | --- | --- | --- | --- | --- |
   | `Bed` | MeshInstance3D | (0, 0.6, 0) | New BoxMesh, **Size** (1, 0.12, 1.6) | `tex_planks.tres` |
   | `Load` | MeshInstance3D | (0, 0.91, 0.25) | New BoxMesh, **Size** (0.7, 0.5, 0.7) | `tex_crate.tres` |
   | `WheelLeft` | MeshInstance3D | (−0.56, 0.35, 0.2) | New CylinderMesh, **Top** and **Bottom Radius** 0.35, **Height** 0.08 | `tex_iron.tres` |
   | `WheelRight` | MeshInstance3D | (0.56, 0.35, 0.2) | as `WheelLeft` | `tex_iron.tres` |
   | `HandleLeft` | MeshInstance3D | (−0.4, 0.62, −1.1) | New BoxMesh, **Size** (0.06, 0.06, 0.9) | `tex_planks.tres` |
   | `HandleRight` | MeshInstance3D | (0.4, 0.62, −1.1) | as `HandleLeft` | `tex_planks.tres` |
   | `Shape` | CollisionShape3D | (0, 0.6, −0.3) | New BoxShape3D, **Size** (1.2, 1.2, 2.2) | |

   Give both wheels **Rotation** (0, 0, 90), so they stand on their rims;
   make `WheelRight` and `HandleRight` with **Ctrl+D** from the left ones
   and change their X. Save as `res://scenes/hand_cart.tscn`.
4. **The cart in the market.** Open `map.tscn` and drag `hand_cart.tscn`
   onto `Market`: `HandCart` at **Position** (−3.5, 0, 1), not turned.
   Select `Navigation` and click **Bake NavigationMesh**: the cart stands
   still, so like the stalls it is cut out of the navigation mesh. Save.

**Code:** `scripts/villager.gd`. The villager now says where they want to
go and lets avoidance move them:

```gdscript
# SPDX-License-Identifier: MIT
class_name Villager
extends CharacterBody3D
## A villager who keeps a daily Schedule. When an entry starts, they walk to
## its place, a Marker3D in the group places, and there they work or chat,
## facing the way the marker points. Going home, they open their door and go
## in, out of sight, until the next entry. The village is laid out from the
## clock: a villager starts where their schedule puts them at that hour.
## Walking, they step round the other people on the way.

## Avoidance priorities: an agent ignores those with a lower one, so walkers
## go round anyone standing still, who keeps their place.
const STANDING_PRIORITY := 1.0
const WALKING_PRIORITY := 0.5
## How long a walker gets nowhere before walking on through, in seconds.
const HELD_UP_TIME := 1.0

## Who the villager is: "baker", "miller", "housekeeper" or another name.
@export var person := ""
## Their day.
@export var schedule: Schedule
## Their clothes: a SpriteFrames for each of the doll's layers. With no hat,
## the Hat layer is hidden.
@export var body: SpriteFrames
@export var outfit: SpriteFrames
@export var hair: SpriteFrames
@export var hat: SpriteFrames
## How fast they walk, in metres a second.
@export var walk_speed := 1.5

## The schedule entry the villager follows now.
var entry: ScheduleEntry = null
## Whether they are at home, indoors and out of sight.
var inside := false

# Whether they are on their way to the entry's place.
var _walking := false
# How long avoidance has held them up, in seconds.
var _held_up := 0.0

@onready var _agent: NavigationAgent3D = $Agent
@onready var _doll: Doll = $Doll
@onready var _emote: AnimatedSprite3D = $Emote
@onready var _door: AudioStreamPlayer3D = $Door


# The clothes go on as the villager enters the tree, before the doll's own
# _ready() starts its layers playing.
func _enter_tree() -> void:
	var clothes: Dictionary[String, SpriteFrames] = {
		"Body": body, "Outfit": outfit, "Hair": hair, "Hat": hat,
	}
	for layer: String in clothes:
		var sprite := get_node("Doll/" + layer) as AnimatedSprite3D
		sprite.sprite_frames = clothes[layer]
		sprite.visible = clothes[layer] != null


func _ready() -> void:
	Game.hour_changed.connect(_on_hour_changed)
	_agent.velocity_computed.connect(_on_velocity_computed)
	# Laid out from the clock: at the place of the entry that holds now, and
	# indoors already if that is home.
	entry = schedule.entry_at(Game.hour())
	global_position = place_of(entry).global_position
	_settle()
	_set_inside(entry.activity == "home")


## The Marker3D in the group places that an entry names, or null.
func place_of(at: ScheduleEntry) -> Marker3D:
	for place: Marker3D in get_tree().get_nodes_in_group(&"places"):
		if place.name == at.place:
			return place
	return null


# The villager says which way they want to go; avoidance answers with a
# safe velocity in velocity_computed, which moves them.
func _physics_process(_delta: float) -> void:
	var direction := Vector3.ZERO
	if _walking:
		if _agent.is_navigation_finished():
			_walking = false
			_arrive()
		else:
			var next := _agent.get_next_path_position() - global_position
			direction = Vector3(next.x, 0.0, next.z).normalized()
	# Standing at their place, a villager has the right of way: walkers go
	# round them. Two walkers share the stepping aside.
	var standing := direction.is_zero_approx()
	_agent.avoidance_priority = STANDING_PRIORITY if standing else WALKING_PRIORITY
	_agent.velocity = direction * walk_speed
	if not standing:
		_doll.heading = direction
	_show_activity()


# The safe velocity: the wanted one, turned aside from the other agents.
# Avoidance only steers, though, and never changes the path: with someone
# standing on a corner of it, it holds the walker there. Held up for
# HELD_UP_TIME, they walk on through until they are clear.
func _on_velocity_computed(safe_velocity: Vector3) -> void:
	var wanted := _agent.velocity
	if safe_velocity.dot(wanted) < wanted.length_squared() * 0.25:
		_held_up += get_physics_process_delta_time()
	else:
		_held_up = 0.0
	var moving := wanted if _held_up > HELD_UP_TIME else safe_velocity
	velocity.x = moving.x
	velocity.z = moving.z
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * get_physics_process_delta_time()
	move_and_slide()


# A new hour: if a new entry starts, out of the door if at home, and off to
# its place.
func _on_hour_changed(hour: int) -> void:
	var next := schedule.entry_at(hour)
	if next == entry:
		return
	entry = next
	if inside:
		_set_inside(false)
		_door.play()
	_agent.target_position = place_of(entry).global_position
	_walking = true


# At the entry's place: face the way the marker points, and at home go in.
func _arrive() -> void:
	_settle()
	if entry.activity == "home":
		_set_inside(true)
		_door.play()


func _settle() -> void:
	var facing := -place_of(entry).global_basis.z
	_doll.heading = Vector3(facing.x, 0.0, facing.z).normalized()


# Indoors the villager is out of sight and out of everyone's way: on no
# physics layer, and no avoidance agent that others steer round.
func _set_inside(value: bool) -> void:
	inside = value
	visible = not inside
	collision_layer = 0 if inside else 4
	_agent.avoidance_enabled = not inside


# Walking, working or idle, with a note over the head at work and dots while
# chatting.
func _show_activity() -> void:
	var working := not _walking and entry.activity == "work"
	var chatting := not _walking and entry.activity == "chat"
	_doll.action = "walk" if _walking else ("work" if working else "idle")
	_emote.visible = working or chatting
	if _emote.visible:
		_emote.play(&"note" if working else &"talk")
```

`scripts/guard.gd`, who moves the same way:

```gdscript
# SPDX-License-Identifier: MIT
class_name Guard
extends CharacterBody3D
## A village guard: a paper doll like the messenger, who walks wherever the
## navigation mesh lets them. They see ahead of them in a cone, drawn on the
## ground, that walls cut short, and seeing someone fills a suspicion meter,
## shown as a "?" over their head that grows. They hear noises on the event
## bus too: a noise in earshot fills the meter halfway, at least. At night
## they see half as far, but as far as by day into a night light's pool,
## and a guard with a lantern lights it. They step round the people they
## meet, as every agent in the village does.
##
## What the guard does about it is up to their states, the children of
## Machine. The guard's own script only senses, moves where a state sends
## them, and shows the emote.

## Emitted when the guard reaches the point go_to() sent them to.
signal arrived
## Emitted when the suspicion meter fills: the guard is sure they saw someone.
signal spotted(body: Node3D)
## Emitted when the guard catches someone. The Caught state emits it, not
## this script: @warning_ignore tells the editor that is meant.
@warning_ignore("unused_signal")
signal caught(body: Node3D)

## How high on a body the guard looks for it: the messenger's chest.
const TARGET_HEIGHT := 1.0
## How many rays draw the cone on the ground.
const FAN_RAYS := 24
const CONE_COLOR := Color(1.0, 0.85, 0.3, 0.4)
const SEEN_COLOR := Color(1.0, 0.3, 0.2, 0.45)

## Speeds in metres a second: walking on patrol, creeping up on something
## suspicious, and running in a chase.
@export var walk_speed := 2.0
@export var creep_speed := 1.2
@export var run_speed := 4.0
## The patrol route: a Node3D whose children are RoutePoints, in order.
@export var route: Node3D
## How far the guard sees by day, in metres.
@export var sight_range := 12.0
## How far the guard sees at night, as a share of sight_range. Someone who
## stands in a night light's pool is seen from the full sight_range.
@export_range(0.0, 1.0) var night_sight := 0.5
## How wide the guard sees, in degrees, from one edge of the cone to the other.
@export_range(10.0, 180.0, 1.0, "suffix:°") var sight_angle := 90.0
## Seconds the meter takes to fill when the guard sees someone right in front
## of them, and at the far end of their sight. At the cone's edge it takes
## twice as long.
@export var notice_time_near := 0.5
@export var notice_time_far := 3.0
## Seconds the full meter takes to empty once the guard sees no one.
@export var forget_time := 4.0
## How full a noise in earshot makes the meter, at least, from 0 to 1.
@export_range(0.0, 1.0) var noise_suspicion := 0.5
## Whether the guard carries a lantern, lit at night.
@export var lantern := false

## The body the guard sees this frame, or null.
var seen: Node3D = null
## The last body the guard saw, and where the guard last saw or heard
## someone.
var suspect: Node3D = null
var last_seen := Vector3.ZERO
## Whether the guard heard a noise this frame.
var heard := false
## How sure the guard is that someone is there, from 0 to 1.
var suspicion := 0.0
## Whether the guard looks round while standing still.
var looking := false
## Whether the guard shows "!" instead of "?". The states set it; turning it
## on plays the alert sting.
var alarmed := false:
	set(value):
		if value and not alarmed:
			_alert.play()
		alarmed = value

# Whether go_to() has sent the guard somewhere, and how fast.
var _moving := false
var _speed := 2.0
var _fan := ArrayMesh.new()
# How long avoidance has held them up, in seconds.
var _held_up := 0.0

@onready var _agent: NavigationAgent3D = $Agent
@onready var _doll: Doll = $Doll
@onready var _sight: Area3D = $Sight
@onready var _ray: RayCast3D = $Ray
@onready var _cone: MeshInstance3D = $Cone
@onready var _emote: AnimatedSprite3D = $Emote
@onready var _lantern: AnimatedSprite3D = $Doll/Lantern
@onready var _question: AudioStreamPlayer3D = $Question
@onready var _alert: AudioStreamPlayer3D = $Alert
@onready var _machine: StateMachine = $Machine


func _ready() -> void:
	_agent.navigation_finished.connect(arrived.emit)
	_agent.velocity_computed.connect(_on_velocity_computed)
	(_sight.get_node("Shape") as CollisionShape3D).shape = _cone_shape()
	_cone.mesh = _fan
	Events.noise_made.connect(_on_noise_made)


## Sends the guard to a point, walking unless told another speed. The agent
## asks the navigation map for a path there.
func go_to(point: Vector3, speed := walk_speed) -> void:
	_moving = true
	_speed = speed
	_agent.target_position = point


## Stops the guard where they stand.
func stop() -> void:
	_moving = false


## Whether the guard is standing still: stopped, or arrived where go_to()
## sent them.
func is_standing() -> bool:
	return not _moving or _agent.is_navigation_finished()


## Empties the suspicion meter: the guard forgets what they saw.
func forget() -> void:
	suspicion = 0.0


## Turns the guard to face a direction along the ground.
func face(direction: Vector3) -> void:
	direction.y = 0.0
	if not direction.is_zero_approx():
		_doll.heading = direction.normalized()


## How far the guard sees now: sight_range by day, night_sight of it at night.
func view_range() -> float:
	return sight_range if Game.is_day(Game.hour()) else sight_range * night_sight


## Whether the guard sees this body: near enough, inside the cone's angle, and
## with no wall between the guard's eyes and the body's chest. At night they
## see only as far as view_range(), unless the body stands in the light.
func sees(body: Node3D) -> bool:
	var to_body := body.global_position - global_position
	to_body.y = 0.0
	var lit := body is Messenger and (body as Messenger).in_light()
	if to_body.length() > (sight_range if lit else view_range()):
		return false
	if rad_to_deg(_facing().angle_to(to_body)) > sight_angle / 2.0:
		return false
	_ray.target_position = _ray.to_local(body.global_position + Vector3.UP * TARGET_HEIGHT)
	_ray.force_raycast_update()
	return not _ray.is_colliding()


# Each physics frame the guard senses, the current state decides what to do
# about it, and the guard moves and shows it.
func _physics_process(delta: float) -> void:
	_look()
	_suspect(delta)
	_machine.physics_update(delta)
	_move()
	_show_emote()
	_lantern.visible = lantern and not Game.is_day(Game.hour())
	heard = false


# The guard says which way they want to go; avoidance answers with a safe
# velocity in velocity_computed, which moves them.
func _move() -> void:
	var direction := Vector3.ZERO
	if not is_standing():
		# The next corner of the path, on the ground: the guard steers along
		# the ground and ignores the path's height.
		var next := _agent.get_next_path_position()
		direction = Vector3(next.x - global_position.x, 0.0, next.z - global_position.z).normalized()
	# Standing, the guard has the right of way, as a villager does.
	var standing := direction.is_zero_approx()
	_agent.avoidance_priority = Villager.STANDING_PRIORITY if standing else Villager.WALKING_PRIORITY
	_agent.velocity = direction * _speed
	if not standing:
		_doll.action = "run" if _speed > walk_speed else "walk"
		_doll.heading = direction
	else:
		_doll.action = "look" if looking else "idle"


# The safe velocity: the wanted one, turned aside from the other agents.
# Avoidance only steers, though, and never changes the path: with someone
# standing on a corner of it, it holds the walker there. Held up for
# Villager.HELD_UP_TIME, they walk on through until they are clear.
func _on_velocity_computed(safe_velocity: Vector3) -> void:
	var wanted := _agent.velocity
	if safe_velocity.dot(wanted) < wanted.length_squared() * 0.25:
		_held_up += get_physics_process_delta_time()
	else:
		_held_up = 0.0
	var moving := wanted if _held_up > Villager.HELD_UP_TIME else safe_velocity
	velocity.x = moving.x
	velocity.z = moving.z
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * get_physics_process_delta_time()
	move_and_slide()


# Turns the cone to the way the guard faces, finds who in it the guard can
# see, and draws it.
func _look() -> void:
	var facing := _facing()
	_sight.rotation.y = atan2(-facing.x, -facing.z)
	seen = null
	for body: Node3D in _sight.get_overlapping_bodies():
		if sees(body):
			seen = body
			suspect = body
			last_seen = body.global_position
	_draw_cone()


## How long the meter takes to fill, in seconds, while the guard sees someone
## `distance` metres away and `angle` degrees off the way they face: from
## notice_time_near at their feet to notice_time_far at the end of their
## sight, and twice that at the cone's edge.
func fill_time(distance: float, angle: float) -> float:
	var far := clampf(distance / sight_range, 0.0, 1.0)
	var edge := clampf(angle / (sight_angle / 2.0), 0.0, 1.0)
	return lerpf(notice_time_near, notice_time_far, far) * lerpf(1.0, 2.0, edge)


# A noise on the bus. Within its radius the guard hears it: they turn
# suspicious of where it came from, the meter at least noise_suspicion
# full, and the states see `heard` this frame or the next.
func _on_noise_made(at: Vector3, radius: float) -> void:
	if at.distance_to(global_position) > radius:
		return
	heard = true
	last_seen = at
	suspicion = maxf(suspicion, noise_suspicion)


# Fills the meter while the guard sees someone and drains it otherwise.
# spotted is emitted when it fills.
func _suspect(delta: float) -> void:
	var was_full := suspicion >= 1.0
	if seen != null:
		var to_seen := seen.global_position - global_position
		to_seen.y = 0.0
		var time := fill_time(to_seen.length(), rad_to_deg(_facing().angle_to(to_seen)))
		suspicion = minf(1.0, suspicion + delta / time)
	else:
		suspicion = maxf(0.0, suspicion - delta / forget_time)
	if suspicion >= 1.0 and not was_full:
		spotted.emit(seen)


# "!" while alarmed; otherwise "?" while the meter is above 0, growing from
# half size to full as it fills; nothing when it is empty.
func _show_emote() -> void:
	if alarmed:
		_emote.play(&"alert")
		_emote.scale = Vector3.ONE
	elif suspicion > 0.0:
		if not _emote.visible:
			_question.play()
		_emote.play(&"question")
		_emote.scale = Vector3.ONE * lerpf(0.5, 1.0, suspicion)
	_emote.visible = alarmed or suspicion > 0.0


func _facing() -> Vector3:
	return _doll.heading


# The cone as a solid the Area3D can use: a wedge from the guard's feet to
# sight_range ahead, as wide as sight_angle and taller than anyone.
func _cone_shape() -> ConvexPolygonShape3D:
	var half := deg_to_rad(sight_angle / 2.0)
	var points := PackedVector3Array([Vector3(0, -0.5, 0), Vector3(0, 3.0, 0)])
	for i in 7:
		var edge := Vector3.FORWARD.rotated(Vector3.UP, lerpf(-half, half, i / 6.0)) * sight_range * 1.02
		points.append(edge + Vector3(0, -0.5, 0))
		points.append(edge + Vector3(0, 3.0, 0))
	var shape := ConvexPolygonShape3D.new()
	shape.points = points
	return shape


# The cone on the ground: a fan of triangles from the guard's feet, each edge
# as long as a ray at eye height gets before it hits a wall. The mesh is made
# again every frame from an array of corners, three to a triangle.
func _draw_cone() -> void:
	var half := deg_to_rad(sight_angle / 2.0)
	var corners := PackedVector3Array()
	var previous := Vector3.ZERO
	for i in FAN_RAYS + 1:
		var direction := _facing().rotated(Vector3.UP, lerpf(half, -half, float(i) / FAN_RAYS))
		var edge := direction * _clear_distance(direction)
		if i > 0:
			corners.append_array([Vector3.ZERO, previous, edge])
		previous = edge
	var colors := PackedColorArray()
	colors.resize(corners.size())
	colors.fill(SEEN_COLOR if seen != null else CONE_COLOR)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = corners
	arrays[Mesh.ARRAY_COLOR] = colors
	_fan.clear_surfaces()
	_fan.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)


# How far the guard sees along a direction before a wall stops the view.
func _clear_distance(direction: Vector3) -> float:
	_ray.target_position = direction * view_range()
	_ray.force_raycast_update()
	if not _ray.is_colliding():
		return view_range()
	var hit := _ray.get_collision_point() - _ray.global_position
	return Vector2(hit.x, hit.z).length()
```

`scripts/messenger.gd`, an obstacle that says where it's going:

```gdscript
# SPDX-License-Identifier: MIT
class_name Messenger
extends CharacterBody3D
## The messenger, the player's character. They walk the way the stick or keys
## point, as the camera sees it: up walks away from the camera, whichever way
## it looks. Holding run makes them run, and running is loud: every running
## footstep is a noise on the event bus. Next to someone waiting for a
## letter, interact delivers it; next to a haystack or a barrel, it hides
## them in it, and interact again brings them out. At night, a lamp or a lit
## window shows them to the guards from further off. They are an obstacle
## to the people of the village, who step out of their way.

## Says what interact does where the messenger is now: "Deliver", "Hide",
## "Come out", or "" for nothing.
signal prompt_changed(text: String)

## How far apart footsteps are, walking and running, in metres.
const WALK_STRIDE := 0.8
const RUN_STRIDE := 1.25

## Walking and running speed, in metres a second.
@export var walk_speed := 2.5
@export var run_speed := 5.0
## How far away a guard hears a running footstep, in metres.
@export var run_noise := 8.0
## How near a recipient, or the middle of a hiding spot, the messenger must
## be to deliver or hide, in metres.
@export var reach := 1.8

## The hiding spot the messenger is in, or null.
var hiding_in: HidingSpot = null
## Whether something holds the messenger still, such as a catch: then they
## neither walk nor answer interact.
var held := false

# Metres walked since the last footstep.
var _stride := 0.0
# Where the messenger stood before hiding, to come out there.
var _came_from := Vector3.ZERO
# What the prompt says now.
var _prompt := ""

@onready var _doll: Doll = $Doll
@onready var _step: AudioStreamPlayer3D = $Step
@onready var _step_run: AudioStreamPlayer3D = $StepRun
@onready var _obstacle: NavigationObstacle3D = $Obstacle


func _unhandled_input(event: InputEvent) -> void:
	if held or not event.is_action_pressed(&"interact"):
		return
	var recipient := recipient_in_reach()
	var spot := spot_in_reach()
	if hiding_in != null:
		come_out()
	elif recipient != null:
		deliver(recipient)
	elif spot != null:
		hide_in(spot)
	else:
		return
	get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	if hiding_in == null and not held:
		_walk(delta)
	# Knowing where the messenger is heading, people step aside in time.
	_obstacle.velocity = velocity
	_show_prompt()


## Holds the messenger still, standing, or lets them go again.
func hold(still: bool) -> void:
	held = still
	velocity = Vector3.ZERO
	_doll.action = "idle"


## The nearest recipient within reach whose letter is still in the satchel,
## or null.
func recipient_in_reach() -> Recipient:
	var nearest: Recipient = null
	var best := reach
	for recipient: Recipient in get_tree().get_nodes_in_group(&"recipients"):
		var distance := _flat_distance(recipient.global_position)
		if recipient.person not in Game.letters() and distance <= best:
			best = distance
			nearest = recipient
	return nearest


## Hands a recipient their letter, facing them, and says so on the event bus.
func deliver(recipient: Recipient) -> void:
	_doll.heading = recipient.global_position - global_position
	Events.letter_delivered.emit(recipient.person)
	# The letter is out of the satchel now, so the prompt changes at once: the
	# last letter pauses the game before another physics frame comes.
	_show_prompt()


## The nearest empty hiding spot within reach, or null.
func spot_in_reach() -> HidingSpot:
	var nearest: HidingSpot = null
	var best := reach
	for spot: HidingSpot in get_tree().get_nodes_in_group(&"hiding_spots"):
		var distance := _flat_distance(spot.global_position)
		if spot.occupant == null and distance <= best:
			best = distance
			nearest = spot
	return nearest


## Climbs into a hiding spot. Inside, the messenger is invisible, on no
## physics layer and no obstacle, so no guard's sight finds them.
func hide_in(spot: HidingSpot) -> void:
	hiding_in = spot
	spot.occupant = self
	spot.rustle()
	_came_from = global_position
	velocity = Vector3.ZERO
	visible = false
	collision_layer = 0
	_obstacle.avoidance_enabled = false
	# The camera follows the messenger, so it looks at the hiding spot.
	global_position = spot.global_position


## Climbs out again, where they climbed in.
func come_out() -> void:
	hiding_in.occupant = null
	hiding_in.rustle()
	hiding_in = null
	global_position = _came_from
	visible = true
	collision_layer = 2
	_obstacle.avoidance_enabled = true


## Whether the messenger stands in a night light's pool: under a lit lamp or
## before a lit window, where a guard sees them from as far as by day. Each
## night light is an Area3D in the group night_lights, shown only at night.
func in_light() -> bool:
	for light: Area3D in get_tree().get_nodes_in_group(&"night_lights"):
		if light.is_visible_in_tree() and light.overlaps_body(self):
			return true
	return false


func _walk(delta: float) -> void:
	var input := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	var direction := _from_camera(input)
	var running := Input.is_action_pressed(&"run")
	var speed := run_speed if running else walk_speed
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * delta
	move_and_slide()
	if direction.is_zero_approx():
		_doll.action = "idle"
		_stride = 0.0
	else:
		_doll.action = "run" if running else "walk"
		_doll.heading = direction
		_footsteps(delta, running)


# Counts the metres walked and plays a footstep every stride. A running
# footstep is also a noise, for the guards to hear.
func _footsteps(delta: float, running: bool) -> void:
	_stride += Vector2(velocity.x, velocity.z).length() * delta
	if _stride < (RUN_STRIDE if running else WALK_STRIDE):
		return
	_stride = 0.0
	if running:
		_step_run.play()
		Events.noise_made.emit(global_position, run_noise)
	else:
		_step.play()


# Tells the HUD when what interact would do changes.
func _show_prompt() -> void:
	var text := _what_interact_does()
	if text != _prompt:
		_prompt = text
		prompt_changed.emit(text)


# What interact would do now, in the order _unhandled_input() tries.
func _what_interact_does() -> String:
	if held:
		return ""
	if hiding_in != null:
		return "Come out"
	if recipient_in_reach() != null:
		return "Deliver"
	if spot_in_reach() != null:
		return "Hide"
	return ""


# How far a point is from the messenger, measured on the ground.
func _flat_distance(to: Vector3) -> float:
	return Vector2(to.x - global_position.x, to.z - global_position.z).length()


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

**Why it works:** with avoidance on, an agent no longer moves its body.
You tell it the velocity you want, `_agent.velocity`, and the navigation
server, which knows every agent and obstacle on the map, answers in
`velocity_computed` with a safe velocity that keeps clear of them for the
next second; the body moves with that. An agent ignores any agent with a
lower `avoidance_priority`, so a walker (0.5) goes round whoever stands
still (1.0), who keeps their place, and two walkers share the swerve. The
messenger isn't an agent but an obstacle with a radius, one that never
swerves, and its `velocity` lets people see where it's heading.
Avoidance only steers and never changes the path, so a thing that stands
still belongs in the navigation mesh, like the cart. And someone standing
on a corner of a walker's path can hold the walker there for good: after
`HELD_UP_TIME`, a second, they walk on through. Indoors, `_set_inside()`
turns a villager's avoidance off, so nobody swerves round, or waits for,
someone who has gone home.

**Screenshot:** ![villager.tscn with Agent selected: Agent is boxed in the Scene dock, and the Inspector's Avoidance section, ticked On, with Radius 0.4 boxed](../../docs/img/08/step-21.png)

The messenger's obstacle:

![messenger.tscn with Obstacle selected: Obstacle is boxed in the Scene dock, and the Inspector's Radius 0.3, Height 1.4 and the Avoidance section, ticked On, are boxed](../../docs/img/08/step-21-obstacle.png)

The hand cart:

![hand_cart.tscn: a plank bed with a crate on two iron wheels and two handles; HandCart and Shape are boxed in the Scene dock, and the BoxShape3D's Size (1.2, 1.2, 2.2) is boxed](../../docs/img/08/step-21-cart.png)

The cart in the market:

![map.tscn with Market > HandCart selected in the square, south-west of the well; HandCart is boxed in the Scene dock and its Position (−3.5, 0, 1) in the Inspector](../../docs/img/08/step-21-market.png)

**Checkpoint:** set `START_HOUR` in `game.gd` to `10.9` for a moment,
press **F5** and choose **New Game**, and walk north to the square. Stand
just north-east of the well, between it and the fruit stall. At 11:00 the
housekeeper leaves the well for the fruit stall and steps round you
instead of walking through you. Watch the guard walk west behind the
stalls: they step round the fruit seller, stop a moment at the corner of
her stall, and walk on through her, while she stays put. Set `START_HOUR`
back to `8.0`. Then tick **Debug > Visible Navigation**, press **F5**,
choose **New Game** and walk to the cart, south-west of the well: the cyan
triangles stop short of it, as they do at the stalls. Untick it again.

![Eleven in the morning at the market: the housekeeper beside the messenger, having stepped round them on her way to the fruit stall, with the guard on patrol and the hand cart in the square](../../docs/img/08/step-21-game.png)

**If it goes wrong:**

- *Nobody moves at all.* An Agent has Avoidance off: `velocity_computed`
  comes only with avoidance on, so the script never hears a safe
  velocity. Tick **Avoidance** on `Agent` in `villager.tscn` and
  `guard.tscn`.
- *Villagers stop against the cart and never get to their place.* The
  cart went into the map after the bake, so paths still run through it:
  select `Navigation` in `map.tscn` and bake again.
- *A villager standing at their stall slides away when someone passes.*
  Their priority isn't higher than the walker's: check the
  `avoidance_priority` lines in both scripts.

**Solution:** [solutions/step-21/](solutions/step-21/)

### Step 22: A small behavior tree

**Goal:** a villager's brain becomes a behavior tree of nodes you can see
in the Scene dock: step out of a chase's way, or else follow the
schedule, or else stroll near the place.

**Nodes and settings:**

1. **The tree's scripts.** Make two folders, `scripts/bt/` and
   `scripts/villager_brain/`. In `scripts/bt/` create `bt_node.gd`, then
   `bt_selector.gd` and `bt_sequence.gd`, with their code from below; in
   `scripts/villager_brain/` create `villager_leaf.gd` first, then
   `chase_nearby.gd`, `step_aside.gd`, `is_activity.gd`,
   `walk_to_place.gd`, `do_activity.gd` and `wander.gd`. Save each one
   before the next: a script can only extend a class that is saved.
2. **The villager's body.** Replace `scripts/villager.gd` with its new
   code, and in `scripts/schedule_entry.gd` add `"wander"` to the
   activities.
3. **The brain.** Open `villager.tscn`, select `Villager` and add a child
   node. Every `class_name` above is now a node type in the **Create New
   Node** dialog: type `BTSelector`, pick it, and name the node `Brain`.
   Give it these children, in this order (the order is the priority):

   | Node | Type | Parent | Settings |
   | --- | --- | --- | --- |
   | `Flee` | BTSequence | `Brain` | |
   | `ChaseNearby` | ChaseNearby | `Flee` | **Radius** 5 |
   | `StepAside` | StepAside | `Flee` | **Distance** 3 |
   | `FollowSchedule` | BTSequence | `Brain` | |
   | `IsActivity` | IsActivity | `FollowSchedule` | **Activities**: `work`, `chat`, `home` |
   | `WalkToPlace` | WalkToPlace | `FollowSchedule` | |
   | `DoActivity` | DoActivity | `FollowSchedule` | |
   | `Wander` | Wander | `Brain` | **Reach** 2.5, **Rest Min** 2, **Rest Max** 4 |

   For **Activities**, click the PackedStringArray, then **Add Element**
   three times and type the three words. Radius, Distance and Wander's
   values are the scripts' defaults already. Save.
4. **The innkeeper's afternoon.** Open `village.tscn`, select
   `Villagers > Innkeeper` and open their Schedule's **Entries**. Click
   **Add Element** twice and make two **New ScheduleEntry**: **Hour** 14,
   **Place** `InnYard`, **Activity** wander; and **Hour** 17, **Place**
   `InnDoor`, **Activity** work. Drag them by their handles (≡) so the
   hours run 7, 14, 17, 22: `entry_at()` reads the entries in order.
   Save.

**Code:** `scripts/bt/bt_node.gd`, what every node of a tree is:

```gdscript
# SPDX-License-Identifier: MIT
class_name BTNode
extends Node
## One node of a behavior tree, itself a node in the scene. Each tick its
## parent asks it to run once and say how that went: SUCCESS, FAILURE, or
## RUNNING, meaning not finished yet, ask again next tick. Composites (a
## BTSelector, a BTSequence) tick their children; leaves, the conditions and
## actions, do the work.

enum Status { SUCCESS, FAILURE, RUNNING }


## Runs the node once, `delta` seconds after its last tick, and says how it
## went. Each kind of node overrides this.
func tick(_delta: float) -> Status:
	return Status.FAILURE


## Called when the tree stops running this node before it has finished,
## because a branch before it took over. A node stops what it was doing.
func interrupt() -> void:
	pass


## The children that are tree nodes, in order.
func branches() -> Array[BTNode]:
	var out: Array[BTNode] = []
	for child in get_children():
		if child is BTNode:
			out.append(child as BTNode)
	return out
```

`scripts/bt/bt_selector.gd`, the first branch that applies:

```gdscript
# SPDX-License-Identifier: MIT
class_name BTSelector
extends BTNode
## Picks the first branch that applies. Every tick it tries its children in
## order, from the first, and does what the first one that doesn't fail
## does: SUCCESS or RUNNING. Only if every child fails does it fail. As it
## starts from the first child each time, an earlier branch takes over as
## soon as it applies, and the one that was running is interrupted.

# The child that said RUNNING last tick, or null.
var _running: BTNode = null


func tick(delta: float) -> Status:
	for child in branches():
		var status := child.tick(delta)
		if status == Status.FAILURE:
			continue
		if _running != null and _running != child:
			_running.interrupt()
		_running = child if status == Status.RUNNING else null
		return status
	_running = null
	return Status.FAILURE


func interrupt() -> void:
	if _running != null:
		_running.interrupt()
		_running = null
```

`scripts/bt/bt_sequence.gd`, steps one after another:

```gdscript
# SPDX-License-Identifier: MIT
class_name BTSequence
extends BTNode
## Does its children one after another, each until it succeeds, and succeeds
## when the last one has. The first child to fail makes it fail, and it
## starts again from the first next time. A child that says RUNNING is where
## the next tick carries on: the children before it have succeeded already
## and aren't asked again.

# The child to tick next.
var _current := 0


func tick(delta: float) -> Status:
	var children := branches()
	while _current < children.size():
		var status := children[_current].tick(delta)
		if status == Status.RUNNING:
			return Status.RUNNING
		if status == Status.FAILURE:
			_current = 0
			return Status.FAILURE
		_current += 1
	_current = 0
	return Status.SUCCESS


func interrupt() -> void:
	var children := branches()
	if _current < children.size():
		children[_current].interrupt()
	_current = 0
```

`scripts/villager_brain/villager_leaf.gd`, a leaf that knows its
villager:

```gdscript
# SPDX-License-Identifier: MIT
class_name VillagerLeaf
extends BTNode
## A leaf of a villager's brain, a condition or an action, that knows the
## villager: its owner, the root of villager.tscn.

@onready var villager := owner as Villager
```

`scripts/villager_brain/chase_nearby.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name ChaseNearby
extends VillagerLeaf
## A condition: SUCCESS when the villager is out of doors and a guard is
## chasing someone within `radius` metres of them.

## How near a chase must come, in metres.
@export var radius := 5.0


func tick(_delta: float) -> Status:
	if not villager.inside and villager.nearest_chase(radius) != null:
		return Status.SUCCESS
	return Status.FAILURE
```

`scripts/villager_brain/step_aside.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name StepAside
extends VillagerLeaf
## An action: steps out of a chase's way, `distance` metres to the side of
## the chasing guard's run (or away from them, if they stand), then turns
## to watch. RUNNING on the way, SUCCESS there.

## How far to step, in metres.
@export var distance := 3.0

# Whether the villager is on the way.
var _going := false


func tick(_delta: float) -> Status:
	villager.doing = ""
	var guard := villager.nearest_chase(INF)
	if not _going:
		if guard == null:
			return Status.SUCCESS
		villager.walk_to(villager.global_position + _aside_from(guard) * distance)
		_going = true
		return Status.RUNNING
	if villager.is_walking():
		return Status.RUNNING
	_going = false
	if guard != null:
		villager.face(guard.global_position - villager.global_position)
	return Status.SUCCESS


func interrupt() -> void:
	_going = false
	villager.stop()


# Out of the way: to the guard's side of their run, the side the villager
# is on.
func _aside_from(guard: Guard) -> Vector3:
	var away := villager.global_position - guard.global_position
	away.y = 0.0
	var run := Vector3(guard.velocity.x, 0.0, guard.velocity.z)
	if run.length() > 0.1:
		var side := run.cross(Vector3.UP)
		away = side if side.dot(away) >= 0.0 else -side
	return away.normalized() if not away.is_zero_approx() else Vector3.RIGHT
```

`scripts/villager_brain/is_activity.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name IsActivity
extends VillagerLeaf
## A condition: SUCCESS when the villager's schedule entry is one of
## `activities`.

@export var activities := PackedStringArray()


func tick(_delta: float) -> Status:
	return Status.SUCCESS if villager.entry.activity in activities else Status.FAILURE
```

`scripts/villager_brain/walk_to_place.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name WalkToPlace
extends VillagerLeaf
## An action: walks to the place of the villager's schedule entry and turns
## the way its marker points. RUNNING on the way, SUCCESS there. FAILURE if
## the schedule moves on during the walk, so the sequence starts again and
## IsActivity is asked about the new entry: a wander entry is then wandered,
## not walked to and stood in.

# The entry this walk set off for, or null before it sets off.
var _set_off_for: ScheduleEntry = null


func tick(_delta: float) -> Status:
	villager.doing = ""
	if _set_off_for != null and _set_off_for != villager.entry:
		_set_off_for = null
		return Status.FAILURE
	var place := villager.place_of(villager.entry)
	if place == null:
		return Status.FAILURE
	if not villager.is_walking() and villager.is_at(place.global_position):
		_set_off_for = null
		villager.settle(place)
		return Status.SUCCESS
	if not villager.is_walking() or not villager.is_heading_for(place.global_position):
		villager.walk_to(place.global_position)
	_set_off_for = villager.entry
	return Status.RUNNING


func interrupt() -> void:
	_set_off_for = null
	villager.stop()
```

`scripts/villager_brain/do_activity.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name DoActivity
extends VillagerLeaf
## An action: does what the schedule entry says, at its place: works, with
## a note over the head, chats, with dots, or at home goes in. RUNNING until
## the entry ends, then SUCCESS.

# The entry being done, or null before it starts.
var _entry: ScheduleEntry = null


func tick(_delta: float) -> Status:
	if _entry == null:
		_entry = villager.entry
		villager.doing = _entry.activity
		if _entry.activity == "home":
			villager.go_in()
	if villager.entry != _entry:
		_entry = null
		villager.doing = ""
		return Status.SUCCESS
	return Status.RUNNING


func interrupt() -> void:
	_entry = null
	villager.doing = ""
```

`scripts/villager_brain/wander.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Wander
extends VillagerLeaf
## An action, the brain's last resort: strolls near the place of the
## schedule entry. Walks to a spot within `reach` metres of it, stands a
## while, and picks another. Never finished: RUNNING until a branch before
## it takes over.

## How far from the place the villager strolls, in metres.
@export var reach := 2.5
## How long they stand at each spot, in seconds, at least and at most.
@export var rest_min := 2.0
@export var rest_max := 4.0

# Seconds left to stand before the next spot.
var _rest := 0.0
# Seeded with the villager's name, so they stroll the same way every run.
var _random := RandomNumberGenerator.new()


func _ready() -> void:
	_random.seed = hash(villager.name)


func tick(delta: float) -> Status:
	villager.doing = ""
	if villager.is_walking():
		return Status.RUNNING
	_rest -= delta
	if _rest <= 0.0:
		var place := villager.place_of(villager.entry).global_position
		var spot := Vector3(_random.randf_range(-reach, reach), 0.0,
				_random.randf_range(-reach, reach))
		villager.walk_to(place + spot)
		_rest = _random.randf_range(rest_min, rest_max)
	return Status.RUNNING


func interrupt() -> void:
	_rest = 0.0
	villager.stop()
```

`scripts/villager.gd`, now the body the brain drives. The brain reads the
clock each time it thinks, so the `hour_changed` handler is gone:

```gdscript
# SPDX-License-Identifier: MIT
class_name Villager
extends CharacterBody3D
## A villager who keeps a daily Schedule. Their Brain, a behavior tree of
## child nodes, decides what they do, ten times a second: step out of a
## chase's way, or else go to the place of the entry for the hour, a Marker3D
## in the group places, and work or chat there facing the way the marker
## points, or go in at home; or else stroll near the place. This script is
## the body the brain drives: it walks, opens the door, and shows what the
## villager is doing. The village is laid out from the clock: a villager
## starts where their schedule puts them at that hour. Walking, they step
## round the other people on the way.

## Avoidance priorities: an agent ignores those with a lower one, so walkers
## go round anyone standing still, who keeps their place.
const STANDING_PRIORITY := 1.0
const WALKING_PRIORITY := 0.5
## How long a walker gets nowhere before walking on through, in seconds.
const HELD_UP_TIME := 1.0
## How often the brain thinks, in seconds: ten times a second.
const THINK_TIME := 0.1
## How near a point counts as there, along the ground, in metres.
const ARRIVE_DISTANCE := 0.6

## Who the villager is: "baker", "miller", "housekeeper" or another name.
@export var person := ""
## Their day.
@export var schedule: Schedule
## Their clothes: a SpriteFrames for each of the doll's layers. With no hat,
## the Hat layer is hidden.
@export var body: SpriteFrames
@export var outfit: SpriteFrames
@export var hair: SpriteFrames
@export var hat: SpriteFrames
## How fast they walk, in metres a second.
@export var walk_speed := 1.5

## The schedule entry the villager follows now.
var entry: ScheduleEntry = null
## Whether they are at home, indoors and out of sight.
var inside := false
## What they are doing where they stand: "work", "chat", "home", or "" for
## nothing. The brain's actions set it; the doll and the emote show it.
var doing := ""

# Whether they are on their way to the entry's place.
var _walking := false
# How long avoidance has held them up, in seconds.
var _held_up := 0.0
# Seconds since the brain last thought, less what it has caught up on.
var _since_think := 0.0

@onready var _agent: NavigationAgent3D = $Agent
@onready var _doll: Doll = $Doll
@onready var _emote: AnimatedSprite3D = $Emote
@onready var _door: AudioStreamPlayer3D = $Door
@onready var _brain: BTNode = $Brain


# The clothes go on as the villager enters the tree, before the doll's own
# _ready() starts its layers playing.
func _enter_tree() -> void:
	var clothes: Dictionary[String, SpriteFrames] = {
		"Body": body, "Outfit": outfit, "Hair": hair, "Hat": hat,
	}
	for layer: String in clothes:
		var sprite := get_node("Doll/" + layer) as AnimatedSprite3D
		sprite.sprite_frames = clothes[layer]
		sprite.visible = clothes[layer] != null


func _ready() -> void:
	_agent.velocity_computed.connect(_on_velocity_computed)
	# Laid out from the clock: at the place of the entry that holds now, and
	# indoors already if that is home. Then the brain thinks once, at once.
	entry = schedule.entry_at(Game.hour())
	var place := place_of(entry)
	global_position = place.global_position
	settle(place)
	_set_inside(entry.activity == "home")
	_think()


## The Marker3D in the group places that an entry names, or null.
func place_of(at: ScheduleEntry) -> Marker3D:
	for place: Marker3D in get_tree().get_nodes_in_group(&"places"):
		if place.name == at.place:
			return place
	return null


## Walks to a point, coming out of doors first if they are in.
func walk_to(point: Vector3) -> void:
	if inside:
		_set_inside(false)
		_door.play()
	_agent.target_position = point
	_walking = true


## Stops walking, where they stand.
func stop() -> void:
	_walking = false


func is_walking() -> bool:
	return _walking


## Whether they are walking to a point.
func is_heading_for(point: Vector3) -> bool:
	return _walking and _agent.target_position.is_equal_approx(point)


## Whether they stand at a point, within ARRIVE_DISTANCE along the ground.
func is_at(point: Vector3) -> bool:
	var along_ground := Vector2(point.x - global_position.x, point.z - global_position.z)
	return along_ground.length() <= ARRIVE_DISTANCE


## Turns the way a place's marker points (its −Z).
func settle(place: Marker3D) -> void:
	face(-place.global_basis.z)


## Turns to face a direction along the ground.
func face(direction: Vector3) -> void:
	direction.y = 0.0
	if not direction.is_zero_approx():
		_doll.heading = direction.normalized()


## Goes in at their door, out of sight.
func go_in() -> void:
	if not inside:
		_set_inside(true)
		_door.play()


## The nearest guard chasing someone (alarmed) within `within` metres, or
## null.
func nearest_chase(within: float) -> Guard:
	var nearest: Guard = null
	var best := within
	for guard: Guard in get_tree().get_nodes_in_group(&"guards"):
		var distance := guard.global_position.distance_to(global_position)
		if guard.alarmed and distance <= best:
			best = distance
			nearest = guard
	return nearest


# The brain thinks every THINK_TIME, keeping the time left over so that
# it thinks ten times a second whatever the frame rate, and once more the
# moment the villager arrives somewhere. The villager says which way they
# want to go; avoidance answers with a safe velocity in velocity_computed,
# which moves them.
func _physics_process(delta: float) -> void:
	_since_think += delta
	if _since_think >= THINK_TIME:
		_since_think -= THINK_TIME
		_think()
	var direction := Vector3.ZERO
	if _walking:
		if _agent.is_navigation_finished():
			_walking = false
			_think()
		else:
			var next := _agent.get_next_path_position() - global_position
			direction = Vector3(next.x, 0.0, next.z).normalized()
	# Standing at their place, a villager has the right of way: walkers go
	# round them. Two walkers share the stepping aside.
	var standing := direction.is_zero_approx()
	_agent.avoidance_priority = STANDING_PRIORITY if standing else WALKING_PRIORITY
	_agent.velocity = direction * walk_speed
	if not standing:
		_doll.heading = direction
	_show_activity()


# The safe velocity: the wanted one, turned aside from the other agents.
# Avoidance only steers, though, and never changes the path: with someone
# standing on a corner of it, it holds the walker there. Held up for
# HELD_UP_TIME, they walk on through until they are clear.
func _on_velocity_computed(safe_velocity: Vector3) -> void:
	var wanted := _agent.velocity
	if safe_velocity.dot(wanted) < wanted.length_squared() * 0.25:
		_held_up += get_physics_process_delta_time()
	else:
		_held_up = 0.0
	var moving := wanted if _held_up > HELD_UP_TIME else safe_velocity
	velocity.x = moving.x
	velocity.z = moving.z
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * get_physics_process_delta_time()
	move_and_slide()


# The brain thinks: the entry for the hour, then one tick of the tree.
func _think() -> void:
	entry = schedule.entry_at(Game.hour())
	_brain.tick(THINK_TIME)


# Indoors the villager is out of sight and out of everyone's way: on no
# physics layer, and no avoidance agent that others steer round.
func _set_inside(value: bool) -> void:
	inside = value
	visible = not inside
	collision_layer = 0 if inside else 4
	_agent.avoidance_enabled = not inside


# Walking, working or idle, with a note over the head at work and dots while
# chatting.
func _show_activity() -> void:
	var working := not _walking and doing == "work"
	var chatting := not _walking and doing == "chat"
	_doll.action = "walk" if _walking else ("work" if working else "idle")
	_emote.visible = working or chatting
	if _emote.visible:
		_emote.play(&"note" if working else &"talk")
```

`scripts/schedule_entry.gd`, with the fourth activity:

```gdscript
# SPDX-License-Identifier: MIT
class_name ScheduleEntry
extends Resource
## One line of a villager's day: from `hour` on they are at `place`, doing
## `activity`, until the next entry's hour.

## When the entry starts, in hours from midnight: 7.5 is half past seven.
@export_range(0.0, 24.0, 0.25) var hour := 8.0
## The name of a Marker3D in the group places.
@export var place: StringName
## What the villager does there: work, chat, go home, in and out of sight,
## or wander, strolling round the place.
@export_enum("work", "chat", "home", "wander") var activity := "work"
```

**Why it works:** ten times a second the villager ticks the `Brain`, and
each node answers SUCCESS, FAILURE or RUNNING. The Selector asks its
branches from the top every tick: with no chase near, `ChaseNearby`
fails, so `Flee` fails and `FollowSchedule` gets its turn. There
`IsActivity` passes for work, chat and home, `WalkToPlace` says RUNNING
until the villager is there, and `DoActivity` says RUNNING until the
entry ends. A Sequence carries on from its RUNNING child, so nothing is
done twice, while the Selector, starting from the top, lets `Flee` take
over the moment a chase comes near and interrupts whatever was running.
`Wander` comes last: it runs only when nothing before it applies, which
is the case for a wander entry. Because the Sequence doesn't ask
`IsActivity` again during a walk, `WalkToPlace` fails when the entry
changes on the way, and the next tick starts the Sequence again.

**State machine or tree?** The guards keep their state machine, and the
villagers get a tree, because they want different things:

| | Guard: state machine | Villager: behavior tree |
| --- | --- | --- |
| Holds | one current state | a list of wants, most urgent first |
| Changes | the state says where it may go next (`goes_to`) | every tick, the first want that applies wins |
| Adding "step out of the way" | a way out of every state, and back | one branch at the front |
| Fits | a few clear modes with strict rules: patrol, suspicious, chase | many small jobs taking turns |

**Screenshot:** ![villager.tscn in the Scene dock: Brain with its children Flee (ChaseNearby, StepAside), FollowSchedule (IsActivity, WalkToPlace, DoActivity) and Wander, with Brain, Flee, FollowSchedule and Wander boxed](../../docs/img/08/step-22.png)

The condition's list:

![IsActivity selected under FollowSchedule: the Inspector's Activities, unfolded, holds work, chat and home](../../docs/img/08/step-22-condition.png)

The innkeeper's afternoon:

![village.tscn with Villagers > Innkeeper selected: the Schedule's second entry is opened, with Hour 14, Place InnYard and Activity wander boxed](../../docs/img/08/step-22-wander.png)

**Checkpoint:** press **F5**, choose **New Game** and walk north to the
square. Walk into the view of the guard going round it, so they chase
you through the market. Every villager the chasing guard comes within
five metres of (a seller at a stall, the housekeeper at the well) stops
working and steps out of the way; once the chase is over, they walk back
to their places and carry on. Then set
`START_HOUR` in `game.gd` to `14.5` for a moment, press **F5**, choose
**New Game** and walk south to the inn: the innkeeper strolls round the
inn yard, standing a while at each spot, instead of working at the door.
Set `START_HOUR` back to `8.0`.

![Eight in the morning at the market: the guard, with a "!" and a red cone, comes west across the square at the messenger, who stands just east of the well, and the housekeeper has stepped out of the way, to the well's south-east side](../../docs/img/08/step-22-game.png)

**If it goes wrong:**

- *Nobody steps out of a chase's way.* `Flee` isn't the Brain's first
  child. `FollowSchedule` hardly ever fails (it is RUNNING or done), so a
  Selector never gets to a branch after it: drag `Flee` to the top.
- *Every villager strolls about instead of working.* `IsActivity`'s
  Activities is empty or misspelt, so `FollowSchedule` fails and `Wander`
  takes over: it must hold `work`, `chat` and `home`.
- *"Could not find base class "VillagerLeaf"".* A leaf was saved before
  `villager_leaf.gd`: save that one, then the leaf again.

**Solution:** [solutions/step-22/](solutions/step-22/)

### Step 23: Villagers tell the guards

**Goal:** a villager who sees the messenger inside the manor grounds runs to
the nearest guard who knows nothing yet and tells them, and that guard goes
Suspicious and walks all the way to the place: one new branch in the tree.

**Nodes and settings:**

1. **The scripts.** Replace `scripts/events.gd`, `scripts/guard.gd`,
   `scripts/guard_states/suspicious.gd` and `scripts/villager.gd` with
   their code from below, in that order. Then, in `scripts/villager_brain/`,
   create `sees_stranger.gd` and `tell_guard.gd`: the two leaves use the
   new signal and the villager's new `sees()`, so they come last.
2. **The manor grounds.** Open `map.tscn` and add an **Area3D** child of
   `Map` named `ManorGrounds`: **Collision > Layer** none, **Mask** 2 only
   (the messenger), and **Monitorable** off, since nothing needs to find
   the area. In the **Groups** tab, click **+**, type `restricted` and
   click **OK**. Give it a **CollisionShape3D** child named `Shape` at
   **Position** (0, 1, −18.1), with **Shape** New BoxShape3D, **Size** (23,
   2, 9.7): everything inside the manor wall and the hedges, from the wall
   at the gate to the hedge at the back. Save. There is nothing to bake:
   the navigation mesh is made from static bodies, and an Area3D isn't one.
3. **The villager.** Open `villager.tscn` and add:

   | Node | Type | Parent | Settings |
   | --- | --- | --- | --- |
   | `Call` | AudioStreamPlayer3D | `Villager` | **Position** (0, 1.5, 0); **Stream** `sfx_report.wav`; **Bus** SFX |
   | `Ray` | RayCast3D | `Villager` | **Position** (0, 1.4, 0), at the eyes; **Enabled** off, as the guard's |
   | `Report` | BTSequence | `Brain` | drag it between `Flee` and `FollowSchedule` |
   | `SeesStranger` | SeesStranger | `Report` | |
   | `TellGuard` | TellGuard | `Report` | **Reach** 2 |

   The villager's new **Run Speed** (3.5) and **Sight** (10) are the
   script's defaults. Save.

**Code:** `scripts/events.gd`, with the new signal at the end:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## The event bus, as in game 07: signals that any node may emit and any node
## may connect to, so the one who makes a noise and the ones who hear it
## needn't know of each other. An autoload, reached as Events.
##
## The bus emits none of its signals itself; others do. As in game 07, each
## one's @warning_ignore tells the editor that is meant.

## A noise at a place, heard by every guard within `radius` metres of it.
@warning_ignore("unused_signal")
signal noise_made(at: Vector3, radius: float)
## The messenger has handed a letter to the person it is for: "baker".
@warning_ignore("unused_signal")
signal letter_delivered(person: String)
## A villager saw someone at `at`, where they shouldn't be, and has told this
## guard, who goes to look.
@warning_ignore("unused_signal")
signal stranger_reported(at: Vector3, guard: Node3D)
```

`scripts/guard.gd`: a report to this guard is heard as a noise from the
place the villager saw someone:

```gdscript
# SPDX-License-Identifier: MIT
class_name Guard
extends CharacterBody3D
## A village guard: a paper doll like the messenger, who walks wherever the
## navigation mesh lets them. They see ahead of them in a cone, drawn on the
## ground, that walls cut short, and seeing someone fills a suspicion meter,
## shown as a "?" over their head that grows. They hear noises on the event
## bus too: a noise in earshot fills the meter halfway, at least, and so does
## a villager telling them they saw someone where they shouldn't. At night
## they see half as far, but as far as by day into a night light's pool,
## and a guard with a lantern lights it. They step round the people they
## meet, as every agent in the village does.
##
## What the guard does about it is up to their states, the children of
## Machine. The guard's own script only senses, moves where a state sends
## them, and shows the emote.

## Emitted when the guard reaches the point go_to() sent them to.
signal arrived
## Emitted when the suspicion meter fills: the guard is sure they saw someone.
signal spotted(body: Node3D)
## Emitted when the guard catches someone. The Caught state emits it, not
## this script: @warning_ignore tells the editor that is meant.
@warning_ignore("unused_signal")
signal caught(body: Node3D)

## How high on a body the guard looks for it: the messenger's chest.
const TARGET_HEIGHT := 1.0
## How many rays draw the cone on the ground.
const FAN_RAYS := 24
const CONE_COLOR := Color(1.0, 0.85, 0.3, 0.4)
const SEEN_COLOR := Color(1.0, 0.3, 0.2, 0.45)

## Speeds in metres a second: walking on patrol, creeping up on something
## suspicious, and running in a chase.
@export var walk_speed := 2.0
@export var creep_speed := 1.2
@export var run_speed := 4.0
## The patrol route: a Node3D whose children are RoutePoints, in order.
@export var route: Node3D
## How far the guard sees by day, in metres.
@export var sight_range := 12.0
## How far the guard sees at night, as a share of sight_range. Someone who
## stands in a night light's pool is seen from the full sight_range.
@export_range(0.0, 1.0) var night_sight := 0.5
## How wide the guard sees, in degrees, from one edge of the cone to the other.
@export_range(10.0, 180.0, 1.0, "suffix:°") var sight_angle := 90.0
## Seconds the meter takes to fill when the guard sees someone right in front
## of them, and at the far end of their sight. At the cone's edge it takes
## twice as long.
@export var notice_time_near := 0.5
@export var notice_time_far := 3.0
## Seconds the full meter takes to empty once the guard sees no one.
@export var forget_time := 4.0
## How full a noise in earshot, or a villager's report, makes the meter, at
## least, from 0 to 1.
@export_range(0.0, 1.0) var noise_suspicion := 0.5
## Whether the guard carries a lantern, lit at night.
@export var lantern := false

## The body the guard sees this frame, or null.
var seen: Node3D = null
## The last body the guard saw, and where the guard last saw or heard
## someone.
var suspect: Node3D = null
var last_seen := Vector3.ZERO
## Whether the guard heard a noise this frame.
var heard := false
## How sure the guard is that someone is there, from 0 to 1.
var suspicion := 0.0
## Whether the guard looks round while standing still.
var looking := false
## Whether the guard shows "!" instead of "?". The states set it; turning it
## on plays the alert sting.
var alarmed := false:
	set(value):
		if value and not alarmed:
			_alert.play()
		alarmed = value

# Whether go_to() has sent the guard somewhere, and how fast.
var _moving := false
var _speed := 2.0
var _fan := ArrayMesh.new()
# How long avoidance has held them up, in seconds.
var _held_up := 0.0

@onready var _agent: NavigationAgent3D = $Agent
@onready var _doll: Doll = $Doll
@onready var _sight: Area3D = $Sight
@onready var _ray: RayCast3D = $Ray
@onready var _cone: MeshInstance3D = $Cone
@onready var _emote: AnimatedSprite3D = $Emote
@onready var _lantern: AnimatedSprite3D = $Doll/Lantern
@onready var _question: AudioStreamPlayer3D = $Question
@onready var _alert: AudioStreamPlayer3D = $Alert
@onready var _machine: StateMachine = $Machine


func _ready() -> void:
	_agent.navigation_finished.connect(arrived.emit)
	_agent.velocity_computed.connect(_on_velocity_computed)
	(_sight.get_node("Shape") as CollisionShape3D).shape = _cone_shape()
	_cone.mesh = _fan
	Events.noise_made.connect(_on_noise_made)
	Events.stranger_reported.connect(_on_stranger_reported)


## Sends the guard to a point, walking unless told another speed. The agent
## asks the navigation map for a path there.
func go_to(point: Vector3, speed := walk_speed) -> void:
	_moving = true
	_speed = speed
	_agent.target_position = point


## Stops the guard where they stand.
func stop() -> void:
	_moving = false


## Whether the guard is standing still: stopped, or arrived where go_to()
## sent them.
func is_standing() -> bool:
	return not _moving or _agent.is_navigation_finished()


## Empties the suspicion meter: the guard forgets what they saw.
func forget() -> void:
	suspicion = 0.0


## Turns the guard to face a direction along the ground.
func face(direction: Vector3) -> void:
	direction.y = 0.0
	if not direction.is_zero_approx():
		_doll.heading = direction.normalized()


## How far the guard sees now: sight_range by day, night_sight of it at night.
func view_range() -> float:
	return sight_range if Game.is_day(Game.hour()) else sight_range * night_sight


## Whether the guard sees this body: near enough, inside the cone's angle, and
## with no wall between the guard's eyes and the body's chest. At night they
## see only as far as view_range(), unless the body stands in the light.
func sees(body: Node3D) -> bool:
	var to_body := body.global_position - global_position
	to_body.y = 0.0
	var lit := body is Messenger and (body as Messenger).in_light()
	if to_body.length() > (sight_range if lit else view_range()):
		return false
	if rad_to_deg(_facing().angle_to(to_body)) > sight_angle / 2.0:
		return false
	_ray.target_position = _ray.to_local(body.global_position + Vector3.UP * TARGET_HEIGHT)
	_ray.force_raycast_update()
	return not _ray.is_colliding()


# Each physics frame the guard senses, the current state decides what to do
# about it, and the guard moves and shows it.
func _physics_process(delta: float) -> void:
	_look()
	_suspect(delta)
	_machine.physics_update(delta)
	_move()
	_show_emote()
	_lantern.visible = lantern and not Game.is_day(Game.hour())
	heard = false


# The guard says which way they want to go; avoidance answers with a safe
# velocity in velocity_computed, which moves them.
func _move() -> void:
	var direction := Vector3.ZERO
	if not is_standing():
		# The next corner of the path, on the ground: the guard steers along
		# the ground and ignores the path's height.
		var next := _agent.get_next_path_position()
		direction = Vector3(next.x - global_position.x, 0.0, next.z - global_position.z).normalized()
	# Standing, the guard has the right of way, as a villager does.
	var standing := direction.is_zero_approx()
	_agent.avoidance_priority = Villager.STANDING_PRIORITY if standing else Villager.WALKING_PRIORITY
	_agent.velocity = direction * _speed
	if not standing:
		_doll.action = "run" if _speed > walk_speed else "walk"
		_doll.heading = direction
	else:
		_doll.action = "look" if looking else "idle"


# The safe velocity: the wanted one, turned aside from the other agents.
# Avoidance only steers, though, and never changes the path: with someone
# standing on a corner of it, it holds the walker there. Held up for
# Villager.HELD_UP_TIME, they walk on through until they are clear.
func _on_velocity_computed(safe_velocity: Vector3) -> void:
	var wanted := _agent.velocity
	if safe_velocity.dot(wanted) < wanted.length_squared() * 0.25:
		_held_up += get_physics_process_delta_time()
	else:
		_held_up = 0.0
	var moving := wanted if _held_up > Villager.HELD_UP_TIME else safe_velocity
	velocity.x = moving.x
	velocity.z = moving.z
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * get_physics_process_delta_time()
	move_and_slide()


# Turns the cone to the way the guard faces, finds who in it the guard can
# see, and draws it.
func _look() -> void:
	var facing := _facing()
	_sight.rotation.y = atan2(-facing.x, -facing.z)
	seen = null
	for body: Node3D in _sight.get_overlapping_bodies():
		if sees(body):
			seen = body
			suspect = body
			last_seen = body.global_position
	_draw_cone()


## How long the meter takes to fill, in seconds, while the guard sees someone
## `distance` metres away and `angle` degrees off the way they face: from
## notice_time_near at their feet to notice_time_far at the end of their
## sight, and twice that at the cone's edge.
func fill_time(distance: float, angle: float) -> float:
	var far := clampf(distance / sight_range, 0.0, 1.0)
	var edge := clampf(angle / (sight_angle / 2.0), 0.0, 1.0)
	return lerpf(notice_time_near, notice_time_far, far) * lerpf(1.0, 2.0, edge)


# A noise on the bus: within its radius, the guard hears it.
func _on_noise_made(at: Vector3, radius: float) -> void:
	if at.distance_to(global_position) <= radius:
		_hear(at)


# A villager's report on the bus. The guard who was told takes it as they
# would a noise from the place where the villager saw someone.
func _on_stranger_reported(at: Vector3, guard: Node3D) -> void:
	if guard == self:
		_hear(at)


# The guard turns suspicious of a place they heard of: the meter at least
# noise_suspicion full, and the states see `heard` this frame or the next.
func _hear(at: Vector3) -> void:
	heard = true
	last_seen = at
	suspicion = maxf(suspicion, noise_suspicion)


# Fills the meter while the guard sees someone and drains it otherwise.
# spotted is emitted when it fills.
func _suspect(delta: float) -> void:
	var was_full := suspicion >= 1.0
	if seen != null:
		var to_seen := seen.global_position - global_position
		to_seen.y = 0.0
		var time := fill_time(to_seen.length(), rad_to_deg(_facing().angle_to(to_seen)))
		suspicion = minf(1.0, suspicion + delta / time)
	else:
		suspicion = maxf(0.0, suspicion - delta / forget_time)
	if suspicion >= 1.0 and not was_full:
		spotted.emit(seen)


# "!" while alarmed; otherwise "?" while the meter is above 0, growing from
# half size to full as it fills; nothing when it is empty.
func _show_emote() -> void:
	if alarmed:
		_emote.play(&"alert")
		_emote.scale = Vector3.ONE
	elif suspicion > 0.0:
		if not _emote.visible:
			_question.play()
		_emote.play(&"question")
		_emote.scale = Vector3.ONE * lerpf(0.5, 1.0, suspicion)
	_emote.visible = alarmed or suspicion > 0.0


func _facing() -> Vector3:
	return _doll.heading


# The cone as a solid the Area3D can use: a wedge from the guard's feet to
# sight_range ahead, as wide as sight_angle and taller than anyone.
func _cone_shape() -> ConvexPolygonShape3D:
	var half := deg_to_rad(sight_angle / 2.0)
	var points := PackedVector3Array([Vector3(0, -0.5, 0), Vector3(0, 3.0, 0)])
	for i in 7:
		var edge := Vector3.FORWARD.rotated(Vector3.UP, lerpf(-half, half, i / 6.0)) * sight_range * 1.02
		points.append(edge + Vector3(0, -0.5, 0))
		points.append(edge + Vector3(0, 3.0, 0))
	var shape := ConvexPolygonShape3D.new()
	shape.points = points
	return shape


# The cone on the ground: a fan of triangles from the guard's feet, each edge
# as long as a ray at eye height gets before it hits a wall. The mesh is made
# again every frame from an array of corners, three to a triangle.
func _draw_cone() -> void:
	var half := deg_to_rad(sight_angle / 2.0)
	var corners := PackedVector3Array()
	var previous := Vector3.ZERO
	for i in FAN_RAYS + 1:
		var direction := _facing().rotated(Vector3.UP, lerpf(half, -half, float(i) / FAN_RAYS))
		var edge := direction * _clear_distance(direction)
		if i > 0:
			corners.append_array([Vector3.ZERO, previous, edge])
		previous = edge
	var colors := PackedColorArray()
	colors.resize(corners.size())
	colors.fill(SEEN_COLOR if seen != null else CONE_COLOR)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = corners
	arrays[Mesh.ARRAY_COLOR] = colors
	_fan.clear_surfaces()
	_fan.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)


# How far the guard sees along a direction before a wall stops the view.
func _clear_distance(direction: Vector3) -> float:
	_ray.target_position = direction * view_range()
	_ray.force_raycast_update()
	if not _ray.is_colliding():
		return view_range()
	var hit := _ray.get_collision_point() - _ray.global_position
	return Vector2(hit.x, hit.z).length()
```

`scripts/guard_states/suspicious.gd`: word of a place, a noise or a
report, keeps the meter from draining until the guard gets there:

```gdscript
# SPDX-License-Identifier: MIT
extends GuardState
## The guard noticed something: they stop and turn to look, then creep to
## where they last saw it. A glimpse fades on the way, but a place they heard
## of, a noise or a villager's word, they go all the way to see. A full meter
## starts a Chase; once the meter is empty they forget it and go back to
## their Patrol.

## How long the guard stands and looks before creeping closer, in seconds.
@export var look_time := 1.0

# Where the guard is creeping to, how full the meter was as they set off,
# and whether they heard of the place.
var _target := Vector3.INF
var _sure := 0.0
var _heard_of := false


func enter(_previous: StringName) -> void:
	guard.alarmed = false
	guard.stop()
	guard.face(guard.last_seen - guard.global_position)
	_target = Vector3.INF
	_heard_of = guard.heard


func physics_update(_delta: float) -> void:
	if guard.suspicion >= 1.0:
		machine.transition_to(&"Chase")
		return
	if guard.suspicion <= 0.0:
		machine.transition_to(&"Patrol")
		return
	_heard_of = _heard_of or guard.heard
	if machine.time_in_state < look_time:
		# Still looking: keep facing whoever they can see.
		if guard.seen != null:
			guard.face(guard.last_seen - guard.global_position)
	elif _target.distance_to(guard.last_seen) > 0.5:
		# Creep to where they saw them last, and on again if that moves.
		_target = guard.last_seen
		_sure = guard.suspicion
		guard.go_to(_target, guard.creep_speed)
	# Heard of, the place is worth the walk: on the way there the meter
	# doesn't drain, and they start to forget once they have looked.
	if _heard_of and not guard.is_standing():
		guard.suspicion = maxf(guard.suspicion, _sure)
```

`scripts/villager.gd`, a body that can now run, see and call out:

```gdscript
# SPDX-License-Identifier: MIT
class_name Villager
extends CharacterBody3D
## A villager who keeps a daily Schedule. Their Brain, a behavior tree of
## child nodes, decides what they do, ten times a second: step out of a
## chase's way, or else run to tell a guard of a stranger they see where no
## one should be, or else go to the place of the entry for the hour, a
## Marker3D in the group places, and work or chat there facing the way the
## marker points, or go in at home; or else stroll near the place. This
## script is the body the brain drives: it walks and runs, sees, calls out,
## opens the door, and shows what the villager is doing. The village is laid
## out from the clock: a villager starts where their schedule puts them at
## that hour. Walking, they step round the other people on the way.

## Avoidance priorities: an agent ignores those with a lower one, so walkers
## go round anyone standing still, who keeps their place.
const STANDING_PRIORITY := 1.0
const WALKING_PRIORITY := 0.5
## How long a walker gets nowhere before walking on through, in seconds.
const HELD_UP_TIME := 1.0
## How often the brain thinks, in seconds: ten times a second.
const THINK_TIME := 0.1
## How near a point counts as there, along the ground, in metres.
const ARRIVE_DISTANCE := 0.6
## How high on a body the villager looks for it: the messenger's chest.
const TARGET_HEIGHT := 1.0

## Who the villager is: "baker", "miller", "housekeeper" or another name.
@export var person := ""
## Their day.
@export var schedule: Schedule
## Their clothes: a SpriteFrames for each of the doll's layers. With no hat,
## the Hat layer is hidden.
@export var body: SpriteFrames
@export var outfit: SpriteFrames
@export var hair: SpriteFrames
@export var hat: SpriteFrames
## How fast they walk and run, in metres a second.
@export var walk_speed := 1.5
@export var run_speed := 3.5
## How far the villager notices someone, in metres. They aren't on watch, so
## they have no cone: they notice anyone that near whom no wall hides.
@export var sight := 10.0

## The schedule entry the villager follows now.
var entry: ScheduleEntry = null
## Whether they are at home, indoors and out of sight.
var inside := false
## What they are doing: "work", "chat" or "home" where they stand, "report"
## on the way to a guard, or "" for nothing. The brain's actions set it; the
## doll and the emote show it.
var doing := ""
## Where the villager last saw someone where they shouldn't be. One leaf of
## the brain writes it and another tells it to a guard.
var stranger_at := Vector3.ZERO

# Whether they are on their way somewhere, and how fast.
var _walking := false
var _speed := 1.5
# How long avoidance has held them up, in seconds.
var _held_up := 0.0
# Seconds since the brain last thought, less what it has caught up on.
var _since_think := 0.0

@onready var _agent: NavigationAgent3D = $Agent
@onready var _doll: Doll = $Doll
@onready var _emote: AnimatedSprite3D = $Emote
@onready var _door: AudioStreamPlayer3D = $Door
@onready var _call: AudioStreamPlayer3D = $Call
@onready var _ray: RayCast3D = $Ray
@onready var _brain: BTNode = $Brain


# The clothes go on as the villager enters the tree, before the doll's own
# _ready() starts its layers playing.
func _enter_tree() -> void:
	var clothes: Dictionary[String, SpriteFrames] = {
		"Body": body, "Outfit": outfit, "Hair": hair, "Hat": hat,
	}
	for layer: String in clothes:
		var sprite := get_node("Doll/" + layer) as AnimatedSprite3D
		sprite.sprite_frames = clothes[layer]
		sprite.visible = clothes[layer] != null


func _ready() -> void:
	_agent.velocity_computed.connect(_on_velocity_computed)
	# Laid out from the clock: at the place of the entry that holds now, and
	# indoors already if that is home. Then the brain thinks once, at once.
	entry = schedule.entry_at(Game.hour())
	var place := place_of(entry)
	global_position = place.global_position
	settle(place)
	_set_inside(entry.activity == "home")
	_think()


## The Marker3D in the group places that an entry names, or null.
func place_of(at: ScheduleEntry) -> Marker3D:
	for place: Marker3D in get_tree().get_nodes_in_group(&"places"):
		if place.name == at.place:
			return place
	return null


## Walks to a point, or runs at run_speed, coming out of doors first if
## they are in.
func walk_to(point: Vector3, speed := walk_speed) -> void:
	if inside:
		_set_inside(false)
		_door.play()
	_agent.target_position = point
	_walking = true
	_speed = speed


## Stops walking, where they stand.
func stop() -> void:
	_walking = false


func is_walking() -> bool:
	return _walking


## Whether they are walking to a point.
func is_heading_for(point: Vector3) -> bool:
	return _walking and _agent.target_position.is_equal_approx(point)


## Whether they stand at a point, within ARRIVE_DISTANCE along the ground.
func is_at(point: Vector3) -> bool:
	var along_ground := Vector2(point.x - global_position.x, point.z - global_position.z)
	return along_ground.length() <= ARRIVE_DISTANCE


## Turns the way a place's marker points (its −Z).
func settle(place: Marker3D) -> void:
	face(-place.global_basis.z)


## Turns to face a direction along the ground.
func face(direction: Vector3) -> void:
	direction.y = 0.0
	if not direction.is_zero_approx():
		_doll.heading = direction.normalized()


## Goes in at their door, out of sight.
func go_in() -> void:
	if not inside:
		_set_inside(true)
		_door.play()


## Whether the villager sees target: within sight along the ground, and no
## wall between their eyes and its chest. (Not called body: that name is
## taken, by the doll's body frames above.)
func sees(target: Node3D) -> bool:
	var to_target := target.global_position - global_position
	if Vector2(to_target.x, to_target.z).length() > sight:
		return false
	_ray.target_position = _ray.to_local(target.global_position + Vector3.UP * TARGET_HEIGHT)
	_ray.force_raycast_update()
	return not _ray.is_colliding()


## Calls out, for a guard to hear.
func call_out() -> void:
	_call.play()


## The nearest guard chasing someone (alarmed) within `within` metres, or
## null.
func nearest_chase(within: float) -> Guard:
	var nearest: Guard = null
	var best := within
	for guard: Guard in get_tree().get_nodes_in_group(&"guards"):
		var distance := guard.global_position.distance_to(global_position)
		if guard.alarmed and distance <= best:
			best = distance
			nearest = guard
	return nearest


# The brain thinks every THINK_TIME, keeping the time left over so that
# it thinks ten times a second whatever the frame rate, and once more the
# moment the villager arrives somewhere. The villager says which way they
# want to go; avoidance answers with a safe velocity in velocity_computed,
# which moves them.
func _physics_process(delta: float) -> void:
	_since_think += delta
	if _since_think >= THINK_TIME:
		_since_think -= THINK_TIME
		_think()
	var direction := Vector3.ZERO
	if _walking:
		if _agent.is_navigation_finished():
			_walking = false
			_think()
		else:
			var next := _agent.get_next_path_position() - global_position
			direction = Vector3(next.x, 0.0, next.z).normalized()
	# Standing at their place, a villager has the right of way: walkers go
	# round them. Two walkers share the stepping aside.
	var standing := direction.is_zero_approx()
	_agent.avoidance_priority = STANDING_PRIORITY if standing else WALKING_PRIORITY
	_agent.velocity = direction * _speed
	if not standing:
		_doll.heading = direction
	_show_activity()


# The safe velocity: the wanted one, turned aside from the other agents.
# Avoidance only steers, though, and never changes the path: with someone
# standing on a corner of it, it holds the walker there. Held up for
# HELD_UP_TIME, they walk on through until they are clear.
func _on_velocity_computed(safe_velocity: Vector3) -> void:
	var wanted := _agent.velocity
	if safe_velocity.dot(wanted) < wanted.length_squared() * 0.25:
		_held_up += get_physics_process_delta_time()
	else:
		_held_up = 0.0
	var moving := wanted if _held_up > HELD_UP_TIME else safe_velocity
	velocity.x = moving.x
	velocity.z = moving.z
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * get_physics_process_delta_time()
	move_and_slide()


# The brain thinks: the entry for the hour, then one tick of the tree.
func _think() -> void:
	entry = schedule.entry_at(Game.hour())
	_brain.tick(THINK_TIME)


# Indoors the villager is out of sight and out of everyone's way: on no
# physics layer, and no avoidance agent that others steer round.
func _set_inside(value: bool) -> void:
	inside = value
	visible = not inside
	collision_layer = 0 if inside else 4
	_agent.avoidance_enabled = not inside


# Walking, running, working or idle, with a note over the head at work,
# dots while chatting, and "!" all the way to a guard with news.
func _show_activity() -> void:
	var working := not _walking and doing == "work"
	var chatting := not _walking and doing == "chat"
	var reporting := doing == "report"
	if _walking:
		_doll.action = "run" if _speed > walk_speed else "walk"
	else:
		_doll.action = "work" if working else "idle"
	_emote.visible = working or chatting or reporting
	if reporting:
		_emote.play(&"alert")
	elif _emote.visible:
		_emote.play(&"note" if working else &"talk")
```

`scripts/villager_brain/sees_stranger.gd`, the condition:

```gdscript
# SPDX-License-Identifier: MIT
class_name SeesStranger
extends VillagerLeaf
## A condition: SUCCESS if the villager sees someone where they shouldn't
## be, inside an Area3D in the group restricted, such as the manor grounds.
## It keeps where, in the villager's stranger_at, for TellGuard. A messenger
## being caught is no news.


func tick(_delta: float) -> Status:
	if villager.inside:
		return Status.FAILURE
	for area: Area3D in get_tree().get_nodes_in_group(&"restricted"):
		for body: Node3D in area.get_overlapping_bodies():
			# Held for a catch, the messenger is taken to the inn, and the
			# area lists them till the next physics step: skip them.
			if body is Messenger and (body as Messenger).held:
				continue
			if villager.sees(body):
				villager.stranger_at = body.global_position
				return Status.SUCCESS
	return Status.FAILURE
```

`scripts/villager_brain/tell_guard.gd`, the action:

```gdscript
# SPDX-License-Identifier: MIT
class_name TellGuard
extends VillagerLeaf
## An action: runs to the nearest guard who knows of nothing yet, calls out,
## and tells them where the stranger was seen, on the event bus. RUNNING on
## the way, SUCCESS once told, FAILURE if every guard knows already.

## How near the guard the villager must be to tell them, in metres.
@export var reach := 2.0

# The guard the villager is running to, and where they last aimed.
var _guard: Guard = null
var _aim := Vector3.ZERO


func tick(_delta: float) -> Status:
	if _guard == null or not knows_nothing(_guard):
		_guard = _nearest_guard()
	if _guard == null:
		return Status.FAILURE
	villager.doing = "report"
	var to_guard := _guard.global_position - villager.global_position
	to_guard.y = 0.0
	if to_guard.length() <= reach:
		villager.stop()
		villager.face(to_guard)
		villager.call_out()
		Events.stranger_reported.emit(villager.stranger_at, _guard)
		_guard = null
		return Status.SUCCESS
	# After them, and after them again once they have walked on a metre.
	if not villager.is_walking() or _aim.distance_to(_guard.global_position) > 1.0:
		_aim = _guard.global_position
		villager.walk_to(_aim, villager.run_speed)
	return Status.RUNNING


func interrupt() -> void:
	_guard = null
	villager.stop()


## Whether a guard knows of nothing yet: not chasing anyone, and their
## suspicion meter empty.
static func knows_nothing(guard: Guard) -> bool:
	return not guard.alarmed and guard.suspicion <= 0.0


# The nearest guard who knows of nothing yet, or null.
func _nearest_guard() -> Guard:
	var nearest: Guard = null
	var best := INF
	for guard: Guard in get_tree().get_nodes_in_group(&"guards"):
		var distance := guard.global_position.distance_to(villager.global_position)
		if knows_nothing(guard) and distance < best:
			best = distance
			nearest = guard
	return nearest
```

**Why it works:** `Report` comes after `Flee` and before
`FollowSchedule`, so each tick the Selector asks it before the schedule.
The moment `SeesStranger` succeeds, the Selector interrupts whatever the
schedule was doing and `TellGuard` runs. The Sequence then carries on from
`TellGuard` without asking `SeesStranger` again, so the villager keeps
running after the messenger is out of sight. When every guard knows
already, `TellGuard` fails, the Selector goes on to `FollowSchedule`, and
the villager goes back to work instead of running about. The villager
doesn't reach into the guard: `TellGuard` names the guard on the bus, and
that guard alone takes it as a noise heard at the place. A glimpse still
fades as the guard creeps closer, as in step 13, but a place they heard of
is worth the walk, so `Suspicious` holds the meter until they are there.

`SeesStranger` skips a messenger held for a catch. The village moves them
to the inn while they are held, and an Area3D updates its list of bodies
only on the next physics step: for that moment the grounds would still
list them, right beside the innkeeper.

**Screenshot:** ![map.tscn with ManorGrounds and its Shape boxed in the Scene dock: the box fills the manor grounds inside the wall and the hedges, and the Inspector's Collision Layer (none) and Mask (2) are boxed](../../docs/img/08/step-23.png)

The branch, the eyes and the voice:

![villager.tscn with TellGuard selected: Call, Ray, Report, SeesStranger and TellGuard boxed in the Scene dock, and TellGuard's Reach of 2 boxed in the Inspector](../../docs/img/08/step-23-brain.png)

**Checkpoint:** press **F5**, choose **New Game**, walk north across the
square and in at the manor gate. The baker and the fruit seller see you
through the gate from their stalls. With "!" over their heads they run,
the fruit seller to the market guard and the baker in at the gate to the
manor watch, and each calls out on reaching them. Each guard turns, "?"
over their head, and walks all the way to where you stood. Leave by the
gate before they come; by then the sellers are back at their stalls.
Then go in again through the gap in the hedge on the
grounds' east side: no villager can see you there, so only the manor
watch's own eyes matter.

![Ten in the morning: the messenger stands inside the manor gate, at the manor's door; the baker, "!" over their head, hurries from their stall toward the gate to tell the manor watch, out of the picture beyond the wall, and the fruit seller, "!" too, sets off from the fruit stall for the market guard, whose cone lies across the square](../../docs/img/08/step-23-game.png)

**If it goes wrong:**

- *Nobody notices you in the grounds.* `ManorGrounds` lists no one: its
  **Mask** must be 2, the messenger's layer, and it must be in the group
  `restricted`, spelt the same.
- *Villagers see you but never run.* `Report` went in last, below
  `Wander`. `FollowSchedule` and `Wander` hardly ever fail, so the
  Selector never gets to a branch after them: drag `Report` up between
  `Flee` and `FollowSchedule`.
- *The guard turns, takes a step or two and gives up.* `suspicious.gd`
  is still step 13's: the meter drains on the way. Use the code above.

**Solution:** [solutions/step-23/](solutions/step-23/)

### Step 24: Three letters

**Goal:** the satchel holds three invitations, for the baker, the miller
and the housekeeper; the HUD says where each of them is now, from their
schedule; and the manor gate shuts at night, its piece of the navigation
mesh switched off, so everyone finds the way round.

**Nodes and settings:**

1. **The scripts.** Replace `scripts/game.gd`, `scripts/villager.gd`,
   `scripts/villager_brain/sees_stranger.gd`, `scripts/messenger.gd`,
   `scripts/hud.gd`, `scripts/map.gd` and `scripts/village.gd` with their
   code from below, and create `scripts/gate.gd`. `map.gd` uses the new
   `Gate` class, so make `gate.gd` before you paste it.
2. **No more door.** Open `village.tscn`, delete `BakerDoor` and save.
   Then, in the FileSystem dock, delete `scripts/recipient.gd`: nothing
   uses it now. Delete the node first: a scene that names a missing script
   won't open without a fuss.
3. **The gate.** Make a new scene with a **StaticBody3D** root named
   `Gate`, attach `scripts/gate.gd` and save it as `scenes/gate.tscn`.
   Set **Collision > Layer** to 5 only and **Mask** to none. Add:

   | Node | Type | Parent | Settings |
   | --- | --- | --- | --- |
   | `Shape` | CollisionShape3D | `Gate` | **Position** (0, 1, 0); **Shape** New BoxShape3D, **Size** (4.5, 2, 0.5) |
   | `LeafWest` | Node3D | `Gate` | **Position** (−2.2, 0, 0), the west hinge |
   | `Top` | MeshInstance3D | `LeafWest` | **Position** (1.1, 1.75, 0); **Mesh** New BoxMesh, **Size** (2.2, 0.1, 0.08); **Material Override** `tex_iron.tres` |
   | `Bottom` | MeshInstance3D | `LeafWest` | **Position** (1.1, 0.25, 0); the same mesh and material |
   | `Bar1` | MeshInstance3D | `LeafWest` | **Position** (0.1, 0.95, 0); **Mesh** New BoxMesh, **Size** (0.06, 1.8, 0.06); **Material Override** `tex_iron.tres` |
   | `Bar2` to `Bar5` | MeshInstance3D | `LeafWest` | duplicates of `Bar1` (**Ctrl+D**) at **Position** x 0.6, 1.1, 1.6 and 2.1 |
   | `LeafEast` | Node3D | `Gate` | a duplicate of `LeafWest` at **Position** (2.2, 0, 0), **Rotation** (0, 180, 0): the east hinge, its bars reaching back to the middle |
   | `Creak` | AudioStreamPlayer3D | `Gate` | **Position** (0, 1, 0); **Stream** `sfx_door.wav`; **Bus** SFX |

   To share a mesh, click the **Mesh** arrow on `Top` and choose **Copy**,
   then **Paste** it on `Bottom`. Save.
4. **The gate in the map.** Open `map.tscn` and drag `gate.tscn` onto
   `Map`: name it `ManorGate` and put it at (0, 0, −13), in the gap
   between `WallSouth2` and `WallSouth3`. Then add a
   **NavigationRegion3D** child of `Map` named `GatePath`, below
   `Navigation`, and untick its **Enabled**: the scene starts at night.
   Give it **Navigation Mesh** New NavigationMesh and click the mesh to
   open it:

   | Section | Setting | Value |
   | --- | --- | --- |
   | Geometry | **Parsed Geometry Type** | Static Colliders |
   | Geometry | **Collision Mask** | layer 1 only |
   | Geometry | **Source Geometry Mode** | Group With Children (its group, `navigation_mesh_source_group`, is the one `Map` is in) |
   | Cells | **Border Size** | 1 m |
   | Filters | **Baking AABB** | position (−2.5, −1, −14.75), size (5, 4, 3.75) |

   Select `ManorGate` and set **Path** to `GatePath`. Now bake both: select
   `Navigation` and click **Bake NavigationMesh**, and the main mesh
   stops on both sides of the shut gate. Then select `GatePath` and click
   **Bake NavigationMesh**: a strip 3 m wide through the gateway, from z
   −13.75 to −12, appears in the gap. Save.
5. **The messenger.** Open `messenger.tscn`, select `Messenger` and tick
   layer 5 in its **Collision > Mask** too, beside 1. Save.
6. **The village.** Open `village.tscn` and add:

   | Node | Type | Parent | Settings |
   | --- | --- | --- | --- |
   | `Letters` | PanelContainer | `Hud` | drag it just below `Status`; in the anchor menu pick **Top Right**, then set **Layout > Transform > Position** (264, 34) and **Size** (50, 16); **Mouse > Filter** Ignore; **Theme** `assets/ui/ui_kit.tres` |
   | `List` | VBoxContainer | `Letters` | **Theme Overrides > Constants > Separation** 0 |
   | `DeliverSound` | AudioStreamPlayer | `Village` | **Stream** `sfx_deliver.wav`; **Bus** SFX |
   | `BridgeGuard` | `guard.tscn` | `Village` | **Position** (19, 0, −2.2); **Route** `BridgeRoute`, once you have made it |
   | `BridgeRoute` | Node3D | `Village` | |
   | `Post` | Marker3D with `scripts/route_point.gd` | `BridgeRoute` | **Position** (19, 0, −2.2), **Rotation** (0, 90, 0): facing west, down the road; **Wait** 4; **Look Round** on |

   `List` starts empty: the HUD adds a row for each letter, and the panel
   grows to the left to fit them. The bridge guard keeps one post at the
   west end of the bridge, facing the road from the market. Save.

**Code:** `scripts/game.gd`, with three people on the list:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the time of day, how
## many times a guard has caught the messenger, the letters delivered, and
## the safe spot where Continue puts the messenger. It also keeps the clock:
## the village moves it on while it plays, and every hour it tells whoever
## listens. An autoload, reached as Game.

## The clock reached a new hour: 9 at nine o'clock, 24 at midnight.
signal hour_changed(hour: int)

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The hour a run starts at: eight in the morning.
const START_HOUR := 8.0
## The hour the clock stops at, and the run is lost: midnight.
const MIDNIGHT := 24.0
## Real seconds in one hour of the game's day: from 08:00, midnight comes
## after 8 minutes.
const HOUR_SECONDS := 30.0
## Who the satchel holds letters for, as each villager's person says.
## Delivering them all wins.
const RECIPIENTS: Array[String] = ["baker", "miller", "housekeeper"]
## The hours the sun rises and sets. In between, it is day.
const SUNRISE := 6.0
const SUNSET := 20.0


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: eight in the morning, never caught, every letter still in the
	# satchel, at the inn.
	Saves.defaults = {"hour": START_HOUR, "caught": 0, "letters": [], "spot": "Inn"}


## The time of day in hours: 19.5 is half past seven in the evening.
func hour() -> float:
	return float(Saves.state.get("hour", START_HOUR))


func set_hour(value: float) -> void:
	Saves.state["hour"] = value


## Whether the sun is up at a time of day, in hours.
func is_day(hours: float) -> bool:
	var time := fposmod(hours, 24.0)
	return time >= SUNRISE and time < SUNSET


## Moves the clock on by some real seconds, never past midnight, and fires
## hour_changed when that reaches a new hour.
func pass_time(seconds: float) -> void:
	var before := floori(hour())
	set_hour(minf(hour() + seconds / HOUR_SECONDS, MIDNIGHT))
	var now := floori(hour())
	if now != before:
		hour_changed.emit(now)


## How many times a guard has caught the messenger.
func caught() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("caught", 0))


func add_catch() -> void:
	Saves.state["caught"] = caught() + 1


## The people who have had their letter, by name: "baker".
func letters() -> Array[String]:
	var out: Array[String] = []
	for recipient: Variant in Saves.state.get("letters", []):
		out.append(str(recipient))
	return out


## Records that a person has had their letter.
func deliver(recipient: String) -> void:
	var delivered := letters()
	if recipient not in delivered:
		delivered.append(recipient)
	Saves.state["letters"] = delivered


## Whether every letter in the satchel has been delivered.
func all_delivered() -> bool:
	var delivered := letters()
	for recipient in RECIPIENTS:
		if recipient not in delivered:
			return false
	return true


## The safe spot Continue puts the messenger at, by its marker's name: Inn.
func spot() -> StringName:
	return StringName(str(Saves.state.get("spot", "Inn")))


func set_spot(spot_name: StringName) -> void:
	Saves.state["spot"] = String(spot_name)


## The time as a clock shows it: 19.5 is "19:30".
func clock_text(hours: float) -> String:
	var whole := floori(hours)
	var minutes := floori((hours - whole) * 60.0 + 0.001)
	return "%02d:%02d" % [whole % 24, minutes]
```

`scripts/villager.gd`, which now knows whether a letter is coming:

```gdscript
# SPDX-License-Identifier: MIT
class_name Villager
extends CharacterBody3D
## A villager who keeps a daily Schedule. Their Brain, a behavior tree of
## child nodes, decides what they do, ten times a second: step out of a
## chase's way, or else run to tell a guard of a stranger they see where no
## one should be, or else go to the place of the entry for the hour, a
## Marker3D in the group places, and work or chat there facing the way the
## marker points, or go in at home; or else stroll near the place. This
## script is the body the brain drives: it walks and runs, sees, calls out,
## opens the door, and shows what the villager is doing. The village is laid
## out from the clock: a villager starts where their schedule puts them at
## that hour. Walking, they step round the other people on the way.

## Avoidance priorities: an agent ignores those with a lower one, so walkers
## go round anyone standing still, who keeps their place.
const STANDING_PRIORITY := 1.0
const WALKING_PRIORITY := 0.5
## How long a walker gets nowhere before walking on through, in seconds.
const HELD_UP_TIME := 1.0
## How often the brain thinks, in seconds: ten times a second.
const THINK_TIME := 0.1
## How near a point counts as there, along the ground, in metres.
const ARRIVE_DISTANCE := 0.6
## How high on a body the villager looks for it: the messenger's chest.
const TARGET_HEIGHT := 1.0

## Who the villager is: "baker", "miller", "housekeeper" or another name.
@export var person := ""
## Their day.
@export var schedule: Schedule
## Their clothes: a SpriteFrames for each of the doll's layers. With no hat,
## the Hat layer is hidden.
@export var body: SpriteFrames
@export var outfit: SpriteFrames
@export var hair: SpriteFrames
@export var hat: SpriteFrames
## How fast they walk and run, in metres a second.
@export var walk_speed := 1.5
@export var run_speed := 3.5
## How far the villager notices someone, in metres. They aren't on watch, so
## they have no cone: they notice anyone that near whom no wall hides.
@export var sight := 10.0

## The schedule entry the villager follows now.
var entry: ScheduleEntry = null
## Whether they are at home, indoors and out of sight.
var inside := false
## What they are doing: "work", "chat" or "home" where they stand, "report"
## on the way to a guard, or "" for nothing. The brain's actions set it; the
## doll and the emote show it.
var doing := ""
## Where the villager last saw someone where they shouldn't be. One leaf of
## the brain writes it and another tells it to a guard.
var stranger_at := Vector3.ZERO

# Whether they are on their way somewhere, and how fast.
var _walking := false
var _speed := 1.5
# How long avoidance has held them up, in seconds.
var _held_up := 0.0
# Seconds since the brain last thought, less what it has caught up on.
var _since_think := 0.0

@onready var _agent: NavigationAgent3D = $Agent
@onready var _doll: Doll = $Doll
@onready var _emote: AnimatedSprite3D = $Emote
@onready var _door: AudioStreamPlayer3D = $Door
@onready var _call: AudioStreamPlayer3D = $Call
@onready var _ray: RayCast3D = $Ray
@onready var _brain: BTNode = $Brain


# The clothes go on as the villager enters the tree, before the doll's own
# _ready() starts its layers playing.
func _enter_tree() -> void:
	var clothes: Dictionary[String, SpriteFrames] = {
		"Body": body, "Outfit": outfit, "Hair": hair, "Hat": hat,
	}
	for layer: String in clothes:
		var sprite := get_node("Doll/" + layer) as AnimatedSprite3D
		sprite.sprite_frames = clothes[layer]
		sprite.visible = clothes[layer] != null


func _ready() -> void:
	_agent.velocity_computed.connect(_on_velocity_computed)
	# Laid out from the clock: at the place of the entry that holds now, and
	# indoors already if that is home. Then the brain thinks once, at once.
	entry = schedule.entry_at(Game.hour())
	var place := place_of(entry)
	global_position = place.global_position
	settle(place)
	_set_inside(entry.activity == "home")
	_think()


## The Marker3D in the group places that an entry names, or null.
func place_of(at: ScheduleEntry) -> Marker3D:
	for place: Marker3D in get_tree().get_nodes_in_group(&"places"):
		if place.name == at.place:
			return place
	return null


## Walks to a point, or runs at run_speed, coming out of doors first if
## they are in.
func walk_to(point: Vector3, speed := walk_speed) -> void:
	if inside:
		_set_inside(false)
		_door.play()
	_agent.target_position = point
	_walking = true
	_speed = speed


## Stops walking, where they stand.
func stop() -> void:
	_walking = false


func is_walking() -> bool:
	return _walking


## Whether they are walking to a point.
func is_heading_for(point: Vector3) -> bool:
	return _walking and _agent.target_position.is_equal_approx(point)


## Whether they stand at a point, within ARRIVE_DISTANCE along the ground.
func is_at(point: Vector3) -> bool:
	var along_ground := Vector2(point.x - global_position.x, point.z - global_position.z)
	return along_ground.length() <= ARRIVE_DISTANCE


## Turns the way a place's marker points (its −Z).
func settle(place: Marker3D) -> void:
	face(-place.global_basis.z)


## Turns to face a direction along the ground.
func face(direction: Vector3) -> void:
	direction.y = 0.0
	if not direction.is_zero_approx():
		_doll.heading = direction.normalized()


## Goes in at their door, out of sight.
func go_in() -> void:
	if not inside:
		_set_inside(true)
		_door.play()


## Whether the villager sees target: within sight along the ground, and no
## wall between their eyes and its chest. (Not called body: that name is
## taken, by the doll's body frames above.)
func sees(target: Node3D) -> bool:
	var to_target := target.global_position - global_position
	if Vector2(to_target.x, to_target.z).length() > sight:
		return false
	_ray.target_position = _ray.to_local(target.global_position + Vector3.UP * TARGET_HEIGHT)
	_ray.force_raycast_update()
	return not _ray.is_colliding()


## Calls out, for a guard to hear.
func call_out() -> void:
	_call.play()


## Whether the satchel still holds a letter for this villager.
func expects_letter() -> bool:
	return person in Game.RECIPIENTS and person not in Game.letters()


## The nearest guard chasing someone (alarmed) within `within` metres, or
## null.
func nearest_chase(within: float) -> Guard:
	var nearest: Guard = null
	var best := within
	for guard: Guard in get_tree().get_nodes_in_group(&"guards"):
		var distance := guard.global_position.distance_to(global_position)
		if guard.alarmed and distance <= best:
			best = distance
			nearest = guard
	return nearest


# The brain thinks every THINK_TIME, keeping the time left over so that
# it thinks ten times a second whatever the frame rate, and once more the
# moment the villager arrives somewhere. The villager says which way they
# want to go; avoidance answers with a safe velocity in velocity_computed,
# which moves them.
func _physics_process(delta: float) -> void:
	_since_think += delta
	if _since_think >= THINK_TIME:
		_since_think -= THINK_TIME
		_think()
	var direction := Vector3.ZERO
	if _walking:
		if _agent.is_navigation_finished():
			_walking = false
			_think()
		else:
			var next := _agent.get_next_path_position() - global_position
			direction = Vector3(next.x, 0.0, next.z).normalized()
	# Standing at their place, a villager has the right of way: walkers go
	# round them. Two walkers share the stepping aside.
	var standing := direction.is_zero_approx()
	_agent.avoidance_priority = STANDING_PRIORITY if standing else WALKING_PRIORITY
	_agent.velocity = direction * _speed
	if not standing:
		_doll.heading = direction
	_show_activity()


# The safe velocity: the wanted one, turned aside from the other agents.
# Avoidance only steers, though, and never changes the path: with someone
# standing on a corner of it, it holds the walker there. Held up for
# HELD_UP_TIME, they walk on through until they are clear.
func _on_velocity_computed(safe_velocity: Vector3) -> void:
	var wanted := _agent.velocity
	if safe_velocity.dot(wanted) < wanted.length_squared() * 0.25:
		_held_up += get_physics_process_delta_time()
	else:
		_held_up = 0.0
	var moving := wanted if _held_up > HELD_UP_TIME else safe_velocity
	velocity.x = moving.x
	velocity.z = moving.z
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * get_physics_process_delta_time()
	move_and_slide()


# The brain thinks: the entry for the hour, then one tick of the tree.
func _think() -> void:
	entry = schedule.entry_at(Game.hour())
	_brain.tick(THINK_TIME)


# Indoors the villager is out of sight and out of everyone's way: on no
# physics layer, and no avoidance agent that others steer round.
func _set_inside(value: bool) -> void:
	inside = value
	visible = not inside
	collision_layer = 0 if inside else 4
	_agent.avoidance_enabled = not inside


# Walking, running, working or idle, with a note over the head at work,
# dots while chatting, and "!" all the way to a guard with news.
func _show_activity() -> void:
	var working := not _walking and doing == "work"
	var chatting := not _walking and doing == "chat"
	var reporting := doing == "report"
	if _walking:
		_doll.action = "run" if _speed > walk_speed else "walk"
	else:
		_doll.action = "work" if working else "idle"
	_emote.visible = working or chatting or reporting
	if reporting:
		_emote.play(&"alert")
	elif _emote.visible:
		_emote.play(&"note" if working else &"talk")
```

`scripts/villager_brain/sees_stranger.gd`: someone waiting for a letter
doesn't tell on the messenger who brings it:

```gdscript
# SPDX-License-Identifier: MIT
class_name SeesStranger
extends VillagerLeaf
## A condition: SUCCESS if the villager sees someone where they shouldn't
## be, inside an Area3D in the group restricted, such as the manor grounds.
## It keeps where, in the villager's stranger_at, for TellGuard. A messenger
## being caught is no news, and a villager waiting for a letter doesn't tell
## on the messenger who brings it.


func tick(_delta: float) -> Status:
	if villager.inside or villager.expects_letter():
		return Status.FAILURE
	for area: Area3D in get_tree().get_nodes_in_group(&"restricted"):
		for body: Node3D in area.get_overlapping_bodies():
			# Held for a catch, the messenger is taken to the inn, and the
			# area lists them till the next physics step: skip them.
			if body is Messenger and (body as Messenger).held:
				continue
			if villager.sees(body):
				villager.stranger_at = body.global_position
				return Status.SUCCESS
	return Status.FAILURE
```

`scripts/messenger.gd`, which hands letters to villagers, out of doors:

```gdscript
# SPDX-License-Identifier: MIT
class_name Messenger
extends CharacterBody3D
## The messenger, the player's character. They walk the way the stick or keys
## point, as the camera sees it: up walks away from the camera, whichever way
## it looks. Holding run makes them run, and running is loud: every running
## footstep is a noise on the event bus. Next to someone waiting for a
## letter, interact delivers it; next to a haystack or a barrel, it hides
## them in it, and interact again brings them out. At night, a lamp or a lit
## window shows them to the guards from further off. They are an obstacle
## to the people of the village, who step out of their way.

## Says what interact does where the messenger is now: "Deliver", "Hide",
## "Come out", or "" for nothing.
signal prompt_changed(text: String)

## How far apart footsteps are, walking and running, in metres.
const WALK_STRIDE := 0.8
const RUN_STRIDE := 1.25

## Walking and running speed, in metres a second.
@export var walk_speed := 2.5
@export var run_speed := 5.0
## How far away a guard hears a running footstep, in metres.
@export var run_noise := 8.0
## How near a recipient, or the middle of a hiding spot, the messenger must
## be to deliver or hide, in metres.
@export var reach := 1.8

## The hiding spot the messenger is in, or null.
var hiding_in: HidingSpot = null
## Whether something holds the messenger still, such as a catch: then they
## neither walk nor answer interact.
var held := false

# Metres walked since the last footstep.
var _stride := 0.0
# Where the messenger stood before hiding, to come out there.
var _came_from := Vector3.ZERO
# What the prompt says now.
var _prompt := ""

@onready var _doll: Doll = $Doll
@onready var _step: AudioStreamPlayer3D = $Step
@onready var _step_run: AudioStreamPlayer3D = $StepRun
@onready var _obstacle: NavigationObstacle3D = $Obstacle


func _unhandled_input(event: InputEvent) -> void:
	if held or not event.is_action_pressed(&"interact"):
		return
	var recipient := recipient_in_reach()
	var spot := spot_in_reach()
	if hiding_in != null:
		come_out()
	elif recipient != null:
		deliver(recipient)
	elif spot != null:
		hide_in(spot)
	else:
		return
	get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	if hiding_in == null and not held:
		_walk(delta)
	# Knowing where the messenger is heading, people step aside in time.
	_obstacle.velocity = velocity
	_show_prompt()


## Holds the messenger still, standing, or lets them go again.
func hold(still: bool) -> void:
	held = still
	velocity = Vector3.ZERO
	_doll.action = "idle"


## The nearest villager within reach, out of doors, whose letter is still
## in the satchel, or null.
func recipient_in_reach() -> Villager:
	var nearest: Villager = null
	var best := reach
	for villager: Villager in get_tree().get_nodes_in_group(&"villagers"):
		var distance := _flat_distance(villager.global_position)
		if villager.expects_letter() and not villager.inside and distance <= best:
			best = distance
			nearest = villager
	return nearest


## Hands a villager their letter, facing them, and says so on the event bus.
func deliver(recipient: Villager) -> void:
	_doll.heading = recipient.global_position - global_position
	Events.letter_delivered.emit(recipient.person)
	# The letter is out of the satchel now, so the prompt changes at once: the
	# last letter pauses the game before another physics frame comes.
	_show_prompt()


## The nearest empty hiding spot within reach, or null.
func spot_in_reach() -> HidingSpot:
	var nearest: HidingSpot = null
	var best := reach
	for spot: HidingSpot in get_tree().get_nodes_in_group(&"hiding_spots"):
		var distance := _flat_distance(spot.global_position)
		if spot.occupant == null and distance <= best:
			best = distance
			nearest = spot
	return nearest


## Climbs into a hiding spot. Inside, the messenger is invisible, on no
## physics layer and no obstacle, so no guard's sight finds them.
func hide_in(spot: HidingSpot) -> void:
	hiding_in = spot
	spot.occupant = self
	spot.rustle()
	_came_from = global_position
	velocity = Vector3.ZERO
	visible = false
	collision_layer = 0
	_obstacle.avoidance_enabled = false
	# The camera follows the messenger, so it looks at the hiding spot.
	global_position = spot.global_position


## Climbs out again, where they climbed in.
func come_out() -> void:
	hiding_in.occupant = null
	hiding_in.rustle()
	hiding_in = null
	global_position = _came_from
	visible = true
	collision_layer = 2
	_obstacle.avoidance_enabled = true


## Whether the messenger stands in a night light's pool: under a lit lamp or
## before a lit window, where a guard sees them from as far as by day. Each
## night light is an Area3D in the group night_lights, shown only at night.
func in_light() -> bool:
	for light: Area3D in get_tree().get_nodes_in_group(&"night_lights"):
		if light.is_visible_in_tree() and light.overlaps_body(self):
			return true
	return false


func _walk(delta: float) -> void:
	var input := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	var direction := _from_camera(input)
	var running := Input.is_action_pressed(&"run")
	var speed := run_speed if running else walk_speed
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * delta
	move_and_slide()
	if direction.is_zero_approx():
		_doll.action = "idle"
		_stride = 0.0
	else:
		_doll.action = "run" if running else "walk"
		_doll.heading = direction
		_footsteps(delta, running)


# Counts the metres walked and plays a footstep every stride. A running
# footstep is also a noise, for the guards to hear.
func _footsteps(delta: float, running: bool) -> void:
	_stride += Vector2(velocity.x, velocity.z).length() * delta
	if _stride < (RUN_STRIDE if running else WALK_STRIDE):
		return
	_stride = 0.0
	if running:
		_step_run.play()
		Events.noise_made.emit(global_position, run_noise)
	else:
		_step.play()


# Tells the HUD when what interact would do changes.
func _show_prompt() -> void:
	var text := _what_interact_does()
	if text != _prompt:
		_prompt = text
		prompt_changed.emit(text)


# What interact would do now, in the order _unhandled_input() tries.
func _what_interact_does() -> String:
	if held:
		return ""
	if hiding_in != null:
		return "Come out"
	if recipient_in_reach() != null:
		return "Deliver"
	if spot_in_reach() != null:
		return "Hide"
	return ""


# How far a point is from the messenger, measured on the ground.
func _flat_distance(to: Vector3) -> float:
	return Vector2(to.x - global_position.x, to.z - global_position.z).length()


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

`scripts/hud.gd`, with a row for each letter:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The village's HUD: the time, with the sun or the moon, at the top left; at
## the top right the satchel, full until every letter is delivered, and how
## many times a guard has caught the messenger, and under them a row for
## each letter: who it is for and where to find them now; at the bottom
## right, what interact does where the messenger stands. Under them all, a
## black Fade can darken the whole village.

## How long the screen takes to go black, or to clear, in seconds.
const FADE_TIME := 0.4

## A letter's icon while it is in the satchel, and once it is delivered.
@export var letter_icon: Texture2D
@export var letter_done_icon: Texture2D
## The sky's icon by day and by night.
@export var sun_icon: Texture2D
@export var moon_icon: Texture2D

@onready var _fade: ColorRect = $Fade
@onready var _time: Label = $Clock/Row/Time
@onready var _sky: TextureRect = $Clock/Row/Sky
@onready var _letter: TextureRect = $Status/Row/Letter
@onready var _catches: Label = $Status/Row/Catches
@onready var _letters: VBoxContainer = $Letters/List
@onready var _prompt: PanelContainer = $Prompt
@onready var _deliver_hint: PromptHint = $Prompt/Deliver
@onready var _hide_hint: PromptHint = $Prompt/Hide
@onready var _out_hint: PromptHint = $Prompt/ComeOut


## Shows the time of day, in hours: 19.5 shows "19:30", with the moon.
func show_time(hours: float) -> void:
	_time.text = Game.clock_text(hours)
	_sky.texture = sun_icon if Game.is_day(hours) else moon_icon


## Shows the satchel as still holding letters, or every one delivered.
func show_letter(delivered: bool) -> void:
	_letter.texture = letter_done_icon if delivered else letter_icon


## Shows one letter's row: who it is for and where to find them, such as
## "Miller: mill", or "Miller: delivered" with the delivered icon. The first
## call for a person adds their row.
func show_recipient(person: String, where: String, delivered: bool) -> void:
	var row := _letters.get_node_or_null(person) as HBoxContainer
	if row == null:
		row = HBoxContainer.new()
		row.name = person
		row.add_theme_constant_override(&"separation", 2)
		row.add_child(TextureRect.new())
		var label := Label.new()
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(label)
		_letters.add_child(row)
	(row.get_child(0) as TextureRect).texture = letter_done_icon if delivered else letter_icon
	(row.get_child(1) as Label).text = "%s: %s" % [person.capitalize(), "delivered" if delivered else where]


## Shows how many times a guard has caught the messenger.
func show_catches(count: int) -> void:
	_catches.text = str(count)


## Shows what interact does, "Deliver", "Hide" or "Come out", or no prompt
## for "".
func show_prompt(text: String) -> void:
	_prompt.visible = text != ""
	_deliver_hint.visible = text == "Deliver"
	_hide_hint.visible = text == "Hide"
	_out_hint.visible = text == "Come out"


## Turns the screen black, or clears it again. Await it to wait until it has.
func fade(to_black: bool) -> void:
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", 1.0 if to_black else 0.0, FADE_TIME)
	await tween.finished
```

`scripts/gate.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Gate
extends StaticBody3D
## A gate of iron bars, open by day and shut at night. Its two leaves swing
## on their hinges. Shut, it stops the messenger, whose mask holds its layer,
## 5, and its piece of the navigation mesh, `path`, is off, so guards and
## villagers find their way round. Bars hide no one, so the gate is on no
## layer that sight looks along.

## The navigation mesh piece through the gateway: on while the gate is open.
@export var path: NavigationRegion3D
## How long the leaves take to swing, in seconds.
@export var swing_time := 1.5

## Whether the gate stands open. The scene keeps it shut.
var is_open := false

@onready var _shape: CollisionShape3D = $Shape
@onready var _west: Node3D = $LeafWest
@onready var _east: Node3D = $LeafEast
@onready var _creak: AudioStreamPlayer3D = $Creak


## Opens or shuts the gate, the leaves swinging, or at once, with no sound.
func set_open(open: bool, at_once := false) -> void:
	if open == is_open:
		return
	is_open = open
	_shape.set_deferred(&"disabled", open)
	path.enabled = open
	# Open, both leaves lie back against the outside of the wall, each
	# swinging a quarter turn.
	var west := -90.0 if open else 0.0
	var east := 270.0 if open else 180.0
	if at_once:
		_west.rotation_degrees.y = west
		_east.rotation_degrees.y = east
		return
	_creak.play()
	var tween := create_tween().set_parallel()
	tween.tween_property(_west, "rotation_degrees:y", west, swing_time)
	tween.tween_property(_east, "rotation_degrees:y", east, swing_time)
```

`scripts/map.gd`, which opens the gate by day:

```gdscript
# SPDX-License-Identifier: MIT
class_name Map
extends Node3D
## The village's ground, buildings and light, used by the village and by the
## title's backdrop. show_hour() lights it for a time of day: the sun crosses
## the sky from sunrise to sunset, then the moon does, and the light and the
## sky change colour with the hour. At night the lamps and the windows light
## up, the nodes in the group night_lights, and the manor gate shuts.

## How high the sun and the moon climb, in degrees above the horizon.
const HIGHEST := 60.0
## The light's colour through the day, by hour. Its brightness is in the
## colour: it is dark at sunset, as the moon takes the sun's place on the
## other side of the sky, and again at sunrise, so the swap is never seen.
const LIGHT_COLORS: Dictionary[float, Color] = {
	0.0: Color(0.35, 0.42, 0.6),
	6.0: Color(0.15, 0.13, 0.18),
	7.0: Color(1.0, 0.65, 0.4),
	9.0: Color(1.0, 0.95, 0.85),
	18.0: Color(1.0, 0.92, 0.8),
	19.25: Color(1.0, 0.55, 0.3),
	20.0: Color(0.15, 0.13, 0.18),
	21.0: Color(0.35, 0.42, 0.6),
}
## The sky's colour overhead through the day, by hour.
const SKY_COLORS: Dictionary[float, Color] = {
	0.0: Color(0.04, 0.06, 0.14),
	6.0: Color(0.1, 0.1, 0.2),
	7.0: Color(0.45, 0.5, 0.68),
	9.0: Color(0.385, 0.454, 0.55),
	18.0: Color(0.385, 0.454, 0.55),
	19.25: Color(0.33, 0.33, 0.52),
	20.0: Color(0.12, 0.12, 0.25),
	21.0: Color(0.04, 0.06, 0.14),
}

var _light_colors := _gradient(LIGHT_COLORS)
var _sky_colors := _gradient(SKY_COLORS)
# The hour the light was last set for.
var _shown := -1.0

@onready var _sun: DirectionalLight3D = $Sun
@onready var _gate: Gate = $ManorGate
@onready var _sky := ($Environment as WorldEnvironment).environment.sky.sky_material \
		as ProceduralSkyMaterial


## Lights the village for a time of day, in hours: 19.5 is dusk. Godot works
## out the sky's light again whenever it changes, so the light changes once a
## game minute rather than every frame.
func show_hour(hour: float) -> void:
	if absf(hour - _shown) < 1.0 / 60.0:
		return
	# The first time, the map is laid out at once: the gate swings later.
	var first := _shown < 0.0
	_shown = hour
	var at := fposmod(hour, 24.0)
	var light := _light_colors.sample(at / 24.0)
	var sky := _sky_colors.sample(at / 24.0)
	_sun.light_color = light
	_sun.rotation_degrees = _light_angle(at)
	_sky.sky_top_color = sky
	# The horizon glows with the light's colour: orange at dawn and dusk.
	_sky.sky_horizon_color = sky.lerp(light, 0.5)
	# At night the lamps and the windows light up.
	get_tree().call_group(&"night_lights", &"set_visible", not Game.is_day(hour))
	# The manor gate is open by day and shut at night.
	_gate.set_open(Game.is_day(hour), first)


# Which way the light shines at an hour: by day from the sun, by night from
# the moon, each rising in the east and setting in the west.
func _light_angle(hour: float) -> Vector3:
	# 0 as the sun or the moon rises, 1 as it sets.
	var across: float
	if Game.is_day(hour):
		across = inverse_lerp(Game.SUNRISE, Game.SUNSET, hour)
	else:
		var night_hour := hour if hour >= Game.SUNSET else hour + 24.0
		across = inverse_lerp(Game.SUNSET, Game.SUNRISE + 24.0, night_hour)
	# A light shines along its -Z: tipped down by how high it stands, and
	# turned from shining west, risen in the east, through north to east.
	return Vector3(-HIGHEST * sin(PI * across), lerpf(90.0, -90.0, across), 0.0)


# A Gradient over a day, from colours by hour: hour 0 at offset 0, 24 at 1.
static func _gradient(colors: Dictionary[float, Color]) -> Gradient:
	var gradient := Gradient.new()
	var offsets := PackedFloat32Array()
	for hour in colors:
		offsets.append(hour / 24.0)
	gradient.offsets = offsets
	gradient.colors = PackedColorArray(colors.values())
	return gradient
```

`scripts/village.gd`, which keeps the rows up to date:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The village: the scene the game plays in. It holds the map, the messenger,
## the guards and their patrol routes, the camera, the HUD and the menus. The
## messenger starts at the run's safe spot, and a save records the safe spot
## nearest to them. While the village plays, the clock runs, the light
## follows it and a bell rings each hour; at midnight the run is lost. A guard
## who catches the messenger sends them back to the inn, an hour later.
## The HUD says where each letter's recipient is, from their schedule, and
## delivering all three wins.

## How long the end's jingle plays before the end screen opens, in seconds.
const END_WAIT := 1.5
## How long a catch's jingle plays before the screen goes black, in seconds.
const CATCH_WAIT := 1.0
## What the HUD calls each place, as where to look for someone there.
## Anyone whose entry is "home" is at home.
const PLACE_NAMES: Dictionary[StringName, String] = {
	&"BakerStall": "market", &"FruitStall": "market", &"ClothStall": "market",
	&"BakerFront": "market", &"FruitFront": "market", &"Well": "well",
	&"InnDoor": "inn", &"InnYard": "inn", &"InnBench": "inn",
	&"ManorKitchen": "manor", &"Mill": "mill", &"Field": "fields", &"Barn": "barn",
}

@onready var _map: Map = $Map
@onready var _messenger: Messenger = $Messenger
@onready var _rig: Node3D = $CameraRig
@onready var _hud: Hud = $Hud
@onready var _bell: AudioStreamPlayer = $Bell
@onready var _caught_sound: AudioStreamPlayer = $CaughtSound
@onready var _lose_sound: AudioStreamPlayer = $LoseSound
@onready var _win_sound: AudioStreamPlayer = $WinSound
@onready var _deliver_sound: AudioStreamPlayer = $DeliverSound
@onready var _end_screen: EndScreen = $EndScreen


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	Game.hour_changed.connect(_on_hour_changed)
	Events.letter_delivered.connect(_on_letter_delivered)
	for guard: Guard in get_tree().get_nodes_in_group(&"guards"):
		guard.caught.connect(_on_caught)
	_messenger.prompt_changed.connect(_hud.show_prompt)
	_map.show_hour(Game.hour())
	_hud.show_time(Game.hour())
	_hud.show_letter(Game.all_delivered())
	_show_letters()
	_hud.show_catches(Game.caught())
	var spot := _find_spot(Game.spot())
	if spot != null:
		_messenger.global_position = spot.global_position
		_rig.global_position = spot.global_position
	print("NPC AI ready: slot %d, %s, caught %d, %d letters delivered, at the %s" % [
			Saves.slot, Game.clock_text(Game.hour()), Game.caught(), Game.letters().size(),
			Game.spot()])


# The clock runs while the village does: paused, neither moves.
func _process(delta: float) -> void:
	Game.pass_time(delta)
	_map.show_hour(Game.hour())
	_hud.show_time(Game.hour())


# The safe spot with this name: a Marker3D in the safe_spots group.
func _find_spot(spot_name: StringName) -> Node3D:
	for spot: Node3D in get_tree().get_nodes_in_group(&"safe_spots"):
		if spot.name == spot_name:
			return spot
	return null


# Just before a save: the safe spot nearest the messenger is where Continue
# will put them.
func _on_saving() -> void:
	var nearest: Node3D = null
	var best := INF
	for spot: Node3D in get_tree().get_nodes_in_group(&"safe_spots"):
		var distance := spot.global_position.distance_to(_messenger.global_position)
		if distance < best:
			best = distance
			nearest = spot
	if nearest != null:
		Game.set_spot(nearest.name)


# The bell rings the hour, and people move on, so the HUD says where they
# are now. Midnight, with a letter still in the satchel, loses the run.
func _on_hour_changed(hour: int) -> void:
	if hour >= Game.MIDNIGHT:
		_end_run(_lose_sound, "Midnight", "The surprise is spoiled.")
	else:
		_bell.play()
		_show_letters()


# The messenger handed over a letter: a chime, or with every letter
# delivered, the win.
func _on_letter_delivered(person: String) -> void:
	Game.deliver(person)
	_hud.show_letter(Game.all_delivered())
	_show_letters()
	if Game.all_delivered():
		_end_run(_win_sound, "Delivered", "Every invitation is out, and the surprise is safe.")
	else:
		_deliver_sound.play()


# The HUD's row for each letter: where its recipient's schedule puts them at
# this hour, or delivered.
func _show_letters() -> void:
	for villager: Villager in get_tree().get_nodes_in_group(&"villagers"):
		if villager.person not in Game.RECIPIENTS:
			continue
		var entry := villager.schedule.entry_at(Game.hour())
		var where: String = "home" if entry.activity == "home" else PLACE_NAMES.get(entry.place, String(entry.place))
		_hud.show_recipient(villager.person, where, villager.person in Game.letters())


# Ends the run: everything stops, a jingle plays, then the end screen, which
# leads back to the title.
func _end_run(jingle: AudioStreamPlayer, heading: String, message: String) -> void:
	# Paused, the guards, the messenger, the clock and the music all stand
	# still, and the pause menu stays shut, so a run that is over can't be
	# saved. The jingle's Process Mode is Always, so it plays all the same,
	# and a timer from create_timer() runs while paused too.
	get_tree().paused = true
	jingle.play()
	await get_tree().create_timer(END_WAIT).timeout
	_end_screen.open(heading, message)


# A guard caught the messenger. It costs an hour, and past 23:00 that hour is
# midnight, which ends the run. Otherwise the messenger stands still while the
# jingle plays, the screen goes black, and it clears on them back at the inn.
func _on_caught(_body: Node3D) -> void:
	Game.add_catch()
	_hud.show_catches(Game.caught())
	Game.pass_time(Game.HOUR_SECONDS)
	if Game.hour() >= Game.MIDNIGHT:
		return
	_messenger.hold(true)
	_caught_sound.play()
	# This timer pauses with the game, as the HUD's fade does.
	await get_tree().create_timer(CATCH_WAIT, false).timeout
	await _hud.fade(true)
	var inn := _find_spot(&"Inn")
	_messenger.global_position = inn.global_position
	_rig.global_position = inn.global_position
	await _hud.fade(false)
	_messenger.hold(false)
```

**Why it works:** the letters go to the villagers themselves, so the
messenger has to find them, and the HUD reads each recipient's schedule,
the same data that walks them about, so it can't disagree with where they
are. `expects_letter()` is the one question both the messenger and
`SeesStranger` ask. The main mesh was baked with the gate shut, so it
stops on both sides of the gateway; `GatePath` fills the gap, and with
**Enabled** on, the navigation server joins its edges to the main mesh's
and paths run through. Off, the gap is gone, and every path, a guard's or
a villager's, goes round by the hedge.

The two meshes meet because they are baked to meet. `GatePath`'s
**Collision Mask** leaves out layer 5, so it bakes straight through the
gate; the main mesh's has every layer, so the gate stops it. **Baking
AABB** keeps the piece to the gateway, and **Border Size** cuts it 1 m in
from each side of that box: its ends land on the main mesh's edges at z
−13.75 and −12, and its sides 0.75 m in from each post, so nobody brushes
the stone. The messenger walks with no navigation mesh at all, so the
gate's collider stops them, through layer 5 in their mask; sight looks
along layer 1 only, so the bars hide no one.

**Screenshot:** ![map.tscn with GatePath selected below Navigation and ManorGate boxed in the Scene dock: the gate stands shut in the manor wall's gap, and the Inspector shows GatePath's navigation mesh with Collision Mask (layer 1), Source Geometry Mode and Border Size (1 m) boxed](../../docs/img/08/step-24.png)

Further down the same mesh, the box it bakes in:

![The same view, the Inspector scrolled to the mesh's Filters, with Baking AABB boxed: position (−2.5, −1, −14.75), size (5, 4, 3.75)](../../docs/img/08/step-24-filter.png)

The gate scene:

![gate.tscn: two leaves of iron bars, shut, with Gate, Shape, LeafWest, LeafEast and Creak boxed in the Scene dock, and the Inspector's Collision Layer (5) and Mask (none) boxed](../../docs/img/08/step-24-gate.png)

The bridge guard's post:

![village.tscn with Post selected at the west end of the bridge, over the stream: BridgeGuard and BridgeRoute's Post boxed in the Scene dock, and the Inspector's Wait (4 s) and Look Round (on) boxed, with Rotation y 90](../../docs/img/08/step-24-village.png)

And the HUD's new panel:

![village.tscn in the 2D view with Letters selected under the satchel's panel: Letters, List and DeliverSound boxed in the Scene dock, and the Inspector's Anchors Preset (Top Right) and Position (264, 34) boxed](../../docs/img/08/step-24-hud.png)

**Checkpoint:** press **F5** and choose **New Game**. Under the satchel
the HUD lists the letters: *Baker: market*, *Miller: mill*,
*Housekeeper: well*. Walk behind the baker's stall: the prompt says
**Deliver**. Press `interact`: a chime, and the baker's row reads
*delivered*; the prompt goes, as the baker has their letter. Beside the
fruit seller there is no prompt at all. Now the mill, over the stream:
the bridge guard faces the road from the market and sees you on it. Keep
north instead: walk east along the manor wall to the stream, then down the
bank behind the guard and over the bridge, and give the miller their
letter at the mill. From 18:00 the housekeeper works in the manor kitchen: walk in at
the gate and give her the last letter; she sees you in the grounds but
says nothing, since you bring her letter. The win jingle plays and the end
screen says *Delivered*. Play again and wait for 20:00 by the gate: the
leaves swing shut with a creak, and they stop you; the way in now is the
gap in the east hedge.

![Ten in the morning, the camera turned round to look south past the open manor gate: behind the baker's stall the messenger stands beside the baker, the prompt says Space Deliver, and under the satchel the Letters panel lists Baker: market, Miller: mill and Housekeeper: well](../../docs/img/08/step-24-game.png)

![Half past nine at night before the manor gate, shut, lamps lit either side: the Letters panel says Baker: home, Miller: delivered, with a ticked letter, and Housekeeper: manor](../../docs/img/08/step-24-game-night.png)

**If it goes wrong:**

- *At night the guards and villagers still walk through the shut gate.*
  `Navigation` was baked before `ManorGate` was in the map, so the main
  mesh runs through the gateway. Select `Navigation` and bake again.
- *By day people stop at the gate, or go round by the hedge.* `GatePath`
  doesn't join the main mesh: its edges must land on the main mesh's.
  Check **Baking AABB** and **Border Size** against the table and bake
  `GatePath` again.
- *You walk straight through the shut gate.* The messenger's **Mask** is
  missing layer 5.

**Solution:** [solutions/step-24/](solutions/step-24/)

### Step 25: See what the AI thinks

**Goal:** a new action, `show_ai` (F3, or Back on a controller), shows
what every guard and villager is thinking in a label over their head,
the path each of them is walking and the navigation mesh, and hides them
all again.

**Nodes and settings:**

1. **The action.** Open **Project > Project Settings**, click the
   **Input Map** tab, type `show_ai` in **Add New Action** and click
   **Add**. Give it two inputs with the **+** at the end of its row:
   **F3** (choose **Physical Keycode**) and **Joypad Button 4** (Back,
   Sony Select, Xbox Back, Nintendo −), with **Device** on **All
   Devices**. Leave **Deadzone** at `0.2`. The new action goes to the end
   of the list; drag it up above `text_delete` to keep the game's actions
   together, if you like: the order doesn't matter. Close Project
   Settings.
2. **In Options.** Open `shell/settings.gd` and add `show_ai` at the end
   of `REMAPPABLE`, as below, so the Controls screen lists it and the
   player can bind it again.
3. **The scripts.** Replace `scripts/events.gd`, `scripts/bt/bt_node.gd`,
   `scripts/bt/bt_selector.gd`, `scripts/bt/bt_sequence.gd`,
   `scripts/guard.gd`, `scripts/villager.gd` and `scripts/village.gd`
   with their code from below, and create `scripts/ai_view.gd`. Do
   `events.gd` first: the others connect to its new signal.
4. **The labels' layer.** Open `village.tscn` and add:

   | Node | Type | Parent | Settings |
   | --- | --- | --- | --- |
   | `AiView` | CanvasLayer | `Village` | drag it just above `Hud`; **Visible** off; **Transform > Scale** (0.5, 0.5); **Script** `scripts/ai_view.gd` |
   | `Labels` | Control | `AiView` | **Mouse > Filter** Ignore; **Theme** `assets/ui/ui_kit.tres` |

   Both layers are on **Layer** 1, so the one lower in the Scene dock
   draws on top: with `AiView` above `Hud`, the HUD's panels cover the
   labels and not the other way round. `Labels` starts empty: `AiView`
   adds a label for each person the first time it needs one. Save.

**Code:** in `shell/settings.gd`, `REMAPPABLE` now ends with the new
action:

```text
const REMAPPABLE: Dictionary[StringName, String] = {
	&"move_left": "Move left",
	&"move_right": "Move right",
	&"move_up": "Move up",
	&"move_down": "Move down",
	&"run": "Run",
	&"interact": "Interact",
	&"camera_left": "Turn camera left",
	&"camera_right": "Turn camera right",
	&"pause": "Pause",
	&"show_ai": "Show the AI",
}
```

`scripts/events.gd`, with a signal for the view:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## The event bus, as in game 07: signals that any node may emit and any node
## may connect to, so the one who makes a noise and the ones who hear it
## needn't know of each other. An autoload, reached as Events.
##
## The bus emits none of its signals itself; others do. As in game 07, each
## one's @warning_ignore tells the editor that is meant.

## A noise at a place, heard by every guard within `radius` metres of it.
@warning_ignore("unused_signal")
signal noise_made(at: Vector3, radius: float)
## The messenger has handed a letter to the person it is for: "baker".
@warning_ignore("unused_signal")
signal letter_delivered(person: String)
## A villager saw someone at `at`, where they shouldn't be, and has told this
## guard, who goes to look.
@warning_ignore("unused_signal")
signal stranger_reported(at: Vector3, guard: Node3D)
## The AI view (show_ai) was turned on or off: while it is on, every guard
## and villager shows what they are thinking and where they are going.
@warning_ignore("unused_signal")
signal ai_shown(shown: bool)
```

`scripts/bt/bt_node.gd`: every tree node remembers which child decided
its last tick, and can name the whole branch down to the leaf:

```gdscript
# SPDX-License-Identifier: MIT
class_name BTNode
extends Node
## One node of a behavior tree, itself a node in the scene. Each tick its
## parent asks it to run once and say how that went: SUCCESS, FAILURE, or
## RUNNING, meaning not finished yet, ask again next tick. Composites (a
## BTSelector, a BTSequence) tick their children; leaves, the conditions and
## actions, do the work.

enum Status { SUCCESS, FAILURE, RUNNING }

## The child that decided this node's last tick: for a composite, the branch
## that ran. Null for a leaf, and when every branch failed.
var chosen: BTNode = null


## Runs the node once, `delta` seconds after its last tick, and says how it
## went. Each kind of node overrides this.
func tick(_delta: float) -> Status:
	return Status.FAILURE


## Called when the tree stops running this node before it has finished,
## because a branch before it took over. A node stops what it was doing.
func interrupt() -> void:
	pass


## The names from this node down the branches that decided its last tick,
## to the leaf that acted: ["Brain", "FollowSchedule", "DoActivity"].
func chosen_names() -> PackedStringArray:
	var names := PackedStringArray([name])
	if chosen != null:
		names.append_array(chosen.chosen_names())
	return names


## The children that are tree nodes, in order.
func branches() -> Array[BTNode]:
	var out: Array[BTNode] = []
	for child in get_children():
		if child is BTNode:
			out.append(child as BTNode)
	return out
```

`scripts/bt/bt_selector.gd`, which chooses the first child that doesn't
fail:

```gdscript
# SPDX-License-Identifier: MIT
class_name BTSelector
extends BTNode
## Picks the first branch that applies. Every tick it tries its children in
## order, from the first, and does what the first one that doesn't fail
## does: SUCCESS or RUNNING. Only if every child fails does it fail. As it
## starts from the first child each time, an earlier branch takes over as
## soon as it applies, and the one that was running is interrupted.

# The child that said RUNNING last tick, or null.
var _running: BTNode = null


func tick(delta: float) -> Status:
	for child in branches():
		var status := child.tick(delta)
		if status == Status.FAILURE:
			continue
		chosen = child
		if _running != null and _running != child:
			_running.interrupt()
		_running = child if status == Status.RUNNING else null
		return status
	_running = null
	chosen = null
	return Status.FAILURE


func interrupt() -> void:
	if _running != null:
		_running.interrupt()
		_running = null
```

`scripts/bt/bt_sequence.gd`, which chooses the child it is on:

```gdscript
# SPDX-License-Identifier: MIT
class_name BTSequence
extends BTNode
## Does its children one after another, each until it succeeds, and succeeds
## when the last one has. The first child to fail makes it fail, and it
## starts again from the first next time. A child that says RUNNING is where
## the next tick carries on: the children before it have succeeded already
## and aren't asked again.

# The child to tick next.
var _current := 0


func tick(delta: float) -> Status:
	var children := branches()
	while _current < children.size():
		var status := children[_current].tick(delta)
		chosen = children[_current]
		if status == Status.RUNNING:
			return Status.RUNNING
		if status == Status.FAILURE:
			_current = 0
			return Status.FAILURE
		_current += 1
	_current = 0
	return Status.SUCCESS


func interrupt() -> void:
	var children := branches()
	if _current < children.size():
		children[_current].interrupt()
	_current = 0
```

`scripts/guard.gd`, which says what state it is in:

```gdscript
# SPDX-License-Identifier: MIT
class_name Guard
extends CharacterBody3D
## A village guard: a paper doll like the messenger, who walks wherever the
## navigation mesh lets them. They see ahead of them in a cone, drawn on the
## ground, that walls cut short, and seeing someone fills a suspicion meter,
## shown as a "?" over their head that grows. They hear noises on the event
## bus too: a noise in earshot fills the meter halfway, at least, and so does
## a villager telling them they saw someone where they shouldn't. At night
## they see half as far, but as far as by day into a night light's pool,
## and a guard with a lantern lights it. They step round the people they
## meet, as every agent in the village does.
##
## What the guard does about it is up to their states, the children of
## Machine. The guard's own script only senses, moves where a state sends
## them, and shows the emote.

## Emitted when the guard reaches the point go_to() sent them to.
signal arrived
## Emitted when the suspicion meter fills: the guard is sure they saw someone.
signal spotted(body: Node3D)
## Emitted when the guard catches someone. The Caught state emits it, not
## this script: @warning_ignore tells the editor that is meant.
@warning_ignore("unused_signal")
signal caught(body: Node3D)

## How high on a body the guard looks for it: the messenger's chest.
const TARGET_HEIGHT := 1.0
## How many rays draw the cone on the ground.
const FAN_RAYS := 24
const CONE_COLOR := Color(1.0, 0.85, 0.3, 0.4)
const SEEN_COLOR := Color(1.0, 0.3, 0.2, 0.45)

## Speeds in metres a second: walking on patrol, creeping up on something
## suspicious, and running in a chase.
@export var walk_speed := 2.0
@export var creep_speed := 1.2
@export var run_speed := 4.0
## The patrol route: a Node3D whose children are RoutePoints, in order.
@export var route: Node3D
## How far the guard sees by day, in metres.
@export var sight_range := 12.0
## How far the guard sees at night, as a share of sight_range. Someone who
## stands in a night light's pool is seen from the full sight_range.
@export_range(0.0, 1.0) var night_sight := 0.5
## How wide the guard sees, in degrees, from one edge of the cone to the other.
@export_range(10.0, 180.0, 1.0, "suffix:°") var sight_angle := 90.0
## Seconds the meter takes to fill when the guard sees someone right in front
## of them, and at the far end of their sight. At the cone's edge it takes
## twice as long.
@export var notice_time_near := 0.5
@export var notice_time_far := 3.0
## Seconds the full meter takes to empty once the guard sees no one.
@export var forget_time := 4.0
## How full a noise in earshot, or a villager's report, makes the meter, at
## least, from 0 to 1.
@export_range(0.0, 1.0) var noise_suspicion := 0.5
## Whether the guard carries a lantern, lit at night.
@export var lantern := false

## The body the guard sees this frame, or null.
var seen: Node3D = null
## The last body the guard saw, and where the guard last saw or heard
## someone.
var suspect: Node3D = null
var last_seen := Vector3.ZERO
## Whether the guard heard a noise this frame.
var heard := false
## How sure the guard is that someone is there, from 0 to 1.
var suspicion := 0.0
## Whether the guard looks round while standing still.
var looking := false
## Whether the guard shows "!" instead of "?". The states set it; turning it
## on plays the alert sting.
var alarmed := false:
	set(value):
		if value and not alarmed:
			_alert.play()
		alarmed = value

# Whether go_to() has sent the guard somewhere, and how fast.
var _moving := false
var _speed := 2.0
var _fan := ArrayMesh.new()
# How long avoidance has held them up, in seconds.
var _held_up := 0.0

@onready var _agent: NavigationAgent3D = $Agent
@onready var _doll: Doll = $Doll
@onready var _sight: Area3D = $Sight
@onready var _ray: RayCast3D = $Ray
@onready var _cone: MeshInstance3D = $Cone
@onready var _emote: AnimatedSprite3D = $Emote
@onready var _lantern: AnimatedSprite3D = $Doll/Lantern
@onready var _question: AudioStreamPlayer3D = $Question
@onready var _alert: AudioStreamPlayer3D = $Alert
@onready var _machine: StateMachine = $Machine


func _ready() -> void:
	_agent.navigation_finished.connect(arrived.emit)
	_agent.velocity_computed.connect(_on_velocity_computed)
	(_sight.get_node("Shape") as CollisionShape3D).shape = _cone_shape()
	_cone.mesh = _fan
	Events.noise_made.connect(_on_noise_made)
	Events.stranger_reported.connect(_on_stranger_reported)
	Events.ai_shown.connect(_on_ai_shown)


## Sends the guard to a point, walking unless told another speed. The agent
## asks the navigation map for a path there.
func go_to(point: Vector3, speed := walk_speed) -> void:
	_moving = true
	_speed = speed
	_agent.target_position = point


## Stops the guard where they stand.
func stop() -> void:
	_moving = false


## Whether the guard is standing still: stopped, or arrived where go_to()
## sent them.
func is_standing() -> bool:
	return not _moving or _agent.is_navigation_finished()


## What the guard is thinking, for the AI view: their state, and while the
## meter is filling or draining, how full it is: "Suspicious 40%".
func thinking() -> String:
	var text := String(_machine.state.name)
	if suspicion > 0.0 and not alarmed:
		text += " %d%%" % roundi(suspicion * 100.0)
	return text


## Empties the suspicion meter: the guard forgets what they saw.
func forget() -> void:
	suspicion = 0.0


## Turns the guard to face a direction along the ground.
func face(direction: Vector3) -> void:
	direction.y = 0.0
	if not direction.is_zero_approx():
		_doll.heading = direction.normalized()


## How far the guard sees now: sight_range by day, night_sight of it at night.
func view_range() -> float:
	return sight_range if Game.is_day(Game.hour()) else sight_range * night_sight


## Whether the guard sees this body: near enough, inside the cone's angle, and
## with no wall between the guard's eyes and the body's chest. At night they
## see only as far as view_range(), unless the body stands in the light.
func sees(body: Node3D) -> bool:
	var to_body := body.global_position - global_position
	to_body.y = 0.0
	var lit := body is Messenger and (body as Messenger).in_light()
	if to_body.length() > (sight_range if lit else view_range()):
		return false
	if rad_to_deg(_facing().angle_to(to_body)) > sight_angle / 2.0:
		return false
	_ray.target_position = _ray.to_local(body.global_position + Vector3.UP * TARGET_HEIGHT)
	_ray.force_raycast_update()
	return not _ray.is_colliding()


# Each physics frame the guard senses, the current state decides what to do
# about it, and the guard moves and shows it.
func _physics_process(delta: float) -> void:
	_look()
	_suspect(delta)
	_machine.physics_update(delta)
	_move()
	_show_emote()
	_lantern.visible = lantern and not Game.is_day(Game.hour())
	heard = false


# The guard says which way they want to go; avoidance answers with a safe
# velocity in velocity_computed, which moves them.
func _move() -> void:
	var direction := Vector3.ZERO
	if not is_standing():
		# The next corner of the path, on the ground: the guard steers along
		# the ground and ignores the path's height.
		var next := _agent.get_next_path_position()
		direction = Vector3(next.x - global_position.x, 0.0, next.z - global_position.z).normalized()
	# Standing, the guard has the right of way, as a villager does.
	var standing := direction.is_zero_approx()
	_agent.avoidance_priority = Villager.STANDING_PRIORITY if standing else Villager.WALKING_PRIORITY
	_agent.velocity = direction * _speed
	if not standing:
		_doll.action = "run" if _speed > walk_speed else "walk"
		_doll.heading = direction
	else:
		_doll.action = "look" if looking else "idle"


# The safe velocity: the wanted one, turned aside from the other agents.
# Avoidance only steers, though, and never changes the path: with someone
# standing on a corner of it, it holds the walker there. Held up for
# Villager.HELD_UP_TIME, they walk on through until they are clear.
func _on_velocity_computed(safe_velocity: Vector3) -> void:
	var wanted := _agent.velocity
	if safe_velocity.dot(wanted) < wanted.length_squared() * 0.25:
		_held_up += get_physics_process_delta_time()
	else:
		_held_up = 0.0
	var moving := wanted if _held_up > Villager.HELD_UP_TIME else safe_velocity
	velocity.x = moving.x
	velocity.z = moving.z
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * get_physics_process_delta_time()
	move_and_slide()


# Turns the cone to the way the guard faces, finds who in it the guard can
# see, and draws it.
func _look() -> void:
	var facing := _facing()
	_sight.rotation.y = atan2(-facing.x, -facing.z)
	seen = null
	for body: Node3D in _sight.get_overlapping_bodies():
		if sees(body):
			seen = body
			suspect = body
			last_seen = body.global_position
	_draw_cone()


## How long the meter takes to fill, in seconds, while the guard sees someone
## `distance` metres away and `angle` degrees off the way they face: from
## notice_time_near at their feet to notice_time_far at the end of their
## sight, and twice that at the cone's edge.
func fill_time(distance: float, angle: float) -> float:
	var far := clampf(distance / sight_range, 0.0, 1.0)
	var edge := clampf(angle / (sight_angle / 2.0), 0.0, 1.0)
	return lerpf(notice_time_near, notice_time_far, far) * lerpf(1.0, 2.0, edge)


# The AI view: the agent draws the guard's path while the navigation
# server draws its debug view.
func _on_ai_shown(shown: bool) -> void:
	_agent.debug_enabled = shown


# A noise on the bus: within its radius, the guard hears it.
func _on_noise_made(at: Vector3, radius: float) -> void:
	if at.distance_to(global_position) <= radius:
		_hear(at)


# A villager's report on the bus. The guard who was told takes it as they
# would a noise from the place where the villager saw someone.
func _on_stranger_reported(at: Vector3, guard: Node3D) -> void:
	if guard == self:
		_hear(at)


# The guard turns suspicious of a place they heard of: the meter at least
# noise_suspicion full, and the states see `heard` this frame or the next.
func _hear(at: Vector3) -> void:
	heard = true
	last_seen = at
	suspicion = maxf(suspicion, noise_suspicion)


# Fills the meter while the guard sees someone and drains it otherwise.
# spotted is emitted when it fills.
func _suspect(delta: float) -> void:
	var was_full := suspicion >= 1.0
	if seen != null:
		var to_seen := seen.global_position - global_position
		to_seen.y = 0.0
		var time := fill_time(to_seen.length(), rad_to_deg(_facing().angle_to(to_seen)))
		suspicion = minf(1.0, suspicion + delta / time)
	else:
		suspicion = maxf(0.0, suspicion - delta / forget_time)
	if suspicion >= 1.0 and not was_full:
		spotted.emit(seen)


# "!" while alarmed; otherwise "?" while the meter is above 0, growing from
# half size to full as it fills; nothing when it is empty.
func _show_emote() -> void:
	if alarmed:
		_emote.play(&"alert")
		_emote.scale = Vector3.ONE
	elif suspicion > 0.0:
		if not _emote.visible:
			_question.play()
		_emote.play(&"question")
		_emote.scale = Vector3.ONE * lerpf(0.5, 1.0, suspicion)
	_emote.visible = alarmed or suspicion > 0.0


func _facing() -> Vector3:
	return _doll.heading


# The cone as a solid the Area3D can use: a wedge from the guard's feet to
# sight_range ahead, as wide as sight_angle and taller than anyone.
func _cone_shape() -> ConvexPolygonShape3D:
	var half := deg_to_rad(sight_angle / 2.0)
	var points := PackedVector3Array([Vector3(0, -0.5, 0), Vector3(0, 3.0, 0)])
	for i in 7:
		var edge := Vector3.FORWARD.rotated(Vector3.UP, lerpf(-half, half, i / 6.0)) * sight_range * 1.02
		points.append(edge + Vector3(0, -0.5, 0))
		points.append(edge + Vector3(0, 3.0, 0))
	var shape := ConvexPolygonShape3D.new()
	shape.points = points
	return shape


# The cone on the ground: a fan of triangles from the guard's feet, each edge
# as long as a ray at eye height gets before it hits a wall. The mesh is made
# again every frame from an array of corners, three to a triangle.
func _draw_cone() -> void:
	var half := deg_to_rad(sight_angle / 2.0)
	var corners := PackedVector3Array()
	var previous := Vector3.ZERO
	for i in FAN_RAYS + 1:
		var direction := _facing().rotated(Vector3.UP, lerpf(half, -half, float(i) / FAN_RAYS))
		var edge := direction * _clear_distance(direction)
		if i > 0:
			corners.append_array([Vector3.ZERO, previous, edge])
		previous = edge
	var colors := PackedColorArray()
	colors.resize(corners.size())
	colors.fill(SEEN_COLOR if seen != null else CONE_COLOR)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = corners
	arrays[Mesh.ARRAY_COLOR] = colors
	_fan.clear_surfaces()
	_fan.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)


# How far the guard sees along a direction before a wall stops the view.
func _clear_distance(direction: Vector3) -> float:
	_ray.target_position = direction * view_range()
	_ray.force_raycast_update()
	if not _ray.is_colliding():
		return view_range()
	var hit := _ray.get_collision_point() - _ray.global_position
	return Vector2(hit.x, hit.z).length()
```

`scripts/villager.gd`, which says which branch of its brain ran:

```gdscript
# SPDX-License-Identifier: MIT
class_name Villager
extends CharacterBody3D
## A villager who keeps a daily Schedule. Their Brain, a behavior tree of
## child nodes, decides what they do, ten times a second: step out of a
## chase's way, or else run to tell a guard of a stranger they see where no
## one should be, or else go to the place of the entry for the hour, a
## Marker3D in the group places, and work or chat there facing the way the
## marker points, or go in at home; or else stroll near the place. This
## script is the body the brain drives: it walks and runs, sees, calls out,
## opens the door, and shows what the villager is doing. The village is laid
## out from the clock: a villager starts where their schedule puts them at
## that hour. Walking, they step round the other people on the way.

## Avoidance priorities: an agent ignores those with a lower one, so walkers
## go round anyone standing still, who keeps their place.
const STANDING_PRIORITY := 1.0
const WALKING_PRIORITY := 0.5
## How long a walker gets nowhere before walking on through, in seconds.
const HELD_UP_TIME := 1.0
## How often the brain thinks, in seconds: ten times a second.
const THINK_TIME := 0.1
## How near a point counts as there, along the ground, in metres.
const ARRIVE_DISTANCE := 0.6
## How high on a body the villager looks for it: the messenger's chest.
const TARGET_HEIGHT := 1.0

## Who the villager is: "baker", "miller", "housekeeper" or another name.
@export var person := ""
## Their day.
@export var schedule: Schedule
## Their clothes: a SpriteFrames for each of the doll's layers. With no hat,
## the Hat layer is hidden.
@export var body: SpriteFrames
@export var outfit: SpriteFrames
@export var hair: SpriteFrames
@export var hat: SpriteFrames
## How fast they walk and run, in metres a second.
@export var walk_speed := 1.5
@export var run_speed := 3.5
## How far the villager notices someone, in metres. They aren't on watch, so
## they have no cone: they notice anyone that near whom no wall hides.
@export var sight := 10.0

## The schedule entry the villager follows now.
var entry: ScheduleEntry = null
## Whether they are at home, indoors and out of sight.
var inside := false
## What they are doing: "work", "chat" or "home" where they stand, "report"
## on the way to a guard, or "" for nothing. The brain's actions set it; the
## doll and the emote show it.
var doing := ""
## Where the villager last saw someone where they shouldn't be. One leaf of
## the brain writes it and another tells it to a guard.
var stranger_at := Vector3.ZERO

# Whether they are on their way somewhere, and how fast.
var _walking := false
var _speed := 1.5
# How long avoidance has held them up, in seconds.
var _held_up := 0.0
# Seconds since the brain last thought, less what it has caught up on.
var _since_think := 0.0

@onready var _agent: NavigationAgent3D = $Agent
@onready var _doll: Doll = $Doll
@onready var _emote: AnimatedSprite3D = $Emote
@onready var _door: AudioStreamPlayer3D = $Door
@onready var _call: AudioStreamPlayer3D = $Call
@onready var _ray: RayCast3D = $Ray
@onready var _brain: BTNode = $Brain


# The clothes go on as the villager enters the tree, before the doll's own
# _ready() starts its layers playing.
func _enter_tree() -> void:
	var clothes: Dictionary[String, SpriteFrames] = {
		"Body": body, "Outfit": outfit, "Hair": hair, "Hat": hat,
	}
	for layer: String in clothes:
		var sprite := get_node("Doll/" + layer) as AnimatedSprite3D
		sprite.sprite_frames = clothes[layer]
		sprite.visible = clothes[layer] != null


func _ready() -> void:
	_agent.velocity_computed.connect(_on_velocity_computed)
	Events.ai_shown.connect(_on_ai_shown)
	# Laid out from the clock: at the place of the entry that holds now, and
	# indoors already if that is home. Then the brain thinks once, at once.
	entry = schedule.entry_at(Game.hour())
	var place := place_of(entry)
	global_position = place.global_position
	settle(place)
	_set_inside(entry.activity == "home")
	_think()


## The Marker3D in the group places that an entry names, or null.
func place_of(at: ScheduleEntry) -> Marker3D:
	for place: Marker3D in get_tree().get_nodes_in_group(&"places"):
		if place.name == at.place:
			return place
	return null


## Walks to a point, or runs at run_speed, coming out of doors first if
## they are in.
func walk_to(point: Vector3, speed := walk_speed) -> void:
	if inside:
		_set_inside(false)
		_door.play()
	_agent.target_position = point
	_walking = true
	_speed = speed


## Stops walking, where they stand.
func stop() -> void:
	_walking = false


func is_walking() -> bool:
	return _walking


## Whether they are walking to a point.
func is_heading_for(point: Vector3) -> bool:
	return _walking and _agent.target_position.is_equal_approx(point)


## Whether they stand at a point, within ARRIVE_DISTANCE along the ground.
func is_at(point: Vector3) -> bool:
	var along_ground := Vector2(point.x - global_position.x, point.z - global_position.z)
	return along_ground.length() <= ARRIVE_DISTANCE


## Turns the way a place's marker points (its −Z).
func settle(place: Marker3D) -> void:
	face(-place.global_basis.z)


## Turns to face a direction along the ground.
func face(direction: Vector3) -> void:
	direction.y = 0.0
	if not direction.is_zero_approx():
		_doll.heading = direction.normalized()


## Goes in at their door, out of sight.
func go_in() -> void:
	if not inside:
		_set_inside(true)
		_door.play()


## Whether the villager sees target: within sight along the ground, and no
## wall between their eyes and its chest. (Not called body: that name is
## taken, by the doll's body frames above.)
func sees(target: Node3D) -> bool:
	var to_target := target.global_position - global_position
	if Vector2(to_target.x, to_target.z).length() > sight:
		return false
	_ray.target_position = _ray.to_local(target.global_position + Vector3.UP * TARGET_HEIGHT)
	_ray.force_raycast_update()
	return not _ray.is_colliding()


## Calls out, for a guard to hear.
func call_out() -> void:
	_call.play()


## What the villager is thinking, for the AI view: the branch of the brain
## that ran last, and under it the leaf that acted: "FollowSchedule" over
## "DoActivity". Wander is a branch and a leaf at once.
func thinking() -> String:
	return "\n".join(_brain.chosen_names().slice(1))


## Whether the satchel still holds a letter for this villager.
func expects_letter() -> bool:
	return person in Game.RECIPIENTS and person not in Game.letters()


## The nearest guard chasing someone (alarmed) within `within` metres, or
## null.
func nearest_chase(within: float) -> Guard:
	var nearest: Guard = null
	var best := within
	for guard: Guard in get_tree().get_nodes_in_group(&"guards"):
		var distance := guard.global_position.distance_to(global_position)
		if guard.alarmed and distance <= best:
			best = distance
			nearest = guard
	return nearest


# The brain thinks every THINK_TIME, keeping the time left over so that
# it thinks ten times a second whatever the frame rate, and once more the
# moment the villager arrives somewhere. The villager says which way they
# want to go; avoidance answers with a safe velocity in velocity_computed,
# which moves them.
func _physics_process(delta: float) -> void:
	_since_think += delta
	if _since_think >= THINK_TIME:
		_since_think -= THINK_TIME
		_think()
	var direction := Vector3.ZERO
	if _walking:
		if _agent.is_navigation_finished():
			_walking = false
			_think()
		else:
			var next := _agent.get_next_path_position() - global_position
			direction = Vector3(next.x, 0.0, next.z).normalized()
	# Standing at their place, a villager has the right of way: walkers go
	# round them. Two walkers share the stepping aside.
	var standing := direction.is_zero_approx()
	_agent.avoidance_priority = STANDING_PRIORITY if standing else WALKING_PRIORITY
	_agent.velocity = direction * _speed
	if not standing:
		_doll.heading = direction
	_show_activity()


# The safe velocity: the wanted one, turned aside from the other agents.
# Avoidance only steers, though, and never changes the path: with someone
# standing on a corner of it, it holds the walker there. Held up for
# HELD_UP_TIME, they walk on through until they are clear.
func _on_velocity_computed(safe_velocity: Vector3) -> void:
	var wanted := _agent.velocity
	if safe_velocity.dot(wanted) < wanted.length_squared() * 0.25:
		_held_up += get_physics_process_delta_time()
	else:
		_held_up = 0.0
	var moving := wanted if _held_up > HELD_UP_TIME else safe_velocity
	velocity.x = moving.x
	velocity.z = moving.z
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * get_physics_process_delta_time()
	move_and_slide()


# The brain thinks: the entry for the hour, then one tick of the tree.
func _think() -> void:
	entry = schedule.entry_at(Game.hour())
	_brain.tick(THINK_TIME)


# The AI view: the agent draws the villager's path.
func _on_ai_shown(shown: bool) -> void:
	_agent.debug_enabled = shown


# Indoors the villager is out of sight and out of everyone's way: on no
# physics layer, and no avoidance agent that others steer round.
func _set_inside(value: bool) -> void:
	inside = value
	visible = not inside
	collision_layer = 0 if inside else 4
	_agent.avoidance_enabled = not inside


# Walking, running, working or idle, with a note over the head at work,
# dots while chatting, and "!" all the way to a guard with news.
func _show_activity() -> void:
	var working := not _walking and doing == "work"
	var chatting := not _walking and doing == "chat"
	var reporting := doing == "report"
	if _walking:
		_doll.action = "run" if _speed > walk_speed else "walk"
	else:
		_doll.action = "work" if working else "idle"
	_emote.visible = working or chatting or reporting
	if reporting:
		_emote.play(&"alert")
	elif _emote.visible:
		_emote.play(&"note" if working else &"talk")
```

`scripts/ai_view.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name AiView
extends CanvasLayer
## The AI view's labels: over every guard and villager out of doors, what
## they are thinking, from their own thinking(). The layer is drawn at half
## the HUD's scale, so each pixel of the course font covers two of the
## screen's in a 1280 × 720 window: small enough for a crowd, and sharp.
## (A Label3D would follow them by itself, but in 4.7.2 it leaves out the
## font's letters one pixel wide: i, l and the full stop.)

## How high over someone's feet their label sits, in metres: above the
## emotes.
const HEIGHT := 2.65

# Each person's label, made the first time it is needed.
var _labels: Dictionary[Node3D, Label] = {}

@onready var _holder: Control = $Labels


func _ready() -> void:
	Events.ai_shown.connect(_on_ai_shown)


func _on_ai_shown(shown: bool) -> void:
	visible = shown


# While the view is on, each label follows its person across the screen.
func _process(_delta: float) -> void:
	if not visible:
		return
	var camera := get_viewport().get_camera_3d()
	for guard: Guard in get_tree().get_nodes_in_group(&"guards"):
		_place(guard, guard.thinking(), camera)
	for villager: Villager in get_tree().get_nodes_in_group(&"villagers"):
		_place(villager, villager.thinking(), camera)


# Puts a person's label over their head, centred, or hides it while they
# are indoors or behind the camera.
func _place(person: Node3D, thought: String, camera: Camera3D) -> void:
	var label: Label = _labels.get(person)
	if label == null:
		label = Label.new()
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_holder.add_child(label)
		_labels[person] = label
	var head := person.global_position + Vector3.UP * HEIGHT
	label.visible = person.is_visible_in_tree() and not camera.is_position_behind(head)
	if not label.visible:
		return
	label.text = thought
	label.reset_size()
	# The camera gives a point on the HUD's 320 × 180 screen. This layer is
	# drawn at half that scale, so its points are twice as far apart.
	var at := camera.unproject_position(head) / scale
	label.position = (at - Vector2(label.size.x / 2.0, label.size.y)).round()
```

`scripts/village.gd`, which turns the view on and off:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The village: the scene the game plays in. It holds the map, the messenger,
## the guards and their patrol routes, the camera, the HUD and the menus. The
## messenger starts at the run's safe spot, and a save records the safe spot
## nearest to them. While the village plays, the clock runs, the light
## follows it and a bell rings each hour; at midnight the run is lost. A guard
## who catches the messenger sends them back to the inn, an hour later.
## The HUD says where each letter's recipient is, from their schedule, and
## delivering all three wins.

## How long the end's jingle plays before the end screen opens, in seconds.
const END_WAIT := 1.5
## How long a catch's jingle plays before the screen goes black, in seconds.
const CATCH_WAIT := 1.0
## What the HUD calls each place, as where to look for someone there.
## Anyone whose entry is "home" is at home.
const PLACE_NAMES: Dictionary[StringName, String] = {
	&"BakerStall": "market", &"FruitStall": "market", &"ClothStall": "market",
	&"BakerFront": "market", &"FruitFront": "market", &"Well": "well",
	&"InnDoor": "inn", &"InnYard": "inn", &"InnBench": "inn",
	&"ManorKitchen": "manor", &"Mill": "mill", &"Field": "fields", &"Barn": "barn",
}

# Whether the AI view is on.
var _ai_shown := false

@onready var _map: Map = $Map
@onready var _messenger: Messenger = $Messenger
@onready var _rig: Node3D = $CameraRig
@onready var _hud: Hud = $Hud
@onready var _bell: AudioStreamPlayer = $Bell
@onready var _caught_sound: AudioStreamPlayer = $CaughtSound
@onready var _lose_sound: AudioStreamPlayer = $LoseSound
@onready var _win_sound: AudioStreamPlayer = $WinSound
@onready var _deliver_sound: AudioStreamPlayer = $DeliverSound
@onready var _end_screen: EndScreen = $EndScreen


func _ready() -> void:
	# The debug drawing waits for the AI view, even with Debug > Visible
	# Navigation ticked.
	NavigationServer3D.set_debug_enabled(false)
	Saves.saving.connect(_on_saving)
	Game.hour_changed.connect(_on_hour_changed)
	Events.letter_delivered.connect(_on_letter_delivered)
	for guard: Guard in get_tree().get_nodes_in_group(&"guards"):
		guard.caught.connect(_on_caught)
	_messenger.prompt_changed.connect(_hud.show_prompt)
	_map.show_hour(Game.hour())
	_hud.show_time(Game.hour())
	_hud.show_letter(Game.all_delivered())
	_show_letters()
	_hud.show_catches(Game.caught())
	var spot := _find_spot(Game.spot())
	if spot != null:
		_messenger.global_position = spot.global_position
		_rig.global_position = spot.global_position
	print("NPC AI ready: slot %d, %s, caught %d, %d letters delivered, at the %s" % [
			Saves.slot, Game.clock_text(Game.hour()), Game.caught(), Game.letters().size(),
			Game.spot()])


# show_ai turns the AI view on and off: every person's thoughts over their
# head, and the navigation server's debug drawing: each agent's path, and
# the navigation mesh when the game was started with Debug > Visible
# Navigation ticked. A release export leaves the debug drawing out, and
# only the thoughts show.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"show_ai"):
		_ai_shown = not _ai_shown
		NavigationServer3D.set_debug_enabled(_ai_shown)
		Events.ai_shown.emit(_ai_shown)
		get_viewport().set_input_as_handled()


# Leaving the village turns the debug drawing off again, so the title's
# backdrop doesn't show it.
func _exit_tree() -> void:
	NavigationServer3D.set_debug_enabled(false)


# The clock runs while the village does: paused, neither moves.
func _process(delta: float) -> void:
	Game.pass_time(delta)
	_map.show_hour(Game.hour())
	_hud.show_time(Game.hour())


# The safe spot with this name: a Marker3D in the safe_spots group.
func _find_spot(spot_name: StringName) -> Node3D:
	for spot: Node3D in get_tree().get_nodes_in_group(&"safe_spots"):
		if spot.name == spot_name:
			return spot
	return null


# Just before a save: the safe spot nearest the messenger is where Continue
# will put them.
func _on_saving() -> void:
	var nearest: Node3D = null
	var best := INF
	for spot: Node3D in get_tree().get_nodes_in_group(&"safe_spots"):
		var distance := spot.global_position.distance_to(_messenger.global_position)
		if distance < best:
			best = distance
			nearest = spot
	if nearest != null:
		Game.set_spot(nearest.name)


# The bell rings the hour, and people move on, so the HUD says where they
# are now. Midnight, with a letter still in the satchel, loses the run.
func _on_hour_changed(hour: int) -> void:
	if hour >= Game.MIDNIGHT:
		_end_run(_lose_sound, "Midnight", "The surprise is spoiled.")
	else:
		_bell.play()
		_show_letters()


# The messenger handed over a letter: a chime, or with every letter
# delivered, the win.
func _on_letter_delivered(person: String) -> void:
	Game.deliver(person)
	_hud.show_letter(Game.all_delivered())
	_show_letters()
	if Game.all_delivered():
		_end_run(_win_sound, "Delivered", "Every invitation is out, and the surprise is safe.")
	else:
		_deliver_sound.play()


# The HUD's row for each letter: where its recipient's schedule puts them at
# this hour, or delivered.
func _show_letters() -> void:
	for villager: Villager in get_tree().get_nodes_in_group(&"villagers"):
		if villager.person not in Game.RECIPIENTS:
			continue
		var entry := villager.schedule.entry_at(Game.hour())
		var where: String = "home" if entry.activity == "home" else PLACE_NAMES.get(entry.place, String(entry.place))
		_hud.show_recipient(villager.person, where, villager.person in Game.letters())


# Ends the run: everything stops, a jingle plays, then the end screen, which
# leads back to the title.
func _end_run(jingle: AudioStreamPlayer, heading: String, message: String) -> void:
	# Paused, the guards, the messenger, the clock and the music all stand
	# still, and the pause menu stays shut, so a run that is over can't be
	# saved. The jingle's Process Mode is Always, so it plays all the same,
	# and a timer from create_timer() runs while paused too.
	get_tree().paused = true
	jingle.play()
	await get_tree().create_timer(END_WAIT).timeout
	_end_screen.open(heading, message)


# A guard caught the messenger. It costs an hour, and past 23:00 that hour is
# midnight, which ends the run. Otherwise the messenger stands still while the
# jingle plays, the screen goes black, and it clears on them back at the inn.
func _on_caught(_body: Node3D) -> void:
	Game.add_catch()
	_hud.show_catches(Game.caught())
	Game.pass_time(Game.HOUR_SECONDS)
	if Game.hour() >= Game.MIDNIGHT:
		return
	_messenger.hold(true)
	_caught_sound.play()
	# This timer pauses with the game, as the HUD's fade does.
	await get_tree().create_timer(CATCH_WAIT, false).timeout
	await _hud.fade(true)
	var inn := _find_spot(&"Inn")
	_messenger.global_position = inn.global_position
	_rig.global_position = inn.global_position
	await _hud.fade(false)
	_messenger.hold(false)
```

**Why it works:** each label reads the AI's own state, not a copy of
it. A guard's is the name of its machine's state node, with the meter
while it fills or drains. A villager's is the branch of the brain that
ran last: a selector sets `chosen` to the child that didn't fail, a
sequence to the child it is on, and `chosen_names()` follows them down
to the leaf that acted. `AiView` is a CanvasLayer like the HUD, drawn at
half its scale, so the course font's pixels are two screen pixels in a
1280 × 720 window instead of four. The camera's `unproject_position()`
gives a point on the HUD's 320 × 180 screen, and dividing by the
layer's scale turns it into a point on the layer.

A Label3D would follow its person by itself. In 4.7.2, though, it
leaves out the course font's letters one pixel wide (i, l and the full
stop), however it is set up. The lines come from the navigation server's
debug drawing: `NavigationServer3D.set_debug_enabled()` turns it on and
off, and an agent with `debug_enabled` on draws its path. The mesh is
drawn only in a game started with **Debug > Visible Navigation** ticked;
a release export leaves the debug drawing out altogether, and F3 shows
only the labels.

**Screenshot:** ![The Input Map tab with the new action show_ai boxed between pause and text_delete: F3 (Physical) and Joypad Button 4 (Back, Sony Select, Xbox Back, Nintendo −), All Devices](../../docs/img/08/step-25.png)

The labels' layer:

![village.tscn in the 2D view with AiView selected: AiView and its child Labels boxed in the Scene dock, just above Hud, and the Inspector's Transform Scale (0.5, 0.5) boxed](../../docs/img/08/step-25-view.png)

**Checkpoint:** tick **Debug > Visible Navigation** again (you unticked
it in step 21), press **F5** and choose **New Game**. Nothing new shows:
the village keeps the debug drawing off until you ask for it. Press
**F3**, or Back on a controller. Over every guard and villager out of
doors a label says what they are thinking: *Patrol* over a guard,
*FollowSchedule* over *DoActivity* over someone at work or chatting,
*WalkToPlace* under it for someone on the way. The ground is covered in the mesh's
cyan triangles, and a red line runs ahead of everyone walking, along
their path. By day, walk in at the manor gate with the fruit seller at
her stall: her label turns to *Report* over *TellGuard*, and her line
runs to the nearest guard. Two people side by side have their labels
run into each other. Step into a guard's cone and their label turns
to *Suspicious* with the meter's percentage. Press **F3** again: the
labels, lines and triangles all go. Pause, and in **Options >
Controls**, at the bottom, *Show the AI* is bound to **F3** and
**Back**. Untick **Visible Navigation** when you are done.

![Ten in the morning at the market with the AI view on, the camera turned a quarter to look west: the mesh's cyan triangles over the ground; FollowSchedule over DoActivity over the housekeeper chatting at the well, and again over the cloth seller's note, the cloth seller hidden behind the guard; Patrol over the guard, running into those labels; and Report over TellGuard over the fruit seller, a red line running from her to the guard](../../docs/img/08/step-25-game.png)

![Options, Controls, scrolled to the bottom: Show the AI is bound to F3 and Back, under Pause](../../docs/img/08/step-25-game-controls.png)

**If it goes wrong:**

- *F3 shows the labels and the lines, but no triangles.* **Debug >
  Visible Navigation** isn't ticked: the mesh is drawn only in a game
  started with it. Tick it and press **F5** again.
- *The labels are as big as the HUD's text.* `AiView`'s **Scale** is
  still (1, 1). Set it to (0.5, 0.5).
- *The labels draw over the clock and the letters.* `AiView` is below
  `Hud` in the Scene dock. Drag it above.
- *F3 does nothing, and the Debugger says the action "show_ai" doesn't
  exist.* The action's name in the Input Map is spelt differently: it
  must be `show_ai`, as in the code.

**Solution:** [solutions/step-25/](solutions/step-25/)

## Part 4: a steady 60 fps

The game works. Part 4 makes it run smoothly with many people about, on
a slow computer as well as a fast one. The rule for all of it: measure
first, change one thing, and measure again.

### Step 26: Measure first

**Goal:** see what the AI costs, in the editor's Profiler and Monitors
and in five monitors of the game's own, over a test scene with a crowd
of forty villagers.

**Nodes and settings:**

1. **The measuring node.** Create `scripts/ai_stats.gd` with its code
   from below. Open **Project > Project Settings**, click the **Globals**
   tab, then **Autoload**. Click **Select Script/Scene**, pick
   `scripts/ai_stats.gd` and click **Open**: it joins the list as
   `AiStats`, under `Events`, with **Enable** ticked. Close Project
   Settings.
2. **The scripts.** Replace `scripts/guard.gd` and `scripts/villager.gd`
   with their code from below. Each tells `AiStats` how long it spent
   thinking and when it got a new path.
3. **The crowd.** Create `scripts/crowd_test.gd` from below, then a new
   scene, **Scene > New Scene**, **Other Node**, `Node3D`, and save it as
   `scenes/crowd_test.tscn`:

   | Node | Type | Parent | Settings |
   | --- | --- | --- | --- |
   | `CrowdTest` | Node3D | (root) | **Script** `scripts/crowd_test.gd` |
   | `Map` | `map.tscn` (drag it in from the FileSystem dock) | `CrowdTest` | as it comes |
   | `Camera` | Camera3D | `CrowdTest` | **Transform > Position** (0, 15, 23.981); **Rotation** (−30, 0, 0); **FOV** 20 |

   Select `CrowdTest`: the Inspector shows the script's **Count** (40)
   and **Places**, the five places the crowd shares out. Save.

**Code:** the measuring node, `scripts/ai_stats.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## Measures the AI, for the debugger's Monitors tab. Guards and villagers
## tell it how long they spend thinking and when they get a new path; it adds
## that up each physics frame and, once a second, works out what the AI
## monitors show: how many people there are, how many paths they got that
## second, how long thinking took in an average frame and in the busiest
## one, and how many brains ticked in the busiest frame.

## How long each set of numbers is gathered over, in seconds.
const WINDOW := 1.0

## The numbers for the last WINDOW. Paths found, each second:
var paths_per_second := 0
## The time spent thinking in an average physics frame, and in the busiest
## one, in seconds:
var think_time := 0.0
var think_time_peak := 0.0
## The most villager brains that ticked in one physics frame:
var brains_peak := 0

# This physics frame so far: microseconds spent thinking, and brain ticks.
var _frame_usec := 0
var _frame_brains := 0
# This WINDOW so far.
var _elapsed := 0.0
var _frames := 0
var _usec := 0
var _peak_usec := 0
var _peak_brains := 0
var _paths := 0


func _ready() -> void:
	# Last in each physics frame, after everyone has thought, to add it up.
	process_physics_priority = 100
	# Monitors lists these under the part before the slash, every word with a
	# capital ("Paths Per Second"), which is why the group isn't AI: it would
	# show as "Ai".
	Performance.add_custom_monitor(&"Village/People", _people)
	Performance.add_custom_monitor(&"Village/Paths per second",
			func() -> int: return paths_per_second)
	Performance.add_custom_monitor(&"Village/Thinking per frame",
			func() -> float: return think_time, [], Performance.MONITOR_TYPE_TIME)
	Performance.add_custom_monitor(&"Village/Thinking peak",
			func() -> float: return think_time_peak, [], Performance.MONITOR_TYPE_TIME)
	Performance.add_custom_monitor(&"Village/Brains peak", func() -> int: return brains_peak)


# The monitors go when AiStats does. Left in Performance, they would outlive
# this script, and the game would crash as it quits.
func _exit_tree() -> void:
	for id in Performance.get_custom_monitor_names():
		if String(id).begins_with("Village/"):
			Performance.remove_custom_monitor(id)


## Adds the time a guard spent looking and choosing what to do, in
## microseconds.
func add_thinking(usec: int) -> void:
	_frame_usec += usec


## Counts a villager's brain tick, and the time it took in microseconds.
func add_brain(usec: int) -> void:
	_frame_brains += 1
	_frame_usec += usec


## Counts a new path, found for a guard or a villager.
func add_path() -> void:
	_paths += 1


func _physics_process(delta: float) -> void:
	_frames += 1
	_usec += _frame_usec
	_peak_usec = maxi(_peak_usec, _frame_usec)
	_peak_brains = maxi(_peak_brains, _frame_brains)
	_frame_usec = 0
	_frame_brains = 0
	_elapsed += delta
	if _elapsed >= WINDOW:
		paths_per_second = roundi(_paths / _elapsed)
		think_time = _usec / 1e6 / _frames
		think_time_peak = _peak_usec / 1e6
		brains_peak = _peak_brains
		_elapsed = 0.0
		_frames = 0
		_usec = 0
		_peak_usec = 0
		_peak_brains = 0
		_paths = 0


# The guards and villagers in the scene tree.
func _people() -> int:
	var tree := get_tree()
	return tree.get_node_count_in_group(&"guards") + tree.get_node_count_in_group(&"villagers")
```

`scripts/guard.gd`: in `_ready()`, the agent's `path_changed` signal is
connected to `AiStats.add_path`, and `_physics_process()` times the
guard's looking, the meter and the state machine:

```gdscript
# SPDX-License-Identifier: MIT
class_name Guard
extends CharacterBody3D
## A village guard: a paper doll like the messenger, who walks wherever the
## navigation mesh lets them. They see ahead of them in a cone, drawn on the
## ground, that walls cut short, and seeing someone fills a suspicion meter,
## shown as a "?" over their head that grows. They hear noises on the event
## bus too: a noise in earshot fills the meter halfway, at least, and so does
## a villager telling them they saw someone where they shouldn't. At night
## they see half as far, but as far as by day into a night light's pool,
## and a guard with a lantern lights it. They step round the people they
## meet, as every agent in the village does.
##
## What the guard does about it is up to their states, the children of
## Machine. The guard's own script only senses, moves where a state sends
## them, and shows the emote.

## Emitted when the guard reaches the point go_to() sent them to.
signal arrived
## Emitted when the suspicion meter fills: the guard is sure they saw someone.
signal spotted(body: Node3D)
## Emitted when the guard catches someone. The Caught state emits it, not
## this script: @warning_ignore tells the editor that is meant.
@warning_ignore("unused_signal")
signal caught(body: Node3D)

## How high on a body the guard looks for it: the messenger's chest.
const TARGET_HEIGHT := 1.0
## How many rays draw the cone on the ground.
const FAN_RAYS := 24
const CONE_COLOR := Color(1.0, 0.85, 0.3, 0.4)
const SEEN_COLOR := Color(1.0, 0.3, 0.2, 0.45)

## Speeds in metres a second: walking on patrol, creeping up on something
## suspicious, and running in a chase.
@export var walk_speed := 2.0
@export var creep_speed := 1.2
@export var run_speed := 4.0
## The patrol route: a Node3D whose children are RoutePoints, in order.
@export var route: Node3D
## How far the guard sees by day, in metres.
@export var sight_range := 12.0
## How far the guard sees at night, as a share of sight_range. Someone who
## stands in a night light's pool is seen from the full sight_range.
@export_range(0.0, 1.0) var night_sight := 0.5
## How wide the guard sees, in degrees, from one edge of the cone to the other.
@export_range(10.0, 180.0, 1.0, "suffix:°") var sight_angle := 90.0
## Seconds the meter takes to fill when the guard sees someone right in front
## of them, and at the far end of their sight. At the cone's edge it takes
## twice as long.
@export var notice_time_near := 0.5
@export var notice_time_far := 3.0
## Seconds the full meter takes to empty once the guard sees no one.
@export var forget_time := 4.0
## How full a noise in earshot, or a villager's report, makes the meter, at
## least, from 0 to 1.
@export_range(0.0, 1.0) var noise_suspicion := 0.5
## Whether the guard carries a lantern, lit at night.
@export var lantern := false

## The body the guard sees this frame, or null.
var seen: Node3D = null
## The last body the guard saw, and where the guard last saw or heard
## someone.
var suspect: Node3D = null
var last_seen := Vector3.ZERO
## Whether the guard heard a noise this frame.
var heard := false
## How sure the guard is that someone is there, from 0 to 1.
var suspicion := 0.0
## Whether the guard looks round while standing still.
var looking := false
## Whether the guard shows "!" instead of "?". The states set it; turning it
## on plays the alert sting.
var alarmed := false:
	set(value):
		if value and not alarmed:
			_alert.play()
		alarmed = value

# Whether go_to() has sent the guard somewhere, and how fast.
var _moving := false
var _speed := 2.0
var _fan := ArrayMesh.new()
# How long avoidance has held them up, in seconds.
var _held_up := 0.0

@onready var _agent: NavigationAgent3D = $Agent
@onready var _doll: Doll = $Doll
@onready var _sight: Area3D = $Sight
@onready var _ray: RayCast3D = $Ray
@onready var _cone: MeshInstance3D = $Cone
@onready var _emote: AnimatedSprite3D = $Emote
@onready var _lantern: AnimatedSprite3D = $Doll/Lantern
@onready var _question: AudioStreamPlayer3D = $Question
@onready var _alert: AudioStreamPlayer3D = $Alert
@onready var _machine: StateMachine = $Machine


func _ready() -> void:
	_agent.navigation_finished.connect(arrived.emit)
	_agent.velocity_computed.connect(_on_velocity_computed)
	_agent.path_changed.connect(AiStats.add_path)
	(_sight.get_node("Shape") as CollisionShape3D).shape = _cone_shape()
	_cone.mesh = _fan
	Events.noise_made.connect(_on_noise_made)
	Events.stranger_reported.connect(_on_stranger_reported)
	Events.ai_shown.connect(_on_ai_shown)


## Sends the guard to a point, walking unless told another speed. The agent
## asks the navigation map for a path there.
func go_to(point: Vector3, speed := walk_speed) -> void:
	_moving = true
	_speed = speed
	_agent.target_position = point


## Stops the guard where they stand.
func stop() -> void:
	_moving = false


## Whether the guard is standing still: stopped, or arrived where go_to()
## sent them.
func is_standing() -> bool:
	return not _moving or _agent.is_navigation_finished()


## What the guard is thinking, for the AI view: their state, and while the
## meter is filling or draining, how full it is: "Suspicious 40%".
func thinking() -> String:
	var text := String(_machine.state.name)
	if suspicion > 0.0 and not alarmed:
		text += " %d%%" % roundi(suspicion * 100.0)
	return text


## Empties the suspicion meter: the guard forgets what they saw.
func forget() -> void:
	suspicion = 0.0


## Turns the guard to face a direction along the ground.
func face(direction: Vector3) -> void:
	direction.y = 0.0
	if not direction.is_zero_approx():
		_doll.heading = direction.normalized()


## How far the guard sees now: sight_range by day, night_sight of it at night.
func view_range() -> float:
	return sight_range if Game.is_day(Game.hour()) else sight_range * night_sight


## Whether the guard sees this body: near enough, inside the cone's angle, and
## with no wall between the guard's eyes and the body's chest. At night they
## see only as far as view_range(), unless the body stands in the light.
func sees(body: Node3D) -> bool:
	var to_body := body.global_position - global_position
	to_body.y = 0.0
	var lit := body is Messenger and (body as Messenger).in_light()
	if to_body.length() > (sight_range if lit else view_range()):
		return false
	if rad_to_deg(_facing().angle_to(to_body)) > sight_angle / 2.0:
		return false
	_ray.target_position = _ray.to_local(body.global_position + Vector3.UP * TARGET_HEIGHT)
	_ray.force_raycast_update()
	return not _ray.is_colliding()


# Each physics frame the guard senses, the current state decides what to do
# about it, and the guard moves and shows it.
func _physics_process(delta: float) -> void:
	# Looking, the meter and the state are the guard's thinking, timed for
	# the AI monitors.
	var start := Time.get_ticks_usec()
	_look()
	_suspect(delta)
	_machine.physics_update(delta)
	AiStats.add_thinking(Time.get_ticks_usec() - start)
	_move()
	_show_emote()
	_lantern.visible = lantern and not Game.is_day(Game.hour())
	heard = false


# The guard says which way they want to go; avoidance answers with a safe
# velocity in velocity_computed, which moves them.
func _move() -> void:
	var direction := Vector3.ZERO
	if not is_standing():
		# The next corner of the path, on the ground: the guard steers along
		# the ground and ignores the path's height.
		var next := _agent.get_next_path_position()
		direction = Vector3(next.x - global_position.x, 0.0, next.z - global_position.z).normalized()
	# Standing, the guard has the right of way, as a villager does.
	var standing := direction.is_zero_approx()
	_agent.avoidance_priority = Villager.STANDING_PRIORITY if standing else Villager.WALKING_PRIORITY
	_agent.velocity = direction * _speed
	if not standing:
		_doll.action = "run" if _speed > walk_speed else "walk"
		_doll.heading = direction
	else:
		_doll.action = "look" if looking else "idle"


# The safe velocity: the wanted one, turned aside from the other agents.
# Avoidance only steers, though, and never changes the path: with someone
# standing on a corner of it, it holds the walker there. Held up for
# Villager.HELD_UP_TIME, they walk on through until they are clear.
func _on_velocity_computed(safe_velocity: Vector3) -> void:
	var wanted := _agent.velocity
	if safe_velocity.dot(wanted) < wanted.length_squared() * 0.25:
		_held_up += get_physics_process_delta_time()
	else:
		_held_up = 0.0
	var moving := wanted if _held_up > Villager.HELD_UP_TIME else safe_velocity
	velocity.x = moving.x
	velocity.z = moving.z
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * get_physics_process_delta_time()
	move_and_slide()


# Turns the cone to the way the guard faces, finds who in it the guard can
# see, and draws it.
func _look() -> void:
	var facing := _facing()
	_sight.rotation.y = atan2(-facing.x, -facing.z)
	seen = null
	for body: Node3D in _sight.get_overlapping_bodies():
		if sees(body):
			seen = body
			suspect = body
			last_seen = body.global_position
	_draw_cone()


## How long the meter takes to fill, in seconds, while the guard sees someone
## `distance` metres away and `angle` degrees off the way they face: from
## notice_time_near at their feet to notice_time_far at the end of their
## sight, and twice that at the cone's edge.
func fill_time(distance: float, angle: float) -> float:
	var far := clampf(distance / sight_range, 0.0, 1.0)
	var edge := clampf(angle / (sight_angle / 2.0), 0.0, 1.0)
	return lerpf(notice_time_near, notice_time_far, far) * lerpf(1.0, 2.0, edge)


# The AI view: the agent draws the guard's path while the navigation
# server draws its debug view.
func _on_ai_shown(shown: bool) -> void:
	_agent.debug_enabled = shown


# A noise on the bus: within its radius, the guard hears it.
func _on_noise_made(at: Vector3, radius: float) -> void:
	if at.distance_to(global_position) <= radius:
		_hear(at)


# A villager's report on the bus. The guard who was told takes it as they
# would a noise from the place where the villager saw someone.
func _on_stranger_reported(at: Vector3, guard: Node3D) -> void:
	if guard == self:
		_hear(at)


# The guard turns suspicious of a place they heard of: the meter at least
# noise_suspicion full, and the states see `heard` this frame or the next.
func _hear(at: Vector3) -> void:
	heard = true
	last_seen = at
	suspicion = maxf(suspicion, noise_suspicion)


# Fills the meter while the guard sees someone and drains it otherwise.
# spotted is emitted when it fills.
func _suspect(delta: float) -> void:
	var was_full := suspicion >= 1.0
	if seen != null:
		var to_seen := seen.global_position - global_position
		to_seen.y = 0.0
		var time := fill_time(to_seen.length(), rad_to_deg(_facing().angle_to(to_seen)))
		suspicion = minf(1.0, suspicion + delta / time)
	else:
		suspicion = maxf(0.0, suspicion - delta / forget_time)
	if suspicion >= 1.0 and not was_full:
		spotted.emit(seen)


# "!" while alarmed; otherwise "?" while the meter is above 0, growing from
# half size to full as it fills; nothing when it is empty.
func _show_emote() -> void:
	if alarmed:
		_emote.play(&"alert")
		_emote.scale = Vector3.ONE
	elif suspicion > 0.0:
		if not _emote.visible:
			_question.play()
		_emote.play(&"question")
		_emote.scale = Vector3.ONE * lerpf(0.5, 1.0, suspicion)
	_emote.visible = alarmed or suspicion > 0.0


func _facing() -> Vector3:
	return _doll.heading


# The cone as a solid the Area3D can use: a wedge from the guard's feet to
# sight_range ahead, as wide as sight_angle and taller than anyone.
func _cone_shape() -> ConvexPolygonShape3D:
	var half := deg_to_rad(sight_angle / 2.0)
	var points := PackedVector3Array([Vector3(0, -0.5, 0), Vector3(0, 3.0, 0)])
	for i in 7:
		var edge := Vector3.FORWARD.rotated(Vector3.UP, lerpf(-half, half, i / 6.0)) * sight_range * 1.02
		points.append(edge + Vector3(0, -0.5, 0))
		points.append(edge + Vector3(0, 3.0, 0))
	var shape := ConvexPolygonShape3D.new()
	shape.points = points
	return shape


# The cone on the ground: a fan of triangles from the guard's feet, each edge
# as long as a ray at eye height gets before it hits a wall. The mesh is made
# again every frame from an array of corners, three to a triangle.
func _draw_cone() -> void:
	var half := deg_to_rad(sight_angle / 2.0)
	var corners := PackedVector3Array()
	var previous := Vector3.ZERO
	for i in FAN_RAYS + 1:
		var direction := _facing().rotated(Vector3.UP, lerpf(half, -half, float(i) / FAN_RAYS))
		var edge := direction * _clear_distance(direction)
		if i > 0:
			corners.append_array([Vector3.ZERO, previous, edge])
		previous = edge
	var colors := PackedColorArray()
	colors.resize(corners.size())
	colors.fill(SEEN_COLOR if seen != null else CONE_COLOR)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = corners
	arrays[Mesh.ARRAY_COLOR] = colors
	_fan.clear_surfaces()
	_fan.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)


# How far the guard sees along a direction before a wall stops the view.
func _clear_distance(direction: Vector3) -> float:
	_ray.target_position = direction * view_range()
	_ray.force_raycast_update()
	if not _ray.is_colliding():
		return view_range()
	var hit := _ray.get_collision_point() - _ray.global_position
	return Vector2(hit.x, hit.z).length()
```

`scripts/villager.gd`: the same connection in `_ready()`, and `_think()`
times the brain's tick:

```gdscript
# SPDX-License-Identifier: MIT
class_name Villager
extends CharacterBody3D
## A villager who keeps a daily Schedule. Their Brain, a behavior tree of
## child nodes, decides what they do, ten times a second: step out of a
## chase's way, or else run to tell a guard of a stranger they see where no
## one should be, or else go to the place of the entry for the hour, a
## Marker3D in the group places, and work or chat there facing the way the
## marker points, or go in at home; or else stroll near the place. This
## script is the body the brain drives: it walks and runs, sees, calls out,
## opens the door, and shows what the villager is doing. The village is laid
## out from the clock: a villager starts where their schedule puts them at
## that hour. Walking, they step round the other people on the way.

## Avoidance priorities: an agent ignores those with a lower one, so walkers
## go round anyone standing still, who keeps their place.
const STANDING_PRIORITY := 1.0
const WALKING_PRIORITY := 0.5
## How long a walker gets nowhere before walking on through, in seconds.
const HELD_UP_TIME := 1.0
## How often the brain thinks, in seconds: ten times a second.
const THINK_TIME := 0.1
## How near a point counts as there, along the ground, in metres.
const ARRIVE_DISTANCE := 0.6
## How high on a body the villager looks for it: the messenger's chest.
const TARGET_HEIGHT := 1.0

## Who the villager is: "baker", "miller", "housekeeper" or another name.
@export var person := ""
## Their day.
@export var schedule: Schedule
## Their clothes: a SpriteFrames for each of the doll's layers. With no hat,
## the Hat layer is hidden.
@export var body: SpriteFrames
@export var outfit: SpriteFrames
@export var hair: SpriteFrames
@export var hat: SpriteFrames
## How fast they walk and run, in metres a second.
@export var walk_speed := 1.5
@export var run_speed := 3.5
## How far the villager notices someone, in metres. They aren't on watch, so
## they have no cone: they notice anyone that near whom no wall hides.
@export var sight := 10.0

## The schedule entry the villager follows now.
var entry: ScheduleEntry = null
## Whether they are at home, indoors and out of sight.
var inside := false
## What they are doing: "work", "chat" or "home" where they stand, "report"
## on the way to a guard, or "" for nothing. The brain's actions set it; the
## doll and the emote show it.
var doing := ""
## Where the villager last saw someone where they shouldn't be. One leaf of
## the brain writes it and another tells it to a guard.
var stranger_at := Vector3.ZERO

# Whether they are on their way somewhere, and how fast.
var _walking := false
var _speed := 1.5
# How long avoidance has held them up, in seconds.
var _held_up := 0.0
# Seconds since the brain last thought, less what it has caught up on.
var _since_think := 0.0

@onready var _agent: NavigationAgent3D = $Agent
@onready var _doll: Doll = $Doll
@onready var _emote: AnimatedSprite3D = $Emote
@onready var _door: AudioStreamPlayer3D = $Door
@onready var _call: AudioStreamPlayer3D = $Call
@onready var _ray: RayCast3D = $Ray
@onready var _brain: BTNode = $Brain


# The clothes go on as the villager enters the tree, before the doll's own
# _ready() starts its layers playing.
func _enter_tree() -> void:
	var clothes: Dictionary[String, SpriteFrames] = {
		"Body": body, "Outfit": outfit, "Hair": hair, "Hat": hat,
	}
	for layer: String in clothes:
		var sprite := get_node("Doll/" + layer) as AnimatedSprite3D
		sprite.sprite_frames = clothes[layer]
		sprite.visible = clothes[layer] != null


func _ready() -> void:
	_agent.velocity_computed.connect(_on_velocity_computed)
	_agent.path_changed.connect(AiStats.add_path)
	Events.ai_shown.connect(_on_ai_shown)
	# Laid out from the clock: at the place of the entry that holds now, and
	# indoors already if that is home. Then the brain thinks once, at once.
	entry = schedule.entry_at(Game.hour())
	var place := place_of(entry)
	global_position = place.global_position
	settle(place)
	_set_inside(entry.activity == "home")
	_think()


## The Marker3D in the group places that an entry names, or null.
func place_of(at: ScheduleEntry) -> Marker3D:
	for place: Marker3D in get_tree().get_nodes_in_group(&"places"):
		if place.name == at.place:
			return place
	return null


## Walks to a point, or runs at run_speed, coming out of doors first if
## they are in.
func walk_to(point: Vector3, speed := walk_speed) -> void:
	if inside:
		_set_inside(false)
		_door.play()
	_agent.target_position = point
	_walking = true
	_speed = speed


## Stops walking, where they stand.
func stop() -> void:
	_walking = false


func is_walking() -> bool:
	return _walking


## Whether they are walking to a point.
func is_heading_for(point: Vector3) -> bool:
	return _walking and _agent.target_position.is_equal_approx(point)


## Whether they stand at a point, within ARRIVE_DISTANCE along the ground.
func is_at(point: Vector3) -> bool:
	var along_ground := Vector2(point.x - global_position.x, point.z - global_position.z)
	return along_ground.length() <= ARRIVE_DISTANCE


## Turns the way a place's marker points (its −Z).
func settle(place: Marker3D) -> void:
	face(-place.global_basis.z)


## Turns to face a direction along the ground.
func face(direction: Vector3) -> void:
	direction.y = 0.0
	if not direction.is_zero_approx():
		_doll.heading = direction.normalized()


## Goes in at their door, out of sight.
func go_in() -> void:
	if not inside:
		_set_inside(true)
		_door.play()


## Whether the villager sees target: within sight along the ground, and no
## wall between their eyes and its chest. (Not called body: that name is
## taken, by the doll's body frames above.)
func sees(target: Node3D) -> bool:
	var to_target := target.global_position - global_position
	if Vector2(to_target.x, to_target.z).length() > sight:
		return false
	_ray.target_position = _ray.to_local(target.global_position + Vector3.UP * TARGET_HEIGHT)
	_ray.force_raycast_update()
	return not _ray.is_colliding()


## Calls out, for a guard to hear.
func call_out() -> void:
	_call.play()


## What the villager is thinking, for the AI view: the branch of the brain
## that ran last, and under it the leaf that acted: "FollowSchedule" over
## "DoActivity". Wander is a branch and a leaf at once.
func thinking() -> String:
	return "\n".join(_brain.chosen_names().slice(1))


## Whether the satchel still holds a letter for this villager.
func expects_letter() -> bool:
	return person in Game.RECIPIENTS and person not in Game.letters()


## The nearest guard chasing someone (alarmed) within `within` metres, or
## null.
func nearest_chase(within: float) -> Guard:
	var nearest: Guard = null
	var best := within
	for guard: Guard in get_tree().get_nodes_in_group(&"guards"):
		var distance := guard.global_position.distance_to(global_position)
		if guard.alarmed and distance <= best:
			best = distance
			nearest = guard
	return nearest


# The brain thinks every THINK_TIME, keeping the time left over so that
# it thinks ten times a second whatever the frame rate, and once more the
# moment the villager arrives somewhere. The villager says which way they
# want to go; avoidance answers with a safe velocity in velocity_computed,
# which moves them.
func _physics_process(delta: float) -> void:
	_since_think += delta
	if _since_think >= THINK_TIME:
		_since_think -= THINK_TIME
		_think()
	var direction := Vector3.ZERO
	if _walking:
		if _agent.is_navigation_finished():
			_walking = false
			_think()
		else:
			var next := _agent.get_next_path_position() - global_position
			direction = Vector3(next.x, 0.0, next.z).normalized()
	# Standing at their place, a villager has the right of way: walkers go
	# round them. Two walkers share the stepping aside.
	var standing := direction.is_zero_approx()
	_agent.avoidance_priority = STANDING_PRIORITY if standing else WALKING_PRIORITY
	_agent.velocity = direction * _speed
	if not standing:
		_doll.heading = direction
	_show_activity()


# The safe velocity: the wanted one, turned aside from the other agents.
# Avoidance only steers, though, and never changes the path: with someone
# standing on a corner of it, it holds the walker there. Held up for
# HELD_UP_TIME, they walk on through until they are clear.
func _on_velocity_computed(safe_velocity: Vector3) -> void:
	var wanted := _agent.velocity
	if safe_velocity.dot(wanted) < wanted.length_squared() * 0.25:
		_held_up += get_physics_process_delta_time()
	else:
		_held_up = 0.0
	var moving := wanted if _held_up > HELD_UP_TIME else safe_velocity
	velocity.x = moving.x
	velocity.z = moving.z
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * get_physics_process_delta_time()
	move_and_slide()


# The brain thinks: the entry for the hour, then one tick of the tree,
# timed for the AI monitors.
func _think() -> void:
	var start := Time.get_ticks_usec()
	entry = schedule.entry_at(Game.hour())
	_brain.tick(THINK_TIME)
	AiStats.add_brain(Time.get_ticks_usec() - start)


# The AI view: the agent draws the villager's path.
func _on_ai_shown(shown: bool) -> void:
	_agent.debug_enabled = shown


# Indoors the villager is out of sight and out of everyone's way: on no
# physics layer, and no avoidance agent that others steer round.
func _set_inside(value: bool) -> void:
	inside = value
	visible = not inside
	collision_layer = 0 if inside else 4
	_agent.avoidance_enabled = not inside


# Walking, running, working or idle, with a note over the head at work,
# dots while chatting, and "!" all the way to a guard with news.
func _show_activity() -> void:
	var working := not _walking and doing == "work"
	var chatting := not _walking and doing == "chat"
	var reporting := doing == "report"
	if _walking:
		_doll.action = "run" if _speed > walk_speed else "walk"
	else:
		_doll.action = "work" if working else "idle"
	_emote.visible = working or chatting or reporting
	if reporting:
		_emote.play(&"alert")
	elif _emote.visible:
		_emote.play(&"note" if working else &"talk")
```

The crowd, `scripts/crowd_test.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## A test of the AI under load, run on its own with F6: the village map at
## noon and a crowd of villagers strolling round the market, with no
## messenger and no guards. Watch the debugger's Profiler and Monitors tabs
## while it runs.

const VILLAGER := preload("res://scenes/villager.tscn")
## The crowd's clothes, handed out in turn. The lists are of different
## lengths, so the mix comes out different for each villager.
const BODIES: Array[SpriteFrames] = [
	preload("res://assets/art/char_folk_0bas_body_v01.tres"),
	preload("res://assets/art/char_folk_0bas_body_v02.tres"),
	preload("res://assets/art/char_folk_0bas_body_v03.tres"),
]
const OUTFITS: Array[SpriteFrames] = [
	preload("res://assets/art/char_folk_1out_apro_v01.tres"),
	preload("res://assets/art/char_folk_1out_drss_v01.tres"),
	preload("res://assets/art/char_folk_1out_smck_v01.tres"),
	preload("res://assets/art/char_folk_1out_apro_v02.tres"),
	preload("res://assets/art/char_folk_1out_drss_v02.tres"),
	preload("res://assets/art/char_folk_1out_smck_v02.tres"),
	preload("res://assets/art/char_folk_1out_drss_v03.tres"),
]
const HAIRS: Array[SpriteFrames] = [
	preload("res://assets/art/char_folk_4har_crop_v01.tres"),
	preload("res://assets/art/char_folk_4har_bunn_v01.tres"),
	preload("res://assets/art/char_folk_4har_tail_v01.tres"),
	preload("res://assets/art/char_folk_4har_long_v01.tres"),
	preload("res://assets/art/char_folk_4har_crop_v02.tres"),
	preload("res://assets/art/char_folk_4har_long_v02.tres"),
]
## Every other villager goes bareheaded.
const HATS: Array[SpriteFrames] = [
	preload("res://assets/art/char_folk_5hat_strw_v01.tres"),
	null,
	preload("res://assets/art/char_folk_5hat_kerc_v01.tres"),
	null,
	preload("res://assets/art/char_folk_5hat_kerc_v02.tres"),
	null,
]

## How many villagers.
@export var count := 40
## The places they stroll near, handed out in turn.
@export var places: Array[StringName] = [&"Well", &"BakerFront", &"FruitFront", &"ClothStall",
		&"BakerHome"]

@onready var _map: Map = $Map


func _ready() -> void:
	_map.show_hour(12.0)
	for i in count:
		var entry := ScheduleEntry.new()
		entry.hour = 0.0
		entry.place = places[i % places.size()]
		entry.activity = "wander"
		var villager := VILLAGER.instantiate() as Villager
		# Each needs a name of their own: it seeds where they stroll.
		villager.name = "Crowd%d" % (i + 1)
		villager.schedule = Schedule.new()
		villager.schedule.entries = [entry]
		villager.body = BODIES[i % BODIES.size()]
		villager.outfit = OUTFITS[i % OUTFITS.size()]
		villager.hair = HAIRS[i % HAIRS.size()]
		villager.hat = HATS[i % HATS.size()]
		add_child(villager)
```

**Why it works:** `Performance.add_custom_monitor()` gives the debugger
a function to call: about once a second, the running game calls each one
and sends the number to the editor, which plots it in **Monitors** under
the part before the slash, *Village*. (The editor writes each word of a
name with a capital, so a group called AI would show as *Ai*.) Guards
and villagers time their own thinking with `Time.get_ticks_usec()`, and
`AiStats`, last in every physics frame (`process_physics_priority` 100),
adds the frame up, so it can report the busiest frame and not only the
average: at 60 fps a frame has 16.7 ms for everything, and one long
frame is a stutter, however quick the others are. The monitors are taken
out again in `_exit_tree()`: left behind, they would outlive the script,
and the game would crash as it closes.

**Screenshot:**

![Project Settings, Globals, Autoload: AiStats boxed, last in the list under Events, with the path res://scripts/ai_stats.gd and Enable ticked](../../docs/img/08/step-26.png)

The crowd test scene:

![crowd_test.tscn in the 3D editor, a close view of the well: CrowdTest, Map and Camera boxed in the Scene dock, and the Inspector's Count (40) and Places boxed under crowd_test.gd](../../docs/img/08/step-26-crowd.png)

**Checkpoint:** open `scenes/crowd_test.tscn` and press **F6** (Run
Current Scene, the clapperboard at the top right): forty villagers
stroll round the market at noon. Leave it running and go back to the
editor. At the bottom, click **Debugger**, then the **Monitors** tab. The
last group in the list is **Village**, every word written with a
capital; tick its five boxes. *People* says 40. *Paths Per Second*
jumps to a few hundred in the first second, while everyone finds a
first path and the map settles, then stays under ten: a villager gets a
new path only when they set off somewhere. *Thinking Per Frame* is
about 0.15 ms, but *Thinking Peak* is about 1 ms, seven or eight times
as much, and *Brains Peak* is 40, or 41. Each brain thinks ten times a
second, and all forty think in the same frame: one frame in six does
all the thinking, and the five between do none. (The times depend on
your computer; that shape doesn't.) Step 27 spreads it out. Now click
the **Profiler** tab, **Start**, wait a few seconds and **Stop**. The
graph shows each frame's time; click a frame, and the list breaks it
down, with **Script Functions** naming each function and how many times
it ran (the doll's `_process`, 40 times, once for each villager). Close
the game's window: it closes without an error.

![The crowd test running, with the Debugger's Monitors tab open under the 3D view: the Village group's five boxes ticked and boxed, People 40, Paths Per Second 7, Thinking Per Frame 0.14 ms, Thinking Peak 1.12 ms and Brains Peak 40, and their five graphs beside the list](../../docs/img/08/step-26-monitors.png)

![The Profiler tab after Start and Stop: Frame Time and Physics Frame Time ticked, a few seconds of frame times in the graph, and under Script Functions the doll's _process called 40 times in the frame](../../docs/img/08/step-26-profiler.png)

![The crowd test's own window: forty villagers in hats, aprons and dresses fill the market round the well, the stalls and the hand cart](../../docs/img/08/step-26-game.png)

**If it goes wrong:**

- *The game crashes as it closes, or the Output says "BUG: Unreferenced
  static string".* `ai_stats.gd` has no `_exit_tree()`, so the monitors
  are still registered when the game quits. Add it as above.
- *"Identifier "AiStats" not declared in the current scope".* The
  autoload is missing or named differently: in **Project Settings >
  Globals > Autoload** its name must be `AiStats`, as in the code.
- *Monitors has no Village group.* The game isn't running, or it has
  only just started: the group joins the list once the game has sent its
  monitors' names. Press **F6** again and wait a second; the group is at
  the bottom of the list.
- *Brains Peak stays at 0, with forty villagers walking.*
  `villager.gd` is the one from step 25: its `_think()` doesn't call
  `AiStats.add_brain()`. Replace it as above.

**Solution:** [solutions/step-26/](solutions/step-26/)

### Step 27: AI that thinks less often

**Goal:** the villagers take turns at thinking, each still ten times a
second but only a few in any one frame, and a chasing guard finds a new
path only when it matters; then the monitors show the difference.

**Nodes and settings:**

1. **Turns.** Create `scripts/turns.gd` with its code from below. In
   **Project > Project Settings > Globals > Autoload**, click
   **Select Script/Scene**, pick it and click **Open**: it joins the list
   as `Turns`, under `AiStats`. Close Project Settings. Do this first: the
   new `villager.gd` calls `Turns`.
2. **The scripts.** Replace `scripts/villager.gd`, `scripts/ai_stats.gd`
   and `scripts/guard_states/chase.gd` with their code from below. No
   scene changes.

**Code:** the turns, `scripts/turns.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## Hands out turns to think. Every villager's brain still thinks ten times a
## second, but not all in the same frame: each physics frame, the next few in
## the queue think, as many as it takes to go round everyone ten times a
## second. Forty villagers are six or seven a frame, not forty every sixth
## frame and none between. An autoload: villagers join the queue as they
## come into the scene tree and leave it as they go.

## Everyone who takes turns, in order.
var _queue: Array[Villager] = []
## The one whose turn is next.
var _next := 0
## Turns owed and not given yet: part of one, carried to the next frame.
var _owed := 0.0


## Puts a villager at the end of the queue.
func join(villager: Villager) -> void:
	_queue.append(villager)


## Takes a villager out of the queue. Those after them move up, and the
## turn stays with whoever was next.
func leave(villager: Villager) -> void:
	var index := _queue.find(villager)
	if index < 0:
		return
	_queue.remove_at(index)
	if index < _next:
		_next -= 1


## How many villagers take turns.
func size() -> int:
	return _queue.size()


func _physics_process(delta: float) -> void:
	# Each villager is owed a turn every THINK_TIME: with forty, that is 6.67
	# turns a frame at 60 fps, so a frame gives six or seven and carries the
	# part of a turn left over. No one thinks twice in a frame: after a long
	# frame, what is owed beyond one round is dropped, not saved up.
	_owed += _queue.size() * delta / Villager.THINK_TIME
	var turns := mini(floori(_owed), _queue.size())
	_owed = minf(_owed - turns, 1.0)
	for i in turns:
		if _next >= _queue.size():
			_next = 0
		_queue[_next].think()
		_next += 1
```

`scripts/villager.gd`: the villager joins `Turns` in `_enter_tree()` and
leaves in the new `_exit_tree()`; `_since_think` and its timer in
`_physics_process()` are gone, and `_think()` is now `think()`, since
`Turns` calls it. It still thinks the moment it arrives somewhere:

```gdscript
# SPDX-License-Identifier: MIT
class_name Villager
extends CharacterBody3D
## A villager who keeps a daily Schedule. Their Brain, a behavior tree of
## child nodes, decides what they do, ten times a second: step out of a
## chase's way, or else run to tell a guard of a stranger they see where no
## one should be, or else go to the place of the entry for the hour, a
## Marker3D in the group places, and work or chat there facing the way the
## marker points, or go in at home; or else stroll near the place. This
## script is the body the brain drives: it walks and runs, sees, calls out,
## opens the door, and shows what the villager is doing. The village is laid
## out from the clock: a villager starts where their schedule puts them at
## that hour. Walking, they step round the other people on the way.

## Avoidance priorities: an agent ignores those with a lower one, so walkers
## go round anyone standing still, who keeps their place.
const STANDING_PRIORITY := 1.0
const WALKING_PRIORITY := 0.5
## How long a walker gets nowhere before walking on through, in seconds.
const HELD_UP_TIME := 1.0
## How often the brain thinks, in seconds: ten times a second, each in its
## turn (see Turns).
const THINK_TIME := 0.1
## How near a point counts as there, along the ground, in metres.
const ARRIVE_DISTANCE := 0.6
## How high on a body the villager looks for it: the messenger's chest.
const TARGET_HEIGHT := 1.0

## Who the villager is: "baker", "miller", "housekeeper" or another name.
@export var person := ""
## Their day.
@export var schedule: Schedule
## Their clothes: a SpriteFrames for each of the doll's layers. With no hat,
## the Hat layer is hidden.
@export var body: SpriteFrames
@export var outfit: SpriteFrames
@export var hair: SpriteFrames
@export var hat: SpriteFrames
## How fast they walk and run, in metres a second.
@export var walk_speed := 1.5
@export var run_speed := 3.5
## How far the villager notices someone, in metres. They aren't on watch, so
## they have no cone: they notice anyone that near whom no wall hides.
@export var sight := 10.0

## The schedule entry the villager follows now.
var entry: ScheduleEntry = null
## Whether they are at home, indoors and out of sight.
var inside := false
## What they are doing: "work", "chat" or "home" where they stand, "report"
## on the way to a guard, or "" for nothing. The brain's actions set it; the
## doll and the emote show it.
var doing := ""
## Where the villager last saw someone where they shouldn't be. One leaf of
## the brain writes it and another tells it to a guard.
var stranger_at := Vector3.ZERO

# Whether they are on their way somewhere, and how fast.
var _walking := false
var _speed := 1.5
# How long avoidance has held them up, in seconds.
var _held_up := 0.0

@onready var _agent: NavigationAgent3D = $Agent
@onready var _doll: Doll = $Doll
@onready var _emote: AnimatedSprite3D = $Emote
@onready var _door: AudioStreamPlayer3D = $Door
@onready var _call: AudioStreamPlayer3D = $Call
@onready var _ray: RayCast3D = $Ray
@onready var _brain: BTNode = $Brain


# The clothes go on as the villager enters the tree, before the doll's own
# _ready() starts its layers playing.
func _enter_tree() -> void:
	var clothes: Dictionary[String, SpriteFrames] = {
		"Body": body, "Outfit": outfit, "Hair": hair, "Hat": hat,
	}
	for layer: String in clothes:
		var sprite := get_node("Doll/" + layer) as AnimatedSprite3D
		sprite.sprite_frames = clothes[layer]
		sprite.visible = clothes[layer] != null
	# In the tree, the villager takes turns at thinking with everyone else.
	Turns.join(self)


func _exit_tree() -> void:
	Turns.leave(self)


func _ready() -> void:
	_agent.velocity_computed.connect(_on_velocity_computed)
	_agent.path_changed.connect(AiStats.add_path)
	Events.ai_shown.connect(_on_ai_shown)
	# Laid out from the clock: at the place of the entry that holds now, and
	# indoors already if that is home. Then the brain thinks once, at once.
	entry = schedule.entry_at(Game.hour())
	var place := place_of(entry)
	global_position = place.global_position
	settle(place)
	_set_inside(entry.activity == "home")
	think()


## The Marker3D in the group places that an entry names, or null.
func place_of(at: ScheduleEntry) -> Marker3D:
	for place: Marker3D in get_tree().get_nodes_in_group(&"places"):
		if place.name == at.place:
			return place
	return null


## Walks to a point, or runs at run_speed, coming out of doors first if
## they are in.
func walk_to(point: Vector3, speed := walk_speed) -> void:
	if inside:
		_set_inside(false)
		_door.play()
	_agent.target_position = point
	_walking = true
	_speed = speed


## Stops walking, where they stand.
func stop() -> void:
	_walking = false


func is_walking() -> bool:
	return _walking


## Whether they are walking to a point.
func is_heading_for(point: Vector3) -> bool:
	return _walking and _agent.target_position.is_equal_approx(point)


## Whether they stand at a point, within ARRIVE_DISTANCE along the ground.
func is_at(point: Vector3) -> bool:
	var along_ground := Vector2(point.x - global_position.x, point.z - global_position.z)
	return along_ground.length() <= ARRIVE_DISTANCE


## Turns the way a place's marker points (its −Z).
func settle(place: Marker3D) -> void:
	face(-place.global_basis.z)


## Turns to face a direction along the ground.
func face(direction: Vector3) -> void:
	direction.y = 0.0
	if not direction.is_zero_approx():
		_doll.heading = direction.normalized()


## Goes in at their door, out of sight.
func go_in() -> void:
	if not inside:
		_set_inside(true)
		_door.play()


## Whether the villager sees target: within sight along the ground, and no
## wall between their eyes and its chest. (Not called body: that name is
## taken, by the doll's body frames above.)
func sees(target: Node3D) -> bool:
	var to_target := target.global_position - global_position
	if Vector2(to_target.x, to_target.z).length() > sight:
		return false
	_ray.target_position = _ray.to_local(target.global_position + Vector3.UP * TARGET_HEIGHT)
	_ray.force_raycast_update()
	return not _ray.is_colliding()


## Calls out, for a guard to hear.
func call_out() -> void:
	_call.play()


## What the villager is thinking, for the AI view: the branch of the brain
## that ran last, and under it the leaf that acted: "FollowSchedule" over
## "DoActivity". Wander is a branch and a leaf at once.
func thinking() -> String:
	return "\n".join(_brain.chosen_names().slice(1))


## Whether the satchel still holds a letter for this villager.
func expects_letter() -> bool:
	return person in Game.RECIPIENTS and person not in Game.letters()


## The nearest guard chasing someone (alarmed) within `within` metres, or
## null.
func nearest_chase(within: float) -> Guard:
	var nearest: Guard = null
	var best := within
	for guard: Guard in get_tree().get_nodes_in_group(&"guards"):
		var distance := guard.global_position.distance_to(global_position)
		if guard.alarmed and distance <= best:
			best = distance
			nearest = guard
	return nearest


# The brain thinks when Turns gives the villager a turn, and once more the
# moment the villager arrives somewhere. The villager says which way they
# want to go; avoidance answers with a safe velocity in velocity_computed,
# which moves them.
func _physics_process(_delta: float) -> void:
	var direction := Vector3.ZERO
	if _walking:
		if _agent.is_navigation_finished():
			_walking = false
			think()
		else:
			var next := _agent.get_next_path_position() - global_position
			direction = Vector3(next.x, 0.0, next.z).normalized()
	# Standing at their place, a villager has the right of way: walkers go
	# round them. Two walkers share the stepping aside.
	var standing := direction.is_zero_approx()
	_agent.avoidance_priority = STANDING_PRIORITY if standing else WALKING_PRIORITY
	_agent.velocity = direction * _speed
	if not standing:
		_doll.heading = direction
	_show_activity()


# The safe velocity: the wanted one, turned aside from the other agents.
# Avoidance only steers, though, and never changes the path: with someone
# standing on a corner of it, it holds the walker there. Held up for
# HELD_UP_TIME, they walk on through until they are clear.
func _on_velocity_computed(safe_velocity: Vector3) -> void:
	var wanted := _agent.velocity
	if safe_velocity.dot(wanted) < wanted.length_squared() * 0.25:
		_held_up += get_physics_process_delta_time()
	else:
		_held_up = 0.0
	var moving := wanted if _held_up > HELD_UP_TIME else safe_velocity
	velocity.x = moving.x
	velocity.z = moving.z
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity += get_gravity() * get_physics_process_delta_time()
	move_and_slide()


## The brain thinks: the entry for the hour, then one tick of the tree,
## timed for the AI monitors. Turns calls it ten times a second.
func think() -> void:
	var start := Time.get_ticks_usec()
	entry = schedule.entry_at(Game.hour())
	_brain.tick(THINK_TIME)
	AiStats.add_brain(Time.get_ticks_usec() - start)


# The AI view: the agent draws the villager's path.
func _on_ai_shown(shown: bool) -> void:
	_agent.debug_enabled = shown


# Indoors the villager is out of sight and out of everyone's way: on no
# physics layer, and no avoidance agent that others steer round.
func _set_inside(value: bool) -> void:
	inside = value
	visible = not inside
	collision_layer = 0 if inside else 4
	_agent.avoidance_enabled = not inside


# Walking, running, working or idle, with a note over the head at work,
# dots while chatting, and "!" all the way to a guard with news.
func _show_activity() -> void:
	var working := not _walking and doing == "work"
	var chatting := not _walking and doing == "chat"
	var reporting := doing == "report"
	if _walking:
		_doll.action = "run" if _speed > walk_speed else "walk"
	else:
		_doll.action = "work" if working else "idle"
	_emote.visible = working or chatting or reporting
	if reporting:
		_emote.play(&"alert")
	elif _emote.visible:
		_emote.play(&"note" if working else &"talk")
```

`scripts/ai_stats.gd` counts the brain ticks in each second too, in a
sixth monitor, *Brains per second*:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## Measures the AI, for the debugger's Monitors tab. Guards and villagers
## tell it how long they spend thinking and when they get a new path; it adds
## that up each physics frame and, once a second, works out what the AI
## monitors show: how many people there are, how many paths they got that
## second, how long thinking took in an average frame and in the busiest
## one, and how many brains ticked in the busiest frame and in the second.

## How long each set of numbers is gathered over, in seconds.
const WINDOW := 1.0

## The numbers for the last WINDOW. Paths found, each second:
var paths_per_second := 0
## The time spent thinking in an average physics frame, and in the busiest
## one, in seconds:
var think_time := 0.0
var think_time_peak := 0.0
## The most villager brains that ticked in one physics frame:
var brains_peak := 0
## Villager brain ticks, each second:
var brains_per_second := 0

# This physics frame so far: microseconds spent thinking, and brain ticks.
var _frame_usec := 0
var _frame_brains := 0
# This WINDOW so far.
var _elapsed := 0.0
var _frames := 0
var _usec := 0
var _peak_usec := 0
var _peak_brains := 0
var _brains := 0
var _paths := 0


func _ready() -> void:
	# Last in each physics frame, after everyone has thought, to add it up.
	process_physics_priority = 100
	# Monitors lists these under the part before the slash, every word with a
	# capital ("Paths Per Second"), which is why the group isn't AI: it would
	# show as "Ai".
	Performance.add_custom_monitor(&"Village/People", _people)
	Performance.add_custom_monitor(&"Village/Paths per second",
			func() -> int: return paths_per_second)
	Performance.add_custom_monitor(&"Village/Thinking per frame",
			func() -> float: return think_time, [], Performance.MONITOR_TYPE_TIME)
	Performance.add_custom_monitor(&"Village/Thinking peak",
			func() -> float: return think_time_peak, [], Performance.MONITOR_TYPE_TIME)
	Performance.add_custom_monitor(&"Village/Brains peak", func() -> int: return brains_peak)
	Performance.add_custom_monitor(&"Village/Brains per second",
			func() -> int: return brains_per_second)


# The monitors go when AiStats does. Left in Performance, they would outlive
# this script, and the game would crash as it quits.
func _exit_tree() -> void:
	for id in Performance.get_custom_monitor_names():
		if String(id).begins_with("Village/"):
			Performance.remove_custom_monitor(id)


## Adds the time a guard spent looking and choosing what to do, in
## microseconds.
func add_thinking(usec: int) -> void:
	_frame_usec += usec


## Counts a villager's brain tick, and the time it took in microseconds.
func add_brain(usec: int) -> void:
	_frame_brains += 1
	_frame_usec += usec


## Counts a new path, found for a guard or a villager.
func add_path() -> void:
	_paths += 1


func _physics_process(delta: float) -> void:
	_frames += 1
	_usec += _frame_usec
	_peak_usec = maxi(_peak_usec, _frame_usec)
	_peak_brains = maxi(_peak_brains, _frame_brains)
	_brains += _frame_brains
	_frame_usec = 0
	_frame_brains = 0
	_elapsed += delta
	if _elapsed >= WINDOW:
		paths_per_second = roundi(_paths / _elapsed)
		think_time = _usec / 1e6 / _frames
		think_time_peak = _peak_usec / 1e6
		brains_peak = _peak_brains
		brains_per_second = roundi(_brains / _elapsed)
		_elapsed = 0.0
		_frames = 0
		_usec = 0
		_peak_usec = 0
		_peak_brains = 0
		_brains = 0
		_paths = 0


# The guards and villagers in the scene tree.
func _people() -> int:
	var tree := get_tree()
	return tree.get_node_count_in_group(&"guards") + tree.get_node_count_in_group(&"villagers")
```

`scripts/guard_states/chase.gd`:

```gdscript
# SPDX-License-Identifier: MIT
extends GuardState
## The guard is sure: they run at whoever they saw. Four times a second they
## look again at where that is, and find a new path there only if it has
## moved a metre or more from where their path leads, or if they have got
## to the end of the path without them. Close enough, they catch them.
## Out of sight for a second, they have lost them, and Search.

## How often the guard looks at whether to find a new path, in seconds.
const REPATH_TIME := 0.25
## How far the one they chase must move from the end of the guard's path
## before the guard finds a new one, in metres.
const REPATH_DISTANCE := 1.0

## How near the guard must get to catch someone, in metres.
@export var catch_distance := 1.0
## How long the guard may go without seeing them before they are lost, in
## seconds.
@export var lose_time := 1.0

var _unseen := 0.0
var _repath := 0.0
# Where the guard's path leads.
var _path_to := Vector3.INF


func enter(_previous: StringName) -> void:
	guard.alarmed = true
	_unseen = 0.0
	_repath = 0.0
	_path_to = Vector3.INF


func physics_update(delta: float) -> void:
	if guard.seen != null:
		_unseen = 0.0
		var to_seen := guard.seen.global_position - guard.global_position
		to_seen.y = 0.0
		if to_seen.length() <= catch_distance:
			machine.transition_to(&"Caught")
			return
	else:
		_unseen += delta
		if _unseen >= lose_time:
			machine.transition_to(&"Search")
			return
	_repath -= delta
	if _repath <= 0.0:
		_repath = REPATH_TIME
		# A new path if they have moved a metre from where it leads, or if
		# the guard has got there and they are somewhere else.
		var moved := guard.last_seen.distance_to(_path_to) >= REPATH_DISTANCE
		if moved or (guard.is_standing() and guard.last_seen != _path_to):
			_path_to = guard.last_seen
			guard.go_to(_path_to, guard.run_speed)
```

**Why it works:** each villager is owed a turn every `THINK_TIME`, so
`Turns` owes the whole queue its size × 10 turns a second, and hands out
each frame what that comes to, carrying the part of a turn left over:
with forty villagers, six or seven a frame, going round the queue. Every
brain thinks as often as before, ten times a second, but the work that
fell in one frame of six is spread over all six. A guard still looks
every frame, since a cone that looked ten times a second could miss
someone crossing it, but setting `target_position` asks the navigation
server for a whole new path, even to the same place; the chase now asks
only when the one they chase has moved a metre from the end of the path,
or when the guard has got there and they haven't. Suspicious has done the
same since step 13, with half a metre.

**Screenshot:**

![Project Settings, Globals, Autoload: Turns boxed, last in the list under AiStats, with the path res://scripts/turns.gd and Enable ticked](../../docs/img/08/step-27.png)

**Checkpoint:** open `scenes/crowd_test.tscn` and press **F6**. In the
editor, open **Debugger > Monitors** and tick the six boxes in
**Village**. The first second is as before: every villager thinks once as
they come into the scene. After it, *Brains Peak* is about 8, six or
seven turns and one or two villagers who arrived somewhere in that frame,
down from 40. *Thinking Peak* is about a quarter of a millisecond, down
from about 1 ms and not far over *Thinking Per Frame*: the graphs show the
drop after the first second. *Brains Per Second* says about 405: four
hundred turns and the arrivals, the same thinking as at step 26, spread
out. Close the game, then press **F5** and play a little: the villagers
keep their rounds and wander as before, and a guard who sees you still
runs you down.

![The crowd test running, with the Debugger's Monitors tab open under the 3D view: the Village group's six boxes ticked and boxed, People 40, Paths Per Second 7, Thinking Per Frame 0.17 ms, Thinking Peak 0.26 ms, Brains Peak 8 and Brains Per Second 405, the peak graphs falling from a spike in the first second](../../docs/img/08/step-27-monitors.png)

**If it goes wrong:**

- *"Identifier "Turns" not declared in the current scope" in
  villager.gd.* The autoload is missing or named differently: add
  `scripts/turns.gd` as `Turns`, as in step 1.
- *Brains Peak is still 40.* `villager.gd` is the one from step 26, with
  its own timer, and nobody has joined `Turns`. Replace it as above.
- *The villagers stand still and Brains Per Second is 0.* `Turns` gives
  no turns: check that its `_physics_process()` is spelt so.
- *"Invalid call. Nonexistent function 'think' in base 'previously
  freed'" when the scene changes.* The villager joins `Turns` but never
  leaves: add `_exit_tree()` with `Turns.leave(self)`.

**Solution:** [solutions/step-27/](solutions/step-27/)

### Step 28: A shadow and light budget

**Goal:** the sun draws its shadows only as far as the game's camera can
see, which takes a sixth to a third of the draw calls off each frame,
depending on where you stand, and every other light stays without shadows and inside Compatibility's
limit of lights per object.

**Nodes and settings:**

1. **The map.** Replace `scripts/map.gd` with its code from below. It
   adds one setting, **Shadow Distance**, and `_ready()` hands it to the
   Sun.
2. **The village.** Open `scenes/village.tscn`, select `Map` and set
   **Shadow Distance** to `55` in the Inspector (a narrow Inspector cuts
   the name short, to *Shadow Dist*). Save.
3. **The crowd test.** Do the same in `scenes/crowd_test.tscn`: `Map`,
   **Shadow Distance** `55`. Leave `map.tscn` itself, and so the title's
   backdrop, at `100`: the title's camera looks right across the village.
4. **The other lights.** Nothing to change here, only to check. Open
   `scenes/lamp_post.tscn`, `scenes/house.tscn` and `scenes/hall.tscn` and
   select `Lit/Light`, then `scenes/guard.tscn` and select
   `Doll/Lantern/Glow`: in each, **Shadow > Enabled** is off. Only the Sun
   casts shadows.
5. **The light limit.** In **Project > Project Settings**, find
   **Rendering > Limits > OpenGL > Max Lights Per Object** (turn on
   **Advanced Settings** at the top right if the Limits section isn't
   there). Leave it at `8`.

**Code:** `scripts/map.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Map
extends Node3D
## The village's ground, buildings and light, used by the village and by the
## title's backdrop. show_hour() lights it for a time of day: the sun crosses
## the sky from sunrise to sunset, then the moon does, and the light and the
## sky change colour with the hour. At night the lamps and the windows light
## up, the nodes in the group night_lights, and the manor gate shuts.

## How high the sun and the moon climb, in degrees above the horizon.
const HIGHEST := 60.0
## The light's colour through the day, by hour. Its brightness is in the
## colour: it is dark at sunset, as the moon takes the sun's place on the
## other side of the sky, and again at sunrise, so the swap is never seen.
const LIGHT_COLORS: Dictionary[float, Color] = {
	0.0: Color(0.35, 0.42, 0.6),
	6.0: Color(0.15, 0.13, 0.18),
	7.0: Color(1.0, 0.65, 0.4),
	9.0: Color(1.0, 0.95, 0.85),
	18.0: Color(1.0, 0.92, 0.8),
	19.25: Color(1.0, 0.55, 0.3),
	20.0: Color(0.15, 0.13, 0.18),
	21.0: Color(0.35, 0.42, 0.6),
}
## The sky's colour overhead through the day, by hour.
const SKY_COLORS: Dictionary[float, Color] = {
	0.0: Color(0.04, 0.06, 0.14),
	6.0: Color(0.1, 0.1, 0.2),
	7.0: Color(0.45, 0.5, 0.68),
	9.0: Color(0.385, 0.454, 0.55),
	18.0: Color(0.385, 0.454, 0.55),
	19.25: Color(0.33, 0.33, 0.52),
	20.0: Color(0.12, 0.12, 0.25),
	21.0: Color(0.04, 0.06, 0.14),
}

## How far from the camera the sun and the moon cast shadows, in metres.
## Godot's default, 100, draws every building in the village into the
## shadow map, though the farthest ground the game's camera shows is about
## 43 m ahead of it: the village sets 55. The title's backdrop looks right
## across the village and keeps 100.
@export var shadow_distance := 100.0

var _light_colors := _gradient(LIGHT_COLORS)
var _sky_colors := _gradient(SKY_COLORS)
# The hour the light was last set for.
var _shown := -1.0

@onready var _sun: DirectionalLight3D = $Sun
@onready var _gate: Gate = $ManorGate
@onready var _sky := ($Environment as WorldEnvironment).environment.sky.sky_material \
		as ProceduralSkyMaterial


func _ready() -> void:
	_sun.directional_shadow_max_distance = shadow_distance


## Lights the village for a time of day, in hours: 19.5 is dusk. Godot works
## out the sky's light again whenever it changes, so the light changes once a
## game minute rather than every frame.
func show_hour(hour: float) -> void:
	if absf(hour - _shown) < 1.0 / 60.0:
		return
	# The first time, the map is laid out at once: the gate swings later.
	var first := _shown < 0.0
	_shown = hour
	var at := fposmod(hour, 24.0)
	var light := _light_colors.sample(at / 24.0)
	var sky := _sky_colors.sample(at / 24.0)
	_sun.light_color = light
	_sun.rotation_degrees = _light_angle(at)
	_sky.sky_top_color = sky
	# The horizon glows with the light's colour: orange at dawn and dusk.
	_sky.sky_horizon_color = sky.lerp(light, 0.5)
	# At night the lamps and the windows light up.
	get_tree().call_group(&"night_lights", &"set_visible", not Game.is_day(hour))
	# The manor gate is open by day and shut at night.
	_gate.set_open(Game.is_day(hour), first)


# Which way the light shines at an hour: by day from the sun, by night from
# the moon, each rising in the east and setting in the west.
func _light_angle(hour: float) -> Vector3:
	# 0 as the sun or the moon rises, 1 as it sets.
	var across: float
	if Game.is_day(hour):
		across = inverse_lerp(Game.SUNRISE, Game.SUNSET, hour)
	else:
		var night_hour := hour if hour >= Game.SUNSET else hour + 24.0
		across = inverse_lerp(Game.SUNSET, Game.SUNRISE + 24.0, night_hour)
	# A light shines along its -Z: tipped down by how high it stands, and
	# turned from shining west, risen in the east, through north to east.
	return Vector3(-HIGHEST * sin(PI * across), lerpf(90.0, -90.0, across), 0.0)


# A Gradient over a day, from colours by hour: hour 0 at offset 0, 24 at 1.
static func _gradient(colors: Dictionary[float, Color]) -> Gradient:
	var gradient := Gradient.new()
	var offsets := PackedFloat32Array()
	for hour in colors:
		offsets.append(hour / 24.0)
	gradient.offsets = offsets
	gradient.colors = PackedColorArray(colors.values())
	return gradient
```

**Why it works:** before each frame, a DirectionalLight3D draws its
shadow map: every object that casts a shadow within its **Max Distance**
of the camera is drawn again, as the sun sees it. Godot's default, 100 m,
takes in the whole village. But the game's camera, 30 m out at 30
degrees with its narrow lens, shows no ground farther than about 43 m
ahead of it (straight ahead, which is how the distance is measured), so
much of that drawing was for shadows nobody could see. At 55 m the
shadows only begin to fade at 44 m (**Fade Start** is 0.8 of the
distance), past the top of the screen. Measured at the market: 280 draw
calls at noon fall to 223, and 281 at night, by moonlight, to 237; at the
west edge, 191 at noon to 123.

![The village scene with Map selected and boxed in the Scene dock, and its Shadow Distance, 55.0, boxed in the Inspector; the 3D view shows the market from above](../../docs/img/08/step-28.png)

The setting belongs to the Map instance in each scene, not to
`map.tscn`, because the title's backdrop uses the same map with a camera
that sees far across it. `map.gd` passes it on to the Sun's own setting:

![map.tscn with Sun selected; the Inspector's Directional Shadow group open, with Mode PSSM 4 Split, Split 1 0.1, Split 2 0.2, Split 3 0.5, Fade Start 0.8 and Max Distance 100.0 boxed](../../docs/img/08/step-28-sun.png)

The lamps, the lit windows and the lanterns light without shadows. In
Compatibility, a light without shadows adds no draw calls: each mesh is
drawn once, with the lights that reach it worked out in its shader, up to
**Max Lights Per Object**; past that, the extra lights are left off that
mesh. A light with shadows draws a shadow map of its own: one lamp's
shadows cost about 30 more draw calls at the market at night (243 to
271), all four lamps' 120. The village never reaches the limit: at night,
a picture with the limit raised to 32 is the same as at 8, pixel for
pixel.

Why not hide far props with a **Visibility Range**, or fade far lights
with **Distance Fade**? Both pay off where a camera looks out far over
many things, as a third-person camera does. This camera looks down, and
Godot already skips whatever is off screen: ranges on the barrels and
haystacks gave the same draw calls at three places by day and by night,
and over the title's backdrop. A fading light without shadows saves no
draw calls either. Measure first: here, the shadow distance was the cost.

**Checkpoint:** open `scenes/crowd_test.tscn`, set its Map's **Shadow
Distance** back to `100` for a moment and press **F6**. In **Debugger >
Monitors**, tick **Raster > Total Objects Drawn** and **Total Draw
Calls**: about 399 each. Close the game, set **Shadow Distance** to `55`
and press **F6** again: about 358, a tenth fewer. Save the scene at
`55`. Then press **F5** and play into the afternoon: the shadows of the
houses, the stalls and the lamp posts look as they did, right to the top
of the screen.

![The crowd test running, with the Debugger's Monitors tab open under the 3D view: Raster's Total Objects Drawn and Total Draw Calls ticked and boxed, both 358, and their graphs flat at 358; the Inspector shows the crowd test's Map with Shadow Distance 55.0](../../docs/img/08/step-28-monitors.png)

![The village at 16:31, the messenger on the road south of the market: the long afternoon shadows of the houses and the lamp posts reach the top of the screen, where the market square begins, as before](../../docs/img/08/step-28-game.png)

**If it goes wrong:**

- *There is no Shadow Distance in the Inspector.* `map.gd` is still the
  old one, or its new line lost `@export`: replace it as in step 1.
- *Total Draw Calls doesn't change.* The scene you ran still has its Map
  at `100`, or `map.gd` has no `_ready()`, so the Sun keeps its own 100.
- *Shadows fade out partway up the screen.* Shadow Distance is too short:
  `5` instead of `55`, say. Shadows fade from 0.8 of it.
- *The title's backdrop loses its far shadows.* Shadow Distance was set
  in `map.tscn` itself, so every Map has it. Set it back to `100` there
  (the arrow next to it resets it) and set `55` on the village's and the
  crowd test's Map.

**Solution:** [solutions/step-28/](solutions/step-28/)

### Step 29: Low, Medium and High

**Goal:** a **Quality** option with three presets, saved in
`settings.cfg`, which the first run picks by timing the computer's GPU;
and a corner of the AI view that names the GPU and shows what each frame
costs it.

**Nodes and settings:**

1. **The setting.** Replace `shell/settings.gd` with its code from below.
   Do this first: the other scripts use its new `applied` signal and
   `current_quality()`.
2. **The button.** Open `shell/options.tscn`. Select `Panel/Scroll/Menu`,
   add a **Button** child, rename it `Quality` and drag it just below
   `LargeText`. Set its **Text** to `Quality: High` (the script writes
   the real choice). Save, and replace `shell/options.gd` with its code.
3. **The presets.** Replace `scripts/map.gd` and `scripts/backdrop.gd`
   with their code. No scene changes: every 3D scene has a Map.
4. **The corner.** Open `scenes/village.tscn`, select `AiView` and add a
   **Label** child named `Stats`, below `Labels`. Set **Mouse > Filter**
   to Ignore and **Theme** to `assets/ui/ui_kit.tres`; leave its text
   empty. Save, and replace `scripts/ai_view.gd` with its code.

![options.tscn open in the 2D screen, with the Quality button selected and boxed in the Scene dock, between LargeText and PromptStyle, and its Text, Quality: High, boxed in the Inspector](../../docs/img/08/step-29.png)

**Code:** `shell/settings.gd`. It keeps the quality as a number, `-1`
until one is picked, and sends `applied` at the end of `apply()`:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## The player's options: volumes, fullscreen, text size, graphics quality,
## the prompts, and the keys and controller buttons bound to each action. They are saved in
## user://settings.cfg and applied when the game starts. An autoload: every
## scene reaches it as Settings.
##
## The file is written safely: to settings.cfg.tmp first, then renamed over
## settings.cfg, with the good file it replaces kept as settings.cfg.bak. A
## missing or broken file loads the .bak, and a value that is missing or of
## the wrong kind keeps its default without losing the others.

## Sent at the end of apply(), so a scene can apply the options that are its
## own business: the 3D quality, for one.
signal applied

## The file's format. Files from before the version was added have none and
## read the same way.
const VERSION := 1

const BUSES: Array[StringName] = [&"Master", &"Music", &"SFX"]
const NORMAL_TEXT := 10
const LARGE_TEXT := 20
## The graphics quality presets, in the order Options steps through them.
enum Quality { LOW, MEDIUM, HIGH }
const QUALITY_NAMES: Array[String] = ["Low", "Medium", "High"]
## No quality picked yet: the title measures the computer and picks one.
const QUALITY_UNSET := -1
## The actions the player can bind again in Options > Controls, in the order
## the list shows them, each with the name the list gives it. Each game lists
## its own actions here once it has made them in the Input Map.
const REMAPPABLE: Dictionary[StringName, String] = {
	&"move_left": "Move left",
	&"move_right": "Move right",
	&"move_up": "Move up",
	&"move_down": "Move down",
	&"run": "Run",
	&"interact": "Interact",
	&"camera_left": "Turn camera left",
	&"camera_right": "Turn camera right",
	&"pause": "Pause",
	&"show_ai": "Show the AI",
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
## A Quality, or QUALITY_UNSET until the game has picked one for this
## computer.
var quality := QUALITY_UNSET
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
	quality = clampi(_read(config, "display", "quality", quality), QUALITY_UNSET, Quality.HIGH)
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
	config.set_value("display", "quality", quality)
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


## Applies the options to the audio buses, the window and the menu theme,
## then tells the scenes, which apply the graphics quality.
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


## The quality in use: High until the game has picked one.
func current_quality() -> Quality:
	return Quality.HIGH if quality == QUALITY_UNSET else quality as Quality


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

`shell/options.gd`: Quality steps through the three and applies each at
once:

```gdscript
# SPDX-License-Identifier: MIT
class_name OptionsScreen
extends Control
## The options screen, opened over the title or the pause menu. Each change
## applies at once, and closing the screen saves them all. Controls opens the
## list of bindings. Quality, Button prompts and Menu confirm each step
## through their choices when pressed.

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
@onready var _quality: Button = $Panel/Scroll/Menu/Quality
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
	_quality.pressed.connect(_on_quality_pressed)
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


# Low, Medium, High, then Low again. The game shows the new quality at once,
# behind the menu.
func _on_quality_pressed() -> void:
	Settings.quality = (Settings.current_quality() + 1) % Settings.QUALITY_NAMES.size()
	Settings.apply()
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
	_quality.text = "Quality: %s" % Settings.QUALITY_NAMES[Settings.current_quality()]
	_prompt_style.text = "Button prompts: %s" % PROMPT_STYLES[Settings.prompt_style]
	var confirm := "Menu confirm: %s" % CONFIRMS[Settings.menu_confirm]
	if Settings.menu_confirm == Settings.Confirm.AUTO:
		confirm += " (right)" if Prompts.confirm_button() == JOY_BUTTON_B else " (bottom)"
	_menu_confirm.text = confirm
```

`scripts/map.gd`: the presets, and the first run's pick:

```gdscript
# SPDX-License-Identifier: MIT
class_name Map
extends Node3D
## The village's ground, buildings and light, used by the village and by the
## title's backdrop. show_hour() lights it for a time of day: the sun crosses
## the sky from sunrise to sunset, then the moon does, and the light and the
## sky change colour with the hour. At night the lamps and the windows light
## up, the nodes in the group night_lights, and the manor gate shuts. It
## also applies the graphics quality, whenever the options are applied.

## How high the sun and the moon climb, in degrees above the horizon.
const HIGHEST := 60.0
## The light's colour through the day, by hour. Its brightness is in the
## colour: it is dark at sunset, as the moon takes the sun's place on the
## other side of the sky, and again at sunrise, so the swap is never seen.
const LIGHT_COLORS: Dictionary[float, Color] = {
	0.0: Color(0.35, 0.42, 0.6),
	6.0: Color(0.15, 0.13, 0.18),
	7.0: Color(1.0, 0.65, 0.4),
	9.0: Color(1.0, 0.95, 0.85),
	18.0: Color(1.0, 0.92, 0.8),
	19.25: Color(1.0, 0.55, 0.3),
	20.0: Color(0.15, 0.13, 0.18),
	21.0: Color(0.35, 0.42, 0.6),
}
## The sky's colour overhead through the day, by hour.
const SKY_COLORS: Dictionary[float, Color] = {
	0.0: Color(0.04, 0.06, 0.14),
	6.0: Color(0.1, 0.1, 0.2),
	7.0: Color(0.45, 0.5, 0.68),
	9.0: Color(0.385, 0.454, 0.55),
	18.0: Color(0.385, 0.454, 0.55),
	19.25: Color(0.33, 0.33, 0.52),
	20.0: Color(0.12, 0.12, 0.25),
	21.0: Color(0.04, 0.06, 0.14),
}
## The quality presets, by Settings.Quality: Low, Medium and High. Measured on
## an integrated GPU at night, the window lights cost the most, then the
## render size; MSAA and the sun's shadow map a millisecond or less each.
const MSAA: Array[Viewport.MSAA] = [Viewport.MSAA_DISABLED, Viewport.MSAA_DISABLED, Viewport.MSAA_2X]
const RENDER_SCALES: Array[float] = [0.75, 1.0, 1.0]
const SHADOW_SIZES: Array[int] = [1024, 2048, 4096]
const WINDOW_LIGHTS: Array[bool] = [false, false, true]
## The first run picks High if the GPU draws the title in less than this
## many milliseconds a frame, at High...
const HIGH_BELOW := 1.5
## ...Medium if in less than this, and Low if it takes longer.
const MEDIUM_BELOW := 5.0

## How far from the camera the sun and the moon cast shadows, in metres.
## Godot's default, 100, draws every building in the village into the
## shadow map, though the farthest ground the game's camera shows is about
## 43 m ahead of it: the village sets 55. The title's backdrop looks right
## across the village and keeps 100.
@export var shadow_distance := 100.0

var _light_colors := _gradient(LIGHT_COLORS)
var _sky_colors := _gradient(SKY_COLORS)
# The hour the light was last set for.
var _shown := -1.0

@onready var _sun: DirectionalLight3D = $Sun
@onready var _gate: Gate = $ManorGate
@onready var _sky := ($Environment as WorldEnvironment).environment.sky.sky_material \
		as ProceduralSkyMaterial


func _ready() -> void:
	_sun.directional_shadow_max_distance = shadow_distance
	Settings.applied.connect(apply_quality)
	apply_quality()


## Applies the quality preset: the 3D picture's MSAA and size, the size of the
## sun's shadow map, and whether the windows cast light. A window still glows
## without its light, and a guard still sees the messenger in front of it: that
## is the Lit area, not the light.
func apply_quality() -> void:
	var quality := Settings.current_quality()
	var viewport := get_viewport()
	viewport.msaa_3d = MSAA[quality]
	viewport.scaling_3d_scale = RENDER_SCALES[quality]
	RenderingServer.directional_shadow_atlas_set_size(SHADOW_SIZES[quality], true)
	for light: AreaLight3D in find_children("*", "AreaLight3D", true, false):
		light.visible = WINDOW_LIGHTS[quality]


## The quality for a computer whose GPU takes this many milliseconds to draw
## a frame of the title at High.
static func quality_for(gpu_time: float) -> int:
	if gpu_time < HIGH_BELOW:
		return Settings.Quality.HIGH
	if gpu_time < MEDIUM_BELOW:
		return Settings.Quality.MEDIUM
	return Settings.Quality.LOW


## Lights the village for a time of day, in hours: 19.5 is dusk. Godot works
## out the sky's light again whenever it changes, so the light changes once a
## game minute rather than every frame.
func show_hour(hour: float) -> void:
	if absf(hour - _shown) < 1.0 / 60.0:
		return
	# The first time, the map is laid out at once: the gate swings later.
	var first := _shown < 0.0
	_shown = hour
	var at := fposmod(hour, 24.0)
	var light := _light_colors.sample(at / 24.0)
	var sky := _sky_colors.sample(at / 24.0)
	_sun.light_color = light
	_sun.rotation_degrees = _light_angle(at)
	_sky.sky_top_color = sky
	# The horizon glows with the light's colour: orange at dawn and dusk.
	_sky.sky_horizon_color = sky.lerp(light, 0.5)
	# At night the lamps and the windows light up.
	get_tree().call_group(&"night_lights", &"set_visible", not Game.is_day(hour))
	# The manor gate is open by day and shut at night.
	_gate.set_open(Game.is_day(hour), first)


# Which way the light shines at an hour: by day from the sun, by night from
# the moon, each rising in the east and setting in the west.
func _light_angle(hour: float) -> Vector3:
	# 0 as the sun or the moon rises, 1 as it sets.
	var across: float
	if Game.is_day(hour):
		across = inverse_lerp(Game.SUNRISE, Game.SUNSET, hour)
	else:
		var night_hour := hour if hour >= Game.SUNSET else hour + 24.0
		across = inverse_lerp(Game.SUNSET, Game.SUNRISE + 24.0, night_hour)
	# A light shines along its -Z: tipped down by how high it stands, and
	# turned from shining west, risen in the east, through north to east.
	return Vector3(-HIGHEST * sin(PI * across), lerpf(90.0, -90.0, across), 0.0)


# A Gradient over a day, from colours by hour: hour 0 at offset 0, 24 at 1.
static func _gradient(colors: Dictionary[float, Color]) -> Gradient:
	var gradient := Gradient.new()
	var offsets := PackedFloat32Array()
	for hour in colors:
		offsets.append(hour / 24.0)
	gradient.offsets = offsets
	gradient.colors = PackedColorArray(colors.values())
	return gradient
```

`scripts/backdrop.gd`: the first run's measuring:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The village behind the title screen, at dusk, seen from a camera that
## circles it slowly. The first time the game runs, it also measures how long
## the GPU takes to draw it, and picks the graphics quality from that.

## The time of day the title shows: half past seven in the evening.
const DUSK := 19.5
## The frames the first run lets go by, while the title settles, before it
## measures...
const SETTLE_FRAMES := 30
## ...and the frames it measures.
const MEASURE_FRAMES := 60

## How fast the camera circles the village, in degrees per second.
@export var turn_speed := 4.0

# Whether the first run's measuring is under way, how many frames it has
# seen, and the GPU time they took, in milliseconds.
var _measuring := false
var _frames := 0
var _gpu_time := 0.0

@onready var _map: Map = $Map
@onready var _pivot: Node3D = $Pivot


func _ready() -> void:
	_map.show_hour(DUSK)
	if Settings.quality == Settings.QUALITY_UNSET:
		_measuring = true
		_measure_gpu(true)


func _exit_tree() -> void:
	# Left before the measuring was done (New Game at once): the next run
	# measures again.
	if _measuring:
		_measure_gpu(false)


func _process(delta: float) -> void:
	_pivot.rotation_degrees.y += turn_speed * delta
	if _measuring:
		_measure()


# Adds up the GPU's time for the frames after the settling ones, then picks
# the quality, applies it and saves it.
func _measure() -> void:
	_frames += 1
	if _frames <= SETTLE_FRAMES:
		return
	_gpu_time += RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid())
	if _frames < SETTLE_FRAMES + MEASURE_FRAMES:
		return
	_measuring = false
	_measure_gpu(false)
	Settings.quality = Map.quality_for(_gpu_time / MEASURE_FRAMES)
	Settings.apply()
	Settings.save_settings()


# Turns the measuring of the screen's draw times on or off: it costs a
# little, so it is only on while needed.
func _measure_gpu(on: bool) -> void:
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), on)
```

`scripts/ai_view.gd`: the corner:

```gdscript
# SPDX-License-Identifier: MIT
class_name AiView
extends CanvasLayer
## The AI view's labels: over every guard and villager out of doors, what
## they are thinking, from their own thinking(); and in the bottom-left
## corner, the GPU, the graphics quality, the frames a second and the GPU's
## time for each frame. The layer is drawn at half the HUD's scale, so each
## pixel of the course font covers two of the screen's in a 1280 × 720
## window: small enough for a crowd, and sharp.
## (A Label3D would follow them by itself, but in 4.7.2 it leaves out the
## font's letters one pixel wide: i, l and the full stop.)

## How high over someone's feet their label sits, in metres: above the
## emotes.
const HEIGHT := 2.65
## How often the corner's numbers change, in seconds: often enough to follow
## and slowly enough to read.
const STATS_TIME := 0.5
## How far the corner's text sits from the screen's edges, in this layer's
## pixels.
const MARGIN := 6.0

# Each person's label, made the first time it is needed.
var _labels: Dictionary[Node3D, Label] = {}
# The frames since the corner last changed, how long they took, and the GPU's
# time for them, in milliseconds.
var _frames := 0
var _since_stats := 0.0
var _gpu_time := 0.0

@onready var _holder: Control = $Labels
@onready var _stats: Label = $Stats


func _ready() -> void:
	Events.ai_shown.connect(_on_ai_shown)


func _exit_tree() -> void:
	if visible:
		_measure_gpu(false)


func _on_ai_shown(shown: bool) -> void:
	visible = shown
	# Godot measures the GPU's time only when asked to: it costs a little.
	_measure_gpu(shown)
	_frames = 0
	_since_stats = 0.0
	_gpu_time = 0.0


# While the view is on, each label follows its person across the screen.
func _process(delta: float) -> void:
	if not visible:
		return
	var camera := get_viewport().get_camera_3d()
	for guard: Guard in get_tree().get_nodes_in_group(&"guards"):
		_place(guard, guard.thinking(), camera)
	for villager: Villager in get_tree().get_nodes_in_group(&"villagers"):
		_place(villager, villager.thinking(), camera)
	_count_frame(delta)


# Puts a person's label over their head, centred, or hides it while they
# are indoors or behind the camera.
func _place(person: Node3D, thought: String, camera: Camera3D) -> void:
	var label: Label = _labels.get(person)
	if label == null:
		label = Label.new()
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_holder.add_child(label)
		_labels[person] = label
	var head := person.global_position + Vector3.UP * HEIGHT
	label.visible = person.is_visible_in_tree() and not camera.is_position_behind(head)
	if not label.visible:
		return
	label.text = thought
	label.reset_size()
	# The camera gives a point on the HUD's 320 × 180 screen. This layer is
	# drawn at half that scale, so its points are twice as far apart.
	var at := camera.unproject_position(head) / scale
	label.position = (at - Vector2(label.size.x / 2.0, label.size.y)).round()


# Adds up the frame's GPU time; twice a second, shows the averages in the
# corner. get_video_adapter_name() tells which GPU draws the game: on a
# laptop with two, the fast one or the one built into the processor.
func _count_frame(delta: float) -> void:
	_frames += 1
	_since_stats += delta
	_gpu_time += RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid())
	if _since_stats < STATS_TIME:
		return
	_stats.text = "%s\n%s, %d fps, GPU %.1f ms" % [
		RenderingServer.get_video_adapter_name(),
		Settings.QUALITY_NAMES[Settings.current_quality()],
		roundi(_frames / _since_stats),
		_gpu_time / _frames,
	]
	_stats.reset_size()
	var screen := get_viewport().get_visible_rect().size / scale
	_stats.position = Vector2(MARGIN, screen.y - MARGIN - _stats.size.y)
	_frames = 0
	_since_stats = 0.0
	_gpu_time = 0.0


func _measure_gpu(on: bool) -> void:
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), on)
```

**Why it works:** the presets come from measuring, as everything in this
part does. On a laptop's integrated GPU (Intel UHD Graphics), the time
the GPU took for a frame at the market, in milliseconds, with 16.7 the
most a frame can take at 60 a second; 1080p is the picture drawn at
1920 × 1080, as in full screen on such a display:

| Preset | Night, 720p | Night, 1080p | Noon, 1080p |
| --- | --- | --- | --- |
| High: MSAA 2×, shadow map 4096, window lights | 10.7 | 22.9 | 9.9 |
| Medium: no MSAA, shadow map 2048, no window lights | 4.5 | 8.7 | 7.3 |
| Low: as Medium, shadow map 1024, drawn at 75 % | 2.9 | 5.4 | 4.7 |

The windows' AreaLight3Ds cost the most: each one is worked out for
every pixel it reaches. Medium leaves them off; the windows still glow,
and the `Lit` areas the guards go by are still there, so the game plays
the same at every quality. On the laptop's discrete GPU, High takes 2.8
ms at most. `Settings` only keeps the number and sends `applied`; the
`Map`, which every 3D scene has, does the rest: the screen's **MSAA 3D**
and **Scaling 3D Scale**, the sun's shadow map with
`RenderingServer.directional_shadow_atlas_set_size()`, and the window
lights.

The first run has to guess. `RenderingServer.get_video_adapter_type()`
would say integrated or discrete, but in Compatibility it says 0, Other,
on both of the laptop's GPUs. So the title times itself instead:
`viewport_set_measure_render_time()` turns on Godot's timing of the
GPU, and `viewport_get_measured_render_time_gpu()` gives the GPU's own
time for each frame, even when the frame then waits for the screen. At
High the title took 0.45 ms on the discrete GPU and about 3.4 ms on the
integrated one: High and Medium. Measured in `_process()`, not with
`await`, the backdrop can be left halfway (**New Game** at once) without
a waiting function to resume on a node that is gone; it just measures
again next time.

**Checkpoint:** press **F5** and wait two seconds at the title: the
first run since this step measures, and saves its pick. In Godot, choose
**Project > Open User Data Folder** and open `settings.cfg`: under
`[display]`, `quality=2` on a fast GPU, or `1` on an integrated one. In
the game, open **Options**: **Quality** says High (or Medium). Press it a
few times: it goes round Low, Medium and High. Close the game. To see
the presets at night, set `START_HOUR` in `game.gd` to `22.0` for a
moment, press **F5**, choose **New Game** and press **F3**. In the
bottom-left corner, the AI view names the GPU and shows the quality, the
frames a second and the GPU's time a frame. Walk north up the road toward
the market and stop between the houses. Open the pause menu's
**Options** and step through **Quality**: on High the windows throw warm
light on the road and the grass; on Medium and Low only the lamps light
it, Low looks a little softer, and the GPU's time drops. Set
`START_HOUR` back to `8.0`.

![The title's Options screen over the village at dusk: the hand points at the Quality: High button, boxed in yellow, below Fullscreen and Large text](../../docs/img/08/step-29-game-options.png)

![The village at 22:03 on High, on the road south of the market, with the AI view on: warm light from the windows lies across the road and the grass between the houses; the bottom-left corner reads NVIDIA GeForce RTX 3070 Laptop GPU, High, 165 fps, GPU 1.2 ms](../../docs/img/08/step-29-game.png)

![The same spot on Low: the windows still glow, but the road and the grass between the houses are dark except under the lamps, and the picture is a little softer; the corner reads Low, 165 fps, GPU 0.5 ms](../../docs/img/08/step-29-game-low.png)

**If it goes wrong:**

- *"Cannot infer the type of "quality" variable because the value
  doesn't have a set type" in map.gd.* `settings.gd` is still the old
  one, without `current_quality()`: replace it first, as in step 1.
- *Quality changes nothing until the game restarts.* `map.gd` doesn't
  connect `Settings.applied` in `_ready()`, or `options.gd` doesn't call
  `Settings.apply()` when Quality is pressed.
- *The title never picks: `settings.cfg` has no `quality`.* The backdrop
  only measures when `quality` is `-1`: an older `settings.gd` without
  the line in `load_settings()` that reads it. Or the game was left
  within a second and a half, before the measuring ended: wait at the
  title.
- *The corner stays empty.* `Stats` is missing under `AiView`, or named
  differently, so `$Stats` finds nothing: the Debugger says "Node not
  found". Give it half a second, too: it changes twice a second.

**Solution:** [solutions/step-29/](solutions/step-29/)

## Wrap-up

### Step 30: How the art and sounds were made, and export

**Goal:** see how the lesson's art and sounds are rebuilt from their
sources, build the game as a Windows program, `NPC AI.exe`, and run it
on each of a laptop's two GPUs.

**Nodes and settings:** the first half is optional and changes nothing in
your project. It runs in the course folder, the one that holds the
course's `tools/` folder and this lesson's `source/` folder. The public
copy of the course has neither, because the art and sounds aren't
released for reuse. If your copy has no `source/` folder, read the table
and go on to item 1.

The sources, in `source/` beside this README:

| File | What it is | What it makes |
| --- | --- | --- |
| `art/textures.lua` | A Lua script that Aseprite runs | The village's textures, 32 pixels a metre, tileable: grass, road, cobbles, field, plaster, timber, stone wall, thatch, roof tiles, planks, hay, bark, leaves, hedge, water, awning, crate and iron, and the windows, lit and unlit |
| `art/folk.lua` | The same | The paper doll that dresses the messenger, the guards and the eight villagers, on three pages: bodies in three skins, tunics, tabards, aprons, smocks and dresses, the satchel, hair, helmets, hats and kerchiefs, the spear and the lantern, one sheet per layer |
| `art/effects.lua` | The same | The emotes over heads (?, !, a note, z and three dots) and the shadows under people |
| `art/hud.lua`, `art/title_logo.lua` | The same | The HUD's clock, sun, moon, letter, delivered letter and manacles; the title |
| `art/course_ui.lua` | The same | Copies the course's font, menu kit, button prompts, brand glyphs, focus hand and keyboard keys into `assets/ui/` |
| `audio/*.bfxr` | Bfxr sound settings, as bfxr.net saves them | The seventeen sound effects, from `sfx_alert` to `ui_move` |
| `audio/music_village.ceol` | A Boscaceoil Blue song | The village music |

To run the builds you need Git Bash, Aseprite (1.2.15 or later), the
Godot 4.7.2 console build (`Godot_v4.7.2-stable_win64_console.exe`),
Node.js with the Bfxr2 library, and Boscaceoil Blue 3.1.2. Copy
`tools/local.env.example` to `tools/local.env` and put the path to each
one in it; the course's own `README.md` lists them. Then, in Git Bash in
the course folder:

- `bash tools/build_art.sh projects/08-npc-ai` prints one line per
  script, then `art ok (114 sheets)`, `make_resources: wrote 52
  resource(s)` and `starter built (217 files)`, and ends with `manifest
  updated (301 files)`.
- `bash tools/build_audio.sh projects/08-npc-ai` prints a `rendered` line
  for each of the seventeen sounds, then `exported` for
  `music_village.wav` with `16 bars, 1612800 frames, 0 clipped`.
- `git status projects/08-npc-ai` then lists no file in `assets/`: both
  builds wrote them all again, and nothing changed.

Now the export, in your own project:

1. **Export templates.** If you installed them for an earlier game, Godot
   still has them. If not, choose **Editor > Manage Export Templates**,
   click **Go Online** if it says it's offline, tick **Windows x86_64**
   under **Available Templates > Desktop > Windows** and click **Install
   Selected Templates**.

   ![The Export Template Manager: version 4.7.2.stable on the left; under Installed Templates, Windows x86_64 is boxed](../../docs/img/08/step-30-templates.png)
2. **A folder for the build.** In the FileSystem dock, make a folder
   named `build`.
3. **The Windows preset.** Choose **Project > Export**, click **Add...**
   and pick **Windows Desktop**. Then set:

   | Where | Setting | Value |
   | --- | --- | --- |
   | Above the tabs | **Export Path** | `build/NPC AI.exe` |
   | **Options** tab | **Binary Format > Embed PCK** | On |
   | **Resources** tab | **Filters to exclude files/folders from project** | `tests/*` |

   ![The Export dialog's Resources tab for the Windows Desktop preset: the box under "Filters to exclude files/folders from project", boxed, reads tests/*](../../docs/img/08/step-30-resources.png)
4. **Export.** Click **Export Project...**, untick **Export With Debug**
   and click **Save**.
5. **The other GPU.** On a laptop with a fast GPU and one built into the
   processor, Windows can choose which one runs a program. Open Windows'
   **Settings > System > Display > Graphics settings** (on Windows 11,
   **Settings > System > Display > Graphics**). Under **Choose an app to
   set preference**, leave **Desktop app**, click **Browse**, pick
   `build/NPC AI.exe` in your project and click **Add**. You set its
   preference in the checkpoint.

**Code:** none.

**Why it works:** an export template is Godot's engine built without the
editor; exporting packs the game's resources beside it, and **Embed PCK**
puts them inside the `.exe`. Options and saves live in
`%APPDATA%\Godot\app_userdata\NPC AI`, with `settings.cfg`, its `.bak` and
the `saves` folder; the quality the first run picked is in
`settings.cfg`. On a laptop with two GPUs, Godot asks the NVIDIA and AMD
drivers for the fast one, and Compatibility ignores Godot's own
`--gpu-index` option, so Windows' per-program setting is the way to run
the game on the other GPU: **Power saving** picks the one built into the
processor, **High performance** the fast one. The AI view's corner shows
`get_video_adapter_name()`, so you can see which one the setting gave
you.

**Screenshot:** ![The Export dialog with the Windows Desktop preset: Export Path, boxed, reads build/NPC AI.exe; on the Options tab, Binary Format > Embed PCK, boxed, is On](../../docs/img/08/step-30.png)

**Checkpoint:** in Windows Explorer, open your project's `build` folder.
`NPC AI.exe` is there, a little over 100 MB. Double-click it: the title
opens with its music; wait two seconds while it picks the quality.
Choose **New Game** and press **F3** (or Back on a controller): the
corner names the GPU the game runs on, and on a fast GPU says High. Quit.
In Windows' graphics settings, click `NPC AI.exe`, then **Options**,
choose **Power saving** and click **Save**. The game has already picked
its quality, so let it pick again: open `settings.cfg` from the folder
above in Notepad and change the `quality=` line under `[display]` to
`quality=-1`. Run the game again, wait at the title, start and press
**F3**: the corner now names the integrated GPU (Intel UHD Graphics, on
the laptop this course was tested on) and says Medium, and its GPU time
a frame is a few times the fast GPU's. Put the mouse aside and play a
while with a controller: deliver a letter, hide from a guard. Then, in
the graphics settings, click `NPC AI.exe` and **Remove**. A computer with
one GPU shows the same one both times.

![The exported game on the laptop's discrete GPU, at 22:08 on the road south of the market with the AI view on; the corner reads NVIDIA GeForce RTX 3070 Laptop GPU, High, 156 fps, GPU 1.6 ms](../../docs/img/08/step-30-discrete.png)

![The same build and spot on the integrated GPU, set to Power saving in Windows; Medium turns the window lights off, so the grass beside the houses is darker, and the corner reads Intel(R) UHD Graphics, Medium, 165 fps, GPU 4.4 ms](../../docs/img/08/step-30-integrated.png)

**If it goes wrong:**

- *The Export dialog says the export templates for this platform are
  missing.* Do item 1 again.
- *The corner names the same GPU both times.* The setting is saved per
  program path: it must name the `.exe` you run. Export again to the
  same path, or **Browse** to the new one. A laptop set to use only its
  fast GPU (in the NVIDIA or AMD control panel) ignores Windows' choice.
- *The integrated GPU still says High.* `settings.cfg` still had the
  quality from the first run: set `quality=-1` as above, with the game
  closed, so it doesn't save over your change.

**Solution:** [solutions/step-30/](solutions/step-30/)

### Step 31: Run the tests

**Goal:** copy the lesson's tests into your project and run them all on one
screen: every test should read PASS.

**Nodes and settings:**

1. In Windows Explorer, open this lesson's `starter` folder and copy its
   `tests` folder into your project folder, next to `project.godot`.
2. Switch back to Godot. The FileSystem dock now shows `tests` with seven
   files: `run_tests.gd`, `run_tests.tscn`, `run_tests_screen.gd`, and the
   tests themselves, `test_part1.gd`, `test_part2.gd` (Parts 2 and 3),
   `test_part4.gd` and `test_wrapup.gd`.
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
`test_s17_s23_bakers_door`, checks something a later step replaces: from
step 24 the baker's letter goes to the baker, wherever their schedule has
them, not to their door. Many tests check what the AI decides rather than
what you see: that a guard's machine refuses a state its list doesn't
allow, that a search gives up after ten seconds, that a dozen villagers
take their turns a few at a time, or that no script reaches into another scene
by path. The screen runs the tests in a second Godot with `--fixed-fps
60`: the game's clock then moves a sixtieth of a second each frame however
fast the frames come, so a guard walks the same path and a chase ends the
same way on a fast machine and a slow one. Every test saves into
`user://test_saves`, its options too, never over your own saves or
options.

**Screenshot:** ![The test screen open in the editor: run_tests.tscn is boxed in the FileSystem dock, in the tests folder](../../docs/img/08/step-31.png)

**Checkpoint:** with `run_tests.tscn` open, press **F6** (Run Current
Scene).

- PASS lines appear one after another for about half a minute.
- At the end the top line reads **161 passed, 0 failed, 0 pending**, and
  every line is a green PASS.
- Press **Up** and **Down**, or the D-pad or the stick, to scroll. Press
  **Escape**, or **B**, to close the window.

![The test screen after the run: "161 passed, 0 failed, 0 pending" at the top, then green PASS lines ending with test_s30_no_paths_out_of_a_scene, a scroll bar on the right, and the keys along the bottom](../../docs/img/08/step-31-game.png)

**If it goes wrong:** *a red line reads `FAIL test_s14_...` or another
step's number.* The number after `test_s` is the step to look at again, and
the message says what the test expected.

**Solution:** [solutions/step-31/](solutions/step-31/)

## What you built

- **Part 1:** a game that starts, pauses and saves: a 3D village of
  boxes and textures, a paper-doll messenger standing in it under a
  camera that turns a quarter at a time, and save data of the game's own
  in the shell's slots.
- **Part 2:** one guard: a navigation mesh baked from the village, an
  agent that finds its way, a patrol, a cone of sight cut short by walls,
  a meter of suspicion, a state machine of six states (Patrol,
  Suspicious, Chase, Search, Return, Caught), noise on the bus and places
  to hide, a clock with a deadline, a catch, a letter and a win.
- **Part 3:** a living village: day and night, lamps and lit windows,
  eight villagers on schedules, avoidance and a cart baked into the mesh,
  a behavior tree for each villager's brain, villagers who report you to
  the guards, three letters, a gate that shuts at night, and the AI view
  that shows what everyone thinks.
- **Part 4:** a steady 60 fps: monitors of the game's own and a crowd of
  forty, brains that take turns, a shadow budget the size of the screen,
  and Quality presets the first run picks by timing the GPU.
- **Wrap-up:** how the art and sounds are made, a Windows `.exe` run on
  each of a laptop's GPUs, and tests that check every step.

State machine or tree, once more, with Parts 3 and 4 in it:

| | Guard: state machine | Villager: behavior tree |
| --- | --- | --- |
| Holds | one current state, and what it does there | a list of wants, most urgent first |
| Changes | the state decides, and `goes_to` says where it may go | every tick, the first want that applies wins |
| A new behaviour | a new state, and a way into it from each state that may lead there (step 14's Search and Return) | a new branch where it belongs in the list (step 23's Report, second) |
| Interrupting | each state checks for it, so the rule lives in many places | the branch in front wins, so the rule lives in one place (Flee) |
| Fits | a few clear modes with strict rules, where the order matters: suspicious before a chase, a search before giving up | many small jobs taking turns, where the clock or the moment picks the job |
| Thinks | every physics frame, as fast as a chase needs | ten times a second, a few villagers a frame (step 27) |

## Exercises

1. **A shout.** Make a guard shout when a chase starts: in
   `guard_states/chase.gd`, have `enter()` send `Events.noise_made` with
   the guard's position and a radius of 15 m. Which guards come running?
   Does the shouting guard hear themselves, and does it matter? Look at
   what `_hear()` changes, and at what Chase does with `last_seen`.
2. **Search harder at night.** Make a guard search 9 m round the place
   they lost you at night and 6 m by day, with `Game.is_day(Game.hour())`
   as the guard's sight does. Should Search read the clock once, in
   `enter()`, or every frame?
3. **A fourth letter.** Add an invitation for the innkeeper to
   `Game.RECIPIENTS`. What does the HUD need, where does the save keep
   the letters, and does an old save, made with three, still load?
4. **Think less often.** Set `Villager.THINK_TIME` to 0.5, open
   `crowd_test.tscn`, press **F6** and watch the Monitors tab: what
   happens to Brains per Second and Thinking Peak? Then play: how late do
   villagers now step out of a chase's way?
5. **An Ultra preset.** Add a fourth preset with MSAA 4x and a 4096
   shadow atlas. What must change in `settings.gd`, in the four arrays in
   `map.gd` and in `quality_for()`? Measure it with the AI view's corner,
   at the market at night, on your own GPU.
6. **A guard as a tree.** On paper, draw the guard's six states as a
   behavior tree: which wants come first, what does each branch check,
   and which of the machine's rules (`goes_to`) have no place in the
   tree? Where does Caught go?
