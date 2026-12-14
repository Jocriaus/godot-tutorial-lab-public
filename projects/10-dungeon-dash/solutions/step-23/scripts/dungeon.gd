# SPDX-License-Identifier: MIT
extends Node3D
## The dungeon: the scene the game plays in. It draws its 3D at the menus'
## pixel size, so the blocks are pixel art like everything else. The hero
## starts where the save says, and a save records where they stand. A run
## with a seed builds its room from the floor's plan. A hero out of hearts
## ends the run.

@onready var _hero: Hero = $Hero
@onready var _camera: FollowCamera = $Camera
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _end_screen: EndScreen = $EndScreen
@onready var _lose_sound: AudioStreamPlayer = $LoseSound


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	_hero.fell.connect(_on_hero_fell)
	if Game.seed_text() != "":
		_build_room()
		# The pause menu shows the seed as it was typed, to share the run.
		_pause_menu.footer = "Seed: %s" % Game.seed_text()
	# A new run leaves the hero where the scene has them; Continue puts them
	# back where they were.
	if Game.has_spot():
		_hero.place(Game.spot(), Game.heading())
		# The camera looked at the scene's spot in its own _ready; look at the
		# hero's at once instead of gliding there.
		_camera.jump()
	print("Dungeon Dash ready: slot %d, floor %d, %d half hearts, %d coins, %d keys" % [
			Saves.slot, Game.floor_number(), Game.hearts(), Game.coins(), Game.keys()])
	get_window().size_changed.connect(_fit_pixels)
	_fit_pixels()


# A run with a seed: the room the hero is in comes from the floor's plan, its
# template with only the doors that lead to rooms. The scene's own room, and
# the foes it keeps for trying things out, are for a run without a seed.
func _build_room() -> void:
	var plan := Game.floor_plan(Game.floor_number())
	var at := Game.room()
	var room := (load(plan.templates[at]) as PackedScene).instantiate() as Room
	room.open_doors = plan.doors[at]
	var old := $Room
	remove_child(old)
	old.free()
	room.name = "Room"
	add_child(room)
	move_child(room, 0)
	# The start room is quiet. Step 24 fills the others.
	if plan.kinds[at] == FloorPlan.Kind.START:
		for child in get_children():
			if child.is_in_group(&"foes"):
				child.free()
	print("Floor %d of seed %s:\n%s" % [Game.floor_number(), Game.seed_text(), plan])


# The window shows the 320x180 menus scaled up a whole number of times: 4 in
# a 1280x720 window, 6 at 1920x1080. Drawing the 3D at one over that keeps
# one 3D pixel the size of one menu pixel at any window size.
func _fit_pixels() -> void:
	var factor := get_window().get_stretch_transform().x.x
	get_viewport().scaling_3d_scale = 1.0 / factor


# Just before a save: where the hero stands is where Continue will put them.
func _on_saving() -> void:
	Game.set_spot(_hero.position, _hero.heading())


# The hero is out of hearts: the run is lost. The end screen pauses the game,
# and the music with it; the sound plays on through the pause.
func _on_hero_fell() -> void:
	_lose_sound.play()
	_end_screen.open("Fallen", "The dungeon keeps you this time.")
