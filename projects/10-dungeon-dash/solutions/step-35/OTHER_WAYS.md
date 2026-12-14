# Step 35: Player 2 joins: other ways

Other ways to build what step 35 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the dungeon's `_input()` hears Start before the pause menu does. Start from a
device that isn't the one Player 1 last played with brings in `hero_2.tscn` (the hero
inherited, as player 2, in the second skin, the blue tunic and other hair) on that device,
and marks the event handled, so the menu stays shut. Player 1 keeps their device. Each
player's hearts are kept in the save (`"hearts"` and `"hearts_2"`) and shown in a row of
their own, Player 2's tinted blue. The pause menu gets a Player 2 Leaves button through two
small additions to the shell, `PauseMenu.add_button()` and `show_button()`. In the lesson's
tests, Start on the first controller with Player 1 on the keyboard added Hero2 without
pausing; Start on the keyboard paused; a hit on Player 2 left the hearts at 6 and 5; Player
2 Leaves took them out.

Other ways:

**How Player 2 comes in**
- ★ **A prompt on the HUD.** Show "Player 2: press Start" under Player 1's hearts while
  only one plays, with the glyph of a controller nobody uses. Trade-off: players find
  joining without being told, at the cost of a corner of the screen. (not run)
- **Any button joins.** Take the first press of any button from a device nobody plays
  with. Trade-off: quicker, but a controller knocked on the table brings in a hero.
  (not run)
- **Up to four players.** Keep the heroes in an array and give each joiner the next
  scene and number. Trade-off: the HUD, the camera and the co-op rules must all handle
  four; two is enough for this dungeon's rooms. (API checked)

  ```gdscript
  # dungeon.gd, another way: up to four players in an array, each on their
  # own device, each hero from its own scene.
  extends Node3D

  const HERO_SCENES: Array[PackedScene] = []
  const MOST := 4

  var _heroes: Array[Hero] = []


  func _input(event: InputEvent) -> void:
  	if _heroes.size() >= MOST or not event.is_action_pressed(&"pause"):
  		return
  	var device := PlayerInput.device_of(event)
  	for hero in _heroes:
  		if hero.input.device == device or hero.input.last_device == device:
  			return
  	_join(device)
  	get_viewport().set_input_as_handled()


  func _join(device: int) -> void:
  	var hero := HERO_SCENES[_heroes.size()].instantiate() as Hero
  	hero.player = _heroes.size() + 1
  	add_child(hero)
  	hero.input.device = device
  	_heroes.append(hero)
  ```
- **A lobby before the run.** Players press Start on a screen before New Game, and the run
  begins with everyone in. Trade-off: nobody joins mid-run by accident, but nobody can
  join mid-run on purpose either. (not run)

**How Player 2 looks**
- ★ **A palette swap.** One set of sheets, and a shader that swaps the tunic's red ramp
  for blue on Player 2's layers. Trade-off: no second sheets to draw and keep in step,
  but a shader to write, and only colours can change, not the hair. (not run)
- **Modulate.** Tint Player 2's Outfit layer blue. Trade-off: one property, but a tint
  darkens and muddies the red rather than recolouring it. (not run)
- **Set the frames in code.** Keep one hero.tscn and set each layer's `sprite_frames` in
  `_join()`. Trade-off: no second scene, but the look is in code, not in a scene you can
  open. (not run)

**Each player's hearts**
- **One list in the save.** `"hearts": [6, 4]` holds every player's. Trade-off: tidier for
  more players, but a save from before holds a number there, so it needs converting:
  the time to raise `SAVE_VERSION` (step 33). The lesson adds `"hearts_2"`, which an older
  save simply lacks. (API checked)

  ```gdscript
  # game.gd, another way: every player's hearts in one list, "hearts": [6, 4].
  extends Node

  const MAX_HEARTS := 6


  func hearts(player := 1) -> int:
  	var all: Array = Saves.state.get("hearts", [MAX_HEARTS, MAX_HEARTS])
  	return int(all[player - 1])


  func add_hearts(amount: int, player := 1) -> void:
  	var all: Array = Saves.state.get("hearts", [MAX_HEARTS, MAX_HEARTS])
  	all[player - 1] = clampi(int(all[player - 1]) + amount, 0, MAX_HEARTS)
  	Saves.state["hearts"] = all
  ```

**Leaving**
- **Hold Back to leave.** Player 2 holds Back (Select) for two seconds. Trade-off: no menu
  needed, but a hidden gesture to learn. (not run)
- **An inherited pause menu.** Make the game's own pause menu scene, inherited from the
  shell's, with the button in it. Trade-off: the button shows in the editor, but every
  change to the shell's menu must still fit the inherited one; `add_button()` keeps the
  shell's scene untouched. (not run)
