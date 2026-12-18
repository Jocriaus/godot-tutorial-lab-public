# SPDX-License-Identifier: MIT
class_name BoardSpace
extends Resource
## One kind of space on the party board, as data: what landing on it does,
## and the plate that marks it on the path. Each kind has a .tres of its own
## in data/spaces.

## What a space does: gives coins, takes coins, starts an event, or is the
## Prize Stall, where coins buy a trophy.
enum Kind { COINS, LOSS, EVENT, STALL }

@export var kind := Kind.COINS
## The coins a guest that lands on it gets, or loses if below 0.
@export var coins := 0
## Its plate in tiles_park.png: the tile's column and row.
@export var tile := Vector2i(4, 4)
