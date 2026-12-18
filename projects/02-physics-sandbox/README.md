# 02 Physics Sandbox

**Tested with:** Godot 4.7.2 stable, Compatibility renderer, Jolt Physics,
Windows 10.

You build a catapult puzzle in a workshop yard. A catapult on a cart rolls
along a rail, tilts its arm and throws balls at towers of crates. Knock every
target off its tower before the shots run out. Each of the five levels is
built around one physics idea. It plays the same on a keyboard and on a
controller, and its menus also take the mouse.

**You will learn:** 3D scenes, cameras and lights, the three physics body
types (StaticBody3D, RigidBody3D, CharacterBody3D), impulses and forces, mass,
gravity scale, damping and sleeping, friction and bounce, collision layers,
contact signals, joints, and the physics engine setting. Part 3 makes the
game ready for a TV: fullscreen, V-Sync, frame limits, 3D resolution scale and
a safe area.

**Before you start:** the getting-started page, and game 01, Input Lab. This
lesson starts from the menus you built there.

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
- **3D in Godot:** positions are in metres. Y points up, and the camera
  looks along −Z, so "forward" means toward negative Z. Rotations in the
  Inspector are in degrees.

## Part 1: a game that starts, pauses and saves

### Step 1: Create your project

**Goal:** make a new Godot project with this course's display settings, the
Jolt physics engine, and a first 3D scene that prints a message when the
game starts.

**Nodes and settings:**

1. Open Godot 4.7.2. In the Project Manager, click **Create** and fill in:
   - **Project Name:** `Physics Sandbox`. Godot names the project's folder
     after it: `physics-sandbox`.
   - **Project Path:** where that folder goes. Click **Browse**, pick a
     folder of your own, such as **Documents**, and leave **Create Folder**
     on.
   - **Renderer:** Compatibility

   Leave **Edit Now** ticked and click **Create**.

   ![The Create New Project dialog: Project Name reads Physics Sandbox; Project Path ends in physics-sandbox, with Create Folder on and a green tick; Compatibility is chosen under Renderer. All three are boxed](../../docs/img/02/step-01-create.png)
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

   These are game 01's display settings, plus the physics engine. Godot
   says at the bottom of the window that the engine change needs a restart:
   click **Save & Restart**. The editor closes and opens the project again.
3. In the **FileSystem** dock, right-click `res://`, choose **Create New >
   Folder...** and make a folder named `scenes`. Make a second folder named
   `scripts`.
4. Choose **Scene > New Scene**. In the Scene dock, click **3D Scene**.
   Double-click the new `Node3D` and rename it `Play`.
5. Press **Ctrl+S** and save the scene as `res://scenes/play.tscn`.
6. Right-click `Play` and choose **Attach Script**. Set **Template** to
   **Object: Empty** and **Path** to `res://scripts/play.gd`, then click
   **Create**.

**Code:** replace everything in `scripts/play.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The game scene. For now it only says that the game started.


func _ready() -> void:
	print("Physics Sandbox ready")
```

**Why it works:** the 2D parts of the game, its menus and its HUD, draw at
320×180 and are scaled up into the 1280×720 window in whole steps, so their
pixels stay square and sharp. 3D is drawn at the window's full size, so the
320×180 setting doesn't blur the 3D view. **Physics Engine** picks the code
that moves every body: Jolt is the one this lesson uses, and the
default would leave the choice to Godot, so name it.

**Screenshot:** ![Project Settings on the General tab with Advanced Settings on and Physics > 3D selected; Physics Engine, set to Jolt Physics, is boxed](../../docs/img/02/step-01.png)

The six Display settings and the texture filter are in the same places as in
game 01; this picture shows the new one. A circular arrow next to a setting
means it has been changed; click the arrow to put the default back.

**Checkpoint:** press **F5**. The first time, Godot asks which scene to run:
click **Select Current**. A 1280×720 window opens, empty and grey, because
the scene has nothing to show yet. The **Output** panel at the bottom of the
editor shows `Physics Sandbox ready`. Close the window.

**If it goes wrong:** *Physics Engine still reads DEFAULT after the
restart.* You closed Project Settings before clicking **Save & Restart**, so
the editor never restarted. Set it again and click **Save & Restart**.

**Solution:** [solutions/step-01/](solutions/step-01/)

### Step 2: Copy the starter files

**Goal:** bring in the lesson's textures, materials, sounds and font, and the
course shell, then show the shell's title screen with this game's logo and
music.

**Nodes and settings:**

1. In Windows Explorer, open this lesson's `starter` folder. Copy its
   `assets` and `shell` folders into your project folder, next to
   `project.godot`. Don't copy `starter` itself: it holds a `.gdignore`
   file, which makes Godot skip the folder it is in.
2. Switch back to Godot. It imports the new files, which takes a few
   seconds. The FileSystem dock now shows `assets` and `shell`.
3. Click `assets/audio/music_workshop.wav`. In the **Import** dock (the tab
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
   Drag `assets/audio/music_workshop.wav` from the FileSystem dock onto
   **Stream** in the Inspector. Press **Ctrl+S**.

**Code:** none in this step. Read `shell/saves.gd` once: it is game 01's save
code with the game taken out, and step 7 builds on it.

**Why it works:** an autoload is a script or scene that Godot starts before
any other scene and keeps running between scenes, so every scene can reach
it by its name, such as `Settings` or `Saves`. The shell's menus use the
four of them, so they work as soon as the autoloads are registered. The
`.tres` files in `assets/art` are ready-made materials, one per texture:
step 4 shows you how to make one yourself.

**Screenshot:** ![Project Settings on the Globals tab, Autoload section: Settings, Prompts, Toast and Saves are listed in that order with their paths under res://shell and Enable ticked; the list is boxed](../../docs/img/02/step-02.png)

**Checkpoint:**

1. Click `assets/art/tex_crate.tres` in the FileSystem dock. The preview at
   the top of the Inspector shows a ball covered in crate planks with sharp,
   square pixels.
2. Open `shell/title.tscn` and press **F6** (Run Current Scene). The title
   screen shows the Physics Sandbox logo and the workshop music plays. Press
   **Down** and **Up**: the focus moves between the buttons.
3. Choose **Options**, then **Controls**. The list is empty: you make this
   game's actions in the next step. Press **Escape** twice, then choose
   **Quit**.

**If it goes wrong:**

- *Running the title screen stops on an error such as `Identifier "Saves"
  not declared`.* An autoload is missing or misnamed. Check the four names
  in **Globals > Autoload** against the table: they must match exactly.
- *The music plays once and stops.* Loop Mode isn't set: do item 3 again and
  click **Reimport**.

**Solution:** [solutions/step-02/](solutions/step-02/)

### Step 3: Actions in the Input Map

**Goal:** make the eight actions this game uses, each with a keyboard and a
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
   | `aim_up` | W, Up | Left stick up (Joypad Axis 1, −), D-pad Up |
   | `aim_down` | S, Down | Left stick down (Joypad Axis 1, +), D-pad Down |
   | `fire` | Space | A, the bottom face button (Joypad Button 0) |
   | `next_ammo` | E | Y, the top face button (Joypad Button 3) |
   | `camera` | C | X, the left face button (Joypad Button 2) |
   | `pause` | Escape | Start (Joypad Button 6) |

2. Set **Deadzone** to `0.25` on `move_left`, `move_right`, `aim_up` and
   `aim_down`. Leave the other four at `0.2`. Close Project Settings.
3. Open `shell/settings.gd`. Near the top, `REMAPPABLE` is an empty list:
   `{}`. Replace that line with the eight actions below, each with the name
   the Controls screen shows for it. The rest of the file stays as it is.

**Code:** in `shell/settings.gd`, `REMAPPABLE` now reads as below. The whole
file is in the box after it, for comparing with yours.

```text
const REMAPPABLE: Dictionary[StringName, String] = {
	&"move_left": "Cart left",
	&"move_right": "Cart right",
	&"aim_up": "Aim up",
	&"aim_down": "Aim down",
	&"fire": "Fire",
	&"next_ammo": "Next ball",
	&"camera": "Camera",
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
	&"move_left": "Cart left",
	&"move_right": "Cart right",
	&"aim_up": "Aim up",
	&"aim_down": "Aim down",
	&"fire": "Fire",
	&"next_ammo": "Next ball",
	&"camera": "Camera",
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
the cart's actions first and Pause last. Rebinding only touches keys and
controller buttons; the stick bindings stay, so the stick always works.

**Screenshot:** ![Project Settings on the Input Map tab: the eight actions move_left to pause, each with its keys and controller inputs listed under it; the move and aim actions show Deadzone 0.25, and the list is boxed](../../docs/img/02/step-03.png)

**Checkpoint:** open `shell/title.tscn` and press **F6**. Choose **Options >
Controls**. The list shows Cart left, Cart right, Aim up, Aim down, Fire,
Next ball, Camera and Pause, each with its keys and controller button. Choose
Fire's key, press **F**: it now reads `F`. Choose **Reset to defaults**: it
reads `Space` again. Close the window.

**If it goes wrong:** *a row in Controls shows `-` for both its key and its
button, and the Output panel says the InputMap action doesn't exist.* That
action is in `REMAPPABLE` but spelled differently in the Input Map. Compare
the two spellings letter by letter.

**Solution:** [solutions/step-03/](solutions/step-03/)

### Step 4: The workshop yard

**Goal:** build the yard in 3D: sky, sun, grass, walls and hedges, and drop a
crate onto it that lands, settles and falls asleep.

**Nodes and settings:**

1. **The yard scene.** Choose **Scene > New Scene**, click **3D Scene**,
   rename the root `Yard` and save it as `res://scenes/yard.tscn`.
2. **Sky.** Add a child **WorldEnvironment** named `Environment`. In the
   Inspector, click **Environment** and choose **New Environment**, then
   click the new Environment to open it and set:
   - **Background > Mode:** Sky
   - **Sky:** New Sky; open it and set **Sky Material** to **New
     ProceduralSkyMaterial**. Open that and set **Ground > Bottom Color** to
     `4d6b40` and **Ground > Horizon Color** to `8ca680`, so the ground
     beyond the yard looks like distant grass.
   - **Ambient Light > Source:** Sky, **Energy:** `0.5`
3. **Sun.** Add a child **DirectionalLight3D** named `Sun`. Set **Transform >
   Rotation** to (−50, −35, 0), **Light > Energy** to `0.75` and **Shadow >
   Enabled** on. A directional light's position doesn't matter, only the
   way it points.
4. **The ground.** Add a child **StaticBody3D** named `Ground` and give it
   two children: a **MeshInstance3D** named `Mesh` and a
   **CollisionShape3D** named `Shape`. Set:
   - `Ground` > **Transform > Position:** (0, −0.5, −20)
   - `Mesh` > **Mesh:** New BoxMesh, **Size** (160, 1, 160)
   - `Mesh` > **Geometry > Material Override:** drag
     `assets/art/tex_grass.tres` onto it
   - `Shape` > **Shape:** New BoxShape3D, **Size** (160, 1, 160)

   The box is 1 m thick and its middle is 0.5 m down, so the grass's top is
   at exactly y = 0.
5. **Wall and hedges.** Make three more bodies the same way: a StaticBody3D
   with a `Mesh` and a `Shape`, the box's **Size** the same on both. The
   quickest way: select `Ground`, press **Ctrl+D** to copy it, rename the
   copy, and change its values. A copy shares its mesh and shape with the
   original, so before changing a size, click the arrow next to **Mesh**
   (and **Shape**) and choose **Make Unique**.

   | Body | Position | Box size | Material Override |
   | --- | --- | --- | --- |
   | `Wall` | (0, 2, −45) | (25, 4, 1) | `tex_brick.tres` |
   | `HedgeLeft` | (−12, 1, −20) | (1, 2, 50) | `tex_hedge.tres` |
   | `HedgeRight` | (12, 1, −20) | (1, 2, 50) | `tex_hedge.tres` |

   Make `HedgeRight` by copying `HedgeLeft` and changing only its position:
   the two hedges are the same size, so they can share one mesh and shape.
6. **The rail bed.** Add a child **MeshInstance3D** named `RailBed`, with no
   body: nothing collides with it. Position (0, 0.02, 0), Mesh New BoxMesh
   of Size (16, 0.04, 2), Material Override `tex_dirt.tres`. Save the scene.
7. **The crate.** Make a new scene: click **Other Node**, pick
   **RigidBody3D**, rename it `Crate`. Add a **MeshInstance3D** named `Mesh`
   (Mesh: New BoxMesh, which is 1 m each way) and a **CollisionShape3D**
   named `Shape` (Shape: New BoxShape3D, also 1 m). Save it as
   `res://scenes/crate.tscn`.
8. **The crate's material, by hand.** Select `Mesh`. Click **Geometry >
   Material Override** and choose **New StandardMaterial3D**, then click the
   new material to open it and set:
   - **Albedo > Texture:** drag `assets/art/tex_crate.png` onto it
   - **Sampling > Filter:** Nearest
   - **UV1 > Triplanar:** on
   - **UV1 > Offset:** (0.5, 0.5, 0.5)

   Save the scene.
9. **Put them together.** Open `play.tscn`. Drag `scenes/yard.tscn` from the
   FileSystem dock onto `Play` in the Scene dock, then do the same with
   `scenes/crate.tscn`. Set the crate's **Position** to (0, 4, −4). Add a
   child **Camera3D** named `Camera` with **Position** (0, 2.5, 4) and
   **Rotation** (−10, 0, 0). Save.

**Code:** none in this step.

**Why it works:** a StaticBody3D never moves, but other bodies collide with
it, so it suits ground and walls. A RigidBody3D is moved by the physics
engine alone: gravity pulls the crate down, the ground stops it, and when it
has stayed still for a moment the engine puts it to sleep and stops working
on it until something touches it. Triplanar mapping projects the texture
onto the mesh from its three sides at one copy per metre, so any box shows
square, unstretched planks; the 0.5 offset centres one copy on each face of
a 1 m crate.

**Screenshot:** ![The 3D editor with crate.tscn open: the crate in the middle of the 3D view, Mesh selected and boxed in the Scene dock, and the Inspector showing its StandardMaterial3D with Albedo > Texture set to tex_crate.png, boxed](../../docs/img/02/step-04.png)

The same material further down, at the UV1 and Sampling groups:

![The crate material in the Inspector scrolled down: under UV1, Offset 0.5, 0.5, 0.5 and Triplanar on are boxed; under Sampling, Filter Nearest is boxed](../../docs/img/02/step-04-uv.png)

**Checkpoint:** press **F5**. The crate drops from 4 m, lands on the grass
with a thud you can't hear yet, and settles with its shadow under it; the
brick wall and the two hedges frame the yard. While it runs, click
**Remote** at the top of the Scene dock, then `Play > Crate`: a second after
it lands, **Deactivation > Sleeping** in the Inspector turns on. Close the
window.

![The game window: the crate resting on the grass in front of the camera, its shadow beside it, with the rail bed across the foreground and the hedges and brick wall behind](../../docs/img/02/step-04-game.png)

**If it goes wrong:**

- *The crate falls through the grass.* `Ground` has no collision shape, or
  its shape has no BoxShape3D. A Mesh is only what you see; the Shape is
  what bodies hit.
- *The crate's planks are blurry or stretched.* Check the material:
  **Filter** must be Nearest and **Triplanar** on.

**Solution:** [solutions/step-04/](solutions/step-04/)

### Step 5: The catapult cart

**Goal:** build the catapult cart, roll it along a rail between two end
posts, tilt its arm, and have the camera ride behind it.

**Nodes and settings:**

1. **The rail.** Open `yard.tscn` and add, as children of `Yard`:
   - two **MeshInstance3D** named `RailLeft` and `RailRight`: Mesh New
     BoxMesh of Size (15, 0.1, 0.12), Material Override `tex_iron.tres`, at
     Positions (0, 0.05, −0.62) and (0, 0.05, 0.62);
   - two **StaticBody3D** named `PostLeft` and `PostRight`, each with a
     `Mesh` (BoxMesh (0.3, 1, 2), `tex_iron.tres`) and a `Shape`
     (BoxShape3D (0.3, 1, 2)), at Positions (−7.5, 0.5, 0) and (7.5, 0.5, 0).

   Save.
2. **The cart.** New scene: **Other Node**, **CharacterBody3D**, rename it
   `Cart`. Set **Motion Mode** to **Floating**. Add these children:

   | Node | Type | Position | Rotation | Mesh or shape | Material Override |
   | --- | --- | --- | --- | --- | --- |
   | `Body` | MeshInstance3D | (0, 0.6, 0) | | BoxMesh (1.1, 0.35, 1.6) | `tex_planks.tres` |
   | `WheelFrontLeft` | MeshInstance3D | (−0.62, 0.35, −0.6) | (0, 0, 90) | CylinderMesh, Top and Bottom Radius 0.25, Height 0.12 | `tex_iron.tres` |
   | `WheelFrontRight` | MeshInstance3D | (0.62, 0.35, −0.6) | (0, 0, 90) | the same | `tex_iron.tres` |
   | `WheelBackLeft` | MeshInstance3D | (−0.62, 0.35, 0.6) | (0, 0, 90) | the same | `tex_iron.tres` |
   | `WheelBackRight` | MeshInstance3D | (0.62, 0.35, 0.6) | (0, 0, 90) | the same | `tex_iron.tres` |
   | `Arm` | Node3D | (0, 0.85, 0.5) | | | |
   | `Shape` | CollisionShape3D | (0, 0.5, 0) | | BoxShape3D (1.4, 0.7, 1.6) | |

   Make one wheel, then copy it with **Ctrl+D** for the other three: they
   can share one mesh. Then give `Arm` two children:

   | Node | Type | Position | Mesh | Material Override |
   | --- | --- | --- | --- | --- |
   | `Beam` | MeshInstance3D | (0, 0, −0.8) | BoxMesh (0.15, 0.15, 1.6) | `tex_planks.tres` |
   | `Cup` | MeshInstance3D | (0, 0.1, −1.6) | CylinderMesh, Top Radius 0.3, Bottom Radius 0.2, Height 0.15 | `tex_iron.tres` |

   Save it as `res://scenes/cart.tscn`, then attach a script to `Cart` at
   `res://scripts/cart.gd`.
3. **The follow camera.** Make a script on its own: in the FileSystem dock,
   right-click `scripts`, choose **Create New > Script...**, set **Inherits**
   to `Camera3D` and **Path** to `res://scripts/follow_camera.gd`.
4. **Into the play scene.** Open `play.tscn`. Drag `scenes/cart.tscn` onto
   `Play`; leave it at (0, 0, 0). Move the crate onto the rail: Position
   (4, 4, 0). Select `Camera`, drag `scripts/follow_camera.gd` onto it, and
   set **Position** to (0, 3, 7) and **Rotation** to (−14, 0, 0). In the
   Inspector, click **Target**, pick `Cart` and click **OK**. Save.

**Code:** replace `scripts/cart.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends CharacterBody3D
## The catapult cart. move_left and move_right roll it along the rail, and
## aim_up and aim_down tilt its arm.

## Rolling speed, in metres per second.
@export var speed := 4.0
## The arm's lowest and highest angle above level, in degrees.
@export var min_angle := 20.0
@export var max_angle := 70.0
## How fast the arm tilts, in degrees per second.
@export var aim_speed := 40.0

## The arm's angle above level, in degrees.
var angle := 45.0

@onready var _arm: Node3D = $Arm


func _ready() -> void:
	_arm.rotation_degrees.x = angle


func _physics_process(delta: float) -> void:
	# Along the rail only: the cart never moves up, down or forward.
	velocity = Vector3(Input.get_axis(&"move_left", &"move_right") * speed, 0.0, 0.0)
	move_and_slide()
	var tilt := Input.get_axis(&"aim_down", &"aim_up")
	angle = clampf(angle + tilt * aim_speed * delta, min_angle, max_angle)
	_arm.rotation_degrees.x = angle
```

And replace `scripts/follow_camera.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Camera3D
## A camera that rides behind a target, such as the cart: it keeps the same
## offset from the target and catches up smoothly when the target moves.

## The node to follow.
@export var target: Node3D
## Where the camera sits, measured from the target, in metres.
@export var offset := Vector3(0, 3, 7)
## How quickly the camera catches up: higher is snappier.
@export var catch_up := 5.0


func _ready() -> void:
	if target != null:
		global_position = target.global_position + offset


func _physics_process(delta: float) -> void:
	if target == null:
		return
	var goal := target.global_position + offset
	global_position = global_position.lerp(goal, minf(1.0, catch_up * delta))
```

**Why it works:** a CharacterBody3D moves only when its script says so.
`move_and_slide()` moves it by `velocity` and stops it at anything solid,
such as an end post or the crate, without pushing it: unlike a RigidBody3D,
it has no mass, and unlike a StaticBody3D, it does move. Floating mode
leaves out floors and gravity, which a cart on a rail doesn't need. The arm
turns about its own X axis, which tilts its −Z end, the cup, up and forward.

**Screenshot:** ![The 3D editor with cart.tscn open: the cart on its four wheels with the arm lying level along it; the Scene dock lists Body, the four wheels, Arm with Beam and Cup, and Shape; Cart is boxed, and so is Motion Mode Floating in the Inspector](../../docs/img/02/step-05.png)

In the editor the arm lies level: the script tilts it to 45° when the game
starts.

**Checkpoint:** press **F5**. The cart sits on the rail, with the crate
beside it on the right.

1. Hold **Left** (or **A**, or the left stick): the cart rolls left, the
   camera follows, and it stops at the left post.
2. Hold **Right**: the cart rolls up to the crate and stops. The crate
   doesn't move.
3. Hold **Up** and **Down**: the arm tilts, and stops at its highest (70°)
   and lowest (20°).

![The game window: the cart stopped against the crate on the rail, between the two iron end posts, with the camera behind it](../../docs/img/02/step-05-game.png)

**If it goes wrong:**

- *The camera stays where it was.* `Target` is empty: select `Camera` and
  pick `Cart` for it.
- *The cart sinks into the ground or drifts forward.* Check that **Motion
  Mode** is Floating and that `Shape` is at (0, 0.5, 0).

**Solution:** [solutions/step-05/](solutions/step-05/)

### Step 6: Title and pause around the yard

**Goal:** start the game from the shell's title screen, with the yard turning
slowly behind it, and pause it with the shell's pause menu.

**Nodes and settings:**

1. **The backdrop.** New scene: **3D Scene**, rename it `Backdrop`. Drag in
   `scenes/yard.tscn`. Add a child **Node3D** named `Pivot` at (0, 0, −15),
   and give `Pivot` a child **Camera3D** named `Camera` at Position
   (0, 7, 20), Rotation (−18, 0, 0). Save as `res://scenes/backdrop.tscn`
   and attach a script to `Backdrop` at `res://scripts/backdrop.gd`.
2. **Behind the title.** Open `shell/title.tscn`. Delete `Background`: it is
   an opaque colour that would hide the yard. Drag `scenes/backdrop.tscn`
   onto `Title`, then drag the new `Backdrop` up to be `Title`'s first
   child. Select `Title` and set **Game Scene** in the Inspector to
   `res://scenes/play.tscn`. Save.
3. **The main scene.** Open **Project > Project Settings**. Set
   **Application > Run > Main Scene** (`main_scene`) to
   `res://shell/title.tscn`.
4. **Music and pause in play.** Open `play.tscn`. Add an
   **AudioStreamPlayer** named `Music`: **Stream** `music_workshop.wav`,
   **Autoplay** on, **Bus** `Music`. Drag `shell/pause_menu.tscn` onto
   `Play`; it is named `PauseMenu`.
5. So that you have time to pause while the crate falls, raise it: select
   `Crate` and set its **Position** to (4, 12, 0). Save.

**Code:** replace `scripts/backdrop.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The yard behind the title screen, seen from a camera that circles it
## slowly.

## How fast the camera circles the yard, in degrees per second.
@export var turn_speed := 6.0

@onready var _pivot: Node3D = $Pivot


func _process(delta: float) -> void:
	_pivot.rotation_degrees.y += turn_speed * delta
```

**Why it works:** a 3D node under a Control still draws in 3D, and Godot
draws all of 3D first and the menus on top, so the title's buttons stay in
front of the yard. The backdrop turns `Pivot`, and the camera, a child of
`Pivot`, swings round with it. Pausing the tree stops every node whose
**Process Mode** is Inherit, which is the default, and the physics with
them. The pause menu's Process Mode is Always, so it alone keeps working.

**Screenshot:** ![The game's title screen: the Physics Sandbox logo and the New Game, Continue, Options and Quit buttons over the yard, seen from above the rail with the hedges and the brick wall behind](../../docs/img/02/step-06-game.png)

**Checkpoint:** press **F5**.

1. The title screen shows over the yard, which turns slowly. Choose **New
   Game**, then **Slot 1**: the screen fades and the yard opens with the
   cart.
2. Press **Escape** (or **Start**) as soon as the yard appears, while the
   crate is still falling: the pause menu opens and the crate hangs in
   mid-air. Choose **Resume**: it falls on.
3. Pause again and choose **Return to Title**.

**If it goes wrong:** *New Game shows "No game scene yet".* Title's **Game
Scene** is empty: do item 2's last part again, and save `title.tscn`.

**Solution:** [solutions/step-06/](solutions/step-06/)

### Step 7: Save data for this game

**Goal:** decide what a save holds for this game, the levels unlocked and
each level's fewest shots, and check that a save round-trips through the
shell's save slots.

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
## This game's save data, kept in the shell's Saves: the highest level the
## player has unlocked, and the fewest shots each level was cleared in. An
## autoload, reached as Game.

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: only level 1 open, and no level cleared yet.
	Saves.defaults = {"unlocked": 1, "best": {}}


## The highest level the player may play, counting from 1.
func unlocked() -> int:
	return int(Saves.state.get("unlocked", 1))


## The fewest shots a level was cleared in, or 0 if it hasn't been cleared.
func best_shots(number: int) -> int:
	var best: Dictionary = Saves.state.get("best", {})
	return int(best.get(str(number), 0))


## Records a clear: keeps the fewest shots for the level, and unlocks the
## level after it. JSON keys are text, so the level number is saved as one.
func record_clear(number: int, shots: int) -> void:
	var best: Dictionary = Saves.state.get("best", {})
	if best_shots(number) == 0 or shots < best_shots(number):
		best[str(number)] = shots
	Saves.state["best"] = best
	Saves.state["unlocked"] = maxi(unlocked(), number + 1)
```

And replace `scripts/play.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The game scene. For now it says which save slot it plays in and how far
## that save has got.


func _ready() -> void:
	print("Physics Sandbox ready: slot %d, levels unlocked: %d" % [Saves.slot, Game.unlocked()])
```

**Why it works:** the shell's `Saves` writes and reads the slots, keeps the
`.tmp` and `.bak` files, and checks each save's version, but it knows nothing
about this game. `Game` tells it what a new run holds (`defaults`) and which
version it writes, and keeps its values in `Saves.state`. Autoloads start in
the order listed, so `Game` starts after `Saves` and can set it up. JSON
keys are always text, so `best` stores level 1 under `"1"`.

**Screenshot:** ![The game paused over the yard: the pause menu's heading reads Saved above Resume, Options, Save and Return to Title](../../docs/img/02/step-07-game.png)

**Checkpoint:**

1. Press **F5**, choose **New Game > Slot 1**. The Output panel shows
   `Physics Sandbox ready: slot 1, levels unlocked: 1`.
2. Press **Escape** and choose **Save**: the heading says **Saved**. Choose
   **Return to Title**: **Continue** is enabled now.
3. Leave the game running. In the editor, choose **Project > Open User Data
   Folder**, open `saves`, and open `slot_1.json` in Notepad. Change
   `"unlocked": 1` to `"unlocked": 3` and save the file.
4. In the game, choose **Continue > Slot 1**. The Output panel shows
   `levels unlocked: 3`: the game loaded what you saved.

**If it goes wrong:** *Continue > Slot 1 says levels unlocked: 1 after the
edit.* Notepad didn't save, or the file is broken (a missing comma, say), so
the game loaded the `.bak` copy instead. Fix the file and try again.

**Solution:** [solutions/step-07/](solutions/step-07/)

## Part 2: the catapult puzzle

### Step 8: Launch with an impulse

**Goal:** hold `fire` to charge a throw, let go to throw a 3 kg stone ball
with an impulse, and count the shots on a HUD.

**Nodes and settings:**

1. **The ball.** New scene: **Other Node**, **RigidBody3D**, rename it
   `BallStone`. In the Inspector set **Mass** to 3. Add two children:

   | Node | Type | Mesh or shape | Material Override |
   | --- | --- | --- | --- |
   | `Mesh` | MeshInstance3D | SphereMesh, Radius 0.25, Height 0.5 | `tex_ball_stone.tres` |
   | `Shape` | CollisionShape3D | SphereShape3D, Radius 0.25 | |

   Save it as `res://scenes/ball_stone.tscn` and attach a script to
   `BallStone` at `res://scripts/ball.gd`.
2. **The HUD.** New scene: **Other Node**, **CanvasLayer**, rename it `Hud`.
   Build this tree:

   | Node | Type | Settings |
   | --- | --- | --- |
   | `Bar` | PanelContainer | **Theme** `assets/ui/ui_kit.tres`; **Layout > Transform > Position** (4, 4) |
   | `Bar/Counts` | HBoxContainer | **Theme Overrides > Constants > Separation** 2 |
   | `Bar/Counts/ShotIcon` | TextureRect | **Texture** New AtlasTexture (below), Region (32, 16, 16, 16); **Stretch Mode** Keep Centered |
   | `Bar/Counts/Shots` | Label | **Text** `Shots 0`; **Vertical Alignment** Center |
   | `Power` | TextureProgressBar | see below |
   | `FireHint` | instance of `shell/prompt_hint.tscn` | see below |

   For an AtlasTexture, click the **Texture** field, choose **New
   AtlasTexture**, click it to open it, drag `assets/ui/hud_icons.png` onto
   its **Atlas**, then click **Edit Region** or type the **Region** in.

   Select `Power`. Set **Anchors Preset** to **Center Bottom**, then
   **Layout > Transform > Size** (96, 8) and **Position** (112, 158). Under
   **Range** set **Max Value** 1 and **Step** 0. Turn on **Nine Patch
   Stretch** and set all four **Stretch Margin** values to 3. Under
   **Textures**, give **Under** an AtlasTexture of `hud_icons.png` with
   Region (64, 0, 16, 8), and **Progress** one with Region (64, 8, 16, 8).

   Drag `shell/prompt_hint.tscn` onto `Hud` and rename it `FireHint`. Set
   **Anchors Preset** to **Center Bottom**, **Size** (96, 10), **Position**
   (112, 168), **Theme** `ui_kit.tres` and **Alignment** Center. Set its
   **Action** to `fire` and **Text** to `Hold to throw`.

   Save it as `res://scenes/hud.tscn` and attach a script to `Hud` at
   `res://scripts/hud.gd`.
3. **The play scene.** Open `play.tscn` and drag `scenes/hud.tscn` onto
   `Play`. Select `Camera` and set **Position** (3, 2.5, 6.5), **Rotation**
   (−12, 25, 0) and **Offset** (3, 2.5, 6.5): from a little to the side you
   can see the arm swing and the ball's arc.

**Code:** replace `scripts/ball.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Ball
extends RigidBody3D
## A catapult ball. It waits frozen in the cup until launch() throws it, then
## says when it has come to rest or fallen out of the yard.

## Emitted once, after launch(), when the ball has stopped or is lost.
signal settled

## Slower than this, in metres per second, the ball counts as stopped.
const REST_SPEED := 0.5
## Below this height the ball has fallen out of the yard.
const LOST_BELOW := -5.0

var _flying := false
var _flight_time := 0.0


## Unfreezes the ball and gives it an impulse, in newton-seconds. The ball's
## speed changes at once by impulse / mass.
func launch(impulse: Vector3) -> void:
	freeze = false
	apply_central_impulse(impulse)
	_flying = true


func _physics_process(delta: float) -> void:
	if not _flying:
		return
	_flight_time += delta
	# The first half second is the climb, which can be slow at the top.
	var stopped := _flight_time > 0.5 and linear_velocity.length() < REST_SPEED
	if stopped or global_position.y < LOST_BELOW:
		_flying = false
		settled.emit()
```

Replace `scripts/cart.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Cart
extends CharacterBody3D
## The catapult cart. move_left and move_right roll it along the rail, and
## aim_up and aim_down tilt its arm. Holding fire charges a shot, and letting
## go throws the ball in the cup.

## Emitted when a ball leaves the cup.
signal launched(ball: Ball)
## Emitted when the thrown ball has settled, just before the next is loaded.
signal shot_over
## Emitted while fire is held, with the power from 0 to 1, and with 0 again
## when the ball leaves.
signal power_changed(power: float)

## How long the arm takes to swing up and throw, in seconds.
const SWING_TIME := 0.15
## How far the arm winds back at full power, in degrees.
const WIND_BACK := 30.0
## The longest a shot can last, in seconds, even if the ball never stops.
const MAX_SHOT_TIME := 6.0

## Rolling speed, in metres per second.
@export var speed := 4.0
## The arm's lowest and highest angle above level, in degrees.
@export var min_angle := 20.0
@export var max_angle := 70.0
## How fast the arm tilts, in degrees per second.
@export var aim_speed := 40.0
## The ball the cart throws.
@export var ball_scene: PackedScene
## The impulse a full-power throw gives the ball, in newton-seconds.
@export var max_impulse := 50.0
## How long fire must be held for full power, in seconds.
@export var charge_time := 1.2

## The arm's angle above level, in degrees.
var angle := 45.0
## The power of the shot being charged, from 0 to 1.
var power := 0.0

# The ball waiting in the cup, or null while a shot is in the air.
var _ball: Ball = null
var _charging := false
var _swinging := false

@onready var _arm: Node3D = $Arm
@onready var _cup: Node3D = $Arm/Cup


func _ready() -> void:
	_arm.rotation_degrees.x = angle
	load_ball()


## Puts a new ball in the cup, ready to throw. Frozen, it rides along with
## the cup and ignores gravity.
func load_ball() -> void:
	_ball = ball_scene.instantiate() as Ball
	_ball.freeze = true
	_cup.add_child(_ball)
	_ball.position = Vector3(0, 0.3, 0)
	_ball.add_collision_exception_with(self)


func _physics_process(delta: float) -> void:
	# Along the rail only: the cart never moves up, down or forward.
	velocity = Vector3(Input.get_axis(&"move_left", &"move_right") * speed, 0.0, 0.0)
	move_and_slide()
	if _swinging:
		return
	var tilt := Input.get_axis(&"aim_down", &"aim_up")
	angle = clampf(angle + tilt * aim_speed * delta, min_angle, max_angle)
	if _ball != null:
		_charge(delta)
	# Charging winds the arm back, ready to swing.
	_arm.rotation_degrees.x = angle - WIND_BACK * power


# Fills the power while fire is held, and throws when it is let go, with the
# power the bar showed.
func _charge(delta: float) -> void:
	if Input.is_action_just_pressed(&"fire"):
		_charging = true
	if not _charging:
		return
	if not Input.is_action_pressed(&"fire"):
		_charging = false
		if power > 0.0:
			_swing()
		return
	power = minf(1.0, power + delta / charge_time)
	power_changed.emit(power)


# One tween runs the whole shot: the arm swings up to the aim angle, lets the
# ball go, waits for the ball to settle (at most MAX_SHOT_TIME), then loads
# the next ball.
func _swing() -> void:
	_swinging = true
	var swing := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	swing.tween_property(_arm, "rotation_degrees:x", angle, SWING_TIME) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	swing.tween_callback(_release)
	swing.tween_await(_ball.settled).set_timeout(MAX_SHOT_TIME)
	swing.tween_callback(_end_shot)


# The ball leaves the cup along the arm, with the charged power.
func _release() -> void:
	var ball := _ball
	_ball = null
	_swinging = false
	# Out of the cup and into the yard, where it stays after it lands.
	ball.reparent(get_parent())
	var direction := -_arm.global_basis.z
	ball.launch(direction * power * max_impulse)
	power = 0.0
	power_changed.emit(power)
	launched.emit(ball)


func _end_shot() -> void:
	shot_over.emit()
	load_ball()
```

Replace `scripts/hud.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The heads-up display: the shot count at the top left, and the power bar
## with its fire prompt at the bottom.

@onready var _shots: Label = $Bar/Counts/Shots
@onready var _power: TextureProgressBar = $Power


## Shows how many shots have been fired.
func show_shots(count: int) -> void:
	_shots.text = "Shots %d" % count


## Fills the power bar, from 0 (empty) to 1 (full).
func show_power(power: float) -> void:
	_power.value = power
```

Replace `scripts/follow_camera.gd` with this; only its first lines and
`is_instance_valid` are new:

```gdscript
# SPDX-License-Identifier: MIT
class_name FollowCamera
extends Camera3D
## A camera that rides behind a target, such as the cart: it keeps the same
## offset from the target and catches up smoothly when the target moves.
## Change target to follow something else, such as a ball in flight.

## The node to follow.
@export var target: Node3D
## Where the camera sits, measured from the target, in metres.
@export var offset := Vector3(0, 3, 7)
## How quickly the camera catches up: higher is snappier.
@export var catch_up := 5.0


func _ready() -> void:
	if target != null:
		global_position = target.global_position + offset


func _physics_process(delta: float) -> void:
	if not is_instance_valid(target):
		return
	var goal := target.global_position + offset
	global_position = global_position.lerp(goal, minf(1.0, catch_up * delta))
```

And replace `scripts/play.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The game scene. It counts the shots, shows them and the power on the HUD,
## and points the camera at each ball in flight, then back at the cart.

var shots := 0

@onready var _cart: Cart = $Cart
@onready var _camera: FollowCamera = $Camera
@onready var _hud: Hud = $Hud


func _ready() -> void:
	print("Physics Sandbox ready: slot %d, levels unlocked: %d" % [Saves.slot, Game.unlocked()])
	_cart.power_changed.connect(_hud.show_power)
	_cart.launched.connect(_on_launched)
	_cart.shot_over.connect(_on_shot_over)
	_hud.show_shots(shots)


func _on_launched(ball: Ball) -> void:
	shots += 1
	_hud.show_shots(shots)
	_camera.target = ball


func _on_shot_over() -> void:
	_camera.target = _cart
```

Now open `cart.tscn`, select `Cart`, and drag `scenes/ball_stone.tscn` onto
its new **Ball Scene** property. Save.

**Why it works:** an impulse, in newton-seconds, changes a body's speed at
once by impulse ÷ mass: 50 N·s throws the 3 kg stone at 16.7 m/s, and would
throw a 0.5 kg ball six times faster. A force, in newtons, as with
`apply_central_force()`, acts only for the physics step it is applied in, so
it suits a push that lasts, like a rocket, and you apply it every step. While
the ball is frozen the physics engine leaves it alone and it rides in the
cup; unfreezing it hands it back. One tween runs the whole shot, and its
`tween_await()` (new in Godot 4.7) waits for the ball's `settled` signal,
with a 6-second timeout in case the ball never stops.

**Screenshot:** ![The 3D editor with ball_stone.tscn open: a small stone ball inside the move gizmo; the Scene dock lists BallStone with Mesh and Shape; BallStone is boxed, and so is Mass 3 kg in the Inspector](../../docs/img/02/step-08.png)

**Checkpoint:** press **F5** and choose **New Game > Slot 1**.

1. Hold **Space** (or **A** on a controller): the power bar fills, and the
   arm winds back.
2. Let go: the arm swings up and throws the ball. The camera follows the
   ball, and the HUD shows **Shots 1**.
3. Once the ball stops rolling (6 seconds at most), the camera comes back to
   the cart, and a new ball sits in the cup.
4. Tap **Space** quickly: a weak throw lands just in front of the cart.

![The game: the cart seen from behind and to the right, its arm wound back with the stone ball in the cup, and the power bar at the bottom two-thirds full above the prompt Space Hold to throw](../../docs/img/02/step-08-game.png)

![The game a second after a throw: the camera has followed the stone ball, high above the grass with its shadow below, and the HUD reads Shots 1](../../docs/img/02/step-08-game-flight.png)

**If it goes wrong:**

- *Nothing happens and the Debugger says "Cannot call method 'instantiate'
  on a null value".* The cart has no **Ball Scene**: open `cart.tscn` and
  drag `ball_stone.tscn` onto it.
- *"Could not find type Ball" in `cart.gd`.* Save `ball.gd` first: its
  `class_name Ball` line makes the name known.

**Solution:** [solutions/step-08/](solutions/step-08/)

### Step 9: The aim preview

**Goal:** while `fire` is held, show dots along the path the ball will fly
and a ring where it will land, and make the ball land in the ring.

**Nodes and settings:**

1. **The preview.** New scene: **Other Node**, **Node3D**, rename it
   `AimPreview`. In the Inspector, turn off **Visibility > Visible**, and
   turn on **Transform > Top Level**. Save it as
   `res://scenes/aim_preview.tscn` and attach a script to `AimPreview` at
   `res://scripts/aim_preview.gd`.
2. **On the cart.** Open `cart.tscn` and drag `scenes/aim_preview.tscn`
   onto `Cart`. Rename it `Preview`. Save.
3. **The stone ball's damping.** You change it in the checkpoint, after a
   first throw shows why it matters. Don't skip that part: every ball from
   step 11 on is a copy of the stone ball and keeps its damping.

**Code:** replace `scripts/aim_preview.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name AimPreview
extends Node3D
## A row of dots along the path a thrown ball will take, from the cup to the
## ground, and a ring where it lands. Its Top Level is on, so the dots stay
## put in the world while the cart moves.

## How many dots to draw. The last one, the ring, is where the ball lands.
const DOTS := 20
## The height of a ball's centre when it rests on the ground: its radius.
const LAND_HEIGHT := 0.25

## The mesh each dot shows.
@export var dot_mesh: Mesh
## The mesh the last dot shows, a ring the ball drops into.
@export var ring_mesh: Mesh

var _dots: Array[MeshInstance3D] = []


func _ready() -> void:
	for i in DOTS:
		var dot := MeshInstance3D.new()
		dot.mesh = ring_mesh if i == DOTS - 1 else dot_mesh
		dot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(dot)
		_dots.append(dot)


## Places the dots along p(t) = p0 + v0 t + ½ g t², the path of a ball that
## leaves p0 at velocity v0 and falls with the project's gravity times its
## gravity scale.
func show_path(p0: Vector3, v0: Vector3, gravity_scale: float) -> void:
	var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
	var down: Vector3 = ProjectSettings.get_setting("physics/3d/default_gravity_vector")
	var g := down * gravity * gravity_scale
	var landing := _time_to_land(p0.y, v0.y, -g.y)
	for i in DOTS:
		var t := landing * (i + 1) / DOTS
		_dots[i].position = p0 + v0 * t + 0.5 * g * t * t


# When the ball comes back down to LAND_HEIGHT: the later t that solves
# y0 + vy t - ½ g t² = LAND_HEIGHT.
func _time_to_land(y0: float, vy: float, g: float) -> float:
	return (vy + sqrt(vy * vy + 2.0 * g * (y0 - LAND_HEIGHT))) / g
```

And replace `scripts/cart.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Cart
extends CharacterBody3D
## The catapult cart. move_left and move_right roll it along the rail, and
## aim_up and aim_down tilt its arm. Holding fire charges a shot, and letting
## go throws the ball in the cup.

## Emitted when a ball leaves the cup.
signal launched(ball: Ball)
## Emitted when the thrown ball has settled, just before the next is loaded.
signal shot_over
## Emitted while fire is held, with the power from 0 to 1, and with 0 again
## when the ball leaves.
signal power_changed(power: float)

## How long the arm takes to swing up and throw, in seconds.
const SWING_TIME := 0.15
## How far the arm winds back at full power, in degrees.
const WIND_BACK := 30.0
## The longest a shot can last, in seconds, even if the ball never stops.
const MAX_SHOT_TIME := 6.0
## Where the ball sits, measured from the cup's centre.
const BALL_IN_CUP := Vector3(0, 0.3, 0)

## Rolling speed, in metres per second.
@export var speed := 4.0
## The arm's lowest and highest angle above level, in degrees.
@export var min_angle := 20.0
@export var max_angle := 70.0
## How fast the arm tilts, in degrees per second.
@export var aim_speed := 40.0
## The ball the cart throws.
@export var ball_scene: PackedScene
## The impulse a full-power throw gives the ball, in newton-seconds.
@export var max_impulse := 50.0
## How long fire must be held for full power, in seconds.
@export var charge_time := 1.2

## The arm's angle above level, in degrees.
var angle := 45.0
## The power of the shot being charged, from 0 to 1.
var power := 0.0

# The ball waiting in the cup, or null while a shot is in the air.
var _ball: Ball = null
var _charging := false
var _swinging := false

@onready var _arm: Node3D = $Arm
@onready var _cup: Node3D = $Arm/Cup
@onready var _preview: AimPreview = $Preview


func _ready() -> void:
	_arm.rotation_degrees.x = angle
	load_ball()


## Puts a new ball in the cup, ready to throw. Frozen, it rides along with
## the cup and ignores gravity.
func load_ball() -> void:
	_ball = ball_scene.instantiate() as Ball
	_ball.freeze = true
	_cup.add_child(_ball)
	_ball.position = BALL_IN_CUP
	_ball.add_collision_exception_with(self)


func _physics_process(delta: float) -> void:
	# Along the rail only: the cart never moves up, down or forward.
	velocity = Vector3(Input.get_axis(&"move_left", &"move_right") * speed, 0.0, 0.0)
	move_and_slide()
	if _swinging:
		return
	var tilt := Input.get_axis(&"aim_down", &"aim_up")
	angle = clampf(angle + tilt * aim_speed * delta, min_angle, max_angle)
	if _ball != null:
		_charge(delta)
	# Charging winds the arm back, ready to swing.
	_arm.rotation_degrees.x = angle - WIND_BACK * power


# Fills the power while fire is held, and throws when it is let go, with the
# power the bar and the preview showed.
func _charge(delta: float) -> void:
	if Input.is_action_just_pressed(&"fire"):
		_charging = true
		_preview.show()
	if not _charging:
		return
	if not Input.is_action_pressed(&"fire"):
		_charging = false
		if power > 0.0:
			_swing()
		else:
			_preview.hide()
		return
	power = minf(1.0, power + delta / charge_time)
	power_changed.emit(power)
	_preview.show_path(release_point(), launch_velocity(), _ball.gravity_scale)


## Where the ball will leave the cup: the cup's centre plus BALL_IN_CUP, with
## the arm at the aim angle.
func release_point() -> Vector3:
	var aim := Basis(Vector3.RIGHT, deg_to_rad(angle))
	return global_transform * (_arm.position + aim * (_cup.position + BALL_IN_CUP))


## The velocity the ball in the cup will leave with: impulse ÷ mass, along
## the arm at the aim angle.
func launch_velocity() -> Vector3:
	var aim := Basis(Vector3.RIGHT, deg_to_rad(angle))
	return aim * Vector3.FORWARD * power * max_impulse / _ball.mass


# One tween runs the whole shot: the arm swings up to the aim angle, lets the
# ball go, waits for the ball to settle (at most MAX_SHOT_TIME), then loads
# the next ball.
func _swing() -> void:
	_swinging = true
	var swing := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	swing.tween_property(_arm, "rotation_degrees:x", angle, SWING_TIME) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	swing.tween_callback(_release)
	swing.tween_await(_ball.settled).set_timeout(MAX_SHOT_TIME)
	swing.tween_callback(_end_shot)


# The ball leaves the cup along the arm, with the charged power.
func _release() -> void:
	var ball := _ball
	_ball = null
	_swinging = false
	# Out of the cup and into the yard, where it stays after it lands.
	ball.reparent(get_parent())
	var direction := -_arm.global_basis.z
	ball.launch(direction * power * max_impulse)
	power = 0.0
	power_changed.emit(power)
	launched.emit(ball)


func _end_shot() -> void:
	_preview.hide()
	shot_over.emit()
	load_ball()
```

Now give the dots their look. Open `aim_preview.tscn` and select
`AimPreview`:

- **Dot Mesh:** New SphereMesh, Radius 0.06, Height 0.12, Radial Segments 8,
  Rings 4. Open its **Material**: New StandardMaterial3D, **Shading > Shading
  Mode** Unshaded, **Albedo > Color** `fcf178`.
- **Ring Mesh:** New TorusMesh, Inner Radius 0.3, Outer Radius 0.38, Rings
  16, Ring Segments 6. Give it the same material: right-click the sphere's
  **Material** and choose **Copy**, then right-click the torus's
  **Material** and choose **Paste**.

Save.

**Why it works:** the dots follow the equation of motion,
p(t) = p₀ + v₀t + ½gt². The cart supplies p₀, where the ball leaves the cup,
and v₀, the impulse ÷ mass along the arm, and g is the project's gravity
(**Project Settings > Physics > 3D > Default Gravity**, 9.8 m/s² downward)
times the ball's **Gravity Scale**. Linear damping slows a body a little on
every physics step, like air resistance. In **Combine** mode the project's
default damp, 0.1, is added to the body's own; the equation leaves damping
out, so a damped ball falls short of the ring. **Replace** with 0 takes the
damping away. Angular damping slows only the spin, so it doesn't change the
flight; but on the ground a ball rolls only as fast as it spins, so it
stops sooner.

**Screenshot:** ![The 3D editor with ball_stone.tscn open; in the Inspector, Linear Damp Mode Replace, Linear Damp 0 and Angular Damp 4 are boxed](../../docs/img/02/step-09.png)

**Checkpoint:**

1. Press **F5** and choose **New Game > Slot 1**. Hold **Space**: yellow
   dots arc out from the cup and end in a ring on the grass. The arc grows as
   the power rises, and **Up** and **Down** raise and lower it.
2. Let go when the bar is about five-sixths full. The ball follows the dots,
   but lands a good two metres short of the ring.

   ![The game as the ball lands: the dots arc down past the stone ball to the ring, which lies two metres beyond it](../../docs/img/02/step-09-game-short.png)

3. Now the change the later steps need. Open `ball_stone.tscn` and select
   `BallStone`. Under **Linear**, set **Damp Mode** to Replace and leave
   **Damp** at 0. Under **Angular**, set **Damp** to 4. Save.
4. Press **F5** and throw the same way: the ball drops into the ring. On the
   ground it rolls a few metres and stops, and the next ball loads sooner.

![The game while fire is held: yellow dots arc high over the yard from the cart's cup, and the power bar is most of the way full](../../docs/img/02/step-09-game.png)

![The game as the ball lands with damping replaced by 0: the stone ball sits inside the yellow ring at the end of the dots](../../docs/img/02/step-09-game-land.png)

**If it goes wrong:**

- *The dots drift off to one side when the cart moves.* **Top Level** is
  off on `AimPreview`, so the dots move with the cart twice. Turn it on.
- *No dots appear.* **Dot Mesh** and **Ring Mesh** are empty on
  `AimPreview`: the script makes the dots, but they need a mesh to show.

**Solution:** [solutions/step-09/](solutions/step-09/)

### Step 10: A tower and a target: level 1

**Goal:** build level 1, a tower of three crates with a target on top, say
"Level clear" when the target is knocked down, and add a tower view.

**Nodes and settings:**

1. **The target.** New scene: **Other Node**, **RigidBody3D**, rename it
   `Target`. Add a **MeshInstance3D** `Mesh` (New BoxMesh, Material Override
   `tex_target.tres`) and a **CollisionShape3D** `Shape` (New BoxShape3D).
   Both are 1 m cubes, like the crate. Save it as `res://scenes/target.tscn`
   and attach a script to `Target` at `res://scripts/target.gd`.
2. **Level 1.** In the FileSystem dock, right-click `res://`, choose
   **Create New > Folder...** and name it `levels`. New scene: **3D Scene**,
   rename the root `Level1`, and build this tree:

   | Node | Type | Position | Rotation |
   | --- | --- | --- | --- |
   | `Tower` | Node3D | (0, 0, −18) | |
   | `Tower/Crate1` | instance of `scenes/crate.tscn` | (0, 0.5, 0) | |
   | `Tower/Crate2` | instance of `scenes/crate.tscn` | (0, 1.5, 0) | |
   | `Tower/Crate3` | instance of `scenes/crate.tscn` | (0, 2.5, 0) | |
   | `Tower/Target` | instance of `scenes/target.tscn` | (0, 3.5, 0) | |
   | `TowerCamera` | Camera3D | (5, 3, −13) | (−8, 45, 0) |

   To make an instance, drag the `.tscn` from the FileSystem dock onto
   `Tower`. Then select `TowerCamera`, open the **Groups** tab next to the
   Inspector, click **+**, type `tower_view` and click **OK**. Save it as
   `res://levels/level_1.tscn`.
3. **The HUD.** Open `hud.tscn` and add two children to `Hud`:
   - `CameraHint`, an instance of `shell/prompt_hint.tscn`: **Anchors
     Preset** Top Right, **Size** (96, 12), **Position** (220, 6), **Theme**
     `ui_kit.tres`, **Alignment** End, **Action** `camera`, **Text**
     `Tower view`;
   - `Banner`, a **PanelContainer**: **Anchors Preset** Center Top, **Size**
     (100, 24), **Position** (110, 28), **Theme** `ui_kit.tres`. Give it a
     **Label** child named `Text`: **Text** `Level clear`, **Horizontal
     Alignment** and **Vertical Alignment** Center.

   Save.
4. **The play scene.** Open `play.tscn` and delete `Crate`: it has done its
   job. The level comes in through code instead (below).

**Code:** replace `scripts/target.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Target
extends RigidBody3D
## A target crate. It counts as knocked down once it comes to rest at least
## DROP metres below where it started.

## Emitted once, when the target comes to rest knocked down.
signal knocked_down

## How far below its start the target must rest to be down, in metres.
const DROP := 0.5

## Whether the target is down.
var is_down := false

var _start_height := 0.0


func _ready() -> void:
	add_to_group(&"targets")
	_start_height = global_position.y
	sleeping_state_changed.connect(_on_sleeping_state_changed)


# The physics engine puts a body to sleep once it stops moving, and wakes it
# when something hits it. Falling asleep is the moment to judge the target.
func _on_sleeping_state_changed() -> void:
	if sleeping and not is_down and global_position.y < _start_height - DROP:
		is_down = true
		knocked_down.emit()
```

Replace `scripts/hud.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The heads-up display: the shot count at the top left, the power bar with
## its fire prompt at the bottom, and a banner in the middle for news such as
## "Level clear".

@onready var _shots: Label = $Bar/Counts/Shots
@onready var _power: TextureProgressBar = $Power
@onready var _banner: PanelContainer = $Banner
@onready var _banner_text: Label = $Banner/Text


func _ready() -> void:
	_banner.hide()


## Shows how many shots have been fired.
func show_shots(count: int) -> void:
	_shots.text = "Shots %d" % count


## Fills the power bar, from 0 (empty) to 1 (full).
func show_power(power: float) -> void:
	_power.value = power


## Shows a message in the middle of the screen.
func show_banner(text: String) -> void:
	_banner_text.text = text
	_banner.show()
```

And replace `scripts/play.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The game scene. It adds the level, counts the shots, shows them and the
## power on the HUD, points the camera at each ball in flight, and says
## "Level clear" once every target is down. The camera action switches to the
## level's tower view and back.

## The level to play.
@export var level_scene: PackedScene

var shots := 0

@onready var _cart: Cart = $Cart
@onready var _camera: FollowCamera = $Camera
@onready var _hud: Hud = $Hud


func _ready() -> void:
	print("Physics Sandbox ready: slot %d, levels unlocked: %d" % [Saves.slot, Game.unlocked()])
	add_child(level_scene.instantiate())
	_cart.power_changed.connect(_hud.show_power)
	_cart.launched.connect(_on_launched)
	_cart.shot_over.connect(_on_shot_over)
	for target: Target in get_tree().get_nodes_in_group(&"targets"):
		target.knocked_down.connect(_on_target_down)
	_hud.show_shots(shots)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"camera"):
		_toggle_tower_view()


# The level's tower camera is in the group tower_view, so this scene finds it
# without knowing where the level keeps it.
func _toggle_tower_view() -> void:
	var tower := get_tree().get_first_node_in_group(&"tower_view") as Camera3D
	if tower == null:
		return
	if tower.current:
		_camera.make_current()
	else:
		tower.make_current()


func _on_launched(ball: Ball) -> void:
	shots += 1
	_hud.show_shots(shots)
	_camera.target = ball


func _on_shot_over() -> void:
	_camera.target = _cart


func _on_target_down() -> void:
	for target: Target in get_tree().get_nodes_in_group(&"targets"):
		if not target.is_down:
			return
	_hud.show_banner("Level clear")
```

Now select `Play` in `play.tscn` and drag `levels/level_1.tscn` onto its new
**Level Scene** property. Save.

**Why it works:** once a body has stopped moving for a moment, the physics
engine puts it to sleep and skips it until something touches it, which saves
work in a level full of crates. **Can Sleep** (on by default) allows it, and
`sleeping_state_changed` fires whenever a body falls asleep or wakes. So the
target judges itself when it falls asleep, at rest: half a metre or more
below its start, it is down, whether on the grass or on a lower crate. `play.gd` adds the level from **Level Scene** and then
finds the targets and the tower camera through their groups, not through
paths into the level, so the same code works for every level you build.

**Screenshot:** ![The 3D editor with level_1.tscn open: the tower of three crates and the target, and the tower camera's outline; TowerCamera is boxed in the Scene dock, and the Groups tab on the right lists tower_view, ticked and boxed](../../docs/img/02/step-10.png)

**Checkpoint:** press **F5** and choose **New Game > Slot 1**.

1. Press **C** (or **X** on a controller): the view jumps to the tower, three
   crates with the target on top. Press it again to go back to the cart.
2. Leave the arm where it starts, at 45°. Hold **Space** until the bar is
   about five-sixths full, so the dots pass through the target, and let go.
   The ball knocks the target off the tower.
3. When the target has come to rest on the grass, **Level clear** shows.

![The tower view: three crates stacked with the target crate on top, 18 metres down the yard; the top right reads C Tower view](../../docs/img/02/step-10-game.png)

![The tower view after the shot: the crates and the target lie scattered on the grass, the stone ball beside them, and the banner at the top reads Level clear](../../docs/img/02/step-10-game-clear.png)

**If it goes wrong:**

- *"Cannot call method 'instantiate' on a null value" in `play.gd`.*
  **Level Scene** is empty on `Play`: drag `level_1.tscn` onto it.
- *C does nothing.* `TowerCamera` isn't in the group `tower_view`: check
  the spelling in its **Groups** tab.
- *The target moved, but no banner.* It is still on top of the tower, less
  than half a metre below where it started. Knock it off.

**Solution:** [solutions/step-10/](solutions/step-10/)

### Step 11: Mass and gravity scale: level 2

**Goal:** add a light, floaty glider ball beside the stone ball, swap them
with `next_ammo`, and build level 2, where each ball can clear only one of
the two towers.

**Nodes and settings:**

1. **The stone block.** New scene: **Other Node**, **RigidBody3D**, rename
   it `StoneBlock` and set **Mass** to 5. Add a **MeshInstance3D** `Mesh`
   (New BoxMesh, Material Override `tex_stone_block.tres`) and a
   **CollisionShape3D** `Shape` (New BoxShape3D). Save it as
   `res://scenes/stone_block.tscn`.
2. **Level 2.** New scene: **3D Scene**, rename the root `Level2`, and build
   this tree:

   | Node | Type | Position | Rotation |
   | --- | --- | --- | --- |
   | `NearTower` | Node3D | (0, 0, −15) | |
   | `NearTower/Stone1` | instance of `scenes/stone_block.tscn` | (0, 0.5, 0) | |
   | `NearTower/Stone2` | instance of `scenes/stone_block.tscn` | (0, 1.5, 0) | |
   | `NearTower/Stone3` | instance of `scenes/stone_block.tscn` | (0, 2.5, 0) | |
   | `NearTower/Target` | instance of `scenes/target.tscn` | (0, 3.5, 0) | |
   | `FarTower` | Node3D | (0, 0, −36) | |
   | `FarTower/Crate1` | instance of `scenes/crate.tscn` | (0, 0.5, 0) | |
   | `FarTower/Crate2` | instance of `scenes/crate.tscn` | (0, 1.5, 0) | |
   | `FarTower/Crate3` | instance of `scenes/crate.tscn` | (0, 2.5, 0) | |
   | `FarTower/Target` | instance of `scenes/target.tscn` | (0, 3.5, 0) | |
   | `TowerCamera` | Camera3D | (18, 6, −25.5) | (−15, 90, 0) |

   Put `TowerCamera` in the group `tower_view`, as in step 10, and save it
   as `res://levels/level_2.tscn`.
3. **The HUD.** Open `hud.tscn` and add an **HBoxContainer** child of `Hud`
   named `Ammo`: **Anchors Preset** Bottom Left, **Size** (96, 16),
   **Position** (4, 160), **Theme** `ui_kit.tres`, **Theme Overrides >
   Constants > Separation** 3. Give it two children:
   - a **TextureRect** named `Icon`, **Stretch Mode** Keep Centered;
   - `NextHint`, an instance of `shell/prompt_hint.tscn`: **Action**
     `next_ammo`, **Text** `Next ball`.

   Save.

**Code:** each ball gets its own full-power impulse and a HUD icon. Replace
`scripts/ball.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Ball
extends RigidBody3D
## A catapult ball. It waits frozen in the cup until launch() throws it, then
## says when it has come to rest or fallen out of the yard.

## Emitted once, after launch(), when the ball has stopped or is lost.
signal settled

## Slower than this, in metres per second, the ball counts as stopped.
const REST_SPEED := 0.5
## Below this height the ball has fallen out of the yard.
const LOST_BELOW := -5.0

## The impulse a full-power throw gives this ball, in newton-seconds.
@export var max_impulse := 50.0
## The ball's picture on the HUD.
@export var icon: Texture2D

var _flying := false
var _flight_time := 0.0


## Unfreezes the ball and gives it an impulse, in newton-seconds. The ball's
## speed changes at once by impulse / mass.
func launch(impulse: Vector3) -> void:
	freeze = false
	apply_central_impulse(impulse)
	_flying = true


func _physics_process(delta: float) -> void:
	if not _flying:
		return
	_flight_time += delta
	# The first half second is the climb, which can be slow at the top.
	var stopped := _flight_time > 0.5 and linear_velocity.length() < REST_SPEED
	if stopped or global_position.y < LOST_BELOW:
		_flying = false
		settled.emit()
```

Each level says which balls the cart may throw in it. Create a new script,
`res://scripts/level.gd`:

```gdscript
# SPDX-License-Identifier: MIT
class_name Level
extends Node3D
## A level: its towers and targets are its children. It also says which
## balls the cart may throw in it.

## The balls the cart throws in this level, in the order next_ammo picks them.
@export var ammo: Array[PackedScene] = []
```

The cart takes a list of balls, swaps them with `next_ammo`, and throws
each with its own impulse. Replace `scripts/cart.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Cart
extends CharacterBody3D
## The catapult cart. move_left and move_right roll it along the rail, and
## aim_up and aim_down tilt its arm. Holding fire charges a shot, and letting
## go throws the ball in the cup.

## Emitted when a ball leaves the cup.
signal launched(ball: Ball)
## Emitted when the thrown ball has settled, just before the next is loaded.
signal shot_over
## Emitted when a ball is put in the cup.
signal ammo_changed(ball: Ball)
## Emitted while fire is held, with the power from 0 to 1, and with 0 again
## when the ball leaves.
signal power_changed(power: float)

## How long the arm takes to swing up and throw, in seconds.
const SWING_TIME := 0.15
## How far the arm winds back at full power, in degrees.
const WIND_BACK := 30.0
## The longest a shot can last, in seconds, even if the ball never stops.
const MAX_SHOT_TIME := 6.0
## Where the ball sits, measured from the cup's centre.
const BALL_IN_CUP := Vector3(0, 0.3, 0)

## Rolling speed, in metres per second.
@export var speed := 4.0
## The arm's lowest and highest angle above level, in degrees.
@export var min_angle := 20.0
@export var max_angle := 70.0
## How fast the arm tilts, in degrees per second.
@export var aim_speed := 40.0
## The balls the cart can throw, in the order next_ammo picks them.
@export var ammo: Array[PackedScene] = []
## How long fire must be held for full power, in seconds.
@export var charge_time := 1.2

## The arm's angle above level, in degrees.
var angle := 45.0
## The power of the shot being charged, from 0 to 1.
var power := 0.0

# The ball waiting in the cup, or null while a shot is in the air.
var _ball: Ball = null
# Which of the ammo is in the cup.
var _ammo_index := 0
var _charging := false
var _swinging := false

@onready var _arm: Node3D = $Arm
@onready var _cup: Node3D = $Arm/Cup
@onready var _preview: AimPreview = $Preview


func _ready() -> void:
	_arm.rotation_degrees.x = angle
	load_ball()


## Gives the cart a level's balls and puts the first one in the cup.
func use_ammo(balls: Array[PackedScene]) -> void:
	ammo = balls
	_ammo_index = 0
	_reload()


## Puts a new ball in the cup, ready to throw. Frozen, it rides along with
## the cup and ignores gravity.
func load_ball() -> void:
	_ball = ammo[_ammo_index].instantiate() as Ball
	_ball.freeze = true
	_cup.add_child(_ball)
	_ball.position = BALL_IN_CUP
	_ball.add_collision_exception_with(self)
	ammo_changed.emit(_ball)


# Swaps the ball in the cup for the one at _ammo_index.
func _reload() -> void:
	if _ball != null:
		_ball.queue_free()
	load_ball()


func _physics_process(delta: float) -> void:
	# Along the rail only: the cart never moves up, down or forward.
	velocity = Vector3(Input.get_axis(&"move_left", &"move_right") * speed, 0.0, 0.0)
	move_and_slide()
	if _swinging:
		return
	var tilt := Input.get_axis(&"aim_down", &"aim_up")
	angle = clampf(angle + tilt * aim_speed * delta, min_angle, max_angle)
	if _ball != null:
		if Input.is_action_just_pressed(&"next_ammo") and not _charging:
			_ammo_index = (_ammo_index + 1) % ammo.size()
			_reload()
		_charge(delta)
	# Charging winds the arm back, ready to swing.
	_arm.rotation_degrees.x = angle - WIND_BACK * power


# Fills the power while fire is held, and throws when it is let go, with the
# power the bar and the preview showed.
func _charge(delta: float) -> void:
	if Input.is_action_just_pressed(&"fire"):
		_charging = true
		_preview.show()
	if not _charging:
		return
	if not Input.is_action_pressed(&"fire"):
		_charging = false
		if power > 0.0:
			_swing()
		else:
			_preview.hide()
		return
	power = minf(1.0, power + delta / charge_time)
	power_changed.emit(power)
	_preview.show_path(release_point(), launch_velocity(), _ball.gravity_scale)


## Where the ball will leave the cup: the cup's centre plus BALL_IN_CUP, with
## the arm at the aim angle.
func release_point() -> Vector3:
	var aim := Basis(Vector3.RIGHT, deg_to_rad(angle))
	return global_transform * (_arm.position + aim * (_cup.position + BALL_IN_CUP))


## The velocity the ball in the cup will leave with: impulse ÷ mass, along
## the arm at the aim angle.
func launch_velocity() -> Vector3:
	var aim := Basis(Vector3.RIGHT, deg_to_rad(angle))
	return aim * Vector3.FORWARD * power * _ball.max_impulse / _ball.mass


# One tween runs the whole shot: the arm swings up to the aim angle, lets the
# ball go, waits for the ball to settle (at most MAX_SHOT_TIME), then loads
# the next ball.
func _swing() -> void:
	_swinging = true
	var swing := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	swing.tween_property(_arm, "rotation_degrees:x", angle, SWING_TIME) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	swing.tween_callback(_release)
	swing.tween_await(_ball.settled).set_timeout(MAX_SHOT_TIME)
	swing.tween_callback(_end_shot)


# The ball leaves the cup along the arm, with the charged power.
func _release() -> void:
	var ball := _ball
	_ball = null
	_swinging = false
	# Out of the cup and into the yard, where it stays after it lands.
	ball.reparent(get_parent())
	var direction := -_arm.global_basis.z
	ball.launch(direction * power * ball.max_impulse)
	power = 0.0
	power_changed.emit(power)
	launched.emit(ball)


func _end_shot() -> void:
	_preview.hide()
	shot_over.emit()
	load_ball()
```

The HUD shows the ball in the cup. Replace `scripts/hud.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The heads-up display: the shot count at the top left, the ball in the cup
## at the bottom left, the power bar with its fire prompt at the bottom, and
## a banner at the top for news such as "Level clear".

@onready var _shots: Label = $Bar/Counts/Shots
@onready var _ammo_icon: TextureRect = $Ammo/Icon
@onready var _power: TextureProgressBar = $Power
@onready var _banner: PanelContainer = $Banner
@onready var _banner_text: Label = $Banner/Text


func _ready() -> void:
	_banner.hide()


## Shows how many shots have been fired.
func show_shots(count: int) -> void:
	_shots.text = "Shots %d" % count


## Shows the picture of the ball in the cup.
func show_ammo(icon: Texture2D) -> void:
	_ammo_icon.texture = icon


## Fills the power bar, from 0 (empty) to 1 (full).
func show_power(power: float) -> void:
	_power.value = power


## Shows a message in the middle of the screen.
func show_banner(text: String) -> void:
	_banner_text.text = text
	_banner.show()
```

And the play scene hands the level's balls to the cart. Replace
`scripts/play.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The game scene. It adds the level and gives the cart the level's balls,
## counts the shots, shows them, the ball in the cup and the power on the HUD,
## points the camera at each ball in flight, and says "Level clear" once
## every target is down. The camera action switches to the level's tower view
## and back.

## The level to play.
@export var level_scene: PackedScene

var shots := 0

@onready var _cart: Cart = $Cart
@onready var _camera: FollowCamera = $Camera
@onready var _hud: Hud = $Hud


func _ready() -> void:
	print("Physics Sandbox ready: slot %d, levels unlocked: %d" % [Saves.slot, Game.unlocked()])
	var level := level_scene.instantiate() as Level
	add_child(level)
	_cart.power_changed.connect(_hud.show_power)
	_cart.launched.connect(_on_launched)
	_cart.shot_over.connect(_on_shot_over)
	_cart.ammo_changed.connect(_on_ammo_changed)
	_cart.use_ammo(level.ammo)
	for target: Target in get_tree().get_nodes_in_group(&"targets"):
		target.knocked_down.connect(_on_target_down)
	_hud.show_shots(shots)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"camera"):
		_toggle_tower_view()


# The level's tower camera is in the group tower_view, so this scene finds it
# without knowing where the level keeps it.
func _toggle_tower_view() -> void:
	var tower := get_tree().get_first_node_in_group(&"tower_view") as Camera3D
	if tower == null:
		return
	if tower.current:
		_camera.make_current()
	else:
		tower.make_current()


func _on_launched(ball: Ball) -> void:
	shots += 1
	_hud.show_shots(shots)
	_camera.target = ball


func _on_shot_over() -> void:
	_camera.target = _cart


func _on_ammo_changed(ball: Ball) -> void:
	_hud.show_ammo(ball.icon)


func _on_target_down() -> void:
	for target: Target in get_tree().get_nodes_in_group(&"targets"):
		if not target.is_down:
			return
	_hud.show_banner("Level clear")
```

Now fill in the new properties:

4. **The stone ball.** Open `ball_stone.tscn`, select `BallStone` and give
   it an **Icon**: New AtlasTexture, **Atlas** `assets/ui/hud_icons.png`,
   **Region** (0, 0, 16, 16). Leave **Max Impulse** at 50. Save.
5. **The glider.** In the FileSystem dock, right-click `ball_stone.tscn`,
   choose **Duplicate...** and name the copy `ball_glider.tscn`. Open it,
   rename the root `BallGlider` and set:

   | Property | Value |
   | --- | --- |
   | **Mass** | 1.5 |
   | **Gravity Scale** | 0.35 |
   | **Max Impulse** | 21 |
   | **Icon > Region** | (16, 0, 16, 16) |

   Select `Mesh` and drag `tex_ball_glider.tres` onto its **Material
   Override**. Save.
6. **The levels.** Open `level_1.tscn`, drag `scripts/level.gd` onto
   `Level1`, click **Ammo**, then **Add Element**, and drag
   `ball_stone.tscn` onto the new slot. Save. Do the same for `Level2` in
   `level_2.tscn`, with two elements: `ball_stone.tscn`, then
   `ball_glider.tscn`.
7. **The cart.** Open `cart.tscn`, select `Cart` and give its **Ammo** one
   element, `ball_stone.tscn`. That replaces the old **Ball Scene**. Save.
8. **The play scene.** Select `Play` in `play.tscn` and drag
   `levels/level_2.tscn` onto **Level Scene**. Save.

**Why it works:** mass is how hard a body is to speed up: the same impulse
moves a ball half as heavy twice as fast (v = J / m), so each ball now
carries its own **Max Impulse**. The glider, 1.5 kg at 21 N·s, leaves at
14 m/s; the stone ball leaves at 16.7 m/s. What a ball brings to a hit is
its momentum, mass times speed: 50 for the stone ball, 21 for the glider,
too little to shift a 5 kg block with more blocks pressing down on it.
**Gravity Scale** multiplies gravity for one body only. At 0.35 the glider
falls at 3.4 m/s² instead of 9.8, so thrown the same way it would stay up
almost three times as long; even with its smaller impulse it flies past the
stone ball's longest throw (about 30 m). The aim preview
already uses the ball's `gravity_scale`, so its dots follow the glider too.

**Screenshot:** ![The 3D editor with ball_glider.tscn open: the yellow glider ball in the viewport, BallGlider selected and boxed in the Scene dock, and the Inspector's Mass 1.5, Gravity Scale 0.35 and Max Impulse 21 boxed](../../docs/img/02/step-11.png)

**Checkpoint:** press **F5** and choose **New Game > Slot 1**.

1. The cup holds the grey stone ball, and its icon is at the bottom left.
   Press **E** (or **Y** on a controller): the cup and the icon switch to the
   yellow glider. Press it again to get the stone ball back.
2. With the stone ball, leave the arm at 45°. Hold **Space** until the bar
   is about three-quarters full and let go: the stone ball knocks the near
   tower's stone blocks over, and its target falls.
3. Press **E** for the glider and hold **Space** until the bar is about
   four-fifths full. The dots arc high over the near tower and come down at
   the far one. Let go: the glider floats over and knocks the far target
   down, and **Level clear** shows.

![Level 2 from behind the cart: the glider sits in the cup, its icon and "E Next ball" at the bottom left; the power bar is four-fifths full and the dots arc high over the stone tower towards the crate tower at the back of the yard](../../docs/img/02/step-11-game.png)

![The tower view of level 2 after both shots: the near tower's target lies on the grass in front of its stone blocks, the far tower's crates and target lie in a row by the brick wall, and the banner reads Level clear](../../docs/img/02/step-11-game-clear.png)

**If it goes wrong:**

- *"Out of bounds get index '0' (on base: 'Array[PackedScene]')" in
  `cart.gd`.* An **Ammo** list is empty: the cart's in `cart.tscn`, or the
  level's. Give it at least `ball_stone.tscn`.
- *"Invalid access to property or key 'ammo' on a base object of type
  'Nil'" in `play.gd`.* The level's root has no script: drag
  `scripts/level.gd` onto it.
- *The glider shoots off out of sight.* Its **Max Impulse** is still 50,
  which throws 1.5 kg at 33 m/s. Set it to 21.

**Solution:** [solutions/step-11/](solutions/step-11/)

### Step 12: Friction and bounce: level 3

**Goal:** give the rubber ball a bounce and the ice block almost no
friction, then build level 3, where the target hides in a house that only a
bank shot can reach.

**Nodes and settings:**

1. **The rubber ball.** Duplicate `ball_stone.tscn` as `ball_rubber.tscn`,
   as you made the glider in step 11. Rename the root `BallRubber` and set
   **Mass** 2, **Max Impulse** 33 and **Icon > Region** (32, 0, 16, 16).
   Drag `tex_ball_rubber.tres` onto the **Material Override** of `Mesh`.
   Then click **Physics Material Override** on `BallRubber`, choose **New
   PhysicsMaterial**, click the new material to open it, and set **Bounce**
   to 0.8. Save.
2. **The ice block.** New scene: **Other Node**, **RigidBody3D**, rename it
   `IceBlock` and set **Mass** to 2. Give it a **Physics Material
   Override**: New PhysicsMaterial, **Friction** 0.05. Add a
   **MeshInstance3D** `Mesh` (New BoxMesh, Material Override
   `tex_ice_block.tres`) and a **CollisionShape3D** `Shape` (New
   BoxShape3D). Save it as `res://scenes/ice_block.tscn`.
3. **Level 3.** New scene: **3D Scene**, rename the root `Level3`, drag
   `scripts/level.gd` onto it and give its **Ammo** three elements:
   `ball_stone.tscn`, `ball_glider.tscn` and `ball_rubber.tscn`. Build this
   tree:

   | Node | Type | Position | Box size |
   | --- | --- | --- | --- |
   | `House` | Node3D | (0, 0, −12) | |
   | `House/FrontWall` | StaticBody3D | (0, 2, 2) | (5, 4, 0.4) |
   | `House/Roof` | StaticBody3D | (0, 4.15, 0.6) | (5, 0.3, 3.2) |
   | `House/Stone` | instance of `scenes/stone_block.tscn` | (0, 0.5, 0) | |
   | `House/Ice` | instance of `scenes/ice_block.tscn` | (0, 1.5, 0) | |
   | `House/Target` | instance of `scenes/target.tscn` | (0, 2.5, 0) | |
   | `BankWall` | StaticBody3D | (0, 3, −17.5) | (8, 6, 1) |
   | `TowerCamera` | Camera3D | (11, 3.5, −13.5) | |

   Give each StaticBody3D a `Mesh` and a `Shape` with the box size, as you
   built the yard's wall in step 4: Material Override `tex_brick.tres` for
   the walls and `tex_planks.tres` for the roof. Set `TowerCamera`'s
   **Rotation** to (−10, 90, 0) and put it in the group `tower_view`. Save
   it as `res://levels/level_3.tscn`.

   ![The 3D editor with level_3.tscn open: the house's brick front wall and plank roof with the taller bank wall behind it; Ice is selected and boxed in the Scene dock, and the Inspector shows its PhysicsMaterial open with Friction 0.05 boxed](../../docs/img/02/step-12-house.png)
4. **The play scene.** Select `Play` in `play.tscn` and drag
   `levels/level_3.tscn` onto **Level Scene**. Save.

**Code:** none in this step. Bounce and friction are settings of a
PhysicsMaterial, and the physics engine applies them at every contact.

**Why it works:** when two bodies touch, the engine combines their
materials. Friction takes the lower of the two (unless one is **Rough**:
then that one's friction counts, and if both are, the higher), so ice at
0.05 on a stone block or the grass at 1 slides almost freely. Bounce adds the two, up to 1 (an **Absorbent** material
takes its bounce away instead). The grass and the walls have none, so the
rubber ball leaves every hit with 80% of its speed and climbs back to
0.8 × 0.8 = 64% of the height it fell from. The stone ball's bounce is 0:
it stops dead against the bank wall. And because the target stands on
ice, even the slowed rubber ball, after its bounce, knocks it out.

**Screenshot:** ![The 3D editor with ball_rubber.tscn open: the red and white rubber ball in the viewport, BallRubber boxed in the Scene dock, and in the Inspector the Physics Material Override opened to show Friction 1, Rough, Bounce and Absorbent, with the override and Bounce 0.8 boxed](../../docs/img/02/step-12.png)

**Checkpoint:** press **F5** and choose **New Game > Slot 1**.

1. Press **C**: from the side you see the target on the ice, on the stone
   block, under the roof and behind the front wall, with the bank wall
   behind them. Press **C** again.
2. Hold **S** (or the stick down) for about a quarter of a second: the arm
   drops from 45° to about 35°. Hold **Space** until the dots clear the
   roof and run into the bank wall about three-quarters of the way up, then
   let go. The stone ball hits the
   wall, stops dead and drops: the target stays up.
3. Press **E** twice for the red rubber ball and throw it the same way. It
   bounces off the bank wall, back under the roof, and knocks the target off
   the ice: **Level clear**.

![Level 3 from behind the cart: the red rubber ball sits in the cup and its icon is at the bottom left; the power bar is nearly full and the dots arc over the house's roof into the bank wall behind it](../../docs/img/02/step-12-game.png)

![The tower view of the house from the side after the bank shot: the target lies on the grass inside the house, the rubber ball rests on the stone block, the ice block has slid out behind it, and the banner reads Level clear](../../docs/img/02/step-12-game-clear.png)

**If it goes wrong:**

- *The rubber ball doesn't bounce.* The **Bounce** went on the wrong body:
  check that `BallRubber`'s **Physics Material Override** shows Bounce 0.8,
  not the default 0.
- *The ice block sits still when hit.* Its **Friction** is still 1: open
  `ice_block.tscn` and set it to 0.05 on the root's material.
- *The rubber ball flies over the bank wall.* Less power: the dots should
  meet the wall below its top.

**Solution:** [solutions/step-12/](solutions/step-12/)

### Step 13: Impact sounds and collision layers

**Goal:** sort the bodies onto collision layers, end the aim preview at the
first wall or block in the way, and give every hit, every fallen target and
every swing a sound.

**Nodes and settings:**

1. **Layer names.** Open **Project > Project Settings**, switch **Advanced
   Settings** on, and choose **Layer Names > 3D Physics**. Name **Layer 1**
   `scenery`, **Layer 2** `blocks`, **Layer 3** `balls` and **Layer 4**
   `cart`. Close the window.
2. **Layers and masks.** A body's **Collision > Layer** says what it is; its
   **Mask** says what it reacts to. Click the numbered squares in the
   Inspector to switch them on and off (hover over one to see its name).
   Set the root of each scene like this:

   | Scenes | Layer | Mask |
   | --- | --- | --- |
   | `crate.tscn`, `stone_block.tscn`, `ice_block.tscn`, `target.tscn` | 2 | 1, 2, 3, 4 |
   | `ball_stone.tscn`, `ball_glider.tscn`, `ball_rubber.tscn` | 3 | 1, 2, 3 |
   | `cart.tscn` | 4 | 1, 2 |

   Leave the yard's and the levels' StaticBody3D nodes as they are, on
   layer 1 with mask 1.

   ![The 3D editor with crate.tscn open: Crate is boxed in the Scene dock, and at the bottom of the Inspector the Collision Layer grid has only 2 lit, the Mask grid 1, 2, 3 and 4, both boxed](../../docs/img/02/step-13-crate.png)
3. **Sounds.** Each sound is an **AudioStreamPlayer3D**, which plays from
   where it is in the yard. Add one as a child of each scene's root, with
   **Bus** `SFX`:

   | Scene | Name | Stream |
   | --- | --- | --- |
   | `ball_stone.tscn` | `HitSound` | `assets/audio/sfx_hit_stone.wav` |
   | `ball_glider.tscn` | `HitSound` | `assets/audio/sfx_hit_wood.wav` |
   | `ball_rubber.tscn` | `HitSound` | `assets/audio/sfx_bounce.wav` |
   | `target.tscn` | `DownSound` | `assets/audio/sfx_target_down.wav` |
   | `cart.tscn` | `LaunchSound` | `assets/audio/sfx_launch.wav` |

**Code:** a ball listens for its own hits and plays its sound, louder and
higher the harder the hit. Replace `scripts/ball.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Ball
extends RigidBody3D
## A catapult ball. It waits frozen in the cup until launch() throws it, then
## says when it has come to rest or fallen out of the yard. Every hit plays
## its HitSound, louder and higher the harder the hit.

## Emitted once, after launch(), when the ball has stopped or is lost.
signal settled

## Slower than this, in metres per second, the ball counts as stopped.
const REST_SPEED := 0.5
## Below this height the ball has fallen out of the yard.
const LOST_BELOW := -5.0
## A hit that changes the ball's velocity by less than this, in metres per
## second, is too soft to hear.
const SOFT_HIT := 1.5
## A hit that changes it by this much or more plays at full volume.
const HARD_HIT := 12.0

## The impulse a full-power throw gives this ball, in newton-seconds.
@export var max_impulse := 50.0
## The ball's picture on the HUD.
@export var icon: Texture2D

var _flying := false
var _flight_time := 0.0
# The velocity before this physics step, to measure how hard a hit was.
var _last_velocity := Vector3.ZERO

@onready var _hit_sound: AudioStreamPlayer3D = $HitSound


func _ready() -> void:
	# A body reports its contacts, and so emits body_entered, only with the
	# contact monitor on and room for at least one contact.
	contact_monitor = true
	max_contacts_reported = 4
	body_entered.connect(_on_body_entered)


## Unfreezes the ball and gives it an impulse, in newton-seconds. The ball's
## speed changes at once by impulse / mass.
func launch(impulse: Vector3) -> void:
	freeze = false
	apply_central_impulse(impulse)
	_flying = true


func _physics_process(delta: float) -> void:
	_last_velocity = linear_velocity
	if not _flying:
		return
	_flight_time += delta
	# The first half second is the climb, which can be slow at the top.
	var stopped := _flight_time > 0.5 and linear_velocity.length() < REST_SPEED
	if stopped or global_position.y < LOST_BELOW:
		_flying = false
		settled.emit()


# body_entered comes after the physics step, so linear_velocity is already
# the velocity after the hit: the change since the step before is how hard
# the ball was hit.
func _on_body_entered(_body: Node) -> void:
	var change := (linear_velocity - _last_velocity).length()
	if change < SOFT_HIT:
		return
	var strength := clampf((change - SOFT_HIT) / (HARD_HIT - SOFT_HIT), 0.0, 1.0)
	_hit_sound.volume_db = linear_to_db(lerpf(0.25, 1.0, strength))
	_hit_sound.pitch_scale = lerpf(0.85, 1.15, strength)
	_hit_sound.play()
```

The target plays its sound once it counts as down. Replace
`scripts/target.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Target
extends RigidBody3D
## A target crate. It counts as knocked down once it comes to rest at least
## DROP metres below where it started, and then plays its DownSound.

## Emitted once, when the target comes to rest knocked down.
signal knocked_down

## How far below its start the target must rest to be down, in metres.
const DROP := 0.5

## Whether the target is down.
var is_down := false

var _start_height := 0.0

@onready var _down_sound: AudioStreamPlayer3D = $DownSound


func _ready() -> void:
	add_to_group(&"targets")
	_start_height = global_position.y
	sleeping_state_changed.connect(_on_sleeping_state_changed)


# The physics engine puts a body to sleep once it stops moving, and wakes it
# when something hits it. Falling asleep is the moment to judge the target.
func _on_sleeping_state_changed() -> void:
	if sleeping and not is_down and global_position.y < _start_height - DROP:
		is_down = true
		_down_sound.play()
		knocked_down.emit()
```

The cart whooshes as the arm swings, and no longer needs a collision
exception for the ball in its cup. Replace `scripts/cart.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Cart
extends CharacterBody3D
## The catapult cart. move_left and move_right roll it along the rail, and
## aim_up and aim_down tilt its arm. Holding fire charges a shot, and letting
## go throws the ball in the cup.

## Emitted when a ball leaves the cup.
signal launched(ball: Ball)
## Emitted when the thrown ball has settled, just before the next is loaded.
signal shot_over
## Emitted when a ball is put in the cup.
signal ammo_changed(ball: Ball)
## Emitted while fire is held, with the power from 0 to 1, and with 0 again
## when the ball leaves.
signal power_changed(power: float)

## How long the arm takes to swing up and throw, in seconds.
const SWING_TIME := 0.15
## How far the arm winds back at full power, in degrees.
const WIND_BACK := 30.0
## The longest a shot can last, in seconds, even if the ball never stops.
const MAX_SHOT_TIME := 6.0
## Where the ball sits, measured from the cup's centre.
const BALL_IN_CUP := Vector3(0, 0.3, 0)

## Rolling speed, in metres per second.
@export var speed := 4.0
## The arm's lowest and highest angle above level, in degrees.
@export var min_angle := 20.0
@export var max_angle := 70.0
## How fast the arm tilts, in degrees per second.
@export var aim_speed := 40.0
## The balls the cart can throw, in the order next_ammo picks them.
@export var ammo: Array[PackedScene] = []
## How long fire must be held for full power, in seconds.
@export var charge_time := 1.2

## The arm's angle above level, in degrees.
var angle := 45.0
## The power of the shot being charged, from 0 to 1.
var power := 0.0

# The ball waiting in the cup, or null while a shot is in the air.
var _ball: Ball = null
# Which of the ammo is in the cup.
var _ammo_index := 0
var _charging := false
var _swinging := false

@onready var _arm: Node3D = $Arm
@onready var _cup: Node3D = $Arm/Cup
@onready var _preview: AimPreview = $Preview
@onready var _launch_sound: AudioStreamPlayer3D = $LaunchSound


func _ready() -> void:
	_arm.rotation_degrees.x = angle
	load_ball()


## Gives the cart a level's balls and puts the first one in the cup.
func use_ammo(balls: Array[PackedScene]) -> void:
	ammo = balls
	_ammo_index = 0
	_reload()


## Puts a new ball in the cup, ready to throw. Frozen, it rides along with
## the cup and ignores gravity. Balls and the cart are on collision layers
## that don't meet, so the ball never bumps into the cart.
func load_ball() -> void:
	_ball = ammo[_ammo_index].instantiate() as Ball
	_ball.freeze = true
	_cup.add_child(_ball)
	_ball.position = BALL_IN_CUP
	ammo_changed.emit(_ball)


# Swaps the ball in the cup for the one at _ammo_index.
func _reload() -> void:
	if _ball != null:
		_ball.queue_free()
	load_ball()


func _physics_process(delta: float) -> void:
	# Along the rail only: the cart never moves up, down or forward.
	velocity = Vector3(Input.get_axis(&"move_left", &"move_right") * speed, 0.0, 0.0)
	move_and_slide()
	if _swinging:
		return
	var tilt := Input.get_axis(&"aim_down", &"aim_up")
	angle = clampf(angle + tilt * aim_speed * delta, min_angle, max_angle)
	if _ball != null:
		if Input.is_action_just_pressed(&"next_ammo") and not _charging:
			_ammo_index = (_ammo_index + 1) % ammo.size()
			_reload()
		_charge(delta)
	# Charging winds the arm back, ready to swing.
	_arm.rotation_degrees.x = angle - WIND_BACK * power


# Fills the power while fire is held, and throws when it is let go, with the
# power the bar and the preview showed.
func _charge(delta: float) -> void:
	if Input.is_action_just_pressed(&"fire"):
		_charging = true
		_preview.show()
	if not _charging:
		return
	if not Input.is_action_pressed(&"fire"):
		_charging = false
		if power > 0.0:
			_swing()
		else:
			_preview.hide()
		return
	power = minf(1.0, power + delta / charge_time)
	power_changed.emit(power)
	_preview.show_path(release_point(), launch_velocity(), _ball.gravity_scale)


## Where the ball will leave the cup: the cup's centre plus BALL_IN_CUP, with
## the arm at the aim angle.
func release_point() -> Vector3:
	var aim := Basis(Vector3.RIGHT, deg_to_rad(angle))
	return global_transform * (_arm.position + aim * (_cup.position + BALL_IN_CUP))


## The velocity the ball in the cup will leave with: impulse ÷ mass, along
## the arm at the aim angle.
func launch_velocity() -> Vector3:
	var aim := Basis(Vector3.RIGHT, deg_to_rad(angle))
	return aim * Vector3.FORWARD * power * _ball.max_impulse / _ball.mass


# One tween runs the whole shot: the arm swings up to the aim angle, lets the
# ball go, waits for the ball to settle (at most MAX_SHOT_TIME), then loads
# the next ball.
func _swing() -> void:
	_swinging = true
	_launch_sound.play()
	var swing := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	swing.tween_property(_arm, "rotation_degrees:x", angle, SWING_TIME) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	swing.tween_callback(_release)
	swing.tween_await(_ball.settled).set_timeout(MAX_SHOT_TIME)
	swing.tween_callback(_end_shot)


# The ball leaves the cup along the arm, with the charged power.
func _release() -> void:
	var ball := _ball
	_ball = null
	_swinging = false
	# Out of the cup and into the yard, where it stays after it lands.
	ball.reparent(get_parent())
	var direction := -_arm.global_basis.z
	ball.launch(direction * power * ball.max_impulse)
	power = 0.0
	power_changed.emit(power)
	launched.emit(ball)


func _end_shot() -> void:
	_preview.hide()
	shot_over.emit()
	load_ball()
```

The aim preview checks its path with rays and ends it at the first wall or
block. Replace `scripts/aim_preview.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name AimPreview
extends Node3D
## A row of dots along the path a thrown ball will take, from the cup to the
## first thing in its way, and a ring where it hits. Its Top Level is on, so
## the dots stay put in the world while the cart moves.

## How many dots to draw. The last one, the ring, is where the ball hits.
const DOTS := 20
## The height of a ball's centre when it rests on the ground: its radius.
const LAND_HEIGHT := 0.25
## How many straight pieces the path is checked in, one ray each.
const RAY_STEPS := 40
## The collision layers the path stops at: 1, scenery, and 2, blocks. Balls
## lying in the yard (3) and the cart (4) don't block it.
const STOP_MASK := 0b0011

## The mesh each dot shows.
@export var dot_mesh: Mesh
## The mesh the last dot shows, a ring the ball drops into.
@export var ring_mesh: Mesh

var _dots: Array[MeshInstance3D] = []


func _ready() -> void:
	for i in DOTS:
		var dot := MeshInstance3D.new()
		dot.mesh = ring_mesh if i == DOTS - 1 else dot_mesh
		dot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(dot)
		_dots.append(dot)


## Places the dots along p(t) = p0 + v0 t + ½ g t², the path of a ball that
## leaves p0 at velocity v0 and falls with the project's gravity times its
## gravity scale, up to the ground or the first wall or block in the way.
func show_path(p0: Vector3, v0: Vector3, gravity_scale: float) -> void:
	var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
	var down: Vector3 = ProjectSettings.get_setting("physics/3d/default_gravity_vector")
	var g := down * gravity * gravity_scale
	var end := _time_to_land(p0.y, v0.y, -g.y)
	var normal := Vector3.UP
	# Check the path in short straight pieces, and end it at the first hit.
	var space := get_world_3d().direct_space_state
	var from := p0
	for i in range(1, RAY_STEPS + 1):
		var t := end * i / RAY_STEPS
		var to := p0 + v0 * t + 0.5 * g * t * t
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, STOP_MASK))
		if not hit.is_empty():
			# The time at the hit: this piece's start, plus how far along it.
			var along := from.distance_to(hit.position) / from.distance_to(to)
			end = end * (i - 1 + along) / RAY_STEPS
			normal = hit.normal
			break
		from = to
	for i in DOTS:
		var t := end * (i + 1) / DOTS
		_dots[i].position = p0 + v0 * t + 0.5 * g * t * t
	# The ring lies flat on what the ball hits: on the grass, or against a wall.
	_dots[-1].basis = Basis(Quaternion(Vector3.UP, normal))


# When the ball comes back down to LAND_HEIGHT: the later t that solves
# y0 + vy t - ½ g t² = LAND_HEIGHT.
func _time_to_land(y0: float, vy: float, g: float) -> float:
	return (vy + sqrt(vy * vy + 2.0 * g * (y0 - LAND_HEIGHT))) / g
```

**Why it works:** two bodies touch when either one's **Mask** has the
other's **Layer**, but each one is pushed only by what its own mask lists.
The blocks list the balls, so a ball knocks a crate over; without that, the
ball would stop dead against a crate that doesn't budge. The balls and the
cart don't list each other, so they pass through each other, and the ball in
the cup needs no collision exception. The preview's rays carry their own
mask, scenery and blocks, so a ball lying in the yard can't cut the path
short. A RigidBody3D reports its contacts, and so emits `body_entered`, only
with **Contact Monitor** on; `body_entered` comes after the physics step, so
the ball compares its velocity with the step before to tell how hard it was
hit.

**Screenshot:** ![The Project Settings window with Advanced Settings on and Layer Names > 3D Physics chosen: Layer 1 scenery, Layer 2 blocks, Layer 3 balls and Layer 4 cart, each boxed](../../docs/img/02/step-13.png)

**Checkpoint:** press **F5** and choose **New Game > Slot 1**.

1. Hold **Space** and watch the ring as the bar fills. It slides along the
   grass, climbs the house's front wall, lies on its roof, then stands
   against the bank wall, and at full power lands on the grass beyond. Let
   go while it stands on the bank wall: you hear the stone ball hit the
   wall, it drops, and the target stays up.
2. Press **E** twice for the rubber ball, hold **S** for about a quarter of
   a second, and throw it as in step 12. Each bounce sounds, quieter as the
   ball slows. When the target comes to rest on the grass it plays its
   jingle, and **Level clear** shows.

To see the ring on a tower, select `Play`, drag `levels/level_1.tscn` onto
**Level Scene** for a moment and hold **Space** for about four-fifths of the
bar: the dots end on the second crate, the ring flat against its face. Set
**Level Scene** back to `level_3.tscn` afterwards.

![Level 1 from behind the cart, fire held: the dots arc up and come down onto the tower, ending in a small ring on the second crate's face](../../docs/img/02/step-13-game.png)

![The same aim in the tower view: the dots come down from the top left and end in a yellow ring standing flat against the second crate's face](../../docs/img/02/step-13-game-tower.png)

**If it goes wrong:**

- *A ball stops dead against a crate, and the crate doesn't move.* The
  crate's **Mask** doesn't have 3, balls. Check all four block scenes.
- *The ball falls through the grass.* The ball's **Mask** lost 1, scenery.
- *The cart stops at a ball lying on the rail.* That ball's **Layer** still
  has 1 lit, the default: balls belong on 3 only.
- *No sounds.* Check each player's **Stream** and that its **Bus** is SFX,
  then the SFX volume in **Options**.

**Solution:** [solutions/step-13/](solutions/step-13/)

### Step 14: Joints: level 4

**Goal:** hang a gate on a hinge and a log on a pin, then build level 4,
where the gate guards the tower and the log swings into the target.

**Nodes and settings:**

1. **Level 4.** New scene: **3D Scene**, rename the root `Level4`, drag
   `scripts/level.gd` onto it and give its **Ammo** three elements:
   `ball_stone.tscn`, `ball_glider.tscn` and `ball_rubber.tscn`. Build this
   tree:

   | Node | Type | Position | Box size |
   | --- | --- | --- | --- |
   | `HedgeLeft` | StaticBody3D | (−6.5, 2, −16) | (10, 4, 0.6) |
   | `HedgeRight` | StaticBody3D | (6.5, 2, −16) | (10, 4, 0.6) |
   | `Gate` | RigidBody3D | (0, 2, −16) | (2.8, 3.8, 0.2) |
   | `Tower` | Node3D | (0, 0, −20) | |
   | `Tower/Crate1` | instance of `scenes/crate.tscn` | (0, 0.5, 0) | |
   | `Tower/Crate2` | instance of `scenes/crate.tscn` | (0, 1.5, 0) | |
   | `Tower/Target` | instance of `scenes/target.tscn` | (0, 2.5, 0) | |
   | `Frame` | StaticBody3D | (0, 0, −19) | |
   | `Log` | RigidBody3D | (0, 2.5, −19) | |
   | `TowerCamera` | Camera3D | (−5, 8, −12) | |

   Give the hedges and the gate a `Mesh` and a `Shape` with the box size, as
   in step 4: Material Override `tex_hedge.tres` for the hedges and
   `tex_planks.tres` for the gate. Set the gate's **Mass** to 8 and
   **Angular > Damp** to 1, and give it the blocks' **Collision**: Layer 2,
   Mask 1, 2, 3 and 4 (step 13).

   `Frame` holds two posts and the beam the log hangs from. Give it three
   **MeshInstance3D** children with a New BoxMesh and `tex_bark.tres`, and
   beside each a **CollisionShape3D** with a New BoxShape3D of the same
   size, at the same position:

   | Mesh | Shape | Position | Box size |
   | --- | --- | --- | --- |
   | `PostLeft` | `PostLeftShape` | (−2.2, 3.25, 0) | (0.3, 6.5, 0.3) |
   | `PostRight` | `PostRightShape` | (2.2, 3.25, 0) | (0.3, 6.5, 0.3) |
   | `Beam` | `BeamShape` | (0, 6.5, 0) | (4.7, 0.3, 0.3) |

   Set the log's **Mass** to 4, **Linear > Damp** to 0.5 and its Collision
   like the gate's. Give it three children:

   - `Mesh`, a MeshInstance3D: New CylinderMesh with **Top Radius** and
     **Bottom Radius** 0.3 and **Height** 2.6, Material Override
     `tex_bark.tres`, **Rotation** (0, 0, 90) so it lies across the yard;
   - `Shape`, a CollisionShape3D: New CylinderShape3D, **Radius** 0.3,
     **Height** 2.6, **Rotation** (0, 0, 90);
   - `Chain`, a MeshInstance3D: New BoxMesh of size (0.08, 3.55, 0.08),
     Material Override `tex_iron.tres`, **Position** (0, 2.075, 0), from the
     log up to the beam.

   Set `TowerCamera`'s **Rotation** to (−35, −36, 0), to look down over the
   hedge, and put it in the group `tower_view`.
2. **The hinge.** Add a **HingeJoint3D** to `Level4` and name it `Hinge`.
   Set its **Position** to (1.4, 2, −16), the gate's right edge, and its
   **Rotation** to (−90, 0, 0): a hinge turns around its blue Z axis, and
   this points it straight up. Click **Node A**'s **Assign...** and pick
   `HedgeRight`, then set **Node B** to `Gate`. Under **Angular Limit**,
   switch **Enable** on and set **Upper** to 100 and **Lower** to 0.
3. **The pin.** Add a **PinJoint3D** to `Level4` and name it `Pin`. Set its
   **Position** to (0, 6.35, −19), at the top of the chain, just under the
   beam. Set **Node A** to `Frame` and **Node B** to `Log`. Save the scene
   as `res://levels/level_4.tscn`.

   ![The 3D editor's Rear Perspective view of level_4.tscn: the frame's two posts and beam, the pin's gizmo under the beam, the chain down to the log, and the log lying across in front of the target on its two crates; Pin is boxed in the Scene dock, and Node A Frame and Node B Log are boxed in the Inspector](../../docs/img/02/step-14-pin.png)
4. **The play scene.** Select `Play` in `play.tscn` and drag
   `levels/level_4.tscn` onto **Level Scene**. Save.

**Code:** none in this step. A joint is a node with settings, and the
physics engine keeps the bodies it joins together at every step.

**Why it works:** a joint ties **Node B** to **Node A** and leaves it only
some ways to move. A HingeJoint3D leaves one, a turn around its Z axis, like
a door on its hinges. The angular limits stop that turn at 0°, shut, and at
100°. Lower to Upper turns Node B clockwise, seen from the tip of the Z
axis: here from above, which swings a gate hinged on its right edge away
from the cart. A PinJoint3D holds one point, the pin, and lets the log turn
every other way, so it hangs 3.85 m below the pin and swings like a
pendulum until its Linear Damp brings it to rest. Node A is a StaticBody3D
in both, so the joints hold the gate and the log to the world, and **Exclude
Nodes From Collision** (on by default) lets the gate's edge turn right next
to the hedge it hangs on. The gate is heavy, so a ball spends most of its
speed opening it, and the next ball gets through.

**Screenshot:** ![The 3D editor with level_4.tscn open: the plank gate in the gap between the two hedges, the hinge's gizmo at its right edge and the frame behind; Hinge is boxed in the Scene dock, and the Inspector boxes Angular Limit Enable on, Upper 100 and Lower 0, Node A HedgeRight and Node B Gate](../../docs/img/02/step-14.png)

**Checkpoint:** press **F5** and choose **New Game > Slot 1**.

1. Press **C**: from above the hedge you see the shut gate, the frame with
   the log hanging on its chain, and the target on its two crates. Press
   **C** again.
2. Hold **S** for about half a second: the arm drops from 45° to about 25°.
   Hold **Space** until the bar is about five-sixths full, with the ring on
   the gate, and let go. The stone ball hits the gate, which swings open
   away from you and stays open; the target stays up.
3. Tap **W**: the arm rises a little, to about 30°. Hold **Space** again,
   a little longer, until the dots run through the open gateway and end on
   the log, and let go. The ball flies through and strikes the log, which
   swings back into the target and knocks it off the tower: **Level clear**
   on your second shot.

![Level 4 from behind the cart, fire held for the second shot: the gate stands open out of sight behind the right hedge, and the dots arc through the gateway and end in a ring on the log hanging under the frame](../../docs/img/02/step-14-game.png)

![The tower view from above the hedge after the second shot: the plank gate stands open, the log swings on its chain under the frame, the crates and the target lie on the grass behind it, and the banner reads Level clear](../../docs/img/02/step-14-game-clear.png)

**If it goes wrong:**

- *A hit doesn't open the gate; it flaps back toward the cart.* The limits
  turn it the wrong way: the hinge is on the gate's left edge, or its
  Rotation X is 90, not −90. Put it at (1.4, 2, −16) with Rotation
  (−90, 0, 0). (A gate hinged on its left edge would need Lower −100 and
  Upper 0.)
- *The gate doesn't move when a ball hits it.* Its **Mask** doesn't have 3,
  balls (step 13).
- *The log falls to the grass when the level starts.* The Pin's **Node B**
  is empty: set it to `Log`.

**Solution:** [solutions/step-14/](solutions/step-14/)

### Step 15: The cart pushes crates

**Goal:** let the cart shove a crate or block that lands on the rail out of
its way, instead of stopping dead against it.

**Nodes and settings:** none: the script adds a **Push Force** export to
the cart, 60 by default.

![The 3D editor with cart.tscn open: Cart is boxed in the Scene dock, and the Inspector lists the script's exports, Speed, Min Angle, Max Angle, Aim Speed, Ammo, Charge Time and the new Push Force 60, which is boxed](../../docs/img/02/step-15.png)

**Code:** after `move_and_slide()`, the cart pushes each body it ran into.
Replace `scripts/cart.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Cart
extends CharacterBody3D
## The catapult cart. move_left and move_right roll it along the rail, and
## aim_up and aim_down tilt its arm. Holding fire charges a shot, and letting
## go throws the ball in the cup.

## Emitted when a ball leaves the cup.
signal launched(ball: Ball)
## Emitted when the thrown ball has settled, just before the next is loaded.
signal shot_over
## Emitted when a ball is put in the cup.
signal ammo_changed(ball: Ball)
## Emitted while fire is held, with the power from 0 to 1, and with 0 again
## when the ball leaves.
signal power_changed(power: float)

## How long the arm takes to swing up and throw, in seconds.
const SWING_TIME := 0.15
## How far the arm winds back at full power, in degrees.
const WIND_BACK := 30.0
## The longest a shot can last, in seconds, even if the ball never stops.
const MAX_SHOT_TIME := 6.0
## Where the ball sits, measured from the cup's centre.
const BALL_IN_CUP := Vector3(0, 0.3, 0)

## Rolling speed, in metres per second.
@export var speed := 4.0
## The arm's lowest and highest angle above level, in degrees.
@export var min_angle := 20.0
@export var max_angle := 70.0
## How fast the arm tilts, in degrees per second.
@export var aim_speed := 40.0
## The balls the cart can throw, in the order next_ammo picks them.
@export var ammo: Array[PackedScene] = []
## How long fire must be held for full power, in seconds.
@export var charge_time := 1.2
## How hard the cart leans on a body in its way, in newtons.
@export var push_force := 60.0

## The arm's angle above level, in degrees.
var angle := 45.0
## The power of the shot being charged, from 0 to 1.
var power := 0.0

# The ball waiting in the cup, or null while a shot is in the air.
var _ball: Ball = null
# Which of the ammo is in the cup.
var _ammo_index := 0
var _charging := false
var _swinging := false

@onready var _arm: Node3D = $Arm
@onready var _cup: Node3D = $Arm/Cup
@onready var _preview: AimPreview = $Preview
@onready var _launch_sound: AudioStreamPlayer3D = $LaunchSound


func _ready() -> void:
	_arm.rotation_degrees.x = angle
	load_ball()


## Gives the cart a level's balls and puts the first one in the cup.
func use_ammo(balls: Array[PackedScene]) -> void:
	ammo = balls
	_ammo_index = 0
	_reload()


## Puts a new ball in the cup, ready to throw. Frozen, it rides along with
## the cup and ignores gravity. Balls and the cart are on collision layers
## that don't meet, so the ball never bumps into the cart.
func load_ball() -> void:
	_ball = ammo[_ammo_index].instantiate() as Ball
	_ball.freeze = true
	_cup.add_child(_ball)
	_ball.position = BALL_IN_CUP
	ammo_changed.emit(_ball)


# Swaps the ball in the cup for the one at _ammo_index.
func _reload() -> void:
	if _ball != null:
		_ball.queue_free()
	load_ball()


func _physics_process(delta: float) -> void:
	# Along the rail only: the cart never moves up, down or forward.
	velocity = Vector3(Input.get_axis(&"move_left", &"move_right") * speed, 0.0, 0.0)
	move_and_slide()
	_push_bodies(delta)
	if _swinging:
		return
	var tilt := Input.get_axis(&"aim_down", &"aim_up")
	angle = clampf(angle + tilt * aim_speed * delta, min_angle, max_angle)
	if _ball != null:
		if Input.is_action_just_pressed(&"next_ammo") and not _charging:
			_ammo_index = (_ammo_index + 1) % ammo.size()
			_reload()
		_charge(delta)
	# Charging winds the arm back, ready to swing.
	_arm.rotation_degrees.x = angle - WIND_BACK * power


# move_and_slide stops the cart at whatever is in its way and never moves it.
# So each body the cart ran into this step gets a push: push_force for one
# step, at the point where they touch, straight away from the cart.
func _push_bodies(delta: float) -> void:
	for i in get_slide_collision_count():
		var hit := get_slide_collision(i)
		var body := hit.get_collider() as RigidBody3D
		if body == null:
			continue
		var push := -hit.get_normal() * push_force * delta
		body.apply_impulse(push, hit.get_position() - body.global_position)


# Fills the power while fire is held, and throws when it is let go, with the
# power the bar and the preview showed.
func _charge(delta: float) -> void:
	if Input.is_action_just_pressed(&"fire"):
		_charging = true
		_preview.show()
	if not _charging:
		return
	if not Input.is_action_pressed(&"fire"):
		_charging = false
		if power > 0.0:
			_swing()
		else:
			_preview.hide()
		return
	power = minf(1.0, power + delta / charge_time)
	power_changed.emit(power)
	_preview.show_path(release_point(), launch_velocity(), _ball.gravity_scale)


## Where the ball will leave the cup: the cup's centre plus BALL_IN_CUP, with
## the arm at the aim angle.
func release_point() -> Vector3:
	var aim := Basis(Vector3.RIGHT, deg_to_rad(angle))
	return global_transform * (_arm.position + aim * (_cup.position + BALL_IN_CUP))


## The velocity the ball in the cup will leave with: impulse ÷ mass, along
## the arm at the aim angle.
func launch_velocity() -> Vector3:
	var aim := Basis(Vector3.RIGHT, deg_to_rad(angle))
	return aim * Vector3.FORWARD * power * _ball.max_impulse / _ball.mass


# One tween runs the whole shot: the arm swings up to the aim angle, lets the
# ball go, waits for the ball to settle (at most MAX_SHOT_TIME), then loads
# the next ball.
func _swing() -> void:
	_swinging = true
	_launch_sound.play()
	var swing := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	swing.tween_property(_arm, "rotation_degrees:x", angle, SWING_TIME) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	swing.tween_callback(_release)
	swing.tween_await(_ball.settled).set_timeout(MAX_SHOT_TIME)
	swing.tween_callback(_end_shot)


# The ball leaves the cup along the arm, with the charged power.
func _release() -> void:
	var ball := _ball
	_ball = null
	_swinging = false
	# Out of the cup and into the yard, where it stays after it lands.
	ball.reparent(get_parent())
	var direction := -_arm.global_basis.z
	ball.launch(direction * power * ball.max_impulse)
	power = 0.0
	power_changed.emit(power)
	launched.emit(ball)


func _end_shot() -> void:
	_preview.hide()
	shot_over.emit()
	load_ball()
```

**Why it works:** `move_and_slide()` moves the cart only as far as it can go
without overlapping anything, then slides it along what it hit. The cart and
the crate never press into each other, so the physics engine has no contact
to push apart, and the crate feels nothing: that is why the cart stopped
dead in step 5. After the move, `get_slide_collision_count()` says how many
things the cart touched, and `get_slide_collision(i)` gives a
KinematicCollision3D for each: the collider, the point of contact, and the
normal, which points from the collider toward the cart. `-normal` points
into the crate. A force times the step's `delta` is the impulse for that
step, and `apply_impulse()` applies it at the point of contact, given as an
offset from the body's centre. 60 N easily beats the 1 kg crate's friction
on the grass (1 × 9.8 × 1 = 9.8 N), but only just the 5 kg stone block's
(49 N), so the cart crawls behind a stone block.

**Screenshot:** ![The 3D editor with cart.tscn open: Cart is boxed in the Scene dock, and the Inspector lists the script's exports, Speed, Min Angle, Max Angle, Aim Speed, Ammo, Charge Time and the new Push Force 60, which is boxed](../../docs/img/02/step-15.png)

**Checkpoint:** open `play.tscn` and drag `scenes/crate.tscn` onto `Play`
for a moment; set its **Position** to (3, 0.5, 0), on the rail to the
cart's right. Press **F5** and choose **New Game > Slot 1**.

1. Hold **Right** (or **D**, or the left stick): the cart rolls into the
   crate and, this time, shoves it along the rail, all the way to the right
   post.
2. Close the game. In `play.tscn`, delete the crate and drag
   `scenes/stone_block.tscn` onto `Play` at the same Position. Run it again
   and hold **Right**: the stone block moves, but the cart crawls behind
   it.
3. Delete the block from `play.tscn` and save.

![The game window: the cart rolling right along the rail with a crate pressed against its right side, shoving it toward the right end post; level 4's hedge and gate are in the distance](../../docs/img/02/step-15-game.png)

**If it goes wrong:**

- *The cart still stops at the crate.* `_push_bodies(delta)` isn't called:
  it goes right after `move_and_slide()` in `_physics_process`.
- *The crate moves but the stone block doesn't.* **Push Force** is below
  the block's friction, 49 N: set it back to 60.

**Solution:** [solutions/step-15/](solutions/step-15/)

### Step 16: Five levels and the level select

**Goal:** describe every level in a LevelInfo resource, add level 5, and put
a level select between the title and the game, where the levels open in
order and show the stars they were cleared with.

**Nodes and settings:**

1. **The LevelInfo script.** In the FileSystem dock, right-click `scripts`,
   choose **Create New > Script...**, set **Inherits** to `Resource` and
   **Path** to `res://scripts/level_info.gd`, and type in its code (below).
   Save it: `class_name LevelInfo` makes it a new kind of resource.
2. **Five LevelInfo files.** Right-click `levels`, choose **Create New >
   Resource...**, search for `LevelInfo`, pick it and save it as
   `res://levels/level_1.tres`. Click it, and in the Inspector fill it in.
   Make the other four the same way:

   | File | Title | Scene | Shots | Par |
   | --- | --- | --- | --- | --- |
   | `level_1.tres` | First Shot | `levels/level_1.tscn` | 5 | 1 |
   | `level_2.tres` | Long Field | `levels/level_2.tscn` | 5 | 2 |
   | `level_3.tres` | Ice House | `levels/level_3.tscn` | 5 | 1 |
   | `level_4.tres` | The Gate | `levels/level_4.tscn` | 4 | 2 |
   | `level_5.tres` | Workshop Finale | `levels/level_5.tscn` | 4 | 3 |

   `level_5.tscn` comes next: fill in its **Scene** once it exists.
3. **Level 5.** New scene: **3D Scene**, rename the root `Level5`, drag
   `scripts/level.gd` onto it and give its **Ammo** all three balls, as in
   level 4. Build this tree:

   | Node | Type | Position | Box size |
   | --- | --- | --- | --- |
   | `RailCrate` | instance of `scenes/crate.tscn` | (2.5, 3, 0) | |
   | `HedgeLeft` | StaticBody3D | (−8.25, 2, −16) | (6.5, 4, 0.6) |
   | `HedgeRight` | StaticBody3D | (−1, 2, −16) | (2, 4, 0.6) |
   | `Gate` | RigidBody3D | (−3.5, 2, −16) | (2.8, 3.8, 0.2) |
   | `Hinge` | HingeJoint3D | (−2.1, 2, −16) | |
   | `GateTower` | Node3D | (−3.5, 0, −20) | |
   | `GateTower/Crate1` | instance of `scenes/crate.tscn` | (0, 0.5, 0) | |
   | `GateTower/Crate2` | instance of `scenes/crate.tscn` | (0, 1.5, 0) | |
   | `GateTower/Target` | instance of `scenes/target.tscn` | (0, 2.5, 0) | |
   | `IceTower` | Node3D | (4.5, 0, −14) | |
   | `IceTower/Stone` | instance of `scenes/stone_block.tscn` | (0, 0.5, 0) | |
   | `IceTower/Ice` | instance of `scenes/ice_block.tscn` | (0, 1.5, 0) | |
   | `IceTower/Target` | instance of `scenes/target.tscn` | (0, 2.5, 0) | |
   | `TowerCamera` | Camera3D | (0, 9, −6) | |

   The hedges and the gate are built as in level 4: a `Mesh` and a `Shape`
   each, hedge and plank materials, and the gate's Mass 8, Angular Damp 1
   and blocks' Collision. So is the hinge: **Rotation** (−90, 0, 0), **Node
   A** `HedgeRight`, **Node B** `Gate`, **Angular Limit** on, **Upper** 100,
   **Lower** 0. `RailCrate` starts 3 m above the rail and drops onto it when
   the level begins. Set `TowerCamera`'s **Rotation** to (−40, 0, 0) and
   put it in the group `tower_view`. Save it as
   `res://levels/level_5.tscn`.
4. **A level row.** New scene: **Other Node**, **HBoxContainer**, renamed
   `LevelRow`, with **Theme Overrides > Constants > Separation** 4. Give it:

   - a **Button** named `Button`: **Custom Minimum Size** (0, 18),
     **Horizontal** size flags **Fill** and **Expand**, **Alignment** Left;
   - an **HBoxContainer** named `Stars`, Separation 0, holding three
     **TextureRect** nodes `Star1`, `Star2` and `Star3`, **Stretch Mode**
     Keep Centered;
   - a **Label** named `Best`: **Custom Minimum Size** (44, 0).

   Attach a script at `res://scripts/level_row.gd` and type in its code
   (below). Then set the root's two new exports, each a New AtlasTexture on
   `assets/ui/hud_icons.png`: **Star Full** with **Region** (0, 16, 16, 16)
   and **Star Empty** with **Region** (16, 16, 16, 16). Save it as
   `res://scenes/level_row.tscn`.
5. **The level select.** New scene: **User Interface**, renamed
   `LevelSelect`: **Anchors Preset** Full Rect, **Theme** `ui_kit.tres`.
   Give it:

   - `Backdrop`, an instance of `scenes/backdrop.tscn`, the turning yard;
   - a **PanelContainer** named `Panel`: **Anchors Preset** Center, **Size**
     (240, 144), **Position** (40, 18);
   - in `Panel`, a **VBoxContainer** named `List`, Separation 3, holding a
     **Label** `Heading` (**Text** `Choose a level`, **Horizontal
     Alignment** Center) and a **Button** `Back` (**Text** `Back`, **Custom
     Minimum Size** (0, 18));
   - an **AudioStreamPlayer** named `MoveSound`: **Stream**
     `assets/audio/ui_move.wav`, **Bus** `SFX`.

   Attach a script at `res://scripts/level_select.gd` and save the scene as
   `res://scenes/level_select.tscn`.
6. **The title.** Open `shell/title.tscn`, select `Title` and set **Game
   Scene** to `res://scenes/level_select.tscn`. Save.

**Code:** a LevelInfo holds one level's settings, and works out its stars.
Make `scripts/level_info.gd` this:

```gdscript
# SPDX-License-Identifier: MIT
class_name LevelInfo
extends Resource
## One level's card: its title, its scene, how many shots it allows, and par,
## the shots a good player needs. One .tres file per level, in res://levels/.

## The name the level select shows.
@export var title := ""
## The level itself: a scene with a Level script on its root.
@export var scene: PackedScene
## How many shots the player has for the level.
@export_range(1, 9) var shots := 5
## The fewest shots the level can be cleared in, as far as anyone knows.
@export_range(1, 9) var par := 1


## Stars for clearing the level in a number of shots: 3 at or under par, 2 at
## par + 1, 1 for any other clear, and 0 for none (0 shots: not cleared).
func stars(shots_taken: int) -> int:
	if shots_taken <= 0:
		return 0
	if shots_taken <= par:
		return 3
	if shots_taken == par + 1:
		return 2
	return 1
```

Game reads every LevelInfo at start and remembers the level being played.
Replace `scripts/game.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## This game's levels and save data. It reads every level's LevelInfo at
## start, remembers which level is being played, and keeps in the shell's
## Saves the highest level the player has unlocked and the fewest shots each
## level was cleared in. An autoload, reached as Game.

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## Where the levels' LevelInfo files are: level_1.tres, level_2.tres and on.
const LEVEL_PATH := "res://levels/level_%d.tres"

## Every level, in order.
var levels: Array[LevelInfo] = []
## The level being played, counting from 1.
var current := 1


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: only level 1 open, and no level cleared yet.
	Saves.defaults = {"unlocked": 1, "best": {}}
	# Read level_1.tres, level_2.tres and on, until the next one is missing.
	var number := 1
	while ResourceLoader.exists(LEVEL_PATH % number):
		levels.append(ResourceLoader.load(LEVEL_PATH % number) as LevelInfo)
		number += 1


## The LevelInfo of the level being played.
func level() -> LevelInfo:
	return levels[current - 1]


## The highest level the player may play, counting from 1.
func unlocked() -> int:
	return int(Saves.state.get("unlocked", 1))


## The fewest shots a level was cleared in, or 0 if it hasn't been cleared.
func best_shots(number: int) -> int:
	var best: Dictionary = Saves.state.get("best", {})
	return int(best.get(str(number), 0))


## Records a clear: keeps the fewest shots for the level, and unlocks the
## level after it. JSON keys are text, so the level number is saved as one.
func record_clear(number: int, shots: int) -> void:
	var best: Dictionary = Saves.state.get("best", {})
	if best_shots(number) == 0 or shots < best_shots(number):
		best[str(number)] = shots
	Saves.state["best"] = best
	Saves.state["unlocked"] = maxi(unlocked(), number + 1)
```

The play scene plays `Game.current` and records each clear. Replace
`scripts/play.gd` with this, then open `play.tscn` and save it once, so the
old **Level Scene** setting goes:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The game scene. It adds the level chosen in the level select (Game.current)
## and gives the cart the level's balls, counts the shots, shows them, the
## ball in the cup and the power on the HUD, points the camera at each ball in
## flight, and once every target is down records the clear and says "Level
## clear". The camera action switches to the level's tower view and back.

var shots := 0

@onready var _cart: Cart = $Cart
@onready var _camera: FollowCamera = $Camera
@onready var _hud: Hud = $Hud


func _ready() -> void:
	print("Physics Sandbox ready: slot %d, levels unlocked: %d" % [Saves.slot, Game.unlocked()])
	var level := Game.level().scene.instantiate() as Level
	add_child(level)
	_cart.power_changed.connect(_hud.show_power)
	_cart.launched.connect(_on_launched)
	_cart.shot_over.connect(_on_shot_over)
	_cart.ammo_changed.connect(_on_ammo_changed)
	_cart.use_ammo(level.ammo)
	for target: Target in get_tree().get_nodes_in_group(&"targets"):
		target.knocked_down.connect(_on_target_down)
	_hud.show_shots(shots)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"camera"):
		_toggle_tower_view()


# The level's tower camera is in the group tower_view, so this scene finds it
# without knowing where the level keeps it.
func _toggle_tower_view() -> void:
	var tower := get_tree().get_first_node_in_group(&"tower_view") as Camera3D
	if tower == null:
		return
	if tower.current:
		_camera.make_current()
	else:
		tower.make_current()


func _on_launched(ball: Ball) -> void:
	shots += 1
	_hud.show_shots(shots)
	_camera.target = ball


func _on_shot_over() -> void:
	_camera.target = _cart


func _on_ammo_changed(ball: Ball) -> void:
	_hud.show_ammo(ball.icon)


func _on_target_down() -> void:
	for target: Target in get_tree().get_nodes_in_group(&"targets"):
		if not target.is_down:
			return
	Game.record_clear(Game.current, shots)
	_hud.show_banner("Level clear")
```

A row fills itself in from a LevelInfo and the save. Make
`scripts/level_row.gd` this:

```gdscript
# SPDX-License-Identifier: MIT
class_name LevelRow
extends HBoxContainer
## One level in the level select: a button with the level's number and title,
## its three stars, and the fewest shots it was cleared in.

## Emitted when the player picks this level.
signal chosen(number: int)

## The star shown for each star earned, and for each one not earned yet.
@export var star_full: Texture2D
@export var star_empty: Texture2D

var _number := 0

## The button that plays the level. The level select links its focus.
@onready var button: Button = $Button
@onready var _stars: HBoxContainer = $Stars
@onready var _best: Label = $Best


func _ready() -> void:
	button.pressed.connect(func() -> void: chosen.emit(_number))


## Fills the row in. best is the level's fewest shots (0: not cleared yet).
## A level that isn't open yet shows as locked, and can't take the focus.
func show_level(number: int, info: LevelInfo, best: int, open: bool) -> void:
	_number = number
	button.text = "%d  %s" % [number, info.title]
	button.disabled = not open
	button.focus_mode = Control.FOCUS_ALL if open else Control.FOCUS_NONE
	var stars := info.stars(best)
	for i in _stars.get_child_count():
		(_stars.get_child(i) as TextureRect).texture = star_full if i < stars else star_empty
	if not open:
		_best.text = "Locked"
	elif best > 0:
		_best.text = "Best %d" % best
	else:
		_best.text = ""
```

The level select makes a row per level and links the focus. Make
`scripts/level_select.gd` this:

```gdscript
# SPDX-License-Identifier: MIT
extends Control
## The level select, which New Game and Continue open: a row for every level
## in Game.levels, with the stars and fewest shots it was cleared in. Levels
## open in order, up to Game.unlocked(). Up and down move through the open
## levels and Back, wrapping round; Back, or cancel, returns to the title.

const ROW_SCENE: PackedScene = preload("res://scenes/level_row.tscn")
const PLAY_SCENE := "res://scenes/play.tscn"
const TITLE_SCENE := "res://shell/title.tscn"

@onready var _list: VBoxContainer = $Panel/List
@onready var _back: Button = $Panel/List/Back
@onready var _move_sound: AudioStreamPlayer = $MoveSound


func _ready() -> void:
	var buttons: Array[Button] = []
	for i in Game.levels.size():
		var number := i + 1
		var row := ROW_SCENE.instantiate() as LevelRow
		row.name = "Level%d" % number
		_list.add_child(row)
		_list.move_child(row, _back.get_index())
		var open := number <= Game.unlocked()
		row.show_level(number, Game.levels[i], Game.best_shots(number), open)
		row.chosen.connect(_on_level_chosen)
		if open:
			buttons.append(row.button)
	buttons.append(_back)
	_link_focus(buttons)
	_back.pressed.connect(_on_back_pressed)
	# Start on the level played last, if it's open, or on level 1.
	buttons[clampi(Game.current, 1, buttons.size() - 1) - 1].grab_focus()
	for button in buttons:
		button.focus_entered.connect(_move_sound.play)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_on_back_pressed()


# Down goes to the next button and up to the one before, round from Back to
# the first level and back again. The locked levels aren't in the list, so
# the focus never lands on them.
func _link_focus(buttons: Array[Button]) -> void:
	for i in buttons.size():
		var button := buttons[i]
		var next := buttons[(i + 1) % buttons.size()]
		var previous := buttons[i - 1]
		button.focus_neighbor_bottom = button.get_path_to(next)
		button.focus_neighbor_top = button.get_path_to(previous)
		button.focus_next = button.focus_neighbor_bottom
		button.focus_previous = button.focus_neighbor_top


func _on_level_chosen(number: int) -> void:
	Game.current = number
	get_tree().change_scene_to_file(PLAY_SCENE)


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(TITLE_SCENE)
```

**Why it works:** a script that extends Resource and has `@export`
properties is a new kind of resource: the Inspector edits it, a `.tres` file
keeps it, and `load()` gives it back with its settings. Game asks
`ResourceLoader.exists()` for `level_1.tres`, `level_2.tres` and on, and
loads each until one is missing, so a sixth level needs only a sixth file.
Game is an autoload and outlives `change_scene_to_file()`, so
`Game.current` carries the chosen level from the level select into the play
scene. A button's **focus_neighbor_bottom** and **focus_neighbor_top** are
paths to the controls that down and up go to; the level select points each
open level at the next and the one before, round through Back. A disabled
button can't be pressed but can still take the focus, so a locked row also
gets **Focus Mode** None, and the chain of neighbours leaves it out.

**Screenshot:** ![The FileSystem dock with levels/ open and level_1.tres boxed, and the Inspector showing it as a LevelInfo with Title First Shot, Scene level_1.tscn, Shots 5 and Par 1, each boxed](../../docs/img/02/step-16.png)

**Checkpoint:** press **F5** and choose **New Game > Slot 1**.

1. The level select opens over the turning yard: **1 First Shot** is
   focused, and levels 2 to 5 are grey and say **Locked**. Press **Down**:
   the focus goes to **Back**; **Down** again goes round to level 1.
2. Press **Enter** (or **A**): level 1 opens. Clear it as in step 10: hold
   **Space** for about five-sixths of the bar and let go. **Level clear**.
3. Press **Esc**, choose **Save**, then **Return to Title**. Choose
   **Continue > Slot 1**: level 1 now shows three stars and **Best 1**, and
   level 2 is open.

![The level select over the yard: a panel headed Choose a level, with 1 First Shot focused and three gold stars and Best 1 beside it, 2 Long Field open with three grey stars, 3 to 5 grey and Locked, and Back at the bottom](../../docs/img/02/step-16-game.png)

To try level 5 now, set `var current := 5` in `game.gd` for a moment, open
`play.tscn` and press **F6**: a crate drops onto the rail to the cart's
right. Press **C** for the tower view, then set `current` back to 1.

![Level 5 from behind the cart: the crate that fell sits on the rail to the cart's right; ahead are the short hedge with its plank gate on the left and the ice tower with its target on the right](../../docs/img/02/step-16-game-level5.png)

![Level 5's tower view from above: the gate between the hedges with the gate tower's target behind it, and the ice tower on its own to the right](../../docs/img/02/step-16-game-tower.png)

**If it goes wrong:**

- *The level select shows only Back.* Game found no levels: the files must
  be `res://levels/level_1.tres` to `level_5.tres`, as `LEVEL_PATH` says.
- *A LevelInfo file has no Title, Scene, Shots or Par in the Inspector.* It
  was made as a plain Resource: make it again and pick `LevelInfo` in the
  **Create New Resource** dialog.
- *New Game still opens level 1 straight away.* The title's **Game Scene**
  is still `play.tscn`: set it to `level_select.tscn`.

**Solution:** [solutions/step-16/](solutions/step-16/)

### Step 17: Clear, out of shots, best scores

**Goal:** end every level: a clear saves the slot and shows the stars with
Next, and running out of shots with a target up offers Retry, once the yard
has stopped moving.

**Nodes and settings:**

1. **The stars as a scene of their own.** The end screen will show the same
   three stars as a level row. Open `scenes/level_row.tscn`, right-click
   `Stars` and choose **Save Branch as Scene**; save it as
   `res://scenes/star_row.tscn`. `Stars` is now an instance of the new
   scene. Open `star_row.tscn`, select its root `Stars`, set **Alignment**
   to Center, and attach a script at `res://scripts/star_row.gd` (below).
   Set its two new exports as you set the row's in step 16: **Star Full** a
   New AtlasTexture on `assets/ui/hud_icons.png` with **Region** (0, 16, 16,
   16), **Star Empty** one with **Region** (16, 16, 16, 16). Save.
2. **The HUD.** Open `scenes/hud.tscn` and delete `Banner`: the end screen
   takes over its news. Set `Bar/Counts/Shots`'s **Text** to `Shots 0/5`.
   Save.
3. **The play scene.** Open `scenes/play.tscn` and add three children to
   `Play`:

   | Node | Type | Settings |
   | --- | --- | --- |
   | `EndScreen` | instance of `shell/end_screen.tscn` | |
   | `ClearSound` | AudioStreamPlayer | **Stream** `assets/audio/sfx_level_clear.wav`, **Bus** `SFX`, **Process > Mode** Always |
   | `OutOfShotsSound` | AudioStreamPlayer | **Stream** `assets/audio/sfx_out_of_shots.wav`, **Bus** `SFX`, **Process > Mode** Always |

   Save.

**Code:** a StarRow fills in its stars. Make `scripts/star_row.gd` this:

```gdscript
# SPDX-License-Identifier: MIT
class_name StarRow
extends HBoxContainer
## Three stars, filled in from the left: how well a level was cleared. Each
## level's row in the level select has one, and the end screen shows one for
## the level just cleared.

## The star shown for each star earned, and for each one not earned.
@export var star_full: Texture2D
@export var star_empty: Texture2D


## Fills in the first count stars and empties the rest.
func show_stars(count: int) -> void:
	for i in get_child_count():
		(get_child(i) as TextureRect).texture = star_full if i < count else star_empty
```

The level row now leaves its stars to its StarRow. Replace
`scripts/level_row.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name LevelRow
extends HBoxContainer
## One level in the level select: a button with the level's number and title,
## its three stars, and the fewest shots it was cleared in.

## Emitted when the player picks this level.
signal chosen(number: int)

var _number := 0

## The button that plays the level. The level select links its focus.
@onready var button: Button = $Button
@onready var _stars: StarRow = $Stars
@onready var _best: Label = $Best


func _ready() -> void:
	button.pressed.connect(func() -> void: chosen.emit(_number))


## Fills the row in. best is the level's fewest shots (0: not cleared yet).
## A level that isn't open yet shows as locked, and can't take the focus.
func show_level(number: int, info: LevelInfo, best: int, open: bool) -> void:
	_number = number
	button.text = "%d  %s" % [number, info.title]
	button.disabled = not open
	button.focus_mode = Control.FOCUS_ALL if open else Control.FOCUS_NONE
	_stars.show_stars(info.stars(best))
	if not open:
		_best.text = "Locked"
	elif best > 0:
		_best.text = "Best %d" % best
	else:
		_best.text = ""
```

The shell's end screen learns to show something of the game's own under its
message. Replace `shell/end_screen.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name EndScreen
extends CanvasLayer
## The end of a level or of the game: a heading, a message, and the way on.
## Put one in the game's scene and open it when play ends. The game pauses
## while it shows. Title goes back to the title screen. The other button is
## the game's: it says what open() is given, such as "Next" or "Retry", and
## emits next_pressed. Given "", it hides, leaving only Title. The game can
## also give it a control of its own to show under the message.

signal next_pressed

const TITLE_SCENE := "res://shell/title.tscn"

@onready var _menu: MenuButtons = $Dim/Panel/Menu
@onready var _heading: Label = $Dim/Panel/Menu/Heading
@onready var _message: Label = $Dim/Panel/Menu/Message
@onready var _next: Button = $Dim/Panel/Menu/Next
@onready var _to_title: Button = $Dim/Panel/Menu/ToTitle


func _ready() -> void:
	hide()
	_next.pressed.connect(_on_next_pressed)
	_to_title.pressed.connect(_on_to_title_pressed)


## Pauses the game and shows the screen. next_text is the other button's
## text, or "" for no other button. extra, if given, is the game's own
## control, such as a row of stars; it goes under the message.
func open(heading: String, message: String, next_text := "", extra: Control = null) -> void:
	_heading.text = heading
	_message.text = message
	_next.text = next_text
	_menu.set_button_shown(_next, next_text != "")
	if extra != null:
		_menu.add_child(extra)
		_menu.move_child(extra, _message.get_index() + 1)
	show()
	get_tree().paused = true
	_menu.focus_first()


func _on_next_pressed() -> void:
	hide()
	get_tree().paused = false
	next_pressed.emit()


func _on_to_title_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(TITLE_SCENE)
```

While the end screen shows, the pause menu must stay shut: its Resume would
set the game running behind the end screen. Replace `shell/pause_menu.gd`
with this:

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


## Pauses the game and shows the menu.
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

The HUD counts the shots against the level's limit, and loses the banner.
Replace `scripts/hud.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The heads-up display: the shots fired and allowed at the top left, the
## ball in the cup at the bottom left, and the power bar with its fire prompt
## at the bottom.

@onready var _shots: Label = $Bar/Counts/Shots
@onready var _ammo_icon: TextureRect = $Ammo/Icon
@onready var _power: TextureProgressBar = $Power


## Shows how many shots have been fired, out of the level's limit.
func show_shots(count: int, limit: int) -> void:
	_shots.text = "Shots %d/%d" % [count, limit]


## Shows the picture of the ball in the cup.
func show_ammo(icon: Texture2D) -> void:
	_ammo_icon.texture = icon


## Fills the power bar, from 0 (empty) to 1 (full).
func show_power(power: float) -> void:
	_power.value = power
```

After the last ball the cart loads no more. Replace `scripts/cart.gd` with
this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Cart
extends CharacterBody3D
## The catapult cart. move_left and move_right roll it along the rail, and
## aim_up and aim_down tilt its arm. Holding fire charges a shot, and letting
## go throws the ball in the cup.

## Emitted when a ball leaves the cup.
signal launched(ball: Ball)
## Emitted when the thrown ball has settled, just before the next is loaded.
signal shot_over
## Emitted when a ball is put in the cup.
signal ammo_changed(ball: Ball)
## Emitted while fire is held, with the power from 0 to 1, and with 0 again
## when the ball leaves.
signal power_changed(power: float)

## How long the arm takes to swing up and throw, in seconds.
const SWING_TIME := 0.15
## How far the arm winds back at full power, in degrees.
const WIND_BACK := 30.0
## The longest a shot can last, in seconds, even if the ball never stops.
const MAX_SHOT_TIME := 6.0
## Where the ball sits, measured from the cup's centre.
const BALL_IN_CUP := Vector3(0, 0.3, 0)

## Rolling speed, in metres per second.
@export var speed := 4.0
## The arm's lowest and highest angle above level, in degrees.
@export var min_angle := 20.0
@export var max_angle := 70.0
## How fast the arm tilts, in degrees per second.
@export var aim_speed := 40.0
## The balls the cart can throw, in the order next_ammo picks them.
@export var ammo: Array[PackedScene] = []
## How long fire must be held for full power, in seconds.
@export var charge_time := 1.2
## How hard the cart leans on a body in its way, in newtons.
@export var push_force := 60.0

## The arm's angle above level, in degrees.
var angle := 45.0
## The power of the shot being charged, from 0 to 1.
var power := 0.0
## Set when the last ball is thrown: after that shot the cart loads no more.
var out_of_balls := false

# The ball waiting in the cup, or null while a shot is in the air.
var _ball: Ball = null
# Which of the ammo is in the cup.
var _ammo_index := 0
var _charging := false
var _swinging := false

@onready var _arm: Node3D = $Arm
@onready var _cup: Node3D = $Arm/Cup
@onready var _preview: AimPreview = $Preview
@onready var _launch_sound: AudioStreamPlayer3D = $LaunchSound


func _ready() -> void:
	_arm.rotation_degrees.x = angle
	load_ball()


## Gives the cart a level's balls and puts the first one in the cup.
func use_ammo(balls: Array[PackedScene]) -> void:
	ammo = balls
	_ammo_index = 0
	_reload()


## Puts a new ball in the cup, ready to throw. Frozen, it rides along with
## the cup and ignores gravity. Balls and the cart are on collision layers
## that don't meet, so the ball never bumps into the cart.
func load_ball() -> void:
	_ball = ammo[_ammo_index].instantiate() as Ball
	_ball.freeze = true
	_cup.add_child(_ball)
	_ball.position = BALL_IN_CUP
	ammo_changed.emit(_ball)


# Swaps the ball in the cup for the one at _ammo_index.
func _reload() -> void:
	if _ball != null:
		_ball.queue_free()
	load_ball()


func _physics_process(delta: float) -> void:
	# Along the rail only: the cart never moves up, down or forward.
	velocity = Vector3(Input.get_axis(&"move_left", &"move_right") * speed, 0.0, 0.0)
	move_and_slide()
	_push_bodies(delta)
	if _swinging:
		return
	var tilt := Input.get_axis(&"aim_down", &"aim_up")
	angle = clampf(angle + tilt * aim_speed * delta, min_angle, max_angle)
	if _ball != null:
		if Input.is_action_just_pressed(&"next_ammo") and not _charging:
			_ammo_index = (_ammo_index + 1) % ammo.size()
			_reload()
		_charge(delta)
	# Charging winds the arm back, ready to swing.
	_arm.rotation_degrees.x = angle - WIND_BACK * power


# move_and_slide stops the cart at whatever is in its way and never moves it.
# So each body the cart ran into this step gets a push: push_force for one
# step, at the point where they touch, straight away from the cart.
func _push_bodies(delta: float) -> void:
	for i in get_slide_collision_count():
		var hit := get_slide_collision(i)
		var body := hit.get_collider() as RigidBody3D
		if body == null:
			continue
		var push := -hit.get_normal() * push_force * delta
		body.apply_impulse(push, hit.get_position() - body.global_position)


# Fills the power while fire is held, and throws when it is let go, with the
# power the bar and the preview showed.
func _charge(delta: float) -> void:
	if Input.is_action_just_pressed(&"fire"):
		_charging = true
		_preview.show()
	if not _charging:
		return
	if not Input.is_action_pressed(&"fire"):
		_charging = false
		if power > 0.0:
			_swing()
		else:
			_preview.hide()
		return
	power = minf(1.0, power + delta / charge_time)
	power_changed.emit(power)
	_preview.show_path(release_point(), launch_velocity(), _ball.gravity_scale)


## Where the ball will leave the cup: the cup's centre plus BALL_IN_CUP, with
## the arm at the aim angle.
func release_point() -> Vector3:
	var aim := Basis(Vector3.RIGHT, deg_to_rad(angle))
	return global_transform * (_arm.position + aim * (_cup.position + BALL_IN_CUP))


## The velocity the ball in the cup will leave with: impulse ÷ mass, along
## the arm at the aim angle.
func launch_velocity() -> Vector3:
	var aim := Basis(Vector3.RIGHT, deg_to_rad(angle))
	return aim * Vector3.FORWARD * power * _ball.max_impulse / _ball.mass


# One tween runs the whole shot: the arm swings up to the aim angle, lets the
# ball go, waits for the ball to settle (at most MAX_SHOT_TIME), then loads
# the next ball.
func _swing() -> void:
	_swinging = true
	_launch_sound.play()
	var swing := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	swing.tween_property(_arm, "rotation_degrees:x", angle, SWING_TIME) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	swing.tween_callback(_release)
	swing.tween_await(_ball.settled).set_timeout(MAX_SHOT_TIME)
	swing.tween_callback(_end_shot)


# The ball leaves the cup along the arm, with the charged power.
func _release() -> void:
	var ball := _ball
	_ball = null
	_swinging = false
	# Out of the cup and into the yard, where it stays after it lands.
	ball.reparent(get_parent())
	var direction := -_arm.global_basis.z
	ball.launch(direction * power * ball.max_impulse)
	power = 0.0
	power_changed.emit(power)
	launched.emit(ball)


func _end_shot() -> void:
	_preview.hide()
	shot_over.emit()
	if not out_of_balls:
		load_ball()
```

The play scene ends the level, either way. Replace `scripts/play.gd` with
this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## The game scene. It adds the level chosen in the level select (Game.current)
## and gives the cart the level's balls, counts the shots against the level's
## limit, shows them, the ball in the cup and the power on the HUD, and points
## the camera at each ball in flight. The camera action switches to the
## level's tower view and back.
##
## Once every target is down it saves the clear and opens the end screen, with
## the stars earned and Next. When the last shot is over with a target still
## up, it waits for the yard to stop moving, then opens it with Retry.

## The longest the yard may keep moving after the last shot, in seconds.
const SETTLE_TIME := 5.0
const STAR_ROW: PackedScene = preload("res://scenes/star_row.tscn")

var shots := 0

# The level being played: its scene, shot limit and par.
var _info: LevelInfo
# Set once every target is down.
var _cleared := false
# Counts down while the yard settles after the last shot; below 0 otherwise.
var _settle_left := -1.0

@onready var _cart: Cart = $Cart
@onready var _camera: FollowCamera = $Camera
@onready var _hud: Hud = $Hud
@onready var _end_screen: EndScreen = $EndScreen
@onready var _clear_sound: AudioStreamPlayer = $ClearSound
@onready var _out_of_shots_sound: AudioStreamPlayer = $OutOfShotsSound


func _ready() -> void:
	print("Physics Sandbox ready: slot %d, levels unlocked: %d" % [Saves.slot, Game.unlocked()])
	_info = Game.level()
	var level := _info.scene.instantiate() as Level
	add_child(level)
	_cart.power_changed.connect(_hud.show_power)
	_cart.launched.connect(_on_launched)
	_cart.shot_over.connect(_on_shot_over)
	_cart.ammo_changed.connect(_on_ammo_changed)
	_cart.use_ammo(level.ammo)
	for target: Target in get_tree().get_nodes_in_group(&"targets"):
		target.knocked_down.connect(_on_target_down)
	_end_screen.next_pressed.connect(_on_next_pressed)
	_hud.show_shots(shots, _info.shots)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"camera"):
		_toggle_tower_view()


# After the last shot: once every body is asleep, or SETTLE_TIME is up, a
# target still standing means the level is lost. The pause menu stops the
# count, as it stops all of the game's physics.
func _physics_process(delta: float) -> void:
	if _settle_left < 0.0:
		return
	_settle_left -= delta
	if _settle_left <= 0.0 or _all_asleep():
		_settle_left = -1.0
		_out_of_shots()


# The level's tower camera is in the group tower_view, so this scene finds it
# without knowing where the level keeps it.
func _toggle_tower_view() -> void:
	var tower := get_tree().get_first_node_in_group(&"tower_view") as Camera3D
	if tower == null:
		return
	if tower.current:
		_camera.make_current()
	else:
		tower.make_current()


func _on_launched(ball: Ball) -> void:
	shots += 1
	_hud.show_shots(shots, _info.shots)
	_camera.target = ball
	_cart.out_of_balls = shots == _info.shots


func _on_shot_over() -> void:
	_camera.target = _cart
	if shots == _info.shots and not _cleared:
		_settle_left = SETTLE_TIME


func _on_ammo_changed(ball: Ball) -> void:
	_hud.show_ammo(ball.icon)


func _on_target_down() -> void:
	for target: Target in get_tree().get_nodes_in_group(&"targets"):
		if not target.is_down:
			return
	_clear()


# Records and saves the clear, then shows the stars and the way on: Next, or
# after the last level only Title.
func _clear() -> void:
	_cleared = true
	_settle_left = -1.0
	Game.record_clear(Game.current, shots)
	Saves.save_run()
	var stars := STAR_ROW.instantiate() as StarRow
	stars.show_stars(_info.stars(shots))
	var message := "Shots %d, par %d, best %d." % [shots, _info.par, Game.best_shots(Game.current)]
	_clear_sound.play()
	if Game.current == Game.levels.size():
		_end_screen.open("Workshop complete", "Every level is clear. " + message, "", stars)
	else:
		_end_screen.open("Level clear", message, "Next", stars)


func _out_of_shots() -> void:
	_out_of_shots_sound.play()
	_end_screen.open("Out of shots", "A target is still standing.", "Retry")


# A thrown ball, a crate or a target still moving is awake; the physics
# engine puts each body to sleep once it has come to rest.
func _all_asleep() -> bool:
	for body: RigidBody3D in find_children("*", "RigidBody3D", true, false):
		if not body.sleeping:
			return false
	return true


# Next after a clear moves on a level; Retry doesn't. Either way the play
# scene starts again, and plays Game.current.
func _on_next_pressed() -> void:
	if _cleared:
		Game.current += 1
	get_tree().reload_current_scene()
```

**Why it works:** the end screen pauses the scene tree, and only nodes whose
Process Mode is Always keep running: the end screen itself and the two
sounds, while the yard, the cart and the music stop. The physics engine puts
a body to sleep once it has come to rest, so a level is lost only when every
RigidBody3D is `sleeping` and a target still stands; until then a crate still
tipping may knock the last target down, and `SETTLE_TIME` keeps a body that
never settles, such as a ball rolling away, from holding the game up.
`reload_current_scene()` builds the play scene again from its file, so Retry
and Next both start from `_ready()`, and `Game.current` says which level that
is.

**Screenshot:** ![The 3D editor with play.tscn open: EndScreen, ClearSound and OutOfShotsSound are boxed at the bottom of the Scene dock, and the Inspector shows ClearSound with Stream sfx_level_clear.wav, Bus SFX and Process Mode Always boxed](../../docs/img/02/step-17.png)

![The 2D editor with star_row.tscn open: the root Stars, an HBoxContainer with three grey stars, is boxed in the Scene dock, and the Inspector shows its StarRow exports Star Full (a gold star) and Star Empty (a grey star) and Alignment Center, each boxed](../../docs/img/02/step-17-stars.png)

**Checkpoint:** press **F5**, choose **New Game > Slot 1**, then level 1.

1. The HUD says **Shots 0/5**. Clear the level as in step 10: hold
   **Space** for about five-sixths of the bar. The end screen opens with
   **Level clear**, three gold stars and **Shots 1, par 1, best 1.**, and
   a jingle plays. Press **Enter** (or **A**) on **Next**: level 2 starts,
   at **Shots 0/5**.
2. Press **Esc** and choose **Return to Title**, without saving. Choose
   **Continue > Slot 1**: level 1 has its three stars and level 2 is open,
   because the clear saved the slot.
3. Play level 2 and tap **Space** five times, waiting for each ball to stop:
   short throws that land well before the towers. After the fifth the cup
   stays empty, and once nothing is moving the end screen says **Out of
   shots** with **Retry**, and a sadder jingle plays. Press **Esc**: the
   pause menu doesn't open. Choose **Retry**: level 2 starts again at
   **Shots 0/5**.
4. Clearing level 5 (step 16's `var current := 5` trick reaches it) shows
   **Workshop complete** with only **Title**.

![The game window: level 1 with the end screen in the middle, headed Level clear, with Shots 1, par 1, best 1., three gold stars, Next focused and Title below it; the HUD at the top left says Shots 1/5](../../docs/img/02/step-17-game.png)

![The game window: level 2 with the end screen headed Out of shots, saying A target is still standing., with Retry focused and Title below it; the HUD at the top left says Shots 5/5, and the prompt at the bottom left says E Next ball](../../docs/img/02/step-17-game-out.png)

**If it goes wrong:**

- *The end screen opens but no jingle plays.* The sound's **Process >
  Mode** is still Inherit, so the pause stops it as soon as it starts: set
  it to Always.
- *The level rows show no stars.* The StarRow's **Star Full** and **Star
  Empty** are empty: `level_row.gd` no longer has its own, so set them in
  `star_row.tscn`.
- *Out of shots never comes.* `_on_launched` must set
  `_cart.out_of_balls`, and `_on_shot_over` start the count with
  `_settle_left = SETTLE_TIME`; without either, the level waits forever.

**Solution:** [solutions/step-17/](solutions/step-17/)

### Step 18: Jolt or GodotPhysics3D

**Goal:** run a ten-crate stack and level 1 on both of Godot's 3D physics
engines, compare the numbers, and see why the tests check ranges.

**Nodes and settings:**

1. **A stack test.** New scene: **3D Scene**, renamed `StackTest`. Build
   this tree:

   | Node | Type | Settings |
   | --- | --- | --- |
   | `Yard` | instance of `scenes/yard.tscn` | |
   | `Stack` | Node3D | **Position** (0, 0, −4) |
   | `Stack/Crate1` to `Crate10` | instances of `scenes/crate.tscn` | **Position** (0, 0.5, 0), (0, 1.5, 0) and on, up to (0, 9.5, 0) |
   | `Camera` | Camera3D | **Position** (4, 6, 7), **Rotation** (−5, 20, 0), **Current** on |
   | `Hud` | CanvasLayer | |
   | `Hud/Panel` | PanelContainer | **Position** (4, 4), **Theme** `assets/ui/ui_kit.tres` |
   | `Hud/Panel/Readout` | Label | |

   Make `Crate1`, then select it and press **Ctrl+D** nine times: each copy
   is named `Crate2`, `Crate3` and on, and needs only its **Position**'s Y.
   Attach a script to `StackTest` at `res://scripts/stack_test.gd` (below)
   and save the scene as `res://scenes/stack_test.tscn`.
2. **The engine setting.** Open **Project > Project Settings**, turn on
   **Advanced Settings** and choose **Physics > 3D**: **Physics Engine** is
   **Jolt Physics**, as step 1 set it. The checkpoint changes it, and puts
   it back.

**Code:** the stack test shows the engine, how long the stack takes to fall
asleep, and where the top crate ends up. Make `scripts/stack_test.gd` this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node3D
## A test bench for the physics engine: ten crates, one on another. It shows
## which engine is running, how long the stack takes to fall asleep, and how
## high the top crate ends up. Run it under each engine and compare. Accept
## (Enter, or A) stacks the crates again.

## The top crate's height as placed: nine crates of 1 m under it, and half
## of itself.
const TOP_START := 9.5

var _time := 0.0
# How long the stack took to fall asleep, in seconds, or -1 until it has.
var _asleep_after := -1.0

@onready var _crates: Array[Node] = $Stack.get_children()
@onready var _readout: Label = $Hud/Panel/Readout


func _physics_process(delta: float) -> void:
	if _asleep_after < 0.0:
		_time += delta
		if _all_asleep():
			_asleep_after = _time
	_show()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_accept"):
		get_tree().reload_current_scene()


func _all_asleep() -> bool:
	for crate: RigidBody3D in _crates:
		if not crate.sleeping:
			return false
	return true


func _show() -> void:
	var engine: String = ProjectSettings.get_setting("physics/3d/physics_engine")
	var sleep := "Settling... %.2f s" % _time
	if _asleep_after >= 0.0:
		sleep = "All asleep after %.2f s" % _asleep_after
	var top := (_crates[-1] as Node3D).global_position.y
	_readout.text = "%s
%s
Top crate %.3f m (placed %.1f)" % [engine, sleep, top, TOP_START]
```

**Why it works:** Godot hands all 3D physics to a physics server, and
**Physics Engine** picks which: Jolt Physics, or Godot's own GodotPhysics3D.
Both read the same nodes and settings, but each solves the contacts its own
way: GodotPhysics3D lets the crates press further into one another and
takes longer to decide they have stopped. The numbers even move a little in
one engine when the same scene starts a frame later, so the lesson's tests
check ranges, such as a dropped crate resting between 0.45 and 0.55 m, never
exact values. A game reads the setting each time it starts; the editor's own
physics needs a restart.

**Screenshot:** ![The Project Settings window with Advanced Settings on and Physics > 3D selected; the row Physics Engine, set to Jolt Physics, is boxed](../../docs/img/02/step-18.png)

**Checkpoint:**

1. Open `stack_test.tscn` and press **F6**. Within a second the readout
   says **Jolt Physics**, **All asleep after 0.50 s** and **Top crate
   9.486 m (placed 9.5)**: the crates press 1.4 cm into one another, all
   told. Press **Enter** (or **A**) to stack them again: the numbers may
   move in the last digit, such as 0.52 s.
2. In **Project Settings > Physics > 3D**, set **Physics Engine** to
   **GodotPhysics3D**. A bar at the bottom says *Changed settings will be
   applied to the editor after restarting.* Click **Save & Restart**.
3. Open `stack_test.tscn` and press **F6** again: **GodotPhysics3D**,
   **All asleep after 0.85 s** and **Top crate 9.410 m**. The same stack
   sank 9 cm and took longer to settle.
4. Press **F5** and play level 1 from the level select. The step 10 shot,
   about five-sixths of the bar, still clears it on this engine too.
5. Set **Physics Engine** back to **Jolt Physics** and click **Save &
   Restart**. The rest of the lesson, and its tests, use Jolt.

![The stack test under Jolt: ten crates in a column on the grass, and the readout Jolt Physics, All asleep after 0.52 s, Top crate 9.486 m (placed 9.5)](../../docs/img/02/step-18-game.png)

![The same stack under GodotPhysics3D: the readout says GodotPhysics3D, All asleep after 0.87 s, Top crate 9.410 m (placed 9.5)](../../docs/img/02/step-18-game-godot.png)

**If it goes wrong:**

- *Under Jolt the readout keeps saying Settling..., and the top crate is
  below 9.48 m.* A crate is out of line: one placed even 0.1 m too high
  drops onto the crate below, and the knock keeps the stack swaying. Check
  every crate's **Position**: X and Z 0, Y 0.5, 1.5 and on.

**Solution:** [solutions/step-18/](solutions/step-18/)


## Part 3: a TV-ready display

Part 3 makes the game sit well on a TV. Each checkpoint was run on a laptop
screen; where it says what happens on a TV, that part has not been run on
one.

### Step 19: Fullscreen, V-Sync and frame limit

**Goal:** add V-Sync, a frame limit and a frames-per-second counter to
Options, saved with the other settings, and make fullscreen fill the screen
the window is on.

**Nodes and settings:**

1. **Three controls in Options.** Open `shell/options.tscn`. Under `Panel >
   Scroll > Menu`, add these and drag them to sit between `LargeText` and
   `Controls`:

   | Node | Type | Text |
   | --- | --- | --- |
   | `VSync` | Button | `V-Sync: On` |
   | `FrameLimit` | Button | `Frame limit: None` |
   | `ShowFps` | CheckButton | `Show FPS` |

   Save.
2. **The FPS counter.** Make a new scene: **Other Node**, **CanvasLayer**,
   rename it `FpsCounter` and set its **Layer** to 100, so it draws over
   everything. Add a **Label** child named `Label`: **Anchor Preset** Top
   Right, **Position** (256, 2), **Size** (60, 12), **Text** `60 FPS`,
   **Horizontal Alignment** Right and **Theme** `assets/ui/ui_kit.tres`.
   Save it as `res://scenes/fps_counter.tscn` and attach a script at
   `res://scripts/fps_counter.gd`.
3. Open **Project > Project Settings > Globals > Autoload**, click
   **Select Script/Scene**, pick `scenes/fps_counter.tscn` (the scene, not
   its script) and click **Open**. It joins the bottom of the list as
   `FpsCounter`, below `Game`.

**Code:** `Settings` gets three values and a signal. In `shell/settings.gd`
the new parts are the `applied` signal, the variables `vsync`, `max_fps` and
`show_fps`, their lines in `load_settings` and `save_settings`, and the end
of `apply`. The whole file:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## The player's options: volumes, the display, text size, and the keys and
## controller buttons bound to each action. They are saved in
## user://settings.cfg and applied when the game starts. An autoload: every
## scene reaches it as Settings.

## Emitted by apply(), after the options have taken effect.
signal applied

const BUSES: Array[StringName] = [&"Master", &"Music", &"SFX"]
const NORMAL_TEXT := 10
const LARGE_TEXT := 20
## The actions the player can bind again in Options > Controls, in the order
## the list shows them, each with the name the list gives it. Each game lists
## its own actions here once it has made them in the Input Map.
const REMAPPABLE: Dictionary[StringName, String] = {
	&"move_left": "Cart left",
	&"move_right": "Cart right",
	&"aim_up": "Aim up",
	&"aim_down": "Aim down",
	&"fire": "Fire",
	&"next_ammo": "Next ball",
	&"camera": "Camera",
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
## V-Sync: one of DisplayServer.VSYNC_DISABLED, VSYNC_ENABLED or
## VSYNC_ADAPTIVE.
var vsync: int = DisplayServer.VSYNC_ENABLED
## The most frames drawn in a second, or 0 for no limit.
var max_fps := 0
## Whether the frames-per-second counter shows.
var show_fps := false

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
	vsync = clampi(config.get_value("display", "vsync", vsync), DisplayServer.VSYNC_DISABLED, DisplayServer.VSYNC_ADAPTIVE)
	max_fps = maxi(config.get_value("display", "max_fps", max_fps), 0)
	show_fps = config.get_value("display", "show_fps", show_fps)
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
	config.set_value("display", "max_fps", max_fps)
	config.set_value("display", "show_fps", show_fps)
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
		# Fullscreen fills the screen the window is on now: drag the window
		# to the TV first, and the game goes fullscreen there.
		DisplayServer.window_set_current_screen(DisplayServer.window_get_current_screen())
		DisplayServer.window_set_mode(mode)
	if DisplayServer.window_get_vsync_mode() != vsync:
		DisplayServer.window_set_vsync_mode(vsync as DisplayServer.VSyncMode)
	Engine.max_fps = max_fps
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

Replace everything in `shell/options.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name OptionsScreen
extends Control
## The options screen, opened over the title or the pause menu. Each change
## applies at once, and closing the screen saves them all. Controls opens the
## list of bindings.

signal closed

## The V-Sync button's steps and their names.
const VSYNC_STEPS: Array[int] = [DisplayServer.VSYNC_ENABLED, DisplayServer.VSYNC_ADAPTIVE, DisplayServer.VSYNC_DISABLED]
const VSYNC_NAMES: Dictionary[int, String] = {
	DisplayServer.VSYNC_ENABLED: "On", DisplayServer.VSYNC_ADAPTIVE: "Adaptive", DisplayServer.VSYNC_DISABLED: "Off",
}
## The Frame limit button's steps: frames a second, or 0 for no limit.
const FPS_STEPS: Array[int] = [0, 30, 60, 120]

@onready var _menu: MenuButtons = $Panel/Scroll/Menu
@onready var _master: HSlider = $Panel/Scroll/Menu/Master
@onready var _music: HSlider = $Panel/Scroll/Menu/Music
@onready var _sfx: HSlider = $Panel/Scroll/Menu/Effects
@onready var _fullscreen: CheckButton = $Panel/Scroll/Menu/Fullscreen
@onready var _large_text: CheckButton = $Panel/Scroll/Menu/LargeText
@onready var _vsync: Button = $Panel/Scroll/Menu/VSync
@onready var _frame_limit: Button = $Panel/Scroll/Menu/FrameLimit
@onready var _show_fps: CheckButton = $Panel/Scroll/Menu/ShowFps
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
	_frame_limit.pressed.connect(_on_frame_limit_pressed)
	_show_fps.toggled.connect(_on_show_fps_toggled)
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
	_show_fps.set_pressed_no_signal(Settings.show_fps)
	_show_display()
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


# Each press moves V-Sync on to its next step, and round again.
func _on_vsync_pressed() -> void:
	var at := VSYNC_STEPS.find(Settings.vsync)
	Settings.vsync = VSYNC_STEPS[(at + 1) % VSYNC_STEPS.size()]
	Settings.apply()
	_show_display()


func _on_frame_limit_pressed() -> void:
	var at := FPS_STEPS.find(Settings.max_fps)
	Settings.max_fps = FPS_STEPS[(at + 1) % FPS_STEPS.size()]
	Settings.apply()
	_show_display()


func _on_show_fps_toggled(on: bool) -> void:
	Settings.show_fps = on
	Settings.apply()


# Writes the display buttons' texts from the settings.
func _show_display() -> void:
	_vsync.text = "V-Sync: %s" % VSYNC_NAMES.get(Settings.vsync, "On")
	_frame_limit.text = "Frame limit: %s" % ("None" if Settings.max_fps == 0 else str(Settings.max_fps))
```

And replace everything in `scripts/fps_counter.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends CanvasLayer
## The frames-per-second counter, in the top right corner of every screen
## while Options > Show FPS is on. An autoload, reached as FpsCounter.

## Seconds between two updates of the number.
const REFRESH := 0.5

var _since_refresh := 0.0

@onready var _label: Label = $Label


func _ready() -> void:
	# Keep counting while the game is paused.
	process_mode = Node.PROCESS_MODE_ALWAYS
	Settings.applied.connect(_on_settings_applied)
	_on_settings_applied()


func _process(delta: float) -> void:
	if not visible:
		return
	_since_refresh += delta
	if _since_refresh >= REFRESH:
		_since_refresh = 0.0
		_label.text = "%d FPS" % Engine.get_frames_per_second()


func _on_settings_applied() -> void:
	visible = Settings.show_fps
```

**Why it works:** V-Sync makes Godot wait for the screen before it shows a
frame, so the picture never tears, at the price of a little delay; Adaptive
waits only while the game keeps up. `Engine.max_fps` is a separate cap: with
V-Sync off, a limit of 60 stops the game drawing hundreds of frames a second
for no gain. Windowed fullscreen fills whichever screen the window is on,
and `window_set_current_screen` says so outright: drag the window to the TV
first, then switch Fullscreen on. `Settings.applied` lets anything that
depends on an option, such as the counter, follow it without Options knowing
that it exists.

**Screenshot:** ![The Options scene with VSync selected: VSync, FrameLimit and ShowFps are boxed in the Scene dock between LargeText and Controls, and the Inspector's Text, V-Sync: On, is boxed](../../docs/img/02/step-19.png)

**Checkpoint:** press **F5** and choose **Options**.

1. Move down to **Show FPS** and switch it on: a counter appears in the top
   right corner and stays there on every screen.
2. Press **V-Sync**: it steps through On, Adaptive and Off. With it Off and
   **Frame limit: None**, the counter climbs far above your screen's refresh
   rate.
3. Press **Frame limit** until it reads 30: the counter settles at 30, and
   the yard behind the menu turns less smoothly. Set it to 60.
4. Switch **Fullscreen** on: the game fills the screen the window was on.
   With a TV or second monitor, drag the window there first.
5. Close Options, quit and start again: every choice is as you left it.

![The Options screen scrolled to its display settings: Large text, V-Sync: On, Frame limit: 60 and Show FPS, switched on and in focus, with the counter in the top right corner of the screen](../../docs/img/02/step-19-game.png)

**If it goes wrong:** *the game stops when Options opens, with `Node not
found: "Panel/Scroll/Menu/VSync"`.* The three controls must be children of
`Menu`, named `VSync`, `FrameLimit` and `ShowFps` exactly.

**Solution:** [solutions/step-19/](solutions/step-19/)

### Step 20: 3D resolution scale

**Goal:** let the player draw the 3D view at half to full resolution, scaled
up smoothly or with square pixels, while the menus and the HUD stay sharp.

**Nodes and settings:**

1. Open `shell/options.tscn`. Under `Menu`, after `ShowFps`, add:

   | Node | Type | Settings |
   | --- | --- | --- |
   | `RenderScaleLabel` | Label | Text `3D scale: 100%` |
   | `RenderScale` | HSlider | Min Value 0.5, Max Value 1, Step 0.05, Value 1 |
   | `Scaling` | Button | Text `Scaling: Bilinear` |

   Save.

**Code:** in `shell/settings.gd` the new parts are `render_scale` and
`scaling_nearest`, their load and save lines, and the last lines of `apply`.
The whole file:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## The player's options: volumes, the display, text size, and the keys and
## controller buttons bound to each action. They are saved in
## user://settings.cfg and applied when the game starts. An autoload: every
## scene reaches it as Settings.

## Emitted by apply(), after the options have taken effect.
signal applied

const BUSES: Array[StringName] = [&"Master", &"Music", &"SFX"]
const NORMAL_TEXT := 10
const LARGE_TEXT := 20
## The actions the player can bind again in Options > Controls, in the order
## the list shows them, each with the name the list gives it. Each game lists
## its own actions here once it has made them in the Input Map.
const REMAPPABLE: Dictionary[StringName, String] = {
	&"move_left": "Cart left",
	&"move_right": "Cart right",
	&"aim_up": "Aim up",
	&"aim_down": "Aim down",
	&"fire": "Fire",
	&"next_ammo": "Next ball",
	&"camera": "Camera",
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
## V-Sync: one of DisplayServer.VSYNC_DISABLED, VSYNC_ENABLED or
## VSYNC_ADAPTIVE.
var vsync: int = DisplayServer.VSYNC_ENABLED
## The most frames drawn in a second, or 0 for no limit.
var max_fps := 0
## Whether the frames-per-second counter shows.
var show_fps := false
## How much of the window's resolution the 3D view is drawn at, from 0.5 to
## 1.0, and whether it is scaled up with square pixels (Nearest) or
## smoothly (Bilinear).
var render_scale := 1.0
var scaling_nearest := false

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
	vsync = clampi(config.get_value("display", "vsync", vsync), DisplayServer.VSYNC_DISABLED, DisplayServer.VSYNC_ADAPTIVE)
	max_fps = maxi(config.get_value("display", "max_fps", max_fps), 0)
	show_fps = config.get_value("display", "show_fps", show_fps)
	render_scale = clampf(config.get_value("display", "render_scale", render_scale), 0.5, 1.0)
	scaling_nearest = config.get_value("display", "scaling_nearest", scaling_nearest)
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
	config.set_value("display", "max_fps", max_fps)
	config.set_value("display", "show_fps", show_fps)
	config.set_value("display", "render_scale", render_scale)
	config.set_value("display", "scaling_nearest", scaling_nearest)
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
		# Fullscreen fills the screen the window is on now: drag the window
		# to the TV first, and the game goes fullscreen there.
		DisplayServer.window_set_current_screen(DisplayServer.window_get_current_screen())
		DisplayServer.window_set_mode(mode)
	if DisplayServer.window_get_vsync_mode() != vsync:
		DisplayServer.window_set_vsync_mode(vsync as DisplayServer.VSyncMode)
	Engine.max_fps = max_fps
	# Only the 3D view is drawn smaller and scaled up; menus and the HUD are
	# 2D and stay at the window's own resolution.
	var view := get_tree().root
	view.scaling_3d_scale = render_scale
	view.scaling_3d_mode = Viewport.SCALING_3D_MODE_NEAREST if scaling_nearest else Viewport.SCALING_3D_MODE_BILINEAR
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

And replace everything in `shell/options.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name OptionsScreen
extends Control
## The options screen, opened over the title or the pause menu. Each change
## applies at once, and closing the screen saves them all. Controls opens the
## list of bindings.

signal closed

## The V-Sync button's steps and their names.
const VSYNC_STEPS: Array[int] = [DisplayServer.VSYNC_ENABLED, DisplayServer.VSYNC_ADAPTIVE, DisplayServer.VSYNC_DISABLED]
const VSYNC_NAMES: Dictionary[int, String] = {
	DisplayServer.VSYNC_ENABLED: "On", DisplayServer.VSYNC_ADAPTIVE: "Adaptive", DisplayServer.VSYNC_DISABLED: "Off",
}
## The Frame limit button's steps: frames a second, or 0 for no limit.
const FPS_STEPS: Array[int] = [0, 30, 60, 120]

@onready var _menu: MenuButtons = $Panel/Scroll/Menu
@onready var _master: HSlider = $Panel/Scroll/Menu/Master
@onready var _music: HSlider = $Panel/Scroll/Menu/Music
@onready var _sfx: HSlider = $Panel/Scroll/Menu/Effects
@onready var _fullscreen: CheckButton = $Panel/Scroll/Menu/Fullscreen
@onready var _large_text: CheckButton = $Panel/Scroll/Menu/LargeText
@onready var _vsync: Button = $Panel/Scroll/Menu/VSync
@onready var _frame_limit: Button = $Panel/Scroll/Menu/FrameLimit
@onready var _show_fps: CheckButton = $Panel/Scroll/Menu/ShowFps
@onready var _render_scale_label: Label = $Panel/Scroll/Menu/RenderScaleLabel
@onready var _render_scale: HSlider = $Panel/Scroll/Menu/RenderScale
@onready var _scaling: Button = $Panel/Scroll/Menu/Scaling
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
	_frame_limit.pressed.connect(_on_frame_limit_pressed)
	_show_fps.toggled.connect(_on_show_fps_toggled)
	_render_scale.value_changed.connect(_on_render_scale_changed)
	_scaling.pressed.connect(_on_scaling_pressed)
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
	_show_fps.set_pressed_no_signal(Settings.show_fps)
	_render_scale.set_value_no_signal(Settings.render_scale)
	_show_display()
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


# Each press moves V-Sync on to its next step, and round again.
func _on_vsync_pressed() -> void:
	var at := VSYNC_STEPS.find(Settings.vsync)
	Settings.vsync = VSYNC_STEPS[(at + 1) % VSYNC_STEPS.size()]
	Settings.apply()
	_show_display()


func _on_frame_limit_pressed() -> void:
	var at := FPS_STEPS.find(Settings.max_fps)
	Settings.max_fps = FPS_STEPS[(at + 1) % FPS_STEPS.size()]
	Settings.apply()
	_show_display()


func _on_show_fps_toggled(on: bool) -> void:
	Settings.show_fps = on
	Settings.apply()


func _on_render_scale_changed(value: float) -> void:
	Settings.render_scale = value
	Settings.apply()
	_show_display()


func _on_scaling_pressed() -> void:
	Settings.scaling_nearest = not Settings.scaling_nearest
	Settings.apply()
	_show_display()


# Writes the display buttons' texts from the settings.
func _show_display() -> void:
	_vsync.text = "V-Sync: %s" % VSYNC_NAMES.get(Settings.vsync, "On")
	_frame_limit.text = "Frame limit: %s" % ("None" if Settings.max_fps == 0 else str(Settings.max_fps))
	_render_scale_label.text = "3D scale: %d%%" % roundi(Settings.render_scale * 100.0)
	_scaling.text = "Scaling: %s" % ("Nearest" if Settings.scaling_nearest else "Bilinear")
```

**Why it works:** `scaling_3d_scale` makes a viewport draw its 3D picture
smaller and stretch it to fit: at 0.5 it draws a quarter of the pixels, which
is the cheapest way to raise the frame rate on a weak machine. Bilinear
scaling blends neighbouring pixels, so the picture goes soft; Nearest, new in
Godot 4.7, repeats them, so it goes blocky, which suits pixel-art textures.
Only 3D is scaled. The menus and the HUD are 2D: they are drawn at the
window's resolution on top, and stay sharp at any setting.

**Screenshot:** ![The Options scene with RenderScale selected: RenderScaleLabel, RenderScale and Scaling are boxed in the Scene dock, and the Inspector's Min Value 0.5, Max Value 1 and Step 0.05 are boxed](../../docs/img/02/step-20.png)

**Checkpoint:** press **F5**, start level 1, pause and open **Options**.

1. Move the **3D scale** slider down to 50%: the yard behind the menu goes
   soft, and the menu's own text doesn't change.
2. Press **Scaling** so it reads **Nearest**: the yard turns blocky, with
   square pixels twice the size.
3. With **Show FPS** on and V-Sync off, the counter is higher at 50% than at
   100%.
4. Set the scale back to 100%.

![Level 1 at a 3D scale of 50% with Nearest scaling: the cart, the crates and the wall are blocky, and the HUD's Shots panel and prompts are as sharp as before](../../docs/img/02/step-20-game.png)

![The same view with Bilinear scaling: the 3D picture is soft, and the HUD is still sharp](../../docs/img/02/step-20-game-bilinear.png)

**If it goes wrong:** *the slider moves but the yard looks the same.* Check
the end of `apply` in `shell/settings.gd`: it must set both
`scaling_3d_scale` and `scaling_3d_mode` on `get_tree().root`.

**Solution:** [solutions/step-20/](solutions/step-20/)

### Step 21: TV safe area

**Goal:** add a Screen margin option with corner brackets to set it by, and
keep the HUD and the tall menus inside the margin.

**Nodes and settings:**

1. **Two scripts.** Make `res://scripts/safe_area.gd` and
   `res://scripts/margin_guide.gd`, both with **Inherits** `Control`, and
   put the code below in each.
2. **The HUD.** Open `hud.tscn`. Add a **Control** child of `Hud` named
   `Safe`: **Anchor Preset** Full Rect, **Mouse > Filter** Ignore, and drag
   `scripts/safe_area.gd` onto it. Then drag `Bar`, `Power`, `FireHint`,
   `CameraHint` and `Ammo` onto `Safe`, so all five are its children. Save.
3. **The margin in Options.** Open `shell/options.tscn`.
   - Under `Menu`, after `Scaling`, add a **Label** named
     `ScreenMarginLabel` with **Text** `Screen margin: 0%`, and an
     **HSlider** named `ScreenMargin` with **Max Value** 0.1 and **Step**
     0.01.
   - Add a **Control** child of `Options` named `MarginGuide`, the last
     child: **Anchor Preset** Full Rect, **Mouse > Filter** Ignore,
     **Visible** off, and drag `scripts/margin_guide.gd` onto it.
   - Drag `scripts/safe_area.gd` onto `Panel`.

   Save.
4. **Three more controls to keep in.** Drag `scripts/safe_area.gd` onto
   `Panel` in `shell/controls.tscn`, onto `Logo` in `shell/title.tscn` and
   onto `Row` in `shell/toast.tscn`. Save each.

**Code:** replace everything in `scripts/safe_area.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name SafeArea
extends Control
## Keeps the control it is attached to inside the screen's safe area: the
## screen less the margin set in Options > Screen margin. A control that is
## only out of place is moved in; one that is too big is shrunk, and if it
## holds a ScrollContainer, the list inside scrolls in the room that is
## left. Some TVs cut off the edges of the picture, and this keeps the HUD
## and the menus clear of them.

# The control with no margin, as the scene lays it out: its rectangle on
# the screen and its four offsets.
var _home := Rect2()
var _home_offsets := PackedFloat32Array()
# The first ScrollContainer inside, if any, with its own smallest size and
# whether it scrolled sideways.
var _scroll: ScrollContainer = null
var _scroll_home := Vector2.ZERO
var _scroll_sideways := ScrollContainer.SCROLL_MODE_DISABLED


func _ready() -> void:
	Settings.applied.connect(fit)
	# The scene's layout is finished once this frame's nodes are all ready.
	_remember.call_deferred()


func _remember() -> void:
	_home = get_global_rect()
	_home_offsets = [offset_left, offset_top, offset_right, offset_bottom]
	var scrolls := find_children("*", "ScrollContainer", true, false)
	if not scrolls.is_empty():
		_scroll = scrolls[0] as ScrollContainer
		_scroll_home = _scroll.custom_minimum_size
		_scroll_sideways = _scroll.horizontal_scroll_mode
	fit()


## The part of the screen inside the margin.
static func safe_rect(screen: Vector2, margin: float) -> Rect2:
	var edge := (screen * margin).round()
	return Rect2(edge, screen - edge * 2.0)


## Puts the control inside the safe area, starting from where the scene
## laid it out.
func fit() -> void:
	if _home_offsets.is_empty():
		return
	var safe := safe_rect(get_viewport_rect().size, Settings.screen_margin)
	var fitted := Rect2(_home.position, _home.size.min(safe.size))
	fitted.position = fitted.position.clamp(safe.position, safe.end - fitted.size)
	if _scroll != null:
		# The list gives up what the control loses, and scrolls sideways
		# too if it lost width.
		var lost := _home.size - fitted.size
		_scroll.custom_minimum_size = (_scroll_home - lost).max(Vector2.ZERO)
		_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO if lost.x > 0.0 else _scroll_sideways
	# Offsets are measured from the anchors, which don't move: shift each
	# edge by as much as it moved.
	offset_left = _home_offsets[0] + fitted.position.x - _home.position.x
	offset_top = _home_offsets[1] + fitted.position.y - _home.position.y
	offset_right = _home_offsets[2] + fitted.end.x - _home.end.x
	offset_bottom = _home_offsets[3] + fitted.end.y - _home.end.y
```

Replace everything in `scripts/margin_guide.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Control
## The calibration picture for Options > Screen margin: a bracket in each
## corner of the safe area. The player raises the margin until all four
## brackets are fully on their screen.

## A bracket's arm length and thickness, in pixels.
const ARM := 12.0
const THICK := 2.0
const COLOUR := Color("fcf178")


func _ready() -> void:
	Settings.applied.connect(queue_redraw)


func _draw() -> void:
	var safe := SafeArea.safe_rect(size, Settings.screen_margin)
	# Each corner, and the way its two arms point.
	var corners: Array[Array] = [
		[safe.position, Vector2(1, 1)],
		[Vector2(safe.end.x, safe.position.y), Vector2(-1, 1)],
		[Vector2(safe.position.x, safe.end.y), Vector2(1, -1)],
		[safe.end, Vector2(-1, -1)],
	]
	for corner in corners:
		var at: Vector2 = corner[0]
		var way: Vector2 = corner[1]
		draw_rect(Rect2(at, Vector2(ARM * way.x, THICK * way.y)).abs(), COLOUR)
		draw_rect(Rect2(at, Vector2(THICK * way.x, ARM * way.y)).abs(), COLOUR)
```

In `shell/settings.gd` the new parts are `screen_margin` and its load and
save lines. The whole file:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## The player's options: volumes, the display, text size, and the keys and
## controller buttons bound to each action. They are saved in
## user://settings.cfg and applied when the game starts. An autoload: every
## scene reaches it as Settings.

## Emitted by apply(), after the options have taken effect.
signal applied

const BUSES: Array[StringName] = [&"Master", &"Music", &"SFX"]
const NORMAL_TEXT := 10
const LARGE_TEXT := 20
## The actions the player can bind again in Options > Controls, in the order
## the list shows them, each with the name the list gives it. Each game lists
## its own actions here once it has made them in the Input Map.
const REMAPPABLE: Dictionary[StringName, String] = {
	&"move_left": "Cart left",
	&"move_right": "Cart right",
	&"aim_up": "Aim up",
	&"aim_down": "Aim down",
	&"fire": "Fire",
	&"next_ammo": "Next ball",
	&"camera": "Camera",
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
## V-Sync: one of DisplayServer.VSYNC_DISABLED, VSYNC_ENABLED or
## VSYNC_ADAPTIVE.
var vsync: int = DisplayServer.VSYNC_ENABLED
## The most frames drawn in a second, or 0 for no limit.
var max_fps := 0
## Whether the frames-per-second counter shows.
var show_fps := false
## How much of the window's resolution the 3D view is drawn at, from 0.5 to
## 1.0, and whether it is scaled up with square pixels (Nearest) or
## smoothly (Bilinear).
var render_scale := 1.0
var scaling_nearest := false
## The part of the screen's width and height kept clear at each edge, from
## 0.0 to 0.1: 0.05 keeps 5% clear all round.
var screen_margin := 0.0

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
	vsync = clampi(config.get_value("display", "vsync", vsync), DisplayServer.VSYNC_DISABLED, DisplayServer.VSYNC_ADAPTIVE)
	max_fps = maxi(config.get_value("display", "max_fps", max_fps), 0)
	show_fps = config.get_value("display", "show_fps", show_fps)
	render_scale = clampf(config.get_value("display", "render_scale", render_scale), 0.5, 1.0)
	scaling_nearest = config.get_value("display", "scaling_nearest", scaling_nearest)
	screen_margin = clampf(config.get_value("display", "screen_margin", screen_margin), 0.0, 0.1)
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
	config.set_value("display", "max_fps", max_fps)
	config.set_value("display", "show_fps", show_fps)
	config.set_value("display", "render_scale", render_scale)
	config.set_value("display", "scaling_nearest", scaling_nearest)
	config.set_value("display", "screen_margin", screen_margin)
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
		# Fullscreen fills the screen the window is on now: drag the window
		# to the TV first, and the game goes fullscreen there.
		DisplayServer.window_set_current_screen(DisplayServer.window_get_current_screen())
		DisplayServer.window_set_mode(mode)
	if DisplayServer.window_get_vsync_mode() != vsync:
		DisplayServer.window_set_vsync_mode(vsync as DisplayServer.VSyncMode)
	Engine.max_fps = max_fps
	# Only the 3D view is drawn smaller and scaled up; menus and the HUD are
	# 2D and stay at the window's own resolution.
	var view := get_tree().root
	view.scaling_3d_scale = render_scale
	view.scaling_3d_mode = Viewport.SCALING_3D_MODE_NEAREST if scaling_nearest else Viewport.SCALING_3D_MODE_BILINEAR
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

Replace everything in `shell/options.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name OptionsScreen
extends Control
## The options screen, opened over the title or the pause menu. Each change
## applies at once, and closing the screen saves them all. Controls opens the
## list of bindings.

signal closed

## The V-Sync button's steps and their names.
const VSYNC_STEPS: Array[int] = [DisplayServer.VSYNC_ENABLED, DisplayServer.VSYNC_ADAPTIVE, DisplayServer.VSYNC_DISABLED]
const VSYNC_NAMES: Dictionary[int, String] = {
	DisplayServer.VSYNC_ENABLED: "On", DisplayServer.VSYNC_ADAPTIVE: "Adaptive", DisplayServer.VSYNC_DISABLED: "Off",
}
## The Frame limit button's steps: frames a second, or 0 for no limit.
const FPS_STEPS: Array[int] = [0, 30, 60, 120]

@onready var _menu: MenuButtons = $Panel/Scroll/Menu
@onready var _master: HSlider = $Panel/Scroll/Menu/Master
@onready var _music: HSlider = $Panel/Scroll/Menu/Music
@onready var _sfx: HSlider = $Panel/Scroll/Menu/Effects
@onready var _fullscreen: CheckButton = $Panel/Scroll/Menu/Fullscreen
@onready var _large_text: CheckButton = $Panel/Scroll/Menu/LargeText
@onready var _vsync: Button = $Panel/Scroll/Menu/VSync
@onready var _frame_limit: Button = $Panel/Scroll/Menu/FrameLimit
@onready var _show_fps: CheckButton = $Panel/Scroll/Menu/ShowFps
@onready var _render_scale_label: Label = $Panel/Scroll/Menu/RenderScaleLabel
@onready var _render_scale: HSlider = $Panel/Scroll/Menu/RenderScale
@onready var _scaling: Button = $Panel/Scroll/Menu/Scaling
@onready var _margin_label: Label = $Panel/Scroll/Menu/ScreenMarginLabel
@onready var _margin: HSlider = $Panel/Scroll/Menu/ScreenMargin
@onready var _margin_guide: Control = $MarginGuide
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
	_frame_limit.pressed.connect(_on_frame_limit_pressed)
	_show_fps.toggled.connect(_on_show_fps_toggled)
	_render_scale.value_changed.connect(_on_render_scale_changed)
	_scaling.pressed.connect(_on_scaling_pressed)
	_margin.value_changed.connect(_on_margin_changed)
	# The corner brackets show while the margin's slider has the focus.
	_margin.focus_entered.connect(_margin_guide.show)
	_margin.focus_exited.connect(_margin_guide.hide)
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
	_show_fps.set_pressed_no_signal(Settings.show_fps)
	_render_scale.set_value_no_signal(Settings.render_scale)
	_margin.set_value_no_signal(Settings.screen_margin)
	_margin_guide.hide()
	_show_display()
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


# Each press moves V-Sync on to its next step, and round again.
func _on_vsync_pressed() -> void:
	var at := VSYNC_STEPS.find(Settings.vsync)
	Settings.vsync = VSYNC_STEPS[(at + 1) % VSYNC_STEPS.size()]
	Settings.apply()
	_show_display()


func _on_frame_limit_pressed() -> void:
	var at := FPS_STEPS.find(Settings.max_fps)
	Settings.max_fps = FPS_STEPS[(at + 1) % FPS_STEPS.size()]
	Settings.apply()
	_show_display()


func _on_show_fps_toggled(on: bool) -> void:
	Settings.show_fps = on
	Settings.apply()


func _on_render_scale_changed(value: float) -> void:
	Settings.render_scale = value
	Settings.apply()
	_show_display()


func _on_scaling_pressed() -> void:
	Settings.scaling_nearest = not Settings.scaling_nearest
	Settings.apply()
	_show_display()


func _on_margin_changed(value: float) -> void:
	Settings.screen_margin = value
	Settings.apply()
	_show_display()


# Writes the display buttons' texts from the settings.
func _show_display() -> void:
	_vsync.text = "V-Sync: %s" % VSYNC_NAMES.get(Settings.vsync, "On")
	_frame_limit.text = "Frame limit: %s" % ("None" if Settings.max_fps == 0 else str(Settings.max_fps))
	_render_scale_label.text = "3D scale: %d%%" % roundi(Settings.render_scale * 100.0)
	_scaling.text = "Scaling: %s" % ("Nearest" if Settings.scaling_nearest else "Bilinear")
	_margin_label.text = "Screen margin: %d%%" % roundi(Settings.screen_margin * 100.0)
```

The HUD's nodes have moved under `Safe`. Replace everything in
`scripts/hud.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The heads-up display: the shots fired and allowed at the top left, the
## ball in the cup at the bottom left, and the power bar with its fire prompt
## at the bottom.

@onready var _shots: Label = $Safe/Bar/Counts/Shots
@onready var _ammo_icon: TextureRect = $Safe/Ammo/Icon
@onready var _power: TextureProgressBar = $Safe/Power


## Shows how many shots have been fired, out of the level's limit.
func show_shots(count: int, limit: int) -> void:
	_shots.text = "Shots %d/%d" % [count, limit]


## Shows the picture of the ball in the cup.
func show_ammo(icon: Texture2D) -> void:
	_ammo_icon.texture = icon


## Fills the power bar, from 0 (empty) to 1 (full).
func show_power(power: float) -> void:
	_power.value = power
```

**Why it works:** many TVs show a little less than the whole picture, and a
PC can't ask a TV how much: `DisplayServer.get_display_safe_area` reports
the desktop's usable area, not the TV's. So the player sets it by eye: the
brackets mark the corners of the safe area, and the margin is right when all
four are fully on screen. `SafeArea` is one script for every case. On the
HUD's `Safe` it shrinks a full-screen control, and the HUD's pieces, anchored
to its corners and edges, move in with it. On a menu's panel it moves or
shrinks the panel; a panel with a ScrollContainer gives the list less room,
and the list scrolls. Menus that already fit inside a 10% margin need
nothing.

**Screenshot:** ![The HUD scene with Safe selected: Safe and its children Bar, Power, FireHint, CameraHint and Ammo are boxed in the Scene dock, and the Inspector's Script, safe_area.gd, is boxed](../../docs/img/02/step-21.png)

**Checkpoint:** press **F5** and choose **Options**.

1. Move down to the **Screen margin** slider: a yellow bracket appears in
   each corner of the screen.
2. Move the slider right: the brackets move in, the label counts up to 10%,
   and the Options panel gets shorter as the margin grows. On a TV, stop
   when all four brackets are fully visible.
3. Move the focus off the slider: the brackets go.
4. Leave the margin at 10% and start level 1: the Shots panel, the ball's
   icon, the power bar and the prompts all sit well in from the edges.
5. Set the margin back to what suits your screen: on a monitor, 0%.

![The Options screen with the Screen margin slider in focus at 8%: a yellow bracket in each corner of the screen, a little way in from the edge](../../docs/img/02/step-21-game.png)

![Level 1 with a 10% screen margin: the Shots panel, the tower-view prompt, the ball's icon and the power bar all sit a tenth of the screen in from its edges](../../docs/img/02/step-21-game-hud.png)

**If it goes wrong:** *the game stops in `hud.gd` with `Node not found:
"Bar/Counts/Shots"`.* `scripts/hud.gd` still has the old paths: its three
`@onready` lines must start with `$Safe/`.

**Solution:** [solutions/step-21/](solutions/step-21/)

## Wrap-up

### Step 22: How the textures and sounds were made

**Goal:** rebuild the lesson's textures and sounds from their sources, and
learn where to change one. This step is optional: nothing in your project
changes, and you can keep the files you copied in at step 2.

**Nodes and settings:** none in your project. This step runs in the course
folder, the one that holds the course's `tools/` folder and this lesson's
`source/` folder. The public copy of the course has neither, because the art
and sounds aren't released for reuse. If your copy has no `source/` folder,
read on to see how they were made, then go on to step 23.

The sources, in `source/` beside this README:

| File | What it is | What it makes |
| --- | --- | --- |
| `art/textures.lua` | A Lua script that Aseprite runs | The fourteen 32 × 32 textures, and a note for each saying how its material is set up |
| `art/hud.lua`, `art/title_logo.lua` | The same | The HUD icons and the title |
| `art/course_ui.lua` | The same | Copies the course's font, menu kit and button prompts into `assets/ui/` |
| `audio/*.bfxr` | Bfxr sound settings, as bfxr.net saves them | The ten sound effects |
| `audio/music_workshop.ceol` | A Boscaceoil Blue song | The workshop music |

Each texture is drawn to tile: its left edge meets its right, and its top
meets its bottom, so a wall of any size shows no seams. A texture covers one
metre, at 32 pixels per metre, and its material uses Nearest filtering and
triplanar mapping, as you set up by hand for the crate in step 4.

To run the builds you need Git Bash, Aseprite (1.2.15 or later), the Godot
4.7.2 console build (`Godot_v4.7.2-stable_win64_console.exe`), Node.js with
the Bfxr2 library, and Boscaceoil Blue 3.1.2. Copy
`tools/local.env.example` to `tools/local.env` and put the path to each one
in it; the course's own `README.md` lists them.

**Code:** none. This step runs the course's two build scripts.

**Why it works:** `tools/build_art.sh` runs each script in `source/art/`
with Aseprite's `-b` (batch) option, which draws and saves without opening a
window. Then Godot runs headless: `make_resources` writes a
StandardMaterial3D beside each texture and the menu Theme, and `starter/` is
filled again. `tools/build_audio.sh` plays each `.bfxr` through the Bfxr2
library under Node, the same sound bfxr.net would export. Boscaceoil Blue
exports the song, which is then cut to exactly one loop, and Godot sets its
**Loop Mode** to Forward, as you did by hand in step 2. The scripts make the
same files every time, so a rebuild with nothing changed writes every file
again byte for byte the same.

**Screenshot:** ![The Godot editor with tex_crate.png selected and boxed in the FileSystem dock; the Inspector previews the texture: a square of wooden planks in a frame](../../docs/img/02/step-22.png)

**Checkpoint:** open Git Bash in the course folder.

- Run `bash tools/build_art.sh projects/02-physics-sandbox`. It prints one
  line per script, such as
  `== art: projects/02-physics-sandbox/source/art/textures.lua`, then
  `art ok (18 sheets)`, `make_resources: wrote 15 resource(s)` and `starter built (74 files)`, and ends with
  `manifest updated (65 files)`.
- Run `bash tools/build_audio.sh projects/02-physics-sandbox`. It prints a
  `rendered` line for each of the ten sounds, each with `peak -6.0 dBFS`,
  then `exported` for `music_workshop.wav` with
  `8 bars, 940800 frames, 0 clipped`.
- Run `git status projects/02-physics-sandbox`: no file in `assets/` or
  `starter/` is listed. Both builds wrote them all again, and nothing
  changed.
- In your own project, click `assets/art/tex_crate.png` in the FileSystem
  dock: the Inspector shows the texture `textures.lua` drew, as in the
  screenshot.

**To change a picture or a sound,** change its source, never the file in
`assets/`: the next build would draw over it.

- **Art:** edit the Lua script, for example a colour or a pixel map, and run
  `build_art.sh` again.
- **A sound:** open its `.bfxr` file at bfxr.net, change it, save it over
  the old file, and run `build_audio.sh` again.
- **The song:** open `music_workshop.ceol` in Boscaceoil Blue, change it,
  save, and run `build_audio.sh` again.

Then copy the files that changed from
`projects/02-physics-sandbox/starter/assets/` into your project's `assets/`,
over the old ones. Godot imports them again the next time its window comes
to the front.

**If it goes wrong:** *the build stops at once with `ASEPRITE is not set or
not found (set it in tools/local.env)`.* `tools/local.env` has no
`ASEPRITE=` line, or its path is wrong. Open the file and give the full path
to `Aseprite.exe`, with forward slashes, such as
`ASEPRITE="C:/Program Files/Aseprite/Aseprite.exe"`. The audio build says the
same about `NODE`, `BFXR2` or `BOSCA` when one of those is missing.

**Solution:** [solutions/step-22/](solutions/step-22/), the same as step 21:
this step changes nothing in your project.

### Step 23: Export for Windows

**Goal:** build the game as a Windows program, `Physics Sandbox.exe`, that
runs without the Godot editor, and play a level in fullscreen with only a
controller.

**Nodes and settings:**

1. **Export templates.** If you installed them for game 01, Godot still has
   them. If not, choose **Editor > Manage Export Templates**; if the bottom
   of the window says "Offline mode, some functionality is not available.",
   click **Go Online**. Under **Available Templates**, open **Desktop >
   Windows**, tick **Windows x86_64**, then click **Install Selected
   Templates**. When the download ends, **Windows x86_64** moves down to
   **Installed Templates**. Click **Close**.

   ![The Export Template Manager: version 4.7.2.stable on the left; under Installed Templates, Windows x86_64 is boxed, with ICU Data below it under Common](../../docs/img/02/step-23-templates.png)
2. **A folder for the build.** In the **FileSystem** dock, right-click
   `res://`, choose **Create New > Folder...** and name it `build`.
3. **The Windows preset.** Choose **Project > Export**, click **Add...** and
   pick **Windows Desktop**. Then set:

   | Where | Setting | Value |
   | --- | --- | --- |
   | Above the tabs | **Export Path** | `build/Physics Sandbox.exe` |
   | **Options** tab | **Binary Format > Embed PCK** | On |
   | **Resources** tab | **Filters to exclude files/folders from project** | `tests/*` |

   **Embed PCK** puts the game's files inside the `.exe`, so the whole game
   is one file you can copy anywhere. The filter keeps out the tests you
   add in step 24. Godot saves the preset in `export_presets.cfg`, beside
   `project.godot`.

   ![The Export dialog's Resources tab for the Windows Desktop preset: Export Mode reads "Export all resources in the project", and the box under "Filters to exclude files/folders from project", boxed, reads tests/*](../../docs/img/02/step-23-resources.png)
4. **Export.** Click **Export Project...** at the bottom of the dialog. The
   file dialog opens in `build` with the name `Physics Sandbox.exe`. Untick
   **Export With Debug** and click **Save**. Godot packs the game in a few
   seconds.

**Code:** none. The export is all settings.

**Why it works:** an export template is Godot's engine built without the
editor. Exporting copies the Windows template and packs every resource the
game uses into a `.pck` file, which **Embed PCK** puts inside the `.exe`.
The physics engine is part of the project's settings, so the exported game
runs on Jolt as the editor did. It keeps its options and saves in `user://`,
which is `%APPDATA%\Godot\app_userdata\Physics Sandbox`, the same folder as
when you press F5: the display settings you chose in Part 3 are already
there.

**Screenshot:** ![The Export dialog with the Windows Desktop preset: Export Path, boxed, reads build/Physics Sandbox.exe; on the Options tab, Binary Format > Embed PCK, boxed, is On; the buttons Export All..., Export Project..., Export PCK/ZIP... and Close are along the bottom](../../docs/img/02/step-23.png)

**Checkpoint:** in Windows Explorer, open your project's folder, then
`build`.

- `Physics Sandbox.exe` is there, a little over 100 MB, and nothing else.
- Double-click it. The title opens in its own 1280 × 720 window, with the
  music, and the Godot editor isn't needed.
- Put the keyboard and mouse aside and play with only a controller: in
  **Options**, switch **Fullscreen** on, then press **A** on **New Game**, a
  slot and level 1, and clear it.
- On a TV, drag the window to the TV before going fullscreen, and set the
  **Screen margin** there. This part has not been run on a TV.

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
waits a number of physics frames, and returns `""` for a pass or a message
saying what it expected. Physics tests check ranges and outcomes, such as
"the target fell off its tower", not exact positions, so they pass on any
machine. The screen starts a second, headless copy of Godot to run them, as
in game 01, and reads its report as it grows.

**Screenshot:** ![The test screen open in the editor: run_tests.tscn is boxed in the FileSystem dock, in the tests folder; the Scene dock shows RunTests, Background, Column, Summary, Results and Hint; the 2D view shows "Running the tests..." at the top and the keys along the bottom](../../docs/img/02/step-24.png)

**Checkpoint:** with `run_tests.tscn` open, press **F6** (Run Current
Scene).

- The top line counts the seconds, and PASS lines appear one after another
  for a few minutes.
- At the end the top line reads **99 passed, 0 failed, 0 pending**, and
  every line is a green PASS.
- Press **Up** and **Down**, or the D-pad or the stick, to scroll the list.
  Press **Escape**, or **B** on a controller, to close the window.

![The test screen after the run: "99 passed, 0 failed, 0 pending" at the top, then a list of green PASS lines, a scroll bar on the right, and the keys along the bottom](../../docs/img/02/step-24-game.png)

**If it goes wrong:** *a red line reads `FAIL test_s10_...` or another
step's number.* The number after `test_s` is the step to look at again, and
the message says what the test expected. Compare your project with that
step's solution folder.

**Solution:** [solutions/step-24/](solutions/step-24/)

## What you built

- **Part 1:** a game that starts, pauses and saves, on the course shell: a
  3D yard with a sky, a sun and solid walls, and a catapult cart on a rail.
- **Part 2:** the catapult puzzle. Impulses and mass, gravity scale and
  damping, friction and bounce, collision layers, contact sounds, hinge and
  pin joints, a cart that pushes crates, five levels with stars, and a look
  at what changes with the physics engine.
- **Part 3:** a TV-ready display. Fullscreen on the right screen, V-Sync and
  a frame limit, a 3D resolution scale, and a safe area set by eye.
- **Wrap-up:** how the textures and sounds are made, a Windows `.exe`, and
  tests that check every step.

## Exercises

Try these in your own project. Run the tests after each one: most should
still pass, and a failing one will tell you what your change touched.

1. **A sixth level.** Duplicate `levels/level_5.tscn` and
   `levels/level_5.tres` as `level_6.tscn` and `level_6.tres`, build a new
   tower, and give the new LevelInfo its scene, shots and par. `Game` finds
   `level_6.tres` by its number and puts it after level 5.
2. **An iron ball.** Duplicate `scenes/ball_stone.tscn`, set its **Mass** to
   8 and its material to `tex_iron.tres`, and add it to a level's **Ammo**.
   With the same impulse it leaves the cup much more slowly: raise its
   `max_impulse` until it reaches the tower, and watch what it does to a
   stack of crates.
3. **A lift.** Put a platform on a **SliderJoint3D** between two posts, with
   limits a few metres apart, and a target on it. A ball that lands on the
   platform pushes it down the slider.
