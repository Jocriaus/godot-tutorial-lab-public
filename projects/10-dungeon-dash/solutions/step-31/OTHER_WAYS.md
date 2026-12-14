# Step 31: Audio buses: other ways

Other ways to build what step 31 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: three more buses in the Audio panel. UI and Dungeon send to SFX, so the
options' SFX slider still covers them, and Roar sends to Dungeon. The Dungeon bus has a
Reverb, so the dungeon's sounds ring in its stone rooms and the menus' sounds, on UI, stay
dry. The Music bus has a Compressor whose Sidechain is Roar: it turns the music down while
the Warden's roar plays, and lets it back up after. The Warden gets a Roar player on the
Roar bus.

Other ways:

**Ducking the music**
- ★ **A tween on the bus's volume.** Turn the Music bus down in code when the boss wakes,
  and back up after. In a probe the bus went from -1.9 dB to -13.9 dB and back to -1.9 dB.
  Trade-off: you choose the depth and the timing exactly, with no effect to tune, but the
  code must know how long the roar is, and the options' Music slider sets the same volume:
  a slider moved during a duck is overwritten when the tween ends. (run)

  ```gdscript
  # dungeon.gd, another way: duck the music in code when the boss wakes.
  func _duck_music(seconds: float) -> void:
  	var bus := AudioServer.get_bus_index(&"Music")
  	var was := AudioServer.get_bus_volume_db(bus)
  	var set_volume := func(db: float) -> void: AudioServer.set_bus_volume_db(bus, db)
  	var tween := create_tween()
  	tween.tween_method(set_volume, was, was - 12.0, 0.05)
  	tween.tween_interval(seconds)
  	tween.tween_method(set_volume, was - 12.0, was, 0.3)
  ```
- **A compressor with no sidechain doesn't duck.** It listens to the music itself and
  squashes its loud parts all the time. In a probe, a steady tone on the Music bus came out
  at -31.7 dB alone and -31.8 dB under the roar: no duck at all. With the Sidechain set to
  Roar, the dungeon's music fell from -9.6 dB to -21.1 dB under the roar. (run)
- **Duck under every sound.** Set the Sidechain to Dungeon and the music dips under each
  hit and step. Trade-off: fights read clearly, but the music pumps the whole time. (not run)
- **Two tunes that cross-fade.** AudioStreamInteractive (step 27's other ways) can move to a
  quiet clip for the roar instead of ducking the loud one. (not run)

**Reverb**
- **A room for each floor.** Change the Reverb's settings as the floor changes, or for the
  arena. Trade-off: each floor sounds its size, but the effect is shared by the whole game,
  so set it back when leaving. (API checked)

  ```gdscript
  # dungeon.gd, another way: a bigger room for the last floor's arena.
  func _set_echo(big: bool) -> void:
  	var bus := AudioServer.get_bus_index(&"Dungeon")
  	var reverb := AudioServer.get_bus_effect(bus, 0) as AudioEffectReverb
  	reverb.room_size = 0.9 if big else 0.5
  	reverb.wet = 0.35 if big else 0.2
  ```
- **A real send.** A Godot bus sends to one bus only, so the lesson puts the reverb on the
  bus itself, mixed by its Wet and Dry. For a wet copy beside the dry sound, play each sound
  on two players, one on a Reverb-only bus (Dry 0, Wet 1). Trade-off: the wet level can
  change per sound, at twice the players. (not run)
- **Reverb by place.** With AudioStreamPlayer3D sounds, an Area3D with **Reverb Bus** on
  sends what plays inside it to a reverb bus by itself. The game's players are plain
  AudioStreamPlayers, so this means changing them all. (not run)

**The buses**
- **Buses made in code.** `AudioServer` can add and wire buses when the game starts, as
  the Audio panel does. Trade-off: no layout file to keep, but the Audio panel no longer
  shows what the game uses, and a player's Bus list in the Inspector doesn't offer them.
  (API checked)

  ```gdscript
  # A bus made in code, as the Audio panel's Add Bus does.
  func _add_roar_bus() -> void:
  	AudioServer.add_bus()
  	var bus := AudioServer.bus_count - 1
  	AudioServer.set_bus_name(bus, &"Roar")
  	AudioServer.set_bus_send(bus, &"Dungeon")
  ```
- **A UI slider.** UI could send to Master, with a fourth slider in the options (add it to
  `Settings.BUSES`). Trade-off: menu sounds get their own volume, but one more slider to
  explain. (not run)
- **Testing sound without speakers.** Godot's headless Dummy driver still mixes, so a test
  can read `AudioServer.get_bus_peak_volume_left_db()`. It mixes in real time whatever the
  frame rate: in a probe at `--fixed-fps 60` the Music bus read -200 dB (silence) for the
  first 20 frames, so the lesson's test waits by the clock, not by frames. (run)
