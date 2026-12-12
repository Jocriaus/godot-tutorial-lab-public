# Step 23: The neighbour's house: other ways

Other ways to build what step 23 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: `GIFTS.roll(rng_for(day(), "gift"))` made fresh at every call, so any hour gives the
same gift; the save keeps `gift_day`; the door's Opens and Closes keep the hours.

Other ways:
- ★ **A deck of gifts for the week.** Shuffle the table's lines once a week and deal one a day: no
  gift twice until every one has come. Put a line in the deck as many times as its weight (6 eggs, 4
  turnips, ...) and it becomes a shuffle bag: the odds hold over the bag, without long streaks.
  Trade-off: with one card per line, the weights stop mattering. (API checked)

  ```gdscript
  # game.gd: the week's gifts dealt from a shuffled deck: no gift twice until each has come.
  func gift_on(on_day: int) -> Dictionary:
  	var deck: Array = range(GIFTS.entries.size())
  	shuffle(deck, rng_for(0, "gift_deck"))
  	var entry := GIFTS.entries[deck[(on_day - 1) % deck.size()]]
  	var count := rng_for(on_day, "gift").randi_range(entry.least, entry.most)
  	return {"item": entry.item, "count": count}
  ```
- **Never the same gift two days running.** Copy the weights, set yesterday's line to 0 and roll.
  Yesterday's gift can be worked out as tomorrow's weather is; to stay exact it must itself follow
  the rule, so walk from day 1 as step 27's `_walk_chests()` does. Trade-off: a walk per call.
- **Weights that follow friendship.** Multiply each line's weight by a factor from a saved
  friendship count before rolling on the day's stream. Gifts then answer to play; trade-off: the week
  no longer repeats from the seed alone, so the count must be saved.
- **Roll at dawn and save it ([P2](../OTHER_WAYS.md)).** `"gift": {"item": "turnip", "count": 2}` written in
  `start_day()`; `take_gift()` reads and clears it. Trade-off: as P2.
- **Check** with a gift calendar: a throwaway script ([P4](../OTHER_WAYS.md)) printing `todays_gift()` for days 1 to 7 of
  one seed shows the week's variety at a glance; in the game, the Remote Inspector shows `gift_day`
  under `Saves`' `state`. (not run)
