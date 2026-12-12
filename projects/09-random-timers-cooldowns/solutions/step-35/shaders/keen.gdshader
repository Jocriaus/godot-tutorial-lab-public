// SPDX-License-Identifier: MIT
// Keen Eye in blue and red. Every sprite and tile layer of the map draws
// with this shader, through the World's material. Within keen_radius of the
// farmer, each pixel's brightness picks a colour from a ramp: the blue ramp
// for everything, the red one for the things Keen Eye found.
shader_type canvas_item;

// Where the farmer stands on the map, and how far the blue has spread from
// them. Global: the farm sets them once for every node that uses the shader.
global uniform vec2 keen_centre;
global uniform float keen_radius;
// The two ramps, dark to light: blue on the top row, red on the bottom.
uniform sampler2D ramps : filter_nearest, repeat_disable;
// Set on a found thing's sprite alone: an instance uniform belongs to the
// node, not to the material it shares.
instance uniform bool keen_found = false;

// The pixel's place on the map, worked out in vertex() and handed on.
varying vec2 map_position;

void vertex() {
	// MODEL_MATRIX takes the node's own coordinates to the map's.
	map_position = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	// COLOR is the texture's colour already, times the node's modulate.
	if (distance(map_position, keen_centre) < keen_radius) {
		float brightness = dot(COLOR.rgb, vec3(0.299, 0.587, 0.114));
		COLOR.rgb = texture(ramps, vec2(brightness, keen_found ? 0.75 : 0.25)).rgb;
	}
}
