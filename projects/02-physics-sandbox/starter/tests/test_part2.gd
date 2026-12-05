# SPDX-License-Identifier: MIT
# Tests for Part 2 (steps 8 to 18): the catapult puzzle.
# Like test_part1.gd, they reach the game only through paths, node names and
# dynamic calls, so this file loads in the project as it stands after any step.
extends Node

const PLAY_SCENE := "res://scenes/play.tscn"
const YARD_SCENE := "res://scenes/yard.tscn"
const CART_SCENE := "res://scenes/cart.tscn"
const STONE_SCENE := "res://scenes/ball_stone.tscn"


# Step 8: launch with an impulse ------------------------------------------

func test_s08_stone_ball_scene() -> Variant:
	if not ResourceLoader.exists(STONE_SCENE):
		return "%s is missing" % STONE_SCENE
	var ball := (load(STONE_SCENE) as PackedScene).instantiate()
	var shapes := ball.find_children("*", "CollisionShape3D")
	var err := ""
	if not (ball is RigidBody3D):
		err = "the ball's root is a %s, expected a RigidBody3D" % ball.get_class()
	elif not is_equal_approx((ball as RigidBody3D).mass, 3.0):
		err = "the stone ball's mass is %.2f kg, expected 3" % (ball as RigidBody3D).mass
	elif shapes.is_empty() or not ((shapes[0] as CollisionShape3D).shape is SphereShape3D):
		err = "the ball needs a CollisionShape3D with a SphereShape3D"
	elif not ball.has_method(&"launch"):
		err = "the ball has no launch() (res://scripts/ball.gd)"
	ball.free()
	return err


# v = J / m: the speed changes at once, and a lighter ball goes faster.
func test_s08_impulse_sets_speed_at_once() -> Variant:
	var yard := (load(YARD_SCENE) as PackedScene).instantiate() as Node3D
	add_child(yard)
	var speeds: Array[float] = []
	for mass: float in [3.0, 0.5]:
		var ball := (load(STONE_SCENE) as PackedScene).instantiate() as RigidBody3D
		ball.mass = mass
		ball.position = Vector3(mass * 4.0, 5, 0)
		yard.add_child(ball)
		# Two physics frames, so the ball has been through a physics step:
		# GodotPhysics3D takes a new body's mass only then (step 18).
		await get_tree().physics_frame
		await get_tree().physics_frame
		ball.call(&"launch", Vector3(0, 0, -30))
		await get_tree().physics_frame
		speeds.append(-ball.linear_velocity.z)
	yard.free()
	if absf(speeds[0] - 10.0) > 0.5:
		return "a 3 kg ball given 30 N·s left at %.2f m/s, expected 10 (30 / 3)" % speeds[0]
	if speeds[1] < 50.0:
		return "the same impulse on 0.5 kg gave %.2f m/s, expected about 60 (30 / 0.5)" % speeds[1]
	return ""


func test_s08_cart_loads_a_frozen_ball() -> Variant:
	var yard := await _yard_with_cart(Vector3.ZERO)
	var cart := yard.get_node("Cart") as Node3D
	var balls := cart.find_children("*", "RigidBody3D", true, false)
	var err := ""
	if balls.size() != 1:
		err = "the cart holds %d balls, expected one in its cup" % balls.size()
	elif not (balls[0] as RigidBody3D).freeze:
		err = "the ball in the cup should be frozen until it is thrown"
	elif (balls[0] as Node).get_parent() != cart.get_node("Arm/Cup"):
		err = "the ball should be a child of Arm/Cup, so it rides along with the arm"
	yard.free()
	return err


# Holding fire fills the power over 1.2 s; letting go throws the ball along
# the arm at power x 50 N·s.
func test_s08_hold_fire_charges_then_throws() -> Variant:
	var yard := await _yard_with_cart(Vector3.ZERO)
	var cart := yard.get_node("Cart") as Node3D
	var thrown: Array[RigidBody3D] = []
	cart.connect(&"launched", func(ball: RigidBody3D) -> void: thrown.append(ball))
	Input.action_press(&"fire")
	await _wait_physics(36)
	var half: float = cart.get(&"power")
	await _wait_physics(54)
	var full: float = cart.get(&"power")
	Input.action_release(&"fire")
	for i in 30:
		await get_tree().physics_frame
		if not thrown.is_empty():
			break
	var err := ""
	if absf(half - 0.5) > 0.1:
		err = "after 0.6 s of fire the power is %.2f, expected about 0.5" % half
	elif not is_equal_approx(full, 1.0):
		err = "after 1.5 s of fire the power is %.2f, expected 1 (full)" % full
	elif thrown.is_empty():
		err = "letting go of fire didn't throw the ball (no launched signal)"
	else:
		await get_tree().physics_frame
		var velocity := thrown[0].linear_velocity
		var elevation := rad_to_deg(atan2(velocity.y, -velocity.z))
		if thrown[0].freeze or thrown[0].get_parent() == cart.get_node("Arm/Cup"):
			err = "the thrown ball must leave the cup and unfreeze"
		elif absf(velocity.length() - 50.0 / 3.0) > 0.9:
			err = "a full-power throw left at %.2f m/s, expected about 16.7 (50 N·s / 3 kg)" % velocity.length()
		elif absf(elevation - 45.0) > 3.0 or absf(velocity.x) > 0.1:
			err = "the ball left at %.1f degrees, expected straight ahead at the arm's 45" % elevation
		elif cart.get(&"power") != 0.0:
			err = "the power should drop back to 0 once the ball leaves"
	yard.free()
	return err


# When the ball settles (or after 6 s), the shot is over and a new ball loads.
func test_s08_next_ball_loads_after_the_shot() -> Variant:
	var yard := await _yard_with_cart(Vector3.ZERO)
	var cart := yard.get_node("Cart") as Node3D
	var over := [false]
	cart.connect(&"shot_over", func() -> void: over[0] = true)
	await _hold(&"fire", 20)
	for i in 420:
		await get_tree().physics_frame
		if over[0]:
			break
	var loaded := cart.get_node("Arm/Cup").find_children("*", "RigidBody3D", true, false)
	yard.free()
	if not over[0]:
		return "7 s after the throw, the cart never said the shot was over (shot_over)"
	if loaded.size() != 1:
		return "after the shot the cup holds %d balls, expected a new one" % loaded.size()
	return ""


func test_s08_hud_counts_shots_and_shows_power() -> Variant:
	var play := (load(PLAY_SCENE) as PackedScene).instantiate() as Node3D
	var hud := play.get_node_or_null("Hud")
	if hud == null:
		play.free()
		return "Play needs a Hud (res://scenes/hud.tscn)"
	add_child(play)
	await get_tree().process_frame
	var shots := hud.find_child("Shots", true, false) as Label
	var power := hud.find_child("Power", true, false) as Range
	var camera := get_viewport().get_camera_3d()
	var err := ""
	if shots == null or power == null:
		err = "the HUD needs a Shots label and a Power bar"
	elif shots.text.get_slice("/", 0) != "Shots 0":
		err = "the HUD starts at '%s', expected 'Shots 0'" % shots.text
	else:
		Input.action_press(&"fire")
		await _wait_physics(30)
		var charged := power.value
		Input.action_release(&"fire")
		await _wait_physics(40)
		if charged < 0.3:
			err = "after 0.5 s of fire the power bar shows %.2f, expected about 0.4" % charged
		elif shots.text.get_slice("/", 0) != "Shots 1":
			err = "after one throw the HUD shows '%s', expected 'Shots 1'" % shots.text
		elif camera.get(&"target") == play.get_node("Cart"):
			err = "the camera should follow the ball in flight, not the cart"
	play.free()
	return err


# Step 9: the aim preview -------------------------------------------------

func test_s09_preview_shows_while_charging() -> Variant:
	var yard := await _yard_with_cart(Vector3.ZERO)
	var preview := yard.get_node_or_null("Cart/Preview") as Node3D
	if preview == null:
		yard.free()
		return "the cart needs the aim preview (aim_preview.tscn), named Preview"
	var before := preview.visible
	Input.action_press(&"fire")
	await _wait_physics(20)
	var during := preview.visible
	var dots := preview.get_children().size()
	Input.action_release(&"fire")
	yard.free()
	if before:
		return "the preview should stay hidden until fire is held"
	if not during or dots < 10:
		return "holding fire should show the preview's dots (%d dots, shown %s)" % [dots, during]
	return ""


# With Linear Damp Mode Replace and Damp 0, nothing slows the ball in flight,
# so it lands where p(t) = p0 + v0 t + ½ g t² says: on the last dot.
func test_s09_ball_lands_on_the_last_dot() -> Variant:
	var result := await _throw_and_land(false)
	if result.is_empty():
		return "the thrown ball never landed"
	if result[0] > 0.5:
		return "the ball landed %.2f m from the preview's last dot, expected within 0.5" % result[0]
	return ""


# The lesson's other half: the project's default damping (0.1, Combine)
# slows the ball, and it lands short of the last dot.
func test_s09_default_damp_falls_short() -> Variant:
	var result := await _throw_and_land(true)
	if result.is_empty():
		return "the thrown ball never landed"
	if result[1] > -0.5:
		return "with the default damp the ball landed %.2f m past the last dot, expected short of it" % result[1]
	return ""


# Throws at 45 degrees and 5/6 power, with the default damping if asked.
# Returns how far from the last dot the ball came down, and how far past it
# (negative: short), or [] if it never landed.
func _throw_and_land(default_damp: bool) -> Array[float]:
	var yard := await _yard_with_cart(Vector3.ZERO)
	var cart := yard.get_node("Cart") as Node3D
	var preview := cart.get_node("Preview") as Node3D
	var thrown: Array[RigidBody3D] = []
	cart.connect(&"launched", func(ball: RigidBody3D) -> void: thrown.append(ball))
	if default_damp:
		var ball := cart.get_node("Arm/Cup").get_child(-1) as RigidBody3D
		ball.linear_damp_mode = RigidBody3D.DAMP_MODE_COMBINE
		ball.linear_damp = 0.0
	Input.action_press(&"fire")
	await _wait_physics(60)
	var dots := preview.get_children()
	var last := (dots[-1] as Node3D).global_position
	Input.action_release(&"fire")
	var result: Array[float] = []
	for i in 300:
		await get_tree().physics_frame
		if thrown.is_empty():
			continue
		var ball := thrown[0]
		if ball.linear_velocity.y < 0.0 and ball.global_position.y < 0.3:
			var landed := ball.global_position
			result = [Vector2(landed.x - last.x, landed.z - last.z).length(), last.z - landed.z]
			break
	yard.free()
	return result


# Step 10: a tower and a target: level 1 ----------------------------------

const TARGET_SCENE := "res://scenes/target.tscn"
const LEVEL_1 := "res://levels/level_1.tscn"


# A target that comes to rest half a metre or more below its start is down;
# one that starts on the ground never is.
func test_s10_target_dropped_is_down() -> Variant:
	if not ResourceLoader.exists(TARGET_SCENE):
		return "%s is missing" % TARGET_SCENE
	var yard := (load(YARD_SCENE) as PackedScene).instantiate() as Node3D
	var dropped := (load(TARGET_SCENE) as PackedScene).instantiate() as RigidBody3D
	var resting := (load(TARGET_SCENE) as PackedScene).instantiate() as RigidBody3D
	dropped.position = Vector3(0, 2, 0)
	resting.position = Vector3(3, 0.5, 0)
	yard.add_child(dropped)
	yard.add_child(resting)
	add_child(yard)
	var signalled := [false]
	if dropped.has_signal(&"knocked_down"):
		dropped.connect(&"knocked_down", func() -> void: signalled[0] = true)
	await _wait_physics(180)
	var err := ""
	if not dropped.is_in_group(&"targets"):
		err = "a target must put itself in the group targets"
	elif dropped.get(&"is_down") != true or not signalled[0]:
		err = "a target dropped from 2 m to the ground isn't down (is_down, knocked_down)"
	elif resting.get(&"is_down") != false:
		err = "a target resting where it started counts as down"
	yard.free()
	return err


func test_s10_untouched_tower_falls_asleep() -> Variant:
	var yard := (load(YARD_SCENE) as PackedScene).instantiate() as Node3D
	var level := (load(LEVEL_1) as PackedScene).instantiate() as Node3D
	yard.add_child(level)
	add_child(yard)
	var bodies := level.find_children("*", "RigidBody3D", true, false)
	await _wait_physics(180)
	var awake := bodies.filter(func(body: RigidBody3D) -> bool: return not body.sleeping)
	yard.free()
	if bodies.size() != 4:
		return "level 1 has %d bodies, expected three crates and a target" % bodies.size()
	if not awake.is_empty():
		return "%d bodies of the untouched tower are still awake after 3 s" % awake.size()
	return ""


func test_s10_a_hit_wakes_the_tower() -> Variant:
	var yard := (load(YARD_SCENE) as PackedScene).instantiate() as Node3D
	var level := (load(LEVEL_1) as PackedScene).instantiate() as Node3D
	yard.add_child(level)
	add_child(yard)
	await _wait_physics(180)
	var target := level.find_children("*", "RigidBody3D", true, false).filter(
			func(body: Node) -> bool: return body.is_in_group(&"targets"))[0] as RigidBody3D
	var asleep := target.sleeping
	var ball := (load(STONE_SCENE) as PackedScene).instantiate() as RigidBody3D
	ball.position = target.global_position + Vector3(0, 0, 3)
	yard.add_child(ball)
	ball.linear_velocity = Vector3(0, 0, -10)
	await _wait_physics(30)
	var woken := not target.sleeping or target.global_position.z < -18.2
	yard.free()
	if not asleep:
		return "the target should be asleep before the hit"
	if not woken:
		return "a ball hitting the sleeping target didn't wake it"
	return ""


func test_s10_camera_switches_to_the_tower_view() -> Variant:
	var play := _play_level(LEVEL_1)
	add_child(play)
	await get_tree().process_frame
	var follow := play.get_node("Camera") as Camera3D
	var err := ""
	if get_viewport().get_camera_3d() != follow:
		err = "the game should start with the follow camera, Camera"
	else:
		await _press(&"camera")
		var tower := get_viewport().get_camera_3d()
		if tower == null or not tower.is_in_group(&"tower_view"):
			err = "the camera action should switch to the level's camera in the group tower_view"
		else:
			await _press(&"camera")
			if get_viewport().get_camera_3d() != follow:
				err = "pressing camera again should switch back to the follow camera"
	play.free()
	return err


# The level's recorded solution: from x = 0 at 45 degrees, hold fire for 60
# physics frames (power 5/6). Step 17 replaces the banner with the end screen.
func test_s10_s16_level_1_solution_clears_it() -> Variant:
	var play := _play_level(LEVEL_1)
	add_child(play)
	await _wait_physics(60)
	var cart := play.get_node("Cart")
	cart.set(&"angle", 45.0)
	await _hold(&"fire", 60)
	var targets := get_tree().get_nodes_in_group(&"targets")
	var banner := play.find_child("Banner", true, false) as Control
	for i in 480:
		await get_tree().physics_frame
		if banner != null and banner.visible:
			break
	var up := targets.filter(func(target: Node) -> bool: return target.get(&"is_down") != true)
	var text := (banner.find_child("Text") as Label).text if banner != null else ""
	var shown := banner != null and banner.visible
	play.free()
	if targets.is_empty():
		return "the play scene has no targets (level 1, in the group targets)"
	if not up.is_empty():
		return "level 1's solution shot left %d target(s) up" % up.size()
	if not shown or text != "Level clear":
		return "with every target down the HUD should show the banner 'Level clear'"
	return ""


# Step 11: mass and gravity scale: level 2 --------------------------------

const GLIDER_SCENE := "res://scenes/ball_glider.tscn"
const LEVEL_2 := "res://levels/level_2.tscn"


func test_s11_glider_scene() -> Variant:
	if not ResourceLoader.exists(GLIDER_SCENE):
		return "%s is missing" % GLIDER_SCENE
	var glider := (load(GLIDER_SCENE) as PackedScene).instantiate()
	var stone := (load(STONE_SCENE) as PackedScene).instantiate()
	var err := ""
	if not (glider is RigidBody3D) or not glider.has_method(&"launch"):
		err = "the glider's root must be a RigidBody3D with ball.gd"
	elif not is_equal_approx((glider as RigidBody3D).mass, 1.5):
		err = "the glider's mass is %.2f kg, expected 1.5" % (glider as RigidBody3D).mass
	elif not is_equal_approx((glider as RigidBody3D).gravity_scale, 0.35):
		err = "the glider's gravity scale is %.2f, expected 0.35" % (glider as RigidBody3D).gravity_scale
	elif not is_equal_approx(glider.get(&"max_impulse"), 21.0):
		err = "the glider's max impulse is %s N·s, expected 21" % glider.get(&"max_impulse")
	elif glider.get(&"icon") == null or stone.get(&"icon") == null:
		err = "each ball needs an icon for the HUD (Ball's icon property)"
	glider.free()
	stone.free()
	return err


# Same power, same angle: with a third of the gravity, the glider flies further,
# and the preview, given its gravity scale, still shows where it lands.
func test_s11_gravity_scale_floats_the_glider_further() -> Variant:
	var stone := await _throw_ball(STONE_SCENE, 45.0, 30)
	var glider := await _throw_ball(GLIDER_SCENE, 45.0, 30)
	if stone.is_empty() or glider.is_empty():
		return "a ball thrown at 45 degrees never landed"
	if glider[0] < stone[0] * 1.5:
		return "the glider flew %.1f m and the stone ball %.1f m; the glider should go much further" % [glider[0], stone[0]]
	if glider[1] > 0.5:
		return "the glider landed %.2f m from the preview's last dot: does show_path get its gravity_scale?" % glider[1]
	return ""


func test_s11_next_ammo_swaps_the_ball() -> Variant:
	var play := _play_level(LEVEL_2)
	var loaded: Array[RigidBody3D] = []
	play.get_node("Cart").connect(&"ammo_changed", func(ball: RigidBody3D) -> void: loaded.append(ball))
	add_child(play)
	await _wait_physics(2)
	var icon := play.find_child("Ammo", true, false).find_child("Icon") as TextureRect
	var seen: Array[float] = []
	var icons_follow := true
	for press in 3:
		if loaded.is_empty():
			break
		seen.append(loaded[-1].mass)
		icons_follow = icons_follow and icon.texture == loaded[-1].get(&"icon")
		await _hold(&"next_ammo", 1)
	play.free()
	if seen != [3.0, 1.5, 3.0]:
		return "level 2 should start with the stone ball, and next_ammo swap it for the glider and back (masses seen: %s)" % [seen]
	if not icons_follow:
		return "the HUD's Ammo/Icon should show the icon of the ball in the cup"
	return ""


# Straight at the middle block of the near tower at each ball's full speed: the
# 3 kg stone ball knocks it out, the 1.5 kg glider barely moves it.
func test_s11_only_the_stone_ball_shifts_a_stone_block() -> Variant:
	var moved: Array[float] = []
	for scene: String in [STONE_SCENE, GLIDER_SCENE]:
		var yard := (load(YARD_SCENE) as PackedScene).instantiate() as Node3D
		var level := (load(LEVEL_2) as PackedScene).instantiate() as Node3D
		yard.add_child(level)
		add_child(yard)
		await _wait_physics(180)
		var block := level.get_node("NearTower/Stone2") as RigidBody3D
		var start := block.global_position
		var ball := (load(scene) as PackedScene).instantiate() as RigidBody3D
		ball.position = start + Vector3(0, 0, 3)
		ball.gravity_scale = 0.0
		yard.add_child(ball)
		ball.linear_velocity = Vector3(0, 0, -ball.get(&"max_impulse") / ball.mass)
		await _wait_physics(300)
		moved.append(block.global_position.distance_to(start))
		yard.free()
	if moved[0] < 1.0:
		return "the stone ball moved the 5 kg stone block %.2f m, expected it knocked out (over 1 m)" % moved[0]
	if moved[1] > 0.5:
		return "the glider moved the stone block %.2f m, expected it to bounce off (under 0.5 m)" % moved[1]
	return ""


func test_s11_far_tower_is_past_the_stone_balls_range() -> Variant:
	var level := (load(LEVEL_2) as PackedScene).instantiate() as Node3D
	var far := -(level.get_node("FarTower") as Node3D).position.z
	level.free()
	var stone := await _throw_ball(STONE_SCENE, 45.0, 90)
	if stone.is_empty():
		return "a full-power stone ball never landed"
	if stone[0] > far - 2.0:
		return "the stone ball's longest throw lands at %.1f m, too close to the far tower at %.1f m" % [stone[0], far]
	return ""


# The recorded solution: the stone ball at 35 degrees (57 frames) for the near
# tower, then the glider at 45 degrees (58 frames) for the far one.
func test_s11_s16_level_2_solution_clears_it() -> Variant:
	var play := _play_level(LEVEL_2)
	add_child(play)
	await _wait_physics(60)
	var cart := play.get_node("Cart")
	var over := [false]
	cart.connect(&"shot_over", func() -> void: over[0] = true)
	cart.set(&"angle", 35.0)
	await _hold(&"fire", 57)
	for i in 600:
		await get_tree().physics_frame
		if over[0]:
			break
	await _hold(&"next_ammo", 1)
	cart.set(&"angle", 45.0)
	await _hold(&"fire", 58)
	var targets := get_tree().get_nodes_in_group(&"targets")
	var banner := play.find_child("Banner", true, false) as Control
	for i in 720:
		await get_tree().physics_frame
		if banner.visible:
			break
	var up := targets.filter(func(target: Node) -> bool: return target.get(&"is_down") != true)
	var shown := banner.visible
	play.free()
	if targets.size() != 2:
		return "level 2 has %d targets, expected two" % targets.size()
	if not up.is_empty():
		return "level 2's solution shots left %d target(s) up" % up.size()
	if not shown:
		return "with both targets down the HUD should show 'Level clear'"
	return ""


# Step 12: friction and bounce: level 3 -----------------------------------

const RUBBER_SCENE := "res://scenes/ball_rubber.tscn"
const ICE_SCENE := "res://scenes/ice_block.tscn"
const CRATE_SCENE := "res://scenes/crate.tscn"
const LEVEL_3 := "res://levels/level_3.tscn"


func test_s12_rubber_ball_and_ice_block_scenes() -> Variant:
	for path: String in [RUBBER_SCENE, ICE_SCENE]:
		if not ResourceLoader.exists(path):
			return "%s is missing" % path
	var rubber := (load(RUBBER_SCENE) as PackedScene).instantiate() as RigidBody3D
	var ice := (load(ICE_SCENE) as PackedScene).instantiate() as RigidBody3D
	var bouncy := rubber.physics_material_override
	var slippery := ice.physics_material_override
	var err := ""
	if not rubber.has_method(&"launch") or rubber.get(&"icon") == null:
		err = "the rubber ball needs ball.gd and an icon, like the other balls"
	elif not is_equal_approx(rubber.mass, 2.0) or not is_equal_approx(rubber.get(&"max_impulse"), 33.0):
		err = "the rubber ball should be 2 kg with a Max Impulse of 33 N·s"
	elif bouncy == null or not is_equal_approx(bouncy.bounce, 0.8):
		err = "the rubber ball needs a Physics Material Override with Bounce 0.8"
	elif slippery == null or not is_equal_approx(slippery.friction, 0.05):
		err = "the ice block needs a Physics Material Override with Friction 0.05"
	rubber.free()
	ice.free()
	return err


# Dropped from 2 m onto the grass, the rubber ball (bounce 0.8) comes back up
# to 0.8² x 2 = 1.28 m; the stone ball (bounce 0) stays down.
func test_s12_rubber_bounces_the_stone_does_not() -> Variant:
	var heights: Array[float] = []
	for path: String in [RUBBER_SCENE, STONE_SCENE]:
		var yard := (load(YARD_SCENE) as PackedScene).instantiate() as Node3D
		add_child(yard)
		var ball := (load(path) as PackedScene).instantiate() as RigidBody3D
		ball.position = Vector3(0, 2.25, -10)
		yard.add_child(ball)
		var top := 0.0
		var bounced := false
		for i in 120:
			await get_tree().physics_frame
			bounced = bounced or ball.linear_velocity.y > 0.0
			if bounced:
				top = maxf(top, ball.global_position.y - 0.25)
		heights.append(top)
		yard.free()
	if heights[0] < 1.0:
		return "dropped from 2 m, the rubber ball came back up %.2f m, expected over 1" % heights[0]
	if heights[1] > 0.3:
		return "dropped from 2 m, the stone ball came back up %.2f m, expected under 0.3" % heights[1]
	return ""


# Both set moving at 3 m/s: the ice (friction 0.05) slides on, the crate
# (friction 1) stops almost at once.
func test_s12_ice_slides_further_than_a_crate() -> Variant:
	var slid: Array[float] = []
	for path: String in [ICE_SCENE, CRATE_SCENE]:
		var yard := (load(YARD_SCENE) as PackedScene).instantiate() as Node3D
		add_child(yard)
		var block := (load(path) as PackedScene).instantiate() as RigidBody3D
		block.position = Vector3(0, 0.5, -10)
		yard.add_child(block)
		await _wait_physics(30)
		block.apply_central_impulse(Vector3(0, 0, -3) * block.mass)
		await _wait_physics(240)
		slid.append(-10.0 - block.global_position.z)
		yard.free()
	if slid[0] < 3.0:
		return "an ice block set moving at 3 m/s slid %.2f m, expected over 3" % slid[0]
	if slid[1] > 1.0:
		return "a crate set moving at 3 m/s slid %.2f m, expected under 1" % slid[1]
	return ""


# The level's recorded solution banks the rubber ball off the wall behind the
# house. The same throw with the stone ball dies against the wall.
func test_s12_only_the_rubber_ball_banks_into_the_house() -> Variant:
	var down: Array[bool] = []
	for path: String in [STONE_SCENE, RUBBER_SCENE]:
		var yard := (load(YARD_SCENE) as PackedScene).instantiate() as Node3D
		var level := (load(LEVEL_3) as PackedScene).instantiate() as Node3D
		yard.add_child(level)
		var cart := (load(CART_SCENE) as PackedScene).instantiate() as Node3D
		yard.add_child(cart)
		add_child(yard)
		var balls: Array[PackedScene] = [load(path)]
		cart.call(&"use_ammo", balls)
		await _wait_physics(30)
		cart.set(&"angle", 35.0)
		await _hold(&"fire", 66)
		var target := level.get_node("House/Target")
		for i in 480:
			await get_tree().physics_frame
			if target.get(&"is_down") == true:
				break
		down.append(target.get(&"is_down") == true)
		yard.free()
	if down[0]:
		return "the stone ball knocked the target down: the roof and front wall should keep it out"
	if not down[1]:
		return "the rubber ball at 35 degrees (66 frames) should bank off the wall and knock the target down"
	return ""


# The recorded solution: next_ammo twice for the rubber ball, then 35 degrees,
# 66 frames.
func test_s12_s16_level_3_solution_clears_it() -> Variant:
	var play := _play_level(LEVEL_3)
	add_child(play)
	await _wait_physics(60)
	var cart := play.get_node("Cart")
	await _hold(&"next_ammo", 1)
	await _hold(&"next_ammo", 1)
	cart.set(&"angle", 35.0)
	await _hold(&"fire", 66)
	var banner := play.find_child("Banner", true, false) as Control
	for i in 600:
		await get_tree().physics_frame
		if banner.visible:
			break
	var shown := banner.visible
	var targets := get_tree().get_nodes_in_group(&"targets").size()
	play.free()
	if targets != 1:
		return "level 3 has %d targets, expected one, in the house" % targets
	if not shown:
		return "level 3's solution shot (rubber ball, 35 degrees, 66 frames) didn't clear it"
	return ""


# Step 13: impact sounds and collision layers -----------------------------

func test_s13_layers_are_named() -> Variant:
	var names: Array[String] = []
	for layer in range(1, 5):
		names.append(str(ProjectSettings.get_setting("layer_names/3d_physics/layer_%d" % layer, "")))
	if names != ["scenery", "blocks", "balls", "cart"]:
		return "3D physics layers 1-4 are named %s, expected scenery, blocks, balls, cart" % [names]
	return ""


# Layer bits: 1 scenery, 2 blocks, 4 balls, 8 cart. A body is pushed only by
# what its own mask lists, so the blocks list the balls.
func test_s13_bodies_sit_on_their_layers() -> Variant:
	for path: String in [CRATE_SCENE, "res://scenes/stone_block.tscn", ICE_SCENE, TARGET_SCENE]:
		var block := (load(path) as PackedScene).instantiate() as CollisionObject3D
		var layer := block.collision_layer
		var mask := block.collision_mask
		block.free()
		if layer != 2 or mask & 4 == 0:
			return "%s: a block goes on layer 2 (blocks) only, with balls in its mask" % path.get_file()
	for path: String in [STONE_SCENE, GLIDER_SCENE, RUBBER_SCENE]:
		var ball := (load(path) as PackedScene).instantiate() as CollisionObject3D
		var layer := ball.collision_layer
		var mask := ball.collision_mask
		ball.free()
		if layer != 4 or mask & 3 != 3 or mask & 8 != 0:
			return "%s: a ball goes on layer 3 (balls), its mask scenery and blocks, not the cart" % path.get_file()
	var cart := (load(CART_SCENE) as PackedScene).instantiate() as CollisionObject3D
	var err := ""
	if cart.collision_layer != 8 or cart.collision_mask & 3 != 3 or cart.collision_mask & 4 != 0:
		err = "the cart goes on layer 4 (cart), its mask scenery and blocks, not balls"
	cart.free()
	return err


# The preview's path ends at the first wall or block in its way, with the ring
# flat against it, and passes through a ball (layer 3) in the air.
func test_s13_preview_stops_at_a_wall_not_a_ball() -> Variant:
	var yard := await _yard_with_cart(Vector3.ZERO)
	var dots := yard.get_node("Cart/Preview").get_children()
	Input.action_press(&"fire")
	await _wait_physics(40)
	var ball_at := (dots[5] as Node3D).global_position
	var wall_z := (dots[12] as Node3D).global_position.z
	var ball := (load(STONE_SCENE) as PackedScene).instantiate() as RigidBody3D
	ball.freeze = true
	ball.position = ball_at
	yard.add_child(ball)
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	(shape.shape as BoxShape3D).size = Vector3(4, 8, 0.5)
	wall.add_child(shape)
	wall.position = Vector3(0, 4, wall_z - 0.25)
	yard.add_child(wall)
	await _wait_physics(2)
	var ring := dots[-1] as Node3D
	var end := ring.global_position
	var facing := ring.global_basis.y.normalized()
	Input.action_release(&"fire")
	yard.free()
	if absf(end.z - wall_z) > 0.3:
		return "the path should end at the wall (z %.1f), but its ring is at z %.1f" % [wall_z, end.z]
	if facing.dot(Vector3.BACK) < 0.9:
		return "the ring should lie flat against the wall (its up along the wall's normal, +Z)"
	return ""


func test_s13_each_ball_has_its_hit_sound() -> Variant:
	var expected := {STONE_SCENE: "sfx_hit_stone.wav", GLIDER_SCENE: "sfx_hit_wood.wav",
			RUBBER_SCENE: "sfx_bounce.wav"}
	for path: String in expected:
		var ball := (load(path) as PackedScene).instantiate()
		var player := ball.get_node_or_null("HitSound") as AudioStreamPlayer3D
		var stream := player.stream.resource_path.get_file() if player and player.stream else ""
		var bus := player.bus if player else &""
		ball.free()
		if stream != expected[path] or bus != &"SFX":
			return "%s needs a HitSound (AudioStreamPlayer3D) playing %s on the SFX bus" % [path.get_file(), expected[path]]
	return ""


# A stone ball dropped from 4 m sounds louder and higher than from 1 m; set
# down 5 cm above the grass, it makes no sound at all.
func test_s13_hits_are_louder_the_harder_they_are() -> Variant:
	var heard: Array = []
	for drop: float in [0.05, 1.0, 4.0]:
		var yard := (load(YARD_SCENE) as PackedScene).instantiate() as Node3D
		add_child(yard)
		var ball := (load(STONE_SCENE) as PackedScene).instantiate() as RigidBody3D
		ball.position = Vector3(0, 0.25 + drop, -10)
		yard.add_child(ball)
		var player := ball.get_node("HitSound") as AudioStreamPlayer3D
		var sound: Array[float] = []
		for i in 90:
			await get_tree().physics_frame
			if player.playing:
				sound = [player.volume_db, player.pitch_scale]
				break
		heard.append(sound)
		yard.free()
	if not heard[0].is_empty():
		return "a ball set down 5 cm above the grass made a sound; soft touches should be silent"
	if heard[1].is_empty() or heard[2].is_empty():
		return "a stone ball dropped onto the grass made no sound (HitSound, body_entered)"
	if heard[2][0] <= heard[1][0] or heard[2][1] <= heard[1][1]:
		return "a drop from 4 m should sound louder and higher than one from 1 m (volume %s, pitch %s)" % [
				[heard[1][0], heard[2][0]], [heard[1][1], heard[2][1]]]
	return ""


func test_s13_a_target_down_plays_its_sound() -> Variant:
	var yard := (load(YARD_SCENE) as PackedScene).instantiate() as Node3D
	var target := (load(TARGET_SCENE) as PackedScene).instantiate() as RigidBody3D
	target.position = Vector3(0, 2, 0)
	yard.add_child(target)
	add_child(yard)
	var player := target.get_node_or_null("DownSound") as AudioStreamPlayer3D
	var played := [false]
	target.connect(&"knocked_down", func() -> void: played[0] = player != null and player.playing)
	await _wait_physics(180)
	var has_sound := player != null and player.stream != null
	yard.free()
	if not has_sound:
		return "the target needs a DownSound (AudioStreamPlayer3D) playing sfx_target_down.wav"
	if not played[0]:
		return "the target should play its DownSound when it is knocked down"
	return ""


func test_s13_the_swing_plays_the_launch_sound() -> Variant:
	var yard := await _yard_with_cart(Vector3.ZERO)
	var player := yard.get_node_or_null("Cart/LaunchSound") as AudioStreamPlayer3D
	var has_sound := player != null and player.stream != null
	var before := has_sound and player.playing
	await _hold(&"fire", 20)
	var after := has_sound and player.playing
	yard.free()
	if not has_sound:
		return "the cart needs a LaunchSound (AudioStreamPlayer3D) playing sfx_launch.wav"
	if before or not after:
		return "letting go of fire should play the cart's LaunchSound as the arm swings"
	return ""


# Step 14: joints: level 4 ------------------------------------------------

const LEVEL_4 := "res://levels/level_4.tscn"


func test_s14_level_4_has_a_hinge_and_a_pin() -> Variant:
	var level := (load(LEVEL_4) as PackedScene).instantiate() as Node3D
	var hinge := level.get_node_or_null("Hinge") as HingeJoint3D
	var pin := level.get_node_or_null("Pin") as PinJoint3D
	var problem := ""
	if hinge == null:
		problem = "level 4 needs a HingeJoint3D named Hinge"
	elif not hinge.get_node_or_null(hinge.node_a) is StaticBody3D or hinge.get_node_or_null(hinge.node_b) != level.get_node_or_null("Gate"):
		problem = "the Hinge's Node A should be a hedge (StaticBody3D) and its Node B the Gate"
	elif not hinge.get_flag(HingeJoint3D.FLAG_USE_LIMIT):
		problem = "the Hinge's Angular Limit should be enabled"
	elif absf(rad_to_deg(hinge.get_param(HingeJoint3D.PARAM_LIMIT_LOWER))) > 0.5 \
			or absf(rad_to_deg(hinge.get_param(HingeJoint3D.PARAM_LIMIT_UPPER)) - 100.0) > 0.5:
		problem = "the Hinge's angular limits should be 0 and 100 degrees"
	elif pin == null:
		problem = "level 4 needs a PinJoint3D named Pin"
	elif pin.get_node_or_null(pin.node_a) != level.get_node_or_null("Frame") or pin.get_node_or_null(pin.node_b) != level.get_node_or_null("Log"):
		problem = "the Pin's Node A should be the Frame and its Node B the Log"
	elif (level.get(&"ammo") as Array).size() != 3:
		problem = "level 4 should offer all three balls"
	level.free()
	return problem


# A stone ball at 15 m/s into the gate's free end, from the cart's side and
# from behind: the gate swings away from the cart, never toward it, and never
# past 100 degrees (Jolt lets a joint overshoot its limit by a hair).
func test_s14_the_gate_stays_within_its_limits() -> Variant:
	var front := await _hit_gate(false)
	var back := await _hit_gate(true)
	if front[1] < 60.0:
		return "a hit from the cart's side should swing the gate well open (it reached %.0f degrees)" % front[1]
	if front[1] > 102.0 or back[1] > 102.0:
		return "the gate swung to %.0f degrees, past its 100 degree limit" % maxf(front[1], back[1])
	if front[0] < -2.0 or back[0] < -2.0:
		return "the gate swung %.0f degrees toward the cart: its lower limit is 0" % minf(front[0], back[0])
	return ""


# A stone ball into the log: the log swings at least 1 m, the pin keeps it
# 3.85 m below the beam the whole time, and each swing is smaller.
func test_s14_the_log_swings_and_returns_toward_rest() -> Variant:
	var yard := (load(YARD_SCENE) as PackedScene).instantiate() as Node3D
	var level := (load(LEVEL_4) as PackedScene).instantiate() as Node3D
	yard.add_child(level)
	add_child(yard)
	await _wait_physics(10)
	var log_body := level.get_node("Log") as Node3D
	var pin := (level.get_node("Pin") as Node3D).global_position
	var rest := log_body.global_position
	var ball := (load(STONE_SCENE) as PackedScene).instantiate() as RigidBody3D
	ball.position = Vector3(0, 2.5, -17)
	yard.add_child(ball)
	ball.linear_velocity = Vector3(0, 0, -12)
	var first := 0.0
	var later := 0.0
	var stretch := 0.0
	for i in 480:
		await get_tree().physics_frame
		var away := log_body.global_position.distance_to(rest)
		if i < 120:
			first = maxf(first, away)
		elif i >= 360:
			later = maxf(later, away)
		stretch = maxf(stretch, absf(log_body.global_position.distance_to(pin) - 3.85))
	yard.free()
	if first < 1.0:
		return "a stone ball at 12 m/s should swing the log at least 1 m (it moved %.2f m)" % first
	if stretch > 0.05:
		return "the pin should keep the log 3.85 m below it (it strayed %.2f m)" % stretch
	if later > first * 0.5:
		return "the log should swing less and less: %.2f m in the first 2 s, still %.2f m after 6 s" % [first, later]
	return ""


# The solution's second shot with the gate still shut: the gate takes the hit
# and swings open, and the target stays up.
func test_s14_the_shut_gate_stops_a_flat_shot() -> Variant:
	var play := _play_level(LEVEL_4)
	add_child(play)
	await _wait_physics(60)
	var gate := play.find_child("Gate", true, false) as Node3D
	var target := play.find_child("Target", true, false)
	play.get_node("Cart").set(&"angle", 30.0)
	await _hold(&"fire", 64)
	var most := 0.0
	for i in 420:
		await get_tree().physics_frame
		most = maxf(most, _gate_angle(gate))
	var down: bool = target.get(&"is_down") == true
	play.free()
	if most < 45.0:
		return "a flat shot into the shut gate should swing it open (it turned %.0f degrees)" % most
	if down:
		return "the shut gate should stop a flat shot (30 degrees, 64 frames), but the target went down"
	return ""


# The recorded solution: the stone ball at 25 degrees (60 frames) swings the
# gate open; a second stone ball at 30 degrees (64 frames) flies through the
# gateway into the log, which swings into the target.
func test_s14_s16_level_4_solution_clears_it() -> Variant:
	var play := _play_level(LEVEL_4)
	add_child(play)
	await _wait_physics(60)
	var cart := play.get_node("Cart")
	var over := [false]
	cart.connect(&"shot_over", func() -> void: over[0] = true)
	cart.set(&"angle", 25.0)
	await _hold(&"fire", 60)
	for i in 600:
		await get_tree().physics_frame
		if over[0]:
			break
	var gate := _gate_angle(play.find_child("Gate", true, false) as Node3D)
	cart.set(&"angle", 30.0)
	await _hold(&"fire", 64)
	var banner := play.find_child("Banner", true, false) as Control
	for i in 600:
		await get_tree().physics_frame
		if banner.visible:
			break
	var shown := banner.visible
	var targets := get_tree().get_nodes_in_group(&"targets").size()
	play.free()
	if targets != 1:
		return "level 4 has %d targets, expected one, on the tower" % targets
	if gate < 60.0:
		return "the first shot (25 degrees, 60 frames) should swing the gate open (it stands at %.0f degrees)" % gate
	if not shown:
		return "level 4's second shot (30 degrees, 64 frames) through the open gate didn't clear it"
	return ""


# Level 4 in the yard, and a stone ball at 15 m/s into the gate's free end,
# from the cart's side or from behind. Returns the gate's least and greatest
# angle over the next 3 seconds.
func _hit_gate(from_behind: bool) -> Array[float]:
	var yard := (load(YARD_SCENE) as PackedScene).instantiate() as Node3D
	var level := (load(LEVEL_4) as PackedScene).instantiate() as Node3D
	yard.add_child(level)
	add_child(yard)
	await _wait_physics(10)
	var gate := level.get_node("Gate") as Node3D
	var side := -1.0 if from_behind else 1.0
	var ball := (load(STONE_SCENE) as PackedScene).instantiate() as RigidBody3D
	ball.position = Vector3(-0.8, 1.2, -16.0 + 1.5 * side)
	yard.add_child(ball)
	ball.linear_velocity = Vector3(0, 0, -15.0 * side)
	var span: Array[float] = [999.0, -999.0]
	for i in 180:
		await get_tree().physics_frame
		var angle := _gate_angle(gate)
		span[0] = minf(span[0], angle)
		span[1] = maxf(span[1], angle)
	yard.free()
	return span


# How far the gate has swung open, in degrees: its turn about the hinge,
# clockwise seen from above (away from the cart).
func _gate_angle(gate: Node3D) -> float:
	return rad_to_deg(Vector3.RIGHT.signed_angle_to(gate.global_basis.x, Vector3.DOWN))


# Step 15: the cart pushes crates -----------------------------------------

const STONE_BLOCK_SCENE := "res://scenes/stone_block.tscn"


# A crate on the rail 2 m ahead: the cart shoves it along instead of stopping.
func test_s15_the_cart_pushes_a_crate() -> Variant:
	var pushed := await _push(CRATE_SCENE)
	if pushed[1] < 2.0:
		return "holding move_right for 1.5 s should push a crate at least 2 m along the rail (it moved %.2f m)" % pushed[1]
	if pushed[0] < 3.0:
		return "the cart should keep rolling behind the crate (it stopped at x = %.2f)" % pushed[0]
	return ""


# The same push on the 5 kg stone block: 60 N only just beats its friction,
# so it moves, but the cart crawls.
func test_s15_a_stone_block_is_harder_to_push() -> Variant:
	var crate := await _push(CRATE_SCENE)
	var block := await _push(STONE_BLOCK_SCENE)
	if block[1] < 0.5:
		return "the cart should still push a stone block (it moved %.2f m)" % block[1]
	if block[0] > crate[0] - 1.0:
		return "the cart should get less far behind a stone block (x = %.2f) than behind a crate (x = %.2f)" % [block[0], crate[0]]
	return ""


# Puts a body on the rail 2 m to the cart's right and holds move_right for
# 90 frames. Returns where the cart got to, and how far the body moved.
func _push(scene: String) -> Array[float]:
	var yard := await _yard_with_cart(Vector3.ZERO)
	var cart := yard.get_node("Cart") as Node3D
	var body := (load(scene) as PackedScene).instantiate() as RigidBody3D
	body.position = Vector3(2, 0.5, 0)
	yard.add_child(body)
	await _hold(&"move_right", 90)
	var result: Array[float] = [cart.position.x, body.position.distance_to(Vector3(2, 0.5, 0))]
	yard.free()
	return result


# Step 16: five levels and the level select ------------------------------

const LEVEL_5 := "res://levels/level_5.tscn"
const LEVEL_SELECT_SCENE := "res://scenes/level_select.tscn"
const TITLE_SCENE := "res://shell/title.tscn"
# Each level's title, shots and par, as in the outline's Levels table.
const LEVEL_TABLE := [
	["First Shot", 5, 1], ["Long Field", 5, 2], ["Ice House", 5, 1],
	["The Gate", 4, 2], ["Workshop Finale", 4, 3],
]


func test_s16_a_level_info_for_every_level() -> Variant:
	for i in LEVEL_TABLE.size():
		var path := "res://levels/level_%d.tres" % (i + 1)
		var info := load(path) as Resource
		var script := info.get_script() as Script if info != null else null
		if script == null or script.get_global_name() != &"LevelInfo":
			return "%s should be a LevelInfo resource" % path
		var found := [info.get(&"title"), info.get(&"shots"), info.get(&"par")]
		if found != LEVEL_TABLE[i]:
			return "%s holds %s, expected title, shots and par %s" % [path, found, LEVEL_TABLE[i]]
		var scene := info.get(&"scene") as PackedScene
		if scene == null or scene.resource_path != "res://levels/level_%d.tscn" % (i + 1):
			return "%s's Scene should be levels/level_%d.tscn" % [path, i + 1]
	return ""


func test_s16_game_reads_the_levels_in_order() -> Variant:
	var levels: Array = get_tree().root.get_node("Game").get(&"levels")
	if levels.size() != 5:
		return "Game.levels has %d levels, expected 5, level_1.tres to level_5.tres" % levels.size()
	for i in levels.size():
		var path := (levels[i] as Resource).resource_path
		if path != "res://levels/level_%d.tres" % (i + 1):
			return "Game.levels[%d] is %s, expected level_%d.tres" % [i, path, i + 1]
	return ""


func test_s16_stars_follow_par() -> Variant:
	var info := load("res://levels/level_2.tres")
	var stars := []
	for shots_taken in 5:
		stars.append(info.call(&"stars", shots_taken))
	if stars != [0, 3, 3, 2, 1]:
		return "level 2 (par 2) gives %s stars for 0 to 4 shots, expected [0, 3, 3, 2, 1]" % [stars]
	return ""


func test_s16_title_opens_the_level_select() -> Variant:
	var title := (load(TITLE_SCENE) as PackedScene).instantiate()
	var game_scene: Variant = title.get(&"game_scene")
	title.free()
	if game_scene != LEVEL_SELECT_SCENE:
		return "Title's Game Scene is '%s', expected %s" % [game_scene, LEVEL_SELECT_SCENE]
	return ""


# With level 1 cleared in one shot and level 2 open: five rows, two open and
# three locked, level 1 with three stars and Best 1, and the focus going
# down round level 1, level 2 and Back.
func test_s16_level_select_shows_and_links_the_levels() -> Variant:
	var saved := _use_state({"unlocked": 2, "best": {"1": 1}})
	var select := (load(LEVEL_SELECT_SCENE) as PackedScene).instantiate() as Control
	add_child(select)
	await get_tree().process_frame
	var problem := _check_level_select(select)
	select.free()
	_restore_state(saved)
	return problem


func test_s16_choosing_a_level_plays_it() -> Variant:
	var saved := _use_state({"unlocked": 3, "best": {}})
	var select := (load(LEVEL_SELECT_SCENE) as PackedScene).instantiate()
	get_tree().root.add_child(select)
	get_tree().current_scene = select
	await get_tree().process_frame
	var row := select.find_child("Level3", true, false)
	var had_row := row != null
	if had_row:
		(row.get_node("Button") as Button).pressed.emit()
	await get_tree().create_timer(0.3).timeout
	var chosen: int = get_tree().root.get_node("Game").get(&"current")
	var current := get_tree().current_scene
	var opened := current.scene_file_path if current != null else "nothing"
	var has_level := current != null and current.find_child("Level3", true, false) != null
	_close(current)
	if is_instance_valid(select):
		_close(select)
	_restore_state(saved)
	if not had_row:
		return "the level select should have a row named Level3"
	if chosen != 3:
		return "choosing level 3 should set Game.current to 3 (it is %d)" % chosen
	if opened != PLAY_SCENE:
		return "choosing level 3 opened %s, expected %s" % [opened, PLAY_SCENE]
	if not has_level:
		return "the play scene should hold level 3 (a node named Level3)"
	return ""


# Clearing level 1 records the shots and opens level 2.
func test_s16_s16_a_clear_unlocks_the_next_level() -> Variant:
	var saved := _use_state({"unlocked": 1, "best": {}})
	var game := get_tree().root.get_node("Game")
	var play := _play_level(LEVEL_1)
	add_child(play)
	await _wait_physics(60)
	play.get_node("Cart").set(&"angle", 45.0)
	await _hold(&"fire", 60)
	for i in 600:
		await get_tree().physics_frame
		if game.call(&"unlocked") == 2:
			break
	var unlocked: int = game.call(&"unlocked")
	var best: int = game.call(&"best_shots", 1)
	play.free()
	_restore_state(saved)
	if unlocked != 2 or best != 1:
		return "after clearing level 1 in one shot, unlocked is %d and level 1's best %d; expected 2 and 1" % [unlocked, best]
	return ""


# Step 17 replays it, with the other levels' solutions, through the end
# screen. The recorded solution: 52 frames left to the gate; the stone ball at 25
# degrees (60 frames) opens it, and at 30 degrees (64 frames) flies through;
# then 125 frames right, shoving the crate that fell onto the rail, and at 25
# degrees (58 frames) the stone ball knocks the target off the ice.
func test_s16_s16_level_5_solution_clears_it() -> Variant:
	var play := _play_level(LEVEL_5)
	add_child(play)
	await _wait_physics(60)
	var cart := play.get_node("Cart") as Node3D
	var over := [false]
	cart.connect(&"shot_over", func() -> void: over[0] = true)
	await _hold(&"move_left", 52)
	await _shoot(cart, over, 25.0, 60)
	await _shoot(cart, over, 30.0, 64)
	await _hold(&"move_right", 125)
	var x := cart.position.x
	var crate := play.find_child("RailCrate", true, false) as Node3D
	var has_crate := crate != null
	var shoved := crate.position.x if has_crate else 0.0
	await _shoot(cart, over, 25.0, 58)
	var targets := get_tree().get_nodes_in_group(&"targets")
	var up := targets.size()
	for i in 600:
		await get_tree().physics_frame
		up = targets.filter(func(target: Node) -> bool: return target.get(&"is_down") != true).size()
		if up == 0:
			break
	play.free()
	if targets.size() != 2:
		return "level 5 has %d targets, expected two" % targets.size()
	if not has_crate or shoved < 4.0:
		return "a crate named RailCrate should fall onto the rail, and the cart shove it right (it's at x = %.2f)" % shoved
	if up > 0:
		return "level 5's solution left %d target(s) up (the last shot from x = %.2f)" % [up, x]
	return ""


# Step 17: clear, out of shots, best scores -------------------------------

const TEST_SAVES := "user://test_saves"
# Each level's recorded solution, in moves: [angle, frames] aims and holds
# fire, then waits for the shot to end; [action, frames] holds an action;
# an action alone presses it for one frame.
const SOLUTIONS := {
	1: [[45.0, 60]],
	2: [[35.0, 57], &"next_ammo", [45.0, 58]],
	3: [&"next_ammo", &"next_ammo", [35.0, 66]],
	4: [[25.0, 60], [30.0, 64]],
	5: [[&"move_left", 52], [25.0, 60], [30.0, 64], [&"move_right", 125], [25.0, 58]],
}


func test_s17_hud_shows_the_shot_limit() -> Variant:
	var saved := _use_state({"unlocked": 4, "best": {}})
	var play := _play_level(LEVEL_4)
	add_child(play)
	await get_tree().process_frame
	var text := (play.find_child("Shots", true, false) as Label).text
	play.free()
	_restore_state(saved)
	if text != "Shots 0/4":
		return "level 4 allows 4 shots, so the HUD should start at 'Shots 0/4', not '%s'" % text
	return ""


# Level 1 with four of its five shots used: the last one falls short, and
# once the yard is still the end screen offers Retry, which starts again.
func test_s17_out_of_shots_offers_retry() -> Variant:
	var saved := _use_state({"unlocked": 1, "best": {}})
	var play := await _play_as_current(LEVEL_1)
	play.set(&"shots", 4)
	var cart := play.get_node("Cart") as Node3D
	cart.set(&"angle", 45.0)
	await _hold(&"fire", 20)
	var end := await _read_end_screen(play)
	var cup := cart.get_node("Arm/Cup").find_children("*", "RigidBody3D", true, false).size()
	var paused := get_tree().paused
	var err := ""
	if not end["open"]:
		err = "15 s after the last shot fell short, the end screen still hasn't opened"
	elif end["heading"] != "Out of shots" or end["next"] != "Retry":
		err = "out of shots, the end screen shows '%s' and '%s'; expected 'Out of shots' and Retry" % [end["heading"], end["next"]]
	elif end["stars"] != -1:
		err = "a lost level shouldn't show stars"
	elif cup != 0:
		err = "after the last shot the cart should load no more balls"
	elif not paused:
		err = "the end screen should pause the game"
	else:
		(play.find_child("Next", true, false) as Button).pressed.emit()
		await get_tree().process_frame
		await get_tree().process_frame
		var again := get_tree().current_scene
		if is_instance_valid(play) or again == null or again.get(&"shots") != 0:
			err = "Retry should start the level again, with no shots fired"
		elif get_tree().paused:
			err = "Retry should let the game run again"
		elif get_tree().root.get_node("Game").get(&"current") != 1:
			err = "Retry should play the same level"
	_close(get_tree().current_scene)
	_close(play)
	get_tree().paused = false
	_restore_state(saved)
	return err


# Level 1 cleared in one shot, playing slot 2: the end screen shows three
# stars, slot 2's save holds the best and level 2 unlocked, and Next plays
# level 2.
func test_s17_a_clear_is_saved_and_next_plays_on() -> Variant:
	var saves := _use_test_saves()
	var saved := _use_state({"unlocked": 1, "best": {}})
	get_tree().root.get_node("Saves").set(&"slot", 2)
	var play := await _play_as_current(LEVEL_1)
	var cart := play.get_node("Cart") as Node3D
	var over := [false]
	cart.connect(&"shot_over", func() -> void: over[0] = true)
	await _shoot(cart, over, 45.0, 60)
	var end := await _read_end_screen(play)
	var file := FileAccess.get_file_as_string(TEST_SAVES.path_join("slot_2.json"))
	var data: Variant = JSON.parse_string(file) if file != "" else null
	var state: Dictionary = data.get("state", {}) if data is Dictionary else {}
	var err := ""
	if not end["open"] or end["heading"] != "Level clear" or end["next"] != "Next":
		err = "with every target down the end screen should open with 'Level clear' and Next"
	elif end["stars"] != 3:
		err = "level 1 cleared in one shot (par 1) should show 3 full stars, not %d" % end["stars"]
	elif int(state.get("best", {}).get("1", 0)) != 1 or int(state.get("unlocked", 0)) != 2:
		err = "the clear should save slot 2 with level 1's best (1) and level 2 unlocked; it holds %s" % [state]
	else:
		(play.find_child("Next", true, false) as Button).pressed.emit()
		await get_tree().process_frame
		await get_tree().process_frame
		var current: int = get_tree().root.get_node("Game").get(&"current")
		var targets := get_tree().get_nodes_in_group(&"targets").size()
		if current != 2 or targets != 2:
			err = "Next should play level 2 (Game.current %d, %d targets)" % [current, targets]
	_close(get_tree().current_scene)
	_close(play)
	get_tree().paused = false
	_restore_state(saved)
	_restore_saves(saves)
	return err


func test_s17_level_1_solution_clears_it() -> Variant:
	return await _solve(1, "Level clear")


func test_s17_level_2_solution_clears_it() -> Variant:
	return await _solve(2, "Level clear")


func test_s17_level_3_solution_clears_it() -> Variant:
	return await _solve(3, "Level clear")


func test_s17_level_4_solution_clears_it() -> Variant:
	return await _solve(4, "Level clear")


func test_s17_level_5_solution_ends_the_workshop() -> Variant:
	return await _solve(5, "Workshop complete")


# Plays a level's recorded solution on a test save, and checks the end screen
# it ends on: the heading, three stars (each solution makes par), and Next on
# every level but the last.
func _solve(number: int, heading: String) -> String:
	var saves := _use_test_saves()
	var saved := _use_state({"unlocked": number, "best": {}})
	var play := await _play_as_current("res://levels/level_%d.tscn" % number)
	var cart := play.get_node("Cart") as Node3D
	var over := [false]
	cart.connect(&"shot_over", func() -> void: over[0] = true)
	for move: Variant in SOLUTIONS[number]:
		if get_tree().paused:
			break
		if move is StringName:
			await _hold(move, 1)
		elif move[0] is StringName:
			await _hold(move[0], move[1])
		else:
			await _shoot(cart, over, move[0], move[1])
	var end := await _read_end_screen(play)
	_close(play)
	get_tree().paused = false
	_restore_state(saved)
	_restore_saves(saves)
	var next := "" if number == SOLUTIONS.size() else "Next"
	if not end["open"]:
		return "level %d's solution never opened the end screen" % number
	if end["heading"] != heading or end["next"] != next:
		return "level %d's end screen shows '%s' and '%s'; expected '%s' and '%s'" % [number, end["heading"], end["next"], heading, next]
	if end["stars"] != 3:
		return "level %d's solution makes par, so it should show 3 stars, not %d" % [number, end["stars"]]
	return ""


# The play scene for a level as the current scene, which Retry and Next
# reload, after its first second.
func _play_as_current(level: String) -> Node3D:
	var play := _play_level(level)
	get_tree().root.add_child(play)
	get_tree().current_scene = play
	await _wait_physics(60)
	return play


# Waits up to 15 s for the play scene's end screen, then reads it: whether it
# opened, its heading, the other button's text ("" if hidden), and how many
# full stars it shows (-1: no stars).
func _read_end_screen(play: Node) -> Dictionary:
	var end := play.get_node("EndScreen") as CanvasLayer
	for i in 900:
		if end.visible:
			break
		await get_tree().physics_frame
	var next := end.find_child("Next", true, false) as Button
	var stars := end.find_child("Stars", true, false)
	var full := -1
	if stars != null:
		full = 0
		for star in stars.get_children():
			if (star as TextureRect).texture == stars.get(&"star_full"):
				full += 1
	return {
		"open": end.visible,
		"heading": (end.find_child("Heading", true, false) as Label).text,
		"next": next.text if next.visible else "",
		"stars": full,
	}


# Points Saves at a folder of the tests' own, emptied. Returns what to put
# back with _restore_saves.
func _use_test_saves() -> Dictionary:
	var saves := get_tree().root.get_node("Saves")
	var saved := {"dir": saves.get(&"save_dir"), "slot": saves.get(&"slot"), "state": saves.get(&"state")}
	saves.set(&"save_dir", TEST_SAVES)
	_clear_test_saves()
	return saved


func _restore_saves(saved: Dictionary) -> void:
	var saves := get_tree().root.get_node("Saves")
	_clear_test_saves()
	saves.set(&"save_dir", saved["dir"])
	saves.set(&"slot", saved["slot"])
	saves.set(&"state", saved["state"])


func _clear_test_saves() -> void:
	var dir := ProjectSettings.globalize_path(TEST_SAVES)
	if not DirAccess.dir_exists_absolute(dir):
		return
	for file in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir.path_join(file))


# Step 18: Jolt or GodotPhysics3D -----------------------------------------

const STACK_SCENE := "res://scenes/stack_test.tscn"


func test_s18_stack_test_scene() -> Variant:
	if not ResourceLoader.exists(STACK_SCENE):
		return "%s is missing" % STACK_SCENE
	var bench := (load(STACK_SCENE) as PackedScene).instantiate()
	var stack := bench.get_node_or_null("Stack")
	var heights: Array[float] = []
	if stack != null:
		for crate in stack.get_children():
			if crate is RigidBody3D:
				heights.append(snappedf((crate as Node3D).position.y, 0.01))
	var has_readout := bench.get_node_or_null("Hud/Panel/Readout") is Label
	bench.free()
	if heights != [0.5, 1.5, 2.5, 3.5, 4.5, 5.5, 6.5, 7.5, 8.5, 9.5]:
		return "Stack should hold ten crates at heights 0.5 to 9.5, one on another; found %s" % [heights]
	if not has_readout:
		return "the stack test needs a Label at Hud/Panel/Readout"
	return ""


# The numbers differ from engine to engine, so this checks ranges that hold
# under both: GodotPhysics3D lets the crates sink into each other a little
# more, and takes longer to fall asleep.
func test_s18_the_stack_stands_and_says_so() -> Variant:
	var bench := (load(STACK_SCENE) as PackedScene).instantiate() as Node3D
	add_child(bench)
	var readout := bench.get_node("Hud/Panel/Readout") as Label
	for i in 300:
		await get_tree().physics_frame
		if readout.text.contains("All asleep"):
			break
	var lines := readout.text.split("
")
	var top := (bench.get_node("Stack").get_child(-1) as Node3D).global_position.y
	bench.free()
	var engine: String = ProjectSettings.get_setting("physics/3d/physics_engine")
	if lines.size() < 3 or lines[0] != engine:
		return "the readout should start with the engine's name, %s; it says '%s'" % [engine, " / ".join(lines)]
	if not lines[1].begins_with("All asleep after"):
		return "after 5 s the stack should be asleep; the readout says '%s'" % lines[1]
	if top < 9.3 or top > 9.55:
		return "the top crate should stand near 9.5 m; it is at %.3f" % top
	return ""


func _check_level_select(select: Control) -> String:
	var rows: Array[Node] = []
	for number in range(1, 6):
		var row := select.find_child("Level%d" % number, true, false)
		if row == null:
			return "the level select should have a row named Level%d" % number
		rows.append(row)
	if select.find_child("Level6", true, false) != null:
		return "the level select shows a sixth level; there are five"
	var open := []
	for row in rows:
		open.append(not (row.get_node("Button") as Button).disabled)
	if open != [true, true, false, false, false]:
		return "with level 2 unlocked the open rows are %s, expected levels 1 and 2 only" % [open]
	# Up to step 16 the row holds the star pictures; from step 17 its StarRow.
	var row_stars := rows[0].get_node("Stars")
	var full: Variant = rows[0].get(&"star_full")
	if full == null:
		full = row_stars.get(&"star_full")
	var stars := 0
	for star in row_stars.get_children():
		if (star as TextureRect).texture == full:
			stars += 1
	var best := (rows[0].get_node("Best") as Label).text
	if stars != 3 or best != "Best 1":
		return "level 1 cleared in one shot (par 1) should show 3 full stars and Best 1, found %d and '%s'" % [stars, best]
	if (rows[2].get_node("Best") as Label).text != "Locked":
		return "a locked level should say Locked"
	var first := rows[0].get_node("Button") as Button
	var second := rows[1].get_node("Button") as Button
	var back := select.find_child("Back", true, false) as Button
	if first.get_node_or_null(first.focus_neighbor_bottom) != second \
			or second.get_node_or_null(second.focus_neighbor_bottom) != back \
			or back.get_node_or_null(back.focus_neighbor_bottom) != first \
			or first.get_node_or_null(first.focus_neighbor_top) != back:
		return "down should go level 1, level 2, Back and round to level 1, and up the other way, skipping the locked levels"
	if not first.has_focus():
		return "the level select should open with level 1 focused"
	return ""


# Replaces this game's save state, and Game.current, for a test. Returns what
# to put back with _restore_state.
func _use_state(state: Dictionary) -> Dictionary:
	var saves := get_tree().root.get_node("Saves")
	var game := get_tree().root.get_node("Game")
	var saved := {"state": saves.get(&"state"), "current": game.get(&"current")}
	saves.set(&"state", state)
	game.set(&"current", 1)
	return saved


func _restore_state(saved: Dictionary) -> void:
	get_tree().root.get_node("Saves").set(&"state", saved["state"])
	get_tree().root.get_node("Game").set(&"current", saved["current"])


# Aims, holds fire for a number of frames, and waits until the shot is over.
func _shoot(cart: Node3D, over: Array, angle: float, frames: int) -> void:
	over[0] = false
	cart.set(&"angle", angle)
	await _hold(&"fire", frames)
	for i in 600:
		await get_tree().physics_frame
		if over[0] or get_tree().paused:
			break


# Frees a scene the test made, unless something has freed it already (a
# typed Node parameter would reject a freed one).
func _close(node: Variant) -> void:
	if is_instance_valid(node):
		if get_tree().current_scene == node:
			get_tree().current_scene = null
		node.free()


# Throws one ball from a cart at x = 0 in the empty yard, at an angle, holding
# fire for a number of frames. Returns how far it flew before it first came
# down, and how far from the preview's last dot, or [] if it never landed.
func _throw_ball(scene: String, angle: float, frames: int) -> Array[float]:
	var yard := await _yard_with_cart(Vector3.ZERO)
	var cart := yard.get_node("Cart") as Node3D
	var balls: Array[PackedScene] = [load(scene)]
	cart.call(&"use_ammo", balls)
	cart.set(&"angle", angle)
	var thrown: Array[RigidBody3D] = []
	cart.connect(&"launched", func(ball: RigidBody3D) -> void: thrown.append(ball))
	await get_tree().physics_frame
	Input.action_press(&"fire")
	await _wait_physics(frames)
	var last := (cart.get_node("Preview").get_child(-1) as Node3D).global_position
	Input.action_release(&"fire")
	var result: Array[float] = []
	for i in 600:
		await get_tree().physics_frame
		if thrown.is_empty():
			continue
		var ball := thrown[0]
		if ball.linear_velocity.y < 0.0 and ball.global_position.y < 0.3:
			var landed := ball.global_position
			result = [-landed.z, Vector2(landed.x - last.x, landed.z - last.z).length()]
			break
	yard.free()
	return result


# The play scene, set to play a level, not yet in the tree. Up to step 15 the
# play scene takes its Level Scene; from step 16 it plays Game.current.
func _play_level(level: String) -> Node3D:
	var play := (load(PLAY_SCENE) as PackedScene).instantiate() as Node3D
	play.set(&"level_scene", load(level))
	var number := level.get_file().get_basename().trim_prefix("level_").to_int()
	get_tree().root.get_node("Game").set(&"current", number)
	return play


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


# The yard with a cart at a position, in the tree, a frame later.
func _yard_with_cart(at: Vector3) -> Node3D:
	var yard := (load(YARD_SCENE) as PackedScene).instantiate() as Node3D
	var cart := (load(CART_SCENE) as PackedScene).instantiate() as Node3D
	cart.position = at
	yard.add_child(cart)
	add_child(yard)
	await get_tree().physics_frame
	return yard


# Holds an action down for a number of physics frames, then lets it go.
func _hold(action: StringName, frames: int) -> void:
	Input.action_press(action)
	await _wait_physics(frames)
	Input.action_release(action)
	await get_tree().physics_frame


func _wait_physics(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame
