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
   - **Project Name:** `Input Lab`. Godot names the project's folder after
     it: `input-lab`.
   - **Project Path:** where that folder goes. Click **Browse**, pick a
     folder of your own, such as **Documents**, and leave **Create Folder**
     on: Godot makes the `input-lab` folder inside it. The green tick and
     *The project folder will be automatically created* mean the path is
     good.
   - **Renderer:** Compatibility

   Leave **Edit Now** ticked and click **Create**.

   ![The Create New Project dialog: Project Name reads Input Lab; Project Path reads C:/Users/Public/Documents/input-lab, with Create Folder on and a green tick; Compatibility is chosen under Renderer. All three are boxed](../../docs/img/01/step-01-create.png)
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

   The six Display settings are pictured under **Screenshot** below. The
   texture filter is in another section: click **Textures** under
   **Rendering** in the list on the left.

   ![Project Settings with Rendering > Textures selected in the list on the left; Default Texture Filter, set to Nearest, is boxed at the top of the Canvas Textures group](../../docs/img/01/step-01-filter.png)

   Close the window. Godot saves the settings as you change them.
3. In the **FileSystem** dock, right-click `res://`, choose **Create New > Folder...**
   and make a folder named `scenes`. Make a second folder named `scripts`.
4. Choose **Scene > New Scene**. In the Scene dock, click **Other Node**,
   pick **Node2D** and click **Create**. Double-click the new node and rename
   it `World`.
5. Press **Ctrl+S** and save the scene as `res://scenes/world.tscn`.
6. Right-click `World` and choose **Attach Script**. Set **Template** to
   **Object: Empty** and **Path** to `res://scripts/world.gd`, then click
   **Create**. Godot switches to the **Script** screen and opens the new
   script. The script icon next to `World` in the Scene dock shows it has
   one.

   ![The editor on the Script screen with world.gd open; the Scene dock shows World with a script icon, and the FileSystem dock shows scenes/world.tscn and scripts/world.gd. World and both files are boxed](../../docs/img/01/step-01-script.png)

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

**Screenshot:** ![Project Settings on the General tab with Advanced Settings switched on and Display > Window selected; boxes mark Viewport Width 320, Viewport Height 180, Window Width Override 1280, Window Height Override 720, Stretch Mode canvas_items and Scale Mode integer](../../docs/img/01/step-01.png)

Project Settings after item 2, with **Window** selected under **Display** in
the list on the left. The boxes mark the Advanced Settings switch and the six
settings you change. Each changed setting gets a circular arrow next to its
name; click it to put the default value back.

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

**Screenshot:** ![The Godot editor with music_town.wav selected in the FileSystem dock at the bottom left, under assets/audio; the Import tab at the top left shows Loop Mode set to Forward above the Reimport button. Both are boxed](../../docs/img/01/step-02.png)

The FileSystem dock is at the bottom left; the Import tab shares the top-left
dock with the Scene tab. The boxes mark the file you click and the Loop Mode
you change. The Inspector on the right also shows Loop Mode, but it is
read-only there: change it in the Import tab.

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
   keys, choose **Physical Keycode** in the menu at the bottom of the
   dialog, so W, A, S and D stay in the same place on every keyboard layout.
   On an AZERTY keyboard, press Z, Q, S and D, the keys in those places. For
   controller inputs, leave **Device** on **All Devices**. Add these:

   | Action | Keyboard | Controller |
   | --- | --- | --- |
   | `move_left` | Left, A | Left stick left (Joypad Axis 0, −), D-pad Left |
   | `move_right` | Right, D | Left stick right (Joypad Axis 0, +), D-pad Right |
   | `move_up` | Up, W | Left stick up (Joypad Axis 1, −), D-pad Up |
   | `move_down` | Down, S | Left stick down (Joypad Axis 1, +), D-pad Down |
   | `interact` | E, Space | A, the bottom face button (Joypad Button 0) |
   | `pause` | Escape | Start (Joypad Button 6) |

   The dialog for a key, here **A** on `move_left`, with **Physical
   Keycode** at the bottom:

   ![The input dialog titled A (Physical): a Listening for Input box, a list of keys, and under Additional Options the Alt, Shift, Ctrl and Windows boxes and a menu set to Physical Keycode (Position on US QWERTY Keyboard), which is boxed](../../docs/img/01/step-03-event.png)

   The dialog for a controller input, here the left stick pushed left, with
   **Device** at the bottom:

   ![The input dialog titled Joypad Axis 0 - (Left Stick Left, Joystick 0 Left) - All Devices: the Joypad Axes list with Joypad Axis 0 - selected, and under Additional Options the Device menu set to All Devices, which is boxed](../../docs/img/01/step-03-pad.png)

3. Set **Deadzone** to `0.25` on the four move actions. Leave `interact` and
   `pause` at `0.2`.
4. Close Project Settings and open `world.tscn`. Right-click `World`, choose
   **Add Child Node**, pick **Label** and rename it `ActionLabel`. In the
   Inspector, set:
   - **Text:** `Press a key or a button`
   - **Layout > Transform > Position:** (4, 4)
   - **Layout > Transform > Size:** (312, 23)

   **Text** is at the top of the Inspector; **Size** and **Position** are
   further down, under **Control > Layout > Transform**:

   ![The world scene with ActionLabel selected and boxed in the Scene dock; the 2D view shows the label reading Press a key or a button, and the Inspector's Size (312, 23) and Position (4, 4) are boxed](../../docs/img/01/step-03-label.png)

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

**Screenshot:** ![The Input Map tab of Project Settings listing move_left, move_right, move_up, move_down, interact and pause with their keyboard keys and controller inputs; the move actions have Deadzone 0.25, interact and pause 0.2. The move_left, interact and pause rows are boxed](../../docs/img/01/step-03.png)

Each action is a row with its Deadzone at the right; the inputs you added sit
under it. The **+** at the end of a row adds an input, and the bin removes
the action.

**Checkpoint:** press **F5**. The label reads `Press a key or a button`.

- **Keyboard:** hold **E** or **Space** and the label reads `interact`. Press
  **Esc** for `pause`, and the arrow keys or WASD (ZQSD on AZERTY) for the
  move actions. Hold
  **A** and **E** together and it reads `move_left, interact`.
- **Controller:** push the left stick all the way left and the label reads
  `move_left`. A small push, under a quarter of the way, shows nothing.
  **A** shows `interact`, and **Start** shows `pause`.

![The game window with the label reading move_left, interact at the top left](../../docs/img/01/step-03-game.png)

**If it goes wrong:** *one action never shows in the label, and the
Debugger's Errors tab keeps adding `The InputMap action "move_left" doesn't
exist. Did you mean "move_lft"?`* The action is misspelled in the Input Map.
Double-click its name there and correct it to the name in the message,
`move_left`.

**Solution:** [solutions/step-03/](solutions/step-03/)

### Step 4: Move the courier

**Goal:** build the courier from four sprite layers, move them with the
keyboard or the left stick, and stop them at two test walls.

**Nodes and settings:**

1. Choose **Scene > New Scene**, click **Other Node**, pick
   **CharacterBody2D** and rename it `Courier`. In the Inspector, set
   **Motion Mode** to **Floating**. Save the scene as
   `res://scenes/courier.tscn`.
2. Right-click `Courier`, choose **Add Child Node**, pick **Sprite2D** and
   rename it `Shadow`. Drag `assets/art/town_shadows.png` from the FileSystem
   dock onto its **Texture** field. Open **Region**, switch on **Enabled** and
   set **Rect** to x 0, y 0, w 48, h 16.
3. Add a child of `Courier`, an **AnimatedSprite2D**, and rename it `Body`.
   Drag `assets/art/char_courier_p1_0bas_body_v01.tres` onto its **Sprite
   Frames** field. Set **Animation** to `idle_down` and **Offset > Offset** to
   (0, −12). The SpriteFrames panel opens at the bottom of the editor; you
   don't need to change anything in it.
4. Select `Body` and press **Ctrl+D** three times. Rename the copies
   `Uniform`, `Hair` and `Cap`, in that order from top to bottom, and drag
   one file onto each copy's **Sprite Frames** field:

   | Node | Sprite Frames |
   | --- | --- |
   | `Uniform` | `char_courier_p1_1out_cour_v01.tres` |
   | `Hair` | `char_courier_p1_4har_crop_v01.tres` |
   | `Cap` | `char_courier_p1_5hat_ccap_v01.tres` |

5. Add a child of `Courier`, a **CollisionShape2D**, and rename it `Feet`.
   Click its **Shape** field and choose **New RectangleShape2D**, then click
   the new shape and set **Size** to (10, 6). Set the node's **Transform >
   Position** to (0, −3). The small tinted rectangle at the courier's feet
   is the shape that bumps into walls:

   ![The courier scene with Feet selected and boxed; the 2D view shows a small rectangle at the courier's feet, and the Inspector's Shape (RectangleShape2D) and Position (0, -3) are boxed](../../docs/img/01/step-04-feet.png)
6. Right-click `Courier`, choose **Attach Script**, set **Path** to
   `res://scripts/courier.gd` and click **Create**. Save the scene.
7. Open `world.tscn`. Drag `scenes/courier.tscn` from the FileSystem dock
   into the 2D view, then set the new `Courier` node's **Position** to
   (160, 100).
8. Add a child of `World`, a **StaticBody2D**, renamed `WallLeft`, at
   **Position** (60, 100). Give it two children:
   - a **CollisionShape2D** named `Shape`, with **New RectangleShape2D** of
     **Size** (16, 64);
   - a **ColorRect** named `Look`, with **Layout > Transform > Position**
     (−8, −32), **Size** (16, 64) and **Color** `7f7f87` (type it into the
     colour picker's **Hex** box).
9. Select `WallLeft`, press **Ctrl+D**, rename the copy `WallRight` and set
   its **Position** to (260, 100). Save with **Ctrl+S**.

   ![The world scene: the Scene dock lists ActionLabel, Courier, WallLeft with Shape and Look, and WallRight with Shape and Look, and Courier, WallLeft and WallRight are boxed. The 2D view shows the label, the two grey walls and the courier between them; WallLeft's Look is selected, and the Inspector's Color is boxed](../../docs/img/01/step-04-world.png)

**Code:** replace everything in `scripts/courier.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends CharacterBody2D

## Walking speed in pixels per second.
const SPEED := 80.0

## The way the courier faces: "down", "up", "left" or "right".
var facing := "down"

@onready var _layers: Array[AnimatedSprite2D] = [$Body, $Uniform, $Hair, $Cap]


func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = direction * SPEED
	move_and_slide()

	if direction != Vector2.ZERO:
		facing = _facing_for(direction)
	var animation := ("walk_" if direction != Vector2.ZERO else "idle_") + facing
	for layer in _layers:
		layer.play(animation)


func _facing_for(direction: Vector2) -> String:
	if absf(direction.x) > absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"
```

**Why it works:** `Input.get_vector` turns the four move actions into one
direction no longer than 1, whether it comes from keys or from the stick, so
diagonals aren't faster and a half-pushed stick walks slowly.
`move_and_slide()` moves the body by `velocity` and stops it where its `Feet`
shape meets a wall's shape; Floating mode suits a top-down game with no floor
or gravity. The four layers have the same animations with the same frames and
timings, so playing one name on all of them keeps the uniform, hair and cap on
the body; nodes lower in the Scene dock are drawn on top.

**Screenshot:** ![The courier scene in the editor: the Scene dock lists Courier with Shadow, Body, Uniform, Hair, Cap and Feet, and Body is boxed; the Inspector shows Body's Sprite Frames field and its Offset of (0, -12), both boxed; the SpriteFrames panel at the bottom lists idle_down to walk_up](../../docs/img/01/step-04.png)

The Scene dock at the top left shows the six children in their order. With
`Body` selected, the Inspector on the right shows the two fields you set on
each layer: **Sprite Frames** and **Offset**.

**Checkpoint:** press **F5**. The courier stands facing you between two grey
walls.

- **Keyboard:** hold the right arrow or **D**. The courier walks right,
  facing right, and the label reads `move_right`. Let go: they stop and stand
  facing right. Keep walking into the right wall: they stop at it and don't
  pass through. Hold two keys, such as up and right, to walk diagonally.
- **Controller:** push the left stick and the courier walks the same way. A
  light push walks slowly; a push under a quarter of the way does nothing.

![The game window: the courier walks right between the two grey walls, and the label reads move_right](../../docs/img/01/step-04-game.png)

**If it goes wrong:** *the courier doesn't animate, and the Debugger's Errors
tab shows `Node not found: "Hair" (relative to "/root/World/Courier")` and
then `Cannot call method 'play' on a null value` over and over.* A layer has
another name, for example `AnimatedSprite2D` or `Body2`. Open `courier.tscn`
and rename it to the name in the message, exactly as written: `Body`,
`Uniform`, `Hair` or `Cap`.

**Solution:** [solutions/step-04/](solutions/step-04/)

### Step 5: Title screen

**Goal:** show a title screen with New Game, Continue, Options and Quit that
the keyboard, a controller and the mouse all reach; New Game starts the game.

**Nodes and settings:**

1. Menus press buttons with the built-in action `ui_accept` and close with
   `ui_cancel`, and in Godot 4.7.2 those have keys only. Open **Project >
   Project Settings > Input Map** and switch on **Show Built-in Actions** at
   the top right. Type `ui_accept` in **Filter by Name**, click the **+** on
   its row and press **A** on your controller, or pick **Joypad Button 0
   (Bottom Action, Sony Cross, Xbox A, Nintendo B)** from the list. Leave
   **Device** on **All Devices**. Do the same for `ui_cancel` with **Joypad
   Button 1** (B, the right face button). Leave the keys already there.
2. Choose **Scene > New Scene** and click **User Interface** in the Scene
   dock. That makes a **Control** that fills the screen. Rename it `Title`.
   Drag `assets/ui/ui_kit.tres` onto its **Theme > Theme** field. Save the
   scene as `res://scenes/title.tscn`.
3. Add these children of `Title`:
   - a **ColorRect** named `Background`. In the 2D toolbar, open the
     **Anchor preset** menu (the green icon) and choose **Full Rect**. Set
     **Color** to `141847`.
   - a **TextureRect** named `Logo`, with **Texture**
     `assets/ui/title_logo.png` and **Layout > Transform > Position**
     (117, 24).
   - a **VBoxContainer** named `Menu`, with **Position** (110, 64), **Size**
     (100, 84), and **Theme Overrides > Constants > Separation** 4.
4. Add four **Button** children of `Menu`, in this order:

   | Name | Text | Disabled (under BaseButton) |
   | --- | --- | --- |
   | `NewGame` | `New Game` | off |
   | `Continue` | `Continue` | on |
   | `Options` | `Options` | on |
   | `Quit` | `Quit` | off |

   Options gets its screen in step 7 and Continue its saves in step 8; until
   then they stay disabled.
5. Right-click `Menu`, choose **Attach Script** and set **Path** to
   `res://scripts/menu_buttons.gd`. Then attach a script to `Title` with
   **Path** `res://scripts/title.gd`. Save the scene.
6. In the FileSystem dock, right-click `scenes/title.tscn` and choose **Set
   as Main Scene**, so F5 starts at the title.

**Code:** every menu in the game uses `MenuButtons`, so you write it once.
Replace everything in `scripts/menu_buttons.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name MenuButtons
extends VBoxContainer
## A column of menu buttons that the keyboard, a controller and the mouse all
## reach. The focused button slides right, the mouse moves the focus, and the
## focus wraps from the last button to the first, skipping disabled buttons.
## While the mouse is in use nothing is picked out for the player: a button
## lights only when the pointer is on it. The first key or controller press
## after that picks out the menu's first button.

## How far the focused button slides right, in pixels.
const SLIDE := 4.0
## How long the slide takes, in seconds.
const SLIDE_TIME := 0.08

const MOVE_SOUND: AudioStream = preload("res://assets/audio/ui_move.wav")
const CONFIRM_SOUND: AudioStream = preload("res://assets/audio/ui_confirm.wav")
const BACK_SOUND: AudioStream = preload("res://assets/audio/ui_back.wav")

# Made once the menu is ready, so a menu that never joins the tree makes none.
@onready var _sound := AudioStreamPlayer.new()
var _focused: Button = null
var _slides: Dictionary[Button, Tween] = {}
# True after the mouse was the last thing used, in any menu.
static var _mouse_in_use := false
# The menu the player is in: the one that last took the focus.
static var _current: MenuButtons = null


func _ready() -> void:
	add_child(_sound)
	for button in _buttons():
		button.offset_transform_enabled = true
		button.focus_entered.connect(_on_focus_entered.bind(button))
		button.focus_exited.connect(_slide.bind(button, 0.0))
		button.mouse_entered.connect(_on_mouse_entered.bind(button))
		button.pressed.connect(_on_pressed.bind(button))
	_link_focus()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion or event is InputEventMouseButton:
		# Every menu hears this: each takes the focus off its own buttons.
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
	# press picks out the first button and does nothing else.
	if is_visible_in_tree() and get_viewport().gui_get_focus_owner() == null and event.is_pressed():
		focus_first()
		get_viewport().set_input_as_handled()


## Makes this the menu the player is in, and focuses its first button that
## isn't disabled, without the move sound. While the mouse is in use it
## focuses nothing.
func focus_first() -> void:
	_current = self
	_focused = null
	if _mouse_in_use:
		_drop_focus(get_global_mouse_position())
		return
	for button in _buttons():
		if not button.disabled:
			button.grab_focus()
			return


# Takes the focus off this menu's buttons, unless the pointer, which is at
# `pointer`, is on one.
func _drop_focus(pointer: Vector2) -> void:
	for button in _buttons():
		if button.has_focus() and not button.get_global_rect().has_point(pointer):
			button.release_focus()


## Enables or disables a button, and adds it to or takes it out of the focus
## chain.
func set_button_enabled(button: Button, enabled: bool) -> void:
	button.disabled = not enabled
	_link_focus()
	if not enabled and button.has_focus():
		focus_first()


func _buttons() -> Array[Button]:
	var buttons: Array[Button] = []
	for child in get_children():
		if child is Button:
			buttons.append(child)
	return buttons


# Down from the last enabled button goes to the first, and up from the first
# to the last. A disabled button can't take the focus at all.
func _link_focus() -> void:
	var enabled: Array[Button] = []
	for button in _buttons():
		button.focus_mode = Control.FOCUS_NONE if button.disabled else Control.FOCUS_ALL
		if not button.disabled:
			enabled.append(button)
	for i in enabled.size():
		var button := enabled[i]
		button.focus_neighbor_top = button.get_path_to(enabled[i - 1])
		button.focus_neighbor_bottom = button.get_path_to(enabled[(i + 1) % enabled.size()])


func _on_focus_entered(button: Button) -> void:
	_current = self
	if _focused != null and _focused != button:
		_play(MOVE_SOUND)
	_focused = button
	_slide(button, SLIDE)


func _on_mouse_entered(button: Button) -> void:
	if not button.disabled:
		button.grab_focus()


# A button named Back plays the back sound; every other button confirms.
func _on_pressed(button: Button) -> void:
	_play(BACK_SOUND if button.name == "Back" else CONFIRM_SOUND)


func _slide(button: Button, to: float) -> void:
	if _slides.has(button):
		_slides[button].kill()
	var tween := create_tween()
	tween.tween_property(button, "offset_transform_position:x", to, SLIDE_TIME)
	_slides[button] = tween


func _play(stream: AudioStream) -> void:
	_sound.stream = stream
	_sound.play()
```

Then replace everything in `scripts/title.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Control

const WORLD_SCENE := "res://scenes/world.tscn"
## How long the screen takes to fade to black before the game starts.
const FADE_TIME := 0.25

@onready var _menu: MenuButtons = $Menu
@onready var _new_game: Button = $Menu/NewGame
@onready var _quit: Button = $Menu/Quit


func _ready() -> void:
	_new_game.pressed.connect(_on_new_game_pressed)
	_quit.pressed.connect(_on_quit_pressed)
	_menu.focus_first()


func _on_new_game_pressed() -> void:
	# Stop the menu so a second press can't start the game twice.
	_menu.process_mode = Node.PROCESS_MODE_DISABLED
	var fade := create_tween()
	fade.tween_property(self, "modulate", Color.BLACK, FADE_TIME)
	await fade.finished
	get_tree().change_scene_to_file(WORLD_SCENE)


func _on_quit_pressed() -> void:
	get_tree().quit()
```

**Why it works:** one button at a time has the *focus*. `ui_up` and
`ui_down` (the arrows, the d-pad and the left stick) move it to the button
named in `focus_neighbor_top` or `focus_neighbor_bottom`, and `ui_accept`
presses it, so the keyboard and a controller share one highlight; pointing
the mouse at a button gives it the focus too. A player using the mouse
doesn't want a button picked out for them, so `_input()` takes the focus
away whenever the mouse moves off the buttons, and the next key or
controller press picks out the first button again without pressing it. Godot 4.7.2 still lets a
disabled button take the focus, so `_link_focus` sets its **Focus Mode** to
None and links the enabled buttons around it, wrapping at the ends. The
VBoxContainer decides where each button sits, so moving a button's position
would be undone; a *Control transform offset*, new in Godot 4.7, moves only
where it is drawn, on top of the layout, and the tween slides it over 0.08
seconds.

**Screenshot:** ![The title scene in the editor: the Scene dock shows Title with Background, Logo and Menu, and Menu holds NewGame, Continue, Options and Quit; Continue is selected and boxed, and the Inspector's Disabled field, ticked, is boxed. The 2D view shows the logo and the four buttons, Continue and Options greyed out](../../docs/img/01/step-05.png)

The Scene dock shows the order of the nodes: the four buttons are children of
`Menu`. **Disabled** is the last field of the Button's Inspector, under
**BaseButton**.

**Checkpoint:** press **F5**. The title opens with **New Game** framed in
yellow and nudged right.

- **Keyboard:** press **Down**. The highlight jumps to **Quit**, skipping the
  grey Continue and Options, and you hear a tick. **Down** again wraps to
  New Game, and **Up** wraps back to Quit. Move to New Game and press
  **Enter** or **Space**: the screen fades to black and the courier's world
  opens. Close the window; step 6 adds a way back.
- **Controller:** the d-pad and the left stick move the highlight the same
  way, and **A** presses the button.
- **Mouse:** move the mouse: the highlight leaves New Game, and no button
  is framed. Press **Down**: New Game is framed again, and that press does
  nothing else. Point at **Quit**: it takes the highlight. Click it and the
  game closes.

![The title screen: the Input Lab logo above New Game, framed in yellow and nudged right, then Continue and Options in grey and Quit](../../docs/img/01/step-05-game.png)

**If it goes wrong:**

- *The d-pad moves the highlight, but A doesn't press anything.* `ui_accept`
  has no controller button. Go back to item 1 and add **Joypad Button 0** to
  it.
- *Nothing is highlighted, and the keys do nothing until you click a
  button.* `Title` has no script, so `focus_first()` never runs. Attach
  `scripts/title.gd` to `Title`.

**Solution:** [solutions/step-05/](solutions/step-05/)

### Step 6: Pause menu

**Goal:** Esc or Start pauses the game and opens a menu with Resume,
Options, Save and Return to Title, and the menu keeps working while the game
is frozen.

**Nodes and settings:**

1. Choose **Scene > New Scene**, click **Other Node**, pick **CanvasLayer**
   and rename it `PauseMenu`. In the Inspector, set **Layer** to 10 and
   **Node > Process > Mode** to **Always**. Save the scene as
   `res://scenes/pause_menu.tscn`.
2. Add a **ColorRect** child named `Dim`. Choose **Full Rect** from the
   Anchor preset menu, set **Color** to `14184799` (the title's blue, at 60%
   opacity), and drag `assets/ui/ui_kit.tres` onto its **Theme > Theme**.
3. Add a **PanelContainer** child of `Dim` named `Panel`, at **Position**
   (100, 36) with **Size** (120, 108).
4. Add a **VBoxContainer** child of `Panel` named `Menu`, with **Theme
   Overrides > Constants > Separation** 4. Drag `scripts/menu_buttons.gd`
   from the FileSystem dock onto `Menu` in the Scene dock: the menu reuses
   the script from step 5.
5. Give `Menu` these children, in this order:

   | Node | Name | Text | Other settings |
   | --- | --- | --- | --- |
   | Label | `Heading` | `Paused` | **Horizontal Alignment:** Center |
   | Button | `Resume` | `Resume` | |
   | Button | `Options` | `Options` | **Disabled:** on, until step 7 |
   | Button | `Save` | `Save` | **Disabled:** on, until step 8 |
   | Button | `ReturnToTitle` | `Return to Title` | |

6. Attach a new script to `PauseMenu` with **Path**
   `res://scripts/pause_menu.gd`, and save the scene.
7. Open `world.tscn` and drag `scenes/pause_menu.tscn` from the FileSystem
   dock onto `World` in the Scene dock. Save.

**Code:** replace everything in `scripts/pause_menu.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends CanvasLayer
## The pause menu. Its Process Mode is Always, so it keeps working while the
## rest of the game is paused.

const TITLE_SCENE := "res://scenes/title.tscn"

@onready var _menu: MenuButtons = $Dim/Panel/Menu
@onready var _resume: Button = $Dim/Panel/Menu/Resume
@onready var _return_to_title: Button = $Dim/Panel/Menu/ReturnToTitle


func _ready() -> void:
	hide()
	_resume.pressed.connect(close)
	_return_to_title.pressed.connect(_on_return_to_title_pressed)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		if visible:
			close()
		else:
			open()
		get_viewport().set_input_as_handled()
	elif visible and event.is_action_pressed(&"ui_cancel"):
		close()
		get_viewport().set_input_as_handled()


## Pauses the game and shows the menu.
func open() -> void:
	show()
	get_tree().paused = true
	_menu.focus_first()


## Hides the menu and lets the game run again.
func close() -> void:
	hide()
	get_tree().paused = false


func _on_return_to_title_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(TITLE_SCENE)
```

**Why it works:** `get_tree().paused = true` stops every node whose Process
Mode is Inherit or Pausable: no `_physics_process`, no `_process`, no input.
The courier freezes, and so does the action label. `PauseMenu` is set to
Always, and its children inherit that, so its buttons, its script and the
menu's slide keep running. A CanvasLayer draws on its own layer, above the
world, and stays put however the world moves. `_unhandled_input` only gets
the presses the buttons didn't use, and `set_input_as_handled()` stops one
press counting twice: Esc is both `pause` and `ui_cancel`.

**Screenshot:** ![The pause menu scene in the editor: the Scene dock shows PauseMenu, boxed, with Dim, Panel, Menu, and Heading, Resume, Options, Save and ReturnToTitle under Menu; the Inspector shows Layer 10 and, boxed, Process Mode set to Always](../../docs/img/01/step-06.png)

With `PauseMenu` selected, **Process > Mode** is near the bottom of the
Inspector, under **Node**.

**Checkpoint:** press **F5**, choose **New Game** and walk a few steps.

- **Keyboard:** press **Esc**. The world darkens and the menu opens, with
  Resume highlighted. Hold an arrow key: the courier doesn't move. Press
  **Down**: the highlight skips the grey Options and Save to **Return to
  Title**. Press **Up**, then **Enter** on Resume: the menu closes and the
  courier walks again. **Esc** opens it, and **Esc** again closes it.
- **Controller:** **Start** opens the menu, and **B** or **Start** closes it.
  Highlight **Return to Title** and press **A**: the title screen opens.
- **Mouse:** open the menu and click **Resume**.

![The world paused: the pause menu with Resume highlighted over the darkened town, the courier stopped by the right wall](../../docs/img/01/step-06-game.png)

**If it goes wrong:** *Esc darkens the screen, but then nothing responds,
not even Esc.* `PauseMenu`'s **Process > Mode** is still **Inherit**, so the
menu paused along with the game. Set it to **Always**.

**Solution:** [solutions/step-06/](solutions/step-06/)

### Step 7: Options

**Goal:** an Options screen, opened from the title and from the pause menu,
with Master, Music and Effects volumes, a Fullscreen switch and a Large text
switch; the choices are saved to `user://settings.cfg` and come back after a
restart.

**Nodes and settings:**

1. **Audio buses.** Click **Audio** at the bottom of the editor and click
   **Add Bus** twice. Double-click each new bus's name and rename them
   `Music` and `SFX`. Each one sends to Master, as its menu at the bottom
   shows. Godot saves the buses in `res://default_bus_layout.tres`.
2. **The Settings autoload.** In the FileSystem dock, right-click `scripts`,
   choose **Create New > Script...**, set **Inherits** to `Node`, **Template**
   to **Object: Empty** and **Path** to `res://scripts/settings.gd`, and
   click **Create**. Fill it with the code below. Then open **Project >
   Project Settings > Globals > Autoload**, click **Select Script/Scene**,
   pick `scripts/settings.gd` and click **Open**. Godot adds it at once and
   names it after the file: `Settings`, with **Global Variable** ticked.

   ![Project Settings on the Globals tab, Autoload page: one row, boxed, reads Settings, res://scripts/settings.gd, with Global Variable ticked](../../docs/img/01/step-07-autoload.png)
3. **The options scene.** Choose **Scene > New Scene**, click **User
   Interface**, rename the Control `Options` and drag
   `assets/ui/ui_kit.tres` onto its **Theme**. Add:
   - a **ColorRect** named `Dim`: **Full Rect**, **Color** `14184799`.
   - a **PanelContainer** named `Panel`: in the Inspector set **Layout >
     Anchors Preset** to **Center**, then **Position** (76, 6) and **Size**
     (168, 168).
   - a **ScrollContainer** child of `Panel` named `Scroll`: **Custom Minimum
     Size** (160, 160), **Follow Focus** on, and **Scroll > Horizontal**
     set to **Disabled**.
   - a **VBoxContainer** child of `Scroll` named `Menu`: **Container Sizing
     > Horizontal** with **Expand** ticked, **Separation** 4, and
     `scripts/menu_buttons.gd` dragged onto it.

   Give `Menu` these children, in this order. Each slider has **Max Value**
   1 and **Step** 0.05:

   | Node | Name | Text or value |
   | --- | --- | --- |
   | Label | `Heading` | `Options`, **Horizontal Alignment** Center |
   | Label | `MasterLabel` | `Master` |
   | HSlider | `Master` | **Value** 1 |
   | Label | `MusicLabel` | `Music` |
   | HSlider | `Music` | **Value** 0.8 |
   | Label | `EffectsLabel` | `Effects` |
   | HSlider | `Effects` | **Value** 0.8 |
   | CheckButton | `Fullscreen` | `Fullscreen` |
   | CheckButton | `LargeText` | `Large text` |
   | Button | `Back` | `Back` |

   Attach a new script to `Options` with **Path** `res://scripts/options.gd`
   and save the scene as `res://scenes/options.tscn`.

   ![The options scene in the editor: the Scene dock shows Options, Dim, Panel, Scroll (boxed), Menu and its ten children; the 2D view shows the panel with the three sliders, two switches and Back; the Inspector's Follow Focus, ticked, is boxed](../../docs/img/01/step-07-options.png)
4. **The title.** Open `title.tscn`.
   - Select `Menu` and set **Layout > Anchors Preset** to **Center**, then
     **Position** (110, 62). Set `Logo`'s **Position** to (117, 12). Large
     text makes the menu taller, and a menu anchored to the centre grows up
     and down evenly instead of off the bottom of the screen.
   - Select `Menu/Options` and switch **Disabled** off.
   - Add an **AudioStreamPlayer** child of `Title` named `Music`, with
     **Stream** `assets/audio/music_town.wav`, **Autoplay** on and **Bus**
     `Music`.
   - Drag `scenes/options.tscn` onto `Title`, so it is the last child, and
     click the eye next to it to hide it while you edit.

   ![The title scene: Menu is selected and boxed in the Scene dock, below it Music and the hidden Options; the Inspector shows Layout Mode Anchors and, boxed, Anchors Preset Center, with Size (100, 84) and Position (110, 62)](../../docs/img/01/step-07-anchor.png)
5. **The pause menu.** Open `pause_menu.tscn`. Set `Panel`'s **Anchors
   Preset** to **Center** and its **Position** back to (100, 36). Switch
   **Disabled** off on `Options`. Drag `scenes/options.tscn` onto
   `PauseMenu` and hide it with its eye.
6. **The world.** Open `world.tscn` and add an **AudioStreamPlayer** named
   `Music` like the title's, and also set its **Node > Process > Mode** to
   **Always**, so the music keeps playing under the pause menu.

**Code:** create `scripts/settings.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## The player's options: volumes, fullscreen and text size. They are saved in
## user://settings.cfg and applied when the game starts. An autoload: every
## scene reaches it as Settings.

const BUSES: Array[StringName] = [&"Master", &"Music", &"SFX"]
const NORMAL_TEXT := 10
const LARGE_TEXT := 20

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


## Reads the saved options. A missing file or value keeps the default.
func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(path) != OK:
		return
	for bus in BUSES:
		volumes[bus] = clampf(config.get_value("audio", bus, volumes[bus]), 0.0, 1.0)
	fullscreen = config.get_value("display", "fullscreen", fullscreen)
	large_text = config.get_value("display", "large_text", large_text)


## Writes the options, keeping any other sections already in the file.
func save_settings() -> void:
	var config := ConfigFile.new()
	config.load(path)
	for bus in BUSES:
		config.set_value("audio", bus, volumes[bus])
	config.set_value("display", "fullscreen", fullscreen)
	config.set_value("display", "large_text", large_text)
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
```

Replace everything in `scripts/options.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name OptionsScreen
extends Control
## The options screen, opened over the title or the pause menu. Each change
## applies at once, and closing the screen saves them all.

signal closed

@onready var _menu: MenuButtons = $Panel/Scroll/Menu
@onready var _master: HSlider = $Panel/Scroll/Menu/Master
@onready var _music: HSlider = $Panel/Scroll/Menu/Music
@onready var _sfx: HSlider = $Panel/Scroll/Menu/Effects
@onready var _fullscreen: CheckButton = $Panel/Scroll/Menu/Fullscreen
@onready var _large_text: CheckButton = $Panel/Scroll/Menu/LargeText
@onready var _back: Button = $Panel/Scroll/Menu/Back


func _ready() -> void:
	hide()
	_master.value_changed.connect(_on_volume_changed.bind(&"Master"))
	_music.value_changed.connect(_on_volume_changed.bind(&"Music"))
	_sfx.value_changed.connect(_on_volume_changed.bind(&"SFX"))
	_fullscreen.toggled.connect(_on_fullscreen_toggled)
	_large_text.toggled.connect(_on_large_text_toggled)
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
```

`MenuButtons` now takes sliders as well as buttons, and plays its sounds on
the SFX bus. Replace everything in `scripts/menu_buttons.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name MenuButtons
extends VBoxContainer
## A column of menu items, buttons and sliders, that the keyboard, a
## controller and the mouse all reach. The focused button slides right (a
## focused slider lights its grabber instead), the mouse moves the focus, and
## the focus wraps from the last item to the first, skipping disabled buttons.
## Other children, such as labels, are left alone.
## While the mouse is in use nothing is picked out for the player: an item
## lights only when the pointer is on it. The first key or controller press
## after that picks out the menu's first item.

## How far the focused button slides right, in pixels.
const SLIDE := 4.0
## How long the slide takes, in seconds.
const SLIDE_TIME := 0.08

const MOVE_SOUND: AudioStream = preload("res://assets/audio/ui_move.wav")
const CONFIRM_SOUND: AudioStream = preload("res://assets/audio/ui_confirm.wav")
const BACK_SOUND: AudioStream = preload("res://assets/audio/ui_back.wav")

# Made once the menu is ready, so a menu that never joins the tree makes none.
@onready var _sound := AudioStreamPlayer.new()
var _focused: Control = null
var _slides: Dictionary[Control, Tween] = {}
# True after the mouse was the last thing used, in any menu.
static var _mouse_in_use := false
# The menu the player is in: the one that last took the focus.
static var _current: MenuButtons = null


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
## isn't disabled, without the move sound. While the mouse is in use it
## focuses nothing.
func focus_first() -> void:
	_current = self
	_focused = null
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


# The children the player can focus: buttons of every kind, and sliders.
func _items() -> Array[Control]:
	var items: Array[Control] = []
	for child in get_children():
		if child is BaseButton or child is Range:
			items.append(child)
	return items


func _is_disabled(item: Control) -> bool:
	return item is BaseButton and (item as BaseButton).disabled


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
	if _focused != null and _focused != item:
		_play(MOVE_SOUND)
	_focused = item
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

The title opens the options screen, and gives the Options button the focus
back when it closes. Replace everything in `scripts/title.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Control

const WORLD_SCENE := "res://scenes/world.tscn"
## How long the screen takes to fade to black before the game starts.
const FADE_TIME := 0.25

@onready var _menu: MenuButtons = $Menu
@onready var _new_game: Button = $Menu/NewGame
@onready var _options_button: Button = $Menu/Options
@onready var _quit: Button = $Menu/Quit
@onready var _options: OptionsScreen = $Options


func _ready() -> void:
	_new_game.pressed.connect(_on_new_game_pressed)
	_options_button.pressed.connect(_options.open)
	_options.closed.connect(_options_button.grab_focus)
	_quit.pressed.connect(_on_quit_pressed)
	_menu.focus_first()


func _on_new_game_pressed() -> void:
	# Stop the menu so a second press can't start the game twice.
	_menu.process_mode = Node.PROCESS_MODE_DISABLED
	var fade := create_tween()
	fade.tween_property(self, "modulate", Color.BLACK, FADE_TIME)
	await fade.finished
	get_tree().change_scene_to_file(WORLD_SCENE)


func _on_quit_pressed() -> void:
	get_tree().quit()
```

The pause menu does the same. Replace everything in `scripts/pause_menu.gd`
with this:

```gdscript
# SPDX-License-Identifier: MIT
extends CanvasLayer
## The pause menu. Its Process Mode is Always, so it keeps working while the
## rest of the game is paused.

const TITLE_SCENE := "res://scenes/title.tscn"

@onready var _menu: MenuButtons = $Dim/Panel/Menu
@onready var _resume: Button = $Dim/Panel/Menu/Resume
@onready var _options_button: Button = $Dim/Panel/Menu/Options
@onready var _return_to_title: Button = $Dim/Panel/Menu/ReturnToTitle
@onready var _options: OptionsScreen = $Options


func _ready() -> void:
	hide()
	_resume.pressed.connect(close)
	_options_button.pressed.connect(_options.open)
	_options.closed.connect(_options_button.grab_focus)
	_return_to_title.pressed.connect(_on_return_to_title_pressed)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		if visible:
			close()
		else:
			open()
		get_viewport().set_input_as_handled()
	elif visible and event.is_action_pressed(&"ui_cancel"):
		close()
		get_viewport().set_input_as_handled()


## Pauses the game and shows the menu.
func open() -> void:
	show()
	get_tree().paused = true
	_menu.focus_first()


## Hides the menu and lets the game run again.
func close() -> void:
	hide()
	get_tree().paused = false


func _on_return_to_title_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(TITLE_SCENE)
```

**Why it works:** every sound plays on a *bus*, and a bus's volume scales
everything on it, so one slider turns all the music down at once. An
*autoload* is a node Godot adds before the first scene and keeps for the
whole game; any script can use it by its name, `Settings`, and it applies the
saved options before the title appears. A `ConfigFile` writes sections and
keys to a text file in `user://`, a folder Godot keeps for each game. Every
menu shares the `ui_kit.tres` Theme, so changing its default font size
resizes them all; menus anchored to the centre grow evenly, and the options
list scrolls to whichever item has the focus.

**Screenshot:** ![The title scene with Music selected and boxed; the Audio panel at the bottom shows the Master, Music and SFX buses, with the Music and SFX names boxed, and the Inspector's Bus field, boxed, reads Music](../../docs/img/01/step-07.png)

The Audio panel opens from the **Audio** tab at the bottom of the editor. The
Music player's **Bus** field lists the buses you added.

**Checkpoint:** press **F5**. The town tune plays on the title.

- Choose **Options**. The Master slider's knob lights up gold. Press
  **Down** to Music and **Left** a few times: the tune gets quieter. Effects
  changes the menu sounds the same way.
- Switch on **Large text**: the options screen and, once you go back, the
  title double in size and still fit on the screen. Switch it off again.
  **Fullscreen** fills the screen; switch it off the same way.
- Press **Esc** or **B**, or choose **Back**: the options close and the
  Options button has the focus again.
- Close the game and press **F5** again: the music is as loud as you left
  it.
- Start a game and pause it: **Options** in the pause menu opens the same
  screen, and the tune keeps playing under it.

![The options screen over the title: Options, then the Master, Music and Effects sliders, Master's knob lit gold, then the Fullscreen and Large text switches and Back](../../docs/img/01/step-07-game.png)

![The title screen with large text: the logo, and New Game, Continue, Options and Quit at twice the size, still on the screen](../../docs/img/01/step-07-game-large.png)

**If it goes wrong:** *the game stops with `Identifier "Settings" not
declared in the current scope` in `options.gd`.* The autoload is missing or
has another name. Open **Project > Project Settings > Globals > Autoload**
and add `scripts/settings.gd` with the name `Settings`.

**Solution:** [solutions/step-07/](solutions/step-07/)

### Step 8: Save slots

**Goal:** three save slots: **Save** in the pause menu writes the run to its
slot, **New Game** and **Continue** pick a slot, and a save cut off halfway
never costs the player their last good one.

**Nodes and settings:**

1. **The Game autoload.** Create `scripts/game.gd` the way you created
   `settings.gd` (**Inherits** `Node`, **Template** **Object: Empty**) and
   fill it with the code below. Then, in **Project > Project Settings >
   Globals > Autoload**, click **Select Script/Scene**, pick
   `scripts/game.gd` and click **Open**. Godot names it `Game`.

   ![Project Settings on the Globals tab, Autoload page: two rows, Settings and, boxed, Game, res://scripts/game.gd, both with Global Variable ticked](../../docs/img/01/step-08-autoload.png)
2. **The slot picker scene.** Choose **Scene > New Scene**, click **User
   Interface**, rename the Control `SlotPicker` and drag
   `assets/ui/ui_kit.tres` onto its **Theme**. Add:
   - a **ColorRect** named `Dim`: **Full Rect**, **Color** `14184799`.
   - a **PanelContainer** named `Panel`: **Layout > Anchors Preset**
     **Center**, then **Position** (90, 40) and **Size** (140, 100).
   - a **VBoxContainer** child of `Panel` named `Menu`: **Separation** 4,
     and `scripts/menu_buttons.gd` dragged onto it.

   Give `Menu` these children, in this order:

   | Node | Name | Text |
   | --- | --- | --- |
   | Label | `Heading` | `New Game`, **Horizontal Alignment** Center |
   | Button | `Slot1` | `Slot 1: empty` |
   | Button | `Slot2` | `Slot 2: empty` |
   | Button | `Slot3` | `Slot 3: empty` |
   | Button | `Back` | `Back` |

   The script rewrites the heading and the slot texts each time the picker
   opens. Attach a new script to `SlotPicker` with **Path**
   `res://scripts/slot_picker.gd` and save the scene as
   `res://scenes/slot_picker.tscn`.
3. **The title.** Open `title.tscn`, drag `scenes/slot_picker.tscn` onto
   `Title` so it is the last child, and hide it with its eye. Leave
   **Disabled** on for `Continue`: the script turns it on when a save
   exists.

   ![The title scene: SlotPicker, the last child of Title, is selected and boxed in the Scene dock with its eye closed; the Inspector's Visible, unticked, is boxed](../../docs/img/01/step-08-title.png)
4. **The pause menu.** Open `pause_menu.tscn`, select `Save` and switch
   **Disabled** off.

   ![The pause menu scene: Save is selected and boxed in the Scene dock, and the Inspector's Disabled, unticked, is boxed](../../docs/img/01/step-08-pause.png)

**Code:** create `scripts/game.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## The run being played and its three save slots, user://saves/slot_1.json to
## slot_3.json. A save is written to slot_N.json.tmp first and then renamed
## over slot_N.json, and the good save it replaces is kept as slot_N.json.bak.
## A crash while writing never leaves a half-written save, and a slot whose
## main file is missing or broken loads its .bak. An autoload, reached as Game.

## The save format's version. A save from a later version counts as broken.
const VERSION := 1
const SLOTS := 3

## Where the saves go. The tests point it at a folder of their own.
var save_dir := "user://saves"
## The slot this run saves to, 1 to 3.
var slot := 1
## The run's state, saved and loaded whole.
var state: Dictionary = default_state()


## A new run's state. A new run has no "courier" position yet, so the courier
## starts where the world scene puts them. A save that is missing a key gets
## the key's value from here when it loads.
static func default_state() -> Dictionary:
	return {}


## Starts a new run that will save to a slot.
func new_run(to_slot: int) -> void:
	slot = to_slot
	state = default_state()


func slot_path(n: int) -> String:
	return "%s/slot_%d.json" % [save_dir, n]


## Saves the run to its slot. Returns OK, or the error that stopped it.
func save_run() -> Error:
	DirAccess.make_dir_recursive_absolute(save_dir)
	var path := slot_path(slot)
	var data := {"version": VERSION, "saved_at": Time.get_datetime_string_from_system(), "state": state}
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
	var data := _read(slot_path(n))
	if data.is_empty():
		data = _read(slot_path(n) + ".bak")
	if data.is_empty():
		return false
	slot = n
	state = default_state()
	state.merge(data["state"], true)
	return true


## When the slot was last saved, as "2026-12-05T14:03:00", or "" if the slot
## has no good save.
func saved_at(n: int) -> String:
	for path: String in [slot_path(n), slot_path(n) + ".bak"]:
		var data := _read(path)
		if not data.is_empty():
			return str(data.get("saved_at", ""))
	return ""


func has_any_save() -> bool:
	for n in range(1, SLOTS + 1):
		if saved_at(n) != "":
			return true
	return false


# A save file's contents if it is good: JSON holding a version this game
# knows and a state. A missing or broken file gives an empty Dictionary.
func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or json.data is not Dictionary:
		return {}
	var data: Dictionary = json.data
	var version: Variant = data.get("version")
	if version is not float or version < 1 or version > VERSION:
		return {}
	if data.get("state") is not Dictionary:
		return {}
	return data
```

Create `scripts/slot_picker.gd` with this:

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
## the slots with a save.
func open(for_new_game: bool) -> void:
	_heading.text = "New Game" if for_new_game else "Continue"
	for i in _slots.size():
		var saved := Game.saved_at(i + 1)
		# "2026-12-05T14:03:00" shows as "12-05 14:03".
		var when := saved.substr(5, 11).replace("T", " ") if saved != "" else "empty"
		_slots[i].text = "Slot %d: %s" % [i + 1, when]
		_menu.set_button_enabled(_slots[i], for_new_game or saved != "")
	show()
	_menu.focus_first()


func close() -> void:
	hide()
	closed.emit()


func _on_slot_pressed(slot: int) -> void:
	hide()
	chosen.emit(slot)
```

New Game and Continue now open the slot picker, and the game starts once a
slot is chosen. Replace everything in `scripts/title.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Control

const WORLD_SCENE := "res://scenes/world.tscn"
## How long the screen takes to fade to black before the game starts.
const FADE_TIME := 0.25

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
	_options.closed.connect(_options_button.grab_focus)
	_quit.pressed.connect(_on_quit_pressed)
	_menu.set_button_enabled(_continue, Game.has_any_save())
	_menu.focus_first()


func _open_slot_picker(for_new_game: bool) -> void:
	_for_new_game = for_new_game
	_slot_picker.open(for_new_game)


func _on_slot_picker_closed() -> void:
	(_new_game if _for_new_game else _continue).grab_focus()


func _on_slot_chosen(slot: int) -> void:
	if _for_new_game:
		Game.new_run(slot)
	elif not Game.load_run(slot):
		_continue.grab_focus()
		return
	# Stop the menu so a second press can't start the game twice.
	_menu.process_mode = Node.PROCESS_MODE_DISABLED
	var fade := create_tween()
	fade.tween_property(self, "modulate", Color.BLACK, FADE_TIME)
	await fade.finished
	get_tree().change_scene_to_file(WORLD_SCENE)


func _on_quit_pressed() -> void:
	get_tree().quit()
```

The pause menu gets a name other scripts can use as a type, `PauseMenu`, and
a `save_requested` signal for its Save button. Replace everything in
`scripts/pause_menu.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name PauseMenu
extends CanvasLayer
## The pause menu. Its Process Mode is Always, so it keeps working while the
## rest of the game is paused. Save asks the world to save the run, because
## only the world knows where everything is.

signal save_requested

const TITLE_SCENE := "res://scenes/title.tscn"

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
	_save.pressed.connect(save_requested.emit)
	_return_to_title.pressed.connect(_on_return_to_title_pressed)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		if visible:
			close()
		else:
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


## Says in the heading whether the save worked.
func show_saved(ok: bool) -> void:
	_heading.text = "Saved" if ok else "Save failed"


func _on_return_to_title_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(TITLE_SCENE)
```

The world answers the pause menu's signal, and puts the courier back where
a loaded run left them. Replace everything in `scripts/world.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D

const ACTIONS: Array[StringName] = [
	&"move_left", &"move_right", &"move_up", &"move_down", &"interact", &"pause",
]

@onready var _action_label: Label = $ActionLabel
@onready var _courier: CharacterBody2D = $Courier
@onready var _pause_menu: PauseMenu = $PauseMenu


func _ready() -> void:
	_pause_menu.save_requested.connect(_on_save_requested)
	# A loaded run puts the courier back where they were saved.
	if Game.state.has("courier"):
		var at: Array = Game.state["courier"]
		_courier.position = Vector2(at[0], at[1])


func _process(_delta: float) -> void:
	var pressed := PackedStringArray()
	for action in ACTIONS:
		if Input.is_action_pressed(action):
			pressed.append(action)
	if pressed.is_empty():
		_action_label.text = "Press a key or a button"
	else:
		_action_label.text = ", ".join(pressed)


func _on_save_requested() -> void:
	Game.state["courier"] = [_courier.position.x, _courier.position.y]
	_pause_menu.show_saved(Game.save_run() == OK)
```

**Why it works:** `JSON.stringify` turns the run's Dictionary into text that
`FileAccess` writes to `user://saves`, and `JSON.parse` turns it back. The
new save goes to a `.tmp` file first; only once it is written whole does the
good save it replaces become `.bak` and the `.tmp` become `slot_1.json`. A
rename happens all at once, so a crash while writing never leaves half a
save: it leaves the old `slot_1.json`, or, between the two renames, no
`slot_1.json` but its `.bak`. `_read` turns down a file that is missing, isn't
JSON or has no `version` this game knows, so then the `.bak` loads instead. The pause menu doesn't know where the courier is, so it only asks,
with a signal, and the world, which holds the courier, does the saving.

**Screenshot:** ![The slot picker scene: Slot1, Slot2, Slot3 and Back are boxed in the Scene dock under Panel and Menu; the 2D view shows the New Game heading and the three empty slots above Back; Slot1 is selected and its Text, Slot 1: empty, is boxed in the Inspector](../../docs/img/01/step-08.png)

**Checkpoint:** press **F5**.

- **Continue** is greyed out: there are no saves yet. Choose **New Game**:
  the picker shows three empty slots. Press **Esc** or **B**: it closes and
  New Game has the focus again.
- Choose **New Game** again, then **Slot 1**. Walk somewhere, press **Esc**
  or **Start**, and choose **Save**: the heading says **Saved**.
- Choose **Return to Title**. **Continue** works now; choose it. Only Slot 1
  can be picked, and it shows the month, day and time you saved. Choose it:
  the courier stands where you saved.
- Choose **Project > Open User Data Folder** in the editor and open
  `saves`. `slot_1.json` is plain text: a `version`, the time and the
  courier's position. Pause and save once more in the game, and
  `slot_1.json.bak` appears: the save before the last one.
- Close the game, open `slot_1.json` in Notepad, type some letters at the
  very start and save it. Press **F5** and continue Slot 1: the courier
  stands where the `.bak` save put them.

![The slot picker over the title, headed Continue: Slot 1: 12-05 09:30 is focused, Slot 2: empty is greyed out, then Slot 3: 12-04 18:12 and Back](../../docs/img/01/step-08-game.png)

![The world, paused after a save: the pause menu's heading reads Saved and the Save button has the focus; the courier stands by the right wall](../../docs/img/01/step-08-game-saved.png)

**If it goes wrong:** *the game stops with `Could not find type "SlotPicker"
in the current scope` in `title.gd`.* The first lines of `slot_picker.gd`
must be the licence comment and then `class_name SlotPicker`, which gives the
script that name. Check the spelling and save the script. The same goes for
`PauseMenu` in `pause_menu.gd`.

**Solution:** [solutions/step-08/](solutions/step-08/)

## Part 2: the delivery run

### Step 9: The town

**Goal:** a town of roads, houses, fences and trees replaces the test walls.
The courier can't walk through houses or fences, roofs and trees hide the
courier behind them, and the camera follows the courier but never shows past
the edge of the town.

**Nodes and settings:**

1. **The tree scene.** Choose **Scene > New Scene**, click **Other Node**,
   pick **StaticBody2D** and rename it `Tree`. Give it three children:
   - a **Sprite2D** named `Shadow`: **Texture** `assets/art/town_shadows.png`,
     **Region > Enabled** on and **Rect** (96, 0, 48, 16).
   - a **Sprite2D** named `Sprite`: **Texture**
     `assets/art/town_props_summer.png`, **Offset** (0, -25), **Region >
     Enabled** on and **Rect** (96, 128, 48, 64).
   - a **CollisionShape2D** named `Trunk`: **Shape** a new
     **RectangleShape2D** with **Size** (10, 6), and **Position** (0, -3).

   Save it as `res://scenes/tree.tscn`.

   ![The tree scene: Tree, Shadow, Sprite (boxed) and Trunk in the Scene dock; the 2D view shows the tree standing on its shadow with the trunk's collision box at the origin; the Inspector's Offset (0, -25) and Region Rect (96, 128, 48, 64) are boxed](../../docs/img/01/step-09-tree.png)
2. **Clear the test room.** Open `world.tscn` and delete `ActionLabel`,
   `WallLeft` and `WallRight`. Click the eye next to `PauseMenu` to hide it:
   it covers the map while you paint, and the game shows it when it's
   needed.
3. **The TileSet.** Add a **TileMapLayer** child of `World` named `Ground`.
   In the Inspector, click **Tile Set** and choose **New TileSet**, then
   click the new TileSet: the **TileSet** panel opens at the bottom. Drag
   `assets/art/town_ground_summer.png` from the FileSystem dock into the
   panel's list of tile sources. Godot offers to create the tiles in the
   picture; click **Yes**. Do the same with `town_walls_summer.png`. Then
   click the arrow next to **Tile Set** in the Inspector, choose **Save
   As...** and save it as `res://scenes/town_tiles.tres`.
4. **Solid tiles.** Click the Tile Set in the Inspector to show the
   TileSet's own settings, open **Physics Layers** and click **Add
   Element**. In the TileSet panel, select `town_walls_summer`, click
   **Paint**, open **Select a property editor** and choose **Physics Layer
   0**. The square under it is the shape each click paints: the whole tile.
   Click these tiles, and each turns blue:
   - the fourth row's wall pieces, window and door top;
   - the fifth row's wall base pieces and the door;
   - the three fence pieces: the rail, the upright and the post.

   Leave the roofs alone: the courier can walk behind a house, under its
   roof.

   ![The TileSet panel's Paint tool on town_walls_summer with Physics Layer 0 chosen (boxed): the square shape is shown on the left, and the walls, bases, door, window and fences are tinted blue in the atlas](../../docs/img/01/step-09-physics.png)
5. **Sorting houses.** Still in **Paint**, choose **Y Sort Origin** from the
   property list. Under **Painting**, set **Y Sort Origin** to 64 and click
   the top row of roof tiles. Set 48 and click the middle roof row, 32 for
   the roof's bottom row, and 16 for the fourth row's wall pieces, window
   and door top. Each number is that tile's distance, in pixels, above the
   house's base row.

   ![The TileSet panel's Paint tool with Y Sort Origin chosen (boxed): the atlas shows 64 on the top roof row, 48 on the middle row, 32 on the bottom roof row and 16 on the wall pieces, window and door top](../../docs/img/01/step-09-ysort.png)
6. **Town and Walls.** Add a **Node2D** child of `World` named `Town` and
   switch on its **Ordering > Y Sort Enabled**. Add a **TileMapLayer** child
   of `Town` named `Walls`, switch on its **Y Sort Enabled** too, and drag
   `scenes/town_tiles.tres` from the FileSystem dock onto its **Tile Set**.
   Drag `Courier` onto `Town`, and set its **Position** to (328, 200), the
   crossroads. `World`'s children are now `Ground`, `Town`, `Music` and
   `PauseMenu`.

   ![The world scene with Town selected: Ground, Town and Walls are boxed in the Scene dock, the trees below them; the Inspector's Y Sort Enabled, ticked, is boxed](../../docs/img/01/step-09-world.png)
7. **Paint the town.** Select `Ground`: the **TileMap** panel opens at the
   bottom, with the tile sources on the left and the tools along its top
   (**Paint**, **Line**, **Rect** and **Bucket**, boxed below; hold the
   mouse over an icon to see its name). Click
   a tile in the atlas, then click or drag in the 2D view. Drag over
   several tiles in the atlas to paint them all at once; the **Rect** tool
   repeats them across the rectangle. Right-click erases.

   ![The TileMap panel with Walls selected (boxed in the Scene dock) and town_walls_summer shown in the atlas; the Paint, Line, Rect and Bucket tools are boxed](../../docs/img/01/step-09-paint.png)

   Paint this map. The numbers count cells; each cell is 16 pixels, so
   the 2D view's rulers show cell (7, 3) starting at pixel (112, 48).

   ![The whole town with a cell grid, numbered every 5 cells: 40 columns and 24 rows; a road across rows 11 to 13 and a road down columns 19 to 21 meet at a crossroads; four red-roofed houses, 5 cells by 5, at (7, 3), (28, 3), (7, 15) and (28, 15); a fence along row 1, row 23 and columns 0 and 39; twelve trees; the courier at the crossroads](../../docs/img/01/step-09-game-map.png)

   | Layer | Tiles (in the atlas) | Cells (column, row) |
   | --- | --- | --- |
   | Ground | plain grass (top right) | **Rect** from (0, 0) to (39, 23) |
   | Ground | grass with flowers, grass with a tuft (below it) | a few dozen single cells, off the roads |
   | Ground | the path square's top, middle and bottom tiles (middle column) | **Rect** from (0, 11) to (39, 13) |
   | Ground | the path square's left, middle and right tiles (middle row) | **Rect** from (19, 0) to (21, 23) |
   | Ground | the path's middle tile | **Rect** from (19, 11) to (21, 13) |
   | Ground | the four inner corners (the square with grass in its middle) | (19, 11) grass top left, (21, 11) top right, (19, 13) bottom left, (21, 13) bottom right |
   | Walls | the fence rail | **Line** along row 1 and row 23, columns 1 to 38 |
   | Walls | the fence upright | **Line** down columns 0 and 39, rows 2 to 22 |
   | Walls | the fence post | (0, 1), (39, 1), (0, 23), (39, 23) |
   | Walls | a house, 5 by 5 | top left cells (7, 3), (28, 3), (7, 15), (28, 15) |

   Build the first house in four strokes: with the **Rect** tool, drag over
   the atlas's middle column of roof and wall tiles (5 tiles tall) and
   fill the house's 5 × 5 cells; click the left column of house tiles in at
   the house's left side, and the right column at its right side; then
   paint the two windows and the door's top on the fourth row and the door
   on the fifth, in the middle. For the other three houses, choose the
   **Selection** tool (the arrow left of **Paint**), drag over the house,
   press **Ctrl+C**, then **Ctrl+V** and click where it goes.
8. **Trees.** Drag `scenes/tree.tscn` onto `Town` and set its **Position**.
   Press **Ctrl+D** to duplicate it for the next one. There are twelve:
   (48, 64), (232, 72), (272, 120), (384, 80), (592, 72), (600, 144),
   (48, 272), (232, 264), (264, 344), (384, 272), (592, 264) and
   (576, 344).
9. **The camera.** Open `courier.tscn` and add a **Camera2D** child of
   `Courier` named `Camera`. Its defaults are right.

**Code:** the courier gets a name other scripts can use as a type,
`Courier`, and a way to keep its camera inside the town. Replace everything
in `scripts/courier.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Courier
extends CharacterBody2D

## Walking speed in pixels per second.
const SPEED := 80.0

## The way the courier faces: "down", "up", "left" or "right".
var facing := "down"

@onready var _layers: Array[AnimatedSprite2D] = [$Body, $Uniform, $Hair, $Cap]
@onready var _camera: Camera2D = $Camera


func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = direction * SPEED
	move_and_slide()

	if direction != Vector2.ZERO:
		facing = _facing_for(direction)
	var animation := ("walk_" if direction != Vector2.ZERO else "idle_") + facing
	for layer in _layers:
		layer.play(animation)


## Keeps the camera inside a rectangle, in pixels: the edges of the town.
func set_camera_limits(rect: Rect2i) -> void:
	_camera.limit_left = rect.position.x
	_camera.limit_top = rect.position.y
	_camera.limit_right = rect.end.x
	_camera.limit_bottom = rect.end.y


func _facing_for(direction: Vector2) -> String:
	if absf(direction.x) > absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"
```

The world no longer shows the action label. It measures the ground and
gives the courier's camera its limits. Replace everything in
`scripts/world.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D

@onready var _ground: TileMapLayer = $Ground
@onready var _courier: Courier = $Town/Courier
@onready var _pause_menu: PauseMenu = $PauseMenu


func _ready() -> void:
	_pause_menu.save_requested.connect(_on_save_requested)
	# The camera follows the courier, but never past the edges of the ground.
	var cells := _ground.get_used_rect()
	var tile_size := _ground.tile_set.tile_size
	_courier.set_camera_limits(Rect2i(cells.position * tile_size, cells.size * tile_size))
	# A loaded run puts the courier back where they were saved.
	if Game.state.has("courier"):
		var at: Array = Game.state["courier"]
		_courier.position = Vector2(at[0], at[1])


func _on_save_requested() -> void:
	Game.state["courier"] = [_courier.position.x, _courier.position.y]
	_pause_menu.show_saved(Game.save_run() == OK)
```

**Why it works:** a TileMapLayer draws a grid of tiles from a TileSet, and
the TileSet's physics layer gives each painted tile a collision shape that
the courier's `move_and_slide` stops at, as it did at the test walls. With
**Y Sort Enabled**, `Town` draws its children from the top of the screen
down by their position, so whoever stands lower is drawn in front. `Walls`
joins in tile by tile, and each tile's **Y Sort Origin** moves its sorting
point down to the house's base row, so a courier behind a house is drawn
under the whole house. The camera is a child of the courier and follows
them; `get_used_rect()` gives the painted cells, and times the tile size
that is the town in pixels, where the camera's limits stop it.

**Screenshot:** ![The TileSet panel at the bottom of the editor: the tile sources list (boxed) holds town_ground_summer and town_walls_summer, the walls atlas is shown with its tiles outlined, and the Inspector's Tile Set (boxed) is the town TileSet](../../docs/img/01/step-09.png)

**Checkpoint:** press **F5** and start a **New Game** (a save from step 8
would put the courier where the test room was, which may now be inside a
house).

- The courier stands at the crossroads, and the view follows as they walk.
- Walk into a house or a fence: the courier stops.
- Walk up behind a house: the roof hides all but the courier's head. Walk
  behind a tree and its leaves cover them; in front of it, the courier
  covers the trunk.
- Walk into a corner of the town: the camera stops at the edge, with no
  grey beyond the map, and the courier walks on to the fence.

![The courier behind a house, facing up: the red roof hides all but their head and cap; trees and the fence around](../../docs/img/01/step-09-game.png)

![The courier in the top left corner by the fence: the view stops at the edge of the town, so the courier stands near the screen's corner instead of its middle](../../docs/img/01/step-09-game-edge.png)

**If it goes wrong:** *the courier walks through houses.* The wall tiles
have no collision. Open the TileSet panel, select `town_walls_summer`, click
**Paint** and choose **Physics Layer 0**: every wall, base, door, window
and fence tile must be tinted blue. Click any that aren't. If the TileSet
has no **Physics Layer 0** to choose, add it first: step 4's **Add
Element**.

**Solution:** [solutions/step-09/](solutions/step-09/)

### Step 10: Parcels and mailboxes

**Goal:** eight parcels in four colours lie around the town. The courier
picks one up by walking onto it and delivers it by pressing interact at the
mailbox of its colour, while a bar at the top counts the deliveries and shows
what the courier carries.

**Nodes and settings:**

1. **The parcel scene.** Choose **Scene > New Scene**, click **Other Node**,
   pick **Area2D** and rename it `Parcel`. Give it three children:
   - a **Sprite2D** named `Shadow`: **Texture**
     `assets/art/town_shadows.png`, **Region > Enabled** on and **Rect**
     (0, 0, 48, 16), the small shadow.
   - a **Sprite2D** named `Sprite`: **Texture**
     `assets/art/town_props_summer.png`, **Offset** (0, -25), **Region >
     Enabled** on and **Rect** (0, 0, 48, 64), the red parcel.
   - a **CollisionShape2D** named `Shape`: **Shape** a new
     **CircleShape2D** with **Radius** 8, and **Position** (0, -6).

   Right-click `Parcel`, choose **Attach Script**, set **Path** to
   `res://scripts/parcel.gd` and click **Create**. Save the scene as
   `res://scenes/parcel.tscn`.
2. **The mailbox scene.** Choose **Scene > New Scene**, click **Other
   Node**, pick **StaticBody2D** and rename it `Mailbox`. Give it:
   - a `Shadow` exactly like the parcel's.
   - a `Sprite` like the parcel's, but with **Rect** (0, 64, 48, 64), the
     red mailbox.
   - a **CollisionShape2D** named `Post`: a new **RectangleShape2D** with
     **Size** (8, 4), and **Position** (0, -2). The courier bumps into it.
   - an **Area2D** named `Reach`, and under it a **CollisionShape2D** named
     `Shape`: a new **CircleShape2D** with **Radius** 18, and **Position**
     (0, -4). The courier can use the mailbox while standing in this circle.

   Attach a new script, `res://scripts/mailbox.gd`, to `Mailbox` and save
   the scene as `res://scenes/mailbox.tscn`.

   ![The mailbox scene: Post and Reach are boxed in the Scene dock, with Reach's Shape selected; the 2D view shows the red mailbox, the small Post rectangle at its foot and the large Reach circle around it; the Inspector's Position (0, -4) is boxed](../../docs/img/01/step-10-mailbox.png)
3. **The HUD scene.** Choose **Scene > New Scene**, click **Other Node**,
   pick **CanvasLayer** and rename it `Hud`. Add:
   - a **PanelContainer** child named `Bar`: drag `assets/ui/ui_kit.tres`
     onto its **Theme**, and set its **Position** (under **Layout >
     Transform**) to (4, 4).
   - a **VBoxContainer** child of `Bar` named `Rows`, with **Theme
     Overrides > Constants > Separation** 2. It stacks two rows: the counts,
     and below them the parcels the courier carries.
   - two **HBoxContainer** children of `Rows`: `Counts`, with
     **Separation** 4, and below it `Carried`, with **Separation** 1.

   Give `Counts` these children, in this order:

   | Node | Name | Settings |
   | --- | --- | --- |
   | TextureRect | `ParcelIcon` | **Texture**: **New AtlasTexture**; click it, drag `assets/ui/hud_icons.png` onto its **Atlas** and set **Region** to (0, 0, 12, 12). **Stretch Mode** Keep Centered |
   | Label | `Delivered` | **Text** `Delivered 0/8`, **Vertical Alignment** Center |

   Attach a new script, `res://scripts/hud.gd`, to `Hud` and save the scene
   as `res://scenes/hud.tscn`.

   ![The HUD scene with Bar selected and boxed; ParcelIcon and Delivered are boxed under Rows > Counts, and Carried below Counts; the 2D view shows the blue panel with the parcel icon and "Delivered 0/8"; the Inspector's Theme, ui_kit, is boxed](../../docs/img/01/step-10-hud.png)
4. **The code.** Fill in `parcel.gd`, `mailbox.gd` and `hud.gd` from
   **Code** below now, and save them. A parcel shows a **Colour** in the
   Inspector only once its script has one.
5. **Parcels and mailboxes in the town.** Open `world.tscn`. Drag
   `scenes/parcel.tscn` onto `Town` and set its **Position** and
   **Colour**; press **Ctrl+D** for the next one. Then do the same with
   `scenes/mailbox.tscn`. Godot names them `Parcel`, `Parcel2` and so on:

   | Node | Colour | Position |
   | --- | --- | --- |
   | `Parcel` | red | (560, 104) |
   | `Parcel2` | red | (440, 352) |
   | `Parcel3` | blue | (72, 344) |
   | `Parcel4` | blue | (248, 168) |
   | `Parcel5` | green | (600, 200) |
   | `Parcel6` | green | (120, 40) |
   | `Parcel7` | gold | (408, 152) |
   | `Parcel8` | gold | (40, 120) |
   | `Mailbox` | red | (184, 148) |
   | `Mailbox2` | blue | (520, 148) |
   | `Mailbox3` | green | (184, 340) |
   | `Mailbox4` | gold | (520, 340) |

   ![The world scene zoomed in on the top left house: Parcel4 is selected and boxed in the Scene dock, below Courier, Parcel, Parcel2 and Parcel3; the 2D view shows the blue parcel on the grass and the red mailbox by the house with its Reach circle; the Inspector's Colour, blue, is boxed](../../docs/img/01/step-10-world.png)

   ![The whole town with a cell grid, numbered every 5 cells: a mailbox in front of each house, red at the top left, blue at the top right, green at the bottom left and gold at the bottom right, and eight parcels scattered over the grass, two of each colour](../../docs/img/01/step-10-game-map.png)
6. **Sounds and the HUD.** Add two **AudioStreamPlayer** children of
   `World`: `PickupSound` with **Stream** `assets/audio/sfx_pickup.wav`,
   and `DeliverSound` with **Stream** `assets/audio/sfx_deliver.wav`, both
   with **Bus** SFX. Drag `scenes/hud.tscn` onto `World`. `World`'s
   children are now `Ground`, `Town`, `Music`, `PauseMenu`, `PickupSound`,
   `DeliverSound` and `Hud`.

**Code:** a parcel tells whoever listens when the courier walks onto it.
`@tool` on its first line makes the script run in the editor too, so a
parcel shows its colour as soon as you choose it. Replace everything in
`scripts/parcel.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
@tool
class_name Parcel
extends Area2D
## A parcel lying in the town. The courier picks it up by walking onto it.
## @tool makes the script run in the editor too, so a parcel shows its colour
## there as soon as you choose it in the Inspector.

## Emitted when the courier walks onto the parcel, just before it goes.
signal picked_up(parcel: Parcel)

## The four colours, in the order of the props sheet's columns.
const COLOURS: Array[String] = ["red", "blue", "green", "gold"]

## The mailbox the parcel goes to.
@export_enum("red", "blue", "green", "gold") var colour := "red":
	set(value):
		colour = value
		if is_node_ready():
			_show_colour()

@onready var _sprite: Sprite2D = $Sprite


func _ready() -> void:
	_show_colour()
	add_to_group(&"parcels")
	body_entered.connect(_on_body_entered)


# The parcels are the props sheet's top row, one colour per 48-pixel column.
func _show_colour() -> void:
	_sprite.region_rect.position = Vector2(COLOURS.find(colour) * 48, 0)


func _on_body_entered(body: Node2D) -> void:
	if body is Courier:
		picked_up.emit(self)
		queue_free()
```

A mailbox tells whoever listens when the courier presses interact close to
it. Replace everything in `scripts/mailbox.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
@tool
class_name Mailbox
extends StaticBody2D
## A mailbox that takes parcels of its own colour. When the courier stands
## close and presses interact, it tells whoever listens; the world decides
## whether the courier has a parcel for it.

## Emitted when the courier presses interact close to the mailbox.
signal used(mailbox: Mailbox)

## The parcels the mailbox takes.
@export_enum("red", "blue", "green", "gold") var colour := "red":
	set(value):
		colour = value
		if is_node_ready():
			_show_colour()

# True while the courier stands inside the Reach area.
var _courier_near := false

@onready var _sprite: Sprite2D = $Sprite
@onready var _reach: Area2D = $Reach


func _ready() -> void:
	_show_colour()
	add_to_group(&"mailboxes")
	_reach.body_entered.connect(_on_reach_body_entered)
	_reach.body_exited.connect(_on_reach_body_exited)


func _unhandled_input(event: InputEvent) -> void:
	if _courier_near and event.is_action_pressed(&"interact"):
		used.emit(self)
		get_viewport().set_input_as_handled()


# The mailboxes are the props sheet's second row, below their parcels.
func _show_colour() -> void:
	_sprite.region_rect.position = Vector2(Parcel.COLOURS.find(colour) * 48, 64)


func _on_reach_body_entered(body: Node2D) -> void:
	if body is Courier:
		_courier_near = true


func _on_reach_body_exited(body: Node2D) -> void:
	if body is Courier:
		_courier_near = false
```

The HUD shows the delivered count and builds one small picture per carried
parcel, cut from the props sheet, in the row below. Replace everything in `scripts/hud.gd`
with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The bar at the top left of the screen: how many parcels are delivered,
## and below that a small picture of each parcel the courier carries.

# The props sheet holds the parcel pictures; each parcel is 14 pixels square,
# at (17, 43) in its 48 x 64 cell.
const PROPS: Texture2D = preload("res://assets/art/town_props_summer.png")
const PARCEL_IN_CELL := Rect2(17, 43, 14, 14)

@onready var _delivered: Label = $Bar/Rows/Counts/Delivered
@onready var _carried: HBoxContainer = $Bar/Rows/Carried


## Shows the delivered count, and one picture per carried parcel. The row of
## pictures hides while the courier carries nothing.
func show_parcels(carried: Array, delivered: int, total: int) -> void:
	_delivered.text = "Delivered %d/%d" % [delivered, total]
	_carried.visible = not carried.is_empty()
	for picture in _carried.get_children():
		picture.queue_free()
	for colour: String in carried:
		var texture := AtlasTexture.new()
		texture.atlas = PROPS
		texture.region = PARCEL_IN_CELL
		texture.region.position.x += Parcel.COLOURS.find(colour) * 48
		var picture := TextureRect.new()
		picture.texture = texture
		picture.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		_carried.add_child(picture)
```

A new run now starts with nothing carried and nothing collected. Replace
everything in `scripts/game.gd` with this (only `default_state` changes):

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## The run being played and its three save slots, user://saves/slot_1.json to
## slot_3.json. A save is written to slot_N.json.tmp first and then renamed
## over slot_N.json, and the good save it replaces is kept as slot_N.json.bak.
## A crash while writing never leaves a half-written save, and a slot whose
## main file is missing or broken loads its .bak. An autoload, reached as Game.

## The save format's version. A save from a later version counts as broken.
const VERSION := 1
const SLOTS := 3

## Where the saves go. The tests point it at a folder of their own.
var save_dir := "user://saves"
## The slot this run saves to, 1 to 3.
var slot := 1
## The run's state, saved and loaded whole.
var state: Dictionary = default_state()


## A new run's state: no parcels carried ("carried" lists their colours) and
## none collected ("collected" lists the parcels' names). A new run has no
## "courier" position yet, so the courier starts where the world scene puts
## them. A save that is missing a key gets the key's value from here when it
## loads.
static func default_state() -> Dictionary:
	return {"carried": [], "collected": []}


## Starts a new run that will save to a slot.
func new_run(to_slot: int) -> void:
	slot = to_slot
	state = default_state()


func slot_path(n: int) -> String:
	return "%s/slot_%d.json" % [save_dir, n]


## Saves the run to its slot. Returns OK, or the error that stopped it.
func save_run() -> Error:
	DirAccess.make_dir_recursive_absolute(save_dir)
	var path := slot_path(slot)
	var data := {"version": VERSION, "saved_at": Time.get_datetime_string_from_system(), "state": state}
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
	var data := _read(slot_path(n))
	if data.is_empty():
		data = _read(slot_path(n) + ".bak")
	if data.is_empty():
		return false
	slot = n
	state = default_state()
	state.merge(data["state"], true)
	return true


## When the slot was last saved, as "2026-12-05T14:03:00", or "" if the slot
## has no good save.
func saved_at(n: int) -> String:
	for path: String in [slot_path(n), slot_path(n) + ".bak"]:
		var data := _read(path)
		if not data.is_empty():
			return str(data.get("saved_at", ""))
	return ""


func has_any_save() -> bool:
	for n in range(1, SLOTS + 1):
		if saved_at(n) != "":
			return true
	return false


# A save file's contents if it is good: JSON holding a version this game
# knows and a state. A missing or broken file gives an empty Dictionary.
func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or json.data is not Dictionary:
		return {}
	var data: Dictionary = json.data
	var version: Variant = data.get("version")
	if version is not float or version < 1 or version > VERSION:
		return {}
	if data.get("state") is not Dictionary:
		return {}
	return data
```

The world finds every parcel and mailbox, listens to them, and keeps the
counts in `Game.state`, so Save stores them. Replace everything in
`scripts/world.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D

## How many parcels the town has, counted when it opens.
var _total := 0

@onready var _ground: TileMapLayer = $Ground
@onready var _courier: Courier = $Town/Courier
@onready var _hud: Hud = $Hud
@onready var _pickup_sound: AudioStreamPlayer = $PickupSound
@onready var _deliver_sound: AudioStreamPlayer = $DeliverSound
@onready var _pause_menu: PauseMenu = $PauseMenu


func _ready() -> void:
	_pause_menu.save_requested.connect(_on_save_requested)
	# The camera follows the courier, but never past the edges of the ground.
	var cells := _ground.get_used_rect()
	var tile_size := _ground.tile_set.tile_size
	_courier.set_camera_limits(Rect2i(cells.position * tile_size, cells.size * tile_size))
	# A loaded run puts the courier back where they were saved.
	if Game.state.has("courier"):
		var at: Array = Game.state["courier"]
		_courier.position = Vector2(at[0], at[1])
	# Every parcel and mailbox put itself in a group, so the world finds them
	# all without knowing their names. Parcels collected earlier in a loaded
	# run are taken away.
	var collected: Array = Game.state["collected"]
	for parcel: Parcel in get_tree().get_nodes_in_group(&"parcels"):
		_total += 1
		if String(parcel.name) in collected:
			parcel.queue_free()
		else:
			parcel.picked_up.connect(_on_parcel_picked_up)
	for mailbox: Mailbox in get_tree().get_nodes_in_group(&"mailboxes"):
		mailbox.used.connect(_on_mailbox_used)
	_update_hud()


func _on_parcel_picked_up(parcel: Parcel) -> void:
	var carried: Array = Game.state["carried"]
	var collected: Array = Game.state["collected"]
	carried.append(parcel.colour)
	collected.append(String(parcel.name))
	_pickup_sound.play()
	_update_hud()


func _on_mailbox_used(mailbox: Mailbox) -> void:
	var carried: Array = Game.state["carried"]
	if mailbox.colour not in carried:
		return
	carried.erase(mailbox.colour)
	_deliver_sound.play()
	_update_hud()


# Every collected parcel is either carried or delivered.
func _update_hud() -> void:
	var carried: Array = Game.state["carried"]
	var collected: Array = Game.state["collected"]
	_hud.show_parcels(carried, collected.size() - carried.size(), _total)


func _on_save_requested() -> void:
	Game.state["courier"] = [_courier.position.x, _courier.position.y]
	_pause_menu.show_saved(Game.save_run() == OK)
```

**Why it works:** an **Area2D** notices bodies entering its shapes and emits
`body_entered`, and the parcel turns that into a signal of its own,
`picked_up`. Each parcel and mailbox adds itself to a group in `_ready`, and
a parent's `_ready` runs after all of its children's, so the world's
`get_nodes_in_group` finds every one and connects to its signal without a
single path into the parcel or mailbox scenes. The mailbox only listens for
interact while the courier is inside `Reach`, and the world takes the parcel
only if its colour is in `Game.state["carried"]`; a saved run lists the
collected parcels by name, so the world removes them again when it loads.

**Screenshot:** ![The parcel scene: Shadow, Sprite and Shape are boxed in the Scene dock under Parcel; the 2D view shows the red parcel with its round collision shape over it; the Inspector's Colour, red, is boxed at the top under Parcel](../../docs/img/01/step-10.png)

**Checkpoint:** press **F5** and start a **New Game**.

- The bar at the top left reads "Delivered 0/8".
- Walk onto a parcel: it goes, the pickup sound plays, and a small picture
  of it appears in the bar, below the count.
- Walk to a mailbox of another colour and press **E** (or **A** on a
  controller): nothing happens. At the mailbox of the parcel's colour, the
  deliver sound plays, the picture leaves the bar and it reads "Delivered
  1/8".
- Pick up another parcel, then pause, **Save**, **Return to Title** and
  **Continue** that slot: the parcels you picked up stay gone, and the bar
  shows the same count and pictures.
- In **Options**, switch on **Large text**: the bar's text doubles too.

![The courier at the red mailbox, facing it; the bar at the top left shows the parcel icon and "Delivered 1/8", and below them small pictures of a red, a blue and a gold parcel](../../docs/img/01/step-10-game.png)

**If it goes wrong:** *the game stops when the world opens, with* `Invalid
access to property or key 'collected' on a base object of type
'Dictionary'` *in* `world.gd`. `Game.state` has no `"collected"`, because
`default_state()` in `scripts/game.gd` still returns `{}`. Make it return
`{"carried": [], "collected": []}`, as above.

**Solution:** [solutions/step-10/](solutions/step-10/)

### Step 11: The day clock, win and lose

**Goal:** a three-minute day ticks down on the HUD. Delivering all eight
parcels wins and running out of time loses; either way an end screen says
how the day went and leads back to the title, with the save left as it was.

**Nodes and settings:**

1. **The clock on the HUD.** Open `hud.tscn` and add two children to
   `Counts`:
   - a **TextureRect** named `ClockIcon`: **Texture** a **New
     AtlasTexture** with **Atlas** `assets/ui/hud_icons.png` and **Region**
     (12, 0, 12, 12), the clock; **Stretch Mode** Keep Centered.
   - a **Label** named `Time`: **Text** `3:00`, **Vertical Alignment**
     Center.

   Drag both above `ParcelIcon`, so the bar reads clock, time, parcel,
   count.

   ![The HUD scene with Time selected: ClockIcon and Time are boxed in the Scene dock, above ParcelIcon and Delivered under Counts; the 2D view shows the bar with the clock icon, "3:00", the parcel icon and "Delivered 0/8"; the Inspector's Text, 3:00, is boxed](../../docs/img/01/step-11-hud.png)
2. **The day timer.** Open `world.tscn` and add a **Timer** child of
   `World` named `DayTimer`, with **One Shot** on. Leave **Wait Time** and
   **Autostart** as they are: the world starts the timer itself, with the
   time the day has left. Add an **AudioStreamPlayer** child of `World`
   named `DayEndSound`, with **Stream** `assets/audio/sfx_day_end.wav` and
   **Bus** SFX.
3. **The end screen.** Choose **Scene > New Scene**, click **User
   Interface**, rename the Control `EndScreen` and drag
   `assets/ui/ui_kit.tres` onto its **Theme > Theme** field. Add:
   - a **ColorRect** named `Background`: **Full Rect**, **Color** `141847`.
   - a **VBoxContainer** named `Menu`: **Layout > Anchors Preset**
     **Center**, then **Position** (60, 54) and **Size** (200, 72);
     **Alignment** Center, **Separation** 6, and
     `scripts/menu_buttons.gd` dragged onto it.

   Give `Menu` these children, in this order:

   | Node | Name | Settings |
   | --- | --- | --- |
   | Label | `Heading` | **Text** `The day is over`, **Horizontal Alignment** Center |
   | Label | `Message` | **Text** `0 of 8 parcels delivered.`, **Horizontal Alignment** Center, **Autowrap Mode** Word (Smart), **Layout > Custom Minimum Size** (200, 0) |
   | Button | `ToTitle` | **Text** `Back to Title`, **Layout > Container Sizing > Horizontal** Shrink Center |

   A label that wraps needs a width to wrap at; without the minimum size the
   Scene dock shows a warning sign next to `Message`. Attach a new script,
   `res://scripts/end_screen.gd`, to `EndScreen` and save the scene as
   `res://scenes/end_screen.tscn`.

   ![The end screen scene with Message selected: Menu, Heading, Message and ToTitle are boxed in the Scene dock; the 2D view shows "The day is over", "0 of 8 parcels delivered." and the Back to Title button on the dark blue background; the Inspector's Autowrap Mode, Word (Smart), is boxed](../../docs/img/01/step-11-end.png)

**Code:** the HUD shows the clock. `clock_text` turns seconds into "2:05";
it is `static`, so the end screen can use it without a HUD. Replace
everything in `scripts/hud.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The bar at the top left of the screen: the time left in the day, how many
## parcels are delivered, and below that a small picture of each parcel the
## courier carries.

# The props sheet holds the parcel pictures; each parcel is 14 pixels square,
# at (17, 43) in its 48 x 64 cell.
const PROPS: Texture2D = preload("res://assets/art/town_props_summer.png")
const PARCEL_IN_CELL := Rect2(17, 43, 14, 14)

@onready var _time: Label = $Bar/Rows/Counts/Time
@onready var _delivered: Label = $Bar/Rows/Counts/Delivered
@onready var _carried: HBoxContainer = $Bar/Rows/Carried


## Seconds as minutes and seconds, "2:05". It rounds up, so the clock shows
## 0:00 only once the time is up.
static func clock_text(seconds: float) -> String:
	var whole := ceili(seconds)
	return "%d:%02d" % [floori(whole / 60.0), whole % 60]


## Shows the time left in the day.
func show_time(seconds: float) -> void:
	_time.text = clock_text(seconds)


## Shows the delivered count, and one picture per carried parcel. The row of
## pictures hides while the courier carries nothing.
func show_parcels(carried: Array, delivered: int, total: int) -> void:
	_delivered.text = "Delivered %d/%d" % [delivered, total]
	_carried.visible = not carried.is_empty()
	for picture in _carried.get_children():
		picture.queue_free()
	for colour: String in carried:
		var texture := AtlasTexture.new()
		texture.atlas = PROPS
		texture.region = PARCEL_IN_CELL
		texture.region.position.x += Parcel.COLOURS.find(colour) * 48
		var picture := TextureRect.new()
		picture.texture = texture
		picture.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		_carried.add_child(picture)
```

`Game` gets the day's length, a `"time_left"` in a new run's state, and
`day_result`, which carries how the day ended over to the end screen.
Replace everything in `scripts/game.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## The run being played and its three save slots, user://saves/slot_1.json to
## slot_3.json. A save is written to slot_N.json.tmp first and then renamed
## over slot_N.json, and the good save it replaces is kept as slot_N.json.bak.
## A crash while writing never leaves a half-written save, and a slot whose
## main file is missing or broken loads its .bak. An autoload, reached as Game.

## The save format's version. A save from a later version counts as broken.
const VERSION := 1
const SLOTS := 3
## How long a day lasts, in seconds.
const DAY_LENGTH := 180.0

## Where the saves go. The tests point it at a folder of their own.
var save_dir := "user://saves"
## The slot this run saves to, 1 to 3.
var slot := 1
## The run's state, saved and loaded whole.
var state: Dictionary = default_state()
## How the last day ended, for the end screen: "won", "delivered", "total"
## and "time_left". It isn't saved.
var day_result: Dictionary = {}


## A new run's state: no parcels carried ("carried" lists their colours),
## none collected ("collected" lists the parcels' names), and the whole day
## ahead ("time_left", in seconds). A new run has no "courier" position yet,
## so the courier starts where the world scene puts them. A save that is
## missing a key gets the key's value from here when it loads.
static func default_state() -> Dictionary:
	return {"carried": [], "collected": [], "time_left": DAY_LENGTH}


## Starts a new run that will save to a slot.
func new_run(to_slot: int) -> void:
	slot = to_slot
	state = default_state()


func slot_path(n: int) -> String:
	return "%s/slot_%d.json" % [save_dir, n]


## Saves the run to its slot. Returns OK, or the error that stopped it.
func save_run() -> Error:
	DirAccess.make_dir_recursive_absolute(save_dir)
	var path := slot_path(slot)
	var data := {"version": VERSION, "saved_at": Time.get_datetime_string_from_system(), "state": state}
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
	var data := _read(slot_path(n))
	if data.is_empty():
		data = _read(slot_path(n) + ".bak")
	if data.is_empty():
		return false
	slot = n
	state = default_state()
	state.merge(data["state"], true)
	return true


## When the slot was last saved, as "2026-12-05T14:03:00", or "" if the slot
## has no good save.
func saved_at(n: int) -> String:
	for path: String in [slot_path(n), slot_path(n) + ".bak"]:
		var data := _read(path)
		if not data.is_empty():
			return str(data.get("saved_at", ""))
	return ""


func has_any_save() -> bool:
	for n in range(1, SLOTS + 1):
		if saved_at(n) != "":
			return true
	return false


# A save file's contents if it is good: JSON holding a version this game
# knows and a state. A missing or broken file gives an empty Dictionary.
func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or json.data is not Dictionary:
		return {}
	var data: Dictionary = json.data
	var version: Variant = data.get("version")
	if version is not float or version < 1 or version > VERSION:
		return {}
	if data.get("state") is not Dictionary:
		return {}
	return data
```

The world starts the day, shows the clock, and ends the day when the last
parcel is delivered or the timer runs out. Replace everything in
`scripts/world.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D

const END_SCREEN := "res://scenes/end_screen.tscn"
## How long the town takes to fade out once the day is over, in seconds.
const FADE_TIME := 0.5

## How many parcels the town has, counted when it opens.
var _total := 0

@onready var _ground: TileMapLayer = $Ground
@onready var _town: Node2D = $Town
@onready var _courier: Courier = $Town/Courier
@onready var _hud: Hud = $Hud
@onready var _day_timer: Timer = $DayTimer
@onready var _music: AudioStreamPlayer = $Music
@onready var _pickup_sound: AudioStreamPlayer = $PickupSound
@onready var _deliver_sound: AudioStreamPlayer = $DeliverSound
@onready var _day_end_sound: AudioStreamPlayer = $DayEndSound
@onready var _pause_menu: PauseMenu = $PauseMenu


func _ready() -> void:
	_pause_menu.save_requested.connect(_on_save_requested)
	# The camera follows the courier, but never past the edges of the ground.
	var cells := _ground.get_used_rect()
	var tile_size := _ground.tile_set.tile_size
	_courier.set_camera_limits(Rect2i(cells.position * tile_size, cells.size * tile_size))
	# A loaded run puts the courier back where they were saved.
	if Game.state.has("courier"):
		var at: Array = Game.state["courier"]
		_courier.position = Vector2(at[0], at[1])
	# Every parcel and mailbox put itself in a group, so the world finds them
	# all without knowing their names. Parcels collected earlier in a loaded
	# run are taken away.
	var collected: Array = Game.state["collected"]
	for parcel: Parcel in get_tree().get_nodes_in_group(&"parcels"):
		_total += 1
		if String(parcel.name) in collected:
			parcel.queue_free()
		else:
			parcel.picked_up.connect(_on_parcel_picked_up)
	for mailbox: Mailbox in get_tree().get_nodes_in_group(&"mailboxes"):
		mailbox.used.connect(_on_mailbox_used)
	# The day goes on from the time a loaded run had left. When the timer
	# runs out, the day is lost.
	_day_timer.timeout.connect(_end_day.bind(false))
	_day_timer.start(Game.state["time_left"])
	_update_hud()


func _process(_delta: float) -> void:
	_hud.show_time(_day_timer.time_left)


func _on_parcel_picked_up(parcel: Parcel) -> void:
	var carried: Array = Game.state["carried"]
	var collected: Array = Game.state["collected"]
	carried.append(parcel.colour)
	collected.append(String(parcel.name))
	_pickup_sound.play()
	_update_hud()


func _on_mailbox_used(mailbox: Mailbox) -> void:
	var carried: Array = Game.state["carried"]
	if mailbox.colour not in carried:
		return
	carried.erase(mailbox.colour)
	_deliver_sound.play()
	_update_hud()
	if _delivered() == _total:
		_end_day(true)


# Every collected parcel is either carried or delivered.
func _delivered() -> int:
	var carried: Array = Game.state["carried"]
	var collected: Array = Game.state["collected"]
	return collected.size() - carried.size()


func _update_hud() -> void:
	_hud.show_parcels(Game.state["carried"], _delivered(), _total)


# The day is over, won or lost. The clock and the town stop, the pause menu
# no longer opens, and the end-of-day jingle plays; once it has finished,
# the town fades out and the end screen opens. The save is left as it was.
func _end_day(won: bool) -> void:
	Game.day_result = {"won": won, "delivered": _delivered(), "total": _total,
			"time_left": _day_timer.time_left}
	_day_timer.stop()
	set_process(false)
	_town.process_mode = Node.PROCESS_MODE_DISABLED
	_pause_menu.process_mode = Node.PROCESS_MODE_DISABLED
	_music.stop()
	_day_end_sound.play()
	var tween := create_tween()
	# tween_await (new in 4.7) holds the tween until the sound's finished
	# signal comes; the timeout lets it go on anyway, say on a computer with
	# no sound device.
	tween.tween_await(_day_end_sound.finished).set_timeout(3.0)
	tween.tween_property(self, "modulate", Color.BLACK, FADE_TIME)
	tween.tween_callback(get_tree().change_scene_to_file.bind(END_SCREEN))


func _on_save_requested() -> void:
	Game.state["courier"] = [_courier.position.x, _courier.position.y]
	Game.state["time_left"] = _day_timer.time_left
	_pause_menu.show_saved(Game.save_run() == OK)
```

The end screen reads `Game.day_result` and focuses its button. Replace
everything in `scripts/end_screen.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Control
## The end of the day: whether every parcel was delivered in time, and the
## way back to the title. The save is left as it was, so Continue goes on
## from the last time the run was saved.

const TITLE_SCENE := "res://scenes/title.tscn"

@onready var _menu: MenuButtons = $Menu
@onready var _heading: Label = $Menu/Heading
@onready var _message: Label = $Menu/Message
@onready var _to_title: Button = $Menu/ToTitle


func _ready() -> void:
	var result := Game.day_result
	if result.get("won", false):
		_heading.text = "All delivered!"
		_message.text = "Every parcel is home, with %s to spare." % Hud.clock_text(result["time_left"])
	else:
		_heading.text = "The day is over"
		_message.text = "%d of %d parcels delivered." % [result.get("delivered", 0), result.get("total", 0)]
	_to_title.pressed.connect(_on_to_title_pressed)
	_menu.focus_first()


func _on_to_title_pressed() -> void:
	get_tree().change_scene_to_file(TITLE_SCENE)
```

**Why it works:** a **Timer** counts its `time_left` down every frame and,
with **One Shot** on, emits `timeout` once when it reaches zero; like the
rest of the town, it stops while the game is paused. The world puts
`time_left` on the HUD every frame and into `Game.state` when it saves, so a
loaded run goes on with the time it had. When the day ends, the world
writes the result into `Game.day_result`: an autoload stays while scenes
change, so the end screen can read it. `tween_await`, new in 4.7, holds the
tween until the jingle's `finished` signal, then the fade and the scene
change run in order. Nothing writes the save at the end of the day, so
**Continue** goes back to the last time the run was saved.

**Screenshot:** ![The world scene with DayTimer selected and boxed in the Scene dock, below Music, PauseMenu, PickupSound, DeliverSound and Hud, with DayEndSound under it; the Inspector shows the Timer's properties with One Shot, ticked, boxed](../../docs/img/01/step-11.png)

**Checkpoint:** press **F5** and start a **New Game**.

- The bar shows **3:00** and counts down. Pause: the clock stops until you
  resume.
- Deliver all eight parcels: the jingle plays, the town fades, and the end
  screen says "All delivered!" with the time to spare. **Back to Title** is
  already focused: press **Enter** or **A** (or click it) to go back to
  the title.
- To see the other ending without waiting three minutes, set `DAY_LENGTH`
  in `scripts/game.gd` to `10.0` for a moment, start a **New Game** and wait:
  the end screen says "The day is over" and how many parcels you
  delivered. Set it back to `180.0`.
- Save during a run, let the day end, then **Continue** that slot: the run
  comes back as you saved it, with its time.

![The game with the bar at the top left showing the clock icon, "2:14", the parcel icon and "Delivered 2/8", and a green parcel below them; the courier walks along the road](../../docs/img/01/step-11-game.png)

![The end screen after a win: "All delivered!", "Every parcel is home, with 0:42 to spare." and the Back to Title button, focused](../../docs/img/01/step-11-game-win.png)

![The end screen after a loss: "The day is over", "5 of 8 parcels delivered." and the Back to Title button, focused](../../docs/img/01/step-11-game-lose.png)

**If it goes wrong:** *the world stops with* `Node not found:
"Bar/Rows/Counts/Time" (relative to "/root/World/Hud")`. The HUD's `Time`
label isn't a child of `Counts`, or has another name. Open `hud.tscn` and
drag it onto `Counts`, or rename it `Time`.

**Solution:** [solutions/step-11/](solutions/step-11/)

## Part 3: keyboard and controller as equals

### Step 12: Prompts that follow the last-used device

**Goal:** at a mailbox the courier has a parcel for, the HUD shows what to
press to deliver, and the pause menu shows how to select and go back: a
keycap such as **E** after the keyboard or mouse, the controller's button
after a controller.

**Nodes and settings:**

1. **The Prompts autoload.** Create `scripts/prompts.gd` the way you created
   `settings.gd` (**Inherits** `Node`, **Template** **Object: Empty**) and
   fill it with the code below. Then, in **Project > Project Settings >
   Globals > Autoload**, click **Select Script/Scene**, pick
   `scripts/prompts.gd` and click **Open**. Godot names it `Prompts`.

   ![Project Settings on the Globals tab, Autoload page: three rows, Settings, Game and, boxed, Prompts, res://scripts/prompts.gd, all with Global Variable ticked](../../docs/img/01/step-12-autoload.png)
2. **The prompt scene.** Choose **Scene > New Scene**, click **Other
   Node**, pick **HBoxContainer** and rename it `PromptHint`. Set its
   **Theme Overrides > Constants > Separation** to 3. Give it three
   children, in this order:

   | Node | Name | Settings |
   | --- | --- | --- |
   | PanelContainer | `Key` | the keycap: see below |
   | TextureRect | `Glyph` | **Stretch Mode** Keep Centered |
   | Label | `Text` | **Text** `Deliver`, **Vertical Alignment** Center |

   Then give `Key` a child **Label** named `KeyName`: **Text** `E`,
   **Horizontal Alignment** Center, and under **Theme Overrides > Colors**
   tick **Font Color** and set it to `141847`, and tick **Font Shadow
   Color** and drag its alpha (**A**) to 0, so the key's name is dark and
   has no shadow.

   The keycap is a picture in the HUD atlas, stretched around the key's
   name. Select `Key`, open **Theme Overrides > Styles**, tick **Panel**
   and choose **New StyleBoxTexture**. Click the new StyleBoxTexture to open
   it and set:
   - **Texture**: drag `assets/ui/hud_icons.png` onto it.
   - **Sub-Region > Rect**: (24, 0, 12, 12), the blank keycap.
   - **Texture Margins**: 4 on all four sides, so the keycap's corners
     keep their size when it stretches.
   - **Content Margins**: Left 3, Top 1, Right 3, Bottom 0, the space
     between the keycap's edge and the key's name.

   Attach a new script, `res://scripts/prompt_hint.gd`, to `PromptHint` and
   save the scene as `res://scenes/prompt_hint.tscn`.
3. **The deliver prompt.** Open `hud.tscn` and drag `scenes/prompt_hint.tscn`
   onto `Rows`, below `Carried`. Rename it `Hint` and click the eye next to
   it to hide it: the world shows it at a mailbox. Its **Action**
   (`interact`) and **Text** (`Deliver`) are already right.

   ![The HUD scene with Hint selected and boxed in the Scene dock, the last child of Rows, below Counts and Carried, its eye closed; the Inspector's Action, interact, and Text, Deliver, are boxed](../../docs/img/01/step-12-hud.png)
4. **The menu prompts.** Open `pause_menu.tscn` and add an
   **HBoxContainer** child of `Menu` named `Hints`, below `ReturnToTitle`:
   **Alignment** Center and **Theme Overrides > Constants > Separation** 8.
   Drag `scenes/prompt_hint.tscn` onto `Hints` twice:

   | Name | Action | Text |
   | --- | --- | --- |
   | `SelectHint` | `ui_accept` | `Select` |
   | `BackHint` | `ui_cancel` | `Back` |

   The editor doesn't run the prompt's script, so both still read **E**
   and **Deliver** in the 2D view; the game fills them in.

   ![The pause menu scene with BackHint selected: Hints, SelectHint and BackHint are boxed in the Scene dock, below ReturnToTitle; the 2D view shows the menu with two prompts at the bottom, both still reading E Deliver; the Inspector's Action, ui_cancel, and Text, Back, are boxed](../../docs/img/01/step-12-pause.png)

**Code:** `Prompts` watches every input event and remembers whether the
last one came from the keyboard and mouse or from a controller. It also
looks up what an action is bound to: the name on its key, or the glyph of
its controller button in the HUD atlas. Fill `scripts/prompts.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node
## Which kind of device the player used last, the keyboard and mouse or a
## controller, and the key or button each action is bound to, so prompts can
## show what to press. An autoload, reached as Prompts.
##
## Every input event says which device sent it in its device property. In
## Godot 4.7 the keyboard is InputEvent.DEVICE_ID_KEYBOARD (16) and the mouse
## InputEvent.DEVICE_ID_MOUSE (32); controllers are numbered from 0, one
## number each.

## Emitted when the player switches between the keyboard and a controller.
signal changed

## Stick moves smaller than this don't count, so a resting stick that drifts
## a little doesn't switch the prompts.
const STICK_DEADZONE := 0.5

## The HUD atlas: a blank keycap to write a key's name on, and a glyph for
## each controller button.
const ICONS: Texture2D = preload("res://assets/ui/hud_icons.png")
const KEYCAP := Rect2(24, 0, 12, 12)
const PAD_GLYPHS: Dictionary[int, Rect2] = {
	JOY_BUTTON_A: Rect2(36, 0, 12, 12),
	JOY_BUTTON_B: Rect2(48, 0, 12, 12),
	JOY_BUTTON_X: Rect2(60, 0, 12, 12),
	JOY_BUTTON_Y: Rect2(0, 12, 12, 12),
	JOY_BUTTON_DPAD_UP: Rect2(12, 12, 12, 12),
	JOY_BUTTON_DPAD_DOWN: Rect2(12, 12, 12, 12),
	JOY_BUTTON_DPAD_LEFT: Rect2(12, 12, 12, 12),
	JOY_BUTTON_DPAD_RIGHT: Rect2(12, 12, 12, 12),
	JOY_BUTTON_START: Rect2(36, 12, 12, 12),
	JOY_BUTTON_BACK: Rect2(48, 12, 12, 12),
}

## True after the player last used a controller; false after the keyboard
## or the mouse.
var using_controller := false


func _ready() -> void:
	# Keep listening while the game is paused, so the pause menu's prompts
	# switch too.
	process_mode = Node.PROCESS_MODE_ALWAYS


func _input(event: InputEvent) -> void:
	var controller := using_controller
	if event.device == InputEvent.DEVICE_ID_KEYBOARD or event.device == InputEvent.DEVICE_ID_MOUSE:
		controller = false
	elif event is InputEventJoypadButton:
		controller = true
	elif event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) > STICK_DEADZONE:
		controller = true
	if controller != using_controller:
		using_controller = controller
		changed.emit()


## The name on the key bound to an action, such as "E", or "" if it has no
## key. The bindings are physical keys, the key in that place on any
## keyboard, so the name comes from the player's own keyboard layout.
func key_name(action: StringName) -> String:
	for event in InputMap.action_get_events(action):
		var key := event as InputEventKey
		if key == null:
			continue
		if key.keycode != KEY_NONE:
			return OS.get_keycode_string(key.keycode)
		return OS.get_keycode_string(DisplayServer.keyboard_get_label_from_physical(key.physical_keycode))
	return ""


## The glyph of the controller button bound to an action, or null if it has
## none.
func pad_glyph(action: StringName) -> Texture2D:
	for event in InputMap.action_get_events(action):
		var button := event as InputEventJoypadButton
		if button != null and PAD_GLYPHS.has(button.button_index):
			var glyph := AtlasTexture.new()
			glyph.atlas = ICONS
			glyph.region = PAD_GLYPHS[button.button_index]
			return glyph
	return null
```

A `PromptHint` shows the keycap or the glyph for its action, and shows them
again whenever `Prompts` says the player switched. Fill
`scripts/prompt_hint.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name PromptHint
extends HBoxContainer
## A button prompt: what to press for an action, then what it does, such as
## a keycap reading "E" and "Deliver". It shows the controller's button
## instead after the player last used a controller.

## The action to show the binding of.
@export var action: StringName = &"interact"
## What the action does, shown after the key or button.
@export var text := "Deliver"

@onready var _key: PanelContainer = $Key
@onready var _key_name: Label = $Key/KeyName
@onready var _glyph: TextureRect = $Glyph
@onready var _text: Label = $Text


func _ready() -> void:
	_text.text = text
	Prompts.changed.connect(refresh)
	refresh()


## Shows the key or the button, for the device the player used last. An
## action with no button falls back to its key.
func refresh() -> void:
	var glyph := Prompts.pad_glyph(action) if Prompts.using_controller else null
	_glyph.texture = glyph
	_glyph.visible = glyph != null
	_key_name.text = Prompts.key_name(action)
	_key.visible = glyph == null
```

A mailbox now also says when the courier comes within reach and when they
leave. Replace everything in `scripts/mailbox.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
@tool
class_name Mailbox
extends StaticBody2D
## A mailbox that takes parcels of its own colour. When the courier stands
## close and presses interact, it tells whoever listens; the world decides
## whether the courier has a parcel for it.

## Emitted when the courier presses interact close to the mailbox.
signal used(mailbox: Mailbox)
## Emitted when the courier comes close enough to use the mailbox, and when
## they leave.
signal reach_changed(mailbox: Mailbox, courier_near: bool)

## The parcels the mailbox takes.
@export_enum("red", "blue", "green", "gold") var colour := "red":
	set(value):
		colour = value
		if is_node_ready():
			_show_colour()

# True while the courier stands inside the Reach area.
var _courier_near := false

@onready var _sprite: Sprite2D = $Sprite
@onready var _reach: Area2D = $Reach


func _ready() -> void:
	_show_colour()
	add_to_group(&"mailboxes")
	_reach.body_entered.connect(_on_reach_body_entered)
	_reach.body_exited.connect(_on_reach_body_exited)


func _unhandled_input(event: InputEvent) -> void:
	if _courier_near and event.is_action_pressed(&"interact"):
		used.emit(self)
		get_viewport().set_input_as_handled()


# The mailboxes are the props sheet's second row, below their parcels.
func _show_colour() -> void:
	_sprite.region_rect.position = Vector2(Parcel.COLOURS.find(colour) * 48, 64)


func _on_reach_body_entered(body: Node2D) -> void:
	if body is Courier:
		_courier_near = true
		reach_changed.emit(self, true)


func _on_reach_body_exited(body: Node2D) -> void:
	if body is Courier:
		_courier_near = false
		reach_changed.emit(self, false)
```

The HUD gets `show_hint`. Replace everything in `scripts/hud.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name Hud
extends CanvasLayer
## The bar at the top left of the screen: the time left in the day, how many
## parcels are delivered, below that a small picture of each parcel the
## courier carries, and a prompt to deliver when the courier can.

# The props sheet holds the parcel pictures; each parcel is 14 pixels square,
# at (17, 43) in its 48 x 64 cell.
const PROPS: Texture2D = preload("res://assets/art/town_props_summer.png")
const PARCEL_IN_CELL := Rect2(17, 43, 14, 14)

@onready var _time: Label = $Bar/Rows/Counts/Time
@onready var _delivered: Label = $Bar/Rows/Counts/Delivered
@onready var _carried: HBoxContainer = $Bar/Rows/Carried
@onready var _hint: PromptHint = $Bar/Rows/Hint


## Seconds as minutes and seconds, "2:05". It rounds up, so the clock shows
## 0:00 only once the time is up.
static func clock_text(seconds: float) -> String:
	var whole := ceili(seconds)
	return "%d:%02d" % [floori(whole / 60.0), whole % 60]


## Shows the time left in the day.
func show_time(seconds: float) -> void:
	_time.text = clock_text(seconds)


## Shows the delivered count, and one picture per carried parcel. The row of
## pictures hides while the courier carries nothing.
func show_parcels(carried: Array, delivered: int, total: int) -> void:
	_delivered.text = "Delivered %d/%d" % [delivered, total]
	_carried.visible = not carried.is_empty()
	for picture in _carried.get_children():
		picture.queue_free()
	for colour: String in carried:
		var texture := AtlasTexture.new()
		texture.atlas = PROPS
		texture.region = PARCEL_IN_CELL
		texture.region.position.x += Parcel.COLOURS.find(colour) * 48
		var picture := TextureRect.new()
		picture.texture = texture
		picture.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		_carried.add_child(picture)


## Shows or hides the prompt to deliver.
func show_hint(shown: bool) -> void:
	_hint.visible = shown
```

The world remembers which mailbox the courier stands at, and shows the
prompt while the courier carries a parcel for it. Replace everything in
`scripts/world.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends Node2D

const END_SCREEN := "res://scenes/end_screen.tscn"
## How long the town takes to fade out once the day is over, in seconds.
const FADE_TIME := 0.5

## How many parcels the town has, counted when it opens.
var _total := 0
## The mailbox the courier stands at, or null.
var _mailbox_in_reach: Mailbox = null

@onready var _ground: TileMapLayer = $Ground
@onready var _town: Node2D = $Town
@onready var _courier: Courier = $Town/Courier
@onready var _hud: Hud = $Hud
@onready var _day_timer: Timer = $DayTimer
@onready var _music: AudioStreamPlayer = $Music
@onready var _pickup_sound: AudioStreamPlayer = $PickupSound
@onready var _deliver_sound: AudioStreamPlayer = $DeliverSound
@onready var _day_end_sound: AudioStreamPlayer = $DayEndSound
@onready var _pause_menu: PauseMenu = $PauseMenu


func _ready() -> void:
	_pause_menu.save_requested.connect(_on_save_requested)
	# The camera follows the courier, but never past the edges of the ground.
	var cells := _ground.get_used_rect()
	var tile_size := _ground.tile_set.tile_size
	_courier.set_camera_limits(Rect2i(cells.position * tile_size, cells.size * tile_size))
	# A loaded run puts the courier back where they were saved.
	if Game.state.has("courier"):
		var at: Array = Game.state["courier"]
		_courier.position = Vector2(at[0], at[1])
	# Every parcel and mailbox put itself in a group, so the world finds them
	# all without knowing their names. Parcels collected earlier in a loaded
	# run are taken away.
	var collected: Array = Game.state["collected"]
	for parcel: Parcel in get_tree().get_nodes_in_group(&"parcels"):
		_total += 1
		if String(parcel.name) in collected:
			parcel.queue_free()
		else:
			parcel.picked_up.connect(_on_parcel_picked_up)
	for mailbox: Mailbox in get_tree().get_nodes_in_group(&"mailboxes"):
		mailbox.used.connect(_on_mailbox_used)
		mailbox.reach_changed.connect(_on_mailbox_reach_changed)
	# The day goes on from the time a loaded run had left. When the timer
	# runs out, the day is lost.
	_day_timer.timeout.connect(_end_day.bind(false))
	_day_timer.start(Game.state["time_left"])
	_update_hud()


func _process(_delta: float) -> void:
	_hud.show_time(_day_timer.time_left)


func _on_parcel_picked_up(parcel: Parcel) -> void:
	var carried: Array = Game.state["carried"]
	var collected: Array = Game.state["collected"]
	carried.append(parcel.colour)
	collected.append(String(parcel.name))
	_pickup_sound.play()
	_update_hud()


func _on_mailbox_used(mailbox: Mailbox) -> void:
	var carried: Array = Game.state["carried"]
	if mailbox.colour not in carried:
		return
	carried.erase(mailbox.colour)
	_deliver_sound.play()
	_update_hud()
	if _delivered() == _total:
		_end_day(true)


func _on_mailbox_reach_changed(mailbox: Mailbox, courier_near: bool) -> void:
	if courier_near:
		_mailbox_in_reach = mailbox
	elif _mailbox_in_reach == mailbox:
		_mailbox_in_reach = null
	_update_hud()


# Every collected parcel is either carried or delivered.
func _delivered() -> int:
	var carried: Array = Game.state["carried"]
	var collected: Array = Game.state["collected"]
	return collected.size() - carried.size()


func _update_hud() -> void:
	var carried: Array = Game.state["carried"]
	_hud.show_parcels(carried, _delivered(), _total)
	# The prompt to deliver shows at a mailbox the courier has a parcel for.
	_hud.show_hint(_mailbox_in_reach != null and _mailbox_in_reach.colour in carried)


# The day is over, won or lost. The clock and the town stop, the pause menu
# no longer opens, and the end-of-day jingle plays; once it has finished,
# the town fades out and the end screen opens. The save is left as it was.
func _end_day(won: bool) -> void:
	Game.day_result = {"won": won, "delivered": _delivered(), "total": _total,
			"time_left": _day_timer.time_left}
	_day_timer.stop()
	set_process(false)
	_town.process_mode = Node.PROCESS_MODE_DISABLED
	_pause_menu.process_mode = Node.PROCESS_MODE_DISABLED
	_music.stop()
	_day_end_sound.play()
	var tween := create_tween()
	# tween_await (new in 4.7) holds the tween until the sound's finished
	# signal comes; the timeout lets it go on anyway, say on a computer with
	# no sound device.
	tween.tween_await(_day_end_sound.finished).set_timeout(3.0)
	tween.tween_property(self, "modulate", Color.BLACK, FADE_TIME)
	tween.tween_callback(get_tree().change_scene_to_file.bind(END_SCREEN))


func _on_save_requested() -> void:
	Game.state["courier"] = [_courier.position.x, _courier.position.y]
	Game.state["time_left"] = _day_timer.time_left
	_pause_menu.show_saved(Game.save_run() == OK)
```

**Why it works:** every input event says which device sent it in its
`device` property. In Godot 4.7 the keyboard has a number of its own,
`InputEvent.DEVICE_ID_KEYBOARD` (16), and so does the mouse,
`InputEvent.DEVICE_ID_MOUSE` (32), while controllers count up from 0, so
`Prompts` can tell them apart from the event alone. It sets `process_mode`
to Always, so it keeps listening while the pause menu is open, and emits
`changed` only when the device kind really changes; every prompt is
connected to that signal and redraws itself. `InputMap.action_get_events`
lists what an action is bound to, so a prompt shows the player's own
binding rather than a letter typed into the scene.

**Screenshot:** ![The prompt scene with Key selected: Key, KeyName, Glyph and Text are boxed in the Scene dock; the 2D view shows the keycap reading E next to the word Deliver; the Inspector's Theme Overrides > Styles > Panel, a StyleBoxTexture, is boxed](../../docs/img/01/step-12.png)

**Checkpoint:** press **F5** and start a **New Game**.

- Pick up a red parcel and walk up to the red mailbox, at the top left
  house: under the bar, a keycap reading **E** and the word **Deliver**
  appear. Walk away and they go; come back and press **E**: the parcel is
  delivered, and the prompt goes unless you carry another red one.
- With a controller plugged in, tilt a stick or press a shoulder button at
  the mailbox: the keycap turns into the **A** button. Press a key or move the
  mouse: the keycap comes back.
- Press **Escape**: the bottom of the pause menu reads **Enter Select** and
  **Escape Back**. Press a button on the controller: it reads **A Select**
  and **B Back**.

![The courier at the red mailbox, carrying a red and a gold parcel; under the bar, a keycap reading E and the word Deliver](../../docs/img/01/step-12-game.png)

![The same place after a controller button: the A button's glyph and the word Deliver](../../docs/img/01/step-12-game-pad.png)

![The pause menu with Resume focused; at its bottom, keycaps reading Enter and Escape with the words Select and Back](../../docs/img/01/step-12-game-pause.png)

![The pause menu after a controller button: the A and B glyphs with Select and Back](../../docs/img/01/step-12-game-pause-pad.png)

**If it goes wrong:** *the game stops with `Identifier "Prompts" not
declared in the current scope` in `prompt_hint.gd`.* The autoload is
missing or has another name. Open **Project > Project Settings > Globals >
Autoload** and add `scripts/prompts.gd` with the name `Prompts`.

**Solution:** [solutions/step-12/](solutions/step-12/)

### Step 13: Controller hot-plug

**Goal:** a controller plugged in during the game works at once and a
message at the bottom of the screen says so; pulling out the one in use says
so too, and the prompts go back to the keyboard.

**Nodes and settings:**

1. **The toast scene.** Choose **Scene > New Scene**, click **Other Node**,
   pick **CanvasLayer** and rename it `Toast`. Set **Layer** to 20, above
   the pause menu's 10, and **Node > Process > Mode** to **Always**, so the
   message shows and fades while the game is paused. Give it two children:
   - an **HBoxContainer** named `Row`: drag `assets/ui/ui_kit.tres` onto
     its **Theme > Theme**, choose **Bottom Wide** from the Anchor preset
     menu, then set **Position** y to 156, a few pixels above the bottom
     edge. Set **Alignment** to Center, so the message sits in the middle,
     and **Mouse > Filter** to Ignore, so the message never catches a
     click.
   - an **AudioStreamPlayer** named `Chime`: **Stream**
     `assets/audio/sfx_pad_connected.wav`, **Bus** SFX.

   Give `Row` a **PanelContainer** child named `Panel`, with **Mouse >
   Filter** Ignore too, and give `Panel` a **Label** child named `Message`:

   | Setting | Value |
   | --- | --- |
   | **Text** | `Controller connected` |
   | **Horizontal Alignment** | Center |
   | **Autowrap Mode** | Word (Smart) |
   | **Layout > Custom Minimum Size** | (200, 0) |

   A controller's name can be long, so the message wraps at 200 pixels
   instead of running off the screen. Attach a new script,
   `res://scripts/toast.gd`, to `Toast` and save the scene as
   `res://scenes/toast.tscn`.

   ![The toast scene with Row selected and boxed in the Scene dock; the 2D view shows the dark blue panel reading "Controller connected" along the bottom of the screen; the Inspector's Anchors Preset, Bottom Wide, is boxed, with Size (320, 18) and Position (0, 156) below it](../../docs/img/01/step-13-row.png)
2. **The Toast autoload.** In **Project > Project Settings > Globals >
   Autoload**, click **Select Script/Scene** and pick
   `scenes/toast.tscn`: the scene this time, not its script, because the
   toast needs its nodes. Godot names it `Toast`.

   ![Project Settings on the Globals tab, Autoload page: four rows, Settings, Game, Prompts and, boxed, Toast, res://scenes/toast.tscn, all with Global Variable ticked](../../docs/img/01/step-13-autoload.png)

**Code:** the toast shows a message, plays the chime, waits and fades out.
Fill `scripts/toast.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
extends CanvasLayer
## A short message at the bottom of the screen, such as "Controller
## connected", that fades away by itself. An autoload scene, reached as Toast,
## so it shows over every scene. Its Process Mode is Always, so it also shows
## and fades while the game is paused.

## How long a message stays, in seconds, before it fades.
const SHOW_TIME := 2.5
## How long the fade takes, in seconds.
const FADE_TIME := 0.5

# The running fade, so a new message can stop the last one's.
var _tween: Tween = null

@onready var _row: HBoxContainer = $Row
@onready var _message: Label = $Row/Panel/Message
@onready var _chime: AudioStreamPlayer = $Chime


func _ready() -> void:
	hide()


## Shows a message with a chime, then fades it out.
func show_message(text: String) -> void:
	_message.text = text
	_row.modulate.a = 1.0
	show()
	_chime.play()
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_interval(SHOW_TIME)
	_tween.tween_property(_row, "modulate:a", 0.0, FADE_TIME)
	_tween.tween_callback(hide)
```

`Prompts` listens for controllers coming and going. Replace everything in
`scripts/prompts.gd` with this:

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
## number each.

## Emitted when the player switches between the keyboard and a controller.
signal changed

## Stick moves smaller than this don't count, so a resting stick that drifts
## a little doesn't switch the prompts.
const STICK_DEADZONE := 0.5

## The HUD atlas: a blank keycap to write a key's name on, and a glyph for
## each controller button.
const ICONS: Texture2D = preload("res://assets/ui/hud_icons.png")
const KEYCAP := Rect2(24, 0, 12, 12)
const PAD_GLYPHS: Dictionary[int, Rect2] = {
	JOY_BUTTON_A: Rect2(36, 0, 12, 12),
	JOY_BUTTON_B: Rect2(48, 0, 12, 12),
	JOY_BUTTON_X: Rect2(60, 0, 12, 12),
	JOY_BUTTON_Y: Rect2(0, 12, 12, 12),
	JOY_BUTTON_DPAD_UP: Rect2(12, 12, 12, 12),
	JOY_BUTTON_DPAD_DOWN: Rect2(12, 12, 12, 12),
	JOY_BUTTON_DPAD_LEFT: Rect2(12, 12, 12, 12),
	JOY_BUTTON_DPAD_RIGHT: Rect2(12, 12, 12, 12),
	JOY_BUTTON_START: Rect2(36, 12, 12, 12),
	JOY_BUTTON_BACK: Rect2(48, 12, 12, 12),
}

## True after the player last used a controller; false after the keyboard
## or the mouse.
var using_controller := false

# The device number of the controller the player last used, or -1.
var _last_pad := -1


func _ready() -> void:
	# Keep listening while the game is paused, so the pause menu's prompts
	# switch too.
	process_mode = Node.PROCESS_MODE_ALWAYS
	Input.joy_connection_changed.connect(_on_joy_connection_changed)


func _input(event: InputEvent) -> void:
	var controller := using_controller
	if event.device == InputEvent.DEVICE_ID_KEYBOARD or event.device == InputEvent.DEVICE_ID_MOUSE:
		controller = false
	elif event is InputEventJoypadButton:
		controller = true
		_last_pad = event.device
	elif event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) > STICK_DEADZONE:
		controller = true
		_last_pad = event.device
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
		if using_controller and device == _last_pad:
			using_controller = false
			changed.emit()


## The name on the key bound to an action, such as "E", or "" if it has no
## key. The bindings are physical keys, the key in that place on any
## keyboard, so the name comes from the player's own keyboard layout.
func key_name(action: StringName) -> String:
	for event in InputMap.action_get_events(action):
		var key := event as InputEventKey
		if key == null:
			continue
		if key.keycode != KEY_NONE:
			return OS.get_keycode_string(key.keycode)
		return OS.get_keycode_string(DisplayServer.keyboard_get_label_from_physical(key.physical_keycode))
	return ""


## The glyph of the controller button bound to an action, or null if it has
## none.
func pad_glyph(action: StringName) -> Texture2D:
	for event in InputMap.action_get_events(action):
		var button := event as InputEventJoypadButton
		if button != null and PAD_GLYPHS.has(button.button_index):
			var glyph := AtlasTexture.new()
			glyph.atlas = ICONS
			glyph.region = PAD_GLYPHS[button.button_index]
			return glyph
	return null
```

**Why it works:** Godot emits `Input.joy_connection_changed` whenever a
controller is plugged in or pulled out, with its device number and whether
it is connected now; `Input.get_joy_name` gives the controller's name. The
autoload keeps the device number of the controller used last, so pulling out
a spare one, such as a second player's, leaves the prompts alone. A new
controller needs nothing else: every action in the Input Map is bound to
**All Devices**, so its buttons work the moment Godot sees it. An autoload
can be a scene as well as a script, which gives the toast its nodes in every
scene, and **Layer** 20 draws it over the pause menu. A tween made by a node
runs when that node runs, so with **Process Mode** Always the toast fades
even while the game is paused.

**Screenshot:** ![The toast scene with Toast selected: Row, Panel, Message and Chime are boxed in the Scene dock; the 2D view shows the message panel along the bottom of the screen; the Inspector shows Layer 20 and, boxed, Process Mode set to Always](../../docs/img/01/step-13.png)

**Checkpoint:** press **F5**, start a **New Game** and walk around on the
keyboard.

- Plug in a controller: the chime plays and a message at the bottom says
  **Controller connected** with the controller's name, then fades after a
  few seconds. Move with the stick at once.
- Pick up a parcel and stand at its mailbox, press a button on the
  controller so the prompt shows its glyph, then pull the controller out:
  the message says **Controller disconnected** and the prompt is a keycap
  again.
- Press **Escape** and plug the controller in again: the message shows over
  the pause menu and fades while the game stays paused.

![The town with a message panel along the bottom of the screen reading "Controller connected"](../../docs/img/01/step-13-game.png)

![The courier at the red mailbox after the controller was pulled out: the HUD prompt is a keycap reading E again, next to Deliver, and the message at the bottom reads "Controller disconnected"](../../docs/img/01/step-13-game-disconnect.png)

**If it goes wrong:** *the game stops at once with `Node not found: "Row"
(relative to "/root/Toast")`.* The autoload is the script, `toast.gd`, so
Godot made a bare CanvasLayer without the scene's nodes. In **Project >
Project Settings > Globals > Autoload**, delete the `Toast` row and add
`scenes/toast.tscn` instead.

**Solution:** [solutions/step-13/](solutions/step-13/)

### Step 14: Rebind keyboard and controller

**Goal:** **Options > Controls** lists every action with its keys and its
controller button. Choose one and press a new key or button to bind it; the
prompts show the new binding, and it is still there after a restart.

**Nodes and settings:**

1. **The controls scene.** Choose **Scene > New Scene**, click **User
   Interface**, rename the Control `Controls` and drag
   `assets/ui/ui_kit.tres` onto its **Theme**. Build it like the options
   screen in step 7, a little wider:
   - a **ColorRect** named `Dim`: **Full Rect**, **Color** `14184799`.
   - a **PanelContainer** named `Panel`: **Layout > Anchors Preset**
     **Center**, then **Position** (4, 2) and **Size** (312, 176).
   - a **ScrollContainer** child of `Panel` named `Scroll`: **Custom Minimum
     Size** (304, 168), **Follow Focus** on, and **Scroll > Horizontal** set
     to **Disabled**.
   - a **VBoxContainer** child of `Scroll` named `Menu`: **Container Sizing
     > Horizontal** with **Expand** ticked, and **Separation** 4.

   Give `Menu` these children, in this order:

   | Node | Name | Settings |
   | --- | --- | --- |
   | GridContainer | `Grid` | **Columns** 3; **Theme Overrides > Constants**: **H Separation** 6, **V Separation** 2 |
   | Label | `Status` | **Text** `Choose a key or button to change it.`, **Horizontal Alignment** Center, **Autowrap Mode** Word (Smart), **Layout > Custom Minimum Size** (200, 0) |
   | Button | `Back` | **Text** `Back`, **Layout > Container Sizing > Horizontal** Shrink Center |

   Then give `Grid` the list's heading row, three **Label**s: `Heading`
   (**Text** `Controls`), `KeysHeading` (`Keyboard`) and `PadHeading`
   (`Controller`). The script adds one row per action below them. Attach a
   new script, `res://scripts/controls.gd`, to `Controls` and save the
   scene as `res://scenes/controls.tscn`.

   ![The controls scene with Grid selected: Grid, Heading, KeysHeading, PadHeading and Status are boxed in the Scene dock; the 2D view shows the panel with "Controls Keyboard Controller", the status line and Back; the Inspector's Columns, 3, is boxed](../../docs/img/01/step-14.png)
2. **The way in.** Open `options.tscn`. Add a **Button** child of `Menu`
   named `Controls`, with **Text** `Controls`, and drag it above `Back`.
   Then drag `scenes/controls.tscn` onto `Options` and click the eye next to
   the new `Controls` to hide it, as the title hides `Options`: it covers
   the options panel, and the script shows it when it's needed.

   ![The options scene with the Controls button selected and boxed in the Scene dock, between LargeText and Back; the 2D view shows the options panel with the Controls button at the bottom; the Inspector's Text, Controls, is boxed](../../docs/img/01/step-14-options.png)

**Code:** `Settings` now also keeps the bindings. `bindings` lists an
action's keys or its controller buttons, `rebind` swaps them for one new
key or button, and the bindings go into `settings.cfg` with everything else.
Replace everything in `scripts/settings.gd` with this:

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
## the list shows them.
const REMAPPABLE: Array[StringName] = [&"move_up", &"move_down", &"move_left", &"move_right", &"interact", &"pause"]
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
## keys or all its buttons. The stick still moves the courier.
func rebind(action: StringName, event: InputEvent) -> void:
	if event is InputEventKey:
		_replace(action, false, [make_key((event as InputEventKey).physical_keycode)])
	elif event is InputEventJoypadButton:
		_replace(action, true, [make_button((event as InputEventJoypadButton).button_index)])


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


# Takes away an action's keys or buttons and binds it to these instead.
func _replace(action: StringName, pad: bool, events: Array[InputEvent]) -> void:
	for old in bindings(action, pad):
		InputMap.action_erase_event(action, old)
	for event in events:
		InputMap.action_add_event(action, event)
```

`Prompts` learns the names of controller buttons, and lets the prompts
know when a binding changes. Replace everything in `scripts/prompts.gd`
with this:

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
## number each.

## Emitted when the prompts must show their bindings again: the player
## switched between the keyboard and a controller, or a binding changed.
signal changed

## Stick moves smaller than this don't count, so a resting stick that drifts
## a little doesn't switch the prompts.
const STICK_DEADZONE := 0.5

## The HUD atlas: a blank keycap to write a key's name on, and a glyph for
## each controller button.
const ICONS: Texture2D = preload("res://assets/ui/hud_icons.png")
const KEYCAP := Rect2(24, 0, 12, 12)
const PAD_GLYPHS: Dictionary[int, Rect2] = {
	JOY_BUTTON_A: Rect2(36, 0, 12, 12),
	JOY_BUTTON_B: Rect2(48, 0, 12, 12),
	JOY_BUTTON_X: Rect2(60, 0, 12, 12),
	JOY_BUTTON_Y: Rect2(0, 12, 12, 12),
	JOY_BUTTON_DPAD_UP: Rect2(12, 12, 12, 12),
	JOY_BUTTON_DPAD_DOWN: Rect2(12, 12, 12, 12),
	JOY_BUTTON_DPAD_LEFT: Rect2(12, 12, 12, 12),
	JOY_BUTTON_DPAD_RIGHT: Rect2(12, 12, 12, 12),
	JOY_BUTTON_START: Rect2(36, 12, 12, 12),
	JOY_BUTTON_BACK: Rect2(48, 12, 12, 12),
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

# The device number of the controller the player last used, or -1.
var _last_pad := -1


func _ready() -> void:
	# Keep listening while the game is paused, so the pause menu's prompts
	# switch too.
	process_mode = Node.PROCESS_MODE_ALWAYS
	Input.joy_connection_changed.connect(_on_joy_connection_changed)


func _input(event: InputEvent) -> void:
	var controller := using_controller
	if event.device == InputEvent.DEVICE_ID_KEYBOARD or event.device == InputEvent.DEVICE_ID_MOUSE:
		controller = false
	elif event is InputEventJoypadButton:
		controller = true
		_last_pad = event.device
	elif event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) > STICK_DEADZONE:
		controller = true
		_last_pad = event.device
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
		if using_controller and device == _last_pad:
			using_controller = false
			changed.emit()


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


## A controller button's glyph from the HUD atlas, or null if it has none.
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

A prompt for a button the atlas has no glyph for, such as a shoulder
button, writes the button's name on the keycap. Replace everything in
`scripts/prompt_hint.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name PromptHint
extends HBoxContainer
## A button prompt: what to press for an action, then what it does, such as
## a keycap reading "E" and "Deliver". It shows the controller's button
## instead after the player last used a controller, and the new binding
## after the player changes one in Options > Controls.

## The action to show the binding of.
@export var action: StringName = &"interact"
## What the action does, shown after the key or button.
@export var text := "Deliver"

@onready var _key: PanelContainer = $Key
@onready var _key_name: Label = $Key/KeyName
@onready var _glyph: TextureRect = $Glyph
@onready var _text: Label = $Text


func _ready() -> void:
	_text.text = text
	Prompts.changed.connect(refresh)
	refresh()


## Shows the key or the button, for the device the player used last: the
## button's glyph, or its name on the keycap if the atlas has no glyph for
## it. An action with no button falls back to its key.
func refresh() -> void:
	var glyph: Texture2D = null
	var label := Prompts.key_name(action)
	if Prompts.using_controller and Prompts.pad_name(action) != "":
		glyph = Prompts.pad_glyph(action)
		label = Prompts.pad_name(action)
	_glyph.texture = glyph
	_glyph.visible = glyph != null
	_key_name.text = label
	_key.visible = glyph == null
```

The controls screen builds its rows, waits for a key or button, and counts
down. Fill `scripts/controls.gd` with this:

```gdscript
# SPDX-License-Identifier: MIT
class_name ControlsScreen
extends Control
## Options > Controls: every action the player can bind again, with its keys
## and its controller button. Choose one, then press the new key or button.
## Any key or button can be bound, even Escape, so the way to cancel is to
## wait: after five seconds nothing changes. A new binding is saved at once.

signal closed

## How long the screen waits for a key or button, in seconds.
const WAIT_TIME := 5.0
## What the list calls each action.
const NAMES: Dictionary[StringName, String] = {
	&"move_up": "Up",
	&"move_down": "Down",
	&"move_left": "Left",
	&"move_right": "Right",
	&"interact": "Interact",
	&"pause": "Pause",
}

# Each action's two buttons in the list: its keys, then its controller button.
var _cells: Dictionary[StringName, Array] = {}
# The button whose binding is being changed, or null; its action; whether it
# waits for a controller button (true) or a key (false); and the time left.
var _waiting: Button = null
var _waiting_action: StringName = &""
var _waiting_pad := false
var _time_left := 0.0

@onready var _grid: GridContainer = $Panel/Scroll/Menu/Grid
@onready var _status: Label = $Panel/Scroll/Menu/Status
@onready var _back: Button = $Panel/Scroll/Menu/Back


func _ready() -> void:
	hide()
	set_process(false)
	# One row per action: its name, its keys, its controller button.
	for action in Settings.REMAPPABLE:
		var label := Label.new()
		label.text = NAMES[action]
		_grid.add_child(label)
		_cells[action] = [_add_cell(action, false), _add_cell(action, true)]
	_back.pressed.connect(close)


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


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and (event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause")):
		close()
		get_viewport().set_input_as_handled()


# Counts down while the screen waits for a key or button.
func _process(delta: float) -> void:
	_time_left -= delta
	if _time_left <= 0.0:
		_stop_waiting("Nothing changed.")
	else:
		_status.text = "Press a %s for %s. Cancels in %d." % [
				"button" if _waiting_pad else "key", NAMES[_waiting_action], ceili(_time_left)]


## Shows the screen with the current bindings and focuses the first one.
func open() -> void:
	_show_bindings()
	_status.text = "Choose a key or button to change it."
	show()
	(_cells[Settings.REMAPPABLE[0]][0] as Button).grab_focus()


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
	Settings.rebind(action, event)
	Settings.save_settings()
	Prompts.bindings_changed()
	_stop_waiting("%s is now %s." % [NAMES[action], _binding_text(action, pad)])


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


# An action's keys, such as "Up, W", or its buttons, such as "D-pad up".
func _binding_text(action: StringName, pad: bool) -> String:
	var names := PackedStringArray()
	for event in Settings.bindings(action, pad):
		if pad:
			names.append(Prompts.button_name((event as InputEventJoypadButton).button_index))
		else:
			names.append(Prompts.key_label(event as InputEventKey))
	return ", ".join(names) if not names.is_empty() else "-"
```

The options screen opens it. Replace everything in `scripts/options.gd`
with this:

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
```

**Why it works:** the Input Map can change while the game runs:
`InputMap.action_get_events` lists an action's bindings,
`action_erase_event` takes one away and `action_add_event` adds one, and
every `is_action_pressed` follows at once. `Settings` writes each action's
keys as physical key codes and its buttons as button numbers, in the
`[keys]` and `[pad]` sections of `settings.cfg`. It is the first autoload,
so it puts them back before any scene starts. While the screen waits,
`_input` runs before the menus see anything and marks every event as
handled, so the key you bind doesn't also press a button. Any key can be
bound, even Escape, so the countdown is the way to cancel.

**Screenshot:** ![The game's controls screen: Up "Up, W" and "D-pad up", Down "Down, S" and "D-pad down", Left "Left, A" and "D-pad left", Right "Right, D" and "D-pad right", Interact "E, Space" and "A", Pause "Escape" and "Start"; Up's keys are focused; below, "Choose a key or button to change it." and Back](../../docs/img/01/step-14-game.png)

**Checkpoint:** press **F5**, choose **Options**, then **Controls**.

- The list shows each action's keys and controller button, as above.
- Choose Interact's keys: the button reads **...** and the line below counts
  down, "Press a key for Interact. Cancels in 5." Press **F**: the list
  reads **F** and the line says "Interact is now F."
- Choose Pause's keys and press nothing: after five seconds the line says
  "Nothing changed." and Pause still reads **Escape**.
- With a controller, choose Interact's controller button and press the
  right shoulder button: the list reads **RB**.
- Start a **New Game**, pick up a parcel and stand at its mailbox: the
  prompt reads **F** on the keyboard and **RB** on the controller, and those
  deliver the parcel; E and A don't any more.
- Quit and press **F5** again: **Controls** still lists F and RB. To change
  them back, bind E and A again; step 15 adds a button for it.

![Interact's keys chosen: its button reads "..." and the line below says "Press a key for Interact. Cancels in 4."](../../docs/img/01/step-14-game-waiting.png)

![After pressing F: Interact's keys read F, and the line below says "Interact is now F."](../../docs/img/01/step-14-game-rebound.png)

![The courier at the red mailbox with Interact bound to F: the HUD prompt is a keycap reading F, next to Deliver](../../docs/img/01/step-14-game-prompt.png)

**If it goes wrong:** *the game stops at once with `Node not found:
"Controls" (relative to "/root/Title/Options")`.* The options scene has no
controls screen. Open `options.tscn` and drag `scenes/controls.tscn` onto
`Options`; keep the name `Controls`.

**Solution:** [solutions/step-14/](solutions/step-14/)

### Step 15: Clash warnings and reset to defaults

**Goal:** a key or button another action already uses asks first whether
to swap the two, and **Reset to defaults** brings back the original
bindings.

**Nodes and settings:**

1. **Reset and Back side by side.** Open `controls.tscn` and add an
   **HBoxContainer** child of `Menu` named `Buttons`, below `Status`:
   **Alignment** Center and **Separation** 8. Give it a **Button** named
   `Reset` with **Text** `Reset to defaults`, then drag `Back` onto
   `Buttons`, below `Reset`.

   ![The controls scene with Reset selected: Buttons, Reset and Back are boxed in the Scene dock, under Menu below Status; the 2D view shows Reset to defaults and Back side by side under the status line; the Inspector's Text, Reset to defaults, is boxed](../../docs/img/01/step-15-reset.png)
2. **The question.** Add a **Control** child of `Controls` named `Clash`,
   below `Panel`, and choose **Full Rect**: it covers the list, so the mouse
   can't reach the list while the question shows. Give it:
   - a **ColorRect** named `Shade`: **Full Rect**, **Color** `14184799`.
   - a **PanelContainer** named `Box`: **Layout > Anchors Preset**
     **Center**.

   Give `Box` a **VBoxContainer** named `Ask`, **Separation** 6, with two
   children:

   | Node | Name | Settings |
   | --- | --- | --- |
   | Label | `Question` | **Text** `E is already bound to Interact. Swap the two?`, **Horizontal Alignment** Center, **Autowrap Mode** Word (Smart), **Layout > Custom Minimum Size** (200, 0) |
   | HBoxContainer | `Answers` | **Alignment** Center, **Separation** 8 |

   Give `Answers` two **Button**s: `Swap` (**Text** `Swap`) and `Cancel`
   (**Text** `Cancel`). Click the eye next to `Clash` to hide it; the
   script shows it when it asks.

   ![The controls scene with Clash shown and Answers selected: Clash, Question and Answers are boxed in the Scene dock; the 2D view shows the question panel, "E is already bound to Interact. Swap the two?", with Swap and Cancel; the Inspector's Alignment, Center, is boxed](../../docs/img/01/step-15.png)

**Code:** `Settings` learns to find the action already using a key or
button, to swap two actions' bindings, and to put back the project's own.
Replace everything in `scripts/settings.gd` with this:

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
## the list shows them.
const REMAPPABLE: Array[StringName] = [&"move_up", &"move_down", &"move_left", &"move_right", &"interact", &"pause"]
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
## keys or all its buttons. The stick still moves the courier.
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

The controls screen asks before it binds a key or button that is in use,
and resets. Replace everything in `scripts/controls.gd` with this:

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
## What the list calls each action.
const NAMES: Dictionary[StringName, String] = {
	&"move_up": "Up",
	&"move_down": "Down",
	&"move_left": "Left",
	&"move_right": "Right",
	&"interact": "Interact",
	&"pause": "Pause",
}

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
		label.text = NAMES[action]
		_grid.add_child(label)
		_cells[action] = [_add_cell(action, false), _add_cell(action, true)]
	_reset.pressed.connect(_on_reset_pressed)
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
				"button" if _waiting_pad else "key", NAMES[_waiting_action], ceili(_time_left)]


## Shows the screen with the current bindings and focuses the first one.
func open() -> void:
	_show_bindings()
	_status.text = "Choose a key or button to change it."
	_clash.hide()
	show()
	(_cells[Settings.REMAPPABLE[0]][0] as Button).grab_focus()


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
		_stop_waiting("%s is already bound to %s." % [_event_text(event), NAMES[other]])
		_swap_action = action
		_swap_event = event
		_swap_other = other
		_question.text = "%s is already bound to %s. Swap the two?" % [_event_text(event), NAMES[other]]
		_clash.show()
		_swap.grab_focus()
		return
	Settings.rebind(action, event)
	_save()
	_stop_waiting("%s is now %s." % [NAMES[action], _binding_text(action, pad)])


func _on_swap_confirmed() -> void:
	_clash.hide()
	var pad := _swap_event is InputEventJoypadButton
	Settings.swap(_swap_action, _swap_other, _swap_event)
	_save()
	_show_bindings()
	_status.text = "%s is now %s, and %s is %s." % [NAMES[_swap_action], _binding_text(_swap_action, pad),
			NAMES[_swap_other], _binding_text(_swap_other, pad)]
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

**Why it works:** `action_using` looks through every other action's keys,
or buttons, for the same physical key or the same button number. A swap
gives the other action the bindings this one had, so no action is left with
nothing. `InputMap.load_from_project_settings` reloads every action as
**Project Settings > Input Map** has it, and saving then writes those
defaults over the old bindings in `settings.cfg`. The question is a panel on
the same screen rather than a separate window, and its two buttons point
their focus neighbours, and Tab's next and previous, at each other, so no
direction can wander off to the list behind it: Godot would otherwise move
the focus to the nearest control that way, even one under the shade. Godot's own **ConfirmationDialog** is a separate window: in
a test with 4.7.2, Escape answered it but a controller's B button never
reached it, so a player with only a controller couldn't say no.

**Screenshot:** ![The game's controls screen after E was pressed for Up: the list is shaded, and a panel in the middle asks "E is already bound to Interact. Swap the two?" with Swap focused and Cancel beside it; the status line below reads "E is already bound to Interact."](../../docs/img/01/step-15-game.png)

**Checkpoint:** press **F5**, choose **Options**, then **Controls**.

- Choose Up's keys and press **E**: the question asks whether to swap with
  Interact, and **Swap** is focused. Press **Enter** (or **A**): Up reads
  **E**, Interact reads **Up, W**, and the line says so.
- Choose Interact's controller button and press **Start** on a controller:
  the question names Pause. Press **B** (or **Escape**): nothing changes,
  the line says "Nothing changed." and the focus is back on Interact's
  button.
- Choose **Reset to defaults**: every action reads as it did at first, and
  the line says "Every binding is back to its default." Quit and run again:
  the defaults stay.
- Turn on **Large text** in Options and ask the question again: it still
  fits on the screen.

![The list after the swap: Up reads E and Interact reads "Up, W"; the line below says "Up is now E, and Interact is Up, W."](../../docs/img/01/step-15-game-swapped.png)

![The list after Reset to defaults: every action has its first bindings again, and the line below says "Every binding is back to its default."](../../docs/img/01/step-15-game-reset.png)

![The question with large text: the panel wraps "E is already bound to Interact. Swap the two?" onto three lines above Swap and Cancel, inside the screen](../../docs/img/01/step-15-game-large.png)

**If it goes wrong:** *the game stops at once with `Node not found:
"Panel/Scroll/Menu/Buttons/Back" (relative to
"/root/Title/Options/Controls")`.* `Back` is still a child of `Menu`. Open
`controls.tscn` and drag `Back` onto `Buttons`.

**Solution:** [solutions/step-15/](solutions/step-15/)

## Wrap-up

### Step 16: How the art and audio were made

**Goal:** rebuild the lesson's art and sounds from their sources, and learn
where to change one. This step is optional: nothing in your project changes,
and you can keep the files you copied in at step 2.

**Nodes and settings:** none in your project. This step runs in the course
folder, the one that holds the course's `tools/` folder and this lesson's
`source/` folder. The public copy of the course has neither, because the art
and sounds aren't released for reuse. If your copy has no `source/` folder,
read on to see how they were made, then go on to step 17.

The sources, in `source/` beside this README:

| File | What it is | What it makes |
| --- | --- | --- |
| `art/courier.lua` | A Lua script that Aseprite runs | The courier's four layer sheets: body, uniform, hair and cap |
| `art/town_tiles.lua` | The same | The ground and wall tiles, one sheet each per season |
| `art/props.lua` | The same | The parcels, mailboxes, bench, lamp and tree, one sheet per season, and their shadows |
| `art/hud.lua`, `art/title_logo.lua` | The same | The HUD icons, the prompt glyphs and the title |
| `art/course_ui.lua` | The same | Copies the course's font and menu kit into `assets/ui/` |
| `audio/*.bfxr` | Bfxr sound settings, as bfxr.net saves them | The seven sound effects |
| `audio/music_town.ceol` | A Boscaceoil Blue song | The town music |

Each art script draws its sheets pixel by pixel, with the course's drawing
helpers (`shared/lua/`) and only the colours in `shared/palette.gpl`. It
saves a layered `.aseprite` file beside itself, to look at in Aseprite, and
exports each sheet as a PNG with a small `.json` file that says which script
drew it.

To run the builds you need Git Bash, Aseprite (1.2.15 or later), the Godot
4.7.2 console build (`Godot_v4.7.2-stable_win64_console.exe`), Node.js with
the Bfxr2 library, and Boscaceoil Blue 3.1.2. Copy
`tools/local.env.example` to `tools/local.env` and put the path to each one
in it; the course's own `README.md` lists them.

**Code:** none. This step runs the course's two build scripts.

**Why it works:** `tools/build_art.sh` runs each script in `source/art/`
with Aseprite's `-b` (batch) option, which draws and saves without opening a
window. Then Godot runs headless: `check_art` checks every sheet against the
art rules (64-pixel cells for the courier, one shared layout for the four
seasons), `make_resources` writes the courier's SpriteFrames and the menu
Theme, and `starter/` is filled again. `tools/build_audio.sh` plays each
`.bfxr` through the Bfxr2 library under Node, the same sound bfxr.net would
export. Boscaceoil Blue exports the song, which is then cut to exactly one
loop, and Godot sets its **Loop Mode** to Forward, as you did by hand in step
2. The scripts make the same files every time, so a rebuild with nothing
changed writes every file again byte for byte the same.

**Screenshot:** ![The Godot editor with town_props_summer.png selected and boxed in the FileSystem dock; the Inspector previews the sheet: four parcels in a row, the four mailboxes below them, then the bench, the lamp and the tree](../../docs/img/01/step-16.png)

**Checkpoint:** open Git Bash in the course folder.

- Run `bash tools/build_art.sh projects/01-input-lab`. It prints one line
  per script, such as `== art: projects/01-input-lab/source/art/courier.lua`,
  then `art ok (20 sheets)`, `make_resources: wrote 5 resource(s)` and
  `starter built (39 files)`, and ends with `manifest updated (56 files)`.
- Run `bash tools/build_audio.sh projects/01-input-lab`. It prints a
  `rendered` line for each of the seven sounds, each with `peak -6.0 dBFS`,
  then `exported` for `music_town.wav` with `8 bars, 784000 frames, 0
  clipped`.
- Run `git status projects/01-input-lab`: no file in `assets/` or `starter/`
  is listed. Both builds wrote them all again, and nothing changed.
- In your own project, click `assets/art/town_props_summer.png` in the
  FileSystem dock: the Inspector shows the sheet `props.lua` drew, as in the
  screenshot.

**To change a picture or a sound,** change its source, never the file in
`assets/`: the next build would draw over it.

- **Art:** edit the Lua script, for example a colour or a pixel map, and run
  `build_art.sh` again.
- **A sound:** open its `.bfxr` file at bfxr.net, change it, save it over
  the old file, and run `build_audio.sh` again.
- **The song:** open `music_town.ceol` in Boscaceoil Blue, change it, save,
  and run `build_audio.sh` again.

Then copy the files that changed from `projects/01-input-lab/starter/assets/`
into your project's `assets/`, over the old ones. Godot imports them again
the next time its window comes to the front.

**If it goes wrong:** *the build stops at once with `ASEPRITE is not set or
not found (set it in tools/local.env)`.* `tools/local.env` has no
`ASEPRITE=` line, or its path is wrong. Open the file and give the full path
to `Aseprite.exe`, with forward slashes, such as
`ASEPRITE="C:/Program Files/Aseprite/Aseprite.exe"`. The audio build says the
same about `NODE`, `BFXR2` or `BOSCA` when one of those is missing.

**Solution:** [solutions/step-16/](solutions/step-16/), the same as step 15:
this step changes nothing in your project.

### Step 17: Export for Windows

**Goal:** build the game as a Windows program, `Input Lab.exe`, that runs
without the Godot editor, and play it from start to finish with only a
controller.

**Nodes and settings:**

1. **Export templates.** Godot builds the `.exe` from a ready-made Windows
   template, which you download once for each Godot version. Choose
   **Editor > Manage Export Templates**. If the bottom of the window says
   "Offline mode, some functionality is not available.", click **Go
   Online**. Under **Available Templates**, open **Desktop > Windows**,
   tick **Windows x86_64**, then click **Install Selected Templates** at the
   top. When the download ends, **Windows x86_64** moves down to **Installed
   Templates**. Click **Close**.

   ![The Export Template Manager: version 4.7.2.stable on the left; under Installed Templates, Windows x86_64 is boxed, with ICU Data below it under Common](../../docs/img/01/step-17-templates.png)
2. **A folder for the build.** In the **FileSystem** dock, right-click
   `res://`, choose **Create New > Folder...** and name it `build`.
3. **The Windows preset.** Choose **Project > Export**, click **Add...** and
   pick **Windows Desktop**. Then set:

   | Where | Setting | Value |
   | --- | --- | --- |
   | Above the tabs | **Export Path** | `build/Input Lab.exe` |
   | **Options** tab | **Binary Format > Embed PCK** | On |
   | **Resources** tab | **Filters to exclude files/folders from project** | `tests/*` |

   **Embed PCK** puts the game's files inside the `.exe`, so the whole game
   is one file you can copy anywhere. The filter keeps out the tests you
   add in step 18: they check the game, and players don't need them. Godot
   saves the preset in `export_presets.cfg`, beside `project.godot`.

   ![The Export dialog's Resources tab for the Windows Desktop preset: Export Mode reads "Export all resources in the project", and the box under "Filters to exclude files/folders from project", boxed, reads tests/*](../../docs/img/01/step-17-resources.png)
4. **Export.** Click **Export Project...** at the bottom of the dialog. The
   file dialog opens in `build` with the name `Input Lab.exe`. Untick
   **Export With Debug** and click **Save**. Godot packs the game in a few
   seconds.

**Code:** none. The export is all settings.

**Why it works:** an export template is Godot's engine built without the
editor, one for each platform. Exporting copies the Windows template and
packs every resource your game uses, its scenes, scripts, art and sounds,
into a `.pck` file; with **Embed PCK** on, Godot puts that pack inside the
`.exe` itself. With **Export With Debug** off, Godot uses the release
template, the one meant for players, without the debugger the editor talks
to. The game still keeps its options and saves in `user://`, which for a
Windows game is `%APPDATA%\Godot\app_userdata\Input Lab`, the same folder as
when you press F5. So the exported game finds the saves and options you
made while testing.

**Screenshot:** ![The Export dialog with the Windows Desktop preset: Export Path, boxed, reads build/Input Lab.exe; on the Options tab, Binary Format > Embed PCK, boxed, is On; the buttons Export All..., Export Project..., Export PCK/ZIP... and Close are along the bottom](../../docs/img/01/step-17.png)

**Checkpoint:** in Windows Explorer, open your project's folder (the
**Project Path** from step 1), then `build`.

- `Input Lab.exe` is there, a little over 100 MB, and nothing else.
- Double-click it. The title opens in its own 1280 × 720 window, with the
  music, and the Godot editor isn't needed.
- Put the keyboard and mouse aside and play with only a controller: press
  **A** on **New Game** and on a slot, walk with the stick or the D-pad,
  pick up a parcel, then press **Start**. Move down to **Save** and press
  **A**, then **Return to Title**. On the title, move down to **Quit** and
  press **A**: the window closes.

**If it goes wrong:** *the Export dialog says "Export templates for this
platform are missing", lists "No export template found at the expected
path" twice, and **Export Project...** is greyed out.* The Windows templates
aren't installed for this Godot version. Close the dialog and do part 1
again; make sure **Windows x86_64** shows under **Installed Templates**.

**Solution:** [solutions/step-17/](solutions/step-17/)

### Step 18: Run the tests

**Goal:** copy the lesson's tests into your project and run them all on one
screen: every test should read PASS.

**Nodes and settings:**

1. In Windows Explorer, open this lesson's `starter` folder and copy its
   `tests` folder into your project folder, next to `project.godot`.
2. Switch back to Godot. The FileSystem dock now shows `tests` with seven
   files: `run_tests.gd`, `run_tests.tscn`, `run_tests_screen.gd`, and the
   tests themselves, `test_part1.gd` to `test_part3.gd` and
   `test_wrapup.gd`.
3. Double-click `tests/run_tests.tscn` to open it. It is ready-made: a
   **Label** for the totals, a **RichTextLabel** for the results and a
   **Label** with the keys.

   ![The test screen open in the editor: run_tests.tscn is boxed in the FileSystem dock, in the tests folder; the Scene dock shows RunTests, Background, Column, Summary, Results and Hint; the 2D view shows "Running the tests..." at the top and "Up and Down: scroll    Escape or B: quit" at the bottom](../../docs/img/01/step-18.png)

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

**Why it works:** each test is a method named `test_sNN_<what>`, where NN is
the step that makes it pass. It loads part of the game, presses actions or
waits, and returns `""` for a pass or a message saying what it expected. The
tests open scenes, change the current scene and pause the game, so they
can't run inside the screen that shows them. Instead,
`OS.create_process` starts a second copy of Godot, the same program your
editor runs, with `--headless`, so it opens no window, and with
`tests/run_tests.gd` as its script. That copy writes each result to
`user://test_report.txt` as it goes. The screen reads the new lines every
frame and colours them, and `OS.kill` stops the second copy if you close the
window early. The same tests also run from a command line:
`godot --headless --path <your project folder> --script
res://tests/run_tests.gd`.

**Screenshot:** ![The test screen after the run: "85 passed, 0 failed, 0 pending" at the top, then a list of green PASS lines ending with test_s15_reset_to_defaults and test_s17_windows_export_preset, a scroll bar on the right, and "Up and Down: scroll    Escape or B: quit" at the bottom](../../docs/img/01/step-18-game.png)

**Checkpoint:** with `run_tests.tscn` open, press **F6** (Run Current
Scene).

- The top line counts the seconds, "Running the tests... 12 s", and PASS
  lines appear one after another for about half a minute.
- At the end the top line reads **85 passed, 0 failed, 0 pending**, and
  every line is a green PASS.
- Press **Up** and **Down**, or the D-pad or the stick, to scroll the list.
  Press **Escape**, or **B** on a controller, to close the window.
- Press **F5**: the game still starts at the title. F6 runs only the scene
  that's open; F5 runs the main scene.

**If it goes wrong:** *a red line reads `FAIL
test_s17_windows_export_preset: no export_presets.cfg: add a Windows Desktop
preset in Project > Export`.* Step 17's preset is missing, so the project
has nothing to export with. Do step 17's part 3 again. Every FAIL works this
way: the number after `test_s` is the step to look at again, and the message
says what the test expected. Compare your project with that step's solution
folder.

**Solution:** [solutions/step-18/](solutions/step-18/)

## What you built

- **Part 1:** a game that starts, pauses and saves. A title, a pause menu,
  options and three save slots, all reached with the keyboard, a controller
  or the mouse. Saves are written to a `.tmp` file first, and the last good
  save is kept as a `.bak`.
- **Part 2:** the delivery run. A town painted on TileMapLayers, parcels and
  mailboxes, and a three-minute day that ends in a win or a loss.
- **Part 3:** keyboard and controller as equals. Prompts that follow the
  last device used, controllers plugged in and pulled out while the game
  runs, and every action rebindable, with a warning when a key clashes.
- **Wrap-up:** how the art and sounds are made, a Windows `.exe`, and tests
  that check every step.

## Exercises

Try these in your own project. Run the tests after each one: they should
still pass.

1. **A winter town.** `starter/assets/art/` has every town sheet in four
   seasons, all with the same layout, so swapping a season is a matter of
   swapping textures. Change `town_ground_summer.png` and
   `town_walls_summer.png` to their `_winter` sheets in the TileSet
   (`scenes/town_tiles.tres`: select each atlas in the **TileSet** panel and
   drag the new sheet onto its **Texture**). Change `town_props_summer.png`
   to `town_props_winter.png` in `scenes/parcel.tscn`, `scenes/mailbox.tscn`
   and `scenes/tree.tscn` (each one's **Sprite** node), and in the
   `preload` at the top of `scripts/hud.gd`. The trees go bare and the
   ground turns to snow. Try spring and autumn too.
2. **A sprint button.** Add a `sprint` action in the Input Map with a key
   (Shift) and a controller button (X), both on **All Devices**. In
   `courier.gd`, walk faster while `Input.is_action_pressed("sprint")` is
   true. Then add `&"sprint"` to `Settings.REMAPPABLE` and a `"Sprint"` name
   to the controls screen's `NAMES`, so it can be bound again in **Options
   > Controls** like the others.
3. **A longer or shorter day.** Change `DAY_LENGTH` in `scripts/game.gd`
   and play: how many parcels can you deliver in 90 seconds?
