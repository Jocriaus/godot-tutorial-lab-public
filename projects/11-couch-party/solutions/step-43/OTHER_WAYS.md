# Step 43: A Windows export: other ways

This page lists other ways to build what step 43 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Each item is marked to show how it was checked:
- **(API checked):** every engine name in the snippet exists in Godot 4.7.2, and the snippet parses.
- **(run):** what it does was also measured in a small test script (a probe).
- **(not run):** an editor action, a command line or a sketch.

**The lesson's way:**
- **Version and icon** in Project Settings, **Application > Config**.
- **A Windows Desktop preset** made in **Project > Export**: one `.exe` with the game inside it (Embed PCK), the icon scaled with Nearest, the product's name, and the tests left out.
- **A release export** from the Export dialog, with **Export With Debug** unticked.

## Exporting

- ★ **From the command line.** Once the preset exists, Godot can export without opening the editor, which is handy for a script that builds every release the same way. The path after the preset's name is optional: without it, the preset's **Export Path** is used. (run)

  ```
  godot --headless --path "C:/path/to/your/project" --export-release "Windows Desktop"
  ```

  `--export-debug` makes a debug build, and `--export-pack` only the game's files, as a `.pck` or `.zip`.

- **The pack beside the `.exe`.** With **Embed PCK** off, the export writes `Couch Party.exe` and `Couch Party.pck`. The `.exe` is Godot's player, with your icon and details, and the `.pck` holds your game. That's two files to hand over, but an update can replace the `.pck` alone. (not run)

- **Only what the scenes use.** On the **Resources** tab, **Export Mode** can be **Export selected scenes (and dependencies)** instead of all resources. It makes a smaller build, but anything the game loads by a path in a string, rather than through a scene or resource, is left out unless you add it to **Filters to export non-resource files/folders**. Test the build well. (not run)

## The version and the icon

- **The game's version, not Godot's.** The title reads the project's setting. `Engine.get_version_info()` gives Godot's own version, which a bug report also wants: (run)

  ```gdscript
  var game_version := str(ProjectSettings.get_setting("application/config/version", ""))
  var engine: Dictionary = Engine.get_version_info()
  print("Couch Party %s on Godot %s" % [game_version, engine["string"]])
  ```

- **A version from the date.** Godot doesn't number builds for you. A small script run before each export can write the version into `project.godot`: (run)

  ```gdscript
  extends SceneTree

  func _initialize() -> void:
  	var today := Time.get_date_dict_from_system()
  	ProjectSettings.set_setting("application/config/version",
  			"%d.%d.%d" % [today["year"] - 2000, today["month"], today["day"]])
  	ProjectSettings.save()
  	quit()
  ```

  Run it with `godot --headless --path <project> --script res://set_version.gd`: on 17 December 2026 the version becomes 26.12.17. Windows keeps each part of a file version below 65536, so a whole date such as 20261217 can't be one part.

- **An `.ico` of your own.** The preset's **Icon** also takes a Windows `.ico` file, which can hold a picture drawn for each size instead of one picture scaled. (not run)

## Handing it over

- ★ **A portable build.** The shell's `UserFolder` checks for a file named `._sc_` beside the `.exe`. With one there, settings, saves, records and achievements go into a `user_data` folder beside the game instead of `%APPDATA%`, so a USB stick carries everything. Godot's log still goes to `%APPDATA%`. Game 10's step 40 tries it. (not run here)

- **An installer.** A free tool such as Inno Setup turns the `.exe` into an installer with a Start menu entry and an uninstaller. Game 10's step 40 builds one. (not run here)

- **Signing.** Windows SmartScreen warns about an unsigned `.exe` downloaded from the internet. The preset's **Codesign** section signs it with your certificate through Windows' `signtool`, if you have one. (not run)

- **Other systems.** **Add...** in the Export dialog has a preset for each platform: game 10's step 41 adds Linux for the Steam Deck. A Web export needs the GL Compatibility renderer, which this game already uses. (not run)
