# Step 20: Switches for every effect: other ways

Other ways to build what step 20 of [04 Shader Studio](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: bool global uniforms branch inside the water and reed shaders, and the two screen readers are switched by hiding their nodes.

Other ways:
- ★ **Swap the material.** `_water.material = _water_material if Settings.effects[&"water"] else null` gives true zero shader cost, done in `garden.gd` on `Settings.applied`, with no node paths into other scenes. The trade-off: off means no slide either, not just no wobble. (API checked)
- **Compile-time variants.** Two small shaders that share an include, one with `#define WOBBLE`, swapped on the material, so neither carries a runtime branch. The trade-off: two files per effect. (API checked)
- **Register globals from code.** `RenderingServer.global_shader_parameter_add(&"fx_water", RenderingServer.GLOBAL_VAR_TYPE_BOOL, true)` at startup could let the shell own its globals. The editor's own view of shaders still needs the Project Settings entry. (API checked; editor behaviour not run)
- **An ordinary uniform on the shared material.** The reeds all share `sway_material.tres`, so `sway.set_shader_parameter(&"amount", 0.0)` switches them without a global. The trade-off: one call per material, which a global avoids as effects multiply. (API checked)
