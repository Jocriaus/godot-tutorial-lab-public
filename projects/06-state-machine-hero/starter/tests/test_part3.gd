# SPDX-License-Identifier: MIT
# Tests for Part 3 (steps 21 to 27): state machines everywhere, in the
# forest's objects, enemies and people, and in the level itself.
# They reach the game only through paths, node names and dynamic calls, so this
# file loads in the project as it stands after any step.
extends Node

const LEVEL_SCENE := "res://scenes/forest_1.tscn"
const LEVEL_2_SCENE := "res://scenes/forest_2.tscn"
const LEVEL_3_SCENE := "res://scenes/forest_3.tscn"
const LOG_SCENE := "res://scenes/falling_log.tscn"
const MAX_HEALTH := 5


# Things in forest_1 that act on the hero by themselves.
const ACTORS: PackedStringArray = ["Dummy", "FallingLog", "ThornTrap", "ThornTrap2",
		"ThornTrap3", "DoubleTrap", "Thornback", "Thornback2", "Hermit", "Shrine", "Berries"]


# The level in the tree, two physics frames later, when its bodies exist.
# Of the ACTORS, only those in `keep` stay: the dummy swings at whoever
# comes near, and a thornback charges.
func _open_level(keep: PackedStringArray = ["FallingLog", "ThornTrap", "ThornTrap2",
		"ThornTrap3", "DoubleTrap"], path := LEVEL_SCENE) -> Node2D:
	var level := (load(path) as PackedScene).instantiate() as Node2D
	for actor in ACTORS:
		var node := level.get_node_or_null(actor)
		if node != null and not actor in keep:
			level.remove_child(node)
			node.free()
	_run_is_on(level)
	add_child(level)
	_skip_intro(level)
	await _wait_physics(2)
	return level


# From step 26 a level the run isn't on sends the player on to the one it
# is on, so a test that opens a level puts the run there first.
func _run_is_on(level: Node) -> void:
	if level.get("number") != null:
		(get_node("/root/Saves").get(&"state") as Dictionary)["level"] = level.get("number")


# The step the project stands at: the runner's --up-to, or 99 when finished.
func _step() -> int:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--up-to="):
			return arg.trim_prefix("--up-to=").to_int()
	return 99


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


func _game() -> Node:
	return get_node("/root/Game")


func _state(hero: Node) -> String:
	return (hero.get_node("StateLabel") as Label).text.to_upper()


# Step 21: a falling log -----------------------------------------------------

const LOG_STATES: PackedStringArray = ["STILL", "SHAKING", "FALLING", "GONE", "BACK"]


func _log_state(falling_log: Node) -> String:
	return LOG_STATES[falling_log.get("state")]


func test_s21_the_log_is_an_enum_machine() -> Variant:
	if not ResourceLoader.exists(LOG_SCENE):
		return "%s is missing" % LOG_SCENE
	var falling_log := (load(LOG_SCENE) as PackedScene).instantiate()
	var script := falling_log.get_script() as Script
	var states: Variant = null if script == null else script.get_script_constant_map().get("LogState")
	var err := ""
	if not falling_log is AnimatableBody2D:
		err = "the log's root is a %s; expected an AnimatableBody2D" % falling_log.get_class()
	elif not states is Dictionary or PackedStringArray((states as Dictionary).keys()) != LOG_STATES:
		err = "falling_log.gd needs enum LogState { STILL, SHAKING, FALLING, GONE, BACK }"
	elif not "state" in falling_log:
		err = "falling_log.gd needs a 'state' variable holding the LogState it is in"
	falling_log.free()
	if err != "":
		return err
	var level := (load(LEVEL_SCENE) as PackedScene).instantiate() as Node2D
	var in_level := level.get_node_or_null("FallingLog") as Node2D
	var found := in_level != null
	var where := in_level.position if found else Vector2.ZERO
	level.free()
	if not found:
		return "forest_1 needs the log: an instance of falling_log.tscn named FallingLog"
	if where != Vector2(248, 128):
		return "the log is at %s; expected (248, 128), across the pit" % where
	return ""


# Puts the hero on the log and follows the log for six seconds. Returns the
# order of its states, how long each lasted, whether the hero stood on it the
# whole time it shook, and the hero's state just after it dropped; or an
# "error" when the level has no log yet.
func _ride_the_log() -> Dictionary:
	var level := await _open_level()
	var hero := level.get_node("Hero") as CharacterBody2D
	var falling_log := level.get_node_or_null("FallingLog") as Node2D
	if falling_log == null or not "state" in falling_log:
		level.free()
		return {"error": "forest_1 needs the log from falling_log.tscn, named FallingLog"}
	var start := falling_log.position
	hero.position = Vector2(248, 120)
	var seen := {"order": [], "times": {}, "held": true, "hero_after_drop": "",
			"deepest": 0.0, "back_where": Vector2.ZERO, "back_solid": false,
			"gone_visible": true}
	var last := ""
	var time := 0.0
	for i in 360:
		await get_tree().physics_frame
		time += 1.0 / 60.0
		var now := _log_state(falling_log)
		if now != last:
			(seen["order"] as Array).append(now)
			seen["times"][now] = time
			last = now
		if now == "SHAKING" and not (hero.is_on_floor() and absf(hero.position.y - 128.0) < 1.0):
			seen["held"] = false
		if now == "FALLING":
			seen["deepest"] = maxf(seen["deepest"], falling_log.position.y - start.y)
			if seen["hero_after_drop"] == "" and falling_log.get("time_in_state") > 0.05:
				seen["hero_after_drop"] = _state(hero)
		if now == "GONE":
			seen["gone_visible"] = falling_log.visible
	seen["back_where"] = falling_log.position
	seen["back_solid"] = not (falling_log.get_node("Shape") as CollisionShape2D).disabled
	level.free()
	_game().call("set_health", MAX_HEALTH)
	return seen


func test_s21_the_log_shakes_drops_and_grows_back() -> Variant:
	var seen := await _ride_the_log()
	if seen.has("error"):
		return seen["error"]
	var order: Array = seen["order"]
	if order != ["STILL", "SHAKING", "FALLING", "GONE", "BACK", "STILL"]:
		return "with the hero on it the log went %s; expected STILL, SHAKING, FALLING, GONE, BACK, STILL" % ", ".join(order)
	var times: Dictionary = seen["times"]
	var shook: float = times["FALLING"] - times["SHAKING"]
	var gone: float = times["BACK"] - times["GONE"]
	var back: float = times["STILL"] - times["BACK"]
	if absf(shook - 0.5) > 0.05 or absf(gone - 2.0) > 0.05 or absf(back - 0.3) > 0.05:
		return "the log shook %.2f s, was gone %.2f s and grew back in %.2f s; expected 0.5, 2 and 0.3" % [shook, gone, back]
	if seen["deepest"] < 195.0:
		return "the log fell only %.0f px; expected 200 before it is gone" % seen["deepest"]
	if seen["gone_visible"]:
		return "the log is still drawn while GONE: hide it"
	if seen["back_where"] != Vector2(248, 128) or not seen["back_solid"]:
		return "after growing back the log is at %s, solid %s; expected (248, 128) and solid" % [seen["back_where"], seen["back_solid"]]
	return ""


func test_s21_the_log_holds_the_hero_until_it_drops() -> Variant:
	var seen := await _ride_the_log()
	if seen.has("error"):
		return seen["error"]
	if not seen["held"]:
		return "the hero didn't stand still on the log while it shook"
	if seen["hero_after_drop"] != "FALL":
		return "just after the log dropped the hero was in %s; expected FALL: switch the log's Shape off as it falls" % seen["hero_after_drop"]
	return ""


# Step 22: thorn traps from a table -----------------------------------------

const TRAP_SCENE := "res://scenes/thorn_trap.tscn"
# Each row file: its name, time, whether it hurts. Its animation is its file name.
const TRAP_ROWS := {
	"hidden": ["Hidden", 1.2, false],
	"warning": ["Warning", 0.4, false],
	"out": ["Out", 0.6, true],
	"retract": ["Retract", 0.2, false],
}
# The sound each row plays as it begins, by file name; "" for none.
const TRAP_SOUNDS := {"hidden": "", "warning": "sfx_trap_warn", "out": "sfx_trap_out", "retract": ""}


func test_s22_trap_states_are_rows_of_data() -> Variant:
	for file: String in TRAP_ROWS:
		var path := "res://data/traps/%s.tres" % file
		if not ResourceLoader.exists(path):
			return "%s is missing: a TrapPhase row" % path
		var row := load(path)
		var want: Array = TRAP_ROWS[file]
		var have := [String(row.get("name")), row.get("time"), row.get("hurts"), String(row.get("animation"))]
		if have[0] != want[0] or not is_equal_approx(have[1], want[1]) or have[2] != want[2] or have[3] != file:
			return "%s holds %s; expected %s" % [path, have, want + [file]]
		var sound := row.get("sound") as AudioStream
		var heard := "" if sound == null else sound.resource_path.get_file().get_basename()
		if heard != TRAP_SOUNDS[file]:
			return "%s's Sound is '%s'; expected '%s'" % [path, heard, TRAP_SOUNDS[file]]
	if not ResourceLoader.exists(TRAP_SCENE):
		return "%s is missing" % TRAP_SCENE
	var trap := (load(TRAP_SCENE) as PackedScene).instantiate()
	var names := (trap.get("phases") as Array).map(func(r: Resource) -> String: return String(r.get("name")))
	trap.free()
	if names != ["Hidden", "Warning", "Out", "Retract"]:
		return "the trap's Phases are %s; expected Hidden, Warning, Out, Retract" % [names]
	return ""


# A trap starting `offset` seconds into its round, run for `seconds`: its row
# and whether its hitbox is on, after every physics frame.
func _trap_timeline(offset: float, seconds: float) -> Array:
	var trap := (load(TRAP_SCENE) as PackedScene).instantiate()
	trap.set("start_offset", offset)
	add_child(trap)
	var seen := []
	for i in roundi(seconds * 60.0):
		await get_tree().physics_frame
		var row := trap.call("phase") as Resource
		seen.append([String(row.get("name")), (trap.get_node("Hitbox") as Area2D).monitoring])
	trap.free()
	return seen


# The timeline as runs: [row name, frames, hitbox on in the run's middle].
func _runs(timeline: Array) -> Array:
	var runs := []
	var start := 0
	for i in timeline.size() + 1:
		if i == timeline.size() or (i > start and timeline[i][0] != timeline[start][0]):
			runs.append([timeline[start][0], i - start, timeline[int((start + i) / 2.0)][1]])
			start = i
	return runs


func test_s22_a_trap_follows_its_table() -> Variant:
	if not ResourceLoader.exists(TRAP_SCENE):
		return "%s is missing" % TRAP_SCENE
	var runs := _runs(await _trap_timeline(0.0, 5.0))
	# Leave out the first run and the last, which the test cut short.
	var middle := runs.slice(1, runs.size() - 1)
	var want := {"Warning": [24, false], "Out": [36, true], "Retract": [12, false], "Hidden": [72, false]}
	if middle.size() < 4:
		return "in 5 s the trap went %s; expected Hidden, Warning, Out, Retract, round and round" % [runs]
	for run: Array in middle:
		var expect: Array = want.get(run[0], [0, false])
		if absi(run[1] - expect[0]) > 1 or run[2] != expect[1]:
			return "the trap's %s lasted %d frames with its hitbox %s; expected %d frames, %s" % [
					run[0], run[1], "on" if run[2] else "off", expect[0], "on" if expect[1] else "off"]
	return ""


func test_s22_a_row_plays_its_sound() -> Variant:
	if not ResourceLoader.exists(TRAP_SCENE):
		return "%s is missing" % TRAP_SCENE
	var trap := (load(TRAP_SCENE) as PackedScene).instantiate()
	add_child(trap)
	var player := trap.get_node_or_null("Sound") as AudioStreamPlayer2D
	var has_player := player != null
	var heard := ""
	for i in 90:
		await get_tree().physics_frame
		if String((trap.call("phase") as Resource).get("name")) == "Warning":
			if player != null and player.playing and player.stream != null:
				heard = player.stream.resource_path.get_file().get_basename()
			break
	trap.free()
	if not has_player:
		return "the trap needs an AudioStreamPlayer2D named Sound"
	if heard != "sfx_trap_warn":
		return "as the trap began Warning its Sound played '%s'; expected sfx_trap_warn" % heard
	return ""


func test_s22_a_start_offset_moves_the_round_on() -> Variant:
	if not ResourceLoader.exists(TRAP_SCENE):
		return "%s is missing" % TRAP_SCENE
	var plain := await _trap_timeline(0.0, 2.4)
	var early := await _trap_timeline(0.4, 2.4)
	var first_out := func(timeline: Array) -> int:
		for i in timeline.size():
			if timeline[i][0] == "Out":
				return i
		return -1
	var a: int = first_out.call(plain)
	var b: int = first_out.call(early)
	if a < 0 or b < 0 or absi((a - b) - 24) > 1:
		return "with Start Offset 0.4 the thorns came out at frame %d instead of %d; expected 24 frames sooner" % [b, a]
	return ""


func test_s22_thorns_hurt_only_while_out() -> Variant:
	var level := await _open_level()
	var trap := level.get_node_or_null("ThornTrap") as Node2D
	if trap == null:
		level.free()
		return "forest_1 needs a row of traps: ThornTrap, ThornTrap2 and ThornTrap3"
	var hero := level.get_node("Hero") as CharacterBody2D
	hero.position = trap.position
	var health: int = _game().call("health")
	var hurt_in := ""
	for i in 180:
		await get_tree().physics_frame
		if _game().call("health") < health:
			hurt_in = String((trap.call("phase") as Resource).get("name"))
			break
	level.free()
	_game().call("set_health", MAX_HEALTH)
	if hurt_in != "Out":
		return "standing on a trap, the hero was hurt during %s; expected only while Out" % ("nothing in 3 s" if hurt_in == "" else hurt_in)
	return ""


func test_s22_the_level_has_a_row_and_a_double_trap() -> Variant:
	var level := (load(LEVEL_SCENE) as PackedScene).instantiate()
	var err := ""
	var offsets := {"ThornTrap": 0.0, "ThornTrap2": 0.4, "ThornTrap3": 0.8}
	for trap_name: String in offsets:
		var trap := level.get_node_or_null(trap_name)
		if trap == null or not is_equal_approx(trap.get("start_offset"), offsets[trap_name]):
			err = "forest_1 needs %s with Start Offset %.1f" % [trap_name, offsets[trap_name]]
			break
	var double := level.get_node_or_null("DoubleTrap")
	if err == "" and double == null:
		err = "forest_1 needs DoubleTrap on the raised ground"
	elif err == "":
		var names := (double.get("phases") as Array).map(func(r: Resource) -> String: return String(r.get("name")))
		if names != ["Hidden", "Warning", "Out", "Retract", "Out", "Retract"]:
			err = "DoubleTrap's Phases are %s; expected Hidden, Warning, Out, Retract, Out, Retract" % [names]
	level.free()
	return err


# Step 23: the thornback ------------------------------------------------------

const THORNBACK_SCENE := "res://scenes/thornback.tscn"
## Each of its states, in order, and the states it may go to.
const THORNBACK_STATES := {
	"Patrol": ["Notice"],
	"Notice": ["Charge"],
	"Charge": ["Dazed", "Patrol"],
	"Dazed": ["Patrol", "Hurt", "Dead"],
	"Hurt": ["Patrol"],
	"Dead": [],
}
## Its ground in forest_1 runs from the pit's edge (x 272), where the Ledge
## ray, 14 px ahead, turns it at 286, to the raised bank's face (x 368),
## which stops its body at 356.
const AT_LEDGE := 286.0
const AT_BANK := 356.0


func _class_of(node: Object) -> String:
	var script := node.get_script() as Script
	return "" if script == null else String(script.get_global_name())


func _tb_state(thornback: Node) -> String:
	var machine := thornback.get_node_or_null("Machine")
	if machine == null or machine.get("state") == null:
		return ""
	return String((machine.get("state") as Node).name)


func _file_of(player: Node) -> String:
	var stream := player.get("stream") as AudioStream
	return "nothing" if stream == null else stream.resource_path.get_file()


# The level with the thornback the only actor left, the hero at `hero_at`
# facing `hero_facing`. Returns the level, the hero and the thornback, which
# is null when the level has none yet.
func _open_ground(hero_at: Vector2, hero_facing := 1) -> Array:
	var level := await _open_level(["Thornback"])
	var hero := level.get_node("Hero") as CharacterBody2D
	hero.position = hero_at
	hero.set("facing", hero_facing)
	return [level, hero, level.get_node_or_null("Thornback")]


# Walks its machine to Dazed by the road a charge into a wall takes, from
# wherever it is: (Patrol,) Notice, Charge, Dazed.
func _daze(thornback: Node) -> void:
	var road: Array[StringName] = [&"Patrol", &"Notice", &"Charge", &"Dazed"]
	var machine := thornback.get_node("Machine")
	for i in range(road.find(StringName(_tb_state(thornback))) + 1, road.size()):
		machine.call("transition_to", road[i])


func _thornback_shape(thornback: Node) -> String:
	if not thornback is CharacterBody2D or _class_of(thornback) != "Thornback":
		return "thornback.tscn's root needs to be a CharacterBody2D with thornback.gd (class_name Thornback)"
	var machine := thornback.get_node_or_null("Machine")
	if machine == null or _class_of(machine) != "StateMachine":
		return "the thornback needs a Machine node with the hero's state_machine.gd"
	var names := machine.get_children().map(func(n: Node) -> String: return String(n.name))
	if names != THORNBACK_STATES.keys():
		return "the thornback's Machine holds %s; expected %s" % [names, THORNBACK_STATES.keys()]
	for state: Node in machine.get_children():
		var script := state.get_script() as Script
		var base := null if script == null else script.get_base_script()
		if base == null or base.get_global_name() != &"ThornbackState":
			return "%s needs a script that extends ThornbackState" % state.name
		if base.get_base_script() == null or base.get_base_script().get_global_name() != &"State":
			return "thornback_state.gd needs 'extends State', the hero's State class"
		var goes: Array = (state.get("goes_to") as Array).map(func(s: StringName) -> String: return String(s))
		if goes != THORNBACK_STATES[String(state.name)]:
			return "%s goes to %s; expected %s" % [state.name, goes, THORNBACK_STATES[String(state.name)]]
	var first := machine.get("initial_state") as Node
	if first == null or first.name != &"Patrol":
		return "the thornback's Machine needs Initial State: Patrol"
	if thornback.get("collision_layer") != 4 or thornback.get("collision_mask") != 1:
		return "the thornback's body needs Collision Layer 3 (enemies) and Mask 1 (world)"
	return ""


func test_s23_the_thornback_runs_on_the_same_machine() -> Variant:
	if not ResourceLoader.exists(THORNBACK_SCENE):
		return "%s is missing" % THORNBACK_SCENE
	var thornback := (load(THORNBACK_SCENE) as PackedScene).instantiate()
	var err := _thornback_shape(thornback)
	thornback.free()
	if err != "":
		return err
	var level := (load(LEVEL_SCENE) as PackedScene).instantiate() as Node2D
	var in_level := level.get_node_or_null("Thornback") as Node2D
	var found := in_level != null
	var where := in_level.position if found else Vector2.ZERO
	level.free()
	if not found:
		return "forest_1 needs an instance of thornback.tscn named Thornback"
	if where != Vector2(320, 128):
		return "the thornback is at %s; expected (320, 128), on the floor between the pit and the raised bank" % where
	return ""


func test_s23_it_patrols_and_turns_at_walls_and_ledges() -> Variant:
	var ground := await _open_ground(Vector2(48, 128))
	var level := ground[0] as Node2D
	var thornback := ground[2] as CharacterBody2D
	if thornback == null:
		level.free()
		return "forest_1 needs the thornback"
	var err := ""
	if not thornback.get_node("Machine").is_in_group(&"state_machines"):
		err = "the thornback's Machine isn't in the state_machines group, so F3 won't show it"
	# From the pit's edge to the bank's face and back, five seconds.
	var left := INF
	var right := -INF
	var lowest := 0.0
	var turns := 0
	var facing: int = thornback.get("facing")
	var states := {}
	var at_start := 0.0
	for i in 300:
		await get_tree().physics_frame
		states[_tb_state(thornback)] = true
		left = minf(left, thornback.position.x)
		right = maxf(right, thornback.position.x)
		lowest = maxf(lowest, thornback.position.y)
		if thornback.get("facing") != facing:
			facing = thornback.get("facing")
			turns += 1
		if i == 10:
			at_start = thornback.position.x
		elif i == 50 and err == "" and absf(absf(thornback.position.x - at_start) - 16.0) > 1.0:
			err = "on patrol it walked %.1f px in 40 frames; expected 16, at 24 px/s" % absf(thornback.position.x - at_start)
	level.free()
	if err == "" and states.keys() != ["Patrol"]:
		err = "with the hero far away it went %s; expected to stay in Patrol" % [states.keys()]
	elif err == "" and (lowest > 129.0 or left < AT_LEDGE - 2.0):
		err = "walking to the pit it got to x %.0f, y %.0f; expected to turn at %.0f, before the edge: check the Ledge ray" % [left, lowest, AT_LEDGE]
	elif err == "" and (left > AT_LEDGE + 1.0 or right < AT_BANK - 1.0 or turns < 2):
		err = "it walked from %.0f to %.0f and turned %d times; expected %.0f (the pit's edge) to %.0f (the bank's face), turning at each" % [left, right, turns, AT_LEDGE, AT_BANK]
	return err


func test_s23_a_ledge_ends_a_charge() -> Variant:
	# The hero waits across the pit, the log taken out.
	var ground := await _open_ground(Vector2(216, 128))
	var level := ground[0] as Node2D
	var thornback := ground[2] as CharacterBody2D
	if thornback == null:
		level.free()
		return "forest_1 needs the thornback"
	thornback.position = Vector2(310, 128)
	var order := []
	var left := INF
	var lowest := 0.0
	for i in 120:
		await get_tree().physics_frame
		var now := _tb_state(thornback)
		if order.is_empty() or order.back() != now:
			order.append(now)
		left = minf(left, thornback.position.x)
		lowest = maxf(lowest, thornback.position.y)
	var health: int = _game().call("health")
	level.free()
	_game().call("set_health", MAX_HEALTH)
	if order.slice(0, 4) != ["Patrol", "Notice", "Charge", "Patrol"]:
		return "charging at the hero across the pit it went %s; expected Patrol, Notice, Charge and, at the edge, Patrol" % ", ".join(order)
	if lowest > 129.0 or left < AT_LEDGE - 2.0:
		return "the charge took it to x %.0f, y %.0f; expected it to stop at the pit's edge, %.0f" % [left, lowest, AT_LEDGE]
	if health != MAX_HEALTH:
		return "the hero lost a heart across the pit; the horns shouldn't reach that far"
	return ""


# Puts the hero between the thornback and the bank, facing `hero_facing`,
# maybe guarding, turns the thornback to face the hero, and follows it for
# three seconds: its states and when each began, its top
# speed, whether the horns were on outside Charge or off in it, the
# animations and sounds it played, and the hero's states and health.
func _face_the_charge(hero_facing: int, guard: bool) -> Dictionary:
	var ground := await _open_ground(Vector2(340, 128), hero_facing)
	var level := ground[0] as Node2D
	var hero := ground[1] as CharacterBody2D
	var thornback := ground[2] as CharacterBody2D
	if thornback == null:
		level.free()
		return {"error": "forest_1 needs the thornback"}
	thornback.position = Vector2(300, 128)
	thornback.call("turn")
	if guard:
		Input.action_press(&"guard")
	var horns := thornback.get_node("Flip/Horns") as Area2D
	var seen := {"order": [], "at": [], "speed": 0.0, "horns_wrong": "", "animations": {},
			"sounds": {}, "effect": "", "hero": [], "health": 0, "dazed_at": 0.0, "facing_after": 0,
			"hero_before_dazed": [], "health_when_dazed": 0}
	var last := ""
	for i in 180:
		await get_tree().physics_frame
		var now := _tb_state(thornback)
		if now != last:
			(seen["order"] as Array).append(now)
			(seen["at"] as Array).append((i + 1) / 60.0)
			seen["sounds"][now] = _file_of(thornback.get_node("Sound"))
			if last == "Dazed":
				seen["facing_after"] = thornback.get("facing")
				seen["effect_after"] = (thornback.get_node("Effect") as AnimatedSprite2D).visible
			last = now
		seen["animations"][now] = String((thornback.get_node("Flip/Sprite") as AnimatedSprite2D).animation)
		if now == "Charge":
			seen["speed"] = maxf(seen["speed"], absf(thornback.velocity.x))
		# Monitoring is switched in the frame after the state changes.
		if (now == "Charge") != horns.monitoring and seen["horns_wrong"] == "" and _tb_state(thornback) == now \
				and float(thornback.get_node("Machine").get("time_in_state")) > 0.05:
			seen["horns_wrong"] = "the horns' Monitoring is %s in %s; expected on only in Charge" % [horns.monitoring, now]
		if now == "Dazed" and seen["effect"] == "":
			var effect := thornback.get_node("Effect") as AnimatedSprite2D
			seen["effect"] = String(effect.animation) if effect.visible else "hidden"
			seen["dazed_at"] = thornback.position.x
			seen["hero_before_dazed"] = (seen["hero"] as Array).duplicate()
			seen["health_when_dazed"] = _game().call("health")
		var hero_now := _state(hero)
		if (seen["hero"] as Array).is_empty() or (seen["hero"] as Array).back() != hero_now:
			(seen["hero"] as Array).append(hero_now)
	Input.action_release(&"guard")
	seen["health"] = _game().call("health")
	level.free()
	_game().call("set_health", MAX_HEALTH)
	return seen


# How long the first stay in `state` lasted, from what _face_the_charge saw.
func _stay(seen: Dictionary, state: String) -> float:
	var k := (seen["order"] as Array).find(state)
	return seen["at"][k + 1] - seen["at"][k]


func test_s23_it_notices_the_hero_then_charges() -> Variant:
	var seen := await _face_the_charge(-1, false)
	if seen.has("error"):
		return seen["error"]
	var order: Array = seen["order"]
	if order.slice(0, 3) != ["Patrol", "Notice", "Charge"]:
		return "with the hero in front of it the thornback went %s; expected Patrol, Notice, Charge" % ", ".join(order)
	var noticed := _stay(seen, "Notice")
	if absf(noticed - 0.5) > 0.05:
		return "it stood in Notice %.2f s; expected 0.5" % noticed
	if absf(seen["speed"] - 150.0) > 1.0:
		return "it charged at %.0f px/s; expected 150" % seen["speed"]
	if seen["horns_wrong"] != "":
		return seen["horns_wrong"]
	var animations: Dictionary = seen["animations"]
	if animations.get("Notice") != "notice" or animations.get("Charge") != "charge":
		return "Notice played %s and Charge %s; expected notice and charge" % [animations.get("Notice"), animations.get("Charge")]
	if seen["sounds"].get("Charge") != "sfx_charge.wav":
		return "the charge began with %s; expected sfx_charge.wav" % seen["sounds"].get("Charge")
	return ""


func test_s23_the_charge_stuns_unless_guarded_from_the_front() -> Variant:
	# Facing away: the horns come from behind.
	var seen := await _face_the_charge(1, false)
	if seen.has("error"):
		return seen["error"]
	# Up to the moment the thornback hits the wall: one charge.
	var hero: Array = seen["hero_before_dazed"]
	if not "STUN" in hero or seen["health_when_dazed"] != MAX_HEALTH - 1:
		return "a charge from behind left the hero %s, health %d; expected STUN and one heart lost" % [", ".join(hero), seen["health_when_dazed"]]
	# Facing it behind the shield.
	seen = await _face_the_charge(-1, true)
	hero = seen["hero_before_dazed"]
	if "STUN" in hero or seen["health_when_dazed"] != MAX_HEALTH:
		return "guarding, facing the charge, the hero went %s, health %d; expected the shield to block it" % [", ".join(hero), seen["health_when_dazed"]]
	return ""


func test_s23_a_wall_leaves_it_dazed_with_stars() -> Variant:
	var seen := await _face_the_charge(1, false)
	if seen.has("error"):
		return seen["error"]
	var order: Array = seen["order"]
	if order.slice(0, 5) != ["Patrol", "Notice", "Charge", "Dazed", "Patrol"]:
		return "charging at the raised bank's face it went %s; expected Patrol, Notice, Charge, Dazed, Patrol" % ", ".join(order)
	if absf(seen["dazed_at"] - AT_BANK) > 1.0:
		return "it was dazed at x %.0f; expected %.0f, against the bank" % [seen["dazed_at"], AT_BANK]
	var dazed := _stay(seen, "Dazed")
	if absf(dazed - 1.5) > 0.05:
		return "it was dazed for %.2f s; expected 1.5" % dazed
	if seen["effect"] != "stars" or seen["animations"].get("Dazed") != "dazed":
		return "dazed, it played %s with the effect %s; expected dazed, with stars over it" % [seen["animations"].get("Dazed"), seen["effect"]]
	if seen["sounds"].get("Dazed") != "sfx_stun.wav":
		return "being dazed played %s; expected sfx_stun.wav" % seen["sounds"].get("Dazed")
	if seen["facing_after"] != -1 or seen.get("effect_after", true):
		return "after being dazed it faced %d with the stars %s; expected to turn away from the wall (-1) and hide the stars" % [seen["facing_after"], "showing" if seen.get("effect_after", true) else "hidden"]
	return ""


func test_s23_the_thorns_turn_the_sword_aside_unless_dazed() -> Variant:
	var ground := await _open_ground(Vector2(48, 128))
	var level := ground[0] as Node2D
	var thornback := ground[2] as CharacterBody2D
	if thornback == null:
		level.free()
		return "forest_1 needs the thornback"
	var hurtbox := thornback.get_node("Hurtbox")
	var effect := thornback.get_node("Effect") as AnimatedSprite2D
	var machine := thornback.get_node("Machine")
	var err := ""
	for state: StringName in [&"Patrol", &"Notice", &"Charge"]:
		if _tb_state(thornback) != state:
			machine.call("transition_to", state)
		hurtbox.call("take_hit", 1, thornback.global_position + Vector2(-16, 0), false)
		if thornback.get("health") != 3 or _tb_state(thornback) != state:
			err = "a sword hit in %s took it to %s, health %d; expected the thorns to turn it aside" % [state, _tb_state(thornback), thornback.get("health")]
		elif _file_of(thornback.get_node("Sound")) != "sfx_guard.wav" or not effect.visible or effect.animation != &"clank":
			err = "a hit turned aside in %s played %s and showed %s; expected sfx_guard.wav and the clank effect" % [state, _file_of(thornback.get_node("Sound")), str(effect.animation) if effect.visible else "nothing"]
		if err != "":
			break
	if err == "":
		machine.call("transition_to", &"Dazed")
		# From behind: it faces left, the hit comes from the right.
		hurtbox.call("take_hit", 1, thornback.global_position + Vector2(16, 0), false)
		if thornback.get("health") != 2 or _tb_state(thornback) != "Hurt":
			err = "a sword hit while Dazed took it to %s, health %d; expected Hurt and health 2" % [_tb_state(thornback), thornback.get("health")]
		elif _file_of(thornback.get_node("Sound")) != "sfx_hurt.wav" or effect.animation != &"hit":
			err = "being hurt played %s and showed %s; expected sfx_hurt.wav and the hit effect" % [_file_of(thornback.get_node("Sound")), effect.animation]
	if err == "":
		var pushed: float = thornback.velocity.x
		await _wait_physics(24)
		if pushed >= 0.0 or _tb_state(thornback) != "Patrol" or thornback.get("facing") != 1:
			err = "after a hit from behind it was pushed at %.0f px/s and then was in %s facing %d; expected a push to the left, then Patrol facing the attacker (1)" % [pushed, _tb_state(thornback), thornback.get("facing")]
	level.free()
	return err


func test_s23_three_hits_while_dazed_beat_it() -> Variant:
	var ground := await _open_ground(Vector2(48, 128))
	var level := ground[0] as Node2D
	var hero := ground[1] as CharacterBody2D
	var thornback := ground[2] as CharacterBody2D
	if thornback == null:
		level.free()
		return "forest_1 needs the thornback"
	var beaten := {"count": 0}
	thornback.connect(&"beaten", func() -> void: beaten["count"] += 1)
	thornback.position = Vector2(310, 128)
	var err := ""
	for blow in 3:
		_daze(thornback)
		hero.position = Vector2(thornback.position.x - 22.0, 128)
		hero.velocity = Vector2.ZERO
		hero.set("facing", 1)
		await _wait_physics(2)
		var health: int = thornback.get("health")
		Input.action_press(&"attack")
		await get_tree().physics_frame
		Input.action_release(&"attack")
		var landed := ""
		var effect := thornback.get_node("Effect") as AnimatedSprite2D
		var clanked := false
		for i in 24:
			await get_tree().physics_frame
			clanked = clanked or (effect.visible and effect.animation == &"clank")
			if thornback.get("health") < health:
				landed = _tb_state(thornback)
				break
		if landed != ("Dead" if blow == 2 else "Hurt"):
			var why := "left it in %s" % landed
			if landed == "" and clanked:
				why = "was turned aside: Dazed's block() must return false"
			elif landed == "":
				why = "missed: the sword's mask needs layer 5, the thornback's Hurtbox"
			err = "swing %d at the dazed thornback %s" % [blow + 1, why]
			break
		while _tb_state(thornback) == "Hurt":
			await get_tree().physics_frame
		await _wait_physics(14)
	if err == "":
		var animation := (thornback.get_node("Flip/Sprite") as AnimatedSprite2D).animation
		var sound := _file_of(thornback.get_node("Sound"))
		# A blow after the last one does nothing more.
		thornback.get_node("Hurtbox").call("take_hit", 1, hero.global_position, false)
		if beaten["count"] != 1:
			err = "beating it emitted 'beaten' %d times; expected once" % beaten["count"]
		elif animation != &"die" or sound != "sfx_beaten.wav":
			err = "beaten, it played %s and %s; expected die and sfx_beaten.wav" % [animation, sound]
		else:
			var freed_after := -1.0
			for i in 120:
				await get_tree().physics_frame
				if not is_instance_valid(thornback):
					freed_after = (i + 1) / 60.0
					break
			if freed_after < 0.0:
				err = "two seconds after it was beaten the thornback was still there; expected it to fade out and free itself"
	level.free()
	return err


# Step 24: the hermit, with a state stack --------------------------------------

const HERMIT_SCENE := "res://scenes/hermit.tscn"
## Each of his states, in order, and the states it may go to or push.
const HERMIT_STATES := {
	"Sit": ["Wander", "Notice", "Flee"],
	"Wander": ["Sit", "Notice", "Flee"],
	"Notice": ["Talk", "Flee"],
	"Talk": ["Flee"],
	"Flee": [],
}
# Until step 26 he lives in forest_1, on the floor left of the pit; then in
# forest_2, by its first pit. A hero at _hermit_far() is well away from him.
func _hermit_level() -> String:
	return LEVEL_SCENE if _step() < 26 else LEVEL_2_SCENE


func _hermit_home() -> Vector2:
	return Vector2(204, 128) if _step() < 26 else Vector2(104, 128)


func _hermit_far() -> Vector2:
	return Vector2(48, 128) if _step() < 26 else Vector2(336, 128)

# How far he wanders from home, either way.
const HERMIT_RANGE := 16.0
const HERMIT_LAYERS := {"Body": "0bas_body", "Robe": "1out_robe", "Cloak": "2clo_clok",
		"Beard": "4har_bard", "Hood": "5hat_hood", "Staff": "6tla_staf"}


# The states on a machine's stack, oldest first.
func _stack_of(node: Node) -> Array:
	var machine := node.get_node_or_null("Machine")
	if machine == null or not "stack" in machine:
		return []
	return (machine.get("stack") as Array).map(func(s: Node) -> String: return String(s.name))


# The current state with the stack under it, top first: "Flee/Talk/Sit".
func _pile(node: Node) -> String:
	var below := _stack_of(node)
	below.reverse()
	return "/".join(PackedStringArray([_tb_state(node)] + below))


func _bubble_text(hermit: Node) -> String:
	var bubble := hermit.get_node("Bubble") as CanvasItem
	return (bubble.get_node("Panel/Text") as Label).text if bubble.visible else ""


func _heal_line(hermit: Node) -> String:
	return (hermit.get_script() as Script).get_script_constant_map().get("HEAL_LINE", "")


# The level with the hermit (and whatever else is in `keep`) and the hero at
# `hero_at`. Returns the level, the hero and the hermit, or null for him.
func _open_hermit(hero_at: Vector2, keep: PackedStringArray = ["Hermit"]) -> Array:
	if not ResourceLoader.exists(_hermit_level()):
		# Nothing to open: the test reports the level without its hermit.
		return [Node2D.new(), null, null]
	var level := await _open_level(keep, _hermit_level())
	var hero := level.get_node("Hero") as CharacterBody2D
	hero.position = hero_at
	return [level, hero, level.get_node_or_null("Hermit")]


# Presses talk while he waits for it in Notice with the prompt up, as a
# player would, and lets go of it otherwise. Called just after a physics
# frame begins, so his physics_update() reads the press that same frame.
func _answer(hermit: Node) -> void:
	var prompt := hermit.get_node_or_null("TalkPrompt") as CanvasItem
	if _tb_state(hermit) == "Notice" and prompt != null and prompt.visible:
		Input.action_press(&"talk")
	else:
		Input.action_release(&"talk")


# Follows the hermit for up to `frames` physics frames, answering his
# prompt (see _answer) unless `answer` is false. Returns his piles in order
# (see _pile) with when each began, and the lines his bubble showed.
# `each` is called every frame with the frame's number; when it returns
# true, the following stops.
func _follow_hermit(hermit: Node, frames: int, each := Callable(), answer := true) -> Dictionary:
	var seen := {"order": [], "at": [], "lines": []}
	for i in frames:
		await get_tree().physics_frame
		if answer:
			_answer(hermit)
		var now := _pile(hermit)
		if (seen["order"] as Array).is_empty() or (seen["order"] as Array).back() != now:
			(seen["order"] as Array).append(now)
			(seen["at"] as Array).append((i + 1) / 60.0)
		var text := _bubble_text(hermit)
		if text != "" and ((seen["lines"] as Array).is_empty() or (seen["lines"] as Array).back() != text):
			(seen["lines"] as Array).append(text)
		if each.is_valid() and each.call(i):
			break
	Input.action_release(&"talk")
	return seen


# Follows the hermit until a talk has begun and ended, so that he is back to
# sitting or wandering, or `frames` run out. `each` as in _follow_hermit.
func _until_talked(hermit: Node, frames: int, each := Callable()) -> Dictionary:
	var talked := {"yes": false}
	var check := func(i: int) -> bool:
		if each.is_valid():
			each.call(i)
		if _tb_state(hermit) == "Talk":
			talked["yes"] = true
		return talked["yes"] and _stack_of(hermit).is_empty()
	return await _follow_hermit(hermit, frames, check)


func test_s24_a_machine_can_push_and_pop() -> Variant:
	var machine_script := load("res://scripts/state_machine.gd") as Script
	var methods := machine_script.get_script_method_list().map(func(m: Dictionary) -> String: return m["name"])
	if not "push_state" in methods or not "pop_state" in methods:
		return "state_machine.gd needs push_state(target) and pop_state()"
	if machine_script.get_script_constant_map().get("MAX_DEPTH") != 3:
		return "state_machine.gd needs const MAX_DEPTH := 3"
	if not ResourceLoader.exists(HERMIT_SCENE):
		return "%s is missing" % HERMIT_SCENE
	var hermit := (load(HERMIT_SCENE) as PackedScene).instantiate() as Node2D
	add_child(hermit)
	await _wait_physics(2)
	# Only the machine is under test: no physics, no Near or Danger.
	hermit.set_physics_process(false)
	var stand_in := Node2D.new()
	hermit.add_child(stand_in)
	hermit.set("hero", stand_in)
	var machine := hermit.get_node("Machine")
	var err := ""
	var steps: Array = [
		["push_state", &"Notice", "Notice/Sit"],
		["transition_to", &"Talk", "Talk/Sit"],
		["push_state", &"Flee", "Flee/Talk/Sit"],
		["pop_state", &"", "Talk/Sit"],
		["pop_state", &"", "Sit"],
		["pop_state", &"", "Sit"],
	]
	for step: Array in steps:
		if step[1] == &"":
			machine.call(step[0])
		else:
			machine.call(step[0], step[1])
		if _pile(hermit) != step[2]:
			err = "after %s(%s) the hermit's stack was %s; expected %s (top first)" % [step[0], step[1], _pile(hermit), step[2]]
			break
	if err == "":
		# A full stack refuses another push, whatever the rules allow.
		var anything: Array[StringName] = [&"Notice"]
		machine.get_node("Flee").set("goes_to", anything)
		machine.call("push_state", &"Notice")
		machine.call("push_state", &"Flee")
		machine.call("push_state", &"Notice")
		if _pile(hermit) != "Flee/Notice/Sit":
			err = "a push onto a stack three deep gave %s; expected it refused, leaving Flee/Notice/Sit (MAX_DEPTH)" % _pile(hermit)
	hermit.free()
	return err


func test_s24_the_hermit_is_a_paper_doll_with_a_machine() -> Variant:
	if not ResourceLoader.exists(HERMIT_SCENE):
		return "%s is missing" % HERMIT_SCENE
	var hermit := (load(HERMIT_SCENE) as PackedScene).instantiate()
	var err := _hermit_shape(hermit)
	hermit.free()
	if err != "":
		return err
	if not ResourceLoader.exists(_hermit_level()):
		return "%s is missing" % _hermit_level()
	var level := (load(_hermit_level()) as PackedScene).instantiate() as Node2D
	var in_level := level.get_node_or_null("Hermit") as Node2D
	var found := in_level != null
	var where := in_level.position if found else Vector2.ZERO
	level.free()
	if not found:
		return "%s needs an instance of hermit.tscn named Hermit" % _hermit_level().get_file().get_basename()
	if where != _hermit_home():
		return "the hermit is at %s; expected %s, on the floor left of the pit" % [where, _hermit_home()]
	return ""


func _hermit_shape(hermit: Node) -> String:
	if not hermit is CharacterBody2D or _class_of(hermit) != "Hermit":
		return "hermit.tscn's root needs to be a CharacterBody2D with hermit.gd (class_name Hermit)"
	if hermit.get("collision_layer") != 0 or hermit.get("collision_mask") != 1:
		return "the hermit's body needs no Collision Layer and Mask 1 (world): nothing bumps into him"
	var doll := hermit.get_node_or_null("Doll")
	if doll == null or _class_of(doll) != "Doll":
		return "the hermit needs a Doll node with doll.gd"
	for layer_name: String in HERMIT_LAYERS:
		var layer := doll.get_node_or_null(layer_name) as Sprite2D
		if layer == null or layer.texture == null or not HERMIT_LAYERS[layer_name] in layer.texture.resource_path:
			return "Doll needs a Sprite2D %s showing char_hermit_p1_%s_v01.png" % [layer_name, HERMIT_LAYERS[layer_name]]
		if layer.hframes != 8 or layer.vframes != 8 or layer.offset != Vector2(0, -12):
			return "Doll/%s needs Hframes 8, Vframes 8 and Offset (0, -12)" % layer_name
	var animator := hermit.get_node_or_null("Animator") as AnimationPlayer
	if animator == null or not animator.has_animation(&"talk"):
		return "the hermit needs an AnimationPlayer named Animator with char_hermit_animations.tres"
	for area: Array in [["Near", 2, 24.0, "2 (hero)"], ["Danger", 4, 88.0, "3 (enemies)"]]:
		var node := hermit.get_node_or_null(area[0]) as Area2D
		var shape := node.get_node_or_null("Shape") as CollisionShape2D if node != null else null
		if shape == null or not shape.shape is CircleShape2D or (shape.shape as CircleShape2D).radius != area[2] \
				or node.collision_mask != area[1] or node.collision_layer != 0:
			return "the hermit needs an Area2D %s, Layer none, Mask %s, with a CircleShape2D of radius %.0f" % [area[0], area[3], area[2]]
	var bubble := hermit.get_node_or_null("Bubble")
	if bubble == null or bubble.scene_file_path != "res://scenes/speech_bubble.tscn":
		return "the hermit needs a Bubble: an instance of speech_bubble.tscn"
	var prompt := hermit.get_node_or_null("TalkPrompt") as CanvasItem
	if prompt == null or prompt.scene_file_path != "res://shell/prompt_hint.tscn" \
			or prompt.get("action") != &"talk" or prompt.visible:
		return "the hermit needs a TalkPrompt: an instance of shell/prompt_hint.tscn, Action talk, Visible off"
	var machine := hermit.get_node_or_null("Machine")
	if machine == null or _class_of(machine) != "StateMachine":
		return "the hermit needs a Machine node with state_machine.gd"
	var names := machine.get_children().map(func(n: Node) -> String: return String(n.name))
	if names != HERMIT_STATES.keys():
		return "the hermit's Machine holds %s; expected %s" % [names, HERMIT_STATES.keys()]
	for state: Node in machine.get_children():
		var script := state.get_script() as Script
		var base := null if script == null else script.get_base_script()
		if base == null or base.get_global_name() != &"HermitState":
			return "%s needs a script that extends HermitState" % state.name
		var goes: Array = (state.get("goes_to") as Array).map(func(s: StringName) -> String: return String(s))
		if goes != HERMIT_STATES[String(state.name)]:
			return "%s goes to %s; expected %s" % [state.name, goes, HERMIT_STATES[String(state.name)]]
		var pushed := String(state.name) in ["Notice", "Talk", "Flee"]
		if pushed and state.get("fallback") != &"":
			return "%s is pushed, so its Fallback stays empty: the watchdog then pops it" % state.name
	if machine.get_node("Notice").get("time_limit") != 0.0:
		return "Notice waits for the player, so its Time Limit stays 0 (none)"
	var first := machine.get("initial_state") as Node
	if first == null or first.name != &"Sit":
		return "the hermit's Machine needs Initial State: Sit"
	return ""


func test_s24_alone_he_sits_and_wanders_near_home() -> Variant:
	var opened := await _open_hermit(_hermit_far())
	var level := opened[0] as Node2D
	var hermit := opened[2] as Node2D
	if hermit == null:
		level.free()
		return "%s needs the hermit" % _hermit_level().get_file().get_basename()
	var span := {"left": INF, "right": -INF}
	var watch := func(_i: int) -> bool:
		span["left"] = minf(span["left"], hermit.position.x)
		span["right"] = maxf(span["right"], hermit.position.x)
		return false
	var seen := await _follow_hermit(hermit, 900, watch)
	level.free()
	var order: Array = seen["order"]
	if order.any(func(s: String) -> bool: return not s in ["Sit", "Wander"]):
		return "alone, he went %s; expected only Sit and Wander, with nothing pushed" % ", ".join(order)
	if not "Wander" in order or order.count("Sit") < 2:
		return "in 15 s alone he went %s; expected Sit, Wander, Sit and so on" % ", ".join(order)
	var at: Array = seen["at"]
	for k in range(1, order.size() - 1):
		var stay: float = at[k + 1] - at[k]
		if order[k] == "Sit" and (stay < 2.95 or stay > 6.05):
			return "he sat for %.2f s; expected 3 to 6" % stay
		if order[k] == "Wander" and stay > 4.05:
			return "he wandered for %.2f s; expected at most 4" % stay
	if span["left"] < _hermit_home().x - HERMIT_RANGE - 1.0 or span["right"] > _hermit_home().x + HERMIT_RANGE + 1.0:
		return "he wandered from %.0f to %.0f; expected within %.0f px of home, %.0f" % [span["left"], span["right"], HERMIT_RANGE, _hermit_home().x]
	return ""


func test_s24_he_notices_talks_and_goes_back() -> Variant:
	var opened := await _open_hermit(_hermit_home() + Vector2(-20, 0))
	var level := opened[0] as Node2D
	var hermit := opened[2] as Node2D
	if hermit == null:
		level.free()
		return "%s needs the hermit" % _hermit_level().get_file().get_basename()
	var bubble := hermit.get_node("Bubble") as Node2D
	var text := bubble.get_node("Panel/Text") as Label
	var typing := {"partial": false, "arrow": false}
	var watch := func(_i: int) -> void:
		if bubble.visible and text.visible_characters > 0 and text.visible_characters < text.get_total_character_count():
			typing["partial"] = true
		typing["arrow"] = typing["arrow"] or (bubble.visible and (bubble.get_node("More") as CanvasItem).visible)
	var seen := await _until_talked(hermit, 720, watch)
	var hints: PackedStringArray = hermit.get("hints")
	var bubble_open := bubble.visible
	level.free()
	var order: Array = seen["order"]
	var bottom: String = order[0] if not order.is_empty() else "Sit"
	if order.size() < 3 or order[1] != "Notice/" + bottom or order[2] != "Talk/" + bottom:
		return "with the hero beside him he went %s; expected Notice, then Talk, pushed on top of %s" % [", ".join(order), bottom]
	var at: Array = seen["at"]
	if at[2] - at[1] < 0.39 or at[2] - at[1] > 0.47:
		return "Notice lasted %.2f s with talk pressed as soon as the prompt showed; expected the 0.4 s start, then Talk" % (at[2] - at[1])
	if seen["lines"] != Array(hints):
		return "his bubble said %s; expected his hints, one at a time: %s" % [seen["lines"], hints]
	if not typing["partial"] or not typing["arrow"]:
		return "the bubble should type each line out a letter at a time, and show the arrow when another line follows"
	if order.size() < 4 or order[3] != bottom or bubble_open:
		return "after the talk he went %s; expected back to %s, with the bubble closed" % [", ".join(order.slice(3)), bottom]
	return ""


# He waits in Notice, the prompt over his head, until talk is pressed, and
# walking off instead ends it.
func test_s24_notice_waits_for_talk() -> Variant:
	var opened := await _open_hermit(_hermit_home() + Vector2(-20, 0))
	var level := opened[0] as Node2D
	var hero := opened[1] as CharacterBody2D
	var hermit := opened[2] as Node2D
	if hermit == null:
		level.free()
		return "%s needs the hermit" % _hermit_level().get_file().get_basename()
	var prompt := hermit.get_node_or_null("TalkPrompt") as CanvasItem
	if prompt == null:
		level.free()
		return "the hermit needs a TalkPrompt"
	# Three seconds beside him without a press.
	var waited := await _follow_hermit(hermit, 180, Callable(), false)
	var waiting := _pile(hermit)
	var shown := prompt.visible
	var bubble_open := (hermit.get_node("Bubble") as CanvasItem).visible
	# Then talk.
	await _follow_hermit(hermit, 3, func(_i: int) -> bool: return _tb_state(hermit) == "Talk")
	var talking := _pile(hermit)
	var hidden := not prompt.visible
	level.free()
	# Again, but the hero walks off before pressing it.
	opened = await _open_hermit(_hermit_home() + Vector2(-20, 0))
	level = opened[0] as Node2D
	hero = opened[1] as CharacterBody2D
	hermit = opened[2] as Node2D
	prompt = hermit.get_node("TalkPrompt") as CanvasItem
	await _follow_hermit(hermit, 60, Callable(), false)
	var noticed := _pile(hermit)
	hero.position = hermit.position + Vector2(-70, 0)
	await _wait_physics(3)
	var after := _pile(hermit)
	var gone := not prompt.visible
	level.free()
	var order: Array = waited["order"]
	if order.size() < 2 or not (order[1] as String).begins_with("Notice/") or not waiting.begins_with("Notice/"):
		return "three seconds beside him without pressing talk, he went %s, and is in %s; expected Notice, waiting" % [", ".join(order), waiting]
	if not shown or bubble_open:
		return "waiting in Notice, the prompt should show and the bubble stay closed"
	if not talking.begins_with("Talk/") or not hidden:
		return "pressing talk left him in %s, the prompt %s; expected Talk, the prompt hidden" % [talking, "hidden" if hidden else "showing"]
	if not noticed.begins_with("Notice/") or after != noticed.get_slice("/", 1) or not gone:
		return "with the hero 70 px off, Notice went from %s to %s; expected it popped, back to %s, the prompt hidden" % [noticed, after, noticed.get_slice("/", 1)]
	return ""


func test_s24_walking_off_ends_the_talk() -> Variant:
	var opened := await _open_hermit(_hermit_home() + Vector2(-20, 0))
	var level := opened[0] as Node2D
	var hero := opened[1] as CharacterBody2D
	var hermit := opened[2] as Node2D
	if hermit == null:
		level.free()
		return "%s needs the hermit" % _hermit_level().get_file().get_basename()
	for i in 120:
		await get_tree().physics_frame
		_answer(hermit)
		if _tb_state(hermit) == "Talk":
			break
	Input.action_release(&"talk")
	var talking := _pile(hermit)
	hero.position = hermit.position + Vector2(-70, 0)
	await _wait_physics(3)
	var after := _pile(hermit)
	var bubble_open := (hermit.get_node("Bubble") as CanvasItem).visible
	level.free()
	if not talking.begins_with("Talk/"):
		return "two seconds beside the hero and he never got to Talk"
	if after != talking.get_slice("/", 1) or bubble_open:
		return "with the hero 70 px off he went from %s to %s, the bubble %s; expected Talk popped, back to %s, bubble closed" % [talking, after, "open" if bubble_open else "closed", talking.get_slice("/", 1)]
	return ""


func test_s24_he_heals_a_hurt_hero_once() -> Variant:
	var saves := get_node("/root/Saves")
	_game().call("set_health", 2)
	(saves.get("state") as Dictionary)["healed"] = false
	var opened := await _open_hermit(_hermit_home() + Vector2(-20, 0))
	var level := opened[0] as Node2D
	var hero := opened[1] as CharacterBody2D
	var hermit := opened[2] as Node2D
	if hermit == null:
		level.free()
		_game().call("set_health", MAX_HEALTH)
		return "%s needs the hermit" % _hermit_level().get_file().get_basename()
	var effect := hermit.get_node("Effect") as AnimatedSprite2D
	var sound := hermit.get_node("Sound") as AudioStreamPlayer
	var shown := {"effect": false, "sound": ""}
	var watch := func(_i: int) -> void:
		shown["effect"] = shown["effect"] or (effect.visible and effect.animation == &"heal")
		if sound.playing:
			shown["sound"] = _file_of(sound)
	var seen := await _until_talked(hermit, 900, watch)
	var health: int = _game().call("health")
	var saved: Variant = (saves.get("state") as Dictionary).get("healed")
	var err := ""
	var lines: Array = seen["lines"]
	if lines.is_empty() or lines.back() != _heal_line(hermit):
		err = "to a hurt hero he said %s; expected his hints, then HEAL_LINE" % [lines]
	elif health != MAX_HEALTH or saved != true:
		err = "after the heal line the hero had %d hearts and the save's \"healed\" was %s; expected %d and true" % [health, saved, MAX_HEALTH]
	elif not shown["effect"] or shown["sound"] != "sfx_heal.wav":
		err = "the heal showed %s and played %s; expected the heal effect and sfx_heal.wav" % ["the effect" if shown["effect"] else "nothing", shown["sound"]]
	if err == "":
		# Hurt again, out of reach and back: hints only.
		_game().call("set_health", 2)
		hero.position = hermit.position + Vector2(-80, 0)
		await _wait_physics(10)
		hero.position = hermit.position + Vector2(-20, 0)
		seen = await _until_talked(hermit, 900)
		if (seen["lines"] as Array).has(_heal_line(hermit)):
			err = "he offered to heal a second time; the heal is once a run"
		elif (seen["lines"] as Array).is_empty():
			err = "the second time the hero came near, he didn't talk"
		elif _game().call("health") != 2:
			err = "the second talk changed the hero's hearts to %d; expected 2" % _game().call("health")
	level.free()
	_game().call("set_health", MAX_HEALTH)
	(saves.get("state") as Dictionary)["healed"] = false
	return err


func test_s24_he_flees_a_thornback_and_comes_back() -> Variant:
	var opened := await _open_hermit(_hermit_far())
	var level := opened[0] as Node2D
	var hermit := opened[2] as Node2D
	if hermit == null:
		level.free()
		return "%s needs the hermit" % _hermit_level().get_file().get_basename()
	var below := _pile(hermit)
	var start := hermit.position.x
	var thornback := (load(THORNBACK_SCENE) as PackedScene).instantiate() as Node2D
	thornback.position = _hermit_home() + Vector2(86, 0)
	level.add_child(thornback)
	# It doesn't walk on its own: it keeps 86 px behind him, as if it gave
	# chase, so it stays in his Danger circle until it goes.
	thornback.set_physics_process(false)
	# Held in a dictionary: a lambda mustn't capture a node that gets freed.
	var fleeing := {"ran": 0.0, "animation": "", "thornback": thornback}
	var watch := func(i: int) -> bool:
		if i < 40:
			(fleeing["thornback"] as Node2D).position.x = hermit.position.x + 86.0
		if i == 15:
			fleeing["ran"] = hermit.position.x - start
			fleeing["animation"] = hermit.call("animation")
		if i == 40:
			(fleeing["thornback"] as Node).queue_free()
		return false
	var seen := await _follow_hermit(hermit, 660, watch)
	var home_now := hermit.position.x
	level.free()
	var order: Array = seen["order"]
	var at: Array = seen["at"]
	var k := order.find("Flee/" + below)
	if k < 0 or k > 1:
		return "with a thornback 86 px off he went %s; expected Flee pushed on top of %s" % [", ".join(order), below]
	if fleeing["ran"] > -3.0 or fleeing["animation"] != "flee":
		return "fleeing, he moved %.0f px playing %s; expected him to run left, away from it, playing flee" % [fleeing["ran"], fleeing["animation"]]
	if order.size() < k + 2 or order[k + 1] != below:
		return "after the thornback he went %s; expected Flee to pop back to %s" % [", ".join(order), below]
	var fled: float = at[k + 1] - at[k]
	if fled < 2.0 or fled > 2.7:
		return "he stayed in Flee %.2f s; expected to run until clear, then 2 s safe before he pops" % fled
	if absf(home_now - _hermit_home().x) > HERMIT_RANGE + 1.0:
		return "ten seconds after fleeing he was at x %.0f; expected him back within %.0f px of home" % [home_now, HERMIT_RANGE]
	return ""


func test_s24_a_talk_picks_up_after_a_flight() -> Variant:
	var opened := await _open_hermit(_hermit_home() + Vector2(-26, 0))
	var level := opened[0] as Node2D
	var hermit := opened[2] as Node2D
	if hermit == null:
		level.free()
		return "%s needs the hermit" % _hermit_level().get_file().get_basename()
	var hints: PackedStringArray = hermit.get("hints")
	# Into the second line.
	for i in 600:
		await get_tree().physics_frame
		_answer(hermit)
		if _bubble_text(hermit) == hints[1]:
			break
	Input.action_release(&"talk")
	var before := _pile(hermit)
	var thornback := (load(THORNBACK_SCENE) as PackedScene).instantiate() as Node2D
	thornback.position = _hermit_home() + Vector2(86, 0)
	level.add_child(thornback)
	await _wait_physics(10)
	var during := _pile(hermit)
	var bubble_open := (hermit.get_node("Bubble") as CanvasItem).visible
	thornback.queue_free()
	var seen := await _until_talked(hermit, 900)
	level.free()
	if not before.begins_with("Talk/"):
		return "he never got to his second line"
	if during != "Flee/" + before:
		return "a thornback mid-talk left him in %s; expected Flee pushed on %s: three deep" % [during, before]
	if bubble_open:
		return "the bubble stayed open while he fled; Talk's exit() should close it"
	var order: Array = seen["order"]
	if order.size() < 2 or order[1] != before:
		return "after the flight he went %s; expected Flee to pop back to %s" % [", ".join(order), before]
	var lines: Array = seen["lines"]
	if lines.is_empty() or lines[0] != hints[1]:
		return "back from the flight he said %s; expected him to pick up at the line he was on: %s" % [lines, hints[1]]
	return ""


func test_s24_he_greets_a_hero_who_waited() -> Variant:
	var opened := await _open_hermit(_hermit_far())
	var level := opened[0] as Node2D
	var hero := opened[1] as CharacterBody2D
	var hermit := opened[2] as Node2D
	if hermit == null:
		level.free()
		return "%s needs the hermit" % _hermit_level().get_file().get_basename()
	var thornback := (load(THORNBACK_SCENE) as PackedScene).instantiate() as Node2D
	thornback.position = _hermit_home() + Vector2(86, 0)
	level.add_child(thornback)
	for i in 60:
		await get_tree().physics_frame
		if _tb_state(hermit) == "Flee":
			break
	var fleeing := _tb_state(hermit) == "Flee"
	# The hero comes up while he runs, and waits beside him.
	hero.position = hermit.position + Vector2(-16, 0)
	await _wait_physics(10)
	thornback.queue_free()
	var seen := await _until_talked(hermit, 1200)
	# Talked out, with the hero still beside him: no second greeting.
	var after := await _follow_hermit(hermit, 240)
	level.free()
	if not fleeing:
		return "a thornback 86 px off never made him flee"
	var order: Array = seen["order"]
	var k := order.find("Notice/Sit")
	if k < 0 or not "Flee/Sit" in order.slice(0, k):
		return "with the hero beside him while he fled he went %s; expected him to notice them once Flee had popped" % ", ".join(order)
	if (after["order"] as Array).any(func(s: String) -> bool: return s.begins_with("Notice")):
		return "after the talk, with the hero still there, he went %s; expected one greeting a visit" % ", ".join(after["order"])
	return ""


func test_s24_the_watchdog_pops_a_pushed_state() -> Variant:
	var opened := await _open_hermit(_hermit_home() + Vector2(-20, 0))
	var level := opened[0] as Node2D
	var hermit := opened[2] as Node2D
	if hermit == null:
		level.free()
		return "%s needs the hermit" % _hermit_level().get_file().get_basename()
	for i in 120:
		await get_tree().physics_frame
		_answer(hermit)
		if _tb_state(hermit) == "Talk":
			break
	Input.action_release(&"talk")
	var before := _pile(hermit)
	# A talk that would never end, as a bug might make it.
	hermit.get_node("Machine/Talk").set("time_limit", 0.2)
	await _wait_physics(20)
	var after := _pile(hermit)
	level.free()
	if not before.begins_with("Talk/"):
		return "beside the hero he never got to Talk"
	if after != before.get_slice("/", 1):
		return "Talk outstayed its limit and the stack went from %s to %s; expected the watchdog to pop it back to %s" % [before, after, before.get_slice("/", 1)]
	return ""


func test_s24_f3_shows_what_waits_below() -> Variant:
	var opened := await _open_hermit(_hermit_home() + Vector2(-20, 0))
	var level := opened[0] as Node2D
	var hermit := opened[2] as Node2D
	if hermit == null:
		level.free()
		return "%s needs the hermit" % _hermit_level().get_file().get_basename()
	var overlay := level.get_node("StateOverlay") as CanvasLayer
	overlay.visible = true
	for i in 120:
		await get_tree().physics_frame
		_answer(hermit)
		if _tb_state(hermit) == "Talk":
			break
	Input.action_release(&"talk")
	await get_tree().process_frame
	await get_tree().process_frame
	var column := ""
	for label: Node in overlay.get_node("Columns").get_children():
		if (label as Label).text.begins_with("Hermit Machine"):
			column = (label as Label).text
	var pile := _pile(hermit)
	level.free()
	if column == "":
		return "F3 shows no Hermit Machine column"
	var below := pile.get_slice("/", 1)
	if not pile.begins_with("Talk/") or not column.ends_with("under: %s" % below):
		return "with %s, F3's column ends \"%s\"; expected a last line \"under: %s\"" % [pile, column.get_slice("\n", column.get_slice_count("\n") - 1), below]
	return ""


# Step 25: the gate and the level's flow -------------------------------------

const GATE_SCENE := "res://scenes/gate.tscn"
const CARD_SCENE := "res://scenes/level_card.tscn"
const FLOW_STATES := {"Intro": ["Play"], "Play": ["Cleared"], "Cleared": ["Exit"], "Exit": []}
const GATE_STATES := {"Closed": ["Opening"], "Opening": ["Open"], "Open": []}
const GATE_AT := Vector2(624, 128)
const HERO_START := Vector2(48, 128)


func _flow_state(level: Node) -> String:
	var flow := level.get_node_or_null("Flow")
	if flow == null or flow.get("state") == null:
		return ""
	return String((flow.get("state") as Node).name)


func _gate_state(level: Node) -> String:
	return _tb_state(level.get_node("Gate"))


# The level as the player gets it, intro and all. Of the ACTORS, only those
# in `keep` stay.
func _open_level_with_intro(keep: PackedStringArray = []) -> Node2D:
	var level := (load(LEVEL_SCENE) as PackedScene).instantiate() as Node2D
	for actor in ACTORS:
		var node := level.get_node_or_null(actor)
		if node != null and not actor in keep:
			level.remove_child(node)
			node.free()
	add_child(level)
	return level


# Whether `machine` holds exactly the states in `rules`, in order, each with
# a script that extends the class `base` and the Goes To the rules give.
func _machine_rules(machine: Node, rules: Dictionary, base: StringName) -> String:
	if machine == null or _class_of(machine) != "StateMachine":
		return "needs a Machine node with state_machine.gd"
	var names := machine.get_children().map(func(n: Node) -> String: return String(n.name))
	if names != rules.keys():
		return "holds %s; expected %s" % [names, rules.keys()]
	for state: Node in machine.get_children():
		var script := state.get_script() as Script
		var parent := null if script == null else script.get_base_script()
		if parent == null or parent.get_global_name() != base:
			return "%s needs a script that extends %s" % [state.name, base]
		var goes: Array = (state.get("goes_to") as Array).map(func(s: StringName) -> String: return String(s))
		if goes != rules[String(state.name)]:
			return "%s goes to %s; expected %s" % [state.name, goes, rules[String(state.name)]]
	return ""


# The parts the level's flow needs: without them a test has nothing to watch.
func _missing_flow(level: Node) -> String:
	for part in ["Flow", "Card", "Gate"]:
		if level.get_node_or_null(part) == null:
			return "forest_1 has no %s yet: the level needs Flow, Card and Gate to play out" % part
	return ""


func _connected(from: Node, signal_name: StringName, to: Node, method: String) -> bool:
	for connection: Dictionary in from.get_signal_connection_list(signal_name):
		var callable: Callable = connection["callable"]
		if callable.get_object() == to and callable.get_method() == method:
			return true
	return false


func test_s25_the_level_is_a_machine() -> Variant:
	var level := (load(LEVEL_SCENE) as PackedScene).instantiate()
	var err := ""
	var flow := level.get_node_or_null("Flow")
	var gate := level.get_node_or_null("Gate")
	var card := level.get_node_or_null("Card")
	if _class_of(level) != "Level" or not level.has_signal(&"cleared"):
		err = "forest_1's root needs level.gd with class_name Level and a signal cleared"
	elif level.get("number") != 1 or level.get("title") != "The Clearing":
		err = "the level's Number is %s and Title '%s'; expected 1 and The Clearing" % [level.get("number"), level.get("title")]
	elif _machine_rules(flow, FLOW_STATES, &"LevelState") != "":
		err = "the level's Flow %s" % _machine_rules(flow, FLOW_STATES, &"LevelState")
	elif (flow.get("initial_state") as Node).name != &"Intro":
		err = "Flow's Initial State must be Intro"
	elif flow.get_node("Intro").get("time_limit") <= 0.0 or flow.get_node("Intro").get("fallback") != &"Play":
		err = "Intro needs a Time Limit, with Fallback Play: a card that never goes is a bug"
	elif card == null or card.scene_file_path != CARD_SCENE:
		err = "forest_1 needs a Card: an instance of level_card.tscn"
	elif gate == null or gate.scene_file_path != GATE_SCENE:
		err = "forest_1 needs a Gate: an instance of gate.tscn"
	elif (gate as Node2D).position != GATE_AT:
		err = "the Gate is at %s; expected %s, in the opening at the right end" % [(gate as Node2D).position, GATE_AT]
	elif not _connected(level, &"cleared", gate, "open"):
		err = "connect the level's cleared signal to the Gate's open() (Node dock > Signals)"
	elif not _connected(gate, &"entered", level, "leave"):
		err = "connect the Gate's entered signal to the level's leave() (Node dock > Signals)"
	level.free()
	if err == "":
		var thornback := (load(THORNBACK_SCENE) as PackedScene).instantiate()
		if not thornback.is_in_group(&"enemies"):
			err = "thornback.tscn's root needs the group enemies (Node dock > Groups)"
		thornback.free()
	return err


func test_s25_the_gate_is_a_machine() -> Variant:
	if not ResourceLoader.exists(GATE_SCENE):
		return "%s is missing" % GATE_SCENE
	var gate := (load(GATE_SCENE) as PackedScene).instantiate()
	var err := ""
	var sprite := gate.get_node_or_null("Sprite") as AnimatedSprite2D
	var way := gate.get_node_or_null("Way") as Area2D
	if not gate is StaticBody2D or _class_of(gate) != "Gate" or not gate.has_signal(&"entered"):
		err = "gate.tscn's root needs to be a StaticBody2D with gate.gd (class_name Gate, signal entered)"
	elif gate.get("collision_layer") != 1:
		err = "the gate is part of the world: Collision Layer 1 only"
	elif sprite == null or sprite.sprite_frames == null or not "forest_gate" in sprite.sprite_frames.resource_path \
			or sprite.offset != Vector2(0, -24):
		err = "the gate needs an AnimatedSprite2D Sprite with forest_gate.tres and Offset (0, -24)"
	elif way == null or way.collision_mask != 2 or way.collision_layer != 0 or way.monitoring:
		err = "the gate needs an Area2D Way, Layer none, Mask 2 (hero), Monitoring off until it opens"
	elif _machine_rules(gate.get_node_or_null("Machine"), GATE_STATES, &"GateState") != "":
		err = "the gate's Machine %s" % _machine_rules(gate.get_node_or_null("Machine"), GATE_STATES, &"GateState")
	elif (gate.get_node("Machine").get("initial_state") as Node).name != &"Closed":
		err = "the gate's Machine needs Initial State: Closed"
	gate.free()
	return err


func test_s25_both_ends_are_open_with_edges() -> Variant:
	var scene := (load(LEVEL_SCENE) as PackedScene).instantiate()
	var ground := scene.get_node("Ground") as TileMapLayer
	var err := ""
	for x in [0, 1, 38, 39]:
		for y in range(3, 8):
			if err == "" and ground.get_cell_source_id(Vector2i(x, y)) != -1:
				err = "Ground still has a tile at (%d, %d): erase the banks at both ends, rows 3 to 7" % [x, y]
		if err == "" and ground.get_cell_atlas_coords(Vector2i(x, 8)) != Vector2i(1, 0):
			err = "the floor at (%d, 8) needs the plain grass tile, so the floor runs to the edge" % x
	scene.free()
	if err != "":
		return err
	var level := await _open_level([])
	var space := level.get_world_2d().direct_space_state
	var checks: Dictionary[Vector2, bool] = {
		Vector2(-4, 100): true, Vector2(644, 100): true, Vector2(8, 100): false, Vector2(632, 70): false}
	for at in checks:
		var query := PhysicsPointQueryParameters2D.new()
		query.position = at
		var solid := not space.intersect_point(query).is_empty()
		if err == "" and solid != checks[at]:
			err = "the point %s is %s; expected %s (Edges: a WorldBoundaryShape2D at x 0 and at x 640)" % [
					at, "solid" if solid else "open", "solid" if checks[at] else "open"]
	var hero := level.get_node("Hero") as Node2D
	Input.action_press(&"move_left")
	await _wait_physics(60)
	Input.action_release(&"move_left")
	var at_x := hero.position.x
	level.free()
	if err == "" and (at_x < 0.0 or at_x > 10.0):
		return "walking left, the hero stopped at x %.1f; expected the left Edge to stop them at the screen's edge" % at_x
	return err


func test_s25_the_intro_walks_the_hero_in() -> Variant:
	var level := _open_level_with_intro()
	var missing := _missing_flow(level)
	if missing != "":
		level.free()
		return missing
	var hero := level.get_node("Hero") as Node2D
	var card := level.get_node("Card") as CanvasLayer
	var seen := {"start_x": hero.position.x, "state": _flow_state(level), "card": card.visible,
			"number": (card.get_node("Panel/Lines/Number") as Label).text,
			"title": (card.get_node("Panel/Lines/Title") as Label).text}
	# The player can't hurry it: pressing right does nothing.
	Input.action_press(&"move_right")
	var played_at := -1.0
	for i in 240:
		await get_tree().physics_frame
		if i == 50:
			seen["walked_to"] = hero.position
			Input.action_release(&"move_right")
		if _flow_state(level) == "Play":
			played_at = (i + 1) / 60.0
			break
	Input.action_release(&"move_right")
	await _wait_physics(30)
	var card_after := card.visible
	Input.action_press(&"move_right")
	await _wait_physics(20)
	Input.action_release(&"move_right")
	var moved := hero.position.x - HERO_START.x
	level.free()
	if seen["state"] != "Intro":
		return "the level began in %s; expected Intro" % seen["state"]
	if seen["start_x"] > -8.0:
		return "the hero began at x %.0f; expected them off the screen to the left, 64 px before the start" % seen["start_x"]
	if not seen["card"] or seen["number"] != "Forest 1" or seen["title"] != "The Clearing":
		return "the card showed %s / '%s' / '%s'; expected it open with Forest 1 and The Clearing" % [
				seen["card"], seen["number"], seen["title"]]
	if seen.get("walked_to") != HERO_START:
		return "0.8 s in, holding right, the hero was at %s; expected them walked in to %s, deaf to the stick" % [
				seen.get("walked_to"), HERO_START]
	if played_at < 2.6 or played_at > 2.8:
		return "Play began %.2f s in; expected 0.7 s of walking, then the card's 2 s" % played_at
	if card_after:
		return "the card was still up half a second into Play"
	if moved < 5.0:
		return "in Play, holding right moved the hero %.1f px; expected them back in the player's hands" % moved
	return ""


func test_s25_a_press_ends_the_card() -> Variant:
	var level := _open_level_with_intro()
	var missing := _missing_flow(level)
	if missing != "":
		level.free()
		return missing
	var hero := level.get_node("Hero") as Node2D
	await _wait_physics(50)
	Input.action_press(&"jump")
	await get_tree().physics_frame
	Input.action_release(&"jump")
	var played_at := -1
	for i in 10:
		await get_tree().physics_frame
		if _flow_state(level) == "Play":
			played_at = i + 1
			break
	var highest := hero.position.y
	for i in 20:
		await get_tree().physics_frame
		highest = minf(highest, hero.position.y)
	var flow := _flow_state(level)
	level.free()
	if played_at < 0:
		return "jump pressed during the card, and ten frames later the level was still in %s; expected Play" % flow
	if highest < HERO_START.y - 1.0:
		return "the press that closed the card also made the hero jump"
	return ""


func test_s25_beating_the_enemies_clears_the_level() -> Variant:
	var level := await _open_level(["Thornback"])
	var missing := _missing_flow(level)
	if missing != "":
		level.free()
		return missing
	var thornback := level.get_node("Thornback")
	var overlay := level.get_node("StateOverlay") as CanvasLayer
	overlay.visible = true
	await _wait_physics(5)
	var before := {"left": level.get("enemies_left"), "flow": _flow_state(level), "gate": _gate_state(level)}
	thornback.emit_signal(&"beaten")
	await _wait_physics(2)
	var cleared := _flow_state(level)
	var toast := get_node("/root/Toast")
	var said := (toast.get_node("Row/Panel/Message") as Label).text if (toast as CanvasLayer).visible else ""
	var order: Array[String] = []
	for i in 90:
		await get_tree().physics_frame
		if order.is_empty() or order.back() != _gate_state(level):
			order.append(_gate_state(level))
	await get_tree().process_frame
	var shut := (level.get_node("Gate/Shape") as CollisionShape2D).disabled
	var columns := overlay.get_node("Columns").get_children().map(
			func(l: Node) -> String: return (l as Label).text.get_slice("\n", 0))
	level.free()
	if before["left"] != 1 or before["flow"] != "Play" or before["gate"] != "Closed":
		return "with one thornback the level counted %s enemies, in %s, the gate %s; expected 1, Play, Closed" % [
				before["left"], before["flow"], before["gate"]]
	if cleared != "Cleared":
		return "the thornback's beaten signal left the level in %s; expected Cleared" % cleared
	if said != "The way out is open":
		return "the toast said '%s'; expected The way out is open" % said
	if order != ["Closed", "Opening", "Open"] and order != ["Opening", "Open"]:
		return "the gate went %s; expected Opening, then Open" % ", ".join(order)
	if not shut:
		return "the open gate is still solid: Open turns its Shape off"
	if not "Level Flow" in columns or not "Gate Machine" in columns:
		return "F3 showed %s; expected columns for Level Flow and Gate Machine too" % [columns]
	return ""


func test_s25_a_shut_gate_blocks_the_way() -> Variant:
	var level := await _open_level(["Thornback"])
	var missing := _missing_flow(level)
	if missing != "":
		level.free()
		return missing
	var hero := level.get_node("Hero") as Node2D
	hero.position = Vector2(560, 128)
	Input.action_press(&"move_right")
	await _wait_physics(60)
	Input.action_release(&"move_right")
	var at := hero.position.x
	var flow := _flow_state(level)
	level.free()
	if at > 612.0 - 4.0:
		return "the hero walked to x %.0f through the shut gate; its Shape should stop them at about 607" % at
	if flow != "Play":
		return "at the shut gate the level went to %s; expected it to stay in Play" % flow
	return ""


# Until step 26 the way out ends on the end screen; then it leads on.
func test_s25_s25_the_open_gate_lets_the_hero_out() -> Variant:
	var level := await _open_level([])
	var missing := _missing_flow(level)
	if missing != "":
		level.free()
		return missing
	var hero := level.get_node("Hero") as Node2D
	await _wait_physics(60)
	var gate := _gate_state(level)
	hero.position = Vector2(560, 128)
	Input.action_press(&"move_right")
	var order: Array[String] = [_flow_state(level)]
	for i in 90:
		await get_tree().physics_frame
		if order.back() != _flow_state(level):
			order.append(_flow_state(level))
		if _flow_state(level) == "Exit":
			break
	Input.action_release(&"move_right")
	var heading := ""
	for i in 90:
		await get_tree().process_frame
		if get_tree().paused:
			heading = (level.get_node("EndScreen/Dim/Panel/Menu/Heading") as Label).text
			break
	var out_x := hero.position.x
	get_tree().paused = false
	level.free()
	if gate != "Open":
		return "a second after a level with no enemies began, its gate was %s; expected Open" % gate
	if order.back() != "Exit":
		return "walking into the open gate the level went %s; expected Exit" % ", ".join(order)
	if out_x < 660.0:
		return "the hero walked out only to x %.0f; expected them off the right edge" % out_x
	if heading != "Cleared":
		return "after the way out the end screen said '%s'; expected Cleared" % heading
	return ""


# Step 26: the forest ---------------------------------------------------------

const SHRINE_SCENE := "res://scenes/shrine.tscn"
const BERRY_SCENE := "res://scenes/berry_bush.tscn"
const BRAMBLE_SCENE := "res://scenes/bramble.tscn"
const LEVELS := ["res://scenes/forest_1.tscn", "res://scenes/forest_2.tscn", "res://scenes/forest_3.tscn"]
const LEVEL_TITLES := ["The Clearing", "The Hollow", "The Old Stones"]
# What each level holds, by name: [scene, position].
const LEVEL_ACTORS := [
	{"Dummy": ["dummy", Vector2(150, 128)], "FallingLog": ["falling_log", Vector2(248, 128)],
		"Shrine": ["shrine", Vector2(200, 128)], "Berries": ["berry_bush", Vector2(576, 128)],
		"Thornback": ["thornback", Vector2(320, 128)]},
	{"Hermit": ["hermit", Vector2(104, 128)], "Bramble": ["bramble", Vector2(440, 128)],
		"Shrine": ["shrine", Vector2(352, 128)], "Berries": ["berry_bush", Vector2(312, 128)],
		"Thornback": ["thornback", Vector2(560, 128)]},
	{"FallingLog": ["falling_log", Vector2(184, 128)], "ThornTrap": ["thorn_trap", Vector2(88, 128)],
		"Shrine": ["shrine", Vector2(232, 128)], "Berries": ["berry_bush", Vector2(392, 48)],
		"Thornback": ["thornback", Vector2(320, 128)], "Thornback2": ["thornback", Vector2(512, 128)]},
]
const SHRINE_AT_2 := Vector2(352, 128)


func _saves() -> Node:
	return get_node("/root/Saves")


# A saved run, as a shrine would leave it: level, shrine, hearts.
func _save_run_at(level_number: int, shrine: int, hearts: int) -> void:
	_saves().set(&"state", {"level": level_number, "checkpoint": shrine, "health": hearts, "healed": false})
	_saves().call("save_run")
	_saves().set(&"state", {})


# A scene change replaces the tree's current scene; the tests' own levels
# are children of the test, so both go at the end.
func _free_current_scene() -> void:
	var scene := get_tree().current_scene
	if scene != null:
		scene.free()
	get_tree().paused = false


func _toast_text() -> String:
	var toast := get_node("/root/Toast") as CanvasLayer
	return (toast.get_node("Row/Panel/Message") as Label).text if toast.visible else ""


func test_s26_three_levels() -> Variant:
	var script := load("res://scripts/level.gd") as Script
	var order: Variant = script.get_script_constant_map().get("LEVELS")
	if order == null or Array(order) != LEVELS:
		return "level.gd needs const LEVELS, the three levels' scenes in order: %s" % [LEVELS]
	for i in LEVELS.size():
		if not ResourceLoader.exists(LEVELS[i]):
			return "%s is missing" % LEVELS[i]
		var level := (load(LEVELS[i]) as PackedScene).instantiate() as Node2D
		var err := ""
		var gate := level.get_node_or_null("Gate") as Node2D
		var right := level.get_node_or_null("Edges/Right") as Node2D
		if level.get("number") != i + 1 or level.get("title") != LEVEL_TITLES[i]:
			err = "its Number is %s and Title '%s'; expected %d and %s" % [level.get("number"), level.get("title"), i + 1, LEVEL_TITLES[i]]
		elif _machine_rules(level.get_node_or_null("Flow"), FLOW_STATES, &"LevelState") != "":
			err = "its Flow %s" % _machine_rules(level.get_node_or_null("Flow"), FLOW_STATES, &"LevelState")
		elif level.get_node_or_null("Card") == null or right == null or right.position.x != 640.0:
			err = "it needs a Card, and Edges with Right at x 640"
		elif gate == null or gate.position != GATE_AT:
			err = "it needs the Gate at %s" % GATE_AT
		elif not _connected(level, &"cleared", gate, "open") or not _connected(gate, &"entered", level, "leave"):
			err = "connect its cleared to the Gate's open(), and the Gate's entered to its leave()"
		else:
			for actor: String in LEVEL_ACTORS[i]:
				var node := level.get_node_or_null(actor) as Node2D
				var want: Array = LEVEL_ACTORS[i][actor]
				if node == null or node.scene_file_path != "res://scenes/%s.tscn" % want[0]:
					err = "it needs %s, an instance of %s.tscn" % [actor, want[0]]
				elif node.position != want[1]:
					err = "its %s is at %s; expected %s" % [actor, node.position, want[1]]
				if err != "":
					break
		if err == "" and i == 0 and level.get_node_or_null("Hermit") != null:
			err = "the hermit has moved to forest_2: take him out of forest_1"
		level.free()
		if err != "":
			return "%s: %s" % [LEVELS[i].get_file().get_basename(), err]
	return ""


func test_s26_logs_are_platforms() -> Variant:
	if ProjectSettings.get_setting("layer_names/2d_physics/layer_6", "") != "platforms":
		return "name 2D physics layer 6 'platforms' (Project Settings > Layer Names > 2D Physics)"
	var tiles := load("res://scenes/forest_tiles.tres") as TileSet
	if tiles.get_physics_layers_count() != 2 or tiles.get_physics_layer_collision_layer(1) != 32:
		return "the TileSet needs a second physics layer, its Collision Layer 6 (platforms) only"
	var source := tiles.get_source(0) as TileSetAtlasSource
	for x in [2, 3, 4]:
		var data := source.get_tile_data(Vector2i(x, 1), 0)
		if data.get_collision_polygons_count(0) != 0 or data.get_collision_polygons_count(1) != 1 \
				or not data.is_collision_polygon_one_way(1, 0):
			return "the log tile (%d, 1) needs its one-way polygon on physics layer 1, platforms, and none on 0" % x
	var hero := (load("res://scenes/hero.tscn") as PackedScene).instantiate() as CollisionObject2D
	var mask := hero.collision_mask
	hero.free()
	if mask != 1 | 32:
		return "the hero's Collision Mask is %d; expected layers 1 (world) and 6 (platforms)" % mask
	return ""


func test_s26_down_and_jump_drops_through_a_log() -> Variant:
	if not ResourceLoader.exists(LEVEL_2_SCENE):
		return "%s is missing" % LEVEL_2_SCENE
	var level := await _open_level([], LEVEL_2_SCENE)
	var hero := level.get_node("Hero") as CharacterBody2D
	# On the log bridge over the hollow.
	hero.position = Vector2(336, 79)
	await _wait_physics(20)
	var stood := hero.position.y
	Input.action_press(&"down")
	Input.action_press(&"jump")
	await get_tree().physics_frame
	Input.action_release(&"jump")
	await _wait_physics(45)
	Input.action_release(&"down")
	var dropped := hero.position.y
	var mask := hero.collision_mask
	# And back up through it from below.
	Input.action_press(&"jump")
	await _wait_physics(30)
	Input.action_release(&"jump")
	await _wait_physics(30)
	var back := hero.position.y
	# On the ground, down and jump is a jump.
	hero.position = Vector2(560, 127)
	await _wait_physics(10)
	Input.action_press(&"down")
	Input.action_press(&"jump")
	await _wait_physics(12)
	Input.action_release(&"down")
	Input.action_release(&"jump")
	var jumped := hero.position.y
	level.free()
	if absf(stood - 80.0) > 1.0:
		return "the hero didn't stand on the log bridge at y 80 (stood at %.0f): the logs must stop them from above" % stood
	if absf(dropped - 128.0) > 1.0:
		return "after down and jump on the bridge the hero was at y %.0f; expected them dropped to the hollow's floor, 128" % dropped
	if mask != 1 | 32:
		return "the hero's mask was %d after the drop; expected 33 again: drop_through() must give the platforms back" % mask
	if absf(back - 80.0) > 1.0:
		return "jumping from the hollow, the hero came down at y %.0f; expected back on the bridge, 80" % back
	if jumped > 110.0:
		return "down and jump on the ground left the hero at y %.0f; expected a jump" % jumped
	return ""


func test_s26_the_bramble_lets_the_hero_by_going_right() -> Variant:
	if not ResourceLoader.exists(LEVEL_2_SCENE):
		return "%s is missing" % LEVEL_2_SCENE
	if not ResourceLoader.exists(BRAMBLE_SCENE):
		return "%s is missing" % BRAMBLE_SCENE
	var bramble := (load(BRAMBLE_SCENE) as PackedScene).instantiate()
	var shape := bramble.get_node_or_null("Shape") as CollisionShape2D
	var err := ""
	if not bramble is StaticBody2D or bramble.get("collision_layer") != 1:
		err = "bramble.tscn's root must be a StaticBody2D on layer 1 (world)"
	elif shape == null or not shape.one_way_collision or shape.one_way_collision_direction != Vector2(-1, 0):
		err = "the bramble's Shape needs One Way Collision on, with Direction (-1, 0): it stops what moves left"
	bramble.free()
	if err != "":
		return err
	var level := await _open_level(["Bramble"], LEVEL_2_SCENE)
	var hero := level.get_node("Hero") as Node2D
	hero.position = Vector2(400, 127)
	await _wait_physics(5)
	Input.action_press(&"move_right")
	await _wait_physics(60)
	Input.action_release(&"move_right")
	var through := hero.position.x
	Input.action_press(&"move_left")
	await _wait_physics(60)
	Input.action_release(&"move_left")
	var back := hero.position.x
	level.free()
	if through < 460.0:
		return "walking right from x 400 the hero got to %.0f; expected through the bramble at 440" % through
	if back < 444.0:
		return "walking back left the hero got to %.0f; expected the bramble to stop them at about 449" % back
	return ""


func test_s26_berries_heal_a_hurt_hero_once() -> Variant:
	if not ResourceLoader.exists(BERRY_SCENE):
		return "%s is missing" % BERRY_SCENE
	var full := await _open_level(["Berries"])
	var hero := full.get_node("Hero") as Node2D
	var bush := full.get_node("Berries")
	hero.position = Vector2(540, 127)
	Input.action_press(&"move_right")
	await _wait_physics(40)
	Input.action_release(&"move_right")
	var left_for_later: bool = not bush.get("picked")
	full.free()
	var level := await _open_level(["Berries"])
	hero = level.get_node("Hero") as Node2D
	bush = level.get_node("Berries")
	_game().call("set_health", 2)
	hero.position = Vector2(540, 127)
	Input.action_press(&"move_right")
	await _wait_physics(40)
	Input.action_release(&"move_right")
	var after := int(_game().call("health"))
	var frame := (bush.get_node("Sprite") as Sprite2D).frame
	_game().call("set_health", 1)
	Input.action_press(&"move_left")
	await _wait_physics(40)
	Input.action_release(&"move_left")
	Input.action_press(&"move_right")
	await _wait_physics(40)
	Input.action_release(&"move_right")
	var again := int(_game().call("health"))
	level.free()
	if not left_for_later:
		return "a hero with every heart ate the berries; they are for a hurt hero"
	if after != 4 or frame != 3:
		return "a hero with 2 hearts walked into the bush and had %d, the bush showing frame %d; expected 4, and frame 3, picked" % [after, frame]
	if again != 1:
		return "the bush healed the hero a second time"
	return ""


func test_s26_a_shrine_saves_the_run() -> Variant:
	if not ResourceLoader.exists(LEVEL_2_SCENE):
		return "%s is missing" % LEVEL_2_SCENE
	if not ResourceLoader.exists(SHRINE_SCENE):
		return "%s is missing" % SHRINE_SCENE
	var level := await _open_level(["Shrine"], LEVEL_2_SCENE)
	var hero := level.get_node("Hero") as Node2D
	var shrine := level.get_node("Shrine")
	_game().call("set_health", 2)
	hero.position = Vector2(320, 127)
	Input.action_press(&"move_right")
	await _wait_physics(30)
	Input.action_release(&"move_right")
	var said := _toast_text()
	var lit := (shrine.get_node("Sprite") as Sprite2D).frame
	var path: String = _saves().call("slot_path", 1)
	var saved: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
	level.free()
	if lit != 1:
		return "the shrine shows frame %d after the hero touched it; expected 1, lit" % lit
	if saved == null:
		return "touching the shrine didn't save the run to %s" % path
	var state: Dictionary = (saved as Dictionary).get("state", {})
	if (saved as Dictionary).get("version") != 1.0 or state.get("level") != 2.0 or state.get("checkpoint") != 1.0 \
			or state.get("health") != 2.0:
		return "the shrine saved %s; expected version 1, level 2, checkpoint 1 and the hero's 2 hearts" % [saved]
	if said != "Saved at the shrine":
		return "the toast said '%s'; expected Saved at the shrine" % said
	return ""


func test_s26_continue_starts_at_the_shrine() -> Variant:
	if not ResourceLoader.exists(LEVEL_2_SCENE):
		return "%s is missing" % LEVEL_2_SCENE
	_save_run_at(2, 1, 2)
	if not _saves().call("load_run", 1):
		return "the saved run didn't load"
	# The title opens the first level, as Continue does.
	var first := (load(LEVEL_SCENE) as PackedScene).instantiate()
	add_child(first)
	await _wait_physics(3)
	var scene := get_tree().current_scene
	var err := ""
	if scene == null or scene.scene_file_path != LEVEL_2_SCENE:
		err = "Continue with a run saved in level 2 opened %s; expected forest_1 to go on to forest_2" % [
				scene.scene_file_path if scene else "nothing"]
	else:
		var hero := scene.get_node("Hero") as Node2D
		var card := scene.get_node("Card")
		if hero.position != SHRINE_AT_2:
			err = "the hero started at %s; expected at the shrine, %s, not walking in" % [hero.position, SHRINE_AT_2]
		elif (scene.get_node("Shrine/Sprite") as Sprite2D).frame != 1:
			err = "the shrine the run was saved at isn't lit"
		elif not (card as CanvasLayer).visible or (card.get_node("Panel/Lines/Title") as Label).text != "The Hollow":
			err = "the card should show The Hollow as the level opens"
		elif int(_game().call("health")) != 2:
			err = "the hero has %d hearts; expected the 2 the shrine saved" % _game().call("health")
	first.free()
	_free_current_scene()
	return err


func test_s26_the_way_out_leads_on() -> Variant:
	var level := await _open_level([])
	var hero := level.get_node("Hero") as Node2D
	await _wait_physics(70)
	hero.position = Vector2(590, 127)
	Input.action_press(&"move_right")
	var next: Node = null
	for i in 150:
		await get_tree().physics_frame
		next = get_tree().current_scene
		if next != null:
			break
	Input.action_release(&"move_right")
	await _wait_physics(2)
	next = get_tree().current_scene
	var err := ""
	if next == null or next.scene_file_path != LEVEL_2_SCENE:
		err = "through level 1's gate came %s; expected forest_2" % [next.scene_file_path if next else "nothing"]
	elif _game().call("level") != 2 or _game().call("checkpoint") != 0:
		err = "the run is in level %s at checkpoint %s; expected level 2, from its start" % [_game().call("level"), _game().call("checkpoint")]
	elif _flow_state(next) != "Intro" or (next.get_node("Hero") as Node2D).position.x > 0.0:
		err = "forest_2 should open with its intro, the hero walking in"
	level.free()
	_free_current_scene()
	return err


func test_s26_out_of_the_last_level_the_run_is_won() -> Variant:
	if not ResourceLoader.exists(LEVEL_3_SCENE):
		return "%s is missing" % LEVEL_3_SCENE
	var level := await _open_level([], LEVEL_3_SCENE)
	var hero := level.get_node("Hero") as Node2D
	await _wait_physics(70)
	hero.position = Vector2(590, 127)
	Input.action_press(&"move_right")
	for i in 150:
		await get_tree().physics_frame
		if get_tree().paused:
			break
	Input.action_release(&"move_right")
	var heading := (level.get_node("EndScreen/Dim/Panel/Menu/Heading") as Label).text
	var next_shown := (level.get_node("EndScreen/Dim/Panel/Menu/Next") as Control).visible
	var paused := get_tree().paused
	get_tree().paused = false
	level.free()
	if not paused or heading != "Out of the Forest":
		return "out of level 3's gate the end screen said '%s'; expected Out of the Forest" % heading
	if next_shown:
		return "the win screen offers only Return to Title"
	return ""


func test_s26_beaten_tries_again_from_the_last_shrine() -> Variant:
	if not ResourceLoader.exists(LEVEL_2_SCENE):
		return "%s is missing" % LEVEL_2_SCENE
	_save_run_at(2, 1, 1)
	_saves().call("load_run", 1)
	var level := await _open_level([], LEVEL_2_SCENE)
	_game().call("set_health", 0)
	level.get_node("Hero").emit_signal(&"died")
	await get_tree().process_frame
	var heading := (level.get_node("EndScreen/Dim/Panel/Menu/Heading") as Label).text
	(level.get_node("EndScreen/Dim/Panel/Menu/Next") as Button).pressed.emit()
	await _wait_physics(3)
	var scene := get_tree().current_scene
	var err := ""
	if heading != "Beaten":
		err = "with no hearts left the end screen said '%s'; expected Beaten" % heading
	elif scene == null or scene.scene_file_path != LEVEL_2_SCENE:
		err = "Retry opened %s; expected forest_2, where the run was saved" % [scene.scene_file_path if scene else "nothing"]
	elif (scene.get_node("Hero") as Node2D).position != SHRINE_AT_2:
		err = "after Retry the hero was at %s; expected at the shrine, %s" % [(scene.get_node("Hero") as Node2D).position, SHRINE_AT_2]
	elif int(_game().call("health")) != MAX_HEALTH:
		err = "after Retry the hero has %d hearts; expected all %d" % [_game().call("health"), MAX_HEALTH]
	level.free()
	_free_current_scene()
	return err


# Step 27: no state can get stuck --------------------------------------------

const BOT_SEEDS: Array[int] = [1, 2, 3]
const BOT_ACTIONS: Array[StringName] = [&"move_left", &"move_right", &"down", &"jump",
		&"attack", &"dash", &"guard", &"talk"]


# The overlay's bot in `level`, or null before step 27.
func _bot(level: Node) -> Node:
	return level.get_node_or_null("StateOverlay/Bot")


# Every record in `level`: [the node that keeps it, the record].
func _records(level: Node) -> Array:
	var found := []
	for node in get_tree().get_nodes_in_group(&"recorded"):
		if level.is_ancestor_of(node):
			found.append([node, node.get(&"record")])
	return found


func _tap(action: StringName) -> void:
	Input.action_press(action)
	await get_tree().physics_frame
	Input.action_release(action)
	await get_tree().physics_frame


func test_s27_every_machine_keeps_a_record() -> Variant:
	for i in LEVELS.size():
		var path: String = LEVELS[i]
		if not ResourceLoader.exists(path):
			return "%s is missing" % path
		var level := await _open_level(ACTORS, path)
		await _wait_physics(3)
		var err := ""
		var records := _records(level)
		var keepers: Array[Node] = []
		for pair: Array in records:
			keepers.append(pair[0] as Node)
		for node in get_tree().get_nodes_in_group(&"state_machines"):
			if level.is_ancestor_of(node) and not node in keepers:
				err = "%s's %s keeps no record: is it in the \"recorded\" group?" % [path.get_file(), node.call(&"title")]
		for node: Node in level.find_children("*", "", true, false):
			var kind := (node.get_script() as Script).resource_path.get_file() if node.get_script() else ""
			if kind in ["falling_log.gd", "thorn_trap.gd"] and not node in keepers:
				err = "%s's %s keeps no record" % [path.get_file(), node.name]
		for pair: Array in records:
			var record: Object = pair[1]
			if record == null:
				err = "%s's %s is in \"recorded\" but has no record" % [path.get_file(), (pair[0] as Node).name]
			elif (record.get(&"longest") as Dictionary).is_empty():
				err = "%s's %s noted none of its states" % [path.get_file(), record.get(&"title")]
		level.free()
		if err != "":
			return err
		if records.size() < 6:
			return "%s has %d records; expected one per machine, log and trap" % [path.get_file(), records.size()]
	return ""


func test_s27_the_watchdog_counts_its_catches() -> Variant:
	var level := await _open_level([])
	var hero := level.get_node("Hero")
	var machine := hero.get_node("Machine")
	var record: Object = machine.get(&"record")
	if record == null:
		level.free()
		return "the hero's Machine has no record"
	# A dash broken on purpose: its limit is far shorter than a dash.
	machine.get_node("Dash").set(&"time_limit", 0.05)
	record.call(&"clear")
	machine.call(&"transition_to", &"Dash")
	await _wait_physics(20)
	var err := ""
	if int(record.get(&"overruns")) != 1:
		err = "a dash with a limit of 0.05 s should be caught once; the record counts %s" % record.get(&"overruns")
	elif record.call(&"is_clean"):
		err = "a record whose watchdog fired says it is clean"
	elif not str(record.call(&"describe", &"Dash")).begins_with("Dash 0.0"):
		err = "the record describes the dash as '%s'; expected 'Dash 0.0x/0.05'" % record.call(&"describe", &"Dash")
	level.free()
	return err


# What the bot found: a respawn asks for 1.5 s of invincibility, and one
# soon after another made a single stay of 2.4 s, over the 2 s limit.
func test_s27_a_second_respawn_starts_a_new_stay() -> Variant:
	var level := await _open_level([])
	var hero := level.get_node("Hero")
	var invincibility := hero.get_node("Invincibility")
	var record: Object = invincibility.get(&"record")
	var start := (hero as Node2D).position
	hero.call(&"respawn", start)
	await _wait_physics(54)
	hero.call(&"respawn", start)
	await _wait_physics(120)
	var names: Array = (invincibility.get(&"history") as Array).map(func(entry: Dictionary) -> StringName: return entry["name"])
	var err := ""
	if record != null and int(record.get(&"overruns")) > 0:
		err = "two respawns 0.9 s apart tripped the watchdog: a longer ask should start the Invincible stay over"
	elif names.count(&"Invincible") < 2:
		err = "after two respawns the history is %s; expected Invincible twice, the second ask a stay of its own" % [names]
	elif invincibility.get(&"state").name != &"Vulnerable":
		err = "2 s after the second respawn the hero should be Vulnerable again, not %s" % invincibility.get(&"state").name
	level.free()
	return err


func test_s27_the_log_and_traps_keep_records() -> Variant:
	var level := await _open_level(["FallingLog", "ThornTrap"])
	await _wait_physics(150)
	var log_record: Object = level.get_node("FallingLog").get(&"record")
	var trap_record: Object = level.get_node("ThornTrap").get(&"record")
	var err := ""
	if log_record == null or trap_record == null:
		err = "the falling log and the thorn trap need a record each"
	elif not (log_record.get(&"longest") as Dictionary).has(&"Still"):
		err = "the log's record should name its states as Still, Shaking and so on; it has %s" % (log_record.get(&"longest") as Dictionary).keys()
	else:
		var limits := trap_record.get(&"limits") as Dictionary
		var phases: Array = level.get_node("ThornTrap").get(&"phases")
		for phase: Resource in phases:
			if limits.has(phase.get(&"name")) and not is_equal_approx(float(limits[phase.get(&"name")]), float(phase.get(&"time"))):
				err = "the trap's %s should have its row's time, %.2f s, as its limit" % [phase.get(&"name"), phase.get(&"time")]
		if limits.size() < 2:
			err = "after 2.5 s the trap's record has %s; expected its rows by name" % limits.keys()
	level.free()
	return err


func test_s27_f4_runs_the_bot_and_the_overlay_reports() -> Variant:
	var level := await _open_level([])
	var bot := _bot(level)
	if bot == null:
		level.free()
		return "the StateOverlay needs a Bot node"
	var overlay := level.get_node("StateOverlay") as CanvasLayer
	await _tap(&"run_bot")
	var err := ""
	var pressed := false
	for i in 90:
		await get_tree().physics_frame
		for action in BOT_ACTIONS:
			pressed = pressed or Input.is_action_pressed(action)
	await get_tree().process_frame
	var report := overlay.get_node("Report") as Label
	if not bot.get(&"running"):
		err = "F4 should start the bot"
	elif not pressed:
		err = "in a second and a half the bot pressed nothing"
	elif not overlay.visible or not report.visible or (overlay.get_node("Columns") as Control).visible:
		err = "while the bot runs the overlay should show its report, not the columns"
	elif not report.text.begins_with("Bot: ") or not "Hero Machine: " in report.text:
		err = "the report should start 'Bot: ' and have a line for Hero Machine; it reads '%s'" % report.text
	if err == "":
		await _tap(&"run_bot")
		await get_tree().process_frame
		var still_held := BOT_ACTIONS.filter(func(action: StringName) -> bool: return Input.is_action_pressed(action))
		if bot.get(&"running"):
			err = "F4 again should stop the bot"
		elif not still_held.is_empty():
			err = "the stopped bot left %s held" % [still_held]
		elif not report.text.begins_with("Bot done"):
			err = "after the run the report should start 'Bot done'; it reads '%s'" % report.text.get_slice("\n", 0)
	if err == "":
		await _tap(&"show_states")
		await get_tree().process_frame
		if report.visible or not (overlay.get_node("Columns") as Control).visible or not overlay.visible:
			err = "F3 after the bot's run should go back to the columns"
	level.free()
	return err


# Three seeds of a minute of random play in `path`: no state stuck.
func _bot_plays(path: String) -> String:
	if not ResourceLoader.exists(path):
		return "%s is missing" % path
	for seed_value in BOT_SEEDS:
		var level := await _open_level(ACTORS, path)
		var bot := _bot(level)
		if bot == null:
			level.free()
			return "the StateOverlay needs a Bot node"
		bot.call(&"start", seed_value)
		var frames := 0
		while bot.get(&"running") and not get_tree().paused and frames < 4000:
			await get_tree().physics_frame
			frames += 1
		var err := ""
		if get_tree().paused:
			err = "with seed %d the game paused after %d frames: did the hero run out of hearts?" % [seed_value, frames]
		elif bot.get(&"running"):
			err = "with seed %d the bot was still running after 4000 frames" % seed_value
		elif int(bot.get(&"stuck")) != 0:
			var late: PackedStringArray = []
			for pair: Array in _records(level):
				var record: Object = pair[1]
				if not record.call(&"is_clean"):
					late.append("%s: the watchdog caught %s; late: %s" % [record.get(&"title"), record.call(&"caught_text"), record.call(&"late_states")])
			err = "with seed %d a state got stuck: %s" % [seed_value, ", ".join(late)]
		if bot.get(&"running"):
			bot.call(&"stop")
		get_tree().paused = false
		level.free()
		if err != "":
			return err
	return ""


func test_s27_no_state_gets_stuck_in_the_clearing() -> Variant:
	return await _bot_plays(LEVEL_SCENE)


func test_s27_no_state_gets_stuck_in_the_hollow() -> Variant:
	return await _bot_plays(LEVEL_2_SCENE)


func test_s27_no_state_gets_stuck_in_the_old_stones() -> Variant:
	return await _bot_plays(LEVEL_3_SCENE)
