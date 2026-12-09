# SPDX-License-Identifier: MIT
class_name SlotPicker
extends Control
## Picks one of the three save slots: any slot for a new game, or a slot with
## a save to continue. Emits chosen with the slot's number, or closed when the
## player backs out.

signal chosen(slot: int)
signal closed

@onready var _menu: MenuButtons = $Panel/Menu
@onready var _heading: Label = $Panel/Menu/Heading
@onready var _slots: Array[Button] = [$Panel/Menu/Slot1, $Panel/Menu/Slot2, $Panel/Menu/Slot3]
@onready var _back: Button = $Panel/Menu/Back


func _ready() -> void:
	hide()
	for i in _slots.size():
		_slots[i].pressed.connect(_on_slot_pressed.bind(i + 1))
	_back.pressed.connect(close)


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and (event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause")):
		close()
		get_viewport().set_input_as_handled()


## Shows the slots with the time each was saved. For a new game every slot
## can be picked (its save is replaced at the next save); to continue, only
## the slots with a save. The focus goes to the slot the player was on last,
## if it can be picked.
func open(for_new_game: bool) -> void:
	_heading.text = "New Game" if for_new_game else "Continue"
	for i in _slots.size():
		var saved := Saves.saved_at(i + 1)
		# "2026-12-05T14:03:00" shows as "12-05 14:03".
		var when := saved.substr(5, 11).replace("T", " ") if saved != "" else "empty"
		_slots[i].text = "Slot %d: %s" % [i + 1, when]
		_menu.set_button_enabled(_slots[i], for_new_game or saved != "")
	show()
	_menu.focus_last()


func close() -> void:
	hide()
	closed.emit()


func _on_slot_pressed(slot: int) -> void:
	hide()
	chosen.emit(slot)
