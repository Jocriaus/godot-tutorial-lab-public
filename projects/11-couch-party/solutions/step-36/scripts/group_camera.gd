# SPDX-License-Identifier: MIT
class_name GroupCamera
extends Camera2D
## A camera that keeps a whole crowd on the screen: it sits at the middle of
## them all and zooms out, a step at a time, as they spread apart. Each step
## keeps a whole number of the window's pixels for each pixel of the art, so
## the art stays crisp: in a 1280 by 720 window, 4, 3 or 2, zooms of 1, 0.75
## and 0.5. The zoom moves quickly from one step to the next. The camera's
## limits hold it inside the arena. It can follow one of the crowd alone, as
## the guest walking round the board.

## The smallest zoom, the last step. An arena is made to fit the screen at
## it, so a crowd anywhere in it always fits.
const MIN_ZOOM := 0.5
## Room kept round the crowd's feet, in the arena's pixels: their height and
## a little more above, a little to each side and below.
const ROOM_LEFT := 16.0
const ROOM_TOP := 40.0
const ROOM_RIGHT := 16.0
const ROOM_BOTTOM := 12.0
## How much room to spare on every side the crowd needs before the camera
## zooms in again, so the zoom doesn't flicker as someone walks to and fro.
const STAY := 16.0
## How fast the zoom moves to a new step, in zoom a second: from 1 to 0.5
## in a quarter of a second.
const ZOOM_SPEED := 2.0

## The node whose children the camera keeps on the screen: the park's
## Guests. A hidden child is left out.
@export var crowd: Node2D

## One node to keep on the screen on its own, such as the guest walking
## round the board, or null to keep the whole crowd.
var focus: Node2D

# The step the camera is at, or moving to: 0 until the first frame.
var _step := 0.0


func _process(delta: float) -> void:
	var shown: Array[Node2D] = []
	if focus != null:
		shown.append(focus)
	else:
		for child in crowd.get_children():
			var one := child as Node2D
			if one != null and one.visible:
				shown.append(one)
	if shown.is_empty():
		return
	var box := Rect2(shown[0].global_position, Vector2.ZERO)
	for one in shown:
		box = box.expand(one.global_position)
	box = box.grow_individual(ROOM_LEFT, ROOM_TOP, ROOM_RIGHT, ROOM_BOTTOM)
	# Whole pixels of the arena, so its art lines up with the window's.
	global_position = box.get_center().round()
	var step := _fitting_step(box.size)
	# Zooming in, the crowd must fit with room to spare.
	if _step > 0.0 and step > _step:
		step = maxf(_fitting_step(box.grow(STAY).size), _step)
	if _step == 0.0:
		# The first frame: no zoom to come from.
		zoom = Vector2(step, step)
	_step = step
	if zoom.x != _step:
		var z := move_toward(zoom.x, _step, ZOOM_SPEED * delta)
		zoom = Vector2(z, z)
	# Moves the view now, rather than once every node has had its _process,
	# so the nodes after the camera, such as the prompts, see this frame's.
	force_update_scroll()


## The zooms the camera may use in this window, largest first.
func zoom_steps() -> Array[float]:
	# The window's pixels for each pixel of the 320 by 180 screen: 4 in a
	# 1280 by 720 window, 6 in a 1920 by 1080 one.
	var window_scale := roundi(get_viewport().get_stretch_transform().get_scale().x)
	return steps_for(maxi(window_scale, 1))


## The zooms the camera may use, largest first, where the window shows each
## pixel of the 320 by 180 screen as window_scale of its own each way: every
## zoom from 1 down to MIN_ZOOM that keeps a whole number of the window's
## pixels for each pixel of the art, and MIN_ZOOM last even where it
## doesn't, so the whole arena can always fit.
static func steps_for(window_scale: int) -> Array[float]:
	var steps: Array[float] = []
	for pixels in range(window_scale, 0, -1):
		var step := float(pixels) / window_scale
		if step < MIN_ZOOM:
			break
		steps.append(step)
	if steps[-1] > MIN_ZOOM:
		steps.append(MIN_ZOOM)
	return steps


# The largest step at which a box this size fits the screen, or the smallest
# step if none does.
func _fitting_step(box_size: Vector2) -> float:
	var view := get_viewport_rect().size
	var steps := zoom_steps()
	for step in steps:
		if box_size.x <= view.x / step and box_size.y <= view.y / step:
			return step
	return steps[-1]
