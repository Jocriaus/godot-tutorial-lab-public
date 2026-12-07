# SPDX-License-Identifier: MIT
# Tests for Part 3 (steps 20 to 22): a handheld PC.
# They reach the game only through paths, node names and dynamic calls, so this
# file loads in the project as it stands after any step.
extends Node

const ROOM_SCENE := "res://scenes/room_1.tscn"
const OPTIONS_SCENE := "res://shell/options.tscn"
const TEST_SETTINGS := "user://test_settings.cfg"


func _settings() -> Node:
	return get_tree().root.get_node("Settings")


func _wait_physics(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


# Opens the first room with the moving things taken out, on a new run.
func _open_room() -> Node2D:
	var saves := get_tree().root.get_node("Saves")
	saves.set(&"state", (saves.get(&"defaults") as Dictionary).duplicate(true))
	var room := (load(ROOM_SCENE) as PackedScene).instantiate() as Node2D
	for moving: String in ["Lift", "Platforms", "Crate"]:
		if room.has_node(moving):
			room.get_node(moving).free()
	add_child(room)
	await _wait_physics(2)
	return room


# Gives the game window this size for a moment, as a 16:10 screen would.
func _set_window(size: Vector2i) -> void:
	get_tree().root.size = size
	await get_tree().process_frame
	await get_tree().process_frame


# Step 20: a 1280 x 800 layout ---------------------------------------------------

func test_s20_stretch_aspect_expand() -> Variant:
	var aspect: String = ProjectSettings.get_setting("display/window/stretch/aspect", "")
	if aspect != "expand":
		return "Display > Window > Stretch > Aspect is '%s', expected expand" % aspect
	return ""


func test_s20_camera_fits_the_room_to_the_screen() -> Variant:
	var room := (load(ROOM_SCENE) as PackedScene).instantiate()
	var camera := room.get_node("Runner/Camera") as Camera2D
	var err := ""
	if not camera.has_method(&"fit"):
		err = "Runner > Camera needs scripts/room_camera.gd"
	else:
		camera.call(&"fit", 180.0)
		var wide := camera.limit_top
		camera.call(&"fit", 200.0)
		var tall := camera.limit_top
		if wide != -4 or tall != -24:
			err = "the camera's top limit is %d for a 180 px view and %d for 200; expected -4 and -24" % [wide, tall]
	room.free()
	return err


# At 1280 x 800 the game sees 320 x 200, and the room's floor stays at the
# bottom of the screen.
func test_s20_at_1280_by_800_the_view_is_320_by_200() -> Variant:
	var before := get_tree().root.size
	await _set_window(Vector2i(1280, 800))
	var room := await _open_room()
	await get_tree().process_frame
	var view := room.get_viewport_rect().size
	var limit := (room.get_node("Runner/Camera") as Camera2D).limit_top
	room.free()
	await _set_window(before)
	if view != Vector2(320, 200):
		return "in a 1280 x 800 window the game sees %s, expected (320, 200)" % view
	if limit != -24:
		return "in a 1280 x 800 window the camera's top limit is %d, expected -24" % limit
	return ""


# Step 21: text for a small screen -------------------------------------------------

func test_s21_settings_say_when_they_are_applied() -> Variant:
	if not _settings().has_signal(&"applied"):
		return "Settings needs an applied signal, sent at the end of apply()"
	return ""


# With Large text the HUD's icons and text grow, and all of it stays on screen.
func test_s21_hud_grows_with_large_text() -> Variant:
	var settings := _settings()
	var was: bool = settings.get(&"large_text")
	var room := await _open_room()
	var hud := room.get_node("Hud")
	settings.set(&"large_text", true)
	settings.call(&"apply")
	await get_tree().process_frame
	var icon_scale := (hud.get_node("Strip/CoinIcon") as Control).scale
	var view := Rect2(Vector2.ZERO, room.get_viewport_rect().size)
	var err := ""
	if icon_scale != Vector2(2, 2):
		err = "with Large text the HUD's icons are scaled %s, expected (2, 2)" % icon_scale
	else:
		for part: String in ["CoinIcon", "Coins", "ClockIcon", "Time"]:
			var control := hud.get_node("Strip/" + part) as Control
			var rect := control.get_global_rect()
			rect.size *= control.scale
			if not view.encloses(rect):
				err = "with Large text the HUD's %s (%s) goes off the screen (%s)" % [part, rect, view]
				break
	settings.set(&"large_text", was)
	settings.call(&"apply")
	room.free()
	return err


func test_s21_time_keeps_to_the_right_edge() -> Variant:
	var hud := (load("res://scenes/hud.tscn") as PackedScene).instantiate()
	var time := hud.get_node("Strip/Time") as Control
	var err := ""
	if time.anchor_left != 1.0 or time.anchor_right != 1.0:
		err = "the HUD's Time label must be anchored to the right-hand edge (anchors 1 and 1)"
	hud.free()
	return err


# Step 22: frame-rate caps for battery ----------------------------------------------

# Points Settings at a test file; returns what _restore_settings needs.
func _use_test_settings() -> Dictionary:
	var settings := _settings()
	var saved := {"path": settings.get(&"path"), "frame_limit": settings.get(&"frame_limit")}
	settings.set(&"path", TEST_SETTINGS)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	return saved


func _restore_settings(saved: Dictionary) -> void:
	var settings := _settings()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	for property: String in saved:
		settings.set(property, saved[property])
	settings.call(&"apply")


func test_s22_frame_limit_is_applied_and_saved() -> Variant:
	var saved := _use_test_settings()
	var settings := _settings()
	settings.set(&"frame_limit", 40)
	settings.call(&"apply")
	var applied := Engine.max_fps
	settings.call(&"save_settings")
	settings.set(&"frame_limit", 0)
	settings.call(&"load_settings")
	var loaded: int = settings.get(&"frame_limit")
	_restore_settings(saved)
	if applied != 40:
		return "with a frame limit of 40, Engine.max_fps is %d" % applied
	if loaded != 40:
		return "the frame limit loaded from settings.cfg as %d, expected 40" % loaded
	return ""


func test_s22_options_step_through_the_limits() -> Variant:
	var saved := _use_test_settings()
	_settings().set(&"frame_limit", 0)
	var options := (load(OPTIONS_SCENE) as PackedScene).instantiate()
	add_child(options)
	await get_tree().process_frame
	options.call(&"open")
	var button := options.get_node_or_null("Panel/Scroll/Menu/FrameLimit") as Button
	var err := ""
	if button == null:
		err = "Options needs a Button named FrameLimit"
	else:
		var texts: Array[String] = [button.text]
		for i in 4:
			button.pressed.emit()
			texts.append(button.text)
		var want: Array[String] = ["Frame limit: Off", "Frame limit: 60", "Frame limit: 40", "Frame limit: 30", "Frame limit: Off"]
		if texts != want:
			err = "the Frame limit button read %s" % [texts]
	options.free()
	_restore_settings(saved)
	return err


# Movement is worked out per physics tick, not per frame drawn, so a frame
# limit leaves the game's speed alone.
func test_s22_a_frame_limit_leaves_the_speed_alone() -> Variant:
	var saved := _use_test_settings()
	var settings := _settings()
	settings.set(&"frame_limit", 30)
	settings.call(&"apply")
	var room := await _open_room()
	var runner := room.get_node("Runner") as Node2D
	runner.position = Vector2(330, 144)
	await _wait_physics(4)
	Input.action_press(&"move_right")
	await _wait_physics(20)
	var from := runner.position.x
	var elapsed := 0.0
	while elapsed < 1.0:
		await get_tree().physics_frame
		elapsed += get_physics_process_delta_time()
	var covered := runner.position.x - from
	Input.action_release(&"move_right")
	room.free()
	_restore_settings(saved)
	if absf(covered - 60.0) > 3.0:
		return "with a 30 fps limit the runner walked %.1f px in a second, expected 60" % covered
	return ""
