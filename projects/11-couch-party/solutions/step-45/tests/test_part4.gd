# SPDX-License-Identifier: MIT
# Tests for Parts 4 and 5 (steps 19 to 32): the minigames and Free Play.
# They reach the game only through paths, node names and dynamic calls, so
# this file loads in the project as it stands after any step. Controllers
# are simulated: events with their device numbers, sent through Input as a
# real controller's are.
extends Node

const KEYBOARD := 16
const NOBODY := -2
const SCREEN := Rect2(0, 0, 320, 180)

# Every key and button a test has sent down, so _let_go() can let go of
# each: Input keeps them held from one test to the next otherwise.
var _held_keys: Array[Key] = []
var _held_buttons: Array[Vector2i] = []


# Step 19: a minigame from start to end -------------------------------------

const MINIGAME_SCENE := "res://scenes/minigame.tscn"
const MINIGAME_SCRIPT := "res://scripts/minigame.gd"
const DATA_SCRIPT := "res://scripts/minigame_data.gd"
const PARTY_SCRIPT := "res://scripts/party.gd"
const DATA_DIR := "res://data/minigames"
const PAY: Array[int] = [10, 5, 3, 0]
const CPU_WAIT := 1.5
const READY_PAUSE := 0.4
## 3, 2, 1 and Go!, each shown for 0.6 s: Go! comes 1.8 s after the card.
const GO_AFTER := 1.8
const HOLD_TIME := 0.8
const AUTO_TIME := 2.5
## The longest rules a minigame's data may have.
const RULES_MAX := 60
## The characters with the longest names.
const WIDE_NAMES: Array[String] = ["rabbit", "bear", "juno", "wren"]
const CARD := "RulesCard/Dim/Center/Card"
const ROWS := "Results/Dim/Center/Card/Lines/Rows"


func test_s19_seats_on_a_tie_share_a_place() -> Variant:
	var script := load(MINIGAME_SCRIPT) as GDScript
	var cases: Array[Array] = [
		[[3, 5, 5, 0], [3, 1, 1, 4]],
		[[0, 0, 0, 0], [1, 1, 1, 1]],
		[[7, 2, 9, 4], [2, 4, 1, 3]],
		[[1, 1, 0, 0], [1, 1, 3, 3]],
	]
	for case: Array in cases:
		var scores: Array[int] = []
		scores.assign(case[0])
		var places: Array = script.call(&"places_from", scores)
		if places != case[1]:
			return "scores %s should give places %s, not %s" % [case[0], case[1], places]
	var pay: Array = script.get_script_constant_map().get("PAY", [])
	if pay != PAY:
		return "first to fourth place should pay %s coins, not %s" % [PAY, pay]
	return ""


func test_s19_every_minigame_has_its_data() -> Variant:
	var files := DirAccess.get_files_at(DATA_DIR)
	if not files.has("king_of_the_hill.tres"):
		return "%s should hold king_of_the_hill.tres" % DATA_DIR
	for file in files:
		if file.get_extension() != "tres":
			continue
		var data := load(DATA_DIR.path_join(file)) as Resource
		var script := data.get_script() as Script if data != null else null
		if script == null or script.resource_path != DATA_SCRIPT:
			return "%s should be a Resource with %s" % [file, DATA_SCRIPT]
		if data.get(&"id") != file.get_basename():
			return "%s's ID should be its file's name, %s, not %s" % [file, file.get_basename(), data.get(&"id")]
		if str(data.get(&"display_name")).is_empty() or str(data.get(&"rules")).is_empty():
			return "%s needs a Display Name and Rules" % file
		if str(data.get(&"rules")).length() > RULES_MAX:
			return "%s's rules should be at most %d letters, so the card fits at large text" % [file, RULES_MAX]
		var path := str(data.get(&"scene"))
		if not ResourceLoader.exists(path):
			return "%s's Scene should be a scene that exists, not '%s'" % [file, path]
		var scene := load(path) as PackedScene
		var base := scene.get_state().get_node_instance(0)
		if base == null or base.resource_path != MINIGAME_SCENE:
			return "%s should be a scene inherited from %s" % [path, MINIGAME_SCENE]
		var minigame := scene.instantiate()
		var its_data: Variant = minigame.get(&"data")
		minigame.free()
		if its_data != data:
			return "%s's root should have %s as its Data" % [path, file]
	return ""


# Run on its own with F6, a minigame is the main scene: every node enters the
# tree before any is ready, so the minigame seats its party before Party's
# _ready(). Party's seats must be open from the start.
func test_s19_party_seats_are_open_before_it_is_ready() -> Variant:
	var party := (load(PARTY_SCRIPT) as GDScript).new() as Node
	var seats: Variant = party.get(&"devices")
	party.free()
	if seats != [NOBODY, NOBODY, NOBODY, NOBODY]:
		return "Party's devices should hold four open seats before Party is ready, not %s" % [seats]
	return ""


func test_s19_a_minigame_on_its_own_starts_a_party() -> Variant:
	var minigame := await _open_minigame(5.0)
	var seat_devices := _devices()
	var party_seed := int(_party().call(&"party_seed"))
	var err := ""
	if seat_devices != [KEYBOARD, NOBODY, NOBODY, NOBODY] or party_seed == 0:
		err = "a minigame opened with no party should start one, key set A in seat 1: %s, seed %d" % [seat_devices, party_seed]
	else:
		err = _check_guests(minigame)
	_close(minigame)
	return err


func test_s19_guests_stand_on_their_spots_in_their_seats_looks() -> Variant:
	_party().call(&"join", KEYBOARD)
	_party().call(&"join", 0)
	_party().call(&"next_colour", 1, 1)
	_party().call(&"start")
	var minigame := await _open_minigame(5.0)
	var err := _check_guests(minigame)
	_close(minigame)
	return err


func test_s19_the_rules_card_waits_for_every_person() -> Variant:
	_party().call(&"join", KEYBOARD)
	_party().call(&"join", 0)
	_party().call(&"start")
	var minigame := await _open_minigame(5.0)
	var card := minigame.get_node("RulesCard") as CanvasLayer
	var err := ""
	var lines := [_card_text(minigame, "Name"), _card_text(minigame, "Kind"),
			_card_text(minigame, "Rules"), _card_text(minigame, "Action")]
	if lines != ["Test Game", "Free-for-all", "Score to win.", "Shove:"]:
		err = "the card should show the name, kind, rules and action, not %s" % [lines]
	elif not card.visible or _ready_seats(card) != [false, false, true, true]:
		err = "the card should show, with only the CPUs ready: %s" % [_ready_seats(card)]
	elif _row_devices(minigame) != [KEYBOARD, 0, "cpu", "cpu"]:
		err = "each row should show its person's button or the robot: %s" % [_row_devices(minigame)]
	if err == "":
		await _tap_button(3, JOY_BUTTON_A)
		await _tap_key(KEY_F)
		await _wait_seconds(CPU_WAIT + 0.5)
		if _ready_seats(card) != [true, false, true, true] or not _ready_ticks(minigame)[0]:
			err = "set A's press should make seat 1 ready, and a seatless controller's nobody: %s" % [_ready_seats(card)]
		elif not card.visible or minigame.get_node("Countdown").get(&"visible"):
			err = "the card should wait for controller 1 as long as it takes"
	if err == "":
		await _tap_button(0, JOY_BUTTON_A)
		var shown := card.visible
		var closed := await _wait_for(func() -> bool: return not card.visible, READY_PAUSE + 0.3)
		if not shown or not closed:
			err = "the card should close %.1f s after the last person is ready, not at once" % READY_PAUSE
		elif not await _wait_for(func() -> bool: return minigame.get_node("Countdown").get(&"visible"), 0.2):
			err = "the countdown should start when the card closes"
	_close(minigame)
	return err


func test_s19_cpus_alone_read_the_rules_for_a_moment() -> Variant:
	_party().call(&"start")
	var minigame := await _open_minigame(5.0)
	var card := minigame.get_node("RulesCard") as CanvasLayer
	await _wait_seconds(CPU_WAIT - 0.3)
	var err := ""
	if not card.visible:
		err = "with only CPUs, the card should still show for %.1f s" % CPU_WAIT
	elif not await _wait_for(func() -> bool: return not card.visible, 0.6):
		err = "with only CPUs, the card should close after %.1f s" % CPU_WAIT
	_close(minigame)
	return err


func test_s19_count_down_then_go() -> Variant:
	_party().call(&"join", KEYBOARD)
	_party().call(&"start")
	var minigame := await _open_minigame(5.0)
	var guest := minigame.get_node("Guests/Guest1") as Node2D
	var start := guest.position
	var countdown := minigame.get_node("Countdown") as CanvasLayer
	var number := minigame.get_node("Countdown/Center/Number") as TextureRect
	var go := [false]
	minigame.connect(&"started", func() -> void: go[0] = true)
	# D held all through the card and the countdown.
	_key(KEY_D, true)
	await _tap_key(KEY_F)
	var frames: Array[int] = []
	var moved_early := false
	var timer := get_tree().create_timer(READY_PAUSE + GO_AFTER + 1.0)
	while not go[0] and timer.time_left > 0.0:
		if countdown.visible and (frames.is_empty() or frames.back() != _count_frame(number)):
			frames.append(_count_frame(number))
		moved_early = moved_early or guest.position != start
		await get_tree().process_frame
	if countdown.visible and (frames.is_empty() or frames.back() != _count_frame(number)):
		frames.append(_count_frame(number))
	var err := ""
	if moved_early:
		err = "nobody should move before Go!"
	elif not go[0] or frames != [0, 1, 2, 3]:
		err = "the countdown should show 3, 2, 1 and Go! (frames 0 to 3) in turn, then start, not %s" % [frames]
	if err == "":
		var clock := minigame.get_node("Clock") as Timer
		if guest.get(&"device") != KEYBOARD or not minigame.get(&"playing") or clock.is_stopped():
			err = "at Go! the guests should take their players' devices and the clock should run"
		else:
			await _wait_seconds(0.5)
			if guest.position.x <= start.x:
				err = "after Go! set A's guest should walk right while D is held"
			elif _time_left(minigame) != "5":
				err = "the clock should show 5 seconds left, not %s" % _time_left(minigame)
			elif not await _wait_for(func() -> bool: return not minigame.get_node("Countdown").get(&"visible"), 1.0):
				err = "Go! should go away"
	await _let_go()
	_close(minigame)
	return err


func test_s19_time_up_ends_it_with_places_and_coins() -> Variant:
	_party().call(&"start")
	var minigame := await _open_minigame(5.0)
	var ended := [false]
	minigame.connect(&"ended", func() -> void: ended[0] = true)
	var err := ""
	if not await _wait_for(func() -> bool: return minigame.get(&"playing"), CPU_WAIT + GO_AFTER + 0.5):
		err = "the minigame should start"
	else:
		await _wait_seconds(4.5)
		if ended[0]:
			err = "a 5 s minigame should not end after 4.5 s"
		elif not await _wait_for(func() -> bool: return ended[0], 1.0):
			err = "a 5 s minigame should end when its time is up"
		elif minigame.get(&"playing") or _time_left(minigame) != "0":
			err = "at the end the clock should stop at 0, not %s" % _time_left(minigame)
		elif minigame.get(&"places") != [1, 1, 1, 1] or _coins() != [10, 10, 10, 10]:
			err = "with no scores every seat should share first place and win 10 coins: %s, %s" % [minigame.get(&"places"), _coins()]
		elif not minigame.get_node("Results").get(&"visible"):
			err = "the results should show"
		elif (minigame.get_node("Guests/Guest1")).get(&"device") != NOBODY:
			err = "nobody should move once it has ended"
	_close(minigame)
	return err


func test_s19_scores_give_places_and_coins() -> Variant:
	_party().call(&"join", KEYBOARD)
	_party().call(&"start")
	_party().call(&"add_coins", 3, 4)
	var minigame := await _open_minigame(30.0)
	minigame.call(&"add_score", 3, 9)
	await _tap_key(KEY_F)
	var err := ""
	if not await _wait_for(func() -> bool: return minigame.get(&"playing"), READY_PAUSE + GO_AFTER + 0.5):
		err = "the minigame should start"
	else:
		minigame.call(&"add_score", 1, 3)
		minigame.call(&"add_score", 2)
		minigame.call(&"add_score", 2, 2)
		minigame.call(&"add_score", 0)
		minigame.call(&"end")
		minigame.call(&"add_score", 3, 9)
		await _wait_frames(2)
		var rows := _result_rows(minigame)
		if minigame.get(&"scores") != [1, 3, 3, 0]:
			err = "only scores while playing should count: %s" % [minigame.get(&"scores")]
		elif minigame.get(&"places") != [3, 1, 1, 4]:
			err = "scores 1, 3, 3 and 0 should give places 3, 1, 1 and 4, not %s" % [minigame.get(&"places")]
		elif _coins() != [3, 10, 10, 4]:
			err = "each seat should win its place's coins on top of its own: %s" % [_coins()]
		elif rows != [[1, "P2", "+10"], [1, "P3", "+10"], [3, "P1", "+3"], [4, "P4", "+0"]]:
			err = "the results should list the seats from first, in seat order on a tie: %s" % [rows]
		elif minigame.get_node("Guests/Guest1").get(&"device") != NOBODY:
			err = "once it has ended, set A's guest should take no input"
	_close(minigame)
	return err


func test_s19_the_hosts_button_goes_on_from_the_results() -> Variant:
	_party().call(&"join", 0)
	_party().call(&"join", KEYBOARD)
	_party().call(&"start")
	var minigame := await _open_minigame(30.0)
	await _tap_button(0, JOY_BUTTON_A)
	await _tap_key(KEY_F)
	var err := ""
	if not await _wait_for(func() -> bool: return minigame.get(&"playing"), READY_PAUSE + GO_AFTER + 0.5):
		err = "the minigame should start"
	else:
		var to := str(minigame.get(&"return_scene"))
		minigame.call(&"end")
		var prompt := minigame.get_node("Results/Dim/Center/Card/Lines/Continue") as Control
		var device: Variant = prompt.get(&"device") if prompt.visible else null
		await _tap_button(0, JOY_BUTTON_A)
		if _scene_path() != MINIGAME_SCENE:
			err = "a press in the first %.1f s should not skip the results" % HOLD_TIME
		elif device != 0:
			err = "the results should show the host's button: controller 1 in seat 1"
		else:
			await _wait_seconds(HOLD_TIME + AUTO_TIME)
			await _tap_key(KEY_F)
			if _scene_path() != MINIGAME_SCENE:
				err = "only the host should go on, and the results should not go on by themselves"
			else:
				await _tap_button(0, JOY_BUTTON_A)
				if not await _wait_for(func() -> bool: return _scene_path() == to, 0.5):
					err = "the host's press should open the Return Scene, %s, not %s" % [to, _scene_path()]
	_close(get_tree().current_scene)
	_close(minigame)
	return err


func test_s19_cpus_alone_go_on_from_the_results_by_themselves() -> Variant:
	_party().call(&"start")
	var minigame := await _open_minigame(5.0)
	var err := ""
	if not await _wait_for(func() -> bool: return minigame.get(&"playing"), CPU_WAIT + GO_AFTER + 0.5):
		err = "the minigame should start"
	else:
		var to := str(minigame.get(&"return_scene"))
		minigame.call(&"end")
		var prompt := minigame.get_node("Results/Dim/Center/Card/Lines/Continue") as Control
		var shown := prompt.visible
		await _wait_seconds(HOLD_TIME + AUTO_TIME - 0.3)
		if shown:
			err = "with nobody to press, the results should show no button"
		elif _scene_path() != MINIGAME_SCENE:
			err = "the results should stay %.1f s" % (HOLD_TIME + AUTO_TIME)
		elif not await _wait_for(func() -> bool: return _scene_path() == to, 0.8):
			err = "with only CPUs, the results should go on by themselves to %s" % to
	_close(get_tree().current_scene)
	_close(minigame)
	return err


func test_s19_a_seat_can_change_hands_mid_minigame() -> Variant:
	_party().call(&"join", KEYBOARD)
	_party().call(&"start")
	var minigame := await _open_minigame(30.0)
	var card := minigame.get_node("RulesCard") as CanvasLayer
	var err := ""
	# The only person leaves the card: a CPU is ready at once.
	_party().call(&"hand_over", 0, NOBODY)
	await _wait_frames(2)
	if card.visible:
		err = "a seat handed to a CPU on the card should be ready, and the card close"
	elif not await _wait_for(func() -> bool: return minigame.get(&"playing"), GO_AFTER + 0.5):
		err = "the minigame should start"
	else:
		_party().call(&"hand_over", 2, 1)
		var guest := minigame.get_node("Guests/Guest3")
		if guest.get(&"device") != 1:
			err = "a seat taken over mid-minigame should play on with its new device"
		else:
			_party().call(&"hand_over", 2, NOBODY)
			if guest.get(&"device") != NOBODY:
				err = "a seat handed to a CPU mid-minigame should take no input"
	_close(minigame)
	return err


func test_s19_card_and_results_fit_at_large_text() -> Variant:
	_party().call(&"join", KEYBOARD)
	_party().call(&"join", 0)
	_party().call(&"start")
	# The widest names in every row: Rabbit, Bear, Juno and Wren. Characters
	# are never shared, so each seat takes the next wide one free.
	for n in 4:
		for i in 8:
			if str(_party().call(&"character", n)) in WIDE_NAMES:
				break
			_party().call(&"next_character", n, 1)
	var minigame := await _open_minigame(30.0, "Paint the most tiles in your colour before the time runs out")
	var settings := get_tree().root.get_node("Settings")
	settings.set(&"large_text", true)
	settings.call(&"apply")
	await _wait_frames(3)
	var card := (minigame.get_node(CARD) as Control).get_global_rect()
	await _tap_key(KEY_F)
	await _tap_button(0, JOY_BUTTON_A)
	var err := ""
	if not await _wait_for(func() -> bool: return minigame.get(&"playing"), READY_PAUSE + GO_AFTER + 0.5):
		err = "the minigame should start"
	else:
		minigame.call(&"end")
		await _wait_frames(3)
		var results := (minigame.get_node("Results/Dim/Center/Card") as Control).get_global_rect()
		var clock := (minigame.get_node("Top/Screen/TimeLeft") as Control).get_global_rect()
		if not SCREEN.encloses(card):
			err = "at large text, rules of %d letters should still fit the screen: the card is %s" % [RULES_MAX, card]
		elif not SCREEN.encloses(results):
			err = "at large text, the results should fit the screen: %s" % results
		elif not SCREEN.encloses(clock):
			err = "at large text, the clock should fit the screen: %s" % clock
	settings.set(&"large_text", false)
	settings.call(&"apply")
	_close(minigame)
	return err


func test_s19_minigame_layers() -> Variant:
	var minigame := (load(MINIGAME_SCENE) as PackedScene).instantiate()
	var layers := {}
	for layer_name: String in ["Hud", "Top", "RulesCard", "Results", "Countdown", "PauseMenu"]:
		var layer := minigame.get_node_or_null(layer_name) as CanvasLayer
		layers[layer_name] = layer.layer if layer != null else -1
	var return_scene := str(minigame.get(&"return_scene"))
	minigame.free()
	if layers.values().has(-1):
		return "the minigame needs a Hud, Top, RulesCard, Results, Countdown and PauseMenu: %s" % layers
	if layers["Top"] != layers["Hud"] or layers["RulesCard"] <= layers["Hud"] or layers["Results"] != layers["RulesCard"]:
		return "the clock should be on the HUD's layer and the cards above it: %s" % layers
	if layers["Countdown"] <= layers["RulesCard"] or layers["PauseMenu"] <= layers["Countdown"]:
		return "the countdown should be above the cards and the pause menu above all: %s" % layers
	if return_scene != "res://scenes/park.tscn":
		return "a minigame should go back to the park, not %s" % return_scene
	return ""


# Step 20: Free Play ----------------------------------------------------------

const TITLE_SCENE := "res://shell/title.tscn"
const JOIN_SCENE := "res://scenes/join.tscn"
const FREE_PLAY_SCENE := "res://scenes/free_play.tscn"
const FREE_PLAY_SCRIPT := "res://scripts/free_play.gd"
const FREE_PLAY_JOIN := "res://scenes/free_play_join.tscn"
const FREE_PLAY_BUTTON := "res://scripts/free_play_button.gd"
const KING_OF_THE_HILL := "res://scenes/minigames/king_of_the_hill.tscn"
## Saves' slot for a run that is never saved.
const NO_SLOT := 0
const CARD_LINES := "Layout/Center/Card/Lines"
## The longest name in the outline's ten minigames.
const LONGEST_NAME := "Last One Standing"


func test_s20_the_title_has_free_play_after_new_game() -> Variant:
	var title := (load(TITLE_SCENE) as PackedScene).instantiate()
	var new_game := title.get_node_or_null("Scroll/Menu/NewGame")
	var free_play := title.get_node_or_null("Scroll/Menu/FreePlay") as Button
	var scroll := title.get_node_or_null("Scroll") as ScrollContainer
	var err := ""
	if scroll == null or new_game == null or free_play == null:
		err = "the title's Menu should be in a ScrollContainer, Scroll, with FreePlay in it"
	elif free_play.get_index() != new_game.get_index() + 1:
		err = "Free Play should come right after New Game"
	elif free_play.text != "Free Play" or free_play.get_script() == null \
			or (free_play.get_script() as Script).resource_path != FREE_PLAY_BUTTON:
		err = "the FreePlay button should read Free Play and have %s" % FREE_PLAY_BUTTON
	elif not scroll.follow_focus or scroll.horizontal_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
		err = "Scroll should have Follow Focus on and never scroll sideways"
	title.free()
	return err


# With every button shown, as at step 39 with Achievements: at normal text
# the menu fits under the logo, and at large text it scrolls to the focus.
func test_s20_the_title_menu_scrolls_to_the_focus_at_large_text() -> Variant:
	var settings := get_tree().root.get_node("Settings")
	var title := (load(TITLE_SCENE) as PackedScene).instantiate()
	add_child(title)
	await _wait_frames(2)
	var menu := title.get_node("Scroll/Menu")
	var scroll := title.get_node("Scroll") as ScrollContainer
	menu.call(&"set_button_shown", menu.get_node("Achievements"), true)
	var err := ""
	for large: bool in [false, true]:
		settings.set(&"large_text", large)
		settings.call(&"apply")
		await _wait_frames(3)
		var size_name := "large" if large else "normal"
		var view := scroll.get_global_rect()
		var logo := (title.get_node("Logo") as Control).get_global_rect()
		if not SCREEN.encloses(view) or view.intersects(logo):
			err = "at %s text, Scroll should sit under the logo, on the screen: %s" % [size_name, view]
			break
		for child in menu.get_children():
			# The menu has a sound player of its own among its buttons.
			var button := child as BaseButton
			if button == null or not button.visible or button.disabled:
				continue
			button.grab_focus()
			await _wait_frames(3)
			if not view.encloses(button.get_global_rect()):
				err = "at %s text, %s should scroll into view when it has the focus" % [size_name, button.name]
				break
			if not large and scroll.scroll_vertical != 0:
				err = "at normal text, all six buttons should fit without scrolling"
				break
		if err != "":
			break
	settings.set(&"large_text", false)
	settings.call(&"apply")
	title.free()
	return err


func test_s20_a_run_with_no_slot_is_never_saved() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	saves.call(&"new_run", NO_SLOT)
	var path := str(saves.call(&"slot_path", NO_SLOT))
	var can_save: Variant = saves.call(&"can_save")
	var error: Variant = saves.call(&"save_run")
	# Frames, not milliseconds: with --fixed-fps a timer's seconds pass in
	# frames, as fast as the machine runs them.
	var started := Engine.get_process_frames()
	var autosave_error: Variant = await saves.call(&"autosave")
	var frames := Engine.get_process_frames() - started
	var written := FileAccess.file_exists(path)
	saves.call(&"new_run", 1)
	var can_save_now: Variant = saves.call(&"can_save")
	if can_save != false or can_save_now != true:
		return "can_save() should be false for a run started with Saves.NO_SLOT, and true for slot 1"
	if error != ERR_UNAVAILABLE or autosave_error != ERR_UNAVAILABLE:
		return "save_run() and autosave() with no slot should return ERR_UNAVAILABLE, not %s and %s" % [error, autosave_error]
	if frames > 0:
		return "autosave() with no slot should return at once, with no saving icon: it took %d frames" % frames
	if written:
		return "a run with no slot should write no file"
	return ""


func test_s20_the_pause_menu_saves_nothing_with_no_slot() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	var save_dir := str(saves.get(&"save_dir"))
	var minigame := await _open_minigame(30.0)
	var menu := minigame.get_node("PauseMenu")
	var save := menu.get_node("Dim/Panel/Menu/Save") as Button
	var shown: Array[bool] = []
	for slot in [NO_SLOT, 1, NO_SLOT]:
		saves.call(&"new_run", slot)
		menu.call(&"open")
		await _wait_frames(2)
		shown.append(save.visible)
		menu.call(&"close")
	var files := DirAccess.get_files_at(save_dir)
	menu.call(&"open")
	await _wait_frames(2)
	(menu.get_node("Dim/Panel/Menu/ReturnToTitle") as Button).pressed.emit()
	var back := await _wait_for(func() -> bool: return _scene_path() == TITLE_SCENE, 1.0)
	var files_after := DirAccess.get_files_at(save_dir)
	get_tree().paused = false
	_close(get_tree().current_scene)
	_close(minigame)
	saves.call(&"new_run", 1)
	if shown != [false, true, false]:
		return "the pause menu should hide Save for a run with no slot and show it for slot 1: shown %s" % [shown]
	if not back:
		return "Return to Title should open the title"
	if files_after != files:
		return "Return to Title with no slot should save nothing: %s became %s" % [files, files_after]
	return ""


func test_s20_free_play_starts_a_run_with_no_slot() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	saves.call(&"new_run", 2)
	var title := (load(TITLE_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(title)
	get_tree().current_scene = title
	await _wait_frames(2)
	(title.get_node("Scroll/Menu/FreePlay") as Button).pressed.emit()
	var slot: Variant = saves.get(&"slot")
	var opened := await _wait_for(func() -> bool: return _scene_path() == FREE_PLAY_JOIN, 1.0)
	var at := _scene_path()
	_close(get_tree().current_scene)
	_close(title)
	saves.call(&"new_run", 1)
	if slot != NO_SLOT:
		return "Free Play should start a run with Saves.NO_SLOT, not slot %s" % slot
	if not opened:
		return "Free Play should open %s, not %s" % [FREE_PLAY_JOIN, at]
	return ""


func test_s20_free_plays_join_screen_starts_free_play() -> Variant:
	var scene := load(FREE_PLAY_JOIN) as PackedScene
	var base := scene.get_state().get_node_instance(0)
	if base == null or base.resource_path != JOIN_SCENE:
		return "free_play_join.tscn should be a scene inherited from join.tscn"
	var join := scene.instantiate()
	get_tree().root.add_child(join)
	get_tree().current_scene = join
	await _wait_physics(2)
	var heading := (join.get_node("Layout/Top/Heading") as Label).text
	var to := str(join.get(&"party_scene"))
	await _tap_key(KEY_F)
	await _tap_key(KEY_F)
	var opened := await _wait_for(func() -> bool: return _scene_path() == FREE_PLAY_SCENE, 1.0)
	_close(get_tree().current_scene)
	_close(join)
	if heading != "Free Play":
		return "Free Play's join screen should read Free Play, not %s" % heading
	if to != FREE_PLAY_SCENE:
		return "its Party Scene should be %s, not %s" % [FREE_PLAY_SCENE, to]
	if not opened:
		return "joining and pressing Action again should open Free Play"
	return ""


func test_s20_free_play_shows_every_minigame_from_its_data() -> Variant:
	var list: Array = (load(FREE_PLAY_SCRIPT) as GDScript).call(&"load_all")
	var ids: Array[String] = []
	for data: Resource in list:
		ids.append(str(data.get(&"id")))
	var files: Array[String] = []
	for file in DirAccess.get_files_at(DATA_DIR):
		if file.get_extension() == "tres":
			files.append(file.get_basename())
	var sorted_ids := ids.duplicate()
	sorted_ids.sort()
	files.sort()
	if sorted_ids != files:
		return "load_all() should give every minigame in %s: %s, not %s" % [DATA_DIR, files, ids]
	for n in range(1, list.size()):
		var a: Resource = list[n - 1]
		var b: Resource = list[n]
		var kind_a := int(a.get(&"kind"))
		var kind_b := int(b.get(&"kind"))
		if kind_a > kind_b or (kind_a == kind_b and str(a.get(&"display_name")) > str(b.get(&"display_name"))):
			return "the minigames should go by kind, then by name: %s" % [ids]
	var free_play := await _open_free_play()
	var shown: Resource = (free_play.get(&"minigames") as Array)[int(free_play.get(&"at"))]
	var err := _check_free_play(free_play, shown)
	_close(free_play)
	return err


func test_s20_minigames_go_by_kind_then_by_name() -> Variant:
	var script := load(FREE_PLAY_SCRIPT) as GDScript
	var datas: Array[Resource] = []
	for made: Array in [[2, "Apple"], [0, "Zebra"], [0, "Apple"], [1, "Moon"]]:
		var data := (load(DATA_SCRIPT) as GDScript).new() as Resource
		data.set(&"kind", made[0])
		data.set(&"display_name", made[1])
		datas.append(data)
	datas.sort_custom(func(a: Resource, b: Resource) -> bool: return script.call(&"goes_before", a, b))
	var order: Array[String] = []
	for data in datas:
		order.append("%d %s" % [data.get(&"kind"), data.get(&"display_name")])
	var want: Array[String] = ["0 Apple", "0 Zebra", "1 Moon", "2 Apple"]
	if order != want:
		return "goes_before() should put free-for-all first, then 1 vs 3, then 2 vs 2, by name within a kind: %s, not %s" % [want, order]
	return ""


func test_s20_anyone_chooses_round_the_list() -> Variant:
	var free_play := await _open_free_play()
	_fake_minigames(free_play, 3)
	var got: Array = []
	await _tap_key(KEY_D)
	got.append(free_play.get(&"at"))
	await _tap_key(KEY_RIGHT)
	got.append(free_play.get(&"at"))
	await _tap_button(0, JOY_BUTTON_DPAD_RIGHT)
	got.append(free_play.get(&"at"))
	await _tap_key(KEY_A)
	got.append(free_play.get(&"at"))
	(free_play.get_node("Layout/Top/Next") as BaseButton).pressed.emit()
	got.append(free_play.get(&"at"))
	(free_play.get_node("Layout/Top/Previous") as BaseButton).pressed.emit()
	got.append(free_play.get(&"at"))
	var shown: Resource = (free_play.get(&"minigames") as Array)[2]
	var err := _check_free_play(free_play, shown)
	_close(free_play)
	if got != [1, 2, 0, 2, 0, 2]:
		return "D, Right, the d-pad, A, Next and Previous should go round the list 1, 2, 0, 2, 0, 2: got %s" % [got]
	return err


func test_s20_action_plays_it_and_its_results_come_back() -> Variant:
	_party().call(&"join", KEYBOARD)
	_party().call(&"start")
	var free_play := await _open_free_play()
	var at := int(free_play.get(&"at"))
	var data: Resource = (free_play.get(&"minigames") as Array)[at]
	await _tap_key(KEY_F)
	var err := ""
	if not await _wait_for(func() -> bool: return _scene_path() == str(data.get(&"scene")), 1.0):
		err = "Action should play %s, not open %s" % [data.get(&"scene"), _scene_path()]
	else:
		var minigame := get_tree().current_scene
		var back_to := str(minigame.get(&"return_scene"))
		await _tap_key(KEY_F)
		if back_to != FREE_PLAY_SCENE:
			err = "a minigame played from Free Play should come back to it, not to %s" % back_to
		elif not await _wait_for(func() -> bool: return minigame.get(&"playing"), READY_PAUSE + GO_AFTER + 0.5):
			err = "the minigame should start"
		else:
			minigame.call(&"end")
			await _wait_seconds(HOLD_TIME + 0.1)
			await _tap_key(KEY_F)
			if not await _wait_for(func() -> bool: return _scene_path() == FREE_PLAY_SCENE, 1.0):
				err = "Action on the results should come back to Free Play, not %s" % _scene_path()
			else:
				# The press that left the results doesn't play again.
				await _wait_frames(3)
				var again := get_tree().current_scene
				var showing: Resource = (again.get(&"minigames") as Array)[int(again.get(&"at"))]
				if _scene_path() != FREE_PLAY_SCENE:
					err = "the press that left the results should not play again"
				elif showing.get(&"id") != data.get(&"id"):
					err = "Free Play should come back to %s, the minigame just played" % data.get(&"id")
	_close(get_tree().current_scene)
	_close(free_play)
	return err


func test_s20_pause_and_back_go_to_the_title() -> Variant:
	var got: Array[String] = []
	for how in ["key", "pad", "mouse"]:
		var free_play := await _open_free_play()
		match how:
			"key":
				await _tap_key(KEY_ESCAPE)
			"pad":
				await _tap_button(0, JOY_BUTTON_START)
			"mouse":
				(free_play.get_node("Layout/Top/Back") as Button).pressed.emit()
		await _wait_for(func() -> bool: return _scene_path() == TITLE_SCENE, 1.0)
		got.append(_scene_path())
		_close(get_tree().current_scene)
		_close(free_play)
	if got != [TITLE_SCENE, TITLE_SCENE, TITLE_SCENE]:
		return "Escape, Start and the Back button should each open the title: got %s" % [got]
	return ""


func test_s20_free_play_fits_at_large_text() -> Variant:
	var settings := get_tree().root.get_node("Settings")
	var free_play := await _open_free_play()
	_fake_minigames(free_play, 1)
	var data: Resource = (free_play.get(&"minigames") as Array)[0]
	data.set(&"display_name", LONGEST_NAME)
	data.set(&"rules", "Paint the most tiles in your colour before the time runs out")
	data.set(&"time", 45)
	free_play.call(&"show_minigame")
	settings.set(&"large_text", true)
	settings.call(&"apply")
	await _wait_frames(3)
	var err := ""
	var top := free_play.get_node("Layout/Top")
	for part: String in ["Layout/Top/Back", "Layout/Top/Previous", "Layout/Top/Name", "Layout/Top/Next",
			"Layout/Top/Play", "Layout/Center/Card", "Layout/Hints"]:
		var rect := (free_play.get_node(part) as Control).get_global_rect()
		if not SCREEN.encloses(rect):
			err = "at large text, %s should fit the screen: %s" % [part, rect]
			break
	if err == "" and (top.get_node("Name") as Label).get_line_count() > 1:
		err = "at large text, %s should fit on one line" % LONGEST_NAME
	settings.set(&"large_text", false)
	settings.call(&"apply")
	_close(free_play)
	return err


# Step 21: King of the Hill ---------------------------------------------------

const HILL_SCENE := "res://scenes/hill.tscn"
const HILL_DATA := "res://data/minigames/king_of_the_hill.tres"
## The hill's spots, in order: it starts on the first.
const HILL_SPOTS: Array[Vector2] = [Vector2(160, 88), Vector2(96, 152), Vector2(224, 152)]
const HILL_TIME := 45.0
const HILL_MOVE := 15.0
## The hill sinks, then rises, each for 0.3 s.
const HILL_SINK := 0.3
const CORNER := "Hud/Screen/Corner%d/Lines"


func test_s21_the_hill_and_its_minigame() -> Variant:
	var hill := (load(HILL_SCENE) as PackedScene).instantiate() as Area2D
	var stage := hill.get_node_or_null("Stage") as TileMapLayer
	var flag := hill.get_node_or_null("Flag") as AnimatedSprite2D
	var sound := hill.get_node_or_null("PointSound") as AudioStreamPlayer
	var err := ""
	if stage == null or flag == null or sound == null or hill.get_node_or_null("Shape") == null:
		err = "the hill needs a Stage, a Shape, a Flag and a PointSound"
	elif hill.collision_mask & 2 == 0 or hill.collision_layer != 0:
		err = "the hill should look for guests, layer 2, and be on no layer itself"
	elif stage.get_used_cells().size() != 12 or stage.get_used_rect() != Rect2i(-2, -2, 4, 3):
		err = "the stage should be 4 by 3 cells from (-2, -2), not %s" % stage.get_used_rect()
	elif flag.visible or not flag.sprite_frames.has_animation(&"wave"):
		err = "the flag should wave, and be down until someone holds the hill"
	elif sound.bus != &"SFX" or sound.stream == null:
		err = "the point sound should play sfx_hill on the SFX bus"
	else:
		for cell in stage.get_used_cells():
			var terrain := stage.get_cell_tile_data(cell).terrain
			if stage.tile_set.get_terrain_name(0, terrain) != "stage":
				err = "every cell of the stage should be the stage terrain: %s is not" % cell
				break
	hill.free()
	if err != "":
		return err
	var data := load(HILL_DATA) as Resource
	if float(data.get(&"time")) != HILL_TIME:
		return "King of the Hill should last %d s, not %s" % [HILL_TIME, data.get(&"time")]
	var minigame := (load(KING_OF_THE_HILL) as PackedScene).instantiate()
	var spots: Array[Vector2] = []
	for spot in minigame.get_node("HillSpots").get_children():
		spots.append((spot as Node2D).position)
	var at := (minigame.get_node("Hill") as Node2D).position
	minigame.free()
	if spots != HILL_SPOTS or at != HILL_SPOTS[0]:
		return "the hill should start on the first of its spots %s: %s, at %s" % [HILL_SPOTS, spots, at]
	return ""


func test_s21_a_guest_walks_onto_the_hill_and_holds_it() -> Variant:
	_party().call(&"join", KEYBOARD)
	_party().call(&"start")
	var minigame := await _open_hill()
	await _tap_key(KEY_F)
	var err := ""
	if not await _wait_for(func() -> bool: return minigame.get(&"playing"), READY_PAUSE + GO_AFTER + 0.5):
		err = "King of the Hill should start"
	else:
		var flag := minigame.get_node("Hill/Flag") as CanvasItem
		var was_up := flag.visible
		# Up, then right: onto the stage, clear of the guests beside it.
		_key(KEY_W, true)
		await _wait_seconds(0.3)
		_key(KEY_W, false)
		_key(KEY_D, true)
		await _wait_seconds(0.5)
		await _let_go()
		var corner := minigame.get_node("Hud/Screen/Corner1") as CanvasItem
		if was_up:
			err = "the flag should be down while nobody holds the hill"
		elif minigame.get(&"holder") != 0:
			err = "set A's guest walked onto the hill, at %s: seat 1 should hold it, not %s" % [
					(minigame.get_node("Guests/Guest1") as Node2D).position, minigame.get(&"holder")]
		elif not flag.visible or flag.material != corner.material or flag.material == null:
			err = "the flag should fly in seat 1's colour, as its corner's stripe"
	_close(minigame)
	return err


func test_s21_alone_on_the_hill_scores_a_point_a_second() -> Variant:
	_party().call(&"start")
	var minigame := await _start_hill()
	var err := ""
	if minigame == null:
		return "King of the Hill should start"
	_put(minigame, 2, HILL_SPOTS[0])
	await _wait_seconds(0.9)
	var early: Array = (minigame.get(&"scores") as Array).duplicate()
	await _wait_seconds(0.2)
	var first: Array = (minigame.get(&"scores") as Array).duplicate()
	await _wait_seconds(2.0)
	var scores: Array = minigame.get(&"scores")
	if early != [0, 0, 0, 0] or first != [0, 0, 1, 0]:
		err = "seat 3 alone should score its first point after 1 s: %s at 0.9 s, %s at 1.1 s" % [early, first]
	elif scores != [0, 0, 3, 0]:
		err = "seat 3 alone should score a point each second: %s after 3.1 s" % [scores]
	elif _corner_points(minigame, 2) != "3":
		err = "seat 3's corner should show its 3 points, not %s" % _corner_points(minigame, 2)
	_close(minigame)
	return err


func test_s21_two_on_the_hill_contest_it() -> Variant:
	_party().call(&"start")
	var minigame := await _start_hill()
	if minigame == null:
		return "King of the Hill should start"
	var flag := minigame.get_node("Hill/Flag") as CanvasItem
	_put(minigame, 0, HILL_SPOTS[0] + Vector2(-16, 0))
	_put(minigame, 1, HILL_SPOTS[0] + Vector2(16, 0))
	await _wait_seconds(2.5)
	var err := ""
	if minigame.get(&"scores") != [0, 0, 0, 0] or minigame.get(&"holder") != -1:
		err = "two on the hill should contest it: nobody scores, not %s" % [minigame.get(&"scores")]
	elif flag.visible:
		err = "the flag should be down while the hill is contested"
	else:
		_put(minigame, 1, Vector2(140, 112))
		await _wait_seconds(1.1)
		if minigame.get(&"scores") != [1, 0, 0, 0] or not flag.visible:
			err = "once the other left, seat 1 alone should hold it and score: %s" % [minigame.get(&"scores")]
	_close(minigame)
	return err


func test_s21_off_the_hill_the_second_starts_again() -> Variant:
	_party().call(&"start")
	var minigame := await _start_hill()
	if minigame == null:
		return "King of the Hill should start"
	_put(minigame, 3, HILL_SPOTS[0])
	await _wait_seconds(0.6)
	_put(minigame, 3, Vector2(220, 112))
	await _wait_seconds(0.2)
	_put(minigame, 3, HILL_SPOTS[0])
	await _wait_seconds(0.6)
	var err := ""
	if minigame.get(&"scores") != [0, 0, 0, 0]:
		err = "0.6 s, off, then 0.6 s again should score nothing: %s" % [minigame.get(&"scores")]
	else:
		await _wait_seconds(0.5)
		if minigame.get(&"scores") != [0, 0, 0, 1]:
			err = "a whole second back on the hill should score: %s" % [minigame.get(&"scores")]
	_close(minigame)
	return err


func test_s21_the_hill_moves_after_15_seconds() -> Variant:
	_party().call(&"start")
	var minigame := await _start_hill()
	if minigame == null:
		return "King of the Hill should start"
	var hill := minigame.get_node("Hill") as Node2D
	_put(minigame, 0, HILL_SPOTS[0])
	await _wait_seconds(HILL_MOVE - 0.5)
	var err := ""
	var before := int((minigame.get(&"scores") as Array)[0])
	if hill.position != HILL_SPOTS[0] or before != 14:
		err = "for 15 s the hill should stay put and seat 1 score each second: at %s, %d points" % [hill.position, before]
	else:
		await _wait_seconds(0.5 + HILL_SINK / 2.0)
		if minigame.get(&"holder") != -1 or hill.modulate.a >= 1.0:
			err = "at 15 s the hill should sink, held by nobody"
		elif not await _wait_for(func() -> bool: return hill.position == HILL_SPOTS[1] and hill.modulate.a == 1.0, 2.0 * HILL_SINK):
			err = "the hill should rise at its second spot, %s: at %s" % [HILL_SPOTS[1], hill.position]
		else:
			var after := int((minigame.get(&"scores") as Array)[0])
			await _wait_seconds(1.5)
			if after > 15 or int((minigame.get(&"scores") as Array)[0]) != after:
				err = "seat 1, left behind at the first spot, should score no more: %d, then %s" % [after, minigame.get(&"scores")]
	_close(minigame)
	return err


func test_s21_the_hill_goes_round_its_spots() -> Variant:
	_party().call(&"start")
	var minigame := await _open_hill()
	# A move each second instead of each 15, set before Go! starts the timer.
	var timer := minigame.get_node("MoveTimer") as Timer
	timer.wait_time = 1.0
	var err := ""
	if not await _wait_for(func() -> bool: return minigame.get(&"playing"), CPU_WAIT + GO_AFTER + 0.5):
		err = "King of the Hill should start"
	elif timer.is_stopped():
		err = "the move timer should start at Go!"
	else:
		var hill := minigame.get_node("Hill") as Node2D
		var seen: Array[Vector2] = []
		# Each move starts on the second and is done 0.6 s later: look
		# half a second after each.
		await _wait_seconds(0.5)
		for n in 3:
			await _wait_seconds(1.0)
			seen.append(hill.position)
		if seen != [HILL_SPOTS[1], HILL_SPOTS[2], HILL_SPOTS[0]]:
			err = "the hill should go to each spot in turn, then back to the first: %s" % [seen]
		else:
			minigame.call(&"end")
			if not timer.is_stopped():
				err = "the hill should stop moving at the end"
	_close(minigame)
	return err


func test_s21_the_corners_show_points_while_it_plays() -> Variant:
	_party().call(&"start")
	_party().call(&"add_coins", 1, 7)
	var minigame := await _open_hill()
	var before := _corner_rows(minigame)
	var err := ""
	if before != [[true, false], [true, false], [true, false], [true, false]]:
		err = "before Go! the corners should show coins and trophies, not points: %s" % [before]
	elif not await _wait_for(func() -> bool: return minigame.get(&"playing"), CPU_WAIT + GO_AFTER + 0.5):
		err = "King of the Hill should start"
	else:
		await _wait_frames(2)
		var playing := _corner_rows(minigame)
		minigame.call(&"add_score", 1, 4)
		if playing != [[false, true], [false, true], [false, true], [false, true]]:
			err = "while it plays the corners should show points, not coins: %s" % [playing]
		elif _corner_points(minigame, 0) != "0" or _corner_points(minigame, 1) != "4":
			err = "seat 2's corner should show its 4 points, the others 0"
		else:
			minigame.call(&"end")
			await _wait_frames(2)
			var coins := (minigame.get_node((CORNER + "/Score/Coins") % 2) as Label).text
			if _corner_rows(minigame) != before:
				err = "after the end the corners should show coins again"
			elif coins != "17":
				err = "seat 2's corner should show its 7 coins and 10 more for first place, not %s" % coins
	_close(minigame)
	return err


# Step 22: Coin Grab ----------------------------------------------------------

const COIN_GRAB := "res://scenes/minigames/coin_grab.tscn"
const COIN_GRAB_DATA := "res://data/minigames/coin_grab.tres"
const COIN_GRAB_SCRIPT := "res://scripts/coin_grab.gd"
const COIN_SCENE := "res://scenes/coin.tscn"
const SPAWN_TIME := 0.6
const FALL_TIME := 0.5
## Where coins fall, ends included.
const COIN_FIELD := Rect2i(72, 56, 177, 113)
## On the ground for 4 s, then 1 s to fade.
const COIN_LIFE := 5.0
const DROP := 3
const TOSS_MIN := 16.0
const TOSS_MAX := 28.0
const TOSS_TIME := 0.35
## A knocked guest staggers this long before its coins come loose.
const HIT_TIME := 0.34
## FNV-1a of "abc", 32 bits: the seeds a party draws from never change.
const FNV_ABC := 0x1A47E90B


func test_s22_coin_grab_and_its_coin() -> Variant:
	var data := load(COIN_GRAB_DATA) as Resource
	if data.get(&"kind") != 0 or float(data.get(&"time")) != 30.0 or data.get(&"scene") != COIN_GRAB:
		return "Coin Grab should be a free-for-all of 30 s played in %s" % COIN_GRAB
	var coin := (load(COIN_SCENE) as PackedScene).instantiate() as Area2D
	var picture := coin.get_node_or_null("Picture") as AnimatedSprite2D
	var err := ""
	if coin.monitoring or coin.collision_layer != 0 or coin.collision_mask & 2 == 0:
		err = "a coin should look for guests, layer 2, only once it lands: Monitoring off, on no layer"
	elif picture == null or picture.autoplay != "spin" or coin.get_node_or_null("Shape") == null:
		err = "a coin needs a Picture that spins and a Shape"
	coin.free()
	if err != "":
		return err
	var minigame := (load(COIN_GRAB) as PackedScene).instantiate()
	for part: String in ["Coins", "SpawnTimer", "CoinSound", "LossSound"]:
		if minigame.get_node_or_null(part) == null:
			err = "Coin Grab needs a node %s" % part
	if err == "" and (minigame.get_node("LossSound") as AudioStreamPlayer).bus != &"SFX":
		err = "Coin Grab's sounds should play on the SFX bus"
	minigame.free()
	return err


func test_s22_the_party_draws_from_streams_of_its_own() -> Variant:
	var party := _party()
	if int(party.call(&"seed_from_text", "abc")) != FNV_ABC:
		return "seed_from_text(\"abc\") should be FNV-1a's %d, not %s" % [FNV_ABC, party.call(&"seed_from_text", "abc")]
	party.call(&"start")
	_set_seed(77)
	var first := _first_draws(party.call(&"rng_for", "coin_grab:falls"))
	var again := _first_draws(party.call(&"rng_for", "coin_grab:falls"))
	var other_use := _first_draws(party.call(&"rng_for", "coin_grab:drops"))
	_set_seed(78)
	var other_seed := _first_draws(party.call(&"rng_for", "coin_grab:falls"))
	_set_seed(77)
	(_saves().get(&"state") as Dictionary)["turn"] = 2
	var other_turn := _first_draws(party.call(&"rng_for", "coin_grab:falls"))
	if first != again:
		return "the same seed, turn and use should draw the same numbers"
	if first == other_use or first == other_seed or first == other_turn:
		return "another use, seed or turn should draw other numbers"
	var seed_before := int(party.call(&"party_seed"))
	party.call(&"reseed")
	var seed_after := int(party.call(&"party_seed"))
	if seed_after == seed_before or seed_after <= 0:
		return "reseed() should give the party a new seed above 0, not %d" % seed_after
	return ""


func test_s22_a_coin_falls_every_0_6_seconds() -> Variant:
	_party().call(&"start")
	_set_seed(77)
	var minigame := await _open_scene(COIN_GRAB)
	var spots := _record_coins(minigame)
	var err := ""
	if not await _wait_for(func() -> bool: return minigame.get(&"playing"), CPU_WAIT + GO_AFTER + 0.5):
		err = "Coin Grab should start"
	elif not spots.is_empty():
		err = "no coin should fall before Go!"
	else:
		await _wait_seconds(5.0 * SPAWN_TIME + 0.1)
		if spots.size() != 5:
			err = "five coins should fall in the first 3.1 s, one each 0.6 s, not %d" % spots.size()
		else:
			for spot: Vector2 in spots:
				if not COIN_FIELD.has_point(Vector2i(spot)) or spot != spot.round():
					err = "each coin should fall on a whole pixel in %s, not at %s" % [COIN_FIELD, spot]
			minigame.call(&"end")
			await _wait_seconds(2.0 * SPAWN_TIME)
			if err == "" and spots.size() != 5:
				err = "no coin should fall once it has ended"
	_close(minigame)
	return err


func test_s22_the_same_seed_drops_the_same_coins() -> Variant:
	var first := await _falls_with_seed(77, false)
	var again := await _falls_with_seed(77, true)
	var other := await _falls_with_seed(78, false)
	if first.size() != 4:
		return "four coins should fall in the first 2.5 s, not %d" % first.size()
	if again != first:
		return "the same seed should drop coins on the same spots, even with coins knocked loose between: %s, then %s" % [first, again]
	if other == first:
		return "another seed should drop coins elsewhere"
	return ""


func test_s22_a_coin_is_picked_up_once_it_lands() -> Variant:
	_party().call(&"start")
	var minigame := await _open_scene(COIN_GRAB)
	var spots := _record_coins(minigame)
	var err := ""
	if not await _wait_for(func() -> bool: return minigame.get(&"playing"), CPU_WAIT + GO_AFTER + 0.5):
		err = "Coin Grab should start"
	elif not await _wait_for(func() -> bool: return spots.size() == 1, SPAWN_TIME + 0.1):
		err = "a coin should fall"
	else:
		var coin := minigame.get_node("Coins").get_child(0)
		# The other two leave the physics world: the seed may drop the coin
		# where one of them stands.
		for n in [2, 3]:
			minigame.get_node("Guests/Guest%d" % (n + 1)).process_mode = Node.PROCESS_MODE_DISABLED
		# Two guests side by side on its spot as it falls, both touching it
		# and not each other: neither has it yet.
		_put(minigame, 0, spots[0] + Vector2(-6, 0))
		_put(minigame, 1, spots[0] + Vector2(6, 0))
		await _wait_seconds(FALL_TIME - 0.15)
		var falling: Array = (minigame.get(&"scores") as Array).duplicate()
		var was_there := is_instance_valid(coin)
		# A weak reference: a lambda that holds the coin itself reports an
		# error once the coin is freed.
		var held: WeakRef = weakref(coin)
		var gone := await _wait_for(func() -> bool: return held.get_ref() == null, 0.4)
		var sound := (minigame.get_node("CoinSound") as AudioStreamPlayer).playing
		var scores: Array = minigame.get(&"scores")
		if falling != [0, 0, 0, 0] or not was_there:
			err = "a falling coin can't be picked up: %s" % [falling]
		elif not gone:
			err = "a coin picked up should be gone"
		elif scores[0] + scores[1] != 1 or scores[2] + scores[3] != 0:
			err = "once it lands, the coin should go to one of the two guests on it: %s" % [scores]
		elif not sound:
			err = "picking up a coin should play the coin sound"
		elif _corner_points(minigame, 0 if scores[0] == 1 else 1) != "1":
			err = "the corner should count the coin"
	_close(minigame)
	return err


func test_s22_a_shove_knocks_coins_loose() -> Variant:
	_party().call(&"join", KEYBOARD)
	_party().call(&"start")
	var minigame := await _open_scene(COIN_GRAB)
	await _tap_key(KEY_F)
	var err := ""
	if not await _wait_for(func() -> bool: return minigame.get(&"playing"), READY_PAUSE + GO_AFTER + 0.5):
		_close(minigame)
		return "Coin Grab should start"
	minigame.call(&"add_score", 1, 4)
	var shover := minigame.get_node("Guests/Guest1") as Node2D
	var shoved := minigame.get_node("Guests/Guest2") as Node2D
	_put(minigame, 1, Vector2(160, 120))
	_put(minigame, 0, Vector2(146, 120))
	shover.set(&"facing", "right")
	# P3's and P4's guests stand where the coins could land: out of the way.
	_out_of_the_field(minigame, [2, 3])
	var knocked := [false]
	shoved.connect(&"knocked", func() -> void: knocked[0] = true)
	# No coin falls meanwhile: only knocked ones come.
	(minigame.get_node("SpawnTimer") as Timer).stop()
	var tossed := _record_coins(minigame)
	await _wait_physics(1)
	await _tap_key(KEY_F)
	var staggering: Array = (minigame.get(&"scores") as Array).duplicate()
	var tossed_early := tossed.size()
	await _wait_seconds(HIT_TIME + 0.05)
	var at := shoved.position
	if not knocked[0] or staggering != [0, 4, 0, 0] or tossed_early != 0:
		err = "a shove should knock P2's guest, which keeps its coins while it staggers: %s" % [staggering]
	elif minigame.get(&"scores") != [0, 1, 0, 0]:
		err = "after the stagger, 3 of its 4 coins should come loose: %s" % [minigame.get(&"scores")]
	elif not (minigame.get_node("LossSound") as AudioStreamPlayer).playing:
		err = "coins knocked loose should play the loss sound"
	else:
		var near := tossed.filter(func(spot: Vector2) -> bool:
			return spot.distance_to(at) >= TOSS_MIN - 1.0 and spot.distance_to(at) <= TOSS_MAX + 1.0)
		if tossed.size() != DROP or near.size() != DROP:
			err = "the 3 coins should land 16 to 28 px round where the guest stopped, %s: %s" % [at, tossed]
		else:
			# Once they land, anyone can pick them up: P3 takes one the
			# shover hasn't.
			await _wait_seconds(TOSS_TIME + 0.05)
			var left := minigame.get_node("Coins").get_children()
			if not left.is_empty():
				_put(minigame, 2, (left[0] as Node2D).position)
				await _wait_physics(3)
			if (minigame.get(&"scores") as Array)[2] != 1:
				err = "a coin knocked loose should be picked up like any other: %s" % [minigame.get(&"scores")]
	await _let_go()
	_close(minigame)
	return err


func test_s22_a_knock_drops_what_the_guest_has() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(COIN_GRAB)
	if minigame == null:
		return "Coin Grab should start"
	var guest := minigame.get_node("Guests/Guest3")
	var coins := minigame.get_node("Coins")
	(minigame.get_node("SpawnTimer") as Timer).stop()
	# The other guests out of the way, so none picks up a dropped coin.
	_out_of_the_field(minigame, [0, 1, 3])
	var dropped: Array[int] = []
	var scores: Array[int] = []
	minigame.call(&"add_score", 2, 2)
	for i in 2:
		var before := coins.get_child_count()
		# The second time, far from the coins it dropped the first.
		if i == 1:
			_put(minigame, 2, Vector2(260, 150))
			await _wait_physics(1)
		guest.call(&"knock", Vector2.LEFT)
		await _wait_seconds(HIT_TIME + 0.05)
		dropped.append(coins.get_child_count() - before)
		scores.append(int((minigame.get(&"scores") as Array)[2]))
		await _wait_seconds(TOSS_TIME + 0.2)
	var err := ""
	if dropped != [2, 0] or scores != [0, 0]:
		err = "a guest with 2 coins should drop both, then none: dropped %s, left %s" % [dropped, scores]
	_close(minigame)
	return err


func test_s22_a_pause_holds_the_stagger() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(COIN_GRAB)
	if minigame == null:
		return "Coin Grab should start"
	(minigame.get_node("SpawnTimer") as Timer).stop()
	minigame.call(&"add_score", 0, 3)
	minigame.get_node("Guests/Guest1").call(&"knock", Vector2.RIGHT)
	get_tree().paused = true
	await _wait_seconds(HIT_TIME + 0.3)
	var paused: Array = (minigame.get(&"scores") as Array).duplicate()
	get_tree().paused = false
	await _wait_seconds(HIT_TIME + 0.05)
	var err := ""
	if paused != [3, 0, 0, 0]:
		err = "no coins should come loose while the game is paused: %s" % [paused]
	elif minigame.get(&"scores") != [0, 0, 0, 0]:
		err = "the coins should come loose once the game goes on: %s" % [minigame.get(&"scores")]
	_close(minigame)
	return err


func test_s22_coins_fade_if_nobody_takes_them() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(COIN_GRAB)
	if minigame == null:
		return "Coin Grab should start"
	# A coin landing on a CPU's guest would be taken: nobody on the field.
	_out_of_the_field(minigame, [0, 1, 2, 3])
	var spots := _record_coins(minigame)
	var err := ""
	if not await _wait_for(func() -> bool: return spots.size() == 1, SPAWN_TIME + 0.1):
		err = "a coin should fall"
	else:
		var coin := minigame.get_node("Coins").get_child(0) as CanvasItem
		await _wait_seconds(FALL_TIME + COIN_LIFE - 0.2)
		if not is_instance_valid(coin) or coin.modulate.a >= 1.0:
			err = "a coin nobody takes should lie 4 s, then fade"
		else:
			await _wait_seconds(0.4)
			if is_instance_valid(coin):
				err = "a coin nobody takes should be gone 5 s after it lands"
	_close(minigame)
	return err


func test_s22_free_play_gives_each_play_a_new_seed() -> Variant:
	_party().call(&"join", KEYBOARD)
	_party().call(&"start")
	var free_play := await _open_free_play()
	var before := int(_party().call(&"party_seed"))
	free_play.call(&"play")
	await _wait_frames(2)
	var after := int(_party().call(&"party_seed"))
	var err := ""
	if after == before or after <= 0:
		err = "Free Play should give the party a new seed for each play: %d, then %d" % [before, after]
	_close(get_tree().current_scene)
	_close(free_play)
	return err


# Step 23: Last One Standing -------------------------------------------------

const LAST_ONE := "res://scenes/minigames/last_one_standing.tscn"
const LAST_ONE_DATA := "res://data/minigames/last_one_standing.tres"
const LAST_ONE_SCRIPT := "res://scripts/last_one_standing.gd"
const PARK_TILES := "res://scenes/park_tiles.tres"
const LAKE_SOURCE := 1
const WHOLE_PLANK := Vector2i(0, 1)
const CRACKED_PLANK := Vector2i(1, 1)
const SINKING_PLANK := Vector2i(2, 1)
const SUNK_PLANK := Vector2i(3, 1)
const RAFT_RECT := Rect2i(4, 3, 12, 7)
const CRACK_EVERY := 0.25
const CRACKED_TIME := 1.2
const SINKING_TIME := 0.4
const GUEST_FALL_TIME := 0.58


func test_s23_last_one_standing_and_its_raft() -> Variant:
	var data := load(LAST_ONE_DATA) as Resource
	if data.get(&"kind") != 0 or float(data.get(&"time")) != 30.0 or data.get(&"scene") != LAST_ONE:
		return "Last One Standing should be a free-for-all of 30 s played in %s" % LAST_ONE
	if String(data.get(&"rules")).length() > 60:
		return "Last One Standing's rules should fit in 60 letters"
	var lake := (load(PARK_TILES) as TileSet).get_source(LAKE_SOURCE) as TileSetAtlasSource
	for plank: Vector2i in [WHOLE_PLANK, CRACKED_PLANK, SINKING_PLANK, SUNK_PLANK]:
		if not lake.has_tile(plank):
			return "the lake's atlas needs a tile at %s for the raft" % plank
	var minigame := (load(LAST_ONE) as PackedScene).instantiate()
	var raft := minigame.get_node_or_null("Raft") as TileMapLayer
	var err := ""
	if raft == null:
		err = "Last One Standing needs a TileMapLayer named Raft"
	elif raft.get_used_rect() != RAFT_RECT or raft.get_used_cells_by_id(LAKE_SOURCE, WHOLE_PLANK).size() != RAFT_RECT.get_area():
		err = "the raft should be whole planks from cell (4, 3) to (15, 9), not %s" % raft.get_used_rect()
	elif (minigame.get_node("Ground") as TileMapLayer).get_used_cells_by_id(LAKE_SOURCE, Vector2i.ZERO).size() != 240:
		err = "the lake should be water all over, 20 by 12 cells"
	else:
		for part: String in ["CrackTimer", "CrackSound"]:
			if minigame.get_node_or_null(part) == null:
				err = "Last One Standing needs a node %s" % part
	if err == "" and (minigame.get_node("CrackSound") as AudioStreamPlayer).bus != &"SFX":
		err = "the crack should play on the SFX bus"
	minigame.free()
	return err


func test_s23_rings_go_from_the_edge_in() -> Variant:
	var script := load(LAST_ONE_SCRIPT) as GDScript
	var rings: Array = script.call(&"rings_of", RAFT_RECT, 2)
	var sizes := rings.map(func(ring: Array) -> int: return ring.size())
	if sizes != [34, 26]:
		return "a 12 by 7 raft's two outer rings should hold 34 and 26 planks, not %s" % [sizes]
	if not (rings[0] as Array).has(Vector2i(15, 9)) or not (rings[1] as Array).has(Vector2i(5, 4)) or (rings[1] as Array).has(Vector2i(6, 5)):
		return "ring 0 should be the raft's border, and ring 1 the border inside it"
	var small: Array = script.call(&"rings_of", Rect2i(0, 0, 3, 3), 3)
	sizes = small.map(func(ring: Array) -> int: return ring.size())
	if sizes != [8, 1, 0]:
		return "a 3 by 3 raft's rings should hold 8, 1 and 0 planks, not %s" % [sizes]
	return ""


func test_s23_planks_crack_from_the_edge_in() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(LAST_ONE)
	if minigame == null:
		return "Last One Standing should start"
	var raft := minigame.get_node("Raft") as TileMapLayer
	var err := ""
	await _wait_seconds(CRACK_EVERY * 4 + 0.1)
	var cracked := raft.get_used_cells_by_id(LAKE_SOURCE, CRACKED_PLANK)
	if cracked.size() != 4 or _whole_planks(raft) != RAFT_RECT.get_area() - 4:
		err = "a plank should crack every 0.25 s: %d cracked in the first 1.1 s" % cracked.size()
	elif cracked.any(func(cell: Vector2i) -> bool: return _ring(cell) != 0):
		err = "the planks at the edge should crack first: %s" % [cracked]
	elif not (minigame.get_node("CrackSound") as AudioStreamPlayer).playing:
		err = "a plank should crack with a sound"
	else:
		# 34 planks in the outer ring: all of it goes before the next.
		await _wait_seconds(CRACK_EVERY * 30)
		var gone := _changed_by_ring(raft)
		await _wait_seconds(CRACK_EVERY)
		var next := _changed_by_ring(raft)
		if gone != [34, 0, 0] or next != [34, 1, 0]:
			err = "the whole outer ring should crack before the ring inside it: %s, then %s" % [gone, next]
		else:
			# 26 in the next ring, the last sunk 1.6 s after it cracks.
			await _wait_seconds(CRACK_EVERY * 26 + CRACKED_TIME + SINKING_TIME)
			if _whole_planks(raft) != 24 or raft.get_used_cells_by_id(LAKE_SOURCE, SUNK_PLANK).size() != 60:
				err = "two rings should sink and the middle 8 by 3 planks stay: %d whole" % _whole_planks(raft)
	_close(minigame)
	return err


func test_s23_a_cracked_plank_sinks_then_holds_nobody() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(LAST_ONE)
	if minigame == null:
		return "Last One Standing should start"
	var raft := minigame.get_node("Raft") as TileMapLayer
	var err := ""
	if not await _wait_for(func() -> bool: return raft.get_used_cells_by_id(LAKE_SOURCE, CRACKED_PLANK).size() > 0, CRACK_EVERY + 0.1):
		_close(minigame)
		return "a plank should crack"
	var cell := raft.get_used_cells_by_id(LAKE_SOURCE, CRACKED_PLANK)[0]
	var middle := raft.map_to_local(cell)
	var states: Array[Vector2i] = []
	var holds: Array[bool] = []
	for wait: float in [0.0, CRACKED_TIME - 0.1, 0.2, SINKING_TIME]:
		await _wait_seconds(wait)
		states.append(raft.get_cell_atlas_coords(cell))
		holds.append(bool(minigame.call(&"holds", middle)))
	if states != [CRACKED_PLANK, CRACKED_PLANK, SINKING_PLANK, SUNK_PLANK]:
		err = "a cracked plank should hold 1.2 s, then sink for 0.4 s: %s" % [states]
	elif holds != [true, true, true, false]:
		err = "a plank should hold a guest until it has sunk: %s" % [holds]
	elif minigame.call(&"holds", Vector2(40, 112)):
		err = "the water round the raft should hold nobody"
	_close(minigame)
	return err


func test_s23_a_pause_holds_the_planks() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(LAST_ONE)
	if minigame == null:
		return "Last One Standing should start"
	var raft := minigame.get_node("Raft") as TileMapLayer
	await _wait_seconds(CRACK_EVERY + 0.05)
	get_tree().paused = true
	var changed := RAFT_RECT.get_area() - _whole_planks(raft)
	await _wait_seconds(CRACKED_TIME + SINKING_TIME + 0.2)
	var sunk := raft.get_used_cells_by_id(LAKE_SOURCE, SUNK_PLANK).size()
	var later := RAFT_RECT.get_area() - _whole_planks(raft)
	get_tree().paused = false
	var err := ""
	if changed != 1 or later != 1 or sunk != 0:
		err = "while the game is paused, no plank should crack or sink: %d, then %d changed and %d sunk" % [changed, later, sunk]
	_close(minigame)
	return err


func test_s23_the_same_seed_cracks_the_same_planks() -> Variant:
	var first := await _cracks_with_seed(77)
	var again := await _cracks_with_seed(77)
	var other := await _cracks_with_seed(78)
	if first.size() != 6:
		return "six planks should crack in the first 1.6 s, not %d" % first.size()
	if again != first:
		return "the same seed should crack the same planks in the same order: %s, then %s" % [first, again]
	if other == first:
		return "another seed should crack other planks"
	return ""


func test_s23_a_guest_in_the_water_is_out_and_the_others_score() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(LAST_ONE)
	if minigame == null:
		return "Last One Standing should start"
	(minigame.get_node("CrackTimer") as Timer).stop()
	var first := minigame.get_node("Guests/Guest1")
	var third := minigame.get_node("Guests/Guest3")
	# Left of the raft: water.
	_put(minigame, 0, Vector2(40, 112))
	await _wait_physics(2)
	var after_first: Array = (minigame.get(&"scores") as Array).duplicate()
	# A sunk plank under the third guest's feet holds it no more.
	(minigame.get_node("Raft") as TileMapLayer).set_cell(Vector2i(11, 7), LAKE_SOURCE, SUNK_PLANK)
	await _wait_physics(2)
	var err := ""
	if not first.get(&"in_water"):
		err = "a guest whose feet are over water should fall in"
	elif after_first != [0, 1, 1, 1]:
		err = "each guest still standing should score a point when one falls in: %s" % [after_first]
	elif not third.get(&"in_water") or minigame.get(&"scores") != [0, 2, 1, 2]:
		err = "a guest on a sunk plank should fall in too: %s" % [minigame.get(&"scores")]
	elif not minigame.get(&"playing"):
		err = "with two guests standing, it should play on"
	else:
		await _wait_seconds(GUEST_FALL_TIME + 0.1)
		if (first as CanvasItem).visible or (minigame.get(&"scores") as Array)[0] != 0:
			err = "a guest who fell in should be out: under the water, scoring no more"
	_close(minigame)
	return err


func test_s23_guests_who_fall_together_share_a_place() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(LAST_ONE)
	if minigame == null:
		return "Last One Standing should start"
	(minigame.get_node("CrackTimer") as Timer).stop()
	_put(minigame, 0, Vector2(40, 100))
	_put(minigame, 1, Vector2(40, 130))
	await _wait_physics(2)
	var together: Array = (minigame.get(&"scores") as Array).duplicate()
	# Right of the raft: the third goes in, and one is left.
	_put(minigame, 2, Vector2(285, 112))
	await _wait_physics(2)
	var err := ""
	if together != [0, 0, 2, 2]:
		err = "two guests falling on the same step should score the same, and the others 2 each: %s" % [together]
	elif minigame.get(&"playing"):
		err = "when one guest is left standing, the minigame should end"
	elif minigame.get(&"scores") != [0, 0, 2, 3] or minigame.get(&"places") != [3, 3, 2, 1]:
		err = "the last one standing should be first, and the two who fell together share third: %s, %s" % [minigame.get(&"scores"), minigame.get(&"places")]
	_close(minigame)
	return err


func test_s23_if_all_fall_at_once_they_tie() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(LAST_ONE)
	if minigame == null:
		return "Last One Standing should start"
	for n in 4:
		_put(minigame, n, Vector2(40 if n < 3 else 285, 70 + 30 * n))
	await _wait_physics(2)
	var raft := minigame.get_node("Raft") as TileMapLayer
	var whole := _whole_planks(raft)
	await _wait_seconds(CRACK_EVERY * 3)
	var err := ""
	if minigame.get(&"playing") or minigame.get(&"places") != [1, 1, 1, 1]:
		err = "when everyone falls in on the same step, it should end in a tie: %s" % [minigame.get(&"places")]
	elif _whole_planks(raft) != whole:
		err = "once the minigame has ended, no more planks should crack"
	_close(minigame)
	return err


func test_s23_a_shove_puts_a_guest_in() -> Variant:
	_party().call(&"join", KEYBOARD)
	_party().call(&"start")
	var minigame := await _open_scene(LAST_ONE)
	await _tap_key(KEY_F)
	if not await _wait_for(func() -> bool: return minigame.get(&"playing"), READY_PAUSE + GO_AFTER + 0.5):
		_close(minigame)
		return "Last One Standing should start"
	(minigame.get_node("CrackTimer") as Timer).stop()
	# P2's guest at the raft's bottom edge, P1's above it, facing it.
	_put(minigame, 1, Vector2(160, 150))
	_put(minigame, 0, Vector2(160, 120))
	minigame.get_node("Guests/Guest1").set(&"facing", "down")
	await _wait_physics(1)
	await _tap_key(KEY_F)
	await _wait_seconds(HIT_TIME + 0.2)
	var err := ""
	if not minigame.get_node("Guests/Guest2").get(&"in_water") or minigame.get_node("Guests/Guest1").get(&"in_water"):
		err = "a shove should knock P2's guest off the raft into the water, and P1's should stay on"
	elif minigame.get(&"scores") != [1, 0, 1, 1]:
		err = "the shover and the others should score a point: %s" % [minigame.get(&"scores")]
	await _let_go()
	_close(minigame)
	return err


# Step 24 ---------------------------------------------------------------------

const PLAYER_INPUT_SCRIPT := "res://scripts/player_input.gd"
const EASY := 0
const NORMAL := 1
## A CPU's walking speed at each level: the stick pushed 0.7 and all the way.
const CPU_SPEED: Array[float] = [56.0, 80.0]
const RAFT_MIDDLE := Vector2(160, 104)
const RAFT_SPOTS: Array[Vector2] = [Vector2(-20, -8), Vector2(-20, 8), Vector2(20, -8), Vector2(20, 8)]
const CPU_BUTTON := "PauseMenu/Dim/Panel/Menu/CpuLevel"
const MINIGAMES: Array[String] = [KING_OF_THE_HILL, COIN_GRAB, LAST_ONE]


func test_s24_a_cpu_works_its_guests_input_as_hands_would() -> Variant:
	var input := (load(PLAYER_INPUT_SCRIPT) as GDScript).new() as Node
	get_tree().root.add_child(input)
	input.set(&"device", NOBODY)
	input.set(&"steer", Vector2(3, 4))
	var way: Vector2 = input.call(&"get_vector", &"move_left", &"move_right", &"move_up", &"move_down")
	input.call(&"press", &"action")
	var pressed: bool = input.call(&"is_action_just_pressed", &"action")
	await _wait_physics(2)
	var later: bool = input.call(&"is_action_just_pressed", &"action")
	input.set(&"steer", Vector2.ZERO)
	_key(KEY_D, true)
	await _wait_frames(3)
	var keyed: Vector2 = input.call(&"get_vector", &"move_left", &"move_right", &"move_up", &"move_down")
	await _let_go()
	input.set(&"steer", Vector2.LEFT)
	input.set(&"device", KEYBOARD)
	var handed: Vector2 = input.get(&"steer")
	input.free()
	if not way.is_equal_approx(Vector2(0.6, 0.8)):
		return "a CPU's steer should be its player's stick, at most 1 long: %s" % way
	if not pressed or later:
		return "a CPU's press() should be Action just pressed, for one physics step"
	if keyed != Vector2.ZERO:
		return "a key should not move a player with no device: %s" % keyed
	if handed != Vector2.ZERO:
		return "a new device should let go of the CPU's stick"
	return ""


func test_s24_the_party_keeps_how_well_its_cpus_play() -> Variant:
	var first: int = _party().call(&"cpu_level")
	_party().call(&"set_cpu_level", EASY)
	var saves := _saves()
	var saved: Error = saves.call(&"save_run")
	saves.call(&"new_run", 2)
	var fresh: int = _party().call(&"cpu_level")
	var loaded: bool = saves.call(&"load_run", 1)
	var after: int = _party().call(&"cpu_level")
	if first != NORMAL or fresh != NORMAL:
		return "a new party's CPUs should play at Normal"
	if saved != OK or not loaded or after != EASY:
		return "a saved party should keep its CPUs' level: %d" % after
	return ""


func test_s24_each_seat_has_a_brain_that_waits_for_go() -> Variant:
	for path in MINIGAMES:
		_party().call(&"free_all_seats")
		_party().call(&"start")
		var minigame := await _open_scene(path, true)
		var err := ""
		for n in 4:
			var brain := minigame.get_node_or_null("Brain%d" % (n + 1))
			if brain == null or brain.get(&"guest") != minigame.get_node("Guests/Guest%d" % (n + 1)) or brain.get(&"seat") != n:
				err = "%s should give seat %d a brain, Brain%d, that plays its guest" % [path.get_file(), n + 1, n + 1]
				break
		if err == "":
			var spots := _guest_spots(minigame)
			# CPUs alone read the rules for 1.5 s: still before Go!
			await _wait_seconds(1.0)
			if minigame.get(&"playing") or _guest_spots(minigame) != spots:
				err = "in %s the CPUs should stand still until Go!" % path.get_file()
		_close(minigame)
		if err != "":
			return err
	return ""


func test_s24_the_pause_menu_sets_how_well_cpus_play() -> Variant:
	_party().call(&"join", KEYBOARD)
	_party().call(&"start")
	var minigame := await _open_scene(KING_OF_THE_HILL, true)
	var button := minigame.get_node_or_null(CPU_BUTTON) as Button
	if button == null:
		_close(minigame)
		return "the minigame should add a button, CpuLevel, to its pause menu"
	var menu := minigame.get_node("PauseMenu")
	menu.call(&"open")
	await _wait_frames(2)
	var texts: Array[String] = [button.text]
	var shown := button.is_visible_in_tree()
	var before_return := button.get_index() < menu.get_node("Dim/Panel/Menu/ReturnToTitle").get_index()
	button.pressed.emit()
	texts.append(button.text)
	var level: int = _party().call(&"cpu_level")
	button.pressed.emit()
	texts.append(button.text)
	menu.call(&"close")
	# A person in every seat: no CPU to set.
	for n in [1, 2, 3]:
		_party().call(&"hand_over", n, n - 1)
	var hidden := not button.visible
	_party().call(&"hand_over", 3, NOBODY)
	var back := button.visible
	get_tree().paused = false
	_close(minigame)
	if not shown or not before_return:
		return "with CPUs seated, the pause menu should show the CPUs' level, before Return to Title"
	if texts != ["CPUs: Normal", "CPUs: Easy", "CPUs: Normal"] or level != EASY:
		return "the button should go round the levels, Normal then Easy: %s" % [texts]
	if not hidden or not back:
		return "the button should be there only while a CPU holds a seat"
	return ""


func test_s24_a_cpu_takes_the_hill() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(KING_OF_THE_HILL, true)
	if minigame == null:
		return "King of the Hill should start"
	_only_brain(minigame, 0)
	_out_of_the_field(minigame, [1, 2, 3])
	await _wait_seconds(3.0)
	var scores: Array = (minigame.get(&"scores") as Array).duplicate()
	_close(minigame)
	if scores[0] < 1 or scores.slice(1) != [0, 0, 0]:
		return "a CPU alone should walk onto the hill and score: %s" % [scores]
	return ""


func test_s24_a_cpu_grabs_coins() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(COIN_GRAB, true)
	if minigame == null:
		return "Coin Grab should start"
	_only_brain(minigame, 0)
	_out_of_the_field(minigame, [1, 2, 3])
	await _wait_seconds(5.0)
	var scores: Array = (minigame.get(&"scores") as Array).duplicate()
	_close(minigame)
	if scores[0] < 2 or scores.slice(1) != [0, 0, 0]:
		return "a CPU alone should go after the coins and pick some up: %s" % [scores]
	return ""


func test_s24_raft_cpus_keep_to_spots_near_the_middle() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(LAST_ONE, true)
	if minigame == null:
		return "Last One Standing should start"
	(minigame.get_node("CrackTimer") as Timer).stop()
	await _wait_seconds(2.0)
	var spots := _guest_spots(minigame)
	_close(minigame)
	for n in 4:
		if spots[n].distance_to(RAFT_MIDDLE + RAFT_SPOTS[n]) > 5.0:
			return "seat %d's CPU should stand on its spot, %s, not %s" % [n + 1, RAFT_MIDDLE + RAFT_SPOTS[n], spots[n]]
	return ""


func test_s24_an_easy_cpu_moves_once_its_plank_cracks() -> Variant:
	_party().call(&"start")
	_party().call(&"set_cpu_level", EASY)
	var minigame := await _start_scene(LAST_ONE, true)
	if minigame == null:
		return "Last One Standing should start"
	(minigame.get_node("CrackTimer") as Timer).stop()
	_only_brain(minigame, 0)
	var guest := minigame.get_node("Guests/Guest1") as Node2D
	var start := guest.position
	await _wait_seconds(1.5)
	var stayed := guest.position == start
	var raft := minigame.get_node("Raft") as TileMapLayer
	raft.set_cell(raft.local_to_map(start), LAKE_SOURCE, CRACKED_PLANK)
	await _wait_seconds(2.0)
	var err := ""
	if not stayed:
		err = "an easy CPU should stay where it stands while its plank is whole"
	elif guest.position.distance_to(start) < 8.0 or not minigame.call(&"is_whole", guest.position):
		err = "an easy CPU should step off a cracked plank onto a whole one: at %s" % guest.position
	_close(minigame)
	return err


func test_s24_a_raft_cpu_shoves_only_into_the_water() -> Variant:
	_party().call(&"join", KEYBOARD)
	_party().call(&"start")
	var minigame := await _open_scene(LAST_ONE, true)
	await _tap_key(KEY_F)
	if not await _wait_for(func() -> bool: return minigame.get(&"playing"), READY_PAUSE + GO_AFTER + 0.5):
		_close(minigame)
		return "Last One Standing should start"
	(minigame.get_node("CrackTimer") as Timer).stop()
	_only_brain(minigame, 1)
	var person := minigame.get_node("Guests/Guest1")
	var knocks: Array[int] = [0]
	person.connect(&"knocked", func() -> void: knocks[0] += 1)
	var shoves: Array[int] = [0]
	minigame.get_node("Guests/Guest2").connect(&"shoved", func() -> void: shoves[0] += 1)
	# Beside the CPU's spot, in the middle: a knock would leave P1 on the raft.
	_put(minigame, 0, RAFT_MIDDLE)
	await _wait_seconds(1.5)
	var spared := knocks[0]
	# Near the bottom edge, just below the CPU, which faces away: a knock
	# down puts P1 in, so the CPU turns to face P1, then shoves.
	_put(minigame, 1, Vector2(140, 126))
	minigame.get_node("Guests/Guest2").set(&"facing", "up")
	_put(minigame, 0, Vector2(140, 140))
	minigame.get_node("Brain2").call(&"think")
	var fell := await _wait_for(func() -> bool: return person.get(&"in_water"), 2.0)
	var err := ""
	if spared != 0:
		err = "a CPU should not shove a guest the knock leaves on the raft"
	elif not fell or knocks[0] != 1:
		err = "a CPU should shove a guest beside it into the water: knocked %d times" % knocks[0]
	elif shoves[0] != 1:
		err = "a CPU should face its victim before it shoves, so one shove does it, not %d" % shoves[0]
	elif minigame.get_node("Guests/Guest2").get(&"in_water"):
		err = "the CPU who shoved should stay on the raft"
	_close(minigame)
	return err


func test_s24_easy_cpus_walk_slower() -> Variant:
	var speeds: Array[float] = []
	for level in [EASY, NORMAL]:
		_party().call(&"free_all_seats")
		_party().call(&"start")
		_party().call(&"set_cpu_level", level)
		var minigame := await _start_scene(KING_OF_THE_HILL, true)
		if minigame == null:
			return "King of the Hill should start"
		_only_brain(minigame, 0)
		_out_of_the_field(minigame, [1, 2, 3])
		var guest := minigame.get_node("Guests/Guest1") as Node2D
		var fastest := 0.0
		var from := guest.position
		for step in 60:
			await get_tree().physics_frame
			fastest = maxf(fastest, guest.position.distance_to(from) * Engine.physics_ticks_per_second)
			from = guest.position
		speeds.append(fastest)
		_close(minigame)
	for level in 2:
		if absf(speeds[level] - CPU_SPEED[level]) > 1.0:
			return "a CPU should walk at %s px/s, Easy then Normal, not %s" % [CPU_SPEED, speeds]
	return ""


func test_s24_easy_cpus_think_less_often() -> Variant:
	# A brain of the test's own, which counts how often it thinks.
	var counting := GDScript.new()
	counting.source_code = "extends \"res://scripts/brain.gd\"\n\nvar thoughts := 0\n\n\nfunc think() -> void:\n\tthoughts += 1\n"
	counting.reload()
	var thoughts: Array[int] = []
	for level in [EASY, NORMAL]:
		_party().call(&"free_all_seats")
		_party().call(&"start")
		_party().call(&"set_cpu_level", level)
		var minigame := await _start_scene(KING_OF_THE_HILL)
		if minigame == null:
			return "King of the Hill should start"
		var brain := counting.new() as Node
		brain.set(&"guest", minigame.get_node("Guests/Guest1"))
		brain.set(&"minigame", minigame)
		brain.set(&"rng", _party().call(&"rng_for", "test"))
		minigame.add_child(brain)
		await _wait_seconds(3.0)
		thoughts.append(brain.get(&"thoughts"))
		_close(minigame)
	# In 3 s, 180 physics steps: every 0.6 s is 5 times, every 0.2 s 15,
	# wherever the first thought falls.
	if thoughts != [5, 15]:
		return "an easy CPU should think every 0.6 s and a normal one every 0.2 s: %s times in 3 s" % [thoughts]
	return ""


func test_s24_a_person_who_takes_a_cpus_seat_plays_it() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(KING_OF_THE_HILL, true)
	if minigame == null:
		return "King of the Hill should start"
	_only_brain(minigame, 2)
	_out_of_the_field(minigame, [0, 1, 3])
	var guest := minigame.get_node("Guests/Guest3") as Node2D
	var start := guest.position
	await _wait_seconds(0.5)
	var walked := guest.position != start
	_party().call(&"hand_over", 2, KEYBOARD)
	await _wait_physics(2)
	var handed := guest.position
	await _wait_seconds(1.0)
	var stood := guest.position == handed
	_key(KEY_D, true)
	await _wait_seconds(0.3)
	await _let_go()
	var keyed := guest.position
	_party().call(&"hand_over", 2, NOBODY)
	await _wait_seconds(0.6)
	var back := guest.position != keyed
	_close(minigame)
	if not walked:
		return "a CPU's guest should walk once the minigame plays"
	if not stood or keyed.x < handed.x + 16.0:
		return "a person who takes the seat should move its guest, and its brain no more"
	if not back:
		return "a seat handed back to a CPU should play on"
	return ""


func test_s24_the_same_seed_plays_the_same() -> Variant:
	var runs: Array = []
	for run in 2:
		_party().call(&"free_all_seats")
		_party().call(&"start")
		_set_seed(2468)
		var minigame := await _start_scene(KING_OF_THE_HILL, true)
		if minigame == null:
			return "King of the Hill should start"
		await _wait_seconds(4.0)
		runs.append([_guest_spots(minigame), (minigame.get(&"scores") as Array).duplicate()])
		_close(minigame)
	# The physics can differ in the last decimals from one run to the next.
	for n in 4:
		if (runs[0][0][n] as Vector2).distance_to(runs[1][0][n]) > 0.1 or runs[0][1] != runs[1][1]:
			return "CPUs with the same seed should play the same: %s, then %s" % runs
	return ""


func test_s24_cpus_first_think_at_moments_of_their_own() -> Variant:
	_party().call(&"start")
	var minigame := await _open_scene(KING_OF_THE_HILL, true)
	var start := _guest_spots(minigame)
	var first: Array[int] = [-1, -1, -1, -1]
	# Through the rules card, the countdown and the first moments of play.
	for step in 270:
		await get_tree().physics_frame
		var now := _guest_spots(minigame)
		for n in 4:
			if first[n] == -1 and now[n] != start[n]:
				first[n] = step
	_close(minigame)
	if first.has(-1):
		return "every CPU should set off once the minigame plays: %s" % [first]
	if first.count(first[0]) == 4:
		return "the CPUs should not all set off on the same step"
	return ""


func test_s24_a_knocked_cpu_backs_off_the_hill() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(KING_OF_THE_HILL, true)
	if minigame == null:
		return "King of the Hill should start"
	_only_brain(minigame, 0)
	_out_of_the_field(minigame, [1, 2, 3])
	var hill := minigame.get_node("Hill") as Node2D
	var guest := minigame.get_node("Guests/Guest1") as Node2D
	var middle := hill.position + Vector2(0, -10)
	var err := ""
	if not await _wait_for(func() -> bool: return (hill.call(&"guests_on") as Array).has(guest), 2.0):
		err = "a CPU should walk onto the hill"
	else:
		guest.call(&"knock", Vector2.DOWN)
		await _wait_seconds(HIT_TIME + 0.6)
		var away := guest.position.distance_to(middle)
		var back := await _wait_for(func() -> bool: return (hill.call(&"guests_on") as Array).has(guest), 3.5)
		if away < 40.0:
			err = "a knocked CPU should stay back from the hill a moment, not %d px from its middle" % away
		elif not back:
			err = "a knocked CPU should try for the hill again after at most 3 s"
	_close(minigame)
	return err


func test_s24_a_hill_cpu_goes_after_a_rival_on_the_hill() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(KING_OF_THE_HILL, true)
	if minigame == null:
		return "King of the Hill should start"
	_only_brain(minigame, 0)
	_out_of_the_field(minigame, [2, 3])
	var hill := minigame.get_node("Hill") as Node2D
	var brain := minigame.get_node("Brain1")
	# The CPU on one side of the stage, a rival on the other, 30 px apart.
	_put(minigame, 0, hill.position + Vector2(-15, -10))
	_put(minigame, 1, hill.position + Vector2(15, -10))
	await _wait_physics(2)
	brain.call(&"think")
	var rival := minigame.get_node("Guests/Guest2") as Node2D
	var chased: bool = brain.get(&"victim") == rival and brain.get(&"goal") == rival.position
	_close(minigame)
	if not chased:
		return "a CPU on the hill should go after a rival on it"
	return ""


func test_s24_a_coin_cpus_choices() -> Variant:
	var choices: Array = []
	for level in [EASY, NORMAL]:
		_party().call(&"free_all_seats")
		_party().call(&"start")
		_party().call(&"set_cpu_level", level)
		var minigame := await _start_scene(COIN_GRAB, true)
		if minigame == null:
			return "Coin Grab should start"
		_only_brain(minigame, 0)
		_out_of_the_field(minigame, [1, 2, 3])
		var brain := minigame.get_node("Brain1")
		var spots := _record_coins(minigame)
		await _wait_for(func() -> bool: return spots.size() == 1, SPAWN_TIME + 0.1)
		# The coin is still falling.
		brain.call(&"think")
		var falling: bool = brain.get(&"goal") == spots[0]
		# A guest beside it, with coins and then with none.
		_put(minigame, 1, minigame.get_node("Guests/Guest1").get(&"position") + Vector2(12, 0))
		minigame.call(&"add_score", 1, 2)
		brain.call(&"think")
		var rich: bool = brain.get(&"victim") == minigame.get_node("Guests/Guest2")
		(minigame.get(&"scores") as Array)[1] = 0
		brain.call(&"think")
		var poor: bool = brain.get(&"victim") == null
		choices.append([falling, rich, poor])
		_close(minigame)
	if choices[0][0] or not choices[1][0]:
		return "a normal CPU should go for a falling coin, and an easy one only once it lands: %s" % [choices]
	if choices != [[false, true, true], [true, true, true]]:
		return "a coin CPU should shove a guest beside it who has coins, and nobody else: %s" % [choices]
	return ""


func test_s24_an_easy_raft_cpu_shoves_only_who_is_in_reach() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(LAST_ONE, true)
	if minigame == null:
		return "Last One Standing should start"
	(minigame.get_node("CrackTimer") as Timer).stop()
	_only_brain(minigame, 1)
	var brain := minigame.get_node("Brain2")
	var edge := minigame.get_node("Guests/Guest1")
	# Guest 1 near the bottom edge: a knock down puts it in.
	_put(minigame, 0, Vector2(140, 140))
	var victims: Array = []
	for at: Vector2 in [Vector2(140, 112), Vector2(140, 126)]:
		_put(minigame, 1, at)
		for level in [EASY, NORMAL]:
			_party().call(&"set_cpu_level", level)
			brain.call(&"think")
			victims.append(brain.get(&"victim") == edge)
	_close(minigame)
	if victims != [false, true, true, true]:
		return "28 px away only a normal CPU should go after the guest, 14 px away both: %s" % [victims]
	return ""


# Step 25: Quick Draw ---------------------------------------------------------

const QUICK_DRAW := "res://scenes/minigames/quick_draw.tscn"
const QUICK_DRAW_DATA := "res://data/minigames/quick_draw.tres"
const BELL_FRAMES := "res://assets/art/bell.tres"
const DRAW_WAIT_MIN := 1.5
const DRAW_WAIT_MAX := 4.0
const DRAW_OPEN_TIME := 1.5
const DRAW_ROUNDS := 3
## Quick Draw's phases: between rounds, waiting for the bell, and open.
const DRAW_BETWEEN := 0
const DRAW_WAITING := 1
const DRAW_OPEN := 2
## A seat's press in a round: none yet, after the bell, or too soon.
const PRESS_WAITING := 0
const PRESS_PRESSED := 1
const PRESS_TOO_SOON := 2
## A CPU's reaction after the bell, least and most, at Easy and at Normal.
const REACTION_MIN: Array[float] = [0.45, 0.25]
const REACTION_MAX: Array[float] = [0.8, 0.45]


func test_s25_quick_draw_has_its_data_and_scene() -> Variant:
	var data := load(QUICK_DRAW_DATA) as Resource
	if data == null or data.get(&"id") != "quick_draw" or data.get(&"display_name") != "Quick Draw":
		return "%s should hold Quick Draw's data, id quick_draw" % QUICK_DRAW_DATA
	if data.get(&"scene") != QUICK_DRAW or data.get(&"action") != "Press" or data.get(&"kind") != 0:
		return "Quick Draw should be a free-for-all whose action is Press, played in %s" % QUICK_DRAW
	if str(data.get(&"rules")).length() > RULES_MAX:
		return "Quick Draw's rules should fit the card: %d letters at most" % RULES_MAX
	_party().call(&"start")
	var minigame := await _open_scene(QUICK_DRAW)
	var err := ""
	var bell := minigame.get_node_or_null("Bell") as AnimatedSprite2D
	var timer := minigame.get_node_or_null("RoundTimer") as Timer
	if not minigame.has_signal(&"rang") or minigame.get(&"data") != data:
		err = "quick_draw.tscn should play its data with a script that has the signal rang"
	elif bell == null or bell.sprite_frames != load(BELL_FRAMES) or bell.animation != &"still":
		err = "the scene should have a Bell, an AnimatedSprite2D showing bell.tres's still"
	elif timer == null or not timer.one_shot or timer.process_callback != Timer.TIMER_PROCESS_PHYSICS:
		err = "the scene should have a RoundTimer, one shot, counting physics steps"
	else:
		for sound in ["BellSound", "FalseSound"]:
			var player := minigame.get_node_or_null(sound) as AudioStreamPlayer
			if player == null or player.stream == null or player.bus != &"SFX":
				err = "the scene should have %s on the SFX bus" % sound
		for guest in minigame.get_node("Guests").get_children():
			if guest.is_physics_processing():
				err = "the guests should stand still: their own physics step off"
	_close(minigame)
	return err


func test_s25_the_bell_rings_after_a_wait_from_the_seed() -> Variant:
	var waits: Array[float] = []
	for party_seed in [11, 11, 12]:
		_party().call(&"start")
		_set_seed(party_seed)
		var minigame := await _start_scene(QUICK_DRAW)
		if minigame == null:
			return "Quick Draw should start"
		var timer := minigame.get_node("RoundTimer") as Timer
		var bell := minigame.get_node("Bell") as AnimatedSprite2D
		waits.append(timer.wait_time)
		var left := timer.time_left
		var steps := [0]
		var count := func() -> void: steps[0] += 1
		get_tree().physics_frame.connect(count)
		var waiting: bool = minigame.get(&"phase") == DRAW_WAITING and bell.animation == &"still"
		var rang := await _wait_for(func() -> bool: return minigame.get(&"phase") == DRAW_OPEN, DRAW_WAIT_MAX + 0.5)
		get_tree().physics_frame.disconnect(count)
		var ringing := bell.animation == &"ring" and (minigame.get_node("BellSound") as AudioStreamPlayer).playing
		_close(minigame)
		if not waiting or not rang or not ringing:
			return "after Go! the bell should wait, still, then ring with sfx_bell"
		if absf(steps[0] / 60.0 - left) > 3 / 60.0:
			return "the bell should ring once RoundTimer's wait is over: %.2f s, not %.2f s" % [left, steps[0] / 60.0]
	for wait in waits:
		if wait < DRAW_WAIT_MIN or wait > DRAW_WAIT_MAX:
			return "the wait should be %.1f to %.1f s, not %.2f s" % [DRAW_WAIT_MIN, DRAW_WAIT_MAX, wait]
	if waits[0] != waits[1] or waits[0] == waits[2]:
		return "the same seed should wait the same, another seed another wait: %s" % [waits]
	return ""


func test_s25_presses_score_by_order_and_a_step_shared_is_a_tie() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(QUICK_DRAW)
	if minigame == null:
		return "Quick Draw should start"
	_party().call(&"hand_over", 0, KEYBOARD)
	for n in [1, 2, 3]:
		_party().call(&"hand_over", n, n - 1)
	await _wait_for(func() -> bool: return minigame.get(&"phase") == DRAW_OPEN, DRAW_WAIT_MAX + 0.5)
	_button(1, JOY_BUTTON_A, true)
	await _wait_physics(2)
	_key(KEY_F, true)
	_button(0, JOY_BUTTON_A, true)
	await _wait_physics(2)
	_button(2, JOY_BUTTON_A, true)
	await _wait_physics(2)
	await _let_go()
	# A second press from the first to press: it has scored this round.
	await _tap_button(1, JOY_BUTTON_A)
	await _wait_physics(1)
	var scores: Array = (minigame.get(&"scores") as Array).duplicate()
	var presses: Array = (minigame.get(&"presses") as Array).duplicate()
	var poses := _draw_poses(minigame)
	_close(minigame)
	if scores != [2, 2, 3, 0]:
		return "first should score 3, two on the next step 2 each, and the fourth none: %s" % [scores]
	if presses != [PRESS_PRESSED, PRESS_PRESSED, PRESS_PRESSED, PRESS_PRESSED]:
		return "every seat should have pressed: %s" % [presses]
	if poses != [&"wave_down", &"wave_down", &"cheer_down", &"wave_down"]:
		return "the first should cheer and the rest wave: %s" % [poses]
	return ""


func test_s25_a_press_before_the_bell_scores_nothing_that_round() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(QUICK_DRAW)
	if minigame == null:
		return "Quick Draw should start"
	_party().call(&"hand_over", 0, KEYBOARD)
	await _wait_physics(2)
	await _tap_key(KEY_F)
	var early: Array = [minigame.get(&"phase"), (minigame.get(&"presses") as Array)[0],
			_draw_poses(minigame)[0], (minigame.get_node("FalseSound") as AudioStreamPlayer).playing]
	await _wait_for(func() -> bool: return minigame.get(&"phase") == DRAW_OPEN, DRAW_WAIT_MAX + 0.5)
	await _tap_key(KEY_F)
	var after_bell: int = (minigame.get(&"scores") as Array)[0]
	await _wait_for(func() -> bool: return minigame.get(&"round_number") == 2 and minigame.get(&"phase") == DRAW_OPEN,
			DRAW_OPEN_TIME + 1.0 + DRAW_WAIT_MAX + 0.5)
	await _tap_key(KEY_F)
	var next_round: int = (minigame.get(&"scores") as Array)[0]
	_close(minigame)
	if early != [DRAW_WAITING, PRESS_TOO_SOON, &"slump_down", true]:
		return "a press before the bell should be too soon: a slump and sfx_false, %s" % [early]
	if after_bell != 0:
		return "a seat that pressed too soon should score nothing after the bell that round"
	if next_round != 3:
		return "the next round it should score again: %d" % next_round
	return ""


func test_s25_presses_between_rounds_count_nothing() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(QUICK_DRAW)
	if minigame == null:
		return "Quick Draw should start"
	_party().call(&"hand_over", 0, KEYBOARD)
	await _wait_for(func() -> bool: return minigame.get(&"phase") == DRAW_OPEN, DRAW_WAIT_MAX + 0.5)
	await _wait_for(func() -> bool: return minigame.get(&"phase") == DRAW_BETWEEN, DRAW_OPEN_TIME + 0.5)
	await _tap_key(KEY_F)
	var between: Array = [(minigame.get(&"scores") as Array)[0], (minigame.get(&"presses") as Array)[0]]
	var no_sound := not (minigame.get_node("FalseSound") as AudioStreamPlayer).playing
	await _wait_for(func() -> bool: return minigame.get(&"round_number") == 2, 1.5)
	var fresh: int = (minigame.get(&"presses") as Array)[0]
	_close(minigame)
	if between != [0, PRESS_WAITING] or not no_sound:
		return "a press between rounds should count for nothing: %s" % [between]
	if fresh != PRESS_WAITING:
		return "the next round should start with every seat yet to press"
	return ""


func test_s25_three_rounds_then_places_by_points() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(QUICK_DRAW, true)
	if minigame == null:
		return "Quick Draw should start"
	var rings := [0]
	minigame.connect(&"rang", func() -> void: rings[0] += 1)
	var ended := await _wait_for(func() -> bool: return not minigame.get(&"playing"),
			DRAW_ROUNDS * (DRAW_WAIT_MAX + DRAW_OPEN_TIME + 1.0) + 0.5)
	var scores: Array[int] = []
	scores.assign(minigame.get(&"scores"))
	var places: Array = minigame.get(&"places")
	# end() stops the clock; the seconds it showed stay.
	var clock_left := int(_time_left(minigame))
	var rounds: int = minigame.get(&"round_number")
	_close(minigame)
	if not ended or rings[0] != DRAW_ROUNDS or rounds != DRAW_ROUNDS:
		return "Quick Draw should ring %d rounds, then end: %d rings" % [DRAW_ROUNDS, rings[0]]
	if clock_left <= 0:
		return "it should end after its rounds, before the clock runs out"
	var total := 0
	for score in scores:
		total += score
	if total < 6 * DRAW_ROUNDS or places != (load(MINIGAME_SCRIPT) as GDScript).call(&"places_from", scores):
		return "each round's presses should score, and places come from the points: %s %s" % [scores, places]
	return ""


func test_s25_a_pause_holds_the_wait() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(QUICK_DRAW)
	if minigame == null:
		return "Quick Draw should start"
	var timer := minigame.get_node("RoundTimer") as Timer
	get_tree().paused = true
	var left := timer.time_left
	await _wait_seconds(DRAW_WAIT_MAX + 0.5)
	var held: Array = [timer.time_left, minigame.get(&"phase")]
	get_tree().paused = false
	_close(minigame)
	if held != [left, DRAW_WAITING]:
		return "a pause should hold the wait for the bell: %s left %.2f" % [held, left]
	return ""


func test_s25_a_cpu_presses_after_the_bell_quicker_at_normal() -> Variant:
	for level in [EASY, NORMAL]:
		_party().call(&"free_all_seats")
		_party().call(&"start")
		_party().call(&"set_cpu_level", level)
		var minigame := await _start_scene(QUICK_DRAW, true)
		if minigame == null:
			return "Quick Draw should start"
		_party().call(&"hand_over", 0, KEYBOARD)
		var early := [false]
		var steps := [0]
		var reacted: Array[int] = [-1, -1, -1, -1]
		var watch := func() -> void:
			var presses: Array = minigame.get(&"presses")
			if minigame.get(&"phase") == DRAW_OPEN:
				steps[0] += 1
			for n in 4:
				early[0] = early[0] or presses[n] == PRESS_TOO_SOON
				if presses[n] == PRESS_PRESSED and reacted[n] < 0:
					reacted[n] = steps[0]
		get_tree().physics_frame.connect(watch)
		await _wait_for(func() -> bool: return minigame.get(&"phase") == DRAW_OPEN, DRAW_WAIT_MAX + 0.5)
		await _wait_seconds(DRAW_OPEN_TIME - 0.1)
		get_tree().physics_frame.disconnect(watch)
		_close(minigame)
		if early[0] or reacted[0] != -1:
			return "a CPU should never press before the bell, nor for a person's seat"
		for n in [1, 2, 3]:
			var seconds := reacted[n] / 60.0
			if seconds < REACTION_MIN[level] - 2 / 60.0 or seconds > REACTION_MAX[level] + 2 / 60.0:
				return "at level %d a CPU should press %.2f to %.2f s after the bell, not %.2f s" % [
						level, REACTION_MIN[level], REACTION_MAX[level], seconds]
	return ""


func test_s25_action_stands_still_and_does_not_shove() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(QUICK_DRAW)
	if minigame == null:
		return "Quick Draw should start"
	_party().call(&"hand_over", 0, KEYBOARD)
	var guest := minigame.get_node("Guests/Guest1") as Node2D
	var shoves := [0]
	guest.connect(&"shoved", func() -> void: shoves[0] += 1)
	var at := guest.position
	_key(KEY_D, true)
	await _wait_physics(10)
	await _tap_key(KEY_F)
	await _let_go()
	var moved := guest.position != at
	_close(minigame)
	if moved or shoves[0] != 0:
		return "in Quick Draw a guest should stand still, and Action press, not shove"
	return ""


# Step 26: Balloon Pump --------------------------------------------------------

const BALLOON_PUMP := "res://scenes/minigames/balloon_pump.tscn"
const BALLOON_PUMP_DATA := "res://data/minigames/balloon_pump.tres"
const SEAT_COLOURS_SCRIPT := "res://scripts/seat_colours.gd"
## Key set B: two players on one keyboard, B on the arrows and Right Ctrl.
const KEY_SET_B := 17
const PUMPS := 40
const POP_TIME := 1.0
const PUMP_AT := Vector2(0, 14)
## The pump's frames in party_props.png, handle up and down, and when the
## handle goes down after a press.
const PUMP_UP := 2
const PUMP_DOWN := 3
const DOWN_AT := 0.14
# The frame of the guest's pump_down with its hands, and the handle, down.
const PUMP_DOWN_FRAME := 2
const HOT_POTATO := "res://scenes/minigames/hot_potato.tscn"
const HOT_POTATO_DATA := "res://data/minigames/hot_potato.tres"
## The fuse's shortest and longest burn, how much faster the fizz gets, and
## the pause from a bang to the next parcel, as hot_potato.gd has them.
const FUSE_MIN := 4.0
const FUSE_MAX := 8.0
const FIZZ_FAST := 3.0
const NEXT_TIME := 1.5
## The carry frame a guest holds standing still, as guest.gd has it.
const CARRY_STILL := 2
## How far a CPU runs from the parcel's holder at least, potato_brain.gd's
## FLEE, in pixels.
const FLEE := 40
## Cannon Cove's scene and data, and its numbers as cannon_cove.gd has
## them: the hits that win, a shot's flight and the cannon's reload in
## seconds, the blast's radius, the sight's speed and where it may go.
const CANNON_COVE := "res://scenes/minigames/cannon_cove.tscn"
const CANNON_COVE_DATA := "res://data/minigames/cannon_cove.tres"
const HITS := 4
const FLIGHT := 0.45
const RELOAD := 0.7
const BLAST := 14.0
const ARC := 40.0
const SIGHT_SPEED := 120.0
const BEACH := Rect2(16, 72, 288, 78)
## How long a beach CPU takes to react to a shot at each level, Easy and
## Normal, and how far it runs from where the shot will land, as
## cove_brain.gd has them.
const COVE_REACTION_MIN: Array[float] = [0.35, 0.25]
const COVE_REACTION_MAX: Array[float] = [0.6, 0.45]
const COVE_CLEAR := 28.0
const FRUIT_BASKET := "res://scenes/minigames/fruit_basket.tscn"
const FRUIT_BASKET_DATA := "res://data/minigames/fruit_basket.tres"
const FRUIT_SCENE := "res://scenes/fruit.tscn"
const DOLL_SCENE := "res://scenes/doll.tscn"
const BASKET := "res://assets/art/char_guest_p4_6tla_bskt_v01.tres"
const ORCHARD_SOURCE := 4
const FRUIT_FALL := 0.6
const SHAKE_COOLDOWN := 0.4
const AUTO_SHAKE := 2.0
const CATCH := 10.0
const STUN := 1.5
const FRUIT_FIELD := Rect2(16, 94, 288, 54)
## The field's bottom corners, under the HUD's lower corners: no fruit there.
const FRUIT_CORNERS: Array[Rect2] = [Rect2(0, 128, 54, 52), Rect2(266, 128, 54, 52)]
const ROTTEN_RING := Color(0.55, 0.33, 0.18)
## Fruit.Kind: an apple, and a rotten one.
const APPLE := 0
const ROTTEN := 2
## How long a CPU by the tree looks at a good fruit before it shakes, and how
## long a CPU with a basket takes to see a shake, at each level, Easy and
## Normal, and how far it keeps from rotten fruit, as fruit_brain.gd has
## them.
const LOOK_MIN: Array[float] = [0.7, 0.3]
const LOOK_MAX: Array[float] = [1.2, 0.5]
const SEE_MIN: Array[float] = [0.35, 0.25]
const SEE_MAX: Array[float] = [0.6, 0.45]
const FRUIT_CLEAR := 22.0
## A CPU's pumps in 3 s at each level, Easy and Normal: a press every 0.2
## to 0.3 s, and every 0.12 to 0.18 s.
const CPU_PUMPS_MIN: Array[int] = [9, 16]
const CPU_PUMPS_MAX: Array[int] = [15, 25]
const PAINT_THE_PLAZA := "res://scenes/minigames/paint_the_plaza.tscn"
const PAINT_THE_PLAZA_DATA := "res://data/minigames/paint_the_plaza.tres"
const PLAZA_SOURCE := 5
## The atlas column of the first paint, red, as paint_the_plaza.gd has it.
const FIRST_PAINT := 2
const PLAZA_TILES := 136
## A CPU's pull toward a rival's tile at Normal, how near another guest
## keeps it off a tile, and how far out an easy one's distances are, as
## paint_brain.gd has them.
const PAINT_RIVAL_PULL := 16.0
const PAINT_CROWD := 14.0
const PAINT_SLOPPY := 24.0
## How long a normal CPU waits after a shove before it shoves again.
const PAINT_SHOVE_REST := 2.0
const TUG_OF_WAR := "res://scenes/minigames/tug_of_war.tscn"
const TUG_OF_WAR_DATA := "res://data/minigames/tug_of_war.tres"
# Tug of War's numbers, as scripts/tug_of_war.gd has them.
const FIELD_SOURCE := 6
const TUG_BEAT := 60.0 / 126.0
const TUG_IN_TIME := 0.08
const TUG_PULL_TIME := 0.4
const TUG_WIN := 28.0
const TUG_FRONT_X: Array[float] = [120.0, 200.0]
const TUG_BACK_X: Array[float] = [96.0, 224.0]
const TUG_STAND_Y := 112.0
const TUG_ROPE_PIECES := 9
const TUG_WIN_TIME := 1.0


func test_s26_balloon_pump_has_its_data_and_scene() -> Variant:
	var data := load(BALLOON_PUMP_DATA) as Resource
	if data == null or data.get(&"id") != "balloon_pump" or data.get(&"display_name") != "Balloon Pump":
		return "%s should hold Balloon Pump's data, id balloon_pump" % BALLOON_PUMP_DATA
	if data.get(&"scene") != BALLOON_PUMP or data.get(&"action") != "Pump" or data.get(&"kind") != 0 or data.get(&"time") != 20.0:
		return "Balloon Pump should be a free-for-all of 20 s whose action is Pump, played in %s" % BALLOON_PUMP
	if str(data.get(&"rules")).length() > RULES_MAX:
		return "Balloon Pump's rules should fit the card: %d letters at most" % RULES_MAX
	_party().call(&"start")
	var minigame := await _open_scene(BALLOON_PUMP)
	var err := ""
	var colours := load(SEAT_COLOURS_SCRIPT) as GDScript
	var sound := minigame.get_node_or_null("PopSound") as AudioStreamPlayer
	var stations := minigame.get_node_or_null("Stations") as Node2D
	if sound == null or sound.stream == null or sound.bus != &"SFX":
		err = "the scene should have PopSound on the SFX bus"
	elif stations == null or not stations.y_sort_enabled:
		err = "the scene should have Stations, sorted by Y with the guests"
	else:
		for n in 4:
			var guest := minigame.get_node("Guests/Guest%d" % (n + 1)) as Node2D
			var station := stations.get_node_or_null("Station%d" % (n + 1)) as Node2D
			if station == null or station.position != guest.position + PUMP_AT:
				err = "seat %d's station should stand 14 px in front of its guest" % (n + 1)
				break
			var pump := station.get_node_or_null("Pump") as Sprite2D
			var balloon := station.get_node_or_null("Balloon") as AnimatedSprite2D
			# An AudioStreamPlayer, or from step 41 an AudioStreamPlayer2D.
			var pump_sound := station.get_node_or_null("PumpSound")
			if pump == null or pump.hframes != 6 or pump.frame != PUMP_DOWN:
				err = "each station should have a Pump from party_props.png, 6 frames across, its handle down"
			elif balloon == null or balloon.animation != &"grow" or balloon.frame != 0:
				err = "each station should have a Balloon on its grow animation's first size"
			elif balloon.material != colours.call(&"material", _party().call(&"colour", n)):
				err = "seat %d's balloon should be in the seat's colour" % (n + 1)
			elif pump_sound == null or pump_sound.get(&"bus") != &"SFX":
				err = "each station should have a PumpSound on the SFX bus"
			elif guest.is_physics_processing():
				err = "the guests should stand at their pumps: their own physics step off"
			if err != "":
				break
	_close(minigame)
	return err


func test_s26_each_press_pumps_its_own_seats_balloon() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(BALLOON_PUMP)
	if minigame == null:
		return "Balloon Pump should start"
	_party().call(&"hand_over", 0, KEYBOARD)
	_party().call(&"hand_over", 1, KEY_SET_B)
	_party().call(&"hand_over", 2, 0)
	_party().call(&"hand_over", 3, 1)
	for i in 3:
		await _tap_key(KEY_F)
	for i in 2:
		await _tap_right_ctrl()
	await _tap_button(0, JOY_BUTTON_A)
	await _wait_physics(1)
	var counted: Array = (minigame.get(&"scores") as Array).duplicate()
	# Held down: one press.
	_key(KEY_F, true)
	await _wait_physics(20)
	await _let_go()
	var held: int = (minigame.get(&"scores") as Array)[0]
	_close(minigame)
	if counted != [3, 2, 1, 0]:
		return "each press should pump its own seat's balloon only: %s, not [3, 2, 1, 0]" % [counted]
	if held != 4:
		return "a held key should pump once: %d" % held
	return ""


func test_s26_the_balloon_grows_a_size_each_quarter() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(BALLOON_PUMP)
	if minigame == null:
		return "Balloon Pump should start"
	_party().call(&"hand_over", 0, KEYBOARD)
	var station := minigame.get_node("Stations/Station1")
	var pump := station.get_node("Pump") as Sprite2D
	var balloon := station.get_node("Balloon") as AnimatedSprite2D
	var sizes: Array[int] = []
	minigame.call(&"add_score", 0, 8)
	for i in 2:
		await _tap_key(KEY_F)
		var up := pump.frame
		await _wait_seconds(DOWN_AT + 0.1)
		if up != PUMP_UP or pump.frame != PUMP_DOWN:
			_close(minigame)
			return "a press should lift the pump's handle, and push it down %.2f s later" % DOWN_AT
		sizes.append(balloon.frame)
	minigame.call(&"add_score", 0, 19)
	await _tap_key(KEY_F)
	await _wait_seconds(DOWN_AT + 0.1)
	sizes.append(balloon.frame)
	var pose: StringName = minigame.get_node("Guests/Guest1/Doll/Body").get(&"animation")
	var sound: bool = station.get_node("PumpSound").get(&"playing")
	_close(minigame)
	if sizes != [0, 1, 3]:
		return "the balloon should grow a size every 10 pumps: after 9, 10 and 30 it showed %s" % [sizes]
	if pose != &"pump_down" or not sound:
		return "each pump should play the guest's pump_down and sfx_pump"
	return ""


func test_s26_quick_presses_keep_the_pump_going() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(BALLOON_PUMP)
	if minigame == null:
		return "Balloon Pump should start"
	_party().call(&"hand_over", 0, KEYBOARD)
	var station := minigame.get_node("Stations/Station1")
	var pump := station.get_node("Pump") as Sprite2D
	var balloon := station.get_node("Balloon") as AnimatedSprite2D
	var body := minigame.get_node("Guests/Guest1/Doll/Body") as AnimatedSprite2D
	minigame.call(&"add_score", 0, 4)
	var sizes: Array[int] = []
	var strokes := 0
	var apart := 0
	var down := true
	# About ten presses a second, each long before a stroke is over.
	for i in 16:
		await _tap_key(KEY_F)
		if (minigame.get(&"scores") as Array)[0] % 10 == 0:
			sizes.append(balloon.frame)
		var gap := get_tree().create_timer(0.03)
		while gap.time_left > 0.0:
			if pump.frame == PUMP_DOWN and not down:
				strokes += 1
			down = pump.frame == PUMP_DOWN
			if down != (body.frame == PUMP_DOWN_FRAME):
				apart += 1
			await get_tree().process_frame
	# The last stroke goes down after the last press.
	await _wait_seconds(DOWN_AT)
	if pump.frame == PUMP_DOWN and not down:
		strokes += 1
	_close(minigame)
	if sizes != [1, 2]:
		return "pressing ten times a second, the balloon should still grow at 10 and 20 pumps: %s" % [sizes]
	if strokes != 6:
		return "16 presses 0.1 s apart should give 6 strokes, each 0.26 s long, the next at the next press: not %d" % strokes
	if apart > 0:
		return "the pump's handle and the guest's hands should go up and down together"
	return ""


func test_s26_a_pose_plays_from_its_first_frame() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(BALLOON_PUMP)
	if minigame == null:
		return "Balloon Pump should start"
	var guest := minigame.get_node("Guests/Guest1")
	guest.call(&"pose", &"pump_down")
	await _wait_seconds(0.1)
	var before := (guest.get_node("Doll/Body") as AnimatedSprite2D).frame
	guest.call(&"pose", &"pump_down")
	var frames: Array[int] = []
	for layer: AnimatedSprite2D in guest.get_node("Doll").get_children():
		if layer.sprite_frames != null:
			frames.append(layer.frame)
	_close(minigame)
	if before != 1 or frames.max() != 0:
		return "pose() should play its animation from the first frame on every layer, even if it is playing: %d, then %s" % [before, frames]
	return ""


func test_s26_the_first_to_fill_pops_and_wins() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(BALLOON_PUMP)
	if minigame == null:
		return "Balloon Pump should start"
	_party().call(&"hand_over", 0, KEYBOARD)
	minigame.call(&"add_score", 0, PUMPS - 2)
	minigame.call(&"add_score", 1, 20)
	await _tap_key(KEY_F)
	if minigame.get(&"popped"):
		_close(minigame)
		return "%d pumps should not pop a balloon yet" % (PUMPS - 1)
	await _tap_key(KEY_F)
	var balloon := minigame.get_node("Stations/Station1/Balloon") as AnimatedSprite2D
	var popped: Array = [minigame.get(&"popped"), balloon.animation, minigame.get(&"playing"),
			(minigame.get_node("PopSound") as AudioStreamPlayer).playing]
	var poses := _draw_poses(minigame)
	await _tap_key(KEY_F)
	var after: int = (minigame.get(&"scores") as Array)[0]
	var ended := await _wait_for(func() -> bool: return not minigame.get(&"playing"), POP_TIME + 0.3)
	var places: Array = minigame.get(&"places")
	_close(minigame)
	if popped != [true, &"pop", true, true]:
		return "the 40th pump should pop the balloon with sfx_pop, and the pop show before the end: %s" % [popped]
	if poses != [&"cheer_down", &"slump_down", &"slump_down", &"slump_down"]:
		return "the winner should cheer and the rest slump: %s" % [poses]
	if after != PUMPS:
		return "presses after the pop should count for nothing"
	if not ended or places != [1, 2, 3, 3]:
		return "%.1f s after the pop it should end, first the popper, the rest by pumps: %s" % [POP_TIME, places]
	return ""


func test_s26_balloons_that_fill_on_one_step_tie() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(BALLOON_PUMP)
	if minigame == null:
		return "Balloon Pump should start"
	_party().call(&"hand_over", 0, KEYBOARD)
	_party().call(&"hand_over", 1, 0)
	minigame.call(&"add_score", 0, PUMPS - 1)
	minigame.call(&"add_score", 1, PUMPS - 1)
	_key(KEY_F, true)
	_button(0, JOY_BUTTON_A, true)
	await _wait_physics(2)
	await _let_go()
	await _wait_for(func() -> bool: return not minigame.get(&"playing"), POP_TIME + 0.3)
	var places: Array = minigame.get(&"places")
	var poses := _draw_poses(minigame)
	_close(minigame)
	if places != [1, 1, 3, 3] or poses.slice(0, 2) != [&"cheer_down", &"cheer_down"]:
		return "two balloons filled on one step should both pop and share first place: %s" % [places]
	return ""


func test_s26_cpus_pump_at_their_level() -> Variant:
	for level in [EASY, NORMAL]:
		_party().call(&"free_all_seats")
		_party().call(&"start")
		_party().call(&"set_cpu_level", level)
		var minigame := await _start_scene(BALLOON_PUMP, true)
		if minigame == null:
			return "Balloon Pump should start"
		_party().call(&"hand_over", 0, KEYBOARD)
		await _wait_seconds(3.0)
		var scores: Array = (minigame.get(&"scores") as Array).duplicate()
		_close(minigame)
		if scores[0] != 0:
			return "a CPU should never pump for a person's seat"
		for n in [1, 2, 3]:
			if scores[n] < CPU_PUMPS_MIN[level] or scores[n] > CPU_PUMPS_MAX[level]:
				return "at level %d a CPU should pump %d to %d times in 3 s, not %d" % [
						level, CPU_PUMPS_MIN[level], CPU_PUMPS_MAX[level], scores[n]]
	return ""


func test_s26_a_quick_person_beats_normal_cpus() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(BALLOON_PUMP, true)
	if minigame == null:
		return "Balloon Pump should start"
	_party().call(&"hand_over", 0, KEYBOARD)
	# About 15 presses a second, four frames each.
	for i in PUMPS:
		await _tap_key(KEY_F)
	await _wait_for(func() -> bool: return not minigame.get(&"playing"), POP_TIME + 0.3)
	var places: Array = minigame.get(&"places")
	_close(minigame)
	if places.is_empty() or places[0] != 1 or places.count(1) != 1:
		return "pressing 15 times a second should pop first, before the CPUs: %s" % [places]
	return ""


func test_s26_action_pumps_and_does_not_walk_or_shove() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(BALLOON_PUMP)
	if minigame == null:
		return "Balloon Pump should start"
	_party().call(&"hand_over", 0, KEYBOARD)
	var guest := minigame.get_node("Guests/Guest1") as Node2D
	var shoves := [0]
	guest.connect(&"shoved", func() -> void: shoves[0] += 1)
	var at := guest.position
	_key(KEY_D, true)
	await _wait_physics(10)
	await _tap_key(KEY_F)
	await _let_go()
	var moved := guest.position != at
	var pumped: int = (minigame.get(&"scores") as Array)[0]
	_close(minigame)
	if moved or shoves[0] != 0 or pumped != 1:
		return "in Balloon Pump a guest should stand at its pump, and Action pump, not shove"
	return ""


# Helpers ---------------------------------------------------------------------

# Puts the seats' guests in a column left of where coins fall and land, so
# no coin reaches them.
func test_s27_hot_potato_has_its_data_and_scene() -> Variant:
	var data := load(HOT_POTATO_DATA) as Resource
	if data == null or data.get(&"id") != "hot_potato" or data.get(&"display_name") != "Hot Potato":
		return "%s should hold Hot Potato's data, id hot_potato" % HOT_POTATO_DATA
	if data.get(&"scene") != HOT_POTATO or data.get(&"action") != "Shove" or data.get(&"kind") != 0 or data.get(&"time") != 40.0:
		return "Hot Potato should be a free-for-all of 40 s whose action is Shove, played in %s" % HOT_POTATO
	if str(data.get(&"rules")).length() > RULES_MAX:
		return "Hot Potato's rules should fit the card: %d letters at most" % RULES_MAX
	_party().call(&"start")
	var minigame := await _open_scene(HOT_POTATO)
	var parcel := minigame.get_node_or_null("Parcel") as AnimatedSprite2D
	var bang := minigame.get_node_or_null("Bang") as AnimatedSprite2D
	var fuse := minigame.get_node_or_null("FuseTimer") as Timer
	var err := ""
	if parcel == null or parcel.sprite_frames == null or not parcel.sprite_frames.has_animation(&"fizz") or parcel.visible:
		err = "the scene should have a Parcel with parcel.tres's fizz, hidden until Go!"
	elif bang == null or bang.sprite_frames == null or not bang.sprite_frames.has_animation(&"bang") or bang.visible:
		err = "the scene should have a Bang with party_effects.tres's bang, hidden"
	elif fuse == null or not fuse.one_shot or fuse.process_callback != Timer.TIMER_PROCESS_PHYSICS or fuse.autostart:
		err = "the scene should have FuseTimer, a one-shot Timer counting physics steps"
	else:
		for sound in ["FizzSound", "BangSound"]:
			var player := minigame.get_node_or_null(sound) as AudioStreamPlayer
			if player == null or player.stream == null or player.bus != &"SFX":
				err = "the scene should have %s on the SFX bus" % sound
	_close(minigame)
	return err


func test_s27_the_seed_picks_the_first_holder_and_the_fuse() -> Variant:
	var draws: Array = []
	for party_seed in [77, 77, 78, 79, 80, 81, 82, 83]:
		_party().call(&"start")
		_set_seed(party_seed)
		var minigame := await _start_scene(HOT_POTATO)
		if minigame == null:
			return "Hot Potato should start"
		draws.append([minigame.get(&"holder"), snappedf((minigame.get_node("FuseTimer") as Timer).wait_time, 0.001)])
		_close(minigame)
	if draws[0] != draws[1]:
		return "the same seed should give the same first holder and fuse: %s" % [draws]
	var holders := {}
	for draw: Array in draws:
		holders[draw[0]] = true
		if draw[1] < FUSE_MIN or draw[1] > FUSE_MAX:
			return "a fuse should burn %.0f to %.0f s, not %.2f" % [FUSE_MIN, FUSE_MAX, draw[1]]
	if holders.size() < 3:
		return "over seven seeds, the parcel should go first to different seats: %s" % [draws]
	return ""


func test_s27_the_holder_carries_the_parcel() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(HOT_POTATO)
	if minigame == null:
		return "Hot Potato should start"
	_party().call(&"hand_over", 0, KEYBOARD)
	minigame.call(&"give", 0)
	var guest := minigame.get_node("Guests/Guest1") as Node2D
	var body := guest.get_node("Doll/Body") as AnimatedSprite2D
	var parcel := minigame.get_node("Parcel") as AnimatedSprite2D
	var carrying: Array = [parcel.visible]
	for n in 4:
		carrying.append(minigame.get_node("Guests/Guest%d" % (n + 1)).get(&"carrying"))
	_key(KEY_D, true)
	await _wait_seconds(0.3)
	var walking := [body.animation, body.is_playing(), parcel.position - guest.position]
	await _let_go()
	await _wait_physics(2)
	var standing := [body.animation, body.frame, body.is_playing()]
	guest.set(&"facing", "up")
	await _wait_physics(2)
	var behind := parcel.position - guest.position
	_close(minigame)
	if carrying != [true, true, false, false, false]:
		return "the parcel should show, and only the holder carry it: %s" % [carrying]
	if walking != [&"carry_right", true, Vector2(8, 1)]:
		return "walking right, the holder should play carry_right with the parcel at its hands, (8, 1) on: %s" % [walking]
	if standing != [&"carry_right", CARRY_STILL, false]:
		return "standing, the holder should hold carry_right's frame %d: %s" % [CARRY_STILL, standing]
	if behind != Vector2(0, -1):
		return "facing up, the parcel should be just behind the holder, (0, -1): %s" % behind
	return ""


func test_s27_a_shove_from_the_holder_hands_it_on() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(HOT_POTATO)
	if minigame == null:
		return "Hot Potato should start"
	_party().call(&"hand_over", 0, KEYBOARD)
	minigame.call(&"give", 0)
	_put(minigame, 0, Vector2(146, 120))
	_put(minigame, 1, Vector2(160, 120))
	minigame.get_node("Guests/Guest1").set(&"facing", "right")
	await _wait_physics(1)
	await _tap_key(KEY_F)
	await _wait_physics(2)
	var holder: int = minigame.get(&"holder")
	var carrying := [minigame.get_node("Guests/Guest1").get(&"carrying"), minigame.get_node("Guests/Guest2").get(&"carrying")]
	_close(minigame)
	if holder != 1 or carrying != [false, true]:
		return "the holder's shove should hand the parcel to the guest it knocks: holder %d, carrying %s" % [holder, carrying]
	return ""


func test_s27_other_shoves_leave_the_parcel_where_it_is() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(HOT_POTATO)
	if minigame == null:
		return "Hot Potato should start"
	_party().call(&"hand_over", 0, KEYBOARD)
	# P2's guest holds the parcel, away from P1's shove at P3's guest.
	minigame.call(&"give", 1)
	_put(minigame, 1, Vector2(100, 80))
	_put(minigame, 3, Vector2(220, 80))
	_put(minigame, 0, Vector2(146, 120))
	_put(minigame, 2, Vector2(160, 120))
	minigame.get_node("Guests/Guest1").set(&"facing", "right")
	var knocked := [false]
	minigame.get_node("Guests/Guest3").connect(&"knocked", func() -> void: knocked[0] = true)
	await _wait_physics(1)
	await _tap_key(KEY_F)
	await _wait_physics(2)
	var holder: int = minigame.get(&"holder")
	_close(minigame)
	if not knocked[0]:
		return "P1's shove should knock P3's guest"
	if holder != 1:
		return "a shove from a guest without the parcel should leave it with P2's guest, not move it to %d" % holder
	return ""


func test_s27_the_fizz_speeds_up_as_the_fuse_burns() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(HOT_POTATO)
	if minigame == null:
		return "Hot Potato should start"
	var parcel := minigame.get_node("Parcel") as AnimatedSprite2D
	var fuse := minigame.get_node("FuseTimer") as Timer
	var fizz := minigame.get_node("FizzSound") as AudioStreamPlayer
	await _wait_physics(1)
	var first := parcel.speed_scale
	var half := [0.0]
	# Each time round, after the minigame's own handler: the fizz just begun.
	var fizzes := [0, 0]
	parcel.animation_looped.connect(func() -> void:
		fizzes[0] += 1
		if fizz.playing and fizz.get_playback_position() < 0.05:
			fizzes[1] += 1)
	await _wait_for(func() -> bool:
		if half[0] == 0.0 and fuse.time_left <= fuse.wait_time / 2.0:
			half[0] = parcel.speed_scale
		return fuse.time_left < 0.05, FUSE_MAX + 0.5)
	var last := parcel.speed_scale
	_close(minigame)
	if absf(first - 1.0) > 0.02 or absf(half[0] - (1.0 + FIZZ_FAST) / 2.0) > 0.05 or absf(last - FIZZ_FAST) > 0.05:
		return "the fizz should speed up from 1 to %.0f as the fuse burns: %.2f, %.2f at half, %.2f" % [FIZZ_FAST, first, half[0], last]
	if fizzes[0] < 8 or fizzes[1] != fizzes[0]:
		return "sfx_fizz should start each time round the fizz: %d of %d times" % [fizzes[1], fizzes[0]]
	return ""


func test_s27_the_parcel_bangs_and_its_holder_is_out() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(HOT_POTATO)
	if minigame == null:
		return "Hot Potato should start"
	_party().call(&"hand_over", 0, KEYBOARD)
	minigame.call(&"give", 0)
	var guest := minigame.get_node("Guests/Guest1") as CharacterBody2D
	var fuse := minigame.get_node("FuseTimer") as Timer
	await _wait_for(func() -> bool: return fuse.is_stopped(), FUSE_MAX + 0.5)
	var banged_at := Engine.get_physics_frames()
	await _wait_physics(1)
	var after := [minigame.get(&"holder"), minigame.get(&"in_play"), (minigame.get(&"scores") as Array).duplicate(),
			(minigame.get_node("Bang") as CanvasItem).visible, (minigame.get_node("BangSound") as AudioStreamPlayer).playing,
			(minigame.get_node("Parcel") as CanvasItem).visible]
	var gone := [guest.visible, guest.collision_layer, guest.can_process()]
	var at := guest.position
	_key(KEY_D, true)
	await _wait_seconds(0.3)
	var moved := guest.position != at
	await _let_go()
	var next := await _wait_for(func() -> bool: return minigame.get(&"holder") != -1, NEXT_TIME + 0.3)
	var waited := (Engine.get_physics_frames() - banged_at) / 60.0
	var holder: int = minigame.get(&"holder")
	_close(minigame)
	if after != [-1, [1, 2, 3], [0, 1, 1, 1], true, true, false]:
		return "the bang should put its holder out and score each guest still in: %s" % [after]
	if gone != [false, 0, false] or moved:
		return "a guest who is out should be hidden, out of everyone's way and still: %s" % [gone]
	if not next or holder == 0 or absf(waited - NEXT_TIME) > 0.05:
		return "%.1f s after the bang, a new parcel should go to a guest still in, not %d after %.2f s" % [NEXT_TIME, holder, waited]
	return ""


func test_s27_the_last_one_in_wins() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(HOT_POTATO)
	if minigame == null:
		return "Hot Potato should start"
	# The seats in the order they go out, as each leaves in_play.
	var outs: Array[int] = []
	var ended := await _wait_for(func() -> bool:
		for n in 4:
			if not (minigame.get(&"in_play") as Array).has(n) and not outs.has(n):
				outs.append(n)
		return not minigame.get(&"playing"), 3 * (FUSE_MAX + NEXT_TIME) + 1.0)
	var places: Array = minigame.get(&"places")
	var in_play: Array = minigame.get(&"in_play")
	var time_left := int(_time_left(minigame))
	_close(minigame)
	if not ended or outs.size() != 3 or in_play.size() != 1:
		return "three bangs should leave one guest in and end it: out %s, in %s" % [outs, in_play]
	var want := [0, 0, 0, 0]
	want[in_play[0]] = 1
	for i in 3:
		want[outs[i]] = 4 - i
	if places != want:
		return "the last one in should win and the rest place by how long they lasted: %s, not %s" % [places, want]
	if time_left <= 0:
		return "three parcels should end it before its 40 s clock"
	return ""


func test_s27_cpus_run_from_a_holder_beside_them() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(HOT_POTATO, true)
	if minigame == null:
		return "Hot Potato should start"
	# P1, a person who stands still, holds the parcel in the middle of the
	# lawn, with a CPU's guest a step away on three sides.
	_party().call(&"hand_over", 0, KEYBOARD)
	minigame.call(&"give", 0)
	_put(minigame, 0, Vector2(160, 112))
	_put(minigame, 1, Vector2(176, 112))
	_put(minigame, 2, Vector2(144, 112))
	_put(minigame, 3, Vector2(160, 128))
	await _wait_seconds(1.5)
	var at := (minigame.get_node("Guests/Guest1") as Node2D).position
	var apart: Array[int] = []
	for n in range(1, 4):
		apart.append(roundi(at.distance_to((minigame.get_node("Guests/Guest%d" % (n + 1)) as Node2D).position)))
	_close(minigame)
	if apart.min() < FLEE:
		return "1.5 s after the parcel came to a guest beside them, the CPUs should be %d px from it or more: %s" % [FLEE, apart]
	return ""


func test_s27_cpus_hand_the_parcel_on_and_keep_away() -> Variant:
	_party().call(&"free_all_seats")
	_party().call(&"start")
	_set_seed(4242)
	var minigame := await _start_scene(HOT_POTATO, true)
	if minigame == null:
		return "Hot Potato should start"
	var passes := [0]
	var apart := [0.0, 0]
	for n in 4:
		minigame.get_node("Guests/Guest%d" % (n + 1)).connect(&"knocked_back", func(_other: Node) -> void: passes[0] += 1)
	var fuse := minigame.get_node("FuseTimer") as Timer
	while not fuse.is_stopped() and minigame.get(&"playing"):
		var holder: int = minigame.get(&"holder")
		if holder >= 0:
			var at := (minigame.get_node("Guests/Guest%d" % (holder + 1)) as Node2D).position
			for n: int in minigame.get(&"in_play"):
				if n != holder:
					apart[0] += at.distance_to((minigame.get_node("Guests/Guest%d" % (n + 1)) as Node2D).position)
					apart[1] += 1
		await _wait_physics(1)
	_close(minigame)
	if passes[0] < 1:
		return "a CPU holding the parcel should catch another guest and hand it on"
	if apart[1] == 0 or apart[0] / apart[1] < 40.0:
		return "CPUs without the parcel should keep away from it: %.0f px on average" % (apart[0] / maxi(apart[1], 1))
	return ""

func test_s28_cannon_cove_has_its_data_and_scene() -> Variant:
	var data := load(CANNON_COVE_DATA) as Resource
	if data == null:
		return "data/minigames/cannon_cove.tres should load"
	var got := [data.get(&"id"), data.get(&"display_name"), data.get(&"kind"), data.get(&"action"),
			data.get(&"solo_action"), data.get(&"time"), data.get(&"scene")]
	var want := ["cannon_cove", "Cannon Cove", 1, "Shove", "Fire", 30.0, CANNON_COVE]
	if got != want:
		return "Cannon Cove's data should be %s, not %s" % [want, got]
	if str(data.get(&"rules")).length() > RULES_MAX:
		return "Cannon Cove's rules should be %d letters at most" % RULES_MAX
	var minigame := (load(CANNON_COVE) as PackedScene).instantiate()
	var missing: Array[String] = []
	for path in ["Cannon", "Gunner", "Muzzle", "Sight", "Landing", "Mark", "Ball", "Impact", "ReloadTimer", "CannonSound", "BangSound"]:
		if not minigame.has_node(path):
			missing.append(path)
	var reload := minigame.get_node_or_null("ReloadTimer") as Timer
	var timer_ok := reload != null and reload.one_shot and reload.process_callback == Timer.TIMER_PROCESS_PHYSICS
	var sound := minigame.get_node_or_null("CannonSound") as AudioStreamPlayer
	var sound_ok := sound != null and sound.stream != null and sound.stream.resource_path.ends_with("sfx_cannon.wav") and sound.bus == &"SFX"
	var bang := minigame.get_node_or_null("BangSound") as AudioStreamPlayer
	var bang_ok := bang != null and bang.stream != null and bang.stream.resource_path.ends_with("sfx_bang.wav") and bang.bus == &"SFX"
	var impact := minigame.get_node_or_null("Impact") as CanvasItem
	var ball := minigame.get_node_or_null("Ball") as CanvasItem
	var over := impact != null and impact.z_index > 0 and ball != null and ball.z_index > 0
	minigame.free()
	if not missing.is_empty():
		return "Cannon Cove's scene should have %s" % [missing]
	if not timer_ok:
		return "ReloadTimer should be a one-shot Timer counting physics steps"
	if not sound_ok:
		return "CannonSound should play sfx_cannon on the SFX bus"
	if not bang_ok:
		return "BangSound should play sfx_bang on the SFX bus"
	if not over:
		return "the Ball in the air and the Impact should be drawn over the guests, with a Z Index above 0"
	return ""


func test_s28_the_leader_works_the_cannon() -> Variant:
	var party := _party()
	party.call(&"start")
	var leaders: Array = [party.call(&"leader")]
	party.call(&"add_coins", 2, 5)
	leaders.append(party.call(&"leader"))
	party.call(&"add_coins", 1, 5)
	leaders.append(party.call(&"leader"))
	party.call(&"add_trophies", 3, 1)
	leaders.append(party.call(&"leader"))
	if leaders != [0, 2, 1, 3]:
		return "the leader should have the most trophies, then coins, the first seat on a tie: %s, not [0, 2, 1, 3]" % [leaders]
	var minigame := await _open_scene(CANNON_COVE)
	var solo: int = minigame.get(&"solo")
	var gunner := minigame.get_node("Guests/Guest4") as CharacterBody2D
	var by_the_cannon := gunner.position == (minigame.get_node("Gunner") as Node2D).position
	var still := [gunner.is_physics_processing(), gunner.collision_layer]
	var action := _card_text(minigame, "Action")
	_close(minigame)
	if solo != 3:
		return "the leader, P4, should play alone, not seat %d" % solo
	if not by_the_cannon or still != [false, 0]:
		return "P4's guest should stand by the cannon, still and out of the way: %s" % [still]
	if action != "P4 Fire, the rest Shove:":
		return "the rules card should name each side's action: \"%s\"" % action
	return ""


func test_s28_the_cannons_stick_moves_the_sight() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(CANNON_COVE)
	if minigame == null:
		return "Cannon Cove should start"
	_party().call(&"hand_over", 0, KEYBOARD)
	var sight := minigame.get_node("Sight") as Node2D
	var gunner := minigame.get_node("Guests/Guest1") as Node2D
	var start := sight.position
	var gunner_at := gunner.position
	var shown := sight.visible
	_key(KEY_D, true)
	await _wait_physics(30)
	var moved := sight.position - start
	await _wait_physics(120)
	var edge := sight.position
	await _let_go()
	var gunner_moved := gunner.position != gunner_at
	_close(minigame)
	if not shown or start != BEACH.get_center():
		return "the sight should show in the middle of the beach at Go!: %s" % [start]
	if absf(moved.x - SIGHT_SPEED * 0.5) > 4.5 or moved.y != 0.0:
		return "half a second of D should move the sight %d px right, not %s" % [SIGHT_SPEED * 0.5, moved]
	if edge.x != BEACH.end.x:
		return "the sight should stop at the beach's edge, x %d, not %s" % [BEACH.end.x, edge]
	if gunner_moved:
		return "the cannon's guest should stay by the cannon while its stick moves the sight"
	return ""


func test_s28_action_fires_once_the_cannon_is_loaded() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(CANNON_COVE)
	if minigame == null:
		return "Cannon Cove should start"
	_party().call(&"hand_over", 0, KEYBOARD)
	var shots: Array[Vector2] = []
	minigame.connect(&"fired", func(at: Vector2) -> void: shots.append(at))
	var sight_at := (minigame.get_node("Sight") as Node2D).position
	await _tap_key(KEY_F)
	var landing := minigame.get_node("Landing") as Node2D
	var first := [shots.size(), minigame.get(&"in_flight"), landing.visible, landing.position,
			(minigame.get_node("Mark") as CanvasItem).visible, (minigame.get_node("CannonSound") as AudioStreamPlayer).playing]
	await _tap_key(KEY_F)
	var while_loading := shots.size()
	await _wait_seconds(RELOAD)
	await _tap_key(KEY_F)
	var loaded := shots.size()
	_close(minigame)
	if first != [1, true, true, sight_at, true, true]:
		return "Action should fire at the sight with sfx_cannon, a ring and the shadow where it lands: %s" % [first]
	if while_loading != 1:
		return "a press while the cannon loads should not fire"
	if loaded != 2:
		return "%.1f s after a shot the cannon should fire again" % RELOAD
	return ""


func test_s28_a_shot_knocks_back_guests_in_its_blast() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(CANNON_COVE)
	if minigame == null:
		return "Cannon Cove should start"
	_party().call(&"hand_over", 0, KEYBOARD)
	var target := (minigame.get_node("Sight") as Node2D).position
	_put(minigame, 1, target + Vector2(BLAST - 1.0, 0))
	_put(minigame, 2, target + Vector2(0, BLAST + 2.0))
	_put(minigame, 3, target + Vector2(-60, 0))
	var knocked: Array[int] = []
	for n in [1, 2, 3]:
		minigame.get_node("Guests/Guest%d" % (n + 1)).connect(&"knocked", func() -> void: knocked.append(n))
	var fired_at := [0]
	minigame.connect(&"fired", func(_at: Vector2) -> void: fired_at[0] = Engine.get_physics_frames())
	var ball := minigame.get_node("Ball") as Sprite2D
	var rest := ball.offset.y
	_key(KEY_F, true)
	var highest := 0.0
	while not minigame.get(&"in_flight") or fired_at[0] == 0:
		await get_tree().physics_frame
	while minigame.get(&"in_flight"):
		highest = maxf(highest, rest - ball.offset.y)
		await get_tree().physics_frame
	var flew: float = (Engine.get_physics_frames() - fired_at[0]) / 60.0
	var impact := minigame.get_node("Impact") as AnimatedSprite2D
	var landed := [impact.visible, impact.is_playing(), impact.animation, impact.position == target, (minigame.get_node("BangSound") as AudioStreamPlayer).playing]
	await _let_go()
	var p2 := (minigame.get_node("Guests/Guest2") as Node2D).position
	await _wait_seconds(0.3)
	var pushed := (minigame.get_node("Guests/Guest2") as Node2D).position.x - p2.x
	var scores: Array = minigame.get(&"scores")
	var rows := _corner_rows(minigame)
	var points := _corner_points(minigame, 0)
	_close(minigame)
	if absf(flew - FLIGHT) > 0.03:
		return "a shot should fly %.2f s, not %.2f" % [FLIGHT, flew]
	if absf(highest - ARC) > 1.0:
		return "a shot should fly in an arc %d px high at its middle, not %.1f" % [ARC, highest]
	if landed != [true, true, &"bang", true, true]:
		return "a shot should land with party_effects' bang where it lands, and sfx_bang: %s" % [landed]
	if knocked != [1]:
		return "only the guest within %d px of where it lands should be knocked, not %s" % [BLAST, knocked]
	if pushed <= 0.0:
		return "the guest hit should be knocked away from the blast"
	if scores != [1, 0, 0, 0] or points != "1":
		return "the cannon should score the hit: %s, corner %s" % [scores, points]
	if rows[1] != [true, false] or rows[2] != [true, false] or rows[3] != [true, false]:
		return "the beach's corners should show their coins, not points: %s" % [rows]
	return ""


func test_s28_four_hits_win_for_the_cannon() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(CANNON_COVE)
	if minigame == null:
		return "Cannon Cove should start"
	_party().call(&"hand_over", 0, KEYBOARD)
	var target := (minigame.get_node("Sight") as Node2D).position
	_out_of_the_field(minigame, [2, 3])
	var reload := minigame.get_node("ReloadTimer") as Timer
	for i in HITS:
		await _wait_for(func() -> bool: return reload.is_stopped(), RELOAD + 0.1)
		_put(minigame, 1, target)
		await _tap_key(KEY_F)
		await _wait_for(func() -> bool: return not minigame.get(&"in_flight"), FLIGHT + 0.2)
		if i == HITS - 2 and not minigame.get(&"playing"):
			_close(minigame)
			return "%d hits should not end it" % (HITS - 1)
	var places: Array = minigame.get(&"places")
	var playing: bool = minigame.get(&"playing")
	var time_left := int(_time_left(minigame))
	_close(minigame)
	if playing or places != [1, 2, 2, 2]:
		return "the %dth hit should end it with the cannon first and the beach second: %s" % [HITS, places]
	if _coins() != [10, 2, 2, 2]:
		return "the cannon should get 10 coins and the beach split second to fourth's 8, 2 each: %s" % [_coins()]
	if time_left <= 0:
		return "the cannon's win should end it before the clock"
	return ""


func test_s28_the_beach_wins_when_the_clock_runs_out() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(CANNON_COVE)
	if minigame == null:
		return "Cannon Cove should start"
	_party().call(&"hand_over", 0, KEYBOARD)
	_put(minigame, 1, (minigame.get_node("Sight") as Node2D).position)
	_out_of_the_field(minigame, [2, 3])
	await _tap_key(KEY_F)
	await _wait_for(func() -> bool: return not minigame.get(&"in_flight"), FLIGHT + 0.2)
	(minigame.get_node("Clock") as Timer).start(0.2)
	await _wait_for(func() -> bool: return not minigame.get(&"playing"), 0.5)
	var places: Array = minigame.get(&"places")
	var scores: Array = minigame.get(&"scores")
	_close(minigame)
	if scores[0] != 1 or places != [4, 1, 1, 1]:
		return "with %d hit of %d, the clock should give the beach first place and the cannon fourth: %s" % [scores[0], HITS, places]
	if _coins() != [0, 6, 6, 6]:
		return "the beach should split first to third's 18 coins, 6 each, and the cannon get none: %s" % [_coins()]
	return ""


func test_s28_a_side_splits_its_coins() -> Variant:
	var script := load(MINIGAME_SCRIPT) as GDScript
	var cases: Array[Array] = [
		[[1, 1, 3, 4], [0, 1, 2, 3], [10, 10, 3, 0]],
		[[4, 1, 1, 1], [0, 1, 1, 1], [0, 6, 6, 6]],
		[[1, 2, 2, 2], [0, 1, 1, 1], [10, 2, 2, 2]],
		[[1, 3, 3, 1], [0, 1, 1, 0], [7, 1, 1, 7]],
		[[1, 1, 1, 1], [0, 1, 1, 1], [10, 6, 6, 6]],
	]
	for case: Array in cases:
		var places: Array[int] = []
		places.assign(case[0])
		var sides: Array[int] = []
		sides.assign(case[1])
		var coins: Array = script.call(&"pay", places, sides)
		if coins != case[2]:
			return "places %s on sides %s should pay %s, not %s" % [case[0], case[1], case[2], coins]
	return ""


func test_s28_cpus_play_either_side_and_either_side_wins() -> Variant:
	var wins := [0, 0]
	var shots := [0]
	var solos: Array[int] = []
	for party_seed in [3000, 3001, 3002, 3003, 3004, 3005]:
		_party().call(&"start")
		_set_seed(party_seed)
		var minigame := await _start_scene(CANNON_COVE, true)
		if minigame == null:
			return "Cannon Cove should start"
		minigame.connect(&"fired", func(_at: Vector2) -> void: shots[0] += 1)
		await _wait_for(func() -> bool: return not minigame.get(&"playing"), 31.0)
		var solo: int = minigame.get(&"solo")
		solos.append(solo)
		var places: Array = minigame.get(&"places")
		_close(minigame)
		if places.is_empty():
			return "a game of CPUs should end"
		wins[0 if places[solo] == 1 else 1] += 1
	if shots[0] < 6 * 10:
		return "a CPU at the cannon should fire often: %d shots in six games" % shots[0]
	if wins[0] == 0 or wins[1] == 0:
		return "over six games of CPUs, each side should win some: cannon %d, beach %d" % wins
	if solos.count(solos[0]) == solos.size():
		return "as the coins change hands the leader should change, and the cannon's seat with it: %s" % [solos]
	return ""


func test_s28_a_normal_cpu_cannon_aims_where_its_prey_will_be() -> Variant:
	_party().call(&"start")
	_set_seed(3000)
	var minigame := await _start_scene(CANNON_COVE, true)
	if minigame == null:
		return "Cannon Cove should start"
	# P1's CPU works the cannon, loading for good, so it never fires and keeps
	# to one prey; the beach walks right at full speed.
	_only_brain(minigame, 0)
	(minigame.get_node("ReloadTimer") as Timer).start(100.0)
	var beach: Array[CharacterBody2D] = []
	for n in [1, 2, 3]:
		var guest := minigame.get_node("Guests/Guest%d" % (n + 1)) as CharacterBody2D
		guest.position = Vector2(100, 70 + 20 * n)
		(guest.get(&"input") as Node).set(&"steer", Vector2.RIGHT)
		beach.append(guest)
	await _wait_seconds(0.3)
	var brain := minigame.get_node("Brain1")
	var last: Vector2 = brain.get(&"aim")
	var aims := 0
	var worst := 0.0
	var lead := INF
	for i in 60:
		await get_tree().physics_frame
		var aim: Vector2 = brain.get(&"aim")
		if aim == last:
			continue
		last = aim
		aims += 1
		var off := INF
		var near := INF
		for guest in beach:
			off = minf(off, aim.distance_to(guest.position + guest.velocity * FLIGHT))
			near = minf(near, aim.distance_to(guest.position))
		worst = maxf(worst, off)
		lead = minf(lead, near)
	_close(minigame)
	if aims < 4:
		return "a CPU at the cannon should aim afresh every 0.2 s: %d aims in 1 s" % aims
	if worst > 2.5 or lead < 30.0:
		return "at Normal a CPU at the cannon should aim where its prey will be when the shot lands, 36 px ahead: %.1f px off, %.1f px ahead" % [worst, lead]
	return ""


func test_s28_beach_cpus_react_to_a_shot_a_moment_later() -> Variant:
	_party().call(&"start")
	_set_seed(3000)
	var minigame := await _start_scene(CANNON_COVE, true)
	if minigame == null:
		return "Cannon Cove should start"
	# P1, a person, works the cannon; the beach's guests stand still apart,
	# their CPUs thinking, and each shot is fired at one of them. An easy CPU
	# may react after a shot has landed, with nothing left to run from, so
	# the shot is held in the air until its CPU has reacted; then its guest
	# is put where it was running to, out of the blast.
	_party().call(&"hand_over", 0, KEYBOARD)
	var spots: Array[Vector2] = [Vector2.ZERO, Vector2(160, 110), Vector2(80, 90), Vector2(240, 130)]
	for n in [1, 2, 3]:
		var guest := minigame.get_node("Guests/Guest%d" % (n + 1)) as Node2D
		guest.set_physics_process(false)
		guest.position = spots[n]
	var sight := minigame.get_node("Sight") as Node2D
	var reload := minigame.get_node("ReloadTimer") as Timer
	var took: Array[float] = []
	var want: Array[String] = []
	for shot in [[NORMAL, 1], [NORMAL, 1], [NORMAL, 1], [EASY, 2], [EASY, 3], [EASY, 2], [EASY, 3]]:
		var level: int = shot[0]
		var n: int = shot[1]
		_party().call(&"set_cpu_level", level)
		var guest := minigame.get_node("Guests/Guest%d" % (n + 1)) as Node2D
		var brain := minigame.get_node("Brain%d" % (n + 1))
		# Loaded, and the CPU done running from the last shot.
		while minigame.get(&"in_flight") or not reload.is_stopped() or absf((brain.get(&"goal") as Vector2).distance_to(guest.position) - COVE_CLEAR) <= 0.5:
			await get_tree().physics_frame
		sight.position = guest.position
		minigame.call(&"fire")
		var fired := Engine.get_physics_frames()
		var held := get_tree().get_processed_tweens()
		for tween in held:
			tween.pause()
		while absf((brain.get(&"goal") as Vector2).distance_to(guest.position) - COVE_CLEAR) > 0.5 and Engine.get_physics_frames() - fired < 60:
			await get_tree().physics_frame
		guest.position = brain.get(&"goal")
		for tween in held:
			if tween.is_valid():
				tween.play()
		var seconds := (Engine.get_physics_frames() - fired) / 60.0
		took.append(snappedf(seconds, 0.01))
		if seconds < COVE_REACTION_MIN[level] or seconds > COVE_REACTION_MAX[level] + 0.02:
			want.append("%.2f to %.2f s" % [COVE_REACTION_MIN[level], COVE_REACTION_MAX[level]])
	_close(minigame)
	if not want.is_empty():
		return "a beach CPU should run from a shot fired at it %.2f to %.2f s later at Normal and %.2f to %.2f s at Easy, not after %s" % [COVE_REACTION_MIN[NORMAL], COVE_REACTION_MAX[NORMAL], COVE_REACTION_MIN[EASY], COVE_REACTION_MAX[EASY], took]
	return ""


func test_s29_fruit_basket_has_its_data_and_scene() -> Variant:
	var data := load(FRUIT_BASKET_DATA) as Resource
	if data == null:
		return "data/minigames/fruit_basket.tres should load"
	var got := [data.get(&"id"), data.get(&"display_name"), data.get(&"kind"), data.get(&"action"),
			data.get(&"solo_action"), data.get(&"time"), data.get(&"scene")]
	var want := ["fruit_basket", "Fruit Basket", 1, "Shove", "Shake", 30.0, FRUIT_BASKET]
	if got != want:
		return "Fruit Basket's data should be %s, not %s" % [want, got]
	if str(data.get(&"rules")).length() > RULES_MAX:
		return "Fruit Basket's rules should be %d letters at most" % RULES_MAX
	var minigame := (load(FRUIT_BASKET) as PackedScene).instantiate()
	var missing: Array[String] = []
	for path in ["Tree", "Shaker", "Hanging", "Next", "Fruits", "Effect", "ShakeTimer", "AutoTimer", "CatchSound", "StunSound"]:
		if not minigame.has_node(path):
			missing.append(path)
	var timers := true
	for path in ["ShakeTimer", "AutoTimer"]:
		var timer := minigame.get_node_or_null(path) as Timer
		timers = timers and timer != null and timer.one_shot and timer.process_callback == Timer.TIMER_PROCESS_PHYSICS
	var sounds := true
	for pair in [["CatchSound", "sfx_catch.wav"], ["StunSound", "sfx_stun.wav"]]:
		var sound := minigame.get_node_or_null(pair[0]) as AudioStreamPlayer
		sounds = sounds and sound != null and sound.stream != null and sound.stream.resource_path.ends_with(pair[1]) and sound.bus == &"SFX"
	var fruits := minigame.get_node_or_null("Fruits") as Node2D
	var effect := minigame.get_node_or_null("Effect") as CanvasItem
	var sorted := fruits != null and fruits.y_sort_enabled
	var over := effect != null and effect.z_index > 0
	var ground := minigame.get_node_or_null("Ground") as TileMapLayer
	var orchard := ground != null and ground.tile_set.has_source(ORCHARD_SOURCE) and ground.get_cell_source_id(Vector2i(0, 8)) == ORCHARD_SOURCE
	minigame.free()
	var fruit := (load(FRUIT_SCENE) as PackedScene).instantiate()
	var parts := fruit.has_node("Ring") and fruit.has_node("Shadow") and fruit.has_node("Sprite")
	var sprite := fruit.get_node_or_null("Sprite") as CanvasItem
	var high := sprite != null and sprite.z_index > 0
	fruit.free()
	if not missing.is_empty():
		return "Fruit Basket's scene should have %s" % [missing]
	if not timers:
		return "ShakeTimer and AutoTimer should be one-shot Timers counting physics steps"
	if not sounds:
		return "CatchSound should play sfx_catch and StunSound sfx_stun, on the SFX bus"
	if not sorted or not over:
		return "Fruits should sort by Y with the guests, and the Effect be drawn over them"
	if not orchard:
		return "the Ground should be painted from the orchard tiles, the park TileSet's source %d" % ORCHARD_SOURCE
	if not parts or not high:
		return "fruit.tscn should have a Ring, a Shadow and a Sprite drawn over the guests"
	return ""


func test_s29_the_leader_shakes_and_the_rest_carry_baskets() -> Variant:
	var party := _party()
	party.call(&"start")
	party.call(&"add_coins", 2, 5)
	var minigame := await _open_scene(FRUIT_BASKET)
	var solo: int = minigame.get(&"solo")
	var shaker := minigame.get_node("Guests/Guest3") as CharacterBody2D
	var by_the_tree := shaker.position == (minigame.get_node("Shaker") as Node2D).position
	var still := [shaker.is_physics_processing(), shaker.collision_layer, shaker.get(&"carrying")]
	var action := _card_text(minigame, "Action")
	var baskets: Array = []
	for n in [1, 2, 4]:
		var guest := minigame.get_node("Guests/Guest%d" % n)
		var tool := guest.get_node("Doll/Tool") as AnimatedSprite2D
		baskets.append([guest.get(&"carrying"), tool.visible, tool.sprite_frames == load(BASKET)])
	_close(minigame)
	if solo != 2:
		return "the leader, P3, should play alone, not seat %d" % solo
	if not by_the_tree or still != [false, 0, false]:
		return "P3's guest should stand by the tree, still, out of the way and empty-handed: %s" % [still]
	if action != "P3 Shake, the rest Shove:":
		return "the rules card should name each side's action: \"%s\"" % action
	if baskets != [[true, true, true], [true, true, true], [true, true, true]]:
		return "the other three should carry baskets, shown on their dolls' Tool layer: %s" % [baskets]
	return ""


func test_s29_action_shakes_a_fruit_down_to_its_ring() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(FRUIT_BASKET)
	if minigame == null:
		return "Fruit Basket should start"
	_party().call(&"hand_over", 0, KEYBOARD)
	_off_the_grass(minigame, [1, 2, 3])
	var shaken: Array[Node2D] = []
	var frames := [0, 0]
	minigame.connect(&"shaken", func(dropped: Node2D) -> void:
		shaken.append(dropped)
		frames[0] = Engine.get_physics_frames()
		dropped.connect(&"landed", func(_dropped: Node2D) -> void: frames[1] = Engine.get_physics_frames()))
	var next := minigame.get_node("Next") as Node2D
	var spot: Vector2 = minigame.get(&"next_spot")
	var kind: int = minigame.get(&"next_kind")
	var hanging := [(minigame.get_node("Hanging") as CanvasItem).visible, next.visible, next.position == spot,
			next.get(&"colour") == (ROTTEN_RING if kind == ROTTEN else Color.WHITE)]
	await _tap_key(KEY_F)
	var fruit: Node2D = shaken[0] if not shaken.is_empty() else null
	var falling: Array = []
	if fruit != null:
		var ring := fruit.get_node("Ring") as Node2D
		falling = [fruit.position == spot, fruit.get(&"kind") == kind, ring.visible,
				ring.get(&"colour") == (ROTTEN_RING if kind == ROTTEN else Color.WHITE), ring.get(&"radius") == CATCH]
	var pose: StringName = minigame.get_node("Guests/Guest1/Doll/Body").get(&"animation")
	var moved_on: bool = next.position == minigame.get(&"next_spot") and next.position != spot
	await _tap_key(KEY_F)
	var while_cooling := shaken.size()
	await _wait_for(func() -> bool: return (minigame.get(&"falling") as Array).is_empty(), FRUIT_FALL + 0.2)
	var fell: float = (frames[1] - frames[0]) / 60.0
	await _tap_key(KEY_F)
	var again := shaken.size()
	_close(minigame)
	if hanging != [true, true, true, true]:
		return "at Go! a fruit should hang in the tree, its spot ringed white, or brown if rotten: %s" % [hanging]
	if falling != [true, true, true, true, true]:
		return "Action should drop the fruit hanging to its spot, ringed as wide as a catch: %s" % [falling]
	if pose != &"shove_left":
		return "the shaker should shove the trunk as it shakes, not %s" % pose
	if not moved_on:
		return "a shake should hang the next fruit, with its ring at its own spot"
	if while_cooling != 1:
		return "a press %.1f s after a shake should do nothing" % SHAKE_COOLDOWN
	if absf(fell - FRUIT_FALL) > 0.03:
		return "a fruit should fall in %.1f s, not %.2f" % [FRUIT_FALL, fell]
	if again != 2:
		return "%.1f s after a shake, Action should shake again" % SHAKE_COOLDOWN
	return ""


func test_s29_the_tree_shakes_itself_if_nobody_does() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(FRUIT_BASKET)
	if minigame == null:
		return "Fruit Basket should start"
	var go := Engine.get_physics_frames()
	var shakes: Array[int] = []
	minigame.connect(&"shaken", func(_fruit: Node2D) -> void: shakes.append(Engine.get_physics_frames()))
	await _wait_for(func() -> bool: return shakes.size() >= 2, AUTO_SHAKE * 2.0 + 0.5)
	_close(minigame)
	if shakes.size() < 2:
		return "with nobody shaking it, the tree should shake by itself every %.1f s: %d shakes" % [AUTO_SHAKE, shakes.size()]
	var first := (shakes[0] - go) / 60.0
	var second := (shakes[1] - shakes[0]) / 60.0
	if absf(first - AUTO_SHAKE) > 0.05 or absf(second - AUTO_SHAKE) > 0.03:
		return "the tree should shake by itself %.1f s after Go! and after each shake, not after %.2f and %.2f s" % [AUTO_SHAKE, first, second]
	return ""


func test_s29_the_nearest_basket_catches_and_a_miss_scores_the_shaker() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(FRUIT_BASKET)
	if minigame == null:
		return "Fruit Basket should start"
	_party().call(&"hand_over", 0, KEYBOARD)
	_off_the_grass(minigame, [1, 2, 3])
	# A good fruit between P2 and P3, nearer P2; P3 on the side away from
	# the nearer edge.
	minigame.set(&"next_kind", APPLE)
	var spot: Vector2 = minigame.get(&"next_spot")
	var inward := Vector2.RIGHT if spot.x < 160.0 else Vector2.LEFT
	_put(minigame, 1, spot - inward * 4.0)
	_put(minigame, 2, spot + inward * (CATCH - 1.0))
	await _shake_and_land(minigame)
	var effect := minigame.get_node("Effect") as AnimatedSprite2D
	var p2 := (minigame.get_node("Guests/Guest2") as Node2D).position
	var caught := [(minigame.get(&"scores") as Array).duplicate(), _corner_points(minigame, 1), effect.visible,
			effect.animation, effect.position == p2, (minigame.get_node("CatchSound") as AudioStreamPlayer).playing]
	# Nobody close enough under the next, P3 a pixel too far: it lies on the
	# grass, fading, and is gone.
	_off_the_grass(minigame, [1, 2, 3])
	await _wait_for(func() -> bool: return (minigame.get_node("ShakeTimer") as Timer).is_stopped(), SHAKE_COOLDOWN)
	minigame.set(&"next_kind", APPLE)
	spot = minigame.get(&"next_spot")
	_put(minigame, 2, spot + (Vector2.RIGHT if spot.x < 160.0 else Vector2.LEFT) * (CATCH + 1.0))
	await _shake_and_land(minigame)
	var fruits := minigame.get_node("Fruits")
	var lying := fruits.get_child_count()
	var ringed := fruits.get_child_count() > 0 and (fruits.get_child(0).get_node("Ring") as CanvasItem).visible
	var missed: Array = (minigame.get(&"scores") as Array).duplicate()
	await _wait_seconds(0.3)
	var fading := (fruits.get_child(0) as CanvasItem).modulate.a if fruits.get_child_count() > 0 else 1.0
	await _wait_seconds(0.5)
	var gone := fruits.get_child_count()
	var points := _corner_points(minigame, 0)
	_close(minigame)
	if caught != [[0, 1, 0, 0], "1", true, &"sparkle", true, true]:
		return "the basket nearest a good fruit landing should catch it, scoring with a sparkle and sfx_catch: %s" % [caught]
	if missed != [1, 1, 0, 0] or points != "1":
		return "a good fruit landing %d px from a basket should be missed, and score the shaker: %s, corner %s" % [CATCH + 1.0, missed, points]
	if lying != 1 or ringed or fading >= 1.0 or fading <= 0.0 or gone != 0:
		return "a fruit nobody caught should lie on the grass, its ring gone, fading, and be gone in 0.6 s: %d, %s, %.2f, %d" % [lying, ringed, fading, gone]
	return ""


func test_s29_a_rotten_fruit_stuns_its_catcher() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(FRUIT_BASKET)
	if minigame == null:
		return "Fruit Basket should start"
	_party().call(&"hand_over", 0, KEYBOARD)
	_off_the_grass(minigame, [1, 2, 3])
	minigame.set(&"next_kind", ROTTEN)
	var p2 := minigame.get_node("Guests/Guest2") as CharacterBody2D
	_put(minigame, 1, minigame.get(&"next_spot"))
	var rings: Array = []
	minigame.connect(&"shaken", func(fruit: Node2D) -> void: rings.append(fruit.get_node("Ring").get(&"colour")), CONNECT_ONE_SHOT)
	await _shake_and_land(minigame)
	var stunned_at := Engine.get_physics_frames()
	var stars := p2.get_node("Stars") as AnimatedSprite2D
	var dazed := [p2.call(&"is_busy"), p2.get_node("Doll/Body").get(&"animation"), (p2.get_node("Doll/Tool") as CanvasItem).visible,
			stars.visible, stars.is_playing(), (minigame.get_node("StunSound") as AudioStreamPlayer).playing,
			(minigame.get_node("Effect") as AnimatedSprite2D).animation, (minigame.get(&"scores") as Array).duplicate()]
	# Dazed, it takes no input, and a good fruit falls through its basket.
	var at := p2.position
	(p2.get(&"input") as Node).set(&"steer", Vector2.RIGHT)
	await _wait_for(func() -> bool: return (minigame.get_node("ShakeTimer") as Timer).is_stopped(), SHAKE_COOLDOWN)
	minigame.set(&"next_kind", APPLE)
	minigame.set(&"next_spot", p2.position)
	await _shake_and_land(minigame)
	var through: Array = (minigame.get(&"scores") as Array).duplicate()
	var held_still := p2.position == at
	await _wait_for(func() -> bool: return not p2.call(&"is_busy"), STUN)
	var dazed_for := (Engine.get_physics_frames() - stunned_at) / 60.0
	await _wait_physics(6)
	var after := [stars.visible, (p2.get_node("Doll/Tool") as CanvasItem).visible, p2.position.x > at.x]
	# A rotten fruit nobody catches scores nobody.
	(p2.get(&"input") as Node).set(&"steer", Vector2.ZERO)
	_off_the_grass(minigame, [1, 2, 3])
	await _wait_for(func() -> bool: return (minigame.get_node("ShakeTimer") as Timer).is_stopped(), SHAKE_COOLDOWN)
	minigame.set(&"next_kind", ROTTEN)
	await _shake_and_land(minigame)
	var wasted: Array = (minigame.get(&"scores") as Array).duplicate()
	_close(minigame)
	if rings != [ROTTEN_RING]:
		return "a rotten fruit should fall to a brown ring: %s" % [rings]
	if dazed != [true, &"stunned_down", false, true, true, true, &"hit", [1, 0, 0, 0]]:
		return "a rotten fruit caught should hit and stun its catcher, basket gone and stars round its head, with sfx_stun, and score the shaker: %s" % [dazed]
	if not held_still or through != [2, 0, 0, 0]:
		return "a stunned guest should take no input and catch nothing: %s" % [through]
	if absf(dazed_for - STUN) > 0.05:
		return "the daze should last %.1f s, not %.2f" % [STUN, dazed_for]
	if after != [false, true, true]:
		return "after the daze the stars should go, the basket come back and the guest walk again: %s" % [after]
	if wasted != [2, 0, 0, 0]:
		return "a rotten fruit nobody catches should score nobody: %s" % [wasted]
	return ""


func test_s29_the_same_seed_drops_the_same_fruit() -> Variant:
	var first := await _fruit_with_seed(3000)
	var again := await _fruit_with_seed(3000)
	var other := await _fruit_with_seed(3001)
	if first.is_empty() or again.is_empty() or other.is_empty():
		return "Fruit Basket should start"
	if first != again:
		return "the same party seed should drop the same fruit on the same spots: %s and %s" % [first, again]
	if first == other:
		return "another seed should drop other fruit"
	var rotten := 0
	for draw: Array in first + other:
		var spot: Vector2 = draw[0]
		if spot.x < FRUIT_FIELD.position.x or spot.x > FRUIT_FIELD.end.x or spot.y < FRUIT_FIELD.position.y or spot.y > FRUIT_FIELD.end.y or spot != spot.round():
			return "every spot should be a whole pixel in the field, %s: %s" % [FRUIT_FIELD, spot]
		for corner in FRUIT_CORNERS:
			if corner.has_point(spot):
				return "no fruit should land under a HUD corner, %s: %s" % [corner, spot]
		if draw[1] == ROTTEN:
			rotten += 1
		if not draw[2]:
			return "each next fruit's faint ring should be at its spot, white, or brown if rotten: %s" % [draw]
	if rotten == 0 or rotten > 8:
		return "about one fruit in four should be rotten: %d of 16" % rotten
	return ""


# One spot in ten of the field lies under a HUD corner, so 500 draws find
# both corners; the field must still reach above them and between them.
func test_s29_no_fruit_lands_under_a_hud_corner() -> Variant:
	_party().call(&"start")
	_set_seed(3000)
	var minigame := await _start_scene(FRUIT_BASKET)
	if minigame == null:
		return "Fruit Basket should start"
	var beside := [false, false]
	var between := false
	for i in 500:
		var spot: Vector2 = minigame.call(&"_draw_spot")
		if spot.x < FRUIT_FIELD.position.x or spot.x > FRUIT_FIELD.end.x or spot.y < FRUIT_FIELD.position.y or spot.y > FRUIT_FIELD.end.y:
			_close(minigame)
			return "every spot should be in the field, %s: %s" % [FRUIT_FIELD, spot]
		for corner in FRUIT_CORNERS:
			if corner.has_point(spot):
				_close(minigame)
				return "no fruit should land under a HUD corner, %s: %s" % [corner, spot]
		if spot.y < FRUIT_CORNERS[0].position.y:
			if spot.x < FRUIT_CORNERS[0].end.x:
				beside[0] = true
			if spot.x >= FRUIT_CORNERS[1].position.x:
				beside[1] = true
		elif spot.x >= FRUIT_CORNERS[0].end.x and spot.x < FRUIT_CORNERS[1].position.x:
			between = true
	_close(minigame)
	if not (beside[0] and beside[1] and between):
		return "the field should still reach above each corner and between them: above %s, between %s" % [beside, between]
	return ""


func test_s29_the_three_win_with_more_caught_than_the_shaker_scored() -> Variant:
	var outcomes: Array = []
	for scores: Array in [[3, 2, 1, 0], [3, 2, 1, 1]]:
		_party().call(&"start")
		var minigame := await _start_scene(FRUIT_BASKET)
		if minigame == null:
			return "Fruit Basket should start"
		for n in 4:
			minigame.call(&"add_score", n, scores[n])
		var had := _coins()
		(minigame.get_node("Clock") as Timer).start(0.2)
		await _wait_for(func() -> bool: return not minigame.get(&"playing"), 0.5)
		var paid: Array = []
		for n in 4:
			paid.append(_coins()[n] - had[n])
		outcomes.append([minigame.get(&"places"), paid])
		_close(minigame)
	if outcomes[0] != [[1, 2, 2, 2], [10, 2, 2, 2]]:
		return "3 points to 3 caught should be the shaker's win, 10 coins, the three splitting 8: %s" % [outcomes[0]]
	if outcomes[1] != [[4, 1, 1, 1], [0, 6, 6, 6]]:
		return "4 caught to 3 points should be the three's win, splitting 18 coins: %s" % [outcomes[1]]
	return ""


func test_s29_the_doll_has_a_tool_layer() -> Variant:
	var doll := (load(DOLL_SCENE) as PackedScene).instantiate()
	var names: Array[String] = []
	for layer in doll.get_children():
		names.append(String(layer.name))
	var tool := doll.get_node_or_null("Tool") as AnimatedSprite2D
	var set_up := tool != null and tool.offset == Vector2(0, -11) and not tool.visible and tool.sprite_frames != null
	doll.free()
	if names != ["Body", "Outfit", "Tail", "Hair", "Hat", "Tool"]:
		return "the doll's layers should be Body, Outfit, Tail, Hair, Hat and Tool, bottom to top, not %s" % [names]
	if not set_up:
		return "Tool should be an AnimatedSprite2D with Offset (0, -11), Visible off and a sheet, so the editor doesn't warn"
	return ""


func test_s29_the_tool_layer_shows_only_in_poses_it_has() -> Variant:
	var doll := (load(DOLL_SCENE) as PackedScene).instantiate() as Node2D
	get_tree().root.add_child(doll)
	var tool := doll.get_node("Tool") as AnimatedSprite2D
	var body := doll.get_node("Body") as AnimatedSprite2D
	var seen: Array = [tool.visible]
	# Given a tool in a pose that holds it: the same frame, held as the body.
	doll.call(&"hold", &"carry_left", 2)
	doll.set(&"tool", load(BASKET))
	seen.append([tool.visible, tool.animation, tool.frame, tool.is_playing()])
	doll.call(&"play", &"carry_down")
	seen.append([tool.visible, tool.animation, tool.frame == body.frame])
	var errors := _Errors.new()
	OS.add_logger(errors)
	doll.call(&"play", &"walk_down")
	OS.remove_logger(errors)
	seen.append(tool.visible)
	doll.call(&"hold", &"carry_left", 2)
	seen.append([tool.visible, tool.animation, tool.frame, tool.is_playing()])
	doll.call(&"play", &"stunned_down")
	seen.append([tool.visible, body.animation])
	doll.call(&"play", &"carry_up")
	doll.set(&"tool", null)
	seen.append(tool.visible)
	doll.free()
	var want: Array = [false, [true, &"carry_left", 2, false], [true, &"carry_down", true], false, [true, &"carry_left", 2, false], [false, &"stunned_down"], false]
	if seen != want:
		return "the doll's Tool layer should show in the poses its sheet has and hide in the rest: %s, not %s" % [seen, want]
	if not errors.seen.is_empty():
		return "play() should leave out a layer whose sheet hasn't the animation, not ask it to play: %s" % [errors.seen]
	return ""


func test_s29_two_cpu_baskets_leave_a_fruit_to_the_nearer() -> Variant:
	_party().call(&"start")
	_set_seed(3000)
	var minigame := await _start_scene(FRUIT_BASKET, true)
	if minigame == null:
		return "Fruit Basket should start"
	# P1 shakes; P2's and P3's CPUs stand on their spots, and a good fruit's
	# ring shows nearer P2.
	_party().call(&"hand_over", 0, KEYBOARD)
	for n in [1, 4]:
		minigame.get_node("Brain%d" % n).free()
	_off_the_grass(minigame, [3])
	var homes: Array[Vector2] = [Vector2(73.6, 121), Vector2(160, 121)]
	for n in [1, 2]:
		_put(minigame, n, homes[n - 1])
		minigame.get_node("Brain%d" % (n + 1)).set(&"goal", homes[n - 1])
	minigame.set(&"next_kind", ROTTEN)
	minigame.set(&"next_spot", Vector2(280, 100))
	await _wait_seconds(0.7)
	minigame.call(&"shake")
	minigame.set(&"next_kind", APPLE)
	minigame.set(&"next_spot", Vector2(100, 121))
	await _wait_seconds(0.8)
	var p2 := (minigame.get_node("Guests/Guest2") as Node2D).position
	var p3 := (minigame.get_node("Guests/Guest3") as Node2D).position
	_close(minigame)
	if p2.distance_to(Vector2(100, 121)) > 3.0:
		return "the CPU nearer a good fruit's ring should go to it: P2 is %.1f px off" % p2.distance_to(Vector2(100, 121))
	if p3.distance_to(homes[1]) > 3.0:
		return "a CPU farther from a good fruit's ring than another should leave it to that one: P3 went %.1f px" % p3.distance_to(homes[1])
	return ""


func test_s29_cpus_play_either_side_and_either_side_wins() -> Variant:
	var wins := [0, 0]
	var fruit := [0]
	for party_seed in [3000, 3001, 3002, 3003, 3004, 3005]:
		_party().call(&"start")
		_set_seed(party_seed)
		var minigame := await _start_scene(FRUIT_BASKET, true)
		if minigame == null:
			return "Fruit Basket should start"
		minigame.connect(&"shaken", func(_fruit: Node2D) -> void: fruit[0] += 1)
		await _wait_for(func() -> bool: return not minigame.get(&"playing"), 31.0)
		var solo: int = minigame.get(&"solo")
		var places: Array = minigame.get(&"places")
		_close(minigame)
		if places.is_empty():
			return "a game of CPUs should end"
		wins[0 if places[solo] == 1 else 1] += 1
	if fruit[0] < 6 * 20:
		return "a CPU by the tree should shake often: %d fruit in six games" % fruit[0]
	if wins[0] == 0 or wins[1] == 0:
		return "over six games of CPUs, each side should win some: shaker %d, baskets %d" % wins
	return ""


func test_s29_a_cpu_shakes_good_fruit_soon_and_holds_rotten() -> Variant:
	_party().call(&"start")
	_set_seed(3000)
	var minigame := await _start_scene(FRUIT_BASKET, true)
	if minigame == null:
		return "Fruit Basket should start"
	# P1's CPU shakes; the baskets stand off the grass. Each next fruit is
	# made good, and the gaps between shakes timed, at Normal, then at Easy.
	_only_brain(minigame, 0)
	_off_the_grass(minigame, [1, 2, 3])
	var shakes: Array[int] = []
	minigame.connect(&"shaken", func(_fruit: Node2D) -> void: shakes.append(Engine.get_physics_frames()))
	var gaps: Array[float] = []
	var want: Array[String] = []
	for level in [NORMAL, NORMAL, NORMAL, EASY, EASY, EASY]:
		_party().call(&"set_cpu_level", level)
		var count := shakes.size()
		await _wait_for(func() -> bool: return shakes.size() > count, AUTO_SHAKE + 0.5)
		minigame.set(&"next_kind", APPLE)
		await _wait_for(func() -> bool: return shakes.size() > count + 1, AUTO_SHAKE + 0.5)
		if shakes.size() < count + 2:
			break
		var gap := (shakes[count + 1] - shakes[count]) / 60.0
		gaps.append(snappedf(gap, 0.01))
		if gap < maxf(LOOK_MIN[level], SHAKE_COOLDOWN) - 0.02 or gap > LOOK_MAX[level] + 0.02:
			want.append("%.2f to %.2f s" % [maxf(LOOK_MIN[level], SHAKE_COOLDOWN), LOOK_MAX[level]])
	# A rotten one waits until a basket stands where it will land.
	_party().call(&"set_cpu_level", NORMAL)
	var before := shakes.size()
	await _wait_for(func() -> bool: return shakes.size() > before, AUTO_SHAKE + 0.5)
	minigame.set(&"next_kind", ROTTEN)
	await _wait_seconds(1.0)
	var held := shakes.size() == before + 1
	_put(minigame, 1, minigame.get(&"next_spot"))
	var under_at := Engine.get_physics_frames()
	await _wait_for(func() -> bool: return shakes.size() > before + 1, 0.5)
	var dropped := shakes.size() > before + 1 and shakes[before + 1] - under_at <= 2
	_close(minigame)
	if gaps.size() < 6 or not want.is_empty():
		return "a CPU by the tree should shake a good fruit %.1f to %.1f s after the last at Normal, and %.1f to %.1f s at Easy, not after %s" % [maxf(LOOK_MIN[NORMAL], SHAKE_COOLDOWN), LOOK_MAX[NORMAL], LOOK_MIN[EASY], LOOK_MAX[EASY], gaps]
	if not held:
		return "a CPU by the tree should hold a rotten fruit while no basket stands where it will land"
	if not dropped:
		return "a CPU by the tree should shake a rotten fruit the moment a basket stands where it will land"
	return ""


func test_s29_a_normal_cpu_drops_rotten_fruit_where_a_basket_will_be() -> Variant:
	_party().call(&"start")
	_set_seed(3000)
	var minigame := await _start_scene(FRUIT_BASKET, true)
	if minigame == null:
		return "Fruit Basket should start"
	# P1's CPU shakes; P2's guest walks at full speed to where a rotten fruit
	# will land, and stops there.
	_only_brain(minigame, 0)
	_off_the_grass(minigame, [1, 2, 3])
	var p2 := minigame.get_node("Guests/Guest2") as CharacterBody2D
	var input := p2.get(&"input") as Node
	var shakes: Array[int] = []
	minigame.connect(&"shaken", func(_fruit: Node2D) -> void: shakes.append(Engine.get_physics_frames()))
	var away: Array[float] = []
	for level in [NORMAL, EASY]:
		_party().call(&"set_cpu_level", level)
		var count := shakes.size()
		await _wait_for(func() -> bool: return shakes.size() > count, AUTO_SHAKE + 0.5)
		minigame.set(&"next_kind", ROTTEN)
		var spot: Vector2 = minigame.get(&"next_spot")
		var way := 1.0 if spot.x >= 116.0 else -1.0
		p2.position = spot - Vector2(100 * way, 0)
		input.set(&"steer", Vector2(way, 0))
		var distance := INF
		var timer := get_tree().create_timer(AUTO_SHAKE)
		while timer.time_left > 0.0 and shakes.size() == count + 1:
			if (p2.position.x - spot.x) * way >= 0.0:
				input.set(&"steer", Vector2.ZERO)
			distance = p2.position.distance_to(spot)
			await get_tree().physics_frame
		input.set(&"steer", Vector2.ZERO)
		away.append(snappedf(distance, 0.1))
		_off_the_grass(minigame, [1])
	_close(minigame)
	if away[0] < 30.0 or away[0] > 66.0:
		return "at Normal a CPU by the tree should shake a rotten fruit as a basket walking to it will be under it when it lands, 48 px off: %.1f px" % away[0]
	if away[1] > CATCH:
		return "at Easy a CPU by the tree should wait until a basket stands under a rotten fruit: %.1f px off" % away[1]
	return ""


func test_s29_cpu_baskets_go_for_good_fruit_and_keep_off_rotten() -> Variant:
	_party().call(&"start")
	_set_seed(3000)
	var minigame := await _start_scene(FRUIT_BASKET, true)
	if minigame == null:
		return "Fruit Basket should start"
	# P1 shakes; P2's CPU has the only basket on the grass.
	_party().call(&"hand_over", 0, KEYBOARD)
	_only_brain(minigame, 1)
	_off_the_grass(minigame, [2, 3])
	var p2 := minigame.get_node("Guests/Guest2") as CharacterBody2D
	var brain := minigame.get_node("Brain2")
	var home := Vector2(FRUIT_FIELD.position.x + FRUIT_FIELD.size.x * 0.2, FRUIT_FIELD.get_center().y)
	var took: Array[float] = []
	var want: Array[String] = []
	var catches: Array[int] = []
	for level in [NORMAL, NORMAL, NORMAL, EASY, EASY, EASY, EASY, EASY]:
		_party().call(&"set_cpu_level", level)
		# At home and still, with only a rotten fruit far off to see.
		p2.position = home
		brain.set(&"goal", home)
		minigame.set(&"next_kind", ROTTEN)
		minigame.set(&"next_spot", Vector2(280, 100))
		await _wait_for(func() -> bool: return (minigame.get_node("ShakeTimer") as Timer).is_stopped(), SHAKE_COOLDOWN)
		await _wait_seconds(0.7)
		# The shake hangs a good fruit 40 px off: the CPU sets off for its
		# ring once it has seen the shake.
		minigame.call(&"shake")
		var shaken := Engine.get_physics_frames()
		minigame.set(&"next_kind", APPLE)
		minigame.set(&"next_spot", home + Vector2(40, 0))
		await _wait_for(func() -> bool: return p2.position != home, 1.0)
		var seconds := (Engine.get_physics_frames() - shaken) / 60.0
		took.append(snappedf(seconds, 0.01))
		if seconds < SEE_MIN[level] or seconds > SEE_MAX[level] + 0.04:
			want.append("%.2f to %.2f s" % [SEE_MIN[level], SEE_MAX[level]])
		# At Normal, a good fruit shaken 15 px off, with no ring to wait on
		# first: it goes for the fruit falling, and catches it.
		if level == EASY:
			continue
		await _wait_for(func() -> bool: return (minigame.get(&"falling") as Array).is_empty(), FRUIT_FALL + 0.2)
		p2.position = home
		var before: int = (minigame.get(&"scores") as Array)[1]
		minigame.set(&"next_kind", APPLE)
		minigame.set(&"next_spot", home + Vector2(15, 0))
		await _wait_for(func() -> bool: return (minigame.get_node("ShakeTimer") as Timer).is_stopped(), SHAKE_COOLDOWN)
		minigame.set(&"next_spot", home + Vector2(15, 0))
		minigame.call(&"shake")
		minigame.set(&"next_kind", ROTTEN)
		minigame.set(&"next_spot", Vector2(280, 100))
		await _wait_for(func() -> bool: return (minigame.get(&"falling") as Array).is_empty(), FRUIT_FALL + 0.2)
		catches.append((minigame.get(&"scores") as Array)[1] - before)
	# A rotten fruit about to drop where it stands: it walks off.
	_party().call(&"set_cpu_level", NORMAL)
	p2.position = home
	minigame.set(&"next_kind", ROTTEN)
	minigame.set(&"next_spot", home)
	await _wait_seconds(0.6)
	var clear := p2.position.distance_to(home)
	var goal: Vector2 = brain.get(&"goal")
	_close(minigame)
	if not want.is_empty():
		return "a CPU with a basket should set off for a good fruit's ring %.2f to %.2f s after a shake at Normal and %.2f to %.2f s at Easy, not after %s" % [SEE_MIN[NORMAL], SEE_MAX[NORMAL], SEE_MIN[EASY], SEE_MAX[EASY], took]
	if catches != [1, 1, 1]:
		return "at Normal a CPU with a basket should catch a good fruit shaken 15 px off: %s" % [catches]
	if clear < FRUIT_CLEAR - 1.0 or goal.distance_to(home) < FRUIT_CLEAR:
		return "a CPU with a basket should walk %d px clear of where a rotten fruit will land: %.1f px" % [FRUIT_CLEAR, clear]
	return ""


func test_s30_paint_the_plaza_has_its_data_and_scene() -> Variant:
	var data := load(PAINT_THE_PLAZA_DATA) as Resource
	if data == null:
		return "data/minigames/paint_the_plaza.tres should load"
	var got := [data.get(&"id"), data.get(&"display_name"), data.get(&"kind"), data.get(&"action"), data.get(&"time"), data.get(&"scene")]
	var want := ["paint_the_plaza", "Paint the Plaza", 2, "Shove", 30.0, PAINT_THE_PLAZA]
	if got != want:
		return "Paint the Plaza's data should be %s, not %s" % [want, got]
	if str(data.get(&"rules")).length() > RULES_MAX:
		return "Paint the Plaza's rules should be %d letters at most" % RULES_MAX
	var minigame := (load(PAINT_THE_PLAZA) as PackedScene).instantiate()
	var ground := minigame.get_node("Ground") as TileMapLayer
	var plaza := ground.get_used_cells_by_id(PLAZA_SOURCE)
	var source := ground.tile_set.get_source(PLAZA_SOURCE) as TileSetAtlasSource if ground.tile_set.has_source(PLAZA_SOURCE) else null
	var texture := source.texture.resource_path if source != null else ""
	var under_corners := plaza.filter(func(cell: Vector2i) -> bool: return cell.y >= 9 and (cell.x <= 2 or cell.x >= 17))
	var splash := minigame.get_node_or_null("Splash") as AnimatedSprite2D
	var splash_ok := splash != null and not splash.visible and splash.sprite_frames != null and splash.sprite_frames.has_animation(&"paint")
	var sound := minigame.get_node_or_null("PaintSound") as AudioStreamPlayer
	var sound_ok := sound != null and sound.stream != null and sound.stream.resource_path.ends_with("sfx_paint.wav") and sound.bus == &"SFX"
	minigame.free()
	if not texture.ends_with("tiles_plaza.png"):
		return "the park TileSet's source %d should be tiles_plaza.png, not %s" % [PLAZA_SOURCE, texture]
	if plaza.size() != PLAZA_TILES:
		return "the scene should pave %d plaza tiles, not %d" % [PLAZA_TILES, plaza.size()]
	if not under_corners.is_empty():
		return "no plaza tile should lie under the HUD's lower corners: %s" % [under_corners]
	if not splash_ok:
		return "Splash should be a hidden AnimatedSprite2D with party_effects' paint"
	if not sound_ok:
		return "PaintSound should play sfx_paint on the SFX bus"
	return ""


func test_s30_the_standings_make_the_teams() -> Variant:
	var party := _party()
	party.call(&"start")
	var first: Array = party.call(&"standings")
	party.call(&"add_trophies", 2, 1)
	party.call(&"add_coins", 0, 10)
	party.call(&"add_coins", 3, 5)
	var then: Array = party.call(&"standings")
	if first != [0, 1, 2, 3]:
		return "a new party's standings should go by seat: %s" % [first]
	if then != [2, 0, 3, 1] or party.call(&"leader") != 2:
		return "the standings should go by trophies, then coins, then seat: %s, not [2, 0, 3, 1], and the leader be their first" % [then]
	var minigame := await _open_scene(PAINT_THE_PLAZA)
	var teams: Array = minigame.get(&"teams")
	var sides: Array = minigame.call(&"sides")
	var seats: Array = [minigame.call(&"team_seats", 0), minigame.call(&"team_seats", 1)]
	var kind := _card_text(minigame, "Kind")
	var paints: Array = minigame.get(&"paints")
	var colours := [party.call(&"colour", 2), party.call(&"colour", 0)]
	_close(minigame)
	if teams != [1, 0, 0, 1] or sides != teams:
		return "the first and the fourth, P3 and P2, should play the second and the third, P1 and P4: teams %s, sides %s" % [teams, sides]
	if seats != [[1, 2], [0, 3]]:
		return "team_seats() should list each team's seats: %s" % [seats]
	if kind != "2 vs 2: P2 and P3 vs P1 and P4":
		return "the rules card should name the teams: \"%s\"" % kind
	if paints != colours:
		return "each team should paint in the colour of its seat placed higher, %s, not %s" % [colours, paints]
	return ""


func test_s30_walking_paints_the_tiles_in_the_team_colour() -> Variant:
	_party().call(&"start")
	var minigame := await _start_plaza()
	if minigame == null:
		return "Paint the Plaza should start"
	var ground := minigame.get_node("Ground") as TileMapLayer
	var cell := Vector2i(8, 5)
	_out_of_the_plaza(minigame, [1, 2, 3])
	_put(minigame, 0, ground.map_to_local(cell))
	await _wait_physics(2)
	var red := [ground.get_cell_atlas_coords(cell), minigame.call(&"owner_of", cell), (minigame.get(&"scores") as Array).duplicate(), _corner_points(minigame, 3)]
	_put(minigame, 1, ground.map_to_local(cell) + Vector2(3, 3))
	_out_of_the_plaza(minigame, [0])
	await _wait_physics(2)
	var blue := [ground.get_cell_atlas_coords(cell), minigame.call(&"owner_of", cell), (minigame.get(&"scores") as Array).duplicate()]
	_out_of_the_plaza(minigame, [1])
	var grass := Vector2i(1, 10)
	_put(minigame, 2, ground.map_to_local(grass))
	await _wait_physics(2)
	var off := [ground.get_cell_source_id(grass), minigame.get(&"scores")]
	_close(minigame)
	if red != [Vector2i(FIRST_PAINT, 0), 0, [1, 0, 0, 1], "1"]:
		return "P1's guest should paint its tile red for P1 and P4's team, and both corners show 1: %s" % [red]
	if blue != [Vector2i(FIRST_PAINT + 1, 0), 1, [0, 1, 1, 0]]:
		return "P2's guest should turn the red tile blue: a tile to P2 and P3, one less for P1 and P4: %s" % [blue]
	if off[0] == PLAZA_SOURCE or off[1] != [0, 1, 1, 0]:
		return "a guest on the grass by a HUD corner should paint nothing: %s" % [off]
	return ""


func test_s30_a_shove_splashes_paint_round_a_rival() -> Variant:
	_party().call(&"start")
	var minigame := await _start_plaza()
	if minigame == null:
		return "Paint the Plaza should start"
	_party().call(&"hand_over", 0, KEYBOARD)
	var splash := minigame.get_node("Splash") as AnimatedSprite2D
	var sound := minigame.get_node("PaintSound") as AudioStreamPlayer
	var red := (load(SEAT_COLOURS_SCRIPT) as GDScript).call(&"material", 0) as Material
	_out_of_the_plaza(minigame, [2, 3])
	# P2's guest a row below P1's, so P1's dash, along row 7, doesn't
	# follow P2's guest across the splash, along row 8.
	_put(minigame, 0, Vector2(146, 126))
	_put(minigame, 1, Vector2(160, 130))
	minigame.get_node("Guests/Guest1").set(&"facing", "right")
	# As the shove lands, after the minigame's own handler: the tiles round
	# P2's, and the splash.
	var seen: Array = []
	minigame.get_node("Guests/Guest1").connect(&"knocked_back", func(_other: Node) -> void:
		var around: Array[int] = []
		for y in [7, 8, 9]:
			for x in [9, 10, 11]:
				around.append(minigame.call(&"owner_of", Vector2i(x, y)))
		seen.append([around, [splash.visible, splash.is_playing(), splash.animation, splash.position, splash.material == red, sound.playing]]))
	await _wait_physics(1)
	await _tap_key(KEY_F)
	await _wait_seconds(0.6)
	var hidden_after := not splash.visible
	# Once P2's guest has staggered across the splash and stands again.
	var after: Array[int] = []
	for y in [7, 8, 9]:
		for x in [9, 10, 11]:
			after.append(minigame.call(&"owner_of", Vector2i(x, y)))
	# A shove at a teammate, P4, splashes nothing.
	_out_of_the_plaza(minigame, [1])
	_put(minigame, 3, Vector2(100, 152))
	_put(minigame, 0, Vector2(86, 152))
	await _wait_physics(2)
	await _tap_key(KEY_F)
	await _wait_physics(2)
	var shown_again := splash.visible
	var rows: Array[int] = []
	for cell in [Vector2i(5, 8), Vector2i(6, 8), Vector2i(7, 8), Vector2i(5, 10), Vector2i(6, 10), Vector2i(7, 10)]:
		rows.append(minigame.call(&"owner_of", cell))
	_close(minigame)
	if seen.size() != 2:
		return "P1's shoves should knock P2's guest, then P4's: %d knocks" % seen.size()
	if (seen[0][0] as Array).count(0) != 9:
		return "P1's shove should paint P2's tile and the eight round it red: %s" % [seen[0][0]]
	if seen[0][1] != [true, true, &"paint", Vector2(160, 130), true, true]:
		return "a splash should play paint where the rival stood, in the shover's colour, with sfx_paint: %s" % [seen[0][1]]
	if not hidden_after:
		return "the splash should hide once it has played"
	if after.count(0) != 9:
		return "a guest should paint nothing while it staggers, so P2's guest knocked back across the splash leaves it red: %s" % [after]
	if shown_again or rows.count(-1) != rows.size():
		return "a shove at a teammate should splash nothing: splash %s, tiles above and below %s" % [shown_again, rows]
	return ""


func test_s30_more_tiles_win_and_a_team_splits_its_coins() -> Variant:
	var results: Array = []
	for counts: Array in [[3, 5], [4, 4]]:
		_party().call(&"start")
		var minigame := await _start_plaza()
		if minigame == null:
			return "Paint the Plaza should start"
		var cells: Array = minigame.get(&"cells")
		var at := 0
		for team in 2:
			for i: int in counts[team]:
				minigame.call(&"paint", cells[at], team)
				at += 1
		var scores: Array = (minigame.get(&"scores") as Array).duplicate()
		var before := _coins()
		(minigame.get_node("Clock") as Timer).start(0.1)
		await _wait_for(func() -> bool: return not minigame.get(&"playing"), 0.5)
		var paid: Array[int] = []
		for n in 4:
			paid.append(_coins()[n] - before[n])
		results.append([scores, minigame.get(&"places"), paid])
		_close(minigame)
	if results[0] != [[3, 5, 5, 3], [3, 1, 1, 3], [1, 7, 7, 1]]:
		return "with 5 tiles to 3, P2 and P3 should share first, 7 coins each, and P1 and P4 third, 1 each: %s" % [results[0]]
	if results[1] != [[4, 4, 4, 4], [1, 1, 1, 1], [7, 7, 7, 7]]:
		return "with 4 tiles each, both teams should share first, 7 coins each: %s" % [results[1]]
	return ""


func test_s30_cpus_paint_the_plaza_and_either_team_wins() -> Variant:
	var wins := [0, 0]
	var least := PLAZA_TILES
	var splashes := [0]
	var all_teams: Array = []
	for party_seed in [3000, 3001, 3002, 3003, 3004, 3005]:
		_party().call(&"start")
		_set_seed(party_seed)
		for n in 4:
			_party().call(&"add_coins", n, (party_seed * 7 + n * 13) % 31)
		var minigame := await _start_scene(PAINT_THE_PLAZA, true)
		if minigame == null:
			return "Paint the Plaza should start"
		(minigame.get_node("Splash") as AnimatedSprite2D).animation_finished.connect(func() -> void: splashes[0] += 1)
		await _wait_for(func() -> bool: return not minigame.get(&"playing"), 31.0)
		var teams: Array = minigame.get(&"teams")
		var scores: Array = minigame.get(&"scores")
		var places: Array = minigame.get(&"places")
		all_teams.append(teams)
		_close(minigame)
		if places.is_empty():
			return "a game of CPUs should end"
		var tiles: int = scores[teams.find(0)] + scores[teams.find(1)]
		least = mini(least, tiles)
		if places[teams.find(0)] == 1 and places[teams.find(1)] != 1:
			wins[0] += 1
		elif places[teams.find(1)] == 1 and places[teams.find(0)] != 1:
			wins[1] += 1
	if wins[0] == 0 or wins[1] == 0:
		return "over six games of CPUs, each team should win some: %d and %d" % wins
	if least < PLAZA_TILES * 0.75:
		return "four CPUs should paint most of the plaza in 30 s: %d tiles of %d at least" % [least, PLAZA_TILES]
	if splashes[0] == 0:
		return "normal CPUs should shove rivals and splash paint"
	if all_teams.count(all_teams[0]) == all_teams.size():
		return "as the coins change, the teams should change: %s" % [all_teams]
	return ""


func test_s30_a_cpu_paints_the_nearest_tile_its_team_has_not() -> Variant:
	_party().call(&"start")
	var minigame := await _start_plaza(0)
	if minigame == null:
		return "Paint the Plaza should start"
	var brain := minigame.get_node("Brain1")
	var ground := minigame.get_node("Ground") as TileMapLayer
	_put(minigame, 0, ground.map_to_local(Vector2i(8, 5)))
	_out_of_the_plaza(minigame, [1, 2, 3])
	# Every tile P1's team's but three: (8, 8), 48 px from P1, and (4, 5),
	# 64 px, bare; (11, 6), 50.6 px, the rivals'.
	var near := Vector2i(8, 8)
	var far := Vector2i(4, 5)
	var rival := Vector2i(11, 6)
	for cell: Vector2i in minigame.get(&"cells"):
		if cell != near and cell != far:
			minigame.call(&"paint", cell, 1 if cell == rival else 0)
	var goals: Array[Vector2i] = []
	brain.call(&"think")
	goals.append(ground.local_to_map(brain.get(&"goal")))
	# The teammate, P4, stands by the rivals' tile: P1 leaves it to P4.
	_put(minigame, 3, ground.map_to_local(Vector2i(12, 5)))
	brain.call(&"think")
	goals.append(ground.local_to_map(brain.get(&"goal")))
	# A rival stands on the rivals' tile: P1 leaves it too.
	_out_of_the_plaza(minigame, [3])
	_put(minigame, 1, ground.map_to_local(rival))
	brain.call(&"think")
	goals.append(ground.local_to_map(brain.get(&"goal")))
	# One tile left, nearer P4: P1 goes anyway.
	_out_of_the_plaza(minigame, [1])
	minigame.call(&"paint", rival, 0)
	minigame.call(&"paint", far, 0)
	_put(minigame, 3, ground.map_to_local(Vector2i(8, 9)))
	brain.call(&"think")
	goals.append(ground.local_to_map(brain.get(&"goal")))
	_close(minigame)
	if goals[0] != rival:
		return "at Normal a rival's tile should seem %d px nearer, and beat a bare one a little nearer: %s" % [PAINT_RIVAL_PULL, goals[0]]
	if goals[1] != near:
		return "a tile nearer the teammate should be left to it: %s" % [goals[1]]
	if goals[2] != near:
		return "a tile with a guest standing on it should be left: %s" % [goals[2]]
	if goals[3] != near:
		return "when the teammate is nearer every tile left, a CPU should still go to the nearest: %s" % [goals[3]]
	return ""


func test_s30_an_easy_cpu_misjudges_distances_and_never_shoves() -> Variant:
	var picks: Array = []
	var victims: Array = []
	for level in [NORMAL, EASY]:
		_party().call(&"start")
		_party().call(&"set_cpu_level", level)
		var minigame := await _start_plaza(0)
		if minigame == null:
			return "Paint the Plaza should start"
		var brain := minigame.get_node("Brain1")
		var ground := minigame.get_node("Ground") as TileMapLayer
		_put(minigame, 0, ground.map_to_local(Vector2i(8, 5)))
		_out_of_the_plaza(minigame, [1, 2, 3])
		# Bare: (9, 6), 22.6 px off; (8, 7), 32 px; (8, 8), 48 px, more than
		# SLOPPY farther than the first. The rivals': (11, 6), 50.6 px, which
		# only a pull to rival tiles brings within SLOPPY of (9, 6).
		var bare: Array[Vector2i] = [Vector2i(9, 6), Vector2i(8, 7), Vector2i(8, 8)]
		for cell: Vector2i in minigame.get(&"cells"):
			if not bare.has(cell):
				minigame.call(&"paint", cell, 1 if cell == Vector2i(11, 6) else 0)
		var seen := {}
		for i in 60:
			brain.call(&"think")
			seen[ground.local_to_map(brain.get(&"goal"))] = true
		picks.append(seen.keys())
		# A rival beside it, and a teammate.
		_put(minigame, 1, ground.map_to_local(Vector2i(8, 5)) + Vector2(12, 0))
		brain.call(&"think")
		var rival: Variant = brain.get(&"victim")
		_out_of_the_plaza(minigame, [1])
		_put(minigame, 3, ground.map_to_local(Vector2i(8, 5)) + Vector2(12, 0))
		brain.call(&"think")
		victims.append([rival == minigame.get_node("Guests/Guest2"), brain.get(&"victim") == null])
		_close(minigame)
	if picks[0] != [Vector2i(9, 6)]:
		return "a normal CPU should always go to the nearest tile: %s" % [picks[0]]
	var easy: Array = picks[1]
	if not easy.has(Vector2i(9, 6)) or not easy.has(Vector2i(8, 7)) or easy.size() != 2:
		return "an easy CPU should misjudge by up to %d px, going to (9, 6) or (8, 7), but never (8, 8), nor the rivals' (11, 6): %s" % [PAINT_SLOPPY, picks[1]]
	if victims[0] != [true, true]:
		return "a normal CPU should shove a rival in reach, and not a teammate: %s" % [victims[0]]
	if victims[1] != [false, true]:
		return "an easy CPU should never shove: %s" % [victims[1]]
	return ""


func test_s30_a_normal_cpu_rests_after_a_shove() -> Variant:
	_party().call(&"start")
	var minigame := await _start_plaza(0)
	if minigame == null:
		return "Paint the Plaza should start"
	var brain := minigame.get_node("Brain1")
	var p1 := minigame.get_node("Guests/Guest1") as Node2D
	var p2 := minigame.get_node("Guests/Guest2")
	# The rivals wait on the lawn in the far corner, out of P1's way.
	var corner := Vector2(304, 172)
	_put(minigame, 1, corner)
	_put(minigame, 2, corner + Vector2(0, -12))
	var seen: Array = []
	for wait: float in [0.0, -1.0, PAINT_SHOVE_REST - 0.3, 0.6]:
		if wait > 0.0:
			_put(minigame, 1, corner)
			await _wait_seconds(wait)
		_put(minigame, 1, p1.position + Vector2(12, 0))
		brain.call(&"think")
		seen.append(brain.get(&"victim") == p2)
		if wait < 0.0:
			continue
		if wait == 0.0:
			p1.emit_signal(&"shoved")
			seen.append(brain.get(&"victim") == p2)
	_close(minigame)
	if seen != [true, false, false, false, true]:
		return "a normal CPU should shove a rival in reach, then not for %.1f s after its shove: %s" % [PAINT_SHOVE_REST, seen]
	return ""


func test_s31_tug_of_war_has_its_data_and_scene() -> Variant:
	var data := load(TUG_OF_WAR_DATA) as Resource
	if data == null:
		return "data/minigames/tug_of_war.tres should load"
	var fields := [data.get(&"id"), data.get(&"display_name"), data.get(&"kind"), data.get(&"action"), data.get(&"time"), data.get(&"scene")]
	if fields != ["tug_of_war", "Tug of War", 2, "Pull", 30.0, TUG_OF_WAR]:
		return "Tug of War's data should be tug_of_war, Tug of War, 2 vs 2, Pull, 30 s and its scene: %s" % [fields]
	_party().call(&"start")
	var minigame := await _open_scene(TUG_OF_WAR)
	var rope := minigame.get_node_or_null("Rope") as Node2D
	var knot := minigame.get_node_or_null("Rope/Knot") as Sprite2D
	var pull_sound := minigame.get_node_or_null("PullSound") as AudioStreamPlayer
	var mud := minigame.get_node_or_null("Mud") as AnimatedSprite2D
	var mud_sound := minigame.get_node_or_null("MudSound") as AudioStreamPlayer
	var ground := minigame.get_node("Ground") as TileMapLayer
	var pit: Array = []
	for y in range(5, 9):
		for x in [9, 10]:
			pit.append([ground.get_cell_source_id(Vector2i(x, y)), ground.get_cell_atlas_coords(Vector2i(x, y))])
	var chalk := [ground.get_cell_atlas_coords(Vector2i(7, 6)), ground.get_cell_atlas_coords(Vector2i(12, 6))]
	var pieces := 0
	var ends := Vector2(INF, -INF)
	if rope != null:
		for child in rope.get_children():
			if child != knot and child is Sprite2D:
				pieces += 1
				ends = Vector2(minf(ends.x, rope.position.x + (child as Sprite2D).position.x - 8.0), maxf(ends.y, rope.position.x + (child as Sprite2D).position.x + 8.0))
	var found := rope != null and knot != null and pull_sound != null and mud != null and mud_sound != null
	if not found:
		_close(minigame)
		return "the scene should have Rope, Rope/Knot, PullSound, Mud and MudSound"
	var knot_last := rope.get_child(-1) == knot
	var placed := [rope.z_index, rope.position, (knot.texture as AtlasTexture).region]
	var sounds := [pull_sound.max_polyphony, pull_sound.bus, mud.visible, mud.animation, mud_sound.bus]
	_close(minigame)
	if placed != [1, Vector2(160, TUG_STAND_Y - 10.0), Rect2(80, 0, 16, 16)]:
		return "the rope should be drawn over the guests, at their hands, 10 px above their feet, with props_small's rope_knot over the middle: %s" % [placed]
	if pieces != TUG_ROPE_PIECES or ends != Vector2(88, 232) or not knot_last:
		return "_ready() should copy the rope's piece into %d, from x 88 to 232, the knot drawn last: %d pieces from %s, knot last %s" % [TUG_ROPE_PIECES, pieces, ends, knot_last]
	if sounds != [4, &"SFX", false, &"dust", &"SFX"]:
		return "PullSound should play four at once on SFX, Mud wait hidden with dust, MudSound on SFX: %s" % [sounds]
	var want_pit := []
	for m in [6, 12, 7, 13, 7, 13, 3, 9]:
		want_pit.append([FIELD_SOURCE, Vector2i(m % 4, m / 4)])
	if pit != want_pit:
		return "the mud pit should be tiles_field's mud tiles, source %d, cells (9, 5) to (10, 8), each with the sides it joins: %s" % [FIELD_SOURCE, pit]
	if chalk != [Vector2i(3, 4), Vector2i(3, 4)]:
		return "each team's front guest should stand on a chalk line, columns 7 and 12: %s" % [chalk]
	return ""


func test_s31_the_teams_hold_the_rope_from_each_side() -> Variant:
	var party := _party()
	party.call(&"start")
	party.call(&"add_trophies", 2, 1)
	party.call(&"add_coins", 0, 10)
	party.call(&"add_coins", 3, 5)
	var minigame := await _open_scene(TUG_OF_WAR)
	var at: Array = []
	var poses: Array = []
	var stepping: Array = []
	for n in 4:
		var guest := minigame.get_node("Guests/Guest%d" % (n + 1)) as Node2D
		var body := guest.get_node("Doll/Body") as AnimatedSprite2D
		at.append(guest.position)
		poses.append([body.animation, body.frame, body.is_playing()])
		stepping.append(guest.is_physics_processing())
	var teams: Array = minigame.get(&"teams")
	var kind := _card_text(minigame, "Kind")
	_close(minigame)
	# Team 0 is P3 and P2, the first and fourth; team 1 P1 and P4.
	var want := [Vector2(TUG_FRONT_X[1], TUG_STAND_Y), Vector2(TUG_FRONT_X[0], TUG_STAND_Y), Vector2(TUG_BACK_X[0], TUG_STAND_Y), Vector2(TUG_BACK_X[1], TUG_STAND_Y)]
	if teams != [1, 0, 0, 1] or kind != "2 vs 2: P2 and P3 vs P1 and P4":
		return "the standings should make the teams as in Paint the Plaza: %s, \"%s\"" % [teams, kind]
	if at != want:
		return "each team's first seat should stand at the front, on its chalk line, the other behind it: %s, not %s" % [at, want]
	if poses != [[&"pull_left", 0, false], [&"pull_right", 0, false], [&"pull_right", 0, false], [&"pull_left", 0, false]]:
		return "the left team should hold pull_right and the right team pull_left, braced on frame 0: %s" % [poses]
	if stepping.has(true):
		return "the guests' own physics step should be off, so Action pulls and doesn't walk or shove: %s" % [stepping]
	return ""


func test_s31_the_song_starts_again_at_go_and_keeps_the_beat() -> Variant:
	_party().call(&"start")
	var measured: Array = []
	var minigame := await _start_tug(false, measured)
	if minigame == null:
		return "Tug of War should start"
	var music := minigame.get_node("Music") as AudioStreamPlayer
	var knot := minigame.get_node("Rope/Knot") as Sprite2D
	var playing := music.playing
	var started: float = minigame.call(&"heard_time")
	var bounces := 0
	var big := false
	for i in 180:
		await get_tree().physics_frame
		if knot.scale.x > 1.15 and not big:
			bounces += 1
		big = knot.scale.x > 1.15
	var heard: float = minigame.call(&"heard_time")
	var checks: Array = []
	for t in [0.0, TUG_BEAT, 5.0 * TUG_BEAT, TUG_BEAT / 2.0, 0.075, 0.09, TUG_BEAT - 0.075, TUG_BEAT + 0.1]:
		checks.append(minigame.call(&"on_beat", t))
	_close(minigame)
	if not playing:
		return "the song should play"
	if float(measured[2]) > 0.2:
		return "the song should start again at Go!: %.2f s in as Go! went" % measured[2]
	if absf(float(measured[0]) - float(measured[1])) > 0.002:
		return "Go! should measure the delay before the song is heard, the time to the next mix and the output latency: %.4f s, not %.4f" % [measured[1], measured[0]]
	if started > 0.05 or started < -0.2:
		return "the song should start again at Go!, heard a moment later: %.3f s at the start" % started
	if absf(heard - started - 3.0) > 0.02:
		return "the song's time should count physics steps: %.3f s after 180 steps, not 3" % (heard - started)
	if checks != [true, true, true, false, true, false, true, false]:
		return "a moment should be on the beat within %.2f s of a beat of %.3f s: %s" % [TUG_IN_TIME, TUG_BEAT, checks]
	var beats := floori(heard / TUG_BEAT) - floori(started / TUG_BEAT)
	if absi(bounces - beats) > 1 or bounces < 5:
		return "the knot should bounce on each beat: %d bounces in %d beats" % [bounces, beats]
	return ""


func test_s31_a_pull_on_the_beat_counts_double() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(TUG_OF_WAR)
	if minigame == null:
		return "Tug of War should start"
	var sound := minigame.get_node("PullSound") as AudioStreamPlayer
	var body := minigame.get_node("Guests/Guest2/Doll/Body") as AnimatedSprite2D
	# P2, of team 1 on the right, on the beat.
	await _press_tug(minigame, 1, true)
	await _wait_physics(1)
	var first := [(minigame.get(&"scores") as Array).duplicate(), minigame.get(&"pull"), (minigame.get_node("Rope") as Node2D).position.x, _tug_xs(minigame), sound.playing, [body.animation, body.frame, body.is_playing()], _corner_points(minigame, 1)]
	# P1, of team 0 on the left, off the beat.
	await _press_tug(minigame, 0, false)
	await _wait_physics(1)
	var second := [(minigame.get(&"scores") as Array).duplicate(), minigame.get(&"pull"), _tug_xs(minigame)]
	_close(minigame)
	if first[0] != [0, 2, 0, 0] or first[1] != 2.0 or first[2] != 162.0:
		return "a pull on the beat should count 2, and move the rope 2 px towards its team: scores %s, pull %s, rope at %s" % [first[0], first[1], first[2]]
	if first[3] != [122.0, 202.0, 226.0, 98.0]:
		return "the guests should move with the rope: %s" % [first[3]]
	if not first[4] or first[5] != [&"pull_left", 1, false] or first[6] != "2":
		return "the puller should lean back, with sfx_pull, and its corner count the pull: sound %s, pose %s, corner %s" % [first[4], first[5], first[6]]
	if second[0] != [1, 2, 0, 0] or second[1] != 1.0 or second[2] != [121.0, 201.0, 225.0, 97.0]:
		return "a pull off the beat should count 1, the rope moving back 1 px: scores %s, pull %s, guests %s" % second
	return ""


func test_s31_a_pull_takes_a_moment() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(TUG_OF_WAR)
	if minigame == null:
		return "Tug of War should start"
	var input: Object = minigame.get_node("Guests/Guest3").get(&"input")
	var body := minigame.get_node("Guests/Guest3/Doll/Body") as AnimatedSprite2D
	await _press_tug(minigame, 2, true)
	# Presses every step while it leans back.
	var leaning: Array = []
	var steps := 0
	while steps < roundi((TUG_PULL_TIME - 0.03) * 60.0):
		await get_tree().physics_frame
		input.call(&"press", &"action")
		steps += 1
		leaning.append(body.frame)
	await _wait_physics(1)
	var during: int = (minigame.get(&"scores") as Array)[2]
	await _wait_seconds(0.1)
	var braced := body.frame
	input.call(&"press", &"action")
	await _wait_physics(2)
	var after: int = (minigame.get(&"scores") as Array)[2]
	_close(minigame)
	if during != 2 or leaning.has(0):
		return "presses while a guest leans back, %.1f s, should count for nothing: score %d, frames %s" % [TUG_PULL_TIME, during, leaning]
	if braced != 0 or after <= 2:
		return "after %.1f s the guest should stand braced again and pull: frame %d, score %d" % [TUG_PULL_TIME, braced, after]
	return ""


func test_s31_keeping_time_beats_mashing() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(TUG_OF_WAR)
	if minigame == null:
		return "Tug of War should start"
	var input: Object = minigame.get_node("Guests/Guest2").get(&"input")
	# P1 pulls on each beat; P2 presses ten times a second.
	var until: float = minigame.call(&"heard_time") + 8.0
	var mash_in := 0.0
	var pulled_beat := -1
	while minigame.call(&"heard_time") < until:
		await get_tree().physics_frame
		var heard: float = minigame.call(&"heard_time") + 1.0 / 60.0
		var beat := roundi(heard / TUG_BEAT)
		if beat != pulled_beat and _tug_off_beat(heard) < 0.02:
			pulled_beat = beat
			minigame.get_node("Guests/Guest1").get(&"input").call(&"press", &"action")
		mash_in -= 1.0 / 60.0
		if mash_in <= 0.0:
			mash_in += 0.1
			input.call(&"press", &"action")
	var scores: Array = (minigame.get(&"scores") as Array).duplicate()
	_close(minigame)
	if scores[0] < 30 or scores[0] <= scores[1] * 1.2:
		return "a guest pulling on each beat should outpull one mashing ten times a second, as presses count once a pull is over: %d and %d in 8 s" % [scores[0], scores[1]]
	return ""


func test_s31_a_team_that_drags_the_other_into_the_mud_wins() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(TUG_OF_WAR)
	if minigame == null:
		return "Tug of War should start"
	var ground := minigame.get_node("Ground") as TileMapLayer
	# Where each side's front guest would stand with the rope pulled WIN
	# the other way: in the mud.
	var muddy: Array = []
	for side in 2:
		var x: float = TUG_FRONT_X[side] + (TUG_WIN if side == 0 else -TUG_WIN)
		var cell := ground.local_to_map(Vector2(x, TUG_STAND_Y))
		muddy.append(ground.get_cell_source_id(cell) == FIELD_SOURCE and ground.get_cell_atlas_coords(cell).y < 4)
	minigame.set(&"pull", -TUG_WIN + 1.0)
	await _press_tug(minigame, 3, false)
	await _wait_physics(1)
	var mud := minigame.get_node("Mud") as AnimatedSprite2D
	var won := [minigame.get(&"won"), minigame.get(&"playing"), mud.visible, mud.is_playing(), mud.position, (minigame.get_node("MudSound") as AudioStreamPlayer).playing, _tug_poses(minigame)]
	# A pull after the win counts for nothing.
	await get_tree().physics_frame
	minigame.get_node("Guests/Guest2").get(&"input").call(&"press", &"action")
	await _wait_physics(1)
	var pull: float = minigame.get(&"pull")
	var before := _coins()
	await _wait_seconds(TUG_WIN_TIME + 0.2)
	var places: Array = minigame.get(&"places")
	var coins: Array = []
	for n in 4:
		coins.append(_coins()[n] - before[n])
	_close(minigame)
	if muddy != [true, true]:
		return "a front guest pulled %.0f px should stand in the mud pit: %s" % [TUG_WIN, muddy]
	if won[0] != true or won[1] != true or not won[2] or not won[3] or won[4] != Vector2(TUG_FRONT_X[1] - TUG_WIN, TUG_STAND_Y) or not won[5]:
		return "a pull that moves the rope %.0f px should win, with dust and sfx_splash where the losing front guest stands: %s" % [TUG_WIN, won.slice(0, 6)]
	if won[6] != [&"cheer_down", &"slump_down", &"slump_down", &"cheer_down"]:
		return "the winners should cheer and the losers slump: %s" % [won[6]]
	if pull != -TUG_WIN:
		return "pulls after the win should count for nothing: pull %s" % pull
	if places != [1, 3, 3, 1] or coins != [7, 1, 1, 7]:
		return "%.1f s later the winners should share first, 7 coins each, and the others third, 1 each: %s, %s" % [TUG_WIN_TIME, places, coins]
	return ""


func test_s31_when_time_runs_out_the_knot_decides() -> Variant:
	var results: Array = []
	for pull in [-5.0, 0.0, 3.0]:
		_party().call(&"start")
		var minigame := await _start_scene(TUG_OF_WAR)
		if minigame == null:
			return "Tug of War should start"
		minigame.set(&"pull", pull)
		var before := _coins()
		minigame.call(&"end")
		await _wait_physics(1)
		var paid: Array = []
		for n in 4:
			paid.append(_coins()[n] - before[n])
		# The coins carry over from game to game, so the teams may change:
		# what each seat should get, from its team.
		var teams: Array = minigame.get(&"teams")
		var want: Array = []
		for n in 4:
			var first: bool = pull == 0.0 or teams[n] == (0 if pull < 0.0 else 1)
			want.append([1 if first else 3, 7 if first else 1, &"cheer_down" if first else &"slump_down"])
		var got: Array = []
		for n in 4:
			got.append([minigame.get(&"places")[n], paid[n], _tug_poses(minigame)[n]])
		results.append([teams, got, want])
		_close(minigame)
	for i in 3:
		if results[i][1] != results[i][2]:
			return "when the clock runs out with the knot %s, %s should win, cheering, and share first, 7 coins each, the others third, 1 each, slumping: teams %s, [place, coins, pose] by seat %s" % [["on team 0's side", "in the middle", "on team 1's side"][i], ["team 0", "both teams", "team 1"][i], results[i][0], results[i][1]]
	return ""


# The party seeds the next test plays Tug of War with. A seed fixes every
# CPU's draws, so the counts come out the same on every run; one seed drawn
# afresh each run missed the limits on about one run in twenty, and three
# seeds together keep the counts near the CPUs' usual ones.
const TUG_SEEDS: Array[int] = [1, 2, 3]


func test_s31_cpus_pull_near_the_beat() -> Variant:
	var tallies: Array = []
	for level in [1, 0]:
		var pulls := [0, 0]
		for party_seed in TUG_SEEDS:
			_party().call(&"start")
			_set_seed(party_seed)
			_party().call(&"set_cpu_level", level)
			var minigame := await _start_tug(true)
			if minigame == null:
				return "Tug of War should start"
			var last: Array = (minigame.get(&"scores") as Array).duplicate()
			for i in 600:
				await get_tree().physics_frame
				var now: Array = (minigame.get(&"scores") as Array).duplicate()
				for n in 4:
					var gained: int = now[n] - last[n]
					if gained == 1:
						pulls[0] += 1
					elif gained == 2:
						pulls[1] += 1
				last = now
			_close(minigame)
		tallies.append(pulls)
	_party().call(&"set_cpu_level", 1)
	var normal: Array = tallies[0]
	var easy: Array = tallies[1]
	# Pulls in each game of 10 s, on average over the seeds.
	var normal_pulls: float = float(normal[0] + normal[1]) / TUG_SEEDS.size()
	var easy_pulls: float = float(easy[0] + easy[1]) / TUG_SEEDS.size()
	var normal_in_time: float = float(normal[1]) / maxi(normal[0] + normal[1], 1)
	var easy_in_time: float = float(easy[1]) / maxi(easy[0] + easy[1], 1)
	if normal_pulls < 56.0 or normal_in_time < 0.65:
		return "four normal CPUs should pull on most beats, most of them on the beat: %.0f pulls in 10 s, %.0f%% on the beat" % [normal_pulls, normal_in_time * 100.0]
	if easy_in_time > 0.55 or easy_pulls >= normal_pulls:
		return "easy CPUs should pull less often and less in time: %.0f pulls in 10 s, %.0f%% on the beat, against %.0f" % [easy_pulls, easy_in_time * 100.0, normal_pulls]
	return ""


func test_s31_cpus_play_tug_of_war_and_either_team_wins() -> Variant:
	var wins := [0, 0]
	var all_teams: Array = []
	for party_seed in [3000, 3001, 3002, 3003, 3004, 3005]:
		_party().call(&"start")
		_set_seed(party_seed)
		for n in 4:
			_party().call(&"add_coins", n, (party_seed * 7 + n * 13) % 31)
		var minigame := await _start_tug(true)
		if minigame == null:
			return "Tug of War should start"
		await _wait_for(func() -> bool: return not minigame.get(&"playing"), 31.0)
		var teams: Array = minigame.get(&"teams")
		var places: Array = minigame.get(&"places")
		all_teams.append(teams)
		_close(minigame)
		if places.is_empty():
			return "a game of CPUs should end"
		if places[teams.find(0)] == 1 and places[teams.find(1)] != 1:
			wins[0] += 1
		elif places[teams.find(1)] == 1 and places[teams.find(0)] != 1:
			wins[1] += 1
	if wins[0] == 0 or wins[1] == 0:
		return "over six games of CPUs, each team should win some: %d and %d" % wins
	if all_teams.count(all_teams[0]) == all_teams.size():
		return "as the coins change, the teams should change: %s" % [all_teams]
	return ""


# Starts Tug of War as _start_scene() does, but sets the song's delay to 0
# as soon as Go! has measured it, so a game of CPUs plays the same on each
# run: headless, the time to the next mix changes from run to run. Puts
# what Go! measured, what the AudioServer gives at that moment and the
# song's playback position then in measured. Headless, the position moves
# only as the dummy driver mixes, in real time, but it starts a few mixes
# ahead, so a song left playing from the rules card is past 0.2 s.
func _start_tug(brains := false, measured: Array = []) -> Node2D:
	var minigame := await _open_scene(TUG_OF_WAR, brains)
	minigame.connect(&"started", func() -> void:
		measured.append(minigame.get(&"delay"))
		measured.append(AudioServer.get_time_to_next_mix() + AudioServer.get_output_latency())
		measured.append((minigame.get_node("Music") as AudioStreamPlayer).get_playback_position())
		minigame.set(&"delay", 0.0))
	if await _wait_for(func() -> bool: return minigame.get(&"playing"), CPU_WAIT + GO_AFTER + 0.5):
		return minigame
	_close(minigame)
	return null


# Presses seat n's Action on the next physics step that is on the beat, or
# well off it, as Tug of War will judge it: the minigame adds the step to
# the song's time before it reads the presses. Returns that time.
func _press_tug(minigame: Node, n: int, in_time: bool) -> float:
	var input: Object = minigame.get_node("Guests/Guest%d" % (n + 1)).get(&"input")
	for i in 120:
		await get_tree().physics_frame
		var heard: float = minigame.call(&"heard_time") + 1.0 / 60.0
		var off := _tug_off_beat(heard)
		if (in_time and off < 0.02) or (not in_time and off > 0.15):
			input.call(&"press", &"action")
			return heard
	return -1.0


# How far a moment of the song is from the nearest beat, in seconds.
func _tug_off_beat(time: float) -> float:
	var into := fposmod(time, TUG_BEAT)
	return minf(into, TUG_BEAT - into)


# Each guest's x in Tug of War, by seat.
func _tug_xs(minigame: Node) -> Array:
	var out: Array = []
	for n in 4:
		out.append((minigame.get_node("Guests/Guest%d" % (n + 1)) as Node2D).position.x)
	return out


# Each guest's animation in Tug of War, by seat.
func _tug_poses(minigame: Node) -> Array:
	var out: Array = []
	for n in 4:
		out.append(minigame.get_node("Guests/Guest%d/Doll/Body" % (n + 1)).get(&"animation"))
	return out


const TOWER_HOP := "res://scenes/minigames/tower_hop.tscn"
const TOWER_HOP_DATA := "res://data/minigames/tower_hop.tres"
const TOWER_GUEST := "res://scenes/tower_guest.tscn"
# Tower Hop's numbers, as scripts/tower_hop.gd and tower_guest.gd have them.
const TOWER_SOURCE := 7
const TOWER_FLOOR := 160.0
const TOWER_LEVEL := 32.0
const TOWER_RING_TIME := 1.0
const TOWER_DROP_TIME := 0.25
const TOWER_LAND_TIME := 0.12
const TOWER_SPOTS := [136.0, 152.0, 168.0, 184.0]
const PLANKS_BIT := 4


func test_s32_tower_hop_has_its_data_and_scene() -> Variant:
	var data := load(TOWER_HOP_DATA) as Resource
	if data == null:
		return "data/minigames/tower_hop.tres should load"
	var fields := [data.get(&"id"), data.get(&"display_name"), data.get(&"kind"), data.get(&"action"), data.get(&"time"), data.get(&"scene")]
	if fields != ["tower_hop", "Tower Hop", 0, "Jump", 40.0, TOWER_HOP]:
		return "Tower Hop's data should be tower_hop, Tower Hop, free-for-all, Jump, 40 s and its scene: %s" % [fields]
	if str(data.get(&"rules")).length() > RULES_MAX:
		return "Tower Hop's rules should fit the card: %d letters at most" % RULES_MAX
	if ProjectSettings.get_setting("layer_names/2d_physics/layer_3") != "planks":
		return "2D physics layer 3 should be named planks in the Project Settings"
	_party().call(&"start")
	var minigame := await _open_scene(TOWER_HOP)
	var tower := minigame.get_node_or_null("Tower") as TileMapLayer
	var bell := minigame.get_node_or_null("Bell") as Node2D
	var gates := [minigame.get_node_or_null("Gates/Left"), minigame.get_node_or_null("Gates/Right")]
	if tower == null or bell == null or gates.has(null) or minigame.get_node_or_null("Scaffold") == null:
		_close(minigame)
		return "the scene should have Scaffold, Tower, Gates/Left, Gates/Right and Bell"
	var rows: Dictionary = {}
	for cell in tower.get_used_cells():
		var tile := tower.get_cell_tile_data(cell)
		if tower.get_cell_source_id(cell) == TOWER_SOURCE and tile.get_collision_polygons_count(1) > 0:
			if not rows.has(cell.y):
				rows[cell.y] = []
			(rows[cell.y] as Array).append(cell.x)
	for row: int in rows:
		(rows[row] as Array).sort()
	var one_way := []
	var layer := [tower.tile_set.get_physics_layer_collision_layer(1), tower.tile_set.get_physics_layer_collision_mask(1)]
	var plank := tower.get_cell_tile_data(Vector2i(9, 6))
	if plank != null and plank.get_collision_polygons_count(1) > 0:
		one_way = [plank.is_collision_polygon_one_way(1, 0), plank.get_collision_polygon_points(1, 0)]
	var gate_shapes: Array = []
	for gate: Node2D in gates:
		var shape := gate.get_node("Shape") as CollisionShape2D
		gate_shapes.append([gate.position, shape.one_way_collision, shape.one_way_collision_direction])
	var bell_at := bell.position
	var bell_sound := bell.get_node_or_null("Sound") as AudioStreamPlayer
	var bell_parts := bell_sound != null and bell_sound.bus == &"SFX" and bell.get_node_or_null("Left") is AnimatedSprite2D and bell.get_node_or_null("Right") is AnimatedSprite2D
	var edges := [minigame.get_node("Edges/Left").get(&"shape").get(&"distance"), minigame.get_node("Edges/Right").get(&"shape").get(&"distance"), minigame.get_node("Edges/Bottom").get(&"shape").get(&"distance")]
	_close(minigame)
	var want_rows := {8: [8, 9, 10, 11], 6: [5, 6, 7, 8, 9, 10, 11, 12, 13, 14], 4: [5, 6, 13, 14], 3: [8, 9, 10, 11]}
	if rows != want_rows:
		return "the planks should be level 1 in the middle (row 8, columns 8 to 11), level 2 wall to wall (row 6), level 3 by each wall (row 4, columns 5, 6, 13 and 14) and the platform in the middle, half a level higher (row 3), tiles_tower as source %d: %s" % [TOWER_SOURCE, rows]
	if layer != [PLANKS_BIT, 0]:
		return "the TileSet's second physics layer should put the planks on layer 3, planks, and look for nothing: %s" % [layer]
	if one_way != [true, PackedVector2Array([Vector2(-8, -8), Vector2(8, -8), Vector2(8, -3), Vector2(-8, -3)])]:
		return "a plank should be a one-way polygon, its top 5 px: %s" % [one_way]
	if gate_shapes != [[Vector2(120, 80), true, Vector2(1, 0)], [Vector2(200, 80), true, Vector2(-1, 0)]]:
		return "the gates should stand on level 2 at x 120 and 200, One Way Collision on, Left's direction (1, 0) and Right's (-1, 0): %s" % [gate_shapes]
	if bell_at != Vector2(160, 40) or not bell_parts:
		return "the Bell should stand over the platform at (160, 40), with a bell at each end, Left and Right, and Sound on SFX: %s, parts %s" % [bell_at, bell_parts]
	if edges != [72.0, -248.0, -TOWER_FLOOR]:
		return "the walls should stand at x 72 and 248 and the floor at y 160: %s" % [edges]
	return ""


func test_s32_the_frame_makes_each_guest_from_the_minigames_guest_scene() -> Variant:
	_party().call(&"join", KEYBOARD)
	_party().call(&"next_colour", 0, 1)
	_party().call(&"start")
	var hill := await _open_scene(KING_OF_THE_HILL)
	var above := hill.get_node("Guests/Guest1") as CharacterBody2D
	var hill_guest := [above.scene_file_path, above.motion_mode, (above.get_node("Shadow") as CanvasItem).visible]
	_close(hill)
	var minigame := await _open_scene(TOWER_HOP)
	var side: Array = []
	var looks: Array = []
	for n in 4:
		var guest := minigame.get_node("Guests/Guest%d" % (n + 1)) as CharacterBody2D
		side.append([guest.scene_file_path, guest.motion_mode, (guest.get_node("Shadow") as CanvasItem).visible, guest.collision_mask])
		looks.append([(guest.get(&"character") as Resource).get(&"id") == _party().call(&"character", n), guest.get(&"colour") == _party().call(&"colour", n)])
	_close(minigame)
	if hill_guest != ["res://scenes/guest.tscn", CharacterBody2D.MOTION_MODE_FLOATING, true]:
		return "a minigame whose Guest Scene is empty should make the guest seen from above: %s" % [hill_guest]
	for n in 4:
		if side[n] != [TOWER_GUEST, CharacterBody2D.MOTION_MODE_GROUNDED, false, 1 | PLANKS_BIT]:
			return "Tower Hop's guests should come from its Guest Scene, tower_guest.tscn: grounded, no shadow, colliding with the walls and the planks but not one another: P%d %s" % [n + 1, side[n]]
		if looks[n] != [true, true]:
			return "a side-view guest should be its seat's character in its seat's colour, as every guest is: P%d %s" % [n + 1, looks[n]]
	return ""


func test_s32_a_jump_rises_a_level_and_lands_on_the_plank_above() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(TOWER_HOP)
	if minigame == null:
		return "Tower Hop should start"
	var guest := minigame.get_node("Guests/Guest1") as CharacterBody2D
	var input: Object = guest.get(&"input")
	var landings := [0]
	guest.connect(&"landed", func() -> void: landings[0] += 1)
	await _wait_physics(3)
	var stood := [guest.position.round(), guest.is_on_floor()]
	input.call(&"press", &"action")
	await _wait_physics(1)
	var jump_sound: bool = guest.get_node("JumpSound").get(&"playing")
	var top := guest.position.y
	var land_sound := false
	for i in 60:
		await get_tree().physics_frame
		top = minf(top, guest.position.y)
		if landings[0] == 1 and not land_sound:
			land_sound = guest.get_node("LandSound").get(&"playing")
	var after := [guest.position.round(), guest.is_on_floor(), landings[0], (minigame.get(&"scores") as Array).duplicate()]
	_close(minigame)
	if stood[1] != true:
		return "a guest should stand on the floor at the start: %s" % [stood]
	if top < TOWER_FLOOR - 46.0 or top > TOWER_FLOOR - 36.0:
		return "a jump should rise about 40 px, its feet clearing the plank a level up: its top at y %.1f" % top
	if after[0] != Vector2(stood[0].x, TOWER_FLOOR - TOWER_LEVEL) or not after[1] or after[2] != 1:
		return "a guest under level 1 should come down on its plank, at y 128, and say it landed once: %s" % [after]
	if after[3] != [1, 0, 0, 0]:
		return "landing on level 1 should show 1 in the seat's corner: %s" % [after[3]]
	if not jump_sound or not land_sound:
		return "a jump should play sfx_jump and a landing sfx_land: %s, %s" % [jump_sound, land_sound]
	return ""


func test_s32_down_and_jump_drops_through_a_plank() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(TOWER_HOP)
	if minigame == null:
		return "Tower Hop should start"
	var guest := minigame.get_node("Guests/Guest1") as CharacterBody2D
	var input: Object = guest.get(&"input")
	guest.position = Vector2(152, TOWER_FLOOR - TOWER_LEVEL)
	await _wait_physics(5)
	var on_plank := [roundf(guest.position.y), guest.is_on_floor(), guest.call(&"on_plank")]
	input.set(&"steer", Vector2.DOWN)
	await _wait_physics(10)
	var down_only := roundf(guest.position.y)
	input.call(&"press", &"action")
	await _wait_physics(2)
	var through := guest.get_collision_mask_value(3)
	input.set(&"steer", Vector2.ZERO)
	await _wait_seconds(TOWER_DROP_TIME + 0.1)
	var back := guest.get_collision_mask_value(3)
	await _wait_physics(30)
	var fell := [roundf(guest.position.y), guest.is_on_floor(), guest.call(&"on_plank")]
	# On the floor, Down and Jump jumps.
	input.set(&"steer", Vector2.DOWN)
	input.call(&"press", &"action")
	await _wait_physics(10)
	input.set(&"steer", Vector2.ZERO)
	var floor_jump := guest.position.y
	_close(minigame)
	if on_plank != [TOWER_FLOOR - TOWER_LEVEL, true, true]:
		return "a guest put on level 1 should stand on its plank: %s" % [on_plank]
	if down_only != TOWER_FLOOR - TOWER_LEVEL:
		return "Down alone should not drop a guest: it is at y %.1f" % down_only
	if through or not back:
		return "Down and Jump should turn the planks off in the guest's mask for %.2f s, then on: off %s, back %s" % [TOWER_DROP_TIME, not through, back]
	if fell != [TOWER_FLOOR, true, false]:
		return "the guest should drop through the plank to the floor: %s" % [fell]
	if floor_jump > TOWER_FLOOR - 20.0:
		return "on the floor, with no plank to drop through, Down and Jump should jump: y %.1f" % floor_jump
	return ""


func test_s32_a_gate_lets_a_guest_through_one_way_only() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(TOWER_HOP)
	if minigame == null:
		return "Tower Hop should start"
	var guest := minigame.get_node("Guests/Guest1") as CharacterBody2D
	var input: Object = guest.get(&"input")
	var walks: Array = []
	for walk: Array in [[160.0, -1.0], [90.0, 1.0], [160.0, 1.0], [230.0, -1.0]]:
		guest.position = Vector2(walk[0], TOWER_FLOOR - 2.0 * TOWER_LEVEL)
		guest.velocity = Vector2.ZERO
		await _wait_physics(5)
		input.set(&"steer", Vector2(walk[1], 0.0))
		await _wait_seconds(1.0)
		input.set(&"steer", Vector2.ZERO)
		walks.append(roundf(guest.position.x))
	var ways := [minigame.call(&"gate_way", minigame.get_node("Gates/Left")), minigame.call(&"gate_way", minigame.get_node("Gates/Right"))]
	var can := [minigame.call(&"can_walk", 2, 160.0, 100.0), minigame.call(&"can_walk", 2, 100.0, 160.0), minigame.call(&"can_walk", 2, 160.0, 220.0), minigame.call(&"can_walk", 2, 220.0, 160.0), minigame.call(&"can_walk", 1, 100.0, 220.0)]
	_close(minigame)
	if walks[0] > 90.0 or walks[1] != 112.0:
		return "the left gate should let a guest through walking left and stop one walking right, at x 112: %s" % [walks]
	if walks[2] < 230.0 or walks[3] != 208.0:
		return "the right gate should let a guest through walking right and stop one walking left, at x 208: %s" % [walks]
	if ways != [-1.0, 1.0]:
		return "gate_way() should give the way each gate lets a guest through, the other way to its direction: %s" % [ways]
	if can != [true, false, true, false, true]:
		return "can_walk() should know which way each gate on level 2 lets a guest through, and that no gate stands on level 1: %s" % [can]
	return ""


func test_s32_reaching_the_bell_rings_it_and_ends_tower_hop() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(TOWER_HOP)
	if minigame == null:
		return "Tower Hop should start"
	var guest := minigame.get_node("Guests/Guest3") as CharacterBody2D
	var input: Object = guest.get(&"input")
	# Put a little above a plank, so they come down on it and say so.
	_put(minigame, 0, Vector2(136, TOWER_FLOOR - TOWER_LEVEL - 4.0))
	_put(minigame, 1, Vector2(232, TOWER_FLOOR - 3.0 * TOWER_LEVEL - 4.0))
	_put(minigame, 3, Vector2(160, TOWER_FLOOR - 2.0 * TOWER_LEVEL - 4.0))
	await _wait_physics(5)
	# P4 jumps straight up from level 2, under the platform: its head goes
	# through the platform, but its feet don't, so no bell.
	(minigame.get_node("Guests/Guest4").get(&"input") as Object).call(&"press", &"action")
	await _wait_seconds(0.8)
	var from_below: int = minigame.get(&"ringer")
	var timer_before := (minigame.get_node("Top/Screen/TimeLeft") as Control).visible
	guest.position = Vector2(96, TOWER_FLOOR - 3.0 * TOWER_LEVEL)
	await _wait_physics(5)
	input.call(&"press", &"action")
	input.set(&"steer", Vector2.RIGHT)
	var rang := await _wait_for(func() -> bool: return minigame.get(&"ringer") != -1, 1.0)
	input.set(&"steer", Vector2.ZERO)
	var at_ring := [minigame.get(&"ringer"), [(minigame.get_node("Bell/Left") as AnimatedSprite2D).animation, (minigame.get_node("Bell/Right") as AnimatedSprite2D).animation], (minigame.get_node("Bell/Sound") as AudioStreamPlayer).playing, minigame.get(&"playing")]
	var timer_after := (minigame.get_node("Top/Screen/TimeLeft") as Control).visible
	# P1 lands on the platform after: the bell stays P3's, and P1 is placed
	# by its level, 4.
	_put(minigame, 0, Vector2(176, TOWER_FLOOR - 3.5 * TOWER_LEVEL - 4.0))
	var before := _coins()
	await _wait_seconds(TOWER_RING_TIME - 0.3)
	var still: bool = minigame.get(&"playing")
	await _wait_for(func() -> bool: return not minigame.get(&"playing"), 0.6)
	await _wait_physics(1)
	var ended := [minigame.get(&"playing"), (minigame.get(&"scores") as Array).duplicate(), minigame.get(&"places"), minigame.get(&"ringer")]
	var paid: Array = []
	for n in 4:
		paid.append(_coins()[n] - before[n])
	_close(minigame)
	if from_below != -1:
		return "a guest jumping up from level 2 under the platform should not ring the bell: only landing on the platform does"
	if not rang or at_ring != [2, [&"ring", &"ring"], true, true]:
		return "a running jump from level 3 should reach the platform and ring both bells, with their sound: %s" % [at_ring]
	if not timer_before or timer_after:
		return "the timer should show while the guests climb and hide when the bell rings, as it stands over the platform's middle: %s, then %s" % [timer_before, timer_after]
	if not still or ended[0] != false:
		return "the minigame should end %.1f s after the bell rings: playing %s, then %s" % [TOWER_RING_TIME, still, ended[0]]
	if ended[3] != 2:
		return "the bell should stay rung by the first to land on the platform, P3, not P%d" % (int(ended[3]) + 1)
	if ended[1] != [4, 3, 5, 2] or ended[2] != [2, 3, 1, 4]:
		return "the ringer should be first, the rest placed by the highest level they stood on, the platform 4: scores %s, places %s" % [ended[1], ended[2]]
	if paid != [PAY[1], PAY[2], PAY[0], PAY[3]]:
		return "the places should pay %s: %s" % [PAY, paid]
	return ""


func test_s32_when_time_runs_out_the_highest_level_places() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(TOWER_HOP)
	if minigame == null:
		return "Tower Hop should start"
	_put(minigame, 1, Vector2(152, TOWER_FLOOR - 2.0 * TOWER_LEVEL - 4.0))
	_put(minigame, 2, Vector2(184, TOWER_FLOOR - 2.0 * TOWER_LEVEL - 4.0))
	await _wait_physics(10)
	# P3 drops back to the floor: its corner keeps its best.
	var guest := minigame.get_node("Guests/Guest3") as CharacterBody2D
	guest.set(&"position", Vector2(184, TOWER_FLOOR - 4.0))
	await _wait_physics(15)
	var fell: bool = guest.call(&"is_on_floor") and roundf(guest.position.y) == TOWER_FLOOR
	var scores := (minigame.get(&"scores") as Array).duplicate()
	minigame.call(&"end")
	await _wait_physics(1)
	var places: Array = minigame.get(&"places")
	var ringer: int = minigame.get(&"ringer")
	_close(minigame)
	if not fell:
		return "P3 should come down on the floor"
	if scores != [0, 2, 2, 0]:
		return "landing on level 2 should show 2, and a guest that falls should keep its best: %s" % [scores]
	if places != [3, 1, 1, 3] or ringer != -1:
		return "with nobody at the bell, the highest level should place, a level shared a place shared: places %s, ringer %d" % [places, ringer]
	return ""


func test_s32_the_jump_frames_follow_the_guest() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(TOWER_HOP)
	if minigame == null:
		return "Tower Hop should start"
	var guest := minigame.get_node("Guests/Guest1") as CharacterBody2D
	var body := guest.get_node("Doll/Body") as AnimatedSprite2D
	var input: Object = guest.get(&"input")
	input.set(&"steer", Vector2.LEFT)
	await _wait_physics(3)
	var walking := [body.animation, body.is_playing(), guest.get(&"facing")]
	input.set(&"steer", Vector2.ZERO)
	await _wait_physics(2)
	var standing := body.animation
	input.call(&"press", &"action")
	var seen: Array = []
	var landed_at := -1
	for i in 50:
		await get_tree().physics_frame
		var vy := guest.velocity.y
		var frame := body.frame if body.animation == &"jump_left" and not body.is_playing() else -1
		var want := 1 if vy < -60.0 else 3 if vy > 60.0 else 2
		if not guest.is_on_floor() and frame != want:
			seen.append([i, vy, body.animation, body.frame])
		if guest.is_on_floor() and landed_at == -1:
			landed_at = i
			seen.append(["landed", body.animation, body.frame, body.is_playing()])
	var idle := body.animation
	_close(minigame)
	if walking != [&"walk_left", true, "left"]:
		return "a guest walking left should face left and play walk_left: %s" % [walking]
	if standing != &"idle_left":
		return "a guest standing still should play idle for the way it faces: %s" % standing
	if landed_at == -1 or seen.size() != 1:
		return "in the air the guest should hold jump_left's frame 1 rising, 2 near the top and 3 falling: %s" % [seen]
	if seen[0] != ["landed", &"jump_left", 4, false] or idle != &"idle_left":
		return "landing should hold frame 4 for %.2f s, then idle: %s, then %s" % [TOWER_LAND_TIME, seen[0], idle]
	return ""


func test_s32_guests_pass_through_one_another() -> Variant:
	_party().call(&"start")
	var minigame := await _start_scene(TOWER_HOP)
	if minigame == null:
		return "Tower Hop should start"
	_put(minigame, 0, Vector2(120, TOWER_FLOOR))
	_put(minigame, 1, Vector2(140, TOWER_FLOOR))
	await _wait_physics(3)
	var input: Object = minigame.get_node("Guests/Guest1").get(&"input")
	input.set(&"steer", Vector2.RIGHT)
	await _wait_seconds(0.6)
	input.set(&"steer", Vector2.ZERO)
	var xs := [(minigame.get_node("Guests/Guest1") as Node2D).position.x, (minigame.get_node("Guests/Guest2") as Node2D).position.x]
	_close(minigame)
	if xs[0] < 160.0 or xs[1] != 140.0:
		return "P1's guest should walk through P2's, which stays put: %s" % [xs]
	return ""


func test_s32_the_start_spots_come_from_the_seed() -> Variant:
	var starts: Array = []
	for party_seed in [3000, 3001, 3002, 3003, 3000]:
		_party().call(&"start")
		_set_seed(party_seed)
		var minigame := await _open_scene(TOWER_HOP)
		var xs: Array = []
		for n in 4:
			xs.append((minigame.get_node("Guests/Guest%d" % (n + 1)) as Node2D).position.x)
		starts.append(xs)
		_close(minigame)
	for xs: Array in starts:
		var sorted := xs.duplicate()
		sorted.sort()
		if sorted != TOWER_SPOTS:
			return "the guests should start on the four spots, x %s, under level 1: %s" % [TOWER_SPOTS, xs]
	if starts[4] != starts[0]:
		return "the same seed should give the same start: %s, then %s" % [starts[0], starts[4]]
	var differ := 0
	for i in range(1, 4):
		if starts[i] != starts[0]:
			differ += 1
	if differ == 0:
		return "other seeds should start the seats on other spots: %s" % [starts]
	return ""


func test_s32_a_cpu_runs_and_jumps_across_the_gap() -> Variant:
	_party().call(&"start")
	_party().call(&"set_cpu_level", NORMAL)
	var minigame := await _open_scene(TOWER_HOP, true)
	_only_brain(minigame, 0)
	if not await _wait_for(func() -> bool: return minigame.get(&"playing"), CPU_WAIT + GO_AFTER + 0.5):
		_close(minigame)
		return "Tower Hop should start"
	_put(minigame, 0, Vector2(88, TOWER_FLOOR - 3.0 * TOWER_LEVEL))
	var guest := minigame.get_node("Guests/Guest1") as CharacterBody2D
	guest.velocity = Vector2.ZERO
	var brain := minigame.get_node("Brain1")
	await _wait_physics(2)
	var took_off := Vector2.ZERO
	var plan: Array = []
	for i in 90:
		await get_tree().physics_frame
		# The plan it jumped by, as its guest leaves the plank.
		if took_off == Vector2.ZERO and not guest.is_on_floor():
			took_off = guest.position
			plan = [roundf((brain.get(&"goal") as Vector2).x), brain.get(&"way"), brain.get(&"found")]
		if minigame.get(&"ringer") != -1:
			break
	var ringer: int = minigame.get(&"ringer")
	_close(minigame)
	if plan != [104.0, 1.0, true]:
		return "on level 3 a CPU should plan a running jump from x 104, the plank's last tile, to the right: goal, way, found %s" % [plan]
	if absf(took_off.x - 104.0) > 5.0:
		return "the CPU should jump from x 104: it jumped from %s" % [took_off]
	if ringer != 0:
		return "the CPU should land on the platform and ring the bell within 1.5 s"
	return ""


func test_s32_an_easy_cpu_waits_longer_before_a_jump() -> Variant:
	# From Go! to the first jump, and from landing on level 1 to jumping on
	# to level 2, straight up, with no walk between, for each guest.
	var waits: Array = [[], []]
	for level in [EASY, NORMAL]:
		for party_seed in [3000, 3001]:
			_party().call(&"start")
			_set_seed(party_seed)
			_party().call(&"set_cpu_level", level)
			var minigame := await _start_scene(TOWER_HOP, true)
			if minigame == null:
				return "Tower Hop should start"
			var landed := [0, 0, 0, 0]
			var jumps := [0, 0, 0, 0]
			for step in 300:
				await get_tree().physics_frame
				if jumps == [2, 2, 2, 2]:
					break
				for n in 4:
					var guest := minigame.get_node("Guests/Guest%d" % (n + 1)) as CharacterBody2D
					var level_now: int = minigame.call(&"level_at", guest.position.y)
					if jumps[n] == 1 and guest.is_on_floor() and level_now == 1 and landed[n] == -1:
						landed[n] = step
					elif jumps[n] < 2 and not guest.is_on_floor() and landed[n] >= 0 and guest.velocity.y < 0.0:
						(waits[level] as Array).append((step - landed[n]) / 60.0)
						landed[n] = -1
						jumps[n] += 1
			_close(minigame)
	if (waits[EASY] as Array).size() != 16 or (waits[NORMAL] as Array).size() != 16:
		return "each CPU should jump from the floor, land on level 1 and jump on to level 2: %s" % [waits]
	# Each wait is drawn from the whole range: some near each end.
	var ranges := [[0.75, 1.15], [0.4, 0.7]]
	for level in [EASY, NORMAL]:
		var low: float = ranges[level][0]
		var high: float = ranges[level][1]
		var shortest: float = (waits[level] as Array).min()
		var longest: float = (waits[level] as Array).max()
		if shortest < low or longest > high + 0.05 or shortest > low + 0.1 or longest < high - 0.1:
			return "%s CPU should wait %.2f to %.2f s before each jump, its first too: %s" % [["an easy", "a normal"][level], low, high, waits[level]]
	return ""


func test_s32_cpus_climb_tower_hop_and_any_seat_can_win() -> Variant:
	var times: Array = [0.0, 0.0]
	var ringers: Array = []
	for level in [EASY, NORMAL]:
		for party_seed in [3000, 3001, 3002, 3003, 3004, 3005, 3006, 3007]:
			_party().call(&"start")
			_set_seed(party_seed)
			_party().call(&"set_cpu_level", level)
			var minigame := await _start_scene(TOWER_HOP, true)
			if minigame == null:
				return "Tower Hop should start"
			var steps := 0
			while minigame.get(&"ringer") == -1 and steps < 900:
				await get_tree().physics_frame
				steps += 1
			var ringer: int = minigame.get(&"ringer")
			_close(minigame)
			if ringer == -1:
				return "four %s CPUs should ring the bell within 15 s" % ["easy", "normal"][level]
			times[level] += steps / 60.0 / 8.0
			if level == NORMAL:
				ringers.append(ringer)
	if times[NORMAL] > 4.5 or times[EASY] > 6.5 or times[EASY] < times[NORMAL] + 1.0:
		return "normal CPUs should ring the bell in about 4 s, and easy ones about 1.5 s later: %.2f and %.2f s" % [times[NORMAL], times[EASY]]
	var seats := 0
	for n in 4:
		if ringers.has(n):
			seats += 1
	if seats < 3:
		return "over eight games of normal CPUs, the start drawn from the seed, at least three seats should ring the bell: %s" % [ringers]
	return ""


func _out_of_the_field(minigame: Node, seats: Array) -> void:
	for n: int in seats:
		_put(minigame, n, Vector2(28, 70 + 30 * n))


# Notes the errors the engine logs while it is added, such as an
# AnimatedSprite2D asked for an animation its sheet hasn't.
class _Errors extends Logger:
	var seen: Array[String] = []

	func _log_error(_function: String, _file: String, _line: int, code: String,
			rationale: String, _editor_notify: bool, _error_type: int,
			_script_backtraces: Array[ScriptBacktrace]) -> void:
		seen.append(rationale if rationale != "" else code)


# Puts seats' guests below the grass where fruit lands, out of reach.
func _off_the_grass(minigame: Node, seats: Array) -> void:
	for n: int in seats:
		_put(minigame, n, Vector2(64 * n, 170))


# P1 shakes the tree, and the fruit falls.
func _shake_and_land(minigame: Node) -> void:
	await _tap_key(KEY_F)
	await _wait_for(func() -> bool: return (minigame.get(&"falling") as Array).is_empty(), FRUIT_FALL + 0.2)


# The spot and kind of each of the first eight fruit a party seed drops.
func _fruit_with_seed(party_seed: int) -> Array:
	_party().call(&"start")
	_set_seed(party_seed)
	var minigame := await _start_scene(FRUIT_BASKET)
	if minigame == null:
		return []
	_off_the_grass(minigame, [1, 2, 3])
	var out: Array = []
	var next := minigame.get_node("Next") as Node2D
	for i in 8:
		var kind: int = minigame.get(&"next_kind")
		var ringed: bool = next.position == minigame.get(&"next_spot") and next.get(&"colour") == (ROTTEN_RING if kind == ROTTEN else Color.WHITE)
		out.append([minigame.get(&"next_spot"), kind, ringed])
		minigame.call(&"shake")
		await _wait_for(func() -> bool: return (minigame.get_node("ShakeTimer") as Timer).is_stopped(), SHAKE_COOLDOWN + 0.1)
	_close(minigame)
	return out

# Paint the Plaza once it plays, its guests moved off the plaza before Go!
# so they paint nothing till the test puts them on it. Every CPU's brain is
# taken out but seat brain's (-1: all of them).
func _start_plaza(brain := -1) -> Node2D:
	var minigame := await _open_scene(PAINT_THE_PLAZA, true)
	_only_brain(minigame, brain)
	_out_of_the_plaza(minigame, [0, 1, 2, 3])
	if await _wait_for(func() -> bool: return minigame.get(&"playing"), CPU_WAIT + GO_AFTER + 0.5):
		return minigame
	_close(minigame)
	return null


# Puts seats' guests on the grass above the plaza, where they paint nothing.
func _out_of_the_plaza(minigame: Node, seats: Array) -> void:
	for n: int in seats:
		_put(minigame, n, Vector2(40 + 80 * n, 42))

# The minigame frame with data of its own: a test minigame lasting a given
# time, as the current scene, so it can change scenes as it does in the game.
func _open_minigame(time: float, rules := "Score to win.") -> Node2D:
	var data := (load(DATA_SCRIPT) as GDScript).new() as Resource
	data.set(&"id", "test")
	data.set(&"display_name", "Test Game")
	data.set(&"rules", rules)
	data.set(&"time", time)
	var minigame := (load(MINIGAME_SCENE) as PackedScene).instantiate() as Node2D
	minigame.set(&"data", data)
	get_tree().root.add_child(minigame)
	get_tree().current_scene = minigame
	await _wait_physics(2)
	return minigame


# Whether each seat's guest is there, on its spot, as its seat's character
# in its seat's colour, taking no input yet.
func _check_guests(minigame: Node) -> String:
	var guests := minigame.get_node("Guests").get_children()
	if guests.size() != 4:
		return "the minigame should make a guest for each seat, not %d" % guests.size()
	for n in 4:
		var guest := guests[n] as Node2D
		var spot := minigame.get_node("Spots").get_child(n) as Node2D
		var character := guest.get(&"character") as Resource
		if guest.name != "Guest%d" % (n + 1) or guest.position != spot.position:
			return "seat %d's guest should be Guest%d, on Spots' %s" % [n + 1, n + 1, spot.name]
		if character == null or character.get(&"id") != _party().call(&"character", n):
			return "Guest%d should be seat %d's character, %s" % [n + 1, n + 1, _party().call(&"character", n)]
		if guest.get(&"colour") != _party().call(&"colour", n):
			return "Guest%d should be in seat %d's colour" % [n + 1, n + 1]
		if guest.get(&"device") != NOBODY:
			return "Guest%d should take no input before Go!" % (n + 1)
	return ""


func _card_text(minigame: Node, label: String) -> String:
	return (minigame.get_node("%s/Lines/%s" % [CARD, label]) as Label).text


func _ready_seats(card: Node) -> Array:
	var out: Array = []
	for n in 4:
		out.append(card.call(&"is_seat_ready", n))
	return out


func _ready_ticks(minigame: Node) -> Array:
	var out: Array = []
	for n in 4:
		out.append((minigame.get_node("%s/Lines/Seats/Seat%d/Ready" % [CARD, n + 1]) as Control).visible)
	return out


# Each row of the card: its button's device, or "cpu" when the robot shows.
func _row_devices(minigame: Node) -> Array:
	var out: Array = []
	for n in 4:
		var row := "%s/Lines/Seats/Seat%d/" % [CARD, n + 1]
		var button := minigame.get_node(row + "Button") as Control
		if button.visible:
			out.append(button.get(&"device"))
		elif (minigame.get_node(row + "Cpu") as Control).visible:
			out.append("cpu")
		else:
			out.append("none")
	return out


# Which frame of the countdown's sheet shows: 0 to 2 for 3 to 1, 3 for Go!
func _count_frame(number: TextureRect) -> int:
	return int((number.texture as AtlasTexture).region.position.x / 64.0)


func _time_left(minigame: Node) -> String:
	return (minigame.get_node("Top/Screen/TimeLeft/Line/Seconds") as Label).text


# Each row of the results, from the top: its medal's place, its seat and
# its coins.
func _result_rows(minigame: Node) -> Array:
	var out: Array = []
	for row in minigame.get_node(ROWS).get_children():
		var medal := (row.get_node("Place") as TextureRect).texture as AtlasTexture
		out.append([int(medal.region.position.x / 32.0) + 1, (row.get_node("Number") as Label).text,
				(row.get_node("Coins") as Label).text])
	return out


func _scene_path() -> String:
	var scene := get_tree().current_scene
	return scene.scene_file_path if scene != null else ""


func _devices() -> Array:
	var out: Array = []
	for n in 4:
		out.append(_party().call(&"device", n))
	return out


func _coins() -> Array:
	var out: Array = []
	for n in 4:
		out.append(_party().call(&"coins", n))
	return out


func _party() -> Node:
	return get_tree().root.get_node("Party")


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


# A key pressed and let go, as a player taps it. Input passes the events on
# once a frame, so the test waits frames, not physics steps: several physics
# steps can run in one frame.
func _tap_key(physical: Key) -> void:
	_key(physical, true)
	await _wait_frames(2)
	_key(physical, false)
	_held_keys.erase(physical)
	await _wait_frames(2)


func _tap_button(device: int, button: JoyButton) -> void:
	_button(device, button, true)
	await _wait_frames(2)
	_button(device, button, false)
	_held_buttons.erase(Vector2i(device, button))
	await _wait_frames(2)


func _key(physical: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.device = KEYBOARD
	event.physical_keycode = physical
	event.keycode = physical
	event.pressed = pressed
	Input.parse_input_event(event)
	if pressed and not _held_keys.has(physical):
		_held_keys.append(physical)


func _button(device: int, button: JoyButton, pressed: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.device = device
	event.button_index = button
	event.pressed = pressed
	Input.parse_input_event(event)
	if pressed and not _held_buttons.has(Vector2i(device, button)):
		_held_buttons.append(Vector2i(device, button))


# Lets go of every key and button sent down, and waits for Input to take it
# in.
func _let_go() -> void:
	for key in _held_keys:
		_key(key, false)
	for button in _held_buttons:
		_button(button.x, button.y as JoyButton, false)
	_held_keys.clear()
	_held_buttons.clear()
	await _wait_physics(2)


func _wait_frames(frames: int) -> void:
	for i in frames:
		await get_tree().process_frame


# Waits for a process frame first: a press is only read when the next frame
# starts, and several physics steps can run before it does.
func _wait_physics(frames: int) -> void:
	await get_tree().process_frame
	for i in frames:
		await get_tree().physics_frame


# Frees a node the test opened, unless the game has freed it already, as a
# change of scene does. (A freed node can't be passed as a Node.)
func _close(node: Variant) -> void:
	if is_instance_valid(node):
		if get_tree().current_scene == node:
			get_tree().current_scene = null
		(node as Node).free()


# Free Play as the current scene, so it can change scenes as in the game.
func _open_free_play() -> Node:
	var free_play := (load(FREE_PLAY_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(free_play)
	get_tree().current_scene = free_play
	await _wait_frames(2)
	return free_play


# Puts test minigames in Free Play's list in place of the real ones, and
# shows the first.
func _fake_minigames(free_play: Node, count: int) -> void:
	var list: Array = free_play.get(&"minigames")
	list.clear()
	for n in count:
		var data := (load(DATA_SCRIPT) as GDScript).new() as Resource
		data.set(&"id", "test_%d" % n)
		data.set(&"display_name", "Test %d" % n)
		data.set(&"kind", n % 3)
		data.set(&"rules", "Rules for test %d." % n)
		data.set(&"time", 30 + n)
		data.set(&"scene", KING_OF_THE_HILL)
		list.append(data)
	free_play.set(&"at", 0)
	free_play.call(&"show_minigame")


# Whether Free Play shows a minigame's name, kind, rules and time.
func _check_free_play(free_play: Node, data: Resource) -> String:
	var shown: Array[String] = [(free_play.get_node("Layout/Top/Name") as Label).text]
	for line in ["Kind", "Rules", "Time"]:
		shown.append((free_play.get_node(CARD_LINES.path_join(line)) as Label).text)
	var want: Array[String] = [str(data.get(&"display_name")), str(data.call(&"kind_name")),
			str(data.get(&"rules")), "%d seconds" % int(data.get(&"time"))]
	if shown != want:
		return "Free Play should show the name, kind, rules and time %s, not %s" % [want, shown]
	return ""


# King of the Hill as the current scene, with the party as it stands.
func _open_hill() -> Node2D:
	return await _open_scene(KING_OF_THE_HILL)


# King of the Hill with CPUs alone, once it plays; null if it never starts.
func _start_hill() -> Node2D:
	var minigame := await _open_hill()
	if await _wait_for(func() -> bool: return minigame.get(&"playing"), CPU_WAIT + GO_AFTER + 0.5):
		return minigame
	_close(minigame)
	return null


# Stands seat n's guest at a place: the hill sees it there after the next
# physics step.
func _put(minigame: Node, n: int, at: Vector2) -> void:
	(minigame.get_node("Guests/Guest%d" % (n + 1)) as Node2D).position = at


func _corner_points(minigame: Node, n: int) -> String:
	return (minigame.get_node((CORNER + "/Points/Count") % (n + 1)) as Label).text


# For each corner: whether its coins row shows, and whether its points row
# does.
func _corner_rows(minigame: Node) -> Array:
	var out: Array = []
	for n in 4:
		var lines := minigame.get_node(CORNER % (n + 1))
		out.append([(lines.get_node("Score") as CanvasItem).visible, (lines.get_node("Points") as CanvasItem).visible])
	return out


# A minigame's scene as the current scene, with the party as it stands.
# A minigame's scene as the current scene. From step 24 each seat has a
# brain; unless the test asks for them, they are taken out, so the CPUs'
# guests stand still and the test moves them itself.
func _open_scene(path: String, brains := false) -> Node2D:
	var minigame := (load(path) as PackedScene).instantiate() as Node2D
	get_tree().root.add_child(minigame)
	get_tree().current_scene = minigame
	if not brains:
		_only_brain(minigame, -1)
	await _wait_physics(2)
	return minigame


# A minigame with CPUs alone, once it plays; null if it never starts.
func _start_scene(path: String, brains := false) -> Node2D:
	var minigame := await _open_scene(path, brains)
	if await _wait_for(func() -> bool: return minigame.get(&"playing"), CPU_WAIT + GO_AFTER + 0.5):
		return minigame
	_close(minigame)
	return null


func _saves() -> Node:
	return get_tree().root.get_node("Saves")


func _set_seed(party_seed: int) -> void:
	(_saves().get(&"state") as Dictionary)["seed"] = party_seed


# The first five numbers a generator draws.
func _first_draws(rng: RandomNumberGenerator) -> Array[int]:
	var out: Array[int] = []
	for i in 5:
		out.append(rng.randi())
	return out


# Where each coin added to Coin Grab's Coins lands, as it is added.
func _record_coins(minigame: Node) -> Array[Vector2]:
	var spots: Array[Vector2] = []
	minigame.get_node("Coins").child_entered_tree.connect(func(coin: Node) -> void:
		spots.append((coin as Node2D).position))
	return spots


# The spots of the coins that fall in Coin Grab's first 2.5 s with a seed,
# optionally with a guest knocking coins loose meanwhile.
func _falls_with_seed(party_seed: int, knocks: bool) -> Array[Vector2]:
	_party().call(&"start")
	_set_seed(party_seed)
	var minigame := await _start_scene(COIN_GRAB)
	var falls: Array[Vector2] = []
	if minigame == null:
		return falls
	var spawn_timer := minigame.get_node("SpawnTimer") as Timer
	spawn_timer.timeout.connect(func() -> void:
		falls.append((minigame.get_node("Coins").get_children().back() as Node2D).position))
	if knocks:
		minigame.call(&"add_score", 3, 9)
	for i in 5:
		if knocks:
			minigame.get_node("Guests/Guest4").call(&"knock", Vector2.UP)
		await _wait_seconds(0.5)
	_close(minigame)
	return falls


# Last One Standing's raft: how many planks are whole.
func _whole_planks(raft: TileMapLayer) -> int:
	return raft.get_used_cells_by_id(LAKE_SOURCE, WHOLE_PLANK).size()


# Which ring of the raft a cell is in, from 0 at the edge.
func _ring(cell: Vector2i) -> int:
	return mini(mini(cell.x - RAFT_RECT.position.x, RAFT_RECT.end.x - 1 - cell.x),
			mini(cell.y - RAFT_RECT.position.y, RAFT_RECT.end.y - 1 - cell.y))


# How many planks are no longer whole in rings 0, 1 and 2.
func _changed_by_ring(raft: TileMapLayer) -> Array[int]:
	var out: Array[int] = [0, 0, 0]
	for y in range(RAFT_RECT.position.y, RAFT_RECT.end.y):
		for x in range(RAFT_RECT.position.x, RAFT_RECT.end.x):
			var cell := Vector2i(x, y)
			if raft.get_cell_atlas_coords(cell) != WHOLE_PLANK:
				out[mini(_ring(cell), 2)] += 1
	return out


# The planks Last One Standing cracks in its first 1.6 s with a seed, in
# order.
func _cracks_with_seed(party_seed: int) -> Array[Vector2i]:
	_party().call(&"start")
	_set_seed(party_seed)
	var minigame := await _start_scene(LAST_ONE)
	var order: Array[Vector2i] = []
	if minigame == null:
		return order
	var raft := minigame.get_node("Raft") as TileMapLayer
	# Connected after the minigame's own handler, so the plank has cracked.
	(minigame.get_node("CrackTimer") as Timer).timeout.connect(func() -> void:
		for cell in raft.get_used_cells_by_id(LAKE_SOURCE, CRACKED_PLANK):
			if not order.has(cell):
				order.append(cell))
	await _wait_seconds(CRACK_EVERY * 6 + 0.1)
	_close(minigame)
	return order


# The positions of a minigame's guests, seat by seat.
func _guest_spots(minigame: Node) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for guest in minigame.get_node("Guests").get_children():
		out.append((guest as Node2D).position)
	return out


# Takes out every CPU's brain but seat n's (-1: all of them), so the other
# CPUs' guests stand still.
func _only_brain(minigame: Node, n: int) -> void:
	for seat in 4:
		var brain := minigame.get_node_or_null("Brain%d" % (seat + 1))
		if seat != n and brain != null:
			brain.free()


# Each guest's pose in Quick Draw: the animation its doll's body plays.
func _draw_poses(minigame: Node) -> Array:
	var out: Array = []
	for n in 4:
		out.append(minigame.get_node("Guests/Guest%d/Doll/Body" % (n + 1)).get(&"animation"))
	return out


# Key set B's Action, Right Ctrl, tapped: a key the keyboard sends as 16,
# told apart by its location.
func _tap_right_ctrl() -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.device = KEYBOARD
		event.physical_keycode = KEY_CTRL
		event.keycode = KEY_CTRL
		event.location = KEY_LOCATION_RIGHT
		event.pressed = pressed
		Input.parse_input_event(event)
		await _wait_frames(2)
