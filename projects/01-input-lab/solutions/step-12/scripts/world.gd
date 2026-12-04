# SPDX-License-Identifier: MIT
extends Node2D

const END_SCREEN := "res://scenes/end_screen.tscn"
## How long the town takes to fade out once the day is over, in seconds.
const FADE_TIME := 0.5

## How many parcels the town has, counted when it opens.
var _total := 0
## The mailbox the courier stands at, or null.
var _mailbox_in_reach: Mailbox = null

@onready var _ground: TileMapLayer = $Ground
@onready var _town: Node2D = $Town
@onready var _courier: Courier = $Town/Courier
@onready var _hud: Hud = $Hud
@onready var _day_timer: Timer = $DayTimer
@onready var _music: AudioStreamPlayer = $Music
@onready var _pickup_sound: AudioStreamPlayer = $PickupSound
@onready var _deliver_sound: AudioStreamPlayer = $DeliverSound
@onready var _day_end_sound: AudioStreamPlayer = $DayEndSound
@onready var _pause_menu: PauseMenu = $PauseMenu


func _ready() -> void:
	_pause_menu.save_requested.connect(_on_save_requested)
	# The camera follows the courier, but never past the edges of the ground.
	var cells := _ground.get_used_rect()
	var tile_size := _ground.tile_set.tile_size
	_courier.set_camera_limits(Rect2i(cells.position * tile_size, cells.size * tile_size))
	# A loaded run puts the courier back where they were saved.
	if Game.state.has("courier"):
		var at: Array = Game.state["courier"]
		_courier.position = Vector2(at[0], at[1])
	# Every parcel and mailbox put itself in a group, so the world finds them
	# all without knowing their names. Parcels collected earlier in a loaded
	# run are taken away.
	var collected: Array = Game.state["collected"]
	for parcel: Parcel in get_tree().get_nodes_in_group(&"parcels"):
		_total += 1
		if String(parcel.name) in collected:
			parcel.queue_free()
		else:
			parcel.picked_up.connect(_on_parcel_picked_up)
	for mailbox: Mailbox in get_tree().get_nodes_in_group(&"mailboxes"):
		mailbox.used.connect(_on_mailbox_used)
		mailbox.reach_changed.connect(_on_mailbox_reach_changed)
	# The day goes on from the time a loaded run had left. When the timer
	# runs out, the day is lost.
	_day_timer.timeout.connect(_end_day.bind(false))
	_day_timer.start(Game.state["time_left"])
	_update_hud()


func _process(_delta: float) -> void:
	_hud.show_time(_day_timer.time_left)


func _on_parcel_picked_up(parcel: Parcel) -> void:
	var carried: Array = Game.state["carried"]
	var collected: Array = Game.state["collected"]
	carried.append(parcel.colour)
	collected.append(String(parcel.name))
	_pickup_sound.play()
	_update_hud()


func _on_mailbox_used(mailbox: Mailbox) -> void:
	var carried: Array = Game.state["carried"]
	if mailbox.colour not in carried:
		return
	carried.erase(mailbox.colour)
	_deliver_sound.play()
	_update_hud()
	if _delivered() == _total:
		_end_day(true)


func _on_mailbox_reach_changed(mailbox: Mailbox, courier_near: bool) -> void:
	if courier_near:
		_mailbox_in_reach = mailbox
	elif _mailbox_in_reach == mailbox:
		_mailbox_in_reach = null
	_update_hud()


# Every collected parcel is either carried or delivered.
func _delivered() -> int:
	var carried: Array = Game.state["carried"]
	var collected: Array = Game.state["collected"]
	return collected.size() - carried.size()


func _update_hud() -> void:
	var carried: Array = Game.state["carried"]
	_hud.show_parcels(carried, _delivered(), _total)
	# The prompt to deliver shows at a mailbox the courier has a parcel for.
	_hud.show_hint(_mailbox_in_reach != null and _mailbox_in_reach.colour in carried)


# The day is over, won or lost. The clock and the town stop, the pause menu
# no longer opens, and the end-of-day jingle plays; once it has finished,
# the town fades out and the end screen opens. The save is left as it was.
func _end_day(won: bool) -> void:
	Game.day_result = {"won": won, "delivered": _delivered(), "total": _total,
			"time_left": _day_timer.time_left}
	_day_timer.stop()
	set_process(false)
	_town.process_mode = Node.PROCESS_MODE_DISABLED
	_pause_menu.process_mode = Node.PROCESS_MODE_DISABLED
	_music.stop()
	_day_end_sound.play()
	var tween := create_tween()
	# tween_await (new in 4.7) holds the tween until the sound's finished
	# signal comes; the timeout lets it go on anyway, say on a computer with
	# no sound device.
	tween.tween_await(_day_end_sound.finished).set_timeout(3.0)
	tween.tween_property(self, "modulate", Color.BLACK, FADE_TIME)
	tween.tween_callback(get_tree().change_scene_to_file.bind(END_SCREEN))


func _on_save_requested() -> void:
	Game.state["courier"] = [_courier.position.x, _courier.position.y]
	Game.state["time_left"] = _day_timer.time_left
	_pause_menu.show_saved(Game.save_run() == OK)
