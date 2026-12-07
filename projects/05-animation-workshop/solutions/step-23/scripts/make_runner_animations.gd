# SPDX-License-Identifier: MIT
@tool
extends EditorScript
## Run once from the Script editor (File > Run, or Ctrl+Shift+X): writes the
## runner's animations, made from the overalls layer's SpriteFrames, which
## has all nine of them, to scenes/runner_animations.tres, with a footstep
## call on each frame of walk and run where a foot comes down.

const FRAMES := "res://assets/art/char_runner_1out_wear_v01.tres"
const OUT := "res://scenes/runner_animations.tres"
## The contact frames' times in walk and run, in seconds: frames 0 and 3.
const STEP_TIMES: Dictionary[String, Array] = {"walk": [0.0, 0.405], "run": [0.0, 0.26]}


func _run() -> void:
	var library := AnimationMaker.make(load(FRAMES) as SpriteFrames)
	for anim_name: String in STEP_TIMES:
		var animation := library.get_animation(anim_name)
		var calls := animation.add_track(Animation.TYPE_METHOD)
		# "." is the AnimationPlayer's root node: the Runner.
		animation.track_set_path(calls, ".")
		for time: float in STEP_TIMES[anim_name]:
			animation.track_insert_key(calls, time, {"method": &"_footstep", "args": []})
	print("runner_animations.tres: ", error_string(ResourceSaver.save(library, OUT)))
