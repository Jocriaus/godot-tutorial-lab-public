# SPDX-License-Identifier: MIT
class_name StateRecord
extends RefCounted
## What one machine's states have done: each state's longest stay and its
## time limit, and how many times its watchdog has fired. Every machine in
## a level keeps one, the StateMachine nodes and the falling log and the
## thorn traps alike, so the bot can check them all the same way.

## A stay this much over its limit is late: a frame or two over is only the
## clock, ticking in sixtieths of a second.
const SLACK := 0.05

## The machine's name, as the overlay shows it.
var title := ""
## Each state's longest stay, in seconds, by name.
var longest: Dictionary[StringName, float] = {}
## Each state's time limit, in seconds, by name; 0 is no limit.
var limits: Dictionary[StringName, float] = {}
## How many times the watchdog has sent a state to its fallback.
var overruns := 0
## The states it caught, with how many times each.
var caught: Dictionary[StringName, int] = {}


func _init(machine_title: String) -> void:
	title = machine_title


## Notes that the machine has been in `state_name` for `seconds` so far.
func note(state_name: StringName, seconds: float, limit: float) -> void:
	longest[state_name] = maxf(longest.get(state_name, 0.0), seconds)
	limits[state_name] = limit


## Notes that the watchdog caught `state_name` outstaying its limit.
func catch(state_name: StringName) -> void:
	overruns += 1
	caught[state_name] = caught.get(state_name, 0) + 1


## Forgets everything so far, for a new run of the bot.
func clear() -> void:
	longest.clear()
	limits.clear()
	overruns = 0
	caught.clear()


## What the watchdog caught, as "Dash 3 times".
func caught_text() -> String:
	var parts: PackedStringArray = []
	for state_name: StringName in caught:
		parts.append("%s %d %s" % [state_name, caught[state_name], "time" if caught[state_name] == 1 else "times"])
	return ", ".join(parts)


## The states that stayed past their limit.
func late_states() -> Array[StringName]:
	var late: Array[StringName] = []
	for state_name: StringName in longest:
		if limits[state_name] > 0.0 and longest[state_name] > limits[state_name] + SLACK:
			late.append(state_name)
	return late


## Whether no state got stuck: none was late and the watchdog never fired.
func is_clean() -> bool:
	return overruns == 0 and late_states().is_empty()


## The state that came closest to its limit, or else the longest stay: the
## one worth a look.
func closest() -> StringName:
	var best := &""
	var best_share := -1.0
	for state_name: StringName in longest:
		var limit := limits[state_name]
		var share := longest[state_name] / limit if limit > 0.0 else 0.0
		if share > best_share or (share == best_share and longest[state_name] > longest[best]):
			best = state_name
			best_share = share
	return best


## One state as "Dash 0.18/0.30", or "Idle 3.20" when it has no limit.
func describe(state_name: StringName) -> String:
	var limit: float = limits.get(state_name, 0.0)
	var text := "%s %.2f" % [state_name, longest.get(state_name, 0.0)]
	return text + ("/%.2f" % limit if limit > 0.0 else "")
