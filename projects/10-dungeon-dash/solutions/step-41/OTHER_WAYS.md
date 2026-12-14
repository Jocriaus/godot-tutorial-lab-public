# Step 41: Linux and the Steam Deck: other ways

Other ways to build what step 41 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe) or in the exported game; **(not run)** an editor action, a command line or a sketch.

Lesson's way: a second export preset, Linux, exports one file,
`build/linux/Dungeon Dash.x86_64`, with the `.pck` embedded, for x86_64, leaving out
`tests/*` as the Windows preset does. Prompts gets Valve's vendor ID (`0x28DE`) and the
word `steam`, so the Steam Deck's controls and Steam Input's virtual controller show Xbox
buttons. The game was played on Ubuntu 24.04 under WSL (Windows' Linux), in a 1280 x 800
window, the Deck's screen: the title, the menus by keyboard, a new run into the dungeon, the
pause menu, and Continue lit after a restart, with the save in
`~/.local/share/godot/app_userdata/Dungeon Dash/saves`. The game was drawn 4 times over with
a 40 pixel band above and below. It was not run on a Deck, and no controller was tried on
Linux.

Other ways:

**On the Deck**
- ★ **Start in fullscreen on a Deck.** Steam sets `SteamDeck=1` for the games it starts on
  a Deck, so a first run there can go fullscreen before the player opens Options.
  Trade-off: off the Deck (or started outside Steam) the variable isn't there, which is the
  point. (API checked)

  ```gdscript
  # SPDX-License-Identifier: MIT
  extends Node
  ## Starts in fullscreen the first time the game runs on a Steam Deck. Steam
  ## sets SteamDeck=1 for the games it starts there.


  static func on_steam_deck() -> bool:
  	return OS.get_environment("SteamDeck") == "1"


  func _ready() -> void:
  	# No settings yet: the player hasn't chosen a window mode.
  	if on_steam_deck() and not FileAccess.file_exists("user://settings.cfg"):
  		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
  ```
- **The Deck's own glyphs.** The Deck's buttons are A, B, X and Y in Xbox's places, so the
  lesson's Xbox glyphs are right. A fourth brand, Deck, could draw its own (the back buttons
  L4, R4, L5 and R5, the trackpads). Trade-off: more art for buttons the game doesn't use.
  The product ID tells the Deck's controls from other Valve controllers. (API checked)

  ```gdscript
  # SPDX-License-Identifier: MIT
  extends RefCounted
  ## Tells the Deck's own controls from other Valve controllers by product ID
  ## too. The IDs are the ones SDL lists for Valve.

  const VALVE := 0x28DE
  const DECK_CONTROLS := 0x1205
  const STEAM_VIRTUAL_GAMEPAD := 0x11FF


  static func is_deck_controls(device: int) -> bool:
  	var info := Input.get_joy_info(device)
  	var vendor := str(info.get("vendor_id", "")).to_int()
  	var product := str(info.get("product_id", "")).to_int()
  	return vendor == VALVE and product == DECK_CONTROLS
  ```
- ★ **No bands on 16:10.** With the stretch aspect Expand (Project Settings > Display >
  Window > Stretch > Aspect), a 1280 x 800 screen shows a 320 x 200 view at 4 times instead
  of 320 x 180 with bands; measured in a probe at 1280 x 800. Trade-off: the HUD must anchor
  to the edges, and every room shows 20 more pixel rows. (run)

  ```gdscript
  # SPDX-License-Identifier: MIT
  extends Node
  ## Fills a 16:10 screen instead of leaving bands: the viewport grows to show
  ## more of the world (320 x 200 on a 1280 x 800 screen).


  func _ready() -> void:
  	get_tree().root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
  ```
- **Add it to Steam in Desktop Mode.** On the Deck, Desktop Mode > Steam > Games > Add a
  Non-Steam Game to My Library, then pick the `.x86_64` file; it then appears in Game Mode,
  where Steam Input gives it the Xbox layout. (not run)
- **The Windows build under Proton.** Steam can run `Dungeon Dash.exe` on the Deck through
  Proton (its Windows layer), so one build serves both. Trade-off: a layer between the game
  and the Deck, and the saves then live in Proton's own Windows folders. (not run)
- **One-click deploy over SSH.** The preset's SSH Remote Deploy sends and starts the build
  on a Linux machine or a Deck with SSH turned on, from the editor's Remote Deploy button.
  Trade-off: SSH keys and a password on the Deck. (not run)

**Packing it**
- ★ **Keep the executable bit.** A zip made on Windows has no Linux permissions: unpacked
  on Linux, the game gave `Permission denied` (exit 126) until `chmod +x`. A `tar.gz` made
  on Linux keeps the bit: unpacked, the game started at once. (run)
- **Export from the command line.** `godot --headless --export-release "Linux"
  "build/linux/Dungeon Dash.x86_64"` builds the same file without opening the dialog, so
  one script can build Windows and Linux together. (run)
- **AppImage or Flatpak.** Both wrap the game with an icon and a menu entry for Linux
  desktops; Flatpak also sandboxes it. Trade-off: their own tools and manifests, for a game
  that is already one file. (not run)
- **Other architectures.** The preset's Architecture also offers arm64 (Raspberry Pi,
  ARM laptops), arm32 and x86_32; each needs its own export template. (not run)

**Running it**
- **The Wayland driver.** `--display-driver wayland` asks for Wayland instead of X11.
  Under WSL it started, with warnings about missing compositor features, then drew no
  frames, so the lesson keeps the default, X11 (which Wayland desktops run through
  XWayland). Not tried on a real Wayland desktop. (run)
- **Preview the Deck's screen on Windows.** Start the Windows build with `--resolution
  1280x800`, or set Project Settings > Display > Window > Size > Window Width Override and
  Height Override to 1280 and 800, to see the bands without Linux. (not run)
