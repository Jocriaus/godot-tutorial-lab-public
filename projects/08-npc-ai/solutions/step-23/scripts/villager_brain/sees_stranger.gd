# SPDX-License-Identifier: MIT
class_name SeesStranger
extends VillagerLeaf
## A condition: SUCCESS if the villager sees someone where they shouldn't
## be, inside an Area3D in the group restricted, such as the manor grounds.
## It keeps where, in the villager's stranger_at, for TellGuard. A messenger
## being caught is no news.


func tick(_delta: float) -> Status:
	if villager.inside:
		return Status.FAILURE
	for area: Area3D in get_tree().get_nodes_in_group(&"restricted"):
		for body: Node3D in area.get_overlapping_bodies():
			# Held for a catch, the messenger is taken to the inn, and the
			# area lists them till the next physics step: skip them.
			if body is Messenger and (body as Messenger).held:
				continue
			if villager.sees(body):
				villager.stranger_at = body.global_position
				return Status.SUCCESS
	return Status.FAILURE
