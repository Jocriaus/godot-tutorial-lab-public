# SPDX-License-Identifier: MIT
extends CanvasLayer
## A debug overlay. F3 shows or hides a list of every physics body and area
## in the scene it is in: one line each, with the layers the object is on
## and, after the ">", the layers its mask looks for.

## Seconds between two refreshes of the list while it shows.
const REFRESH := 0.25

var _since_refresh := 0.0

@onready var _label: Label = $Panel/Label


func _ready() -> void:
	hide()


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key != null and key.pressed and not key.echo and key.keycode == KEY_F3:
		visible = not visible
		_label.text = report()


func _process(delta: float) -> void:
	if not visible:
		return
	_since_refresh += delta
	if _since_refresh >= REFRESH:
		_since_refresh = 0.0
		_label.text = report()


## The list: "Name: layers > mask" for every body and area under this
## node's parent. Objects that read the same share a line, with a count.
func report() -> String:
	var counts: Dictionary[String, int] = {}
	for node in get_parent().find_children("*", "CollisionObject2D", true, false):
		var object := node as CollisionObject2D
		var line := "%s: %s > %s" % [
				_title(object), layer_names(object.collision_layer), layer_names(object.collision_mask)]
		counts[line] = counts.get(line, 0) + 1
	var lines := PackedStringArray()
	for line in counts:
		lines.append(line if counts[line] == 1 else "%s  x%d" % [line, counts[line]])
	return "\n".join(lines)


## The names of the layers set in a layer or mask value, or "-" for none.
static func layer_names(bits: int) -> String:
	var names := PackedStringArray()
	for i in 32:
		if bits & (1 << i):
			var layer_name: String = ProjectSettings.get_setting("layer_names/2d_physics/layer_%d" % (i + 1), "")
			names.append(layer_name if layer_name != "" else str(i + 1))
	return ",".join(names) if not names.is_empty() else "-"


# An object's name; a hurtbox or hitbox is named with its owner, as in
# "Fighter/Hurtbox".
func _title(object: CollisionObject2D) -> String:
	var title := _plain(object)
	if object.get_parent() is CollisionObject2D:
		title = "%s/%s" % [_plain(object.get_parent()), title]
	return title


# Godot gives a node added while the game runs a name such as "@Area2D@12".
# Such a node is named after its scene's file here: shot.tscn reads "Shot".
func _plain(node: Node) -> String:
	if not String(node.name).begins_with("@") or node.scene_file_path == "":
		return node.name
	return node.scene_file_path.get_file().get_basename().capitalize()
