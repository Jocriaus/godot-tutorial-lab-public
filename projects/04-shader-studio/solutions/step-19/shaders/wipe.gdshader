shader_type canvas_item;

// How much of the screen is covered: 0 is all clear, 1 is all dark.
uniform float progress : hint_range(0.0, 1.0) = 0.0;
// The middle of the opening, in pixels from the rect's top left corner.
uniform vec2 center = vec2(160.0, 90.0);
// The rect's size, in pixels.
uniform vec2 size = vec2(320.0, 180.0);

void fragment() {
	float away = distance(floor(UV * size) + 0.5, center);
	// The opening is a circle that shrinks as progress grows. length(size)
	// is the screen's diagonal: no pixel is further from the centre.
	float opening = (1.0 - progress) * length(size);
	// The rect's own colour, shown only outside the opening.
	COLOR.a *= step(opening, away);
}
