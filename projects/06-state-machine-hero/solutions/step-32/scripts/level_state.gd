# SPDX-License-Identifier: MIT
class_name LevelState
extends State
## A state of a level's flow: a State that knows its level, as HeroState
## knows the hero.

@onready var level := owner as Level
