# SPDX-License-Identifier: MIT
class_name OddsChart
extends Control
## A bar chart of many draws from a table beside its weights: each line's
## bar is how often it came up in DRAWS rolls, the white tick across it is
## its chance from the weights, and its item's icon stands under it.

const DRAWS := 10000
const ICON := 16
const TEXT := 10
const BAR := Color("6dae4f")
const TICK := Color.WHITE

## The table to draw from. Setting it rolls the draws again.
var table: LootTable:
	set(value):
		table = value
		_count()

## How often each line came up, in percent, in the table's order.
var shares: Array[float] = []


# Rolls the table DRAWS times with a fresh generator, seeded at random: the
# chart is a picture of the odds, so it needn't repeat.
func _count() -> void:
	shares.clear()
	if table != null:
		var weights := table.weights()
		var counts: Array[int] = []
		counts.resize(weights.size())
		counts.fill(0)
		var rng := RandomNumberGenerator.new()
		for roll in DRAWS:
			var index := rng.rand_weighted(weights)
			if index >= 0:
				counts[index] += 1
		for count in counts:
			shares.append(100.0 * count / DRAWS)
	queue_redraw()


func _draw() -> void:
	if shares.is_empty():
		return
	var font := get_theme_font(&"font", &"Label")
	var width := size.x / shares.size()
	var tallest := 0.0
	for index in shares.size():
		tallest = maxf(tallest, maxf(shares[index], table.chance(index)))
	var bottom := size.y - ICON
	var height := bottom - TEXT
	for index in shares.size():
		var left := index * width
		var bar := shares[index] / tallest * height
		draw_rect(Rect2(left + 4, bottom - bar, width - 8, bar), BAR)
		var tick := bottom - table.chance(index) / tallest * height
		draw_line(Vector2(left + 2, tick), Vector2(left + width - 2, tick), TICK)
		draw_string(font, Vector2(left, bottom - bar - 2), "%.1f%%" % shares[index],
				HORIZONTAL_ALIGNMENT_CENTER, width, TEXT)
		draw_texture(table.entries[index].item.icon, Vector2(left + (width - ICON) / 2, bottom))
