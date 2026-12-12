# Step 14: Crops as Resources: other ways

Other ways to build what step 14 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a `CropData` Resource class and three `.tres` files loaded by id from a path; each cell's
state in a Dictionary in the save; `Field.redraw()` rebuilds the soil and a Sprite2D per crop; the Tool
layer swaps SpriteFrames.

Other ways:
- ★ **A crop book:** one `CropBook` resource listing the three, preloaded once and looked up by id, so a
  misspelt file name can't break a crop. Or let the game find them: `ResourceLoader.list_directory()`
  sees the `.tres` names even in an exported game, where a `DirAccess` listing of `res://` can show
  remapped files. Trade-off: the book is one more file to keep up to date. (API checked; run:
  `load_crops()` found `bean` and `turnip`)

  ```gdscript
  # crop_book.gd: every crop in one resource, filled in the Inspector, looked
  # up by id with no file path built from a string.
  class_name CropBook
  extends Resource

  @export var crops: Array[CropData] = []

  func find(crop_id: String) -> CropData:
  	for crop: CropData in crops:
  		if crop.id == crop_id:
  			return crop
  	return null
  ```

  ```gdscript
  # game.gd: every crop in data/crops, found when the game starts.
  func load_crops() -> Dictionary[String, CropData]:
  	var found: Dictionary[String, CropData] = {}
  	for file in ResourceLoader.list_directory("res://data/crops"):
  		var crop := load("res://data/crops/" + file) as CropData
  		if crop != null:
  			found[crop.id] = crop
  	return found
  ```
- ★ **Crops as scenes:** `crop.tscn` with its own Sprite2D and script that draws its cell's entry from
  the save and redraws on `day_started`; the sparkle and the wilt live with the crop. Trade-off: the
  save is still `Game`'s; a node per planted cell. (not run)
- **Crops as tiles:** a `Crops` TileMapLayer whose atlas holds the 16 × 32 crop pictures as tiles (with
  Texture Origin to stand them in their cells, and Y Sort Enabled), set with `set_cell()` per stage.
  Trade-off: the sparkle, an AnimatedSprite2D, needs animated tiles or a node of its own. (API checked)
- **Wet soil tinted as it is drawn** instead of swapped for its wet twin; call
  `notify_runtime_tile_data_update()` after changing `wet`. Trade-off: the drawn wet tiles go unused,
  and the course wants drawn art; the swap is the better choice here. (API checked)

  ```gdscript
  # Soil: wet cells tinted as Godot draws them, instead of swapped for their
  # wet twins.
  var wet: Dictionary[Vector2i, bool] = {}

  func _use_tile_data_runtime_update(coords: Vector2i) -> bool:
  	return wet.has(coords)

  func _tile_data_runtime_update(_coords: Vector2i, tile_data: TileData) -> void:
  	tile_data.modulate = Color(0.6, 0.5, 0.45)
  ```
- **Keep the Tool layer in step** when it swaps SpriteFrames: `play()` starts the new sheet at frame 0,
  a frame or more behind the others mid-walk. One line after the `play()` in `set_tool()`.
  (API checked)

  ```gdscript
  	_tool_layer.set_frame_and_progress(_layers[0].frame, _layers[0].frame_progress)
  ```
- **A stage worked out, not stored:** keep the count of watered nights (or, for growth in real time, the
  day it was planted) and work the stage out with `mini(watered, crop.days())`. Trade-off: every reader
  works it out; storing the stage (the lesson) is simpler to draw. (not run)
