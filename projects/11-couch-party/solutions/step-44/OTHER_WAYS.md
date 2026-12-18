# Step 44: How the art and sounds were made: other ways

This page lists other ways to make and check what step 44 of [11 Couch Party](../../README.md) looks at, in code or with Godot's own features. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Each item is marked to show how it was checked:
- **(API checked):** every engine name in the snippet exists in Godot 4.7.2, and the snippet parses.
- **(run):** what it does was also measured in a small test script (a probe).
- **(not run):** an editor action, a command line or a sketch.

**The lesson's way:**
- **Pictures** from Lua scripts that Aseprite runs without its window, each with a JSON file beside it; `tools/make_resources.gd` turns a sheet and its JSON into a SpriteFrames `.tres` before the game runs.
- **Sounds** from Bfxr settings and **songs** from Boscaceoil Blue, rendered to WAV, each song cut to exactly one loop with **Loop Mode** Forward.
- **`assets/manifest.json`** records each file's source script and a hash of its bytes.

## Pictures

- ★ **A SpriteFrames made while the game runs.** Instead of a `.tres` made beforehand, the game can read a sheet's JSON file and cut the sheet into frames itself. This one gives the same frames, regions and times as `char_guest_0bas_human_v01.tres` for the first page; the `.tres` also holds the other three pages. (run)

  ```gdscript
  func frames_from_sheet(json_path: String) -> SpriteFrames:
  	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(json_path))
  	var sheet := load(json_path.get_base_dir().path_join(data["image"])) as Texture2D
  	var cell := Vector2(float(data["cell"]["w"]), float(data["cell"]["h"]))
  	var frames := SpriteFrames.new()
  	for animation: Dictionary in data["animations"]:
  		var title: String = animation["name"]
  		var row: int = animation["row"]
  		var loops: bool = animation["loop"]
  		frames.add_animation(title)
  		frames.set_animation_speed(title, 100.0)
  		frames.set_animation_loop(title, loops)
  		var column := 0
  		for ms: float in animation["durations_ms"]:
  			var picture := AtlasTexture.new()
  			picture.atlas = sheet
  			picture.region = Rect2(Vector2(column, row) * cell, cell)
  			frames.add_frame(title, picture, ms / 10.0)
  			column += 1
  	return frames
  ```

  The `.tres` way is quicker to start and shows the animations in the editor; this way needs no build step when a sheet changes.

- **The SpriteFrames panel's sheet tool.** In the SpriteFrames panel, the **Add frames from a Sprite Sheet** button (a grid icon) opens a sheet, takes the number of columns and rows, and adds the cells you click, in order. Each frame's time is then set by hand. That suits a few animations, not a guest's hundreds of frames. (not run)

- **Sprite2D with frames and an AnimationPlayer.** A Sprite2D's **Hframes** and **Vframes** cut a sheet into a grid, and an AnimationPlayer track on its **Frame** sets the frame and its time. Game 06 builds its paper doll this way. (not run here)

- **Pictures drawn in code.** Godot can draw pixels too, the way the Lua scripts do in Aseprite. This draws a small coin with round corners: (run)

  ```gdscript
  func drawn_coin() -> ImageTexture:
  	var image := Image.create_empty(8, 8, false, Image.FORMAT_RGBA8)
  	image.fill_rect(Rect2i(1, 1, 6, 6), Color("f8c838"))
  	for corner: Vector2i in [Vector2i(1, 1), Vector2i(6, 1), Vector2i(1, 6), Vector2i(6, 6)]:
  		image.set_pixelv(corner, Color.TRANSPARENT)
  	image.set_pixel(3, 2, Color("fff4b0"))
  	return ImageTexture.create_from_image(image)
  ```

  `image.save_png("res://assets/art/coin.png")` keeps it as a file, from a tool script.

- **Drawn by hand.** Aseprite, LibreSprite and Pixelorama (itself made with Godot) export a sheet and a JSON file describing its frames from **Export Sprite Sheet**. The JSON's layout differs from the course's, so the loader above would need its names changed. (not run)

## Sounds and songs

- ★ **Ogg Vorbis for songs.** A song as `.ogg` is about a tenth the size of the WAV. Its Import dock has **Loop** (on or off) and **Loop Offset** in seconds instead of Loop Mode. Short sounds stay WAV, which plays with no decoding. (not run)

- **A loop set in code.** Without the Import dock, a copy of the song can be told to loop: (run)

  ```gdscript
  func looping(path: String) -> AudioStreamWAV:
  	var song := (load(path) as AudioStreamWAV).duplicate() as AudioStreamWAV
  	song.loop_mode = AudioStreamWAV.LOOP_FORWARD
  	song.loop_begin = 0
  	song.loop_end = roundi(song.get_length() * song.mix_rate)
  	return song
  ```

  For `music_board.wav` the loop ends at frame 1568000; the Import dock's **Loop End** `-1` gives 1567999, the last frame, which sounds the same. `duplicate()` matters: every player shares the loaded song, so changing it directly changes it for all of them.

- **Play again when it finishes.** `$Music.finished.connect($Music.play)` restarts a song that doesn't loop. It leaves a tiny gap, so it suits a song with silence at its end. (not run)

- **One sound, never quite the same.** An AudioStreamRandomizer plays its sound at a slightly different pitch and volume each time, so steps and coins don't sound like a machine: (run)

  ```gdscript
  func varied_steps() -> AudioStreamRandomizer:
  	var steps := AudioStreamRandomizer.new()
  	steps.add_stream(-1, load("res://assets/audio/sfx_step.wav"))
  	steps.random_pitch = 1.15
  	steps.random_volume_offset_db = 2.0
  	return steps
  ```

  The Inspector can build the same thing: set a player's **Stream** to **New AudioStreamRandomizer** and add the sound under **Streams**.

- **Songs that change with the game.** AudioStreamPlaylist plays songs one after another, AudioStreamInteractive switches between parts of a song (the board's and a minigame's, say) on the beat, and AudioStreamSynchronized plays layers together and fades them in and out. All three are in Godot 4.7.2. (API checked)

- **Other tools.** jsfxr and ChipTone make sounds like Bfxr's in a web page; BeepBox and LMMS write songs. Export WAV, or Ogg for songs. (not run)

## Checking the files

- ★ **Has anything changed?** The manifest's hashes can be checked from Godot too. In the reference project all 245 files match: (run)

  ```gdscript
  func unchanged_files() -> Array[String]:
  	var manifest: Dictionary = JSON.parse_string(
  			FileAccess.get_file_as_string("res://assets/manifest.json"))
  	var same: Array[String] = []
  	for file: String in manifest["files"]:
  		var path := "res://assets".path_join(file)
  		if FileAccess.get_sha256(path) == manifest["files"][file]["sha256"]:
  			same.append(file)
  	return same
  ```

  Your own project has no manifest: `starter/` leaves it out.

- **Reimport from a tool script.** The Import dock's **Reimport** button does what `EditorInterface.get_resource_filesystem().reimport_files(["res://assets/art/tiles_park.png"])` does in an editor plugin. A picture whose import failed stays marked as failed (`valid=false` in its `.import` file) even after a good copy replaces it, until it is imported again like this. (run)

- **Which scenes use a file.** Right-click a file in the FileSystem dock and choose **View Owners...** to list the scenes and resources that use it, or **Project > Tools > Orphan Resource Explorer** to find files nothing uses. (not run)
