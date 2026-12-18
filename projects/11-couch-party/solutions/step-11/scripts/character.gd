# SPDX-License-Identifier: MIT
class_name Character
extends Resource
## One character a seat can play: the sheets its paper doll wears. Every
## sheet is drawn on the same grid with the same animations, so any
## character plays every animation of every minigame. The party outfit is
## the same for everyone, so it isn't here.

## The name the save keeps, such as "fox". Never change it once there are
## saves: a save names its characters by it.
@export var id := ""
## The name the join screen shows.
@export var display_name := ""
@export var body: SpriteFrames
## An animal's tail; empty for a person.
@export var tail: SpriteFrames
## A person's hair; empty for an animal.
@export var hair: SpriteFrames
@export var hat: SpriteFrames
