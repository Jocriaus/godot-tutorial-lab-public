# SPDX-License-Identifier: MIT
# Tests for Part 2 (steps 8 to 20): the hero, from flags to state nodes.
# They reach the game only through paths, node names and dynamic calls, so this
# file loads in the project as it stands after any step.
extends Node

const LEVEL_SCENE := "res://scenes/forest_1.tscn"
const HERO_SCENE := "res://scenes/hero.tscn"
const DOLL_LAYERS: PackedStringArray = ["Body", "Tunic", "Hair", "Sword", "Shield"]


# The level in the tree, two physics frames later, when its bodies exist.
# From step 11 the training dummy swings at whoever comes near; tests of
# other things take it out first. Part 3 adds a falling log across the pit,
# thorn traps and a thornback, and Part 2's tests never want them.
const LATER_ACTORS: PackedStringArray = ["FallingLog", "ThornTrap", "ThornTrap2",
		"ThornTrap3", "DoubleTrap", "Thornback", "Hermit", "Shrine", "Berries"]


func _open_level(keep_dummy := false) -> Node2D:
	var level := (load(LEVEL_SCENE) as PackedScene).instantiate() as Node2D
	var dummy := level.get_node_or_null("Dummy")
	if dummy != null and not keep_dummy:
		level.remove_child(dummy)
		dummy.free()
	for later in LATER_ACTORS:
		var node := level.get_node_or_null(later)
		if node != null:
			level.remove_child(node)
			node.free()
	add_child(level)
	_skip_intro(level)
	await _wait_physics(2)
	return level


# From step 25 a level opens with its intro, the hero out of the player's
# hands; tests of other things go straight to Play. The level's Flow enters
# Intro as the level gets ready, so this is in time for the first frame.
func _skip_intro(level: Node) -> void:
	var flow := level.get_node_or_null("Flow")
	if flow != null and flow.get("state") != null and (flow.get("state") as Node).name == &"Intro":
		flow.call("transition_to", &"Play")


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


# Step 8: the hero's paper doll ---------------------------------------------

const HERO_ANIMATIONS: PackedStringArray = ["idle", "run", "jump", "fall"]


func test_s08_doll_layers_follow_page_and_cell() -> Variant:
	var hero := (load(HERO_SCENE) as PackedScene).instantiate()
	add_child(hero)
	var doll := hero.get_node("Doll")
	var err := ""
	if not ("page" in doll and "cell" in doll):
		err = "Hero > Doll needs scripts/doll.gd, with page and cell"
	else:
		doll.set("page", 2)
		doll.set("cell", Vector2i(3, 1))
		for layer_name in DOLL_LAYERS:
			var layer := doll.get_node(layer_name) as Sprite2D
			if not layer.texture.resource_path.contains("_p2_") or layer.frame_coords != Vector2i(3, 1):
				err = "after page 2, cell (3, 1), %s shows %s at %s" % [
						layer_name, layer.texture.resource_path.get_file(), layer.frame_coords]
				break
		doll.set("page", 1)
		if err == "" and not (doll.get_node("Body") as Sprite2D).texture.resource_path.contains("_p1_"):
			err = "after going back to page 1, Body still shows %s" % \
					(doll.get_node("Body") as Sprite2D).texture.resource_path.get_file()
	hero.free()
	return err


func test_s08_animator_plays_the_hero_library_by_plain_names() -> Variant:
	var hero := (load(HERO_SCENE) as PackedScene).instantiate()
	var animator := hero.get_node_or_null("Animator") as AnimationPlayer
	var err := ""
	if animator == null:
		err = "Hero needs an AnimationPlayer named Animator"
	elif not animator.has_animation_library(&""):
		err = "Animator's library is named %s; rename it to [Global] (empty) so the animations are plain idle, run..." % \
				[animator.get_animation_library_list()]
	elif animator.get_animation_library(&"").resource_path != "res://assets/art/char_hero_animations.tres":
		err = "Animator's library must be assets/art/char_hero_animations.tres"
	else:
		for anim_name in HERO_ANIMATIONS:
			if not animator.has_animation(anim_name):
				err = "Animator has no %s animation" % anim_name
				break
	hero.free()
	return err


# The animation on show: from step 18 the AnimationTree's current node,
# before that the AnimationPlayer's.
func _playing(hero: Node) -> String:
	var tree := hero.get_node_or_null("Tree") as AnimationTree
	if tree != null and tree.active:
		return _playback(hero).get_current_node()
	return (hero.get_node("Animator") as AnimationPlayer).current_animation


func _playback(hero: Node) -> AnimationNodeStateMachinePlayback:
	return hero.get_node("Tree").get(&"parameters/playback") as AnimationNodeStateMachinePlayback


func test_s08_animation_follows_the_body() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	hero.position = Vector2(150, 128)
	# From step 18 the hero lands into the level with a short crouch.
	await _wait_physics(20)
	var seen: Array[String] = [_playing(hero)]
	Input.action_press(&"move_right")
	await _wait_physics(10)
	seen.append(_playing(hero))
	Input.action_release(&"move_right")
	await _wait_physics(20)
	Input.action_press(&"jump")
	await _wait_physics(6)
	seen.append(_playing(hero))
	Input.action_release(&"jump")
	await _wait_physics(14)
	seen.append(_playing(hero))
	await _wait_physics(40)
	seen.append(_playing(hero))
	level.free()
	var expected: Array[String] = ["idle", "run", "jump", "fall", "idle"]
	if seen != expected:
		return "standing, running, rising, falling and landed again played %s; expected %s" % [seen, expected]
	return ""


func test_s08_running_steps_through_the_cells() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	var doll := hero.get_node("Doll")
	hero.position = Vector2(60, 128)
	Input.action_press(&"move_right")
	var cells := {}
	for i in 40:
		await get_tree().physics_frame
		cells[doll.get("cell")] = true
		for layer_name in DOLL_LAYERS:
			if (doll.get_node(layer_name) as Sprite2D).frame_coords != doll.get("cell"):
				Input.action_release(&"move_right")
				level.free()
				return "%s shows a different cell from the doll's" % layer_name
	Input.action_release(&"move_right")
	level.free()
	if cells.size() < 4:
		return "two-thirds of a second of running showed %d cells: %s" % [cells.size(), cells.keys()]
	return ""


# Step 9: attacking with flags ------------------------------------------------
# Only what stays true once step 10 replaces the flags: the bugs themselves
# are step 10's tests.

## The swing's length in the hero's library, in physics frames at 60 a second.
const SWING_FRAMES := 21


# Presses an action for one physics frame. The hero reads the press in the
# physics frame after this returns.
func _tap(action: StringName) -> void:
	Input.action_press(action)
	await get_tree().physics_frame
	Input.action_release(action)


func test_s09_attack_swings_on_page_2_and_ends() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	var doll := hero.get_node("Doll")
	hero.position = Vector2(150, 128)
	await _wait_physics(10)
	await _tap(&"attack")
	await _wait_physics(2)
	var during := [_playing(hero), doll.get("page")]
	await _wait_physics(SWING_FRAMES + 10)
	var after := [_playing(hero), doll.get("page")]
	level.free()
	if during != ["attack", 2]:
		return "just after pressing attack the hero plays %s on page %s; expected attack on page 2" % during
	if after != ["idle", 1]:
		return "after the swing the hero plays %s on page %s; expected idle on page 1" % after
	return ""


func test_s09_a_swing_on_the_ground_stops_the_hero() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	hero.position = Vector2(60, 128)
	Input.action_press(&"move_right")
	await _wait_physics(20)
	await _tap(&"attack")
	await _wait_physics(10)
	var from := hero.position.x
	await _wait_physics(8)
	var slid := hero.position.x - from
	await _wait_physics(SWING_FRAMES)
	var later := hero.position.x
	await _wait_physics(10)
	var ran_on := hero.position.x - later
	Input.action_release(&"move_right")
	level.free()
	if absf(slid) > 0.5:
		return "the hero slid %.1f px in the middle of a swing on the ground; expected to stand still" % slid
	if ran_on < 5.0:
		return "with right still held, the hero ran %.1f px in the 10 frames after the swing" % ran_on
	return ""


# Step 10: an enum state machine ----------------------------------------------
# Step 9's three bugs, each played, and the two jump helpers.

## The top of the raised bank, and its right-hand edge.
const BANK_TOP := 96.0
const BANK_EDGE := 480.0
const FLOOR_Y := 128.0


func test_s10_an_air_swing_keeps_falling() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	hero.position = Vector2(150, 128)
	await _wait_physics(6)
	await _hold([&"jump"], 12)
	await _wait_physics(14)
	await _tap(&"attack")
	var from := hero.position.y
	await _wait_physics(8)
	var fell := hero.position.y - from
	var playing := _playing(hero)
	level.free()
	if playing != "attack":
		return "pressing attack in the air plays %s; expected attack" % playing
	if fell < 3.0:
		return "during a swing in the air the hero fell %.1f px in 8 frames; the swing froze them in mid-air" % fell
	return ""


func test_s10_jumping_mid_swing_does_not_stick() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	hero.position = Vector2(150, 128)
	await _wait_physics(6)
	await _tap(&"attack")
	await _wait_physics(5)
	await _tap(&"jump")
	await _wait_physics(60)
	var landed := hero.is_on_floor()
	var at := hero.position.y
	await _tap(&"attack")
	await _wait_physics(2)
	var playing := _playing(hero)
	level.free()
	if not landed:
		return "a second after jumping in the middle of a swing the hero hangs in the air at y %.1f" % at
	if playing != "attack":
		return "after jumping in the middle of a swing, attack plays %s; the hero is stuck" % playing
	return ""


func test_s10_turning_mid_swing_keeps_the_sword_facing() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	var doll := hero.get_node("Doll") as Node2D
	hero.position = Vector2(150, 128)
	await _wait_physics(6)
	await _tap(&"attack")
	Input.action_press(&"move_left")
	var turned_at := -1
	for i in SWING_FRAMES + 12:
		await get_tree().physics_frame
		if doll.scale.x < 0.0 and turned_at < 0:
			turned_at = i
	Input.action_release(&"move_left")
	level.free()
	if turned_at < 0:
		return "holding left after the swing never turned the hero round"
	if turned_at < SWING_FRAMES - 2:
		return "holding left turned the hero round %d frames into a %d-frame swing" % [turned_at, SWING_FRAMES]
	return ""


func test_s10_coyote_time_jumps_just_off_a_ledge() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	hero.position = Vector2(BANK_EDGE - 20.0, BANK_TOP)
	await _wait_physics(4)
	Input.action_press(&"move_right")
	for i in 60:
		await get_tree().physics_frame
		if not hero.is_on_floor():
			break
	await _wait_physics(3)
	var highest := hero.position.y
	Input.action_press(&"jump")
	for i in 30:
		await get_tree().physics_frame
		highest = minf(highest, hero.position.y)
	Input.action_release(&"jump")
	Input.action_release(&"move_right")
	level.free()
	if highest > BANK_TOP - 10.0:
		return "jumping 3 frames after running off the bank rose only to y %.1f; expected well above the bank top, %.0f" % [
				highest, BANK_TOP]
	return ""


func test_s10_jump_buffer_jumps_on_landing() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	# Over open floor: no log between here and the ground.
	hero.position = Vector2(200, 60)
	await _wait_physics(2)
	for i in 60:
		await get_tree().physics_frame
		if hero.position.y > FLOOR_Y - 14.0:
			break
	await _tap(&"jump")
	var lowest := hero.position.y
	var rose := 0.0
	for i in 40:
		await get_tree().physics_frame
		lowest = maxf(lowest, hero.position.y)
		rose = maxf(rose, lowest - hero.position.y)
	level.free()
	if rose < 10.0:
		return "jump pressed just before landing: the hero rose %.1f px after landing; expected a jump" % rose
	return ""


func test_s10_state_label_shows_the_state() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	var label := hero.get_node_or_null("StateLabel") as Label
	if label == null:
		level.free()
		return "Hero needs a Label named StateLabel"
	var hidden := not label.visible
	await _tap(&"show_states")
	await _wait_physics(2)
	var shown := label.visible
	hero.position = Vector2(150, 128)
	await _wait_physics(4)
	var standing := label.text
	Input.action_press(&"move_right")
	await _wait_physics(4)
	var running := label.text
	Input.action_release(&"move_right")
	await _tap(&"show_states")
	level.free()
	if not hidden or not shown:
		return "StateLabel must start hidden and show when show_states (F3) is pressed"
	if standing.to_upper() != "IDLE" or running.to_upper() != "RUN":
		return "the label reads %s standing and %s running; expected IDLE and RUN" % [standing, running]
	return ""


# Step 11: getting hurt -------------------------------------------------------

const LAYER_NAMES: PackedStringArray = ["world", "hero", "enemies", "hero_hurt", "enemy_hurt"]
## Physics layer bits: hero 2, hero_hurt 4 and enemy_hurt 5.
const HERO_BIT := 2
const HERO_HURT_BIT := 8
const ENEMY_HURT_BIT := 16
const MAX_HEALTH := 5
## Where the hero stands just in reach of the dummy's stick: the dummy is at
## x 150, facing left.
const BY_THE_DUMMY := Vector2(128, 128)


func _game() -> Node:
	return get_node("/root/Game")


func _health() -> int:
	return _game().call("health")


func _set_health(value: int) -> void:
	_game().call("set_health", value)


func _state(hero: Node) -> String:
	return (hero.get_node("StateLabel") as Label).text.to_upper()


func test_s11_physics_layers_are_named() -> Variant:
	for i in LAYER_NAMES.size():
		var name_set: String = ProjectSettings.get_setting("layer_names/2d_physics/layer_%d" % (i + 1), "")
		if name_set != LAYER_NAMES[i]:
			return "2D physics layer %d is named '%s', expected '%s'" % [i + 1, name_set, LAYER_NAMES[i]]
	return ""


func test_s11_hero_body_hurtbox_and_sword() -> Variant:
	var hero := (load(HERO_SCENE) as PackedScene).instantiate() as CharacterBody2D
	var hurtbox := hero.get_node_or_null("Hurtbox") as Area2D
	var sword := hero.get_node_or_null("Doll/SwordHitbox") as Area2D
	var err := ""
	# From step 26 the hero also sees layer 6, the logs they can drop through.
	if hero.collision_layer != HERO_BIT or hero.collision_mask & 1 == 0 or hero.collision_mask & ~(1 | 32) != 0:
		err = "the hero's body must be on layer 2 (hero) and see layer 1 (world)"
	elif hurtbox == null or not hurtbox.has_method("take_hit"):
		err = "Hero needs a Hurtbox: an Area2D with scripts/hurtbox.gd"
	elif hurtbox.collision_layer != HERO_HURT_BIT or hurtbox.collision_mask != 0:
		err = "Hero > Hurtbox must be on layer 4 (hero_hurt) only, with no mask"
	elif sword == null or not ("damage" in sword):
		err = "Hero > Doll needs a SwordHitbox: an Area2D with scripts/hitbox.gd"
	elif sword.collision_layer != 0 or sword.collision_mask != ENEMY_HURT_BIT or sword.monitoring:
		err = "SwordHitbox must be on no layer, see only layer 5 (enemy_hurt), and start with Monitoring off"
	hero.free()
	return err


func test_s11_dummy_scene() -> Variant:
	var scene := load("res://scenes/dummy.tscn") as PackedScene
	if scene == null:
		return "scenes/dummy.tscn is missing"
	var dummy := scene.instantiate()
	var sprite := dummy.get_node_or_null("Sprite") as AnimatedSprite2D
	var hurtbox := dummy.get_node_or_null("Hurtbox") as Area2D
	var stick := dummy.get_node_or_null("StickHitbox") as Area2D
	var err := ""
	if sprite == null or sprite.sprite_frames == null \
			or sprite.sprite_frames.resource_path != "res://assets/art/forest_dummy.tres":
		err = "Dummy > Sprite must be an AnimatedSprite2D with assets/art/forest_dummy.tres"
	elif hurtbox == null or hurtbox.collision_layer != ENEMY_HURT_BIT or not hurtbox.has_method("take_hit"):
		err = "Dummy > Hurtbox must be a Hurtbox on layer 5 (enemy_hurt)"
	elif stick == null or stick.collision_mask != HERO_HURT_BIT or stick.monitoring:
		err = "Dummy > StickHitbox must be a Hitbox that sees layer 4 (hero_hurt), Monitoring off"
	dummy.free()
	return err


func test_s11_the_dummy_hurts_and_knocks_back() -> Variant:
	var level := await _open_level(true)
	var hero := level.get_node("Hero") as CharacterBody2D
	hero.position = BY_THE_DUMMY
	var hit_at := -1
	for i in 240:
		await get_tree().physics_frame
		if _health() < MAX_HEALTH:
			hit_at = i
			break
	# A hit lands after the frame's animations; the hurt pose shows from the
	# next frame.
	await get_tree().physics_frame
	var health := _health()
	var state := _state(hero)
	var playing := _playing(hero)
	await _wait_physics(14)
	var pushed := BY_THE_DUMMY.x - hero.position.x
	level.free()
	_set_health(MAX_HEALTH)
	if hit_at < 0:
		return "four seconds next to the dummy and its stick never hit the hero"
	if health != MAX_HEALTH - 1:
		return "one swing left the hero with %d hearts, expected %d" % [health, MAX_HEALTH - 1]
	if state != "HURT" or playing != "hurt":
		return "after the hit the hero is in %s playing %s; expected HURT playing hurt" % [state, playing]
	if pushed < 6.0:
		return "the hit pushed the hero %.1f px away from the dummy; expected a knock back" % pushed
	return ""


func test_s11_hits_in_the_blink_do_not_hurt() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	var doll := hero.get_node("Doll") as CanvasItem
	var hurtbox := hero.get_node("Hurtbox")
	hero.position = Vector2(150, 128)
	await _wait_physics(4)
	hurtbox.call("take_hit", 1, hero.global_position + Vector2(10, 0))
	hurtbox.call("take_hit", 1, hero.global_position + Vector2(10, 0))
	var after_two := _health()
	var blinks := {}
	for i in 20:
		await get_tree().process_frame
		blinks[doll.visible] = true
	await _wait_physics(40)
	hurtbox.call("take_hit", 1, hero.global_position + Vector2(10, 0))
	var after_three := _health()
	level.free()
	_set_health(MAX_HEALTH)
	if after_two != MAX_HEALTH - 1:
		return "two hits at once took the health to %d; the second should not hurt" % after_two
	if blinks.size() != 2:
		return "the hero didn't blink after the hit"
	if after_three != MAX_HEALTH - 2:
		return "a hit a second later took the health to %d, expected %d" % [after_three, MAX_HEALTH - 2]
	return ""


func test_s11_the_sword_makes_the_dummy_wobble() -> Variant:
	var level := await _open_level(true)
	var dummy := level.get_node("Dummy")
	dummy.set("swing_every", 100.0)
	var sprite := dummy.get_node("Sprite") as AnimatedSprite2D
	var hero := level.get_node("Hero") as CharacterBody2D
	hero.position = BY_THE_DUMMY
	await _wait_physics(6)
	await _tap(&"attack")
	var wobbled := false
	for i in 15:
		await get_tree().physics_frame
		wobbled = wobbled or sprite.animation == &"wobble"
	level.free()
	if not wobbled:
		return "a swing at the dummy from %s didn't make it wobble" % BY_THE_DUMMY
	return ""


func test_s11_hearts_follow_health_and_shake() -> Variant:
	var level := await _open_level()
	var hearts := level.get_node_or_null("HUD/Hearts") as Container
	if hearts == null:
		level.free()
		return "the level needs the HUD scene, with a Hearts container"
	await _wait_physics(2)
	var count := hearts.get_child_count()
	_set_health(3)
	var regions: Array[float] = []
	for heart in hearts.get_children():
		regions.append(((heart as TextureRect).texture as AtlasTexture).region.position.x)
	var shook := false
	for i in 10:
		await get_tree().process_frame
		shook = shook or (hearts.get_child(3) as Control).offset_transform_position != Vector2.ZERO
	await _wait_physics(30)
	var settled := (hearts.get_child(3) as Control).offset_transform_position
	level.free()
	_set_health(MAX_HEALTH)
	if count != MAX_HEALTH:
		return "the HUD shows %d hearts, expected %d" % [count, MAX_HEALTH]
	if regions != [0.0, 0.0, 0.0, 16.0, 16.0]:
		return "with 3 health the hearts show regions at x %s; expected three full (0) and two empty (16)" % [regions]
	if not shook or settled != Vector2.ZERO:
		return "the fourth heart must shake when it empties, then settle (shook %s, ends at %s)" % [shook, settled]
	return ""


func test_s11_no_health_left_is_dead_then_the_lose_screen() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	var end_screen := level.get_node_or_null("EndScreen") as CanvasLayer
	if end_screen == null:
		level.free()
		return "the level needs the shell's EndScreen"
	hero.position = Vector2(150, 128)
	await _wait_physics(4)
	_set_health(1)
	hero.get_node("Hurtbox").call("take_hit", 1, hero.global_position + Vector2(10, 0))
	await _wait_physics(2)
	var state := _state(hero)
	var playing := _playing(hero)
	var shown_early := end_screen.visible
	await _wait_physics(90)
	var shown := end_screen.visible
	var paused := get_tree().paused
	get_tree().paused = false
	level.free()
	_set_health(MAX_HEALTH)
	if state != "DEAD" or playing != "dead":
		return "the last heart's hit leaves the hero in %s playing %s; expected DEAD playing dead" % [state, playing]
	if shown_early:
		return "the lose screen opened at once; the hero should lie still first"
	if not shown or not paused:
		return "a second and a half after the last hit the lose screen isn't showing (visible %s, paused %s)" % [
				shown, paused]
	return ""


# Step 12: dash and stun in the enum ------------------------------------------
# Dash and stun leave the hero in step 13, where the states become nodes, and
# come back as nodes in step 14, so the hero's checks run at step 12 and again
# from step 14.

## A dash, 0.18 s, its cooldown, 0.4 s, and a stun, 1.2 s, in physics frames.
const DASH_FRAMES := 11
const DASH_COOLDOWN_FRAMES := 24
const STUN_FRAMES := 72


func _heavy_hit(hero: Node) -> void:
	hero.get_node("Hurtbox").call("take_hit", 1, (hero as Node2D).global_position + Vector2(10, 0), true)


# Step 12's code, and from step 14 the Dash and Stun nodes.
func test_s12_s12_a_dash_is_fast_and_level() -> Variant:
	return await _a_dash_is_fast_and_level()


func test_s14_a_dash_is_fast_and_level() -> Variant:
	return await _a_dash_is_fast_and_level()


func _a_dash_is_fast_and_level() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	hero.position = Vector2(200, 60)
	await get_tree().physics_frame
	var start := hero.position
	await _tap(&"dash")
	await get_tree().physics_frame
	var state := _state(hero)
	var playing := _playing(hero)
	await _wait_physics(DASH_FRAMES - 2)
	var moved := hero.position - start
	var still_dashing := _state(hero)
	await _wait_physics(4)
	var after := _state(hero)
	level.free()
	if state != "DASH" or playing != "dash":
		return "dash in the air left the hero in %s playing %s; expected DASH playing dash" % [state, playing]
	if moved.x < 36.0 or absf(moved.y) > 1.0:
		return "a dash in the air moved the hero by %s; expected about 40 px right and none down" % moved
	if still_dashing != "DASH" or after != "FALL":
		return "a dash in the air went %s, then %s; expected DASH for 0.18 s, then FALL" % [still_dashing, after]
	return ""


# Step 12's code, and from step 14 the Dash and Stun nodes.
func test_s12_s12_a_dash_waits_for_its_cooldown() -> Variant:
	return await _a_dash_waits_for_its_cooldown()


func test_s14_a_dash_waits_for_its_cooldown() -> Variant:
	return await _a_dash_waits_for_its_cooldown()


func _a_dash_waits_for_its_cooldown() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	hero.position = Vector2(60, 128)
	await _wait_physics(4)
	await _tap(&"dash")
	await _wait_physics(DASH_FRAMES + 2)
	await _tap(&"dash")
	await get_tree().physics_frame
	var too_soon := _state(hero)
	await _wait_physics(DASH_COOLDOWN_FRAMES)
	await _tap(&"dash")
	await get_tree().physics_frame
	var later := _state(hero)
	level.free()
	if too_soon == "DASH":
		return "a second dash right after the first one started at once; it should wait 0.4 s"
	if later != "DASH":
		return "half a second after a dash, dash left the hero in %s; expected DASH" % later
	return ""


# Step 12's code, and from step 14 the Dash and Stun nodes.
func test_s12_s12_hits_do_not_hurt_during_a_dash() -> Variant:
	return await _hits_do_not_hurt_during_a_dash()


func test_s14_hits_do_not_hurt_during_a_dash() -> Variant:
	return await _hits_do_not_hurt_during_a_dash()


func _hits_do_not_hurt_during_a_dash() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	hero.position = Vector2(60, 128)
	await _wait_physics(4)
	await _tap(&"dash")
	await get_tree().physics_frame
	hero.get_node("Hurtbox").call("take_hit", 1, hero.global_position + Vector2(10, 0))
	await get_tree().physics_frame
	var health := _health()
	var state := _state(hero)
	level.free()
	_set_health(MAX_HEALTH)
	if health != MAX_HEALTH or state != "DASH":
		return "a hit during a dash left %d hearts and the hero in %s; expected %d and DASH" % [
				health, state, MAX_HEALTH]
	return ""


# Step 12's code, and from step 14 the Dash and Stun nodes.
func test_s12_s12_a_heavy_hit_stuns_with_stars() -> Variant:
	return await _a_heavy_hit_stuns_with_stars()


func test_s14_a_heavy_hit_stuns_with_stars() -> Variant:
	return await _a_heavy_hit_stuns_with_stars()


func _a_heavy_hit_stuns_with_stars() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	var stars := hero.get_node_or_null("Stars") as AnimatedSprite2D
	if stars == null:
		level.free()
		return "Hero needs Stars: an AnimatedSprite2D with assets/art/forest_effects.tres"
	hero.position = Vector2(150, 128)
	await _wait_physics(4)
	_heavy_hit(hero)
	await get_tree().physics_frame
	var health := _health()
	var state := _state(hero)
	var playing := _playing(hero)
	var shown := stars.visible and stars.is_playing() and stars.animation == &"stars"
	await _wait_physics(STUN_FRAMES - 6)
	var still := _state(hero)
	await _wait_physics(12)
	var after := _state(hero)
	var hidden := not stars.visible
	level.free()
	_set_health(MAX_HEALTH)
	if health != MAX_HEALTH - 1 or state != "STUN" or playing != "stun":
		return "a heavy hit left %d hearts and the hero in %s playing %s; expected %d, STUN playing stun" % [
				health, state, playing, MAX_HEALTH - 1]
	if not shown:
		return "the stars don't show and play while the hero is stunned"
	if still != "STUN" or after != "IDLE" or not hidden:
		return "a stun went %s at 1.1 s and %s at 1.3 s (stars hidden: %s); expected STUN, then IDLE, stars gone" % [
				still, after, hidden]
	return ""


# Step 12's code, and from step 14 the Dash and Stun nodes.
func test_s12_s12_pressing_buttons_shakes_off_a_stun() -> Variant:
	return await _pressing_buttons_shakes_off_a_stun()


func test_s14_pressing_buttons_shakes_off_a_stun() -> Variant:
	return await _pressing_buttons_shakes_off_a_stun()


func _pressing_buttons_shakes_off_a_stun() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	hero.position = Vector2(150, 128)
	await _wait_physics(4)
	_heavy_hit(hero)
	for i in 4:
		await _tap(&"attack")
		await _wait_physics(2)
	await _wait_physics(30)
	var state := _state(hero)
	level.free()
	_set_health(MAX_HEALTH)
	if state != "IDLE":
		return "four presses of attack and 0.7 s after a heavy hit the hero is in %s; expected IDLE" % state
	return ""


func test_s12_the_dummy_swings_heavy_every_third_time() -> Variant:
	var level := await _open_level(true)
	var dummy := level.get_node("Dummy")
	dummy.set("swing_every", 0.1)
	var sprite := dummy.get_node("Sprite") as AnimatedSprite2D
	var swings: Array[String] = []
	var last := sprite.animation
	for i in 360:
		await get_tree().physics_frame
		if sprite.animation != last:
			last = sprite.animation
			if last != &"still":
				swings.append(String(last))
		if swings.size() == 6:
			break
	level.free()
	var expected: Array[String] = ["swing", "swing", "heavy", "swing", "swing", "heavy"]
	if swings != expected:
		return "the dummy's swings went %s; expected %s" % [swings, expected]
	return ""


# Step 12's code, and from step 14 the Dash and Stun nodes.
func test_s12_s12_the_dummys_heavy_swing_stuns() -> Variant:
	return await _the_dummys_heavy_swing_stuns()


func test_s14_the_dummys_heavy_swing_stuns() -> Variant:
	return await _the_dummys_heavy_swing_stuns()


func _the_dummys_heavy_swing_stuns() -> Variant:
	var level := await _open_level(true)
	level.get_node("Dummy").set("heavy_every", 1)
	var hero := level.get_node("Hero") as CharacterBody2D
	hero.position = BY_THE_DUMMY
	var state := ""
	for i in 240:
		await get_tree().physics_frame
		if _health() < MAX_HEALTH:
			await get_tree().physics_frame
			state = _state(hero)
			break
	level.free()
	_set_health(MAX_HEALTH)
	if state != "STUN":
		return "the dummy's heavy swing left the hero in '%s'; expected STUN" % state
	return ""


# Step 13: one node per state ------------------------------------------------

const FIRST_STATES: PackedStringArray = ["Idle", "Run", "Jump", "Fall", "Attack", "Hurt", "Dead"]
const STATE_FUNCTIONS: PackedStringArray = ["enter", "exit", "handle_input", "physics_update"]


func test_s13_the_states_are_nodes_under_a_machine() -> Variant:
	var hero := (load(HERO_SCENE) as PackedScene).instantiate()
	var machine := hero.get_node_or_null("Machine")
	var err := ""
	if machine == null or not machine.has_method("transition_to") or not machine.has_signal("state_changed"):
		err = "Hero needs a Machine: a Node with scripts/state_machine.gd"
	else:
		var initial := machine.get("initial_state") as Node
		if initial == null or initial.name != &"Idle":
			err = "Machine's Initial State must be Idle"
		for state_name in FIRST_STATES:
			# From step 16 some states sit under a parent state.
			var state := machine.find_child(state_name, true, false)
			if state == null:
				err = "Machine needs a child state named %s" % state_name
				break
			for function in STATE_FUNCTIONS:
				if not state.has_method(function):
					err = "Machine > %s has no %s(): its script must extend HeroState" % [state_name, function]
		for child in machine.get_children():
			if not child.has_method("physics_update"):
				err = "Machine > %s is not a State: every child of a machine must be one" % child.name
	if hero.has_method("change_state") or "state" in hero:
		err = "hero.gd still has its own state: the machine holds it now"
	hero.free()
	return err


func test_s13_the_machine_reports_each_change() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	var machine := hero.get_node("Machine")
	hero.position = Vector2(150, 128)
	await _wait_physics(4)
	var seen: Array[String] = []
	var record := func(state_name: StringName) -> void: seen.append(String(state_name))
	machine.connect(&"state_changed", record)
	Input.action_press(&"jump")
	await _wait_physics(8)
	Input.action_release(&"jump")
	await _wait_physics(50)
	var current := String((machine.get("state") as Node).name)
	machine.disconnect(&"state_changed", record)
	var label := _state(hero)
	level.free()
	var expected: Array[String] = ["Jump", "Fall", "Idle"]
	if seen != expected:
		return "a jump made the machine report %s; expected %s" % [seen, expected]
	if current != "Idle" or label != "IDLE":
		return "after landing the machine is in %s and the label reads %s; expected Idle and IDLE" % [current, label]
	return ""


# Step 14: dash and stun as nodes ----------------------------------------------

func test_s14_dash_and_stun_are_state_nodes() -> Variant:
	var hero := (load(HERO_SCENE) as PackedScene).instantiate()
	var dash := hero.get_node_or_null("Machine/Dash")
	var cooldown := hero.get_node_or_null("Machine/Dash/Cooldown") as Timer
	var stun := hero.get_node_or_null("Machine/Stun")
	var err := ""
	if dash == null or not dash.has_method("can_enter"):
		err = "Machine needs a Dash state, with scripts/hero_states/dash.gd"
	elif cooldown == null or not cooldown.one_shot or not is_equal_approx(cooldown.wait_time, 0.4) \
			or cooldown.process_callback != Timer.TIMER_PROCESS_PHYSICS:
		err = "Dash needs a Timer named Cooldown: One Shot, Wait Time 0.4, Process Callback Physics"
	elif stun == null or not (stun.get("stars") is AnimatedSprite2D):
		err = "Machine needs a Stun state, with scripts/hero_states/stun.gd and Stars assigned"
	hero.free()
	return err


func test_s14_a_dash_does_not_cancel_a_stun() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	hero.position = Vector2(150, 128)
	await _wait_physics(4)
	_heavy_hit(hero)
	await _wait_physics(3)
	await _tap(&"dash")
	await get_tree().physics_frame
	var state := _state(hero)
	level.free()
	_set_health(MAX_HEALTH)
	if state != "STUN":
		return "pressing dash while stunned put the hero in %s; a stun can't be dashed out of" % state
	return ""


# Step 15: rules for adding states safely -------------------------------------

## Where each of the hero's states may go, from the outline's table. Hurt,
## Stun and Dead are open from anywhere, on the machine.
const HERO_RULES := {
	&"Idle": [&"Run", &"Jump", &"Fall", &"Attack", &"Dash"],
	&"Run": [&"Idle", &"Jump", &"Fall", &"Attack", &"Dash"],
	&"Jump": [&"Fall", &"Attack", &"Dash"],
	&"Fall": [&"Jump", &"Idle", &"Run", &"Attack", &"Dash"],
	&"Attack": [&"Idle", &"Run", &"Fall"],
	&"Dash": [&"Idle", &"Run", &"Fall"],
	&"Hurt": [&"Idle", &"Run", &"Fall"],
	&"Stun": [&"Idle", &"Run", &"Fall"],
	&"Dead": [],
}
const FROM_ANYWHERE: Array[StringName] = [&"Hurt", &"Stun", &"Dead"]
const TIMED_STATES: Array[StringName] = [&"Jump", &"Attack", &"Dash", &"Hurt", &"Stun"]


func _same_names(a: Array, b: Array) -> bool:
	var x := a.duplicate()
	var y := b.duplicate()
	x.sort()
	y.sort()
	return x == y


# Every state under a machine, parent states included, at any depth.
func _states_under(node: Node) -> Array[Node]:
	var found: Array[Node] = []
	for child in node.get_children():
		if child.has_method("physics_update"):
			found.append(child)
			found.append_array(_states_under(child))
	return found


func test_s15_every_state_lists_real_states() -> Variant:
	var hero := (load(HERO_SCENE) as PackedScene).instantiate()
	var machine := hero.get_node("Machine")
	var err := ""
	if not _same_names(machine.get("from_anywhere"), FROM_ANYWHERE):
		err = "Machine's From Anywhere is %s; expected %s" % [machine.get("from_anywhere"), FROM_ANYWHERE]
	for state in _states_under(machine):
		if err != "":
			break
		# A state's own list, and from step 16 its parent state's.
		var goes_to: Array = (state.get("goes_to") as Array).duplicate()
		if state.get_parent() != machine:
			goes_to.append_array(state.get_parent().get("goes_to"))
		for target: StringName in goes_to:
			if machine.find_child(target, true, false) == null:
				err = "%s may go to %s, but the machine has no such state" % [state.name, target]
		var missing: Array = []
		if HERO_RULES.has(state.name):
			missing = (HERO_RULES[state.name] as Array).filter(func(t: StringName) -> bool: return t not in goes_to)
		if err == "" and not missing.is_empty():
			err = "%s may go to %s; it also needs %s" % [state.name, goes_to, missing]
		var limit: float = state.get("time_limit")
		var fallback: StringName = state.get("fallback")
		if err == "" and (state.name in TIMED_STATES) != (limit > 0.0):
			err = "%s has a time limit of %.2f s; Jump, Attack, Dash, Hurt and Stun need one, the others none" % [
					state.name, limit]
		elif err == "" and limit > 0.0 and fallback not in goes_to:
			err = "%s's fallback, '%s', must be one of the states it goes to" % [state.name, fallback]
	hero.free()
	return err


func test_s15_a_change_not_on_the_list_is_refused() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	var machine := hero.get_node("Machine")
	hero.position = Vector2(150, 128)
	await _wait_physics(4)
	await _tap(&"attack")
	await _wait_physics(2)
	machine.call("transition_to", &"Jump")
	await get_tree().physics_frame
	var state := _state(hero)
	level.free()
	if state != "ATTACK":
		return "Attack may not go to Jump, but transition_to(\"Jump\") left the hero in %s" % state
	return ""


func test_s15_the_watchdog_ends_a_state_that_outstays_its_limit() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	hero.get_node("Machine/Attack").set("time_limit", 0.1)
	hero.position = Vector2(150, 128)
	await _wait_physics(4)
	await _tap(&"attack")
	await _wait_physics(4)
	var during := _state(hero)
	await _wait_physics(5)
	var after := _state(hero)
	level.free()
	if during != "ATTACK" or after != "IDLE":
		return "with a 0.1 s limit, a 0.35 s swing went %s, then %s; the watchdog should send it to IDLE" % [
				during, after]
	return ""


func test_s15_the_history_keeps_the_last_eight_states() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	var machine := hero.get_node("Machine")
	var overlay := level.get_node_or_null("StateOverlay") as CanvasLayer
	if overlay == null:
		level.free()
		return "the level needs the StateOverlay scene"
	hero.position = Vector2(150, 128)
	await _wait_physics(4)
	for i in 3:
		Input.action_press(&"jump")
		await _wait_physics(8)
		Input.action_release(&"jump")
		await _wait_physics(50)
	await _tap(&"show_states")
	await _wait_physics(2)
	var history: Array = machine.get("history")
	var names: Array[String] = []
	for entry: Dictionary in history:
		names.append(String(entry["name"]))
	var first_time: float = history[0]["time"]
	var shown := overlay.visible
	var text := ""
	for label in overlay.find_children("*", "Label", true, false):
		text += (label as Label).text + "\n"
	await _tap(&"show_states")
	level.free()
	var expected: Array[String] = ["Fall", "Idle", "Jump", "Fall", "Idle", "Jump", "Fall", "Idle"]
	if names != expected:
		return "after three jumps the history is %s; expected the last eight, %s" % [names, expected]
	if first_time <= 0.1:
		return "the oldest entry in the history lasted %.2f s; each entry keeps how long its state lasted" % first_time
	if not shown or not text.contains("Hero Machine") or not text.contains("> Idle"):
		return "F3 must show the overlay with 'Hero Machine' and '> Idle' for the current state; it shows:\n%s" % text
	return ""


# Step 16: parent states ------------------------------------------------------

const PARENT_RULES := {
	&"Grounded": [&"Jump", &"Fall", &"Attack", &"Dash"],
	&"Idle": [&"Run"],
	&"Run": [&"Idle"],
	&"Airborne": [&"Attack", &"Dash", &"Idle", &"Run"],
	&"Jump": [&"Fall"],
	&"Fall": [&"Jump"],
}


func test_s16_grounded_and_airborne_hold_their_children() -> Variant:
	var hero := (load(HERO_SCENE) as PackedScene).instantiate()
	var err := ""
	for path in ["Machine/Grounded/Idle", "Machine/Grounded/Run", "Machine/Airborne/Jump", "Machine/Airborne/Fall"]:
		var state := hero.get_node_or_null(NodePath(path))
		if state == null or not state.has_method("physics_update"):
			err = "the hero needs the state %s" % path
			break
		if not state.get_parent().has_method("physics_update"):
			err = "%s must be a state: give it a script that inherits HeroState" % state.get_parent().name
			break
	for state_name: StringName in PARENT_RULES:
		var state := hero.find_child(state_name, true, false)
		if err == "" and state != null:
			# Guard joins Grounded's list in step 20.
			var own := (state.get("goes_to") as Array).filter(func(n: StringName) -> bool: return n != &"Guard")
			if not _same_names(own, PARENT_RULES[state_name]):
				err = "%s's own Goes To is %s; expected %s" % [state_name, state.get("goes_to"), PARENT_RULES[state_name]]
	hero.free()
	return err


func test_s16_a_child_uses_its_parents_rules() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	var machine := hero.get_node("Machine")
	hero.position = Vector2(150, 128)
	await _wait_physics(4)
	# Idle's own list has only Run; Grounded's has Dash.
	machine.call("transition_to", &"Dash")
	await get_tree().physics_frame
	var dashed := _state(hero)
	await _wait_physics(40)
	Input.action_press(&"jump")
	await _wait_physics(4)
	# Neither Jump nor Airborne may go to Jump.
	machine.call("transition_to", &"Jump")
	var history_size: int = (machine.get("history") as Array).size()
	await get_tree().physics_frame
	var rising := _state(hero)
	var unchanged := (machine.get("history") as Array).size() == history_size
	Input.action_release(&"jump")
	level.free()
	if dashed != "DASH":
		return "Idle may go to Dash through Grounded, but transition_to(\"Dash\") left the hero in %s" % dashed
	if rising != "JUMP" or not unchanged:
		return "Jump may not go to Jump, but transition_to(\"Jump\") changed the state (now %s)" % rising
	return ""


func test_s16_the_children_keep_only_their_own_code() -> Variant:
	var err := ""
	for file in ["idle", "run", "jump"]:
		var source := (load("res://scripts/hero_states/%s.gd" % file) as Script).source_code
		if source.contains("func handle_input"):
			err = "%s.gd still reads the buttons; its parent state does that now" % file
	for file in ["jump", "fall"]:
		var source := (load("res://scripts/hero_states/%s.gd" % file) as Script).source_code
		if err == "" and (source.contains("hero.steer(") or source.contains("hero.fall(")):
			err = "%s.gd still steers or falls; Airborne does that now" % file
	return err


# Step 17: two machines at once -----------------------------------------------

func _invincibility(hero: Node) -> String:
	var machine := hero.get_node("Invincibility")
	return String((machine.get("state") as Node).name)


func test_s17_invincibility_is_a_second_machine() -> Variant:
	var hero := (load(HERO_SCENE) as PackedScene).instantiate()
	var machine := hero.get_node_or_null("Invincibility")
	var err := ""
	if machine == null or not machine.has_method("transition_to"):
		err = "Hero needs a second machine named Invincibility, with scripts/state_machine.gd"
	elif machine.get_node_or_null("Vulnerable") == null or machine.get_node_or_null("Invincible") == null:
		err = "Invincibility needs two states: Vulnerable and Invincible"
	elif (machine.get("initial_state") as Node).name != &"Vulnerable":
		err = "Invincibility's Initial State must be Vulnerable"
	elif (machine.get_node("Invincible").get("doll") as Node).name != &"Doll":
		err = "Invincible's Doll must be the hero's Doll"
	elif "invincible" in hero:
		err = "hero.gd still keeps its own invincible time: the second machine holds it now"
	hero.free()
	return err


func test_s17_a_hurt_asks_for_0_8_seconds() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	hero.position = Vector2(150, 128)
	await _wait_physics(4)
	var before := _invincibility(hero)
	hero.get_node("Hurtbox").call("take_hit", 1, hero.global_position + Vector2(10, 0))
	var at_once := _invincibility(hero)
	await _wait_physics(42)
	var at_0_7 := _invincibility(hero)
	await _wait_physics(12)
	var at_0_9 := _invincibility(hero)
	var shown := (hero.get_node("Doll") as CanvasItem).visible
	level.free()
	_set_health(MAX_HEALTH)
	var seen: Array[String] = [before, at_once, at_0_7, at_0_9]
	var expected: Array[String] = ["Vulnerable", "Invincible", "Invincible", "Vulnerable"]
	if seen != expected:
		return "before a hit, at once, 0.7 s and 0.9 s later the second machine was in %s; expected %s" % [
				seen, expected]
	if not shown:
		return "the doll stays hidden after the blinking ends"
	return ""


func test_s17_a_dash_asks_for_its_own_time() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	hero.position = Vector2(60, 128)
	await _wait_physics(4)
	await _tap(&"dash")
	await _wait_physics(2)
	var during := _invincibility(hero)
	await _wait_physics(14)
	var after := _invincibility(hero)
	level.free()
	if during != "Invincible" or after != "Vulnerable":
		return "a dash left the second machine in %s, and 0.27 s later in %s; expected Invincible, then Vulnerable" % [
				during, after]
	return ""


func test_s17_a_longer_ask_extends_it() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	await _wait_physics(4)
	hero.call("make_invincible", 0.2)
	await _wait_physics(6)
	hero.call("make_invincible", 1.0)
	await _wait_physics(24)
	hero.call("make_invincible", 0.1)
	await _wait_physics(24)
	var at_0_9 := _invincibility(hero)
	await _wait_physics(18)
	var at_1_2 := _invincibility(hero)
	level.free()
	if at_0_9 != "Invincible" or at_1_2 != "Vulnerable":
		return "asks of 0.2, 1.0 (0.1 s later) and 0.1 s gave %s at 0.9 s and %s at 1.2 s; expected Invincible, then Vulnerable" % [
				at_0_9, at_1_2]
	return ""


# Makes the hero invincible and hits them: neither the health nor the hero's
# state may change.
func _hit_while_invincible(hero: Node2D) -> String:
	var state := _state(hero)
	hero.call("make_invincible", 0.5)
	hero.get_node("Hurtbox").call("take_hit", 1, hero.global_position + Vector2(10, 0))
	if _health() != MAX_HEALTH - 1 or _state(hero) != state:
		return "an invincible hit in %s left %d hearts and the hero in %s" % [state, _health(), _state(hero)]
	return ""


func test_s17_no_state_takes_a_hit_while_invincible() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	hero.position = Vector2(150, 128)
	await _wait_physics(4)
	# One hit first, so that every later one would show.
	hero.get_node("Hurtbox").call("take_hit", 1, hero.global_position + Vector2(10, 0))
	await _wait_physics(60)
	var errors: Array[String] = []
	var seen: Array[String] = [_state(hero)]
	errors.append(_hit_while_invincible(hero))
	Input.action_press(&"move_right")
	await _wait_physics(3)
	seen.append(_state(hero))
	errors.append(_hit_while_invincible(hero))
	Input.action_release(&"move_right")
	Input.action_press(&"jump")
	await _wait_physics(3)
	seen.append(_state(hero))
	errors.append(_hit_while_invincible(hero))
	Input.action_release(&"jump")
	await _wait_physics(20)
	seen.append(_state(hero))
	errors.append(_hit_while_invincible(hero))
	await _wait_physics(40)
	await _tap(&"attack")
	await _wait_physics(2)
	seen.append(_state(hero))
	errors.append(_hit_while_invincible(hero))
	await _wait_physics(40)
	await _tap(&"dash")
	await _wait_physics(2)
	seen.append(_state(hero))
	errors.append(_hit_while_invincible(hero))
	await _wait_physics(50)
	_heavy_hit(hero)
	_set_health(MAX_HEALTH - 1)
	await _wait_physics(2)
	seen.append(_state(hero))
	errors.append(_hit_while_invincible(hero))
	level.free()
	_set_health(MAX_HEALTH)
	var expected: Array[String] = ["IDLE", "RUN", "JUMP", "FALL", "ATTACK", "DASH", "STUN"]
	if seen != expected:
		return "the test meant to try %s but the hero was in %s" % [expected, seen]
	for error in errors:
		if error != "":
			return error
	return ""


func test_s17_a_fall_into_the_pit_comes_back() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	var start := hero.position
	hero.position = Vector2(248, 100)
	var back := false
	for i in 90:
		await get_tree().physics_frame
		if hero.position.distance_to(start) < 1.0:
			back = true
			break
	await get_tree().physics_frame
	var health := _health()
	var invincible := _invincibility(hero)
	level.free()
	_set_health(MAX_HEALTH)
	if not back:
		return "a second and a half after falling into the pit the hero isn't back at the start, %s" % start
	if health != MAX_HEALTH - 1 or invincible != "Invincible":
		return "after the fall the hero has %d hearts and the second machine is in %s; expected %d and Invincible" % [
				health, invincible, MAX_HEALTH - 1]
	return ""


# --- Step 18: the AnimationTree follows the states ---

const TREE_ANIMATIONS: PackedStringArray = [
	"idle", "run", "jump", "fall", "land", "attack", "hurt", "dash", "stun", "dead",
]
## The states that start their animation at once, whatever is playing.
const CUTTING_IN: PackedStringArray = ["Hurt", "Stun", "Dead"]


func test_s18_an_animation_tree_plays_the_hero() -> Variant:
	var hero := (load(HERO_SCENE) as PackedScene).instantiate()
	var tree := hero.get_node_or_null("Tree") as AnimationTree
	var err := ""
	if tree == null:
		err = "Hero needs an AnimationTree named Tree"
	elif tree.anim_player != NodePath("../Animator"):
		err = "Tree's Anim Player is '%s'; set it to Animator" % tree.anim_player
	elif tree.callback_mode_process != AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_PHYSICS:
		err = "set Tree's Callback Mode > Process to Physics, so it runs in step with the states"
	elif not tree.active:
		err = "switch Tree's Active on"
	elif not tree.tree_root is AnimationNodeStateMachine:
		err = "Tree's Tree Root must be a new AnimationNodeStateMachine"
	else:
		var root := tree.tree_root as AnimationNodeStateMachine
		for anim_name in TREE_ANIMATIONS:
			var node := root.get_node(anim_name) as AnimationNodeAnimation if root.has_node(anim_name) else null
			if node == null or node.animation != StringName(anim_name):
				err = "the tree's state machine needs %s, playing the %s animation: right-click > Add Animation > %s" % [
						anim_name, anim_name, anim_name]
				break
	hero.free()
	return err


func test_s18_landing_goes_through_land() -> Variant:
	var hero := (load(HERO_SCENE) as PackedScene).instantiate()
	var tree := hero.get_node_or_null("Tree") as AnimationTree
	var root := tree.tree_root as AnimationNodeStateMachine if tree != null else null
	var err := ""
	if root == null:
		err = "Hero needs an AnimationTree named Tree with a state machine"
	else:
		var found := {}
		for i in root.get_transition_count():
			var key := "%s>%s" % [root.get_transition_from(i), root.get_transition_to(i)]
			found[key] = root.get_transition(i)
			if root.get_transition(i).xfade_time != 0.0:
				err = "the transition %s has Xfade Time %.2f; pixel frames can't be blended, so set it to 0" % [
						key.replace(">", " to "), root.get_transition(i).xfade_time]
		var start := found.get("Start>idle") as AnimationNodeStateMachineTransition
		var fall_land := found.get("fall>land") as AnimationNodeStateMachineTransition
		var land_idle := found.get("land>idle") as AnimationNodeStateMachineTransition
		if err != "":
			pass
		elif start == null or start.advance_mode != AnimationNodeStateMachineTransition.ADVANCE_MODE_AUTO:
			err = "the tree needs a transition from Start to idle, Advance Mode Auto"
		elif fall_land == null or fall_land.advance_mode == AnimationNodeStateMachineTransition.ADVANCE_MODE_DISABLED:
			err = "the tree needs a transition from fall to land, Immediate, Advance Mode Enabled"
		elif land_idle == null or land_idle.switch_mode != AnimationNodeStateMachineTransition.SWITCH_MODE_AT_END \
				or land_idle.advance_mode != AnimationNodeStateMachineTransition.ADVANCE_MODE_AUTO:
			err = "the tree needs a transition from land to idle, Switch Mode At End, Advance Mode Auto"
	hero.free()
	return err


func test_s18_each_state_names_its_animation() -> Variant:
	var hero := (load(HERO_SCENE) as PackedScene).instantiate()
	var err := ""
	for state in _states_under(hero.get_node("Machine")):
		# Parent states are never current and show nothing.
		if not _states_under(state).is_empty():
			continue
		var expected := String(state.name).to_lower()
		var named: Variant = state.get("animation")
		if named == null:
			err = "%s has no Animation property: add @export var animation to hero_state.gd" % state.name
		elif named != StringName(expected):
			err = "Machine > %s's Animation is '%s'; set it to %s" % [state.name, named, expected]
		elif state.get("cuts_in") != (String(state.name) in CUTTING_IN):
			err = "Machine > %s: Cuts In should be %s" % [state.name, "on" if String(state.name) in CUTTING_IN else "off"]
		if err != "":
			break
	hero.free()
	return err


# Drops the hero from `at` with `actions` held; returns [state, animation]
# one frame after it lands and again 0.2 s later, when land has played.
func _drop(at: Vector2, actions: Array[StringName]) -> Array:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	await _wait_physics(20)
	hero.position = at
	for action in actions:
		Input.action_press(action)
	for i in 90:
		await get_tree().physics_frame
		if hero.is_on_floor():
			break
	await get_tree().physics_frame
	var seen := [_state(hero), _playing(hero)]
	await _wait_physics(12)
	seen.append_array([_state(hero), _playing(hero)])
	for action in actions:
		Input.action_release(action)
	level.free()
	return seen


func test_s18_a_landing_crouches_before_idle() -> Variant:
	var seen := await _drop(Vector2(130, 96), [])
	if seen.slice(0, 2) != ["IDLE", "land"]:
		return "just after landing the hero is in %s playing %s; expected IDLE playing land: travel() goes from fall to idle through land" % seen.slice(0, 2)
	if seen.slice(2) != ["IDLE", "idle"]:
		return "0.2 s after landing the hero is in %s playing %s; expected IDLE playing idle: land goes on to idle At End" % seen.slice(2)
	return ""


func test_s18_a_landing_on_the_run_does_not_stop() -> Variant:
	var seen := await _drop(Vector2(110, 96), [&"move_right"])
	if seen.slice(0, 2) != ["RUN", "run"]:
		return "landing with the stick held, the hero is in %s playing %s; expected RUN playing run, with no crouch" % seen.slice(0, 2)
	return ""


func test_s18_a_second_stun_starts_its_animation_again() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	if not hero.has_node("Tree"):
		level.free()
		return "Hero needs an AnimationTree named Tree"
	hero.position = Vector2(130, 128)
	await _wait_physics(20)
	_heavy_hit(hero)
	await _wait_physics(18)
	var before := _playback(hero).get_current_play_position()
	_heavy_hit(hero)
	await _wait_physics(2)
	var state := _state(hero)
	var playing := _playing(hero)
	var after := _playback(hero).get_current_play_position()
	level.free()
	_set_health(MAX_HEALTH)
	if state != "STUN" or playing != "stun":
		return "after a second heavy hit the hero is in %s playing %s; expected STUN playing stun" % [state, playing]
	if before < 0.2:
		return "0.3 s into a stun the stun animation is at %.2f s; expected about 0.3" % before
	if after > 0.1:
		return "a second heavy hit left the stun animation at %.2f s; it should start again from its first frame (Stun's Cuts In)" % after
	return ""


# --- Step 19: hit frames, sounds and a dash trail ---

func test_s19_the_sword_hurts_only_on_the_swing_frames() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	var sword := hero.get_node("Doll/SwordHitbox") as Area2D
	await _wait_physics(20)
	await _tap(&"attack")
	var on: Array[int] = []
	for i in 24:
		await get_tree().physics_frame
		if sword.monitoring:
			on.append(i)
	level.free()
	# The swing frames show from 0.08 s to 0.22 s of the 0.35 s swing.
	if on.is_empty():
		return "the sword never hurt during a swing"
	if on[0] < 4 or on[-1] > 16 or on.size() > 11:
		return "the sword hurt on physics frames %s of a 21-frame swing; expected only on the swing frames, about frames 5 to 14" % [on]
	return ""


func _heard(hero: Node) -> String:
	var player := hero.get_node("Sound") as AudioStreamPlayer
	if player.stream == null or not player.playing:
		return ""
	return player.stream.resource_path.get_file().get_basename()


func test_s19_the_hero_jumps_lands_swings_and_dashes_aloud() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	await _wait_physics(20)
	var heard: Array[String] = [_heard(hero)]
	Input.action_press(&"jump")
	await _wait_physics(2)
	heard.append(_heard(hero))
	await _wait_physics(10)
	Input.action_release(&"jump")
	for i in 90:
		await get_tree().physics_frame
		if hero.is_on_floor():
			break
	await _wait_physics(2)
	heard.append(_heard(hero))
	await _wait_physics(20)
	await _tap(&"attack")
	await get_tree().physics_frame
	heard.append(_heard(hero))
	await _wait_physics(40)
	await _tap(&"dash")
	await get_tree().physics_frame
	heard.append(_heard(hero))
	level.free()
	var expected: Array[String] = ["", "sfx_jump", "sfx_land", "sfx_swing", "sfx_dash"]
	if heard != expected:
		return "standing still, jumping, landing, swinging and dashing played %s; expected %s (a level starts quietly)" % [heard, expected]
	return ""


func test_s19_the_dummy_knocks_when_struck() -> Variant:
	var level := await _open_level(true)
	var dummy := level.get_node("Dummy") as Node2D
	var sound := dummy.get_node_or_null("Sound") as AudioStreamPlayer
	if sound == null:
		level.free()
		return "Dummy needs an AudioStreamPlayer named Sound"
	dummy.get_node("Hurtbox").call("take_hit", 1, dummy.global_position + Vector2(-10, 0))
	var playing := sound.playing
	var file := sound.stream.resource_path.get_file() if sound.stream != null else "nothing"
	var bus := sound.bus
	level.free()
	if file != "sfx_hit.wav" or bus != &"SFX":
		return "the dummy's Sound plays %s on bus %s; expected sfx_hit.wav on SFX" % [file, bus]
	if not playing:
		return "the sword struck the dummy and its Sound didn't play"
	return ""


# The level's children that are copies of the hero's doll.
func _afterimages(level: Node) -> Array[Node]:
	var found: Array[Node] = []
	for child in level.get_children():
		if child.has_node("Body") and child.get("cell") != null:
			found.append(child)
	return found


func test_s19_a_dash_leaves_fading_afterimages() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	await _wait_physics(20)
	await _tap(&"dash")
	# Near the end of the 0.18 s dash: one copy from each 0.04 s.
	await _wait_physics(11)
	var copies := _afterimages(level)
	var count := copies.size()
	var faded := copies.all(func(c: Node) -> bool: return (c as CanvasItem).modulate.a < 1.0)
	var swordless := copies.all(func(c: Node) -> bool: return not c.has_node("SwordHitbox"))
	var behind := copies.all(func(c: Node) -> bool: return c.get_index() < hero.get_index())
	await _wait_physics(40)
	var left := _afterimages(level).size()
	level.free()
	if count < 3:
		return "a dash left %d copies of the doll in the level; expected one every 0.04 s" % count
	if not faded:
		return "an afterimage isn't fading: tween its modulate:a to 0"
	if not swordless:
		return "an afterimage still has the SwordHitbox: free it from the copy"
	if not behind:
		return "an afterimage is in front of the hero: move it to the hero's index"
	if left > 0:
		return "%d afterimages are still there 0.8 s after the dash; free each when it has faded" % left
	return ""


# --- Step 20: Guard, added by the checklist ---

func test_s20_guard_is_a_grounded_state() -> Variant:
	var hero := (load(HERO_SCENE) as PackedScene).instantiate()
	var guard := hero.get_node_or_null("Machine/Grounded/Guard")
	var grounded := hero.get_node_or_null("Machine/Grounded")
	var tree := hero.get_node_or_null("Tree") as AnimationTree
	var err := ""
	if guard == null or not guard.has_method("physics_update"):
		err = "the hero needs a Guard state under Machine > Grounded, with a script that inherits HeroState"
	elif not _same_names(guard.get("goes_to"), [&"Idle", &"Run"]):
		err = "Guard's Goes To is %s; expected Idle and Run (Grounded adds the rest)" % [guard.get("goes_to")]
	elif not (&"Guard" in (grounded.get("goes_to") as Array)):
		err = "Grounded's Goes To needs Guard, so Idle and Run may go to it"
	elif guard.get("time_limit") != 0.0:
		err = "Guard ends when the button is let go, not by itself: leave its Time Limit at 0"
	elif tree == null or not (tree.tree_root as AnimationNodeStateMachine).has_node(&"guard"):
		err = "the AnimationTree needs a guard node: right-click > Add Animation > guard"
	hero.free()
	return err


func test_s20_holding_guard_raises_the_shield() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	await _wait_physics(20)
	Input.action_press(&"guard")
	await _wait_physics(20)
	var held := [_state(hero), _playing(hero)]
	Input.action_release(&"guard")
	await _wait_physics(3)
	var let_go := _state(hero)
	level.free()
	if held != ["GUARD", "guard"]:
		return "holding guard, the hero is in %s playing %s; expected GUARD playing guard" % held
	if let_go != "IDLE":
		return "letting go of guard left the hero in %s; expected IDLE" % let_go
	return ""


# Guards facing right, takes a heavy hit from `side` pixels to the right
# (negative: to the left), and returns [state, hearts, how far the hero
# moved, the sound playing] 10 frames later.
func _guarded_hit(side: float) -> Array:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	hero.position = Vector2(130, 128)
	await _wait_physics(20)
	hero.set("facing", 1)
	Input.action_press(&"guard")
	await _wait_physics(10)
	var x := hero.position.x
	hero.get_node("Hurtbox").call("take_hit", 1, hero.global_position + Vector2(side, 0), true)
	await _wait_physics(10)
	var result := [_state(hero), _health(), hero.position.x - x, _heard(hero)]
	Input.action_release(&"guard")
	level.free()
	_set_health(MAX_HEALTH)
	return result


func test_s20_guard_blocks_a_hit_from_the_front() -> Variant:
	var seen := await _guarded_hit(10.0)
	if seen[0] != "GUARD" or seen[1] != MAX_HEALTH:
		return "a heavy hit on the shield left the hero in %s with %d hearts; expected GUARD with %d" % [seen[0], seen[1], MAX_HEALTH]
	if seen[2] > -3.0:
		return "a blocked hit moved the hero %.1f px; expected a push back, away from the hit" % seen[2]
	if seen[3] != "sfx_guard":
		return "a blocked hit played '%s'; expected sfx_guard" % seen[3]
	return ""


func test_s20_a_hit_from_behind_still_stuns() -> Variant:
	var seen := await _guarded_hit(-10.0)
	if seen[0] != "STUN" or seen[1] != MAX_HEALTH - 1:
		return "a heavy hit from behind left the guarding hero in %s with %d hearts; expected STUN with %d" % [seen[0], seen[1], MAX_HEALTH - 1]
	return ""


func test_s20_guard_keeps_groundeds_buttons() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	await _wait_physics(20)
	Input.action_press(&"guard")
	await _wait_physics(10)
	await _tap(&"jump")
	await get_tree().physics_frame
	var state := _state(hero)
	Input.action_release(&"guard")
	level.free()
	if state != "JUMP":
		return "jump pressed behind the shield left the hero in %s; expected JUMP, from Grounded" % state
	return ""


func test_s20_a_held_guard_goes_up_once_the_hero_is_free() -> Variant:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	await _wait_physics(20)
	# Guard pressed during a stagger, and held: up as soon as it ends.
	hero.get_node("Hurtbox").call("take_hit", 1, hero.global_position + Vector2(10, 0), false)
	await _wait_physics(2)
	var hurt := _state(hero)
	Input.action_press(&"guard")
	await _wait_physics(60)
	var after := _state(hero)
	var guards := 0
	for entry: Dictionary in hero.get_node("Machine").get("history"):
		if entry["name"] == &"Guard":
			guards += 1
	Input.action_release(&"guard")
	level.free()
	_set_health(MAX_HEALTH)
	if hurt != "HURT":
		return "a hit from the dummy's side left the hero in %s; expected HURT" % hurt
	if after != "GUARD":
		return "guard held through a stagger left the hero in %s once it ended; expected GUARD: Grounded checks whether guard is held, not just pressed" % after
	if guards != 1:
		return "a second of holding guard entered Guard %d times; expected once: Grounded asks for Guard only when the hero isn't guarding already" % guards
	return ""
