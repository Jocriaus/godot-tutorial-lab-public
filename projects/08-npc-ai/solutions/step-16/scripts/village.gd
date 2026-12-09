# SPDX-License-Identifier: MIT
extends Node3D
## The village: the scene the game plays in. It holds the map, the messenger,
## a guard and their patrol route, the camera, the HUD and the menus. The
## messenger starts at the run's safe spot, and a save records the safe spot
## nearest to them. While the village plays, the clock runs; at midnight the
## run is lost. A guard who catches the messenger sends them back to the inn.

## How long the end's jingle plays before the end screen opens, in seconds.
const END_WAIT := 1.5

@onready var _messenger: Messenger = $Messenger
@onready var _rig: Node3D = $CameraRig
@onready var _guard: Guard = $Guard
@onready var _hud: Hud = $Hud
@onready var _lose_sound: AudioStreamPlayer = $LoseSound
@onready var _end_screen: EndScreen = $EndScreen


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	Game.hour_changed.connect(_on_hour_changed)
	_guard.caught.connect(_on_caught)
	_messenger.prompt_changed.connect(_hud.show_prompt)
	_hud.show_time(Game.hour())
	var spot := _find_spot(Game.spot())
	if spot != null:
		_messenger.global_position = spot.global_position
		_rig.global_position = spot.global_position
	print("NPC AI ready: slot %d, %s, caught %d, %d letters delivered, at the %s" % [
			Saves.slot, Game.clock_text(Game.hour()), Game.caught(), Game.letters().size(),
			Game.spot()])


# The clock runs while the village does: paused, neither moves.
func _process(delta: float) -> void:
	Game.pass_time(delta)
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


# Midnight, and the letter is still in the satchel: the run is lost.
func _on_hour_changed(hour: int) -> void:
	if hour >= Game.MIDNIGHT:
		_end_run(_lose_sound, "Midnight", "The surprise is spoiled.")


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


# A guard caught the messenger: for now, back to the inn. Step 17 makes a
# catch cost an hour.
func _on_caught(_body: Node3D) -> void:
	Toast.show_message("Caught! Back to the inn.")
	var inn := _find_spot(&"Inn")
	_messenger.global_position = inn.global_position
	_rig.global_position = inn.global_position
