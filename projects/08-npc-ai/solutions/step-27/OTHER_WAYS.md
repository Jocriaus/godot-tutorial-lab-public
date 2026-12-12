# Step 27: AI that thinks less often: other ways

Other ways to build what step 27 of [08 NPC AI](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a `Turns` autoload hands out turns from a queue, carrying a fraction of a turn from frame
to frame. A chase asks for a new path only when the target has moved a metre.

Other ways:
- ★ **Frame buckets.** Each villager thinks on the physics frames where the frame count, modulo six,
  matches their own number. There is no queue, no autoload and no join or leave. Trade-off: the rate is
  in frames, not seconds (at 120 physics ticks they think twice as often), and the buckets are even only
  if the numbers are. (run: 40 villagers numbered by `get_index()` gave 7, 6, 6, 7, 7, 7 per frame)

```gdscript
var _bucket := 0

func _ready() -> void:
	_bucket = get_index() % 6

func _physics_process(_delta: float) -> void:
	if Engine.get_physics_frames() % 6 == _bucket:
		think()
```

- **A Timer per villager, started at a random moment.** Beginner version: a Timer with **Wait Time** 0.1,
  started after a random wait shorter than that. Don't pass the random wait to `start()`, which would
  make it the new Wait Time. Trade-off: forty Timer nodes, and the spread is random rather than even.
  (API checked; run: `start(0.03)` on a Timer with Wait Time 0.1 left Wait Time at 0.03)

```gdscript
func _ready() -> void:
	var timer := Timer.new()
	timer.wait_time = THINK_TIME
	timer.process_callback = Timer.TIMER_PROCESS_PHYSICS
	timer.timeout.connect(think)
	add_child(timer)
	await get_tree().create_timer(randf() * THINK_TIME, false, true).timeout
	timer.start()
```

- ★ **Think less off screen.** A VisibleOnScreenNotifier3D on each villager. Off screen, a villager takes
  every third turn only. A schedule read from the clock catches up by itself. Trade-off: not for guards,
  who must see the messenger coming from off screen. Pass the real time since the last think to `tick()`,
  as `Wander`'s rest counts in it. A VisibleOnScreenEnabler3D can switch whole nodes off instead, but only
  for things that needn't keep time. (API checked)
- **Run at them in plain sight.** In Chase, while `seen` isn't null and the sight ray is clear, steer
  straight at the messenger, and ask for a path only once they're out of sight. Trade-off: a chest-high
  ray can pass over the corner of a stall that the guard's body then catches on. (not run)
- **Threads.** **Node > Process > Thread Group: Sub-Thread** on the `Villagers` node runs their
  processing on worker threads, and `WorkerThreadPool.add_group_task()` splits pure maths across cores.
  Trade-off: the scene tree, physics queries and agents aren't safe from those threads
  (`call_deferred_thread_group()`), and 0.2 ms of AI isn't worth it. (API checked)
