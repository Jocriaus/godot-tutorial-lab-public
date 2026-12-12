# SPDX-License-Identifier: MIT
extends Node
## The event bus: news that crosses scenes. Any node may emit these signals
## and any node may connect to them, and neither side knows the other is
## there. It holds no state and no code: only the signals. An autoload,
## reached as Events.
##
## The bus emits none of its signals itself, others do. Each one's
## @warning_ignore tells the editor that is meant: without it, the editor
## warns that the signal is "declared but never explicitly used in the
## class".

## The farmer gained an item, from anywhere: a harvest, an egg, a find.
@warning_ignore("unused_signal")
signal item_gained(item: String, amount: int)

## A count the achievements follow went up: crops_harvested, eggs_gathered,
## chests_opened and the others in data/achievements/.
@warning_ignore("unused_signal")
signal stat_added(stat: StringName, amount: int)
