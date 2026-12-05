# SPDX-License-Identifier: MIT
# Tests for Part 3 (steps 19 to 21): a TV-ready display.
# They run without a window, so they check the settings, what the engine was
# told, and the Options screen; how it looks on a TV is the README's
# checkpoints.
extends Node

const OPTIONS_SCENE := "res://shell/options.tscn"
const TEST_SETTINGS := "user://test_settings.cfg"


# The Settings autoload with its file pointed at a test file. Returns what
# to put back.
func _use_test_settings() -> Dictionary:
	var settings := get_tree().root.get_node("Settings")
	var saved := {"path": settings.get(&"path")}
	for key: StringName in [&"vsync", &"max_fps", &"show_fps", &"render_scale", &"scaling_nearest", &"screen_margin"]:
		if key in settings:
			saved[key] = settings.get(key)
	settings.set(&"path", TEST_SETTINGS)
	return saved


func _restore_settings(saved: Dictionary) -> void:
	var settings := get_tree().root.get_node("Settings")
	for key: Variant in saved:
		settings.set(key, saved[key])
	settings.call(&"apply")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))


# The Options screen, open. Free it after the confirm sound has ended.
func _open_options() -> Control:
	var options := (load(OPTIONS_SCENE) as PackedScene).instantiate() as Control
	add_child(options)
	await get_tree().process_frame
	options.call(&"open")
	return options


func _close(options: Control) -> void:
	await get_tree().create_timer(0.6).timeout
	options.free()


# Step 19: fullscreen, V-Sync and frame limit -----------------------------

func test_s19_display_settings_round_trip() -> Variant:
	var settings := get_tree().root.get_node("Settings")
	var saved := _use_test_settings()
	settings.set(&"vsync", DisplayServer.VSYNC_ADAPTIVE)
	settings.set(&"max_fps", 30)
	settings.set(&"show_fps", true)
	settings.call(&"save_settings")
	settings.set(&"vsync", DisplayServer.VSYNC_ENABLED)
	settings.set(&"max_fps", 0)
	settings.set(&"show_fps", false)
	settings.call(&"load_settings")
	var got: Array = [settings.get(&"vsync"), settings.get(&"max_fps"), settings.get(&"show_fps")]
	_restore_settings(saved)
	if got != [DisplayServer.VSYNC_ADAPTIVE, 30, true]:
		return "after saving Adaptive, 30 and FPS on, loading gave %s" % [got]
	return ""


func test_s19_frame_limit_is_applied() -> Variant:
	var settings := get_tree().root.get_node("Settings")
	var saved := _use_test_settings()
	settings.set(&"max_fps", 120)
	settings.call(&"apply")
	var limited := Engine.max_fps
	settings.set(&"max_fps", 0)
	settings.call(&"apply")
	var free := Engine.max_fps
	_restore_settings(saved)
	if limited != 120 or free != 0:
		return "Engine.max_fps was %d with the limit at 120 and %d with none; expected 120 and 0" % [limited, free]
	return ""


func test_s19_options_step_vsync_and_frame_limit() -> Variant:
	var settings := get_tree().root.get_node("Settings")
	var saved := _use_test_settings()
	settings.set(&"vsync", DisplayServer.VSYNC_ENABLED)
	settings.set(&"max_fps", 0)
	var options := await _open_options()
	var vsync := options.get_node_or_null("Panel/Scroll/Menu/VSync") as Button
	var limit := options.get_node_or_null("Panel/Scroll/Menu/FrameLimit") as Button
	var err := ""
	if vsync == null or limit == null:
		err = "Options needs the buttons VSync and FrameLimit in its Menu"
	else:
		var vsync_texts: Array[String] = [vsync.text]
		var limit_texts: Array[String] = [limit.text]
		for i in 3:
			vsync.pressed.emit()
			vsync_texts.append(vsync.text)
		for i in 4:
			limit.pressed.emit()
			limit_texts.append(limit.text)
		if vsync_texts != ["V-Sync: On", "V-Sync: Adaptive", "V-Sync: Off", "V-Sync: On"]:
			err = "V-Sync's button went through %s; expected On, Adaptive, Off, On" % [vsync_texts]
		elif limit_texts != ["Frame limit: None", "Frame limit: 30", "Frame limit: 60", "Frame limit: 120", "Frame limit: None"]:
			err = "Frame limit's button went through %s; expected None, 30, 60, 120, None" % [limit_texts]
	await _close(options)
	_restore_settings(saved)
	return err


func test_s19_fps_counter_follows_the_option() -> Variant:
	var counter := get_tree().root.get_node_or_null("FpsCounter") as CanvasLayer
	if counter == null:
		return "there is no FpsCounter autoload (res://scenes/fps_counter.tscn)"
	var settings := get_tree().root.get_node("Settings")
	var saved := _use_test_settings()
	var options := await _open_options()
	var toggle := options.get_node("Panel/Scroll/Menu/ShowFps") as CheckButton
	toggle.button_pressed = true
	var shown := counter.visible
	await get_tree().create_timer(0.7).timeout
	var text := (counter.get_node("Label") as Label).text
	toggle.button_pressed = false
	var hidden := not counter.visible
	await _close(options)
	_restore_settings(saved)
	if not shown or not hidden:
		return "the FPS counter must show while Show FPS is on and hide when it is off (shown %s, hidden %s)" % [shown, hidden]
	if not text.ends_with(" FPS") or not text.get_slice(" ", 0).is_valid_int():
		return "the counter reads '%s', expected a number and FPS" % text
	return ""


# Step 20: 3D resolution scale --------------------------------------------

func test_s20_render_scale_round_trip_and_apply() -> Variant:
	var settings := get_tree().root.get_node("Settings")
	var saved := _use_test_settings()
	settings.set(&"render_scale", 0.5)
	settings.set(&"scaling_nearest", true)
	settings.call(&"save_settings")
	settings.set(&"render_scale", 1.0)
	settings.set(&"scaling_nearest", false)
	settings.call(&"load_settings")
	settings.call(&"apply")
	var loaded: Array = [settings.get(&"render_scale"), settings.get(&"scaling_nearest")]
	var view := get_tree().root
	var scale := view.scaling_3d_scale
	var mode := view.scaling_3d_mode
	_restore_settings(saved)
	var back := view.scaling_3d_scale
	if loaded != [0.5, true]:
		return "after saving 50%% and Nearest, loading gave %s" % [loaded]
	if not is_equal_approx(scale, 0.5) or mode != Viewport.SCALING_3D_MODE_NEAREST:
		return "the window's 3D scale is %.2f in mode %d; expected 0.5 and Nearest" % [scale, mode]
	if not is_equal_approx(back, saved[&"render_scale"]):
		return "putting the setting back left the 3D scale at %.2f" % back
	return ""


func test_s20_scale_is_kept_between_50_and_100() -> Variant:
	var settings := get_tree().root.get_node("Settings")
	var saved := _use_test_settings()
	var config := ConfigFile.new()
	config.set_value("display", "render_scale", 0.1)
	config.save(TEST_SETTINGS)
	settings.call(&"load_settings")
	var low: float = settings.get(&"render_scale")
	_restore_settings(saved)
	return "" if is_equal_approx(low, 0.5) else "a saved scale of 10%% loaded as %.2f, expected 0.5" % low


func test_s20_options_slider_and_scaling_button() -> Variant:
	var settings := get_tree().root.get_node("Settings")
	var saved := _use_test_settings()
	settings.set(&"render_scale", 1.0)
	settings.set(&"scaling_nearest", false)
	var options := await _open_options()
	var slider := options.get_node_or_null("Panel/Scroll/Menu/RenderScale") as HSlider
	var label := options.get_node_or_null("Panel/Scroll/Menu/RenderScaleLabel") as Label
	var button := options.get_node_or_null("Panel/Scroll/Menu/Scaling") as Button
	var err := ""
	if slider == null or label == null or button == null:
		err = "Options needs RenderScaleLabel, RenderScale and Scaling in its Menu"
	elif slider.min_value != 0.5 or slider.max_value != 1.0 or not is_equal_approx(slider.step, 0.05):
		err = "RenderScale must run from 0.5 to 1.0 in steps of 0.05"
	else:
		slider.value = 0.75
		var texts: Array[String] = [label.text, button.text]
		button.pressed.emit()
		texts.append(button.text)
		var scale := get_tree().root.scaling_3d_scale
		if texts != ["3D scale: 75%", "Scaling: Bilinear", "Scaling: Nearest"] or not is_equal_approx(scale, 0.75):
			err = "at 75%% the screen reads %s and the 3D scale is %.2f; expected 3D scale: 75%%, Bilinear then Nearest, and 0.75" % [texts, scale]
	await _close(options)
	_restore_settings(saved)
	return err


# Step 21: TV safe area ---------------------------------------------------

const SCREEN := Vector2(320, 180)


# The safe area for a margin, as SafeArea.safe_rect gives it.
func _safe(margin: float) -> Rect2:
	var edge := (SCREEN * margin).round()
	return Rect2(edge, SCREEN - edge * 2.0)


func test_s21_margin_round_trip() -> Variant:
	var settings := get_tree().root.get_node("Settings")
	var saved := _use_test_settings()
	settings.set(&"screen_margin", 0.07)
	settings.call(&"save_settings")
	settings.set(&"screen_margin", 0.0)
	settings.call(&"load_settings")
	var loaded: float = settings.get(&"screen_margin")
	var config := ConfigFile.new()
	config.set_value("display", "screen_margin", 0.5)
	config.save(TEST_SETTINGS)
	settings.call(&"load_settings")
	var capped: float = settings.get(&"screen_margin")
	_restore_settings(saved)
	if not is_equal_approx(loaded, 0.07) or not is_equal_approx(capped, 0.1):
		return "a saved margin of 7%% loaded as %.2f and one of 50%% as %.2f; expected 0.07 and 0.1" % [loaded, capped]
	return ""


func test_s21_hud_stays_inside_the_margin() -> Variant:
	var settings := get_tree().root.get_node("Settings")
	var saved := _use_test_settings()
	var hud := (load("res://scenes/hud.tscn") as PackedScene).instantiate()
	add_child(hud)
	await get_tree().process_frame
	await get_tree().process_frame
	var safe := hud.get_node_or_null("Safe") as Control
	var err := ""
	if safe == null or not safe.has_method(&"fit"):
		err = "the HUD needs a Control named Safe with scripts/safe_area.gd, round everything it shows"
	else:
		var full := safe.get_global_rect()
		settings.set(&"screen_margin", 0.1)
		settings.call(&"apply")
		await get_tree().process_frame
		var inside := _safe(0.1)
		var fitted := safe.get_global_rect()
		var strays := PackedStringArray()
		for child in safe.get_children():
			var control := child as Control
			if control != null and not inside.grow(0.5).encloses(control.get_global_rect()):
				strays.append("%s %s" % [control.name, control.get_global_rect()])
		if full != Rect2(Vector2.ZERO, SCREEN):
			err = "with no margin, Safe covers %s, expected the whole screen" % full
		elif fitted != inside:
			err = "at a 10%% margin Safe covers %s, expected %s" % [fitted, inside]
		elif not strays.is_empty():
			err = "at a 10%% margin these are outside the safe area: %s" % ", ".join(strays)
	hud.free()
	_restore_settings(saved)
	return err


func test_s21_tall_menus_shrink_to_fit() -> Variant:
	var settings := get_tree().root.get_node("Settings")
	var saved := _use_test_settings()
	var options := await _open_options()
	await get_tree().process_frame
	var panel := options.get_node("Panel") as Control
	var controls_panel := options.get_node("Controls/Panel") as Control
	var before := panel.get_global_rect()
	settings.set(&"screen_margin", 0.1)
	settings.call(&"apply")
	await get_tree().process_frame
	var inside := _safe(0.1)
	var after := panel.get_global_rect()
	var controls_after := controls_panel.get_global_rect()
	settings.set(&"screen_margin", 0.0)
	settings.call(&"apply")
	await get_tree().process_frame
	var back := panel.get_global_rect()
	await _close(options)
	_restore_settings(saved)
	if not inside.grow(0.5).encloses(after) or not inside.grow(0.5).encloses(controls_after):
		return "at a 10%% margin the Options panel is %s and the Controls panel %s; both must be inside %s" % [after, controls_after, inside]
	if back != before:
		return "back at no margin the Options panel is %s, expected %s again" % [back, before]
	return ""


func test_s21_slider_shows_the_corner_brackets() -> Variant:
	var settings := get_tree().root.get_node("Settings")
	var saved := _use_test_settings()
	var options := await _open_options()
	var slider := options.get_node_or_null("Panel/Scroll/Menu/ScreenMargin") as HSlider
	var label := options.get_node_or_null("Panel/Scroll/Menu/ScreenMarginLabel") as Label
	var guide := options.get_node_or_null("MarginGuide") as Control
	var err := ""
	if slider == null or label == null or guide == null:
		err = "Options needs ScreenMarginLabel and ScreenMargin in its Menu, and MarginGuide"
	elif slider.max_value != 0.1 or not is_equal_approx(slider.step, 0.01):
		err = "ScreenMargin must run from 0 to 0.1 in steps of 0.01"
	else:
		var hidden := not guide.visible
		slider.grab_focus()
		var shown := guide.visible
		slider.value = 0.05
		var text := label.text
		var margin: float = settings.get(&"screen_margin")
		(options.get_node("Panel/Scroll/Menu/Back") as Button).grab_focus()
		var gone := not guide.visible
		if not hidden or not shown or not gone:
			err = "the corner brackets must show only while the margin's slider has the focus (%s, %s, %s)" % [hidden, shown, gone]
		elif text != "Screen margin: 5%" or not is_equal_approx(margin, 0.05):
			err = "at 0.05 the label reads '%s' and the setting is %.2f" % [text, margin]
	await _close(options)
	_restore_settings(saved)
	return err
