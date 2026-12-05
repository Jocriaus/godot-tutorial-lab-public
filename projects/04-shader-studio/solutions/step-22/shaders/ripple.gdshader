shader_type canvas_item;

// The picture drawn so far.
uniform sampler2D screen : hint_screen_texture, filter_nearest;
// Where the ripple starts, in pixels from the rect's top left corner.
uniform vec2 center = vec2(160.0, 90.0);
// How far the ripple has spread: 0 at its start, 1 at its end.
uniform float progress : hint_range(0.0, 1.0) = 0.0;
// How far the ring travels, how wide it is and how far it pushes the
// picture, all in pixels.
uniform float reach = 44.0;
uniform float width = 7.0;
uniform float push = 4.0;
// The rect's size, in pixels.
uniform vec2 size = vec2(320.0, 180.0);

void fragment() {
	vec2 from_center = floor(UV * size) + 0.5 - center;
	float away = length(from_center);
	// 1 on the ring, falling to 0 a ring's width to either side of it.
	float on_ring = 1.0 - smoothstep(0.0, width, abs(away - progress * reach));
	// The push fades as the ring spreads, and is kept to whole pixels.
	float force = round(on_ring * (1.0 - progress) * push);
	// normalize() gives the direction away from the centre, 1 long.
	vec2 shift = normalize(from_center) * force;
	// One pixel of the game is 1 / size of the screen.
	COLOR = vec4(texture(screen, SCREEN_UV - shift / size).rgb, 1.0);
}
