# SPDX-License-Identifier: MIT
class_name StateBot
extends Node
## F4: a bot plays the level for a minute, pressing actions at random, while
## every machine's record notes how long each of its states lasted. Then it
## lets go of everything, prints every record to the Output panel and says
## whether any state got stuck. It tops the hero's hearts up as it goes, so
## the minute runs out before the hero does.

## Emitted when a run ends, with how many machines had a state stuck.
signal finished(stuck: int)

## How long a run lasts, in game seconds.
const RUN_TIME := 60.0
## The actions the bot presses: all a player does in a level.
const ACTIONS: Array[StringName] = [
	&"move_left", &"move_right", &"down", &"jump", &"attack", &"dash", &"guard", &"talk",
]
## The chance, each physics frame, that an action not held is pressed.
const PRESS_CHANCE := 0.04
## How long a press is held, in seconds, at the least and at the most.
const HOLD_MIN := 0.05
const HOLD_MAX := 0.8
## The bot tops the hearts up to full when they fall below this.
const LOW_HEALTH := 3

## Whether a run is going on.
var running := false
## How long the run has still to go, in seconds.
var time_left := 0.0
## How many machines had a state stuck in the last run; -1 before any.
var stuck := -1
## The dice. A run with the same seed presses the same actions.
var rng := RandomNumberGenerator.new()

# The actions held now, with how long each is still to be held.
var _held: Dictionary[StringName, float] = {}


func _ready() -> void:
	# The bot presses before anything else reads the actions this frame.
	process_physics_priority = -100


func _physics_process(delta: float) -> void:
	if OS.is_debug_build() and Input.is_action_just_pressed(&"run_bot"):
		if running:
			stop()
		else:
			start()
		return
	if not running:
		return
	time_left -= delta
	if time_left <= 0.0:
		stop()
		return
	if Game.health() < LOW_HEALTH:
		Game.set_health(Game.MAX_HEALTH)
	for action in ACTIONS:
		if _held.has(action):
			_held[action] -= delta
			if _held[action] <= 0.0:
				_held.erase(action)
				Input.action_release(action)
		elif rng.randf() < PRESS_CHANCE:
			_held[action] = rng.randf_range(HOLD_MIN, HOLD_MAX)
			Input.action_press(action)


## Starts a run with every record cleared. A seed of 0 picks a new one.
func start(seed_value := 0) -> void:
	rng.seed = seed_value if seed_value != 0 else randi_range(1, 99999)
	for record in records():
		record.clear()
	time_left = RUN_TIME
	stuck = -1
	running = true


## Ends the run: lets go of every action, and reports.
func stop() -> void:
	running = false
	for action: StringName in _held:
		Input.action_release(action)
	_held.clear()
	stuck = 0
	print("The bot's run, seed %d:" % rng.seed)
	for record in records():
		var states: PackedStringArray = []
		for state_name: StringName in record.longest:
			states.append(record.describe(state_name))
		var verdict := "ok"
		if not record.is_clean():
			stuck += 1
			verdict = "STUCK"
			if record.overruns > 0:
				verdict += ": the watchdog caught " + record.caught_text()
			if not record.late_states().is_empty():
				verdict += "; late: %s" % ", ".join(record.late_states())
		print("  %s (%s): %s" % [record.title, verdict, ", ".join(states)])
	Toast.show_message("No state got stuck" if stuck == 0 else "A state got stuck: see Output")
	finished.emit(stuck)


## Every machine's record in the level.
func records() -> Array[StateRecord]:
	var list: Array[StateRecord] = []
	for node in get_tree().get_nodes_in_group(&"recorded"):
		list.append(node.get(&"record") as StateRecord)
	return list


## The overlay's view of a run: a line on the run, then one line per
## machine with the state that came closest to its limit, and "!" if the
## machine had a state stuck.
func summary() -> String:
	var lines: PackedStringArray = []
	if running:
		lines.append("Bot: %d s to go, seed %d" % [ceili(time_left), rng.seed])
	elif stuck == 0:
		lines.append("Bot done, seed %d: no state got stuck" % rng.seed)
	else:
		lines.append("Bot done, seed %d: %d stuck!" % [rng.seed, stuck])
	for record in records():
		if record.longest.is_empty():
			continue
		var line := "%s: %s" % [record.title, record.describe(record.closest())]
		if not record.is_clean():
			line += " !"
		lines.append(line)
	return "\n".join(lines)
