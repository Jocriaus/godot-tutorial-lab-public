# SPDX-License-Identifier: MIT
extends Node3D
## The dungeon: the scene the game plays in. It draws its 3D at the menus'
## pixel size, so the blocks are pixel art like everything else. The hero
## starts where the save says, and a save records where they stand.

@onready var _hero: Hero = $Hero
@onready var _camera: FollowCamera = $Camera


func _ready() -> void:
	Saves.saving.connect(_on_saving)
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


# The window shows the 320x180 menus scaled up a whole number of times: 4 in
# a 1280x720 window, 6 at 1920x1080. Drawing the 3D at one over that keeps
# one 3D pixel the size of one menu pixel at any window size.
func _fit_pixels() -> void:
	var factor := get_window().get_stretch_transform().x.x
	get_viewport().scaling_3d_scale = 1.0 / factor


# Just before a save: where the hero stands is where Continue will put them.
func _on_saving() -> void:
	Game.set_spot(_hero.position, _hero.heading())
