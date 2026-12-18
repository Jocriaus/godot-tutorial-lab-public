# SPDX-License-Identifier: MIT
class_name FreePlay
extends Control
## Free Play: every minigame in data/minigames, one at a time, with its
## kind, rules, time and best score, to play on its own with the seats taken
## on the join screen. Anyone's left and right choose, Action plays and Pause
## goes back to the title; the mouse has a button for each. A minigame's
## results come back here, to the minigame just played.

## Where the minigames' data is: each MinigameData file in it is a minigame.
const DATA_DIR := "res://data/minigames"

## The scene Back opens.
@export_file("*.tscn") var title_scene := "res://shell/title.tscn"

## Every minigame, in the order the screen shows them.
var minigames: Array[MinigameData] = []
## The minigame showing, as an index into minigames.
var at := 0

# The ID of the minigame played last, so the screen comes back to it. A
# static var belongs to the script, not to one screen, so it outlives the
# change of scene.
static var _last_id := ""

# True once the screen is on its way to another scene.
var _done := false

@onready var _back: Button = $Layout/Top/Back
@onready var _previous: TextureButton = $Layout/Top/Previous
@onready var _name: Label = $Layout/Top/Name
@onready var _next: TextureButton = $Layout/Top/Next
@onready var _play: Button = $Layout/Top/Play
@onready var _kind: Label = $Layout/Center/Card/Lines/Kind
@onready var _rules: Label = $Layout/Center/Card/Lines/Rules
@onready var _time: Label = $Layout/Center/Card/Lines/Time
@onready var _best: Label = $Layout/Center/Card/Lines/Best
@onready var _choose_sound: AudioStreamPlayer = $ChooseSound


func _ready() -> void:
	minigames = load_all()
	for n in minigames.size():
		if minigames[n].id == _last_id:
			at = n
	_back.pressed.connect(go_back)
	_previous.pressed.connect(choose.bind(-1))
	_next.pressed.connect(choose.bind(1))
	_play.pressed.connect(play)
	show_minigame()


func _process(_delta: float) -> void:
	if _done:
		return
	if _just_pressed(&"move_left"):
		choose(-1)
	elif _just_pressed(&"move_right"):
		choose(1)
	elif _just_pressed(&"action"):
		play()
	elif _just_pressed(&"pause"):
		go_back()


## Every MinigameData in DATA_DIR, in the order goes_before() gives.
static func load_all() -> Array[MinigameData]:
	var out: Array[MinigameData] = []
	# list_directory() names each file as the editor shows it, also in an
	# exported game, which can pack a file under another name. A folder in
	# the list ends in "/".
	for file in ResourceLoader.list_directory(DATA_DIR):
		if not file.ends_with("/"):
			var data := load(DATA_DIR.path_join(file)) as MinigameData
			if data != null:
				out.append(data)
	out.sort_custom(goes_before)
	return out


## True if minigame a comes before b: free-for-all first, then 1 vs 3, then
## 2 vs 2, and by name within a kind.
static func goes_before(a: MinigameData, b: MinigameData) -> bool:
	if a.kind != b.kind:
		return a.kind < b.kind
	return a.display_name < b.display_name


## Shows the next minigame (step 1) or the one before (step -1), round and
## round the list.
func choose(step: int) -> void:
	at = posmod(at + step, minigames.size())
	_choose_sound.play()
	show_minigame()


## Shows the minigame at `at`: its name, kind, rules, time and best score.
func show_minigame() -> void:
	var data := minigames[at]
	_name.text = data.display_name
	_kind.text = data.kind_name()
	_rules.text = data.rules
	_time.text = "%d seconds" % data.time
	var best := Records.best(data.id)
	_best.text = ("Best: %d" % best) if best > 0 else "No best yet"


## Plays the minigame showing. Its results come back to this screen.
func play() -> void:
	if _done:
		return
	_done = true
	var data := minigames[at]
	_last_id = data.id
	# A new seed for each play, before the minigame draws from it.
	Party.reseed()
	var minigame := (load(data.scene) as PackedScene).instantiate() as Minigame
	minigame.return_scene = scene_file_path
	get_tree().change_scene_to_node(minigame)


## Back to the title.
func go_back() -> void:
	if _done:
		return
	_done = true
	get_tree().change_scene_to_file(title_scene)


# Pressed on any device this frame, with key set A's key or key set B's own.
func _just_pressed(action: StringName) -> bool:
	return Input.is_action_just_pressed(action) or Input.is_action_just_pressed(StringName("b_" + action))
