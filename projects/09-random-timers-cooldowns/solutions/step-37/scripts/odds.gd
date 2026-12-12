# SPDX-License-Identifier: MIT
extends CanvasLayer
## A panel for seeing the odds: the week's seed and season, today's rolls,
## how many mornings have gone without an iron chest, tomorrow's weather,
## and a chart of 10 000 draws from the season's forage table beside its
## weights. show_odds (F3, or Back on a controller) opens and closes it.

@onready var _facts: Label = $Panel/Rows/Facts
@onready var _chart: OddsChart = $Panel/Rows/Chart


# Shown in the editor, so you can see the panel while you build it; hidden
# in the game until show_odds.
func _ready() -> void:
	hide()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"show_odds"):
		visible = not visible
		if visible:
			_show()
		get_viewport().set_input_as_handled()


func _show() -> void:
	var today := Game.day()
	if Game.seed_text() == "":
		_facts.text = "No seed: the week as drawn by hand."
		_chart.table = null
		return
	var chests := Game.chests_on(today)
	var iron := chests.filter(func(chest: Dictionary) -> bool: return chest["iron"]).size()
	var lines: Array[String] = [
		"Seed %s, a %s week" % [Game.seed_text(), Game.season()],
		"Today: %s, %d forage, %d eggs" % [Game.weather_kind(today).display_name,
				Game.forage_on(today).size(), Game.eggs_on(today).size()],
		"Chests: %d, %d of them iron" % [chests.size(), iron],
		"Mornings without iron before: %d of %d" % [Game.days_without_iron(today), Game.PITY_DAYS],
		"Tomorrow: %s" % Game.weather_kind(today + 1).display_name,
		"10 000 forage draws; ticks: the weights",
	]
	_facts.text = "\n".join(lines)
	_chart.table = Game.FORAGE[Game.season()]
