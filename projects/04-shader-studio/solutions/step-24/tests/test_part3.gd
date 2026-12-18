# SPDX-License-Identifier: MIT
# Tests for Part 3 (steps 20 to 22): graphics settings.
# They reach the game only through paths, node names and dynamic calls, so this
# file loads in the project as it stands after any step.
extends Node

const GARDEN_SCENE := "res://scenes/garden.tscn"
const SPIRIT_SCENE := "res://scenes/spirit.tscn"
const OPTIONS_SCENE := "res://shell/options.tscn"
const TEST_SETTINGS := "user://test_settings.cfg"
const EFFECTS: Array[StringName] = [&"water", &"sway", &"ripple", &"darkness"]


func _settings() -> Node:
	return get_tree().root.get_node("Settings")


# Points Settings at a test file and returns what _restore_settings needs.
func _use_test_settings() -> Dictionary:
	var settings := _settings()
	var saved := {"path": settings.get(&"path")}
	for property: StringName in [&"effects", &"vsync", &"show_fps"]:
		var value: Variant = settings.get(property)
		if value != null:
			saved[property] = value.duplicate() if value is Dictionary else value
	settings.set(&"path", TEST_SETTINGS)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	# Start with every effect on, as a new settings.cfg does, whatever the
	# player's own settings.cfg switched off.
	if settings.get(&"effects") is Dictionary:
		var effects := settings.get(&"effects") as Dictionary
		for effect: Variant in effects:
			effects[effect] = true
	return saved


func _restore_settings(saved: Dictionary) -> void:
	var settings := _settings()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	for property: String in saved:
		settings.set(property, saved[property])
	settings.call(&"apply")


func _wait_physics(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


# The garden on a new hunt, with no spirits in it.
func _empty_garden() -> Node2D:
	var saves := get_tree().root.get_node("Saves")
	saves.set(&"state", (saves.get(&"defaults") as Dictionary).duplicate(true))
	var garden := (load(GARDEN_SCENE) as PackedScene).instantiate() as Node2D
	add_child(garden)
	await _wait_physics(2)
	for child in garden.get_node("Field/Actors").get_children():
		if child.scene_file_path == SPIRIT_SCENE:
			child.free()
	return garden


func _shader_text(path: String) -> String:
	var shader := load(path) as Shader
	return shader.code if shader != null else ""


# Step 20: switches for every effect ----------------------------------------

func test_s20_two_global_uniforms_in_the_project() -> Variant:
	for uniform: String in ["fx_water", "fx_sway"]:
		var declared: Variant = ProjectSettings.get_setting("shader_globals/" + uniform)
		if not (declared is Dictionary) or (declared as Dictionary).get("type") != "bool":
			return "Project Settings > Globals > Shader Globals needs a bool named %s" % uniform
	if not _shader_text("res://shaders/water.gdshader").contains("global uniform bool fx_water"):
		return "water.gdshader must declare: global uniform bool fx_water"
	if not _shader_text("res://shaders/sway.gdshader").contains("global uniform bool fx_sway"):
		return "sway.gdshader must declare: global uniform bool fx_sway"
	return ""


func test_s20_settings_hold_four_effects() -> Variant:
	var settings := _settings()
	var names: Variant = settings.get(&"EFFECTS")
	if not (names is Dictionary) or (names as Dictionary).keys() != EFFECTS:
		return "Settings.EFFECTS must list water, sway, ripple and darkness, in that order"
	var effects: Variant = settings.get(&"effects")
	if not (effects is Dictionary) or (effects as Dictionary).keys() != EFFECTS:
		return "Settings.effects must hold a true or false for each of the four effects"
	if not settings.has_signal(&"applied"):
		return "Settings needs an applied signal"
	return ""


func test_s20_effects_round_trip_through_settings_cfg() -> Variant:
	var saved := _use_test_settings()
	var settings := _settings()
	var effects := settings.get(&"effects") as Dictionary
	effects[&"water"] = false
	effects[&"darkness"] = false
	effects[&"sway"] = true
	effects[&"ripple"] = true
	settings.call(&"save_settings")
	for effect in EFFECTS:
		effects[effect] = true
	settings.call(&"load_settings")
	var loaded: Array = [effects[&"water"], effects[&"sway"], effects[&"ripple"], effects[&"darkness"]]
	var config := ConfigFile.new()
	config.load(TEST_SETTINGS)
	var in_file: bool = config.has_section_key("effects", "water")
	_restore_settings(saved)
	if not in_file:
		return "settings.cfg has no [effects] section with a water key"
	if loaded != [false, true, true, false]:
		return "after save and load the effects are %s, expected [false, true, true, false]" % [loaded]
	return ""


func test_s20_options_switch_each_effect() -> Variant:
	var saved := _use_test_settings()
	var settings := _settings()
	var options := (load(OPTIONS_SCENE) as PackedScene).instantiate()
	add_child(options)
	await get_tree().process_frame
	options.call(&"open")
	var buttons: Dictionary[StringName, String] = {
		&"water": "WaterFx", &"sway": "SwayFx", &"ripple": "RippleFx", &"darkness": "DarknessFx",
	}
	var applied: Array[int] = [0]
	var count := func() -> void: applied[0] += 1
	settings.connect(&"applied", count)
	var err := ""
	for effect in buttons:
		var button := options.get_node_or_null("Panel/Scroll/Menu/" + buttons[effect]) as CheckButton
		if button == null:
			err = "Options needs a CheckButton named %s" % buttons[effect]
			break
		if not button.button_pressed:
			err = "%s isn't ticked though the effect is on" % buttons[effect]
			break
		button.button_pressed = false
		if (settings.get(&"effects") as Dictionary)[effect] != false:
			err = "unticking %s left Settings.effects[%s] on" % [buttons[effect], effect]
			break
	settings.disconnect(&"applied", count)
	options.free()
	_restore_settings(saved)
	if err == "" and applied[0] < 4:
		err = "Settings.applied was sent %d times for four switches" % applied[0]
	return err


func test_s20_darkness_off_leaves_a_flat_tint() -> Variant:
	var saved := _use_test_settings()
	var settings := _settings()
	var garden := await _empty_garden()
	var darkness := garden.get_node("Darkness") as CanvasItem
	var copy := garden.get_node("ScreenCopy") as CanvasItem
	var field := garden.get_node("Field") as CanvasItem
	var on: Array = [darkness.visible, copy.visible, field.modulate == Color.WHITE]
	(settings.get(&"effects") as Dictionary)[&"darkness"] = false
	settings.call(&"apply")
	var off: Array = [darkness.visible, copy.visible, field.modulate == Color.WHITE]
	(settings.get(&"effects") as Dictionary)[&"darkness"] = true
	settings.call(&"apply")
	var back: Array = [darkness.visible, copy.visible, field.modulate == Color.WHITE]
	garden.free()
	_restore_settings(saved)
	if on != [true, true, true]:
		return "with the darkness on, Darkness and ScreenCopy must show and Field keep its colours"
	if off != [false, false, false]:
		return "with the darkness off, Darkness and ScreenCopy must hide and Field take a night tint (got %s)" % [off]
	if back != [true, true, true]:
		return "switching the darkness back on didn't restore it"
	return ""


func test_s20_ripple_off_sends_no_ripple() -> Variant:
	var saved := _use_test_settings()
	var settings := _settings()
	(settings.get(&"effects") as Dictionary)[&"ripple"] = false
	settings.call(&"apply")
	var garden := await _empty_garden()
	var bearer := garden.get_node("Field/Actors/Bearer") as Node2D
	bearer.position = Vector2(200, 100)
	var spirit := (load(SPIRIT_SCENE) as PackedScene).instantiate() as Node2D
	spirit.set(&"zaps", 3)
	spirit.position = Vector2(236, 100)
	garden.get_node("Field/Actors").add_child(spirit)
	await _wait_physics(3)
	# Input reaches the game once per drawn frame, so wait for two of those.
	var press := InputEventAction.new()
	press.action = &"zap"
	press.pressed = true
	Input.parse_input_event(press)
	await get_tree().process_frame
	await get_tree().process_frame
	await _wait_physics(2)
	var release := InputEventAction.new()
	release.action = &"zap"
	Input.parse_input_event(release)
	await get_tree().process_frame
	await get_tree().process_frame
	var left: int = spirit.get(&"_zaps_left")
	var shown := (garden.get_node("Ripple") as CanvasItem).visible
	garden.free()
	_restore_settings(saved)
	if left != 2:
		return "the zap didn't hit (the spirit has %d zaps left)" % left
	if shown:
		return "with Zap ripple off, a zap still showed the ripple"
	return ""


# Step 21: quality presets and V-Sync ---------------------------------------

func test_s21_presets_set_the_switches_together() -> Variant:
	var saved := _use_test_settings()
	var settings := _settings()
	var want: Dictionary[String, Array] = {
		"Low": [false, false, false, false],
		"Medium": [true, true, false, false],
		"High": [true, true, true, true],
	}
	var err := ""
	for preset_name in want:
		settings.call(&"use_preset", preset_name)
		var effects := settings.get(&"effects") as Dictionary
		var got: Array = [effects[&"water"], effects[&"sway"], effects[&"ripple"], effects[&"darkness"]]
		if got != want[preset_name]:
			err = "%s sets water, sway, ripple, darkness to %s, expected %s" % [preset_name, got, want[preset_name]]
			break
		if settings.call(&"preset") != preset_name:
			err = "after use_preset(%s), preset() says %s" % [preset_name, settings.call(&"preset")]
			break
	if err == "":
		(settings.get(&"effects") as Dictionary)[&"sway"] = false
		if settings.call(&"preset") != "Custom":
			err = "High with the reeds switched off is called %s, expected Custom" % settings.call(&"preset")
	_restore_settings(saved)
	return err


func test_s21_quality_button_steps_through_the_presets() -> Variant:
	var saved := _use_test_settings()
	var settings := _settings()
	settings.call(&"use_preset", "High")
	var options := (load(OPTIONS_SCENE) as PackedScene).instantiate()
	add_child(options)
	await get_tree().process_frame
	options.call(&"open")
	var quality := options.get_node_or_null("Panel/Scroll/Menu/Quality") as Button
	var err := ""
	if quality == null:
		err = "Options needs a Button named Quality"
	else:
		var texts: Array[String] = [quality.text]
		for i in 3:
			quality.pressed.emit()
			texts.append(quality.text)
		var water := options.get_node("Panel/Scroll/Menu/WaterFx") as CheckButton
		var darkness := options.get_node("Panel/Scroll/Menu/DarknessFx") as CheckButton
		var ticks: Array = [water.button_pressed, darkness.button_pressed]
		darkness.button_pressed = false
		texts.append(quality.text)
		if texts != ["Quality: High", "Quality: Low", "Quality: Medium", "Quality: High", "Quality: Custom"]:
			err = "the Quality button read %s" % [texts]
		elif ticks != [true, true]:
			err = "back on High, Water ripples and Darkness should both be ticked (got %s)" % [ticks]
	options.free()
	_restore_settings(saved)
	return err


func test_s21_vsync_steps_and_is_saved() -> Variant:
	var saved := _use_test_settings()
	var settings := _settings()
	settings.set(&"vsync", "On")
	var options := (load(OPTIONS_SCENE) as PackedScene).instantiate()
	add_child(options)
	await get_tree().process_frame
	options.call(&"open")
	var button := options.get_node_or_null("Panel/Scroll/Menu/VSync") as Button
	var err := ""
	if button == null:
		err = "Options needs a Button named VSync"
	else:
		var texts: Array[String] = [button.text]
		for i in 3:
			button.pressed.emit()
			texts.append(button.text)
		button.pressed.emit()
		settings.call(&"save_settings")
		settings.set(&"vsync", "On")
		settings.call(&"load_settings")
		if texts != ["V-Sync: On", "V-Sync: Adaptive", "V-Sync: Off", "V-Sync: On"]:
			err = "the V-Sync button read %s" % [texts]
		elif settings.get(&"vsync") != "Adaptive":
			err = "V-Sync loaded from settings.cfg as %s, expected Adaptive" % settings.get(&"vsync")
	options.free()
	_restore_settings(saved)
	return err


# Step 22: what an effect costs ---------------------------------------------

func test_s22_show_fps_is_an_option_and_is_saved() -> Variant:
	var saved := _use_test_settings()
	var settings := _settings()
	settings.set(&"show_fps", false)
	var options := (load(OPTIONS_SCENE) as PackedScene).instantiate()
	add_child(options)
	await get_tree().process_frame
	options.call(&"open")
	var button := options.get_node_or_null("Panel/Scroll/Menu/ShowFps") as CheckButton
	var err := ""
	if button == null:
		err = "Options needs a CheckButton named ShowFps"
	else:
		button.button_pressed = true
		var on: bool = settings.get(&"show_fps")
		settings.call(&"save_settings")
		settings.set(&"show_fps", false)
		settings.call(&"load_settings")
		if not on or not settings.get(&"show_fps"):
			err = "ticking Show FPS must set Settings.show_fps, and settings.cfg must keep it"
	options.free()
	_restore_settings(saved)
	return err


func test_s22_readout_shows_frames_and_frame_time() -> Variant:
	var saved := _use_test_settings()
	var settings := _settings()
	settings.set(&"show_fps", false)
	settings.call(&"apply")
	var garden := await _empty_garden()
	var perf := garden.get_node_or_null("Perf") as CanvasLayer
	var err := ""
	if perf == null or not (perf.get_node_or_null("Text") is Label):
		err = "Garden needs the perf scene, named Perf, with a Label named Text"
	else:
		var hidden := not perf.visible
		settings.set(&"show_fps", true)
		settings.call(&"apply")
		var shown := perf.visible
		await get_tree().create_timer(0.7).timeout
		var text := (perf.get_node("Text") as Label).text
		var numbers := RegEx.create_from_string("^(\\d+) FPS  (\\d+\\.\\d) ms\\n(\\w+), V-Sync (\\w+)$").search(text)
		if not hidden or not shown:
			err = "the readout must hide with Show FPS off and show with it on"
		elif numbers == null:
			err = "the readout reads '%s', expected the form '60 FPS  16.7 ms' over 'High, V-Sync On'" % text.c_escape()
		elif numbers.get_string(1).to_int() <= 0:
			err = "the readout shows %s frames a second" % numbers.get_string(1)
		elif perf.process_mode != Node.PROCESS_MODE_ALWAYS:
			err = "Perf's Process Mode must be Always, so it keeps counting while Options is open over a paused game"
	garden.free()
	_restore_settings(saved)
	return err
