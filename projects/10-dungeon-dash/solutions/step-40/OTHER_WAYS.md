# Step 40: A portable build and an installer: other ways

Other ways to build what step 40 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a shell script, UserFolder, says where the game's own files go. In an exported
game with a file named `._sc_` or `_sc_` beside its `.exe` (the mark Godot's editor uses for
its self-contained mode), that is a `user_data` folder beside the `.exe`; anywhere else, it
is user://. Settings, the saves and the achievements ask it for their paths. The exported
game doesn't follow the mark by itself: with only `._sc_` beside it, the lesson's first
release build still wrote to `%APPDATA%\Godot\app_userdata\Dungeon Dash`. The portable zip
holds the `.exe` and `_sc_`; unzipped elsewhere and played, its save went to
`user_data\saves\slot_1.json` beside it, and Continue was lit the next time. Godot's log
still went to `%APPDATA%`, because the engine opens it before any script runs. The installer
is an Inno Setup script that installs for the player alone (no administrator), into
`%LOCALAPPDATA%\Programs\Dungeon Dash`, with a Start menu entry and an uninstaller; installed
that way, the game's Continue was dim, as its files are in `%APPDATA%`.

Other ways:

**Choosing portable**
- ★ **A switch on the command line.** Portable when the game starts with `--portable`
  after Godot's `++` separator, from a shortcut. Trade-off: no file to make, but the player
  must start the game from that shortcut every time; a double-click on the `.exe` isn't
  portable. (API checked)

  ```gdscript
  # SPDX-License-Identifier: MIT
  class_name UserFolder
  extends RefCounted
  ## Portable when the game is started with --portable after the "++"
  ## separator, from a shortcut such as:
  ##   "Dungeon Dash.exe" ++ --portable
  ## Godot passes what follows ++ to the game, in a release build too.

  const PORTABLE_FOLDER := "user_data"


  static func root() -> String:
  	if OS.has_feature("template") and "--portable" in OS.get_cmdline_user_args():
  		return OS.get_executable_path().get_base_dir().path_join(PORTABLE_FOLDER) + "/"
  	return "user://"


  static func path(name: String) -> String:
  	return root() + name
  ```
- **Portable when the folder is writable.** Try writing beside the `.exe`: a game unzipped
  to the player's own folder can, one installed under Program Files can't. Trade-off: no
  mark at all, but a game installed for one player (as the lesson's installer does, in
  their own `AppData\Local\Programs`) can write there too, and would turn portable without
  asking. (API checked)

  ```gdscript
  # SPDX-License-Identifier: MIT
  class_name UserFolder
  extends RefCounted
  ## Portable whenever the game may write beside its .exe: unzipped to a
  ## folder of the player's, yes; installed under Program Files, no.

  const PORTABLE_FOLDER := "user_data"


  static func root() -> String:
  	if not OS.has_feature("template"):
  		return "user://"
  	var folder := OS.get_executable_path().get_base_dir().path_join(PORTABLE_FOLDER)
  	DirAccess.make_dir_recursive_absolute(folder)
  	var probe := FileAccess.open(folder.path_join(".write_test"), FileAccess.WRITE)
  	if probe == null:
  		return "user://"
  	probe = null
  	DirAccess.remove_absolute(folder.path_join(".write_test"))
  	return folder + "/"


  static func path(name: String) -> String:
  	return root() + name
  ```
- **The log beside the game too.** Godot's `--log-file` option (allowed in a release build)
  moves the log; a shortcut that starts `"Dungeon Dash.exe" --log-file
  user_data\logs\godot.log` keeps everything beside the game. Trade-off: again only from
  the shortcut. (not run)
- **override.cfg.** An exported game reads an `override.cfg` beside its `.exe` and lets it
  change project settings, such as turning Debug > File Logging off for the portable
  build. Trade-off: one more file, and a player can edit it. (not run)

**Packing it**
- ★ **Zip from the command line.** PowerShell's `Compress-Archive -Path "Dungeon Dash"
  -DestinationPath "Dungeon Dash 1.0.0 portable.zip"` makes the same zip as Explorer's
  Send to > Compressed (zipped) folder, so a build script can make it. The lesson's zip was
  38 MB for a 108 MB `.exe`. (run)
- **One file, no zip.** The `.exe` alone, with Embed PCK on, is already the whole game.
  Trade-off: no `_sc_` can travel with it, so it isn't portable. (not run)
- **A store does it.** itch.io's app and Steam install, update and uninstall the game, and
  Steam Cloud can carry the saves. Trade-off: their own upload tools and rules, and the
  saves in `%APPDATA%` must be listed for the cloud. (not run)

**The installer**
- ★ **The version from the `.exe`.** Inno Setup's preprocessor reads the exported `.exe`'s
  version, so the installer can't disagree with Project Settings. In a test compile it gave
  `1.0.0.0`: Windows' four numbers, not the project's three. (run)

  ```ini
  ; The installer takes its version from the exported .exe, so it can't
  ; disagree with Project Settings > Application > Config > Version.
  #define AppExe "..\build\Dungeon Dash.exe"
  #define AppVersion GetVersionNumbersString(AppExe)

  [Setup]
  AppName=Dungeon Dash
  AppVersion={#AppVersion}
  DefaultDirName={autopf}\Dungeon Dash
  PrivilegesRequired=lowest
  OutputDir=..\build
  OutputBaseFilename=Dungeon Dash {#AppVersion} Setup

  [Files]
  Source: "{#AppExe}"; DestDir: "{app}"
  ```
- **An AppId.** Give `[Setup]` an `AppId` (a GUID; Inno Setup's Tools > Generate GUID makes
  one), so a later version installs over this one and Apps lists one entry, even if the name
  changes. Without it, Inno Setup uses AppName. (not run)
- **For everyone.** `PrivilegesRequired=admin` installs into Program Files for every
  account, and asks for an administrator; `PrivilegesRequiredOverridesAllowed=dialog` lets
  the player choose. Trade-off: the game folder can't be written there, which is fine, as
  the files go to `%APPDATA%`. (not run)
- **The game's icon on the setup.** `SetupIconFile` takes an `.ico`; the lesson's setup has
  Inno Setup's own icon, as Godot builds its `.ico` only inside the exported `.exe`.
  Trade-off: an `.ico` to make, for example the 16, 32 and 48 pixel sizes drawn by hand.
  (not run)
- **Other installer makers.** NSIS, WiX (an `.msi`) and MSIX (the Microsoft Store's
  format) do the same work in their own languages. Trade-off: Inno Setup's script is the
  shortest of them for a one-file game. (not run)
