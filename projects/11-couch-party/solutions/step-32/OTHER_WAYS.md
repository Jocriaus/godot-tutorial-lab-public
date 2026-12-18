# Step 32: Tower Hop: other ways

This page lists other ways to build what step 32 of [11 Couch Party](../../README.md) builds, in code or with Godot's own features. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Each item is marked to show how it was checked:
- **(API checked):** every engine name in the snippet exists in Godot 4.7.2, and the snippet parses.
- **(run):** what it does was also measured in a small test script (a probe).
- **(not run):** an editor action, a command line or a sketch.

**The lesson's way:**
- **The guest:** a scene inherited from the guest's, its script extending `Guest`: gravity of 900 px/s², a jump of 268 px/s up, which rises about 43 px, and the planks' layer off in its mask for 0.25 s to drop through.
- **The planks:** one-way collision polygons on a second physics layer of the TileSet. Tiles can only be one-way upwards.
- **The gates:** StaticBody2D shapes with One Way Collision and a sideways direction, 4.7's new property.
- **The bell:** rung by the first guest to land on the platform, from the guest's `landed` signal.
- **The CPUs:** look for the nearest spot to jump from each time they land, straight up or across a gap, and wait a moment before each jump, the first too, drawn from their own generator: 0.4 to 0.7 s at Normal, 0.75 to 1.15 s at Easy.

## Gravity and the jump

- ★ **The project's gravity.** `get_gravity()` gives the gravity where the body stands: the project's default, 980 px/s², or an Area2D's that overrides it. One Area2D over the platform with less gravity, and jumps up there float. On a Tower Hop guest it gave (0, 980), so the jump speed would need working out again for a level's height. (run)

  ```gdscript
  velocity += get_gravity() * delta
  ```

- **The jump from its height.** Work out the speed from the height you want, so changing one number keeps the jump a level high: v = √(2gh). For 40 px at 900 px/s² it gives 268.3, the lesson's 268; moving in steps of 1/60 s adds about 3 px to the rise. (run)

  ```gdscript
  const JUMP_HEIGHT := 40.0
  var jump_speed := sqrt(2.0 * GRAVITY * JUMP_HEIGHT)
  ```

- **A jump you can cut short.** Let go of Action while rising and the guest stops rising: tall jumps by holding, short hops by tapping. (API checked)

  ```gdscript
  if velocity.y < 0.0 and not input.is_action_pressed(&"action"):
  	velocity.y = maxf(velocity.y, -JUMP_SPEED * 0.4)
  ```

- **Coyote time and a jump buffer.** Let a jump count for 0.1 s after walking off a plank, and remember a press made 0.1 s before landing. Both make a platformer feel fairer; Tower Hop's planks are short, so walking off happens often. (not run)

## One-way planks

- **One-way bodies, not tiles.** A StaticBody2D per plank with a CollisionShape2D and One Way Collision on. More nodes, but each plank can move (an AnimatableBody2D) or have its own direction. (API checked)
- **Dropping through by moving down.** Instead of turning the planks off in the mask, move the guest down 2 px past the plank's One Way Collision Margin, 1 px by default; it is then below the top and the one-way rule lets it fall. It depends on the margin, so the lesson's mask is easier to reason about. (API checked)
- **Solid planks with gaps.** Planks you can't jump up through make the gaps the way up, the zigzag of old platform games. The guests would bump their heads, and Down with Action would still drop through by the mask. (not run)

## The gates

- **An Area2D gate.** An Area2D sees a guest come in and sets its `velocity.x` to 0 if it walks the wrong way. More code than a one-way shape, but it could let guests through only while a switch is on. (not run)
- **A one-way CollisionPolygon2D.** CollisionPolygon2D has the same One Way Collision and direction, for a gate drawn as a polygon. (API checked)

## The bell

- **An Area2D over the platform.** The first draft did this; a guest jumping up from level 2 put its head through the platform and rang the bell from below. An Area2D can still work if it is a thin strip at the platform's top and the ring also checks `is_on_floor()`. (run in the first draft)
- **The floor's collider.** After `move_and_slide()`, `get_last_slide_collision()` says what the guest stands on; a tile's custom data, such as a `bell` flag on the platform's tiles in the TileSet, would mark the platform with no level numbers at all. (API checked)

## The start

- **`Array.shuffle()`.** One line, but it draws from Godot's global generator: two shuffles in a probe gave two orders. `seed()` makes it repeat, but it seeds the generator the whole game shares, so anything else that draws from it changes the start. (run)
- **Turn by turn.** Move each seat one spot along each time Tower Hop is played: fair over four games, with no generator. (not run)

## The CPUs

- ★ **A jump graph.** Work out once, in `_ready()`, every jump that goes from one plank to another, as links in an `AStar2D`; a CPU then asks for the way from where it stands to the platform. Better for a tall level; Tower Hop's four levels are few enough to look at the next one only. (API checked)
- **Rubber-banding.** A CPU ahead of every person waits a little longer before each jump, and one behind waits less, so nobody is left far behind. Party games often do this, but players notice it, and a win by a hair feels less earned. (not run)
- **Copying a person.** Record a person's presses on a good climb and play them back with a little delay. It looks human, but only fits the exact spot it was recorded from. (not run)
