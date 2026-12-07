# SPDX-License-Identifier: MIT
class_name AnimationMaker
extends RefCounted
## Turns a SpriteFrames into an AnimationLibrary for the Doll: for each of its
## animations, an Animation with a Doll:page track and a Doll:cell track,
## keyed at the same moments and with the same timing: a frame lasts its
## duration divided by its animation's FPS, in seconds.


static func make(frames: SpriteFrames) -> AnimationLibrary:
	var library := AnimationLibrary.new()
	for anim_name in frames.get_animation_names():
		var animation := Animation.new()
		var page := animation.add_track(Animation.TYPE_VALUE)
		animation.track_set_path(page, "Doll:page")
		animation.value_track_set_update_mode(page, Animation.UPDATE_DISCRETE)
		var cell := animation.add_track(Animation.TYPE_VALUE)
		animation.track_set_path(cell, "Doll:cell")
		animation.value_track_set_update_mode(cell, Animation.UPDATE_DISCRETE)
		var time := 0.0
		for i in frames.get_frame_count(anim_name):
			var texture := frames.get_frame_texture(anim_name, i) as AtlasTexture
			# The sheet's file name says its page: ..._p1_... or ..._p2_...
			var on_page := 2 if texture.atlas.resource_path.contains("_p2_") else 1
			if i == 0:
				animation.track_insert_key(page, 0.0, on_page)
			animation.track_insert_key(cell, time, Vector2i(texture.region.position / 64.0))
			time += frames.get_frame_duration(anim_name, i) / frames.get_animation_speed(anim_name)
		animation.length = time
		if frames.get_animation_loop(anim_name):
			animation.loop_mode = Animation.LOOP_LINEAR
		library.add_animation(anim_name, animation)
	return library
