# SPDX-License-Identifier: MIT
# Tests for Part 2 (steps 8 to 19): the arena fight.
# They reach the game only through paths, node names and dynamic calls, so this
# file loads in the project as it stands after any step.
extends Node

const ARENA_SCENE := "res://scenes/arena.tscn"
const FIGHTER_SCENE := "res://scenes/fighter.tscn"
const PILLAR_SCENE := "res://scenes/pillar.tscn"
const TEST_SAVES := "user://test_saves"

## The ten 2D physics layers, in order: layer 1 is walls.
const LAYERS: PackedStringArray = [
	"walls", "fighter", "ledges", "turrets", "player_hurt",
	"enemy_hurt", "enemy_shot", "player_shot", "pickups", "props",
]


# The bits for these layer names, as collision_layer and collision_mask hold them.
func _bits(names: Array) -> int:
	var bits := 0
	for layer_name: String in names:
		bits |= 1 << LAYERS.find(layer_name)
	return bits


# The layer names in these bits, for messages.
func _names(bits: int) -> String:
	var names := PackedStringArray()
	for i in LAYERS.size():
		if bits & (1 << i):
			names.append(LAYERS[i])
	return "[%s]" % ", ".join(names)


# "" if the object is on these layers and masks these, otherwise what is wrong.
func _layer_error(what: String, object: CollisionObject2D, layers: Array, masks: Array) -> String:
	if object == null:
		return "%s is missing" % what
	if object.collision_layer != _bits(layers):
		return "%s is on %s, expected %s" % [what, _names(object.collision_layer), _names(_bits(layers))]
	if object.collision_mask != _bits(masks):
		return "%s masks %s, expected %s" % [what, _names(object.collision_mask), _names(_bits(masks))]
	return ""


func _wait_physics(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


# Holds actions down for a number of physics frames, then lets them go.
func _hold(actions: Array[StringName], frames: int) -> void:
	for action in actions:
		Input.action_press(action)
	await _wait_physics(frames)
	for action in actions:
		Input.action_release(action)
	await get_tree().physics_frame


# The arena in the tree, two physics frames later, when its bodies exist.
func _open_arena() -> Node2D:
	var arena := (load(ARENA_SCENE) as PackedScene).instantiate() as Node2D
	add_child(arena)
	await _wait_physics(2)
	return arena


# Step 8: collision layers and masks --------------------------------------

func test_s08_ten_layer_names() -> Variant:
	for i in LAYERS.size():
		var layer_name: String = ProjectSettings.get_setting("layer_names/2d_physics/layer_%d" % (i + 1), "")
		if layer_name != LAYERS[i]:
			return "2D physics layer %d is named '%s', expected %s" % [i + 1, layer_name, LAYERS[i]]
	return ""


func test_s08_fighter_layer_and_mask() -> Variant:
	var fighter := (load(FIGHTER_SCENE) as PackedScene).instantiate() as CollisionObject2D
	var err := _layer_error("the fighter", fighter, ["fighter"], ["walls", "ledges", "turrets", "props"])
	fighter.free()
	return err


func test_s08_walls_and_pillars_are_on_walls() -> Variant:
	var pillar := (load(PILLAR_SCENE) as PackedScene).instantiate() as CollisionObject2D
	var err := _layer_error("the pillar", pillar, ["walls"], [])
	pillar.free()
	if err != "":
		return err
	var tiles := load("res://scenes/arena_tiles.tres") as TileSet
	if tiles.get_physics_layer_collision_layer(0) != _bits(["walls"]):
		return "the TileSet's physics layer is on %s, expected [walls]" % _names(tiles.get_physics_layer_collision_layer(0))
	return ""


# The checkpoint: without walls in their mask, the fighter walks through one.
func test_s08_mask_decides_what_stops_the_fighter() -> Variant:
	var arena := await _open_arena()
	var fighter := arena.get_node("Field/Actors/Fighter") as CharacterBody2D
	fighter.position = Vector2(160, 130)
	await _hold([&"move_down"], 40)
	var stopped := fighter.position.y
	fighter.collision_mask = 0
	fighter.position = Vector2(160, 130)
	await _hold([&"move_down"], 40)
	var through := fighter.position.y
	arena.free()
	if stopped > 144.0:
		return "with walls in their mask the fighter reached y %.1f, past the south wall at 144" % stopped
	if through < 170.0:
		return "with an empty mask the fighter stopped at y %.1f, expected to walk through the wall" % through
	return ""


# Step 9: one-way ledges, any direction -----------------------------------

## Each ledge shape: where it is, how big, and the movement it blocks.
const LEDGES: Dictionary[String, Array] = {
	"Left": [Vector2(62, 96), Vector2(4, 64), Vector2(-1, 0)],
	"Right": [Vector2(258, 96), Vector2(4, 64), Vector2(1, 0)],
	"Balcony": [Vector2(160, 62), Vector2(192, 4), Vector2(0, -1)],
}


func test_s09_ledges_are_one_way_shapes() -> Variant:
	var arena := (load(ARENA_SCENE) as PackedScene).instantiate()
	var ledges := arena.get_node_or_null("Field/Ledges") as StaticBody2D
	var err := _layer_error("Field > Ledges", ledges, ["ledges"], [])
	if err == "":
		for shape_name in LEDGES:
			var shape := ledges.get_node_or_null(shape_name) as CollisionShape2D
			var want: Array = LEDGES[shape_name]
			if shape == null or not (shape.shape is RectangleShape2D):
				err = "Ledges > %s must be a CollisionShape2D with a RectangleShape2D" % shape_name
			elif shape.position != want[0] or (shape.shape as RectangleShape2D).size != want[1]:
				err = "Ledges > %s is at %s with size %s, expected %s and %s" % [
						shape_name, shape.position, (shape.shape as RectangleShape2D).size, want[0], want[1]]
			elif not shape.one_way_collision:
				err = "Ledges > %s: One Way Collision is off" % shape_name
			elif shape.one_way_collision_direction != want[2]:
				err = "Ledges > %s: the one-way direction is %s, expected %s" % [
						shape_name, shape.one_way_collision_direction, want[2]]
			if err != "":
				break
	arena.free()
	return err


# Off the left terrace into the pit passes; back up it is blocked.
func test_s09_left_terrace_is_one_way() -> Variant:
	var arena := await _open_arena()
	var fighter := arena.get_node("Field/Actors/Fighter") as CharacterBody2D
	fighter.position = Vector2(40, 100)
	await _hold([&"move_right"], 45)
	var down := fighter.position.x
	await _hold([&"move_left"], 45)
	var back := fighter.position.x
	arena.free()
	if down < 90.0:
		return "walking right off the left terrace stopped at x %.1f" % down
	if back < 68.0:
		return "walking back left reached x %.1f: the ledge at x 64 didn't stop the fighter" % back
	return ""


func test_s09_right_terrace_is_one_way() -> Variant:
	var arena := await _open_arena()
	var fighter := arena.get_node("Field/Actors/Fighter") as CharacterBody2D
	fighter.position = Vector2(280, 100)
	await _hold([&"move_left"], 45)
	var down := fighter.position.x
	await _hold([&"move_right"], 45)
	var back := fighter.position.x
	arena.free()
	if down > 230.0:
		return "walking left off the right terrace stopped at x %.1f" % down
	if back > 252.0:
		return "walking back right reached x %.1f: the ledge at x 256 didn't stop the fighter" % back
	return ""


func test_s09_balcony_is_one_way() -> Variant:
	var arena := await _open_arena()
	var fighter := arena.get_node("Field/Actors/Fighter") as CharacterBody2D
	fighter.position = Vector2(180, 50)
	await _hold([&"move_down"], 30)
	var down := fighter.position.y
	await _hold([&"move_up"], 45)
	var back := fighter.position.y
	arena.free()
	if down < 85.0:
		return "walking down off the balcony stopped at y %.1f" % down
	if back < 69.0:
		return "walking back up reached y %.1f: the ledge at y 64 didn't stop the fighter" % back
	return ""


# The stairs at each terrace's south end have no ledge: they lead back up.
func test_s09_stairs_lead_back_up() -> Variant:
	var arena := await _open_arena()
	var fighter := arena.get_node("Field/Actors/Fighter") as CharacterBody2D
	fighter.position = Vector2(80, 140)
	await _hold([&"move_left"], 40)
	var left := fighter.position.x
	fighter.position = Vector2(240, 140)
	await _hold([&"move_right"], 40)
	var right := fighter.position.x
	arena.free()
	if left > 40.0:
		return "the left stairs stopped the fighter at x %.1f" % left
	if right < 280.0:
		return "the right stairs stopped the fighter at x %.1f" % right
	return ""


# Step 10: turnstile gates ------------------------------------------------

const GATE_SCENE := "res://scenes/gate.tscn"


func test_s10_gate_scene() -> Variant:
	var scene := load(GATE_SCENE) as PackedScene
	if scene == null:
		return "%s is missing" % GATE_SCENE
	var gate := scene.instantiate()
	var body := gate as AnimatableBody2D
	var shape := gate.get_node_or_null("Shape") as CollisionShape2D
	var err := ""
	if body == null or not body.sync_to_physics:
		err = "the gate must be an AnimatableBody2D with Sync to Physics on"
	else:
		err = _layer_error("the gate", body, ["ledges"], [])
	if err == "":
		if shape == null or not (shape.shape is RectangleShape2D) \
				or (shape.shape as RectangleShape2D).size != Vector2(40, 5):
			err = "Gate > Shape must hold a RectangleShape2D of size (40, 5)"
		elif not shape.one_way_collision or shape.one_way_collision_direction != Vector2(0, -1):
			err = "Gate > Shape needs One Way Collision on with direction (0, -1)"
	gate.free()
	return err


func test_s10_two_gates_in_the_pit() -> Variant:
	var arena := (load(ARENA_SCENE) as PackedScene).instantiate()
	var left := arena.get_node_or_null("Field/Actors/GateLeft") as Node2D
	var right := arena.get_node_or_null("Field/Actors/GateRight") as Node2D
	var err := ""
	if left == null or right == null or left.scene_file_path != GATE_SCENE or right.scene_file_path != GATE_SCENE:
		err = "Field > Actors needs two gates, GateLeft and GateRight"
	elif left.position != Vector2(88, 104) or right.position != Vector2(232, 104):
		err = "the gates are at %s and %s, expected (88, 104) and (232, 104)" % [left.position, right.position]
	elif not is_zero_approx(left.rotation) or not is_equal_approx(right.rotation_degrees, 180.0):
		err = "GateLeft's rotation must be 0 and GateRight's 180 degrees"
	arena.free()
	return err


# A gate on its own, turning every `turn_every` seconds, with a body the size
# of the fighter's feet to walk at it.
func _gate_and_walker(turn_every := 1.0) -> Array:
	var gate := (load(GATE_SCENE) as PackedScene).instantiate() as AnimatableBody2D
	gate.set(&"turn_every", turn_every)
	gate.set(&"turn_time", 0.25)
	gate.position = Vector2(400, 400)
	add_child(gate)
	var walker := CharacterBody2D.new()
	walker.motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	walker.collision_layer = _bits(["fighter"])
	walker.collision_mask = _bits(["ledges"])
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 3.0
	shape.shape = circle
	walker.add_child(shape)
	add_child(walker)
	await _wait_physics(2)
	return [gate, walker]


# Moves the walker from one point towards another for some frames and returns
# where it ends.
func _walk(walker: CharacterBody2D, from: Vector2, velocity: Vector2, frames: int) -> Vector2:
	walker.position = from
	await get_tree().physics_frame
	for i in frames:
		walker.velocity = velocity
		walker.move_and_slide()
		await get_tree().physics_frame
	return walker.position


func test_s10_gate_lets_through_one_way() -> Variant:
	var made: Array = await _gate_and_walker()
	var gate: AnimatableBody2D = made[0]
	var walker: CharacterBody2D = made[1]
	# Before the first turn the arrows point down: south passes, north doesn't.
	var south := await _walk(walker, Vector2(400, 385), Vector2(0, 80), 20)
	var north := await _walk(walker, Vector2(400, 415), Vector2(0, -80), 20)
	gate.free()
	walker.free()
	if south.y < 410.0:
		return "walking south through the gate stopped at y %.1f" % south.y
	if north.y < 404.0:
		return "walking north the gate didn't stop the walker: y %.1f" % north.y
	return ""


func test_s10_direction_turns_with_the_gate() -> Variant:
	var made: Array = await _gate_and_walker(2.0)
	var gate: AnimatableBody2D = made[0]
	var walker: CharacterBody2D = made[1]
	walker.position = Vector2(500, 500)
	# One turn: 1.75 s still, 0.25 s turning; the next is two seconds on.
	await _wait_physics(126)
	var turned := gate.rotation_degrees
	# The arrows now point west: west passes, east doesn't.
	var west := await _walk(walker, Vector2(415, 400), Vector2(-80, 0), 25)
	var east := await _walk(walker, Vector2(385, 400), Vector2(80, 0), 25)
	gate.free()
	walker.free()
	if absf(turned - 90.0) > 0.5:
		return "after one turn the gate's rotation is %.1f degrees, expected 90" % turned
	if west.x > 390.0:
		return "walking west through the turned gate stopped at x %.1f" % west.x
	if east.x > 396.0:
		return "walking east the turned gate didn't stop the walker: x %.1f" % east.x
	return ""


# The gate keeps turning: four turns bring it back round.
func test_s10_gate_turns_every_interval() -> Variant:
	var made: Array = await _gate_and_walker()
	var gate: AnimatableBody2D = made[0]
	(made[1] as Node).free()
	await _wait_physics(186)
	# The angle wraps at 180 degrees, so 270 reads as -90.
	var turned := fposmod(gate.rotation_degrees, 360.0)
	gate.free()
	if absf(turned - 270.0) > 0.5:
		return "after three seconds a gate turning every second is at %.1f degrees, expected 270" % turned
	return ""


# Step 11: a turret and its shots -----------------------------------------

const TURRET_SCENE := "res://scenes/turret.tscn"
const SHOT_SCENE := "res://scenes/shot.tscn"
const EFFECT_SCENE := "res://scenes/effect.tscn"


func test_s11_shot_scene() -> Variant:
	var scene := load(SHOT_SCENE) as PackedScene
	if scene == null:
		return "%s is missing" % SHOT_SCENE
	var shot := scene.instantiate()
	var shape := shot.get_node_or_null("Shape") as CollisionShape2D
	var err := ""
	if not (shot is Area2D):
		err = "the shot's root is a %s, expected an Area2D" % shot.get_class()
	else:
		err = _layer_error("the shot", shot as Area2D, ["enemy_shot"], ["walls", "player_hurt"])
	if err == "" and (shape == null or not (shape.shape is CircleShape2D)
			or not is_equal_approx((shape.shape as CircleShape2D).radius, 3.0)):
		err = "Shot > Shape must hold a CircleShape2D of radius 3"
	shot.free()
	return err


func test_s11_turret_scene() -> Variant:
	var scene := load(TURRET_SCENE) as PackedScene
	if scene == null:
		return "%s is missing" % TURRET_SCENE
	var turret := scene.instantiate()
	var err := ""
	if not (turret is StaticBody2D):
		err = "the turret's root is a %s, expected a StaticBody2D" % turret.get_class()
	else:
		err = _layer_error("the turret", turret as StaticBody2D, ["turrets"], [])
	if err == "":
		var types: Dictionary[String, String] = {
			"Base": "AnimatedSprite2D", "Head": "AnimatedSprite2D", "Flash": "AnimatedSprite2D",
			"Muzzle": "Marker2D", "Shape": "CollisionShape2D", "FireTimer": "Timer",
		}
		for child in types:
			var node := turret.get_node_or_null(child)
			if node == null or not node.is_class(types[child]):
				err = "Turret > %s must be a %s" % [child, types[child]]
				break
	if err == "" and not ((turret.get_node("Shape") as CollisionShape2D).shape is CircleShape2D):
		err = "Turret > Shape must hold a CircleShape2D"
	turret.free()
	return err


# Step 16 moves the firing interval into each kind's TurretData.
func test_s11_s15_turret_fires_every_1_4_seconds() -> Variant:
	var turret := (load(TURRET_SCENE) as PackedScene).instantiate()
	var timer := turret.get_node("FireTimer") as Timer
	var err := ""
	if not is_equal_approx(timer.wait_time, 1.4) or not timer.autostart:
		err = "Turret > FireTimer must wait 1.4 s and autostart"
	turret.free()
	return err


func test_s11_groups_and_shots_node() -> Variant:
	var arena := (load(ARENA_SCENE) as PackedScene).instantiate()
	var shots := arena.get_node_or_null("Field/Actors/Shots") as Node2D
	var fighter := arena.get_node("Field/Actors/Fighter")
	var err := ""
	if shots == null or not shots.is_in_group(&"shots") or not shots.y_sort_enabled:
		err = "Field > Actors needs a Node2D named Shots, in the group shots, with Y Sort Enabled on"
	elif not fighter.is_in_group(&"fighter"):
		err = "the fighter must be in the group fighter"
	arena.free()
	return err


# Step 19's waves raise the turrets, so the hand-placed one goes then.
func test_s11_s18_turret_on_the_balcony() -> Variant:
	var arena := (load(ARENA_SCENE) as PackedScene).instantiate()
	var turret := arena.get_node_or_null("Field/Actors/Turret") as Node2D
	var err := ""
	if turret == null or turret.scene_file_path != TURRET_SCENE:
		err = "Field > Actors needs a turret, named Turret"
	elif turret.position != Vector2(104, 41):
		err = "the turret is at %s, expected (104, 41)" % turret.position
	arena.free()
	return err


func test_s11_head_turns_in_eight_directions() -> Variant:
	var turret := (load(TURRET_SCENE) as PackedScene).instantiate() as Node2D
	turret.position = Vector2(600, 600)
	turret.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(turret)
	var head := turret.get_node("Head") as AnimatedSprite2D
	var muzzle := turret.get_node("Muzzle") as Node2D
	var err := ""
	# East first, then clockwise on the screen (y points down).
	var ways: Array[Vector2] = [
		Vector2(1, 0), Vector2(1, 1), Vector2(0, 1), Vector2(-1, 1),
		Vector2(-1, 0), Vector2(-1, -1), Vector2(0, -1), Vector2(1, -1),
	]
	for i in ways.size():
		turret.call(&"aim_at", turret.position + ways[i] * 50.0)
		if head.frame != i:
			err = "aiming along %s shows head frame %d, expected %d" % [ways[i], head.frame, i]
			break
		if not muzzle.position.is_equal_approx(ways[i].normalized() * 8.0):
			err = "aiming along %s puts the muzzle at %s, expected 8 px that way" % [ways[i], muzzle.position]
			break
	turret.free()
	return err


# The arena's first turret, once it is up: the one placed by hand on the
# balcony (steps 11 to 18), or wave 1's, which rises in the same place.
func _first_turret(arena: Node) -> Node2D:
	for i in 120:
		for child in arena.get_node("Field/Actors").get_children():
			if child.scene_file_path == TURRET_SCENE and (child.get_node("Head") as CanvasItem).visible:
				return child as Node2D
		await get_tree().physics_frame
	return null


# A shot added to the arena's Shots node at a point, flying one way.
func _shoot(arena: Node, from: Vector2, direction: Vector2) -> Area2D:
	var shot := (load(SHOT_SCENE) as PackedScene).instantiate() as Area2D
	arena.get_node("Field/Actors/Shots").add_child(shot)
	shot.position = from
	shot.call(&"launch", direction)
	return shot


# The shots now in the arena.
func _shots(arena: Node) -> Array[Area2D]:
	var out: Array[Area2D] = []
	for child in arena.get_node("Field/Actors/Shots").get_children():
		if child.scene_file_path == SHOT_SCENE and not child.is_queued_for_deletion():
			out.append(child as Area2D)
	return out


func test_s11_fire_sends_a_shot_at_the_fighter() -> Variant:
	var saved := _fresh_run()
	var arena := await _open_arena()
	var turret := await _first_turret(arena)
	var fighter := arena.get_node("Field/Actors/Fighter") as Node2D
	(turret.get_node("FireTimer") as Timer).stop()
	await _wait_physics(2)
	turret.call(&"fire")
	var shots := _shots(arena)
	var err := ""
	if shots.size() != 1:
		err = "fire() left %d shots in Shots, expected 1" % shots.size()
	else:
		var shot := shots[0]
		var start := shot.global_position
		await _wait_physics(30)
		var moved := shot.global_position - start
		var want := turret.global_position.direction_to(fighter.global_position)
		if start.distance_to(turret.global_position) > 9.0:
			err = "the shot started %.1f px from the turret, expected 8" % start.distance_to(turret.global_position)
		elif absf(moved.length() - 45.0) > 3.0:
			err = "in half a second the shot flew %.1f px, expected 45 (90 px a second)" % moved.length()
		elif moved.normalized().dot(want) < 0.99:
			err = "the shot flies along %s, expected towards the fighter, %s" % [moved.normalized(), want]
	arena.free()
	_restore_saves(saved)
	return err


func test_s11_timer_fires_shots() -> Variant:
	var saved := _fresh_run()
	var arena := await _open_arena()
	await _first_turret(arena)
	await _wait_physics(100)
	var count := _shots(arena).size()
	arena.free()
	_restore_saves(saved)
	return "" if count >= 1 else "1.6 s after the turret is up there is no shot: its timer must fire one"


# Waits until the shot is gone (true) or the frames run out (false).
func _gone_within(shot: Area2D, frames: int) -> bool:
	for i in frames:
		await get_tree().physics_frame
		if not is_instance_valid(shot) or shot.is_queued_for_deletion():
			return true
	return false


func test_s11_shot_bursts_on_a_wall() -> Variant:
	var arena := await _open_quiet_arena()
	var shot := _shoot(arena, Vector2(160, 125), Vector2.DOWN)
	var gone := await _gone_within(shot, 30)
	var sparks := 0
	for child in arena.get_node("Field/Actors/Shots").get_children():
		if child.scene_file_path == EFFECT_SCENE:
			sparks += 1
	arena.free()
	if not gone:
		return "a shot fired at the south wall is still flying after half a second"
	if sparks != 1:
		return "the shot left %d sparks in Shots, expected 1" % sparks
	return ""


func test_s11_shot_bursts_on_a_pillar() -> Variant:
	var arena := await _open_quiet_arena()
	var shot := _shoot(arena, Vector2(160, 99), Vector2.LEFT)
	var gone := await _gone_within(shot, 30)
	arena.free()
	return "" if gone else "a shot fired at the left pillar flew through it"


# Shots don't mask ledges: they fly over the terrace's edge and a gate's bar.
func test_s11_shot_flies_over_ledges_and_gates() -> Variant:
	var arena := await _open_quiet_arena()
	var shot := _shoot(arena, Vector2(40, 103), Vector2.RIGHT)
	var gone := await _gone_within(shot, 40)
	var reached := shot.position.x if is_instance_valid(shot) else 0.0
	arena.free()
	if gone or reached < 99.0:
		return "a shot from the terrace stopped before x 99: it must pass the ledge at 62 and the gate at 88"
	return ""


func test_s11_shot_expires() -> Variant:
	var shot := (load(SHOT_SCENE) as PackedScene).instantiate() as Area2D
	shot.set(&"life", 0.5)
	shot.position = Vector2(700, 700)
	add_child(shot)
	var gone := await _gone_within(shot, 40)
	if not gone:
		shot.free()
		return "a shot with half a second of life is still there after 40 frames"
	return ""


# Step 12: hurtbox and health ---------------------------------------------

# Points Saves at a test folder and starts a new run there, so health and
# waves start fresh and the player's own saves are never touched. Returns
# what to put back.
func _fresh_run() -> Dictionary:
	var saves := get_tree().root.get_node("Saves")
	var saved := {"dir": saves.get(&"save_dir"), "slot": saves.get(&"slot"), "state": saves.get(&"state")}
	saves.set(&"save_dir", TEST_SAVES)
	_clear_test_saves()
	saves.call(&"new_run", 1)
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


func _health() -> int:
	return get_tree().root.get_node("Game").call(&"health")


# The arena with its turrets switched off, so only the test's own shots fly.
func _open_quiet_arena() -> Node2D:
	var arena := await _open_arena()
	_quiet(arena)
	return arena


# From step 19 the arena raises its turrets in waves: stopping its spawn
# timer keeps the wave's turrets from rising at all.
func _quiet(arena: Node) -> void:
	for turret in arena.find_children("*", "StaticBody2D", true, false):
		if turret.scene_file_path == TURRET_SCENE:
			turret.process_mode = Node.PROCESS_MODE_DISABLED
	var spawn_timer := arena.get_node_or_null("SpawnTimer") as Timer
	if spawn_timer != null:
		spawn_timer.stop()


func test_s12_fighter_has_a_hurtbox() -> Variant:
	var fighter := (load(FIGHTER_SCENE) as PackedScene).instantiate()
	var hurtbox := fighter.get_node_or_null("Hurtbox") as Area2D
	var err := _layer_error("Fighter > Hurtbox", hurtbox, ["player_hurt"], [])
	if err == "":
		var shape := hurtbox.get_node_or_null("Shape") as CollisionShape2D
		if not hurtbox.has_signal(&"hit") or not hurtbox.has_method(&"take_hit"):
			err = "Fighter > Hurtbox needs the script scripts/hurtbox.gd"
		elif shape == null or not (shape.shape is CircleShape2D) \
				or not is_equal_approx((shape.shape as CircleShape2D).radius, 5.0):
			err = "Hurtbox > Shape must hold a CircleShape2D of radius 5"
	fighter.free()
	return err


func test_s12_a_shot_takes_one_health() -> Variant:
	var saved := _fresh_run()
	var arena := await _open_quiet_arena()
	var fighter := arena.get_node("Field/Actors/Fighter") as Node2D
	var heard: Array[int] = []
	fighter.connect(&"health_changed", func(health: int) -> void: heard.append(health))
	var shot := _shoot(arena, fighter.position + Vector2(30, -3), Vector2.LEFT)
	var gone := await _gone_within(shot, 40)
	var health := _health()
	arena.free()
	_restore_saves(saved)
	if not gone:
		return "a shot fired at the fighter flew through them"
	if health != 4 or heard != [4]:
		return "after one hit health is %d and health_changed gave %s, expected 4 and [4]" % [health, heard]
	return ""


func test_s12_untouchable_for_a_second_after_a_hit() -> Variant:
	var saved := _fresh_run()
	var arena := await _open_quiet_arena()
	var fighter := arena.get_node("Field/Actors/Fighter") as Node2D
	var at := fighter.position + Vector2(0, -3)
	await _gone_within(_shoot(arena, at + Vector2(15, 0), Vector2.LEFT), 30)
	await _gone_within(_shoot(arena, at + Vector2(15, 0), Vector2.LEFT), 30)
	var during := _health()
	await _wait_physics(60)
	await _gone_within(_shoot(arena, at + Vector2(15, 0), Vector2.LEFT), 30)
	var after := _health()
	arena.free()
	_restore_saves(saved)
	if during != 4:
		return "a second shot within a second took health to %d, expected it to stay 4" % during
	if after != 3:
		return "a shot more than a second later left health at %d, expected 3" % after
	return ""


func test_s12_hud_shows_health_and_shakes() -> Variant:
	var saved := _fresh_run()
	var arena := await _open_quiet_arena()
	var bar := arena.get_node_or_null("Hud/Strip/Health") as TextureProgressBar
	var err := ""
	if bar == null:
		err = "Arena needs the HUD scene, named Hud, with Strip > Health, a TextureProgressBar"
	elif bar.max_value != 5.0 or bar.value != 5.0:
		err = "the health bar shows %s of %s, expected 5 of 5" % [bar.value, bar.max_value]
	else:
		var fighter := arena.get_node("Field/Actors/Fighter") as Node2D
		await _gone_within(_shoot(arena, fighter.position + Vector2(15, -3), Vector2.LEFT), 30)
		var shown := bar.value
		var shaken := 0.0
		# The shake lasts 0.2 s. Frames can be any length, so wait by the clock.
		var until := Time.get_ticks_msec() + 400
		while Time.get_ticks_msec() < until:
			await get_tree().process_frame
			shaken = maxf(shaken, absf((bar.get(&"offset_transform_position") as Vector2).x))
		var rest: Vector2 = bar.get(&"offset_transform_position")
		if shown != 4.0:
			err = "after a hit the health bar shows %s, expected 4" % shown
		elif shaken < 1.0:
			err = "the health bar didn't shake: its offset_transform_position never moved"
		elif rest != Vector2.ZERO:
			err = "the health bar's shake ended at %s, expected (0, 0)" % rest
	arena.free()
	_restore_saves(saved)
	return err


func test_s12_knocked_out_at_zero() -> Variant:
	var saved := _fresh_run()
	get_tree().root.get_node("Game").call(&"set_health", 1)
	var arena := await _open_quiet_arena()
	var fighter := arena.get_node("Field/Actors/Fighter") as Node2D
	var end := arena.get_node_or_null("EndScreen") as CanvasLayer
	if end == null:
		arena.free()
		_restore_saves(saved)
		return "Arena needs the shell's end screen, named EndScreen"
	await _gone_within(_shoot(arena, fighter.position + Vector2(15, -3), Vector2.LEFT), 30)
	var body := fighter.get_node("Body") as AnimatedSprite2D
	var falling := String(body.animation)
	var open_early := end.visible
	# The knock-out plays for about a second before the screen opens.
	await get_tree().create_timer(1.4).timeout
	var heading := (end.get_node("Dim/Panel/Menu/Heading") as Label).text
	var next := end.get_node("Dim/Panel/Menu/Next") as Button
	var shown := end.visible and get_tree().paused
	var retry_text := next.text
	get_tree().paused = false
	var health := _health()
	arena.free()
	_restore_saves(saved)
	if health != 0 or falling != "knocked_out":
		return "at 0 health the fighter plays %s with health %d, expected knocked_out and 0" % [falling, health]
	if open_early:
		return "the end screen opened before the knock-out had played"
	if not shown or heading != "Knocked out" or retry_text != "Retry":
		return "the end screen shows '%s' with the button '%s' (open: %s), expected Knocked out and Retry" % [
				heading, retry_text, shown]
	return ""


func test_s12_retry_restores_health() -> Variant:
	var saved := _fresh_run()
	get_tree().root.get_node("Game").call(&"set_health", 1)
	# Retry reloads the current scene, so the arena must be it.
	var arena := (load(ARENA_SCENE) as PackedScene).instantiate() as Node2D
	get_tree().root.add_child(arena)
	get_tree().current_scene = arena
	await _wait_physics(2)
	_quiet(arena)
	var fighter := arena.get_node("Field/Actors/Fighter") as Node2D
	await _gone_within(_shoot(arena, fighter.position + Vector2(15, -3), Vector2.LEFT), 30)
	await get_tree().create_timer(1.4).timeout
	(arena.get_node("EndScreen/Dim/Panel/Menu/Next") as Button).pressed.emit()
	await get_tree().process_frame
	await get_tree().process_frame
	var health := _health()
	var reloaded := get_tree().current_scene
	var path := reloaded.scene_file_path if reloaded != null else "nothing"
	var unpaused := not get_tree().paused
	if reloaded != null:
		get_tree().current_scene = null
		reloaded.free()
	if is_instance_valid(arena):
		arena.free()
	get_tree().paused = false
	_restore_saves(saved)
	if health != 5 or path != ARENA_SCENE or not unpaused:
		return "after Retry health is %d in %s (unpaused: %s), expected 5 in the arena" % [health, path, unpaused]
	return ""


# A run saved at the moment of a knock-out opens at full health.
func test_s12_run_never_opens_at_zero_health() -> Variant:
	var saved := _fresh_run()
	get_tree().root.get_node("Game").call(&"set_health", 0)
	var arena := await _open_quiet_arena()
	var health := _health()
	arena.free()
	_restore_saves(saved)
	return "" if health == 5 else "an arena opened with 0 health shows %d, expected 5" % health


# Step 13: dodge ----------------------------------------------------------

# Presses dodge for one physics frame, as a tap does.
func _tap(action: StringName) -> void:
	Input.action_press(action)
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release(action)


func test_s13_dodge_dashes_the_way_the_fighter_moves() -> Variant:
	var saved := _fresh_run()
	var arena := await _open_quiet_arena()
	var fighter := arena.get_node("Field/Actors/Fighter") as CharacterBody2D
	fighter.position = Vector2(110, 118)
	Input.action_press(&"move_right")
	await _wait_physics(3)
	var start := fighter.position
	await _tap(&"dodge")
	await _wait_physics(11)
	var dashed := fighter.position - start
	var animation := String((fighter.get_node("Body") as AnimatedSprite2D).animation)
	await _wait_physics(30)
	Input.action_release(&"move_right")
	var walking := String((fighter.get_node("Body") as AnimatedSprite2D).animation)
	arena.free()
	_restore_saves(saved)
	# 0.2 s at 220 px a second is 44 px; walking the same time is 17.
	if dashed.x < 36.0 or dashed.x > 50.0 or absf(dashed.y) > 0.5:
		return "a dodge to the right moved the fighter %s in 13 frames, expected about (44, 0)" % dashed
	if animation != "dodge_right":
		return "during the dash the fighter plays %s, expected dodge_right" % animation
	if walking != "walk_right":
		return "after the dash the fighter plays %s, expected walk_right" % walking
	return ""


func test_s13_standing_dodge_goes_the_facing_way() -> Variant:
	var saved := _fresh_run()
	var arena := await _open_quiet_arena()
	var fighter := arena.get_node("Field/Actors/Fighter") as CharacterBody2D
	fighter.position = Vector2(160, 138)
	await _hold([&"move_up"], 3)
	var start := fighter.position
	await _tap(&"dodge")
	await _wait_physics(12)
	var dashed := fighter.position - start
	arena.free()
	_restore_saves(saved)
	if dashed.y > -36.0 or absf(dashed.x) > 0.5:
		return "a standing dodge after facing up moved the fighter %s, expected up" % dashed
	return ""


func test_s13_hurtbox_is_off_for_a_quarter_second() -> Variant:
	var saved := _fresh_run()
	var arena := await _open_quiet_arena()
	var fighter := arena.get_node("Field/Actors/Fighter") as CharacterBody2D
	var hurtbox := fighter.get_node("Hurtbox") as Area2D
	fighter.position = Vector2(160, 130)
	await _tap(&"dodge")
	await _wait_physics(2)
	var during := hurtbox.monitorable
	await _wait_physics(8)
	var still := hurtbox.monitorable
	await _wait_physics(8)
	var after := hurtbox.monitorable
	arena.free()
	_restore_saves(saved)
	if during or still:
		return "the hurtbox is still monitorable during the first 0.2 s of a dodge"
	if not after:
		return "the hurtbox is still off 0.3 s after the dodge began, expected it back after 0.25 s"
	return ""


func test_s13_a_shot_passes_through_a_dodging_fighter() -> Variant:
	var saved := _fresh_run()
	var arena := await _open_quiet_arena()
	var fighter := arena.get_node("Field/Actors/Fighter") as CharacterBody2D
	fighter.position = Vector2(110, 118)
	Input.action_press(&"move_right")
	await _wait_physics(2)
	# The shot comes the other way: they cross while the dash lasts.
	var shot := _shoot(arena, fighter.position + Vector2(32, -3), Vector2.LEFT)
	await _tap(&"dodge")
	await _wait_physics(12)
	Input.action_release(&"move_right")
	var alive := is_instance_valid(shot) and not shot.is_queued_for_deletion()
	var behind := alive and shot.position.x < fighter.position.x
	var health := _health()
	arena.free()
	_restore_saves(saved)
	if health != 5:
		return "a shot crossing a dodging fighter took health to %d, expected 5" % health
	if not behind:
		return "the shot should be flying on behind the fighter after the dodge"
	return ""


func test_s13_cooldown_holds_for_half_a_second() -> Variant:
	var saved := _fresh_run()
	var arena := await _open_quiet_arena()
	var fighter := arena.get_node("Field/Actors/Fighter") as CharacterBody2D
	var heard: Array[bool] = []
	fighter.connect(&"dodge_ready_changed", func(ready: bool) -> void: heard.append(ready))
	fighter.position = Vector2(110, 118)
	await _hold([&"move_right"], 3)
	await _tap(&"dodge")
	await _wait_physics(14)
	# 0.27 s in: the dash is over, the cooldown is not.
	var before := fighter.position
	await _tap(&"dodge")
	await _wait_physics(6)
	var early := fighter.position.distance_to(before)
	await _wait_physics(12)
	# 0.6 s in: ready again.
	var ready_heard := heard.duplicate()
	before = fighter.position
	await _tap(&"dodge")
	await _wait_physics(12)
	var late := fighter.position.distance_to(before)
	arena.free()
	_restore_saves(saved)
	if early > 1.0:
		return "a second dodge 0.27 s after the first moved the fighter %.1f px: the cooldown is 0.5 s" % early
	if ready_heard != [false, true]:
		return "dodge_ready_changed gave %s by 0.6 s, expected [false, true]" % [ready_heard]
	if late < 30.0:
		return "a dodge 0.6 s after the first moved the fighter only %.1f px" % late
	return ""


func test_s13_hud_pip_and_dust() -> Variant:
	var saved := _fresh_run()
	var arena := await _open_quiet_arena()
	var fighter := arena.get_node("Field/Actors/Fighter") as CharacterBody2D
	var pip := arena.get_node_or_null("Hud/Strip/DodgePip") as TextureRect
	if pip == null:
		arena.free()
		_restore_saves(saved)
		return "the HUD needs Strip > DodgePip, a TextureRect"
	var ready := (pip.texture as AtlasTexture).region
	await _tap(&"dodge")
	await _wait_physics(2)
	var cooling := (pip.texture as AtlasTexture).region
	var dust := 0
	for child in fighter.get_parent().get_children():
		if child.scene_file_path == EFFECT_SCENE and (child as AnimatedSprite2D).animation == &"dust":
			dust += 1
	await _wait_physics(36)
	var again := (pip.texture as AtlasTexture).region
	arena.free()
	_restore_saves(saved)
	if ready != Rect2(16, 0, 16, 16) or cooling != Rect2(32, 0, 16, 16) or again != ready:
		return "the dodge pip shows regions %s, %s, %s; expected ready (16, 0), cooling (32, 0), ready" % [
				ready.position, cooling.position, again.position]
	if dust != 1:
		return "a dodge left %d dust puffs beside the fighter, expected 1" % dust
	return ""


# Step 14: swing and deflect ----------------------------------------------

# Step 17 adds props to the mask, for the pots.
func test_s14_s16_swing_box_looks_for_enemy_shots() -> Variant:
	var fighter := (load(FIGHTER_SCENE) as PackedScene).instantiate()
	var err := _layer_error("Fighter > SwingBox", fighter.get_node_or_null("SwingBox") as Area2D, [], ["enemy_shot"])
	fighter.free()
	return err


func test_s14_swing_box_is_off_until_a_swing() -> Variant:
	var fighter := (load(FIGHTER_SCENE) as PackedScene).instantiate()
	var box := fighter.get_node_or_null("SwingBox") as Area2D
	var err := "" if box != null else "Fighter needs SwingBox, an Area2D"
	if err == "":
		var shape := box.get_node_or_null("Shape") as CollisionShape2D
		if box.monitoring:
			err = "SwingBox's Monitoring must be off until the fighter swings"
		elif not box.monitorable:
			err = "SwingBox's Monitorable must stay on: an area that isn't monitorable can't find bodies that never move"
		elif shape == null or not (shape.shape is RectangleShape2D) 				or (shape.shape as RectangleShape2D).size != Vector2(16, 20):
			err = "SwingBox > Shape must hold a RectangleShape2D of size (16, 20)"
	fighter.free()
	return err


func test_s14_turret_has_a_hurtbox() -> Variant:
	var turret := (load(TURRET_SCENE) as PackedScene).instantiate()
	var hurtbox := turret.get_node_or_null("Hurtbox") as Area2D
	var err := _layer_error("Turret > Hurtbox", hurtbox, ["enemy_hurt"], [])
	if err == "" and not hurtbox.has_signal(&"hit"):
		err = "Turret > Hurtbox needs the script scripts/hurtbox.gd"
	turret.free()
	return err


# The fighter in the quiet arena, facing a way after a few steps that way.
func _fighter_facing(arena: Node, at: Vector2, actions: Array[StringName]) -> CharacterBody2D:
	var fighter := arena.get_node("Field/Actors/Fighter") as CharacterBody2D
	fighter.position = at
	await _hold(actions, 3)
	return fighter


func test_s14_swing_knocks_a_shot_back() -> Variant:
	var saved := _fresh_run()
	var arena := await _open_quiet_arena()
	var fighter := await _fighter_facing(arena, Vector2(120, 118), [&"move_right"])
	var heard := [0]
	fighter.connect(&"deflected", func() -> void: heard[0] += 1)
	var shot := _shoot(arena, fighter.position + Vector2(26, -3), Vector2.LEFT)
	await _wait_physics(4)
	await _tap(&"swing")
	var animation := String((fighter.get_node("Bat") as AnimatedSprite2D).animation)
	await _wait_physics(6)
	var err := ""
	if not is_instance_valid(shot) or shot.is_queued_for_deletion():
		err = "the shot burst instead of being knocked back"
	else:
		var velocity: Vector2 = shot.get(&"velocity")
		var sprite := String((shot.get_node("Sprite") as AnimatedSprite2D).animation)
		if velocity.x < 100.0 or absf(velocity.y) > 1.0:
			err = "the knocked-back shot's velocity is %s, expected (144, 0): right, 1.6 times faster" % velocity
		else:
			err = _layer_error("the knocked-back shot", shot, ["player_shot"], ["walls", "enemy_hurt"])
		if err == "" and sprite != "player":
			err = "the knocked-back shot plays %s, expected player (blue)" % sprite
	if err == "" and animation != "swing_right":
		err = "swinging plays %s on the bat, expected swing_right" % animation
	if err == "" and heard[0] != 1:
		err = "deflected was emitted %d times, expected once" % heard[0]
	if err == "" and _health() != 5:
		err = "the fighter was hurt (health %d) by a shot they knocked back" % _health()
	arena.free()
	_restore_saves(saved)
	return err


func test_s14_swing_reaches_in_eight_directions() -> Variant:
	var saved := _fresh_run()
	var arena := await _open_quiet_arena()
	var fighter := await _fighter_facing(arena, Vector2(160, 100), [&"move_right", &"move_down"])
	var way := Vector2(1, 1).normalized()
	var shot := _shoot(arena, fighter.position + Vector2(0, -3) + way * 26.0, -way)
	await _wait_physics(4)
	await _tap(&"swing")
	await _wait_physics(6)
	var velocity: Vector2 = shot.get(&"velocity") if is_instance_valid(shot) else Vector2.ZERO
	arena.free()
	_restore_saves(saved)
	if velocity.length() < 100.0 or velocity.normalized().dot(way) < 0.99:
		return "a diagonal swing sent the shot along %s, expected down and right at 144 px a second" % velocity
	return ""


func test_s14_a_shot_from_behind_still_hurts() -> Variant:
	var saved := _fresh_run()
	var arena := await _open_quiet_arena()
	var fighter := await _fighter_facing(arena, Vector2(120, 118), [&"move_right"])
	var shot := _shoot(arena, fighter.position + Vector2(-26, -3), Vector2.RIGHT)
	await _wait_physics(4)
	await _tap(&"swing")
	await _gone_within(shot, 20)
	var health := _health()
	arena.free()
	_restore_saves(saved)
	return "" if health == 4 else "a shot from behind a swinging fighter left health at %d, expected 4" % health


# The hitbox is on for 0.12 s: a shot that arrives later isn't knocked back.
func test_s14_swing_hits_only_at_its_start() -> Variant:
	var saved := _fresh_run()
	var arena := await _open_quiet_arena()
	var fighter := await _fighter_facing(arena, Vector2(120, 118), [&"move_right"])
	var box := fighter.get_node("SwingBox") as Area2D
	await _tap(&"swing")
	await _wait_physics(2)
	var on := box.monitoring
	await _wait_physics(8)
	var off := not box.monitoring
	var shot := _shoot(arena, fighter.position + Vector2(24, -3), Vector2.LEFT)
	await _gone_within(shot, 20)
	var health := _health()
	arena.free()
	_restore_saves(saved)
	if not on or not off:
		return "the swing's hitbox must be on just after the swing starts and off 0.2 s later (on: %s, off: %s)" % [on, off]
	if health != 4:
		return "a shot arriving after the hitbox went off left health at %d, expected 4" % health
	return ""


# A lone turret with its hurtbox, away from the arena, that never fires.
func _lone_turret(at: Vector2) -> StaticBody2D:
	var turret := (load(TURRET_SCENE) as PackedScene).instantiate() as StaticBody2D
	turret.position = at
	add_child(turret)
	# From step 19 a turret takes 0.36 s to rise, then starts its timer.
	await _wait_physics(26)
	(turret.get_node("FireTimer") as Timer).stop()
	return turret


# A knocked-back shot beside the turret, flying at it.
func _player_shot_at(turret: Node2D) -> Area2D:
	var shot := (load(SHOT_SCENE) as PackedScene).instantiate() as Area2D
	add_child(shot)
	shot.position = turret.position + Vector2(24, 0)
	shot.call(&"launch", Vector2.LEFT)
	shot.call(&"knock_back", Vector2.LEFT)
	return shot


func test_s14_three_knocked_back_shots_destroy_a_turret() -> Variant:
	var turret := await _lone_turret(Vector2(700, 300))
	var base := turret.get_node("Base") as AnimatedSprite2D
	var heard := [0]
	turret.connect(&"destroyed", func() -> void: heard[0] += 1)
	var frames: Array[int] = [base.frame]
	for i in 3:
		await _gone_within(_player_shot_at(turret), 30)
		await _wait_physics(2)
		frames.append(base.frame)
	var destroyed: bool = turret.call(&"is_destroyed")
	var head_hidden := not (turret.get_node("Head") as CanvasItem).visible
	var shape_off := (turret.get_node("Shape") as CollisionShape2D).disabled
	var blasts := 0
	for child in get_children():
		if child.scene_file_path == EFFECT_SCENE:
			if (child as AnimatedSprite2D).animation == &"explosion":
				blasts += 1
			child.queue_free()
	# A fourth shot flies through the wreck.
	var fourth := _player_shot_at(turret)
	await _wait_physics(25)
	var through := is_instance_valid(fourth) and fourth.position.x < turret.position.x - 5.0
	if is_instance_valid(fourth):
		fourth.free()
	turret.free()
	if frames != [0, 1, 1, 2]:
		return "the base's frames after each hit were %s, expected [0, 1, 1, 2]: intact, cracked, cracked, wreck" % [frames]
	if not destroyed or heard[0] != 1:
		return "after three hits is_destroyed() is %s and destroyed was emitted %d times" % [destroyed, heard[0]]
	if not head_hidden or not shape_off or blasts != 1:
		return "a destroyed turret must hide its head, disable its shape and leave one explosion (head hidden %s, shape off %s, explosions %d)" % [
				head_hidden, shape_off, blasts]
	if not through:
		return "a fourth shot must fly through the wreck"
	return ""


func test_s14_destroyed_turret_stops_firing() -> Variant:
	var saved := _fresh_run()
	var arena := await _open_arena()
	var turret := await _first_turret(arena)
	(turret.get_node("Hurtbox") as Area2D).call(&"take_hit", 3)
	await _wait_physics(2)
	for shot in _shots(arena):
		shot.free()
	await _wait_physics(120)
	var count := _shots(arena).size()
	arena.free()
	_restore_saves(saved)
	return "" if count == 0 else "a destroyed turret fired %d shots in two seconds" % count


# An enemy shot doesn't mask enemy_hurt: it flies through a turret.
func test_s14_enemy_shot_passes_a_turret() -> Variant:
	var turret := await _lone_turret(Vector2(700, 400))
	var shot := (load(SHOT_SCENE) as PackedScene).instantiate() as Area2D
	add_child(shot)
	shot.position = turret.position + Vector2(24, 0)
	shot.call(&"launch", Vector2.LEFT)
	await _wait_physics(30)
	var through := is_instance_valid(shot) and shot.position.x < turret.position.x - 10.0
	var destroyed_frame := (turret.get_node("Base") as AnimatedSprite2D).frame
	if is_instance_valid(shot):
		shot.free()
	turret.free()
	if not through or destroyed_frame != 0:
		return "an enemy shot must fly through a turret and leave it intact"
	return ""


# A knocked-back shot doesn't mask player_hurt: it flies through the fighter.
func test_s14_knocked_back_shot_passes_the_fighter() -> Variant:
	var saved := _fresh_run()
	var arena := await _open_quiet_arena()
	var fighter := arena.get_node("Field/Actors/Fighter") as Node2D
	fighter.position = Vector2(160, 118)
	var shot := _shoot(arena, fighter.position + Vector2(20, -3), Vector2.LEFT)
	shot.call(&"knock_back", Vector2.LEFT)
	await _wait_physics(16)
	var through := is_instance_valid(shot) and shot.position.x < fighter.position.x - 8.0
	var health := _health()
	arena.free()
	_restore_saves(saved)
	if not through or health != 5:
		return "a knocked-back shot must fly through the fighter without hurting (through %s, health %d)" % [through, health]
	return ""


func test_s14_knocked_back_shot_bursts_on_a_wall() -> Variant:
	var arena := await _open_quiet_arena()
	var shot := _shoot(arena, Vector2(160, 125), Vector2.DOWN)
	shot.call(&"knock_back", Vector2.DOWN)
	var gone := await _gone_within(shot, 20)
	arena.free()
	return "" if gone else "a knocked-back shot flew through the south wall"


# Step 15: line of sight --------------------------------------------------

func test_s15_turret_has_a_ray_and_a_shape_cast() -> Variant:
	var turret := (load(TURRET_SCENE) as PackedScene).instantiate()
	var sight := turret.get_node_or_null("Sight") as RayCast2D
	var fit := turret.get_node_or_null("Fit") as ShapeCast2D
	var err := ""
	if sight == null or fit == null:
		err = "the turret needs Sight, a RayCast2D, and Fit, a ShapeCast2D"
	elif sight.collision_mask != _bits(["walls"]) or fit.collision_mask != _bits(["walls"]):
		err = "Sight masks %s and Fit masks %s; both must mask [walls] only" % [
				_names(sight.collision_mask), _names(fit.collision_mask)]
	elif not (fit.shape is CircleShape2D) or not is_equal_approx((fit.shape as CircleShape2D).radius, 3.0):
		err = "Fit's Shape must be a CircleShape2D of radius 3, the shot's own"
	turret.free()
	return err


# A round wall, like a pillar's foot, with radius 7.
func _wall_circle(at: Vector2) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.collision_layer = _bits(["walls"])
	body.collision_mask = 0
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 7.0
	shape.shape = circle
	body.add_child(shape)
	body.position = at
	add_child(body)
	return body


func test_s15_ray_and_cast_agree_in_the_open_and_behind_a_wall() -> Variant:
	var turret := await _lone_turret(Vector2(700, 600))
	turret.process_mode = Node.PROCESS_MODE_DISABLED
	var wall := _wall_circle(Vector2(750, 600))
	await _wait_physics(2)
	turret.call(&"aim_at", Vector2(800, 600))
	var hidden_ray: bool = turret.call(&"can_see")
	var hidden_fit: bool = turret.call(&"shot_fits")
	turret.call(&"aim_at", Vector2(700, 700))
	var open_ray: bool = turret.call(&"can_see")
	var open_fit: bool = turret.call(&"shot_fits")
	wall.free()
	turret.free()
	if hidden_ray or hidden_fit:
		return "with a wall on the line, can_see() is %s and shot_fits() is %s; expected false and false" % [hidden_ray, hidden_fit]
	if not open_ray or not open_fit:
		return "in the open, can_see() is %s and shot_fits() is %s; expected true and true" % [open_ray, open_fit]
	return ""


# The line passes 8.5 px from the wall's middle: clear of its radius of 7,
# but a shot of radius 3 would clip it.
func test_s15_at_an_edge_the_ray_clears_but_the_shot_does_not_fit() -> Variant:
	var turret := await _lone_turret(Vector2(700, 600))
	turret.process_mode = Node.PROCESS_MODE_DISABLED
	var wall := _wall_circle(Vector2(750, 608.5))
	await _wait_physics(2)
	turret.call(&"aim_at", Vector2(800, 600))
	var ray: bool = turret.call(&"can_see")
	var fit: bool = turret.call(&"shot_fits")
	wall.free()
	turret.free()
	if not ray or fit:
		return "past the wall's edge can_see() is %s and shot_fits() is %s; expected true and false" % [ray, fit]
	return ""


# The turret fires by its timer only when the shot fits.
func test_s15_turret_holds_fire_without_a_clear_shot() -> Variant:
	var saved := _fresh_run()
	var arena := await _open_arena()
	var fighter := arena.get_node("Field/Actors/Fighter") as Node2D
	var turret := await _first_turret(arena)
	# Straight behind the left pillar, seen from the turret.
	var pillar := (arena.get_node("Field/Actors/PillarLeft") as Node2D).position + Vector2(0, -5)
	fighter.position = pillar + turret.position.direction_to(pillar) * 22.0 + Vector2(0, 3)
	await _wait_physics(100)
	var hidden := _shots(arena).size()
	# Out in the open, the same turret fires.
	fighter.position = Vector2(160, 130)
	await _wait_physics(100)
	var seen := _shots(arena).size()
	arena.free()
	_restore_saves(saved)
	if hidden != 0:
		return "the turret fired %d shots at a fighter hidden behind a pillar" % hidden
	if seen == 0:
		return "the turret didn't fire at a fighter in the open"
	return ""


# Step 16: three turret kinds ---------------------------------------------

## Each kind's data: hits, seconds between volleys, shot speed, shots in a
## volley, degrees between them, and whether it is the laser.
const KINDS: Dictionary[String, Array] = {
	"red": [3, 1.4, 90.0, 1, 0.0, false],
	"blue": [4, 2.0, 80.0, 3, 20.0, false],
	"green": [4, 3.0, 90.0, 1, 0.0, true],
}


func _kind(kind: String) -> Resource:
	return load("res://data/turret_%s.tres" % kind) as Resource


func test_s16_three_kinds_of_turret_data() -> Variant:
	for kind in KINDS:
		var data := _kind(kind)
		if data == null:
			return "data/turret_%s.tres is missing" % kind
		var want: Array = KINDS[kind]
		var got: Array = [data.get(&"hits"), data.get(&"fire_every"), data.get(&"shot_speed"),
				data.get(&"volley"), data.get(&"spread"), data.get(&"laser")]
		if data.get(&"kind") != kind or got != want:
			return "turret_%s.tres holds kind %s and %s, expected %s" % [kind, data.get(&"kind"), got, want]
		var frames := data.get(&"frames") as SpriteFrames
		if frames == null or frames.resource_path != "res://assets/art/arena_turret_%s.tres" % kind:
			return "turret_%s.tres's Frames must be arena_turret_%s.tres" % [kind, kind]
	return ""


# A lone turret of a kind that never fires by itself.
func _lone_turret_of(kind: String, at: Vector2) -> StaticBody2D:
	var turret := (load(TURRET_SCENE) as PackedScene).instantiate() as StaticBody2D
	turret.set(&"data", _kind(kind))
	turret.position = at
	add_child(turret)
	# From step 19 a turret takes 0.36 s to rise, then starts its timer.
	await _wait_physics(26)
	(turret.get_node("FireTimer") as Timer).stop()
	return turret


func test_s16_a_turret_takes_its_kind_from_its_data() -> Variant:
	var plain := (load(TURRET_SCENE) as PackedScene).instantiate()
	var default_kind: Variant = (plain.get(&"data") as Resource).get(&"kind") if plain.get(&"data") != null else null
	plain.free()
	if default_kind != "red":
		return "the turret scene's Data is %s, expected turret_red.tres" % default_kind
	var turret := (load(TURRET_SCENE) as PackedScene).instantiate() as StaticBody2D
	turret.set(&"data", _kind("blue"))
	turret.position = Vector2(900, 300)
	add_child(turret)
	var timer := turret.get_node("FireTimer") as Timer
	var wait := timer.wait_time
	timer.stop()
	var frames := (turret.get_node("Head") as AnimatedSprite2D).sprite_frames.resource_path
	turret.free()
	if not is_equal_approx(wait, 2.0):
		return "a blue turret's FireTimer waits %.1f s, expected its data's 2.0" % wait
	if frames != "res://assets/art/arena_turret_blue.tres":
		return "a blue turret's head uses %s, expected arena_turret_blue.tres" % frames
	return ""


# Something in the fighter group for a lone turret to aim at.
func _target(at: Vector2) -> Node2D:
	var target := Node2D.new()
	target.position = at
	target.add_to_group(&"fighter")
	add_child(target)
	return target


# A group node to hold a lone turret's shots.
func _shot_home() -> Node2D:
	var home := Node2D.new()
	home.add_to_group(&"shots")
	add_child(home)
	return home


func test_s16_blue_fires_a_spread_of_three() -> Variant:
	var target := _target(Vector2(960, 400))
	var home := _shot_home()
	var turret := await _lone_turret_of("blue", Vector2(900, 400))
	turret.call(&"fire")
	var angles: Array[float] = []
	var speeds: Array[float] = []
	for shot in home.get_children():
		if shot.scene_file_path == SHOT_SCENE:
			var velocity: Vector2 = shot.get(&"velocity")
			angles.append(snappedf(rad_to_deg(velocity.angle()), 0.1))
			speeds.append(snappedf(velocity.length(), 0.1))
	turret.free()
	home.free()
	target.free()
	angles.sort()
	if angles != [-20.0, 0.0, 20.0]:
		return "a blue turret's volley flies at %s degrees, expected [-20, 0, 20] round its aim" % [angles]
	if speeds != [80.0, 80.0, 80.0]:
		return "a blue turret's shots fly at %s px a second, expected 80" % [speeds]
	return ""


# A hurtbox on player_hurt that counts its hits.
func _counting_hurtbox(at: Vector2, counter: Array) -> Area2D:
	var hurtbox := Area2D.new()
	hurtbox.set_script(load("res://scripts/hurtbox.gd"))
	hurtbox.collision_layer = _bits(["player_hurt"])
	hurtbox.collision_mask = 0
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 5.0
	shape.shape = circle
	hurtbox.add_child(shape)
	hurtbox.position = at
	add_child(hurtbox)
	hurtbox.connect(&"hit", func(_damage: int) -> void: counter[0] += 1)
	return hurtbox


func test_s16_laser_warns_then_sweeps_and_hurts_once() -> Variant:
	var target := _target(Vector2(960, 500))
	var hits := [0]
	var hurtbox := _counting_hurtbox(Vector2(960, 500), hits)
	var turret := await _lone_turret_of("green", Vector2(900, 500))
	var warning := turret.get_node("Warning") as Line2D
	var beam := turret.get_node("Beam") as Line2D
	turret.call(&"fire")
	await _wait_physics(24)
	var warned := warning.visible and not beam.visible
	var hits_in_warning: int = hits[0]
	await _wait_physics(30)
	# 0.9 s in: the beam is on and starts 30 degrees to one side.
	var beaming := beam.visible and not warning.visible
	var firing: bool = turret.call(&"is_firing_laser")
	await _wait_physics(66)
	var still_firing: bool = turret.call(&"is_firing_laser")
	var done := not beam.visible and not warning.visible and not still_firing
	turret.free()
	hurtbox.free()
	target.free()
	if not warned or hits_in_warning != 0:
		return "0.4 s after firing, the warning line must show alone and hurt nothing"
	if not beaming or not firing:
		return "0.9 s after firing, the beam must show and is_firing_laser() be true"
	if not done:
		return "2 s after firing, the laser must be over and both lines hidden"
	if hits[0] != 1:
		return "the beam swept across the hurtbox and hit it %d times, expected once" % hits[0]
	return ""


func test_s16_laser_stops_at_a_wall() -> Variant:
	var target := _target(Vector2(960, 600))
	var hits := [0]
	var hurtbox := _counting_hurtbox(Vector2(960, 600), hits)
	var wall := _wall_circle(Vector2(930, 600))
	var turret := await _lone_turret_of("green", Vector2(900, 600))
	var beam := turret.get_node("Beam") as Line2D
	turret.call(&"fire")
	# Half-way through the sweep the beam points straight at the wall.
	await _wait_physics(48 + 30)
	var reach := beam.points[1].x if beam.points.size() == 2 else 0.0
	await _wait_physics(40)
	turret.free()
	wall.free()
	hurtbox.free()
	target.free()
	if reach < 20.0 or reach > 26.0:
		return "aimed at a wall 30 px away, the beam ends %.1f px out; expected at the wall's near side, 23" % reach
	if hits[0] != 0:
		return "the beam hit a hurtbox behind the wall %d times" % hits[0]
	return ""


# A dodging fighter's hurtbox is not monitorable: the beam passes it.
func test_s16_laser_passes_a_dodging_hurtbox() -> Variant:
	var target := _target(Vector2(960, 700))
	var hits := [0]
	var hurtbox := _counting_hurtbox(Vector2(960, 700), hits)
	hurtbox.set_deferred(&"monitorable", false)
	var turret := await _lone_turret_of("green", Vector2(900, 700))
	turret.call(&"fire")
	await _wait_physics(120)
	turret.free()
	hurtbox.free()
	target.free()
	return "" if hits[0] == 0 else "the beam hit a hurtbox whose Monitorable is off %d times" % hits[0]


# Step 17: crates and pots ------------------------------------------------

const CRATE_SCENE := "res://scenes/crate.tscn"
const POT_SCENE := "res://scenes/pot.tscn"
const HEART_SCENE := "res://scenes/heart.tscn"


func test_s17_crate_pot_and_heart_layers() -> Variant:
	for path: String in [CRATE_SCENE, POT_SCENE, HEART_SCENE]:
		if load(path) == null:
			return "%s is missing" % path
	var crate := (load(CRATE_SCENE) as PackedScene).instantiate() as CollisionObject2D
	var pot := (load(POT_SCENE) as PackedScene).instantiate() as CollisionObject2D
	var heart := (load(HEART_SCENE) as PackedScene).instantiate() as CollisionObject2D
	var fighter := (load(FIGHTER_SCENE) as PackedScene).instantiate()
	var err := _layer_error("the crate", crate, ["walls"], [])
	if err == "":
		err = _layer_error("the pot", pot, ["props"], [])
	if err == "":
		err = _layer_error("the heart", heart, ["pickups"], ["fighter"])
	if err == "":
		err = _layer_error("Fighter > SwingBox", fighter.get_node("SwingBox") as Area2D, [], ["enemy_shot", "props"])
	if err == "" and not (heart is Area2D):
		err = "the heart must be an Area2D"
	if err == "" and (crate.get(&"hits") != 3 or pot.get(&"hits") != 2):
		err = "a crate must take 3 hits and a pot 2 (they take %s and %s)" % [crate.get(&"hits"), pot.get(&"hits")]
	for node: Node in [crate, pot, heart, fighter]:
		node.free()
	return err


func test_s17_arena_has_three_crates_and_four_pots() -> Variant:
	var arena := (load(ARENA_SCENE) as PackedScene).instantiate()
	var crates := 0
	var pots := 0
	var hearts := 0
	for child in arena.get_node("Field/Actors").get_children():
		if child.scene_file_path == CRATE_SCENE:
			crates += 1
		elif child.scene_file_path == POT_SCENE:
			pots += 1
			if child.get(&"drop") != null:
				hearts += 1
	arena.free()
	if crates != 3 or pots != 4 or hearts != 2:
		return "the arena has %d crates and %d pots, %d of them holding a heart; expected 3, 4 and 2" % [crates, pots, hearts]
	return ""


# A crate or pot by itself, with a parent for what it leaves behind.
func _lone(scene_path: String, at: Vector2) -> StaticBody2D:
	var thing := (load(scene_path) as PackedScene).instantiate() as StaticBody2D
	thing.position = at
	add_child(thing)
	await _wait_physics(2)
	return thing


# A shot beside a thing, flying at it; knocked back first if `player`.
func _shot_at(thing: Node2D, player: bool) -> Area2D:
	var shot := (load(SHOT_SCENE) as PackedScene).instantiate() as Area2D
	add_child(shot)
	shot.position = thing.position + Vector2(24, -4)
	shot.call(&"launch", Vector2.LEFT)
	if player:
		shot.call(&"knock_back", Vector2.LEFT)
	return shot


# Frees the effects, hearts and stray shots the tests leave under this node.
func _sweep() -> void:
	for child in get_children():
		if child.scene_file_path in [EFFECT_SCENE, HEART_SCENE, SHOT_SCENE]:
			child.queue_free()


func test_s17_three_shots_break_a_crate() -> Variant:
	var crate := await _lone(CRATE_SCENE, Vector2(1000, 300))
	var sprite := crate.get_node("Sprite") as Sprite2D
	var frames: Array[int] = [sprite.frame]
	# Shots from either side count: an enemy's, then two knocked back.
	for player: bool in [false, true, true]:
		var gone := await _gone_within(_shot_at(crate, player), 30)
		if not gone:
			crate.free()
			_sweep()
			return "a shot flew through a crate"
		await _wait_physics(2)
		frames.append(sprite.frame)
	var broken: bool = crate.call(&"is_broken")
	var open := (crate.get_node("Shape") as CollisionShape2D).disabled
	var fourth := _shot_at(crate, false)
	await _wait_physics(25)
	var through := is_instance_valid(fourth) and fourth.position.x < crate.position.x - 5.0
	crate.free()
	_sweep()
	if frames != [12, 13, 13, 14]:
		return "the crate's frames after each shot were %s, expected [12, 13, 13, 14]" % [frames]
	if not broken or not open or not through:
		return "a broken crate must report is_broken(), disable its shape and let shots through (%s, %s, %s)" % [broken, open, through]
	return ""


func test_s17_shots_fly_over_a_pot() -> Variant:
	var pot := await _lone(POT_SCENE, Vector2(1000, 400))
	var err := ""
	for player: bool in [false, true]:
		var shot := _shot_at(pot, player)
		await _wait_physics(25)
		if not is_instance_valid(shot) or shot.position.x > pot.position.x - 5.0:
			err = "a%s shot stopped at a pot: shots don't mask props" % (" knocked-back" if player else "n enemy")
			break
	var frame := (pot.get_node("Sprite") as Sprite2D).frame
	pot.free()
	_sweep()
	if err == "" and frame != 0:
		err = "shots damaged a pot (frame %d)" % frame
	return err


func test_s17_two_swings_break_a_pot_and_free_its_heart() -> Variant:
	var saved := _fresh_run()
	get_tree().root.get_node("Game").call(&"set_health", 3)
	var arena := await _open_quiet_arena()
	var fighter := await _fighter_facing(arena, Vector2(150, 118), [&"move_right"])
	var actors := arena.get_node("Field/Actors")
	var pot := (load(POT_SCENE) as PackedScene).instantiate() as StaticBody2D
	pot.set(&"drop", load(HEART_SCENE))
	pot.position = fighter.position + Vector2(16, 0)
	actors.add_child(pot)
	await _wait_physics(2)
	var sprite := pot.get_node("Sprite") as Sprite2D
	var frames: Array[int] = [sprite.frame]
	for i in 2:
		await _tap(&"swing")
		await _wait_physics(24)
		frames.append(sprite.frame)
	var hearts := actors.get_children().filter(func(n: Node) -> bool: return n.scene_file_path == HEART_SCENE).size()
	var heart_at := Vector2.ZERO
	for child in actors.get_children():
		if child.scene_file_path == HEART_SCENE:
			heart_at = (child as Node2D).position
	var pot_at := pot.position
	# Walk on to the heart.
	await _hold([&"move_right"], 20)
	var health := _health()
	var bar := (arena.get_node("Hud/Strip/Health") as TextureProgressBar).value
	var left := actors.get_children().filter(func(n: Node) -> bool:
		return n.scene_file_path == HEART_SCENE and not n.is_queued_for_deletion()).size()
	arena.free()
	_restore_saves(saved)
	if frames != [0, 6, 7]:
		return "the pot's frames after each swing were %s, expected [0, 6, 7]" % [frames]
	if hearts != 1 or heart_at != pot_at:
		return "a broken pot with a heart must leave one heart where it stood (found %d)" % hearts
	if health != 4 or bar != 4.0 or left != 0:
		return "walking on to the heart gave health %d (bar %s) and left %d hearts; expected 4, 4 and 0" % [health, bar, left]
	return ""


func test_s17_a_heart_never_heals_past_five() -> Variant:
	var saved := _fresh_run()
	var arena := await _open_quiet_arena()
	var fighter := arena.get_node("Field/Actors/Fighter") as Node2D
	var heart := (load(HEART_SCENE) as PackedScene).instantiate() as Area2D
	heart.position = fighter.position + Vector2(14, 0)
	arena.get_node("Field/Actors").add_child(heart)
	await _hold([&"move_right"], 20)
	var health := _health()
	arena.free()
	_restore_saves(saved)
	return "" if health == 5 else "a heart at full health gave %d, expected 5" % health


# Crates are on walls: they stop the fighter and hide them from a turret.
func test_s17_a_crate_blocks_the_fighter_and_the_shot() -> Variant:
	var crate := await _lone(CRATE_SCENE, Vector2(1050, 500))
	var turret := await _lone_turret(Vector2(1000, 495))
	turret.process_mode = Node.PROCESS_MODE_DISABLED
	turret.call(&"aim_at", Vector2(1100, 495))
	var fits: bool = turret.call(&"shot_fits")
	turret.free()
	crate.free()
	return "" if not fits else "a turret's shot_fits() is true with a crate in the way"


# Step 18: bug hunt -------------------------------------------------------

const ROOM_SCENE := "res://scenes/practice_room.tscn"
## The Practice Room once its five bugs are fixed: every object's line in
## the layer report.
const ROOM_REPORT: PackedStringArray = [
	"WallTop: walls > -",
	"WallBottom: walls > -",
	"WallLeft: walls > -",
	"WallRight: walls > -",
	"Turret: turrets > -",
	"Turret/Hurtbox: enemy_hurt > -",
	"Pot: props > -",
	"Heart: pickups > fighter",
	"Fighter: fighter > walls,ledges,turrets,props",
	"Fighter/Hurtbox: player_hurt > -",
	"Fighter/SwingBox: - > enemy_shot,props",
]


# The Practice Room in the tree, with a fresh run, two physics frames later.
func _open_room() -> Node2D:
	var room := (load(ROOM_SCENE) as PackedScene).instantiate() as Node2D
	add_child(room)
	await _wait_physics(2)
	return room


func test_s18_layer_report_lists_the_fixed_room() -> Variant:
	if load(ROOM_SCENE) == null:
		return "%s is missing" % ROOM_SCENE
	var saved := _fresh_run()
	var room := await _open_room()
	var report := room.get_node_or_null("LayerReport")
	var err := ""
	if report == null or not report.has_method(&"report"):
		err = "the Practice Room needs the layer report scene, named LayerReport"
	else:
		var lines: PackedStringArray = (report.call(&"report") as String).split("\n")
		for want in ROOM_REPORT:
			if want not in lines:
				err = "the layer report has no line '%s'; it reads: %s" % [want, " | ".join(lines)]
				break
	room.free()
	_restore_saves(saved)
	return err


func test_s18_f3_shows_and_hides_the_report() -> Variant:
	var saved := _fresh_run()
	var room := await _open_room()
	var report := room.get_node("LayerReport") as CanvasLayer
	var states: Array[bool] = [report.visible]
	for i in 2:
		var key := InputEventKey.new()
		key.keycode = KEY_F3
		key.pressed = true
		Input.parse_input_event(key)
		await get_tree().process_frame
		await get_tree().process_frame
		states.append(report.visible)
	var text := (report.get_node("Panel/Label") as Label).text
	room.free()
	_restore_saves(saved)
	if states != [false, true, false]:
		return "the report's visibility went %s over two presses of F3, expected [false, true, false]" % [states]
	if not text.contains("Fighter: fighter > "):
		return "the report's label doesn't list the fighter: '%s'" % text
	return ""


func test_s18_report_counts_shots_on_one_line() -> Variant:
	var saved := _fresh_run()
	var room := await _open_room()
	(room.get_node("Actors/Turret") as Node).process_mode = Node.PROCESS_MODE_DISABLED
	for i in 3:
		var shot := (load(SHOT_SCENE) as PackedScene).instantiate() as Area2D
		room.get_node("Actors/Shots").add_child(shot)
		shot.position = Vector2(100 + i * 20, 40)
	var lines: PackedStringArray = (room.get_node("LayerReport").call(&"report") as String).split("\n")
	room.free()
	_restore_saves(saved)
	if "Shot: enemy_shot > walls,player_hurt  x3" not in lines:
		return "three shots must share the line 'Shot: enemy_shot > walls,player_hurt  x3'; the report reads: %s" % " | ".join(lines)
	return ""


# The room as the lesson's node table first builds it: five settings wrong.
# `bug` is the one to put in: 1 to 5.
func _bug(room: Node, bug: int) -> void:
	match bug:
		1:  # The turret's hurtbox is on the fighter's layer.
			(room.get_node("Actors/Turret/Hurtbox") as Area2D).collision_layer = _bits(["player_hurt"])
		2:  # The swing looks for knocked-back shots, not the turret's.
			(room.get_node("Actors/Fighter/SwingBox") as Area2D).collision_mask = _bits(["player_shot", "props"])
		3:  # The right wall is on ledges.
			(room.get_node("WallRight") as StaticBody2D).collision_layer = _bits(["ledges"])
		4:  # The pot is on walls.
			(room.get_node("Actors/Pot") as StaticBody2D).collision_layer = _bits(["walls"])
		5:  # The heart looks for turrets.
			(room.get_node("Actors/Heart") as Area2D).collision_mask = _bits(["turrets"])


# Bug 1's symptom: the turret's own shots hit it, and the third destroys it.
func test_s18_bug_1_the_turret_destroys_itself() -> Variant:
	var saved := _fresh_run()
	var outcomes: Array[bool] = []
	for bugged: bool in [true, false]:
		var room := await _open_room()
		(room.get_node("Actors/Fighter") as Node2D).position = Vector2(200, 60)
		if bugged:
			_bug(room, 1)
		await _wait_physics(300)
		outcomes.append(room.get_node("Actors/Turret").call(&"is_destroyed"))
		room.free()
	_restore_saves(saved)
	if outcomes != [true, false]:
		return "after five seconds the turret is destroyed: %s with the bug, %s without; expected true, false" % outcomes
	return ""


# Bug 2's symptom: the swing passes through a shot, which then hurts.
func test_s18_bug_2_the_swing_passes_through_shots() -> Variant:
	var saved := _fresh_run()
	var healths: Array[int] = []
	for bugged: bool in [true, false]:
		get_tree().root.get_node("Saves").call(&"new_run", 1)
		var room := await _open_room()
		(room.get_node("Actors/Turret") as Node).process_mode = Node.PROCESS_MODE_DISABLED
		if bugged:
			_bug(room, 2)
		var fighter := room.get_node("Actors/Fighter") as CharacterBody2D
		await _hold([&"move_left"], 3)
		var shot := (load(SHOT_SCENE) as PackedScene).instantiate() as Area2D
		room.get_node("Actors/Shots").add_child(shot)
		shot.position = fighter.position + Vector2(-26, -3)
		shot.call(&"launch", Vector2.RIGHT)
		await _wait_physics(4)
		await _tap(&"swing")
		await _wait_physics(20)
		healths.append(_health())
		room.free()
	_restore_saves(saved)
	if healths != [4, 5]:
		return "after swinging at a shot, health is %d with the bug and %d without; expected 4 and 5" % healths
	return ""


# Bug 3's symptom: a shot leaves through the right wall.
func test_s18_bug_3_shots_leave_through_the_wall() -> Variant:
	var saved := _fresh_run()
	var left_room: Array[bool] = []
	for bugged: bool in [true, false]:
		var room := await _open_room()
		(room.get_node("Actors/Turret") as Node).process_mode = Node.PROCESS_MODE_DISABLED
		if bugged:
			_bug(room, 3)
		await _wait_physics(2)
		var shot := (load(SHOT_SCENE) as PackedScene).instantiate() as Area2D
		room.get_node("Actors/Shots").add_child(shot)
		shot.position = Vector2(280, 40)
		shot.call(&"launch", Vector2.RIGHT)
		await _wait_physics(40)
		left_room.append(is_instance_valid(shot) and shot.position.x > 322.0)
		room.free()
	_restore_saves(saved)
	if left_room != [true, false]:
		return "a shot fired at the right wall left the room: %s with the bug, %s without; expected true, false" % left_room
	return ""


# Bug 4's symptom: the pot stops a shot, and the fighter's swing can't
# matter: the turret also takes it for a wall and won't fire through it.
func test_s18_bug_4_a_pot_stops_shots() -> Variant:
	var saved := _fresh_run()
	var stopped: Array[bool] = []
	var fits: Array[bool] = []
	for bugged: bool in [true, false]:
		var room := await _open_room()
		var turret := room.get_node("Actors/Turret") as Node2D
		if bugged:
			_bug(room, 4)
		await _wait_physics(28)
		(turret.get_node("FireTimer") as Timer).stop()
		fits.append(turret.call(&"shot_fits"))
		var pot := room.get_node("Actors/Pot") as Node2D
		var shot := (load(SHOT_SCENE) as PackedScene).instantiate() as Area2D
		room.get_node("Actors/Shots").add_child(shot)
		shot.position = pot.position + Vector2(-24, -3)
		shot.call(&"launch", Vector2.RIGHT)
		stopped.append(await _gone_within(shot, 30))
		room.free()
	_restore_saves(saved)
	if stopped != [true, false]:
		return "a shot fired at the pot burst on it: %s with the bug, %s without; expected true, false" % stopped
	if fits != [false, true]:
		return "with the fighter behind the pot, the turret's shot_fits() is %s with the bug and %s without; expected false, true" % fits
	return ""


# Bug 5's symptom: the fighter walks over the heart and nothing happens.
func test_s18_bug_5_the_heart_cannot_be_picked_up() -> Variant:
	var saved := _fresh_run()
	var healths: Array[int] = []
	for bugged: bool in [true, false]:
		var room := await _open_room()
		(room.get_node("Actors/Turret") as Node).process_mode = Node.PROCESS_MODE_DISABLED
		if bugged:
			_bug(room, 5)
		get_tree().root.get_node("Game").call(&"set_health", 3)
		var fighter := room.get_node("Actors/Fighter") as CharacterBody2D
		fighter.position = (room.get_node("Actors/Heart") as Node2D).position + Vector2(-20, 0)
		await _hold([&"move_right"], 25)
		healths.append(_health())
		room.free()
	_restore_saves(saved)
	if healths != [3, 4]:
		return "after walking over the heart, health is %d with the bug and %d without; expected 3 and 4" % healths
	return ""


# Step 19: waves, the win and the best wave -------------------------------

## Each wave's turrets: a kind and the spawn marker it rises at.
const WAVES: Array[Array] = [
	[["red", "BalconyLeft"]],
	[["red", "TerraceLeft"], ["red", "TerraceRight"]],
	[["blue", "BalconyRight"], ["red", "PitLeft"]],
	[["blue", "PitLeft"], ["blue", "PitRight"], ["red", "BalconyLeft"]],
	[["green", "BalconyRight"], ["red", "TerraceLeft"], ["red", "TerraceRight"]],
	[["green", "TerraceLeft"], ["green", "TerraceRight"], ["blue", "BalconyLeft"]],
	[["red", "PitLeft"], ["red", "PitRight"], ["blue", "BalconyLeft"], ["blue", "BalconyRight"]],
	[["green", "BalconyLeft"], ["green", "BalconyRight"], ["blue", "TerraceLeft"], ["blue", "TerraceRight"], ["red", "PitLeft"]],
]
const SPAWNS: Dictionary[String, Vector2] = {
	"BalconyLeft": Vector2(104, 41), "BalconyRight": Vector2(216, 41),
	"TerraceLeft": Vector2(40, 105), "TerraceRight": Vector2(280, 105),
	"PitLeft": Vector2(88, 137), "PitRight": Vector2(232, 137),
}


func test_s19_six_spawn_markers() -> Variant:
	var arena := (load(ARENA_SCENE) as PackedScene).instantiate()
	var spawns := arena.get_node_or_null("Field/Spawns")
	var err := "" if spawns != null else "Arena needs Field > Spawns"
	if err == "":
		for marker_name in SPAWNS:
			var marker := spawns.get_node_or_null(marker_name) as Marker2D
			if marker == null or marker.position != SPAWNS[marker_name]:
				err = "Spawns > %s must be a Marker2D at %s" % [marker_name, SPAWNS[marker_name]]
				break
	if err == "" and arena.get_node_or_null("Field/Actors/Turret") != null:
		err = "the turret placed by hand in step 11 must go: the waves raise the turrets now"
	arena.free()
	return err


func test_s19_eight_waves_match_the_table() -> Variant:
	var arena := (load(ARENA_SCENE) as PackedScene).instantiate()
	var waves: Array = arena.get(&"waves")
	arena.free()
	if waves.size() != WAVES.size():
		return "Arena's Waves holds %d waves, expected %d" % [waves.size(), WAVES.size()]
	for i in WAVES.size():
		var wave := waves[i] as Resource
		if wave == null or wave.resource_path != "res://data/wave_%d.tres" % (i + 1):
			return "Arena's Waves entry %d must be data/wave_%d.tres" % [i, i + 1]
		var turrets: Array = wave.get(&"turrets")
		var markers: Array = wave.get(&"markers")
		var got: Array = []
		for j in mini(turrets.size(), markers.size()):
			got.append([(turrets[j] as Resource).get(&"kind"), String(markers[j])])
		if turrets.size() != markers.size() or got != WAVES[i]:
			return "wave %d holds %s, expected %s" % [i + 1, got, WAVES[i]]
	return ""


# A laser can't be knocked back, so a green turret is only destroyed by
# another turret's shot: every wave with one needs a red or a blue too. And
# no two turrets of a wave share a hatch.
func test_s19_every_wave_can_be_cleared() -> Variant:
	var arena := (load(ARENA_SCENE) as PackedScene).instantiate()
	var waves: Array = arena.get(&"waves")
	arena.free()
	for i in waves.size():
		var kinds: Array = []
		for turret: Resource in (waves[i] as Resource).get(&"turrets"):
			kinds.append(turret.get(&"kind"))
		if "green" in kinds and "red" not in kinds and "blue" not in kinds:
			return "wave %d has only green turrets: nothing there can be knocked back at them" % (i + 1)
		var markers: Array = (waves[i] as Resource).get(&"markers")
		for marker: StringName in markers:
			if not SPAWNS.has(String(marker)):
				return "wave %d names the marker %s, which Spawns doesn't have" % [i + 1, marker]
			if markers.count(marker) > 1:
				return "wave %d raises two turrets at %s" % [i + 1, marker]
	return ""


# The turrets now standing or wrecked in the arena.
func _turrets(arena: Node) -> Array[Node2D]:
	var out: Array[Node2D] = []
	for child in arena.get_node("Field/Actors").get_children():
		if child.scene_file_path == TURRET_SCENE and not child.is_queued_for_deletion():
			out.append(child as Node2D)
	return out


func _strip_text(arena: Node, label: String) -> String:
	return (arena.get_node("Hud/Strip/" + label) as Label).text


func test_s19_a_wave_warns_then_raises_its_turrets() -> Variant:
	var saved := _fresh_run()
	get_tree().root.get_node("Saves").get(&"state")["wave"] = 2
	var arena := await _open_arena()
	await _wait_physics(20)
	var rings: Array[Vector2] = []
	for child in arena.get_node("Field/Actors").get_children():
		if child.scene_file_path == EFFECT_SCENE and (child as AnimatedSprite2D).animation == &"spawn_ring":
			rings.append((child as Node2D).position)
	var early := _turrets(arena).size()
	var wave_text := _strip_text(arena, "Wave")
	var count_text := _strip_text(arena, "Turrets")
	await _wait_physics(70)
	var risen: Array[Vector2] = []
	var kinds: Array = []
	for turret in _turrets(arena):
		risen.append(turret.position)
		kinds.append((turret.get(&"data") as Resource).get(&"kind"))
	var rings_left := 0
	for child in arena.get_node("Field/Actors").get_children():
		if child.scene_file_path == EFFECT_SCENE and not child.is_queued_for_deletion():
			rings_left += 1
	arena.free()
	_restore_saves(saved)
	var want: Array[Vector2] = [SPAWNS["TerraceLeft"], SPAWNS["TerraceRight"]]
	if rings != want or early != 0:
		return "a third of a second into wave 2 there are rings at %s and %d turrets; expected rings on both terrace hatches and no turret" % [rings, early]
	if wave_text != "2/8" or count_text != "2":
		return "the HUD shows wave '%s' and '%s' turrets, expected 2/8 and 2" % [wave_text, count_text]
	if risen != want or kinds != ["red", "red"] or rings_left != 0:
		return "1.5 s into wave 2 the turrets are %s at %s with %d rings left; expected two red ones on the terraces and no ring" % [kinds, risen, rings_left]
	return ""


# Destroys every standing turret, as three knocked-back shots each would.
func _destroy_all(arena: Node) -> void:
	for turret in _turrets(arena):
		if not turret.call(&"is_destroyed"):
			(turret.get_node("Hurtbox") as Area2D).call(&"take_hit", 9)
	await _wait_physics(2)


func test_s19_clearing_a_wave_saves_and_starts_the_next() -> Variant:
	var saved := _fresh_run()
	var game := get_tree().root.get_node("Game")
	game.call(&"set_health", 3)
	var arena := await _open_arena()
	await _first_turret(arena)
	await _destroy_all(arena)
	var wave: int = game.call(&"wave")
	var best: int = game.call(&"best_wave")
	var health := _health()
	var bar := (arena.get_node("Hud/Strip/Health") as TextureProgressBar).value
	var banner := arena.get_node("Hud/Banner") as CanvasItem
	var banner_shown := banner.visible
	var banner_text := (banner.get_node("Text") as Label).text
	var file := _read_json(TEST_SAVES + "/slot_1.json")
	var state: Dictionary = file.get("state", {})
	# Two seconds on the next wave's rings show; a second later its turrets.
	await _wait_physics(120 + 60 + 26)
	var next_turrets := _turrets(arena).size()
	var wave_text := _strip_text(arena, "Wave")
	var best_text := _strip_text(arena, "Best")
	var banner_gone := not banner.visible
	arena.free()
	_restore_saves(saved)
	if wave != 2 or best != 1 or health != 4 or bar != 4.0:
		return "after clearing wave 1 at 3 health: wave %d, best %d, health %d (bar %s); expected 2, 1, 4, 4" % [wave, best, health, bar]
	if not banner_shown or banner_text != "Wave 1 clear":
		return "the banner must show 'Wave 1 clear' (shown: %s, text: '%s')" % [banner_shown, banner_text]
	if state.get("wave") != 2.0 or state.get("best_wave") != 1.0:
		return "slot_1.json must be saved at once with wave 2 and best_wave 1; it holds %s" % state
	if next_turrets != 2 or wave_text != "2/8" or best_text != "Best 1" or not banner_gone:
		return "3.4 s later: %d turrets, wave '%s', '%s', banner gone %s; expected wave 2's two turrets, 2/8, Best 1, true" % [
				next_turrets, wave_text, best_text, banner_gone]
	return ""


func test_s19_clearing_the_last_wave_wins() -> Variant:
	var saved := _fresh_run()
	var game := get_tree().root.get_node("Game")
	var state: Dictionary = get_tree().root.get_node("Saves").get(&"state")
	state["wave"] = 8
	state["best_wave"] = 7
	var arena := await _open_arena()
	await _first_turret(arena)
	var count := _turrets(arena).size()
	await _destroy_all(arena)
	var end := arena.get_node("EndScreen") as CanvasLayer
	var heading := (end.get_node("Dim/Panel/Menu/Heading") as Label).text
	var next_shown := (end.get_node("Dim/Panel/Menu/Next") as Button).visible
	var shown := end.visible and get_tree().paused
	get_tree().paused = false
	var wins: int = game.call(&"wins")
	var wave: int = game.call(&"wave")
	var best: int = game.call(&"best_wave")
	var file := _read_json(TEST_SAVES + "/slot_1.json")
	arena.free()
	_restore_saves(saved)
	if count != 5:
		return "wave 8 raised %d turrets, expected 5" % count
	if not shown or heading != "Arena cleared" or next_shown:
		return "after wave 8 the end screen must say 'Arena cleared' with only Title (shown %s, heading '%s', other button %s)" % [
				shown, heading, next_shown]
	if wins != 1 or wave != 1 or best != 8:
		return "after the win: wins %d, wave %d, best %d; expected 1, 1, 8" % [wins, wave, best]
	if (file.get("state", {}) as Dictionary).get("wins") != 1.0:
		return "the win must be saved at once: slot_1.json holds %s" % file.get("state")
	return ""


# Done when, part 2: the best wave survives a reload, and a knock-out
# doesn't lower it.
func test_s19_best_wave_survives_reload_and_knock_out() -> Variant:
	var saved := _fresh_run()
	var game := get_tree().root.get_node("Game")
	var saves := get_tree().root.get_node("Saves")
	var arena := await _open_arena()
	await _first_turret(arena)
	await _destroy_all(arena)
	arena.free()
	# A new run in another slot, then back to the saved one.
	saves.call(&"new_run", 2)
	var loaded: bool = saves.call(&"load_run", 1)
	var best_loaded: int = game.call(&"best_wave")
	var wave_loaded: int = game.call(&"wave")
	# Knocked out on wave 2: Retry plays wave 2 again.
	game.call(&"set_health", 1)
	arena = (load(ARENA_SCENE) as PackedScene).instantiate() as Node2D
	get_tree().root.add_child(arena)
	get_tree().current_scene = arena
	await _wait_physics(2)
	_quiet(arena)
	var fighter := arena.get_node("Field/Actors/Fighter") as Node2D
	await _gone_within(_shoot(arena, fighter.position + Vector2(15, -3), Vector2.LEFT), 30)
	await get_tree().create_timer(1.4).timeout
	(arena.get_node("EndScreen/Dim/Panel/Menu/Next") as Button).pressed.emit()
	await get_tree().process_frame
	await get_tree().process_frame
	var best_after: int = game.call(&"best_wave")
	var wave_after: int = game.call(&"wave")
	var health_after := _health()
	var reloaded := get_tree().current_scene
	if reloaded != null:
		get_tree().current_scene = null
		reloaded.free()
	if is_instance_valid(arena):
		arena.free()
	get_tree().paused = false
	_restore_saves(saved)
	if not loaded or best_loaded != 1 or wave_loaded != 2:
		return "reloading the slot gave loaded %s, best %d, wave %d; expected true, 1, 2" % [loaded, best_loaded, wave_loaded]
	if best_after != 1 or wave_after != 2 or health_after != 5:
		return "after a knock-out and Retry: best %d, wave %d, health %d; expected 1, 2, 5" % [best_after, wave_after, health_after]
	return ""


func test_s19_a_rising_turret_does_not_fire() -> Variant:
	var home := _shot_home()
	var target := _target(Vector2(1260, 300))
	var turret := (load(TURRET_SCENE) as PackedScene).instantiate() as StaticBody2D
	turret.position = Vector2(1200, 300)
	add_child(turret)
	await _wait_physics(6)
	var head_hidden := not (turret.get_node("Head") as CanvasItem).visible
	var animation := String((turret.get_node("Base") as AnimatedSprite2D).animation)
	turret.call(&"fire")
	var early := home.get_child_count()
	await _wait_physics(24)
	turret.call(&"fire")
	var late := home.get_child_count()
	var head_shown := (turret.get_node("Head") as CanvasItem).visible
	turret.free()
	home.free()
	target.free()
	if not head_hidden or animation != "rise" or early != 0:
		return "0.1 s after it appears a turret must be rising: head hidden, base playing rise, unable to fire (head hidden %s, animation %s, shots %d)" % [
				head_hidden, animation, early]
	if not head_shown or late != 1:
		return "half a second on, the turret must be up and able to fire (head shown %s, shots %d)" % [head_shown, late]
	return ""


func _read_json(path: String) -> Dictionary:
	var text := FileAccess.get_file_as_string(path)
	var data: Variant = JSON.parse_string(text) if text != "" else null
	return data if data is Dictionary else {}
