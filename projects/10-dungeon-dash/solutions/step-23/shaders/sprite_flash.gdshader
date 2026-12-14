// SPDX-License-Identifier: MIT
// A sprite's picture that can turn white for a hit, as game 04's flash did.
// It takes the place of the material Godot makes for a Sprite3D or an
// AnimatedSprite3D, so it does that material's work too: the picture, lit by
// the room, drawn with an opaque pre-pass for its depth. Godot doesn't hand a
// material of our own the sprite's picture, so a script sets
// `sprite_texture`. It turns no billboard: the camera never turns, so a
// sprite facing +Z, as it does by itself, faces the camera.
shader_type spatial;
render_mode depth_prepass_alpha;

// The sheet the sprite's frame is on; the sprite's UVs pick the frame.
uniform sampler2D sprite_texture : source_color, filter_nearest;
// 0 shows the picture as it is, 1 all white.
uniform float flash : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec4 picture = texture(sprite_texture, UV) * COLOR;
	ALBEDO = mix(picture.rgb, vec3(1.0), flash);
	// Lit or not, a flash is white: it lights itself.
	EMISSION = vec3(flash);
	ALPHA = picture.a;
}
