# SPDX-License-Identifier: MIT
# Tests for Part 5 (steps 29 to 33): how the project fits together, Themes,
# audio and saves.
# They reach the game only through paths, node names and dynamic calls, so this
# file loads in the project as it stands after any step.
extends Node


# Step 29: how the project fits together -------------------------------------------

## The folders whose scripts make up the game, the shell's included.
const SCRIPT_DIRS: Array[String] = ["res://scripts", "res://shell"]
## The foes whose pictures share one script, and that script.
const FLASH_FOES: Array[String] = ["res://scenes/blob.tscn", "res://scenes/bat.tscn",
		"res://scenes/warden.tscn"]
const FLASH_SPRITE := "res://scripts/flash_sprite.gd"


# No script reaches out of its own scene: every node path it names goes down
# from the node, never up with ".." and never from the root of the tree. News
# goes up by signals, and across by the Events bus or Game.
func test_s29_scripts_stay_in_their_scene() -> Variant:
	var reach := RegEx.create_from_string("\\$\"?(\\.\\.|/)|get_node(_or_null)?\\(\"(\\.\\.|/)"
			+ "|root\\.get_node|current_scene\\.get_node|get_parent\\(\\)\\.get_node")
	var found: Array[String] = []
	for dir in SCRIPT_DIRS:
		for file in _scripts_in(dir):
			var lines := FileAccess.get_file_as_string(file).split("\n")
			for i in lines.size():
				var line := lines[i].strip_edges()
				if not line.begins_with("#") and reach.search(line) != null:
					found.append("%s:%d: %s" % [file, i + 1, line])
	if found.is_empty():
		return ""
	return "these lines reach out of their own scene; send a signal or use the bus:\n" \
			+ "\n".join(found)


# The blob, the bat and the Warden share one picture script, FlashSprite:
# a foe's flash() whitens its picture, and the picture plays an action from
# its first frame and says how long it takes.
func test_s29_foes_share_a_flash_sprite() -> Variant:
	for path in FLASH_FOES:
		var foe := (load(path) as PackedScene).instantiate() as Node3D
		# Still: only its pictures are wanted, not its Machine.
		foe.process_mode = Node.PROCESS_MODE_DISABLED
		add_child(foe)
		var picture := foe.get_node("Picture") as AnimatedSprite3D
		var script := picture.get_script() as Script
		var err := ""
		if script == null or script.resource_path != FLASH_SPRITE:
			err = "%s's Picture should have scripts/flash_sprite.gd" % path.get_file()
		else:
			foe.call(&"flash", 1.0)
			var material := picture.material_override as ShaderMaterial
			var action: StringName = picture.sprite_frames.get_animation_names()[1]
			var frames := picture.sprite_frames
			var expect := 0.0
			for i in frames.get_frame_count(action):
				expect += frames.get_frame_duration(action, i)
			expect /= frames.get_animation_speed(action)
			var length: float = picture.call(&"play_action", action)
			if material == null or material.get_shader_parameter(&"flash") != 1.0:
				err = "%s's flash(1) should make its picture's flash 1" % path.get_file()
			elif picture.animation != action or picture.frame != 0 or not is_equal_approx(length, expect):
				err = "play_action(%s) should start it at frame 0 and return %.2f s, not %.2f" \
						% [action, expect, length]
		foe.free()
		if err != "":
			return err
	return ""


# Step 30: a Theme of your own ------------------------------------------------------

const UI_KIT := "res://assets/ui/ui_kit.tres"
const HUD_SCENE := "res://scenes/hud.tscn"
const HUD_THEME := "res://scenes/hud_theme.tres"
## The HUD theme's type variations, and the Godot type each is built on.
const VARIATIONS := {&"HeartRow": &"HBoxContainer", &"Count": &"Label",
		&"FloorBanner": &"PanelContainer", &"BossName": &"Label", &"BossMeter": &"ProgressBar"}
## The HUD's nodes, and the variation each takes its look from.
const HUD_LOOKS := {"Corner/Hearts": &"HeartRow", "Corner/Pockets/Coins": &"Count",
		"Corner/Pockets/Keys": &"Count", "Banner": &"FloorBanner", "BossBar/Name": &"BossName",
		"BossBar/Meter": &"BossMeter"}


# The UI kit is the project's theme: a Control whose own theme lacks an item
# finds it there, so every scene has the course's font.
func test_s30_the_ui_kit_is_the_project_theme() -> Variant:
	var path: String = ProjectSettings.get_setting("gui/theme/custom", "")
	if path != UI_KIT:
		return "Project Settings > GUI > Theme > Custom should be %s, not '%s'" % [UI_KIT, path]
	return ""


# The HUD's own theme: five type variations, each built on a Godot type, and
# no font of its own, so the UI kit's font and its size (large text too) reach
# the HUD.
func test_s30_the_hud_theme_has_its_variations() -> Variant:
	if not ResourceLoader.exists(HUD_THEME):
		return "make the HUD's theme, %s" % HUD_THEME
	var theme := load(HUD_THEME) as Theme
	for variation: StringName in VARIATIONS:
		if theme.get_type_variation_base(variation) != VARIATIONS[variation]:
			return "the HUD theme's %s should be a variation of %s, not '%s'" \
					% [variation, VARIATIONS[variation], theme.get_type_variation_base(variation)]
	if theme.has_default_font() or theme.has_default_font_size():
		return "the HUD theme should leave the default font and size to the UI kit"
	for type: StringName in [&"Count", &"BossName"]:
		if not theme.has_color(&"font_color", type):
			return "the HUD theme's %s should set a font_color" % type
	var styles := [[&"panel", &"FloorBanner"], [&"background", &"BossMeter"],
			[&"fill", &"BossMeter"]]
	for item: Array in styles:
		if not theme.has_stylebox(item[0], item[1]) \
				or not theme.get_stylebox(item[0], item[1]) is StyleBoxTexture:
			return "%s should have a StyleBoxTexture as its %s style" % [item[1], item[0]]
	return ""


# Every HUD node takes its look from its variation of the HUD theme, and what
# the theme leaves out comes from the UI kit.
func test_s30_the_hud_uses_its_theme() -> Variant:
	if not ResourceLoader.exists(HUD_THEME):
		return "make the HUD's theme, %s" % HUD_THEME
	var theme := load(HUD_THEME) as Theme
	var hud := (load(HUD_SCENE) as PackedScene).instantiate()
	add_child(hud)
	var err := ""
	for path: String in ["Corner", "Banner", "BossBar"]:
		var holder := hud.get_node(path) as Control
		if holder.theme == null or holder.theme.resource_path != HUD_THEME:
			err = "the HUD's %s should have the theme %s" % [path, HUD_THEME]
	for path: String in HUD_LOOKS:
		var node := hud.get_node_or_null(path) as Control
		if err == "" and (node == null or node.theme_type_variation != HUD_LOOKS[path]):
			err = "the HUD's %s should have the Theme Type Variation %s" % [path, HUD_LOOKS[path]]
	if err == "":
		var coins := hud.get_node("Corner/Pockets/Coins") as Label
		var meter := hud.get_node("BossBar/Meter")
		if not meter is ProgressBar or (meter as ProgressBar).show_percentage:
			err = "the boss bar's Meter should be a ProgressBar with Show Percentage off"
		elif coins.get_theme_color(&"font_color") != theme.get_color(&"font_color", &"Count"):
			err = "the coin count should be drawn in Count's font_color"
		elif coins.get_theme_font(&"font") != (load(UI_KIT) as Theme).default_font:
			err = "the coin count should use the UI kit's font"
	hud.free()
	return err


# Large text in the options doubles the HUD's text, and the floor's banner
# grows to hold it.
func test_s30_large_text_reaches_the_hud() -> Variant:
	var settings := get_tree().root.get_node("Settings")
	var hud := (load(HUD_SCENE) as PackedScene).instantiate()
	add_child(hud)
	var coins := hud.get_node("Corner/Pockets/Coins") as Label
	var banner := hud.get_node("Banner") as Control
	var small := coins.get_theme_font_size(&"font_size")
	var banner_small := banner.get_combined_minimum_size()
	settings.set(&"large_text", true)
	settings.call(&"apply")
	await get_tree().process_frame
	var large := coins.get_theme_font_size(&"font_size")
	var banner_large := banner.get_combined_minimum_size()
	settings.set(&"large_text", false)
	settings.call(&"apply")
	hud.free()
	if large != 2 * small:
		return "large text should double the coin count's size, %d, not make it %d" % [small, large]
	if banner_large.y <= banner_small.y:
		return "the banner should grow with large text (%s, then %s)" % [banner_small, banner_large]
	return ""


# Step 31: audio buses --------------------------------------------------------------

## Each bus the game adds to Master, and the bus it sends to.
const BUS_SENDS := {&"Music": &"Master", &"SFX": &"Master", &"UI": &"SFX", &"Dungeon": &"SFX",
		&"Roar": &"Dungeon"}
## Scenes whose sounds are in the dungeon's air, and the shell's menu sounds.
const DUNGEON_SOUNDS: Array[String] = ["blob", "bat", "archer", "warden", "hero", "pot", "chest",
		"door", "bars"]
const UI_SOUNDS: Array[String] = ["toast", "keyboard", "focus_cursor"]
const ROAR := "res://assets/audio/sfx_roar.wav"


# The buses: UI and Dungeon go into SFX, so its volume slider still covers
# them, and Roar goes into Dungeon. Dungeon has a reverb; Music has a
# compressor that listens to Roar.
func test_s31_the_bus_layout() -> Variant:
	for bus: StringName in BUS_SENDS:
		var index := AudioServer.get_bus_index(bus)
		if index < 0:
			return "the bus layout needs a bus called %s" % bus
		if AudioServer.get_bus_send(index) != BUS_SENDS[bus]:
			return "the %s bus should send to %s, not %s" \
					% [bus, BUS_SENDS[bus], AudioServer.get_bus_send(index)]
	if not _bus_effect(&"Dungeon", "AudioEffectReverb"):
		return "the Dungeon bus needs a Reverb effect"
	var compressor := _bus_effect(&"Music", "AudioEffectCompressor") as AudioEffectCompressor
	if compressor == null or compressor.sidechain != &"Roar":
		return "the Music bus needs a Compressor whose Sidechain is Roar"
	return ""


# Sounds in the dungeon play on the Dungeon bus, the Warden's roar on Roar,
# and the menus' sounds on UI, where the reverb doesn't reach them.
func test_s31_sounds_play_on_their_buses() -> Variant:
	for scene: String in DUNGEON_SOUNDS:
		for found: Array in _players_in("res://scenes/%s.tscn" % scene):
			var want := &"Roar" if found[0] == "Roar" else &"Dungeon"
			if found[1] != want:
				return "%s.tscn's %s should play on the %s bus, not %s" % [scene, found[0], want, found[1]]
	for scene: String in UI_SOUNDS:
		for found: Array in _players_in("res://shell/%s.tscn" % scene):
			if found[1] != &"UI":
				return "the shell's %s.tscn's %s should play on the UI bus, not %s" % [scene, found[0], found[1]]
	var roars := _players_in("res://scenes/warden.tscn").filter(
			func(found: Array) -> bool: return found[0] == "Roar")
	if roars.is_empty():
		return "warden.tscn needs an AudioStreamPlayer called Roar, on the Roar bus"
	return ""


# The roar ducks the music: while a sound plays on the Roar bus, a steady
# tone on the Music bus comes out at least 6 dB quieter.
func test_s31_the_roar_ducks_the_music() -> Variant:
	var music_bus := AudioServer.get_bus_index(&"Music")
	if AudioServer.get_bus_index(&"Roar") < 0:
		return "the bus layout needs a bus called Roar"
	var music := AudioStreamPlayer.new()
	music.stream = _tone(220.0, 3.0)
	music.bus = &"Music"
	add_child(music)
	music.play()
	# Past the tone's first mix: a compressor that listened to the music itself
	# would have settled by now, and the roar would change nothing.
	await _loudest(music_bus, 0.4)
	var alone := await _loudest(music_bus, 0.3)
	var roar := AudioStreamPlayer.new()
	roar.stream = load(ROAR)
	roar.bus = &"Roar"
	add_child(roar)
	roar.play()
	# Past the sound's first mix, and the compressor's attack.
	await _loudest(music_bus, 0.2)
	var ducked := await _loudest(music_bus, 0.3)
	music.free()
	roar.free()
	if ducked > alone - 6.0:
		return "the music should drop at least 6 dB under the roar (%.1f dB alone, %.1f dB under it)" \
				% [alone, ducked]
	return ""


# A steady tone, as loud as a tune's loud parts: a sound whose level only a
# bus effect changes.
func _tone(hertz: float, seconds: float) -> AudioStreamWAV:
	var tone := AudioStreamWAV.new()
	tone.format = AudioStreamWAV.FORMAT_16_BITS
	tone.mix_rate = 22050
	var samples := int(tone.mix_rate * seconds)
	var data := PackedByteArray()
	data.resize(samples * 2)
	for i in samples:
		data.encode_s16(i * 2, int(sin(TAU * hertz * i / tone.mix_rate) * 10000.0))
	tone.data = data
	return tone


# The first effect of a class on a bus, or null.
func _bus_effect(bus: StringName, effect_class: String) -> AudioEffect:
	var index := AudioServer.get_bus_index(bus)
	for i in AudioServer.get_bus_effect_count(index):
		if AudioServer.get_bus_effect(index, i).is_class(effect_class):
			return AudioServer.get_bus_effect(index, i)
	return null


# Every AudioStreamPlayer in a scene file, as [name, bus], read from the file
# without making the scene.
func _players_in(path: String) -> Array:
	var found := []
	var state := (load(path) as PackedScene).get_state()
	for node in state.get_node_count():
		if not String(state.get_node_type(node)).begins_with("AudioStreamPlayer"):
			continue
		var bus := &"Master"
		for property in state.get_node_property_count(node):
			if state.get_node_property_name(node, property) == &"bus":
				bus = state.get_node_property_value(node, property)
		found.append([String(state.get_node_name(node)), bus])
	return found


# The loudest a bus's left channel gets over some seconds, in dB. Sound is
# mixed in real time, whatever the frame rate, so this waits by the clock.
func _loudest(bus: int, seconds: float) -> float:
	var loudest := -200.0
	var until := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < until:
		await get_tree().process_frame
		loudest = maxf(loudest, AudioServer.get_bus_peak_volume_left_db(bus, 0))
	return loudest


# Step 32: autosave and rolling backups ---------------------------------------------

const DUNGEON_SCENE := "res://scenes/dungeon.tscn"
## The backups of a slot's file, newest first.
const BACKUPS: Array[String] = [".bak", ".bak2", ".bak3"]


# Each save pushes the one before it down a row of three backups: after four
# saves the file holds the fourth and the backups the third, second and
# first; a fifth pushes the first out.
func test_s32_backups_roll() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	var game := get_tree().root.get_node("Game")
	_empty_slot(saves, 1)
	saves.call(&"new_run", 1)
	for save in 5:
		game.call(&"add_coins", 1)
		if saves.call(&"save_run") != OK:
			return "save %d failed" % (save + 1)
	var path: String = saves.call(&"slot_path", 1)
	var held := [_coins_in(path)]
	for backup in BACKUPS:
		held.append(_coins_in(path + backup))
	_empty_slot(saves, 1)
	if held != [5, 4, 3, 2]:
		return "after five saves the file and its backups should hold 5, 4, 3 and 2 coins, not %s" % [held]
	return ""


# Continue goes back through the backups to the newest file that loads.
func test_s32_continue_tries_each_backup() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	var game := get_tree().root.get_node("Game")
	_empty_slot(saves, 1)
	saves.call(&"new_run", 1)
	for save in 4:
		game.call(&"add_coins", 1)
		saves.call(&"save_run")
	var path: String = saves.call(&"slot_path", 1)
	for broken: String in [path, path + ".bak"]:
		var file := FileAccess.open(broken, FileAccess.WRITE)
		file.store_string("{ not a save")
		file.close()
	var loaded: bool = saves.call(&"load_run", 1)
	var coins := int(game.call(&"coins"))
	_empty_slot(saves, 1)
	if not loaded or coins != 2:
		return "with the file and .bak broken, Continue should load .bak2 (2 coins); it gave %s, %d coins" \
				% [loaded, coins]
	return ""


# The game saves by itself when a room is cleared and when the hero takes
# the stairs, and not once the run has ended.
func test_s32_the_dungeon_autosaves() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	var game := get_tree().root.get_node("Game")
	var events := get_tree().root.get_node("Events")
	_empty_slot(saves, 1)
	saves.call(&"new_run", 1)
	game.call(&"set_seed_text", "MOSS")
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate() as Node3D
	add_child(dungeon)
	for i in 5:
		await get_tree().physics_frame
	var count := [0]
	var counter := func() -> void: count[0] += 1
	saves.connect(&"saving", counter)
	# The room's last foe falls: nothing is left in the foes group.
	var foe := Node3D.new()
	events.emit_signal(&"foe_fell", foe)
	await _frames(4)
	var after_clear: int = count[0]
	dungeon.call(&"_go_down")
	await _frames(4)
	var after_stairs: int = count[0]
	# The hero falls: the run is over, and a foe falling after it saves nothing.
	dungeon.get_node("Hero").emit_signal(&"fell")
	events.emit_signal(&"foe_fell", foe)
	await _frames(4)
	var after_end: int = count[0]
	saves.disconnect(&"saving", counter)
	foe.free()
	get_tree().paused = false
	dungeon.free()
	_empty_slot(saves, 1)
	if after_clear != 1:
		return "clearing a room should save once, not %d times" % after_clear
	if after_stairs != 2:
		return "taking the stairs should save (saves so far: %d, expected 2)" % after_stairs
	if after_end != 2:
		return "nothing should save once the run has ended (saves: %d, expected 2)" % after_end
	return ""


# Step 33: what a run's save holds --------------------------------------------------

## The room a floor starts in, as the save writes it.
const START_CELL := "2,2"


# A run saved on floor 2, one room in from the start, and loaded after a
# restart, builds the same floor, the same room with the same doors and foes,
# and puts the hero back where they stood, with their hearts, coins and keys.
func test_s33_a_reload_rebuilds_the_run() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	_empty_slot(saves, 2)
	var dungeon := await _run_one_room_in(saves)
	var before := _snapshot(dungeon)
	saves.call(&"save_run")
	dungeon.free()
	var after := await _reload(saves)
	_empty_slot(saves, 2)
	for key: String in before:
		if before[key] != after[key]:
			return "after a reload the %s was %s, not %s as saved" % [key, after[key], before[key]]
	return ""


# The save keeps a fingerprint of the floor's plan: a number that is the same
# for the same plan, different for another floor, and kept up to date when
# the run goes down a floor.
func test_s33_the_save_holds_the_plans_fingerprint() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	var game := get_tree().root.get_node("Game")
	saves.call(&"new_run", 1)
	game.call(&"set_seed_text", "MOSS")
	var first := int(game.call(&"plan_fingerprint", 1))
	var again := int(game.call(&"plan_fingerprint", 1))
	var second := int(game.call(&"plan_fingerprint", 2))
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate() as Node3D
	add_child(dungeon)
	await _frames(3)
	var saved := int((saves.get(&"state") as Dictionary).get("plan", 0))
	dungeon.call(&"_go_down")
	var saved_down := int((saves.get(&"state") as Dictionary).get("plan", 0))
	dungeon.free()
	if first == 0 or first != again:
		return "a floor's fingerprint must be the same each time, and not 0: %d, %d" % [first, again]
	if first == second:
		return "floors 1 and 2 have different plans but the same fingerprint, %d" % first
	if saved != first:
		return "the save should hold floor 1's fingerprint, %d, not %d" % [first, saved]
	if saved_down != second:
		return "down on floor 2 the save should hold its fingerprint, %d, not %d" % [second, saved_down]
	return ""


# A save made on a floor this game no longer makes (an update changed the
# plan: here, the fingerprint in the file is changed by hand) starts that
# floor again from its first room, and keeps the hearts, coins and keys.
func test_s33_a_changed_floor_starts_again() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	var game := get_tree().root.get_node("Game")
	_empty_slot(saves, 2)
	var dungeon := await _run_one_room_in(saves)
	saves.call(&"save_run")
	dungeon.free()
	_edit_save(saves.call(&"slot_path", 2), "plan", 1234)
	var after := await _reload(saves)
	var plan := int((saves.get(&"state") as Dictionary).get("plan", 0))
	_empty_slot(saves, 2)
	if after.room != Vector2i(2, 2) or after.seen != [START_CELL]:
		return "a changed floor should start again in its first room, with only it seen; " \
				+ "it was in %s, with %s seen" % [after.room, after.seen]
	if after.coins != 12 or after.keys != 1 or after.hearts != 3:
		return "the hero keeps their pockets when the floor starts again: " \
				+ "%d coins, %d keys, %d half hearts, not 12, 1, 3" % [after.coins, after.keys, after.hearts]
	if plan != int(game.call(&"plan_fingerprint", 2)):
		return "the save should now hold this game's fingerprint for the floor, not %d" % plan
	return ""


# A save from before fingerprints has none: it is taken as it is.
func test_s33_a_save_without_a_fingerprint_keeps_its_place() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	_empty_slot(saves, 2)
	var dungeon := await _run_one_room_in(saves)
	var before := _snapshot(dungeon)
	saves.call(&"save_run")
	dungeon.free()
	_edit_save(saves.call(&"slot_path", 2), "plan", null)
	var after := await _reload(saves)
	_empty_slot(saves, 2)
	if after.room != before.room or after.hero != before.hero:
		return "a save with no fingerprint should load where it was, %s at %s, not %s at %s" \
				% [before.room, before.hero, after.room, after.hero]
	return ""


# A run in slot 2 on seed MOSS, down on floor 2 with 12 coins, a key and
# three half hearts lost, its dungeon built, the hero gone through the
# start room's first open door and a step into the room beyond.
func _run_one_room_in(saves: Node) -> Node3D:
	var game := get_tree().root.get_node("Game")
	saves.call(&"new_run", 2)
	game.call(&"set_seed_text", "MOSS")
	game.call(&"go_down")
	game.call(&"add_coins", 12)
	game.call(&"add_keys", 1)
	game.call(&"add_hearts", -3)
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate() as Node3D
	add_child(dungeon)
	await _frames(3)
	var doors: int = dungeon.get_node("Room").get(&"open_doors")
	var side := 0
	while doors & (1 << side) == 0:
		side += 1
	dungeon.call(&"_change_room", side)
	await _frames(3)
	var hero := dungeon.get_node("Hero") as Node3D
	hero.call(&"place", hero.position + Vector3(0.4, 0, 0.3), Vector3.LEFT)
	return dungeon


# Forgets the run, as quitting the game does, loads slot 2 as Continue does,
# builds the dungeon, and returns what it holds.
func _reload(saves: Node) -> Dictionary:
	saves.set(&"state", {})
	saves.call(&"load_run", 2)
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate() as Node3D
	add_child(dungeon)
	await _frames(3)
	var held := _snapshot(dungeon)
	dungeon.free()
	return held


# What a reload must bring back: the floor and its plan, the room, its
# template, doors and foes (by kind: a bat hovers off its spot at once), the
# hero's spot, and their hearts, coins and keys.
func _snapshot(dungeon: Node3D) -> Dictionary:
	var game := get_tree().root.get_node("Game")
	var state: Dictionary = get_tree().root.get_node("Saves").get(&"state")
	var room := dungeon.get_node("Room")
	var foes: Array[String] = []
	for foe in room.get_children():
		if foe.is_in_group(&"foes"):
			foes.append(foe.scene_file_path.get_file())
	foes.sort()
	return {"floor": game.call(&"floor_number"),
			"plan": str(game.call(&"floor_plan", game.call(&"floor_number"))),
			"room": game.call(&"room"), "template": room.scene_file_path.get_file(),
			"doors": room.get(&"open_doors"), "foes": foes, "seen": state.get("seen", []),
			"hero": (dungeon.get_node("Hero") as Node3D).position.snappedf(0.01),
			"hearts": game.call(&"hearts"), "coins": game.call(&"coins"), "keys": game.call(&"keys")}


# Sets one key of a save file's state, or takes it out for null.
func _edit_save(path: String, key: String, value: Variant) -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	if value == null:
		(data["state"] as Dictionary).erase(key)
	else:
		data["state"][key] = value
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(data, "\t"))
	file.close()


# Removes a slot's file and its backups.
func _empty_slot(saves: Node, slot: int) -> void:
	var path: String = saves.call(&"slot_path", slot)
	for file: String in [path, path + ".tmp", path + ".bak", path + ".bak2", path + ".bak3"]:
		if FileAccess.file_exists(file):
			DirAccess.remove_absolute(file)


# The coins in a save file, or -1 if it isn't there.
func _coins_in(path: String) -> int:
	if not FileAccess.file_exists(path):
		return -1
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return int(data["state"]["coins"]) if data is Dictionary else -1


func _frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame


# Every .gd file under `dir`, in its folders too.
func _scripts_in(dir: String) -> Array[String]:
	var files: Array[String] = []
	for file in DirAccess.get_files_at(dir):
		if file.get_extension() == "gd":
			files.append(dir.path_join(file))
	for folder in DirAccess.get_directories_at(dir):
		files.append_array(_scripts_in(dir.path_join(folder)))
	return files
