# SPDX-License-Identifier: MIT
# Tests for Part 2 (steps 8 to 19): everything moves.
# They reach the game only through paths, node names and dynamic calls, so this
# file loads in the project as it stands after any step.
extends Node

const ROOM_SCENE := "res://scenes/room_1.tscn"
const RUNNER_SCENE := "res://scenes/runner.tscn"
const BODY_FRAMES := "res://scenes/runner_body_frames.tres"
const BODY_SHEETS: PackedStringArray = [
	"res://assets/art/char_runner_p1_0bas_body_v01.png",
	"res://assets/art/char_runner_p2_0bas_body_v01.png",
]
## The body's animations made by hand: name -> [sheet page, row, frames].
const HAND_MADE: Dictionary[String, Array] = {
	"idle": [0, 0, 2], "walk": [0, 1, 6], "run": [0, 2, 6],
}


func _wait_physics(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


# The room in the tree, two physics frames later, with the runner at `at`.
# The things that move or get in the way (the lift, the platforms, the
# crate) are taken out unless `keep` names them, so they can't upset a test
# about something else.
func _open_room(at := Vector2(300, 144), keep: Array[String] = []) -> Node2D:
	var room := (load(ROOM_SCENE) as PackedScene).instantiate() as Node2D
	for moving: String in ["Lift", "Platforms", "Crate"]:
		if room.has_node(moving) and moving not in keep:
			room.get_node(moving).free()
	add_child(room)
	(room.get_node("Runner") as Node2D).position = at
	await _wait_physics(2)
	return room


# Holds actions down for a number of physics frames, then lets them go.
func _hold(actions: Array[StringName], frames: int) -> void:
	for action in actions:
		Input.action_press(action)
	await _wait_physics(frames)
	for action in actions:
		Input.action_release(action)


# "" if `frames` has the animation with these cells of the sheet, else why not.
func _frames_error(frames: SpriteFrames, anim_name: String, spec: Array) -> String:
	if not frames.has_animation(anim_name):
		return "the body's SpriteFrames has no %s animation" % anim_name
	if frames.get_frame_count(anim_name) != spec[2]:
		return "%s has %d frames, expected %d" % [anim_name, frames.get_frame_count(anim_name), spec[2]]
	for i in spec[2]:
		var cell := frames.get_frame_texture(anim_name, i) as AtlasTexture
		if cell == null or cell.atlas == null or cell.atlas.resource_path != BODY_SHEETS[spec[0]]:
			return "%s's frame %d must be a cell of %s" % [anim_name, i, BODY_SHEETS[spec[0]].get_file()]
		if cell.region != Rect2(i * 64, spec[1] * 64, 64, 64):
			return "%s's frame %d shows %s, expected (%d, %d, 64, 64): row %d, column %d of the sheet" % [
					anim_name, i, cell.region, i * 64, spec[1] * 64, spec[1], i]
	return ""


# Step 8: SpriteFrames by hand (steps 8 to 16 play them on AnimatedSprite2D) -----------------------------------------------

func test_s08_body_frames_made_by_hand() -> Variant:
	var frames := load(BODY_FRAMES) as SpriteFrames
	if frames == null:
		return "%s is missing: save the body's SpriteFrames there" % BODY_FRAMES
	if frames.has_animation(&"default"):
		return "the body's SpriteFrames still has an animation named default: rename it idle"
	for anim_name in HAND_MADE:
		var err := _frames_error(frames, anim_name, HAND_MADE[anim_name])
		if err != "":
			return err
		if not frames.get_animation_loop(anim_name):
			return "%s must loop" % anim_name
	return ""


func test_s08_s16_body_is_an_animated_sprite() -> Variant:
	var runner := (load(RUNNER_SCENE) as PackedScene).instantiate()
	var body := runner.get_node_or_null("Doll/Body") as AnimatedSprite2D
	var err := ""
	if body == null:
		err = "Runner > Doll > Body must be an AnimatedSprite2D (right-click it, Change Type)"
	elif body.sprite_frames == null or body.sprite_frames.resource_path != BODY_FRAMES:
		err = "Body's Sprite Frames must be %s" % BODY_FRAMES
	elif body.offset != Vector2(0, -12):
		err = "Body's Offset is %s, expected (0, -12)" % body.offset
	runner.free()
	return err


func test_s08_s16_body_plays_what_the_runner_does() -> Variant:
	var room := await _open_room()
	var body := room.get_node("Runner/Doll/Body") as AnimatedSprite2D
	await _wait_physics(4)
	var standing := String(body.animation)
	var standing_plays := body.is_playing()
	Input.action_press(&"move_right")
	await _wait_physics(30)
	var walking := String(body.animation)
	Input.action_press(&"run")
	await _wait_physics(30)
	var running := String(body.animation)
	Input.action_release(&"run")
	Input.action_release(&"move_right")
	await _wait_physics(40)
	var stopped := String(body.animation)
	room.free()
	if standing != "idle" or not standing_plays:
		return "standing still the body plays %s, expected idle" % standing
	if walking != "walk":
		return "walking the body plays %s, expected walk" % walking
	if running != "run":
		return "running the body plays %s, expected run" % running
	if stopped != "idle":
		return "after stopping the body plays %s, expected idle" % stopped
	return ""


# Step 9: frame timing -------------------------------------------------------

## Each hand-made animation's frame durations, in hundredths of a second
## (the art's milliseconds divided by 10).
const TIMING: Dictionary[String, Array] = {
	"idle": [70, 50], "walk": [13.5, 13.5, 13.5, 13.5, 13.5, 13.5], "run": [8, 5.5, 12.5, 8, 5.5, 12.5],
}


func test_s09_frames_are_timed_in_hundredths() -> Variant:
	var frames := load(BODY_FRAMES) as SpriteFrames
	for anim_name in TIMING:
		if not is_equal_approx(frames.get_animation_speed(anim_name), 100.0):
			return "%s's FPS is %.1f, expected 100, so each frame's Duration counts hundredths of a second" % [
					anim_name, frames.get_animation_speed(anim_name)]
		var want: Array = TIMING[anim_name]
		for i in want.size():
			var got := frames.get_frame_duration(anim_name, i)
			if not is_equal_approx(got, float(want[i])):
				return "%s's frame %d lasts %s, expected %s" % [anim_name, i, got, want[i]]
	return ""


# A walk cycle takes 6 x 135 = 810 ms.
func test_s09_s16_walk_cycle_lasts_810_ms() -> Variant:
	var room := await _open_room()
	var body := room.get_node("Runner/Doll/Body") as AnimatedSprite2D
	Input.action_press(&"move_right")
	# Wait for the cycle to come round to its first frame, then time a lap in
	# game time: the sum of the frames' deltas, which is right at any speed.
	await _wait_physics(20)
	while body.frame != 0:
		await get_tree().process_frame
	var lap := 0.0
	while body.frame == 0:
		await get_tree().process_frame
		lap += get_process_delta_time() * 1000.0
	while body.frame != 0:
		await get_tree().process_frame
		lap += get_process_delta_time() * 1000.0
	Input.action_release(&"move_right")
	room.free()
	if absf(lap - 810.0) > 60.0:
		return "one walk cycle took %.0f ms, expected about 810" % lap
	return ""


func test_s09_s16_f2_slows_the_doll_down() -> Variant:
	var room := await _open_room()
	var body := room.get_node("Runner/Doll/Body") as AnimatedSprite2D
	var key := InputEventKey.new()
	key.physical_keycode = KEY_F2
	key.keycode = KEY_F2
	key.pressed = true
	get_viewport().push_input(key)
	await get_tree().process_frame
	var slow := body.speed_scale
	get_viewport().push_input(key)
	await get_tree().process_frame
	var normal := body.speed_scale
	Engine.time_scale = 1.0
	room.free()
	if not is_equal_approx(slow, 0.25) or not is_equal_approx(normal, 1.0):
		return "F2 set the body's Speed Scale to %.2f, then %.2f; expected 0.25, then 1 again" % [slow, normal]
	return ""


# Step 10: the paper doll in step ----------------------------------------------

const LAYER_FRAMES: Dictionary[String, String] = {
	"Wear": "res://assets/art/char_runner_1out_wear_v01.tres",
	"Hair": "res://assets/art/char_runner_4har_hair_v01.tres",
	"Cap": "res://assets/art/char_runner_5hat_pcap_v01.tres",
}


func test_s10_body_gains_jump_and_fall() -> Variant:
	var frames := load(BODY_FRAMES) as SpriteFrames
	for spec: Array in [["jump", [1, 0, 3], [10, 8, 30], false], ["fall", [1, 1, 2], [15, 15], true]]:
		var err := _frames_error(frames, spec[0], spec[1])
		if err != "":
			return err
		if frames.get_animation_loop(spec[0]) != spec[3]:
			return "%s must %s" % [spec[0], "loop" if spec[3] else "not loop: a jump plays once"]
		var want: Array = spec[2]
		for i in want.size():
			if not is_equal_approx(frames.get_frame_duration(spec[0], i), float(want[i])):
				return "%s's frame %d lasts %s, expected %s" % [spec[0], i, frames.get_frame_duration(spec[0], i), want[i]]
	return ""


func test_s10_s16_layers_use_the_ready_made_frames() -> Variant:
	var runner := (load(RUNNER_SCENE) as PackedScene).instantiate()
	var err := ""
	for layer_name in LAYER_FRAMES:
		var layer := runner.get_node_or_null("Doll/" + layer_name) as AnimatedSprite2D
		if layer == null or layer.sprite_frames == null \
				or layer.sprite_frames.resource_path != LAYER_FRAMES[layer_name]:
			err = "Doll > %s must be an AnimatedSprite2D with %s" % [layer_name, LAYER_FRAMES[layer_name].get_file()]
			break
		if layer.offset != Vector2(0, -12):
			err = "Doll > %s's Offset is %s, expected (0, -12)" % [layer_name, layer.offset]
			break
	runner.free()
	return err


# Every layer shows the same animation and frame, whatever the runner does.
func test_s10_s16_layers_stay_in_step() -> Variant:
	var room := await _open_room()
	var layers: Array[AnimatedSprite2D] = []
	for layer_name: String in ["Body", "Wear", "Hair", "Cap"]:
		layers.append(room.get_node("Runner/Doll/" + layer_name) as AnimatedSprite2D)
	var err := ""
	var seen: Dictionary[String, bool] = {}
	var plan: Array[Array] = [
		[[], 20], [[&"move_right"], 40], [[&"move_right", &"run"], 50],
		[[&"move_right", &"jump"], 40], [[], 40],
	]
	for part in plan:
		var actions: Array = part[0]
		for action: StringName in actions:
			Input.action_press(action)
		for i: int in part[1]:
			await get_tree().physics_frame
			seen[String(layers[0].animation)] = true
			for layer in layers:
				if layer.animation != layers[0].animation or layer.frame != layers[0].frame:
					err = "%s shows %s frame %d while Body shows %s frame %d" % [layer.name,
							layer.animation, layer.frame, layers[0].animation, layers[0].frame]
			if err != "":
				break
		for action: StringName in actions:
			Input.action_release(action)
		if err != "":
			break
	room.free()
	if err == "":
		for anim_name: String in ["idle", "walk", "run", "jump", "fall"]:
			if not seen.has(anim_name):
				err = "the doll never played %s (it played %s)" % [anim_name, seen.keys()]
				break
	return err


# Step 11: a coin with AnimationPlayer ------------------------------------------

const COIN_SCENE := "res://scenes/coin.tscn"


func _game() -> Node:
	return get_tree().root.get_node("Game")


# A new run in the save state, so collecting changes nothing that matters.
func _fresh_run() -> Dictionary:
	var saves := get_tree().root.get_node("Saves")
	var saved := (saves.get(&"state") as Dictionary).duplicate(true)
	saves.set(&"state", (saves.get(&"defaults") as Dictionary).duplicate(true))
	return saved


func _restore_run(saved: Dictionary) -> void:
	get_tree().root.get_node("Saves").set(&"state", saved)


# The track of `animation` that animates `path`, or -1.
func _track(animation: Animation, path: String) -> int:
	for t in animation.get_track_count():
		if String(animation.track_get_path(t)) == path:
			return t
	return -1


func test_s11_coin_scene() -> Variant:
	var scene := load(COIN_SCENE) as PackedScene
	if scene == null:
		return "%s is missing" % COIN_SCENE
	var coin := scene.instantiate()
	var sprite := coin.get_node_or_null("Sprite") as Sprite2D
	var player := coin.get_node_or_null("Player") as AnimationPlayer
	var shape := coin.get_node_or_null("Shape") as CollisionShape2D
	var err := ""
	if not (coin is Area2D) or not coin.is_in_group(&"coins"):
		err = "the coin's root must be an Area2D in the coins group"
	elif sprite == null or sprite.texture == null \
			or sprite.texture.resource_path != "res://assets/art/workshop_coin.png" or sprite.hframes != 6:
		err = "Coin > Sprite must show workshop_coin.png cut into 6 frames across (Animation > Hframes 6)"
	elif shape == null or not (shape.shape is CircleShape2D):
		err = "Coin > Shape must hold a CircleShape2D"
	elif player == null:
		err = "Coin needs an AnimationPlayer named Player"
	elif player.autoplay != &"spin":
		err = "the Player's spin animation must be set to Autoplay on Load"
	coin.free()
	return err


func test_s11_spin_has_a_frame_track_and_a_bob_track() -> Variant:
	var coin := (load(COIN_SCENE) as PackedScene).instantiate()
	var player := coin.get_node("Player") as AnimationPlayer
	var err := ""
	if not player.has_animation(&"spin"):
		err = "Player has no spin animation"
	else:
		var spin := player.get_animation(&"spin")
		var frames := _track(spin, "Sprite:frame")
		var bob := _track(spin, "Sprite:position")
		if spin.loop_mode != Animation.LOOP_LINEAR:
			err = "spin must loop"
		elif frames < 0 or spin.track_get_key_count(frames) != 12:
			err = "spin needs a Sprite:frame track with 12 keys: two turns of 6 frames"
		elif spin.value_track_get_update_mode(frames) != Animation.UPDATE_DISCRETE:
			err = "spin's frame track must be Discrete: a frame number can't be in between"
		elif not is_equal_approx(spin.length, 1.08):
			err = "spin lasts %.2f s, expected 1.08: two turns of 0.54 s" % spin.length
		elif bob < 0 or spin.track_get_key_count(bob) != 3:
			err = "spin needs a Sprite:position track with 3 keys: down, up, down"
		elif spin.track_get_key_value(bob, 1) != Vector2(0, -10):
			err = "half way through spin the coin should be 2 px higher, at (0, -10)"
	coin.free()
	return err


func test_s11_collect_rises_grows_and_fades() -> Variant:
	var coin := (load(COIN_SCENE) as PackedScene).instantiate()
	var player := coin.get_node("Player") as AnimationPlayer
	var err := ""
	if not player.has_animation(&"collect"):
		err = "Player has no collect animation"
	else:
		var collect := player.get_animation(&"collect")
		for path: String in ["Sprite:position", "Sprite:scale", "Sprite:modulate"]:
			if _track(collect, path) < 0:
				err = "collect needs a %s track" % path
				break
		if err == "" and collect.loop_mode != Animation.LOOP_NONE:
			err = "collect must play once, not loop"
		elif err == "" and not player.has_animation(&"RESET"):
			err = "Player has no RESET animation: keep Create RESET Track(s) on when you add keys"
	coin.free()
	return err


func test_s11_runner_collects_a_coin() -> Variant:
	var saved := _fresh_run()
	var room := await _open_room(Vector2(60, 144))
	var coin := room.get_node_or_null("Coins/Coin0") as Area2D
	if coin == null:
		room.free()
		_restore_run(saved)
		return "the room needs its coins in a Node2D named Coins, the first named Coin0"
	var player := coin.get_node("Player") as AnimationPlayer
	var spinning := player.current_animation == "spin" and player.is_playing()
	# Walk right until the coin counts as collected, then look at it.
	Input.action_press(&"move_right")
	var counted := false
	for i in 80:
		await get_tree().physics_frame
		counted = _game().call(&"has_coin", 0)
		if counted:
			break
	Input.action_release(&"move_right")
	await get_tree().process_frame
	var playing := String(player.current_animation) if is_instance_valid(coin) else "freed"
	await get_tree().create_timer(0.5).timeout
	var gone := not is_instance_valid(coin)
	room.free()
	_restore_run(saved)
	if not spinning:
		return "before it is collected the coin plays spin"
	if not counted:
		return "after the runner walked through coin 0, Game.has_coin(0) is false"
	if playing != "collect":
		return "a coin being collected plays %s, expected collect" % playing
	if not gone:
		return "the coin is still there half a second after it was collected"
	return ""


func test_s11_room_has_eight_numbered_coins() -> Variant:
	var room := (load(ROOM_SCENE) as PackedScene).instantiate()
	var numbers: Array[int] = []
	for child in room.get_node("Coins").get_children():
		if child.scene_file_path == COIN_SCENE:
			numbers.append(int(child.get(&"number")))
	room.free()
	numbers.sort()
	if numbers != [0, 1, 2, 3, 4, 5, 6, 7]:
		return "the first room's coins are numbered %s, expected 0 to 7" % [numbers]
	return ""


func test_s11_collected_coins_stay_away() -> Variant:
	var saved := _fresh_run()
	_game().call(&"collect", 2)
	_game().call(&"collect", 5)
	var room := await _open_room()
	await get_tree().process_frame
	var left: Array[int] = []
	for child in room.get_node("Coins").get_children():
		if not child.is_queued_for_deletion():
			left.append(int(child.get(&"number")))
	room.free()
	_restore_run(saved)
	left.sort()
	if left != [0, 1, 3, 4, 6, 7]:
		return "with coins 2 and 5 collected the room keeps %s" % [left]
	return ""


# Step 12: keyframes and easing -------------------------------------------------

const DOOR_SCENE := "res://scenes/door.tscn"


func _tap(action: StringName) -> void:
	var press := InputEventAction.new()
	press.action = action
	press.pressed = true
	Input.parse_input_event(press)
	await get_tree().process_frame
	await get_tree().process_frame
	var release := InputEventAction.new()
	release.action = action
	Input.parse_input_event(release)
	await get_tree().process_frame


func test_s12_door_scene() -> Variant:
	var scene := load(DOOR_SCENE) as PackedScene
	if scene == null:
		return "%s is missing" % DOOR_SCENE
	var door := scene.instantiate()
	var sprite := door.get_node_or_null("Sprite") as Sprite2D
	var shape := door.get_node_or_null("Shape") as CollisionShape2D
	var player := door.get_node_or_null("Player") as AnimationPlayer
	var err := ""
	if not (door is StaticBody2D) or not door.is_in_group(&"doors"):
		err = "the door's root must be a StaticBody2D in the doors group"
	elif sprite == null or sprite.region_rect != Rect2(0, 0, 48, 48) or sprite.offset != Vector2(0, -20):
		err = "Door > Sprite must show region (0, 0, 48, 48) of the props sheet, with Offset (0, -20)"
	elif shape == null or not (shape.shape is RectangleShape2D) \
			or (shape.shape as RectangleShape2D).size != Vector2(24, 36):
		err = "Door > Shape must hold a RectangleShape2D 24 by 36"
	elif not (door.get_node_or_null("Reach") is Area2D):
		err = "Door needs an Area2D named Reach, to notice the runner close by"
	elif player == null or not player.has_animation(&"open") or not player.has_animation(&"RESET"):
		err = "Door needs an AnimationPlayer named Player with open and RESET"
	door.free()
	return err


func test_s12_open_swings_on_the_hinge_with_easing() -> Variant:
	var door := (load(DOOR_SCENE) as PackedScene).instantiate()
	var open := (door.get_node("Player") as AnimationPlayer).get_animation(&"open")
	door.free()
	var scale := _track(open, "Sprite:scale")
	var move := _track(open, "Sprite:position")
	if scale < 0 or move < 0:
		return "open needs a Sprite:scale track and a Sprite:position track"
	if open.track_get_key_count(scale) != open.track_get_key_count(move):
		return "open's scale and position tracks need a key at the same times"
	for k in open.track_get_key_count(scale):
		var width: float = (open.track_get_key_value(scale, k) as Vector2).x
		var x: float = (open.track_get_key_value(move, k) as Vector2).x
		if absf(x + 12.0 * (1.0 - width)) > 0.6:
			return "at %.2f s the door is %.2f wide but moved %.1f px; to keep its left edge still it must move %.1f" % [
					open.track_get_key_time(scale, k), width, x, -12.0 * (1.0 - width)]
	var last := open.track_get_key_count(scale) - 1
	if not is_equal_approx((open.track_get_key_value(scale, last) as Vector2).x, 0.25):
		return "the open door ends 0.25 wide, seen edge-on"
	if is_equal_approx(open.track_get_key_transition(scale, 0), 1.0):
		return "the first key of open's scale track has no easing: set its Easing so the swing slows down"
	return ""


# From step 18 this door needs a switch instead.
func test_s12_s17_use_opens_the_door_and_lets_the_runner_through() -> Variant:
	var saved := _fresh_run()
	var room := await _open_room(Vector2(560, 144))
	var door := room.get_node_or_null("Door") as StaticBody2D
	if door == null:
		room.free()
		_restore_run(saved)
		return "the room needs the door scene, named Door"
	var runner := room.get_node("Runner") as CharacterBody2D
	await _hold([&"move_right"], 40)
	var blocked := runner.position.x
	await _tap(&"interact")
	await get_tree().create_timer(0.9).timeout
	var opened: bool = door.get(&"is_open")
	await _hold([&"move_right"], 50)
	var through := runner.position.x
	room.free()
	_restore_run(saved)
	if blocked > 590.0:
		return "the shut door didn't stop the runner (they got to x %.1f)" % blocked
	if not opened:
		return "pressing use by the door didn't open it"
	if through < 615.0:
		return "after the door opened the runner still couldn't get past it (x %.1f)" % through
	return ""


func test_s12_use_far_from_the_door_does_nothing() -> Variant:
	var saved := _fresh_run()
	var room := await _open_room(Vector2(300, 144))
	await _tap(&"interact")
	await get_tree().create_timer(0.2).timeout
	var opened: bool = room.get_node("Door").get(&"is_open")
	room.free()
	_restore_run(saved)
	if opened:
		return "pressing use 300 px from the door opened it"
	return ""


# Step 13: method tracks and audio tracks -----------------------------------------


# The streams an audio track plays, in order.
func _clips(animation: Animation, track: int) -> PackedStringArray:
	var names := PackedStringArray()
	for k in animation.track_get_key_count(track):
		var stream := animation.audio_track_get_key_stream(track, k)
		names.append(stream.resource_path.get_file() if stream != null else "")
	return names


func test_s13_door_lets_the_runner_through_from_a_method_track() -> Variant:
	var door := (load(DOOR_SCENE) as PackedScene).instantiate()
	var open := (door.get_node("Player") as AnimationPlayer).get_animation(&"open")
	var has_sound := door.get_node_or_null("Sound") is AudioStreamPlayer
	door.free()
	var calls := -1
	var sound := -1
	for t in open.get_track_count():
		if open.track_get_type(t) == Animation.TYPE_METHOD:
			calls = t
		elif open.track_get_type(t) == Animation.TYPE_AUDIO:
			sound = t
	if calls < 0 or open.track_get_key_count(calls) != 1 or open.method_track_get_name(calls, 0) != &"_let_through":
		return "open needs a Call Method track on Door with one key calling _let_through"
	if not is_equal_approx(open.track_get_key_time(calls, 0), 0.3):
		return "_let_through is called at %.2f s, expected 0.3: half way through the swing" % open.track_get_key_time(calls, 0)
	if not has_sound or sound < 0 or String(open.track_get_path(sound)) != "Sound":
		return "Door needs an AudioStreamPlayer named Sound, and open an Audio Playback track on it"
	if _clips(open, sound) != PackedStringArray(["sfx_latch.wav", "sfx_door.wav"]):
		return "open's audio track plays %s, expected sfx_latch.wav then sfx_door.wav" % [_clips(open, sound)]
	return ""


# The way is clear while the door is still swinging, not only at the end.
func test_s13_way_opens_half_way_through_the_swing() -> Variant:
	var room := await _open_room(Vector2(560, 144))
	var door := room.get_node("Door") as Node
	var player := door.get_node("Player") as AnimationPlayer
	var shape := door.get_node("Shape") as CollisionShape2D
	door.call(&"open")
	await get_tree().create_timer(0.42).timeout
	var still_playing := player.is_playing()
	var clear := shape.disabled
	room.free()
	if not clear:
		return "0.42 s after open() the door is still solid; _let_through should have run at 0.3 s"
	if not still_playing:
		return "the open animation had already finished at 0.42 s; it lasts 0.6 s"
	return ""


func test_s13_coin_chimes_from_an_audio_track() -> Variant:
	var coin := (load(COIN_SCENE) as PackedScene).instantiate()
	var collect := (coin.get_node("Player") as AnimationPlayer).get_animation(&"collect")
	var has_sound := coin.get_node_or_null("Sound") is AudioStreamPlayer
	coin.free()
	var sound := -1
	for t in collect.get_track_count():
		if collect.track_get_type(t) == Animation.TYPE_AUDIO:
			sound = t
	if not has_sound or sound < 0 or String(collect.track_get_path(sound)) != "Sound":
		return "Coin needs an AudioStreamPlayer named Sound, and collect an Audio Playback track on it"
	if _clips(collect, sound) != PackedStringArray(["sfx_coin.wav"]):
		return "collect's audio track plays %s, expected sfx_coin.wav" % [_clips(collect, sound)]
	return ""


# Step 14: footsteps on the right frame -------------------------------------------


# The body's frames on which a footstep sounded, while doing `actions` for
# `seconds` of game time. A step changes the Steps player's stream.
func _step_frames(room: Node, actions: Array[StringName], seconds: float) -> Array[String]:
	var body := room.get_node("Runner/Doll/Body") as AnimatedSprite2D
	var steps := room.get_node("Runner/Steps") as AudioStreamPlayer
	var last: AudioStream = steps.stream
	var heard: Array[String] = []
	for action in actions:
		Input.action_press(action)
	var elapsed := 0.0
	while elapsed < seconds:
		await get_tree().process_frame
		elapsed += get_process_delta_time()
		if steps.stream != last:
			heard.append("%s %d" % [body.animation, body.frame])
			last = steps.stream
	for action in actions:
		Input.action_release(action)
	return heard


func test_s14_s16_steps_sound_on_the_contact_frames() -> Variant:
	var saved := _fresh_run()
	var room := await _open_room(Vector2(60, 144))
	if not (room.get_node_or_null("Runner/Steps") is AudioStreamPlayer):
		room.free()
		_restore_run(saved)
		return "Runner needs an AudioStreamPlayer named Steps, on the SFX bus"
	var standing := await _step_frames(room, [], 0.7)
	var walking := await _step_frames(room, [&"move_right"], 2.0)
	(room.get_node("Runner") as Node2D).position = Vector2(300, 144)
	await _wait_physics(4)
	var running := await _step_frames(room, [&"move_right", &"run"], 1.5)
	room.free()
	_restore_run(saved)
	if not standing.is_empty():
		return "standing still, footsteps sounded on %s" % [standing]
	if walking.size() < 4:
		return "in two seconds of walking only %d footsteps sounded (%s)" % [walking.size(), walking]
	for heard in walking + running:
		if not (heard.ends_with(" 0") or heard.ends_with(" 3")):
			return "a footstep sounded on %s; feet land on frames 0 and 3 only" % heard
	if running.size() < 4:
		return "in a second and a half of running only %d footsteps sounded" % running.size()
	return ""


func test_s14_steps_take_turns() -> Variant:
	var saved := _fresh_run()
	var room := await _open_room(Vector2(60, 144))
	var steps := room.get_node("Runner/Steps") as AudioStreamPlayer
	var heard: Array[String] = []
	var last: AudioStream = steps.stream
	Input.action_press(&"move_right")
	var elapsed := 0.0
	while elapsed < 1.5:
		await get_tree().process_frame
		elapsed += get_process_delta_time()
		if steps.stream != last:
			heard.append(steps.stream.resource_path.get_file())
			last = steps.stream
	Input.action_release(&"move_right")
	room.free()
	_restore_run(saved)
	if heard.size() < 3 or heard[0] == heard[1] or heard[1] == heard[2]:
		return "the footsteps were %s; expected sfx_step_a and sfx_step_b in turn" % [heard]
	return ""


# Step 15: moving platforms with Tween -------------------------------------------

const PLATFORM_SCENE := "res://scenes/platform.tscn"


# Waits a number of seconds of game time, in physics ticks.
func _wait_seconds(seconds: float) -> void:
	var elapsed := 0.0
	while elapsed < seconds:
		await get_tree().physics_frame
		elapsed += get_physics_process_delta_time()


func test_s15_platform_scene() -> Variant:
	var scene := load(PLATFORM_SCENE) as PackedScene
	if scene == null:
		return "%s is missing" % PLATFORM_SCENE
	var platform := scene.instantiate()
	var sprite := platform.get_node_or_null("Sprite") as Sprite2D
	var shape := platform.get_node_or_null("Shape") as CollisionShape2D
	var err := ""
	if not (platform is AnimatableBody2D):
		err = "the platform's root is a %s, expected an AnimatableBody2D" % platform.get_class()
	elif sprite == null or sprite.region_rect != Rect2(96, 0, 48, 48) or sprite.offset != Vector2(0, 4):
		err = "Platform > Sprite must show region (96, 0, 48, 48) of the props sheet with Offset (0, 4)"
	elif shape == null or not (shape.shape is RectangleShape2D) \
			or (shape.shape as RectangleShape2D).size != Vector2(46, 5) or not shape.one_way_collision:
		err = "Platform > Shape must be a RectangleShape2D 46 by 5 with One Way Collision on"
	platform.free()
	return err


func test_s15_platform_goes_there_and_back() -> Variant:
	var room := await _open_room(Vector2(60, 144), ["Platforms"])
	var platform := room.get_node_or_null("Platforms/AcrossThePit") as Node2D
	if platform == null:
		room.free()
		return "the room needs a Platforms node holding a platform named AcrossThePit"
	var start := platform.position
	var travel: Vector2 = platform.get(&"travel")
	var duration: float = platform.get(&"duration")
	var pause: float = platform.get(&"pause")
	await _wait_seconds(duration + pause * 0.5)
	var there := platform.position
	await _wait_seconds(duration + pause)
	var back := platform.position
	room.free()
	if travel != Vector2(96, 0) or not is_equal_approx(duration, 2.0) or not is_equal_approx(pause, 0.5):
		return "AcrossThePit should travel (96, 0) in 2 s with a 0.5 s pause; it has %s, %.1f, %.1f" % [travel, duration, pause]
	if there.distance_to(start + travel) > 1.5:
		return "after one way the platform is at %s, expected %s" % [there, start + travel]
	if back.distance_to(start) > 1.5:
		return "after the way back the platform is at %s, expected %s" % [back, start]
	return ""


func test_s15_platform_carries_the_runner() -> Variant:
	var saved := _fresh_run()
	var room := await _open_room(Vector2(196, 120), ["Platforms"])
	var runner := room.get_node("Runner") as CharacterBody2D
	var platform := room.get_node("Platforms/AcrossThePit") as Node2D
	await _wait_seconds(0.3)
	var on_it := runner.is_on_floor()
	var from := runner.position.x
	await _wait_seconds(1.2)
	var carried := runner.position.x - from
	var still_on := runner.is_on_floor() and absf(runner.position.y - platform.position.y) < 1.5
	room.free()
	_restore_run(saved)
	if not on_it:
		return "the runner dropped onto the platform but isn't standing on it"
	if carried < 30.0 or not still_on:
		return "standing still on the moving platform the runner moved %.1f px and is %s it" % [
				carried, "on" if still_on else "off"]
	return ""


# Step 16: sequences that wait: tween_await ----------------------------------------

const LIFT_SCENE := "res://scenes/lift.tscn"


func test_s16_lift_scene() -> Variant:
	var scene := load(LIFT_SCENE) as PackedScene
	if scene == null:
		return "%s is missing" % LIFT_SCENE
	var lift := scene.instantiate()
	var err := ""
	if not (lift is AnimatableBody2D):
		err = "the lift's root must be an AnimatableBody2D"
	elif not lift.has_signal(&"boarded") or not lift.has_signal(&"stepped_off"):
		err = "the lift's script needs the signals boarded and stepped_off"
	elif not (lift.get_node_or_null("Deck") is Area2D):
		err = "Lift needs an Area2D named Deck, to notice the runner standing on it"
	elif not (lift.get_node_or_null("Sound") is AudioStreamPlayer):
		err = "Lift needs an AudioStreamPlayer named Sound"
	lift.free()
	return err


func test_s16_lift_uses_tween_await() -> Variant:
	var script := load("res://scripts/lift.gd") as GDScript
	if script == null or not script.source_code.contains("tween_await("):
		return "lift.gd must wait for the runner with tween_await"
	return ""


# Waits at the bottom, rises when the runner steps on, waits at the top while
# they stay, comes down after they step off.
func test_s16_lift_waits_for_the_runner_both_ways() -> Variant:
	var saved := _fresh_run()
	var room := await _open_room(Vector2(340, 144), ["Lift"])
	var lift := room.get_node_or_null("Lift") as Node2D
	if lift == null:
		room.free()
		_restore_run(saved)
		return "the room needs the lift scene, named Lift"
	var runner := room.get_node("Runner") as CharacterBody2D
	var bottom := lift.position
	await _wait_seconds(2.0)
	var waited := lift.position
	# Left onto the deck, which stands on the floor at x 296, just past the pit.
	await _hold([&"move_left"], 44)
	await _wait_seconds(2.3)
	var top := lift.position
	var rode := runner.position.y
	await _wait_seconds(1.0)
	var stayed := lift.position
	# Off to the right, onto the second ledge, whose top is at y 80.
	await _hold([&"move_right"], 40)
	var off_at := runner.position
	await _wait_seconds(2.4)
	var back := lift.position
	room.free()
	_restore_run(saved)
	if waited != bottom:
		return "with nobody on it the lift moved from %s to %s" % [bottom, waited]
	if absf(top.y - (bottom.y - 64.0)) > 1.0:
		return "with the runner aboard the lift went to %s, expected 64 px up at y %.0f" % [top, bottom.y - 64.0]
	if absf(rode - top.y) > 1.5:
		return "the runner didn't ride the lift up: they are at y %.1f, the deck at %.1f" % [rode, top.y]
	if stayed != top:
		return "with the runner still aboard the lift left the top"
	if absf(off_at.y - 80.0) > 1.5:
		return "walking off at the top should land the runner on the ledge at y 80; they are at %s" % off_at
	if back.distance_to(bottom) > 1.0:
		return "after the runner stepped off the lift is at %s, expected back at %s" % [back, bottom]
	return ""


# Step 17: AnimationTree: walk and run, through the drawn transitions --------------

const LIBRARY := "res://scenes/runner_animations.tres"
const ALL_ANIMATIONS: PackedStringArray = [
	"idle", "walk", "run", "walk_to_run", "run_to_walk", "jump", "fall", "land", "push",
]
## The ways the state machine may go from one animation to the next without
## jumping: a change outside these is a pop. Going up into the air, and back
## down, are jumps the art allows.
const ALLOWED: PackedStringArray = [
	"idle>walk", "walk>idle", "walk>walk_to_run", "walk_to_run>run", "run>run_to_walk",
	"run_to_walk>walk", "land>idle",
]
const AIR: PackedStringArray = ["jump", "fall", "land"]


func test_s17_library_made_from_the_frames() -> Variant:
	var library := load(LIBRARY) as AnimationLibrary
	if library == null:
		return "%s is missing: run scripts/make_runner_animations.gd from the Script editor" % LIBRARY
	var frames := load("res://assets/art/char_runner_1out_wear_v01.tres") as SpriteFrames
	for anim_name in ALL_ANIMATIONS:
		if not library.has_animation(anim_name):
			return "runner_animations.tres has no %s" % anim_name
		var animation := library.get_animation(anim_name)
		var cells := _track(animation, "Doll:cell")
		if cells < 0 or _track(animation, "Doll:page") < 0:
			return "%s needs a Doll:page track and a Doll:cell track" % anim_name
		if animation.track_get_key_count(cells) != frames.get_frame_count(anim_name):
			return "%s's cell track has %d keys for %d frames" % [anim_name,
					animation.track_get_key_count(cells), frames.get_frame_count(anim_name)]
	var run := library.get_animation(&"run")
	var cell := _track(run, "Doll:cell")
	var times: Array[float] = []
	for k in run.track_get_key_count(cell):
		times.append(snappedf(run.track_get_key_time(cell, k), 0.001))
	if times != [0.0, 0.08, 0.135, 0.26, 0.34, 0.395]:
		return "run's cells change at %s s; expected the frames' 80/55/125 ms timing" % [times]
	return ""


func test_s17_walk_and_run_call_footsteps_on_contact() -> Variant:
	var library := load(LIBRARY) as AnimationLibrary
	for spec: Array in [["walk", [0.0, 0.405]], ["run", [0.0, 0.26]]]:
		var animation := library.get_animation(spec[0])
		var calls := -1
		for t in animation.get_track_count():
			if animation.track_get_type(t) == Animation.TYPE_METHOD:
				calls = t
		if calls < 0:
			return "%s needs a Call Method track on Runner" % spec[0]
		var times: Array[float] = []
		for k in animation.track_get_key_count(calls):
			if animation.method_track_get_name(calls, k) != &"_footstep":
				return "%s's method track calls %s; it should call _footstep" % [spec[0], animation.method_track_get_name(calls, k)]
			times.append(snappedf(animation.track_get_key_time(calls, k), 0.001))
		if times != spec[1]:
			return "%s calls _footstep at %s s, expected %s: the two contact frames" % [spec[0], times, spec[1]]
	return ""


func test_s17_runner_has_an_animation_tree() -> Variant:
	var runner := (load(RUNNER_SCENE) as PackedScene).instantiate()
	var player := runner.get_node_or_null("Animator") as AnimationPlayer
	var tree := runner.get_node_or_null("Tree") as AnimationTree
	var doll := runner.get_node_or_null("Doll")
	var err := ""
	if player == null or not player.has_animation(&"walk_to_run"):
		err = "Runner needs an AnimationPlayer named Animator holding runner_animations.tres"
	elif tree == null or not (tree.tree_root is AnimationNodeStateMachine):
		err = "Runner needs an AnimationTree named Tree whose Tree Root is an AnimationNodeStateMachine"
	elif tree.get_node_or_null(tree.anim_player) != player:
		err = "the Tree's Anim Player must be Animator"
	elif not tree.active:
		err = "the Tree must be Active"
	elif doll == null or not (doll.get_script() is Script) or (doll.get_script() as Script).get_global_name() != &"Doll":
		err = "Runner > Doll needs scripts/doll.gd"
	else:
		for layer_name: String in ["Body", "Wear", "Hair", "Cap"]:
			var layer := doll.get_node_or_null(layer_name) as Sprite2D
			if layer == null or layer.hframes != 8 or layer.vframes != 8:
				err = "Doll > %s must be a Sprite2D cut into 8 by 8 frames" % layer_name
				break
		var machine := tree.tree_root as AnimationNodeStateMachine
		for pair: String in ["walk>walk_to_run", "walk_to_run>run", "run>run_to_walk", "run_to_walk>walk"]:
			var ends := pair.split(">")
			if err == "" and not machine.has_transition(ends[0], ends[1]):
				err = "the state machine needs a transition from %s to %s" % [ends[0], ends[1]]
	runner.free()
	return err


# The states the tree goes through while the runner does `actions` for
# `seconds`, each change written as "from>to".
func _state_changes(room: Node, actions: Array[StringName], seconds: float) -> Array[String]:
	var tree := room.get_node("Runner/Tree") as AnimationTree
	var playback := tree.get(&"parameters/playback") as AnimationNodeStateMachinePlayback
	var changes: Array[String] = []
	var last := String(playback.get_current_node())
	for action in actions:
		Input.action_press(action)
	var elapsed := 0.0
	while elapsed < seconds:
		await get_tree().physics_frame
		elapsed += get_physics_process_delta_time()
		var now := String(playback.get_current_node())
		if now != last:
			changes.append("%s>%s" % [last, now])
			last = now
	for action in actions:
		Input.action_release(action)
	return changes


func test_s17_walk_to_run_and_back_through_the_transitions() -> Variant:
	var saved := _fresh_run()
	var room := await _open_room(Vector2(330, 144))
	var changes: Array[String] = []
	changes.append_array(await _state_changes(room, [], 0.3))
	changes.append_array(await _state_changes(room, [&"move_right"], 0.5))
	changes.append_array(await _state_changes(room, [&"move_right", &"run"], 0.6))
	changes.append_array(await _state_changes(room, [&"move_right"], 0.6))
	changes.append_array(await _state_changes(room, [], 0.5))
	room.free()
	_restore_run(saved)
	var want: Array[String] = ["idle>walk", "walk>walk_to_run", "walk_to_run>run", "run>run_to_walk", "run_to_walk>walk", "walk>idle"]
	if changes != want:
		return "the tree went %s; expected %s" % [changes, want]
	return ""


# Whatever the runner does, the doll never changes animation along a way the
# state machine doesn't have, except into and out of the air.
func test_s17_no_animation_pops() -> Variant:
	var saved := _fresh_run()
	var room := await _open_room(Vector2(330, 144))
	var changes: Array[String] = []
	var plan: Array[Array] = [
		[[&"move_right"], 0.3], [[&"move_right", &"run"], 0.15], [[&"move_right"], 0.2],
		[[&"move_right", &"run"], 0.5], [[], 0.1], [[&"move_left", &"run"], 0.4],
		[[&"jump"], 0.6], [[], 0.6],
	]
	for part in plan:
		var actions: Array[StringName] = []
		actions.assign(part[0])
		changes.append_array(await _state_changes(room, actions, part[1]))
	room.free()
	_restore_run(saved)
	for change in changes:
		var ends := change.split(">")
		if ends[0] in AIR or ends[1] in AIR or _reachable(ends[0], ends[1]):
			continue
		return "the doll popped from %s straight to %s (all changes: %s)" % [ends[0], ends[1], changes]
	return ""


# Whether the state machine can get from one state to another along its
# transitions. In one physics tick it may pass through a state that lasts no
# time at all (walk, on the way from run_to_walk back to walk_to_run).
func _reachable(from: String, to: String) -> bool:
	var seen: Array[String] = [from]
	var i := 0
	while i < seen.size():
		for edge in ALLOWED:
			var ends := edge.split(">")
			if ends[0] == seen[i] and ends[1] not in seen:
				if ends[1] == to:
					return true
				seen.append(ends[1])
		i += 1
	return false


func test_s17_footsteps_from_the_method_track() -> Variant:
	var saved := _fresh_run()
	var room := await _open_room(Vector2(330, 144))
	var doll := room.get_node("Runner/Doll")
	var steps := room.get_node("Runner/Steps") as AudioStreamPlayer
	var heard: Array[Vector2i] = []
	var last: AudioStream = steps.stream
	Input.action_press(&"move_right")
	var elapsed := 0.0
	while elapsed < 1.5:
		await get_tree().physics_frame
		elapsed += get_physics_process_delta_time()
		if steps.stream != last:
			heard.append(doll.get(&"cell"))
			last = steps.stream
	Input.action_release(&"move_right")
	room.free()
	_restore_run(saved)
	if heard.size() < 3:
		return "in a second and a half of walking %d footsteps sounded" % heard.size()
	for cell in heard:
		if cell.x != 0 and cell.x != 3:
			return "a footstep sounded on the doll's cell %s; feet land on columns 0 and 3" % cell
	return ""


func test_s17_f2_slows_the_whole_game() -> Variant:
	var room := await _open_room()
	var key := InputEventKey.new()
	key.physical_keycode = KEY_F2
	key.keycode = KEY_F2
	key.pressed = true
	get_viewport().push_input(key)
	await get_tree().process_frame
	var slow := Engine.time_scale
	get_viewport().push_input(key)
	await get_tree().process_frame
	var normal := Engine.time_scale
	Engine.time_scale = 1.0
	room.free()
	if not is_equal_approx(slow, 0.25) or not is_equal_approx(normal, 1.0):
		return "F2 set Engine.time_scale to %.2f, then %.2f; expected 0.25, then 1 again" % [slow, normal]
	return ""


# Step 18: land and push, and the crate and the switch -------------------------------

const CRATE_SCENE := "res://scenes/crate.tscn"
const SWITCH_SCENE := "res://scenes/floor_switch.tscn"


func test_s18_state_machine_has_land_and_push() -> Variant:
	var runner := (load(RUNNER_SCENE) as PackedScene).instantiate()
	var machine := (runner.get_node("Tree") as AnimationTree).tree_root as AnimationNodeStateMachine
	runner.free()
	for state: String in ["land", "push"]:
		if not machine.has_node(state):
			return "the state machine has no %s state" % state
	if not machine.has_transition("land", "idle"):
		return "the state machine needs a transition from land to idle"
	var t: AnimationNodeStateMachineTransition = null
	for i in machine.get_transition_count():
		if machine.get_transition_from(i) == &"land" and machine.get_transition_to(i) == &"idle":
			t = machine.get_transition(i)
	if t.switch_mode != AnimationNodeStateMachineTransition.SWITCH_MODE_AT_END \
			or t.advance_mode != AnimationNodeStateMachineTransition.ADVANCE_MODE_AUTO:
		return "land > idle must switch At End, and advance Auto"
	return ""


func test_s18_a_jump_ends_in_a_landing() -> Variant:
	var saved := _fresh_run()
	var room := await _open_room(Vector2(330, 144))
	await _wait_physics(10)
	var changes := await _state_changes(room, [&"jump"], 0.4)
	changes.append_array(await _state_changes(room, [], 1.0))
	room.free()
	_restore_run(saved)
	var want: Array[String] = ["idle>jump", "jump>fall", "fall>land", "land>idle"]
	if changes != want:
		return "a jump on the spot went %s; expected %s" % [changes, want]
	return ""


func test_s18_crate_and_switch_scenes() -> Variant:
	var crate := (load(CRATE_SCENE) as PackedScene).instantiate()
	var switch := (load(SWITCH_SCENE) as PackedScene).instantiate()
	var err := ""
	if not (crate is CharacterBody2D) or not crate.has_method(&"push"):
		err = "the crate must be a CharacterBody2D whose script has push()"
	elif not (switch is Area2D) or not switch.has_signal(&"pressed"):
		err = "the switch must be an Area2D whose script has a pressed signal"
	crate.free()
	switch.free()
	return err


func test_s18_pushing_a_crate_onto_the_switch_opens_the_door() -> Variant:
	var saved := _fresh_run()
	var room := await _open_room(Vector2(380, 144), ["Crate"])
	var crate := room.get_node_or_null("Crate") as Node2D
	var door := room.get_node_or_null("Door") as Node
	if crate == null or door == null or not room.has_node("Switch"):
		room.free()
		_restore_run(saved)
		return "the room needs a Crate, a Switch and the Door"
	var start := crate.position.x
	var states := await _state_changes(room, [&"move_right"], 2.4)
	var moved := crate.position.x - start
	await _wait_seconds(0.5)
	var pressed: bool = room.get_node("Switch").get(&"is_pressed")
	var opened: bool = door.get(&"is_open")
	# Pushing on: the crate stays in the switch.
	var settled := crate.position.x
	await _hold([&"move_right"], 60)
	var after_push := crate.position.x
	room.free()
	_restore_run(saved)
	if "walk>push" not in states:
		return "walking into the crate the doll went %s; it should go from walk to push" % [states]
	if states.count("walk>push") > 1:
		return "the doll flickered between walk and push: %s" % [states]
	if moved < 50.0:
		return "walking into the crate for 2.4 s pushed it %.0f px" % moved
	if not pressed or not opened:
		return "with the crate pushed onto the switch, the switch is %s and the door %s" % [
				"down" if pressed else "up", "open" if opened else "shut"]
	if absf(after_push - settled) > 0.5 or absf(settled - 480.0) > 0.5:
		return "the crate in the switch was at %.1f and moved to %.1f when pushed on; it should stay at 480" % [settled, after_push]
	return ""


func test_s18_this_door_needs_the_switch() -> Variant:
	var saved := _fresh_run()
	var room := await _open_room(Vector2(570, 144))
	await _tap(&"interact")
	await _wait_seconds(0.3)
	var opened: bool = room.get_node("Door").get(&"is_open")
	var needs: bool = room.get_node("Door").get(&"needs_switch")
	room.free()
	_restore_run(saved)
	if not needs:
		return "the room's Door must have Needs Switch on"
	if opened:
		return "pressing use by a door that needs a switch opened it"
	return ""


# Step 19: the workshop ------------------------------------------------------------

const ROOMS: PackedStringArray = [
	"res://scenes/room_1.tscn", "res://scenes/room_2.tscn", "res://scenes/room_3.tscn",
]
const TEST_SAVES := "user://test_saves"


# Points the saves at a test folder and starts a new run in slot 1.
func _test_saves() -> Dictionary:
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


# Opens one of the rooms with the runner at `at`; the moving things stay.
func _open(path: String, at: Vector2) -> Node2D:
	var room := (load(path) as PackedScene).instantiate() as Node2D
	add_child(room)
	(room.get_node("Runner") as Node2D).position = at
	await _wait_physics(2)
	return room


# Frees a room, and lets the game run again if an end screen paused it.
func _close(room: Node) -> void:
	room.free()
	get_tree().paused = false


func test_s19_three_rooms_and_twenty_four_coins() -> Variant:
	var numbers: Array[int] = []
	for i in ROOMS.size():
		var scene := load(ROOMS[i]) as PackedScene
		if scene == null:
			return "%s is missing" % ROOMS[i]
		var room := scene.instantiate()
		var err := ""
		if room.get(&"number") != i:
			err = "%s's Number is %s, expected %d" % [ROOMS[i].get_file(), room.get(&"number"), i]
		for needed: String in ["Runner", "Runner/Camera", "Hud", "EndScreen", "PauseMenu", "FallSound", "Coins"]:
			if err == "" and not room.has_node(needed):
				err = "%s has no %s" % [ROOMS[i].get_file(), needed]
		if err == "" and i < 2 and not (room.get_node_or_null("Exit") is Area2D):
			err = "%s needs an Area2D named Exit, the way on to the next room" % ROOMS[i].get_file()
		if err == "" and i == 2 and not room.has_node("Bell"):
			err = "room_3.tscn needs the Bell"
		if err == "":
			for coin in room.get_node("Coins").get_children():
				numbers.append(int(coin.get(&"number")))
		room.free()
		if err != "":
			return err
	numbers.sort()
	var want: Array[int] = []
	for n in 24:
		want.append(n)
	if numbers != want:
		return "the rooms' coins are numbered %s; expected 0 to 23, each once" % [numbers]
	return ""


func test_s19_continue_starts_in_the_checkpoints_room() -> Variant:
	var room_script := load("res://scripts/room.gd") as GDScript
	var got: Array = []
	for checkpoint: int in [0, 1, 2]:
		got.append(room_script.call(&"scene_for", checkpoint))
	if got != Array(ROOMS):
		return "Room.scene_for gave %s for checkpoints 0, 1 and 2; expected the three rooms" % [got]
	return ""


func test_s19_a_flag_saves_the_checkpoint() -> Variant:
	var saved := _test_saves()
	var room := await _open(ROOMS[1], Vector2(32, 144))
	var flag := room.get_node_or_null("Flag") as Area2D
	if flag == null:
		_close(room)
		_restore_saves(saved)
		return "room_2.tscn needs the checkpoint flag, named Flag"
	await _hold([&"move_right"], 50)
	var checkpoint: int = _game().call(&"checkpoint")
	var waving := String((flag.get_node("Sprite") as AnimatedSprite2D).animation)
	_close(room)
	var file := FileAccess.get_file_as_string(TEST_SAVES + "/slot_1.json")
	_restore_saves(saved)
	if checkpoint != 1:
		return "after passing room 2's flag the checkpoint is %d, expected 1" % checkpoint
	if waving != "wave":
		return "a reached flag plays %s, expected wave" % waving
	if not file.contains("\"checkpoint\": 1"):
		return "reaching the flag didn't save the slot with checkpoint 1"
	return ""


func test_s19_falling_out_loses() -> Variant:
	var saved := _test_saves()
	# Over the first pit, columns 10 to 15, with its platform taken away.
	var room := await _open(ROOMS[1], Vector2(208, 100))
	room.get_node("Platforms").free()
	await _wait_seconds(1.6)
	var end := room.get_node("EndScreen") as CanvasLayer
	var shown := end.visible and get_tree().paused
	var heading := (end.get_node("Dim/Panel/Menu/Heading") as Label).text
	var retry := end.get_node("Dim/Panel/Menu/Next") as Button
	var retry_text := retry.text if retry.visible else ""
	_close(room)
	_restore_saves(saved)
	if not shown:
		return "1.6 s after falling into a pit the end screen isn't showing"
	if heading != "You fell" or retry_text != "Retry":
		return "the lose screen reads '%s' with '%s'; expected You fell, with Retry" % [heading, retry_text]
	return ""


func test_s19_ringing_the_bell_wins() -> Variant:
	var saved := _test_saves()
	_game().call(&"collect", 3)
	_game().call(&"add_time", 75.0)
	var room := await _open(ROOMS[2], Vector2(530, 64))
	await _hold([&"move_right"], 30)
	await _wait_seconds(1.2)
	var end := room.get_node("EndScreen") as CanvasLayer
	var shown := end.visible
	var heading := (end.get_node("Dim/Panel/Menu/Heading") as Label).text
	var message := (end.get_node("Dim/Panel/Menu/Message") as Label).text
	var ringing := String((room.get_node("Bell/Sprite") as AnimatedSprite2D).animation)
	var best: float = _game().call(&"best_time")
	var coins: Array = _game().call(&"coins")
	_close(room)
	var file := FileAccess.get_file_as_string(TEST_SAVES + "/slot_1.json")
	_restore_saves(saved)
	if ringing != "ring":
		return "the runner reached the bell but it plays %s, expected ring" % ringing
	if not shown or heading != "The bell rings":
		return "after ringing the bell the end screen must show, headed The bell rings (it reads '%s')" % heading
	if not message.contains("1:15"):
		return "the win message is '%s'; expected the run's time, 1:15, in it" % message
	if best < 75.0 or best > 78.0 or not coins.is_empty():
		return "after the win the best time is %.1f and coins %s; expected about 75 and a save ready for a new run" % [best, coins]
	if not file.contains("best_time"):
		return "the win wasn't saved"
	return ""


func test_s19_hud_counts_coins_and_time() -> Variant:
	var saved := _test_saves()
	var room := await _open(ROOMS[0], Vector2(60, 144))
	var coins := room.get_node("Hud/Strip/Coins") as Label
	var time := room.get_node("Hud/Strip/Time") as Label
	var before := coins.text
	Input.action_press(&"move_right")
	await _wait_seconds(1.2)
	Input.action_release(&"move_right")
	var after := coins.text
	await _wait_seconds(1.0)
	var clock := time.text
	_close(room)
	_restore_saves(saved)
	if before != "0/24" or after != "1/24":
		return "the HUD's coins read '%s' and then '%s' after collecting one; expected 0/24, then 1/24" % [before, after]
	if clock != "0:02":
		return "about two seconds into the run the HUD's time reads '%s', expected 0:02" % clock
	return ""
