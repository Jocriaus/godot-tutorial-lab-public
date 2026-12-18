# Step 13: Controllers that come and go: other ways

Other ways to build what step 13 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a `MissingController` CanvasLayer in the park, at **Process Mode** Always,
listens to `Input.joy_connection_changed`. When a seated controller goes, it pauses the game,
names the seat and waits. Plugging the controller back in returns the seat; Action on a free
device, or the CPU button, hands the seat over with `Party.hand_over()`. The park hears
`Party.device_changed` and gives the guest its new device.

Controllers are devices 0 to 15. The key sets come after them, from `PlayerInput.KEYBOARD`
(16), so a check for "a controller" is `d >= 0 and d < PlayerInput.KEYBOARD`, not `d >= 0`. A
probe of the start check below with `d >= 0` paused the game for key set A.

Other ways:
- ★ **Let a CPU take over after a while.** A player who has gone to find batteries holds up
  three others. Start a timer when the controller goes; if the seat still waits when it ends,
  a CPU takes it. Pass `true` as the timer's second argument so it runs while the game is
  paused. Trade-off: the player comes back to a CPU in their seat, so show the seconds left
  on the panel. (run: at 0.5 s, the CPU took seat 2 and the game ran again)

  ```gdscript
  # At the end of _on_joy_connection_changed, after _show_first():
  	_give_up_later(n)


  func _give_up_later(n: int) -> void:
  	await get_tree().create_timer(30.0, true).timeout
  	if _missing.has(n):
  		_take(n, PlayerInput.NOBODY)
  ```
- ★ **Check who is still there when the park opens.** `Input.get_connected_joypads()` lists
  the controllers connected now. A controller pulled out between the join screen and the park
  sends its signal before the park exists, so the panel never hears it. Calling this from the
  panel's `_ready()` catches it. Trade-off: one more loop, for a short window. Leave it out of a
  headless test run, which has no controllers. (run: with controller 1 seated and no
  controllers connected, the panel named Player 2 and left key set A alone)

  ```gdscript
  func check_at_start() -> void:
  	var connected := Input.get_connected_joypads()
  	for n in Party.SEATS:
  		var d := Party.device(n)
  		if d >= 0 and d < PlayerInput.KEYBOARD and not connected.has(d):
  			Input.joy_connection_changed.emit(d, false)
  ```
- **Don't pause: let a CPU play at once.** The party never stops: an unplugged seat goes
  straight to a CPU, and the controller gets it back when it returns. Trade-off: no panel and
  no waiting, but the player may lose a minigame to their own CPU while they plug in again.
  (API checked)

  ```gdscript
  func _on_joy_connection_changed(player_device: int, connected: bool) -> void:
  	if connected:
  		for n in _lost:
  			if _lost[n] == player_device:
  				_lost.erase(n)
  				Party.hand_over(n, player_device)
  				return
  		return
  	var n := Party.seat_of(player_device)
  	if n != -1:
  		_lost[n] = player_device
  		Party.hand_over(n, PlayerInput.NOBODY)
  ```
- **Know the controller by its model, not its number.** Godot gives a controller the lowest
  free number when it is plugged in. If two go and come back the other way round, each gets
  the other's number, and the lesson gives each the other's seat. `Input.get_joy_guid()` names
  the model. Read it at the join screen, while the controller is there: once it has gone,
  there is nothing left to ask about it. Trade-off: two controllers of the same model share a
  GUID, so this only tells different models apart. (API checked; not run with real
  controllers)

  ```gdscript
  # When the party starts, for each seat n:
  	var d := Party.device(n)
  	if d >= 0 and d < PlayerInput.KEYBOARD:
  		_guids[n] = Input.get_joy_guid(d)

  # When a controller is plugged in:
  	for n in _lost:
  		if _guids.get(n, "") == Input.get_joy_guid(player_device):
  			_take(n, player_device)
  			return
  ```
- **Name the controller.** `Input.get_joy_name()` gives the name the system reports, such as a
  model name. Keep it at join time, as with the GUID, and the panel can say which controller
  to look for. Trade-off: names are long and differ between systems; "Pad 1" fits the panel.
  (API checked)

  ```gdscript
  	_message.text = "Player %d: %s" % [n + 1, _names.get(n, PlayerInput.name_of(_lost[n]))]
  ```
- **Rumble the controller that takes the seat.** A short buzz tells the player which
  controller now plays seat 2. Trade-off: not every controller can rumble, and on those it does
  nothing. (API checked; the lesson's pads are untested)

  ```gdscript
  	if player_device >= 0 and player_device < PlayerInput.KEYBOARD:
  		Input.start_joy_vibration(player_device, 0.4, 0.6, 0.25)
  ```
- **One panel for the whole game, as an autoload.** Register `missing_controller.tscn` in
  **Project Settings > Globals > Autoload** (an autoload can be a scene). It then watches the
  board and every minigame, with no instance in each scene. Trade-off: it also runs on the title
  and the join screen, where no party is on, so it needs a way to know when to listen, such as a
  `Party` flag set by `start()`. (not run)
- **Open the pause menu instead.** The shell's pause menu could show the message. Trade-off: one
  scene fewer, but its Resume would set the game running with nobody in the seat. (not run)
