# SPDX-License-Identifier: MIT
# Tests for Part 2 (steps 8 to 19): the effects.
# They reach the game only through paths, node names and dynamic calls, so this
# file loads in the project as it stands after any step. What a shader looks
# like can't be tested without a screen: these tests check that the game's own
# code sets each uniform.
extends Node

const GARDEN_SCENE := "res://scenes/garden.tscn"
const SPIRIT_SCENE := "res://scenes/spirit.tscn"
const SPIRIT_SHADER := "res://shaders/spirit.gdshader"
const TEST_SAVES := "user://test_saves"


func _wait_physics(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


# Waits in real time, as tweens do: frames can run faster (godot --fixed-fps).
func _wait_seconds(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


# The garden in the tree, two physics frames later, when its bodies exist.
# It opens on a new hunt, unless keep_state leaves the save data as it is.
func _open_garden(keep_state := false) -> Node2D:
	if not keep_state:
		var saves := get_tree().root.get_node("Saves")
		saves.set(&"state", (saves.get(&"defaults") as Dictionary).duplicate(true))
	var garden := (load(GARDEN_SCENE) as PackedScene).instantiate() as Node2D
	add_child(garden)
	await _wait_physics(2)
	return garden


# Frees a garden, and lets the game run again if an end screen had paused it.
func _close(garden: Node) -> void:
	garden.free()
	get_tree().paused = false


# A spirit's sprite.
func _sprite(spirit: Node) -> AnimatedSprite2D:
	return spirit.get_node("Sprite") as AnimatedSprite2D


# The value a spirit's shader has for a uniform: its own value if the uniform
# is an instance uniform (step 10 on), otherwise its material's.
func _uniform(spirit: Node, uniform: StringName) -> float:
	var sprite := _sprite(spirit)
	var own: Variant = sprite.get_instance_shader_parameter(uniform)
	if own != null:
		return float(own)
	var shared: Variant = (sprite.material as ShaderMaterial).get_shader_parameter(uniform)
	return float(shared) if shared != null else 0.0


# The shader's source with its includes written out in place.
func _shader_code(path: String) -> String:
	var shader := load(path) as Shader
	if shader == null:
		return ""
	var code := shader.code
	var include := RegEx.create_from_string("#include \"([^\"]+)\"")
	for found in include.search_all(code):
		var part := load(found.get_string(1)) as ShaderInclude
		code = code.replace(found.get_string(0), part.code if part != null else "")
	return code


# Step 8: a first shader: flash --------------------------------------------

func test_s08_spirit_shader_has_a_flash_uniform() -> Variant:
	var code := _shader_code(SPIRIT_SHADER)
	if code == "":
		return "%s is missing" % SPIRIT_SHADER
	if not code.contains("shader_type canvas_item"):
		return "spirit.gdshader must start with shader_type canvas_item;"
	var declared := RegEx.create_from_string("uniform\\s+float\\s+flash\\b")
	if declared.search(code) == null:
		return "spirit.gdshader needs a float uniform named flash"
	return ""


func test_s08_spirit_scene() -> Variant:
	var scene := load(SPIRIT_SCENE) as PackedScene
	if scene == null:
		return "%s is missing" % SPIRIT_SCENE
	var spirit := scene.instantiate()
	var sprite := spirit.get_node_or_null("Sprite") as AnimatedSprite2D
	var shape := spirit.get_node_or_null("Shape") as CollisionShape2D
	var err := ""
	if not (spirit is Area2D):
		err = "the spirit's root is a %s, expected an Area2D" % spirit.get_class()
	elif sprite == null or sprite.sprite_frames == null or not sprite.sprite_frames.has_animation(&"drift"):
		err = "Spirit > Sprite must be an AnimatedSprite2D with a spirit's SpriteFrames"
	elif not (sprite.material is ShaderMaterial) \
			or (sprite.material as ShaderMaterial).shader == null \
			or (sprite.material as ShaderMaterial).shader.resource_path != SPIRIT_SHADER:
		err = "Spirit > Sprite's Material must be a ShaderMaterial with shaders/spirit.gdshader"
	elif shape == null or not (shape.shape is CircleShape2D):
		err = "Spirit > Shape must hold a CircleShape2D"
	elif spirit.get_node_or_null("Shadow") as Sprite2D == null:
		err = "Spirit needs a Shadow sprite"
	spirit.free()
	return err


# flash() sets the uniform to 1 and a tween takes it back to 0.
func test_s08_flash_goes_to_one_and_fades() -> Variant:
	var spirit := (load(SPIRIT_SCENE) as PackedScene).instantiate()
	add_child(spirit)
	await get_tree().process_frame
	var before := _uniform(spirit, &"flash")
	spirit.call(&"flash")
	var at_once := _uniform(spirit, &"flash")
	await _wait_seconds(0.15)
	var halfway := _uniform(spirit, &"flash")
	await _wait_seconds(0.35)
	var after := _uniform(spirit, &"flash")
	spirit.free()
	if before != 0.0:
		return "flash starts at %.2f, expected 0" % before
	if at_once < 0.9:
		return "flash() left the uniform at %.2f, expected 1" % at_once
	if halfway <= 0.05 or halfway >= 0.95:
		return "0.15 s after flash() the uniform is %.2f, expected it part of the way down" % halfway
	if after > 0.01:
		return "0.5 s after flash() the uniform is %.2f, expected 0" % after
	return ""


# Step 8 only: the lantern-bearer's touch flashes the spirit. Step 9 gives the
# job to the zap.
func test_s08_s08_touch_flashes_the_spirit() -> Variant:
	var garden := await _open_garden()
	var spirit := garden.get_node_or_null("Field/Actors/Spirit") as Area2D
	if spirit == null:
		garden.free()
		return "Field > Actors needs a spirit, named Spirit"
	var bearer := garden.get_node("Field/Actors/Bearer") as Node2D
	bearer.position = spirit.position + Vector2(0, 2)
	await _wait_physics(4)
	var flash := _uniform(spirit, &"flash")
	garden.free()
	if flash < 0.5:
		return "with the lantern-bearer on the spirit its flash is %.2f, expected near 1" % flash
	return ""


# Step 9: spirits and the zap ----------------------------------------------

# Presses and lets go of an action, as a tap of the key does. Godot hands
# input to the game once per drawn frame, and a slow frame can hold several
# physics frames, so the tap waits for drawn frames as well.
func _tap(action: StringName) -> void:
	var press := InputEventAction.new()
	press.action = action
	press.pressed = true
	Input.parse_input_event(press)
	await get_tree().process_frame
	await get_tree().process_frame
	await _wait_physics(2)
	var release := InputEventAction.new()
	release.action = action
	release.pressed = false
	Input.parse_input_event(release)
	await get_tree().process_frame
	await get_tree().process_frame
	await _wait_physics(1)


# The garden with every spirit taken out, and the lantern-bearer at `at`.
func _empty_garden(at: Vector2) -> Node2D:
	var garden := await _open_garden()
	for spirit in _spirits(garden):
		spirit.free()
	(garden.get_node("Field/Actors/Bearer") as Node2D).position = at
	return garden


# The garden's spirits, hidden ones too, in the order they were added.
func _spirits(garden: Node) -> Array[Area2D]:
	var spirits: Array[Area2D] = []
	for child in garden.get_node("Field/Actors").get_children():
		if child.scene_file_path == SPIRIT_SCENE:
			spirits.append(child as Area2D)
	return spirits


# A new spirit among the garden's actors.
func _add_spirit(garden: Node, at: Vector2, zaps := 1) -> Area2D:
	var spirit := (load(SPIRIT_SCENE) as PackedScene).instantiate() as Area2D
	spirit.set(&"zaps", zaps)
	spirit.position = at
	garden.get_node("Field/Actors").add_child(spirit)
	return spirit


func test_s09_spirits_are_in_the_spirits_group() -> Variant:
	var garden := await _open_garden()
	var count := 0
	for spirit in get_tree().get_nodes_in_group(&"spirits"):
		if garden.is_ancestor_of(spirit) and spirit.scene_file_path == SPIRIT_SCENE:
			count += 1
	garden.free()
	if count < 3:
		return "the garden has %d spirits in the spirits group, expected at least 3" % count
	return ""


func test_s09_spirits_drift_round_their_home() -> Variant:
	var garden := await _empty_garden(Vector2(160, 120))
	var spirit := _add_spirit(garden, Vector2(240, 90))
	var furthest := 0.0
	var moved := false
	for i in 240:
		await get_tree().physics_frame
		var offset := spirit.position - Vector2(240, 90)
		furthest = maxf(furthest, maxf(absf(offset.x) - 20.0, absf(offset.y) - 10.0))
		moved = moved or offset.length() > 3.0
	garden.free()
	if not moved:
		return "in four seconds the spirit never moved 3 px from where it started"
	if furthest > 0.5:
		return "the spirit drifted %.1f px outside its range of 20 by 10 px" % furthest
	return ""


func test_s09_zap_hits_the_nearest_spirit_in_reach() -> Variant:
	var garden := await _empty_garden(Vector2(200, 100))
	var near := _add_spirit(garden, Vector2(230, 100), 2)
	var far := _add_spirit(garden, Vector2(250, 100), 2)
	var beyond := _add_spirit(garden, Vector2(60, 40), 2)
	await _wait_physics(2)
	await _tap(&"zap")
	var flashes: Array[float] = [_uniform(near, &"flash"), _uniform(far, &"flash"), _uniform(beyond, &"flash")]
	var left: Array = [near.get(&"_zaps_left"), far.get(&"_zaps_left"), beyond.get(&"_zaps_left")]
	garden.free()
	if left != [1, 2, 2]:
		return "after one zap the spirits have %s zaps left, expected [1, 2, 2]: only the nearest is hit" % [left]
	if flashes[0] < 0.5:
		return "the spirit that was hit has flash %.2f, expected near 1" % flashes[0]
	return ""


func test_s09_zap_out_of_reach_hits_nothing() -> Variant:
	var garden := await _empty_garden(Vector2(200, 100))
	var spirit := _add_spirit(garden, Vector2(290, 100))
	await _wait_physics(2)
	await _tap(&"zap")
	var left: int = spirit.get(&"_zaps_left")
	garden.free()
	if left != 1:
		return "a spirit 90 px away was hit, but the zap reaches 72 px"
	return ""


func test_s09_last_zap_defeats_the_spirit() -> Variant:
	var garden := await _empty_garden(Vector2(200, 100))
	var spirit := _add_spirit(garden, Vector2(230, 100), 2)
	var defeats: Array[Node] = []
	spirit.connect(&"defeated", func(which: Node) -> void: defeats.append(which))
	await _wait_physics(2)
	await _tap(&"zap")
	var after_one := defeats.size()
	var active_after_one: bool = spirit.call(&"is_active")
	await _wait_seconds(0.4)
	await _tap(&"zap")
	var after_two := defeats.size()
	var in_group := spirit.is_in_group(&"spirits")
	await _wait_seconds(1.5)
	var gone := not is_instance_valid(spirit)
	garden.free()
	if after_one != 0 or not active_after_one:
		return "a spirit with 2 zaps was defeated by the first"
	if after_two != 1:
		return "the second zap sent defeated %d times, expected once" % after_two
	if in_group:
		return "a defeated spirit is still in the spirits group, so the next zap would aim at it"
	if not gone:
		return "a defeated spirit is still in the scene 1.5 s later"
	return ""


func test_s09_zap_roots_the_bearer_and_plays_its_animation() -> Variant:
	var garden := await _empty_garden(Vector2(200, 100))
	var bearer := garden.get_node("Field/Actors/Bearer") as CharacterBody2D
	var body := bearer.get_node("Body") as AnimatedSprite2D
	_add_spirit(garden, Vector2(240, 100), 3)
	await _wait_physics(2)
	Input.action_press(&"move_down")
	await _wait_physics(3)
	var start := bearer.position
	await _tap(&"zap")
	var animation := String(body.animation)
	await _wait_physics(6)
	var moved := bearer.position.distance_to(start)
	await _wait_seconds(0.4)
	await _wait_physics(6)
	var walked_on := bearer.position.distance_to(start)
	Input.action_release(&"move_down")
	garden.free()
	if animation != "zap_right":
		return "zapping a spirit to the right plays %s, expected zap_right" % animation
	if moved > 4.0:
		return "the lantern-bearer walked %.1f px during the zap, expected them to stand still" % moved
	if walked_on < 4.0:
		return "the lantern-bearer didn't walk on after the zap"
	return ""


func test_s09_zap_draws_a_bolt_that_frees_itself() -> Variant:
	var garden := await _empty_garden(Vector2(200, 100))
	_add_spirit(garden, Vector2(240, 100), 3)
	await _wait_physics(2)
	await _tap(&"zap")
	var bolts: Array[Node2D] = []
	for child in garden.get_node("Field/Actors").get_children():
		if child.scene_file_path == "res://scenes/bolt.tscn":
			bolts.append(child as Node2D)
	var err := ""
	if bolts.size() != 1:
		err = "a zap that hits made %d bolts, expected 1" % bolts.size()
	elif absf(bolts[0].scale.x - Vector2(200, 78).distance_to(Vector2(240, 88)) / 28.0) > 0.25:
		err = "the bolt's X scale is %.2f, expected its 28 px stretched from the lantern to the spirit" % bolts[0].scale.x
	else:
		await _wait_seconds(0.5)
		if is_instance_valid(bolts[0]):
			err = "the bolt is still there half a second later"
	garden.free()
	return err


# Step 10: one spirit, not all of them -------------------------------------

func test_s10_flash_is_an_instance_uniform() -> Variant:
	var code := _shader_code(SPIRIT_SHADER)
	if not code.contains("instance uniform float flash"):
		return "spirit.gdshader must declare flash as: instance uniform float flash"
	return ""


# Two spirits share one material, and each still has its own flash.
func test_s10_flashing_one_spirit_leaves_the_others() -> Variant:
	var garden := await _empty_garden(Vector2(200, 100))
	var first := _add_spirit(garden, Vector2(230, 100), 2)
	var second := _add_spirit(garden, Vector2(250, 100), 2)
	await _wait_physics(2)
	var shared := _sprite(first).material == _sprite(second).material
	first.call(&"flash")
	await get_tree().process_frame
	var flashes: Array[float] = [_uniform(first, &"flash"), _uniform(second, &"flash")]
	garden.free()
	if not shared:
		return "each spirit has a material of its own; with an instance uniform they can share one"
	if flashes[0] < 0.5 or flashes[1] > 0.01:
		return "after flashing one spirit the two have flash %.2f and %.2f, expected about 1 and 0" % flashes
	return ""


# Step 11: target outline --------------------------------------------------

func test_s11_shader_has_the_outline_uniforms() -> Variant:
	var code := _shader_code(SPIRIT_SHADER)
	if not code.contains("instance uniform float outline_on"):
		return "spirit.gdshader must declare: instance uniform float outline_on"
	if not code.contains("uniform vec4 outline_color : source_color"):
		return "spirit.gdshader must declare: uniform vec4 outline_color : source_color"
	if not code.contains("TEXTURE_PIXEL_SIZE"):
		return "the outline must look one pixel to each side, with TEXTURE_PIXEL_SIZE"
	return ""


# The spirits' outline_on values, as 0 or 1.
func _outlines(spirits: Array[Area2D]) -> Array[int]:
	var outlines: Array[int] = []
	for spirit in spirits:
		outlines.append(roundi(_uniform(spirit, &"outline_on")))
	return outlines


func test_s11_nearest_spirit_in_reach_is_outlined() -> Variant:
	var garden := await _empty_garden(Vector2(200, 100))
	var spirits: Array[Area2D] = [
		_add_spirit(garden, Vector2(250, 100), 3), _add_spirit(garden, Vector2(230, 100), 3),
		_add_spirit(garden, Vector2(60, 40), 3),
	]
	await _wait_physics(3)
	var outlines := _outlines(spirits)
	var target: Variant = garden.get_node("Field/Actors/Bearer").get(&"target")
	garden.free()
	if outlines != [0, 1, 0]:
		return "the spirits' outline_on values are %s, expected [0, 1, 0]: only the nearest in reach" % [outlines]
	if target != spirits[1]:
		return "Bearer.target isn't the nearest spirit in reach"
	return ""


func test_s11_target_is_kept_until_out_of_reach() -> Variant:
	var garden := await _empty_garden(Vector2(200, 100))
	var bearer := garden.get_node("Field/Actors/Bearer") as Node2D
	var spirits: Array[Area2D] = [_add_spirit(garden, Vector2(230, 100), 3), _add_spirit(garden, Vector2(170, 100), 3)]
	# The first is nearer by 10 px.
	bearer.position = Vector2(205, 100)
	await _wait_physics(3)
	var at_first := _outlines(spirits)
	# Now the second is nearer, but the first is still in reach.
	bearer.position = Vector2(190, 100)
	await _wait_physics(3)
	var kept := _outlines(spirits)
	# Now the first is out of reach.
	bearer.position = Vector2(150, 100)
	await _wait_physics(3)
	var moved_on := _outlines(spirits)
	# And now both are.
	bearer.position = Vector2(60, 40)
	await _wait_physics(3)
	var none := _outlines(spirits)
	garden.free()
	if at_first != [1, 0] or kept != [1, 0]:
		return "the target changed while it was still in reach (outlines %s, then %s)" % [at_first, kept]
	if moved_on != [0, 1]:
		return "with the target out of reach the outlines are %s, expected [0, 1]" % [moved_on]
	if none != [0, 0]:
		return "with no spirit in reach the outlines are %s, expected [0, 0]" % [none]
	return ""


func test_s11_next_target_cycles_and_zap_hits_the_target() -> Variant:
	var garden := await _empty_garden(Vector2(200, 100))
	var spirits: Array[Area2D] = [_add_spirit(garden, Vector2(230, 100), 3), _add_spirit(garden, Vector2(160, 100), 3)]
	await _wait_physics(3)
	await _tap(&"next_target")
	var second := _outlines(spirits)
	await _tap(&"zap")
	var left: Array = [spirits[0].get(&"_zaps_left"), spirits[1].get(&"_zaps_left")]
	await _wait_seconds(0.4)
	await _tap(&"next_target")
	var first := _outlines(spirits)
	garden.free()
	if second != [0, 1]:
		return "after next_target the outlines are %s, expected [0, 1]" % [second]
	if left != [3, 2]:
		return "the zap left the spirits with %s zaps, expected [3, 2]: it hits the target, not the nearest" % [left]
	if first != [1, 0]:
		return "a second next_target gave outlines %s, expected [1, 0]: back to the first" % [first]
	return ""


func test_s11_defeating_the_target_moves_on() -> Variant:
	var garden := await _empty_garden(Vector2(200, 100))
	var spirits: Array[Area2D] = [_add_spirit(garden, Vector2(230, 100), 1), _add_spirit(garden, Vector2(160, 100), 3)]
	await _wait_physics(3)
	await _tap(&"zap")
	await _wait_physics(3)
	var outline := roundi(_uniform(spirits[1], &"outline_on"))
	garden.free()
	if outline != 1:
		return "after the target was defeated the other spirit in reach has outline_on %d, expected 1" % outline
	return ""


# Step 12: dissolve with noise ---------------------------------------------

const NOISE := "res://shaders/dissolve_noise.tres"
const WISP_SCENE := "res://scenes/wisp.tscn"


func test_s12_shader_has_the_dissolve_uniforms() -> Variant:
	var code := _shader_code(SPIRIT_SHADER)
	if not code.contains("instance uniform float dissolve"):
		return "spirit.gdshader must declare: instance uniform float dissolve"
	if not code.contains("uniform sampler2D noise"):
		return "spirit.gdshader must declare: uniform sampler2D noise"
	if not code.contains("uniform vec4 edge_color : source_color"):
		return "spirit.gdshader must declare: uniform vec4 edge_color : source_color"
	return ""


func test_s12_noise_texture_is_set_on_the_material() -> Variant:
	var noise := load(NOISE) as NoiseTexture2D
	if noise == null:
		return "%s is missing, or isn't a NoiseTexture2D" % NOISE
	if noise.width != 64 or noise.height != 64 or not noise.seamless:
		return "the noise is %d x %d with Seamless %s, expected 64 x 64 with Seamless on" % [
				noise.width, noise.height, noise.seamless]
	if not (noise.noise is FastNoiseLite):
		return "the noise texture needs a FastNoiseLite in Noise"
	var spirit := (load(SPIRIT_SCENE) as PackedScene).instantiate()
	var set_noise: Variant = (_sprite(spirit).material as ShaderMaterial).get_shader_parameter(&"noise")
	spirit.free()
	if set_noise != noise:
		return "the spirit's material must have dissolve_noise.tres as its Noise shader parameter"
	return ""


func test_s12_defeat_dissolves_and_leaves_a_wisp() -> Variant:
	var garden := await _empty_garden(Vector2(200, 100))
	var spirit := _add_spirit(garden, Vector2(240, 100), 1)
	await _wait_physics(3)
	var before := _uniform(spirit, &"dissolve")
	await _tap(&"zap")
	await _wait_seconds(0.3)
	var halfway := _uniform(spirit, &"dissolve") if is_instance_valid(spirit) else -1.0
	var place := spirit.position if is_instance_valid(spirit) else Vector2.ZERO
	await _wait_seconds(0.6)
	var gone := not is_instance_valid(spirit)
	var wisps: Array[Node2D] = []
	for child in garden.get_node("Field/Actors").get_children():
		if child.scene_file_path == WISP_SCENE:
			wisps.append(child as Node2D)
	var err := ""
	if before != 0.0:
		err = "dissolve starts at %.2f, expected 0" % before
	elif halfway < 0.2 or halfway > 0.8:
		err = "0.3 s after the last zap dissolve is %.2f, expected it about half way to 1" % halfway
	elif not gone:
		err = "the spirit is still there 0.9 s after its last zap"
	elif wisps.size() != 1 or wisps[0].position.distance_to(place) > 1.0:
		err = "expected one wisp where the spirit dissolved, found %d" % wisps.size()
	garden.free()
	return err


func test_s12_walking_into_a_wisp_collects_it() -> Variant:
	var garden := await _empty_garden(Vector2(200, 100))
	var wisp := (load(WISP_SCENE) as PackedScene).instantiate() as Area2D
	wisp.position = Vector2(230, 100)
	garden.get_node("Field/Actors").add_child(wisp)
	var collections: Array[Node] = []
	wisp.connect(&"collected", func(which: Node) -> void: collections.append(which))
	await _wait_physics(3)
	var early := collections.size()
	Input.action_press(&"move_right")
	await _wait_physics(40)
	Input.action_release(&"move_right")
	var count := collections.size()
	var hidden := is_instance_valid(wisp) and not wisp.visible
	await _wait_seconds(0.6)
	var gone := not is_instance_valid(wisp)
	garden.free()
	if early != 0:
		return "the wisp was collected from 30 px away"
	if count != 1:
		return "walking into the wisp sent collected %d times, expected once" % count
	if not hidden and not gone:
		return "a collected wisp is still showing"
	if not gone:
		return "a collected wisp is still in the scene 0.6 s later"
	return ""


# Step 13: three effects, one material -------------------------------------

func test_s13_each_effect_is_an_include() -> Variant:
	var shader := load(SPIRIT_SHADER) as Shader
	var functions: Dictionary[String, String] = {
		"flash": "flash_color", "outline": "on_outline", "dissolve": "dissolve_color",
	}
	for effect in functions:
		var path := "res://shaders/%s.gdshaderinc" % effect
		var include := load(path) as ShaderInclude
		if include == null:
			return "%s is missing, or isn't a shader include" % path
		if not include.code.contains(functions[effect] + "("):
			return "%s must define the function %s" % [path, functions[effect]]
		if not shader.code.contains("#include \"%s\"" % path):
			return "spirit.gdshader must have the line: #include \"%s\"" % path
		if not shader.code.contains(functions[effect] + "("):
			return "spirit.gdshader's fragment() must call %s" % functions[effect]
	return ""


func test_s13_outline_corners_are_behind_an_ifdef() -> Variant:
	var include := load("res://shaders/outline.gdshaderinc") as ShaderInclude
	if include == null:
		return "shaders/outline.gdshaderinc is missing"
	if not include.code.contains("#ifdef OUTLINE_CORNERS") or not include.code.contains("#endif"):
		return "outline.gdshaderinc must choose its number of neighbours with #ifdef OUTLINE_CORNERS ... #endif"
	return ""


# Step 14: scrolling water -------------------------------------------------

const WATER_SHADER := "res://shaders/water.gdshader"


func test_s14_water_shader_scrolls_with_time() -> Variant:
	var code := _shader_code(WATER_SHADER)
	if code == "":
		return "%s is missing" % WATER_SHADER
	for needed: String in ["uniform vec2 speed", "uniform float strength", "uniform sampler2D noise", "TIME", "void vertex()"]:
		if not code.contains(needed):
			return "water.gdshader has no '%s'" % needed
	return ""


func test_s14_water_layer_wears_the_shader() -> Variant:
	var garden := (load(GARDEN_SCENE) as PackedScene).instantiate()
	var water := garden.get_node("Field/Water") as TileMapLayer
	var material := water.material as ShaderMaterial
	var err := ""
	if material == null or material.shader == null or material.shader.resource_path != WATER_SHADER:
		err = "Field > Water's Material must be a ShaderMaterial with shaders/water.gdshader"
	elif water.texture_repeat != CanvasItem.TEXTURE_REPEAT_ENABLED:
		err = "Field > Water's Texture > Repeat must be Enabled, or the sliding picture runs out at the tile's edge"
	else:
		var noise := material.get_shader_parameter(&"noise") as NoiseTexture2D
		if noise == null or not noise.seamless:
			err = "the water material's Noise must be a NoiseTexture2D with Seamless on"
		elif noise.resource_path != "res://shaders/water_noise.tres":
			err = "the water material's Noise must be shaders/water_noise.tres"
		elif float(material.get_shader_parameter(&"strength")) <= 0.0:
			err = "the water material's Strength is 0: the noise bends nothing"
	garden.free()
	return err


# With padding on, Godot draws tiles from a copy of the sheet with a margin
# round each tile, and the shader's UV no longer runs from 0 to 1 over a tile.
func test_s14_water_tile_has_no_texture_padding() -> Variant:
	var tiles := load("res://scenes/garden_tiles.tres") as TileSet
	for i in tiles.get_source_count():
		var source := tiles.get_source(tiles.get_source_id(i)) as TileSetAtlasSource
		if source != null and source.texture.resource_path.get_file() == "garden_water.png":
			if source.use_texture_padding:
				return "garden_water's Use Texture Padding is on: switch it off in the TileSet panel's Setup"
			return ""
	return "the TileSet has no garden_water source"


# Step 15: wind in the reeds -----------------------------------------------

const SWAY_SHADER := "res://shaders/sway.gdshader"
const SWAY_MATERIAL := "res://shaders/sway_material.tres"
const REEDS_SCENE := "res://scenes/reeds.tscn"


func test_s15_sway_shader_moves_vertices() -> Variant:
	var code := _shader_code(SWAY_SHADER)
	if code == "":
		return "%s is missing" % SWAY_SHADER
	for needed: String in ["uniform float amount", "void vertex()", "VERTEX", "TIME", "UV.y"]:
		if not code.contains(needed):
			return "sway.gdshader has no '%s'" % needed
	if code.contains("void fragment()"):
		return "sway.gdshader needs no fragment(): it moves the sprite's corners, not its colours"
	return ""


func test_s15_reeds_share_the_sway_material() -> Variant:
	var material := load(SWAY_MATERIAL) as ShaderMaterial
	if material == null or material.shader == null or material.shader.resource_path != SWAY_SHADER:
		return "%s must be a ShaderMaterial with shaders/sway.gdshader" % SWAY_MATERIAL
	var garden := (load(GARDEN_SCENE) as PackedScene).instantiate()
	var count := 0
	var err := ""
	for child in garden.get_node("Field/Actors").get_children():
		if child.scene_file_path != REEDS_SCENE:
			continue
		count += 1
		var reeds := child as Sprite2D
		if reeds == null or reeds.material != material:
			err = "%s must be a Sprite2D whose Material is shaders/sway_material.tres" % child.name
		elif reeds.region_rect != Rect2(0, 0, 48, 48) or reeds.offset != Vector2(0, -16):
			err = "%s must show region (0, 0, 48, 48) of the props sheet with Offset (0, -16)" % child.name
	if err == "" and count < 5:
		err = "the garden has %d clumps of reeds, expected 5" % count
	if err == "" and garden.get(&"sway") != material:
		err = "Garden's Sway must be shaders/sway_material.tres"
	garden.free()
	return err


func test_s15_a_gust_raises_the_sway_and_lets_it_fall() -> Variant:
	var material := load(SWAY_MATERIAL) as ShaderMaterial
	var garden := await _open_garden()
	var calm := float(material.get_shader_parameter(&"amount"))
	var highest := calm
	# One gust comes every four seconds.
	for i in 45:
		await _wait_seconds(0.1)
		highest = maxf(highest, float(material.get_shader_parameter(&"amount")))
	var after := float(material.get_shader_parameter(&"amount"))
	garden.free()
	if absf(calm - 1.0) > 0.01:
		return "the reeds' amount starts at %.2f, expected 1" % calm
	if highest < 2.9:
		return "in 4.5 s the reeds' amount only reached %.2f, expected a gust up to 3" % highest
	if after > 1.6:
		return "after the gust the reeds' amount is still %.2f, expected it back near 1" % after
	return ""


# Step 16: the lantern's glow ----------------------------------------------

const GLOW_SHADER := "res://shaders/glow.gdshader"
const METER_SHADER := "res://shaders/meter.gdshader"


func test_s16_glow_shader_blends_additively() -> Variant:
	var code := _shader_code(GLOW_SHADER)
	if code == "":
		return "%s is missing" % GLOW_SHADER
	for needed: String in ["render_mode blend_add", "uniform vec4 tint : source_color", "uniform float strength", "TIME"]:
		if not code.contains(needed):
			return "glow.gdshader has no '%s'" % needed
	return ""


# The Glow sprite under a node, or an error message.
func _glow_material(owner_node: Node, what: String) -> Variant:
	var glow := owner_node.get_node_or_null("Glow") as Sprite2D
	if glow == null or not (glow.texture is GradientTexture2D):
		return "%s needs a Glow sprite whose texture is the GradientTexture2D shaders/glow_gradient.tres" % what
	var material := glow.material as ShaderMaterial
	if material == null or material.shader == null or material.shader.resource_path != GLOW_SHADER:
		return "%s > Glow's Material must be a ShaderMaterial with shaders/glow.gdshader" % what
	return material


func test_s16_lantern_glow_follows_the_light() -> Variant:
	var saved := _fresh_hunt()
	var bearer := (load("res://scenes/bearer.tscn") as PackedScene).instantiate()
	add_child(bearer)
	var material: Variant = _glow_material(bearer, "Bearer")
	var err := ""
	if material is String:
		err = material
	else:
		var full := float((material as ShaderMaterial).get_shader_parameter(&"strength"))
		bearer.call(&"show_light", 2, 5)
		var low := float((material as ShaderMaterial).get_shader_parameter(&"strength"))
		if not is_equal_approx(full, 1.0) or not is_equal_approx(low, 0.4):
			err = "the glow's strength is %.2f with a full lantern and %.2f after show_light(2, 5); expected 1 and 0.4" % [full, low]
	bearer.free()
	_restore_saves(saved)
	return err


func test_s16_wisps_glow_too() -> Variant:
	var wisp := (load(WISP_SCENE) as PackedScene).instantiate()
	var material: Variant = _glow_material(wisp, "Wisp")
	wisp.free()
	return material if material is String else ""


func test_s16_hud_meter_follows_progress() -> Variant:
	var code := _shader_code(METER_SHADER)
	if not code.contains("uniform float progress"):
		return "shaders/meter.gdshader needs: uniform float progress"
	var scene := load("res://scenes/hud.tscn") as PackedScene
	if scene == null:
		return "scenes/hud.tscn is missing"
	var hud := scene.instantiate()
	add_child(hud)
	var fill := hud.get_node_or_null("Strip/Fill") as NinePatchRect
	var count := hud.get_node_or_null("Strip/Count") as Label
	var err := ""
	if not (hud is CanvasLayer) or fill == null or count == null:
		err = "the HUD must be a CanvasLayer with Strip > Fill (a NinePatchRect) and Strip > Count (a Label)"
	elif not (fill.material is ShaderMaterial) \
			or (fill.material as ShaderMaterial).shader.resource_path != METER_SHADER:
		err = "Strip > Fill's Material must be a ShaderMaterial with shaders/meter.gdshader"
	else:
		var material := fill.material as ShaderMaterial
		hud.call(&"show_light", 5, 5)
		await _wait_seconds(0.4)
		var full := float(material.get_shader_parameter(&"progress"))
		hud.call(&"show_light", 2, 5)
		await _wait_seconds(0.1)
		var moving := float(material.get_shader_parameter(&"progress"))
		await _wait_seconds(0.3)
		var low := float(material.get_shader_parameter(&"progress"))
		hud.call(&"show_count", 3, 12)
		if not is_equal_approx(full, 1.0) or not is_equal_approx(low, 0.4):
			err = "progress is %.2f for 5 of 5 and %.2f for 2 of 5; expected 1 and 0.4" % [full, low]
		elif moving <= 0.41 or moving >= 0.99:
			err = "0.1 s after show_light(2, 5) progress is %.2f, expected it on its way down from 1" % moving
		elif count.text != "3/12":
			err = "show_count(3, 12) wrote '%s', expected 3/12" % count.text
	hud.free()
	return err


# Step 19 counts the hunt's own spirits instead.
func test_s16_s18_collecting_a_wisp_counts_on_the_hud() -> Variant:
	var saved := _fresh_hunt()
	var garden := await _empty_garden(Vector2(200, 100))
	var count := garden.get_node_or_null("Hud/Strip/Count") as Label
	if count == null:
		garden.free()
		_restore_saves(saved)
		return "Garden needs the HUD scene, named Hud"
	var before := count.text
	_add_spirit(garden, Vector2(226, 100), 1)
	await _wait_physics(3)
	await _tap(&"zap")
	await _wait_seconds(0.9)
	Input.action_press(&"move_right")
	await _wait_physics(40)
	Input.action_release(&"move_right")
	var after := count.text
	garden.free()
	_restore_saves(saved)
	if before != "0/12":
		return "a new hunt's HUD reads '%s', expected 0/12" % before
	if after != "1/12":
		return "after collecting one wisp the HUD reads '%s', expected 1/12" % after
	return ""


# Points the saves at a test folder and starts a new hunt in slot 1. Returns
# what _restore_saves needs to put things back.
func _fresh_hunt() -> Dictionary:
	var saves := get_tree().root.get_node("Saves")
	var saved := {"dir": saves.get(&"save_dir"), "slot": saves.get(&"slot"),
			"state": (saves.get(&"state") as Dictionary).duplicate(true)}
	saves.set(&"save_dir", TEST_SAVES)
	_clear_test_saves()
	saves.call(&"new_run", 1)
	return saved


func _restore_saves(saved: Dictionary) -> void:
	var saves := get_tree().root.get_node("Saves")
	_clear_test_saves()
	saves.set(&"save_dir", saved["dir"])
	saves.set(&"slot", saved["slot"])
	saves.set(&"state", saved["state"])


func _clear_test_saves() -> void:
	var dir := ProjectSettings.globalize_path(TEST_SAVES)
	if DirAccess.dir_exists_absolute(dir):
		for file in DirAccess.get_files_at(dir):
			DirAccess.remove_absolute(dir.path_join(file))


# Step 17: darkness and the lantern's light --------------------------------

const DARKNESS_SHADER := "res://shaders/darkness.gdshader"


func test_s17_darkness_shader_reads_the_screen() -> Variant:
	var code := _shader_code(DARKNESS_SHADER)
	if code == "":
		return "%s is missing" % DARKNESS_SHADER
	for needed: String in ["hint_screen_texture", "SCREEN_UV", "uniform vec2 light_at", "uniform float radius"]:
		if not code.contains(needed):
			return "darkness.gdshader has no '%s'" % needed
	return ""


# The darkness rect's material, or an error message.
func _darkness(garden: Node) -> Variant:
	var rect := garden.get_node_or_null("Darkness") as ColorRect
	if rect == null:
		return "Garden needs a ColorRect named Darkness"
	var material := rect.material as ShaderMaterial
	if material == null or material.shader == null or material.shader.resource_path != DARKNESS_SHADER:
		return "Darkness's Material must be a ShaderMaterial with shaders/darkness.gdshader"
	if rect.size != Vector2(320, 180) or rect.position != Vector2.ZERO:
		return "Darkness must cover the screen: 320 by 180 from (0, 0)"
	if not rect.visible:
		return "Darkness is hidden while the game runs: the garden's script must show it"
	if garden.get_node("Hud").get_index() < rect.get_index() and not (garden.get_node("Hud") is CanvasLayer):
		return "the HUD must not be under the darkness"
	return material


func test_s17_light_follows_the_lantern_bearer() -> Variant:
	var saved := _fresh_hunt()
	var garden := await _empty_garden(Vector2(200, 100))
	var material: Variant = _darkness(garden)
	var err := ""
	if material is String:
		err = material
	else:
		# process_frame comes before the nodes' _process, so wait for two.
		await get_tree().process_frame
		await get_tree().process_frame
		var first: Vector2 = (material as ShaderMaterial).get_shader_parameter(&"light_at")
		(garden.get_node("Field/Actors/Bearer") as Node2D).position = Vector2(30, 60)
		await get_tree().process_frame
		await get_tree().process_frame
		var second: Vector2 = (material as ShaderMaterial).get_shader_parameter(&"light_at")
		# Field is 20 px down the screen, and the light is 10 px above the feet.
		if first.distance_to(Vector2(200, 110)) > 1.0 or second.distance_to(Vector2(30, 70)) > 1.0:
			err = "light_at was %s then %s, expected (200, 110) then (30, 70)" % [first, second]
	garden.free()
	_restore_saves(saved)
	return err


func test_s17_less_light_reaches_less_far() -> Variant:
	var saved := _fresh_hunt()
	var garden := await _open_garden()
	var material: Variant = _darkness(garden)
	if material is String:
		garden.free()
		_restore_saves(saved)
		return material
	var full := float((material as ShaderMaterial).get_shader_parameter(&"radius"))
	garden.free()
	get_tree().root.get_node("Game").call(&"set_light", 1)
	garden = await _open_garden(true)
	var low := float(((garden.get_node("Darkness") as ColorRect).material as ShaderMaterial).get_shader_parameter(&"radius"))
	garden.free()
	_restore_saves(saved)
	if full < low + 20.0:
		return "the light's radius is %.0f px with 5 light and %.0f px with 1, expected it much smaller with less light" % [full, low]
	return ""


# Step 18: a ripple on every zap -------------------------------------------

const RIPPLE_SHADER := "res://shaders/ripple.gdshader"


func test_s18_ripple_shader_reads_the_screen() -> Variant:
	var code := _shader_code(RIPPLE_SHADER)
	if code == "":
		return "%s is missing" % RIPPLE_SHADER
	for needed: String in ["hint_screen_texture", "SCREEN_UV", "uniform vec2 center", "uniform float progress"]:
		if not code.contains(needed):
			return "ripple.gdshader has no '%s'" % needed
	return ""


# Ripple, then a copy of the screen, then Darkness: a shader that reads the
# screen sees an earlier one's work only if the screen is copied in between.
func test_s18_screen_is_copied_between_the_two_effects() -> Variant:
	var garden := (load(GARDEN_SCENE) as PackedScene).instantiate()
	var ripple := garden.get_node_or_null("Ripple") as ColorRect
	var copy := garden.get_node_or_null("ScreenCopy") as BackBufferCopy
	var darkness := garden.get_node_or_null("Darkness") as ColorRect
	var err := ""
	if ripple == null or copy == null or darkness == null:
		err = "Garden needs Ripple (a ColorRect), ScreenCopy (a BackBufferCopy) and Darkness"
	elif not (ripple.material is ShaderMaterial) \
			or (ripple.material as ShaderMaterial).shader.resource_path != RIPPLE_SHADER:
		err = "Ripple's Material must be a ShaderMaterial with shaders/ripple.gdshader"
	elif not (ripple.get_index() < copy.get_index() and copy.get_index() < darkness.get_index()):
		err = "the order in the Scene dock must be Ripple, ScreenCopy, Darkness"
	elif copy.copy_mode != BackBufferCopy.COPY_MODE_VIEWPORT:
		err = "ScreenCopy's Copy Mode must be Viewport"
	elif ripple.size != Vector2(320, 180) or ripple.visible:
		err = "Ripple must cover the screen (320 by 180) and be hidden until a zap shows it"
	garden.free()
	return err


func test_s18_zap_sends_a_ripple_from_the_hit() -> Variant:
	var saved := _fresh_hunt()
	var garden := await _empty_garden(Vector2(200, 100))
	var ripple := garden.get_node("Ripple") as ColorRect
	var material := ripple.material as ShaderMaterial
	_add_spirit(garden, Vector2(240, 100), 3)
	await _wait_physics(3)
	var hidden_before := not ripple.visible
	await _tap(&"zap")
	var shown := ripple.visible
	var center: Vector2 = material.get_shader_parameter(&"center")
	await _wait_seconds(0.2)
	var halfway := float(material.get_shader_parameter(&"progress"))
	await _wait_seconds(0.35)
	var hidden_after := not ripple.visible
	garden.free()
	_restore_saves(saved)
	if not hidden_before:
		return "the ripple shows before any zap"
	if not shown:
		return "a zap that hits must show the ripple"
	# The spirit's middle: 12 px above (240, 100) in the field, which is 20 px down.
	if center.distance_to(Vector2(240, 108)) > 4.0:
		return "the ripple's center is %s, expected the spirit's middle near (240, 108)" % center
	if halfway < 0.2 or halfway > 0.9:
		return "0.2 s after the zap the ripple's progress is %.2f, expected it about half way" % halfway
	if not hidden_after:
		return "the ripple is still showing 0.55 s after the zap"
	return ""


func test_s18_a_miss_sends_no_ripple() -> Variant:
	var saved := _fresh_hunt()
	var garden := await _empty_garden(Vector2(200, 100))
	var ripple := garden.get_node("Ripple") as ColorRect
	await _wait_physics(3)
	await _tap(&"zap")
	var shown := ripple.visible
	garden.free()
	_restore_saves(saved)
	if shown:
		return "a zap with no spirit in reach showed the ripple"
	return ""


# Step 19: the hunt --------------------------------------------------------

const WIPE_SHADER := "res://shaders/wipe.gdshader"


func _game() -> Node:
	return get_tree().root.get_node("Game")


# The garden's spirit with this number in the hunt, or null.
func _numbered(garden: Node, number: int) -> Area2D:
	for spirit in _spirits(garden):
		if spirit.get(&"number") == number:
			return spirit
	return null


# Frees every spirit of the garden but the one with this number.
func _keep_only(garden: Node, number: int) -> Area2D:
	for spirit in _spirits(garden):
		if spirit.get(&"number") != number:
			spirit.free()
	return _numbered(garden, number)


func test_s19_three_kinds_from_data() -> Variant:
	var want: Dictionary[String, Array] = {"wisp": [1, 0], "mask": [2, 1], "ghost": [3, 2]}
	for kind_name in want:
		var kind := load("res://data/%s.tres" % kind_name)
		if kind == null or not (kind.get(&"frames") is SpriteFrames):
			return "data/%s.tres must be a SpiritKind with its Frames set" % kind_name
		if kind.get(&"zaps") != want[kind_name][0] or kind.get(&"behaviour") != want[kind_name][1]:
			return "data/%s.tres has zaps %s and behaviour %s, expected %s and %s" % [kind_name,
					kind.get(&"zaps"), kind.get(&"behaviour"), want[kind_name][0], want[kind_name][1]]
		if float(kind.get(&"speed")) <= 0.0:
			return "data/%s.tres has no speed" % kind_name
	return ""


func test_s19_a_new_hunt_has_twelve_spirits() -> Variant:
	var saved := _fresh_hunt()
	var garden := await _open_garden()
	var numbers: Array[int] = []
	var zaps: Dictionary[int, int] = {1: 0, 2: 0, 3: 0}
	for spirit in _spirits(garden):
		numbers.append(spirit.get(&"number"))
		zaps[int(spirit.get(&"zaps"))] = zaps.get(int(spirit.get(&"zaps")), 0) + 1
	_close(garden)
	_restore_saves(saved)
	numbers.sort()
	if numbers != [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]:
		return "a new hunt's spirits are numbered %s, expected 0 to 11" % [numbers]
	if zaps != {1: 5, 2: 4, 3: 3}:
		return "the hunt has %s spirits by zaps needed, expected five of 1, four of 2 and three of 3" % [zaps]
	return ""


func test_s19_collected_spirits_stay_away() -> Variant:
	var saved := _fresh_hunt()
	for number: int in [0, 5, 9]:
		_game().call(&"collect", number)
	var garden := await _open_garden(true)
	var numbers: Array[int] = []
	for spirit in _spirits(garden):
		numbers.append(spirit.get(&"number"))
	var count := (garden.get_node("Hud/Strip/Count") as Label).text
	_close(garden)
	_restore_saves(saved)
	numbers.sort()
	if numbers != [1, 2, 3, 4, 6, 7, 8, 10, 11]:
		return "with 0, 5 and 9 collected the garden holds spirits %s" % [numbers]
	if count != "3/12":
		return "the HUD reads '%s', expected 3/12" % count
	return ""


func test_s19_a_touch_costs_one_light_once_a_second() -> Variant:
	var saved := _fresh_hunt()
	var garden := await _open_garden()
	var spirit := _keep_only(garden, 0)
	# No drifting: the spirit stays on open ground, clear of the props, and
	# springs back and forth along one line.
	spirit.set_physics_process(false)
	var bearer := garden.get_node("Field/Actors/Bearer") as Node2D
	var material := (garden.get_node("Darkness") as ColorRect).material as ShaderMaterial
	var radius_before := float(material.get_shader_parameter(&"radius"))
	bearer.position = spirit.position + Vector2(-4, 0)
	await _wait_physics(4)
	var after_one: int = _game().call(&"light")
	var sprang := spirit.position.distance_to(bearer.position)
	bearer.position = spirit.position + Vector2(4, 0)
	await _wait_physics(4)
	var after_two: int = _game().call(&"light")
	await _wait_seconds(1.1)
	bearer.position = spirit.position + Vector2(-4, 0)
	await _wait_physics(4)
	var after_three: int = _game().call(&"light")
	await _wait_seconds(0.4)
	var radius_after := float(material.get_shader_parameter(&"radius"))
	var meter := float(((garden.get_node("Hud/Strip/Fill") as CanvasItem).material as ShaderMaterial).get_shader_parameter(&"progress"))
	_close(garden)
	_restore_saves(saved)
	if after_one != 4:
		return "after a spirit's touch the light is %d, expected 4" % after_one
	if sprang < 20.0:
		return "the spirit is %.0f px from the lantern-bearer after its touch, expected it to spring back" % sprang
	if after_two != 4:
		return "a second touch at once took the light to %d: a touch counts once a second at most" % after_two
	if after_three != 3:
		return "a touch 1.1 s later left the light at %d, expected 3" % after_three
	if radius_after > radius_before - 20.0:
		return "the darkness's radius went from %.0f to %.0f, expected it to shrink with the light" % [radius_before, radius_after]
	if not is_equal_approx(meter, 0.6):
		return "the HUD's meter is at %.2f, expected 0.6 for 3 of 5" % meter
	return ""


func test_s19_no_light_left_loses_the_hunt() -> Variant:
	var saved := _fresh_hunt()
	_game().call(&"set_light", 1)
	_game().call(&"collect", 4)
	var garden := await _open_garden(true)
	var spirit := _keep_only(garden, 0)
	spirit.set_physics_process(false)
	var bearer := garden.get_node("Field/Actors/Bearer") as Node2D
	var end_screen := garden.get_node("EndScreen") as CanvasLayer
	bearer.position = spirit.position + Vector2(-4, 0)
	await _wait_physics(4)
	var animation := String((bearer.get_node("Body") as AnimatedSprite2D).animation)
	var early := end_screen.visible
	await _wait_seconds(1.5)
	var shown := end_screen.visible
	var paused := get_tree().paused
	var heading := (end_screen.get_node("Dim/Panel/Menu/Heading") as Label).text
	var message := (end_screen.get_node("Dim/Panel/Menu/Message") as Label).text
	var retry := end_screen.get_node("Dim/Panel/Menu/Next") as Button
	var retry_text := retry.text if retry.visible else ""
	_close(garden)
	_restore_saves(saved)
	if animation != "lantern_out":
		return "with the light gone the lantern-bearer plays %s, expected lantern_out" % animation
	if early:
		return "the end screen opened at once: give the lantern a moment to go out"
	if not shown or not paused:
		return "1.5 s after the light ran out the end screen must be open and the game paused"
	if heading != "The lantern went out" or message != "1 of 12 spirits collected.":
		return "the end screen reads '%s' / '%s'" % [heading, message]
	if retry_text != "Retry":
		return "the lose screen's other button reads '%s', expected Retry" % retry_text
	return ""


func test_s19_a_collected_wisp_saves_the_slot_at_once() -> Variant:
	var saved := _fresh_hunt()
	var saves := get_tree().root.get_node("Saves")
	var garden := await _open_garden()
	_keep_only(garden, -2)
	var bearer := garden.get_node("Field/Actors/Bearer") as Node2D
	var wisp := (load(WISP_SCENE) as PackedScene).instantiate() as Area2D
	wisp.set(&"number", 3)
	wisp.position = bearer.position
	garden.get_node("Field/Actors").add_child(wisp)
	await _wait_physics(4)
	var count := (garden.get_node("Hud/Strip/Count") as Label).text
	_close(garden)
	var file := FileAccess.get_file_as_string(TEST_SAVES + "/slot_1.json")
	var data: Variant = JSON.parse_string(file) if file != "" else null
	saves.call(&"new_run", 1)
	var loaded: bool = saves.call(&"load_run", 1)
	var collected: Array = _game().call(&"collected")
	garden = await _open_garden(true)
	var back := _numbered(garden, 3) != null
	var others := _spirits(garden).size()
	_close(garden)
	_restore_saves(saved)
	if count != "1/12":
		return "after collecting a wisp the HUD reads '%s', expected 1/12" % count
	if not (data is Dictionary) or (data as Dictionary).get("state", {}).get("collected") != [3.0]:
		return "slot_1.json holds %s, expected collected [3] straight after the wisp" % [data]
	if not loaded or collected != [3]:
		return "loading the slot gave %s with collected %s, expected true and [3]" % [loaded, collected]
	if back or others != 11:
		return "after loading, the garden has %d spirits and spirit 3 is %s; expected 11 and gone" % [
				others, "back" if back else "gone"]
	return ""


func test_s19_the_twelfth_wisp_wins_the_hunt() -> Variant:
	var saved := _fresh_hunt()
	for number in 11:
		_game().call(&"collect", number)
	_game().call(&"add_time", 67.4)
	var garden := await _open_garden(true)
	var left := _spirits(garden).size()
	_keep_only(garden, -2)
	var bearer := garden.get_node("Field/Actors/Bearer") as Node2D
	var end_screen := garden.get_node("EndScreen") as CanvasLayer
	var wisp := (load(WISP_SCENE) as PackedScene).instantiate() as Area2D
	wisp.set(&"number", 11)
	wisp.position = bearer.position
	garden.get_node("Field/Actors").add_child(wisp)
	await _wait_physics(4)
	var animation := String((bearer.get_node("Body") as AnimatedSprite2D).animation)
	await _wait_seconds(1.5)
	var shown := end_screen.visible and get_tree().paused
	var heading := (end_screen.get_node("Dim/Panel/Menu/Heading") as Label).text
	var message := (end_screen.get_node("Dim/Panel/Menu/Message") as Label).text
	var best: float = _game().call(&"best_time")
	var collected: Array = _game().call(&"collected")
	_close(garden)
	var file := FileAccess.get_file_as_string(TEST_SAVES + "/slot_1.json")
	_restore_saves(saved)
	if left != 1:
		return "with eleven collected the garden holds %d spirits, expected 1" % left
	if animation != "cheer":
		return "on the last wisp the lantern-bearer plays %s, expected cheer" % animation
	if not shown or heading != "The garden is quiet":
		return "1.5 s after the last wisp the end screen must be open, headed The garden is quiet (it reads '%s')" % heading
	if not message.contains("1:07"):
		return "the win message is '%s', expected the hunt's time, 1:07, in it" % message
	if best < 67.0 or best > 70.0 or not collected.is_empty():
		return "after the win the best time is %.1f and collected is %s; expected about 67.4 and a save ready for a new hunt" % [best, collected]
	if not file.contains("best_time"):
		return "the win wasn't saved to the slot"
	return ""


func test_s19_record_win_keeps_the_best_time() -> Variant:
	var saved := _fresh_hunt()
	var game := _game()
	game.call(&"add_time", 90.0)
	game.call(&"record_win")
	var first: float = game.call(&"best_time")
	game.call(&"add_time", 120.0)
	game.call(&"record_win")
	var slower: float = game.call(&"best_time")
	game.call(&"add_time", 45.0)
	game.call(&"record_win")
	var faster: float = game.call(&"best_time")
	var time_after: float = game.call(&"time")
	_restore_saves(saved)
	if first != 90.0 or slower != 90.0 or faster != 45.0:
		return "best times after hunts of 90, 120 and 45 s were %.0f, %.0f and %.0f; expected 90, 90, 45" % [first, slower, faster]
	if time_after != 0.0:
		return "after a win the hunt's time is %.1f, expected 0 for the next hunt" % time_after
	return ""


func test_s19_hiding_spirit_shows_itself_when_near() -> Variant:
	var saved := _fresh_hunt()
	var garden := await _open_garden()
	var ghost := _keep_only(garden, 9)
	var bearer := garden.get_node("Field/Actors/Bearer") as Node2D
	await _wait_physics(3)
	var hidden := _uniform(ghost, &"dissolve")
	var in_group := ghost.is_in_group(&"spirits")
	bearer.position = ghost.position + Vector2(-44, 12)
	await _wait_physics(4)
	var joined := ghost.is_in_group(&"spirits")
	await _wait_seconds(0.8)
	var shown := _uniform(ghost, &"dissolve")
	var start := ghost.position.distance_to(bearer.position)
	await _wait_physics(30)
	var chased := start - ghost.position.distance_to(bearer.position)
	_close(garden)
	_restore_saves(saved)
	if hidden < 0.99 or in_group:
		return "far from the lantern-bearer a hiding spirit has dissolve %.2f and is %s the spirits group; expected 1 and out of it" % [hidden, "in" if in_group else "out of"]
	if not joined:
		return "with the lantern-bearer 46 px away the hiding spirit didn't join the spirits group"
	if shown > 0.01:
		return "0.8 s after waking the spirit's dissolve is %.2f, expected 0" % shown
	if chased < 6.0:
		return "in half a second the woken spirit closed %.1f px on the lantern-bearer, expected about 12" % chased
	return ""


func test_s19_circling_spirit_keeps_its_distance_then_darts() -> Variant:
	var saved := _fresh_hunt()
	var garden := await _open_garden()
	var mask := _keep_only(garden, 5)
	var bearer := garden.get_node("Field/Actors/Bearer") as Node2D
	bearer.position = mask.position + Vector2(-60, -20)
	await _wait_physics(2)
	var nearest := 1000.0
	var ring := 0.0
	# 2.4 s of circling, then 0.7 s of darting in.
	for i in 180:
		await get_tree().physics_frame
		var distance := mask.position.distance_to(bearer.position)
		nearest = minf(nearest, distance)
		if i == 120:
			ring = distance
	var light: int = _game().call(&"light")
	_close(garden)
	_restore_saves(saved)
	if absf(ring - 44.0) > 12.0:
		return "two seconds in, the circling spirit is %.0f px from the lantern-bearer, expected about 44" % ring
	if nearest > 20.0 and light == 5:
		return "the circling spirit never darted in: its nearest was %.0f px" % nearest
	return ""


func test_s19_garden_opens_through_a_wipe() -> Variant:
	var code := _shader_code(WIPE_SHADER)
	if not code.contains("uniform float progress"):
		return "shaders/wipe.gdshader needs: uniform float progress"
	var saved := _fresh_hunt()
	var garden := await _open_garden()
	var cover := garden.get_node_or_null("Wipe/Cover") as ColorRect
	var err := ""
	if cover == null or not (cover.material is ShaderMaterial) \
			or (cover.material as ShaderMaterial).shader.resource_path != WIPE_SHADER:
		err = "Garden needs Wipe (a CanvasLayer) > Cover, a ColorRect with shaders/wipe.gdshader"
	else:
		var material := cover.material as ShaderMaterial
		var start := float(material.get_shader_parameter(&"progress"))
		var showing := cover.visible
		await _wait_seconds(0.9)
		var end := float(material.get_shader_parameter(&"progress"))
		if not showing or start < 0.8:
			err = "as the garden opens the cover must show with progress near 1 (it is %.2f)" % start
		elif end > 0.01 or cover.visible:
			err = "0.9 s later the wipe's progress is %.2f and the cover is %s; expected 0 and hidden" % [end, "showing" if cover.visible else "hidden"]
	_close(garden)
	_restore_saves(saved)
	return err


func test_s19_clock_writes_minutes_and_seconds() -> Variant:
	var garden := (load(GARDEN_SCENE) as PackedScene).instantiate()
	var text: Array[String] = [garden.call(&"clock", 67.4), garden.call(&"clock", 5.0), garden.call(&"clock", 600.0)]
	garden.free()
	if text != ["1:07", "0:05", "10:00"]:
		return "clock() wrote %s for 67.4, 5 and 600 seconds; expected 1:07, 0:05 and 10:00" % [text]
	return ""
