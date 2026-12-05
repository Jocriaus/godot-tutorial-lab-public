shader_type canvas_item;
// Additive blending: the sprite's colour is added to what is already on the
// screen, so it can only make things brighter, as light does.
render_mode blend_add;

// The glow's colour.
uniform vec4 tint : source_color = vec4(1.0, 0.8, 0.35, 1.0);
// How strong the glow is: 0 is dark, 1 is full.
uniform float strength : hint_range(0.0, 1.0) = 1.0;
// How many flat rings the glow is drawn in.
uniform float bands = 4.0;

void fragment() {
	// A flame is never still: sin() swings between -1 and 1 for ever.
	float flicker = 0.9 + 0.1 * sin(TIME * 7.0);
	// The picture is a soft gradient. floor() cuts its alpha into flat
	// rings, which sit better beside pixel art.
	float ring = floor(COLOR.a * bands + 0.5) / bands;
	COLOR = vec4(tint.rgb, ring * strength * flicker * 0.6);
}
