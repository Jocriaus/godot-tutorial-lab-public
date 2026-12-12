# Step 30: Sprint and Keen Eye: other ways

Other ways to build what step 30 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: each ability is two `Cooldown`s (`lasting` and its cooldown); Sprint multiplies the
speed while `lasting` runs; Keen Eye shows the Glow of every `keen` group node within 128 px once, when
it starts.

Other ways:
- ★ **Abilities as Resources** ([P4](../OTHER_WAYS.md)). The farmer, the HUD and the prompts read one list; a third
  ability is one `.tres` and its action. Trade-off: one more class while there are two. (API checked)

  ```gdscript
  class_name AbilityData
  extends Resource
  @export var id: StringName
  @export var action: StringName
  @export var lasts := 1.5
  @export var cooldown := 6.0
  @export var icon: Texture2D
  @export var sound: AudioStream
  ```
- **The simplest sprint: an await.** Double the speed, wait 1.5 s on a pausable timer, set it back.
  Trade-off: nothing to show on the HUD, save or cut short, and a second ability needs its own copy.
  (API checked)

  ```gdscript
  func sprint() -> void:
  	if not cooldowns["sprint"].is_ready():
  		return
  	cooldowns["sprint"].start()
  	speed_factor = 2.0
  	await get_tree().create_timer(1.5, false).timeout
  	speed_factor = 1.0
  ```
- ★ **An Area2D for Keen Eye's range.** A KeenArea on the farmer (CircleShape2D, radius 128) with a
  new `keen` physics layer in its Mask; `area_entered` and `area_exited` then light things the farmer
  walks up to during the 8 s, not only those in range at the start. Trade-off: each Reach has
  Collision Layer 0 now (it only looks for the farmer), so it must go on the new layer; overlaps
  update a physics frame late. (API checked)

  ```gdscript
  func _keen_targets() -> Array[Node2D]:
  	var found: Array[Node2D] = []
  	for area in ($KeenArea as Area2D).get_overlapping_areas():
  		var thing := area.get_parent() as Node2D
  		if thing != null and thing.is_in_group(&"keen"):
  			found.append(thing)
  	return found
  ```
- **`call_group()`, and each thing lights itself.** The forage and the chest each get `set_keen()`,
  so the farm needs no `get_node("Glow")` and a new kind of find decides its own look. Trade-off: a
  misspelt method name is skipped without a word (probe: a group member without the method gave no
  error). (run: the near one lit, the far one not)

  ```gdscript
  # forage.gd and chest.gd:
  func set_keen(on: bool, from: Vector2, reach: float) -> void:
  	($Glow as AnimatedSprite2D).visible = on and global_position.distance_to(from) <= reach

  # farm.gd, in place of the loop:
  	get_tree().call_group(&"keen", &"set_keen", on, _farmer.global_position, KEEN_RANGE)
  ```
- **The group joined in code.** `add_to_group(&"keen")` in `forage.gd`'s `_ready()`, as `chest.gd`
  already calls `remove_from_group()`. The step's likely error (group set on the Sprite, or not at
  all) can't happen; trade-off: the Node dock no longer shows the group in the scene. (API checked)
- **A one-off physics query.** `get_world_2d().direct_space_state.intersect_shape()` with a
  `PhysicsShapeQueryParameters2D` holding a 128 px CircleShape2D, run once in `_on_ability_started()`:
  no extra node. Trade-off: needs the same layer as the Area2D, and returns at most 32 hits unless
  `max_results` is raised. (API checked)
