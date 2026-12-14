# Step 43: Run the tests: other ways

Other ways to build what step 43 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: you copy `starter/tests` in. `run_tests.tscn` starts a second, headless Godot
with `--fixed-fps 60` on `tests/run_tests.gd` through `OS.create_process()` and shows the
lines of its report file as they come. Each test is a function `test_sNN_...` that returns
`""` for a pass or a message, and reaches the game only by scene paths, node names and
calls by name. The longest, `test_s28_a_bot_plays_a_seeded_run`, plays seed MOSS from the
first room to the Warden: it finds its way through the plan's doors, stands each hero at
a door's Entry and holds the direction out. While it was being written it found a real
bug: a hero who came into a room with an open door straight ahead went on through it at
once, because the new room's Exit still reported them on its first physics frame. Step 24
now ignores a crossing that soon.

Other ways:

**Running them**
- ★ **From a terminal**, as the screen does underneath: `godot --headless --fixed-fps 60
  --path <project> --script res://tests/run_tests.gd`. On the finished project it printed
  each line, then `219 passed, 0 failed, 0 pending`, and ended with exit code 0, in about
  45 seconds. `-- --up-to=NN` tests a project as it stood after step NN, as
  `tools/check_projects.sh` does for each `solutions/step-NN` copy; on the finished project
  it fails the tests a later step replaced (`--up-to=3` ended with exit code 1, since
  step 7 made the title the first scene). (run)
- **Read the output through a pipe.** `OS.execute_with_pipe(path, arguments, false)` hands
  back the second Godot's printed lines as a FileAccess, so no report file is needed. Run
  against the lesson's tests, it read all 219 PASS lines and the last line as they came.
  Two things the probes found: a second Godot whose output nobody read stopped after its
  first line (still running, nothing more printed, six seconds later), so read the pipe
  every frame; and once the second Godot has gone, `get_length()` is an error, so stop at
  the last line. Trade-off: more code than reading a file, and the file stays behind to
  read later. (run)

  ```gdscript
  extends Node
  ## Starts the tests in a second Godot and reads what it prints, line by
  ## line, through a pipe instead of a report file. Read the pipe every frame:
  ## a second Godot whose output nobody read stopped after its first line.

  var _pipe: FileAccess
  var _pid := -1


  func _ready() -> void:
  	var args := PackedStringArray(["--headless", "--fixed-fps", "60", "--path",
  			ProjectSettings.globalize_path("res://"), "--script", "res://tests/run_tests.gd"])
  	var started := OS.execute_with_pipe(OS.get_executable_path(), args, false)
  	if started.is_empty():
  		push_error("couldn't start the tests")
  		return
  	_pipe = started["stdio"]
  	_pid = started["pid"]


  func _process(_delta: float) -> void:
  	if _pipe == null:
  		return
  	# Once the second Godot has gone, its end of the pipe is closed, and
  	# asking how much is waiting is an error.
  	if not OS.is_process_running(_pid):
  		print("the tests stopped before their last line")
  		_pipe = null
  		return
  	while _pipe.get_length() > 0:
  		var line := _pipe.get_line()
  		if line.begins_with("PASS") or line.begins_with("FAIL"):
  			print(line)
  		elif line.contains(" passed, "):
  			print(line)
  			_pipe = null
  			return
  ```
- **`OS.execute()`**, which waits for the second Godot and returns its whole output at the
  end. Trade-off: the window freezes for the whole run. (API checked)
- **On every push, in CI.** A CI service such as GitHub Actions can download Godot and run
  the same command on every change: first `godot --headless --path . --import`, so a fresh
  checkout has its `.import` files (`tools/check_projects.sh` does this), then the tests,
  and the job fails on exit code 1. Trade-off: a Godot download in every job, and the
  headless driver draws nothing, so tests of pictures need another way. (not run)
- **A test framework.** GUT and gdUnit4 add asserts, setup and teardown for each test, a
  panel in the editor and reports that CI services read. Trade-off: they are addons, which
  this course doesn't use; worth trying in your own projects. (not run)

**Writing them**
- ★ **A thousand floors, not one.** The bot plays one seed. A test that makes a floor plan
  from each of a thousand seeds and checks what every floor must have (seven to nine rooms,
  one door into the stairs room, the lock on that door, the key on the near side of it)
  covers every floor the game can make. It ran in 44 ms, with every floor right; told that
  no floor may have more than eight rooms, it failed at once, on seed 0's nine rooms.
  Trade-off: it checks the plan, not the rooms built from it. It names `FloorPlan`, so it
  belongs in your own tests: the lesson's tests load in every step's copy, before the
  class exists. (run)

  ```gdscript
  extends Node
  ## A test of a thousand floors, not one: every floor any seed makes must
  ## keep the stairs behind one locked door and the key out in front of it.
  ## It names FloorPlan, so it belongs in your own project's tests, made at the
  ## step that adds the key (step 25), not in the lesson's.

  func test_every_floor_can_be_finished() -> Variant:
  	var scenes := PackedStringArray(["a.tscn", "b.tscn", "c.tscn"])
  	for i in 1000:
  		var layout := RandomNumberGenerator.new()
  		layout.seed = i
  		var picks := RandomNumberGenerator.new()
  		picks.seed = i + 1000000
  		var plan := FloorPlan.make(layout, picks, scenes)
  		var stairs: Vector2i = plan.kinds.find_key(FloorPlan.Kind.STAIRS)
  		var key: Vector2i = plan.kinds.find_key(FloorPlan.Kind.KEY)
  		if plan.kinds.size() < 7 or plan.kinds.size() > 9:
  			return "seed %d made %d rooms" % [i, plan.kinds.size()]
  		if plan.door_count(stairs) != 1:
  			return "seed %d: the stairs room has %d doors" % [i, plan.door_count(stairs)]
  		if plan.lock_room + FloorPlan.STEPS[plan.lock_side] != stairs:
  			return "seed %d: the locked door doesn't lead to the stairs" % i
  		# Every room the hero can reach from the start with the door locked.
  		var reached: Dictionary[Vector2i, bool] = {plan.start: true}
  		var queue: Array[Vector2i] = [plan.start]
  		while not queue.is_empty():
  			var at: Vector2i = queue.pop_front()
  			for side in 4:
  				var next := at + FloorPlan.STEPS[side]
  				var locked := at == plan.lock_room and side == plan.lock_side
  				if plan.doors[at] & (1 << side) != 0 and not locked and not reached.has(next):
  					reached[next] = true
  					queue.append(next)
  		if not reached.has(key):
  			return "seed %d: the key is behind the locked door" % i
  		if reached.size() != plan.kinds.size() - 1:
  			return "seed %d: the lock shuts away more than the stairs" % i
  	return ""
  ```
- **`assert()` in the game's own code.** `assert(plan.door_count(stairs) == 1, "the
  stairs room has one door")` at the end of `FloorPlan.make()` stops a run from the editor
  at that line the moment a floor breaks the rule; Godot's documentation says asserts run
  only in debug builds and from the editor, so they cost nothing in a release. Trade-off:
  they catch a bad floor only when one comes up in play; a test looks for one. (API
  checked)
- **Record a run and play it back.** Record which actions are held on each physics frame
  while you play, save the list, and press them again on the same frames. With
  `--fixed-fps 60` and a seed, the same presses give the same run. Trade-off: a recording
  breaks when a room, a foe or a speed changes, and must be made again; the lesson's bot
  finds its way from the plan, so a new room template doesn't break it. (API checked)

  ```gdscript
  extends Node
  ## Records which actions are held on each physics frame while you play, and
  ## plays a recording back by pressing and releasing them on the same frames.
  ## Run the game with --fixed-fps 60 both times and a seeded run plays the same.

  const ACTIONS: Array[StringName] = [&"move_up", &"move_down", &"move_left",
  		&"move_right", &"attack", &"dodge", &"interact"]

  ## Each change as [frames since the start, action, pressed].
  var recording: Array[Array] = []
  var _held: Dictionary[StringName, bool] = {}
  var _start := 0
  var _playing := false
  var _next := 0


  func record() -> void:
  	recording.clear()
  	_held.clear()
  	_start = Engine.get_physics_frames()
  	_playing = false


  func play() -> void:
  	_start = Engine.get_physics_frames()
  	_next = 0
  	_playing = true


  func _physics_process(_delta: float) -> void:
  	var frame := Engine.get_physics_frames() - _start
  	if _playing:
  		while _next < recording.size() and recording[_next][0] <= frame:
  			var change: Array = recording[_next]
  			if change[2]:
  				Input.action_press(change[1])
  			else:
  				Input.action_release(change[1])
  			_next += 1
  		return
  	for action in ACTIONS:
  		var down := Input.is_action_pressed(action)
  		if down != _held.get(action, false):
  			_held[action] = down
  			recording.append([frame, action, down])
  ```
- **Compare the screen with a picture.** Save the screen when it looks right, and count
  the pixels that differ from it later ("golden image" tests): a changed shader or a
  missing sprite shows at once. Trade-off: it needs a window, since `--headless` draws
  nothing, and another graphics card or driver can shift a few pixels, hence the
  tolerance. (API checked)

  ```gdscript
  extends Node
  ## Compares the screen with a picture saved when it looked right: the count
  ## of pixels that differ by more than `tolerance` in any channel.

  func pixels_changed(expected_path: String, tolerance: float = 0.02) -> int:
  	var now := get_viewport().get_texture().get_image()
  	var expected := Image.load_from_file(expected_path)
  	if expected == null or expected.get_size() != now.get_size():
  		return -1
  	now.convert(expected.get_format())
  	var changed := 0
  	for y in now.get_height():
  		for x in now.get_width():
  			var a := now.get_pixel(x, y)
  			var b := expected.get_pixel(x, y)
  			if absf(a.r - b.r) > tolerance or absf(a.g - b.g) > tolerance \
  					or absf(a.b - b.b) > tolerance:
  				changed += 1
  	return changed
  ```
- **A bot that walks the whole way.** The lesson's bot stands each hero at a door's Entry
  and holds one direction. A bot that asks the navigation map for a path
  (`NavigationServer3D.map_get_path()`) and presses the actions towards each point in turn
  plays more like a player, and would find a spot where a hero gets stuck on a pillar.
  Trade-off: slower, and a stuck bot needs a time limit and a message that says where.
  (not run)
- **Random presses.** Press random actions through a seeded run for a few minutes and
  fail on any error in the log: a "monkey test". It finds crashes nobody thought to test
  for. Trade-off: take the presses from a seeded generator as well, or a failure can't be
  made to happen again. (not run)
