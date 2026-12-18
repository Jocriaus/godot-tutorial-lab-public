# SPDX-License-Identifier: MIT
extends Node
## This game's save data, kept in the shell's Saves: the party's seed, its
## length, the turn and whose go it is, the minigames played, and its four
## seats. A seat has a character, a colour, a person or a CPU playing it,
## coins, trophies and a space on the board. An autoload, reached as Party.

## Seat n's device changed during the party: another device took the seat
## over, or a CPU did.
signal device_changed(n: int)
## Seat n's coins or trophies changed.
signal score_changed(n: int)

## The save format's version. Raise it only when a key changes meaning: a
## key that is new gets its default when an older save loads.
const SAVE_VERSION := 1
## The seats round the board. Seats count from 0: seat 0 is player 1.
const SEATS := 4

## How well the CPUs play, and the levels' names as the pause menu shows
## them.
enum CpuLevel { EASY, NORMAL }
const CPU_LEVEL_NAMES: Array[String] = ["Easy", "Normal"]
## How many turns a party plays, as the join screen offers them: ten, the
## first, unless the host chooses a longer party.
const LENGTHS: Array[int] = [10, 15, 20]

## The device each seat's person plays with, as PlayerInput numbers them:
## a key set or a controller, or PlayerInput.NOBODY while the seat is open.
## Not saved: a device's number can change between one evening and the
## next, so on the join screen each person presses a button to take a seat.
## Every seat starts open here, not in _ready(): a minigame run on its own
## (F6) seats its party before any autoload is ready.
var devices: Array[int] = [PlayerInput.NOBODY, PlayerInput.NOBODY,
		PlayerInput.NOBODY, PlayerInput.NOBODY]


func _ready() -> void:
	Saves.version = SAVE_VERSION
	# A new party: no seed until the party starts, ten turns, the first turn,
	# the first seat's go, no minigames played yet, and four seats.
	Saves.defaults = {"seed": 0, "turns": LENGTHS[0], "turn": 1, "mover": 0,
			"played": {}, "seats": new_seats()}


## Opens every seat, as the join screen does when it opens.
func free_all_seats() -> void:
	devices.clear()
	for n in SEATS:
		devices.append(PlayerInput.NOBODY)


## The device seat n's person plays with, or PlayerInput.NOBODY.
func device(n: int) -> int:
	return devices[n]


## The seat a device holds, or -1 if it holds none.
func seat_of(player_device: int) -> int:
	return devices.find(player_device)


## Seats a device's person and returns the seat: -1 if the device holds a
## seat already or every seat is taken. In a new party the person takes the
## first open seat, in the look its last person played it in, or with the
## first character nobody else has. In a party carried on the seats keep
## their characters, and the person takes the first open seat a person
## played, or once those are taken, a CPU's.
func join(player_device: int) -> int:
	if seat_of(player_device) != -1:
		return -1
	var n := _open_seat()
	if n != -1:
		devices[n] = player_device
		if not has_started():
			_offer_look(n)
		offer_character(n)
	return n


## Opens seat n again. In a new party its character is freed for the others;
## a party carried on keeps it for whoever takes the seat.
func leave(n: int) -> void:
	devices[n] = PlayerInput.NOBODY
	if not has_started():
		_seat(n)["character"] = ""


## Moves seat n's person to the next open seat, right (1) or left (-1),
## round from the end to the start, and returns the seat they hold now: n if
## every other seat is taken. In a party carried on, so each person can find
## the seat they played.
func move_seat(n: int, step: int) -> int:
	var at := n
	for i in SEATS - 1:
		at = posmod(at + step, SEATS)
		if devices[at] == PlayerInput.NOBODY:
			devices[at] = devices[n]
			devices[n] = PlayerInput.NOBODY
			return at
	return n


## True if a seat other than seat n has this character.
func is_taken(id: String, n: int) -> bool:
	for other in SEATS:
		if other != n and character(other) == id:
			return true
	return false


## Keeps seat n's character if no other seat has it, or else gives it the
## first one nobody has.
func offer_character(n: int) -> void:
	if character(n) != "" and not is_taken(character(n), n):
		return
	for each in Cast.ALL:
		if not is_taken(each.id, n):
			_seat(n)["character"] = each.id
			return


## Moves seat n to the next character along Cast.ALL, down the list (1) or
## up it (-1), past any that another seat has, round from the end to the
## start.
func next_character(n: int, step: int) -> void:
	var count := Cast.ALL.size()
	var at := Cast.index_of(character(n))
	for i in count - 1:
		at = posmod(at + step, count)
		if not is_taken(Cast.ALL[at].id, n):
			_seat(n)["character"] = Cast.ALL[at].id
			return


## True if a seat other than seat n has colour c. Every seat has a colour,
## an open seat too: the CPU that plays it wears it.
func is_colour_taken(c: int, n: int) -> bool:
	for other in SEATS:
		if other != n and colour(other) == c:
			return true
	return false


## Moves seat n to the next colour in SeatColours, right (1) or left (-1),
## past any that another seat has, round from the end to the start.
func next_colour(n: int, step: int) -> void:
	var count := SeatColours.NAMES.size()
	var at := colour(n)
	for i in count - 1:
		at = posmod(at + step, count)
		if not is_colour_taken(at, n):
			_seat(n)["colour"] = at
			return


## Gives seat n to another device during the party, or to a CPU with
## PlayerInput.NOBODY, as when its controller goes missing.
func hand_over(n: int, player_device: int) -> void:
	devices[n] = player_device
	_seat(n)["cpu"] = player_device == PlayerInput.NOBODY
	device_changed.emit(n)


## The host's seat: the first seat a person holds, or -1 with nobody seated.
## The host starts the party.
func host() -> int:
	for n in SEATS:
		if devices[n] != PlayerInput.NOBODY:
			return n
	return -1


## Starts the party as the seats stand: a CPU plays every open seat, with a
## character nobody else has, and each person's look is kept for next time.
## A new party gets its seed here; a party carried on keeps its own.
func start() -> void:
	for n in SEATS:
		_seat(n)["cpu"] = devices[n] == PlayerInput.NOBODY
		offer_character(n)
		if not is_cpu(n):
			Records.keep_look(n, character(n), colour(n))
	if not has_started():
		reseed()


## True once the party has started: it has its seed, from start(). A party
## that Continue loads has started; one from New Game starts on the join
## screen.
func has_started() -> bool:
	return party_seed() != 0


# Gives seat n the look its last person played it in: its character, which
# offer_character() then changes if another seat has it, and its colour. An
# open seat's CPU gives up the colour and takes seat n's; a person keeps
# theirs. A look the game no longer has, from an older records.cfg, is left
# out.
func _offer_look(n: int) -> void:
	var look := Records.look(n)
	if look.is_empty() or Cast.find(look[0]) == null \
			or look[1] < 0 or look[1] >= SeatColours.NAMES.size():
		return
	_seat(n)["character"] = look[0]
	for other in SEATS:
		if other != n and colour(other) == look[1]:
			if devices[other] != PlayerInput.NOBODY:
				return
			_seat(other)["colour"] = colour(n)
	_seat(n)["colour"] = look[1]


# The seat a person joining takes: the first open one, or in a party carried
# on, the first open seat a person played, and once those are taken, the
# first open one; -1 if every seat is taken.
func _open_seat() -> int:
	if has_started():
		for n in SEATS:
			if devices[n] == PlayerInput.NOBODY and not is_cpu(n):
				return n
	return devices.find(PlayerInput.NOBODY)


## Four seats as a new party has them: each a CPU in a colour of its own,
## with no character chosen, no coins or trophies, on the start space.
func new_seats() -> Array:
	var seats: Array = []
	for n in SEATS:
		seats.append({"character": "", "colour": n, "cpu": true,
				"coins": 0, "trophies": 0, "space": 0})
	return seats


## The party's seed: the same seed, the same dice, events and minigames.
func party_seed() -> int:
	# JSON has one kind of number, so a loaded save holds 1.0, not 1.
	return int(Saves.state.get("seed", 0))


## Gives the party a new seed. Free Play does before each minigame, so a
## minigame played twice doesn't play the same twice.
func reseed() -> void:
	Saves.state["seed"] = randi_range(1, 0x7fffffff)


## A random number generator of its own for one use in this turn, such as
## "coin_grab:coins": the party's seed, the turn and the use's name hashed
## together. The same party plays the same again, and each use draws from a
## stream of its own, so drawing more for one never moves another.
func rng_for(use: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_from_text("%d:%d:%s" % [party_seed(), turn(), use])
	return rng


## A number made from text: FNV-1a, 32 bits. It is written here, not taken
## from String.hash(), so it stays the same whatever version of Godot runs
## the game, and a saved party plays the same after an update.
static func seed_from_text(text: String) -> int:
	var number := 2166136261
	for byte in text.to_utf8_buffer():
		number = ((number ^ byte) * 16777619) & 0xFFFFFFFF
	return number


## How many turns the party plays.
func turns() -> int:
	return int(Saves.state.get("turns", LENGTHS[0]))


## Sets how many turns the party plays, as the host chose on the join screen.
func set_turns(count: int) -> void:
	Saves.state["turns"] = count


## The turn being played, from 1.
func turn() -> int:
	return int(Saves.state.get("turn", 1))


## True once the party's last turn and its minigame are over.
func is_over() -> bool:
	return turn() > turns()


## The seat whose go it is this turn, from 0: each seat rolls in turn, in
## seat order. SEATS once all four have gone.
func mover() -> int:
	return int(Saves.state.get("mover", 0))


## Passes the go to the next seat. After the last seat's go, mover() is
## SEATS until the next turn.
func next_mover() -> void:
	Saves.state["mover"] = mover() + 1


## Starts the next turn: its number one higher, and the first seat's go.
func next_turn() -> void:
	Saves.state["turn"] = turn() + 1
	Saves.state["mover"] = 0


## How many times this party has played a minigame after a turn, by the
## minigame's ID.
func played(id: String) -> int:
	return int((Saves.state.get("played", {}) as Dictionary).get(id, 0))


## The minigame after the turn is over: it counts as played once more, and
## the next turn starts.
func finish_minigame(id: String) -> void:
	var counts: Dictionary = Saves.state.get("played", {})
	counts[id] = played(id) + 1
	Saves.state["played"] = counts
	next_turn()


## Seat n's roll of the die this turn, 1 to 6, from the party's seed: the
## same party rolls the same dice again.
func roll(n: int) -> int:
	return rng_for("die:%d" % n).randi_range(1, 6)


## The id of the character seat n plays, such as "fox"; "" until one is
## chosen.
func character(n: int) -> String:
	return str(_seat(n)["character"])


## Seat n's colour, as a number from 0.
func colour(n: int) -> int:
	return int(_seat(n)["colour"])


## True if a CPU plays seat n, false if a person does.
func is_cpu(n: int) -> bool:
	return bool(_seat(n)["cpu"])


## How well the party's CPUs play. The party keeps it, so a saved party
## keeps its level; a new one starts at Normal.
func cpu_level() -> CpuLevel:
	return int(Saves.state.get("cpu_level", CpuLevel.NORMAL)) as CpuLevel


func set_cpu_level(level: CpuLevel) -> void:
	Saves.state["cpu_level"] = level


func coins(n: int) -> int:
	return int(_seat(n)["coins"])


## Adds coins to seat n, or takes some away with a negative amount, never
## below none. The coins a person's seat gets count for Coin Hoard.
func add_coins(n: int, amount: int) -> void:
	_seat(n)["coins"] = maxi(coins(n) + amount, 0)
	score_changed.emit(n)
	if amount > 0 and not is_cpu(n):
		Achievements.add(&"coins_collected", amount)


func trophies(n: int) -> int:
	return int(_seat(n)["trophies"])


## Adds trophies to seat n, or takes some away, never below none.
func add_trophies(n: int, amount: int) -> void:
	_seat(n)["trophies"] = maxi(trophies(n) + amount, 0)
	score_changed.emit(n)


## The seat in the lead: the first of the standings. In a 1 vs 3 it plays
## alone.
func leader() -> int:
	return standings()[0]


## The seats in first place, in seat order: the leader, and every seat
## level with it in both trophies and coins. They share the win.
func winners() -> Array[int]:
	var out: Array[int] = []
	for n in SEATS:
		if place(n) == 1:
			out.append(n)
	return out


## Seat n's place in the standings, from 1. Seats level in both trophies and
## coins share a place, and the place after them is left out: 1, 1, 3.
func place(n: int) -> int:
	var ahead := 0
	for other in SEATS:
		if trophies(other) > trophies(n):
			ahead += 1
		elif trophies(other) == trophies(n) and coins(other) > coins(n):
			ahead += 1
	return ahead + 1


## The seats in order, the leader first: the most trophies, then the most
## coins, and of seats level in both, the first seat first. In a 2 vs 2
## the first and the fourth play the second and the third.
func standings() -> Array[int]:
	var order: Array[int] = []
	for n in SEATS:
		order.append(n)
	order.sort_custom(_ahead)
	return order


# Whether seat a stands ahead of seat b.
func _ahead(a: int, b: int) -> bool:
	if trophies(a) != trophies(b):
		return trophies(a) > trophies(b)
	if coins(a) != coins(b):
		return coins(a) > coins(b)
	return a < b


## The space seat n stands on, counted round the board from the start.
func space(n: int) -> int:
	return int(_seat(n)["space"])


## Puts seat n on a space of the board.
func move_to(n: int, board_space: int) -> void:
	_seat(n)["space"] = board_space


# Seat n's values in the run's state. A state with no seats yet, before any
# run has started, gets a new party's.
func _seat(n: int) -> Dictionary:
	if not Saves.state.has("seats"):
		Saves.state["seats"] = new_seats()
	return Saves.state["seats"][n]
