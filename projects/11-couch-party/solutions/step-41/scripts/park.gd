# SPDX-License-Identifier: MIT
extends Node2D
## The park: the party board. A guest stands for each seat on that seat's
## space, as the seat's character in its colour. Turn by turn, each seat in
## order rolls the die, a person with their Action and a CPU after a moment,
## and its guest walks that many spaces round the board, the camera
## following it. A seat that passes or lands on the Prize Stall with the
## coins may trade them for a trophy; then the space it lands on does what
## it says: coins, a loss, or an event. When all four have gone, the turn's
## minigame plays, and after it the next turn begins. Each turn begins
## with an autosave. After the last turn the party ends: the final
## standings, on the win screen if a person came first, with how many
## parties people have won on this couch, or the lose screen if a CPU did.
## When a seat changes hands, its guest takes the new device.

## The seat asked to press answered: true for its Action, false for Down,
## which says no at the Prize Stall.
signal answered(yes: bool)

## What an event space does, drawn from the party's seed: a gust blows a
## trophy from the leader to the last, two seats swap places, or coins rain
## on the last.
enum Event { GUST, SWAP, SHOWER }

## The scene each seat's guest is made from.
const GUEST_SCENE := preload("res://scenes/guest.tscn")
## Where each seat's guest stands, from the middle of its space: the first
## two seats in front, the other two behind, so four on one space stand
## apart.
const STANDING: Array[Vector2] = [Vector2(-6, 4), Vector2(6, 4), Vector2(-6, -4), Vector2(6, -4)]
## Where the die shows, from the feet of the guest whose go it is: over its
## hat. A trophy bought pops up from there too.
const DIE_ABOVE := Vector2(0, -44)
## The die's face 1 among the frames of props_small.png: the first of its
## second row. Faces 2 to 6 follow it.
const FACE_ONE := 8
## How long the die shows each face as it spins, in seconds.
const SPIN_TIME := 0.08
## How long a CPU watches the die spin before it rolls, or thinks at the
## Prize Stall, in seconds.
const CPU_WAIT := 0.8
## How long the number rolled shows before the guest walks, in seconds.
const PAUSE_TIME := 0.6
## How long a guest takes from one space to the next, in seconds: the 48 px
## at its walking speed.
const STEP_TIME := Board.SPACING / Guest.SPEED
## How long the banner shows what happened, a trade or a space, before the
## next go, in seconds.
const NEWS_TIME := 1.2
## How long two guests take to swap places, in seconds.
const SWAP_TIME := 0.6
## What a trophy costs at the Prize Stall, in coins.
const PRICE := 20
## The coins that rain on the last seat.
const SHOWER_COINS := 10
## How often each kind of minigame comes after a turn, by
## MinigameData.Kind: a free-for-all four times in six, a 1 vs 3 and a
## 2 vs 2 once each.
const KIND_WEIGHTS: Array[float] = [4.0, 1.0, 1.0]
## How long the banner names the turn's minigame before it opens, in
## seconds.
const MINIGAME_TIME := 2.0
## How long the banner says the party is over before the final standings
## show, in seconds.
const END_TIME := 2.0
## The places as the final standings name them.
const PLACES: Array[String] = ["1st", "2nd", "3rd", "4th"]

@onready var _board: Board = $Board
@onready var _guests: Node2D = $Guests
@onready var _camera: GroupCamera = $Camera
@onready var _prompts: SeatPrompts = $SeatPrompts
@onready var _die: Sprite2D = $Die
@onready var _die_sound: AudioStreamPlayer = $Die/Sound
@onready var _trophy: Sprite2D = $Trophy
@onready var _trophy_sound: AudioStreamPlayer = $Trophy/Sound
@onready var _step_sound: AudioStreamPlayer = $StepSound
@onready var _coin_sound: AudioStreamPlayer = $CoinSound
@onready var _loss_sound: AudioStreamPlayer = $LossSound
@onready var _swap_sound: AudioStreamPlayer = $SwapSound
@onready var _minigame_sound: AudioStreamPlayer = $MinigameSound
@onready var _win_sound: AudioStreamPlayer = $WinSound
@onready var _lose_sound: AudioStreamPlayer = $LoseSound
@onready var _winner_song: AudioStreamPlayer = $WinnerSong
@onready var _end_screen: EndScreen = $EndScreen
@onready var _turn_number: Label = $Top/Screen/Turn/Lines/Number
@onready var _turn_who: Label = $Top/Screen/Turn/Lines/Who
@onready var _offer: HBoxContainer = $Top/Screen/Turn/Lines/Offer
@onready var _trade: PromptHint = $Top/Screen/Turn/Lines/Offer/Trade
@onready var _keep: PromptHint = $Top/Screen/Turn/Lines/Offer/Keep

# The guest whose go it is, or null between goes.
var _mover: Guest
# The seat asked to press, to roll or to choose at the Prize Stall, or -1.
var _asked := -1
# True while the seat asked chooses at the Prize Stall, where Down says no.
# Otherwise it is asked to roll, and the die spins.
var _choosing := false
# How long a CPU asked to press has left to wait, in seconds.
var _cpu_wait := 0.0
# The face the spinning die shows, and how long it has shown it.
var _face := 1
var _spin := 0.0


func _ready() -> void:
	for n in Party.SEATS:
		var guest := GUEST_SCENE.instantiate() as Guest
		guest.name = "Guest%d" % (n + 1)
		guest.device = Party.device(n)
		guest.character = Cast.find(Party.character(n))
		guest.colour = Party.colour(n)
		guest.position = _board.position_of(Party.space(n)) + STANDING[n]
		_guests.add_child(guest)
		# The board moves the guests, so their own physics step, which would
		# walk them by their stick, is off.
		guest.set_physics_process(false)
		guest.pose(&"idle_down")
		_prompts.follow(n, guest)
	Party.device_changed.connect(_on_device_changed)
	var coins := 0
	for n in Party.SEATS:
		coins += Party.coins(n)
	print("Couch Party ready: slot %d, turn %d, %d seats, %d coins in all, parties won: %d" % [
			Saves.slot, Party.turn(), Party.SEATS, coins, Records.parties_won()])
	_play_turns()


# The die stays over the guest whose go it is, and spins while its seat
# waits to roll.
func _process(delta: float) -> void:
	if _mover == null:
		return
	_die.global_position = _mover.global_position + DIE_ABOVE
	if _asked != -1 and not _choosing:
		_spin += delta
		if _spin >= SPIN_TIME:
			_spin = 0.0
			_face = _face % 6 + 1
			_show_face(_face)


# The seat asked to press answers: a person with their Action, or Down at
# the Prize Stall, and a CPU yes when its wait is over. Here in the physics
# step, where the guest's input counts presses, and so a pause holds it.
func _physics_process(delta: float) -> void:
	if _asked == -1:
		return
	var yes := false
	var no := false
	if Party.is_cpu(_asked):
		_cpu_wait -= delta
		yes = _cpu_wait <= 0.0
	else:
		yes = _mover.input.is_action_just_pressed(&"action")
		no = _choosing and _mover.input.is_action_just_pressed(&"move_down")
	if yes or no:
		_asked = -1
		answered.emit(yes)


# Plays the party's turn: each seat's go in seat order, then the turn's
# minigame. The saved party says whose go it is, so a party carried on goes
# on from there, and one saved after the last go plays the minigame. Once
# the last turn's minigame is over, the party ends instead.
func _play_turns() -> void:
	if Party.is_over():
		await _end_party()
		return
	# A turn about to begin saves the party, with the saving icon up: as the
	# party starts, and after each turn's minigame. The first go starts
	# meanwhile.
	if Party.mover() == 0:
		Saves.autosave()
	while Party.mover() < Party.SEATS:
		await _go(Party.mover())
	await _play_minigame()


# Every seat has had its go: the banner names the turn's minigame, then it
# opens. It plays, pays, starts the next turn and comes back to the park.
func _play_minigame() -> void:
	var data := choose_minigame()
	_turn_number.text = "Minigame!"
	_turn_who.text = data.display_name
	_minigame_sound.play()
	await _wait(MINIGAME_TIME)
	var minigame := (load(data.scene) as PackedScene).instantiate() as Minigame
	minigame.after_turn = true
	get_tree().change_scene_to_node(minigame)


# The last turn is over: the banner names the winner, then the final
# standings show, on the win screen if a person shares first place, which
# counts one more party won on this couch and plays the win jingle, then
# the winner's song, or the lose screen if only CPUs do. Its Title button
# goes back to the title. A party a person played counts for Party Starter,
# and a person's win for Couch Champion.
func _end_party() -> void:
	var winners := Party.winners()
	var names: Array[String] = []
	for n in winners:
		names.append("P%d" % (n + 1))
	var heading := " and ".join(names) + (" wins!" if winners.size() == 1 else " win!")
	_turn_number.text = "Party over!"
	_turn_who.text = heading
	await _wait(END_TIME)
	if range(Party.SEATS).any(func(n: int) -> bool: return not Party.is_cpu(n)):
		Achievements.add(&"parties_played")
	var message := "Final standings:"
	if winners.any(func(n: int) -> bool: return not Party.is_cpu(n)):
		Records.add_party_won()
		Achievements.add(&"parties_won")
		message = "Parties won here: %d" % Records.parties_won()
		_win_sound.play()
		# The jingle, then the winner's song, once.
		_win_sound.finished.connect(_winner_song.play, CONNECT_ONE_SHOT)
	else:
		heading = "The CPUs take the trophy"
		_lose_sound.play()
	_end_screen.open(heading, message, "", _standings())


# The final standings: a line for each seat, the first first, with its
# place, its trophies and its coins. The end screen shows them under its
# message, a line each, so they fit the screen at large text too.
func _standings() -> Control:
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override(&"separation", 0)
	for n in Party.standings():
		var line := Label.new()
		line.text = "%s  P%d  %s, %s" % [PLACES[Party.place(n) - 1], n + 1,
				_count_text(Party.trophies(n), "trophy", "trophies"),
				_coins_text(Party.coins(n))]
		lines.add_child(line)
	return lines


## The minigame after this turn, from the party's seed: its kind drawn by
## KIND_WEIGHTS, then the one of that kind this party has played least, and
## of those played as little, one drawn. So every minigame comes round.
static func choose_minigame() -> MinigameData:
	var rng := Party.rng_for("minigame")
	var kind := rng.rand_weighted(PackedFloat32Array(KIND_WEIGHTS))
	var least: Array[MinigameData] = []
	for data in FreePlay.load_all():
		if data.kind != kind:
			continue
		if least.is_empty() or Party.played(data.id) < Party.played(least[0].id):
			least = [data]
		elif Party.played(data.id) == Party.played(least[0].id):
			least.append(data)
	return least[rng.randi_range(0, least.size() - 1)]


# Seat n's go: it rolls, its guest walks that many spaces round the board,
# one at a time, with the camera following it, it may trade at the Prize
# Stall, and the space it lands on does what it says. The waits are the
# park's tweens, so a pause holds them, and they go if the park does.
func _go(n: int) -> void:
	_mover = _guests.get_child(n) as Guest
	_camera.focus = _mover
	if Party.turn() == Party.turns():
		_turn_number.text = "Last turn!"
	else:
		_turn_number.text = "Turn %d" % Party.turn()
	_turn_who.text = "P%d to roll" % (n + 1)
	_die.show()
	_ask(n, false)
	_prompts.ask(n)
	await answered
	_prompts.done(n)
	var roll := Party.roll(n)
	_show_face(roll)
	_die_sound.play()
	_turn_who.text = "P%d rolled %d" % [n + 1, roll]
	await _wait(PAUSE_TIME)
	var from := Party.space(n)
	# No way faces "", so the first step starts the walk.
	_mover.facing = ""
	var walk := create_tween()
	for i in roll:
		walk.tween_method(_walk.bind(n), _board.offset_of(from + i), _board.offset_of(from + i + 1), STEP_TIME)
		walk.tween_callback(_stepped.bind(roll - i - 1))
	await walk.finished
	_mover.facing = "down"
	_mover.pose(&"idle_down")
	var trade := false
	if _board.reaches_start(from, roll) and Party.coins(n) >= PRICE:
		trade = await _choose(n)
	# All the go does reaches the party together, with the next seat's go:
	# a save made before this plays the go again, the same roll from the
	# same space, and one made after it goes on with the next go.
	Party.move_to(n, _board.next(from, roll))
	if trade:
		Party.add_coins(n, -PRICE)
		Party.add_trophies(n, 1)
	_land(n)
	Party.next_mover()
	await _wait(NEWS_TIME)
	_mover = null
	_camera.focus = null


# Asks seat n to press: to roll, or with choosing, to choose at the Prize
# Stall. A CPU answers yes after a moment.
func _ask(n: int, choosing: bool) -> void:
	_asked = n
	_choosing = choosing
	_cpu_wait = CPU_WAIT


# Seat n passed or landed on the Prize Stall with the coins for a trophy: it
# chooses, a person with Action to trade or Down to keep the coins, a CPU
# always trading. True to trade. The trade reaches the party with the rest
# of the go.
func _choose(n: int) -> bool:
	_turn_who.text = "P%d: a trophy for %s?" % [n + 1, _coins_text(PRICE)]
	_show_offer(n)
	_ask(n, true)
	var trade: bool = await answered
	_choosing = false
	_offer.hide()
	if trade:
		_trophy_sound.play()
		_pop_trophy()
		_turn_who.text = "P%d buys a trophy!" % (n + 1)
	else:
		_turn_who.text = "P%d keeps the coins" % (n + 1)
	await _wait(NEWS_TIME)
	return trade


# The choice's two prompts, in seat n's own device's buttons. A CPU's seat
# shows none.
func _show_offer(n: int) -> void:
	_offer.visible = not Party.is_cpu(n)
	if _offer.visible:
		_trade.device = Party.device(n)
		_keep.device = Party.device(n)


# Seat n's go ends on its space, which does what it says: coins, a loss, or
# an event. The banner and a sound say what happened.
func _land(n: int) -> void:
	var space := _board.spaces[Party.space(n)]
	match space.kind:
		BoardSpace.Kind.COINS:
			Party.add_coins(n, space.coins)
			_coin_sound.play()
			_turn_who.text = "P%d: +%s" % [n + 1, _coins_text(space.coins)]
		BoardSpace.Kind.LOSS:
			# Never more coins than the seat has.
			var lost := mini(Party.coins(n), -space.coins)
			Party.add_coins(n, -lost)
			_loss_sound.play()
			if lost > 0:
				_turn_who.text = "P%d: -%s" % [n + 1, _coins_text(lost)]
			else:
				_turn_who.text = "P%d has no coins to lose" % (n + 1)
		BoardSpace.Kind.EVENT:
			_event(n)


# Seat n landed on an event space: the event it draws happens, to the
# leader and the last of the standings, or to seat n and another.
func _event(n: int) -> void:
	var order := Party.standings()
	var first := order[0]
	var last := order[Party.SEATS - 1]
	match draw_event(n):
		Event.GUST:
			Party.add_trophies(first, -1)
			Party.add_trophies(last, 1)
			_trophy_sound.play()
			_turn_who.text = "Gust: P%d's trophy to P%d" % [first + 1, last + 1]
		Event.SWAP:
			# Any of the other three, counted on from seat n, from a stream of
			# its own.
			var other := (n + Party.rng_for("swap:%d" % n).randi_range(1, Party.SEATS - 1)) % Party.SEATS
			_swap(n, other)
			_turn_who.text = "Swap: P%d and P%d" % [n + 1, other + 1]
		Event.SHOWER:
			Party.add_coins(last, SHOWER_COINS)
			_coin_sound.play()
			_turn_who.text = "Shower: P%d +%s" % [last + 1, _coins_text(SHOWER_COINS)]


## The event seat n draws on an event space this turn, from the party's
## seed, out of those that can happen: a gust only when the leader has a
## trophy to lose.
static func draw_event(n: int) -> Event:
	var events: Array[Event] = [Event.SWAP, Event.SHOWER]
	if Party.trophies(Party.leader()) > 0:
		events.append(Event.GUST)
	return events[Party.rng_for("event:%d" % n).randi_range(0, events.size() - 1)]


# Seats a and b swap spaces, and their guests slide across to each other's,
# the camera showing them all.
func _swap(a: int, b: int) -> void:
	var space_a := Party.space(a)
	var space_b := Party.space(b)
	Party.move_to(a, space_b)
	Party.move_to(b, space_a)
	_swap_sound.play()
	_camera.focus = null
	var slide := create_tween().set_parallel()
	slide.tween_property(_guests.get_child(a), "position", _board.position_of(space_b) + STANDING[a], SWAP_TIME)
	slide.tween_property(_guests.get_child(b), "position", _board.position_of(space_a) + STANDING[b], SWAP_TIME)


# A trophy pops up over the guest whose go it is, and fades.
func _pop_trophy() -> void:
	_trophy.global_position = _mover.global_position + DIE_ABOVE
	_trophy.modulate.a = 1.0
	_trophy.show()
	var pop := create_tween()
	pop.tween_property(_trophy, "position:y", _trophy.position.y - 16.0, NEWS_TIME)
	pop.parallel().tween_property(_trophy, "modulate:a", 0.0, NEWS_TIME).set_ease(Tween.EASE_IN)
	pop.tween_callback(_trophy.hide)


# Waits a while on a tween of the park's, which a pause holds.
func _wait(seconds: float) -> void:
	await create_tween().tween_interval(seconds).finished


# Puts seat n's guest a distance along the board, walking the way the path
# goes there: a new way, a new walk.
func _walk(offset: float, n: int) -> void:
	var at := _board.point_at(offset)
	_mover.position = at + STANDING[n]
	var facing := _facing_for(_board.point_at(offset + 1.0) - at)
	if facing != _mover.facing:
		_mover.facing = facing
		_mover.pose(StringName("walk_" + facing))


# The guest reached a space, with a number of spaces left to walk: the die
# counts them down, and goes at the last.
func _stepped(left: int) -> void:
	_step_sound.play()
	if left > 0:
		_show_face(left)
	else:
		_die.hide()


func _show_face(face: int) -> void:
	_die.frame = FACE_ONE + face - 1


func _on_device_changed(n: int) -> void:
	(_guests.get_child(n) as Guest).device = Party.device(n)
	_prompts.show_prompt(n)
	if _choosing and n == _asked:
		_show_offer(n)


# A number of coins in words: "1 coin", "3 coins".
static func _coins_text(amount: int) -> String:
	return _count_text(amount, "coin", "coins")


# A number of things, as "1 trophy" or "3 trophies".
static func _count_text(amount: int, one: String, more: String) -> String:
	return "%d %s" % [amount, one if amount == 1 else more]


# The facing nearest a direction, as a guest's walk is named.
static func _facing_for(direction: Vector2) -> String:
	if absf(direction.x) >= absf(direction.y):
		return "right" if direction.x > 0.0 else "left"
	return "down" if direction.y > 0.0 else "up"
