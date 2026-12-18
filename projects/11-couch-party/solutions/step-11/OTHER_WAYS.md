# Step 11: Choosing a character: other ways

Other ways to build what step 11 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: each character is a `Character` resource in `data/characters/`, and `Cast.ALL`
preloads them in the order the join screen offers them. A seat saves the character's ID. The
doll puts a character on by swapping each layer's Sprite Frames, and up and down on a card step
round the list, past any character another seat has.

Other ways:
- ★ **Find the characters by their folder.** Instead of a list in code, load every file in
  `data/characters/`. A new character is then only a new file. `ResourceLoader.list_directory()`
  lists the resources as the game sees them, also in an exported game, where `DirAccess` would
  find `.remap` files instead of `.tres`. Trade-off: the files come in name order (bear, cat,
  fox, ...), so add an `@export var order := 0` to `Character` and sort by it if the people
  should come first. (run: it listed the eight files in name order)

  ```gdscript
  static func load_all() -> Array[Character]:
  	var found: Array[Character] = []
  	for file in ResourceLoader.list_directory("res://data/characters/"):
  		var character := load("res://data/characters/" + file) as Character
  		if character != null:
  			found.append(character)
  	return found
  ```
- ★ **Catch a repeated ID when the game starts.** The step's likely error is a duplicated file
  that kept Pip's ID. A static check in `cast.gd` names it at once instead of leaving a card
  that won't move. `_static_init()` runs once, when the class is first used. (run: with
  `wren.tres` set to ID `pip`, it printed "Two characters have the ID "pip"")

  ```gdscript
  static func _static_init() -> void:
  	var seen: Dictionary[String, bool] = {}
  	for character in ALL:
  		if seen.has(character.id):
  			push_error("Two characters have the ID \"%s\": give each its own." % character.id)
  		seen[character.id] = true
  ```
- **The list as a resource of its own.** Make a `CastList` resource holding the characters in
  order, save one as `data/cast.tres`, and fill its array in the Inspector, where elements can
  be dragged into a new order. `Cast.ALL` becomes `preload("res://data/cast.tres").characters`.
  Trade-off: one more file to keep, but nobody edits code to add a character. (API checked)

  ```gdscript
  class_name CastList
  extends Resource
  ## The characters, in the order the join screen offers them.
  @export var characters: Array[Character] = []
  ```
- **Save the file's path, not an ID.** The seat keeps `character.resource_path` and loads it
  back. Trade-off: no `Cast.find()` and no ID to type, but renaming or moving a file breaks
  every save that names it, where an ID stays the same. Saving the character's place in the
  list is worse again: adding one in the middle changes everyone's. (API checked)

  ```gdscript
  func keep(character: Character) -> void:
  	seat_state["character"] = character.resource_path

  func wear() -> Character:
  	return load(str(seat_state["character"])) as Character
  ```
- **Hold to keep scrolling.** The lesson moves once per press. Holding the stick or a key can
  repeat instead: once at once, again after 0.4 s, then every 0.12 s. Trade-off: with eight
  characters a tap each is quick, so it matters more for a long list, such as a name or a
  colour picker. This replaces the card's `_physics_process()`. (API checked)

  ```gdscript
  ## How long a held press waits before it repeats, and how often it repeats.
  const FIRST_REPEAT := 0.4
  const REPEAT := 0.12

  var _held_for := 0.0
  var _next_at := 0.0


  func _physics_process(delta: float) -> void:
  	var way := _input.get_action_strength(&"move_down") - _input.get_action_strength(&"move_up")
  	if absf(way) < 0.5:
  		_held_for = 0.0
  		return
  	if _held_for == 0.0:
  		_next_at = FIRST_REPEAT
  	elif _held_for < _next_at:
  		_held_for += delta
  		return
  	else:
  		_next_at += REPEAT
  	_held_for += delta
  	Party.next_character(seat, 1 if way > 0.0 else -1)
  	_pick_sound.play()
  	show_seat()
  ```
- **Arrows the mouse can click.** Make `Up` and `Down` **TextureButton**s (the arrow as
  **Texture Normal**, **Focus > Mode** None, as the join screen's buttons) and connect them to
  the same step. Trade-off: the mouse belongs to no seat, so it can change anyone's pick: fine
  on one couch, not where players can't see each other. (API checked)

  ```gdscript
  func _ready() -> void:
  	($Lines/Picture/Arrows/Up as TextureButton).pressed.connect(_pick.bind(-1))
  	($Lines/Picture/Arrows/Down as TextureButton).pressed.connect(_pick.bind(1))


  func _pick(step: int) -> void:
  	Party.next_character(seat, step)
  	_pick_sound.play()
  	show_seat()
  ```
- **Show the pick off.** After a pick, walk the doll for a moment, then stand it still again. A
  tween made by the card belongs to it, so it stops if the card goes. Call it from the pick, not
  from `show_seat()`, which runs whenever any seat changes. (API checked)

  ```gdscript
  _doll.play(&"walk_down")
  create_tween().tween_callback(_doll.play.bind(&"idle_down")).set_delay(0.6)
  ```
- **A random pick.** A "surprise me" press, or a CPU's choice, can take any free character.
  Trade-off: the lesson gives CPUs the first free one, so a party starts the same way every
  time, which the tests and screenshots count on; a random choice should use the party's seed
  so a loaded party gets the same faces. (API checked)

  ```gdscript
  func random_character(n: int) -> void:
  	var free := Cast.ALL.filter(func(each: Character) -> bool: return not is_taken(each.id, n))
  	if not free.is_empty():
  		_seat(n)["character"] = (free.pick_random() as Character).id
  ```
- **See the character in the editor.** Put `@tool` on the first line of `doll.gd` and the
  doll's **Character** setting shows the character in any scene that holds a doll, not only
  when the game runs. Trade-off: the script then runs inside the editor too, where a mistake in
  it shows errors while you edit scenes. (not run)
- **A scene per character.** Make each character a scene inherited from `doll.tscn` (**Scene >
  New Inherited Scene...**) with its own sheets, and save the scene's path. Trade-off: a
  character can then have nodes of its own, such as sparkles, but eight scenes are harder to
  compare than eight rows of settings, and the save holds a path. (not run)
- **Skins by colour, not by sheet.** The two people's bodies, `human_v01` and `human_v02`, are
  two sheets that differ only in colour. Step 12 recolours the outfit with a palette shader;
  the same swap could give one body many skins. Trade-off: every skin then needs its colours
  listed somewhere, and a shader to read them. (not run)
