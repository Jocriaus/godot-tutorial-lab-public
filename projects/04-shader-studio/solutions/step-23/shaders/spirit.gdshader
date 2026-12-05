shader_type canvas_item;

// Each effect is a function in a file of its own.
#include "res://shaders/flash.gdshaderinc"
#include "res://shaders/outline.gdshaderinc"
#include "res://shaders/dissolve.gdshaderinc"

// How far the sprite is turned to white: 0 leaves it as drawn, 1 is all white.
// An instance uniform: each sprite that uses this shader has its own value.
instance uniform float flash : hint_range(0.0, 1.0) = 0.0;
// Whether this sprite has its outline: 0 for off, 1 for on.
instance uniform float outline_on : hint_range(0.0, 1.0) = 0.0;
// The outline's colour, the same for every sprite.
uniform vec4 outline_color : source_color = vec4(1.0, 0.82, 0.25, 1.0);
// How far the sprite has dissolved: 0 is whole, 1 is gone.
instance uniform float dissolve : hint_range(0.0, 1.0) = 0.0;
// A picture of noise. Each pixel goes when dissolve passes its noise value.
uniform sampler2D noise : repeat_enable, filter_nearest;
// The colour of the edge that eats into the sprite.
uniform vec4 edge_color : source_color = vec4(0.45, 1.0, 0.9, 1.0);

void fragment() {
	// The outline goes on each empty pixel that has a filled pixel beside it.
	// TEXTURE only exists inside fragment(), so the include gives the steps
	// to take and the lookups happen here.
	if (outline_on > 0.5) {
		float beside = 0.0;
		for (int i = 0; i < OUTLINE_NEIGHBOURS; i++) {
			beside += texture(TEXTURE, UV + OUTLINE_OFFSETS[i] * TEXTURE_PIXEL_SIZE).a;
		}
		if (on_outline(COLOR.a, beside)) {
			COLOR = outline_color;
		}
	}
	COLOR.rgb = flash_color(COLOR.rgb, flash);
	// UV / TEXTURE_PIXEL_SIZE counts in the picture's pixels, so one pixel of
	// the sprite reads one pixel of the 64 x 64 noise. The noise is kept just
	// under 1, so that dissolve = 1 clears every pixel.
	float grain = texture(noise, UV / TEXTURE_PIXEL_SIZE / 64.0).r * 0.99;
	COLOR = dissolve_color(COLOR, dissolve, grain, edge_color.rgb);
}
