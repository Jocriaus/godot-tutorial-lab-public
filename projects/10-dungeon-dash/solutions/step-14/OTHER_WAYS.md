# Step 14: The hero's state machine: other ways

Other ways to build what step 14 of [10 Dungeon Dash](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a flat machine of six state nodes, each with its own script, a list of the states
it may go to, and a time limit for the states that end by themselves. The combo is one Attack
state that the machine restarts: enter() sees it came from itself and plays the next swing.
Each state times itself from its animation's length, which the doll adds up from the
SpriteFrames.

Other ways:
- ★ **Game 06's whole machine.** Copy game 06's `state_machine.gd` with its parent states (a
  Grounded parent holding Idle and Run, so the attack and dodge buttons are read once), its stack
  for push_state() and pop_state(), and its record for the F3 overlay. Trade-off: about three
  times the code for six states that don't need it yet; `take_actions()` in HeroState does the
  parent's work here. (not run)
- ★ **Three attack states.** Attack1, Attack2 and Attack3, each going to the next. Trade-off:
  three nodes and three scripts nearly alike, and the rules list grows; the restart keeps one
  state and counts. (not run)
- **End on the animation's signal.** Connect the doll's `animation_finished` to end Attack, Hurt
  and Down instead of counting down. Trade-off: the sprites play on the process frames and the
  machine on the physics frames, so the end can come a frame late or early, and a test at a fixed
  frame rate no longer lands on the same frame every run. (not run)
- **An AnimationTree state machine.** Godot's AnimationNodeStateMachine travels between
  animations with transitions and conditions. Trade-off: it plays animations on an
  AnimationPlayer, and the doll's layers are AnimatedSprite3Ds; the game's rules (cooldowns,
  hearts) still need code. (not run)
- **A cooldown counted in code.** Keep a float that physics_update counts down, in place of the
  Timer node. Trade-off: nothing counts it while the Dodge isn't current, so it would have to live
  on the hero; the Timer runs by itself. A probe showed the Timer, on Physics, ready again 0.5 s
  after the dodge ended. (run)
- **Buffer the presses.** Remember a press for a few frames before a state can take it, so an
  attack pressed just before a dodge ends still swings. Trade-off: one more timer per button; the
  combo already keeps a press made during a swing. (not run)
