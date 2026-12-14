# SPDX-License-Identifier: MIT
# Tests for Part 3 (steps 14 to 21): the hero, enemies and fights.
# They reach the game only through paths, node names and dynamic calls, so this
# file loads in the project as it stands after any step.
extends Node

const DUNGEON_SCENE := "res://scenes/dungeon.tscn"


# Step 14: the hero's state machine ---------------------------------------------

const MACHINE_SCRIPT := "res://scripts/state_machine.gd"
const HERO_STATES: Array[StringName] = [&"Idle", &"Run", &"Attack", &"Dodge", &"Hurt", &"Down"]
# The states that end by themselves, and so need a time limit for the watchdog.
const TIMED_STATES: Array[StringName] = [&"Attack", &"Dodge", &"Hurt"]


# The hero's Machine holds the six states and starts in Idle; the states that
# end by themselves have a time limit and a fallback.
func test_s14_hero_has_a_machine_of_six_states() -> Variant:
	var dungeon := await _open_dungeon()
	var machine := dungeon.get_node_or_null("Hero/Machine")
	var err := ""
	if machine == null or machine.get_script() == null \
			or (machine.get_script() as Script).resource_path != MACHINE_SCRIPT:
		err = "the Hero needs a child Node named Machine with scripts/state_machine.gd"
	else:
		for state_name in HERO_STATES:
			var state := machine.get_node_or_null(NodePath(state_name))
			if state == null:
				err = "the Machine needs a state named %s" % state_name
			elif state_name in TIMED_STATES and (float(state.get(&"time_limit")) <= 0.0
					or StringName(state.get(&"fallback")) != &"Idle"):
				err = "%s ends by itself: give it a Time Limit and Fallback Idle" % state_name
			if err != "":
				break
		if err == "" and _state_of(dungeon) != &"Idle":
			err = "the Machine should start in Idle, not %s" % _state_of(dungeon)
	_close(dungeon)
	return err


# A state may only go where its list says: Idle can't go to Down, and once
# down the hero can't be hurt again.
func test_s14_machine_refuses_moves_its_states_dont_allow() -> Variant:
	var dungeon := await _open_dungeon()
	var machine := dungeon.get_node("Hero/Machine")
	var err := ""
	machine.call(&"transition_to", &"Down")
	if _state_of(dungeon) != &"Idle":
		err = "Idle went to Down; only Hurt may go there"
	else:
		get_tree().root.get_node("Game").call(&"add_hearts", -99)
		machine.call(&"transition_to", &"Hurt")
		await _wait_physics(30)
		machine.call(&"transition_to", &"Hurt")
		if _state_of(dungeon) != &"Down":
			err = "a hurt with no hearts left should end in Down, and Down refuse Hurt; it is in %s" \
					% _state_of(dungeon)
	_close(dungeon)
	return err


# The stick runs the hero, and letting go stands them still.
func test_s14_run_and_stand() -> Variant:
	var dungeon := await _open_dungeon()
	var hero := dungeon.get_node("Hero") as Node3D
	var start := hero.position
	Input.action_press(&"move_right")
	await _wait_physics(10)
	var running := _state_of(dungeon)
	Input.action_release(&"move_right")
	await _wait_physics(3)
	var err := ""
	if running != &"Run" or hero.position.x - start.x < 0.3:
		err = "holding right should run the hero (state %s, moved %.2f m)" % [running, hero.position.x - start.x]
	elif _state_of(dungeon) != &"Idle":
		err = "letting go should stand the hero in Idle, not %s" % _state_of(dungeon)
	_close(dungeon)
	return err


# Each press during a swing chains the next: three presses, three different
# swings, then back to Idle.
func test_s14_three_hit_combo() -> Variant:
	var dungeon := await _open_dungeon()
	var doll := dungeon.get_node("Hero/Doll")
	var seen: Array[String] = []
	await _tap(&"attack")
	for i in 90:
		if i == 8 or i == 30:
			await _tap(&"attack")
		else:
			await get_tree().physics_frame
		var action := String(doll.get(&"action"))
		if seen.is_empty() or seen.back() != action:
			seen.append(action)
	var err := ""
	if seen != ["attack_1", "attack_2", "attack_3", "idle"]:
		err = "three presses should swing attack_1, attack_2, attack_3, then idle; saw %s" % [seen]
	_close(dungeon)
	return err


# One press is one swing, and the hero stands still in it even with the stick
# held, then runs on.
func test_s14_one_press_one_swing() -> Variant:
	var dungeon := await _open_dungeon()
	var hero := dungeon.get_node("Hero") as Node3D
	var doll := dungeon.get_node("Hero/Doll")
	Input.action_press(&"move_right")
	await _wait_physics(5)
	await _tap(&"attack")
	var at := hero.position
	await _wait_physics(15)
	var moved := hero.position.distance_to(at)
	var swinging := String(doll.get(&"action"))
	await _wait_physics(30)
	var after := _state_of(dungeon)
	Input.action_release(&"move_right")
	var err := ""
	if swinging != "attack_1" or moved > 0.01:
		err = "the hero should stand still in attack_1 (showing %s, moved %.2f m)" % [swinging, moved]
	elif after != &"Run":
		err = "after one swing with the stick held the hero should run, not %s" % after
	_close(dungeon)
	return err


# A dodge rolls the hero about 2.6 m the way they face, hits can't hurt them
# during it, and the next waits for the cooldown.
func test_s14_dodge_moves_and_cools_down() -> Variant:
	var dungeon := await _open_dungeon()
	var hero := dungeon.get_node("Hero") as Node3D
	hero.call(&"place", Vector3(4.5, 0, 4.5), Vector3.RIGHT)
	await _wait_physics(2)
	await _tap(&"dodge")
	await _wait_physics(5)
	var err := ""
	if _state_of(dungeon) != &"Dodge" or not bool(hero.get(&"invulnerable")):
		err = "dodge should roll the hero (state %s), invulnerable" % _state_of(dungeon)
	await _wait_physics(25)
	var rolled := hero.position.x - 4.5
	if err == "" and (absf(rolled - 2.6) > 0.2 or bool(hero.get(&"invulnerable"))):
		err = "the dodge should roll about 2.6 m and end vulnerable (rolled %.2f m)" % rolled
	if err == "":
		await _tap(&"dodge")
		if _state_of(dungeon) == &"Dodge":
			err = "a second dodge right away should wait for the cooldown"
	if err == "":
		await _wait_physics(35)
		await _tap(&"dodge")
		if _state_of(dungeon) != &"Dodge":
			err = "after the cooldown the hero should dodge again"
	_close(dungeon)
	return err


# Hurt plays the hurt animation, then the hero stands again; with no hearts
# left it ends in Down, which stays and says the hero fell.
func test_s14_hurt_then_down() -> Variant:
	var dungeon := await _open_dungeon()
	var hero := dungeon.get_node("Hero")
	var machine := dungeon.get_node("Hero/Machine")
	var falls: Array[int] = [0]
	hero.connect(&"fell", func() -> void: falls[0] += 1)
	machine.call(&"transition_to", &"Hurt")
	await get_tree().physics_frame
	var hurt := String(hero.get_node("Doll").get(&"action"))
	await _wait_physics(30)
	var err := ""
	if hurt != "hurt" or _state_of(dungeon) != &"Idle":
		err = "Hurt should show hurt, then stand in Idle (showed %s, now %s)" % [hurt, _state_of(dungeon)]
	else:
		get_tree().root.get_node("Game").call(&"add_hearts", -99)
		machine.call(&"transition_to", &"Hurt")
		await _wait_physics(100)
		if _state_of(dungeon) != &"Down" or falls[0] != 1:
			err = "out of hearts, Hurt should end in Down and Down emit fell once (%s, %d)" \
					% [_state_of(dungeon), falls[0]]
	_close(dungeon)
	return err


# Step 15: hits in 3D ------------------------------------------------------------

const FLASH_SHADER := "res://shaders/sprite_flash.gdshader"
const POT_SCENE := "res://scenes/pot.tscn"


# Every layer of the hero's doll draws with the flash shader, showing the
# picture its frame shows; the flash starts at 0.
func test_s15_doll_layers_draw_with_the_flash_shader() -> Variant:
	var dungeon := await _open_dungeon()
	var err := ""
	for layer in dungeon.get_node("Hero/Doll").get_children():
		var sprite := layer as AnimatedSprite3D
		if sprite == null:
			continue
		var material := sprite.material_override as ShaderMaterial
		if material == null or material.shader == null or material.shader.resource_path != FLASH_SHADER:
			err = "the doll's %s should draw with a ShaderMaterial of shaders/sprite_flash.gdshader" % sprite.name
		elif material.get_shader_parameter(&"sprite_texture") != sprite.sprite_frames.get_frame_texture(
				sprite.animation, sprite.frame):
			err = "the doll's %s material should show the frame's picture in sprite_texture" % sprite.name
		elif material.get_shader_parameter(&"flash") not in [null, 0.0]:
			err = "the doll's %s should not flash before a hit" % sprite.name
		if err != "":
			break
	_close(dungeon)
	return err


# The dungeon has two pots, and a pot is a body with a hurtbox on the foes'
# hurt layer, drawn with the flash shader.
func test_s15_dungeon_has_pots() -> Variant:
	var dungeon := await _open_dungeon()
	var err := ""
	for spot: Array in [["PotWest", Vector3(1.5, 0, 6.5)], ["PotEast", Vector3(11.5, 0, 6.5)]]:
		var pot := _moved(dungeon, "Room/" + spot[0], spot[0]) as Node3D
		if pot == null or pot.scene_file_path != POT_SCENE:
			err = "the hall needs a pot.tscn named %s" % spot[0]
		elif pot.position.distance_to(spot[1]) > 0.01:
			err = "%s stands at %s" % [spot[0], spot[1]]
		elif not (pot.get_node_or_null("Hurtbox") is Area3D) or (pot.get_node("Hurtbox") as Area3D).collision_layer != 8:
			err = "a pot needs an Area3D Hurtbox on layer 4, foes_hurt, only"
		if err != "":
			break
	_close(dungeon)
	return err


# A swing at a pot breaks it: it flashes white first, then shows its shards
# and stops blocking the way, once.
func test_s15_sword_breaks_a_pot() -> Variant:
	var dungeon := await _open_dungeon()
	var hero := dungeon.get_node("Hero") as Node3D
	var pot := _moved(dungeon, "Room/PotWest", "PotWest")
	var breaks: Array[int] = [0]
	pot.connect(&"broken", func() -> void: breaks[0] += 1)
	hero.call(&"place", Vector3(2.6, 0, 6.5), Vector3.LEFT)
	await _wait_physics(3)
	await _tap(&"attack")
	await _wait_physics(4)
	var flash := float(((pot.get_node("Picture") as Sprite3D).material_override as ShaderMaterial) \
			.get_shader_parameter(&"flash"))
	await _wait_physics(20)
	await _tap(&"attack")
	await _wait_physics(20)
	var err := ""
	if flash < 0.99:
		err = "the pot should flash white when the sword strikes it (flash %.2f)" % flash
	elif breaks[0] != 1:
		err = "the pot should break once, not %d times" % breaks[0]
	elif (pot.get_node("Picture") as Node3D).visible or not (pot.get_node("Break") as Node3D).visible:
		err = "a broken pot hides its Picture and shows its Break"
	elif not (pot.get_node("Shape") as CollisionShape3D).disabled:
		err = "a broken pot shouldn't block the way"
	elif ((_moved(dungeon, "Room/PotEast/Picture", "PotEast/Picture") as Sprite3D).material_override as ShaderMaterial) \
			.get_shader_parameter(&"flash") not in [null, 0.0]:
		err = "breaking one pot flashed the other: tick Local to Scene on the pot's material"
	_close(dungeon)
	return err


# The sword reaches only the way the hero faces.
func test_s15_sword_misses_behind() -> Variant:
	var dungeon := await _open_dungeon()
	var hero := dungeon.get_node("Hero") as Node3D
	hero.call(&"place", Vector3(2.6, 0, 6.5), Vector3.RIGHT)
	await _wait_physics(3)
	await _tap(&"attack")
	await _wait_physics(25)
	var err := ""
	if not (_moved(dungeon, "Room/PotWest/Picture", "PotWest/Picture") as Node3D).visible:
		err = "facing away, the sword shouldn't break the pot behind the hero"
	_close(dungeon)
	return err


# A hit takes half hearts, flashes the hero and sends them to Hurt; for a
# moment after, hits can't hurt; during a dodge none can.
func test_s15_hits_hurt_the_hero() -> Variant:
	var dungeon := await _open_dungeon()
	var hero := dungeon.get_node("Hero") as Node3D
	var hurtbox := dungeon.get_node("Hero/Hurtbox")
	var game := get_tree().root.get_node("Game")
	var err := ""
	if (hurtbox as Area3D).collision_layer != 4:
		err = "the hero's Hurtbox should be on layer 3, heroes_hurt, only"
	if err == "":
		hurtbox.call(&"take_hit", 1, hero.global_position + Vector3.RIGHT)
		await _wait_physics(2)
		var body := dungeon.get_node("Hero/Doll/Body") as AnimatedSprite3D
		var flash := float((body.material_override as ShaderMaterial).get_shader_parameter(&"flash"))
		if int(game.call(&"hearts")) != 5 or _state_of(dungeon) != &"Hurt" or flash <= 0.3:
			err = "a hit should take half a heart (%d left), hurt (%s) and flash (%.2f)" \
					% [int(game.call(&"hearts")), _state_of(dungeon), flash]
	if err == "":
		hurtbox.call(&"take_hit", 1, hero.global_position)
		await _wait_physics(2)
		if int(game.call(&"hearts")) != 5:
			err = "a second hit right after the first shouldn't hurt"
	if err == "":
		await _wait_physics(60)
		await _tap(&"dodge")
		hurtbox.call(&"take_hit", 1, hero.global_position)
		await _wait_physics(2)
		if int(game.call(&"hearts")) != 5:
			err = "a hit during a dodge shouldn't hurt"
	_close(dungeon)
	return err


# Step 16: the HUD ---------------------------------------------------------------

# Where each heart is on hud_icons.png, across: full, half, empty.
const HEART_FULL_X := 0.0
const HEART_HALF_X := 16.0
const HEART_EMPTY_X := 32.0


# The dungeon has a HUD on a CanvasLayer under the pause menu, with a heart
# for every two halves of the hero's health.
func test_s16_dungeon_has_a_hud() -> Variant:
	var dungeon := await _open_dungeon()
	var hud := dungeon.get_node_or_null("Hud") as CanvasLayer
	var err := ""
	if hud == null:
		err = "the dungeon should have a CanvasLayer called Hud"
	elif hud.layer >= (dungeon.get_node("PauseMenu") as CanvasLayer).layer:
		err = "the HUD's layer (%d) should be under the pause menu's" % hud.layer
	elif hud.get_node_or_null("Corner/Hearts") == null:
		err = "the HUD should have Corner/Hearts"
	elif hud.get_node("Corner/Hearts").get_child_count() != 3:
		err = "Hearts should hold 3 hearts, not %d" % hud.get_node("Corner/Hearts").get_child_count()
	_close(dungeon)
	return err


# The hearts count in halves: 5 halves are two full hearts and a half, 3 are
# one full, one half and one empty.
func test_s16_hearts_count_in_halves() -> Variant:
	var dungeon := await _open_dungeon()
	var game := get_tree().root.get_node("Game")
	var hearts := dungeon.get_node("Hud/Corner/Hearts")
	var err := ""
	var cases := {6: [HEART_FULL_X, HEART_FULL_X, HEART_FULL_X],
			5: [HEART_FULL_X, HEART_FULL_X, HEART_HALF_X],
			3: [HEART_FULL_X, HEART_HALF_X, HEART_EMPTY_X],
			0: [HEART_EMPTY_X, HEART_EMPTY_X, HEART_EMPTY_X]}
	for halves: int in cases:
		game.call(&"add_hearts", halves - int(game.call(&"hearts")))
		await get_tree().process_frame
		var shown := []
		for heart in hearts.get_children():
			shown.append(((heart as TextureRect).texture as AtlasTexture).region.position.x)
		if shown != cases[halves]:
			err = "%d half hearts should show %s across hud_icons, not %s" % [halves, cases[halves], shown]
			break
	_close(dungeon)
	return err


# The coin and key counts follow the game's.
func test_s16_coins_and_keys_follow_the_game() -> Variant:
	var dungeon := await _open_dungeon()
	var game := get_tree().root.get_node("Game")
	var coins := dungeon.get_node_or_null("Hud/Corner/Pockets/Coins") as Label
	var keys := dungeon.get_node_or_null("Hud/Corner/Pockets/Keys") as Label
	var err := ""
	if coins == null or keys == null:
		err = "the HUD should have the Labels Corner/Pockets/Coins and Corner/Pockets/Keys"
	elif coins.text != "0" or keys.text != "0":
		err = "a new run should show 0 coins and 0 keys, not %s and %s" % [coins.text, keys.text]
	else:
		game.call(&"add_coins", 12)
		game.call(&"add_keys", 1)
		await get_tree().process_frame
		if coins.text != "12" or keys.text != "1":
			err = "after 12 coins and a key the HUD shows %s and %s" % [coins.text, keys.text]
	_close(dungeon)
	return err


# The heart that loses a half shakes, and settles back where its row put it;
# the others hold still.
func test_s16_a_lost_heart_shakes() -> Variant:
	var dungeon := await _open_dungeon()
	var game := get_tree().root.get_node("Game")
	var hearts := dungeon.get_node("Hud/Corner/Hearts")
	var last := hearts.get_child(2) as Control
	var first := hearts.get_child(0) as Control
	game.call(&"add_hearts", -1)
	await _wait_physics(2)
	var err := ""
	if not last.offset_transform_enabled or last.offset_transform_position == Vector2.ZERO:
		err = "the heart that lost a half should shake with its offset transform"
	elif first.offset_transform_position != Vector2.ZERO:
		err = "a heart that lost nothing shouldn't shake"
	if err == "":
		await _wait_physics(30)
		if last.offset_transform_position != Vector2.ZERO:
			err = "the shaken heart should settle at (0, 0), not %s" % last.offset_transform_position
	_close(dungeon)
	return err


# Nothing on the HUD catches the mouse: clicks go on through to the game.
func test_s16_hud_lets_the_mouse_through() -> Variant:
	var dungeon := await _open_dungeon()
	var err := ""
	var controls: Array[Node] = dungeon.get_node("Hud").find_children("*", "Control", true, false)
	for control: Control in controls:
		if control.mouse_filter != Control.MOUSE_FILTER_IGNORE:
			err = "%s on the HUD should have Mouse > Filter set to Ignore" % control.name
			break
	_close(dungeon)
	return err


# Step 17: the first enemy -------------------------------------------------------

const BLOB_SCENE := "res://scenes/blob.tscn"
const BLOB_STATES: Array[StringName] = [&"Wander", &"Chase", &"Lunge", &"Hurt"]


# The dungeon has a navigation mesh baked from the room's colliders: a path
# from one side of the east pillar to the other goes round it.
func test_s17_dungeon_has_a_navigation_mesh() -> Variant:
	var dungeon := await _open_dungeon()
	var region := _moved(dungeon, "Room/Navigation", "Navigation") as NavigationRegion3D
	var err := ""
	if region == null or region.navigation_mesh == null:
		err = "the dungeon should have a NavigationRegion3D called Navigation with a NavigationMesh"
	elif region.navigation_mesh.get_polygon_count() == 0:
		err = "the navigation mesh has no polygons: bake it"
	elif region.navigation_mesh.geometry_parsed_geometry_type != NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS:
		err = "the navigation mesh should be baked from Static Colliders"
	else:
		var from := Vector3(10.75, 0.0, 2.5)
		var to := Vector3(8.25, 0.0, 2.5)
		var path := PackedVector3Array()
		# The navigation map takes in a new region on a physics frame.
		for i in 10:
			path = NavigationServer3D.map_get_path(region.get_navigation_map(), from, to, true)
			if not path.is_empty():
				break
			await get_tree().physics_frame
		var length := 0.0
		for i in range(1, path.size()):
			length += path[i - 1].distance_to(path[i])
		if path.size() < 3 or Vector2(path[-1].x - to.x, path[-1].z - to.z).length() > 0.3 \
				or length < from.distance_to(to) + 0.5:
			err = "a path past the east pillar should go round it, not through (%d points, %.2f m)" \
					% [path.size(), length]
	_close(dungeon)
	return err


# The mire blob: a body on the foes' layer that walks into walls but not
# heroes, a hurtbox the sword reaches, a bite that reaches heroes, an agent
# whose path points come down to its feet, and a machine of four states.
func test_s17_blob_scene() -> Variant:
	var blob := (load(BLOB_SCENE) as PackedScene).instantiate()
	var err := ""
	if not blob is CharacterBody3D or not blob.is_in_group(&"foes"):
		err = "blob.tscn's root should be a CharacterBody3D in the group foes"
	elif (blob as CharacterBody3D).collision_layer != 16 or (blob as CharacterBody3D).collision_mask != 1:
		err = "the blob should be on layer 5, foes, only, and collide with layer 1, world, only"
	elif blob.get_node_or_null("Hurtbox") == null or (blob.get_node("Hurtbox") as Area3D).collision_layer != 8:
		err = "the blob's Hurtbox should be on layer 4, foes_hurt"
	elif blob.get_node_or_null("Bite") == null or (blob.get_node("Bite") as Area3D).collision_mask != 4:
		err = "the blob's Bite should reach layer 3, heroes_hurt, only"
	elif not blob.get_node_or_null("Agent") is NavigationAgent3D:
		err = "the blob should have a NavigationAgent3D called Agent"
	elif not is_equal_approx((blob.get_node("Agent") as NavigationAgent3D).path_height_offset, 0.5):
		err = "the Agent's Path Height Offset should be 0.5: the mesh lies half a metre over the floor"
	else:
		for state in BLOB_STATES:
			if blob.get_node_or_null("Machine/" + state) == null:
				err = "the blob's Machine should have a state called %s" % state
				break
	blob.free()
	return err


# Far from every hero, the blob hops about near where it started.
func test_s17_blob_wanders_near_home() -> Variant:
	var dungeon := await _open_dungeon("Blob")
	var hero := dungeon.get_node("Hero") as Node3D
	var blob := dungeon.get_node("Blob") as Node3D
	hero.call(&"place", Vector3(1.5, 0.0, 4.0), Vector3.BACK)
	var home := Vector3(10.5, 0.0, 4.5)
	blob.position = home
	blob.set(&"home", home)
	var furthest := 0.0
	var err := ""
	for i in 240:
		await get_tree().physics_frame
		var from_home := Vector2(blob.position.x - home.x, blob.position.z - home.z).length()
		furthest = maxf(furthest, from_home)
		if _state_of_foe(blob) != &"Wander":
			err = "with no hero near, the blob should wander, not %s" % _state_of_foe(blob)
			break
	if err == "" and (furthest < 0.2 or furthest > 2.6):
		err = "in 4 s the blob should hop about within 2 m of home; it went %.2f m" % furthest
	_close(dungeon)
	return err


# A hero behind a pillar: the blob goes round it along the navigation mesh,
# where walking straight at them would push into the pillar.
func test_s17_blob_chases_round_a_pillar() -> Variant:
	var dungeon := await _open_dungeon("Blob")
	var hero := dungeon.get_node("Hero") as Node3D
	var blob := dungeon.get_node("Blob") as Node3D
	hero.call(&"place", Vector3(9.5, 0.0, 1.6), Vector3.BACK)
	blob.position = Vector3(9.5, 0.0, 4.6)
	blob.set(&"home", blob.position)
	var err := "the blob should reach lunging distance of the hero behind the pillar within 4 s"
	for i in 240:
		await get_tree().physics_frame
		if _state_of_foe(blob) == &"Lunge":
			err = ""
			break
	_close(dungeon)
	return err


# Near enough, the blob lunges: half a heart off the hero, then a rest
# before it may lunge again.
func test_s17_lunge_bites_then_rests() -> Variant:
	var dungeon := await _open_dungeon("Blob")
	var game := get_tree().root.get_node("Game")
	var hero := dungeon.get_node("Hero") as Node3D
	var blob := dungeon.get_node("Blob") as Node3D
	hero.call(&"place", Vector3(6.5, 0.0, 4.5), Vector3.BACK)
	blob.position = Vector3(7.9, 0.0, 4.5)
	blob.set(&"home", blob.position)
	var lunges := 0
	var bitten_at := -1
	var last := &""
	for i in 90:
		await get_tree().physics_frame
		var state := _state_of_foe(blob)
		if state == &"Lunge" and last != &"Lunge":
			lunges += 1
		last = state
		if bitten_at < 0 and int(game.call(&"hearts")) < 6:
			bitten_at = i
	var err := ""
	if bitten_at < 0 or int(game.call(&"hearts")) != 5:
		err = "a lunge from 1.4 m should take half a heart (hearts %d)" % int(game.call(&"hearts"))
	elif lunges != 1:
		err = "after a lunge the blob should rest; it lunged %d times in 1.5 s" % lunges
	_close(dungeon)
	return err


# The sword hurts the blob, and its third hit bursts it: the blob says so
# with `fell` and is gone.
func test_s17_three_hits_burst_a_blob() -> Variant:
	var dungeon := await _open_dungeon("Blob")
	var hero := dungeon.get_node("Hero") as Node3D
	var blob := dungeon.get_node("Blob") as Node3D
	hero.call(&"place", Vector3(6.5, 0.0, 4.5), Vector3.RIGHT)
	blob.position = Vector3(7.3, 0.0, 4.5)
	blob.set(&"home", blob.position)
	var falls := [0]
	blob.connect(&"fell", func() -> void: falls[0] += 1)
	await _tap(&"attack")
	await _wait_physics(6)
	var err := ""
	if int(blob.get(&"health")) != 2 or _state_of_foe(blob) != &"Hurt":
		err = "a sword hit should take one of the blob's 3 health (%d) and hurt it (%s)" \
				% [int(blob.get(&"health")), _state_of_foe(blob)]
	if err == "":
		var hurtbox := blob.get_node("Hurtbox")
		hurtbox.call(&"take_hit", 1, hero.global_position)
		await _wait_physics(20)
		hurtbox.call(&"take_hit", 1, hero.global_position)
		await _wait_physics(50)
		if is_instance_valid(blob) or falls[0] != 1:
			err = "the third hit should burst the blob: gone (%s), fell once (%d)" \
					% [not is_instance_valid(blob), falls[0]]
	_close(dungeon)
	return err


# Out of hearts, the hero falls, and the end screen says the run is lost.
func test_s17_a_fallen_hero_ends_the_run() -> Variant:
	var dungeon := await _open_dungeon()
	var game := get_tree().root.get_node("Game")
	var hero := dungeon.get_node("Hero") as Node3D
	game.call(&"add_hearts", 1 - int(game.call(&"hearts")))
	hero.get_node("Hurtbox").call(&"take_hit", 1, hero.global_position + Vector3.RIGHT)
	var end_screen := dungeon.get_node("EndScreen") as CanvasLayer
	var err := "the end screen should open once the hero has fallen"
	for i in 120:
		await get_tree().physics_frame
		if end_screen.visible:
			err = ""
			break
	if err == "":
		var heading := end_screen.get_node("Dim/Panel/Menu/Heading") as Label
		if heading.text != "Fallen" or not get_tree().paused:
			err = "the end screen should say Fallen (%s) and pause the game (%s)" \
					% [heading.text, get_tree().paused]
	_close(dungeon)
	return err


# Step 18: hits that feel hard ---------------------------------------------------

# A hit-stop holds the game still for its time, and the longest of two that
# overlap wins.
func test_s18_hit_stop_holds_the_game_still() -> Variant:
	var feel := get_tree().root.get_node_or_null("Feel")
	var err := ""
	if feel == null:
		err = "there should be an autoload called Feel"
	else:
		feel.call(&"hit_stop", 0.05)
		if Engine.time_scale != 0.0:
			err = "during a hit-stop the time scale should be 0, not %.2f" % Engine.time_scale
		else:
			await get_tree().process_frame
			feel.call(&"hit_stop", 0.15)
			for i in 5:
				await get_tree().process_frame
			if Engine.time_scale != 0.0:
				err = "a longer hit-stop that starts during a short one should outlast it"
			else:
				for i in 10:
					await get_tree().process_frame
				if Engine.time_scale != 1.0:
					err = "after the hit-stops the time scale should be 1, not %.2f" % Engine.time_scale
	Engine.time_scale = 1.0
	return err


# A sword hit that lands stops the game for a moment and throws the blob
# back from the hero.
func test_s18_sword_hit_stops_and_knocks_back() -> Variant:
	var dungeon := await _open_dungeon("Blob")
	var hero := dungeon.get_node("Hero") as Node3D
	var blob := dungeon.get_node("Blob") as Node3D
	hero.call(&"place", Vector3(6.5, 0.0, 4.5), Vector3.RIGHT)
	blob.position = Vector3(7.3, 0.0, 4.5)
	blob.set(&"home", blob.position)
	# No lunge to get in the way.
	(blob.get_node("Machine/Lunge/Cooldown") as Timer).start(5.0)
	await _tap(&"attack")
	var slowest := 1.0
	var furthest := 0.0
	for i in 40:
		await get_tree().process_frame
		slowest = minf(slowest, Engine.time_scale)
		furthest = maxf(furthest, blob.position.x)
	var err := ""
	if slowest != 0.0:
		err = "a sword hit should bring a hit-stop (slowest time scale %.2f)" % slowest
	elif furthest < 7.9:
		err = "a sword hit should throw the blob back from the hero; it got to x %.2f" % furthest
	_close(dungeon)
	return err


# A hit throws the hero back from where it came, and the camera shakes.
func test_s18_a_hit_knocks_the_hero_back() -> Variant:
	var dungeon := await _open_dungeon()
	var hero := dungeon.get_node("Hero") as Node3D
	var camera := dungeon.get_node("Camera") as Camera3D
	hero.call(&"place", Vector3(6.5, 0.0, 4.5), Vector3.BACK)
	await _wait_physics(2)
	hero.get_node("Hurtbox").call(&"take_hit", 1, Vector3(7.5, 0.0, 4.5))
	var shook := false
	for i in 30:
		await get_tree().physics_frame
		shook = shook or camera.h_offset != 0.0 or camera.v_offset != 0.0
	var err := ""
	if hero.position.x > 6.1:
		err = "a hit from the east should throw the hero west; they are at x %.2f" % hero.position.x
	elif not shook:
		err = "a hit on the hero should shake the camera"
	_close(dungeon)
	return err


# A shake moves the picture by whole texels only, and dies away.
func test_s18_camera_shakes_in_whole_texels() -> Variant:
	var dungeon := await _open_dungeon()
	var camera := dungeon.get_node("Camera") as Camera3D
	var texel := float(camera.get(&"_texel"))
	get_tree().root.get_node("Feel").call(&"shake", 4.0)
	var moved := false
	var err := ""
	for i in 12:
		await get_tree().process_frame
		for offset in [camera.h_offset, camera.v_offset]:
			moved = moved or offset != 0.0
			if absf(offset / texel - roundf(offset / texel)) > 0.001:
				err = "a shake should move the camera by whole texels; it moved %.4f m" % offset
	if err == "" and not moved:
		err = "a shake should move the camera"
	if err == "":
		for i in 40:
			await get_tree().process_frame
		if camera.h_offset != 0.0 or camera.v_offset != 0.0:
			err = "a shake should die away to nothing"
	_close(dungeon)
	return err


# Step 19: an archer --------------------------------------------------------------

const ARCHER_SCENE := "res://scenes/archer.tscn"
const ARROW_SCENE := "res://scenes/arrow.tscn"
const ARCHER_STATES: Array[StringName] = [&"Watch", &"Retreat", &"Aim", &"Shoot", &"Hurt"]


# The bone archer: a foe's body, a doll of three layers that flash, a ray for
# its line of sight, and a machine of five states.
func test_s19_archer_scene() -> Variant:
	var archer := (load(ARCHER_SCENE) as PackedScene).instantiate()
	var err := ""
	if not archer is CharacterBody3D or not archer.is_in_group(&"foes"):
		err = "archer.tscn's root should be a CharacterBody3D in the group foes"
	elif (archer as CharacterBody3D).collision_layer != 16 or (archer as CharacterBody3D).collision_mask != 1:
		err = "the archer should be on layer 5, foes, only, and collide with layer 1, world, only"
	elif archer.get_node_or_null("Hurtbox") == null or (archer.get_node("Hurtbox") as Area3D).collision_layer != 8:
		err = "the archer's Hurtbox should be on layer 4, foes_hurt"
	elif not archer.get_node_or_null("Sight") is RayCast3D or (archer.get_node("Sight") as RayCast3D).collision_mask != 1:
		err = "the archer should have a RayCast3D called Sight that sees only layer 1, world"
	elif archer.get_node_or_null("Doll") == null or archer.get_node("Doll").get_child_count() != 3:
		err = "the archer's Doll should have three layers: Body, Hood and Bow"
	else:
		for state in ARCHER_STATES:
			if archer.get_node_or_null("Machine/" + state) == null:
				err = "the archer's Machine should have a state called %s" % state
				break
	archer.free()
	return err


# An arrow shows the frame for the way it flies: right, then round
# clockwise as the screen sees it, in eighths.
func test_s19_arrow_picks_its_frame() -> Variant:
	var err := ""
	var ways := [Vector3.RIGHT, Vector3(1, 0, 1), Vector3.BACK, Vector3(-1, 0, 1), Vector3.LEFT,
			Vector3(-1, 0, -1), Vector3.FORWARD, Vector3(1, 0, -1)]
	for i in ways.size():
		var arrow := (load(ARROW_SCENE) as PackedScene).instantiate()
		arrow.call(&"launch", Vector3.ZERO, (ways[i] as Vector3).normalized())
		var frame := (arrow.get_node("Picture") as Sprite3D).frame
		arrow.free()
		if frame != i:
			err = "an arrow flying %s should show frame %d, not %d" % [ways[i], i, frame]
			break
	return err


# An arrow flies straight and takes half a heart from the hero it reaches,
# and is gone.
func test_s19_arrow_hits_the_hero() -> Variant:
	var dungeon := await _open_dungeon()
	var game := get_tree().root.get_node("Game")
	var hero := dungeon.get_node("Hero") as Node3D
	hero.call(&"place", Vector3(6.5, 0.0, 4.5), Vector3.BACK)
	var arrow := (load(ARROW_SCENE) as PackedScene).instantiate() as Node3D
	arrow.call(&"launch", Vector3(3.5, 1.0, 4.5), Vector3.RIGHT)
	dungeon.add_child(arrow)
	var err := "the arrow should reach the hero 3 m away within a second"
	for i in 60:
		await get_tree().physics_frame
		if not is_instance_valid(arrow):
			err = ""
			break
	if err == "" and int(game.call(&"hearts")) != 5:
		err = "an arrow should take half a heart (hearts %d)" % int(game.call(&"hearts"))
	_close(dungeon)
	return err


# An arrow that meets a wall is gone, and hurts nobody.
func test_s19_arrow_stops_at_walls() -> Variant:
	var dungeon := await _open_dungeon()
	var game := get_tree().root.get_node("Game")
	var arrow := (load(ARROW_SCENE) as PackedScene).instantiate() as Node3D
	arrow.call(&"launch", Vector3(3.0, 1.0, 4.5), Vector3.LEFT)
	dungeon.add_child(arrow)
	var gone_at := -1
	for i in 60:
		await get_tree().physics_frame
		if not is_instance_valid(arrow):
			gone_at = i
			break
	var err := ""
	if gone_at < 0:
		err = "an arrow flying into the west wall should be gone within a second"
	elif int(game.call(&"hearts")) != 6:
		err = "an arrow in a wall should hurt nobody"
	_close(dungeon)
	return err


# The archer aims, glinting, for a while before it shoots: time to dodge.
func test_s19_archer_aims_before_it_shoots() -> Variant:
	var dungeon := await _open_dungeon("Archer")
	var hero := dungeon.get_node("Hero") as Node3D
	var archer := dungeon.get_node("Archer") as Node3D
	archer.position = Vector3(2.5, 0.0, 4.5)
	hero.call(&"place", Vector3(7.0, 0.0, 4.5), Vector3.BACK)
	var aimed_at := -1
	var shot_at := -1
	var glinted := false
	for i in 120:
		await get_tree().physics_frame
		var state := _state_of_foe(archer)
		if aimed_at < 0 and state == &"Aim":
			aimed_at = i
		if aimed_at >= 0 and state == &"Aim":
			glinted = glinted or (archer.get_node("Glint") as Node3D).visible
		if shot_at < 0 and state == &"Shoot":
			shot_at = i
	var err := ""
	if aimed_at < 0 or shot_at < 0:
		err = "with the hero in sight, the archer should aim (%d) and then shoot (%d)" % [aimed_at, shot_at]
	elif shot_at - aimed_at < 30:
		err = "the archer should aim for at least half a second first, not %d frames" % (shot_at - aimed_at)
	elif not glinted:
		err = "the archer's Glint should show while it aims"
	_close(dungeon)
	return err


# With a pillar between them, the archer doesn't aim; once the hero steps
# out, it does.
func test_s19_archer_needs_line_of_sight() -> Variant:
	var dungeon := await _open_dungeon("Archer")
	var hero := dungeon.get_node("Hero") as Node3D
	var archer := dungeon.get_node("Archer") as Node3D
	archer.position = Vector3(3.5, 0.0, 5.5)
	hero.call(&"place", Vector3(3.5, 0.0, 1.5), Vector3.BACK)
	# An aim begun before the move ends first.
	for i in 60:
		if _state_of_foe(archer) == &"Watch":
			break
		await get_tree().physics_frame
	var err := ""
	for i in 90:
		await get_tree().physics_frame
		if _state_of_foe(archer) == &"Aim":
			err = "the archer shouldn't aim at a hero behind a pillar"
			break
	if err == "":
		hero.call(&"place", Vector3(5.5, 0.0, 1.5), Vector3.BACK)
		err = "once the hero is in sight the archer should aim within half a second"
		for i in 30:
			await get_tree().physics_frame
			if _state_of_foe(archer) == &"Aim":
				err = ""
				break
	_close(dungeon)
	return err


# A hero who comes too near makes the archer back away.
func test_s19_archer_keeps_its_distance() -> Variant:
	var dungeon := await _open_dungeon("Archer")
	var hero := dungeon.get_node("Hero") as Node3D
	var archer := dungeon.get_node("Archer") as Node3D
	archer.position = Vector3(5.0, 0.0, 4.5)
	hero.call(&"place", Vector3(6.5, 0.0, 4.5), Vector3.BACK)
	var retreated := false
	for i in 120:
		await get_tree().physics_frame
		retreated = retreated or _state_of_foe(archer) == &"Retreat"
	var gap := Vector2(archer.position.x - 6.5, archer.position.z - 4.5).length()
	var err := ""
	if not retreated or gap < 2.8:
		err = "an archer 1.5 m from the hero should back away; after 2 s it is %.2f m off" % gap
	_close(dungeon)
	return err


# Two hits fell the archer: it says so with `fell` and is gone.
func test_s19_two_hits_fell_an_archer() -> Variant:
	var dungeon := await _open_dungeon("Archer")
	var archer := dungeon.get_node("Archer") as Node3D
	var falls := [0]
	archer.connect(&"fell", func() -> void: falls[0] += 1)
	var hurtbox := archer.get_node("Hurtbox")
	hurtbox.call(&"take_hit", 1, archer.global_position + Vector3.RIGHT)
	await _wait_physics(30)
	hurtbox.call(&"take_hit", 1, archer.global_position + Vector3.RIGHT)
	await _wait_physics(100)
	var err := ""
	if is_instance_valid(archer) or falls[0] != 1:
		err = "the second hit should fell the archer: gone (%s), fell once (%d)" \
				% [not is_instance_valid(archer), falls[0]]
	_close(dungeon)
	return err


# Step 20: bats and drops -----------------------------------------------------------------

const BAT_SCENE := "res://scenes/bat.tscn"
const BAT_STATES: Array[StringName] = [&"Hover", &"Swoop", &"Hurt"]
const COIN_SCENE := "res://scenes/coin.tscn"
const HEART_SCENE := "res://scenes/heart.tscn"
const LOOT_TABLES: Array[String] = ["res://data/loot/blob.tres", "res://data/loot/archer.tres",
		"res://data/loot/bat.tres"]


# The cave bat: a foe's body with no navigation agent, a Bite and a
# Hurtbox, and a machine of three states.
func test_s20_bat_scene() -> Variant:
	var bat := (load(BAT_SCENE) as PackedScene).instantiate()
	var err := ""
	if not bat is CharacterBody3D or not bat.is_in_group(&"foes"):
		err = "bat.tscn's root should be a CharacterBody3D in the group foes"
	elif (bat as CharacterBody3D).collision_layer != 16 or (bat as CharacterBody3D).collision_mask != 1:
		err = "the bat should be on layer 5, foes, only, and collide with layer 1, world, only"
	elif bat.get_node_or_null("Agent") != null:
		err = "the bat flies straight, with no NavigationAgent3D"
	elif bat.get_node_or_null("Hurtbox") == null or (bat.get_node("Hurtbox") as Area3D).collision_layer != 8:
		err = "the bat's Hurtbox should be on layer 4, foes_hurt"
	elif bat.get_node_or_null("Bite") == null or (bat.get_node("Bite") as Area3D).collision_mask != 4:
		err = "the bat's Bite should reach layer 3, heroes_hurt, only"
	elif bat.get(&"drops") == null:
		err = "the bat should have a drops table"
	else:
		for state in BAT_STATES:
			if bat.get_node_or_null("Machine/" + state) == null:
				err = "the bat's Machine should have a state called %s" % state
				break
	bat.free()
	return err


# Away from heroes, the bat flies about its home, up in the air: nothing
# pulls it down.
func test_s20_bat_stays_aloft() -> Variant:
	var dungeon := await _open_dungeon("Bat")
	var bat := dungeon.get_node("Bat") as Node3D
	var hero := dungeon.get_node("Hero") as Node3D
	hero.call(&"place", Vector3(2.0, 0.0, 6.5), Vector3.BACK)
	var start := bat.global_position
	var lowest := INF
	var furthest := 0.0
	for i in 120:
		await get_tree().physics_frame
		lowest = minf(lowest, bat.global_position.y)
		furthest = maxf(furthest, bat.global_position.distance_to(start))
	var err := ""
	if lowest < 1.4:
		err = "a bat with no hero near should stay up in the air; it came down to %.2f m" % lowest
	elif furthest < 0.2 or furthest > 2.5:
		err = "a bat with no hero near should flutter about its home; it went %.2f m" % furthest
	_close(dungeon)
	return err


# The bat swoops down at a hero and climbs back up after.
func test_s20_bat_swoops_and_climbs() -> Variant:
	var dungeon := await _open_dungeon("Bat")
	var bat := dungeon.get_node("Bat") as Node3D
	var hero := dungeon.get_node("Hero") as Node3D
	bat.position = Vector3(6.5, 1.7, 3.0)
	hero.call(&"place", Vector3(6.5, 0.0, 5.5), Vector3.BACK)
	var swooped_at := -1
	var lowest := INF
	for i in 180:
		await get_tree().physics_frame
		if swooped_at < 0 and _state_of_foe(bat) == &"Swoop":
			swooped_at = i
		if swooped_at >= 0:
			lowest = minf(lowest, bat.global_position.y)
	var err := ""
	if swooped_at < 0:
		err = "a bat 2.5 m from a hero should swoop at them"
	elif lowest > 1.2:
		err = "a swoop should come down to the hero; the bat got no lower than %.2f m" % lowest
	else:
		# Then it rests and climbs: move the hero far off and watch.
		hero.call(&"place", Vector3(1.5, 0.0, 6.5), Vector3.BACK)
		await _wait_physics(90)
		if bat.global_position.y < 1.4:
			err = "after a swoop the bat should climb back up; it is at %.2f m" % bat.global_position.y
	_close(dungeon)
	return err


# A bat ignores the navigation mesh: with water between it and the hero,
# where no walker can go, it flies over and bites.
func test_s20_bat_crosses_water() -> Variant:
	var dungeon := await _open_dungeon("Bat")
	var game := get_tree().root.get_node("Game")
	var blocks := dungeon.get_node("Room/Blocks") as GridMap
	var water := blocks.mesh_library.find_item_by_name("water")
	for x in range(1, 12):
		blocks.set_cell_item(Vector3i(x, -1, 4), water)
	var bat := dungeon.get_node("Bat") as Node3D
	var hero := dungeon.get_node("Hero") as Node3D
	bat.position = Vector3(6.5, 1.7, 2.0)
	hero.call(&"place", Vector3(6.5, 0.0, 6.0), Vector3.BACK)
	var err := "the bat should fly over the water and bite the hero within 4 s"
	for i in 240:
		await get_tree().physics_frame
		if int(game.call(&"hearts")) < 6:
			err = ""
			break
	_close(dungeon)
	return err


# One hit fells a bat: it drops to the floor, says so with `fell`, and is
# gone.
func test_s20_one_hit_fells_a_bat() -> Variant:
	var dungeon := await _open_dungeon("Bat")
	var bat := dungeon.get_node("Bat") as Node3D
	var falls := [0]
	bat.connect(&"fell", func() -> void: falls[0] += 1)
	bat.get_node("Hurtbox").call(&"take_hit", 1, bat.global_position + Vector3.RIGHT)
	var lowest := INF
	for i in 90:
		await get_tree().physics_frame
		if not is_instance_valid(bat):
			break
		lowest = minf(lowest, bat.global_position.y)
	var err := ""
	if is_instance_valid(bat) or falls[0] != 1:
		err = "one hit should fell the bat: gone (%s), fell once (%d)" % [not is_instance_valid(bat), falls[0]]
	elif lowest > 1.3:
		err = "a fallen bat should drop towards the floor first; it got no lower than %.2f m" % lowest
	_close(dungeon)
	return err


# Each foe's table rolls its lines as often as their weights say.
func test_s20_tables_follow_their_weights() -> Variant:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026
	for path in LOOT_TABLES:
		var table := load(path) as Resource
		if table == null:
			return "%s is missing" % path
		var weights: PackedFloat32Array = table.call(&"weights")
		var total := 0.0
		for weight in weights:
			total += weight
		var counts: Array[int] = []
		counts.resize(weights.size())
		counts.fill(0)
		var entries: Array = table.get(&"entries")
		for i in 4000:
			var line: Dictionary = table.call(&"roll", rng)
			counts[entries.find(line["entry"])] += 1
		for i in weights.size():
			var expected := weights[i] / total * 100.0
			var got := counts[i] / 40.0
			if absf(got - expected) > 2.5:
				return "%s line %d came up %.1f %% of the time, not about %.1f %%" % [path.get_file(), i, got, expected]
	return ""


# Drops come from the seed: the same seed gives the same drops in the same
# order, and each drop moves on to the next.
func test_s20_drops_come_from_the_seed() -> Variant:
	var game := get_tree().root.get_node("Game")
	var saves := get_tree().root.get_node("Saves")
	var runs: Array[PackedInt64Array] = []
	for run in 2:
		saves.call(&"new_run", 1)
		(saves.get(&"state") as Dictionary)["seed"] = 77
		var draws := PackedInt64Array()
		for i in 4:
			draws.append((game.call(&"next_drop_rng") as RandomNumberGenerator).randi())
		runs.append(draws)
	var err := ""
	if runs[0] != runs[1]:
		err = "the same seed should give the same drops: %s and %s" % [runs[0], runs[1]]
	elif runs[0][0] == runs[0][1]:
		err = "each drop should draw something new"
	saves.call(&"new_run", 1)
	return err


# A foe that falls leaves what its table rolls where it fell.
func test_s20_a_fallen_foe_leaves_its_drop() -> Variant:
	var dungeon := await _open_dungeon("Blob")
	var blob := dungeon.get_node("Blob") as Node3D
	# A table that always gives two coins.
	var entry := (load("res://scripts/loot_entry.gd") as GDScript).new() as Resource
	entry.set(&"pickup", load(COIN_SCENE))
	entry.set(&"least", 2)
	entry.set(&"most", 2)
	var table := (load("res://scripts/loot_table.gd") as GDScript).new() as Resource
	(table.get(&"entries") as Array).append(entry)
	blob.set(&"drops", table)
	blob.position = Vector3(8.0, 0.0, 4.0)
	var hero := dungeon.get_node("Hero") as Node3D
	hero.call(&"place", Vector3(2.0, 0.0, 2.5), Vector3.BACK)
	blob.set(&"health", 1)
	blob.get_node("Hurtbox").call(&"take_hit", 1, blob.global_position + Vector3.RIGHT)
	await _wait_physics(60)
	var coins := get_tree().get_nodes_in_group(&"pickups")
	var err := ""
	if coins.size() != 2:
		err = "the blob's two coins should lie where it fell, not %d pickups" % coins.size()
	else:
		for coin: Node3D in coins:
			if Vector2(coin.global_position.x - 7.0, coin.global_position.z - 4.0).length() > 1.5:
				err = "a coin lies at %s, far from where the blob fell" % coin.global_position
	_close(dungeon)
	return err


# Walking over a coin adds a coin; over a heart, a whole heart.
func test_s20_pickups_give_coins_and_hearts() -> Variant:
	var dungeon := await _open_dungeon()
	var game := get_tree().root.get_node("Game")
	game.call(&"add_hearts", -3)
	var hero := dungeon.get_node("Hero") as Node3D
	hero.call(&"place", Vector3(6.5, 0.0, 5.5), Vector3.BACK)
	for path in [COIN_SCENE, HEART_SCENE]:
		var pickup := (load(path) as PackedScene).instantiate() as Node3D
		pickup.position = Vector3(6.5, 0.0, 5.5)
		dungeon.add_child(pickup)
	await _wait_physics(30)
	var err := ""
	if int(game.call(&"coins")) != 1:
		err = "a coin should add one coin, not %d" % int(game.call(&"coins"))
	elif int(game.call(&"hearts")) != 5:
		err = "a heart should heal a whole heart, two halves: hearts %d, not 5" % int(game.call(&"hearts"))
	elif not get_tree().get_nodes_in_group(&"pickups").is_empty():
		err = "a pickup should be gone once taken"
	_close(dungeon)
	return err


# Step 21: rooms that lock until cleared ----------------------------------------------

# The bus: an Events autoload with the foes' news.
func test_s21_events_bus() -> Variant:
	var events := get_tree().root.get_node_or_null("Events")
	if events == null:
		return "there should be an autoload called Events"
	for signal_name: StringName in [&"foe_woke", &"foe_fell"]:
		if not events.has_signal(signal_name):
			return "Events should have a signal %s" % signal_name
	return ""


# A foe says on the bus when it first notices a hero, once, and when it
# falls.
func test_s21_foes_tell_the_bus() -> Variant:
	var events := get_tree().root.get_node("Events")
	var dungeon := await _open_dungeon("Blob")
	var blob := dungeon.get_node("Blob") as Node3D
	var heard := {"woke": 0, "fell": 0}
	var on_woke := func(foe: Node3D) -> void:
		if foe == blob:
			heard["woke"] += 1
	var on_fell := func(foe: Node3D) -> void:
		if foe == blob:
			heard["fell"] += 1
	events.connect(&"foe_woke", on_woke)
	events.connect(&"foe_fell", on_fell)
	(dungeon.get_node("Hero") as Node3D).call(&"place", Vector3(2.5, 0.0, 5.0), Vector3.BACK)
	await _wait_physics(30)
	var err := ""
	if heard["woke"] != 0:
		err = "a blob wandering with no hero near shouldn't wake"
	else:
		var hero := dungeon.get_node("Hero") as Node3D
		hero.call(&"place", Vector3(9.0, 0.0, 4.5), Vector3.RIGHT)
		await _wait_physics(30)
		for i in 3:
			blob.get_node("Hurtbox").call(&"take_hit", 1, blob.global_position + Vector3.RIGHT)
			await _wait_physics(50)
		if heard["woke"] != 1 or heard["fell"] != 1:
			err = "the blob should wake once and fall once on the bus, not %d and %d" \
					% [heard["woke"], heard["fell"]]
	events.disconnect(&"foe_woke", on_woke)
	events.disconnect(&"foe_fell", on_fell)
	_close(dungeon)
	return err


# The doorway's bars stand open; a foe waking drops them shut, and shut
# they block the way.
func test_s21_bars_shut_when_a_foe_wakes() -> Variant:
	var dungeon := await _open_dungeon("Blob")
	var bars := _moved(dungeon, "Room/North/Bars", "Bars") as StaticBody3D
	if bars == null:
		_close(dungeon)
		return "the dungeon should have Bars, a StaticBody3D, in the doorway"
	var err := ""
	if bars.get(&"shut") != false or not (bars.get_node("Shape") as CollisionShape3D).disabled:
		err = "the bars should start open, their shape disabled"
	else:
		var hero := dungeon.get_node("Hero") as Node3D
		hero.call(&"place", Vector3(9.0, 0.0, 4.5), Vector3.RIGHT)
		await _wait_physics(30)
		if bars.get(&"shut") != true or (bars.get_node("Shape") as CollisionShape3D).disabled:
			err = "a blob that wakes should drop the bars shut"
		else:
			# Shut, the bars stop the hero in the doorway.
			hero.call(&"place", Vector3(6.5, 0.0, 2.5), Vector3.FORWARD)
			dungeon.get_node("Blob").free()
			Input.action_press(&"move_up")
			await _wait_physics(60)
			Input.action_release(&"move_up")
			if hero.global_position.z < 1.1:
				err = "shut bars should stop the hero; they got to z %.2f" % hero.global_position.z
	_close(dungeon)
	return err


# Open, the doorway lets the hero in.
func test_s21_open_bars_let_the_hero_by() -> Variant:
	var dungeon := await _open_dungeon()
	var hero := dungeon.get_node("Hero") as Node3D
	hero.call(&"place", Vector3(6.5, 0.0, 2.5), Vector3.FORWARD)
	Input.action_press(&"move_up")
	await _wait_physics(60)
	Input.action_release(&"move_up")
	var err := ""
	if hero.global_position.z > 0.8:
		err = "open bars should let the hero into the doorway; they stopped at z %.2f" % hero.global_position.z
	_close(dungeon)
	return err


# A foe waking while the hero stands in the doorway doesn't drop the bars
# on them: they wait until the hero is clear of the doorway, in the room.
func test_s21_bars_wait_for_a_clear_doorway() -> Variant:
	var dungeon := await _open_dungeon("Blob")
	var bars := _moved(dungeon, "Room/North/Bars", "Bars")
	var hero := dungeon.get_node("Hero") as Node3D
	hero.call(&"place", Vector3(6.5, 0.0, 0.8), Vector3.BACK)
	var blob := dungeon.get_node("Blob") as Node3D
	blob.get_node("Hurtbox").call(&"take_hit", 1, blob.global_position + Vector3.RIGHT)
	await _wait_physics(30)
	var err := ""
	if bars.get(&"shut") != false:
		err = "the bars shouldn't drop on a hero in the doorway"
	else:
		Input.action_press(&"move_down")
		await _wait_physics(40)
		Input.action_release(&"move_down")
		await _wait_physics(5)
		if bars.get(&"shut") != true:
			err = "once the hero is in the room, the bars should drop"
		elif hero.global_position.z < 1.3:
			err = "the bars should drop behind the hero, not on them; the hero is at z %.2f" \
					% hero.global_position.z
	_close(dungeon)
	return err


# The bars rise only when the last foe in the room has fallen.
func test_s21_bars_open_when_the_last_foe_falls() -> Variant:
	var dungeon := await _open_dungeon("Blob,Bat")
	var bars := _moved(dungeon, "Room/North/Bars", "Bars")
	var blob := dungeon.get_node("Blob") as Node3D
	var bat := dungeon.get_node("Bat") as Node3D
	blob.set(&"health", 1)
	blob.get_node("Hurtbox").call(&"take_hit", 1, blob.global_position + Vector3.RIGHT)
	await _wait_physics(60)
	var err := ""
	if bars.get(&"shut") != true:
		err = "a hit wakes the blob, which should shut the bars"
	elif is_instance_valid(blob):
		err = "the blob should be gone"
	else:
		await _wait_physics(30)
		if bars.get(&"shut") != true:
			err = "with the bat still there, the bars should stay shut"
		else:
			bat.get_node("Hurtbox").call(&"take_hit", 1, bat.global_position + Vector3.RIGHT)
			await _wait_physics(60)
			if bars.get(&"shut") != false or not (bars.get_node("Shape") as CollisionShape3D).disabled:
				err = "once the last foe falls the bars should rise"
	_close(dungeon)
	return err


func _state_of_foe(foe: Node) -> StringName:
	var state: Variant = foe.get_node("Machine").get(&"state")
	return (state as Node).name if state != null else &""


func _state_of(dungeon: Node) -> StringName:
	var state := dungeon.get_node("Hero/Machine").get(&"state") as Node
	return state.name if state != null else &""


# A new run's dungeon. Its foes are taken out but for those named in `keep`
# (commas between), so a test of the hero isn't bitten halfway through, and
# a test of one foe isn't shot by another.
func _open_dungeon(keep := "") -> Node3D:
	get_tree().root.get_node("Saves").call(&"new_run", 1)
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate() as Node3D
	var kept := keep.split(",", false)
	var foes := dungeon.find_children("*", "", true, false).filter(
			func(node: Node) -> bool: return node.is_in_group(&"foes") and not String(node.name) in kept)
	for foe: Node in foes:
		foe.free()
	add_child(dungeon)
	await _wait_physics(2)
	return dungeon


func _wait_physics(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


# Presses an action for one physics frame, as a quick tap does, then waits
# one more: the game sees a press on the frame after it.
func _tap(action: StringName) -> void:
	Input.action_press(action)
	await get_tree().physics_frame
	Input.action_release(action)
	await get_tree().physics_frame


func _close(node: Node) -> void:
	for action: StringName in [&"move_left", &"move_right", &"move_up", &"move_down", &"attack", &"dodge"]:
		Input.action_release(action)
	# A hero who fell opened the end screen, which pauses the game, and a hit
	# may have left a hit-stop running.
	get_tree().paused = false
	Engine.time_scale = 1.0
	if is_instance_valid(node):
		if get_tree().current_scene == node:
			get_tree().current_scene = null
		node.free()


# A node that step 22 moved into the room: its path from then on, or its
# path in the dungeon before.
func _moved(dungeon: Node, in_room: String, before: String) -> Node:
	var node := dungeon.get_node_or_null(in_room)
	return node if node != null else dungeon.get_node_or_null(before)
