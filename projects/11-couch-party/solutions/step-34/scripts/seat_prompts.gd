# SPDX-License-Identifier: MIT
class_name SeatPrompts
extends CanvasLayer
## A prompt beside a person's guest, in their own device's key or button:
## key set A's key, key set B's, or their controller's button in its own
## brand, whatever anyone pressed last. It shows while the seat is asked to
## press, as the park asks the seat whose go it is to roll, follows the
## guest on the screen, and fades once the player has pressed. A CPU's
## guest has none. At the screen's right edge a prompt moves to the guest's
## other side. Its children are the four seats' PromptHints, Prompt1 to
## Prompt4.

## Where a prompt sits, from its guest's feet in the park's pixels: just
## right of the head, so it never covers the guest.
const BESIDE_HEAD := Vector2(10, -18)
## How long a prompt takes to fade once its player has pressed it, in
## seconds.
const FADE_TIME := 0.25

# Each seat's guest, by seat.
var _guests: Dictionary[int, Guest] = {}
# The seats asked to press, whose prompts show.
var _asked: Dictionary[int, bool] = {}
# Each seat's fade, while its prompt fades out.
var _fades: Dictionary[int, Tween] = {}


func _process(_delta: float) -> void:
	_place_all()


## Keeps seat n's guest for its prompt to follow. The prompt shows when the
## seat is asked to press.
func follow(n: int, guest: Guest) -> void:
	_guests[n] = guest


## Asks seat n to press: its prompt shows beside its guest.
func ask(n: int) -> void:
	_asked[n] = true
	show_prompt(n)


## Seat n has pressed: its prompt fades out and hides.
func done(n: int) -> void:
	_asked.erase(n)
	var prompt := _prompt(n)
	if prompt.visible:
		var fade := prompt.create_tween()
		fade.tween_property(prompt, "modulate:a", 0.0, FADE_TIME)
		fade.tween_callback(prompt.hide)
		_fades[n] = fade


## Shows seat n's prompt again, in the device the seat plays with now, as
## when another device takes the seat over, if the seat is asked to press.
## A CPU's seat shows none.
func show_prompt(n: int) -> void:
	var prompt := _prompt(n)
	if _fades.has(n):
		_fades[n].kill()
		_fades.erase(n)
	prompt.device = Party.device(n)
	prompt.visible = _asked.has(n) and Party.device(n) != PlayerInput.NOBODY
	prompt.modulate.a = 1.0
	_place_all()


# Puts each shown prompt's left edge beside its guest's head, centred on it
# from top to bottom, wherever the camera shows the guest. A prompt that
# would run off the screen's right edge goes on the head's other side, its
# right edge beside it.
func _place_all() -> void:
	var right_edge := get_viewport().get_visible_rect().size.x
	for n in _guests:
		var prompt := _prompt(n)
		if prompt.visible:
			var feet := _guests[n].get_global_transform_with_canvas()
			var beside := feet * BESIDE_HEAD
			if beside.x + prompt.size.x > right_edge:
				beside = feet * Vector2(-BESIDE_HEAD.x, BESIDE_HEAD.y) - Vector2(prompt.size.x, 0.0)
			prompt.position = (beside - Vector2(0.0, prompt.size.y / 2.0)).round()


func _prompt(n: int) -> PromptHint:
	return get_node("Prompt%d" % (n + 1)) as PromptHint
