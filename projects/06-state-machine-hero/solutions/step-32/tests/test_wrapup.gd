# SPDX-License-Identifier: MIT
# Tests for the wrap-up (steps 31 and 32). Step 31 adds the export preset and
# step 32 adds these tests, so only the preset has something to check.
extends Node

const PRESETS := "res://export_presets.cfg"


# Step 31: export for Windows ----------------------------------------------

func test_s31_windows_export_preset() -> Variant:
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
			return "set the Export Path to build/State Machine Hero.exe"
		if not str(presets.get_value(section, "exclude_filter", "")).contains("tests/*"):
			return "add tests/* to Resources > Filters to exclude files/folders, so the game leaves the tests out"
		return ""
	return "export_presets.cfg has no Windows Desktop preset: add one in Project > Export"
