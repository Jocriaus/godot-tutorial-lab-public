# Step 28: Win and lose: other ways

Other ways to build what step 28 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the Warden's fall wins the run, and the hero's fall loses it. Both open the
shell's end screen, which pauses the game, with a RunNumbers grid under the message: the
floor, the foes felled, the coins and the time. Game keeps those numbers in the save; the
dungeon adds each frame's time while it runs, so the pause and the menus don't count. The
eight achievements are AchievementData resources in `Achievements.LIST`. The game tells the
bus what they count (`Events.stat_added`): a floor reached, a floor got through unhurt, a pot
broken, the Warden beaten, a run that ends with 100 coins. Achievements adds each count up.
The Achievements autoload moves to the end of the list, after Events.

Other ways:

**When the run ends**
- ★ **Retry the same seed.** Give the end screen's other button the text "Retry" and start
  the run again from its seed, for a player who wants another go at the same floors. The
  shell's EndScreen already has the button and its `next_pressed` signal. (API checked)

  ```gdscript
  func _ready() -> void:
  	_end_screen.next_pressed.connect(_on_retry)


  func _on_retry() -> void:
  	var seed_text := Game.seed_text()
  	Saves.new_run(Saves.slot, Saves.slot_name)
  	Game.set_seed_text(seed_text)
  	get_tree().reload_current_scene()
  ```
- **Permadeath.** Empty the slot when the run ends, so Continue can't bring a lost run back
  from its last save. Trade-off: the run really is over, but a player who quits by accident
  loses it too. (API checked)

  ```gdscript
  # The run is over: its slot is emptied, .bak and all.
  func _forget_run() -> void:
  	var path := Saves.slot_path(Saves.slot)
  	for file: String in [path, path + ".bak"]:
  		if FileAccess.file_exists(file):
  			DirAccess.remove_absolute(file)
  ```
- **A moment before the screen.** Slow the game with `Engine.time_scale` as the Warden
  crumbles, then open the end screen, as step 18's hit stop does for a hit. (not run)
- **A results scene.** Change to a scene of its own instead of the pop-up end screen; Game
  still holds the numbers, so the scene reads them as RunNumbers does. Trade-off: room for
  more (a map of the run, the achievements it unlocked), and one more scene to keep. (not run)

**The run's numbers**
- **Time from the clock.** Note `Time.get_ticks_msec()` when the run starts and subtract at
  the end. Trade-off: no code every frame, but the pause and the menus count unless you
  subtract them as well, and a loaded save has to keep the time played so far anyway.
  (not run)
- **Count up.** Tween each number from 0 on the end screen. The end screen's children
  process while the game is paused, so the tween runs: in a probe, a label under a node that
  always processes counted up to 23 within a second of a paused tree. (run)

  ```gdscript
  func _count_up(label: Label, to: int) -> void:
  	create_tween().tween_method(func(n: float) -> void: label.text = str(roundi(n)),
  			0.0, float(to), 0.8)
  ```
- **Best runs.** Keep each seed's best time in a ConfigFile of its own, as Achievements keeps
  its counts, and show "Best: 10:02" under the time. (not run)
- **Game counts from the bus.** Game could connect to `Events.foe_fell` itself instead of
  the dungeon calling `Game.add_felled()`. In a probe, an autoload's `_ready()` could connect
  to the signal of an autoload below it in the list: every autoload is in the tree before the
  first `_ready()` runs. Trade-off: one less line in the dungeon, but Game then depends on the
  bus. (run)

**Achievements**
- ★ **Rules in one place.** An `AchievementRules` node that listens to the bus and decides,
  for example, that a floor was got through untouched when `floor_changed` comes with no hurt
  since the last one. Trade-off: Game and the dungeon stay free of achievement code, but the
  rules need to hear every event they depend on. (not run)
- **Unlock by name.** A one-off achievement (the Warden, a floor reached) could be unlocked
  directly, `Achievements.unlock(&"warden")`, with no count. Trade-off: shorter, but there is
  no progress bar, and the shell's Achievements has no such function yet. (not run)
- **A platform's achievements.** On a store that has its own achievements, keep the stat
  names and ids as they are and send each `add()` on to the store's API as well. The course
  uses no addons, so this stays a sketch. (not run)
- **The autoload order.** Achievements doesn't have to be last for its connection: see "Game
  counts from the bus" above. Last is the course's rule: an autoload that uses another comes
  after it, so its `_ready()` finds the other ready too. (run)
