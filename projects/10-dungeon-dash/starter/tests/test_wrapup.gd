# SPDX-License-Identifier: MIT
# Tests for the wrap-up (steps 39 to 43): a release build.
# They reach the game only through paths, node names and dynamic calls, so this
# file loads in the project as it stands after any step.
extends Node


# Step 39: a release checklist ----------------------------------------------------

const ICON := "res://assets/ui/app_icon.png"
const PRESETS := "res://export_presets.cfg"
const TITLE_SCENE := "res://shell/title.tscn"
const PRODUCT := "Dungeon Dash"
const EXPORT_PATH := "build/Dungeon Dash.exe"
## The export preset's Icon Interpolation: Nearest, so the icon's pixels stay
## square at every size.
const NEAREST := 0
## A sound to play, and the one script that may quit the game.
const SOUND := "res://assets/audio/sfx_join.wav"
const QUITTER := "res://shell/settings.gd"


# The project has a version, such as 1.0.0, and the game's own 16 x 16 icon.
func test_s39_version_and_icon() -> Variant:
	var version := str(ProjectSettings.get_setting("application/config/version", ""))
	if RegEx.create_from_string("^\\d+\\.\\d+\\.\\d+$").search(version) == null:
		return "Application > Config > Version should be three numbers such as 1.0.0, not '%s'" % version
	var icon := str(ProjectSettings.get_setting("application/config/icon", ""))
	if icon != ICON:
		return "Application > Config > Icon should be %s, not '%s'" % [ICON, icon]
	var texture := load(ICON) as Texture2D
	if texture == null or texture.get_size() != Vector2(16, 16):
		return "%s should load as a 16 x 16 picture" % ICON
	return ""


# The title shows the version in its corner, from the project's setting.
func test_s39_the_title_shows_the_version() -> Variant:
	var title := (load(TITLE_SCENE) as PackedScene).instantiate()
	add_child(title)
	await get_tree().process_frame
	var label := title.get_node_or_null("Version") as Label
	var text := label.text if label != null else "(no Label named Version)"
	var shown := label != null and label.is_visible_in_tree()
	title.free()
	var want := "v%s" % ProjectSettings.get_setting("application/config/version", "")
	if text != want or not shown:
		return "the title's Version label should show %s, not '%s' (shown %s)" % [want, text, shown]
	return ""


# A Windows Desktop preset for the release: the .exe in build/ with the game
# packed inside it and the tests left out; the icon scaled with Nearest; the
# product's name and description; the versions left empty, so the export
# takes the project's.
func test_s39_a_windows_release_preset() -> Variant:
	var presets := ConfigFile.new()
	if presets.load(PRESETS) != OK:
		return "the project needs export_presets.cfg: Project > Export > Add... > Windows Desktop"
	var preset := ""
	for section in presets.get_sections():
		if not section.ends_with(".options") and presets.get_value(section, "platform", "") == "Windows Desktop":
			preset = section
	if preset == "":
		return "export_presets.cfg should hold a Windows Desktop preset"
	var options := preset + ".options"
	var found := {
		"Export Path": presets.get_value(preset, "export_path", ""),
		"Embed PCK": presets.get_value(options, "binary_format/embed_pck", false),
		"Icon": presets.get_value(options, "application/icon", ""),
		"Icon Interpolation": presets.get_value(options, "application/icon_interpolation", -1),
		"Product Name": presets.get_value(options, "application/product_name", ""),
		"File Description": presets.get_value(options, "application/file_description", ""),
		"File Version": presets.get_value(options, "application/file_version", ""),
		"Product Version": presets.get_value(options, "application/product_version", ""),
	}
	var want := {
		"Export Path": EXPORT_PATH,
		"Embed PCK": true,
		"Icon": ICON,
		"Icon Interpolation": NEAREST,
		"Product Name": PRODUCT,
		"File Description": PRODUCT,
		"File Version": "",
		"Product Version": "",
	}
	for key: String in want:
		if typeof(found[key]) != typeof(want[key]) or found[key] != want[key]:
			return "the Windows Desktop preset's %s should be %s, not %s" % [key, want[key], found[key]]
	if not "tests/*" in str(presets.get_value(preset, "exclude_filter", "")):
		return "the preset should leave the tests out: tests/* in its Resources tab's exclude filter"
	return ""


# Every sound stops before the game quits: one still playing as it quits is
# reported at exit as leaked, a warning and an error in the player's log.
# Settings stops them when asked, and when the window's X is pressed.
func test_s39_quitting_stops_the_sounds() -> Variant:
	var settings := get_tree().root.get_node("Settings")
	if not settings.has_method(&"quit_game") or not settings.has_method(&"stop_sounds"):
		return "Settings should have quit_game() and stop_sounds()"
	var players: Array[Node] = [AudioStreamPlayer.new(), AudioStreamPlayer3D.new()]
	for player in players:
		player.set(&"stream", load(SOUND))
		add_child(player)
	var asked := _still_playing(players, func() -> void: settings.call(&"stop_sounds"))
	var closed := _still_playing(players,
			func() -> void: settings.notification(NOTIFICATION_WM_CLOSE_REQUEST))
	for player in players:
		player.free()
	if asked != 0:
		return "stop_sounds() should stop every sound: %d still playing" % asked
	if closed != 0:
		return "a close request should stop every sound: %d still playing" % closed
	return ""


# Only Settings quits the game: the title and the pause menu ask it to, so
# no quit skips stopping the sounds.
func test_s39_only_settings_quits() -> Variant:
	for dir: String in ["res://shell", "res://scripts"]:
		for file in _scripts_in(dir):
			if file == QUITTER:
				continue
			if ".quit(" in FileAccess.get_file_as_string(file):
				return "%s quits by itself: call Settings.quit_game() instead" % file
	return ""


# Step 40: a portable build and an installer --------------------------------------

const USER_FOLDER := "res://shell/user_folder.gd"
## The mark beside a portable build's .exe, and the folder its files go to.
const MARKER := "._sc_"
const PORTABLE := "user_data"
const INSTALLER := "res://installer/dungeon_dash.iss"
## A pretend game folder, inside the tests' own saves folder.
const FAKE_GAME := "user://test_saves/portable_game"


# An exported game with ._sc_ beside its .exe keeps its files in user_data
# beside it; without the mark, or run from the editor, in user://.
func test_s40_a_portable_folder() -> Variant:
	if not FileAccess.file_exists(USER_FOLDER):
		return "the shell needs %s" % USER_FOLDER
	var folder: Variant = load(USER_FOLDER)
	var game := ProjectSettings.globalize_path(FAKE_GAME)
	DirAccess.make_dir_recursive_absolute(game)
	var mark := game.path_join(MARKER)
	DirAccess.remove_absolute(mark)
	var plain := str(folder.call(&"root", game, true))
	var file := FileAccess.open(mark, FileAccess.WRITE)
	file.store_string("")
	file = null
	var portable := str(folder.call(&"root", game, true))
	var in_editor := str(folder.call(&"root", game, false))
	DirAccess.remove_absolute(mark)
	DirAccess.remove_absolute(game)
	if plain != "user://":
		return "an exported game without %s should keep its files in user://, not %s" % [MARKER, plain]
	if portable != game.path_join(PORTABLE) + "/":
		return "with %s beside the .exe, the files should go to %s, not %s" % [
				MARKER, game.path_join(PORTABLE) + "/", portable]
	if in_editor != "user://":
		return "run from the editor, the files should stay in user://, not %s" % in_editor
	return ""


# Settings, the saves and the achievements ask UserFolder where they go: no
# other script names user:// itself.
func test_s40_only_the_user_folder_names_user() -> Variant:
	for dir: String in ["res://shell", "res://scripts"]:
		for file in _scripts_in(dir):
			if file == USER_FOLDER:
				continue
			for line in FileAccess.get_file_as_string(file).split("\n"):
				var code := line.strip_edges()
				if not code.begins_with("#") and "user://" in code:
					return "%s names user:// itself: use UserFolder.path() (%s)" % [file, code]
	return ""


# The installer's script: the game's name and the project's version, the
# .exe from build/, an install for the player alone, and no ._sc_, as an
# installed game keeps its files in user://.
func test_s40_an_installer_script() -> Variant:
	if not FileAccess.file_exists(INSTALLER):
		return "the project needs the installer's script, %s" % INSTALLER
	# The script's lines without its comments, which start with ";".
	var text := ""
	for line in FileAccess.get_file_as_string(INSTALLER).split("\n"):
		if not line.strip_edges().begins_with(";"):
			text += line + "\n"
	var version := str(ProjectSettings.get_setting("application/config/version", ""))
	for want: String in ["AppName=" + PRODUCT, "AppVersion=" + version,
			"PrivilegesRequired=lowest", "build\\" + EXPORT_PATH.get_file()]:
		if want not in text:
			return "%s should have %s" % [INSTALLER, want]
	if MARKER in text:
		return "the installer must not install %s: an installed game keeps its files in user://" % MARKER
	return ""


# Step 41: Linux and the Steam Deck ------------------------------------------------

const LINUX_PATH := "build/linux/Dungeon Dash.x86_64"
## Valve's USB vendor ID: the Steam Deck's own controls, and the controller
## Steam Input shows a game, both laid out as an Xbox controller.
const VALVE := 0x28DE
## The Steam Deck's screen.
const DECK_SCREEN := Vector2i(1280, 800)


# A Linux preset beside the Windows one: the game in build/linux/, packed
# into the program, for 64-bit PCs like the Steam Deck, without the tests.
func test_s41_a_linux_preset() -> Variant:
	var presets := ConfigFile.new()
	if presets.load(PRESETS) != OK:
		return "the project needs export_presets.cfg"
	var preset := ""
	for section in presets.get_sections():
		if not section.ends_with(".options") and presets.get_value(section, "platform", "") == "Linux":
			preset = section
	if preset == "":
		return "export_presets.cfg should hold a Linux preset: Project > Export > Add... > Linux"
	var options := preset + ".options"
	var found := {
		"Export Path": presets.get_value(preset, "export_path", ""),
		"Embed PCK": presets.get_value(options, "binary_format/embed_pck", false),
		"Architecture": presets.get_value(options, "binary_format/architecture", ""),
	}
	var want := {"Export Path": LINUX_PATH, "Embed PCK": true, "Architecture": "x86_64"}
	for key: String in want:
		if typeof(found[key]) != typeof(want[key]) or found[key] != want[key]:
			return "the Linux preset's %s should be %s, not %s" % [key, want[key], found[key]]
	if not "tests/*" in str(presets.get_value(preset, "exclude_filter", "")):
		return "the Linux preset should leave the tests out: tests/* in its exclude filter"
	return ""


# The Steam Deck's controls show Xbox buttons: by Valve's vendor ID, or by
# "steam" in the name when the system gives no ID.
func test_s41_the_deck_shows_xbox_buttons() -> Variant:
	var prompts := get_tree().root.get_node("Prompts")
	var xbox := int(prompts.get(&"Brand").get(&"XBOX"))
	# Each way on its own: Valve's ID with no name, and each name with no ID.
	var cases := {
		"Valve's ID": prompts.call(&"brand_of", "", {"vendor_id": VALVE}),
		"Valve's ID as text": prompts.call(&"brand_of", "", {"vendor_id": str(VALVE)}),
		"Steam Deck, no ID": prompts.call(&"brand_of", "Steam Deck", {}),
		"Steam Virtual Gamepad, no ID": prompts.call(&"brand_of", "Steam Virtual Gamepad", {}),
	}
	for case: String in cases:
		if int(cases[case]) != xbox:
			return "%s should show Xbox buttons (brand %d), not brand %d" % [case, xbox, cases[case]]
	return ""


# On the Deck's 1280 x 800 screen the game is drawn 4 times over, in whole
# pixels, with a band above and below; 4 is also what the 3D view is
# scaled by.
func test_s41_fits_the_deck_screen() -> Variant:
	var mode := str(ProjectSettings.get_setting("display/window/stretch/mode"))
	var scale_mode := str(ProjectSettings.get_setting("display/window/stretch/scale_mode"))
	if mode != "canvas_items" or scale_mode != "integer":
		return "the stretch should be canvas_items and integer, not %s and %s" % [mode, scale_mode]
	var base := Vector2(ProjectSettings.get_setting("display/window/size/viewport_width"),
			ProjectSettings.get_setting("display/window/size/viewport_height"))
	var factor := floori(minf(DECK_SCREEN.x / base.x, DECK_SCREEN.y / base.y))
	if factor != 4:
		return "on 1280 x 800 the game should be drawn 4 times over, not %d" % factor
	return ""


# Step 42: how the art and sounds were made ----------------------------------------

# The kinds of file in assets/ that Godot imports (each has a .import file
# beside it), and the importers that leave a file to another one: the
# font's picture is read by the font itself, course_font.fnt.
const IMPORTED_KINDS: Array[String] = ["png", "wav", "fnt"]
const LEFT_ALONE: Array[String] = ["skip", "keep"]


# Every picture, sound, font and resource in assets/ loads, and every JSON
# file beside them parses: whatever rebuilt them (the scripts, or a copy of
# starter/) left nothing half-written.
func test_s42_every_asset_loads() -> Variant:
	var checked := 0
	for file in _files_in("res://assets"):
		var kind := file.get_extension()
		if kind == "json":
			if JSON.parse_string(FileAccess.get_file_as_string(file)) == null:
				return "%s isn't JSON Godot can read" % file
			checked += 1
			continue
		if kind != "tres" and kind not in IMPORTED_KINDS:
			continue
		if kind in IMPORTED_KINDS:
			var imported := ConfigFile.new()
			if imported.load(file + ".import") != OK:
				return "%s has no .import file: open the project in the editor to import it" % file
			if str(imported.get_value("remap", "importer", "")) in LEFT_ALONE:
				continue
		if ResourceLoader.load(file) == null:
			return "%s doesn't load: copy it from starter/ again" % file
		checked += 1
	if checked < 100:
		return "only %d files in assets/ load: copy starter/assets/ in again" % checked
	return ""


# Plays each player, runs `stop`, and counts the players still playing.
func _still_playing(players: Array[Node], stop: Callable) -> int:
	for player in players:
		player.call(&"play")
	stop.call()
	var playing := 0
	for player in players:
		if player.get(&"playing"):
			playing += 1
	return playing


# Every .gd file under `dir`, in its subfolders too.
func _scripts_in(dir: String) -> PackedStringArray:
	var found := PackedStringArray()
	for file in DirAccess.get_files_at(dir):
		if file.get_extension() == "gd":
			found.append(dir.path_join(file))
	for sub in DirAccess.get_directories_at(dir):
		found.append_array(_scripts_in(dir.path_join(sub)))
	return found

# Every file under `dir`, in its subfolders too, without Godot's .import
# and .uid files.
func _files_in(dir: String) -> PackedStringArray:
	var found := PackedStringArray()
	for file in DirAccess.get_files_at(dir):
		if file.get_extension() not in ["import", "uid"]:
			found.append(dir.path_join(file))
	for sub in DirAccess.get_directories_at(dir):
		found.append_array(_files_in(dir.path_join(sub)))
	return found
