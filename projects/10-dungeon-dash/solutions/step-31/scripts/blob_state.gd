# SPDX-License-Identifier: MIT
class_name BlobState
extends State
## A state of the mire blob. It reaches the blob, the root of its scene, as
## `blob`.

@onready var blob := owner as Blob
