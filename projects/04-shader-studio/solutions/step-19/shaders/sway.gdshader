shader_type canvas_item;

// How far the top of the sprite leans to each side, in pixels.
uniform float amount : hint_range(0.0, 6.0) = 1.0;
// How fast it sways.
uniform float speed = 2.0;

void vertex() {
	// vertex() runs once for each corner of the sprite, before any pixel is
	// drawn. MODEL_MATRIX[3] holds where the sprite stands, which gives each
	// one a different place in the sway, so they don't all lean together.
	float phase = MODEL_MATRIX[3].x * 0.37;
	// UV.y is 0 at the sprite's top corners and 1 at its bottom ones, so the
	// top moves all the way and the root not at all.
	VERTEX.x += sin(TIME * speed + phase) * amount * (1.0 - UV.y);
}
