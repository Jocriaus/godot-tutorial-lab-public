# SPDX-License-Identifier: MIT
extends Node3D
## The village: the scene the game plays in. It holds the map, the messenger,
## the guards and their patrol routes, the camera, the HUD and the menus. The
## messenger starts at the run's safe spot, and a save records the safe spot
## nearest to them. While the village plays, the clock runs, the light
## follows it and a bell rings each hour; at midnight the run is lost. A guard
## who catches the messenger sends them back to the inn, an hour later.
## The HUD says where each letter's recipient is, from their schedule, and
## delivering all three wins.

## How long the end's jingle plays before the end screen opens, in seconds.
const END_WAIT := 1.5
## How long a catch's jingle plays before the screen goes black, in seconds.
const CATCH_WAIT := 1.0
## What the HUD calls each place, as where to look for someone there.
## Anyone whose entry is "home" is at home.
const PLACE_NAMES: Dictionary[StringName, String] = {
	&"BakerStall": "market", &"FruitStall": "market", &"ClothStall": "market",
	&"BakerFront": "market", &"FruitFront": "market", &"Well": "well",
	&"InnDoor": "inn", &"InnYard": "inn", &"InnBench": "inn",
	&"ManorKitchen": "manor", &"Mill": "mill", &"Field": "fields", &"Barn": "barn",
}

# Whether the AI view is on.
var _ai_shown := false

@onready var _map: Map = $Map
@onready var _messenger: Messenger = $Messenger
@onready var _rig: Node3D = $CameraRig
@onready var _hud: Hud = $Hud
@onready var _bell: AudioStreamPlayer = $Bell
@onready var _caught_sound: AudioStreamPlayer = $CaughtSound
@onready var _lose_sound: AudioStreamPlayer = $LoseSound
@onready var _win_sound: AudioStreamPlayer = $WinSound
@onready var _deliver_sound: AudioStreamPlayer = $DeliverSound
@onready var _end_screen: EndScreen = $EndScreen


func _ready() -> void:
	# The debug drawing waits for the AI view, even with Debug > Visible
	# Navigation ticked.
	NavigationServer3D.set_debug_enabled(false)
	Saves.saving.connect(_on_saving)
	Game.hour_changed.connect(_on_hour_changed)
	Events.letter_delivered.connect(_on_letter_delivered)
	for guard: Guard in get_tree().get_nodes_in_group(&"guards"):
		guard.caught.connect(_on_caught)
	_messenger.prompt_changed.connect(_hud.show_prompt)
	_map.show_hour(Game.hour())
	_hud.show_time(Game.hour())
	_hud.show_letter(Game.all_delivered())
	_show_letters()
	_hud.show_catches(Game.caught())
	var spot := _find_spot(Game.spot())
	if spot != null:
		_messenger.global_position = spot.global_position
		_rig.global_position = spot.global_position
	print("NPC AI ready: slot %d, %s, caught %d, %d letters delivered, at the %s" % [
			Saves.slot, Game.clock_text(Game.hour()), Game.caught(), Game.letters().size(),
			Game.spot()])


# show_ai turns the AI view on and off: every person's thoughts over their
# head, and the navigation server's debug drawing: each agent's path, and
# the navigation mesh when the game was started with Debug > Visible
# Navigation ticked. A release export leaves the debug drawing out, and
# only the thoughts show.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"show_ai"):
		_ai_shown = not _ai_shown
		NavigationServer3D.set_debug_enabled(_ai_shown)
		Events.ai_shown.emit(_ai_shown)
		get_viewport().set_input_as_handled()


# Leaving the village turns the debug drawing off again, so the title's
# backdrop doesn't show it.
func _exit_tree() -> void:
	NavigationServer3D.set_debug_enabled(false)


# The clock runs while the village does: paused, neither moves.
func _process(delta: float) -> void:
	Game.pass_time(delta)
	_map.show_hour(Game.hour())
	_hud.show_time(Game.hour())


# The safe spot with this name: a Marker3D in the safe_spots group.
func _find_spot(spot_name: StringName) -> Node3D:
	for spot: Node3D in get_tree().get_nodes_in_group(&"safe_spots"):
		if spot.name == spot_name:
			return spot
	return null


# Just before a save: the safe spot nearest the messenger is where Continue
# will put them.
func _on_saving() -> void:
	var nearest: Node3D = null
	var best := INF
	for spot: Node3D in get_tree().get_nodes_in_group(&"safe_spots"):
		var distance := spot.global_position.distance_to(_messenger.global_position)
		if distance < best:
			best = distance
			nearest = spot
	if nearest != null:
		Game.set_spot(nearest.name)


# The bell rings the hour, and people move on, so the HUD says where they
# are now. Midnight, with a letter still in the satchel, loses the run.
func _on_hour_changed(hour: int) -> void:
	if hour >= Game.MIDNIGHT:
		_end_run(_lose_sound, "Midnight", "The surprise is spoiled.")
	else:
		_bell.play()
		_show_letters()


# The messenger handed over a letter: a chime, or with every letter
# delivered, the win.
func _on_letter_delivered(person: String) -> void:
	Game.deliver(person)
	_hud.show_letter(Game.all_delivered())
	_show_letters()
	if Game.all_delivered():
		_end_run(_win_sound, "Delivered", "Every invitation is out, and the surprise is safe.")
	else:
		_deliver_sound.play()


# The HUD's row for each letter: where its recipient's schedule puts them at
# this hour, or delivered.
func _show_letters() -> void:
	for villager: Villager in get_tree().get_nodes_in_group(&"villagers"):
		if villager.person not in Game.RECIPIENTS:
			continue
		var entry := villager.schedule.entry_at(Game.hour())
		var where: String = "home" if entry.activity == "home" else PLACE_NAMES.get(entry.place, String(entry.place))
		_hud.show_recipient(villager.person, where, villager.person in Game.letters())


# Ends the run: everything stops, a jingle plays, then the end screen, which
# leads back to the title.
func _end_run(jingle: AudioStreamPlayer, heading: String, message: String) -> void:
	# Paused, the guards, the messenger, the clock and the music all stand
	# still, and the pause menu stays shut, so a run that is over can't be
	# saved. The jingle's Process Mode is Always, so it plays all the same,
	# and a timer from create_timer() runs while paused too.
	get_tree().paused = true
	jingle.play()
	await get_tree().create_timer(END_WAIT).timeout
	_end_screen.open(heading, message)


# A guard caught the messenger. It costs an hour, and past 23:00 that hour is
# midnight, which ends the run. Otherwise the messenger stands still while the
# jingle plays, the screen goes black, and it clears on them back at the inn.
func _on_caught(_body: Node3D) -> void:
	Game.add_catch()
	_hud.show_catches(Game.caught())
	Game.pass_time(Game.HOUR_SECONDS)
	if Game.hour() >= Game.MIDNIGHT:
		return
	_messenger.hold(true)
	_caught_sound.play()
	# This timer pauses with the game, as the HUD's fade does.
	await get_tree().create_timer(CATCH_WAIT, false).timeout
	await _hud.fade(true)
	var inn := _find_spot(&"Inn")
	_messenger.global_position = inn.global_position
	_rig.global_position = inn.global_position
	await _hud.fade(false)
	_messenger.hold(false)
