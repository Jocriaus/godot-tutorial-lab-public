# Step 10: The join screen: other ways

Other ways to build what step 10 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: each device presses its own Action to take the first open seat and its Pause to
leave; the first seat a person holds is the host's, whose Action starts the party; `Party` keeps
one device per seat, not saved, and the park makes a guest per seat at a Marker2D.

Other ways:
- ★ **A pop when a seat fills, with 4.7's offset transform.** A container sets its children's
  size, position and scale whenever it sorts them, so a tween on a card's **Scale** snaps back
  to 1. Godot 4.7's **Offset Transform** group (on every Control) is applied after the layout,
  so the container leaves it alone. Put this in `SeatCard.show_seat()` when the seat has just
  been taken. (run: after a sort, `scale` was back to 1 and `offset_transform_scale` still 1.2)

  ```gdscript
  offset_transform_enabled = true
  offset_transform_pivot_ratio = Vector2(0.5, 0.5)
  offset_transform_scale = Vector2(1.15, 1.15)
  create_tween().tween_property(self, "offset_transform_scale", Vector2.ONE, 0.15)
  ```
- ★ **Everyone readies up.** Instead of the host starting, each seated person presses Action
  again to be ready, and the party starts when every person is. Trade-off: one slow player
  holds everyone up, and a seat that leaves must lose its mark. (API checked)

  ```gdscript
  var _set: Array[bool] = [false, false, false, false]

  func _on_action(device: int) -> void:
  	var seat := Party.seat_of(device)
  	if seat == -1:
  		Party.join(device)
  		return
  	_set[seat] = true
  	for n in Party.SEATS:
  		if Party.device(n) != PlayerInput.NOBODY and not _set[n]:
  			return
  	start()
  ```
- **Any button joins.** Classic console party games often take any button: the join test
  becomes "a controller button went down". Trade-off: Start and Back join too, so neither can
  mean anything else on this screen, and the keyboard still needs a key of its own. (API checked)

  ```gdscript
  func _unhandled_input(event: InputEvent) -> void:
  	if event is InputEventJoypadButton and event.pressed and Party.seat_of(event.device) == -1:
  		Party.join(event.device)
  ```
- **A controller's Back leaves too.** Controllers have a Back button the menus already use
  (`ui_cancel`, B on an Xbox pad); the keyboard's key sets have no third key to spare, so the
  lesson leaves with Pause on every device. (API checked)

  ```gdscript
  if event is InputEventJoypadButton and event.is_action_pressed(&"ui_cancel"):
  	var seat := Party.seat_of(event.device)
  	if seat != -1:
  		Party.leave(seat)
  ```
- **A seat for each controller.** Controller 1 always sits in seat 1, controller 2 in seat 2,
  and the key sets take what is left. Trade-off: a player alone on controller 3 is Player 3,
  and two key sets can find their seats taken. (API checked)

  ```gdscript
  func join_fixed(player_device: int) -> int:
  	var n := player_device if player_device >= 0 and player_device < SEATS \
  			else devices.find(PlayerInput.NOBODY)
  	if n == -1 or devices[n] != PlayerInput.NOBODY or seat_of(player_device) != -1:
  		return -1
  	devices[n] = player_device
  	return n
  ```
- **Know a controller again after Continue.** `Input.get_joy_guid(device)` and
  `Input.get_joy_info(device)` describe a controller (its kind, vendor and product), so a saved
  seat could offer itself to the same kind of controller first. Trade-off: two controllers of
  the same model give the same answer, so it can't tell them apart; the lesson asks each person
  to press a button instead. (API checked; with no controller connected the GUID is empty and
  Godot prints an error)
- **Cards that update themselves, by a signal.** `Party` emits `seats_changed` from `join()`
  and `leave()`, and each card connects it to `show_seat`, so `join.gd` needs no
  `_show_seats()`. Trade-off: one more signal to follow when reading the code. (API checked)

  ```gdscript
  # party.gd
  signal seats_changed

  # seat_card.gd, in _ready()
  Party.seats_changed.connect(show_seat)
  ```
- **Cards made in code.** The join screen can make its four cards in `_ready()` from the card
  scene instead of placing them in the editor. Trade-off: the editor shows an empty row.
  (API checked)

  ```gdscript
  const SEAT_CARD := preload("res://scenes/seat_card.tscn")

  func _ready() -> void:
  	for n in Party.SEATS:
  		var card := SEAT_CARD.instantiate() as SeatCard
  		card.seat = n
  		_seats.add_child(card)
  ```
- **Unique names instead of paths.** Right-click `Start` in the Scene dock and choose **Access
  as Unique Name**: the script can then reach it as `%Start` wherever it sits, so moving it into
  `Top` or out again breaks nothing. (API checked)

  ```gdscript
  @onready var _start: Button = %Start
  ```
- **The park's guests placed by hand, hidden when nobody plays.** Four guests in the scene, one
  per seat, could be hidden for open seats instead of made in code. Trade-off: a CPU's guest
  must still be in the park, and four copies to keep the same is more to change by hand than
  one scene made four times. (not run)
