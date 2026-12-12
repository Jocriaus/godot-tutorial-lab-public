# Step 20: Villagers on schedules: other ways

Other ways to build what step 20 of [08 NPC AI](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: `ScheduleEntry` and `Schedule` Resources, typed into each villager's Inspector.
`entry_at()` scans entries in hour order. The villager acts on `Game.hour_changed` and finds places by
scanning the group `places`.

Other ways:
- ★ **A base person scene, inherited.** Instead of **Save Scene As** on `guard.tscn`, make
  `person.tscn` with what both share (Doll, Agent, Emote, Shadow). Then make `guard.tscn` and
  `villager.tscn` with **Scene > New Inherited Scene**. Step 21's avoidance is then set once, where the
  step has to do it in both scenes. Trade-off: a child scene can't delete a base node, so the base holds
  only what both need, and a change to the base reaches both. (not run)
- ★ **Every timetable in one file.** Eight villagers × four entries typed into the Inspector is slow and
  easy to get wrong; the step even has an error case for a shared Schedule. A text file with
  `person,hour,place,activity` rows puts the whole village on one page. Trade-off: no Inspector checks,
  so a typo shows only at run time. Godot imports a `.csv` as translations, so set its **Import As** to
  **Keep File (exported as is)** or name it `.txt`. (run: two villagers read from four rows, one
  villager's rows out of order)

```gdscript
## Reads person,hour,place,activity rows, the first line a header.
static func load_all(path: String) -> Dictionary[String, Schedule]:
	var out: Dictionary[String, Schedule] = {}
	var file := FileAccess.open(path, FileAccess.READ)
	file.get_csv_line()
	while not file.eof_reached():
		var row := file.get_csv_line()
		if row.size() < 4:
			continue
		var entry := ScheduleEntry.new()
		entry.hour = row[1].to_float()
		entry.place = StringName(row[2])
		entry.activity = row[3]
		if not out.has(row[0]):
			out[row[0]] = Schedule.new()
		out[row[0]].entries.append(entry)
	return out
```

- **Places that register themselves.** Give the markers a small `Place` script with a static Dictionary.
  `place_of()` becomes `Place.by_name.get(entry.place)`, with no scan. Every Place enters the tree before
  any villager's `_ready()`. Trade-off: one more script on 18 markers, and two places with the same name
  overwrite each other without a warning. (API checked)

```gdscript
class_name Place
extends Marker3D
## A place a schedule can name. Every Place knows all the others by name.

static var by_name: Dictionary[StringName, Place] = {}

func _enter_tree() -> void:
	by_name[name] = self

func _exit_tree() -> void:
	by_name.erase(name)
```

- **An `entry_at()` that doesn't need the order.** It picks the latest entry that has started, or else
  the day's last. Step 22's "drag them by their handles so the hours run 7, 14, 17, 22" is then not
  needed. Trade-off: it reads every entry each time (four here). (run: shuffled entries matched the
  ordered scan at all 96 quarter hours of a day)

```gdscript
func entry_at(hour: float) -> ScheduleEntry:
	var current: ScheduleEntry = null
	var last: ScheduleEntry = null
	for entry in entries:
		if entry.hour <= hour and (current == null or entry.hour > current.hour):
			current = entry
		if last == null or entry.hour > last.hour:
			last = entry
	return current if current != null else last
```

- **A day saved as a `.tres` file.** From the Schedule's menu in the Inspector, **Save As...**
  `baker_day.tres`. A day can then be opened alone and shared on purpose, such as two stall keepers with
  one day. Trade-off: shared means that editing one edits all, which is the step's own error case.
  (not run)
- **Needs instead of a timetable.** Hunger, work and company that rise over time choose where a
  villager goes, as in The Sims. Trade-off: the game needs people to be where the HUD says (step 24
  reads the timetable), and needs can't promise that. (not run)
