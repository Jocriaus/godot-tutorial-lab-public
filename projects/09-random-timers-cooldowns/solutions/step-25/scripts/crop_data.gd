# SPDX-License-Identifier: MIT
class_name CropData
extends Resource
## One crop, as data: what it is, what its seeds are, and how it looks at
## each stage. A watered night moves it one stage on, so a crop with three
## stages is ready after two nights.

## The crop's name in the save and the item it gives: "turnip".
@export var id := ""
## The item that plants it: "seeds_turnip".
@export var seeds := ""
## Its row on crops.png, where each picture is 16 x 32.
@export var row := 0
## The columns on crops.png for each stage, from seed to ready.
@export var stages: Array[int] = [0, 1, 4]
## The column for a crop that went dry too long.
@export var wilted := 5


## Watered nights from planting to ready.
func days() -> int:
	return stages.size() - 1


## The picture for a stage, as a region of crops.png.
func region(stage: int) -> Rect2:
	var column := stages[clampi(stage, 0, stages.size() - 1)]
	return Rect2(column * 16, row * 32, 16, 32)
