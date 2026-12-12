# SPDX-License-Identifier: MIT
# Tests for Part 5 (steps 33 to 36): console-style saving and achievements.
# They reach the game only through paths, node names and dynamic calls, so this
# file loads in the project as it stands after any step.
extends Node

const FARM_SCENE := "res://scenes/farm.tscn"
const ICON_SCENE := "res://shell/saving_icon.tscn"
const TEST_SAVES := "user://test_saves"
const TITLE_SCENE := "res://shell/title.tscn"
const ACHIEVEMENTS_FILE := "user://test_saves/achievements.cfg"
const FANFARE := "res://assets/audio/sfx_achievement.wav"
const SCREEN := "res://shell/achievements_screen.tscn"


# Step 33: autosave, and "do not turn off" -------------------------------------

# The icon's scene: a CanvasLayer that works while paused, over the pause
# menu, with the spinning icon and the words; Saves keeps one, hidden.
func test_s33_saving_icon_scene() -> Variant:
	if not ResourceLoader.exists(ICON_SCENE):
		return "make the saving icon's scene, %s" % ICON_SCENE
	var icon := (load(ICON_SCENE) as PackedScene).instantiate()
	var err := ""
	var spin := icon.find_child("Spin") as AnimatedSprite2D
	var message := icon.find_child("Message") as Label
	if icon is not CanvasLayer:
		err = "the saving icon's root should be a CanvasLayer"
	elif icon.process_mode != Node.PROCESS_MODE_ALWAYS:
		err = "the saving icon should have Process Mode Always, to spin in the pause menu"
	elif (icon as CanvasLayer).layer <= 10:
		err = "the saving icon's layer should be above the pause menu's 10, not %d" % (icon as CanvasLayer).layer
	elif spin == null or spin.autoplay != "spin":
		err = "the icon needs an AnimatedSprite2D named Spin that autoplays spin"
	elif message == null or not message.text.contains("Do not turn off"):
		err = "the icon needs a Label named Message saying Saving... Do not turn off"
	icon.free()
	if err != "":
		return err
	var kept := _saves().get_node_or_null("SavingIcon") as CanvasLayer
	if kept == null:
		return "Saves should add the icon as a child named SavingIcon in _ready()"
	return "" if not kept.visible else "the saving icon should be hidden until a save"


# autosave() shows the icon at once and writes two frames later, so the icon
# is drawn first; it stays up two seconds at least, then hides and emits
# autosaved with OK.
func test_s33_icon_before_the_write() -> Variant:
	_new_week()
	var saves := _saves()
	var icon := saves.get_node("SavingIcon") as CanvasLayer
	var at_write := [false, -1]
	var start := Engine.get_process_frames()
	var on_saving := func() -> void:
		at_write[0] = icon.visible
		at_write[1] = Engine.get_process_frames() - start
	saves.connect(&"saving", on_saving)
	var shortest := get_tree().create_timer(1.9, true, false, true)
	saves.call(&"autosave")
	var shown := icon.visible
	var written := FileAccess.file_exists(TEST_SAVES + "/slot_1.json")
	var error: Variant = await _autosaved()
	saves.disconnect(&"saving", on_saving)
	if not shown or written:
		return "autosave() should show the icon at once and not write yet"
	if not at_write[0] or at_write[1] < 2:
		return "the save should start two frames after the icon shows, with it up, not after %d" % at_write[1]
	if error != OK or not FileAccess.file_exists(TEST_SAVES + "/slot_1.json"):
		return "autosave() should write slot 1 and emit autosaved with OK, not %s" % [error]
	if shortest.time_left > 0.0:
		return "the icon should stay up for 2 s at least, not %.2f s" % (1.9 - shortest.time_left)
	return "" if not icon.visible else "the icon should hide once the save is done"


# The two seconds are real seconds: fast_forward's time scale doesn't
# shorten them.
func test_s33_icon_ignores_fast_forward() -> Variant:
	_new_week()
	var shortest := get_tree().create_timer(1.9, true, false, true)
	Engine.time_scale = 8.0
	_saves().call(&"autosave")
	var error: Variant = await _autosaved()
	Engine.time_scale = 1.0
	if error != OK:
		return "autosave() should work at 8 times the speed"
	return "" if shortest.time_left <= 0.0 else "at time scale 8 the icon should still stay 2 s, not %.2f s" % (1.9 - shortest.time_left)


# A night's sleep ends in an autosave: the new day, in the farmhouse by the bed.
func test_s33_morning_autosave() -> Variant:
	_new_week()
	var farm := await _open_farm()
	_game().call(&"set_minute", 18.5 * 60)
	farm.call(&"_on_used", &"Bed")
	var error: Variant = await _autosaved(600)
	_close(farm)
	var state: Dictionary = _read_json(TEST_SAVES + "/slot_1.json").get("state", {})
	if error != OK:
		return "the morning should autosave; autosaved came with %s" % [error]
	if state.get("day") != 2.0 or state.get("map") != "farmhouse_inside":
		return "the morning's save should be day 2 in the farmhouse, not day %s in %s" % [state.get("day"), state.get("map")]
	return "" if state.get("spot") == [232.0, 112.0] else "the morning's save should put the farmer by the bed, not at %s" % [state.get("spot")]


# Pause > Save shows the icon, spinning, while the game stays paused; the
# heading says Saved once the icon is gone.
func test_s33_pause_save_shows_icon() -> Variant:
	_new_week()
	var farm := await _open_farm()
	await _press(&"pause")
	var icon := _saves().get_node("SavingIcon") as CanvasLayer
	var spin := icon.find_child("Spin") as AnimatedSprite2D
	var heading := farm.get_node("PauseMenu/Dim/Panel/Menu/Heading") as Label
	(farm.get_node("PauseMenu/Dim/Panel/Menu/Save") as Button).pressed.emit()
	var shown := icon.visible
	var first_frame := spin.frame
	for i in 30:
		await get_tree().process_frame
	var spun := spin.frame != first_frame
	var heading_while := heading.text
	var error: Variant = await _autosaved()
	var heading_after := heading.text
	var paused := get_tree().paused
	get_tree().paused = false
	_close(farm)
	if not shown:
		return "Pause > Save should show the saving icon"
	if not spun:
		return "the icon should spin while the game is paused"
	if heading_while != "Paused" or heading_after != "Saved" or error != OK:
		return "the heading should say Paused while saving and Saved after, not %s and %s" % [heading_while, heading_after]
	return "" if paused else "the game should stay paused through the save"


# Step 34: save on quit ---------------------------------------------------------

# Closing the window while a week is played saves, with the icon up, and
# then quits. Quitting would end these tests, so a second Godot does it:
# tests/close_window.gd.
func test_s34_closing_the_window_saves() -> Variant:
	var run := _close_window()
	var printed: String = run["printed"]
	var state: Dictionary = _read_json(TEST_SAVES + "/slot_1.json").get("state", {})
	if printed.contains("never quit") or run["code"] != 0:
		return "closing the window should save and then quit; Godot ended with %d" % run["code"]
	if not printed.contains("still running a second on"):
		return "closing the window should wait for the save's two seconds, not quit at once"
	if printed.count("icon up at the save: true") != 1:
		return "closing the window should save once, with the icon up"
	return "" if state.get("spot") == [150.0, 380.0] else "the save should keep where the farmer stood, (150, 380), not %s" % [state.get("spot")]


# Return to Title saves first, the menu hidden and the game paused, then
# goes to the title.
func test_s34_return_to_title_saves() -> Variant:
	_new_week()
	var farm := await _open_farm()
	(farm.get_node("World/Farmer") as Node2D).position = Vector2(150, 380)
	await get_tree().physics_frame
	await _press(&"pause")
	var pause := farm.get_node("PauseMenu") as CanvasLayer
	var icon := _saves().get_node("SavingIcon") as CanvasLayer
	(farm.get_node("PauseMenu/Dim/Panel/Menu/ReturnToTitle") as Button).pressed.emit()
	var hidden_and_paused := not pause.visible and get_tree().paused
	var shown := icon.visible
	var error: Variant = await _autosaved()
	for i in 3:
		await get_tree().process_frame
	var scene := get_tree().current_scene
	var to_title := scene != null and scene.scene_file_path == TITLE_SCENE
	var paused := get_tree().paused
	_close(scene)
	_close(farm)
	var state: Dictionary = _read_json(TEST_SAVES + "/slot_1.json").get("state", {})
	if not hidden_and_paused or not shown:
		return "Return to Title should hide the menu and show the icon, the game paused"
	if error != OK or state.get("spot") != [150.0, 380.0]:
		return "Return to Title should save where the farmer stands, (150, 380), not %s" % [state.get("spot")]
	return "" if to_title and not paused else "after the save the title should show, not paused"


# Once the week is over the farm disables the pause menu: closing the
# window then has nothing to save, and quits at once.
func test_s34_closing_after_the_week_quits() -> Variant:
	var run := _close_window(true)
	var printed: String = run["printed"]
	if printed.contains("never quit") or run["code"] != 0:
		return "closing the window after the week should quit; Godot ended with %d" % run["code"]
	if printed.contains("icon up at the save") or FileAccess.file_exists(TEST_SAVES + "/slot_1.json"):
		return "a week that is over should not be saved on closing"
	return "" if not printed.contains("still running a second on") else "closing after the week should quit at once"


# Step 35: local achievements --------------------------------------------------

# Ten achievements as Resources, each with a title, words, a badge, a count
# and a goal; two are hidden.
func test_s35_ten_achievements() -> Variant:
	var list: Array = _achievements().get(&"LIST")
	if list.size() != 10:
		return "Achievements.LIST should hold ten achievements, not %d" % list.size()
	var ids: Array[StringName] = []
	var hidden := 0
	for achievement: Resource in list:
		var id: StringName = achievement.get(&"id")
		if id == &"" or ids.has(id) or not achievement.resource_path.ends_with("/%s.tres" % id):
			return "each achievement needs its own id, the name of its file: %s" % achievement.resource_path
		ids.append(id)
		if str(achievement.get(&"title")) == "" or str(achievement.get(&"description")) == "":
			return "%s needs a title and a description" % id
		if achievement.get(&"icon") is not Texture2D or achievement.get(&"stat") == &"" or int(achievement.get(&"goal")) < 1:
			return "%s needs an icon, a stat and a goal of 1 or more" % id
		if achievement.get(&"hidden"):
			hidden += 1
	return "" if hidden == 2 else "two achievements should be hidden, not %d" % hidden


# A count unlocks every achievement that follows it once it reaches the
# goal, each once; progress stops at the goal.
func test_s35_counts_unlock_once() -> Variant:
	var achievements := _achievements()
	var got: Array[StringName] = []
	var on_unlocked := func(achievement: Resource) -> void: got.append(achievement.get(&"id"))
	achievements.connect(&"unlocked", on_unlocked)
	achievements.call(&"add", &"crops_harvested", 1)
	var after_one := got.duplicate()
	achievements.call(&"add", &"crops_harvested", 18)
	var after_19 := got.duplicate()
	achievements.call(&"add", &"crops_harvested", 5)
	achievements.call(&"add", &"crops_harvested", 1)
	achievements.disconnect(&"unlocked", on_unlocked)
	_quiet_toast()
	var green := _achievement(&"green_thumb")
	if after_one != [&"first_harvest"]:
		return "the first crop should unlock First Harvest only, not %s" % [after_one]
	if after_19 != [&"first_harvest"]:
		return "19 crops should not unlock Green Thumb yet: %s" % [after_19]
	if got != [&"first_harvest", &"green_thumb"]:
		return "20 crops should unlock Green Thumb, each once: %s" % [got]
	return "" if achievements.call(&"progress", green) == 20 else "progress should stop at the goal, 20"


# They are kept in their own file, so a new week in any slot leaves them,
# and they load back from it.
func test_s35_kept_apart_from_slots() -> Variant:
	var achievements := _achievements()
	achievements.call(&"add", &"eggs_gathered", 7)
	achievements.call(&"add", &"fairs_won", 1)
	_saves().call(&"new_run", 2)
	_saves().call(&"save_run")
	achievements.call(&"load_file")
	_quiet_toast()
	var config := ConfigFile.new()
	var read := config.load(ACHIEVEMENTS_FILE)
	if read != OK:
		return "the achievements should be saved in their own file, %s" % ACHIEVEMENTS_FILE
	if not achievements.call(&"is_unlocked", _achievement(&"blue_ribbon")):
		return "Blue Ribbon should still be unlocked after a new week and loading the file"
	return "" if achievements.call(&"progress", _achievement(&"egg_collector")) == 7 else "the egg count should load back as 7"


# A count on the bus unlocks, with a toast showing the badge and playing the
# fanfare. A message that comes while it shows waits its turn.
func test_s35_bus_and_toast() -> Variant:
	var events := get_tree().root.get_node("Events")
	events.emit_signal(&"stat_added", &"fairs_won", 1)
	var toast := get_tree().root.get_node("Toast") as CanvasLayer
	var message := toast.find_child("Message") as Label
	var icon := toast.find_child("Icon") as TextureRect
	var chime := toast.get_node("Chime") as AudioStreamPlayer
	var text := message.text
	var shown_icon: bool = icon.visible and icon.texture == _achievement(&"blue_ribbon").get(&"icon")
	var fanfare: bool = chime.stream != null and chime.stream.resource_path == FANFARE
	toast.call(&"show_message", "Controller connected")
	var waits: bool = message.text == text and icon.visible
	_quiet_toast()
	toast.call(&"show_message", "Controller connected")
	var plain: bool = not icon.visible and chime.stream.resource_path != FANFARE
	_quiet_toast()
	if not _achievements().call(&"is_unlocked", _achievement(&"blue_ribbon")):
		return "fairs_won on the bus should unlock Blue Ribbon"
	if text != "Achievement: Blue Ribbon":
		return "the unlock should toast Achievement: Blue Ribbon, not %s" % text
	if not shown_icon or not fanfare:
		return "the unlock's toast should show the badge and play sfx_achievement"
	if not waits:
		return "a message that comes while the unlock shows should wait its turn, not replace it"
	return "" if plain else "a toast without an icon should hide the icon and play its usual chime"


# The game adds to the counts: an iron chest opened, a gift taken, out of
# the farmhouse before 06:30, a night that falls at midnight.
func test_s35_game_counts() -> Variant:
	_new_week()
	var game := _game()
	game.call(&"open_chest", 1, true)
	game.call(&"take_gift")
	var achievements := _achievements()
	var lucky: bool = achievements.call(&"is_unlocked", _achievement(&"lucky_find"))
	var chests: int = achievements.call(&"progress", _achievement(&"treasure_hunter"))
	var gifts: int = achievements.call(&"progress", _achievement(&"good_neighbour"))
	var farm := await _open_farm()
	game.call(&"set_minute", 6 * 60 + 10.0)
	farm.call(&"_arrive", "outside", &"farmhouse")
	var early: bool = achievements.call(&"is_unlocked", _achievement(&"early_bird"))
	game.call(&"set_minute", 6 * 60 + 40.0)
	farm.call(&"_arrive", "outside", &"farmhouse")
	var late: int = achievements.call(&"progress", _achievement(&"early_bird"))
	game.call(&"set_minute", 1439.9)
	for i in 30:
		await get_tree().physics_frame
	var owl: bool = achievements.call(&"is_unlocked", _achievement(&"night_owl"))
	await _autosaved(600)
	_close(farm)
	_quiet_toast()
	if not lucky or chests != 1:
		return "an iron chest should count for Treasure Hunter and unlock Lucky Find"
	if gifts != 1:
		return "the neighbour's gift should count for Good Neighbour"
	if not early or late != 1:
		return "coming outside at 06:10 should unlock Early Bird, and at 06:40 not count"
	return "" if owl else "falling asleep at midnight should unlock Night Owl"


# Step 36: the achievements screen ---------------------------------------------

# The title has an Achievements button just before Quit; it opens the list
# with the first row focused, and Back closes it and focuses the button.
func test_s36_title_opens_the_list() -> Variant:
	var title := (load(TITLE_SCENE) as PackedScene).instantiate() as Control
	add_child(title)
	await get_tree().process_frame
	var button := title.get_node_or_null("Menu/Achievements") as Button
	var screen := title.get_node_or_null("AchievementsScreen") as Control
	var err := ""
	if button == null or screen == null:
		err = "the title needs a Menu/Achievements button and an AchievementsScreen"
	elif button.get_index() != title.get_node("Menu/Quit").get_index() - 1:
		err = "Achievements should come just before Quit"
	else:
		button.grab_focus()
		button.pressed.emit()
		await get_tree().process_frame
		var focused := get_viewport().gui_get_focus_owner()
		var opened := screen.visible and focused != null and focused.name == "first_harvest"
		(screen.get_node("Panel/Column/Back") as Button).pressed.emit()
		await get_tree().process_frame
		var backed := not screen.visible and get_viewport().gui_get_focus_owner() == button
		button.pressed.emit()
		await get_tree().process_frame
		await _press(&"ui_cancel")
		if not opened:
			err = "Achievements should open the list with First Harvest focused"
		elif not backed:
			err = "Back should close the list and focus Achievements again"
		elif screen.visible or get_viewport().gui_get_focus_owner() != button:
			err = "ui_cancel should close the list and focus Achievements again"
	_close(title)
	return err


# A row per achievement in LIST's order: unlocked in colour with its words,
# locked grey with a bar and a count, hidden as "???" until it unlocks.
func test_s36_rows_show_each_state() -> Variant:
	var achievements := _achievements()
	achievements.call(&"add", &"crops_harvested", 1)
	achievements.call(&"add", &"eggs_gathered", 5)
	_quiet_toast()
	var screen := await _open_screen()
	var list := screen.get_node("Panel/Column/Scroll/List")
	var names: Array[StringName] = []
	for row in list.get_children():
		names.append(row.name)
	var heading := (screen.get_node("Panel/Column/Heading") as Label).text
	var first := _row_state(list.get_node("first_harvest"))
	var eggs := _row_state(list.get_node("egg_collector"))
	var owl := _row_state(list.get_node("night_owl"))
	var owl_badge := (list.get_node("night_owl").find_child("Badge", true, false) as TextureRect).texture
	achievements.call(&"add", &"midnights", 1)
	_quiet_toast()
	screen.call(&"open")
	var owl_after := _row_state(list.get_node("night_owl"))
	_close(screen)
	var ids: Array[StringName] = []
	for achievement: Resource in achievements.get(&"LIST"):
		ids.append(achievement.get(&"id"))
	if names != ids:
		return "the list should have a row named after each achievement, in LIST's order: %s" % [names]
	if heading != "Achievements  1 of 10":
		return "the heading should say Achievements  1 of 10, not %s" % heading
	if first != ["First Harvest", "Pick your first crop.", "", true]:
		return "an unlocked row should show its title and words in colour, no bar: %s" % [first]
	if eggs != ["Egg Collector", "", "5/20", false]:
		return "a locked row should be grey with its bar at 5/20: %s" % [eggs]
	if owl != ["???", "???", "", false] or owl_badge == _achievement(&"night_owl").get(&"icon"):
		return "a hidden locked row should show ??? and the locked badge: %s" % [owl]
	return "" if owl_after == ["Night Owl", "Still be up at midnight.", "", true] else "once unlocked, a hidden row should show itself: %s" % [owl_after]


# The controller alone goes down every row to Back and round to the top,
# and the list scrolls to keep the focus in view.
func test_s36_pad_moves_and_scrolls() -> Variant:
	var screen := await _open_screen()
	var scroll := screen.get_node("Panel/Column/Scroll") as ScrollContainer
	var path: Array[String] = []
	for i in 11:
		await _press(&"ui_down")
		path.append(String(get_viewport().gui_get_focus_owner().name))
	await _press(&"ui_up")
	await _press(&"ui_up")
	await get_tree().process_frame
	var last_row := get_viewport().gui_get_focus_owner()
	var last_name := String(last_row.name)
	var scrolled := scroll.scroll_vertical
	await _press(&"ui_right")
	var stayed := get_viewport().gui_get_focus_owner() == last_row
	_close(screen)
	if path.slice(-2) != ["Back", "first_harvest"] or path[0] != "green_thumb":
		return "down should go row by row to Back and round to the top: %s" % [path]
	if last_name != "blue_ribbon" or scrolled <= 0:
		return "up from the top should reach the last row, not %s, with the list scrolled down" % last_name
	return "" if stayed else "right should leave the focus where it is"


# Helpers ----------------------------------------------------------------------

# Waits for Saves' autosaved and gives its error, or null if it hasn't come in
# a number of frames.
func _autosaved(frames := 400) -> Variant:
	var got: Array = []
	var on_autosaved := func(error: Error) -> void: got.append(error)
	_saves().connect(&"autosaved", on_autosaved)
	for i in frames:
		if not got.is_empty():
			break
		await get_tree().process_frame
	_saves().disconnect(&"autosaved", on_autosaved)
	return null if got.is_empty() else got[0]


# Runs tests/close_window.gd in a second Godot, with the week over first if
# asked, and gives its exit code and everything it printed.
func _close_window(week_over := false) -> Dictionary:
	var arguments := PackedStringArray([
		"--headless", "--fixed-fps", "60",
		"--path", ProjectSettings.globalize_path("res://"),
		"--script", "res://tests/close_window.gd",
	])
	if week_over:
		arguments.append_array(["--", "--week-over"])
	var output: Array = []
	var code := OS.execute(OS.get_executable_path(), arguments, output, true)
	return {"code": code, "printed": "
".join(output)}


# Hides the toast and stops its sound: a fanfare still playing when the tests
# quit is reported as leaked.
func _quiet_toast() -> void:
	var toast := get_tree().root.get_node("Toast") as CanvasLayer
	(toast.get_node("Chime") as AudioStreamPlayer).stop()
	toast.call(&"clear")


# The achievements screen on its own, opened.
func _open_screen() -> Control:
	var screen := (load(SCREEN) as PackedScene).instantiate() as Control
	add_child(screen)
	await get_tree().process_frame
	screen.call(&"open")
	await get_tree().process_frame
	return screen


# A row as [title, words or "", count or "", in colour]: what shows.
func _row_state(row: Node) -> Array:
	var words := row.find_child("Words", true, false) as Label
	var progress := row.find_child("Progress", true, false) as Control
	return [(row.find_child("Title", true, false) as Label).text,
			words.text if words.visible else "",
			(row.find_child("Count", true, false) as Label).text if progress.visible else "",
			(row.find_child("Line", true, false) as Control).modulate == Color.WHITE]


func _achievements() -> Node:
	return get_tree().root.get_node("Achievements")


func _achievement(id: StringName) -> Resource:
	for achievement: Resource in _achievements().get(&"LIST"):
		if achievement.get(&"id") == id:
			return achievement
	return null


func _game() -> Node:
	return get_tree().root.get_node("Game")


func _saves() -> Node:
	return get_tree().root.get_node("Saves")


func _new_week() -> void:
	_saves().call(&"new_run", 1)
	_game().set(&"running", false)


func _open_farm() -> Node2D:
	var farm := (load(FARM_SCENE) as PackedScene).instantiate() as Node2D
	add_child(farm)
	for i in 2:
		await get_tree().physics_frame
	await get_tree().process_frame
	return farm


# Presses and releases an action as a key would, through the input system.
func _press(action: StringName) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)
	await get_tree().process_frame
	event = InputEventAction.new()
	event.action = action
	event.pressed = false
	Input.parse_input_event(event)
	await get_tree().process_frame


func _read_json(path: String) -> Dictionary:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return data if data is Dictionary else {}


func _close(node: Node) -> void:
	if is_instance_valid(node):
		if get_tree().current_scene == node:
			get_tree().current_scene = null
		node.free()
