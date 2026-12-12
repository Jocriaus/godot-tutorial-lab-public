# SPDX-License-Identifier: MIT
# Tests for Part 4 (steps 28 to 32): cooldowns and abilities.
# They reach the game only through paths, node names and dynamic calls, so this
# file loads in the project as it stands after any step.
extends Node

const FARM_SCENE := "res://scenes/farm.tscn"
const COOLDOWN := "res://scripts/cooldown.gd"


# Step 28: a cooldown of your own ---------------------------------------------

# tick() counts the wait down, emits ready once as it runs out, and never
# goes below 0; a cooldown that never started is ready.
func test_s28_cooldown_counts_down() -> Variant:
	var cooldown: RefCounted = (load(COOLDOWN) as GDScript).new(1.0)
	var fired := [0]
	cooldown.connect(&"ready", func() -> void: fired[0] += 1)
	var at_first: bool = cooldown.call(&"is_ready")
	cooldown.call(&"start")
	var started: bool = cooldown.call(&"is_ready")
	cooldown.call(&"tick", 0.4)
	cooldown.call(&"tick", 0.4)
	var midway: float = cooldown.get(&"time_left")
	var waiting: bool = not cooldown.call(&"is_ready") and fired[0] == 0
	cooldown.call(&"tick", 0.4)
	cooldown.call(&"tick", 0.4)
	var left: float = cooldown.get(&"time_left")
	var done: bool = cooldown.call(&"is_ready")
	if not at_first or started:
		return "a new cooldown should be ready, and not ready once started"
	if absf(midway - 0.2) > 0.0001 or not waiting:
		return "after 0.8 s of a 1 s wait, 0.2 s should be left and no ready yet, not %.3f" % midway
	if left != 0.0 or not done:
		return "the wait should end at 0, not %.3f" % left
	return "" if fired[0] == 1 else "ready should be emitted once, not %d times" % fired[0]


# The hoe rests 0.8 s from its swing and the can 1.2 s: used again before
# that, the tool does nothing; after, it works. Seeds have no cooldown.
func test_s28_tools_cool_down() -> Variant:
	_new_week()
	var farm := await _open_farm()
	var farmer := farm.get_node("World/Farmer") as Node2D
	farmer.call(&"place", Vector2(232, 300), "down")
	var cooldowns: Dictionary = farmer.get(&"cooldowns")
	farmer.call(&"use_tool")
	await Signal(farmer, &"tool_used")
	# The swing took 0.48 s: about 0.32 s of the hoe's wait is left.
	farmer.call(&"use_tool")
	var refused := not bool(farmer.get(&"busy"))
	var left: float = (cooldowns["hoe"] as RefCounted).get(&"time_left")
	await get_tree().create_timer(0.4).timeout
	farmer.call(&"use_tool")
	var again: bool = farmer.get(&"busy")
	# Waited for only if the swing started: a signal that never comes would
	# hold the test for ever.
	if again:
		await Signal(farmer, &"tool_used")
	# use_tool() goes on after the signal: let it finish before the farm goes.
	await get_tree().process_frame
	var durations := [(cooldowns["hoe"] as RefCounted).get(&"duration"), (cooldowns["can"] as RefCounted).get(&"duration")]
	var seeds_free := not cooldowns.has("seeds_turnip")
	_close(farm)
	if not refused or left < 0.2 or left > 0.4:
		return "the hoe used again 0.48 s after a swing should do nothing (%.2f s left)" % left
	if not again:
		return "once its 0.8 s are up, the hoe should swing again"
	if durations != [0.8, 1.2] or not seeds_free:
		return "the hoe should cool down 0.8 s and the can 1.2 s, the seeds not at all: %s" % [durations]
	return ""


# The cooldowns stop with the pause: the farmer ticks them, and a paused
# farmer doesn't.
func test_s28_pause_stops_cooldowns() -> Variant:
	_new_week()
	var farm := await _open_farm()
	var farmer := farm.get_node("World/Farmer") as Node2D
	var hoe: RefCounted = (farmer.get(&"cooldowns") as Dictionary)["hoe"]
	hoe.call(&"start")
	get_tree().paused = true
	await get_tree().create_timer(0.3, true).timeout
	var paused_left: float = hoe.get(&"time_left")
	get_tree().paused = false
	await get_tree().create_timer(0.3).timeout
	var running_left: float = hoe.get(&"time_left")
	_close(farm)
	if paused_left != 0.8:
		return "paused, the hoe's cooldown should wait at 0.8 s, not %.2f" % paused_left
	return "" if running_left < 0.6 else "unpaused, it should count down again (%.2f left)" % running_left


# Step 29: cooldown rings on the HUD ------------------------------------------

# progress() runs from 0 at the start of the wait to 1 when it is over; a
# cooldown that never started is full.
func test_s29_progress() -> Variant:
	var cooldown: RefCounted = (load(COOLDOWN) as GDScript).new(2.0)
	var at_first: float = cooldown.call(&"progress")
	cooldown.call(&"start")
	var started: float = cooldown.call(&"progress")
	cooldown.call(&"tick", 0.5)
	var quarter: float = cooldown.call(&"progress")
	cooldown.call(&"tick", 1.5)
	var full: float = cooldown.call(&"progress")
	if at_first != 1.0 or started != 0.0:
		return "progress() should be 1 before the start and 0 just after, not %.2f and %.2f" % [at_first, started]
	if absf(quarter - 0.25) > 0.0001 or full != 1.0:
		return "half a second of two should be 0.25 and the end 1, not %.2f and %.2f" % [quarter, full]
	return ""


# The hoe's and the can's slots get a ring that fills clockwise from the
# ring sheet and a flash, both hidden while the tool is ready; the seeds,
# which never cool down, get neither.
func test_s29_rings_on_tools() -> Variant:
	_new_week()
	var farm := await _open_farm()
	var tools := farm.get_node("HUD/Tools")
	var problem := ""
	for tool in ["hoe", "can"]:
		var ring := tools.get_node_or_null(tool + "/Ring") as TextureProgressBar
		var flash := tools.get_node_or_null(tool + "/Flash") as TextureRect
		if ring == null or flash == null:
			problem = "the %s's slot should have a Ring (TextureProgressBar) and a Flash" % tool
			break
		if ring.fill_mode != TextureProgressBar.FILL_CLOCKWISE or ring.max_value != 1.0 or ring.step != 0.0:
			problem = "the %s's ring should fill clockwise from 0 to 1 in any steps" % tool
			break
		if (ring.texture_progress as AtlasTexture).region != Rect2(72, 0, 24, 24) or (ring.texture_under as AtlasTexture).region != Rect2(48, 0, 24, 24):
			problem = "the %s's ring should use ring_progress and ring_under from hud_rings.png" % tool
			break
		if ring.visible or flash.visible:
			problem = "a ready %s should show no ring and no flash" % tool
			break
	for tool in ["seeds_turnip", "seeds_bean", "seeds_pumpkin"]:
		if problem == "" and tools.get_node_or_null(tool + "/Ring") != null:
			problem = "%s has no cooldown, so no ring" % tool
	_close(farm)
	return problem


# While the hoe cools down its ring shows and fills with the wait; when it
# is over the ring goes, the flash lights and fades, and the blip plays.
func test_s29_ring_fills_and_flashes() -> Variant:
	_new_week()
	var farm := await _open_farm()
	var farmer := farm.get_node("World/Farmer") as Node2D
	var hoe: RefCounted = (farmer.get(&"cooldowns") as Dictionary)["hoe"]
	var ring := farm.get_node("HUD/Tools/hoe/Ring") as TextureProgressBar
	var flash := farm.get_node("HUD/Tools/hoe/Flash") as TextureRect
	hoe.call(&"start")
	hoe.set(&"time_left", 0.4)
	for i in 2:
		await get_tree().process_frame
	var showing := ring.visible
	var value := ring.value
	var progress: float = hoe.call(&"progress")
	# Connected after the HUD's own handler, so it looks just after it: the
	# blip is shorter than a frame.
	var sound := farm.get_node("HUD/ReadySound") as AudioStreamPlayer
	var seen := [false, false]
	hoe.connect(&"ready", func() -> void:
		seen[0] = flash.visible and flash.modulate.a > 0.5
		seen[1] = sound.playing)
	await Signal(hoe, &"ready")
	# process_frame comes before the frame's _process(): wait two, so the
	# HUD has looked at least once.
	for i in 2:
		await get_tree().process_frame
	var flashed: bool = seen[0]
	var blip: bool = seen[1]
	var ring_gone := not ring.visible
	await get_tree().create_timer(0.6).timeout
	var faded := not flash.visible
	_close(farm)
	if not showing or absf(value - progress) > 0.05 or value < 0.4:
		return "with 0.4 s of 0.8 s left the ring should show about half full, not %.2f" % value
	if not ring_gone or not flashed or not blip:
		return "a ready hoe should hide its ring, flash and blip"
	return "" if faded else "the flash should fade and hide within 0.4 s"


# Prompts beside the tool bar show the buttons that step through it, as the
# keyboard's keys or the controller's, whichever was used last.
func test_s29_tool_bar_prompts() -> Variant:
	_new_week()
	var farm := await _open_farm()
	var previous := farm.get_node_or_null("HUD/PreviousHint")
	var next := farm.get_node_or_null("HUD/NextHint")
	var actions := []
	if previous != null and next != null:
		actions = [previous.get(&"action"), next.get(&"action")]
	var left_of := previous != null and next != null and 			(previous as Control).get_global_rect().end.x <= (farm.get_node("HUD/Tools") as Control).get_global_rect().position.x and 			(next as Control).get_global_rect().position.x >= (farm.get_node("HUD/Tools") as Control).get_global_rect().end.x
	_close(farm)
	if actions != [&"previous_tool", &"next_tool"]:
		return "the HUD should have a PreviousHint for previous_tool and a NextHint for next_tool, not %s" % [actions]
	return "" if left_of else "PreviousHint should sit left of the tool bar and NextHint right of it"


# Step 30: Sprint and Keen Eye -------------------------------------------------

# Sprint doubles the walking speed for 1.5 s and then cools down for 6 s:
# pressed again meanwhile, it buzzes and does nothing.
func test_s30_sprint() -> Variant:
	_new_week()
	var farm := await _open_farm()
	var farmer := farm.get_node("World/Farmer") as CharacterBody2D
	farmer.call(&"place", Vector2(232, 300), "down")
	var walk := await _speed(farmer)
	farmer.call(&"use_ability", "sprint")
	var sprint := await _speed(farmer)
	var active: bool = farmer.call(&"is_active", "sprint")
	await get_tree().create_timer(1.6).timeout
	var after := await _speed(farmer)
	farmer.call(&"use_ability", "sprint")
	var buzzed := (farmer.get_node("DeniedSound") as AudioStreamPlayer).playing
	var again: bool = farmer.call(&"is_active", "sprint")
	var cooldown: RefCounted = (farmer.get(&"cooldowns") as Dictionary)["sprint"]
	var left: float = cooldown.get(&"time_left")
	_close(farm)
	if absf(walk - 64.0) > 0.5 or absf(sprint - 128.0) > 0.5 or not active:
		return "walking should be 64 px/s and sprinting 128, not %.1f and %.1f" % [walk, sprint]
	if absf(after - 64.0) > 0.5:
		return "after 1.5 s the sprint should end (%.1f px/s)" % after
	if again or not buzzed:
		return "sprint used again while cooling down should buzz and do nothing"
	return "" if left > 4.0 and left < 4.6 else "1.6 s after the sprint, 4.4 s of its 6 s should be left, not %.2f" % left


# Keen Eye lights the glow on the forage and closed chests within 8 tiles
# (128 px) of the farmer, and on none further off, until it wears off 8 s
# later; then it cools down 40 s.
func test_s30_keen_eye() -> Variant:
	_new_week()
	_game().call(&"set_seed_text", "MEADOW")
	var farm := await _open_farm()
	var farmer := farm.get_node("World/Farmer") as Node2D
	var things := get_tree().get_nodes_in_group(&"keen")
	if things.size() < 4:
		_close(farm)
		return "MEADOW's first morning should put forage and chests in the keen group, not %d things" % things.size()
	var first := things[0] as Node2D
	farmer.call(&"place", first.global_position + Vector2(20, 0), "left")
	farmer.call(&"use_ability", "keen_eye")
	await get_tree().process_frame
	var wrong := []
	var near := 0
	for thing: Node2D in things:
		var close := thing.global_position.distance_to(farmer.global_position) <= 128.0
		near += 1 if close else 0
		if (thing.get_node("Glow") as CanvasItem).visible != close:
			wrong.append(thing.name)
	var lasting: RefCounted = (farmer.get(&"lasting") as Dictionary)["keen_eye"]
	var lasts: float = lasting.get(&"duration")
	var cools: float = ((farmer.get(&"cooldowns") as Dictionary)["keen_eye"] as RefCounted).get(&"duration")
	lasting.set(&"time_left", 0.05)
	await Signal(farmer, &"ability_ended")
	# The signal comes from inside the farmer's _physics_process(): let that
	# finish before the farm is freed.
	await get_tree().process_frame
	var still_lit := things.filter(func(thing: Node) -> bool: return (thing.get_node("Glow") as CanvasItem).visible)
	_close(farm)
	if near == 0 or not wrong.is_empty():
		return "only the things within 128 px should glow: %s are wrong" % [wrong]
	if lasts != 8.0 or cools != 40.0:
		return "Keen Eye should last 8 s and cool down 40 s, not %.1f and %.1f" % [lasts, cools]
	return "" if still_lit.is_empty() else "when Keen Eye ends every glow should go out"


# Each ability has a slot by the tool bar with its button above it and a
# ring; the slot lights while the ability lasts.
func test_s30_ability_slots() -> Variant:
	_new_week()
	var farm := await _open_farm()
	var farmer := farm.get_node("World/Farmer") as Node2D
	var problem := ""
	for ability: String in ["sprint", "keen_eye"]:
		var column := farm.get_node_or_null("HUD/Abilities/" + ability)
		if column == null:
			problem = "HUD/Abilities should have a column for %s" % ability
			break
		var hint := column.get_child(0)
		var slot := column.get_child(1) as TextureRect
		if hint.get(&"action") != StringName(ability) or slot.get_node_or_null("Ring") == null:
			problem = "the %s column should hold a prompt for its action over a slot with a ring" % ability
			break
	if problem == "":
		var slot := farm.get_node("HUD/Abilities/sprint").get_child(1) as TextureRect
		farmer.call(&"use_ability", "sprint")
		await get_tree().process_frame
		var lit := (slot.texture as AtlasTexture).region == Rect2(24, 0, 24, 24)
		var ring_on := (slot.get_node("Ring") as CanvasItem).visible
		if not lit or not ring_on:
			problem = "a sprint should light its slot and show its ring"
	_close(farm)
	return problem


# A tool used while it cools down buzzes, as an ability does.
func test_s30_tool_buzzes() -> Variant:
	_new_week()
	var farm := await _open_farm()
	var farmer := farm.get_node("World/Farmer") as Node2D
	((farmer.get(&"cooldowns") as Dictionary)["hoe"] as RefCounted).call(&"start")
	farmer.call(&"use_tool")
	var buzzed := (farmer.get_node("DeniedSound") as AudioStreamPlayer).playing
	var swung: bool = farmer.get(&"busy")
	_close(farm)
	return "" if buzzed and not swung else "the hoe used while cooling should buzz and not swing"


# Step 31: Keen Eye in blue and red ---------------------------------------------

# The look is saved in settings.cfg as display/keen_look and read back, and
# the Options button steps through Glow and Blue and red.
func test_s31_look_saved() -> Variant:
	var settings := get_tree().root.get_node("Settings")
	var before: int = settings.get(&"keen_look")
	settings.set(&"keen_look", 1)
	settings.call(&"save_settings")
	var config := ConfigFile.new()
	config.load(settings.get(&"path"))
	var saved: Variant = config.get_value("display", "keen_look", null)
	settings.set(&"keen_look", 0)
	settings.call(&"load_settings")
	var loaded: int = settings.get(&"keen_look")
	settings.set(&"keen_look", 0)
	var options := (load("res://shell/options.tscn") as PackedScene).instantiate() as Control
	add_child(options)
	options.call(&"open")
	var button := options.get_node_or_null("Panel/Scroll/Menu/KeenLook") as Button
	var texts := []
	if button != null:
		texts.append(button.text)
		button.pressed.emit()
		texts.append(button.text)
		button.pressed.emit()
		texts.append(button.text)
	_close(options)
	settings.set(&"keen_look", before)
	settings.call(&"save_settings")
	if saved != 1 or loaded != 1:
		return "Blue and red should be saved as display/keen_look 1 and read back, not %s and %d" % [saved, loaded]
	if texts != ["Keen Eye: Glow", "Keen Eye: Blue and red", "Keen Eye: Glow"]:
		return "Options should have a KeenLook button stepping through Glow and Blue and red: %s" % [texts]
	return ""


# With Glow, Keen Eye lights the glows and the blue never spreads.
func test_s31_glow_has_no_blue() -> Variant:
	var settings := get_tree().root.get_node("Settings")
	settings.set(&"keen_look", 0)
	var farm := await _keen_farm()
	var farmer := farm.get_node("World/Farmer") as Node2D
	farmer.call(&"use_ability", "keen_eye")
	await get_tree().create_timer(0.6).timeout
	var radius: float = farm.get(&"keen_radius")
	var glows := 0
	var marked := 0
	for thing: Node2D in get_tree().get_nodes_in_group(&"keen"):
		glows += 1 if (thing.get_node("Glow") as CanvasItem).visible else 0
		marked += 1 if thing.get_node("Sprite").call(&"get_instance_shader_parameter", &"keen_found") == true else 0
	_close(farm)
	if radius != 0.0 or marked != 0:
		return "with Glow the blue should stay at 0 and nothing be marked red (%.1f, %d marked)" % [radius, marked]
	return "" if glows > 0 else "with Glow the things in range should glow"


# With Blue and red the World draws with the Keen Eye shader, every sprite
# and tile layer in it using the World's material and the HUD not; the blue
# spreads from the farmer past the screen's corners in 0.5 s, the things in
# range (and only they) are marked red and drawn above the trees with no
# glow, and when Keen Eye ends the blue draws back to 0 and the marks go.
func test_s31_blue_and_red() -> Variant:
	var settings := get_tree().root.get_node("Settings")
	settings.set(&"keen_look", 1)
	var farm := await _keen_farm()
	var farmer := farm.get_node("World/Farmer") as Node2D
	var world := farm.get_node("World") as CanvasItem
	var shader := (world.material as ShaderMaterial).shader if world.material is ShaderMaterial else null
	var drawn := _canvas_items(world).filter(func(item: CanvasItem) -> bool: return item != world)
	var not_using := drawn.filter(func(item: CanvasItem) -> bool: return not item.use_parent_material)
	var hud_using := _canvas_items(farm.get_node("HUD")).filter(func(item: CanvasItem) -> bool:
			return item.use_parent_material or item.material != null)
	farmer.call(&"use_ability", "keen_eye")
	await get_tree().create_timer(0.25).timeout
	var halfway: float = farm.get(&"keen_radius")
	await get_tree().create_timer(0.35).timeout
	var full: float = farm.get(&"keen_radius")
	var wrong := []
	for thing: Node2D in get_tree().get_nodes_in_group(&"keen"):
		var found := thing.global_position.distance_to(farmer.global_position) <= 128.0
		var marked: bool = thing.get_node("Sprite").call(&"get_instance_shader_parameter", &"keen_found") == true
		if marked != found or (thing.z_index == 10) != found or (thing.get_node("Glow") as CanvasItem).visible:
			wrong.append(thing.name)
	var lasting: RefCounted = (farmer.get(&"lasting") as Dictionary)["keen_eye"]
	lasting.set(&"time_left", 0.05)
	await Signal(farmer, &"ability_ended")
	await get_tree().process_frame
	var still_out: float = farm.get(&"keen_radius")
	await get_tree().create_timer(0.6).timeout
	var back: float = farm.get(&"keen_radius")
	var left_marked := get_tree().get_nodes_in_group(&"keen").filter(func(thing: Node2D) -> bool:
			return thing.z_index != 0 or thing.get_node("Sprite").call(&"get_instance_shader_parameter", &"keen_found") == true)
	_close(farm)
	settings.set(&"keen_look", 0)
	if shader == null or shader.resource_path != "res://shaders/keen.gdshader":
		return "the World's material should be a ShaderMaterial with shaders/keen.gdshader"
	if drawn.size() < 10 or not not_using.is_empty():
		return "every CanvasItem in the World should use its parent's material: %s don't" % [not_using.map(func(item: Node) -> String: return item.name)]
	if not hud_using.is_empty():
		return "the HUD should draw without the shader"
	if halfway <= 0.0 or halfway >= 370.0 or full != 370.0:
		return "the blue should spread from 0 to 370 px in 0.5 s (%.1f at 0.25 s, %.1f at 0.6 s)" % [halfway, full]
	if not wrong.is_empty():
		return "only the things within 128 px should be marked red and lifted, without a glow: %s are wrong" % [wrong]
	if still_out <= 0.0 or back != 0.0:
		return "when Keen Eye ends the blue should draw back to 0 over 0.5 s (%.1f, then %.1f)" % [still_out, back]
	return "" if left_marked.is_empty() else "once the blue is back, no thing should stay marked"


# A map come into during Keen Eye turns blue too: its nodes use the World's
# material, and the blue stays out.
func test_s31_inside_turns_blue() -> Variant:
	var settings := get_tree().root.get_node("Settings")
	settings.set(&"keen_look", 1)
	_new_week()
	var farm := await _open_farm()
	var farmer := farm.get_node("World/Farmer") as Node2D
	farmer.call(&"use_ability", "keen_eye")
	(farm.get(&"map") as Node).emit_signal(&"door_entered", "farmhouse_inside", &"front")
	await get_tree().create_timer(0.9).timeout
	var inside := farm.get(&"map") as Node
	var name_inside := inside.name
	var not_using := _canvas_items(inside).filter(func(item: CanvasItem) -> bool: return not item.use_parent_material)
	var radius: float = farm.get(&"keen_radius")
	_close(farm)
	settings.set(&"keen_look", 0)
	if name_inside != "FarmhouseInside":
		return "the door should lead into FarmhouseInside, not %s" % name_inside
	if not not_using.is_empty():
		return "every CanvasItem of a map come into should use the World's material: %s don't" % [not_using.map(func(item: Node) -> String: return item.name)]
	return "" if radius == 370.0 else "the blue should stay out inside (%.1f)" % radius


# Step 32: game time or real time ----------------------------------------------

# fast_forward is Tab and the right stick's click, listed in Options.
func test_s32_fast_forward_action() -> Variant:
	if not InputMap.has_action(&"fast_forward"):
		return "the Input Map needs a fast_forward action"
	var keys := []
	var buttons := []
	for event in InputMap.action_get_events(&"fast_forward"):
		if event is InputEventKey:
			keys.append((event as InputEventKey).physical_keycode)
		elif event is InputEventJoypadButton:
			buttons.append((event as InputEventJoypadButton).button_index)
	if keys != [KEY_TAB] or buttons != [JOY_BUTTON_RIGHT_STICK]:
		return "fast_forward should be Tab and the right stick's click, not %s and %s" % [keys, buttons]
	var listed: Dictionary = get_tree().root.get_node("Settings").get(&"REMAPPABLE")
	return "" if listed.has(&"fast_forward") else "fast_forward should be in Settings.REMAPPABLE"


# Held in a test build, fast_forward makes Engine.time_scale 8 and the clock
# runs 8 times faster; let go, or paused, the speed is 1 again.
func test_s32_fast_forward() -> Variant:
	_new_week()
	var farm := await _open_farm()
	_game().set(&"running", true)
	var minute_before: float = _game().call(&"minute")
	Input.action_press(&"fast_forward")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var fast_scale := Engine.time_scale
	var minute_fast: float = _game().call(&"minute")
	get_tree().paused = true
	await get_tree().process_frame
	var paused_scale := Engine.time_scale
	get_tree().paused = false
	Input.action_release(&"fast_forward")
	for i in 2:
		await get_tree().process_frame
	var after_scale := Engine.time_scale
	var minute_after: float = _game().call(&"minute")
	await get_tree().create_timer(0.5, true, false, true).timeout
	var minute_slow: float = _game().call(&"minute")
	_close(farm)
	_game().set(&"running", false)
	Engine.time_scale = 1.0
	if fast_scale != 8.0 or paused_scale != 1.0 or after_scale != 1.0:
		return "time_scale should be 8 held, 1 paused and 1 let go, not %.1f, %.1f, %.1f" % [fast_scale, paused_scale, after_scale]
	var fast := minute_fast - minute_before
	var slow := minute_slow - minute_after
	return "" if fast > slow * 5.0 else "the clock should run about 8 times faster held (%.1f to %.1f minutes in 0.5 s)" % [slow, fast]


# Saved, an ability's cooldown keeps the seconds it had left; a new week
# starts with none.
func test_s32_cooldowns_saved() -> Variant:
	_new_week()
	var farm := await _open_farm()
	var cooldowns: Dictionary = (farm.get_node("World/Farmer") as Node).get(&"cooldowns")
	(cooldowns["sprint"] as RefCounted).call(&"start")
	(cooldowns["keen_eye"] as RefCounted).call(&"start")
	(cooldowns["keen_eye"] as RefCounted).set(&"time_left", 30.0)
	var saved: bool = _saves().call(&"save_run") == OK
	_close(farm)
	var loaded: bool = _saves().call(&"load_run", 1)
	farm = await _open_farm()
	cooldowns = (farm.get_node("World/Farmer") as Node).get(&"cooldowns")
	var sprint: float = (cooldowns["sprint"] as RefCounted).get(&"time_left")
	var keen: float = (cooldowns["keen_eye"] as RefCounted).get(&"time_left")
	_close(farm)
	_new_week()
	farm = await _open_farm()
	cooldowns = (farm.get_node("World/Farmer") as Node).get(&"cooldowns")
	var fresh: float = (cooldowns["keen_eye"] as RefCounted).get(&"time_left")
	_close(farm)
	if not saved or not loaded:
		return "the save didn't write and load"
	if absf(sprint - 6.0) > 0.2 or absf(keen - 30.0) > 0.2:
		return "after Continue, Sprint should have about 6 s left and Keen Eye 30, not %.2f and %.2f" % [sprint, keen]
	return "" if fresh == 0.0 else "a new week should start with Keen Eye ready, not %.2f s left" % fresh


# Helpers ----------------------------------------------------------------------

func _game() -> Node:
	return get_tree().root.get_node("Game")


func _saves() -> Node:
	return get_tree().root.get_node("Saves")


func _new_week() -> void:
	_saves().call(&"new_run", 1)
	_game().set(&"running", false)


func _open_farm() -> Node2D:
	var farm := (load(FARM_SCENE) as PackedScene).instantiate() as Node2D
	add_child(farm)
	for i in 2:
		await get_tree().physics_frame
	await get_tree().process_frame
	return farm


# Presses and releases an action as a key would, through the input system.
func _press(action: StringName) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)
	await get_tree().process_frame
	event = InputEventAction.new()
	event.action = action
	event.pressed = false
	Input.parse_input_event(event)
	await get_tree().process_frame


# MEADOW's first morning, the farmer between two of its forage.
func _keen_farm() -> Node2D:
	_new_week()
	_game().call(&"set_seed_text", "MEADOW")
	var farm := await _open_farm()
	(farm.get_node("World/Farmer") as Node2D).call(&"place", Vector2(770, 400), "left")
	await get_tree().process_frame
	return farm


# A node and every CanvasItem under it.
func _canvas_items(node: Node) -> Array[CanvasItem]:
	var found: Array[CanvasItem] = []
	if node is CanvasItem:
		found.append(node as CanvasItem)
	for child in node.get_children():
		found.append_array(_canvas_items(child))
	return found


# How fast the farmer walks right, in pixels a second: move_right held for
# two physics frames, then let go.
func _speed(farmer: CharacterBody2D) -> float:
	Input.action_press(&"move_right")
	for i in 2:
		await get_tree().physics_frame
	var speed := farmer.velocity.length()
	Input.action_release(&"move_right")
	await get_tree().physics_frame
	return speed


func _close(node: Node) -> void:
	if is_instance_valid(node):
		if get_tree().current_scene == node:
			get_tree().current_scene = null
		node.free()
