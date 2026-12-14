# Step 15: Hits in 3D: other ways

Other ways to build what step 15 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the sword's reach is an Area3D in front of the hero that turns with them; 0.05 s
into each swing, strike() hurts every Hurtbox inside it once. Two physics layers keep the sides
apart: the sword's mask sees only the foes' hurtboxes. The flash is a spatial shader of our own on
every sprite layer, which takes the place of the material Godot makes for a sprite, so a script
hands it the frame's sheet.

Other ways:
- ★ **Hit on entering.** Connect the sword's `area_entered` and turn its **Monitoring** on only
  during the swing's sweep frames, as game 06 did. Trade-off: a combo's next swing turns it off
  and on in the same frame, so a foe already in reach isn't entered again and takes one hit for
  three swings; strike() asks who is in reach each swing. (not run)
- ★ **A ray or a shape query in place of the area.** `PhysicsDirectSpaceState3D.intersect_shape()`
  with a box in front of the hero at the moment of the strike, so no Area3D has to follow the
  hero. Trade-off: the query's shape, transform and mask are set up in code, and nothing shows the
  reach in the editor. (not run)
- **Flash with a light.** A bright white OmniLight3D for a frame at the hero lights shaded
  sprites towards white, with no shader. Trade-off: it lights the floor and walls round them too,
  and counts against the 8 lights an object can take in Compatibility (step 9). (not run)
- **Flash with Modulate.** Trade-off: Modulate multiplies the picture, so it can darken or tint
  but not whiten it; in Compatibility a sprite never gets brighter than white (step 11's probe:
  Modulate 2 changed nothing). (run)
- **Billboard in the shader.** Write the Y-billboard into the shader's vertex() so the sprites
  face a camera that turns. Trade-off: more shader for a camera that never turns; facing +Z drew
  the sprite pixel for pixel as the billboard did (a probe: 57,600 of 57,600 pixels the same,
  and all 501 of the sprite's pixels white at a flash of 1). (run)
- **One shared material, one flash parameter per instance.** An `instance uniform float flash`
  set with `set_instance_shader_parameter()`. Trade-off: the picture still differs per layer, and
  an instance uniform can't be a texture (Godot: "The 'SCOPE_INSTANCE' qualifier is not supported
  for sampler types"), so each layer still needs a material of its own. (run)
- **Pots that take several hits.** Give the pot health and break it at 0, flashing on each hit.
  Trade-off: a pot that shrugs off a sword feels like a wall; one hit is the genre's habit. (not
  run)
