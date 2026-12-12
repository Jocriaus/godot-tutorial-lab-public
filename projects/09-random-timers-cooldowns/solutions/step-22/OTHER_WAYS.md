# Step 22: Weighted tables as Resources: other ways

Other ways to build what step 22 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: ItemData, LootEntry and LootTable Resources edited in the Inspector; `roll()` with
`rand_weighted()`; a `@tool` `_get_property_list()` and `_get()` show each line's Chance.

Other ways:
- ★ **A roll button in the Inspector.** `@export_tool_button` (Godot 4.4 and later) puts a button
  on the table: click it and the Output shows 10 000 draws beside the weights, without running the
  game. Trade-off: output in the Output panel only. (API checked: parses in 4.7.2; not clicked in
  the editor)

  ```gdscript
  # loot_table.gd (already @tool): a button in the Inspector that rolls the table and prints the shares.
  @export_tool_button("Roll 10 000 times") var roll_button: Callable = _print_rolls

  func _print_rolls() -> void:
  	var rng := RandomNumberGenerator.new()
  	var all := weights()
  	var counts := PackedInt32Array()
  	counts.resize(all.size())
  	for i in 10000:
  		var index := rng.rand_weighted(all)
  		if index >= 0:
  			counts[index] += 1
  	for index in counts.size():
  		print("%d: %.1f %% (weights %.1f %%)" % [index, counts[index] / 100.0, chance(index)])
  ```
- **The beginner's table: a const Dictionary.** Item ids to weights in `game.gd`, rolled with the
  same `rand_weighted()`. Trade-off: no Inspector, no least and most, nothing to share with the
  gifts and chests. (API checked)

  ```gdscript
  # game.gd: the beginner's table, in code.
  const FORAGE_WEIGHTS := {"blackberry": 12.0, "chamomile": 8.0, "honeycomb": 4.0, "golden_acorn": 1.0}

  func roll_forage(rng: RandomNumberGenerator) -> String:
  	var index := rng.rand_weighted(PackedFloat32Array(FORAGE_WEIGHTS.values()))
  	return FORAGE_WEIGHTS.keys()[index]
  ```
- **A typed Dictionary export.** `@export var weights_by_item: Dictionary[ItemData, float]` edits
  item and weight on one line in the Inspector, with no LootEntry resources. Trade-off: no least and
  most, no Chance group, and the order is the order lines were added. (run: weights 3 and 1 gave 3021
  and 979 of 4000)
- **The weighted pick written out.** What `rand_weighted()` does inside: one `randf()` times the
  total, then subtract weights until it goes below zero. Worth showing once; for a table with
  hundreds of lines, cache the running totals and use `PackedFloat32Array.bsearch(r, false)`, and
  for huge tables drawn millions of times an alias table (Vose) draws in constant time. (run: 100 000
  picks 48.06, 31.99, 15.89, 4.06 %)

  ```gdscript
  # The weighted pick written out: what rand_weighted() does inside.
  static func pick_weighted(weights: PackedFloat32Array, rng: RandomNumberGenerator) -> int:
  	var total := 0.0
  	for weight in weights:
  		total += weight
  	if total <= 0.0:
  		return -1
  	var left := rng.randf() * total
  	for index in weights.size():
  		left -= weights[index]
  		if left < 0.0:
  			return index
  	# randf() can give 1.0 exactly: then the last line with any weight.
  	for index in range(weights.size() - 1, -1, -1):
  		if weights[index] > 0.0:
  			return index
  	return -1
  ```
- **Tables in a spreadsheet: CSV.** One `data/loot/tables.csv` read with `FileAccess.get_csv_line()`
  suits a designer balancing dozens of tables at once. Trade-off: Godot imports a `.csv` as a
  translation unless its Import dock is set to Keep File; no type checks; items named by id strings.
  (not run)
- **Nested tables.** A LootEntry that may hold a `sub_table: LootTable` instead of an item ("one of
  the rare things", rolled again) lets many tables share one rare pool. Trade-off: the Chance group
  must multiply through the levels.
