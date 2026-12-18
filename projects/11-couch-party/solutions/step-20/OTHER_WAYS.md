# Step 20: Free Play: other ways

Other ways to build what step 20 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: Free Play on the title starts a run with `Saves.NO_SLOT`, which nothing can save,
and opens a join screen inherited from `join.tscn` whose Start opens `free_play.tscn`. That
screen reads every MinigameData in `data/minigames` with `ResourceLoader.list_directory()`,
sorts them by kind and name, and shows one at a time on a card; anyone's left and right choose,
Action plays and Pause goes back. `play()` sets the minigame's Return Scene to the screen's own
path, and a static var remembers which minigame was played. The title's menu moves into a
ScrollContainer with Follow Focus, so six buttons fit at large text.

## The list of minigames

- ★ **A list in the Inspector instead of reading the folder.** Export a typed array on the
  Free Play screen (or on a `MinigameList` resource of its own) and drag the `.tres` files in.
  Trade-off: you choose the order by hand, and a minigame can be left out while it is being
  made; but each new minigame must be added by hand, and a forgotten one is simply missing.
  (run: an exported `Array[MinigameData]` took `king_of_the_hill.tres`)

  ```gdscript
  @export var minigames: Array[MinigameData] = []
  ```
- **`DirAccess.get_files_at()` instead of `ResourceLoader.list_directory()`.** It lists the
  folder as it is on disk. Trade-off: an exported game can keep a resource under another name,
  such as `king_of_the_hill.tres.remap` beside a converted file, so you strip that yourself;
  `list_directory()` names the files as the editor shows them. (run in the editor: the loop
  below found `king_of_the_hill.tres`; not run in an exported game)

  ```gdscript
  for file in DirAccess.get_files_at("res://data/minigames"):
  	file = file.trim_suffix(".remap")
  	if file.get_extension() == "tres":
  		names.append(file)
  ```
- **Sort with a lambda that compares arrays.** Two arrays compare item by item, so
  `[kind, name]` sorts by kind and then by name in one line. Trade-off: shorter than
  `goes_before()`, but a test can't call a lambda, and the rule is hidden inside `load_all()`.
  (run: `[2, "Apple"] < [0, "Zebra"]` was false and the other way round true)

  ```gdscript
  list.sort_custom(func(a: MinigameData, b: MinigameData) -> bool:
  	return [a.kind, a.display_name] < [b.kind, b.display_name])
  ```
- **The comparator on MinigameData itself.** Put `goes_before()` in `minigame_data.gd` as a
  static func, so every list of minigames (Free Play, step 35's choice of the next one, the
  records screen) sorts the same way. Trade-off: one more thing in the data's script, which is
  otherwise only fields. (not run)

## Showing the list

- ★ **A column of buttons instead of one card at a time.** A MenuButtons column of names in a
  ScrollContainer, as the title now has, with the card beside it showing the focused one.
  Trade-off: players see several names at once and the mouse picks one directly; but ten names
  and a card side by side don't fit 320 px at large text, which is why the lesson shows one at a
  time. (not run)
- **An ItemList.** One node that lists names, scrolls, and emits `item_selected`.
  Trade-off: quick to set up, but its look comes from the theme's ItemList styles, which the
  course's UI kit doesn't draw, and it takes the focus, so it answers `ui_*` actions, not the
  game's own (key set A's WASD, key set B). (not run)
- **A grid of cards, as console party games often show.** A GridContainer of small cards, each
  with the minigame's picture. Trade-off: needs a picture per minigame and a focus neighbour
  for each direction, as MenuButtons only links up and down. (not run)
- **Hold left or right to run through the list.** `is_action_just_pressed()` ignores the
  repeats a held key sends (echo events); pass `true` as `is_action_pressed()`'s second argument
  in `_unhandled_input()` to take them. Trade-off: controllers send no echo, so a held d-pad or
  stick needs a repeat timer of your own. (run: an echo D press matched `move_right` with
  `allow_echo` true, and not without it)

  ```gdscript
  func _unhandled_input(event: InputEvent) -> void:
  	if event.is_action_pressed(&"move_right", true):
  		choose(1)
  ```

## Going to Free Play and back

- ★ **The join screen made in code instead of an inherited scene.** Free Play's button could
  instantiate `join.tscn`, set its Party Scene and heading, and change to it, as `play()` does
  with a minigame. Trade-off: one scene fewer, but the heading is set in code, and the Inspector
  no longer shows that a Free Play join screen exists. (run: `party_scene` set on an instance
  of `join.tscn` read back `res://scenes/free_play.tscn`)

  ```gdscript
  var join := (load("res://scenes/join.tscn") as PackedScene).instantiate()
  join.set(&"party_scene", "res://scenes/free_play.tscn")
  get_tree().change_scene_to_node(join)
  ```
- **Remember the last minigame somewhere else.** A static var belongs to the script and lasts
  while the game runs. Instead: a var on the Party autoload (reset with the party, saved with
  it unless you leave it out), Saves.state (saved, which Free Play never does), or metadata on
  the tree's root, which needs no script at all. Trade-off: metadata is a string key nothing
  checks, so a typo fails silently. (run: `root.set_meta(&"last_minigame", ...)` read back with
  `get_meta()`)

  ```gdscript
  get_tree().root.set_meta(&"last_minigame", data.id)
  var last: String = get_tree().root.get_meta(&"last_minigame", "")
  ```
- **A fade that outlives the scene.** The lesson fades the title before changing scene, so the
  menu's sound plays out. A transition autoload (a CanvasLayer with a ColorRect, and its own
  sound player) could fade to black, change scene and fade back in, for every screen at once.
  Trade-off: one more autoload, but every change of scene looks the same. (not run)
- **Stop a second press another way.** The button disables itself; the title's own New Game
  sets the menu's `process_mode` to `PROCESS_MODE_DISABLED` instead, which stops every button
  at once and doesn't grey the pressed one out. (API checked)

## A run that is never saved

- ★ **Check at each caller instead of in Saves.** The pause menu, and later the board's
  autosave, could each check a flag before saving. Trade-off: the rule then lives in several
  places, and a caller that forgets it saves over slot 1; inside `save_run()` and `autosave()`
  it protects every caller. (not run)
- **A flag instead of a slot number.** `var practice := false` on Saves says what it means.
  Trade-off: then a run has a slot and a flag that can disagree; slot 0, which no save file
  uses, holds both in one value. (not run)
- **Hide Save from the game instead of in the shell.** Game 10's `PauseMenu.show_button()` can
  hide any button, and the Free Play minigame could call it. Trade-off: no shell change, but
  every scene with a pause menu must remember to do it. (API checked)

## A title that fits at large text

- ★ **Two columns at large text.** A GridContainer with two columns holds six buttons in
  three rows. Trade-off: MenuButtons links only up and down (it is a VBoxContainer), so a grid
  needs left and right neighbours too, and a mouse user sees the order change between text
  sizes. (not run)
- **Hide the scroll bar.** `SCROLL_MODE_SHOW_NEVER` still scrolls, by focus or by the mouse
  wheel, with no bar. Trade-off: cleaner, but nothing shows that more buttons are below.
  (run: at large text, with the bar hidden, the menu scrolled 116 px to Quit)

  ```gdscript
  scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
  ```
- **Scroll by hand instead of Follow Focus.** `ensure_control_visible()` scrolls just enough to
  show a control; call it from a `focus_entered` handler. Trade-off: the same as Follow Focus
  for one menu, but you choose when it happens, for example only for buttons, not labels.
  (run: with Follow Focus off, it scrolled the menu to Quit)

  ```gdscript
  scroll.ensure_control_visible(quit_button)
  ```
- **A smaller logo at large text.** Scale the logo to half size when large text is on.
  Trade-off: the art is pixel art, and half a pixel can't be drawn, so it looks uneven unless
  you draw a small logo too; and six buttons at large text, 27 px each with 3 px between, take
  177 of the screen's 180 px, so even with no logo at all they barely fit. (not run)
