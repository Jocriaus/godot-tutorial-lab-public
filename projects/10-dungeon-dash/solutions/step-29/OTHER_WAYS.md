# Step 29: How the project fits together: other ways

Other ways to build what step 29 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a map of the project and three rules. A script reaches down into its own scene
with `$` paths. It tells its parent what happened with a signal. It reaches anything outside
its scene only through an autoload: the Events bus or Game. A test reads every script and
fails on a node path that leaves its scene. The blob, the bat and the Warden each had the same
flash material code, so it moves into FlashSprite, a script on their Picture node.

Other ways:

**Sharing the flash**
- ★ **One material per sheet.** Every frame of the blob's animations is on one sheet, so
  the sheet never changes; only the sprite's UVs do. Set the sheet once on one material that
  every blob shares, and make the flash an `instance uniform`, which each sprite sets for
  itself. No code runs every frame. In a probe in the Compatibility renderer, three
  AnimatedSprite3Ds shared one material: frame 0 drew red, frame 1 green, and the flashed one
  white. Trade-off: it works only while all of a sprite's frames are on one sheet, as they are
  for the blob, the bat and the Warden. (run)

  ```gdscript
  # flash_sprite.gd, another way: one material for every sprite drawn from the
  # same sheet, and the flash as each sprite's own instance uniform. The shader
  # says so: instance uniform float flash = 0.0;
  static var _materials: Dictionary[Texture2D, ShaderMaterial] = {}


  func _ready() -> void:
  	var first := sprite_frames.get_frame_texture(animation, 0) as AtlasTexture
  	var sheet := first.atlas
  	if sheet not in _materials:
  		var shared := ShaderMaterial.new()
  		shared.shader = FLASH_SHADER
  		shared.set_shader_parameter(&"sprite_texture", sheet)
  		_materials[sheet] = shared
  	material_override = _materials[sheet]


  func flash(amount: float) -> void:
  	set_instance_shader_parameter(&"flash", amount)
  ```
- **A texture can't be per sprite.** An `instance uniform sampler2D` doesn't compile: in a
  probe, the shader stopped with "The 'SCOPE_INSTANCE' qualifier is not supported for sampler
  types." So only the flash can be the sprite's own; the sheet stays on the material. (run)
- **A Flasher node.** Composition by a child node instead of a script on the sprite: a
  Flasher beside the Picture, given the sprite in the Inspector. Trade-off: the Picture stays
  a plain AnimatedSprite3D, and the foe's script calls `$Flasher.flash()`; one more node in
  each scene, and an export to set in each. (API checked)

  ```gdscript
  class_name Flasher
  extends Node
  ## Flashes the sprite it is given white, for a hit.

  const FLASH_SHADER := preload("res://shaders/sprite_flash.gdshader")

  @export var sprite: AnimatedSprite3D

  var _material := ShaderMaterial.new()


  func _ready() -> void:
  	_material.shader = FLASH_SHADER
  	sprite.material_override = _material


  func _process(_delta: float) -> void:
  	_material.set_shader_parameter(&"sprite_texture",
  			sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame))


  func flash(amount: float) -> void:
  	_material.set_shader_parameter(&"flash", amount)
  ```
- **In the Foe base class.** Foe's `flash()` could do it for every foe that has a Picture,
  and the archer, whose doll flashes each layer, keeps its own. Trade-off: one `flash()` in
  place of three, but Foe now knows the name of a node in its subclasses' scenes. (API checked)

  ```gdscript
  # foe.gd: one flash for every foe that has a Picture; the archer overrides it.
  func flash(amount: float) -> void:
  	var picture := get_node_or_null(^"Picture") as FlashSprite
  	if picture:
  		picture.flash(amount)
  ```
- **An inherited scene.** A `foe_base.tscn` with the Picture already scripted, and the
  blob, bat and Warden scenes inherited from it, as step 22's rooms are. Trade-off: the
  Picture is set up once, but the three foes share little else, and a scene that inherits
  can't change its root's type. (not run)
- **Not a brighter modulate.** `modulate = Color(4, 4, 4)` doesn't whiten a sprite: in a
  probe, a 0.25 grey Sprite3D with that modulate still drew 0.247, because the sprite's colour
  is clamped to 1. Black outlines would stay black anyway; the flash needs a shader. (run)
- **A white copy on top.** `material_overlay` draws the mesh again with a second material
  over the first, so the sprite keeps Godot's own material (and its billboard). Trade-off: the
  overlay still needs the sprite's sheet to cut the white to its shape, and the sprite is drawn
  twice. (not run)

**Reaching other nodes**
- ★ **Unique names.** Right-click the Picture > Access as Unique Name, then
  `@onready var _picture: FlashSprite = %Picture`. The Picture can then move anywhere in the
  blob's scene, under a pivot say, and the line still finds it. A unique name stays inside its
  scene: in a probe, the blob's root found `%Picture` and the scene the blob was in did not.
  (run)
- **An exported node.** `@export var picture: FlashSprite`, set in the Inspector, which
  offers only nodes of that type. The editor updates the path when the node is renamed or
  moved inside the scene. Trade-off: one more thing to set in each scene. (not run)
- **Groups.** A node in a group can be called from anywhere without a path:
  `get_tree().call_group(&"hud", &"show_boss", true)`, with the HUD calling
  `add_to_group(&"hud")` in its `_ready()`. Trade-off: no bus to declare, but the group and
  the function are only names, checked when the call runs, and every node in the group gets
  the call. The bus's signals are declared, so a typo in one fails when the script loads.
  (API checked)
- **Hand it over.** The node that makes another can give it what it needs before
  `add_child()`, as a property: the dungeon could set each room's plan. Neither looks the
  other up; only the maker knows both. (not run)

**Checking the rules**
- ★ **A grep in CI.** The same check without Godot, for a build server. On this project it
  prints nothing; on a copy of chest.gd with a `get_node_or_null("../../Hud")` line added, it
  printed that line. (run)

  ```bash
  grep -rnE --include='*.gd' \
    '\$"?\.\.|\$/|get_node(_or_null)?\(\^?"(\.\.|/)|root\.get_node|current_scene\.get_node|get_parent\(\)\.get_node' \
    scripts shell | grep -vE '^[^:]+:[0-9]+:\s*#'
  ```
- **An EditorScript.** The check inside the editor: open the script and press File > Run
  (Ctrl+Shift+X); the lines it finds appear in the Output panel. (API checked)

  ```gdscript
  @tool
  extends EditorScript
  ## Run it from the script editor (File > Run, Ctrl+Shift+X): prints every
  ## line whose node path leaves its own scene.

  const LEAVING := "\\$\"?\\.\\.|\\$/|get_node(_or_null)?\\(\\^?\"(\\.\\.|/)|root\\.get_node"


  func _run() -> void:
  	var leaving := RegEx.create_from_string(LEAVING)
  	for folder: String in ["res://scripts", "res://shell"]:
  		for file in DirAccess.get_files_at(folder):
  			if not file.ends_with(".gd"):
  				continue
  			var lines := FileAccess.get_file_as_string(folder.path_join(file)).split("\n")
  			for i in lines.size():
  				if not lines[i].strip_edges().begins_with("#") and leaving.search(lines[i]):
  					print("%s:%d: %s" % [file, i + 1, lines[i].strip_edges()])
  ```
- **The editor's own map.** In the FileSystem dock, right-click a file > View Owners... lists
  the scenes that use it, and Edit Dependencies... lists what a scene uses. Project > Tools >
  Orphan Resource Explorer... lists the files nothing uses. (not run)
- **A map from the files.** `ResourceLoader.get_dependencies()` lists what a scene uses, so a
  few lines print the whole map. In a probe it printed, among others,
  `scripts/flash_sprite.gd: bat.tscn, blob.tscn, warden.tscn`. A dependency comes as a path,
  or as `uid://...::::res://...` when the scene keeps uids; `get_slice("::", 2)` gives the
  path for both, as `get_slice()` returns the whole string when the `::` isn't in it. (run)

  ```gdscript

  # Prints which scenes use each script: a map of the project, from its files.
  func _print_map() -> void:
  	var users: Dictionary[String, Array] = {}
  	for file in DirAccess.get_files_at("res://scenes"):
  		if not file.ends_with(".tscn"):
  			continue
  		for dep in ResourceLoader.get_dependencies("res://scenes/" + file):
  			var path := dep.get_slice("::", 2)
  			if path.ends_with(".gd"):
  				if path not in users:
  					users[path] = []
  				users[path].append(file)
  	for path in users:
  		print(path.trim_prefix("res://"), ": ", ", ".join(users[path]))
  ```
