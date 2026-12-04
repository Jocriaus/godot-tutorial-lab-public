# 01 Input Lab

**Tested with:** Godot 4.7.2 stable, Compatibility renderer, Windows 10.

You build a small top-down game: a courier runs through a town, picks up
parcels and delivers each one to its mailbox before the day ends. It plays the
same on a keyboard and on a controller, and its menus also take the mouse.

**You will learn:** Godot's editor, GDScript basics, the Input Map and actions,
keyboard and controller input, deadzones, device IDs, button prompts,
controller hot-plug and remapping.

**Before you start:** the getting-started and gdscript-basics pages.

## How this lesson works

- **You build in your own new project,** not in this folder. Step 1 creates
  it.
- **The art, sounds and font are ready-made** in this lesson's `starter/`
  folder. You copy them in at step 2. You write every scene and script
  yourself.
- **Every step ends with a checkpoint:** what to press, and what you should
  see. Don't move on until yours matches.
- **Stuck?** Each step links to a `solutions/step-XX/` folder. That is the
  project as it should look after the step. Open it in Godot (Project
  Manager > Import) and compare it with yours.

## Part 1: a game that starts, pauses and saves

### Step 1: Create your project

**Goal:** make a new Godot project with pixel-art settings and a first scene
that prints a message when the game starts.

**Nodes and settings:**

1. Open Godot 4.7.2. In the Project Manager, click **Create** and fill in:
   - **Project Name:** `Input Lab`
   - **Project Path:** a new, empty folder of your own, for example
     `Documents\GodotLab\01-input-lab`
   - **Renderer:** Compatibility

   If you made the empty folder yourself, switch off **Create Folder**, or
   Godot makes an `Input Lab` folder inside it. Leave **Edit Now** ticked and
   click **Create**.
2. Open **Project > Project Settings**. Switch on **Advanced Settings** (top
   right), because the window size override is an advanced setting. Set
   these values. You can type the name shown in brackets into the
   **Filter** box to find each one.

   | Setting | Value |
   | --- | --- |
   | Display > Window > Size > Viewport Width (`viewport_width`) | 320 |
   | Display > Window > Size > Viewport Height (`viewport_height`) | 180 |
   | Display > Window > Size > Window Width Override (`window_width_override`) | 1280 |
   | Display > Window > Size > Window Height Override (`window_height_override`) | 720 |
   | Display > Window > Stretch > Mode (`stretch/mode`) | canvas_items |
   | Display > Window > Stretch > Scale Mode (`scale_mode`) | integer |
   | Rendering > Textures > Canvas Textures > Default Texture Filter (`default_texture_filter`) | Nearest |

   Close the window. Godot saves the settings as you change them.
3. In the **FileSystem** dock, right-click `res://`, choose **Create New > Folder...**
   and make a folder named `scenes`. Make a second folder named `scripts`.
4. Choose **Scene > New Scene**. In the Scene dock, click **Other Node**,
   pick **Node2D** and click **Create**. Double-click the new node and rename
   it `World`.
5. Press **Ctrl+S** and save the scene as `res://scenes/world.tscn`.
6. Right-click `World` and choose **Attach Script**. Set **Template** to
   **Object: Empty** and **Path** to `res://scripts/world.gd`, then click
   **Create**.

**Code:** replace everything in `scripts/world.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D


func _ready() -> void:
	print("Input Lab ready")
```

The first line says the code is free to reuse under the MIT licence. Every
script in this course starts with it.

**Why it works:** the game draws at 320×180, a small pixel-art canvas, and
Godot scales that canvas up into the 1280×720 window. The `canvas_items`
stretch mode with integer scaling and the Nearest filter keep every pixel
square and sharp, never blurred or uneven. Godot calls `_ready()` once, when
the node enters the running game, so the message prints as soon as the game
starts.

**Screenshot:** ![The Project Manager's Create New Project dialog, with Input Lab as the name and Compatibility chosen as the renderer](../../docs/img/01/step-01.png)

`[SCREENSHOT TODO]` Take this by hand: the Create New Project dialog with the
name, the path and Compatibility filled in. Highlight the Renderer choice.

**Checkpoint:** press **F5**. The first time, Godot asks which scene to run:
click **Select Current**. A 1280×720 window opens, filled with dark grey. The
**Output** panel at the bottom of the editor shows `Input Lab ready`. Close
the window.

**If it goes wrong:** *you can't find Window Width Override.* It is an
advanced setting, so it only appears after you switch on **Advanced
Settings** at the top right of Project Settings.

**Solution:** [solutions/step-01/](solutions/step-01/)

### Step 2: Copy the starter files

**Goal:** bring the lesson's art, sounds and font into your project, and make
the town music loop.

**Nodes and settings:**

1. In Windows Explorer, open this lesson's `starter` folder. Copy only its
   `assets` folder into your project folder, next to `project.godot`.
   Copy `assets`, not the `starter` folder itself: `starter` holds a
   `.gdignore` file, which makes Godot skip the folder it is in.
2. Switch back to Godot. It imports the new files, which takes a few seconds.
   The **FileSystem** dock now shows `assets/art`, `assets/audio` and
   `assets/ui`.
3. In the FileSystem dock, click `assets/audio/music_town.wav`. Open the
   **Import** dock, which is the tab next to **Scene** at the top left. Set
   **Loop Mode** to **Forward**, then click **Reimport**.

**Code:** none in this step.

**Why it works:** Godot imports every file in the project folder and keeps
your import choices in a `.import` file beside it, so Loop Mode Forward stays
saved in `music_town.wav.import` and the tune repeats wherever it plays. The
`.tres` files are ready-made resources: a SpriteFrames for each layer of the
courier, and the menu Theme. They spare you cutting the sprite sheets into
frames by hand.

**Screenshot:** ![The FileSystem dock showing assets/art, assets/audio and assets/ui, and the Import dock with Loop Mode set to Forward for music_town.wav](../../docs/img/01/step-02.png)

`[SCREENSHOT TODO]` Take this by hand: the FileSystem dock with the three
folders open, and the Import dock for `music_town.wav` showing Loop Mode
Forward. Highlight the Loop Mode field.

**Checkpoint:**

1. The FileSystem dock shows `assets/art`, `assets/audio` and `assets/ui`.
   Click another file, then `music_town.wav` again: the Import dock still
   shows **Loop Mode: Forward**.
2. Drag `assets/art/char_courier_p1_0bas_body_v01.png` from the FileSystem
   dock into the 2D view, then press **F5**. The game window shows rows of
   courier figures with sharp, square pixels, not blurred ones.
3. Close the window. Select the new sprite in the Scene dock and press
   **Delete**, then save with **Ctrl+S**. It was only a test.

**If it goes wrong:**

- *Clicking `music_town.wav` again shows Loop Mode: Detect From WAV, and the
  tune plays once and stops.* You changed Loop Mode but didn't click
  **Reimport**. Set it to **Forward** again and click **Reimport**.
- *The FileSystem dock shows no `assets` folder.* You copied the `starter`
  folder itself, and its `.gdignore` hides it from Godot. Delete the copied
  `starter` folder and copy `starter/assets` into your project folder
  instead.

**Solution:** [solutions/step-02/](solutions/step-02/)

### Step 3: Actions in the Input Map

**Goal:** name six actions, give each one a keyboard and a controller
binding, and show on screen which actions are pressed.

**Nodes and settings:**

1. Open **Project > Project Settings** and click the **Input Map** tab. Type
   `move_left` in the **Add New Action** box and click **Add**. Add
   `move_right`, `move_up`, `move_down`, `interact` and `pause` the same
   way. The names must match exactly, in lower case with underscores.
2. Click the **+** at the end of an action's row to give it an input. In the
   dialog, press the key, or pick the controller input from the list. For
   keys, choose **Physical Keycode**, so W, A, S and D stay in the same place
   on every keyboard layout. On an AZERTY keyboard, press Z, Q, S and D,
   the keys in those places. Leave **Device** on **All Devices**. Add these:

   | Action | Keyboard | Controller |
   | --- | --- | --- |
   | `move_left` | Left, A | Left stick left (Joypad Axis 0, −), D-pad Left |
   | `move_right` | Right, D | Left stick right (Joypad Axis 0, +), D-pad Right |
   | `move_up` | Up, W | Left stick up (Joypad Axis 1, −), D-pad Up |
   | `move_down` | Down, S | Left stick down (Joypad Axis 1, +), D-pad Down |
   | `interact` | E, Space | A, the bottom face button (Joypad Button 0) |
   | `pause` | Escape | Start (Joypad Button 6) |

3. Set **Deadzone** to `0.25` on the four move actions. Leave `interact` and
   `pause` at `0.2`.
4. Close Project Settings and open `world.tscn`. Right-click `World`, choose
   **Add Child Node**, pick **Label** and rename it `ActionLabel`. In the
   Inspector, set:
   - **Text:** `Press a key or a button`
   - **Layout > Transform > Position:** (4, 4)
   - **Layout > Transform > Size:** (312, 23)

**Code:** replace `scripts/world.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D

const ACTIONS: Array[StringName] = [
	&"move_left", &"move_right", &"move_up", &"move_down", &"interact", &"pause",
]

@onready var _action_label: Label = $ActionLabel


func _ready() -> void:
	print("Input Lab ready")


func _process(_delta: float) -> void:
	var pressed := PackedStringArray()
	for action in ACTIONS:
		if Input.is_action_pressed(action):
			pressed.append(action)
	if pressed.is_empty():
		_action_label.text = "Press a key or a button"
	else:
		_action_label.text = ", ".join(pressed)
```

**Why it works:** an action is a name for "whatever the player uses to do
this": the game asks whether `move_left` is pressed, never which key or
button, so keyboard and controller are equals and step 14 can rebind them
without touching game code. `_process` runs every frame and rebuilds the
label from the actions held right now. The deadzone ignores a stick pushed
less than a quarter of the way, so a stick resting slightly off centre counts
as released.

**Screenshot:** ![The Input Map tab listing move_left, move_right, move_up, move_down, interact and pause, each with keyboard and controller inputs](../../docs/img/01/step-03.png)

`[SCREENSHOT TODO]` Take this by hand: the Input Map tab with all six actions
expanded. Highlight the 0.25 deadzone on `move_left`.

**Checkpoint:** press **F5**. The label reads `Press a key or a button`.

- **Keyboard:** hold **E** or **Space** and the label reads `interact`. Press
  **Esc** for `pause`, and the arrow keys or WASD (ZQSD on AZERTY) for the
  move actions. Hold
  **A** and **E** together and it reads `move_left, interact`.
- **Controller:** push the left stick all the way left and the label reads
  `move_left`. A small push, under a quarter of the way, shows nothing.
  **A** shows `interact`, and **Start** shows `pause`.

**If it goes wrong:** *one action never shows in the label, and the
Debugger's Errors tab keeps adding `The InputMap action "move_left" doesn't
exist. Did you mean "move_lft"?`* The action is misspelled in the Input Map.
Double-click its name there and correct it to the name in the message,
`move_left`.

**Solution:** [solutions/step-03/](solutions/step-03/)
