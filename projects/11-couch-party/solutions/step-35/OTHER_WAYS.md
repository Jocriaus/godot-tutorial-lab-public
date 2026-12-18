# Step 35: Spaces and the Prize Stall: other ways

This page lists other ways to build what step 35 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Each item is marked to show how it was checked:
- **(API checked):** every engine name in the snippet exists in Godot 4.7.2, and the snippet parses.
- **(run):** what it does was also measured in a small test script (a probe).
- **(not run):** an editor action, a command line or a sketch.

**The lesson's way:**
- **The spaces:** `_land()` matches the space's `kind` and changes the party; the banner and a sound say what happened.
- **The offer:** `_choose()` asks the seat with the same `answered` signal the roll uses, now carrying yes or no: **Action** trades and **Down** keeps the coins. A CPU always trades.
- **The events:** `draw_event()`, a static function, draws the event from the party's seed; `_event()` makes it happen.
- **Saving:** every change a go makes to the party happens in one block at its end, together with the next seat's go.

## What a space does

- ★ **Each kind of space does its own thing.** Give BoardSpace a `land(n)` method that does nothing, and each kind a script of its own that extends BoardSpace and overrides it: `coins.tres` uses CoinsSpace, `loss.tres` LossSpace. The park calls `space.land(n)` with no `match`, and a new kind of space is a new script, not a change to the park. The space hands back what the banner should say. (API checked)

  ```gdscript
  # scripts/coins_space.gd
  class_name CoinsSpace
  extends BoardSpace


  func land(n: int) -> String:
  	Party.add_coins(n, coins)
  	return "P%d: +%d coins" % [n + 1, coins]
  ```

- **Coins that fly to the corner.** A coin sprite on the banner's layer flies from the guest to the seat's corner of the HUD before the number changes. `get_global_transform_with_canvas()` gives where the guest shows on the screen, which is where a CanvasLayer's node must start. (API checked)

  ```gdscript
  var coin := Sprite2D.new()
  coin.texture = preload("res://assets/art/props_small.png")
  coin.hframes = 8
  coin.vframes = 2
  $Top.add_child(coin)
  coin.position = _mover.get_global_transform_with_canvas().origin
  var fly := create_tween()
  fly.tween_property(coin, "position", Vector2(24, 20), 0.5)
  fly.tween_callback(coin.queue_free)
  ```

- **A count that runs up.** In the HUD, `tween_method()` counts the coins up one by one instead of jumping to the new number. A tween between two ints passes ints to the method. (run)

  ```gdscript
  var count := create_tween()
  count.tween_method(func(shown: int) -> void: _coins_label.text = str(shown), before, after, 0.4)
  ```

## The Prize Stall

- ★ **Stop at the stall on the way past.** Walk to the stall, stop there to ask, then walk the rest of the roll, as the stall would be visited on the way. The lesson's walk tween moves into a function of its own, `_walk_steps()`, called twice. What the seat chose still reaches the party at the end of the go. (API checked)

  ```gdscript
  # In _go(), in place of the one walk.
  var to_stall := _board.spaces.size() - from
  var trade := false
  if to_stall <= roll and Party.coins(n) >= PRICE:
  	await _walk_steps(n, from, to_stall)
  	trade = await _choose(n)
  	await _walk_steps(n, 0, roll - to_stall)
  else:
  	await _walk_steps(n, from, roll)
  ```

- **Godot's ConfirmationDialog.** A dialog with an OK and a Cancel button, renamed Trade and Keep. It is quick to make, but it is a window of its own over the game, and any device's **ui_accept** presses its buttons, not only the seat's own. (API checked)

  ```gdscript
  var ask := ConfirmationDialog.new()
  ask.dialog_text = "A trophy for 20 coins?"
  ask.ok_button_text = "Trade"
  ask.cancel_button_text = "Keep"
  add_child(ask)
  ask.confirmed.connect(func() -> void: answered.emit(true))
  ask.canceled.connect(func() -> void: answered.emit(false))
  ask.popup_centered()
  ```

- **More than one trophy.** With 40 coins a seat could buy two: offer again while it has enough. The party changes only at the end of the go, so the loop counts what is spent. (API checked)

  ```gdscript
  var bought := 0
  while Party.coins(n) - bought * PRICE >= PRICE and await _choose(n):
  	bought += 1
  ```

- **A price that rises.** Each trophy makes the next dearer: 20 coins, then 30, then 40. The price comes from the trophies the seat has, which the save keeps already. (API checked)

  ```gdscript
  func price_for(n: int) -> int:
  	return PRICE + 10 * Party.trophies(n)
  ```

- **A CPU that sometimes keeps its coins.** An Easy CPU buys only half the time. The chance comes from the party's seed, so a party loaded again chooses the same. (API checked)

  ```gdscript
  var keeps := Party.cpu_level() == Party.CpuLevel.EASY and Party.rng_for("stall:%d" % n).randf() < 0.5
  ```

## Events

- ★ **Events with weights.** A gust is the cruellest event, so make it rarer: `rand_weighted()` picks an index with the chance its weight gives it. Weights of 3, 3 and 1 make a gust 1 in 7. (run)

  ```gdscript
  # Swap, shower and gust.
  var weights := PackedFloat32Array([3.0, 3.0, 1.0])
  var pick := Party.rng_for("event:%d" % n).rand_weighted(weights)
  ```

- **Events as resources.** As with the spaces: an Event resource for each event, with its name, its weight and a `happen(n)` method, listed in an `@export var events: Array[Event]` on the park. New events are then new .tres files and scripts. (not run)

- **A swap that fades.** In place of sliding across the grass, each guest fades out, moves, and fades in on its new space. (API checked)

  ```gdscript
  var fade := create_tween()
  fade.tween_property(guest, "modulate:a", 0.0, 0.2)
  fade.tween_callback(func() -> void: guest.position = to)
  fade.tween_property(guest, "modulate:a", 1.0, 0.2)
  ```

- **Show the event before it happens.** A card that turns over, or a wheel that spins and stops, as the die does: an AnimationPlayer plays it, and `await animation_finished` waits for it. The event is drawn before the card turns, so it stays the seed's. (not run)

## Showing what happened

- **The banner types itself out.** A Label's `visible_ratio` shows part of its text; tweening it from 0 to 1 types the message out. (API checked)

  ```gdscript
  _turn_who.visible_ratio = 0.0
  create_tween().tween_property(_turn_who, "visible_ratio", 1.0, 0.3)
  ```

- **Coloured news.** A RichTextLabel in place of `Who`, with BBCode on, can colour a gain gold and a loss red. (API checked)

  ```gdscript
  var news := $Top/Screen/Turn/Lines/News as RichTextLabel
  news.bbcode_enabled = true
  news.text = "P1: [color=gold]+3 coins[/color]"
  ```

- **An AnimationPlayer for the trophy's pop.** Keys for the trophy's position and its modulate's alpha, drawn in the Animation panel, in place of the tween; `play(&"pop")` starts it. The timing is then edited by eye rather than in code. (API checked)

  ```gdscript
  ($Trophy/Pop as AnimationPlayer).play(&"pop")
  ```

## Saving the go

- **A list of changes.** The go collects what it will do as Callables, made with `bind()`, and calls them all at its end. That makes the rule plain: nothing reaches the party until the list runs. (API checked)

  ```gdscript
  var changes: Array[Callable] = []
  changes.append(Party.move_to.bind(n, _board.next(from, roll)))
  if trade:
  	changes.append(Party.add_coins.bind(n, -PRICE))
  	changes.append(Party.add_trophies.bind(n, 1))
  for change in changes:
  	change.call()
  ```

- **Save where the go is.** Keep the go's progress in the save too, such as "at the stall", so a party loaded again starts the go from there and not from the roll. Every point a go can stop at must then be one the park can start from. (not run)
