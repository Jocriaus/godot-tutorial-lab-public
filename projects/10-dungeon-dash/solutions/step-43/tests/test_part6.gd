# SPDX-License-Identifier: MIT
# Tests for Part 6 (steps 34 to 38): two players.
# They reach the game only through paths, node names and dynamic calls, so this
# file loads in the project as it stands after any step.
extends Node


# Step 34: which device pressed it -------------------------------------------------

const HERO_SCENE := "res://scenes/hero.tscn"
const PLAYER_INPUT := "res://scripts/player_input.gd"
const DUNGEON_SCENE := "res://scenes/dungeon.tscn"
const CHEST_SCENE := "res://scenes/chest.tscn"
## Seed MOSS, floor 1: the chest room, and the middle of a room.
const MOSS_CHEST := Vector2i(4, 1)
const MIDDLE := Vector3(6.5, 0, 4.5)
## Every device; the keyboard and the mouse; the first two controllers.
const ALL_DEVICES := -1
const KEYBOARD := 16
const MOUSE := 32
const PAD_1 := 0
const PAD_2 := 1


# The hero carries a PlayerInput, on every device to start with: one player
# alone plays as before.
func test_s34_the_hero_has_a_player_input() -> Variant:
	var hero := (load(HERO_SCENE) as PackedScene).instantiate()
	var input := hero.get_node_or_null("PlayerInput")
	var path := ""
	var device: Variant = null
	if input != null and input.get_script() != null:
		path = (input.get_script() as Script).resource_path
		device = input.get(&"device")
	hero.free()
	if path != PLAYER_INPUT:
		return "hero.tscn needs a Node named PlayerInput with %s" % PLAYER_INPUT
	if device != ALL_DEVICES:
		return "a hero's PlayerInput starts on every device (-1), not %s" % device
	return ""


# Every input event names its device: the keyboard 16, the mouse 32 and a
# controller its number from 0. The keyboard's player has the mouse too.
func test_s34_devices_and_their_players() -> Variant:
	if InputEvent.DEVICE_ID_KEYBOARD != KEYBOARD or InputEvent.DEVICE_ID_MOUSE != MOUSE:
		return "Godot names the keyboard %d and the mouse %d, not 16 and 32" \
				% [InputEvent.DEVICE_ID_KEYBOARD, InputEvent.DEVICE_ID_MOUSE]
	var wanted := {ALL_DEVICES: [KEYBOARD, MOUSE, PAD_1, PAD_2], KEYBOARD: [KEYBOARD, MOUSE],
			PAD_1: [PAD_1], PAD_2: [PAD_2]}
	for device: int in wanted:
		var input := _player_input(device)
		for from: int in [KEYBOARD, MOUSE, PAD_1, PAD_2]:
			var owns: bool = input.call(&"owns", from)
			if owns != (from in wanted[device]):
				input.free()
				return "a player on device %d should %s events from device %d" \
						% [device, "take" if not owns else "not take", from]
		input.free()
	return ""


# A player on the first controller moves and attacks with it, and not with
# the keyboard or the second controller; a press counts once.
func test_s34_a_player_reads_only_their_device() -> Variant:
	var input := _player_input(PAD_1)
	add_child(input)
	await _physics(1)
	_send(&"move_right", KEYBOARD, true)
	_send(&"attack", KEYBOARD, true)
	_send(&"attack", PAD_2, true)
	_send(&"move_right", PAD_2, true)
	await _physics(1)
	var others := Vector2(input.call(&"get_vector", &"move_left", &"move_right", &"move_up", &"move_down"))
	var others_attack: bool = input.call(&"is_action_just_pressed", &"attack")
	_send(&"move_right", PAD_1, true)
	_send(&"attack", PAD_1, true)
	await _physics(1)
	var mine := Vector2(input.call(&"get_vector", &"move_left", &"move_right", &"move_up", &"move_down"))
	var mine_attack: bool = input.call(&"is_action_just_pressed", &"attack")
	await _physics(1)
	var still: bool = input.call(&"is_action_just_pressed", &"attack")
	_send(&"move_right", PAD_1, false)
	await _physics(1)
	var let_go := Vector2(input.call(&"get_vector", &"move_left", &"move_right", &"move_up", &"move_down"))
	_release_all()
	input.free()
	if not others.is_zero_approx() or others_attack:
		return "the keyboard and the second controller moved (%s) or attacked (%s) for the first controller's player" \
				% [others, others_attack]
	if not mine.is_equal_approx(Vector2.RIGHT) or not mine_attack:
		return "the first controller should move its player right and attack: moved %s, attacked %s" \
				% [mine, mine_attack]
	if still:
		return "a press should count for one physics step only"
	if not let_go.is_zero_approx():
		return "with the stick let go the player should stop, not move %s" % let_go
	return ""


# A stick held over sends event after event; the press counts only once.
func test_s34_a_held_stick_counts_once() -> Variant:
	var input := _player_input(PAD_1)
	add_child(input)
	await _physics(1)
	var presses := 0
	for value: float in [0.6, 0.8, 1.0, 0.9]:
		_send_axis(&"move_up", PAD_1, value)
		await _physics(1)
		if input.call(&"is_action_just_pressed", &"move_up"):
			presses += 1
	_send_axis(&"move_up", PAD_1, 0.0)
	await _physics(1)
	_send_axis(&"move_up", PAD_1, 1.0)
	await _physics(1)
	var again: bool = input.call(&"is_action_just_pressed", &"move_up")
	_release_all()
	input.free()
	if presses != 1:
		return "pushing the stick up and holding it should be one press, not %d" % presses
	if not again:
		return "let go and pushed again, the stick should press again"
	return ""


# The hero reads their own PlayerInput: set to the first controller, the
# keyboard neither swings their sword nor opens a chest, and the controller
# does both.
func test_s34_the_hero_answers_their_own_device() -> Variant:
	get_tree().root.get_node("Saves").call(&"new_run", 1)
	get_tree().root.get_node("Game").call(&"set_seed_text", "MOSS")
	get_tree().root.get_node("Game").call(&"set_room", MOSS_CHEST)
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate() as Node3D
	add_child(dungeon)
	await _physics(2)
	var hero := dungeon.get_node("Hero") as Node3D
	hero.get_node("PlayerInput").set(&"device", PAD_1)
	hero.call(&"place", MIDDLE + Vector3(0, 0, 1.2), Vector3.FORWARD)
	var chest: Node3D = null
	for child in dungeon.get_node("Room").get_children():
		if child.scene_file_path == CHEST_SCENE:
			chest = child
	var machine := hero.get_node("Machine")
	await _physics(2)
	await _tap(&"interact", KEYBOARD)
	await _tap(&"attack", KEYBOARD)
	var keyboard_open: bool = chest != null and chest.get(&"is_open")
	var keyboard_state := str((machine.get(&"state") as Node).name)
	await _tap(&"interact", PAD_1)
	var pad_open: bool = chest != null and chest.get(&"is_open")
	await _tap(&"attack", PAD_1)
	var pad_state := str((machine.get(&"state") as Node).name)
	var had_chest := chest != null
	_release_all()
	get_tree().paused = false
	dungeon.free()
	if not had_chest:
		return "seed MOSS's chest room should hold a chest"
	if keyboard_open or keyboard_state == "Attack":
		return "on the first controller, the hero answered the keyboard: chest open %s, state %s" \
				% [keyboard_open, keyboard_state]
	if not pad_open or pad_state != "Attack":
		return "the first controller should open the chest and swing: chest open %s, state %s" \
				% [pad_open, pad_state]
	return ""


# Step 35: Player 2 joins ----------------------------------------------------------

const HERO_2_SCENE := "res://scenes/hero_2.tscn"
## Player 2's colours: the second skin, the blue tunic, the tail of hair.
const HERO_2_LOOK := {"Doll/Body": "res://assets/art/char_hero_0bas_body_v02.tres",
		"Doll/Outfit": "res://assets/art/char_hero_1out_tunc_v02.tres",
		"Doll/Hair": "res://assets/art/char_hero_4har_tail_v01.tres"}
const LEAVE_TEXT := "Player 2 Leaves"


# Player 2's hero is the hero in other colours: hero_2.tscn inherits
# hero.tscn, plays as player 2, and wears the second skin, the blue tunic
# and other hair.
func test_s35_player_2s_hero() -> Variant:
	if not ResourceLoader.exists(HERO_2_SCENE):
		return "%s is missing" % HERO_2_SCENE
	var scene := load(HERO_2_SCENE) as PackedScene
	var base := scene.get_state().get_node_instance(0)
	var hero := scene.instantiate()
	var one := (load(HERO_SCENE) as PackedScene).instantiate()
	var err := ""
	if base == null or base.resource_path != HERO_SCENE:
		err = "hero_2.tscn should be a scene inherited from hero.tscn"
	elif hero.get(&"player") != 2 or one.get(&"player") != 1:
		err = "hero.tscn plays as player 1 and hero_2.tscn as player 2, not %s and %s" \
				% [one.get(&"player"), hero.get(&"player")]
	else:
		for layer: String in HERO_2_LOOK:
			var frames := hero.get_node(layer).get(&"sprite_frames") as Resource
			if frames == null or frames.resource_path != HERO_2_LOOK[layer]:
				err = "Player 2's %s should show %s" % [layer, HERO_2_LOOK[layer]]
				break
	hero.free()
	one.free()
	return err


# Each player has their own hearts: Player 2's are kept as "hearts_2", full
# in a new run, and a hurt to one is not a hurt to the other.
func test_s35_hearts_for_each_player() -> Variant:
	var game := get_tree().root.get_node("Game")
	get_tree().root.get_node("Saves").call(&"new_run", 1)
	var full := [int(game.call(&"hearts", 1)), int(game.call(&"hearts", 2))]
	game.call(&"add_hearts", -2, 2)
	var after := [int(game.call(&"hearts", 1)), int(game.call(&"hearts", 2))]
	var kept: Variant = (get_tree().root.get_node("Saves").get(&"state") as Dictionary).get("hearts_2")
	if full != [6, 6]:
		return "a new run gives both players 6 half hearts, not %s" % [full]
	if after != [6, 4] or kept != 4:
		return "two half hearts off Player 2 should leave [6, 4] and hearts_2 4, not %s and %s" \
				% [after, kept]
	return ""


# Start on a device Player 1 isn't playing with adds Player 2's hero, on that
# device, with their hearts on the HUD and a way to leave in the pause menu;
# Player 1 keeps the device they played with. Start on Player 2's device then
# pauses.
func test_s35_start_on_another_device_joins() -> Variant:
	var dungeon := await _moss_dungeon()
	await _tap(&"move_right", KEYBOARD)
	_send(&"pause", PAD_1, true)
	await _physics(3)
	_send(&"pause", PAD_1, false)
	await _physics(2)
	var hero_2 := dungeon.get_node_or_null("Hero2")
	var paused_on_join := get_tree().paused
	var devices := [dungeon.get_node("Hero/PlayerInput").get(&"device"),
			hero_2.get_node("PlayerInput").get(&"device") if hero_2 != null else null]
	var row_shown: bool = dungeon.get_node("Hud/Corner/Hearts2").visible
	var leave := _leave_button(dungeon)
	var leave_shown := leave != null and leave.visible
	var in_group := hero_2 != null and hero_2.is_in_group(&"heroes")
	await _tap(&"pause", PAD_1)
	var paused_by_2 := get_tree().paused
	var heroes := get_tree().get_nodes_in_group(&"heroes").size()
	_release_all()
	get_tree().paused = false
	dungeon.free()
	if not in_group:
		return "Start on the first controller, with Player 1 on the keyboard, should add Hero2"
	if paused_on_join:
		return "joining should not pause the game"
	if devices != [KEYBOARD, PAD_1]:
		return "Player 1 should keep the keyboard and Player 2 take the controller, not %s" % [devices]
	if not row_shown or not leave_shown:
		return "with Player 2 in, their hearts (Hud/Corner/Hearts2) and %s should show" % LEAVE_TEXT
	if not paused_by_2 or heroes != 2:
		return "Start on Player 2's controller should pause, not add a hero (%d heroes)" % heroes
	return ""


# Start on the device Player 1 plays with pauses, as before: nobody joins.
func test_s35_start_on_player_1s_device_pauses() -> Variant:
	var dungeon := await _moss_dungeon()
	await _tap(&"move_right", KEYBOARD)
	await _tap(&"pause", KEYBOARD)
	var paused := get_tree().paused
	var joined := dungeon.get_node_or_null("Hero2") != null
	var row_shown: bool = dungeon.get_node("Hud/Corner/Hearts2").visible
	_release_all()
	get_tree().paused = false
	dungeon.free()
	if joined or not paused:
		return "Start on Player 1's keyboard should pause, not add Player 2"
	if row_shown:
		return "alone, Player 1's hearts are the only ones on the HUD"
	return ""


# A hit on Player 2 takes their hearts, not Player 1's. Player 2 Leaves, in
# the pause menu, takes their hero out, and Player 1 plays on every device
# again.
func test_s35_player_2_is_hurt_and_leaves() -> Variant:
	var game := get_tree().root.get_node("Game")
	var dungeon := await _moss_dungeon()
	await _tap(&"move_right", KEYBOARD)
	await _tap(&"pause", PAD_1)
	var hero_2 := dungeon.get_node_or_null("Hero2")
	if hero_2 == null:
		_release_all()
		dungeon.free()
		return "Start on the first controller should add Hero2"
	hero_2.get_node("Hurtbox").emit_signal(&"hit", 1, Vector3(0, 0, -5))
	await _physics(2)
	var hearts := [int(game.call(&"hearts", 1)), int(game.call(&"hearts", 2))]
	_leave_button(dungeon).emit_signal(&"pressed")
	await _physics(2)
	var gone := not is_instance_valid(hero_2) or hero_2.is_queued_for_deletion()
	var device: Variant = dungeon.get_node("Hero/PlayerInput").get(&"device")
	var row_shown: bool = dungeon.get_node("Hud/Corner/Hearts2").visible
	var leave := _leave_button(dungeon)
	var leave_shown := leave != null and leave.visible
	_release_all()
	get_tree().paused = false
	dungeon.free()
	if hearts != [6, 5]:
		return "a hit on Player 2 should leave hearts [6, 5], not %s" % [hearts]
	if not gone or device != ALL_DEVICES:
		return "%s should take Hero2 out and give Player 1 every device (%s)" % [LEAVE_TEXT, device]
	if row_shown or leave_shown:
		return "once Player 2 has left, their hearts and %s should hide" % LEAVE_TEXT
	return ""


# Step 36: one camera for two ------------------------------------------------------

## How far apart the two heroes may be, in metres, and the blur's sharp band
## for one hero.
const LEASH := 8.0
const SHARP := 2.0


# With two heroes the camera looks at the middle of them: heroes 2 m apart
# put it where one hero standing between them would. Alone again, it looks
# at Player 1.
func test_s36_the_camera_looks_between_the_heroes() -> Variant:
	var dungeon := await _moss_dungeon()
	var hero := dungeon.get_node("Hero") as Node3D
	var camera := dungeon.get_node("Camera") as Node3D
	var high := hero.position.y
	var west := Vector3(5.5, high, 4.5)
	var east := Vector3(7.5, high, 4.5)
	var middle := Vector3(6.5, high, 4.5)
	hero.call(&"place", west, Vector3.BACK)
	camera.call(&"jump")
	var alone_west := camera.position
	hero.call(&"place", middle, Vector3.BACK)
	camera.call(&"jump")
	var alone_middle := camera.position
	await _join_on(PAD_1)
	var hero_2 := dungeon.get_node_or_null("Hero2") as Node3D
	if hero_2 == null:
		_release_all()
		dungeon.free()
		return "Start on the first controller should add Hero2"
	hero.call(&"place", west, Vector3.BACK)
	hero_2.call(&"place", east, Vector3.BACK)
	camera.call(&"jump")
	var both := camera.position
	_leave_button(dungeon).emit_signal(&"pressed")
	hero.call(&"place", west, Vector3.BACK)
	camera.call(&"jump")
	var after := camera.position
	_release_all()
	dungeon.free()
	if alone_west.is_equal_approx(alone_middle):
		return "the camera should move when the hero does"
	if not both.is_equal_approx(alone_middle):
		return "heroes at x 5.5 and 7.5 should put the camera at %s, as one at 6.5 does, not %s" % [
				alone_middle, both]
	if not after.is_equal_approx(alone_west):
		return "once Player 2 leaves, the camera should look at Player 1 again"
	return ""


# The blur is sharp round the middle of the two heroes, and its sharp band
# grows by half the distance between them along the way the camera looks, so
# the blocks round both stay sharp.
func test_s36_the_blur_holds_both_heroes() -> Variant:
	var dungeon := await _moss_dungeon()
	await _join_on(PAD_1)
	var hero := dungeon.get_node("Hero") as Node3D
	var hero_2 := dungeon.get_node_or_null("Hero2") as Node3D
	if hero_2 == null:
		_release_all()
		dungeon.free()
		return "Start on the first controller should add Hero2"
	var high := hero.position.y
	hero.call(&"place", Vector3(6.5, high, 2.5), Vector3.BACK)
	hero_2.call(&"place", Vector3(6.5, high, 6.5), Vector3.BACK)
	# process_frame comes just before every node's _process(): the second
	# one comes after the blur has had its turn.
	await get_tree().process_frame
	await get_tree().process_frame
	var material := (dungeon.get_node("Camera/DepthBlur") as MeshInstance3D).material_override as ShaderMaterial
	var focus: Variant = material.get_shader_parameter(&"focus")
	var sharp: Variant = material.get_shader_parameter(&"sharp")
	_release_all()
	dungeon.free()
	if not (focus is Vector3 and (focus as Vector3).distance_to(Vector3(6.5, high, 4.5)) < 0.01):
		return "the blur should focus on the middle of the heroes, (6.5, %.2f, 4.5), not %s" % [
				high, focus]
	if not (sharp is float and absf(sharp - (SHARP + 2.0)) < 0.01):
		return "heroes 4 m apart along the view should make the sharp band %.1f m, not %s" % [
				SHARP + 2.0, sharp]
	return ""


# Two play on a leash: Player 2 walking away from Player 1 stops 8 m from
# them, can still walk round them, and walks back freely; alone again,
# Player 1 walks where they like.
func test_s36_the_leash_holds_them_together() -> Variant:
	var dungeon := await _moss_dungeon()
	await _join_on(PAD_1)
	var hero := dungeon.get_node("Hero") as Node3D
	var hero_2 := dungeon.get_node_or_null("Hero2") as Node3D
	if hero_2 == null:
		_release_all()
		dungeon.free()
		return "Start on the first controller should add Hero2"
	var high := hero.position.y
	hero.call(&"place", Vector3(2.5, high, 6.5), Vector3.RIGHT)
	hero_2.call(&"place", Vector3(3.5, high, 6.5), Vector3.RIGHT)
	_send_axis(&"move_right", PAD_1, 1.0)
	await _physics(180)
	var held := _flat_distance(hero, hero_2)
	_send_axis(&"move_right", PAD_1, 0.0)
	var at_leash := hero_2.position
	_send_axis(&"move_down", PAD_1, 1.0)
	await _physics(20)
	_send_axis(&"move_down", PAD_1, 0.0)
	var went_round := hero_2.position.z > at_leash.z + 0.5
	var round_distance := _flat_distance(hero, hero_2)
	_send_axis(&"move_left", PAD_1, 1.0)
	await _physics(20)
	_send_axis(&"move_left", PAD_1, 0.0)
	var back := _flat_distance(hero, hero_2) < round_distance - 0.5
	_leave_button(dungeon).emit_signal(&"pressed")
	await _physics(2)
	hero.call(&"place", Vector3(2.5, high, 6.5), Vector3.RIGHT)
	_send(&"move_right", KEYBOARD, true)
	await _physics(200)
	_send(&"move_right", KEYBOARD, false)
	var alone_x := hero.position.x
	_release_all()
	dungeon.free()
	if held > LEASH + 0.01 or held < LEASH - 0.1:
		return "Player 2 walking away should stop %.0f m from Player 1, not %.2f m" % [LEASH, held]
	if not went_round or round_distance > LEASH + 0.05:
		return "at the leash, Player 2 should still walk round Player 1 (%.2f m)" % round_distance
	if not back:
		return "at the leash, Player 2 should walk back towards Player 1"
	if alone_x - 2.5 < LEASH + 0.2:
		return "alone, Player 1 should walk further than a leash's length, not %.2f m" % [
				alone_x - 2.5]
	return ""

# Step 37: playing together --------------------------------------------------------

const REVIVE_SOUND := "res://assets/audio/sfx_revive.wav"
const COIN_SCENE := "res://scenes/coin.tscn"
const KEY_SCENE := "res://scenes/key.tscn"
const BLOB_SCENE := "res://scenes/blob.tscn"
## Half hearts a hero gets up with: one heart.
const REVIVE_HEARTS := 2
## Seed MOSS, floor 1: the fight room east of the start; east is side 1.
const MOSS_FIGHT := Vector2i(3, 2)
const EAST := 1


# Out of hearts while their partner stands, a hero lies down and the run goes
# on. Their own interact does nothing, nor does their partner's from 4 m
# away; their partner's from beside them helps them up: the fall played
# backwards, the revive sound, one heart, and on their feet.
func test_s37_a_partner_helps_the_fallen_up() -> Variant:
	var game := get_tree().root.get_node("Game")
	var dungeon := await _moss_dungeon()
	await _join_on(PAD_1)
	var hero := dungeon.get_node("Hero") as Node3D
	var hero_2 := dungeon.get_node_or_null("Hero2") as Node3D
	if hero_2 == null:
		_release_all()
		dungeon.free()
		return "Start on the first controller should add Hero2"
	var high := hero.position.y
	hero.call(&"place", Vector3(4.5, high, 3.5), Vector3.RIGHT)
	hero_2.call(&"place", Vector3(8.5, high, 3.5), Vector3.LEFT)
	await _knock_down(hero_2, 2)
	await _physics(80)
	var down := _state_of(hero_2) == &"Down"
	var lost := (dungeon.get_node("EndScreen") as CanvasLayer).visible
	await _tap(&"interact", PAD_1)
	var own_help := _state_of(hero_2) != &"Down"
	await _tap(&"interact", KEYBOARD)
	var far_help := _state_of(hero_2) != &"Down"
	hero.call(&"place", hero_2.position + Vector3(-1.0, 0, 0), Vector3.RIGHT)
	await _tap(&"interact", KEYBOARD)
	var rising := _state_of(hero_2)
	var sound := hero_2.get_node("Voice").get(&"stream") as AudioStream
	var hearts := int(game.call(&"hearts", 2))
	await _physics(120)
	var after := _state_of(hero_2)
	_release_all()
	dungeon.free()
	if not down:
		return "Player 2 out of hearts should lie in Down"
	if lost:
		return "with Player 1 standing, Player 2 down shouldn't end the run"
	if own_help or far_help:
		return "neither the fallen hero's interact nor a partner's 4 m away should help them up"
	if rising != &"Rise":
		return "Player 1's interact beside Player 2 should send them to Rise, not %s" % rising
	if sound == null or sound.resource_path != REVIVE_SOUND:
		return "getting up should play sfx_revive"
	if hearts != REVIVE_HEARTS:
		return "a hero helped up should have %d half hearts, not %d" % [REVIVE_HEARTS, hearts]
	if after != &"Idle":
		return "once up, Player 2 should stand in Idle, not %s" % after
	return ""


# The run is lost only when every hero is down: Player 2 down, then Player 1.
func test_s37_the_run_ends_when_both_are_down() -> Variant:
	var dungeon := await _moss_dungeon()
	await _join_on(PAD_1)
	var hero := dungeon.get_node("Hero") as Node3D
	var hero_2 := dungeon.get_node_or_null("Hero2") as Node3D
	if hero_2 == null:
		_release_all()
		dungeon.free()
		return "Start on the first controller should add Hero2"
	var end_screen := dungeon.get_node("EndScreen") as CanvasLayer
	await _knock_down(hero_2, 2)
	await _physics(80)
	var one_down := end_screen.visible
	await _knock_down(hero, 1)
	for i in 120:
		await get_tree().physics_frame
		if end_screen.visible:
			break
	var heading := (end_screen.get_node("Dim/Panel/Menu/Heading") as Label).text
	var both_down := end_screen.visible
	_release_all()
	get_tree().paused = false
	dungeon.free()
	if one_down:
		return "one hero down while the other stands shouldn't end the run"
	if not both_down or heading != "Fallen":
		return "both heroes down should end the run: the end screen saying Fallen"
	return ""


# Foes go for the nearest hero who is up: the hero beside the blob, until they
# are down, then their partner.
func test_s37_foes_pass_over_a_fallen_hero() -> Variant:
	var dungeon := await _moss_dungeon()
	await _join_on(PAD_1)
	var hero := dungeon.get_node("Hero") as Node3D
	var hero_2 := dungeon.get_node_or_null("Hero2") as Node3D
	if hero_2 == null:
		_release_all()
		dungeon.free()
		return "Start on the first controller should add Hero2"
	var high := hero.position.y
	hero.call(&"place", Vector3(5.5, high, 3.5), Vector3.RIGHT)
	hero_2.call(&"place", Vector3(9.5, high, 3.5), Vector3.LEFT)
	var blob := (load(BLOB_SCENE) as PackedScene).instantiate() as Node3D
	blob.position = Vector3(6.5, high, 3.5)
	dungeon.add_child(blob)
	await _physics(2)
	var first: Variant = blob.call(&"nearest_hero")
	await _knock_down(hero, 1)
	var then: Variant = blob.call(&"nearest_hero")
	var first_name := (first as Node).name if first != null else &"nobody"
	var then_name := (then as Node).name if then != null else &"nobody"
	_release_all()
	dungeon.free()
	if first_name != &"Hero":
		return "the blob's nearest hero should be Hero, beside it, not %s" % first_name
	if then_name != &"Hero2":
		return "with Hero down, the blob's nearest hero should be Hero2, not %s" % then_name
	return ""


# The heroes share one purse: a coin or a key either takes counts for both,
# in the one row of the HUD. A hero lying down takes nothing.
func test_s37_coins_and_keys_are_shared() -> Variant:
	var game := get_tree().root.get_node("Game")
	var dungeon := await _moss_dungeon()
	await _join_on(PAD_1)
	var hero_2 := dungeon.get_node_or_null("Hero2") as Node3D
	if hero_2 == null:
		_release_all()
		dungeon.free()
		return "Start on the first controller should add Hero2"
	var before := [int(game.call(&"coins")), int(game.call(&"keys"))]
	for path in [COIN_SCENE, KEY_SCENE]:
		var pickup := (load(path) as PackedScene).instantiate() as Node3D
		pickup.position = hero_2.position
		dungeon.add_child(pickup)
	await _physics(4)
	var taken := [int(game.call(&"coins")), int(game.call(&"keys"))]
	await _knock_down(hero_2, 2)
	var coin := (load(COIN_SCENE) as PackedScene).instantiate() as Node3D
	coin.position = hero_2.position
	dungeon.add_child(coin)
	await _physics(4)
	var while_down := int(game.call(&"coins"))
	var left := is_instance_valid(coin) and not coin.is_queued_for_deletion()
	_release_all()
	dungeon.free()
	if taken != [before[0] + 1, before[1] + 1]:
		return "a coin and a key Player 2 takes should count for both: %s, not %s" % [
				[before[0] + 1, before[1] + 1], taken]
	if while_down != taken[0] or not left:
		return "a hero lying down shouldn't take a coin"
	return ""


# Foes in a room entered while two play take half as many hits again,
# rounded up.
func test_s37_foes_are_tougher_for_two() -> Variant:
	get_tree().root.get_node("Saves").call(&"new_run", 1)
	var game := get_tree().root.get_node("Game")
	game.call(&"set_seed_text", "MOSS")
	game.call(&"set_room", MOSS_FIGHT)
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate() as Node3D
	add_child(dungeon)
	await _physics(3)
	var alone := _foe_health()
	dungeon.free()
	dungeon = await _moss_dungeon()
	await _join_on(PAD_1)
	dungeon.call(&"_change_room", EAST)
	await _physics(3)
	var two := _foe_health()
	_release_all()
	dungeon.free()
	if alone.is_empty():
		return "seed MOSS's room %s should hold foes" % MOSS_FIGHT
	var expect: Array[int] = []
	for health in alone:
		expect.append(ceili(health * 1.5))
	if two != expect:
		return "for two, the foes' health should be %s (alone %s), not %s" % [expect, alone, two]
	return ""


# Player 2 leaving while Player 1 lies down leaves nobody to help them up: the
# run is lost.
func test_s37_leaving_a_fallen_partner() -> Variant:
	var dungeon := await _moss_dungeon()
	await _join_on(PAD_1)
	if dungeon.get_node_or_null("Hero2") == null:
		_release_all()
		dungeon.free()
		return "Start on the first controller should add Hero2"
	var end_screen := dungeon.get_node("EndScreen") as CanvasLayer
	await _knock_down(dungeon.get_node("Hero"), 1)
	await _physics(80)
	var one_down := end_screen.visible
	_leave_button(dungeon).emit_signal(&"pressed")
	await _physics(2)
	var lost := end_screen.visible
	_release_all()
	get_tree().paused = false
	dungeon.free()
	if one_down:
		return "Player 1 down while Player 2 stands shouldn't end the run"
	if not lost:
		return "Player 2 leaving while Player 1 lies down should end the run"
	return ""


# While two play, a hero lying down gets up when the room is cleared: the
# last foe's fall. Alone in the room, here, the event bus's foe_fell is it.
func test_s37_a_cleared_room_gets_the_fallen_up() -> Variant:
	var dungeon := await _moss_dungeon()
	await _join_on(PAD_1)
	var hero_2 := dungeon.get_node_or_null("Hero2") as Node3D
	if hero_2 == null:
		_release_all()
		dungeon.free()
		return "Start on the first controller should add Hero2"
	await _knock_down(hero_2, 2)
	var down := _state_of(hero_2) == &"Down"
	var foe := Node3D.new()
	dungeon.add_child(foe)
	get_tree().root.get_node("Events").emit_signal(&"foe_fell", foe)
	var rising := _state_of(hero_2)
	_release_all()
	dungeon.free()
	if not down:
		return "Player 2 out of hearts should lie in Down"
	if rising != &"Rise":
		return "the room cleared, Player 2 should get up (Rise), not stay in %s" % rising
	return ""


# A save made while Player 1 lay down (a save from the pause menu, with
# Player 2 on their feet) comes back with Player 1 standing, with a heart.
func test_s37_a_save_with_player_1_down() -> Variant:
	var game := get_tree().root.get_node("Game")
	get_tree().root.get_node("Saves").call(&"new_run", 1)
	game.call(&"set_seed_text", "MOSS")
	game.call(&"add_hearts", -int(game.call(&"hearts")))
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate() as Node3D
	add_child(dungeon)
	await _physics(3)
	var hearts := int(game.call(&"hearts"))
	var state := _state_of(dungeon.get_node("Hero"))
	dungeon.free()
	if hearts != REVIVE_HEARTS or state != &"Idle":
		return "Player 1 saved with no hearts should start standing (Idle) with %d half hearts, not %s with %d" % [
				REVIVE_HEARTS, state, hearts]
	return ""


# Step 38: prompts for each player -------------------------------------------------

const PROMPT_HINT := "res://shell/prompt_hint.tscn"
const BRAND_ICONS := "res://assets/ui/prompt_glyphs_brands.png"
const COURSE_ICONS := "res://assets/ui/prompt_glyphs.png"
## Prompts.Brand: Xbox and PlayStation, and the height of a brand's row of
## glyphs.
const XBOX := 1
const PLAYSTATION := 2
const GLYPH_SIZE := 12
const OPEN_TEXT := "Open"
const UNLOCK_TEXT := "Unlock"
const HELP_TEXT := "Help up"


# A prompt on one device shows that device's binding, whatever was used last:
# the keycap for the keyboard while a controller was used last, the
# controller's button while the keyboard was. On -1 it follows the device used
# last, as before. Its text can change after it is made.
func test_s38_a_prompt_for_one_device() -> Variant:
	var prompts := get_tree().root.get_node("Prompts")
	var hint := (load(PROMPT_HINT) as PackedScene).instantiate() as Control
	add_child(hint)
	var device_at_first: Variant = hint.get(&"device")
	prompts.set(&"using_controller", true)
	hint.call(&"refresh")
	var last_used := _shows_glyph(hint)
	hint.set(&"device", KEYBOARD)
	var keyboard := _shows_glyph(hint)
	var key_name := str((hint.get_node("Key/KeyName") as Label).text)
	prompts.set(&"using_controller", false)
	hint.set(&"device", PAD_1)
	var pad := _shows_glyph(hint)
	hint.set(&"text", OPEN_TEXT)
	var text := str((hint.get_node("Text") as Label).text)
	hint.free()
	_release_all()
	if device_at_first != -1:
		return "a PromptHint's device should start at -1, the device used last, not %s" % [device_at_first]
	if not last_used:
		return "on -1, with a controller used last, the prompt should show the controller's glyph"
	if keyboard or key_name != "E":
		return "on the keyboard (16) it should show the keycap E while a controller was used last; glyph %s, key %s" \
				% [keyboard, key_name]
	if not pad:
		return "on the first controller (0) it should show its glyph while the keyboard was used last"
	if text != OPEN_TEXT:
		return "setting text should show it at once: %s" % text
	return ""


# Two controllers of two brands: each prompt shows its own controller's glyphs.
# A brand picked in Options shows on both.
func test_s38_each_controller_its_own_brand() -> Variant:
	var prompts := get_tree().root.get_node("Prompts")
	var settings := get_tree().root.get_node("Settings")
	var style_before: Variant = settings.get(&"prompt_style")
	settings.set(&"prompt_style", 0)
	prompts.call(&"note_pad", PAD_1, "DualSense Wireless Controller", {})
	var first := (load(PROMPT_HINT) as PackedScene).instantiate() as Control
	var second := (load(PROMPT_HINT) as PackedScene).instantiate() as Control
	first.set(&"device", PAD_1)
	second.set(&"device", PAD_2)
	add_child(first)
	add_child(second)
	var first_row := _glyph_row(first)
	var second_row := _glyph_row(second)
	settings.set(&"prompt_style", XBOX)
	first.call(&"refresh")
	second.call(&"refresh")
	var picked := [_glyph_row(first), _glyph_row(second)]
	settings.set(&"prompt_style", style_before)
	first.free()
	second.free()
	_release_all()
	if first_row != "brands %d" % PLAYSTATION:
		return "a DualSense on controller 1 should show PlayStation glyphs, not %s" % first_row
	if second_row != "course":
		return "controller 2, of no known brand, should show the course's glyphs, not %s" % second_row
	if picked != ["brands %d" % XBOX, "brands %d" % XBOX]:
		return "with Xbox picked in Options, both should show Xbox glyphs, not %s" % [picked]
	return ""


# By the closed chest, the hero's prompt says Open over their head; once it is
# open, or away from it, there is no prompt. By the locked south door it says
# Unlock, and once a key has opened it, nothing.
func test_s38_the_hero_offers_what_is_in_reach() -> Variant:
	get_tree().root.get_node("Saves").call(&"new_run", 1)
	get_tree().root.get_node("Game").call(&"set_seed_text", "MOSS")
	get_tree().root.get_node("Game").call(&"set_room", MOSS_CHEST)
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate() as Node3D
	add_child(dungeon)
	await _physics(2)
	var hero := dungeon.get_node("Hero") as Node3D
	var prompt := dungeon.get_node_or_null("Hud/Prompt1") as Control
	if prompt == null:
		dungeon.free()
		return "the HUD should have a PromptHint named Prompt1"
	hero.call(&"place", MIDDLE + Vector3(0, 0, 1.2), Vector3.FORWARD)
	await _physics(2)
	await _frames(2)
	var offer := str(hero.call(&"offer"))
	var shown := prompt.visible
	var text := str(prompt.get(&"text"))
	var feet := (dungeon.get_node("Camera") as Camera3D).unproject_position(hero.global_position)
	var box := prompt.get_rect()
	await _tap(&"interact", KEYBOARD)
	await _frames(2)
	var open_offer := str(hero.call(&"offer"))
	var open_shown := prompt.visible
	hero.call(&"place", MIDDLE + Vector3(-4, 0, 1.2), Vector3.FORWARD)
	await _physics(2)
	var far_offer := str(hero.call(&"offer"))
	hero.call(&"place", Vector3(6.5, 0, 7.2), Vector3.BACK)
	await _physics(2)
	var lock_offer := str(hero.call(&"offer"))
	get_tree().root.get_node("Game").call(&"add_keys", 1)
	await _tap(&"interact", KEYBOARD)
	var unlocked_offer := str(hero.call(&"offer"))
	_release_all()
	dungeon.free()
	if offer != OPEN_TEXT or not shown or text != OPEN_TEXT:
		return "by the closed chest the hero should offer %s and Prompt1 show it; offer %s, shown %s, text %s" \
				% [OPEN_TEXT, offer, shown, text]
	if absf(box.get_center().x - feet.x) > 2.0 or box.end.y > feet.y:
		return "the prompt should sit centred over the hero: prompt %s, feet on screen %s" % [box, feet]
	if open_offer != "" or open_shown:
		return "the open chest should offer nothing and hide the prompt; offer %s, shown %s" % [open_offer, open_shown]
	if far_offer != "":
		return "away from everything the hero should offer nothing, not %s" % far_offer
	if lock_offer != UNLOCK_TEXT or unlocked_offer != "":
		return "by the locked door the hero should be offered %s, and nothing once it is open: %s, then %s" \
				% [UNLOCK_TEXT, lock_offer, unlocked_offer]
	return ""


# Two players: each prompt shows the buttons of its own player's device,
# Player 1's keycap even after Player 2's controller was used last. Player 2
# beside fallen Player 1 is offered Help up; fallen Player 1 nothing. Once
# Player 2 has helped them up and left, Player 1's prompt follows the device
# used last again, and Player 2's is gone.
func test_s38_each_player_sees_their_own_buttons() -> Variant:
	get_tree().root.get_node("Saves").call(&"new_run", 1)
	get_tree().root.get_node("Game").call(&"set_seed_text", "MOSS")
	get_tree().root.get_node("Game").call(&"set_room", MOSS_CHEST)
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate() as Node3D
	add_child(dungeon)
	await _physics(2)
	await _join_on(PAD_1)
	var hero := dungeon.get_node("Hero") as Node3D
	var hero_2 := dungeon.get_node_or_null("Hero2") as Node3D
	var prompt := dungeon.get_node_or_null("Hud/Prompt1") as Control
	var prompt_2 := dungeon.get_node_or_null("Hud/Prompt2") as Control
	if hero_2 == null or prompt == null or prompt_2 == null:
		_release_all()
		dungeon.free()
		return "Start on the first controller should add Hero2, and the HUD have Prompt1 and Prompt2"
	var high := hero.position.y
	hero.call(&"place", Vector3(MIDDLE.x - 1.1, high, MIDDLE.z + 1.0), Vector3.FORWARD)
	hero_2.call(&"place", Vector3(MIDDLE.x + 1.1, high, MIDDLE.z + 1.0), Vector3.FORWARD)
	await _physics(2)
	await _frames(2)
	var devices := [prompt.get(&"device"), prompt_2.get(&"device")]
	var at_chest := [str(prompt.get(&"text")) if prompt.visible else "",
			str(prompt_2.get(&"text")) if prompt_2.visible else ""]
	var looks := [_shows_glyph(prompt), _shows_glyph(prompt_2)]
	await _knock_down(hero, 1)
	hero_2.call(&"place", hero.position + Vector3(4.0, 0, 0), Vector3.LEFT)
	await _physics(2)
	var far := str(hero_2.call(&"offer"))
	hero_2.call(&"place", hero.position + Vector3(1.0, 0, 0), Vector3.LEFT)
	await _physics(2)
	await _frames(2)
	var help := [str(hero.call(&"offer")), str(hero_2.call(&"offer")),
			prompt.visible, prompt_2.visible, str(prompt_2.get(&"text"))]
	await _tap(&"interact", PAD_1)
	await _physics(100)
	_leave_button(dungeon).emit_signal(&"pressed")
	await _frames(2)
	var after := [prompt.get(&"device"), prompt_2.visible]
	_release_all()
	dungeon.free()
	if devices != [KEYBOARD, PAD_1]:
		return "with two playing, Prompt1 should be on the keyboard (16) and Prompt2 on controller 1 (0), not %s" \
				% [devices]
	if at_chest != [OPEN_TEXT, OPEN_TEXT]:
		return "both heroes by the closed chest should be offered %s: %s" % [OPEN_TEXT, at_chest]
	if looks != [false, true]:
		return "Player 1's prompt should show the keycap and Player 2's the glyph, after Player 2 pressed last: glyph shown %s" \
				% [looks]
	if far != "":
		return "4 m from fallen Player 1, Player 2 should be offered nothing, not %s" % far
	if help != ["", HELP_TEXT, false, true, HELP_TEXT]:
		return "beside fallen Player 1, Player 2 (only) should be offered %s: [P1 offer, P2 offer, P1 shown, P2 shown, P2 text] = %s" \
				% [HELP_TEXT, help]
	if after != [ALL_DEVICES, false]:
		return "once Player 2 leaves, Prompt1 should follow the device used last (-1) and Prompt2 hide: %s" % [after]
	return ""

# Seed MOSS's start room, a new run in slot 1.
func _moss_dungeon() -> Node3D:
	get_tree().root.get_node("Saves").call(&"new_run", 1)
	get_tree().root.get_node("Game").call(&"set_seed_text", "MOSS")
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate() as Node3D
	add_child(dungeon)
	await _physics(3)
	return dungeon


# Player 1 taps right on the keyboard, then Start on `device` brings Player
# 2 in on it.
func _join_on(device: int) -> void:
	await _tap(&"move_right", KEYBOARD)
	await _tap(&"pause", device)


# How far apart two nodes stand along the ground.
func _flat_distance(a: Node3D, b: Node3D) -> float:
	return Vector2(a.position.x - b.position.x, a.position.z - b.position.z).length()


# Leaves `hero` (Player `player`'s) one half heart, hits them, and waits until
# they lie in Down, or two seconds.
func _knock_down(hero: Node3D, player: int) -> void:
	var game := get_tree().root.get_node("Game")
	game.call(&"add_hearts", 1 - int(game.call(&"hearts", player)), player)
	hero.get_node("Hurtbox").call(&"take_hit", 1, hero.global_position + Vector3.RIGHT)
	for i in 120:
		await get_tree().physics_frame
		if _state_of(hero) == &"Down":
			return


# The name of the state `hero`'s Machine is in; nothing for a hero gone.
func _state_of(hero: Variant) -> StringName:
	if not is_instance_valid(hero):
		return &""
	var state := (hero as Node).get_node("Machine").get(&"state") as Node
	return state.name if state != null else &""


# The health of every foe in the room, smallest first.
func _foe_health() -> Array[int]:
	var all: Array[int] = []
	for foe in get_tree().get_nodes_in_group(&"foes"):
		if not foe.is_queued_for_deletion():
			all.append(int(foe.get(&"health")))
	all.sort()
	return all


# The pause menu's Player 2 Leaves button, or null.
func _leave_button(dungeon: Node) -> Button:
	for button in dungeon.get_node("PauseMenu").find_children("*", "Button", true, false):
		if (button as Button).text == LEAVE_TEXT:
			return button
	return null


# A PlayerInput on `device`, not yet in the tree.
func _player_input(device: int) -> Node:
	var input := Node.new()
	input.set_script(load(PLAYER_INPUT))
	input.set(&"device", device)
	return input


# Sends a press or a release of `action` from `device`, as its first binding
# of that kind: a key for the keyboard, a button or a stick for a controller.
func _send(action: StringName, device: int, pressed: bool) -> void:
	for binding in InputMap.action_get_events(action):
		var event := binding.duplicate() as InputEvent
		if device == KEYBOARD and event is InputEventKey:
			(event as InputEventKey).pressed = pressed
		elif device != KEYBOARD and event is InputEventJoypadButton:
			(event as InputEventJoypadButton).pressed = pressed
		elif device != KEYBOARD and event is InputEventJoypadMotion:
			var motion := event as InputEventJoypadMotion
			motion.axis_value = signf(motion.axis_value) if pressed else 0.0
		else:
			continue
		event.device = device
		Input.parse_input_event(event)
		return


# Moves the stick bound to `action` on `device` to `value` along the action's way.
func _send_axis(action: StringName, device: int, value: float) -> void:
	for binding in InputMap.action_get_events(action):
		if binding is InputEventJoypadMotion:
			var motion := binding.duplicate() as InputEventJoypadMotion
			motion.axis_value = signf(motion.axis_value) * value
			motion.device = device
			Input.parse_input_event(motion)
			return


# Presses and lets go of an action on a device, as a quick tap does.
func _tap(action: StringName, device: int) -> void:
	_send(action, device, true)
	await _physics(2)
	_send(action, device, false)
	await _physics(2)


# Lets go of everything the tests pressed, and gives the prompts back to the
# keyboard.
func _release_all() -> void:
	for device: int in [KEYBOARD, PAD_1, PAD_2]:
		for action: StringName in [&"move_left", &"move_right", &"move_up", &"move_down",
				&"attack", &"dodge", &"interact", &"pause"]:
			_send(action, device, false)
	var prompts := get_tree().root.get_node("Prompts")
	prompts.call(&"note_pad", -1, "", {})
	prompts.set(&"using_controller", false)


func _physics(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


# True if a PromptHint shows a controller's glyph, not a keycap.
func _shows_glyph(hint: Control) -> bool:
	return (hint.get_node("Glyph") as Control).visible and not (hint.get_node("Key") as Control).visible


# Where a PromptHint's glyph comes from: "brands N" for row N of the brands'
# glyphs, "course" for the course's own, "none" for a keycap.
func _glyph_row(hint: Control) -> String:
	var glyph := (hint.get_node("Glyph") as TextureRect).texture as AtlasTexture
	if glyph == null or not (hint.get_node("Glyph") as Control).visible:
		return "none"
	if glyph.atlas.resource_path == BRAND_ICONS:
		return "brands %d" % int(glyph.region.position.y / GLYPH_SIZE + 1)
	if glyph.atlas.resource_path == COURSE_ICONS:
		return "course"
	return glyph.atlas.resource_path


func _frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame
