# Step 24: Three letters: other ways

Other ways to build what step 24 of [08 NPC AI](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: the letters go to villagers; the HUD builds a row per letter in code and names places from
a Dictionary. The gate is a StaticBody3D whose own NavigationRegion3D, `GatePath`, is enabled by day.

Other ways:
- ★ **Navigation layers instead of a region switched off.** Bake `GatePath` on navigation layer 2 and
  leave it enabled. Each walker's agent then takes layer 2 only while the gate is open, and a guard with
  a key can keep it. Trade-off: every walker needs the gate's news (a bus signal), and if everyone follows
  the same rule, `enabled` is simpler. (run: with two regions side by side, the second on layer 2,
  `map_get_path()` with layers 1 and 2 crossed both; with layer 1 only it stopped at the first region's
  edge)

```gdscript
# guard.gd and villager.gd, connected to a gate_changed signal on the bus.
func _on_gate_changed(open: bool) -> void:
	_agent.set_navigation_layer_value(2, open)
```

- ★ **A NavigationLink3D through the gateway.** Put its **Start** and **End** on the main mesh either
  side of the gate, with **Bidirectional** on, and let the gate set `enabled`. There is no second mesh,
  and no Baking AABB or Border Size to line up. Trade-off: walkers cross on a straight segment (fine for
  a 3 m gateway), and both ends must lie within the link's connection radius of the main mesh. The agent
  sends `link_reached` as it gets there. (API checked)
- **An obstacle in the gateway and a rebake.** A NavigationObstacle3D with Affect Navigation Mesh on,
  turned on at dusk, and the main mesh baked again on a thread. There is one mesh and no edges to match.
  Trade-off: the whole village is rebaked twice a day, and paths change a moment later. (API checked)
- **Wait a few frames when checking a switched region.** Turning a region off changes the paths only
  after the map's next update: maps update asynchronously by default
  (`navigation/world/map_use_async_iterations`). The gate's swing hides that, but a test that switches a
  region and asks for a path at once must wait a few physics frames. (run: `map_get_path()` changed 3
  physics frames after `enabled = false`)
- **Gate leaves animated with an AnimationPlayer.** An `open` animation with rotation tracks on both
  leaves, an audio track for the creak and a property track on `Shape:disabled`; shutting plays it
  backwards. Trade-off: the timing lives in the animation. The tween is three lines. (API checked)
- **HUD rows as a scene, place names on the places.** A `letter_row.tscn` (HBox, TextureRect, Label)
  laid out and themed in the editor is easier to restyle than rows built in code. A HUD name stored on
  each marker (as metadata, **Add Metadata** in the Inspector, or an export on step 20's `Place`)
  can't be left out of `PLACE_NAMES`. Trade-off: one more scene, and the names spread over 18 markers
  instead of one table. (API checked)

```gdscript
var where: String = place.get_meta(&"hud_name", String(place.name))
```
