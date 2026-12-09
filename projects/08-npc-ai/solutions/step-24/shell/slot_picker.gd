# SPDX-License-Identifier: MIT
class_name SlotPicker
extends Control
## Picks one of the three save slots: any slot for a new game, or a slot with
## a save to continue. Each slot shows its name and when it was saved. For a
## new game the player names the save on the on-screen keyboard. Emits chosen
## with the slot's number and name, or closed when the player backs out.

signal chosen(slot: int, slot_name: String)
signal closed

# Whether the picker is open for a new game (true) or to continue (false).
var _for_new_game := true

@onready var _menu: MenuButtons = $Panel/Menu
@onready var _heading: Label = $Panel/Menu/Heading
@onready var _slots: Array[Button] = [$Panel/Menu/Slot1, $Panel/Menu/Slot2, $Panel/Menu/Slot3]
@onready var _back: Button = $Panel/Menu/Back
@onready var _keyboard: OnScreenKeyboard = $Keyboard


func _ready() -> void:
	hide()
	for i in _slots.size():
		_slots[i].pressed.connect(_on_slot_pressed.bind(i + 1))
	_back.pressed.connect(close)


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and (event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause")):
		close()
		get_viewport().set_input_as_handled()


## Shows the slots with each one's name and the time it was saved. For a new
## game every slot can be picked (its save is replaced at the next save); to
## continue, only the slots with a save. The focus goes to the slot the
## player was on last, if it can be picked.
func open(for_new_game: bool) -> void:
	_for_new_game = for_new_game
	_heading.text = "New Game" if for_new_game else "Continue"
	for i in _slots.size():
		var saved := Saves.saved_at(i + 1)
		var slot_name := Saves.name_of(i + 1)
		# "2026-12-05T14:03:00" shows as "12-05 14:03".
		var when := saved.substr(5, 11).replace("T", " ") if saved != "" else "empty"
		_slots[i].text = "%s  %s" % [slot_name if slot_name != "" else "Slot %d" % (i + 1), when]
		_menu.set_button_enabled(_slots[i], for_new_game or saved != "")
	show()
	_menu.focus_last()


func close() -> void:
	hide()
	closed.emit()


# To continue, the slot is chosen with the name it was saved with. For a new
# game the keyboard opens over the picker, holding the slot's old name, and
# this function waits at await until the player answers: the game keeps
# running meanwhile. Back on the keyboard returns to the slots.
func _on_slot_pressed(slot: int) -> void:
	var slot_name := Saves.name_of(slot)
	if _for_new_game:
		_keyboard.open("Name this save", slot_name)
		var typed: Variant = await _keyboard.answered
		if typed == null:
			_menu.focus_last()
			return
		slot_name = typed
	hide()
	chosen.emit(slot, slot_name)
