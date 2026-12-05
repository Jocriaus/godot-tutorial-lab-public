shader_type canvas_item;

// How full the meter is: 0 is empty, 1 is full.
uniform float progress : hint_range(0.0, 1.0) = 1.0;
// The meter's width, in pixels.
uniform float width = 64.0;

// Where this pixel is in the control, in pixels from its top left corner.
varying vec2 at;

void vertex() {
	at = VERTEX;
}

void fragment() {
	// step(a, b) is 1 where b is at least a: the fill shows only to the
	// left of the point progress has reached.
	COLOR.a *= step(at.x, progress * width);
	// Under a quarter full, the fill blinks towards red.
	float low = step(progress, 0.25) * (0.5 + 0.5 * sin(TIME * 8.0));
	COLOR.rgb = mix(COLOR.rgb, vec3(1.0, 0.25, 0.2), low);
}
