# Step 18: A ripple on every zap: other ways

Other ways to build what step 18 of [04 Shader Studio](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a second full-screen screen reader, with a BackBufferCopy (Viewport mode) between it and the darkness, shown only while a Tween runs `progress`.

Other ways:
- ★ **Make the darkness `blend_mul`** (step 17). Then the ripple is the only screen reader, `ScreenCopy` goes, and step 20 has one node fewer to switch. Keep the BackBufferCopy lesson for exercise 2's heat haze. (API checked, rendered)
- ★ **One tween per ripple** ([P7](../OTHER_WAYS.md)): kill the old tween before starting a new one; this fixes Problems 3. (API checked, run)
  ```gdscript
  var _ripple_tween: Tween

  func _on_bearer_zapped(at: Vector2) -> void:
  	if _ripple_tween != null:
  		_ripple_tween.kill()
  	var ripple_material := _ripple.material as ShaderMaterial
  	ripple_material.set_shader_parameter(&"center", at)
  	ripple_material.set_shader_parameter(&"progress", 0.0)
  	_ripple.show()
  	_ripple_tween = create_tween()
  	_ripple_tween.tween_property(ripple_material, "shader_parameter/progress", 1.0, RIPPLE_TIME)
  	_ripple_tween.tween_callback(_ripple.hide)
  ```
- **A small rect at the hit.** A 112×112 ColorRect centred on `at` (2 × (reach + width + push)), and BackBufferCopy in **Rect** mode over the same area: about a fifth of the pixels. The trade-off: the shader's centre becomes the rect's middle ([P3](../OTHER_WAYS.md)), and the rect has to be placed. (API checked; not rendered)
- **One combined post-process shader.** Distort, then darken, in one screen read. It is the cheapest form, and guarding `normalize()` at the centre (`away > 0.0 ? ... : vec2(0.0)`) avoids a NaN pixel. The trade-off: step 20's switches become uniforms instead of hidden nodes. (API checked)
- **A SubViewport for the field.** Render `Field` into a SubViewport and draw it with a TextureRect carrying the post shader, which takes ordering and BackBufferCopy out of the picture. The trade-off: input, size and the HUD need plumbing. (API checked; not run)
- **No screen read: an additive ring sprite.** A radial gradient ring (transparent, white, transparent stops) with CanvasItemMaterial Add, scaled by a Tween. It gives the flash of a shockwave without the bend. (API checked; not rendered)
