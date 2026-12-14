# Step 42: How the art and sounds were made: other ways

Other ways to build what step 42 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: every picture is drawn by a Lua script that Aseprite runs in batch mode
(`tools/build_art.sh`), each export with a JSON file beside it; `tools/make_resources.gd`
turns those into SpriteFrames `.tres` files (100 FPS, durations in hundredths of a second)
and the blocks' materials. Every sound is a Bfxr settings file rendered by `tools/bfxr.js`,
every song a Boscaceoil Blue file cut to one loop, with Loop Mode Forward set in its
`.import`. `assets/manifest.json` lists each file's source and hash. Rebuilt for this step,
the art took about 30 seconds and the audio under 3 minutes, and `git status` showed no
change. The step's test loads every picture, sound, font and resource in `assets/`.

Other ways:

**Pictures**
- ★ **Build the SpriteFrames when the game runs.** Read the sheet's JSON and make the
  animations in code, as the course's first pipeline check did, instead of a `.tres` made
  beforehand. For the blob, the frames it made matched `mob_blob.tres`: the same five
  animations, frame counts, loops, frame times and regions. Trade-off: the SpriteFrames
  panel has nothing to show in the editor, and the JSON must ship with the game. (run)

  ```gdscript
  # SPDX-License-Identifier: MIT
  extends RefCounted
  ## Builds a SpriteFrames when the game runs, from a sheet's picture and the
  ## gtl-sheet-1 JSON beside it, instead of a .tres made beforehand.


  static func load_frames(json_path: String) -> SpriteFrames:
  	var sheet: Variant = JSON.parse_string(FileAccess.get_file_as_string(json_path))
  	if not (sheet is Dictionary):
  		return null
  	var picture := load(json_path.get_base_dir().path_join(sheet["image"])) as Texture2D
  	var size := Vector2(sheet["cell"]["w"], sheet["cell"]["h"])
  	var frames := SpriteFrames.new()
  	frames.remove_animation(&"default")
  	for animation: Dictionary in sheet["animations"]:
  		var name := StringName(animation["name"])
  		frames.add_animation(name)
  		# 1000 frames a second: each frame's duration is its milliseconds.
  		frames.set_animation_speed(name, 1000.0)
  		frames.set_animation_loop(name, bool(animation["loop"]))
  		var times: Array = animation["durations_ms"]
  		for i in times.size():
  			var cell := AtlasTexture.new()
  			cell.atlas = picture
  			cell.region = Rect2(Vector2(i, animation["row"]) * size, size)
  			frames.add_frame(name, cell, float(times[i]))
  	return frames
  ```
- **Aseprite's own sheet export.** Draw by hand in Aseprite with tags, then
  `Aseprite.exe -b hero.aseprite --split-layers --sheet hero.png --data hero.json
  --list-tags` writes a sheet and a JSON of every frame and tag, with no Lua. Trade-off:
  Aseprite's JSON lists frames, not rows, so the loader is different, and the art is no
  longer redrawn from a script. (not run)
- **Import .aseprite files straight into Godot.** An editor import plugin (the course uses
  none, but the Asset Library has several) reads `.aseprite` files and makes SpriteFrames
  on import. Trade-off: every learner needs the plugin and Aseprite installed. (not run)
- **Draw by hand and keep the PNGs.** Most games do this. Trade-off: a change of palette
  or size means redrawing every sheet, which the scripts do in seconds. (not run)

**Sounds and songs**
- ★ **A sound made in code.** Godot can play samples a script writes into an
  `AudioStreamWAV`: a falling square-wave blip, 0.12 seconds long, was 10,584 bytes of
  16-bit samples. Trade-off: every sound is code to tune, with no editor to hear it in as
  you change it. (run)

  ```gdscript
  # SPDX-License-Identifier: MIT
  extends RefCounted
  ## Makes a short blip in code: a square wave that falls in pitch and fades,
  ## as 16-bit mono samples in an AudioStreamWAV.

  const MIX_RATE := 44100


  static func blip(start_hz := 880.0, end_hz := 440.0, seconds := 0.12) -> AudioStreamWAV:
  	var count := int(MIX_RATE * seconds)
  	var data := PackedByteArray()
  	data.resize(count * 2)
  	var phase := 0.0
  	for i in count:
  		var t := float(i) / count
  		phase += lerpf(start_hz, end_hz, t) / MIX_RATE
  		var level := (1.0 if fmod(phase, 1.0) < 0.5 else -1.0) * (1.0 - t) * 0.4
  		data.encode_s16(i * 2, int(level * 32767.0))
  	var stream := AudioStreamWAV.new()
  	stream.format = AudioStreamWAV.FORMAT_16_BITS
  	stream.mix_rate = MIX_RATE
  	stream.data = data
  	return stream
  ```
- **sfxr in the browser.** jsfxr and ChipTone make the same kind of sounds as Bfxr in a web
  page and export WAV. Trade-off: no settings file the course's tools can render again.
  (not run)
- **Songs as Ogg Vorbis.** Convert the songs to `.ogg`, for example in Audacity: a
  fraction of the size, and `AudioStreamOggVorbis` loops too, with
  a loop offset. Trade-off: a little work to decode while playing, and a loop point that
  must sit on a frame the encoder keeps. (not run)
- **Another importer setting.** The Import dock's Compress Mode decides how a WAV is kept:
  the lesson's songs are Quite OK Audio, a lighter format than raw samples. PCM keeps them
  exact; the choice changes size, not the loop. (not run)
- **Songs that change with the fight.** `AudioStreamInteractive` (Godot 4.3 on) plays clips
  and switches between them on cues, so the dungeon's song could cross into the Warden's at
  a bar line instead of starting it over. Trade-off: the songs must be cut into clips that
  fit together. (not run)

**Checking the files**
- **A hash check in a script.** The manifest's SHA-256 hashes let any tool, such as
  `sha256sum` in Git Bash, show that a file is the one the scripts made, without Git.
  (not run)
