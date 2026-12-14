# Step 37: Playing together: other ways

Other ways to build what step 37 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a hero out of hearts lies in Down. While two play, the Down state watches the
partner: on their feet, within 1.2 m, pressing interact, they help the fallen hero up, into a
new Rise state that plays the fall backwards (`AnimatedSprite3D.play()` with a speed of -1),
plays `sfx_revive`, gives back one heart and keeps hits off until it ends. A cleared room gets
a fallen hero up too. The run is lost when every hero is down; alone, at once, as before.
Foes skip a hero who is down when they look for the nearest, a pickup ignores them, coins and
keys were always one count in Game, and foes in a room entered while two play take half as
many hits again, rounded up. In the lesson's tests, Player 2's own interact and Player 1's
from 4 m did nothing, Player 1's from 1 m got them up with 2 half hearts; foes of 2 and 3
health came in at 3 and 5 for two. Without Rise in Down's **Goes To**, the Machine refused:
"Hero2 Machine: Down may not go to Rise".

Other ways:

**Getting a partner up**
- ★ **Hold to help.** The partner holds interact beside the fallen hero for a second and a
  half, and letting go starts the count again. Trade-off: a moment of danger, with foes
  about, that a tap skips; a ring filling round the fallen hero would show how long is left.
  (API checked)

  ```gdscript
  # hero_states/down.gd, another way: the partner holds interact beside the
  # fallen hero for a second and a half; letting go starts the count again.
  extends HeroState

  const REACH := 1.2
  const HOLD := 1.5

  var _held := 0.0


  func enter(_previous: StringName) -> void:
  	_held = 0.0
  	hero.stop()
  	hero.show_action("down")


  func physics_update(delta: float) -> void:
  	var partner := hero.partner
  	var helping := partner != null and not partner.is_down() \
  			and hero.global_position.distance_to(partner.global_position) <= REACH \
  			and partner.input.get_action_strength(&"interact") > 0.5
  	_held = _held + delta if helping else 0.0
  	if _held >= HOLD:
  		hero.revive()
  ```
- **A Reach on the hero.** Give the hero an Area3D with step 25's Reach script, on only
  while they lie down, as chests and locked doors have. Trade-off: one more node, and the
  area finds the fallen hero's own body too, which must be skipped; the lesson's distance
  check needs neither. (not run)
- **A time to bleed out.** A hero down for 15 s stays down until the room is cleared.
  Trade-off: urgency, and harsher. (not run)
- **Help costs a heart.** The helper gives one of their own half hearts. Trade-off: a
  choice for the helper, but two weak heroes instead of one strong. (not run)

**One purse or two**
- **A purse each.** Keep `"coins_2"` and `"keys_2"` as step 35 keeps `"hearts_2"`. Trade-off:
  the players race for coins, a locked door opens only for the one holding a key, and the
  HUD needs a second row of counts. The lesson's shared purse costs nothing: Game already
  keeps one count. (not run)
- **Shared hearts.** One row of hearts for both. Trade-off: simple, but one careless player
  ends the run for two. (not run)

**Whom foes go for**
- ★ **Whoever hit it last.** A foe holds a grudge against the hero who struck it, while they
  stand. Trade-off: a player can draw foes off a fallen partner on purpose; a hit only says
  where it came from, so the nearest hero to that spot is taken as the one who struck.
  (API checked)

  ```gdscript
  # foe.gd, another way: a foe goes for the hero who hit it last, while they
  # are on their feet, and the nearest otherwise. A hit says only where it
  # came from, so the hero nearest that spot is taken as the one who struck.
  extends Foe

  var _grudge: Hero = null


  func target_hero() -> Node3D:
  	if _grudge != null and not _grudge.is_down():
  		return _grudge
  	return nearest_hero()


  func _note_who_hit(from: Vector3) -> void:
  	var best := INF
  	for hero: Hero in get_tree().get_nodes_in_group(&"heroes"):
  		var gap := hero.global_position.distance_to(from)
  		if gap < best:
  			best = gap
  			_grudge = hero
  ```
- **Spread them out.** Each foe picks the hero fewer foes are already after. Trade-off: fairer
  for two, but a count per hero to keep. (not run)

**Harder for two**
- ★ **More foes, not tougher ones.** Roll the room's table twice while two play. The second
  roll comes after the first from the same generator, so one player's rooms stay exactly
  as they were. Trade-off: crowded rooms, and only as many foes as the room has spawn
  points. (API checked)

  ```gdscript
  # dungeon.gd, another way: two players meet more foes, not tougher ones. The
  # table is rolled twice, and the foes fill the room's spawn points as far as
  # they go.
  extends Node3D

  var _hero_2: Hero = null


  func _fill(room: Room, at: Vector2i) -> void:
  	var rng := Game.rng_for(Game.floor_number(), "enemies %d,%d" % [at.x, at.y])
  	var spots := room.spawn_points()
  	var foes := Game.foe_table(Game.floor_number()).roll(rng)
  	if _hero_2 != null:
  		foes.append_array(Game.foe_table(Game.floor_number()).roll(rng))
  	for i in mini(foes.size(), spots.size()):
  		var foe := foes[i].instantiate() as Foe
  		foe.position = spots[i]
  		room.add_child(foe)
  ```
- **Harder hits.** Foes take half a heart more from each hero. Trade-off: hearts run out
  fast, and reviving matters more. (not run)
- **A tougher Warden.** Scale its health too, with its phases as fractions of the most
  (two thirds and one third) instead of 16 and 8. Trade-off: the boss bar and the phases'
  code change; the lesson leaves the Warden as it is. (not run)
- **Toughen on joining.** Raise the health of the foes already in the room when Player 2
  joins. Trade-off: a fight changes halfway; the lesson toughens only the next room's.
  (not run)
