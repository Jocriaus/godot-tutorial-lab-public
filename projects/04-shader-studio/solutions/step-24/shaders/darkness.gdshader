shader_type canvas_item;

// The picture drawn so far. hint_screen_texture makes Godot copy the screen
// for this shader to read.
uniform sampler2D screen : hint_screen_texture, filter_nearest;
// Where the lantern is, in pixels from the rect's top left corner.
uniform vec2 light_at = vec2(160.0, 90.0);
// How far the light reaches, in pixels.
uniform float radius = 100.0;
// What the dark does to a colour: each channel is multiplied by this.
uniform vec4 night : source_color = vec4(0.22, 0.28, 0.5, 1.0);
// The rect's size, in pixels.
uniform vec2 size = vec2(320.0, 180.0);

void fragment() {
	// SCREEN_UV is this pixel's place on the screen, from 0 to 1.
	vec3 seen = texture(screen, SCREEN_UV).rgb;
	// UV runs from 0 to 1 across the rect, so UV * size counts in pixels.
	float away = distance(floor(UV * size) + 0.5, light_at);
	// 1 in the light and 0 in the dark, falling over the outer part of the
	// radius, then cut into three flat steps.
	float lit = 1.0 - smoothstep(radius * 0.5, radius, away);
	lit = floor(lit * 3.0 + 0.5) / 3.0;
	COLOR = vec4(mix(seen * night.rgb, seen, lit), 1.0);
}
