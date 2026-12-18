# Step 36: A minigame after every turn: other ways

This page lists other ways to build what step 36 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Each item is marked to show how it was checked:
- **(API checked):** every engine name in the snippet exists in Godot 4.7.2, and the snippet parses.
- **(run):** what it does was also measured in a small test script (a probe).
- **(not run):** an editor action, a command line or a sketch.

**The lesson's way:**
- **Choosing:** `choose_minigame()` draws the kind with `rand_weighted()`, four in six a free-for-all, then takes the minigame of that kind played least, drawing among ties, all from the turn's seed.
- **Going:** the park makes the minigame with `instantiate()`, sets `after_turn`, and opens it with `change_scene_to_node()`.
- **Moving on:** `Minigame.end()` pays and, after a turn, calls `Party.finish_minigame()`, which counts the play and starts the next turn in the same moment.

## Choosing the minigame

- ★ **A bag of minigames.** Put every minigame's ID in a bag kept in the save, shuffled from the party's seed, and take the next one each turn; when the bag is empty, fill it again. Each minigame comes once before any comes twice, but the kinds come as the bag falls, not mostly free-for-alls. `Array.shuffle()` draws from Godot's own generator, not the party's, so the bag is shuffled by hand. (API checked)

  ```gdscript
  var bag: Array = Saves.state.get("bag", [])
  if bag.is_empty():
  	for data in FreePlay.load_all():
  		bag.append(data.id)
  	var rng := Party.rng_for("bag")
  	for i in range(bag.size() - 1, 0, -1):
  		var j := rng.randi_range(0, i)
  		var held: Variant = bag[i]
  		bag[i] = bag[j]
  		bag[j] = held
  var id: String = bag.pop_front()
  Saves.state["bag"] = bag
  ```

- **The kind from the spaces.** The outline's other choice: the spaces the seats stand on make the sides. Teal coin spaces against the rest: all four alike, a free-for-all; one apart, a 1 vs 3; two and two, a 2 vs 2. The minigame must then take its sides from the spaces too, not from the standings. (API checked)

  ```gdscript
  var on_coins: Array[int] = []
  for n in Party.SEATS:
  	if _board.spaces[Party.space(n)].kind == BoardSpace.Kind.COINS:
  		on_coins.append(n)
  var kind := MinigameData.Kind.FREE_FOR_ALL
  match on_coins.size():
  	1, 3:
  		kind = MinigameData.Kind.ONE_VS_THREE
  	2:
  		kind = MinigameData.Kind.TWO_VS_TWO
  ```

- **A weight for each minigame.** MinigameData gains `@export var weight := 1.0`, and the draw is over every minigame at once, each weight divided by one more than its plays so far: a favourite comes more often, and none comes too often. (API checked)

  ```gdscript
  var all := FreePlay.load_all()
  var weights := PackedFloat32Array()
  for data in all:
  	weights.append(data.weight / (1.0 + Party.played(data.id)))
  var pick := all[Party.rng_for("minigame").rand_weighted(weights)]
  ```

- **A roulette.** Choose first, then show it: the banner runs through the names of the kind's minigames, faster to slower, and stops on the one chosen, as the die does. (not run)

- **The players vote.** Three minigames on a card, each person moving their own cursor, CPUs voting from the seed, the most votes playing. It makes the choice the players', and takes longer. (not run)

## Going to the minigame and coming back

- ★ **Connect the end to the party.** In place of the `after_turn` flag, the park connects the minigame's own `ended` signal to `Party.finish_minigame()` before the change of scene. Party is an autoload, so the connection lives on after the park is gone; Free Play connects nothing. `ended` comes in `end()` right after the coins, so it is still one moment. (API checked)

  ```gdscript
  var minigame := (load(data.scene) as PackedScene).instantiate() as Minigame
  minigame.ended.connect(Party.finish_minigame.bind(data.id))
  get_tree().change_scene_to_node(minigame)
  ```

- **Load while the banner shows.** `load_threaded_request()` starts loading the minigame's scene in the background as the banner names it; `load_threaded_get()` takes it when the wait is over, so a big minigame opens without a hitch. (API checked)

  ```gdscript
  ResourceLoader.load_threaded_request(data.scene)
  await _wait(MINIGAME_TIME)
  var scene := ResourceLoader.load_threaded_get(data.scene) as PackedScene
  ```

- **A fade between them.** A CanvasLayer over everything with a black ColorRect, its alpha tweened up before the change of scene; the minigame fades in from black in its own `_ready()`. (API checked)

  ```gdscript
  var fade := create_tween()
  fade.tween_property($Fade/Black, "modulate:a", 1.0, 0.3)
  await fade.finished
  get_tree().change_scene_to_node(minigame)
  ```

- **The minigame over the board.** `add_child()` the minigame to the park instead of changing scene, hide the board, and free the minigame at its end: the park keeps everything, with no reload. Two cameras, two HUDs and two pause menus must then take turns, and a minigame's `_leave()` must not change scene. (not run)

## Saving

- **Save the minigame chosen.** Keep its ID in the save as the banner names it, `Saves.state["minigame"] = data.id`, so a party loaded again plays exactly that minigame, even after an update has added minigames that would change the draw. (API checked)
