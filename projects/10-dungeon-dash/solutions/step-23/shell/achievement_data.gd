# SPDX-License-Identifier: MIT
class_name AchievementData
extends Resource
## One achievement: its name and words, its badge, and the count it follows.
## It unlocks once that count reaches its goal. Each is a .tres in
## data/achievements/, listed in Achievements.LIST.

## The name it is kept under in achievements.cfg: the file's, first_harvest.
@export var id: StringName
@export var title := ""
## What to do, as the achievements screen says it.
@export_multiline var description := ""
## The 24 by 24 badge.
@export var icon: Texture2D
## The count it follows, which the game adds to on the bus, such as
## crops_harvested.
@export var stat: StringName
## How high the count must get.
@export var goal := 1
## Shown as "???" until it unlocks.
@export var hidden := false
