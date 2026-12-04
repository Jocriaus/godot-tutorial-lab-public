# GDScript basics

GDScript is Godot's own programming language. This page covers what you need
for game 01: variables and types, functions, decisions and loops, and how a
script attaches to a node. Every later lesson builds on it.

The course always writes **typed** GDScript: each variable says what kind of
value it holds. Godot then catches mistakes before the game runs and gives
better autocomplete.

To try any example, attach a script to a node (right-click the node > **Attach
Script**), put the code in `_ready()`, and press F6. `print()` output appears in
the Output panel.

## A script belongs to a node

```gdscript
extends Node2D


func _ready() -> void:
	print("Hello from ", name)
```

- `extends Node2D` says this script adds behaviour to a `Node2D`.
- `_ready()` runs once, when the node enters the scene.
- `-> void` means the function returns nothing.
- Indentation matters: the body of a function is indented with one tab.

## Variables and types

```gdscript
var lives: int = 3             # whole numbers
var speed: float = 90.0        # decimal numbers
var player_name: String = "Courier"
var is_carrying: bool = false  # true or false
var direction: Vector2 = Vector2(1, 0)  # an x, y pair

var parcels := 8               # := infers the type (int) from the value
const MAX_PARCELS: int = 8     # a constant can't change while the game runs
```

Change a variable with `=`, `+=` or `-=`:

```gdscript
lives -= 1
speed += 10.0
```

## Functions

```gdscript
func add_parcel(count: int) -> int:
	parcels += count
	return parcels
```

A function names its inputs with their types and says what it returns. Call it
with `add_parcel(1)`.

## Decisions: if, elif, else

```gdscript
if parcels == 0:
	print("All delivered!")
elif parcels < 3:
	print("Almost done")
else:
	print("Keep going")
```

Comparisons: `==`, `!=`, `<`, `>`, `<=`, `>=`. Combine them with `and`, `or`,
and `not`.

## Loops

```gdscript
for i in 3:              # i is 0, 1, 2
	print(i)

var stops: Array[String] = ["Bakery", "School", "Library"]
for stop in stops:
	print("Deliver to ", stop)

while lives > 0:
	lives -= 1
```

## Choosing with match

```gdscript
match player_name:
	"Courier":
		print("Ready to deliver")
	_:
		print("Who are you?")
```

`_` matches anything that didn't match above it.

## Arrays and dictionaries

```gdscript
var scores: Array[int] = [10, 20, 30]
scores.append(40)
print(scores.size())    # 4

var mailboxes: Dictionary[String, int] = {"Bakery": 2, "School": 1}
mailboxes["Library"] = 3
print(mailboxes["Bakery"])    # 2
```

## Settings you can change in the Inspector

```gdscript
@export var speed: float = 90.0
```

`@export` shows the variable in the Inspector, so you can tune it without
editing code.

## Reaching other nodes

```gdscript
@onready var label: Label = $HUD/ParcelLabel
```

`$HUD/ParcelLabel` finds a child node by its path. `@onready` waits until the
node is ready before looking it up. Use paths only for your own children; to
talk to other scenes, use signals.

## Signals

A signal is a message a node sends without knowing who listens.

```gdscript
signal delivered(count: int)


func deliver() -> void:
	delivered.emit(parcels)
```

Another script listens with `courier.delivered.connect(_on_delivered)`.
Signals are covered fully in game 07.

## Naming your class

```gdscript
class_name Courier
extends CharacterBody2D
```

`class_name` lets other scripts use `Courier` as a type, for example
`var player: Courier`.

## When you see an error

Godot shows script errors in red at the bottom of the script editor, with a line
number. The most common ones for beginners:

| Error mentions | Usual cause |
| --- | --- |
| "Unexpected indent" or "Expected indented block" | Mixed tabs and spaces, or a missing tab after a `:` line |
| "Identifier not declared" | A typo in a variable name, or it was declared inside another function |
| "Cannot assign a value of type" | The value doesn't match the variable's type, for example `var lives: int = "three"` |
| "Node not found" | The `$Path` doesn't match the scene tree; check the spelling and nesting |

Next: game 01, Input Lab.
