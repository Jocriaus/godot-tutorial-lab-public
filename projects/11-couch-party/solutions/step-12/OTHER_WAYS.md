# Step 12: Player colours: other ways

Other ways to build what step 12 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the art draws a seat's colour in a key ramp, red-1 to red-5. A canvas_item
shader swaps each key colour for the same step of the seat's ramp, passed in a `uniform vec4
ramp[5]`. `SeatColours` makes one ShaderMaterial per colour and shares it. The doll's outfit and
hat use the doll's material through **Use Parent Material**. Every seat always holds a colour,
and left and right skip the colours other seats hold.

Other ways:
- ★ **One material for every colour, with an instance uniform.** Put all six ramps in a small
  texture, one row per colour, and let each sprite choose its row with an `instance uniform`.
  Its value belongs to the node, not the material, so one material serves everyone. Godot 4.7
  has these for 2D nodes too (`CanvasItem.set_instance_shader_parameter()`). Trade-off: the
  value is the drawing node's own, so it goes on `Outfit` and `Hat` themselves, not on the
  doll; and a texture can't be an instance uniform. (run: one material on three sprites gave
  red, blue and purple)

  ```glsl
  uniform sampler2D palettes : filter_nearest;
  instance uniform int row = 0;
  // in fragment(), in place of ramp[i]:
  pixel.rgb = texelFetch(palettes, ivec2(i, row), 0).rgb;
  ```

  ```gdscript
  static func palettes() -> ImageTexture:
  	var image := Image.create(5, SeatColours.RAMPS.size(), false, Image.FORMAT_RGBA8)
  	for row in SeatColours.RAMPS.size():
  		for step in 5:
  			image.set_pixel(step, row, SeatColours.RAMPS[row][step])
  	return ImageTexture.create_from_image(image)

  static func wear(doll: Node2D, colour: int) -> void:
  	for layer: String in ["Outfit", "Hat"]:
  		(doll.get_node(layer) as CanvasItem).set_instance_shader_parameter(&"row", colour)
  ```
- ★ **No shader: tint a grey layer.** If the art drew the tee in greys on a layer of its own,
  **Self Modulate** could colour it: Godot multiplies every pixel by it. Trade-off: no code
  beyond one line, but multiplying keeps one hue for every shade, so the palette's warmer
  lights and cooler shadows are lost, and white can only become the colour itself. The tee
  would also need its own sheet, apart from the shorts and shoes. (API checked)

  ```gdscript
  ($Tee as CanvasItem).self_modulate = colour
  ```
- **A sheet per colour.** The art script could export the outfit and hat six times, one per
  colour, as it already does the two skins (a whole-ramp swap in `guests.lua`). The seat then
  picks a sheet, as the character does. Trade-off: no shader at all, but twelve sheets instead
  of two in memory, and a new colour means drawing the sheets again. (not run)
- **A material per guest, Local to Scene.** Give `doll.tscn`'s `Doll` a ShaderMaterial with the
  swap shader, and turn on its **Resource > Local to Scene**: each doll in a scene gets its own
  copy, and the script sets that copy's ramp. Trade-off: no `SeatColours.material()` cache, but
  a material for each doll instead of each colour. (API checked)

  ```gdscript
  (material as ShaderMaterial).set_shader_parameter(&"ramp", PackedColorArray(SeatColours.RAMPS[colour]))
  ```
- **The colours as files.** Make six ShaderMaterial files in `data/colours/`, each with the swap
  shader and its five colours typed into **Shader Parameters > Ramp** in the Inspector, and
  preload them as `Cast` preloads the characters. Trade-off: an artist can try a new blue
  without opening code, but that's thirty colours to type, and the list still lives in code.
  (not run)
- **Open seats without a colour.** As with characters, an open seat could hold no colour (-1),
  and the CPUs could take what's left when the party starts. Trade-off: people then choose from
  all six, but an open card can't show a colour, and everything that reads a colour must handle
  -1. (not run)
- **More than colour.** About one man in twelve, and fewer women, see some colours alike. The card already
  names the colour; in the game, a number badge over each guest helps as well (step 18's HUD
  shows the player numbers too). (API checked)

  ```gdscript
  var badge := Label.new()
  badge.text = "P%d" % (seat + 1)
  badge.position = Vector2(-6, -44)
  add_child(badge)
  ```
