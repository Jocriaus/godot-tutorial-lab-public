# SPDX-License-Identifier: MIT
extends Node3D
## The dungeon: the scene the game plays in. It draws its 3D at the menus'
## pixel size, so the blocks are pixel art like everything else. The hero
## starts where the save says, and a save records where they stand. A run
## with a seed builds the room the hero is in from the floor's plan, one
## room at a time, and the next when they walk out of a door; the stairs
## take them down to the next floor, and on the last the Warden waits in its
## arena, with music of its own. The Warden's fall wins the run, and a hero
## out of hearts loses it; either way the end screen shows the run's
## numbers. The run's time counts while the dungeon runs. A save made on a
## floor this game no longer makes starts that floor again, and says so.
## Start on a device Player 1 isn't playing with brings in Player 2's hero,
## who leaves from the pause menu. While two play, the camera frames both, a
## leash keeps them close, a hero out of hearts lies down until their partner
## helps them up or the room is cleared, the run is lost only when both are
## down, and the foes in each new room are tougher. Over each hero's head,
## the HUD shows what they can do there, in their own device's buttons.

## What the key room and the chest room hold.
const KEY_SCENE := preload("res://scenes/key.tscn")
const CHEST_SCENE := preload("res://scenes/chest.tscn")
## The stairs down, in the middle of the stairs room on every floor but the
## last.
const STAIRS_SCENE := preload("res://scenes/stairs.tscn")
## The last floor's stairs room is the Warden's arena: the plain base room,
## with nothing in the Warden's way.
const ARENA := "res://scenes/room.tscn"
const WARDEN_SCENE := preload("res://scenes/warden.tscn")
const BOSS_MUSIC := preload("res://assets/audio/music_boss.wav")
## The run's numbers, under the end screen's message.
const RUN_NUMBERS := preload("res://scenes/run_numbers.tscn")
## How many coins a chest holds, least and most.
const CHEST_COINS := Vector2i(8, 15)
## What the toast says when a save's floor has changed since it was made.
const FLOOR_CHANGED := "This floor has changed since the save: it starts again."
## Player 2's hero, the sound of their joining, and the pause menu's button
## for leaving.
const HERO_2_SCENE := preload("res://scenes/hero_2.tscn")
const JOIN_SOUND := preload("res://assets/audio/sfx_join.wav")
const LEAVE_TEXT := "Player 2 Leaves"
## How many times the hits a foe takes to fall, in a room entered while two
## play; rounded up.
const TWO_PLAYER_HEALTH := 1.5
## How high over a hero's feet their prompt sits, in metres: over their head.
const PROMPT_HEIGHT := 2.4

# The floor's plan, in a run with a seed.
var _plan: FloorPlan
# Where a run starts, the hero's spot in the scene: a new floor starts there.
var _start_spot := Vector3.ZERO
# The floor's own music, to come back to after the Warden.
var _floor_music: AudioStream
# The run is won or lost: nothing saves by itself after that, so Continue
# never comes back to a run that is over.
var _ended := false
# Player 2's hero while they play, or null.
var _hero_2: Hero = null
# The pause menu's Player 2 Leaves, shown while they play.
var _leave_button: Button

@onready var _hero: Hero = $Hero
@onready var _hud: Hud = $Hud
@onready var _camera: FollowCamera = $Camera
@onready var _blur: DepthBlur = $Camera/DepthBlur
@onready var _pause_menu: PauseMenu = $PauseMenu
@onready var _end_screen: EndScreen = $EndScreen
@onready var _lose_sound: AudioStreamPlayer = $LoseSound
@onready var _win_sound: AudioStreamPlayer = $WinSound
@onready var _stairs_sound: AudioStreamPlayer = $StairsSound
@onready var _music: AudioStreamPlayer = $Music


func _ready() -> void:
	Saves.saving.connect(_on_saving)
	_hero.fell.connect(_on_hero_fell)
	_leave_button = _pause_menu.add_button(LEAVE_TEXT)
	_leave_button.pressed.connect(_leave)
	_pause_menu.show_button(_leave_button, false)
	_start_spot = _hero.position
	_floor_music = _music.stream
	Events.boss_woke.connect(_on_boss_woke)
	if Game.seed_text() != "":
		if not Game.check_plan():
			Toast.show_message(FLOOR_CHANGED)
		_plan = Game.floor_plan(Game.floor_number())
		print("Floor %d of seed %s:\n%s" % [Game.floor_number(), Game.seed_text(), _plan])
		# The scene's own foes are for a run without a seed.
		for child in get_children():
			if child.is_in_group(&"foes"):
				child.free()
		_build_room()
		Events.foe_fell.connect(_on_foe_fell)
		# The pause menu shows the seed as it was typed, to share the run.
		_pause_menu.footer = "Seed: %s" % Game.seed_text()
	# A new run leaves the hero where the scene has them; Continue puts them
	# back where they were.
	if Game.has_spot():
		_hero.place(Game.spot(), Game.heading())
		# The camera looked at the scene's spot in its own _ready; look at the
		# hero's at once instead of gliding there.
		_camera.jump()
	# A save made while Player 1 lay down, with Player 2 on their feet, brings
	# them back standing, with a heart.
	if Game.hearts() == 0:
		Game.add_hearts(Game.REVIVE_HEARTS)
	# The log keeps what print() says: with the game's version, a player's
	# log says which build they played.
	print("Dungeon Dash %s ready: slot %d, floor %d, %d half hearts, %d coins, %d keys" % [
			ProjectSettings.get_setting("application/config/version", ""), Saves.slot,
			Game.floor_number(), Game.hearts(), Game.coins(), Game.keys()])
	get_window().size_changed.connect(_fit_pixels)
	_fit_pixels()


# Start on a device Player 1 isn't playing with: Player 2 joins on it, and
# the pause menu never hears that Start. The dungeon gets no input while
# paused, so in the pause menu Start only closes it.
func _input(event: InputEvent) -> void:
	if _hero_2 != null or _ended or not PlayerInput.from_a_device(event) \
			or not event.is_action_pressed(&"pause"):
		return
	var device := PlayerInput.device_of(event)
	if device != _hero.input.last_device:
		_join(device)
		get_viewport().set_input_as_handled()


# Paused, the dungeon doesn't process, so the time stops with it. Each
# frame, each hero's prompt goes over their head, saying what they can do.
func _process(delta: float) -> void:
	Game.add_time(delta)
	_show_prompt(1, _hero)
	_show_prompt(2, _hero_2)


# Shows Player `player`'s prompt over their hero's head: the point over it,
# PROMPT_HEIGHT up, as the camera puts it on the screen. Without a hero,
# Player 2 not playing, there is none.
func _show_prompt(player: int, hero: Hero) -> void:
	if hero == null:
		_hud.show_prompt(player, "", Vector2.ZERO)
		return
	var head := hero.global_position + Vector3.UP * PROMPT_HEIGHT
	_hud.show_prompt(player, hero.offer(), _camera.unproject_position(head))


# A run with a seed: the room the hero is in comes from the floor's plan, its
# template with only the doors that lead to rooms, in place of the room
# before, in the floor's blocks. A fight room or the key room gets its foes
# until it is cleared; the key room holds the key, the chest room the chest
# and the stairs room the stairs, or on the last floor the Warden; the door
# to the stairs is locked until a key opens it. The scene's own room is for
# a run without a seed.
func _build_room() -> Room:
	var at := Game.room()
	var path := ARENA if _is_arena(at) else _plan.templates[at]
	var room := (load(path) as PackedScene).instantiate() as Room
	room.open_doors = _plan.doors[at]
	room.palette = Game.palette(Game.floor_number())
	var old := $Room
	remove_child(old)
	old.free()
	room.name = "Room"
	add_child(room)
	move_child(room, 0)
	room.left.connect(_on_room_left)
	Game.set_seen(at)
	var kind := _plan.kinds[at]
	if (kind == FloorPlan.Kind.FIGHT or kind == FloorPlan.Kind.KEY) and not Game.is_cleared(at):
		_fill(room, at)
	if kind == FloorPlan.Kind.KEY and not Game.is_looted(at):
		var key := KEY_SCENE.instantiate() as Pickup
		key.position = Room.MIDDLE
		key.taken.connect(Game.set_looted.bind(at))
		room.add_child(key)
	elif kind == FloorPlan.Kind.CHEST:
		var chest := CHEST_SCENE.instantiate() as Chest
		chest.position = Room.MIDDLE
		var rng := Game.rng_for(Game.floor_number(), "chest")
		chest.coins = rng.randi_range(CHEST_COINS.x, CHEST_COINS.y)
		chest.opened.connect(Game.set_looted.bind(at))
		room.add_child(chest)
		if Game.is_looted(at):
			chest.show_open()
	elif _is_arena(at):
		if not Game.is_cleared(at):
			_add_warden(room)
	elif kind == FloorPlan.Kind.STAIRS:
		_add_stairs(room)
	if at == _plan.lock_room and not Game.is_unlocked():
		var door := room.door_on(_plan.lock_side)
		door.lock()
		door.unlocked.connect(Game.set_unlocked)
	return room


# The stairs down: the stairs block in the floor under the room's middle,
# and the area over it that takes a hero down.
func _add_stairs(room: Room) -> void:
	room.put_block(Vector3i(floori(Room.MIDDLE.x), -1, floori(Room.MIDDLE.z)), "stairs")
	var stairs := STAIRS_SCENE.instantiate() as Area3D
	stairs.position = Room.MIDDLE
	stairs.body_entered.connect(_on_stairs_entered)
	room.add_child(stairs)


# True for the last floor's stairs room: the Warden's arena.
func _is_arena(at: Vector2i) -> bool:
	return _plan.kinds[at] == FloorPlan.Kind.STAIRS and Game.floor_number() == Game.LAST_FLOOR


# The Warden, a metre past the arena's middle, away from its one door, so a
# hero coming in has room.
func _add_warden(room: Room) -> void:
	var door := room.doors()[0]
	var warden := WARDEN_SCENE.instantiate() as Node3D
	warden.position = Room.MIDDLE + door.basis.z
	room.add_child(warden)


# Puts foes from the floor's table on the room's spawn points. The room has
# a generator of its own, so it holds the same foes whichever way the hero
# comes in.
func _fill(room: Room, at: Vector2i) -> void:
	var rng := Game.rng_for(Game.floor_number(), "enemies %d,%d" % [at.x, at.y])
	var spots := room.spawn_points()
	var foes := Game.foe_table(Game.floor_number()).roll(rng)
	for i in mini(foes.size(), spots.size()):
		var foe := foes[i].instantiate() as Foe
		foe.position = spots[i]
		if _hero_2 != null:
			foe.health = ceili(foe.health * TWO_PLAYER_HEALTH)
		room.add_child(foe)


# The hero walked out of the door on `side`. The physics step that noticed
# is still running: change rooms once it is done.
func _on_room_left(side: Door.Side) -> void:
	_change_room.call_deferred(side)


# The room beyond the door on `side` takes this one's place. The hero stands
# just inside its door back, facing into the room, and the camera cuts to
# them.
func _change_room(side: Door.Side) -> void:
	Game.set_room(Game.room() + FloorPlan.STEPS[side])
	var room := _build_room()
	var door := room.door_on(((side + 2) % 4) as Door.Side)
	_hero.place(door.entry(), door.basis.z)
	_place_hero_2()
	_camera.jump()


# Player 2's hero comes in beside Player 1's, on the device that pressed
# Start, with their own hearts on the HUD; Player 1 keeps the device they
# last played with. Each player's prompt shows their own device's buttons.
# Player 2 who left out of hearts joins again with full ones.
func _join(device: int) -> void:
	_hero.input.device = _hero.input.last_device
	if Game.hearts(2) == 0:
		Game.add_hearts(Game.MAX_HEARTS, 2)
	_hero_2 = HERO_2_SCENE.instantiate() as Hero
	_hero_2.name = "Hero2"
	add_child(_hero_2)
	_hero_2.input.device = device
	# Beside Player 1, so both show: heroes don't block each other.
	var beside := Vector3.UP.cross(_hero.heading()) * 0.6
	_hero_2.place(_hero.position + beside, _hero.heading())
	_hero_2.fell.connect(_on_hero_fell)
	_pair(_hero_2)
	_hud.set_players(2)
	_hud.set_devices(_hero.input.device, device)
	_pause_menu.show_button(_leave_button, true)
	Toast.show_message("Player 2 joins", null, JOIN_SOUND)


# Player 2's hero leaves, by the pause menu, and Player 1 plays on every
# device again, their prompt following the device used last. If Player 1
# lies down, alone now, the run is lost.
func _leave() -> void:
	if _hero_2 == null:
		return
	_pair(null)
	_hero_2.queue_free()
	_hero_2 = null
	_hero.input.device = PlayerInput.ALL_DEVICES
	_hud.set_players(1)
	_hud.set_devices(PlayerInput.ALL_DEVICES, PlayerInput.ALL_DEVICES)
	_pause_menu.show_button(_leave_button, false)
	Toast.show_message("Player 2 leaves")
	if _hero.is_down():
		_on_hero_fell()


# Ties the two heroes together, or with null unties Player 1: each hero's
# leash holds them near the other, and the camera and the blur frame both.
func _pair(hero_2: Hero) -> void:
	_hero.partner = hero_2
	_camera.partner = hero_2
	_blur.partner = hero_2
	if hero_2 != null:
		hero_2.partner = _hero


# Puts Player 2's hero, if they play, a step from where Player 1's stands.
func _place_hero_2() -> void:
	if _hero_2 != null:
		_hero_2.place(_hero.position + _hero.heading() * 0.6, _hero.heading())


# A hero stepped onto the stairs. As with a door, go down once the physics
# step that noticed is done.
func _on_stairs_entered(_body: Node3D) -> void:
	_go_down.call_deferred()


# Down to the next floor: its plan, its start room, and the hero where a run
# starts, with the camera cut to them.
func _go_down() -> void:
	_stairs_sound.play()
	Game.go_down()
	_plan = Game.floor_plan(Game.floor_number())
	print("Floor %d of seed %s:\n%s" % [Game.floor_number(), Game.seed_text(), _plan])
	_build_room()
	_hero.place(_start_spot, Vector3.BACK)
	_place_hero_2()
	_camera.jump()
	_autosave()


# A boss woke: its music plays.
func _on_boss_woke(_boss_name: String, _health: int, _most: int) -> void:
	_play_music(BOSS_MUSIC)


# Plays `stream` from its start, unless it is playing already.
func _play_music(stream: AudioStream) -> void:
	if _music.stream != stream:
		_music.stream = stream
		_music.play()


# A foe fell, and counts. If it was the Warden, the floor's music comes back
# and the run is won. If no other foe is left, the room is cleared, and
# stays so; while two play, a hero lying down gets up.
func _on_foe_fell(foe: Node3D) -> void:
	Game.add_felled()
	if foe is Warden:
		_play_music(_floor_music)
		_win()
	for other in get_tree().get_nodes_in_group(&"foes"):
		if other != foe and not other.is_queued_for_deletion():
			return
	Game.set_cleared(Game.room())
	if _hero_2 != null:
		_hero.revive()
		_hero_2.revive()
	_autosave()


# The window shows the 320x180 menus scaled up a whole number of times: 4 in
# a 1280x720 window, 6 at 1920x1080. Drawing the 3D at one over that keeps
# one 3D pixel the size of one menu pixel at any window size.
func _fit_pixels() -> void:
	var factor := get_window().get_stretch_transform().x.x
	get_viewport().scaling_3d_scale = 1.0 / factor


# Saves the run with the saving icon up, while it is still going: after a
# room is cleared, and at the foot of a staircase.
func _autosave() -> void:
	if not _ended:
		Saves.autosave()


# Just before a save: where the hero stands is where Continue will put them.
func _on_saving() -> void:
	Game.set_spot(_hero.position, _hero.heading())


# The Warden fell: the run is won. The end screen pauses the game, and the
# music with it; the fanfare plays on through the pause.
func _win() -> void:
	_ended = true
	Game.end_run(true)
	_win_sound.play()
	_end_screen.open("Victory", "The Warden falls, and the Ember Vault is still.", "",
			RUN_NUMBERS.instantiate())


# A hero has fallen, out of hearts. Alone, the run is lost; with two, only
# once both are down, as while one stands they can help the other up. The
# end screen pauses the game, and the music with it; the sound plays on
# through the pause.
func _on_hero_fell() -> void:
	if _ended or (_hero_2 != null and not (_hero.is_down() and _hero_2.is_down())):
		return
	_ended = true
	Game.end_run(false)
	_lose_sound.play()
	_end_screen.open("Fallen", "The dungeon keeps you this time.", "",
			RUN_NUMBERS.instantiate())
