# SPDX-License-Identifier: MIT
class_name MinigameData
extends Resource
## One minigame as data: its name and kind, its rules and what the action
## button does, for the rules card, how long it lasts, and the scene that
## plays it. Each minigame has a .tres of its own in data/minigames.

## Who plays against whom: each for themselves, one against the other
## three, or two teams of two.
enum Kind { FREE_FOR_ALL, ONE_VS_THREE, TWO_VS_TWO }

## The kinds' names, as the rules card shows them.
const KIND_NAMES: Array[String] = ["Free-for-all", "1 vs 3", "2 vs 2"]

## A short name that never changes, for records: "king_of_the_hill".
@export var id := ""
## The name players see.
@export var display_name := ""
@export var kind := Kind.FREE_FOR_ALL
## The rules in a sentence or two, for the rules card: about 60 letters at
## most, so the card fits the screen at large text.
@export_multiline var rules := ""
## What the action button does, shown beside each person's own button.
@export var action := "Shove"
## In a 1 vs 3, what the action button does for the seat playing alone,
## when its controls differ from the rest's: "Fire". Empty if the same.
@export var solo_action := ""
## How long the minigame lasts.
@export_range(5, 90, 1, "suffix:s") var time := 30.0
## The scene that plays it, one that extends minigame.tscn.
@export_file("*.tscn") var scene := ""


## The kind's name, such as "Free-for-all".
func kind_name() -> String:
	return KIND_NAMES[kind]
