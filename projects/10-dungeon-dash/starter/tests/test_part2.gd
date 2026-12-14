# SPDX-License-Identifier: MIT
# Tests for Part 2 (steps 9 to 13): the HD-2D look.
# They reach the game only through paths, node names and dynamic calls, so this
# file loads in the project as it stands after any step.
extends Node

const DUNGEON_SCENE := "res://scenes/dungeon.tscn"


# Step 9: torches that light sprites ------------------------------------------

const TORCH_SCENE := "res://scenes/torch.tscn"
const BRAZIER_SCENE := "res://scenes/brazier.tscn"
const FIRE_SCRIPT := "res://scripts/torch.gd"


func test_s09_torch_scene() -> Variant:
	var torch := (load(TORCH_SCENE) as PackedScene).instantiate()
	var err := _check_fire(torch, "Torch", "prop_torch.tres")
	if err == "":
		var flame := torch.get_node("Flame") as AnimatedSprite3D
		if flame.billboard != BaseMaterial3D.BILLBOARD_DISABLED or flame.shaded:
			err = "the torch's Flame hangs flat on the wall: Billboard Disabled, Shaded off"
		elif absf(flame.position.y - 1.5) > 0.01:
			err = "the torch's Flame should sit at (0, 1.5, 0.01), its foot 0.75 m up the wall"
	torch.free()
	return err


func test_s09_brazier_scene() -> Variant:
	var brazier := (load(BRAZIER_SCENE) as PackedScene).instantiate()
	var err := _check_fire(brazier, "Brazier", "prop_brazier.tres")
	if err == "":
		var flame := brazier.get_node("Flame") as AnimatedSprite3D
		var shape := brazier.get_node_or_null("Shape") as CollisionShape3D
		if not (brazier is StaticBody3D):
			err = "the Brazier's root should be a StaticBody3D, so the hero bumps into it"
		elif shape == null or not (shape.shape is CylinderShape3D):
			err = "the Brazier needs a CollisionShape3D named Shape with a CylinderShape3D"
		elif flame.billboard != BaseMaterial3D.BILLBOARD_FIXED_Y or flame.offset != Vector2(0, 16) \
				or absf(flame.scale.y - 1.155) > 0.01:
			err = "the brazier's Flame stands like the hero: Y-Billboard, Offset (0, 16), Scale (1, 1.155, 1)"
	brazier.free()
	return err


func _check_fire(fire: Node, root_name: String, frames: String) -> String:
	if fire.name != root_name or fire.get_script() == null \
			or (fire.get_script() as Script).resource_path != FIRE_SCRIPT:
		return "%s.tscn's root should be named %s and have scripts/torch.gd" % [root_name.to_lower(), root_name]
	var flame := fire.get_node_or_null("Flame") as AnimatedSprite3D
	if flame == null or flame.sprite_frames == null or flame.sprite_frames.resource_path.get_file() != frames:
		return "%s needs an AnimatedSprite3D named Flame showing %s" % [root_name, frames]
	if flame.autoplay != "burn" or not is_equal_approx(flame.pixel_size, 0.0625) \
			or flame.texture_filter != BaseMaterial3D.TEXTURE_FILTER_NEAREST:
		return "%s's Flame needs Autoplay burn, Pixel Size 0.0625 and Texture Filter Nearest" % root_name
	if flame.alpha_cut != SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS \
			or flame.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
		return "%s's Flame needs Alpha Cut Opaque Pre-Pass and Cast Shadow Off" % root_name
	var light := fire.get_node_or_null("Light") as OmniLight3D
	if light == null:
		return "%s needs an OmniLight3D named Light" % root_name
	if light.light_color.r <= light.light_color.b:
		return "%s's Light should be warm: more red than blue" % root_name
	return ""


# Over two seconds the light's energy moves, and stays within `flicker` of
# the energy it started with.
func test_s09_fires_flicker_within_their_range() -> Variant:
	var err := ""
	for path in [TORCH_SCENE, BRAZIER_SCENE]:
		var fire := (load(path) as PackedScene).instantiate() as Node3D
		var light := fire.get_node("Light") as OmniLight3D
		var base := light.light_energy
		add_child(fire)
		var flicker: float = fire.get(&"flicker")
		var low := base
		var high := base
		for i in 120:
			await get_tree().process_frame
			low = minf(low, light.light_energy)
			high = maxf(high, light.light_energy)
		fire.free()
		if low < base * (1.0 - flicker) - 0.001 or high > base * (1.0 + flicker) + 0.001:
			err = "%s's light went from %.2f to %.2f; with energy %.2f and flicker %.2f it must stay within %.2f to %.2f" % [
					path.get_file(), low, high, base, flicker, base * (1.0 - flicker), base * (1.0 + flicker)]
		elif high - low < base * flicker * 0.3:
			err = "%s's light barely moved (%.2f to %.2f): it should flicker" % [path.get_file(), low, high]
		if err != "":
			break
	return err


func test_s09_dungeon_has_four_fires_and_a_dim_moon() -> Variant:
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate()
	var fires := _moved(dungeon, "Room/Torches", "Torches")
	var err := ""
	var counts := {TORCH_SCENE: 0, BRAZIER_SCENE: 0}
	if fires != null:
		for fire in fires.get_children():
			if counts.has(fire.scene_file_path):
				counts[fire.scene_file_path] += 1
	var moon := dungeon.get_node("Moon") as DirectionalLight3D
	var environment := (dungeon.get_node("Environment") as WorldEnvironment).environment
	if fires == null or counts[TORCH_SCENE] != 2 or counts[BRAZIER_SCENE] != 2:
		err = "the room needs a Torches node holding two torch.tscn and two brazier.tscn"
	elif not is_equal_approx(moon.light_energy, 0.25) or not is_equal_approx(environment.ambient_light_energy, 0.35):
		err = "turn the Moon's Energy down to 0.25 and the ambient light's to 0.35, so the fires show"
	dungeon.free()
	return err


# Compatibility lights each object with at most Max Lights Per Object
# lights; no spot a sprite can stand on in the room is reached by more.
func test_s09_no_spot_takes_more_lights_than_compatibility_draws() -> Variant:
	var limit: int = ProjectSettings.get_setting("rendering/limits/opengl/max_lights_per_object", 8)
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate() as Node3D
	add_child(dungeon)
	var lights: Array[Light3D] = []
	for node in dungeon.find_children("*", "Light3D", true, false):
		lights.append(node as Light3D)
	var most := 0
	var where := Vector3.ZERO
	for x in range(1, 12):
		for z in range(1, 8):
			var spot := Vector3(x + 0.5, 1.0, z + 0.5)
			var count := 0
			for light in lights:
				if light is OmniLight3D:
					var omni := light as OmniLight3D
					if omni.global_position.distance_to(spot) <= omni.omni_range:
						count += 1
				else:
					count += 1
			if count > most:
				most = count
				where = spot
	dungeon.free()
	if limit != 8:
		return "Max Lights Per Object is %d: leave it at 8 for this lesson" % limit
	if most > limit:
		return "%s is reached by %d lights, more than the %d Compatibility draws on one object" % [where, most, limit]
	if most < 3:
		return "no spot is reached by more than %d lights: the fires should overlap" % most
	return ""


# A brazier is solid: walking down into the west one stops the hero at its
# radius 0.35 plus theirs, 0.3, short of its middle at z 6.
func test_s09_braziers_stop_the_hero() -> Variant:
	var dungeon := await _open_dungeon()
	var hero := dungeon.get_node("Hero") as Node3D
	hero.call(&"place", Vector3(3.5, 0, 3.8), Vector3.BACK)
	await _wait_physics(5)
	await _hold([&"move_down"], 90)
	var at := hero.position
	_close(dungeon)
	if absf(at.z - 5.35) > 0.06:
		return "walking down into the west brazier stopped the hero at z %.2f, expected about 5.35" % at.z
	return ""


# Step 10: shadows and depth ---------------------------------------------------

# The wall torches throw shadows; the braziers don't, so the light on the
# hero stays as step 9 left it. Compatibility draws omni shadows only as a
# cube map.
func test_s10_wall_torches_cast_shadows() -> Variant:
	var torch := (load(TORCH_SCENE) as PackedScene).instantiate()
	var brazier := (load(BRAZIER_SCENE) as PackedScene).instantiate()
	var torch_light := torch.get_node("Light") as OmniLight3D
	var brazier_light := brazier.get_node("Light") as OmniLight3D
	var err := ""
	if not torch_light.shadow_enabled or torch_light.omni_shadow_mode != OmniLight3D.SHADOW_CUBE:
		err = "the torch's Light needs Shadow > Enabled on, with Omni > Shadow Mode Cube"
	elif not is_equal_approx(torch_light.light_energy, 1.5):
		err = "with its shadow on, the torch's Light needs Energy 1.5, not %.2f" % torch_light.light_energy
	elif brazier_light.shadow_enabled:
		err = "leave the brazier's Light without a shadow, so the hero is lit as before"
	torch.free()
	brazier.free()
	return err


# A brazier stands on a blob shadow like the hero's.
func test_s10_brazier_has_a_blob_shadow() -> Variant:
	var brazier := (load(BRAZIER_SCENE) as PackedScene).instantiate()
	var shadow := brazier.get_node_or_null("Shadow") as Sprite3D
	var err := ""
	if shadow == null:
		err = "the Brazier needs a Sprite3D named Shadow, a blob like the hero's"
	elif shadow.texture == null or shadow.texture.resource_path.get_file() != "dungeon_shadows.png" \
			or not shadow.region_enabled or shadow.region_rect != Rect2(64, 48, 64, 48):
		err = "the brazier's Shadow shows dungeon_shadows.png, Region (64, 48, 64, 48), as the hero's"
	elif absf(shadow.transform.basis.z.normalized().y) < 0.99:
		# A Sprite3D faces along its Z axis: pointing up, it lies flat.
		err = "the brazier's Shadow should lie flat: Rotation (-90, 0, 0)"
	elif absf(shadow.position.y - 0.02) > 0.005 or shadow.sorting_offset >= 0.0 \
			or not is_equal_approx(shadow.pixel_size, 0.0625):
		err = "the brazier's Shadow sits at (0, 0.02, 0) with Pixel Size 0.0625 and Sorting Offset -1"
	brazier.free()
	return err


# No sprite casts its own shadow: a billboard's shadow would turn with the
# camera. The blobs stand in for them.
func test_s10_no_sprite_casts_a_shadow() -> Variant:
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate()
	var err := ""
	for node in dungeon.find_children("*", "SpriteBase3D", true, false):
		var sprite := node as SpriteBase3D
		if sprite.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			err = "%s casts a shadow: set its Cast Shadow to Off" % dungeon.get_path_to(sprite)
			break
	dungeon.free()
	return err


# Depth fog the colour of the background: clear at the front wall, thicker
# towards the back, and the background colour by the end.
func test_s10_fog_darkens_the_far_side() -> Variant:
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate()
	var environment := (dungeon.get_node("Environment") as WorldEnvironment).environment
	var camera := dungeon.get_node("Camera") as Camera3D
	var front := camera.position.distance_to(Vector3(6.5, 1.0, 8.0))
	var back := camera.position.distance_to(Vector3(6.5, 2.0, 1.0))
	var err := ""
	if not environment.fog_enabled or environment.fog_mode != Environment.FOG_MODE_DEPTH:
		err = "turn on the Environment's Fog with Mode Depth"
	elif not environment.fog_light_color.is_equal_approx(environment.background_color):
		err = "the fog's Light Color should be the background's, 08050d, so things fade into it"
	elif not is_equal_approx(environment.fog_density, 1.0):
		err = "the fog's Density should be 1, so it reaches the background colour at Depth End"
	elif not is_equal_approx(environment.fog_depth_begin, 28.0) or not is_equal_approx(environment.fog_depth_end, 38.0):
		err = "the fog's Depth Begin and End should be 28 and 38"
	elif not (front < environment.fog_depth_begin and environment.fog_depth_begin < back \
			and back < environment.fog_depth_end):
		err = "the front wall (%.1f m away) should be clear of the fog and the back wall (%.1f m) in it" % [front, back]
	dungeon.free()
	return err


# Step 11: glow and depth of field ----------------------------------------------

const BLUR_SHADER := "res://shaders/depth_blur.gdshader"
const BLUR_SCRIPT := "res://scripts/depth_blur.gd"


# Compatibility draws a sprite no brighter than white, so the glow's
# threshold sits low enough for the flames' colours to pass.
func test_s11_glow_on_the_bright_parts() -> Variant:
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate()
	var environment := (dungeon.get_node("Environment") as WorldEnvironment).environment
	var err := ""
	if not environment.glow_enabled:
		err = "turn on the Environment's Glow"
	elif not is_equal_approx(environment.glow_hdr_threshold, 0.2) \
			or not is_equal_approx(environment.glow_intensity, 1.5):
		err = "set the Glow's Intensity to 1.5 and its HDR Threshold to 0.2, not %.2f and %.2f" % [
				environment.glow_intensity, environment.glow_hdr_threshold]
	dungeon.free()
	return err


func test_s11_depth_blur_covers_the_view() -> Variant:
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate()
	var blur := dungeon.get_node_or_null("Camera/DepthBlur") as MeshInstance3D
	var err := ""
	if blur == null:
		err = "the Camera needs a MeshInstance3D child named DepthBlur"
	elif not (blur.mesh is QuadMesh) or (blur.mesh as QuadMesh).size != Vector2(2, 2):
		err = "DepthBlur's Mesh is a QuadMesh of Size (2, 2), so its corners are the screen's"
	elif not (blur.material_override is ShaderMaterial) \
			or (blur.material_override as ShaderMaterial).shader == null \
			or (blur.material_override as ShaderMaterial).shader.resource_path != BLUR_SHADER:
		err = "DepthBlur's Material Override is a ShaderMaterial with shaders/depth_blur.gdshader"
	elif blur.material_override.render_priority != -1:
		err = "the blur's material needs Render Priority -1, so the sprites draw over it, sharp"
	elif blur.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
		err = "DepthBlur needs Cast Shadow Off"
	elif blur.get_script() == null or (blur.get_script() as Script).resource_path != BLUR_SCRIPT:
		err = "DepthBlur needs scripts/depth_blur.gd"
	elif blur.get(&"target") != dungeon.get_node("Hero"):
		err = "set DepthBlur's Target to Hero"
	dungeon.free()
	return err


func test_s11_blur_shader_has_its_settings() -> Variant:
	if not ResourceLoader.exists(BLUR_SHADER):
		return "make shaders/depth_blur.gdshader"
	var names: Array[String] = []
	for uniform: Dictionary in (load(BLUR_SHADER) as Shader).get_shader_uniform_list():
		names.append(String(uniform["name"]))
	for wanted: String in ["focus", "sharp", "ramp", "radius"]:
		if not wanted in names:
			return "depth_blur.gdshader has no uniform %s (it has %s); does it compile?" % [wanted, names]
	return ""


# The blur focuses on the hero, wherever they go.
func test_s11_blur_keeps_the_hero_in_focus() -> Variant:
	var dungeon := await _open_dungeon()
	var hero := dungeon.get_node("Hero") as Node3D
	var blur := dungeon.get_node_or_null("Camera/DepthBlur") as MeshInstance3D
	if blur == null or not (blur.material_override is ShaderMaterial):
		_close(dungeon)
		return "the Camera needs DepthBlur, with its ShaderMaterial"
	var material := blur.material_override as ShaderMaterial
	var err := ""
	for at: Vector3 in [Vector3(6.5, 0, 5.5), Vector3(6.5, 0, 1.8)]:
		hero.call(&"place", at, Vector3.BACK)
		await _wait_physics(3)
		await get_tree().process_frame
		var focus: Variant = material.get_shader_parameter(&"focus")
		if typeof(focus) != TYPE_VECTOR3 or (focus as Vector3).distance_to(hero.global_position) > 0.01:
			err = "the blur's focus was %s with the hero at %s" % [focus, hero.global_position]
			break
	_close(dungeon)
	return err


# Step 12: light through a doorway ----------------------------------------------

const CRYSTAL_SCENE := "res://scenes/crystal.tscn"


# Cool light from the open doorway in the north wall, the size of the
# opening, shining into the room. An area light shines along its -Z.
func test_s12_light_through_the_doorway() -> Variant:
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate() as Node3D
	# From step 22 the light is the north door's, in the room.
	var door := _moved(dungeon, "Room/North/Light", "DoorLight") as AreaLight3D
	var err := ""
	if door == null:
		err = "the Dungeon needs an AreaLight3D named DoorLight"
		dungeon.free()
		return err
	var place := door.transform
	if dungeon.get_node_or_null("Room/North") != null:
		place = (dungeon.get_node("Room/North") as Node3D).transform * door.transform
	if door.area_size != Vector2(1, 2) or place.origin.distance_to(Vector3(6.5, 1, 1)) > 0.01:
		err = "DoorLight is the doorway's size, Area > Size (1, 2), at (6.5, 1, 1)"
	elif not (-place.basis.z).is_equal_approx(Vector3.BACK):
		err = "DoorLight should shine into the room: Rotation (0, 180, 0)"
	elif not is_equal_approx(door.light_energy, 16.0) or not is_equal_approx(door.area_range, 3.0) \
			or door.light_color.b <= door.light_color.r:
		err = "DoorLight: Energy 16, Range 3, and a cool colour, 9eb8ff"
	dungeon.free()
	return err


func test_s12_crystal_scene() -> Variant:
	if not ResourceLoader.exists(CRYSTAL_SCENE):
		return "make scenes/crystal.tscn"
	var crystal := (load(CRYSTAL_SCENE) as PackedScene).instantiate()
	var picture := crystal.get_node_or_null("Picture") as Sprite3D
	var shadow := crystal.get_node_or_null("Shadow") as Sprite3D
	var shape := crystal.get_node_or_null("Shape") as CollisionShape3D
	var light := crystal.get_node_or_null("Light") as AreaLight3D
	var err := ""
	if not (crystal is StaticBody3D) or crystal.name != "Crystal":
		err = "crystal.tscn's root is a StaticBody3D named Crystal"
	elif shape == null or not (shape.shape is CylinderShape3D):
		err = "the Crystal needs a CollisionShape3D named Shape with a CylinderShape3D"
	elif shadow == null or shadow.region_rect != Rect2(64, 48, 64, 48):
		err = "the Crystal stands on a blob Shadow like the brazier's"
	elif picture == null or picture.texture == null \
			or picture.texture.resource_path.get_file() != "dungeon_props.png" \
			or picture.region_rect != Rect2(96, 128, 32, 32):
		err = "the Crystal's Picture shows dungeon_props.png, Region (96, 128, 32, 32)"
	elif picture.billboard != BaseMaterial3D.BILLBOARD_FIXED_Y or picture.offset != Vector2(0, 16) \
			or absf(picture.scale.y - 1.155) > 0.01 or picture.shaded \
			or picture.alpha_cut != SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS:
		err = "the Crystal's Picture stands like the brazier's flame: Y-Billboard, Offset (0, 16), Scale (1, 1.155, 1), Opaque Pre-Pass, not shaded"
	elif light == null or not (-light.transform.basis.z).is_equal_approx(Vector3.BACK) \
			or light.light_color.g <= light.light_color.r:
		err = "the Crystal needs an AreaLight3D named Light, cyan, shining forward: Rotation (0, 180, 0)"
	crystal.free()
	return err


func test_s12_dungeon_has_a_crystal() -> Variant:
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate() as Node3D
	var crystal := _moved(dungeon, "Room/CrystalWest", "CrystalWest") as Node3D
	var err := ""
	if crystal == null or crystal.scene_file_path != CRYSTAL_SCENE:
		err = "the hall needs a crystal.tscn named CrystalWest"
	elif crystal.position.distance_to(Vector3(2, 0, 1.8)) > 0.01:
		err = "CrystalWest stands at (2, 0, 1.8), in the north-west corner"
	dungeon.free()
	return err


# The crystal's body stops the hero as a brazier's does: walking up from the
# middle of the room into it, the hero (radius 0.3) halts against its
# cylinder (radius 0.4) at about z 2.5.
func test_s12_crystal_stops_the_hero() -> Variant:
	var dungeon := await _open_dungeon()
	var hero := dungeon.get_node("Hero") as Node3D
	hero.call(&"place", Vector3(2, 0, 4), Vector3.FORWARD)
	await _wait_physics(5)
	await _hold([&"move_up"], 90)
	var at := hero.position
	_close(dungeon)
	if absf(at.z - 2.5) > 0.06:
		return "walking up into the crystal stopped the hero at z %.2f, expected about 2.5" % at.z
	return ""


# Step 13: pixels that hold still ---------------------------------------------

const CAMERA_SCRIPT := "res://scripts/follow_camera.gd"
# Where step 5 put the camera: 30 m from the room's middle, looking 30° down.
const CAMERA_HOME := Vector3(6.5, 15, 30.481)


# The camera carries the follow script, aimed at the hero, with the lesson's
# settings; with the hero at the room's middle, `jump()` puts it where step 5
# did.
func test_s13_camera_has_the_follow_script() -> Variant:
	var dungeon := await _open_dungeon()
	var camera := dungeon.get_node("Camera") as Camera3D
	var err := ""
	if camera.get_script() == null or (camera.get_script() as Script).resource_path != CAMERA_SCRIPT:
		err = "attach scripts/follow_camera.gd to the Dungeon's Camera"
	elif camera.get(&"target") != dungeon.get_node("Hero"):
		err = "the Camera's Target should be the Hero"
	elif camera.get(&"centre") != Vector3(6.5, 0, 4.5) or camera.get(&"reach") != Vector2(1.5, 1) \
			or not is_equal_approx(float(camera.get(&"speed")), 4.0):
		err = "the Camera needs Centre (6.5, 0, 4.5), Reach (1.5, 1) and Speed 4"
	else:
		(dungeon.get_node("Hero") as Node3D).call(&"place", Vector3(6.5, 0, 4.5), Vector3.BACK)
		camera.call(&"jump")
		if camera.position.distance_to(CAMERA_HOME) > 0.001:
			err = "with the hero at the room's middle the camera should be at %s, not %s" % [CAMERA_HOME, camera.position]
	_close(dungeon)
	return err


# With the hero by the west wall, the camera drifts after them, at most Reach
# from the middle, keeps its angle, and only ever slides across its own view:
# a whole number of texels along its X and Y, nothing along its Z.
func test_s13_camera_moves_in_whole_texels() -> Variant:
	var dungeon := await _open_dungeon()
	var hero := dungeon.get_node("Hero") as Node3D
	var camera := dungeon.get_node("Camera") as Camera3D
	var angle := camera.basis
	# One pixel of the 180-row 3D picture, 30 m away, with a 20° field of view.
	var texel := 2.0 * 30.0 * tan(deg_to_rad(camera.fov) / 2.0) / 180.0
	hero.call(&"place", Vector3(2.5, 0, 6.5), Vector3.LEFT)
	var err := ""
	var move := Vector3.ZERO
	for i in 120:
		await get_tree().process_frame
		move = camera.position - CAMERA_HOME
		var steps := Vector3(angle.x.dot(move), angle.y.dot(move), angle.z.dot(move)) / texel
		if absf(steps.z) > 0.001 or absf(steps.x - roundf(steps.x)) > 0.001 \
				or absf(steps.y - roundf(steps.y)) > 0.001:
			err = "the camera moved %s texels along its own X, Y and Z: whole texels across, none along Z" % steps
			break
	if err == "" and not camera.basis.is_equal_approx(angle):
		err = "the camera turned; it should keep its 30° angle"
	elif err == "" and (absf(move.x + 1.5) > texel or absf(move.z) < 0.01):
		err = "with the hero by the west wall the camera should end 1.5 m west, not %.2f m" % move.x
	_close(dungeon)
	return err


# Continue puts the hero back where they were, and the camera is looking at
# them on the first frame, without gliding there.
func test_s13_camera_starts_on_a_loaded_spot() -> Variant:
	get_tree().root.get_node("Saves").call(&"new_run", 1)
	get_tree().root.get_node("Game").call(&"set_spot", Vector3(11.5, 0, 2.5), Vector3.FORWARD)
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate() as Node3D
	add_child(dungeon)
	var camera := dungeon.get_node("Camera") as Camera3D
	var x := camera.position.x - CAMERA_HOME.x
	_close(dungeon)
	if absf(x - 1.5) > 0.06:
		return "on a loaded spot by the east wall the camera should start 1.5 m east, not %.2f m" % x
	return ""


func _open_dungeon() -> Node3D:
	get_tree().root.get_node("Saves").call(&"new_run", 1)
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate() as Node3D
	add_child(dungeon)
	await _wait_physics(2)
	return dungeon


func _wait_physics(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


# Holds actions down for a number of physics frames, then lets them go.
func _hold(actions: Array[StringName], frames: int) -> void:
	for action in actions:
		Input.action_press(action)
	await _wait_physics(frames)
	for action in actions:
		Input.action_release(action)
	await get_tree().physics_frame


func _close(node: Node) -> void:
	if is_instance_valid(node):
		if get_tree().current_scene == node:
			get_tree().current_scene = null
		node.free()


# A node that step 22 moved into the room: its path from then on, or its
# path in the dungeon before.
func _moved(dungeon: Node, in_room: String, before: String) -> Node:
	var node := dungeon.get_node_or_null(in_room)
	return node if node != null else dungeon.get_node_or_null(before)
