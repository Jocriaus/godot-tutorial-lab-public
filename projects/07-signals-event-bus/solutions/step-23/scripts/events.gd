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

## A coin was taken, in any room, worth value.
@warning_ignore("unused_signal")
signal coin_collected(value: int)
## The coins the adventurer carries changed; total is how many there are now.
@warning_ignore("unused_signal")
signal coins_changed(total: int)
## The treasure in the vault was found: the run is won.
@warning_ignore("unused_signal")
signal treasure_found
## A lever with a channel was pulled, in any room: on is true when it is now
## on. Doors on the same channel open or shut, wherever they are.
@warning_ignore("unused_signal")
signal channel_changed(channel: StringName, on: bool)
