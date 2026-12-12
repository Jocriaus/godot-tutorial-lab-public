# Step 22: How the textures and sounds were made: other ways

Other ways to build what step 22 of [02 Physics Sandbox](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the course's `build_art.sh` and `build_audio.sh`, with Aseprite and Bfxr2 run without
a window, and the song cut to exactly one loop.

Other ways:
- ★ **Import without the editor window.** `"$GODOT" --headless --path <project> --import` imports new
  or changed assets and quits, for after copying a rebuilt `starter/assets`. (run, in a scratch
  project)
- **Loop points instead of cutting.** WAV Import > Loop Mode Forward with Loop Begin and End
  (`AudioStreamWAV.loop_begin` / `loop_end`, in samples) loops a song that has an intro. Trade-off:
  sample positions found by hand. The course's cut keeps the import at its defaults. (API checked)
- **Materials from an EditorScript.** The learner-side version of `make_resources.gd`: File > Run
  (Ctrl+Shift+X) makes a Nearest, triplanar material per PNG. Trade-off: write into a new folder, not
  over the starter's `.tres` files. (API checked)

```gdscript
@tool
extends EditorScript

func _run() -> void:
	const ART := "res://assets/art/"
	for file in DirAccess.get_files_at(ART):
		if file.get_extension() != "png":
			continue
		var material := StandardMaterial3D.new()
		material.albedo_texture = load(ART + file) as Texture2D
		material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		material.uv1_triplanar = true
		ResourceSaver.save(material, "res://materials/" + file.get_basename() + ".tres")
```
