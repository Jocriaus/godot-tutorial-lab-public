# Step 36: The achievements screen: other ways

Other ways to build what step 36 of [09 Random, Timers and Cooldowns](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: a panel with a ScrollContainer (Follow Focus) of Button rows built in code from
`Achievements.LIST`, focus neighbours linked in a loop through Back.

Other ways:
- ★ **A row scene.** `achievement_row.tscn`, a Button with the badge, title, words, bar and count laid
  out in the editor, and a `show_achievement()` method; the screen instances one per achievement.
  Trade-off: two more files; in return the layout is visible and most of `_add_row()` goes. (not run)
- **An ItemList.** One node with an icon and text per line, arrow keys and d-pad built in,
  `ensure_current_is_visible()` for scrolling. Trade-off: one line per item, no bar (write "3/20" in
  the text), and its own theme entries. (API checked)

  ```gdscript
  	var list := ItemList.new()
  	for achievement in Achievements.LIST:
  		var index := list.add_item(achievement.title, achievement.icon)
  		list.set_item_tooltip(index, achievement.description)
  ```
- **A plain Button with an icon** (the simplest row): `row.icon = achievement.icon`,
  `row.text = "%s  %d/%d" % [title, have, goal]`, `row.alignment = HORIZONTAL_ALIGNMENT_LEFT`. No
  nested containers; trade-off: one line, no bar, no second line of words. (API checked)
- **Scroll on focus by hand.** `row.focus_entered.connect(_scroll.ensure_control_visible.bind(row))`,
  when Follow Focus must stay off or another container does the scrolling. (API checked)
- **Keep the title's buttons out of reach.** `focus_behavior_recursive = FOCUS_BEHAVIOR_DISABLED` on
  the title's Menu while the screen is open: a guard in case a neighbour is left unlinked. Trade-off:
  it must be set back on close. (API checked)
- **A grid of badges with one line of words** (the console trophy look): a GridContainer of badge
  buttons and a label under it for the focused one. Trade-off: focus moves in two directions, and
  more to lay out.
