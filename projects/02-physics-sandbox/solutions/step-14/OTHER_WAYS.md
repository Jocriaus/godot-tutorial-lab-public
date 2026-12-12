# Step 14: Joints: level 4: other ways

Other ways to build what step 14 of [02 Physics Sandbox](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a HingeJoint3D and a PinJoint3D placed in the editor, each with Node A a StaticBody3D
and Node B the moving body.

Other ways:
- ★ **Join a body to the world.** Leave one node slot empty. Measured on both engines: a body held by
  a PinJoint3D with only `node_b` set, or only `node_a`, stayed put. On Jolt,
  see also the `physics/jolt_physics_3d/joints/world_node` setting (not tested here). Trade-off: with no
  hedge as Node A, Exclude Nodes From Collision no longer covers the hedge, so the gate may rub it.
  (API checked, run)
- ★ **Joints in code.** Build the hinge, then set the node paths after `add_child`, relative to the
  joint. The limits are radians in code although the Inspector shows degrees. This exact setup opened
  to about 95° away from the cart and blocked the swing toward it, on both engines.
  (API checked, run)

```gdscript
func add_hinge(a: PhysicsBody3D, b: PhysicsBody3D, at: Vector3) -> HingeJoint3D:
	var joint := HingeJoint3D.new()
	joint.position = at
	joint.rotation_degrees = Vector3(-90, 0, 0)
	add_child(joint)
	joint.node_a = joint.get_path_to(a)
	joint.node_b = joint.get_path_to(b)
	joint.set_flag(HingeJoint3D.FLAG_USE_LIMIT, true)
	joint.set_param(HingeJoint3D.PARAM_LIMIT_LOWER, 0.0)
	joint.set_param(HingeJoint3D.PARAM_LIMIT_UPPER, deg_to_rad(100.0))
	return joint
```

- **A gate that closes itself.** Turn on the hinge motor (`FLAG_ENABLE_MOTOR`,
  `PARAM_MOTOR_TARGET_VELOCITY` in rad/s, a small `PARAM_MOTOR_MAX_IMPULSE`) so a ball can overpower
  it. Measured warning: the same motor settings turned the body −1 rad/s about Y on Jolt and +1 on
  GodotPhysics3D, so check the sign after switching engines. The self-closing gate itself was not
  run. (API checked)
- **ConeTwistJoint3D for the log.** `swing_span` limits how far the log swings, so a hard hit can't
  loop it over the beam. Trade-off: more settings than a pin. (API checked)
- **Generic6DOFJoint3D.** One joint with per-axis limits and springs (`angular_limit_y/*`,
  `angular_spring_y/*`) can be a hinge, a slider or a sprung gate. Trade-off: dozens of properties,
  and springs were not checked on either engine here. (API checked)
