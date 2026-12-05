# SPDX-License-Identifier: MIT
class_name SafeArea
extends Control
## Keeps the control it is attached to inside the screen's safe area: the
## screen less the margin set in Options > Screen margin. A control that is
## only out of place is moved in; one that is too big is shrunk, and if it
## holds a ScrollContainer, the list inside scrolls in the room that is
## left. Some TVs cut off the edges of the picture, and this keeps the HUD
## and the menus clear of them.

# The control with no margin, as the scene lays it out: its rectangle on
# the screen and its four offsets.
var _home := Rect2()
var _home_offsets := PackedFloat32Array()
# The first ScrollContainer inside, if any, with its own smallest size and
# whether it scrolled sideways.
var _scroll: ScrollContainer = null
var _scroll_home := Vector2.ZERO
var _scroll_sideways := ScrollContainer.SCROLL_MODE_DISABLED


func _ready() -> void:
	Settings.applied.connect(fit)
	# The scene's layout is finished once this frame's nodes are all ready.
	_remember.call_deferred()


func _remember() -> void:
	_home = get_global_rect()
	_home_offsets = [offset_left, offset_top, offset_right, offset_bottom]
	var scrolls := find_children("*", "ScrollContainer", true, false)
	if not scrolls.is_empty():
		_scroll = scrolls[0] as ScrollContainer
		_scroll_home = _scroll.custom_minimum_size
		_scroll_sideways = _scroll.horizontal_scroll_mode
	fit()


## The part of the screen inside the margin.
static func safe_rect(screen: Vector2, margin: float) -> Rect2:
	var edge := (screen * margin).round()
	return Rect2(edge, screen - edge * 2.0)


## Puts the control inside the safe area, starting from where the scene
## laid it out.
func fit() -> void:
	if _home_offsets.is_empty():
		return
	var safe := safe_rect(get_viewport_rect().size, Settings.screen_margin)
	var fitted := Rect2(_home.position, _home.size.min(safe.size))
	fitted.position = fitted.position.clamp(safe.position, safe.end - fitted.size)
	if _scroll != null:
		# The list gives up what the control loses, and scrolls sideways
		# too if it lost width.
		var lost := _home.size - fitted.size
		_scroll.custom_minimum_size = (_scroll_home - lost).max(Vector2.ZERO)
		_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO if lost.x > 0.0 else _scroll_sideways
	# Offsets are measured from the anchors, which don't move: shift each
	# edge by as much as it moved.
	offset_left = _home_offsets[0] + fitted.position.x - _home.position.x
	offset_top = _home_offsets[1] + fitted.position.y - _home.position.y
	offset_right = _home_offsets[2] + fitted.end.x - _home.end.x
	offset_bottom = _home_offsets[3] + fitted.end.y - _home.end.y
