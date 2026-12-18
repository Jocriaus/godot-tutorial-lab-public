# SPDX-License-Identifier: MIT
class_name SeatColours
extends RefCounted
## The six colours a seat can wear, each a name and a five-tone ramp from the
## course palette, lightest first: the swap shader puts a ramp in place of
## the key ramp the art is drawn in. Seat n starts in colour n.

## The colours' names, as the join screen shows them.
const NAMES: Array[String] = ["Red", "Blue", "Green", "Gold", "Purple", "Teal"]
## Each colour's ramp. Red is the key ramp itself, so red art stays red.
const RAMPS: Array[Array] = [
	[Color("f27e73"), Color("cc5151"), Color("a6353e"), Color("801e37"), Color("590e2e")],
	[Color("85c5f2"), Color("6094c8"), Color("41679d"), Color("283a72"), Color("141847")],
	[Color("9dd97f"), Color("73b25e"), Color("4e8c41"), Color("296629"), Color("16401d")],
	[Color("fcf178"), Color("dac456"), Color("b8983a"), Color("956624"), Color("733b12")],
	[Color("d298e5"), Color("a473bc"), Color("785293"), Color("4b3669"), Color("261d40")],
	[Color("7fd9c2"), Color("5eb2a4"), Color("418c86"), Color("296166"), Color("163540")],
]
## The shader that swaps the key ramp.
const SWAP_SHADER := preload("res://shaders/swap.gdshader")

# One material per colour, made the first time one is asked for, and shared
# by everything that wears that colour.
static var _materials: Array[ShaderMaterial] = []


## The material that dresses a node in colour c: give it to the node's
## Material, or to a parent whose children use their parent's material.
static func material(c: int) -> ShaderMaterial:
	if _materials.is_empty():
		for ramp in RAMPS:
			var each := ShaderMaterial.new()
			each.shader = SWAP_SHADER
			each.set_shader_parameter(&"ramp", PackedColorArray(ramp))
			_materials.append(each)
	return _materials[c]
