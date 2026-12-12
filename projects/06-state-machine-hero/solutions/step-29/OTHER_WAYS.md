# Step 29: Glyphs for each brand: other ways

Other ways to build what step 29 of [06 State Machine Hero](../../README.md) builds, in code or with Godot's own features, beside the way the lesson does it. ★ marks the ones most worth trying. Ideas that apply to many steps are in [the lesson's other ways](../OTHER_WAYS.md).

Marks: **(API checked)** every engine name in the snippet exists in Godot 4.7.2 and the snippet parses; **(run)** what it does was also measured in a small test script (a probe); **(not run)** an editor action, a command line or a sketch.

Lesson's way: `BRAND_COLUMNS` picks a column of the glyph sheet, an AtlasTexture per glyph,
`prompt_style`, and `apply_menu_confirm()` swapping `ui_accept` and `ui_cancel` for Nintendo pads.

Other ways:
- ★ **Glyphs inside the sentence.** A RichTextLabel with `[img region=x,y,w,h]res://...[/img]` puts
  the button in "Press [A] to jump". Trade-off: BBCode strings to build. (run: the tag parses in
  4.7.2)
- **An icon font.** The glyphs as characters of a font, so prompts are text and follow the text
  scale. Trade-off: drawing a font instead of a sheet.
- **Menus ask instead of the swap.** Keep `ui_accept` as it is and have each menu read the brand's
  confirm button. Trade-off: every menu must do it; the lesson's swap is in one place, though it
  changes a built-in action every Control reads.
- **One sheet per brand.** Separate PNGs instead of columns. Trade-off: more files in the manifest;
  columns keep one region formula.
