# Step 27: The Warden: other ways

Other ways to build what step 27 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the Warden is a Foe with its own seven states (Idle, Walk, Slam, Stagger, Sweep,
Summon, Fall). Its phase comes from its health (above 16, above 8, the rest), and each phase
takes turns through a list of attacks. Each attack state waits for a time in seconds (LAND_AT,
STRIKE_AT, CALL_AT) before it acts. A slam sends three Shockwaves, Hitboxes that move along the
floor for 0.8 s. The Warden has no Hurt state: a hit flashes it, and does double while it
staggers. It tells the Events bus when it wakes and when it is hurt; the HUD's boss bar and the
dungeon's music listen there. The arena is the last floor's stairs room, built from the plain
base room.

Other ways:

**Choosing the attack**
- ★ **A weighted random pick.** Instead of taking turns, let the slam come most often.
  `RandomNumberGenerator.rand_weighted()` returns the index of a weight, picked in proportion. In
  a probe, weights 3:2:1 over 6000 picks gave 3049, 1923 and 1028. Trade-off: the fight is
  harder to read, and a player can get three sweeps in a row. Take the generator from
  `Game.rng_for(Game.floor_number(), "warden")` to make the same seed give the same order. (run)

  ```gdscript
  ## How often each attack comes, in ATTACKS' order: the slam most.
  const WEIGHTS: Array[float] = [3.0, 2.0, 1.0]

  var _rng := RandomNumberGenerator.new()


  func next_attack() -> StringName:
  	var attacks: Array = ATTACKS[phase() - 1]
  	return attacks[_rng.rand_weighted(PackedFloat32Array(WEIGHTS.slice(0, attacks.size())))]
  ```
- **Pick by distance.** Sweep when the hero is close, slam when they keep away, summon when
  they are far. Trade-off: the Warden seems to think, but a player who learns the rule can
  choose which attack comes. (not run)
- **Phases as resources.** A `BossPhase` resource with `from_health` and `attacks`, and an
  `@export var phases: Array[BossPhase]` on the Warden, so phases can be tuned in the Inspector
  without touching the code. Trade-off: one more file per phase. (API checked)

  ```gdscript
  class_name BossPhase
  extends Resource
  ## From this much health down, the boss takes turns with these attacks.
  @export var from_health := 24
  @export var attacks: Array[StringName] = []
  ```
- **A machine for each phase.** Put a state machine above the attack machine: Phase1, Phase2
  and Phase3, each with its own attack states, and a Rage state between them where the Warden
  roars and can't be hurt. Trade-off: phase changes are clear moments, but there are now two
  machines to keep in step. (not run)

**Timing the attacks**
- ★ **On the frame, not the second.** Act when the picture reaches a frame: connect the
  picture's `frame_changed` signal and slam on the frame where the fists land. The slam's frames
  last 0.15, 0.15, 0.25 and 0.06 s, so frame 3 starts at 0.55 s, which is LAND_AT. Trade-off:
  if the art's timing changes, the hit moves with it, but the code then depends on a frame
  number in the sheet. (API checked)

  ```gdscript
  ## The slam's frame where the fists hit the floor.
  const SLAM_LAND_FRAME := 3

  signal landed


  func _on_frame_changed() -> void:
  	if String(_picture.animation).begins_with("slam") and _picture.frame == SLAM_LAND_FRAME:
  		landed.emit()
  ```
- **An AnimationPlayer with a method track.** Key the picture's `animation` on an AnimationPlayer
  and put `slam()` on a Call Method track at 0.55 s. Trade-off: the timing is set in the
  editor's timeline, beside the frames, but the attack's logic is split between a state script
  and an animation. (not run)

**The shockwave**
- **A ring.** One Area3D whose CylinderShape3D grows 5 m a second, hitting a hero when its edge
  reaches them, the way a shockwave in a platformer spreads. In a probe, a growing cylinder
  reported a box 2 m away once, at a radius of 1.93 m. A cylinder is a disc, so check the
  distance to make it a ring: a hero standing close to the Warden when it lands should not be
  hit. Trade-off: the wave goes all the way round, so the only escape is a dodge roll through
  it. (run)

  ```gdscript
  func _physics_process(delta: float) -> void:
  	_radius += SPEED * delta
  	_cylinder.radius = _radius


  func _on_area_entered(area: Area3D) -> void:
  	var away := area.global_position - global_position
  	away.y = 0.0
  	if away.length() > _radius - WIDTH and area is Hurtbox:
  		(area as Hurtbox).take_hit(damage, global_position)
  ```
  Make the CylinderShape3D Local to Scene, or every ring grows the same shape.
- **A ShapeCast3D.** Cast a box along the floor from the fists each frame, a little farther
  each time, and hurt what it touches. Trade-off: no moving node, but the cast's results have
  to be read and remembered by hand so a hero is hit only once. (not run)
- **Dust with CPUParticles3D.** Add a burst of dust where the fists land, beside the wave's
  picture. CPUParticles3D runs on every renderer. (not run)

**The stagger**
- **A weak point.** Make the Hurtbox hit-able only while it staggers:
  `hurtbox.set_deferred("monitorable", staggered)`, so a hero's hitbox can't find it otherwise.
  Play a "clang" sound for a hit that bounces off, or the player will think their sword is
  broken. Trade-off: a stricter fight, more like a puzzle. (API checked)
- **The doubling in the Hurtbox.** Give Hurtbox a `multiplier` property and let the Stagger
  state set it, so the Warden's `_on_hit` stays the same as every other foe's. (not run)

**The boss bar**
- ★ **A trail.** Put a second, paler meter under the first, and let it drain to the new health
  a moment later, so the player sees how much a hit took. (API checked)

  ```gdscript
  func _on_boss_hurt(health: int, most: int) -> void:
  	_boss_meter.max_value = most
  	_boss_meter.value = health
  	_boss_trail.max_value = most
  	create_tween().tween_property(_boss_trail, "value", float(health), 0.6).set_delay(0.3)
  	if health == 0:
  		_boss_bar.hide()
  ```
- **A ProgressBar and the Theme.** A plain ProgressBar with StyleBoxFlat backgrounds in the
  menu Theme needs no art. Trade-off: it looks like the menus, not like the game. (not run)
- **A signal on the Warden.** The Warden could have its own `health_changed` signal, which the
  dungeon connects to the HUD when it adds the Warden. Trade-off: no autoload, but the dungeon
  has to know about the HUD and the boss, and a second boss needs the same wiring. (not run)

**The arena**
- **A camera of its own.** The Warden is about 5 m tall, so at the follow camera's distance its
  head touches the top of the view. A Camera3D farther back, made current with `make_current()`
  while the Warden is awake, shows all of it. (not run)
- **Music that switches on the beat.** An AudioStreamInteractive holds the floor's song and the
  boss song as clips, with a transition between them. Switch with
  `(_music.get_stream_playback() as AudioStreamPlaybackInteractive).switch_to_clip_by_name(&"boss")`.
  Trade-off: a seamless change at a bar line, but both songs must share a tempo for it to sound
  right. (API checked)
- **A cross-fade.** Two AudioStreamPlayers and a tween on their `volume_db`, so the floor's song
  fades as the boss song rises. Trade-off: smoother than a cut, without the interactive stream's
  set-up. (not run)
- **Summon at the room's spawn points.** `room.spawn_points()` gives places the room was
  built to hold foes. Trade-off: the blobs can never appear inside a wall when the Warden stands
  near one, but they appear away from it, not at its side. (not run)
