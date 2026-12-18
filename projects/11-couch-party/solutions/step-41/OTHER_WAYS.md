# Step 41: Sounds and music: other ways

This page lists other ways to build what step 41 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Each item is marked to show how it was checked:
- **(API checked):** every engine name in the snippet exists in Godot 4.7.2, and the snippet parses.
- **(run):** what it does was also measured in a small test script (a probe).
- **(not run):** an editor action, a command line or a sketch.

**The lesson's way:**
- **Each seat's own sounds are `AudioStreamPlayer2D` nodes:** the guest's shove, hit and splash, Tower Hop's jump and landing, and Balloon Pump's pump. They pan by where they stand on the screen.
- **2D Panning Strength at 1.0:** a sound at the screen's edge plays 75% from that side. (run)
- **The winner's song:** a `WinnerSong` player, Process Mode Always, started by `WinSound`'s `finished` signal with `CONNECT_ONE_SHOT`.

## Where a sound comes from

- ★ **Pan by seat, not by place.** Give each seat a bus of its own, with an `AudioEffectPanner` towards its corner (P1 and P3 on the left, P2 and P4 on the right), sending to SFX, and set each seat's players' **Bus** to it. Then even sounds with no place, such as the join screen's or the results', come from the seat's side. You can make the buses by hand in the **Audio** panel, where they're saved in the bus layout, or in code: (API checked)

  ```gdscript
  for n in 4:
  	var bus := AudioServer.bus_count
  	AudioServer.add_bus()
  	AudioServer.set_bus_name(bus, "Seat%d" % (n + 1))
  	AudioServer.set_bus_send(bus, &"SFX")
  	var panner := AudioEffectPanner.new()
  	panner.pan = -0.5 if n % 2 == 0 else 0.5
  	AudioServer.add_bus_effect(bus, panner)
  ```

- ★ **One player, moved to the guest.** Most minigames keep one player for a sound any seat can make, such as Fruit Basket's catch or Paint the Plaza's splat. Make it an `AudioStreamPlayer2D`, and move it to the guest each time it plays: (API checked)

  ```gdscript
  func play_at(sound: AudioStreamPlayer2D, n: int) -> void:
  	sound.global_position = guests[n].global_position
  	sound.play()
  ```

  A second `play()` stops the first. To let them overlap, raise **Max Polyphony**: `sound.max_polyphony = 4`. (API checked)

- **Stronger for one sound.** A node's own **Panning Strength** multiplies the project's: at 2 with the project's 1.0, a sound at the screen's edge plays only from that side. (run)
- **A listener of its own.** Without an `AudioListener2D`, the middle of the screen listens. Add one, and call `make_current()`, and sounds pan by where they are from it instead: on the board, beside the guest whose turn it is. (API checked)

  ```gdscript
  var listener := AudioListener2D.new()
  place.add_child(listener)
  listener.make_current()
  ```

## Making the sounds less the same

- **A little pitch each time.** An `AudioStreamRandomizer` as the **Stream** plays its sound a little higher or lower each time, so forty pumps don't sound like one played forty times. Make one in the Inspector (**New AudioStreamRandomizer**, add the WAV, **Random Pitch** 1.1), or in code: (API checked)

  ```gdscript
  var pumps := AudioStreamRandomizer.new()
  pumps.add_stream(-1, load("res://assets/audio/sfx_pump.wav"))
  pumps.random_pitch = 1.1
  ```

## Songs

- **`await` instead of a one-shot connection.** In a function of its own, so `_end_party()` doesn't wait too: (API checked)

  ```gdscript
  func _play_winners_song() -> void:
  	await _win_sound.finished
  	_winner_song.play()
  ```

  Called without `await`, it runs until the `await`, and the rest of `_end_party()` carries on. If the park closes first, the function just never ends.

- **A fade instead of a jingle.** Tween the board's song down, then start the winner's. The end screen pauses the park, and with it the board's song and the park's tweens, so the song would need **Process Mode** Always, and the tween its own pause mode: (API checked)

  ```gdscript
  var fade := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
  fade.tween_property(_music, ^"volume_db", -40.0, 1.0)
  fade.tween_callback(_winner_song.play)
  ```

- **One song made of clips.** An `AudioStreamInteractive` holds several clips, such as the board's song and the winner's, and switches between them; its transitions, set in the Inspector, say when and how. The park would then need one player for both: (API checked)

  ```gdscript
  var song := AudioStreamInteractive.new()
  song.clip_count = 2
  song.set_clip_name(0, &"board")
  song.set_clip_stream(0, load("res://assets/audio/music_board.wav"))
  song.set_clip_name(1, &"winner")
  song.set_clip_stream(1, load("res://assets/audio/music_winner.wav"))
  # Later, playing it:
  var playback := _music.get_stream_playback() as AudioStreamPlaybackInteractive
  playback.switch_to_clip_by_name(&"winner")
  ```

- **The beat from the song's own clock.** Tug of War counts its song's time itself, from Go!. The player can tell you too; the mixer's last moment and the speakers' delay make it the time the players hear: (API checked)

  ```gdscript
  func song_time() -> float:
  	return _music.get_playback_position() + AudioServer.get_time_since_last_mix() \
  			- AudioServer.get_output_latency()
  ```
