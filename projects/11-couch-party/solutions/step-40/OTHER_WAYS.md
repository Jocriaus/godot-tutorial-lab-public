# Step 40: Achievements: other ways

This page lists other ways to build what step 40 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Each item is marked to show how it was checked:
- **(API checked):** every engine name in the snippet exists in Godot 4.7.2, and the snippet parses.
- **(run):** what it does was also measured in a small test script (a probe).
- **(not run):** an editor action, a command line or a sketch.

**The lesson's way:**
- **Eight `.tres` files** in `data/achievements/`, each naming a count and a goal, listed in the shell's `Achievements.LIST`.
- **Counts added where things happen:** `Party.add_coins()` for Coin Hoard, `Minigame.end()` for Ten Rounds and the wins (`won_` and the minigame's id), and the park's `_end_party()` for Party Starter and Couch Champion. Only a person's seat counts.

## How the game tells Achievements

- ★ **An event bus, as game 10.** An `Events` autoload holds a signal, `stat_added`; the game emits it and `Achievements` connects to it in its `_ready()`. The game's scripts then never name `Achievements`, so a game could drop it, or send the same news to a stats screen too, without touching them. Put `Events` before `Achievements` in the autoload list. (API checked)

  ```gdscript
  # events.gd, the Events autoload:
  signal stat_added(stat: StringName, amount: int)

  # achievements.gd, in _ready():
  Events.stat_added.connect(add)

  # minigame.gd, where a person comes first:
  Events.stat_added.emit(StringName("won_" + data.id), 1)
  ```

- **Party's own signal.** `Party` already emits `score_changed(n)` when a seat's coins or trophies change, but not by how much. With a signal that sends the amount too, such as `coins_added(n, amount)`, something else could count the coins, and `Party` would keep only the party's state, with no achievements in it. (not run)

## Achievements that aren't counts

- ★ **A moment.** "End a party with no coins" isn't a count that grows, but it still fits: when the moment happens, add 1 to a count of its own, with a goal of 1. (API checked)

  ```gdscript
  func check_broke(n: int) -> void:
  	if Party.coins(n) == 0 and not Party.is_cpu(n):
  		Achievements.add(&"broke_parties")
  ```

- **Every minigame tried.** Ten Rounds counts every minigame played, so one minigame ten times counts too. To ask for each minigame once, add to the count only the first time each id is played, and keep the ids played, in `records.cfg` for instance. (API checked)

  ```gdscript
  func try_minigame(id: StringName) -> void:
  	if not _tried.has(id):
  		_tried.append(id)
  		Achievements.add(&"minigames_tried")
  ```

- **A condition in the resource.** Give `AchievementData` a method, or an `Expression` string, that checks the game's state, and test every achievement after each change. It is more general, but harder to save and to test than counts. (not run)

## Showing them

- **Halfway there.** A toast at 25, 50 and 75 coins on the way to Coin Hoard tells players the count is going up. (API checked)

  ```gdscript
  for milestone in _milestones:
  	if total >= milestone:
  		_milestones.erase(milestone)
  		Toast.show_message("Coin Hoard: %d of 100" % milestone)
  		return
  ```

- **React to an unlock.** `Achievements.unlocked` sends the achievement, so the game could play its own sound or show the badge on the results too. (API checked)

  ```gdscript
  Achievements.unlocked.connect(func(achievement: AchievementData) -> void:
  	print("Unlocked ", achievement.title))
  ```

- **The platform's own.** Steam, consoles and phones have achievements of their own, through their SDKs. They need the platform's plugin and account, so they are beyond this course; the counts here would be what such a plugin is told. (not run)
