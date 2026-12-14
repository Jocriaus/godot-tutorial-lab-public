# SPDX-License-Identifier: MIT
extends Node
## The event bus: news that crosses scenes, as game 07's. Any node may emit
## these signals and any node may connect to them, and neither side knows
## the other is there. It holds no state and no code: only the signals. An
## autoload, reached as Events.
##
## The bus emits none of its signals itself, others do. Each one's
## @warning_ignore tells the editor that is meant: without it, the editor
## warns that the signal is "declared but never explicitly used in the
## class".

## A foe noticed a hero for the first time.
@warning_ignore("unused_signal")
signal foe_woke(foe: Node3D)
## A foe fell to its last hit. It is gone at the end of the frame.
@warning_ignore("unused_signal")
signal foe_fell(foe: Node3D)
## A boss woke, with its name and its health out of its most.
@warning_ignore("unused_signal")
signal boss_woke(boss_name: String, health: int, most: int)
## A boss was hurt: its health now, out of its most.
@warning_ignore("unused_signal")
signal boss_hurt(health: int, most: int)
## A count the achievements follow went up: pots_broken, reached_floor_2
## and the others in data/achievements/.
@warning_ignore("unused_signal")
signal stat_added(stat: StringName, amount: int)
