# SPDX-License-Identifier: MIT
class_name Room
extends Node2D
## A room of the dungeon: its tiles, the things in it, and the places where
## the adventurer comes in, the Marker2D nodes in Entries.

## Emitted when the adventurer steps into one of the room's doorways, with the
## room it leads to and the entry to come in by there.
signal exit_requested(room_name: String, entry: StringName)

## Emitted once, when the last slime in the room has died.
signal cleared

## The coin a chest or a pot gives.
const COIN_SCENE := preload("res://scenes/coin.tscn")
## The stand-ins a room brings when it runs on its own (F6).
const STAND_IN_ADVENTURER := preload("res://scenes/adventurer.tscn")
const STAND_IN_HUD := preload("res://scenes/hud.tscn")
## How many coins come out of a chest.
const CHEST_COINS := 5
## Seconds the lid stays up before the first coin, between coins, and for a
## coin's hop to the floor.
const POP_WAIT := 0.3
const POP_GAP := 0.12
const POP_TIME := 0.25

## Shown when the last coin in the room is taken: one of the room's own
## chests, picked in the Inspector, or nothing.
@export var coin_reward: Chest

## How many of the room's coins are still there.
var _coins_left := 0
## How many of the room's slimes are still alive.
var _slimes_left := 0


func _ready() -> void:
	# The room connects every coin it holds to one function of its own: the
	# parent listens to its children. A coin taken on an earlier visit is
	# gone before the room is seen.
	for coin: Coin in find_children("*", "Coin"):
		var id := Game.id_of(coin)
		if Game.is_marked(id):
			coin.queue_free()
			continue
		coin.collected.connect(_on_coin_collected.bind(id))
		_coins_left += 1
	# Passing a signal up: each doorway's entered is connected straight to
	# the room's own exit_requested, which sends it on with the same values.
	for doorway: Doorway in find_children("*", "Doorway"):
		doorway.entered.connect(exit_requested.emit)
	# CONNECT_ONE_SHOT: the connection is removed after its first call. A
	# chest can be opened again and again; its coins come out the first time.
	# A chest opened on an earlier visit has given its coins: it is shown
	# open, and not connected at all.
	for chest: Chest in find_children("*", "Chest"):
		var id := Game.id_of(chest)
		if Game.is_marked(id):
			chest.open_at_once()
		else:
			chest.opened.connect(_on_chest_opened.bind(chest, id), CONNECT_ONE_SHOT)
	# CONNECT_DEFERRED: the call waits until the end of the frame. A pot
	# breaks while physics reports the bump, and adding an area, such as a
	# coin, before physics has finished makes Godot print an error.
	for pot: Pot in find_children("*", "Pot"):
		var id := Game.id_of(pot)
		if Game.is_marked(id):
			pot.queue_free()
			continue
		pot.broken.connect(_on_pot_broken.bind(id), CONNECT_DEFERRED)
	# Many signals into one: every slime's died goes to the same function,
	# which counts them down and emits one cleared for the room.
	for slime: Slime in find_children("*", "Slime"):
		slime.died.connect(_on_slime_died)
		_slimes_left += 1
	# Every coin was taken on an earlier visit: the reward is there already.
	if coin_reward != null and _coins_left == 0:
		coin_reward.show_at_once()
	# Run on its own with F6, the room is the game's current scene, and no
	# dungeon is there to bring the adventurer and the HUD: the room brings
	# stand-ins. In the dungeon, the dungeon is the current scene.
	if get_tree().current_scene == self:
		_add_stand_ins()


## Where the adventurer stands on coming in by `entry`, the name of one of
## the markers in Entries.
func entry_position(entry: StringName) -> Vector2:
	var marker := get_node_or_null(NodePath("Entries/" + entry)) as Marker2D
	if marker == null:
		push_warning("%s has no entry named %s" % [name, entry])
		return Vector2(160, 112)
	return marker.position


# The id comes from bind(): the signal's own value comes first.
func _on_coin_collected(_value: int, id: String) -> void:
	Game.mark(id)
	_coins_left -= 1
	if _coins_left == 0 and coin_reward != null:
		# Calling down: the room knows its own chest and tells it what to do.
		coin_reward.appear()


func _on_slime_died() -> void:
	_slimes_left -= 1
	if _slimes_left == 0:
		cleared.emit()
		# A group call: every node in the group torches gets light() called,
		# however many there are, with no wire to any of them. It reaches the
		# whole tree, and the dungeon holds one room at a time: these are the
		# room's own torches.
		get_tree().call_group(&"torches", &"light")


# A coroutine: each await hands control back to the game until its signal
# comes. The timers are made with process_always false, so they wait while the
# game is paused too.
func _on_chest_opened(chest: Chest, id: String) -> void:
	# Marked at once: leave the room while the coins come out, and they are
	# lost, but the chest stays opened.
	Game.mark(id)
	await get_tree().create_timer(POP_WAIT, false).timeout
	# The coins hop out of the chest one by one to a row in front of it.
	for i in CHEST_COINS:
		var coin := _drop_coin(chest.position + Vector2(0, -8))
		var to := chest.position + Vector2(-24 + i * 12, 20)
		var hop := coin.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		hop.tween_property(coin, ^"position", to, POP_TIME)
		await get_tree().create_timer(POP_GAP, false).timeout


func _on_pot_broken(at: Vector2, id: String) -> void:
	Game.mark(id)
	_drop_coin(at)


# An adventurer at the room's first entry and a HUD, wired as the dungeon
# wires them. The doorways lead nowhere: a toast says where they would.
func _add_stand_ins() -> void:
	var adventurer := STAND_IN_ADVENTURER.instantiate() as Adventurer
	adventurer.position = (get_node("Entries").get_child(0) as Marker2D).position
	add_child(adventurer)
	var hud := STAND_IN_HUD.instantiate() as Hud
	add_child(hud)
	adventurer.health_changed.connect(hud.show_health)
	hud.show_health(Game.health(), Game.MOST_HEALTH)
	hud.show_coins(Game.coins())
	exit_requested.connect(_on_exit_requested_alone)


func _on_exit_requested_alone(room_name: String, entry: StringName) -> void:
	Toast.show_message("This way leads to the %s (%s)." % [room_name, entry])


func _drop_coin(at: Vector2) -> Coin:
	var coin := COIN_SCENE.instantiate() as Coin
	coin.position = at
	add_child(coin)
	return coin
