shader_type canvas_item;

// How far the sprite is turned to white: 0 leaves it as drawn, 1 is all white.
// An instance uniform: each sprite that uses this shader has its own value.
instance uniform float flash : hint_range(0.0, 1.0) = 0.0;
// Whether this sprite has its outline: 0 for off, 1 for on.
instance uniform float outline_on : hint_range(0.0, 1.0) = 0.0;
// The outline's colour, the same for every sprite.
uniform vec4 outline_color : source_color = vec4(1.0, 0.82, 0.25, 1.0);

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
}
