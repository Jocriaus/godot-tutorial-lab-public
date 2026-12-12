# SPDX-License-Identifier: MIT
extends CanvasLayer
## A developer's view of the state machines in the level. F3 shows each
## machine's last eight states with how long each lasted, one column per
## machine, from the right; columns that don't fit wrap onto another row.
## The line marked ">" is the state it is in now, and any lines after it,
## "under:", are states pushed down its stack.
##
## While the bot plays (F4), and after, until F3, it shows the bot's report
## instead: one line per machine, with the state that came closest to its
## limit.

@onready var _columns: HFlowContainer = $Columns
@onready var _report: Label = $Report
@onready var _bot: StateBot = $Bot

# One label per machine, by the machine's instance ID, made the first time
# the machine is seen.
var _labels: Dictionary[int, Label] = {}


func _process(_delta: float) -> void:
	if OS.is_debug_build() and Input.is_action_just_pressed(&"show_states"):
		# F3 over the bot's report goes back to the columns.
		visible = not visible or _report.visible
		_report.visible = false
	if _bot.running:
		visible = true
		_report.visible = true
	_columns.visible = not _report.visible
	if not visible:
		return
	if _report.visible:
		_report.text = _bot.summary()
		return
	var seen: Array[int] = []
	for machine: StateMachine in get_tree().get_nodes_in_group(&"state_machines"):
		var id := machine.get_instance_id()
		seen.append(id)
		if not _labels.has(id):
			_labels[id] = _new_column()
		_labels[id].text = _describe(machine)
	# A machine that is gone, such as a beaten enemy's, loses its column.
	for id: int in _labels.keys():
		if id not in seen:
			_labels[id].queue_free()
			_labels.erase(id)


func _new_column() -> Label:
	var label := Label.new()
	label.add_theme_color_override(&"font_shadow_color", Color.BLACK)
	# Each column starts at the top, however short it is.
	label.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_columns.add_child(label)
	return label


func _describe(machine: StateMachine) -> String:
	var lines: PackedStringArray = [machine.title()]
	for i in machine.history.size():
		var entry := machine.history[i]
		var mark := ">" if i == machine.history.size() - 1 else " "
		lines.append("%s %s %.2f" % [mark, entry["name"], entry["time"]])
	# The states a stack machine will go back to, the next one first.
	for i in range(machine.stack.size() - 1, -1, -1):
		lines.append("  under: %s" % machine.stack[i].name)
	return "\n".join(lines)
