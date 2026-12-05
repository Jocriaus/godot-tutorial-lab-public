shader_type canvas_item;

// How fast the water's picture slides, in pixels per second.
uniform vec2 speed = vec2(3.0, 1.5);
// How far the noise bends the picture, in pixels.
uniform float strength : hint_range(0.0, 4.0) = 2.0;
// Smooth noise that repeats at its edges.
uniform sampler2D noise : repeat_enable, filter_nearest;

// Options > Water ripples. A global uniform is declared in Project Settings
// and has one value for every shader that uses it.
global uniform bool fx_water;

// The size of one water tile, in pixels.
const float TILE = 16.0;

// Where this pixel is in the layer, in pixels: the same for every tile, so
// the noise runs across the whole pond and not tile by tile.
varying vec2 place;

void vertex() {
	place = VERTEX;
}

void fragment() {
	// Whole pixels only: floor() and round() keep the water on the game's
	// pixel grid, like the rest of the art.
	// The half is the middle of the pixel, where a noise reading is safest.
	vec2 at = floor(place) + 0.5;
	vec2 slide = floor(TIME * speed);
	vec2 bend = vec2(0.0);
	// With the effect off the two noise readings are skipped altogether, and
	// the water only slides.
	if (fx_water) {
		// Two readings of the same noise, moving against each other: one
		// bends the picture across, the other up and down.
		float across = texture(noise, at / 64.0 + TIME * vec2(0.03, 0.02)).r;
		float down = texture(noise, at / 64.0 - TIME * vec2(0.02, 0.035) + vec2(0.5)).r;
		bend = round((vec2(across, down) - 0.5) * 2.0 * strength);
	}
	// UV runs from 0 to 1 across the tile's picture, so a pixel is 1 / TILE.
	COLOR = texture(TEXTURE, UV + (slide + bend) / TILE);
}
