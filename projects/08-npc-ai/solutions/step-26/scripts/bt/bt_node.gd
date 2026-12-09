# SPDX-License-Identifier: MIT
class_name BTNode
extends Node
## One node of a behavior tree, itself a node in the scene. Each tick its
## parent asks it to run once and say how that went: SUCCESS, FAILURE, or
## RUNNING, meaning not finished yet, ask again next tick. Composites (a
## BTSelector, a BTSequence) tick their children; leaves, the conditions and
## actions, do the work.

enum Status { SUCCESS, FAILURE, RUNNING }

## The child that decided this node's last tick: for a composite, the branch
## that ran. Null for a leaf, and when every branch failed.
var chosen: BTNode = null


## Runs the node once, `delta` seconds after its last tick, and says how it
## went. Each kind of node overrides this.
func tick(_delta: float) -> Status:
	return Status.FAILURE


## Called when the tree stops running this node before it has finished,
## because a branch before it took over. A node stops what it was doing.
func interrupt() -> void:
	pass


## The names from this node down the branches that decided its last tick,
## to the leaf that acted: ["Brain", "FollowSchedule", "DoActivity"].
func chosen_names() -> PackedStringArray:
	var names := PackedStringArray([name])
	if chosen != null:
		names.append_array(chosen.chosen_names())
	return names


## The children that are tree nodes, in order.
func branches() -> Array[BTNode]:
	var out: Array[BTNode] = []
	for child in get_children():
		if child is BTNode:
			out.append(child as BTNode)
	return out
