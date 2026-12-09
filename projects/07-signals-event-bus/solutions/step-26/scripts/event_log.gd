# SPDX-License-Identifier: MIT
class_name EventLog
extends CanvasLayer
## A developer's view of the signals. F3, or Back on a controller, shows it:
## at the top, the last signals on the bus, each with its values and the
## time it went by; below, the wires in the room on show, counted.

## How many of the bus's signals are shown.
const MOST_LINES := 5

## The bus's last signals, oldest first.
var _lines: PackedStringArray = []
## The room on show, whose wires are listed.
var _room: Node

@onready var _bus: Label = $Bus
@onready var _wires: Label = $Wires


func _ready() -> void:
	# One function hears every signal on the bus. The bus's own script lists
	# them, so a signal added to events.gd later is logged with no new code.
	# bind() adds the signal's name after the signal's own values.
	for info: Dictionary in (Events.get_script() as Script).get_script_signal_list():
		var signal_name: StringName = info["name"]
		Events.connect(signal_name, _on_bus_signal.bind(signal_name))
	_show_bus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"show_events"):
		visible = not visible
		_show_wires()
		get_viewport().set_input_as_handled()


## Lists the wires in a room: the dungeon calls it with each room it shows.
func show_room(room: Node) -> void:
	_room = room
	_show_wires()


# Variadic: ...args takes as many values as it is given, so one function can
# hear treasure_found with none, coin_collected with one, channel_changed
# with two. The last one is the name bind() added.
func _on_bus_signal(...args: Array) -> void:
	var signal_name: StringName = args.pop_back()
	var values := PackedStringArray()
	for value: Variant in args:
		values.append(str(value))
	var seconds := Time.get_ticks_msec() / 1000.0
	_lines.append("%6.1f  %s(%s)" % [seconds, signal_name, ", ".join(values)])
	if _lines.size() > MOST_LINES:
		_lines.remove_at(0)
	_show_bus()


func _show_bus() -> void:
	_bus.text = "BUS\n" + "\n".join(_lines)


func _show_wires() -> void:
	if not visible or not is_instance_valid(_room):
		return
	# Every connection from the room or anything in it, as "Coin.collected >
	# Hall._on_coin_collected", with how many there are of each.
	var counts: Dictionary[String, int] = {}
	var nodes: Array[Node] = [_room]
	nodes.append_array(_room.find_children("*", "", true, false))
	for node in nodes:
		for info: Dictionary in node.get_signal_list():
			for connection: Dictionary in node.get_signal_connection_list(info["name"]):
				var callable: Callable = connection["callable"]
				var target := callable.get_object() as Node
				# Left out: the engine's own wiring, whose methods have "::" in
				# their names, and a node's signal into its own script.
				if "::" in callable.get_method() or target == node:
					continue
				# A doorway's entered goes straight into its room's
				# exit_requested.emit (step 11): a signal's emit has no object,
				# and the engine doesn't say whose signal it is.
				var to := _kind(target) if target != null else "(a signal)"
				var line := "%s.%s > %s.%s" % [_kind(node), info["name"], to, callable.get_method()]
				counts[line] = counts.get(line, 0) + 1
	var lines := PackedStringArray(["WIRES IN " + String(_room.name).to_upper()])
	for line in counts:
		lines.append(line + (" x%d" % counts[line] if counts[line] > 1 else ""))
	_wires.text = "\n".join(lines)


# A node's name without the number on the end: Coin1, Coin2 and Coin3 are
# all a Coin.
func _kind(node: Node) -> String:
	return String(node.name).rstrip("0123456789")
