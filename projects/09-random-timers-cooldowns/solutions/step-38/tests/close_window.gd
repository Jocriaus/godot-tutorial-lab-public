# SPDX-License-Identifier: MIT
# Run by test_s34_closing_the_window_saves in a Godot of its own, as quitting
# would end the tests: opens the farm on a new week, moves the farmer, and
# sends NOTIFICATION_WM_CLOSE_REQUEST, as the window's X does. The farm
# should save, with the icon up, and quit; the test reads the save and what
# this printed. Given --week-over, it first disables the pause menu, as the
# farm does once the week is over: then it should quit without saving. The
# saves and settings go where the tests' go.
extends SceneTree


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	root.get_node("Settings").set(&"path", "user://test_saves/settings.cfg")
	var achievements := root.get_node_or_null("Achievements")
	if achievements != null:
		achievements.set(&"path", "user://test_saves/achievements.cfg")
	var saves := root.get_node("Saves")
	saves.set(&"save_dir", "user://test_saves")
	saves.call(&"new_run", 1)
	saves.connect(&"saving", func() -> void:
		print("icon up at the save: ", (saves.get_node("SavingIcon") as CanvasLayer).visible))
	change_scene_to_file("res://scenes/farm.tscn")
	for i in 10:
		await process_frame
	(current_scene.get_node("World/Farmer") as Node2D).position = Vector2(150, 380)
	if OS.get_cmdline_user_args().has("--week-over"):
		current_scene.get_node("PauseMenu").process_mode = Node.PROCESS_MODE_DISABLED
	await physics_frame
	root.propagate_notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	# Closing a second time while it saves changes nothing.
	root.propagate_notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	await create_timer(1.0, true).timeout
	print("still running a second on")
	# The farm quits by itself once saved; this is in case it never does.
	await create_timer(10.0, true).timeout
	print("never quit")
	quit(1)
