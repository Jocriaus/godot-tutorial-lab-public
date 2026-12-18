# SPDX-License-Identifier: MIT
# Runs the tests in every tests/test_*.gd. Exit code 0 means pass.
# Each test file extends Node. Each test is a method named test_sNN_<what>,
# where NN is the lesson step that makes it pass, or test_sNN_sMM_<what> for
# something true only from step NN to step MM. Each is declared `-> Variant`
# and returns "" for a pass, "PENDING <why>", or a failure message; it may await.
# `-- --up-to=NN` tests the project as it stands after step NN: that is how
# tools/check_projects.sh tests each solutions/step-NN/ folder. Without it the
# project counts as finished, so tests that end at a step are skipped.
# `-- --report=<file>` also writes each result line to that file as it comes:
# that is how tests/run_tests.tscn shows them on screen.
# Every script outside tests/ must also compile, whether a test uses it or not.
# Run: godot --headless --path <project> --script res://tests/run_tests.gd [-- --up-to=NN]
#      [--report=<file>]
extends SceneTree

const TEST_DIR := "res://tests"
## Where the tests' saves go, never over the player's own.
const TEST_SAVES := "user://test_saves"
## Where the tests' settings go when a test closes the options and they
## are saved: never over the player's own.
const TEST_SETTINGS := "user://test_saves/settings.cfg"
const TEST_ACHIEVEMENTS := "user://test_saves/achievements.cfg"
const TEST_RECORDS := "user://test_saves/records.cfg"

var _passed: int = 0
var _failed: int = 0
var _pending: int = 0
var _report_file: FileAccess = null


# Notes the script errors a test causes. A script error stops only the
# function it happens in: the test goes on, and could pass while a node
# it opened crashed on the way.
class ScriptErrors extends Logger:
	var seen: Array[String] = []

	func _log_error(_function: String, file: String, line: int, code: String,
			rationale: String, _editor_notify: bool, error_type: int,
			_script_backtraces: Array[ScriptBacktrace]) -> void:
		if error_type == ERROR_TYPE_SCRIPT:
			var message := rationale if rationale != "" else code
			seen.append("%s (%s:%d)" % [message, file.get_file(), line])


func _initialize() -> void:
	# The root viewport joins the tree only after _initialize returns, and
	# nodes added before that never get _ready, so run the tests one step later.
	_run.call_deferred()


func _run() -> void:
	var up_to: int = 99
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--up-to="):
			up_to = arg.trim_prefix("--up-to=").to_int()
		elif arg.begins_with("--report="):
			_report_file = FileAccess.open(arg.trim_prefix("--report="), FileAccess.WRITE)
	var numbered := RegEx.create_from_string("^test_s(\\d\\d)_(?:s(\\d\\d)_)?")
	for path: String in _scripts("res://"):
		var script := load(path) as Script
		if script == null or not script.can_instantiate():
			_report("compile %s" % path, "does not compile (see the SCRIPT ERROR above)")
	var errors := ScriptErrors.new()
	OS.add_logger(errors)
	for path: String in _test_files():
		var script := load(path) as Script
		if script == null or not script.can_instantiate():
			_report(path.get_file(), "does not load (script error?)")
			continue
		var suite := script.new() as Node
		if suite == null:
			_report(path.get_file(), "must extend Node")
			continue
		root.add_child(suite)
		for method: Dictionary in script.get_script_method_list():
			var test_name: String = method["name"]
			if not test_name.begins_with("test_"):
				continue
			var found := numbered.search(test_name)
			if found == null:
				_report(test_name, "name it test_sNN_<what>, NN being the step that makes it pass")
				continue
			var first := found.get_string(1).to_int()
			var last := found.get_string(2).to_int() if found.get_string(2) != "" else 99
			if first > up_to or up_to > last:
				continue
			# A test that hits a script error returns its type's default, so a
			# crashed `-> String` test would return "" and pass. A crashed
			# `-> Variant` test returns null, which counts as a failure.
			var returns: Dictionary = method["return"]
			if returns["type"] != TYPE_NIL or not (returns["usage"] & PROPERTY_USAGE_NIL_IS_VARIANT):
				_report(test_name, "declare it '-> Variant' so a crash can't pass")
				continue
			# From step 38 the park autosaves as a turn begins, and the save is
			# written two frames after it is asked for: a test that closed the
			# park sooner would see it land in the next test's empty folder.
			for i in 3:
				await process_frame
			_fresh_run()
			errors.seen.clear()
			var outcome: Variant = await suite.call(test_name)
			if not outcome is String:
				outcome = "crashed (script error, no result)"
			elif outcome == "" and not errors.seen.is_empty():
				outcome = "script error: " + errors.seen[0]
			_report(test_name, outcome)
		suite.free()
	OS.remove_logger(errors)
	_say("%d passed, %d failed, %d pending" % [_passed, _failed, _pending])
	if _report_file:
		_report_file.close()
	# A sound still playing when its player is freed is let go by the audio
	# server a moment later. Quitting before then reports it as leaked. The
	# wait is in real time, as frames can run faster (godot --fixed-fps), and
	# a sound can outlast the test that started it, such as the toast's 2 s
	# chime for a player joining. So every sound stops first, and no toast may
	# start its sound during the wait.
	_clear_toast()
	for player in root.find_children("*", "AudioStreamPlayer", true, false):
		(player as AudioStreamPlayer).stop()
	var until := Time.get_ticks_msec() + 600
	while Time.get_ticks_msec() < until:
		await process_frame
	quit(1 if _failed > 0 else 0)


# Every test starts from a new run, in slot 1, with its saves in an empty
# folder of their own: a test that saves must not save over the player's
# party, or leave its own party to the next test. The settings a test saves
# (closing the options saves them), its achievements and its records go in
# that folder too.
func _fresh_run() -> void:
	_clear_toast()
	var settings := root.get_node_or_null("Settings")
	if settings != null:
		settings.set(&"path", TEST_SETTINGS)
	# The player's achievements, kept apart from the slots.
	var achievements := root.get_node_or_null("Achievements")
	if achievements != null:
		achievements.set(&"path", TEST_ACHIEVEMENTS)
		achievements.call(&"reset")
	# From step 7: the records, kept apart from the slots too.
	var records := root.get_node_or_null("Records")
	if records != null:
		records.set(&"path", TEST_RECORDS)
		records.call(&"reset")
	# From step 10: every seat open, as the join screen leaves it.
	var party := root.get_node_or_null("Party")
	if party != null and party.has_method(&"free_all_seats"):
		party.call(&"free_all_seats")
	var saves := root.get_node_or_null("Saves")
	if saves == null:
		return
	saves.set(&"save_dir", TEST_SAVES)
	saves.set(&"slot", 1)
	saves.set(&"slot_name", "")
	saves.set(&"state", {})
	var dir := ProjectSettings.globalize_path(TEST_SAVES)
	if DirAccess.dir_exists_absolute(dir):
		for file in DirAccess.get_files_at(dir):
			DirAccess.remove_absolute(dir.path_join(file))


# No toast left over from the test before, shown or waiting: toasts take
# turns, so one test's would otherwise show, and sound, in the next.
func _clear_toast() -> void:
	var toast := root.get_node_or_null("Toast")
	if toast != null and toast.has_method(&"clear"):
		toast.call(&"clear")


func _report(test_name: String, result: String) -> void:
	if result == "":
		_passed += 1
		_say("PASS " + test_name)
	elif result.begins_with("PENDING"):
		_pending += 1
		_say("PENDING %s: %s" % [test_name, result.trim_prefix("PENDING").strip_edges()])
	else:
		_failed += 1
		_say("FAIL %s: %s" % [test_name, result])


# Prints a line, and writes it to the report file if there is one. Each line
# is flushed at once, so a screen reading the file sees it straight away.
func _say(line: String) -> void:
	print(line)
	if _report_file:
		_report_file.store_line(line)
		_report_file.flush()


# Every .gd file under dir, sorted, leaving out tests/, hidden folders such as
# .godot/, and any folder with a .gdignore (Godot skips those too).
func _scripts(dir: String) -> PackedStringArray:
	var out := PackedStringArray()
	if FileAccess.file_exists(dir.path_join(".gdignore")):
		return out
	for f in DirAccess.get_files_at(dir):
		if f.get_extension() == "gd":
			out.append(dir.path_join(f))
	for sub in DirAccess.get_directories_at(dir):
		var path := dir.path_join(sub)
		if path != TEST_DIR and not sub.begins_with("."):
			out.append_array(_scripts(path))
	out.sort()
	return out


# The test_*.gd files in tests/, sorted.
func _test_files() -> PackedStringArray:
	var out := PackedStringArray()
	for f in DirAccess.get_files_at(TEST_DIR):
		if f.begins_with("test_") and f.get_extension() == "gd":
			out.append("%s/%s" % [TEST_DIR, f])
	out.sort()
	return out
