# SPDX-License-Identifier: MIT
# Tests for the wrap-up (steps 30 and 31). Step 30 adds the export preset and
# step 31 copies these tests in, so they check the preset, and that no script
# reaches into another scene.
extends Node

const PRESETS := "res://export_presets.cfg"


# Step 30: export for Windows --------------------------------------------------

func test_s30_windows_export_preset() -> Variant:
	if not FileAccess.file_exists(PRESETS):
		return "no export_presets.cfg: add a Windows Desktop preset in Project > Export"
	var presets := ConfigFile.new()
	if presets.load(PRESETS) != OK:
		return "export_presets.cfg doesn't load"
	for section in presets.get_sections():
		if presets.get_value(section, "platform", "") != "Windows Desktop":
			continue
		var options := section + ".options"
		if not presets.get_value(options, "binary_format/embed_pck", false):
			return "turn on Options > Binary Format > Embed PCK, so the game is one .exe"
		if not str(presets.get_value(section, "export_path", "")).ends_with(".exe"):
			return "set the Export Path to build/NPC AI.exe"
		if not str(presets.get_value(section, "exclude_filter", "")).contains("tests/*"):
			return "add tests/* to Resources > Filters to exclude files/folders, so the game leaves the tests out"
		return ""
	return "export_presets.cfg has no Windows Desktop preset: add one in Project > Export"


# Every script reaches only into its own scene: up the tree it sends a
# signal, and across the game it uses the Events bus.
func test_s30_no_paths_out_of_a_scene() -> Variant:
	for path in _scripts("res://scripts"):
		var text := FileAccess.get_file_as_string(path)
		for bad in ["\"/root/", "\"../", "$\"..", "get_parent()"]:
			if text.contains(bad):
				return "%s uses %s: a script reaches only into its own scene; signal up, or use the bus" % [
						path.get_file(), bad]
	return ""


# Every .gd file under a folder, in its subfolders too.
func _scripts(dir: String) -> Array[String]:
	var found: Array[String] = []
	for file in DirAccess.get_files_at(dir):
		if file.get_extension() == "gd":
			found.append(dir.path_join(file))
	for sub in DirAccess.get_directories_at(dir):
		found.append_array(_scripts(dir.path_join(sub)))
	return found
