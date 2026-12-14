# Step 26: Three floors: other ways

Other ways to build what step 26 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: Game names the floors and their block sets. `go_down()` moves the run to the next
floor's start room and empties the lists of rooms seen, cleared and looted. Each room takes a
`palette`. A room on a lower floor swaps its Blocks' library for a copy whose block meshes wear
that floor's materials. The copy is made once per floor's set and shared by every room after. The
stairs room gets the stairs block under its middle, and a Stairs area that takes the hero down
deferred, as a door does. The HUD names the floor on a nine-patch banner that fades, and a
MiniMap Control draws the floor's 5 x 5 grid from the plan and the rooms seen. In a probe,
readying the first room of a new set took 25 to 26 ms, and later rooms under 1 ms. (run)

Other ways:

**A floor's look**
- ★ **A library per floor.** Paint blocks.tscn's meshes with each floor's materials and use
  Scene > Export As > MeshLibrary three times. The room then loads `block_library_flooded.tres`
  instead of making a copy. Trade-off: no code, and the editor can show each floor, but three
  files must be exported again whenever a block changes. (not run)
- **One shader for all three.** Give every block one ShaderMaterial that picks its texture from
  a Texture2DArray by a global `floor` uniform (`RenderingServer.global_shader_parameter_set()`).
  Trade-off: one library and an instant swap, but the materials move from the art pipeline into
  a shader. (not run)
- **Light and fog per floor.** Tint the WorldEnvironment's ambient light and fog blue on the
  Flooded Halls and red in the Ember Vault, alongside the blocks or instead of them. Trade-off:
  a few lines and a strong mood, but the blocks stay the same shapes and colours underneath. (not run)

**Going down**
- ★ **Reload the scene.** Call `Game.go_down()`, then reload the dungeon scene: everything is
  built afresh from the save, as Continue does. Trade-off: no state to reset by hand, but the
  music and the HUD start again on every floor. (API checked)

  ```gdscript
  func _go_down() -> void:
  	Game.go_down()
  	get_tree().reload_current_scene()
  ```
- **A fade on the stairs.** Fade to black with step 24's tween before the next floor is built.
  This hides the first room's 25 ms, and makes the descent feel like a moment. (not run)
- **Ask first.** Make the stairs a Reach that asks "Go down?" with a Yes/No dialog, so a hero
  can't fall down them by accident in a fight. (not run)

**The banner**
- **An AnimationPlayer.** Key the banner's `modulate` and position in an animation called
  `show`, and play it from code. Trade-off: the timing can be tuned in the editor's timeline,
  but two places then hold the banner's logic. (not run)
- **Slide it in.** Animate the banner's `offset_transform_position` (4.7's Control transform
  offsets, as the hearts' shake does), so it drops in from above without its anchors moving.
  (not run)
- **The shell's Toast.** `Toast.show_message("Floor 2: The Flooded Halls")` needs no new nodes.
  Trade-off: it looks like every other message. (not run)

**The map**
- ★ **A TileMapLayer.** Make a TileSet from hud_map.png and `set_cell()` each room. Trade-off:
  no drawing code, but the doors sit in the 1 px gaps between cells, which takes a second layer
  or a 4 px tile grid. (not run)
- **A GridContainer of TextureRects.** Use 25 TextureRects, each given an AtlasTexture of its
  room's picture. Trade-off: no `_draw()`, but there are 25 nodes, and the doors still need
  drawing on top. (not run)
- **A picture of the room.** Show a SubViewport with an orthogonal Camera3D looking straight
  down. Trade-off: the map shows the real room, but only one room is loaded, and it costs a
  second render every frame. (not run)

**Keeping floors**
- **Lists by floor.** Keep "2:3,2" instead of "3,2", and don't empty the lists on the way down.
  Trade-off: a game that lets the hero go back up then finds each floor as they left it. (not
  run)
