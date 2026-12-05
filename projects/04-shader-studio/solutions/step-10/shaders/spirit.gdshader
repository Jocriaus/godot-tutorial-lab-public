shader_type canvas_item;

// How far the sprite is turned to white: 0 leaves it as drawn, 1 is all white.
// An instance uniform: each sprite that uses this shader has its own value.
instance uniform float flash : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	// COLOR arrives holding the sprite's own pixel. mix() blends from its
	// first value to its second by the third.
	COLOR.rgb = mix(COLOR.rgb, vec3(1.0), flash);
}
