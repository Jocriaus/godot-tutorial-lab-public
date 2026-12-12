# Step 27: Seeing the odds: other ways

Other ways to build what step 27 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: an Odds CanvasLayer with a Facts label and an OddsChart that `_draw()`s 10 000
`rand_weighted()` draws beside ticks for the weights, on a new `show_odds` action; bad-luck
protection walks every morning from day 1 and makes the first chest iron after four dry mornings.

Other ways:
- ★ **Rising odds instead of a hard floor.** Each dry morning adds 15 % to every chest's iron
  chance, so a drought ends sooner on average and the fifth dry morning can't happen. Other
  variants: the pseudo-random distribution of Warcraft III and Dota (chance C times the mornings
  since the last), or the shuffle bag of step 24. Trade-off: rising odds also raise the average, so
  lower the base chance to keep it. (run, 2000 seeds over 28 days: no protection, iron on 41.7 % of
  mornings and droughts up to 15; the lesson's floor, 44.4 % and at most 4; rising odds, 52.7 % and
  at most 5) (API checked)

  ```gdscript
  # game.gd: rising odds instead of a hard floor: each dry morning adds 15 % to every chest.
  func _roll_chests_rising(on_day: int, dry: int) -> Array[Dictionary]:
  	var rng := rng_for(on_day, "chests")
  	var order: Array = range(CHEST_SPOTS)
  	shuffle(order, rng)
  	var chance := minf(IRON_CHANCE + 0.15 * dry, 1.0)
  	var chests: Array[Dictionary] = []
  	for number: int in order.slice(0, rng.randi_range(CHESTS_LEAST, CHESTS_MOST)):
  		chests.append({"number": number, "iron": rng.randf() < chance})
  	return chests
  ```
- ★ **Custom monitors in the debugger.** `Performance.add_custom_monitor()` graphs any number in
  Debugger > Monitors while the game runs from the editor: the dry mornings, today's forage count.
  No panel to build. Trade-off: for the developer only; the lesson's panel is for players and works
  on a controller. (run: the monitor was registered and read its value)

  ```gdscript
  # game.gd, a line at the end of _ready(): the Monitors tab graphs it while the game runs.
  Performance.add_custom_monitor(&"farm/mornings_without_iron", func() -> int: return days_without_iron(day()))
  ```
- **A test instead of a look.** 100 000 draws on a fixed seed, each line within half a point of its
  chance. A fixed seed keeps the test from failing by chance; an unseeded one needs a wider margin.
  (run: passes) (API checked)

  ```gdscript
  # test: 100 000 seeded draws land near the weights; a fixed seed keeps the test from flaking.
  func test_weights_hold() -> Variant:
  	var table := LootTable.new()
  	for weight: float in [12.0, 8.0, 4.0, 1.0]:
  		var entry := LootEntry.new()
  		entry.weight = weight
  		table.entries.append(entry)
  	var rng := RandomNumberGenerator.new()
  	rng.seed = 2024
  	var counts: Array[int] = [0, 0, 0, 0]
  	for i in 100000:
  		counts[rng.rand_weighted(table.weights())] += 1
  	for index in counts.size():
  		var share := counts[index] / 1000.0
  		if absf(share - table.chance(index)) > 0.5:
  			return "line %d: %.2f %% drawn, %.2f %% expected" % [index, share, table.chance(index)]
  	return ""
  ```
- **Bars without `_draw()`.** A Label and a ProgressBar per line in a VBoxContainer: the beginner's
  chart, themed by the menu Theme. Trade-off: no tick for the expected share (a second, thinner bar
  could show it). (API checked)

  ```gdscript
  # odds.gd: the beginner's chart, with no _draw(): a ProgressBar per line.
  func show_shares(names: Array[String], shares: Array[float]) -> void:
  	for child in _bars.get_children():
  		child.queue_free()
  	for index in shares.size():
  		var label := Label.new()
  		label.text = names[index]
  		var bar := ProgressBar.new()
  		bar.max_value = 100.0
  		bar.value = shares[index]
  		bar.custom_minimum_size = Vector2(0, 10)
  		_bars.add_child(label)
  		_bars.add_child(bar)
  ```
- **A debug-only panel.** `if not OS.is_debug_build(): queue_free()` in `odds.gd`'s `_ready()` keeps
  it out of the release build. Trade-off: the lesson treats it as a player feature, remappable in
  Options.
