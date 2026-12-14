// SPDX-License-Identifier: MIT
// Depth of field of our own, as Compatibility draws none for the camera. A
// quad over the whole view copies what the camera has drawn so far, blurred
// by how far each pixel's spot is in front of or behind `focus`, measured
// along the ground the way the camera looks: sharp within `sharp` metres,
// fully blurred `ramp` metres further on. The sprites draw after it (its
// Render Priority is -1), so they stay sharp; the blocks in front and behind
// blur.
shader_type spatial;
render_mode unshaded, fog_disabled, depth_test_disabled, depth_draw_never, cull_disabled;

// What the camera has drawn so far: the blocks, lit and fogged.
uniform sampler2D screen_texture : hint_screen_texture, filter_linear;
// How far away each pixel is, as the depth buffer stores it.
uniform sampler2D depth_texture : hint_depth_texture, filter_nearest;
// The spot that is sharp, in the world; the script sets it to the hero's.
uniform vec3 focus = vec3(0.0);
// Metres in front of and behind the focus that stay sharp.
uniform float sharp : hint_range(0.0, 10.0) = 2.0;
// Metres beyond those over which the blur grows to its full radius.
uniform float ramp : hint_range(0.1, 20.0) = 3.0;
// The full blur's radius, in pixels of the 320 x 180 view.
uniform float radius : hint_range(0.0, 4.0) = 2.0;

void vertex() {
	// The quad is 2 x 2 metres, so its corners are -1 and 1: exactly the
	// corners of the screen. It covers the view wherever the camera looks.
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment() {
	// Compatibility stores depth from 0 to 1. Turn it into the point in the
	// world that this pixel shows.
	float depth = texture(depth_texture, SCREEN_UV).r;
	vec3 ndc = vec3(SCREEN_UV, depth) * 2.0 - 1.0;
	vec4 view = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
	vec3 world = (INV_VIEW_MATRIX * vec4(view.xyz / view.w, 1.0)).xyz;
	// The way the camera looks, flat along the ground. How far the point is
	// ahead of the focus that way, not counting height, so a wall's top and
	// its foot blur alike.
	vec3 ahead = -INV_VIEW_MATRIX[2].xyz;
	ahead = normalize(vec3(ahead.x, 0.0, ahead.z));
	float along = dot(world - focus, ahead);
	float blur = smoothstep(sharp, sharp + ramp, abs(along));
	// The pixel and eight around it in a ring, as far out as the blur says.
	vec2 reach = radius * blur / VIEWPORT_SIZE;
	vec3 sum = texture(screen_texture, SCREEN_UV).rgb;
	for (int i = 0; i < 8; i++) {
		float angle = float(i) * TAU / 8.0;
		sum += texture(screen_texture, SCREEN_UV + reach * vec2(cos(angle), sin(angle))).rgb;
	}
	ALBEDO = sum / 9.0;
}
