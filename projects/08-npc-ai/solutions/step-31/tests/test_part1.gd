# SPDX-License-Identifier: MIT
# Tests for Part 1 (steps 1 to 7): a game that starts, pauses and saves.
# They reach the game only through paths, node names and dynamic calls, so this
# file loads in the project as it stands after any step.
extends Node

const VILLAGE_SCENE := "res://scenes/village.tscn"
const TITLE_SCENE := "res://shell/title.tscn"


# Step 1: create your project ---------------------------------------------

func test_s01_renderer_is_compatibility() -> Variant:
	var method: String = ProjectSettings.get_setting("rendering/renderer/rendering_method", "")
	return "" if method == "gl_compatibility" else "renderer is '%s'" % method


func test_s01_physics_engine_is_jolt() -> Variant:
	var engine: String = ProjectSettings.get_setting("physics/3d/physics_engine", "")
	return "" if engine == "Jolt Physics" else "Physics > 3D > Physics Engine is '%s', expected Jolt Physics" % engine


func test_s01_viewport_320x180_in_1280x720() -> Variant:
	var size := Vector2i(
			ProjectSettings.get_setting("display/window/size/viewport_width", 0),
			ProjectSettings.get_setting("display/window/size/viewport_height", 0))
	var window := Vector2i(
			ProjectSettings.get_setting("display/window/size/window_width_override", 0),
			ProjectSettings.get_setting("display/window/size/window_height_override", 0))
	if size != Vector2i(320, 180) or window != Vector2i(1280, 720):
		return "viewport %s in a %s window, expected 320x180 in 1280x720" % [size, window]
	return ""


func test_s01_stretch_canvas_items_integer() -> Variant:
	var mode: String = ProjectSettings.get_setting("display/window/stretch/mode", "")
	var scale_mode: String = ProjectSettings.get_setting("display/window/stretch/scale_mode", "")
	if mode != "canvas_items" or scale_mode != "integer":
		return "stretch mode '%s', scale mode '%s'" % [mode, scale_mode]
	return ""


func test_s01_texture_filter_nearest() -> Variant:
	var filter: int = ProjectSettings.get_setting(
			"rendering/textures/canvas_textures/default_texture_filter", -1)
	return "" if filter == 0 else "default texture filter is %d, expected 0 (Nearest)" % filter


func test_s01_village_scene_is_node3d() -> Variant:
	var scene := load(VILLAGE_SCENE) as PackedScene
	if scene == null:
		return "%s is missing" % VILLAGE_SCENE
	var village := scene.instantiate()
	var script := village.get_script() as Script
	var err := ""
	if not (village is Node3D) or village.name != &"Village":
		err = "the scene's root is %s '%s', expected a Node3D named Village" % [village.get_class(), village.name]
	elif script == null or not script.can_instantiate():
		err = "Village has no working script (res://scripts/village.gd)"
	village.free()
	return err


# Step 6 makes the title screen the main scene, so this holds for steps 1 to 5.
func test_s01_s05_main_scene_is_the_village() -> Variant:
	var main: String = ProjectSettings.get_setting("application/run/main_scene", "")
	var scene := load(main) as PackedScene if main != "" else null
	if scene == null or scene.resource_path != VILLAGE_SCENE:
		return "main scene is '%s', expected %s" % [main, VILLAGE_SCENE]
	return ""


# Step 2: copy the starter files ------------------------------------------

const STARTER_FILES: PackedStringArray = [
	"res://assets/art/tex_grass.tres",
	"res://assets/art/tex_road.tres",
	"res://assets/art/tex_thatch.tres",
	"res://assets/art/tex_plaster.png",
	"res://assets/art/village_shadows.png",
	"res://assets/art/village_emotes.tres",
	"res://assets/audio/music_village.wav",
	"res://assets/audio/sfx_step.wav",
	"res://assets/audio/sfx_key.wav",
	"res://assets/audio/sfx_delete.wav",
	"res://assets/audio/ui_confirm.wav",
	"res://assets/ui/ui_kit.tres",
	"res://assets/ui/title_logo.png",
	"res://assets/ui/prompt_glyphs.png",
	"res://assets/ui/prompt_glyphs_brands.png",
	"res://assets/ui/ui_focus.png",
	"res://assets/ui/hud_icons.png",
	"res://shell/title.tscn",
	"res://shell/pause_menu.tscn",
	"res://shell/keyboard.tscn",
	"res://shell/saves.gd",
]
const AUTOLOADS: Dictionary[String, String] = {
	"Settings": "res://shell/settings.gd",
	"Prompts": "res://shell/prompts.gd",
	"Toast": "res://shell/toast.tscn",
	"Saves": "res://shell/saves.gd",
	"FocusCursor": "res://shell/focus_cursor.tscn",
}
## One SpriteFrames per paper-doll item; a few of them, one per layer.
const DOLL_ITEMS: PackedStringArray = [
	"0bas_body_v01", "1out_tunc_v01", "2clo_stch_v01", "4har_crop_v01", "5hat_helm_v01",
	"6tla_sper_v01", "7tlb_lant_v01",
]
const ACTIONS: PackedStringArray = ["idle", "walk", "run", "look", "work"]
const FACINGS: PackedStringArray = ["down", "up", "right", "left"]


func test_s02_starter_files_present() -> Variant:
	for path in STARTER_FILES:
		if not ResourceLoader.exists(path):
			return "%s is missing: copy starter/assets and starter/shell into the project" % path
	return ""


# Every item's SpriteFrames holds all three pages: the same twenty animations
# with the same frame counts, so any outfit plays any animation.
func test_s02_doll_sprite_frames() -> Variant:
	var counts := {}
	for item in DOLL_ITEMS:
		var path := "res://assets/art/char_folk_%s.tres" % item
		var frames := load(path) as SpriteFrames
		if frames == null:
			return "%s is not a SpriteFrames" % path
		for action in ACTIONS:
			for facing in FACINGS:
				var animation := StringName("%s_%s" % [action, facing])
				if not frames.has_animation(animation):
					return "%s has no %s animation" % [path, animation]
				var count := frames.get_frame_count(animation)
				if counts.has(animation) and counts[animation] != count:
					return "%s's %s has %d frames, the other items %d" % [path, animation, count, counts[animation]]
				counts[animation] = count
	return ""


func test_s02_materials_are_nearest_and_triplanar() -> Variant:
	for texture: String in ["grass", "road", "thatch", "roof_tiles", "timber"]:
		var path := "res://assets/art/tex_%s.tres" % texture
		var material := load(path) as StandardMaterial3D
		if material == null:
			return "%s is not a StandardMaterial3D" % path
		if material.texture_filter != BaseMaterial3D.TEXTURE_FILTER_NEAREST or not material.uv1_triplanar:
			return "%s should use Nearest filtering and triplanar UVs" % path
	return ""


func test_s02_music_loops_forward() -> Variant:
	var music := load("res://assets/audio/music_village.wav") as AudioStreamWAV
	if music == null:
		return "music_village.wav is missing"
	if music.loop_mode != AudioStreamWAV.LOOP_FORWARD:
		return "music_village.wav's Loop Mode is %d: set it to Forward in the Import dock and Reimport" % music.loop_mode
	return ""


func test_s02_sounds_do_not_loop() -> Variant:
	for sound: String in ["ui_move", "ui_confirm", "ui_back", "sfx_key", "sfx_step", "sfx_alert"]:
		var stream := load("res://assets/audio/%s.wav" % sound) as AudioStreamWAV
		if stream == null:
			return "%s.wav is missing" % sound
		if stream.loop_mode != AudioStreamWAV.LOOP_DISABLED:
			return "%s.wav loops, but only the music should" % sound
	return ""


func test_s02_shell_autoloads() -> Variant:
	for autoload in AUTOLOADS:
		var setting := _autoload_path(autoload)
		if setting != AUTOLOADS[autoload]:
			return "autoload %s is '%s', expected %s (Project Settings > Globals)" % [
					autoload, setting, AUTOLOADS[autoload]]
		if get_tree().root.get_node_or_null(autoload) == null:
			return "autoload %s isn't running: tick its Enable box" % autoload
	return ""


func test_s02_buses_from_the_shell() -> Variant:
	var layout: String = ProjectSettings.get_setting("audio/buses/default_bus_layout", "")
	if layout != "res://shell/default_bus_layout.tres":
		return "Default Bus Layout is '%s', expected res://shell/default_bus_layout.tres" % layout
	for bus: String in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus) < 0:
			return "there is no %s bus" % bus
	return ""


func test_s02_title_has_logo_and_music() -> Variant:
	var title := (load(TITLE_SCENE) as PackedScene).instantiate()
	var logo := title.get_node_or_null("Logo") as TextureRect
	var music := title.get_node_or_null("Music") as AudioStreamPlayer
	var err := ""
	if logo == null or logo.texture == null or logo.texture.resource_path != "res://assets/ui/title_logo.png":
		err = "Title > Logo must show assets/ui/title_logo.png"
	elif music == null or music.stream == null \
			or music.stream.resource_path != "res://assets/audio/music_village.wav":
		err = "Title > Music's Stream must be assets/audio/music_village.wav"
	elif music.bus != &"Music" or not music.autoplay:
		err = "Title > Music must autoplay on the Music bus"
	title.free()
	return err


# The focus hand points at the title's first button.
func test_s02_focus_hand_on_the_title() -> Variant:
	var cursor := get_tree().root.get_node_or_null("FocusCursor") as CanvasLayer
	if cursor == null:
		return "the FocusCursor autoload isn't running"
	var title := (load(TITLE_SCENE) as PackedScene).instantiate() as Control
	add_child(title)
	for i in 10:
		await get_tree().process_frame
	var hand := cursor.get_node_or_null("Hand") as CanvasItem
	var new_game := title.get_node("Menu/NewGame") as Button
	var err := ""
	if not new_game.has_focus():
		err = "New Game should have the focus when the title opens"
	elif hand == null or not hand.visible:
		err = "the focus hand should show beside New Game"
	title.free()
	return err


# Step 3: actions in the Input Map ----------------------------------------

## Each action's keys (physical key codes) and controller buttons.
const BINDINGS: Dictionary[StringName, Array] = {
	&"move_left": [[KEY_A, KEY_LEFT], [JOY_BUTTON_DPAD_LEFT]],
	&"move_right": [[KEY_D, KEY_RIGHT], [JOY_BUTTON_DPAD_RIGHT]],
	&"move_up": [[KEY_W, KEY_UP], [JOY_BUTTON_DPAD_UP]],
	&"move_down": [[KEY_S, KEY_DOWN], [JOY_BUTTON_DPAD_DOWN]],
	&"run": [[KEY_SHIFT], [JOY_BUTTON_B]],
	&"interact": [[KEY_SPACE], [JOY_BUTTON_A]],
	&"camera_left": [[KEY_Q], [JOY_BUTTON_LEFT_SHOULDER]],
	&"camera_right": [[KEY_E], [JOY_BUTTON_RIGHT_SHOULDER]],
	&"pause": [[KEY_ESCAPE], [JOY_BUTTON_START]],
}
## The left stick's axis and direction for each action it drives, and the
## action's deadzone.
const STICK: Dictionary[StringName, Array] = {
	&"move_left": [JOY_AXIS_LEFT_X, -1.0, 0.25],
	&"move_right": [JOY_AXIS_LEFT_X, 1.0, 0.25],
	&"move_up": [JOY_AXIS_LEFT_Y, -1.0, 0.25],
	&"move_down": [JOY_AXIS_LEFT_Y, 1.0, 0.25],
}
## The names Options > Controls shows, in order.
const CONTROL_NAMES: Array[String] = [
	"Move left", "Move right", "Move up", "Move down", "Run", "Interact",
	"Turn camera left", "Turn camera right", "Pause",
]
## The shell keyboard's own actions: fixed, so not in Options > Controls.
const TYPING: Dictionary[StringName, Array] = {
	&"text_delete": [[KEY_BACKSPACE], [JOY_BUTTON_LEFT_SHOULDER]],
	&"text_space": [[KEY_SPACE], [JOY_BUTTON_RIGHT_SHOULDER]],
	&"text_done": [[KEY_ENTER, KEY_KP_ENTER], [JOY_BUTTON_START]],
}


func test_s03_bindings() -> Variant:
	for action in BINDINGS:
		var err := _check_binding(action, BINDINGS[action])
		if err != "":
			return err
		var stick: Array = []
		for event in InputMap.action_get_events(action):
			if event is InputEventJoypadMotion:
				var motion := event as InputEventJoypadMotion
				stick = [motion.axis, motion.axis_value]
		if STICK.has(action) and stick != STICK[action].slice(0, 2):
			return "%s's stick is %s, expected axis %d at %.0f" % [action, stick, STICK[action][0], STICK[action][1]]
	return ""


func test_s03_typing_actions() -> Variant:
	for action in TYPING:
		var err := _check_binding(action, TYPING[action])
		if err != "":
			return err
	return ""


func test_s03_stick_deadzones() -> Variant:
	for action: StringName in STICK:
		var deadzone := InputMap.action_get_deadzone(action)
		if not is_equal_approx(deadzone, STICK[action][2]):
			return "%s's deadzone is %.2f, expected %.2f" % [action, deadzone, STICK[action][2]]
	return ""


# Step 25 adds show_ai to the end of the list.
func test_s03_actions_are_remappable() -> Variant:
	var settings := get_tree().root.get_node_or_null("Settings")
	if settings == null:
		return "there is no Settings autoload"
	var listed: Array = (settings.get(&"REMAPPABLE") as Dictionary).keys()
	if listed.slice(0, BINDINGS.size()) != BINDINGS.keys():
		return "Settings.REMAPPABLE lists %s, expected %s in that order" % [listed, BINDINGS.keys()]
	return ""


func test_s03_controls_list_the_actions() -> Variant:
	var options := (load("res://shell/options.tscn") as PackedScene).instantiate()
	add_child(options)
	await get_tree().process_frame
	var grid := options.get_node("Controls/Panel/Scroll/Menu/Grid") as GridContainer
	var names: Array[String] = []
	for child in grid.get_children():
		if child is Label:
			names.append((child as Label).text)
	options.free()
	for control in CONTROL_NAMES:
		if control not in names:
			return "Options > Controls doesn't list %s (it lists %s)" % [control, names]
	return ""


# "" if the action has exactly these keys (physical key codes) and controller
# buttons, else what is wrong.
func _check_binding(action: StringName, want: Array) -> String:
	if not InputMap.has_action(action):
		return "there is no %s action in the Input Map" % action
	var keys: Array[int] = []
	var buttons: Array[int] = []
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			keys.append((event as InputEventKey).physical_keycode)
		elif event is InputEventJoypadButton:
			buttons.append((event as InputEventJoypadButton).button_index)
	keys.sort()
	var want_keys: Array[int] = []
	want_keys.assign(want[0])
	want_keys.sort()
	if keys != want_keys:
		return "%s's keys are %s, expected %s (use Physical Keycode)" % [
				action, _key_names(keys), _key_names(want_keys)]
	if buttons != Array(want[1], TYPE_INT, "", null):
		return "%s's controller buttons are %s, expected %s" % [action, buttons, want[1]]
	return ""


func _key_names(codes: Array[int]) -> String:
	var names := PackedStringArray()
	for code in codes:
		names.append(OS.get_keycode_string(code))
	return "[%s]" % ", ".join(names)


# Step 4: the village green ------------------------------------------------

const HOUSE_SCENE := "res://scenes/house.tscn"
const MAP_SCENE := "res://scenes/map.tscn"


func test_s04_house_scene() -> Variant:
	var scene := load(HOUSE_SCENE) as PackedScene
	if scene == null:
		return "%s is missing" % HOUSE_SCENE
	var house := scene.instantiate()
	var err := _check_house(house)
	house.free()
	return err


func _check_house(house: Node) -> String:
	if not (house is StaticBody3D) or house.name != &"House":
		return "house.tscn's root is %s '%s', expected a StaticBody3D named House" % [house.get_class(), house.name]
	var walls := house.get_node_or_null("Walls") as MeshInstance3D
	if walls == null or not (walls.mesh is BoxMesh) or (walls.mesh as BoxMesh).size != Vector3(6, 3, 5):
		return "House needs a MeshInstance3D named Walls with a BoxMesh of Size (6, 3, 5)"
	if not walls.position.is_equal_approx(Vector3(0, 1.5, 0)):
		return "Walls should be at (0, 1.5, 0), so the walls stand on the ground; it is at %s" % walls.position
	var plaster := walls.material_override as StandardMaterial3D
	if plaster == null or plaster.albedo_texture == null \
			or plaster.albedo_texture.resource_path != "res://assets/art/tex_plaster.png":
		return "Walls' Material Override should be a new StandardMaterial3D with tex_plaster.png as its Albedo Texture"
	if plaster.texture_filter != BaseMaterial3D.TEXTURE_FILTER_NEAREST:
		return "the plaster material's Sampling > Filter should be Nearest"
	if not plaster.uv1_triplanar or not plaster.uv1_offset.is_equal_approx(Vector3(0.5, 0.5, 0.5)):
		return "the plaster material needs UV1 > Triplanar on and Offset (0.5, 0.5, 0.5)"
	var roof := house.get_node_or_null("Roof") as MeshInstance3D
	if roof == null or not (roof.mesh is PrismMesh):
		return "House needs a MeshInstance3D named Roof with a PrismMesh"
	if absf(absf(roof.rotation_degrees.y) - 90.0) > 0.5 or roof.position.y < 3.0:
		return "the Roof should sit on the walls (Position y 3.9) and be turned 90° about Y, its ridge along the house"
	var shape := house.get_node_or_null("Shape") as CollisionShape3D
	if shape == null or not (shape.shape is BoxShape3D) or (shape.shape as BoxShape3D).size != Vector3(6, 3, 5) \
			or not shape.position.is_equal_approx(Vector3(0, 1.5, 0)):
		return "House needs a CollisionShape3D named Shape: a BoxShape3D of (6, 3, 5) at (0, 1.5, 0), like the walls"
	for part: String in ["Door", "WindowLeft", "WindowRight"]:
		var quad := house.get_node_or_null(part) as MeshInstance3D
		if quad == null or not (quad.mesh is QuadMesh) or quad.position.z < 2.5:
			return "House needs a MeshInstance3D named %s with a QuadMesh just in front of the walls (z 2.51)" % part
	return ""


func test_s04_map_has_sky_sun_and_ground() -> Variant:
	var scene := load(MAP_SCENE) as PackedScene
	if scene == null:
		return "%s is missing" % MAP_SCENE
	var map := scene.instantiate()
	var err := ""
	var world := map.get_node_or_null("Environment") as WorldEnvironment
	var sun := map.get_node_or_null("Sun") as DirectionalLight3D
	var ground := map.get_node_or_null("Ground") as StaticBody3D
	if not (map is Node3D) or map.name != &"Map":
		err = "map.tscn's root should be a Node3D named Map"
	elif world == null or world.environment == null or world.environment.background_mode != Environment.BG_SKY:
		err = "Map needs a WorldEnvironment named Environment with Background Mode Sky"
	elif not (world.environment.sky.sky_material is ProceduralSkyMaterial):
		err = "the Environment's Sky needs a ProceduralSkyMaterial"
	elif sun == null or not sun.shadow_enabled:
		err = "Map needs a DirectionalLight3D named Sun with Shadow > Enabled on"
	elif ground == null or ground.get_node_or_null("Shape") == null or ground.get_node_or_null("Mesh") == null:
		err = "Map needs a StaticBody3D named Ground with a Mesh and a Shape"
	map.free()
	return err


func test_s04_village_holds_the_map() -> Variant:
	var village := (load(VILLAGE_SCENE) as PackedScene).instantiate()
	var map := village.get_node_or_null("Map")
	var err := ""
	if map == null or map.scene_file_path != MAP_SCENE:
		err = "the Village needs the map, an instance of scenes/map.tscn named Map"
	village.free()
	return err


# Step 5 swaps this camera for one that follows the messenger.
func test_s04_s04_a_camera_looks_down() -> Variant:
	var village := (load(VILLAGE_SCENE) as PackedScene).instantiate()
	var camera := village.get_node_or_null("Camera") as Camera3D
	var err := ""
	if camera == null or absf(camera.rotation_degrees.x + 30.0) > 0.5 or not is_equal_approx(camera.fov, 20.0):
		err = "the Village needs a Camera3D named Camera, Rotation (−30, 0, 0) and FOV 20"
	village.free()
	return err


# Two houses, or more from later steps, placed on whole metres with the grid
# snap, standing on the ground and turned in quarter turns.
func test_s04_houses_on_the_grid() -> Variant:
	var map := (load(MAP_SCENE) as PackedScene).instantiate()
	var houses := map.get_node_or_null("Houses")
	var err := ""
	if houses == null or houses.get_child_count() < 2:
		err = "Map needs a Node3D named Houses holding two house.tscn instances"
	else:
		for house in houses.get_children():
			if (house as Node).scene_file_path != HOUSE_SCENE:
				continue
			var spot := (house as Node3D).position
			if not spot.is_equal_approx(spot.round()) or not is_zero_approx(spot.y):
				err = "%s is at %s: place houses on whole metres, on the ground (y 0)" % [house.name, spot]
				break
			var turn := (house as Node3D).rotation_degrees.y
			if absf(turn - roundf(turn / 90.0) * 90.0) > 0.5:
				err = "%s is turned %.1f°: turn houses in steps of 90°" % [house.name, turn]
				break
	map.free()
	return err


# A ray down onto the road hits the ground's top at y 0, and one down onto a
# house hits its walls' top at y 3.
func test_s04_ground_and_walls_are_solid() -> Variant:
	var village := (load(VILLAGE_SCENE) as PackedScene).instantiate() as Node3D
	add_child(village)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var space := village.get_world_3d().direct_space_state
	var err := ""
	var road_hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(0, 10, 0), Vector3(0, -10, 0)))
	var house := village.get_node("Map/Houses").get_child(0) as Node3D
	var top := house.global_position + Vector3(0, 10, 0)
	var house_hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(top, top - Vector3(0, 20, 0)))
	if road_hit.is_empty() or absf((road_hit["position"] as Vector3).y) > 0.01:
		err = "a ray down at the middle should hit the ground at y 0, got %s" % road_hit.get("position")
	elif house_hit.is_empty() or absf((house_hit["position"] as Vector3).y - 3.0) > 0.01:
		err = "a ray down onto %s should hit its walls' top at y 3, got %s" % [house.name, house_hit.get("position")]
	village.free()
	return err


# Step 5: the messenger -----------------------------------------------------

const MESSENGER_SCENE := "res://scenes/messenger.tscn"
## The messenger's layers, bottom to top, and the SpriteFrames each shows.
const MESSENGER_LAYERS: Dictionary[String, String] = {
	"Body": "char_folk_0bas_body_v02",
	"Outfit": "char_folk_1out_tunc_v01",
	"Satchel": "char_folk_2clo_stch_v01",
	"Hair": "char_folk_4har_crop_v01",
}


func test_s05_messenger_scene() -> Variant:
	var messenger := (load(MESSENGER_SCENE) as PackedScene).instantiate()
	var err := _check_messenger(messenger)
	messenger.free()
	return err


func _check_messenger(messenger: Node) -> String:
	if not (messenger is CharacterBody3D) or messenger.name != &"Messenger":
		return "messenger.tscn's root is %s '%s', expected a CharacterBody3D named Messenger" % [messenger.get_class(), messenger.name]
	var body := messenger as CharacterBody3D
	if body.collision_layer != 2 or body.collision_mask & 1 == 0:
		return "the Messenger should be on layer 2 (messenger) only, and collide with layer 1 (world)"
	var shape := messenger.get_node_or_null("Shape") as CollisionShape3D
	if shape == null or not (shape.shape is CapsuleShape3D) or absf(shape.position.y - 0.7) > 0.01:
		return "Messenger needs a CollisionShape3D named Shape: a CapsuleShape3D at (0, 0.7, 0)"
	var shadow := messenger.get_node_or_null("Shadow") as Sprite3D
	if shadow == null or shadow.texture == null or not shadow.region_enabled \
			or shadow.region_rect != Rect2(0, 0, 32, 16) or absf(shadow.rotation_degrees.x + 90.0) > 0.5:
		return "Messenger needs a Sprite3D named Shadow: village_shadows.png, Region (0, 0, 32, 16), turned −90° about X to lie flat"
	var doll := messenger.get_node_or_null("Doll") as Node3D
	if doll == null or doll.get_script() == null or (doll.get_script() as Script).resource_path != "res://scripts/doll.gd":
		return "Messenger needs a Node3D named Doll with scripts/doll.gd"
	if absf(doll.scale.y - 1.155) > 0.01 or not is_equal_approx(doll.scale.x, 1.0):
		return "the Doll's Scale should be (1, 1.155, 1), so the camera looking down sees the figure at its true height"
	var last := -1.0
	for layer_name in MESSENGER_LAYERS:
		var layer := doll.get_node_or_null(layer_name) as AnimatedSprite3D
		if layer == null:
			return "Doll needs an AnimatedSprite3D named %s" % layer_name
		var want := "res://assets/art/%s.tres" % MESSENGER_LAYERS[layer_name]
		if layer.sprite_frames == null or layer.sprite_frames.resource_path != want:
			return "%s's Sprite Frames should be %s" % [layer_name, want.get_file()]
		if layer.billboard != BaseMaterial3D.BILLBOARD_FIXED_Y or not is_equal_approx(layer.pixel_size, 0.05):
			return "%s needs Billboard Y-Billboard and Pixel Size 0.05" % layer_name
		if layer.offset != Vector2(0, 12) or layer.texture_filter != BaseMaterial3D.TEXTURE_FILTER_NEAREST:
			return "%s needs Offset (0, 12) and Texture Filter Nearest" % layer_name
		if layer.sorting_offset <= last:
			return "%s's Sorting Offset must be above the layer below it" % layer_name
		if layer.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			return "%s's Cast Shadow should be Off: a flat picture casts a thin line of shadow" % layer_name
		last = layer.sorting_offset
	return ""


func test_s05_physics_layer_names() -> Variant:
	for pair: Array in [[1, "world"], [2, "messenger"]]:
		var setting := "layer_names/3d_physics/layer_%d" % pair[0]
		if ProjectSettings.get_setting(setting, "") != pair[1]:
			return "3D physics layer %d must be named %s (Project Settings > Layer Names > 3D Physics)" % pair
	return ""


# The facing row for each way of walking, seen by a camera looking north (−Z)
# and by one turned to look west (−X).
func test_s05_facing_from_the_camera() -> Variant:
	var doll := (load("res://scripts/doll.gd") as GDScript).new() as Node3D
	var north := Basis()
	var west := Basis(Vector3.UP, deg_to_rad(90.0))
	var cases: Array = [
		[Vector3.FORWARD, north, "up"], [Vector3.BACK, north, "down"],
		[Vector3.RIGHT, north, "right"], [Vector3.LEFT, north, "left"],
		[Vector3(1, 0, -1), north, "right"],
		[Vector3.FORWARD, west, "right"], [Vector3.LEFT, west, "up"],
		[Vector3.RIGHT, west, "down"],
	]
	var err := ""
	for case: Array in cases:
		var got: String = doll.call(&"facing_for", case[0], case[1])
		if got != case[2]:
			err = "heading %s with the camera's basis %s shows %s, expected %s" % [case[0], case[1], got, case[2]]
			break
	doll.free()
	return err


func test_s05_messenger_walks_from_the_camera() -> Variant:
	var village := await _open_village()
	var messenger := village.get_node("Messenger") as Node3D
	messenger.position = Vector3(0, 0, 16)
	await _wait_physics(10)
	var start := messenger.position
	var walking := await _hold([&"move_up"], 30, messenger)
	var walked := messenger.position - start
	await _wait_physics(2)
	await get_tree().process_frame
	var standing := _layer_animations(messenger)
	start = messenger.position
	var running := await _hold([&"run", &"move_right"], 30, messenger)
	var ran := messenger.position - start
	_close(village)
	if walked.z > -1.0 or walked.z < -1.5 or absf(walked.x) > 0.05:
		return "half a second walking up moved the messenger %s; at 2.5 m a second away from the camera it should be about (0, 0, −1.25)" % walked
	if walking != ["walk_up", "walk_up", "walk_up", "walk_up"]:
		return "walking up, the layers play %s; all four should play walk_up" % [walking]
	if standing != ["idle_up", "idle_up", "idle_up", "idle_up"]:
		return "standing after walking up, the layers play %s; all four should play idle_up" % [standing]
	if ran.x < 2.2 or ran.x > 2.8:
		return "half a second running right moved the messenger %.2f m; at 5 m a second it should be about 2.5" % ran.x
	if running != ["run_right", "run_right", "run_right", "run_right"]:
		return "running right, the layers play %s; all four should play run_right" % [running]
	return ""


# camera_right swings the camera a quarter turn round the messenger; up then
# walks away from the camera, now toward −X, and the doll shows its back.
func test_s05_camera_turns_a_quarter() -> Variant:
	var village := await _open_village()
	var messenger := village.get_node("Messenger") as Node3D
	var rig := village.get_node("CameraRig") as Node3D
	messenger.position = Vector3(0, 0, 16)
	await _wait_physics(10)
	await _press(&"camera_right")
	await _wait_physics(40)
	var yaw := rig.rotation_degrees.y
	var camera := village.get_node("CameraRig/Camera") as Camera3D
	var to_messenger := (messenger.global_position - camera.global_position).normalized()
	var looks_at := (-camera.global_basis.z).dot(to_messenger)
	var start := messenger.position
	var walking := await _hold([&"move_up"], 30, messenger)
	var walked := messenger.position - start
	_close(village)
	if absf(yaw - 90.0) > 1.0:
		return "after camera_right the rig is turned %.1f°, expected 90" % yaw
	if looks_at < 0.95:
		return "after the turn the camera should still look at the messenger"
	if walked.x > -1.0 or absf(walked.z) > 0.1:
		return "with the camera turned, walking up moved the messenger %s; it should go toward −X" % walked
	if walking[0] != "walk_up":
		return "walking away from the turned camera, the doll plays %s, expected walk_up" % walking[0]
	return ""


# A house between the camera and the messenger fades, roof and all, with its
# own copy of the shared plaster, and turns solid again once the messenger
# walks out from behind it.
func test_s05_a_house_in_the_way_fades() -> Variant:
	var village := await _open_village()
	var messenger := village.get_node("Messenger") as Node3D
	var house := village.get_node("Map/Houses/HouseWest") as Node3D
	var walls := house.get_node("Walls") as MeshInstance3D
	var roof := house.get_node("Roof") as MeshInstance3D
	var other := village.get_node("Map/Houses/HouseEast/Walls") as MeshInstance3D
	var plaster := walls.material_override as BaseMaterial3D
	# 1 m north of the west house: the camera looks north, so the house is
	# between them.
	messenger.global_position = house.global_position + Vector3(0, 0, -4)
	await _wait_physics(90)
	var behind_walls := walls.material_override as BaseMaterial3D
	var walls_alpha := behind_walls.albedo_color.a
	var roof_alpha := (roof.material_override as BaseMaterial3D).albedo_color.a
	var behind_other := other.material_override
	messenger.position = Vector3(0, 0, 16)
	await _wait_physics(90)
	var after := walls.material_override
	_close(village)
	if behind_walls == plaster or walls_alpha > 0.5:
		return "with the messenger behind the west house its walls should fade to about 0.3 alpha"
	if roof_alpha > 0.5:
		return "the roof of the house in the way should fade with the walls"
	if behind_other != plaster or plaster.albedo_color.a < 1.0:
		return "only the house in the way should fade; the east house shares the plaster and must stay solid"
	if after != plaster:
		return "once the messenger walks out from behind it the house should get its own plaster back"
	return ""


func test_s05_houses_stop_the_messenger() -> Variant:
	var village := await _open_village()
	var messenger := village.get_node("Messenger") as Node3D
	var house := village.get_node("Map/Houses/HouseWest") as Node3D
	# In front of the west house's door wall, which faces the road (+X).
	messenger.position = house.position + Vector3(4.5, 0, 0)
	await _wait_physics(10)
	await _hold([&"move_left"], 60)
	var x := messenger.position.x - house.position.x
	_close(village)
	if absf(x - 2.8) > 0.05:
		return "walking into the house stopped the messenger %.2f m from its middle; the wall is 2.5 m out and the capsule's radius 0.3, so about 2.8" % x
	return ""


func _open_village() -> Node3D:
	var village := (load(VILLAGE_SCENE) as PackedScene).instantiate() as Node3D
	add_child(village)
	await _wait_physics(2)
	return village


# The animation each of the doll's layers plays, bottom to top.
func _layer_animations(character: Node) -> Array[String]:
	var out: Array[String] = []
	for layer in character.get_node("Doll").get_children():
		if layer is AnimatedSprite3D and (layer as AnimatedSprite3D).sprite_frames != null:
			out.append(String((layer as AnimatedSprite3D).animation))
	return out


func _wait_physics(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


# Holds actions down for a number of physics frames, then lets them go.
# Returns the animations a character's doll layers played just before.
func _hold(actions: Array[StringName], frames: int, character: Node = null) -> Array[String]:
	for action in actions:
		Input.action_press(action)
	await _wait_physics(frames)
	await get_tree().process_frame
	var playing: Array[String] = []
	if character != null:
		playing = _layer_animations(character)
	for action in actions:
		Input.action_release(action)
	await get_tree().physics_frame
	return playing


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


func _close(node: Node) -> void:
	if is_instance_valid(node):
		if get_tree().current_scene == node:
			get_tree().current_scene = null
		node.free()


# Step 6: title, pause and the village ---------------------------------------

func test_s06_main_scene_is_title() -> Variant:
	var main: String = ProjectSettings.get_setting("application/run/main_scene", "")
	var scene := load(main) as PackedScene if main != "" else null
	if scene == null or scene.resource_path != TITLE_SCENE:
		return "main scene is '%s', expected %s" % [main, TITLE_SCENE]
	return ""


func test_s06_title_has_the_village_behind_it() -> Variant:
	var title := (load(TITLE_SCENE) as PackedScene).instantiate()
	var game_scene: Variant = title.get(&"game_scene")
	var backdrop := title.get_node_or_null("Backdrop")
	var err := ""
	if game_scene != VILLAGE_SCENE:
		err = "Title's Game Scene is '%s', expected %s" % [game_scene, VILLAGE_SCENE]
	elif title.get_node_or_null("Background") != null:
		err = "delete Title's Background: it is an opaque colour that hides the village"
	elif backdrop == null or backdrop.scene_file_path != "res://scenes/backdrop.tscn" or backdrop.get_index() != 0:
		err = "Title's first child should be the backdrop, an instance of scenes/backdrop.tscn"
	elif backdrop.get_node_or_null("Map") == null or backdrop.get_node_or_null("Pivot/Camera") == null:
		err = "the Backdrop needs the Map and a Pivot holding a Camera"
	title.free()
	return err


func test_s06_backdrop_circles_the_village() -> Variant:
	var backdrop := (load("res://scenes/backdrop.tscn") as PackedScene).instantiate() as Node3D
	add_child(backdrop)
	var pivot := backdrop.get_node("Pivot") as Node3D
	var start := pivot.rotation_degrees.y
	await get_tree().create_timer(1.0).timeout
	var turned := pivot.rotation_degrees.y - start
	backdrop.free()
	if turned < 2.0 or turned > 8.0:
		return "the Pivot turned %.1f° in a second; at 4° a second it should be about 4" % turned
	return ""


# New Game, Slot 1, then Done on the keyboard with no name: the village opens.
func test_s06_new_game_opens_the_village() -> Variant:
	var title := (load(TITLE_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(title)
	get_tree().current_scene = title
	await get_tree().process_frame
	(title.get_node("Menu/NewGame") as Button).pressed.emit()
	await get_tree().process_frame
	(title.get_node("SlotPicker/Panel/Menu/Slot1") as Button).pressed.emit()
	await get_tree().create_timer(0.3).timeout
	var asked := (title.get_node("SlotPicker/Keyboard") as CanvasItem).visible
	await _press(&"text_done")
	await get_tree().create_timer(0.6).timeout
	var current := get_tree().current_scene
	var opened := current.scene_file_path if current != null else "nothing"
	_close(current)
	if is_instance_valid(title):
		_close(title)
	if not asked:
		return "New Game > Slot 1 should open the keyboard to name the save"
	return "" if opened == VILLAGE_SCENE else "Done on the keyboard opened %s, expected %s" % [opened, VILLAGE_SCENE]


func test_s06_village_has_music_and_pause() -> Variant:
	var village := (load(VILLAGE_SCENE) as PackedScene).instantiate()
	var music := village.get_node_or_null("Music") as AudioStreamPlayer
	var pause := village.get_node_or_null("PauseMenu") as CanvasLayer
	var err := ""
	if music == null or music.stream == null or music.bus != &"Music" or not music.autoplay \
			or music.stream.resource_path != "res://assets/audio/music_village.wav":
		err = "the Village needs a Music player that autoplays music_village.wav on the Music bus"
	elif pause == null or pause.scene_file_path != "res://shell/pause_menu.tscn":
		err = "the Village needs the shell's pause menu, named PauseMenu"
	village.free()
	return err


# pause stops the messenger mid-walk; pause again lets them go on.
func test_s06_pause_stops_the_messenger() -> Variant:
	var village := await _open_village()
	var messenger := village.get_node("Messenger") as Node3D
	messenger.position = Vector3(0, 0, 16)
	await _wait_physics(10)
	Input.action_press(&"move_up")
	await _wait_physics(5)
	await _press(&"pause")
	var paused := get_tree().paused
	var menu_open := (village.get_node("PauseMenu") as CanvasLayer).visible
	var at := messenger.position
	await get_tree().create_timer(0.3).timeout
	var moved_paused := messenger.position.distance_to(at)
	await _press(&"pause")
	var resumed := not get_tree().paused
	await _wait_physics(10)
	var moved_after := messenger.position.distance_to(at)
	Input.action_release(&"move_up")
	get_tree().paused = false
	_close(village)
	if not paused or not menu_open:
		return "pause should pause the game and open the pause menu"
	if moved_paused > 0.001:
		return "the messenger moved %.2f m while paused" % moved_paused
	if not resumed or moved_after < 0.2:
		return "pause again should close the menu and let the messenger walk on"
	return ""


# Step 7: save data for this game -------------------------------------------

const TEST_SAVES := "user://test_saves"


func test_s07_game_autoload_sets_the_save_format() -> Variant:
	var setting := _autoload_path("Game")
	if setting != "res://scripts/game.gd":
		return "autoload Game is '%s', expected res://scripts/game.gd" % setting
	var order: Array[String] = []
	for property in ProjectSettings.get_property_list():
		var key: String = property["name"]
		if key.begins_with("autoload/"):
			order.append(key.trim_prefix("autoload/"))
	if order.find("Game") < order.find("Saves"):
		return "Game must come after Saves in the Autoload list, so Saves is there when Game starts"
	var saves := get_tree().root.get_node("Saves")
	if saves.get(&"version") != 1:
		return "Saves.version is %s, expected 1 (Game sets it)" % saves.get(&"version")
	var expected := {"hour": 8.0, "caught": 0, "letters": [], "spot": "Inn"}
	var defaults: Dictionary = saves.get(&"defaults")
	for key: String in expected:
		if defaults.get(key) != expected[key]:
			return "a new run must hold %s, not %s" % [expected, defaults]
	return ""


func test_s07_clock_text() -> Variant:
	var game := _game()
	for case: Array in [[8.0, "08:00"], [19.5, "19:30"], [23.99, "23:59"], [24.0, "00:00"], [7.25, "07:15"]]:
		var text: String = game.call(&"clock_text", case[0])
		if text != case[1]:
			return "clock_text(%s) gave %s, expected %s" % [case[0], text, case[1]]
	return ""


func test_s07_hour_caught_letters_and_spot_save_and_load() -> Variant:
	var game := _game()
	var saves := get_tree().root.get_node("Saves")
	saves.call(&"new_run", 2)
	var fresh := [game.call(&"hour"), game.call(&"caught"), game.call(&"letters"), game.call(&"spot")]
	game.call(&"set_hour", 19.5)
	game.call(&"add_catch")
	game.call(&"deliver", "baker")
	game.call(&"deliver", "baker")
	game.call(&"set_spot", &"Green")
	var error: Error = saves.call(&"save_run")
	var file := _read_json(TEST_SAVES + "/slot_2.json")
	saves.call(&"new_run", 1)
	var loaded: bool = saves.call(&"load_run", 2)
	var back := [game.call(&"hour"), game.call(&"caught"), game.call(&"letters"), game.call(&"spot")]
	if error != OK:
		return "save_run() returned %s" % error_string(error)
	if file.get("version") != 1.0 or file.get("state") is not Dictionary:
		return "slot_2.json must hold version 1 and the state, found %s" % file
	if fresh != [8.0, 0, [], &"Inn"]:
		return "a new run holds hour, caught, letters, spot %s; expected [8, 0, [], Inn]" % [fresh]
	if not loaded or back != [19.5, 1, ["baker"], &"Green"]:
		return "after load: loaded %s, hour, caught, letters, spot %s; expected true, [19.5, 1, [baker], Green]" % [
				loaded, back]
	if back[1] is not int or back[3] is not StringName:
		return "caught() must return an int and spot() a StringName, even from a loaded save"
	return ""


func test_s07_older_save_loads_with_defaults() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	_write_json(TEST_SAVES + "/slot_1.json", {"version": 1, "state": {"caught": 2}})
	_write_json(TEST_SAVES + "/slot_3.json", {"version": 2, "state": {"caught": 9}})
	var old_loads: bool = saves.call(&"load_run", 1)
	var game := _game()
	var got := [game.call(&"hour"), game.call(&"caught"), game.call(&"letters"), game.call(&"spot")]
	var newer_loads: bool = saves.call(&"load_run", 3)
	if not old_loads or got != [8.0, 2, [], &"Inn"]:
		return "a save with only caught gave loaded %s and %s; expected true and [8, 2, [], Inn]" % [old_loads, got]
	if newer_loads:
		return "a save from version 2 loaded, but this game writes version 1"
	return ""


func test_s07_broken_main_falls_back_to_bak() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	saves.call(&"new_run", 1)
	_game().call(&"set_hour", 10.0)
	saves.call(&"save_run")
	_game().call(&"set_hour", 11.0)
	saves.call(&"save_run")
	var path := ProjectSettings.globalize_path(TEST_SAVES + "/slot_1.json")
	var bak_exists := FileAccess.file_exists(path + ".bak")
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string("{ broken")
	file.close()
	var loaded: bool = saves.call(&"load_run", 1)
	var hour: float = _game().call(&"hour")
	if not bak_exists:
		return "the second save didn't keep the first as slot_1.json.bak"
	if not loaded or hour != 10.0:
		return "with slot_1.json broken, load gave %s at hour %s; expected the .bak (10)" % [loaded, hour]
	return ""


func test_s07_map_has_safe_spots() -> Variant:
	var map := (load(MAP_SCENE) as PackedScene).instantiate()
	var inn := map.get_node_or_null("Spots/Inn") as Marker3D
	var green := map.get_node_or_null("Spots/Green") as Marker3D
	var err := ""
	if inn == null or green == null:
		err = "Map needs Spots > Inn and Spots > Green, two Marker3D nodes"
	elif not inn.is_in_group(&"safe_spots") or not green.is_in_group(&"safe_spots"):
		err = "put Inn and Green in the safe_spots group (Node dock > Groups)"
	elif not inn.position.is_equal_approx(Vector3(0, 0, 18)) or not green.position.is_equal_approx(Vector3(0, 0, 2)):
		err = "Inn should be at (0, 0, 18) and Green at (0, 0, 2), not %s and %s" % [inn.position, green.position]
	map.free()
	return err


# Continue at the Green: the messenger starts on its marker.
func test_s07_continue_puts_the_messenger_at_the_spot() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	_write_json(TEST_SAVES + "/slot_2.json", {"version": 1, "state": {"spot": "Green", "hour": 19.5}})
	var loaded: bool = saves.call(&"load_run", 2)
	var village := await _open_village()
	var at := (village.get_node("Messenger") as Node3D).global_position
	var spot := (village.get_node("Map/Spots/Green") as Node3D).global_position
	_close(village)
	if not loaded:
		return "the test save didn't load"
	if at.distance_to(spot) > 0.1:
		return "Continue at the Green put the messenger at %s, not on the Green marker at %s" % [at, spot]
	return ""


# Pause > Save near the Green records it as the spot, with the hour as it was:
# 19:30, or a moment later once the clock runs (step 16).
func test_s07_pause_save_records_the_nearest_spot() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	saves.call(&"new_run", 1)
	_game().call(&"set_hour", 19.5)
	var village := await _open_village()
	var messenger := village.get_node("Messenger") as Node3D
	messenger.global_position = Vector3(1, 0, 3)
	await _wait_physics(5)
	await _press(&"pause")
	var save := village.get_node("PauseMenu/Dim/Panel/Menu/Save") as Button
	save.pressed.emit()
	var heading := (village.get_node("PauseMenu/Dim/Panel/Menu/Heading") as Label).text
	get_tree().paused = false
	_close(village)
	var file := _read_json(TEST_SAVES + "/slot_1.json")
	var state: Dictionary = file.get("state", {})
	if heading != "Saved":
		return "Pause > Save should say Saved, not %s" % heading
	var hour: float = state.get("hour", 0.0)
	if state.get("spot") != "Green" or hour < 19.5 or hour > 19.51:
		return "saving near the Green at 19:30 wrote spot %s and hour %s" % [state.get("spot"), state.get("hour")]
	return ""


func _game() -> Node:
	return get_tree().root.get_node("Game")


func _read_json(path: String) -> Dictionary:
	var text := FileAccess.get_file_as_string(path)
	var data: Variant = JSON.parse_string(text)
	return data if data is Dictionary else {}


func _write_json(path: String, data: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()


# An autoload's file, such as res://shell/saves.gd, or "" if there is no
# such autoload. The Autoload list stores a script it adds as uid://, so a
# uid is turned back into its path.
func _autoload_path(autoload: String) -> String:
	var setting := str(ProjectSettings.get_setting("autoload/" + autoload, "")).trim_prefix("*")
	if setting.begins_with("uid://"):
		var id := ResourceUID.text_to_id(setting)
		if ResourceUID.has_id(id):
			return ResourceUID.get_id_path(id)
	return setting
