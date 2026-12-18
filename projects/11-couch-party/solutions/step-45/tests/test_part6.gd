# SPDX-License-Identifier: MIT
# Tests for Part 6 (steps 33 to 37): the party board. They reach the game
# only through paths, node names and dynamic calls, so this file loads in
# the project as it stands after any step.
extends Node


# Step 33: the board ---------------------------------------------------------

const PARK_SCENE := "res://scenes/park.tscn"
const SPACE_DIR := "res://data/spaces"
const SPACE_SCRIPT := "res://scripts/board_space.gd"
const BOARD_SCRIPT := "res://scripts/board.gd"
const BOARD_SPACES := 30
const BOARD_SPACING := 48.0
## The start space, the Prize Stall's, on the path left of the stall.
const BOARD_START := Vector2(72, 232)
## Each kind of space's kind, coins and plate in tiles_park.png, by file:
## kind COINS 0, LOSS 1, EVENT 2, STALL 3.
const SPACE_FILES := {
	"coins": [0, 3, Vector2i(4, 4)],
	"loss": [1, -3, Vector2i(5, 4)],
	"event": [2, 0, Vector2i(6, 4)],
	"stall": [3, 0, Vector2i(7, 4)],
}
## The spaces after the start, again and again.
const BOARD_PATTERN: Array[String] = ["coins", "coins", "loss", "coins", "coins", "event", "coins"]


func test_s33_each_kind_of_space_has_its_data() -> Variant:
	for file: String in SPACE_FILES:
		var path := "%s/%s.tres" % [SPACE_DIR, file]
		if not ResourceLoader.exists(path):
			return "%s should exist" % path
		var space := load(path)
		var script := space.get_script() as Script
		if script == null or script.resource_path != SPACE_SCRIPT:
			return "%s should be a BoardSpace, from %s" % [path, SPACE_SCRIPT]
		var got := [space.get(&"kind"), space.get(&"coins"), space.get(&"tile")]
		if got != SPACE_FILES[file]:
			return "%s should have kind, coins and tile %s: %s" % [path, SPACE_FILES[file], got]
	return ""


func test_s33_the_park_has_a_board_on_the_path() -> Variant:
	var park := await _open_park()
	var board := park.get_node_or_null("Board") as Path2D
	var plates := park.get_node_or_null("Board/Spaces") as TileMapLayer
	var ground := park.get_node("Ground") as TileMapLayer
	var found: Array = []
	if board != null:
		var curve := board.curve
		var points: Array = []
		for i in curve.point_count:
			points.append(curve.get_point_position(i))
		var start: Resource = board.get(&"start")
		var pattern: Array = []
		for space: Resource in board.get(&"pattern"):
			pattern.append(space.resource_path.get_file().get_basename())
		found = [(board.get_script() as Script).resource_path, points.front(), points.back(), start.resource_path.get_file() if start != null else "", pattern]
	var layer := [plates != null and plates.tile_set == ground.tile_set, plates.z_index if plates != null else 0]
	var has_board := board != null
	_close(park)
	if not has_board:
		return "the park should have a Board, a Path2D"
	if found.slice(0, 4) != [BOARD_SCRIPT, BOARD_START, BOARD_START, "stall.tres"]:
		return "the Board should use board.gd, its curve start and end at %s, and its start be the stall: %s" % [BOARD_START, found]
	if found[4] != BOARD_PATTERN:
		return "the Board's pattern should be %s: %s" % [BOARD_PATTERN, found[4]]
	if layer != [true, -3]:
		return "the Board should have a Spaces TileMapLayer with the park's TileSet, at Z Index -3 as the Ground: %s" % [layer]
	return ""


func test_s33_thirty_spaces_48_px_apart_round_the_path() -> Variant:
	var park := await _open_park()
	var board := park.get_node("Board")
	var ground := park.get_node("Ground") as TileMapLayer
	var count: int = (board.get(&"spaces") as Array).size()
	var places: Array[Vector2] = []
	var offsets: Array = []
	var nexts: Array = []
	for n in count:
		places.append((board.call(&"position_of", n) as Vector2).round())
		offsets.append(board.call(&"offset_of", n))
		nexts.append(board.call(&"next", n))
	var off_path: Array = []
	for at in places:
		var cell := ground.local_to_map(at)
		var atlas := ground.get_cell_atlas_coords(cell)
		var centre := Vector2(cell * 16) + Vector2(8, 8)
		if ground.get_cell_source_id(cell) != 0 or atlas.x > 3 or atlas.y > 3 or at != centre:
			off_path.append(at)
	_close(park)
	if count != BOARD_SPACES:
		return "the board should have %d spaces: %d" % [BOARD_SPACES, count]
	if places[0] != BOARD_START:
		return "the first space should be the start, at %s: %s" % [BOARD_START, places[0]]
	if not off_path.is_empty():
		return "every space should stand in the middle of a path tile: %s" % [off_path]
	for n in count:
		var after := places[(n + 1) % count]
		var along := absf(after.x - places[n].x) + absf(after.y - places[n].y)
		if offsets[n] != n * BOARD_SPACING or along != BOARD_SPACING:
			return "each space should be %.0f px along the path from the one before: space %d at %s, offset %s, then %s" % [BOARD_SPACING, n, places[n], offsets[n], after]
		if nexts[n] != (n + 1) % count:
			return "next() should give the space after, and the start after the last: %s" % [nexts]
	return ""


func test_s33_the_spaces_follow_the_pattern_from_the_stall() -> Variant:
	var park := await _open_park()
	var spaces: Array = park.get_node("Board").get(&"spaces")
	var names: Array = []
	var kinds := [0, 0, 0, 0]
	for space: Resource in spaces:
		names.append(space.resource_path.get_file().get_basename())
		kinds[int(space.get(&"kind"))] += 1
	_close(park)
	if names.is_empty() or names[0] != "stall":
		return "the first space should be the Prize Stall's: %s" % [names]
	for n in range(1, names.size()):
		if names[n] != BOARD_PATTERN[(n - 1) % BOARD_PATTERN.size()]:
			return "after the start, the spaces should follow the pattern again and again: %s" % [names]
	if kinds != [21, 4, 4, 1]:
		return "the board should have 21 coin spaces, 4 loss, 4 event and the stall: %s" % [kinds]
	return ""


func test_s33_each_space_has_its_plate() -> Variant:
	var park := await _open_park()
	var board := park.get_node("Board")
	var plates := park.get_node("Board/Spaces") as TileMapLayer
	var spaces: Array = board.get(&"spaces")
	var wrong: Array = []
	for n in spaces.size():
		var cell := plates.local_to_map(board.call(&"position_of", n) as Vector2)
		var tile: Vector2i = spaces[n].get(&"tile")
		if plates.get_cell_source_id(cell) != 0 or plates.get_cell_atlas_coords(cell) != tile:
			wrong.append([n, cell, plates.get_cell_atlas_coords(cell)])
	var used := plates.get_used_cells().size()
	_close(park)
	if not wrong.is_empty():
		return "each space's plate should be painted on the Spaces layer, from the park's tiles_park.png: %s" % [wrong]
	if used != spaces.size():
		return "the Spaces layer should hold the %d plates and nothing else: %d" % [spaces.size(), used]
	return ""


# Step 34: dice and turns ---------------------------------------------------

## PlayerInput's numbers: the first controller, the keyboard's key set A
## and B, and a CPU's seat.
const PAD := 0
const KEY_SET_A := 16
const KEY_SET_B := 17
const CPU := -2
## Where each seat's guest stands, from the middle of its space.
const STANDING: Array[Vector2] = [Vector2(-6, 4), Vector2(6, 4), Vector2(-6, -4), Vector2(6, -4)]
## The die's face 1 among props_small.png's frames.
const DIE_FACE_ONE := 8
## How long a CPU watches the die before it rolls, and the most a go
## without a trade can take: the wait, the number shown, six spaces and the
## news after, 1.2 s from step 35.
const CPU_WAIT := 0.8
const LONGEST_GO := 0.8 + 0.6 + 6 * 0.6 + 1.2
## The most a guest stands after its walk before the next seat's go: the
## news, from step 35.
const NEWS_TIME := 1.2


func test_s34_the_same_seed_rolls_the_same_dice() -> Variant:
	var party := _party()
	var faces := {}
	var seat_rolls := [{}, {}, {}, {}]
	# Turns whose four rolls are all the same: about 1 in 216 by chance.
	var all_alike := 0
	for s in 40:
		_new_party([CPU, CPU, CPU, CPU], 7000 + s * 131)
		for turn in [1, 2, 3]:
			_state()["turn"] = turn
			var rolls := {}
			for n in 4:
				var roll: int = party.call(&"roll", n)
				if roll < 1 or roll > 6:
					return "a roll should be 1 to 6: %d" % roll
				if party.call(&"roll", n) != roll:
					return "the same seed, turn and seat should roll the same again"
				faces[roll] = true
				seat_rolls[n][roll] = true
				rolls[roll] = true
			if rolls.size() == 1:
				all_alike += 1
	if faces.size() != 6:
		return "over many seeds the die should show every face: %s" % [faces.keys()]
	if all_alike > 6:
		return "each seat should roll a die of its own: all four rolled alike on %d turns of 120" % all_alike
	for n in 4:
		if seat_rolls[n].size() < 6:
			return "seat %d should roll every face over many seeds: %s" % [n + 1, seat_rolls[n].keys()]
	_new_party([CPU, CPU, CPU, CPU], 1234)
	var first: Array = []
	for n in 4:
		first.append(party.call(&"roll", n))
	_state()["seed"] = 99
	for n in 4:
		party.call(&"roll", n)
	_state()["seed"] = 1234
	var again: Array = []
	for n in 4:
		again.append(party.call(&"roll", n))
	if again != first:
		return "the seed set back should roll the same dice: %s, then %s" % [first, again]
	return ""


func test_s34_guests_stand_on_their_spaces() -> Variant:
	var spaces := [0, 5, 12, 29]
	_new_party([KEY_SET_A, CPU, CPU, CPU], 5150, spaces)
	var park := await _open_park()
	var board := park.get_node("Board")
	var err := ""
	for n in 4:
		var guest := park.get_node("Guests/Guest%d" % (n + 1)) as Node2D
		var want: Vector2 = board.call(&"position_of", spaces[n]) + STANDING[n]
		if not guest.global_position.is_equal_approx(want):
			err = "seat %d's guest should stand at %s on space %d: %s" % [n + 1, want, spaces[n], guest.global_position]
		elif guest.is_physics_processing():
			err = "seat %d's guest should have its own physics step off: the board moves it" % (n + 1)
	_close(park)
	return err


func test_s34_a_person_rolls_with_action() -> Variant:
	# A roll of 4, to a coin space: from step 35 the space does what it says,
	# and an event could move the guest on.
	_new_party([KEY_SET_A, CPU, CPU, CPU], _seed_rolling(0, 4))
	var roll: int = _party().call(&"roll", 0)
	var park := await _open_park()
	var guest := park.get_node("Guests/Guest1") as Node2D
	var die := park.get_node("Die") as Sprite2D
	var prompt := park.get_node("SeatPrompts/Prompt1") as Control
	# The faces the die shows as it spins, waiting for the press.
	var spun := {}
	var timer := get_tree().create_timer(1.5)
	while timer.time_left > 0.0:
		spun[die.frame] = true
		await get_tree().process_frame
	var err := ""
	if int(_party().call(&"space", 0)) != 0 or int(_party().call(&"mover")) != 0:
		err = "a person's guest shouldn't move before they press Action"
	elif spun.size() != 6:
		err = "the die should spin through its six faces while it waits: %s" % [spun.keys()]
	elif not die.visible or die.global_position.distance_to(guest.global_position + Vector2(0, -44)) > 0.5:
		err = "the die should show over the guest whose go it is: %s, %s" % [die.visible, die.global_position]
	elif not prompt.visible or str(prompt.get(&"text")) != "Roll":
		err = "P1's prompt should ask them to Roll: %s, '%s'" % [prompt.visible, prompt.get(&"text")]
	if err == "":
		await _tap_key(KEY_F)
		await _wait_physics(2)
		var label := park.get_node("Top/Screen/Turn/Lines/Who") as Label
		if die.frame != DIE_FACE_ONE + roll - 1 or label.text != "P1 rolled %d" % roll:
			err = "after the press the die should show the roll, %d, and the banner say so: frame %d, '%s'" % [roll, die.frame, label.text]
		elif not (park.get_node("Die/Sound") as AudioStreamPlayer).playing:
			err = "the die's sound should play as it stops on the roll"
		elif not prompt.visible or prompt.modulate.a <= 0.0 or prompt.modulate.a >= 1.0:
			err = "P1's prompt should fade out over a moment once they press: shown %s, alpha %.2f" % [prompt.visible, prompt.modulate.a]
		elif not await _wait_for(func() -> bool: return int(_party().call(&"mover")) == 1, LONGEST_GO):
			err = "P1's go should be over within %.1f s of the press" % LONGEST_GO
		elif int(_party().call(&"space", 0)) != roll:
			err = "P1 rolled %d and should stand on space %d: %d" % [roll, roll, _party().call(&"space", 0)]
		elif not guest.global_position.is_equal_approx(park.get_node("Board").call(&"position_of", roll) + STANDING[0]):
			err = "P1's guest should stand on space %d: %s" % [roll, guest.global_position]
		elif _body_animation(guest) != "idle_down":
			err = "after the walk P1's guest should stand facing down: %s" % _body_animation(guest)
		elif prompt.visible:
			err = "P1's prompt should fade once they have rolled"
	_close(park)
	return err


func test_s34_a_cpu_rolls_by_itself() -> Variant:
	# A roll of 5, to a coin space.
	_new_party([CPU, CPU, CPU, CPU], _seed_rolling(0, 5))
	var roll: int = _party().call(&"roll", 0)
	var park := await _open_park()
	await _wait_seconds(CPU_WAIT - 0.3)
	var err := ""
	if (park.get_node("Die") as Sprite2D).visible == false:
		err = "the die should spin over a CPU's guest while it waits"
	elif int(_party().call(&"space", 0)) != 0 or str((park.get_node("Top/Screen/Turn/Lines/Who") as Label).text) != "P1 to roll":
		err = "a CPU should watch the die for %.1f s before it rolls" % CPU_WAIT
	elif (park.get_node("SeatPrompts/Prompt1") as Control).visible:
		err = "a CPU's seat should show no prompt"
	elif not await _wait_for(func() -> bool: return int(_party().call(&"mover")) == 1, LONGEST_GO):
		err = "a CPU should roll and walk by itself"
	elif int(_party().call(&"space", 0)) != roll:
		err = "the CPU rolled %d and should stand on space %d: %d" % [roll, roll, _party().call(&"space", 0)]
	_close(park)
	return err


func test_s34_the_guest_walks_space_by_space() -> Variant:
	# A seed that rolls a 6 for P1 on turn 1, from space 1: up the left side
	# and round the corner along the top, to a coin space.
	_new_party([CPU, CPU, CPU, CPU], _seed_rolling(0, 6), [1, 0, 0, 0])
	var park := await _open_park()
	var board := park.get_node("Board") as Path2D
	var guest := park.get_node("Guests/Guest1") as Node2D
	var step_sound := park.get_node("StepSound") as AudioStreamPlayer
	var die := park.get_node("Die") as Sprite2D
	# The faces the die shows once rolled, each once: the roll, then the
	# spaces left as the guest reaches each space. (Headless, a sound's
	# playing stays on too long to count its plays.)
	var faces: Array = []
	var stepped := false
	var last := guest.global_position
	var longest := 0.0
	var off_path := 0.0
	var facings := {}
	var walks := {}
	var err := ""
	var timer := get_tree().create_timer(LONGEST_GO + 0.5)
	while timer.time_left > 0.0:
		await get_tree().physics_frame
		var at := guest.global_position
		longest = maxf(longest, at.distance_to(last))
		last = at
		var on_curve := board.to_global(board.curve.get_closest_point(board.to_local(at - STANDING[0])))
		off_path = maxf(off_path, on_curve.distance_to(at - STANDING[0]))
		stepped = stepped or step_sound.playing
		var face := die.frame - DIE_FACE_ONE + 1 if die.visible else 0
		if str((park.get_node("Top/Screen/Turn/Lines/Who") as Label).text) != "P1 to roll" and (faces.is_empty() or faces.back() != face):
			faces.append(face)
		var facing := str(guest.get(&"facing"))
		if facing != "" and facing != "down":
			facings[facing] = true
			walks[_body_animation(guest)] = true
		# The go is over once the next seat's is due.
		if int(_party().call(&"mover")) != 0:
			break
	if faces != [6, 5, 4, 3, 2, 1, 0]:
		err = "the die should show the 6, then count down the spaces left as the guest reaches each, and go at the last: %s" % [faces]
	elif not stepped:
		err = "the step sound should play as the guest reaches a space"
	elif longest > 2.0:
		err = "the guest should walk from space to space, not jump: it moved %.1f px in one step" % longest
	elif off_path > 0.5:
		err = "the guest should walk along the path's curve: %.1f px off it" % off_path
	elif facings.keys() != ["up", "right"]:
		err = "walking up the left side and along the top, the guest should face up, then right: %s" % [facings.keys()]
	elif walks.keys() != ["walk_up", "walk_right"]:
		err = "walking up, then right, the guest should play walk_up, then walk_right: %s" % [walks.keys()]
	elif int(_party().call(&"space", 0)) != 7:
		err = "after a 6 from space 1 the guest should stand on space 7: %d" % _party().call(&"space", 0)
	_close(park)
	return err


# A save can come at any moment: the seat's new space and the next go must
# reach the party in the same step, or a save between them would play the
# go again from the new space.
func test_s34_a_go_reaches_the_save_all_at_once() -> Variant:
	_new_party([CPU, CPU, CPU, CPU], _seed_rolling(0, 2))
	var park := await _open_park()
	var err := ""
	var timer := get_tree().create_timer(LONGEST_GO + 0.5)
	while timer.time_left > 0.0:
		await get_tree().physics_frame
		var moved := int(_party().call(&"space", 0)) != 0
		var passed := int(_party().call(&"mover")) != 0
		if moved != passed:
			err = "the seat's new space and the next seat's go should reach the party together: space %d, mover %d" % [_party().call(&"space", 0), _party().call(&"mover")]
			break
		if moved:
			break
	if err == "" and int(_party().call(&"space", 0)) != 2:
		err = "P1 should have rolled 2 and moved to space 2: %d" % _party().call(&"space", 0)
	_close(park)
	return err


func test_s34_a_lap_goes_round_past_the_start() -> Variant:
	_new_party([CPU, CPU, CPU, CPU], _seed_rolling(0, 3), [28, 0, 0, 0])
	var park := await _open_park()
	var guest := park.get_node("Guests/Guest1") as Node2D
	var err := ""
	if not await _wait_for(func() -> bool: return int(_party().call(&"mover")) == 1, LONGEST_GO + 0.5):
		err = "P1's go should end"
	elif int(_party().call(&"space", 0)) != 1:
		err = "from space 28 a roll of 3 should end on space 1, round past the start: %d" % _party().call(&"space", 0)
	else:
		var want: Vector2 = park.get_node("Board").call(&"position_of", 1) + STANDING[0]
		if guest.position.distance_to(want) > 1.0:
			err = "from space 28 a roll of 3 should walk the guest round past the start to space 1, %s: it stands at %s" % [want, guest.position]
	_close(park)
	return err


# From step 36 a minigame plays between the turns: test_s36_ tests take over.
func test_s34_s35_after_four_goes_the_next_turn() -> Variant:
	# No seat rolls a 6 to the event space, which could move a guest.
	_new_party([CPU, CPU, CPU, CPU], _seed_without(6))
	var rolls: Array = []
	for n in 4:
		rolls.append(_party().call(&"roll", n))
	var park := await _open_park()
	var err := ""
	var seen: Array = []
	var timer := get_tree().create_timer(4 * LONGEST_GO + 1.0)
	while int(_party().call(&"turn")) == 1 and timer.time_left > 0.0:
		var who := str((park.get_node("Top/Screen/Turn/Lines/Who") as Label).text)
		if who.ends_with("to roll") and not seen.has(who):
			seen.append(who)
		await get_tree().process_frame
	var number := str((park.get_node("Top/Screen/Turn/Lines/Number") as Label).text)
	if int(_party().call(&"turn")) != 2 or int(_party().call(&"mover")) != 0:
		err = "after the four goes, turn 2 should start with P1's: turn %d, mover %d" % [_party().call(&"turn"), _party().call(&"mover")]
	elif seen != ["P1 to roll", "P2 to roll", "P3 to roll", "P4 to roll"]:
		err = "the seats should roll in seat order: %s" % [seen]
	elif number != "Turn 2":
		err = "the banner should say Turn 2: '%s'" % number
	else:
		for n in 4:
			if int(_party().call(&"space", n)) != rolls[n]:
				err = "seat %d rolled %d and should stand on space %d: %d" % [n + 1, rolls[n], rolls[n], _party().call(&"space", n)]
	_close(park)
	return err


# The others stand across the park, so the whole crowd would need the
# smallest zoom; the mover alone is shown close, at zoom 1. P1 walks from
# space 1 to space 7, a coin space.
func test_s34_the_camera_follows_the_mover() -> Variant:
	_new_party([CPU, CPU, CPU, CPU], _seed_rolling(0, 6), [1, 15, 15, 15])
	var park := await _open_park()
	var camera := park.get_node("Camera") as Camera2D
	var guest := park.get_node("Guests/Guest1") as Node2D
	var err := ""
	if camera.get(&"focus") != guest:
		err = "the camera should follow P1's guest on P1's go"
	else:
		var timer := get_tree().create_timer(LONGEST_GO + 0.5)
		while int(_party().call(&"mover")) == 0 and err == "":
			if timer.time_left <= 0.0:
				err = "P1's go should be over within %.1f s" % LONGEST_GO
			await get_tree().process_frame
			if not _screen(camera).has_point(guest.global_position + Vector2(0, -16)):
				err = "the walking guest should stay on the screen: %s, %s" % [guest.global_position, _screen(camera)]
			elif camera.zoom != Vector2.ONE:
				err = "the camera should show the guest whose go it is alone, close up at zoom 1, not the whole crowd: %s" % camera.zoom
		var p2 := park.get_node("Guests/Guest2")
		if err == "" and not await _wait_for(func() -> bool: return camera.get(&"focus") == p2, NEWS_TIME + 0.5):
			err = "on P2's go the camera should follow P2's guest"
	_close(park)
	return err


func test_s34_a_pause_holds_the_roll_and_the_walk() -> Variant:
	_new_party([CPU, CPU, CPU, CPU], _seed_rolling(0, 6))
	var park := await _open_park()
	var guest := park.get_node("Guests/Guest1") as Node2D
	get_tree().paused = true
	await _wait_seconds_always(CPU_WAIT + 1.0)
	var err := ""
	if int(_party().call(&"mover")) != 0 or str((park.get_node("Top/Screen/Turn/Lines/Who") as Label).text) != "P1 to roll":
		err = "a pause should hold a CPU's roll"
	get_tree().paused = false
	if err == "":
		await _wait_seconds(CPU_WAIT + 0.6 + 1.0)
		get_tree().paused = true
		var held := guest.global_position
		await _wait_seconds_always(1.0)
		if not guest.global_position.is_equal_approx(held):
			err = "a pause should hold the walk: %s, then %s" % [held, guest.global_position]
		get_tree().paused = false
	_close(park)
	return err


func test_s34_only_the_mover_is_asked_to_roll() -> Variant:
	_new_party([KEY_SET_A, KEY_SET_B, CPU, CPU], 1999)
	var park := await _open_park()
	var err := ""
	var shown := _shown_prompts(park)
	if shown != [true, false, false, false]:
		err = "on P1's go only P1's prompt should show: %s" % [shown]
	if err == "":
		await _tap_key(KEY_F)
		var who := park.get_node("Top/Screen/Turn/Lines/Who") as Label
		await _wait_for(func() -> bool: return who.text == "P2 to roll", LONGEST_GO + 0.5)
		await _wait_physics(2)
		shown = _shown_prompts(park)
		if shown != [false, true, false, false]:
			err = "on P2's go only P2's prompt should show: %s" % [shown]
		elif str((park.get_node("SeatPrompts/Prompt2") as Node).get(&"device")) != str(KEY_SET_B):
			err = "P2's prompt should show key set B's key"
	if err == "":
		# P1 has had its go: a controller taking the seat over shows nothing.
		_party().call(&"hand_over", 0, PAD)
		await _wait_physics(2)
		if _shown_prompts(park)[0]:
			err = "a seat that has had its go should show no prompt when another device takes it over"
	if err == "":
		# Key set A's Action is nobody's now: P2, on key set B, doesn't roll.
		await _tap_key(KEY_F)
		await _wait_physics(10)
		if str((park.get_node("Top/Screen/Turn/Lines/Who") as Label).text) != "P2 to roll":
			err = "only the mover's own device should roll: key set A's F rolled for P2, on key set B"
	if err == "":
		_party().call(&"hand_over", 1, CPU)
		await _wait_physics(2)
		if _shown_prompts(park)[1]:
			err = "a seat handed to a CPU should show no prompt"
		elif not await _wait_for(func() -> bool: return int(_party().call(&"mover")) == 2, LONGEST_GO + 0.5):
			err = "a seat handed to a CPU while it waits should still roll"
	_close(park)
	return err


func test_s34_a_party_carried_on_goes_on_from_its_go() -> Variant:
	_new_party([CPU, CPU, CPU, CPU], 606, [3, 7, 11, 2], 3, 2)
	var park := await _open_park()
	var err := ""
	var lines := [str((park.get_node("Top/Screen/Turn/Lines/Number") as Label).text), str((park.get_node("Top/Screen/Turn/Lines/Who") as Label).text)]
	if lines != ["Turn 3", "P3 to roll"]:
		err = "a party saved on turn 3 at P3's go should go on from there: %s" % [lines]
	elif (park.get_node("Camera") as Camera2D).get(&"focus") != park.get_node("Guests/Guest3"):
		err = "the camera should follow P3's guest"
	_close(park)
	return err


# Step 35: spaces and the Prize Stall ---------------------------------------

const PARK_SCRIPT := "res://scripts/park.gd"
## The events, as park.gd's Event numbers them.
const GUST := 0
const SWAP := 1
const SHOWER := 2
## What a trophy costs at the Prize Stall, and the coins a shower brings.
const PRICE := 20
const SHOWER_COINS := 10
## The most a go with a trade at the stall can take: a CPU's wait there and
## the news of the trade as well.
const LONGEST_TRADE := LONGEST_GO + CPU_WAIT + NEWS_TIME


func test_s35_a_coin_space_gives_three_coins() -> Variant:
	_new_party([CPU, CPU, CPU, CPU], _seed_rolling(0, 1))
	var park := await _open_park()
	var err := ""
	if int(_party().call(&"coins", 0)) != 0:
		err = "a new party's seats should have no coins"
	elif not await _wait_for(func() -> bool: return int(_party().call(&"mover")) == 1, LONGEST_GO):
		err = "P1's go should end"
	elif int(_party().call(&"coins", 0)) != 3 or _who(park) != "P1: +3 coins":
		err = "landing on a coin space should give P1 3 coins, and the banner say 'P1: +3 coins': %d, '%s'" % [_party().call(&"coins", 0), _who(park)]
	elif not (park.get_node("CoinSound") as AudioStreamPlayer).playing:
		err = "the coin sound should play"
	_close(park)
	return err


func test_s35_a_loss_takes_three_never_below_none() -> Variant:
	_new_party([CPU, CPU, CPU, CPU], 1)
	_party().call(&"add_coins", 0, 5)
	_party().call(&"add_coins", 1, 1)
	_state()["seed"] = _seed_where([3, 3, 3, 0])
	var park := await _open_park()
	var err := ""
	if not await _wait_for(func() -> bool: return int(_party().call(&"mover")) == 1, LONGEST_GO):
		err = "P1's go should end"
	elif int(_party().call(&"coins", 0)) != 2 or _who(park) != "P1: -3 coins":
		err = "a loss space should take 3 of P1's 5 coins, and the banner say 'P1: -3 coins': %d, '%s'" % [_party().call(&"coins", 0), _who(park)]
	elif not (park.get_node("LossSound") as AudioStreamPlayer).playing:
		err = "the loss sound should play"
	elif not await _wait_for(func() -> bool: return int(_party().call(&"mover")) == 2, LONGEST_GO + NEWS_TIME):
		err = "P2's go should end"
	elif int(_party().call(&"coins", 1)) != 0 or _who(park) != "P2: -1 coin":
		err = "a loss space should take only the 1 coin P2 has, and the banner say 'P2: -1 coin': %d, '%s'" % [_party().call(&"coins", 1), _who(park)]
	elif not await _wait_for(func() -> bool: return int(_party().call(&"mover")) == 3, LONGEST_GO + NEWS_TIME):
		err = "P3's go should end"
	elif int(_party().call(&"coins", 2)) != 0 or _who(park) != "P3 has no coins to lose":
		err = "P3, with no coins, should lose none, and the banner say 'P3 has no coins to lose': %d, '%s'" % [_party().call(&"coins", 2), _who(park)]
	_close(park)
	return err


func test_s35_events_come_from_the_seed() -> Variant:
	var script := load(PARK_SCRIPT) as Script
	_new_party([CPU, CPU, CPU, CPU], 1)
	var drawn := {}
	for s in range(1, 60):
		_state()["seed"] = s
		var event: int = script.call(&"draw_event", 0)
		if int(script.call(&"draw_event", 0)) != event:
			return "the same seed, turn and seat should draw the same event again"
		drawn[event] = true
	if drawn.has(GUST) or drawn.size() != 2:
		return "with no trophies about, an event should be a swap or a shower, never a gust: %s" % [drawn.keys()]
	_party().call(&"add_trophies", 1, 1)
	drawn.clear()
	# Draws in which all four seats draw alike: about 1 in 27 by chance.
	var alike := 0
	for s in range(1, 60):
		_state()["seed"] = s
		var events := {}
		for n in 4:
			events[script.call(&"draw_event", n)] = true
		drawn.merge(events)
		if events.size() == 1:
			alike += 1
	if drawn.size() != 3:
		return "with the leader holding a trophy, an event may be any of the three: %s" % [drawn.keys()]
	if alike > 10:
		return "each seat should draw its own event: all four drew alike for %d seeds of 59" % alike
	return ""


func test_s35_a_gust_blows_a_trophy_from_the_leader_to_the_last() -> Variant:
	# P2 leads with two trophies; P3 has coins; P1 and P4 have nothing, and
	# of those two the later seat stands last: P4.
	_new_party([CPU, CPU, CPU, CPU], 1)
	_party().call(&"add_trophies", 1, 2)
	_party().call(&"add_coins", 2, 4)
	_state()["seed"] = _seed_where([6, 0, 0, 0], 0, GUST)
	var park := await _open_park()
	var err := ""
	if not await _wait_for(func() -> bool: return int(_party().call(&"mover")) == 1, LONGEST_GO):
		err = "P1's go should end"
	else:
		var trophies: Array = []
		for n in 4:
			trophies.append(int(_party().call(&"trophies", n)))
		if int(_party().call(&"space", 0)) != 6:
			err = "P1 should land on the event space, 6: %d" % _party().call(&"space", 0)
		elif trophies != [0, 1, 0, 1] or _who(park) != "Gust: P2's trophy to P4":
			err = "a gust should blow one of P2's trophies to P4, and the banner say 'Gust: P2's trophy to P4': %s, '%s'" % [trophies, _who(park)]
		elif not (park.get_node("Trophy/Sound") as AudioStreamPlayer).playing:
			err = "the trophy sound should play"
	_close(park)
	return err


func test_s35_a_swap_trades_places() -> Variant:
	_new_party([CPU, CPU, CPU, CPU], 1, [0, 10, 15, 20])
	_state()["seed"] = _seed_where([6, 0, 0, 0], 0, SWAP)
	var park := await _open_park()
	var board := park.get_node("Board")
	var err := ""
	if not await _wait_for(func() -> bool: return int(_party().call(&"mover")) == 1, LONGEST_GO):
		err = "P1's go should end"
	else:
		var spaces: Array = []
		for n in 4:
			spaces.append(int(_party().call(&"space", n)))
		# The seat P1 swapped with: the one that stood where P1 stands now.
		var other := [0, 10, 15, 20].find(spaces[0])
		if other < 1 or spaces[other] != 6:
			err = "P1 should land on the event space, 6, and swap spaces with another seat: %s" % [spaces]
		elif _who(park) != "Swap: P1 and P%d" % (other + 1):
			err = "the banner should say 'Swap: P1 and P%d': '%s'" % [other + 1, _who(park)]
		elif not (park.get_node("SwapSound") as AudioStreamPlayer).playing:
			err = "the swap sound should play"
		elif (park.get_node("Camera") as Camera2D).get(&"focus") != null:
			err = "the camera should show the crowd, both guests, as they swap"
		else:
			var mine := park.get_node("Guests/Guest1") as Node2D
			var theirs := park.get_node("Guests/Guest%d" % (other + 1)) as Node2D
			var mine_to: Vector2 = board.call(&"position_of", spaces[0]) + STANDING[0]
			var theirs_to: Vector2 = board.call(&"position_of", 6) + STANDING[other]
			await _wait_physics(3)
			var away := mine.position.distance_to(board.call(&"position_of", 6) + STANDING[0])
			if away < 0.5 or mine.position.distance_to(mine_to) < 0.5:
				err = "P1's guest should slide across to its new space, not jump: %s" % mine.position
			elif not await _wait_for(func() -> bool: return mine.position.distance_to(mine_to) < 0.5 and theirs.position.distance_to(theirs_to) < 0.5, 1.0):
				err = "both guests should stand on their new spaces after the slide: %s, %s" % [mine.position, theirs.position]
	_close(park)
	return err


func test_s35_a_shower_rains_coins_on_the_last() -> Variant:
	_new_party([CPU, CPU, CPU, CPU], 1)
	var coins := [5, 3, 8, 1]
	for n in 4:
		_party().call(&"add_coins", n, coins[n])
	_state()["seed"] = _seed_where([6, 0, 0, 0], 0, SHOWER)
	var park := await _open_park()
	var err := ""
	if not await _wait_for(func() -> bool: return int(_party().call(&"mover")) == 1, LONGEST_GO):
		err = "P1's go should end"
	else:
		var after: Array = []
		for n in 4:
			after.append(int(_party().call(&"coins", n)))
		if after != [5, 3, 8, 1 + SHOWER_COINS] or _who(park) != "Shower: P4 +10 coins":
			err = "a shower should give P4, the last, 10 coins, and the banner say 'Shower: P4 +10 coins': %s, '%s'" % [after, _who(park)]
		elif not (park.get_node("CoinSound") as AudioStreamPlayer).playing:
			err = "the coin sound should play"
	_close(park)
	return err


# P1, a person with 25 coins, passes the stall: a roll of 3 from space 28
# ends on space 1, a coin space.
func test_s35_passing_the_stall_offers_a_trophy() -> Variant:
	_new_party([KEY_SET_A, CPU, CPU, CPU], 1, [28, 0, 0, 0])
	_party().call(&"add_coins", 0, 25)
	_state()["seed"] = _seed_where([3, 0, 0, 0])
	var park := await _open_park()
	var offer := park.get_node("Top/Screen/Turn/Lines/Offer") as Control
	var trade := park.get_node("Top/Screen/Turn/Lines/Offer/Trade") as Node
	var keep := park.get_node("Top/Screen/Turn/Lines/Offer/Keep") as Node
	var trophy := park.get_node("Trophy") as Node2D
	var guest := park.get_node("Guests/Guest1") as Node2D
	var err := ""
	await _tap_key(KEY_F)
	if not await _wait_for(func() -> bool: return offer.visible, LONGEST_GO):
		err = "passing the Prize Stall with 25 coins, P1 should be offered a trophy"
	elif _who(park) != "P1: a trophy for 20 coins?":
		err = "the banner should ask 'P1: a trophy for 20 coins?': '%s'" % _who(park)
	elif [trade.get(&"action"), trade.get(&"text"), trade.get(&"device"), keep.get(&"action"), keep.get(&"text"), keep.get(&"device")] != [&"action", "Trade", KEY_SET_A, &"move_down", "Keep", KEY_SET_A]:
		err = "the offer should show P1's own Action to Trade and Down to Keep"
	if err == "":
		# A person isn't hurried, and nothing reaches the party while they
		# choose: a save now plays the go again.
		await _wait_seconds(CPU_WAIT + 0.7)
		if not offer.visible or _seat_state(0) != [28, 25, 0, 0]:
			err = "while P1 chooses, the offer should wait and the party stay as it was: %s, %s" % [offer.visible, _seat_state(0)]
	if err == "":
		await _tap_key(KEY_F)
		if offer.visible or _who(park) != "P1 buys a trophy!":
			err = "Action should trade: the offer should hide and the banner say 'P1 buys a trophy!': shown %s, '%s'" % [offer.visible, _who(park)]
		elif not trophy.visible or trophy.global_position.distance_to(guest.global_position + Vector2(0, -44)) > 2.0:
			err = "a trophy should pop up over P1's guest: %s, %s" % [trophy.visible, trophy.global_position]
		elif not (park.get_node("Trophy/Sound") as AudioStreamPlayer).playing:
			err = "the trophy sound should play"
		elif _seat_state(0) != [28, 25, 0, 0]:
			err = "the trade should reach the party with the rest of the go, not before: %s" % [_seat_state(0)]
	if err == "":
		err = str(await _go_reaches_the_party_at_once([1, 25 - PRICE + 3, 1, 1], NEWS_TIME + 0.5))
	if err == "" and not await _wait_for(func() -> bool: return not trophy.visible, NEWS_TIME + 0.5):
		err = "the trophy should fade and go"
	_close(park)
	return err


func test_s35_down_keeps_the_coins() -> Variant:
	_new_party([KEY_SET_A, CPU, CPU, CPU], 1, [28, 0, 0, 0])
	_party().call(&"add_coins", 0, 25)
	_state()["seed"] = _seed_where([3, 0, 0, 0])
	var park := await _open_park()
	var offer := park.get_node("Top/Screen/Turn/Lines/Offer") as Control
	var err := ""
	# Down says no only to the offer: it doesn't roll the die.
	await _tap_key(KEY_S)
	await _wait_physics(2)
	if _who(park) != "P1 to roll":
		err = "Down shouldn't roll the die: '%s'" % _who(park)
	if err == "":
		await _tap_key(KEY_F)
		if not await _wait_for(func() -> bool: return offer.visible, LONGEST_GO):
			err = "passing the Prize Stall with 25 coins, P1 should be offered a trophy"
	if err == "":
		# Key set B takes the seat over: the offer shows its keys, and its Down
		# says no.
		_party().call(&"hand_over", 0, KEY_SET_B)
		await _wait_physics(2)
		var devices := [park.get_node("Top/Screen/Turn/Lines/Offer/Trade").get(&"device"), park.get_node("Top/Screen/Turn/Lines/Offer/Keep").get(&"device")]
		if devices != [KEY_SET_B, KEY_SET_B]:
			err = "the offer should follow the seat to key set B's keys: %s" % [devices]
	if err == "":
		await _tap_key(KEY_DOWN)
		if offer.visible or _who(park) != "P1 keeps the coins" or (park.get_node("Trophy") as Node2D).visible:
			err = "Down should keep the coins: the offer should hide, no trophy show and the banner say 'P1 keeps the coins': shown %s, '%s'" % [offer.visible, _who(park)]
		else:
			err = str(await _go_reaches_the_party_at_once([1, 25 + 3, 0, 1], NEWS_TIME + 0.5))
	_close(park)
	return err


# P1 passes the stall with 19 coins; P2, with 30, leaves the start.
func test_s35_no_offer_without_the_coins_or_leaving_the_start() -> Variant:
	_new_party([CPU, CPU, CPU, CPU], 1, [28, 0, 0, 0])
	_party().call(&"add_coins", 0, PRICE - 1)
	_party().call(&"add_coins", 1, 30)
	_state()["seed"] = _seed_where([3, 0, 0, 0])
	var park := await _open_park()
	var err := ""
	var seen := {}
	var timer := get_tree().create_timer(2 * LONGEST_TRADE)
	while int(_party().call(&"mover")) < 2 and timer.time_left > 0.0:
		seen[_who(park)] = true
		await get_tree().process_frame
	var asked := seen.keys().filter(func(text: String) -> bool: return text.contains("trophy"))
	if int(_party().call(&"mover")) < 2:
		err = "P1's and P2's goes should end"
	elif not asked.is_empty():
		err = "a seat without 20 coins, or leaving the start, should be offered nothing: %s" % [asked]
	elif int(_party().call(&"coins", 0)) != PRICE - 1 + 3 or int(_party().call(&"trophies", 1)) != 0:
		err = "P1 should keep its coins and gain 3, and P2 buy nothing: %d, %d" % [_party().call(&"coins", 0), _party().call(&"trophies", 1)]
	_close(park)
	return err


# A CPU with 20 coins lands on the stall: a roll of 3 from space 27.
func test_s35_landing_on_the_stall_a_cpu_trades() -> Variant:
	_new_party([CPU, CPU, CPU, CPU], 1, [27, 0, 0, 0])
	_party().call(&"add_coins", 0, PRICE)
	_state()["seed"] = _seed_where([3, 0, 0, 0])
	var park := await _open_park()
	var offer := park.get_node("Top/Screen/Turn/Lines/Offer") as Control
	var err := ""
	var seen: Array = []
	# The physics steps from the question to the answer.
	var asked_at := -1
	var thought := 0
	var shown := false
	var timer := get_tree().create_timer(LONGEST_TRADE)
	while int(_party().call(&"mover")) == 0 and timer.time_left > 0.0:
		var who := _who(park)
		if seen.is_empty() or seen.back() != who:
			seen.append(who)
			if who.ends_with("?"):
				asked_at = Engine.get_physics_frames()
			elif who.ends_with("!") and asked_at != -1:
				thought = Engine.get_physics_frames() - asked_at
		shown = shown or offer.visible
		await get_tree().physics_frame
	if not seen.has("P1: a trophy for 20 coins?") or not seen.has("P1 buys a trophy!"):
		err = "a CPU landing on the stall with 20 coins should be offered a trophy and buy it: %s" % [seen]
	elif thought < roundi((CPU_WAIT - 0.1) * Engine.physics_ticks_per_second):
		err = "a CPU should think for %.1f s at the stall: %d physics steps" % [CPU_WAIT, thought]
	elif shown:
		err = "a CPU's seat should show no Trade and Keep prompts"
	elif _seat_state(0) != [0, 0, 1, 1]:
		err = "P1 should stand on the stall with a trophy and no coins left: %s" % [_seat_state(0)]
	_close(park)
	return err


# Step 36: a minigame after every turn ---------------------------------------

const MINIGAME_DIR := "res://data/minigames"
## A free-for-all, a 1 vs 3 and a 2 vs 2, as MinigameData's Kind numbers
## them.
const FREE_FOR_ALL := 0
## How long the banner names the minigame; how long a minigame with only
## CPUs takes to start, from its rules card to Go!; and how long its results
## stay.
const MINIGAME_TIME := 2.0
const MINIGAME_START := 1.5 + 4 * 0.6
const RESULTS_TIME := 0.8 + 2.5


func test_s36_the_seed_chooses_the_minigame() -> Variant:
	var script := load(PARK_SCRIPT) as Script
	_new_party([CPU, CPU, CPU, CPU], 1)
	var kinds := [0, 0, 0]
	var ids := {}
	for s in range(1, 301):
		_state()["seed"] = s
		var data: Resource = script.call(&"choose_minigame")
		var again: Resource = script.call(&"choose_minigame")
		if data == null or again != data:
			return "the same seed and turn should choose the same minigame: %s, then %s" % [data, again]
		kinds[int(data.get(&"kind"))] += 1
		ids[data.get(&"id")] = true
	if kinds[0] < 160 or kinds[0] > 240 or kinds[1] < 25 or kinds[2] < 25:
		return "a free-for-all should come about four times in six, 1 vs 3 and 2 vs 2 once each: %s of 300" % [kinds]
	if ids.size() != _minigames().size():
		return "with none played yet, any minigame may come: %d of %d" % [ids.size(), _minigames().size()]
	return ""


func test_s36_the_least_played_of_its_kind() -> Variant:
	var script := load(PARK_SCRIPT) as Script
	_new_party([CPU, CPU, CPU, CPU], 1)
	# Every free-for-all played once but two, played not at all.
	var fresh: Array = []
	var played := {}
	for data in _minigames():
		if int(data.get(&"kind")) == FREE_FOR_ALL:
			if fresh.size() < 2:
				fresh.append(data.get(&"id"))
			else:
				played[data.get(&"id")] = 1
	_state()["played"] = played
	var chosen := {}
	for s in range(1, 301):
		_state()["seed"] = s
		var data: Resource = script.call(&"choose_minigame")
		if int(data.get(&"kind")) == FREE_FOR_ALL:
			chosen[data.get(&"id")] = true
	fresh.sort()
	var got := chosen.keys()
	got.sort()
	if got != fresh:
		return "a free-for-all should be one of those played least, %s: %s" % [fresh, got]
	return ""


func test_s36_after_four_goes_a_minigame() -> Variant:
	_new_party([CPU, CPU, CPU, CPU], _seed_without(6))
	var want: Resource = (load(PARK_SCRIPT) as Script).call(&"choose_minigame")
	var park := await _open_park()
	var err := ""
	if not await _wait_for(func() -> bool: return int(_party().call(&"mover")) == 4, 4 * LONGEST_GO + 1.0):
		err = "the four seats should have their goes"
	elif not await _wait_for(func() -> bool: return _number(park) == "Minigame!", NEWS_TIME + 0.5):
		err = "after the four goes the banner should say 'Minigame!': '%s'" % _number(park)
	elif _who(park) != str(want.get(&"display_name")):
		err = "the banner should name the turn's minigame, %s: '%s'" % [want.get(&"display_name"), _who(park)]
	elif not (park.get_node("MinigameSound") as AudioStreamPlayer).playing:
		err = "the minigame's sound should play"
	elif (park.get_node("Camera") as Camera2D).get(&"focus") != null:
		err = "the camera should show everyone as the minigame is named"
	elif await _wait_for(func() -> bool: return _scene_path() != PARK_SCENE, MINIGAME_TIME - 0.2):
		err = "the banner should name the minigame for %.1f s before it opens" % MINIGAME_TIME
	elif not await _wait_for(func() -> bool: return _scene_path() == str(want.get(&"scene")), 0.2 + 0.5):
		err = "%.1f s later the minigame should open, %s: %s" % [MINIGAME_TIME, want.get(&"scene"), _scene_path()]
	elif not get_tree().current_scene.get(&"after_turn"):
		err = "the minigame should know it comes after a turn of the board"
	elif int(_party().call(&"turn")) != 1 or int(_party().call(&"mover")) != 4:
		err = "until the minigame ends the party should stay at the end of turn 1: turn %d, mover %d" % [_party().call(&"turn"), _party().call(&"mover")]
	_close(get_tree().current_scene)
	_close(park)
	return err


func test_s36_the_minigame_moves_the_party_on() -> Variant:
	# A party saved after the last go: the park goes straight to the
	# minigame.
	_new_party([CPU, CPU, CPU, CPU], 4242, [3, 7, 11, 2], 1, 4)
	var want: Resource = (load(PARK_SCRIPT) as Script).call(&"choose_minigame")
	var id := str(want.get(&"id"))
	var park := await _open_park()
	var err := ""
	var minigame: Node = null
	if not await _wait_for(func() -> bool: return _scene_path() == str(want.get(&"scene")), MINIGAME_TIME + 0.5):
		err = "a party saved after the last go should open the turn's minigame, %s: %s" % [want.get(&"scene"), _scene_path()]
	else:
		minigame = get_tree().current_scene
		if not await _wait_for(func() -> bool: return minigame.get(&"playing"), MINIGAME_START + 1.0):
			err = "the minigame should start"
	if err == "":
		var before := [_party().call(&"turn"), _party().call(&"mover"), _party().call(&"played", id), _coins()]
		minigame.call(&"end")
		var after := [_party().call(&"turn"), _party().call(&"mover"), _party().call(&"played", id), _coins()]
		if before.slice(0, 3) != [1, 4, 0] or after.slice(0, 3) != [2, 0, 1]:
			err = "the minigame's end should count it played and start turn 2 at P1's go: %s, then %s" % [before, after]
		elif after[3] == before[3]:
			err = "the minigame should pay its coins in the same moment: %s" % [after[3]]
	if err == "" and not await _wait_for(func() -> bool: return _scene_path() == PARK_SCENE, RESULTS_TIME + 1.0):
		err = "after the results the park should open again: %s" % _scene_path()
	if err == "":
		await _wait_physics(2)
		var back := get_tree().current_scene
		var lines := [_number(back), _who(back)]
		var spaces: Array = []
		for n in 4:
			spaces.append((back.get_node("Guests/Guest%d" % (n + 1)) as Node2D).position.distance_to(back.get_node("Board").call(&"position_of", [3, 7, 11, 2][n]) + STANDING[n]) < 0.5)
		if lines != ["Turn 2", "P1 to roll"]:
			err = "back in the park, turn 2 should start with P1's go: %s" % [lines]
		elif spaces != [true, true, true, true]:
			err = "each guest should stand on its space again: %s" % [spaces]
	_close(get_tree().current_scene)
	_close(minigame)
	_close(park)
	return err


func test_s36_free_play_leaves_the_turn_alone() -> Variant:
	_new_party([CPU, CPU, CPU, CPU], 99, [0, 0, 0, 0], 3, 4)
	var data := _minigames()[0]
	var minigame := (load(str(data.get(&"scene"))) as PackedScene).instantiate() as Node2D
	get_tree().root.add_child(minigame)
	get_tree().current_scene = minigame
	var err := ""
	if minigame.get(&"after_turn"):
		err = "a minigame should not count as after a turn unless the park says so"
	elif not await _wait_for(func() -> bool: return minigame.get(&"playing"), MINIGAME_START + 1.0):
		err = "the minigame should start"
	else:
		minigame.call(&"end")
		var state := [_party().call(&"turn"), _party().call(&"mover"), _party().call(&"played", data.get(&"id"))]
		if state != [3, 4, 0]:
			err = "a minigame played on its own, as Free Play's, should leave the party's turn and plays alone: %s" % [state]
	_close(minigame)
	return err


# Step 37: the last turn and the winner ----------------------------------------

const JOIN_SCENE := "res://scenes/join.tscn"
const TITLE_SCENE := "res://shell/title.tscn"
## How many turns a party plays, as the join screen offers them.
const LENGTHS: Array[int] = [10, 15, 20]
## How long the banner says the party is over before the final standings.
const END_TIME := 2.0


func test_s37_ten_turns_or_more() -> Variant:
	_new_party([KEY_SET_A, CPU, CPU, CPU], 1)
	var party := _party()
	var lengths: Variant = (party.get_script() as Script).get_script_constant_map().get("LENGTHS")
	if lengths != LENGTHS:
		return "Party.LENGTHS should offer %s turns: %s" % [LENGTHS, lengths]
	if int(party.call(&"turns")) != 10:
		return "a new party should play ten turns: %d" % party.call(&"turns")
	party.call(&"set_turns", 15)
	_state()["turn"] = 15
	var on_the_last: bool = party.call(&"is_over")
	_state()["turn"] = 16
	var after_it: bool = party.call(&"is_over")
	if int(party.call(&"turns")) != 15 or on_the_last or not after_it:
		return "a party of 15 turns should be over after turn 15, not during it: %s, then %s" % [on_the_last, after_it]
	return ""


func test_s37_level_seats_share_first_place() -> Variant:
	var cases := [
		# Trophies, coins, then the winners and each seat's place.
		[[1, 2, 2, 0], [30, 5, 5, 40], [1, 2], [3, 1, 1, 4]],
		[[0, 0, 0, 0], [3, 9, 8, 9], [1, 3], [4, 1, 3, 1]],
		[[2, 0, 0, 0], [0, 50, 50, 50], [0], [1, 2, 2, 2]],
	]
	for case: Array in cases:
		_final_party([KEY_SET_A, CPU, CPU, CPU], case[0], case[1])
		var winners: Array = _party().call(&"winners")
		var places: Array = []
		for n in 4:
			places.append(int(_party().call(&"place", n)))
		if winners != case[2] or places != case[3]:
			return "with trophies %s and coins %s the winners should be %s and the places %s: %s, %s" % [case[0], case[1], case[2], case[3], winners, places]
	return ""


func test_s37_the_host_chooses_how_many_turns() -> Variant:
	var join := await _open_join()
	await _tap_key(KEY_F)
	await _tap_pad(0, JOY_BUTTON_A)
	var colour := int(_party().call(&"colour", 0))
	await _tap_key(KEY_F)
	var lengths := join.get_node("Layout/Lengths") as Control
	var err := ""
	if not lengths.visible or _heading(join) != "How many turns?" or _scene_path() != JOIN_SCENE:
		err = "the host's Action should ask how many turns: '%s', the lengths shown %s" % [_heading(join), lengths.visible]
	elif _chosen(join) != [true, false, false]:
		err = "ten turns should be chosen first: %s" % [_chosen(join)]
	elif _hints(join) != ["Start", "Back"]:
		err = "the hints should say Action starts and Pause goes back: %s" % [_hints(join)]
	if err == "":
		await _tap_pad(0, JOY_BUTTON_DPAD_RIGHT)
		await _tap_pad(0, JOY_BUTTON_A)
		if _chosen(join) != [true, false, false] or _scene_path() != JOIN_SCENE:
			err = "only the host chooses: another seat's Right and Action should do nothing: %s" % [_chosen(join)]
	if err == "":
		await _tap_key(KEY_D)
		if _chosen(join) != [false, true, false] or int(_party().call(&"colour", 0)) != colour:
			err = "the host's Right should choose 15 turns, not a colour: %s, colour %d" % [_chosen(join), _party().call(&"colour", 0)]
		elif not (join.get_node("PickSound") as AudioStreamPlayer).playing:
			err = "choosing a length should play the pick sound"
	if err == "":
		await _tap_key(KEY_A)
		await _tap_key(KEY_A)
		if _chosen(join) != [false, false, true]:
			err = "Left from ten turns should go round to twenty: %s" % [_chosen(join)]
	if err == "":
		await _tap_key(KEY_ESCAPE)
		if lengths.visible or _heading(join) != "Who's playing?" or _hints(join) != ["Join / Start", "Leave"]:
			err = "the host's Pause should go back to the seats: '%s', %s" % [_heading(join), _hints(join)]
		elif int(_party().call(&"seat_of", KEY_SET_A)) != 0:
			err = "going back should leave the host in their seat"
	if err == "":
		await _tap_key(KEY_F)
		await _tap_key(KEY_F)
		await _wait_physics(2)
		if _scene_path() != PARK_SCENE or int(_party().call(&"turns")) != 20:
			err = "the host's Action should start a party of the turns chosen, 20: %s, %d turns" % [_scene_path(), _party().call(&"turns")]
	_close(get_tree().current_scene)
	_close(join)
	return err


func test_s37_the_hosts_controller_unplugged() -> Variant:
	var join := await _open_join()
	await _tap_pad(0, JOY_BUTTON_A)
	await _tap_key(KEY_F)
	await _tap_pad(0, JOY_BUTTON_A)
	var lengths := join.get_node("Layout/Lengths") as Control
	var asked := lengths.visible
	Input.joy_connection_changed.emit(0, false)
	await _wait_physics(2)
	var state := [lengths.visible, _heading(join), int(_party().call(&"seat_of", 0)), int(_party().call(&"host"))]
	await _tap_key(KEY_F)
	var asked_again := lengths.visible
	_close(join)
	if not asked:
		return "the controller's Action should ask how many turns"
	if state != [false, "Who's playing?", -1, 1]:
		return "with the host's controller gone the seats should show again, the host's seat open and set A's the host's: %s" % [state]
	if not asked_again:
		return "the new host's Action should ask how many turns"
	return ""


func test_s37_the_mouse_chooses_too() -> Variant:
	var join := await _open_join()
	await _tap_key(KEY_F)
	var start := join.get_node("Layout/Top/Start") as Button
	var lengths := join.get_node("Layout/Lengths") as Control
	start.pressed.emit()
	var asked := lengths.visible
	(join.get_node("Layout/Top/Back") as Button).pressed.emit()
	var back := not lengths.visible and _scene_path() == JOIN_SCENE
	start.pressed.emit()
	(join.get_node("Layout/Lengths/Fifteen") as Button).pressed.emit()
	var chosen := _chosen(join)
	start.pressed.emit()
	await _wait_physics(2)
	var opened := _scene_path()
	_close(get_tree().current_scene)
	_close(join)
	if not asked or not back:
		return "Start should ask how many turns, and Back go back to the seats: %s, %s" % [asked, back]
	if chosen != [false, true, false]:
		return "a click on 15 turns should choose it: %s" % [chosen]
	if opened != PARK_SCENE or int(_party().call(&"turns")) != 15:
		return "Start again should start a party of 15 turns: %s, %d turns" % [opened, _party().call(&"turns")]
	return ""


func test_s37_the_last_turn_says_so() -> Variant:
	var numbers: Array = []
	for turn in [9, 10]:
		_new_party([CPU, CPU, CPU, CPU], 1, [0, 0, 0, 0], turn)
		var park := await _open_park()
		numbers.append(_number(park))
		_close(park)
	if numbers != ["Turn 9", "Last turn!"]:
		return "the banner should name turn 9 and then say 'Last turn!': %s" % [numbers]
	return ""


# Until step 39, whose win screen counts the parties won on this couch
# (test_part7's test_s39_a_win_counts_on_this_couch).
func test_s37_s38_a_person_first_wins() -> Variant:
	_final_party([KEY_SET_A, CPU, CPU, CPU], [2, 1, 0, 0], [12, 30, 9, 9])
	var park := await _open_park()
	var screen := park.get_node("EndScreen") as CanvasLayer
	var err := ""
	if [_number(park), _who(park)] != ["Party over!", "P1 wins!"]:
		err = "after the last turn the banner should say 'Party over!' and 'P1 wins!': %s" % [[_number(park), _who(park)]]
	elif await _wait_for(func() -> bool: return screen.visible, END_TIME - 0.2):
		err = "the banner should show for %.1f s before the standings" % END_TIME
	elif not await _wait_for(func() -> bool: return screen.visible, 0.2 + 0.5):
		err = "then the end screen should open"
	elif _end_screen(park) != ["P1 wins!", "Final standings:", [
			"1st  P1  2 trophies, 12 coins", "2nd  P2  1 trophy, 30 coins",
			"3rd  P3  0 trophies, 9 coins", "3rd  P4  0 trophies, 9 coins"]]:
		err = "the win screen should name the winner over the final standings: %s" % [_end_screen(park)]
	elif not (park.get_node("WinSound") as AudioStreamPlayer).playing or (park.get_node("LoseSound") as AudioStreamPlayer).playing:
		err = "the win sound should play, not the lose sound"
	elif not get_tree().paused:
		err = "the party should pause under the end screen"
	if err == "":
		(park.get_node("EndScreen/Dim/Panel/Menu/ToTitle") as Button).pressed.emit()
		if not await _wait_for(func() -> bool: return _scene_path() == TITLE_SCENE, 1.0) or get_tree().paused:
			err = "Title should go back to the title, unpaused: %s" % _scene_path()
	get_tree().paused = false
	_close(get_tree().current_scene)
	_close(park)
	return err


func test_s37_a_cpu_first_is_the_lose_screen() -> Variant:
	_final_party([KEY_SET_A, CPU, PAD, CPU], [0, 1, 1, 3], [40, 5, 5, 2])
	var park := await _open_park()
	var screen := park.get_node("EndScreen") as CanvasLayer
	var err := ""
	var banner := [_number(park), _who(park)]
	if not await _wait_for(func() -> bool: return screen.visible, END_TIME + 0.5):
		err = "the end screen should open"
	elif banner != ["Party over!", "P4 wins!"]:
		err = "the banner should still name the winner, P4: %s" % [banner]
	elif _end_screen(park) != ["The CPUs take the trophy", "Final standings:", [
			"1st  P4  3 trophies, 2 coins", "2nd  P2  1 trophy, 5 coins",
			"2nd  P3  1 trophy, 5 coins", "4th  P1  0 trophies, 40 coins"]]:
		err = "a CPU first should be the lose screen: %s" % [_end_screen(park)]
	elif not (park.get_node("LoseSound") as AudioStreamPlayer).playing or (park.get_node("WinSound") as AudioStreamPlayer).playing:
		err = "the lose sound should play, not the win sound"
	if err == "":
		var settings := get_tree().root.get_node("Settings")
		settings.set(&"large_text", true)
		settings.call(&"apply")
		await get_tree().process_frame
		await get_tree().process_frame
		var panel := (park.get_node("EndScreen/Dim/Panel") as Control).get_global_rect()
		settings.set(&"large_text", false)
		settings.call(&"apply")
		if not Rect2(0, 0, 320, 180).encloses(panel):
			err = "at large text the end screen should still fit the screen: %s" % panel
	get_tree().paused = false
	_close(park)
	return err


# Until step 39, whose win screen counts the parties won on this couch
# (test_part7's test_s39_a_win_counts_on_this_couch).
func test_s37_s38_a_person_level_with_a_cpu_wins() -> Variant:
	_final_party([CPU, KEY_SET_A, CPU, CPU], [1, 1, 0, 1], [5, 8, 20, 8])
	var park := await _open_park()
	var screen := park.get_node("EndScreen") as CanvasLayer
	var err := ""
	if not await _wait_for(func() -> bool: return screen.visible, END_TIME + 0.5):
		err = "the end screen should open"
	elif _end_screen(park) != ["P2 and P4 win!", "Final standings:", [
			"1st  P2  1 trophy, 8 coins", "1st  P4  1 trophy, 8 coins",
			"3rd  P1  1 trophy, 5 coins", "4th  P3  0 trophies, 20 coins"]]:
		err = "a person sharing first place with a CPU should win: %s" % [_end_screen(park)]
	elif not (park.get_node("WinSound") as AudioStreamPlayer).playing:
		err = "a shared win should play the win sound"
	get_tree().paused = false
	_close(park)
	return err


func test_s37_a_whole_party_of_cpus_ends_on_a_winner() -> Variant:
	_new_party([CPU, CPU, CPU, CPU], 37)
	_party().call(&"set_turns", 2)
	var park := await _open_park()
	var ended := await _wait_for(_party_ended, 900.0)
	var plays := 0
	for count: Variant in (_state().get("played", {}) as Dictionary).values():
		plays += int(count)
	var heading := ""
	if ended:
		heading = str(_end_screen(get_tree().current_scene)[0])
	get_tree().paused = false
	if get_tree().current_scene != park:
		_close(get_tree().current_scene)
	_close(park)
	if not ended:
		return "a party of two turns with four CPUs should end: turn %d, mover %d" % [_party().call(&"turn"), _party().call(&"mover")]
	if plays != 2 or int(_party().call(&"turn")) != 3:
		return "each of the two turns should play a minigame: %d played, turn %d" % [plays, _party().call(&"turn")]
	if heading != "The CPUs take the trophy":
		return "four CPUs' party should end on the lose screen: '%s'" % heading
	return ""


# A party over after its last turn, the tenth, with each seat's trophies and
# coins.
func _final_party(devices: Array, trophies: Array, coins: Array) -> void:
	_new_party(devices, 4242, [0, 0, 0, 0], 11)
	for n in 4:
		_party().call(&"add_trophies", n, trophies[n])
		_party().call(&"add_coins", n, coins[n])


# Whether the park's end screen shows, after the party's last minigame.
func _party_ended() -> bool:
	var scene := get_tree().current_scene
	return scene != null and scene.scene_file_path == PARK_SCENE and (scene.get_node("EndScreen") as CanvasLayer).visible


# What the end screen shows: its heading, its message, and the lines of the
# final standings under the message.
func _end_screen(park: Node) -> Array:
	var menu := park.get_node("EndScreen/Dim/Panel/Menu")
	var message := menu.get_node("Message") as Label
	var lines: Array = []
	for line in menu.get_child(message.get_index() + 1).get_children():
		if line is Label:
			lines.append((line as Label).text)
	return [(menu.get_node("Heading") as Label).text, message.text, lines]


# The join screen on a new game, as the current scene.
func _open_join() -> Node:
	get_tree().root.get_node("Saves").call(&"new_run", 0)
	var join := (load(JOIN_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(join)
	get_tree().current_scene = join
	await _wait_physics(2)
	return join


func _heading(join: Node) -> String:
	return (join.get_node("Layout/Top/Heading") as Label).text


# Which of the lengths' buttons is lit.
func _chosen(join: Node) -> Array:
	var out: Array = []
	for button in join.get_node("Layout/Lengths").get_children():
		out.append((button as Button).button_pressed)
	return out


# What the join screen's two hints say.
func _hints(join: Node) -> Array:
	return [str(join.get_node("Layout/Hints/JoinHint").get(&"text")), str(join.get_node("Layout/Hints/LeaveHint").get(&"text"))]


# A controller's button pressed and let go.
func _tap_pad(device: int, button: JoyButton) -> void:
	var press := InputEventJoypadButton.new()
	press.device = device
	press.button_index = button
	press.pressed = true
	Input.parse_input_event(press)
	await _wait_physics(2)
	var up := press.duplicate() as InputEventJoypadButton
	up.pressed = false
	Input.parse_input_event(up)
	await _wait_physics(1)


# Every minigame's data.
func _minigames() -> Array[Resource]:
	var out: Array[Resource] = []
	for file in ResourceLoader.list_directory(MINIGAME_DIR):
		if not file.ends_with("/"):
			out.append(load(MINIGAME_DIR.path_join(file)))
	return out


# Each seat's coins.
func _coins() -> Array:
	var out: Array = []
	for n in 4:
		out.append(int(_party().call(&"coins", n)))
	return out


func _scene_path() -> String:
	var scene := get_tree().current_scene
	return scene.scene_file_path if scene != null else ""


# What the banner's first line says.
func _number(park: Node) -> String:
	return str((park.get_node("Top/Screen/Turn/Lines/Number") as Label).text)


# Waits for the go to reach the party, and checks it does so in one physics
# step: seat 0's space, coins and trophies and the next seat's go together.
func _go_reaches_the_party_at_once(want: Array, seconds: float) -> Variant:
	var before := _seat_state(0)
	var timer := get_tree().create_timer(seconds)
	while timer.time_left > 0.0:
		await get_tree().physics_frame
		var now := _seat_state(0)
		if now != before:
			if now != want:
				return "the go should reach the party all at once, %s: %s, then %s" % [want, before, now]
			return ""
	return "the go should end within %.1f s" % seconds


# Seat n's space, coins and trophies, and whose go it is.
func _seat_state(n: int) -> Array:
	return [int(_party().call(&"space", n)), int(_party().call(&"coins", n)), int(_party().call(&"trophies", n)), int(_party().call(&"mover"))]


# What the banner's second line says.
func _who(park: Node) -> String:
	return str((park.get_node("Top/Screen/Turn/Lines/Who") as Label).text)


# A seed whose first turn rolls each seat the roll given, 0 for any, and,
# if a seat is given, draws that seat an event, as the party stands.
func _seed_where(rolls: Array, event_seat := -1, event := -1) -> int:
	var script := load(PARK_SCRIPT) as Script
	for s in range(1, 5000):
		_state()["seed"] = s
		_state()["turn"] = 1
		var found := true
		for n in 4:
			if rolls[n] != 0 and int(_party().call(&"roll", n)) != rolls[n]:
				found = false
		if found and (event_seat == -1 or int(script.call(&"draw_event", event_seat)) == event):
			return s
	return 1


# A new party as the park plays it: each seat's device (CPU for a CPU), the
# party's seed, and where it stands: the seats' spaces, the turn and whose
# go it is.
func _new_party(devices: Array, party_seed: int, spaces := [0, 0, 0, 0], turn := 1, mover := 0) -> void:
	get_tree().root.get_node("Saves").call(&"new_run", 0)
	var party := _party()
	party.call(&"free_all_seats")
	for n in 4:
		(party.get(&"devices") as Array)[n] = devices[n]
	party.call(&"start")
	_state()["seed"] = party_seed
	_state()["turn"] = turn
	_state()["mover"] = mover
	for n in 4:
		party.call(&"move_to", n, spaces[n])


# A seed whose first turn gives a seat a roll.
func _seed_rolling(n: int, roll: int) -> int:
	for s in range(1, 1000):
		_state()["seed"] = s
		_state()["turn"] = 1
		if int(_party().call(&"roll", n)) == roll:
			return s
	return 1


# A seed whose first turn gives no seat a roll.
func _seed_without(roll: int) -> int:
	for s in range(1, 1000):
		_state()["seed"] = s
		_state()["turn"] = 1
		var rolls: Array = []
		for n in 4:
			rolls.append(int(_party().call(&"roll", n)))
		if not rolls.has(roll):
			return s
	return 1


func _state() -> Dictionary:
	return get_tree().root.get_node("Saves").get(&"state")


func _party() -> Node:
	return get_tree().root.get_node("Party")


# Whether each seat's prompt shows.
func _shown_prompts(park: Node) -> Array:
	var out: Array = []
	for n in 4:
		out.append((park.get_node("SeatPrompts/Prompt%d" % (n + 1)) as Control).visible)
	return out


# The part of the park the camera shows.
func _screen(camera: Camera2D) -> Rect2:
	var view := camera.get_viewport_rect().size / camera.zoom
	return Rect2(camera.get_screen_center_position() - view / 2.0, view)


# The animation the guest's body plays: its doll's first layer.
func _body_animation(guest: Node) -> String:
	return str((guest.get_node("Doll").get_child(0) as AnimatedSprite2D).animation)


# Waits until a condition holds, for at most a given time; says whether it
# came true.
func _wait_for(condition: Callable, seconds: float) -> bool:
	var timer := get_tree().create_timer(seconds)
	while not condition.call():
		if timer.time_left <= 0.0:
			return false
		await get_tree().process_frame
	return true


func _wait_seconds(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


# Waits through a pause too.
func _wait_seconds_always(seconds: float) -> void:
	await get_tree().create_timer(seconds, true).timeout


func _wait_physics(steps: int) -> void:
	for i in steps:
		await get_tree().physics_frame


# Key set A's key pressed and let go, as a player taps it.
func _tap_key(code: Key) -> void:
	var key := InputEventKey.new()
	key.device = KEY_SET_A
	key.physical_keycode = code
	key.keycode = code
	key.pressed = true
	Input.parse_input_event(key)
	await _wait_physics(2)
	var up := key.duplicate() as InputEventKey
	up.pressed = false
	Input.parse_input_event(up)
	await _wait_physics(1)


# The park as the current scene, a moment after it opens.
func _open_park() -> Node2D:
	var park := (load(PARK_SCENE) as PackedScene).instantiate() as Node2D
	get_tree().root.add_child(park)
	get_tree().current_scene = park
	await get_tree().process_frame
	await get_tree().physics_frame
	return park


# Frees a node the test opened, unless the game has freed it already, as a
# change of scene does. (A freed node can't be passed as a Node.)
func _close(node: Variant) -> void:
	if is_instance_valid(node):
		if get_tree().current_scene == node:
			get_tree().current_scene = null
		(node as Node).free()
