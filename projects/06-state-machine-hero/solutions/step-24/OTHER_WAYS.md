# Step 24: The hermit: a state stack: other ways

Other ways to build what step 24 of [06 State Machine Hero](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: `push_state()` and `pop_state()` on the machine with MAX_DEPTH 3; Sit or Wander below,
Notice (which waits for `talk` under the shell's PromptHint), Talk and Flee pushed on top; `Near`
and `Danger` areas; a typed speech bubble.

Other ways:
- ★ **Pause and resume the state below.** It gets `pause()` and `resume()` instead of `exit()` and
  `enter()`, and its time comes back, so a Wander resumes its walk instead of starting over.
  Trade-off: two more virtuals on State. (run: the calls came in the right order)

  ```gdscript
  # state_machine.gd: the state below waits, paused, instead of leaving.
  var _paused_times: Array[float] = []

  func push_state(target: StringName) -> void:
  	if not _may_go(target) or stack.size() + 1 >= MAX_DEPTH or not _states[target].can_enter():
  		return
  	var previous := state.name
  	state.pause()
  	stack.append(state)
  	_paused_times.append(time_in_state)
  	state = _states[target]
  	time_in_state = 0.0
  	state.enter(previous)
  	state_changed.emit(state.name)

  func pop_state() -> void:
  	if stack.is_empty():
  		return
  	var previous := state.name
  	state.exit()
  	state = stack.pop_back()
  	time_in_state = _paused_times.pop_back()
  	state.resume(previous)
  	state_changed.emit(state.name)
  ```
- ★ **Type the bubble with a Tween.** `tween_method()` drives `visible_characters`; no `_process()`.
  Set the label's `visible_characters_behavior` to Chars After Shaping so words don't jump to the
  next line as they are typed (the default shapes only the visible part). (run: `tween_method` from
  0 to 5 passes ints)

  ```gdscript
  # speech_bubble.gd: the letters typed by a Tween, a blip every other one.
  func say(line: String) -> void:
  	_text.text = line
  	_text.visible_characters = 0
  	show()
  	var tween := create_tween()
  	tween.tween_method(_type, 0, line.length(), line.length() / LETTERS_PER_SECOND)

  func _type(letters: int) -> void:
  	if letters > _text.visible_characters and letters % 2 == 0:
  		_blip.play()
  	_text.visible_characters = letters
  ```
- **A priority pick instead of a stack.** Each frame, the first state whose condition holds wins:
  Flee if danger, else Talk if a hero is near, else Wander. Nothing to unwind; trade-off: no memory
  of what was interrupted.
- **Talk as a coroutine.** Say each line, wait, then pop. Trade-off: a thornback arriving
  mid-sentence needs a check after every `await`. (API checked)

  ```gdscript
  # talk.gd as a coroutine: each line typed, left to be read, then the next.
  func talk(lines: PackedStringArray) -> void:
  	for line in lines:
  		bubble.call(&"say", line)
  		while not bubble.call(&"done"):
  			await get_tree().physics_frame
  		await get_tree().create_timer(READ_TIME, false, true).timeout
  	machine.pop_state()
  ```
- **Two machines.** A mood machine (calm, afraid) beside a task machine (sit, wander, talk): each is
  simpler. Trade-off: rules between the two machines to get right.
