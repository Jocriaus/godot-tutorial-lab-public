# SPDX-License-Identifier: MIT
extends Node
## The event bus, as in game 07: signals that any node may emit and any node
## may connect to, so the one who makes a noise and the ones who hear it
## needn't know of each other. An autoload, reached as Events.
##
## The bus emits none of its signals itself; others do. As in game 07, each
## one's @warning_ignore tells the editor that is meant.

## A noise at a place, heard by every guard within `radius` metres of it.
@warning_ignore("unused_signal")
signal noise_made(at: Vector3, radius: float)
## The messenger has handed a letter to the person it is for: "baker".
@warning_ignore("unused_signal")
signal letter_delivered(person: String)
## A villager saw someone at `at`, where they shouldn't be, and has told this
## guard, who goes to look.
@warning_ignore("unused_signal")
signal stranger_reported(at: Vector3, guard: Node3D)
## The AI view (show_ai) was turned on or off: while it is on, every guard
## and villager shows what they are thinking and where they are going.
@warning_ignore("unused_signal")
signal ai_shown(shown: bool)
