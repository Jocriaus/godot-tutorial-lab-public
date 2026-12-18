# SPDX-License-Identifier: MIT
# Tests for Parts 2 and 3 (steps 8 to 25): one guard, from a navigation mesh to a
# chase, a search and the way back, then the clock, a catch and a letter.
# They reach the game only through paths, node names and dynamic calls, so this
# file loads in the project as it stands after any step.
extends Node

const VILLAGE_SCENE := "res://scenes/village.tscn"
const MAP_SCENE := "res://scenes/map.tscn"


# Step 8: bake the navigation mesh ------------------------------------------

const HOUSE := "res://scenes/house.tscn"
const HALL := "res://scenes/hall.tscn"
const WALL := "res://scenes/wall.tscn"
const HEDGE := "res://scenes/hedge.tscn"
const WELL := "res://scenes/well.tscn"
const STALL := "res://scenes/stall.tscn"

## Step 8's new scenes: the size of each one's collision Shape.
const VILLAGE_PIECES: Dictionary[String, Vector3] = {
	HALL: Vector3(10, 3, 6),
	WALL: Vector3(5, 2, 0.5),
	HEDGE: Vector3(4, 1.5, 1),
	STALL: Vector3(2.4, 1, 1),
}

## Where step 8's table puts each new piece of the village: its scene, its
## position and its turn about Y.
const LAYOUT: Dictionary[String, Array] = {
	"Houses/HouseBaker": [HOUSE, Vector3(-12, 0, -4), 90.0],
	"Houses/HouseField": [HOUSE, Vector3(-15, 0, 8), 90.0],
	"Houses/Inn": [HALL, Vector3(-7, 0, 18), 90.0],
	"Houses/Manor": [HALL, Vector3(0, 0, -19), 0.0],
	"Market/Well": [WELL, Vector3(0, 0, -2), 0.0],
	"Market/StallBaker": [STALL, Vector3(-5, 0, -6), 0.0],
	"Market/StallFruit": [STALL, Vector3(5, 0, -6), 0.0],
	"Market/StallCloth": [STALL, Vector3(5, 0, 1), -90.0],
	"Walls/WallSouth1": [WALL, Vector3(-9.75, 0, -13), 0.0],
	"Walls/WallSouth2": [WALL, Vector3(-4.75, 0, -13), 0.0],
	"Walls/WallSouth3": [WALL, Vector3(4.75, 0, -13), 0.0],
	"Walls/WallSouth4": [WALL, Vector3(9.75, 0, -13), 0.0],
	"Walls/WallWest1": [WALL, Vector3(-12, 0, -15.75), 90.0],
	"Walls/WallWest2": [WALL, Vector3(-12, 0, -20.75), 90.0],
	"Walls/HedgeEast1": [HEDGE, Vector3(12, 0, -15.25), 90.0],
	"Walls/HedgeEast2": [HEDGE, Vector3(12, 0, -21.25), 90.0],
}


func test_s08_village_pieces() -> Variant:
	for path: String in VILLAGE_PIECES:
		if not ResourceLoader.exists(path):
			return "make %s (step 8)" % path
		var piece := (load(path) as PackedScene).instantiate()
		var shape := piece.get_node_or_null("Shape") as CollisionShape3D
		var err := ""
		if not piece is StaticBody3D:
			err = "%s's root should be a StaticBody3D" % path.get_file()
		elif shape == null or not shape.shape is BoxShape3D:
			err = "%s needs a CollisionShape3D named Shape with a BoxShape3D" % path.get_file()
		elif not (shape.shape as BoxShape3D).size.is_equal_approx(VILLAGE_PIECES[path]):
			err = "%s's Shape should be %s, not %s" % [path.get_file(), VILLAGE_PIECES[path], (shape.shape as BoxShape3D).size]
		piece.free()
		if err != "":
			return err
	if not ResourceLoader.exists(WELL):
		return "make %s (step 8)" % WELL
	var well := (load(WELL) as PackedScene).instantiate()
	var ring := well.get_node_or_null("Shape") as CollisionShape3D
	var problem := ""
	if not well is StaticBody3D or ring == null or not ring.shape is CylinderShape3D:
		problem = "well.tscn should be a StaticBody3D with a CollisionShape3D named Shape holding a CylinderShape3D"
	elif not is_equal_approx((ring.shape as CylinderShape3D).radius, 1.0):
		problem = "the well's CylinderShape3D should have Radius 1"
	well.free()
	return problem


func test_s08_the_village_grows() -> Variant:
	var map := (load(MAP_SCENE) as PackedScene).instantiate()
	var err := ""
	for path: String in LAYOUT:
		var want: Array = LAYOUT[path]
		var piece := map.get_node_or_null(path) as Node3D
		if piece == null:
			err = "Map needs %s, an instance of %s" % [path, (want[0] as String).get_file()]
		elif piece.scene_file_path != want[0]:
			err = "%s should be an instance of %s" % [path, (want[0] as String).get_file()]
		elif not piece.position.is_equal_approx(want[1]):
			err = "%s should be at %s, not %s" % [path, want[1], piece.position]
		elif absf(wrapf(piece.rotation_degrees.y - (want[2] as float), -180.0, 180.0)) > 0.5:
			err = "%s should be turned %s° about Y, not %.1f°" % [path, want[2], piece.rotation_degrees.y]
		if err != "":
			break
	if err == "":
		err = _check_edge_and_stream(map)
	map.free()
	return err


func _check_edge_and_stream(map: Node) -> String:
	var edge := map.get_node_or_null("Edge")
	if not edge is StaticBody3D:
		return "Map needs a StaticBody3D named Edge: the hedge round the village"
	var shapes := edge.get_children().filter(func(n: Node) -> bool: return n is CollisionShape3D)
	if shapes.size() != 4:
		return "Edge needs four CollisionShape3D children, one for each side"
	var stream := map.get_node_or_null("Stream") as Node3D
	if not stream is StaticBody3D or not stream.position.is_equal_approx(Vector3(21.5, 0, 0)):
		return "Map needs a StaticBody3D named Stream at (21.5, 0, 0)"
	for shape_name: String in ["ShapeNorth", "ShapeSouth"]:
		var shape := stream.get_node_or_null(shape_name) as CollisionShape3D
		if shape == null or not shape.shape is BoxShape3D:
			return "Stream needs a CollisionShape3D named %s with a BoxShape3D" % shape_name
		if not (shape.shape as BoxShape3D).size.is_equal_approx(Vector3(3, 1, 21.5)):
			return "Stream's %s should be (3, 1, 21.5): a metre tall, so the mesh on top is its own island" % name
	if not map.get_node_or_null("Bridge") is Node3D:
		return "Map needs a Node3D named Bridge over the gap in the stream"
	return ""


func test_s08_navigation_region_settings() -> Variant:
	var map := (load(MAP_SCENE) as PackedScene).instantiate()
	var region := map.get_node_or_null("Navigation") as NavigationRegion3D
	var err := ""
	if region == null or region.navigation_mesh == null:
		err = "Map needs a NavigationRegion3D named Navigation with a NavigationMesh"
	else:
		var mesh := region.navigation_mesh
		if mesh.geometry_parsed_geometry_type != NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS:
			err = "set the NavigationMesh's Geometry > Parsed Geometry Type to Static Colliders"
		elif mesh.geometry_source_geometry_mode != NavigationMesh.SOURCE_GEOMETRY_GROUPS_WITH_CHILDREN:
			err = "set Geometry > Source Geometry Mode to Group With Children"
		elif not map.is_in_group(mesh.geometry_source_group_name):
			err = "add Map to the group %s (Node > Groups), so the bake reads the whole map" % mesh.geometry_source_group_name
		elif not is_equal_approx(mesh.agent_radius, 0.5) or not is_equal_approx(mesh.cell_size, 0.25):
			err = "keep Agent Radius 0.5 and Cells Size 0.25"
		elif mesh.region_min_size < 30.0:
			err = "set Regions > Min Size to 40, so the patches on roofs and inside buildings go"
	map.free()
	return err


# The saved mesh is baked: one walkable area on the ground, inside the edge.
func test_s08_mesh_is_baked() -> Variant:
	var map := (load(MAP_SCENE) as PackedScene).instantiate()
	var region := map.get_node_or_null("Navigation") as NavigationRegion3D
	var err := ""
	if region == null or region.navigation_mesh == null or region.navigation_mesh.get_polygon_count() == 0:
		err = "select Navigation and click Bake NavigationMesh, then save"
	else:
		var mesh := region.navigation_mesh
		for v: Vector3 in mesh.get_vertices():
			if v.y > 1.0:
				err = "the mesh has a patch %.1f m up, on a roof or the stream: set Min Size 40 and bake again" % v.y
				break
			if absf(v.x) > 31.0 or absf(v.z) > 23.0:
				err = "the mesh reaches %s, outside the edge hedge: bake again after adding Edge" % v
				break
		if err == "" and mesh.get_polygon_count() < 50:
			err = "the mesh has only %d polygons: is every building and wall in the map before the bake?" % mesh.get_polygon_count()
	map.free()
	return err


# A path from beside HouseWest to the road on its other side goes round the
# house, not through it.
func test_s08_path_goes_round_a_house() -> Variant:
	var village := await _open_village()
	var path := await _path(village, Vector3(-10, 0, 8), Vector3(-1, 0, 8))
	var err := ""
	if path.is_empty():
		err = "no path from (-10, 0, 8) to (-1, 0, 8): is the mesh baked?"
	elif _crosses(path, Rect2(-8.5, 5, 5, 6)):
		err = "the path goes through HouseWest: %s" % path
	elif _length(path) < 10.0:
		err = "the path is only %.1f m long: it should go round the house" % _length(path)
	_close(village)
	return err


# The stream can be crossed only at the bridge.
func test_s08_path_crosses_at_the_bridge() -> Variant:
	var village := await _open_village()
	var path := await _path(village, Vector3(15, 0, 12), Vector3(27, 0, 12))
	var err := ""
	if path.is_empty():
		err = "no path across the stream: is the bridge gap open in the Stream's shapes?"
	else:
		var on_bridge := false
		for point: Vector3 in path:
			if point.x > 20.0 and point.x < 23.0:
				on_bridge = on_bridge or absf(point.z) < 1.5
		if not on_bridge:
			err = "the path across the stream should use the bridge at z 0: %s" % path
		elif _crosses(path, Rect2(20, 1.5, 3, 21.5)):
			err = "the path walks through the water: %s" % path
	_close(village)
	return err


# Moving a house and baking again changes the paths: the hole moves with it.
func test_s08_bake_again_after_a_move() -> Variant:
	var village := await _open_village()
	var before := await _path(village, Vector3(-10, 0, 8), Vector3(-1, 0, 8))
	var house := village.get_node("Map/Houses/HouseWest") as Node3D
	var region := village.get_node("Map/Navigation") as NavigationRegion3D
	# Every map shares the saved NavigationMesh; bake a copy, so the tests
	# after this one still get the saved mesh.
	region.navigation_mesh = region.navigation_mesh.duplicate() as NavigationMesh
	house.position = Vector3(-24, 0, 8)
	region.bake_navigation_mesh()
	await region.bake_finished
	var after := before
	for i in 60:
		await get_tree().physics_frame
		after = NavigationServer3D.map_get_path(village.get_world_3d().navigation_map, Vector3(-10, 0, 8), Vector3(-1, 0, 8), true)
		if after != before and not after.is_empty():
			break
	var err := ""
	if before.is_empty() or after.is_empty():
		err = "no path before or after baking again"
	elif _length(after) > 9.5:
		err = "with HouseWest moved away the path should be straight (9 m), but it is %.1f m: %s" % [_length(after), after]
	_close(village)
	return err


# Step 9: a guard walks to a point ------------------------------------------

const GUARD_SCENE := "res://scenes/guard.tscn"
## The guard's layers, bottom to top, and the SpriteFrames each shows.
const GUARD_LAYERS: Dictionary[String, String] = {
	"Body": "char_folk_0bas_body_v01",
	"Outfit": "char_folk_1out_tabd_v01",
	"Hat": "char_folk_5hat_helm_v01",
	"Spear": "char_folk_6tla_sper_v01",
	"Lantern": "char_folk_7tlb_lant_v01",
}


func test_s09_people_layer() -> Variant:
	var layer: String = ProjectSettings.get_setting("layer_names/3d_physics/layer_3", "")
	if layer != "people":
		return "name 3D physics layer 3 'people' (Project Settings > Layer Names > 3D Physics)"
	return ""


func test_s09_guard_scene() -> Variant:
	if not ResourceLoader.exists(GUARD_SCENE):
		return "make res://scenes/guard.tscn"
	var guard := (load(GUARD_SCENE) as PackedScene).instantiate()
	var err := _check_guard(guard)
	guard.free()
	return err


func _check_guard(guard: Node) -> String:
	if not guard is CharacterBody3D:
		return "the guard's root should be a CharacterBody3D"
	var body := guard as CharacterBody3D
	if body.collision_layer != 4 or body.collision_mask != 1:
		return "the guard should be on layer 3 (people) only and collide with layer 1 (world) only"
	var doll := guard.get_node_or_null("Doll")
	if doll == null or not (doll.get_script() as Script) or (doll.get_script() as Script).resource_path != "res://scripts/doll.gd":
		return "the guard needs a Node3D named Doll with doll.gd, as the messenger has"
	var offset := -1.0
	for layer_name: String in GUARD_LAYERS:
		var layer := doll.get_node_or_null(layer_name) as AnimatedSprite3D
		if layer == null or layer.sprite_frames == null:
			return "Doll needs an AnimatedSprite3D named %s" % layer_name
		if layer.sprite_frames.resource_path.get_file().get_basename() != GUARD_LAYERS[layer_name]:
			return "%s should show %s.tres" % [layer_name, GUARD_LAYERS[layer_name]]
		if layer.sorting_offset <= offset:
			return "each layer's Sorting > Offset should be above the one before: Body 0, Outfit 0.01, Hat 0.02, Spear 0.03, Lantern 0.04"
		offset = layer.sorting_offset
		if layer.billboard != BaseMaterial3D.BILLBOARD_FIXED_Y or not is_equal_approx(layer.pixel_size, 0.05):
			return "%s should be a Y-Billboard with Pixel Size 0.05, like the messenger's layers" % layer_name
	if (doll.get_node("Lantern") as Node3D).visible:
		return "hide the Lantern layer: the guard lights it only at night"
	var agent := guard.get_node_or_null("Agent") as NavigationAgent3D
	if agent == null:
		return "the guard needs a NavigationAgent3D named Agent"
	if not is_equal_approx(agent.path_desired_distance, 0.5) or not is_equal_approx(agent.target_desired_distance, 0.5):
		return "set the Agent's Path Desired Distance and Target Desired Distance to 0.5"
	if not is_equal_approx(agent.path_height_offset, 0.5):
		return "set the Agent's Path Height Offset to 0.5: the mesh lies half a metre above the ground"
	return ""


# A guard sent from the market to behind HouseWest walks round the house and
# arrives in about five seconds.
func test_s09_guard_walks_round_a_house() -> Variant:
	var world := await _open_world()
	var guard := (load(GUARD_SCENE) as PackedScene).instantiate() as CharacterBody3D
	guard.position = Vector3(-2, 0, 2)
	world.add_child(guard)
	var arrived := [-1]
	guard.connect(&"arrived", func() -> void: arrived[0] = 1)
	guard.call(&"go_to", Vector3(-10.5, 0, 8))
	var frames := 0
	var walked := false
	while arrived[0] < 0 and frames < 600:
		await get_tree().physics_frame
		frames += 1
		walked = walked or _layer_animations(guard).has("walk_left")
	var path := (guard.get_node("Agent") as NavigationAgent3D).get_current_navigation_path()
	var err := ""
	if arrived[0] < 0:
		err = "the guard didn't arrive in 10 s; it got to %s" % guard.global_position
	elif _crosses(path, Rect2(-8.5, 5, 5, 6)):
		err = "the guard's path goes through HouseWest: %s" % path
	elif frames < 240 or frames > 420:
		err = "the walk round the house took %d frames; at 2 m/s it should take about 320" % frames
	elif guard.global_position.distance_to(Vector3(-10.5, 0, 8)) > 0.6:
		err = "the guard stopped %.2f m from the point: Target Desired Distance should be 0.5" % guard.global_position.distance_to(Vector3(-10.5, 0, 8))
	elif not walked:
		err = "the guard's doll should play walk_left while it walks west"
	else:
		await _wait_physics(5)
		var playing := _layer_animations(guard)
		if playing.is_empty() or not playing[0].begins_with("idle_") or guard.velocity.length() > 0.01:
			err = "after arriving the guard should stand still and play idle, not %s" % [playing]
	_close(world)
	return err


# The map on its own, as a world to put a guard in, with a camera looking
# north as the village's does at the start, so dolls pick their facings.
func _open_world() -> Node3D:
	var world := (load(MAP_SCENE) as PackedScene).instantiate() as Node3D
	var camera := Camera3D.new()
	camera.position = Vector3(0, 16, 20)
	camera.rotation_degrees.x = -45.0
	world.add_child(camera)
	add_child(world)
	camera.make_current()
	await _wait_physics(2)
	return world


# The animation each of a character's doll layers plays, bottom to top.
func _layer_animations(character: Node) -> Array[String]:
	var out: Array[String] = []
	for layer in character.get_node("Doll").get_children():
		if layer is AnimatedSprite3D and (layer as AnimatedSprite3D).sprite_frames != null:
			out.append(String((layer as AnimatedSprite3D).animation))
	return out


# Step 10: a patrol route ----------------------------------------------------

const ROUTE_POINT_SCRIPT := "res://scripts/route_point.gd"
## The village's market patrol: each point's position, wait, look_round and
## the way it faces (its −Z axis).
const MARKET_ROUTE: Dictionary[String, Array] = {
	"SouthEast": [Vector3(7, 0, 3.5), 0.0, false, Vector3.FORWARD],
	"NorthEast": [Vector3(7, 0, -7.5), 2.0, true, Vector3.RIGHT],
	"NorthWest": [Vector3(-7, 0, -7.5), 0.0, false, Vector3.FORWARD],
	"SouthWest": [Vector3(-7, 0, 3.5), 3.0, true, Vector3.LEFT],
}


func test_s10_route_point_script() -> Variant:
	if not ResourceLoader.exists(ROUTE_POINT_SCRIPT):
		return "make res://scripts/route_point.gd"
	var point := (load(ROUTE_POINT_SCRIPT) as GDScript).new() as Node
	var err := ""
	if not point is Marker3D:
		err = "route_point.gd should extend Marker3D"
	elif not point.get(&"wait") is float or not point.get(&"look_round") is bool:
		err = "RoutePoint needs `@export var wait := 0.0` and `@export var look_round := false`"
	point.free()
	return err


func test_s10_village_has_the_market_route() -> Variant:
	var village := (load(VILLAGE_SCENE) as PackedScene).instantiate()
	var guard := village.get_node_or_null("Guard")
	var route := village.get_node_or_null("MarketRoute")
	var err := ""
	if guard == null or route == null:
		err = "the Village needs the Guard and a Node3D named MarketRoute"
	elif guard.get(&"route") != route:
		err = "set the Guard's Route to MarketRoute"
	elif route.get_child_count() != MARKET_ROUTE.size():
		err = "MarketRoute needs the four points SouthEast, NorthEast, NorthWest and SouthWest"
	else:
		for i in route.get_child_count():
			var point := route.get_child(i) as Node3D
			var want: Array = MARKET_ROUTE.values()[i]
			if point.name != MARKET_ROUTE.keys()[i]:
				err = "MarketRoute's point %d should be %s, not %s" % [i + 1, MARKET_ROUTE.keys()[i], point.name]
			elif not point.position.is_equal_approx(want[0]):
				err = "%s should be at %s" % [point.name, want[0]]
			elif not is_equal_approx(point.get(&"wait"), want[1]) or point.get(&"look_round") != want[2]:
				err = "%s should wait %s s with Look Round %s" % [point.name, want[1], "on" if want[2] else "off"]
			elif (want[1] as float) > 0.0 and not (-point.basis.z).is_equal_approx(want[3]):
				err = "%s should face %s (its −Z axis): check its Rotation" % [point.name, want[3]]
			if err != "":
				break
	village.free()
	return err


# A guard on a three-point route walks to each point in order, back to the
# first after the last, and waits a second at the point that says so,
# looking round and facing the way the marker points.
func test_s10_guard_patrols_in_order_and_waits() -> Variant:
	var world := await _open_world()
	var route := Node3D.new()
	world.add_child(route)
	var points: Array[Vector3] = [Vector3(6, 0, 3), Vector3(6, 0, -3), Vector3(-6, 0, -3)]
	for i in points.size():
		var point := (load(ROUTE_POINT_SCRIPT) as GDScript).new() as Marker3D
		point.position = points[i]
		if i == 1:
			point.set(&"wait", 1.0)
			point.set(&"look_round", true)
			point.rotation_degrees.y = -90.0
		route.add_child(point)
	var guard := (load(GUARD_SCENE) as PackedScene).instantiate() as CharacterBody3D
	guard.position = Vector3(6, 0, 6)
	guard.set(&"route", route)
	var arrivals: Array[Vector3] = []
	var frames: Array[int] = []
	var frame := [0]
	guard.connect(&"arrived", func() -> void:
		arrivals.append(guard.global_position)
		frames.append(frame[0]))
	world.add_child(guard)
	var waited := -1
	var looked := ""
	while arrivals.size() < 4 and frame[0] < 1500:
		await get_tree().physics_frame
		frame[0] += 1
		if arrivals.size() == 2:
			if looked == "":
				await get_tree().process_frame
				looked = _layer_animations(guard)[0]
			if waited < 0 and guard.global_position.distance_to(arrivals[1]) > 0.05:
				waited = frame[0] - frames[1]
	var err := ""
	if arrivals.size() < 4:
		err = "in 25 s the guard reached only %d points: %s" % [arrivals.size(), arrivals]
	else:
		var want: Array[Vector3] = [points[0], points[1], points[2], points[0]]
		for i in 4:
			if arrivals[i].distance_to(want[i]) > 0.6:
				err = "arrival %d was at %s, but the route's point there is %s: the guard should walk the points in order and loop" % [i + 1, arrivals[i], want[i]]
				break
		if err == "" and (waited < 54 or waited > 70):
			err = "the guard waited %d frames at the point with Wait 1 s; it should be about 60" % waited
		if err == "" and looked != "look_right":
			err = "waiting at a point facing east with Look Round on, the guard should play look_right, not %s" % looked
	_close(world)
	return err


# Step 11: what a guard sees -------------------------------------------------

const MESSENGER_SCENE := "res://scenes/messenger.tscn"


func test_s11_guard_sight_nodes() -> Variant:
	var guard := (load(GUARD_SCENE) as PackedScene).instantiate()
	var err := _check_sight(guard)
	guard.free()
	return err


func _check_sight(guard: Node) -> String:
	var sight := guard.get_node_or_null("Sight") as Area3D
	if sight == null or not sight.get_node_or_null("Shape") is CollisionShape3D:
		return "the guard needs an Area3D named Sight with a CollisionShape3D named Shape"
	if sight.collision_layer != 0 or sight.collision_mask != 2:
		return "Sight should be on no layer and watch layer 2 (the messenger) only"
	var ray := guard.get_node_or_null("Ray") as RayCast3D
	if ray == null or not is_equal_approx(ray.position.y, 1.4) or ray.collision_mask != 1:
		return "the guard needs a RayCast3D named Ray at eye height (y 1.4) that hits layer 1 (world) only"
	var cone := guard.get_node_or_null("Cone") as MeshInstance3D
	if cone == null:
		return "the guard needs a MeshInstance3D named Cone"
	var material := cone.material_override as StandardMaterial3D
	if material == null or material.shading_mode != BaseMaterial3D.SHADING_MODE_UNSHADED 			or material.transparency != BaseMaterial3D.TRANSPARENCY_ALPHA or not material.vertex_color_use_as_albedo:
		return "Cone's Material Override should be a StandardMaterial3D: Transparency Alpha, Shading Unshaded, Vertex Color > Use as Albedo on"
	if cone.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
		return "turn Cone's Cast Shadow off"
	if (guard.get_node("Agent") as NavigationAgent3D).debug_enabled:
		return "turn the Agent's Debug > Enabled off: the cone shows what the guard is up to now"
	return ""


# In the open market, a guard facing north sees the messenger 5 m ahead, and
# the cone turns red.
func test_s11_guard_sees_ahead() -> Variant:
	var parts := await _sight_world(Vector3(2, 0, 4), Vector3.FORWARD, Vector3(2, 0, -1))
	var guard := parts[1]
	var err := ""
	if guard.get(&"seen") != parts[2]:
		err = "a guard facing north should see the messenger 5 m north of them in the open, but seen is %s" % guard.get(&"seen")
	elif not _fan_is(guard, "SEEN_COLOR"):
		err = "while the guard sees the messenger the cone should be SEEN_COLOR"
	elif _fan_reach(guard, Vector3.FORWARD) < 11.9:
		err = "with nothing in the way the cone should reach 12 m ahead, but it reaches %.2f m" % _fan_reach(guard, Vector3.FORWARD)
	_close(parts[0])
	return err


# The guard sees nobody outside the cone's 90 degrees or past 12 m, and the
# cone turns with them.
func test_s11_guard_sees_only_inside_the_cone() -> Variant:
	var parts := await _sight_world(Vector3(2, 0, 4), Vector3.FORWARD, Vector3(-4, 0, -1))
	var guard := parts[1]
	var messenger := parts[2]
	var err := ""
	if guard.get(&"seen") != null or guard.call(&"sees", messenger):
		err = "the messenger 50 degrees to the guard's left is outside a 90 degree cone; the guard shouldn't see them"
	else:
		messenger.global_position = Vector3(2, 0, -9.5)
		await _wait_physics(3)
		if guard.call(&"sees", messenger):
			err = "the messenger 13.5 m away is past the guard's 12 m sight range"
	if err == "":
		messenger.global_position = Vector3(2, 0, -1)
		guard.call(&"face", Vector3.RIGHT)
		await _wait_physics(3)
		if guard.get(&"seen") != null:
			err = "a guard turned to face east shouldn't see the messenger to their north: turn Sight with the guard's heading"
	if err == "":
		messenger.global_position = Vector3(8, 0, 4)
		await _wait_physics(3)
		if guard.get(&"seen") != messenger:
			err = "a guard facing east should see the messenger 6 m east of them"
		elif not _fan_is(guard, "SEEN_COLOR"):
			err = "the cone should turn SEEN_COLOR when the guard sees the messenger"
	_close(parts[0])
	return err


# A house between them hides the messenger, though they are in the cone's
# range and angle, and the cone stops at the house's wall 2.5 m away.
func test_s11_walls_block_the_view() -> Variant:
	var parts := await _sight_world(Vector3(-1, 0, 8), Vector3.LEFT, Vector3(-11, 0, 8))
	var guard := parts[1]
	var sight := guard.get_node("Sight") as Area3D
	var err := ""
	if not sight.get_overlapping_bodies().has(parts[2]):
		err = "the messenger 10 m ahead should be inside the Sight area: the shape is 12 m long and 90 degrees wide, pointing the way the guard faces"
	elif guard.get(&"seen") != null:
		err = "HouseWest stands between the guard and the messenger; the ray from the guard's eyes should hit it, so the guard sees nobody"
	elif absf(_fan_reach(guard, Vector3.LEFT) - 2.5) > 0.1:
		err = "the cone should stop at HouseWest's wall, 2.5 m ahead, but it reaches %.2f m" % _fan_reach(guard, Vector3.LEFT)
	elif not _fan_is(guard, "CONE_COLOR"):
		err = "while the guard sees nobody the cone should be CONE_COLOR"
	_close(parts[0])
	return err


# The map with a guard facing one way and the messenger, standing still.
func _sight_world(guard_at: Vector3, facing: Vector3, messenger_at: Vector3) -> Array[Node3D]:
	var world := await _open_world()
	var guard := (load(GUARD_SCENE) as PackedScene).instantiate() as Node3D
	guard.position = guard_at
	world.add_child(guard)
	guard.call(&"face", facing)
	var messenger := (load(MESSENGER_SCENE) as PackedScene).instantiate() as Node3D
	messenger.position = messenger_at
	world.add_child(messenger)
	await _wait_physics(3)
	return [world, guard, messenger]


# How far the guard's cone mesh reaches along a direction.
func _fan_reach(guard: Node, direction: Vector3) -> float:
	var mesh := (guard.get_node("Cone") as MeshInstance3D).mesh
	var reach := 0.0
	for corner: Vector3 in mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		reach = maxf(reach, corner.dot(direction))
	return reach


# Whether the guard's cone mesh is drawn in one of guard.gd's colours, named.
# A mesh keeps vertex colours as bytes, so 0.28 comes back as 71/255: near
# enough.
func _fan_is(guard: Node, color_name: String) -> bool:
	var mesh := (guard.get_node("Cone") as MeshInstance3D).mesh
	if mesh == null or mesh.get_surface_count() == 0:
		return false
	var color: Color = (guard.get_script() as Script).get_script_constant_map()[color_name]
	var drawn: Color = (mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR] as PackedColorArray)[0]
	return Vector4(drawn.r, drawn.g, drawn.b, drawn.a).distance_to(Vector4(color.r, color.g, color.b, color.a)) < 0.01


# Step 12: suspicion ----------------------------------------------------------

func test_s12_guard_emote_nodes() -> Variant:
	var guard := (load(GUARD_SCENE) as PackedScene).instantiate()
	var err := _check_emote(guard)
	guard.free()
	return err


func _check_emote(guard: Node) -> String:
	var emote := guard.get_node_or_null("Emote") as AnimatedSprite3D
	if emote == null or emote.sprite_frames == null 			or emote.sprite_frames.resource_path != "res://assets/art/village_emotes.tres":
		return "the guard needs an AnimatedSprite3D named Emote showing village_emotes.tres"
	if not emote.fixed_size or emote.billboard != BaseMaterial3D.BILLBOARD_ENABLED or not emote.no_depth_test:
		return "Emote needs Fixed Size on, Billboard Enabled and No Depth Test on"
	if emote.visible:
		return "hide Emote: the guard shows it only when suspicious"
	for sound: String in ["Question", "Alert"]:
		var player := guard.get_node_or_null(sound) as AudioStreamPlayer3D
		var file := "sfx_%s.wav" % sound.to_lower()
		if player == null or player.stream == null or player.stream.resource_path.get_file() != file:
			return "the guard needs an AudioStreamPlayer3D named %s playing %s" % [sound, file]
		if player.bus != &"SFX":
			return "%s should play on the SFX bus, so the Options' sound volume sets it" % sound
	return ""


# The meter fills in about a second 2 m in front of the guard, in about 2.6 s
# at 10 m, and at the cone's edge takes nearly twice as long as straight
# ahead at the same distance.
func test_s12_meter_fill_times() -> Variant:
	var guard := (load(GUARD_SCENE) as PackedScene).instantiate()
	var cases: Array[Array] = [
		[2.0, 0.0, 0.917], [10.0, 0.0, 2.583], [6.0, 0.0, 1.75], [6.0, 40.0, 3.306], [12.0, 45.0, 6.0],
	]
	var err := ""
	for case in cases:
		var time: float = guard.call(&"fill_time", case[0], case[1])
		if absf(time - float(case[2])) > 0.01:
			err = "seen %.0f m away and %.0f degrees off, the meter should take %.2f s to fill, not %.2f" 					% [case[0], case[1], case[2], time]
			break
	guard.free()
	return err


# And it does fill at that rate: 1.75 s for the messenger 6 m ahead.
func test_s12_meter_fills_in_the_world() -> Variant:
	var parts := await _sight_world(Vector3(2, 0, 4), Vector3.FORWARD, Vector3(2, 0, -2))
	var guard := parts[1]
	var before: float = guard.get(&"suspicion")
	await _wait_physics(30)
	var rate := (float(guard.get(&"suspicion")) - before) * 2.0
	_close(parts[0])
	if absf(rate - 1.0 / 1.75) > 0.05:
		return "seen 6 m straight ahead, the meter should fill at %.2f a second, but fills at %.2f" % [1.0 / 1.75, rate]
	return ""


## Behind HouseWest and out of range: where a test hides the messenger.
const HIDDEN := Vector3(-11, 0, 8)


# Seen up close, the guard shows "?", then "!" and emits spotted once. (How
# the "!" goes again changes with the states of steps 13 and 14; a glimpse
# fading is the next test.)
func test_s12_question_then_alert() -> Variant:
	var parts := await _sight_world(Vector3(2, 0, 4), Vector3.FORWARD, Vector3(2, 0, 2))
	var guard := parts[1]
	var emote := guard.get_node("Emote") as AnimatedSprite3D
	var spotted: Array[Node] = []
	guard.connect(&"spotted", func(body: Node3D) -> void: spotted.append(body))
	await _wait_physics(10)
	var err := ""
	if not emote.visible or emote.animation != &"question" or emote.scale.x >= 0.9:
		err = "a moment after seeing the messenger the guard should show a small \"?\" (Emote visible, question, scale under 1)"
	else:
		var frames := 0
		while spotted.is_empty() and frames < 120:
			await get_tree().physics_frame
			frames += 1
		if spotted.is_empty():
			err = "seen 2 m ahead, the meter should fill and the guard emit spotted within a second; suspicion is %.2f" % guard.get(&"suspicion")
		elif spotted[0] != parts[2]:
			err = "spotted should pass the body the guard saw"
		else:
			await _wait_physics(2)
			if emote.animation != &"alert" or not is_equal_approx(emote.scale.x, 1.0):
				err = "with the meter full the guard should show a full-size \"!\" (alert)"
	if err == "":
		await _wait_physics(30)
		if spotted.size() != 1:
			err = "spotted should be emitted once when the meter fills, not %d times" % spotted.size()
	_close(parts[0])
	return err


# A glimpse at the edge of sight half fills the meter, shows "?", and fades
# without a "!".
func test_s12_a_glimpse_fades() -> Variant:
	var parts := await _sight_world(Vector3(2, 0, 4), Vector3.FORWARD, Vector3(2, 0, -6))
	var guard := parts[1]
	var emote := guard.get_node("Emote") as AnimatedSprite3D
	var spotted := [false]
	guard.connect(&"spotted", func(_body: Node3D) -> void: spotted[0] = true)
	await _wait_physics(60)
	(parts[2] as Node3D).global_position = HIDDEN
	var err := ""
	var level: float = guard.get(&"suspicion")
	if level < 0.3 or level > 0.6 or emote.animation != &"question" or not emote.visible:
		err = "after a second's sight of the messenger 10 m away the meter should be under half full (%.2f) and \"?\" shown" % level
	else:
		await _wait_physics(ceili(level * 4.0 * 60.0) + 5)
		if emote.visible:
			err = "the meter should drain from %.2f in %.1f s and the \"?\" go" % [level, level * 4.0]
		elif spotted[0]:
			err = "a glimpse that never fills the meter shouldn't emit spotted"
	_close(parts[0])
	return err


# Step 13: the guard's states ------------------------------------------------

## The guard's states, each with the script it runs and states it must be
## able to go to. Later steps add states and ways out: losing them, a Chase
## turns Suspicious in step 13 and Searches from step 14.
const GUARD_STATES: Dictionary[String, Array] = {
	"Patrol": ["patrol.gd", [&"Suspicious"]],
	"Suspicious": ["suspicious.gd", [&"Chase", &"Patrol"]],
	"Chase": ["chase.gd", [&"Caught"]],
	"Caught": ["caught.gd", [&"Patrol"]],
}


func test_s13_guard_machine() -> Variant:
	for path: String in ["res://scripts/state_machine.gd", "res://scripts/state.gd", "res://scripts/guard_state.gd"]:
		if not ResourceLoader.exists(path):
			return "%s is missing" % path
	var guard := (load(GUARD_SCENE) as PackedScene).instantiate()
	var err := _check_machine(guard, GUARD_STATES)
	guard.free()
	return err


func _check_machine(guard: Node, states: Dictionary[String, Array]) -> String:
	if guard.has_node("Wait"):
		return "delete the guard's Wait timer: the Patrol state counts its own wait"
	var machine := guard.get_node_or_null("Machine")
	if machine == null or (machine.get_script() as Script).resource_path != "res://scripts/state_machine.gd":
		return "the guard needs a Node named Machine with state_machine.gd"
	var initial: Node = machine.get(&"initial_state")
	if initial == null or initial.name != &"Patrol":
		return "Machine's Initial State should be Patrol"
	for state_name: String in states:
		var state := machine.get_node_or_null(state_name)
		var script_file: String = states[state_name][0]
		if state == null or state.get_script() == null \
				or (state.get_script() as Script).resource_path != "res://scripts/guard_states/" + script_file:
			return "Machine needs a Node named %s with scripts/guard_states/%s" % [state_name, script_file]
		var goes_to: Array = state.get(&"goes_to")
		for target: StringName in states[state_name][1]:
			if not target in goes_to:
				return "%s's Goes To should include %s; it is %s" % [state_name, target, goes_to]
	return ""


# The whole of it: noticed, the guard turns Suspicious; once sure, they chase,
# running, with "!"; close enough, they catch the messenger, stand still for
# two seconds, and patrol again.
func test_s13_notice_chase_catch() -> Variant:
	var parts := await _sight_world(Vector3(2, 0, 4), Vector3.FORWARD, Vector3(2, 0, -3))
	var guard := parts[1]
	var messenger := parts[2] as Node3D
	# The helper's three frames are enough to notice the messenger.
	var machine := guard.get_node("Machine")
	var states: Array[StringName] = [(machine.get(&"state") as Node).name]
	var at: Array[int] = [0]
	var frame := [0]
	machine.connect(&"state_changed", func(state_name: StringName) -> void:
		states.append(state_name)
		at.append(frame[0]))
	var caught: Array[Node] = []
	guard.connect(&"caught", func(body: Node3D) -> void:
		caught.append(body)
		messenger.global_position = HIDDEN)
	var ran := false
	var shouted := false
	while frame[0] < 600 and states.size() < 4:
		await get_tree().physics_frame
		frame[0] += 1
		if states.back() == &"Chase":
			ran = ran or _layer_animations(guard)[0].begins_with("run_")
			shouted = shouted or (guard.get_node("Emote") as AnimatedSprite3D).animation == &"alert"
	var err := ""
	var want: Array[StringName] = [&"Suspicious", &"Chase", &"Caught", &"Patrol"]
	if states.slice(0, 4) != want:
		err = "seeing the messenger, the guard should go %s, but went %s" % [want, states]
	elif caught.size() != 1 or caught[0] != messenger:
		err = "reaching the messenger, the guard should emit caught once, with the messenger"
	elif not ran or not shouted:
		err = "in a chase the guard should run (run_ animations) with \"!\" over their head"
	elif at[2] - at[1] > 150:
		err = "the chase took %d frames; running at 4 m/s it should take under 2 s" % (at[2] - at[1])
	elif at[3] - at[2] < 115 or at[3] - at[2] > 125:
		err = "the guard should stand still for 2 s after a catch, not %d frames" % (at[3] - at[2])
	_close(parts[0])
	return err


# Noticing someone at the edge of their sight, the guard stops and turns to
# them, looks for a second, then creeps toward them at creep speed. When the
# meter empties they patrol again, and stand, having no route.
func test_s13_suspicious_turns_and_creeps() -> Variant:
	var parts := await _sight_world(Vector3(2, 0, 4), Vector3.FORWARD, Vector3(-4.43, 0, -3.66))
	var guard := parts[1] as CharacterBody3D
	var machine := guard.get_node("Machine")
	var err := ""
	await _wait_physics(10)
	var to_messenger := ((parts[2] as Node3D).global_position - guard.global_position) * Vector3(1, 0, 1)
	var heading: Vector3 = guard.get_node("Doll").get(&"heading")
	if (machine.get(&"state") as Node).name != &"Suspicious":
		err = "seeing someone, a patrolling guard should turn Suspicious"
	elif guard.velocity.length() > 0.01:
		err = "a Suspicious guard first stands still to look"
	elif rad_to_deg(heading.angle_to(to_messenger)) > 5.0:
		err = "a Suspicious guard should turn to face what they saw (%.0f degrees off)" % rad_to_deg(heading.angle_to(to_messenger))
	else:
		await _wait_physics(70)
		var speed := Vector2(guard.velocity.x, guard.velocity.z).length()
		if absf(speed - 1.2) > 0.05:
			err = "after looking for a second the guard should creep toward the messenger at 1.2 m/s, not %.2f" % speed
	if err == "":
		(parts[2] as Node3D).global_position = HIDDEN
		var frames := 0
		while (machine.get(&"state") as Node).name != &"Patrol" and frames < 400:
			await get_tree().physics_frame
			frames += 1
		await _wait_physics(2)
		if (machine.get(&"state") as Node).name != &"Patrol":
			err = "with nothing more to see, the meter should empty and the guard patrol again"
		elif guard.velocity.length() > 0.01:
			err = "back on Patrol with no route, the guard should stand still"
	_close(parts[0])
	return err


# Out of sight for a second in a chase, the guard loses the messenger and
# the chase ends, "?" back: Suspicious in step 13, a Search from step 14.
# In time they patrol again.
func test_s13_losing_them() -> Variant:
	var parts := await _sight_world(Vector3(2, 0, 4), Vector3.FORWARD, Vector3(2, 0, -3))
	var guard := parts[1]
	var machine := guard.get_node("Machine")
	var frames := 0
	while (machine.get(&"state") as Node).name != &"Chase" and frames < 300:
		await get_tree().physics_frame
		frames += 1
	var err := ""
	if (machine.get(&"state") as Node).name != &"Chase":
		err = "the guard never started the chase"
	else:
		(parts[2] as Node3D).global_position = HIDDEN
		frames = 0
		while (machine.get(&"state") as Node).name == &"Chase" and frames < 120:
			await get_tree().physics_frame
			frames += 1
		await _wait_physics(1)
		var state := (machine.get(&"state") as Node).name
		if not state in [&"Suspicious", &"Search"] or frames < 55 or frames > 65:
			err = "out of sight, the chase should end after 1 s (Suspicious, or Search from step 14), not %s after %d frames" % [state, frames]
		elif (guard.get_node("Emote") as AnimatedSprite3D).animation != &"question":
			err = "losing them, the guard should show \"?\" again"
		else:
			frames = 0
			while (machine.get(&"state") as Node).name != &"Patrol" and frames < 900:
				await get_tree().physics_frame
				frames += 1
			if (machine.get(&"state") as Node).name != &"Patrol":
				err = "having lost them, the guard should patrol again in time"
	_close(parts[0])
	return err


# A state may only go where its list says.
func test_s13_the_machine_keeps_the_rules() -> Variant:
	var world := await _open_world()
	var guard := (load(GUARD_SCENE) as PackedScene).instantiate()
	world.add_child(guard)
	await _wait_physics(2)
	var machine := guard.get_node("Machine")
	machine.call(&"transition_to", &"Caught")
	var state := (machine.get(&"state") as Node).name
	_close(world)
	if state != &"Patrol":
		return "Patrol may only go to Suspicious; the machine let it go to %s" % state
	return ""


# A guard's catch sends the messenger back to the inn.
func test_s13_caught_back_to_the_inn() -> Variant:
	var village := await _open_village()
	var messenger := village.get_node("Messenger") as Node3D
	messenger.global_position = Vector3(3, 0, -2)
	village.get_node("Guard").emit_signal(&"caught", messenger)
	var inn := (village.get_node("Map/Spots/Inn") as Node3D).global_position
	# At once until step 17; from then on, once the screen has gone black.
	var frames := 0
	while messenger.global_position.distance_to(inn) > 0.1 and frames < 180:
		await get_tree().physics_frame
		frames += 1
	var err := ""
	if messenger.global_position.distance_to(inn) > 0.1:
		err = "caught, the messenger should be put at the Inn spot %s, not %s" % [inn, messenger.global_position]
	_close(village)
	return err


# Step 14: search, give up, return ------------------------------------------

## Step 14's states: a lost chase Searches; a search gives up and Returns.
const SEARCH_STATES: Dictionary[String, Array] = {
	"Chase": ["chase.gd", [&"Caught", &"Search"]],
	"Search": ["search.gd", [&"Suspicious", &"Return"]],
	"Return": ["return.gd", [&"Patrol", &"Suspicious"]],
}


func test_s14_search_and_return_states() -> Variant:
	var guard := (load(GUARD_SCENE) as PackedScene).instantiate()
	var err := _check_machine(guard, SEARCH_STATES)
	if err == "" and not is_equal_approx(float(guard.get_node("Machine/Search").get(&"search_time")), 10.0):
		err = "Search's Search Time should be 10 s"
	guard.free()
	return err


# A guard state's nearest_route_point(): the number of the route point
# nearest the guard, or -1 with no route.
func test_s14_nearest_route_point() -> Variant:
	var world := await _open_world()
	var route := _make_route(world, [Vector3(6, 0, 3), Vector3(6, 0, -3), Vector3(-6, 0, -3)])
	var guard := (load(GUARD_SCENE) as PackedScene).instantiate() as Node3D
	guard.position = Vector3(-3, 0, 2)
	world.add_child(guard)
	await _wait_physics(1)
	var state := guard.get_node("Machine/Return")
	var alone: int = state.call(&"nearest_route_point")
	guard.set(&"route", route)
	var nearest: int = state.call(&"nearest_route_point")
	_close(world)
	if alone != -1:
		return "with no route, nearest_route_point() should return -1, not %d" % alone
	if nearest != 2:
		return "at (-3, 0, 2) the nearest of the points %s is number 2, not %d" % [[Vector3(6, 0, 3), Vector3(6, 0, -3), Vector3(-6, 0, -3)], nearest]
	return ""


# The whole loop (the step's Done when): a guard waiting at the first point
# of their route notices the messenger and chases them; the messenger slips
# away, and the guard runs to where they last saw them, searches there and
# at three points nearby with "?" showing, gives up after 10 s, walks back to
# the nearest point of the route, the second, and patrols on to the third.
func test_s14_search_give_up_return() -> Variant:
	var world := await _open_world()
	var route := _make_route(world, [Vector3(2, 0, 6), Vector3(2, 0, -6), Vector3(-3, 0, -9)])
	route.get_child(0).set(&"wait", 4.0)
	var messenger := (load(MESSENGER_SCENE) as PackedScene).instantiate() as CharacterBody3D
	messenger.position = Vector3(2, 0, -5)
	world.add_child(messenger)
	var guard := (load(GUARD_SCENE) as PackedScene).instantiate() as CharacterBody3D
	guard.position = Vector3(2, 0, 8)
	guard.set(&"route", route)
	var machine := guard.get_node("Machine")
	var states: Array[StringName] = []
	var at: Array[int] = []
	var frame := [0]
	var searched: Array[Vector3] = []
	var nearest := [-1]
	machine.connect(&"state_changed", func(state_name: StringName) -> void:
		states.append(state_name)
		at.append(frame[0])
		if state_name == &"Search":
			searched.assign(machine.get_node("Search").get(&"points"))
		elif state_name == &"Return":
			nearest[0] = machine.get_node("Return").call(&"nearest_route_point"))
	world.add_child(guard)
	var emote := guard.get_node("Emote") as AnimatedSprite3D
	var question := true
	var went_there := false
	while frame[0] < 1800 and states.size() < 6:
		await get_tree().physics_frame
		frame[0] += 1
		if states.back() == &"Chase" and messenger.collision_layer != 0 and frame[0] - at.back() >= 20:
			# The messenger slips away, out of every guard's sight for good.
			messenger.collision_layer = 0
		elif states.back() == &"Search":
			question = question and emote.visible and emote.animation == &"question"
			went_there = went_there or _flat(guard.global_position).distance_to(_flat(searched[0])) < 1.0
	var err := ""
	var want: Array[StringName] = [&"Patrol", &"Suspicious", &"Chase", &"Search", &"Return", &"Patrol"]
	var nav := world.get_world_3d().navigation_map
	if states.slice(0, 6) != want:
		err = "noticing, chasing and losing the messenger, the guard should go %s, but went %s" % [want, states]
	elif at[4] - at[3] < 595 or at[4] - at[3] > 605:
		err = "the guard should search for 10 s before giving up, not %d frames" % (at[4] - at[3])
	elif searched.size() < 4 or _flat(searched[0]).distance_to(Vector2(2, -5)) > 0.5:
		err = "a search should start where the guard last saw the messenger, (2, 0, -5), then go to three points nearby (and from step 15 the hiding spots there): %s" % [searched]
	elif not went_there:
		err = "searching, the guard should first go to where they last saw the messenger"
	elif not question:
		err = "while searching, the guard should show \"?\""
	elif _flat(guard.global_position).distance_to(_flat(_route_place(route, nearest[0]))) > 0.8:
		err = "giving up, the guard should walk back to the nearest route point %s; they patrol again at %s" % [_route_place(route, nearest[0]), guard.global_position]
	else:
		for point: Vector3 in searched.slice(1):
			var on_mesh := NavigationServer3D.map_get_closest_point(nav, point)
			var walk := _length(NavigationServer3D.map_get_path(nav, searched[0], point, true))
			if walk > 6.1 or _flat(point).distance_to(_flat(on_mesh)) > 0.1:
				err = "the points searched should be on the navigation mesh, at most a 6 m walk from %s; %s is %.1f m" % [searched[0], point, walk]
				break
	if err == "":
		await _wait_physics(30)
		var next := _flat(_route_place(route, (nearest[0] + 1) % 3) - guard.global_position).normalized()
		var going := Vector2(guard.velocity.x, guard.velocity.z)
		if going.length() < 1.5 or going.normalized().dot(next) < 0.7:
			err = "back on the route, the guard should walk on from the point they returned to, to the next one, %s" % _route_place(route, (nearest[0] + 1) % 3)
	_close(world)
	return err


# The points a search checks are on the navigation mesh and a short walk
# from where the guard lost the messenger, even beside the manor wall: a
# spot just behind it is close as the crow flies but a long walk round,
# through the gap. Ten searches there, thirty points.
func test_s14_search_points_near_on_foot() -> Variant:
	var world := await _open_world()
	var lost_at := Vector3(-7, 0, -11.5)
	var guard := (load(GUARD_SCENE) as PackedScene).instantiate() as Node3D
	guard.position = lost_at
	world.add_child(guard)
	await _path(world, lost_at, Vector3(-7, 0, -8))
	var nav := world.get_world_3d().navigation_map
	var search := guard.get_node("Machine/Search")
	var radius: float = search.get(&"search_radius")
	guard.set(&"last_seen", lost_at)
	var err := ""
	for i in 10:
		search.call(&"enter", &"Chase")
		var points: Array = search.get(&"points")
		if points.size() < 4 or _flat(points[0]).distance_to(_flat(lost_at)) > 0.01:
			err = "entering Search, points should be where the guard last saw the messenger and then three more, not %s" % [points]
			break
		for point: Vector3 in points.slice(1):
			var walk := _length(NavigationServer3D.map_get_path(nav, lost_at, point, true))
			var on_mesh := NavigationServer3D.map_get_closest_point(nav, point)
			if walk > radius + 0.1 or _flat(point).distance_to(_flat(on_mesh)) > 0.1:
				err = "a point searched should be on the navigation mesh at most a %.0f m walk from %s; %s is a %.1f m walk" % [radius, lost_at, point, walk]
				break
		if err != "":
			break
	_close(world)
	return err


# Seeing anyone while searching, the guard turns Suspicious with the meter
# already half full: they are on edge, and a second look makes them sure
# sooner.
func test_s14_seen_while_searching() -> Variant:
	var parts := await _sight_world(Vector3(2, 0, 4), Vector3.FORWARD, Vector3(2, 0, -3))
	var guard := parts[1]
	var messenger := parts[2] as CharacterBody3D
	var machine := guard.get_node("Machine")
	var layer := messenger.collision_layer
	var err := ""
	if not await _wait_state(machine, &"Chase", 300):
		err = "the guard never started the chase"
	else:
		messenger.collision_layer = 0
		if not await _wait_state(machine, &"Search", 120):
			err = "out of sight for a second in a chase, the guard should Search"
		else:
			var level := [-1.0]
			machine.connect(&"state_changed", func(state_name: StringName) -> void:
				if state_name == &"Suspicious" and level[0] < 0.0:
					level[0] = guard.get(&"suspicion"))
			# Back in sight, just ahead of the guard running to the spot.
			messenger.collision_layer = layer
			if not await _wait_state(machine, &"Suspicious", 10):
				err = "seeing the messenger while searching, the guard should turn Suspicious, not stay in %s" % (machine.get(&"state") as Node).name
			elif level[0] < 0.5:
				err = "turning Suspicious from a search, the meter should be at least half full, not %.2f" % level[0]
	_close(parts[0])
	return err


# A route of RoutePoints at the given places, added to the world.
func _make_route(world: Node3D, places: Array[Vector3]) -> Node3D:
	var route := Node3D.new()
	world.add_child(route)
	for place in places:
		var point := (load(ROUTE_POINT_SCRIPT) as GDScript).new() as Marker3D
		point.position = place
		route.add_child(point)
	return route


# Waits until the machine is in the named state, for at most `frames`
# physics frames. Returns whether it got there.
func _wait_state(machine: Node, state_name: StringName, frames: int) -> bool:
	for i in frames:
		if (machine.get(&"state") as Node).name == state_name:
			return true
		await get_tree().physics_frame
	return (machine.get(&"state") as Node).name == state_name


func _route_place(route: Node3D, index: int) -> Vector3:
	return (route.get_child(index) as Node3D).global_position


func _flat(point: Vector3) -> Vector2:
	return Vector2(point.x, point.z)


# Step 15: noise and hiding ---------------------------------------------------

const HIDING_SCENES: Dictionary[String, String] = {
	"res://scenes/haystack.tscn": "Haystack",
	"res://scenes/barrel.tscn": "Barrel",
}


func test_s15_event_bus() -> Variant:
	var setting := str(ProjectSettings.get_setting("autoload/Events", ""))
	if _autoload_path("Events") != "res://scripts/events.gd" or not setting.begins_with("*"):
		return "add scripts/events.gd as an autoload named Events (Project Settings > Globals > Autoload)"
	var events := get_tree().root.get_node_or_null("Events")
	if events == null or not events.has_signal(&"noise_made"):
		return "Events needs the signal noise_made(at: Vector3, radius: float)"
	for sig: Dictionary in events.get_signal_list():
		if sig["name"] == "noise_made" and (sig["args"] as Array).size() != 2:
			return "noise_made should pass two things: where (at) and how far it is heard (radius)"
	return ""


func test_s15_hiding_spot_scenes() -> Variant:
	for path: String in HIDING_SCENES:
		if not ResourceLoader.exists(path):
			return "make %s" % path
		var spot := (load(path) as PackedScene).instantiate()
		var err := ""
		var rustle := spot.get_node_or_null("Rustle") as AudioStreamPlayer3D
		if not spot is StaticBody3D or spot.get_script() == null \
				or (spot.get_script() as Script).resource_path != "res://scripts/hiding_spot.gd":
			err = "%s's root should be a StaticBody3D with scripts/hiding_spot.gd" % HIDING_SCENES[path]
		elif not spot.is_in_group(&"hiding_spots"):
			err = "add %s's root to the group hiding_spots (Node dock > Groups)" % HIDING_SCENES[path]
		elif spot.get_node_or_null("Shape") == null:
			err = "%s needs a CollisionShape3D named Shape" % HIDING_SCENES[path]
		elif rustle == null or rustle.stream == null \
				or rustle.stream.resource_path != "res://assets/audio/sfx_hide.wav" or rustle.bus != &"SFX":
			err = "%s needs an AudioStreamPlayer3D named Rustle playing sfx_hide.wav on the SFX bus" % HIDING_SCENES[path]
		spot.free()
		if err != "":
			return err
	return ""


func test_s15_messenger_footsteps() -> Variant:
	var messenger := (load(MESSENGER_SCENE) as PackedScene).instantiate()
	var err := ""
	for node_name: String in ["Step", "StepRun"]:
		var player := messenger.get_node_or_null(node_name) as AudioStreamPlayer3D
		var file := "sfx_step.wav" if node_name == "Step" else "sfx_step_run.wav"
		if player == null or player.stream == null \
				or player.stream.resource_path != "res://assets/audio/" + file or player.bus != &"SFX":
			err = "the messenger needs an AudioStreamPlayer3D named %s playing %s on the SFX bus" % [node_name, file]
			break
	messenger.free()
	return err


# The farm in the west and barrels round the village: seven hiding spots or
# more, and the navigation mesh baked again round them.
func test_s15_village_farm() -> Variant:
	var map := (load(MAP_SCENE) as PackedScene).instantiate() as Node3D
	add_child(map)
	var err := ""
	var spots := get_tree().get_nodes_in_group(&"hiding_spots").size()
	if map.get_node_or_null("Farm/Barn") == null:
		err = "the map needs the barn, Farm/Barn"
	elif spots < 7:
		err = "the map should have at least seven hiding spots (three haystacks and four barrels), not %d" % spots
	else:
		var path := await _path(map, Vector3(-17.5, 0, -6.2), Vector3(-21, 0, -6.2))
		var length := _length(path)
		if path.is_empty() or length < 4.0:
			err = "the path past HaystackNorth is %.1f m: bake the navigation mesh again so paths go round the new haystacks and barrels" % length
	_close(map)
	return err


# Walking up behind a guard is quiet; running is heard within 8 m, and the
# guard turns Suspicious and faces the noise.
func test_s15_running_is_heard_walking_is_not() -> Variant:
	var parts := await _sight_world(Vector3(2, 0, 4), Vector3.FORWARD, Vector3(2, 0, 10.5))
	var guard := parts[1]
	var messenger := parts[2]
	var machine := guard.get_node("Machine")
	var err := ""
	Input.action_press(&"move_up")
	await _wait_physics(60)
	if (machine.get(&"state") as Node).name != &"Patrol" or float(guard.get(&"suspicion")) > 0.0:
		err = "walking up behind a guard shouldn't be heard, but the guard is %s" % (machine.get(&"state") as Node).name
	else:
		Input.action_press(&"run")
		var heard := await _wait_state(machine, &"Suspicious", 20)
		await _wait_physics(3)
		var to_noise: Vector3 = (guard.get(&"last_seen") as Vector3) - guard.global_position
		var heading: Vector3 = guard.get_node("Doll").get(&"heading")
		if not heard:
			err = "running 3 m behind a guard should be heard: they should turn Suspicious"
		elif (guard.get(&"last_seen") as Vector3).distance_to(messenger.global_position) > 2.0:
			err = "a guard who hears a noise should take last_seen from where it was made"
		elif rad_to_deg(heading.angle_to(to_noise * Vector3(1, 0, 1))) > 10.0:
			err = "a guard who hears a noise should turn to face it"
	Input.action_release(&"run")
	Input.action_release(&"move_up")
	_close(parts[0])
	return err


# A noise is heard only within its radius, and fills the meter half full.
func test_s15_heard_only_in_range() -> Variant:
	var world := await _open_world()
	var guard := (load(GUARD_SCENE) as PackedScene).instantiate() as Node3D
	guard.position = Vector3(2, 0, 4)
	world.add_child(guard)
	await _wait_physics(2)
	var machine := guard.get_node("Machine")
	var events := get_tree().root.get_node("Events")
	var err := ""
	events.emit_signal(&"noise_made", Vector3(2, 0, -5), 8.0)
	await _wait_physics(5)
	if (machine.get(&"state") as Node).name != &"Patrol":
		err = "a noise 9 m away, heard to 8 m, shouldn't reach the guard"
	else:
		events.emit_signal(&"noise_made", Vector3(-3, 0, 4), 8.0)
		await _wait_physics(2)
		var level: float = guard.get(&"suspicion")
		if (machine.get(&"state") as Node).name != &"Suspicious":
			err = "a noise 5 m away, heard to 8 m, should make the guard Suspicious"
		elif level < 0.45 or level > 0.5:
			err = "a noise should fill the meter halfway (noise_suspicion 0.5), not %.2f" % level
	_close(world)
	return err


# A noise ends a search too: the guard turns Suspicious toward it.
func test_s15_a_noise_ends_the_search() -> Variant:
	var parts := await _sight_world(Vector3(2, 0, 4), Vector3.FORWARD, Vector3(2, 0, -3))
	var guard := parts[1]
	var messenger := parts[2] as CharacterBody3D
	var machine := guard.get_node("Machine")
	var err := ""
	if not await _wait_state(machine, &"Chase", 300):
		err = "the guard never started the chase"
	else:
		messenger.collision_layer = 0
		if not await _wait_state(machine, &"Search", 120):
			err = "out of sight for a second in a chase, the guard should Search"
		else:
			await _wait_physics(30)
			var noise := (guard as Node3D).global_position + Vector3(4, 0, 0)
			get_tree().root.get_node("Events").emit_signal(&"noise_made", noise, 8.0)
			if not await _wait_state(machine, &"Suspicious", 3):
				err = "hearing a noise while searching, the guard should turn Suspicious, not stay in %s" % (machine.get(&"state") as Node).name
			elif (guard.get(&"last_seen") as Vector3).distance_to(noise) > 0.01:
				err = "hearing a noise, the guard should be suspicious of where it was made"
	_close(parts[0])
	return err


# Next to a barrel, interact hides the messenger in it: gone from sight and
# from the physics layers, the prompt saying "Come out"; interact again and
# they are back where they stood.
func test_s15_hide_and_come_out() -> Variant:
	var village := await _open_village()
	var messenger := village.get_node("Messenger") as CharacterBody3D
	var barrel := village.get_node("Map/Barrels/BarrelInn") as Node3D
	var stand := barrel.global_position + Vector3(1.6, 0, 0)
	messenger.global_position = stand
	var prompts: Array[String] = []
	messenger.connect(&"prompt_changed", func(text: String) -> void: prompts.append(text))
	await _wait_physics(3)
	var prompt := village.get_node("Hud/Prompt") as Control
	var err := ""
	if messenger.call(&"spot_in_reach") != barrel:
		err = "1.6 m from a barrel, spot_in_reach() should find it"
	elif not prompt.visible or not (village.get_node("Hud/Prompt/Hide") as Control).visible:
		err = "next to a barrel, the HUD should show the Hide prompt"
	else:
		await _press(&"interact")
		if messenger.get(&"hiding_in") != barrel or messenger.visible or messenger.collision_layer != 0 \
				or barrel.get(&"occupant") != messenger:
			err = "interact next to a barrel should hide the messenger in it: hiding_in and occupant set, invisible, collision layer 0"
		elif not (barrel.get_node("Rustle") as AudioStreamPlayer3D).playing:
			err = "hiding should play the barrel's Rustle"
		elif not (village.get_node("Hud/Prompt/ComeOut") as Control).visible:
			err = "hidden, the HUD should show the Come out prompt"
		else:
			await _press(&"interact")
			if messenger.get(&"hiding_in") != null or not messenger.visible or messenger.collision_layer != 2 \
					or barrel.get(&"occupant") != null:
				err = "interact again should bring the messenger out: visible, on layer 2, the barrel empty"
			elif messenger.global_position.distance_to(stand) > 0.1:
				err = "the messenger should come out where they stood, not at %s" % messenger.global_position
			elif prompts.slice(0, 3) != ["Hide", "Come out", "Hide"]:
				err = "prompt_changed should say Hide, Come out, Hide; it said %s" % [prompts]
	_close(village)
	return err


# A guard who sees the messenger stops seeing them once they hide, and
# doesn't find them by walking past.
func test_s15_hidden_is_not_seen() -> Variant:
	var parts := await _sight_world(Vector3(-20.5, 0, 3.2), Vector3.LEFT, Vector3(-23.9, 0, 3.2))
	var guard := parts[1]
	var messenger := parts[2]
	var err := ""
	if guard.get(&"seen") != messenger:
		err = "the guard 3.4 m away, facing the messenger, should see them"
	else:
		messenger.call(&"hide_in", parts[0].get_node("Farm/HaystackBack"))
		for i in 120:
			await get_tree().physics_frame
			if guard.get(&"seen") != null:
				err = "hidden in a haystack, the messenger shouldn't be seen"
				break
		if err == "" and messenger.get(&"hiding_in") == null:
			err = "a guard who isn't searching shouldn't find a hidden messenger"
	_close(parts[0])
	return err


# Hiding in plain sight doesn't work: chased, the messenger hides in a
# haystack, and the guard, searching where they lost them, peeks in, finds
# them and catches them.
func test_s15_search_peeks_into_hiding_spots() -> Variant:
	var parts := await _sight_world(Vector3(-11, 0, 0.2), Vector3.LEFT, Vector3(-17.6, 0, 0.2))
	var guard := parts[1]
	var messenger := parts[2]
	var machine := guard.get_node("Machine")
	var caught: Array[Node] = []
	guard.connect(&"caught", func(body: Node3D) -> void: caught.append(body))
	var err := ""
	if not await _wait_state(machine, &"Chase", 400):
		err = "the guard never started the chase"
	else:
		messenger.call(&"hide_in", parts[0].get_node("Farm/HaystackSouth"))
		var found_in := &""
		var frames := 0
		while caught.is_empty() and frames < 600:
			await get_tree().physics_frame
			frames += 1
			if found_in == &"" and messenger.get(&"hiding_in") == null:
				found_in = (machine.get(&"state") as Node).name
		if found_in != &"Search":
			err = "searching where they lost the messenger, the guard should peek into the haystack and find them (found in %s)" % found_in
		elif caught.size() != 1 or caught[0] != messenger:
			err = "found right beside the guard, the messenger should be caught"
	_close(parts[0])
	return err


# Step 16: the clock and the deadline ------------------------------------------

# An hour of the day is 30 real seconds. hour_changed fires once for each new
# hour, and the clock stops at midnight.
func test_s16_clock_runs_and_stops_at_midnight() -> Variant:
	var game := get_tree().root.get_node("Game")
	var hours: Array[int] = []
	var record := func(hour: int) -> void: hours.append(hour)
	game.connect(&"hour_changed", record)
	game.call(&"set_hour", 8.0)
	game.call(&"pass_time", 15.0)
	var half: float = game.call(&"hour")
	var fired_by_half := hours.size()
	game.call(&"pass_time", 15.0)
	var nine: float = game.call(&"hour")
	game.call(&"set_hour", 23.5)
	game.call(&"pass_time", 60.0)
	var midnight: float = game.call(&"hour")
	game.call(&"pass_time", 30.0)
	var after: float = game.call(&"hour")
	game.disconnect(&"hour_changed", record)
	if not is_equal_approx(half, 8.5) or fired_by_half != 0:
		return "15 s from 08:00 should make 08:30 and fire nothing; it made %s and fired %d times" % [half, fired_by_half]
	if not is_equal_approx(nine, 9.0):
		return "30 s from 08:00 should make 09:00, not %s" % nine
	if not is_equal_approx(midnight, 24.0) or not is_equal_approx(after, 24.0):
		return "the clock should stop at midnight (24), not run on to %s, then %s" % [midnight, after]
	if hours != [9, 24]:
		return "hour_changed should fire with 9, then with 24 at midnight, once each; it fired with %s" % [hours]
	return ""


# The village moves the clock on as it plays, and the HUD shows it at the top
# left, beside the clock icon.
func test_s16_village_runs_the_clock() -> Variant:
	var game := get_tree().root.get_node("Game")
	var village := await _open_village()
	var time := village.get_node_or_null("Hud/Clock/Row/Time") as Label
	var icon := village.get_node_or_null("Hud/Clock/Row/Icon") as TextureRect
	var err := ""
	if time == null or icon == null:
		err = "the HUD needs a Clock panel with a Row holding Icon and Time"
	elif icon.texture is not AtlasTexture or (icon.texture as AtlasTexture).region != Rect2(0, 0, 16, 16) \
			or (icon.texture as AtlasTexture).atlas.resource_path != "res://assets/ui/hud_icons.png":
		err = "the clock's Icon should be an AtlasTexture of hud_icons.png, Region (0, 0, 16, 16)"
	elif time.text != "08:00":
		err = "a new run's HUD should show 08:00, not %s" % time.text
	else:
		await _wait_physics(60)
		var hour: float = game.call(&"hour")
		var text: String = game.call(&"clock_text", hour)
		# A second of play is two minutes of the day.
		if hour < 8.03 or hour > 8.04:
			err = "a second in the village should move the clock from 08:00 to about 08:02, not %s" % text
		elif time.text != text:
			err = "the HUD should show %s, not %s" % [text, time.text]
	_close(village)
	return err


func test_s16_pause_stops_the_clock() -> Variant:
	var game := get_tree().root.get_node("Game")
	var village := await _open_village()
	await _press(&"pause")
	var paused := get_tree().paused
	var at: float = game.call(&"hour")
	await get_tree().create_timer(0.5).timeout
	var moved: float = game.call(&"hour") - at
	get_tree().paused = false
	_close(village)
	if not paused:
		return "pause should pause the village"
	if moved != 0.0:
		return "the clock ran on %.4f h while the game was paused" % moved
	return ""


# At midnight the run is lost: everything stops, the music too, the lose
# jingle plays, pause does nothing, and then the end screen says so and leads
# to the title.
func test_s16_midnight_loses() -> Variant:
	var game := get_tree().root.get_node("Game")
	# 23.99 is 0.3 s of play from midnight.
	game.call(&"set_hour", 23.99)
	var village := await _open_village()
	var end_screen := village.get_node_or_null("EndScreen") as CanvasLayer
	var jingle := village.get_node_or_null("LoseSound") as AudioStreamPlayer
	var err := ""
	if end_screen == null or end_screen.scene_file_path != "res://shell/end_screen.tscn":
		err = "the Village needs the shell's end screen, named EndScreen"
	elif jingle == null or jingle.stream == null or jingle.stream.resource_path != "res://assets/audio/sfx_lose.wav" \
			or jingle.bus != &"SFX" or jingle.process_mode != Node.PROCESS_MODE_ALWAYS:
		err = "the Village needs a LoseSound player: sfx_lose.wav on the SFX bus, Process Mode Always"
	else:
		var frames := 0
		while not jingle.playing and frames < 60:
			await get_tree().process_frame
			frames += 1
		var music_on := (village.get_node("Music") as AudioStreamPlayer).playing
		var paused := get_tree().paused
		var too_soon := end_screen.visible
		await _press(&"pause")
		var pause_menu := (village.get_node("PauseMenu") as CanvasLayer).visible
		var waited := 0.0
		while not end_screen.visible and waited < 3.0:
			await get_tree().create_timer(0.1).timeout
			waited += 0.1
		var menu := "EndScreen/Dim/Panel/Menu/"
		if not jingle.playing:
			err = "at midnight the LoseSound should play"
		elif music_on or not paused:
			err = "at midnight the music should stop and the game pause"
		elif too_soon or not end_screen.visible:
			err = "the end screen should open after the jingle has played a moment"
		elif pause_menu:
			err = "once the run is lost, pause shouldn't open the pause menu"
		elif (village.get_node(menu + "Heading") as Label).text != "Midnight" \
				or (village.get_node(menu + "Message") as Label).text != "The surprise is spoiled.":
			err = "the end screen should say Midnight and The surprise is spoiled."
		elif (village.get_node(menu + "Next") as Control).visible:
			err = "the lose screen has one way on, Title"
		else:
			(village.get_node(menu + "ToTitle") as Button).pressed.emit()
			await get_tree().process_frame
			await get_tree().process_frame
			var current := get_tree().current_scene
			if current == null or current.scene_file_path != "res://shell/title.tscn":
				err = "Title on the lose screen should go to the title screen"
			_close(current)
	get_tree().paused = false
	_close(village)
	return err


# The clock is part of the save: Pause > Save keeps the time as it was, and
# Continue opens the village at that time.
func test_s16_the_clock_is_saved() -> Variant:
	var game := get_tree().root.get_node("Game")
	var saves := get_tree().root.get_node("Saves")
	game.call(&"set_hour", 19.5)
	var village := await _open_village()
	await _wait_physics(90)
	await _press(&"pause")
	(village.get_node("PauseMenu/Dim/Panel/Menu/Save") as Button).pressed.emit()
	var saved_at: float = game.call(&"hour")
	get_tree().paused = false
	_close(village)
	saves.call(&"new_run", 1)
	var loaded: bool = saves.call(&"load_run", 1)
	var back: float = game.call(&"hour")
	village = await _open_village()
	var shown := (village.get_node("Hud/Clock/Row/Time") as Label).text
	var now: String = game.call(&"clock_text", game.call(&"hour"))
	_close(village)
	if saved_at < 19.54:
		return "a second and a half in the village should take the clock past 19:32, not to %s" % saved_at
	if not loaded or not is_equal_approx(back, saved_at):
		return "Continue should bring back the hour saved, %s; it brought %s" % [saved_at, back]
	if shown != now or not shown.begins_with("19:3"):
		return "after Continue the HUD should show the saved time, about 19:33, not %s" % shown
	return ""


# Step 17: caught, a letter and the win ------------------------------------------

# Until step 24 sends the letters to people, the letter goes to the baker's
# door: a Recipient for "baker", in the group recipients, just outside the
# door of HouseBaker.
func test_s17_s23_bakers_door() -> Variant:
	var village := await _open_village()
	var door := village.get_node_or_null("BakerDoor") as Node3D
	var err := ""
	if door == null or door.get_script() == null \
			or (door.get_script() as Script).resource_path != "res://scripts/recipient.gd":
		err = "the Village needs a BakerDoor, a Marker3D with recipient.gd"
	elif not door.is_in_group(&"recipients") or door.get(&"person") != "baker":
		err = "BakerDoor should be in the group recipients, its Person baker"
	else:
		var house_door := (village.get_node("Map/Houses/HouseBaker/Door") as Node3D).global_position
		var apart := Vector2(door.global_position.x - house_door.x, door.global_position.z - house_door.z)
		if apart.length() > 1.0:
			err = "BakerDoor should stand just outside the baker's door, at (-9, 0, -4), not %s" % door.global_position
	_close(village)
	return err


# By the baker's door the HUD says Deliver; interact hands the letter over,
# the HUD's letter turns to delivered, and the win jingle and end screen
# follow.
func test_s17_s23_deliver_at_the_bakers_door_wins() -> Variant:
	var game := get_tree().root.get_node("Game")
	var village := await _open_village()
	var messenger := village.get_node("Messenger") as Node3D
	messenger.global_position = Vector3(-8.4, 0, -4)
	await _wait_physics(3)
	var letter := village.get_node_or_null("Hud/Status/Row/Letter") as TextureRect
	var jingle := village.get_node_or_null("WinSound") as AudioStreamPlayer
	var end_screen := village.get_node("EndScreen") as CanvasLayer
	var err := ""
	if letter == null:
		err = "the HUD needs a Status panel with a Row holding Letter, Caught and Catches"
	elif jingle == null or jingle.stream == null or jingle.stream.resource_path != "res://assets/audio/sfx_win.wav" \
			or jingle.bus != &"SFX" or jingle.process_mode != Node.PROCESS_MODE_ALWAYS:
		err = "the Village needs a WinSound player: sfx_win.wav on the SFX bus, Process Mode Always"
	elif not _shows_icon(letter, Rect2(48, 0, 16, 16)):
		err = "with the letter in the satchel, Letter should show hud_icons.png at (48, 0, 16, 16)"
	elif not (village.get_node("Hud/Prompt") as Control).visible \
			or not (village.get_node("Hud/Prompt/Deliver") as Control).visible:
		err = "next to the baker's door, the HUD should show the Deliver prompt"
	else:
		await _press(&"interact")
		var delivered: Array = game.call(&"letters")
		if delivered != ["baker"]:
			err = "interact by the baker's door should deliver the baker's letter; delivered %s" % [delivered]
		elif not _shows_icon(letter, Rect2(64, 0, 16, 16)):
			err = "delivered, Letter should show the delivered letter, hud_icons.png at (64, 0, 16, 16)"
		elif (village.get_node("Hud/Prompt") as Control).visible:
			err = "with the letter delivered, the Deliver prompt should go at once"
		elif not jingle.playing or not get_tree().paused:
			err = "delivering the last letter should pause the game and play WinSound"
		else:
			var waited := 0.0
			while not end_screen.visible and waited < 3.0:
				await get_tree().create_timer(0.1).timeout
				waited += 0.1
			var heading := (village.get_node("EndScreen/Dim/Panel/Menu/Heading") as Label).text
			if not end_screen.visible or heading != "Delivered":
				err = "after the jingle, the end screen should say Delivered, not %s" % heading
	get_tree().paused = false
	_close(village)
	return err


# A catch costs an hour and a catch, both at once. The messenger stands still
# while the jingle plays, deaf to interact even beside a barrel, the screen
# goes black, and it clears on them at the inn, free to walk again.
func test_s17_a_catch_costs_an_hour() -> Variant:
	var game := get_tree().root.get_node("Game")
	game.call(&"set_hour", 10.25)
	var village := await _open_village()
	var messenger := village.get_node("Messenger") as CharacterBody3D
	# 1.4 m from the barrel by the cloth stall.
	var start := Vector3(3.6, 0, -1.3)
	messenger.global_position = start
	await _wait_physics(2)
	var fade := village.get_node_or_null("Hud/Fade") as ColorRect
	var sound := village.get_node_or_null("CaughtSound") as AudioStreamPlayer
	var catches := village.get_node_or_null("Hud/Status/Row/Catches") as Label
	var err := ""
	if fade == null or fade.color.a != 0.0:
		err = "the HUD needs a Fade, a black ColorRect with its Color's alpha at 0"
	elif sound == null or sound.stream == null or sound.stream.resource_path != "res://assets/audio/sfx_caught.wav" \
			or sound.bus != &"SFX":
		err = "the Village needs a CaughtSound player: sfx_caught.wav on the SFX bus"
	elif catches == null or catches.text != "0":
		err = "the HUD's Catches should show 0 in a new run"
	else:
		village.get_node("Guard").emit_signal(&"caught", messenger)
		var hour: float = game.call(&"hour")
		var caught: int = game.call(&"caught")
		var shown := catches.text
		var playing := sound.playing
		Input.action_press(&"move_up")
		await _wait_physics(20)
		Input.action_release(&"move_up")
		var moved := messenger.global_position.distance_to(start)
		await _press(&"interact")
		var hid := messenger.get(&"hiding_in") != null
		var prompt := (village.get_node("Hud/Prompt") as Control).visible
		var inn := (village.get_node("Map/Spots/Inn") as Node3D).global_position
		var darkest := 0.0
		var frames := 0
		while frames < 240 and (messenger.global_position.distance_to(inn) > 0.1 or fade.color.a > 0.0 \
				or messenger.get(&"held")):
			await get_tree().physics_frame
			darkest = maxf(darkest, fade.color.a)
			frames += 1
		if hour < 11.25 or hour > 11.26 or caught != 1 or shown != "1":
			err = "a catch at 10:15 should make it 11:15 with one catch on the HUD; it made %s, %d, shown %s" % [
					game.call(&"clock_text", hour), caught, shown]
		elif not playing:
			err = "a catch should play CaughtSound"
		elif moved > 0.05:
			err = "while the catch plays, the messenger should stand still; they moved %.2f m" % moved
		elif hid or prompt:
			err = "while the catch plays, interact should do nothing and the HUD show no prompt"
		elif darkest < 0.95:
			err = "the screen should go black during the catch (Fade's alpha reached %.2f)" % darkest
		elif messenger.global_position.distance_to(inn) > 0.1 or fade.color.a > 0.0 or messenger.get(&"held"):
			err = "the screen should clear on the messenger at the inn, free to walk"
		else:
			var at := messenger.global_position
			Input.action_press(&"move_up")
			await _wait_physics(15)
			Input.action_release(&"move_up")
			if messenger.global_position.distance_to(at) < 0.2:
				err = "after the catch, the messenger should walk again"
	_close(village)
	return err


# A catch after 23:00 costs the hour that reaches midnight: the run is lost
# there and then, with no trip to the inn.
func test_s17_a_catch_after_23_loses() -> Variant:
	var game := get_tree().root.get_node("Game")
	game.call(&"set_hour", 23.25)
	var village := await _open_village()
	var messenger := village.get_node("Messenger") as Node3D
	messenger.global_position = Vector3(3, 0, -2)
	await _wait_physics(2)
	village.get_node("Guard").emit_signal(&"caught", messenger)
	var end_screen := village.get_node("EndScreen") as CanvasLayer
	var waited := 0.0
	while not end_screen.visible and waited < 3.0:
		await get_tree().create_timer(0.1).timeout
		waited += 0.1
	var heading := (village.get_node("EndScreen/Dim/Panel/Menu/Heading") as Label).text
	var shown := end_screen.visible
	var at := messenger.global_position
	get_tree().paused = false
	_close(village)
	if not shown or heading != "Midnight":
		return "a catch at 23:15 should reach midnight and lose; the end screen says %s" % heading
	if at.distance_to(Vector3(3, 0, -2)) > 0.1:
		return "a catch that loses shouldn't take the messenger to the inn"
	return ""


# Continue shows the catches the save holds, and the letter still to deliver.
func test_s17_hud_shows_the_saved_catches() -> Variant:
	var saves := get_tree().root.get_node("Saves")
	_write_json("user://test_saves/slot_2.json", {"version": 1, "state": {"caught": 2, "hour": 12.0}})
	var loaded: bool = saves.call(&"load_run", 2)
	var village := await _open_village()
	var catches := (village.get_node("Hud/Status/Row/Catches") as Label).text
	var manacles := _shows_icon(village.get_node("Hud/Status/Row/Caught") as TextureRect, Rect2(80, 0, 16, 16))
	var letter := _shows_icon(village.get_node("Hud/Status/Row/Letter") as TextureRect, Rect2(48, 0, 16, 16))
	_close(village)
	if not loaded:
		return "the test save didn't load"
	if catches != "2":
		return "Continue with two catches should show 2 on the HUD, not %s" % catches
	if not manacles:
		return "Caught should show the manacles, hud_icons.png at (80, 0, 16, 16)"
	if not letter:
		return "with no letter delivered, Letter should show hud_icons.png at (48, 0, 16, 16)"
	return ""


# Whether a TextureRect shows the part of hud_icons.png at this region.
func _shows_icon(rect: TextureRect, region: Rect2) -> bool:
	var atlas := rect.texture as AtlasTexture
	return atlas != null and atlas.atlas != null and atlas.region == region \
			and atlas.atlas.resource_path == "res://assets/ui/hud_icons.png"


func _write_json(path: String, data: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()


# Step 18: day and night ------------------------------------------------------

# The light rises in the east and sets in the west: at 08:00 low, shining
# west; at 13:00 high from the south; at 19:30 nearly flat, shining east, and
# orange. At 22:00 the moon gives a dim blue light, and at midnight, when the
# clock stops, it stands high in the south.
func test_s18_the_sun_crosses_the_sky() -> Variant:
	var map := await _open_map()
	var morning := _light_at(map, 8.0)
	var noon := _light_at(map, 13.0)
	var dusk := _light_at(map, 19.5)
	var night := _light_at(map, 22.0)
	var midnight := _light_at(map, 24.0)
	_close(map)
	var shines: Vector3 = morning[0]
	if shines.x > -0.5 or shines.y > -0.3:
		return "at 08:00 the sun should be low in the east, shining west and down, not along %s" % shines
	shines = noon[0]
	if shines.y > -0.8 or shines.z > 0.0:
		return "at 13:00 the sun should be high in the south, shining north and steeply down, not along %s" % shines
	var color: Color = noon[1]
	if color.r < 0.9 or color.b < 0.75:
		return "at 13:00 the light should be near white, not %s" % color
	shines = dusk[0]
	color = dusk[1]
	if shines.x < 0.8 or shines.y < -0.25:
		return "at 19:30 the sun should be low in the west, shining east, not along %s" % shines
	if not (color.r > color.g and color.g > color.b):
		return "at 19:30 the light should be orange, not %s" % color
	color = night[1]
	if color.b <= color.r or color.v > 0.7:
		return "at 22:00 the moon's light should be dim and blue, not %s" % color
	shines = midnight[0]
	if shines.y > -0.5 or shines.z > 0.0:
		return "at midnight the moon should be high in the south, not shining along %s" % shines
	return ""


func test_s18_the_sky_darkens_at_night() -> Variant:
	var map := await _open_map()
	var sky := (map.get_node("Environment") as WorldEnvironment).environment.sky.sky_material as ProceduralSkyMaterial
	map.call(&"show_hour", 13.0)
	var day := sky.sky_top_color
	map.call(&"show_hour", 22.0)
	var night := sky.sky_top_color
	var horizon := sky.sky_horizon_color
	map.call(&"show_hour", 19.25)
	var dusk_horizon := sky.sky_horizon_color
	_close(map)
	if night.get_luminance() > day.get_luminance() / 3.0:
		return "the sky at 22:00 (%s) should be far darker than at 13:00 (%s)" % [night, day]
	if dusk_horizon.r <= dusk_horizon.b or dusk_horizon.r <= horizon.r:
		return "at dusk the horizon should glow warm, not %s" % dusk_horizon
	return ""


# The village lights itself by the clock: at 19:30 a low orange sun and the
# sun on the HUD; on the hour the bell rings, the light fades for the
# moonrise, and the HUD shows the moon.
func test_s18_village_follows_the_clock() -> Variant:
	var game := get_tree().root.get_node("Game")
	game.call(&"set_hour", 19.5)
	var village := await _open_village()
	var sun := village.get_node("Map/Sun") as DirectionalLight3D
	var sky := village.get_node_or_null("Hud/Clock/Row/Sky") as TextureRect
	var bell := village.get_node_or_null("Bell") as AudioStreamPlayer
	var err := ""
	if sky == null:
		err = "the HUD's clock Row needs a Sky TextureRect after Time"
	elif bell == null or bell.stream == null or bell.stream.resource_path != "res://assets/audio/sfx_bell.wav" 			or bell.bus != &"SFX":
		err = "the Village needs a Bell player: sfx_bell.wav on the SFX bus"
	elif not _shows_icon(sky, Rect2(16, 0, 16, 16)):
		err = "at 19:30 the HUD should show the sun, hud_icons.png at (16, 0, 16, 16)"
	elif (-sun.global_basis.z).y < -0.25 or sun.light_color.r <= sun.light_color.b:
		err = "Continue at 19:30 should open on a low orange sun, not %s along %s" 				% [sun.light_color, -sun.global_basis.z]
	elif bell.playing:
		err = "the bell should ring only when the hour changes"
	else:
		game.call(&"set_hour", 19.99)
		await _wait_physics(30)
		if not bell.playing:
			err = "at 20:00 the bell should ring"
		elif not _shows_icon(sky, Rect2(32, 0, 16, 16)):
			err = "from 20:00 the HUD should show the moon, hud_icons.png at (32, 0, 16, 16)"
		elif sun.light_color.v > 0.3:
			err = "at 20:00 the light should be dark, as the moon rises in the sun's place, not %s" % sun.light_color
	_close(village)
	return err


# Behind the title, the village is at dusk.
func test_s18_backdrop_at_dusk() -> Variant:
	var backdrop := (load("res://scenes/backdrop.tscn") as PackedScene).instantiate()
	add_child(backdrop)
	await get_tree().process_frame
	var sun := backdrop.get_node("Map/Sun") as DirectionalLight3D
	var shines := -sun.global_basis.z
	var color := sun.light_color
	_close(backdrop)
	if shines.y < -0.25 or color.r <= color.b:
		return "the title's backdrop should show the village at dusk: a low orange sun, not %s along %s" % [color, shines]
	return ""


# Step 19: night lights -------------------------------------------------------

const LAMP_POST := "res://scenes/lamp_post.tscn"


# A lamp post: an iron post nobody walks through, and a Lit Area3D in the
# group night_lights, hidden until the map shows it, with an OmniLight3D and a
# pool that finds only the messenger.
func test_s19_lamp_post_scene() -> Variant:
	var lamp := (load(LAMP_POST) as PackedScene).instantiate()
	var lit := lamp.get_node_or_null("Lit") as Area3D
	var err := ""
	if not lamp is StaticBody3D or lamp.find_children("*", "CollisionShape3D", false).is_empty():
		err = "lamp_post.tscn's root should be a StaticBody3D with a CollisionShape3D, so nobody walks through the post"
	elif lit == null or not lit.is_in_group(&"night_lights"):
		err = "LampPost needs an Area3D child named Lit, in the group night_lights"
	elif lit.visible:
		err = "Lit should start hidden: the map shows it at night"
	elif lit.collision_layer != 0 or lit.collision_mask != 2:
		err = "Lit's Collision should have no Layer and only Mask 2, messenger: it looks for the messenger and nothing looks for it"
	elif lit.find_children("*", "OmniLight3D").size() != 1:
		err = "Lit needs one OmniLight3D: the lamp's light"
	elif lit.find_children("*", "CollisionShape3D").size() != 1:
		err = "Lit needs a CollisionShape3D: the pool of light the messenger can stand in"
	lamp.free()
	return err


# At night the map lights its four lamps and the windows of its houses and
# halls, whose AreaLight3Ds shine out of the front and whose glass glows; at
# dawn they go out.
func test_s19_the_map_lights_up_at_night() -> Variant:
	var map := await _open_map()
	var lights: Array[Node3D] = []
	for light: Node3D in get_tree().get_nodes_in_group(&"night_lights"):
		if map.is_ancestor_of(light):
			lights.append(light)
	map.call(&"show_hour", 13.0)
	var by_day := lights.filter(func(light: Node3D) -> bool: return light.visible).size()
	map.call(&"show_hour", 21.5)
	var at_night := lights.filter(func(light: Node3D) -> bool: return light.visible).size()
	map.call(&"show_hour", 7.0)
	var at_dawn := lights.filter(func(light: Node3D) -> bool: return light.visible).size()
	var lamps := map.get_node_or_null("Lamps")
	# One light for each lamp and each building (six at step 19, eight from step 20).
	var expected := 4 + map.get_node("Houses").get_child_count()
	var err := ""
	if lamps == null or lamps.get_child_count() != 4:
		err = "the Map needs a Lamps node holding four lamp_post.tscn instances"
	elif lights.size() != expected:
		err = "the map should have %d night lights, the four lamps' and each building's Lit node, not %d" 				% [expected, lights.size()]
	elif by_day != 0 or at_night != expected or at_dawn != 0:
		err = "the night lights should be hidden at 13:00 and 07:00 and shown at 21:30; %d, %d and %d were shown" \
				% [by_day, at_night, at_dawn]
	if err == "":
		for building: Node3D in (map.get_node("Houses") as Node3D).get_children():
			var light := building.get_node_or_null("Lit/Light") as AreaLight3D
			var glass := building.get_node_or_null("Lit/WindowLeft") as MeshInstance3D
			if light == null or glass == null:
				err = "%s needs Lit/Light, an AreaLight3D, and Lit/WindowLeft" % building.name
			elif (-light.global_basis.z).dot(building.global_basis.z) < 0.99:
				err = "%s's window light shines along its −Z: turn it 180° so it shines out of the front, not into the house" \
						% building.name
			elif glass.material_override == null or glass.material_override.resource_path != "res://assets/art/tex_window_lit.tres":
				err = "%s's lit WindowLeft should wear tex_window_lit.tres" % building.name
			if err != "":
				break
	if err == "" and (load("res://assets/art/tex_window_lit.tres") as BaseMaterial3D).shading_mode \
			!= BaseMaterial3D.SHADING_MODE_UNSHADED:
		err = "tex_window_lit.tres should be unshaded, so the windows glow in the dark: copy it from starter/ again"
	_close(map)
	return err


# In a lamp's pool at night the messenger is in the light; a few steps into
# the dark, or under the same lamp by day, they are not.
func test_s19_messenger_in_the_light() -> Variant:
	var game := get_tree().root.get_node("Game")
	game.call(&"set_hour", 21.5)
	var village := await _open_village()
	var messenger := village.get_node("Messenger") as Node3D
	var err := ""
	if not messenger.has_method(&"in_light"):
		err = "messenger.gd needs in_light()"
	else:
		messenger.global_position = Vector3(-2.6, 0, -10.8)
		await _wait_physics(3)
		if not messenger.call(&"in_light"):
			err = "at 21:30, 1.3 m from the GateWest lamp, the messenger should be in the light"
		else:
			messenger.global_position = Vector3(-9, 0, 2)
			await _wait_physics(3)
			if messenger.call(&"in_light"):
				err = "between the baker's house and the green, far from every lamp and window, the messenger should be in the dark"
	if err == "":
		game.call(&"set_hour", 12.0)
		messenger.global_position = Vector3(-2.6, 0, -10.8)
		await _wait_physics(3)
		if messenger.call(&"in_light"):
			err = "by day the lamps are out: under one, the messenger isn't in its light"
	_close(village)
	return err


# At night a guard sees half as far, 6 m, and the cone shows it; 9 m off,
# the messenger is seen only while they stand in a lamp's light.
func test_s19_guards_see_half_as_far_at_night() -> Variant:
	var game := get_tree().root.get_node("Game")
	game.call(&"set_hour", 21.5)
	var parts := await _sight_world(Vector3(-2.6, 0, -1.8), Vector3.FORWARD, Vector3(-2.6, 0, -10.8))
	var world := parts[0]
	var guard := parts[1]
	var messenger := parts[2]
	world.call(&"show_hour", 21.5)
	await _wait_physics(3)
	var err := ""
	if absf(float(guard.call(&"view_range")) - 6.0) > 0.01:
		err = "at night view_range() should be half of sight_range, 6 m, not %s" % guard.call(&"view_range")
	elif _fan_reach(guard, Vector3.FORWARD) > 6.05:
		err = "at night the cone should reach 6 m, not %.2f m" % _fan_reach(guard, Vector3.FORWARD)
	elif guard.get(&"seen") != messenger:
		err = "the messenger 9 m off stands in the GateWest lamp's light: the guard should see them"
	else:
		(world.get_node("Lamps/GateWest/Lit") as Node3D).visible = false
		await _wait_physics(3)
		if guard.get(&"seen") != null:
			err = "with the lamp out, the messenger 9 m off is in the dark, past the guard's 6 m at night"
		else:
			messenger.global_position = Vector3(-2.6, 0, -6.8)
			await _wait_physics(3)
			if guard.get(&"seen") != messenger:
				err = "in the dark 5 m off, the messenger is within the guard's 6 m at night"
	if err == "":
		game.call(&"set_hour", 13.0)
		messenger.global_position = Vector3(-2.6, 0, -10.8)
		await _wait_physics(3)
		if guard.get(&"seen") != messenger or _fan_reach(guard, Vector3.FORWARD) < 11.9:
			err = "by day the guard sees the full 12 m again"
	_close(world)
	return err


# The manor watch walks inside the manor wall with a lantern, lit from
# 20:00; the market guard carries none. A catch by either costs an hour.
func test_s19_manor_watch() -> Variant:
	var game := get_tree().root.get_node("Game")
	game.call(&"set_hour", 19.99)
	var village := await _open_village()
	var watch := village.get_node_or_null("ManorGuard")
	var route := village.get_node_or_null("ManorRoute")
	var err := ""
	if watch == null or not watch.is_in_group(&"guards") or not watch.get(&"lantern"):
		err = "the Village needs ManorGuard, a guard.tscn (so in the group guards) with Lantern on"
	elif village.get_node("Guard").get(&"lantern") or not village.get_node("Guard").is_in_group(&"guards"):
		err = "the market Guard should be in the group guards and carry no lantern"
	elif route == null or route.get_child_count() < 4 or watch.get(&"route") != route:
		err = "ManorGuard's Route should be ManorRoute, with four RoutePoints"
	else:
		for point: Node3D in route.get_children():
			var at := point.global_position
			if at.x < -12.0 or at.x > 12.0 or at.z < -24.0 or at.z > -13.0:
				err = "ManorRoute's %s at %s should be inside the manor wall: x −12 to 12, z −24 to −13" % [point.name, at]
	var lantern := watch.get_node("Doll/Lantern") as Node3D if watch != null else null
	if err == "":
		if lantern.is_visible_in_tree():
			err = "before 20:00 the manor watch's lantern is out"
		else:
			await _wait_physics(30)
			if not lantern.is_visible_in_tree() or lantern.find_children("*", "OmniLight3D").is_empty():
				err = "from 20:00 the manor watch's Lantern shows, with an OmniLight3D under it"
			elif (village.get_node("Guard/Doll/Lantern") as Node3D).is_visible_in_tree():
				err = "the market guard carries no lantern, even at night"
	if err == "":
		var hour: float = game.call(&"hour")
		watch.emit_signal(&"caught", village.get_node("Messenger"))
		if game.call(&"caught") != 1 or float(game.call(&"hour")) < hour + 0.99:
			err = "a catch by the manor watch should cost an hour, as the market guard's does: connect every guard's caught"
	_close(village)
	return err


# --- Step 20: villagers on schedules -----------------------------------------

const SCHEDULE_SCRIPT := "res://scripts/schedule.gd"
const ENTRY_SCRIPT := "res://scripts/schedule_entry.gd"
const VILLAGER_SCENE := "res://scenes/villager.tscn"

## What step 20 dresses the villagers in: three outfits, four hairs, two hats.
const VILLAGER_CLOTHES: Dictionary[String, Array] = {
	"outfit": ["apro", "smck", "drss"],
	"hair": ["crop", "tail", "long", "bunn"],
	"hat": ["strw", "kerc"],
}

## Where step 24's recipients must be, read from their schedules:
## [person, hour, place, activity].
const RECIPIENT_HOURS: Array[Array] = [
	["baker", 7.0, "BakerStall", "work"],
	["baker", 14.9, "BakerStall", "work"],
	["baker", 15.0, "BakerHome", "home"],
	["miller", 10.0, "Mill", "work"],
	["miller", 19.0, "MillerHome", "home"],
	["housekeeper", 18.0, "ManorKitchen", "work"],
	["housekeeper", 23.9, "ManorKitchen", "work"],
]


func _clock(hour: float) -> String:
	return "%02d:%02d" % [floori(hour), roundi(fmod(hour, 1.0) * 60.0)]


func _entry(hour: float, place: StringName, activity: String) -> Resource:
	var entry: Resource = (load(ENTRY_SCRIPT) as GDScript).new()
	entry.set(&"hour", hour)
	entry.set(&"place", place)
	entry.set(&"activity", activity)
	return entry


func test_s20_schedule_resources() -> Variant:
	if not ResourceLoader.exists(SCHEDULE_SCRIPT) or not ResourceLoader.exists(ENTRY_SCRIPT):
		return "make scripts/schedule.gd (class Schedule) and scripts/schedule_entry.gd (class ScheduleEntry)"
	var entry: Resource = (load(ENTRY_SCRIPT) as GDScript).new()
	var activity_hint := ""
	for property in entry.get_property_list():
		if property.name == "activity":
			activity_hint = property.hint_string
	if entry.get(&"hour") != 8.0 or not entry.get(&"place") is StringName or entry.get(&"activity") != "work":
		return "a ScheduleEntry has @export hour (8.0), place (a StringName) and activity (\"work\")"
	# Step 22 adds "wander".
	if activity_hint != "work,chat,home" and activity_hint != "work,chat,home,wander":
		return "activity should be @export_enum(\"work\", \"chat\", \"home\"), not %s" % activity_hint
	var schedule: Resource = (load(SCHEDULE_SCRIPT) as GDScript).new()
	if schedule.call(&"entry_at", 9.0) != null:
		return "entry_at() on an empty Schedule should return null"
	var stall := _entry(7.0, &"BakerStall", "work")
	var home := _entry(15.0, &"BakerHome", "home")
	# An Array[ScheduleEntry], built without naming the class.
	schedule.set(&"entries", Array([stall, home], TYPE_OBJECT, &"Resource", load(ENTRY_SCRIPT)))
	var checks: Array[Array] = [[7.0, stall], [10.5, stall], [14.99, stall], [15.0, home], [23.5, home],
			[3.0, home], [6.9, home]]
	for check in checks:
		var got: Resource = schedule.call(&"entry_at", check[0])
		if got != check[1]:
			return "entry_at(%s) should give the entry from %s (the last one that has started; before the first, yesterday's last), not %s" \
					% [check[0], (check[1] as Resource).get(&"hour"), got.get(&"hour") if got != null else null]
	return ""


func test_s20_places_on_the_map() -> Variant:
	var village := await _open_village()
	var map := village.get_node("Map")
	var err := ""
	for house: String in ["Mill", "MillerCottage"]:
		var node := map.get_node_or_null("Houses/" + house)
		if node == null or node.scene_file_path != HOUSE:
			err = "Map/Houses needs %s, a house.tscn" % house
	var places := get_tree().get_nodes_in_group(&"places")
	if err == "" and (places.size() < 12 or map.get_node_or_null("Places") == null):
		err = "Map needs a Places node holding the villagers' Marker3Ds, each in the group places; found %d" % places.size()
	if err == "":
		await _path(village, Vector3(0, 0, 18), Vector3(0, 0, 2))
		var nav := village.get_world_3d().navigation_map
		for place: Node3D in places:
			if not place is Marker3D or not map.is_ancestor_of(place):
				err = "%s in the group places should be a Marker3D under Map/Places" % place.name
				break
			var path := await _path(village, Vector3(0, 0, 18), place.global_position)
			var on_mesh := NavigationServer3D.map_get_closest_point(nav, place.global_position)
			if _flat(on_mesh).distance_to(_flat(place.global_position)) > 0.3 or path.is_empty() \
					or _flat(path[-1]).distance_to(_flat(place.global_position)) > 0.3:
				err = "%s at %s is off the navigation mesh: move it clear of walls and props (and rebake)" \
						% [place.name, place.global_position]
				break
	_close(village)
	return err


func test_s20_eight_villagers() -> Variant:
	var village := await _open_village()
	var villagers := village.get_node_or_null("Villagers")
	var err := ""
	if villagers == null or villagers.get_child_count() != 8:
		err = "the Village needs a Villagers node holding eight villager.tscn instances"
	var used: Dictionary[String, Dictionary] = {"outfit": {}, "hair": {}, "hat": {}}
	var people: Dictionary[String, Node] = {}
	if err == "":
		for villager: Node3D in villagers.get_children():
			var schedule: Resource = villager.get(&"schedule")
			if villager.scene_file_path != VILLAGER_SCENE or not villager.is_in_group(&"villagers"):
				err = "%s should be a villager.tscn (so in the group villagers)" % villager.name
			elif schedule == null or (schedule.get(&"entries") as Array).is_empty():
				err = "%s needs a Schedule with entries" % villager.name
			if err != "":
				break
			for entry: Resource in schedule.get(&"entries"):
				if villager.call(&"place_of", entry) == null:
					err = "%s's schedule names %s, but no Marker3D in the group places has that name" \
							% [villager.name, entry.get(&"place")]
			people[villager.get(&"person")] = villager
			for layer: String in used:
				var frames := villager.get(StringName(layer)) as SpriteFrames
				var sprite := villager.get_node("Doll/" + layer.capitalize()) as AnimatedSprite3D
				if frames != null:
					used[layer][frames.resource_path.get_file().split("_")[3]] = true
				if sprite.sprite_frames != frames or sprite.visible != (frames != null):
					err = "%s's Doll/%s should wear its %s, and hide when it has none" \
							% [villager.name, layer.capitalize(), layer]
	if err == "":
		for layer: String in VILLAGER_CLOTHES:
			var items: Array = used[layer].keys()
			items.sort()
			var wanted: Array = VILLAGER_CLOTHES[layer].duplicate()
			wanted.sort()
			if items != wanted:
				err = "the villagers' %ss should be %s, all of them; found %s" % [layer, wanted, items]
	if err == "":
		for check in RECIPIENT_HOURS:
			var person: Node = people.get(check[0])
			var entry: Resource = person.get(&"schedule").call(&"entry_at", check[1]) if person != null else null
			if entry == null or entry.get(&"place") != StringName(check[2]) or entry.get(&"activity") != check[3]:
				err = "the %s should be at %s (%s) at %s: step 24's letters look for them there" \
						% [check[0], check[2], check[3], _clock(check[1])]
				break
	_close(village)
	return err


# Every villager stands at the place their schedule gives for the hour,
# facing the way it points, indoors if that is home.
func _check_layout(village: Node3D, hour: float) -> String:
	for villager: Node3D in village.get_node("Villagers").get_children():
		var entry: Resource = villager.get(&"schedule").call(&"entry_at", hour)
		var place := villager.call(&"place_of", entry) as Node3D
		var at_home: bool = entry.get(&"activity") == "home"
		var facing := -place.global_basis.z
		var heading: Vector3 = villager.get_node("Doll").get(&"heading")
		if _flat(villager.global_position).distance_to(_flat(place.global_position)) > 0.3:
			return "at %s the %s should start at %s, not %s" % [_clock(hour), villager.name,
					entry.get(&"place"), villager.global_position]
		if villager.visible == at_home or (villager as CollisionObject3D).collision_layer != (0 if at_home else 4):
			return "at %s the %s is %s: %s" % [_clock(hour), villager.name, entry.get(&"activity"),
					"indoors, hidden and off every layer" if at_home else "visible, on layer 3 (people)"]
		if _flat(heading).normalized().dot(_flat(facing).normalized()) < 0.99:
			return "the %s should face the way %s points (its −Z), not %s" % [villager.name, place.name, heading]
	return ""


func test_s20_the_village_by_the_clock() -> Variant:
	var game := get_tree().root.get_node("Game")
	var village := await _open_village()
	var err := _check_layout(village, 8.0)
	var baker := village.get_node_or_null("Villagers/Baker")
	var keeper := village.get_node_or_null("Villagers/Housekeeper")
	if err == "" and (baker == null or keeper == null):
		err = "name the baker's and the housekeeper's villagers Baker and Housekeeper"
	if err == "":
		var note := baker.get_node("Emote") as AnimatedSprite3D
		var talk := keeper.get_node("Emote") as AnimatedSprite3D
		if baker.get_node("Doll").get(&"action") != "work" or not note.visible or note.animation != &"note":
			err = "at work at 08:00 the baker plays work, with a note over their head"
		elif keeper.get_node("Doll").get(&"action") != "idle" or not talk.visible or talk.animation != &"talk":
			err = "chatting at the well at 08:00 the housekeeper stands idle, with dots over their head"
	_close(village)
	if err == "":
		# Continue at 19:30: the village is laid out from the clock alone.
		game.call(&"set_hour", 19.5)
		village = await _open_village()
		err = _check_layout(village, 19.5)
		var hidden := 0
		for villager: Node3D in village.get_node("Villagers").get_children():
			hidden += 0 if villager.visible else 1
		if err == "" and (hidden < 2 or hidden > 6):
			err = "at 19:30 some villagers should be at home and some still out; %d are home" % hidden
		_close(village)
	return err


func test_s20_walk_to_the_next_place() -> Variant:
	var game := get_tree().root.get_node("Game")
	game.call(&"set_hour", 16.99)
	var village := await _open_village()
	var seller := village.get_node_or_null("Villagers/ClothSeller") as Node3D
	var baker := village.get_node_or_null("Villagers/Baker") as Node3D
	var fruit := village.get_node_or_null("Villagers/FruitSeller") as Node3D
	if seller == null or baker == null or fruit == null:
		_close(village)
		return "name the villagers ClothSeller, Baker and FruitSeller"
	var well := (seller.call(&"place_of", seller.get(&"schedule").call(&"entry_at", 17.0)) as Node3D)
	var stall := fruit.global_position
	var err := ""
	var walked := false
	var arrived := -1
	for frame in 900:
		await get_tree().physics_frame
		if baker.visible:
			err = "the baker, at home since 15:00, should stay in at 17:00: a new hour with the same entry changes nothing"
			break
		if seller.get_node("Doll").get(&"action") == "walk":
			walked = true
		if walked and arrived < 0 and _flat(seller.global_position).distance_to(_flat(well.global_position)) < 0.6 \
				and seller.get_node("Doll").get(&"action") != "walk":
			arrived = frame
		if arrived >= 0 and frame > arrived + 5:
			break
	if err == "":
		var heading: Vector3 = seller.get_node("Doll").get(&"heading")
		var emote := seller.get_node("Emote") as AnimatedSprite3D
		if not walked:
			err = "at 17:00 the cloth seller should walk (action walk) to the well"
		elif arrived < 0:
			err = "the cloth seller should reach the well within 15 seconds, not stop at %s" % seller.global_position
		elif _flat(heading).normalized().dot(_flat(-well.global_basis.z).normalized()) < 0.99:
			err = "at the well the cloth seller should turn the way the Well marker points"
		elif not emote.visible or emote.animation != &"talk":
			err = "chatting at the well, the cloth seller shows the talk dots"
		elif fruit.global_position.distance_to(stall) > 0.05:
			err = "the fruit seller's entry hasn't changed at 17:00, so they stay at the stall"
	_close(village)
	return err


# Waits until a villager goes in (or comes out), and says whether the door
# sounded as they did.
func _wait_door(villager: Node3D, inside: bool, frames: int) -> int:
	for frame in frames:
		await get_tree().physics_frame
		if villager.get(&"inside") == inside:
			return 1 if (villager.get_node("Door") as AudioStreamPlayer3D).playing else 0
	return -1


func test_s20_going_home() -> Variant:
	var game := get_tree().root.get_node("Game")
	game.call(&"set_hour", 19.99)
	var village := await _open_village()
	var seller := village.get_node("Villagers/ClothSeller") as Node3D
	var home := (seller.call(&"place_of", seller.get(&"schedule").call(&"entry_at", 20.0)) as Node3D)
	var door := await _wait_door(seller, true, 1200)
	var err := ""
	if door < 0:
		err = "at 20:00 the cloth seller should walk home to WestHome and go in, within 20 seconds"
	elif door == 0:
		err = "going in, the villager plays their Door sound"
	elif seller.visible or seller.collision_layer != 0:
		err = "indoors the villager is hidden and on no collision layer"
	elif _flat(seller.global_position).distance_to(_flat(home.global_position)) > 0.6:
		err = "the cloth seller should go in at WestHome, not at %s" % seller.global_position
	_close(village)
	return err


func test_s20_coming_out() -> Variant:
	var game := get_tree().root.get_node("Game")
	game.call(&"set_hour", 6.99)
	var village := await _open_village()
	var fruit := village.get_node("Villagers/FruitSeller") as Node3D
	var err := ""
	if fruit.visible or not fruit.get(&"inside"):
		err = "before 07:00 the fruit seller is still at home (yesterday's last entry), hidden"
	else:
		var door := await _wait_door(fruit, false, 60)
		if door < 0:
			err = "at 07:00 the fruit seller should come out"
		elif door == 0:
			err = "coming out, the villager plays their Door sound"
		elif not fruit.visible or fruit.collision_layer != 4:
			err = "out of doors the villager is visible again, on layer 3 (people)"
		else:
			await _wait_physics(10)
			if fruit.get_node("Doll").get(&"action") != "walk":
				err = "out of the door, the fruit seller walks to the stall"
	if err == "":
		# They come up to the stall from the south, then turn round to serve.
		var stall := fruit.call(&"place_of", fruit.get(&"schedule").call(&"entry_at", 7.0)) as Node3D
		var doll := fruit.get_node("Doll")
		for frame in 1500:
			await get_tree().physics_frame
			if doll.get(&"action") != "walk":
				break
		var heading: Vector3 = doll.get(&"heading")
		if _flat(fruit.global_position).distance_to(_flat(stall.global_position)) > 0.6:
			err = "the fruit seller should walk to FruitStall within 25 seconds, not stop at %s" % fruit.global_position
		elif doll.get(&"action") != "work":
			err = "at the stall the fruit seller works (action work)"
		elif _flat(heading).normalized().dot(_flat(-stall.global_basis.z).normalized()) < 0.99:
			err = "arriving, a villager turns the way their place's marker points: the fruit seller faces %s, not %s" % [
					-stall.global_basis.z, heading]
	_close(village)
	return err


# Step 21: a crowd at the market ---------------------------------------------

const CART := "res://scenes/hand_cart.tscn"
## The ground under the hand cart's Shape (x and z), with the cart at
## (-3.5, 0, 1).
const CART_AREA := Rect2(-4.1, -0.4, 1.2, 2.2)
## How near two people may come as they pass: their Agents' radii of 0.4
## each, less a little. Two capsules touching are 0.6 m apart.
const PASSING := 0.7


func test_s21_avoidance_settings() -> Variant:
	for scene: String in [GUARD_SCENE, VILLAGER_SCENE]:
		var person := (load(scene) as PackedScene).instantiate()
		var agent := person.get_node("Agent") as NavigationAgent3D
		var problem := ""
		if not agent.avoidance_enabled:
			problem = "%s: turn on the Agent's Avoidance Enabled" % scene.get_file()
		elif not is_equal_approx(agent.radius, 0.4):
			problem = "%s: the Agent's avoidance Radius should be 0.4, not %s" % [scene.get_file(), agent.radius]
		person.free()
		if problem != "":
			return problem
	var messenger := (load(MESSENGER_SCENE) as PackedScene).instantiate()
	var obstacle := messenger.get_node_or_null("Obstacle") as NavigationObstacle3D
	var err := ""
	if obstacle == null:
		err = "give the Messenger a NavigationObstacle3D child named Obstacle"
	elif not is_equal_approx(obstacle.radius, 0.3) or not obstacle.avoidance_enabled:
		err = "the messenger's Obstacle needs Radius 0.3 and Avoidance Enabled on"
	elif not obstacle.vertices.is_empty():
		err = "the messenger moves, so their Obstacle has a Radius and no Vertices"
	messenger.free()
	return err


# Two villagers walking at each other step aside, and both get where they go.
func test_s21_people_pass_each_other() -> Variant:
	var game := get_tree().root.get_node("Game")
	game.call(&"set_hour", 11.99)
	var world := await _open_world()
	_place(world, &"North", Vector3(0, 0, 6))
	_place(world, &"South", Vector3(0, 0, 14))
	var one := _villager_with([[0.0, &"South", "work"], [12.0, &"North", "work"]])
	var two := _villager_with([[0.0, &"North", "work"], [12.0, &"South", "work"]])
	world.add_child(one)
	world.add_child(two)
	await _wait_physics(10)
	game.call(&"pass_time", 1.0)
	var nearest := INF
	var arrived := -1
	for frame in 900:
		await get_tree().physics_frame
		nearest = minf(nearest, _flat(one.global_position).distance_to(_flat(two.global_position)))
		if _flat(one.global_position).distance_to(Vector2(0, 6)) < 0.6 \
				and _flat(two.global_position).distance_to(Vector2(0, 14)) < 0.6:
			arrived = frame
			break
	var err := ""
	if nearest < PASSING:
		err = "walking at each other, two villagers came %.2f m apart: avoiding, they keep about 0.8 m" % nearest
	elif arrived < 0:
		err = "the two villagers should pass each other within 15 seconds, not stop at %s and %s" % [
				one.global_position, two.global_position]
	_close(world)
	return err


# Whoever walks steps round whoever stands, and the one standing isn't
# pushed aside: a guard walking past a villager at their place, then a
# villager walking past a guard who stands still.
func test_s21_standing_right_of_way() -> Variant:
	var game := get_tree().root.get_node("Game")
	game.call(&"set_hour", 11.99)
	for walker_is_guard: bool in [true, false]:
		var world := await _open_world()
		_place(world, &"North", Vector3(0.15, 0, 6))
		_place(world, &"Middle", Vector3(0, 0, 10))
		_place(world, &"South", Vector3(0.15, 0, 14))
		var guard := (load(GUARD_SCENE) as PackedScene).instantiate() as Node3D
		var villager: Node3D
		if walker_is_guard:
			guard.position = Vector3(0.15, 0, 14)
			villager = _villager_with([[0.0, &"Middle", "work"]])
		else:
			guard.position = Vector3(0, 0, 10)
			villager = _villager_with([[0.0, &"South", "work"], [12.0, &"North", "work"]])
		world.add_child(guard)
		world.add_child(villager)
		await _wait_physics(10)
		var walker := guard if walker_is_guard else villager
		var stander := villager if walker_is_guard else guard
		if walker_is_guard:
			guard.call(&"go_to", Vector3(0.15, 0, 6))
		else:
			game.call(&"pass_time", 1.0)
		var nearest := INF
		var pushed := 0.0
		var arrived := false
		for frame in 900:
			await get_tree().physics_frame
			nearest = minf(nearest, _flat(walker.global_position).distance_to(_flat(stander.global_position)))
			pushed = maxf(pushed, _flat(stander.global_position).distance_to(Vector2(0, 10)))
			if frame > 30 and _flat(walker.global_position).distance_to(Vector2(0.15, 6)) < 0.6:
				arrived = true
				break
		var who := "guard" if walker_is_guard else "villager"
		var other := "villager" if walker_is_guard else "guard"
		var err := ""
		if nearest < PASSING:
			err = "a walking %s came %.2f m from a %s standing still: avoiding, they keep about 0.8 m" % [
					who, nearest, other]
		elif pushed > 0.1:
			err = "the %s standing still was pushed %.2f m aside by a walking %s: standing, they have the right of way (priority 1, walking 0.5)" % [
					other, pushed, who]
		elif not arrived:
			err = "the %s should walk round the %s within 15 seconds, not stop at %s" % [
					who, other, walker.global_position]
		_close(world)
		if err != "":
			return err
	return ""


# People step round the messenger, an obstacle that tells them where it's
# going; hidden, the messenger is no obstacle.
func test_s21_people_step_round_the_messenger() -> Variant:
	var game := get_tree().root.get_node("Game")
	game.call(&"set_hour", 11.99)
	var world := await _open_world()
	_place(world, &"North", Vector3(0, 0, 6))
	_place(world, &"South", Vector3(0, 0, 14))
	var villager := _villager_with([[0.0, &"South", "work"], [12.0, &"North", "work"]])
	world.add_child(villager)
	var messenger := (load(MESSENGER_SCENE) as PackedScene).instantiate() as CharacterBody3D
	messenger.position = Vector3(0.15, 0, 10)
	world.add_child(messenger)
	await _wait_physics(10)
	game.call(&"pass_time", 1.0)
	var nearest := INF
	var arrived := false
	for frame in 900:
		await get_tree().physics_frame
		nearest = minf(nearest, _flat(villager.global_position).distance_to(_flat(messenger.global_position)))
		if _flat(villager.global_position).distance_to(Vector2(0, 6)) < 0.6:
			arrived = true
			break
	var obstacle := messenger.get_node_or_null("Obstacle") as NavigationObstacle3D
	var err := ""
	if nearest < 0.6:
		err = "a villager walked %.2f m from the messenger: they step round the messenger's Obstacle (0.4 + 0.3 m)" % nearest
	elif not arrived:
		err = "the villager should walk round the messenger within 15 seconds, not stop at %s" % villager.global_position
	elif obstacle == null:
		err = "give the Messenger a NavigationObstacle3D child named Obstacle"
	else:
		Input.action_press(&"move_right")
		await _wait_physics(10)
		var walking := messenger.velocity
		var told := obstacle.velocity
		Input.action_release(&"move_right")
		await _wait_physics(2)
		var spot := world.get_node("Barrels/BarrelInn")
		if _flat(walking).length() < 1.0 or _flat(told).distance_to(_flat(walking)) > 0.01:
			err = "walking, the messenger gives the Obstacle their velocity (%s) every physics frame, not %s" % [
					walking, told]
		elif not _flat(obstacle.velocity).is_zero_approx():
			err = "standing still, the messenger's Obstacle has no velocity either, not %s" % obstacle.velocity
		else:
			messenger.call(&"hide_in", spot)
			if obstacle.avoidance_enabled:
				err = "hiding, the messenger turns off their Obstacle's avoidance: nobody steps round a barrel"
			else:
				messenger.call(&"come_out")
				if not obstacle.avoidance_enabled:
					err = "coming out of hiding, the messenger turns their Obstacle's avoidance back on"
	_close(world)
	return err


# The hand cart stands in the market and is baked into the navigation mesh,
# so a path that would run through it goes round, and a villager walks it.
func test_s21_the_hand_cart() -> Variant:
	if not ResourceLoader.exists(CART):
		return "save the hand cart as scenes/hand_cart.tscn"
	var game := get_tree().root.get_node("Game")
	game.call(&"set_hour", 11.99)
	var world := await _open_world()
	var cart := world.get_node_or_null("Market/HandCart") as StaticBody3D
	var err := ""
	if cart == null or cart.scene_file_path != CART:
		err = "put a hand_cart.tscn named HandCart in the map's Market"
	elif not cart.global_position.is_equal_approx(Vector3(-3.5, 0, 1)) or cart.rotation != Vector3.ZERO:
		err = "the HandCart goes at (-3.5, 0, 1), not turned"
	else:
		var path := await _path(world, Vector3(-3.5, 0, 4), Vector3(-3.5, 0, -3))
		if path.is_empty() or _crosses(path, CART_AREA):
			err = "a path past the cart should go round it: bake the map's navigation mesh again"
	if err == "":
		_place(world, &"North", Vector3(-3.5, 0, -3))
		_place(world, &"South", Vector3(-3.5, 0, 4))
		var villager := _villager_with([[0.0, &"South", "work"], [12.0, &"North", "work"]])
		world.add_child(villager)
		await _wait_physics(10)
		game.call(&"pass_time", 1.0)
		var arrived := false
		for frame in 600:
			await get_tree().physics_frame
			if _flat(villager.global_position).distance_to(Vector2(-3.5, -3)) < 0.6:
				arrived = true
				break
		if not arrived:
			err = "a villager should walk round the cart within 10 seconds, not stop at %s" % villager.global_position
	_close(world)
	return err


# Walking west behind the fruit stall, a guard steps round a villager standing
# at its corner, and so passes the corner of their path, at the villager's
# feet, without reaching it. Their agent turns them back for it, which
# avoidance won't allow: held up for a second, they walk on through. So does
# a villager walking the same way.
# Indoors a villager is no avoidance agent: nobody steers round, or is held
# up by, someone who isn't there.
func test_s21_indoors_out_of_the_way() -> Variant:
	var world := await _open_world()
	_place(world, &"Home", Vector3(0, 0, 12))
	var villager := _villager_with([[0.0, &"Home", "home"]])
	world.add_child(villager)
	await _wait_physics(2)
	var agent := villager.get_node("Agent") as NavigationAgent3D
	var indoors := agent.avoidance_enabled
	villager.call(&"_set_inside", false)
	var outdoors := agent.avoidance_enabled
	_close(world)
	if indoors:
		return "indoors, a villager's Agent should have avoidance off: _set_inside() sets avoidance_enabled = not inside"
	return "" if outdoors else "back outdoors, a villager's Agent needs avoidance on again"


func test_s21_held_up() -> Variant:
	var game := get_tree().root.get_node("Game")
	game.call(&"set_hour", 11.99)
	for walker_is_guard: bool in [true, false]:
		var world := await _open_world()
		_place(world, &"Corner", Vector3(4.54, 0, -7.05))
		_place(world, &"East", Vector3(7, 0, -7))
		_place(world, &"West", Vector3(-7, 0, -7.5))
		var stander := _villager_with([[0.0, &"Corner", "work"]])
		world.add_child(stander)
		var walker: Node3D
		if walker_is_guard:
			walker = (load(GUARD_SCENE) as PackedScene).instantiate() as Node3D
			walker.position = Vector3(7, 0, -7)
		else:
			walker = _villager_with([[0.0, &"East", "work"], [12.0, &"West", "work"]])
		world.add_child(walker)
		await _wait_physics(10)
		if walker_is_guard:
			walker.call(&"go_to", Vector3(-7, 0, -7.5))
		else:
			game.call(&"pass_time", 1.0)
		var arrived := false
		for frame in 900:
			await get_tree().physics_frame
			if frame > 30 and _flat(walker.global_position).distance_to(Vector2(-7, -7.5)) < 0.6:
				arrived = true
				break
		var who := "guard" if walker_is_guard else "villager"
		var err := ""
		if not arrived:
			err = "held up by someone standing on a corner of their path, a walking %s should walk on through after a second, not stop at %s" % [
					who, walker.global_position]
		elif _flat(stander.global_position).distance_to(Vector2(4.54, -7.05)) > 0.1:
			err = "the %s walks through the villager standing at the corner, who keeps their place" % who
		_close(world)
		if err != "":
			return err
	return ""


# Step 22: a small behavior tree ---------------------------------------------

const BT_NODE := "res://scripts/bt/bt_node.gd"
const BT_SELECTOR := "res://scripts/bt/bt_selector.gd"
const BT_SEQUENCE := "res://scripts/bt/bt_sequence.gd"
## A leaf for the tests: says the statuses in `answers` one tick after
## another, the last one for ever, and counts its ticks and interrupts.
const TEST_LEAF := """extends "res://scripts/bt/bt_node.gd"
var answers: Array = []
var ticks := 0
var interrupts := 0
func tick(_delta: float) -> Status:
	ticks += 1
	return answers[mini(ticks, answers.size()) - 1]
func interrupt() -> void:
	interrupts += 1
"""
## The villager's brain: each node, its script under scripts/, and the
## settings a leaf needs.
const BRAIN_NODES: Dictionary[String, Array] = {
	"Brain": ["bt/bt_selector.gd", {}],
	"Brain/Flee": ["bt/bt_sequence.gd", {}],
	"Brain/Flee/ChaseNearby": ["villager_brain/chase_nearby.gd", {"radius": 5.0}],
	"Brain/Flee/StepAside": ["villager_brain/step_aside.gd", {"distance": 3.0}],
	"Brain/FollowSchedule": ["bt/bt_sequence.gd", {}],
	"Brain/FollowSchedule/IsActivity": ["villager_brain/is_activity.gd", {"activities": ["work", "chat", "home"]}],
	"Brain/FollowSchedule/WalkToPlace": ["villager_brain/walk_to_place.gd", {}],
	"Brain/FollowSchedule/DoActivity": ["villager_brain/do_activity.gd", {}],
	"Brain/Wander": ["villager_brain/wander.gd", {"reach": 2.5}],
}


func test_s22_selector_and_sequence() -> Variant:
	for path: String in [BT_NODE, BT_SELECTOR, BT_SEQUENCE]:
		if not ResourceLoader.exists(path):
			return "create %s" % path
	var status: Dictionary = (load(BT_NODE) as GDScript).get_script_constant_map().get("Status", {})
	if status.keys() != ["SUCCESS", "FAILURE", "RUNNING"]:
		return "BTNode needs enum Status { SUCCESS, FAILURE, RUNNING }"
	var ok: int = status["SUCCESS"]
	var fail: int = status["FAILURE"]
	var running: int = status["RUNNING"]
	var leaf := GDScript.new()
	leaf.source_code = TEST_LEAF
	leaf.reload()
	var err := ""
	# A Selector: the first child that doesn't fail decides, every tick
	# from the first child.
	var selector := _bt(BT_SELECTOR, leaf, [[fail], [running, running, ok], [ok]])
	var kids := selector.get_children()
	var first: int = selector.call(&"tick", 0.1)
	var second: int = selector.call(&"tick", 0.1)
	var third: int = selector.call(&"tick", 0.1)
	if first != running or kids[2].get(&"ticks") != 0:
		err = "a Selector says what its first child that doesn't fail says (here RUNNING), and asks no child after it"
	elif kids[0].get(&"ticks") != 3 or second != running:
		err = "each tick a Selector starts again from its first child"
	elif third != ok:
		err = "a Selector says SUCCESS when the child it is running succeeds"
	_close(selector)
	if err == "":
		selector = _bt(BT_SELECTOR, leaf, [[fail], [fail]])
		if selector.call(&"tick", 0.1) != fail:
			err = "a Selector whose children all fail fails"
		_close(selector)
	if err == "":
		selector = _bt(BT_SELECTOR, leaf, [[fail, ok], [running]])
		kids = selector.get_children()
		selector.call(&"tick", 0.1)
		if selector.call(&"tick", 0.1) != ok or kids[1].get(&"interrupts") != 1:
			err = "when an earlier child takes over, a Selector interrupts the child that was RUNNING"
		_close(selector)
	# A Sequence: each child in turn until one fails; RUNNING carries on
	# from the same child next tick.
	if err == "":
		var sequence := _bt(BT_SEQUENCE, leaf, [[ok], [running, ok], [ok]])
		kids = sequence.get_children()
		first = sequence.call(&"tick", 0.1)
		if first != running or kids[2].get(&"ticks") != 0:
			err = "a Sequence stops at a RUNNING child and says RUNNING"
		else:
			second = sequence.call(&"tick", 0.1)
			if kids[0].get(&"ticks") != 1:
				err = "after RUNNING, a Sequence carries on from the same child: the ones before it aren't asked again"
			elif second != ok or kids[2].get(&"ticks") != 1:
				err = "a Sequence succeeds when its last child does"
			else:
				sequence.call(&"tick", 0.1)
				if kids[0].get(&"ticks") != 2:
					err = "after succeeding, a Sequence starts again from its first child"
		_close(sequence)
	if err == "":
		var sequence := _bt(BT_SEQUENCE, leaf, [[ok], [fail], [ok]])
		kids = sequence.get_children()
		if sequence.call(&"tick", 0.1) != fail or kids[2].get(&"ticks") != 0:
			err = "a Sequence fails at its first child that fails, and asks no child after it"
		else:
			sequence.call(&"tick", 0.1)
			if kids[0].get(&"ticks") != 2:
				err = "after failing, a Sequence starts again from its first child"
		_close(sequence)
	if err == "":
		var sequence := _bt(BT_SEQUENCE, leaf, [[ok], [running]])
		kids = sequence.get_children()
		sequence.call(&"tick", 0.1)
		sequence.call(&"interrupt")
		sequence.call(&"tick", 0.1)
		if kids[1].get(&"interrupts") != 1 or kids[0].get(&"ticks") != 2:
			err = "interrupted, a Sequence interrupts its RUNNING child and starts again from the first"
		_close(sequence)
	return err


func test_s22_the_brain() -> Variant:
	var villager := (load(VILLAGER_SCENE) as PackedScene).instantiate()
	var err := _check_nodes(villager, BRAIN_NODES)
	if err == "":
		# Step 23 puts a branch between Flee and FollowSchedule.
		var brain := villager.get_node("Brain")
		var first := brain.get_child(0).name
		var last := brain.get_child(brain.get_child_count() - 1).name
		if first != &"Flee" or last != &"Wander":
			err = "the Brain's branches go Flee first, then FollowSchedule, and Wander last"
	villager.free()
	return err


# The brain thinks ten times a second: a leaf put first in it is ticked
# about ten times in sixty physics frames.
func test_s22_ten_times_a_second() -> Variant:
	var leaf := GDScript.new()
	leaf.source_code = TEST_LEAF
	leaf.reload()
	var fail: int = (load(BT_NODE) as GDScript).get_script_constant_map()["Status"]["FAILURE"]
	var world := await _open_world()
	_place(world, &"Spot", Vector3(0, 0, 10))
	var villager := _villager_with([[0.0, &"Spot", "work"]])
	var counter := Node.new()
	counter.set_script(leaf)
	counter.set(&"answers", [fail])
	villager.get_node("Brain").add_child(counter)
	villager.get_node("Brain").move_child(counter, 0)
	world.add_child(villager)
	var start: int = counter.get(&"ticks")
	await _wait_physics(60)
	var ticks: int = counter.get(&"ticks") - start
	var err := ""
	if start != 1:
		err = "the brain thinks once in the villager's _ready(), so they show what they do at once"
	elif ticks < 9 or ticks > 11:
		err = "the brain should think ten times a second: %d ticks in one second" % ticks
	elif villager.get_node("Doll").get(&"action") != "work":
		err = "a brain whose first branch fails goes on to the next: the villager should still work"
	_close(world)
	return err


# A guard chasing nearby: the villager steps out of the way, then goes back
# to work. A chase further off than five metres changes nothing, and nor
# does one past the door of a villager at home.
func test_s22_flee_beats_the_schedule() -> Variant:
	var world := await _open_world()
	_place(world, &"Spot", Vector3(0, 0, 10))
	var villager := _villager_with([[0.0, &"Spot", "work"]])
	world.add_child(villager)
	var guard := (load(GUARD_SCENE) as PackedScene).instantiate() as Node3D
	guard.position = Vector3(6, 0, 10)
	world.add_child(guard)
	await _wait_physics(10)
	var doll := villager.get_node("Doll")
	var err := ""
	guard.set(&"alarmed", true)
	await _wait_physics(30)
	if doll.get(&"action") != "work" or _flat(villager.global_position).distance_to(Vector2(0, 10)) > 0.1:
		err = "a chase 6 m away is too far to matter: the villager keeps working"
	if err == "":
		guard.global_position = Vector3(1.5, 0, 10)
		var walked := false
		for frame in 240:
			await get_tree().physics_frame
			walked = walked or doll.get(&"action") == "walk"
		var moved := _flat(villager.global_position).distance_to(Vector2(0, 10))
		var emote := villager.get_node("Emote") as AnimatedSprite3D
		if not walked or moved < 2.5:
			err = "with a guard chasing 1.5 m away, the villager should step about 3 m out of the way, not %.1f m" % moved
		elif emote.visible:
			err = "stepping aside, the villager stops working: no note over their head"
	if err == "":
		guard.set(&"alarmed", false)
		var back := false
		for frame in 600:
			await get_tree().physics_frame
			if doll.get(&"action") == "work":
				back = true
				break
		if not back or _flat(villager.global_position).distance_to(Vector2(0, 10)) > 0.6:
			err = "when the chase is over the villager walks back to their place and works, not stops at %s" % villager.global_position
	if err == "":
		# Indoors, a villager pays no heed to a chase past their door.
		_place(world, &"Home", Vector3(0, 0, 12))
		var indoors := _villager_with([[0.0, &"Home", "home"]])
		world.add_child(indoors)
		guard.global_position = Vector3(1, 0, 12)
		guard.set(&"alarmed", true)
		await _wait_physics(30)
		if indoors.visible or not indoors.get(&"inside"):
			err = "a villager at home stays in when a guard chases past their door"
	_close(world)
	return err


# With nothing else to do (the activity wander), a villager strolls near
# their place: from spot to spot, standing a while at each, never further
# than the Wander's reach.
func test_s22_wander() -> Variant:
	var world := await _open_world()
	_place(world, &"Yard", Vector3(0, 0, 10))
	var villager := _villager_with([[0.0, &"Yard", "wander"]])
	world.add_child(villager)
	var doll := villager.get_node("Doll")
	var emote := villager.get_node("Emote") as AnimatedSprite3D
	var walks := 0
	var walking := false
	var furthest := 0.0
	var err := ""
	for frame in 1200:
		await get_tree().physics_frame
		var now: bool = doll.get(&"action") == "walk"
		if now and not walking:
			walks += 1
		walking = now
		furthest = maxf(furthest, _flat(villager.global_position).distance_to(Vector2(0, 10)))
		if emote.visible:
			err = "wandering, a villager shows no emote"
			break
	if err == "" and walks < 3:
		err = "in 20 seconds a wandering villager should stroll to three spots or more, not %d" % walks
	elif err == "" and furthest > 3.6:
		err = "a wandering villager stays within the Wander's reach of their place, not %.1f m from it" % furthest
	_close(world)
	if err == "":
		var village := await _open_village()
		var keeper := village.get_node("Villagers/Innkeeper")
		var entry: Resource = keeper.get(&"schedule").call(&"entry_at", 15.0)
		if entry.get(&"place") != &"InnYard" or entry.get(&"activity") != "wander":
			err = "from 14:00 to 17:00 the innkeeper wanders in the InnYard"
		_close(village)
	return err


# The hour strikes a wander entry while the villager walks to work: the
# walk fails, the Sequence asks IsActivity again, and Wander takes over,
# instead of the walk going on to the wander place to stand there.
func test_s22_a_new_entry_on_the_way() -> Variant:
	var game := get_tree().root.get_node("Game")
	game.call(&"set_hour", 8.5)
	var world := await _open_world()
	_place(world, &"Home", Vector3(0, 0, 6))
	_place(world, &"Work", Vector3(0, 0, 14))
	_place(world, &"Yard", Vector3(0, 0, 10))
	var villager := _villager_with([[0.0, &"Home", "work"], [9.0, &"Work", "work"], [10.0, &"Yard", "wander"]])
	world.add_child(villager)
	await _wait_physics(10)
	game.call(&"set_hour", 9.0)
	await _wait_physics(30)
	var walking: bool = villager.call(&"is_walking")
	game.call(&"set_hour", 10.0)
	# The Brain's running branch: Wander once FollowSchedule has given up.
	var brain := villager.get_node("Brain")
	var wandered := false
	for frame in 120:
		await get_tree().physics_frame
		if brain.get(&"_running") == brain.get_node("Wander"):
			wandered = true
			break
	var doing: String = villager.get(&"doing")
	_close(world)
	if not walking:
		return "at 09:00 the villager should set off from Home to Work"
	if not wandered:
		return "a wander entry that starts on the way should be wandered (Wander running), not walked to and stood in; doing is \"%s\"" % doing
	return ""


# Checks that each node in `nodes` is there, with its script under
# scripts/ and its settings.
func _check_nodes(villager: Node, nodes: Dictionary[String, Array]) -> String:
	for path: String in nodes:
		var node := villager.get_node_or_null(path)
		var script_path: String = "res://scripts/" + nodes[path][0]
		if node == null:
			return "villager.tscn needs a node %s" % path
		if node.get_script() == null or (node.get_script() as Script).resource_path != script_path:
			return "%s should have the script %s" % [path, script_path]
		var settings: Dictionary = nodes[path][1]
		for property: String in settings:
			var value: Variant = node.get(property)
			if value is PackedStringArray:
				value = Array(value)
			if value != settings[property]:
				return "%s's %s should be %s, not %s" % [path, property, settings[property], value]
	return ""


# A composite node with test leaves for children, each saying its list of
# statuses in turn.
func _bt(composite: String, leaf: GDScript, answers: Array) -> Node:
	var node := Node.new()
	node.set_script(load(composite))
	for list: Array in answers:
		var child := Node.new()
		child.set_script(leaf)
		child.set(&"answers", list)
		node.add_child(child)
	add_child(node)
	return node


# Makes a villager for a test, with a schedule of [hour, place, activity]
# entries.
func _villager_with(entries: Array) -> Node3D:
	var villager := (load(VILLAGER_SCENE) as PackedScene).instantiate() as Node3D
	var list := Array([], TYPE_OBJECT, &"Resource", load(ENTRY_SCRIPT))
	for entry: Array in entries:
		list.append(_entry(entry[0], entry[1], entry[2]))
	var schedule: Resource = (load(SCHEDULE_SCRIPT) as GDScript).new()
	schedule.set(&"entries", list)
	villager.set(&"schedule", schedule)
	return villager


# Adds a place: a marker in the group places.
func _place(world: Node3D, place: StringName, at: Vector3) -> void:
	var marker := Marker3D.new()
	marker.name = place
	marker.position = at
	marker.add_to_group(&"places")
	world.add_child(marker)


func _open_map() -> Node3D:
	var map := (load(MAP_SCENE) as PackedScene).instantiate() as Node3D
	add_child(map)
	await get_tree().process_frame
	return map


# Which way the map's light shines after show_hour(), and its colour.
func _light_at(map: Node, hour: float) -> Array:
	map.call(&"show_hour", hour)
	var sun := map.get_node("Sun") as DirectionalLight3D
	return [-sun.global_basis.z, sun.light_color]


# Presses an action as a key press would, and lets two frames go by for the
# game to handle it.
func _press(action: StringName) -> void:
	var press := InputEventAction.new()
	press.action = action
	press.pressed = true
	Input.parse_input_event(press)
	var release := InputEventAction.new()
	release.action = action
	Input.parse_input_event(release)
	await _wait_physics(2)


# Asks the navigation map for a path, waiting for the map to take in the
# region's mesh first: that happens on the next sync after the scene starts.
func _path(village: Node3D, from: Vector3, to: Vector3) -> PackedVector3Array:
	var nav := village.get_world_3d().navigation_map
	var path := PackedVector3Array()
	for i in 60:
		path = NavigationServer3D.map_get_path(nav, from, to, true)
		if not path.is_empty():
			break
		await get_tree().physics_frame
	return path


func _length(path: PackedVector3Array) -> float:
	var length := 0.0
	for i in range(1, path.size()):
		length += Vector2(path[i].x, path[i].z).distance_to(Vector2(path[i - 1].x, path[i - 1].z))
	return length


# Whether a path passes over a rectangle of ground (x, z), checked every
# 10 cm.
func _crosses(path: PackedVector3Array, area: Rect2) -> bool:
	for i in range(1, path.size()):
		var a := Vector2(path[i - 1].x, path[i - 1].z)
		var b := Vector2(path[i].x, path[i].z)
		var steps := maxi(1, ceili(a.distance_to(b) / 0.1))
		for k in steps + 1:
			if area.has_point(a.lerp(b, float(k) / steps)):
				return true
	return false


func _open_village() -> Node3D:
	var village := (load(VILLAGE_SCENE) as PackedScene).instantiate() as Node3D
	add_child(village)
	await _wait_physics(2)
	return village


# The Events autoload, found by name: the file must load before step 15
# adds it.
func _events() -> Node:
	return get_tree().root.get_node("Events")


func _wait_physics(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


func _close(node: Node) -> void:
	if is_instance_valid(node):
		if get_tree().current_scene == node:
			get_tree().current_scene = null
		node.free()


# Step 23: villagers tell the guards -----------------------------------------

## The Report branch: each node, its script under scripts/, and its settings.
const REPORT_NODES: Dictionary[String, Array] = {
	"Brain/Report": ["bt/bt_sequence.gd", {}],
	"Brain/Report/SeesStranger": ["villager_brain/sees_stranger.gd", {}],
	"Brain/Report/TellGuard": ["villager_brain/tell_guard.gd", {"reach": 2.0}],
}
## Where a villager stands in the tests: before the manor gate.
const BEFORE_GATE := Vector3(0, 0, -9)
## Just inside the gate, in the manor grounds.
const IN_GROUNDS := Vector3(0, 0, -15)


func test_s23_the_report_branch() -> Variant:
	var villager := (load(VILLAGER_SCENE) as PackedScene).instantiate()
	var err := _check_nodes(villager, REPORT_NODES)
	if err == "":
		var order: Array[String] = []
		for child in villager.get_node("Brain").get_children():
			order.append(child.name)
		if order != ["Flee", "Report", "FollowSchedule", "Wander"]:
			err = "the Brain's branches go Flee, Report, FollowSchedule, Wander, not %s" % [order]
	if err == "":
		var ray := villager.get_node_or_null("Ray") as RayCast3D
		var call_sound := villager.get_node_or_null("Call") as AudioStreamPlayer3D
		if villager.get(&"run_speed") != 3.5 or villager.get(&"sight") != 10.0:
			err = "a villager runs at 3.5 m/s and notices people 10 m away: run_speed and sight"
		elif ray == null or ray.enabled or absf(ray.position.y - 1.4) > 0.01:
			err = "the villager needs a RayCast3D called Ray at eye height (Y 1.4), not Enabled"
		elif call_sound == null or call_sound.stream == null or call_sound.stream.resource_path != "res://assets/audio/sfx_report.wav" or call_sound.bus != &"SFX":
			err = "the villager needs an AudioStreamPlayer3D called Call playing sfx_report.wav on the SFX bus"
		elif not _events().has_signal(&"stranger_reported"):
			err = "the event bus needs a signal stranger_reported(at: Vector3, guard: Node3D)"
	villager.free()
	return err


# The manor grounds are an Area3D in the group restricted that notices only
# the messenger: inside the wall and the hedges, and not before the gate.
func test_s23_the_manor_grounds() -> Variant:
	var world := await _open_world()
	var areas := get_tree().get_nodes_in_group(&"restricted")
	var err := ""
	if areas.size() != 1 or not areas[0] is Area3D:
		err = "the map needs one Area3D in the group restricted, ManorGrounds"
	else:
		var area := areas[0] as Area3D
		if area.collision_layer != 0 or area.collision_mask != 2:
			err = "ManorGrounds is on no layer and its mask is layer 2 only (the messenger)"
		var messenger := (load(MESSENGER_SCENE) as PackedScene).instantiate() as Node3D
		world.add_child(messenger)
		var cases := {IN_GROUNDS: true, Vector3(-8, 0, -16): true, Vector3(8, 0, -21): true,
				Vector3(0, 0, -12): false, Vector3(12.8, 0, -18.25): false, Vector3(0, 0, -2): false}
		for at: Vector3 in cases:
			if err != "":
				break
			messenger.global_position = at
			await _wait_physics(3)
			if area.overlaps_body(messenger) != cases[at]:
				err = "the messenger at %s is %s the manor grounds" % [at, "inside" if cases[at] else "outside"]
	_close(world)
	return err


# A villager sees a stranger in the grounds: near enough, with no wall
# between. Not one before the gate, nor one the wall hides, nor one further
# than their sight, nor one being caught; and not from indoors.
func test_s23_sees_a_stranger() -> Variant:
	var success: int = (load(BT_NODE) as GDScript).get_script_constant_map()["Status"]["SUCCESS"]
	var world := await _open_world()
	_place(world, &"Gate", BEFORE_GATE)
	var villager := _villager_with([[0.0, &"Gate", "work"]])
	world.add_child(villager)
	var messenger := (load(MESSENGER_SCENE) as PackedScene).instantiate() as Node3D
	world.add_child(messenger)
	var leaf := villager.get_node("Brain/Report/SeesStranger")
	var err := ""
	# Where the messenger stands, the villager's sight, and whether they see
	# a stranger.
	var cases := [
		[IN_GROUNDS, 10.0, true, "someone 6 m away inside the gate"],
		[Vector3(-5, 0, -15), 10.0, false, "someone behind the manor wall"],
		[Vector3(0, 0, -12), 10.0, false, "someone before the gate, outside the grounds"],
		[IN_GROUNDS, 5.0, false, "someone 6 m away with a sight of 5 m"],
	]
	for case: Array in cases:
		messenger.global_position = case[0]
		villager.set(&"sight", case[1])
		await _wait_physics(3)
		var seen: bool = leaf.call(&"tick", 0.1) == success
		if seen != case[2]:
			err = "a villager before the gate should %s %s" % ["see" if case[2] else "not see", case[3]]
			break
	if err == "":
		villager.set(&"sight", 10.0)
		messenger.global_position = IN_GROUNDS
		await _wait_physics(3)
		leaf.call(&"tick", 0.1)
		var at: Vector3 = villager.get(&"stranger_at")
		if _flat(at).distance_to(_flat(IN_GROUNDS)) > 0.1:
			err = "SeesStranger keeps where the stranger stood in the villager's stranger_at, not %s" % at
		messenger.call(&"hold", true)
		if err == "" and leaf.call(&"tick", 0.1) == success:
			err = "a messenger held for a catch is no news: SeesStranger skips them"
		messenger.call(&"hold", false)
		villager.set(&"inside", true)
		if err == "" and leaf.call(&"tick", 0.1) == success:
			err = "indoors, a villager sees no one"
	_close(world)
	return err


# Seeing a stranger in the grounds, the villager runs to the guard with "!"
# over their head, calls out, and tells them on the bus. The guard goes
# Suspicious and walks all the way to the place, 14 m off; the villager goes
# back to work.
func test_s23_telling_the_guard() -> Variant:
	var world := await _open_world()
	# By day: from step 24 the manor gate stands open only then.
	world.call(&"show_hour", 10.0)
	_place(world, &"Gate", BEFORE_GATE)
	var villager := _villager_with([[0.0, &"Gate", "work"]])
	world.add_child(villager)
	var guard := (load(GUARD_SCENE) as PackedScene).instantiate() as Node3D
	guard.position = Vector3(-8, 0, -4)
	world.add_child(guard)
	guard.call(&"face", Vector3.BACK)
	await _wait_physics(10)
	var messenger := (load(MESSENGER_SCENE) as PackedScene).instantiate() as Node3D
	world.add_child(messenger)
	messenger.global_position = IN_GROUNDS
	var told: Array = []
	var told_from: Array = []
	var calling: Array = []
	var record := func(at: Vector3, to: Node3D) -> void:
		told.append([at, to])
		told_from.append(villager.global_position)
		calling.append((villager.get_node("Call") as AudioStreamPlayer3D).playing)
		messenger.global_position = HIDDEN
	_events().connect(&"stranger_reported", record)
	var doll := villager.get_node("Doll")
	var emote := villager.get_node("Emote") as AnimatedSprite3D
	var ran := false
	var alert := false
	for frame in 300:
		await get_tree().physics_frame
		ran = ran or doll.get(&"action") == "run"
		alert = alert or (emote.visible and emote.animation == &"alert" and doll.get(&"action") == "run")
		if not told.is_empty():
			break
	var err := ""
	if not ran or not alert:
		err = "seeing someone in the grounds, the villager runs (run) to the guard with \"!\" over their head"
	elif told.size() != 1 or told[0][1] != guard:
		err = "reaching the guard, the villager emits Events.stranger_reported once, naming the guard"
	elif _flat(told[0][0]).distance_to(_flat(IN_GROUNDS)) > 0.1:
		err = "the report says where the villager saw the stranger, %s, not %s" % [IN_GROUNDS, told[0][0]]
	elif _flat(told_from[0]).distance_to(_flat(guard.global_position)) > 2.3:
		err = "the villager tells the guard from within 2 m (TellGuard's reach)"
	elif not calling[0]:
		err = "telling the guard, the villager calls out: Call plays"
	if err == "":
		var machine := guard.get_node("Machine")
		await _wait_physics(2)
		if (machine.get(&"state") as Node).name != &"Suspicious":
			err = "told of a stranger, the guard goes Suspicious"
		else:
			var nearest := INF
			for frame in 1200:
				await get_tree().physics_frame
				nearest = minf(nearest, _flat(guard.global_position).distance_to(_flat(IN_GROUNDS)))
				if nearest < 1.0:
					break
			if nearest > 1.0:
				err = "a guard told of a place walks all the way there, the meter holding; they got within %.1f m" % nearest
	if err == "":
		var back := false
		for frame in 600:
			await get_tree().physics_frame
			if doll.get(&"action") == "work" and not (emote.visible and emote.animation == &"alert"):
				back = true
				break
		if not back or _flat(villager.global_position).distance_to(_flat(BEFORE_GATE)) > 0.6:
			err = "once they have told the guard, the villager goes back to their place and works"
	_events().disconnect(&"stranger_reported", record)
	_close(world)
	return err


# Only news is told, and only to the guard it is for: with every guard
# busy already the villager keeps working, and a report naming one guard
# leaves another be.
func test_s23_only_news() -> Variant:
	var world := await _open_world()
	_place(world, &"Gate", BEFORE_GATE)
	var villager := _villager_with([[0.0, &"Gate", "work"]])
	world.add_child(villager)
	var busy := (load(GUARD_SCENE) as PackedScene).instantiate() as Node3D
	busy.position = Vector3(-8, 0, -4)
	world.add_child(busy)
	var other := (load(GUARD_SCENE) as PackedScene).instantiate() as Node3D
	other.position = Vector3(8, 0, 4)
	world.add_child(other)
	busy.call(&"face", Vector3.BACK)
	other.call(&"face", Vector3.BACK)
	await _wait_physics(10)
	var told := [0]
	var count := func(_at: Vector3, _to: Node3D) -> void: told[0] += 1
	_events().connect(&"stranger_reported", count)
	var err := ""
	# Each guard is chasing someone else: no one to tell.
	busy.set(&"alarmed", true)
	other.set(&"alarmed", true)
	var messenger := (load(MESSENGER_SCENE) as PackedScene).instantiate() as Node3D
	world.add_child(messenger)
	messenger.global_position = IN_GROUNDS
	await _wait_physics(60)
	var doll := villager.get_node("Doll")
	if told[0] != 0 or doll.get(&"action") != "work":
		err = "with every guard knowing already, the villager tells no one and keeps working"
	_events().disconnect(&"stranger_reported", count)
	if err == "":
		messenger.global_position = HIDDEN
		busy.set(&"alarmed", false)
		other.set(&"alarmed", false)
		await _wait_physics(2)
		_events().emit_signal(&"stranger_reported", IN_GROUNDS, busy)
		await _wait_physics(2)
		var state := (other.get_node("Machine").get(&"state") as Node).name
		if state != &"Patrol" or other.get(&"suspicion") > 0.0:
			err = "a report names the guard told: another guard pays it no heed"
		elif (busy.get_node("Machine").get(&"state") as Node).name != &"Suspicious":
			err = "the guard named in a report goes Suspicious"
	_close(world)
	return err


# Step 24: three letters -------------------------------------------------------

## Who the letters are for, and where each one is at 10:00 and at 15:00 as
## the HUD says it: [person, at 10:00, at 15:00].
const LETTER_ROWS: Array[Array] = [
	["baker", "Baker: market", "Baker: home"],
	["miller", "Miller: mill", "Miller: mill"],
	["housekeeper", "Housekeeper: well", "Housekeeper: market"],
]
## Just behind three people at work at 10:00, within the messenger's reach:
## the fruit seller (no letter), the baker and the miller.
const BEHIND_FRUIT_SELLER := Vector3(5, 0, -8.4)
const BEHIND_BAKER := Vector3(-5, 0, -8.4)
const BEHIND_MILLER := Vector3(26, 0, -3.3)
const LETTER_ICON := Rect2(48, 0, 16, 16)
const LETTER_DONE_ICON := Rect2(64, 0, 16, 16)


# The letters go to three people, not to a door.
func test_s24_three_letters() -> Variant:
	var recipients: Array = get_tree().root.get_node("Game").get(&"RECIPIENTS")
	var village := await _open_village()
	var err := ""
	if recipients != ["baker", "miller", "housekeeper"]:
		err = "Game.RECIPIENTS should be [\"baker\", \"miller\", \"housekeeper\"], not %s" % [recipients]
	elif village.get_node_or_null("BakerDoor") != null or not get_tree().get_nodes_in_group(&"recipients").is_empty():
		err = "delete BakerDoor: the letters go to the villagers now"
	_close(village)
	return err


# A row on the HUD for each letter: its label's text, and whether its icon
# shows the letter in the satchel or delivered.
func _letter_row(village: Node, person: String) -> Array:
	var row := village.get_node_or_null("Hud/Letters/List/" + person)
	if row == null:
		return ["", false, false]
	var labels := row.find_children("*", "Label", false, false)
	var icons := row.find_children("*", "TextureRect", false, false)
	if labels.is_empty() or icons.is_empty():
		return ["", false, false]
	return [(labels[0] as Label).text, _shows_icon(icons[0], LETTER_ICON), _shows_icon(icons[0], LETTER_DONE_ICON)]


# Under the satchel, a row for each letter says where its recipient is now,
# from their schedule; it moves on with the hour and turns to delivered.
func test_s24_letters_on_the_hud() -> Variant:
	var game := get_tree().root.get_node("Game")
	game.call(&"set_hour", 10.0)
	var village := await _open_village()
	var panel := village.get_node_or_null("Hud/Letters") as Control
	var list := village.get_node_or_null("Hud/Letters/List") as VBoxContainer
	var err := ""
	if panel == null or list == null:
		err = "the HUD needs Letters, a PanelContainer, holding List, a VBoxContainer"
	else:
		var status := (village.get_node("Hud/Status") as Control).get_global_rect()
		var rect := panel.get_global_rect()
		if rect.position.y < status.end.y or rect.end.x < 300.0 or rect.end.x > 320.0:
			err = "Letters sits at the top right, under Status, not at %s" % rect
		elif list.get_children().map(func(row: Node) -> String: return String(row.name)) \
				!= LETTER_ROWS.map(func(row: Array) -> String: return row[0]):
			err = "List should hold a row for each letter, named baker, miller and housekeeper"
	for row: Array in LETTER_ROWS:
		var shown := _letter_row(village, row[0])
		if err == "" and (shown[0] != row[1] or not shown[1]):
			err = "at 10:00 a row with the letter icon should say %s, not \"%s\"" % [row[1], shown[0]]
	if err == "":
		# The hour strikes 15: people move on.
		game.call(&"pass_time", 5.0 * float(game.get(&"HOUR_SECONDS")))
		for row: Array in LETTER_ROWS:
			var shown := _letter_row(village, row[0])
			if err == "" and shown[0] != row[2]:
				err = "at 15:00 the row should say %s, not \"%s\"" % [row[2], shown[0]]
	if err == "":
		_events().emit_signal(&"letter_delivered", "miller")
		var shown := _letter_row(village, "miller")
		var sound := village.get_node_or_null("DeliverSound") as AudioStreamPlayer
		if shown[0] != "Miller: delivered" or not shown[2]:
			err = "the miller's letter delivered, the row says Miller: delivered with the delivered icon"
		elif sound == null or sound.stream == null or sound.stream.resource_path != "res://assets/audio/sfx_deliver.wav" \
				or sound.bus != &"SFX" or not sound.playing:
			err = "a letter delivered plays DeliverSound: sfx_deliver.wav on the SFX bus"
		elif not _shows_icon(village.get_node("Hud/Status/Row/Letter"), LETTER_ICON) or get_tree().paused:
			err = "with letters left, the satchel still shows a letter and the run goes on"
	_close(village)
	return err


# Deliver is offered only beside someone with a letter in the satchel, out of
# doors, and only once each.
func test_s24_deliver_to_the_person() -> Variant:
	var game := get_tree().root.get_node("Game")
	game.call(&"set_hour", 10.0)
	var village := await _open_village()
	var messenger := village.get_node("Messenger") as Node3D
	var prompt := village.get_node("Hud/Prompt/Deliver") as Control
	var err := ""
	messenger.global_position = BEHIND_FRUIT_SELLER
	await _wait_physics(3)
	if prompt.is_visible_in_tree():
		err = "the fruit seller has no letter: no Deliver prompt beside them"
	if err == "":
		messenger.global_position = BEHIND_BAKER
		await _wait_physics(3)
		if not prompt.is_visible_in_tree():
			err = "beside the baker at their stall, the HUD shows Deliver"
		else:
			await _press(&"interact")
			if game.call(&"letters") != ["baker"]:
				err = "interact beside the baker delivers the baker's letter; delivered %s" % [game.call(&"letters")]
			elif prompt.is_visible_in_tree():
				err = "the baker has their letter: no Deliver prompt beside them again"
			elif get_tree().paused:
				err = "one letter of three doesn't win"
	if err == "":
		messenger.global_position = BEHIND_MILLER
		await _wait_physics(3)
		await _press(&"interact")
		if game.call(&"letters") != ["baker", "miller"]:
			err = "interact beside the miller at the mill delivers the miller's letter"
	_close(village)
	if err == "":
		# A new run at 19:30, every letter in the satchel: the miller is at
		# home, out of reach through the door.
		get_tree().root.get_node("Saves").call(&"new_run", 1)
		game.call(&"set_hour", 19.5)
		village = await _open_village()
		messenger = village.get_node("Messenger") as Node3D
		prompt = village.get_node("Hud/Prompt/Deliver") as Control
		messenger.global_position = (village.get_node("Map/Places/MillerHome") as Node3D).global_position \
				+ Vector3(0.6, 0, 0.6)
		await _wait_physics(3)
		if prompt.is_visible_in_tree():
			err = "no letter goes through a door: the miller at home can't take one"
		_close(village)
	return err


# The third letter, to the housekeeper in the manor kitchen, wins.
func test_s24_the_third_letter_wins() -> Variant:
	var game := get_tree().root.get_node("Game")
	game.call(&"set_hour", 18.5)
	game.call(&"deliver", "baker")
	game.call(&"deliver", "miller")
	var village := await _open_village()
	var keeper := village.get_node("Villagers/Housekeeper") as Node3D
	var messenger := village.get_node("Messenger") as Node3D
	# Just behind her: she faces west.
	messenger.global_position = keeper.global_position + Vector3(1.2, 0, 0)
	await _wait_physics(3)
	await _press(&"interact")
	var err := ""
	var win := village.get_node("WinSound") as AudioStreamPlayer
	var chime := village.get_node("DeliverSound") as AudioStreamPlayer
	if game.call(&"letters").size() != 3:
		err = "at 18:30 the housekeeper is in the manor kitchen, and takes her letter there"
	elif not get_tree().paused or not win.playing or chime.playing:
		err = "the third letter wins: the game pauses and WinSound plays, with no DeliverSound"
	elif not _shows_icon(village.get_node("Hud/Status/Row/Letter"), LETTER_DONE_ICON):
		err = "every letter delivered, the satchel shows the delivered letter"
	else:
		var waited := 0.0
		var end_screen := village.get_node("EndScreen") as CanvasLayer
		while not end_screen.visible and waited < 3.0:
			await get_tree().create_timer(0.1).timeout
			waited += 0.1
		var heading := (village.get_node("EndScreen/Dim/Panel/Menu/Heading") as Label).text
		var message := (village.get_node("EndScreen/Dim/Panel/Menu/Message") as Label).text
		if heading != "Delivered" or message != "Every invitation is out, and the surprise is safe.":
			err = "the end screen says Delivered and \"Every invitation is out, and the surprise is safe.\""
	get_tree().paused = false
	_close(village)
	return err


# Someone waiting for a letter doesn't tell on the messenger who brings it;
# once it's delivered, they do.
func test_s24_recipients_dont_tell() -> Variant:
	var game := get_tree().root.get_node("Game")
	var world := await _open_world()
	world.call(&"show_hour", 10.0)
	_place(world, &"Gate", BEFORE_GATE)
	var villager := _villager_with([[0.0, &"Gate", "work"]])
	villager.set(&"person", "housekeeper")
	world.add_child(villager)
	var guard := (load(GUARD_SCENE) as PackedScene).instantiate() as Node3D
	guard.position = Vector3(-8, 0, -4)
	world.add_child(guard)
	guard.call(&"face", Vector3.BACK)
	await _wait_physics(10)
	var told := [0]
	var count := func(_at: Vector3, _to: Node3D) -> void: told[0] += 1
	_events().connect(&"stranger_reported", count)
	var messenger := (load(MESSENGER_SCENE) as PackedScene).instantiate() as Node3D
	world.add_child(messenger)
	messenger.global_position = IN_GROUNDS
	await _wait_physics(90)
	var err := ""
	if told[0] != 0 or villager.get_node("Doll").get(&"action") != "work":
		err = "the housekeeper, waiting for her letter, keeps working and tells no one"
	else:
		game.call(&"deliver", "housekeeper")
		for frame in 300:
			await get_tree().physics_frame
			if told[0] > 0:
				break
		if told[0] != 1:
			err = "with her letter delivered, the housekeeper tells the guard like anyone else"
	_events().disconnect(&"stranger_reported", count)
	_close(world)
	return err


# Where a gate leaf's far end is: shut, the leaves meet in the gateway; open,
# they lie back against the village side of the wall.
func _leaf_end(gate: Node3D, leaf: String) -> Vector3:
	return (gate.get_node(leaf) as Node3D).global_transform * Vector3(2.1, 1, 0)


# The manor gate: open by day, its piece of the navigation mesh on; shut at
# night, the piece off, so paths go round by the hedge, and the messenger
# can't pass.
func test_s24_the_gate() -> Variant:
	var world := await _open_world()
	var gate := world.get_node_or_null("ManorGate") as StaticBody3D
	var piece := world.get_node_or_null("GatePath") as NavigationRegion3D
	var messenger := (load(MESSENGER_SCENE) as PackedScene).instantiate() as CharacterBody3D
	world.add_child(messenger)
	messenger.global_position = Vector3(0, 0, -11.4)
	await _wait_physics(5)
	var through := Vector3(0, 0, -3)
	var err := ""
	if gate == null or gate.get_script() == null or (gate.get_script() as Script).resource_path != "res://scripts/gate.gd":
		err = "the Map needs ManorGate, a gate.tscn (a StaticBody3D with gate.gd)"
	elif not gate.global_position.is_equal_approx(Vector3(0, 0, -13)):
		err = "ManorGate stands in the gateway, at (0, 0, -13), not %s" % gate.global_position
	elif gate.collision_layer != 16 or gate.collision_mask != 0:
		err = "the gate is on layer 5 only (Layer 16), with no Mask: sight looks through its bars"
	elif messenger.collision_mask & 17 != 17:
		err = "the messenger's Mask needs layer 5 too, so the shut gate stops them"
	elif piece == null or piece.navigation_mesh == null or piece.navigation_mesh.get_polygon_count() == 0:
		err = "the Map needs GatePath, a NavigationRegion3D with a baked mesh through the gateway"
	elif piece.enabled or gate.get(&"path") != piece:
		err = "GatePath starts off (Enabled unticked), and the gate's Path is GatePath"
	if err == "":
		var shut_path := _length(await _path(world, BEFORE_GATE, IN_GROUNDS))
		if shut_path < 25.0:
			err = "with GatePath off, the way into the grounds goes round by the hedge gap (over 25 m), not %.1f m" % shut_path
		elif not messenger.test_move(messenger.global_transform, through):
			err = "the shut gate stops the messenger"
	if err == "":
		world.call(&"show_hour", 10.0)
		await _wait_physics(5)
		var open_path := _length(await _path(world, BEFORE_GATE, IN_GROUNDS))
		var west := _leaf_end(gate, "LeafWest")
		var east := _leaf_end(gate, "LeafEast")
		if not gate.get(&"is_open") or not piece.enabled or not (gate.get_node("Shape") as CollisionShape3D).disabled:
			err = "by day the gate is open: is_open, GatePath enabled, its Shape disabled"
		elif west.z < -11.5 or east.z < -11.5 or (gate.get_node("Creak") as AudioStreamPlayer3D).playing:
			err = "laid out by day, the leaves are open at once, back against the wall on the village side, without a creak"
		elif open_path > 9.0:
			err = "with the gate open, the way into the grounds goes through it (about 6 m), not %.1f m" % open_path
		elif messenger.test_move(messenger.global_transform, through):
			err = "the open gate lets the messenger through"
	if err == "":
		world.call(&"show_hour", 21.0)
		var creak := (gate.get_node("Creak") as AudioStreamPlayer3D).playing
		await _wait_physics(100)
		var west := _leaf_end(gate, "LeafWest")
		var east := _leaf_end(gate, "LeafEast")
		var shut_path := _length(await _path(world, BEFORE_GATE, IN_GROUNDS))
		if not creak or absf(west.z + 13.0) > 0.1 or absf(east.z + 13.0) > 0.1 or west.distance_to(east) > 0.5:
			err = "at night the leaves swing shut, creaking, and meet in the gateway"
		elif gate.get(&"is_open") or piece.enabled or shut_path < 25.0:
			err = "at night the gate is shut and GatePath off: the way goes round (%.1f m)" % shut_path
		elif not messenger.test_move(messenger.global_transform, through):
			err = "the gate shut again stops the messenger"
	_close(world)
	return err


# The bridge guard stands at the bridge's west end, watching the road from the
# market, and is one of the guards.
func test_s24_the_bridge_guard() -> Variant:
	var game := get_tree().root.get_node("Game")
	game.call(&"set_hour", 10.0)
	var village := await _open_village()
	var guard := village.get_node_or_null("BridgeGuard") as Node3D
	var route := village.get_node_or_null("BridgeRoute")
	var err := ""
	if guard == null or not guard.is_in_group(&"guards") or guard.get(&"route") != route:
		err = "the Village needs BridgeGuard, a guard.tscn whose Route is BridgeRoute"
	elif route.get_child_count() != 1:
		err = "BridgeRoute holds one RoutePoint, Post: the guard keeps their post"
	else:
		var post := route.get_child(0) as Node3D
		var facing := -post.global_basis.z
		if _flat(post.global_position).distance_to(Vector2(19, -2.2)) > 0.05 \
				or _flat(guard.global_position).distance_to(Vector2(19, -2.2)) > 0.3:
			err = "the guard and Post stand at (19, 0, -2.2), by the bridge"
		elif facing.dot(Vector3.LEFT) < 0.99 or not post.get(&"look_round"):
			err = "Post faces west, back along the road (rotation y 90), with Look Round on"
		elif guard.get_signal_connection_list(&"caught").is_empty():
			err = "the village hears the bridge guard's caught signal, as every guard's"
	if err == "":
		var messenger := village.get_node("Messenger") as Node3D
		messenger.global_position = Vector3(13.5, 0, -2.2)
		var noticed := false
		for frame in 60:
			await get_tree().physics_frame
			if guard.get(&"suspicion") > 0.0:
				noticed = true
				break
		if not noticed:
			err = "the bridge guard sees someone coming up the road 5.5 m away"
	_close(village)
	return err


# Done when, part 2, saving: save at 19:30 with one catch and one letter, and
# a later save over it; with the main file broken, the .bak loads, and a
# fresh village shows the clock, the catch, the letter and everyone where
# their schedule puts them.
func test_s24_done_when_saving() -> Variant:
	var game := get_tree().root.get_node("Game")
	var saves := get_tree().root.get_node("Saves")
	saves.call(&"new_run", 1)
	game.call(&"set_hour", 19.5)
	game.call(&"add_catch")
	game.call(&"deliver", "baker")
	saves.call(&"save_run")
	var path := ProjectSettings.globalize_path("user://test_saves/slot_1.json")
	var saved: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	game.call(&"set_hour", 21.0)
	saves.call(&"save_run")
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string("{ broken")
	file.close()
	saves.call(&"new_run", 2)
	var loaded: bool = saves.call(&"load_run", 1)
	var village := await _open_village()
	var err := ""
	if saved is not Dictionary or saved.get("version") != 1.0:
		err = "slot_1.json holds \"version\": 1"
	elif not loaded:
		err = "with slot_1.json broken, the .bak loads"
	elif (village.get_node("Hud/Clock/Row/Time") as Label).text != "19:30":
		err = "the clock reads 19:30 after loading, not %s" % (village.get_node("Hud/Clock/Row/Time") as Label).text
	elif (village.get_node("Hud/Status/Row/Catches") as Label).text != "1":
		err = "the HUD shows one catch after loading"
	elif game.call(&"letters") != ["baker"] or _letter_row(village, "baker")[0] != "Baker: delivered" \
			or _letter_row(village, "miller")[0] != "Miller: home":
		err = "after loading the baker's letter is delivered and the miller's row says home"
	else:
		err = _check_layout(village, 19.5)
	_close(village)
	return err


# Step 25: see what the AI thinks --------------------------------------------

## The AI view's layer: drawn at half the HUD's scale.
const AI_VIEW_SCALE := Vector2(0.5, 0.5)


# show_ai on F3 and the controller's Back button, last in Options > Controls.
func test_s25_the_show_ai_action() -> Variant:
	if not InputMap.has_action(&"show_ai"):
		return "add a show_ai action to the Input Map"
	var keys: Array[int] = []
	var buttons: Array[int] = []
	for event in InputMap.action_get_events(&"show_ai"):
		if event is InputEventKey:
			keys.append((event as InputEventKey).physical_keycode)
		elif event is InputEventJoypadButton:
			buttons.append((event as InputEventJoypadButton).button_index)
	if keys != [KEY_F3] or buttons != [JOY_BUTTON_BACK]:
		return "show_ai needs F3 (Physical) and the Back button, Joypad Button 4"
	var listed: Dictionary = get_tree().root.get_node("Settings").get(&"REMAPPABLE")
	if listed.keys().back() != &"show_ai" or listed[&"show_ai"] != "Show the AI":
		return "Settings.REMAPPABLE ends with show_ai, named \"Show the AI\""
	return ""


# Each Selector and Sequence keeps the child that decided its last tick, and
# chosen_names() reads the branch from the top down to the leaf that acted.
func test_s25_the_tree_says_what_it_chose() -> Variant:
	var status: Dictionary = (load(BT_NODE) as GDScript).get_script_constant_map()["Status"]
	var ok: int = status["SUCCESS"]
	var fail: int = status["FAILURE"]
	var running: int = status["RUNNING"]
	var leaf := GDScript.new()
	leaf.source_code = TEST_LEAF
	leaf.reload()
	var err := ""
	var selector := _bt(BT_SELECTOR, leaf, [[fail], [running], [ok]])
	selector.name = "Top"
	var kids := selector.get_children()
	kids[1].name = "Busy"
	selector.call(&"tick", 0.1)
	if selector.get(&"chosen") != kids[1] or kids[1].get(&"chosen") != null:
		err = "a Selector keeps the child that didn't fail as chosen; a leaf chooses nothing"
	elif selector.call(&"chosen_names") != PackedStringArray(["Top", "Busy"]):
		err = "chosen_names() gives the names down the chosen branch: [Top, Busy], not %s" % [selector.call(&"chosen_names")]
	_close(selector)
	if err == "":
		# Running at first, then every child fails.
		selector = _bt(BT_SELECTOR, leaf, [[running, fail], [fail]])
		selector.call(&"tick", 0.1)
		selector.call(&"tick", 0.1)
		if selector.get(&"chosen") != null:
			err = "a Selector whose children all fail has chosen nothing"
		_close(selector)
	if err == "":
		var sequence := _bt(BT_SEQUENCE, leaf, [[ok], [running], [ok]])
		sequence.call(&"tick", 0.1)
		if sequence.get(&"chosen") != sequence.get_child(1):
			err = "a Sequence keeps the child it stopped at as chosen: the one RUNNING"
		_close(sequence)
	if err == "":
		var sequence := _bt(BT_SEQUENCE, leaf, [[ok], [fail], [ok]])
		sequence.call(&"tick", 0.1)
		if sequence.get(&"chosen") != sequence.get_child(1):
			err = "a Sequence that fails keeps the child that failed as chosen"
		_close(sequence)
	return err


# What a guard and a villager say they are thinking.
func test_s25_thinking() -> Variant:
	var world := await _open_world()
	_place(world, &"Spot", Vector3(-6, 0, 6))
	var worker := _villager_with([[0.0, &"Spot", "work"]])
	world.add_child(worker)
	var wanderer := _villager_with([[0.0, &"Spot", "wander"]])
	wanderer.position = Vector3(-6, 0, 6)
	world.add_child(wanderer)
	var guard := (load(GUARD_SCENE) as PackedScene).instantiate() as Node3D
	guard.position = Vector3(8, 0, 4)
	world.add_child(guard)
	await _wait_physics(10)
	var err := ""
	if worker.call(&"thinking") != "FollowSchedule\nDoActivity":
		err = "at work, a villager thinks FollowSchedule over DoActivity, not %s" % [worker.call(&"thinking")]
	elif wanderer.call(&"thinking") != "Wander":
		err = "wandering, a villager thinks Wander, not %s" % [wanderer.call(&"thinking")]
	elif guard.call(&"thinking") != "Patrol":
		err = "a guard with nothing to go on thinks Patrol, not %s" % [guard.call(&"thinking")]
	else:
		guard.set(&"suspicion", 0.4)
		await _wait_physics(1)
		var thought: String = guard.call(&"thinking")
		var percent := int(guard.get(&"suspicion") * 100.0 + 0.5)
		if thought != "Suspicious %d%%" % percent:
			err = "a guard filling their meter thinks \"Suspicious %d%%\", not %s" % [percent, thought]
	_close(world)
	return err


# show_ai shows a label over everyone out of doors saying what they think,
# their paths and the navigation server's drawing, and hides them again.
func test_s25_the_ai_view() -> Variant:
	var game := get_tree().root.get_node("Game")
	# Some people are at home at 19:30, with no label.
	game.call(&"set_hour", 19.5)
	# As when the game starts with Debug > Visible Navigation ticked.
	NavigationServer3D.set_debug_enabled(true)
	var village := await _open_village()
	var view := village.get_node_or_null("AiView") as CanvasLayer
	var err := ""
	if view == null or view.get_node_or_null("Labels") == null:
		err = "the Village needs AiView, a CanvasLayer with ai_view.gd, holding Labels, a Control"
	elif view.visible or view.scale != AI_VIEW_SCALE:
		err = "AiView starts hidden, with Scale (0.5, 0.5)"
	elif NavigationServer3D.get_debug_enabled():
		err = "the village turns the navigation debug drawing off until the AI view is on"
	if err == "":
		await _press(&"show_ai")
		await _wait_physics(2)
		var people: Array[Node3D] = []
		for node in get_tree().get_nodes_in_group(&"guards") + get_tree().get_nodes_in_group(&"villagers"):
			people.append(node as Node3D)
		var want: Array[String] = []
		for person in people:
			if person.is_visible_in_tree():
				want.append(person.call(&"thinking"))
		var shown: Array[String] = []
		for label: Label in view.get_node("Labels").get_children():
			if label.visible:
				shown.append(label.text)
		want.sort()
		shown.sort()
		var paths := people.all(func(person: Node3D) -> bool:
			return (person.get_node("Agent") as NavigationAgent3D).debug_enabled)
		if not view.visible or not NavigationServer3D.get_debug_enabled() or not paths:
			err = "show_ai shows AiView, turns on NavigationServer3D's debug drawing and each agent's debug_enabled"
		elif shown != want:
			err = "AiView shows a label for each person out of doors with their thinking(): %s, not %s" % [want, shown]
		else:
			err = _check_label_over(village, view)
	if err == "":
		await _press(&"show_ai")
		var paths := get_tree().get_nodes_in_group(&"guards").any(func(person: Node) -> bool:
			return (person.get_node("Agent") as NavigationAgent3D).debug_enabled)
		if view.visible or NavigationServer3D.get_debug_enabled() or paths:
			err = "show_ai again hides AiView and turns the debug drawing and the paths off"
		else:
			await _press(&"show_ai")
	_close(village)
	if err == "" and NavigationServer3D.get_debug_enabled():
		err = "leaving the village turns the navigation debug drawing off"
	NavigationServer3D.set_debug_enabled(false)
	return err


# The market guard's label: centred over their head, 4 m up, its bottom
# there.
func _check_label_over(village: Node, view: CanvasLayer) -> String:
	var camera := village.get_viewport().get_camera_3d()
	var guard := village.get_node("Guard") as Node3D
	var head := camera.unproject_position(guard.global_position + Vector3.UP * 2.65) / AI_VIEW_SCALE
	for label: Label in view.get_node("Labels").get_children():
		var middle := label.position + Vector2(label.size.x / 2.0, label.size.y)
		if label.visible and label.text == guard.call(&"thinking") and middle.distance_to(head) <= 1.0:
			return ""
	return "the guard's label sits centred over their head, its bottom 2.65 m above their feet, at %s on the layer" % head


# An autoload's file, such as res://shell/saves.gd, or "" if there is no
# such autoload. The Autoload list stores a script it adds as uid://, so a
# uid is turned back into its path.
func _autoload_path(autoload: String) -> String:
	var setting := str(ProjectSettings.get_setting("autoload/" + autoload, "")).trim_prefix("*")
	if setting.begins_with("uid://"):
		var id := ResourceUID.text_to_id(setting)
		if ResourceUID.has_id(id):
			return ResourceUID.get_id_path(id)
	return setting
