# SPDX-License-Identifier: MIT
# Tests for Part 7 (steps 38 to 41): saving and sound. They reach the game
# only through paths, node names and dynamic calls, so this file loads in
# the project as it stands after any step.
extends Node


# Step 38: saving a party ----------------------------------------------------

const PARK_SCENE := "res://scenes/park.tscn"
const JOIN_SCENE := "res://scenes/join.tscn"
const TITLE_SCENE := "res://shell/title.tscn"
const SEAT_COLOURS := "res://scripts/seat_colours.gd"
## The keyboard's key set A, and a seat with no device, as PlayerInput
## numbers them.
const KEY_SET_A := 16
const NOBODY := -2
## The slot the tests' saved party goes in.
const SLOT := 2
## The saved party: which seats CPUs played, each seat's colour, coins,
## trophies and space, its length, and the turn it is on.
const CPUS := [true, false, false, true]
const COLOURS := [2, 0, 3, 1]
const COINS := [3, 12, 7, 0]
const TROPHIES := [0, 1, 0, 2]
const SPACES := [5, 9, 2, 14]
const TURNS := 15
const TURN := 4


# The park saves the party as a turn begins, with the saving icon up: the
# slot then holds the turn, its first go, and the four seats.
func test_s38_a_turn_begins_with_a_save() -> Variant:
	_saved_party()
	_remove_slot()
	var park := await _open_park()
	var icon := _saves().get_node("SavingIcon") as CanvasLayer
	var shown := icon.visible
	var written := await _wait_for(func() -> bool: return FileAccess.file_exists(_slot_path()), 1.0)
	var saved := _saved_state()
	_close(park)
	_remove_slot()
	if not shown:
		return "the saving icon should be up as the turn begins"
	if not written:
		return "the park should save the party in slot %d as a turn begins" % SLOT
	var seats: Array = saved.get("seats", [])
	if [saved.get("turn"), saved.get("mover"), saved.get("turns"), seats.size()] != [float(TURN), 0.0, float(TURNS), 4]:
		return "the save should hold turn %d, the first go, %d turns and four seats: %s" % [TURN, TURNS, saved]
	if seats[1].get("coins") != float(COINS[1]) or seats[3].get("space") != float(SPACES[3]):
		return "the save should hold the seats as they are: %s" % [seats]
	return ""


# Only a turn beginning saves: not a party carried on in the middle of a
# turn, and not one that is over.
func test_s38_only_a_turn_beginning_saves() -> Variant:
	for at: Array in [[TURN, 2], [TURNS + 1, 0]]:
		_saved_party()
		_state()["turn"] = at[0]
		_state()["mover"] = at[1]
		_remove_slot()
		var park := await _open_park()
		await _wait_physics(10)
		var written := FileAccess.file_exists(_slot_path())
		get_tree().paused = false
		_close(park)
		_remove_slot()
		if written:
			return "turn %d with seat %d to go should not save" % at
	return ""


# Continue on the title, then the slot: the join screen opens on the party
# carried on. Every seat keeps its character and colour, the people's seats
# wait for them, and the CPUs' show their robot.
func test_s38_continue_opens_the_seats_kept() -> Variant:
	var characters := _saved_party()
	_saves().call(&"save_run")
	_saves().call(&"new_run", 1)
	var title := (load(TITLE_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(title)
	get_tree().current_scene = title
	await _wait_physics(2)
	(title.get_node("Scroll/Menu/Continue") as Button).pressed.emit()
	await _wait_physics(2)
	(title.get_node("SlotPicker/Panel/Menu/Slot%d" % SLOT) as Button).pressed.emit()
	var opened := await _wait_for(func() -> bool: return _scene_path() == JOIN_SCENE, 2.0)
	var join := get_tree().current_scene
	var err := ""
	if not opened:
		err = "Continue on slot %d should open the join screen, not %s" % [SLOT, _scene_path()]
	else:
		await _wait_physics(2)
		var colour_names: Array = (load(SEAT_COLOURS) as Script).get_script_constant_map()["NAMES"]
		var cards: Array = []
		var want: Array = []
		for n in 4:
			cards.append(_card(join, n))
			want.append([true, characters[n], colour_names[COLOURS[n]], "CPU" if CPUS[n] else "Waiting", 0.5])
		if _heading(join) != "Take your seats":
			err = "the heading should say 'Take your seats', not '%s'" % _heading(join)
		elif cards != want:
			err = "each card should show its guest faded, its colour and who played it: %s, not %s" % [cards, want]
		elif _icons(join) != [true, false, false, true]:
			err = "a CPU's card should show the robot, and a waiting seat's no icon: %s" % [_icons(join)]
		elif (join.get_node("Layout/Lengths") as Control).visible:
			err = "a party carried on should not ask how many turns"
		elif int(_party().call(&"turns")) != TURNS or int(_party().call(&"turn")) != TURN:
			err = "Continue should bring back turn %d of %d" % [TURN, TURNS]
	_close(join)
	if is_instance_valid(title):
		_close(title)
	_remove_slot()
	return err


# Each person's Action takes the first open seat a person played, keeping
# its guest; once those are taken, a CPU's. Pause leaves it again, and the
# seat keeps its guest for whoever takes it.
func test_s38_each_person_takes_a_seat_again() -> Variant:
	var characters := _saved_party()
	var join := await _open_join()
	await _tap_key(KEY_F)
	var first := [int(_party().call(&"seat_of", KEY_SET_A)), _card(join, 1)]
	var card := join.get_node("Layout/Seats").get_child(1)
	var arrows := [(card.get_node("Lines/Picture/Arrows") as Control).visible,
			(card.get_node("Lines/Colour/Left") as Control).visible, (card.get_node("Lines/Colour/Right") as Control).visible]
	await _tap_pad(0, JOY_BUTTON_A)
	await _tap_pad(1, JOY_BUTTON_A)
	var seats := [int(_party().call(&"seat_of", 0)), int(_party().call(&"seat_of", 1))]
	await _tap_pad(1, JOY_BUTTON_START)
	var left := [int(_party().call(&"seat_of", 1)), _card(join, 0)]
	var kept: Array = []
	for n in 4:
		kept.append(str(_party().call(&"character", n)))
	_close(join)
	if first != [1, [true, characters[1], first[1][2], "Key Set A", 1.0]]:
		return "set A's Action should take seat 1, the first a person played, with its guest: %s" % [first]
	if arrows != [false, true, true]:
		return "a seat taken again should hide the arrows for a character and show Left and Right's: %s" % [arrows]
	if seats != [2, 0]:
		return "pad 1 should take seat 2, a person's, and pad 2 seat 0, a CPU's: %s" % [seats]
	if left[0] != -1 or left[1][1] != characters[0] or left[1][3] != "CPU":
		return "pad 2's Pause should leave seat 0, its guest kept and its CPU back: %s" % [left]
	if kept != characters:
		return "every seat should keep its character: %s, not %s" % [kept, characters]
	return ""


# A person's Left and Right move them to the next open seat, round the
# ends, past seats taken. Up and Down change nothing: the guests are kept.
func test_s38_left_and_right_find_your_seat() -> Variant:
	var characters := _saved_party()
	var join := await _open_join()
	await _tap_key(KEY_F)
	await _tap_pad(0, JOY_BUTTON_A)
	var seats: Array = []
	var sound := false
	for key: Key in [KEY_D, KEY_D, KEY_A, KEY_W, KEY_S]:
		await _tap_key(key)
		seats.append(int(_party().call(&"seat_of", KEY_SET_A)))
		if key == KEY_A:
			sound = (join.get_node("Layout/Seats").get_child(0).get_node("PickSound") as AudioStreamPlayer).playing
	var cards: Array = []
	for n in 4:
		cards.append(_card(join, n))
	var now: Array = []
	var colours: Array = []
	for n in 4:
		now.append(str(_party().call(&"character", n)))
		colours.append(int(_party().call(&"colour", n)))
	_close(join)
	# Pad 1 sits in seat 2: from seat 1, Right goes past it to 3, then round
	# to 0; Left goes back to 3.
	if seats != [3, 0, 3, 3, 3]:
		return "set A from seat 1 should go Right to 3, Right to 0, Left to 3, and stay for Up and Down: %s" % [seats]
	if now != characters or colours != COLOURS:
		return "moving should keep every seat's guest and colour: %s %s" % [now, colours]
	if cards[3][3] != "Key Set A" or cards[1][3] != "Waiting" or cards[0][3] != "CPU":
		return "the cards should follow: set A in seat 3, seat 1 waiting, seat 0 a CPU's: %s" % [cards]
	if not sound:
		return "the move from seat 0 should play the pick sound"
	return ""


# A stick held to the right, sending event after event, moves its person one
# seat, not on and on: the card they come to waits for the stick to go back.
func test_s38_a_held_stick_moves_one_seat() -> Variant:
	_saved_party()
	var join := await _open_join()
	await _tap_pad(0, JOY_BUTTON_A)
	# The seat after each event: with no wait for the stick to go back, each
	# would move pad 1 on, round and round the four seats.
	var held: Array = []
	for value: float in [0.4, 0.8, 1.0, 0.98, 1.0, 0.97, 1.0, 0.99, 1.0]:
		_stick(0, value)
		await _wait_physics(2)
		held.append(int(_party().call(&"seat_of", 0)))
	_stick(0, 0.0)
	await _wait_physics(2)
	_stick(0, 1.0)
	await _wait_physics(2)
	_stick(0, 0.0)
	await _wait_physics(2)
	var again := int(_party().call(&"seat_of", 0))
	_close(join)
	if held.count(2) != held.size():
		return "a stick held right should move pad 1 from seat 1 to seat 2 only, not through %s" % [held]
	if again != 3:
		return "let go and pushed again, it should move on to seat 3, not %d" % again
	return ""


# The host's Action starts the party carried on at once: its length, turn,
# seed, coins and spaces as saved, each seat taken a person's, and a person's
# seat nobody took a CPU's.
func test_s38_the_host_carries_the_party_on() -> Variant:
	var characters := _saved_party()
	var party_seed := int(_party().call(&"party_seed"))
	var join := await _open_join()
	await _tap_key(KEY_F)
	await _tap_key(KEY_F)
	var opened := await _wait_for(func() -> bool: return _scene_path() == PARK_SCENE, 1.0)
	var park := get_tree().current_scene
	var got := [int(_party().call(&"turns")), int(_party().call(&"turn")), int(_party().call(&"party_seed"))]
	var cpus: Array = []
	var seats: Array = []
	var guests: Array = []
	for n in 4:
		cpus.append(bool(_party().call(&"is_cpu", n)))
		seats.append([str(_party().call(&"character", n)), int(_party().call(&"colour", n)),
				int(_party().call(&"coins", n)), int(_party().call(&"trophies", n)), int(_party().call(&"space", n))])
		if opened:
			var guest := park.get_node("Guests").get_child(n)
			guests.append([str(guest.get(&"character").get(&"id")), int(guest.get(&"colour"))])
	_close(park)
	_close(join)
	if not opened:
		return "the host's Action should start the party at once, with no question of length"
	if got != [TURNS, TURN, party_seed]:
		return "the party should go on with %d turns, turn %d and its seed: %s" % [TURNS, TURN, got]
	if cpus != [true, false, true, true]:
		return "set A should play seat 1, and CPUs the rest, seat 2 too: %s" % [cpus]
	for n in 4:
		if seats[n] != [characters[n], COLOURS[n], COINS[n], TROPHIES[n], SPACES[n]]:
			return "seat %d should be as saved: %s" % [n, seats[n]]
		if guests[n] != [characters[n], COLOURS[n]]:
			return "guest %d should be the seat's character in its colour: %s" % [n + 1, guests[n]]
	return ""


# Step 39: best scores --------------------------------------------------------

const MINIGAME_SCENE := "res://scenes/minigame.tscn"
const DATA_SCRIPT := "res://scripts/minigame_data.gd"
const FREE_PLAY_SCENE := "res://scenes/free_play.tscn"
## A CPU's seat, as a test's party lists its devices.
const CPU := -2
## How long a minigame takes from the last person ready to Go!: the pause
## after the rules card, then 3, 2, 1 and Go!
const TO_GO := 0.4 + 4 * 0.6
## How long the banner says the party is over before the final standings.
const END_TIME := 2.0
## The end screen's message on a person's win.
const PARTIES_WON := "Parties won here: %d"


# A person's score above the minigame's best is its record: the results say
# Record! by each person seat that got it, with a fanfare. A CPU's higher
# score doesn't count, and a score only level with the best is no record.
func test_s39_a_new_best_is_a_record() -> Variant:
	_party().call(&"join", KEY_SET_A)
	_party().call(&"join", 0)
	_party().call(&"start")
	var runs: Array = []
	for scores: Array in [[7, 7, 12, 3], [5, 7, 0, 20]]:
		var minigame := await _play_test_minigame()
		if minigame == null:
			return "the test minigame should start once seats 1 and 2 are ready"
		_set_scores(minigame, scores)
		minigame.call(&"end")
		runs.append([_record_rows(minigame), (minigame.get_node("Results/RecordSound") as AudioStreamPlayer).playing,
				int(_records().call(&"best", &"test_best"))])
		_close(minigame)
	if runs[0] != [[true, true, false, false], true, 7]:
		return "P1 and P2's 7, the best a person scored, should be a record, with the fanfare, not the CPU's 12: %s" % [runs[0]]
	if runs[1] != [[false, false, false, false], false, 7]:
		return "a 7 again should be no record, and the best stay 7: %s" % [runs[1]]
	return ""


# Scores of nothing are no record: the minigame keeps no best.
func test_s39_no_score_no_record() -> Variant:
	_party().call(&"join", KEY_SET_A)
	_party().call(&"start")
	var minigame := await _play_test_minigame()
	if minigame == null:
		return "the test minigame should start once seat 1 is ready"
	_set_scores(minigame, [0, 9, 9, 9])
	minigame.call(&"end")
	var got := [_record_rows(minigame), (minigame.get_node("Results/RecordSound") as AudioStreamPlayer).playing,
			_records().call(&"best", &"test_best")]
	var file := ConfigFile.new()
	file.load(str(_records().get(&"path")))
	_close(minigame)
	if got != [[false, false, false, false], false, 0]:
		return "a person's 0 should be no record, whatever the CPUs score: %s" % [got]
	if file.has_section_key("best", "test_best"):
		return "a minigame with no record should keep no best in records.cfg"
	return ""


# Record! by every row still fits the results at large text, with the
# widest names: Rabbit, Bear, Juno and Wren.
func test_s39_records_fit_at_large_text() -> Variant:
	for device: int in [KEY_SET_A, 0, 1, 2]:
		_party().call(&"join", device)
	var wide := ["rabbit", "bear", "juno", "wren"]
	for n in 4:
		for i in 8:
			if str(_party().call(&"character", n)) == wide[n]:
				break
			_party().call(&"next_character", n, 1)
	_party().call(&"start")
	var minigame := await _play_test_minigame()
	if minigame == null:
		return "the test minigame should start once every seat is ready"
	_set_scores(minigame, [5, 5, 5, 5])
	minigame.call(&"end")
	var settings := get_tree().root.get_node("Settings")
	settings.set(&"large_text", true)
	settings.call(&"apply")
	await get_tree().process_frame
	await get_tree().process_frame
	var card := (minigame.get_node("Results/Dim/Center/Card") as Control).get_global_rect()
	settings.set(&"large_text", false)
	settings.call(&"apply")
	var rows := _record_rows(minigame)
	_close(minigame)
	if rows != [true, true, true, true]:
		return "four people sharing the best score should each get Record!: %s" % [rows]
	if not Rect2(0, 0, 320, 180).encloses(card):
		return "at large text the results with Record! by every row should fit the screen: %s" % card
	return ""


# Free Play shows each minigame's best, or that it has none yet.
func test_s39_free_play_shows_the_best() -> Variant:
	_records().call(&"offer", &"coin_grab", 14)
	var screen := (load(FREE_PLAY_SCENE) as PackedScene).instantiate() as Control
	get_tree().root.add_child(screen)
	get_tree().current_scene = screen
	await _wait_physics(2)
	var bests := {}
	var minigames: Array = screen.get(&"minigames")
	for at in minigames.size():
		screen.set(&"at", at)
		screen.call(&"show_minigame")
		bests[str(minigames[at].get(&"id"))] = (screen.get_node("Layout/Center/Card/Lines/Best") as Label).text
	_close(screen)
	if bests.get("coin_grab") != "Best: 14":
		return "Coin Grab's card should say 'Best: 14': %s" % [bests]
	bests.erase("coin_grab")
	if bests.is_empty() or bests.values().any(func(text: String) -> bool: return text != "No best yet"):
		return "a minigame with no best should say 'No best yet': %s" % [bests]
	return ""


# A person's win, first place shared with a CPU's too, counts one more party
# won on this couch: the win screen says how many, and records.cfg keeps it.
func test_s39_a_win_counts_on_this_couch() -> Variant:
	_records().call(&"add_party_won")
	_records().call(&"add_party_won")
	var cases := [
		[[KEY_SET_A, CPU, CPU, CPU], [2, 1, 0, 0], [12, 30, 9, 9], ["P1 wins!", PARTIES_WON % 3, [
				"1st  P1  2 trophies, 12 coins", "2nd  P2  1 trophy, 30 coins",
				"3rd  P3  0 trophies, 9 coins", "3rd  P4  0 trophies, 9 coins"]]],
		[[CPU, KEY_SET_A, CPU, CPU], [1, 1, 0, 1], [5, 8, 20, 8], ["P2 and P4 win!", PARTIES_WON % 4, [
				"1st  P2  1 trophy, 8 coins", "1st  P4  1 trophy, 8 coins",
				"3rd  P1  1 trophy, 5 coins", "4th  P3  0 trophies, 20 coins"]]],
	]
	var err := ""
	for at in cases.size():
		var case: Array = cases[at]
		_final_party(case[0], case[1], case[2])
		var park := await _open_park()
		var screen := park.get_node("EndScreen") as CanvasLayer
		if not await _wait_for(func() -> bool: return screen.visible, END_TIME + 0.5):
			err = "the end screen should open"
		elif _end_screen(park) != case[3]:
			err = "the win screen should count the party won: %s, not %s" % [_end_screen(park), case[3]]
		elif not (park.get_node("WinSound") as AudioStreamPlayer).playing:
			err = "a win should play the win sound"
		if err == "" and at == 0:
			var settings := get_tree().root.get_node("Settings")
			settings.set(&"large_text", true)
			settings.call(&"apply")
			await get_tree().process_frame
			await get_tree().process_frame
			var panel := (park.get_node("EndScreen/Dim/Panel") as Control).get_global_rect()
			settings.set(&"large_text", false)
			settings.call(&"apply")
			if not Rect2(0, 0, 320, 180).encloses(panel):
				err = "at large text the win screen should still fit the screen: %s" % panel
		get_tree().paused = false
		_close(park)
		if err != "":
			return err
	_records().call(&"reset")
	_records().call(&"load_file")
	if int(_records().call(&"parties_won")) != 4:
		return "records.cfg should keep the 4 parties won, not %d" % _records().call(&"parties_won")
	return ""


# A CPU's win counts nothing: the lose screen keeps its final standings.
func test_s39_a_cpu_win_counts_nothing() -> Variant:
	_final_party([KEY_SET_A, CPU, CPU, CPU], [0, 1, 1, 3], [40, 5, 5, 2])
	var park := await _open_park()
	var screen := park.get_node("EndScreen") as CanvasLayer
	var err := ""
	if not await _wait_for(func() -> bool: return screen.visible, END_TIME + 0.5):
		err = "the end screen should open"
	elif _end_screen(park).slice(0, 2) != ["The CPUs take the trophy", "Final standings:"]:
		err = "a CPU's win should be the lose screen over the final standings: %s" % [_end_screen(park)]
	elif int(_records().call(&"parties_won")) != 0:
		err = "a CPU's win should count no party won"
	get_tree().paused = false
	_close(park)
	return err


# A person who takes a seat gets the look its last person played it in: the
# character, unless another seat has it, and the colour, which an open seat
# gives up, but a person's seat keeps.
func test_s39_a_seat_offers_its_last_look() -> Variant:
	var looks := [["tam", 3], ["tam", 0], ["fox", 5], ["wren", 3]]
	for n in 4:
		_records().call(&"keep_look", n, looks[n][0], looks[n][1])
	_saves().call(&"new_run", 0)
	var join := await _open_join()
	await _tap_key(KEY_F)
	var first := [_card(join, 0), int(_party().call(&"colour", 3))]
	await _tap_pad(0, JOY_BUTTON_A)
	await _tap_pad(1, JOY_BUTTON_A)
	await _tap_pad(2, JOY_BUTTON_A)
	var cards: Array = []
	for n in 4:
		var card := _card(join, n)
		cards.append([card[1], card[2]])
	_close(join)
	if first != [[true, "tam", "Gold", "Key Set A", 1.0], 0]:
		return "set A should take seat 1 as Tam in Gold, the look it last had, and open seat 4 take Red: %s" % [first]
	if cards != [["tam", "Gold"], ["pip", "Red"], ["fox", "Teal"], ["wren", "Blue"]]:
		return "seat 2 should be in Red with Pip, as Tam is taken; seat 3 Fox in Teal; seat 4 Wren, keeping Blue, as P1 has Gold: %s" % [cards]
	return ""


# The party's start keeps each person's look in records.cfg, by seat; a
# CPU's seat keeps none. A look the game no longer has is left out.
func test_s39_start_keeps_each_persons_look() -> Variant:
	_records().call(&"keep_look", 2, "dragon", 1)
	_records().call(&"keep_look", 3, "cat", 9)
	_party().call(&"join", KEY_SET_A)
	_party().call(&"next_character", 0, 1)
	_party().call(&"next_colour", 0, -1)
	_party().call(&"join", 0)
	_party().call(&"join", 1)
	_party().call(&"join", 2)
	var unknown := [str(_party().call(&"character", 2)), int(_party().call(&"colour", 2)),
			str(_party().call(&"character", 3)), int(_party().call(&"colour", 3))]
	_party().call(&"leave", 2)
	_party().call(&"leave", 3)
	_party().call(&"start")
	_records().call(&"reset")
	_records().call(&"load_file")
	var kept: Array = []
	for n in 4:
		kept.append(_records().call(&"look", n))
	if unknown != ["tam", 2, "juno", 3]:
		return "a look with no such character or colour should be left out: %s" % [unknown]
	if kept != [["wren", 5], ["pip", 1], ["dragon", 1], ["cat", 9]]:
		return "records.cfg should keep set A's Wren in Teal and pad 1's Pip in Blue, and leave a CPU's seat's look as it was: %s" % [kept]
	return ""


# A party carried on keeps its seats' looks: a person taking a seat again
# plays the character and colour saved with the party.
func test_s39_a_party_carried_on_keeps_its_looks() -> Variant:
	var characters := _saved_party()
	_records().call(&"keep_look", 1, "cat", 5)
	_party().call(&"join", KEY_SET_A)
	var got := [str(_party().call(&"character", 1)), int(_party().call(&"colour", 1)), int(_party().call(&"colour", 3))]
	if got != [characters[1], COLOURS[1], COLOURS[3]]:
		return "set A should take seat 1 as saved, %s in colour %d, not its last look: %s" % [characters[1], COLOURS[1], got]
	return ""


# Step 40: achievements -------------------------------------------------------

## The game's achievements, in Achievements.LIST's order: each one's id, its
## title, the count it follows, its goal, whether it is hidden, and where
## its badge is in achievements.png.
const ACHIEVEMENTS := [
	["first_party", "Party Starter", "parties_played", 1, false, Vector2(0, 0)],
	["winner", "Couch Champion", "parties_won", 1, false, Vector2(24, 0)],
	["king", "King of the Hill", "won_king_of_the_hill", 1, false, Vector2(48, 0)],
	["hoard", "Coin Hoard", "coins_collected", 100, false, Vector2(72, 0)],
	["survivor", "Last on the Raft", "won_last_one_standing", 1, true, Vector2(96, 0)],
	["quick", "Quick Hands", "won_quick_draw", 1, false, Vector2(0, 24)],
	["teamwork", "Pulling Together", "won_tug_of_war", 1, false, Vector2(24, 24)],
	["all_ten", "Ten Rounds", "minigames_played", 10, false, Vector2(48, 24)],
]
const BADGES := "res://assets/ui/achievements.png"


# Achievements.LIST holds the game's eight, each with its badge from
# achievements.png; a hidden one shows the locked badge; and the title
# shows its Achievements button.
func test_s40_the_game_lists_its_achievements() -> Variant:
	var list: Array = _achievements().get(&"LIST")
	var got: Array = []
	for achievement: Resource in list:
		var icon := achievement.get(&"icon") as AtlasTexture
		# The badge's place in achievements.png, if it is a 24 px cell of it.
		var badge: Variant = null
		if icon != null and icon.atlas.resource_path == BADGES and icon.region.size == Vector2(24, 24):
			badge = icon.region.position
		got.append([str(achievement.get(&"id")), achievement.get(&"title"), str(achievement.get(&"stat")),
				achievement.get(&"goal"), achievement.get(&"hidden"), badge])
	var locked := _achievements().get(&"LOCKED_ICON") as AtlasTexture
	var title := (load(TITLE_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(title)
	await get_tree().process_frame
	var shown := (title.get_node("Scroll/Menu/Achievements") as Button).visible
	_close(title)
	if got != ACHIEVEMENTS:
		return "Achievements.LIST should be the game's eight, with their badges: %s" % [got]
	if locked == null or locked.atlas.resource_path != BADGES or locked.region != Rect2(72, 24, 24, 24):
		return "LOCKED_ICON should be the locked badge, achievements.png at (72, 24)"
	if not shown:
		return "the title should show Achievements now the list has some"
	return ""


# A minigame a person plays counts for Ten Rounds, and a person first in it
# counts a win in it: a CPU first counts no win, and then P1 first in Quick
# Draw unlocks Quick Hands, with a toast.
func test_s40_a_minigame_counts_for_people() -> Variant:
	_party().call(&"join", KEY_SET_A)
	_party().call(&"start")
	var unlocked: Array = []
	var played: Array = []
	for scores: Array in [[0, 3, 1, 0], [3, 1, 0, 0]]:
		var minigame := await _play_test_minigame("quick_draw")
		if minigame == null:
			return "the test minigame should start once seat 1 is ready"
		_set_scores(minigame, scores)
		minigame.call(&"end")
		unlocked.append(_unlocked())
		played.append(_progress("all_ten"))
		_close(minigame)
	var toast := _toast_text()
	if unlocked[0] != []:
		return "a CPU first should count no win for the person: %s" % [unlocked[0]]
	if unlocked[1] != ["quick"] or toast != "Achievement: Quick Hands":
		return "P1 first in Quick Draw should unlock Quick Hands, with a toast: %s, '%s'" % [unlocked[1], toast]
	if played != [1, 2]:
		return "each minigame a person plays should count for Ten Rounds: %s" % [played]
	return ""


# CPUs alone count nothing: not their minigames, wins or coins.
func test_s40_cpus_alone_count_nothing() -> Variant:
	_party().call(&"start")
	var minigame := await _play_test_minigame("quick_draw")
	if minigame == null:
		return "a minigame of CPUs alone should start by itself"
	_set_scores(minigame, [3, 1, 0, 0])
	minigame.call(&"end")
	_party().call(&"add_coins", 0, 50)
	var got := [_unlocked(), _progress("all_ten"), _progress("hoard")]
	_close(minigame)
	if got != [[], 0, 0]:
		return "CPUs alone should count nothing: %s" % [got]
	return ""


# The coins a person's seat gets count for Coin Hoard, a CPU's and coins
# lost don't; at 100 it unlocks.
func test_s40_coins_count_for_people() -> Variant:
	_party().call(&"join", KEY_SET_A)
	_party().call(&"start")
	_party().call(&"add_coins", 0, 60)
	_party().call(&"add_coins", 1, 60)
	_party().call(&"add_coins", 0, -10)
	var before := [_progress("hoard"), _unlocked()]
	_party().call(&"add_coins", 0, 40)
	var after := _unlocked()
	if before != [60, []]:
		return "only P1's 60 coins should count, not the CPU's or the loss: %s" % [before]
	if after != ["hoard"] or _toast_text() != "Achievement: Coin Hoard":
		return "100 coins should unlock Coin Hoard, with a toast: %s" % [after]
	return ""


# A party a person played counts for Party Starter as it ends, and a
# person's win for Couch Champion; a party of CPUs alone counts nothing.
func test_s40_a_party_counts_at_its_end() -> Variant:
	var cases := [
		[[CPU, CPU, CPU, CPU], [2, 0, 0, 0], []],
		[[KEY_SET_A, CPU, CPU, CPU], [0, 2, 0, 0], ["first_party"]],
		[[KEY_SET_A, CPU, CPU, CPU], [2, 0, 0, 0], ["first_party", "winner"]],
	]
	for case: Array in cases:
		_final_party(case[0], case[1], [0, 0, 0, 0])
		var park := await _open_park()
		var screen := park.get_node("EndScreen") as CanvasLayer
		var opened := await _wait_for(func() -> bool: return screen.visible, END_TIME + 0.5)
		var got := _unlocked()
		get_tree().paused = false
		_close(park)
		if not opened:
			return "the end screen should open"
		if got != case[2]:
			return "with seats %s, the party's end should unlock %s, not %s" % [case[0], case[2], got]
	return ""


# The title's Achievements lists all eight: an unlocked one in full, a
# hidden one as "???" with the locked badge until it unlocks.
func test_s40_the_title_lists_them() -> Variant:
	_achievements().call(&"add", &"won_quick_draw")
	var title := (load(TITLE_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(title)
	get_tree().current_scene = title
	await _wait_physics(2)
	(title.get_node("Scroll/Menu/Achievements") as Button).pressed.emit()
	await _wait_physics(2)
	var screen := title.get_node("AchievementsScreen")
	var heading := (screen.get_node("Panel/Column/Heading") as Label).text
	var rows := screen.get_node("Panel/Column/Scroll/List").get_children()
	var names: Array = []
	for row in rows:
		names.append((row.find_child("Title", true, false) as Label).text)
	var survivor_badge := (rows[4].find_child("Badge", true, false) as TextureRect).texture
	_close(title)
	if heading != "Achievements  1 of 8":
		return "the heading should count Quick Hands: '%s'" % heading
	if names != ["Party Starter", "Couch Champion", "King of the Hill", "Coin Hoard", "???",
			"Quick Hands", "Pulling Together", "Ten Rounds"]:
		return "the list should name all eight, Last on the Raft as ???: %s" % [names]
	if survivor_badge != _achievements().get(&"LOCKED_ICON"):
		return "Last on the Raft should show the locked badge while hidden"
	return ""


const GUEST_SCENE := "res://scenes/guest.tscn"
const TOWER_GUEST_SCENE := "res://scenes/tower_guest.tscn"
const PUMP_STATION_SCENE := "res://scenes/pump_station.tscn"
const WINNER_SONG := "res://assets/audio/music_winner.wav"


# Each seat's own sounds are AudioStreamPlayer2Ds on the SFX bus, so they
# come from where its guest or its pump stands, and 2D panning is at full
# strength.
func test_s41_each_seats_sounds_are_placed() -> Variant:
	var wanted := {
		GUEST_SCENE: ["ShoveSound", "HitSound", "SplashSound"],
		TOWER_GUEST_SCENE: ["JumpSound", "LandSound"],
		PUMP_STATION_SCENE: ["PumpSound"],
	}
	for path: String in wanted:
		var scene := (load(path) as PackedScene).instantiate()
		var wrong := ""
		for sound_name: String in wanted[path]:
			var sound := scene.get_node_or_null(sound_name) as AudioStreamPlayer2D
			if sound == null or sound.bus != &"SFX" or sound.stream == null \
					or not is_equal_approx(sound.panning_strength, 1.0):
				wrong = sound_name
				break
		scene.free()
		if wrong != "":
			return "%s's %s should be an AudioStreamPlayer2D on the SFX bus, with its sound and Panning Strength 1" % [path.get_file(), wrong]
	var strength := float(ProjectSettings.get_setting("audio/general/2d_panning_strength"))
	if not is_equal_approx(strength, 1.0):
		return "Project Settings > Audio > General > 2D Panning Strength should be 1.0, not %s" % strength
	return ""


# A guest's shove at the screen's left edge is heard more on the left, and
# at the right edge more on the right: three quarters from its side. The
# test listens on a bus of its own, so no other sound still playing counts.
func test_s41_a_guest_is_heard_from_its_side() -> Variant:
	var bus := AudioServer.bus_count
	AudioServer.add_bus()
	AudioServer.set_bus_name(bus, &"TestCapture")
	var capture := AudioEffectCapture.new()
	capture.buffer_length = 0.5
	AudioServer.add_bus_effect(bus, capture)
	var stage := Node2D.new()
	get_tree().root.add_child(stage)
	var camera := Camera2D.new()
	camera.position = Vector2(160, 90)
	stage.add_child(camera)
	camera.make_current()
	var shares: Array = []
	for x in [0.0, 320.0]:
		var guest := (load(GUEST_SCENE) as PackedScene).instantiate() as Node2D
		guest.position = Vector2(x, 90)
		stage.add_child(guest)
		var sound := guest.get_node("ShoveSound")
		sound.set(&"bus", &"TestCapture")
		await get_tree().physics_frame
		capture.clear_buffer()
		sound.call(&"play")
		shares.append(await _left_share(capture, 150))
		guest.free()
		# Until the mixer has played out what it mixed of this shove.
		await _wait_ms(150)
	stage.free()
	AudioServer.remove_bus(bus)
	if shares[0] < 0.65 or shares[1] > 0.35:
		return "a shove should be heard mostly from its guest's side: left's share %.2f at the left edge, %.2f at the right" % shares
	return ""


# A person's win plays the win jingle, then the winner's song, which plays
# on under the paused end screen; a CPU's win plays no song.
func test_s41_a_persons_win_plays_the_winners_song() -> Variant:
	for case: Array in [[KEY_SET_A, true], [CPU, false]]:
		_final_party([case[0], CPU, CPU, CPU], [2, 0, 0, 0], [0, 0, 0, 0])
		var park := await _open_park()
		var screen := park.get_node("EndScreen") as CanvasLayer
		var opened := await _wait_for(func() -> bool: return screen.visible, END_TIME + 0.5)
		var song := park.get_node_or_null("WinnerSong") as AudioStreamPlayer
		var set_up := song != null and song.stream != null and song.stream.resource_path == WINNER_SONG \
				and song.bus == &"Music" and song.process_mode == Node.PROCESS_MODE_ALWAYS
		var during := song != null and song.playing
		# The jingle's end, without waiting the 2.3 s it plays for.
		var jingle := park.get_node("WinSound") as AudioStreamPlayer
		jingle.stop()
		jingle.finished.emit()
		await get_tree().process_frame
		var after := song != null and song.playing
		get_tree().paused = false
		_close(park)
		if not opened:
			return "the end screen should open"
		if not set_up:
			return "the park needs a WinnerSong playing %s on the Music bus, its Process Mode Always" % WINNER_SONG
		if case[1] and (during or not after):
			return "a person's win should play the winner's song once the win jingle ends: at once %s, after it %s" % [during, after]
		if not case[1] and (during or after):
			return "a CPU's win should play no winner's song"
	return ""


# Step 38's helpers.

# A party saved in the slot, then loaded again as Continue does, with every
# seat open: seats 1 and 2 played by people, 0 and 3 by CPUs, each with a
# colour, coins, trophies and a space, on turn 4 of 15. Gives the seats'
# characters.
func _saved_party() -> Array:
	var saves := _saves()
	var party := _party()
	saves.call(&"new_run", SLOT)
	party.call(&"free_all_seats")
	party.call(&"start")
	_state()["turns"] = TURNS
	_state()["turn"] = TURN
	var characters: Array = []
	for n in 4:
		var seat: Dictionary = (_state()["seats"] as Array)[n]
		seat["cpu"] = CPUS[n]
		seat["colour"] = COLOURS[n]
		seat["coins"] = COINS[n]
		seat["trophies"] = TROPHIES[n]
		seat["space"] = SPACES[n]
		characters.append(str(party.call(&"character", n)))
	saves.call(&"save_run")
	saves.call(&"new_run", SLOT)
	saves.call(&"load_run", SLOT)
	party.call(&"free_all_seats")
	return characters


# What seat n's card shows: its guest's stage, the character, the colour's
# name, who plays it, and how faded the guest is.
func _card(join: Node, n: int) -> Array:
	var card := join.get_node("Layout/Seats").get_child(n)
	var stage := card.get_node("Lines/Picture/Stage") as Control
	var doll := card.get_node("Lines/Picture/Stage/Doll")
	var character: Variant = doll.get(&"character")
	return [stage.visible, str(character.get(&"id")) if character != null else "",
			(card.get_node("Lines/Colour/ColourName") as Label).text,
			(card.get_node("Lines/Who") as Label).text, stage.modulate.a]


# Whether each card shows an icon: the robot on a CPU's open seat.
func _icons(join: Node) -> Array:
	var out: Array = []
	for card in join.get_node("Layout/Seats").get_children():
		out.append((card.get_node("Lines/Picture/Icon") as TextureRect).texture != null)
	return out


func _heading(join: Node) -> String:
	return (join.get_node("Layout/Top/Heading") as Label).text


# The slot's saved state, as the file holds it.
func _saved_state() -> Dictionary:
	var json: Variant = JSON.parse_string(FileAccess.get_file_as_string(_slot_path()))
	return (json as Dictionary).get("state", {}) if json is Dictionary else {}


func _slot_path() -> String:
	return str(_saves().call(&"slot_path", SLOT))


func _remove_slot() -> void:
	for file in [_slot_path(), _slot_path() + ".bak", _slot_path() + ".tmp"]:
		DirAccess.remove_absolute(file)


func _saves() -> Node:
	return get_tree().root.get_node("Saves")


func _state() -> Dictionary:
	return _saves().get(&"state")


func _party() -> Node:
	return get_tree().root.get_node("Party")


func _scene_path() -> String:
	var scene := get_tree().current_scene
	return scene.scene_file_path if scene != null else ""


# The join screen as the current scene, on the party as it stands.
func _open_join() -> Node:
	var join := (load(JOIN_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(join)
	get_tree().current_scene = join
	await _wait_physics(2)
	return join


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


# Waits until a condition holds, for at most a given time; says whether it
# came true.
func _wait_for(condition: Callable, seconds: float) -> bool:
	var timer := get_tree().create_timer(seconds)
	while not condition.call():
		if timer.time_left <= 0.0:
			return false
		await get_tree().process_frame
	return true


func _wait_physics(steps: int) -> void:
	for i in steps:
		await get_tree().physics_frame


# How much of what a capture heard over the next moment, in real
# milliseconds (the mixer keeps the clock, not the frames), came from the
# left: 0.5 is the middle, and 0.5 too if it heard nothing.
func _left_share(capture: AudioEffectCapture, ms: int) -> float:
	await _wait_ms(ms)
	var left := 0.0
	var right := 0.0
	for frame in capture.get_buffer(capture.get_frames_available()):
		left += frame.x * frame.x
		right += frame.y * frame.y
	if left + right == 0.0:
		return 0.5
	return sqrt(left) / (sqrt(left) + sqrt(right))


# Waits a moment of real time, in milliseconds, frame by frame.
func _wait_ms(ms: int) -> void:
	var until := Time.get_ticks_msec() + ms
	while Time.get_ticks_msec() < until:
		await get_tree().process_frame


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


# A controller's left stick, across: 1 full right, 0 in the middle.
func _stick(device: int, value: float) -> void:
	var motion := InputEventJoypadMotion.new()
	motion.device = device
	motion.axis = JOY_AXIS_LEFT_X
	motion.axis_value = value
	Input.parse_input_event(motion)

# Step 39's helpers.

# The minigame frame with a test minigame of its own, with the id given, as
# the current scene, once Go! has started it: set A's Action and pads 1 to
# 3's A make their seats ready. Null if it doesn't start.
func _play_test_minigame(id := "test_best") -> Node2D:
	var data := (load(DATA_SCRIPT) as GDScript).new() as Resource
	data.set(&"id", id)
	data.set(&"display_name", "Test Game")
	data.set(&"rules", "Score to win.")
	data.set(&"time", 30.0)
	var minigame := (load(MINIGAME_SCENE) as PackedScene).instantiate() as Node2D
	minigame.set(&"data", data)
	get_tree().root.add_child(minigame)
	get_tree().current_scene = minigame
	await _wait_physics(2)
	await _tap_key(KEY_F)
	for pad in 3:
		await _tap_pad(pad, JOY_BUTTON_A)
	# With CPUs alone, the rules card waits 1.5 s by itself.
	if await _wait_for(func() -> bool: return minigame.get(&"playing"), 1.5 + TO_GO + 1.0):
		return minigame
	_close(minigame)
	return null


# Sets each seat's score, as the minigame's own rule would.
func _set_scores(minigame: Node, scores: Array) -> void:
	var seat_scores: Array = minigame.get(&"scores")
	for n in 4:
		seat_scores[n] = scores[n]


# Whether the results say Record! by each seat, by seat. The rows go by
# place, so each seat's row is found by its number.
func _record_rows(minigame: Node) -> Array:
	var out := [false, false, false, false]
	for row in minigame.get_node("Results/Dim/Center/Card/Lines/Rows").get_children():
		var n := int((row.get_node("Number") as Label).text.substr(1)) - 1
		out[n] = (row.get_node("Record") as Label).visible
	return out


# A party over after its last turn, the tenth: each seat's device, or CPU,
# its trophies and its coins.
func _final_party(devices: Array, trophies: Array, coins: Array) -> void:
	_saves().call(&"new_run", 0)
	var party := _party()
	party.call(&"free_all_seats")
	for n in 4:
		(party.get(&"devices") as Array)[n] = devices[n]
	party.call(&"start")
	_state()["turn"] = 11
	for n in 4:
		party.call(&"add_trophies", n, trophies[n])
		party.call(&"add_coins", n, coins[n])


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


func _records() -> Node:
	return get_tree().root.get_node("Records")


# Step 40's helpers.

func _achievements() -> Node:
	return get_tree().root.get_node("Achievements")


# The ids of the achievements unlocked, in the list's order.
func _unlocked() -> Array:
	var out: Array = []
	for achievement: Resource in _achievements().get(&"LIST"):
		if _achievements().call(&"is_unlocked", achievement):
			out.append(str(achievement.get(&"id")))
	return out


# How far an achievement has got, by its id.
func _progress(id: String) -> int:
	for achievement: Resource in _achievements().get(&"LIST"):
		if str(achievement.get(&"id")) == id:
			return int(_achievements().call(&"progress", achievement))
	return -1


func _toast_text() -> String:
	return (get_tree().root.get_node("Toast/Row/Panel/Line/Message") as Label).text
