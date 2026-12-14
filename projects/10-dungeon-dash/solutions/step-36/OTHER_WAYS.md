# Step 36: One camera for two: other ways

Other ways to build what step 36 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the camera and the blur each get a `partner`, set by the dungeon's `_pair()`
when Player 2 joins and cleared when they leave. The camera looks at the middle of the two,
still no further than `reach` from the room's middle. The blur focuses on the middle too, and
widens its sharp band by half the gap between the heroes along the way the camera looks, so
the blocks round both stay sharp. Each hero has a `leash` of 8 m: before
`move_and_slide()`, `_keep_near_partner()` keeps only as much of their speed away from their
partner as takes them to 8 m, and all of their speed round the partner or towards them. In the
lesson's tests, heroes at x 5.5 and 7.5 put the camera where one hero at 6.5 does; heroes 4 m
apart along the view gave a sharp band of 4 m; Player 2 walking away stopped 8 m from Player
1, then walked round and back. Called after the move instead of before, the leash did
nothing: Player 2 walked on until a prop stopped them, 8.42 m away.

Other ways:

**What the camera looks at**
- ★ **The middle of a group.** Follow every node in the `heroes` group: no partner to set
  or clear, and three or four players work the same. Trade-off: the camera then depends on
  a group name rather than on what the scene hands it, and a hero lying down (step 37)
  still pulls the middle unless you leave them out. (API checked)

  ```gdscript
  # follow_camera.gd, another way: the middle of every hero in the "heroes"
  # group, however many play, and no partner to set or clear. _aim() starts
  # from this spot.
  extends Camera3D

  @export var centre := Vector3(6.5, 0, 4.5)


  func _middle_of_heroes() -> Vector3:
  	var heroes := get_tree().get_nodes_in_group(&"heroes")
  	if heroes.is_empty():
  		return centre
  	var sum := Vector3.ZERO
  	for hero: Node3D in heroes:
  		sum += hero.global_position
  	return sum / heroes.size()
  ```
- **A middle node.** A plain Node3D, kept between the heroes by a few lines of script, is
  the camera's and the blur's Target, so neither of their scripts changes. Trade-off: one
  more node, and it must move before the camera does each frame (a lower
  `process_priority`), or the camera follows last frame's middle. (API checked)

  ```gdscript
  # middle.gd, another way: a Node3D the dungeon keeps between the heroes. The
  # camera's and the blur's Target is this node, so neither script changes.
  extends Node3D

  ## The heroes to stand between; the dungeon fills it in.
  var heroes: Array[Node3D] = []


  func _ready() -> void:
  	# Before the camera's _process(), so it follows this frame's spot.
  	process_priority = -1


  func _process(_delta: float) -> void:
  	if heroes.is_empty():
  		return
  	var sum := Vector3.ZERO
  	for hero in heroes:
  		sum += hero.global_position
  	global_position = sum / heroes.size()
  ```
- **Lean toward one hero.** Weight the middle, say 0.6 to Player 1 and 0.4 to Player 2, or
  toward whichever hero is fighting. Trade-off: one player sees more of the room ahead;
  the even middle is fairer. (not run)

**When the heroes spread out**
- ★ **Zoom out to fit (a 2D game).** A Camera2D can frame every hero by zooming out as they
  spread, and needs no leash. Trade-off: the pixels shrink when it zooms out, which this
  course's pixel-perfect look avoids; this game's camera keeps its 20° view (the HD-2D
  brief), and every room fits the screen anyway. (API checked)

  ```gdscript
  # A 2D game's camera, another way to frame two: it zooms out as the heroes
  # spread, so it never needs a leash, and never zooms in past 1.
  extends Camera2D

  ## Room to spare round the heroes, in pixels of the world.
  @export var margin := Vector2(48, 32)


  func _process(_delta: float) -> void:
  	var heroes := get_tree().get_nodes_in_group(&"heroes")
  	if heroes.is_empty():
  		return
  	var box := Rect2((heroes[0] as Node2D).global_position, Vector2.ZERO)
  	for hero: Node2D in heroes:
  		box = box.expand(hero.global_position)
  	box = box.grow_individual(margin.x, margin.y, margin.x, margin.y)
  	global_position = box.get_center()
  	var view := get_viewport_rect().size
  	var fit := minf(view.x / box.size.x, view.y / box.size.y)
  	zoom = Vector2.ONE * minf(fit, 1.0)
  ```
- **Split the screen.** Two SubViewports in SubViewportContainers, each with its own
  Camera3D on one hero, draw the same world: a SubViewport inside the scene uses its
  parent's World3D unless you give it its own (in a probe, `find_world_3d()` gave the
  root's). Trade-off: each player sees half the picture, 160 × 180 here, and the HUD needs
  a copy per half. (not run: the split screen itself)

**The leash**
- ★ **A leash to the screen.** In a world bigger than one screen, hold each hero inside
  the picture instead of within a distance of their partner: `Camera3D.unproject_position()`
  gives the pixel a spot lands on. Trade-off: the leash then follows the camera's size and
  angle, which is what a scrolling game needs; here every room already fits the screen.
  (API checked)

  ```gdscript
  # hero.gd, another way: a leash to the screen, for a world bigger than one
  # screen. A step that would take the hero out of the picture is not taken.
  extends CharacterBody3D

  ## Pixels of the picture to keep clear round its edge.
  @export var margin := 16.0


  func _physics_process(delta: float) -> void:
  	var camera := get_viewport().get_camera_3d()
  	var next := global_position + velocity * delta
  	if camera != null and not _on_screen(camera, next):
  		velocity = Vector3(0.0, velocity.y, 0.0)
  	move_and_slide()


  func _on_screen(camera: Camera3D, spot: Vector3) -> bool:
  	if camera.is_position_behind(spot):
  		return false
  	var pixel := camera.unproject_position(spot)
  	var view := camera.get_viewport().get_visible_rect().grow(-margin)
  	return view.has_point(pixel)
  ```
- **A rubber band.** Instead of holding the hero back, drag the partner after them with
  `move_and_collide()`, which moves the partner as far as the walls let. Trade-off: one
  player can haul the other across the room, out of a fight; the lesson's leash makes
  the one who wants to go wait. (API checked)

  ```gdscript
  # hero.gd, another way: a rubber band. A hero past the leash is not held;
  # their partner is dragged after them, as far as the walls let. Call it just
  # after move_and_slide().
  extends CharacterBody3D

  @export var leash := 8.0

  var partner: CharacterBody3D = null


  func _pull_partner() -> void:
  	if partner == null:
  		return
  	var gap := global_position - partner.global_position
  	gap.y = 0.0
  	var over := gap.length() - leash
  	if over > 0.0:
  		partner.move_and_collide(gap.normalized() * over)
  ```
- **Warp the straggler.** No leash at all: a hero too far behind is put back beside the
  other, as the dungeon already does at every door. Trade-off: no player is ever held,
  but a hero vanishing from a fight is a surprise. (API checked)

  ```gdscript
  # dungeon.gd, another way: no leash. A straggler more than 10 m from Player
  # 1 comes back beside them at once.
  extends Node3D

  const TOO_FAR := 10.0

  var _hero_2: Hero = null

  @onready var _hero: Hero = $Hero


  func _physics_process(_delta: float) -> void:
  	if _hero_2 != null and _hero_2.position.distance_to(_hero.position) > TOO_FAR:
  		_hero_2.place(_hero.position + _hero.heading() * 0.6, _hero.heading())
  ```
- **Snap back after the move.** After `move_and_slide()`, put a hero past the leash back on
  it. Trade-off: shorter, but setting the position skips the collision checks, so a hero
  can be put into a wall, and they stutter at the leash. Taking the speed off before the
  move lets `move_and_slide()` handle the walls. (not run)
- **A physics joint.** Joints such as Generic6DOFJoint3D tie physics bodies together, but a
  CharacterBody3D is moved by its own script, not by the physics engine, so a joint doesn't
  hold it. In a probe with Jolt, a joint with every axis locked let a CharacterBody3D
  walk 3 m in a second with `move_and_slide()`, and held a RigidBody3D pushed the same way
  at 0. Use one for a RigidBody3D chain or rope. (run)
- **Doors that wait.** Keep a long leash or none, and make a door's exit take the heroes
  through only when both stand near it, with a toast "Waiting for Player 2". Trade-off:
  the heroes can split up inside a room, and the rule is in the doors, not the heroes.
  (not run)

**The blur**
- **Two foci.** Give the shader a second focus, and measure each pixel from the nearer of
  the two: each hero keeps a sharp band of their own, and the floor between two heroes far
  apart north and south may blur. Trade-off: the shader changes, and the blur no longer
  says where the camera's attention is. (not run)

  ```glsl
  // depth_blur.gdshader, another way: a second focus, so each hero keeps a
  // sharp band of their own.
  uniform vec3 focus_2 = vec3(0.0);

  // In fragment(), in place of the line that works out `along`:
  	float along = min(abs(dot(world - focus, ahead)), abs(dot(world - focus_2, ahead)));
  ```
