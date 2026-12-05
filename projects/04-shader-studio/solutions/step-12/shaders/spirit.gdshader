shader_type canvas_item;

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
	// TEXTURE_PIXEL_SIZE is the size of one pixel of the sprite's picture in
	// UV, so adding it to UV steps one pixel across or down.
	if (outline_on > 0.5 && COLOR.a < 0.5) {
		float beside = texture(TEXTURE, UV + vec2(TEXTURE_PIXEL_SIZE.x, 0.0)).a
				+ texture(TEXTURE, UV - vec2(TEXTURE_PIXEL_SIZE.x, 0.0)).a
				+ texture(TEXTURE, UV + vec2(0.0, TEXTURE_PIXEL_SIZE.y)).a
				+ texture(TEXTURE, UV - vec2(0.0, TEXTURE_PIXEL_SIZE.y)).a;
		if (beside > 0.5) {
			COLOR = outline_color;
		}
	}
	// COLOR arrives holding the sprite's own pixel. mix() blends from its
	// first value to its second by the third.
	COLOR.rgb = mix(COLOR.rgb, vec3(1.0), flash);

	// Dissolve. UV / TEXTURE_PIXEL_SIZE counts in the picture's pixels, so one
	// pixel of the sprite reads one pixel of the 64 x 64 noise. The noise is
	// kept just under 1, so that dissolve = 1 clears every pixel.
	float grain = texture(noise, UV / TEXTURE_PIXEL_SIZE / 64.0).r * 0.99;
	// smoothstep() rises from 0 to 1 as grain goes from its first value to
	// its second: the pixels about to go take the edge colour.
	float edge = 1.0 - smoothstep(dissolve, dissolve + 0.1, grain);
	COLOR.rgb = mix(COLOR.rgb, edge_color.rgb, edge * step(0.001, dissolve));
	// step(a, b) is 0 where b is less than a, and 1 elsewhere.
	COLOR.a *= step(dissolve, grain);
}
