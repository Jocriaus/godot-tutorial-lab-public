# SPDX-License-Identifier: MIT
# Tests for Part 2 (steps 8 to 16): signals inside one room.
# They reach the game only through paths, node names and dynamic calls, so this
# file loads in the project as it stands after any step.
extends Node

const DUNGEON_SCENE := "res://scenes/dungeon.tscn"
const HALL_SCENE := "res://scenes/rooms/hall.tscn"
const COIN_SCENE := "res://scenes/coin.tscn"
const CHEST_SCENE := "res://scenes/chest.tscn"
const SWITCH_SCENE := "res://scenes/switch.tscn"
const DOOR_SCENE := "res://scenes/door.tscn"
const DOORWAY_SCENE := "res://scenes/doorway.tscn"
const LEVERS_SCENE := "res://scenes/rooms/levers.tscn"
const ROOMS_DIR := "res://scenes/rooms/"
const REACH_SCENE := "res://scenes/reach.tscn"
const LEVER_SCENE := "res://scenes/lever.tscn"
const GATE_SCENE := "res://scenes/gate.tscn"
const POT_SCENE := "res://scenes/pot.tscn"
const STORE_SCENE := "res://scenes/rooms/store.tscn"
const ADVENTURER_SCENE := "res://scenes/adventurer.tscn"
const SLIME_SCENE := "res://scenes/slime.tscn"
const TORCH_SCENE := "res://scenes/torch.tscn"
const DEN_SCENE := "res://scenes/rooms/den.tscn"
const SPIKES_SCENE := "res://scenes/spikes.tscn"
const HUD_SCENE := "res://scenes/hud.tscn"
const TITLE_SCENE := "res://shell/title.tscn"

## Saves.state before a test opened the dungeon, put back when it closes.
var _saved_state: Dictionary = {}


# Step 8: a coin and its first signal ---------------------------------------

func test_s08_coin_scene() -> Variant:
	if not ResourceLoader.exists(COIN_SCENE):
		return "there is no scenes/coin.tscn"
	var coin := (load(COIN_SCENE) as PackedScene).instantiate()
	var err := _check_coin(coin)
	coin.free()
	return err


func _check_coin(coin: Node) -> String:
	var area := coin as Area2D
	if area == null or not coin.has_method(&"_on_body_entered"):
		return "the coin's root must be an Area2D with the script scripts/coin.gd"
	if area.collision_layer != 0 or area.collision_mask != 2:
		return "the coin's Collision Layer must be empty and its Mask layer 2 only (adventurer)"
	var sprite := coin.get_node_or_null("Sprite") as AnimatedSprite2D
	if sprite == null or sprite.sprite_frames == null \
			or sprite.sprite_frames.resource_path != "res://assets/art/dungeon_coin.tres" \
			or sprite.autoplay != "spin":
		return "Coin > Sprite must be an AnimatedSprite2D showing dungeon_coin.tres, autoplaying spin"
	var sparkle := coin.get_node_or_null("Sparkle") as AnimatedSprite2D
	if sparkle == null or sparkle.sprite_frames == null \
			or sparkle.sprite_frames.resource_path != "res://assets/art/dungeon_effects.tres" \
			or sparkle.animation != &"sparkle" or sparkle.visible:
		return "Coin > Sparkle must be a hidden AnimatedSprite2D with dungeon_effects.tres on sparkle"
	if sparkle.z_index < 1:
		return "Coin > Sparkle needs Z Index 1, so the sparkle is drawn over the adventurer"
	var shape := coin.get_node_or_null("Shape") as CollisionShape2D
	if shape == null or shape.shape is not CircleShape2D:
		return "Coin > Shape must be a CollisionShape2D with a CircleShape2D"
	var sound := coin.get_node_or_null("Sound") as AudioStreamPlayer2D
	if sound == null or sound.stream == null or sound.bus != &"SFX" \
			or sound.stream.resource_path != "res://assets/audio/sfx_coin.wav":
		return "Coin > Sound must be an AudioStreamPlayer2D playing sfx_coin.wav on the SFX bus"
	return ""


# The two connections are made in the Signals dock, so they are written in the
# scene file, not made by the script.
func test_s08_coin_signals_connected_in_the_signals_dock() -> Variant:
	var state := (load(COIN_SCENE) as PackedScene).get_state()
	var found: Array[String] = []
	for i in state.get_connection_count():
		found.append("%s %s > %s %s" % [state.get_connection_source(i), state.get_connection_signal(i),
				state.get_connection_target(i), state.get_connection_method(i)])
	for wanted: String in [". body_entered > . _on_body_entered",
			"Sparkle animation_finished > . _on_sparkle_animation_finished"]:
		if wanted not in found:
			return "coin.tscn has no connection %s (it has %s): connect it in the Signals dock" % [wanted, found]
	var source := (load("res://scripts/coin.gd") as Script).source_code
	if ".connect(" in source:
		return "coin.gd connects a signal in code; at this step both are connected in the Signals dock"
	return ""


func test_s08_hall_has_four_coins() -> Variant:
	var hall := (load(HALL_SCENE) as PackedScene).instantiate()
	var coins := hall.get_node_or_null("Coins") as Node2D
	var err := ""
	if coins == null or not coins.y_sort_enabled:
		err = "the hall needs a Node2D named Coins with Y Sort Enabled"
	else:
		var places: Array[Vector2] = []
		for coin in coins.get_children():
			if coin.scene_file_path != COIN_SCENE:
				err = "%s in Coins isn't an instance of scenes/coin.tscn" % coin.name
				break
			places.append((coin as Node2D).position)
		if err == "" and places != [Vector2(72, 104), Vector2(248, 104), Vector2(72, 168), Vector2(248, 168)]:
			err = "the hall's coins are at %s, expected (72, 104), (248, 104), (72, 168), (248, 168)" % [places]
	hall.free()
	return err


func test_s08_touched_coin_sparkles_and_goes() -> Variant:
	var dungeon := await _open_dungeon()
	var room: Node = dungeon.get(&"room")
	var coin := room.get_node("Coins/Coin1") as Area2D
	var adventurer := dungeon.get_node("Adventurer") as Node2D
	adventurer.position = coin.position
	await _wait_physics(3)
	var sparkle := coin.get_node("Sparkle") as AnimatedSprite2D
	var shown := [(coin.get_node("Sprite") as CanvasItem).visible, sparkle.visible,
			sparkle.is_playing(), (coin.get_node("Sound") as AudioStreamPlayer2D).playing, coin.monitoring]
	await get_tree().create_timer(0.5).timeout
	var gone := not is_instance_valid(coin)
	var left := room.get_node("Coins").get_child_count()
	_close_dungeon(dungeon)
	if shown != [false, true, true, true, false]:
		return "touched, the coin must hide its Sprite, show and play its Sparkle, play its Sound and " \
				+ "stop monitoring: Sprite visible, Sparkle visible, playing, Sound playing, monitoring = %s" % [shown]
	if not gone:
		return "half a second after it was touched the coin is still there: free it when the sparkle ends"
	if left != 3:
		return "%d coins are left in the hall, expected 3" % left
	return ""


# A body that isn't the adventurer, on the adventurer's layer, leaves the coin
# alone.
func test_s08_only_the_adventurer_takes_a_coin() -> Variant:
	var dungeon := await _open_dungeon()
	var room: Node = dungeon.get(&"room")
	var coin := room.get_node("Coins/Coin2") as Area2D
	var stranger := CharacterBody2D.new()
	stranger.collision_layer = 2
	var box := CollisionShape2D.new()
	box.shape = RectangleShape2D.new()
	stranger.add_child(box)
	stranger.position = coin.position
	room.add_child(stranger)
	await _wait_physics(4)
	var taken := not (coin.get_node("Sprite") as CanvasItem).visible
	_close_dungeon(dungeon)
	return "a body that isn't the Adventurer took the coin: check `body is not Adventurer`" if taken else ""


# Step 9: a signal of your own ------------------------------------------------

func test_s09_coin_declares_collected() -> Variant:
	var coin := (load(COIN_SCENE) as PackedScene).instantiate()
	var found: Dictionary = {}
	for info in coin.get_signal_list():
		if info["name"] == "collected":
			found = info
	var value: Variant = coin.get(&"value")
	coin.free()
	if found.is_empty():
		return "coin.gd must declare `signal collected(value: int)`"
	var args: Array = found["args"]
	if args.size() != 1 or args[0]["name"] != "value" or args[0]["type"] != TYPE_INT:
		return "collected must carry one int named value, found %s" % [args]
	if value != 1:
		return "the coin needs `@export var value := 1`, found %s" % value
	return ""


func test_s09_taken_coin_emits_collected_once() -> Variant:
	var dungeon := await _open_dungeon()
	var room: Node = dungeon.get(&"room")
	var coin := room.get_node("Coins/Coin3") as Area2D
	coin.set(&"value", 5)
	var heard: Array[int] = []
	coin.connect(&"collected", func(value: int) -> void: heard.append(value))
	var adventurer := dungeon.get_node("Adventurer") as Node2D
	for place in [coin.position, coin.position + Vector2(40, 0), coin.position]:
		adventurer.position = place
		await _wait_physics(3)
	_close_dungeon(dungeon)
	if heard != [5]:
		return "touched twice, the coin emitted collected with %s; expected once, with its value: [5]" % [heard]
	return ""


func test_s09_chest_scene() -> Variant:
	if not ResourceLoader.exists(CHEST_SCENE):
		return "there is no scenes/chest.tscn"
	var chest := (load(CHEST_SCENE) as PackedScene).instantiate()
	var body := chest as StaticBody2D
	var sprite := chest.get_node_or_null("Sprite") as AnimatedSprite2D
	var shape := chest.get_node_or_null("Shape") as CollisionShape2D
	var poof := chest.get_node_or_null("Poof") as AnimatedSprite2D
	var sound := chest.get_node_or_null("Sound") as AudioStreamPlayer2D
	var err := ""
	if body == null or not chest.has_method(&"appear"):
		err = "the chest's root must be a StaticBody2D with the script scripts/chest.gd"
	elif body.collision_layer != 1:
		err = "the chest's Collision Layer must be 1 only (walls), so the adventurer can't walk through it"
	elif sprite == null or sprite.sprite_frames == null \
			or sprite.sprite_frames.resource_path != "res://assets/art/chest.tres" or sprite.animation != &"closed":
		err = "Chest > Sprite must be an AnimatedSprite2D showing chest.tres on closed"
	elif shape == null or shape.shape is not RectangleShape2D:
		err = "Chest > Shape must be a CollisionShape2D with a RectangleShape2D"
	elif poof == null or poof.visible or poof.animation != &"poof" or poof.z_index < 1 \
			or poof.sprite_frames == null or poof.sprite_frames.resource_path != "res://assets/art/dungeon_effects.tres":
		err = "Chest > Poof must be a hidden AnimatedSprite2D with dungeon_effects.tres on poof, Z Index 1"
	elif sound == null or sound.stream == null or sound.bus != &"SFX" \
			or sound.stream.resource_path != "res://assets/audio/sfx_clear.wav":
		err = "Chest > Sound must be an AudioStreamPlayer2D playing sfx_clear.wav on the SFX bus"
	chest.free()
	return err


func test_s09_hall_chest_waits_hidden() -> Variant:
	var hall := (load(HALL_SCENE) as PackedScene).instantiate()
	var chest := hall.get_node_or_null("Chest") as Node2D
	var reward: Variant = hall.get(&"coin_reward")
	var err := ""
	if chest == null or chest.scene_file_path != CHEST_SCENE:
		err = "the hall needs a Chest, an instance of scenes/chest.tscn"
	elif chest.position != Vector2(160, 112) or chest.get(&"hidden_at_start") != true:
		err = "the hall's Chest must be at (160, 112) with Hidden At Start on"
	elif reward != chest:
		err = "the hall's Coin Reward must be its Chest (select Hall, then Assign... in the Inspector)"
	hall.free()
	return err


# The room connects its coins in code, when it is ready: no collected
# connection is saved in the hall's scene.
func test_s09_room_connects_its_coins_in_code() -> Variant:
	var state := (load(HALL_SCENE) as PackedScene).get_state()
	for i in state.get_connection_count():
		if state.get_connection_signal(i) == &"collected":
			return "the hall has a collected connection made in the Signals dock; the room connects them in code"
	var dungeon := await _open_dungeon()
	var room: Node = dungeon.get(&"room")
	var err := ""
	for coin in room.get_node("Coins").get_children():
		var heard_by_room := false
		for connection: Dictionary in coin.get_signal_connection_list(&"collected"):
			if (connection["callable"] as Callable).get_object() == room:
				heard_by_room = true
		if not heard_by_room:
			err = "%s's collected isn't connected to the room: connect every coin in room.gd's _ready()" % coin.name
			break
	_close_dungeon(dungeon)
	return err


func test_s09_last_coin_shows_the_chest() -> Variant:
	var error_log := ErrorLog.new()
	OS.add_logger(error_log)
	var dungeon := await _open_dungeon()
	var room: Node = dungeon.get(&"room")
	var chest := room.get_node("Chest") as Node2D
	var shape := chest.get_node("Shape") as CollisionShape2D
	var adventurer := dungeon.get_node("Adventurer") as Node2D
	var err := ""
	if chest.visible or not shape.disabled:
		err = "at the start the hall's chest must be hidden and its shape disabled"
	var coins := room.get_node("Coins").get_children()
	for i in coins.size():
		if err != "":
			break
		adventurer.position = (coins[i] as Node2D).position
		await _wait_physics(3)
		if i < coins.size() - 1 and chest.visible:
			err = "the chest appeared after %d of 4 coins" % (i + 1)
	var poof := chest.get_node("Poof") as AnimatedSprite2D
	if err == "" and not (chest.visible and not shape.disabled and poof.visible and poof.is_playing()
			and (chest.get_node("Sound") as AudioStreamPlayer2D).playing):
		err = "after the last coin the chest must show, switch its shape on, puff and jingle"
	await get_tree().create_timer(0.5).timeout
	if err == "" and poof.visible:
		err = "the puff of dust must hide itself when it has played"
	# Walking up into the chest: it stops the adventurer's feet below it.
	adventurer.position = Vector2(160, 140)
	await _wait_physics(2)
	Input.action_press(&"move_up")
	await _wait_physics(40)
	Input.action_release(&"move_up")
	if err == "" and adventurer.position.y < 117.0:
		err = "the adventurer walked into the chest, to y %.1f" % adventurer.position.y
	_close_dungeon(dungeon)
	OS.remove_logger(error_log)
	# An error explains the rest: a shape switched on while physics reports a
	# touch stays off in the physics server, whatever the node says.
	if not error_log.errors.is_empty():
		return "showing the chest gave errors: %s" % [error_log.errors]
	return err


# Step 10: a floor switch opens a door -----------------------------------------

func test_s10_switch_scene() -> Variant:
	if not ResourceLoader.exists(SWITCH_SCENE):
		return "there is no scenes/switch.tscn"
	var switch := (load(SWITCH_SCENE) as PackedScene).instantiate()
	var area := switch as Area2D
	var sprite := switch.get_node_or_null("Sprite") as AnimatedSprite2D
	var sound := switch.get_node_or_null("Sound") as AudioStreamPlayer2D
	var err := ""
	if area == null or not switch.has_signal(&"toggled"):
		err = "the switch's root must be an Area2D with the script scripts/switch.gd, which declares toggled"
	elif area.collision_layer != 0 or area.collision_mask != 2:
		err = "the switch's Collision Layer must be empty and its Mask layer 2 only"
	elif sprite == null or sprite.sprite_frames == null \
			or sprite.sprite_frames.resource_path != "res://assets/art/switch.tres" or sprite.animation != &"up":
		err = "Switch > Sprite must be an AnimatedSprite2D showing switch.tres on up"
	elif switch.get_node_or_null("Shape") is not CollisionShape2D:
		err = "the switch needs a CollisionShape2D named Shape"
	elif sound == null or sound.stream == null or sound.stream.resource_path != "res://assets/audio/sfx_switch.wav":
		err = "Switch > Sound must be an AudioStreamPlayer2D playing sfx_switch.wav"
	else:
		for info in switch.get_signal_list():
			if info["name"] == "toggled":
				var args: Array = info["args"]
				if args.size() != 1 or args[0]["type"] != TYPE_BOOL:
					err = "toggled must carry one bool: `signal toggled(on: bool)`"
	switch.free()
	if err == "":
		err = _check_connections(SWITCH_SCENE, [". body_entered > . _on_body_entered",
				". body_exited > . _on_body_exited"])
	return err


func test_s10_door_scene() -> Variant:
	if not ResourceLoader.exists(DOOR_SCENE):
		return "there is no scenes/door.tscn"
	var door := (load(DOOR_SCENE) as PackedScene).instantiate()
	var body := door as StaticBody2D
	var sprite := door.get_node_or_null("Sprite") as AnimatedSprite2D
	var timer := door.get_node_or_null("CloseTimer") as Timer
	var sound := door.get_node_or_null("Sound") as AudioStreamPlayer2D
	var err := ""
	if body == null or not door.has_method(&"set_open"):
		err = "the door's root must be a StaticBody2D with the script scripts/door.gd"
	elif body.collision_layer != 1:
		err = "the door's Collision Layer must be 1 only (walls)"
	elif sprite == null or sprite.sprite_frames == null \
			or sprite.sprite_frames.resource_path != "res://assets/art/door_n.tres" or sprite.animation != &"closed":
		err = "Door > Sprite must be an AnimatedSprite2D showing door_n.tres on closed"
	elif door.get_node_or_null("Shape") is not CollisionShape2D:
		err = "the door needs a CollisionShape2D named Shape"
	elif timer == null or not timer.one_shot or not is_equal_approx(timer.wait_time, 1.5):
		err = "Door > CloseTimer must be a Timer with Wait Time 1.5 and One Shot on"
	elif sound == null or sound.stream == null or sound.stream.resource_path != "res://assets/audio/sfx_door.wav":
		err = "Door > Sound must be an AudioStreamPlayer2D playing sfx_door.wav"
	door.free()
	if err == "":
		err = _check_connections(DOOR_SCENE, ["Sprite animation_finished > . _on_sprite_animation_finished",
				"CloseTimer timeout > . _on_close_timer_timeout"])
	return err


# The lesson's point: two siblings wired in the room's scene, so the hall's
# file holds the connection and neither script mentions the other.
func test_s10_hall_wires_switch_to_door() -> Variant:
	var hall := (load(HALL_SCENE) as PackedScene).instantiate()
	var door := hall.get_node_or_null("Door") as Node2D
	var switch := hall.get_node_or_null("Switch") as Node2D
	var err := ""
	if door == null or door.scene_file_path != DOOR_SCENE or door.position != Vector2(160, 48):
		err = "the hall needs a Door, an instance of scenes/door.tscn, at (160, 48) in the north archway"
	elif switch == null or switch.scene_file_path != SWITCH_SCENE or switch.position != Vector2(208, 52):
		err = "the hall needs a Switch, an instance of scenes/switch.tscn, at (208, 52)"
	hall.free()
	if err == "":
		err = _check_connections(HALL_SCENE, ["Switch toggled > Door set_open"])
	for path: String in ["res://scripts/switch.gd", "res://scripts/door.gd"]:
		var source := (load(path) as Script).source_code
		if err == "" and ("Door" in source.replace("class_name Door", "") and path.ends_with("switch.gd")
				or "Switch" in source.replace("class_name Switch", "") and path.ends_with("door.gd")):
			err = "%s mentions the other one; the hall's connection is all that joins them" % path.get_file()
	return err


func test_s10_closed_door_blocks_the_arch() -> Variant:
	var dungeon := await _open_dungeon()
	var adventurer := dungeon.get_node("Adventurer") as Node2D
	adventurer.position = Vector2(160, 80)
	await _wait_physics(2)
	Input.action_press(&"move_up")
	await _wait_physics(40)
	Input.action_release(&"move_up")
	var y := adventurer.position.y
	_close_dungeon(dungeon)
	if y < 53.0:
		return "the closed door let the adventurer into the arch, to y %.1f; it must stop them at 54" % y
	return ""


func test_s10_switch_opens_door_while_held() -> Variant:
	var error_log := ErrorLog.new()
	OS.add_logger(error_log)
	var dungeon := await _open_dungeon()
	var room: Node = dungeon.get(&"room")
	var door := room.get_node("Door")
	var switch := room.get_node("Switch") as Area2D
	var shape := door.get_node("Shape") as CollisionShape2D
	var adventurer := dungeon.get_node("Adventurer") as Node2D
	var heard: Array[bool] = []
	switch.connect(&"toggled", func(on: bool) -> void: heard.append(on))
	var on_plate := switch.position + Vector2(0, 10)
	var err := ""
	adventurer.position = on_plate
	await _wait_physics(3)
	if not (door.get(&"is_open") and shape.disabled):
		err = "standing on the switch must open the door and switch its shape off"
	# A second body on the switch, then the adventurer steps off: still down.
	var stranger := CharacterBody2D.new()
	stranger.collision_layer = 2
	var box := CollisionShape2D.new()
	box.shape = RectangleShape2D.new()
	stranger.add_child(box)
	stranger.position = on_plate
	room.add_child(stranger)
	await _wait_physics(3)
	adventurer.position = Vector2(100, 150)
	await get_tree().create_timer(2.0).timeout
	if err == "" and not door.get(&"is_open"):
		err = "the door shut while another body still stood on the switch"
	stranger.free()
	await _wait_physics(3)
	if err == "" and heard != [true, false]:
		err = "two bodies on and off the switch emitted toggled %s; expected [true, false]" % [heard]
	if err == "" and not door.get(&"is_open"):
		err = "the door must stay open a moment after the switch is let go"
	await get_tree().create_timer(1.7).timeout
	await _wait_physics(2)
	if err == "" and (door.get(&"is_open") or shape.disabled):
		err = "1.5 s after the switch is let go the door must be shut, its shape on"
	_close_dungeon(dungeon)
	OS.remove_logger(error_log)
	if not error_log.errors.is_empty():
		return "the switch and the door gave errors: %s" % [error_log.errors]
	return err


# Off the switch and straight up: the door is still open when the adventurer
# reaches the arch.
func test_s10_time_to_walk_through() -> Variant:
	var dungeon := await _open_dungeon()
	var switch := (dungeon.get(&"room") as Node).get_node("Switch") as Node2D
	var adventurer := dungeon.get_node("Adventurer") as Node2D
	adventurer.position = switch.position + Vector2(0, 10)
	await _wait_physics(3)
	Input.action_press(&"move_left")
	await _wait_physics(38)
	Input.action_release(&"move_left")
	Input.action_press(&"move_up")
	await _wait_physics(30)
	Input.action_release(&"move_up")
	var y := adventurer.position.y
	_close_dungeon(dungeon)
	if y > 44.0:
		return "walking from the switch to the door, the adventurer got only to y %.1f, not into the arch" % y
	return ""


# A door that shuts on the adventurer in its arch pushes them out, south.
func test_s10_shutting_door_pushes_out() -> Variant:
	var dungeon := await _open_dungeon()
	var door := (dungeon.get(&"room") as Node).get_node("Door")
	var adventurer := dungeon.get_node("Adventurer") as Node2D
	door.call(&"open")
	await _wait_physics(2)
	adventurer.position = Vector2(160, 40)
	await _wait_physics(2)
	door.call(&"close")
	await get_tree().create_timer(1.6).timeout
	await _wait_physics(30)
	var at := adventurer.position
	_close_dungeon(dungeon)
	if at.y < 53.0:
		return "the door shut on the adventurer in the arch and left them at %s, inside it" % at
	return ""


# Step 11: doorways and the room loader ------------------------------------

func test_s11_doorway_scene() -> Variant:
	if not ResourceLoader.exists(DOORWAY_SCENE):
		return "there is no scenes/doorway.tscn"
	var doorway := (load(DOORWAY_SCENE) as PackedScene).instantiate()
	var err := _check_doorway(doorway)
	doorway.free()
	if err == "":
		err = _check_connections(DOORWAY_SCENE, [". body_entered > . _on_body_entered"])
	return err


func _check_doorway(doorway: Node) -> String:
	var area := doorway as Area2D
	if area == null or not doorway.has_signal(&"entered"):
		return "the doorway's root must be an Area2D with the script scripts/doorway.gd"
	if area.collision_layer != 0 or area.collision_mask != 2:
		return "the doorway's Collision Layer must be empty and its Mask layer 2 only (adventurer)"
	var shape := doorway.get_node_or_null("Shape") as CollisionShape2D
	var rect := shape.shape as RectangleShape2D if shape != null else null
	if rect == null or rect.size != Vector2(32, 12) or shape.position != Vector2.ZERO:
		return "Doorway > Shape must be a RectangleShape2D of 32 x 12 at (0, 0)"
	if not ("to_room" in doorway and "to_entry" in doorway):
		return "doorway.gd must export to_room and to_entry"
	var args := _signal_args(doorway, &"entered")
	if args != [["room_name", TYPE_STRING], ["entry", TYPE_STRING_NAME]]:
		return "the doorway's signal must be entered(room_name: String, entry: StringName), not %s" % [args]
	return ""


func test_s11_doorway_says_where_it_leads() -> Variant:
	var doorway := (load(DOORWAY_SCENE) as PackedScene).instantiate()
	doorway.set(&"to_room", "levers")
	doorway.set(&"to_entry", &"South")
	var heard: Array = []
	doorway.connect(&"entered", func(room_name: String, entry: StringName) -> void:
		heard.append([room_name, entry]))
	add_child(doorway)
	var body := Node2D.new()
	doorway.call(&"_on_body_entered", body)
	body.free()
	_close(doorway)
	if heard != [["levers", &"South"]]:
		return "a doorway to the levers room's South entry emitted %s, not entered(\"levers\", &\"South\") once" % [heard]
	return ""


func test_s11_room_passes_doorways_up() -> Variant:
	var hall := (load(HALL_SCENE) as PackedScene).instantiate()
	if _signal_args(hall, &"exit_requested") != [["room_name", TYPE_STRING], ["entry", TYPE_STRING_NAME]]:
		hall.free()
		return "room.gd must declare signal exit_requested(room_name: String, entry: StringName)"
	var doorway := hall.get_node_or_null("Doorways/North")
	if doorway == null or not doorway.has_signal(&"entered"):
		hall.free()
		return "the hall needs a Doorway named North in a Node2D named Doorways"
	var heard: Array = []
	hall.connect(&"exit_requested", func(room_name: String, entry: StringName) -> void:
		heard.append([room_name, entry]))
	add_child(hall)
	doorway.emit_signal(&"entered", "levers", &"South")
	_close(hall)
	if heard != [["levers", &"South"]]:
		return "the hall's doorway said entered(\"levers\", &\"South\") and the hall emitted %s: connect each doorway's entered to exit_requested.emit in the room's _ready()" % [heard]
	return ""


func test_s11_levers_room() -> Variant:
	if not ResourceLoader.exists(LEVERS_SCENE):
		return "there is no scenes/rooms/levers.tscn"
	var levers := (load(LEVERS_SCENE) as PackedScene).instantiate() as Node2D
	var err := _check_levers(levers)
	levers.free()
	return err


func _check_levers(levers: Node2D) -> String:
	if levers == null or levers.name != "Levers" or not levers.has_signal(&"exit_requested"):
		return "levers.tscn's root must be a Node2D named Levers with the script scripts/room.gd"
	if not levers.y_sort_enabled:
		return "Levers needs Y Sort Enabled, as the hall"
	for gone in ["Coins", "Chest", "Door", "Switch", "Entries/Start", "Entries/North"]:
		if levers.has_node(gone):
			return "Levers still has the hall's %s: delete it" % gone
	if levers.get(&"coin_reward") != null:
		return "Levers' Coin Reward must be empty"
	var floor_layer := levers.get_node_or_null("Floor") as TileMapLayer
	var walls := levers.get_node_or_null("Walls") as TileMapLayer
	if floor_layer == null or walls == null:
		return "Levers needs the Floor and Walls layers"
	# (layer, cell, tile in the sheet), as the README's table; Vector2i(-1, -1)
	# is no tile.
	var cells := [
		[walls, Vector2i(4, 1), Vector2i(3, 3)], [walls, Vector2i(5, 1), Vector2i(4, 3)],
		[walls, Vector2i(4, 2), Vector2i(3, 4)], [walls, Vector2i(5, 2), Vector2i(4, 4)],
		[walls, Vector2i(14, 1), Vector2i(3, 3)], [walls, Vector2i(15, 1), Vector2i(4, 3)],
		[walls, Vector2i(14, 2), Vector2i(3, 4)], [walls, Vector2i(15, 2), Vector2i(4, 4)],
		[walls, Vector2i(9, 1), Vector2i(1, 3)], [walls, Vector2i(10, 1), Vector2i(1, 3)],
		[walls, Vector2i(9, 2), Vector2i(1, 4)], [walls, Vector2i(10, 2), Vector2i(1, 4)],
		[walls, Vector2i(8, 1), Vector2i(5, 3)], [walls, Vector2i(8, 2), Vector2i(5, 4)],
		[walls, Vector2i(8, 13), Vector2i(2, 0)], [walls, Vector2i(11, 13), Vector2i(0, 0)],
		[walls, Vector2i(9, 13), Vector2i(-1, -1)], [walls, Vector2i(10, 13), Vector2i(-1, -1)],
		[floor_layer, Vector2i(9, 13), Vector2i(3, 1)], [floor_layer, Vector2i(10, 13), Vector2i(3, 1)],
		[floor_layer, Vector2i(9, 7), Vector2i(2, 1)], [floor_layer, Vector2i(10, 8), Vector2i(2, 1)],
	]
	for entry: Array in cells:
		var layer: TileMapLayer = entry[0]
		var at: Vector2i = entry[1]
		if layer.get_cell_atlas_coords(at) != entry[2]:
			return "Levers > %s at cell %s shows the sheet's tile %s, not %s" % [
					layer.name, at, layer.get_cell_atlas_coords(at), entry[2]]
	var south := levers.get_node_or_null("Entries/South") as Marker2D
	if south == null or south.position != Vector2(160, 196):
		return "Levers needs an Entries marker named South at (160, 196)"
	var doorway := levers.get_node_or_null("Doorways/South") as Node2D
	if doorway == null or doorway.position != Vector2(160, 218) \
			or doorway.get(&"to_room") != "hall" or doorway.get(&"to_entry") != &"North":
		return "Levers needs a Doorway at Doorways/South, at (160, 218), leading to hall, North"
	return ""


# Every doorway of every room leads to a room scene that has the entry named.
func test_s11_every_doorway_leads_somewhere() -> Variant:
	var count := 0
	for file in DirAccess.get_files_at(ROOMS_DIR):
		if not file.ends_with(".tscn"):
			continue
		var room := (load(ROOMS_DIR + file) as PackedScene).instantiate()
		for doorway in room.find_children("*", "Area2D"):
			if not doorway.has_signal(&"entered"):
				continue
			count += 1
			var to_room: String = doorway.get(&"to_room")
			var to_entry: StringName = doorway.get(&"to_entry")
			var path := ROOMS_DIR + to_room + ".tscn"
			var err := ""
			if to_room == "" or not ResourceLoader.exists(path):
				err = "%s's doorway %s leads to \"%s\", which has no scene in scenes/rooms/" % [file, doorway.name, to_room]
			else:
				var other := (load(path) as PackedScene).instantiate()
				if not other.has_node(NodePath("Entries/" + to_entry)):
					err = "%s's doorway %s leads to %s's entry %s, and %s has no Entries/%s" % [
							file, doorway.name, to_room, to_entry, to_room, to_entry]
				other.free()
			if err != "":
				room.free()
				return err
		room.free()
	if count < 2:
		return "found %d doorways in scenes/rooms/: the hall and the levers room need one each" % count
	return ""


# Arriving by any entry, the adventurer's feet are clear of every doorway, so
# they don't leave again at once.
func test_s11_entries_clear_of_doorways() -> Variant:
	for file in DirAccess.get_files_at(ROOMS_DIR):
		if not file.ends_with(".tscn"):
			continue
		var room := (load(ROOMS_DIR + file) as PackedScene).instantiate()
		var doorways: Array[Rect2] = []
		for doorway in room.find_children("*", "Area2D"):
			if doorway.has_signal(&"entered"):
				doorways.append(_area_rect(doorway as Area2D))
		var err := ""
		for marker in room.find_children("*", "Marker2D"):
			var at := (marker as Marker2D).position
			# The adventurer's feet: 10 x 6 pixels, their bottom edge at its position.
			var feet := Rect2(at + Vector2(-5, -6), Vector2(10, 6))
			for rect in doorways:
				if feet.intersects(rect):
					err = "%s's entry %s at %s stands in a doorway: move it away" % [file, marker.name, at]
		room.free()
		if err != "":
			return err
	return ""


# The rectangle an area's shape covers in its room.
func _area_rect(area: Area2D) -> Rect2:
	var shape := area.get_node("Shape") as CollisionShape2D
	var size := (shape.shape as RectangleShape2D).size
	var to_room := area.transform * shape.transform
	var corners := [to_room * (-size / 2), to_room * Vector2(size.x / 2, -size.y / 2),
			to_room * (size / 2), to_room * Vector2(-size.x / 2, size.y / 2)]
	var rect := Rect2(corners[0], Vector2.ZERO)
	for corner: Vector2 in corners:
		rect = rect.expand(corner)
	return rect


func test_s11_walk_up_to_the_levers() -> Variant:
	var dungeon := await _open_dungeon("hall", &"North")
	var adventurer := dungeon.get_node("Adventurer") as Node2D
	((dungeon.get(&"room") as Node).get_node("Door")).call(&"open")
	await _wait_physics(2)
	Input.action_press(&"move_up")
	var started := await _wait_until(func() -> bool: return not adventurer.is_physics_processing(), 2.0)
	Input.action_release(&"move_up")
	if not started:
		_close_dungeon(dungeon)
		return "walking up through the hall's open door didn't start a room change"
	await _wait_until(func() -> bool: return _room_name(dungeon) == "Levers", 2.0)
	var room_name := _room_name(dungeon)
	var at := adventurer.position
	var game := get_tree().root.get_node("Game")
	var place := [game.call(&"room"), game.call(&"entry")]
	_close_dungeon(dungeon)
	if room_name != "Levers":
		return "walking up through the hall's north doorway led to %s, not the levers room" % room_name
	if at != Vector2(160, 196):
		return "the adventurer came into the levers room at %s, not its South entry (160, 196)" % at
	if place != ["levers", &"South"]:
		return "after the change Game says %s, not the levers room's South entry" % [place]
	return ""


func test_s11_back_down_the_stairs() -> Variant:
	var dungeon := await _open_dungeon("levers", &"South")
	var adventurer := dungeon.get_node("Adventurer") as Node2D
	Input.action_press(&"move_down")
	var started := await _wait_until(func() -> bool: return not adventurer.is_physics_processing(), 2.0)
	Input.action_release(&"move_down")
	await _wait_until(func() -> bool: return _room_name(dungeon) == "Hall", 2.0)
	var room_name := _room_name(dungeon)
	var at := adventurer.position
	_close_dungeon(dungeon)
	if not started or room_name != "Hall":
		return "walking down the levers room's stairs led to %s, not the hall" % room_name
	if at != Vector2(160, 64):
		return "the adventurer came back into the hall at %s, not its North entry (160, 64)" % at
	return ""


# tween_await's job: the old room has left the tree before the new one comes.
func test_s11_old_room_leaves_first() -> Variant:
	var dungeon := await _open_dungeon()
	var rooms_seen: Array[int] = []
	dungeon.child_entered_tree.connect(func(child: Node) -> void:
		if child.has_signal(&"exit_requested"):
			rooms_seen.append(dungeon.get_children().filter(
					func(c: Node) -> bool: return c.has_signal(&"exit_requested")).size()))
	(dungeon.get(&"room") as Node).emit_signal(&"exit_requested", "levers", &"South")
	await get_tree().create_timer(1.0).timeout
	_close_dungeon(dungeon)
	if rooms_seen != [1]:
		return "when the levers room came in, the dungeon held %s rooms, not [1]: the old room must leave the tree first (tween_await on its tree_exited)" % [rooms_seen]
	return ""


func test_s11_screen_fades_between_rooms() -> Variant:
	var dungeon := await _open_dungeon()
	var black := dungeon.get_node_or_null("Fade/Black") as ColorRect
	if black == null or (dungeon.get_node("Fade") as CanvasLayer).layer != 5:
		_close_dungeon(dungeon)
		return "the dungeon needs a CanvasLayer named Fade on layer 5 with a ColorRect named Black"
	if black.color != Color(0, 0, 0, 0) or black.mouse_filter != Control.MOUSE_FILTER_IGNORE \
			or black.anchor_right != 1.0 or black.anchor_bottom != 1.0:
		_close_dungeon(dungeon)
		return "Fade > Black must cover the screen (Full Rect), be black with Alpha 0, and ignore the mouse"
	var swish := dungeon.get_node_or_null("Fade/Swish") as AudioStreamPlayer
	if swish == null or swish.stream == null or swish.stream.resource_path != "res://assets/audio/sfx_stairs.wav" 			or swish.bus != &"SFX":
		_close_dungeon(dungeon)
		return "Fade needs an AudioStreamPlayer named Swish playing sfx_stairs.wav on the SFX bus"
	var adventurer := dungeon.get_node("Adventurer") as Node
	(dungeon.get(&"room") as Node).emit_signal(&"exit_requested", "levers", &"South")
	await get_tree().process_frame
	if not swish.playing:
		_close_dungeon(dungeon)
		return "Swish isn't playing as the room change starts"
	var darkest := 0.0
	var moved_in_the_dark := false
	for i in 60:
		await get_tree().process_frame
		darkest = maxf(darkest, black.color.a)
		if black.color.a > 0.99 and adventurer.is_physics_processing():
			moved_in_the_dark = true
	await get_tree().create_timer(0.3).timeout
	var after := black.color.a
	var free_again := adventurer.is_physics_processing()
	_close_dungeon(dungeon)
	if darkest < 0.99:
		return "the screen went only to %.2f black between rooms, not all the way" % darkest
	if moved_in_the_dark:
		return "the adventurer could move while the screen was black"
	if after > 0.01 or not free_again:
		return "a second after the change the black is at %.2f and the adventurer %s" % [
				after, "can move" if free_again else "can't move"]
	return ""


func test_s11_one_change_at_a_time() -> Variant:
	var dungeon := await _open_dungeon()
	var hall := dungeon.get(&"room") as Node
	var made: Array[String] = []
	dungeon.child_entered_tree.connect(func(child: Node) -> void:
		if child.has_signal(&"exit_requested"):
			made.append(String(child.name)))
	hall.emit_signal(&"exit_requested", "levers", &"South")
	await _wait_physics(2)
	if is_instance_valid(hall):
		hall.emit_signal(&"exit_requested", "levers", &"South")
	await get_tree().create_timer(1.0).timeout
	_close_dungeon(dungeon)
	if made != ["Levers"]:
		return "two doorways touched while leaving the hall made the rooms %s, not one levers room: kill() the fade that is running before making another" % [made]
	return ""


# The name of the room the dungeon shows, or "" between two rooms.
func _room_name(dungeon: Node) -> String:
	var room: Variant = dungeon.get(&"room")
	return String((room as Node).name) if is_instance_valid(room) else ""


func _signal_args(node: Object, signal_name: StringName) -> Array:
	for info in node.get_signal_list():
		if info["name"] == signal_name:
			var args: Array = []
			for arg: Dictionary in info["args"]:
				args.append([arg["name"], arg["type"]])
			return args
	return [null]


# Waits, a physics frame at a time, until done() is true or seconds have
# passed; says whether it came true.
func _wait_until(done: Callable, seconds: float) -> bool:
	var frames := int(seconds * Engine.physics_ticks_per_second)
	for i in frames:
		if done.call():
			return true
		await get_tree().physics_frame
	return done.call()


# Step 12: three levers, one gate --------------------------------------------

func test_s12_reach_scene() -> Variant:
	if not ResourceLoader.exists(REACH_SCENE):
		return "there is no scenes/reach.tscn"
	var reach := (load(REACH_SCENE) as PackedScene).instantiate()
	var area := reach as Area2D
	var shape := reach.get_node_or_null("Shape") as CollisionShape2D
	var circle := shape.shape as CircleShape2D if shape != null else null
	var err := ""
	if area == null or not reach.has_signal(&"used"):
		err = "the reach's root must be an Area2D with the script scripts/reach.gd, which declares signal used"
	elif area.collision_layer != 0 or area.collision_mask != 2:
		err = "the reach's Collision Layer must be empty and its Mask layer 2 only (adventurer)"
	elif circle == null or circle.radius != 14.0:
		err = "Reach > Shape must be a CircleShape2D with Radius 14"
	elif _signal_args(reach, &"used") != []:
		err = "the reach's signal is used, with no values"
	reach.free()
	return err


func test_s12_lever_scene() -> Variant:
	if not ResourceLoader.exists(LEVER_SCENE):
		return "there is no scenes/lever.tscn"
	var lever := (load(LEVER_SCENE) as PackedScene).instantiate()
	var body := lever as StaticBody2D
	var err := ""
	if body == null or not lever.has_signal(&"toggled") or not ("is_on" in lever):
		err = "the lever's root must be a StaticBody2D with the script scripts/lever.gd"
	elif body.collision_layer != 1 or body.collision_mask != 0:
		err = "the lever's Collision Layer must be 1 (walls) and its Mask empty"
	else:
		var sprite := lever.get_node_or_null("Sprite") as AnimatedSprite2D
		var shape := lever.get_node_or_null("Shape") as CollisionShape2D
		var rect := shape.shape as RectangleShape2D if shape != null else null
		var reach := lever.get_node_or_null("Reach") as Node2D
		var sound := lever.get_node_or_null("Sound") as AudioStreamPlayer2D
		if sprite == null or sprite.sprite_frames == null \
				or sprite.sprite_frames.resource_path != "res://assets/art/lever.tres" \
				or sprite.animation != &"off" or sprite.offset != Vector2(0, -16):
			err = "Lever > Sprite must be an AnimatedSprite2D showing lever.tres, Animation off, Offset (0, -16)"
		elif rect == null or rect.size != Vector2(12, 6) or shape.position != Vector2(0, -3):
			err = "Lever > Shape must be a RectangleShape2D of 12 x 6 at (0, -3), the lever's base"
		elif reach == null or reach.scene_file_path != REACH_SCENE or reach.position != Vector2(0, -3):
			err = "Lever needs an instance of reach.tscn named Reach at (0, -3)"
		elif sound == null or sound.stream == null \
				or sound.stream.resource_path != "res://assets/audio/sfx_lever.wav" or sound.bus != &"SFX":
			err = "Lever > Sound must be an AudioStreamPlayer2D playing sfx_lever.wav on the SFX bus"
		elif _signal_args(lever, &"toggled") != [["on", TYPE_BOOL]]:
			err = "the lever's signal must be toggled(on: bool)"
	lever.free()
	if err == "":
		err = _check_connections(LEVER_SCENE, ["Reach used > . _on_reach_used"])
	return err


func test_s12_gate_scene() -> Variant:
	if not ResourceLoader.exists(GATE_SCENE):
		return "there is no scenes/gate.tscn"
	var gate := (load(GATE_SCENE) as PackedScene).instantiate()
	var body := gate as StaticBody2D
	var err := ""
	if body == null or not ("levers" in gate) or not gate.has_method(&"_on_lever_toggled"):
		err = "the gate's root must be a StaticBody2D with the script scripts/gate.gd"
	elif body.collision_layer != 1 or body.collision_mask != 0:
		err = "the gate's Collision Layer must be 1 (walls) and its Mask empty"
	else:
		var sprite := gate.get_node_or_null("Sprite") as AnimatedSprite2D
		var shape := gate.get_node_or_null("Shape") as CollisionShape2D
		var rect := shape.shape as RectangleShape2D if shape != null else null
		var sound := gate.get_node_or_null("Sound") as AudioStreamPlayer2D
		if sprite == null or sprite.sprite_frames == null \
				or sprite.sprite_frames.resource_path != "res://assets/art/gate_n.tres" \
				or sprite.animation != &"closed" or sprite.offset != Vector2(0, -16):
			err = "Gate > Sprite must be an AnimatedSprite2D showing gate_n.tres, Animation closed, Offset (0, -16)"
		elif rect == null or rect.size != Vector2(32, 32) or shape.position != Vector2(0, -16):
			err = "Gate > Shape must be a RectangleShape2D of 32 x 32 at (0, -16), filling the arch"
		elif sound == null or sound.stream == null \
				or sound.stream.resource_path != "res://assets/audio/sfx_gate.wav" or sound.bus != &"SFX":
			err = "Gate > Sound must be an AudioStreamPlayer2D playing sfx_gate.wav on the SFX bus"
	gate.free()
	if err == "":
		err = _check_connections(GATE_SCENE, ["Sprite animation_finished > . _on_sprite_animation_finished"])
	return err


func test_s12_levers_room_has_levers_and_gate() -> Variant:
	var levers := (load(LEVERS_SCENE) as PackedScene).instantiate()
	var want := {"Lever1": Vector2(48, 104), "Lever2": Vector2(272, 104), "Lever3": Vector2(104, 176)}
	var err := ""
	for lever_name: String in want:
		var lever := levers.get_node_or_null(lever_name) as Node2D
		if lever == null or lever.scene_file_path != LEVER_SCENE or lever.position != want[lever_name]:
			err = "the levers room needs an instance of lever.tscn named %s at %s" % [lever_name, want[lever_name]]
			break
	var gate := levers.get_node_or_null("Gate") as Node2D
	if err == "" and (gate == null or gate.scene_file_path != GATE_SCENE or gate.position != Vector2(80, 48)):
		err = "the levers room needs an instance of gate.tscn named Gate at (80, 48), in the left archway"
	if err == "":
		levers.free()
		levers = (load(LEVERS_SCENE) as PackedScene).instantiate()
		add_child(levers)
		gate = levers.get_node("Gate") as Node2D
		var picked: Array = (gate.get(&"levers") as Array).map(func(n: Node) -> String: return String(n.name) if n else "")
		if picked != ["Lever1", "Lever2", "Lever3"]:
			err = "the gate's Levers must be Lever1, Lever2 and Lever3, in that order, not %s" % [picked]
	_close(levers)
	return err


# A Reach emits used for interact only while the adventurer stands in it.
func test_s12_reach_needs_the_adventurer() -> Variant:
	var dungeon := await _open_dungeon("levers", &"South")
	var lever := (dungeon.get(&"room") as Node).get_node("Lever3") as Node2D
	var reach := lever.get_node("Reach")
	var adventurer := dungeon.get_node("Adventurer") as Node2D
	var heard: Array[int] = []
	reach.connect(&"used", func() -> void: heard.append(1))
	adventurer.position = lever.position + Vector2(0, 40)
	await _wait_physics(3)
	await _press(&"interact")
	var far := heard.size()
	adventurer.position = lever.position + Vector2(-14, 2)
	await _wait_physics(3)
	await _press(&"interact")
	var near := heard.size() - far
	_close_dungeon(dungeon)
	if far != 0:
		return "interact 40 pixels from a lever used its Reach"
	if near != 1:
		return "interact beside a lever used its Reach %d times, not once" % near
	return ""


func test_s12_lever_toggles() -> Variant:
	var lever := (load(LEVER_SCENE) as PackedScene).instantiate()
	add_child(lever)
	var heard: Array[bool] = []
	lever.connect(&"toggled", func(on: bool) -> void: heard.append(on))
	var reach := lever.get_node("Reach")
	reach.emit_signal(&"used")
	var first: StringName = (lever.get_node("Sprite") as AnimatedSprite2D).animation
	var playing := (lever.get_node("Sound") as AudioStreamPlayer2D).playing
	reach.emit_signal(&"used")
	var second: StringName = (lever.get_node("Sprite") as AnimatedSprite2D).animation
	_close(lever)
	if heard != [true, false]:
		return "using a lever twice emitted %s, not toggled(true) then toggled(false)" % [heard]
	if [first, second] != [&"on", &"off"] or not playing:
		return "a lever used twice showed %s and %s, not on then off, with its sound" % [first, second]
	return ""


func test_s12_gate_binds_each_lever() -> Variant:
	var levers := (load(LEVERS_SCENE) as PackedScene).instantiate()
	add_child(levers)
	var gate := levers.get_node("Gate")
	var err := ""
	for i in 3:
		var lever := levers.get_node("Lever%d" % (i + 1))
		var bound: Array = []
		for connection: Dictionary in lever.get_signal_connection_list(&"toggled"):
			var callable: Callable = connection["callable"]
			if callable.get_object() == gate and callable.get_method() == &"_on_lever_toggled":
				bound.append(callable.get_bound_arguments())
		if bound != [[i]]:
			err = "Lever%d's toggled reaches the gate's _on_lever_toggled with the values %s bound, not [%d]: connect it with _on_lever_toggled.bind(i)" % [i + 1, bound, i]
			break
	_close(levers)
	return err


func test_s12_gate_needs_all_three() -> Variant:
	var dungeon := await _open_dungeon("levers", &"South")
	var room := dungeon.get(&"room") as Node
	var gate := room.get_node("Gate")
	var shape := gate.get_node("Shape") as CollisionShape2D
	var seen: Array = []
	for pull: int in [1, 2, 3, 2, 2]:
		room.get_node("Lever%d" % pull).get_node("Reach").emit_signal(&"used")
		await _wait_physics(2)
		seen.append([gate.get(&"is_open"), shape.disabled])
	await get_tree().create_timer(0.5).timeout
	var shown: StringName = (gate.get_node("Sprite") as AnimatedSprite2D).animation
	_close_dungeon(dungeon)
	var want := [[false, false], [false, false], [true, true], [false, false], [true, true]]
	if seen != want:
		return "pulling levers 1, 2, 3, 2, 2 left the gate [open, shape off] as %s, not %s" % [seen, want]
	if shown != &"open":
		return "half a second after it opened, the gate shows %s, not open" % shown
	return ""


func test_s12_through_the_gate() -> Variant:
	var dungeon := await _open_dungeon("levers", &"South")
	var room := dungeon.get(&"room") as Node
	var adventurer := dungeon.get_node("Adventurer") as Node2D
	adventurer.position = Vector2(80, 72)
	await _wait_physics(2)
	await _hold(&"move_up", 30)
	var shut_y := adventurer.position.y
	for i in 3:
		room.get_node("Lever%d" % (i + 1)).get_node("Reach").emit_signal(&"used")
	await _wait_physics(2)
	await _hold(&"move_up", 30)
	var open_y := adventurer.position.y
	_close_dungeon(dungeon)
	if shut_y < 53.0:
		return "with the gate down, the adventurer walked up to y %.1f, into the arch" % shut_y
	if open_y > 44.0:
		return "with the gate up, the adventurer got only to y %.1f, not into the arch" % open_y
	return ""


# Step 13: chests, pots and connect flags ------------------------------------

func test_s13_pot_scene() -> Variant:
	if not ResourceLoader.exists(POT_SCENE):
		return "there is no scenes/pot.tscn"
	var pot := (load(POT_SCENE) as PackedScene).instantiate()
	var body := pot as StaticBody2D
	var err := ""
	if body == null or not pot.has_signal(&"broken"):
		err = "the pot's root must be a StaticBody2D with the script scripts/pot.gd"
	elif body.collision_layer != 1 or body.collision_mask != 0:
		err = "the pot's Collision Layer must be 1 (walls) and its Mask empty"
	else:
		var sprite := pot.get_node_or_null("Sprite") as Sprite2D
		var shape := pot.get_node_or_null("Shape") as CollisionShape2D
		var base := shape.shape as RectangleShape2D if shape != null else null
		var bump := pot.get_node_or_null("Bump") as Area2D
		var bump_shape := pot.get_node_or_null("Bump/Shape") as CollisionShape2D
		var bump_rect := bump_shape.shape as RectangleShape2D if bump_shape != null else null
		var shards := pot.get_node_or_null("Shards") as AnimatedSprite2D
		var sound := pot.get_node_or_null("Sound") as AudioStreamPlayer2D
		if sprite == null or sprite.texture == null \
				or sprite.texture.resource_path != "res://assets/art/dungeon_props.png" \
				or sprite.hframes != 5 or sprite.frame != 0 or sprite.offset != Vector2(0, -12):
			err = "Pot > Sprite must be a Sprite2D showing dungeon_props.png, Hframes 5, Frame 0, Offset (0, -12)"
		elif base == null or base.size != Vector2(12, 6) or shape.position != Vector2(0, -3):
			err = "Pot > Shape must be a RectangleShape2D of 12 x 6 at (0, -3)"
		elif bump == null or bump.collision_layer != 0 or bump.collision_mask != 2 \
				or bump_rect == null or bump_rect.size != Vector2(16, 10) or bump_shape.position != Vector2(0, -3):
			err = "Pot needs an Area2D named Bump on Mask 2 only, with a Shape of 16 x 10 at (0, -3)"
		elif shards == null or shards.visible or shards.animation != &"shards" or shards.z_index != 1:
			err = "Pot > Shards must be a hidden AnimatedSprite2D showing dungeon_effects' shards, Z Index 1"
		elif sound == null or sound.stream == null \
				or sound.stream.resource_path != "res://assets/audio/sfx_pot.wav" or sound.bus != &"SFX":
			err = "Pot > Sound must be an AudioStreamPlayer2D playing sfx_pot.wav on the SFX bus"
		elif _signal_args(pot, &"broken") != [["at", TYPE_VECTOR2]]:
			err = "the pot's signal must be broken(at: Vector2)"
	pot.free()
	if err == "":
		err = _check_connections(POT_SCENE, ["Bump body_entered > . _on_bump_body_entered",
				"Shards animation_finished > . _on_shards_animation_finished"])
	return err


func test_s13_chest_has_a_lid() -> Variant:
	var chest := (load(CHEST_SCENE) as PackedScene).instantiate()
	var reach := chest.get_node_or_null("Reach") as Node2D
	var lid := chest.get_node_or_null("Lid") as AudioStreamPlayer2D
	var err := ""
	if not chest.has_signal(&"opened") or _signal_args(chest, &"opened") != []:
		err = "chest.gd must declare signal opened, with no values"
	elif reach == null or reach.scene_file_path != REACH_SCENE or reach.position != Vector2(0, -4):
		err = "Chest needs an instance of reach.tscn named Reach at (0, -4)"
	elif lid == null or lid.stream == null \
			or lid.stream.resource_path != "res://assets/audio/sfx_chest.wav" or lid.bus != &"SFX":
		err = "Chest > Lid must be an AudioStreamPlayer2D playing sfx_chest.wav on the SFX bus"
	chest.free()
	if err == "":
		# Step 14 replaces the Sprite's animation_finished connection with an
		# await, so only Reach's is checked here.
		err = _check_connections(CHEST_SCENE, ["Reach used > . _on_reach_used"])
	return err


func test_s13_chest_lid_goes_up_and_down() -> Variant:
	var chest := (load(CHEST_SCENE) as PackedScene).instantiate()
	add_child(chest)
	var opened: Array[int] = []
	chest.connect(&"opened", func() -> void: opened.append(1))
	var reach := chest.get_node("Reach")
	var states: Array = []
	for i in 3:
		reach.emit_signal(&"used")
		await get_tree().create_timer(0.3).timeout
		states.append([chest.get(&"is_open"), (chest.get_node("Sprite") as AnimatedSprite2D).animation])
	_close(chest)
	if states != [[true, &"open"], [false, &"closed"], [true, &"open"]]:
		return "a chest used three times went %s, not open, closed, open" % [states]
	if opened.size() != 2:
		return "a chest opened twice and shut once emitted opened %d times, not 2" % opened.size()
	return ""


func test_s13_hidden_chest_stays_shut() -> Variant:
	var chest := (load(CHEST_SCENE) as PackedScene).instantiate()
	chest.set(&"hidden_at_start", true)
	add_child(chest)
	chest.get_node("Reach").emit_signal(&"used")
	var opened: bool = chest.get(&"is_open")
	_close(chest)
	if opened:
		return "a chest still hidden opened when used"
	return ""


func test_s13_room_connects_with_flags() -> Variant:
	var store := (load(STORE_SCENE) as PackedScene).instantiate()
	add_child(store)
	var err := ""
	var chest := store.get_node("Chest")
	var flags := _flags_to(chest, &"opened", store, &"_on_chest_opened")
	if flags == -1:
		err = "the store's chest's opened isn't connected to the room's _on_chest_opened"
	elif not flags & CONNECT_ONE_SHOT:
		err = "the chest's opened must be connected with CONNECT_ONE_SHOT"
	for pot in store.find_children("*", "StaticBody2D"):
		if err != "" or not pot.has_signal(&"broken"):
			continue
		flags = _flags_to(pot, &"broken", store, &"_on_pot_broken")
		if flags == -1:
			err = "%s's broken isn't connected to the room's _on_pot_broken" % pot.name
		elif not flags & CONNECT_DEFERRED:
			err = "%s's broken must be connected with CONNECT_DEFERRED" % pot.name
	_close(store)
	return err


# The flags of the connection from a node's signal to a method of target, or
# -1 when there is none.
func _flags_to(source: Object, signal_name: StringName, target: Object, method: StringName) -> int:
	for connection: Dictionary in source.get_signal_connection_list(signal_name):
		var callable: Callable = connection["callable"]
		if callable.get_object() == target and callable.get_method() == method:
			return connection["flags"]
	return -1


func test_s13_chest_coins_come_out_once() -> Variant:
	var store := (load(STORE_SCENE) as PackedScene).instantiate()
	add_child(store)
	var before := store.find_children("*", "Area2D", false, false).filter(
			func(n: Node) -> bool: return n.has_signal(&"collected")).size()
	var chest := store.get_node("Chest")
	for i in 4:
		chest.get_node("Reach").emit_signal(&"used")
		await get_tree().create_timer(0.25).timeout
	# From step 14 the coins come out one by one, after a pause.
	await get_tree().create_timer(1.5).timeout
	var coins := store.find_children("*", "Area2D", false, false).filter(
			func(n: Node) -> bool: return n.has_signal(&"collected"))
	var at: Array = coins.map(func(c: Node2D) -> Vector2: return c.position)
	_close(store)
	if coins.size() - before != 5:
		return "a chest opened twice, shut twice, let out %d coins, not 5 the first time only" % (coins.size() - before)
	if at != [Vector2(136, 116), Vector2(148, 116), Vector2(160, 116), Vector2(172, 116), Vector2(184, 116)]:
		return "the chest's coins landed at %s, not in a row 20 pixels in front of it" % [at]
	return ""


func test_s13_pot_breaks_into_a_coin() -> Variant:
	var error_log := ErrorLog.new()
	OS.add_logger(error_log)
	var dungeon := await _open_dungeon("store", &"South")
	var room := dungeon.get(&"room") as Node
	var pot := room.get_node("Pots/Pot4") as Node2D
	var at := pot.position
	var adventurer := dungeon.get_node("Adventurer") as Node2D
	var heard: Array = []
	pot.connect(&"broken", func(where: Vector2) -> void: heard.append(where))
	adventurer.position = at + Vector2(24, 0)
	await _wait_physics(2)
	# Walk left only until the pot breaks, so the coin is still there to count.
	Input.action_press(&"move_left")
	await _wait_until(func() -> bool: return not heard.is_empty(), 1.0)
	Input.action_release(&"move_left")
	await get_tree().create_timer(0.4).timeout
	var pot_heard := is_instance_valid(pot)
	await get_tree().create_timer(0.4).timeout
	var pot_gone := not is_instance_valid(pot)
	var coins := room.get_children().filter(func(n: Node) -> bool:
			return n.has_signal(&"collected") and (n as Node2D).position == at)
	var taken: Array[int] = []
	if coins.size() == 1:
		coins[0].connect(&"collected", func(_v: int) -> void: taken.append(1))
		await _hold(&"move_left", 20)
	OS.remove_logger(error_log)
	_close_dungeon(dungeon)
	if not error_log.errors.is_empty():
		return "breaking a pot logged %s: connect broken with CONNECT_DEFERRED" % [error_log.errors]
	if heard != [at]:
		return "walking into a pot at %s, it emitted broken %s" % [at, heard]
	if not pot_heard:
		return "a broken pot was gone before its crack (0.52 s) had played: free it %.1f s after it breaks" % 0.6
	if not pot_gone:
		return "a broken pot was still there after its crack had played"
	if coins.size() != 1:
		return "a broken pot at %s left %d coins there, not 1" % [at, coins.size()]
	if taken.is_empty():
		return "walking on over the broken pot didn't take its coin"
	return ""


# A pot broken just before the pause is still there when the game goes on:
# its timer stops with the pause, as its crack's sound does.
func test_s13_a_broken_pot_waits_out_the_pause() -> Variant:
	var dungeon := await _open_dungeon("store", &"South")
	var room := dungeon.get(&"room") as Node
	var pot := room.get_node("Pots/Pot4") as Node2D
	var adventurer := dungeon.get_node("Adventurer") as Node2D
	var heard: Array = []
	pot.connect(&"broken", func(where: Vector2) -> void: heard.append(where))
	adventurer.position = pot.position + Vector2(24, 0)
	await _wait_physics(2)
	Input.action_press(&"move_left")
	await _wait_until(func() -> bool: return not heard.is_empty(), 1.0)
	Input.action_release(&"move_left")
	get_tree().paused = true
	await get_tree().create_timer(1.0).timeout
	var kept := is_instance_valid(pot)
	get_tree().paused = false
	await get_tree().create_timer(0.8).timeout
	var gone := not is_instance_valid(pot)
	_close_dungeon(dungeon)
	if heard.is_empty():
		return "walking into Pot4 didn't break it"
	if not kept:
		return "a pot broken just before the pause was freed during it: create_timer(GONE_AFTER, false) stops with the pause"
	return "" if gone else "after the pause, the broken pot should still go once its time is up"


func test_s13_store_room() -> Variant:
	if not ResourceLoader.exists(STORE_SCENE):
		return "there is no scenes/rooms/store.tscn"
	var store := (load(STORE_SCENE) as PackedScene).instantiate() as Node2D
	var err := ""
	if store.name != "Store" or not store.has_signal(&"exit_requested") or not store.y_sort_enabled:
		err = "store.tscn's root must be a Node2D named Store with room.gd and Y Sort Enabled"
	else:
		for gone in ["Coins", "Door", "Switch", "Entries/Start", "Entries/North", "Doorways/North"]:
			if store.has_node(gone):
				err = "Store still has the hall's %s" % gone
				break
	if err == "":
		var walls := store.get_node("Walls") as TileMapLayer
		var floor_layer := store.get_node("Floor") as TileMapLayer
		var cells := [
			[walls, Vector2i(9, 1), Vector2i(1, 3)], [walls, Vector2i(10, 1), Vector2i(1, 3)],
			[walls, Vector2i(9, 2), Vector2i(1, 4)], [walls, Vector2i(10, 2), Vector2i(1, 4)],
			[walls, Vector2i(3, 13), Vector2i(2, 0)], [walls, Vector2i(6, 13), Vector2i(0, 0)],
			[walls, Vector2i(4, 13), Vector2i(-1, -1)], [walls, Vector2i(5, 13), Vector2i(-1, -1)],
			[floor_layer, Vector2i(4, 13), Vector2i(3, 1)], [floor_layer, Vector2i(5, 13), Vector2i(3, 1)],
			[floor_layer, Vector2i(12, 6), Vector2i(1, 1)],
		]
		for entry: Array in cells:
			var layer: TileMapLayer = entry[0]
			if layer.get_cell_atlas_coords(entry[1]) != entry[2]:
				err = "Store > %s at cell %s shows the sheet's tile %s, not %s" % [
						layer.name, entry[1], layer.get_cell_atlas_coords(entry[1]), entry[2]]
				break
	if err == "":
		var chest := store.get_node_or_null("Chest") as Node2D
		var south := store.get_node_or_null("Entries/South") as Node2D
		var doorway := store.get_node_or_null("Doorways/South") as Node2D
		if chest == null or chest.position != Vector2(160, 96) or chest.get(&"hidden_at_start"):
			err = "Store needs its Chest at (160, 96), not hidden at start"
		elif store.get(&"coin_reward") != null:
			err = "Store's Coin Reward must be empty"
		elif south == null or south.position != Vector2(80, 196):
			err = "Store needs an Entries marker South at (80, 196)"
		elif doorway == null or doorway.position != Vector2(80, 218) \
				or doorway.get(&"to_room") != "levers" or doorway.get(&"to_entry") != &"NorthWest":
			err = "Store needs Doorways/South at (80, 218), leading to levers, NorthWest"
	if err == "":
		var want := {"Pot1": Vector2(232, 72), "Pot2": Vector2(256, 72), "Pot3": Vector2(280, 72), "Pot4": Vector2(40, 184)}
		var pots := store.get_node_or_null("Pots") as Node2D
		if pots == null or not pots.y_sort_enabled:
			err = "Store needs a Node2D named Pots with Y Sort Enabled"
		else:
			for pot_name: String in want:
				var pot := pots.get_node_or_null(pot_name) as Node2D
				if pot == null or pot.scene_file_path != POT_SCENE or pot.position != want[pot_name]:
					err = "Store > Pots needs an instance of pot.tscn named %s at %s" % [pot_name, want[pot_name]]
					break
	store.free()
	return err


func test_s13_levers_leads_to_the_store() -> Variant:
	var levers := (load(LEVERS_SCENE) as PackedScene).instantiate()
	var marker := levers.get_node_or_null("Entries/NorthWest") as Node2D
	var doorway := levers.get_node_or_null("Doorways/NorthWest") as Node2D
	var err := ""
	if marker == null or marker.position != Vector2(80, 72):
		err = "the levers room needs an Entries marker NorthWest at (80, 72), below the gate"
	elif doorway == null or doorway.position != Vector2(80, 24) \
			or doorway.get(&"to_room") != "store" or doorway.get(&"to_entry") != &"South":
		err = "the levers room needs Doorways/NorthWest at (80, 24), behind the gate, leading to store, South"
	levers.free()
	return err


func test_s13_through_the_gate_to_the_store() -> Variant:
	var dungeon := await _open_dungeon("levers", &"NorthWest")
	var room := dungeon.get(&"room") as Node
	for i in 3:
		room.get_node("Lever%d" % (i + 1)).get_node("Reach").emit_signal(&"used")
	await _wait_physics(2)
	Input.action_press(&"move_up")
	await _wait_until(func() -> bool: return _room_name(dungeon) == "Store", 3.0)
	Input.action_release(&"move_up")
	var room_name := _room_name(dungeon)
	var at := (dungeon.get_node("Adventurer") as Node2D).position
	_close_dungeon(dungeon)
	if room_name != "Store":
		return "walking up through the raised gate led to %s, not the store" % room_name
	if at.distance_to(Vector2(80, 196)) > 4.0:
		return "the adventurer came into the store at %s, not its South entry (80, 196)" % at
	return ""


# Step 14: await -------------------------------------------------------------

func test_s14_chest_awaits_its_lid() -> Variant:
	var state := (load(CHEST_SCENE) as PackedScene).get_state()
	for i in state.get_connection_count():
		if state.get_connection_source(i) == ^"Sprite":
			return "chest.tscn still connects the Sprite's %s: disconnect it, the await replaces it" % \
					state.get_connection_signal(i)
	var chest := (load(CHEST_SCENE) as PackedScene).instantiate()
	add_child(chest)
	var has_old := chest.has_method(&"_on_sprite_animation_finished")
	var opened_at: Array[int] = []
	chest.connect(&"opened", func() -> void: opened_at.append(Engine.get_process_frames()))
	var start := Engine.get_process_frames()
	chest.get_node("Reach").emit_signal(&"used")
	var at_once := opened_at.size()
	await get_tree().create_timer(0.4).timeout
	var shown := (chest.get_node("Sprite") as AnimatedSprite2D).animation
	_close(chest)
	if has_old:
		return "chest.gd still has _on_sprite_animation_finished: the await in _on_reach_used replaces it"
	if at_once != 0:
		return "the chest emitted opened as soon as it was used, before its lid had moved"
	if opened_at.size() != 1:
		return "a chest opened once emitted opened %d times" % opened_at.size()
	if opened_at[0] - start < 8:
		return "opened came %d frames after the chest was used, before the lid's 0.16 s animation had played" % [
				opened_at[0] - start]
	if shown != &"open":
		return "after its lid went up the chest shows %s, not open" % shown
	return ""


func test_s14_chest_ignores_use_while_moving() -> Variant:
	var chest := (load(CHEST_SCENE) as PackedScene).instantiate()
	add_child(chest)
	var opened: Array[int] = []
	chest.connect(&"opened", func() -> void: opened.append(1))
	var reach := chest.get_node("Reach")
	reach.emit_signal(&"used")
	await get_tree().process_frame
	await get_tree().process_frame
	reach.emit_signal(&"used")
	await get_tree().create_timer(0.4).timeout
	var is_open: bool = chest.get(&"is_open")
	var shown := (chest.get_node("Sprite") as AnimatedSprite2D).animation
	_close(chest)
	if not is_open or shown != &"open" or opened.size() != 1:
		return "a chest used again while its lid was going up ended %s (%s, opened %d times): ignore use while the lid moves" % [
				"open" if is_open else "shut", shown, opened.size()]
	return ""


func test_s14_coins_hop_out_one_by_one() -> Variant:
	var store := (load(STORE_SCENE) as PackedScene).instantiate()
	add_child(store)
	var chest := store.get_node("Chest") as Node2D
	var before := _coins_in(store).size()
	chest.get_node("Reach").emit_signal(&"used")
	var counts: Array[int] = []
	var first_seen := Vector2.INF
	for i in 120:
		await get_tree().physics_frame
		var coins := _coins_in(store)
		counts.append(coins.size() - before)
		if first_seen == Vector2.INF and coins.size() - before == 1:
			first_seen = (coins.back() as Node2D).position
	var at: Array = _coins_in(store).map(func(c: Node2D) -> Vector2: return c.position)
	_close(store)
	var rises: Array[int] = []
	var last := 0
	for i in counts.size():
		if counts[i] - last > 1:
			return "%d coins came out of the chest in one frame: await a timer between them" % (counts[i] - last)
		if counts[i] > last:
			rises.append(i)
		last = counts[i]
	if rises.size() != 5:
		return "the chest let out %d coins in two seconds, not 5" % rises.size()
	if rises[0] < 24:
		return "the first coin came out %d frames after the chest was used: wait for the lid, then %.1f s" % [
				rises[0], 0.3]
	for i in range(1, rises.size()):
		if rises[i] - rises[i - 1] < 5:
			return "coins %d and %d came out %d frames apart, not about 0.12 s" % [i, i + 1, rises[i] - rises[i - 1]]
	if first_seen.distance_to(Vector2(136, 116)) < 4.0:
		return "the first coin appeared on its spot: it should hop there from the chest"
	if at.slice(at.size() - 5) != [Vector2(136, 116), Vector2(148, 116), Vector2(160, 116), Vector2(172, 116), Vector2(184, 116)]:
		return "the chest's coins came to rest at %s, not in a row 20 pixels in front of it" % [at]
	return ""


func test_s14_coins_wait_while_paused() -> Variant:
	var store := (load(STORE_SCENE) as PackedScene).instantiate()
	add_child(store)
	store.get_node("Chest/Reach").emit_signal(&"used")
	await _wait_until(func() -> bool: return _coins_in(store).size() >= 1, 2.0)
	get_tree().paused = true
	var during := _coins_in(store).size()
	await get_tree().create_timer(0.6).timeout
	var after_pause := _coins_in(store).size()
	get_tree().paused = false
	await get_tree().create_timer(1.0).timeout
	var done := _coins_in(store).size()
	_close(store)
	if after_pause != during:
		return "coins kept coming out while the game was paused (%d, then %d): make the timers with create_timer(seconds, false)" % [
				during, after_pause]
	if done != 5:
		return "after the pause the chest had let out %d coins, not 5" % done
	return ""


func test_s14_leaving_during_the_coins() -> Variant:
	var error_log := ErrorLog.new()
	OS.add_logger(error_log)
	var dungeon := await _open_dungeon("store", &"South")
	var room := dungeon.get(&"room") as Node
	room.get_node("Chest/Reach").emit_signal(&"used")
	await _wait_until(func() -> bool: return _coins_in(room).size() >= 2, 2.0)
	room.emit_signal(&"exit_requested", "levers", &"NorthWest")
	await get_tree().create_timer(1.5).timeout
	var room_name := _room_name(dungeon)
	var strays := dungeon.find_children("*", "Area2D", true, false).filter(
			func(n: Node) -> bool: return n.has_signal(&"collected")).size()
	OS.remove_logger(error_log)
	_close_dungeon(dungeon)
	if room_name != "Levers":
		return "leaving the store during the coins led to %s, not the levers room" % room_name
	if strays != 0:
		return "%d coins turned up in the dungeon after the store was gone" % strays
	if not error_log.errors.is_empty():
		return "leaving the store during the coins logged %s" % [error_log.errors]
	return ""


# The coins that are children of a room.
func _coins_in(room: Node) -> Array:
	return room.get_children().filter(func(n: Node) -> bool: return n.has_signal(&"collected"))


# Step 15: slimes, a sword, and a room cleared --------------------------------

func test_s15_layer_names() -> Variant:
	for at: Array in [[3, "slimes"], [4, "hurtboxes"]]:
		var setting := "layer_names/2d_physics/layer_%d" % at[0]
		if ProjectSettings.get_setting(setting, "") != at[1]:
			return "Project Settings > Layer Names > 2D Physics: Layer %d must be named %s" % [at[0], at[1]]
	return ""


func test_s15_hurtbox() -> Variant:
	if not ResourceLoader.exists("res://scripts/hurtbox.gd"):
		return "there is no scripts/hurtbox.gd"
	var box := Area2D.new()
	box.set_script(load("res://scripts/hurtbox.gd"))
	var args := _signal_args(box, &"hit")
	var heard: Array = []
	if box.has_signal(&"hit"):
		box.connect(&"hit", func(damage: int) -> void: heard.append(damage))
	if box.has_method(&"take_hit"):
		box.call(&"take_hit", 3)
	box.free()
	if args != [["damage", TYPE_INT]]:
		return "hurtbox.gd must declare signal hit(damage: int)"
	if heard != [3]:
		return "take_hit(3) must emit hit with 3, not %s" % [heard]
	return ""


func test_s15_adventurer_has_a_sword() -> Variant:
	var adventurer := (load(ADVENTURER_SCENE) as PackedScene).instantiate()
	var box := adventurer.get_node_or_null("SwingBox") as Area2D
	var shape := adventurer.get_node_or_null("SwingBox/Shape") as CollisionShape2D
	var circle := shape.shape as CircleShape2D if shape != null else null
	var sound := adventurer.get_node_or_null("SwingSound") as AudioStreamPlayer2D
	var err := ""
	if box == null or box.collision_layer != 0 or box.collision_mask != 8 or box.monitoring:
		err = "Adventurer needs an Area2D named SwingBox with no Layer, Mask 4 (hurtboxes) only, and Monitoring off"
	elif circle == null or circle.radius != 10.0:
		err = "SwingBox > Shape must be a CircleShape2D of Radius 10"
	elif sound == null or sound.stream == null \
			or sound.stream.resource_path != "res://assets/audio/sfx_swing.wav" or sound.bus != &"SFX":
		err = "Adventurer > SwingSound must be an AudioStreamPlayer2D playing sfx_swing.wav on the SFX bus"
	adventurer.free()
	if err == "":
		err = _check_connections(ADVENTURER_SCENE, ["SwingBox area_entered > . _on_swing_box_area_entered"])
	return err


func test_s15_slime_scene() -> Variant:
	if not ResourceLoader.exists(SLIME_SCENE):
		return "there is no scenes/slime.tscn"
	var slime := (load(SLIME_SCENE) as PackedScene).instantiate()
	var body := slime as CharacterBody2D
	var err := ""
	if body == null or not slime.has_signal(&"died"):
		err = "the slime's root must be a CharacterBody2D with the script scripts/slime.gd"
	elif body.collision_layer != 4 or body.collision_mask != 1 or body.motion_mode != CharacterBody2D.MOTION_MODE_FLOATING:
		err = "the slime must be on Layer 3 (slimes) with Mask 1 (walls), Motion Mode Floating"
	else:
		var shadow := slime.get_node_or_null("Shadow") as Sprite2D
		var sprite := slime.get_node_or_null("Sprite") as AnimatedSprite2D
		var shape := slime.get_node_or_null("Shape") as CollisionShape2D
		var base := shape.shape as RectangleShape2D if shape != null else null
		var hurtbox := slime.get_node_or_null("Hurtbox") as Area2D
		var hurt_shape := slime.get_node_or_null("Hurtbox/Shape") as CollisionShape2D
		var body_circle := hurt_shape.shape as CircleShape2D if hurt_shape != null else null
		var timer := slime.get_node_or_null("HopTimer") as Timer
		if shadow == null or shadow.hframes != 4 or shadow.frame != 2:
			err = "Slime > Shadow must show dungeon_shadows.png, Hframes 4, Frame 2"
		elif sprite == null or sprite.sprite_frames == null \
				or sprite.sprite_frames.resource_path != "res://assets/art/dungeon_slime.tres" \
				or sprite.autoplay != "idle" or sprite.offset != Vector2(0, -12):
			err = "Slime > Sprite must play dungeon_slime.tres's idle on load, Offset (0, -12)"
		elif base == null or base.size != Vector2(14, 6) or shape.position != Vector2(0, -3):
			err = "Slime > Shape must be a RectangleShape2D of 14 x 6 at (0, -3)"
		elif hurtbox == null or not hurtbox.has_method(&"take_hit") \
				or hurtbox.collision_layer != 8 or hurtbox.collision_mask != 0:
			err = "Slime needs an Area2D named Hurtbox with hurtbox.gd, on Layer 4 (hurtboxes) with no Mask"
		elif body_circle == null or body_circle.radius != 8.0 or hurt_shape.position != Vector2(0, -7):
			err = "Slime > Hurtbox > Shape must be a CircleShape2D of Radius 8 at (0, -7)"
		elif timer == null or timer.wait_time != 1.2 or not timer.autostart or timer.one_shot:
			err = "Slime needs a Timer named HopTimer: Wait Time 1.2, Autostart on, One Shot off"
		else:
			for sound: Array in [["HopSound", "sfx_slime_hop"], ["HitSound", "sfx_slime_hit"], ["PopSound", "sfx_slime_pop"]]:
				var player := slime.get_node_or_null(String(sound[0])) as AudioStreamPlayer2D
				if player == null or player.stream == null or player.bus != &"SFX" \
						or player.stream.resource_path != "res://assets/audio/%s.wav" % sound[1]:
					err = "Slime > %s must be an AudioStreamPlayer2D playing %s.wav on the SFX bus" % sound
					break
	if err == "" and slime.get(&"health") != 2:
		err = "a slime's health must start at 2"
	slime.free()
	if err == "":
		err = _check_connections(SLIME_SCENE, ["HopTimer timeout > . _on_hop_timer_timeout",
				"Hurtbox hit > . _on_hurtbox_hit", "Sprite animation_finished > . _on_sprite_animation_finished"])
	return err


func test_s15_torch() -> Variant:
	if not ResourceLoader.exists(TORCH_SCENE):
		return "there is no scenes/torch.tscn"
	var torch := (load(TORCH_SCENE) as PackedScene).instantiate() as AnimatedSprite2D
	if torch == null or not torch.has_method(&"light"):
		if torch != null:
			torch.free()
		return "the torch's root must be an AnimatedSprite2D with the script scripts/torch.gd"
	add_child(torch)
	var err := ""
	if torch.sprite_frames == null or torch.sprite_frames.resource_path != "res://assets/art/torch.tres" \
			or torch.animation != &"unlit" or torch.offset != Vector2(0, -16):
		err = "the torch must show torch.tres's unlit, Offset (0, -16)"
	else:
		torch.call(&"light")
		if torch.animation != &"lit" or not torch.is_playing():
			err = "light() must play the torch's lit animation"
	_close(torch)
	return err


func test_s15_slime_hops() -> Variant:
	var slime := (load(SLIME_SCENE) as PackedScene).instantiate() as Node2D
	slime.position = Vector2(100, 100)
	add_child(slime)
	await _wait_physics(2)
	(slime.get_node("HopTimer") as Timer).timeout.emit()
	var hopping := (slime.get_node("Sprite") as AnimatedSprite2D).animation
	await get_tree().create_timer(0.6).timeout
	var moved := slime.position.distance_to(Vector2(100, 100))
	var next := (slime.get_node("HopTimer") as Timer).wait_time
	_close(slime)
	if hopping != &"hop":
		return "on HopTimer's timeout the slime shows %s, not hop" % hopping
	if moved < 10.0 or moved > 16.0:
		return "a hop moved the slime %.1f px, not about 13 (45 px a second for 0.3 s)" % moved
	if next < 0.8 or next > 1.6:
		return "the slime's next hop is in %.2f s, not between 0.8 and 1.6" % next
	return ""


func test_s15_swing_hits_in_front_only() -> Variant:
	var dungeon := await _open_dungeon("den", &"West")
	var room := dungeon.get(&"room") as Node
	_hold_slimes(room)
	var slime := room.get_node("Slimes/Slime1") as Node2D
	var adventurer := dungeon.get_node("Adventurer") as Node2D
	adventurer.position = slime.position + Vector2(0, -16)
	await _wait_physics(2)
	adventurer.set(&"facing", "up")
	await _swing_sword()
	var after_away: int = slime.get(&"health")
	adventurer.set(&"facing", "down")
	await _swing_sword()
	var after_toward: int = slime.get(&"health")
	var shown := (slime.get_node("Sprite") as AnimatedSprite2D).animation
	_close_dungeon(dungeon)
	if after_away != 2:
		return "a swing facing away from a slime hit it (health %d)" % after_away
	if after_toward != 1:
		return "a swing at a slime just below left it at health %d, not 1" % after_toward
	if shown != &"hurt" and shown != &"idle":
		return "a slime hit once shows %s, not hurt" % shown
	return ""


func test_s15_slime_pops_on_its_second_hit() -> Variant:
	var slime := (load(SLIME_SCENE) as PackedScene).instantiate() as Node2D
	add_child(slime)
	var died: Array[int] = []
	slime.connect(&"died", func() -> void: died.append(1))
	var hurtbox := slime.get_node("Hurtbox")
	hurtbox.call(&"take_hit", 1)
	var after_one := died.size()
	await _wait_physics(2)
	hurtbox.call(&"take_hit", 1)
	await _wait_physics(2)
	var popping := (slime.get_node("Sprite") as AnimatedSprite2D).animation
	var still_there := is_instance_valid(slime)
	await get_tree().create_timer(0.6).timeout
	var gone := not is_instance_valid(slime)
	if not gone:
		_close(slime)
	if after_one != 0:
		return "a slime emitted died after one hit; it takes two"
	if died.size() != 1:
		return "a slime hit twice emitted died %d times, not once" % died.size()
	if popping != &"pop" or not still_there:
		return "a slime hit twice must play pop before it goes (it showed %s)" % popping
	if not gone:
		return "a popped slime was still there 0.6 s later"
	return ""


func test_s15_room_cleared_once() -> Variant:
	var den := (load(DEN_SCENE) as PackedScene).instantiate()
	add_child(den)
	_hold_slimes(den)
	var cleared: Array[int] = []
	den.connect(&"cleared", func() -> void: cleared.append(1))
	var slimes := den.get_node("Slimes").get_children()
	var before_last := 0
	for i in slimes.size():
		if i == slimes.size() - 1:
			before_last = cleared.size()
		for hit in 2:
			slimes[i].get_node("Hurtbox").call(&"take_hit", 1)
			await _wait_physics(2)
	await get_tree().create_timer(0.3).timeout
	var door_open: bool = den.get_node("Door").get(&"is_open")
	var torches: Array = [den.get_node("Torch1").animation, den.get_node("Torch2").animation]
	var sound_on := (den.get_node("ClearSound") as AudioStreamPlayer).playing
	_close(den)
	if slimes.size() != 4:
		return "the den has %d slimes, not 4" % slimes.size()
	if before_last != 0:
		return "the den emitted cleared before its last slime died"
	if cleared.size() != 1:
		return "the den emitted cleared %d times when its four slimes died, not once" % cleared.size()
	if not door_open:
		return "the den's door didn't open when the room was cleared: connect cleared to Door's open"
	if torches != [&"lit", &"lit"]:
		return "the den's torches show %s when the room is cleared, not lit: connect cleared to each light" % [torches]
	if not sound_on:
		return "ClearSound didn't play when the room was cleared: connect cleared to its play"
	return ""


# Until step 19 the den leads nowhere north: the hall's north entry and
# doorway are gone from the copy. Step 19 adds the den's own, to the crossing.
func test_s15_s18_den_has_no_way_north() -> Variant:
	var den := (load(DEN_SCENE) as PackedScene).instantiate()
	var left := ""
	for gone in ["Entries/North", "Doorways/North"]:
		if den.has_node(gone):
			left = gone
	den.free()
	if left != "":
		return "Den still has the hall's %s: delete it" % left
	return ""


func test_s15_den_room() -> Variant:
	if not ResourceLoader.exists(DEN_SCENE):
		return "there is no scenes/rooms/den.tscn"
	var den := (load(DEN_SCENE) as PackedScene).instantiate() as Node2D
	var err := ""
	if den.name != "Den" or not den.has_signal(&"cleared") or not den.y_sort_enabled:
		err = "den.tscn's root must be a Node2D named Den with room.gd and Y Sort Enabled"
	else:
		for gone in ["Coins", "Chest", "Switch", "Entries/Start"]:
			if den.has_node(gone):
				err = "Den still has the hall's %s" % gone
				break
	if err == "":
		var walls := den.get_node("Walls") as TileMapLayer
		var floor_layer := den.get_node("Floor") as TileMapLayer
		var cells := [
			[walls, Vector2i(0, 6), Vector2i(2, 2)], [walls, Vector2i(0, 9), Vector2i(2, 0)],
			[walls, Vector2i(0, 7), Vector2i(-1, -1)], [walls, Vector2i(0, 8), Vector2i(-1, -1)],
			[floor_layer, Vector2i(0, 7), Vector2i(1, 0)], [floor_layer, Vector2i(1, 7), Vector2i(1, 0)],
			[floor_layer, Vector2i(0, 8), Vector2i(1, 0)], [floor_layer, Vector2i(1, 8), Vector2i(1, 0)],
		]
		for entry: Array in cells:
			var layer: TileMapLayer = entry[0]
			if layer.get_cell_atlas_coords(entry[1]) != entry[2]:
				err = "Den > %s at cell %s shows the sheet's tile %s, not %s" % [
						layer.name, entry[1], layer.get_cell_atlas_coords(entry[1]), entry[2]]
				break
	if err == "":
		var west := den.get_node_or_null("Entries/West") as Node2D
		var doorway := den.get_node_or_null("Doorways/West") as Node2D
		var door := den.get_node_or_null("Door") as Node2D
		if den.get(&"coin_reward") != null:
			err = "Den's Coin Reward must be empty"
		elif west == null or west.position != Vector2(24, 128):
			err = "Den needs an Entries marker West at (24, 128)"
		elif doorway == null or doorway.position != Vector2(8, 128) or not is_equal_approx(doorway.rotation_degrees, 90.0) \
				or doorway.get(&"to_room") != "store" or doorway.get(&"to_entry") != &"East":
			err = "Den needs Doorways/West at (8, 128), Rotation 90, leading to store, East"
		elif door == null or door.position != Vector2(160, 48):
			err = "Den keeps the hall's Door at (160, 48)"
	if err == "":
		var want := {"Slimes/Slime1": Vector2(96, 96), "Slimes/Slime2": Vector2(232, 96),
				"Slimes/Slime3": Vector2(112, 168), "Slimes/Slime4": Vector2(224, 168),
				"Torch1": Vector2(128, 48), "Torch2": Vector2(192, 48)}
		var slimes := den.get_node_or_null("Slimes") as Node2D
		if slimes == null or not slimes.y_sort_enabled:
			err = "Den needs a Node2D named Slimes with Y Sort Enabled"
		for path: String in want:
			var node := den.get_node_or_null(path) as Node2D
			var scene := SLIME_SCENE if path.begins_with("Slimes") else TORCH_SCENE
			if err == "" and (node == null or node.scene_file_path != scene or node.position != want[path]):
				err = "Den needs %s, an instance of %s, at %s" % [path, scene.get_file(), want[path]]
		var sound := den.get_node_or_null("ClearSound") as AudioStreamPlayer
		if err == "" and (sound == null or sound.stream == null or sound.bus != &"SFX" \
				or sound.stream.resource_path != "res://assets/audio/sfx_clear.wav"):
			err = "Den needs an AudioStreamPlayer named ClearSound playing sfx_clear.wav on the SFX bus"
	den.free()
	if err == "":
		err = _check_connections(DEN_SCENE, [". cleared > Door open", ". cleared > ClearSound play"])
	return err


# Until step 22 turns them into a group call, the den's torches are lit by
# editor connections.
func test_s15_s21_den_lights_torches_in_the_editor() -> Variant:
	return _check_connections(DEN_SCENE, [". cleared > Torch1 light", ". cleared > Torch2 light"])


func test_s15_store_opens_east() -> Variant:
	var store := (load(STORE_SCENE) as PackedScene).instantiate()
	var walls := store.get_node("Walls") as TileMapLayer
	var floor_layer := store.get_node("Floor") as TileMapLayer
	var err := ""
	var cells := [
		[walls, Vector2i(19, 6), Vector2i(0, 2)], [walls, Vector2i(19, 9), Vector2i(0, 0)],
		[walls, Vector2i(19, 7), Vector2i(-1, -1)], [walls, Vector2i(19, 8), Vector2i(-1, -1)],
		[floor_layer, Vector2i(19, 7), Vector2i(1, 0)], [floor_layer, Vector2i(19, 8), Vector2i(1, 0)],
	]
	for entry: Array in cells:
		var layer: TileMapLayer = entry[0]
		if layer.get_cell_atlas_coords(entry[1]) != entry[2]:
			err = "Store > %s at cell %s shows the sheet's tile %s, not %s" % [
					layer.name, entry[1], layer.get_cell_atlas_coords(entry[1]), entry[2]]
			break
	var east := store.get_node_or_null("Entries/East") as Node2D
	var doorway := store.get_node_or_null("Doorways/East") as Node2D
	if err != "":
		pass
	elif east == null or east.position != Vector2(296, 128):
		err = "Store needs an Entries marker East at (296, 128)"
	elif doorway == null or doorway.position != Vector2(312, 128) or not is_equal_approx(doorway.rotation_degrees, 90.0) \
			or doorway.get(&"to_room") != "den" or doorway.get(&"to_entry") != &"West":
		err = "Store needs Doorways/East at (312, 128), Rotation 90, leading to den, West"
	store.free()
	return err


func test_s15_walk_east_into_the_den() -> Variant:
	var dungeon := await _open_dungeon("store", &"East")
	Input.action_press(&"move_right")
	await _wait_until(func() -> bool: return _room_name(dungeon) == "Den", 3.0)
	Input.action_release(&"move_right")
	await get_tree().create_timer(0.4).timeout
	var room_name := _room_name(dungeon)
	var at := (dungeon.get_node("Adventurer") as Node2D).position
	_close_dungeon(dungeon)
	if room_name != "Den":
		return "walking east out of the store led to %s, not the den" % room_name
	if at.distance_to(Vector2(24, 128)) > 4.0:
		return "the adventurer came into the den at %s, not its West entry (24, 128)" % at
	return ""


# Step 16: health and hearts -------------------------------------------------

func test_s16_layer_name() -> Variant:
	if ProjectSettings.get_setting("layer_names/2d_physics/layer_5", "") != "adventurer_hurtbox":
		return "Project Settings > Layer Names > 2D Physics: Layer 5 must be named adventurer_hurtbox"
	return ""


func test_s16_adventurer_has_a_hurtbox() -> Variant:
	var adventurer := (load(ADVENTURER_SCENE) as PackedScene).instantiate()
	var box := adventurer.get_node_or_null("Hurtbox") as Area2D
	var shape := adventurer.get_node_or_null("Hurtbox/Shape") as CollisionShape2D
	var rect := shape.shape as RectangleShape2D if shape != null else null
	var sound := adventurer.get_node_or_null("HurtSound") as AudioStreamPlayer2D
	var err := ""
	if _signal_args(adventurer, &"health_changed") != [["health", TYPE_INT], ["most", TYPE_INT]]:
		err = "adventurer.gd must declare signal health_changed(health: int, most: int)"
	elif not adventurer.has_signal(&"died") or not _signal_args(adventurer, &"died").is_empty():
		err = "adventurer.gd must declare signal died, with no values"
	elif box == null or not box.has_method(&"take_hit") or box.collision_layer != 16 or box.collision_mask != 0:
		err = "Adventurer needs an Area2D named Hurtbox with hurtbox.gd, on Layer 5 (adventurer_hurtbox) with no Mask"
	elif rect == null or rect.size != Vector2(10, 8) or shape.position != Vector2(0, -4):
		err = "Adventurer > Hurtbox > Shape must be a RectangleShape2D of 10 x 8 at (0, -4)"
	elif sound == null or sound.stream == null or sound.bus != &"SFX" \
			or sound.stream.resource_path != "res://assets/audio/sfx_hurt.wav":
		err = "Adventurer > HurtSound must be an AudioStreamPlayer2D playing sfx_hurt.wav on the SFX bus"
	adventurer.free()
	if err == "":
		err = _check_connections(ADVENTURER_SCENE, ["Hurtbox hit > . _on_hurtbox_hit"])
	return err


func test_s16_hud_shows_half_hearts() -> Variant:
	var hud := (load(HUD_SCENE) as PackedScene).instantiate()
	if not hud.has_method(&"show_health"):
		hud.free()
		return "the HUD needs the script scripts/hud.gd, with show_health(health, most)"
	var regions := {"full_heart": Rect2(0, 0, 16, 16), "half_heart": Rect2(16, 0, 16, 16),
			"empty_heart": Rect2(32, 0, 16, 16)}
	for property: String in regions:
		var picture := hud.get(property) as AtlasTexture
		if picture == null or picture.atlas == null \
				or picture.atlas.resource_path != "res://assets/ui/hud_icons.png" \
				or picture.region != regions[property]:
			hud.free()
			return "HUD > %s must be an AtlasTexture of hud_icons.png, Region %s" % [
					property.capitalize(), regions[property]]
	add_child(hud)
	var err := ""
	var cases := [[6, 6, ["full", "full", "full"]], [5, 6, ["full", "full", "half"]],
			[2, 6, ["full", "empty", "empty"]], [1, 6, ["half", "empty", "empty"]],
			[0, 6, ["empty", "empty", "empty"]], [4, 4, ["full", "full", "hidden"]]]
	for case: Array in cases:
		hud.call(&"show_health", case[0], case[1])
		var shown := _hearts_shown(hud)
		if shown != case[2]:
			err = "show_health(%d, %d) shows %s, not %s" % [case[0], case[1], shown, case[2]]
			break
	_close(hud)
	return err


func test_s16_spikes_scene() -> Variant:
	if not ResourceLoader.exists(SPIKES_SCENE):
		return "there is no scenes/spikes.tscn"
	var spikes := (load(SPIKES_SCENE) as PackedScene).instantiate()
	var area := spikes as Area2D
	var err := ""
	if area == null or not spikes.has_method(&"_on_cycle_timeout"):
		err = "the spikes' root must be an Area2D with the script scripts/spikes.gd"
	elif area.collision_layer != 0 or area.collision_mask != 16 or area.monitoring:
		err = "the spikes must have no Layer, Mask 5 (adventurer_hurtbox) only, and Monitoring off"
	else:
		var sprite := spikes.get_node_or_null("Sprite") as AnimatedSprite2D
		var shape := spikes.get_node_or_null("Shape") as CollisionShape2D
		var rect := shape.shape as RectangleShape2D if shape != null else null
		var timer := spikes.get_node_or_null("Cycle") as Timer
		var sound := spikes.get_node_or_null("Sound") as AudioStreamPlayer2D
		if sprite == null or sprite.sprite_frames == null \
				or sprite.sprite_frames.resource_path != "res://assets/art/spikes.tres" or sprite.autoplay != "down":
			err = "Spikes > Sprite must play spikes.tres's down on load"
		elif rect == null or rect.size != Vector2(12, 12) or shape.position != Vector2.ZERO:
			err = "Spikes > Shape must be a RectangleShape2D of 12 x 12"
		elif timer == null or not timer.one_shot or timer.autostart:
			err = "Spikes needs a Timer named Cycle with One Shot on and Autostart off"
		elif sound == null or sound.stream == null or sound.bus != &"SFX" \
				or sound.stream.resource_path != "res://assets/audio/sfx_spikes.wav":
			err = "Spikes > Sound must be an AudioStreamPlayer2D playing sfx_spikes.wav on the SFX bus"
		else:
			var want := {"down_time": 1.2, "warning_time": 0.6, "up_time": 1.5, "damage": 1}
			for property: String in want:
				if spikes.get(property) != want[property]:
					err = "spikes.gd's %s must start at %s, not %s" % [property, want[property], spikes.get(property)]
					break
	spikes.free()
	if err == "":
		err = _check_connections(SPIKES_SCENE, [". area_entered > . _on_area_entered",
				"Cycle timeout > . _on_cycle_timeout"])
	return err


func test_s16_spikes_rise_and_hit() -> Variant:
	var spikes := (load(SPIKES_SCENE) as PackedScene).instantiate() as Node2D
	spikes.position = Vector2(100, 100)
	# Shorter times than the room's, so the test runs two whole turns.
	spikes.set(&"down_time", 0.3)
	spikes.set(&"warning_time", 0.2)
	spikes.set(&"up_time", 0.3)
	var target := _test_hurtbox(Vector2(100, 100))
	var hits: Array[int] = []
	target.connect(&"hit", func(damage: int) -> void: hits.append(damage))
	add_child(spikes)
	add_child(target)
	var sprite := spikes.get_node("Sprite") as AnimatedSprite2D
	var seen: Array = []
	# Down to 0.3 s, warning to 0.5, up to 0.8, down to 1.1, warning to 1.3,
	# up to 1.6: a look at 0.15, 0.4, 0.65, 0.95, 1.2 and 1.45 s.
	for wait in [0.15, 0.25, 0.25, 0.3, 0.25, 0.25]:
		await get_tree().create_timer(wait).timeout
		seen.append([String(sprite.animation), hits.size()])
	_close(spikes)
	_close(target)
	var want := [["down", 0], ["warning", 0], ["up", 1], ["down", 1], ["warning", 1], ["up", 2]]
	if seen != want:
		return "spikes with a hurtbox on them went [picture, hits] %s, not %s" % [seen, want]
	return ""


func test_s16_slime_bites() -> Variant:
	var slime := (load(SLIME_SCENE) as PackedScene).instantiate() as Node2D
	var bite := slime.get_node_or_null("Bite") as Area2D
	var shape := slime.get_node_or_null("Bite/Shape") as CollisionShape2D
	var circle := shape.shape as CircleShape2D if shape != null else null
	if bite == null or bite.collision_layer != 0 or bite.collision_mask != 16:
		slime.free()
		return "Slime needs an Area2D named Bite with no Layer and Mask 5 (adventurer_hurtbox) only"
	if circle == null or circle.radius != 6.0 or shape.position != Vector2(0, -4):
		slime.free()
		return "Slime > Bite > Shape must be a CircleShape2D of Radius 6 at (0, -4)"
	var err := _check_connections(SLIME_SCENE, ["Bite area_entered > . _on_bite_area_entered"])
	if err != "":
		slime.free()
		return err
	slime.position = Vector2(100, 100)
	add_child(slime)
	(slime.get_node("HopTimer") as Timer).stop()
	var target := _test_hurtbox(Vector2(130, 100))
	var hits: Array[int] = []
	target.connect(&"hit", func(damage: int) -> void: hits.append(damage))
	add_child(target)
	await _wait_physics(3)
	var far := hits.size()
	target.position = Vector2(106, 100)
	await _wait_physics(3)
	var near := hits.duplicate()
	for hit in 2:
		slime.get_node("Hurtbox").call(&"take_hit", 1)
		await _wait_physics(2)
	var biting := bite.monitoring
	_close(slime)
	_close(target)
	if far != 0:
		return "a slime bit a hurtbox 30 px away"
	if near != [1]:
		return "a slime touching a hurtbox hit it %s, not [1]" % [near]
	if biting:
		return "a popped slime's Bite still has Monitoring on: switch it off in _pop() with set_deferred"
	return ""


func test_s16_hit_costs_health_once() -> Variant:
	var dungeon := await _open_dungeon()
	var adventurer := dungeon.get_node("Adventurer") as Node2D
	var heard: Array = []
	adventurer.connect(&"health_changed", func(value: int, most: int) -> void: heard.append([value, most]))
	var hurtbox := adventurer.get_node("Hurtbox")
	# Two hits in one frame, as two spikes under one adventurer give.
	hurtbox.call(&"take_hit", 1)
	hurtbox.call(&"take_hit", 1)
	var after_two := heard.duplicate()
	await _wait_physics(2)
	var shown := (adventurer.get_node("Doll/Body") as AnimatedSprite2D).animation
	await get_tree().create_timer(0.5).timeout
	hurtbox.call(&"take_hit", 1)
	var while_safe := heard.size()
	var blinked := (adventurer.get_node("Doll") as Node2D).modulate.a < 1.0
	await get_tree().create_timer(0.7).timeout
	hurtbox.call(&"take_hit", 1)
	var game := get_tree().root.get_node("Game")
	var health: int = game.call(&"health")
	var hearts := _hearts_shown(dungeon.get_node("HUD"))
	_close_dungeon(dungeon)
	if after_two != [[5, 6]]:
		return "two hits in one frame gave health_changed %s, not [[5, 6]] once" % [after_two]
	if shown != &"hurt_down":
		return "a hurt adventurer facing down shows %s, not hurt_down" % shown
	if while_safe != 1:
		return "a hit 0.5 s after the first one counted: they are safe for SAFE_TIME"
	if not blinked:
		return "the adventurer doesn't blink while safe (Doll's modulate alpha stays 1)"
	if heard != [[5, 6], [4, 6]] or health != 4:
		return "a hit 1.2 s after the first gave %s (health %d), not [[5, 6], [4, 6]]" % [heard, health]
	if hearts != ["full", "full", "empty"]:
		return "after two hits the hearts show %s, not full, full, empty" % [hearts]
	return ""


func test_s16_standing_on_spikes_hurts_again() -> Variant:
	var dungeon := await _open_dungeon()
	var adventurer := dungeon.get_node("Adventurer") as Node2D
	var spikes := (load(SPIKES_SCENE) as PackedScene).instantiate() as Node2D
	spikes.set(&"down_time", 0.2)
	spikes.set(&"warning_time", 0.1)
	spikes.set(&"up_time", 5.0)
	spikes.position = adventurer.position
	(dungeon.get(&"room") as Node).add_child(spikes)
	var game := get_tree().root.get_node("Game")
	await get_tree().create_timer(0.6).timeout
	var first: int = game.call(&"health")
	await get_tree().create_timer(0.5).timeout
	var safe: int = game.call(&"health")
	await get_tree().create_timer(0.7).timeout
	var again: int = game.call(&"health")
	_close_dungeon(dungeon)
	if first != 5:
		return "spikes rising under the adventurer left health %d, not 5" % first
	if safe != 5:
		return "staying on the spikes cost health while the adventurer was safe"
	if again != 4:
		return ("still on spikes that are up when SAFE_TIME ends, health is %d, not 4: " % again) \
				+ "switch the hurtbox's shape off on a hit and back on after"
	return ""


func test_s16_dungeon_wires_the_hearts() -> Variant:
	var dungeon := await _open_dungeon("hall", &"Start", 3)
	var hud := dungeon.get_node("HUD")
	var at_start := _hearts_shown(hud)
	# By the signal alone: nothing is lost, the hearts just hear the news.
	dungeon.get_node("Adventurer").emit_signal(&"health_changed", 6, 6)
	var told := _hearts_shown(hud)
	_close_dungeon(dungeon)
	if at_start != ["full", "half", "empty"]:
		return "a dungeon opened with 3 half hearts shows %s: show the health in its _ready" % [at_start]
	if told != ["full", "full", "full"]:
		return "emitting the adventurer's health_changed(6, 6) left the hearts at %s: " % [told] \
				+ "connect it to the HUD's show_health in the dungeon's _ready"
	return ""


func test_s16_siblings_never_meet() -> Variant:
	var rules := {"res://scripts/adventurer.gd": ["HUD", "Hud", "EndScreen", "get_parent", "/root"],
			"res://scripts/hud.gd": ["Adventurer", "Game.", "get_parent", "/root"]}
	for path: String in rules:
		if not FileAccess.file_exists(path):
			return "there is no %s" % path
		var code := FileAccess.get_file_as_string(path)
		for word: String in rules[path]:
			if code.contains(word):
				return "%s mentions %s: the dungeon connects them, so neither needs the other" % [path.get_file(), word]
	return ""


func test_s16_falling_ends_the_run() -> Variant:
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate()
	var lose := dungeon.get_node_or_null("LoseSound") as AudioStreamPlayer
	if lose == null or lose.stream == null or lose.bus != &"SFX" \
			or lose.stream.resource_path != "res://assets/audio/sfx_lose.wav" \
			or lose.process_mode != Node.PROCESS_MODE_ALWAYS:
		dungeon.free()
		return "Dungeon needs an AudioStreamPlayer named LoseSound playing sfx_lose.wav on SFX, Process Mode Always"
	dungeon.free()
	var saves := get_tree().root.get_node("Saves")
	_saved_state = saves.get(&"state")
	var state: Dictionary = (saves.get(&"defaults") as Dictionary).duplicate(true)
	state["health"] = 1
	saves.set(&"state", state)
	dungeon = (load(DUNGEON_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(dungeon)
	get_tree().current_scene = dungeon
	await _wait_physics(2)
	var adventurer := dungeon.get_node("Adventurer")
	var died: Array[int] = []
	adventurer.connect(&"died", func() -> void: died.append(1))
	adventurer.get_node("Hurtbox").call(&"take_hit", 1)
	var end := dungeon.get_node("EndScreen") as CanvasLayer
	var shown_at_once := end.visible
	var hearts := _hearts_shown(dungeon.get_node("HUD"))
	var music_on := (dungeon.get_node("Music") as AudioStreamPlayer).playing
	await _press(&"pause")
	var pause_menu := (dungeon.get_node("PauseMenu") as CanvasLayer).visible
	await get_tree().create_timer(1.3).timeout
	adventurer.get_node("Hurtbox").call(&"take_hit", 1)
	var shown := end.visible
	var paused := get_tree().paused
	var heading := (end.get_node("Dim/Panel/Menu/Heading") as Label).text
	var next_shown := (end.get_node("Dim/Panel/Menu/Next") as Button).visible
	(end.get_node("Dim/Panel/Menu/ToTitle") as Button).pressed.emit()
	await get_tree().process_frame
	await get_tree().process_frame
	var current := get_tree().current_scene
	var opened := current.scene_file_path if current != null else "nothing"
	_close(current)
	if is_instance_valid(dungeon):
		_close(dungeon)
	get_tree().paused = false
	saves.set(&"state", _saved_state)
	if died != [1]:
		return "the last half heart lost emitted died %d times, not once" % died.size()
	if hearts != ["empty", "empty", "empty"]:
		return "with no health left the hearts show %s" % [hearts]
	if shown_at_once:
		return "the end screen showed at once: wait LOSE_WAIT so the fall can be seen"
	if music_on:
		return "the music still plays once the adventurer has fallen"
	if pause_menu:
		return "the pause menu opened after the adventurer fell: a save then would hold no hearts"
	if not shown or not paused:
		return "1.3 s after the adventurer fell the end screen isn't up (shown %s, paused %s)" % [shown, paused]
	if heading != "Fallen" or next_shown:
		return "the end screen shows '%s' with Next %s: open it with Fallen and no other button" % [heading, next_shown]
	if opened != TITLE_SCENE:
		return "Title on the end screen opened %s, not the title" % opened
	return ""


func test_s16_continue_keeps_the_hearts() -> Variant:
	# A run saved with two and a half hearts, in the runner's test folder.
	var saves := get_tree().root.get_node("Saves")
	_saved_state = saves.get(&"state")
	var state: Dictionary = (saves.get(&"defaults") as Dictionary).duplicate(true)
	state["health"] = 5
	saves.set(&"state", state)
	var saved: int = saves.call(&"save_run")
	saves.set(&"state", {})
	var title := (load(TITLE_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(title)
	get_tree().current_scene = title
	await get_tree().process_frame
	(title.get_node("Menu/Continue") as Button).pressed.emit()
	await get_tree().process_frame
	(title.get_node("SlotPicker/Panel/Menu/Slot1") as Button).pressed.emit()
	await get_tree().create_timer(0.6).timeout
	var current := get_tree().current_scene
	var opened := current.scene_file_path if current != null else "nothing"
	var hearts := _hearts_shown(current.get_node("HUD")) if opened == DUNGEON_SCENE else []
	_close(current)
	if is_instance_valid(title):
		_close(title)
	saves.set(&"state", _saved_state)
	if saved != OK:
		return "the test couldn't save a run (error %d)" % saved
	if opened != DUNGEON_SCENE:
		return "Continue > Slot 1 opened %s, not the dungeon" % opened
	if hearts != ["full", "full", "half"]:
		return "a run saved with 5 half hearts continues with the hearts at %s" % [hearts]
	return ""


func test_s16_store_has_spikes() -> Variant:
	var store := (load(STORE_SCENE) as PackedScene).instantiate()
	var traps := store.get_node_or_null("Traps") as Node2D
	var err := ""
	if traps == null or traps.y_sort_enabled or traps.position != Vector2.ZERO:
		err = "Store needs a Node2D named Traps at (0, 0) with Y Sort Enabled off"
	else:
		for i in 4:
			var spikes := traps.get_node_or_null("Spikes%d" % (i + 1)) as Node2D
			var at := Vector2(264, 104 + i * 16)
			if spikes == null or spikes.scene_file_path != SPIKES_SCENE or spikes.position != at:
				err = "Store needs Traps/Spikes%d, an instance of spikes.tscn, at %s" % [i + 1, at]
				break
	store.free()
	return err


func test_s16_store_spikes_hurt() -> Variant:
	var dungeon := await _open_dungeon("store", &"East")
	var adventurer := dungeon.get_node("Adventurer") as Node2D
	adventurer.position = Vector2(264, 128)
	var heard: Array = []
	adventurer.connect(&"health_changed", func(value: int, most: int) -> void: heard.append([value, most]))
	# They rise 1.8 s after the room opens, and are up for 1.5 s.
	await get_tree().create_timer(2.0).timeout
	var risen := heard.duplicate()
	var hearts := _hearts_shown(dungeon.get_node("HUD"))
	await get_tree().create_timer(1.1).timeout
	var stayed := heard.duplicate()
	_close_dungeon(dungeon)
	if risen != [[5, 6]]:
		return "standing on the store's spikes as they rose gave health_changed %s, not [[5, 6]]" % [risen]
	if hearts != ["full", "full", "half"]:
		return "after the spikes the hearts show %s, not full, full, half" % [hearts]
	if stayed != [[5, 6], [4, 6]]:
		return "staying on the spikes until the blinking stopped gave %s, not [[5, 6], [4, 6]]: " % [stayed] 				+ "the spikes are up 1.5 s, longer than SAFE_TIME"
	return ""


# A hurtbox of the adventurer's size and layer, without the adventurer.
func _test_hurtbox(at: Vector2) -> Area2D:
	var box := Area2D.new()
	box.set_script(load("res://scripts/hurtbox.gd"))
	box.collision_layer = 16
	box.collision_mask = 0
	box.position = at
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(10, 8)
	shape.shape = rect
	shape.position = Vector2(0, -4)
	box.add_child(shape)
	return box


# What each of a HUD's hearts shows: full, half, empty or hidden.
func _hearts_shown(hud: Node) -> Array:
	var shown: Array = []
	for heart: TextureRect in hud.get_node("Bar/Hearts").get_children():
		if not heart.visible:
			shown.append("hidden")
		elif heart.texture == hud.get(&"full_heart"):
			shown.append("full")
		elif heart.texture == hud.get(&"half_heart"):
			shown.append("half")
		elif heart.texture == hud.get(&"empty_heart"):
			shown.append("empty")
		else:
			shown.append("other")
	return shown


# Stops every slime in a room hopping, so a test can find each where it was
# put.
func _hold_slimes(room: Node) -> void:
	for timer in room.find_children("HopTimer", "Timer"):
		(timer as Timer).stop()


# Presses attack inside a physics frame, as a key would be read, and waits for
# the swing to play out.
func _swing_sword() -> void:
	await get_tree().physics_frame
	Input.action_press(&"attack")
	await get_tree().physics_frame
	Input.action_release(&"attack")
	await get_tree().create_timer(0.45).timeout


func _hold(action: StringName, frames: int) -> void:
	Input.action_press(action)
	await _wait_physics(frames)
	Input.action_release(action)
	await get_tree().physics_frame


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


func _check_connections(scene_path: String, wanted: Array[String]) -> String:
	var state := (load(scene_path) as PackedScene).get_state()
	var found: Array[String] = []
	for i in state.get_connection_count():
		found.append("%s %s > %s %s" % [state.get_connection_source(i), state.get_connection_signal(i),
				state.get_connection_target(i), state.get_connection_method(i)])
	for connection in wanted:
		if connection not in found:
			return "%s has no connection %s (it has %s): connect it in the Signals dock" % [
					scene_path.get_file(), connection, found]
	return ""


# Opens the dungeon on a room and entry, as Continue would, two physics frames
# in, when its bodies and areas exist; with health half hearts if given.
func _open_dungeon(room_name := "hall", entry := &"Start", health := -1) -> Node2D:
	var saves := get_tree().root.get_node("Saves")
	_saved_state = saves.get(&"state")
	var state: Dictionary = (saves.get(&"defaults") as Dictionary).duplicate(true)
	state["room"] = room_name
	state["entry"] = String(entry)
	if health >= 0:
		state["health"] = health
	saves.set(&"state", state)
	# At the root, named Dungeon, as the title opens it: step 17's coin finds
	# the HUD by that path.
	var dungeon := (load(DUNGEON_SCENE) as PackedScene).instantiate() as Node2D
	get_tree().root.add_child(dungeon)
	get_tree().current_scene = dungeon
	await _wait_physics(2)
	return dungeon


func _close_dungeon(dungeon: Node) -> void:
	_close(dungeon)
	get_tree().paused = false
	get_tree().root.get_node("Saves").set(&"state", _saved_state)


func _wait_physics(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


func _close(node: Node) -> void:
	if is_instance_valid(node):
		if get_tree().current_scene == node:
			get_tree().current_scene = null
		node.free()


# Collects the engine's errors while it is added with OS.add_logger(), such
# as "Can't change this state while flushing queries".
class ErrorLog extends Logger:
	var errors: Array[String] = []
	var _lock := Mutex.new()

	func _log_error(function: String, file: String, line: int, code: String, rationale: String,
			_editor_notify: bool, _error_type: int, _script_backtrace: Array[ScriptBacktrace]) -> void:
		_lock.lock()
		errors.append("%s (%s, %s:%d)" % [rationale if rationale != "" else code, function, file.get_file(), line])
		_lock.unlock()

	func _log_message(_message: String, _error: bool) -> void:
		pass
