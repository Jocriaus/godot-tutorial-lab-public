# Step 19: Waves, the win and the best wave: other ways

Other ways to build what step 19 of [03 Dodge Arena](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: WaveData with two parallel arrays (kinds and marker names), a `_standing` counter, Timer
nodes for the waits, a save on every clear.

Other ways:
- ★ **One sub-resource per spawn** instead of two parallel arrays: each turret stays beside its marker
  in the Inspector, and a missing marker can't shift the rest. Trade-off: one more script and more
  clicks per entry. (API checked)

  ```gdscript
  # spawn_data.gd: one turret and the marker it rises at, kept together.
  class_name SpawnData
  extends Resource

  @export var turret: TurretData
  @export var marker: StringName
  ```
  WaveData then holds `@export var spawns: Array[SpawnData] = []`.
- **A typed Dictionary export** (4.4+), marker to kind. Trade-off: one turret per marker (true in every
  wave here). (API checked)

  ```gdscript
  # wave_data.gd: marker name to turret kind, one entry per turret.
  @export var turrets_at: Dictionary[StringName, TurretData] = {}
  ```
- ★ **The wave as one Tween with 4.7's `tween_await`:** rings, a wait, the turrets, then wait for a
  signal, read top to bottom; the Tween is bound to the arena, so it pauses and dies with it, unlike an
  `await` on a tree timer ([P1](../OTHER_WAYS.md)). Trade-off: `NextWaveTimer` and `SpawnTimer` go, but the clear must
  emit a signal. (API checked)

  ```gdscript
  # arena.gd: a wave as one Tween: rings, a second's wait, turrets, then the clear.
  signal wave_cleared

  func _play_wave() -> void:
  	var tween := create_tween()
  	tween.tween_callback(_show_rings)
  	tween.tween_interval(1.0)
  	tween.tween_callback(_raise_turrets)
  	tween.tween_await(wave_cleared)
  	tween.tween_callback(_clear_wave)
  ```
- **A `for` loop of `await`s** (`for wave in waves: await _play(wave)`) reads like the design too.
  Trade-off: hard to cancel on Retry, and waits must use `create_timer(t, false)` to respect the pause.
- **Count with a group** (`get_tree().get_nodes_in_group(&"turrets")`) instead of `_standing`.
  Trade-off: wrecks stay in the tree, so they must leave the group when destroyed. (API checked)
