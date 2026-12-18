// SPDX-License-Identifier: MIT
// A seat's colour. The art draws everything that wears a seat's colour (the
// tee, the party hat, the seat card's header) in a key ramp, red-1 to red-5
// from the course palette, and nothing else in those five colours. This
// shader swaps each key colour for the same step of the seat's own ramp.
shader_type canvas_item;

// The key ramp, lightest first, as the palette's 0 to 255 values.
const vec3 KEY[5] = vec3[5](
	vec3(242.0, 126.0, 115.0) / 255.0,
	vec3(204.0, 81.0, 81.0) / 255.0,
	vec3(166.0, 53.0, 62.0) / 255.0,
	vec3(128.0, 30.0, 55.0) / 255.0,
	vec3(89.0, 14.0, 46.0) / 255.0);

// The seat's ramp, lightest first.
uniform vec4 ramp[5] : source_color;

// The node's own colour, its Modulate and Self Modulate, kept for the
// fragment.
varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec4 pixel = texture(TEXTURE, UV);
	for (int i = 0; i < 5; i++) {
		// Near, not equal: a colour read from a texture is a fraction.
		if (distance(pixel.rgb, KEY[i]) < 0.02) {
			pixel.rgb = ramp[i].rgb;
		}
	}
	COLOR = pixel * tint;
}
