# SPDX-License-Identifier: MIT
class_name SeatPrompts
extends CanvasLayer
## A prompt beside each person's guest, in their own device's key or button:
## key set A's key, key set B's, or their controller's button in its own
## brand, whatever anyone pressed last. It follows the guest on the screen
## and fades once the player has pressed it. A CPU's guest has none. Where
## guests stand close, their prompts keep apart, and at the screen's right
## edge a prompt moves to the guest's other side. Its children are the four
## seats' PromptHints, Prompt1 to Prompt4.

## Where a prompt sits, from its guest's feet in the park's pixels: just
## right of the head, so it never covers the guest.
const BESIDE_HEAD := Vector2(10, -18)
## How long a prompt takes to fade once its player has pressed it, in
## seconds.
const FADE_TIME := 0.25

# Each seat's guest, by seat.
var _guests: Dictionary[int, Guest] = {}
# Each seat's fade, waiting for its guest's first shove.
var _fades: Dictionary[int, Tween] = {}


func _process(_delta: float) -> void:
	_place_all()


## Puts seat n's prompt beside its guest and shows it.
func follow(n: int, guest: Guest) -> void:
	_guests[n] = guest
	show_prompt(n)


## Shows seat n's prompt again, in the device the seat plays with now, as
## when another device takes the seat over. A CPU's seat shows none.
func show_prompt(n: int) -> void:
	var prompt := _prompt(n)
	prompt.device = Party.device(n)
	prompt.visible = Party.device(n) != PlayerInput.NOBODY
	prompt.modulate.a = 1.0
	if _fades.has(n):
		_fades[n].kill()
	if prompt.visible:
		# The tween waits for the guest's shove, then fades the prompt out and
		# hides it.
		var fade := prompt.create_tween()
		fade.tween_await(_guests[n].shoved)
		fade.tween_property(prompt, "modulate:a", 0.0, FADE_TIME)
		fade.tween_callback(prompt.hide)
		_fades[n] = fade
	_place_all()


# Puts each shown prompt's left edge beside its guest's head, centred on it
# from top to bottom, wherever the camera shows the guest. A prompt that
# would run off the screen's right edge goes on the head's other side, its
# right edge beside it. Then, from the top down, a prompt that overlaps one
# above it moves down below that one.
func _place_all() -> void:
	var right_edge := get_viewport().get_visible_rect().size.x
	var shown: Array[PromptHint] = []
	for n in _guests:
		var prompt := _prompt(n)
		if prompt.visible:
			var feet := _guests[n].get_global_transform_with_canvas()
			var beside := feet * BESIDE_HEAD
			if beside.x + prompt.size.x > right_edge:
				beside = feet * Vector2(-BESIDE_HEAD.x, BESIDE_HEAD.y) - Vector2(prompt.size.x, 0.0)
			prompt.position = (beside - Vector2(0.0, prompt.size.y / 2.0)).round()
			shown.append(prompt)
	shown.sort_custom(func(a: PromptHint, b: PromptHint) -> bool: return a.position.y < b.position.y)
	for i in shown.size():
		for above in shown.slice(0, i):
			if shown[i].get_rect().intersects(above.get_rect()):
				shown[i].position.y = above.get_rect().end.y


func _prompt(n: int) -> PromptHint:
	return get_node("Prompt%d" % (n + 1)) as PromptHint
