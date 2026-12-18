# SPDX-License-Identifier: MIT
class_name Cast
extends RefCounted
## Every character a seat can play, in the order the join screen offers
## them: four people, then four animals.

const ALL: Array[Character] = [
	preload("res://data/characters/pip.tres"),
	preload("res://data/characters/wren.tres"),
	preload("res://data/characters/tam.tres"),
	preload("res://data/characters/juno.tres"),
	preload("res://data/characters/fox.tres"),
	preload("res://data/characters/bear.tres"),
	preload("res://data/characters/rabbit.tres"),
	preload("res://data/characters/cat.tres"),
]


## The character with this id, or null if there is none, as for a seat
## with no character yet.
static func find(id: String) -> Character:
	for character in ALL:
		if character.id == id:
			return character
	return null


## Where the character with this id stands in ALL, or -1.
static func index_of(id: String) -> int:
	return ALL.find(find(id))
