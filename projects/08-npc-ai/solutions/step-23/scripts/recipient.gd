# SPDX-License-Identifier: MIT
class_name Recipient
extends Marker3D
## Where a letter is delivered: for now, the door of the person it is for.
## In the group recipients, so the messenger finds it; within reach, interact
## hands the letter over.

## Who the letter is for, as Game records it: "baker".
@export var person := "baker"
