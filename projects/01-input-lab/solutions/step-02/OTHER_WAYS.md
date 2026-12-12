# Step 2: Copy the starter files: other ways

Other ways to build what step 2 of [01 Input Lab](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: copy `assets/` in Explorer; set Loop Mode to Forward in the Import dock and click Reimport.

Other ways:
- ★ **Loop in code.** Set the loop on the stream at run time, for a sound that should loop in only one
  place. Trade-off: the resource is cached, so it changes everywhere it is used. A WAV also needs
  `loop_end` in frames. Note that the `.import` file stores Forward as `edit/loop_mode=2` (the
  importer's list), while `AudioStreamWAV.LOOP_FORWARD` is 1. That can confuse a learner who opens both.
  ```gdscript
  var song := load("res://assets/audio/music_town.wav") as AudioStreamWAV
  song.loop_mode = AudioStreamWAV.LOOP_FORWARD
  song.loop_begin = 0
  song.loop_end = roundi(song.get_length() * song.mix_rate)
  ```
  (API checked)
- **Restart on `finished`.** This works for any file, with no import change. Trade-off: a tiny gap at
  the seam, and `finished` never fires for a stream that already loops.
  ```gdscript
  @onready var _music: AudioStreamPlayer = $Music

  func _ready() -> void:
  	_music.finished.connect(_music.play)
  ```
  (API checked)
- **AudioStreamPlaylist.** Choose **Stream > New AudioStreamPlaylist** in the Inspector for several
  songs in order or shuffled, with `loop`. Trade-off: more than one song needs. (API checked: class,
  `loop`, `stream_count`, `set_list_stream`)
- **Ogg Vorbis for music.** Its import has a Loop tick box, and the files are much smaller.
  Trade-off: the course renders WAV, so this is background knowledge only. (API checked:
  `AudioStreamOggVorbis.loop`)
- **Check the import as text.** Open `music_town.wav.import`: `edit/loop_mode=2` and `edit/loop_end=-1`
  are the saved choice. Selecting several WAVs at once sets their Loop Mode with one Reimport. (not run)
