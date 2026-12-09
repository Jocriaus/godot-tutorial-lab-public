# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the time of day, how
## many times a guard has caught the messenger, the letters delivered, and
## the safe spot where Continue puts the messenger. An autoload, reached as
## Game.

## The save format's version. Raise it when the save holds something new.
const SAVE_VERSION := 1
## The hour a run starts at: eight in the morning.
const START_HOUR := 8.0


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new run: eight in the morning, never caught, every letter still in the
	# satchel, at the inn.
	Saves.defaults = {"hour": START_HOUR, "caught": 0, "letters": [], "spot": "Inn"}


## The time of day in hours: 19.5 is half past seven in the evening.
func hour() -> float:
	return float(Saves.state.get("hour", START_HOUR))


func set_hour(value: float) -> void:
	Saves.state["hour"] = value


## How many times a guard has caught the messenger.
func caught() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("caught", 0))


func add_catch() -> void:
	Saves.state["caught"] = caught() + 1


## The people who have had their letter, by name: "baker".
func letters() -> Array[String]:
	var out: Array[String] = []
	for recipient: Variant in Saves.state.get("letters", []):
		out.append(str(recipient))
	return out


## Records that a person has had their letter.
func deliver(recipient: String) -> void:
	var delivered := letters()
	if recipient not in delivered:
		delivered.append(recipient)
	Saves.state["letters"] = delivered


## The safe spot Continue puts the messenger at, by its marker's name: Inn.
func spot() -> StringName:
	return StringName(str(Saves.state.get("spot", "Inn")))


func set_spot(spot_name: StringName) -> void:
	Saves.state["spot"] = String(spot_name)


## The time as a clock shows it: 19.5 is "19:30".
func clock_text(hours: float) -> String:
	var whole := floori(hours)
	var minutes := floori((hours - whole) * 60.0 + 0.001)
	return "%02d:%02d" % [whole % 24, minutes]
