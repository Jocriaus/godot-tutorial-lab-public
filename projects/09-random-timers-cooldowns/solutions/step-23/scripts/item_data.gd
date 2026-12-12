# SPDX-License-Identifier: MIT
class_name ItemData
extends Resource
## One kind of item, as data: what the save calls it, what the player reads,
## and its picture. Every item the bag can show has one, in data/items/,
## saved under its id: data/items/blackberry.tres.

const FOLDER := "res://data/items/"

## The item's name in the save and on the bus: "blackberry".
@export var id := ""
## What the player reads: "Blackberry".
@export var display_name := ""
## Its picture: an AtlasTexture cut from items.png.
@export var icon: Texture2D


## The ItemData for an item id, or null for an item that has none (the
## tools and the seeds, which the tool bar shows).
static func find(item_id: String) -> ItemData:
	var path := FOLDER + item_id + ".tres"
	if not ResourceLoader.exists(path):
		return null
	return load(path) as ItemData
