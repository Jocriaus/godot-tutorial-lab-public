# Step 23: How the art and sounds were made, and export: other ways

Other ways to build what step 23 of [04 Shader Studio](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a Windows Desktop preset made in the Export dialog, Embed PCK on, `tests/*` excluded.

Other ways:
- ★ **Export from the command line.** Once the preset exists, `"$GODOT" --headless --path <project> --export-release "Windows Desktop" "build/Shader Studio.exe"` builds it scriptably. (flag in `--help`; not run)
- **Embed PCK off.** A `.exe` and a `.pck` side by side: a patch can ship only the `.pck`. The trade-off: two files to keep together. (not run)
- **Warm the shaders up.** If the first zap or dissolve hitches on a slow PC while its shader compiles, draw each effect once at load, behind the opening wipe. (not run)
